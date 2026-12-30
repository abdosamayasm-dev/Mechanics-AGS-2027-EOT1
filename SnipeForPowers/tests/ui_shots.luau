-- Opens every page of the real client with a well-used save and writes the interface tree for review.
-- lune run tests/ui_shots <place> <out.json> <width> <height> <touch|mouse> [left,top,right,bottom insets] [only names,...]
local process, fs, serde = require("@lune/process"), require("@lune/fs"), require("@lune/serde")
local S = require("../tools/sim")
local export = require("../tools/ui_export")
local E = S.E
local a = process.args
local W, H, touch = tonumber(a[3]) :: number, tonumber(a[4]) :: number, a[5] ~= "mouse"
local inset = string.split(a[6] or "0,0,0,0", ",")
local only = a[7] and a[7] ~= "" and string.split(a[7], ",")
E.quiet = false
S.boot(a[1])
S.device(E.roblox.Vector2.new(W, H), touch)
S.serverBoot()
local fx = require("./lib/fixture")
local h = S.join("Ana", { client = true })
S.join("Mido")
S.join("Lina")
fx.rich(S, h)
for k, v in string.gmatch(a[8] or "", "(%w+)=(%w+)") do
	h.call("SetSetting", k, v)
	E.step(0.3)
	h.C.App.measure()
end
E.step(1)
local shots = {}
local function want(n: string): boolean
	if not only then return true end
	for _, o in only do
		if string.find(n, o, 1, true) then return true end
	end
	return false
end
local function shot(name: string)
	E.step(0.6)
	if want(name) then
		table.insert(shots, {
			name = name,
			w = W,
			h = H,
			inset = { tonumber(inset[1]), tonumber(inset[2]), tonumber(inset[3]), tonumber(inset[4]) },
			gui = export(h.gui),
		})
	end
end
local C = h.C
for _, n in { "Windows", "Modal", "Hud" } do
	h.gui[n].AbsoluteSize = E.roblox.Vector2.new(W - tonumber(inset[1]) - tonumber(inset[3]), H - tonumber(inset[2]) - tonumber(inset[4]))
end
local function run(fn: () -> ())
	E.run(h.ctx, function()
		fn()
		return true
	end)
end
local function page(name: string, id: string, arg: any?, press: { string }?)
	if not want(name) then return end
	run(function() C.App.open(id, arg) end)
	E.step(0.2)
	for _, b in press or {} do
		S.press(h, b)
	end
	shot(name)
	run(C.App.close)
end
fx.shots(S, h, shot, page, run)
fs.writeFile(a[2], serde.encode("json", shots))
print(#shots, "pictures,", #E.errors, "errors,", #E.warnings, "warnings")
for _, w in E.warnings do
	print(w)
end
