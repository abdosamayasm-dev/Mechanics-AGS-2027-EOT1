--!nonstrict
local Shared = game:GetService("ReplicatedStorage").Shared
local Quests = require(Shared.Data.QuestDatabase)
local Progress = require(Shared.Data.ProgressDatabase)
local Items = require(Shared.Data.ShopDatabase)
return function(C: any): any
	local U, T, S, Net = C.U, C.U.T, C.State, C.Net
	local O = UDim2.fromOffset
	local function reward(parent: any, r: any, x: number, y: number)
		if r.item then
			U.text(
				parent,
				"+ " .. Items.byId[r.item].name,
				{ size = 14, weight = "bold", color = T.purple, pos = O(x, y - 22), w = O(260, 20) }
			)
		end
		U.cost(parent, r, { pos = O(x, y), plus = true, icon = 17, text = 15, free = false })
	end
	local function claim(what: string, id: string)
		if Net.act(what, id).ok then C.Audio.play("reward") end
	end
	local function story(f: any, ui: any)
		local open_, done, later = {}, {}, {}
		for _, q in Quests.list do
			if S.data.quests.done[q.id] then
				table.insert(done, q)
			elseif S.questOpen(q) then
				table.insert(open_, q)
			elseif q.category ~= "Secret" then
				table.insert(later, q)
			end
		end
		table.sort(open_, function(a, b)
			local x, y = S.questReady(a), S.questReady(b)
			if x ~= y then return x end
			return a.order < b.order
		end)
		for i, q in open_ do
			local ready, tracked = S.questReady(q), S.data.quests.track == q.id
			local b = U.box(
				f,
				{ size = UDim2.new(1, 0, 0, 0), auto = "Y", color = ready and T.raised or T.card, corner = 14, order = i, name = q.id }
			)
			U.pad(b, 16, 11)
			if ready then U.stroke(b, T.gold, 1.5) end
			local col = U.box(b, { size = UDim2.new(1, -176, 0, 0), auto = "Y" })
			U.list(col, "y", 3)
			U.text(
				col,
				`{q.category} · {q.giver}`,
				{ size = 13, weight = "bold", color = q.category == "Story" and T.gold or T.muted, order = 1 }
			)
			U.text(col, q.name, { size = 18, weight = "heavy", order = 2 })
			U.text(col, q.text, { size = 15, color = T.soft, wrap = true, order = 3, w = UDim2.new(1, 0, 0, 19) })
			local p = S.data.quests.p[q.id] or {}
			for k, o in q.objectives do
				local n = math.min(p[tostring(k)] or 0, o.n)
				U.text(
					col,
					`{o.label}  {U.Format.num(n)}/{U.Format.num(o.n)}`,
					{ size = 15, weight = "bold", color = n >= o.n and T.good or T.white, order = 3 + k }
				)
			end
			U.cost(col, q.reward, { order = 20, plus = true, icon = 17, text = 15 })
			if q.reward.item then
				U.text(col, "+ " .. Items.byId[q.reward.item].name, { size = 14, weight = "bold", color = T.purple, order = 21 })
			end
			if ready then
				U.button(b, {
					label = "Claim",
					style = "gold",
					size = O(150, 50),
					pos = UDim2.new(1, 0, 0, 6),
					anchor = Vector2.new(1, 0),
					onClick = function() claim("ClaimQuest", q.id) end,
				})
			else
				U.button(b, {
					label = tracked and "Tracking" or "Track",
					icon = tracked and "check" or nil,
					style = tracked and "primary" or "ghost",
					size = O(150, 46),
					textSize = 15,
					pos = UDim2.new(1, 0, 0, 6),
					anchor = Vector2.new(1, 0),
					onClick = function() Net.act("TrackQuest", q.id) end,
				})
			end
		end
		U.text(f, `{#done} finished.  {#later} more will open as you go.`, { size = 15, color = T.muted, align = "Center", order = 500 })
	end
	local function periodic(f: any, which: string)
		U.text(
			f,
			which == "daily" and "Three new goals every day. Nothing is lost if you skip one." or "Bigger goals that last all week.",
			{ size = 15, color = T.muted, order = 0 }
		)
		for i, e in S.data[which].list do
			local t = Quests.templates[e.id]
			if t then
				local n, goal = math.min(e.p["1"] or 0, t.objective.n), t.objective.n
				local b = U.box(f, { size = UDim2.new(1, 0, 0, 90), color = T.card, corner = 14, order = i })
				U.text(b, t.name, { size = 18, weight = "heavy", pos = O(16, 10), w = O(400, 24) })
				U.text(b, `{t.objective.label}  {n}/{goal}`, { size = 15, color = T.soft, pos = O(16, 36), w = O(460, 20) })
				U.bar(b, n / goal, T.cyan, { size = UDim2.new(1, -210, 0, 9), pos = O(16, 66) })
				U.button(b, {
					label = e.claimed and "Claimed" or "Claim",
					style = S.periodicReady(e) and "gold" or "flat",
					size = O(150, 50),
					pos = UDim2.new(1, -14, 0.5, 0),
					anchor = Vector2.new(1, 0.5),
					disabled = e.claimed and "You already have this reward" or not S.periodicReady(e) and "Not finished yet" or nil,
					onClick = function() claim("ClaimQuest", e.id) end,
				})
			end
		end
	end
	local function achievements(f: any, ui: any)
		local list = table.clone(Progress.achievements)
		local function rank(a) return S.data.ach[a.id] and 2 or S.achValue(a.stat) >= a.goal and 0 or 1 end
		local at = {}
		for i, a in list do
			at[a] = i
		end
		table.sort(list, function(a, b)
			local x, y = rank(a), rank(b)
			if x ~= y then return x < y end
			return at[a] < at[b]
		end)
		local cw = math.floor((ui.w - 28) / 2)
		local grid = U.box(f, { size = UDim2.new(1, 0, 0, 0), auto = "Y" })
		U.grid(grid, cw, 104, 10)
		for i, a in list do
			local v, r = math.min(S.achValue(a.stat), a.goal), rank(a)
			local b = U.box(grid, { size = O(cw, 104), color = r == 0 and T.raised or T.card, corner = 14, order = i, name = a.id })
			U.icon(b, r == 2 and "check" or "achievement", 28, r == 2 and T.good or r == 0 and T.gold or T.muted, { pos = O(14, 14) })
			U.text(b, a.name, { size = 16, weight = "heavy", pos = O(54, 9), w = UDim2.new(1, -170, 0, 22) })
			U.text(b, a.desc, { size = 14, color = T.soft, pos = O(54, 32), w = UDim2.new(1, -64, 0, 20) })
			if r == 2 then
				U.text(b, "Done", { size = 14, weight = "bold", color = T.good, pos = O(54, 68), w = O(100, 22) })
			elseif r == 0 then
				U.button(b, {
					label = "Claim",
					style = "gold",
					size = O(112, 42),
					textSize = 15,
					pos = UDim2.new(1, -10, 1, -10),
					anchor = Vector2.new(1, 1),
					onClick = function() claim("ClaimAchievement", a.id) end,
				})
				reward(b, a.reward, 54, 66)
			else
				U.bar(b, v / a.goal, T.cyan, { size = UDim2.new(1, -170, 0, 8), pos = O(54, 76) })
				U.text(
					b,
					`{U.Format.num(v)}/{U.Format.num(a.goal)}`,
					{ size = 14, weight = "bold", color = T.soft, align = "Right", pos = UDim2.new(1, -112, 0, 68), w = O(100, 22) }
				)
			end
		end
	end
	return {
		title = "Quests",
		icon = "quests",
		watch = { "quests", "daily", "weekly", "stats", "ach", "atlas" },
		render = function(body: any, ui: any, arg: any)
			ui.tab = ui.tab or arg or "story"
			local q, _, a = S.waiting()
			local n = { daily = 0, weekly = 0 }
			for k in n do
				for _, e in S.data[k].list do
					if S.periodicReady(e) then
						n[k] += 1
					end
				end
			end
			U.tabs(
				body,
				{
					{ "story", "Quests", "quests", q },
					{ "daily", "Daily", "daily", n.daily },
					{ "weekly", "Weekly", "events", n.weekly },
					{ "achievements", "Achievements", "achievement", a },
				},
				ui.tab,
				function(id)
					ui.tab = id
					ui.refresh()
				end
			)
			local f = U.scroll(body, { size = O(ui.w, ui.h - 56), pos = O(0, 56), name = "List" })
			U.list(f, "y", 10)
			if ui.tab == "story" then
				story(f, ui)
			elseif ui.tab == "achievements" then
				achievements(f, ui)
			else
				periodic(f, ui.tab)
			end
		end,
	}
end
