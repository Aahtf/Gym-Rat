--!strict

const GymName = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/HomeGym/PlotSystem/SystemPackage/GymName"
)
const RenameDialog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/HomeGym/PlotSystem/SystemPackage/RenameDialog"
)
const UILabs = require("@game/ServerScriptService/Tests/Packages/UILabs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const cleanup = Vide.cleanup
const indexes = Vide.indexes
const source = Vide.source

const CONTROLS = {
	Dialog = UILabs.Ordered(
		UILabs.ControlGroup({
			-- The name the box starts with: a default, empty, the widest that
			-- fits, and one over the limit. Changing it opens the dialog anew.
			StartName = UILabs.Ordered(
				UILabs.Choose({
					"Lifter's Gym",
					"",
					"WWWWWWWWWWWWWWWWWWWW",
					"Iron Paradise Fitness",
				}, 1),
				1
			),
			-- On: the panel appears without growing in.
			ReducedMotion = UILabs.Ordered(false, 2),
		}),
		1
	),
	Preview = UILabs.Ordered(
		UILabs.ControlGroup({
			-- What the pretend server answers to Save.
			Answer = UILabs.Ordered(
				UILabs.Choose({ "Saves", "Filter fails", "Still loading" }, 1),
				1
			),
			-- Seconds the pretend server takes, so "Saving..." shows.
			Delay = UILabs.Ordered(UILabs.Slider(1, 0, 3, 0.5), 2),
		}),
		2
	),
}

const ANSWER_REASONS: { [string]: string } = {
	["Filter fails"] = "Couldn't check that name. Try again.",
	["Still loading"] = "Your gym is still loading. Try again in a moment.",
}

type StoryProps = {
	controls: {
		Dialog: { StartName: () -> string, ReducedMotion: () -> boolean },
		Preview: { Answer: () -> string, Delay: () -> number },
	},
	target: Frame,
}

local function story(props: StoryProps)
	local controls = props.controls

	-- Keyed by the start name, so picking another one builds a fresh dialog.
	return indexes(function()
		return { [controls.Dialog.StartName()] = true }
	end, function(_, startName, present)
		const errorText = source(nil :: string?)
		const isSaving = source(false)
		local pending: thread? = nil
		cleanup(function()
			if pending then
				task.cancel(pending)
			end
		end)

		return RenameDialog({
			InitialName = startName,
			Error = errorText,
			IsSaving = isSaving,
			Present = present,
			ReducedMotion = controls.Dialog.ReducedMotion,
			Save = function(text)
				const isValid, nameOrReason = GymName.validate(text)
				if not isValid then
					errorText(nameOrReason)
					return
				end
				isSaving(true)
				errorText(nil)
				pending = task.delay(controls.Preview.Delay(), function()
					pending = nil
					isSaving(false)
					const reason = ANSWER_REASONS[controls.Preview.Answer()]
					if reason then
						errorText(reason)
					else
						print(`Saved "{nameOrReason}": the dialog would close`)
					end
				end)
			end,
			Cancel = function()
				print("Cancel pressed: the dialog would close")
			end,
		})
	end)
end

return {
	summary = "The rename dialog for a gym's sign: the counter, each reason a save fails, and the busy Save button.",
	vide = Vide,
	controls = CONTROLS,
	story = story,
}
