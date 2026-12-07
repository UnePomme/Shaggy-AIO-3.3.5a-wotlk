# !Shaggy_Core — Credits

!Shaggy_Core bundles six interface addons into one so they can be switched on and off together.
All of the real work belongs to their authors. Each one keeps its own folder, files and license.

## ButtonFacade (`ButtonFacade/`)
- Version 3.3.5 by **StormFX** and **JJ Sheets**. Button skinning (LibButtonFacade).
- Changes: uses its own namespace table instead of the shared addon table, and keeps the name "ButtonFacade" that LibButtonFacade looks for.

## Bartender4 (`Bartender4/`)
- Version 4.4.2-12-g94f3b58 by **Nevcairiel**. Action bars.
- Changes: none to its code. Its key bindings moved into the shared `Bindings.xml`.

## OmniCC (`OmniCC/`) and OmniCC Config (`!Shaggy_UI_OmniCCConfig`)
- Version 3.0.4 by **Tuller** (Jason Greer). Cooldown numbers.
- Changes: the options load from `!Shaggy_UI_OmniCCConfig` (still load-on-demand); version written in.

## Quartz (`Quartz/`)
- Version 3.0.3.1 by **Nevcairiel** and **Nymbia**. Credits from Quartz: Ammo (code based on PitBull_CastBar), kergoth (Tradeskill Merge idea), Roartindon (Lag Embed mode).
- Changes: bar textures point to `!Shaggy_Core\UI\Quartz\textures\`.

## SexyMap
- Removed in v3.0 (kept in `_cut`). The minimap button bag (`MinimapButtons/`, new code by Shaggy) handles minimap buttons instead.

## SimpleUnitFrames (`SimpleUnitFrames/`)
- Version v2.3.2 by **Pneumatus**, credits Rophy and Xan. Unit frame extras.
- Changes: none to its code.

## Libraries
Each addon keeps the libraries it shipped with (Ace3, LibSharedMedia-3.0, LibDogTag, LibKeyBound, LibDBIcon, LibWindow, LibBabble, LibBetterBlizzOptions and others), each by its own authors.

## Diablo Art Bar (`Bartender4/DiabloArt.lua`, `Bartender4/media/DiabloArt/`)
- New Bartender4 module by **Shaggy**, modelled on the Blizzard Art Bar (CMTitan / Nevcairiel).
- Artwork from **DiabolicUI** by **Lars Norberg** (Goldpaw), MIT License, unchanged (notice in `media/DiabloArt/LICENSE.txt`):
  action bar frames for 1, 2 and 3 bars (plain and with an XP groove), the vehicle frame, demon and angel statues,
  skull crest and XP bar backdrops.

## Diablo Orbs and Diablo NPC Bar (`Bartender4/DiabloUnits.lua`)
- New Bartender4 modules by **Shaggy**: health and power globes, and a wide Diablo-style target bar with boss/elite borders.
  The orb drawing follows DiabolicUI's orb handler. Artwork from DiabolicUI by **Lars Norberg** (Goldpaw), MIT License,
  read from `DiabolicUI/media/`. The NPC bar stays visible while riding a vehicle and has Bartender's Visibility tab (3.0.55).

## DiabolicUI artwork (`DiabolicUI/media/`)
- From DiabolicUI 1.0 by **Lars Norberg** (Goldpaw), MIT License (`DiabolicUI/LICENSE.txt`). Only the artwork, fonts and
  sounds are kept, unchanged; the Diablo parts of Bartender4, HealBot and the Escape menu read them from here.
  The full DiabolicUI interface was taken out of the pack (kept in `ChromieAIO\_cut\DiabolicUI-code-from-Core`).
