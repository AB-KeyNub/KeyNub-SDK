// KeyNub SDK - Go sample: write a licence to a dongle on a customer's machine.
//
// Your licence server holds the write-auth key and decides what is written. The
// application on the customer's machine only carries messages between the server
// and the dongle; they are encrypted between the two ends, so it can neither read
// nor change them.
//
// The two halves normally run on two machines:
//
//	server   ctx.OpenRelayed(exchange) and then the ordinary calls --
//	         VerifyGenuine, OpenSession, AuthorizeWrite, WriteRecord. The
//	         exchange sends each request to the customer's application and
//	         returns its reply.
//	client   for each request that arrives: dongle.Relay(request), and send the
//	         reply back. It needs no key.
//
// Here both halves run in one program and the exchange calls the client half
// directly, so the sample runs as it stands; the comment in serverWrite marks
// where the network goes.
//
//	CGO_LDFLAGS="-L../../../build" go run . my-key.der license pro-48ch
//
// Targets real hardware: with no dongle attached it prints guidance and exits 0.
package main

import (
	"fmt"
	"os"

	keynub "github.com/AB-KeyNub/KeyNub-SDK/bindings/go"
)

// ---- client half: in your application, next to the dongle -----------------------

func clientHandle(localDongle *keynub.Dongle, request []byte) ([]byte, error) {
	return localDongle.Relay(request)
}

// ---- server half: on your licence server, next to the write-auth key -------------

func serverWrite(serverCtx *keynub.Context, carry keynub.RelayExchange, key []byte, record, value string) error {
	// In production the exchange sends the request to the customer's application
	// (HTTPS, a WebSocket, your own protocol), which calls clientHandle, and
	// returns what it sends back, or an error if no reply comes.
	remote, err := serverCtx.OpenRelayed(carry)
	if err != nil {
		return err
	}
	defer remote.Close()

	// Which dongle is at the other end comes from its certificate, proven live.
	// Check it against your own records before writing.
	who, err := remote.VerifyGenuine()
	if err != nil {
		return err
	}
	fmt.Printf("server: talking to genuine dongle %s\n", who.Serial)

	session, err := remote.OpenSession()
	if err != nil {
		return err
	}
	defer session.Close()
	if err := session.AuthorizeWrite(key); err != nil {
		return err
	}
	if err := session.WriteRecord(record, []byte(value)); err != nil {
		return err
	}
	fmt.Printf("server: wrote '%s'\n", record)
	return nil
}

func run(key []byte, record, value string) error {
	clientCtx, err := keynub.NewContext()
	if err != nil {
		return err
	}
	defer clientCtx.Close()
	serverCtx, err := keynub.NewContext()
	if err != nil {
		return err
	}
	defer serverCtx.Close()

	devices, err := clientCtx.Enumerate()
	if err != nil {
		return err
	}
	if len(devices) == 0 {
		fmt.Println("Connect a KeyNub dongle and re-run.")
		return nil
	}
	localDongle, err := clientCtx.Open("")
	if err != nil {
		return err
	}
	defer localDongle.Close()

	carry := func(request []byte) ([]byte, error) { return clientHandle(localDongle, request) }
	if err := serverWrite(serverCtx, carry, key, record, value); err != nil {
		return err
	}

	// Back on the client: the server's session replaced any session this
	// application had, so open a new one to read what was written.
	session, err := localDongle.OpenSession()
	if err != nil {
		return err
	}
	defer session.Close()
	stored, err := session.ReadRecord(record)
	if err != nil {
		return err
	}
	fmt.Printf("client: '%s' now reads %q\n", record, stored)
	return nil
}

func main() {
	if len(os.Args) != 4 {
		fmt.Fprintf(os.Stderr, "usage: %s <write-auth-key.der> <record> <value>\n", os.Args[0])
		os.Exit(2)
	}
	key, err := os.ReadFile(os.Args[1])
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(2)
	}
	if err := run(key, os.Args[2], os.Args[3]); err != nil {
		fmt.Fprintf(os.Stderr, "KeyNub error: %v\n", err)
		os.Exit(1)
	}
}
