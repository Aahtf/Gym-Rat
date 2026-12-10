--!strict

const NotificationTypes = require("./NotificationTypes")

type Kind = NotificationTypes.Kind

local remote: RemoteEvent? = nil

local Module = {}

--[[
	A setup creates the remote and hands it over, so this module creates no
	instances when a spec or story requires it.
]]
function Module:SetRemote(newRemote: RemoteEvent)
	remote = newRemote
end

function Module:NotifyPlayer(player: Player, kind: Kind, message: string)
	assert(remote, "NotificationServerService has no remote yet")
	remote:FireClient(player, kind, message)
end

return Module
