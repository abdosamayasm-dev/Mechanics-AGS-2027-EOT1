--!nonstrict
local Shared = game:GetService("ReplicatedStorage").Shared
local Powers = require(Shared.Data.Powers)
local Items = require(Shared.Data.ShopDatabase)
local Rules = require(Shared.Util.SanctuaryRules)
local GameConfig = require(Shared.Config.GameConfig)
return function(C: any): any
	local U, T, S, Net = C.U, C.U.T, C.State, C.Net
	local O = UDim2.fromOffset
	local VISIT = { { "everyone", "Everyone" }, { "friends", "Friends" }, { "closed", "Nobody" } }
	local function overview(body: any, ui: any)
		local d = S.data
		local rate, syn, clash = S.income()
		local lw = math.floor(ui.w * 0.42)
		local left = U.scroll(body, { size = O(lw, ui.h - 58), pos = O(0, 58), name = "Left" })
		U.list(left, "y", 10)
		-- collector
		local c = U.box(left, { size = UDim2.new(1, 0, 0, d.sanctuary.auto and 92 or 156), color = T.card, corner = 16, order = 1 })
		U.text(
			c,
			d.sanctuary.auto and "Automatic collector" or "Collector",
			{ size = 16, weight = "heavy", color = T.soft, pos = O(16, 10), w = O(240, 22) }
		)
		U.cost(c, { credits = math.floor(rate * 100) / 100 }, { pos = O(16, 36), text = 24, icon = 26, size = O(0, 32), plus = true })
		U.text(c, "each second", { size = 15, color = T.muted, pos = O(16, 64), w = O(180, 20) })
		if not d.sanctuary.auto then
			local full = rate * GameConfig.CollectorSeconds
			local _, fill = U.bar(c, 0, T.gold, { size = UDim2.new(1, -32, 0, 10), pos = O(16, 90) })
			local b = U.button(c, {
				label = "Collect",
				style = "gold",
				size = UDim2.new(1, -32, 0, 42),
				pos = O(16, 106),
				name = "Collect",
				onClick = function()
					local res = Net.act("Collect")
					if res.ok then
						C.Audio.play("collect")
						C.Toast.show(`Collected {U.Format.num(res.amount)} Credits`, "good")
					end
				end,
			})
			local label = b:FindFirstChild("Label")
			task.spawn(function()
				while b.Parent do
					local n = S.stored()
					fill.Size = UDim2.fromScale(full > 0 and math.clamp(n / full, 0, 1) or 0, 1)
					label.Text = n >= 1 and `Collect {U.Format.num(math.floor(n))}` or "Filling up"
					task.wait(0.5)
				end
			end)
		end
		-- synergies
		local s = U.box(left, { size = UDim2.new(1, 0, 0, 0), auto = "Y", color = T.card, corner = 16, order = 2 })
		U.pad(s, 16, 12)
		U.list(s, "y", 5)
		U.text(s, "Living together", { size = 16, weight = "heavy", color = T.soft, order = 0 })
		if #syn == 0 then
			U.text(
				s,
				"Place two powers of the same family to start a synergy.",
				{ size = 15, color = T.muted, wrap = true, order = 1, w = UDim2.new(1, 0, 0, 20) }
			)
		end
		for i, x in syn do
			local row = U.box(s, { size = UDim2.new(1, 0, 0, 24), order = i })
			U.family(row, x.family, {})
			U.text(
				row,
				`{x.count} together   +{math.floor(x.add * 100 + 0.5)}%`,
				{ size = 15, weight = "bold", align = "Right", color = T.good }
			)
		end
		if clash then
			U.text(
				s,
				"Frost and Radiant are arguing about the weather. It is only for show.",
				{ size = 14, color = T.gold, wrap = true, order = 50, w = UDim2.new(1, 0, 0, 20) }
			)
		end
		-- growth
		local cost = Rules.expandCost[d.sanctuary.level]
		local g = U.box(left, { size = UDim2.new(1, 0, 0, 116), color = T.card, corner = 16, order = 3 })
		U.text(
			g,
			`Island level {d.sanctuary.level} of {GameConfig.SanctuaryMaxLevel}`,
			{ size = 16, weight = "heavy", color = T.soft, pos = O(16, 10), w = UDim2.new(1, -32, 0, 22) }
		)
		U.text(
			g,
			cost and d.sanctuary.level < GameConfig.SanctuaryMaxLevel and "Next level: 2 more pads and 2 more decoration spots"
				or "Your island is as large as it gets.",
			{ size = 14, color = T.muted, pos = O(16, 34), w = UDim2.new(1, -32, 0, 20) }
		)
		if cost and d.sanctuary.level < GameConfig.SanctuaryMaxLevel then
			U.buy(g, "Grow", cost, {
				size = UDim2.new(1, -32, 0, 44),
				pos = O(16, 60),
				name = "Expand",
				onClick = function()
					if Net.act("ExpandSanctuary").ok then
						C.Audio.play("victory")
						C.Toast.show("Your island grew!", "good")
					end
				end,
			})
		end
		if not d.sanctuary.auto then
			local a = U.box(left, { size = UDim2.new(1, 0, 0, 108), color = T.card, corner = 16, order = 4 })
			U.text(a, "Automatic collector", { size = 16, weight = "heavy", color = T.soft, pos = O(16, 10), w = UDim2.new(1, -32, 0, 22) })
			U.text(
				a,
				"Credits arrive by themselves. Never collect by hand again.",
				{ size = 14, color = T.muted, pos = O(16, 33), w = UDim2.new(1, -32, 0, 20) }
			)
			U.buy(
				a,
				"Install",
				Rules.autoCost,
				{ size = UDim2.new(1, -32, 0, 42), pos = O(16, 56), name = "Auto", onClick = function() Net.act("BuyAuto") end }
			)
		end
		-- pads
		local right = U.scroll(body, { size = O(ui.w - lw - 16, ui.h - 58), pos = O(lw + 16, 58), name = "Pads" })
		local rw = ui.w - lw - 16
		local cols = math.max(3, math.floor((rw - 16 + 10) / 128))
		local cw = math.floor((rw - 18 - (cols - 1) * 10) / cols)
		U.grid(right, cw, 146, 10)
		local placed = S.placed()
		for i = 1, S.pads() do
			local x = placed[i]
			if x then
				U.powerCard(right, x.power, x.inst.v, {
					size = O(cw, 146),
					order = i,
					tagText = `{string.format("%.2f", Rules.rate(x.inst, d.mastery[x.power.id]))} / s`,
					tagColor = T.gold,
					onClick = function() C.App.open("Powers", { select = x.uid }) end,
				})
			else
				local b = U.button(right, {
					size = O(cw, 146),
					order = i,
					color = T.panel,
					stroke = T.line,
					name = "EmptyPad" .. i,
					onClick = function()
						ui.tab = "place"
						ui.refresh()
					end,
				})
				U.icon(b, "plus", 34, T.line, { pos = UDim2.new(0.5, 0, 0.42, 0), anchor = Vector2.new(0.5, 0.5), cut = T.panel })
				U.text(b, "Empty pad", { size = 14, color = T.muted, align = "Center", pos = O(0, 98) })
			end
		end
	end
	local function placing(body: any, ui: any)
		local list = {}
		for uid, i in S.data.powers do
			if i.st == "storage" then
				table.insert(list, { uid = uid, i = i, p = Powers.byId[i.id], r = Rules.rate(i, S.data.mastery[i.id]) })
			end
		end
		table.sort(list, function(a, b) return a.r > b.r end)
		local used = 0
		for _ in S.placed() do
			used += 1
		end
		U.text(body, `{used} of {S.pads()} pads used. Best earners first.`, { size = 16, color = T.soft, pos = O(0, 60), w = O(400, 24) })
		U.button(body, {
			label = "Fill empty pads",
			style = "primary",
			size = O(180, 42),
			pos = UDim2.new(1, 0, 0, 52),
			anchor = Vector2.new(1, 0),
			disabled = (#list == 0 or used >= S.pads()) and (#list == 0 and "Nothing in storage" or "Every pad is taken") or nil,
			onClick = function()
				for n = 1, math.min(#list, S.pads() - used) do
					if not C.Net.call("PlacePower", list[n].uid).ok then break end
				end
				C.Audio.play("place")
			end,
		})
		local grid = U.scroll(body, { size = O(ui.w, ui.h - 104), pos = O(0, 104), name = "Place" })
		local cols = math.floor((ui.w - 8) / 138)
		local cw = math.floor((ui.w - 18 - (cols - 1) * 10) / cols)
		U.grid(grid, cw, 148, 10)
		if #list == 0 then
			U.empty(
				body,
				"Storage is empty",
				"Capture more powers, then give them a home here.",
				{ icon = "sanctuary", size = UDim2.new(1, 0, 1, -110) }
			).Position =
				O(0, 104)
		end
		for n = 1, math.min(#list, 21) do
			local x = list[n]
			U.powerCard(grid, x.p, x.i.v, {
				size = O(cw, 148),
				order = n,
				tagText = `+{string.format("%.2f", x.r)} / s`,
				tagColor = T.gold,
				onClick = function()
					if Net.act("PlacePower", x.uid).ok then C.Audio.play("place") end
				end,
			})
		end
	end
	local function decorate(body: any, ui: any)
		local d = S.data
		local n = Rules.decorSlots(d.sanctuary.level)
		ui.spot = math.clamp(ui.spot or 1, 1, n)
		U.text(body, "Pick a spot, then a decoration you own.", { size = 16, color = T.soft, pos = O(0, 58), w = O(500, 24) })
		U.button(body, {
			label = "Visit the Decorator",
			icon = "decor",
			size = O(230, 42),
			textSize = 15,
			pos = UDim2.new(1, 0, 0, 52),
			anchor = Vector2.new(1, 0),
			onClick = function() C.App.open("Shop", "Decorator") end,
		})
		local spots = U.scroll(body, { size = O(ui.w, 100), pos = O(0, 100), dir = "x", name = "Spots" })
		U.list(spots, "x", 10)
		for i = 1, n do
			local it = d.sanctuary.decor[tostring(i)] and Items.byId[d.sanctuary.decor[tostring(i)]]
			local b = U.button(spots, {
				size = O(96, 86),
				order = i,
				color = i == ui.spot and T.raised or T.card,
				stroke = i == ui.spot and T.cyan or nil,
				name = "Spot" .. i,
				onClick = function()
					ui.spot = i
					ui.refresh()
				end,
			})
			if it then
				C.Preview.decor(U.box(b, { size = O(84, 60), pos = O(6, 4) }), it.model)
			else
				U.icon(b, "plus", 24, T.line, { pos = O(36, 20) })
			end
			U.text(
				b,
				it and it.name or "Spot " .. i,
				{ size = 12, weight = "bold", align = "Center", pos = UDim2.new(0, 3, 1, -20), w = UDim2.new(1, -6, 0, 16) }
			)
		end
		local grid = U.scroll(body, { size = O(ui.w, ui.h - 212), pos = O(0, 212), name = "Owned" })
		U.grid(grid, 168, 132, 10)
		if d.sanctuary.decor[tostring(ui.spot)] then
			U.button(grid, {
				label = "Clear spot",
				icon = "close",
				order = 0,
				textSize = 15,
				onClick = function() Net.act("PlaceDecor", nil, ui.spot) end,
			})
		end
		local any_ = false
		for order, it in Items.items do
			if it.kind == "decor" and d.owned[it.id] then
				any_ = true
				local used = 0
				for _, v in d.sanctuary.decor do
					if v == it.id then
						used += 1
					end
				end
				local b = U.button(grid, {
					order = order,
					color = T.card,
					name = it.id,
					onClick = function()
						if Net.act("PlaceDecor", it.id, ui.spot).ok then C.Audio.play("place") end
					end,
				})
				C.Preview.decor(U.box(b, { size = O(150, 92), pos = O(9, 4) }), it.model)
				U.text(b, `{it.name}  {d.owned[it.id] - used}`, {
					size = 13,
					weight = "bold",
					align = "Center",
					pos = UDim2.new(0, 4, 1, -30),
					w = UDim2.new(1, -8, 0, 20),
					color = used >= d.owned[it.id] and T.muted or T.white,
				})
			end
		end
		if not any_ then
			U.empty(body, "No decorations yet", "Fern sells lanterns, ponds, clocks and one very small whale.", {
				icon = "decor",
				label = "Open the Decorator",
				onClick = function() C.App.open("Shop", "Decorator") end,
				size = O(ui.w, ui.h - 212),
			}).Position =
				O(0, 212)
		end
	end
	local function guests(body: any, ui: any)
		local f = U.box(body, { size = UDim2.new(1, 0, 1, -60), pos = O(0, 60) })
		U.list(f, "y", 14, "center", "middle")
		U.text(f, "Who may visit your island?", { size = 20, weight = "heavy", align = "Center", order = 1 })
		U.text(
			f,
			"Visitors can look around. They can never take or change anything.",
			{ size = 16, color = T.soft, align = "Center", order = 2 }
		)
		local row = U.box(f, { size = UDim2.new(1, 0, 0, 54), order = 3 })
		U.list(row, "x", 12, "center")
		for i, v in VISIT do
			U.button(row, {
				label = v[2],
				order = i,
				style = S.data.sanctuary.visit == v[1] and "primary" or "ghost",
				size = O(150, 52),
				onClick = function() Net.act("SetVisitPolicy", v[1]) end,
			})
		end
		U.button(f, {
			label = "Visit another hunter",
			icon = "players",
			order = 4,
			size = O(260, 52),
			onClick = function() C.App.open("Players") end,
		})
	end
	return {
		title = "Sanctuary",
		icon = "sanctuary",
		watch = { "powers", "sanctuary", "owned", "ascension" },
		render = function(body: any, ui: any)
			ui.tab = ui.tab or "home"
			U.tabs(
				body,
				{
					{ "home", "Overview", "sanctuary" },
					{ "place", "Place powers", "plus" },
					{ "decor", "Decorate", "decor" },
					{ "guests", "Visitors", "players" },
				},
				ui.tab,
				function(id)
					ui.tab = id
					ui.refresh()
				end,
				{ size = O(ui.w - 160, 50) }
			)
			U.button(body, {
				label = "Go there",
				icon = "home",
				style = "primary",
				size = O(148, 44),
				textSize = 16,
				pos = UDim2.new(1, 0, 0, 3),
				anchor = Vector2.new(1, 0),
				onClick = C.World.home,
			})
			if ui.tab == "home" then
				overview(body, ui)
			elseif ui.tab == "place" then
				placing(body, ui)
			elseif ui.tab == "decor" then
				decorate(body, ui)
			else
				guests(body, ui)
			end
		end,
	}
end
