--!nonstrict
-- The client's only door to the server.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local N = {}
local C: any
local folder: any
local busy: { [string]: boolean } = {}
function N.call(name: string, ...: any): any
	local args = table.pack(...)
	local ok, res = pcall(function() return folder:WaitForChild(name, 10):InvokeServer(table.unpack(args, 1, args.n)) end)
	if not ok or type(res) ~= "table" then return { ok = false, err = "The server did not answer. Please try again." } end
	return res
end
-- a player action: one at a time per kind, errors become a toast
function N.act(name: string, ...: any): any
	if busy[name] then return { ok = false } end
	busy[name] = true
	local res = N.call(name, ...)
	busy[name] = nil
	if not res.ok and res.err then
		C.Audio.play("deny")
		C.Toast.show(res.err, "warn")
	end
	return res
end
function N.send(name: string, ...: any) folder[name]:FireServer(...) end
function N.on(name: string, fn: (...any) -> ()) folder:WaitForChild(name).OnClientEvent:Connect(fn) end
function N.init(c: any)
	C = c
	folder = ReplicatedStorage:WaitForChild("Remotes")
	local names = require(ReplicatedStorage.Shared.Util.NetworkDefinitions) :: any
	for _, name in names.Push do
		folder:WaitForChild(name)
	end
end
return N
