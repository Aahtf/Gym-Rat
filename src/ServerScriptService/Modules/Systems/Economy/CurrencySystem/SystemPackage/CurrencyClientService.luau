--!strict

const Players = game:GetService("Players")

const CurrencySharedService = require("./CurrencySharedService")

local Module = setmetatable({}, CurrencySharedService)

--[[
	The local player's balance, or nil until the server has sent it.
]]
function Module:GetBalance(): number?
	const balance = Players.LocalPlayer:GetAttribute(Module:GetCurrencyName())
	return if typeof(balance) == "number" then balance else nil
end

--[[
	Calls listener with the balance now, if the server has sent it, and after
	every change.
]]
function Module:OnBalanceChanged(listener: (balance: number) -> ()): RBXScriptConnection
	local function notify()
		const balance = Module:GetBalance()
		if balance then
			listener(balance)
		end
	end

	notify()
	return Players.LocalPlayer:GetAttributeChangedSignal(Module:GetCurrencyName()):Connect(notify)
end

return Module
