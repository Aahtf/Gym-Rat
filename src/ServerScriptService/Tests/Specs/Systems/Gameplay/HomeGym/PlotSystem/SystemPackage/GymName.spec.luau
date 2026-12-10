--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const GymName = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/HomeGym/PlotSystem/SystemPackage/GymName"
)

type ValidateRow = {
	case: string,
	text: string,
	expected: { IsValid: boolean, Name: string? },
}

const VALIDATE_ROWS: { ValidateRow } = {
	{
		case = "trims spaces around the name",
		text = "  Iron Paradise  ",
		expected = { IsValid = true, Name = "Iron Paradise" },
	},
	{ case = "refuses a blank name", text = "   ", expected = { IsValid = false } },
	{
		case = "accepts 20 characters",
		text = string.rep("a", 20),
		expected = { IsValid = true, Name = string.rep("a", 20) },
	},
	{ case = "refuses 21 characters", text = string.rep("a", 21), expected = { IsValid = false } },
}

describe("GymName", function()
	it.each(VALIDATE_ROWS)("validate $case", function(row)
		local isValid, result = GymName.validate(row.text)

		expect({ IsValid = isValid, Name = if isValid then result else nil }).toEqual(row.expected)
	end)
end)
