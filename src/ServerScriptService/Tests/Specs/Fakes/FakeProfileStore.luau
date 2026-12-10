--!strict

--[[
	An in-memory stand-in for a ProfileStore created without a template, so a
	key that was never saved starts as an empty table. Saved holds what the
	DataStore would hold; a session saves its data there when it ends.
]]

type Listener = () -> ()

export type FakeSession = {
	Data: { [string]: any },
	UserIds: { number },
	EndSession: (self: FakeSession) -> (),
	AddUserId: (self: FakeSession, userId: number) -> (),
	OnSessionEnd: { Connect: (self: any, listener: Listener) -> () },
}

export type FakeProfileStore = {
	Saved: { [string]: { [string]: any } },
	-- Simulates Roblox's DataStores being down: every session start fails
	IsDown: boolean,
	StartSessionAsync: (self: FakeProfileStore, profileKey: string, params: any) -> FakeSession?,
}

local Module = {}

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

function Module.new(): FakeProfileStore
	local activeSessions: { [string]: FakeSession } = {}

	local store = {} :: FakeProfileStore
	store.Saved = {}
	store.IsDown = false

	function store.StartSessionAsync(
		self: FakeProfileStore,
		profileKey: string,
		params: any
	): FakeSession?
		local isCanceled = params and params.Cancel and params.Cancel()
		if self.IsDown or isCanceled or activeSessions[profileKey] then
			return nil
		end

		local listeners: { Listener } = {}
		local session = {} :: FakeSession
		session.Data = deepCopy(self.Saved[profileKey] or {})
		session.UserIds = {}
		session.OnSessionEnd = {
			Connect = function(_, listener: Listener)
				table.insert(listeners, listener)
			end,
		}

		function session.EndSession(sessionSelf: FakeSession)
			if activeSessions[profileKey] ~= sessionSelf then
				return
			end
			activeSessions[profileKey] = nil
			self.Saved[profileKey] = deepCopy(sessionSelf.Data)
			for _, listener in listeners do
				listener()
			end
		end

		function session.AddUserId(sessionSelf: FakeSession, userId: number)
			table.insert(sessionSelf.UserIds, userId)
		end

		activeSessions[profileKey] = session
		return session
	end

	return store
end

--[[
	A stand-in Player. It is only a table, since specs cannot create Player
	instances; Kicked records the last kick message.
]]
function Module.newPlayer(userId: number): any
	local player = {
		UserId = userId,
		Name = `Player{userId}`,
		Parent = game:GetService("Players"),
		Kicked = nil :: string?,
	}

	function player.Kick(self: any, message: string?)
		self.Kicked = message or ""
	end

	return player
end

return Module
