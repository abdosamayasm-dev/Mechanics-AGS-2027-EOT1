--!nonstrict
-- The ring on this device: choosing a power, aiming its three moves, and drawing everybody's moves and statuses.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Combat = require(Shared.Util.CombatRules)
local Powers = require(Shared.Data.Powers)
local Dimensions = require(Shared.Data.DimensionDatabase)
local PowerModels = require(Shared.Assets.PowerModels)
local A = {}
local C: any
local S: any
local V3 = Vector3.new
A.state = { phase = "idle", ends = 0, board = {}, round = 0 } :: any
A.slot = 1
A.cool = {} :: { [string]: any }
local CENTER = Dimensions.byId.Arena.center
local FLOOR = CENTER.Y + 2
local companions: any = nil
local STATUS = {
	freeze = "BFEFFF",
	slow = "8ECBFF",
	root = "7DBE6A",
	lift = "C39BFF",
	burn = "FF9E5E",
	silence = "98A2D4",
	blind = "4A4F7A",
	reverse = "FF8FC0",
	weaken = "B9804A",
	haste = "FFE27A",
}
A.statusColor = STATUS

function A.fighterPos(id: string): Vector3?
	for _, f in A.others(true) do
		if f.id == id then return f.pos end
	end
	return nil
end
-- everybody in the ring, read from replicated attributes
function A.others(all: boolean?): { any }
	local out = {}
	for _, p in Players:GetPlayers() do
		if p:GetAttribute("InArena") and (all or p ~= S.me) then
			local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if root then
				table.insert(
					out,
					{ id = tostring(p.UserId), name = p.DisplayName, pos = root.CFrame.Position, src = p, model = p.Character }
				)
			end
		end
	end
	local folder = workspace.World:FindFirstChild("Arena")
	for _, m in folder and folder:GetChildren() or {} do
		if m:GetAttribute("FighterId") and m.PrimaryPart then
			table.insert(out, { id = m:GetAttribute("FighterId"), name = m.Name, pos = m.PrimaryPart.CFrame.Position, src = m, model = m })
		end
	end
	return out
end
function A.has(status: string): boolean
	return string.find("," .. (S.me:GetAttribute("Status") or "") .. ",", "," .. status .. ",", 1, true) ~= nil
end
function A.reversed(): boolean return A.has("reverse") end
function A.powers(): { [number]: any } return S.loadout() end
function A.pick(slot: number)
	if S.loadout()[slot] then
		A.slot = slot
		C.Audio.play("tap")
		C.Hud.mode()
	end
end
-- where the crosshair meets the ring floor, pulled toward a rival who is almost under it
function A.aim(): (Vector3, Vector3)
	local _, root = C.Hunt.character()
	local cam = workspace.CurrentCamera.CFrame
	local me = root and root.CFrame.Position or CENTER
	local look, from = cam.LookVector, cam.Position
	local point
	if look.Y < -0.02 then
		local k = (FLOOR + 3 - from.Y) / look.Y
		point = from + look * math.min(k, 260)
	else
		point = from + look * 160
	end
	local best, score = nil, 0.2 + 0.12 * (C.State.setting("AimAssist", 6) / 10)
	for _, f in A.others() do
		if not f.src:GetAttribute("Down") then
			local v = f.pos - from
			local a = math.acos(math.clamp(v.Unit:Dot(look), -1, 1))
			if a < score then
				best, score = f, a
			end
		end
	end
	if best then point = best.pos end
	A.target = best
	local v = point - me
	return point, v.Magnitude > 0.1 and v.Unit or look
end
function A.cooldown(slot: number, index: number): (number, number)
	local c = A.cool[slot .. ":" .. index]
	local left = c and c.t1 - os.clock() or 0
	if left <= 0 then return 0, 0 end
	return left, left / (c.t1 - c.t0)
