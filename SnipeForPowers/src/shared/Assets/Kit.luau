--!nonstrict
-- Geometry kit. Every model in the game is composed from these helpers: no imported meshes, no toolbox assets.
local CollectionService = game:GetService("CollectionService")
local K = {}
local rad = math.rad
local V3, CF = Vector3.new, CFrame.new
K.Neon, K.Smooth, K.Glass, K.Metal, K.Wood, K.Slate =
	Enum.Material.Neon, Enum.Material.SmoothPlastic, Enum.Material.Glass, Enum.Material.Metal, Enum.Material.WoodPlanks, Enum.Material.Slate

local function finish(p: any, parent: any, size: Vector3, cf: CFrame, color: Color3, mat: any, props: any?): any
	p.Anchored = true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size, p.CFrame, p.Color, p.Material = size, cf, color, mat or K.Smooth
	if props then
		for k, v in props do
			p[k] = v
		end
	end
	p.Parent = parent
	return p
end
function K.part(parent: any, size: Vector3, cf: CFrame, color: Color3, mat: any?, props: any?): any
	return finish(Instance.new("Part"), parent, size, cf, color, mat, props)
end
function K.ball(parent: any, d: number, cf: CFrame, color: Color3, mat: any?, props: any?): any
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Ball
	return finish(p, parent, V3(d, d, d), cf, color, mat, props)
end
-- upright cylinder (axis = Y of cf)
function K.cyl(parent: any, h: number, d: number, cf: CFrame, color: Color3, mat: any?, props: any?): any
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Cylinder
	return finish(p, parent, V3(h, d, d), cf * CFrame.Angles(0, 0, rad(90)), color, mat, props)
end
function K.wedge(parent: any, size: Vector3, cf: CFrame, color: Color3, mat: any?, props: any?): any
	return finish(Instance.new("WedgePart"), parent, size, cf, color, mat, props)
end
function K.corner(parent: any, size: Vector3, cf: CFrame, color: Color3, mat: any?, props: any?): any
	return finish(Instance.new("CornerWedgePart"), parent, size, cf, color, mat, props)
end
function K.ellipsoid(parent: any, size: Vector3, cf: CFrame, color: Color3, mat: any?, props: any?): any
	local p = finish(Instance.new("Part"), nil, size, cf, color, mat, props)
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = p
	p.Parent = parent
	return p
end
-- four-sided pyramid standing on cf
function K.pyramid(parent: any, w: number, h: number, cf: CFrame, color: Color3, mat: any?, props: any?): { any }
	local out = {}
	for i = 0, 3 do
		table.insert(
			out,
			K.corner(parent, V3(w / 2, h, w / 2), cf * CFrame.Angles(0, rad(90 * i), 0) * CF(-w / 4, h / 2, w / 4), color, mat, props)
		)
	end
	return out
end
-- double pyramid crystal, centred on cf
function K.gem(parent: any, w: number, up: number, down: number, cf: CFrame, color: Color3, mat: any?, props: any?): { any }
	local out = K.pyramid(parent, w, up, cf, color, mat, props)
	for _, p in K.pyramid(parent, w, down, cf * CFrame.Angles(math.pi, 0, 0), color, mat, props) do
		table.insert(out, p)
	end
	return out
end
-- regular prism with an even number of sides (6 or 8), standing centred on cf
function K.prism(parent: any, sides: number, r: number, h: number, cf: CFrame, color: Color3, mat: any?, props: any?): { any }
	local out = {}
	local half = sides / 2
	local w, d = 2 * r * math.cos(math.pi / sides), 2 * r * math.sin(math.pi / sides)
	for i = 0, half - 1 do
		-- a hair of height difference stops coplanar tops from flickering
		table.insert(out, K.part(parent, V3(w, h - i * 0.01, d), cf * CFrame.Angles(0, math.pi * 2 / sides * i, 0), color, mat, props))
	end
	return out
end
function K.ring(parent: any, r: number, n: number, thick: number, h: number, cf: CFrame, color: Color3, mat: any?, props: any?): { any }
	local out = {}
	local len = 2 * (r + thick / 2) * math.tan(math.pi / n) + 0.02
	for i = 1, n do
		table.insert(out, K.part(parent, V3(len, h, thick), cf * CFrame.Angles(0, i / n * math.pi * 2, 0) * CF(0, 0, r), color, mat, props))
	end
	return out
end
-- solid triangle with its visible face on the plane through a, b, c (thickness goes down)
function K.tri(parent: any, a: Vector3, b: Vector3, c: Vector3, thick: number, color: Color3, mat: any?, props: any?): ()
	local ab, ac, bc = b - a, c - a, c - b
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if abd > acd and abd > bcd then
		c, a = a, c
	elseif acd > bcd and acd > abd then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local cross = ac:Cross(ab)
	if cross.Magnitude < 1e-3 then return end
	local right = cross.Unit
	local up, back = bc:Cross(right).Unit, bc.Unit
	local height = math.abs(ab:Dot(up))
	local down = (right.Y > 0 and -right or right) * (thick / 2)
	local d1, d2 = math.abs(ab:Dot(back)), math.abs(ac:Dot(back))
	if height < 0.05 then return end
	if d1 > 0.05 then K.wedge(parent, V3(thick, height, d1), CFrame.fromMatrix((a + b) / 2 + down, right, up, back), color, mat, props) end
	if d2 > 0.05 then
		K.wedge(parent, V3(thick, height, d2), CFrame.fromMatrix((a + c) / 2 + down, -right, up, -back), color, mat, props)
	end
end
-- stretched box between two points
function K.beam(parent: any, a: Vector3, b: Vector3, thick: number, color: Color3, mat: any?, props: any?): any
	local up = math.abs((b - a).Unit.Y) > 0.99 and Vector3.xAxis or Vector3.yAxis
	return K.part(parent, V3(thick, thick, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b, up), color, mat, props)
end
function K.light(part: any, color: Color3, range: number, brightness: number?): any
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows = color, range, brightness or 1, false
	l.Parent = part
	return l
end
function K.tag(inst: any, tag: string, attrs: any?): any
	CollectionService:AddTag(inst, tag)
	if attrs then
		for k, v in attrs do
			inst:SetAttribute(k, v)
		end
	end
	return inst
end
function K.model(name: string, parent: any?): any
	local m = Instance.new("Model")
	m.Name = name
	if parent then m.Parent = parent end
	return m
end
function K.shade(c: Color3, f: number): Color3 -- f < 0 darker, > 0 lighter
	return f < 0 and c:Lerp(Color3.new(0.06, 0.05, 0.14), -f) or c:Lerp(Color3.new(1, 1, 1), f)
end
return K
