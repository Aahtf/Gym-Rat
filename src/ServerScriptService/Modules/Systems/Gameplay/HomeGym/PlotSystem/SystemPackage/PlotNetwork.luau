--!strict

local Module = {}

-- A RemoteFunction in ReplicatedStorage: the client sends the typed name, and
-- the server returns whether it saved and the saved name or the reason.
Module.RENAME_GYM_REMOTE = "RenameGymRemote"

return Module
