--!strict

const AdminServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/AdminSystem/SystemPackage/AdminServerService"
)

return function(context: any, target: Player, kind: string, message: string): string
	return AdminServerService:Notify(context.Executor, target, kind, message)
end
