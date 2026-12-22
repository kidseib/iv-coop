# GTA IV Co-op (easy-install fork)

A co-op mod for **Grand Theft Auto IV: The Complete Edition**. Up to **4 players** play the story together across
**GTA IV**, **The Lost and Damned** and **The Ballad of Gay Tony**. One player hosts and plays their own save and
story. Everyone else joins that world as their own character and plays the missions alongside the host. Your own
saves are never loaded or changed when you join someone else's game.

> **This is an easy-install fork of [DanOSG/iv-coop](https://github.com/DanOSG/iv-coop), based on v0.11.0.**
> All the mod code is the original author's. This fork only changes how it is installed: no `.exe` installer,
> just the official mod file and a small `.cmd` script.

**[Download for this fork](https://github.com/kidseib/iv-coop/releases) · [Original project](https://github.com/DanOSG/iv-coop) · [Original website](https://danosg.github.io/iv-coop/)**

## What you need

- GTA IV: The Complete Edition on Steam, version **1.2.0.59**, on Windows.
- **Every player owns their own copy** of the game, and plays on their own PC.
- **FusionFix 5.1.2** (it provides the ASI loader). If you already installed Liberty City Together with the repair
  setup, FusionFix is already there. If you have never modded the game, the installer can download and install it
  for you (about 200 MB, official file, hash checked).
- The Complete Edition includes both episodes, so nothing else is needed for The Lost and Damned or The Ballad of
  Gay Tony.

## Install (this fork)

**Why this fork exists.** The official `iv-coop-setup-<version>.exe` installer is unsigned, packs the mod's DLL
inside it and downloads the FusionFix pack, so many antivirus engines guess trojan (it showed 31 of 55 on
VirusTotal). This fork drops the `.exe`: it ships the plain official `iv-coop.asi` in a zip with a small `.cmd`
installer script. There is no program to install. The only download is optional: FusionFix 5.1.2, and only if your
GTA IV folder does not have it yet.

1. Download `iv-coop-install-v3.zip` from the [releases page](https://github.com/kidseib/iv-coop/releases) and
   compare its SHA-256 with the one on the release.
2. Right-click the zip > **Extract All**, open the folder and double-click **`Install iv-coop.cmd`**.
3. Click `GTAIV.exe` in your game folder and press Open. If the game version warning appears, type `CONTINUE`
   only if your game is Complete Edition 1.2.0.59.
4. If FusionFix is missing, it says so and asks **Download and install FusionFix 5.1.2 now? (Y/N)**. Type `Y`
   (about 200 MB). It downloads the official file, checks its SHA-256 and installs it.
5. It switches **Liberty City Together** off (its `coopnet*` files are moved, not deleted, into
   `GTAIV/.iv-coop-install-backup/<date>/LCT-disabled/`), copies `plugins/iv-coop.asi` and checks its SHA-256.
6. Start GTA IV from Steam. In game: phone > **Multiplayer**, or **F10** to host and **F11** to join.
7. To switch back to Liberty City Together, double-click **`Undo GTA IV Co-op.cmd`**. It puts the `coopnet*` files
   back and removes `iv-coop.asi`.

Everyone in the group should have the same mod version.

### Antivirus and virus flags

- **There is no `.exe` in this package.** Nothing to install, nothing to sign.
- `iv-coop.asi` inside the zip is the official plain mod file from v0.11.0 (SHA-256
  `08849f36876f720d765c55ce7b7a504b47046ec4aa43649160570f7457603f60`). On VirusTotal it showed 3 of 69 engines
  flagging it (Cynet, Symantec, Trapmine, all machine-learning guesses) and Microsoft clean, checked 2026-12-22.
  Game mods that load into a game and talk over the network often get a few guesses like that.
- The FusionFix file it can download comes from the official ThirteenAG GitHub release and its SHA-256 is checked
  before use (`1384067a2d2f09df2df80c4378407ad7c742be0e3b99f090633d50820bb2450`).
- The `.cmd` / `.ps1` scripts are unsigned, so Windows SmartScreen may still show "Windows protected your PC",
  usually because the zip is new. Click **More info** > **Run anyway**. The scripts are plain text: open
  `Install iv-coop.ps1` in Notepad to read every line.
- Only download from this repo's [Releases page](https://github.com/kidseib/iv-coop/releases). Never run a "fix" or
  download link someone posts in an issue or comment.

## Host or join a game

Use your in-game phone and open **Multiplayer**.

- **Host:** choose **Host**. You get a **6-digit password**. Share it with your friends.
- **Or invite through Steam:** once you're hosting, open the Steam overlay (Shift+Tab), right-click a friend and
  choose **Invite to game**.
- **Join:** choose **Join** and enter the host's password. The connection goes through Steam, so nobody has to open
  router ports.
- **Leave** when you are done, or **Go to host** if you got separated.

If the phone menu isn't available: the host presses **F10**, and a joiner presses **F11** (it joins the address in
`plugins/iv-coop.ini` under `[Net] JoinAddress`). Pressing the same key again leaves the session.

The host's story is what everyone plays. In The Lost and Damned or The Ballad of Gay Tony, everyone must be in the
same episode as the host.

### Co-op settings (host decides)

Team fire (Off / On / No aim), Revive, Shared pay, Radio sync, Weather sync, Partner blips, Scenes (host camera or
your own), Ambient sync (shared pedestrians and traffic: Off by default, then Low, Mid, High or Max), Invasions.

### Activities

Bowling, darts, pool, air hockey and golf; in The Lost and Damned arm wrestling, hi-lo cards and the bike races; in
The Ballad of Gay Tony the fight club and the skydive/boat/car races. Stand near the host when they start the
activity. Gang wars (TLAD) and drug wars (TBoGT) are fought together.

## Reporting bugs

- In the game: phone > Multiplayer > **Save logs**, or press **Ctrl+Shift+L**. A zip appears on your **Desktop**.
- If the game won't start: the mod writes `plugins/iv-coop.log`. Attach that file.

Open an issue on the [original project](https://github.com/DanOSG/iv-coop/issues) and attach the zip, with a short
description of what you were doing (which mission, what went wrong). For problems with this fork's installer, open
an issue on [this fork](https://github.com/kidseib/iv-coop/issues).

## Uninstall

Double-click **`Undo GTA IV Co-op.cmd`** from the zip. It removes `plugins/iv-coop.asi` and puts any earlier copy
back, and moves the Liberty City Together files back from `GTAIV/.iv-coop-install-backup/`. FusionFix files are
left alone.

## Known limitations

- Early access: invasions, the multiplayer activities, the character creator, shared pedestrians and traffic, and
  the Episodes support have had little play-testing.
- The Episodes' own minigames and some HUD meters aren't fully shared yet.
- The radio can hiccup briefly when a song changes.

## Credits and license

Original mod by DanOSG and contributors: [github.com/DanOSG/iv-coop](https://github.com/DanOSG/iv-coop). Reworked
installer in `friend-installer/` on the `dev/friend-installer` branch.

iv-coop is released under the [MIT license](LICENSE). The Cinzel font in `src/render/assets` is under the SIL Open
Font License ([OFL.txt](src/render/assets/OFL.txt)), and the libraries fetched at build time (MinHook, Dear ImGui,
ENet) keep their own licenses.

## Disclaimer

This is an unofficial fan project. It is **not affiliated with, endorsed by or sponsored by Rockstar Games or
Take-Two Interactive**, nor with TJGM or the makers of FusionFix. Grand Theft Auto and related names belong to
their owners. You need your own legal copy of the game. Use the mod at your own risk.

## For developers

See the [original project](https://github.com/DanOSG/iv-coop) for the mod source, features, architecture and tests,
and `friend-installer/` on the `dev/friend-installer` branch for this fork's installer scripts.
