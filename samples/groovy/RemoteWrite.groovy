// KeyNub SDK - Groovy sample: write a licence to a dongle on a customer's machine.
//
// Your licence server holds the write-auth key and decides what is written. The
// application on the customer's machine only carries messages between the
// server and the dongle; they are encrypted between the two ends, so it can
// neither read nor change them.
//
// The two halves normally run on two machines:
//
//   server   context.openRelayed(exchange) and then the ordinary calls --
//            verifyGenuine, openSession, authorizeWrite, writeRecord. The
//            exchange sends each request to the customer's application and
//            returns its reply.
//   client   for each request that arrives: dongle.relay(request), and send
//            the reply back. It needs no key.
//
// Here both halves run in one script and the exchange calls the client half
// directly, so the sample runs as it stands; the comment in serverWrite marks
// where the network goes.
//
//     groovy samples/groovy/RemoteWrite.groovy my-key.der license pro-48ch
//
// Groovy 4 or later on Java 17 or later. Targets real hardware: with no dongle
// attached it prints guidance and exits 0.
@Grab('com.keynub:keynub-licdongle:1.2.0')
import com.keynub.licdongle.Dongle
import com.keynub.licdongle.LicenseDongleContext
import com.keynub.licdongle.LicenseDongleException
import com.keynub.licdongle.RelayExchange
import com.keynub.licdongle.Session

import java.nio.charset.StandardCharsets

// The Java binding loads the library named by the system property
// keynub.licdongle.library; in a clone it sits in natives/<platform>/.
static String libraryInClone() {
    String os = System.getProperty('os.name').toLowerCase()
    String arch = System.getProperty('os.arch').toLowerCase()
    String cpu = arch in ['amd64', 'x86_64'] ? 'x64' : arch in ['aarch64', 'arm64'] ? 'arm64' : 'x86'
    def (folder, file) = os.startsWith('windows') ? ["win-$cpu", 'keynub_licdongle.dll'] :
            (os.startsWith('mac') ? ["osx-$cpu", 'libkeynub_licdongle.dylib'] : ["linux-$cpu", 'libkeynub_licdongle.so'])
    for (File dir = new File(System.getProperty('user.dir')).absoluteFile; dir != null; dir = dir.parentFile) {
        File candidate = new File(dir, "natives/$folder/$file")
        if (candidate.isFile()) return candidate.path
    }
    return null
}

// ---- client half: in your application, next to the dongle -------------------

static byte[] clientHandle(Dongle localDongle, byte[] request) {
    localDongle.relay(request)
}

// ---- server half: on your licence server, next to the write-auth key ---------

static void serverWrite(LicenseDongleContext serverContext, RelayExchange carry, byte[] key,
                        String record, String value) {
    // In production the exchange sends the request to the customer's
    // application (HTTPS, a WebSocket, your own protocol), which calls
    // clientHandle, and returns what it sends back. Throw if no reply comes.
    serverContext.openRelayed(carry).withCloseable { Dongle remote ->
        // Which dongle is at the other end comes from its certificate, proven
        // live. Check it against your own records before writing.
        println "server: talking to genuine dongle ${remote.verifyGenuine().serial()}"
        remote.openSession().withCloseable { Session session ->
            session.authorizeWrite(key)
            session.writeRecord(record, value.getBytes(StandardCharsets.UTF_8))
        }
        println "server: wrote '$record'"
    }
}

if (args.length != 3) {
    println 'usage: RemoteWrite <write-auth-key.der> <record> <value>'
    System.exit(2)
}

String chosen = System.getenv('KEYNUB_LICDONGLE_LIBRARY') ?: libraryInClone()
if (chosen && !System.getProperty('keynub.licdongle.library')) {
    System.setProperty('keynub.licdongle.library', chosen)
}

try {
    byte[] key = new File(args[0]).bytes
    String record = args[1]
    new LicenseDongleContext().withCloseable { clientContext ->
        if (clientContext.enumerate().isEmpty()) {
            println 'Connect a KeyNub dongle and re-run.'
            return
        }
        new LicenseDongleContext().withCloseable { serverContext ->
            clientContext.open().withCloseable { Dongle localDongle ->
                serverWrite(serverContext, { byte[] request -> clientHandle(localDongle, request) } as RelayExchange,
                        key, record, args[2])

                // Back on the client: the server's session replaced any session
                // this script had, so open a new one to read what was written.
                localDongle.openSession().withCloseable { Session session ->
                    String stored = new String(session.readRecord(record), StandardCharsets.UTF_8)
                    println "client: '$record' now reads \"$stored\""
                }
            }
        }
    }
} catch (LicenseDongleException | IOException e) {
    println "KeyNub error: ${e.message}"
    System.exit(1)
}
