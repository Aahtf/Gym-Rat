--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const HudFormat = require("./HudFormat")
const HudTheme = require("./HudTheme")
const AdminButton = require("@self/_AdminButton")
const BagPanel = require("@self/_BagPanel")
const CashPanel = require("@self/_CashPanel")
const ClockPanel = require("@self/_ClockPanel")
const Parts = require("@self/_Parts")
const StealthMeters = require("@self/_StealthMeters")

const create = Vide.create
const derive = Vide.derive
const read = Vide.read
const show = Vide.show

-- Gap between the HUD and the edges of the screen, in UI units.
const EDGE = 12

type Value<T> = T | () -> T

export type Props = {
	Cash: Value<number>,
	Phase: Value<HudFormat.Phase>,
	SecondsLeft: Value<number>,
	BagCount: Value<number>,
	BagCapacity: Value<number>,
	-- Gap between the bag counter and the bottom of the screen, in UI units,
	-- so it clears the jump button on touch screens.
	BagBottomOffset: Value<number>,
	IsInRivalGym: Value<boolean>,
	-- Both meters run from 0 (calm) to 1 (caught).
	Noise: Value<number>,
	Suspicion: Value<number>,
	IsAdmin: Value<boolean>,
	AdminActivated: () -> (),
}

--[[
	The whole HUD, filling the screen it is parented to. Data comes in through
	props, so it renders the same in a story as in game.
]]
local function HudView(props: Props): Frame
	const theme = derive(function(): HudTheme.Theme
		return if read(props.IsInRivalGym) then HudTheme.Heist else HudTheme.Day
	end)

	return create("Frame")({
		Name = "Hud",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),

		CashPanel({
			Cash = props.Cash,
			Theme = theme,
			Position = UDim2.new(0.5, 0, 0, EDGE),
		}),
		ClockPanel({
			Phase = props.Phase,
			SecondsLeft = props.SecondsLeft,
			Theme = theme,
			Position = UDim2.new(1, -EDGE, 0, EDGE),
		}),
		BagPanel({
			BagCount = props.BagCount,
			BagCapacity = props.BagCapacity,
			Theme = theme,
			Position = function()
				return UDim2.new(1, -EDGE, 1, -read(props.BagBottomOffset))
			end,
		}),
		-- Cast because the analyzer types this child list as Frames only, after
		-- the panels above, and rejects the source show returns.
		show(function()
			return read(props.IsInRivalGym)
		end, function()
			return StealthMeters({
				Noise = props.Noise,
				Suspicion = props.Suspicion,
				Theme = theme,
				Position = UDim2.new(0.5, 0, 0, EDGE + Parts.PANEL_HEIGHT + EDGE),
			})
		end) :: any,
		show(function()
			return read(props.IsAdmin)
		end, function()
			return AdminButton({
				Theme = theme,
				Position = UDim2.new(1, -EDGE, 0, EDGE + Parts.PANEL_HEIGHT + EDGE),
				Activated = props.AdminActivated,
			})
		end) :: any,
	})
end

return HudView
