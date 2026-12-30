--[[ Boots the REAL built place (server scripts and client scripts) on the stand-in engine, with simulated hunters.
	There is no physics: tests move characters themselves. ]]
local fs = require("@lune/fs")
local E = require("./engine")
local R = E.roblox
local Instance, Vector3, Vector2, CFrame, Enum = R.Instance, R.Vector3, R.Vector2, R.CFrame, R.Enum
local M, P = R.implementMethod, R.implementProperty
local S: any = { E = E }

------------------------------------------------------------------ client-only engine surface
S.input = { touch = true, mouse = false, delta = Vector2.new(0, 0), last = Enum.UserInputType.Touch, viewport = Vector2.new(1180, 820) }
for _, n in { "InputBegan", "InputChanged", "InputEnded", "TouchStarted", "TouchMoved", "TouchEnded", "LastInputTypeChanged" } do
	E.event("UserInputService", n)
end
M("UserInputService", "GetLastInputType", function() return S.input.last end)
M("UserInputService", "GetMouseDelta", function() return S.input.delta end)
E.event("ProximityPromptService", "PromptTriggered")
E.event("ProximityPrompt", "Triggered")
for _, n in { "Activated", "MouseButton1Down", "MouseButton1Up", "MouseButton1Click" } do
	E.event("GuiButton", n)
end
for _, n in { "InputBegan", "InputChanged", "InputEnded", "MouseEnter", "MouseLeave", "SelectionGained" } do
	E.event("GuiObject", n)
end
S.sounds = {} :: { [string]: number }
M("Sound", "Play", function(self) S.sounds[self.SoundId] = (S.sounds[self.SoundId] or 0) + 1 end)
M("Sound", "Stop", function() end)
M("ReplicatedFirst", "RemoveDefaultLoadingScreen", function() end)
M("Camera", "WorldToViewportPoint", function(self, p)
	local v = self.CFrame:PointToObjectSpace(p)
	return Vector3.new(0, 0, -v.Z), v.Z < 0
end)

-- which device the simulated client holds
function S.device(viewport: any?, touch: boolean?)
	if viewport then S.input.viewport = viewport end
	if touch ~= nil then
		S.input.touch, S.input.mouse = touch, not touch
		S.input.last = touch and Enum.UserInputType.Touch or Enum.UserInputType.MouseMovement
	end
	local uis = S.game:GetService("UserInputService")
	uis.TouchEnabled, uis.MouseEnabled, uis.KeyboardEnabled, uis.GamepadEnabled = S.input.touch, S.input.mouse, S.input.mouse, false
	S.camera.ViewportSize = S.input.viewport
end
------------------------------------------------------------------ boot
function S.boot(path: string): any
	local game = R.deserializePlace(fs.readFile(path))
	S.game = game
	local ws = game:GetService("Workspace")
	S.ws = ws
	E.studio = true
	E.worldRoots = function() return { ws:FindFirstChild("World") } end -- static world only; set E.dirtyWorld after changing it
	E.tagRoot = function() return { ws } end
	local cam = Instance.new("Camera")
	cam.Parent = ws
	S.camera = cam
	ws.CurrentCamera = cam
	S.device()
	S.serverRequire, S.serverLoad = E.makeRequire(E.server, game)
	local boot
	for _, d in game:GetService("ServerScriptService"):GetDescendants() do
		if d.ClassName == "Script" then boot = d end
	end
	S.shared = function(path_: string): any
		local at = game:GetService("ReplicatedStorage").Shared
		for part in string.gmatch(path_, "[^/]+") do
			at = at:FindFirstChild(part)
		end
		return S.serverRequire(at)
	end
	S.service = function(name: string): any return S.serverRequire(boot.Parent.Services:FindFirstChild(name)) end
	S.serverBoot = function()
		E.task.spawn(S.serverLoad(boot))
		E.step(0.5)
	end
	return S
end

local BODY = {
	{ "HumanoidRootPart", 2, 2, 1, 0 },
	{ "Head", 1.2, 1.2, 1.2, 1.6 },
	{ "UpperTorso", 2, 1.6, 1, 0.2 },
	{ "RightHand", 0.4, 0.4, 0.4, -0.2 },
}
function S.character(player: any, cf: any)
	local m = Instance.new("Model")
	m.Name = player.Name
	for _, b in BODY do
		local p = Instance.new("Part")
		p.Name, p.Size = b[1], Vector3.new(b[2], b[3], b[4])
		p.CFrame = cf * CFrame.new(b[1] == "RightHand" and 1.2 or 0, b[5], 0)
		p.Position = p.CFrame.Position
		p.Parent = m
		if b[1] == "HumanoidRootPart" then m.PrimaryPart = p end
		p.AssemblyLinearVelocity = Vector3.zero
	end
	local h = Instance.new("Humanoid")
	h.Health, h.MaxHealth, h.Sit, h.PlatformStand, h.Jump = 100, 100, false, false, false
	h.MoveDirection = Vector3.zero
	h.Parent = m
	m.Parent = S.ws
	player.Character = m
	E.fire(player, "CharacterAdded", m)
	return m
