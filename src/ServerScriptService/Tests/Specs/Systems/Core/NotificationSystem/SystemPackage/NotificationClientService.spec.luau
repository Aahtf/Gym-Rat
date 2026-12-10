--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

local NotificationClientService: any

local function currentText(): string?
	local toast = NotificationClientService.current()
	return toast and toast.Text
end

describe("NotificationClientService", function()
	beforeEach(function()
		jest.useFakeTimers()
		jest.resetModules()
		-- Fresh each test, so no queue or timer carries over.
		NotificationClientService = require(
			"@game/ServerScriptService/Modules/Systems/Core/NotificationSystem/SystemPackage/NotificationClientService"
		)
	end)

	afterEach(function()
		jest.useRealTimers()
	end)

	it("shows toasts one at a time, the next once the first ends", function()
		NotificationClientService:Notify("Good", "Gym unlocked")
		NotificationClientService:Notify("Info", "Night has fallen")
		local first = currentText()

		jest.advanceTimersByTime(6000)

		expect({ first, currentText() }).toEqual({ "Gym unlocked", "Night has fallen" })
	end)

	it("merges a repeat into a count and restarts its timer", function()
		NotificationClientService:Notify("Warning", "Bag full")
		jest.advanceTimersByTime(4000)
		NotificationClientService:Notify("Warning", "Bag full")
		NotificationClientService:Notify("Warning", "Bag full")

		jest.advanceTimersByTime(4000)

		expect(currentText()).toBe("Bag full ×3")
	end)

	it.each({
		-- Reading time is about 3.5 words a second plus 1, never under 6.
		{ case = "a short message, 6 seconds", message = "Bag full", seconds = 6 },
		{
			case = "a 35-word message, 11 seconds",
			message = string.rep("word ", 34) .. "word",
			seconds = 11,
		},
	})("keeps $case on screen", function(row)
		NotificationClientService:Notify("Info", row.message)

		jest.advanceTimersByTime(row.seconds * 1000 - 100)
		local isUpBefore = NotificationClientService.current() ~= nil
		jest.advanceTimersByTime(200)
		local isUpAfter = NotificationClientService.current() ~= nil

		expect({ isUpBefore, isUpAfter }).toEqual({ true, false })
	end)

	it("closes a tapped toast and shows the next one", function()
		NotificationClientService:Notify("Good", "Gym unlocked")
		NotificationClientService:Notify("Info", "Night has fallen")

		NotificationClientService:Dismiss()

		expect(currentText()).toBe("Night has fallen")
	end)
end)
