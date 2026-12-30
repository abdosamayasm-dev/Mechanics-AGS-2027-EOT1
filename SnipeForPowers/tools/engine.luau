--[[ A small stand-in for the Roblox engine, built on Lune. It is used by the build script (to bake the world) and by the
	automated tests (to run the REAL game scripts against virtual time). It is not part of the shipped game.
	What it is NOT: physics, rendering, streaming or real networking. Those need Roblox itself. ]]
local roblox = require("@lune/roblox")
local luau = require("@lune/luau")

local E = {}
E.roblox = roblox
local Instance, Vector3, CFrame, Enum = roblox.Instance, roblox.Vector3, roblox.CFrame, roblox.Enum
E.warnings = {} :: { string }
E.errors = {} :: { string }
E.quiet = true

------------------------------------------------------------------ virtual time + scheduler
local now = 0
local EPOCH = 1_800_000_000
E.epoch = EPOCH
local timers: { any } = {} -- binary heap on (t, n)
local ready: { any } = {}
local serial = 0
local owner = setmetatable({}, { __mode = "k" }) -- thread -> context
local SERVER = { side = "server" }
E.server = SERVER
local current: any = SERVER
function E.context(): any return current end
function E.now(): number return now end

local function push(item: any)
	serial += 1
	item.n = serial
	table.insert(timers, item)
	local i = #timers
	while i > 1 do
		local p = i // 2
		if timers[p].t < item.t or timers[p].t == item.t and timers[p].n < item.n then break end
		timers[i], timers[p] = timers[p], timers[i]
		i = p
	end
end
local function pop(): any
	local top = timers[1]
	local last = table.remove(timers)
	if #timers > 0 then
		timers[1] = last
		local i = 1
		while true do
			local c = i * 2
			if c > #timers then break end
			local a, b = timers[c], timers[c + 1]
			if b and (b.t < a.t or b.t == a.t and b.n < a.n) then
				c += 1
				a = b
			end
			if last.t < a.t or last.t == a.t and last.n < a.n then break end
			timers[i], timers[c] = a, last
			i = c
		end
	end
	return top
end
local cancelled = setmetatable({}, { __mode = "k" })
local seenError: { [string]: number } = {}
local function report(msg: any, co: thread?)
	local text = tostring(msg)
	if co then
		text ..= "\n" .. debug.traceback(co)
	end
	table.insert(E.errors, text)
	local first = string.split(text, "\n")[1]
	seenError[first] = (seenError[first] or 0) + 1
	if not E.quiet and seenError[first] == 1 then print("[ERROR] " .. text) end
	if seenError[first] >= 25 then
		print("[STOP] the same error 25 times: " .. first)
		require("@lune/process").exit(1)
	end
end
local function resume(co: thread, ...: any)
	if cancelled[co] or coroutine.status(co) ~= "suspended" then return end
	local before = current
	current = owner[co] or SERVER
	local ok, err = coroutine.resume(co, ...)
	current = before
	if not ok then report(err, co) end
end
E.resume = resume
local function thread(fn: any): thread
	if type(fn) == "thread" then return fn end
	local co = coroutine.create(fn)
	owner[co] = current
	return co
end
local task = {}
E.task = task
function task.spawn(fn: any, ...: any): thread
	local co = thread(fn)
	resume(co, ...)
	return co
end
function task.defer(fn: any, ...: any): thread
	local co = thread(fn)
	table.insert(ready, { co = co, args = table.pack(...) })
	return co
end
function task.delay(t: number?, fn: any, ...: any): thread
	local co = thread(fn)
	push({ t = now + math.max(t or 0, 1 / 60), co = co, args = table.pack(...) })
	return co
end
function task.wait(t: number?): number
	local start, co = now, coroutine.running()
	owner[co] = current
	push({ t = now + math.max(t or 0, 1 / 60), co = co, args = table.pack() })
	coroutine.yield()
	return now - start
end
function task.cancel(co: thread) cancelled[co] = true end
function task.synchronize() end
function task.desynchronize() end
local function drain()
	local guard = 0
	while #ready > 0 do
		local list = ready
		ready = {}
		for _, r in list do
			resume(r.co, table.unpack(r.args, 1, r.args.n))
		end
		guard += 1
		assert(guard < 1000, "runaway task.defer loop")
	end
