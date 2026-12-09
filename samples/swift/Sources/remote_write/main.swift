// KeyNub SDK - Swift sample: write a licence to a dongle on a customer's machine.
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
//   swift run remote_write my-key.der license pro-48ch
//
// Targets real hardware: with no dongle attached it prints guidance and exits 0.

import Foundation
import KeyNubLicDongle

func readKey(_ path: String) -> [UInt8] {
    guard let data = FileManager.default.contents(atPath: path) else {
        FileHandle.standardError.write("cannot open \(path)\n".data(using: .utf8)!)
        exit(2)
    }
    return [UInt8](data)
}

// ---- client half: in your application, next to the dongle -----------------------

func clientHandle(_ localDongle: Dongle, _ request: [UInt8]) throws -> [UInt8] {
    try localDongle.relay(request)
}

// ---- server half: on your licence server, next to the write-auth key -------------

func serverWrite(_ serverCtx: Context, carry: @escaping RelayExchange, key: [UInt8],
                 record: String, value: String) throws {
    // In production the exchange sends the request to the customer's application
    // (HTTPS, a WebSocket, your own protocol), which calls clientHandle, and
    // returns what it sends back. Throw RelayTimeoutError if no reply comes.
    let remote = try serverCtx.openRelayed { request in try carry(request) }
    defer { remote.close() }

    // Which dongle is at the other end comes from its certificate, proven live.
    // Check it against your own records before writing.
    print("server: talking to genuine dongle \(try remote.verifyGenuine().serial)")
    try remote.withSession { s in
        try s.authorizeWrite(key: key)
        try s.writeRecord(record, value)
    }
    print("server: wrote '\(record)'")
}

let arguments = CommandLine.arguments
guard arguments.count == 4 else {
    FileHandle.standardError.write("usage: remote_write <write-auth-key.der> <record> <value>\n".data(using: .utf8)!)
    exit(2)
}
let key = readKey(arguments[1])
let record = arguments[2]

do {
    let clientCtx = try Context()
    defer { clientCtx.close() }
    let serverCtx = try Context()
    defer { serverCtx.close() }
    if try clientCtx.enumerate().isEmpty {
        print("Connect a KeyNub dongle and re-run.")
        exit(0)
    }

    let localDongle = try clientCtx.open()
    defer { localDongle.close() }

    try serverWrite(serverCtx, carry: { try clientHandle(localDongle, $0) }, key: key,
                    record: record, value: arguments[3])

    // Back on the client: the server's session replaced any session this
    // application had, so open a new one to read what was written.
    let stored = try localDongle.withSession { s in try s.readRecord(record) }
    print("client: '\(record)' now reads \"\(String(decoding: stored, as: UTF8.self))\"")
} catch {
    FileHandle.standardError.write("KeyNub error: \(error)\n".data(using: .utf8)!)
    exit(1)
}
