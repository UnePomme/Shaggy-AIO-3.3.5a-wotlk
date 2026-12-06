# !Shaggy_Core — Credits

!Shaggy_Core bundles Altoholic and the DataStore modules it reads from, so they switch on and off together.
All of the real work belongs to **Thaoky** (EU-Marécages de Zangar). Each part keeps its own folder and files.

## DataStore (`DataStore/`) and its 15 modules (`DataStore_*/`)
- DataStore 3.3.001 and modules Achievements, Auctions, Characters, Containers, Crafts, Currencies, Inventory,
  Mails, Pets, Quests, Reputations, Skills, Spells, Stats and Talents, by **Thaoky**.
- Changes: the options page uses the name "DataStore" directly; its memory list shows modules that live inside
  `!Shaggy_Core` as "(!Shaggy_Core)" and counts the pack's memory once. The modules themselves are unchanged.

## Altoholic (`Altoholic/`) and its Achievements tab (`!Shaggy_Alts_Achievements`)
- Version 3.3.002b by **Thaoky**.
- Changes: each file uses the name "Altoholic" directly; the Achievements tab is renamed `!Shaggy_Alts_Achievements`
  (still load-on-demand, its in-game files unchanged) and Altoholic loads it by that name; the tooltip's achievement
  check looks for the DataStore_Achievements module instead of a separate addon; key binding moved to the root `Bindings.xml`.

## Libraries
The bundled libraries (Ace3, LibBabble, LibDataBroker, LibPeriodicTable, LibTradeLinks, LibAboutPanel, LibCompress)
keep their own authors and licenses.
