--!strict
-- Global tuning and feature flags. Nothing in here is trusted from the client.
return {
	Version = "1.1.0",
	SchemaVersion = 1,
	MaxPlayers = 12,

	Flags = {
		Trading = false, -- isolated: no trading code path ships in 1.0
		PremiumCosmetics = false, -- stays off until real product ids + owner approval exist
		Arena = true,
		WorldEvents = true,
		OfflineIncome = true,
	},

	-- Data
	DataStoreName = "SFP_Player_v1",
	DevDataStoreName = "SFP_DEV_Player_v1", -- used automatically in Studio
	AutosaveSeconds = 120,
	SessionLockSeconds = 600,

	-- Hunting
	EntitiesPerZone = 9,
	EntityLifetime = { 80, 150 },
	MaxLagCompensation = 0.6,
	MaxFireOriginDrift = 14, -- studs between the claimed muzzle and the server's character
	RegenDelay = 5,
	RegenPerSecond = 0.06, -- fraction of max stability
	InventoryCap = 250,

	-- Sanctuary
	PadsStart = 4,
	PadsPerLevel = 2,
	SanctuaryMaxLevel = 8,
	CollectorSeconds = 900, -- how long the collector can fill before it is full
	OfflineSecondsCap = 4 * 3600,
	OfflineRate = 0.35,

	-- World
	VoidDepth = 160, -- studs below a dimension's floor before recovery
	EventGap = 330,
	EventLength = 150,
	FirstEventDelay = 180,

	AbilitySlots = 3,
	WalkSpeed = 20,
	BaseGravity = 150,
}
