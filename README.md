# **iFruit Player and Flipper Zero mods for GTA VI**

Two unofficial Story Mode mods for the Xbox Series build of GTA VI running on PC through VODKA, using the ViceHook script loader. Other ViceHook-supported loaders are untested.

## **iFruit Player: what it can do**
- Adds a music app to the in-game phone, with its own icon.
- Plays radio songs by station, with play, pause, auto next, volume and song progress.
- Keeps playing in your car after you get out, and can follow you on headphones.
- Sounds muffled outside a car with the windows up, clear with them down, and fades with distance.
- Has a car windows switch in the app.

## **Flipper Zero: what it can do**
- Finds nearby CCTV cameras and lets you view them, look around, zoom and switch them off inside the mod.
- Offers a three-step lock minigame that opens supported vault doors.
- Can be hidden, and hides itself when left idle.
- Open it with **K** (or LB + RB). It is a game effect only and cannot hack anything real.

## **What the installers install**
**Install_iFruit_Player.bat**
- ffmpeg (through winget), if missing.
- ViceHook 0.30.0, downloaded from its GitHub release.
- vicerpf (from the ViceHook download) and its `vicerpf_mods.dll` file loader.
- The app in `mods\scripts\ifruit_player`.
- Songs converted on your PC from your own game, plus a modified copy of the UI icon file in your mods folder.

**Install_Flipper_Zero.bat**
- The mod in `mods\scripts\flipper_zero`.
- ViceHook 0.30.0, only if it isn't already there.

## **What you need**
- Windows 10 or 11, VODKA and a legally acquired copy of the game.
- An internet connection, and several GB of free space for iFruit Player.

## **Installing**
- Close the game and VODKA.
- Double-click the installer (not as administrator) and follow the prompts.

## **Uninstalling**
- Run `Uninstall_iFruit_Player.bat` or `Uninstall_Flipper_Zero.bat`.
- ViceHook and ffmpeg are left in place, because other mods or programs may use them.

## **No piracy and no game files**
- This project does **not** promote or support piracy of any kind.
- It does **not** contain, distribute or download any game files, game code or music. It includes only its own scripts and icon, plus lists of song titles and internal file names.
- Audio and icon changes are made locally from **your own** copy of the game, for personal use.
- Do **not** share or re-upload converted songs, modified game files or anything else taken from the game. Requests for game files will be refused.

## **Disclaimer**
- Not affiliated with or endorsed by Rockstar Games, Take-Two Interactive, Flipper Devices, or any artist or label. Names and trademarks belong to their owners.
- Third-party tools (ViceHook, vicerpf, ffmpeg) have their own licences.
- Use at your own risk, and follow the game's terms and your local laws. Back up your saves.
- These mods are a work in progress, and some features depend on your game version.
