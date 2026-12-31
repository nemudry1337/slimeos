# SlimeOS

Version **Release 2.0** · 2026-12-31 · build 123

## What's New in Release 2.0
- **DFPWM Music Player**: built-in `.dfpwm` audio player with library browsing, play/pause/stop/prev/next, click-to-seek progress bar, volume controls, auto-advance, native `cc.audio.dfpwm` decoding with a pure-Lua fallback, and Finder/desktop icons. Open `.dfpwm` files from Finder or the desktop, or launch Music Player from the Apple menu.
- **Mac OS 9.0 Platinum UI**: redesigned windows, active/inactive title bars, drop shadows, top menu bar, Start/Slime menu, selection highlights, and desktop icon outlines.
- **Boot Screen & Startup Chime**: colored SlimeOS 2.0 splash screen with a square Minecraft Slime logo, progress bar, extension badges, and Mac OS 9.0 startup chord.
- **Slime Paint 2.0**: full 16-color palette (FG/BG), colored readable tools, and 1-page scaled printing via `Imagewriter`.
- **Minecraft Clock**: rotating Minecraft-style Day/Night dial with Sun/Moon/twilight sky, digital readout, and 12H/24H toggle.
- **Devices & Calculator**: redesigned Platinum interfaces with pixel-art driver icons in Devices and color-coded keys + keyboard input in Calculator.
- **Control Panel & Wallpapers**: 8 procedural wallpapers (`Hills`, `Night City`, `Slime`, `Solid color`, `Ocean`, `Sunset`, `Forest`, `Slimes`).
- **Performance & VFS**: O(1) `blit` color lookup, zero-allocation window canvas, faster boot & kernel loop, and precomputed VFS protection checks.
- **Standalone Games**: `Snake.lua` (with chiptune music, SFX, turn queue, and custom icon), `Frogger.lua`, and `Tetris.lua` for separate floppy disks.

## Installation & Updates
- To install on the internal drive without a floppy, run `SlimeOS_Installer_HDD.lua` (installs into `/SlimeOS`).
- Quick online installer (SlimeOS 2.0 + standalone games) in CC:Tweaked:
  `wget run https://raw.githubusercontent.com/nemudry1337/slimeos/main/Install.lua`
- The `update/` directory contains the files used by the built-in SlimeOS updater. Keep the directory structure and file bytes unchanged.
- For an offline installation on ComputerCraft, run `SlimeOS_Floppy_Installer_Store.lua`. Existing startup files are preserved as backups.
- To update from any earlier version via terminal:
  `wget run https://raw.githubusercontent.com/nemudry1337/slimeos/main/update/Updater`
- Requires a color computer or color terminal. Monochrome mode is no longer available.
