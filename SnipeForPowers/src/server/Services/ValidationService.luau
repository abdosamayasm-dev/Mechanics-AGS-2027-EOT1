--!nonstrict
-- The only door between clients and the server: creates remotes, checks argument types, rate-limits, isolates errors.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Net = require(ReplicatedStorage.Shared.Util.NetworkDefinitions) :: any

local V = {}
local ctx: any
local handlers: { [string]: (...any) -> any } = {}
local buckets: { [Player]: { [string]: { tokens: number, t: number } } } = {}
local remotes: { [string]: any } = {}
V.rejected = 0

local function finite(n: any, limit: number?): boolean -- numbers go up to 1e10 because server time is one of them
	local top = limit or 1e10
	return type(n) == "number" and n == n and n > -top and n < top
end
local CHECK: { [string]: (any) -> boolean } = {
	s = function(x) return type(x) == "string" and #x <= 64 end,
	n = function(x) return finite(x) end,
	b = function(x) return type(x) == "boolean" end,
	v = function(x) return typeof(x) == "Vector3" and finite(x.X, 1e7) and finite(x.Y, 1e7) and finite(x.Z, 1e7) end,
	a = function(x)
		if type(x) ~= "table" or #x > 100 then return false end
		for k, v in x do
			if type(k) ~= "number" or type(v) ~= "string" or #v > 64 then return false end
		end
		return true
	end,
}
function V.validArgs(schema: { string }, ...: any): boolean
	if select("#", ...) > #schema + 1 then return false end
	for i, t in schema do
		local v = (select(i, ...))
		local optional = string.sub(t, -1) == "?"
		if v == nil then
			if not optional then return false end
		elseif not CHECK[optional and string.sub(t, 1, -2) or t](v) then
			return false
		end
	end
	return true
end
function V.allow(player: Player, name: string, rate: number): boolean
	local mine = buckets[player]
	if not mine then
		mine = {}
		buckets[player] = mine
	end
	local b = mine[name]
	local now = os.clock()
	if not b then
		b = { tokens = rate * 1.5 + 1, t = now }
		mine[name] = b
	end
	b.tokens = math.min(rate * 1.5 + 1, b.tokens + (now - b.t) * rate)
	b.t = now
	if b.tokens < 1 then
		V.rejected += 1
		return false
	end
	b.tokens -= 1
	return true
end

function V.on(name: string, fn: (...any) -> any)
	assert(Net.Request[name] or Net.Send[name], "unknown remote " .. name)
	assert(not handlers[name], "duplicate handler " .. name)
	handlers[name] = fn
end
local function run(player: Player, name: string, def: any, ...: any): any
	if not V.allow(player, name, def.rate) then return { ok = false, err = "Slow down a little" } end
	if not V.validArgs(def.args, ...) then
		V.rejected += 1
		return { ok = false, err = "Invalid request" }
	end
	if not ctx.PlayerDataService.get(player) then return { ok = false, err = "Still loading" } end
	local fn = handlers[name]
	if not fn then return { ok = false, err = "Unavailable" } end
	local ok, res = pcall(fn, player, ...)
	if not ok then
		warn(`[SnipeForPowers] {name} failed: {res}`)
		return { ok = false, err = "Something went wrong" }
	end
	if res == nil or res == true then return { ok = true } end
	if type(res) == "string" then return { ok = false, err = res } end
	return res
end
V.run = run

function V.push(player: Player, name: string, ...: any) remotes[name]:FireClient(player, ...) end
function V.pushAll(name: string, ...: any) remotes[name]:FireAllClients(...) end
function V.pushDim(dim: string, name: string, ...: any)
	for _, p in Players:GetPlayers() do
		if ctx.DimensionService.of(p) == dim then remotes[name]:FireClient(p, ...) end
	end
end
function V.notify(player: Player, text: string, kind: string?) V.push(player, "Notify", text, kind or "info") end

function V.init(c: any)
	ctx = c
	local folder = Instance.new("Folder")
	folder.Name = "Remotes"
	for name, def in Net.Request do
		local r = Instance.new("RemoteFunction")
		r.Name = name
		r.Parent = folder
		r.OnServerInvoke = function(player, ...) return run(player, name, def, ...) end
	end
	for name, def in Net.Send do
		local r = Instance.new("RemoteEvent")
		r.Name = name
		r.Parent = folder
		r.OnServerEvent:Connect(function(player, ...) run(player, name, def, ...) end)
	end
	for _, name in Net.Push do
		local r = Instance.new("RemoteEvent")
		r.Name = name
		r.Parent = folder
		remotes[name] = r
	end
	folder.Parent = ReplicatedStorage
	Players.PlayerRemoving:Connect(function(p) buckets[p] = nil end)
end
function V.start()
	for name in Net.Request do
		if not handlers[name] then warn("[SnipeForPowers] no handler for " .. name) end
	end
	for name in Net.Send do
		if not handlers[name] then warn("[SnipeForPowers] no handler for " .. name) end
	end
end
V.handlers = handlers
return V
