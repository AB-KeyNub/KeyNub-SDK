//! KeyNub SDK - Zig sample: write a licence to a dongle on a customer's machine.
//!
//! Your licence server holds the write-auth key and decides what is written. The
//! application on the customer's machine only carries messages between the server
//! and the dongle; they are encrypted between the two ends, so it can neither read
//! nor change them.
//!
//! The two halves normally run on two machines:
//!
//!   server   ctx.openRelayed(&exchange) and then the ordinary calls --
//!            verifyGenuine, openSession, authorizeWrite, writeRecord. The
//!            exchange sends each request to the customer's application and
//!            returns its reply.
//!   client   for each request that arrives: dongle.relay(request, &reply), and
//!            send the reply back. It needs no key.
//!
//! Here both halves run in one program and the exchange calls the client half
//! directly, so the sample runs as it stands; the comment in `Link.carry` marks
//! where the network goes.
//!
//!   zig build remote -Dkeynub-lib-dir=../../build -- my-key.der license pro-48ch
//!
//! Targets real hardware: with no dongle attached it prints guidance and exits 0.

const std = @import("std");
const keynub = @import("keynub_licdongle");

const max_key: std.Io.Limit = .limited(4096);

// ---- client half: in your application, next to the dongle -----------------------

fn clientHandle(local_dongle: *keynub.Dongle, request: []const u8, reply: *[keynub.RELAY_MAX]u8) ![]u8 {
    return local_dongle.relay(request, reply);
}

// ---- server half: on your licence server, next to the write-auth key -------------

const Link = struct {
    local_dongle: *keynub.Dongle,
    buffer: [keynub.RELAY_MAX]u8 = undefined,

    fn carry(context: ?*anyopaque, request: []const u8, reply: []u8) anyerror!usize {
        const link: *Link = @ptrCast(@alignCast(context.?));
        // In production: send `request` to the customer's application (HTTPS, a
        // WebSocket, your own protocol), have it call clientHandle, and copy what it
        // sends back into `reply`. Return error.Timeout if no reply comes.
        const got = try clientHandle(link.local_dongle, request, &link.buffer);
        @memcpy(reply[0..got.len], got);
        return got.len;
    }
};

fn serverWrite(server_ctx: *keynub.Context, exchange: *const keynub.RelayExchange, key: []const u8, record: []const u8, value: []const u8) !void {
    var remote = try server_ctx.openRelayed(exchange);
    defer remote.close();

    // Which dongle is at the other end comes from its certificate, proven live.
    // Check it against your own records before writing.
    const who = try remote.verifyGenuine();
    std.debug.print("server: talking to genuine dongle {s}\n", .{who.serial.slice()});

    var session = try remote.openSession();
    defer session.close();
    try session.authorizeWrite(key);
    try session.writeRecord(record, value);
    std.debug.print("server: wrote '{s}'\n", .{record});
}

fn run(init: std.process.Init, key: []const u8, record: []const u8, value: []const u8) !u8 {
    var client_ctx = try keynub.Context.init();
    defer client_ctx.deinit();
    var server_ctx = try keynub.Context.init();
    defer server_ctx.deinit();

    const devices = try client_ctx.enumerate(init.gpa);
    defer init.gpa.free(devices);
    if (devices.len == 0) {
        std.debug.print("Connect a KeyNub dongle and re-run.\n", .{});
        return 0;
    }

    var local_dongle = try client_ctx.open(null);
    defer local_dongle.close();

    var link = Link{ .local_dongle = &local_dongle };
    const exchange = keynub.RelayExchange{ .context = &link, .exchange = Link.carry };
    try serverWrite(&server_ctx, &exchange, key, record, value);

    // Back on the client: the server's session replaced any session this
    // application had, so open a new one to read what was written.
    var session = try local_dongle.openSession();
    defer session.close();
    const stored = try session.readRecord(init.gpa, record);
    defer init.gpa.free(stored);
    std.debug.print("client: '{s}' now reads \"{s}\"\n", .{ record, stored });
    return 0;
}

pub fn main(init: std.process.Init) !u8 {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    if (args.len != 4) {
        std.debug.print("usage: remote_write <write-auth-key.der> <record> <value>\n", .{});
        return 2;
    }

    const cwd = std.Io.Dir.cwd();
    const key = try cwd.readFileAlloc(init.io, args[1], init.gpa, max_key);
    defer init.gpa.free(key);

    return run(init, key, args[2], args[3]) catch |err| {
        std.debug.print("KeyNub error: {s}\n", .{@errorName(err)});
        return 1;
    };
}
