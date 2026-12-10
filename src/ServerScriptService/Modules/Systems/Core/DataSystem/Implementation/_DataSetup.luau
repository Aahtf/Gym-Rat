--!strict

const ProfileStore = require("@game/ServerScriptService/ServerPackages/ProfileStore")

const DataServerService = require("../SystemPackage/DataServerService")
const ProfileTemplate = require("./ProfileTemplate")

const STORE_NAME = "PlayerData"

local Module = {}

function Module:Init()
	DataServerService:SetStore(ProfileStore.New(STORE_NAME, ProfileTemplate))
end

return Module
