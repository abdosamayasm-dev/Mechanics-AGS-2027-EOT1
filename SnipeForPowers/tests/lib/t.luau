-- Tiny test helper: named checks, one summary line, non-zero exit code on failure.
local process = require("@lune/process")
local T = { pass = 0, fail = 0, name = "", max = 40 }
function T.suite(name: string) T.name = name end
function T.ok(cond: any, label: string, detail: any?)
	if cond then
		T.pass += 1
	else
		T.fail += 1
		if T.fail <= T.max then print(`  FAIL {label}{detail ~= nil and "  -> " .. tostring(detail) or ""}`) end
	end
	return cond
end
function T.eq(a: any, b: any, label: string) return T.ok(a == b, label, `{tostring(a)} instead of {tostring(b)}`) end
function T.note(s: string) print("  " .. s) end
function T.finish(E: any?)
	if E then
		T.ok(#E.errors == 0, "no script errors", E.errors[1])
		T.ok(#E.warnings == 0, "no warnings", E.warnings[1])
	end
	print(`{T.fail == 0 and "PASS" or "FAIL"} {T.name}: {T.pass} checks passed, {T.fail} failed`)
	process.exit(T.fail == 0 and 0 or 1)
end
return T
