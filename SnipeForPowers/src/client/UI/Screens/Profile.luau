--!nonstrict
local Shared = game:GetService("ReplicatedStorage").Shared
local Weapons = require(Shared.Data.WeaponDatabase)
local Powers = require(Shared.Data.Powers)
local Fusion = require(Shared.Data.FusionDatabase)
local Items = require(Shared.Data.ShopDatabase)
return function(C: any): any
	local U, T, S, Net = C.U, C.U.T, C.State, C.Net
	local O = UDim2.fromOffset
	return {
		title = "Profile",
		icon = "profile",
		watch = { "stats", "atlas", "equipped", "credits", "shards", "tokens", "eventTokens" },
		render = function(body: any, ui: any, who: any)
			local p
			if who and who ~= S.me.UserId then
				if ui.p == nil then
					U.text(body, "Asking around...", { size = 17, color = T.soft, align = "Center", w = UDim2.fromScale(1, 1) })
					task.spawn(function()
						ui.p = Net.call("GetProfile", who)
						ui.refresh()
					end)
					return
				end
				if not ui.p.ok then
					U.empty(body, "Not here any more", ui.p.err or "That hunter has left.", { icon = "profile" })
					return
				end
				p = ui.p
			else
				who = nil
				local d = S.data
				p = {
					name = S.me.DisplayName,
					unique = S.unique(),
					stats = d.stats,
					ascension = d.ascension.level,
					weapon = d.weapon,
					level = d.sanctuary.level,
				}
			end
			local lw = math.floor(ui.w * 0.36)
			local f = U.scroll(body, { size = O(lw, ui.h), name = "Card" })
			U.list(f, "y", 9)
			U.text(f, p.name, { size = 25, weight = "heavy", order = 1 })
			U.text(
				f,
				p.ascension > 0 and `Ascension {p.ascension}` or "Power Hunter",
				{ size = 16, weight = "bold", color = T.gold, order = 2 }
			)
			local pic = U.box(f, { size = UDim2.new(1, 0, 0, 130), color = T.card, corner = 16, order = 3 })
			C.Preview.weapon(pic, p.weapon, not who and S.data.equipped.skin or nil, nil, { spin = true })
			U.text(f, Weapons.byId[p.weapon].name, { size = 15, color = T.soft, align = "Center", order = 4 })
			if who then
				U.button(f, {
					label = "Visit their island",
					icon = "sanctuary",
					style = "primary",
					size = UDim2.new(1, 0, 0, 50),
					order = 5,
					disabled = p.visit == "closed" and "Their island is closed to visitors" or nil,
					onClick = function()
						if Net.act("Visit", who).ok then C.App.close() end
					end,
				})
			else
				local w = U.box(f, { size = UDim2.new(1, 0, 0, 0), auto = "Y", color = T.card, corner = 14, order = 5 })
				U.pad(w, 14, 10)
				U.list(w, "y", 5)
				for i, k in U.Format.currencies do
					local r = U.box(w, { size = UDim2.new(1, 0, 0, 24), order = i })
					U.icon(r, k, 19, ({ credits = T.gold, shards = T.cyan, tokens = T.purple, eventTokens = T.good })[k], { pos = O(0, 2) })
					U.text(r, U.Format.currencyName[k], { size = 15, color = T.soft, pos = O(28, 0), w = UDim2.new(1, -28, 1, 0) })
					U.text(r, U.Format.num(S.data[k]), { size = 16, weight = "heavy", align = "Right", w = UDim2.fromScale(1, 1) })
				end
				for i, id in S.data.equipped.artifacts do
					U.text(
						f,
						`{Items.byId[id].name}: {Items.byId[id].desc}`,
						{ size = 14, color = T.gold, wrap = true, order = 6 + i, w = UDim2.new(1, 0, 0, 18) }
					)
				end
			end
			local right = U.scroll(body, { size = O(ui.w - lw - 18, ui.h), pos = O(lw + 18, 0), name = "Stats" })
			local cw = math.floor((ui.w - lw - 18 - 38) / 3)
			U.grid(right, cw, 78, 10)
			local s = p.stats
			local rows = {
				{ "Discovered", `{p.unique}/{#Powers.list}` },
				{ "Captures", s.captures },
				{ "Longest capture", `{math.floor(s.longest or 0)} studs` },
				{ "Weak points", s.crits },
				{ "Variations", s.variants },
				{ "Secrets", s.secrets },
				{ "Recipes", `{s.recipes or 0}/{#Fusion.list}` },
				{ "Fusions", s.fusions },
				{ "Quests", s.quests },
				{ "World events", s.events },
				{ "Great entities", s.encounters },
				{ "Island level", p.level },
				{ "Arena rounds", s.arenaMatches },
				{ "Arena wins", s.arenaWins },
				{ "Exchanges won", s.arenaKOs },
			}
			for i, r in rows do
				local b = U.box(right, { size = O(cw, 78), color = T.card, corner = 14, order = i })
				U.text(
					b,
					type(r[2]) == "string" and r[2] or U.Format.num(r[2] or 0),
					{ size = 22, weight = "heavy", align = "Center", pos = O(0, 12) }
				)
				U.text(b, r[1], { size = 14, color = T.muted, align = "Center", pos = O(0, 45) })
			end
		end,
	}
end
