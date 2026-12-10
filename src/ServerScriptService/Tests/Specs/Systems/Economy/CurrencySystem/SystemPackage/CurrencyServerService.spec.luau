--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CurrencyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CurrencySystem/SystemPackage/CurrencyServerService"
)

-- Balances the fake access holds; a player missing here hasn't loaded.
local balances: { [any]: number? } = {}

local function newPlayer(balance: number?): any
	local player = { Name = "Lifter" }
	balances[player] = balance
	return player
end

describe("CurrencyServerService", function()
	beforeEach(function()
		balances = {}
		CurrencyServerService:SetBalanceAccess({
			Get = function(player)
				return balances[player]
			end,
			Set = function(player, amount)
				balances[player] = amount
			end,
		})
	end)

	it.each({
		{ case = "adds a positive amount", amount = 50, expected = 150 },
		{ case = "ignores a negative amount", amount = -50, expected = 100 },
		{ case = "ignores NaN", amount = 0 / 0, expected = 100 },
	})("Add $case", function(row)
		local player = newPlayer(100)

		CurrencyServerService:Add(player, row.amount)

		expect(CurrencyServerService:GetBalance(player)).toBe(row.expected)
	end)

	it.each({
		{
			case = "spends what the player can afford",
			price = 60,
			expected = { IsSpent = true, Balance = 40 },
		},
		{
			case = "refuses what the player can't afford",
			price = 160,
			expected = { IsSpent = false, Balance = 100 },
		},
	})("TrySpend $case", function(row)
		local player = newPlayer(100)

		local isSpent = CurrencyServerService:TrySpend(player, row.price)

		expect({ IsSpent = isSpent, Balance = CurrencyServerService:GetBalance(player) }).toEqual(
			row.expected
		)
	end)

	it("changes nothing before a player's data loads", function()
		local player = newPlayer(nil)
		local methods: { [string]: () -> boolean } = {
			Add = function()
				return CurrencyServerService:Add(player, 50)
			end,
			TrySpend = function()
				return CurrencyServerService:TrySpend(player, 0)
			end,
			SetBalance = function()
				return CurrencyServerService:SetBalance(player, 50)
			end,
		}

		local changed = {}
		for name, run in methods do
			if run() or balances[player] ~= nil then
				table.insert(changed, name)
			end
		end

		expect(changed).toEqual({})
	end)

	it("keeps the leaderstat and the client's copy on the balance", function()
		-- A Folder stands in for the Player, since leaderstats parent to it.
		local player = Instance.new("Folder")
		balances[player] = 100
		CurrencyServerService:SetCurrencyName("Cash")
		CurrencyServerService:TrackPlayer(player :: any)

		CurrencyServerService:Add(player :: any, 50)

		local leaderstat = player:FindFirstChild("leaderstats")
			and (player :: any).leaderstats:FindFirstChild("Cash")
		local shown = { leaderstat and leaderstat.Value, player:GetAttribute("Cash") }
		player:Destroy()
		expect(shown).toEqual({ 150, 150 })
	end)
end)
