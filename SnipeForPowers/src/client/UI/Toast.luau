--!nonstrict
-- Short messages, celebrations and the capture card. Queued so that nothing covers the middle of the screen for long.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Shared = ReplicatedStorage.Shared
local Powers = require(Shared.Data.Powers)
local Rarity = require(Shared.Config.Rarity)
local Variants = require(Shared.Config.Variants)
local Items = require(Shared.Data.ShopDatabase)
local N = {}
local C: any
local U: any
local T: any
local stack: any, center: any
local O, S = UDim2.fromOffset, UDim2.fromScale
local queue: { any } = {}
local showing = false
local order = 0
local COLOR: any
local function fadeOut(f: any, t: number)
	task.delay(t, function()
		if not f.Parent then return end
		local x = f:FindFirstChildOfClass("UIScale") or U.make("UIScale", { Scale = 1 }, f)
		TweenService:Create(x, TweenInfo.new(0.16), { Scale = 0.01 }):Play()
		task.wait(0.18)
		f:Destroy()
	end)
end
local last, lastAt = "", 0
function N.show(text: string, kind: string?)
	if text == last and os.clock() - lastAt < 1.2 then return end
	last, lastAt = text, os.clock()
	order += 1
	local kids = stack:GetChildren()
	local rows = {}
	for _, k in kids do
		if k:IsA("Frame") then table.insert(rows, k) end
	end
	table.sort(rows, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
	while #rows >= 3 do
		table.remove(rows, 1):Destroy()
	end
	local c = COLOR[kind or "info"] or T.cyan
	local f = U.box(stack, { size = O(0, 0), auto = "XY", color = T.panel, corner = 16, order = order, name = "Toast" })
	U.make("UISizeConstraint", { MaxSize = Vector2.new(math.min(520, C.App.design.X - 60), 200) }, f)
	U.stroke(f, c, 1.5, 0.2)
	U.pad(f, 16, 9)
	U.list(f, "x", 9)
	U.icon(
		f,
		kind == "good" and "check" or kind == "warn" and "info" or kind == "event" and "events" or "info",
		20,
		c,
		{ cut = T.panel, order = 1 }
	)
	U.text(f, text, { size = 16, weight = "bold", w = O(0, 20), auto = "XY", wrap = false, order = 2 })
	fadeOut(f, 2.2 + #text * 0.035)
end
local function next_()
	if showing or #queue == 0 then return end
	showing = true
	local item = table.remove(queue, 1)
	local f = item.build()
	C.Audio.play(item.sound or "reward")
	if not U.reduced() then
		local s = U.make("UIScale", { Scale = 0.7 }, f)
		TweenService:Create(s, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end
	local time_ = #queue > 2 and 1.3 or item.time or 2.6
	fadeOut(f, time_)
	task.delay(time_ + 0.25, function()
		showing = false
		next_()
	end)
end
local function push(build: () -> any, time_: number?, sound: string?)
	table.insert(queue, { build = build, time = time_, sound = sound })
	while #queue > 5 do
		table.remove(queue, 1)
	end
	next_()
end
local function banner(icon: string, over: string, title: string, color: Color3, sub: string?, reward: any?): any
	local f = U.box(
		center,
		{ size = O(0, 0), auto = "XY", color = T.panel, corner = 20, name = "Banner", pos = S(0.5, 0), anchor = Vector2.new(0.5, 0) }
	)
	U.stroke(f, color, 2)
	U.pad(f, 22, 12)
	U.list(f, "x", 14)
	U.icon(f, icon, 40, color, { cut = T.panel, order = 1 })
	local col = U.box(f, { size = O(0, 0), auto = "XY", order = 2 })
	U.list(col, "y", 1)
	U.text(col, over, { size = 14, weight = "bold", color = color, w = O(0, 18), auto = "X", order = 1 })
	U.text(col, title, { size = 22, weight = "heavy", w = O(0, 28), auto = "X", order = 2 })
	if sub then U.text(col, sub, { size = 15, color = T.soft, w = O(0, 20), auto = "X", order = 3 }) end
	if reward then U.cost(col, reward, { plus = true, order = 4, cut = T.panel, free = false }) end
	return f
end
function N.capture(e: any)
	push(function()
		local p = Powers.byId[e.power]
		local r = Rarity.byId[p.rarity]
		local f = U.box(
			center,
			{ size = O(392, 112), color = T.panel, corner = 20, name = "Capture", pos = S(0.5, 0), anchor = Vector2.new(0.5, 0) }
		)
		U.stroke(f, r.color, 2)
		local pic = U.box(f, { size = O(92, 92), pos = O(10, 10), color = r.color:Lerp(T.panel, 0.75), corner = 14 })
		C.Preview.power(pic, e.power, e.variant, {})
		U.text(
			f,
			e.isNew and "New discovery!" or e.oneShot and "One shot!" or "Captured",
			{ size = 14, weight = "bold", color = e.isNew and T.gold or T.cyan, pos = O(116, 10), w = O(262, 18) }
		)
		U.text(f, p.name, { size = 21, weight = "heavy", pos = O(116, 28), w = O(262, 28) })
		local row = U.box(f, { size = O(262, 24), pos = O(116, 56) })
		U.list(row, "x", 12)
		U.rarity(row, p.rarity, { order = 1, cut = T.panel })
		if e.variant then
			U.text(row, Variants.byId[e.variant].id, { size = 14, weight = "bold", color = T.gold, w = O(0, 20), auto = "X", order = 2 })
		end
		local row2 = U.box(f, { size = O(262, 24), pos = O(116, 80) })
		U.list(row2, "x", 14)
		U.cost(row2, { credits = e.credits, shards = e.shards }, { plus = true, order = 1, cut = T.panel })
		U.text(row2, `{e.dist} studs`, { size = 15, color = T.soft, w = O(0, 20), auto = "X", order = 2 })
		return f
	end, 2.3, e.isNew and "discover" or "capture")
end
function N.celebrate(e: any)
	if e.kind == "rare" then
		if e.who == C.State.me.DisplayName then return end
		N.show(`{e.who} captured {Powers.byId[e.power].name} ({Powers.byId[e.power].rarity})`, "event")
	elseif e.kind == "quest" then
		push(function() return banner("quests", "Quest finished", e.title, T.gold, "Open Quests to claim your reward") end)
	elseif e.kind == "reward" then
		push(function() return banner("gift", "Reward", e.title, T.cyan, nil, e.reward) end)
	elseif e.kind == "secret" then
		push(
			function()
				return banner(
					"eye",
					"Secret found",
					e.title,
					T.purple,
					e.unlocks and `Something new can appear: {Powers.byId[e.unlocks].name}` or nil,
					e.reward
				)
			end,
			3.4
		)
	elseif e.kind == "dimension" then
		push(function() return banner("travel", "New dimension", e.title, T.cyan, e.sub) end, 3.2)
	elseif e.kind == "ascension" then
		push(function() return banner("mastery", "Ascended", e.title, T.gold, "New perks are ready to choose") end, 3.2)
	elseif e.kind == "fusion" then
		push(function() return banner("fusion", e.fresh and "New recipe" or "Fusion", e.title, T.purple) end)
	end
end
N.items = Items
function N.init(c: any)
	C, U = c, c.U
	T = U.T
	COLOR = { info = T.cyan, good = T.good, warn = T.gold, event = T.purple }
	local layer = C.App.layer(C.App.gui("Toasts", 50))
	stack = U.box(layer, { size = O(560, 160), pos = UDim2.new(0.5, 0, 1, -150), anchor = Vector2.new(0.5, 1), name = "Stack" })
	U.list(stack, "y", 6, "center", "bottom")
	center = U.box(layer, { size = O(500, 120), pos = UDim2.new(0.5, 0, 0, 74), anchor = Vector2.new(0.5, 0), name = "Center" })
	C.Net.on("Notify", N.show)
	C.Net.on("Celebrate", N.celebrate)
end
return N
