# !Shaggy_Core — Credits

Chat addon for ChromieAIO. All credit for the code goes to the original authors.

## Prat 3.0 (`Prat/`)
- Version 3.4.4 by **Sylvanaar** and the Prat Dev Team (Sylvanaar, Fin, Curney, Krtek)
- Credits from the original: Industrial, Ammo, Cirk, Yrys (ChatLink), Leuchtturm, AnduinLothar, Satrina, <CWDG>昏睡墨鱼&月色狼影
- License: GNU GPL v3 (`Prat/LICENSE.txt`). Bundled fonts keep their own licenses (`Prat/fonts/font info and licenses/`).

## Prat-3.0_Libraries (`Libs/`)
- Packaged by Sylvanaar. Ace3, LibSharedMedia-3.0, LibSink-2.0, LibBabble-Class-3.0, AceGUI-3.0-SharedMediaWidgets,
  LibDataBroker-1.1, LibDBIcon-1.0, LibAlts-1.0 — each under its own license.

## Prat-3.0_HighCPUUsageModules
- By Sylvanaar. It only pointed at `modules/highcpu.xml` inside Prat, which this addon now loads directly.

## WIM (`WIM/`)
- Version 3.3.7 by **Pazza** (Bronzebeard), wimaddon.com
- Whisper windows that work like an instant messenger.
- Changes: art/sound path base changed to `!Shaggy_Core\Chat\WIM` (`WIM.lua`, plus two hard-coded paths in `MessageWindows.lua` and `History.lua`); key bindings moved into the shared `Bindings.xml`; saved settings carried over.
- License: none stated in its files, so the author keeps all rights by default; included for personal use with credit. Embedded libraries keep their own licenses (Astrolabe is LGPL).

## Changes made for the merge (Shaggy)
- Prat and its libraries placed in subfolders with one `.toc`; Prat's `Bindings.xml` moved to the root.
- Sound, font and texture paths changed from `Prat-3.0\` to `!Shaggy_Core\Chat\Prat\`
  (`addon/addon.lua`, `fonts/fonts.lua`, `modules/CopyChat.lua`, `services/folderlocation.lua`).
- Saved settings (Prat3DB, Prat3HighCPUPerCharDB) carried over.

## ShaggyAIO change (3.0.64)
- Tab channel switching while typing (`Shaggy_TabChat.lua`, new code by Shaggy): Tab / Shift-Tab on an empty chat box,
  Ctrl-Tab with text. Uses Blizzard's ChatEdit_CustomTabPressed hook; Prat's name completion is unchanged.

## ShaggyAIO addition (3.0.73)
- ShaggyTranslate (`Shaggy_Translate.lua`, new code by Shaggy): turns on the chat log for the Shaggy Translate companion and sends
  chat in another language through it. Translations by Google Translate, done by the companion program outside the game.
- 3.0.74: talks to the companion through a small strip of coloured squares at the top-left of the screen (the 3.3.5a chat log
  file is only written out rarely, so it could not be used).
- 3.0.75: back to the chat log (the strip is gone); the addon now makes the game write the log out after each chat line.
- 3.0.77: the chat log is not written while playing on this client, so the screen link is back, now as a line 1 pixel tall along the top edge.
