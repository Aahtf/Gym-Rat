--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CurrencyDataMediator = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CurrencySystem/Implementation/_CurrencyDataMediator"
)
const CurrencyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CurrencySystem/SystemPackage/CurrencyServerService"
)
const DataServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataServerService"
)
const FakeProfileStore = require("@game/ServerScriptService/Tests/Specs/Fakes/FakeProfileStore")

describe("Cash saving", function()
	it("saves cash added through CurrencySystem in the player's profile", function()
		local store = FakeProfileStore.new()
		DataServerService:SetStore(store)
		CurrencyDataMediator:Init()
		local player = FakeProfileStore.newPlayer(1)
		DataServerService:LoadProfileAsync(player)

		CurrencyServerService:Add(player, 50)
		DataServerService:ReleaseProfile(player)

		expect(store.Saved.Player_1.Cash).toBe(50)
	end)
end)
