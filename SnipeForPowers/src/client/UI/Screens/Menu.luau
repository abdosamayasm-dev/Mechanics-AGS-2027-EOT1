--!nonstrict
return function(C: any): any
	local U, T, S = C.U, C.U.T, C.State
	local GROUPS = {
		{
			"Hunt",
			{
				{ "Travel", "travel", "Travel" },
				{ "Quests", "quests", "Quests" },
				{ "Events", "events", "Events" },
				{ "Arena", "arena", "Arena" },
			},
		},
		{
			"Collection",
			{
				{ "Powers", "powers", "Powers" },
				{ "Sanctuary", "sanctuary", "Sanctuary" },
				{ "Power Atlas", "atlas", "Atlas" },
				{ "Fusion Lab", "fusion", "Fusion" },
				{ "Mastery", "mastery", "Mastery" },
				{ "Recycling", "recycle", "Recycling" },
			},
		},
		{
			"Gear and shops",
			{
				{ "Gun Shop", "gun", "GunShop" },
				{ "Workshop", "workshop", "Workshop" },
				{ "Artifacts", "artifact", "Shop", "Artifacts" },
				{ "Research", "research", "Shop", "Research" },
				{ "Market", "market", "Shop", "Market" },
				{ "Decorator", "decor", "Shop", "Decorator" },
				{ "Boutique", "cosmetics", "Shop", "Boutique" },
				{ "Event Merchant", "eventTokens", "Shop", "EventMerchant" },
			},
		},
		{
			"You and others",
			{
				{ "Profile", "profile", "Profile" },
				{ "Achievements", "achievement", "Quests", "achievements" },
				{ "Hunters", "players", "Players" },
				{ "Leaderboards", "board", "Leaderboards" },
				{ "Emotes", "emote", "Emotes" },
				{ "Settings", "settings", "Settings" },
			},
		},
	}
	return {
		title = "Menu",
		icon = "menu",
		watch = {},
		render = function(body: any, ui: any)
			if S.inArena() then
				local f = U.box(body, {})
				U.list(f, "x", 12, "center", "middle")
				U.button(f, {
					label = "Settings",
					icon = "settings",
					size = UDim2.fromOffset(200, 64),
					order = 1,
					onClick = function() C.App.open("Settings") end,
				})
				U.button(f, {
					label = "Scores",
					icon = "board",
					size = UDim2.fromOffset(200, 64),
					order = 2,
					onClick = function() C.App.open("Arena") end,
				})
				U.button(f, {
					label = "Leave ring",
					icon = "leave",
					style = "danger",
					size = UDim2.fromOffset(200, 64),
					order = 3,
					onClick = C.Arena.leave,
				})
				return
			end
			local f = U.scroll(body)
			U.list(f, "y", 8)
			local q, p, a, m = S.waiting()
			local badge = { Quests = q + p, Atlas = m, achievements = a }
			local w = math.floor((ui.w - 16 - 7 * 10) / 8)
			if w < 112 then w = math.floor((ui.w - 16 - 5 * 10) / 6) end
			for g, group in GROUPS do
				U.text(f, group[1], { size = 16, weight = "heavy", color = T.muted, order = g * 2 })
				local row = U.box(f, { size = UDim2.new(1, 0, 0, 0), auto = "Y", order = g * 2 + 1 })
				U.grid(row, w, 86, 10)
				for i, x in group[2] do
					local b = U.button(row, {
						size = UDim2.fromOffset(w, 86),
						order = i,
						color = T.card,
						name = x[1],
						badge = badge[x[4] or x[3]],
						onClick = function() C.App.open(x[3], x[4]) end,
					})
					U.icon(
						b,
						x[2],
						32,
						g == 1 and T.cyan or g == 2 and T.purple or g == 3 and T.gold or T.white,
						{ pos = UDim2.new(0.5, 0, 0, 13), anchor = Vector2.new(0.5, 0) }
					)
					U.text(
						b,
						x[1],
						{ size = 14, weight = "bold", align = "Center", pos = UDim2.new(0, 3, 1, -30), w = UDim2.new(1, -6, 0, 20) }
					)
				end
			end
		end,
	}
end
