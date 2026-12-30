--!nonstrict
local Shared = game:GetService("ReplicatedStorage").Shared
local Weapons = require(Shared.Data.WeaponDatabase)
local WeaponStats = require(Shared.Util.WeaponStats)
return function(C: any): any
	local U, T, S, Net = C.U, C.U.T, C.State, C.Net
	local O = UDim2.fromOffset
	local MODE =
		{ bolt = "Single shot", burst = "Burst", charge = "Hold to charge", seeker = "Curving shot", beam = "Beam", lob = "Arcing shot" }
	return {
		title = "Gun Shop",
		icon = "gun",
		watch = { "weapons", "weapon", "credits", "shards", "atlas", "trial" },
		render = function(body: any, ui: any)
			local d = S.data
			ui.sel = ui.sel or S.weaponId()
			local lw = math.floor(ui.w * 0.44)
			local list = U.scroll(body, { size = O(lw, ui.h), name = "Rifles" })
			U.list(list, "y", 8)
			for i, g in Weapons.list do
				local own, on = d.weapons[g.id] ~= nil, d.weapon == g.id
				local need = S.unique() < g.need
				local b = U.button(list, {
					size = UDim2.new(1, 0, 0, 84),
					order = i,
					color = g.id == ui.sel and T.raised or T.card,
					stroke = g.id == ui.sel and T.cyan or nil,
					name = g.id,
					onClick = function()
						ui.sel = g.id
						ui.refresh()
					end,
				})
				C.Preview.weapon(U.box(b, { size = O(128, 76), pos = O(4, 4) }), g.id, nil, nil, {})
				U.text(b, g.name, { size = 17, weight = "heavy", pos = O(140, 10), w = UDim2.new(1, -148, 0, 24) })
				if own then
					U.text(
						b,
						on and "In your hands" or "Owned",
						{ size = 14, weight = "bold", color = on and T.cyan or T.good, pos = O(140, 40), w = O(180, 22) }
					)
				elseif need then
					U.icon(b, "lock", 16, T.muted, { pos = O(140, 43), cut = T.card })
					U.text(b, `Discover {g.need} powers`, { size = 14, color = T.muted, pos = O(162, 40), w = O(200, 22) })
				else
					U.cost(b, { credits = g.price, shards = g.shards }, { pos = O(140, 40), check = true, icon = 17, text = 15 })
				end
			end
			local g = Weapons.byId[ui.sel]
			local own = d.weapons[g.id]
			local st = WeaponStats.compute(g.id, own or { up = {}, tier = 0, sockets = {} }, {})
			local now = S.stats()
			local dw = ui.w - lw - 18
			local f = U.scroll(body, { size = O(dw, ui.h - 62), pos = O(lw + 18, 0), name = "Detail" })
			U.list(f, "y", 8)
			local pic = U.box(f, { size = UDim2.new(1, 0, 0, 158), color = g.c1:Lerp(T.panel, 0.8), corner = 16, order = 1 })
			C.Preview.weapon(pic, g.id, d.equipped.skin, own, { spin = true })
			U.text(f, g.name, { size = 22, weight = "heavy", order = 2 })
			U.text(f, g.desc, { size = 15, color = T.soft, wrap = true, order = 3, w = UDim2.new(1, 0, 0, 20) })
			local p = U.box(f, { size = UDim2.new(1, 0, 0, 0), auto = "Y", color = T.card, corner = 12, order = 4 })
			U.pad(p, 12, 9)
			U.list(p, "y", 2)
			U.text(p, MODE[g.mode], { size = 15, weight = "heavy", color = T.gold, order = 1 })
			U.text(p, g.passive.text, { size = 15, wrap = true, order = 2, w = UDim2.new(1, 0, 0, 18) })
			local rows = {
				{ "Capture energy", st.energy, now.energy, 60, "%.0f" },
				{ "Range", st.range, now.range, 420, "%.0f" },
				{ "Stability", st.stab * 100, now.stab * 100, 100, "%.0f%%" },
				{ "Shots in the cell", st.cap, now.cap, 14, "%.0f" },
				{ "Recharge", st.recharge, now.recharge, 3, "%.1f" },
			}
			for i, r in rows do
				local row = U.box(f, { size = UDim2.new(1, 0, 0, 26), order = 4 + i })
				U.text(row, r[1], { size = 14, color = T.soft, w = O(140, 26) })
				U.bar(row, r[2] / r[4], T.cyan, { size = UDim2.new(1, -262, 0, 9), pos = O(142, 9) })
				local diff = r[2] - r[3]
				U.text(row, string.format(r[5], r[2]), { size = 14, weight = "heavy", align = "Right", w = UDim2.new(1, -58, 1, 0) })
				if g.id ~= d.weapon and math.abs(diff) > 0.05 then
					U.text(
						row,
						(diff > 0 and "+" or "") .. string.format(r[5], diff),
						{ size = 13, weight = "bold", align = "Right", color = diff > 0 and T.good or T.bad }
					)
				end
			end
			U.text(
				f,
				`Zoom {table.concat(g.zoom, ", ")}.   {g.sockets} power {g.sockets == 1 and "socket" or "sockets"} before upgrades.`,
				{ size = 14, color = T.muted, order = 20 }
			)
			local acts = U.box(body, { size = O(dw, 52), pos = O(lw + 18, ui.h - 52) })
			U.list(acts, "x", 10, "right")
			U.button(acts, {
				label = "Try for 90s",
				icon = "scope",
				size = O(168, 52),
				order = 1,
				textSize = 16,
				disabled = S.trial == g.id and "You are already testing it" or nil,
				onClick = function()
					if Net.act("TryWeapon", g.id).ok then
						C.App.close()
						C.Toast.show("Borrowed for 90 seconds. The targets are right here.", "good")
					end
				end,
			})
			if own then
				U.button(acts, {
					label = d.weapon == g.id and "Equipped" or "Equip",
					style = "primary",
					size = O(190, 52),
					order = 2,
					disabled = d.weapon == g.id and not S.trial and "This rifle is already in your hands" or nil,
					onClick = function()
						if Net.act("EquipWeapon", g.id).ok then C.Audio.play("place") end
					end,
				})
			elseif S.unique() < g.need then
				U.button(acts, {
					label = `Discover {g.need} powers first`,
					style = "flat",
					size = O(230, 52),
					order = 2,
					textSize = 15,
					disabled = `You have discovered {S.unique()}. This rifle asks for {g.need}.`,
				})
			else
				U.buy(acts, "Buy", { credits = g.price, shards = g.shards }, {
					size = O(250, 52),
					order = 2,
					onClick = function()
						if Net.act("BuyWeapon", g.id).ok then
							C.Audio.play("victory")
							C.Toast.show(`{g.name} is yours!`, "good")
						end
					end,
				})
			end
		end,
	}
end
