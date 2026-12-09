import com.keynub.licdongle.Dongle;
import com.keynub.licdongle.GenuineResult;
import com.keynub.licdongle.LicenseDongleContext;
import com.keynub.licdongle.LicenseDongleException;
import com.keynub.licdongle.RelayExchange;
import com.keynub.licdongle.Session;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

/**
 * KeyNub SDK - Java sample: write a licence to a dongle on a customer's machine.
 *
 * Your licence server holds the write-auth key and decides what is written. The application on
 * the customer's machine only carries messages between the server and the dongle; they are
 * encrypted between the two ends, so it can neither read nor change them.
 *
 * The two halves normally run on two machines:
 *   server   ctx.openRelayed(exchange) and then the ordinary calls -- verifyGenuine,
 *            openSession, authorizeWrite, writeRecord. The exchange sends each request to the
 *            customer's application and returns its reply.
 *   client   for each request that arrives: dongle.relay(request), and send the reply back.
 *            It needs no key.
 *
 * Here both halves run in one program and the exchange calls the client half directly, so the
 * sample runs as it stands; the comment in serverWrite marks where the network goes.
 *
 * Run with the binding + JNA on the classpath, e.g. (from bindings/java after `mvn package`):
 *   javac -cp "target/keynub-licdongle-1.2.0.jar;&lt;jna.jar&gt;" ../../samples/java/RemoteWrite.java -d /tmp/s
 *   java  -cp "/tmp/s;target/keynub-licdongle-1.2.0.jar;&lt;jna.jar&gt;" RemoteWrite my-key.der license pro-48ch
 *
 * Targets real hardware; prints guidance and exits 0 when no dongle is attached.
 */
public final class RemoteWrite {

    // ---- client half: in your application, next to the dongle -------------------------

    static byte[] clientHandle(Dongle localDongle, byte[] request) {
        return localDongle.relay(request);
    }

    // ---- server half: on your licence server, next to the write-auth key ---------------

    static void serverWrite(LicenseDongleContext serverCtx, RelayExchange carry, byte[] key,
                            String record, String value) {
        // In production the exchange sends `request` to the customer's application (HTTPS, a
        // WebSocket, your own protocol), which calls clientHandle, and returns what it sends
        // back. Throw if no reply comes.
        try (Dongle remote = serverCtx.openRelayed(carry)) {
            // Which dongle is at the other end comes from its certificate, proven live.
            // Check it against your own records before writing.
            GenuineResult who = remote.verifyGenuine();
            System.out.println("server: talking to genuine dongle " + who.serial());

            try (Session session = remote.openSession()) {
                session.authorizeWrite(key);
                session.writeRecord(record, value.getBytes(StandardCharsets.UTF_8));
            }
            System.out.println("server: wrote '" + record + "'");
        }
    }

    public static void main(String[] args) throws Exception {
        if (args.length != 3) {
            System.err.println("usage: RemoteWrite <write-auth-key.der> <record> <value>");
            System.exit(2);
        }
        byte[] key = Files.readAllBytes(Path.of(args[0]));
        String record = args[1];

        try (LicenseDongleContext clientCtx = new LicenseDongleContext();
             LicenseDongleContext serverCtx = new LicenseDongleContext()) {
            if (clientCtx.enumerate().isEmpty()) {
                System.out.println("Connect a KeyNub dongle and re-run.");
                return;
            }

            try (Dongle localDongle = clientCtx.open()) {
                serverWrite(serverCtx, request -> clientHandle(localDongle, request), key, record, args[2]);

                // Back on the client: the server's session replaced any session this
                // application had, so open a new one to read what was written.
                try (Session session = localDongle.openSession()) {
                    String stored = new String(session.readRecord(record), StandardCharsets.UTF_8);
                    System.out.println("client: '" + record + "' now reads \"" + stored + "\"");
                }
            }
        } catch (LicenseDongleException e) {
            System.err.println("KeyNub error: " + e.getMessage());
            System.exit(1);
        }
    }
}
