classdef Dongle < handle
%KEYNUB.DONGLE An open connection to a KeyNub license dongle.
%
%   Obtained from keynub.Context.open. Plaintext operations live here; anything
%   touching stored data needs an encrypted session (openSession).
%
%   See also keynub.Context, keynub.Session.

    properties (SetAccess = private)
        Context % the keynub.Context that opened this dongle
    end

    properties (Access = private)
        Handle = uint64(0);
        RelayState = []; % for a dongle from keynub.Context.openRelayed
    end

    properties (Dependent)
        LastRelayError % for a dongle from openRelayed: what the exchange last raised, or []
    end

    methods
        function obj = Dongle(context, nativeHandle, relayState)
            % Called by keynub.Context.open and openRelayed, not directly.
            obj.Context = context;
            obj.Handle = nativeHandle;
            if nargin > 2
                obj.RelayState = relayState;
            end
        end

        function err = get.LastRelayError(obj)
            err = [];
            if ~isempty(obj.RelayState) && isKey(obj.RelayState, 'error')
                err = obj.RelayState('error');
            end
        end

        function reply = relay(obj, request)
            %RELAY Passes one request from your licence server to this dongle (client side).
            %   Returns the dongle's reply (uint8). A request that is not exactly
            %   one complete message is refused with
            %   KeyNub:licdongle:invalidArgument before it reaches the dongle.
            %   This ends any session open on this dongle; open a new one once
            %   the server has finished.
            reply = keynub.internal.call('relay', obj.checkedHandle(), request);
        end

        function delete(obj)
            try
                obj.close();
            catch
                % See keynub.Context.delete: destructors must not throw.
            end
        end

        function close(obj)
            if obj.Handle ~= 0
                h = obj.Handle;
                obj.Handle = uint64(0);
                keynub.internal.call('close', h);
            end
        end

        function tf = isOpen(obj)
            tf = obj.Handle ~= 0;
        end

        function info = getInfo(obj)
            %GETINFO Plaintext device info, as a struct.
            %   protocolVersion  [major minor]
            %   firmwareVersion  [major minor patch]
            %   seReady       secure element responded
            %   provisioned      factory provisioning complete
            %   dataCapacity     bytes
            %   dataFree         bytes
            %   watchdogReboot   the dongle's PREVIOUS boot ended in a watchdog
            %                    timeout, i.e. the firmware hung and reset itself.
            %                    Worth logging: it is the only trace a field hang
            %                    leaves behind, and a power cycle clears it.
            %   isolated         the dongle confirmed at boot that its USB and
            %                    parsing code is fenced off from keys and
            %                    storage. Anything that is not a dongle reports false.
            %   writeAuthRotated the write-auth key has been rotated away from
            %                    the factory one. That key is public, so false
            %                    means this dongle takes writes from anyone
            %                    holding it.
            info = keynub.internal.call('get_info', obj.checkedHandle());
        end

        function serial = getSerial(obj)
            %GETSERIAL The dongle serial as hex, e.g. '04A1B2C3D4E5F6'.
            serial = keynub.internal.call('get_serial', obj.checkedHandle());
        end

        function result = verifyGenuine(obj)
            %VERIFYGENUINE Proves authenticity; errors if the dongle is not genuine.
            %   Validates the device certificate chain to the trusted root and
            %   checks a live ECDSA challenge-response, then returns a struct with
            %   genuine, serial and provisionedDate from the certificate.
            result = keynub.internal.call('verify_genuine', obj.checkedHandle());
        end

        function [tf, identifier] = isGenuine(obj)
            %ISGENUINE Non-throwing form of VERIFYGENUINE for a licence gate.
            %   Fails closed: every failure — no dongle, I/O error, invalid
            %   certificate — reports false. IDENTIFIER returns the underlying
            %   MATLAB error identifier ('' on success) when you need to tell a
            %   missing dongle from a rejected one.
            tf = false;
            identifier = '';
            try
                result = obj.verifyGenuine();
                tf = result.genuine;
            catch err
                identifier = err.identifier;
            end
        end

        function session = openSession(obj)
            %OPENSESSION Opens an encrypted session (ECDH / HKDF / AES-256-GCM).
            keynub.internal.call('session_open', obj.checkedHandle());
            session = keynub.Session(obj);
        end
    end

    methods (Hidden)
        function h = checkedHandle(obj)
            if obj.Handle == 0
                error('KeyNub:licdongle:closed', 'the dongle has been closed');
            end
            h = obj.Handle;
        end
    end
end
