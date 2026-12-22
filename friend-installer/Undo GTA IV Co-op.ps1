param([string]$GameDir = "", [switch]$AutoConfirm)

$ErrorActionPreference = "Stop"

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
  if ($GameDir -ne "") {
    $game = $GameDir
    if (-not (Test-Path (Join-Path $game "GTAIV.exe"))) { throw "GTAIV.exe is not in that folder." }
  } else {
    $game = Choose-GameFolder $here
    if (-not $game) { Say ""; Say "Cancelled. Nothing was changed."; exit 0 }
  }
  if (-not $AutoConfirm) {
    Say ""
    Say "Folder: $game"
    Say "Press Enter to undo the iv-coop install. Close this window to stop."
    [void](Read-Host)
  }

  if (Get-Process -Name "GTAIV" -ErrorAction SilentlyContinue) {
    throw "GTA IV is running. Close the game, then run Undo again."
  }
  $base = Join-Path $game ".iv-coop-install-backup"
  if (-not (Test-Path $base)) { throw "No iv-coop backup folder was found in the GTA IV folder." }
  $latest = Get-ChildItem $base -Directory | Sort-Object Name -Descending | Select-Object -First 1
  if (-not $latest) { throw "No iv-coop backup was found." }
  try { Set-Content -LiteralPath (Join-Path $here "last-folder.txt") -Value $game -Encoding UTF8 } catch {}

  # 1. Put Liberty City Together files back.
  $lct = Join-Path $latest.FullName "LCT-disabled"
  $restored = 0
  if (Test-Path $lct) {
    foreach ($f in Get-ChildItem $lct -Recurse -File) {
      $rel = $f.FullName.Substring($lct.Length).TrimStart('\')
      $dst = Join-Path $game $rel
      $dir = Split-Path $dst -Parent
      if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
      Move-Item -LiteralPath $f.FullName -Destination $dst -Force
      $restored++
    }
    Get-ChildItem $lct -Recurse -Directory | Sort-Object FullName -Descending | Remove-Item -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $lct -Force -ErrorAction SilentlyContinue
  }

  # 2. Remove iv-coop.asi (or put back an older iv-coop.asi if the installer backed one up).
  $asi = Join-Path $game "plugins\iv-coop.asi"
  $oldAsi = Join-Path $latest.FullName "plugins\iv-coop.asi"
  if (Test-Path $oldAsi) {
    Copy-Item -LiteralPath $oldAsi -Destination $asi -Force
    $msg = "Done! Liberty City Together is back on. An older iv-coop.asi was put back."
  } else {
    if (Test-Path $asi) { Remove-Item -LiteralPath $asi -Force }
    $msg = "Done! Liberty City Together is back on. iv-coop was removed."
  }
  Say ""
  Say "$msg ($restored file(s) restored)"
} catch {
  Say ""
  Say ("Could not undo: " + $_.Exception.Message)
}
