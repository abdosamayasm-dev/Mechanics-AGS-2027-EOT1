--!nonstrict
--[[ The heads-up display. Phone and tablet first: thumbs at the lower corners, nothing important near the middle, one
	mirrored layout for left-handed hunters. Mouse and gamepad players see the same information with key hints. ]]
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Shared = ReplicatedStorage.Shared
local Powers = require(Shared.Data.Powers)
local Quests = require(Shared.Data.QuestDatabase)
local Events = require(Shared.Data.EventDatabase)
local Weapons = require(Shared.Data.WeaponDatabase)
local Rules = require(Shared.Config.CaptureRules)
local Combat = require(Shared.Util.CombatRules)
local Dimensions = require(Shared.Data.DimensionDatabase)
local H = {}
local C: any
local U: any
local T: any
local S: any
local gui: any, layer: any, aim: any, aimGui: any, fadeGui: any, fadeBox: any
local ui: any = {}
local O, SC = UDim2.fromOffset, UDim2.fromScale
local V2 = Vector2.new
local shown = true
local hitT, hitKind, hurtT = 0, "hit", 0
local HALF = V2(0.5, 0.5)

-- a round thumb button. o: icon, size, pos, color, down, up, key, label, alpha
local function round(parent: any, o: any): any
	local b = U.make("TextButton", {
		Name = o.name or o.icon,
		Size = O(o.size, o.size),
		Position = o.pos,
		AnchorPoint = o.anchor or HALF,
		BackgroundColor3 = o.color or T.panel,
		BackgroundTransparency = o.alpha or 0.18,
		Text = "",
		AutoButtonColor = false,
		Selectable = false,
		ZIndex = 3,
	}, nil)
	U.corner(b, o.size)
	local ring = U.stroke(b, o.ring or T.white, 2, o.ringA or 0.55)
	U.icon(b, o.icon, o.size * (o.iconK or 0.5), o.fg or T.white, { pos = SC(0.5, 0.5), anchor = HALF, cut = o.color or T.panel, z = 4 })
	if o.key and not C.App.touch() then
		local k = U.box(
			b,
			{ size = O(0, 20), auto = "X", pos = UDim2.new(0.5, 0, 1, 2), anchor = V2(0.5, 0.5), color = T.ink, corner = 6, z = 6 }
		)
		U.pad(k, 6, 0)
		U.text(k, o.key, { size = 12, weight = "heavy", w = O(0, 20), auto = "X", z = 7 })
	end
	b.InputBegan:Connect(function(input)
		local ty = input.UserInputType
		if ty ~= Enum.UserInputType.Touch and ty ~= Enum.UserInputType.MouseButton1 then return end
		b.BackgroundTransparency = 0
		ring.Transparency = 0
		if ty == Enum.UserInputType.Touch and o.steer then C.Hunt.grab(input) end
		if o.down then o.down() end
	end)
	b.InputEnded:Connect(function(input)
		local ty = input.UserInputType
		if ty ~= Enum.UserInputType.Touch and ty ~= Enum.UserInputType.MouseButton1 then return end
		b.BackgroundTransparency = o.alpha or 0.18
		ring.Transparency = o.ringA or 0.55
		if o.up then o.up() end
	end)
	b.Parent = parent
	return b
end
local function cooldownShade(b: any, size: number): any
	local shade = U.box(b, { size = SC(1, 1), color = T.ink, alpha = 0.3, corner = size, z = 5, visible = false, name = "Shade" })
	local n = U.text(shade, "", { size = math.floor(size * 0.34), weight = "heavy", align = "Center", w = SC(1, 1), z = 6 })
	return { shade = shade, n = n }
end
local function powerFace(b: any, power: any, variant: string?, size: number)
	local pic = U.box(b, {
		size = O(size - 8, size - 8),
		pos = SC(0.5, 0.5),
		anchor = HALF,
		color = power.c1:Lerp(T.panel, 0.75),
		corner = size,
		z = 3,
		name = "Pic",
	})
	C.Preview.power(pic, power.id, variant, { aura = false })
end

------------------------------------------------------------------ building blocks
local function topBar()
	-- wallet and place
	local left = U.box(layer, { size = O(330, 40), pos = O(12, 8), name = "Wallet" })
	U.list(left, "x", 8)
	ui.wallet = left
	-- shortcuts on the right
	local right = U.box(layer, { size = O(400, 56), pos = UDim2.new(1, -12, 0, 6), anchor = V2(1, 0), name = "Shortcuts" })
	U.list(right, "x", 8, "right")
	ui.shortcuts = {}
	local arena = S.inArena()
	local list = arena
			and {
				{
					"leave",
					"Leave",
					function()
						C.App.confirm({
							title = "Leave the ring?",
							text = "You can come back whenever you like.",
							yes = "Leave",
							onYes = C.Arena.leave,
						})
					end,
				},
				{ "board", "Scores", function() C.App.open("Arena") end },
			}
		or {
			{ "home", "Home", C.World.home },
			{ "travel", "Travel", function() C.App.open("Travel") end },
			{ "quests", "Quests", function() C.App.open("Quests") end },
			{ "powers", "Powers", function() C.App.open("Powers") end },
			{ "menu", "Menu", function() C.App.open("Menu") end },
		}
	for i, x in list do
		local b = U.button(right, { size = O(60, 56), order = i, color = T.panel, alpha = 0.12, corner = 14, name = x[2], onClick = x[3] })
		U.icon(b, x[1], 25, T.white, { pos = UDim2.new(0.5, 0, 0, 7), anchor = V2(0.5, 0), cut = T.panel })
		U.text(
			b,
			x[2],
			{ size = 13, weight = "bold", align = "Center", color = T.soft, pos = UDim2.new(0, 0, 1, -20), w = UDim2.new(1, 0, 0, 16) }
		)
		ui.shortcuts[x[2]] = b
	end
