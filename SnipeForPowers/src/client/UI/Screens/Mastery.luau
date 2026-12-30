--!nonstrict
local Shared = game:GetService("ReplicatedStorage").Shared
local Powers = require(Shared.Data.Powers)
local Progress = require(Shared.Data.ProgressDatabase)
return function(C: any): any
	local U, T, S, Net = C.U, C.U.T, C.State, C.Net
	local O = UDim2.fromOffset
	local function mastery(body: any, ui: any)
		local list = {}
		for id, xp in S.data.mastery do
			if Powers.byId[id] then table.insert(list, { p = Powers.byId[id], xp = xp }) end
		end
		table.sort(list, function(a, b)
			if a.xp ~= b.xp then return a.xp > b.xp end
			return a.p.id < b.p.id
		end)
		local row = U.box(body, { size = O(ui.w, 50), pos = O(0, 58) })
		U.list(row, "x", 8)
		U.chip(row, "Every level: +4% income", T.good, { order = 1 })
		for i, at in { 3, 5, 7, 10 } do
			U.chip(row, `{at}: {Progress.mastery.perks[at]}`, T.soft, { order = 1 + i })
		end
		if #list == 0 then
			U.empty(
				body,
				"Nothing mastered yet",
				"Capture powers, use their abilities and duel with them. They remember.",
				{ icon = "mastery", size = O(ui.w, ui.h - 120) }
			).Position =
				O(0, 116)
			return
		end
		local f = U.scroll(body, { size = O(ui.w, ui.h - 110), pos = O(0, 110), name = "List" })
		local cw = math.floor((ui.w - 28) / 2)
		U.grid(f, cw, 82, 10)
		for i = 1, math.min(#list, 40) do
			local p = list[i].p
			local lvl, xp, need = S.mastery(p.id)
			local b =
				U.button(f, { size = O(cw, 82), color = T.card, order = i, name = p.id, onClick = function() C.App.open("Atlas") end })
			C.Preview.power(U.box(b, { size = O(70, 70), pos = O(6, 6) }), p.id, nil, {})
			U.text(b, p.name, { size = 16, weight = "heavy", pos = O(86, 9), w = UDim2.new(1, -170, 0, 22) })
			U.text(b, lvl >= 10 and "Mastered" or `Level {lvl}`, {
				size = 15,
				weight = "heavy",
				color = lvl >= 10 and T.gold or T.cyan,
				align = "Right",
				pos = O(0, 9),
				w = UDim2.new(1, -14, 0, 22),
			})
			U.bar(b, lvl >= 10 and 1 or xp / need, lvl >= 10 and T.gold or T.cyan, { size = UDim2.new(1, -100, 0, 9), pos = O(86, 40) })
			U.text(b, lvl >= 10 and "" or `{xp} / {need}`, { size = 13, color = T.muted, pos = O(86, 54), w = O(160, 18) })
		end
	end
	local function ascend(body: any, ui: any)
		local d, n = S.data, Progress.ascension
		local needU, needC = math.min(85, n.need.unique + d.ascension.level * 5), math.floor(n.need.credits * n.growth ^ d.ascension.level)
		local lw = math.floor(ui.w * 0.4)
		local card = U.box(body, { size = O(lw, ui.h - 58), pos = O(0, 58), color = T.card, corner = 18 })
		local f = U.scroll(card, { size = UDim2.new(1, -8, 1, -8), pos = O(4, 4) })
		f.UIPadding:Destroy()
		U.pad(f, 14, 12)
		U.list(f, "y", 10)
		U.text(f, `Ascension {d.ascension.level} of {n.max}`, { size = 22, weight = "heavy", color = T.gold, order = 1 })
		U.text(
			f,
			"Begin again, lighter. Your Credits and rifle upgrades return to zero (power sockets stay open). Powers, Atlas, rifles, island, cosmetics and dimensions all stay.",
			{ size = 15, color = T.soft, wrap = true, order = 2, w = UDim2.new(1, 0, 0, 20) }
		)
		U.text(f, `Discoveries  {S.unique()} / {needU}`, { size = 15, weight = "bold", order = 3 })
		U.bar(f, S.unique() / needU, T.cyan, { order = 4 })
		U.text(f, `Credits  {U.Format.num(d.credits)} / {U.Format.num(needC)}`, { size = 15, weight = "bold", order = 5 })
		U.bar(f, d.credits / needC, T.gold, { order = 6 })
		local why = d.ascension.level >= n.max and "You have reached the final Ascension"
			or S.unique() < needU and `Discover {needU} different powers first`
			or d.credits < needC and `Gather {U.Format.num(needC)} Credits first`
			or nil
		U.button(f, {
			label = `Ascend for {n.pointsPer} points`,
			icon = "mastery",
			style = "gold",
			size = UDim2.new(1, 0, 0, 54),
			order = 7,
			disabled = why,
			name = "Ascend",
			onClick = function()
				C.App.confirm({
					title = "Ascend now?",
					text = `You will have 0 Credits and base rifle upgrades. You gain {n.pointsPer} Ascension points for permanent perks.`,
					yes = "Ascend",
					danger = true,
					onYes = function() Net.act("Ascend") end,
				})
			end,
		})
		local dw = ui.w - lw - 18
		local list = U.scroll(body, { size = O(dw, ui.h - 58), pos = O(lw + 18, 58), name = "Perks" })
		U.list(list, "y", 8)
		U.text(
			list,
			`{d.ascension.points} points to spend`,
			{ size = 16, weight = "heavy", color = d.ascension.points > 0 and T.gold or T.muted, order = 0 }
		)
		for i, p in n.perks do
			local rank = d.ascension.perks[p.id] or 0
			local b = U.box(list, { size = UDim2.new(1, 0, 0, 72), color = T.card, corner = 12, order = i, name = p.id })
			U.text(
				b,
				p.name .. (p.max > 1 and `  {rank}/{p.max}` or ""),
				{ size = 16, weight = "heavy", pos = O(14, 8), w = UDim2.new(1, -150, 0, 22) }
			)
			U.text(b, p.desc, { size = 14, color = T.soft, wrap = true, valign = "Top", pos = O(14, 31), w = UDim2.new(1, -160, 0, 36) })
			U.button(b, {
				label = rank >= p.max and "Owned" or `{p.cost} {p.cost == 1 and "point" or "points"}`,
				style = "gold",
				size = O(122, 46),
				textSize = 15,
				pos = UDim2.new(1, -10, 0.5, 0),
				anchor = Vector2.new(1, 0.5),
				name = "Perk",
				disabled = rank >= p.max and "You already have all of it" or d.ascension.points < p.cost and "Ascend to earn points" or nil,
				onClick = function()
					if Net.act("BuyPerk", p.id).ok then C.Audio.play("reward") end
				end,
			})
		end
	end
	return {
		title = "Mastery",
		icon = "mastery",
		watch = { "mastery", "ascension", "credits", "atlas" },
		render = function(body: any, ui: any)
			ui.tab = ui.tab or "power"
			U.tabs(
				body,
				{ { "power", "Power mastery", "mastery" }, { "ascend", "Ascension", "up", S.data.ascension.points } },
				ui.tab,
				function(id)
					ui.tab = id
					ui.refresh()
				end
			)
			if ui.tab == "power" then
				mastery(body, ui)
			else
				ascend(body, ui)
			end
		end,
	}
end
