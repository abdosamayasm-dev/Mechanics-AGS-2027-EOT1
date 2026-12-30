--!nonstrict
--[[ Every icon in the game, drawn from rounded lines, circles and rectangles on a 24 x 24 grid.
	Nothing is downloaded and nothing depends on which symbols a device's font happens to contain.
	Strokes: L = line x1 y1 x2 y2 [w]   C = filled circle x y d   O = ring x y d [w]   R = rounded box x y w h [rot] [corner]   K prefix = cut-out colour ]]
local D: { [string]: string } = {
	credits = "R 12 12 13 13 45 3;KR 12 12 5 5 45 1",
	shards = "L 12 3 18 12 2.6;L 18 12 12 21 2.6;L 12 21 6 12 2.6;L 6 12 12 3 2.6;L 12 8 12 16 2.4",
	tokens = "O 12 12 17 2.4;L 12 7 12 17 2.4;L 7 12 17 12 2.4",
	eventTokens = "C 8 16 9;L 12 12 20 4 2.4;L 9 9 14 4 2;L 15 15 20 10 2",
	powers = "O 12 12 9 2.6;C 12 12 3.6;L 12 2 12 5;L 12 19 12 22;L 2 12 5 12;L 19 12 22 12;L 5 5 7 7;L 17 17 19 19;L 19 5 17 7;L 5 19 7 17",
	quests = "R 12 12 14 18 0 3;KR 12 8 8 2 0 1;KR 12 12 8 2 0 1;KR 10 16 4 2 0 1",
	travel = "O 12 12 18 2.6;O 12 12 8 2;L 12 3 12 8 2;L 12 16 12 21 2",
	home = "L 3 12 12 4 2.8;L 12 4 21 12 2.8;R 12 16 12 9 0 2;KR 12 17.5 4 6 0 1",
	menu = "R 7 7 7 7 0 2;R 17 7 7 7 0 2;R 7 17 7 7 0 2;R 17 17 7 7 0 2",
	sanctuary = "R 12 15 20 4 0 2;R 12 19 12 3 0 1.5;L 12 14 12 6 2;C 12 6 6;C 6.5 11 4;C 17.5 11 4",
	atlas = "R 7.5 12 9 16 0 2;R 16.5 12 9 16 0 2;KL 12 4 12 20 1.4;KC 7.5 10 4;KC 16.5 10 4",
	fusion = "O 8 12 12 2.4;O 16 12 12 2.4;C 12 12 3.4",
	workshop = "L 5 19 14 10 3.6;O 16.5 7.5 9 3;KL 16.5 7.5 21 3 3.6",
	gun = "L 3 14 20 9 3.4;L 7 13 6 19 3;R 12 7.4 7 3 -16 1.5;C 21 8.7 3",
	arena = "L 5 5 18 18 2.6;L 19 5 6 18 2.6;L 14 20 20 14 2.4;L 10 20 4 14 2.4",
	events = "C 9 11 9;C 15 12 9;R 12 14 15 5 0 2.5;L 8 18 6.6 21.4 2;L 13 18 11.6 21.4 2;L 18 18 16.6 21.4 2",
	settings = "L 4 7 20 7 2.2;L 4 12 20 12 2.2;L 4 17 20 17 2.2;C 9 7 5;C 15 12 5;C 7 17 5",
	profile = "C 12 8 8.6;R 12 18.5 16 8 0 4",
	players = "C 8 8 7;C 17 9 6;R 8 18 12 8 0 4;R 18.5 18 8 7 0 3.5",
	board = "R 5.5 16 5 9 0 1.5;R 12 13 5 15 0 1.5;R 18.5 17.5 5 6 0 1.5",
	mastery = "L 5 14 12 7 2.8;L 12 7 19 14 2.8;L 5 20 12 13 2.8;L 12 13 19 20 2.8",
	daily = "O 12 12 18 2.6;L 12 12 12 6.6 2.4;L 12 12 16 14 2.4",
	achievement = "R 12 8.6 11 10 0 3;L 12 13 12 18 3;R 12 20 11 3 0 1.5;O 5.8 8 6 2;O 18.2 8 6 2",
	decor = "C 12 7 6;C 7 11 6;C 17 11 6;C 9 16 6;C 15 16 6;KC 12 12 4.6",
	cosmetics = "L 6 4 15 13 3;L 18 4 9 13 3;O 6.6 17 7 2.4;O 17.4 17 7 2.4",
	artifact = "O 12 7 8 2.6;L 12 11 12 21 3;L 6 14.6 18 14.6 3",
	market = "R 12 16 16 10 0 1.5;L 3 9 21 9 4;L 6 4.6 18 4.6 3;KR 12 17.6 5 7 0 1",
	research = "O 10.4 10 13 2.8;L 15.4 15 21 20.6 3.4;C 10.4 10 3",
	recycle = "L 6 15 12 5 2.8;L 12 5 18 15 2.8;L 18 19 6 19 2.8;L 12 5 16 5 2.6;L 6 15 6 11 2.6;L 18 19 18 15 2.4",
	gift = "R 12 15 16 11 0 2;R 12 8.4 19 4 0 1.5;KL 12 7 12 21 2;O 9 4.8 5 1.8;O 15 4.8 5 1.8",
	close = "L 6 6 18 18 3;L 18 6 6 18 3",
	back = "L 15 5 8 12 3;L 8 12 15 19 3",
	next = "L 9 5 16 12 3;L 16 12 9 19 3",
	up = "L 5 15 12 8 3;L 12 8 19 15 3",
	down = "L 5 9 12 16 3;L 12 16 19 9 3",
	lock = "R 12 15.4 14 11 0 2.6;O 12 8 9 2.6;KC 12 15 3.6",
	star = "L 12 3 12 21 2.8;L 4.2 7.5 19.8 16.5 2.8;L 19.8 7.5 4.2 16.5 2.8;C 12 12 8",
	check = "L 5 12.6 10 17.6 3.2;L 10 17.6 19 7 3.2",
	plus = "L 12 5 12 19 3.2;L 5 12 19 12 3.2",
	minus = "L 5 12 19 12 3.2",
	scope = "O 12 12 15 2.4;L 12 2 12 8 2;L 12 16 12 22 2;L 2 12 8 12 2;L 16 12 22 12 2;C 12 12 2.6",
	fire = "O 12 12 18 2.6;C 12 12 9",
	zoom = "O 10.4 10 13 2.6;L 15.4 15 21 20.6 3.2;L 10.4 7.4 10.4 12.6 2;L 7.8 10 13 10 2",
	tune = "L 3 12 6 6 2.4;L 6 6 10 18 2.4;L 10 18 14 6 2.4;L 14 6 18 18 2.4;L 18 18 21 12 2.4",
	info = "O 12 12 18 2.4;C 12 8 2.6;L 12 11.6 12 16.6 2.6",
	guide = "L 12 3 19 20 2.8;L 19 20 12 16 2.8;L 12 16 5 20 2.8;L 5 20 12 3 2.8",
	eye = "L 3 12 8 7.4 2.2;L 8 7.4 16 7.4 2.2;L 16 7.4 21 12 2.2;L 21 12 16 16.6 2.2;L 16 16.6 8 16.6 2.2;L 8 16.6 3 12 2.2;C 12 12 6",
	heart = "C 8 9 9;C 16 9 9;R 12 12 10.6 10.6 45 1",
	shield = "R 12 9 15 10 0 2;R 12 14 10.6 10.6 45 2",
	bolt = "L 14 3 8 13 3;L 8 13 15 11.6 3;L 15 11.6 10 21 3",
	ability = "R 12 12 11 11 45 2;KR 12 12 5 5 45 1;C 4 5 3;C 20 19 3",
	socket = "L 8 4 16 4 2.4;L 16 4 20.6 12 2.4;L 20.6 12 16 20 2.4;L 16 20 8 20 2.4;L 8 20 3.4 12 2.4;L 3.4 12 8 4 2.4;C 12 12 6",
	leave = "R 7 12 7 17 0 2;L 11 12 20 12 2.8;L 16.6 8 20.6 12 2.8;L 16.6 16 20.6 12 2.8",
	emote = "O 12 12 18 2.4;C 9 10 2.8;C 15 10 2.8;L 8 14.6 12 17 2.2;L 12 17 16 14.6 2.2",
	speaker = "R 6 12 5 7 0 1;L 9 9 13 5 3;L 9 15 13 19 3;L 13 5 13 19 3;L 17.4 8.6 17.4 15.4 2.2",
	bag = "R 12 14 16 13 0 3;O 12 7 8 2.2",
	weapon = "L 3 14 20 9 3.4;L 7 13 6 19 3;R 12 7.4 7 3 -16 1.5",
	strike = "L 4 20 20 4 3;L 13 4 20 4 2.6;L 20 4 20 11 2.6",
	ultimate = "L 12 2 12 22 2.6;L 2 12 22 12 2.6;L 5 5 19 19 2.2;L 19 5 5 19 2.2;C 12 12 9;KC 12 12 4",
	-- rarities: ten different shapes so colour is never the only signal
	Common = "C 12 12 12",
	Uncommon = "L 12 5 19 18 3;L 19 18 5 18 3;L 5 18 12 5 3",
	Rare = "R 12 12 12 12 45 1.5",
	Epic = "L 12 3 12 21 3.4;L 3 12 21 12 3.4;R 12 12 7 7 45 1",
	Legendary = "L 12 3 12 21 2.8;L 4.2 7.5 19.8 16.5 2.8;L 19.8 7.5 4.2 16.5 2.8;C 12 12 8",
	Mythical = "C 12 6 7;C 6 11 7;C 18 11 7;C 8.5 17.4 7;C 15.5 17.4 7;KC 12 12 4",
	Celestial = "C 11 12 17;KC 15.4 9.4 13;C 18.6 6 3",
	Anomaly = "R 9 9 9 9 12 1;R 16 15.6 9 9 -20 1;KR 12.6 12.4 4 4 45 1",
	Secret = "O 12 8.4 9 2.8;L 12 12.6 12 16 2.8;C 12 20 3",
	Origin = "O 12 12 19 2.4;O 12 12 11 2;C 12 12 4.4",
	-- families
	Chrono = "L 6 4 18 4 2.4;L 6 20 18 20 2.4;L 7 5 17 19 2.2;L 17 5 7 19 2.2",
	Gravity = "L 12 4 12 18 3;L 6 13 12 19 3;L 18 13 12 19 3",
	Mirror = "R 8 12 7 16 0 1;L 14 4 14 20 1.6;L 18 7 18 17 2.4",
	Dream = "C 8 13 8;C 13 10 9;C 17 14 7;R 12.6 15.4 13 5 0 2.5",
	Rift = "O 12 12 17 2.6;KR 12 12 6 24 30 0",
	Echo = "O 5 12 8 2;O 5 12 15 2;O 5 12 22 2;KR 0.4 12 8 24 0 0",
	Radiant = "C 12 12 9;L 12 2 12 5;L 12 19 12 22;L 2 12 5 12;L 19 12 22 12;L 5 5 7 7;L 17 17 19 19;L 19 5 17 7;L 5 19 7 17",
	Bloom = "C 12 6 7;C 6 11 7;C 18 11 7;C 8.5 17.4 7;C 15.5 17.4 7",
	Fold = "L 4 18 12 4 2.4;L 12 4 20 18 2.4;L 20 18 4 18 2.4;L 12 4 10 18 2",
	Clockwork = "O 12 12 12 3;L 12 2 12 6 3;L 12 18 12 22 3;L 2 12 6 12 3;L 18 12 22 12 3",
	Tide = "L 3 9 8 6.6 2.6;L 8 6.6 15 10 2.6;L 15 10 21 7.4 2.6;L 3 16.4 8 14 2.6;L 8 14 15 17.4 2.6;L 15 17.4 21 15 2.6",
	Frost = "L 12 3 12 21 2.2;L 4.2 7.5 19.8 16.5 2.2;L 19.8 7.5 4.2 16.5 2.2;L 9 5 12 8 1.8;L 15 5 12 8 1.8;L 9 19 12 16 1.8;L 15 19 12 16 1.8",
	Harmony = "O 9 9 11 2;O 15 9 11 2;O 12 15 11 2",
	-- capture styles
	body = "C 12 12 11",
	weakpoint = "O 12 12 16 2.4;C 17 7 6",
	rhythm = "L 9 18 9 6 2.4;L 9 6 18 4 2.4;L 18 4 18 15 2.4;C 7 18 6;C 16 16 6",
	illusion = "C 6 15 6;C 18 15 6;O 12 8 8 2",
	frequency = "L 3 12 6 6 2.4;L 6 6 10 18 2.4;L 10 18 14 6 2.4;L 14 6 18 18 2.4;L 18 18 21 12 2.4",
	charge = "R 12 12 14 14 45 2;KR 12 12 4 4 45 1",
	quiet = "R 7 12 4 7 0 1;L 9 9 13 5 2.6;L 9 15 13 19 2.6;L 17 9 21 15 2.2;L 21 9 17 15 2.2",
	glimmer = "O 12 12 14 1.6;C 12 12 3",
	mirror = "L 4 18 11 11 2.4;L 11 11 4 4 2.4;L 13 3 13 21 2.4",
	phase = "R 7 7 7 7 0 1;R 17 17 7 7 0 1;O 17 7 7 1.6;O 7 17 7 1.6",
	coop = "O 8 12 10 2.4;O 16 12 10 2.4",
}
local I = {}
I.names = D
local cache: { [string]: { any } } = {}
local function parse(name: string): { any }
	local out = cache[name]
	if out then return out end
	out = {}
	for part in string.gmatch(D[name] or D.info, "[^;]+") do
		local t = string.split(part, " ")
		local cut = string.sub(t[1], 1, 1) == "K"
		local n = {}
		for i = 2, #t do
			n[i - 1] = tonumber(t[i])
		end
		table.insert(out, { cut = cut, k = cut and string.sub(t[1], 2) or t[1], n = n })
	end
	cache[name] = out
	return out
