function reply = relayExchange(exchange, state, request)
%KEYNUB.INTERNAL.RELAYEXCHANGE Calls a relay exchange for keynub.Context.openRelayed.
%
%   Not part of the supported API. Returns the reply as uint8, or, when the
%   exchange raised an error, int32 -5 (timeout) or -4 (I/O) for the MEX
%   gateway; the error itself goes into STATE('error').

try
    reply = exchange(request);
    if ~isa(reply, 'uint8')
        error('KeyNub:licdongle:invalidArgument', 'the relay exchange must return uint8');
    end
catch err
    state('error') = err; %#ok<NASGU> containers.Map is a handle
    if numel(err.identifier) >= 8 && strcmpi(err.identifier(end-7:end), ':timeout')
        reply = int32(-5);
    else
        reply = int32(-4);
    end
end
end
