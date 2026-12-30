--!nonstrict
-- Rotating world events with shared goals and contribution-based rewards.
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Events = require(Shared.Data.EventDatabase)
local Dimensions = require(Shared.Data.DimensionDatabase)
local GameConfig = require(Shared.Config.GameConfig)

local E = {}
local ctx: any
local Data: any
E.active = nil :: any
E.nextAt = 0
E.nextId = nil :: string?
local bag: { string } = {}
local rng = Random.new()

local function draw(): string
	if #bag == 0 then
		for _, e in Events.list do
			table.insert(bag, e.id)
		end
	end
	return table.remove(bag, rng:NextInteger(1, #bag)) :: string
end
function E.state(): any
	local a = E.active
	if not a then return { active = false, nextAt = E.nextAt, nextId = E.nextId } end
	return {
		active = true,
		id = a.def.id,
		endsAt = a.endsAt,
		progress = a.progress,
		goal = a.goal,
		fragments = a.fragments,
		nextAt = E.nextAt,
	}
end
function E.sync(player: Player) ctx.ValidationService.push(player, "EventState", E.state()) end
local function broadcast() ctx.ValidationService.pushAll("EventState", E.state()) end

function E.spawnFor(dim: string): any?
	local a = E.active
	if not a or not table.find(a.def.dims, dim) or a.def.spawn.count == 0 then return nil end
	local s = a.def.spawn
	return { id = a.def.id, families = s.families, luck = s.luck, count = s.count, capture = s.capture, behavior = s.behavior }
end
function E.begin(id: string)
	if E.active then E.finish() end
	local def = Events.byId[id]
	local now = workspace:GetServerTimeNow()
	local players = math.max(1, #Players:GetPlayers())
	E.active = {
		def = def,
		endsAt = now + GameConfig.EventLength,
		progress = 0,
		goal = def.goal.fixed and def.goal.per or math.floor(def.goal.per * (1 + (players - 1) * 0.6)),
		by = {},
		lamps = {},
	}
	E.nextAt = now + GameConfig.EventLength + GameConfig.EventGap
	if def.extra.fragments then
		local list = {}
		for _, dim in def.dims do
			local c = Dimensions.byId[dim]
			for i = 1, 14 do
				local a, r = rng:NextNumber() * math.pi * 2, rng:NextNumber(15, 60)
				-- fragments fall around the arrival terrace, always on flat reachable ground
				table.insert(list, {
					id = dim .. i,
					dim = dim,
					pos = c.center + Vector3.new(math.cos(a) * r * 0.8, c.landing.Y - 1, 92 + math.sin(a) * r * 0.45),
				})
			end
		end
		E.active.fragments = list
	end
	if def.extra.island then
		local template = ServerStorage:FindFirstChild("WanderingIsland")
		if template then
			local m = template:Clone()
			m.Parent = workspace.World
			E.active.model = m
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") and p:GetAttribute("NodeKind") then ctx.CaptureService.addNode(p) end
			end
		end
	end
	broadcast()
end
function E.contribute(player: Player, n: number)
	local a = E.active
	if not a then return end
	a.by[player] = (a.by[player] or 0) + math.max(n, 0.25)
	if n > 0 then
		a.progress = math.min(a.goal, a.progress + n)
		broadcast()
		if a.progress >= a.goal then E.finish() end
	end
end
function E.onCapture(player: Player, e: any)
	local a = E.active
	if not a or not table.find(a.def.dims, e.dim) then return end
	if a.def.goal.kind == "capture" or a.def.goal.kind == "real" and e.event == a.def.id then E.contribute(player, 1) end
end
function E.nodeShot(player: Player, node: any)
	local a = E.active
	if not a then return end
	if node.kind == "lamp" and a.def.goal.kind == "lamp" then
		if a.lamps[node.step] then return end
		a.lamps[node.step] = true
		if node.part then
			node.part.Material = Enum.Material.Neon
			node.part.Color = Color3.fromRGB(255, 226, 122)
		end
		E.contribute(player, 1)
	elseif node.kind == "engine" and a.def.goal.kind == "engine" then
		E.contribute(player, 1) -- one shot, one unit: a beginner's rifle counts exactly as much as the best one
	end
end
function E.finish()
	local a = E.active
	if not a then return end
	E.active = nil
	if a.model then a.model:Destroy() end
	local success = a.progress >= a.goal
	for player, n in a.by do
		local d = Data.get(player)
		if d and n >= 0.5 then
			local tier = n >= a.goal * 0.35 and 3 or n >= a.goal * 0.12 and 2 or 1
			local reward = {
				eventTokens = (success and 10 or 4) + tier * 3,
				credits = math.floor(ctx.QuestService.dailyScale(d) * (success and 0.5 or 0.2) * (0.6 + tier * 0.2)),
				shards = success and tier + 1 or 0,
			}
			ctx.EconomyService.grant(player, reward, success and a.def.name .. " complete" or a.def.name .. " faded")
			Data.stat(player, "events")
			ctx.QuestService.signal(player, "event", { id = a.def.id })
		end
	end
	broadcast()
end
function E.tick()
	local now = workspace:GetServerTimeNow()
	local a = E.active
	if a then
		if now >= a.endsAt then
			E.finish()
			return
		end
		if a.fragments then
			for _, player in Players:GetPlayers() do
				local root = ctx.DimensionService.root(player)
				if root then
					for i = #a.fragments, 1, -1 do
						local f = a.fragments[i]
						if (f.pos - root.Position).Magnitude < 7 then
							table.remove(a.fragments, i)
							local d = Data.get(player)
							if d then
								ctx.EconomyService.grant(
									player,
									{ credits = math.floor(ctx.QuestService.dailyScale(d) * 0.05), shards = 1 }
								)
							end
							E.contribute(player, 1)
							if not E.active then return end
						end
					end
				end
			end
		end
	elseif GameConfig.Flags.WorldEvents and now >= E.nextAt and #Players:GetPlayers() > 0 then
		E.begin(E.nextId or draw())
		E.nextId = draw()
	end
end
function E.init(c: any)
	ctx, Data = c, c.PlayerDataService
	E.nextAt = workspace:GetServerTimeNow() + GameConfig.FirstEventDelay
	E.nextId = draw()
end
function E.start()
	task.spawn(function()
		while true do
			task.wait(0.5)
			local ok, err = pcall(E.tick)
			if not ok then warn("[SnipeForPowers] event tick: " .. tostring(err)) end
		end
	end)
end
return E
