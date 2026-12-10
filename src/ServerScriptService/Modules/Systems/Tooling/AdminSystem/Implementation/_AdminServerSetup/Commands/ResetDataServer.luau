--!strict

const AdminServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/AdminSystem/SystemPackage/AdminServerService"
)

return function(context: any, target: Player, confirmation: string?): string
	return AdminServerService:ResetData(context.Executor, target, confirmation)
end
