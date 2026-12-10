--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const HudFormat = require("./HudFormat")
const HudView = require("./HudView")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create
const mount = Vide.mount
const source = Vide.source

-- Where the jump button's top edge sits above the bottom of the screen, by
-- the short side of the screen, in pixels (Roblox's default touch layout).
const SMALL_TOUCH_SCREEN = 500
const SMALL_JUMP_TOP = 90
const LARGE_JUMP_TOP = 210
const EDGE = 12

-- Until the systems that own these values feed them in, the HUD shows a fresh
-- player's start.
local cash = source(0)
local phase = source("Day" :: HudFormat.Phase)
local secondsLeft = source(6 * 60)
local bagCount = source(0)
local bagCapacity = source(5)
local isInRivalGym = source(false)
local noise = source(0)
local suspicion = source(0)
local isAdmin = source(false)
local onAdminActivated: () -> () = function() end

local Module = {}

local function bagBottomOffset(): number
	if not Screen.isTouch() then
		return EDGE
	end
	const view = Screen.viewport()
	const jumpTop = if math.min(view.X, view.Y) <= SMALL_TOUCH_SCREEN
		then SMALL_JUMP_TOP
		else LARGE_JUMP_TOP
	return jumpTop + EDGE
end

local function app(): ScreenGui
	return create("ScreenGui")({
		Name = "Hud",
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,

		create("UIScale")({ Scale = Screen.uiScale }),
		HudView({
			Cash = cash,
			Phase = phase,
			SecondsLeft = secondsLeft,
			BagCount = bagCount,
			BagCapacity = bagCapacity,
			BagBottomOffset = bagBottomOffset,
			IsInRivalGym = isInRivalGym,
			Noise = noise,
			Suspicion = suspicion,
			IsAdmin = isAdmin,
			AdminActivated = function()
				onAdminActivated()
			end,
		}),
	})
end

--[[
	Shows the admin button to an admin, and sets what pressing it does.
]]
function Module:SetAdminButton(isShown: boolean, activated: () -> ())
	isAdmin(isShown)
	onAdminActivated = activated
end

function Module:Start()
	Vide.strict = RunService:IsStudio()
	task.spawn(function()
		const playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
		mount(app, playerGui)
	end)
end

return Module
