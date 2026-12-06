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
| `Loot/` | xMerchant, Scrap, XLoot, EasyLoot, LootHog |
| `Craft/` | Recipe Radar, Profession Capper, AH deposit fix |
| `QoL/` | Zoom, AllStats, Outfitter, Postal, Super Duper Macro, Talented |
| `Chat/` | Prat, WIM |
| `Plates/` | Tidy Plates, Threat Plates, Plate Buffs |
| `Class/` | PallyPower, Shaggy_GroupBuffs |
| `Raid/` | Details! + Tiny Threat, Decursive, GTFO, GearScoreLite, AtlasLoot |
| `Gold/` | TradeSkillMaster, Altoholic + DataStore |
| `Heal/` | HealBot Continued |
| `Quests/` | MobInfo2, Cromulent, TomTom, _NPCScan |
| `Collect/` | MogIt, transmogTip, CollectMe, Attune, Factionizer, Overachiever |

**DiabolicUI** (`UI/DiabolicUI/`) — version 1.0 by **Lars Norberg** (Goldpaw), MIT License (`UI/DiabolicUI/LICENSE.txt`).
A complete Diablo-style interface, included as a module that is off by default. Changes: its media paths point to
`!Shaggy_Core\UI\DiabolicUI\`, it uses its own private table. Its artwork is also used by the Diablo Art Bar,
Diablo Orbs and Diablo NPC Bar (new Bartender4 modules by Shaggy; the orb drawing follows DiabolicUI's orb handler).

Titan Panel, SexyMap, PortalBox and the Deadly Boss Mods core were removed in v3.0 (kept in `_cut`; use the standalone DBM if you want it).
Questie is its own addon again, `!Shaggy_Quests`, so it can be switched off in the addon list (it is by far the biggest part of the pack).

Pack changes (all parts): file paths point inside `!Shaggy_Core\<folder>\`, name checks use `!Shaggy_Core`, each
addon gets its own private table (`Shaggy_NS.lua`) instead of sharing the pack's, the key bindings are combined in
the top `Bindings.xml`, and stored file paths in your saved settings were updated. Each module's Lua files are
wrapped in `Shaggy_Module("<module>", function(...) ... end, ...)` (`Shaggy_Modules.lua`) so a module that is
switched off doesn't run. The on/off lists live in the small `!Shaggy_Core_Settings` addon.

Load-on-demand data, separate so it only loads when opened: `!Shaggy_Core_MogItData` (MogIt's item lists) and
`!Shaggy_Core_LootData` (AtlasLoot's loot tables).

The former load-on-demand parts (`Bags/Config/`, `Bags/GuildBank/`, `UI/OmniCCConfig/`, `Loot/ScrapMerchant/`,
`Loot/ScrapOptions/`, `Collect/OverachieverTabs/`, `Collect/OverachieverTrade/`) still only run when first opened
(`Shaggy_Parts.lua`).
