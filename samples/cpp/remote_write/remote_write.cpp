// KeyNub SDK - C++ sample: write a licence to a dongle on a customer's machine.
//
// Your licence server holds the write-auth key and decides what is written. The
// application on the customer's machine only carries messages between the server
// and the dongle; they are encrypted between the two ends, so it can neither read
// nor change them.
//
// The two halves normally run on two machines:
//
//   server   ctx.openRelayed(exchange) and then the ordinary calls --
//            verifyGenuine, openSession, authorizeWrite, writeRecord. `exchange`
//            sends each request to the customer's application and returns its reply.
//   client   for each request that arrives: dongle.relay(request), and send the
//            reply back. It needs no key.
//
// Here both halves run in one program and the exchange calls the client half
// directly, so the sample runs as it stands; the comment in serverWrite marks
// where the network goes.
//
// Build it with the CMakeLists.txt beside this file (cmake -S . -B build &&
// cmake --build build), then run it with your write-auth key, a record name and
// the value to write:
//
//   ./remote_write my-key.der license pro-48ch
//
// Targets real hardware; prints guidance and exits 0 when no dongle is attached.

#include <fstream>
#include <iostream>
#include <iterator>
#include <string>

#include "licdongle.hpp"

static keynub::Bytes readKey(const std::string &path) {
    std::ifstream in(path.c_str(), std::ios::binary);
    if (!in) {
        throw std::runtime_error("cannot open " + path);
    }
    return keynub::Bytes((std::istreambuf_iterator<char>(in)),
                         std::istreambuf_iterator<char>());
}

// ---- client half: in your application, next to the dongle -----------------------

static keynub::Bytes clientHandle(keynub::Dongle &localDongle, const keynub::Bytes &request) {
    return localDongle.relay(request);
}

// ---- server half: on your licence server, next to the write-auth key -------------

static void serverWrite(keynub::Context &serverCtx, keynub::Dongle &localDongle,
                        const keynub::Bytes &key, const std::string &record,
                        const std::string &value) {
    keynub::Dongle remote = serverCtx.openRelayed([&](const keynub::Bytes &request) {
        // In production: send `request` to the customer's application (HTTPS, a
        // WebSocket, your own protocol), have it call clientHandle, and return what
        // it sends back. Throw if no reply comes.
        return clientHandle(localDongle, request);
    });

    // Which dongle is at the other end comes from its certificate, proven live.
    // Check it against your own records before writing.
    keynub::GenuineResult who = remote.verifyGenuine();
    std::cout << "server: talking to genuine dongle " << who.serial << "\n";

    keynub::Session session = remote.openSession();
    session.authorizeWrite(key);
    session.writeRecord(record, keynub::Bytes(value.begin(), value.end()));
    std::cout << "server: wrote '" << record << "'\n";
}

int main(int argc, char **argv) {
    if (argc != 4) {
        std::cerr << "usage: " << argv[0] << " <write-auth-key.der> <record> <value>\n";
        return 2;
    }

    try {
        const keynub::Bytes key = readKey(argv[1]);
        const std::string record = argv[2];

        keynub::Context clientCtx;
        keynub::Context serverCtx;
        if (clientCtx.enumerate().empty()) {
            std::cout << "Connect a KeyNub dongle and re-run.\n";
            return 0;
        }
        keynub::Dongle localDongle = clientCtx.open();

        serverWrite(serverCtx, localDongle, key, record, argv[3]);

        // Back on the client: the server's session replaced any session this
        // application had, so open a new one to read what was written.
        keynub::Session session = localDongle.openSession();
        keynub::Bytes stored = session.readRecord(record);
        std::cout << "client: '" << record << "' now reads \""
                  << std::string(stored.begin(), stored.end()) << "\"\n";
        return 0;
    } catch (const keynub::Error &err) {
        std::cerr << "KeyNub error: " << err.what() << "\n";
        return 1;
    } catch (const std::exception &err) {
        std::cerr << err.what() << "\n";
        return 2;
    }
}
