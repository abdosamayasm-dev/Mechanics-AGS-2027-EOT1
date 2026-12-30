--!nonstrict
-- Client entry point. Modules never require each other; they meet in one table, so load order is explicit and visible here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
if not game:IsLoaded() then game.Loaded:Wait() end
ReplicatedStorage:WaitForChild("Remotes")
local UI, Controllers = script.Parent.UI, script.Parent.Controllers
local C: any = {
	U = require(UI.Kit),
	App = require(UI.App),
	Toast = require(UI.Toast),
	Dialogue = require(UI.Dialogue),
	Preview = require(UI.Preview),
	Hud = require(UI.Hud),
}
for _, name in
	{ "Net", "State", "Audio", "Fx", "World", "Renderer", "Hunt", "Arena", "Bosses", "Sanctuary", "Cosmetics", "Guide", "Boards" }
do
	C[name] = require(Controllers[name])
end
local ORDER = {
	"Net",
	"State",
	"Audio",
	"App",
	"Fx",
	"Preview",
	"Toast",
	"Dialogue",
	"Hud",
	"World",
	"Renderer",
	"Bosses",
	"Hunt",
	"Arena",
	"Sanctuary",
	"Cosmetics",
	"Guide",
	"Boards",
}
C.U.init(C)
for _, name in ORDER do
	C[name].init(C)
end
for _, m in UI.Screens:GetChildren() do
	C.App.screens[m.Name] = require(m)(C)
end

-- loading cover (drawn first by ReplicatedFirst, so there is never a blank screen)
local cover = Players.LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("Loading")
local function progress(text: string, f: number)
	if cover then
		cover:SetAttribute("Text", text)
		cover:SetAttribute("Progress", f)
	end
end
progress("Waking the Engine", 0.35)
local res = C.State.load(C)
if not res.ok then
	progress(res.err or "Could not reach the Nexus. Please rejoin.", 0)
	return
end
progress("Reading your Atlas", 0.7)
C.App.measure()
C.Audio.volumes()
C.World.ready()
C.Hud.build()
C.Boards.start()
progress("Ready", 1)
if C.State.guest then C.Toast.show("Saving is off this time, so your stored progress stays safe. Rejoin to try again.", "warn") end
C.ready = true
_G.SFP = game:GetService("RunService"):IsStudio() and C or nil