end
function H.wallet()
	if not ui.wallet then return end
	for _, c in ui.wallet:GetChildren() do
		if c:IsA("Frame") then c:Destroy() end
	end
	for i, k in { "credits", "shards" } do
		local p = U.box(ui.wallet, { size = O(0, 38), auto = "X", color = T.panel, alpha = 0.12, corner = 19, order = i, name = k })
		U.pad(p, 13, 0)
		U.list(p, "x", 6)
		U.icon(p, k, 20, k == "credits" and T.gold or T.cyan, { cut = T.panel, order = 1 })
		U.text(p, U.Format.num(S.data[k]), { size = 17, weight = "heavy", w = O(0, 38), auto = "X", order = 2 })
	end
end
function H.badges()
	if not ui.shortcuts or not S.data then return end
	local q, p, a, m = S.waiting()
	for name, n in { Quests = q + p + a, Powers = m, Menu = 0 } do
		local b = ui.shortcuts[name]
		if b then
			local old = b:FindFirstChild("Badge")
			if old then old:Destroy() end
			if n > 0 then U.badge(b, n) end
		end
	end
end
-- quest tracker or tutorial step
function H.hint()
	if not layer or not S.data then return end
	if ui.hint then
		ui.hint:Destroy()
		ui.hint = nil
	end
	if S.inArena() then return end
	local t = C.Guide.tutorial()
	if t then
		local f = U.box(layer, { size = O(330, 0), auto = "Y", pos = O(12, 56), color = T.panel, alpha = 0.08, corner = 16, name = "Hint" })
		U.stroke(f, T.gold, 1.5, 0.2)
		U.pad(f, 14, 11)
		U.list(f, "y", 6)
		local top = U.box(f, { size = UDim2.new(1, 0, 0, 24), order = 1 })
		U.icon(top, t.icon, 22, T.gold, { cut = T.panel })
		U.text(top, `First steps  {t.n} of 3`, { size = 14, weight = "bold", color = T.gold, pos = O(30, 1), w = UDim2.new(1, -90, 0, 20) })
		U.button(top, {
			label = "Skip",
			size = O(58, 30),
			textSize = 14,
			style = "flat",
			pos = UDim2.new(1, 0, 0, -4),
			anchor = V2(1, 0),
			onClick = function()
				C.App.confirm({
					title = "Skip the first steps?",
					text = "You keep everything you have. Quests still show the way.",
					yes = "Skip",
					onYes = function() C.Net.act("SkipTutorial") end,
				})
			end,
		})
		U.text(f, t.text, { size = 16, weight = "bold", wrap = true, order = 2, w = UDim2.new(1, 0, 0, 20) })
		if t.go then
			U.button(f, {
				label = "Open " .. t.go,
				style = "primary",
				size = O(170, 42),
				order = 3,
				textSize = 16,
				onClick = function() C.App.open(t.go) end,
			})
		end
		ui.hint = f
		return
	end
	local q = S.data.quests.track and Quests.byId[S.data.quests.track]
	if not q or S.data.quests.done[q.id] or not S.questOpen(q) then
		q = nil
		for _, x in Quests.list do
			if S.questOpen(x) and (not q or S.questReady(x)) then
				q = x
				if S.questReady(x) then break end
			end
		end
	end
	if not q then return end
	local ready = S.questReady(q)
	local f = U.button(layer, {
		size = O(292, 0),
		pos = O(12, 56),
		color = T.panel,
		alpha = 0.22,
		corner = 14,
		name = "Hint",
		stroke = ready and T.gold or nil,
		onClick = function() C.App.open("Quests") end,
	})
	f.AutomaticSize = Enum.AutomaticSize.Y
	U.pad(f, 12, 9)
	U.list(f, "y", 3)
	U.text(f, q.name, { size = 15, weight = "heavy", color = T.gold, order = 1 })
	if ready then
		U.text(f, "Finished! Tap to claim", { size = 15, weight = "bold", order = 2 })
	else
		local p = S.data.quests.p[q.id] or {}
		for i, o in q.objectives do
			local n = math.min(p[tostring(i)] or 0, o.n)
			if n < o.n then
				U.text(
					f,
					`{o.label}  {U.Format.num(n)}/{U.Format.num(o.n)}`,
					{ size = 14, color = T.white, order = 1 + i, wrap = true, w = UDim2.new(1, 0, 0, 18) }
				)
			end
		end
	end
	ui.hint = f
