--!nonstrict
local Shared = game:GetService("ReplicatedStorage").Shared
local Weapons = require(Shared.Data.WeaponDatabase)
local Upgrades = require(Shared.Data.UpgradeDatabase)
local Powers = require(Shared.Data.Powers)
local WeaponStats = require(Shared.Util.WeaponStats)
local Rules = require(Shared.Util.SanctuaryRules)
return function(C: any): any
	local U, T, S, Net = C.U, C.U.T, C.State, C.Net
	local O = UDim2.fromOffset
	local ICON =
		{ scope = "scope", core = "energyCore", stability = "tune", range = "next", recharge = "fusion", cell = "bolt", socket = "socket" }
	local function tracks(f: any, ui: any, g: any, w: any)
		for i, t in Upgrades.tracks do
			local lvl = w.up[t.id] or 0
			local row = U.box(f, { size = UDim2.new(1, 0, 0, 66), color = T.card, corner = 12, order = i })
			U.icon(row, ICON[t.id] == "energyCore" and "bolt" or ICON[t.id], 26, T.cyan, { pos = O(14, 20) })
			U.text(row, t.name, { size = 16, weight = "heavy", pos = O(54, 7), w = O(170, 22) })
			U.text(row, t.desc, { size = 13, color = T.muted, pos = O(54, 28), w = UDim2.new(1, -240, 0, 18) })
			for n = 1, t.max do
				U.box(row, { size = O(24, 6), pos = O(54 + (n - 1) * 29, 51), color = n <= lvl and T.gold or T.raised, corner = 3 })
			end
			if lvl >= t.max then
				U.text(row, "Complete", { size = 15, weight = "heavy", color = T.gold, align = "Right", w = UDim2.new(1, -16, 1, 0) })
			else
				local cr, sh = Upgrades.trackCost(g, lvl)
				U.buy(row, "", { credits = cr, shards = sh }, {
					size = O(168, 46),
					pos = UDim2.new(1, -10, 0.5, 0),
					anchor = Vector2.new(1, 0.5),
					name = "Up_" .. t.id,
					onClick = function()
						if Net.act("UpgradeWeapon", g.id, t.id).ok then C.Audio.play("place", 1 + lvl * 0.08) end
					end,
				})
			end
		end
	end
	local function paths(f: any, ui: any, g: any, w: any)
		for i, p in Upgrades.paths do
			local on = w.path == p.id
			local tier = on and w.tier or 0
			local b = U.box(f, { size = UDim2.new(1, 0, 0, 148), color = on and T.raised or T.card, corner = 14, order = i })
			if on then U.stroke(b, p.color, 2) end
			U.text(b, p.name, { size = 18, weight = "heavy", color = p.color, pos = O(16, 9), w = O(200, 24) })
			U.text(
				b,
				p.desc,
				{ size = 14, fit = math.floor(ui.w * 0.66) - 18 - 246, color = T.soft, pos = O(16, 33), w = UDim2.new(1, -230, 0, 18) }
			)
			for n, tr in p.tiers do
				U.icon(
					b,
					n <= tier and "check" or "lock",
					14,
					n <= tier and p.color or T.muted,
					{ pos = O(18, 62 + (n - 1) * 26), cut = T.card }
				)
				U.text(b, tr.text, {
					size = 15,
					fit = math.floor(ui.w * 0.66) - 18 - 256,
					color = n <= tier and T.white or T.muted,
					pos = O(42, 58 + (n - 1) * 26),
					w = UDim2.new(1, -240, 0, 22),
				})
			end
			local size, pos, anchor = O(184, 48), UDim2.new(1, -12, 0.5, 0), Vector2.new(1, 0.5)
			if on and tier >= #p.tiers then
				U.text(b, "Complete", { size = 16, weight = "heavy", color = p.color, align = "Right", w = UDim2.new(1, -18, 1, 0) })
			elseif on then
				local cr, sh = Upgrades.pathCost(g, tier + 1)
				U.buy(b, "", { credits = cr, shards = sh }, {
					size = size,
					pos = pos,
					anchor = anchor,
					name = "Path_" .. p.id,
					onClick = function()
						if Net.act("SetPath", g.id, p.id).ok then C.Audio.play("victory") end
					end,
				})
			else
				local cr, sh = Upgrades.pathCost(g, 1)
				local cost = w.path and { credits = math.floor(cr * 0.5) } or { credits = cr, shards = sh }
				U.buy(b, w.path and "Switch" or "Choose", cost, {
					size = size,
					pos = pos,
					anchor = anchor,
					name = "Path_" .. p.id,
					onClick = function()
						C.App.confirm({
							title = `{w.path and "Switch to" or "Choose"} {p.name}?`,
							text = w.path and "You keep the tier you reached. You can change your mind again later."
								or "One path at a time. You can switch later and keep your tier.",
							yes = w.path and "Switch" or "Choose",
							cost = cost,
							onYes = function()
								if Net.act("SetPath", g.id, p.id).ok then C.Audio.play("victory") end
							end,
						})
					end,
				})
			end
		end
	end
	local function sockets(f: any, ui: any, g: any, w: any)
		local open = WeaponStats.sockets(g.id, w)
		for i = 1, math.max(open, 1) do
			local uid = w.sockets[tostring(i)]
			local inst = uid and S.data.powers[uid]
			local b = U.box(f, { size = UDim2.new(1, 0, 0, 92), color = T.card, corner = 14, order = i })
			if open < 1 then
				U.empty(b, "No open socket", "Upgrade Power Socket to level 3.", {})
				break
			end
			local pic = U.box(b, { size = O(76, 76), pos = O(8, 8), color = T.raised, corner = 12 })
			if inst then
				local p = Powers.byId[inst.id]
				C.Preview.power(pic, p.id, inst.v, {})
				U.text(b, p.name, { size = 17, weight = "heavy", pos = O(98, 18), w = UDim2.new(1, -250, 0, 24) })
				U.text(b, C.socketText(p), { size = 15, color = T.gold, pos = O(98, 44), w = UDim2.new(1, -250, 0, 22) })
			else
				U.icon(pic, "socket", 34, T.line, { pos = O(21, 21), cut = T.raised })
				U.text(b, "Empty socket", { size = 16, color = T.muted, pos = O(98, 34), w = O(200, 24) })
			end
			U.button(b, {
				label = inst and "Change" or "Choose power",
				style = inst and "ghost" or "primary",
				size = O(136, 44),
				textSize = 15,
				pos = UDim2.new(1, -10, 0.5, 0),
				anchor = Vector2.new(1, 0.5),
				name = "Socket" .. i,
				onClick = function()
					ui.pick = i
					ui.refresh()
				end,
			})
		end
		if open > 0 then
			U.text(
				f,
				"A power's gift works while it sits in the rifle you carry. Two powers of the same kind can't share a rifle.",
				{ size = 14, color = T.muted, wrap = true, order = 50, w = UDim2.new(1, 0, 0, 20) }
			)
		end
	end
	local function picker(body: any, ui: any, g: any, w: any)
		U.button(body, {
			label = "Back",
			icon = "back",
			size = O(110, 44),
			textSize = 15,
			onClick = function()
				ui.pick = nil
				ui.refresh()
			end,
		})
		U.text(body, `Socket {ui.pick} of {g.name}`, { size = 18, weight = "heavy", pos = O(126, 0), w = O(400, 44) })
		if w.sockets[tostring(ui.pick)] then
			U.button(body, {
				label = "Empty this socket",
				size = O(180, 44),
				textSize = 15,
				pos = UDim2.new(1, 0, 0, 0),
				anchor = Vector2.new(1, 0),
				onClick = function()
					if Net.act("SocketPower", g.id, ui.pick, nil).ok then
						ui.pick = nil
						ui.refresh()
					end
				end,
			})
		end
		local list = {}
		for uid, i in S.data.powers do
			if i.st ~= "weapon" then table.insert(list, { uid = uid, i = i, p = Powers.byId[i.id], v = Rules.value(i) }) end
		end
		table.sort(list, function(a, b)
			if (a.i.sb == true) ~= (b.i.sb == true) then return a.i.sb == true end
			return a.v > b.v
		end)
		local grid = U.scroll(body, { size = O(ui.w, ui.h - 56), pos = O(0, 56), name = "Choices" })
		local cols = math.floor((ui.w - 8) / 176)
		local cw = math.floor((ui.w - 18 - (cols - 1) * 10) / cols)
		U.grid(grid, cw, 152, 10)
		if #list == 0 then
			U.empty(body, "No powers to socket", "Capture some powers first.", { icon = "socket", size = UDim2.new(1, 0, 1, -60) }).Position =
				O(0, 56)
		end
		for n = 1, math.min(#list, 20) do
			local x = list[n]
			U.powerCard(grid, x.p, x.i.v, {
				size = O(cw, 152),
				order = n,
				tagText = x.i.sb and C.socketText(x.p) or "Settle it on your island first",
				tagColor = x.i.sb and T.gold or T.muted,
				onClick = function()
					if Net.act("SocketPower", g.id, ui.pick, x.uid).ok then
						C.Audio.play("place")
						ui.pick = nil
						ui.refresh()
					end
				end,
			})
		end
	end
	return {
		title = "Workshop",
		icon = "workshop",
		watch = { "weapons", "weapon", "credits", "shards", "powers" },
		render = function(body: any, ui: any, arg: any)
			local d = S.data
			if arg and arg.socket and not ui.tab then ui.tab = "sockets" end
			ui.sel = ui.sel and d.weapons[ui.sel] and ui.sel or d.weapon
			ui.tab = ui.tab or "tracks"
			local g, w = Weapons.byId[ui.sel], d.weapons[ui.sel]
			if ui.pick then
				picker(body, ui, g, w)
				return
			end
			local lw = math.floor(ui.w * 0.34)
			local pic = U.box(body, { size = O(lw, 170), color = g.c1:Lerp(T.panel, 0.8), corner = 16 })
			C.Preview.weapon(pic, g.id, d.equipped.skin, w, { spin = true })
			U.text(body, g.name, { size = 19, weight = "heavy", pos = O(0, 178), w = O(lw, 26) })
			U.text(
				body,
				d.weapon == g.id and "In your hands" or "Not equipped",
				{ size = 14, color = d.weapon == g.id and T.cyan or T.muted, pos = O(0, 203), w = O(lw, 20) }
			)
			local mine = U.scroll(body, { size = O(lw, ui.h - 232), pos = O(0, 232), name = "Owned" })
			U.list(mine, "y", 6)
			for i, x in Weapons.list do
				if d.weapons[x.id] then
					U.button(mine, {
						label = x.name,
						size = UDim2.new(1, 0, 0, 46),
						order = i,
						textSize = 15,
						color = x.id == ui.sel and T.raised or T.card,
						stroke = x.id == ui.sel and T.cyan or nil,
						name = x.id,
						onClick = function()
							ui.sel = x.id
							ui.refresh()
						end,
					})
				end
			end
			U.button(mine, {
				label = "More rifles",
				icon = "gun",
				size = UDim2.new(1, 0, 0, 46),
				order = 99,
				textSize = 15,
				style = "flat",
				onClick = function() C.App.open("GunShop") end,
			})
			local dw = ui.w - lw - 18
			U.tabs(
				body,
				{ { "tracks", "Upgrades", "up" }, { "paths", "Path", "star" }, { "sockets", "Sockets", "socket" } },
				ui.tab,
				function(id)
					ui.tab = id
					ui.refresh()
				end,
				{ size = O(dw, 50), pos = O(lw + 18, 0) }
			)
			local f = U.scroll(body, { size = O(dw, ui.h - 56), pos = O(lw + 18, 56), name = "List" })
			U.list(f, "y", 8)
			if ui.tab == "tracks" then
				tracks(f, ui, g, w)
			elseif ui.tab == "paths" then
				paths(f, ui, g, w)
			else
				sockets(f, ui, g, w)
			end
		end,
	}
end
