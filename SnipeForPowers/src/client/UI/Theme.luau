--!strict
-- One place for colour, type and spacing. Text contrast against `panel` is at least 7:1.
local hex = Color3.fromHex
local FAMILY = "rbxasset://fonts/families/Nunito.json"
return {
	night = hex("0C1030"),
	panel = hex("141A42"),
	card = hex("1E2658"),
	raised = hex("2A3472"),
	line = hex("46539E"),
	cyan = hex("7FE7F5"),
	gold = hex("FFD166"),
	purple = hex("A78BFF"),
	white = hex("FFFFFF"),
	soft = hex("C5CDF2"),
	muted = hex("98A2D4"),
	good = hex("86EBAA"),
	bad = hex("FF9A8F"),
	ink = hex("0A0D26"),
	regular = Font.new(FAMILY, Enum.FontWeight.SemiBold),
	bold = Font.new(FAMILY, Enum.FontWeight.Bold),
	heavy = Font.new(FAMILY, Enum.FontWeight.ExtraBold),
	freq = { hex("7FE7F5"), hex("FFD166"), hex("FF8FC0") },
	freqName = { "Low", "Mid", "High" },
	radius = 14,
	gap = 10,
}
