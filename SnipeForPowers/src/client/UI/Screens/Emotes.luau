--!nonstrict
local Items = require(game:GetService("ReplicatedStorage").Shared.Data.ShopDatabase)
return function(C: any): any
	local U, T, S = C.U, C.U.T, C.State
	return {
		title = "Emotes",
		icon = "emote",
		watch = { "owned" },
		render = function(body: any, ui: any)
			local f = U.scroll(body)
			local cw = math.floor((ui.w - 38) / 3)
			U.grid(f, cw, 96, 10)
			for i, it in Items.items do
				if it.kind == "emote" then
					local own = S.data.owned[it.id]
					local b = U.button(f, {
						size = UDim2.fromOffset(cw, 96),
						order = i,
						color = T.card,
						name = it.id,
						onClick = function()
							if own then
								C.App.close()
								C.Net.act("Emote", it.id)
							else
								C.App.open("Shop", "Boutique")
							end
						end,
					})
					U.icon(
						b,
						own and "emote" or "lock",
						30,
						own and T.gold or T.muted,
						{ pos = UDim2.new(0.5, 0, 0, 14), anchor = Vector2.new(0.5, 0) }
					)
					U.text(b, it.name, { size = 16, weight = "heavy", align = "Center", pos = UDim2.fromOffset(0, 50) })
					U.text(
						b,
						own and "" or "At the Boutique",
						{ size = 13, color = T.muted, align = "Center", pos = UDim2.fromOffset(0, 70) }
					)
				end
			end
		end,
	}
end
