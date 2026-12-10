--!strict

const ContextActionService = game:GetService("ContextActionService")
const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const TweenService = game:GetService("TweenService")
const UserInputService = game:GetService("UserInputService")

const GymName = require("./GymName")
const PlotNetwork = require("./PlotNetwork")
const RenameDialog = require("./RenameDialog")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create
const mount = Vide.mount
const show = Vide.show
const source = Vide.source

-- A door rolls up while any character is this close to it, in studs.
const DOOR_OPEN_DISTANCE = 14
const DOOR_CHECK_SECONDS = 0.2
-- How tall a rolled-up door is, kept at the top of its opening.
const DOOR_ROLLED_HEIGHT = 0.8
const DOOR_TWEEN = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
const PROMPT_DISTANCE = 14
const CANCEL_ACTION = "CancelRenameGym"

type DoorState = {
	ClosedCFrame: CFrame,
	ClosedSize: Vector3,
	IsOpen: boolean,
}

local isOpen = source(false)
local isSaving = source(false)
local errorText = source(nil :: string?)
local isReducedMotion = source(false)
local initialName = ""
local renamePrompt: ProximityPrompt? = nil
local renameRemote: RemoteFunction? = nil
local doorStates: { [BasePart]: DoorState } = {}

local Module = {}

local function closeDialog()
	isOpen(false)
	ContextActionService:UnbindAction(CANCEL_ACTION)
	if renamePrompt then
		renamePrompt.Enabled = true
	end
end

local function openDialog(nameLabel: TextLabel?)
	const shownName = if nameLabel then nameLabel.Text else ""
	-- The default name can run past the limit, so a player who never renamed
	-- starts from an empty box instead of an error.
	const defaultName = `{Players.LocalPlayer.DisplayName}'s Gym`
	initialName = if shownName == defaultName then "" else shownName
	errorText(nil)
	isOpen(true)
	if renamePrompt then
		renamePrompt.Enabled = false
	end
	-- Back on a gamepad closes the dialog, as it does every other screen.
	ContextActionService:BindAction(CANCEL_ACTION, function(_, inputState)
		if inputState == Enum.UserInputState.Begin then
			closeDialog()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.ButtonB)
end

local function saveAsync(text: string)
	const isValid, nameOrReason = GymName.validate(text)
	if not isValid then
		errorText(nameOrReason)
		return
	end
	const remote = renameRemote
	if not remote then
		errorText("Your gym is still loading. Try again in a moment.")
		return
	end

	isSaving(true)
	errorText(nil)
	-- InvokeServer errors when the server's handler errors or the player leaves.
	const isOk, isSaved, reason = pcall(function()
		return remote:InvokeServer(nameOrReason)
	end)
	isSaving(false)
	if isOk and isSaved == true then
		closeDialog()
	else
		errorText(if typeof(reason) == "string" then reason else "Couldn't save. Try again.")
	end
end

local function onBoxCreated(box: TextBox)
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = box
	else
		box:CaptureFocus()
	end
end

local function app(): ScreenGui
	return create("ScreenGui")({
		Name = "RenameGym",
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		-- Above the HUD, which this dialog covers while it's open.
		DisplayOrder = 10,

		create("UIScale")({ Scale = Screen.uiScale }),
		show(isOpen, function(_, present)
			return RenameDialog({
				InitialName = initialName,
				Error = errorText,
				IsSaving = isSaving,
				Present = present,
				ReducedMotion = isReducedMotion,
				Save = function(text)
					if not isSaving() then
						task.spawn(saveAsync, text)
					end
				end,
				Cancel = closeDialog,
				BoxCreated = onBoxCreated,
			})
		end),
	})
end

local function addRenamePrompt(plot: Model)
	const sign = plot:WaitForChild("Sign") :: BasePart
	const nameLabel = sign:FindFirstChild("GymNameLabel", true)
	const prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Rename gym"
	prompt.ObjectText = "Gym sign"
	prompt.MaxActivationDistance = PROMPT_DISTANCE
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(function()
		openDialog(if nameLabel and nameLabel:IsA("TextLabel") then nameLabel else nil)
	end)
	prompt.Parent = sign
	renamePrompt = prompt
end

local function isAnyCharacterNear(position: Vector3): boolean
	for _, player in Players:GetPlayers() do
		const character = player.Character
		const root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if
			root
			and root:IsA("BasePart")
			and (root.Position - position).Magnitude <= DOOR_OPEN_DISTANCE
		then
			return true
		end
	end
	return false
end

local function updateDoor(door: BasePart)
	local state = doorStates[door]
	if not state then
		state = { ClosedCFrame = door.CFrame, ClosedSize = door.Size, IsOpen = false }
		doorStates[door] = state
	end

	const shouldOpen = isAnyCharacterNear(state.ClosedCFrame.Position)
	if shouldOpen == state.IsOpen then
		return
	end
	state.IsOpen = shouldOpen
	const closedSize = state.ClosedSize
	const goal = if shouldOpen
		then {
			Size = Vector3.new(closedSize.X, DOOR_ROLLED_HEIGHT, closedSize.Z),
			CFrame = state.ClosedCFrame * CFrame.new(0, (closedSize.Y - DOOR_ROLLED_HEIGHT) / 2, 0),
		}
		else { Size = closedSize, CFrame = state.ClosedCFrame }
	TweenService:Create(door, DOOR_TWEEN, goal):Play()
end

--[[
	Rolls each garage door up while someone stands near it and down when they
	leave. Only this client sees the motion; doors never block anyone.
]]
local function runDoorsAsync(plots: Instance)
	while true do
		for door in doorStates do
			-- Streamed-out or removed doors come back as new instances.
			if door.Parent == nil then
				doorStates[door] = nil
			end
		end
		for _, plot in plots:GetChildren() do
			const door = plot:FindFirstChild("RollUpDoor")
			if door and door:IsA("BasePart") then
				updateDoor(door)
			end
		end
		task.wait(DOOR_CHECK_SECONDS)
	end
end

function Module:Start()
	isReducedMotion(GuiService.ReducedMotionEnabled)
	GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
		isReducedMotion(GuiService.ReducedMotionEnabled)
	end)

	task.spawn(function()
		const playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
		mount(app, playerGui)
	end)
	task.spawn(function()
		renameRemote =
			ReplicatedStorage:WaitForChild(PlotNetwork.RENAME_GYM_REMOTE) :: RemoteFunction
	end)
	task.spawn(function()
		const plots = workspace:WaitForChild("Plots")
		task.spawn(runDoorsAsync, plots)
		const plot = plots:WaitForChild(`Plot_{Players.LocalPlayer.UserId}`) :: Model
		addRenamePrompt(plot)
	end)
end

return Module
