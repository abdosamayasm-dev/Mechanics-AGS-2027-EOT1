--!nonstrict
-- Gentle direction: the first minutes, the tracked quest, and one marker in the world. Everything can be switched off.
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Quests = require(Shared.Data.QuestDatabase)
local Dimensions = require(Shared.Data.DimensionDatabase)
local G = {}
local C: any
local S: any
local marker: any, label: any, arrow: any, beacon: any
local temp: any = nil
local done: { [string]: boolean } = {}
G.hint = nil :: any
local function npc(id: string): Vector3?
	for _, m in CollectionService:GetTagged("Npc") do
		if
			m:GetAttribute("Npc") == id
			and m.PrimaryPart
			and Dimensions.at(m.PrimaryPart.CFrame.Position)
			and Dimensions.at(m.PrimaryPart.CFrame.Position).id == S.dim()
		then
			return m.PrimaryPart.CFrame.Position + Vector3.new(0, 4, 0)
		end
	end
	return nil
end
local function gate(id: string): Vector3?
	for _, p in CollectionService:GetTagged("GatePane") do
		if p:GetAttribute("Gate") == id then return p.CFrame.Position end
	end
	return nil
end
function G.did(what: string)
	if not done[what] then
		done[what] = true
		G.update()
	end
end
function G.opened(id: string) done["open" .. id] = true end
function G.point(pos: Vector3, text: string, dur: number, uid: string?) temp = { pos = pos, text = text, t1 = os.clock() + dur, uid = uid } end
function G.questTarget(q: any): (Vector3?, string?)
	if not q then return nil, nil end
	local p = S.data.quests.p[q.id] or {}
	if S.questReady(q) then return nil, nil end
	for i, o in q.objectives do
		if (p[tostring(i)] or 0) < o.n then
			local f = o.filter or {}
			if o.type == "talk" then return npc(f.npc or f.id or ""), f.npc or f.id end
			local dim = f.dim
			if dim and dim ~= S.dim() and S.dim() == "Nexus" then return gate(dim), Dimensions.byId[dim] and Dimensions.byId[dim].name end
			if o.type == "upgrade" or o.type == "path" then return npc("Bolt"), "Workshop" end
			if o.type == "fuse" then return npc("Weaver"), "Fusion Lab" end
			if o.type == "arenaMatch" or o.type == "arenaKO" then return S.dim() == "Nexus" and gate("Arena") or nil, "Resonance Arena" end
			return nil, nil
		end
	end
	return nil, nil
end
-- current tutorial line: { step text, icon, target }
function G.tutorial(): any
	local d = S.data
	if not d or d.tutorial >= 3 then return nil end
	if d.tutorial == 0 then
		local target
		for _, x in C.Renderer.ents do
			if x.e.owner then target = x end
		end
		local touch = C.App.touch()
		if not done.scope then
			return {
				n = 1,
				text = touch and "Drag to look around. Tap the scope to aim at the Petal Wink."
					or C.App.gamepad() and "Look with the right stick. Hold L2 to use the scope."
					or "Move the mouse to look. Hold the right button to use the scope.",
				icon = "scope",
				ent = target,
			}
		end
		if not done.fire then
			return {
				n = 1,
				text = touch and "Line it up, then press the big button."
					or C.App.gamepad() and "Line it up, then press R2."
					or "Line it up, then click to shoot.",
				icon = "fire",
				ent = target,
			}
		end
		return { n = 1, text = "Keep hitting it until the bar is full.", icon = "powers", ent = target }
	elseif d.tutorial == 1 then
		return {
			n = 2,
			text = "You caught one! Give it a home: open Powers and place it in your Sanctuary.",
			icon = "sanctuary",
			go = "Powers",
		}
	else
		return { n = 3, text = "Upgrade your rifle: visit Bolt at the Workshop.", icon = "workshop", pos = npc("Bolt"), go = "Workshop" }
	end
