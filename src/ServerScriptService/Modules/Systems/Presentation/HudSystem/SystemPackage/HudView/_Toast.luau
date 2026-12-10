--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const HudTheme = require("../HudTheme")

const create = Vide.create
const read = Vide.read
const spring = Vide.spring

export type Kind = "Good" | "Warning" | "Info"

export type ToastData = {
	Id: number,
	Kind: Kind,
	Text: string,
}

type Props = {
	Toast: () -> ToastData,
	-- False while the toast enters and leaves, so it fades in and out.
	Present: () -> boolean,
	Theme: () -> HudTheme.Theme,
	Top: number | () -> number,
	ReducedMotion: boolean | () -> boolean,
	Activated: () -> (),
}

const ICONS: { [Kind]: string } = {
	Good = "✅",
	Warning = "⚠️",
	Info = "ℹ️",
}

const MAX_WIDTH = 420
const CORNER_RADIUS = 14
const STROKE_THICKNESS = 3
-- One line of text plus this padding is 56 tall, the HUD panels' height.
const PADDING = Vector2.new(16, 16)
const TEXT_SIZE = 24
-- How far above its spot a toast starts as it slides in, in UI units.
const SLIDE_DISTANCE = 24
const FADE_SECONDS = 0.25

local Module = {}

-- A little longer than FADE_SECONDS, so a toast has faded before it goes.
Module.EXIT_SECONDS = 0.35

local function panelColor(kind: Kind, theme: HudTheme.Theme): Color3
	if kind == "Good" then
		return theme.GoodPanel
	elseif kind == "Warning" then
		return theme.FullPanel
	end
	return theme.Panel
end

local function textColor(kind: Kind, theme: HudTheme.Theme): Color3
	if kind == "Good" then
		return theme.GoodText
	elseif kind == "Warning" then
		return theme.FullText
	end
	return theme.Text
end

--[[
	One toast, centered at the top of the HUD. Tapping it calls Activated.
]]
function Module.toast(props: Props): Frame
	const transparency = spring(function()
		return if props.Present() then 0 else 1
	end, FADE_SECONDS)
	const slide = spring(function()
		return if props.Present() or read(props.ReducedMotion) then 0 else -SLIDE_DISTANCE
	end, FADE_SECONDS)

	const button = create("TextButton")({
		Name = "Toast",
		Size = UDim2.fromOffset(0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = function()
			return panelColor(props.Toast().Kind, props.Theme())
		end,
		BackgroundTransparency = transparency,
		Font = Enum.Font.FredokaOne,
		TextSize = TEXT_SIZE,
		TextWrapped = true,
		Text = function()
			const toast = props.Toast()
			return `{ICONS[toast.Kind]} {toast.Text}`
		end,
		TextColor3 = function()
			return textColor(props.Toast().Kind, props.Theme())
		end,
		TextTransparency = transparency,
		Activated = props.Activated,

		create("UISizeConstraint")({
			MaxSize = Vector2.new(MAX_WIDTH, math.huge),
		}),
		create("UICorner")({ CornerRadius = UDim.new(0, CORNER_RADIUS) }),
		create("UIStroke")({
			Thickness = STROKE_THICKNESS,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = function()
				return props.Theme().Outline
			end,
			Transparency = transparency,
		}),
		create("UIPadding")({
			PaddingLeft = UDim.new(0, PADDING.X),
			PaddingRight = UDim.new(0, PADDING.X),
			PaddingTop = UDim.new(0, PADDING.Y),
			PaddingBottom = UDim.new(0, PADDING.Y),
		}),
	})

	-- A full-width row centers the toast, so its text wraps at MAX_WIDTH
	-- rather than at the space right of a centered anchor.
	return create("Frame")({
		Name = "ToastRow",
		BackgroundTransparency = 1,
		Position = function()
			const top: number = read(props.Top)
			const offset: number = slide()
			return UDim2.fromOffset(0, top + offset)
		end,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,

		create("UIListLayout")({
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
		button,
	})
end

return Module
