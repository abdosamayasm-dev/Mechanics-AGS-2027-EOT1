-- Presses every button on every page of the real client: each must be wired, must do something, and must not raise an error.
-- lune run tests/buttons <place> <share> <of>      (pages are split over several runs to keep each one short)
local process = require("@lune/process")
local S = require("../tools/sim")
local T = require("./lib/t")
local E = S.E
local share, of = tonumber(process.args[2] or "1") :: number, tonumber(process.args[3] or "1") :: number
T.suite(`buttons {share}/{of}`)
S.boot(process.args[1])
S.device(E.roblox.Vector2.new(1180, 820), true)
S.serverBoot()
local fx = require("./lib/fixture")
local h = S.join("Ana", { client = true })
S.join("Mido")
S.join("Lina")
fx.rich(S, h)
E.step(1)
local C = h.C
local function run(fn: () -> ())
	E.run(h.ctx, function()
		fn()
		return true
	end)
end
local function visible(b: any): boolean
	local p = b
	while p and p ~= h.gui do
		if p:IsA("GuiObject") and not p.Visible then return false end
		if p:IsA("ScreenGui") and not p.Enabled then return false end
		p = p.Parent
	end
	return p == h.gui
end
local function wired(b: any): boolean
	for _, n in { "Activated", "MouseButton1Click", "MouseButton1Down", "InputBegan" } do
		local s = E.slot(b, n, function() return { h = {} } end)
		if s.h and next(s.h) then return true end
	end
	return false
end
local function path(b: any): string
	local s, p = b.Name, b.Parent
	for _ = 1, 3 do
		if p and p ~= h.gui then
			s = p.Name .. "/" .. s
			p = p.Parent
		end
	end
	return s
end
local function snapshot(): string
	local out = { C.App.current and tostring(C.App.current()) or "" }
	for _, g in h.gui:GetChildren() do
		if g:IsA("ScreenGui") and g.Enabled then
			for _, d in g:GetDescendants() do
				if d:IsA("TextLabel") or d:IsA("TextButton") then
					table.insert(out, d.Name .. d.Text .. tostring(d.Visible))
				elseif d:IsA("Frame") and d.Name ~= "Bar" then
					table.insert(out, d.Name .. tostring(d.BackgroundColor3))
				end
			end
		end
	end
	return table.concat(out, "|")
end
local function traffic(): number
	local n = 0
	for _, c in E.traffic do
		n += c
	end
	return n
end
local pages = {
	{ "Menu" },
	{ "Powers" },
	{ "Equip", "uid" },
	{ "Sanctuary" },
	{ "Sanctuary", nil, "Place powers" },
	{ "Sanctuary", nil, "Decorate" },
	{ "Sanctuary", nil, "Visitors" },
	{ "Atlas" },
	{ "GunShop" },
	{ "Workshop" },
	{ "Workshop", nil, "Path" },
	{ "Workshop", nil, "Sockets" },
	{ "Fusion" },
	{ "Fusion", nil, "Recipes 1/28" },
	{ "Recycling" },
	{ "Recycling", nil, "Pick duplicates" },
	{ "Quests" },
	{ "Quests", "daily" },
	{ "Quests", "weekly" },
	{ "Quests", "achievements" },
	{ "Settings" },
	{ "Travel" },
	{ "Travel", "Ocean" },
	{ "Mastery" },
	{ "Mastery", nil, "Ascension" },
	{ "Events" },
	{ "Shop", "Decorator" },
	{ "Shop", "Boutique" },
	{ "Shop", "Artifacts" },
	{ "Shop", "Market" },
	{ "Shop", "Research" },
	{ "Shop", "EventMerchant" },
	{ "Profile" },
	{ "Players" },
	{ "Leaderboards" },
	{ "Emotes" },
	{ "Arena" },
}
local covered = {}
for _, p in pages do
	covered[p[1]] = true
end
for id in C.App.screens do
	T.ok(covered[id], "screen is tested", id)
end
local toasts, show = 0, C.Toast.show
C.Toast.show = function(...)
	toasts += 1
	return show(...)
end
local pressed, dead, quiet = 0, {}, {}
-- pressing what is already chosen rightly changes nothing
local chosen = {
	"GunShop: .*Rifles/SparkScout",
	"Workshop.*Owned/SparkScout",
	"Travel: .*Places/Nexus",
	"Travel Ocean: .*Places/Ocean",
	"Sanctuary > Decorate: .*Spots/Spot",
	"Pick duplicates: .*Pick duplicates",
}
local function already(s: string): boolean
	for _, c in chosen do
		if string.find(s, c) then return true end
	end
	return false
end
local function open(p)
	run(function()
		if C.Dialogue.isOpen() then C.Dialogue.close() end
		C.App.close()
	end)
	for _ = 1, 4 do
		local m = S.find(h.gui.Modal, "Shade")
		if m then m:Destroy() end
	end
	run(function() C.App.open(p[1], p[2] == "uid" and next(C.State.data.powers) or p[2]) end)
	E.step(0.15)
	if p[3] then
		local b = S.find(h.gui.Windows, p[3])
		if b then run(function() E.fire(b, "Activated") end) end
		E.step(0.15)
	end
end
for i, p in pages do
	if (i - 1) % of + 1 ~= share then continue end
	open(p)
	local label = p[1] .. (p[3] and " > " .. p[3] or p[2] and " " .. p[2] or "")
	T.ok(C.App.isOpen(), "opens " .. label)
	local n = 0
	for _, b in h.gui.Windows:GetDescendants() do
		if b:IsA("GuiButton") and visible(b) then
			n += 1
		end
	end
	T.ok(n >= 1, "has buttons " .. label)
	local seenKinds = {}
	for k = 1, n do
		open(p)
		local list = {}
		for _, b in h.gui.Windows:GetDescendants() do
			if b:IsA("GuiButton") and visible(b) then table.insert(list, b) end
		end
		local b = list[k]
		if not b then continue end
		-- long lists repeat the same card; three of each kind are enough
		local kind = string.gsub(string.gsub(path(b), "_[%w]+", "_"), "%d+", "#") .. (b:IsA("TextButton") and "" or "i")
		seenKinds[kind] = (seenKinds[kind] or 0) + 1
		if seenKinds[kind] > 3 then continue end
		if not wired(b) then
			if b.Active ~= false then table.insert(dead, label .. ": " .. path(b)) end
			continue
		end
		local before, tr, errs, sounds, said = snapshot(), traffic(), #E.errors, 0, toasts
		for _, c in S.sounds do
			sounds += c
		end
		local name = path(b)
		run(function() E.fire(b, "Activated") end)
		E.step(0.25)
		pressed += 1
		T.ok(#E.errors == errs, `{label}: {name} raises no error`, E.errors[#E.errors])
		local after = 0
		for _, c in S.sounds do
			after += c
		end
		if
			snapshot() == before
			and traffic() == tr
			and toasts == said
			and not string.find(name, "/Tabs/")
			and not already(label .. ": " .. name)
		then
			table.insert(quiet, label .. ": " .. name .. (after > sounds and " (sound only)" or ""))
		end
	end
end
T.note(`{pressed} buttons pressed`)
T.eq(#dead, 0, "no unwired buttons", nil)
for _, x in dead do
	T.note("unwired: " .. x)
end
T.ok(#quiet == 0, "every button changes something")
for _, x in quiet do
	T.note("no visible effect: " .. x)
end
T.finish(E)
