--!strict

const Players = game:GetService("Players")

const CurrencyServerService = require("../SystemPackage/CurrencyServerService")
const DataServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataServerService"
)

local Module = {}

local function getCash(player: Player): number?
	const data = DataServerService:GetData(player)
	return if data then data.Cash else nil
end

local function setCash(player: Player, amount: number)
	const data = DataServerService:GetData(player)
	if data then
		data.Cash = amount
	end
end

function Module:Init()
	CurrencyServerService:SetBalanceAccess({ Get = getCash, Set = setCash })
end

function Module:Start()
	DataServerService:OnProfileLoaded(function(player)
		CurrencyServerService:TrackPlayer(player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		CurrencyServerService:UntrackPlayer(player)
	end)
end

return Module
