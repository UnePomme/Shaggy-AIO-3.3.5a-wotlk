# !Shaggy_Core — Credits

Gold-making addon for ChromieAIO. All credit for the code goes to the original authors.

## TradeSkillMaster (`TradeSkillMaster/`)
- Version v2.8.3 by **Sapu94** and **Bart39** (tradeskillmaster.com). WotLK backport.

## Modules
- **TradeSkillMaster_Accounting** v2.3 (`Accounting/`): Sapu94, Bart39
- **TradeSkillMaster_AuctionDB** v2.3.10 (`AuctionDB/`): Sapu94, Bart39
- **TradeSkillMaster_Auctioning** v2.3.3 (`Auctioning/`): Sapu94, Bart39
- **TradeSkillMaster_Shopping** v2.3.6 (`Shopping/`): Sapu94, Bart39

Embedded libraries (Ace3, LibDataBroker, LibDBIcon, LibExtraTip, LibParse, LibCompress, LibGraph-2.0, AccurateTime, lib-st, …) keep their own licenses.

## Changes made for the merge (Shaggy)
- Core and modules in subfolders with one `.toc`.
- Art/font paths changed to `!Shaggy_Core\Gold\TradeSkillMaster\` (TradeSkillMaster.lua, AuctionFrame, BankUI, TSMMainFrame, LibGraph).
- Version numbers written in where they were read from the old `.toc` files (`TradeSkillMaster.lua`, `Core/Modules.lua`) — otherwise module registration would error.
- Removed two Shopping files the original `.toc` listed but that don't exist (`sidebar\Sniper.lua`, `sidebar\Crafting.lua`).
- Saved settings for core and all 4 modules carried over.
- Loads after login instead of during the loading screen (3.0.3x): its code is stored and run by `Gold/Shaggy_TSMLoad.lua`
  (new code by Shaggy) a couple of seconds after login, or when you open the auction house, mail, bank, a merchant,
  a trade skill, or type `/tsm`.
