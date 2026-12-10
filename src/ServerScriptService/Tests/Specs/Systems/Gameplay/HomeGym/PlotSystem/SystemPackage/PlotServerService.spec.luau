--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const PlotServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/HomeGym/PlotSystem/SystemPackage/PlotServerService"
)

const FIRST_SLOT = CFrame.new(0, 0, 0)
const SECOND_SLOT = CFrame.new(3000, 0, 0)

-- Unparented, so plots built here never reach the place.
local container: Folder
-- Saved gym names the fake access holds; "" means none chosen yet.
local savedNames: { [any]: string } = {}
local nextUserId = 1

local function newTemplate(): Model
	local template = Instance.new("Model")
	local ground = Instance.new("Part")
	ground.Name = "Ground"
	ground.Parent = template
	local sign = Instance.new("TextLabel")
	sign.Name = "GymNameLabel"
	sign.Parent = template
	return template
end

local function newPlayer(): any
	local player = { UserId = nextUserId, Name = `Player{nextUserId}`, DisplayName = "Lifter" }
	nextUserId += 1
	return player
end

describe("PlotServerService", function()
	beforeEach(function()
		container = Instance.new("Folder")
		PlotServerService:SetContainer(container)
		PlotServerService:SetTemplate(newTemplate())
		PlotServerService:SetSlots({ FIRST_SLOT, SECOND_SLOT })
		savedNames = {}
		PlotServerService:SetNameAccess({
			Get = function(player)
				return savedNames[player]
			end,
			Set = function(player, name)
				savedNames[player] = name
			end,
		})
		-- Stands in for Roblox's text filter, which can't run in a spec.
		PlotServerService:SetTextFilter(function(text)
			return (string.gsub(text, "bad", "###"))
		end)
	end)

	afterEach(function()
		container:Destroy()
	end)

	it("gives each player their own plot", function()
		local first = newPlayer()
		local second = newPlayer()

		local firstPlot = PlotServerService:AssignPlot(first)
		local secondPlot = PlotServerService:AssignPlot(second)

		local positions = {
			firstPlot and firstPlot:GetPivot().Position,
			secondPlot and secondPlot:GetPivot().Position,
		}
		PlotServerService:ReleasePlot(first)
		PlotServerService:ReleasePlot(second)
		expect(positions).toEqual({ FIRST_SLOT.Position, SECOND_SLOT.Position })
	end)

	it("gives a plot freed by a leaving owner to the next player", function()
		PlotServerService:SetSlots({ FIRST_SLOT })
		local leaving = newPlayer()
		local joining = newPlayer()
		PlotServerService:AssignPlot(leaving)

		PlotServerService:ReleasePlot(leaving)
		local plot = PlotServerService:AssignPlot(joining)

		local position = plot and plot:GetPivot().Position
		PlotServerService:ReleasePlot(joining)
		expect(position).toEqual(FIRST_SLOT.Position)
	end)

	const signRows: { { case: string, rename: string?, expected: string } } = {
		{ case = "the owner's name until they rename it", rename = nil, expected = "Lifter's Gym" },
		{ case = "the filtered name once renamed", rename = "bad gym", expected = "### gym" },
	}
	it.each(signRows)("the sign shows $case", function(row)
		local player = newPlayer()
		savedNames[player] = ""
		local plot = PlotServerService:AssignPlot(player)
		if row.rename then
			PlotServerService:RenameGymAsync(player, row.rename)
		end

		local label = plot and plot:FindFirstChild("GymNameLabel", true) :: TextLabel?
		local shown = label and label.Text
		PlotServerService:ReleasePlot(player)
		expect(shown).toBe(row.expected)
	end)

	it("refuses a rename request that isn't text", function()
		local player = newPlayer()
		savedNames[player] = "Iron Paradise"

		local isRenamed = PlotServerService:RenameGymAsync(player, 42)

		expect({ IsRenamed = isRenamed, Name = savedNames[player] }).toEqual({
			IsRenamed = false,
			Name = "Iron Paradise",
		})
	end)
end)
