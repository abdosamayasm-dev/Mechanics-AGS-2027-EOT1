--!nonstrict
local Players = game:GetService("Players")
return function(C: any): any
	local U, T, S, Net = C.U, C.U.T, C.State, C.Net
	local O = UDim2.fromOffset
	return {
		title = "Hunters",
		icon = "players",
		watch = {},
		render = function(body: any, ui: any)
			if not ui.hooked then
				ui.hooked = true
				Players.PlayerAdded:Connect(function()
					if C.App.openId == "Players" then C.App.refresh() end
				end)
				Players.PlayerRemoving:Connect(function()
					task.defer(function()
						if C.App.openId == "Players" then C.App.refresh() end
					end)
				end)
			end
			local others = {}
			for _, p in Players:GetPlayers() do
				if p ~= S.me then table.insert(others, p) end
			end
			if #others == 0 then
				U.empty(
					body,
					"You have the place to yourself",
					"When other hunters join, you can look at their profiles and visit their islands here.",
					{ icon = "players" }
				)
				return
			end
			local f = U.scroll(body)
			U.list(f, "y", 8)
			for i, p in others do
				local b = U.box(f, { size = UDim2.new(1, 0, 0, 66), color = T.card, corner = 14, order = i, name = p.Name })
				U.icon(b, "profile", 30, T.cyan, { pos = O(16, 18) })
				U.text(b, p.DisplayName, { size = 18, weight = "heavy", pos = O(60, 0), w = UDim2.new(1, -370, 1, 0) })
				U.button(b, {
					label = "Profile",
					size = O(130, 46),
					pos = UDim2.new(1, -166, 0.5, 0),
					anchor = Vector2.new(1, 0.5),
					onClick = function() C.App.open("Profile", p.UserId) end,
				})
				U.button(b, {
					label = "Visit",
					icon = "sanctuary",
					style = "primary",
					size = O(146, 46),
					pos = UDim2.new(1, -10, 0.5, 0),
					anchor = Vector2.new(1, 0.5),
					onClick = function()
						if Net.act("Visit", p.UserId).ok then C.App.close() end
					end,
				})
			end
		end,
	}
end
