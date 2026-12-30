--!nonstrict
-- Rifle ownership, upgrades, sockets, buffs and the energy cell. Also puts the rifle model in the hunter's hands.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Weapons = require(Shared.Data.WeaponDatabase)
local Upgrades = require(Shared.Data.UpgradeDatabase)
local Items = require(Shared.Data.ShopDatabase)
local GameConfig = require(Shared.Config.GameConfig)
local WeaponStats = require(Shared.Util.WeaponStats)
local WeaponModels = require(Shared.Assets.WeaponModels)

local W = {}
local ctx: any
local Data: any

function W.stats(player: Player): any
	local d, rt = Data.get(player), ctx.runtime[player]
	local now = os.clock()
	for i = #rt.buffs, 1, -1 do
		if rt.buffs[i].t1 <= now then
			table.remove(rt.buffs, i)
			rt.cache = nil
		end
	end
	local active, sig = {}, 0
	for _, b in rt.buffs do
		if b.t0 <= now then
			table.insert(active, b)
			sig += 1
		end
	end
	if rt.cache and rt.cacheSig == sig then return rt.cache end
	local id = rt.trial or d.weapon
	local w = d.weapons[id] or { up = {}, tier = 0, sockets = {} }
	local socketed = {}
	for _, uid in w.sockets do
		local i = d.powers[uid]
		if i then table.insert(socketed, i.id) end
	end
	rt.cache = WeaponStats.compute(id, w, socketed, d.equipped.artifacts, active)
	rt.cacheSig = sig
	return rt.cache
end
function W.refresh(player: Player)
	local rt = ctx.runtime[player]
	if rt then
		rt.cache = nil
		W.applySpeed(player)
	end
end
function W.buff(player: Player, stat: string, mul: number, dur: number, after: number?)
	local rt = ctx.runtime[player]
	local t0 = os.clock() + (after or 0)
	table.insert(rt.buffs, { stat = stat, mul = mul, t0 = t0, t1 = t0 + dur })
	rt.cache = nil
	if stat == "speed" then
		W.applySpeed(player)
		task.delay((after or 0) + 0.02, W.applySpeed, player)
		task.delay((after or 0) + dur + 0.05, W.applySpeed, player)
	end
end
function W.applySpeed(player: Player)
	if not Data.get(player) or not player.Character then return end
	local hum = player.Character:FindFirstChildOfClass("Humanoid")
	if not hum or ctx.ArenaService.controls(player) then return end
	local s = W.stats(player)
	local speed = GameConfig.WalkSpeed * s.speed
	if ctx.runtime[player].scoped then
		speed *= s.passive.id == "mobile" and 0.55 * (1 + s.passive.amount) * 1.4 or 0.55
	end
	hum.WalkSpeed = speed
end

function W.endTrial(player: Player)
	local rt = ctx.runtime[player]
	if not rt or not rt.trial then return end
	rt.trial = nil
	W.refresh(player)
	rt.cell = math.min(rt.cell, W.stats(player).cap)
	W.equipModel(player)
	ctx.ValidationService.push(player, "State", { trial = false })
end

-- Cell energy, computed lazily.
function W.cell(player: Player): number
	local rt, s = ctx.runtime[player], W.stats(player)
	local now = os.clock()
	rt.cell = math.min(s.cap, rt.cell + (now - rt.cellT) * s.recharge)
	rt.cellT = now
	return rt.cell
end
function W.spend(player: Player, n: number): boolean
	if W.cell(player) < n - 0.02 then return false end
	ctx.runtime[player].cell -= n
	return true
end
function W.refill(player: Player, fraction: number)
	local s = W.stats(player)
	ctx.runtime[player].cell = math.min(s.cap, W.cell(player) + s.cap * fraction)
end

