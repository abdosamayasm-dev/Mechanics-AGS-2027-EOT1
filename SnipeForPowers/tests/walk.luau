-- Can a person actually get there? Floods outwards from every landing point over the real geometry with a walking, jumping hunter,
-- then checks shops, landmarks and hidden places. (No physics engine: a step is a height difference a jump can clear, with head room.)
local process = require("@lune/process")
local S = require("../tools/sim")
local T = require("./lib/t")
local E, V3 = S.E, S.E.roblox.Vector3.new
T.suite("walk")
S.boot(process.args[1])
S.serverBoot()
local Dims, Secrets = S.shared("Data/DimensionDatabase"), S.shared("Data/SecretDatabase")
S.ws:Raycast(V3(0, 0, 0), V3(0, 1, 0)) -- builds the index
local STEP = 4
local memo = {}
local function solid(p)
	local v = memo[p]
	if v == nil then
		v = p.CanCollide
		memo[p] = v
	end
	return v
end
local function flood(def, start)
	local up = 50 * 50 / (2 * def.gravity) * 0.9 -- JumpPower 50, as set in StarterPlayer
	local seen, queue, head = {}, {}, 1
	local function add(x, z, y)
		local k = x .. "," .. z .. "," .. math.floor(y / 5)
		if not seen[k] then
			seen[k] = V3(x, y, z)
			table.insert(queue, seen[k])
		end
	end
	local g = E.raycast(start + V3(0, 3, 0), V3(0, -40, 0), solid)
	if not g then return {} end
	local sx, sz = math.floor(start.X / STEP) * STEP, math.floor(start.Z / STEP) * STEP
	add(sx, sz, g.Position.Y)
	while head <= #queue and head < 30000 do
		local p = queue[head]
		head += 1
		for _, d in { { STEP, 0 }, { -STEP, 0 }, { 0, STEP }, { 0, -STEP } } do
			local x, z = p.X + d[1], p.Z + d[2]
			local eye = p + V3(0, up + 2, 0)
			-- jump up, move across, come down
			if not E.raycast(p + V3(0, 1, 0), V3(0, 5, 0), solid) then
				for _, h in { 2.5, up + 1 } do
					local from = p + V3(0, h, 0)
					if h > 3 and E.raycast(p + V3(0, 1, 0), V3(0, h + 3, 0), solid) then break end
					if not E.raycast(from, V3(d[1], 0, d[2]), solid) then
						local down = E.raycast(V3(x, from.Y, z), V3(0, -45, 0), solid)
						if down and down.Normal.Y > 0.6 then
							add(x, z, down.Position.Y)
							break
						end
					end
				end
			end
		end
	end
	return queue
end
local function near(q, at, r)
	local best = math.huge
	for _, p in q do
		best = math.min(best, (p + V3(0, 3, 0) - at).Magnitude)
	end
	return best <= r, best
end
local places = {}
for _, p in S.ws:GetDescendants() do
	if p:HasTag("Secret") then
		local id = p:GetAttribute("SecretId")
		places[id] = places[id] or {}
		table.insert(places[id], p)
	end
end
for i, def in Dims.list do
	if process.args[2] and i ~= tonumber(process.args[2]) then continue end
	local q = flood(def, def.center + def.landing)
	T.ok(#q > 250, def.name .. " has room to walk", #q)
	T.note(string.format("%-20s %5d spots of %d studs reachable on foot", def.name, #q, STEP))
	for _, s in Secrets.list do
		if s.dim == def.id then
			for k, p in places[s.id] or {} do
				local ok, d = near(q, p.CFrame.Position, math.max(p.Size.X, p.Size.Z) / 2 + 7)
				T.ok(ok, `{s.id} {k} can be reached on foot`, string.format("closest %.0f studs", d))
			end
		end
	end
	for _, z in def.zones do
		local ok, d = near(q, def.center + z.offset, 170)
		T.ok(ok, `{z.name} is within range of a place to stand`, d)
	end
	if def.id == "Nexus" then
		for _, p in S.ws:GetDescendants() do
			if p:IsA("ProximityPrompt") and p.Parent:IsA("BasePart") and p:IsDescendantOf(S.ws.World) then
				local at = p.Parent.CFrame.Position
				if (at - def.center).Magnitude < 500 then
					local ok, d = near(q, at, 14)
					T.ok(ok, `prompt {p.ObjectText} {p.ActionText} is reachable`, string.format("closest %.0f", d))
				end
			end
		end
	end
end
T.finish(E)
