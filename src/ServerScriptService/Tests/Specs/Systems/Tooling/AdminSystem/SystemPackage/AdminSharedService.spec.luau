--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const AdminSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/AdminSystem/SystemPackage/AdminSharedService"
)

const ADMIN_USER_ID = 100
const OTHER_USER_ID = 200

describe("AdminSharedService", function()
	it.each({
		{
			case = "an admin outside Studio",
			userId = ADMIN_USER_ID,
			isStudio = false,
			expected = true,
		},
		{
			case = "a non-admin outside Studio",
			userId = OTHER_USER_ID,
			isStudio = false,
			expected = false,
		},
		{
			case = "a non-admin in Studio",
			userId = OTHER_USER_ID,
			isStudio = true,
			expected = true,
		},
	})("lets only admins run commands outside Studio: $case", function(row)
		AdminSharedService:SetAdminUserIds({ ADMIN_USER_ID })

		local canRun = AdminSharedService:CanRunCommands(row.userId, row.isStudio)

		expect(canRun).toBe(row.expected)
	end)
end)
