--!strict
-- What each capture style asks of the hunter, and the multipliers the SERVER applies.
return {
	body = { name = "Steady", tip = "Keep it in the crosshair and shoot.", icon = "●" },
	weakpoint = {
		name = "Weak Point",
		tip = "A bright spot circles its body. Hit that: ×2. Body: ×0.45.",
		icon = "◎",
		body = 0.45,
		crit = 2,
	},
	shield = {
		name = "Shielded",
		tip = "Its shell opens every few seconds. Closed shells deflect.",
		icon = "⛨",
		period = 5,
		open = 2.2,
		closed = 0,
	},
	rhythm = {
		name = "Rhythm",
		tip = "Shoot on the pulse: ×1.8. Off-beat: ×0.35.",
		icon = "♪",
		period = 1.6,
		open = 0.55,
		closed = 0.35,
		crit = 1.8,
	},
	illusion = { name = "Illusions", tip = "Only the real one casts a light downward.", icon = "⁂", decoys = 4 },
	frequency = {
		name = "Frequency",
		tip = "Match your rifle's frequency (TUNE) to the ring around it.",
		icon = "≋",
		mismatch = 0.15,
		count = 3,
	},
	charge = { name = "Dense", tip = "Steady aim for a full second, or use a charged rifle.", icon = "⬢", weak = 0.3 },
	quiet = { name = "Sound-Sensitive", tip = "Walk slowly near it. Running scares it away.", icon = "♫", radius = 60, speed = 13 },
	glimmer = { name = "Hidden", tip = "Visible through a scope or with a revealing power.", icon = "◌" },
	mirror = { name = "Reflected", tip = "Direct hits pass through. Use a prism, a portal or a chained shot.", icon = "◈", direct = 0.1 },
	phase = { name = "Phased", tip = "Only solid half of the time. Watch for the outline.", icon = "▚", period = 7, open = 3.4 },
	coop = {
		name = "Two Hearts",
		tip = "Two hunters within 3s: ×2. Alone: hit both of its cores in turn.",
		icon = "∞",
		window = 3,
		solo = 0.6,
	},
}
