--  KeyNub SDK - Ada sample: write a licence to a dongle on a customer's machine.
--
--  Your licence server holds the write-auth key and decides what is written.
--  The application on the customer's machine only carries messages between the
--  server and the dongle; they are encrypted between the two ends, so it can
--  neither read nor change them.
--
--  The two halves normally run on two machines:
--
--    server   Open_Relayed (Ctx, Remote, Carry'Access) and then the ordinary
--             calls -- Verify_Genuine, Session_Open, Authorize_Write,
--             Write_Record. Carry sends each request to the customer's
--             application and returns its reply.
--    client   for each request that arrives: Relay (Local_Dongle, Request),
--             and send the reply back. It needs no key.
--
--  Here both halves run in one program and Carry calls the client half
--  directly, so the sample runs as it stands; the comment in Carry marks
--  where the network goes.
--
--    alr build && ./bin/remote_write my-key.der license pro-48ch
--
--  Targets real hardware: with no dongle attached it prints guidance and exits 0.

with Ada.Command_Line;
with Ada.Directories;
with Ada.Exceptions;
with Ada.Streams.Stream_IO;
with Ada.Strings.Unbounded;
with Ada.Text_IO;

with KeyNub_LicDongle;

procedure Remote_Write is

   use Ada.Text_IO;
   use KeyNub_LicDongle;

   function Read_Key (Path : String) return Bytes is
      package SIO renames Ada.Streams.Stream_IO;
      File : SIO.File_Type;
      Size : constant Ada.Streams.Stream_Element_Offset :=
        Ada.Streams.Stream_Element_Offset (Ada.Directories.Size (Path));
      Data : Bytes (1 .. Size);
      Last : Ada.Streams.Stream_Element_Offset;
   begin
      SIO.Open (File, SIO.In_File, Path);
      SIO.Read (File, Data, Last);
      SIO.Close (File);
      return Data (1 .. Last);
   end Read_Key;

   Client_Ctx, Server_Ctx : aliased Context;
   Local_Dongle, Remote : Dongle;

   --  ---- client half: in your application, next to the dongle ---------------

   function Client_Handle (Request : Bytes) return Bytes is (Relay (Local_Dongle, Request));

   --  ---- server half: on your licence server, next to the write-auth key ----

   function Carry (Request : Bytes) return Bytes is
   begin
      --  In production: send Request to the customer's application (HTTPS, a
      --  WebSocket, your own protocol), have it call Client_Handle, and return
      --  what it sends back. Raise Relay_Timeout if no reply comes.
      return Client_Handle (Request);
   end Carry;

   procedure Server_Write (Key : Bytes; Record_Name, Value : String) is
   begin
      Open_Relayed (Server_Ctx, Remote, Carry'Unrestricted_Access);
      --  Which dongle is at the other end comes from its certificate, proven
      --  live. Check it against your own records before writing.
      Put_Line ("server: talking to genuine dongle "
                & Ada.Strings.Unbounded.To_String (Verify_Genuine (Remote).Serial));
      Session_Open (Remote);
      Authorize_Write (Remote, Key);
      Write_Record (Remote, Record_Name, Value);
      Session_Close (Remote);
      Close (Remote);
      Put_Line ("server: wrote '" & Record_Name & "'");
   end Server_Write;

begin
   if Ada.Command_Line.Argument_Count /= 3 then
      Put_Line (Standard_Error, "usage: remote_write <write-auth-key.der> <record> <value>");
      Ada.Command_Line.Set_Exit_Status (2);
      return;
   end if;
   declare
      Key : constant Bytes := Read_Key (Ada.Command_Line.Argument (1));
      Record_Name : constant String := Ada.Command_Line.Argument (2);
   begin
      Create (Client_Ctx);
      Create (Server_Ctx);
      if Enumerate (Client_Ctx)'Length = 0 then
         Put_Line ("Connect a KeyNub dongle and re-run.");
         return;
      end if;
      Open (Client_Ctx, Local_Dongle);

      Server_Write (Key, Record_Name, Ada.Command_Line.Argument (3));

      --  Back on the client: the server's session replaced any session this
      --  application had, so open a new one to read what was written.
      Session_Open (Local_Dongle);
      Put_Line ("client: '" & Record_Name & "' now reads """
                & To_String (Read_Record (Local_Dongle, Record_Name)) & """");
      Session_Close (Local_Dongle);
   end;
exception
   when E : others =>
      Put_Line (Standard_Error, "KeyNub error: " & Ada.Exceptions.Exception_Message (E));
      Ada.Command_Line.Set_Exit_Status (1);
end Remote_Write;