end
-- drawn on the full screen, ignoring notches and top bar: shots leave from the true centre of the view
local function crosshair()
	local scoped = C.Hunt.scoped
	local f = U.box(aim, { size = O(80, 80), pos = SC(0.5, 0.5), anchor = HALF, name = "Crosshair", z = 2 })
	ui.cross = f
	local dot = U.box(f, { size = O(5, 5), pos = SC(0.5, 0.5), anchor = HALF, color = T.white, corner = 3 })
	U.stroke(dot, T.ink, 1.2, 0.3)
	ui.ticks = {}
	for i = 0, 3 do
		local tick = U.box(f, { size = i % 2 == 0 and O(3, 11) or O(11, 3), anchor = HALF, color = T.white, corner = 2 })
		U.stroke(tick, T.ink, 1, 0.5)
		ui.ticks[i] = tick
	end
	ui.marks = {}
	for i = 0, 3 do
		ui.marks[i] = U.box(f, {
			size = O(4, 18),
			pos = O(40 + (i < 2 and -17 or 17), 40 + (i % 2 == 0 and -17 or 17)),
			anchor = HALF,
			color = T.white,
			corner = 2,
			visible = false,
		})
		ui.marks[i].Rotation = (i == 0 or i == 3) and -45 or 45
	end
	ui.reason = U.text(aim, "", {
		size = 16,
		weight = "heavy",
		color = T.gold,
		align = "Center",
		shadow = true,
		pos = UDim2.new(0.5, 0, 0.5, 54),
		anchor = V2(0.5, 0),
		w = O(420, 22),
		name = "Reason",
	})
	ui.reason.TextTransparency, ui.reason.TextStrokeTransparency = 1, 1
	ui.charge = U.box(aim, {
		size = O(120, 8),
		pos = UDim2.new(0.5, 0, 0.5, 44),
		anchor = HALF,
		color = T.ink,
		alpha = 0.3,
		corner = 4,
		visible = false,
		name = "Charge",
	})
	ui.chargeFill = U.box(ui.charge, { size = SC(0, 1), color = T.gold, corner = 4 })
	if scoped then
		local s = math.min(C.App.design.X, C.App.design.Y) * 0.94
		local lens = U.box(aim, { size = O(s, s), pos = SC(0.5, 0.5), anchor = HALF, name = "Lens", z = 1 })
		U.corner(lens, s)
		-- a very thick stroke outside the circle darkens the rest of the view, on any aspect ratio
		U.make("UIStroke", { Color = T.ink, Thickness = C.App.design.X * C.App.scale, Transparency = 0.12 }, lens)
		local inner = U.box(aim, { size = O(s - 8, s - 8), pos = SC(0.5, 0.5), anchor = HALF, name = "LensRing", z = 1 })
		U.corner(inner, s)
		U.stroke(inner, Weapons.byId[S.weaponId()].c2, 2.5, 0.25)
		for i = 0, 1 do
			U.box(aim, {
				size = i == 0 and O(1.5, s * 0.32) or O(s * 0.32, 1.5),
				pos = i == 0 and UDim2.new(0.5, 0, 0.5, s * 0.3) or UDim2.new(0.5, 0, 0.5, 0),
				anchor = HALF,
				color = T.white,
				alpha = i == 0 and 0.45 or 1,
			})
		end
		ui.range = U.text(aim, "", {
			size = 15,
			weight = "heavy",
			align = "Center",
			shadow = true,
			color = T.soft,
			pos = UDim2.new(0.5, 0, 0.5, s * 0.36),
			anchor = HALF,
			w = O(260, 20),
		})
	end
end
local function targetCard()
	local f = U.box(layer, {
		size = O(300, 62),
		pos = UDim2.new(0.5, 0, 0, 66),
		anchor = V2(0.5, 0),
		color = T.panel,
		alpha = 0.12,
		corner = 14,
		visible = false,
		name = "Target",
	})
	ui.card = f
	ui.cardStroke = U.stroke(f, T.line, 1.5, 0.2)
	ui.cardIcon = U.box(f, { size = O(30, 30), pos = O(11, 9) })
	ui.cardName = U.text(f, "", { size = 17, weight = "heavy", pos = O(50, 7), w = O(240, 22) })
	ui.cardTip = U.text(f, "", { size = 13, color = T.soft, pos = O(50, 28), w = O(242, 17) })
	local _, fill = U.bar(f, 0, T.cyan, { size = UDim2.new(1, -24, 0, 6), pos = UDim2.new(0, 12, 1, -11) })
	ui.cardFill = fill
