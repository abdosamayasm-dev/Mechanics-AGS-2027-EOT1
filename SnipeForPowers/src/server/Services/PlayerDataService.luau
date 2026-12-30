--!nonstrict
--[[ Persistence. Rules that never bend:
	1. A failed load NEVER becomes a save. The player continues as a guest and is told so.
	2. Only the server holding the session lock may write.
	3. Schemas are versioned and migrated forward, never reset. ]]
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Powers = require(Shared.Data.Powers)
local Weapons = require(Shared.Data.WeaponDatabase)

local D = {}
local ctx: any
local SESSION = HttpService:GenerateGUID(false)
local profiles: { [Player]: any } = {}
local store: any = nil
D.profiles = profiles
D.memory = {} :: { [string]: any } -- used only in development when DataStores are unavailable
D.devMode = RunService:IsStudio()

function D.default(): any
	return {
		v = GameConfig.SchemaVersion,
		credits = 0,
		shards = 0,
		tokens = 0,
		eventTokens = 0,
		seq = 0,
		powers = {},
		mastery = {},
		atlas = {},
		recipes = {},
		hints = {},
		weapons = { SparkScout = { up = {}, tier = 0, sockets = {} } },
		weapon = "SparkScout",
		quests = { p = {}, done = {}, track = "B1" },
		daily = { day = 0, list = {} },
		weekly = { week = 0, list = {} },
		sanctuary = { level = 1, decor = {}, theme = "ThemeDawn", auto = false, stored = 0, t = 0, visit = "friends" },
		owned = { ThemeDawn = 1, EmoteWave = 1, BurstClassic = 1 },
		equipped = { artifacts = {}, burst = "BurstClassic" },
		dims = { Nexus = true, Meadows = true, Arena = true },
		secrets = {},
		trail = {},
		settings = {},
		ach = {},
		milestones = {},
		stats = {},
		ascension = { level = 0, points = 0, perks = {} },
		tutorial = 0,
		last = 0,
		created = 0,
	}
end

-- Each entry upgrades FROM that version. Add new ones; never edit old ones.
D.migrations = {
	[0] = function(d: any) -- pre-release saves stored `power` counts without instances
		d.v = 1
		return d
	end,
} :: { [number]: (any) -> any }

local function fill(target: any, template: any)
	for k, v in template do
		if target[k] == nil then
			target[k] = v
		elseif type(v) == "table" and type(target[k]) == "table" and k ~= "weapons" and k ~= "powers" and k ~= "owned" and k ~= "dims" then
			fill(target[k], v)
		end
	end
end
function D.migrate(d: any): any
	d.v = d.v or 0
	while d.v < GameConfig.SchemaVersion do
		local m = D.migrations[d.v]
		assert(m, "missing migration from " .. tostring(d.v))
		local before = d.v
		d = m(d)
		assert(d.v > before, "migration did not advance")
	end
	return d
end

-- Repairs impossible states instead of deleting anything.
function D.sanitize(d: any): any
	fill(d, D.default())
	for _, k in { "credits", "shards", "tokens", "eventTokens" } do
		local n = d[k]
		if type(n) ~= "number" or n ~= n or n < 0 then
			d[k] = 0
		elseif n > 1e15 then
			d[k] = 1e15
		end
	end
	local usedPad, usedAbility = {}, {}
	d.unknown = d.unknown or {}
	for uid, inst in d.powers do
		if not Powers.byId[inst.id] then
			d.unknown[uid] = inst -- kept safe for a future version that knows this power
			d.powers[uid] = nil
		elseif inst.st == "sanctuary" then
			if not inst.sl or usedPad[inst.sl] then
				inst.st = "storage"
				inst.sl = nil
			else
				usedPad[inst.sl] = true
			end
		elseif inst.st == "ability" then
			if not inst.sl or usedAbility[inst.sl] then
				inst.st = "storage"
				inst.sl = nil
			else
				usedAbility[inst.sl] = true
			end
		elseif inst.st == "weapon" then
			local w = d.weapons[inst.w]
			if not w or w.sockets[tostring(inst.sl)] ~= uid then
				inst.st = "storage"
				inst.sl = nil
				inst.w = nil
			end
		else
			inst.st = "storage"
		end
	end
	for id, w in d.weapons do
		if not Weapons.byId[id] then
			d.weapons[id] = nil
		else
			w.up = w.up or {}
			w.sockets = w.sockets or {}
			w.tier = w.tier or 0
			for slot, uid in w.sockets do
				local inst = d.powers[uid]
				if not inst or inst.st ~= "weapon" or inst.w ~= id or tostring(inst.sl) ~= slot then w.sockets[slot] = nil end
			end
		end
	end
	if not d.weapons[d.weapon] then
		d.weapons.SparkScout = d.weapons.SparkScout or { up = {}, tier = 0, sockets = {} }
		d.weapon = "SparkScout"
	end
	return d
