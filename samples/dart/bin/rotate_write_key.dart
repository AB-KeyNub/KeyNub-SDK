// KeyNub SDK - Dart sample: take ownership of a new dongle.
//
// A dongle ships holding KeyNub's write-auth key. This replaces it with yours, so
// that from the next session onward only your key can write records, erase them or
// increment counters. Run it once per dongle, when it arrives.
//
// Both keys are P-256 private keys in PKCS#8 DER. Generate yours with:
//
//   openssl ecparam -name prime256v1 -genkey -noout |
//     openssl pkcs8 -topk8 -nocrypt -outform DER -out my-key.der
//
//   dart run bin/rotate_write_key.dart ../../keys/keynub-shipping-writeauth.key.der my-key.der
//
// Targets real hardware: with no dongle attached it prints guidance and exits 0.
//
// The replacement key is worth what your licence-signing key is worth. It cannot be
// recovered from the dongle, and a unit rotated to a key you have lost can still be
// read, but never written to again.

import 'dart:io';

import 'package:keynub_licdongle/keynub_licdongle.dart';

List<int> readKey(String path) {
  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln('cannot open $path');
    exit(2);
  }
  return file.readAsBytesSync();
}

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln('usage: dart run bin/rotate_write_key.dart <current-key.der> <new-key.der>');
    exit(2);
  }
  final current = readKey(args[0]);
  final replacement = readKey(args[1]);

  final ctx = Context();
  try {
    if (ctx.enumerate().isEmpty) {
      print('Connect a KeyNub dongle and re-run.');
      return;
    }

    final dongle = ctx.open();
    try {
      print('Dongle ${dongle.serial()}');
      if (dongle.info().writeAuthRotated) {
        print("This dongle's write key has already been rotated away from the factory one.");
      }

      dongle.withSession((s) {
        s.authorizeWrite(current); // the key the dongle accepts today
        s.rotateWriteKey(replacement); // from the next session: only the new one
      });

      print('Write key rotated: ${dongle.info().writeAuthRotated ? 'yes' : 'no'}');
    } finally {
      dongle.close();
    }
  } on LicenseDongleError catch (e) {
    stderr.writeln('KeyNub error: $e');
    exitCode = 1;
  } finally {
    ctx.close();
  }
}
