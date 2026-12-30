--!nonstrict
return function(C: any): any
	local U, T, S = C.U, C.U.T, C.State
	local O = UDim2.fromOffset
	return {
		title = "Leaderboards",
		icon = "board",
		watch = {},
		render = function(body: any, ui: any)
			if not ui.asked then
				ui.asked = true
				task.spawn(function()
					ui.failed = not C.Boards.refresh().ok
					ui.refresh()
				end)
			end
			local d = C.Boards.data
			if not d then
				U.empty(
					body,
					ui.failed and "The boards are resting" or "Reading the boards...",
					ui.failed and "They could not be loaded. Try again in a moment." or "One moment.",
					{
						icon = "board",
						label = ui.failed and "Try again" or nil,
						onClick = function()
							ui.asked = nil
							ui.refresh()
						end,
					}
				)
				return
			end
			ui.tab = ui.tab or d.boards[1].id
			local tabs = {}
			for _, b in d.boards do
				table.insert(tabs, { b.id, b.name })
			end
			U.tabs(body, tabs, ui.tab, function(id)
				ui.tab = id
				ui.refresh()
			end)
			local rows = d.rows[ui.tab] or {}
			local f = U.scroll(body, { size = O(ui.w, ui.h - 56), pos = O(0, 56), name = "Rows" })
			U.list(f, "y", 7)
			if #rows == 0 then U.empty(f, "Nobody yet", "The first name here could be yours.", { icon = "board" }) end
			for i, r in rows do
				local b = U.box(
					f,
					{ size = UDim2.new(1, 0, 0, 48), color = r.name == S.me.DisplayName and T.raised or T.card, corner = 12, order = i }
				)
				U.text(
					b,
					tostring(i),
					{ size = 19, weight = "heavy", color = i <= 3 and T.gold or T.muted, align = "Center", w = O(56, 48) }
				)
				U.text(b, r.name, { size = 17, weight = "bold", pos = O(62, 0), w = UDim2.new(0.6, 0, 1, 0) })
				U.text(
					b,
					U.Format.num(r.value),
					{ size = 18, weight = "heavy", color = T.cyan, align = "Right", w = UDim2.new(1, -18, 1, 0) }
				)
			end
		end,
	}
end
