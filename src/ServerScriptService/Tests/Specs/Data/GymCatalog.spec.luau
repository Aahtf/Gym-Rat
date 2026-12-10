--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const EquipmentCatalog = require("@game/ServerScriptService/Modules/Data/EquipmentCatalog")
const GymCatalog = require("@game/ServerScriptService/Modules/Data/GymCatalog")

describe("GymCatalog", function()
	it("stocks every gym only with items that exist", function()
		local offenders = {}
		for _, gym in GymCatalog do
			for _, itemId in gym.Loot do
				if not EquipmentCatalog[itemId] then
					table.insert(offenders, `{gym.Id} lists {itemId}`)
				end
			end
		end

		expect(offenders).toEqual({})
	end)

	it("makes each gym's best loot worth more than the gym before it", function()
		local offenders = {}
		local previousBest = 0
		local previousId = "start"
		for _, gym in GymCatalog do
			local best = 0
			for _, itemId in gym.Loot do
				local item = EquipmentCatalog[itemId]
				if item and item.Value > best then
					best = item.Value
				end
			end
			if best <= previousBest then
				table.insert(
					offenders,
					`{gym.Id} tops out at {best}, {previousId} at {previousBest}`
				)
			end
			previousBest = best
			previousId = gym.Id
		end

		expect(offenders).toEqual({})
	end)

	it("gives every gym hours a 24-hour clock can show", function()
		local offenders = {}
		for _, gym in GymCatalog do
			local hours = gym.Hours
			if typeof(hours) == "table" then
				local isOnClock = hours.Open >= 0
					and hours.Open < 24
					and hours.Close >= 0
					and hours.Close < 24
				if not isOnClock or hours.Open == hours.Close then
					table.insert(
						offenders,
						`{gym.Id} opens at {hours.Open} and closes at {hours.Close}`
					)
				end
			elseif hours ~= "AlwaysOpen" and hours ~= "NeverOpen" then
				table.insert(offenders, `{gym.Id} has hours {tostring(hours)}`)
			end
		end

		expect(offenders).toEqual({})
	end)
end)
