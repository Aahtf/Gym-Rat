--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const HudFormat = require("../HudFormat")
const HudTheme = require("../HudTheme")

const create = Vide.create
const read = Vide.read
const spring = Vide.spring

-- Which side of the cash panel the float sits on.
export type Side = "Left" | "Right"

export type CashChangeData = {
	-- New for each float, so changes that add up into one float don't restart it.
	Id: number,
	Amount: number,
}

type Props = {
	Change: () -> CashChangeData,
	-- False while the float enters and leaves.
	Present: () -> boolean,
	Theme: () -> HudTheme.Theme,
	ReducedMotion: boolean | () -> boolean,
	Side: Side | () -> Side,
}

const TEXT_SIZE = 26
const STROKE_THICKNESS = 2
-- How far the float drifts up as it enters and as it leaves, in UI units.
const RISE = 10
const FADE_SECONDS = 0.25

local Module = {}

-- A little longer than FADE_SECONDS, so a float has faded before it goes.
Module.EXIT_SECONDS = 0.35

--[[
	A "+$50" or "-$50" beside the cash panel, green for a gain and red for a
	loss.
]]
function Module.cashFloat(props: Props): TextLabel
	-- Starts false, turns true once shown, and false again while leaving.
	local hasEntered = false
	const transparency = spring(function()
		return if props.Present() then 0 else 1
	end, FADE_SECONDS)
	const rise = spring(function()
		if read(props.ReducedMotion) then
			return 0
		elseif props.Present() then
			hasEntered = true
			return 0
		end
		return if hasEntered then -RISE else RISE
	end, FADE_SECONDS)

	return create("TextLabel")({
		Name = "CashChange",
		-- Hugs the panel on whichever side it sits.
		AnchorPoint = function()
			return if read(props.Side) == "Left" then Vector2.new(1, 0.5) else Vector2.new(0, 0.5)
		end,
		Position = function()
			const offset: number = rise()
			const x = if read(props.Side) == "Left" then 1 else 0
			return UDim2.new(x, 0, 0.5, offset)
		end,
		Size = UDim2.fromOffset(0, TEXT_SIZE + 6),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Font = Enum.Font.FredokaOne,
		TextSize = TEXT_SIZE,
		Text = function()
			return HudFormat.formatCashChange(props.Change().Amount)
		end,
		TextColor3 = function()
			const theme = props.Theme()
			return if props.Change().Amount < 0 then theme.FullPanel else theme.GoodPanel
		end,
		TextTransparency = transparency,

		create("UIStroke")({
			Thickness = STROKE_THICKNESS,
			Color = function()
				return props.Theme().TextStroke
			end,
			Transparency = transparency,
		}),
	})
end

return Module
