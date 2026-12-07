# Shaggy_QoL — Credits

Shaggy_QoL bundles small, always-on tweaks for the ChromieAIO pack. All original work belongs to the authors below.

## Zoom (`Zoom/`)
- Author: **Antiarc** (packaged r20081215111719)
- Pauses Lua garbage collection while the UI loads, then collects once and prints the load time.
- Unchanged.

## AllStats (`AllStats/`)
- Version 1.1 by **Ganoran**, credits **Lekyaira**
- Shows every stat next to the character window.
- Unchanged. License: GPLv3 (`AllStats/COPYING.rtf`).

## Outfitter (`Outfitter/`)
- Version 5.0 by **John Stephen** (wobbleworks.com). Gear sets and automatic gear swaps.
- Changes: art path base set to `!Shaggy_Core\QoL\Outfitter\` and the hard-coded Outfitter texture paths updated; key bindings now in `Bindings.xml` at the root.

## Postal (`Postal/`)
- Version 3.4.0 by **Xinhuan**; credits Ammo, Rabbit, Grennon, Mikk. Mailbox improvements.
- Change: version/title written in (they were read from its old `.toc`).

## Super Duper Macro (`SuperDuperMacro/`)
- Version 1.8.3 by **hypehuman**. Very long macros.
- Change: version written in (read from its old `.toc` and saved; a missing value would break its upgrade check).
- Bug fixes (3.0.51, marked "ShaggyAIO fix" in the code): long macros with blank lines ran lines twice; a button macro
  missing from the Blizzard macro list broke the SDM list and the Blizzard macro window; one-line "#sdm" macros errored;
  Collapse/Expand all missed folders; Send was enabled for folders; non-number version replies errored; `/sdm test` errored.
- One-button sequences (`Shaggy_SDMSequence.lua`, new code by **Shaggy**, 3.0.52+): `#sequence`, `#pre`, `#post`, `#loop`,
  `#reset`, `#gcd` in any SDM button/floating macro; `/sdm seq` shows the format. The idea - a secure button that steps
  through a list on each press - comes from **GnomeSequencer** by **semlar** and **GSE: Gnome Sequencer Enhanced** by
  **TimothyLuke**; no code from either is included.

## Talented (`Talented/`)
- Version v2.4.8 by **Jerry** (Kader edition). Talent and glyph planner.
- Change: three texture paths updated to `!Shaggy_Core\QoL\Talented\`.

## Changes made for Shaggy_QoL (by Shaggy)
- Combined the addons into one folder with a single `.toc`. Code changes are listed under each addon above; saved settings carried over.
