# Deadly Boss Mods in ShaggyAIO

Deadly Boss Mods - WotLK 3.3.5a backport (DBM-Warmane, https://github.com/Zidras/DBM-Warmane/), version 10.0.22.
Authors: **Barsoom, Bunny67, Zidras**, the DBM-Frostmourne contributors and the original **DBM team** (Tandanu, Nitram,
MysticalOS and others). All of the real work belongs to them.

License: Creative Commons Attribution-NonCommercial-ShareAlike 3.0 (`license.txt` in this folder). ShaggyAIO is free
and non-commercial; these notes are the credit and change list the license asks for. ShaggyAIO is not made or endorsed
by the DBM authors.

Voice pack `DBM-VPVEM` ("VEM English Female", packaged by **Iceoven**; voice files by **Chouu@Arthas (US)**): its
license says "All Rights Reserved" (`DBM-VPVEM/license.txt`). Included unchanged except for the removals below;
if the author wants it removed from the pack, it will be.

ShaggyAIO ships the 34 `DBM-*` folders under their original names (DBM loads its modules, sounds and options by them).
Only Classic, TBC and WotLK content is included.

## Changes made for ShaggyAIO (by Shaggy)
- `.toc` files: `## Version` is the ShaggyAIO pack version; DBM's own version moved to `X-DBM-Version` (DBM reads its
  version from its code, not the toc). Titles in the AddOns list changed to "Shaggy_DBM ..." (translated titles removed).
- `DBM-Core`, `DBM-StatusBarTimers`, `DBM-SpellTimers` and `DBM-VPVEM` are load-on-demand; `!Shaggy_Core`'s
  `Raid/Shaggy_DBMLoad.lua` starts them (in an instance or group, on `/dbm`, `/pull`, `/break`, `/rpull`, or a couple of
  seconds after login). No DBM code was changed for this.
- `DBM-VPVEM`: 242 voice files that no included module can play (later-expansion bosses) were taken out (kept in the
  ShaggyAIO project's `_cut` folder).
