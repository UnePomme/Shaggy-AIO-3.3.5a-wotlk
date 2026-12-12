# !Shaggy_Core — Credits

!Shaggy_Core bundles collection helpers so they can be switched on and off together.
All of the real work belongs to their authors. Each one keeps its own folder and files.

## MogIt (`MogIt/`) and its data (`!Shaggy_Core_MogItData`)
- Version 3.3.2 by **Aelobin** (The Maelstrom EU) and **Lombra** (Defias Brotherhood EU); 3.3.5a/ChromieCraft work by **ZhengPeiru**.
- Changes: uses its own namespace table instead of the shared addon table; image paths point to `!Shaggy_Core\Collect\MogIt\`;
  its load check waits for `!Shaggy_Core`; version written in; the nine load-on-demand data packs are combined into one
  load-on-demand addon, `!Shaggy_Core_MogItData` (one subfolder per pack; the old pack names are kept as category keys),
  and MogIt loads it when any category is opened; key bindings moved into the shared `Bindings.xml`.

## transmogTip (`transmogTip/`)
- Author not listed in its files. Adds collected-appearance lines to tooltips (ChromieCraft transmog sync).
- Changes: none.

## CollectMe (`CollectMe/`)
- Version 1.1.14 by **Merla**, **Tolerant** and **DesertDwarf**, based on TheCollector by **SkeeveSM**. MIT license with a notification clause (`CollectMe/LICENSE.txt`).
- Changes: its load check waits for `!Shaggy_Core`.

## Attune (`Attune/`)
- Version 255243001 by **CixiDelmont**, 2.4.3 port by **Yvely** (warcraftratings.com).
- Changes: image paths point to `!Shaggy_Core\Collect\Attune\Images\`.

## Factionizer (`Factionizer/`)
- Version 30300.4 by **Urbin** (Dun Morogh-EU).
- Changes: button image paths point to `!Shaggy_Core\Collect\Factionizer\`; its load check waits for `!Shaggy_Core`; version/author text written in; key bindings moved to the shared `Bindings.xml`.

## Overachiever (`Overachiever/`) and its modules (`OverachieverTabs/`, `OverachieverTrade/`)
- Version 0.56 by **Tuhljin**.
- Changes: image paths point to the new folders; version/title written in; the Tabs and Trade modules now live inside this pack and
  still only run once the Achievement or Trade Skill window loads (`Shaggy_Parts.lua`); key bindings moved to the shared `Bindings.xml`.

## Libraries
MogIt's bundled libraries (Ace3, LibBabble, LibDataBroker, LibDBIcon, LibAddonInfo, LibItemInfo, Libra) keep their own authors and licenses.

## ShaggyAIO change (3.0.69)
- CollectMe: Mini Thor (spell 78381) added to the companion list (StarCraft II collector's edition pet), so it no longer warns about it.

## ShaggyAIO change (3.0.70)
- transmogTip: reads the server's "has been added to your appearance collection" messages and adds those items to its list at once.
