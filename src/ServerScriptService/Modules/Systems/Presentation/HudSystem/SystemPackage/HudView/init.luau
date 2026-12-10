--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const HudFormat = require("./HudFormat")
const HudTheme = require("./HudTheme")
const AdminButton = require("@self/_AdminButton")
const BagPanel = require("@self/_BagPanel")
const CashFloat = require("@self/_CashFloat")
const CashPanel = require("@self/_CashPanel")
const ClockPanel = require("@self/_ClockPanel")
const Parts = require("@self/_Parts")
const StealthMeters = require("@self/_StealthMeters")
const Toast = require("@self/_Toast")

const create = Vide.create
const derive = Vide.derive
const indexes = Vide.indexes
const read = Vide.read
const show = Vide.show

-- Gap between the HUD and the edges of the screen, in UI units.
const EDGE = 12
-- Height of the two stacked stealth meters.
const METERS_HEIGHT = 2 * Parts.PANEL_HEIGHT + Parts.GAP

type Value<T> = T | () -> T

export type ToastData = Toast.ToastData
export type CashChangeData = CashFloat.CashChangeData

export type Props = {
	Cash: Value<number>,
	-- The latest change in cash, floated beside the panel. The same Id with a
	-- new amount, as when changes add up, updates the float in place.
	CashChange: Value<CashChangeData?>,
	-- Left on screens too narrow to fit it between the cash panel and the
	-- clock.
	CashChangeSide: Value<CashFloat.Side>,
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
	-- The toast on screen, if any. A new Id slides a new toast in; the same Id
	-- with new text, such as a repeat count, updates it in place.
	Toast: Value<ToastData?>,
	ToastActivated: () -> (),
	-- Fade toasts and cash floats without moving them, for players who turn
	-- motion down.
	ReducedMotion: Value<boolean>,
}

--[[
	The whole HUD, filling the screen it is parented to. Data comes in through
	props, so it renders the same in a story as in game.
]]
local function HudView(props: Props): Frame
	const theme = derive(function(): HudTheme.Theme
		return if read(props.IsInRivalGym) then HudTheme.Heist else HudTheme.Day
	end)
	const toastsById = derive(function(): { [number]: ToastData }
		const toast = read(props.Toast)
		return if toast then { [toast.Id] = toast } else {}
	end)
	-- Below the cash panel, or below the meters inside a rival gym.
	local function toastTop(): number
		const top = EDGE + Parts.PANEL_HEIGHT + EDGE
		return if read(props.IsInRivalGym) then top + METERS_HEIGHT + EDGE else top
	end

	return create("Frame")({
		Name = "Hud",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),

		CashPanel({
			Cash = props.Cash,
			CashChange = props.CashChange,
			Theme = theme,
			ReducedMotion = props.ReducedMotion,
			ChangeSide = props.CashChangeSide,
			Top = EDGE,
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
		indexes(toastsById, function(toast, _id, present)
			return Toast.toast({
				Toast = toast,
				Present = present,
				Theme = theme,
				Top = toastTop,
				ReducedMotion = props.ReducedMotion,
				Activated = props.ToastActivated,
			}),
				Toast.EXIT_SECONDS
		end) :: any,
	})
end

return HudView
