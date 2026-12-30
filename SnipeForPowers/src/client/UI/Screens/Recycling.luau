--!nonstrict
local Shared = game:GetService("ReplicatedStorage").Shared
local Powers = require(Shared.Data.Powers)
local Rarity = require(Shared.Config.Rarity)
local Variants = require(Shared.Config.Variants)
local Rules = require(Shared.Util.SanctuaryRules)
return function(C: any): any
	local U, T, S, Net = C.U, C.U.T, C.State, C.Net
	local O = UDim2.fromOffset
	return {
		title = "Recycling Station",
		icon = "recycle",
		watch = { "powers" },
		render = function(body: any, ui: any)
			ui.pick = ui.pick or {}
			local list, count = {}, {}
			for uid, i in S.data.powers do
				count[i.id] = (count[i.id] or 0) + 1
				if i.st == "storage" and not i.fav and not i.lock then
					table.insert(list, { uid = uid, i = i, p = Powers.byId[i.id], v = Rules.value(i) })
				end
			end
			table.sort(list, function(a, b)
				if a.v ~= b.v then return a.v < b.v end
				if a.p.id ~= b.p.id then return a.p.id < b.p.id end
				return a.uid < b.uid
			end)
			local valid, n, shards, credits, precious = {}, 0, 0, 0, false
			for _, x in list do
				if ui.pick[x.uid] and n < 50 then
					valid[x.uid] = true
					n += 1
					local s, c = Rules.recycle(x.i)
					shards += s
					credits += c
					if Rarity.byId[x.p.rarity].order >= 4 or x.i.v then precious = true end
				end
			end
			ui.pick = valid
			U.text(
				body,
				"Spare powers go back to the Engine as Resonance Shards. Favorites, locked powers and powers in use never appear here.",
				{ size = 15, color = T.soft, wrap = true, w = O(ui.w - 220, 44) }
			)
			U.button(body, {
				label = "Pick duplicates",
				size = O(196, 44),
				textSize = 15,
				pos = UDim2.new(1, 0, 0, 0),
				anchor = Vector2.new(1, 0),
				disabled = #list == 0 and "Nothing to pick" or nil,
				onClick = function()
					local left = table.clone(count)
					for _, x in list do
						if left[x.p.id] > 1 and not x.i.v and Rarity.byId[x.p.rarity].order <= 3 then
							ui.pick[x.uid] = true
							left[x.p.id] -= 1
						end
					end
					if next(ui.pick) == nil then C.Toast.show("No plain duplicates up to Rare", "info") end
					ui.refresh()
				end,
			})
			local pages = math.max(1, math.ceil(#list / 21))
			ui.page = math.clamp(ui.page or 1, 1, pages)
			local grid = U.scroll(body, { size = O(ui.w, ui.h - 122), pos = O(0, 54), name = "Choices" })
			local cols = math.floor((ui.w - 8) / 134)
			local cw = math.floor((ui.w - 18 - (cols - 1) * 10) / cols)
			U.grid(grid, cw, 144, 10)
			if #list == 0 then
				U.empty(
					body,
					"Nothing to recycle",
					"Everything you own is in use, a favorite or locked.",
					{ icon = "recycle", size = O(ui.w, ui.h - 122) }
				).Position =
					O(0, 54)
			end
			for k = (ui.page - 1) * 21 + 1, math.min(#list, ui.page * 21) do
				local x = list[k]
				U.powerCard(grid, x.p, x.i.v, {
					size = O(cw, 144),
					order = k,
					selected = ui.pick[x.uid],
					tagText = count[x.p.id] > 1 and `You have {count[x.p.id]}` or "Your only one",
					tagColor = count[x.p.id] > 1 and T.soft or T.gold,
					onClick = function()
						ui.pick[x.uid] = not ui.pick[x.uid] or nil
						ui.refresh()
					end,
				})
			end
			local bar = U.box(body, { size = O(ui.w, 58), pos = O(0, ui.h - 58), color = T.card, corner = 16 })
			U.text(
				bar,
				n == 0 and "Tap powers to choose them" or `{n} chosen`,
				{ size = 17, weight = "heavy", pos = O(18, 0), w = O(260, 58) }
			)
			if n > 0 then U.cost(bar, { shards = shards, credits = credits }, { pos = O(150, 16), plus = true, icon = 22, text = 18 }) end
			if pages > 1 then
				U.button(bar, {
					label = `Page {ui.page} / {pages}`,
					icon = "next",
					size = O(150, 44),
					textSize = 15,
					pos = UDim2.new(1, -232, 0, 7),
					anchor = Vector2.new(1, 0),
					onClick = function()
						ui.page = ui.page % pages + 1
						ui.refresh()
					end,
				})
			end
			U.button(bar, {
				label = "Recycle",
				icon = "recycle",
				style = "danger",
				size = O(210, 44),
				pos = UDim2.new(1, -8, 0, 7),
				anchor = Vector2.new(1, 0),
				disabled = n == 0 and "Choose at least one power" or nil,
				onClick = function()
					C.App.confirm({
						title = `Recycle {n} power{n == 1 and "" or "s"}?`,
						text = precious and "Careful: this includes an Epic or better, or a special variation. It can't be undone."
							or "They leave your collection for good. Your Atlas entry and mastery stay.",
						yes = "Recycle",
						danger = true,
						onYes = function()
							local uids = {}
							for uid in ui.pick do
								table.insert(uids, uid)
							end
							local res = Net.act("Recycle", uids)
							if res.ok then
								C.Audio.play("collect")
								C.Toast.show(`Received {U.Format.num(res.shards)} shards`, "good")
							end
							ui.pick = {}
							ui.refresh()
						end,
					})
				end,
			})
		end,
		variants = Variants,
	}
end