function W.equipModel(player: Player)
	local char, d = player.Character, Data.get(player)
	if not char or not d then return end
	local old = char:FindFirstChild("CaptureRifle")
	if old then old:Destroy() end
	local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if not torso or ctx.ArenaService.controls(player) then return end
	local id = ctx.runtime[player].trial or d.weapon
	local model = WeaponModels.build(id, d.equipped.skin, d.weapons[id])
	model.Name = "CaptureRifle"
	local root = model.PrimaryPart
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.Anchored = false, false, false, true, false
			if p ~= root then
				local weld = Instance.new("Weld")
				weld.Part0, weld.Part1, weld.C0 = root, p, root.CFrame:ToObjectSpace(p.CFrame)
				weld.Parent = p
			end
		end
	end
	local grip = Instance.new("Weld")
	grip.Name = "Grip"
	grip.Part0, grip.Part1 = torso, root
	grip.C0 = CFrame.new(0.55, 0.05, -1.15) * CFrame.Angles(math.rad(-8), math.rad(6), 0)
	grip.Parent = root
	model.Parent = char
	-- Arms reach for the rifle through IK, so no animation asset is needed.
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum and hum.RigType == Enum.HumanoidRigType.R15 then
		for side, offset in { Right = Vector3.new(0, -0.25, 0.55), Left = Vector3.new(0, -0.1, -0.95) } do
			local hand, arm = char:FindFirstChild(side .. "Hand"), char:FindFirstChild(side .. "UpperArm")
			if hand and arm then
				local prev = hum:FindFirstChild("RifleIK" .. side)
				if prev then prev:Destroy() end
				local at = Instance.new("Attachment")
				at.Name, at.Position, at.Parent = side .. "Grip", offset, root
				local ik = Instance.new("IKControl")
				ik.Name, ik.Type = "RifleIK" .. side, Enum.IKControlType.Position
				ik.ChainRoot, ik.EndEffector, ik.Target = arm, hand, at
				ik.Weight, ik.SmoothTime = 0.95, 0.05
				ik.Parent = hum
			end
		end
	end
end

local function character(player: Player, char: any)
	task.spawn(function()
		char:WaitForChild("Humanoid", 10)
		char:WaitForChild("UpperTorso", 5)
		task.wait(0.1)
		if player.Character ~= char then return end
		local rt = ctx.runtime[player]
		if rt then rt.scoped = false end
		W.equipModel(player)
		W.applySpeed(player)
	end)
end
function W.playerAdded(player: Player)
	W.refresh(player)
	ctx.runtime[player].cell = W.stats(player).cap
	ctx.runtime[player].cellT = os.clock()
	player.CharacterAdded:Connect(function(c) character(player, c) end)
	if player.Character then character(player, player.Character) end
end

