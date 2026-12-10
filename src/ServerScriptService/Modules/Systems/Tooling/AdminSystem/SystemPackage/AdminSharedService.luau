--!strict

local adminUserIds: { [number]: boolean? } = {}

local Module = {}
Module.__index = Module

function Module:SetAdminUserIds(userIds: { number })
	adminUserIds = {}
	for _, userId in userIds do
		adminUserIds[userId] = true
	end
end

--[[
	Anyone may run commands in a Studio playtest, so testing needs no setup.
]]
function Module:CanRunCommands(userId: number, isStudio: boolean): boolean
	return isStudio or adminUserIds[userId] == true
end

return Module
