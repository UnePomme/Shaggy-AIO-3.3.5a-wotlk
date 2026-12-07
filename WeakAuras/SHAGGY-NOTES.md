# WeakAuras in ShaggyAIO

WeakAuras is by **The WeakAuras Team** (https://www.curseforge.com/wow/addons/weakauras), WotLK 3.3.5a backport,
version 4.0.0. License: GNU GPL v2 (`LICENSE` in this folder). All of the real work belongs to them.

ShaggyAIO ships the four folders `WeakAuras`, `WeakAurasOptions`, `WeakAurasArchive` and `WeakAurasModelPaths`
under their original names (its code, media paths and saved auras depend on them).

## Changes made for ShaggyAIO (by Shaggy)
- `.toc` files: `## Version` is the ShaggyAIO pack version; WeakAuras' own version moved to `X-WeakAuras-Version`.
  Title shown in the AddOns list changed to "Shaggy_WA ..." (translated titles removed).
- `Init.lua`: reads `X-WeakAuras-Version` (falls back to `Version`), so the pack version doesn't trigger
  WeakAuras' "restart your game" warning. Marked with a "ShaggyAIO" comment.
- Non-English locale files: their text is only compiled when the game runs in that language (load speed).
- No other code changes.
