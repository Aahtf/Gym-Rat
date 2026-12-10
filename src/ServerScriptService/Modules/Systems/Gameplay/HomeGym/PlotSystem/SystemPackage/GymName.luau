--!strict

-- Fits on the garage sign at a readable size.
const MAX_LENGTH = 20

local Module = {}

Module.MAX_LENGTH = MAX_LENGTH

local function trim(text: string): string
	return string.match(text, "^%s*(.-)%s*$") or ""
end

--[[
	Counts the characters of a typed name the way validate does, ignoring
	surrounding spaces. Nil for text that isn't valid UTF-8.
]]
function Module.length(text: string): number?
	return utf8.len(trim(text))
end

--[[
	Checks a name a player typed for their gym. Returns true and the name with
	surrounding spaces trimmed, or false and the reason to show them. The name
	still needs Roblox's text filter before anyone else sees it.
]]
function Module.validate(text: string): (boolean, string)
	const name = trim(text)
	const length = utf8.len(name)
	if name == "" or not length then
		return false, "Type a name for your gym."
	elseif length > MAX_LENGTH then
		return false, `Keep it to {MAX_LENGTH} characters.`
	end
	return true, name
end

return Module
