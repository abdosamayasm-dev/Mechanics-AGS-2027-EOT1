-- Test data: a hunter who has played for a while.
local F = {}
function F.rich(S: any, h: any)
	local E = S.E
	E.run(E.server, function()
		local Data, Power = S.service("PlayerDataService"), S.service("PowerService")
		local Powers = S.shared("Data/Powers")
		local Items = S.shared("Data/ShopDatabase")
		local p = h.player
		local d = Data.get(p)
		d.tutorial = 3
		d.credits, d.shards, d.tokens, d.eventTokens = 48250, 212, 14, 46
		local variants = { [3] = "Golden", [8] = "Inverted", [15] = "Astral", [21] = "Glitched" }
		for i, x in Powers.list do
			if i <= 34 or i % 9 == 0 then Power.give(p, x.id, variants[i], { dist = 90 + i * 3 }) end
		end
		for i = 1, 6 do
			Power.give(p, Powers.list[i].id)
		end
		for _, id in { "Forest", "Coast", "Canyon" } do
			d.dims[id] = true
		end
		for _, id in
			{
				"SkinCoral",
				"SkinMidnight",
				"TrailEmber",
				"RelicFeather",
				"RelicCoil",
				"LanternTree",
				"StarPond",
				"GearClock",
				"LureMoon",
				"FusionInsight",
				"ThemeTwilight",
			}
		do
			assert(Items.byId[id], id)
			d.owned[id] = 2
		end
		for _, id in { "SkinCoral", "SkinMidnight", "TrailEmber", "RelicFeather", "RelicCoil", "ThemeTwilight" } do
			d.owned[id] = 1
		end
		d.owned.ResYield = 3
		d.sanctuary.level = 3
		d.stats.captures, d.stats.crits, d.stats.longest, d.stats.arenaKOs = 143, 78, 214, 12
		for i, x in Powers.list do
			if i <= 12 then d.mastery[x.id] = i * 130 end
		end
		d.recipes[S.shared("Data/FusionDatabase").list[1].id] = 1
		for _, q in { "B1", "B2", "B3" } do
			d.quests.done[q] = true
		end
		d.quests.p.B4 = { ["1"] = 4 }
		d.quests.track = "B6"
		Data.dirty(
			p,
			"credits",
			"shards",
			"tokens",
			"eventTokens",
			"dims",
			"owned",
			"sanctuary",
			"stats",
			"mastery",
			"recipes",
			"quests",
			"tutorial",
			"atlas"
		)
		return true
	end)
	E.step(0.5)
	local uids, first = {}, {}
	for uid, i in h.C.State.data.powers do
		table.insert(uids, { uid = uid, i = i })
	end
	table.sort(uids, function(a, b) return a.i.id < b.i.id end)
	for n = 1, 8 do
		local r = h.call("PlacePower", uids[n].uid)
		assert(r.ok, r.err)
		E.step(0.3)
	end
	for n = 1, 3 do
		local r = h.call("EquipAbility", uids[n].uid, n)
		assert(r.ok, r.err)
		E.step(0.3)
	end
	for _, id in { "RelicFeather", "SkinMidnight", "TrailEmber" } do
		h.call("EquipItem", id)
		E.step(0.3)
	end
	first.uids = uids
	return first
end
function F.shots(S: any, h: any, shot: any, page: any, run: any)
	local C, E = h.C, S.E
	shot("hud_nexus")
	h.call("Travel", "Meadows")
	E.step(3)
	shot("hud_hunt")
	run(C.Hunt.scope)
	E.step(1)
	shot("hud_scope")
	run(C.Hunt.unscope)
	page("menu", "Menu")
	page("powers", "Powers")
	page("equip", "Equip", next(C.State.data.powers))
	page("sanctuary", "Sanctuary")
	page("sanctuary_place", "Sanctuary", nil, { "Place powers" })
	page("sanctuary_decor", "Sanctuary", nil, { "Decorate" })
	page("sanctuary_guests", "Sanctuary", nil, { "Visitors" })
	page("atlas", "Atlas")
	page("gunshop", "GunShop")
	page("workshop", "Workshop")
	page("workshop_path", "Workshop", nil, { "Path" })
	page("workshop_sockets", "Workshop", nil, { "Sockets" })
	page("fusion", "Fusion")
	page("fusion_book", "Fusion", nil, { `Recipes 1/28` })
	page("recycling", "Recycling", nil, { "Pick duplicates" })
	page("quests", "Quests")
	page("quests_daily", "Quests", "daily")
	page("quests_ach", "Quests", "achievements")
	page("settings", "Settings")
	page("travel", "Travel")
	page("travel_locked", "Travel", "Ocean")
	page("mastery", "Mastery")
	page("ascension", "Mastery", nil, { "Ascension" })
	page("events", "Events")
	for _, k in { "Decorator", "Boutique", "Artifacts", "Market", "Research", "EventMerchant" } do
		page("shop_" .. k, "Shop", k)
	end
	page("profile", "Profile")
	page("profile_other", "Profile", S.E.players[2].UserId)
	page("players", "Players")
	page("leaderboards", "Leaderboards")
	page("emotes", "Emotes")
	page("arena_lobby", "Arena")
	run(function()
		C.App.confirm({
			title = "Ascend now?",
			text = "You will have 0 Credits and base rifle upgrades. You gain 2 Ascension points for permanent perks.",
			yes = "Ascend",
			danger = true,
			cost = { credits = 12000, shards = 30 },
			onYes = function() end,
		})
	end)
	shot("confirm")
	run(function()
		S.find(h.gui, "Shade"):Destroy()
		C.Dialogue.talk("Bolt")
	end)
	shot("dialogue")
	run(C.Dialogue.close)
	h.call("Home")
	E.step(1.5)
	local r = h.call("ArenaJoin")
	if not r.ok then print("arena:", r.err) end
	E.step(6)
	shot("hud_arena")
end
return F
