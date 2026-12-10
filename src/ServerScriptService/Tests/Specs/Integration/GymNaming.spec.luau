--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DataServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataServerService"
)
const FakeProfileStore = require("@game/ServerScriptService/Tests/Specs/Fakes/FakeProfileStore")
const PlotDataMediator = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/HomeGym/PlotSystem/Implementation/_PlotDataMediator"
)
const PlotServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/HomeGym/PlotSystem/SystemPackage/PlotServerService"
)

describe("Gym naming", function()
	it("saves a renamed gym's name in the owner's profile", function()
		local store = FakeProfileStore.new()
		DataServerService:SetStore(store)
		PlotDataMediator:Init()
		-- Roblox's text filter can't run in a spec; this one passes text through.
		PlotServerService:SetTextFilter(function(text)
			return text
		end)
		local player = FakeProfileStore.newPlayer(1)
		DataServerService:LoadProfileAsync(player)

		PlotServerService:RenameGymAsync(player, "Iron Paradise")
		DataServerService:ReleaseProfile(player)

		expect(store.Saved.Player_1.GymName).toBe("Iron Paradise")
	end)
end)
