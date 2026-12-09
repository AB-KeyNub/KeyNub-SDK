using System.Text;
using KeyNub.LicenseDongle;

// KeyNub SDK - C# sample: write a licence to a dongle on a customer's machine.
//
// Your licence server holds the write-auth key and decides what is written. The
// application on the customer's machine only carries messages between the server
// and the dongle; they are encrypted between the two ends, so it can neither read
// nor change them.
//
// The two halves normally run on two machines:
//
//   server   ctx.OpenRelayed(exchange) and then the ordinary calls --
//            VerifyGenuine, OpenSession, AuthorizeWrite, WriteRecord. `exchange`
//            sends each request to the customer's application and returns its reply.
//   client   for each request that arrives: dongle.Relay(request), and send the
//            reply back. It needs no key.
//
// Here both halves run in one program and the exchange calls the client half
// directly, so the sample runs as it stands; the comment in ServerWrite marks
// where the network goes.
//
//   dotnet run --project samples/csharp/remote_write -- my-key.der license pro-48ch
//
// Targets real hardware; prints guidance and exits 0 when no dongle is attached.

if (args.Length != 3)
{
    Console.Error.WriteLine("usage: remote_write <write-auth-key.der> <record> <value>");
    return 2;
}

byte[] key = File.ReadAllBytes(args[0]);
string record = args[1];
string value = args[2];

try
{
    using var clientCtx = LicenseDongleContext.Create();
    using var serverCtx = LicenseDongleContext.Create();

    if (clientCtx.Enumerate().Count == 0)
    {
        Console.WriteLine("Connect a KeyNub dongle and re-run.");
        return 0;
    }

    using Dongle localDongle = clientCtx.Open();

    ServerWrite(serverCtx, request => ClientHandle(localDongle, request), key, record, value);

    // Back on the client: the server's session replaced any session this
    // application had, so open a new one to read what was written.
    using (Session session = localDongle.OpenSession())
    {
        string stored = Encoding.UTF8.GetString(session.ReadRecord(record));
        Console.WriteLine($"client: '{record}' now reads \"{stored}\"");
    }
}
catch (LicenseDongleException err)
{
    Console.Error.WriteLine($"KeyNub error: {err.Message}");
    return 1;
}
return 0;

// ---- client half: in your application, next to the dongle -----------------------

static byte[] ClientHandle(Dongle localDongle, byte[] request) => localDongle.Relay(request);

// ---- server half: on your licence server, next to the write-auth key -------------

static void ServerWrite(LicenseDongleContext serverCtx, Func<byte[], byte[]> carry, byte[] key,
    string record, string value)
{
    // In production the exchange sends `request` to the customer's application
    // (HTTPS, a WebSocket, your own protocol), which calls ClientHandle, and returns
    // what it sends back. Throw if no reply comes.
    using Dongle remote = serverCtx.OpenRelayed(request => carry(request));

    // Which dongle is at the other end comes from its certificate, proven live.
    // Check it against your own records before writing.
    GenuineResult who = remote.VerifyGenuine();
    Console.WriteLine($"server: talking to genuine dongle {who.Serial}");

    using Session session = remote.OpenSession();
    session.AuthorizeWrite(key);
    session.WriteRecord(record, Encoding.UTF8.GetBytes(value));
    Console.WriteLine($"server: wrote '{record}'");
}
