# KeyNubLicDongle 1.2.0

* `licd_relay()` passes a request from your licence server to the dongle and returns its reply, so the server can write to a dongle on a customer's machine while its write-auth key stays on the server.
* `licd_open_relayed()` opens a dongle on another machine for your licence server: every message to it goes through your exchange function, which carries it to `licd_relay()` on the customer's machine.
* `licd_relay_max()`: the largest relay request or reply, 4416 bytes.

# KeyNubLicDongle 1.1.1

* First release on CRAN, at the version of the SDK it belongs to.
