# Shaggy_Loot — Credits

Shaggy_Loot collects loot and vendor tweaks for the ChromieAIO pack. All original work belongs to the authors below.

## xMerchant (`xMerchant/`)
- Version 101016, Copyright (c) 2010 **Nils Ruesch** (http://wow.shantalya.de)
- Unchanged. It reads its addon name at runtime, so it works inside Shaggy_Loot as is.

## Scrap (`Scrap/`)
- Copyright 2008-2010 **Jaliborc (João Cardoso)**, GNU GPL v3 (see `Scrap/License.url`)
- Marks junk and sells it all with one click at a vendor. Code unchanged.
- **Scrap_Merchant** and **Scrap_Options** stay separate load-on-demand addons. Changes there:
  dependency `Scrap` → `!Shaggy_Core`, and Scrap_Merchant's texture paths now point to `!Shaggy_Core\Loot\Scrap\Textures`.

## XLoot (`XLoot/`)
- Version r367 (0.91.1) by **Xuerian**. Credits from the original: fenlis (koKR), Cinedelle (frFR), #wowace. Replaces the loot window. Code unchanged; embeds Ace2 libraries.

## EasyLoot (`EasyLoot/`)
- Version 1.7.0.0 by **Zaman**. Automatic need/greed/pass rules. Change: version number written in (it was read from its old `.toc`).

## LootHog (`LootHog/`)
- Version 3.3.3 by **Chompers, Suan, dinesh, Erytheia, IronEagleNZ**. Tracks /random rolls. Code unchanged; key binding moved to the shared `Bindings.xml`.

## Load-on-demand parts (separate folders)
- `!Shaggy_Loot_ScrapMerchant` (was Scrap_Merchant) and `!Shaggy_Loot_ScrapOptions` (was Scrap_Options), by Jaliborc, GPLv3. Renamed; load calls and art paths updated to match.

## Changes made for Shaggy_Loot (by Shaggy)
- Moved xMerchant and Scrap into module folders with a single `.toc`.