end

local function retry(times: number, fn: () -> any): (boolean, any)
	local ok, res
	for i = 1, times do
		ok, res = pcall(fn)
		if ok then return true, res end
		if i < times then task.wait(1.5 * i) end
	end
	return false, res
end
local function budget(kind: any)
	local tries = 0
	while tries < 20 do
		local ok, n = pcall(function() return DataStoreService:GetRequestBudgetForRequestType(kind) end)
		if not ok or n > 0 then return end
		tries += 1
		task.wait(0.5)
	end
end

-- returns status: "ok" | "guest" | "locked", data
function D.load(userId: number): (string, any)
	local key = "u_" .. userId
	if not store then -- development fallback, isolated in memory
		return "ok", D.sanitize(D.migrate(D.memory[key] or D.default()))
	end
	for attempt = 1, 6 do
		budget(Enum.DataStoreRequestType.UpdateAsync)
		local locked = false
		local ok, value = retry(4, function()
			locked = false
			return store:UpdateAsync(key, function(old)
				local now = os.time()
				if old and old.lock and old.lock.id ~= SESSION and now - old.lock.t < GameConfig.SessionLockSeconds then
					locked = true
					return nil -- cancel: another live server owns this profile
				end
				old = old or {}
				old.lock = { id = SESSION, t = now }
				return old
			end)
		end)
		if not ok then return "guest", D.default() end
		if not locked then
			local good, data = pcall(function() return D.sanitize(D.migrate(value and value.data or D.default())) end)
			if not good then
				warn("[SnipeForPowers] profile could not be read safely: " .. tostring(data))
				return "guest", D.default()
			end
			return "ok", data
		end
		if attempt < 6 then task.wait(4) end
	end
	return "locked", nil
end

function D.save(player: Player, release: boolean?): boolean
	local pr = profiles[player]
	if not pr or pr.guest then return false end
	if pr.saving then -- an autosave is in flight: skip a routine save, but a final save must wait its turn and still run
		if not release then return false end
		while pr.saving do
			task.wait(0.1)
		end
	end
	local key = "u_" .. player.UserId
	pr.data.last = os.time()
	if not store then
		D.memory[key] = pr.data
		return true
	end
	pr.saving = true
	budget(Enum.DataStoreRequestType.UpdateAsync)
	local owned = true
	local ok, err = retry(release and 5 or 3, function()
		return store:UpdateAsync(key, function(old)
			if old and old.lock and old.lock.id ~= SESSION then
				owned = false
				return nil
			end
			return { data = pr.data, lock = if release then nil else { id = SESSION, t = os.time() } }
		end)
	end)
	pr.saving = false
	if not ok then warn("[SnipeForPowers] save failed: " .. tostring(err)) end
	if not owned then
		pr.guest = true
		ctx.ValidationService.notify(player, "This profile was opened on another server. Progress here will not be saved.", "warn")
	end
	return ok and owned
end

function D.get(player: Player): any?
	local pr = profiles[player]
	return pr and pr.data
end
function D.dirty(player: Player, ...: string)
	local pr = profiles[player]
	if not pr then return end
	for _, k in { ... } do
		pr.dirty[k] = true
	end
end
function D.dirtyPower(player: Player, uid: string)
	local pr = profiles[player]
	if pr then pr.dirtyPowers[uid] = true end
end
function D.stat(player: Player, key: string, add: number?, set: number?): number
	local d = D.get(player) :: any
	if not d then return 0 end
	local s = d.stats
	if set then
		s[key] = math.max(s[key] or 0, set)
	else
		s[key] = (s[key] or 0) + (add or 1)
	end
	D.dirty(player, "stats")
	return s[key]
end
function D.unique(d: any): number
	local n = 0
	for _ in d.atlas do
		n += 1
	end
	return n
end

local function flush()
	for player, pr in profiles do
		if pr.ready then
			if next(pr.dirty) then
				local out = {}
				for k in pr.dirty do
					out[k] = pr.data[k]
				end
				pr.dirty = {}
				ctx.ValidationService.push(player, "State", out)
			end
			if next(pr.dirtyPowers) then
				local out = {}
				for uid in pr.dirtyPowers do
					out[uid] = pr.data.powers[uid] or false
				end
				pr.dirtyPowers = {}
				ctx.ValidationService.push(player, "PowerDelta", out)
			end
		end
	end
end
D.flush = flush

