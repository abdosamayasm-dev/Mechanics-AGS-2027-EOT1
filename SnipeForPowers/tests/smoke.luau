local process = require("@lune/process")
local S = require("../tools/sim")
local E = S.E
E.quiet = false
S.boot(process.args[1])
local t = os.clock()
S.serverBoot()
print("server up", os.clock() - t, #E.errors, #E.warnings)
local a = S.join("Ana", { client = true })
print("client up", os.clock() - t, #E.errors, #E.warnings)
t = os.clock()
E.step(3)
print("3s", os.clock() - t)
local C = a.C
print(C ~= nil, C and C.State.dim(), C and C.State.data.credits)
for id in C.App.screens do
	local n = #E.errors
	local arg = id == "Equip" and next(C.State.data.powers) or nil
	E.run(a.ctx, function()
		C.App.open(id, arg)
		return true
	end)
	E.step(0.2)
	print(id, #E.errors - n)
	E.run(a.ctx, function()
		C.App.close()
		return true
	end)
end
