param([string]$GameDir = "", [switch]$AutoConfirm)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$icoopHome = Split-Path -Parent $MyInvocation.MyCommand.Path
$log = Join-Path $icoopHome 'INSTALL-LOG.txt'
Start-Transcript -Path $log -Force | Out-Null
$failed = $false

function Msg($s) { Write-Host $s -ForegroundColor Cyan }
function Get-IvcHash($p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash }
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
# Copies $src to $game\$rel. Backs up an existing target into $backup\$rel first.
# If $expected is given, the installed file's SHA256 must equal it.
function InstallFile($src, $rel, $expected) {
  $dst = Join-Path $game $rel
  $hash = Get-IvcHash $src
  if ($expected -and ($hash -ne $expected)) { throw ('Hash mismatch for ' + $src + ': ' + $hash) }
  if (Test-Path -LiteralPath $dst -PathType Leaf) {
    $old = Get-IvcHash $dst
    if ($old -eq $hash) { return }
    $bak = Join-Path $backup $rel
    New-Item -ItemType Directory -Path (Split-Path $bak) -Force | Out-Null
    Copy-Item -LiteralPath $dst -Destination $bak -Force
    if ((Get-IvcHash $bak) -ne $old) { throw ('Backup failed: ' + $rel) }
    Add-Content -LiteralPath $manifest -Value ('backed-up ' + $rel) -Encoding ASCII
    Write-Host ('Backed up ' + $rel)
  }
  New-Item -ItemType Directory -Path (Split-Path $dst) -Force | Out-Null
  Copy-Item -LiteralPath $src -Destination $dst -Force
  if ((Get-IvcHash $dst) -ne $hash) { throw ('Copy verification failed: ' + $rel) }
  Write-Host ('OK ' + $rel)
}
# Moves a Liberty City Together file into the backup folder (never deletes it).
function Move-LctFile($rel) {
  $src = Join-Path $game $rel
  if (!(Test-Path -LiteralPath $src)) { return }
  $dst = Join-Path (Join-Path $backup 'LCT-disabled') $rel
  New-Item -ItemType Directory -Path (Split-Path $dst) -Force | Out-Null
  Move-Item -LiteralPath $src -Destination $dst -Force
  Add-Content -LiteralPath $manifest -Value ('LCT-disabled ' + $rel) -Encoding ASCII
  Write-Host ('Moved Liberty City Together file: ' + $rel)
}

try {
  Add-Type -AssemblyName System.Windows.Forms
  Msg 'GTA IV Co-op 0.11.0 - Install'
  if (Get-Process GTAIV -ErrorAction SilentlyContinue) { throw 'Close GTA IV first and run setup again.' }

  if ($GameDir -ne "") {
    $game = $GameDir
    if (!(Test-Path -LiteralPath (Join-Path $game 'GTAIV.exe') -PathType Leaf)) { throw 'GTAIV.exe was not found in that folder.' }
    $exe = Join-Path $game 'GTAIV.exe'
  } else {
    $exe = Pick 'Select the GTAIV.exe you actually launch' 'GTA IV executable|GTAIV.exe' $env:SystemRoot
    if ([IO.Path]::GetFileName($exe) -ine 'GTAIV.exe') { throw 'You must select GTAIV.exe.' }
    $game = Split-Path -Parent $exe
  }
  Msg ('Game folder: ' + $game)

  $vi = (Get-Item -LiteralPath $exe).VersionInfo
  Msg ('Game file version: ' + $vi.FileVersion + ' | product version: ' + $vi.ProductVersion)
  if (($vi.FileVersion + ' ' + $vi.ProductVersion) -notmatch '1[.,]\s*2[.,]\s*0[.,]\s*59') {
    Write-Warning 'Expected Complete Edition 1.2.0.59. Incompatible versions may crash.'
    if (-not $AutoConfirm) {
      if ((Read-Host 'Only continue if you verified this game is 1.2.0.59. Type CONTINUE') -cne 'CONTINUE') { throw 'Game version check stopped setup.' }
    }
  }

  $scriptAsi = Join-Path $icoopHome 'iv-coop.asi'
  if (!(Test-Path -LiteralPath $scriptAsi -PathType Leaf)) { throw 'iv-coop.asi is missing from the installer folder. Extract the whole zip again.' }
  $expectedHash = '08849F36876F720D765C55CE7B7A504B47046EC4AA43649160570F7457603F60'
  if ((Get-IvcHash $scriptAsi) -ne $expectedHash) { throw 'iv-coop.asi in the installer folder is not the expected file. Download the zip again.' }

  $dinput = Join-Path $game 'dinput8.dll'
  $ffasi = Join-Path (Join-Path $game 'plugins') 'GTAIV.EFLC.FusionFix.asi'
  if (!(Test-Path -LiteralPath $dinput -PathType Leaf) -or !(Test-Path -LiteralPath $ffasi -PathType Leaf)) {
    throw 'FusionFix is not installed in this GTA IV folder. Install FusionFix 5.1.2 first, then run setup again.'
  }

  $probe = Join-Path $game ('.ivc-write-test-' + [guid]::NewGuid().ToString('N'))
  try { [IO.File]::WriteAllText($probe, 'test'); Remove-Item -LiteralPath $probe -Force } catch { throw 'Game directory is not writable. Check folder permissions or use a writable Steam library.' }

  $backup = Join-Path $game ('.iv-coop-install-backup\' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
  New-Item -ItemType Directory -Path $backup -Force | Out-Null
  $manifest = Join-Path $backup 'manifest.txt'
  Set-Content -LiteralPath $manifest -Value 'iv-coop install backup' -Encoding ASCII

  Msg 'STEP 1/2 - Turn Liberty City Together off and back up replaced files.'
  $lctNames = @()
  foreach ($dir in @($game, (Join-Path $game 'plugins'))) {
    if (Test-Path -LiteralPath $dir -PathType Container) {
      $lctNames += @(Get-ChildItem -LiteralPath $dir -Force | Where-Object { $_.Name.ToLower().StartsWith('coopnet') })
    }
  }
  foreach ($item in $lctNames) {
    $rel = $item.FullName.Substring($game.Length).TrimStart('\')
    Move-LctFile $rel
  }
  if ($lctNames.Count -eq 0) { Msg 'No Liberty City Together files found (nothing to move).' }

  Msg 'STEP 2/2 - Install iv-coop.asi.'
  InstallFile $scriptAsi 'plugins\iv-coop.asi' $expectedHash
  $check = Join-Path (Join-Path $game 'plugins') 'iv-coop.asi'
  $got = Get-IvcHash $check
  if ($got -ne $expectedHash) { throw 'Final verification failed for plugins\iv-coop.asi.' }
  Msg ('PASS ' + $check + ' | SHA256 ' + $got)

  try { Set-Content -LiteralPath (Join-Path $icoopHome 'last-folder.txt') -Value $game -Encoding UTF8 } catch {}

  Msg ''
  Msg 'Done! GTA IV Co-op is installed.'
  Msg 'Start GTA IV from Steam. In game: phone > Multiplayer.'
  Msg 'Press F10 to host. Press F11 to join a friend.'
  if ($lctNames.Count -gt 0) {
    Msg 'Liberty City Together is turned off. Run "Undo GTA IV Co-op.cmd" to put it back and remove iv-coop.'
  }
  Msg ('Backups: ' + $backup)
} catch {
  Write-Host ('FAILED: ' + $_.Exception.Message) -ForegroundColor Red
  $failed = $true
} finally {
  Write-Host ('Log: ' + $log)
  Stop-Transcript | Out-Null
}
if ($failed) { exit 1 }
