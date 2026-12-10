--!strict

const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const RunService = game:GetService("RunService")

const AdminSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/AdminSystem/SystemPackage/AdminSharedService"
)
const HudClientService = require("../SystemPackage/HudClientService")

-- CmdrClient appears in ReplicatedStorage only once Cmdr's server library
-- runs, so the analyzer can't resolve a require of it.
const requireAtRuntime: (ModuleScript) -> any = require

local Module = {}

local function toggleConsole()
	const CmdrClient =
		requireAtRuntime(ReplicatedStorage:WaitForChild("CmdrClient") :: ModuleScript)
	CmdrClient:Toggle()
end

function Module:Start()
	const isAdmin =
		AdminSharedService:CanRunCommands(Players.LocalPlayer.UserId, RunService:IsStudio())
	HudClientService:SetAdminButton(isAdmin, toggleConsole)
end

return Module
