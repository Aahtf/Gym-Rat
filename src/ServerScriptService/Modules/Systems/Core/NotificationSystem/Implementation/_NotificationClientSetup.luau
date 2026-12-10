--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const NotificationClientService = require("../SystemPackage/NotificationClientService")
const NotificationTypes = require("../SystemPackage/NotificationTypes")

local Module = {}

local function onNotified(kind: unknown, message: unknown)
	const validKind: NotificationTypes.Kind? = NotificationTypes.toKind(kind)
	if not validKind or typeof(message) ~= "string" or message == "" then
		return
	end
	NotificationClientService:Notify(validKind, message)
end

function Module:Start()
	task.spawn(function()
		const remote = ReplicatedStorage:WaitForChild("NotificationRemote") :: RemoteEvent
		remote.OnClientEvent:Connect(onNotified)
	end)
end

return Module
