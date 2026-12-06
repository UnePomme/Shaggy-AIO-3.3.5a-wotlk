# Shaggy_Craft — Credits

Shaggy_Craft collects ChromieCraft-specific tweaks for the ChromieAIO pack.

## Modules
### AH Deposit Fix (`AHDepositFix/`)
- Based on **AH Deposit Fixer** from the original ChromieRepo pack. The original addon lists no author or license.
- Changes by Shaggy: loads with Shaggy_Craft and waits for the Auction House UI; deposits under 1 copper now
  display correctly; the tab hook no longer re-runs Blizzard's tab code.

### Recipe Radar (`RecipeRadar/`)
- Version 1.32 by **Jay Miller**. Finds vendors that sell recipes, by zone or profession. Uses Astrolabe (LGPL, by Esamynn and team).
- Changes: image paths point to `!Shaggy_Core\Craft\RecipeRadar\Images\`; its load check waits for `!Shaggy_Core`; key binding moved to the shared `Bindings.xml`.

### Profession Capper (`Profession_Capper/`)
- Version v1.0.0-beta16 by **SamuelLira99** (github.com/SamuelLira99/Profession-Capper). Tells you which recipe to craft next.
- Changes: none.

## License
- Recipe Radar: no license in its files; its author keeps all rights by default. Included for personal use, with credit.
- Profession Capper: see `Profession_Capper/LICENSE` (kept with it).

The original AH Deposit Fixer has no license, so its author keeps all rights by default.
Shaggy_Craft is maintained for personal use with credit to the original author.
