--!nonstrict
--[[ Camera, movement stick, aiming, firing and abilities for touch, mouse + keyboard and gamepad.
	The camera is ours from start to finish so that aiming feels the same on every device. ]]
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Powers = require(Shared.Data.Powers)
local Items = require(Shared.Data.ShopDatabase)
local Weapons = require(Shared.Data.WeaponDatabase)
local ShotMath = require(Shared.Util.ShotMath)
local Rules = require(Shared.Util.SanctuaryRules)
local H = {}
local C: any
local S: any
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
H.scoped, H.zoom, H.freq, H.steady, H.charge = false, 1, 1, 0, 0
H.cool = {} :: { [string]: any } -- power id -> { t0, t1 }
H.yaw, H.pitch = 0, -0.08
H.move = Vector2.zero
H.firing = false
H.target = nil :: any -- { ent, dist }
local distance = 12
local drawnDistance = 12
local fov = 70
local lastShot, faceUntil, chargeAt = 0, 0, 0
local triggerUsed = false
local kick = 0
local cameraTouches: { any } = {}
local dragInput: any = nil -- a button being held and dragged also aims
local params: any
local lastFocus: Vector3? = nil
local freeMouse = false

local function character(): (any, any, any)
	local ch = S.me.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	return ch, root, hum
end
H.character = character
function H.busy(): boolean return C.App.isOpen() or C.Dialogue.isOpen() or S.data == nil end
function H.canHunt(): boolean
	local _, root = character()
	return root ~= nil and not H.busy() and not S.inArena()
end
function H.muzzle(): Vector3
	local ch, root = character()
	if not root then return Vector3.zero end
	local rifle = ch:FindFirstChild("CaptureRifle")
	local handle = rifle and rifle:FindFirstChild("Handle")
	if H.scoped then return workspace.CurrentCamera.CFrame * V3(0.7, -0.7, -2.5) end
	return handle and (handle.CFrame * V3(0, 0, -2.4)) or root.CFrame.Position + V3(0, 1, 0)
end
function H.eye(): Vector3
	local _, root = character()
	return root and root.CFrame.Position + V3(0, 2, 0) or Vector3.zero
end
function H.look(): Vector3 return (ANG(0, H.yaw, 0) * ANG(H.pitch, 0, 0)).LookVector end

-- turns the crosshair into { origin near the hunter, direction, where it lands }
function H.aim(range: number?): (Vector3, Vector3, Vector3)
	local cam = workspace.CurrentCamera.CFrame
	local origin = H.eye()
	if H.scoped then return cam.Position, cam.LookVector, cam.Position + cam.LookVector * (range or 200) end
	local from, look = cam.Position, cam.LookVector
	local along: number? = nil
	local x, dist = C.Renderer.focus(from, look, 0.012)
	if x then along = dist end
	local b = C.Bosses.along(from, look)
	if b and (not along or b < along) then along = b end
	local hit = workspace:Raycast(from, look * 520, params)
	if hit and (not along or hit.Distance < along - 3) then along = hit.Distance end
	local point = from + look * (along or 420)
	local v = point - origin
	if v:Dot(look) < 1 then return origin, look, point end
	return origin, v.Unit, point
end

------------------------------------------------------------------ scope
local function hideBody(on: boolean)
	local ch = character()
	if not ch then return end
	for _, p in ch:GetDescendants() do
		if p:IsA("BasePart") or p:IsA("Decal") then p.LocalTransparencyModifier = on and 1 or 0 end
	end
