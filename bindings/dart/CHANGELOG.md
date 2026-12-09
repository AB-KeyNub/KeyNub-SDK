## 1.2.0

- `relay` passes a request from your licence server to the dongle and returns its reply, so the server can write to a dongle on a customer's machine while its write-auth key stays on the server.
- `openRelayed` opens a dongle on another machine for your licence server: every message to it goes through your exchange function, which carries it to `relay` on the customer's machine.
- `relayMax`: the largest relay request or reply, 4416 bytes.

## 1.1.1

- First release on pub.dev, at the version of the SDK it belongs to.
