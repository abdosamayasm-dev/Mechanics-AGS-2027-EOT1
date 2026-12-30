--!nonstrict
--[[ Everything that makes a place feel alive on this device: sky and light per dimension, gravity, ambient motion of tagged
	parts, characters that look at you, gates, prompts, shootable-node feedback, falling dream fragments. ]]
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Prompts = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Dimensions = require(Shared.Data.DimensionDatabase)
local Events = require(Shared.Data.EventDatabase)
local Npcs = require(Shared.Data.NpcDatabase)
local W = {}
local C: any
local S: any
W.phaseUntil = 0
W.event = { active = false } :: any
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local sin = math.sin
local air: any, grade: any, bloom: any, rays: any, sky: any

------------------------------------------------------------------ light
local function look(): (any, any)
	local def = Dimensions.byId[S.dim()] or Dimensions.byId.Nexus
	local e = W.event.active and Events.byId[W.event.id]
	return def, e and table.find(e.dims, def.id) and e.extra or {}
end
function W.gravity(): number
	local def, extra = look()
	return extra.gravity or def.gravity or 150
end
function W.apply(instant: boolean?)
	local def, extra = look()
	local l = def.look
	local q = S.data and S.setting("Quality", 2) or 2
	local info = TweenInfo.new(instant and 0.01 or 1.4)
	local function to(x: any, goal: any) TweenService:Create(x, info, goal):Play() end
	Lighting.ClockTime = extra.clock or l.clock
	Lighting.GlobalShadows = q >= 2
	to(Lighting, { Ambient = l.ambient, OutdoorAmbient = l.outdoor, Brightness = l.brightness })
	to(air, { Density = q >= 2 and l.density or l.density * 0.7, Haze = l.haze, Color = l.fog, Decay = l.decay })
	to(grade, { TintColor = l.tint, Saturation = l.sat, Contrast = 0.06 })
	to(bloom, { Intensity = l.bloom })
	bloom.Enabled, rays.Enabled = q >= 2, q >= 3
	sky.StarCount = l.stars
	workspace.Gravity = W.gravity()
end

------------------------------------------------------------------ ambient motion
local items: { [any]: any } = {}
local TAGS = { "Bob", "Sway", "Orbit", "Hand", "Pulse", "Spin", "SpinModel", "SwingModel" }
local function anchorOf(inst: any): any -- nearest ancestor model with a primary part: orbits are written in its space
	local a = inst.Parent
	while a and a ~= workspace do
		if a:IsA("Model") and a.PrimaryPart then return a.PrimaryPart end
		a = a.Parent
	end
	return nil
end
local function add(inst: any, tag: string)
	local x = items[inst]
	if not x then
		x = { fns = {}, seed = math.random() * 6 }
		if inst:IsA("Model") then
			local pp = inst.PrimaryPart
			if not pp then return end
			x.model, x.base, x.parts = pp, pp.CFrame, {}
			for _, p in inst:GetDescendants() do
				if p:IsA("BasePart") then table.insert(x.parts, { p = p, off = pp.CFrame:ToObjectSpace(p.CFrame) }) end
			end
		else
			x.base = inst.CFrame
		end
		x.home = x.base.Position
		items[inst] = x
	end
	local function n(k: string, d: any): any
		local v = inst:GetAttribute(k)
		if v == nil then return d end
		return v
	end
	local speed, amp, seed = n("Speed", 1), n("Amp", 0.3), x.seed
	if tag == "Bob" then
		x.fns.a = function(cf, t) return cf + V3(0, sin(t * speed + seed) * amp, 0) end
	elseif tag == "Sway" then
		x.fns.b = function(cf, t) return cf * ANG(0, 0, sin(t * speed + seed) * amp) end
	elseif tag == "Spin" then
		x.fns.c = function(cf, t) return cf * ANG(0, t * speed, 0) end
	elseif tag == "Hand" then
		local hub, axis = n("Hub", Vector3.zero), n("Axis", V3(0, 1, 0))
		x.fns.d = function(cf, t) return cf * CF(hub) * CFrame.fromAxisAngle(axis, t * speed) * CF(-hub) end
	elseif tag == "Orbit" then
		local pp = anchorOf(inst)
		local center = pp
				and pp.CFrame * CF(
					n("Pivot", Vector3.zero) - (pp.Name == "Root" and V3(0, pp.Size.Y == 1 and -0.5 or 2.5, 0) or Vector3.zero)
				)
			or CF(n("Pivot", Vector3.zero))
		local rel = center:ToObjectSpace(x.base)
		x.fns.e = function(_, t) return center * ANG(0, t * speed, 0) * rel end
	elseif tag == "SpinModel" then
		local cylinder = x.model:IsA("Part") and x.model.Shape == Enum.PartType.Cylinder
		x.fns.f = function(cf, t) return cf * (cylinder and ANG(t * speed, 0, 0) or ANG(0, t * speed, 0)) end
	elseif tag == "SwingModel" then
		local phase = n("Phase", 0)
		x.fns.g = function(cf, t) return cf * ANG(0, 0, sin(t * speed + phase) * amp) end
	elseif tag == "Pulse" then
		x.pulse = { n("Low", 0.2), n("High", 0.7), speed }
	end
