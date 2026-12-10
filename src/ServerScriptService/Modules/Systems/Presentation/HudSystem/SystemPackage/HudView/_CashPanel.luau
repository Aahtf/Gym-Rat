--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const HudFormat = require("../HudFormat")
const HudTheme = require("../HudTheme")
const CashFloat = require("./_CashFloat")
const Parts = require("./_Parts")

const create = Vide.create
const derive = Vide.derive
const indexes = Vide.indexes
const read = Vide.read

type Props = {
	Cash: number | () -> number,
	CashChange: CashFloat.CashChangeData? | () -> CashFloat.CashChangeData?,
	Theme: () -> HudTheme.Theme,
	ReducedMotion: boolean | () -> boolean,
	ChangeSide: CashFloat.Side | () -> CashFloat.Side,
	Top: number,
}

-- Width of the slot each side of the panel. The float draws in one, and the
-- empty other one keeps the panel centered. Fits "+$999.9K".
const SLOT_WIDTH = 120

local function slot(name: string, layoutOrder: () -> number, children: { any }): Frame
	return create("Frame")({
		Name = name,
		LayoutOrder = layoutOrder,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(SLOT_WIDTH, Parts.PANEL_HEIGHT),

		children,
	})
end

--[[
	The cash panel, centered at the top, with the latest change in cash
	floating beside it.
]]
local function CashPanel(props: Props): Frame
	const changesById = derive(function(): { [number]: CashFloat.CashChangeData }
		const change = read(props.CashChange)
		return if change then { [change.Id] = change } else {}
	end)

	local function isLeft(): boolean
		return read(props.ChangeSide) == "Left"
	end

	return create("Frame")({
		Name = "CashRow",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, props.Top),
		Size = UDim2.new(1, 0, 0, Parts.PANEL_HEIGHT),

		create("UIListLayout")({
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, Parts.GAP),
		}),
		slot("Spacer", function()
			return if isLeft() then 3 else 1
		end, {}),
		Parts.panel({
			Name = "CashPanel",
			Theme = props.Theme,
			LayoutOrder = 2,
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
		}),
		slot("ChangeSlot", function()
			return if isLeft() then 1 else 3
		end, {
			indexes(changesById, function(change, _id, present)
				return CashFloat.cashFloat({
					Change = change,
					Present = present,
					Theme = props.Theme,
					ReducedMotion = props.ReducedMotion,
					Side = props.ChangeSide,
				}),
					CashFloat.EXIT_SECONDS
			end),
		}),
	})
end

return CashPanel
