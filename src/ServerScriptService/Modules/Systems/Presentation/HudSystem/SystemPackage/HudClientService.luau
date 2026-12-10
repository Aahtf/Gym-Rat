--!strict

const GuiService = game:GetService("GuiService")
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
-- How long a "+$50" stays beside the cash panel, restarted by each change.
const CASH_CHANGE_SECONDS = 1.5
-- Below this width, in UI units, the widest float can't fit between the cash
-- panel and the clock, so it moves to the panel's left.
const NARROW_WIDTH = 800

-- Until the systems that own these values feed them in, the HUD shows a fresh
-- player's start.
local cash = source(0)
local cashChange = source(nil :: HudView.CashChangeData?)
-- The first balance is the starting point, not a change to float.
local hasCash = false
local lastCashChangeId = 0
local cashChangeExpiry: thread? = nil
local phase = source("Day" :: HudFormat.Phase)
local secondsLeft = source(6 * 60)
local bagCount = source(0)
local bagCapacity = source(5)
local isInRivalGym = source(false)
local noise = source(0)
local suspicion = source(0)
local isAdmin = source(false)
local onAdminActivated: () -> () = function() end
-- Holds the getter the notification system feeds in, so the HUD follows it
-- even when it arrives after the HUD mounts.
local toastGetter = source(function(): HudView.ToastData?
	return nil
end)
local onToastActivated: () -> () = function() end
local isReducedMotion = source(false)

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

local function cashChangeSide(): "Left" | "Right"
	const width = Screen.viewport().X / Screen.uiScale()
	return if width < NARROW_WIDTH then "Left" else "Right"
end

local function app(): ScreenGui
	return create("ScreenGui")({
		Name = "Hud",
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,

		create("UIScale")({ Scale = Screen.uiScale }),
		HudView({
			Cash = cash,
			CashChange = cashChange,
			CashChangeSide = cashChangeSide,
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
			Toast = function()
				return toastGetter()()
			end,
			ToastActivated = function()
				onToastActivated()
			end,
			ReducedMotion = isReducedMotion,
		}),
	})
end

local function floatCashChange(delta: number)
	const current = cashChange()
	if current then
		cashChange({ Id = current.Id, Amount = current.Amount + delta })
	else
		lastCashChangeId += 1
		cashChange({ Id = lastCashChangeId, Amount = delta })
	end

	if cashChangeExpiry then
		task.cancel(cashChangeExpiry)
	end
	cashChangeExpiry = task.delay(CASH_CHANGE_SECONDS, function()
		cashChangeExpiry = nil
		cashChange(nil)
	end)
end

--[[
	Shows the player's cash. Every change after the first floats beside the
	panel; changes within a float's time add up into it.
]]
function Module:SetCash(amount: number)
	const delta = amount - cash()
	cash(amount)
	if hasCash and delta ~= 0 then
		floatCashChange(delta)
	end
	hasCash = true
end

--[[
	Shows the admin button to an admin, and sets what pressing it does.
]]
function Module:SetAdminButton(isShown: boolean, activated: () -> ())
	isAdmin(isShown)
	onAdminActivated = activated
end

--[[
	Sets where the HUD reads the toast to show, a getter that tracks changes
	(such as a Vide source), and what tapping the toast does.
]]
function Module:SetToast(current: () -> HudView.ToastData?, activated: () -> ())
	toastGetter(current)
	onToastActivated = activated
end

function Module:Start()
	Vide.strict = RunService:IsStudio()
	isReducedMotion(GuiService.ReducedMotionEnabled)
	GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
		isReducedMotion(GuiService.ReducedMotionEnabled)
	end)
	task.spawn(function()
		const playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
		mount(app, playerGui)
	end)
end

return Module
