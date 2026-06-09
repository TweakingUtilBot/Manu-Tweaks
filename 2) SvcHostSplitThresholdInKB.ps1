<#
.SYNOPSIS
  Automatically sets SvcHostSplitThresholdInKB based on installed physical RAM.

.NOTES
  - This script will relaunch itself with elevated privileges if needed.
  - Save as Set-SvcHostThreshold.ps1 and run. You can also run it from an elevated PowerShell prompt.
#>

# --- Auto-elevate to Administrator if needed ---
if (-not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "Not running as Administrator. Relaunching elevated..."
    Start-Process -FilePath pwsh -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

function ConvertTo-DwordHex($kb) {
    return '0x{0:X8}' -f $kb
}

# Map: physical GB -> threshold in KB
$thresholdMap = @{
    4  = 400000
    6  = 600000
    8  = 800000
    12 = 1200000
    16 = 1600000
    24 = 2400000
    32 = 3200000
    64 = 6400000
}

# Read total installed physical RAM (sum of all DIMMs)
try {
    $ramTotalBytes = (Get-CimInstance -ClassName Win32_PhysicalMemory | Measure-Object -Property Capacity -Sum).Sum
    if (-not $ramTotalBytes) {
        throw "Could not read physical memory capacity."
    }
    $ramGB = [math]::Floor($ramTotalBytes / 1GB)
    Write-Host "Installed physical RAM: $ramGB GB"
}
catch {
    Write-Host "ERROR: Failed to detect installed RAM: $_" -ForegroundColor Red
    Read-Host -Prompt "Press Enter to exit"
    exit 1
}

# Find highest threshold <= detected RAM
$availableThresholds = $thresholdMap.Keys | Where-Object { [int]$_ -le $ramGB } | Sort-Object {[int]$_} -Descending

if ($availableThresholds.Count -eq 0) {
    Write-Host "ERROR: No matching threshold available for detected RAM: $ramGB GB" -ForegroundColor Red
    Read-Host -Prompt "Press Enter to exit"
    exit 1
}

$closest = [int]$availableThresholds[0]
$kbValue = [int]$thresholdMap[$closest]
$hexValue = ConvertTo-DwordHex $kbValue

Write-Host "Setting threshold for $closest GB -> $kbValue KB ($hexValue)"

$regPath = "HKLM:\SYSTEM\CurrentControlSet\Control"
$regName = "SvcHostSplitThresholdInKB"

try {
    # Ensure path exists
    if (-not (Test-Path $regPath)) {
        New-Item -Path $regPath -Force | Out-Null
    }

    # Write the DWORD value (use integer)
    New-ItemProperty -Path $regPath -Name $regName -PropertyType DWord -Value $kbValue -Force | Out-Null

    Write-Host "SUCCESS: Registry value written. Please restart the system for changes to take effect." -ForegroundColor Green
}
catch {
    Write-Host "ERROR: Failed to write registry value: $_" -ForegroundColor Red
}

Read-Host -Prompt "Press Enter to exit"