end
W.add = add
W.items = items
local near: { any } = {}
local cursor, frame = 0, 0
local ORDER = { "e", "f", "g", "d", "c", "b", "a" }
local parts, cfs = {}, {}
local function ambient()
	frame += 1
	local cam = workspace.CurrentCamera
	if not cam then return end
	local q = S.data and S.setting("Quality", 2) or 2
	local still = C.U.reduced()
	if os.clock() - cursor > 0.8 then
		cursor = os.clock()
		table.clear(near)
		local eye, reach = cam.CFrame.Position, q >= 3 and 380 or q >= 2 and 260 or 140
		for inst, x in items do
			if (x.home - eye).Magnitude < reach + (x.parts and 90 or 0) then
				x.inst = inst
				table.insert(near, x)
			end
		end
	end
	if still or (q < 2 and frame % 3 ~= 0) then return end
	table.clear(parts)
	table.clear(cfs)
	local t = workspace:GetServerTimeNow() % 86400
	for _, x in near do
		if x.gone then continue end
		if next(x.fns) then
			local cf = x.base
			for _, k in ORDER do
				local f = x.fns[k]
				if f then cf = f(cf, t) end
			end
			if x.parts then
				for _, p in x.parts do
					table.insert(parts, p.p)
					table.insert(cfs, cf * p.off)
				end
			else
				table.insert(parts, x.inst)
				table.insert(cfs, cf)
			end
		end
		if x.pulse and frame % 2 == 0 then
			local p = x.pulse
			x.inst.Transparency = p[1] + (p[2] - p[1]) * (0.5 + 0.5 * sin(t * p[3] + x.seed))
		end
	end
	if #parts > 0 then workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged) end
end

------------------------------------------------------------------ people turn to look at you
local people: { [any]: any } = {}
local function watch(m: any)
	local pp = m.PrimaryPart
	if not pp then return end
	local list = {}
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then table.insert(list, { p = p, off = pp.CFrame:ToObjectSpace(p.CFrame) }) end
	end
	people[m] = {
		base = pp.CFrame,
		list = list,
		yaw = 0,
		float = Npcs.byId[m:GetAttribute("Npc")] and Npcs.byId[m:GetAttribute("Npc")].shape == "robot",
	}
	local x = people[m]
	if m:GetAttribute("Npc") == "Blaze" and x.list[1] == nil then people[m] = nil end
end
local function peopleStep(dt: number)
	local _, root = C.Hunt.character()
	if not root then return end
	local t = os.clock()
	for _, x in people do
		local v = root.CFrame.Position - x.base.Position
		if v.Magnitude < 90 then
			local want = 0
			if v.Magnitude < 26 then
				local l = x.base:VectorToObjectSpace(V3(v.X, 0, v.Z))
				want = math.clamp(math.atan2(-l.X, -l.Z), -1.3, 1.3)
			end
			x.yaw += (want - x.yaw) * math.min(1, dt * 5)
			local cf = x.base * CF(0, x.float and sin(t * 1.6) * 0.3 or math.abs(sin(t * 1.3)) * 0.05, 0) * ANG(0, x.yaw, 0)
			for _, p in x.list do
				p.p.CFrame = cf * p.off
			end
		end
	end
end

------------------------------------------------------------------ travel and prompts
function W.travel(id: string)
	local def = Dimensions.byId[id]
	if not S.data.dims[id] then
		C.App.open("Travel", id)
		return
	end
	C.App.close()
	C.Hunt.unscope()
	C.Hud.flash(def.name)
	C.Net.act("Travel", id)
end
function W.home()
	if S.inArena() then
		C.Arena.leave()
		return
	end
	C.App.close()
	C.Hunt.unscope()
	C.Hud.flash("Your Sanctuary")
	C.Net.act("Home")
end
local function triggered(prompt: any)
	if C.App.isOpen() or C.Dialogue.isOpen() then return end
	local a = prompt:GetAttributes()
	if a.Npc then
		C.Dialogue.talk(a.Npc)
	elseif a.Gate then
		if a.Gate == "Home" then
			W.home()
		else
			W.travel(a.Gate)
		end
	elseif a.Screen then
		C.App.open(a.Screen)
	elseif a.Arena then
		C.App.open("Arena")
	elseif a.Encounter then
		C.App.open("Events", a.Encounter)
	end
end
W.triggered = triggered
local gates: { [any]: string } = {}
local function paintGates()
	if not S.data then return end
	for pane, id in gates do
		local open = S.data.dims[id] == true
		pane.Color = open and Dimensions.byId[id].look.fog or Color3.fromRGB(58, 60, 92)
		pane.Material = open and Enum.Material.Neon or Enum.Material.SmoothPlastic
	end
