--!nonstrict
-- One storefront for the Decorator, Boutique, Artifact Shop, Market, Research Center and Event Merchant.
local Shared = game:GetService("ReplicatedStorage").Shared
local Items = require(Shared.Data.ShopDatabase)
return function(C: any): any
	local U, T, S, Net = C.U, C.U.T, C.State, C.Net
	local O = UDim2.fromOffset
	local KIND =
		{ theme = "Themes", decor = "Decorations", skin = "Rifle skins", trail = "Shot trails", burst = "Capture bursts", emote = "Emotes" }
	local ICON =
		{ artifact = "artifact", research = "research", consumable = "gift", bundle = "shards", burst = "ultimate", emote = "emote" }
	local STAT =
		{ income = "sanctuary", storage = "bag", mastery = "mastery", luck = "star", offline = "daily", variant = "eye", arena = "arena" }
	local RELIC = {
		stab = "tune",
		crit = "star",
		recharge = "bolt",
		speed = "up",
		bounty = "credits",
		calm = "speaker",
		luck = "guide",
		range = "scope",
		cooldown = "daily",
		income = "sanctuary",
		energy = "ability",
		sight = "eye",
	}
	local function worn(it: any): boolean
		local e = S.data.equipped
		if it.kind == "theme" then return S.data.sanctuary.theme == it.id end
		if it.kind == "artifact" then return table.find(e.artifacts, it.id) ~= nil end
		return e[it.kind] == it.id
	end
	local function picture(b: any, it: any)
		if it.kind == "decor" then
			C.Preview.decor(b, it.model)
		elseif it.kind == "skin" then
			C.Preview.weapon(b, S.data.weapon, it.id, S.data.weapons[S.data.weapon], {})
		elseif it.kind == "theme" then
			local g = U.box(b, {
				size = UDim2.new(1, -28, 1, -18),
				pos = UDim2.fromScale(0.5, 0.5),
				anchor = Vector2.new(0.5, 0.5),
				color = it.c1,
				corner = 12,
			})
			U.gradient(g, it.c2, it.c1, 90)
			U.box(g, { size = UDim2.new(1, 0, 0.28, 0), pos = UDim2.fromScale(0, 0.72), color = it.rock, corner = 10 })
		elseif it.kind == "trail" then
			for i = 0, 2 do
				local g = U.box(b, {
					size = UDim2.new(0.8 - i * 0.18, 0, 0, 9 - i * 2),
					pos = UDim2.fromScale(0.5, 0.32 + i * 0.2),
					anchor = Vector2.new(0.5, 0.5),
					color = it.c1,
					corner = 5,
				})
				U.gradient(g, it.c1, it.c2, 0)
			end
		else
			U.icon(
				b,
				it.kind == "research" and STAT[it.stat]
					or it.kind == "artifact" and RELIC[it.stat]
					or it.give and next(it.give)
					or ICON[it.kind]
					or "gift",
				48,
				it.c1 or it.kind == "artifact" and T.gold or it.kind == "consumable" and T.purple or T.cyan,
				{ pos = UDim2.fromScale(0.5, 0.5), anchor = Vector2.new(0.5, 0.5) }
			)
		end
	end
	return {
		title = function(arg: any) return Items.shops[arg or "Decorator"].name end,
		icon = "bag",
		watch = { "owned", "equipped", "sanctuary", "credits", "shards", "tokens", "eventTokens", "ascension" },
		render = function(body: any, ui: any, key: any)
			key = key or "Decorator"
			local shop = Items.shops[key]
			local stock, refresh = shop.items, nil
			if shop.rotating then
				stock, refresh = Items.marketStock(os.time())
			end
			local kinds, seen = {}, {}
			for _, id in stock do
				local k = Items.byId[id].kind
				if KIND[k] and not seen[k] then
					seen[k] = true
					table.insert(kinds, { k, KIND[k] })
				end
			end
			local y = 0
			if #kinds > 1 and not refresh then
				ui.kind = ui.kind or kinds[1][1]
				U.tabs(body, kinds, ui.kind, function(id)
					ui.kind = id
					ui.refresh()
				end)
				y = 56
			else
				local t = U.text(body, `{shop.keeper}: "{shop.tagline}"`, { size = 16, color = T.soft, w = UDim2.new(1, -230, 0, 28) })
				if refresh then
					local r = U.text(body, "", { size = 15, weight = "bold", color = T.gold, align = "Right", w = UDim2.new(1, -4, 0, 28) })
					task.spawn(function()
						while r.Parent do
							local l = refresh - os.time()
							if l <= 0 then
								ui.refresh()
								return
							end
							r.Text = "New stock in " .. U.Format.time(l)
							task.wait(1)
						end
					end)
				end
				if key == "Artifacts" then
					t.Text = `Artifacts work while you wear them. You can wear {2 + (S.data.ascension.perks.TwinRelic or 0)}.`
				end
				y = 36
			end
			local f = U.scroll(body, { size = O(ui.w, ui.h - y), pos = O(0, y), name = "Stock" })
			local cols = math.max(3, math.floor((ui.w - 8) / 210))
			local cw = math.floor((ui.w - 18 - (cols - 1) * 10) / cols)
			U.grid(f, cw, 226, 10)
			for i, id in stock do
				local it = Items.byId[id]
				if y ~= 56 or it.kind == ui.kind then
					local n = S.data.owned[id] or 0
					local on = n > 0 and worn(it)
					local b = U.box(f, { size = O(cw, 226), color = on and T.raised or T.card, corner = 16, order = i, name = id })
					if on then U.stroke(b, T.cyan, 2) end
					picture(U.box(b, { size = O(cw - 16, 88), pos = O(8, 6) }), it)
					if it.kind == "research" then
						for k = 1, it.max do
							U.box(b, { size = O(16, 5), pos = O(14 + (k - 1) * 20, 92), color = k <= n and T.gold or T.raised, corner = 3 })
						end
					elseif n > 0 and (it.kind == "decor" or it.kind == "consumable") then
						U.chip(b, `You own {n}`, T.soft, { pos = UDim2.new(1, -8, 0, 8), anchor = Vector2.new(1, 0) })
					end
					U.text(b, it.name, { size = 16, weight = "heavy", pos = O(12, 100), w = O(cw - 24, 22) })
					U.text(b, it.desc, { size = 14, color = T.soft, wrap = true, valign = "Top", pos = O(12, 123), w = O(cw - 24, 38) })
					local size, pos = O(cw - 20, 46), O(10, 170)
					local cap = it.kind == "research" and it.max
						or it.kind == "decor" and 5
						or it.kind == "consumable" and 20
						or it.kind == "bundle" and math.huge
						or 1
					local equips = it.kind == "theme"
						or it.kind == "skin"
						or it.kind == "trail"
						or it.kind == "burst"
						or it.kind == "artifact"
					if n > 0 and equips then
						local off = on and (it.kind == "theme" or it.kind == "burst")
						U.button(b, {
							label = off and "In use" or on and "Take off" or it.kind == "artifact" and "Wear" or "Use",
							style = on and "flat" or "primary",
							size = size,
							pos = pos,
							name = "Equip",
							disabled = off and "This is already in use. Choose another one to change it." or nil,
							onClick = function()
								if Net.act("EquipItem", id).ok then C.Audio.play("place") end
							end,
						})
					elseif n > 0 and it.kind == "emote" then
						U.button(b, {
							label = "Do it",
							icon = "emote",
							size = size,
							pos = pos,
							onClick = function()
								C.App.close()
								Net.act("Emote", id)
							end,
						})
					elseif n >= cap then
						U.button(b, {
							label = it.kind == "research" and "Complete" or "Plenty",
							style = "flat",
							size = size,
							pos = pos,
							disabled = it.kind == "research" and "Fully researched" or "You have as many as you can carry",
						})
					elseif it.kind == "consumable" and n > 0 then
						U.button(b, {
							label = "Use",
							style = "primary",
							size = O((cw - 30) * 0.42, 46),
							pos = pos,
							name = "Use",
							onClick = function()
								if id == "FusionInsight" then
									C.App.open("Fusion")
									return
								end
								if Net.act("UseConsumable", id).ok then
									C.App.close()
									C.Audio.play("reward")
								end
							end,
						})
						U.buy(b, "", it.cost, {
							size = O((cw - 30) * 0.58, 46),
							pos = O(20 + (cw - 30) * 0.42, 170),
							name = "Buy",
							onClick = function()
								if Net.act("Purchase", key, id).ok then C.Audio.play("collect") end
							end,
						})
					else
						local price = Items.price(it, n)
						U.buy(b, "", price, {
							size = size,
							pos = pos,
							name = "Buy",
							onClick = function()
								local function go()
									if Net.act("Purchase", key, id).ok then
										C.Audio.play("collect")
										C.Toast.show(it.kind == "bundle" and `{it.name} opened` or `{it.name} is yours`, "good")
									end
								end
								if (price.credits or 0) >= 10000 or (price.shards or 0) >= 60 or (price.tokens or 0) >= 6 then
									C.App.confirm({ title = `Buy {it.name}?`, text = it.desc, yes = "Buy", cost = price, onYes = go })
								else
									go()
								end
							end,
						})
					end
				end
			end
		end,
	}
end