end
function A.move(index: number)
	if not S.inArena() or C.App.isOpen() then return end
	local l = S.loadout()[A.slot]
	if not l then
		for s in S.loadout() do
			A.slot = s
		end
		l = S.loadout()[A.slot]
	end
	if not l then return end
	if A.state.phase ~= "round" then
		C.Hud.reason("Next round is starting")
		return
	end
	if S.me:GetAttribute("Down") then return end
	local m = Combat.move(l.power.id, index)
	if A.cooldown(A.slot, index) > 0 then
		C.Audio.play("deny")
		return
	end
	if m.ult and (S.me:GetAttribute("Ult") or 0) < Combat.UltNeed then
		C.Hud.reason("Ultimate is still charging")
		C.Audio.play("deny")
		return
	end
	if A.has("silence") and index > 1 then
		C.Hud.reason("Silenced: strikes only")
		return
	end
	if A.has("freeze") or A.has("lift") then
		C.Hud.reason("You can't act for a moment")
		return
	end
	local point, dir = A.aim()
	A.cool[A.slot .. ":" .. index] = { t0 = os.clock(), t1 = os.clock() + m.cooldown }
	C.Audio.play(index == 3 and "ultimate" or "strike", 0.85 + (Powers.byId[l.power.id].index % 7) * 0.07)
	C.Net.send("ArenaMove", A.slot, index, point, dir)
end
function A.join()
	C.App.close()
	C.Hud.flash("The Resonance Arena")
	A.cool = {}
	local res = C.Net.act("ArenaJoin")
	if res.ok then
		A.slot = 1
		for s in S.loadout() do
			if not S.loadout()[A.slot] or s < A.slot then A.slot = s end
		end
		C.Hud.mode()
	end
end
function A.leave()
	C.App.close()
	C.Net.act("ArenaLeave")
	C.Hud.mode()
end

------------------------------------------------------------------ drawing moves
local ARCH: { [string]: (any, Color3, Color3) -> () } = {}
function ARCH.bolt(e, a, b) C.Fx.bolt(e.from, e.dir, e.speed or 150, e.range, a, 2.4) end
function ARCH.volley(e, a, b)
	for i = -1, 1 do
		task.delay(
			(i + 1) * 0.09,
			C.Fx.bolt,
			e.from,
			CFrame.Angles(0, i * 0.07, 0) * e.dir,
			e.speed or 140,
			e.range,
			i == 0 and a or b,
			1.7
		)
	end
end
function ARCH.beam(e, a, b)
	C.Fx.beam(e.from, e.from + e.dir * e.range, a, 3.4, 0.4)
	C.Fx.beam(e.from, e.from + e.dir * e.range, Color3.new(1, 1, 1), 1.1, 0.3)
end
function ARCH.cone(e, a, b)
	for i = -3, 3 do
		local d = CFrame.Angles(0, i * 0.24, 0) * V3(e.dir.X, 0, e.dir.Z).Unit
		C.Fx.beam(e.from, e.from + d * e.range, i % 2 == 0 and a or b, 2, 0.35)
	end
end
function ARCH.nova(e, a, b)
	C.Fx.ring(V3(e.pos.X, FLOOR + 0.6, e.pos.Z), a, 2, e.radius, 0.5)
	C.Fx.dome(e.pos, b, e.radius * 0.8, 0.5)
end
function ARCH.blast(e, a, b)
	local at = V3(e.pos.X, FLOOR + 0.4, e.pos.Z)
	C.Fx.disc(at, a, e.radius, 0.7, 0.55)
	task.delay(0.7, function()
		C.Fx.pillar(at, a, e.radius * 0.6, 60, 0.45)
		C.Fx.ring(at, b, 2, e.radius, 0.45)
		C.Fx.burst(at, b, 12, 40, 1.2, 0.7, 40)
		C.Fx.shake(0.25)
	end)
end
function ARCH.field(e, a, b)
	C.Fx.disc(V3(e.pos.X, FLOOR + 0.4, e.pos.Z), a, e.radius, 3.8, 0.6)
	C.Fx.dome(V3(e.pos.X, FLOOR, e.pos.Z), b, e.radius, 3.8)
end
function ARCH.trap(e, a, b) C.Fx.disc(V3(e.from.X, FLOOR + 0.35, e.from.Z), a, 3, 14, 0.72) end
function ARCH.mark(e, a, b) C.Fx.ring(V3(e.pos.X, FLOOR + 0.5, e.pos.Z), a, 8, 1, 0.5) end
function ARCH.pull(e, a, b)
	local at = V3(e.pos.X, FLOOR + 0.5, e.pos.Z)
	C.Fx.ring(at, a, e.radius, 1, 0.6)
	C.Fx.ring(at, b, e.radius * 0.7, 1, 0.8)
	C.Fx.dome(at + V3(0, 3, 0), a, 4, 0.8)
end
function ARCH.dash(e, a, b)
	local d = V3(e.dir.X, 0, e.dir.Z).Unit
	for i = -1, 1 do
		C.Fx.beam(e.from + V3(0, i * 1.4, 0), e.from + d * e.range + V3(0, i * 1.4, 0), i == 0 and a or b, 1.2, 0.4)
	end
