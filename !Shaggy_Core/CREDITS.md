# !Shaggy_Core — Credits

!Shaggy_Core is the whole ChromieAIO pack in one addon folder. Every addon inside it is a **module** you can
switch on or off in Shaggy_Hub (Esc menu or `/shub`); the window shows each module's code size. Each part keeps
its own `CREDITS.md` (and `LICENSE-NOTICE.md` / `LICENSE.txt` where it has one) naming the original authors and
what was changed. All of the real work belongs to them.

| Folder | What's in it |
|---|---|
| `Media/` | Shared media (LibSharedMedia, ChatSounds sounds) — always on |
| `Hub/` | Shaggy_Hub module switches + Addon Control Panel (sylvanaar, Rophy, Saien) — always on |
| `Move/` | MoveAnything + window drag |
| `UI/` | Bartender4 (+ Diablo Art Bar, Diablo Orbs, Diablo NPC Bar), ButtonFacade, OmniCC, Quartz, SimpleUnitFrames, DiabolicUI |
| `Bags/` | Bagnon, JPack |
| `Loot/` | xMerchant, Scrap, XLoot, EasyLoot |
| `Craft/` | Recipe Radar, Profession Capper, AH deposit fix |
| `QoL/` | Zoom, AllStats, Outfitter, Postal, Super Duper Macro, Talented |
| `Chat/` | Prat, WIM |
| `Plates/` | Tidy Plates, Threat Plates, Plate Buffs |
| `Class/` | PallyPower, Shaggy_GroupBuffs |
| `Raid/` | Details! + Tiny Threat, Decursive, GTFO, GearScoreLite; the loaders for AtlasLoot (`!Shaggy_AtlasLoot`) and DBM |
| `Gold/` | TradeSkillMaster, Altoholic + DataStore |
| `Heal/` | HealBot Continued |
| `Quests/` | MobInfo2, Cromulent, _NPCScan (Questie and TomTom are in `!Shaggy_Quests`) |
| `Collect/` | MogIt, transmogTip, CollectMe, Attune, Factionizer, Overachiever |

**DiabolicUI** (`UI/DiabolicUI/`) — version 1.0 by **Lars Norberg** (Goldpaw), MIT License (`UI/DiabolicUI/LICENSE.txt`).
A complete Diablo-style interface, included as a module that is off by default. Changes: its media paths point to
`!Shaggy_Core\UI\DiabolicUI\`, it uses its own private table. Its artwork is also used by the Diablo Art Bar,
Diablo Orbs and Diablo NPC Bar (new Bartender4 modules by Shaggy; the orb drawing follows DiabolicUI's orb handler).

Titan Panel, SexyMap and PortalBox were removed in v3.0 (kept in `_cut`).
Questie is its own addon again, `!Shaggy_Quests`, so it can be switched off in the addon list (it is by far the biggest part of the pack).

## Addon folders that ship with the pack

Every folder below carries the pack version (`## Version`, shown in green in the AddOns list). The addons' own
versions are kept in `X-...-Version` lines, which their code reads.

| Folder | What it is |
|---|---|
| `!Shaggy_Core`, `!Shaggy_Core_Settings` | The pack and its on/off settings |
| `!Shaggy_Quests`, `!Shaggy_Quests_DB`, `!Shaggy_Quests_Locales` | Questie + TomTom; its database and translations load on demand (see its `CREDITS.md`) |
| `!Shaggy_AtlasLoot` | AtlasLoot and its loot tables, load on demand (see `Raid/CREDITS.md`) |
| `WeakAuras`, `WeakAurasOptions`, `WeakAurasArchive`, `WeakAurasModelPaths` | WeakAuras by the WeakAuras Team, GPL v2 - shown as "Shaggy_WA"; changes in `WeakAuras/SHAGGY-NOTES.md` |
| `DBM-*` (34 folders) | Deadly Boss Mods (WotLK backport) - shown as "Shaggy_DBM"; credits, license and changes in `DBM-Core/SHAGGY-NOTES.md` |

WeakAuras and DBM keep their real folder names: their code, sound/texture paths and saved settings depend on them.
Only the names shown in the AddOns list were changed.

Pack changes (all parts): file paths point inside `!Shaggy_Core\<folder>\`, name checks use `!Shaggy_Core`, each
addon gets its own private table (`Shaggy_NS.lua`) instead of sharing the pack's, the key bindings are combined in
the top `Bindings.xml`, and stored file paths in your saved settings were updated. Each module's Lua files are
wrapped in `Shaggy_Module("<module>", function(...) ... end, ...)` (`Shaggy_Modules.lua`) so a module that is
switched off doesn't run. The on/off lists live in the small `!Shaggy_Core_Settings` addon.

Loaded later instead of during the loading screen: TradeSkillMaster (`Gold/Shaggy_TSMLoad.lua`), AtlasLoot
(`Raid/Shaggy_AtlasLootLoad.lua`, from `!Shaggy_AtlasLoot`) and DBM (`Raid/Shaggy_DBMLoad.lua`). MogIt's item lists
are part of `!Shaggy_Core` (`Collect/MogItData/`).

The former load-on-demand parts (`Bags/Config/`, `Bags/GuildBank/`, `UI/OmniCCConfig/`, `Loot/ScrapMerchant/`,
`Loot/ScrapOptions/`, `Collect/OverachieverTabs/`, `Collect/OverachieverTrade/`) still only run when first opened
(`Shaggy_Parts.lua`).
