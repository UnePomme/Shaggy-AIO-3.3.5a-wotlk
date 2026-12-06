# Shaggy_Move — Credits

Shaggy_Move is a merge of two existing addons for World of Warcraft 3.3.5a (WotLK).
All original work belongs to the authors below; Shaggy_Move only combines and adapts it.

## MoveAnything (base addon)
- Version merged: 11.b2 (3.3-9.1, dev-13)
- Authors:
  - Classic: **Skrag** (MA! 1.12)
  - Mod: **Jason** (MoveAnything! vJ.11000.2)
  - TBC: **Vincent** (MoveAnything! V.2.66)
  - WotLK & Cataclysm: **Wagthaa** @ Earthen Ring EU
- Files from MoveAnything: `MoveAnything.lua`, `MoveAnything.xml`, `MoveAnythingBlizzardOptions.xml`,
  `MoveAnythingFrameEditor.lua`, `MoveAnythingVirtualMovers.xml`, `localization.en.lua`, `Bindings.xml`,
  `MinimapMaskSquare.tga`

## BlizzMove (window-drag feature)
- Version: v0.7
- Author: **yess**
- `Shaggy_WindowDrag.lua` is a port of BlizzMove's drag-to-move and Ctrl+wheel scaling,
  rewritten to store positions in MoveAnything's settings.

## Changes made for Shaggy_Move (by Shaggy)
- Renamed the addon to Shaggy_Move (`.toc`, options category, minimap mask texture path, metadata lookups).
- Added `Shaggy_WindowDrag.lua` (BlizzMove-style window dragging, `/madrag` toggle).
- Removed the "MoveAnything!" button from the Esc menu (open MoveAnything with `/move`).
- No other changes to MoveAnything's code.
