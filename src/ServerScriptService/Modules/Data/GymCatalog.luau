--!strict

--[[
	Open and Close are hours on the 24-hour game clock. Close may be earlier than
	Open for hours that run past midnight. While a gym is open you blend in;
	while it's closed you break in.
]]
export type Hours = { Open: number, Close: number } | "AlwaysOpen" | "NeverOpen"

export type Security =
	"Janitor"
	| "DeskWorker"
	| "CardScanner"
	| "Cameras"
	| "DoorAlarms"
	| "Staff"
	| "MetalDetectors"
	| "Lasers"
	| "GuardDogs"
	| "Vault"

-- An item a player must own, on top of the level, to get into the gym
export type EntryItem = "FakeId"

export type Gym = {
	Id: string,
	Name: string,
	Hours: Hours,
	Security: { Security },
	-- Starting numbers for the balance pass
	RequiredLevel: number,
	EntryItem: EntryItem?,
	-- EquipmentCatalog ids
	Loot: { string },
}

-- In unlock order. Adding a gym is one more entry here plus its map.
local Module: { Gym } = {
	{
		Id = "HighSchool",
		Name = "High School Weight Room",
		Hours = { Open = 7, Close = 15 },
		Security = { "Janitor" },
		RequiredLevel = 1,
		Loot = { "OldDumbbell", "OldPlate", "RustyBench" },
	},
	{
		Id = "PlanetBlox",
		Name = "Planet Blox",
		Hours = "AlwaysOpen",
		Security = { "DeskWorker", "CardScanner" },
		RequiredLevel = 3,
		Loot = { "Dumbbell", "WeightPlate", "Kettlebell", "Bench", "ExerciseBike", "Treadmill" },
	},
	{
		Id = "IronWorks",
		Name = "Iron Works",
		Hours = { Open = 6, Close = 23 },
		Security = { "Cameras", "DoorAlarms" },
		RequiredLevel = 6,
		Loot = { "HexDumbbell", "AdjustableBench", "SquatRack", "CableMachine" },
	},
	{
		Id = "VelvetClub",
		Name = "Velvet Club",
		Hours = "AlwaysOpen",
		Security = { "Staff", "MetalDetectors" },
		RequiredLevel = 10,
		Loot = { "ChromeDumbbell", "PremiumBench", "RowingMachine", "PremiumTreadmill" },
	},
	{
		Id = "EmeraldGym",
		Name = "Emerald Gym",
		-- Closed to everyone; the only way in is sneaking in
		Hours = "NeverOpen",
		Security = { "Lasers", "GuardDogs", "Vault" },
		RequiredLevel = 15,
		EntryItem = "FakeId",
		Loot = { "GoldDumbbell", "GoldBench", "GoldTreadmill" },
	},
}

return Module
