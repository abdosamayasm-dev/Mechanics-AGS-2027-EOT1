--!strict
-- Cosmetic-only, disabled by default. Nothing here is shown to players until GameConfig.Flags.PremiumCosmetics is true
-- AND every id below is a real product id supplied by the owner. No ids are invented.
return {
	Categories = {
		{ id = "SupporterPack", name = "Supporter Pack", productId = 0, note = "Name colour + one lantern decoration. Cosmetic." },
		{ id = "PremiumSkins", name = "Rifle Appearance Collection", productId = 0, note = "Rifle skins only. Same stats." },
		{ id = "PremiumDecor", name = "Sanctuary Decoration Collection", productId = 0, note = "Decorations only." },
	},
}
