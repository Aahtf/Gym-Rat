--!strict

const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const RunService = game:GetService("RunService")

const AdminSharedService = require("../SystemPackage/AdminSharedService")

const REFUSAL = "Only admins can run commands."

-- CmdrClient appears in ReplicatedStorage only once Cmdr's server library
-- runs, so the analyzer can't resolve a require of it.
const requireAtRuntime: (ModuleScript) -> any = require

local Module = {}

local function beforeRun(context: any): string?
	if AdminSharedService:CanRunCommands(context.Executor.UserId, RunService:IsStudio()) then
		return nil
	end
	return REFUSAL
end

function Module:Start()
	task.spawn(function()
		const CmdrClient =
			requireAtRuntime(ReplicatedStorage:WaitForChild("CmdrClient") :: ModuleScript)
		const isAdmin =
			AdminSharedService:CanRunCommands(Players.LocalPlayer.UserId, RunService:IsStudio())
		CmdrClient:SetEnabled(isAdmin)
		CmdrClient.Registry:RegisterHook("BeforeRun", beforeRun)
	end)
end

return Module
