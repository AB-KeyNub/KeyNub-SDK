{ KeyNub SDK - Delphi/FPC sample: write a licence to a dongle on a customer's machine.

  Your licence server holds the write-auth key and decides what is written. The
  application on the customer's machine only carries messages between the server
  and the dongle; they are encrypted between the two ends, so it can neither read
  nor change them.

  The two halves normally run on two machines:

    server   licd_open_relayed(ctx, Carry, ...) and then the ordinary calls --
             licd_verify_genuine, licd_session_open, licd_write_auth,
             licd_record_write. Carry sends each request to the customer's
             application and returns its reply.
    client   for each request that arrives: licd_relay_forward(dongle, ...), and
             send the reply back. It needs no key.

  Here both halves run in one program and Carry calls the client half directly,
  so the sample runs as it stands; the comment in Carry marks where the network
  goes.

  Build (Delphi): dcc32 RemoteWrite.dpr -U..\..\bindings\delphi
  Build (FPC):    fpc -Mdelphi -Fu..\..\bindings\delphi RemoteWrite.dpr
  Run:            RemoteWrite my-key.der license pro-48ch

  Targets real hardware; prints guidance and exits 0 when no dongle is attached. }
program RemoteWrite;

{$IFDEF FPC}{$MODE DELPHI}{$ENDIF}
{$APPTYPE CONSOLE}

uses
  {$IFDEF FPC}SysUtils, Classes{$ELSE}System.SysUtils, System.Classes{$ENDIF},
  LicDongle;

{ The DER file as a byte array, which is what licd_write_auth takes. }
function ReadKey(const path: string): TBytes;
var
  stream: TFileStream;
begin
  Result := nil;
  stream := TFileStream.Create(path, fmOpenRead or fmShareDenyWrite);
  try
    SetLength(Result, stream.Size);
    if stream.Size > 0 then
      stream.ReadBuffer(Result[0], stream.Size);
  finally
    stream.Free;
  end;
  if Length(Result) = 0 then
    raise Exception.CreateFmt('%s is empty', [path]);
end;

{ ---- client half: in your application, next to the dongle ------------------- }

var
  LocalDongle: TLicdDevice;

function ClientHandle(request: PByte; request_len: NativeUInt; response: PByte;
  response_cap: NativeUInt; out response_len: NativeUInt): Integer;
begin
  Result := licd_relay_forward(LocalDongle, request, request_len, response, response_cap,
    response_len);
end;

{ ---- server half: on your licence server, next to the write-auth key --------- }

function Carry(request: PByte; request_len: NativeUInt; response: PByte;
  response_cap: NativeUInt; out response_len: NativeUInt; user: Pointer): Integer; cdecl;
begin
  { In production: send request to the customer's application (HTTPS, a
    WebSocket, your own protocol), have it call ClientHandle, and copy what it
    sends back into response. Return LICD_E_IO or LICD_E_TIMEOUT if no reply
    comes, and never let an exception leave this function. }
  try
    Result := ClientHandle(request, request_len, response, response_cap, response_len);
  except
    response_len := 0;
    Result := LICD_E_IO;
  end;
end;

function ServerWrite(serverCtx: TLicdCtx; const key: TBytes; const recordName,
  value: AnsiString): Integer;
var
  remote: TLicdDevice;
  who: TLicdGenuineResult;
begin
  Result := licd_open_relayed(serverCtx, Carry, nil, remote);
  if Result <> LICD_OK then
    Exit;
  try
    { Which dongle is at the other end comes from its certificate, proven live.
      Check it against your own records before writing. }
    Result := licd_verify_genuine(remote, who);
    if Result <> LICD_OK then
      Exit;
    WriteLn('server: talking to genuine dongle ', StrPas(PAnsiChar(@who.serial[0])));
    Result := licd_session_open(remote);
    if Result <> LICD_OK then
      Exit;
    Result := licd_write_auth(remote, @key[0], Length(key));
    if Result = LICD_OK then
      Result := licd_record_write(remote, PAnsiChar(recordName), PAnsiChar(value),
        Length(value), nil, nil);
    if Result = LICD_OK then
      WriteLn('server: wrote ''', recordName, '''');
    licd_session_close(remote);
  finally
    licd_close(remote);
  end;
end;

var
  clientCtx, serverCtx: TLicdCtx;
  list: PLicdDeviceInfo;
  count: NativeUInt;
  key: TBytes;
  recordName, value: AnsiString;
  buf: array[0..255] of AnsiChar;
  len, total: LongWord;
  rc: Integer;
begin
  if ParamCount <> 3 then
  begin
    WriteLn('usage: RemoteWrite <write-auth-key.der> <record> <value>');
    Halt(2);
  end;

  try
    key := ReadKey(ParamStr(1));
  except
    on E: Exception do
    begin
      WriteLn(E.Message);
      Halt(2);
    end;
  end;
  recordName := AnsiString(ParamStr(2));
  value := AnsiString(ParamStr(3));

  if (licd_init(clientCtx) <> LICD_OK) or (licd_init(serverCtx) <> LICD_OK) then
  begin
    WriteLn('licd_init failed');
    Halt(1);
  end;
  try
    if licd_enumerate(clientCtx, list, count) <> LICD_OK then
    begin
      WriteLn('enumerate failed');
      Halt(1);
    end;
    licd_free_device_list(list, count);
    if count = 0 then
    begin
      WriteLn('Connect a KeyNub dongle and re-run.');
      Halt(0);
    end;

    rc := licd_open(clientCtx, nil, LocalDongle);
    if rc <> LICD_OK then
    begin
      WriteLn('open: ', StrPas(licd_strerror(rc)));
      Halt(1);
    end;
    try
      rc := ServerWrite(serverCtx, key, recordName, value);
      if rc <> LICD_OK then
      begin
        WriteLn('remote write failed: ', StrPas(licd_strerror(rc)),
                ' (', StrPas(licd_error_detail(serverCtx)), ')');
        Halt(1);
      end;

      { Back on the client: the server's session replaced any session this
        application had, so open a new one to read what was written. }
      rc := licd_session_open(LocalDongle);
      if rc = LICD_OK then
        rc := licd_record_read(LocalDongle, PAnsiChar(recordName), 0, @buf[0], SizeOf(buf),
          len, total, nil, nil);
      if rc <> LICD_OK then
      begin
        WriteLn('reading it back failed: ', StrPas(licd_strerror(rc)));
        Halt(1);
      end;
      SetString(value, PAnsiChar(@buf[0]), len);
      WriteLn('client: ''', recordName, ''' now reads "', value, '"');
      licd_session_close(LocalDongle);
    finally
      licd_close(LocalDongle);
    end;
  finally
    licd_free(serverCtx);
    licd_free(clientCtx);
  end;
end.
