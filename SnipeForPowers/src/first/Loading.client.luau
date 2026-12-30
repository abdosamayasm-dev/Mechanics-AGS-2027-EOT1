--!nonstrict
-- The first thing a player sees. No images: it must appear before anything has downloaded.
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RunService = game:GetService("RunService")
local gui = Instance.new("ScreenGui")
gui.Name, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ResetOnSpawn = "Loading", true, 100, false
local function frame(parent: any, size: UDim2, pos: UDim2, color: Color3, alpha: number?): any
	local f = Instance.new("Frame")
	f.Size, f.Position, f.AnchorPoint, f.BackgroundColor3, f.BackgroundTransparency, f.BorderSizePixel, f.Parent =
		size, pos, Vector2.new(0.5, 0.5), color, alpha or 0, 0, parent
	return f
end
local function round(f: any)
	local c = Instance.new("UICorner")
	c.CornerRadius, c.Parent = UDim.new(1, 0), f
end
local NIGHT, CYAN, GOLD, WHITE = Color3.fromHex("0E1230"), Color3.fromHex("6FE0F0"), Color3.fromHex("FFC96B"), Color3.new(1, 1, 1)
local bg = frame(gui, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), NIGHT)
local ring = frame(bg, UDim2.fromOffset(120, 120), UDim2.new(0.5, 0, 0.5, -70), NIGHT, 1)
round(ring)
local st = Instance.new("UIStroke")
st.Color, st.Thickness, st.Parent = CYAN, 4, ring
local dots = {}
for i = 1, 3 do
	dots[i] = frame(bg, UDim2.fromOffset(16, 16), UDim2.new(0.5, 0, 0.5, -70), i == 1 and GOLD or i == 2 and CYAN or WHITE)
	round(dots[i])
end
local function label(text: string, y: number, size: number, color: Color3): any
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency, l.Size, l.Position, l.AnchorPoint =
		1, UDim2.new(1, -40, 0, size + 12), UDim2.new(0.5, 0, 0.5, y), Vector2.new(0.5, 0.5)
	l.Text, l.TextSize, l.TextColor3, l.FontFace, l.Parent =
		text, size, color, Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold), bg
	return l
end
label("SNIPE FOR POWERS", 28, 34, WHITE)
local status = label("Opening the Nexus", 66, 18, CYAN)
local back = frame(bg, UDim2.fromOffset(260, 8), UDim2.new(0.5, 0, 0.5, 100), Color3.fromHex("2A3163"))
round(back)
local bar = frame(back, UDim2.fromScale(0.1, 1), UDim2.fromScale(0, 0.5), GOLD)
bar.AnchorPoint = Vector2.new(0, 0.5)
round(bar)
gui:SetAttribute("Progress", 0.1)
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
ReplicatedFirst:RemoveDefaultLoadingScreen()
local shown = 0.1
local conn
conn = RunService.RenderStepped:Connect(function(dt)
	local t = os.clock()
	for i, d in dots do
		local a = t * (1.6 - i * 0.25) + i * 2.1
		d.Position = UDim2.new(0.5, math.cos(a) * 60, 0.5, -70 + math.sin(a) * 60)
	end
	shown += ((gui:GetAttribute("Progress") or 0) - shown) * math.min(1, dt * 5)
	bar.Size = UDim2.fromScale(math.clamp(shown, 0.03, 1), 1)
	status.Text = gui:GetAttribute("Text") or status.Text
	if shown > 0.985 then
		conn:Disconnect()
		gui:Destroy()
	end
end)
