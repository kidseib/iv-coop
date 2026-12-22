# GTA IV Co-op — friend installer (script pack, no exe)

A small offline install pack for **iv-coop 0.11.0** (GTA IV: The Complete Edition, 1.2.0.59). It is a script
(`Install iv-coop.cmd` + `Install iv-coop.ps1`), not a compiled program, so there is no installer `.exe` in the
download. Based on upstream `DanOSG/iv-coop` tag `v0.11.0` (MIT License, Copyright (c) 2026 DanOSG and
contributors — see `LICENSE`).

## Download

- Asset on the release: **`iv-coop-install.zip`** (the only asset; no exe).
- Inside the zip (all at the top level, so "Extract All" makes a folder `iv-coop-install`):

| File | What it is |
|---|---|
| `Install iv-coop.cmd` | Double-click this. Runs the PowerShell script below. |
| `Install iv-coop.ps1` | Finds GTA IV, checks FusionFix, moves Liberty City Together files aside, installs `iv-coop.asi`, checks its SHA256. |
| `iv-coop.asi` | The official plain mod file, 2,501,632 bytes, SHA256 `08849f36876f720d765c55ce7b7a504b47046ec4aa43649160570f7457603f60` |
| `Undo GTA IV Co-op.cmd` + `.ps1` | Puts Liberty City Together files back and removes `iv-coop.asi` (or restores an older `iv-coop.asi` the installer saved). |
| `README.txt` | Short instructions for a non-technical player, including the SmartScreen clicks. |

## What the friend does

1. Close GTA IV.
2. Right-click `iv-coop-install.zip` > **Extract All**.
3. Open the `iv-coop-install` folder.
4. Double-click **`Install iv-coop.cmd`**.
5. It says **Done!** and shows the keys: phone > Multiplayer, **F10** to host, **F11** to join.
6. Press any key to close the window.
7. Start GTA IV from Steam.

If Windows shows **"Windows protected your PC"** / SmartScreen: click **More info**, then **Run anyway**. That
happens because the scripts are new and unsigned. Nothing else to click.

## What the installer does

1. Finds the GTA IV folder (`Steam\steamapps\common\Grand Theft Auto IV\GTAIV` with `GTAIV.exe`) from the Steam
   registry keys and `libraryfolders.vdf`. If it cannot find it, it shows one folder picker.
2. Refuses to run while `GTAIV.exe` is running.
3. Checks FusionFix is present: `dinput8.dll` and `plugins\GTAIV.EFLC.FusionFix.asi`. If either is missing it stops
   with one plain line. It does not download, bundle or change FusionFix.
4. Turns Liberty City Together off: every file or folder whose name starts with `coopnet` in the game root and in
   `plugins\` (for example `plugins\coopnet.asi`, `plugins\coopnet_env.txt`, root `coopnet_env.txt`) is **moved**
   (not deleted) to `GTAIV\.iv-coop-install-backup\<date and time>\LCT-disabled\`, keeping its relative path, and
   listed in `manifest.txt`.
5. Backs up an older `plugins\iv-coop.asi` (if any) to `.iv-coop-install-backup\<date>\plugins\iv-coop.asi`.
6. Copies `iv-coop.asi` from beside the script into `GTAIV\plugins\iv-coop.asi`, then checks the SHA256 is
   `08849f36876f720d765c55ce7b7a504b47046ec4aa43649160570f7457603f60`.
7. Shows Done and the hotkeys.

It does not touch `dinput8.dll`, `plugins\GTAIV.EFLC.FusionFix.asi`, game saves, or any folder outside the chosen
GTA IV folder. It needs no internet.

## What changes in the game folder

- Adds: `plugins\iv-coop.asi`
- Moves: `coopnet*` files from the game root and `plugins\` to `.iv-coop-install-backup\<date>\LCT-disabled\`
- Adds: `.iv-coop-install-backup\<date>\manifest.txt` (and a copy of any old `plugins\iv-coop.asi`)

To turn Liberty City Together back on: double-click `Undo GTA IV Co-op.cmd`. It moves the `LCT-disabled` files
back, removes `plugins\iv-coop.asi` (or restores an older `iv-coop.asi` if one was saved), and keeps the backup.

## Why Liberty City Together is moved

The upstream README says FusionFix is the only setup iv-coop is tested with and that other mods are untested.
Liberty City Together (`coopnet.asi`) is another GTA IV story co-op mod that hooks the same game script, phone and
Steam lobby systems, so both cannot run together. The installer moves it aside instead of deleting it.

## Virus-scan facts (no promises)

- The `iv-coop.asi` inside the zip is the **official plain mod file** from the upstream v0.11.0 release (the exact
  file embedded in the official installer, resource 101). Its SHA256 is
  `08849f36876f720d765c55ce7b7a504b47046ec4aa43649160570f7457603f60`.
- On VirusTotal, that plain official `iv-coop.asi` showed **3/69 detections, with Microsoft undetected**, when
  checked on **2026-12-22**. The earlier 31/55 flags were on the official installer `.exe`, which is why this pack
  has **no compiled exe on purpose**.
- This pack is **not signed** and has no code-signing certificate. Windows SmartScreen or a browser may still show
  a warning for a new downloaded zip/script. That is not a virus result. `README.txt` has the clicks.
- No file in this pack was uploaded to VirusTotal by the author of this folder; you can check the hash yourself.

## Tested

On fake `GTAIV` folders with dummy files only (no real game, game never launched), run through the `.cmd` path:
- `coopnet.asi`, `coopnet_env.txt` in root and `plugins\` moved to the dated `LCT-disabled` backup; old
  `iv-coop.asi` backed up; new `iv-coop.asi` written with SHA256 `08849f36…`; `dinput8.dll` and FusionFix `.asi`
  untouched; `manifest.txt` lists each step.
- Missing FusionFix: stopped with the one-line message; nothing written.
- `Undo GTA IV Co-op.cmd`: restored all coopnet files and the old `iv-coop.asi`; in a second test restored
  `coopnet.asi` and removed `iv-coop.asi`.

Not tested: the automatic Steam registry lookup and folder picker on a real machine without a path given, a real
game session with Liberty City Together, a real SmartScreen/antivirus prompt, and an in-game run of iv-coop.
