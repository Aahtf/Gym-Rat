--!strict

export type Kind = "Good" | "Warning" | "Info"

export type Toast = {
	-- New for each toast, so the screen can tell a new toast from a merged one.
	Id: number,
	Kind: Kind,
	-- The message with its repeat count, such as "Bag full ×3".
	Text: string,
}

-- Keep in sync with the Kind type.
const KINDS_BY_LOWER_NAME: { [string]: Kind? } = {
	good = "Good",
	warning = "Warning",
	info = "Info",
}

local Module = {}

--[[
	Turns a string from a remote or a command into a Kind, ignoring case.
	Returns nil for anything else.
]]
function Module.toKind(value: unknown): Kind?
	if typeof(value) ~= "string" then
		return nil
	end
	return KINDS_BY_LOWER_NAME[string.lower(value)]
end

return Module
