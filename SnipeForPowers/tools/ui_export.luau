-- Turns a ScreenGui tree into plain data so that a browser can draw it for review (development only).
local X = require("./exporter")
local function u2(v: any): any return { v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset } end
local function col(c: any): string return "#" .. c:ToHex() end
local function en(v: any): string return (string.gsub(tostring(v), "^.*%.", "")) end
local function node(g: any): any?
	local c = g.ClassName
	if c == "Folder" then return nil end
	local n: any = { c = c, n = g.Name }
	if g:IsA("ScreenGui") then
		n.on = g.Enabled
		n.order = g.DisplayOrder
		n.insets = en(g.ScreenInsets)
	elseif g:IsA("GuiObject") then
		if not g.Visible then return nil end
		n.s, n.p, n.a, n.o, n.z, n.r = u2(g.Size), u2(g.Position), { g.AnchorPoint.X, g.AnchorPoint.Y }, g.LayoutOrder, g.ZIndex, g.Rotation
		n.bg, n.bt, n.clip, n.auto = col(g.BackgroundColor3), g.BackgroundTransparency, g.ClipsDescendants, en(g.AutomaticSize)
		if g:IsA("TextLabel") or g:IsA("TextButton") then
			n.text, n.ts, n.tc, n.wrap, n.ax, n.ay, n.tt =
				g.Text, g.TextSize, col(g.TextColor3), g.TextWrapped, en(g.TextXAlignment), en(g.TextYAlignment), g.TextTransparency
			n.st, n.sc, n.fw = g.TextStrokeTransparency, col(g.TextStrokeColor3), g.FontFace and en(g.FontFace.Weight) or "Regular"
		end
		n.btn = g:IsA("GuiButton") or nil
		if c == "ScrollingFrame" then
			n.scroll = en(g.ScrollingDirection)
			n.sb = g.ScrollBarThickness
		end
		if c == "ViewportFrame" then
			n.parts = X.parts({ g })
			local cam = g:FindFirstChildOfClass("Camera")
			if cam then
				local cf = cam.CFrame
				local e, a = cf.Position, cf.Position + cf.LookVector * 10
				n.cam = { e.X, e.Y, e.Z, a.X, a.Y, a.Z, cam.FieldOfView }
			end
			return n
		end
	elseif c == "UICorner" then
		n.v = { g.CornerRadius.Scale, g.CornerRadius.Offset }
	elseif c == "UIStroke" then
		n.v, n.col, n.t = g.Thickness, col(g.Color), g.Transparency
		n.on = g.Enabled
	elseif c == "UIPadding" then
		n.v = { g.PaddingLeft.Offset, g.PaddingRight.Offset, g.PaddingTop.Offset, g.PaddingBottom.Offset }
	elseif c == "UIListLayout" then
		n.dir, n.gap, n.h, n.v, n.wrap = en(g.FillDirection), g.Padding.Offset, en(g.HorizontalAlignment), en(g.VerticalAlignment), g.Wraps
	elseif c == "UIGridLayout" then
		n.cell, n.gap, n.h = u2(g.CellSize), u2(g.CellPadding), en(g.HorizontalAlignment)
	elseif c == "UIScale" then
		n.v = g.Scale
	elseif c == "UIGradient" then
		local k = g.Color.Keypoints
		n.a, n.b, n.r = col(k[1].Value), col(k[#k].Value), g.Rotation
	else
		return n
	end
	n.k = {}
	for _, ch in g:GetChildren() do
		local x = node(ch)
		if x then table.insert(n.k, x) end
	end
	if #n.k == 0 then n.k = nil end
	return n
end
return function(gui: any): any
	local out = {}
	for _, g in gui:GetChildren() do
		if g:IsA("ScreenGui") and g.Enabled then table.insert(out, node(g)) end
	end
	table.sort(out, function(a, b) return a.order < b.order end)
	return out
end
