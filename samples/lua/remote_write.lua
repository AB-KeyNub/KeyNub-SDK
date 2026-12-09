-- KeyNub SDK - Lua sample: write a licence to a dongle on a customer's machine.
--
-- Your licence server holds the write-auth key and decides what is written. The
-- application on the customer's machine only carries messages between the server
-- and the dongle; they are encrypted between the two ends, so it can neither read
-- nor change them.
--
-- The two halves normally run on two machines:
--
--   server   ctx:openRelayed(exchange) and then the ordinary calls --
--            verifyGenuine, openSession, authorizeWrite, writeRecord. The
--            exchange sends each request to the customer's application and
--            returns its reply.
--   client   for each request that arrives: dongle:relay(request), and send the
--            reply back. It needs no key.
--
-- Here both halves run in one program and the exchange calls the client half
-- directly, so the sample runs as it stands; the comment in serverWrite marks
-- where the network goes.
--
--   KEYNUB_LICDONGLE_LIBRARY=../../build/keynub_licdongle.dll \
--     luajit -e "package.path='../../bindings/lua/?.lua;'..package.path" \
--     remote_write.lua my-key.der license pro-48ch
--
-- Targets real hardware: with no dongle attached it prints guidance and exits 0.

local ok, keynub = pcall(require, 'keynub_licdongle')
if not ok then
  -- Running from a checkout, where the rock is not installed.
  local dir = debug.getinfo(1, 'S').source:match('^@(.*)[/\\][^/\\]*$') or '.'
  package.path = dir .. '/../../bindings/lua/?.lua;' .. package.path
  keynub = require('keynub_licdongle')
end

local function readKey(path)
    local f = assert(io.open(path, 'rb'), 'cannot open ' .. path)
    local der = f:read('*a')
    f:close()
    return der
end

-- ---- client half: in your application, next to the dongle ---------------------

local function clientHandle(localDongle, request)
    return localDongle:relay(request)
end

-- ---- server half: on your licence server, next to the write-auth key -----------

local function serverWrite(serverCtx, carry, key, record, value)
    -- In production the exchange sends the request to the customer's application
    -- (HTTPS, a WebSocket, your own protocol), which calls clientHandle, and
    -- returns what it sends back. Raise an error if no reply comes.
    local remote = serverCtx:openRelayed(function(request) return carry(request) end)

    -- Which dongle is at the other end comes from its certificate, proven live.
    -- Check it against your own records before writing.
    print('server: talking to genuine dongle ' .. remote:verifyGenuine().serial)
    local session = remote:openSession()
    session:authorizeWrite(key)
    session:writeRecord(record, value)
    session:close()
    remote:close()
    print("server: wrote '" .. record .. "'")
end

local function main(args)
    if #args ~= 3 then
        io.stderr:write('usage: remote_write.lua <write-auth-key.der> <record> <value>\n')
        return 2
    end
    local key, record, value = readKey(args[1]), args[2], args[3]

    local clientCtx = keynub.Context()
    local serverCtx = keynub.Context()
    if #clientCtx:enumerate() == 0 then
        print('Connect a KeyNub dongle and re-run.')
        serverCtx:close()
        clientCtx:close()
        return 0
    end

    local localDongle = clientCtx:open()
    serverWrite(serverCtx, function(request) return clientHandle(localDongle, request) end,
                key, record, value)

    -- Back on the client: the server's session replaced any session this
    -- application had, so open a new one to read what was written.
    local session = localDongle:openSession()
    print("client: '" .. record .. "' now reads \"" .. session:readRecord(record) .. '"')
    session:close()

    localDongle:close()
    serverCtx:close()
    clientCtx:close()
    return 0
end

local ok, result = pcall(main, { ... })
if not ok then
    io.stderr:write('KeyNub error: ' .. tostring(result) .. '\n')
    os.exit(1)
end
os.exit(result)
