--!nonstrict
-- Choose which slot a power is equipped in. The same loadout is used for hunting abilities and in the Arena.
local Shared = game:GetService("ReplicatedStorage").Shared
local Powers = require(Shared.Data.Powers)
return function(C: any): any
	local U, T, S = C.U, C.U.T, C.State
	local O = UDim2.fromOffset
	return {
		title = "Choose a slot",
		icon = "ability",
		watch = { "powers" },
		render = function(body: any, ui: any, uid: string)
			local inst = S.data.powers[uid]
			if not inst then
				C.App.back()
				return
			end
			local p = Powers.byId[inst.id]
			U.text(
				body,
				C.App.design.Y < 480 and `Pick a slot for {p.name}.`
					or `{p.name} can join your team. Your equipped powers give you hunting abilities, and three moves each in the Arena.`,
				{ size = 17, color = T.soft, wrap = true, align = "Center", w = UDim2.new(1, 0, 0, C.App.design.Y < 480 and 22 or 44) }
			)
			local row = U.box(
				body,
				{
					size = UDim2.new(1, 0, 0, 280),
					pos = UDim2.new(0, 0, 0.5, C.App.design.Y < 480 and 12 or 0),
					anchor = Vector2.new(0, 0.5),
				}
			)
			U.list(row, "x", 14, "center")
			local l = S.loadout()
			for i = 1, S.abilitySlots() do
				local e = l[i]
				local f = U.box(row, { size = O(200, 270), color = T.card, corner = 18, order = i })
				U.text(f, "Slot " .. i, { size = 16, weight = "heavy", color = T.muted, align = "Center", pos = O(0, 10) })
				local pic = U.box(
					f,
					{ size = O(130, 130), pos = UDim2.new(0.5, 0, 0, 38), anchor = Vector2.new(0.5, 0), color = T.raised, corner = 65 }
				)
				if e then
					C.Preview.power(pic, e.power.id, e.inst.v, {})
				else
					U.icon(pic, "plus", 40, T.line, { pos = UDim2.fromScale(0.5, 0.5), anchor = Vector2.new(0.5, 0.5), cut = T.raised })
				end
				U.text(
					f,
					e and e.power.name or "Empty",
					{ size = 16, weight = "bold", align = "Center", pos = O(6, 176), w = UDim2.new(1, -12, 0, 22) }
				)
				U.button(f, {
					label = e and "Swap" or "Equip here",
					style = "primary",
					size = UDim2.new(1, -28, 0, 46),
					pos = UDim2.new(0, 14, 1, -58),
					name = "Slot" .. i,
					onClick = function()
						if C.Net.act("EquipAbility", uid, i).ok then
							C.Audio.play("place")
							C.Toast.show(`{p.name} is ready. Ability: {p.ability.name}`, "good")
							C.App.back()
						end
					end,
				})
			end
		end,
	}
end
