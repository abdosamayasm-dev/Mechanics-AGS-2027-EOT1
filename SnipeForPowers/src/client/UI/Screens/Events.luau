--!nonstrict
local Shared = game:GetService("ReplicatedStorage").Shared
local Events = require(Shared.Data.EventDatabase)
local Encounters = require(Shared.Data.EncounterDatabase)
local Dimensions = require(Shared.Data.DimensionDatabase)
return function(C: any): any
	local U, T, S, Net = C.U, C.U.T, C.State, C.Net
	local O = UDim2.fromOffset
	local function places(d: any): string
		local out = {}
		for _, id in d.dims do
			table.insert(out, Dimensions.byId[id].name)
		end
		return table.concat(out, ", ")
	end
	return {
		title = "Events",
		icon = "events",
		watch = { "dims", "eventTokens" },
		render = function(body: any, ui: any, arg: any)
			local lw = math.floor((ui.w - 18) / 2)
			local e = C.World.event
			local left = U.scroll(body, { size = O(lw, ui.h), name = "World" })
			U.list(left, "y", 9)
			U.text(left, "World events", { size = 18, weight = "heavy", color = T.soft, order = 0 })
			local now = e.active and Events.byId[e.id] or nil
			local nxt = not now and e.nextId and Events.byId[e.nextId] or nil
			local b = U.box(left, { size = UDim2.new(1, 0, 0, 0), auto = "Y", color = T.card, corner = 16, order = 1 })
			U.pad(b, 16, 13)
			U.list(b, "y", 5)
			U.stroke(b, (now or nxt or { color = T.line }).color, 1.5)
			if now or nxt then
				local d = now or nxt
				U.text(b, now and "Happening now" or "Next", { size = 14, weight = "bold", color = T.muted, order = 1 })
				U.text(b, d.name, { size = 23, weight = "heavy", color = d.color, order = 2 })
				U.text(b, d.text, { size = 15, wrap = true, order = 3, w = UDim2.new(1, 0, 0, 20) })
				U.text(b, places(d), { size = 14, color = T.soft, wrap = true, order = 4, w = UDim2.new(1, 0, 0, 18) })
				if now then U.bar(b, e.progress / math.max(1, e.goal), d.color, { order = 5 }) end
				local t = U.text(b, "", { size = 16, weight = "heavy", color = T.gold, order = 6 })
				task.spawn(function()
					while t.Parent do
						local l = math.max(0, (now and e.endsAt or e.nextAt or 0) - workspace:GetServerTimeNow())
						t.Text = now and `{math.floor(e.progress)} of {e.goal} together.  {U.Format.time(l)} left`
							or l > 0 and `Starts in {U.Format.time(l)}`
							or "Any moment now"
						task.wait(0.5)
					end
				end)
				if now then
					local go
					for _, id in d.dims do
						if S.data.dims[id] or id == "Nexus" then go = id end
					end
					if table.find(d.dims, S.dim()) then
						U.text(b, "You are in the right place.", { size = 15, weight = "bold", color = T.good, order = 7 })
					elseif go then
						U.button(b, {
							label = "Go there",
							icon = "travel",
							style = "primary",
							size = UDim2.new(1, 0, 0, 48),
							order = 7,
							onClick = function()
								C.App.close()
								C.World.travel(go)
							end,
						})
					else
						U.text(b, "You have not opened any of these places yet.", { size = 15, color = T.muted, order = 7 })
					end
				end
			else
				U.text(b, "The sky is quiet. Something will come.", { size = 16, order = 1 })
			end
			U.button(left, {
				label = "Event Merchant",
				icon = "eventTokens",
				size = UDim2.new(1, 0, 0, 50),
				order = 2,
				onClick = function() C.App.open("Shop", "EventMerchant") end,
			})
			for i, d in Events.list do
				if d ~= now and d ~= nxt then
					local r = U.box(left, { size = UDim2.new(1, 0, 0, 56), auto = "Y", color = T.card, corner = 12, order = 10 + i })
					U.pad(r, 0, 5)
					U.text(r, d.name, { size = 15, weight = "heavy", color = d.color, pos = O(14, 2), w = UDim2.new(1, -20, 0, 20) })
					U.text(r, places(d), { size = 13, color = T.muted, wrap = true, pos = O(14, 24), w = UDim2.new(1, -20, 0, 18) })
				end
			end
			local right = U.scroll(body, { size = O(lw, ui.h), pos = O(lw + 18, 0), name = "Great" })
			U.list(right, "y", 9)
			U.text(right, "Great entities", { size = 18, weight = "heavy", color = T.soft, order = 0 })
			U.text(right, "Calm them together. Everyone who helps is rewarded.", { size = 15, color = T.muted, order = 1, wrap = true })
			for i, x in Encounters.list do
				local open_, here = S.data.dims[x.dim], S.dim() == x.dim
				local c = U.box(right, {
					size = UDim2.new(1, 0, 0, 0),
					auto = "Y",
					color = arg == x.id and T.raised or T.card,
					corner = 16,
					order = arg == x.id and 2 or 2 + i,
					name = x.id,
				})
				U.pad(c, 16, 12)
				U.list(c, "y", 5)
				if arg == x.id then U.stroke(c, x.color, 2) end
				U.text(c, x.name, { size = 19, weight = "heavy", color = x.color, order = 1 })
				U.text(c, x.text, { size = 15, wrap = true, order = 2, w = UDim2.new(1, 0, 0, 20) })
				U.text(c, Dimensions.byId[x.dim].name, { size = 14, color = T.muted, order = 3 })
				U.cost(c, x.reward, { order = 4, plus = true })
				local info = C.Bosses.info()
				if info and info.def.id == x.id then
					U.text(c, "It is awake right now!", { size = 16, weight = "heavy", color = T.gold, order = 5 })
				elseif here then
					U.button(c, {
						label = "Begin",
						style = "primary",
						size = UDim2.new(1, 0, 0, 48),
						order = 5,
						name = "Begin",
						onClick = function()
							if Net.act("StartEncounter", x.id).ok then C.App.close() end
						end,
					})
				elseif open_ then
					U.button(c, {
						label = "Go there",
						icon = "travel",
						size = UDim2.new(1, 0, 0, 48),
						order = 5,
						onClick = function()
							C.App.close()
							C.World.travel(x.dim)
						end,
					})
				else
					U.button(c, {
						label = `Open {Dimensions.byId[x.dim].name} first`,
						style = "flat",
						size = UDim2.new(1, 0, 0, 48),
						order = 5,
						textSize = 15,
						onClick = function() C.App.open("Travel", x.dim) end,
					})
				end
			end
		end,
	}
end
