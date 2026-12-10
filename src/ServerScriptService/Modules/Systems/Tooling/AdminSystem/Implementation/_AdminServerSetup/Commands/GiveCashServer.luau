--!strict

const AdminServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/AdminSystem/SystemPackage/AdminServerService"
)

return function(context: any, target: Player, amount: number): string
	return AdminServerService:GiveCash(context.Executor, target, amount)
end