end
local serial = 0
-- o.client = run the real client scripts for this hunter
function S.join(name: string, o: any?): any
	local q = o or {}
	serial += 1
	local p = Instance.new("Player")
	p.Name = name
	pcall(function() p.DisplayName = name end)
	pcall(function() p.UserId = q.id or 1000 + serial end)
	if p.UserId ~= (q.id or 1000 + serial) then E.slot(p, "id", function() return q.id or 1000 + serial end) end
	p.Parent = S.game:GetService("Players")
	table.insert(E.players, p)
	E.clientLog[p] = {}
	local ctx = { side = "client", id = p.UserId, player = p }
	E.clientOf[p] = ctx
	S.character(p, CFrame.new(0, 320, 100))
	local h: any = { player = p, ctx = ctx, name = name }
	function h.root(): any return p.Character.HumanoidRootPart end
	function h.move(pos: any, look: any?)
		local cf = look and CFrame.lookAt(pos, look) or CFrame.new(pos)
		p.Character:PivotTo(cf)
		for _, b in p.Character:GetChildren() do
			if b:IsA("BasePart") then b.Position = b.CFrame.Position end
		end
	end
	function h.pos(): any return h.root().CFrame.Position end
	function h.call(remote: string, ...: any): any
		local a = table.pack(...)
		return E.run(
			ctx,
			function() return S.game:GetService("ReplicatedStorage").Remotes:FindFirstChild(remote):InvokeServer(table.unpack(a, 1, a.n)) end
		)
	end
	function h.fire(remote: string, ...: any)
		local a = table.pack(...)
		E.run(ctx, function()
			S.game:GetService("ReplicatedStorage").Remotes:FindFirstChild(remote):FireServer(table.unpack(a, 1, a.n))
			return true
		end)
	end
	function h.leave()
		for i, x in E.players do
			if x == p then
				E.fire(S.game:GetService("Players"), "PlayerRemoving", p)
				table.remove(E.players, i)
				break
			end
		end
		E.clientOf[p] = nil
		E.step(1)
		if p.Character then p.Character:Destroy() end
		p.Parent = nil -- like Roblox, scripts may still read a player who left
	end
	if q.client then
		local gui = Instance.new("PlayerGui")
		gui.Name = "PlayerGui"
		gui.Parent = p
		h.gui = gui
	end
	E.fire(S.game:GetService("Players"), "PlayerAdded", p)
	E.step(0.3)
	if q.client then
		local req, load, G = E.makeRequire(ctx, S.game)
		h.require = req
		local root = S.game:GetService("StarterPlayer").StarterPlayerScripts.Client
		for _, scr in
			{
				S.game:GetService("ReplicatedFirst"):FindFirstChild("First"):FindFirstChildOfClass("LocalScript"),
				root:FindFirstChildOfClass("LocalScript"),
			}
		do
			E.run(ctx, function()
				E.task.spawn(load(scr))
				return true
			end)
		end
		h.module = function(path_: string): any
			local at = root
			for part in string.gmatch(path_, "[^/]+") do
				at = at:FindFirstChild(part)
			end
			return req(at)
		end
		E.step(1)
		h.C, h.data = G.SFP, G.SFP and G.SFP.State.data
	else
		h.data = h.call("Ready").data
	end
	return h
end
-- press a button found by name inside a hunter's screens
function S.find(root: any, name: string): any
	for _, d in root:GetDescendants() do
		if d.Name == name and d:IsA("GuiButton") then return d end
	end
	return nil
end
function S.press(h: any, name: any)
	local b = type(name) == "string" and S.find(h.gui, name) or name
	assert(b, "no button called " .. tostring(name))
	E.run(h.ctx, function()
		E.fire(b, "Activated")
		return true
	end)
	E.step(0.3)
end
table.insert(E.frameHooks, function(dt)
	E.renderStep(dt)
	local rs = S.game and S.game:GetService("RunService")
	if rs then
		for _, n in { "PreSimulation", "Stepped", "Heartbeat", "RenderStepped" } do
			E.fire(rs, n, dt, dt)
		end
	end
	S.ticks = (S.ticks or 0) + 1
	if S.ticks % 5 == 0 then E.pollTags() end
end)
return S
