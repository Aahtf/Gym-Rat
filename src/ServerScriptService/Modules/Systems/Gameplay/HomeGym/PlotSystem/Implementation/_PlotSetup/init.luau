--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const TextService = game:GetService("TextService")

const PlotNetwork = require("../SystemPackage/PlotNetwork")
const PlotServerService = require("../SystemPackage/PlotServerService")

-- One per player, so this matches the server's player limit.
const SLOT_COUNT = 6
-- Far enough apart that nobody sees or reaches another plot.
const SLOT_SPACING = 2000

local Module = {}

local function filterGymName(text: string, userId: number): string?
	-- FilterStringAsync errors when the filter service is down or throttled.
	const isOk, filtered = pcall(function()
		const result =
			TextService:FilterStringAsync(text, userId, Enum.TextFilterContext.PublicChat)
		return result:GetNonChatStringForBroadcastAsync()
	end)
	return if isOk then filtered else nil
end

function Module:Init()
	const container = Instance.new("Folder")
	container.Name = "Plots"
	container.Parent = workspace

	const slotCFrames = {}
	for index = 1, SLOT_COUNT do
		table.insert(slotCFrames, CFrame.new((index - 1) * SLOT_SPACING, 0, 0))
	end

	PlotServerService:SetContainer(container)
	PlotServerService:SetTemplate(script.PlotTemplate)
	PlotServerService:SetSlots(slotCFrames)
	PlotServerService:SetTextFilter(filterGymName)

	const remote = Instance.new("RemoteFunction")
	remote.Name = PlotNetwork.RENAME_GYM_REMOTE
	remote.OnServerInvoke = function(player: Player, text: unknown)
		return PlotServerService:RenameGymAsync(player, text)
	end
	remote.Parent = ReplicatedStorage
end

return Module
