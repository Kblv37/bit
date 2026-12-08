param(
    [string]$DistroName = "Debian",
    [string]$MenuTitle = "Open in bit",
    [switch]$Uninstall
)
$paths = @(
    "HKCU:\Software\Classes\Directory\shell\OpenWSL_bit",
    "HKCU:\Software\Classes\Directory\Background\shell\OpenWSL_bit"
)
$localDir = Join-Path $env:LOCALAPPDATA "bit-cli"
$localIconPath = Join-Path $localDir "bit.ico"
$cmdFile = Join-Path $localDir "open.cmd"
if ($Uninstall) {
    foreach ($p in $paths) { if (Test-Path $p) { Remove-Item -Path $p -Recurse -Force } }
    if (Test-Path $localDir) { Remove-Item -Path $localDir -Recurse -Force }
    Write-Host "[bit] Context menu removed."
    exit 0
}
New-Item -Path $localDir -ItemType Directory -Force | Out-Null
$repoIcon = Join-Path $PSScriptRoot "bit.ico"
if (Test-Path $repoIcon) {
    Copy-Item -Path $repoIcon -Destination $localIconPath -Force
    $iconValue = $localIconPath
} else { $iconValue = "wsl.exe" }

$bat = @(
    "@echo off",
    "set `"TARGET=%~1`"",
    "> `"%~dp0target.txt`" echo %TARGET%",
    "start `"`" wt.exe -w 0 new-tab wsl.exe -d $DistroName --cd ~"
)
$bat -join "`r`n" | Set-Content -Path $cmdFile -Encoding ASCII

foreach ($idx in 0, 1) {
    $arg = if ($idx -eq 0) { "%1" } else { "%V" }
    $key = $paths[$idx]
    New-Item -Path "$key\command" -Force | Out-Null
    Set-ItemProperty -Path $key -Name "(Default)" -Value $MenuTitle
    Set-ItemProperty -Path $key -Name "Icon" -Value $iconValue
    Set-ItemProperty -Path "$key\command" -Name "(Default)" -Value "`"$cmdFile`" `"$arg`""
}
Write-Host "[bit] Context menu updated: $MenuTitle"
