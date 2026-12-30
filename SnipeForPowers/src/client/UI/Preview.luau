--!nonstrict
-- 3D pictures inside the interface: real models in ViewportFrames, no image uploads needed.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local PowerModels = require(Shared.Assets.PowerModels)
local WeaponModels = require(Shared.Assets.WeaponModels)
local DecorModels = require(Shared.Assets.DecorModels)
local CharacterModels = require(Shared.Assets.CharacterModels)
local Npcs = require(Shared.Data.NpcDatabase)
local P = {}
local live: { any } = {}
local C: any
local function frame(parent: any, eye: Vector3, at: Vector3, fov: number, light: Color3?): (any, any)
	local v = Instance.new("ViewportFrame")
	v.Name, v.Size, v.BackgroundTransparency, v.ZIndex = "Preview", UDim2.fromScale(1, 1), 1, 2
	v.Ambient, v.LightColor, v.LightDirection =
		Color3.fromRGB(170, 170, 200), light or Color3.fromRGB(255, 250, 240), Vector3.new(0.5, -1, 0.8)
	local cam = Instance.new("Camera")
	cam.CFrame, cam.FieldOfView = CFrame.lookAt(eye, at), fov
	cam.Parent = v
	v.CurrentCamera = cam
	v.Parent = parent
	return v, cam
end
-- move the camera along its own axis until the whole model is inside the picture
local function fit(v: any, model: any, aspect: number)
	local cam = v:FindFirstChildOfClass("Camera")
	local look = cam.CFrame
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 0.98 then
			local cf, s = look:ToObjectSpace(p.CFrame), p.Size / 2
			local r, u, b = cf.RightVector, cf.UpVector, cf.LookVector
			local e = Vector3.new(
				math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(b.X) * s.Z,
				math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(b.Y) * s.Z,
				math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(b.Z) * s.Z
			)
			lo, hi = lo:Min(cf.Position - e), hi:Max(cf.Position + e)
		end
	end
	if lo.X > hi.X then return end
	local mid, half = (lo + hi) / 2, (hi - lo) / 2
	local tan = math.tan(math.rad(cam.FieldOfView / 2))
	local dist = math.max(half.Y / tan, half.X / (tan * aspect)) * 1.1 + half.Z
	cam.CFrame = look * CFrame.new(mid.X, mid.Y, mid.Z + dist)
end
-- still pictures are recycled between redraws, because building thirty small models at once would cost a frame
local pool: { [string]: { any } }, pooled = {}, 0
function P.reclaim(root: any)
	for _, v in root:GetDescendants() do
		if v:IsA("ViewportFrame") and v:GetAttribute("Key") and pooled < 90 then
			v.Parent = nil
			local k = v:GetAttribute("Key")
			pool[k] = pool[k] or {}
			table.insert(pool[k], v)
			pooled += 1
		end
	end
end
function P.power(parent: any, id: string, variant: string?, o: any?): any
	local q: any = o or {}
	local key = not q.spin and `{id}:{variant or ""}:{q.silhouette and "s" or ""}` or nil
	local list = key and pool[key]
	if list and #list > 0 then
		local v = table.remove(list)
		pooled -= 1
		v.Parent = parent
		return v
	end
	-- small still pictures show the power alone and large; the rarity glow belongs to the big moving one
	local glow = q.spin and q.aura ~= false and not q.silhouette
	local v = frame(parent, Vector3.new(0, 0.5, glow and -7.2 or -6.1), Vector3.new(0, 0.02, 0), 38)
	local view = PowerModels.build(id, variant, { scale = 1, light = false, aura = glow })
	PowerModels.pose(view, CFrame.Angles(0, 0.35, 0), 1.3)
	if q.silhouette then
		for _, n in view.nodes do
			n.part.Color, n.part.Material = Color3.fromRGB(14, 16, 44), Enum.Material.SmoothPlastic
		end
	end
	view.model.Parent = v
	if key then v:SetAttribute("Key", key) end
	if q.spin then
		table.insert(
			live,
			{ frame = v, step = function(t) PowerModels.pose(view, CFrame.Angles(0, 0.35 + math.sin(t * 0.6) * 0.5, 0), t) end }
		)
	end
	return v
end
function P.weapon(parent: any, id: string, skin: string?, w: any?, o: any?): any
	local v = frame(parent, Vector3.new(-5.4, 1.5, -1.6), Vector3.new(0, 0, -0.75), 34)
	local m = WeaponModels.build(id, skin, w)
	m.Parent = v
	fit(v, m, o and o.spin and 1.45 or 1.65)
	if o and o.spin then
		local base = m:GetPivot()
		table.insert(live, { frame = v, step = function(t) m:PivotTo(base * CFrame.Angles(0, math.sin(t * 0.7) * 0.6, 0)) end })
	end
	return v
end
function P.decor(parent: any, kind: string, opts: any?): any
	local v = frame(parent, Vector3.new(9, 8, -13), Vector3.new(0, 2.6, 0), 40)
	local m = DecorModels.build(kind, opts or {})
	m.Parent = v
	fit(v, m, 1.4)
	return v
end
function P.npc(parent: any, id: string): any
	local v = frame(parent, Vector3.new(0.8, 4.3, -5.6), Vector3.new(0, 3.7, 0), 34)
	local index = 1
	for i, n in Npcs.list do
		if n.id == id then index = i end
	end
	local m = CharacterModels.npc(Npcs.byId[id], index)
	m:PivotTo(CFrame.new(0, 2.5, 0))
	m.Parent = v
	return v
end
function P.init(c: any)
	C = c
	RunService.Heartbeat:Connect(function()
		if #live == 0 then return end
		local t = os.clock()
		for i = #live, 1, -1 do
			local l = live[i]
			if l.frame.Parent == nil then
				table.remove(live, i)
			elseif not C.U.reduced() then
				l.step(t)
			end
		end
	end)
end
return P
