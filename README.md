# 12A2 Mechanics – End-of-Term-One revision (AGS, 2026–27)

**Advanced Generations International Schools · AGS High School Math Dept. · Cambridge AS Mathematics 9709, Mechanics**

Seven animated, narrated lessons that follow the EOT1 revision pack, each with quick checks, chapter practice and a
step-by-step **worked solution** (with the reason for every step) after every question. g = 10 m s⁻², answers to 3 s.f.

| # | Section | Minutes |
|---|---|---|
| 1 | 4.3 Forces in equilibrium | 7 |
| 2 | 5.1 Newton's laws | 6 |
| 3 | 5.2 Weight on a slope | 7 |
| 4 | 5.3 Multiple forces | 6 |
| 5 | 5.4 Connected particles | 7 |
| 6 | 6.1 Rough horizontal surfaces | 7 |
| 7 | 6.2 Rough inclined plane | 10 |

## Also in this repository: 11AS Statistics – The Geometric Distribution
Two introduction lessons (meaning, conditions, real-life examples, geometric vs binomial; the rules for >, ≥, ≤, <,
ranges, conditional probability, mean and mode, and a five-step method), then every worksheet question 30–39 with
the main idea, a "try it" card and a narrated step-by-step solution.

- **Online:** https://abdosamayasm-dev.github.io/Mechanics-AGS-2027-EOT1/geometric/
- Website `docs/geometric/`, offline files `offline-geometric/`, narration `content/geometric/`.

## For students
- **Online:** https://abdosamayasm-dev.github.io/Mechanics-AGS-2027-EOT1/  (served by GitHub Pages from the `gh-pages` branch)
- **Offline:** download `docs/12A2-Mechanics-offline.zip` (or the link on the cover), unzip it, double-click `index.html`. No internet needed.

## For the teacher
| Folder | What it is |
|---|---|
| `docs/` | the book as a website (GitHub Pages serves this folder). `docs/lib/mech.js` holds the shared drawings, colours and worked solutions |
| `offline/` | the same book as self-contained files (one per chapter), as in the zip |
| `content/chNN/narration.en.json` | the narration scripts: edit the words here |
| `book/` | `style.json` (agreed look and decisions) and `chapters.md` |
| `tools/` | placeholder voice, offline bundler, browser test |
| `.claude/skills/papermorph/` | the Papermorph skill used to build it (MIT, see `LICENSE-papermorph`) |

### Voice
Narrated by Edge TTS `en-GB-RyanNeural` (British male, rate −4 %). To change any words, edit `content/chNN/narration.en.json`, then:

    uv run --with edge-tts python3 .claude/skills/papermorph/scripts/tts.py content/ch01/narration.en.json docs/ch01/audio/en
    python3 .claude/skills/papermorph/scripts/lint.py docs --content content
    python3 tools/bundle_offline.py docs offline && (cd offline && rm -f ../docs/12A2-Mechanics-offline.zip && zip -qr ../docs/12A2-Mechanics-offline.zip .)

### Publish an update
After changing anything in `docs/` and committing on `main`, put it online at the same link:

    bash tools/publish.sh

### Preview locally
    python3 .claude/skills/papermorph/scripts/serve.py 8765 .     # then open http://localhost:8765/docs/

Built with [Papermorph](https://github.com/DozenTwelve/Papermorph) (MIT). Logos belong to their owners and are used for AGS school materials.
