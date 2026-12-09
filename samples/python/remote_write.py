#!/usr/bin/env python3
"""KeyNub SDK - Python sample: write a licence to a dongle on a customer's machine.

Your licence server holds the write-auth key and decides what is written. The
application on the customer's machine only carries messages between the server
and the dongle; they are encrypted between the two ends, so it can neither read
nor change them. Run the two halves in two terminals:

    python remote_write.py server --key my-key.der --record license --value pro-48ch
    python remote_write.py client --server http://127.0.0.1:8750

The client half is what ships inside your application. It needs no key, and it
does not know what is being written.

The channel here is plain HTTP on localhost so that the sample runs as it stands.
In production, use HTTPS and authenticate the customer before the server writes
anything: the server performs its write for whoever reaches this endpoint.

The client targets real hardware; it prints guidance and exits 0 when no dongle
is attached.
"""

import argparse
import queue
import sys
import threading
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

try:
    import keynub_licdongle as kn
except ModuleNotFoundError:
    # Running from a checkout, where the package is not installed.
    import os
    sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)),
                                    "..", "..", "bindings", "python"))
    import keynub_licdongle as kn

ANSWER_TIMEOUT_S = 30  # how long the server waits for the client's next reply


# ---- server: runs on your licence server, next to the write-auth key ----------------

class RemoteWrite:
    """One remote write, on its own thread.

    The SDK calls ``exchange`` for every message to the dongle and waits for the
    reply; the HTTP handler below feeds those messages to the client and the
    client's replies back in.
    """

    def __init__(self, key: bytes, record: str, value: bytes, allowed: set) -> None:
        self.key, self.record, self.value, self.allowed = key, record, value, allowed
        self.to_client: "queue.Queue" = queue.Queue()
        self.from_client: "queue.Queue" = queue.Queue()
        self.result = ""
        self.thread = threading.Thread(target=self._run, daemon=True)

    def exchange(self, request: bytes) -> bytes:
        self.to_client.put(request)
        try:
            return self.from_client.get(timeout=ANSWER_TIMEOUT_S)
        except queue.Empty:
            raise TimeoutError(f"the client did not answer within {ANSWER_TIMEOUT_S} s")

    def _run(self) -> None:
        try:
            with kn.LicenseDongleContext() as ctx:
                dongle = ctx.open_relayed(self.exchange)
                try:
                    # Which dongle is at the other end comes from its certificate,
                    # proven live. Your own records decide whether it may have this
                    # licence; here, a list given on the command line.
                    serial = dongle.verify_genuine().serial
                    if self.allowed and serial not in self.allowed:
                        raise PermissionError(f"dongle {serial} is not entitled to this licence")
                    with dongle.open_session() as session:
                        session.authorize_write(self.key)
                        session.write_record(self.record, self.value)
                    self.result = f"wrote '{self.record}' to dongle {serial}"
                finally:
                    dongle.close()
        except Exception as exc:  # reported to the client, and printed here
            self.result = f"failed: {exc}"
        finally:
            print(self.result)
            self.to_client.put(None)  # tells the handler the write is finished


def make_server(port: int, key: bytes, record: str, value: bytes, allowed: set):
    """An HTTP endpoint the client polls: each POST carries the dongle's last reply
    and returns the server's next request, or 204 once the write is finished."""
    state = {"job": None}

    class Handler(BaseHTTPRequestHandler):
        def do_POST(self) -> None:
            body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
            job = state["job"]
            if not body:  # a client starting
                if job is not None and job.thread.is_alive():
                    self.send_error(409, "a write is already in progress")
                    return
                job = state["job"] = RemoteWrite(key, record, value, allowed)
                job.thread.start()
            elif job is None:
                self.send_error(400, "no write in progress")
                return
            else:
                job.from_client.put(body)

            request = job.to_client.get()
            if request is None:
                self.send_response(204)
                self.send_header("X-KeyNub-Result", job.result)
                self.end_headers()
                return
            self.send_response(200)
            self.send_header("Content-Type", "application/octet-stream")
            self.send_header("Content-Length", str(len(request)))
            self.end_headers()
            self.wfile.write(request)

        def log_message(self, *_args) -> None:  # one line per write is enough
            pass

    return ThreadingHTTPServer(("127.0.0.1", port), Handler)


# ---- client: ships in your application, on the customer's machine ------------------

def relay_to(dongle: "kn.Dongle", server_url: str) -> str:
    """Carry the server's requests to ``dongle`` until the server is finished.

    Returns the server's result line.
    """
    reply = b""
    while True:
        req = urllib.request.Request(server_url.rstrip("/") + "/relay", data=reply,
                                     method="POST",
                                     headers={"Content-Type": "application/octet-stream"})
        with urllib.request.urlopen(req, timeout=ANSWER_TIMEOUT_S * 2) as answer:
            if answer.status == 204:
                return answer.headers.get("X-KeyNub-Result", "")
            request = answer.read()
        reply = dongle.relay(request)


def run_client(server_url: str) -> int:
    with kn.LicenseDongleContext() as ctx:
        if not ctx.enumerate():
            print("Connect a KeyNub dongle and re-run.")
            return 0
        with ctx.open() as dongle:
            print(f"dongle {dongle.get_serial()}: handing it to the licence server")
            print("server:", relay_to(dongle, server_url))

            # The dongle holds one session at a time, so the server's replaced any
            # session this application had open. Open a new one to carry on.
            with dongle.open_session() as session:
                for rec in session.list_records():
                    print(f"  record {rec.name}: {rec.size} bytes")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    roles = ap.add_subparsers(dest="role", required=True)
    srv = roles.add_parser("server", help="hold the key and perform the write")
    srv.add_argument("--key", required=True, type=Path,
                     help="your write-auth key, PKCS#8 DER (the one you rotated to)")
    srv.add_argument("--record", required=True, help="record name to write")
    srv.add_argument("--value", required=True, help="record content, as text")
    srv.add_argument("--allow", action="append", default=[], metavar="SERIAL",
                     help="only write to this dongle serial (repeatable)")
    srv.add_argument("--port", type=int, default=8750)
    cli = roles.add_parser("client", help="carry the server's messages to the local dongle")
    cli.add_argument("--server", default="http://127.0.0.1:8750")
    args = ap.parse_args()

    if args.role == "client":
        return run_client(args.server)

    httpd = make_server(args.port, args.key.read_bytes(), args.record,
                        args.value.encode("utf-8"), set(args.allow))
    print(f"waiting for a client on http://127.0.0.1:{args.port} (Ctrl+C to stop)")
    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        pass
    return 0


if __name__ == "__main__":
    sys.exit(main())
