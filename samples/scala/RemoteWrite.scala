// KeyNub SDK - Scala sample: write a licence to a dongle on a customer's machine.
//
// Your licence server holds the write-auth key and decides what is written. The
// application on the customer's machine only carries messages between the
// server and the dongle; they are encrypted between the two ends, so it can
// neither read nor change them.
//
// The two halves normally run on two machines:
//
//   server   LicDongle.openRelayed(exchange) and then the ordinary calls --
//            verifyGenuine, withSession, authorizeWrite, write. The exchange
//            sends each request to the customer's application and returns its
//            reply.
//   client   for each request that arrives: dongle.relay(request), and send
//            the reply back. It needs no key.
//
// Here both halves run in one program and the exchange calls the client half
// directly, so the sample runs as it stands; the comment in serverWrite marks
// where the network goes.
//
//     scala-cli run samples/scala/RemoteWrite.scala -- my-key.der license pro-48ch
//
// Scala 3.3 or later on Java 17 or later. Targets real hardware: with no dongle
// attached it prints guidance and exits 0.

//> using scala 3.3
//> using dep com.keynub::keynub-licdongle-scala:1.2.0

import keynub.licdongle.*

import java.io.IOException
import java.nio.file.{Files, Path}

// ---- client half: in your application, next to the dongle -------------------

def clientHandle(localDongle: Dongle, request: Array[Byte]): Array[Byte] =
  localDongle.relay(request)

// ---- server half: on your licence server, next to the write-auth key ---------

def serverWrite(carry: Array[Byte] => Array[Byte], key: Array[Byte], record: String, value: String): Unit =
  // In production the exchange sends the request to the customer's application
  // (HTTPS, a WebSocket, your own protocol), which calls clientHandle, and
  // returns what it sends back. Throw if no reply comes.
  val remote = LicDongle.openRelayed(request => carry(request))
  try
    // Which dongle is at the other end comes from its certificate, proven live.
    // Check it against your own records before writing.
    println(s"server: talking to genuine dongle ${remote.verifyGenuine().serial}")
    remote.withSession { session =>
      session.authorizeWrite(key)
      session.write(record, value)
    }
    println(s"server: wrote '$record'")
  finally remote.close()

@main def remoteWrite(args: String*): Unit =
  if args.length != 3 then
    println("usage: RemoteWrite <write-auth-key.der> <record> <value>")
    sys.exit(2)
  try
    val key = Files.readAllBytes(Path.of(args(0)))
    val record = args(1)
    if LicDongle.devices.isEmpty then println("Connect a KeyNub dongle and re-run.")
    else
      LicDongle.withDongle { localDongle =>
        serverWrite(request => clientHandle(localDongle, request), key, record, args(2))

        // Back on the client: the server's session replaced any session this
        // program had, so open a new one to read what was written.
        val stored = localDongle.withSession(_.readString(record))
        println(s"client: '$record' now reads \"$stored\"")
      }
  catch
    case e: LicDongleError =>
      println(s"KeyNub error: ${e.getMessage}")
      sys.exit(1)
    case e: IOException =>
      println(s"KeyNub error: ${e.getMessage}")
      sys.exit(1)
