# Asset manifest

The game uses **no uploaded assets, no Toolbox models, no purchased assets and no third-party scripts**. Nothing has to be approved,
licensed or shared for it to load.

| What | Made how |
|---|---|
| World (9 areas, about 24,700 parts), islands, decorations | Built from basic parts by `build/world/*` and `src/shared/Assets/*` |
| 88 power models, 10 variations | `PowerModels.luau`, `PowerShapes.luau`, `PowerMarks.luau` |
| 15 rifles and their skins | `WeaponModels.luau` |
| Townspeople and echo fighters | `CharacterModels.luau` |
| Interface icons | Drawn from rounded frames in `Icons.luau` |
| Effects | Particle, trail and beam instances with Roblox's default textures |
| Skies | Roblox atmosphere and lighting settings plus parts |
| Music | Generated live from short tones, one mood per place (`Audio.luau`) |
| Fonts | Nunito and Fredoka One, shipped with Roblox |

## Sounds

Every effect re-pitches a file that ships inside the Roblox client under `rbxasset://sounds/`:
`electronicpingshort.wav`, `clickfast.wav`, `snap.mp3`, `switch.wav`, `bass.wav`, `swoosh.wav`, `impact_water.mp3`, `victory.wav`.

**Not verified:** that all eight still exist in today's client, and how they sound together. A missing file is silent and harms nothing
else. To use your own recordings, upload them and change the names at the top of `Audio.luau`.

## Not included

Game icon, thumbnails, trailer, badges.
