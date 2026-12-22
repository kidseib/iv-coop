param([string]$GameDir = "")

$ErrorActionPreference = "Stop"

function Find-Gtaiv {
  if ($GameDir -ne "") { return $GameDir }
  $roots = @()
  foreach ($k in @("HKLM:\SOFTWARE\WOW6432Node\Valve\Steam", "HKLM:\SOFTWARE\Valve\Steam", "HKCU:\Software\Valve\Steam")) {
    try {
      $p = (Get-ItemProperty -Path $k -ErrorAction Stop).InstallPath
      if (-not $p) { $p = (Get-ItemProperty -Path $k -ErrorAction Stop).SteamPath }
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

try {
  $game = Find-Gtaiv
  if (-not $game -or -not (Test-Path (Join-Path $game "GTAIV.exe"))) {
    throw "GTA IV folder not found."
  }
  if (Get-Process -Name "GTAIV" -ErrorAction SilentlyContinue) {
    throw "GTA IV is running. Close the game, then run Undo again."
  }
  $base = Join-Path $game ".iv-coop-install-backup"
  if (-not (Test-Path $base)) { throw "No iv-coop backup folder was found in the GTA IV folder." }
  $latest = Get-ChildItem $base -Directory | Sort-Object Name -Descending | Select-Object -First 1
  if (-not $latest) { throw "No iv-coop backup was found." }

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
  Write-Output "$msg ($restored file(s) restored)"
} catch {
  Write-Output ("Could not undo: " + $_.Exception.Message)
}

if ($GameDir -eq "") {
  Write-Host ""
  Read-Host "Press Enter to close"
}
