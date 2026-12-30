--!nonstrict
--[[ The window manager: root ScreenGuis, device scaling, one open screen at a time, confirmations.
	A screen module = { title, icon, watch = {state keys}, render = function(body, ui, arg) }. `ui` keeps the screen's own
	small state (selected tab, page...) and `ui.refresh()` draws it again. ]]
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local A = {}
local C: any
local U: any
local T: any
local O, S = UDim2.fromOffset, UDim2.fromScale
A.scale = 1
A.view = Vector2.new(1280, 720)
A.openId = nil :: string?
local root: any, windowGui: any, holder: any
local scales: { any } = {}
local current: any = nil
local history: { any } = {}
A.screens = {} :: { [string]: any }

function A.gui(name: string, order: number, insets: any?): any
	local g = U.make("ScreenGui", {
		Name = name,
		DisplayOrder = order,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ScreenInsets = insets or Enum.ScreenInsets.CoreUISafeInsets,
	}, root)
	return g
end
-- a full-size layer measured in design pixels
function A.layer(gui: any): any
	local f = U.box(gui, { name = "Layer", anchor = Vector2.new(0.5, 0.5), pos = S(0.5, 0.5) })
	local s = U.make("UIScale", { Scale = A.scale }, f)
	table.insert(scales, { s = s, f = f })
	f.Size = S(1 / A.scale, 1 / A.scale)
	return f
end
function A.measure()
	local cam = workspace.CurrentCamera
	local v = cam and cam.ViewportSize or Vector2.new(1280, 720)
	if v.X < 50 then v = Vector2.new(1280, 720) end
	local user = C.State.data and C.State.setting("UiScale", 1) or 1
	A.view = v
	A.scale = math.clamp(math.min(v.X / 1120, v.Y / 760), 0.86, 1.5) * math.clamp(user, 0.8, 1.2)
	A.design = Vector2.new(v.X / A.scale, v.Y / A.scale)
	for _, x in scales do
		x.s.Scale = A.scale
		x.f.Size = S(1 / A.scale, 1 / A.scale)
	end
end
A.touchMode = UserInputService.TouchEnabled
function A.touch(): boolean return A.touchMode end -- follows the last device used: an iPad with a mouse gets mouse controls
function A.gamepad(): boolean return string.find(tostring(UserInputService:GetLastInputType()), "Gamepad") ~= nil end
local function focus()
	if not A.gamepad() then return end
	for _, d in holder:GetDescendants() do
		if d:IsA("GuiButton") and d.Name ~= "Close" then
			GuiService.SelectedObject = d
			return
		end
	end
end

local function draw()
	local cur = current
	if not cur then return end
	local keep = {}
	for _, d in cur.body:GetDescendants() do
		if d:IsA("ScrollingFrame") then keep[d.Name] = d.CanvasPosition end
	end
	C.Preview.reclaim(cur.body)
	for _, c in cur.body:GetChildren() do
		c:Destroy()
	end
	local ok, err = pcall(cur.def.render, cur.body, cur.ui, cur.arg)
	if not ok then
		warn("[SnipeForPowers] screen " .. cur.id .. ": " .. tostring(err))
		for _, c in cur.body:GetChildren() do
			c:Destroy()
		end
		U.empty(cur.body, "This page tripped over itself", "Close it and open it again.", { label = "Close", onClick = A.close })
	end
	if current ~= cur then return end -- the page sent the player somewhere else while it was drawing
	for _, d in cur.body:GetDescendants() do
		if d:IsA("ScrollingFrame") and keep[d.Name] and cur.keepScroll then d.CanvasPosition = keep[d.Name] end
	end
	cur.keepScroll = true
	focus()
end
local pending = false
function A.refresh()
	if pending then return end
	pending = true
	task.defer(function()
		pending = false
		draw()
	end)
end
function A.isOpen(): boolean return current ~= nil end
function A.close()
	if not current then return end
	local w = current.window
	current = nil
	A.openId = nil
	history = {}
	GuiService.SelectedObject = nil
	windowGui.Enabled = false
	C.Preview.reclaim(w)
	w:Destroy()
	C.Hud.visible(true)
	C.Audio.play("close")
