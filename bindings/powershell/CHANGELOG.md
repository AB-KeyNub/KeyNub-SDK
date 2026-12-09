## 1.2.0

- `Invoke-KeyNubRelay` passes a request from your licence server to the dongle and returns its reply, so the server can write to a dongle on a customer's machine while its write-auth key stays on the server.
- `Connect-KeyNubDongle -Exchange` opens a dongle on another machine for your licence server: every message to it goes through your exchange function, which carries it to `Invoke-KeyNubRelay` on the customer's machine.

## 1.1.1

- First release, at the version of the SDK it belongs to.