end
local function shape(parent: any, x: number, y: number, w: number, h: number, rot: number, corner: number, color: Color3, z: number): any
	local f = Instance.new("Frame")
	f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(x / 24, y / 24), UDim2.fromScale(w / 24, h / 24)
	f.Rotation, f.BackgroundColor3, f.BorderSizePixel, f.ZIndex = rot, color, 0, z
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(math.min(0.5, corner / math.min(w, h)), 0)
	c.Parent = f
	f.Parent = parent
	return f
end
-- returns a transparent square holding the icon; `cut` is the colour behind it
function I.draw(parent: any, name: string, size: number, color: Color3, cut: Color3?, props: any?): any
	local root = Instance.new("Frame")
	root.Name, root.Size, root.BackgroundTransparency = "Icon", UDim2.fromOffset(size, size), 1
	if props then
		for k, v in props do
			root[k] = v
		end
	end
	local z = root.ZIndex
	for _, s in parse(name) do
		local n, c = s.n, s.cut and (cut or Color3.fromHex("1E2658")) or color
		if s.k == "L" then
			local dx, dy, w = n[3] - n[1], n[4] - n[2], n[5] or 2.4
			shape(
				root,
				(n[1] + n[3]) / 2,
				(n[2] + n[4]) / 2,
				math.sqrt(dx * dx + dy * dy) + w * 0.9,
				w,
				math.deg(math.atan2(dy, dx)),
				w / 2,
				c,
				z
			)
		elseif s.k == "C" then
			shape(root, n[1], n[2], n[3], n[3], 0, n[3] / 2, c, z)
		elseif s.k == "O" then -- a ring is a circle with an inner stroke
			local w = n[4] or 2.4
			local f = shape(root, n[1], n[2], n[3] - w * 2, n[3] - w * 2, 0, n[3], c, z)
			f.BackgroundTransparency = 1
			local st = Instance.new("UIStroke")
			st.Thickness, st.Color, st.Parent = w * size / 24, c, f
		else
			shape(root, n[1], n[2], n[3], n[4], n[5] or 0, n[6] or 1, c, z)
		end
	end
	root.Parent = parent
	return root
end
function I.tint(icon: any, color: Color3) -- recolours the solid parts
	for _, d in icon:GetDescendants() do
		if d:IsA("Frame") then
			d.BackgroundColor3 = color
		elseif d:IsA("UIStroke") then
			d.Color = color
		end
	end
end
return I
