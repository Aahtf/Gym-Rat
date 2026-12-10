--!strict

const RunService = game:GetService("RunService")

const AdminServerService = require("../SystemPackage/AdminServerService")
const Cmdr = require("@game/ServerScriptService/ServerPackages/Cmdr")

const REFUSAL = "Only admins can run commands."

local Module = {}

local function beforeRun(context: any): string?
	if AdminServerService:CanRunCommands(context.Executor.UserId, RunService:IsStudio()) then
		return nil
	end
	return REFUSAL
end

function Module:Init()
	Cmdr.Registry:RegisterHook("BeforeRun", beforeRun)
	Cmdr.Registry:RegisterDefaultCommands({ "Help" })
	Cmdr.Registry:RegisterCommandsIn(script.Commands)
end

return Module
