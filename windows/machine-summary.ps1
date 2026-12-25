<#
.SYNOPSIS
    Machine summary for opening or escalating a ticket.

.DESCRIPTION
    Puts what support usually asks first on one screen: system, uptime,
    memory, disk space and the processes using the most memory. Flags with
    WARNING what usually causes slowness.
    Read-only: does not change any settings on the machine.

.PARAMETER Save
    Path of a .txt file to save the summary to and attach to the ticket.

.EXAMPLE
    .\machine-summary.ps1

.EXAMPLE
    .\machine-summary.ps1 -Save C:\Temp\summary.txt
#>
param(
    [string]$Save
)

$lines = New-Object System.Collections.Generic.List[string]
$warnings = New-Object System.Collections.Generic.List[string]

$os = Get-CimInstance Win32_OperatingSystem
$pc = Get-CimInstance Win32_ComputerSystem

$uptime = (Get-Date) - $os.LastBootUpTime
$memTotalGb = [math]::Round($os.TotalVisibleMemorySize / 1MB, 1)
$memFreeGb = [math]::Round($os.FreePhysicalMemory / 1MB, 1)
$memUsedPct = [math]::Round((1 - ($os.FreePhysicalMemory / $os.TotalVisibleMemorySize)) * 100)

$lines.Add(("Machine summary - {0}" -f (Get-Date -Format "yyyy-MM-dd HH:mm")))
$lines.Add("")
$lines.Add(("Computer : {0}" -f $env:COMPUTERNAME))
$lines.Add(("User     : {0}" -f $env:USERNAME))
$lines.Add(("Model    : {0} {1}" -f $pc.Manufacturer, $pc.Model))
$lines.Add(("System   : {0} (build {1})" -f $os.Caption, $os.BuildNumber))
$lines.Add(("Uptime   : {0} days and {1} hours" -f $uptime.Days, $uptime.Hours))
$lines.Add(("Memory   : {0} GB free of {1} GB ({2}% used)" -f $memFreeGb, $memTotalGb, $memUsedPct))

if ($uptime.Days -ge 7) { $warnings.Add("Machine on for 7 days or more: restart before looking into slowness.") }
if ($memUsedPct -ge 90) { $warnings.Add("Memory at 90% or more: see the processes below.") }

$lines.Add("")
$lines.Add("Disks:")
Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
    $freeGb = [math]::Round($_.FreeSpace / 1GB, 1)
    $totalGb = [math]::Round($_.Size / 1GB, 1)
    $freePct = [math]::Round(($_.FreeSpace / $_.Size) * 100)
    $lines.Add(("  {0}  {1} GB free of {2} GB ({3}% free)" -f $_.DeviceID, $freeGb, $totalGb, $freePct))
    if ($freePct -lt 10) { $warnings.Add(("Disk {0} has less than 10% free." -f $_.DeviceID)) }
}

$lines.Add("")
$lines.Add("Processes using the most memory:")
Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 5 | ForEach-Object {
    $lines.Add(("  {0,-30} {1,8} MB" -f $_.ProcessName, [math]::Round($_.WorkingSet64 / 1MB)))
}

$lines.Add("")
if ($warnings.Count -eq 0) {
    $lines.Add("No warnings.")
} else {
    foreach ($a in $warnings) { $lines.Add(("WARNING: {0}" -f $a)) }
}

$lines | ForEach-Object { Write-Host $_ }

if ($Save) {
    $lines | Set-Content -Path $Save -Encoding UTF8
    Write-Host ""
    Write-Host ("Summary saved to {0}" -f $Save)
}
