--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const HudTheme = require("../HudTheme")
const Parts = require("./_Parts")

const create = Vide.create
const read = Vide.read

type Props = {
	Noise: number | () -> number,
	Suspicion: number | () -> number,
	Theme: () -> HudTheme.Theme,
	Position: UDim2,
}

type MeterProps = {
	Name: string,
	Label: string,
	Value: number | () -> number,
	Theme: () -> HudTheme.Theme,
	LayoutOrder: number,
}

const LABEL_WIDTH = 150
const BAR_SIZE = Vector2.new(180, 16)
const BAR_RADIUS = 8

local function meter(props: MeterProps): Frame
	return Parts.panel({
		Name = props.Name,
		Theme = props.Theme,
		LayoutOrder = props.LayoutOrder,
		Children = {
			create("TextLabel")({
				Name = "Label",
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(LABEL_WIDTH, 28),
				Font = Enum.Font.FredokaOne,
				TextSize = 22,
				TextXAlignment = Enum.TextXAlignment.Left,
				Text = props.Label,
				TextColor3 = function()
					return props.Theme().Text
				end,
			}),
			create("Frame")({
				Name = "Track",
				LayoutOrder = 2,
				Size = UDim2.fromOffset(BAR_SIZE.X, BAR_SIZE.Y),
				BackgroundColor3 = function()
					return props.Theme().MeterTrack
				end,
				create("UICorner")({ CornerRadius = UDim.new(0, BAR_RADIUS) }),

				create("Frame")({
					Name = "Fill",
					Size = function()
						return UDim2.fromScale(math.clamp(read(props.Value), 0, 1), 1)
					end,
					BackgroundColor3 = function()
						return props.Theme().Accent
					end,
					create("UICorner")({ CornerRadius = UDim.new(0, BAR_RADIUS) }),
				}),
			}),
		},
	})
end

--[[
	The noise and suspicion meters, stacked.
]]
local function StealthMeters(props: Props): Frame
	return create("Frame")({
		Name = "StealthMeters",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = props.Position,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,

		create("UIListLayout")({
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, Parts.GAP),
		}),
		meter({
			Name = "NoiseMeter",
			Label = "🔊 Noise",
			Value = props.Noise,
			Theme = props.Theme,
			LayoutOrder = 1,
		}),
		meter({
			Name = "SuspicionMeter",
			Label = "👀 Suspicion",
			Value = props.Suspicion,
			Theme = props.Theme,
			LayoutOrder = 2,
		}),
	})
end

return StealthMeters
