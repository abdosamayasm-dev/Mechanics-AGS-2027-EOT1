--!nonstrict
-- Leaderboard walls and the event screen in the Nexus.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Events = require(ReplicatedStorage.Shared.Data.EventDatabase)
local B = {}
local C: any
B.data = nil :: any
local function surface(part: any): any
	local old = part:FindFirstChild("Screen")
	if old then
		old:ClearAllChildren()
		return old
	end
	local g = Instance.new("SurfaceGui")
	g.Name, g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.MaxDistance =
		"Screen", Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40, 0, 220
	g.Parent = part
	return g
end
function B.draw()
	local U, T = C.U, C.U.T
	local function face(name: string)
		for _, p in CollectionService:GetTagged("Board") do
			if p:GetAttribute("Board") == name and B.data then
				local g = surface(p)
				local title = name
				for _, b in B.data.boards do
					if b.id == name then title = b.name end
				end
				local f = U.box(g, { color = T.panel })
				U.pad(f, 24, 20)
				U.list(f, "y", 6)
				U.text(f, title, { size = 40, weight = "heavy", color = T.gold, align = "Center", order = 0 })
				local rows = B.data.rows[name] or {}
				if #rows == 0 then
					U.text(f, "Nobody yet. Be the first!", { size = 28, color = T.soft, align = "Center", order = 1, wrap = true })
				end
				for i, r in rows do
					local line = U.box(f, { size = UDim2.new(1, 0, 0, 40), color = i <= 3 and T.raised or T.card, corner = 10, order = i })
					U.text(
						line,
						`{i}.  {r.name}`,
						{ size = 26, weight = "bold", w = UDim2.new(0.72, 0, 1, 0), pos = UDim2.fromOffset(12, 0) }
					)
					U.text(
						line,
						U.Format.num(r.value),
						{ size = 26, weight = "heavy", color = T.cyan, align = "Right", w = UDim2.new(1, -14, 1, 0) }
					)
				end
			end
		end
	end
	for _, id in { "unique", "longest", "crits", "recipes", "coop", "arenaWins" } do
		face(id)
	end
end
function B.event()
	local U, T = C.U, C.U.T
	local e = C.World.event
	for _, p in CollectionService:GetTagged("EventBoard") do
		local g = surface(p)
		local f = U.box(g, { color = T.panel })
		U.pad(f, 26, 20)
		U.list(f, "y", 8, "center", "middle")
		local d = e.active and Events.byId[e.id] or e.nextId and Events.byId[e.nextId]
		U.text(
			f,
			e.active and "Happening now" or "Next world event",
			{ size = 26, weight = "bold", color = T.soft, align = "Center", order = 1 }
		)
		if d then
			U.text(f, d.name, { size = 52, weight = "heavy", color = d.color, align = "Center", order = 2 })
			U.text(f, d.text, { size = 26, color = T.white, align = "Center", wrap = true, order = 3 })
			local left = (e.active and e.endsAt or e.nextAt or 0) - workspace:GetServerTimeNow()
			U.text(
				f,
				e.active and `{math.floor(e.progress)} / {e.goal}` or left > 0 and "In " .. U.Format.time(left) or "Any moment now",
				{ size = 34, weight = "heavy", color = T.gold, align = "Center", order = 4 }
			)
		end
	end
end
function B.refresh()
	local res = C.Net.call("GetLeaderboards")
	if res.ok then
		B.data = res
		B.draw()
	end
	return res
end
function B.init(c: any)
	C = c
	CollectionService:GetInstanceAddedSignal("Board"):Connect(function() task.defer(B.draw) end)
	CollectionService:GetInstanceAddedSignal("EventBoard"):Connect(function() task.defer(B.event) end)
end
function B.start()
	task.spawn(function()
		while true do
			B.refresh()
			task.wait(120)
		end
	end)
	task.spawn(function()
		while true do
			if C.State.dim() == "Nexus" then B.event() end
			task.wait(2)
		end
	end)
end
return B
