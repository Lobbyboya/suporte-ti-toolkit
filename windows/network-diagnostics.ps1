<#
.SYNOPSIS
    Layered network check: adapter, gateway, DNS and internet.

.DESCRIPTION
    Tests the connection from the inside out and shows which steps fail and
    what to check. Read-only: does not change any settings on the machine.

.PARAMETER Target
    Host used in the DNS and internet tests. Default: www.microsoft.com

.EXAMPLE
    .\network-diagnostics.ps1

.EXAMPLE
    .\network-diagnostics.ps1 -Target server.company.local
#>
param(
    [string]$Target = "www.microsoft.com"
)

$failed = $false

function Write-Result {
    param([string]$Step, [bool]$Ok, [string]$Detail, [string]$Hint)
    if ($Ok) {
        Write-Host ("[ OK  ] {0}: {1}" -f $Step, $Detail) -ForegroundColor Green
    } else {
        Write-Host ("[FAIL ] {0}: {1}" -f $Step, $Detail) -ForegroundColor Red
        if ($Hint) { Write-Host ("        Check: {0}" -f $Hint) -ForegroundColor Yellow }
    }
}

function Test-Ping {
    param([string]$Address)
    # Test-Connection takes different parameters in PowerShell 5.1 and 7; ping.exe exists in both.
    $null = & ping.exe -n 2 -w 1500 $Address
    return ($LASTEXITCODE -eq 0)
}

Write-Host ""
Write-Host ("Network diagnostics - {0} - {1}" -f $env:COMPUTERNAME, (Get-Date -Format "yyyy-MM-dd HH:mm"))
Write-Host ""

# 1. Active network adapter with an IPv4 address
$config = Get-NetIPConfiguration |
    Where-Object { $_.NetAdapter.Status -eq "Up" -and $_.IPv4Address } |
    Sort-Object { if ($_.IPv4DefaultGateway) { 0 } else { 1 } } |
    Select-Object -First 1

if (-not $config) {
    Write-Result "Network adapter" $false "no active adapter with an IPv4 address" "network cable or Wi-Fi connected; adapter enabled in ncpa.cpl"
    exit 1
}

$ip = $config.IPv4Address[0].IPAddress
if ($ip -like "169.254.*") {
    Write-Result "Network adapter" $false ("{0} with automatic IP {1}" -f $config.InterfaceAlias, $ip) "the machine got no IP from DHCP: test the cable/switch port and run ipconfig /renew"
    exit 1
}
Write-Result "Network adapter" $true ("{0} with IP {1}" -f $config.InterfaceAlias, $ip)

# 2. Gateway (local network router)
$gateway = $null
if ($config.IPv4DefaultGateway) { $gateway = $config.IPv4DefaultGateway[0].NextHop }

if (-not $gateway) {
    Write-Result "Gateway" $false "no gateway configured" "static IP set without a gateway, or incomplete DHCP"
    $failed = $true
} elseif (Test-Ping $gateway) {
    Write-Result "Gateway" $true ("{0} responds" -f $gateway)
} else {
    # Some routers do not answer ping, so the test continues.
    Write-Result "Gateway" $false ("{0} does not answer ping" -f $gateway) "router is on; cable between the machine and the switch; other machines on the same network"
    $failed = $true
}

# 3. DNS
$dnsOk = $false
try {
    $answer = Resolve-DnsName -Name $Target -Type A -ErrorAction Stop |
        Where-Object { $_.IPAddress } | Select-Object -First 1
    if ($answer) {
        $dnsOk = $true
        Write-Result "DNS" $true ("{0} resolves to {1}" -f $Target, $answer.IPAddress)
    }
} catch {
    $dnsOk = $false
}
if (-not $dnsOk) {
    $servers = ($config.DNSServer | Where-Object { $_.AddressFamily -eq 2 } | ForEach-Object { $_.ServerAddresses }) -join ", "
    Write-Result "DNS" $false ("could not resolve {0} (servers: {1})" -f $Target, $servers) "DNS server set on the adapter; try ipconfig /flushdns"
    $failed = $true
}

# 4. Internet access (HTTPS, because many sites block ping)
if ($dnsOk) {
    $port = Test-NetConnection -ComputerName $Target -Port 443 -WarningAction SilentlyContinue
    if ($port.TcpTestSucceeded) {
        Write-Result "Internet" $true ("HTTPS connection to {0} works" -f $Target)
    } else {
        Write-Result "Internet" $false ("no HTTPS connection to {0}" -f $Target) "firewall, proxy or provider link"
        $failed = $true
    }
}

Write-Host ""
if ($failed) {
    Write-Host "Result: at least one failure. Start with the first one listed." -ForegroundColor Yellow
    exit 1
}
Write-Host "Result: network working at all four steps." -ForegroundColor Green
exit 0