end
function ARCH.leap(e, a, b)
	local at = V3(e.pos.X, FLOOR + 0.5, e.pos.Z)
	C.Fx.ring(at, a, 2, e.radius, 0.5)
	C.Fx.burst(at, b, 12, 30, 1.1, 0.6, 30)
	C.Fx.shake(0.2)
end
function ARCH.blink(e, a, b)
	C.Fx.burst(e.from, a, 12, 18, 0.8, 0.5)
	C.Fx.burst(e.from + V3(e.dir.X, 0, e.dir.Z).Unit * e.range, b, 12, 18, 0.8, 0.5)
end
function ARCH.shield(e, a, b)
	for i = 0, 5 do
		task.delay(i, function()
			local p = A.fighterPos(e.id)
			if p then C.Fx.dome(p, a, 5, 1.05, i == 0) end
		end)
	end
end
function ARCH.heal(e, a, b)
	C.Fx.pillar(V3(e.from.X, FLOOR, e.from.Z), Color3.fromHex("86EBAA"), 4, 16, 0.8)
	for i = 1, 8 do
		C.Fx.home(e.from + V3(math.cos(i) * 10, 2, math.sin(i) * 10), function() return A.fighterPos(e.id) or e.from end, a, 0.8, 0.6)
	end
end
function ARCH.wall(e, a, b) C.Fx.burst(e.from + V3(e.dir.X, 0, e.dir.Z).Unit * 12, a, 14, 24, 1.2, 0.6) end
function ARCH.summon(e, a, b) C.Fx.ring(V3(e.from.X, FLOOR + 0.5, e.from.Z), a, 1, 10, 0.6) end
A.ARCH = ARCH
local function onFx(e: any)
	local p = e.power and Powers.byId[e.power]
	local a, b = p and p.c1 or C.U.T.cyan, p and p.c2 or C.U.T.white
	if e.kind == "self" then
		if e.err and e.err ~= "Recharging" then
			A.cool[e.slot .. ":" .. e.index] = nil
			C.Hud.reason(e.err)
		end
	elseif e.kind == "hit" then
		local mine = e.by == tostring(S.me.UserId)
		local me = e.id == tostring(S.me.UserId)
		C.Fx.burst(e.pos, me and C.U.T.bad or C.U.T.white, 5, 16, 0.6, 0.35)
		if mine and e.amount > 0 then
			C.Fx.text(e.pos, tostring(e.amount), C.U.T.gold, 24)
			C.Hud.hit("hit")
			C.Audio.play("hit", 0.9)
		end
		if me then
			C.Fx.shake(0.35)
			C.Hud.hurt()
			C.Audio.play("hurt")
		end
	elseif e.kind == "fade" then
		C.Fx.burst(e.pos, a, 18, 26, 1, 0.9)
		C.Fx.pillar(V3(e.pos.X, FLOOR, e.pos.Z), a, 3, 40, 0.8)
		C.Audio.play("fade")
		C.Hud.feed(`{e.byName}  ›  {e.who}`, a)
	elseif e.kind == "marked" then
		for i = 0, 6 do
			task.delay(i * e.dur / 7, function()
				local q = A.fighterPos(e.id)
				if q then C.Fx.ring(q + V3(0, 5, 0), a, 3.4 - i * 0.4, 0.5, 0.25) end
			end)
		end
		task.delay(e.dur, function()
			local q = A.fighterPos(e.id)
			if q then
				C.Fx.pillar(q - V3(0, 3, 0), a, 4, 40, 0.4)
				C.Fx.burst(q, b, 12, 30, 1, 0.5)
			end
		end)
	elseif e.kind == "zap" then
		C.Fx.beam(e.from + V3(0, 5, 0), e.pos, a, 0.9, 0.25)
		C.Fx.burst(e.pos, b, 4, 14, 0.6, 0.3)
	elseif ARCH[e.kind] then
		ARCH[e.kind](e, a, b)
		if e.name then
			C.Hud.feed(e.name, a, true)
			C.Fx.shake(0.2)
		end
	end
end

