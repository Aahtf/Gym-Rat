--!strict

local currencyName = "Cash"

local Module = {}
Module.__index = Module

--[[
	Names the leaderstat and the Player attribute the client reads the balance
	from. A setup calls it on both sides, so they agree.
]]
function Module:SetCurrencyName(name: string)
	assert(name ~= "", "The currency name can't be empty")
	currencyName = name
end

function Module:GetCurrencyName(): string
	return currencyName
end

return Module
