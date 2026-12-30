--!nonstrict
-- Draws the powers that live on every Sanctuary's pads, plus synergy light and the collector's glow.
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local PowerModels = require(Shared.Assets.PowerModels)
local Powers = require(Shared.Data.Powers)
local M = {}
local C: any
local pads: { [any]: any } = {}
M.pads = pads
local frame = 0
local function refresh(pad: any)
	local x = pads[pad]
	if not x then return end
	local id, v = pad:GetAttribute("PowerId"), pad:GetAttribute("Variant")
	local key = id and (id .. ":" .. (v or "") .. ":" .. (pad:GetAttribute("Uid") or "")) or nil
	if key == x.key then return end
	if x.view then
		x.view.model:Destroy()
		x.view = nil
	end
	local fresh = x.ready and key ~= nil
	x.key = key
	if id and Powers.byId[id] then
		x.id, x.variant = id, v
		if fresh and x.shown then
			C.Fx.burst(x.at, Powers.byId[id].c1, 12, 14, 0.6, 0.7)
			C.Fx.ring(x.at - Vector3.new(0, 3, 0), Powers.byId[id].c2, 1, 7, 0.6)
		end
	end
end
local function add(pad: any)
	if not pad.PrimaryPart then return end
	pads[pad] = { at = pad.PrimaryPart.CFrame.Position, face = pad.PrimaryPart.CFrame, seed = pad:GetAttribute("Pad") or 1 }
	refresh(pad)
	pads[pad].ready = true
	pad:GetAttributeChangedSignal("PowerId"):Connect(function() refresh(pad) end)
	pad:GetAttributeChangedSignal("Uid"):Connect(function() refresh(pad) end)
end
local parts, cfs = {}, {}
local function step()
	frame += 1
	local cam = workspace.CurrentCamera
	if not cam then return end
	local eye, t = cam.CFrame.Position, os.clock()
	local q = C.State.data and C.State.setting("Quality", 2) or 2
	table.clear(parts)
	table.clear(cfs)
	for pad, x in pads do
		if x.key then
			local d = (x.at - eye).Magnitude
			local show = d < (q >= 2 and 190 or 110)
			x.shown = show
			if show and not x.view then
				x.view = PowerModels.build(x.id, x.variant, { scale = 1.45, light = q >= 3 })
				x.view.model.Parent = C.Renderer.folder
			elseif not show and x.view then
				x.view.model:Destroy()
				x.view = nil
			end
			if x.view and (frame + x.seed) % (d < 70 and 1 or 3) == 0 then
				PowerModels.pose(
					x.view,
					CFrame.new(x.at + Vector3.new(0, math.sin(t * 1.1 + x.seed) * 0.35, 0))
						* CFrame.Angles(0, math.atan2(eye.X - x.at.X, eye.Z - x.at.Z) + math.pi + math.sin(t * 0.5 + x.seed) * 0.3, 0),
					t + x.seed,
					parts,
					cfs
				)
			end
		else
			x.shown = (x.at - eye).Magnitude < 190
		end
	end
	if #parts > 0 then workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged) end
end
function M.mine(): any
	local f = workspace.World:FindFirstChild("Sanctuaries")
	for _, m in f and f:GetChildren() or {} do
		if m:GetAttribute("OwnerId") == C.State.me.UserId then return m end
	end
	return nil
end
function M.init(c: any)
	C = c
	for _, p in CollectionService:GetTagged("SanctuaryPad") do
		add(p)
	end
	CollectionService:GetInstanceAddedSignal("SanctuaryPad"):Connect(function(p)
		task.defer(function()
			if p.Parent then add(p) end
		end)
	end)
	CollectionService:GetInstanceRemovedSignal("SanctuaryPad"):Connect(function(p)
		local x = pads[p]
		if x and x.view then x.view.model:Destroy() end
		pads[p] = nil
	end)
	RunService.RenderStepped:Connect(step)
	c.Net.on("AbilityFx", function(e) -- hunting abilities, seen by everyone in the dimension
		local p = Powers.byId[e.power]
		local at = e.point
		c.Audio.play("ability", 0.85 + (p.index % 6) * 0.08)
		c.Fx.burst(at, p.c1, 12, 22, 0.8, 0.8)
		c.Fx.ring(at, p.c2, 2, 18, 0.7)
		for _, op in p.ability.ops do
			if op.op == "mod" then
				if op.on == "area" then
					c.Fx.dome(at, p.c1, op.r, math.min(op.dur, 3))
				else
					c.Fx.dome(at, p.c1, 6, math.min(op.dur, 3))
				end
				if op.mod == "lift" then
					c.Fx.pillar(at, p.c1, 7, 44, 1.1)
				elseif op.mod == "pull" then
					c.Fx.ring(at, p.c1, op.r or 30, 1, 0.9)
				end
			elseif op.op == "buff" and e.by == c.State.me.UserId then
				for i = 1, 6 do
					c.Fx.home(at, c.Hunt.muzzle, p.c1, 0.7, 0.4 + i * 0.05)
				end
			elseif op.op == "portal" then
				for _, q in { e.a, at } do
					if q then
						c.Fx.dome(q, p.c1, 5, e.stage == 1 and 4 or op.dur)
						c.Fx.disc(q, p.c2, 5, e.stage == 1 and 4 or op.dur, 0.5)
					end
				end
			elseif op.op == "fold" then
				c.Fx.pillar(at, p.c2, 4, 30, 0.8)
			end
		end
		if e.traces then
			for _, tr in e.traces do
				c.Fx.dome(tr.origin, Powers.byId[tr.power].c1, 5, 7)
				c.Fx.text(tr.origin, Powers.byId[tr.power].name, Powers.byId[tr.power].c1, 18)
			end
			if #e.traces == 0 and e.by == c.State.me.UserId then c.Toast.show("No rare power has passed here lately", "info") end
		end
		if e.compass and e.by == c.State.me.UserId then
			c.Toast.show(e.compass.label, "event")
			if e.compass.point then c.Guide.point(e.compass.point, e.compass.label, 14, e.compass.uid) end
		end
	end)
end
return M