local tags: { [any]: any } = {}
local function nameplates()
	local seen = {}
	if S.dim() == "Arena" then
		for _, f in A.others() do
			seen[f.src] = true
			local t = tags[f.src]
			if not t or t.g.Adornee == nil or t.model ~= f.model then
				if t then t.g:Destroy() end
				local g = Instance.new("BillboardGui")
				g.Size, g.StudsOffsetWorldSpace, g.AlwaysOnTop, g.LightInfluence, g.MaxDistance =
					UDim2.fromOffset(120, 34), V3(0, 5.4, 0), true, 0, 320
				C.U.text(g, f.name, { size = 14, weight = "heavy", align = "Center", w = UDim2.new(1, 0, 0, 18), shadow = true })
				local _, fill = C.U.bar(g, 1, C.U.T.good, { size = UDim2.new(1, 0, 0, 8), pos = UDim2.fromOffset(0, 20) })
				g.Adornee, g.Parent = f.model:FindFirstChild("HumanoidRootPart") or f.model.PrimaryPart, C.Fx.folder
				t = { g = g, fill = fill, model = f.model }
				tags[f.src] = t
			end
			local r = f.src:GetAttribute("Resolve") or 0
			t.fill.Size = UDim2.fromScale(math.clamp(r / Combat.MaxResolve, 0, 1), 1)
			t.fill.BackgroundColor3 = (f.src:GetAttribute("Shield") or 0) > 0 and C.U.T.cyan or r < 150 and C.U.T.bad or C.U.T.good
			t.g.Enabled = not f.src:GetAttribute("Down")
			local list = f.src:GetAttribute("Status") or ""
			if list ~= "" and math.random() < 0.25 then
				local s = string.split(list, ",")
				C.Fx.burst(f.pos + V3(0, 1, 0), Color3.fromHex(STATUS[s[math.random(1, #s)]] or "FFFFFF"), 2, 7, 0.7, 0.5)
				if string.find(list, "freeze") and not (t.ice and t.ice > os.clock()) then
					t.ice = os.clock() + 1
					C.Fx.dome(f.pos, Color3.fromHex("BFEFFF"), 4, 1, false)
				end
			end
		end
	end
	for src, t in tags do
		if not seen[src] then
			t.g:Destroy()
			tags[src] = nil
		end
	end
end
-- your equipped powers float beside you, so rivals and friends can see what you raised
local function companion(dt: number)
	local on = S.inArena()
	if not on then
		if companions then
			for _, v in companions.views do
				v.model:Destroy()
			end
			companions = nil
		end
		return
	end
	local sig = ""
	for s, l in S.loadout() do
		sig ..= s .. l.power.id .. (l.inst.v or "")
	end
	if companions and companions.sig ~= sig then
		for _, v in companions.views do
			v.model:Destroy()
		end
		companions = nil
	end
	if not companions then
		companions = { sig = sig, views = {} }
		for s, l in S.loadout() do
			local v = PowerModels.build(l.power.id, l.inst.v, { scale = 0.55, light = false, aura = false })
			v.model.Parent = C.Fx.folder
			companions.views[s] = v
		end
	end
	local _, root = C.Hunt.character()
	if not root then return end
	local t = os.clock()
	for s, v in companions.views do
		local lead = s == A.slot
		local at = root.CFrame * V3((s - 2) * 2.6, lead and 3.6 or 2.8, lead and 0.4 or 1.6) + V3(0, math.sin(t * 2 + s) * 0.25, 0)
		v.at = v.at and (v.at :: Vector3):Lerp(at, math.min(1, dt * 10)) or at
		PowerModels.pose(v, CFrame.new(v.at) * CFrame.Angles(0, C.Hunt.yaw, 0), t)
	end
end
function A.init(c: any)
	C, S = c, c.State
	c.Net.on("ArenaState", function(st)
		local before = A.state
		A.state = st
		if S.data == nil then return end
		if S.inArena() and st.phase ~= before.phase then
			if st.phase == "round" then
				c.Audio.play("bell")
				A.cool = {}
				c.Hud.feed("Round " .. st.round, c.U.T.gold, true)
			end
			if st.phase == "intermission" and before.phase == "round" then
				c.Audio.play("victory")
				c.Hud.results(before.board)
			end
		end
		if c.App.openId == "Arena" then c.App.refresh() end
	end)
	c.Net.on("ArenaFx", onFx)
	S.me:GetAttributeChangedSignal("InArena"):Connect(function() c.Hud.mode() end)
	local acc = 0
	RunService.RenderStepped:Connect(function(dt)
		companion(dt)
		acc += dt
		if acc > 0.1 then
			acc = 0
			nameplates()
		end
	end)
end
return A
