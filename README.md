# SlimeOS

Version **Release 3.0** · 2026-12-31 · build 178

## What's New in Release 3.0
- **DFPWM Music Player**: built-in `.dfpwm` audio player with library browsing, play/pause/stop/prev/next, click-to-seek progress bar, volume controls, auto-advance, native `cc.audio.dfpwm` decoding with a pure-Lua fallback, and Finder/desktop icons. Open `.dfpwm` files from Finder or the desktop, or launch Music Player from the Slime menu.
- **New interface**: redesigned windows, active/inactive title bars, drop shadows, top menu bar, Start/Slime menu, selection highlights, and desktop icon outlines.
- **Boot Screen & Startup Chime**: colored SlimeOS 3.0 splash screen with a square Minecraft Slime logo, progress bar, extension badges, and startup chord.
- **Slime Paint 2.0**: full 16-color palette (FG/BG), colored readable tools, and 1-page scaled printing via `Imagewriter`.
- **Minecraft Clock**: rotating Minecraft-style Day/Night dial with Sun/Moon/twilight sky, digital readout, and 12H/24H toggle.
- **Devices & Calculator**: redesigned interfaces with pixel-art driver icons in Devices and color-coded keys + keyboard input in Calculator.
- **Control Panel & Wallpapers**: 8 procedural wallpapers (`Hills`, `Night City`, `Slime`, `Solid color`, `Ocean`, `Sunset`, `Forest`, `Slimes`).
- **Performance & VFS**: O(1) `blit` color lookup, zero-allocation window canvas, faster boot & kernel loop, and precomputed VFS protection checks.
- **Standalone Games**: `Snake.lua` (with chiptune music, SFX, turn queue, and custom icon), `Frogger.lua`, and `Tetris.lua` for separate floppy disks.

## Installation & Updates
- To install on the internal drive without a floppy, run `SlimeOS_Installer_HDD.lua` (installs into `/SlimeOS`).
- Quick online installer (SlimeOS 3.0 + standalone games) in CC:Tweaked:
  `wget run https://raw.githubusercontent.com/nemudry1337/slimeos/main/Install.lua`
- The `update/` directory contains the files used by the built-in SlimeOS updater. Keep the directory structure and file bytes unchanged.
- For an offline installation on ComputerCraft, run `SlimeOS_Floppy_Installer_Store.lua`. Existing startup files are preserved as backups.
- To update from any earlier version via terminal:
  `wget run https://raw.githubusercontent.com/nemudry1337/slimeos/main/update/Updater`
- Requires a color computer or color terminal. Monochrome mode is no longer available.

---

## Модификация build 178: окна для `.lua` программ и полноэкранный режим

- Любая `.lua` программа запускается в отдельном окне и может работать в фоне после сворачивания.
- В меню приложений справа вверху (`... v`) у каждой строки окна есть кнопки `[F]` (на весь экран), `[-]` / `[+]` (свернуть / развернуть) и `[X]` (закрыть).
- Полноэкранный режим также включается пунктом `Fullscreen` / `На весь экран` в меню `Файл`.
- В полноэкранном режиме верхняя панель остаётся видимой: «Пуск» (`Slime`) продолжает работать, а на месте меню `Файл` отображается название открытого файла/окна; при клике по нему открывается меню с пунктами «Закрыть» и «Выйти из полноэкранного режима» (`Close` / `Exit Fullscreen`).
- При сворачивании, закрытии полноэкранного окна или переключении на другое окно полноэкранный режим автоматически выключается.
- Закрытие окна завершает программу; ошибки запуска и выполнения показываются прямо в окне программы.
- Оформление музыкального плеера (`music.lua`) осталось как в оригинале; во время воспроизведения на чёрном фоне списка треков за буквами проходят разноцветные полосы-эквалайзер (зелёные внизу, жёлтые в середине, красные сверху), которые поднимаются и опускаются в такт звуку и плавно гаснут при паузе и остановке.
- Обновлённый `music.lua` встроен в `update/System` (`.slimeos/lib/apps/music.lua`) и заменён в `update/apps/music.lua`; `SlimeOS.lua` теперь загружает плеер локально (`G.lazy("apps/music", ...)`), а не из облака.
- В `update/System` добавлены модули `.slimeos/lib/proc.lua` и `.slimeos/lib/apps/music.lua`, обновлён `SlimeOS.lua`; `update/manifest` и встроенные пакеты обоих установщиков синхронизированы.
