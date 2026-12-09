# !Shaggy_Core — Credits

!Shaggy_Core bundles four dungeon and raid addons into one so they can be switched on and off together.
All of the real work belongs to their authors. Each one keeps its own folder, files and license.

## Details! (`Details/`) and Tiny Threat (`TinyThreat/`)
- Version r236 by **Tercio** (Details! team). Damage meter; Tiny Threat is its threat plugin.
- Changes: all art, font and library paths point to `!Shaggy_Core\Raid\Details\`; its load check waits for `!Shaggy_Core`;
  saved settings that hold old paths are moved to the new path once on load; LibGraph's folder is written in.
  Tiny Threat now lives in `TinyThreat/`, loads right after Details, and starts when `!Shaggy_Core` loads.

## Decursive (`Decursive/`)
- Version 2.5.1-6-gd3885c5 by **Archarodim** (John Wellesz), based on the original Decursive 1.9.4 by Quu.
  Translations: Sylvin, Peter Sun, Ananhaid, Fenlis, Chkid, Hemathio, Swix, Athariel, StingerSoft, Freydis88, Floyddotnet, Vilogity, Dessa, Farook.
- Changes: icon, sound and texture paths point to `!Shaggy_Core\Raid\Decursive\`; its load check waits for `!Shaggy_Core`;
  version and About-panel text written in; key bindings moved into the shared `Bindings.xml`.

## GTFO (`GTFO/`)
- Version 2.5.3 by **Zensunim** of Malygos. Standing-in-bad alarm.
- Changes: alarm sound paths point to `!Shaggy_Core\Raid\GTFO\Sounds\`.

## GearScoreLite (`GearScoreLite/`)
- Version 1.84 by **Mirrikat45** and **Leo** (QDKP2 reader).
- Changes: its load checks wait for `!Shaggy_Core`.

## AtlasLoot Enhanced (now in the load-on-demand addon `!Shaggy_AtlasLoot`)
- Version v5.11.04 by **Hegarol** and the AtlasLoot team; credits Daviesh, Lag, Cellelach, Asurn, Pernicus and many others. GPL v2.
- Changes: image paths point to `!Shaggy_Core\Raid\AtlasLoot\Images\`; the five load-on-demand data packs are combined into one
  load-on-demand addon, `!Shaggy_Core_LootData` (one subfolder per pack), and AtlasLoot loads it by that name; its About page reads its details from the `!Shaggy_Core_LootData` toc.
  The Titan Panel AtlasLoot button in `!Shaggy_Core` now waits for `!Shaggy_Core`.
- Since 3.0.4x: AtlasLoot's code (`Raid\AtlasLoot\...`) and loot tables (`Raid\AtlasLootData\...`) live in the load-on-demand
  addon `!Shaggy_AtlasLoot`; its images stay in `!Shaggy_Core\Raid\AtlasLoot\Images\`. `Shaggy_AtlasLootLoad.lua` (new code by Shaggy)
  starts it a few seconds after login, or straight away from the world map or `/al`, `/atlasloot`, `/atlas`.

## Deadly Boss Mods loader (`Shaggy_DBMLoad.lua`)
- New code by **Shaggy**. Decides when the separate `DBM-*` folders load (in an instance or group, on `/dbm`, `/pull`,
  `/break`, `/rpull`, or a couple of seconds after login). DBM itself is by its own authors - see `DBM-Core/SHAGGY-NOTES.md`.

## Libraries
Each addon keeps the libraries it shipped with (Ace3, LibSharedMedia-3.0, LibGraph-2.0, NickTag-1.0, LibQTip-1.0, LibDataBroker, LibDBIcon and others), each by its own authors.

- **AtlasLoot on the world map** (Raid\AtlasLoot\Shaggy_AtlasLootMap.lua): new code by Shaggy. Opening the game's instance maps from the world map dropdown follows the idea of Mapster's Instance Maps module by Hendrik "Nevcairiel" Leppkes; map IDs from the WoWWiki SetMapByID list.
- **Atlas** (`AtlasLoot/Atlas/`): the instance maps (`Images/`) and the map legend data (`Shaggy_AtlasMapsData.lua`, from `AtlasMaps.lua`) of
  Atlas 1.17.0 by **Dan Gilbert**, updated by **Lothaer**, with the Atlas team and contributors. GPL v2 (`LICENSE-Atlas-GPLv2.txt`).
  Changes: the data table is renamed `ShaggyAtlas_Maps` and its name lookups fall back to English. The Atlas window itself is not included;
  the maps and legend are drawn on the world map by `Shaggy_AtlasLootMap.lua`.

## ShaggyAIO change (3.0.67)
- Details!: no longer joins the public "Details" chat channel (`Details/core/network.lua`, `EnterChatChannel`). It leaves it if
  already in it. Group/raid sync is unchanged.
