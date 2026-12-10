--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DataServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataServerService"
)
const FakeProfileStore = require("@game/ServerScriptService/Tests/Specs/Fakes/FakeProfileStore")
const ProfileTemplate = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/Implementation/ProfileTemplate"
)

describe("DataServerService", function()
	it("gives a new player the starting profile", function()
		DataServerService:SetStore(FakeProfileStore.new())
		local player = FakeProfileStore.newPlayer(1)

		DataServerService:LoadProfileAsync(player)

		expect(DataServerService:GetData(player)).toEqual(ProfileTemplate)
	end)

	it("keeps an old save's values and adds fields it was saved without", function()
		local store = FakeProfileStore.new()
		store.Saved["Player_2"] = { Cash = 50 }
		DataServerService:SetStore(store)
		local player = FakeProfileStore.newPlayer(2)

		DataServerService:LoadProfileAsync(player)

		local data = DataServerService:GetData(player)
		expect({ Cash = data and data.Cash, BuildingTier = data and data.BuildingTier }).toEqual({
			Cash = 50,
			BuildingTier = ProfileTemplate.BuildingTier,
		})
	end)

	it("kicks a player whose profile can't load and gives them no data", function()
		local store = FakeProfileStore.new()
		store.IsDown = true
		DataServerService:SetStore(store)
		local player = FakeProfileStore.newPlayer(3)

		DataServerService:LoadProfileAsync(player)

		expect(player.Kicked).never.toBeNil()
		expect(DataServerService:GetData(player)).toBeNil()
	end)

	it("saves and frees a profile on leave, so the player's next server loads it", function()
		DataServerService:SetStore(FakeProfileStore.new())
		local firstVisit = FakeProfileStore.newPlayer(4)
		DataServerService:LoadProfileAsync(firstVisit)
		local data = DataServerService:GetData(firstVisit)
		assert(data, "the first visit's profile loads")
		data.Cash = 75

		DataServerService:ReleaseProfile(firstVisit)
		local nextVisit = FakeProfileStore.newPlayer(4)
		DataServerService:LoadProfileAsync(nextVisit)

		local nextData = DataServerService:GetData(nextVisit)
		expect(nextData and nextData.Cash).toBe(75)
	end)

	it("has no data for a player whose profile never loaded", function()
		DataServerService:SetStore(FakeProfileStore.new())
		local player = FakeProfileStore.newPlayer(5)

		local data = DataServerService:GetData(player)

		expect(data).toBeNil()
	end)
end)
