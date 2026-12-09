# KeyNub SDK - Julia sample: write a licence to a dongle on a customer's machine.
#
# Your licence server holds the write-auth key and decides what is written. The
# application on the customer's machine only carries messages between the server
# and the dongle; they are encrypted between the two ends, so it can neither read
# nor change them.
#
# The two halves normally run on two machines:
#
#   server   open_relayed(ctx) do request ... end and then the ordinary calls --
#            verify_genuine, session, authorize_write, write_record. The block
#            sends each request to the customer's application and returns its
#            reply.
#   client   for each request that arrives: relay(dongle, request), and send the
#            reply back. It needs no key.
#
# Here both halves run in one program and the exchange calls the client half
# directly, so the sample runs as it stands; the comment in server_write marks
# where the network goes.
#
#   KEYNUB_LICDONGLE_LIBRARY=../../build/libkeynub_licdongle.so \
#     julia --project=../../bindings/julia remote_write.jl my-key.der license pro-48ch
#
# Targets real hardware: with no dongle attached it prints guidance and exits 0.

if Base.find_package("KeyNubLicenseDongle") === nothing
    # Running from a checkout, where the package is not installed.
    push!(LOAD_PATH, joinpath(@__DIR__, "..", "..", "bindings", "julia"))
end
using KeyNubLicenseDongle

# ---- client half: in your application, next to the dongle -----------------------

client_handle(local_dongle, request) = relay(local_dongle, request)

# ---- server half: on your licence server, next to the write-auth key -------------

function server_write(server_ctx, carry, key, record, value)
    # In production the block sends the request to the customer's application
    # (HTTPS, a WebSocket, your own protocol), which calls client_handle, and
    # returns what it sends back. Throw if no reply comes.
    remote = open_relayed(server_ctx) do request
        carry(request)
    end
    try
        # Which dongle is at the other end comes from its certificate, proven live.
        # Check it against your own records before writing.
        println("server: talking to genuine dongle $(verify_genuine(remote).serial)")
        session(remote) do s
            authorize_write(s, key)
            write_record(s, record, Vector{UInt8}(value))
        end
        println("server: wrote '$record'")
    finally
        close(remote)
    end
end

function main(args)
    if length(args) != 3
        println(stderr, "usage: julia remote_write.jl <write-auth-key.der> <record> <value>")
        return 2
    end
    key = read(args[1])
    record, value = args[2], args[3]

    client_ctx = Context()
    server_ctx = Context()
    try
        if isempty(enumerate_dongles(client_ctx))
            println("Connect a KeyNub dongle and re-run.")
            return 0
        end
        local_dongle = open_dongle(client_ctx)
        try
            server_write(server_ctx, request -> client_handle(local_dongle, request), key, record, value)

            # Back on the client: the server's session replaced any session this
            # program had, so open a new one to read what was written.
            session(local_dongle) do s
                println("client: '$record' now reads \"$(String(read_record(s, record)))\"")
            end
        finally
            close(local_dongle)
        end
    catch e
        e isa LicenseDongleError || rethrow()
        println(stderr, "KeyNub error: $e")
        return 1
    finally
        close(server_ctx)
        close(client_ctx)
    end
    return 0
end

exit(main(ARGS))
