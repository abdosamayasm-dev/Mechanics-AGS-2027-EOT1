--!nonstrict
-- Travel, unlocking, safe recovery, secrets and moving platforms.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Dimensions = require(Shared.Data.DimensionDatabase)
local Secrets = require(Shared.Data.SecretDatabase)
local GameConfig = require(Shared.Config.GameConfig)

local D = {}
local ctx: any
local Data: any
local current: { [Player]: string } = {}

function D.of(player: Player): string return current[player] or "Nexus" end
function D.players(dim: string): { Player }
	local out = {}
	for p, d in current do
		if d == dim then table.insert(out, p) end
	end
	return out
end
function D.root(player: Player): BasePart?
	local c = player.Character
	return c and c:FindFirstChild("HumanoidRootPart") :: any
end
local function setDim(player: Player, dim: string)
	if current[player] == dim then return end
	current[player] = dim
	player:SetAttribute("Dimension", dim)
	if dim ~= "Nexus" then ctx.WeaponService.endTrial(player) end
	ctx.SpawnService.entered(player, dim)
	ctx.EncounterService.entered(player, dim)
	if dim ~= "Nexus" and dim ~= "Arena" then
		local d = Data.get(player)
		if d then ctx.QuestService.signal(player, "visit", { dim = dim }) end
	end
end
D.setDim = setDim
function D.sync(player: Player)
	local dim = D.of(player)
	ctx.SpawnService.entered(player, dim)
	ctx.EventService.sync(player)
	ctx.EncounterService.entered(player, dim)
	ctx.ArenaService.sync(player)
end

function D.teleport(player: Player, cf: CFrame?, dim: string): any
	local root = D.root(player)
	if not cf or not root then return "You need to be on your feet to travel" end
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return "You need to be on your feet to travel" end
	task.spawn(function()
		pcall(function() player:RequestStreamAroundAsync(cf.Position, 4) end)
	end)
	root.AssemblyLinearVelocity = Vector3.zero
	hum.Parent:PivotTo(cf)
	ctx.runtime[player].safe = cf
	setDim(player, dim)
	ctx.ValidationService.push(player, "Teleported", dim)
	return { ok = true, dim = dim }
end
function D.landing(dim: string): CFrame
	local d = Dimensions.byId[dim]
	local p = d.center + d.landing
	return CFrame.lookAt(p, Vector3.new(d.center.X, p.Y, d.center.Z))
end

function D.rangeCFrame(): CFrame
	local pad = CollectionService:GetTagged("RangePad")[1]
	return pad and pad.CFrame * CFrame.new(0, 4, 0) or D.landing("Nexus")
end

function D.playerAdded(player: Player)
	current[player] = "Nexus"
	player:SetAttribute("Dimension", "Nexus")
	local function spawned(char: any)
		task.spawn(function()
			local root = char:WaitForChild("HumanoidRootPart", 10)
			if not root or not current[player] then return end
			task.wait()
			local dim = D.of(player)
			char:PivotTo(D.landing(dim))
			ctx.runtime[player].safe = D.landing(dim)
		end)
	end
	player.CharacterAdded:Connect(spawned)
	if player.Character then spawned(player.Character) end
end
function D.playerRemoving(player: Player) current[player] = nil end

------------------------------------------------------------------ secrets
local secretParts: { [string]: { any } } = {}
function D.foundSecret(player: Player, id: string)
	local d, s = Data.get(player), Secrets.byId[id]
	if not d or not s or d.secrets[id] then return end
	d.secrets[id] = true
	Data.dirty(player, "secrets")
	Data.stat(player, "secrets")
	ctx.EconomyService.grant(player, s.reward)
	ctx.ValidationService.push(player, "Celebrate", { kind = "secret", title = s.name, reward = s.reward, unlocks = s.unlocks })
	ctx.QuestService.signal(player, "secret", { id = id, dim = s.dim })
end
-- a "node" or "order" secret was shot
function D.secretNode(player: Player, id: string, step: number)
	local s = Secrets.byId[id]
	local d = Data.get(player)
	if not s or d.secrets[id] then return end
	if s.kind == "node" then
		D.foundSecret(player, id)
		return
	end
	if s.kind ~= "order" then return end
	local at = d.trail[id] or 0
	if step == at + 1 then
		d.trail[id] = step
		if step >= s.steps then
			D.foundSecret(player, id)
		else
			ctx.ValidationService.notify(player, `{s.name}: {step}/{s.steps}`, "good")
		end
	else
		d.trail[id] = step == 1 and 1 or 0
		ctx.ValidationService.notify(player, "It rings hollow. Start again.", "info")
	end
	Data.dirty(player, "trail")
end

