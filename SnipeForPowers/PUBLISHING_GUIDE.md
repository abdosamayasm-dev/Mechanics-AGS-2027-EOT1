# Publishing guide

Publishing is your decision and your account. Nothing in this project publishes, buys or enables anything by itself.

## Upload

- **iPad:** follow [IPAD_GUIDE.md](IPAD_GUIDE.md).
- **Computer:** open `SnipeForPowers.rbxl` in Roblox Studio, then File > Publish to Roblox As.
- **Command line:**

```
curl -X PATCH "https://apis.roblox.com/assets/v1/assets/$PLACE_ID" -H "x-api-key: $KEY" \
  --form 'request={"assetType":"Place","published":true}' \
  --form 'fileContent=@"SnipeForPowers.rbxl";type=application/octet-stream'
```

The key needs the `universe:publish` permission and must belong to a user, not a group. Written from descriptions of the official
guide; it has not been run against a real account.

Uploading replaces the target place. Official reference: [usage guide for place publishing](https://create.roblox.com/docs/cloud/guides/usage-place-publishing).

## Settings

| Setting | Value | Why |
|---|---|---|
| Max players | 12 | There are 12 personal islands |
| Avatar type | R15 | Emotes move R15 joints |
| Devices | Phone, tablet, computer, console | All have controls |
| Third-party teleports, HTTP requests | Off | Not used |
| Private servers | Your choice | Nothing depends on them |

Saving works in live servers without any switch. In Studio, turn on **Enable Studio Access to API Services** to test saving; Studio
automatically uses a separate store (`SFP_DEV_Player_v1`), so tests never touch real players.

## Before making it public

1. Play it privately on a real iPad, a phone and, if possible, with a second person. Work through "Not yet verified" in
   [TEST_REPORT.md](TEST_REPORT.md); real-engine physics, sound and frame rate have never been checked.
2. Fill in the content maturity questionnaire in Creator Hub. Relevant facts: cartoon energy rifles that capture creatures; no blood,
   death or real weapons; an optional arena where players' "resolve" runs out and they reappear; random spawns are never sold; no
   chat system beyond Roblox's own; no purchases with Robux.
3. Roblox asks creators to meet eligibility criteria (ID verification is one route) before publishing publicly, and has changed these
   rules several times. Check the current ones: [announcement](https://devforum.roblox.com/t/new-requirements-to-publish-and-update-public-experiences/4143953),
   [publishing docs](https://create.roblox.com/docs/production/publishing/publish-games-and-places).
4. Add your own icon and thumbnails. None are included.

## Paid cosmetics

Off, invisible and without a purchase path. `Config/Monetization.luau` lists at most three cosmetic categories with product id `0`.
Turning them on needs real products made by you **and** the purchase code (receipt handling), which was deliberately not written.
Flipping the flag alone sells nothing.

## Updating later

Upload the new file the same way, then restart servers from Creator Hub. If you change how saves are shaped, raise
`SchemaVersion` in `GameConfig.luau` and add a step to `Data.migrate` in `PlayerDataService.luau`; never rename the store.
