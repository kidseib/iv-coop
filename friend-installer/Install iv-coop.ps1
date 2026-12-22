param([string]$GameDir = "")

$ErrorActionPreference = "Stop"
$ExpectedAsiHash = "08849F36876F720D765C55CE7B7A504B47046EC4AA43649160570F7457603F60"

function Find-Gtaiv {
  if ($GameDir -ne "") { return $GameDir }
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
  Add-Type -AssemblyName System.Windows.Forms
  $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
  $dlg.Description = "Select your GTA IV folder (the one with GTAIV.exe inside)"
  if ($dlg.ShowDialog() -ne "OK") { return "" }
  $p = $dlg.SelectedPath
  if ((Test-Path (Join-Path $p "GTAIV\GTAIV.exe")) -and -not (Test-Path (Join-Path $p "GTAIV.exe"))) { $p = Join-Path $p "GTAIV" }
  return $p
}

function Say([string]$text) { Write-Host $text }

try {
  $here = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
  $srcAsi = Join-Path $here "iv-coop.asi"
  if (-not (Test-Path $srcAsi)) { throw "iv-coop.asi is missing from the folder. Extract the whole zip again." }
  $srcHash = (Get-FileHash -LiteralPath $srcAsi -Algorithm SHA256).Hash
  if ($srcHash -ne $ExpectedAsiHash) { throw "iv-coop.asi in this folder is not the expected file (hash mismatch). Download the zip again." }

  $game = Find-Gtaiv
  if (-not $game -or -not (Test-Path (Join-Path $game "GTAIV.exe"))) { throw "GTA IV folder not found." }
  Say "Game folder: $game"

  if (Get-Process -Name "GTAIV" -ErrorAction SilentlyContinue) {
    throw "GTA IV is running. Close the game, then run Install again."
  }

  # FusionFix must already be installed: it provides the ASI loader and is the mod's requirement.
  if (-not (Test-Path (Join-Path $game "dinput8.dll")) -or
      -not (Test-Path (Join-Path $game "plugins\GTAIV.EFLC.FusionFix.asi"))) {
    throw "FusionFix is not installed in this GTA IV folder. Install FusionFix 5.1.2 first, then run this again."
  }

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
