--!strict
--[[ Every remote in the game. The server creates exactly these; ValidationService enforces argument types and rates.
	Types: s string, n finite number, b boolean, v Vector3 (finite), a array of strings; a trailing ? makes it optional.
	Request = client asks, server answers { ok, err?, ... }.  Push = server tells client.  Send = client fires, no answer. ]]
local function r(rate: number, ...: string) return { rate = rate, args = { ... } } end
return {
	Request = {
		Ready = r(1), GetProfile = r(1, "n"), GetLeaderboards = r(1),
		BuyWeapon = r(4, "s"), TryWeapon = r(1, "s"), EquipWeapon = r(4, "s"), UpgradeWeapon = r(8, "s", "s"), SetPath = r(4, "s", "s"), SocketPower = r(6, "s", "n", "s?"),
		PlacePower = r(8, "s", "n?"), StorePower = r(8, "s"), EquipAbility = r(8, "s", "n?"), SetFlag = r(8, "s", "s", "b"),
		FusePreview = r(8, "s", "s"), Fuse = r(3, "s", "s", "b?"), Recycle = r(3, "a"),
		Purchase = r(6, "s", "s"), EquipItem = r(6, "s"), UseConsumable = r(2, "s"), PlaceDecor = r(8, "s?", "n"),
		ExpandSanctuary = r(3), BuyAuto = r(3), Collect = r(3), Visit = r(1, "n"), SetVisitPolicy = r(2, "s"),
		Travel = r(1.5, "s"), UnlockDimension = r(2, "s"), Home = r(1.5),
		ClaimQuest = r(6, "s"), ClaimAchievement = r(6, "s"), ClaimMilestone = r(6, "n"), TrackQuest = r(6, "s"), Talk = r(4, "s"),
		Ascend = r(1), BuyPerk = r(3, "s"), SetSetting = r(20, "s", "s"), SkipTutorial = r(2), Emote = r(1.5, "s"),
		UseAbility = r(4, "n", "v", "v"), SetFrequency = r(8, "n"), ArenaJoin = r(1), ArenaLeave = r(1), StartEncounter = r(1, "s"),
	},
	Send = {
		Fire = r(9, "v", "v", "n", "n", "n"), -- origin, direction, server time, charge 0..1, steady seconds
		SetScope = r(8, "b", "n"), ArenaMove = r(9, "n", "n", "v", "v"),
	},
	Push = { "State", "PowerDelta", "EntitySpawn", "EntityMod", "EntityRemove", "EntityHit", "ShotFx", "ShotResult", "Captured", "Notify", "Celebrate",
		"EventState", "Encounter", "AbilityFx", "ArenaState", "ArenaFx", "Impulse", "Teleported", "NodeFx", "Emoted" },
}
