--!strict
-- Loads every service, then initialises and starts them in a fixed order.
local Services = script.Parent.Services
local ORDER = {
	"ValidationService",
	"PlayerDataService",
	"EconomyService",
	"PowerService",
	"WeaponService",
	"SanctuaryService",
	"DimensionService",
	"SpawnService",
	"CaptureService",
	"AbilityService",
	"FusionService",
	"QuestService",
	"AchievementService",
	"ShopService",
	"EventService",
	"EncounterService",
	"ArenaService",
	"SocialService",
	"LeaderboardService",
	"TutorialService",
}
local ctx: any = { runtime = {} }
for _, name in ORDER do
	ctx[name] = require(Services:FindFirstChild(name) :: any)
end
for _, name in ORDER do
	ctx[name].init(ctx)
end
for _, name in ORDER do
	if ctx[name].start then ctx[name].start() end
end
ctx.PlayerDataService.open()
workspace:SetAttribute("ServerReady", true)
print(`[SnipeForPowers] {#ORDER} services online`)
