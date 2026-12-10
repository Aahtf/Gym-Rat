--!strict

const AdminSharedService = require("../SystemPackage/AdminSharedService")

const ADMIN_USER_IDS = {
	2729310463, -- thefiredragon2134
}

local Module = {}

function Module:Init()
	AdminSharedService:SetAdminUserIds(ADMIN_USER_IDS)
end

return Module
