--!strict

const DataServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataServerService"
)
const PlotServerService = require("../SystemPackage/PlotServerService")

local Module = {}

local function getGymName(player: Player): string?
	const data = DataServerService:GetData(player)
	return if data then data.GymName else nil
end

local function setGymName(player: Player, name: string)
	const data = DataServerService:GetData(player)
	if data then
		data.GymName = name
	end
end

function Module:Init()
	PlotServerService:SetNameAccess({ Get = getGymName, Set = setGymName })
end

function Module:Start()
	-- A plot is built as the player joins, before their saved name loads.
	DataServerService:OnProfileLoaded(function(player)
		PlotServerService:RefreshSign(player)
	end)
end

return Module
