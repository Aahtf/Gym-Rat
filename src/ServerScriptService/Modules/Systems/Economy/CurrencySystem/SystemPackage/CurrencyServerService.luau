--!strict

const CurrencySharedService = require("./CurrencySharedService")

export type BalanceAccess = {
	-- nil while the player's saved data isn't loaded
	Get: (player: Player) -> number?,
	Set: (player: Player, amount: number) -> (),
}

local access: BalanceAccess? = nil
-- Leaderstat values of players TrackPlayer was called for
local leaderstats: { [Player]: IntValue } = {}

local Module = setmetatable({}, CurrencySharedService)

--[[
	Sets where balances live. A mediator points this at saved data; specs
	pass a fake.
]]
function Module:SetBalanceAccess(newAccess: BalanceAccess)
	access = newAccess
end

function Module:GetBalance(player: Player): number?
	assert(access, "CurrencyServerService needs SetBalanceAccess first")
	return access.Get(player)
end

local function isValidAmount(amount: number): boolean
	-- amount ~= amount catches NaN, which passes every range check
	return amount == amount and amount >= 0 and amount < math.huge
end

local function show(player: Player, balance: number)
	const leaderstat = leaderstats[player]
	if not leaderstat then
		return
	end
	leaderstat.Value = math.floor(balance)
	player:SetAttribute(Module:GetCurrencyName(), balance)
end

local function findOrCreate(parent: Instance, className: string, name: string): Instance
	const existing = parent:FindFirstChild(name)
	if existing then
		return existing
	end
	const instance = Instance.new(className)
	instance.Name = name
	instance.Parent = parent
	return instance
end

local function setBalance(player: Player, amount: number)
	assert(access, "CurrencyServerService needs SetBalanceAccess first")
	access.Set(player, amount)
	show(player, amount)
end

--[[
	Adds cash. Returns false, changing nothing, for a negative or broken amount
	or a player whose data isn't loaded.
]]
function Module:Add(player: Player, amount: number): boolean
	const balance = Module:GetBalance(player)
	if not balance or not isValidAmount(amount) then
		return false
	end

	setBalance(player, balance + amount)
	return true
end

--[[
	Takes price from the balance when the player can afford it. Returns false,
	changing nothing, when they can't, for a broken price, or before their data
	loads.
]]
function Module:TrySpend(player: Player, price: number): boolean
	const balance = Module:GetBalance(player)
	if not balance or not isValidAmount(price) or price > balance then
		return false
	end

	setBalance(player, balance - price)
	return true
end

--[[
	Sets the balance outright, for admin tools. Returns false, changing
	nothing, for a negative or broken amount or before the player's data loads.
]]
function Module:SetBalance(player: Player, amount: number): boolean
	if not Module:GetBalance(player) or not isValidAmount(amount) then
		return false
	end

	setBalance(player, amount)
	return true
end

--[[
	Shows the player's balance in the leaderboard and to their client, and
	keeps it current. Call it once their data loads, and again after their
	data is replaced.
]]
function Module:TrackPlayer(player: Player)
	const balance = Module:GetBalance(player)
	if not balance then
		return
	end

	-- Another system may have made the folder already.
	const folder = findOrCreate(player, "Folder", "leaderstats")
	leaderstats[player] = findOrCreate(folder, "IntValue", Module:GetCurrencyName()) :: IntValue
	show(player, balance)
end

--[[
	Shows the current balance again after the player's data was replaced
	outside this module, such as by a data reset.
]]
function Module:RefreshPlayer(player: Player)
	const balance = Module:GetBalance(player)
	if balance then
		show(player, balance)
	end
end

--[[
	Forgets a player who left, so their leaderstat isn't kept in memory.
]]
function Module:UntrackPlayer(player: Player)
	leaderstats[player] = nil
end

return Module