end
local function cell()
	local f = U.box(layer, {
		size = O(260, 46),
		pos = UDim2.new(0.5, C.App.touch() and C.App.design.X < 1000 and (S.setting("LeftHanded", false) and 60 or -60) or 0, 1, -10),
		anchor = V2(0.5, 1),
		name = "Cell",
	})
	ui.cellName = U.text(f, "", { size = 13, weight = "bold", color = T.soft, align = "Center", shadow = true, w = UDim2.new(1, 0, 0, 18) })
	local row = U.box(f, { size = O(260, 18), pos = O(0, 22), color = T.panel, alpha = 0.15, corner = 9 })
	ui.pips = {}
	local cap = math.max(1, math.floor(S.stats().cap + 0.5))
	local w = (260 - 8 - (cap - 1) * 3) / cap
	for i = 1, cap do
		local p = U.box(row, { size = O(w, 10), pos = O(4 + (i - 1) * (w + 3), 4), color = T.ink, corner = 4 })
		ui.pips[i] = U.box(p, { size = SC(1, 1), color = T.cyan, corner = 4 })
	end
end
local function abilities(side: number)
	ui.abilities = {}
	local l = S.loadout()
	local touch = C.App.touch()
	local n = S.abilitySlots()
	local size = touch and 72 or 64
	for i = 1, n do
		local pos
		if touch then -- an arc over the fire button
			local a = math.rad(n > 3 and 170 - (i - 1) * 32 or 168 - (i - 1) * 40)
			local r = 150
			pos = UDim2.new(side > 0 and 1 or 0, side * (-96 + math.cos(a) * r * 1), 1, -104 - math.sin(a) * r)
			if side < 0 then pos = UDim2.new(0, 96 - math.cos(a) * r, 1, -104 - math.sin(a) * r) end
		else
			pos = UDim2.new(1, -52 - (n - i) * 78, 1, -58)
		end
		local e = l[i]
		local b = round(layer, {
			icon = e and "ability" or "plus",
			size = size,
			pos = pos,
			name = "Ability" .. i,
			ring = e and e.power.c1 or T.muted,
			ringA = 0.1,
			alpha = e and 0.1 or 0.45,
			fg = T.soft,
			key = C.App.gamepad() and ({ "X", "Y", "B", "L1" })[i] or tostring(i),
			down = function()
				if e then
					C.Hunt.ability(i)
				else
					C.App.open("Powers")
				end
			end,
		})
		if e then
			b.Icon:Destroy()
			powerFace(b, e.power, e.inst.v, size)
		end
		ui.abilities[i] = { b = b, e = e, cd = cooldownShade(b, size) }
	end
end
local function huntControls()
	local side = S.setting("LeftHanded", false) and -1 or 1
	local touch = C.App.touch()
	local x = side > 0 and 1 or 0
	abilities(side)
	if touch then
		round(layer, {
			icon = "fire",
			name = "Fire",
			size = 112,
			iconK = 0.56,
			pos = UDim2.new(x, -96 * side, 1, -104),
			color = T.cyan,
			fg = T.ink,
			alpha = 0.12,
			ring = T.white,
			steer = true,
			down = C.Hunt.press,
			up = C.Hunt.release,
		})
		round(layer, {
			icon = "scope",
			name = "Scope",
			size = 78,
			pos = UDim2.new(x, -210 * side, 1, -58),
			color = C.Hunt.scoped and T.gold or T.panel,
			fg = C.Hunt.scoped and T.ink or T.white,
			steer = true,
			down = C.Hunt.toggleScope,
		})
		local spot = UDim2.new(x, -296 * side, 1, -50) -- nobody jumps while looking through a scope, so the two share a place
		if C.Hunt.scoped then
			round(layer, { icon = "zoom", name = "Zoom", size = 62, pos = spot, down = function() C.Hunt.cycleZoom() end })
		else
			round(layer, { icon = "up", name = "Jump", size = 62, pos = spot, down = C.Hunt.jump })
		end
	end
	-- the tuner shows a number as well as a colour
	local f = C.Hunt.freq
	local b = U.button(layer, {
		size = O(108, 44),
		pos = touch and UDim2.new(x, side > 0 and -306 or 306, 1, -112) or UDim2.new(1, -20, 1, -112),
		anchor = V2(touch and (side > 0 and 1 or 0) or 1, 0.5),
		color = T.panel,
		alpha = 0.15,
		corner = 22,
		stroke = T.freq[f],
		name = "Tune",
		onClick = C.Hunt.tune,
	})
	U.icon(b, "tune", 24, T.freq[f], { pos = O(12, 10), cut = T.panel })
	U.text(b, T.freqName[f], { size = 15, weight = "heavy", pos = O(44, 0), w = UDim2.new(1, -48, 1, 0) })
	if not touch then U.text(b, "T", { size = 12, weight = "heavy", color = T.muted, align = "Right", w = UDim2.new(1, -12, 1, 0) }) end
