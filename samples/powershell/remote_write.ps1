# KeyNub SDK - PowerShell sample: write a licence to a dongle on a customer's machine.
#
# Your licence server holds the write-auth key and decides what is written. The
# application on the customer's machine only carries messages between the server
# and the dongle; they are encrypted between the two ends, so it can neither
# read nor change them.
#
# The two halves normally run on two machines:
#
#   server   Connect-KeyNubDongle -Exchange { ... } and then the ordinary
#            commands -- Confirm-KeyNubDongle, Grant-KeyNubWriteAccess,
#            Write-KeyNubRecord. The exchange sends each request to the
#            customer's application and returns its reply.
#   client   for each request that arrives: Invoke-KeyNubRelay, and send the
#            reply back. It needs no key.
#
# Here both halves run in one script and the exchange calls the client half
# directly, so the sample runs as it stands; the comment in the exchange marks
# where the network goes.
#
#     Install-PSResource KeyNub.LicenseDongle      (or Install-Module KeyNub.LicenseDongle)
#     pwsh samples/powershell/remote_write.ps1 my-key.der license pro-48ch
#
# Runs on Windows PowerShell 5.1 and PowerShell 7. Targets real hardware: with
# no dongle attached it prints guidance and exits 0.

param(
    [Parameter(Mandatory)][string]$KeyPath,
    [Parameter(Mandatory)][string]$Record,
    [Parameter(Mandatory)][string]$Value
)

$ErrorActionPreference = 'Stop'
Import-Module KeyNub.LicenseDongle

# ---- client half: in your application, next to the dongle ----------------------

function Invoke-ClientHandle {
    param([byte[]]$Request)
    Invoke-KeyNubRelay -Dongle $script:LocalDongle -Request $Request
}

# ---- server half: on your licence server, next to the write-auth key -----------

function Invoke-ServerWrite {
    $remote = Connect-KeyNubDongle -Exchange {
        param($request)
        # In production: send $request to the customer's application (HTTPS, a
        # WebSocket, your own protocol), have it call Invoke-ClientHandle, and
        # return what it sends back. Throw if no reply comes.
        Invoke-ClientHandle -Request $request
    }
    try {
        # Which dongle is at the other end comes from its certificate, proven
        # live. Check it against your own records before writing.
        "server: talking to genuine dongle $((Confirm-KeyNubDongle -Dongle $remote).Serial)"
        Invoke-KeyNubSession $remote {
            param($session)
            Grant-KeyNubWriteAccess -Session $session -KeyPath $KeyPath
            Write-KeyNubRecord -Session $session -Name $Record -Value $Value -Confirm:$false
        }
        "server: wrote '$Record'"
    } finally {
        Disconnect-KeyNubDongle -Dongle $remote
    }
}

try {
    if (@(Get-KeyNubDongle).Count -eq 0) {
        'Connect a KeyNub dongle and re-run.'
        exit 0
    }
    $script:LocalDongle = Connect-KeyNubDongle
    try {
        Invoke-ServerWrite

        # Back on the client: the server's session replaced any session this
        # script had, so open a new one to read what was written.
        $stored = Invoke-KeyNubSession $script:LocalDongle {
            param($session)
            Read-KeyNubRecord -Session $session -Name $Record -AsString
        }
        "client: '$Record' now reads `"$stored`""
    } finally {
        Disconnect-KeyNubDongle -Dongle $script:LocalDongle
    }
} catch [KeyNub.LicenseDongle.LicenseDongleException] {
    "KeyNub error: $($_.Exception.Message)"
    exit 1
}
