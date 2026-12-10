--!strict

export type Category = "Strength" | "Cardio"

--[[
	A free weight is grabbed straight into a bag. A machine is unscrewed into
	its parts, and carrying each part takes two players; each of them gets a
	full copy of the machine.
]]
export type Form = "FreeWeight" | "Machine"

export type Item = {
	Name: string,
	Category: Category,
	Form: Form,
	-- Cash; starting numbers for the balance pass
	Value: number,
	-- The whole item; a machine's weight is shared across its parts
	WeightKg: number,
	-- Empty for free weights
	Parts: { string },
}

local Module: { [string]: Item } = {
	-- High School Weight Room
	OldDumbbell = {
		Name = "Old Dumbbell",
		Category = "Strength",
		Form = "FreeWeight",
		Value = 10,
		WeightKg = 10,
		Parts = {},
	},
	OldPlate = {
		Name = "Old Plate",
		Category = "Strength",
		Form = "FreeWeight",
		Value = 8,
		WeightKg = 10,
		Parts = {},
	},
	RustyBench = {
		Name = "Rusty Bench",
		Category = "Strength",
		Form = "Machine",
		Value = 60,
		WeightKg = 25,
		Parts = { "Seat", "Frame" },
	},

	-- Planet Blox
	Dumbbell = {
		Name = "Dumbbell",
		Category = "Strength",
		Form = "FreeWeight",
		Value = 30,
		WeightKg = 12,
		Parts = {},
	},
	WeightPlate = {
		Name = "Weight Plate",
		Category = "Strength",
		Form = "FreeWeight",
		Value = 25,
		WeightKg = 15,
		Parts = {},
	},
	Kettlebell = {
		Name = "Kettlebell",
		Category = "Strength",
		Form = "FreeWeight",
		Value = 35,
		WeightKg = 12,
		Parts = {},
	},
	Bench = {
		Name = "Bench",
		Category = "Strength",
		Form = "Machine",
		Value = 150,
		WeightKg = 30,
		Parts = { "Seat", "Frame" },
	},
	ExerciseBike = {
		Name = "Exercise Bike",
		Category = "Cardio",
		Form = "Machine",
		Value = 220,
		WeightKg = 40,
		Parts = { "Frame", "Flywheel" },
	},
	Treadmill = {
		Name = "Treadmill",
		Category = "Cardio",
		Form = "Machine",
		Value = 400,
		WeightKg = 90,
		Parts = { "Belt", "Motor Base", "Console" },
	},

	-- Iron Works
	HexDumbbell = {
		Name = "Hex Dumbbell",
		Category = "Strength",
		Form = "FreeWeight",
		Value = 90,
		WeightKg = 15,
		Parts = {},
	},
	AdjustableBench = {
		Name = "Adjustable Bench",
		Category = "Strength",
		Form = "Machine",
		Value = 450,
		WeightKg = 35,
		Parts = { "Seat", "Frame" },
	},
	SquatRack = {
		Name = "Squat Rack",
		Category = "Strength",
		Form = "Machine",
		Value = 900,
		WeightKg = 120,
		Parts = { "Left Upright", "Right Upright", "Base" },
	},
	CableMachine = {
		Name = "Cable Machine",
		Category = "Strength",
		Form = "Machine",
		Value = 1200,
		WeightKg = 180,
		Parts = { "Weight Stack", "Pulley Tower", "Frame" },
	},

	-- Velvet Club
	ChromeDumbbell = {
		Name = "Chrome Dumbbell",
		Category = "Strength",
		Form = "FreeWeight",
		Value = 270,
		WeightKg = 15,
		Parts = {},
	},
	PremiumBench = {
		Name = "Premium Bench",
		Category = "Strength",
		Form = "Machine",
		Value = 1400,
		WeightKg = 35,
		Parts = { "Seat", "Frame" },
	},
	RowingMachine = {
		Name = "Rowing Machine",
		Category = "Cardio",
		Form = "Machine",
		Value = 2000,
		WeightKg = 45,
		Parts = { "Rail", "Flywheel" },
	},
	PremiumTreadmill = {
		Name = "Premium Treadmill",
		Category = "Cardio",
		Form = "Machine",
		Value = 3600,
		WeightKg = 110,
		Parts = { "Belt", "Motor Base", "Console" },
	},

	-- Emerald Gym
	GoldDumbbell = {
		Name = "Gold Dumbbell",
		Category = "Strength",
		Form = "FreeWeight",
		Value = 1000,
		WeightKg = 20,
		Parts = {},
	},
	GoldBench = {
		Name = "Gold Bench",
		Category = "Strength",
		Form = "Machine",
		Value = 5000,
		WeightKg = 40,
		Parts = { "Seat", "Frame" },
	},
	GoldTreadmill = {
		Name = "Gold Treadmill",
		Category = "Cardio",
		Form = "Machine",
		Value = 12000,
		WeightKg = 120,
		Parts = { "Belt", "Motor Base", "Console" },
	},
}

return Module
