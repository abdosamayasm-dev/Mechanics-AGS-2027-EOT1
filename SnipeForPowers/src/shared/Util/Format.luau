--!strict
local Format = {}
local SUFFIX = { "", "K", "M", "B", "T", "Qa", "Qi" }
function Format.num(n: number): string
	if n ~= n then return "0" end
	local neg = n < 0
	n = math.abs(n)
	if n < 10 and n ~= math.floor(n) then return (neg and "-" or "") .. string.format("%.1f", n) end
	local i = 1
	while n >= 1000 and i < #SUFFIX do
		n /= 1000
		i += 1
	end
	local s = if i == 1
		then tostring(math.floor(n + 1e-6))
		elseif n >= 100 then string.format("%d", math.floor(n))
		else string.format("%.1f", math.floor(n * 10) / 10)
	return (neg and "-" or "") .. s .. SUFFIX[i]
end
function Format.time(s: number): string
	s = math.max(0, math.floor(s))
	if s >= 3600 then return string.format("%d:%02d:%02d", s // 3600, s % 3600 // 60, s % 60) end
	return string.format("%d:%02d", s // 60, s % 60)
end
local CUR = { credits = "⬢", shards = "◆", tokens = "✺", eventTokens = "☄" }
Format.currencyIcon = CUR
Format.currencyName = { credits = "Credits", shards = "Resonance Shards", tokens = "Dimension Tokens", eventTokens = "Event Tokens" }
Format.currencies = { "credits", "shards", "tokens", "eventTokens" }
function Format.cost(cost: any): string
	local out = {}
	for _, k in Format.currencies do
		if cost[k] and cost[k] > 0 then table.insert(out, CUR[k] .. " " .. Format.num(cost[k])) end
	end
	return #out == 0 and "FREE" or table.concat(out, "  ")
end
return Format