end
function H.scope()
	if H.scoped or not H.canHunt() then return end
	H.scoped, H.steady = true, 0
	H.zoom = math.clamp(H.zoom, 1, #S.stats().zooms)
	hideBody(true)
	C.Net.send("SetScope", true, H.zoom)
	C.Audio.play("scope")
	C.Hud.mode()
	C.Guide.did("scope")
end
function H.unscope()
	if not H.scoped then return end
	H.scoped, H.steady, H.charge, chargeAt = false, 0, 0, 0
	hideBody(false)
	C.Net.send("SetScope", false, 1)
	C.Audio.play("unscope")
	C.Hud.mode()
end
function H.toggleScope()
	if H.scoped then
		H.unscope()
	else
		H.scope()
	end
end
function H.cycleZoom(step: number?)
	if not H.scoped then return end
	local n = #S.stats().zooms
	local z = H.zoom + (step or 1)
	if step == nil and z > n then z = 1 end
	z = math.clamp(z, 1, n)
	if z ~= H.zoom then
		H.zoom = z
		C.Net.send("SetScope", true, z)
		C.Audio.play("tap")
		C.Hud.mode()
	end
end
function H.zoomValue(): number
	local st = S.stats()
	return H.zoom >= #st.zooms and st.zoom or st.zooms[H.zoom] or 2
end
function H.tune()
	if not H.canHunt() then return end
	H.freq = H.freq % 3 + 1
	C.Audio.play("tune", 0.8 + H.freq * 0.2)
	C.Hud.mode()
	task.spawn(C.Net.call, "SetFrequency", H.freq)
end

------------------------------------------------------------------ firing
function H.interval(): number return S.stats().interval end
local function shoot(charge: number)
	local st = S.stats()
	local clock = os.clock()
	if clock - lastShot < st.interval then return end
	local cell = S.cell()
	if cell < 1 then
		C.Audio.play("empty")
		C.Hud.reason("Recharging")
		lastShot = clock - st.interval + 0.25
		return
	end
	lastShot = clock
	S.addCell(-1)
	local origin, dir, point = H.aim(st.range * 1.6)
	local from = H.muzzle()
	C.Net.send("Fire", origin, dir, workspace:GetServerTimeNow(), charge, H.steady)
	-- instant feedback; the server's answer adds the hit marker
	local x, dist = C.Renderer.focus(origin, dir, 0.004)
	local stop = x and dist <= st.range * 1.6 and origin + dir * dist
		or (point - origin).Magnitude < st.range * 1.6 and point
		or origin + dir * st.range * 1.6
	local color = C.Cosmetics.trail() or Weapons.byId[S.weaponId()].c2
	local n = st.mode == "burst" and 3 or 1
	for i = 1, n do
		task.delay((i - 1) * 0.05, function() C.Fx.beam(from, stop, color, st.mode == "beam" and 0.9 or 0.35, 0.22) end)
	end
	C.Fx.burst(from, color, 4, 10, 0.3, 0.2)
	C.Audio.play("shot", st.mode == "beam" and 0.7 or st.mode == "charge" and 0.75 or st.mode == "lob" and 0.6 or 1)
	C.Fx.shake(H.scoped and 0.22 or 0.12)
	kick = math.min(0.05, kick + (H.scoped and 0.014 / math.sqrt(H.zoomValue()) or 0.01))
	H.steady = 0
	faceUntil = clock + 1.4
	C.Guide.did("fire")
end
function H.press()
	if S.inArena() then
		C.Arena.move(1)
		return
	end
	if not H.canHunt() then return end
	H.firing, triggerUsed = true, false
	if S.stats().mode == "charge" then
		chargeAt = os.clock()
		C.Audio.play("charge")
	else
		shoot(0)
		triggerUsed = true
	end
end
function H.release()
	if not H.firing then return end
	H.firing = false
	if chargeAt > 0 then
		if H.canHunt() then shoot(math.clamp((os.clock() - chargeAt) / 0.9, 0, 1)) end
		chargeAt, H.charge = 0, 0
	end
end

------------------------------------------------------------------ abilities
function H.cooldown(id: string): (number, number) -- seconds left, fraction
	local c = H.cool[id]
	if not c then return 0, 0 end
	local left = c.t1 - os.clock()
	if left <= 0 then
		H.cool[id] = nil
		return 0, 0
	end
	return left, left / (c.t1 - c.t0)
end
function H.ability(slot: number)
	if S.inArena() then
		C.Arena.pick(slot)
		return
	end
	if not H.canHunt() then return end
	local l = S.loadout()[slot]
	if not l then
		C.Toast.show("Equip a power from your Sanctuary first", "info")
		return
	end
	local p = l.power
	if H.cooldown(p.id) > 0 then
		C.Audio.play("deny")
		return
	end
	local origin, dir = H.aim()
	H.cool[p.id] = { t0 = os.clock(), t1 = os.clock() + 1 }
	local res = C.Net.act("UseAbility", slot, origin, dir)
	if not res.ok then
		H.cool[p.id] = res.left and { t0 = os.clock(), t1 = os.clock() + res.left } or nil
		return
	end
	H.cool[p.id] = { t0 = os.clock(), t1 = os.clock() + res.cooldown }
	faceUntil = os.clock() + 1.2
	if res.stage == 1 then
		C.Toast.show("First point set. Aim and use it again.", "info")
		return
	end
	if res.style then C.Toast.show("It answers your style: " .. res.style, "good") end
	local scale = 1 + 0.04 * Rules.masteryLevel(S.data.mastery[p.id] or 0)
	for _, op in p.ability.ops do -- mirror the parts that change our own rifle
		if op.op == "buff" then
			S.buff(op.stat, 1 + (op.mul - 1) * scale, op.dur)
		elseif op.op == "debt" then
			S.buff(op.stat, op.mul, op.dur, op.after)
		elseif op.op == "refill" then
			S.addCell(S.stats().cap * op.pow)
		elseif op.op == "reveal" then
			C.Renderer.revealUntil = os.clock() + op.dur
		end
	end
end

------------------------------------------------------------------ looking around
local function turn(dx: number, dy: number, scale: number)
	local s = scale * C.State.setting("Sensitivity", 5) / 5
	if H.scoped then
		s *= 1.15 / H.zoomValue() ^ 0.92
	end
	if H.assist then
		s *= 1 - 0.45 * H.assist
	end
	H.yaw -= dx * s
	H.pitch = math.clamp(H.pitch - dy * s, -1.35, 1.35)
	if H.scoped and math.abs(dx) + math.abs(dy) > 14 then H.steady = math.max(0, H.steady - 0.2) end
end
H.turn = turn
local function touchScale(): number return 5.2 / math.max(700, C.App.view.X) end
-- HUD buttons hand their touch over so that a held button can also steer
function H.grab(input: any) dragInput = input end

local stick: any = nil
function H.stickBegin(input: any)
	if not stick then
		stick = { input = input, from = Vector2.new(input.Position.X, input.Position.Y) }
		C.Hud.stick(stick.from, Vector2.zero)
	end
end
local function stickMove(input: any)
	local r = 58 * C.App.scale
	local v = Vector2.new(input.Position.X, input.Position.Y) - stick.from
	if v.Magnitude > r then v = v.Unit * r end
	H.move = v / r
	C.Hud.stick(stick.from, v)
end
local function stickEnd()
	stick = nil
	H.move = Vector2.zero
	H.moved = true
	C.Hud.stick(nil)
end
function H.jump()
	local _, _, hum = character()
	if hum then hum.Jump = true end
end

local function assist(dt: number)
	H.assist = nil
	local cam = workspace.CurrentCamera
	local power = C.State.setting("AimAssist", 6) / 10
	local cone = H.scoped and 0.09 / math.sqrt(H.zoomValue()) or 0.05
	local x, dist, off = C.Renderer.focus(cam.CFrame.Position, cam.CFrame.LookVector, math.max(cone, 0.05))
	H.target = x and { ent = x, dist = dist } or nil
	if not x or power <= 0 or not (C.App.touch() or C.App.gamepad()) or off > cone or not x.pos then return end
	H.assist = power * (1 - off / cone)
	if H.scoped then
		-- follow a moving target a little; the hunter still does the aiming
		local v = x.pos - cam.CFrame.Position
		local yaw, pitch = math.atan2(-v.X, -v.Z), math.atan2(v.Y, math.sqrt(v.X * v.X + v.Z * v.Z))
		local dy = (yaw - H.yaw + math.pi) % (math.pi * 2) - math.pi
		local k = math.min(1, dt * 2.6 * H.assist)
		H.yaw += dy * k
		H.pitch += (pitch - H.pitch) * k
	end
end

local pad = Vector2.zero
function H.step(dt: number)
	local cam = workspace.CurrentCamera
	local ch, root, hum = character()
	if not cam or not root then return end
	cam.CameraType = Enum.CameraType.Scriptable
	local busy = H.busy()
	if H.scoped and (busy or S.inArena() or hum.Health <= 0) then H.unscope() end
	local wantLock = not busy and not freeMouse and not C.App.touch() and UIS.MouseEnabled
	UIS.MouseBehavior = wantLock and Enum.MouseBehavior.LockCenter or Enum.MouseBehavior.Default
	UIS.MouseIconEnabled = not wantLock
	if not busy then
		if wantLock then
			local d = UIS:GetMouseDelta()
			if d.Magnitude > 0 then turn(d.X, d.Y, 0.0042) end
		end
		if pad.Magnitude > 0.12 then turn(pad.X * math.abs(pad.X) * dt, -pad.Y * math.abs(pad.Y) * dt, 3.4) end
	end
	-- movement
	if C.App.touch() then
		local reversed = S.inArena() and C.Arena.reversed()
		if H.move.Magnitude > 0.08 or H.moved then
			H.moved = false
			local m = busy and Vector2.zero or H.move
			S.me:Move(V3(m.X, 0, m.Y) * (reversed and -1 or 1), true)
		end
	end
	-- steady breath and charge
	local st = S.stats()
	if H.scoped then H.steady = math.min(5, H.steady + dt * (0.75 + st.stab * 0.5)) end
	if chargeAt > 0 then H.charge = math.clamp((os.clock() - chargeAt) / 0.9, 0, 1) end
	if H.firing and triggerUsed and st.mode ~= "charge" and not busy then shoot(0) end
	kick = math.max(0, kick - dt * 0.12)

	-- camera
	local rot = ANG(0, H.yaw, 0) * ANG(H.pitch, 0, 0)
	local base = root.CFrame.Position
	local focus = base + V3(0, 2.4, 0)
	if lastFocus and (lastFocus - focus).Magnitude < 14 then -- soften steps, never lag behind a fall
		focus = V3(focus.X, lastFocus.Y + (focus.Y - lastFocus.Y) * math.min(1, dt * 16), focus.Z)
	end
	lastFocus = focus
	local want
	if H.scoped then
		local t = os.clock()
		local sway = (1 - st.stab) * 0.016 / math.sqrt(H.zoomValue()) * (1 - math.min(1, H.steady) * 0.8) * (C.U.reduced() and 0.3 or 1)
		want = CF(base + V3(0, 2, 0)) * rot * ANG(kick + math.sin(t * 1.7) * sway, math.cos(t * 1.1) * sway, 0)
		fov += (70 / H.zoomValue() - fov) * math.min(1, dt * (8 + st.handling * 14))
	else
		local arena = S.inArena()
		drawnDistance += ((arena and 19 or distance) - drawnDistance) * math.min(1, dt * 10)
		local side = (C.State.setting("LeftHanded", false) and -1 or 1) * (arena and 0 or 2.3)
		local offset = rot * V3(side, arena and 3.5 or 0.9, drawnDistance)
		local hit = workspace:Raycast(focus, offset, params)
		if hit then offset = offset.Unit * math.max(1.5, hit.Distance - 0.6) end
		want = CF(focus + offset) * rot * ANG(kick * 0.6, 0, 0)
		fov += ((arena and 74 or 70) - fov) * math.min(1, dt * 14)
	end
	cam.CFrame = want * C.Fx.shakeOffset()
	cam.Focus = CF(focus)
	cam.FieldOfView = math.clamp(fov, 4, 90)
	if not busy then assist(dt) end
	-- the body turns with the aim
	local facing = H.scoped or os.clock() < faceUntil or S.inArena()
	hum.AutoRotate = not facing
	if facing and not hum.Sit then root.CFrame = CF(root.CFrame.Position) * ANG(0, H.yaw, 0) end
end
function H.faceSoon() faceUntil = os.clock() + 1 end

------------------------------------------------------------------ input
local KEYS: { [any]: () -> () } = {}
local function bind()
	local K = Enum.KeyCode
	for i, k in { K.One, K.Two, K.Three, K.Four } do
		KEYS[k] = function() H.ability(i) end
	end
	KEYS[K.ButtonX] = function() H.ability(1) end
	KEYS[K.ButtonY] = function() H.ability(2) end
	KEYS[K.ButtonB] = function() H.ability(3) end
	KEYS[K.T] = H.tune
	KEYS[K.DPadUp] = H.tune
	KEYS[K.ButtonR1] = function()
		if S.inArena() then
			C.Arena.move(2)
		else
			H.cycleZoom()
		end
	end
	KEYS[K.ButtonL1] = function()
		if S.inArena() then
			C.Arena.move(3)
		else
			H.ability(4)
		end
	end
	KEYS[K.Z] = function() H.cycleZoom() end
	KEYS[K.Q] = function()
		if S.inArena() then C.Arena.move(2) end
	end
	KEYS[K.R] = function()
		if S.inArena() then C.Arena.move(3) end
	end
	KEYS[K.M] = function() C.App.open("Menu") end
	KEYS[K.ButtonSelect] = function() C.App.open("Menu") end
	KEYS[K.P] = function()
		if not S.inArena() then C.App.open("Powers") end
	end
	KEYS[K.J] = function()
		if not S.inArena() then C.App.open("Quests") end
	end
	KEYS[K.G] = function()
		if not S.inArena() then C.App.open("Travel") end
	end
	KEYS[K.H] = function() C.World.home() end
	KEYS[K.LeftAlt] = function() freeMouse = not freeMouse end
end
function H.init(c: any)
	C, S = c, c.State
	params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances, params.RespectCanCollide =
		Enum.RaycastFilterType.Include, { workspace:WaitForChild("World") }, true
	H.params = params
	pcall(function() GuiService.TouchControlsEnabled = false end) -- our own stick and buttons replace the defaults
	bind()
	UIS.InputBegan:Connect(function(input, sunk)
		if sunk then return end
		if H.busy() then
			if input.KeyCode == Enum.KeyCode.M and C.App.isOpen() then C.App.close() end
			return
		end
		local ty = input.UserInputType
		if ty == Enum.UserInputType.MouseButton1 then
			if not C.App.touch() then H.press() end
		elseif ty == Enum.UserInputType.MouseButton2 then
			H.scope()
		elseif input.KeyCode == Enum.KeyCode.ButtonR2 then
			H.press()
		elseif input.KeyCode == Enum.KeyCode.ButtonL2 then
			if S.inArena() then
				C.Arena.move(2)
			else
				H.scope()
			end
		else
			local f = KEYS[input.KeyCode]
			if f then f() end
		end
	end)
	UIS.InputEnded:Connect(function(input)
		local ty = input.UserInputType
		if ty == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 then
			H.release()
		elseif ty == Enum.UserInputType.MouseButton2 or input.KeyCode == Enum.KeyCode.ButtonL2 then
			H.unscope()
		elseif input.KeyCode == Enum.KeyCode.Thumbstick2 then
			pad = Vector2.zero
		end
	end)
	UIS.InputChanged:Connect(function(input, sunk)
		if input.KeyCode == Enum.KeyCode.Thumbstick2 then
			pad = Vector2.new(input.Position.X, input.Position.Y)
		elseif input.UserInputType == Enum.UserInputType.MouseWheel and not sunk and not H.busy() then
			if H.scoped then
				H.cycleZoom(input.Position.Z > 0 and 1 or -1)
			else
				distance = math.clamp(distance - input.Position.Z * 1.5, 7, 20)
			end
		end
	end)
	UIS.TouchStarted:Connect(function(input, sunk)
		if sunk or H.busy() then return end
		table.insert(cameraTouches, { input = input, at = Vector2.new(input.Position.X, input.Position.Y) })
	end)
	UIS.TouchMoved:Connect(function(input)
		if stick and stick.input == input then
			stickMove(input)
			return
		end
		local d = Vector2.new(input.Delta.X, input.Delta.Y)
		if dragInput == input then
			if not H.busy() then turn(d.X, d.Y, touchScale()) end
			return
		end
		for _, t in cameraTouches do
			if t.input == input then
				local p = Vector2.new(input.Position.X, input.Position.Y)
				if #cameraTouches >= 2 then
					local a, b = cameraTouches[1], cameraTouches[2]
					local before = (a.at - b.at).Magnitude
					t.at = p
					if not H.scoped then distance = math.clamp(distance - ((a.at - b.at).Magnitude - before) * 0.04, 7, 20) end
				else
					t.at = p
					if not H.busy() then turn(d.X, d.Y, touchScale()) end
				end
				return
			end
		end
	end)
	UIS.TouchEnded:Connect(function(input)
		if stick and stick.input == input then stickEnd() end
		if dragInput == input then dragInput = nil end
		for i = #cameraTouches, 1, -1 do
			if cameraTouches[i].input == input then table.remove(cameraTouches, i) end
		end
	end)
	RunService:BindToRenderStep("SFP_Camera", Enum.RenderPriority.Camera.Value + 1, H.step)
	S.me.CharacterAdded:Connect(function(ch)
		H.scoped, H.firing, lastFocus = false, false, nil
		if S.data then C.Hud.mode() end
		task.wait(0.1)
	end)

	c.Net.on("ShotResult", function(r)
		if r.empty then
			S.setCell(0)
			C.Hud.reason("Recharging")
			return
		end
		if r.segments and #r.segments > 1 then
			for i = 2, #r.segments do
				C.Fx.beam(r.segments[i][1], r.segments[i][2], C.U.T.purple, 0.5, 0.35)
			end
		end
		if r.banked then C.Hud.reason(`Miss stored: {r.banked}`) end
		if not r.hit then
			if r.reason then C.Hud.reason(r.reason) end
			return
		end
		local at = r.pos or r.uid and C.Renderer.positionOf(r.uid)
		if r.decoy then
			C.Audio.play("decoy")
			C.Hud.hit("miss")
			C.Hud.reason(r.reason or "Just a reflection")
		elseif (r.energy or 0) <= 0 and not r.node then
			C.Audio.play("block")
			C.Hud.hit("block")
			C.Hud.reason(r.reason or "No effect")
		else
			C.Hud.hit(r.crit and "crit" or "hit")
			C.Audio.play(r.crit and "crit" or r.node and "node" or "hit")
			if r.reason then C.Hud.reason(r.reason) end
			if at and r.energy then
				C.Fx.text(at, tostring(math.floor(r.energy)), r.crit and C.U.T.gold or C.U.T.white, r.crit and 28 or 22)
			end
			if at then C.Fx.burst(at, r.crit and C.U.T.gold or C.U.T.cyan, r.crit and 9 or 5, 16, 0.4, 0.4) end
		end
	end)
	c.Net.on("ShotFx", function(userId, segments, trailId)
		local other = game:GetService("Players"):GetPlayerByUserId(userId)
		local ch = other and other.Character
		local rifle = ch and ch:FindFirstChild("CaptureRifle")
		local color = trailId and Items.byId[trailId] and Items.byId[trailId].c1 or C.U.T.cyan
		for i, seg in segments do
			local from = i == 1 and rifle and rifle:FindFirstChild("Handle") and rifle.Handle.CFrame.Position or seg[1]
			C.Fx.beam(from, seg[2], color, 0.3, 0.25)
		end
	end)
	c.Net.on("Impulse", function(v)
		local _, root = character()
		if root then
			root.AssemblyLinearVelocity += v
		end
	end)
	c.Net.on("Teleported", function()
		H.cool = H.cool
		C.Audio.play("travel")
		lastFocus = nil
		local _, root = character()
		if root then
			local l = root.CFrame.LookVector
			H.yaw, H.pitch = math.atan2(-l.X, -l.Z), -0.08
		end
		C.Hud.flash()
	end)
end
H.math = ShotMath
H.powers = Powers
return H
