function status = remote_write(keyFile, recordName, value)
%REMOTE_WRITE Write a licence to a KeyNub dongle on a customer's machine.
%
%   Your licence server holds the write-auth key and decides what is
%   written. The application on the customer's machine only carries messages
%   between the server and the dongle; they are encrypted between the two
%   ends, so it can neither read nor change them.
%
%   The two halves normally run on two machines:
%
%     server   ctx.openRelayed(exchange) and then the ordinary calls --
%              verifyGenuine, openSession, authorizeWrite, writeRecord. The
%              exchange sends each request to the customer's application and
%              returns its reply.
%     client   for each request that arrives: dongle.relay(request), and send
%              the reply back. It needs no key.
%
%   Here both halves run in one function and the exchange calls the client
%   half directly, so the sample runs as it stands; the comment in
%   serverWrite marks where the network goes.
%
%   Run it with the binding folder on the path:
%       addpath('<SDK>/bindings/matlab');
%       remote_write('my-key.der', 'license', 'pro-48ch')
%
%   Targets real hardware: with no dongle attached it prints guidance and
%   returns 0.

key = readKey(keyFile);

clientCtx = keynub.Context();
serverCtx = keynub.Context();
if isempty(clientCtx.enumerate())
    fprintf('Connect a KeyNub dongle and re-run.\n');
    status = 0;
    return
end

localDongle = clientCtx.open(); % first dongle; pass a serial to pick a specific one

serverWrite(serverCtx, @(request) clientHandle(localDongle, request), key, recordName, value);

% Back on the client: the server's session replaced any session this
% application had, so open a new one to read what was written.
session = localDongle.openSession();
stored = session.readRecord(recordName);
session.close();
fprintf('client: ''%s'' now reads "%s"\n', recordName, char(stored(:)'));
localDongle.close();
status = 0;
end

% ---- client half: in your application, next to the dongle -------------------

function reply = clientHandle(localDongle, request)
reply = localDongle.relay(request);
end

% ---- server half: on your licence server, next to the write-auth key ---------

function serverWrite(serverCtx, carry, key, recordName, value)
% In production the exchange sends the request to the customer's application
% (HTTPS, a WebSocket, your own protocol), which calls clientHandle, and
% returns what it sends back. Raise an error if no reply comes.
remote = serverCtx.openRelayed(@(request) carry(request));
cleanup = onCleanup(@() remote.close());

% Which dongle is at the other end comes from its certificate, proven live.
% Check it against your own records before writing.
who = remote.verifyGenuine();
fprintf('server: talking to genuine dongle %s\n', who.serial);

session = remote.openSession();
session.authorizeWrite(key);
session.writeRecord(recordName, uint8(value));
session.close();
fprintf('server: wrote ''%s''\n', recordName);
end

function der = readKey(path)
%READKEY The DER file as a uint8 column vector, which is what the binding wants.
fid = fopen(path, 'rb');
if fid < 0
    error('KeyNub:sample:cannotOpen', 'cannot open %s', path);
end
cleanup = onCleanup(@() fclose(fid));
der = fread(fid, inf, '*uint8');
end