end
local function arenaControls()
	local l = S.loadout()
	if not l[C.Arena.slot] then
		for s in l do
			C.Arena.slot = s
			break
		end
	end
	local cur = l[C.Arena.slot]
	local side = S.setting("LeftHanded", false) and -1 or 1
	local touch = C.App.touch()
	local x = side > 0 and 1 or 0
	ui.moves, ui.picks = {}, {}
	if cur then
		local pad = C.App.gamepad()
		for i = 1, 3 do
			local m = Combat.move(cur.power.id, i)
			local size = ({ 112, 86, 86 })[i]
			local pos = touch
					and ({ UDim2.new(x, -96 * side, 1, -100), UDim2.new(x, -212 * side, 1, -66), UDim2.new(x, -172 * side, 1, -176) })[i]
				or UDim2.new(1, ({ -250, -152, -58 })[i], 1, -74)
			if not touch then size = 82 end
			local b = round(layer, {
				icon = ({ "strike", "ability", "ultimate" })[i],
				name = "Move" .. i,
				size = size,
				pos = pos,
				color = i == 1 and cur.power.c1:Lerp(T.panel, 0.25) or T.panel,
				ring = i == 3 and T.gold or cur.power.c1,
				ringA = 0.05,
				steer = true,
				key = pad and ({ "R2", "L2", "L1" })[i] or ({ "Click", "Q", "R" })[i],
				down = function() C.Arena.move(i) end,
			})
			U.text(b, m.name, {
				size = 13,
				weight = "heavy",
				align = "Center",
				shadow = true,
				pos = i == 1 and touch and UDim2.new(0.5, 0, 1, -20) or UDim2.new(0.5, 0, 0, -11),
				anchor = HALF,
				w = O(130, 18),
				z = 5,
			})
			ui.moves[i] = { b = b, m = m, cd = cooldownShade(b, size) }
		end
	end
	local low = touch and C.App.design.Y < 480 -- small phones: tighter column, bars at the top
	local n = 0
	for s in l do
		n = math.max(n, s)
	end
	for s = 1, n do
		if l[s] then
			local on = s == C.Arena.slot
			local size = on and 70 or 58
			local pos = touch
					and UDim2.new(
						x,
						(low and s == 4 and -112 or -44) * side,
						1,
						low and -202 - (math.min(s, 3) - 1) * 65 or -206 - (s - 1) * 74
					)
				or UDim2.new(1, -46, 1, -196 - (s - 1) * 78)
			local b = round(layer, {
				icon = "ability",
				name = "Pick" .. s,
				size = size,
				pos = pos,
				ring = on and T.white or l[s].power.c1,
				ringA = on and 0 or 0.3,
				key = tostring(s),
				down = function() C.Arena.pick(s) end,
			})
			b.Icon:Destroy()
			powerFace(b, l[s].power, l[s].inst.v, size)
		end
	end
	if touch then round(layer, { icon = "up", name = "Jump", size = 62, pos = UDim2.new(x, -296 * side, 1, -50), down = C.Hunt.jump }) end
	-- resolve, shield, ultimate
	local f = U.box(layer, {
		size = O(340, 64),
		pos = low and UDim2.new(0.5, 24, 0, 8) or UDim2.new(0.5, touch and -40 * side or 0, 1, -12),
		anchor = V2(0.5, low and 0 or 1),
		color = T.panel,
		alpha = 0.15,
		corner = 16,
		name = "Resolve",
	})
	U.icon(f, "heart", 22, T.good, { pos = O(12, 9), cut = T.panel })
	local _, r = U.bar(f, 1, T.good, { size = O(284, 14), pos = O(42, 13) })
	U.icon(f, "ultimate", 20, T.gold, { pos = O(13, 37), cut = T.panel })
	local _, ul = U.bar(f, 0, T.gold, { size = O(284, 9), pos = O(42, 43) })
	ui.resolve, ui.ult = r, ul
	ui.resolveText = U.text(f, "", { size = 12, weight = "heavy", align = "Center", pos = O(42, 12), w = O(284, 16), z = 4, shadow = true })
	ui.status = U.text(layer, "", {
		size = 18,
		weight = "heavy",
		align = "Center",
		shadow = true,
		color = T.gold,
		pos = UDim2.new(0.5, 0, 1, -100),
		anchor = HALF,
		w = O(400, 24),
	})
	-- score board, top right under the shortcuts
	ui.board = U.box(layer, { size = O(216, 0), auto = "Y", pos = O(12, 56), color = T.panel, alpha = 0.2, corner = 14, name = "Board" })
	U.pad(ui.board, 12, 8)
	U.list(ui.board, "y", 2)
end
local function stickArea()
	if not C.App.touch() then return end
	local left = not S.setting("LeftHanded", false)
	-- transparent, but it catches the thumb so that the camera does not turn while walking
	local a = U.make("TextButton", {
		Name = "StickArea",
		Text = "",
		AutoButtonColor = false,
		Selectable = false,
		BackgroundTransparency = 1,
		Size = UDim2.new(0.4, 0, 0.56, 0),
		Position = SC(left and 0 or 1, 1),
		AnchorPoint = V2(left and 0 or 1, 1),
		ZIndex = 1,
	}, layer)
	a.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then C.Hunt.stickBegin(input) end
	end)
	ui.stick = U.box(layer, {
		size = O(132, 132),
		pos = UDim2.new(left and 0 or 1, left and 118 or -118, 1, -118),
		anchor = HALF,
		color = T.panel,
		alpha = 0.6,
		corner = 66,
		z = 2,
		name = "Stick",
	})
	U.stroke(ui.stick, T.white, 2, 0.6)
	ui.knob = U.box(ui.stick, { size = O(58, 58), pos = SC(0.5, 0.5), anchor = HALF, color = T.white, alpha = 0.35, corner = 29, z = 3 })
	ui.stickHome = ui.stick.Position
