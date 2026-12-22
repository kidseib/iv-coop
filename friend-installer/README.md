# GTA IV Co-op — friend installer (script pack, no exe) — v3

A small install pack for **iv-coop 0.11.0** (GTA IV: The Complete Edition, 1.2.0.59). It is a script
(`Install iv-coop.cmd` + `Install iv-coop.ps1`), not a compiled program. Based on upstream `DanOSG/iv-coop` tag
`v0.11.0` (MIT License, Copyright (c) 2026 DanOSG and contributors — see `LICENSE`).

**v2** follows the same structure as the Liberty City Together repair setup that worked on the target PC:
`GTAIV.exe` is picked with a file dialog that starts at `C:\Windows` (`$env:SystemRoot`). No drive scan, no guessed
folder, no Documents/Downloads lookup. It never touches a missing drive.

**v3** adds an optional FusionFix 5.1.2 install for people who do not have it yet. If FusionFix is already present
(the target PC's case), nothing changes and nothing is downloaded.

## Download

- Release asset: **`iv-coop-install-v3.zip`** (the only asset on tag `dev-friend-installer-3`; no exe).
- Zip SHA256: `0ac604577530e3ce3f49bf8d2e86d5b1f64191afd4c3ebdfb6d88e7c73498d65`

Inside the zip (top level, so "Extract All" makes one folder):

| File | What it is |
|---|---|
| `Install iv-coop.cmd` | Double-click this. Runs `Install iv-coop.ps1`. |
| `Install iv-coop.ps1` | Asks for `GTAIV.exe`, checks version, installs FusionFix 5.1.2 if missing and you say Y, moves Liberty City Together files aside, installs `iv-coop.asi`, verifies SHA256, writes `INSTALL-LOG.txt`. |
| `iv-coop.asi` | The official plain mod file, 2,501,632 bytes, SHA256 `08849f36876f720d765c55ce7b7a504b47046ec4aa43649160570f7457603f60` |
| `Undo GTA IV Co-op.cmd` + `.ps1` | Restores Liberty City Together files and removes `iv-coop.asi` (or puts back an older one saved in the backup). Leaves FusionFix files in place. Uses the last folder saved in `last-folder.txt` if it still exists, otherwise asks for `GTAIV.exe`. |
| `README.txt` | Short instructions for a non-technical player, including the Y/N step and the SmartScreen clicks. |

## What the friend does

1. Close GTA IV.
2. Right-click `iv-coop-install-v3.zip` > **Extract All**.
3. Open the new folder and double-click **`Install iv-coop.cmd`** (if Windows shows "Windows protected your PC":
   **More info** > **Run anyway**).
4. In the file window, go to your GTA IV folder and click **`GTAIV.exe`**, then **Open**. The window starts at
   `C:\Windows`; it does not scan drives.
5. If it warns the game version is not 1.2.0.59, type `CONTINUE` only if the game is the Complete Edition 1.2.0.59.
6. **Only if FusionFix is missing:** it prints "FusionFix 5.1.2 is needed and is not installed." and asks
   "Download and install FusionFix 5.1.2 now? (Y/N)". Type `Y` and press Enter (about 200 MB, needs internet).
   If the download fails, the official FusionFix page opens and the script asks for the downloaded
   `GTAIV.EFLC.FusionFix.zip`. Type `N` to stop and change nothing.
7. It says **Done!** Press any key. Start GTA IV from Steam: phone > Multiplayer, **F10** to host, **F11** to join.

## What the installer does

Same shape as the Liberty City Together repair setup:

- `Cmd` launcher: `title`, `set ICOOP_HOME=%~dp0`, `powershell.exe -NoLogo -NoProfile -STA`, shows exit code and
  "Send INSTALL-LOG.txt if anything failed", waits for a key.
- `Start-Transcript` to `INSTALL-LOG.txt` beside the script.
- Refuses while `GTAIV.exe` is running.
- `Pick` function: `OpenFileDialog` with `InitialDirectory = $env:SystemRoot`; cancel stops setup.
- Shows the game file/product version. If it does not match 1.2.0.59, warns and asks the user to type `CONTINUE`.
- Checks the game folder is writable with a small probe file.
- **FusionFix:**
  - If `dinput8.dll` and `plugins\GTAIV.EFLC.FusionFix.asi` already exist: skip this whole step, no network.
  - If one is missing: prints "FusionFix 5.1.2 is needed and is not installed." and asks
    "Download and install FusionFix 5.1.2 now? (Y/N)".
  - `N`: stops with nothing changed.
  - `Y`: downloads the official file
    `https://github.com/ThirteenAG/GTAIV.EFLC.FusionFix/releases/download/v5.1.2/GTAIV.EFLC.FusionFix.zip`
    (about 200 MB) into a temporary folder beside the script. SHA256 must equal
    `1384067a2d2f09df2df80c4378407ad7c742be0e3b99f090633d50820bb2450`; if not, the ZIP is deleted and setup
    stops with one line. If the download fails (offline), it opens the official URL in the browser and uses the
    same `Pick` file dialog to choose the downloaded ZIP; the same SHA256 check applies.
  - Extracts the ZIP and copies **every file** into the game folder with the same `InstallFile` helper (existing
    files such as an old `d3d9.dll` are backed up into `.iv-coop-install-backup\<date>\` with a `manifest.txt`
    line; copies are hash-verified). This puts `dinput8.dll`, `d3d9.dll`, `plugins\GTAIV.EFLC.FusionFix.asi/.ini`
    and the `update\...` files in place, like the official FusionFix install. The temp folder is removed.
  - Checks `dinput8.dll` and `plugins\GTAIV.EFLC.FusionFix.asi` exist after the copy.
- Turns Liberty City Together off: every `coopnet*` file in the game root and `plugins\` is **moved** to
  `GTAIV\.iv-coop-install-backup\<date-time>\LCT-disabled\` (same relative path) and listed in `manifest.txt`.
  Nothing is deleted.
- `InstallFile`: copies `iv-coop.asi` from beside the script to `plugins\iv-coop.asi`; if an old one exists it is
  copied to the backup first (hash-checked); the new file's SHA256 must equal
  `08849f36876f720d765c55ce7b7a504b47046ec4aa43649160570f7457603f60`.
- Saves the chosen game folder in `last-folder.txt` beside the script.
- Done line with phone > Multiplayer, F10 host, F11 join.
- Does not change antivirus settings or PowerShell execution policies. Needs internet only for the optional
  FusionFix download.

`Undo GTA IV Co-op.cmd` uses the last folder from `last-folder.txt` only if `Test-Path` finds `GTAIV.exe` there;
otherwise it shows the same `GTAIV.exe` picker. It moves `LCT-disabled` files back and removes `iv-coop.asi` (or
restores the saved older one). It leaves FusionFix files in place.

## Virus-scan facts (no promises)

- The `iv-coop.asi` inside the zip is the **official plain mod file** from the upstream v0.11.0 release (the exact
  file embedded in the official installer, resource 101). SHA256 `08849f36…`.
- On VirusTotal that plain official `.asi` showed **3/69 detections, Microsoft undetected**, when checked on
  **2026-12-22**. The earlier 31/55 flags were on the official installer `.exe`, so this pack has **no compiled exe**.
- FusionFix is downloaded only from ThirteenAG's official GitHub release URL and checked against the known SHA256
  of the official v5.1.2 ZIP before it is unpacked.
- The scripts are unsigned. SmartScreen or a browser may still warn for a new downloaded zip. Not a virus result.

## Tested

Fake `GTAIV` folders with dummy files, run through the `.cmd` path (test hooks: `-GameDir <fake> -AutoConfirm` and
`-FusionZip <local zip>` to skip the network):
- (a) FusionFix present: same as v2 - `coopnet*` moved to the dated `LCT-disabled` backup, `iv-coop.asi` installed
  with SHA256 `08849f36…`, FusionFix files not touched, no FusionFix step, no download folder, exit 0.
- (b) FusionFix missing + Y, using the real official `GTAIV.EFLC.FusionFix.zip` (SHA256 `138f4067…` verified):
  all files copied (`d3d9.dll`, `dinput8.dll`, `plugins\GTAIV.EFLC.FusionFix.asi/.ini`, 151 `update\` files) with
  hashes equal to the ZIP entries; an old `d3d9.dll` was backed up and listed in `manifest.txt`; `coopnet.asi`
  moved; `iv-coop.asi` installed and verified; temp folder removed; exit 0. Undo then restored `coopnet.asi`,
  removed `iv-coop.asi`, and left the FusionFix files in place.
- (c) FusionFix missing + N: prints the FusionFix line, stops with `FAILED: FusionFix is not installed. Setup
  stopped.`, exit 1, game folder unchanged, no backup folder created.
- (d) Bad hash: a corrupted copy of the ZIP was deleted, setup stopped with
  `FusionFix ZIP SHA256 does not match the official v5.1.2 file. The download was deleted. Setup stopped.`,
  exit 1, nothing installed, temp folder removed.

Also checked on 2026-12-22: the official FusionFix URL returns a file of 213,539,085 bytes with SHA256
`138f4067a2d2f09df2df80c4378407ad7c742be0e3b99f090633d50820bb2450`.

Not tested: clicking the `GTAIV.exe` dialog by hand, the version `CONTINUE` prompt by hand, the interactive Y/N
`Read-Host` prompt by hand (tests passed `-FusionAnswer` / `-AutoConfirm`), the live `Invoke-WebRequest` download
and the browser fallback inside the script, a real game launch or in-game run, a real SmartScreen prompt, or the
target friend's PC.
