--!strict

const CurrencySharedService = require("../SystemPackage/CurrencySharedService")

local Module = {}

function Module:Init()
	CurrencySharedService:SetCurrencyName("Cash")
end

return Module
