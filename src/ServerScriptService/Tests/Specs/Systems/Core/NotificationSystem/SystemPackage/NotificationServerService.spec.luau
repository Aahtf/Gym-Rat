--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const NotificationServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NotificationSystem/SystemPackage/NotificationServerService"
)

describe("NotificationServerService", function()
	it("sends a toast only to the player it names", function()
		local sent: { { any } } = {}
		const fakeRemote = {
			FireClient = function(_self, player, kind, message)
				table.insert(sent, { player, kind, message })
			end,
		}
		NotificationServerService:SetRemote(fakeRemote :: any)
		const lifter = { Name = "Lifter", UserId = 1 }

		NotificationServerService:NotifyPlayer(lifter :: any, "Warning", "Bag full")

		expect(sent).toEqual({ { lifter :: any, "Warning", "Bag full" } })
	end)
end)
