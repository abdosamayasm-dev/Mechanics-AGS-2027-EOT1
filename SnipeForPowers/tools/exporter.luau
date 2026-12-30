-- Turns Instances into a compact part list for the preview renderer (development only).
local X = {}
local function r(n: number): number return math.floor(n * 1000 + 0.5) / 1000 end
function X.part(p: any): any?
	if p.Transparency >= 0.98 then return nil end
	local c = p.ClassName
	local g = c == "WedgePart" and "w" or c == "CornerWedgePart" and "c" or p:FindFirstChildOfClass("SpecialMesh") and "s" or "b"
	if c == "Part" and g == "b" then
		local s = tostring(p.Shape)
		if string.find(s, "Ball") then
			g = "s"
		elseif string.find(s, "Cylinder") then
			g = "y"
		end
	end
	local m = tostring(p.Material)
	local mat = string.find(m, "Neon") and "N" or string.find(m, "Glass") and "G" or string.find(m, "Metal") and "M" or "S"
	local out = { g, mat, r(p.Transparency), "#" .. p.Color:ToHex() }
	for _, v in { p.CFrame:GetComponents() } do
		table.insert(out, r(v))
	end
	table.insert(out, r(p.Size.X))
	table.insert(out, r(p.Size.Y))
	table.insert(out, r(p.Size.Z))
	return out
end
function X.parts(roots: { any }): { any }
	local out = {}
	for _, root in roots do
		local list = root:GetDescendants()
		table.insert(list, root)
		for _, p in list do
			if p:IsA("BasePart") then
				local x = X.part(p)
				if x then table.insert(out, x) end
			end
		end
	end
	return out
end
function X.look(l: any): any
	local out = {}
	for k, v in l do
		out[k] = typeof(v) == "Color3" and "#" .. v:ToHex() or v
	end
	return out
end
return X
