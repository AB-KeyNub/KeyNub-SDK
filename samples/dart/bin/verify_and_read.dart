// KeyNub dongle check from Dart: enumerate -> open -> verify -> session ->
// read a record -> app-crypto round trip.
//
//   dart pub get
//   dart run bin/verify_and_read.dart
//
// Run from this checkout the package finds the native library in
// natives/<platform> on its own; elsewhere set KEYNUB_LICDONGLE_LIBRARY or
// LicDongleLibrary.path first.
//
// Targets real hardware: with no dongle attached it prints guidance and exits 0.
//
// READ FIRST: docs/integration-security.md. This sample prints whether the dongle
// is genuine, which is the one thing a real licence check must not do: a printed
// boolean is a deleted line away from nothing. protectSomething() shows the shape
// that actually protects something.

import 'dart:io';

import 'package:keynub_licdongle/keynub_licdongle.dart';

void report(Dongle dongle) {
  final info = dongle.info();
  print('Protocol v${info.protocolVersion.major}.${info.protocolVersion.minor}, '
      'firmware v${info.firmwareVersion.major}.${info.firmwareVersion.minor}.${info.firmwareVersion.patch}, '
      '${info.dataFree} of ${info.dataCapacity} bytes free.');

  if (info.watchdogReboot) {
    // The only trace a firmware hang leaves behind. Worth reporting to support.
    print("WARNING: this dongle's previous boot ended in a watchdog reset.");
  }

  final result = dongle.verifyGenuine();
  print('Genuine: ${result.genuine} (serial ${result.serial}, provisioned ${result.provisionedDate})');
}

void readRecords(Session s) {
  final records = s.records();
  print('${records.length} record(s) on the dongle:');
  for (final r in records) {
    print('  ${r.name.padRight(16)} ${r.size.toString().padLeft(6)} bytes');
  }

  // A missing record is a normal state, not an error.
  if (records.any((r) => r.name == 'license')) {
    final data = s.readRecord('license');
    print('Read ${data.length} bytes from the license record.');
  }
}

// The part that actually protects something. At licence-issue time you would call
// appEncrypt once, with a developer dongle, and ship only the sealed data; the
// program then cannot proceed without a dongle, because it holds no other copy.
// Scope.developer lets any dongle you have issued decrypt it, so one file serves
// every customer; Scope.device locks it to one dongle.
void protectSomething(Session s) {
  const needed = 'the data this program cannot run without';

  final sealed = s.appEncrypt(needed, Scope.developer);
  final recovered = String.fromCharCodes(s.appDecrypt(sealed));

  print('App-crypto round trip: ${needed.length} bytes -> ${sealed.length} sealed -> '
      '${recovered == needed ? 'recovered intact' : 'MISMATCH'}');
}

void main() {
  final version = libraryVersion();
  print('KeyNub SDK ${version.major}.${version.minor}.${version.patch} (${LicDongleLibrary.loadedPath})');

  final ctx = Context();
  try {
    final dongles = ctx.enumerate();
    print('Found ${dongles.length} KeyNub dongle(s).');
    for (var i = 0; i < dongles.length; i++) {
      print('  [$i] serial ${dongles[i].serial}');
    }
    if (dongles.isEmpty) {
      print('No dongle attached; nothing to do.');
      return;
    }

    final dongle = ctx.open(); // first dongle, or ctx.open(serial: ...)
    try {
      report(dongle);
      dongle.withSession((s) {
        readRecords(s);
        protectSomething(s);
      });
    } finally {
      dongle.close();
    }
  } on LicenseDongleError catch (e) {
    // Every failure carries the SDK's detail, which is what tells "no dongle"
    // from "certificate rejected".
    stderr.writeln('KeyNub error: $e');
    exitCode = 1;
  } finally {
    ctx.close();
  }
}
