# Test report

Version 1.1.1. This report separates what was really checked from what was not.

## What the words mean

| Label | Meaning |
|---|---|
| **Implemented** | The code exists and is connected |
| **Build verified** | The place file builds, and reads back correctly |
| **Logic tested** | The real scripts inside the built place ran in a simulator and passed automatic checks |
| **Studio / Multiplayer / Device tested** | Tried in the real Roblox engine, with real people, on a real device |

**Nothing here is Studio tested, multiplayer tested or device tested.** No Roblox engine was available while building.

## The simulator, and its limits

`tools/engine.luau` and `tools/sim.luau` stand in for Roblox: they load the built `.rbxl` in [Lune](https://lune-org.github.io/docs),
run the real server and client scripts, and imitate remotes, DataStores, time, input and ray casts. They have **no physics, rendering,
sound, streaming, network delay or touch hardware**. Interface pictures were drawn by a browser from the real interface tree, so
spacing was checked but not Roblox's own text rendering. A pass means the rules are right, not that it feels right.

## Status by system

| System | Implemented | Build verified | Logic tested | Studio | Multiplayer | Device |
|---|---|---|---|---|---|---|
| Hunting: 12 capture rules, 15 rifles | yes | yes | yes | no | no | no |
| 88 powers: models, abilities, sockets | yes | yes | yes (every ability used) | no | no | no |
| Sanctuary, equip, sockets, fusion, recycling | yes | yes | yes | no | no | no |
| Resonance Arena: 270 moves, rounds, echo fighters | yes | yes | yes (every move used) | no | no | no |
| Quests, tutorial, atlas, achievements | yes | yes | yes, main paths; not every quest played through | no | no | no |
| 8 areas, 14 secrets, shootable objects | yes | yes | yes, including walking routes | no | no | no |
| 8 world events, 4 great entities | yes | yes | yes, all finished | no | no | no |
| Shops, economy, ascension | yes | yes | yes; ascension rules only refused, not completed | no | no | no |
| Saving, session locks, outages | yes | yes | yes, against a simulated DataStore | no | no | no |
| Cheating resistance | yes | yes | yes | no | no | no |
| Interface, every button | yes | yes | yes, five screen sizes drawn | no | no | no |
| Touch, mouse, gamepad input | yes | yes | tutorial played by simulated touch only | no | no | no |
| Sound and music | yes | yes | triggers only; never heard | no | no | no |
| Frame rate, memory, streaming | tuned by design | yes | no | no | no | no |
| Paid cosmetics | disabled | | | | | |

## Automatic suite

Last full run, on the delivered `SnipeForPowers.rbxl`: **40 of 40 test runs passed**, 2,859 behaviour checks and 133,549 data checks, 0 failed. Run it with `tests/run.sh`.

| Test | What it proves |
|---|---|
| data | Every id, price, reward and remote refers to something real; 88 different silhouettes; no fusion makes a profit |
| loop | A new player finishes the tutorial with the real client, then places, upgrades, fuses, equips and shops |
| exploit | Garbage in every remote, spam, duplicated requests, other people's powers, forged shots: refused |
| save | Rejoining, outages, a failed load (never overwritten), locks, damaged saves, shutdown |
| capture | Every rule with the starter rifle; every rifle against a Rare power |
| arena_moves, arena_match | All 270 moves; whole rounds, quitting, resets, rewards |
| world | All abilities, shootable objects, secrets, events and great entities |
| multi | 12 simulated players doing random things at once; ownership and money rules checked every second |
| economy, odds | Five simulated hours per run; real spawn odds |
| walk | Shops, gates and hidden places can be reached by walking and jumping |
| buttons | Every kind of button on every screen does something and raises no error |

Random spawns differ from run to run, so economy and multi runs are samples, not proofs.

## Not yet verified: please check these first

1. The file opens and starts in real Roblox, with no red errors in the console (F9 or `/console`).
2. Camera, aiming and buttons on an iPad; two thumbs at once; the home bar and notch.
3. Frame rate on an older phone. The world has about 24,700 parts, streamed.
4. Jumping between platforms with real physics, especially in low gravity.
5. Sounds: that they exist, and that the music is pleasant.
6. Leaving and rejoining keeps everything (real DataStore).
7. Two real people: shared captures, visits, arena fairness and delay.
8. Balance and fun. Only people can judge those.
