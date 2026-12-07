# ShaggyAIO
 An all-in-one addon pack for World of Warcraft 3.3.5a/30300 (WotLK) private servers

Current version: **3.0.57**

ShaggyAIO puts more than 50 popular 3.3.5a addons into one pack, built to load fast on any 3.3.5a client.
It started on ChromieCraft, so a few modules are made for it (marked below); switch them off on other servers.
Every addon inside `!Shaggy_Core` is a **module** you can switch on or off in game, and the Hub shows how much
each one adds, so it also works on slower PCs. Each module is credited to its original authors below.


## Install

1. Close World of Warcraft.
2. Download the latest release and unzip it.
3. Copy every folder from the zip into `World of Warcraft\Interface\AddOns\`.
4. Start the game. On the first login a popup offers the Shaggy AIO profile (the pack's default layout).

If you used WeakAuras before, your auras carry over: the WeakAuras folders keep their normal names.


## Folders in the pack

```Folders
!Shaggy_Core
Description: The pack itself. Every addon below is a module inside it that can be switched on or off.
---------------------------
!Shaggy_Core_Settings
Description: Remembers which modules are switched on.
---------------------------
!Shaggy_Quests
Description: Questie (quest helper on the map) and TomTom (waypoint arrow).
---------------------------
!Shaggy_Quests_DB / !Shaggy_Quests_Locales
Description: Questie's database and translations. Load on demand.
---------------------------
!Shaggy_AtlasLoot
Description: AtlasLoot and its loot tables, with the instance maps on the world map. Load on demand.
---------------------------
!Swatter
Description: Lua error tracker.
---------------------------
WeakAuras, WeakAurasOptions, WeakAurasArchive, WeakAurasModelPaths
Description: WeakAuras. Shown as "Shaggy_WA" in the AddOns list.
---------------------------
DBM-* (34 folders)
Description: Deadly Boss Mods, Classic/TBC/WotLK bosses only. Shown as "Shaggy_DBM" in the AddOns list. Loads when you
enter an instance or join a group.
---------------------------
```


## Modules (inside !Shaggy_Core)

```Modules
Hub
Description: Shaggy Hub (Esc menu or /shub) to switch modules on and off, plus Addon Control Panel (/acp)
---------------------------
Minimap button bag
Description: All addon minimap buttons in one menu (/smm). /smm perf shows load times
---------------------------
Move
Description: MoveAnything plus window dragging for Blizzard frames
---------------------------
UI
Description: Bartender4 with the Diablo Art Bar, Diablo Orbs and Diablo NPC Bar (DiabolicUI artwork), ButtonFacade,
OmniCC, Quartz cast bars, SimpleUnitFrames
---------------------------
Bags
Description: Bagnon (bags, bank, guild bank) and JPack (sorting)
---------------------------
Loot
Description: XLoot, EasyLoot, Scrap (sell junk), xMerchant
---------------------------
Craft
Description: Recipe Radar, Profession Capper, auction house deposit fix (ChromieCraft only)
---------------------------
QoL
Description: Zoom, AllStats, Outfitter, Postal, Talented, Super Duper Macro (with one-button sequences: /sdm seq)
---------------------------
Chat
Description: Prat-3.0 and WIM (instant-messenger style whispers)
---------------------------
Plates
Description: Tidy Plates, Threat Plates, Plate Buffs
---------------------------
Class
Description: PallyPower and Shaggy_GroupBuffs
---------------------------
Raid
Description: Details! with Tiny Threat, Decursive, GTFO, GearScoreLite
---------------------------
Gold
Description: TradeSkillMaster (Core, AuctionDB, Shopping, Auctioning, Accounting) and Altoholic with DataStore
---------------------------
Heal
Description: HealBot Continued
---------------------------
Quests
Description: MobInfo2, Cromulent, _NPCScan
---------------------------
Collect
Description: MogIt with transmogTip (transmog tracking made for ChromieCraft's transmog system), CollectMe, Attune,
Factionizer, Overachiever
---------------------------
```


## Useful commands

```Commands
/shub          Shaggy Hub: switch modules on and off
/smm           Minimap button menu    /smm perf   load times
/acp           Addon Control Panel
/sdm           Super Duper Macro      /sdm seq    one-button sequence help
/wa            WeakAuras
/dbm           Deadly Boss Mods       /pull, /break
/al            AtlasLoot
/tsm           TradeSkillMaster
/questie       Questie
```


## Credits and licenses

All of the real work belongs to the original authors. Every part of the pack keeps a `CREDITS.md` (or `SHAGGY-NOTES.md`)
naming its authors and listing what was changed. Start with `!Shaggy_Core/CREDITS.md`.

ShaggyAIO's own code is released under GPL v3 (`LICENSE`). Every bundled addon keeps its own license;
see `LICENSE-NOTICE.md`. If you are an addon author and want your addon removed from the pack, open an issue and it will be.


## Issues

Found a bug? Report it at https://github.com/UnePomme (the link is also in game, on the first-login popup and
in the Shaggy AIO About window).


## Contributing

### Pull requests are welcome. For major changes, please open an issue first to discuss what you would like to change.

Please make sure to update tests as appropriate.
