--!nonstrict
local Shared = game:GetService("ReplicatedStorage").Shared
local Combat = require(Shared.Util.CombatRules)
return function(C: any): any
	local U, T, S = C.U, C.U.T, C.State
	local O = UDim2.fromOffset
	return {
		title = "Resonance Arena",
		icon = "arena",
		watch = { "powers", "arena" },
		render = function(body: any, ui: any)
			if S.inArena() then
				local f = U.scroll(body, { size = O(ui.w, ui.h - 60) })
				U.list(f, "y", 7)
				for i, r in C.Arena.state.board do
					local b = U.box(f, {
						size = UDim2.new(1, 0, 0, 48),
						color = r.id == tostring(S.me.UserId) and T.raised or T.card,
						corner = 12,
						order = i,
					})
					U.text(b, tostring(i), { size = 18, weight = "heavy", color = T.gold, align = "Center", w = O(50, 48) })
					U.text(b, r.name, { size = 17, weight = "bold", pos = O(58, 0), w = O(340, 48) })
					U.text(
						b,
						`{r.score} points    {r.kos} won    {r.downs} lost`,
						{ size = 15, color = T.soft, align = "Right", w = UDim2.new(1, -16, 1, 0) }
					)
				end
				U.button(body, {
					label = "Leave the ring",
					icon = "leave",
					style = "danger",
					size = O(220, 50),
					pos = O(0, ui.h - 50),
					onClick = function()
						C.App.close()
						C.Arena.leave()
					end,
				})
				return
			end
			local l, n = S.loadout(), 0
			for _ in l do
				n += 1
			end
			U.text(
				body,
				"Your equipped powers fight at your side. Each one gives you three moves: a strike, a special and an ultimate. Echo fighters fill empty places, and nothing you own is ever lost.",
				{ size = 16, color = T.soft, wrap = true, align = "Center", w = UDim2.new(1, 0, 0, 44) }
			)
			local row = U.box(body, { size = O(ui.w, ui.h - 126), pos = O(0, 54) })
			U.list(row, "x", 14, "center")
			local slots = S.abilitySlots()
			local cw = math.min(330, math.floor((ui.w - (slots - 1) * 14) / slots))
			for i = 1, slots do
				local e = l[i]
				local b = U.box(row, { size = UDim2.new(0, cw, 1, 0), color = T.card, corner = 18, order = i })
				if e then
					local pic = ui.h < 430 and 62 or 110
					C.Preview.power(U.box(b, { size = O(pic, pic), pos = O(cw / 2 - pic / 2, 6) }), e.power.id, e.inst.v, { spin = true })
					U.text(b, e.power.name, { size = 17, weight = "heavy", align = "Center", pos = O(0, pic + 6) })
					local f = U.scroll(b, { size = UDim2.new(1, -20, 1, -86 - pic), pos = O(10, pic + 32), name = "Moves" })
					U.list(f, "y", 6)
					for k = 1, 3 do
						local m = Combat.move(e.power.id, k)
						local r = U.box(f, { size = UDim2.new(1, 0, 0, 0), auto = "Y", order = k })
						U.list(r, "y", 0)
						U.text(r, m.name, { size = 15, weight = "heavy", color = k == 3 and T.gold or T.cyan, order = 1 })
						U.text(r, m.text, { size = 14, color = T.soft, wrap = true, order = 2, w = UDim2.new(1, 0, 0, 18) })
					end
					U.button(b, {
						label = "Change",
						size = UDim2.new(1, -20, 0, 42),
						pos = UDim2.new(0, 10, 1, -50),
						textSize = 15,
						onClick = function() C.App.open("Powers", { select = e.uid }) end,
					})
				else
					U.icon(b, "plus", 44, T.line, { pos = UDim2.new(0.5, 0, 0.36, 0), anchor = Vector2.new(0.5, 0.5) })
					U.text(b, "Empty slot", { size = 16, color = T.muted, align = "Center", pos = UDim2.new(0, 0, 0.5, 0) })
					U.button(b, {
						label = "Choose a power",
						size = UDim2.new(1, -20, 0, 42),
						pos = UDim2.new(0, 10, 1, -50),
						textSize = 15,
						onClick = function() C.App.open("Powers") end,
					})
				end
			end
			U.button(body, {
				label = n > 0 and "Enter the ring" or "Equip a power first",
				icon = "arena",
				style = "primary",
				size = O(300, 56),
				pos = UDim2.new(0.5, 0, 1, 0),
				anchor = Vector2.new(0.5, 1),
				name = "Join",
				disabled = n == 0 and "Capture a power, place it on your island, then equip it" or nil,
				onClick = function()
					C.App.close()
					C.Arena.join()
				end,
			})
		end,
	}
end