end
function A.back()
	local prev = table.remove(history)
	if not prev then
		A.close()
		return
	end
	A.open(prev.id, prev.arg, true, prev.ui)
end
function A.open(id: string, arg: any?, isBack: boolean?, ui: any?)
	local def = A.screens[id]
	if not def then
		warn("no screen " .. id)
		return
	end
	if C.State.inArena() and id ~= "Settings" and id ~= "Arena" and id ~= "Menu" then
		C.Toast.show("Leave the ring first", "info")
		return
	end
	C.Hunt.unscope()
	C.Dialogue.close()
	if current then
		if not isBack and current.id ~= id then table.insert(history, { id = current.id, arg = current.arg, ui = current.ui }) end
		C.Preview.reclaim(current.window)
		current.window:Destroy()
	else
		C.Audio.play("open")
	end
	while #history > 6 do
		table.remove(history, 1)
	end
	windowGui.Enabled = true
	C.Hud.visible(false)
	-- the room between notches, top bar and home indicator, in design pixels
	local real = windowGui.AbsoluteSize / A.scale
	local d = real.X > 200 and real or A.design - Vector2.new(0, 58 / A.scale)
	local w, h = math.min(1060, d.X - 20), math.min(690, d.Y - (d.Y < 600 and 12 or 40))
	local win = U.box(
		holder,
		{ size = O(w, h), pos = S(0.5, 0.5), anchor = Vector2.new(0.5, 0.5), color = T.panel, corner = 22, name = "Window_" .. id }
	)
	win.Active = true
	U.stroke(win, T.line, 2)
	local head = U.box(win, { size = UDim2.new(1, 0, 0, 64), name = "Head" })
	local x = 20
	if #history > 0 then
		U.button(head, { icon = "back", size = O(48, 48), pos = O(12, 9), name = "Back", onClick = A.back })
		x = 72
	end
	U.icon(head, def.icon, 30, T.cyan, { pos = O(x, 17), cut = T.panel })
	U.text(
		head,
		type(def.title) == "function" and def.title(arg) or def.title,
		{ size = 24, weight = "heavy", w = O(330, 40), pos = O(x + 42, 13) }
	)
	local bal = U.box(head, { size = O(0, 40), auto = "X", pos = UDim2.new(1, -76, 0, 12), anchor = Vector2.new(1, 0), name = "Balance" })
	U.button(
		head,
		{ icon = "close", size = O(48, 48), pos = UDim2.new(1, -12, 0, 9), anchor = Vector2.new(1, 0), name = "Close", onClick = A.close }
	)
	local body = U.box(win, { size = UDim2.new(1, -36, 1, -80), pos = O(18, 66), name = "Body" })
	current = { id = id, def = def, window = win, body = body, arg = arg, ui = ui or {}, balance = bal, w = w - 36, h = h - 80 }
	current.ui.refresh = A.refresh
	current.ui.w, current.ui.h = current.w, current.h
	A.openId = id
	A.balance()
	draw()
	if current == nil or current.window ~= win then return end
	if not U.reduced() and not isBack then
		win.Position = UDim2.new(0.5, 0, 0.5, 26)
		TweenService:Create(win, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = S(0.5, 0.5) }):Play()
	end
	C.Guide.opened(id)
end
function A.balance()
	if not current then return end
	local b, d = current.balance, C.State.data
	for _, c in b:GetChildren() do
		c:Destroy()
	end
	U.list(b, "x", 8)
	for i, k in { "credits", "shards", "tokens", "eventTokens" } do
		if i <= 2 or d[k] > 0 and A.design.X > 900 then
			local chip = U.box(b, { size = O(0, 36), auto = "X", color = T.card, corner = 18, order = i, name = k })
			U.pad(chip, 12, 0)
			U.cost(chip, { [k] = math.max(d[k], 0) }, { size = O(0, 36), free = false })
			if d[k] == 0 then
				U.icon(chip, k, 19, T.muted, { pos = O(0, 8) })
				U.text(chip, "0", { size = 16, weight = "heavy", w = O(18, 36), pos = O(26, 0) })
			end
		end
	end
