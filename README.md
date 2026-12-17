# Waylaid Crate Prices

WoW Forever addon. A Waylaid Crate is filled with **one** of the lots it lists. This addon
adds to each crate's tooltip what every lot costs at Auctionator's price, cheapest first:

```
Lots (Auctionator)              30 Favor  7s 79c per Favor
> 20 × Mithril Bar                      2g 33s 80c  4 d ago
   15 × Steel Bar  (have 5/15)                9g 46s
   10 × Gold Bar                              14g 15s
```

- What you already hold (bags and bank) is taken off the lot's cost. A lot you hold in full
  comes first, in blue with a check mark and "in stock", and shows what the whole lot is worth.
- The price is Auctionator's (`Auctionator.API.v1`): run a scan at the auction house to
  refresh it. Its age shows when it is two days old or more.
- `/crates` (or `/caisses`) lists the crates in your bags with their cheapest lot.
- `~` before the Favor: an estimated amount.

Languages: English, French, German, Spanish (Spain and Mexico), Italian, Portuguese, Russian,
Korean, Simplified and Traditional Chinese. Item names come from the game.

The crate data (30 crates, 248682-248713) comes from the Forever client's item data.

Tests: `sh tests/run.sh` (Lua 5.1).

License: GPL-2.0 (see LICENSE).
