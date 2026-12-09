## KeyNub SDK - Nim sample: write a licence to a dongle on a customer's machine.
##
## Your licence server holds the write-auth key and decides what is written. The
## application on the customer's machine only carries messages between the server
## and the dongle; they are encrypted between the two ends, so it can neither read
## nor change them.
##
## The two halves normally run on two machines:
##
##   server   ctx.openRelayed(exchange) and then the ordinary calls --
##            verifyGenuine, openSession, authorizeWrite, writeRecord. The
##            exchange sends each request to the customer's application and
##            returns its reply.
##   client   for each request that arrives: dongle.relay(request), and send the
##            reply back. It needs no key.
##
## Here both halves run in one program and the exchange calls the client half
## directly, so the sample runs as it stands; the comment in serverWrite marks
## where the network goes.
##
## .. code-block::
##   nim c --path:../../bindings/nim -r remote_write.nim my-key.der license pro-48ch
##
## Targets real hardware: with no dongle attached it prints guidance and exits 0.

import std/[os, strformat]
import keynub_licdongle

proc readKey(path: string): seq[uint8] =
  let raw = readFile(path)
  result = newSeq[uint8](raw.len)
  if raw.len > 0:
    copyMem(addr result[0], unsafeAddr raw[0], raw.len)

# ---- client half: in your application, next to the dongle -----------------------

proc clientHandle(localDongle: Dongle; request: seq[uint8]): seq[uint8] =
  localDongle.relay(request)

# ---- server half: on your licence server, next to the write-auth key -------------

proc serverWrite(serverCtx: Context; carry: RelayProc; key: seq[uint8];
                 record, value: string) =
  # In production the exchange sends the request to the customer's application
  # (HTTPS, a WebSocket, your own protocol), which calls clientHandle, and returns
  # what it sends back. Raise if no reply comes.
  let remote = serverCtx.openRelayed(carry)
  defer: remote.close()

  # Which dongle is at the other end comes from its certificate, proven live.
  # Check it against your own records before writing.
  echo &"server: talking to genuine dongle {remote.verifyGenuine().serial}"
  let session = remote.openSession()
  defer: session.close()
  session.authorizeWrite(key)
  session.writeRecord(record, value)
  echo &"server: wrote '{record}'"

proc run(): int =
  if paramCount() != 3:
    stderr.writeLine "usage: remote_write <write-auth-key.der> <record> <value>"
    return 2
  let key = readKey(paramStr(1))
  let record = paramStr(2)

  let clientCtx = newContext()
  defer: clientCtx.close()
  let serverCtx = newContext()
  defer: serverCtx.close()

  if clientCtx.enumerateDongles().len == 0:
    echo "Connect a KeyNub dongle and re-run."
    return 0

  let localDongle = clientCtx.open()
  defer: localDongle.close()

  serverWrite(serverCtx, proc (request: seq[uint8]): seq[uint8] =
    clientHandle(localDongle, request), key, record, paramStr(3))

  # Back on the client: the server's session replaced any session this program
  # had, so open a new one to read what was written.
  let session = localDongle.openSession()
  defer: session.close()
  echo &"client: '{record}' now reads \"{cast[string](session.readRecord(record))}\""
  return 0

when isMainModule:
  try:
    quit(run())
  except LicenseDongleError as err:
    stderr.writeLine &"KeyNub error: {err.msg}"
    quit(1)
