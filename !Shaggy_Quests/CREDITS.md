# Shaggy_Quests — Credits

Shaggy_Quests is a repackaged Questie-335 for World of Warcraft 3.3.5a (WotLK).
It replaces EveryQuest and QuestCompletist in the ChromieAIO pack.
All original work belongs to the authors below.

## Questie (original addon)
- Authors: **Aero, Logon, Muehe, TheCrux (BreakBB), Drejjmit, Dyaxler, Schaka, Zoey** and all Questie contributors
- Source: https://github.com/Questie/Questie
- Original README kept as `README-Questie.md`

## Questie-335 (3.3.5a port)
- Version: 9.5.1, branch `335`
- Maintainer: **widxwer**
- Source: https://github.com/widxwer/Questie (archived Feb 2026)

## MobInfo2 (merged in, `MobInfo2/`)
- Version v3.75 by **Skeeve & Dizzarian** (CurseForge project `mobinfo2`)
- Adds mob health/mana, XP and kills-to-level, loot and kill stats, and a mob database search.
- Code unchanged. Its key binding file moved to the addon root (`Bindings.xml`), as WoW requires.
- `MI2_Import.lua` was listed in MobInfo2's `.toc` but never shipped; it is left out.

## Cromulent (merged in, `Cromulent/`)
- Version v1.5.2 by **phyber**; credits **ckknight** (Cartographer_ZoneInfo, which it is based on)
- Shows zone level range, instances and fishing level when you hover a zone on the world map.
- Code unchanged. Embeds LibTourist-3.0, LibBabble-Zone-3.0 and Ace3 (their own licenses apply).

## TomTom (merged in, `TomTom/`)
- Version v40000-1.0.0 by **jnwhiteh (Cladhaire)**. Waypoint arrow; Questie uses it when present.
- Changes: art/sound paths to `!Shaggy_Quests\TomTom\`; load checks wait for `!Shaggy_Core`; version written in.

## _NPCScan (merged in, `_NPCScan/`)
- Version 3.3.5.5 by **Saiket**, GPLv3. Translations: Pettigrow (frFR), kdw112 (koKR), StingerSoft (ruRU), s8095324 & pepper_ep (zhTW). Rare-NPC alerts.
- Changes: uses its own namespace table instead of the shared addon table; version written in; key binding moved into the shared `Bindings.xml`.

## License
- Questie's team permits forks and copied code under **GPLv3**, except the Questie name and logo; see `LICENSE.md`.
  Full GPLv3 text: `gpl-3.0.txt`. Shaggy_Quests is distributed under GPLv3 on that basis.
- The addon is renamed (Shaggy_Quests) per that condition. Some in-game text still says "Questie"; no Questie logo file is bundled.
- Libraries under `Libs` and `Compat\Libs` keep their own licenses.

## Changes made for Shaggy_Quests (by Shaggy)
- Renamed the addon to Shaggy_Quests (`Shaggy_Quests.toc`, title, version tag `-shaggy1`).
- Kept only the WotLK 3.3.5a load path; removed the unused Classic/TBC/Season of Discovery
  databases, lookups and `.toc` files (130 MB to 59 MB). The removed files are not loaded by the 3.3.5a `.toc`.
- Fixed three hard-coded `Interface\Addons\Questie\` icon paths so they point to this folder.
- Minimap button Left Click now closes the menu if it's already open (`Modules/MinimapIcon.lua`).
- Merged MobInfo2 into this addon (`MobInfo2/`, version tag `-shaggy2`).
- Merged Cromulent into this addon (`Cromulent/`, version tag `-shaggy3`).
- Added `LICENSE.md` (upstream Questie licensing notes) and `gpl-3.0.txt`.
- Speed changes (3.0.3x): the raw quest/NPC/item/object databases moved to the load-on-demand addon
  `!Shaggy_Quests_DB` and the lookup translations to `!Shaggy_Quests_Locales` (only loaded for non-English text);
  start-up steps run in time-limited slices instead of one per frame (`QuestieInit.lua`, `AvailableQuests.lua`,
  `QuestieMap.lua`, `QuestieValidateGameCache.lua`); `Shaggy_QuestieTiming.lua` prints "Questie ready in ...".
- The `.toc` Version is the pack version; Questie's own version is `X-Questie-Version`, read by `QuestieLib.lua`
  so a pack update doesn't rebuild the database.
- TomTom moved into this addon (see above).
