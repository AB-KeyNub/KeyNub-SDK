<?php
// KeyNub SDK - PHP sample: write a licence to a dongle on a customer's machine.
//
// Your licence server holds the write-auth key and decides what is written. The
// application on the customer's machine only carries messages between the server
// and the dongle; they are encrypted between the two ends, so it can neither read
// nor change them.
//
// The two halves normally run on two machines:
//
//   server   $ctx->openRelayed($exchange) and then the ordinary calls --
//            verifyGenuine, openSession, authorizeWrite, writeRecord. The
//            exchange sends each request to the customer's application and
//            returns its reply.
//   client   for each request that arrives: $dongle->relay($request), and send
//            the reply back. It needs no key.
//
// Here both halves run in one script and the exchange calls the client half
// directly, so the sample runs as it stands; the comment in serverWrite marks
// where the network goes.
//
//   KEYNUB_LICDONGLE_LIBRARY=../../build/keynub_licdongle.dll \
//     php remote_write.php my-key.der license pro-48ch
//
// Targets real hardware: with no dongle attached it prints guidance and exits 0.

declare(strict_types=1);

require __DIR__ . '/../../bindings/php/src/KeyNub.php';

use KeyNub\LicDongle\Context;
use KeyNub\LicDongle\Dongle;
use KeyNub\LicDongle\LicenseDongleException;

// ---- client half: in your application, next to the dongle -----------------------

function clientHandle(Dongle $localDongle, string $request): string
{
    return $localDongle->relay($request);
}

// ---- server half: on your licence server, next to the write-auth key -------------

function serverWrite(Context $serverCtx, callable $carry, string $key, string $record, string $value): void
{
    // In production the exchange sends the request to the customer's application
    // (HTTPS, a WebSocket, your own protocol), which calls clientHandle, and
    // returns what it sends back. Throw if no reply comes.
    $remote = $serverCtx->openRelayed(fn(string $request): string => $carry($request));
    try {
        // Which dongle is at the other end comes from its certificate, proven
        // live. Check it against your own records before writing.
        echo 'server: talking to genuine dongle ', $remote->verifyGenuine()['serial'], "\n";
        $session = $remote->openSession();
        try {
            $session->authorizeWrite($key);
            $session->writeRecord($record, $value);
        } finally {
            $session->close();
        }
        echo "server: wrote '$record'\n";
    } finally {
        $remote->close();
    }
}

if ($argc !== 4) {
    \fwrite(\STDERR, "usage: php remote_write.php <write-auth-key.der> <record> <value>\n");
    exit(2);
}
$key = \file_get_contents($argv[1]);
if ($key === false) {
    \fwrite(\STDERR, "could not read the key file\n");
    exit(2);
}
[, , $record, $value] = $argv;

$clientCtx = new Context();
$serverCtx = new Context();
try {
    if ($clientCtx->enumerate() === []) {
        echo "Connect a KeyNub dongle and re-run.\n";
        exit(0);
    }
    $localDongle = $clientCtx->open();
    try {
        serverWrite($serverCtx, fn(string $request): string => clientHandle($localDongle, $request),
            $key, $record, $value);

        // Back on the client: the server's session replaced any session this
        // script had, so open a new one to read what was written.
        $session = $localDongle->openSession();
        try {
            echo "client: '$record' now reads \"", $session->readRecord($record), "\"\n";
        } finally {
            $session->close();
        }
    } finally {
        $localDongle->close();
    }
} catch (LicenseDongleException $e) {
    \fwrite(\STDERR, 'KeyNub error: ' . $e->getMessage() . "\n");
    exit(1);
} finally {
    $serverCtx->close();
    $clientCtx->close();
}
