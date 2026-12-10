--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const HudFormat = require("../HudFormat")
const HudTheme = require("../HudTheme")
const Parts = require("./_Parts")

const read = Vide.read

type Props = {
	BagCount: number | () -> number,
	BagCapacity: number | () -> number,
	Theme: () -> HudTheme.Theme,
	Position: () -> UDim2,
}

local function BagPanel(props: Props): Frame
	local function isFull(): boolean
		const count: number = read(props.BagCount)
		const capacity: number = read(props.BagCapacity)
		return count >= capacity
	end

	return Parts.panel({
		Name = "BagPanel",
		Theme = props.Theme,
		AnchorPoint = Vector2.new(1, 1),
		Position = props.Position,
		IsAlert = isFull,
		Children = {
			Parts.label({
				Name = "Icon",
				Text = "🎒",
				TextSize = 28,
				TextColor3 = function()
					return props.Theme().Accent
				end,
				LayoutOrder = 1,
			}),
			Parts.label({
				Name = "Count",
				Text = function()
					return HudFormat.formatBag(read(props.BagCount), read(props.BagCapacity))
				end,
				TextSize = 26,
				TextColor3 = function()
					local theme = props.Theme()
					return if isFull() then theme.FullText else theme.Text
				end,
				LayoutOrder = 2,
			}),
		},
	})
end

return BagPanel