function W.init(c: any)
	ctx, Data = c, c.PlayerDataService
	local on = c.ValidationService.on
	on("BuyWeapon", function(player, id)
		local d, g = Data.get(player), Weapons.byId[id]
		if not g then return "Unknown rifle" end
		if d.weapons[id] then return "You already own this rifle" end
		if Data.unique(d) < g.need then return `Discover {g.need} different powers first` end
		if not ctx.EconomyService.charge(player, { credits = g.price, shards = g.shards }) then return "Not enough resources" end
		d.weapons[id] = { up = {}, tier = 0, sockets = {} }
		d.weapon = id
		Data.dirty(player, "weapons", "weapon")
		W.refresh(player)
		W.equipModel(player)
		ctx.QuestService.signal(player, "buyWeapon", { id = id })
		return true
	end)
	-- Free testing range: borrow any rifle inside the Nexus for 90 seconds.
	on("TryWeapon", function(player, id)
		if not Weapons.byId[id] then return "Unknown rifle" end
		if ctx.ArenaService.inMatch(player) then return "Finish the arena round first" end
		local rt = ctx.runtime[player]
		local range = ctx.DimensionService.rangeCFrame()
		local res = ctx.DimensionService.teleport(player, range, "Nexus")
		if type(res) == "string" then return res end
		rt.trial = id
		rt.trialId = (rt.trialId or 0) + 1
		local mine = rt.trialId
		W.refresh(player)
		rt.cell = W.stats(player).cap
		W.equipModel(player)
		ctx.ValidationService.push(player, "State", { trial = id })
		task.delay(90, function()
			if ctx.runtime[player] == rt and rt.trialId == mine then W.endTrial(player) end
		end)
		return true
	end)
	on("EquipWeapon", function(player, id)
		local d = Data.get(player)
		if not d.weapons[id] then return "You don't own that rifle" end
		W.endTrial(player)
		if d.weapon ~= id then
			local fraction = W.cell(player) / W.stats(player).cap -- swapping never refills
			d.weapon = id
			Data.dirty(player, "weapon")
			W.refresh(player)
			ctx.runtime[player].cell = W.stats(player).cap * fraction
			W.equipModel(player)
		end
		return true
	end)
	on("UpgradeWeapon", function(player, id, track)
		local d, t = Data.get(player), Upgrades.byId[track]
		local w = d.weapons[id]
		if not w or not t then return "Unknown upgrade" end
		local lvl = w.up[track] or 0
		if lvl >= t.max then return "Already at maximum" end
		local credits, shards = Upgrades.trackCost(Weapons.byId[id], lvl)
		if not ctx.EconomyService.charge(player, { credits = credits, shards = shards }) then return "Not enough resources" end
		w.up[track] = lvl + 1
		Data.dirty(player, "weapons")
		W.refresh(player)
		if d.weapon == id then W.equipModel(player) end
		ctx.QuestService.signal(player, "upgrade", { track = track, level = lvl + 1 })
		return { ok = true, level = lvl + 1 }
	end)
	on("SetPath", function(player, id, pathId)
		local d, p = Data.get(player), Upgrades.pathById[pathId]
		local w = d.weapons[id]
		if not w or not p then return "Unknown path" end
		local g = Weapons.byId[id]
		if w.path == pathId then
			if w.tier >= #p.tiers then return "Path complete" end
			local credits, shards = Upgrades.pathCost(g, w.tier + 1)
			if not ctx.EconomyService.charge(player, { credits = credits, shards = shards }) then return "Not enough resources" end
			w.tier += 1
		else
			-- first choice pays tier 1; a change keeps the tier and costs credits only
			local credits, shards = Upgrades.pathCost(g, 1)
			local cost = if w.path then { credits = math.floor(credits * 0.5) } else { credits = credits, shards = shards }
			if not ctx.EconomyService.charge(player, cost) then return "Not enough resources" end
			w.path = pathId
			w.tier = math.max(1, w.tier)
		end
		Data.dirty(player, "weapons")
		W.refresh(player)
		if d.weapon == id then W.equipModel(player) end
		ctx.QuestService.signal(player, "path", { id = pathId, tier = w.tier })
		return { ok = true, tier = w.tier }
	end)
	on("SocketPower", function(player, id, slot, uid)
		local d = Data.get(player)
		local w = d.weapons[id]
		slot = math.floor(slot)
		if not w or slot < 1 or slot > WeaponStats.sockets(id, w) then return "That socket is not open" end
		local current = w.sockets[tostring(slot)]
		if uid == nil then
			if current then ctx.PowerService.detach(player, current) end
			return true
		end
		local inst = d.powers[uid]
		if not inst then return "You don't own that power" end
		if not inst.sb then return "Let it settle first: place it in your Sanctuary once" end
		if current == uid then return true end
		for _, other in w.sockets do
			local o = d.powers[other]
			if o and other ~= uid and other ~= current and o.id == inst.id then return "That kind of power is already in this rifle" end
		end
		if current then ctx.PowerService.detach(player, current) end
		ctx.PowerService.detach(player, uid)
		inst.st, inst.sl, inst.w = "weapon", slot, id
		w.sockets[tostring(slot)] = uid
		Data.dirtyPower(player, uid)
		Data.dirty(player, "weapons")
		W.refresh(player)
		ctx.QuestService.signal(player, "socket", { id = inst.id })
		return true
	end)
	on("SetScope", function(player, scoped, zoom)
		local rt = ctx.runtime[player]
		rt.scoped, rt.zoom = scoped, math.clamp(math.floor(zoom), 1, 6)
		rt.scopedAt = os.clock()
		if player.Character then player.Character:SetAttribute("Scoped", scoped) end
		W.applySpeed(player)
	end)
	on("SetFrequency", function(player, f)
		ctx.runtime[player].freq = math.clamp(math.floor(f), 1, 3)
		return true
	end)
end
W.items = Items
return W
