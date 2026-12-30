--!nonstrict
local Shared = game:GetService("ReplicatedStorage").Shared
local Dimensions = require(Shared.Data.DimensionDatabase)
local Events = require(Shared.Data.EventDatabase)
local Powers = require(Shared.Data.Powers)
return function(C: any): any
	local U, T, S, Net = C.U, C.U.T, C.State, C.Net
	local O = UDim2.fromOffset
	return {
		title = "Travel",
		icon = "travel",
		watch = { "dims", "credits", "atlas" },
		render = function(body: any, ui: any, arg: any)
			local here = S.dim()
			ui.sel = ui.sel or arg or (here ~= "Arena" and here) or "Nexus"
			local lw = math.floor(ui.w * 0.42)
			local list = U.scroll(body, { size = O(lw, ui.h), name = "Places" })
			U.list(list, "y", 8)
			for i, d in Dimensions.list do
				if d.id ~= "Arena" then
					local open_ = S.data.dims[d.id] or d.id == "Nexus"
					local b = U.button(list, {
						size = UDim2.new(1, 0, 0, 66),
						order = i,
						color = d.id == ui.sel and T.raised or T.card,
						stroke = d.id == ui.sel and T.cyan or nil,
						name = d.id,
						onClick = function()
							ui.sel = d.id
							ui.refresh()
						end,
					})
					local sw = U.box(b, { size = O(50, 50), pos = O(8, 8), color = d.look.bottom, corner = 12 })
					U.gradient(sw, d.look.top, d.look.bottom, 90)
					if not open_ then
						U.icon(sw, "lock", 24, T.white, { pos = UDim2.fromScale(0.5, 0.5), anchor = Vector2.new(0.5, 0.5), cut = T.ink })
					end
					U.text(
						b,
						d.name,
						{ size = 17, weight = "heavy", pos = O(70, 10), w = UDim2.new(1, -76, 0, 24), color = open_ and T.white or T.soft }
					)
					U.text(
						b,
						d.id == here and "You are here" or open_ and d.subtitle or `Discover {d.discoveries} powers`,
						{ size = 14, color = d.id == here and T.cyan or T.muted, pos = O(70, 35), w = UDim2.new(1, -76, 0, 20) }
					)
				end
			end
			local a = U.button(
				list,
				{ size = UDim2.new(1, 0, 0, 66), order = 90, color = T.card, name = "Arena", onClick = function() C.App.open("Arena") end }
			)
			U.icon(a, "arena", 32, T.bad, { pos = O(17, 17) })
			U.text(a, "Resonance Arena", { size = 17, weight = "heavy", pos = O(70, 10), w = UDim2.new(1, -76, 0, 24) })
			U.text(a, "Duel other hunters with your powers", { size = 14, color = T.muted, pos = O(70, 35), w = UDim2.new(1, -76, 0, 20) })
			local d = Dimensions.byId[ui.sel]
			local open_ = S.data.dims[d.id] or d.id == "Nexus"
			local dw = ui.w - lw - 18
			local f = U.scroll(body, { size = O(dw, ui.h - 64), pos = O(lw + 18, 0), name = "Detail" })
			U.list(f, "y", 9)
			local sky = U.box(f, { size = UDim2.new(1, 0, 0, 132), color = d.look.bottom, corner = 18, order = 1 })
			U.gradient(sky, d.look.top, d.look.bottom, 90)
			U.text(
				sky,
				d.name,
				{ size = 28, weight = "heavy", shadow = true, align = "Center", pos = O(0, 36), w = UDim2.new(1, 0, 0, 38) }
			)
			U.text(
				sky,
				d.subtitle,
				{ size = 16, weight = "bold", shadow = true, align = "Center", pos = O(0, 74), w = UDim2.new(1, 0, 0, 24) }
			)
			if d.mechanicText then
				local m = U.box(f, { size = UDim2.new(1, 0, 0, 0), auto = "Y", color = T.card, corner = 12, order = 2 })
				U.pad(m, 14, 10)
				U.list(m, "y", 2)
				U.text(m, "Use the place", { size = 15, weight = "heavy", color = T.cyan, order = 1 })
				U.text(m, d.mechanicText, { size = 15, wrap = true, order = 2, w = UDim2.new(1, 0, 0, 20) })
			end
			local total, found = 0, 0
			for _, p in Powers.list do
				if table.find(p.dims, d.id) then
					total += 1
					if S.data.atlas[p.id] then
						found += 1
					end
				end
			end
			if total > 0 then
				U.text(f, `Powers found here: {found} of {total}`, { size = 16, weight = "bold", order = 3 })
				U.bar(f, found / total, T.gold, { order = 4 })
			end
			if d.id == "Nexus" then
				U.text(
					f,
					"Your Sanctuary, every shop, the engine plaza and the other hunters.",
					{ size = 16, color = T.soft, wrap = true, order = 3, w = UDim2.new(1, 0, 0, 20) }
				)
			end
			local e = C.World.event
			if e.active and table.find(Events.byId[e.id].dims, d.id) then
				U.text(
					f,
					`Right now: {Events.byId[e.id].name}. {Events.byId[e.id].text}`,
					{ size = 15, weight = "bold", color = T.purple, wrap = true, order = 6, w = UDim2.new(1, 0, 0, 20) }
				)
			end
			local acts = U.box(body, { size = O(dw, 54), pos = O(lw + 18, ui.h - 54) })
			U.list(acts, "x", 10, "right")
			if here == d.id then
				U.button(acts, {
					label = "Back to the landing",
					icon = "travel",
					size = O(dw, 54),
					onClick = function()
						C.App.close()
						C.World.travel(d.id)
					end,
				})
			elseif open_ then
				U.button(acts, {
					label = "Go there",
					icon = "travel",
					style = "primary",
					size = O(dw, 54),
					name = "Go",
					onClick = function()
						C.App.close()
						C.World.travel(d.id)
					end,
				})
			else
				local prev = Dimensions.list[d.order - 1]
				local why = prev and not S.data.dims[prev.id] and `Open {prev.name} first`
					or S.unique() < d.discoveries and `Discover {d.discoveries} different powers first. You have {S.unique()}.`
					or nil
				if why then
					U.button(acts, { label = why, style = "flat", size = O(dw, 54), textSize = 15, disabled = why })
				else
					U.buy(acts, "Open the gate", { credits = d.cost }, {
						size = O(dw, 54),
						name = "Unlock",
						onClick = function()
							if Net.act("UnlockDimension", d.id).ok then C.Audio.play("victory") end
						end,
					})
				end
			end
		end,
	}
end
