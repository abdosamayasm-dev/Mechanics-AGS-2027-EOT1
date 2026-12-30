--!strict
-- Minimal in-process signal. Handlers run in their own thread so one failure never blocks the rest.
local Signal = {}
Signal.__index = Signal
function Signal.new(): any return setmetatable({ _h = {} }, Signal) end
function Signal.Connect(self: any, fn: (...any) -> ()): any
	local h = self._h
	h[fn] = true
	return { Disconnect = function() h[fn] = nil end }
end
function Signal.Fire(self: any, ...: any)
	for fn in table.clone(self._h) do
		task.spawn(fn, ...)
	end
end
return Signal
