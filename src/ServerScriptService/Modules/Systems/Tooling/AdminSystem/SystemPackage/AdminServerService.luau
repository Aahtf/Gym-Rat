--!strict

const AdminSharedService = require("./AdminSharedService")
const CurrencyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CurrencySystem/SystemPackage/CurrencyServerService"
)
const DataServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataServerService"
)
const NotificationServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NotificationSystem/SystemPackage/NotificationServerService"
)
const NotificationTypes = require(
	"@game/ServerScriptService/Modules/Systems/Core/NotificationSystem/SystemPackage/NotificationTypes"
)

const CONFIRMATION = "confirm"

local logOutput: (message: string) -> () = print

local Module = setmetatable({}, AdminSharedService)

local function logCommand(executor: Player, command: string, target: Player, detail: string)
	logOutput(
		`[Admin] {executor.Name} ({executor.UserId}) ran {command} on {target.Name} ({target.UserId}): {detail}`
	)
end

function Module:SetLogOutput(output: (message: string) -> ())
	logOutput = output
end

--[[
	A negative amount takes cash away, never below 0. Returns the reply shown
	in the admin's console.
]]
function Module:GiveCash(executor: Player, target: Player, amount: number): string
	logCommand(executor, "givecash", target, tostring(amount))
	const balance = CurrencyServerService:GetBalance(target)
	if not balance then
		return `{target.Name}'s data hasn't loaded`
	end

	const newBalance = math.max(0, balance + amount)
	CurrencyServerService:SetBalance(target, newBalance)
	return `{target.Name} now has {newBalance} cash`
end

--[[
	Cmdr's argument type keeps amount at 0 or more.
]]
function Module:SetCash(executor: Player, target: Player, amount: number): string
	logCommand(executor, "setcash", target, tostring(amount))
	if not CurrencyServerService:SetBalance(target, amount) then
		return `{target.Name}'s data hasn't loaded`
	end

	return `{target.Name} now has {amount} cash`
end

--[[
	Changes nothing unless confirmation is exactly "confirm", so a slip of the
	keyboard can't wipe a profile.
]]
function Module:ResetData(executor: Player, target: Player, confirmation: string?): string
	logCommand(executor, "resetdata", target, confirmation or "")
	if confirmation ~= CONFIRMATION then
		return `Nothing changed. Type "resetdata {target.Name} {CONFIRMATION}" to reset.`
	end

	if not DataServerService:ResetProfile(target) then
		return `{target.Name}'s data hasn't loaded`
	end
	CurrencyServerService:RefreshPlayer(target)

	return `{target.Name}'s data is back to the start`
end

--[[
	Shows a toast on the target's screen. kind is good, warning, or info in
	any case; anything else sends nothing.
]]
function Module:Notify(executor: Player, target: Player, kind: string, message: string): string
	logCommand(executor, "notify", target, `{kind} "{message}"`)
	const validKind: NotificationTypes.Kind? = NotificationTypes.toKind(kind)
	if not validKind then
		return `"{kind}" isn't a kind. Use good, warning, or info.`
	end

	NotificationServerService:NotifyPlayer(target, validKind, message)
	return `Sent {target.Name} a {string.lower(validKind)} toast`
end

return Module
