--!nonstrict
-- Equipped looks and emotes. Emotes are procedural (joint offsets), so no animation assets are needed.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Items = require(ReplicatedStorage.Shared.Data.ShopDatabase)
local M = {}
local C: any
local playing: { [any]: any } = {}
local ANG = CFrame.Angles
local sin = math.sin
function M.trail(): Color3?
	local id = C.State.data.equipped.trail
	return id and Items.byId[id] and Items.byId[id].c1 or nil
end
function M.burst(): Color3
	local id = C.State.data.equipped.burst
	return id and Items.byId[id] and Items.byId[id].c1 or C.U.T.gold
end
-- joint name -> offset at time t (0..1 blend is applied by the caller)
local POSE: { [string]: (number) -> { [string]: CFrame } } = {
	wave = function(t) return { RightShoulder = ANG(0, 0, 2.5 + sin(t * 9) * 0.35), Neck = ANG(0, 0, 0.1) } end,
	point = function() return { RightShoulder = ANG(1.55, 0, 0), Neck = ANG(0, -0.15, 0) } end,
	cheer = function(t)
		return {
			RightShoulder = ANG(0, 0, 2.7 + sin(t * 10) * 0.2),
			LeftShoulder = ANG(0, 0, -2.7 - sin(t * 10) * 0.2),
			Waist = ANG(0.1 * sin(t * 10), 0, 0),
		}
	end,
	dance = function(t)
		return {
			Waist = ANG(0, sin(t * 5) * 0.5, sin(t * 5) * 0.12),
			RightShoulder = ANG(sin(t * 5), 0, 1),
			LeftShoulder = ANG(-sin(t * 5), 0, -1),
			RightHip = ANG(sin(t * 5) * 0.35, 0, 0),
			LeftHip = ANG(-sin(t * 5) * 0.35, 0, 0),
		}
	end,
	laugh = function(t)
		return {
			Waist = ANG(-0.15 + sin(t * 14) * 0.06, 0, 0),
			Neck = ANG(0.25 + sin(t * 14) * 0.1, 0, 0),
			RightShoulder = ANG(0.6, 0, 0.3),
			LeftShoulder = ANG(0.6, 0, -0.3),
		}
	end,
	dance2 = function(t)
		local k = math.clamp(sin(t * 1.4), 0, 1)
		return {
			Waist = ANG(-0.9 * k, 0, 0),
			RightShoulder = ANG(0.7 * k, 0, -0.5 * k),
			LeftShoulder = ANG(0, 0, -0.5 * k),
			Neck = ANG(-0.3 * k, 0, 0),
		}
	end,
}
M.poses = POSE
function M.init(c: any)
	C = c
	c.Net.on("Emoted", function(userId, anim)
		local p = Players:GetPlayerByUserId(userId)
		local ch = p and p.Character
		if not ch or not POSE[anim] then return end
		local joints = {}
		for _, d in ch:GetDescendants() do
			if d:IsA("Motor6D") then joints[d.Name] = d end
		end
		local hum = ch:FindFirstChildOfClass("Humanoid")
		for _, k in hum and hum:GetChildren() or {} do
			if k:IsA("IKControl") then k.Enabled = false end
		end
		playing[ch] = { pose = POSE[anim], joints = joints, t0 = os.clock(), hum = hum }
	end)
	RunService.PreSimulation:Connect(function()
		for ch, e in playing do
			local t = os.clock() - e.t0
			if t > 3.2 or not ch.Parent or (e.hum and e.hum.MoveDirection.Magnitude > 0.1 and t > 0.3) then
				playing[ch] = nil
				for _, k in e.hum and e.hum:GetChildren() or {} do
					if k:IsA("IKControl") then k.Enabled = true end
				end
			else
				local w = math.min(1, t * 6, (3.2 - t) * 6)
				for name, cf in e.pose(t) do
					local j = e.joints[name]
					if j then j.Transform = CFrame.new():Lerp(cf, w) end
				end
			end
		end
	end)
end
return M
