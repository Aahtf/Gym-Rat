--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const HudTheme = require("../HudTheme")

const create = Vide.create
const read = Vide.read

type Value<T> = T | () -> T

export type PanelProps = {
	Name: string,
	Theme: () -> HudTheme.Theme,
	AnchorPoint: Vector2?,
	Position: (UDim2 | () -> UDim2)?,
	LayoutOrder: number?,
	-- A red panel with white text, for a state the player must notice.
	IsAlert: (() -> boolean)?,
	Children: { Instance },
}

export type LabelProps = {
	Name: string,
	Text: Value<string>,
	TextSize: number,
	TextColor3: () -> Color3,
	LayoutOrder: number,
}

const FONT = Enum.Font.FredokaOne
const PANEL_HEIGHT = 56
const CORNER_RADIUS = 14
const STROKE_THICKNESS = 3
const PADDING_X = 14
const GAP = 8

local Module = {}

Module.PANEL_HEIGHT = PANEL_HEIGHT
Module.GAP = GAP

--[[
	A rounded HUD panel that grows sideways to fit its children, laid out in a
	row.
]]
function Module.panel(props: PanelProps): Frame
	local function isAlert(): boolean
		return if props.IsAlert then props.IsAlert() else false
	end

	return create("Frame")({
		Name = props.Name,
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromOffset(0, PANEL_HEIGHT),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = function()
			local theme = props.Theme()
			return if isAlert() then theme.FullPanel else theme.Panel
		end,

		create("UICorner")({ CornerRadius = UDim.new(0, CORNER_RADIUS) }),
		create("UIStroke")({
			Thickness = STROKE_THICKNESS,
			Color = function()
				return props.Theme().Outline
			end,
		}),
		create("UIPadding")({
			PaddingLeft = UDim.new(0, PADDING_X),
			PaddingRight = UDim.new(0, PADDING_X),
		}),
		create("UIListLayout")({
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, GAP),
		}),
		props.Children,
	})
end

--[[
	One line of HUD text, as wide as its text.
]]
function Module.label(props: LabelProps): TextLabel
	return create("TextLabel")({
		Name = props.Name,
		LayoutOrder = props.LayoutOrder,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(0, props.TextSize + 6),
		AutomaticSize = Enum.AutomaticSize.X,
		Font = FONT,
		TextSize = props.TextSize,
		TextColor3 = props.TextColor3,
		Text = function()
			return read(props.Text)
		end,
	})
end

return Module
