--!nonstrict
local Shared = game:GetService("ReplicatedStorage").Shared
local Powers = require(Shared.Data.Powers)
local Rarity = require(Shared.Config.Rarity)
local Families = require(Shared.Config.Families)
local Variants = require(Shared.Config.Variants)
local Capture = require(Shared.Config.CaptureRules)
local Dimensions = require(Shared.Data.DimensionDatabase)
local Progress = require(Shared.Data.ProgressDatabase)
local Fusion = require(Shared.Data.FusionDatabase)
return function(C: any): any
	local U, T, S, Net = C.U, C.U.T, C.State, C.Net
	local O = UDim2.fromOffset
	local PAGE = 15
	local function where(p: any): string
		if not p.wild then return "Not found in the wild. It appears in the Fusion Lab." end
		if p.spawn.secret then
			return "It waits behind a secret in "
				.. (Dimensions.byId[p.dims[1]] and Dimensions.byId[p.dims[1]].name or "a distant place")
				.. "."
		end
		local names = {}
		for _, d in p.dims do
			table.insert(names, Dimensions.byId[d].name)
		end
		return #names > 0 and "Lives in " .. table.concat(names, ", ") .. "." or "Only appears during strange weather."
	end
	return {
		title = "Power Atlas",
		icon = "atlas",
		watch = { "atlas", "milestones", "mastery" },
		render = function(body: any, ui: any)
			local d = S.data
			ui.fam, ui.page = ui.fam or "all", ui.page or 1
			local lw = ui.w - math.min(350, math.floor(ui.w * 0.36)) - 16
			local dw = ui.w - lw - 16
			-- milestone strip
			local uniq = S.unique()
			local nextM, claim
			for i, m in Progress.milestones do
				if not d.milestones[tostring(i)] then
					nextM = m
					if uniq >= m.at then claim = i end
					break
				end
			end
			local strip = U.box(body, { size = O(lw, 58), color = T.card, corner = 14 })
			U.text(
				strip,
				`{uniq} of {#Powers.list} discovered`,
				{ size = lw < 440 and 15 or 17, weight = "heavy", pos = O(14, 7), w = O(240, 24) }
			)
			if nextM then
				U.bar(strip, uniq / nextM.at, T.gold, { size = O(math.max(90, lw - 330), 9), pos = O(14, 37) })
				U.cost(
					strip,
					nextM.reward,
					{ pos = O(lw < 440 and lw - 200 or lw - 304, lw < 440 and 32 or 17), plus = true, icon = 17, text = 14 }
				)
				U.button(strip, {
					label = claim and "Claim" or `At {nextM.at}`,
					style = claim and "gold" or "flat",
					size = O(104, 44),
					textSize = 16,
					pos = O(lw - 111, 7),
					name = "Milestone",
					disabled = not claim and `Discover {nextM.at} different powers` or nil,
					onClick = function()
						if Net.act("ClaimMilestone", claim).ok then C.Audio.play("reward") end
					end,
				})
			end
			local tabs = { { "all", "All" } }
			for _, f in Families.list do
				table.insert(tabs, { f.id, f.name, f.id })
			end
			U.tabs(body, tabs, ui.fam, function(id)
				ui.fam, ui.page, ui.sel = id, 1, nil
				ui.refresh()
			end, { size = O(lw, 50), pos = O(0, 66) })
			local list = {}
			for _, p in Powers.list do
				if ui.fam == "all" or p.family == ui.fam then table.insert(list, p) end
			end
			table.sort(list, function(a, b)
				local x, y = Rarity.byId[a.rarity].order, Rarity.byId[b.rarity].order
				if x ~= y then return x < y end
				return a.index < b.index
			end)
			local pages = math.max(1, math.ceil(#list / PAGE))
			ui.page = math.clamp(ui.page, 1, pages)
			local grid = U.scroll(body, { size = O(lw, ui.h - 122 - (pages > 1 and 52 or 0)), pos = O(0, 122), name = "Grid" })
			local cols = lw < 470 and 4 or 5
			local cw = math.floor((lw - 18 - (cols - 1) * 10) / cols)
			U.grid(grid, cw, 142, 10)
			local sel = Powers.byId[ui.sel or ""] or list[(ui.page - 1) * PAGE + 1]
			for n = (ui.page - 1) * PAGE + 1, math.min(#list, ui.page * PAGE) do
				local p = list[n]
				U.powerCard(grid, p, nil, {
					size = O(cw, 142),
					order = n,
					hidden = d.atlas[p.id] == nil,
					selected = p == sel,
					onClick = function()
						ui.sel = p.id
						ui.refresh()
					end,
				})
			end
			if pages > 1 then
				local row = U.box(body, { size = O(lw, 46), pos = O(0, ui.h - 46) })
				U.list(row, "x", 12, "center")
				U.button(row, {
					icon = "back",
					size = O(56, 44),
					order = 1,
					name = "Previous",
					disabled = ui.page <= 1 and "This is the first page" or nil,
					onClick = function()
						ui.page -= 1
						ui.sel = nil
						ui.refresh()
					end,
				})
				U.text(row, `{ui.page} / {pages}`, { size = 16, weight = "heavy", w = O(70, 30), align = "Center", order = 2 })
				U.button(row, {
					icon = "next",
					size = O(56, 44),
					order = 3,
					name = "Next",
					disabled = ui.page >= pages and "This is the last page" or nil,
					onClick = function()
						ui.page += 1
						ui.sel = nil
						ui.refresh()
					end,
				})
			end
			if not sel then return end
			local known, r = d.atlas[sel.id], Rarity.byId[sel.rarity]
			local f = U.scroll(body, { size = O(dw, ui.h), pos = O(lw + 16, 0), name = "Detail" })
			U.list(f, "y", 9)
			local pic = U.box(f, { size = UDim2.new(1, 0, 0, 170), color = r.color:Lerp(T.panel, 0.82), corner = 16, order = 1 })
			C.Preview.power(pic, sel.id, nil, { spin = known ~= nil, silhouette = known == nil })
			U.text(f, known and sel.name or "Undiscovered", { size = 22, weight = "heavy", order = 2 })
			local row = U.box(f, { size = UDim2.new(1, 0, 0, 24), order = 3 })
			U.list(row, "x", 14)
			U.rarity(row, sel.rarity, { order = 1, cut = T.panel })
			U.family(row, sel.family, { order = 2, cut = T.panel })
			U.text(f, where(sel), { size = 15, color = T.gold, wrap = true, order = 4, w = UDim2.new(1, 0, 0, 20) })
			if known then
				U.text(f, sel.desc, { size = 15, wrap = true, order = 5, w = UDim2.new(1, 0, 0, 20) })
				U.text(
					f,
					`How to catch it: {Capture[sel.capture].tip}`,
					{ size = 15, color = T.soft, wrap = true, order = 6, w = UDim2.new(1, 0, 0, 20) }
				)
				U.text(f, `Captured {known.n} times.  Best distance {known.best or 0} studs.`, { size = 14, color = T.muted, order = 7 })
				local lvl, xp, need = S.mastery(sel.id)
				U.text(f, `Mastery {lvl} of 10`, { size = 15, weight = "heavy", color = T.cyan, order = 8 })
				U.bar(f, lvl >= 10 and 1 or xp / need, T.cyan, { order = 9 })
				if lvl >= 5 then
					U.text(
						f,
						Families.byId[sel.family] and `Field note: {Families.byId[sel.family].trait}`
							or "Field note: it belongs to no family. It may be older than families.",
						{ size = 15, color = T.purple, wrap = true, order = 10, w = UDim2.new(1, 0, 0, 20) }
					)
				end
				local seen = {}
				for _, v in known.vs or {} do
					table.insert(seen, (string.gsub(type(v) == "string" and v or "", "(%l)(%u)", "%1 %2")))
				end
				for k, v in known.vs or {} do
					if type(k) == "string" and v then table.insert(seen, (string.gsub(k, "(%l)(%u)", "%1 %2"))) end
				end
				U.text(
					f,
					#seen > 0 and "Variations seen: " .. table.concat(seen, ", ")
						or `{#Variants.list} special variations are still out there.`,
					{ size = 14, color = T.muted, wrap = true, order = 11, w = UDim2.new(1, 0, 0, 20) }
				)
			else
				U.text(
					f,
					`How to catch it: {Capture[sel.capture].tip}`,
					{ size = 15, color = T.soft, wrap = true, order = 6, w = UDim2.new(1, 0, 0, 20) }
				)
				for _, x in Fusion.list do
					if x.result == sel.id then
						U.text(
							f,
							d.hints[x.id] and `{Powers.byId[x.a].name} + {Powers.byId[x.b].name}` or `Rumour: {x.hint}`,
							{ size = 15, color = T.purple, wrap = true, order = 7, w = UDim2.new(1, 0, 0, 20) }
						)
					end
				end
			end
		end,
	}
end
