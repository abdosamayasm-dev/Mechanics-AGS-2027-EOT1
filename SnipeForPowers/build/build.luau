--[[ Bakes the world into the Rojo-built place.
	lune run build/build <scripts.rbxl> <out.rbxl|-> [out.rbxlx|-] [preview.json] [only=Name,Name] ]]
local process, fs, serde = require("@lune/process"), require("@lune/fs"), require("@lune/serde")
local luau = require("@lune/luau")
local E = require("../tools/engine")
local X = require("../tools/exporter")
local R = E.roblox
local args = process.args
local game = R.deserializePlace(fs.readFile(args[1]))
local req = E.makeRequire(E.server, game)
local Shared = game:GetService("ReplicatedStorage").Shared
local K = req(Shared.Assets.Kit)
local Dims = req(Shared.Data.DimensionDatabase)
local only = args[5] and string.split(string.gsub(args[5], "only=", ""), ",")
local env: any = {
	K = K,
	CF = R.CFrame.new,
	V3 = R.Vector3.new,
	ANG = R.CFrame.Angles,
	C = R.Color3.fromHex,
	Dims = Dims,
	pi = math.pi,
	sin = math.sin,
	cos = math.cos,
	rad = math.rad,
	data = function(name: string): any return req(Shared.Data[name]) end,
	asset = function(name: string): any return req(Shared.Assets[name]) end,
	Random = E.Random,
}
for _, n in { "Instance", "Enum", "Vector3", "CFrame", "Color3", "UDim2", "UDim", "Font", "Vector2" } do
	env[n] = R[n]
end
for _, n in { "math", "string", "table", "assert", "print", "type", "typeof", "tostring", "tonumber", "next", "error", "pcall", "select" } do
	env[n] = getfenv(0)[n]
end
local function module(name: string): any
	return luau.load(fs.readFile("build/world/" .. name .. ".luau"), { debugName = name, environment = env, injectGlobals = false })()
end
local L = module("Lib")
local ws = game:GetService("Workspace")
local world = R.Instance.new("Folder")
world.Name = "World"
world.Parent = ws
local sanct = R.Instance.new("Folder")
sanct.Name = "Sanctuaries"
sanct.Parent = world
local scenes, shared, report = {}, {}, {}
for _, def in Dims.list do
	if not only or table.find(only, def.id) then
		local m = R.Instance.new("Model")
		m.Name = def.id
		local _, views, extra = module(def.id)(m, def, L)
		local n = 0
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") then
				p.CFrame = R.CFrame.new(def.center) * p.CFrame
				n += 1
				if p.Size.Magnitude < 2.4 then p.CastShadow = false end
			end
		end
		m.Parent = world
		table.insert(report, `{def.id} {n}`)
		if extra then -- templates such as the Wandering Island
			for _, t in extra do
				for _, p in t:GetDescendants() do
					if p:IsA("BasePart") then p.CFrame = R.CFrame.new(def.center) * p.CFrame end
				end
				t.Parent = game:GetService("ServerStorage")
			end
		end
		shared[def.id] = X.parts({ m })
		for i, v in views or {} do
			local c = def.center
			table.insert(
				scenes,
				{
					name = def.id .. i,
					parts = def.id,
					eye = { c.X + v.eye[1], c.Y + v.eye[2], c.Z + v.eye[3] },
					at = { c.X + v.at[1], c.Y + v.at[2], c.Z + v.at[3] },
					look = X.look(def.look),
					shadow = 190,
					fov = v.fov,
				}
			)
		end
	end
end
print(table.concat(report, "  "))
if args[2] ~= "-" then fs.writeFile(args[2], R.serializePlace(game, false)) end
if args[3] and args[3] ~= "-" then fs.writeFile(args[3], R.serializePlace(game, true)) end
if args[4] and args[4] ~= "-" then fs.writeFile(args[4], serde.encode("json", { shared = shared, list = scenes })) end
