#!/usr/bin/env ruby
# frozen_string_literal: true

# KeyNub SDK - Ruby sample: write a licence to a dongle on a customer's machine.
#
# Your licence server holds the write-auth key and decides what is written. The
# application on the customer's machine only carries messages between the server
# and the dongle; they are encrypted between the two ends, so it can neither read
# nor change them.
#
# The two halves normally run on two machines:
#
#   server   ctx.open_relayed { |request| ... } and then the ordinary calls --
#            verify_genuine!, session, authorize_write, write_record. The block
#            sends each request to the customer's application and returns its
#            reply.
#   client   for each request that arrives: dongle.relay(request), and send the
#            reply back. It needs no key.
#
# Here both halves run in one program and the exchange calls the client half
# directly, so the sample runs as it stands; the comment in server_write marks
# where the network goes.
#
#   gem install keynub_licdongle
#   ruby remote_write.rb my-key.der license pro-48ch
#
# Targets real hardware: with no dongle attached it prints guidance and exits 0.

begin
  require 'keynub_licdongle'
rescue LoadError
  # Running from a checkout, where the gem is not installed.
  $LOAD_PATH.unshift(File.expand_path('../../bindings/ruby/lib', __dir__))
  require 'keynub_licdongle'
end

# ---- client half: in your application, next to the dongle -----------------------

def client_handle(local_dongle, request)
  local_dongle.relay(request)
end

# ---- server half: on your licence server, next to the write-auth key -------------

def server_write(server_ctx, carry, key, record, value)
  # In production the block sends the request to the customer's application
  # (HTTPS, a WebSocket, your own protocol), which calls client_handle, and
  # returns what it sends back. Raise if no reply comes.
  remote = server_ctx.open_relayed { |request| carry.call(request) }
  begin
    # Which dongle is at the other end comes from its certificate, proven live.
    # Check it against your own records before writing.
    puts "server: talking to genuine dongle #{remote.verify_genuine![:serial]}"
    remote.session do |session|
      session.authorize_write(key)
      session.write_record(record, value)
    end
    puts "server: wrote '#{record}'"
  ensure
    remote.close
  end
end

def main(argv)
  if argv.length != 3
    warn 'usage: remote_write.rb <write-auth-key.der> <record> <value>'
    return 2
  end
  key = File.binread(argv[0])
  record = argv[1]

  KeyNubLicDongle::Context.open do |client_ctx|
    KeyNubLicDongle::Context.open do |server_ctx|
      if client_ctx.enumerate.empty?
        puts 'Connect a KeyNub dongle and re-run.'
        return 0
      end

      local_dongle = client_ctx.open
      begin
        server_write(server_ctx, ->(request) { client_handle(local_dongle, request) }, key, record, argv[2])

        # Back on the client: the server's session replaced any session this
        # application had, so open a new one to read what was written.
        local_dongle.session do |session|
          puts "client: '#{record}' now reads \"#{session.read_record(record)}\""
        end
      ensure
        local_dongle.close
      end
    end
  end
  0
rescue KeyNubLicDongle::Error => e
  warn "KeyNub error: #{e.message}"
  warn "  detail: #{e.detail}" unless e.detail.empty?
  1
end

exit(main(ARGV))
