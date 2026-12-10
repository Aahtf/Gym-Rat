--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const GymName = require("./GymName")
const HudTheme = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/HudSystem/SystemPackage/HudTheme"
)

const action = Vide.action
const changed = Vide.changed
const create = Vide.create
const read = Vide.read
const source = Vide.source
const spring = Vide.spring

type Value<T> = T | () -> T

export type Props = {
	-- The name the box starts with, usually the one on the sign.
	InitialName: string,
	-- Why the last save failed, shown under the box.
	Error: Value<string?>,
	-- While the server checks the name, Save shows it's busy and ignores presses.
	IsSaving: Value<boolean>,
	-- From the show that builds the dialog; its first change grows the panel in.
	Present: () -> boolean,
	ReducedMotion: Value<boolean>,
	Save: (text: string) -> (),
	Cancel: () -> (),
	-- Runs once the box exists, so the caller can focus or select it.
	BoxCreated: ((box: TextBox) -> ())?,
}

const FONT = Enum.Font.FredokaOne
const THEME = HudTheme.Day
const PANEL_WIDTH = 380
-- Space kept between the panel and the screen edges on narrow screens.
const SCREEN_MARGIN = 12
const PADDING = 20
const GAP = 12
const CORNER_RADIUS = 14
const STROKE_THICKNESS = 3
const BOX_HEIGHT = 52
-- Thumb-sized: at least 44 UI units tall.
const BUTTON_HEIGHT = 52
const COUNTER_WIDTH = 64
const BACKDROP_TRANSPARENCY = 0.45
const ENTER_SECONDS = 0.25
-- How small the panel starts before it grows in.
const START_SCALE = 0.92

local function rounded(): { Instance }
	return {
		create("UICorner")({ CornerRadius = UDim.new(0, CORNER_RADIUS) }),
		create("UIStroke")({
			Thickness = STROKE_THICKNESS,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = THEME.Outline,
		}),
	}
end

local function button(props: {
	Name: string,
	Text: Value<string>,
	Color: Color3,
	LayoutOrder: number,
	IsBusy: Value<boolean>?,
	Activated: () -> (),
}): TextButton
	local function isBusy(): boolean
		return if props.IsBusy then read(props.IsBusy) else false
	end

	return create("TextButton")({
		Name = props.Name,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.new(0.5, -GAP / 2, 0, BUTTON_HEIGHT),
		-- Darkens the button while it's held, so a press shows at once.
		AutoButtonColor = function()
			return not isBusy()
		end,
		BackgroundColor3 = props.Color,
		BackgroundTransparency = function()
			return if isBusy() then 0.4 else 0
		end,
		Font = FONT,
		TextSize = 24,
		TextColor3 = THEME.Text,
		Text = props.Text,
		Activated = function()
			if not isBusy() then
				props.Activated()
			end
		end,

		rounded(),
	})
end

--[[
	A modal over the whole screen for typing a new gym name, with a character
	counter, the reason a save failed, and Save and Cancel.
]]
local function RenameDialog(props: Props): Frame
	const text = source(props.InitialName)
	const fade = spring(function()
		return if props.Present() then 0 else 1
	end, ENTER_SECONDS)
	const scale = spring(function()
		return if props.Present() or read(props.ReducedMotion) then 1 else START_SCALE
	end, ENTER_SECONDS)
	local function count(): number
		return GymName.length(text()) or 0
	end

	return create("Frame")({
		Name = "RenameDialog",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = function()
			return BACKDROP_TRANSPARENCY + (1 - BACKDROP_TRANSPARENCY) * fade()
		end,
		-- Stops taps on the backdrop from reaching the world or the HUD.
		Active = true,

		create("Frame")({
			Name = "Panel",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -2 * SCREEN_MARGIN, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = THEME.Panel,

			create("UISizeConstraint")({ MaxSize = Vector2.new(PANEL_WIDTH, math.huge) }),
			create("UIScale")({ Scale = scale }),
			rounded(),
			create("UIPadding")({
				PaddingTop = UDim.new(0, PADDING),
				PaddingBottom = UDim.new(0, PADDING),
				PaddingLeft = UDim.new(0, PADDING),
				PaddingRight = UDim.new(0, PADDING),
			}),
			create("UIListLayout")({ Padding = UDim.new(0, GAP) }),

			create("TextLabel")({
				Name = "Title",
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 32),
				Font = FONT,
				TextSize = 28,
				TextColor3 = THEME.Text,
				Text = "Name your gym",
			}),
			create("TextBox")({
				Name = "NameBox",
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, BOX_HEIGHT),
				BackgroundColor3 = Color3.new(1, 1, 1),
				ClearTextOnFocus = false,
				Font = FONT,
				-- Shrinks so a long name of wide letters still fits.
				TextScaled = true,
				TextColor3 = THEME.Text,
				PlaceholderText = "My Gym",
				PlaceholderColor3 = THEME.MeterTrack:Lerp(THEME.Text, 0.5),
				Text = props.InitialName,
				TextTruncate = Enum.TextTruncate.AtEnd,
				FocusLost = function(isEnterPressed: boolean)
					if isEnterPressed and not read(props.IsSaving) then
						props.Save(text())
					end
				end,

				rounded(),
				create("UITextSizeConstraint")({ MinTextSize = 16, MaxTextSize = 24 }),
				create("UIPadding")({
					PaddingLeft = UDim.new(0, 12),
					PaddingRight = UDim.new(0, 12),
					PaddingTop = UDim.new(0, 12),
					PaddingBottom = UDim.new(0, 12),
				}),
				changed("Text", text),
				action(function(instance)
					if props.BoxCreated then
						props.BoxCreated(instance :: TextBox)
					end
				end),
			}),
			create("Frame")({
				Name = "Status",
				LayoutOrder = 3,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 22),
				AutomaticSize = Enum.AutomaticSize.Y,

				create("TextLabel")({
					Name = "Error",
					BackgroundTransparency = 1,
					Size = UDim2.new(1, -COUNTER_WIDTH, 0, 22),
					AutomaticSize = Enum.AutomaticSize.Y,
					Font = FONT,
					TextSize = 18,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = THEME.FullPanel,
					Text = function()
						return read(props.Error) or ""
					end,
				}),
				create("TextLabel")({
					Name = "Counter",
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.fromScale(1, 0),
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(COUNTER_WIDTH, 22),
					Font = FONT,
					TextSize = 18,
					TextXAlignment = Enum.TextXAlignment.Right,
					TextColor3 = function()
						return if count() > GymName.MAX_LENGTH then THEME.FullPanel else THEME.Text
					end,
					Text = function()
						return `{count()}/{GymName.MAX_LENGTH}`
					end,
				}),
			}),
			create("Frame")({
				Name = "Buttons",
				LayoutOrder = 4,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, BUTTON_HEIGHT),

				create("UIListLayout")({
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, GAP),
				}),
				button({
					Name = "Cancel",
					Text = "Cancel",
					Color = THEME.MeterTrack,
					LayoutOrder = 1,
					Activated = props.Cancel,
				}),
				button({
					Name = "Save",
					Text = function()
						return if read(props.IsSaving) then "Saving..." else "Save"
					end,
					Color = THEME.Accent,
					LayoutOrder = 2,
					IsBusy = props.IsSaving,
					Activated = function()
						props.Save(text())
					end,
				}),
			}),
		}),
	})
end

return RenameDialog
