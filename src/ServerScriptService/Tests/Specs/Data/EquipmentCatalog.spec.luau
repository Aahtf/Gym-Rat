--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const EquipmentCatalog = require("@game/ServerScriptService/Modules/Data/EquipmentCatalog")

describe("EquipmentCatalog", function()
	it("splits every machine into 2 to 3 parts and leaves free weights whole", function()
		local offenders = {}
		for itemId, item in EquipmentCatalog do
			local partCount = #item.Parts
			local isValid = if item.Form == "Machine"
				then partCount >= 2 and partCount <= 3
				else partCount == 0
			if not isValid then
				table.insert(offenders, `{itemId} is a {item.Form} with {partCount} parts`)
			end
		end

		expect(offenders).toEqual({})
	end)

	it("gives every item a positive value and weight and a known category", function()
		local offenders = {}
		for itemId, item in EquipmentCatalog do
			if not (item.Value > 0) then
				table.insert(offenders, `{itemId} has value {item.Value}`)
			end
			if not (item.WeightKg > 0) then
				table.insert(offenders, `{itemId} weighs {item.WeightKg} kg`)
			end
			if item.Category ~= "Strength" and item.Category ~= "Cardio" then
				table.insert(offenders, `{itemId} has category {item.Category}`)
			end
		end

		expect(offenders).toEqual({})
	end)
end)
