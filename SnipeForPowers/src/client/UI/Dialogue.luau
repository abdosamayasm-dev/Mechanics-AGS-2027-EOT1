--!nonstrict
-- Short, skippable conversations at the bottom of the screen.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Npcs = require(ReplicatedStorage.Shared.Data.NpcDatabase)
local D = {}
local C: any
local U: any
local layer: any, box: any
local seen: { [string]: number } = {}
local O = UDim2.fromOffset
local LABEL = {
	Research = "Open Research Center",
	Workshop = "Open Workshop",
	Travel = "Open Travel",
	Artifacts = "Open Artifact Shop",
	Quests = "See quests",
	GunShop = "Open Gun Shop",
	Decorator = "Open Decorator",
	Boutique = "Open Boutique",
	Market = "Open Market",
	EventMerchant = "Open Event Merchant",
	Recycling = "Open Recycling",
	Arena = "Open Arena",
	Fusion = "Open Fusion Lab",
}
function D.close()
	if box then
		box:Destroy()
		box = nil
		C.Hud.visible(not C.App.isOpen())
	end
end
function D.isOpen(): boolean return box ~= nil end
function D.goShop(id: string)
	if C.App.screens[id] then
		C.App.open(id)
	else
		C.App.open("Shop", id)
	end
end
function D.talk(id: string)
	local n = Npcs.byId[id]
	if not n or C.State.inArena() then return end
	D.close()
	C.Hunt.unscope()
	task.spawn(C.Net.call, "Talk", id)
	seen[id] = (seen[id] or 0) + 1
	local T = U.T
	C.Hud.visible(false)
	C.Audio.play("talk")
	box = U.box(layer, {
		size = O(math.min(700, C.App.design.X - 40), 172),
		pos = UDim2.new(0.5, 0, 1, -22),
		anchor = Vector2.new(0.5, 1),
		color = T.panel,
		corner = 22,
		name = "Dialogue",
	})
	box.Active = true
	U.stroke(box, n.c1, 2)
	local pic = U.box(box, { size = O(124, 124), pos = O(14, 14), color = n.c1:Lerp(T.panel, 0.7), corner = 16 })
	C.Preview.npc(pic, id)
	U.text(box, id, { size = 20, weight = "heavy", pos = O(154, 12), w = UDim2.new(1, -230, 0, 26) })
	U.text(box, n.title, { size = 14, weight = "bold", color = n.c1, pos = O(154, 37), w = UDim2.new(1, -230, 0, 18) })
	U.text(
		box,
		n.lines[(seen[id] - 1) % #n.lines + 1],
		{ size = 17, color = T.soft, wrap = true, valign = "Top", pos = O(154, 60), w = UDim2.new(1, -172, 0, 44) }
	)
	U.button(
		box,
		{ icon = "close", size = O(44, 44), pos = UDim2.new(1, -10, 0, 10), anchor = Vector2.new(1, 0), name = "Close", onClick = D.close }
	)
	local row = U.box(box, { size = UDim2.new(1, -172, 0, 46), pos = UDim2.new(0, 154, 1, -12), anchor = Vector2.new(0, 1) })
	U.list(row, "x", 10, "right")
	if #n.lines > 1 then U.button(row, { label = "Tell me more", size = O(150, 46), order = 1, onClick = function() D.talk(id) end }) end
	if n.shop then
		U.button(row, {
			label = LABEL[n.shop],
			style = "primary",
			size = O(230, 46),
			order = 2,
			onClick = function()
				D.close()
				D.goShop(n.shop)
			end,
		})
	else
		U.button(row, { label = "Goodbye", style = "primary", size = O(130, 46), order = 2, onClick = D.close })
	end
end
function D.init(c: any)
	C, U = c, c.U
	layer = C.App.layer(C.App.gui("Dialogue", 15))
end
return D
