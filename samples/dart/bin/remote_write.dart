// KeyNub SDK - Dart sample: write a licence to a dongle on a customer's machine.
//
// Your licence server holds the write-auth key and decides what is written. The
// application on the customer's machine only carries messages between the server
// and the dongle; they are encrypted between the two ends, so it can neither read
// nor change them.
//
// The two halves normally run on two machines:
//
//   server   ctx.openRelayed(exchange) and then the ordinary calls --
//            verifyGenuine, withSession, authorizeWrite, writeRecord. The
//            exchange sends each request to the customer's application and
//            returns its reply.
//   client   for each request that arrives: dongle.relay(request), and send the
//            reply back. It needs no key.
//
// Here both halves run in one program and the exchange calls the client half
// directly, so the sample runs as it stands; the comment in serverWrite marks
// where the network goes.
//
//   dart run bin/remote_write.dart my-key.der license pro-48ch
//
// Targets real hardware: with no dongle attached it prints guidance and exits 0.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:keynub_licdongle/keynub_licdongle.dart';

List<int> readKey(String path) {
  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln('cannot open $path');
    exit(2);
  }
  return file.readAsBytesSync();
}

// ---- client half: in your application, next to the dongle -----------------------

Uint8List clientHandle(Dongle localDongle, Uint8List request) =>
    localDongle.relay(request);

// ---- server half: on your licence server, next to the write-auth key -------------

void serverWrite(Context serverCtx, RelayExchange carry, List<int> key,
    String record, String value) {
  // In production the exchange sends the request to the customer's application
  // (HTTPS, a WebSocket, your own protocol), which calls clientHandle, and
  // returns what it sends back. The calls are synchronous, so run this side in
  // an isolate of its own and wait there for the reply; throw if none comes.
  final remote = serverCtx.openRelayed((request) => carry(request));
  try {
    // Which dongle is at the other end comes from its certificate, proven live.
    // Check it against your own records before writing.
    print('server: talking to genuine dongle ${remote.verifyGenuine().serial}');
    remote.withSession((s) {
      s.authorizeWrite(key);
      s.writeRecord(record, value);
    });
    print("server: wrote '$record'");
  } finally {
    remote.close();
  }
}

void main(List<String> args) {
  if (args.length != 3) {
    stderr.writeln(
        'usage: dart run bin/remote_write.dart <write-auth-key.der> <record> <value>');
    exit(2);
  }
  final key = readKey(args[0]);
  final record = args[1];

  final clientCtx = Context();
  final serverCtx = Context();
  try {
    if (clientCtx.enumerate().isEmpty) {
      print('Connect a KeyNub dongle and re-run.');
      return;
    }

    final localDongle = clientCtx.open();
    try {
      serverWrite(serverCtx, (request) => clientHandle(localDongle, request), key,
          record, args[2]);

      // Back on the client: the server's session replaced any session this
      // application had, so open a new one to read what was written.
      final stored = localDongle.withSession((s) => s.readRecord(record));
      print("client: '$record' now reads \"${utf8.decode(stored)}\"");
    } finally {
      localDongle.close();
    }
  } on LicenseDongleError catch (e) {
    stderr.writeln('KeyNub error: $e');
    exitCode = 1;
  } finally {
    serverCtx.close();
    clientCtx.close();
  }
}
