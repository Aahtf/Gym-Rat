--!strict

const HudFormat = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/HudSystem/SystemPackage/HudFormat"
)
const HudView = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/HudSystem/SystemPackage/HudView"
)
const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

-- Gap under the bag counter for each screen: clear of the jump button on
-- touch screens, matching HudClientService.
const BAG_BOTTOM_OFFSETS = {
	Desktop = 12,
	["Small phone"] = 102,
	["Large phone"] = 222,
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
		}),
		5
	),
	Layout = UILabs.Ordered(
		UILabs.ControlGroup({
			Screen = UILabs.Ordered(
				UILabs.Choose({ "Desktop", "Small phone", "Large phone" }, 1),
				1
			),
		}),
		6
	),
}

type StoryProps = {
	controls: {
		Money: { Cash: () -> number },
		Clock: { Phase: () -> string, SecondsLeft: () -> number },
		Bag: { Count: () -> number, Capacity: () -> number },
		Heist: { IsInRivalGym: () -> boolean, Noise: () -> number, Suspicion: () -> number },
		Player: { IsAdmin: () -> boolean },
		Layout: { Screen: () -> string },
	},
	target: Frame,
}

local function story(props: StoryProps)
	local controls = props.controls

	return HudView({
		Cash = controls.Money.Cash,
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
	})
end

return {
	summary = "The HUD shell with made-up data: every format case, the full bag, the heist look and meters, and the admin button.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}
