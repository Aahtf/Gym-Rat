--!strict

export type OwnedItem = {
	ItemId: string,
	-- 0 is clean, 100 is freshly stolen
	Heat: number,
	-- nil while the item is in storage
	Placed: { X: number, Z: number, Rotation: number }?,
}

export type ProfileData = {
	Cash: number,
	-- Shown on the garage sign; "" until the player picks one, which shows
	-- "<DisplayName>'s Gym"
	GymName: string,
	-- 1 is the garage
	BuildingTier: number,
	-- Keyed by a unique id per item, since each stolen item carries its own heat
	Items: { [string]: OwnedItem },
}

--[[
	The data every new player starts with. DataSystem fills any key missing
	from a saved profile with its value here, so a field added later reaches
	old saves too.
]]
local Module: ProfileData = {
	Cash = 0,
	GymName = "",
	BuildingTier = 1,
	Items = {},
}

return Module
