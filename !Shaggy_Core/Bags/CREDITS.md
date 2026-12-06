# !Shaggy_Core — Credits

All-in-one bag addon for ChromieAIO. Made from these addons. All credit for their code goes to the original authors.

## Bagnon (`Bagnon/`)
- Version 2.13.3 by **Tuller**
- Single-window bags, bank and keyring.
- Embeds Ace3, CallbackHandler, LibStub, LibDataBroker-1.1 and LibItemSearch-1.0 (their own licenses apply).

## Bagnon_Forever (`Bagnon_Forever/`)
- Version 1.1.2 by **Tuller**
- Remembers bags/bank for all your characters (view bank anywhere, view alts).

## Bagnon_Tooltips (`Bagnon_Tooltips/`)
- By **Tuller**
- Shows how many of an item your other characters have.

## JPack (`JPack/`)
- Version 0.7.8 (r75) by **Jason Green, yleaf, 阳一 (Yang Yi)**; JPack_Ex/Broker maintenance by yaroot
- Sorts bags, bank and guild bank.

## JPack_Broker (`JPack_Broker/`)
- Data Broker launcher for JPack. Shows as a button in Bagnon's bottom bar.

## Kept as separate addons (load on demand), renamed to `!Shaggy_Bags_Config` and `!Shaggy_Bags_GuildBank`
- **Bagnon_Config** (Tuller): only its dependency changed to `!Shaggy_Core`.
- **Bagnon_GuildBank** (Tuller): dependency changed, plus fixes (version `1.0.0-shaggy1`):
  - Window now opens on the first guild bank visit (it loaded too late and missed the open event).
  - Clicking the money frame to deposit no longer errors (undefined variable).
  - Guild funds shown by default; title shows the guild name instead of your character name.

## Not included
- **JPack_Ex** (a "Pack" button on bag frames): it skips Bagnon and puts buttons on Blizzard's hidden bag frames, and was missing a file. Use the JPack_Broker button instead. Original kept in `_cut`.

## Changes made for the merge (Shaggy)
- Each addon placed in its own subfolder; one `.toc`; Bagnon's `Bindings.xml` moved to the root.
- `Bagnon_Forever/db.lua` and `JPack/JPack.lua`: load event now waits for `!Shaggy_Core`.
- Bagnon `titleFrame.lua`: guild bank title uses the guild name.
- Version numbers hard-coded where the code read them from its own `.toc`, so saved data isn't reset.
