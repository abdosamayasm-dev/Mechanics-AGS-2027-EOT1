# Economy

Exact prices: [docs/ECONOMY_TABLES.md](docs/ECONOMY_TABLES.md).

| Currency | From | For |
|---|---|---|
| Credits | captures, island income, quests | almost everything |
| Shards | Rare or better captures, recycling spare powers, quests, encounters | later rifles, fusions, high upgrades |
| Dimension Tokens | encounters, secrets, milestones | artifacts and rare items |
| Event Tokens | world events | the Event Merchant |

None can be bought with Robux.

## Rules it follows

- **A capture always pays more in a harder place** (x1 in the Meadows to x10 in the Vault).
- **Income rewards playing.** The collector fills for 15 minutes. While away you earn 35% for at most 4 hours.
- **No loops.** No fusion result recycles for more than its ingredients and fee; a test checks all 27.
- **Rifles need discoveries as well as money**, so exploring cannot be skipped.
- **Ascension** (45 discoveries + 400,000 Credits, rising) is the long-term sink. It resets only Credits and rifle upgrades.

## Pacing

From `tests/economy.luau`: a simulated average player uses the real server for five hours, with a fixed pause for searching and aiming.
Captures themselves are granted by odds rather than aimed, so treat these as estimates until real people play.

| Seconds per capture | Forest | Coast | Canyon | Ocean | City | Vault | Longest wait for a new rifle or place |
|---|---|---|---|---|---|---|---|
| 10 | 2 min | 5 min | 12 min | 28 min | 50 min | 97 min | 60 min |
| 16 (two runs) | 3-4 min | 6-9 min | 11-20 min | 29-32 min | 43-54 min | 91-94 min | 61 min |
| 25 (three runs) | 3-5 min | 8-15 min | 19-29 min | 33-49 min | 47-76 min | 81-158 min | 60-95 min |

Runs differ because spawns are random. The long waits come late, after the City. The test allows 90 minutes, or 110 for the slowest hunter.

## What the simulation changed

- The Vault only spawned Legendary and rarer. Income jumped seven times and Shards became meaningless. It now also calls ordinary powers
  from elsewhere, and its seals rest 90 seconds.
- Late rifles needed so many Shards that Credits piled up unused. Their Credit prices went up and Shard prices down, and
  Rare or better captures now drop 1 to 5 Shards depending on the place.
- One recipe returned more Shards than it cost. Fixed.

## Spawn odds

Weights are the same everywhere (see POWER_DATABASE.md); a place without a rarity simply skips it. In the Meadows roughly 59% Common, 28%
Uncommon, 11% Rare, 1.3% Legendary, 0.5% Mythical. Luck research and artifacts raise Rare and above. Random spawns are never sold.