end
function H.stick(from: Vector2?, v: Vector2?)
	if not ui.stick or not ui.stick.Parent then return end
	if not from then
		ui.stick.Position = ui.stickHome
		ui.knob.Position = SC(0.5, 0.5)
		return
	end
	local k = C.App.scale
	local at = from - layer.AbsolutePosition
	ui.stick.Position = O(at.X / k, at.Y / k)
	ui.knob.Position = UDim2.new(0.5, (v :: Vector2).X / k, 0.5, (v :: Vector2).Y / k)
end

------------------------------------------------------------------ event / encounter strip
function H.event()
	if not layer or not S.data then return end
	if ui.event then
		ui.event:Destroy()
		ui.event = nil
	end
	if S.inArena() then return end
	local b = C.Bosses.info()
	local e = C.World.event
	local name, tip, color, icon
	if b then
		name, tip, color, icon = b.def.name .. ": " .. b.phase.name, b.phase.tip, b.def.color, "heart"
	elseif e.active then
		local d = Events.byId[e.id]
		name, tip, color, icon = d.name, nil, d.color, "events"
		if not table.find(d.dims, S.dim()) then tip = "Happening in " .. Dimensions.byId[d.dims[1]].name end
	else
		return
	end
	local f = U.box(layer, {
		size = O(330, tip and 62 or 46),
		pos = UDim2.new(0.5, C.App.design.X < 1150 and 0 or 0, 0, 6),
		anchor = V2(0.5, 0),
		color = T.panel,
		alpha = 0.12,
		corner = 14,
		name = "Event",
	})
	U.stroke(f, color, 1.5, 0.25)
	U.icon(f, icon, 20, color, { pos = O(11, 7), cut = T.panel })
	U.text(f, name, { size = 15, weight = "heavy", pos = O(40, 5), w = O(220, 22) })
	ui.eventTime = U.text(f, "", { size = 14, weight = "bold", color = T.soft, align = "Right", pos = O(262, 5), w = O(56, 22) })
	local _, fill = U.bar(f, 0, color, { size = O(306, 7), pos = O(12, 31) })
	ui.eventFill = fill
	if tip then U.text(f, tip, { size = 13, color = T.soft, pos = O(12, 41), w = O(306, 17), align = "Center" }) end
	ui.event = f
	if ui.card then ui.card.Position = UDim2.new(0.5, 0, 0, tip and 76 or 60) end
end

------------------------------------------------------------------ life cycle
function H.build()
	if not S.data then return end
	gui.Enabled, aimGui.Enabled = shown, shown
	for _, c in aim:GetChildren() do
		if not c:IsA("UIScale") then c:Destroy() end
	end
	for _, c in layer:GetChildren() do
		if c.Name ~= "Feed" and not c:IsA("UIScale") then c:Destroy() end
	end
	ui = { feed = ui.feed }
	stickArea()
	topBar()
	H.wallet()
	crosshair()
	if S.inArena() then
		arenaControls()
	else
		huntControls()
		cell()
		targetCard()
	end
	C.Guide.build(aim)
	H.hint()
	H.event()
	H.badges()
end
H.mode = function() H.build() end
function H.visible(on: boolean)
	shown = on
	gui.Enabled, aimGui.Enabled = on, on
	if on then
		H.hint()
		H.badges()
		H.wallet()
	end
end
function H.hit(kind: string)
	hitT, hitKind = os.clock(), kind
end
function H.hurt() hurtT = os.clock() end
local reasonT = 0
function H.reason(text: string)
	if ui.reason then
		ui.reason.Text = text
		reasonT = os.clock()
	end
