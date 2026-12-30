-- Draws all powers (or named ones) as picture cards, using the game's own preview code, for visual review.
-- lune run tests/power_sheet <place> <out.json> [variant]
local process, fs, serde = require("@lune/process"), require("@lune/fs"), require("@lune/serde")
local S = require("../tools/sim")
local export = require("../tools/ui_export")
local E, R = S.E, S.E.roblox
S.boot(process.args[1])
S.device(R.Vector2.new(1600, 1000), true)
S.serverBoot()
local h = S.join("Ana", { client = true })
local C, Powers = h.C, S.shared("Data/Powers")
local shots = {}
for page = 0, 2 do
	E.run(h.ctx, function()
		for _, g in h.gui:GetChildren() do
			if g:IsA("ScreenGui") then g.Enabled = g.Name == "Sheet" end
		end
		local g = R.Instance.new("ScreenGui")
		g.Name = "Sheet"
		g.Parent = h.gui
		for i = 1, 30 do
			local p = Powers.list[page * 30 + i]
			if p then
				local box = C.U.box(g, {
					size = R.UDim2.fromOffset(255, 190),
					pos = R.UDim2.fromOffset(5 + (i - 1) % 6 * 265, 5 + math.floor((i - 1) / 6) * 198),
					color = C.U.T.card,
					corner = 10,
				})
				C.Preview.power(box, p.id, process.args[3], { spin = false })
				C.U.text(box, p.name, { size = 14, pos = R.UDim2.fromOffset(8, 4) })
			end
		end
		return true
	end)
	E.step(0.3)
	table.insert(shots, { name = "powers" .. page, w = 1600, h = 1000, inset = { 0, 0, 0, 0 }, gui = export(h.gui) })
	h.gui.Sheet:Destroy()
end
fs.writeFile(process.args[2], serde.encode("json", shots))
print(#E.errors, "errors", #E.warnings, "warnings", E.errors[1])
