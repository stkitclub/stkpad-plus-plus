# Registers STKPad++ per-user for the Windows "Open with" menu and
# Settings > Default apps. No administrator rights are required; all keys live
# under HKCU\Software\Classes and HKCU\Software\STKPad++.
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File scripts\register_windows_open_with.ps1
#   powershell -ExecutionPolicy Bypass -File scripts\register_windows_open_with.ps1 -ExePath "C:\path\to\stkpad.exe"
#   powershell -ExecutionPolicy Bypass -File scripts\register_windows_open_with.ps1 -Unregister
param(
  [string]$ExePath = "",
  [switch]$Unregister
)

$ErrorActionPreference = "Stop"

$AppName = "STKPad++"
$AppKey = "HKCU:\Software\Classes\Applications\stkpad.exe"
$ProgId = "STKPad++.File"
$ProgIdKey = "HKCU:\Software\Classes\$ProgId"
$CapsKey = "HKCU:\Software\$AppName\Capabilities"
$InstallKey = "HKCU:\Software\$AppName"
$RegisteredAppsKey = "HKCU:\Software\RegisteredApplications"

$Extensions = @(
  ".txt", ".text", ".log", ".md", ".markdown", ".rst",
  ".json", ".jsonc", ".xml", ".yaml", ".yml", ".toml", ".ini", ".cfg",
  ".conf", ".env", ".properties", ".csv", ".tsv",
  ".html", ".htm", ".css", ".scss", ".less", ".js", ".jsx", ".mjs",
  ".ts", ".tsx", ".vue", ".svelte",
  ".py", ".pyw", ".java", ".kt", ".kts", ".c", ".h", ".cpp", ".cc",
  ".cxx", ".hpp", ".cs", ".go", ".rs", ".rb", ".php", ".lua", ".swift",
  ".dart", ".sql", ".sh", ".bash", ".zsh", ".bat", ".cmd", ".ps1",
  ".gradle", ".cmake", ".dockerfile", ".gitignore", ".editorconfig"
)

if ($Unregister) {
  Remove-Item -Path $AppKey -Recurse -Force -ErrorAction SilentlyContinue
  Remove-Item -Path $ProgIdKey -Recurse -Force -ErrorAction SilentlyContinue
  Remove-Item -Path $InstallKey -Recurse -Force -ErrorAction SilentlyContinue
  Remove-ItemProperty -Path $RegisteredAppsKey -Name $AppName -ErrorAction SilentlyContinue
  foreach ($ext in $Extensions) {
    $openWith = "HKCU:\Software\Classes\$ext\OpenWithProgids"
    Remove-ItemProperty -Path $openWith -Name $ProgId -ErrorAction SilentlyContinue
  }
  Write-Host "$AppName removed from the current user's Open with list."
  exit 0
}

if ([string]::IsNullOrWhiteSpace($ExePath)) {
  $candidates = @(
    (Join-Path $PSScriptRoot "..\dist\STKPad++\stkpad.exe"),
    (Join-Path $PSScriptRoot "..\build\windows\x64\runner\Release\stkpad.exe"),
    (Join-Path $PSScriptRoot "..\build\windows\x64\runner\Profile\stkpad.exe")
  )
  foreach ($candidate in $candidates) {
    if (Test-Path -LiteralPath $candidate) {
      $ExePath = (Resolve-Path -LiteralPath $candidate).Path
      break
    }
  }
  if ([string]::IsNullOrWhiteSpace($ExePath)) {
    $ExePath = Join-Path $PSScriptRoot "..\dist\STKPad++\stkpad.exe"
    $ExePath = [System.IO.Path]::GetFullPath($ExePath)
  }
}

if (-not (Test-Path -LiteralPath $ExePath)) {
  Write-Warning "Executable not found: $ExePath (registering the path anyway)."
}

$QuotedExe = '"' + $ExePath + '"'
$OpenCommand = $QuotedExe + ' "%1"'
$Icon = $QuotedExe + ',0'

function Set-RegValue([string]$Path, [string]$Name, [string]$Value) {
  if (-not (Test-Path -LiteralPath $Path)) {
    New-Item -Path $Path -Force | Out-Null
  }
  New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType String -Force | Out-Null
}

# 1) Applications\stkpad.exe -> appears in the "Open with" list.
Set-RegValue $AppKey "FriendlyAppName" $AppName
Set-RegValue "$AppKey\DefaultIcon" "(Default)" $Icon
Set-RegValue "$AppKey\shell\open\command" "(Default)" $OpenCommand
foreach ($ext in $Extensions) {
  Set-RegValue "$AppKey\SupportedTypes" $ext ""
}

# 2) ProgID describing STKPad++ documents.
Set-RegValue $ProgIdKey "(Default)" "$AppName Document"
Set-RegValue $ProgIdKey "FriendlyTypeName" "$AppName Document"
Set-RegValue "$ProgIdKey\DefaultIcon" "(Default)" $Icon
Set-RegValue "$ProgIdKey\shell\open\command" "(Default)" $OpenCommand

# 3) OpenWithProgids per extension so Explorer offers STKPad++ directly.
foreach ($ext in $Extensions) {
  Set-RegValue "HKCU:\Software\Classes\$ext\OpenWithProgids" $ProgId ""
}

# 4) RegisteredApplications + Capabilities for Settings > Default apps.
Set-RegValue $InstallKey "InstallPath" $ExePath
Set-RegValue $RegisteredAppsKey $AppName "Software\$AppName\Capabilities"
Set-RegValue $CapsKey "ApplicationName" $AppName
Set-RegValue $CapsKey "ApplicationDescription" "Fast offline code and text editor by IT Club STK"
Set-RegValue $CapsKey "ApplicationIcon" $Icon
foreach ($ext in $Extensions) {
  Set-RegValue "$CapsKey\FileAssociations" $ext $ProgId
}

Write-Host "$AppName registered for $ExePath"