end
function G.update() C.Hud.hint() end
function G.build(layer: any)
	local U, T = C.U, C.U.T
	marker = U.box(layer, { size = UDim2.fromOffset(140, 52), anchor = Vector2.new(0.5, 0.5), name = "Marker", visible = false })
	arrow = U.icon(marker, "down", 24, T.gold, { pos = UDim2.new(0.5, 0, 1, 0), anchor = Vector2.new(0.5, 1), cut = T.panel })
	label = U.text(marker, "", { size = 14, weight = "heavy", color = T.gold, align = "Center", shadow = true, w = UDim2.new(1, 0, 0, 20) })
end
local acc, pos, text = 0, nil :: Vector3?, nil :: string?
local function choose()
	pos, text = nil, nil
	if temp then
		if temp.t1 < os.clock() then
			temp = nil
		else
			pos, text = temp.uid and C.Renderer.positionOf(temp.uid) or temp.pos, temp.text
			return
		end
	end
	if C.State.setting("AutoGuide", true) == false or S.inArena() then return end
	local t = G.tutorial()
	if t then
		if t.ent then
			pos, text = t.ent.pos, "Petal Wink"
		elseif t.pos then
			pos, text = t.pos, "Workshop"
		end
		return
	end
	local q = S.data.quests.track and Quests.byId[S.data.quests.track]
	pos, text = G.questTarget(q)
end
function G.step(dt: number)
	if not S.data or not marker or not marker.Parent then return end
	acc += dt
	if acc > 0.25 then
		acc = 0
		choose()
	elseif pos and S.data.tutorial == 0 then
		choose()
	end
	local cam = workspace.CurrentCamera
	local _, root = C.Hunt.character()
	if not pos or not cam or not root or C.App.isOpen() or C.Dialogue.isOpen() then
		marker.Visible = false
		beacon.Transparency = 1
		return
	end
	local d = (pos - root.CFrame.Position).Magnitude
	if d < 14 then
		marker.Visible = false
		beacon.Transparency = 1
		return
	end
	local v = cam.CFrame:PointToObjectSpace(pos)
	local view = C.App.design
	local tan = math.tan(math.rad(cam.FieldOfView / 2))
	local aspect = view.X / view.Y
	local z = math.max(0.1, math.abs(v.Z))
	local x, y = v.X / (z * tan * aspect), -v.Y / (z * tan)
	local off = v.Z > 0 or math.abs(x) > 0.86 or math.abs(y) > 0.7
	if off then
		if v.Z > 0 then y = 0.55 end
		local k = math.max(math.abs(x) / 0.86, math.abs(y) / 0.62, 0.001)
		x, y = x / k, y / k
	end
	marker.Visible = true
	marker.Position = UDim2.fromScale(0.5 + x / 2, 0.5 + y / 2)
	arrow.Rotation = off and math.deg(math.atan2(y, x)) - 90 or 0
	label.Text = `{text or "Goal"}  {math.floor(d)}`
	beacon.Transparency = S.data.tutorial == 0 and 1 or 0.72
	beacon.CFrame = CFrame.new(pos + Vector3.new(0, 40, 0)) * CFrame.Angles(0, 0, math.pi / 2)
end
function G.init(c: any)
	C, S = c, c.State
	beacon = Instance.new("Part")
	beacon.Shape, beacon.Size, beacon.Anchored, beacon.CanCollide, beacon.CanQuery, beacon.CanTouch, beacon.CastShadow =
		Enum.PartType.Cylinder, Vector3.new(80, 2, 2), true, false, false, false, false
	beacon.Material, beacon.Color, beacon.Transparency, beacon.Name, beacon.Parent =
		Enum.Material.Neon, C.U.T.gold, 1, "GuideBeacon", C.Fx.folder
	S.changed:Connect(function(k)
		if k.tutorial or k.quests or k.powers then G.update() end
	end)
	RunService.RenderStepped:Connect(G.step)
end
return G
