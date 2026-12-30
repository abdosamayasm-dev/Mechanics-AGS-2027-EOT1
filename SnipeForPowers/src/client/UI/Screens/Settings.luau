--!nonstrict
local Locale = require(game:GetService("ReplicatedStorage").Shared.Util.Locale)
return function(C: any): any
	local U, T, S, Net = C.U, C.U.T, C.State, C.Net
	local O = UDim2.fromOffset
	local N = {
		{ "Sound", { { "MusicVolume", "Music", 5, 0, 10, 1 }, { "SfxVolume", "Sound effects", 8, 0, 10, 1 } } },
		{
			"Controls",
			{
				{ "Sensitivity", "Look sensitivity", 5, 1, 10, 1 },
				{ "AimAssist", "Aim assist", 6, 0, 10, 1, "Steadies the view near a power on touch and gamepad. 0 turns it off." },
				{ "LeftHanded", "Left-handed layout", false },
			},
		},
		{
			"Comfort",
			{
				{ "UiScale", "Interface size", 1, 0.8, 1.2, 0.1 },
				{ "CameraShake", "Camera shake", true },
				{ "ReducedMotion", "Reduced motion", false },
				{ "ReducedParticles", "Reduced particles", false },
				{ "AutoGuide", "Guide marker", true, nil, nil, nil, "Points to your tracked quest." },
			},
		},
		{ "Graphics", { { "Quality", "Detail", 2, 1, 3, 1, "Lower is smoother on older phones." } } },
	}
	local function set(key: string, v: any)
		S.data.settings[key] = v -- shown at once; the server confirms
		task.spawn(Net.call, "SetSetting", key, tostring(v))
		S.changed:Fire({ settings = true })
		if key == "MusicVolume" or key == "SfxVolume" then
			C.Audio.volumes()
		elseif key == "UiScale" then
			C.App.measure()
			C.App.open("Settings")
		elseif key == "Quality" then
			C.World.apply(true)
		end
	end
	return {
		title = "Settings",
		icon = "settings",
		watch = { "settings" },
		render = function(body: any, ui: any)
			local f = U.scroll(body)
			U.list(f, "y", 8)
			for g, group in N do
				U.text(f, group[1], { size = 16, weight = "heavy", color = T.muted, order = g * 100 })
				for i, s in group[2] do
					local key, v = s[1], S.setting(s[1], s[3])
					local row = U.box(
						f,
						{ size = UDim2.new(1, 0, 0, s[7] and 66 or 56), color = T.card, corner = 12, order = g * 100 + i, name = key }
					)
					U.text(
						row,
						s[2],
						{ size = 17, weight = "bold", pos = O(16, s[7] and 9 or 0), w = UDim2.new(0.5, 0, 0, s[7] and 24 or 56) }
					)
					if s[7] then U.text(row, s[7], { size = 14, color = T.muted, pos = O(16, 34), w = UDim2.new(1, -260, 0, 20) }) end
					local place = { pos = UDim2.new(1, -12, 0.5, 0), anchor = Vector2.new(1, 0.5) }
					if type(s[3]) == "boolean" then
						U.toggle(row, v == true, function(on) set(key, on) end, place)
					else
						U.stepper(
							row,
							v,
							s[4],
							s[5],
							s[6],
							function(x)
								return key == "UiScale" and `{math.floor(x * 100 + 0.5)}%`
									or key == "Quality" and ({ "Low", "Medium", "High" })[x]
									or tostring(x)
							end,
							function(x) set(key, x) end,
							place
						)
					end
				end
			end
			U.text(f, "Help", { size = 16, weight = "heavy", color = T.muted, order = 900 })
			local row = U.box(f, { size = UDim2.new(1, 0, 0, 56), color = T.card, corner = 12, order = 901 })
			U.text(row, "Language", { size = 17, weight = "bold", pos = O(16, 0), w = O(200, 56) })
			U.text(
				row,
				Locale.get() == "en" and "English" or Locale.get(),
				{ size = 16, color = T.soft, align = "Right", w = UDim2.new(1, -18, 1, 0) }
			)
			if S.guest then
				U.text(
					f,
					"Saving is off for this visit, so your stored progress stays safe. Rejoin to try again.",
					{ size = 15, color = T.gold, wrap = true, order = 950, w = UDim2.new(1, 0, 0, 20) }
				)
			end
			U.text(f, `Snipe for Powers {S.version or ""}`, { size = 13, color = T.muted, align = "Center", order = 999 })
		end,
	}
end
