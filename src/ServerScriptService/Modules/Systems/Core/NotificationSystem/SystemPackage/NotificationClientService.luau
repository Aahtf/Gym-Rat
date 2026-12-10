--!strict

const NotificationTypes = require("./NotificationTypes")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const source = Vide.source

type Kind = NotificationTypes.Kind
type Toast = NotificationTypes.Toast

type Entry = {
	Kind: Kind,
	Message: string,
	Count: number,
}

-- Children read slowly, so a toast stays at least this long.
const MINIMUM_SECONDS = 6
const WORDS_PER_SECOND = 3.5

local currentToast = source(nil :: Toast?)
local showing: Entry? = nil
local waiting: { Entry } = {}
local expiry: thread? = nil
local lastId = 0

local Module = {}

local function textOf(entry: Entry): string
	return if entry.Count > 1 then `{entry.Message} ×{entry.Count}` else entry.Message
end

local function isSame(entry: Entry?, kind: Kind, message: string): boolean
	return entry ~= nil and entry.Kind == kind and entry.Message == message
end

local showNext: () -> ()

local function secondsOnScreen(message: string): number
	local words = 0
	for _ in string.gmatch(message, "%S+") do
		words += 1
	end
	return math.max(MINIMUM_SECONDS, words / WORDS_PER_SECOND + 1)
end

local function startTimer(entry: Entry)
	if expiry then
		task.cancel(expiry)
	end
	expiry = task.delay(secondsOnScreen(entry.Message), function()
		expiry = nil
		showNext()
	end)
end

function showNext()
	showing = table.remove(waiting, 1)
	const entry = showing
	if not entry then
		currentToast(nil)
		return
	end

	lastId += 1
	currentToast({ Id = lastId, Kind = entry.Kind, Text = textOf(entry) })
	startTimer(entry)
end

--[[
	The toast on screen now, or nil. Reading it inside a Vide binding keeps the
	binding up to date.
]]
function Module.current(): Toast?
	return currentToast()
end

--[[
	Shows a toast, or queues it behind the one on screen. The same message
	again adds to a count instead of a new toast.
]]
function Module:Notify(kind: Kind, message: string)
	const entry = showing
	if entry and isSame(entry, kind, message) then
		entry.Count += 1
		const toast = currentToast()
		if toast then
			currentToast({ Id = toast.Id, Kind = toast.Kind, Text = textOf(entry) })
		end
		startTimer(entry)
		return
	end

	for _, queued in waiting do
		if isSame(queued, kind, message) then
			queued.Count += 1
			return
		end
	end

	table.insert(waiting, { Kind = kind, Message = message, Count = 1 })
	if not showing then
		showNext()
	end
end

--[[
	Closes the toast on screen, and shows the next one waiting.
]]
--[[
	Closes the toast on screen early, as when the player taps it.
]]
function Module:Dismiss()
	if expiry then
		task.cancel(expiry)
		expiry = nil
	end
	showNext()
end

return Module
