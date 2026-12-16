# Prints this machine's hardware as a Markdown section for the README's Hardware table.
# Windows PowerShell 5.1 or PowerShell 7. No serial numbers or MAC addresses.
# Run:  irm https://raw.githubusercontent.com/dreinhardt89/homelab-platform/main/scripts/inventory.ps1 | iex
# The output is also copied to the clipboard: paste it to Claude.

$ErrorActionPreference = 'SilentlyContinue'
$lines = New-Object System.Collections.Generic.List[string]
function Add($s) { $lines.Add($s) }

$cs   = Get-CimInstance Win32_ComputerSystem
$bios = Get-CimInstance Win32_BIOS
$os   = Get-CimInstance Win32_OperatingSystem
$cpu  = Get-CimInstance Win32_Processor | Select-Object -First 1

Add "### $env:COMPUTERNAME"
Add ""
Add "- **Model:** $($cs.Manufacturer) $($cs.Model)"
Add "- **Firmware date (about the model year):** $($bios.ReleaseDate.ToString('yyyy-MM-dd'))"
Add "- **OS:** $($os.Caption) $($os.Version)"
$virt = if ($cpu.VirtualizationFirmwareEnabled) { 'enabled' } else { 'off or unknown' }
Add "- **CPU:** $($cpu.Name.Trim()), $($cpu.NumberOfCores) cores / $($cpu.NumberOfLogicalProcessors) threads, virtualization: $virt"

$dimms = Get-CimInstance Win32_PhysicalMemory
$slots = (Get-CimInstance Win32_PhysicalMemoryArray | Measure-Object MemoryDevices -Sum).Sum
$totalGB = [math]::Round((($dimms | Measure-Object Capacity -Sum).Sum) / 1GB, 1)
$speed = ($dimms | Select-Object -First 1).ConfiguredClockSpeed
Add "- **RAM:** $totalGB GB"
Add "  - Modules: $(@($dimms).Count) of $slots slots, $(($dimms | ForEach-Object { [math]::Round($_.Capacity / 1GB) }) -join ' + ') GB, $speed MT/s"

Add "- **Disks:**"
foreach ($d in Get-PhysicalDisk) {
  Add "  - $([math]::Round($d.Size / 1GB)) GB $($d.MediaType) ($($d.BusType)) $($d.FriendlyName)"
}

Add "- **GPU:**"
foreach ($g in Get-CimInstance Win32_VideoController) { Add "  - $($g.Name)" }
$smi = Get-Command nvidia-smi -ErrorAction SilentlyContinue
if ($smi) {
  & nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader | ForEach-Object { Add "  - nvidia-smi: $_" }
}

Add "- **Network:**"
foreach ($n in Get-NetAdapter -Physical) {
  $kind = if ($n.PhysicalMediaType -match '802.11|Wireless') { 'Wi-Fi' } else { 'Ethernet' }
  $link = if ($n.Status -eq 'Up') { $n.LinkSpeed } else { 'no link' }
  Add "  - $($n.Name): $kind, $($n.InterfaceDescription), $link"
}

Add "- **Thunderbolt / USB4:**"
$tb = Get-PnpDevice -PresentOnly | Where-Object { $_.FriendlyName -match 'Thunderbolt|USB4' } | Select-Object -ExpandProperty FriendlyName -Unique
if ($tb) { $tb | ForEach-Object { Add "  - $_" } } else { Add "  - none found" }
Add "- **Free ports (count them yourself):** Ethernet: ?, USB-C/Thunderbolt: ?"

$text = $lines -join "`n"
$text
$text | Set-Clipboard
Write-Host "`nCopied to the clipboard."
