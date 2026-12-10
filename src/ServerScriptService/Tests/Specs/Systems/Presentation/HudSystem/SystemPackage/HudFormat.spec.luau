--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const HudFormat = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/HudSystem/SystemPackage/HudFormat"
)

describe("HudFormat", function()
	it.each({
		{ case = "nothing", amount = 0, expected = "$0" },
		{ case = "the most written out", amount = 99_999, expected = "$99,999" },
		{ case = "the first shortened", amount = 100_000, expected = "$100K" },
		{ case = "a million rounded down", amount = 1_299_999, expected = "$1.2M" },
		{ case = "billions", amount = 3_400_000_000, expected = "$3.4B" },
	})("writes cash for the HUD: $case", function(row)
		local text = HudFormat.formatCash(row.amount)

		expect(text).toBe(row.expected)
	end)

	it.each({
		{ case = "a gain", amount = 50, expected = "+$50" },
		{ case = "a loss", amount = -1_250, expected = "-$1,250" },
		{ case = "a shortened gain", amount = 1_299_999, expected = "+$1.2M" },
	})("writes a cash change: $case", function(row)
		local text = HudFormat.formatCashChange(row.amount)

		expect(text).toBe(row.expected)
	end)

	it.each({
		{ case = "by day", phase = "Day", secondsLeft = 150, expected = "Night in 2:30" },
		{ case = "by night", phase = "Night", secondsLeft = 70, expected = "Day in 1:10" },
		{ case = "single seconds", phase = "Day", secondsLeft = 5, expected = "Night in 0:05" },
	})("counts down to the next phase: $case", function(row)
		local text = HudFormat.formatCountdown(row.phase :: HudFormat.Phase, row.secondsLeft)

		expect(text).toBe(row.expected)
	end)

	it.each({
		{ case = "with room", count = 3, capacity = 5, expected = "3/5" },
		{ case = "full", count = 5, capacity = 5, expected = "5/5 FULL" },
	})("shows the bag count: $case", function(row)
		local text = HudFormat.formatBag(row.count, row.capacity)

		expect(text).toBe(row.expected)
	end)
end)
