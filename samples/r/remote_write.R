# KeyNub SDK - R sample: write a licence to a dongle on a customer's machine.
#
# Your licence server holds the write-auth key and decides what is written. The
# application on the customer's machine only carries messages between the server
# and the dongle; they are encrypted between the two ends, so it can neither read
# nor change them.
#
# The two halves normally run on two machines:
#
#   server   licd_open_relayed(ctx, exchange) and then the ordinary calls --
#            licd_verify_genuine, licd_with_session, licd_write_auth,
#            licd_record_write. The exchange sends each request to the
#            customer's application and returns its reply.
#   client   for each request that arrives: licd_relay(dongle, request), and
#            send the reply back. It needs no key.
#
# Here both halves run in one script and the exchange calls the client half
# directly, so the sample runs as it stands; the comment in server_write marks
# where the network goes.
#
#   Rscript remote_write.R my-key.der license pro-48ch
#
# Run from the checkout the package finds the native library in
# natives/<platform> on its own; elsewhere set KEYNUB_LICDONGLE_LIBRARY or call
# licd_library() first.
#
# Targets real hardware: with no dongle attached it prints guidance and exits 0.

library(KeyNubLicDongle)

read_key <- function(path) {
  if (!file.exists(path)) stop("cannot open ", path, call. = FALSE)
  readBin(path, "raw", file.size(path))
}

# ---- client half: in your application, next to the dongle -----------------------

client_handle <- function(local_dongle, request) {
  licd_relay(local_dongle, request)
}

# ---- server half: on your licence server, next to the write-auth key -------------

server_write <- function(server_ctx, carry, key, record, value) {
  # In production the exchange sends the request to the customer's application
  # (HTTPS, a WebSocket, your own protocol), which calls client_handle, and
  # returns what it sends back. Signal an error if no reply comes.
  remote <- licd_open_relayed(server_ctx, function(request) carry(request))
  on.exit(licd_close(remote))

  # Which dongle is at the other end comes from its certificate, proven live.
  # Check it against your own records before writing.
  cat(sprintf("server: talking to genuine dongle %s\n", licd_verify_genuine(remote)$serial))
  licd_with_session(remote, {
    licd_write_auth(remote, key)
    licd_record_write(remote, record, charToRaw(value))
  })
  cat(sprintf("server: wrote '%s'\n", record))
}

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 3) {
  message("usage: Rscript remote_write.R <write-auth-key.der> <record> <value>")
  quit(status = 2)
}
key <- read_key(args[1])
record <- args[2]

client_ctx <- licd_context()
server_ctx <- licd_context()
if (nrow(licd_enumerate(client_ctx)) == 0) {
  cat("Connect a KeyNub dongle and re-run.\n")
  licd_close(server_ctx)
  licd_close(client_ctx)
  quit(status = 0)
}

status <- tryCatch({
  local_dongle <- licd_open(client_ctx)
  server_write(server_ctx, function(request) client_handle(local_dongle, request),
               key, record, args[3])

  # Back on the client: the server's session replaced any session this script
  # had, so open a new one to read what was written.
  stored <- licd_with_session(local_dongle, licd_record_read(local_dongle, record))
  cat(sprintf("client: '%s' now reads \"%s\"\n", record, rawToChar(stored)))
  licd_close(local_dongle)
  0
}, licd_error = function(e) {
  message("KeyNub error: ", conditionMessage(e))
  1
})

licd_close(server_ctx)
licd_close(client_ctx)
quit(status = status)
