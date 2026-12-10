--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const HudFormat = require("../HudFormat")
const HudTheme = require("../HudTheme")
const Parts = require("./_Parts")

const read = Vide.read

type Props = {
	Phase: HudFormat.Phase | () -> HudFormat.Phase,
	SecondsLeft: number | () -> number,
	Theme: () -> HudTheme.Theme,
	Position: UDim2,
}

local function ClockPanel(props: Props): Frame
	return Parts.panel({
		Name = "ClockPanel",
		Theme = props.Theme,
		AnchorPoint = Vector2.new(1, 0),
		Position = props.Position,
		Children = {
			Parts.label({
				Name = "Icon",
				Text = function()
					return if read(props.Phase) == "Day" then "☀️" else "🌙"
				end,
				TextSize = 28,
				TextColor3 = function()
					return props.Theme().Accent
				end,
				LayoutOrder = 1,
			}),
			Parts.label({
				Name = "Countdown",
				Text = function()
					return HudFormat.formatCountdown(read(props.Phase), read(props.SecondsLeft))
				end,
				TextSize = 24,
				TextColor3 = function()
					return props.Theme().Text
				end,
				LayoutOrder = 2,
			}),
		},
	})
end

return ClockPanel
