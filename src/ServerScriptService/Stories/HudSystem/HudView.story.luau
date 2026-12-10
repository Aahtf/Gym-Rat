--!strict

const HudFormat = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/HudSystem/SystemPackage/HudFormat"
)
const HudView = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/HudSystem/SystemPackage/HudView"
)
const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const effect = Vide.effect
const source = Vide.source
const untrack = Vide.untrack

-- Gap under the bag counter for each screen: clear of the jump button on
-- touch screens, matching HudClientService.
const BAG_BOTTOM_OFFSETS = {
	Desktop = 12,
	["Small phone"] = 102,
	["Large phone"] = 222,
}

const TOAST_IDS = {
	Good = 1,
	Warning = 2,
	Info = 3,
}

const CONTROLS = {
	Money = UILabs.Ordered(
		UILabs.ControlGroup({
			-- Covers each format case: small, the most written out, the first
			-- shortened, rounded down, and billions.
			Cash = UILabs.Ordered(
				UILabs.Choose({ 0, 30, 1250, 99999, 100000, 1299999, 3400000000 }, 3),
				1
			),
			-- The float beside the panel; 0 shows none. Each amount floats in anew.
			Change = UILabs.Ordered(UILabs.Choose({ 0, 50, -1250, 1299999 }, 2), 2),
		}),
		1
	),
	Clock = UILabs.Ordered(
		UILabs.ControlGroup({
			Phase = UILabs.Ordered(UILabs.Choose({ "Day", "Night" }, 1), 1),
			-- Seconds left in the phase: day lasts 360, night 240.
			SecondsLeft = UILabs.Ordered(UILabs.Slider(150, 0, 360, 1), 2),
		}),
		2
	),
	Bag = UILabs.Ordered(
		UILabs.ControlGroup({
			Count = UILabs.Ordered(UILabs.Slider(3, 0, 10, 1), 1),
			Capacity = UILabs.Ordered(UILabs.Slider(5, 1, 10, 1), 2),
		}),
		3
	),
	Heist = UILabs.Ordered(
		UILabs.ControlGroup({
			-- On: the dark heist look and the stealth meters.
			IsInRivalGym = UILabs.Ordered(false, 1),
			Noise = UILabs.Ordered(UILabs.Slider(0.4, 0, 1, 0.05), 2),
			Suspicion = UILabs.Ordered(UILabs.Slider(0.2, 0, 1, 0.05), 3),
		}),
		4
	),
	Player = UILabs.Ordered(
		UILabs.ControlGroup({
			IsAdmin = UILabs.Ordered(true, 1),
			-- On: toasts and cash floats fade without moving.
			ReducedMotion = UILabs.Ordered(false, 2),
		}),
		5
	),
	Toast = UILabs.Ordered(
		UILabs.ControlGroup({
			-- A new kind slides a new toast in. Tapping the toast hides it until a
			-- control changes.
			Kind = UILabs.Ordered(UILabs.Choose({ "None", "Good", "Warning", "Info" }, 2), 1),
			-- A new message updates the toast in place, the way a repeat count does.
			Message = UILabs.Ordered(
				UILabs.Choose({
					"Gym unlocked",
					"Bag full ×3",
					"You found a rival gym's secret supplement stash! Carry it back to your own gym before night ends.",
				}, 1),
				2
			),
		}),
		6
	),
	Layout = UILabs.Ordered(
		UILabs.ControlGroup({
			-- Phones also move the cash float to the left of the panel.
			Screen = UILabs.Ordered(
				UILabs.Choose({ "Desktop", "Small phone", "Large phone" }, 1),
				1
			),
		}),
		7
	),
}

type StoryProps = {
	controls: {
		Money: { Cash: () -> number, Change: () -> number },
		Clock: { Phase: () -> string, SecondsLeft: () -> number },
		Bag: { Count: () -> number, Capacity: () -> number },
		Heist: { IsInRivalGym: () -> boolean, Noise: () -> number, Suspicion: () -> number },
		Player: { IsAdmin: () -> boolean, ReducedMotion: () -> boolean },
		Toast: { Kind: () -> string, Message: () -> string },
		Layout: { Screen: () -> string },
	},
	target: Frame,
}

local function story(props: StoryProps)
	local controls = props.controls

	-- The toast has two writers, the controls and a tap that hides it, so it
	-- lives in a story-local source.
	local toast = source(nil :: HudView.ToastData?)
	effect(function()
		const kind = controls.Toast.Kind()
		untrack(function()
			toast(if kind == "None"
				then nil
				else {
					-- One Id per kind, so a new kind slides a new toast in.
					Id = TOAST_IDS[kind] or 0,
					Kind = kind :: any,
					Text = controls.Toast.Message(),
				})
			return nil
		end)
	end)
	effect(function()
		const message = controls.Toast.Message()
		untrack(function()
			const current = toast()
			if current and current.Text ~= message then
				toast({ Id = current.Id, Kind = current.Kind, Text = message })
			end
			return nil
		end)
	end)

	return HudView({
		Cash = controls.Money.Cash,
		CashChangeSide = function()
			return if controls.Layout.Screen() == "Desktop" then "Right" else "Left"
		end,
		CashChange = function(): HudView.CashChangeData?
			const amount = controls.Money.Change()
			-- Keyed by the amount, so picking another one floats it in anew.
			return if amount == 0 then nil else { Id = amount, Amount = amount }
		end,
		Phase = function()
			return controls.Clock.Phase() :: HudFormat.Phase
		end,
		SecondsLeft = controls.Clock.SecondsLeft,
		BagCount = controls.Bag.Count,
		BagCapacity = controls.Bag.Capacity,
		BagBottomOffset = function()
			return BAG_BOTTOM_OFFSETS[controls.Layout.Screen()] or 12
		end,
		IsInRivalGym = controls.Heist.IsInRivalGym,
		Noise = controls.Heist.Noise,
		Suspicion = controls.Heist.Suspicion,
		IsAdmin = controls.Player.IsAdmin,
		AdminActivated = function()
			print("Admin button pressed: the console would open")
		end,
		Toast = toast,
		ToastActivated = function()
			toast(nil)
		end,
		ReducedMotion = controls.Player.ReducedMotion,
	})
end

return {
	summary = "The HUD shell with made-up data: every format case, the full bag, the heist look and meters, the admin button, toasts, and cash floats.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}
