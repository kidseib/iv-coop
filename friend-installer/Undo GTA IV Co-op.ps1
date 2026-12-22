param([string]$GameDir = "", [switch]$AutoConfirm)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$icoopHome = Split-Path -Parent $MyInvocation.MyCommand.Path
$log = Join-Path $icoopHome 'UNDO-LOG.txt'
Start-Transcript -Path $log -Force | Out-Null
$failed = $false

function Msg($s) { Write-Host $s -ForegroundColor Cyan }
function Pick($title, $filter, $initial) {
  $d = New-Object Windows.Forms.OpenFileDialog
  $d.Title = $title
  $d.Filter = $filter
  $d.InitialDirectory = $initial
  $d.CheckFileExists = $true
  $d.RestoreDirectory = $true
  if ($d.ShowDialog() -ne 'OK') { throw 'File selection cancelled.' }
  $d.FileName
}

try {
  Add-Type -AssemblyName System.Windows.Forms
  Msg 'GTA IV Co-op - Undo (put Liberty City Together back, remove iv-coop)'
  if (Get-Process GTAIV -ErrorAction SilentlyContinue) { throw 'Close GTA IV first and run Undo again.' }

  if ($GameDir -ne "") {
    $game = $GameDir
    if (!(Test-Path -LiteralPath (Join-Path $game 'GTAIV.exe') -PathType Leaf)) { throw 'GTAIV.exe was not found in that folder.' }
  } else {
    $game = ""
    $lastFile = Join-Path $icoopHome 'last-folder.txt'
    if (Test-Path -LiteralPath $lastFile -PathType Leaf) {
      try { $last = (Get-Content -LiteralPath $lastFile -TotalCount 1).Trim().Trim('"').TrimEnd('\') } catch { $last = "" }
      if ($last -and (Test-Path -LiteralPath (Join-Path $last 'GTAIV.exe') -PathType Leaf)) { $game = $last }
    }
    if ($game) {
      Msg ('Last used GTA IV folder: ' + $game)
    } else {
      $exe = Pick 'Select the GTAIV.exe you actually launch' 'GTA IV executable|GTAIV.exe' $env:SystemRoot
      if ([IO.Path]::GetFileName($exe) -ine 'GTAIV.exe') { throw 'You must select GTAIV.exe.' }
      $game = Split-Path -Parent $exe
    }
  }
  Msg ('Game folder: ' + $game)

  $base = Join-Path $game '.iv-coop-install-backup'
  if (!(Test-Path -LiteralPath $base -PathType Container)) { throw 'No iv-coop backup folder was found in the GTA IV folder.' }
  $latest = Get-ChildItem -LiteralPath $base -Directory | Sort-Object Name -Descending | Select-Object -First 1
  if (!$latest) { throw 'No iv-coop backup was found.' }

  $restored = 0
  $lct = Join-Path $latest.FullName 'LCT-disabled'
  if (Test-Path -LiteralPath $lct -PathType Container) {
    foreach ($f in @(Get-ChildItem -LiteralPath $lct -Recurse -File)) {
      $rel = $f.FullName.Substring($lct.Length).TrimStart('\')
      $dst = Join-Path $game $rel
      New-Item -ItemType Directory -Path (Split-Path $dst) -Force | Out-Null
      Move-Item -LiteralPath $f.FullName -Destination $dst -Force
      Write-Host ('Restored ' + $rel)
      $restored++
    }
    Get-ChildItem -LiteralPath $lct -Recurse -Directory | Sort-Object FullName -Descending | Remove-Item -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $lct -Force -ErrorAction SilentlyContinue
  }

  $asi = Join-Path (Join-Path $game 'plugins') 'iv-coop.asi'
  $oldAsi = Join-Path (Join-Path $latest.FullName 'plugins') 'iv-coop.asi'
  if (Test-Path -LiteralPath $oldAsi -PathType Leaf) {
    Copy-Item -LiteralPath $oldAsi -Destination $asi -Force
    $msg = 'Done! Liberty City Together is back on. An older iv-coop.asi was put back.'
  } else {
    if (Test-Path -LiteralPath $asi -PathType Leaf) { Remove-Item -LiteralPath $asi -Force }
    $msg = 'Done! Liberty City Together is back on. iv-coop was removed.'
  }
  Msg ''
  Msg ($msg + ' (' + $restored + ' file(s) restored)')
} catch {
  Write-Host ('FAILED: ' + $_.Exception.Message) -ForegroundColor Red
  $failed = $true
} finally {
  Write-Host ('Log: ' + $log)
  Stop-Transcript | Out-Null
}
if ($failed) { exit 1 }