local function join(player: Player)
	if profiles[player] or D.loading[player] then return end
	D.loading[player] = true
	local status, data = D.load(player.UserId)
	D.loading[player] = nil
	if player.Parent == nil then -- left while loading: free the lock without touching data
		if status == "ok" then
			profiles[player] = { data = data, dirty = {}, dirtyPowers = {}, joined = os.clock(), savedAt = os.clock() }
			D.save(player, true)
			profiles[player] = nil
		end
		return
	end
	if status == "locked" then
		player:Kick("Your save is still open on another server. Please rejoin in a minute. Nothing was lost.")
		return
	end
	if data.created == 0 then data.created = os.time() end
	profiles[player] = { data = data, dirty = {}, dirtyPowers = {}, guest = status == "guest", ready = false, joined = os.clock() }
	ctx.runtime[player] = {
		buffs = {},
		shots = {},
		portals = {},
		cooldowns = {},
		freq = 1,
		zoom = 1,
		scoped = false,
		cell = 0,
		cellT = 0,
		lastShot = 0,
		streak = 0,
		shotLog = {},
	}
	for _, name in
		{
			"PowerService",
			"WeaponService",
			"SanctuaryService",
			"DimensionService",
			"QuestService",
			"AchievementService",
			"ArenaService",
			"TutorialService",
		}
	do
		local s = ctx[name]
		if s.playerAdded then
			local ok, err = pcall(s.playerAdded, player, data)
			if not ok then warn(`[SnipeForPowers] {name}.playerAdded: {err}`) end
		end
	end
	if status == "guest" then
		task.delay(
			3,
			function()
				ctx.ValidationService.notify(
					player,
					"Your save could not be reached. You can play, but this session will not be saved. Rejoin to try again.",
					"warn"
				)
			end
		)
	end
end
D.loading = {} :: { [Player]: boolean }
local function leave(player: Player)
	if not profiles[player] then return end
	for _, name in { "ArenaService", "EncounterService", "SanctuaryService", "SpawnService", "DimensionService" } do
		local s = ctx[name]
		if s.playerRemoving then pcall(s.playerRemoving, player) end
	end
	D.save(player, true)
	profiles[player] = nil
	ctx.runtime[player] = nil
end
D.join, D.leave = join, leave

function D.init(c: any)
	ctx = c
	local name = D.devMode and GameConfig.DevDataStoreName or GameConfig.DataStoreName
	local ok, res = pcall(function()
		local s = DataStoreService:GetDataStore(name)
		if D.devMode then s:GetAsync("probe") end -- throws when Studio API access is off
		return s
	end)
	if ok then
		store = res
	elseif D.devMode then
		warn("[SnipeForPowers] DataStores unavailable: using isolated in-memory development data")
	else
		-- live server without DataStores: every load reports failure, so nobody is saved over
		store = { UpdateAsync = function() error("DataStore unavailable") end }
	end
	ctx.ValidationService.on("Ready", function(player)
		local pr = profiles[player]
		pr.ready = true
		pr.dirty, pr.dirtyPowers = {}, {}
		task.defer(function() ctx.DimensionService.sync(player) end)
		return {
			ok = true,
			data = pr.data,
			guest = pr.guest,
			now = workspace:GetServerTimeNow(),
			version = GameConfig.Version,
			plot = ctx.SanctuaryService.plotOf(player),
		}
	end)
	local BLOCK = {
		MusicVolume = "n",
		SfxVolume = "n",
		Sensitivity = "n",
		Quality = "n",
		UiScale = "n",
		AimAssist = "n",
		CameraShake = "b",
		ReducedMotion = "b",
		ReducedParticles = "b",
		LeftHanded = "b",
		AutoGuide = "b",
		Language = "s",
	}
	ctx.ValidationService.on("SetSetting", function(player, key, value)
		local kind = BLOCK[key]
		if not kind then return "Unknown setting" end
		local v: any = if kind == "n" then tonumber(value) elseif kind == "b" then value == "true" else value
		if v == nil or v ~= v then return "Invalid value" end
		if kind == "n" then v = math.clamp(v, 0, 10) end
		profiles[player].data.settings[key] = v
		D.dirty(player, "settings")
		return true
	end)
end

-- Called last by the bootstrap so that no player loads before every service is listening.
function D.open()
	Players.PlayerAdded:Connect(join)
	Players.PlayerRemoving:Connect(leave)
	for _, p in Players:GetPlayers() do
		task.spawn(join, p)
	end
	task.spawn(function()
		while true do
			task.wait(0.12)
			flush()
		end
	end)
	task.spawn(function()
		while true do
			task.wait(5)
			for player, pr in profiles do
				if os.clock() - (pr.savedAt or pr.joined) > GameConfig.AutosaveSeconds then
					pr.savedAt = os.clock()
					task.spawn(D.save, player)
				end
			end
		end
	end)
	game:BindToClose(function()
		local left = 0
		for player in profiles do
			left += 1
			task.spawn(function()
				leave(player)
				left -= 1
			end)
		end
		local t = os.clock()
		while left > 0 and os.clock() - t < 25 do
			task.wait(0.1)
		end
	end)
end
return D
