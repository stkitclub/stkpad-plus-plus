# Per-user installer for STKPad++ (Windows PC). No administrator rights needed.
#
# Copies the built Release folder (or a STKPad++-PC-Windows-*.zip) into
# %LOCALAPPDATA%\Programs\STKPad++, creates a Start Menu shortcut and registers
# the "Open with" integration for the current user.
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File scripts\install_windows.ps1
#   powershell -ExecutionPolicy Bypass -File scripts\install_windows.ps1 -Source "dist\STKPad++-PC-Windows-v1.3.0.zip"
#   powershell -ExecutionPolicy Bypass -File scripts\install_windows.ps1 -Source "C:\path\to\Release" -InstallDir "D:\Apps\STKPad++"
#   powershell -ExecutionPolicy Bypass -File scripts\install_windows.ps1 -Uninstall
param(
  [string]$Source = "",
  [string]$InstallDir = "",
  [switch]$NoAssociations,
  [switch]$NoShortcut,
  [switch]$Uninstall
)

$ErrorActionPreference = "Stop"
$AppName = "STKPad++"

if ([string]::IsNullOrWhiteSpace($InstallDir)) {
  $InstallDir = Join-Path $env:LOCALAPPDATA "Programs\$AppName"
}
$InstallDir = [System.IO.Path]::GetFullPath($InstallDir)
$StartMenuDir = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs"
$ShortcutPath = Join-Path $StartMenuDir "$AppName.lnk"
$RegisterScript = Join-Path $PSScriptRoot "register_windows_open_with.ps1"

if ($Uninstall) {
  Get-Process -Name "stkpad" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
  if (Test-Path -LiteralPath $ShortcutPath) {
    Remove-Item -LiteralPath $ShortcutPath -Force
  }
  if (Test-Path -LiteralPath $InstallDir) {
    Remove-Item -LiteralPath $InstallDir -Recurse -Force
  }
  if (-not $NoAssociations -and (Test-Path -LiteralPath $RegisterScript)) {
    & $RegisterScript -Unregister
  }
  Write-Host "$AppName uninstalled from $InstallDir."
  exit 0
}

if ([string]::IsNullOrWhiteSpace($Source)) {
  $candidates = @(
    (Join-Path $PSScriptRoot "..\build\windows\x64\runner\Release"),
    (Join-Path $PSScriptRoot "..\dist\STKPad++")
  )
  foreach ($candidate in $candidates) {
    if (Test-Path -LiteralPath (Join-Path $candidate "stkpad.exe")) {
      $Source = (Resolve-Path -LiteralPath $candidate).Path
      break
    }
  }
  if ([string]::IsNullOrWhiteSpace($Source)) {
    throw "No STKPad++ build found. Run 'flutter build windows --release' first or pass -Source <Release folder or zip>."
  }
}

$ExtractRoot = $null
try {
  if ($Source.EndsWith(".zip", [System.StringComparison]::OrdinalIgnoreCase)) {
    if (-not (Test-Path -LiteralPath $Source)) {
      throw "Archive not found: $Source"
    }
    $ExtractRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("stkpad-install-" + [Guid]::NewGuid().ToString("N"))
    Expand-Archive -LiteralPath $Source -DestinationPath $ExtractRoot -Force
    $Source = $ExtractRoot
  } else {
    if (-not (Test-Path -LiteralPath $Source)) {
      throw "Source folder not found: $Source"
    }
    $Source = (Resolve-Path -LiteralPath $Source).Path
  }

  $SourceExe = Get-ChildItem -LiteralPath $Source -Filter "stkpad.exe" -Recurse -File |
    Select-Object -First 1
  if ($null -eq $SourceExe) {
    throw "stkpad.exe was not found in $Source. Point -Source at the Release folder (it must contain data\)."
  }
  $SourceRoot = $SourceExe.DirectoryName

  Get-Process -Name "stkpad" -ErrorAction SilentlyContinue |
    Stop-Process -Force -ErrorAction SilentlyContinue
  Start-Sleep -Milliseconds 300

  New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
  Copy-Item -Path (Join-Path $SourceRoot "*") -Destination $InstallDir -Recurse -Force

  $ExePath = Join-Path $InstallDir "stkpad.exe"
  if (-not (Test-Path -LiteralPath $ExePath)) {
    throw "Installation failed: $ExePath is missing."
  }

  if (-not $NoShortcut) {
    New-Item -ItemType Directory -Force -Path $StartMenuDir | Out-Null
    $Shell = New-Object -ComObject WScript.Shell
    $Shortcut = $Shell.CreateShortcut($ShortcutPath)
    $Shortcut.TargetPath = $ExePath
    $Shortcut.WorkingDirectory = $InstallDir
    $Shortcut.IconLocation = "$ExePath,0"
    $Shortcut.Description = "$AppName desktop code editor"
    $Shortcut.Save()
  }

  if (-not $NoAssociations) {
    if (Test-Path -LiteralPath $RegisterScript) {
      & $RegisterScript -ExePath $ExePath
    } else {
      Write-Warning "Register script not found: $RegisterScript (skipping file associations)."
    }
  }

  Write-Host "$AppName installed to $InstallDir"
  Write-Host "Executable: $ExePath"
  if (-not $NoShortcut) { Write-Host "Start Menu shortcut: $ShortcutPath" }
  Write-Host "Uninstall with: powershell -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Uninstall"
} finally {
  if ($null -ne $ExtractRoot -and (Test-Path -LiteralPath $ExtractRoot)) {
    Remove-Item -LiteralPath $ExtractRoot -Recurse -Force -ErrorAction SilentlyContinue
  }
}
