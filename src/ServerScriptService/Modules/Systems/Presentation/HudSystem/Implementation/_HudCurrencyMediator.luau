--!strict

const CurrencyClientService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CurrencySystem/SystemPackage/CurrencyClientService"
)
const HudClientService = require("../SystemPackage/HudClientService")

local Module = {}

function Module:Start()
	CurrencyClientService:OnBalanceChanged(function(balance)
		HudClientService:SetCash(balance)
	end)
end

return Module
