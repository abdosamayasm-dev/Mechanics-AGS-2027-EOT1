--!nonstrict
--[[ UI building blocks. Everything on screen is made from these, so spacing, touch size and feedback stay consistent.
	Lengths are "design pixels"; one UIScale on the root adapts them to the device. ]]
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Rarity = require(Shared.Config.Rarity)
local Families = require(Shared.Config.Families)
local Variants = require(Shared.Config.Variants)
local Format = require(Shared.Util.Format)
local Locale = require(Shared.Util.Locale)
local T = require(script.Parent.Theme)
local Icons = require(script.Parent.Icons)

local U = {}
U.T, U.Icons, U.Format = T, Icons, Format
local C: any
function U.init(c: any) C = c end
local O, S = UDim2.fromOffset, UDim2.fromScale
U.full = S(1, 1)

local function make(class: string, props: any, parent: any): any
	local x = Instance.new(class)
	for k, v in props do
		x[k] = v
	end
	x.Parent = parent
	return x
end
U.make = make
function U.corner(p: any, r: number?) return make("UICorner", { CornerRadius = UDim.new(0, r or T.radius) }, p) end
function U.stroke(p: any, color: Color3, w: number?, alpha: number?)
	return make(
		"UIStroke",
		{ Color = color, Thickness = w or 1.5, Transparency = alpha or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		p
	)
end
function U.pad(p: any, x: number, y: number?)
	y = y or x
	return make(
		"UIPadding",
		{ PaddingLeft = UDim.new(0, x), PaddingRight = UDim.new(0, x), PaddingTop = UDim.new(0, y), PaddingBottom = UDim.new(0, y) },
		p
	)
end
function U.gradient(p: any, a: Color3, b: Color3, rot: number?)
	return make("UIGradient", { Color = ColorSequence.new(a, b), Rotation = rot or 90 }, p)
end

-- o: size, pos, anchor, color, alpha, corner, stroke, order, z, clip, auto ("Y"/"X"/"XY"), name, visible
local function common(o: any): any
	return {
		Size = o.size or U.full,
		Position = o.pos or O(0, 0),
		AnchorPoint = o.anchor or Vector2.zero,
		LayoutOrder = o.order or 0,
		ZIndex = o.z or 1,
		Visible = o.visible ~= false,
		AutomaticSize = o.auto and Enum.AutomaticSize[o.auto] or Enum.AutomaticSize.None,
		BorderSizePixel = 0,
		Name = o.name or "Box",
	}
end
function U.box(parent: any, o: any?): any
	local q: any = o or {}
	local p = common(q)
	p.BackgroundColor3 = q.color or T.card
	p.BackgroundTransparency = q.alpha or (q.color and 0 or 1)
	p.ClipsDescendants = q.clip == true
	local f = make("Frame", p, nil)
	if q.corner then U.corner(f, q.corner) end
	if q.stroke then U.stroke(f, q.stroke, q.strokeW, q.strokeA) end
	if q.pad then U.pad(f, type(q.pad) == "table" and q.pad[1] or q.pad, type(q.pad) == "table" and q.pad[2] or nil) end
	f.Parent = parent
	return f
end
local ALIGN = {
	left = Enum.HorizontalAlignment.Left,
	center = Enum.HorizontalAlignment.Center,
	right = Enum.HorizontalAlignment.Right,
	top = Enum.VerticalAlignment.Top,
	middle = Enum.VerticalAlignment.Center,
	bottom = Enum.VerticalAlignment.Bottom,
}
function U.list(p: any, dir: string, gap: number?, h: string?, v: string?, wrap: boolean?): any
	return make("UIListLayout", {
		FillDirection = dir == "x" and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
		Padding = UDim.new(0, gap or T.gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = ALIGN[h or "left"],
		VerticalAlignment = ALIGN[v or (dir == "x" and "middle" or "top")],
		Wraps = wrap == true,
	}, p)
end
function U.grid(p: any, w: number, h: number, gap: number?): any
	return make(
		"UIGridLayout",
		{ CellSize = O(w, h), CellPadding = O(gap or T.gap, gap or T.gap), SortOrder = Enum.SortOrder.LayoutOrder },
		p
	)
end
-- text: { size, weight "regular|bold|heavy", color, align, valign, wrap, w (UDim2 size), auto }
function U.text(parent: any, str: string, o: any?): any
	local q: any = o or {}
	local size = q.size or 16
	if q.fit then size = math.clamp(math.floor(q.fit / (utf8.len(str) or #str) / 0.5), math.min(size, 11), size) end -- long names shrink instead of being cut
	local p = common({
		size = q.w or UDim2.new(1, 0, 0, math.ceil(size * 1.3)),
		pos = q.pos,
		anchor = q.anchor,
		order = q.order,
		z = q.z,
		name = q.name or "Text",
		visible = q.visible,
		auto = q.auto or (q.wrap and "Y" or nil),
	})
	-- TextSize is a line height in Roblox, about a third taller than the letters, so sizes are lifted to read as designed
	p.BackgroundTransparency, p.Text, p.TextSize, p.FontFace = 1, Locale.t(str), math.floor(size * 1.25 + 0.5), T[q.weight or "regular"]
	p.TextColor3, p.TextWrapped, p.TextXAlignment = q.color or T.white, q.wrap == true, Enum.TextXAlignment[q.align or "Left"]
	p.TextYAlignment = Enum.TextYAlignment[q.valign or "Center"]
	p.TextTruncate = q.wrap and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd
	if q.shadow then
		p.TextStrokeTransparency, p.TextStrokeColor3 = 0.45, T.ink
	end
	return make("TextLabel", p, parent)
end
function U.icon(parent: any, name: string, size: number, color: Color3, o: any?): any
	local q: any = o or {}
	return Icons.draw(
		parent,
		name,
		size,
		color,
		q.cut or T.card,
		{ Position = q.pos or O(0, 0), AnchorPoint = q.anchor or Vector2.zero, LayoutOrder = q.order or 0, ZIndex = q.z or 1 }
	)
end

local function press(b: any)
	b.MouseButton1Down:Connect(function()
		if not U.reduced() then TweenService:Create(b.UIScale, TweenInfo.new(0.07), { Scale = 0.95 }):Play() end
	end)
	local function up() TweenService:Create(b.UIScale, TweenInfo.new(0.12), { Scale = 1 }):Play() end
	b.MouseButton1Up:Connect(up)
	b.MouseLeave:Connect(up)
end
function U.reduced(): boolean return C and C.State.data ~= nil and C.State.setting("ReducedMotion", false) == true end
local STYLE = {
	primary = { T.cyan, T.ink },
	gold = { T.gold, T.ink },
	ghost = { T.raised, T.white },
	danger = { T.bad, T.ink },
	purple = { T.purple, T.ink },
	flat = { T.card, T.soft },
	good = { T.good, T.ink },
}
-- A button. A disabled one still answers: pressing it says why.
-- o: label, icon, style, size, pos, anchor, order, z, disabled (string reason), textSize, onClick, corner, align
function U.button(parent: any, o: any): any
	local st = STYLE[o.style or "ghost"]
	local bg, fg = st[1], st[2]
	if o.disabled then
		bg, fg = T.card, T.muted
	end
	local p = common({
		size = o.size or O(150, 48),
		pos = o.pos,
		anchor = o.anchor,
		order = o.order,
		z = o.z,
		name = o.name or o.label or o.icon or "Button",
		visible = o.visible,
	})
	p.BackgroundColor3, p.AutoButtonColor, p.Text, p.Selectable = o.color or bg, true, "", true
	p.BackgroundTransparency = o.alpha or 0
	local b = make("TextButton", p, nil)
	U.corner(b, o.corner or 12)
	make("UIScale", { Scale = 1 }, b)
	if o.disabled then
		U.stroke(b, T.line, 1.5, 0.3)
	elseif o.stroke then
		U.stroke(b, o.stroke, o.strokeW or 2)
	end
	local cut = o.color or bg
	fg = o.fg or fg
	local ts = o.textSize or 17
	if o.label and o.icon then
		local row = U.box(b, { name = "Row", z = o.z })
		U.pad(row, 12, 0)
		U.list(row, "x", 8, o.align or "center")
		U.icon(row, o.disabled and "lock" or o.icon, ts + 6, fg, { cut = cut, order = 1, z = o.z })
		U.text(
			row,
			o.label,
			{ size = ts, weight = "heavy", color = fg, w = O(0, ts * 1.4), auto = "X", order = 2, z = o.z, name = "Label" }
		)
	elseif o.label then
		U.text(b, o.label, { size = ts, weight = "heavy", color = fg, w = U.full, align = "Center", z = o.z, name = "Label" })
	elseif o.icon then
		U.icon(b, o.icon, o.iconSize or 26, fg, { cut = cut, pos = S(0.5, 0.5), anchor = Vector2.new(0.5, 0.5), z = o.z })
	end
	if o.badge and o.badge > 0 then U.badge(b, o.badge) end
	press(b)
	b.Activated:Connect(function()
		if o.disabled then
			if C then
				C.Audio.play("deny")
				C.Toast.show(o.disabled, "info")
			end
			return
		end
		if C then C.Audio.play(o.sound or "tap") end
		if o.onClick then o.onClick(b) end
	end)
	b.Parent = parent
	return b
end
function U.badge(parent: any, n: number): any
	local f = U.box(parent, {
		size = O(22, 22),
		pos = UDim2.new(1, -4, 0, 4),
		anchor = Vector2.new(0.5, 0.5),
		color = T.gold,
		corner = 11,
		z = 5,
		name = "Badge",
	})
	U.text(f, n > 9 and "9+" or tostring(n), { size = 13, weight = "heavy", color = T.ink, w = U.full, align = "Center", z = 6 })
	return f
end
-- vertical scroll area; returns the frame to fill
function U.scroll(parent: any, o: any?): any
	local q: any = o or {}
	local p = common({ size = q.size, pos = q.pos, order = q.order, name = q.name or "Scroll", anchor = q.anchor })
	p.BackgroundTransparency, p.ScrollBarThickness, p.ScrollBarImageColor3 = 1, 5, T.line
	p.CanvasSize, p.AutomaticCanvasSize, p.ScrollingDirection =
		O(0, 0),
		q.dir == "x" and Enum.AutomaticSize.X or Enum.AutomaticSize.Y,
		q.dir == "x" and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
	p.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	local f = make("ScrollingFrame", p, parent)
	make(
		"UIPadding",
		{ PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 12), PaddingTop = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3) },
		f
	)
	return f
end
function U.bar(parent: any, fraction: number, color: Color3, o: any?): any
	local q: any = o or {}
	local f = U.box(parent, {
		size = q.size or UDim2.new(1, 0, 0, 10),
		pos = q.pos,
		anchor = q.anchor,
		order = q.order,
		color = q.back or T.ink,
		corner = 6,
		name = q.name or "Bar",
		z = q.z,
		clip = false,
	})
	local fill = U.box(f, { size = S(math.clamp(fraction, 0, 1), 1), color = color, corner = 6, name = "Fill", z = q.z })
	return f, fill
end
-- "240 credits, 5 shards" with drawn icons; unaffordable amounts turn coral
function U.cost(parent: any, cost: any, o: any?): any
	local q: any = o or {}
	local f =
		U.box(parent, { size = q.size or O(0, 24), auto = "X", order = q.order, pos = q.pos, anchor = q.anchor, name = "Cost", z = q.z })
	U.list(f, "x", 5)
	local n = 0
	local COL = { credits = T.gold, shards = T.cyan, tokens = T.purple, eventTokens = T.good }
	for i, k in Format.currencies do
		local v = cost and cost[k] or 0
		if v > 0 then
			n += 1
			local short = q.check and C and C.State.data and C.State.data[k] < v
			U.icon(f, k, q.icon or 19, COL[k], { cut = q.cut or T.card, order = i * 2, z = q.z })
			U.text(f, (q.plus and "+" or "") .. Format.num(v), {
				size = q.text or 16,
				weight = "heavy",
				color = q.color or (short and T.bad or T.white),
				w = O(0, 22),
				auto = "X",
				order = i * 2 + 1,
				z = q.z,
			})
		end
	end
	if n == 0 and q.free ~= false then
		U.text(f, "Free", { size = q.text or 16, weight = "heavy", color = q.color or T.good, w = O(0, 22), auto = "X", z = q.z })
	end
	return f
end
-- button that carries its own price
function U.buy(parent: any, label: string, cost: any, o: any): any
	local why = o.disabled or (C and not C.State.canAfford(cost) and "You need more for that" or nil)
	local q = table.clone(o)
	q.label, q.disabled, q.style = nil, why, o.style or "gold"
	local b = U.button(parent, q)
	local fg = why and T.muted or T.ink
	local row = U.box(b, { name = "Row" })
	U.pad(row, 10, 0)
	U.list(row, "x", 8, "center")
	if label ~= "" then
		U.text(row, label, { size = o.textSize or 16, weight = "heavy", color = fg, w = O(0, 22), auto = "X", order = 1, name = "Label" })
	end
	local c = U.box(row, { size = O(0, 24), auto = "X", order = 2, name = "Cost" })
	U.list(c, "x", 4)
	local any_ = false
	for i, k in Format.currencies do
		if (cost[k] or 0) > 0 then
			any_ = true
			U.icon(
				c,
				k,
				18,
				why and (C.State.data[k] < cost[k] and T.bad or T.muted) or T.ink,
				{ cut = why and T.card or T.gold, order = i * 2 }
			)
			U.text(c, Format.num(cost[k]), {
				size = 16,
				weight = "heavy",
				color = why and C.State.data[k] < cost[k] and T.bad or fg,
				w = O(0, 22),
				auto = "X",
				order = i * 2 + 1,
			})
		end
	end
	if not any_ then U.text(c, "Free", { size = 16, weight = "heavy", color = fg, w = O(0, 22), auto = "X" }) end
	return b
end
function U.rarity(parent: any, id: string, o: any?): any
	local q: any = o or {}
	local r = Rarity.byId[id]
	local f = U.box(parent, { size = O(0, q.h or 24), auto = "X", order = q.order, pos = q.pos, anchor = q.anchor, name = "Rarity" })
	U.list(f, "x", 5)
	U.icon(f, id, q.icon or 17, r.color, { cut = q.cut, order = 1 })
	U.text(f, id, { size = q.text or 15, weight = "bold", color = r.color, w = O(0, 20), auto = "X", order = 2 })
	return f
end
function U.family(parent: any, id: string, o: any?): any
	local q: any = o or {}
	local fam = Families.byId[id]
	local color = fam and fam.color or T.white
	local f = U.box(parent, { size = O(0, q.h or 24), auto = "X", order = q.order, pos = q.pos, name = "Family" })
	U.list(f, "x", 5)
	U.icon(f, id, q.icon or 17, color, { cut = q.cut, order = 1 })
	U.text(f, fam and fam.name or id, { size = q.text or 15, weight = "bold", color = color, w = O(0, 20), auto = "X", order = 2 })
	return f
end
function U.chip(parent: any, text: string, color: Color3?, o: any?): any
	local q: any = o or {}
	local f = U.box(parent, {
		size = O(0, 26),
		auto = "X",
		color = q.bg or T.raised,
		corner = 13,
		order = q.order,
		pos = q.pos,
		anchor = q.anchor,
		name = "Chip",
	})
	U.pad(f, 10, 0)
	U.text(f, text, { size = 14, weight = "bold", color = color or T.soft, w = O(0, 26), auto = "X" })
	return f
end
-- tabs = { { id, label, icon?, badge? } }
function U.tabs(parent: any, tabs: { any }, current: string, pick: (string) -> (), o: any?): any
	local q: any = o or {}
	local f = U.scroll(parent, { size = q.size or UDim2.new(1, 0, 0, 50), order = q.order, pos = q.pos, dir = "x", name = "Tabs" })
	f.ScrollBarThickness = 0
	U.list(f, "x", 8)
	for i, t in tabs do
		local on = t[1] == current
		local w = #t[2] * 9.4 + (t[3] and 56 or 32) + ((t[4] or 0) > 0 and 22 or 0)
		local b = U.button(f, {
			label = t[2],
			icon = t[3],
			size = O(w, 44),
			textSize = 16,
			style = on and "primary" or "flat",
			order = i,
			badge = t[4],
			onClick = function() pick(t[1]) end,
		})
		if b:FindFirstChild("Badge") then b.Badge.Position = UDim2.new(1, -12, 0, 12) end -- inside, because the row clips
	end
	return f
end
function U.toggle(parent: any, on: boolean, change: (boolean) -> (), o: any?): any
	local q: any = o or {}
	local b = U.button(parent, {
		size = O(76, 40),
		order = q.order,
		pos = q.pos,
		anchor = q.anchor,
		corner = 20,
		color = on and T.good or T.raised,
		name = "Toggle",
		onClick = function() change(not on) end,
	})
	U.box(b, {
		size = O(30, 30),
		pos = on and UDim2.new(1, -5, 0.5, 0) or UDim2.new(0, 5, 0.5, 0),
		anchor = Vector2.new(on and 1 or 0, 0.5),
		color = on and T.ink or T.soft,
		corner = 15,
	})
	U.text(b, on and "On" or "Off", {
		size = 14,
		weight = "heavy",
		color = on and T.ink or T.soft,
		w = UDim2.new(1, -36, 1, 0),
		pos = O(on and 6 or 32, 0),
		align = "Center",
	})
	return b
end
function U.stepper(
	parent: any,
	value: number,
	min: number,
	max: number,
	step: number,
	show: (number) -> string,
	change: (number) -> (),
	o: any?
): any
	local q: any = o or {}
	local f = U.box(parent, { size = O(210, 44), order = q.order, pos = q.pos, anchor = q.anchor, name = "Stepper" })
	U.button(f, {
		icon = "minus",
		size = O(48, 44),
		iconSize = 20,
		disabled = value <= min + 1e-6 and "Already at the lowest" or nil,
		onClick = function() change(math.max(min, value - step)) end,
	})
	U.text(f, show(value), { size = 17, weight = "heavy", w = UDim2.new(1, -104, 1, 0), pos = O(52, 0), align = "Center" })
	U.button(f, {
		icon = "plus",
		size = O(48, 44),
		iconSize = 20,
		pos = UDim2.new(1, 0, 0, 0),
		anchor = Vector2.new(1, 0),
		disabled = value >= max - 1e-6 and "Already at the highest" or nil,
		onClick = function() change(math.min(max, value + step)) end,
	})
	return f
end
-- A collectible card: picture, name, rarity shape. o: size, onClick, selected, dim, count, order, tagText, hidden
function U.powerCard(parent: any, power: any, variant: string?, o: any): any
	local r = Rarity.byId[power.rarity]
	local size = o.size or O(132, 158)
	local b = U.button(parent, {
		size = size,
		order = o.order,
		color = T.card,
		stroke = o.selected and T.cyan or r.color,
		strokeW = o.selected and 3 or 1.5,
		corner = 14,
		name = "Card_" .. power.id,
		onClick = o.onClick,
	})
	local w, h = size.X.Offset, size.Y.Offset
	local pic = U.box(b, { size = O(w - 12, h - 56), pos = O(6, 6), color = r.color:Lerp(T.panel, 0.78), corner = 10, name = "Pic" })
	C.Preview.power(pic, power.id, variant, { silhouette = o.hidden, spin = false })
	U.icon(b, power.rarity, 20, r.color, { pos = O(10, 10), cut = T.panel, z = 3 })
	U.text(
		b,
		o.hidden and "???" or power.name,
		{ size = 14, fit = w - 12, weight = "bold", w = UDim2.new(1, -12, 0, 20), pos = O(6, h - 48), align = "Center" }
	)
	U.text(b, o.tagText or (variant and Variants.byId[variant] and (string.gsub(variant, "(%l)(%u)", "%1 %2"))) or power.rarity, {
		size = 13,
		color = o.tagColor or (variant and T.gold) or r.color,
		w = UDim2.new(1, -12, 0, 18),
		pos = O(6, h - 27),
		align = "Center",
	})
	if o.marks then
		local row =
			U.box(b, { size = O(0, 22), auto = "X", pos = UDim2.new(1, -8, 0, 8), anchor = Vector2.new(1, 0), name = "Marks", z = 3 })
		U.list(row, "x", 2)
		for i, m in o.marks do
			U.icon(row, m[1], 18, m[2], { cut = T.panel, order = i, z = 3 })
		end
	end
	return b
end
function U.empty(parent: any, title: string, text: string, o: any?): any -- friendly empty state with an optional way forward
	local q: any = o or {}
	local f = U.box(parent, { size = q.size or UDim2.new(1, 0, 0, 220), order = q.order, name = "Empty" })
	U.list(f, "y", 8, "center", "middle")
	U.icon(f, q.icon or "info", 44, T.line, { order = 1, cut = T.panel })
	U.text(f, title, { size = 20, weight = "heavy", align = "Center", order = 2 })
	U.text(f, text, { size = 16, color = T.soft, align = "Center", wrap = true, w = UDim2.new(0.8, 0, 0, 22), order = 3 })
	if q.label then U.button(f, { label = q.label, style = "primary", size = O(210, 48), order = 4, onClick = q.onClick }) end
	return f
end
return U