end
E.watchers = {} :: { any }
local function poll()
	for i = #E.watchers, 1, -1 do
		local w = E.watchers[i]
		if next(w.signal.h) ~= nil then
			local alive, v = pcall(w.get)
			if not alive then
				table.remove(E.watchers, i) -- the instance was destroyed
			elseif v ~= w.last then
				w.last = v
				w.signal:Fire(table.unpack(w.args or {}))
			end
		end
	end
end
E.poll = poll
E.frameHooks = {} :: { (number) -> () }
E.fps = 20
-- advance virtual time; fires frame signals at E.fps
local nextFrame = 0
function E.step(seconds: number)
	local stop = now + seconds
	while true do
		local t = math.min(stop, nextFrame)
		if timers[1] and timers[1].t <= t then
			local item = pop()
			now = math.max(now, item.t)
			resume(item.co, table.unpack(item.args, 1, item.args.n))
			drain()
		elseif nextFrame <= stop then
			now = nextFrame
			nextFrame += 1 / E.fps
			for _, f in E.frameHooks do
				f(1 / E.fps)
			end
			drain()
			poll()
			drain()
		else
			now = stop
			return
		end
	end
end
-- run a function inside a context and give it time to finish
function E.run(ctx: any, fn: () -> ...any): ...any
	local out: any = nil
	local before = current
	current = ctx
	local co = coroutine.create(function() out = table.pack(fn()) end)
	owner[co] = ctx
	current = before
	resume(co)
	drain()
	local guard = 0
	while out == nil and coroutine.status(co) == "suspended" and guard < 4000 do
		E.step(0.05)
		guard += 1
	end
	if out == nil then error("task did not finish: " .. tostring(E.errors[#E.errors]), 2) end
	return table.unpack(out, 1, out.n)
end

------------------------------------------------------------------ signals
local Signal = {}
Signal.__index = Signal
local function signal(): any return setmetatable({ h = {} }, Signal) end
E.signal = signal
function Signal:Connect(fn: any): any
	assert(type(fn) == "function", "Connect needs a function")
	local c: any = { Connected = true, fn = fn, ctx = current }
	c.Disconnect = function()
		c.Connected = false
		self.h[c] = nil
	end
	self.h[c] = true
	return c
end
function Signal:Once(fn: any): any
	local c: any
	c = self:Connect(function(...)
		c.Disconnect()
		fn(...)
	end)
	return c
end
function Signal:Wait(): ...any
	local co = coroutine.running()
	owner[co] = current
	local c: any
	c = self:Connect(function(...)
		c.Disconnect()
		resume(co, ...)
	end)
	return coroutine.yield()
end
function Signal:Fire(...: any)
	local list = {}
	for c in self.h do
		table.insert(list, c)
	end
	for _, c in list do
		if c.Connected then
			local before = current
			current = c.ctx
			local co = coroutine.create(c.fn)
			owner[co] = c.ctx
			current = before
			resume(co, ...)
		end
	end
end
local store: { [any]: { [string]: any } } = {}
local function slot(inst: any, key: string, make: () -> any): any
	local s = store[inst]
	if not s then
		s = {}
		store[inst] = s
	end
	if s[key] == nil then s[key] = make() end
	return s[key]
end
E.slot = slot
function E.fire(inst: any, name: string, ...: any) slot(inst, name, signal):Fire(...) end

------------------------------------------------------------------ engine surface
local M, P = roblox.implementMethod, roblox.implementProperty
local function event(class: string, name: string)
	P(class, name, function(self) return slot(self, name, signal) end)
end
local function prop(class: string, name: string, default: any)
	P(class, name, function(self)
		local v = slot(self, "_" .. name, function() return { type(default) == "function" and default(self) or default } end)
		return v[1]
	end, function(self, v)
		slot(self, "_" .. name, function() return {} end)[1] = v
	end)
end
E.prop, E.event = prop, event

function E.setCF(part: any, cf: any)
	part.CFrame = cf
	part.Position = cf.Position
end
local function pivotOf(m: any): any
	if m:IsA("Model") then
		local pp = m.PrimaryPart
		if pp then return pp.CFrame end
		local lo, hi: any = nil, nil
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then
				local q = d.CFrame.Position
				lo = lo and Vector3.new(math.min(lo.X, q.X), math.min(lo.Y, q.Y), math.min(lo.Z, q.Z)) or q
				hi = hi and Vector3.new(math.max(hi.X, q.X), math.max(hi.Y, q.Y), math.max(hi.Z, q.Z)) or q
			end
		end
		return CFrame.new(lo and (lo + hi) / 2 or Vector3.zero)
	end
	return m.CFrame
end
M("PVInstance", "GetPivot", pivotOf)
M("PVInstance", "PivotTo", function(m, cf)
	local d = cf * pivotOf(m):Inverse()
	if m:IsA("BasePart") then m.CFrame = cf end
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then p.CFrame = d * p.CFrame end
	end
	if m:IsA("Model") and m.PrimaryPart then m.PrimaryPart.Position = cf.Position end
end)
M("Model", "ScaleTo", function(m, k)
	local pivot = pivotOf(m)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			local r = pivot:ToObjectSpace(p.CFrame)
			p.Size = p.Size * k
			p.CFrame = pivot * CFrame.new(r.Position * k) * r.Rotation
		end
	end
end)
M("Model", "GetExtentsSize", function(m) return Vector3.new(6, 6, 6) end)
M("Model", "GetBoundingBox", function(m) return pivotOf(m), Vector3.new(6, 6, 6) end)
M("Instance", "WaitForChild", function(self, name, timeout)
	local t = 0
	while true do
		local c = self:FindFirstChild(name)
		if c then return c end
		if timeout and t >= timeout then return nil end
		if not timeout and t > 30 then error("Infinite yield possible on " .. self:GetFullName() .. ':WaitForChild("' .. name .. '")') end
		t += task.wait(0.05)
	end
end)
M("Instance", "GetAttributeChangedSignal", function(self, name)
	return slot(self, "@" .. name, function()
		local s = signal()
		table.insert(E.watchers, { signal = s, get = function() return self:GetAttribute(name) end, last = self:GetAttribute(name) })
		return s
	end)
end)
M("Instance", "GetPropertyChangedSignal", function(self, name)
	return slot(self, "#" .. name, function()
		local s = signal()
		local function get()
			local ok, v = pcall(function() return self[name] end)
			return ok and v or nil
		end
		table.insert(E.watchers, { signal = s, get = get, last = get() })
		return s
	end)
end)
for _, n in { "ChildAdded", "ChildRemoved", "DescendantAdded", "DescendantRemoving", "AncestryChanged", "Changed", "Destroying" } do
	event("Instance", n)
end
M("Instance", "GetNetworkOwner", function() return nil end)
for _, n in { "SetNetworkOwner", "ApplyImpulse" } do
	M("BasePart", n, function() end)
end
for _, n in { "Touched", "TouchEnded" } do
	event("BasePart", n)
end

-- services
local tagged: { [string]: { any } } = {}
local Collection: any = { ClassName = "CollectionService" }
function Collection:AddTag(inst: any, tag: string) inst:AddTag(tag) end
function Collection:HasTag(inst: any, tag: string): boolean return inst:HasTag(tag) end
function Collection:RemoveTag(inst: any, tag: string) inst:RemoveTag(tag) end
E.tagRoot = function(): { any } return {} end
-- one pass over the tree serves every tag; refreshed four times per virtual second
local tagIndex: any, tagTime = nil, -1
local function tagIndexNow(): any
	if not tagIndex or now - tagTime > 0.25 then
		tagIndex, tagTime = {}, now
		for _, root in E.tagRoot() do
			for _, d in root:GetDescendants() do
				for _, t in d:GetTags() do
					tagIndex[t] = tagIndex[t] or {}
					table.insert(tagIndex[t], d)
				end
			end
		end
	end
	return tagIndex
end
function E.retag() tagIndex = nil end
function Collection:GetTagged(tag: string): { any }
	local out = {}
	for _, d in tagIndexNow()[tag] or {} do
		if d.Parent then table.insert(out, d) end
	end
	return out
end
function Collection:GetInstanceAddedSignal(tag: string): any
	return slot(self, "+" .. tag, function()
		local s, seen = signal(), {}
		for _, d in self:GetTagged(tag) do
			seen[d] = true
		end
		tagged[tag] = { signal = s, seen = seen, service = self }
		return s
	end)
end
function Collection:GetInstanceRemovedSignal(tag: string): any return slot(self, "-" .. tag, signal) end
function E.pollTags()
	for tag, w in tagged do
		if next(w.signal.h) ~= nil then
			local here = {}
			for _, d in w.service:GetTagged(tag) do
				here[d] = true
				if not w.seen[d] then
					w.seen[d] = true
					w.signal:Fire(d)
				end
			end
			for d in w.seen do
				if not here[d] then
					w.seen[d] = nil
					slot(w.service, "-" .. tag, signal):Fire(d)
				end
			end
		end
	end
end
for _, n in { "Heartbeat", "RenderStepped", "Stepped", "PreRender", "PreSimulation", "PostSimulation" } do
	event("RunService", n)
end
M("RunService", "IsStudio", function() return E.studio == true end)
M("RunService", "IsServer", function() return current.side == "server" end)
M("RunService", "IsClient", function() return current.side == "client" end)
M("RunService", "IsRunning", function() return true end)
local bound: { any } = {}
M("RunService", "BindToRenderStep", function(_, name, prio, fn)
	table.insert(bound, { name = name, prio = prio, fn = fn, ctx = current })
	table.sort(bound, function(a, b) return a.prio < b.prio end)
end)
M("RunService", "UnbindFromRenderStep", function(_, name)
	for i = #bound, 1, -1 do
		if bound[i].name == name and bound[i].ctx == current then table.remove(bound, i) end
	end
end)
M("HttpService", "GenerateGUID", function(_, wrap)
	local s = string.gsub("xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx", "[xy]", function() return string.format("%X", math.random(0, 15)) end)
	return wrap == false and s or "{" .. s .. "}"
end)
M("HttpService", "JSONEncode", function(_, v) return require("@lune/serde").encode("json", v) end)
M("HttpService", "JSONDecode", function(_, v) return require("@lune/serde").decode("json", v) end)
M("Debris", "AddItem", function(_, inst, t)
	task.delay(t or 10, function()
		pcall(function() inst:Destroy() end)
	end)
end)

-- players
for _, n in { "PlayerAdded", "PlayerRemoving" } do
	event("Players", n)
end
local players: { any } = {}
E.players = players
M("Players", "GetPlayers", function() return table.clone(players) end)
M("Players", "GetPlayerByUserId", function(_, id)
	for _, p in players do
		if p.UserId == id then return p end
	end
	return nil
end)
M("Players", "GetPlayerFromCharacter", function(_, c)
	for _, p in players do
		if p.Character == c then return p end
	end
	return nil
end)
M("Players", "GetNameFromUserIdAsync", function(_, id) return "User" .. id end)
P("Players", "LocalPlayer", function() return current.player end)
event("Player", "CharacterAdded")
event("Player", "CharacterRemoving")
event("Player", "Idled")
prop("Player", "Character", nil)
prop("Player", "Kicked", false)
M("Player", "Kick", function(self, msg) self.Kicked = msg or true end)
M("Player", "RequestStreamAroundAsync", function() end)
M("Player", "IsFriendsWithAsync", function(self, id) return E.friends == true end)
M("Player", "GetMouse", function() error("legacy mouse is not used") end)
event("Humanoid", "Died")
event("Humanoid", "StateChanged")
event("Humanoid", "Jumping")
event("Humanoid", "Running")
M("Humanoid", "MoveTo", function() end)
M("Humanoid", "ChangeState", function() end)
M("Humanoid", "GetState", function() return Enum.HumanoidStateType.Running end)
prop("Humanoid", "MoveDirection", Vector3.zero)
prop("Humanoid", "FloorMaterial", Enum.Material.Grass)

-- remotes with Roblox's serialisation rules
local function wire(v: any, path: string): any
	local ty = typeof(v)
	if ty == "table" then
		assert(getmetatable(v) == nil, "table with a metatable crossed a remote at " .. path)
		local n, strs, max = 0, 0, 0
		for k in v do
			if type(k) == "number" then
				n += 1
				max = math.max(max, k)
			elseif type(k) == "string" then
				strs += 1
			else
				error(`invalid key type {typeof(k)} crossed a remote at {path}`)
			end
		end
		assert(not (n > 0 and strs > 0), "mixed table crossed a remote at " .. path)
		assert(max == n, "array with holes crossed a remote at " .. path)
		local out = {}
		for k, x in v do
			out[k] = wire(x, path .. "." .. tostring(k))
		end
		return out
	end
	assert(ty ~= "function" and ty ~= "thread", ty .. " crossed a remote at " .. path)
	return v
end
local function pack(path: string, ...: any): any
	local a = table.pack(...)
	for i = 1, a.n do
		a[i] = wire(a[i], path .. "[" .. i .. "]")
	end
	return a
end
E.traffic = {} :: { [string]: number }
local function count(name: string) E.traffic[name] = (E.traffic[name] or 0) + 1 end
event("RemoteEvent", "OnServerEvent")
P("RemoteEvent", "OnClientEvent", function(self) return slot(self, "client" .. tostring(current.id or 0), signal) end)
E.clientOf = {} :: { [any]: any } -- player -> client context
M("RemoteEvent", "FireServer", function(self, ...)
	local a = pack(self.Name, ...)
	count(self.Name)
	local from = current.player
	local before = current
	current = SERVER
	slot(self, "OnServerEvent", signal):Fire(from, table.unpack(a, 1, a.n))
	current = before
end)
M("RemoteEvent", "FireClient", function(self, player, ...)
	assert(typeof(player) == "Instance", "FireClient needs a player")
	local a = pack(self.Name, ...)
	count(self.Name)
	local log = E.clientLog[player]
	if log then table.insert(log, { name = self.Name, args = a }) end
	local c = E.clientOf[player]
	if c then slot(self, "client" .. c.id, signal):Fire(table.unpack(a, 1, a.n)) end
end)
E.clientLog = {} :: { [any]: { any } }
M("RemoteEvent", "FireAllClients", function(self, ...)
	for _, p in players do
		self:FireClient(p, ...)
	end
end)
P("RemoteFunction", "OnServerInvoke", function(self)
	return slot(self, "invoke", function() return {} end)[1]
end, function(self, fn)
	slot(self, "invoke", function() return {} end)[1] = fn
end)
M("RemoteFunction", "InvokeServer", function(self, ...)
	local a = pack(self.Name, ...)
	count(self.Name)
	local from, before = current.player, current
	local co, done, out = coroutine.running(), false, nil
	local waiting = false
	current = SERVER
	task.spawn(function()
		local r = table.pack(slot(self, "invoke", function() return {} end)[1](from, table.unpack(a, 1, a.n)))
		out = pack(self.Name .. " result", table.unpack(r, 1, r.n))
		done = true
		if waiting then resume(co) end
	end)
	current = before
	if not done then
		waiting = true
		owner[co] = current
		coroutine.yield()
	end
	return table.unpack(out, 1, out.n)
end)

-- DataStores with switchable failures
E.ds = { data = {}, fail = false, calls = 0, writes = 0 }
local function clone(v: any): any
	if type(v) ~= "table" then
		assert(type(v) ~= "userdata", "userdata cannot be stored")
		return v
	end
	local o = {}
	for k, x in v do
		o[k] = clone(x)
	end
	return o
end
local function storable(v: any, path: string)
	if type(v) ~= "table" then return end
	local n, s = 0, 0
	for k, x in v do
		if type(k) == "number" then
			n += 1
		elseif type(k) == "string" then
			s += 1
		else
			error("bad key at " .. path)
		end
		storable(x, path .. "." .. tostring(k))
	end
	assert(not (n > 0 and s > 0), "DataStore: mixed table at " .. path)
	assert(n == #v, "DataStore: sparse array at " .. path)
end
E.storable = storable
local function openStore(name: string): any
	E.ds.data[name] = E.ds.data[name] or {}
	local d = E.ds.data[name]
	local function guard()
		E.ds.calls += 1
		task.wait(E.ds.latency or 0.05)
		if E.ds.fail then error("502: API Services rejected request") end
	end
	return {
		GetAsync = function(_, k)
			guard()
			return clone(d[k])
		end,
		SetAsync = function(_, k, v)
			guard()
			d[k] = clone(v)
		end,
		UpdateAsync = function(_, k, fn)
			guard()
			local new = fn(clone(d[k]))
			if new == nil then return nil end
			storable(new, k)
			E.ds.writes += 1
			d[k] = clone(new)
			return clone(new)
		end,
		GetSortedAsync = function(_, _, size)
			guard()
			return {
				GetCurrentPage = function()
					local rows = {}
					for k, v in d do
						table.insert(rows, { key = k, value = v })
					end
					table.sort(rows, function(a, b) return a.value > b.value end)
					while #rows > size do
						table.remove(rows)
					end
					return rows
				end,
			}
		end,
	}
end
M("DataStoreService", "GetDataStore", function(_, name)
	if E.ds.off then error("Studio access to APIs is not allowed") end
	return openStore(name)
end)
M("DataStoreService", "GetOrderedDataStore", function(_, name) return openStore(name) end)
M("DataStoreService", "GetRequestBudgetForRequestType", function() return 100 end)

------------------------------------------------------------------ geometry queries (convex shapes as planes)
local function planes(p: any): any
	local s, c = p.Size / 2, p.ClassName
	if c == "WedgePart" then
		local n = Vector3.new(0, s.Z, -s.Y).Unit
		return {
			{ Vector3.new(1, 0, 0), s.X },
			{ Vector3.new(-1, 0, 0), s.X },
			{ Vector3.new(0, -1, 0), s.Y },
			{ Vector3.new(0, 0, 1), s.Z },
			{ n, 0 },
		}
	elseif c == "CornerWedgePart" then
		-- apex above (+X, -Z)
		return {
			{ Vector3.new(0, -1, 0), s.Y },
			{ Vector3.new(1, 0, 0), s.X },
			{ Vector3.new(0, 0, -1), s.Z },
			{ Vector3.new(-s.Y, s.X, 0).Unit, 0 },
			{ Vector3.new(0, s.Z, s.Y).Unit, 0 },
		}
	elseif c == "Part" and p.Shape == Enum.PartType.Cylinder then
		local out = { { Vector3.new(1, 0, 0), s.X }, { Vector3.new(-1, 0, 0), s.X } }
		local r = math.min(s.Y, s.Z)
		for i = 0, 15 do
			local a = i / 16 * math.pi * 2
			table.insert(out, { Vector3.new(0, math.cos(a), math.sin(a)), r })
		end
		return out
	end
	return {
		{ Vector3.new(1, 0, 0), s.X },
		{ Vector3.new(-1, 0, 0), s.X },
		{ Vector3.new(0, 1, 0), s.Y },
		{ Vector3.new(0, -1, 0), s.Y },
		{ Vector3.new(0, 0, 1), s.Z },
		{ Vector3.new(0, 0, -1), s.Z },
	}
end
local CELL = 32
local grid: { [string]: { any } } = {}
local big: { any } = {}
E.dirtyWorld = true
local function index(roots: { any })
	grid, big = {}, {}
	for _, root in roots do
		for _, p in root:GetDescendants() do
			if p:IsA("BasePart") and p.CanQuery then
				local cf = p.CFrame
				local rec = {
					part = p,
					inv = cf:Inverse(),
					cf = cf,
					planes = planes(p),
					ball = p.ClassName == "Part" and p.Shape == Enum.PartType.Ball and p.Size.X / 2 or nil,
				}
				local r = p.Size.Magnitude / 2
				local x0, x1, z0, z1 = (cf.X - r) // CELL, (cf.X + r) // CELL, (cf.Z - r) // CELL, (cf.Z + r) // CELL
				if (x1 - x0) * (z1 - z0) > 120 then
					table.insert(big, rec)
				else
					for x = x0, x1 do
						for z = z0, z1 do
							local k = x .. "," .. z
							grid[k] = grid[k] or {}
							table.insert(grid[k], rec)
						end
					end
				end
			end
		end
	end
	E.dirtyWorld = false
end
E.reindex = index
local function hitPart(rec: any, o: any, d: any, max: number): (number?, any)
	local lo, ld = rec.inv * o, rec.inv.Rotation * d
	if rec.ball then
		local b, c = lo:Dot(ld), lo:Dot(lo) - rec.ball ^ 2
		local q = b * b - c
		if q < 0 or c < 0 then return nil end
		local t = -b - math.sqrt(q)
		if t < 0 or t > max then return nil end
		return t, rec.cf.Rotation * (lo + ld * t).Unit
	end
	local near, far, normal = -math.huge, max, nil
	for _, pl in rec.planes do
		local n, dist = pl[1], pl[2]
		local dn, num = ld:Dot(n), dist - lo:Dot(n)
		if math.abs(dn) < 1e-9 then
			if num < 0 then return nil end
		else
			local t = num / dn
			if dn < 0 then
				if t > near then
					near, normal = t, n
				end
			elseif t < far then
				far = t
			end
			if near > far then return nil end
		end
	end
	if near < 0 or near > max or not normal then return nil end
	return near, rec.cf.Rotation * normal
end
function E.raycast(origin: any, dir: any, filter: ((any) -> boolean)?): any?
	local max = dir.Magnitude
	if max < 1e-6 then return nil end
	local d = dir / max
	local best, bn, brec = max, nil, nil
	local seen = {}
	local function try(rec: any)
		if seen[rec] then return end
		seen[rec] = true
		if filter then
			local alive, pass = pcall(filter, rec.part) -- a part destroyed since the last index is simply not there
			if not alive or not pass then return end
		end
		local t, n = hitPart(rec, origin, d, best)
		if t and t < best then
			best, bn, brec = t, n, rec
		end
	end
	for _, rec in big do
		try(rec)
	end
	local steps = math.ceil(max / (CELL / 2)) + 1
	for i = 0, steps do
		local p = origin + d * math.min(max, i * CELL / 2)
		for ox = -1, 1, 2 do
			for oz = -1, 1, 2 do
				local k = ((p.X + ox * 4) // CELL) .. "," .. ((p.Z + oz * 4) // CELL)
				if grid[k] then
					for _, rec in grid[k] do
						try(rec)
					end
				end
			end
		end
		if brec and best < i * CELL / 2 - CELL then break end
	end
	if not brec then return nil end
	return { Instance = brec.part, Position = origin + d * best, Normal = bn, Distance = best, Material = brec.part.Material }
end
M("WorldRoot", "Raycast", function(self, origin, dir, params)
	if E.dirtyWorld and E.worldRoots then index(E.worldRoots()) end
	local list, include = params and params.FilterDescendantsInstances or {}, params and params.FilterType == Enum.RaycastFilterType.Include
	local hit = E.raycast(origin, dir, function(part)
		local inside = false
		for _, r in list do
			if part == r or part:IsDescendantOf(r) then
				inside = true
				break
			end
		end
		return inside == include
	end)
	return hit
end)
M("WorldRoot", "BulkMoveTo", function(_, parts, cfs)
	assert(#parts == #cfs, "BulkMoveTo length mismatch")
	for i, p in parts do
		pcall(function() p.CFrame = cfs[i] end)
	end
end) -- Roblox accepts destroyed parts here
M("Workspace", "GetServerTimeNow", function() return E.epoch + now end)
prop("Workspace", "CurrentCamera", nil)

------------------------------------------------------------------ script environment
local Random = {}
Random.__index = Random
function Random.new(seed: number?): any
	local r: any = setmetatable({ s = math.floor((seed or math.random(1, 1e9)) % 2147483646) + 1 }, Random)
	for _ = 1, 3 do
		r:NextNumber()
	end
	return r
end
function Random:NextNumber(a: number?, b: number?): number
	self.s = (self.s * 48271) % 2147483647
	local x = self.s / 2147483647
	return a and a + (b - a) * x or x
end
function Random:NextInteger(a: number, b: number): number return math.min(b, a + math.floor(self:NextNumber() * (b - a + 1))) end
function Random:Shuffle(t: any)
	for i = #t, 2, -1 do
		local j = self:NextInteger(1, i)
		t[i], t[j] = t[j], t[i]
	end
end
E.Random = Random
local RaycastParams = {
	new = function()
		return {
			FilterDescendantsInstances = {},
			FilterType = Enum.RaycastFilterType.Exclude,
			IgnoreWater = false,
			RespectCanCollide = false,
			CollisionGroup = "Default",
		}
	end,
}
local TweenInfo = {
	new = function(t, style, dir, rep, rev, delay)
		return { Time = t or 1, RepeatCount = rep or 0, Reverses = rev or false, DelayTime = delay or 0 }
	end,
}
M("TweenService", "Create", function(_, inst, info, goals)
	local done = signal()
	for k in goals do
		local _ = inst[k]
	end -- throws on a property that does not exist
	local tw: any
	tw = {
		Completed = done,
		PlaybackState = Enum.PlaybackState.Begin,
		Instance = inst,
		Play = function()
			tw.run = (tw.run or 0) + 1
			local mine = tw.run
			task.delay(info.Time + info.DelayTime, function()
				if tw.run == mine and info.RepeatCount == 0 then
					for k, v in goals do
						pcall(function() inst[k] = v end)
					end
					done:Fire(Enum.PlaybackState.Completed)
				end
			end)
		end,
		Cancel = function() tw.run = (tw.run or 0) + 1 end,
		Pause = function() end,
		Destroy = function() end,
	}
	return tw
end)
M("TweenService", "GetValue", function(_, a) return a end)

local osx = {
	clock = function() return now end,
	time = function(t: any) return t and os.time(t) or math.floor(E.epoch + now) end,
	date = os.date,
	difftime = os.difftime,
}
E.closers = {} :: { any }
function E.makeRequire(ctx: any, game: any): (any) -> any
	local cache = {}
	local proxy: any = {
		GetService = function(_, name)
			if name == "CollectionService" then return Collection end
			local real = game:GetService(name)
			if name ~= "Players" then return real end
			return setmetatable({}, {
				__index = function(_, k) -- LocalPlayer depends on which simulated machine is asking
					if k == "LocalPlayer" then return current.player end
					local v = real[k]
					return type(v) == "function" and function(_, ...) return v(real, ...) end or v
				end,
			})
		end,
		IsLoaded = function() return true end,
		BindToClose = function(_, fn) table.insert(E.closers, { fn = fn, ctx = current }) end,
		PlaceId = 0,
		JobId = "test",
		PrivateServerId = "",
		GameId = 0,
		Loaded = signal(),
		IsLoaded = function() return true end,
	}
	local G = {}
	-- a few properties have no recorded default in the class database; the real engine starts them like this
	local InstanceNew = {
		new = function(class: string, parent: any?): any
			local i = Instance.new(class)
			if class == "Sound" then i.IsPlaying = false end
			if class == "ScreenGui" then i.AbsoluteSize = E.viewport or roblox.Vector2.new(1180, 762) end
			if parent then i.Parent = parent end
			return i
		end,
	}
	local function envFor(scr: any): any
		local env: any = {
			game = proxy,
			workspace = game:GetService("Workspace"),
			script = scr,
			task = task,
			Enum = Enum,
			Instance = InstanceNew,
			Random = Random,
			RaycastParams = RaycastParams,
			OverlapParams = RaycastParams,
			TweenInfo = TweenInfo,
			os = osx,
			typeof = typeof,
			tick = osx.clock,
			time = osx.clock,
			wait = nil,
			spawn = nil,
			delay = nil,
			_G = G,
			shared = G,
			print = function(...)
				if not E.quiet then print(...) end
			end,
			warn = function(...)
				local t = {}
				for i = 1, select("#", ...) do
					t[i] = tostring((select(i, ...)))
				end
				table.insert(E.warnings, table.concat(t, " "))
				if not E.quiet then print("[WARN]", ...) end
			end,
		}
		for _, n in
			{
				"Vector3",
				"Vector2",
				"CFrame",
				"Color3",
				"UDim",
				"UDim2",
				"Rect",
				"Font",
				"NumberRange",
				"NumberSequence",
				"NumberSequenceKeypoint",
				"ColorSequence",
				"ColorSequenceKeypoint",
				"BrickColor",
				"PhysicalProperties",
				"Ray",
				"Region3",
			}
		do
			env[n] = roblox[n]
		end
		for _, n in
			{
				"math",
				"string",
				"table",
				"coroutine",
				"bit32",
				"utf8",
				"buffer",
				"debug",
				"pcall",
				"xpcall",
				"error",
				"assert",
				"select",
				"type",
				"tostring",
				"tonumber",
				"next",
				"pairs",
				"ipairs",
				"setmetatable",
				"getmetatable",
				"rawget",
				"rawset",
				"rawequal",
				"rawlen",
				"unpack",
				"vector",
			}
		do
			env[n] = getfenv(0)[n]
		end
		return env
	end
	local req
	local function load(scr: any): any
		local env = envFor(scr)
		env.require = req
		local fn = luau.load(
			scr.Source,
			{ debugName = scr:GetFullName(), environment = env, injectGlobals = false, codegenEnabled = E.codegen == true }
		)
		return fn
	end
	req = function(mod: any): any
		assert(typeof(mod) == "Instance" and mod.ClassName == "ModuleScript", "require expects a ModuleScript, got " .. tostring(mod))
		local c = cache[mod]
		if c then
			if c.loading then error("circular require: " .. mod:GetFullName()) end
			return c.value
		end
		cache[mod] = { loading = true }
		local value = load(mod)()
		assert(value ~= nil, mod:GetFullName() .. " returned nothing")
		cache[mod] = { value = value }
		return value
	end
	E.loadScript = load
	return req, load, G
end
function E.renderStep(dt: number)
	for _, b in table.clone(bound) do
		local before = current
		current = b.ctx
		local co = coroutine.create(b.fn)
		owner[co] = b.ctx
		current = before
		resume(co, dt)
	end
end
return E
