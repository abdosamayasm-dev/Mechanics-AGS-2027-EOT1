# Changelog

## 1.0.0

First complete version.

- Eight areas, personal islands and the Resonance Arena.
- 90 powers, 15 rifles, 28 fusions, 57 quests plus daily and weekly ones, 8 events, 4 great entities, 14 secrets, 24 achievements.
- Touch, mouse + keyboard and gamepad controls; full interface with accessibility settings.
- Session-locked, versioned saves that never overwrite after a failed load.

Found and fixed while testing:

- The server refused every shot, because the time stamp in it was larger than the allowed number.
- Quests could lock for ever when a one-time goal was met before the quest opened.
- Removing a strong power from its pad threw away Credits already earned.
- Seals, windows, prisms and bells were hidden behind their own scenery and could not be shot.
- The Vault broke the economy; late rifles needed far too many Shards.
- Jump height ignored thin gravity.
- The hidden ledge under the Nexus could not be reached.
- Long power names were cut off on small phones, and arena bars overlapped the jump button.
