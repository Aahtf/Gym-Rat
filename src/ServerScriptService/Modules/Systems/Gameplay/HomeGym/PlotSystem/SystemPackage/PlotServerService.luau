--!strict

const Players = game:GetService("Players")

const GymName = require("./GymName")

-- Characters stand this far above the plot's "Spawn" part, clear of its top.
const SPAWN_HEIGHT = 3

export type NameAccess = {
	-- "" when the player hasn't chosen a name; nil while their data isn't loaded
	Get: (player: Player) -> string?,
	Set: (player: Player, name: string) -> (),
}

-- Returns the text as others may see it, or nil when filtering failed.
export type TextFilter = (text: string, userId: number) -> string?

type Slot = {
	CFrame: CFrame,
	Owner: Player?,
	Plot: Model?,
}

local template: Model? = nil
local container: Instance? = nil
local slots: { Slot } = {}
local nameAccess: NameAccess? = nil
local textFilter: TextFilter? = nil

local Module = {}

--[[
	Sets the model each plot is cloned from. Its pivot lands on a slot's
	CFrame.
]]
function Module:SetTemplate(newTemplate: Model)
	template = newTemplate
end

--[[
	Sets where plots go, one per player. Plots already handed out stay put.
]]
function Module:SetSlots(slotCFrames: { CFrame })
	slots = {}
	for _, slotCFrame in slotCFrames do
		table.insert(slots, { CFrame = slotCFrame })
	end
end

--[[
	Sets the instance plots are parented to, such as a folder in Workspace.
]]
function Module:SetContainer(newContainer: Instance)
	container = newContainer
end

local function slotOf(player: Player): Slot?
	for _, slot in slots do
		if slot.Owner == player then
			return slot
		end
	end
	return nil
end

local function gymNameOf(player: Player): string
	const saved = if nameAccess then nameAccess.Get(player) else nil
	return if saved and saved ~= "" then saved else `{player.DisplayName}'s Gym`
end

local function showGymName(player: Player)
	const slot = slotOf(player)
	const label = if slot and slot.Plot then slot.Plot:FindFirstChild("GymNameLabel", true) else nil
	if label and label:IsA("TextLabel") then
		label.Text = gymNameOf(player)
	end
end

--[[
	Builds the player's plot in the first free slot. Returns their existing
	plot if they have one, or nil when every slot is taken.
]]
function Module:AssignPlot(player: Player): Model?
	assert(template and container, "PlotServerService needs SetTemplate and SetContainer first")
	const owned = slotOf(player)
	if owned then
		return owned.Plot
	end

	for _, slot in slots do
		if slot.Owner == nil then
			const plot = template:Clone()
			plot.Name = `Plot_{player.UserId}`
			plot:SetAttribute("OwnerUserId", player.UserId)
			plot:PivotTo(slot.CFrame)
			plot.Parent = container
			slot.Owner = player
			slot.Plot = plot
			showGymName(player)
			return plot
		end
	end
	return nil
end

function Module:GetPlot(player: Player): Model?
	const slot = slotOf(player)
	return if slot then slot.Plot else nil
end

--[[
	Removes the player's plot and frees its slot for the next player.
]]
function Module:ReleasePlot(player: Player)
	const slot = slotOf(player)
	if not slot then
		return
	end
	if slot.Plot then
		slot.Plot:Destroy()
	end
	slot.Owner = nil
	slot.Plot = nil
end

--[[
	Sets where gym names are saved. A mediator points this at saved data;
	specs pass a fake.
]]
function Module:SetNameAccess(access: NameAccess)
	nameAccess = access
end

--[[
	Sets the filter every new gym name passes before anyone else sees it. A
	setup passes Roblox's TextService filter; specs pass a fake.
]]
function Module:SetTextFilter(filter: TextFilter)
	textFilter = filter
end

--[[
	Shows the player's gym name on their sign again, as when their saved data
	finishes loading after their plot was built.
]]
function Module:RefreshSign(player: Player)
	showGymName(player)
end

--[[
	Renames the player's gym from text their client sent. Returns true and the
	filtered name, or false and the reason to show them. Yields while the text
	filter runs.
]]
function Module:RenameGymAsync(player: Player, text: unknown): (boolean, string)
	assert(
		nameAccess and textFilter,
		"PlotServerService needs SetNameAccess and SetTextFilter first"
	)
	if typeof(text) ~= "string" then
		return false, "Type a name for your gym."
	end
	const isValid, nameOrReason = GymName.validate(text)
	if not isValid then
		return false, nameOrReason
	end
	if nameAccess.Get(player) == nil then
		return false, "Your gym is still loading. Try again in a moment."
	end

	const filtered = textFilter(nameOrReason, player.UserId)
	if not filtered then
		return false, "Couldn't check that name. Try again."
	end
	nameAccess.Set(player, filtered)
	showGymName(player)
	return true, filtered
end

local function spawnAtPlot(player: Player, character: Model)
	const plot = Module:GetPlot(player)
	const spawnPart = if plot then plot:FindFirstChild("Spawn", true) else nil
	if spawnPart and spawnPart:IsA("BasePart") then
		character:PivotTo(spawnPart.CFrame + Vector3.new(0, SPAWN_HEIGHT, 0))
	end
end

local function onPlayerAdded(player: Player)
	const plot = Module:AssignPlot(player)
	if not plot then
		warn(`No free plot for {player.Name}; the server holds more players than plots`)
		return
	end
	-- The plot streams to its owner wherever they stand, so home is never
	-- missing around them.
	plot.ModelStreamingMode = Enum.ModelStreamingMode.PersistentPerPlayer
	plot:AddPersistentPlayer(player)

	player.CharacterAdded:Connect(function(character)
		-- Deferred so Roblox's own spawn placement runs first.
		task.defer(spawnAtPlot, player, character)
	end)
	if player.Character then
		spawnAtPlot(player, player.Character)
	end
end

--[[
	Gives every player a plot as they join and spawns them at it. A plot
	template holds a part named "Spawn" where characters appear, and a
	TextLabel named "GymNameLabel" showing the gym's name.
]]
function Module:Start()
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(function(player)
		Module:ReleasePlot(player)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return Module
