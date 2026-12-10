--!strict

const SHORTEN_FROM = 100_000

-- Largest first; the first unit not above the amount is used.
const UNITS = {
	{ Size = 1_000_000_000_000, Suffix = "T" },
	{ Size = 1_000_000_000, Suffix = "B" },
	{ Size = 1_000_000, Suffix = "M" },
	{ Size = 1_000, Suffix = "K" },
}

export type Phase = "Day" | "Night"

local Module = {}

local function withCommas(wholeNumber: number): string
	local digits = tostring(wholeNumber)
	local text = ""
	for index = #digits, 1, -3 do
		local group = string.sub(digits, math.max(1, index - 2), index)
		text = if text == "" then group else `{group},{text}`
	end
	return text
end

--[[
	Cash as the HUD shows it: written out below $100K, then shortened and
	rounded down, so the HUD never shows more than the player has.
]]
function Module.formatCash(amount: number): string
	const wholeAmount = math.floor(amount)
	if wholeAmount < SHORTEN_FROM then
		return `${withCommas(wholeAmount)}`
	end

	for _, unit in UNITS do
		if wholeAmount >= unit.Size then
			-- Integer math: dividing first would leave 2.3M as 2.2999... and
			-- round it down to 2.2.
			const tenths = wholeAmount * 10 // unit.Size
			const value = if tenths >= 1000 or tenths % 10 == 0
				then tostring(tenths // 10)
				else `{tenths // 10}.{tenths % 10}`
			return `${value}{unit.Suffix}`
		end
	end

	return `${withCommas(wholeAmount)}`
end

--[[
	A change in cash, signed and shortened the same way as formatCash, such as
	"+$50" or "-$1,250".
]]
function Module.formatCashChange(amount: number): string
	const sign = if amount < 0 then "-" else "+"
	return sign .. Module.formatCash(math.abs(amount))
end

--[[
	The time left in the current phase, as "Night in 2:30" by day and
	"Day in 1:10" by night.
]]
function Module.formatCountdown(phase: Phase, secondsLeft: number): string
	-- Rounded up, so the last second reads 0:01 rather than 0:00.
	const wholeSeconds = math.max(0, math.ceil(secondsLeft))
	const nextPhase = if phase == "Day" then "Night" else "Day"
	return `{nextPhase} in {wholeSeconds // 60}:{string.format("%02d", wholeSeconds % 60)}`
end

--[[
	The bag counter, with "FULL" once the bag holds its capacity, so a full
	bag reads without relying on color.
]]
function Module.formatBag(count: number, capacity: number): string
	const text = `{count}/{capacity}`
	return if count >= capacity then `{text} FULL` else text
end

return Module
