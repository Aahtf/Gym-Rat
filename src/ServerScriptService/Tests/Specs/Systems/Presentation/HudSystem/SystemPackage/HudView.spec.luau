--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const HudView = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/HudSystem/SystemPackage/HudView"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

type Overrides = {
	IsInRivalGym: boolean?,
	IsAdmin: boolean?,
}

local function buildHud(overrides: Overrides): (Frame, () -> ())
	local destroy, hud = Vide.root(function()
		return HudView({
			Cash = 1250,
			CashChange = nil,
			CashChangeSide = "Right",
			Phase = "Day",
			SecondsLeft = 150,
			BagCount = 3,
			BagCapacity = 5,
			BagBottomOffset = 24,
			IsInRivalGym = overrides.IsInRivalGym == true,
			Noise = 0.4,
			Suspicion = 0.2,
			IsAdmin = overrides.IsAdmin == true,
			AdminActivated = function() end,
			Toast = nil,
			ToastActivated = function() end,
			ReducedMotion = false,
		})
	end)
	return hud, destroy
end

describe("HudView", function()
	it.each({
		{ case = "hidden outside a rival gym", isInRivalGym = false, expected = false },
		{ case = "shown inside a rival gym", isInRivalGym = true, expected = true },
	})("stealth meters are $case", function(row)
		local hud, destroy = buildHud({ IsInRivalGym = row.isInRivalGym })

		local hasMeters = hud:FindFirstChild("StealthMeters", true) ~= nil

		destroy()
		expect(hasMeters).toBe(row.expected)
	end)

	it.each({
		{ case = "hidden from other players", isAdmin = false, expected = false },
		{ case = "shown to admins", isAdmin = true, expected = true },
	})("the admin button is $case", function(row)
		local hud, destroy = buildHud({ IsAdmin = row.isAdmin })

		local hasButton = hud:FindFirstChild("AdminButton", true) ~= nil

		destroy()
		expect(hasButton).toBe(row.expected)
	end)
end)
