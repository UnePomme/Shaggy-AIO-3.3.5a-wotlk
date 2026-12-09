# !Shaggy_Core — Credits

Nameplate addon for ChromieAIO. All credit for the code goes to the original authors.

## Tidy Plates (`TidyPlates/`)
- Version 6.5.0 by **Binbwen and Friends**; WotLK backport by **Kader**.

## Threat Plates (`ThreatPlates/`)
- Version 5.7 by **Suicidal Katt**; WotLK backport by **Kader**. Translations: Samonyoge@狂熱之刃 (zhTW), 我的航海日志@耐奥祖 (zhCN).

## Plate Buffs (`PlateBuffs/`)
- Version 1.18.2 (r231) by **Cyprias**; WotLK backport by **Kader** (https://github.com/bkader/PlateBuffs_WoTLK).

Embedded libraries (Ace3, LibSharedMedia-3.0, LibDualSpec-1.0, LibNameplates-1.0, LibAuraInfo-1.0, …) keep their own licenses.

## Changes made for the merge (Shaggy)
- Each addon in its own subfolder, one `.toc`.
- All art, font and sound paths changed to `!Shaggy_Core\Plates\<subfolder>\` (33 files).
- Threat Plates' load checks now wait for `!Shaggy_Core`; title/version text that was read from the old `.toc` files is now written in.
- Fix: Tidy Plates' aura widget pointed at a `TidyPlatesWidgets` folder that doesn't exist; it now uses its own `widgets\Aura` art.
- Saved settings (TidyPlates*, ThreatPlatesDB, PB_DB) carried over.

## ShaggyAIO change (3.0.60)
- Threat Plates, tank colours: a mob you're not on the threat list of at all (someone else pulled it) shows the
  DPS "low threat" colour (green) instead of the tank "low threat" red. Known for mobs that you, your focus,
  your mouseover or a party/raid member has targeted. New file `ThreatPlates/Shaggy_NoThreatColor.lua` (new code
  by Shaggy) plus a small check in `ThreatPlates/Functions.lua`.
