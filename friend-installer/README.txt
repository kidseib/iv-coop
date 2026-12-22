GTA IV CO-OP 0.11.0 - EASY INSTALL
==================================

Extract the whole ZIP to a writable folder, then double-click Install iv-coop.cmd.
Select the GTAIV.exe you actually launch. No drive scanning.

What it does
- Installs the co-op mod iv-coop.asi from this folder into GTAIV\plugins.
- Turns Liberty City Together off: moves coopnet* files from the game folder and
  plugins\ into GTAIV\.iv-coop-install-backup\<date>\LCT-disabled\.
- Backs up any file it replaces. Nothing is deleted.
- If FusionFix is already installed, it uses it and downloads nothing.
- If FusionFix is missing, it can download FusionFix 5.1.2 (about 200 MB) from
  its official GitHub page and install it. This needs internet for that step.

What to do
1. Close GTA IV.
2. Right-click iv-coop-install-v3.zip and click "Extract All".
3. Open the new folder and double-click "Install iv-coop.cmd".
4. In the window, go to your GTA IV folder and click GTAIV.exe.
   Then click Open.
5. If it warns the game version is not 1.2.0.59, type CONTINUE only if you know
   your game is the Complete Edition 1.2.0.59.
6. If it says "FusionFix 5.1.2 is needed and is not installed." and asks
   "Download and install FusionFix 5.1.2 now? (Y/N)", type Y and press Enter.
   Wait for the download (about 200 MB).
   - If the download fails, the official FusionFix page opens in your browser.
     Download the file "GTAIV.EFLC.FusionFix.zip", then pick it in the window.
   - If you type N, setup stops and changes nothing.
7. Read the window. It should say "Done!".
8. Press any key to close the window.
9. Start GTA IV from Steam.
10. In game: open the phone > Multiplayer.
    Press F10 to host. Press F11 to join a friend.

If Windows shows "Windows protected your PC"
This can happen because the script is new and unsigned. It is not a virus report.
1. Click "More info".
2. Click "Run anyway".
Nothing else to click.

If Windows asks "How do you want to open this file"
Choose "Windows Command Processor" or "Run". Do not choose a web browser.

To turn Liberty City Together back on
- Double-click "Undo GTA IV Co-op.cmd" in the same folder.
- It uses the last GTA IV folder, or asks you to pick GTAIV.exe again.
- It puts your Liberty City Together files back and removes iv-coop.asi.
- It leaves FusionFix files in place, like the FusionFix files stay after a
  normal FusionFix uninstall.

Notes
- The iv-coop.asi in this folder is the official mod file from iv-coop 0.11.0.
- Its SHA256 is 08849f36876f720d765c55ce7b7a504b47046ec4aa43649160570f7457603f60
- FusionFix is downloaded only from the official link in the script. The ZIP is
  checked before use: SHA256 138f4067a2d2f09df2df80c4378407ad7c742be0e3b99f090633d50820bb2450.
- No antivirus settings or PowerShell execution policies are changed.
- INSTALL-LOG.txt in the installer folder shows what happened. Send it if
  anything failed.