function D.tick()
	for _, player in Players:GetPlayers() do
		local root, d, rt = D.root(player), Data.get(player), ctx.runtime[player]
		if root and d and rt then
			local pos = root.Position
			local def = Dimensions.byId[D.of(player)]
			local here = Dimensions.at(pos)
			if pos.Y < def.center.Y - GameConfig.VoidDepth or not here then
				root.AssemblyLinearVelocity = Vector3.zero
				player.Character:PivotTo(rt.safe or D.landing(def.id))
				ctx.ValidationService.notify(player, "Orbit caught you!", "info")
			else
				if here.id ~= def.id and d.dims[here.id] then setDim(player, here.id) end
				for _, part in secretParts[here.id] or {} do
					local id = part:GetAttribute("SecretId")
					local s = Secrets.byId[id]
					if s and not d.secrets[id] and (part.CFrame.Position - pos).Magnitude < (part:GetAttribute("Radius") or 10) then
						if s.kind == "touch" then
							D.foundSecret(player, id)
						elseif s.kind == "trail" then
							local step = part:GetAttribute("Step")
							if step == (d.trail[id] or 0) + 1 then
								d.trail[id] = step
								Data.dirty(player, "trail")
								if step >= s.steps then D.foundSecret(player, id) end
							end
						end
					end
				end
			end
		end
	end
end
-- true when the hunter is standing on a tagged moving platform
function D.onPlatform(player: Player): boolean
	local root = D.root(player)
	if not root then return false end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character :: any }
	local hit = workspace:Raycast(root.Position, Vector3.new(0, -9, 0), params)
	return hit ~= nil and CollectionService:HasTag(hit.Instance, "MovingPlatform")
end

function D.init(c: any)
	ctx, Data = c, c.PlayerDataService
	local on = c.ValidationService.on
	on("UnlockDimension", function(player, id)
		local d, def = Data.get(player), Dimensions.byId[id]
		if not def then return "Unknown dimension" end
		if d.dims[id] then return "Already open" end
		local prev = Dimensions.list[def.order - 1]
		if prev and not d.dims[prev.id] then return `Open {prev.name} first` end
		if Data.unique(d) < def.discoveries then return `Discover {def.discoveries} different powers first` end
		if not ctx.EconomyService.charge(player, { credits = def.cost }) then return "Not enough Credits" end
		d.dims[id] = true
		Data.dirty(player, "dims")
		ctx.ValidationService.push(player, "Celebrate", { kind = "dimension", title = def.name, sub = def.subtitle })
		return true
	end)
	on("Travel", function(player, id)
		local d, def = Data.get(player), Dimensions.byId[id]
		if not def then return "Unknown destination" end
		if not d.dims[id] then return "That gate is still closed" end
		if ctx.ArenaService.inMatch(player) then ctx.ArenaService.leave(player) end
		return D.teleport(player, D.landing(id), id)
	end)
	on("Home", function(player)
		if ctx.ArenaService.inMatch(player) then ctx.ArenaService.leave(player) end
		return D.teleport(player, ctx.SanctuaryService.teleportPoint(player) or D.landing("Nexus"), "Nexus")
	end)
end
function D.start()
	for _, part in CollectionService:GetTagged("Secret") do
		local s = Secrets.byId[part:GetAttribute("SecretId")]
		if s and (s.kind == "touch" or s.kind == "trail") then
			secretParts[s.dim] = secretParts[s.dim] or {}
			table.insert(secretParts[s.dim], part)
		end
	end
	-- Platforms are physically simulated so that they carry people.
	for _, part in CollectionService:GetTagged("MovingPlatform") do
		local home = part.CFrame
		local a = Instance.new("Attachment")
		a.Parent = part
		local ap, ao = Instance.new("AlignPosition"), Instance.new("AlignOrientation")
		ap.Mode, ao.Mode = Enum.PositionAlignmentMode.OneAttachment, Enum.OrientationAlignmentMode.OneAttachment
		ap.Attachment0, ao.Attachment0 = a, a
		ap.MaxForce, ap.Responsiveness, ap.Position = 1e9, 25, home.Position
		ao.MaxTorque, ao.Responsiveness, ao.CFrame = 1e9, 40, home.Rotation
		ap.Parent, ao.Parent = part, part
		part.Anchored = false
		pcall(function() part:SetNetworkOwner(nil) end)
		local travel, period = part:GetAttribute("Travel") or Vector3.new(0, 20, 0), part:GetAttribute("Period") or 14
		task.spawn(function()
			while part.Parent do
				ap.Position = home.Position + travel * (0.5 - 0.5 * math.cos(workspace:GetServerTimeNow() / period * math.pi * 2))
				task.wait(0.1)
			end
		end)
	end
	task.spawn(function()
		while true do
			task.wait(0.4)
			local ok, err = pcall(D.tick)
			if not ok then warn("[SnipeForPowers] dimension tick: " .. tostring(err)) end
		end
	end)
end
return D
