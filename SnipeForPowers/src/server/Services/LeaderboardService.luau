--!nonstrict
-- Six skill-and-discovery boards. None of them can be bought.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local L = {}
local ctx: any
local Data: any
L.boards = {
	{ id = "unique", name = "Powers Discovered" },
	{ id = "longest", name = "Longest Capture" },
	{ id = "crits", name = "Precision Hits" },
	{ id = "recipes", name = "Fusion Recipes" },
	{ id = "coop", name = "Cooperation" },
	{ id = "arenaWins", name = "Arena Rounds Won" },
}
local cache: { [string]: { any } } = {}
local stores: { [string]: any } = {}
local function value(d: any, id: string): number
	if id == "unique" then return Data.unique(d) end
	if id == "coop" then return (d.stats.events or 0) + (d.stats.encounters or 0) * 2 end
	return d.stats[id] or 0
end
function L.refresh()
	for _, b in L.boards do
		local rows, seen = {}, {}
		for _, p in Players:GetPlayers() do
			local d = Data.get(p)
			if d then
				local v = math.floor(value(d, b.id))
				if v > 0 then
					table.insert(rows, { name = p.DisplayName, value = v })
					seen[p.UserId] = true
				end
				if stores[b.id] and v > 0 and not Data.profiles[p].guest then
					pcall(function() stores[b.id]:SetAsync("u_" .. p.UserId, v) end)
				end
			end
		end
		if stores[b.id] then
			pcall(function()
				for _, row in stores[b.id]:GetSortedAsync(false, 20):GetCurrentPage() do
					local id = tonumber(string.sub(row.key, 3)) or 0
					if not seen[id] then
						local ok, name = pcall(function() return Players:GetNameFromUserIdAsync(id) end)
						table.insert(rows, { name = ok and name or "Hunter", value = row.value })
					end
				end
			end)
		end
		table.sort(rows, function(x, y) return x.value > y.value end)
		while #rows > 10 do
			table.remove(rows)
		end
		cache[b.id] = rows
	end
end
function L.init(c: any)
	ctx, Data = c, c.PlayerDataService
	if not Data.devMode then
		for _, b in L.boards do
			pcall(function() stores[b.id] = DataStoreService:GetOrderedDataStore("SFP_Board_" .. b.id) end)
		end
	end
	c.ValidationService.on("GetLeaderboards", function()
		if next(cache) == nil then L.refresh() end
		return { ok = true, boards = L.boards, rows = cache }
	end)
end
function L.start()
	task.spawn(function()
		while true do
			task.wait(150)
			pcall(L.refresh)
		end
	end)
end
return L
