--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const HudFormat = require("../HudFormat")
const HudTheme = require("../HudTheme")
const Parts = require("./_Parts")

const read = Vide.read

type Props = {
	Cash: number | () -> number,
	Theme: () -> HudTheme.Theme,
	Position: UDim2,
}

local function CashPanel(props: Props): Frame
	return Parts.panel({
		Name = "CashPanel",
		Theme = props.Theme,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = props.Position,
		Children = {
			Parts.label({
				Name = "Icon",
				Text = "💰",
				TextSize = 30,
				TextColor3 = function()
					return props.Theme().Accent
				end,
				LayoutOrder = 1,
			}),
			Parts.label({
				Name = "Amount",
				Text = function()
					return HudFormat.formatCash(read(props.Cash))
				end,
				TextSize = 32,
				TextColor3 = function()
					return props.Theme().Text
				end,
				LayoutOrder = 2,
			}),
		},
	})
end

return CashPanel
