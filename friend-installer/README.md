# GTA IV Co-op — friend installer (script pack, no exe) — v2

A small offline install pack for **iv-coop 0.11.0** (GTA IV: The Complete Edition, 1.2.0.59). It is a script
(`Install iv-coop.cmd` + `Install iv-coop.ps1`), not a compiled program. Based on upstream `DanOSG/iv-coop` tag
`v0.11.0` (MIT License, Copyright (c) 2026 DanOSG and contributors — see `LICENSE`).

**v2** follows the same structure as the Liberty City Together repair setup that worked on the target PC:
`GTAIV.exe` is picked with a file dialog that starts at `C:\Windows` (`$env:SystemRoot`). No drive scan, no guessed
folder, no Documents/Downloads lookup. It never touches a missing drive.

## Download

- Release asset: **`iv-coop-install-v2.zip`** (the only asset on tag `dev-friend-installer-2`; no exe).
- Zip SHA256: `f15cb34eeec7aa208116473fa63981613f283d2b3a8972ae1a921d5ff0ac3c67`

Inside the zip (top level, so "Extract All" makes one folder):

| File | What it is |
|---|---|
| `Install iv-coop.cmd` | Double-click this. Runs `Install iv-coop.ps1`. |
| `Install iv-coop.ps1` | Asks for `GTAIV.exe`, checks version/FusionFix, moves Liberty City Together files aside, installs `iv-coop.asi`, verifies SHA256, writes `INSTALL-LOG.txt`. |
| `iv-coop.asi` | The official plain mod file, 2,501,632 bytes, SHA256 `08849f36876f720d765c55ce7b7a504b47046ec4aa43649160570f7457603f60` |
| `Undo GTA IV Co-op.cmd` + `.ps1` | Restores Liberty City Together files and removes `iv-coop.asi` (or puts back an older one saved in the backup). Uses the last folder saved in `last-folder.txt` if it still exists, otherwise asks for `GTAIV.exe`. |
| `README.txt` | Short instructions for a non-technical player, including the SmartScreen clicks. |

## What the friend does

1. Close GTA IV.
2. Right-click `iv-coop-install-v2.zip` > **Extract All**.
3. Open the new folder and double-click **`Install iv-coop.cmd`** (if Windows shows "Windows protected your PC":
   **More info** > **Run anyway**).
4. In the file window, go to your GTA IV folder and click **`GTAIV.exe`**, then **Open**. The window starts at
   `C:\Windows`; it does not scan drives.
5. If it warns the game version is not 1.2.0.59, type `CONTINUE` only if the game is the Complete Edition 1.2.0.59.
6. It says **Done!** Press any key. Start GTA IV from Steam: phone > Multiplayer, **F10** to host, **F11** to join.

## What the installer does

Same shape as the Liberty City Together repair setup:

- `Cmd` launcher: `title`, `set ICOOP_HOME=%~dp0`, `powershell.exe -NoLogo -NoProfile -STA`, shows exit code and
  "Send INSTALL-LOG.txt if anything failed", waits for a key.
- `Start-Transcript` to `INSTALL-LOG.txt` beside the script.
- Refuses while `GTAIV.exe` is running.
- `Pick` function: `OpenFileDialog` for `GTAIV.exe`, `InitialDirectory = $env:SystemRoot`, cancel stops setup.
- Shows the game file/product version. If it does not match 1.2.0.59, warns and asks the user to type `CONTINUE`.
- Checks the game folder is writable with a small probe file.
- **No FusionFix download and no browser.** Checks `dinput8.dll` and `plugins\GTAIV.EFLC.FusionFix.asi` already
  exist; if not, stops with one plain line.
- Turns Liberty City Together off: every `coopnet*` file in the game root and `plugins\` is **moved** to
  `GTAIV\.iv-coop-install-backup\<date-time>\LCT-disabled\` (same relative path) and listed in `manifest.txt`.
  Nothing is deleted.
- `InstallFile`: copies `iv-coop.asi` from beside the script to `plugins\iv-coop.asi`; if an old one exists it is
  copied to the backup first (hash-checked); the new file's SHA256 must equal
  `08849f36876f720d765c55ce7b7a504b47046ec4aa43649160570f7457603f60`.
- Saves the chosen game folder in `last-folder.txt` beside the script.
- Done line with phone > Multiplayer, F10 host, F11 join.
- Does not change antivirus settings or PowerShell execution policies. Needs no internet.

`Undo GTA IV Co-op.cmd` uses the last folder from `last-folder.txt` only if `Test-Path` finds `GTAIV.exe` there;
otherwise it shows the same `GTAIV.exe` picker. It moves `LCT-disabled` files back and removes `iv-coop.asi` (or
restores the saved older one).

## Virus-scan facts (no promises)

- The `iv-coop.asi` inside the zip is the **official plain mod file** from the upstream v0.11.0 release (the exact
  file embedded in the official installer, resource 101). SHA256 `08849f36…`.
- On VirusTotal that plain official `.asi` showed **3/69 detections, Microsoft undetected**, when checked on
  **2026-12-22**. The earlier 31/55 flags were on the official installer `.exe`, so this pack has **no compiled exe**.
- The scripts are unsigned. SmartScreen or a browser may still warn for a new downloaded zip. Not a virus result.

## Tested

Fake `GTAIV` folders with dummy files, run through the `.cmd` path with `-GameDir <fake> -AutoConfirm`:
- Install: moved `coopnet*` files from root and `plugins\` to the dated `LCT-disabled` backup, backed up the old
  `iv-coop.asi`, installed the new one with SHA256 `08849f36…`, FusionFix files untouched, `manifest.txt` correct,
  `last-folder.txt` saved, `INSTALL-LOG.txt` written.
- Missing FusionFix: `FAILED: FusionFix is not installed...`, nothing written.
- Undo from `last-folder.txt`: restored coopnet files and old `iv-coop.asi`; second test restored `coopnet.asi`
  and removed `iv-coop.asi`.

Not tested: clicking the `GTAIV.exe` dialog by hand, the version `CONTINUE` prompt by hand, a real game launch or
in-game run, a real SmartScreen prompt, or the target friend's PC.