end
function H.pulse(_: string) H.wallet() end
function H.feed(text: string, color: Color3, big: boolean?)
	local f = ui.feed
	if not f then return end
	local kids = {}
	for _, k in f:GetChildren() do
		if k:IsA("TextLabel") then table.insert(kids, k) end
	end
	table.sort(kids, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
	if #kids >= 4 then kids[1]:Destroy() end
	H.n = (H.n or 0) + 1
	local l = U.text(
		f,
		text,
		{ size = big and 22 or 16, weight = "heavy", color = color:Lerp(T.white, 0.35), align = "Center", shadow = true, order = H.n }
	)
	task.delay(big and 1.8 or 3, function() l:Destroy() end)
end
function H.place(def: any)
	H.feed(def.name, T.white, true)
	H.event()
end
function H.results(board: { any })
	local me = tostring(S.me.UserId)
	for place, r in board do
		if r.id == me then H.feed(place == 1 and "You won the round!" or `Round over: #{place}`, T.gold, true) end
	end
end
-- a quick cover for teleports; also hides streaming
function H.flash(text: string?)
	fadeGui.Enabled = true
	fadeBox.BackgroundTransparency = 0
	fadeBox.Title.Text = text or fadeBox.Title.Text
	fadeBox.Title.TextTransparency = 0
	H.flashId = (H.flashId or 0) + 1
	local id = H.flashId
	task.delay(0.75, function()
		if id ~= H.flashId then return end
		TweenService:Create(fadeBox, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(fadeBox.Title, TweenInfo.new(0.35), { TextTransparency = 1 }):Play()
		task.wait(0.5)
		if id == H.flashId then
			fadeGui.Enabled = false
			fadeBox.Title.Text = ""
		end
	end)
end

local acc = 0
local function step(dt: number)
	if not S.data or not gui.Enabled then return end
	local now = os.clock()
	-- crosshair: spread follows stability, marks flash on hits
	if ui.cross then
		local spread = C.Hunt.scoped and 9 + 10 * (1 - math.min(1, C.Hunt.steady)) or 15
		local color = C.Hunt.scoped and C.Hunt.steady >= 1 and T.gold or T.white
		for i, tick in ui.ticks do
			tick.Position = O(40 + (i == 1 and spread or i == 3 and -spread or 0), 40 + (i == 0 and -spread or i == 2 and spread or 0))
			tick.BackgroundColor3 = color
		end
		local f = (now - hitT) / 0.28
		for _, m in ui.marks do
			m.Visible = f < 1 and hitKind ~= "miss"
			if m.Visible then
				m.BackgroundColor3 = hitKind == "crit" and T.gold or hitKind == "block" and T.muted or T.white
				m.BackgroundTransparency = f * f
				m.Size = O(4, hitKind == "crit" and 24 or 16)
			end
		end
		local r = math.clamp((now - reasonT - 0.8) / 0.4, 0, 1)
		ui.reason.TextTransparency, ui.reason.TextStrokeTransparency = r, 0.45 + r * 0.55
		local c = C.Hunt.charge
		ui.charge.Visible = c > 0
		ui.chargeFill.Size = SC(c, 1)
	end
	if ui.abilities then
		for _, a in ui.abilities do
			if a.e then
				local left = C.Hunt.cooldown(a.e.power.id)
				a.cd.shade.Visible = left > 0
				if left > 0 then a.cd.n.Text = left > 9.9 and tostring(math.ceil(left)) or string.format("%.1f", left) end
			end
		end
	end
	if ui.pips then
		local c = S.cell()
		for i, p in ui.pips do
			p.Size = SC(math.clamp(c - i + 1, 0, 1), 1)
			p.BackgroundColor3 = c >= i and T.cyan or T.line
		end
	end
	if ui.moves then
		local ult = S.me:GetAttribute("Ult") or 0
		for i, m in ui.moves do
			local left = C.Arena.cooldown(C.Arena.slot, i)
			local locked = m.m.ult and ult < Combat.UltNeed
			m.cd.shade.Visible = left > 0 or locked
			m.cd.n.Text = locked and `{math.floor(ult / Combat.UltNeed * 100)}%` or left > 0 and string.format("%.1f", left) or ""
		end
		local r, sh = S.me:GetAttribute("Resolve") or 0, S.me:GetAttribute("Shield") or 0
		ui.resolve.Size = SC(math.clamp(r / Combat.MaxResolve, 0, 1), 1)
		ui.resolve.BackgroundColor3 = sh > 0 and T.cyan or r < 150 and T.bad or T.good
		ui.resolveText.Text = sh > 0 and `{r}  +{sh}` or tostring(r)
		ui.ult.Size = SC(math.clamp(ult / Combat.UltNeed, 0, 1), 1)
	end
	acc += dt
	if acc < 0.12 then return end
	acc = 0
	if ui.card then
		local tg = C.Hunt.target
		local x = tg and tg.ent
		ui.card.Visible = x ~= nil and not x.leave
		if x and not x.leave then
			local p = Powers.byId[x.e.power]
			if ui.cardFor ~= x then
				ui.cardFor = x
				for _, c in ui.cardIcon:GetChildren() do
					c:Destroy()
				end
				local col = require(Shared.Config.Rarity).byId[p.rarity].color
				U.icon(ui.cardIcon, p.rarity, 28, col, { cut = T.panel })
				ui.cardStroke.Color = col
				local known = S.data.atlas[p.id] ~= nil
				ui.cardName.Text = (x.e.variant and (string.gsub(x.e.variant, "(%l)(%u)", "%1 %2")) .. " " or "")
					.. (known and p.name or p.name .. "  (new)")
			end
			local rule = Rules[x.e.capture]
			local out = tg.dist > S.stats().range * 1.6
			ui.cardTip.Text = out and "Too far for this rifle" or `{math.floor(tg.dist)} studs.  {rule.tip}`
			ui.cardTip.TextColor3 = out and T.bad or T.soft
			ui.cardFill.Size = SC(math.clamp(x.e.energy / x.e.max, 0, 1), 1)
			if x.e.capture == "frequency" and C.Hunt.freq ~= x.e.freq then
				ui.cardTip.Text = `Tune to {T.freqName[x.e.freq]} first`
				ui.cardTip.TextColor3 = T.gold
			end
		end
	end
	if ui.range then
		local st = S.stats()
		ui.range.Text =
			`x{string.format("%.1f", C.Hunt.zoomValue())}   {C.Hunt.target and math.floor(C.Hunt.target.dist) .. " / " or ""}{math.floor(
				st.range
			)} studs`
	end
	if ui.cellName then ui.cellName.Text = Weapons.byId[S.weaponId()].name .. (S.trial and " (trial)" or "") end
	if ui.event then
		local b, e = C.Bosses.info(), C.World.event
		local left, f
		if b then
			left, f = b.left, b.energy / b.max
		elseif e.active then
			left, f = e.endsAt - workspace:GetServerTimeNow(), e.progress / math.max(1, e.goal)
		end
		if left then
			ui.eventTime.Text = U.Format.time(math.max(0, left))
			ui.eventFill.Size = SC(math.clamp(f, 0, 1), 1)
		end
	end
	if ui.status then
		local st = S.me:GetAttribute("Status") or ""
		local a = C.Arena.state
		local down = S.me:GetAttribute("Down")
		ui.status.Text = down and "Fading back in..."
			or st ~= "" and string.upper((string.gsub(st, ",", "  ")))
			or a.phase == "intermission" and `Next round in {math.max(0, math.ceil(a.ends - workspace:GetServerTimeNow()))}`
			or ""
		if ui.boardAt ~= a then
			ui.boardAt = a
			for _, c in ui.board:GetChildren() do
				if c:IsA("TextLabel") then c:Destroy() end
			end
			ui.boardTime = U.text(ui.board, "", { size = 15, weight = "heavy", color = T.gold, order = 0 })
			local shownRows = 0
			for i, r in a.board do
				if shownRows < 6 then
					shownRows += 1
					U.text(
						ui.board,
						`{i}.  {r.name}   {r.score}`,
						{ size = 14, weight = "bold", color = r.id == tostring(S.me.UserId) and T.cyan or T.soft, order = i }
					)
				end
			end
		end
		if ui.boardTime then
			ui.boardTime.Text = a.phase == "round"
					and "Round " .. a.round .. "   " .. U.Format.time(math.max(0, a.ends - workspace:GetServerTimeNow()))
				or "Warm-up"
		end
	end
	-- edges of the screen: hurt and dimmed sight
	local alpha = 1
	if S.inArena() then
		if C.Arena.has("blind") then
			alpha = 0.12
		elseif now - hurtT < 0.3 then
			alpha = 0.72 + (now - hurtT)
		end
	end
	ui.veilA = alpha
	H.veil.BackgroundTransparency = math.min(1, alpha)
	H.veil.BackgroundColor3 = C.Arena.has("blind") and T.ink or T.bad
end
H.step = step
function H.init(c: any)
	C, U, S = c, c.U, c.State
	T = U.T
	gui = C.App.gui("Hud", 5)
	layer = C.App.layer(gui)
	aimGui = C.App.gui("Aim", 4, Enum.ScreenInsets.None)
	aim = C.App.layer(aimGui)
	ui.feed = U.box(layer, { size = O(520, 120), pos = UDim2.new(0.5, 0, 0, 136), anchor = V2(0.5, 0), name = "Feed", z = 4 })
	U.list(ui.feed, "y", 2, "center")
	local veilGui = C.App.gui("Veil", 3, Enum.ScreenInsets.None)
	H.veil = U.box(veilGui, { color = T.ink, alpha = 1, name = "Veil" })
	fadeGui = C.App.gui("Fade", 60, Enum.ScreenInsets.None)
	fadeGui.Enabled = false
	fadeBox = U.box(fadeGui, { color = T.night, name = "Cover" })
	U.text(
		fadeBox,
		"",
		{ name = "Title", size = 34, weight = "heavy", align = "Center", pos = SC(0.5, 0.5), anchor = HALF, w = UDim2.new(1, 0, 0, 50) }
	)
	local wanted: { [string]: boolean } = {}
	S.changed:Connect(function(k)
		if not S.data then return end
		if k.credits or k.shards then H.wallet() end
		if k.weapon or k.weapons or k.trial or k.settings or k.ascension or k.equipped or k.powers then wanted.build = true end
		if k.quests or k.daily or k.weekly or k.stats or k.atlas or k.ach or k.milestones then wanted.badges = true end
	end)
	-- rebuilds are merged: a burst of server updates costs one redraw
	task.spawn(function()
		while true do
			task.wait(0.25)
			if wanted.build then
				wanted.build = nil
				local sig = `{S.weaponId()}{S.stats().cap}{S.abilitySlots()}{S.setting("LeftHanded", false)}`
				for s, l in S.loadout() do
					sig ..= s .. l.power.id .. (l.inst.v or "")
				end
				if sig ~= H.sig then
					H.sig = sig
					H.build()
				end
			end
			if wanted.badges then
				wanted.badges = nil
				H.badges()
				H.hint()
			end
		end
	end)
	RunService.RenderStepped:Connect(step)
end
return H
