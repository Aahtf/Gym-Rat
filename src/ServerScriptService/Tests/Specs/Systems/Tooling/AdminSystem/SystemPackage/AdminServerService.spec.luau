--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const AdminServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/AdminSystem/SystemPackage/AdminServerService"
)
const DataServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataServerService"
)
const FakeProfileStore = require("@game/ServerScriptService/Tests/Specs/Fakes/FakeProfileStore")

local logLines: { string } = {}
local nextUserId = 1

local function newLoadedPlayer(cash: number): any
	local player = FakeProfileStore.newPlayer(nextUserId)
	nextUserId += 1
	DataServerService:LoadProfileAsync(player)
	local data = DataServerService:GetData(player)
	assert(data, "the fake store loads every profile")
	data.Cash = cash
	return player
end

local function cashOf(player: any): number?
	local data = DataServerService:GetData(player)
	return data and data.Cash
end

describe("AdminServerService", function()
	beforeEach(function()
		DataServerService:SetStore(FakeProfileStore.new())
		logLines = {}
		AdminServerService:SetLogOutput(function(message)
			table.insert(logLines, message)
		end)
	end)

	it.each({
		{ case = "adds a positive amount", amount = 50, expectedCash = 150 },
		{ case = "stops a removal at 0", amount = -500, expectedCash = 0 },
	})("givecash $case", function(row)
		local admin = newLoadedPlayer(0)
		local target = newLoadedPlayer(100)

		AdminServerService:GiveCash(admin, target, row.amount)

		expect(cashOf(target)).toBe(row.expectedCash)
	end)

	it("setcash sets a player's cash", function()
		local admin = newLoadedPlayer(0)
		local target = newLoadedPlayer(100)

		AdminServerService:SetCash(admin, target, 40)

		expect(cashOf(target)).toBe(40)
	end)

	it.each({
		{
			case = "keeps the profile without confirm",
			confirmation = "yes",
			expectedData = { Cash = 100, BuildingTier = 3, Items = {} },
		},
		{
			case = "starts the profile over with confirm",
			confirmation = "confirm",
			expectedData = { Cash = 0, BuildingTier = 1, Items = {} },
		},
	})("resetdata $case", function(row)
		local admin = newLoadedPlayer(0)
		local target = newLoadedPlayer(100)
		local data = DataServerService:GetData(target)
		assert(data, "the target's profile loads")
		data.BuildingTier = 3

		AdminServerService:ResetData(admin, target, row.confirmation)

		expect(DataServerService:GetData(target)).toEqual(row.expectedData)
	end)

	it("logs who ran every command and on whom", function()
		local admin = newLoadedPlayer(0)
		admin.Name = "Moderator"
		local target = newLoadedPlayer(100)
		target.Name = "Lifter"
		local commands: { [string]: () -> () } = {
			givecash = function()
				AdminServerService:GiveCash(admin, target, 10)
			end,
			setcash = function()
				AdminServerService:SetCash(admin, target, 10)
			end,
			resetdata = function()
				AdminServerService:ResetData(admin, target, "confirm")
			end,
		}

		local unlogged = {}
		for name, run in commands do
			logLines = {}
			run()
			local line = logLines[1] or ""
			local namesAll = string.find(line, "Moderator", 1, true)
				and string.find(line, name, 1, true)
				and string.find(line, "Lifter", 1, true)
			if not namesAll then
				table.insert(unlogged, name)
			end
		end

		expect(unlogged).toEqual({})
	end)
end)
