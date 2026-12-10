--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const HudTheme = require("../HudTheme")

const create = Vide.create

type Props = {
	Theme: () -> HudTheme.Theme,
	Position: UDim2,
	Activated: () -> (),
}

-- Thumb-sized: at least 44 UI units on each side.
const SIZE = Vector2.new(64, 72)
const CORNER_RADIUS = 14
const STROKE_THICKNESS = 3

local function AdminButton(props: Props): TextButton
	local function textColor(): Color3
		return props.Theme().Text
	end

	return create("TextButton")({
		Name = "AdminButton",
		AnchorPoint = Vector2.new(1, 0),
		Position = props.Position,
		Size = UDim2.fromOffset(SIZE.X, SIZE.Y),
		-- Darkens the button while it's held, so a press shows at once.
		AutoButtonColor = true,
		BackgroundColor3 = function()
			return props.Theme().Panel
		end,
		Activated = props.Activated,

		create("UICorner")({ CornerRadius = UDim.new(0, CORNER_RADIUS) }),
		create("UIStroke")({
			Thickness = STROKE_THICKNESS,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = function()
				return props.Theme().Outline
			end,
		}),
		create("UIListLayout")({
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		create("TextLabel")({
			Name = "Icon",
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(SIZE.X, 36),
			Font = Enum.Font.FredokaOne,
			TextSize = 30,
			Text = "🔧",
			TextColor3 = textColor,
		}),
		create("TextLabel")({
			Name = "Caption",
			LayoutOrder = 2,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(SIZE.X, 20),
			Font = Enum.Font.FredokaOne,
			TextSize = 16,
			Text = "Admin",
			TextColor3 = textColor,
		}),
	})
end

return AdminButton
