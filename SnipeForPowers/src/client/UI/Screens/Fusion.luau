--!nonstrict
local Shared = game:GetService("ReplicatedStorage").Shared
local Powers = require(Shared.Data.Powers)
local Fusion = require(Shared.Data.FusionDatabase)
local Rarity = require(Shared.Config.Rarity)
return function(C: any): any
	local U, T, S, Net = C.U, C.U.T, C.State, C.Net
	local O = UDim2.fromOffset
	local function why(i: any): string? return i.lock and "Locked" or i.fav and "Favorite" or i.st ~= "storage" and "In use" or nil end
	local function lab(body: any, ui: any)
		local d = S.data
		if ui.a and not d.powers[ui.a] then ui.a = nil end
		if ui.b and not d.powers[ui.b] then ui.b = nil end
		local lw = math.floor(ui.w * 0.45)
		local list = {}
		local ai = ui.a and d.powers[ui.a]
		for uid, i in d.powers do
			table.insert(
				list,
				{ uid = uid, i = i, p = Powers.byId[i.id], why = why(i), rec = ai and uid ~= ui.a and Fusion.find(ai.id, i.id) }
			)
		end
		-- a pair you have already discovered (or were told about) floats to the top
		local function rank(x) return (x.why and 100 or 0) - ((x.rec and (d.recipes[x.rec.id] or d.hints[x.rec.id])) and 50 or 0) end
		table.sort(list, function(a, b)
			local x, y = rank(a), rank(b)
			if x ~= y then return x < y end
			if a.p.name ~= b.p.name then return a.p.name < b.p.name end
			return a.uid < b.uid
		end)
		U.text(body, "Your powers", { size = 16, weight = "heavy", color = T.soft, pos = O(0, 58), w = O(lw, 22) })
		local pages = math.max(1, math.ceil(#list / 12))
		ui.page = math.clamp(ui.page or 1, 1, pages)
		local grid = U.scroll(body, { size = O(lw, ui.h - 84 - (pages > 1 and 50 or 0)), pos = O(0, 84), name = "Choices" })
		local cw = math.floor((lw - 18 - 20) / 3)
		U.grid(grid, cw, 138, 10)
		if #list < 2 then U.empty(grid, "Two powers needed", "Capture at least two and come back.", {}) end
		for n = (ui.page - 1) * 12 + 1, math.min(#list, ui.page * 12) do
			local x = list[n]
			local known = x.rec and (d.recipes[x.rec.id] or d.hints[x.rec.id])
			U.powerCard(grid, x.p, x.i.v, {
				size = O(cw, 138),
				order = n,
				selected = x.uid == ui.a or x.uid == ui.b,
				tagText = x.why or known and "Reacts!" or nil,
				tagColor = x.why and T.muted or T.purple,
				onClick = function()
					if x.why then
						C.Audio.play("deny")
						C.Toast.show(
							x.why == "In use" and "Bring it back to storage first" or `It is protected: {string.lower(x.why)}`,
							"warn"
						)
						return
					end
					if ui.a == x.uid then
						ui.a = nil
					elseif ui.b == x.uid then
						ui.b = nil
					elseif not ui.a then
						ui.a = x.uid
					else
						ui.b = x.uid
					end
					ui.res = nil
					ui.refresh()
				end,
			})
		end
		if pages > 1 then
			local row = U.box(body, { size = O(lw, 44), pos = O(0, ui.h - 44) })
			U.list(row, "x", 12, "center")
			U.button(row, {
				icon = "back",
				size = O(56, 42),
				order = 1,
				name = "Previous",
				disabled = ui.page <= 1 and "This is the first page" or nil,
				onClick = function()
					ui.page -= 1
					ui.refresh()
				end,
			})
			U.text(row, `{ui.page} / {pages}`, { size = 16, weight = "heavy", w = O(70, 30), align = "Center", order = 2 })
			U.button(row, {
				icon = "next",
				size = O(56, 42),
				order = 3,
				name = "Next",
				disabled = ui.page >= pages and "This is the last page" or nil,
				onClick = function()
					ui.page += 1
					ui.refresh()
				end,
			})
		end
		local dw = ui.w - lw - 18
		local f = U.box(body, { size = O(dw, ui.h - 58), pos = O(lw + 18, 58), color = T.card, corner = 18, name = "Chamber" })
		local s = math.min(150, math.floor((dw - 70) / 2))
		for i, uid in { ui.a or false, ui.b or false } do
			local x = i == 1 and 16 or dw - 16 - s
			local b = U.button(f, {
				size = O(s, s),
				pos = O(x, 16),
				color = T.panel,
				corner = 16,
				stroke = uid and T.purple or T.line,
				name = "Slot" .. i,
				onClick = function()
					if not uid then
						C.Toast.show("Tap one of your powers to put it here", "info")
						return
					end
					if i == 1 then
						ui.a = nil
					else
						ui.b = nil
					end
					ui.res = nil
					ui.refresh()
				end,
			})
			if uid then
				local inst = d.powers[uid]
				C.Preview.power(b, inst.id, inst.v, { spin = true })
				U.text(f, Powers.byId[inst.id].name, { size = 15, weight = "bold", align = "Center", pos = O(x, 20 + s), w = O(s, 20) })
			else
				U.icon(b, "plus", 34, T.line, { pos = UDim2.fromScale(0.5, 0.5), anchor = Vector2.new(0.5, 0.5), cut = T.panel })
			end
		end
		U.icon(f, "plus", 26, T.purple, { pos = O(dw / 2 - 13, 16 + s / 2 - 13) })
		local y = 52 + s
		if not (ui.a and ui.b) then
			U.text(
				f,
				"Pick two powers. If they belong together, something new steps out. Both are used up.",
				{ size = 16, color = T.soft, align = "Center", wrap = true, pos = O(20, y + 10), w = O(dw - 40, 60) }
			)
			return
		end
		local r = ui.res
		if not r then
			U.text(f, "Listening to them...", { size = 16, color = T.soft, align = "Center", pos = O(0, y + 14) })
			local a, b = ui.a, ui.b
			task.spawn(function()
				local res = Net.call("FusePreview", a, b)
				if ui.a == a and ui.b == b then
					ui.res = res
					ui.refresh()
				end
			end)
			return
		end
		if not r.ok or not r.match then
			U.text(f, r.err or "They only stare at each other.", { size = 18, weight = "heavy", align = "Center", pos = O(0, y + 8) })
			U.text(
				f,
				"Nothing is used. Rumours in the Atlas and the recipe list tell you who gets along.",
				{ size = 15, color = T.soft, align = "Center", wrap = true, pos = O(20, y + 36), w = O(dw - 40, 44) }
			)
			return
		end
		U.text(
			f,
			r.known and Powers.byId[r.result].name or "They react! Something unknown is forming.",
			{ size = 18, weight = "heavy", align = "Center", color = T.purple, wrap = true, pos = O(12, y), w = O(dw - 24, 26) }
		)
		local rr = U.box(f, { size = O(dw, 24), pos = O(0, y + 30) })
		U.list(rr, "x", 6, "center")
		U.rarity(rr, r.rarity, {})
		if not r.known then
			U.text(f, r.hint, { size = 15, color = T.soft, align = "Center", wrap = true, pos = O(20, y + 56), w = O(dw - 40, 40) })
		elseif r.variantChance > 0 then
			U.text(f, "35% chance that the variation carries over", { size = 14, color = T.gold, align = "Center", pos = O(0, y + 60) })
		end
		U.buy(f, "Fuse", { credits = r.credits, shards = r.shards }, {
			size = O(dw - 40, 54),
			pos = UDim2.new(0, 20, 1, -70),
			name = "Fuse",
			onClick = function()
				local a, b = d.powers[ui.a], d.powers[ui.b]
				C.App.confirm({
					title = "Fuse these two?",
					text = `{Powers.byId[a.id].name} and {Powers.byId[b.id].name} will be used up. This can't be undone.`,
					yes = "Fuse",
					danger = Rarity.byId[Powers.byId[a.id].rarity].order >= 4
						or Rarity.byId[Powers.byId[b.id].rarity].order >= 4
						or a.v ~= nil
						or b.v ~= nil,
					cost = { credits = r.credits, shards = r.shards },
					onYes = function()
						local res = Net.act("Fuse", ui.a, ui.b, true)
						ui.res = nil
						if res.ok then
							ui.a, ui.b = nil, nil
							C.Audio.play("ultimate")
							C.Toast.celebrate({ kind = "fusion", title = Powers.byId[res.power].name, fresh = res.fresh })
						end
						ui.refresh()
					end,
				})
			end,
		})
	end
	local function recipes(body: any, ui: any)
		local d = S.data
		local f = U.scroll(body, { size = O(ui.w, ui.h - 58), pos = O(0, 58), name = "Recipes" })
		local cw = math.floor((ui.w - 28) / 2)
		U.grid(f, cw, 84, 10)
		for i, r in Fusion.list do
			local known, hint = d.recipes[r.id], d.hints[r.id]
			local res = Powers.byId[r.result]
			local b = U.box(f, { size = O(cw, 84), color = known and T.raised or T.card, corner = 14, order = i })
			C.Preview.power(U.box(b, { size = O(70, 70), pos = O(7, 7) }), r.result, nil, { silhouette = not known })
			U.text(b, known and res.name or "Unknown result", { size = 16, weight = "heavy", pos = O(88, 9), w = O(cw - 210, 22) })
			U.rarity(b, res.rarity, { pos = UDim2.new(1, -12, 0, 10), anchor = Vector2.new(1, 0) })
			U.text(b, (known or hint) and `{Powers.byId[r.a].name} + {Powers.byId[r.b].name}` or r.hint, {
				size = 14,
				color = (known or hint) and T.cyan or T.soft,
				wrap = true,
				valign = "Top",
				pos = O(88, 34),
				w = O(cw - 100, 42),
			})
		end
	end
	return {
		title = "Fusion Lab",
		icon = "fusion",
		watch = { "powers", "recipes", "hints", "credits", "shards", "owned" },
		render = function(body: any, ui: any, arg: any)
			if arg and arg.a and not ui.seen then ui.a = arg.a end
			ui.seen = true
			ui.tab = ui.tab or "lab"
			local n = 0
			for _ in S.data.recipes do
				n += 1
			end
			U.tabs(body, { { "lab", "Chamber", "fusion" }, { "book", `Recipes {n}/{#Fusion.list}`, "atlas" } }, ui.tab, function(id)
				ui.tab = id
				ui.refresh()
			end, { size = O(ui.w - 200, 50) })
			local k = S.data.owned.FusionInsight
			if k then
				U.button(body, {
					label = `Use Insight ({k})`,
					icon = "eye",
					style = "purple",
					size = O(186, 44),
					textSize = 15,
					pos = UDim2.new(1, 0, 0, 3),
					anchor = Vector2.new(1, 0),
					onClick = function()
						local res = Net.act("UseConsumable", "FusionInsight")
						if res.ok then
							for _, r in Fusion.list do
								if r.id == res.recipe then
									C.Toast.show(`{Powers.byId[r.a].name} and {Powers.byId[r.b].name} belong together`, "good")
								end
							end
						end
					end,
				})
			end
			if ui.tab == "lab" then
				lab(body, ui)
			else
				recipes(body, ui)
			end
		end,
	}
end
