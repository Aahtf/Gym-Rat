--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const NotificationServerService = require("../SystemPackage/NotificationServerService")

local Module = {}

function Module:Init()
	const remote = Instance.new("RemoteEvent")
	remote.Name = "NotificationRemote"
	remote.Parent = ReplicatedStorage
	NotificationServerService:SetRemote(remote)
end

return Module
