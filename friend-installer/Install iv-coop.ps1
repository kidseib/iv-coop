param([string]$GameDir = "", [switch]$AutoConfirm)

$ErrorActionPreference = "Stop"
$ExpectedAsiHash = "08849F36876F720D765C55CE7B7A504B47046EC4AA43649160570F7457603F60"

function Say([string]$text) { Write-Host $text }

function Get-DetectedGtaiv {
  $roots = @()
  foreach ($k in @("HKLM:\SOFTWARE\WOW6432Node\Valve\Steam", "HKLM:\SOFTWARE\Valve\Steam", "HKCU:\Software\Valve\Steam")) {
    try {
      $item = Get-ItemProperty -Path $k -ErrorAction Stop
      $p = $item.InstallPath
      if (-not $p) { $p = $item.SteamPath }
      if ($p) { $roots += $p }
    } catch {}
  }
  foreach ($r in $roots) {
    $libs = @($r)
    $vdf = Join-Path $r "steamapps\libraryfolders.vdf"
    if (Test-Path $vdf) {
      foreach ($line in Get-Content $vdf) {
        if ($line -match '"path"\s+"([^"]+)"') { $libs += ($matches[1] -replace '\\\\', '\') }
      }
    }
    foreach ($l in $libs) {
      $g = Join-Path $l "steamapps\common\Grand Theft Auto IV\GTAIV"
      if (Test-Path (Join-Path $g "GTAIV.exe")) { return $g }
    }
  }
  return ""
}

function Get-PreFill([string]$here, [string]$detected) {
  $last = Join-Path $here "last-folder.txt"
  if (Test-Path $last) {
    $p = (Get-Content -LiteralPath $last -ErrorAction SilentlyContinue | Select-Object -First 1)
    if ($p -and (Test-Path $p)) { return $p }
  }
  if ($detected -and (Test-Path $detected)) { return $detected }
  try {
    $dl = (New-Object -ComObject Shell.Application).NameSpace("shell:Downloads").Self.Path
    if ($dl -and (Test-Path $dl)) { return $dl }
  } catch {}
  return [Environment]::GetFolderPath("MyDocuments")
}

# Always asks the user. Returns the chosen GTAIV folder, or "" if cancelled.
function Choose-GameFolder([string]$here) {
  $prefill = Get-PreFill $here (Get-DetectedGtaiv)
  Add-Type -AssemblyName System.Windows.Forms
  while ($true) {
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = "Select your GTA IV folder (the folder with GTAIV.exe inside)"
    $dlg.SelectedPath = $prefill
    if ($dlg.ShowDialog() -ne "OK") { return "" }
    $p = $dlg.SelectedPath
    if (Test-Path (Join-Path $p "GTAIV.exe")) { return $p }
    if (Test-Path (Join-Path $p "GTAIV\GTAIV.exe")) { return (Join-Path $p "GTAIV") }
    Say "GTAIV.exe is not in that folder. Pick the folder again, or pick GTAIV.exe itself in the next window."
    $ofd = New-Object System.Windows.Forms.OpenFileDialog
    $ofd.Title = "Pick GTAIV.exe"
    $ofd.Filter = "GTAIV.exe|GTAIV.exe|All files|*.*"
    $ofd.InitialDirectory = $p
    if ($ofd.ShowDialog() -ne "OK") { return "" }
    if (Test-Path $ofd.FileName) { return (Split-Path $ofd.FileName -Parent) }
    Say "GTAIV.exe is not in that folder. Pick again."
    $prefill = $p
  }
}

try {
  $here = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
  $srcAsi = Join-Path $here "iv-coop.asi"
  if (-not (Test-Path $srcAsi)) { throw "iv-coop.asi is missing from the folder. Extract the whole zip again." }
  $srcHash = (Get-FileHash -LiteralPath $srcAsi -Algorithm SHA256).Hash
  if ($srcHash -ne $ExpectedAsiHash) { throw "iv-coop.asi in this folder is not the expected file (hash mismatch). Download the zip again." }

  if ($GameDir -ne "") {
    $game = $GameDir
    if (-not (Test-Path (Join-Path $game "GTAIV.exe"))) { throw "GTAIV.exe is not in that folder. Pick the folder again." }
  } else {
    $game = Choose-GameFolder $here
    if (-not $game) { Say ""; Say "Cancelled. Nothing was changed."; exit 0 }
  }

  if (Get-Process -Name "GTAIV" -ErrorAction SilentlyContinue) {
    throw "GTA IV is running. Close the game, then run Install again."
  }

  # Show the chosen folder and the game version, and wait for Enter before changing anything.
  $exe = Join-Path $game "GTAIV.exe"
  $ver = (Get-Item -LiteralPath $exe).VersionInfo.FileVersion
  if (-not $ver) { $ver = "unknown" }
  $exeHash = (Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash.Substring(0, 16)
  Say ""
  Say "Folder: $game"
  Say "GTA IV game version: $ver"
  if (-not $AutoConfirm) {
    Say ""
    Say "Press Enter to install. Close this window to stop."
    [void](Read-Host)
  }

  # FusionFix must already be installed: it provides the ASI loader and is the mod's requirement.
  if (-not (Test-Path (Join-Path $game "dinput8.dll")) -or
      -not (Test-Path (Join-Path $game "plugins\GTAIV.EFLC.FusionFix.asi"))) {
    throw "FusionFix is not installed in this GTA IV folder. Install FusionFix 5.1.2 first, then run this again."
  }

  try { Set-Content -LiteralPath (Join-Path $here "last-folder.txt") -Value $game -Encoding UTF8 } catch {}

  $stamp = Get-Date -Format "yyyy-MM-dd_HHmmss"
  $backup = Join-Path $game ".iv-coop-install-backup\$stamp"
  $lctBackup = Join-Path $backup "LCT-disabled"
  New-Item -ItemType Directory -Path $backup -Force | Out-Null
  $manifest = Join-Path $backup "manifest.txt"
  Set-Content -LiteralPath $manifest -Value "iv-coop install backup" -Encoding ASCII

  # 1. Turn Liberty City Together off: move coopnet* entries from the game root and plugins\ into LCT-disabled\.
  $moved = 0
  foreach ($dir in @($game, (Join-Path $game "plugins"))) {
    if (-not (Test-Path $dir)) { continue }
    $items = Get-ChildItem -LiteralPath $dir -Force | Where-Object { $_.Name.ToLower().StartsWith("coopnet") }
    foreach ($item in $items) {
      $rel = $item.FullName.Substring($game.Length).TrimStart('\')
      $dst = Join-Path $lctBackup $rel
      $dstDir = Split-Path $dst -Parent
      if (-not (Test-Path $dstDir)) { New-Item -ItemType Directory -Path $dstDir -Force | Out-Null }
      Move-Item -LiteralPath $item.FullName -Destination $dst -Force
      Add-Content -LiteralPath $manifest -Value ("LCT-disabled " + $rel) -Encoding ASCII
      $moved++
    }
  }

  # 2. Back up an older iv-coop.asi if there is one.
  $plugins = Join-Path $game "plugins"
  if (-not (Test-Path $plugins)) { New-Item -ItemType Directory -Path $plugins -Force | Out-Null }
  $dstAsi = Join-Path $plugins "iv-coop.asi"
  if (Test-Path $dstAsi) {
    $oldDir = Join-Path $backup "plugins"
    New-Item -ItemType Directory -Path $oldDir -Force | Out-Null
    Copy-Item -LiteralPath $dstAsi -Destination (Join-Path $oldDir "iv-coop.asi") -Force
    Add-Content -LiteralPath $manifest -Value "mod-backup plugins\iv-coop.asi" -Encoding ASCII
  }

  # 3. Install plugins\iv-coop.asi and check it.
  Copy-Item -LiteralPath $srcAsi -Destination $dstAsi -Force
  $gotHash = (Get-FileHash -LiteralPath $dstAsi -Algorithm SHA256).Hash
  if ($gotHash -ne $ExpectedAsiHash) { throw "Could not copy iv-coop.asi correctly. Try again." }
  Add-Content -LiteralPath $manifest -Value "installed plugins\iv-coop.asi" -Encoding ASCII

  Say ""
  Say "Done! GTA IV Co-op is installed."
  Say "Start GTA IV from Steam. In game: phone > Multiplayer."
  Say "Press F10 to host. Press F11 to join a friend."
  if ($moved -gt 0) {
    Say ""
    Say "Liberty City Together is turned off. Run Undo GTA IV Co-op.cmd to put it back and remove iv-coop."
  }
} catch {
  Say ""
  Say ("Could not install: " + $_.Exception.Message)
}
