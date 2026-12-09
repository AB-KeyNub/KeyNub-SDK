//! KeyNub SDK - Rust sample: write a licence to a dongle on a customer's machine.
//!
//! Your licence server holds the write-auth key and decides what is written. The
//! application on the customer's machine only carries messages between the server
//! and the dongle; they are encrypted between the two ends, so it can neither read
//! nor change them.
//!
//! The two halves normally run on two machines:
//!
//! - server: `ctx.open_relayed(exchange)` and then the ordinary calls --
//!   `verify_genuine`, `open_session`, `authorize_write`, `write_record`. The
//!   exchange sends each request to the customer's application and returns its
//!   reply.
//! - client: for each request that arrives, `dongle.relay(request)`, and send the
//!   reply back. It needs no key.
//!
//! Here both halves run in one program and the exchange calls the client half
//! directly, so the sample runs as it stands; the comment in `server_write` marks
//! where the network goes.
//!
//! ```text
//! KEYNUB_LIB_DIR=../../../build cargo run -- my-key.der license pro-48ch
//! ```
//!
//! Targets real hardware: with no dongle attached it prints guidance and exits 0.

use std::process::ExitCode;

use keynub_licdongle::{Context, Dongle, Error};

// ---- client half: in your application, next to the dongle -----------------------

fn client_handle(local_dongle: &Dongle, request: &[u8]) -> Result<Vec<u8>, Error> {
    local_dongle.relay(request)
}

// ---- server half: on your licence server, next to the write-auth key -------------

fn server_write(
    server_ctx: &Context,
    local_dongle: &Dongle,
    key: &[u8],
    record: &str,
    value: &str,
) -> Result<(), Error> {
    let remote = server_ctx.open_relayed(|request| {
        // In production: send `request` to the customer's application (HTTPS, a
        // WebSocket, your own protocol), have it call client_handle, and return
        // what it sends back, or an io::Error if no reply comes.
        Ok(client_handle(local_dongle, request)?)
    })?;

    // Which dongle is at the other end comes from its certificate, proven live.
    // Check it against your own records before writing.
    let who = remote.verify_genuine()?;
    println!("server: talking to genuine dongle {}", who.serial);

    let session = remote.open_session()?;
    session.authorize_write(key)?;
    session.write_record(record, value.as_bytes())?;
    println!("server: wrote '{record}'");
    Ok(())
}

fn run(key: &[u8], record: &str, value: &str) -> Result<(), Error> {
    let client_ctx = Context::new()?;
    let server_ctx = Context::new()?;

    if client_ctx.enumerate()?.is_empty() {
        println!("Connect a KeyNub dongle and re-run.");
        return Ok(());
    }
    let local_dongle = client_ctx.open(None)?;

    server_write(&server_ctx, &local_dongle, key, record, value)?;

    // Back on the client: the server's session replaced any session this
    // application had, so open a new one to read what was written.
    let session = local_dongle.open_session()?;
    let stored = session.read_record(record)?;
    println!(
        "client: '{record}' now reads \"{}\"",
        String::from_utf8_lossy(&stored)
    );
    Ok(())
}

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().collect();
    if args.len() != 4 {
        eprintln!("usage: {} <write-auth-key.der> <record> <value>", args[0]);
        return ExitCode::from(2);
    }
    let key = match std::fs::read(&args[1]) {
        Ok(bytes) => bytes,
        Err(err) => {
            eprintln!("{}: {err}", args[1]);
            return ExitCode::from(2);
        }
    };
    match run(&key, &args[2], &args[3]) {
        Ok(()) => ExitCode::SUCCESS,
        Err(err) => {
            eprintln!("KeyNub error: {err}");
            ExitCode::FAILURE
        }
    }
}