end

-- o: title, text, yes, no, danger, cost, onYes, build(frame)
function A.confirm(o: any)
	local shade = U.make("TextButton", {
		Name = "Shade",
		Size = S(2, 2),
		Position = S(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = T.ink,
		BackgroundTransparency = 0.35,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 20,
		Selectable = false,
	}, A.modalLayer)
	local w = U.box(shade, {
		size = O(math.min(480, A.design.X - 40), 0),
		auto = "Y",
		pos = S(0.5, 0.5),
		anchor = Vector2.new(0.5, 0.5),
		color = T.panel,
		corner = 20,
		name = "Confirm",
	})
	U.stroke(w, o.danger and T.bad or T.line, 2)
	U.pad(w, 22, 20)
	U.list(w, "y", 12)
	U.text(w, o.title, { size = 22, weight = "heavy", order = 1 })
	if o.text then U.text(w, o.text, { size = 16, color = T.soft, wrap = true, order = 2, w = UDim2.new(1, 0, 0, 20) }) end
	if o.build then o.build(U.box(w, { size = UDim2.new(1, 0, 0, 0), auto = "Y", order = 3 })) end
	if o.cost then U.cost(w, o.cost, { order = 4, check = true }) end
	local row = U.box(w, { size = UDim2.new(1, 0, 0, 50), order = 5 })
	local function done()
		shade:Destroy()
		if current then focus() end
	end
	U.button(row, { label = o.no or "Cancel", size = UDim2.new(0.5, -6, 1, 0), name = "No", onClick = done })
	U.button(row, {
		label = o.yes or "Confirm",
		style = o.danger and "danger" or "primary",
		size = UDim2.new(0.5, -6, 1, 0),
		pos = S(1, 0),
		anchor = Vector2.new(1, 0),
		name = "Yes",
		onClick = function()
			done()
			o.onYes()
		end,
	})
	shade.Activated:Connect(function() end)
	if A.gamepad() then GuiService.SelectedObject = row.No end
	return shade
end

function A.init(c: any)
	C, U = c, c.U
	T = U.T
	root = c.State.me:WaitForChild("PlayerGui")
	A.measure()
	windowGui = A.gui("Windows", 20)
	windowGui.Enabled = false
	local dim = A.gui("WindowShade", 19, Enum.ScreenInsets.None)
	dim.Enabled = false
	local sh = U.box(dim, { color = T.ink, alpha = 0.45, name = "Shade" })
	sh.Active = true
	windowGui:GetPropertyChangedSignal("Enabled"):Connect(function() dim.Enabled = windowGui.Enabled end)
	holder = A.layer(windowGui)
	A.modalLayer = A.layer(A.gui("Modal", 40))
	local cam = workspace.CurrentCamera
	if cam then
		cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			A.measure()
			C.Hud.build()
			if current then
				local id, arg, ui = current.id, current.arg, current.ui
				A.open(id, arg, true, ui)
			end
		end)
	end
	C.State.changed:Connect(function(keys)
		if not current then return end
		if keys.credits or keys.shards or keys.tokens or keys.eventTokens then A.balance() end
		for _, k in current.def.watch or {} do
			if keys[k] then
				A.refresh()
				return
			end
		end
	end)
	UserInputService.LastInputTypeChanged:Connect(function(kind)
		local was, name = A.touchMode, tostring(kind)
		if string.find(name, "Touch") then
			A.touchMode = true
		elseif
			string.find(name, "Gamepad")
			or string.find(name, "Keyboard")
			or string.find(name, "Mouse") and UserInputService.MouseEnabled
		then
			A.touchMode = false
		end
		if was ~= A.touchMode and C.State.data then C.Hud.build() end
	end)
	UserInputService.InputBegan:Connect(function(input)
		if not current then return end
		if input.KeyCode == Enum.KeyCode.ButtonB then A.back() end
	end)
end
return A