end

------------------------------------------------------------------ dream fragments
local fragments: { [string]: any } = {}
local fragmentFolder: any
local K = require(Shared.Assets.Kit)
local function drawFragments(list: { any }?)
	local want = {}
	for _, f in list or {} do
		if f.dim == S.dim() then
			want[f.id] = true
			if not fragments[f.id] then
				local m = K.model("Fragment", fragmentFolder)
				for _, p in K.gem(m, 1.8, 2, 1.4, CF(f.pos + V3(0, 2, 0)), Color3.fromHex("F6B6FF"), K.Neon) do
					p.CanCollide, p.CanQuery = false, false
				end
				K.light(m:FindFirstChildWhichIsA("BasePart"), Color3.fromHex("F6B6FF"), 16, 1)
				fragments[f.id] = { m = m, pos = f.pos }
			end
		end
	end
	for id, f in fragments do
		if not want[id] then
			if list then
				C.Fx.burst(f.pos + V3(0, 2, 0), Color3.fromHex("F6B6FF"), 8, 14, 0.5, 0.6)
				C.Audio.play("collect")
			end
			f.m:Destroy()
			fragments[id] = nil
		end
	end
end

function W.init(c: any)
	C, S = c, c.State
	air, grade, bloom, rays, sky =
		Instance.new("Atmosphere"),
		Instance.new("ColorCorrectionEffect"),
		Instance.new("BloomEffect"),
		Instance.new("SunRaysEffect"),
		Instance.new("Sky")
	bloom.Size, bloom.Threshold, rays.Intensity, rays.Spread = 22, 1.35, 0.06, 0.7
	for _, x in { air, grade, bloom, rays, sky } do
		x.Name = "SFP_" .. x.ClassName
		x.Parent = Lighting
	end
	fragmentFolder = Instance.new("Folder")
	fragmentFolder.Name, fragmentFolder.Parent = "ClientFragments", workspace
	W.apply(true)
	S.dimension:Connect(function(id)
		W.apply(false)
		drawFragments(W.event.fragments)
		local d = Dimensions.byId[id]
		C.Hud.place(d)
	end)
	for _, tag in TAGS do
		for _, inst in CollectionService:GetTagged(tag) do
			add(inst, tag)
		end
		CollectionService:GetInstanceAddedSignal(tag):Connect(function(inst)
			task.defer(function()
				if inst.Parent then add(inst, tag) end
			end)
		end)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(function(inst)
			if items[inst] then
				items[inst].gone = true
				items[inst] = nil
			end
		end)
	end
	for _, m in CollectionService:GetTagged("Npc") do
		watch(m)
	end
	CollectionService:GetInstanceAddedSignal("Npc"):Connect(function(m)
		task.delay(0.3, function()
			if m.Parent then watch(m) end
		end)
	end)
	CollectionService:GetInstanceRemovedSignal("Npc"):Connect(function(m) people[m] = nil end)
	for _, p in CollectionService:GetTagged("GatePane") do
		gates[p] = p:GetAttribute("Gate")
	end
	CollectionService:GetInstanceAddedSignal("GatePane"):Connect(function(p)
		gates[p] = p:GetAttribute("Gate")
		paintGates()
	end)
	CollectionService:GetInstanceRemovedSignal("GatePane"):Connect(function(p) gates[p] = nil end)
	S.changed:Connect(function(k)
		if k.dims then paintGates() end
		if k.settings then W.apply(true) end
	end)
	Prompts.PromptTriggered:Connect(function(prompt) triggered(prompt) end)
	RunService.RenderStepped:Connect(function(dt)
		ambient()
		peopleStep(dt)
	end)
	c.Net.on("EventState", function(e)
		local was = W.event
		W.event = e
		W.apply(false)
		drawFragments(e.active and e.fragments or nil)
		if e.active and not (was.active and was.id == e.id) then
			local def = Events.byId[e.id]
			c.Toast.show(`{def.name} has begun. {def.text}`, "event")
			c.Audio.play("bell")
		end
		c.Hud.event()
		if c.App.openId == "Events" then c.App.refresh() end
	end)
	c.Net.on("NodeFx", function(n)
		local T = c.U.T
		local color = n.kind == "prism" and T.purple or n.kind == "bell" and T.gold or n.kind == "phase" and T.bad or T.cyan
		c.Fx.ring(n.pos, color, 2, n.kind == "target" and 5 or 24, 0.7)
		c.Fx.burst(n.pos, color, 10, 18, 0.5, 0.6)
		c.Audio.play(n.kind == "bell" and "bell" or "node")
		if n.kind == "phase" then W.phaseUntil = workspace:GetServerTimeNow() + 10 end
		if n.cooldown and n.cooldown > 1 then c.Fx.disc(n.pos, color, 4, math.min(n.cooldown, 9), 0.8) end
	end)
end
function W.ready()
	paintGates()
	W.apply(true)
end
return W
