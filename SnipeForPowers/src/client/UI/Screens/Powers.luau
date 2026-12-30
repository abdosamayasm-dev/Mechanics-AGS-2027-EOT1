--!nonstrict
-- The inventory: every captured power, what it can do in all four uses, and the buttons that decide its life.
local Shared = game:GetService("ReplicatedStorage").Shared
local Powers = require(Shared.Data.Powers)
local Rarity = require(Shared.Config.Rarity)
local Variants = require(Shared.Config.Variants)
local Families = require(Shared.Config.Families)
local Rules = require(Shared.Util.SanctuaryRules)
local Combat = require(Shared.Util.CombatRules)
local Capture = require(Shared.Config.CaptureRules)
local Weapons = require(Shared.Data.WeaponDatabase)
return function(C: any): any
	local U, T, S, Net = C.U, C.U.T, C.State, C.Net
	local O = UDim2.fromOffset
	local PAGE = 18
	local STATE = {
		storage = { "bag", "In storage" },
		sanctuary = { "sanctuary", "In your Sanctuary" },
		ability = { "ability", "Equipped as an ability" },
		weapon = { "socket", "Socketed in a rifle" },
	}
	local function spaced(v: string): string return (string.gsub(v, "(%l)(%u)", "%1 %2")) end
	local SOCKET = {
		energy = "capture energy",
		range = "range",
		recharge = "recharge",
		stability = "stability",
		handling = "scope speed",
		capacity = "cell size",
		zoom = "sharper zoom",
		crit = "weak point energy",
		bounty = "bounty",
		calm = "calm",
		luck = "rare spawns",
		cooldown = "ability speed",
		income = "Sanctuary income",
		redirect = "redirected energy",
		chain = "chain chance",
		double = "double hit chance",
		chill = "slows targets",
		tune = "always in tune",
		pierce = "pierces shells",
		still = "stops recovery",
		reveal = "reveals hidden powers",
		adaptive = "energy, range and recharge",
		radius = "hit size",
		speed = "walking speed",
	}
	C.socketText = function(p: any): string
		local k, a = p.socket.kind, p.socket.amount
		if k == "capacity" then return `+{math.floor(a + 0.5)} cell size` end
		if k == "zoom" or k == "tune" or k == "pierce" or k == "still" or k == "reveal" then
			return (string.gsub(SOCKET[k], "^%l", string.upper))
		end
		return `+{math.floor(a * 100 + 0.5)}% {SOCKET[k] or k}`
	end
	local function listed(ui: any): { any }
		local out = {}
		for uid, i in S.data.powers do
			local p = Powers.byId[i.id]
			if
				p
				and (ui.filter == "all" or ui.filter == i.st or ui.filter == "fav" and i.fav)
				and (ui.family == nil or p.family == ui.family)
			then
				table.insert(out, { uid = uid, i = i, p = p, o = Rarity.byId[p.rarity].order, val = Rules.value(i) })
			end
		end
		local sort = ui.sort
		table.sort(out, function(a, b)
			if sort == "new" and (a.i.t or 0) ~= (b.i.t or 0) then return (a.i.t or 0) > (b.i.t or 0) end
			if sort == "name" and a.p.name ~= b.p.name then return a.p.name < b.p.name end
			if a.val ~= b.val then return a.val > b.val end
			return a.uid < b.uid
		end)
		return out
	end
	local function place(uid: string)
		local res = Net.act("PlacePower", uid)
		if res.ok then
			C.Audio.play("place")
			C.Toast.show("Settled into your Sanctuary", "good")
		end
	end
	local function detail(f: any, ui: any, x: any)
		local i, p, r = x.i, x.p, Rarity.byId[x.p.rarity]
		local small = ui.dw < 290
		local pw = small and 104 or 148
		local tx = pw + 14
		local head = U.box(f, { size = UDim2.new(1, 0, 0, 148), order = 1 })
		local pic = U.box(head, { size = O(pw, pw), color = r.color:Lerp(T.panel, 0.8), corner = 16 })
		C.Preview.power(pic, p.id, i.v, { spin = true })
		U.text(head, p.name, { size = 21, fit = ui.dw - tx - 4, weight = "heavy", pos = O(tx, 0), w = UDim2.new(1, -tx, 0, 28) })
		U.rarity(head, p.rarity, { pos = O(tx, 30), cut = T.panel })
		U.family(head, p.family, { pos = O(tx, 54), cut = T.panel })
		if i.v then U.text(head, spaced(i.v), { size = 15, weight = "bold", color = T.gold, pos = O(tx, 78), w = O(200, 20) }) end
		U.icon(head, STATE[i.st][1], 17, T.soft, { pos = O(tx, i.v and 101 or 80), cut = T.panel })
		U.text(head, STATE[i.st][2], { size = 14, color = T.soft, pos = O(tx + 23, i.v and 100 or 79), w = UDim2.new(1, -tx - 23, 0, 19) })
		local fl = U.box(head, { size = O(110, 40), pos = UDim2.new(0, tx, 1, 0), anchor = Vector2.new(0, 1) })
		U.list(fl, "x", small and 4 or 8)
		U.button(fl, {
			icon = "heart",
			size = O(small and 44 or 48, 38),
			iconSize = 22,
			style = i.fav and "gold" or "ghost",
			name = "Favorite",
			order = 1,
			onClick = function() Net.act("SetFlag", x.uid, "fav", not i.fav) end,
		})
		U.button(fl, {
			icon = "lock",
			size = O(small and 44 or 48, 38),
			iconSize = 22,
			style = i.lock and "gold" or "ghost",
			name = "Lock",
			order = 2,
			onClick = function()
				if Net.act("SetFlag", x.uid, "lock", not i.lock).ok then
					C.Toast.show(i.lock and "Unlocked" or "Locked: it can't be fused or recycled", "info")
				end
			end,
		})
		-- actions
		local acts = U.box(f, { size = UDim2.new(1, 0, 0, 0), auto = "Y", order = 2 })
		U.grid(acts, math.floor((ui.dw - 10) / 2), 46, 10)
		local function act(n, label, icon, style, fn, why)
			U.button(
				acts,
				{ label = label, icon = icon, style = style, order = n, textSize = 15, disabled = why, name = label, onClick = fn }
			)
		end
		if i.st == "sanctuary" then
			act(1, "Take back", "bag", "ghost", function() Net.act("StorePower", x.uid) end)
		else
			act(1, ui.dw < 290 and "Place" or "Place on island", "sanctuary", i.sb and "ghost" or "primary", function() place(x.uid) end)
		end
		if i.st == "ability" then
			act(2, "Unequip", "bag", "ghost", function() Net.act("StorePower", x.uid) end)
		else
			act(
				2,
				"Equip",
				"ability",
				i.sb and "primary" or "ghost",
				function() C.App.open("Equip", x.uid) end,
				not i.sb and "Place it in your Sanctuary first" or nil
			)
		end
		if i.st == "weapon" then
			act(3, "Remove from rifle", "bag", "ghost", function() Net.act("StorePower", x.uid) end)
		else
			act(3, "Put in rifle", "socket", "ghost", function() C.App.open("Workshop", { socket = x.uid }) end)
		end
		act(
			4,
			"Fuse",
			"fusion",
			"ghost",
			function() C.App.open("Fusion", { a = x.uid }) end,
			i.st ~= "storage" and "Bring it back to storage first" or i.lock and "It is locked" or nil
		)
		-- what it does
		local function info(n, icon, title, text, color)
			local b = U.box(f, { size = UDim2.new(1, 0, 0, 0), auto = "Y", color = T.card, corner = 12, order = n })
			U.pad(b, 12, 9)
			U.list(b, "y", 2)
			local t = U.box(b, { size = UDim2.new(1, 0, 0, 22), order = 1 })
			U.icon(t, icon, 18, color or T.cyan, { pos = O(0, 2) })
			U.text(t, title, { size = 15, weight = "heavy", color = color or T.cyan, pos = O(26, 0), w = UDim2.new(1, -26, 0, 22) })
			U.text(b, text, { size = 15, color = T.white, wrap = true, order = 2, w = UDim2.new(1, 0, 0, 18) })
		end
		U.text(f, p.desc, { size = 15, color = T.soft, wrap = true, order = 3, w = UDim2.new(1, 0, 0, 18) })
		local lvl, xp, need = S.mastery(p.id)
		info(
			4,
			"sanctuary",
			"Sanctuary",
			`Earns {string.format("%.2f", Rules.rate(i, S.data.mastery[p.id]))} Credits each second. {Families.byId[p.family].name} powers strengthen each other.`,
			T.good
		)
		info(5, "ability", `{p.ability.name}  ({p.ability.cooldown}s)`, p.ability.text, T.cyan)
		info(6, "socket", "In a rifle", C.socketText(p), T.gold)
		local moves = {}
		for n = 1, 3 do
			local m = Combat.move(p.id, n)
			table.insert(moves, `{m.name}: {m.text}`)
		end
		info(7, "arena", "Arena moves", table.concat(moves, "\n"), T.purple)
		info(
			8,
			"mastery",
			`Mastery {lvl} of 10`,
			lvl >= 10 and "Fully mastered." or `{xp} of {need} to the next level. Hunt with it, duel with it or capture more of its kind.`,
			T.soft
		)
		U.text(f, `Best capture distance {i.d or 0} studs`, { size = 14, color = T.muted, order = 9 })
	end
	return {
		title = "Powers",
		icon = "powers",
		watch = { "powers", "mastery" },
		render = function(body: any, ui: any, arg: any)
			ui.filter, ui.sort, ui.page = ui.filter or "all", ui.sort or "value", ui.page or 1
			if arg and arg.select and not ui.sel then ui.sel = arg.select end
			local list = listed(ui)
			ui.dw = math.min(372, math.floor(ui.w * 0.38))
			local lw = ui.w - ui.dw - 18
			U.tabs(
				body,
				{
					{ "all", `All  {S.count()}/{S.capacity()}` },
					{ "sanctuary", "On island" },
					{ "ability", "Equipped" },
					{ "weapon", "In rifles" },
					{ "fav", "Favorites" },
				},
				ui.filter,
				function(id)
					ui.filter, ui.page = id, 1
					ui.refresh()
				end,
				{ size = O(lw - 118, 50) }
			)
			local SORT = { value = "Rarest", new = "Newest", name = "Name" }
			U.button(body, {
				label = SORT[ui.sort],
				icon = "down",
				size = O(112, 44),
				textSize = 15,
				pos = O(lw - 112, 3),
				name = "Sort",
				onClick = function()
					ui.sort = ui.sort == "value" and "new" or ui.sort == "new" and "name" or "value"
					ui.refresh()
				end,
			})
			if S.count() == 0 then
				U.empty(body, "No powers yet", "Find a living power, look through your scope and keep hitting it until its bar is full.", {
					icon = "powers",
					label = "Go hunting",
					onClick = function() C.World.travel("Meadows") end,
					size = UDim2.new(1, 0, 1, -60),
				}).Position =
					O(0, 56)
				return
			end
			local pages = math.max(1, math.ceil(#list / PAGE))
			ui.page = math.clamp(ui.page, 1, pages)
			local cols = math.max(3, math.floor((lw - 16 + 10) / 134))
			local cw = math.floor((lw - 18 - (cols - 1) * 10) / cols)
			local grid = U.scroll(body, { size = O(lw, ui.h - 56 - (pages > 1 and 52 or 0)), pos = O(0, 56), name = "Grid" })
			U.grid(grid, cw, 148, 10)
			local chosen
			for _, x in list do
				if x.uid == ui.sel then chosen = x end
			end
			chosen = chosen or list[(ui.page - 1) * PAGE + 1]
			for n = (ui.page - 1) * PAGE + 1, math.min(#list, ui.page * PAGE) do
				local x = list[n]
				local marks = {}
				if x.i.st ~= "storage" then table.insert(marks, { STATE[x.i.st][1], T.cyan }) end
				if x.i.fav then table.insert(marks, { "heart", T.gold }) end
				if x.i.lock then table.insert(marks, { "lock", T.soft }) end
				U.powerCard(grid, x.p, x.i.v, {
					size = O(cw, 148),
					order = n,
					selected = x == chosen,
					marks = marks,
					onClick = function()
						ui.sel = x.uid
						ui.refresh()
					end,
				})
			end
			if #list == 0 then U.empty(grid, "Nothing here", "No power matches this filter.", {}) end
			if pages > 1 then
				local row = U.box(body, { size = O(lw, 46), pos = O(0, ui.h - 46) })
				U.list(row, "x", 12, "center")
				U.button(row, {
					icon = "back",
					size = O(56, 44),
					order = 1,
					name = "Previous",
					disabled = ui.page <= 1 and "This is the first page" or nil,
					onClick = function()
						ui.page -= 1
						ui.refresh()
					end,
				})
				U.text(row, `{ui.page} / {pages}`, { size = 16, weight = "heavy", w = O(70, 30), align = "Center", order = 2 })
				U.button(row, {
					icon = "next",
					size = O(56, 44),
					order = 3,
					name = "Next",
					disabled = ui.page >= pages and "This is the last page" or nil,
					onClick = function()
						ui.page += 1
						ui.refresh()
					end,
				})
			end
			local d = U.scroll(body, { size = O(ui.dw, ui.h), pos = O(lw + 18, 0), name = "Detail" })
			U.list(d, "y", 10)
			ui.dw -= 14
			if chosen then detail(d, ui, chosen) end
		end,
		powers = Powers,
		families = Families,
		variants = Variants,
		capture = Capture,
		weapons = Weapons,
	}
end
