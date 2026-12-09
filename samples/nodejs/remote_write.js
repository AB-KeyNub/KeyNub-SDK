#!/usr/bin/env node
'use strict';

// KeyNub SDK - Node.js sample: write a licence to a dongle on a customer's machine.
//
// Your licence server holds the write-auth key and decides what is written. The
// application on the customer's machine only carries messages between the server
// and the dongle; they are encrypted between the two ends, so it can neither read
// nor change them.
//
// The two halves normally run on two machines:
//
//   server   ctx.openRelayed(exchange) and then the ordinary calls --
//            verifyGenuine, openSession, authorizeWrite, writeRecord. The
//            exchange sends each request to the customer's application and
//            returns its reply.
//   client   for each request that arrives: dongle.relay(request), and send the
//            reply back. It needs no key.
//
// Here both halves run in one program and the exchange calls the client half
// directly, so the sample runs as it stands; the comment in serverWrite marks
// where the network goes.
//
//   npm install @keynub/licdongle
//   node remote_write.js my-key.der license pro-48ch
//
// Targets real hardware: with no dongle attached it prints guidance and exits 0.

const fs = require('fs');
// The package name is what an application uses; the fallback is for running
// from a checkout, where it is not installed (`npm install` there first, for the
// FFI dependency).
let binding;
try {
  binding = require('@keynub/licdongle');
} catch {
  binding = require('../../bindings/nodejs');
}
const { Context, LicenseDongleError } = binding;

// ---- client half: in your application, next to the dongle -----------------------

function clientHandle(localDongle, request) {
  return localDongle.relay(request);
}

// ---- server half: on your licence server, next to the write-auth key -------------

function serverWrite(serverCtx, carry, key, record, value) {
  // In production the exchange sends the request to the customer's application
  // (HTTPS, a WebSocket, your own protocol), which calls clientHandle, and returns
  // what it sends back. The calls are synchronous, so run this side in a worker or
  // a process of its own and wait there for the reply; throw if none comes.
  const remote = serverCtx.openRelayed((request) => carry(request));
  try {
    // Which dongle is at the other end comes from its certificate, proven live.
    // Check it against your own records before writing.
    console.log(`server: talking to genuine dongle ${remote.verifyGenuine().serial}`);
    const session = remote.openSession();
    try {
      session.authorizeWrite(key);
      session.writeRecord(record, value);
    } finally {
      session.close();
    }
    console.log(`server: wrote '${record}'`);
  } finally {
    remote.close();
  }
}

function main(argv) {
  if (argv.length !== 3) {
    console.error('usage: node remote_write.js <write-auth-key.der> <record> <value>');
    return 2;
  }
  const key = fs.readFileSync(argv[0]);
  const [, record, value] = argv;

  const clientCtx = new Context();
  const serverCtx = new Context();
  try {
    if (clientCtx.enumerate().length === 0) {
      console.log('Connect a KeyNub dongle and re-run.');
      return 0;
    }
    const localDongle = clientCtx.open();
    try {
      serverWrite(serverCtx, (request) => clientHandle(localDongle, request), key, record, value);

      // Back on the client: the server's session replaced any session this
      // application had, so open a new one to read what was written.
      const session = localDongle.openSession();
      try {
        console.log(`client: '${record}' now reads "${session.readRecord(record).toString('utf8')}"`);
      } finally {
        session.close();
      }
    } finally {
      localDongle.close();
    }
  } catch (err) {
    if (!(err instanceof LicenseDongleError)) throw err;
    console.error(`KeyNub error: ${err.message}`);
    return 1;
  } finally {
    serverCtx.close();
    clientCtx.close();
  }
  return 0;
}

process.exitCode = main(process.argv.slice(2));
