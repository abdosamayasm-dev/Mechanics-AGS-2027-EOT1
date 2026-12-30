# SNIPE FOR POWERS

A Roblox game about hunting living powers. An ancient Origin Engine cracked and let its powers go; you are a Power Hunter.
Find a power, scope in, read how it behaves, capture it, and give it a home. Then decide what it is for: income on your island,
an ability, a rifle socket, or an ingredient in a fusion. Powers that have lived on your island can also fight at your side in the
opt-in Resonance Arena.

**Status:** complete and playable by design, tested in a simulator, **not yet run in the real Roblox engine**. See
[TEST_REPORT.md](TEST_REPORT.md) for exactly what that means.

| | |
|---|---|
| Places | 8 areas (Nexus, Whispering Meadows, Upside Forest, Mirror Coast, Clockwork Canyon, Sleeping Ocean, Fracture City, Origin Vault) + the Resonance Arena + personal islands |
| Powers | 88, each with its own model, movement, capture rule, ability, socket effect and 3 arena moves |
| Rifles / fusions | 15 / 27 |
| Quests | 57 authored + 9 daily and 6 weekly templates |
| Events / great entities / secrets | 8 / 4 / 14 |
| Players per server | up to 12 |
| Devices | touch, mouse + keyboard, gamepad |

## Files

- `dist/SnipeForPowers.rbxl`: the finished place. Upload this one. (`.rbxlx` is the same place as text.)
- `src/`: all game code. `shared` = data and rules, `server` = 20 services that own every decision, `client` = display and input.
- `build/`: scripts that model the world. `tools/`: the build, the simulator and the doc generator. `tests/`: the test suite.

| Guide | For |
|---|---|
| [IPAD_GUIDE.md](IPAD_GUIDE.md) | Getting the game into Roblox from an iPad (Arabic) |
| [PUBLISHING_GUIDE.md](PUBLISHING_GUIDE.md) | Settings, checklist, going public |
| [GAME_DESIGN.md](GAME_DESIGN.md) | How the game works |
| [ECONOMY.md](ECONOMY.md), [docs/ECONOMY_TABLES.md](docs/ECONOMY_TABLES.md) | Prices, income, pacing |
| [POWER_DATABASE.md](POWER_DATABASE.md) | Every power and recipe |
| [ASSET_MANIFEST.md](ASSET_MANIFEST.md) | Every picture, model, font and sound |
| [TEST_REPORT.md](TEST_REPORT.md), [DEVELOPMENT_PROGRESS.md](DEVELOPMENT_PROGRESS.md), [CHANGELOG.md](CHANGELOG.md) | State of the project |

## Building it yourself

Needs [Rojo 7](https://rojo.space) and [Lune](https://lune-org.github.io/docs) on the PATH.

```
tools/package.sh                              # writes dist/
tests/run.sh dist/SnipeForPowers.rbxl logs    # about three minutes
lune run tools/docs dist/SnipeForPowers.rbxl  # refreshes the generated tables
```

`rojo serve` syncs scripts into Studio, but the world is baked by `build/build.luau`, so open the built place first and sync onto it.

## Changing things

| To change | Edit |
|---|---|
| Prices, stats, powers, quests, items | `src/shared/Data/*` |
| Drop odds, sizes, income per rarity | `src/shared/Config/Rarity.luau` |
| Timers, limits, feature switches | `src/shared/Config/GameConfig.luau` |
| Arena damage and statuses | `src/shared/Util/CombatRules.luau` |
| Text for another language | `src/shared/Util/Locale.luau` |
| Sounds | `src/client/Controllers/Audio.luau` |
