--!strict

const HudClientService = require("../SystemPackage/HudClientService")
const NotificationClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NotificationSystem/SystemPackage/NotificationClientService"
)

local Module = {}

function Module:Start()
	HudClientService:SetToast(NotificationClientService.current, function()
		NotificationClientService:Dismiss()
	end)
end

return Module
