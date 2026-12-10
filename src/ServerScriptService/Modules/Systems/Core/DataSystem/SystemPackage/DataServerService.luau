--!strict

const Players = game:GetService("Players")

const ProfileTemplate = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/Implementation/ProfileTemplate"
)

const LOAD_FAILED_MESSAGE = "Your saved data couldn't load. Please rejoin."
const SESSION_LOST_MESSAGE = "Your data was opened on another server. Please rejoin."

type ProfileData = ProfileTemplate.ProfileData

export type Session = {
	Data: any,
	EndSession: (self: any) -> (),
	AddUserId: (self: any, userId: number) -> (),
	OnSessionEnd: { Connect: (self: any, listener: () -> ()) -> any },
}

-- Matches ProfileStore and the specs' fake, whose session types differ in fields
-- this module never reads; LoadProfileAsync narrows the result to Session.
export type Store = {
	StartSessionAsync: (self: any, profileKey: string, params: any) -> any,
}

local Module = {}

local store: Store? = nil
local sessions: { [Player]: Session } = {}
local profileLoadedListeners: { (player: Player) -> () } = {}

local function deepCopy<T>(value: T): T
	if typeof(value) ~= "table" then
		return value
	end
	local copy = {}
	for key, inner in value :: any do
		copy[key] = deepCopy(inner)
	end
	return copy :: any
end

-- Fills keys missing from saved data with the template's values, so fields added
-- after a player's last save still reach them.
local function reconcile(data: { [any]: any }, template: { [any]: any })
	for key, templateValue in template do
		local value = data[key]
		if value == nil then
			data[key] = deepCopy(templateValue)
		elseif typeof(value) == "table" and typeof(templateValue) == "table" then
			reconcile(value, templateValue)
		end
	end
end

local function profileKeyFor(player: Player): string
	return `Player_{player.UserId}`
end

--[[
	Sets the store profiles load from. A setup passes ProfileStore here; specs
	pass a fake.
]]
function Module:SetStore(newStore: Store)
	store = newStore
end

--[[
	Starts the player's session and keeps it until ReleaseProfile.
]]
function Module:LoadProfileAsync(player: Player)
	assert(store, "DataServerService needs SetStore before loading profiles")
	local session: Session? = store:StartSessionAsync(profileKeyFor(player), {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})
	if not session then
		-- Playing on without a profile would lose or duplicate whatever they earn
		player:Kick(LOAD_FAILED_MESSAGE)
		return
	end
	if player.Parent ~= Players then
		session:EndSession()
		return
	end

	-- Lets Roblox's data deletion requests find this player's save
	session:AddUserId(player.UserId)
	reconcile(session.Data, ProfileTemplate)
	sessions[player] = session
	for _, listener in profileLoadedListeners do
		task.spawn(listener, player)
	end

	session.OnSessionEnd:Connect(function()
		-- Ending outside ReleaseProfile means another server took the session
		if sessions[player] == session then
			sessions[player] = nil
			player:Kick(SESSION_LOST_MESSAGE)
		end
	end)
end

--[[
	Calls listener with each player whose profile loads, starting with those
	already loaded, so it doesn't matter which runs first.
]]
function Module:OnProfileLoaded(listener: (player: Player) -> ())
	table.insert(profileLoadedListeners, listener)
	for player in sessions do
		task.spawn(listener, player)
	end
end

--[[
	Returns the player's live profile data, or nil while their profile isn't
	loaded. Changes to the returned table are saved.
]]
function Module:GetData(player: Player): ProfileData?
	local session = sessions[player]
	return if session then session.Data else nil
end

--[[
	Replaces the player's profile with the starting profile. Returns false when
	their profile isn't loaded.
]]
function Module:ResetProfile(player: Player): boolean
	local session = sessions[player]
	if not session then
		return false
	end

	session.Data = deepCopy(ProfileTemplate)
	return true
end

--[[
	Saves the player's profile and ends its session, so the next server they
	join can load it.
]]
function Module:ReleaseProfile(player: Player)
	local session = sessions[player]
	if not session then
		return
	end
	sessions[player] = nil
	session:EndSession()
end

function Module:Start()
	Players.PlayerAdded:Connect(function(player)
		self:LoadProfileAsync(player)
	end)
	-- Players who joined before Start ran missed PlayerAdded
	for _, player in Players:GetPlayers() do
		task.spawn(self.LoadProfileAsync, self, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		self:ReleaseProfile(player)
	end)
end

return Module
