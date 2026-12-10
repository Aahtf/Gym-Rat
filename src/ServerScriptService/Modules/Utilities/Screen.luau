--!strict

const GuiService = game:GetService("GuiService")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const batch = Vide.batch
const source = Vide.source

const REFERENCE_SHORT_SIDE = 1080
const MINIMUM_SCALE = 1
const MAXIMUM_SCALE = 3
const LARGE_DISPLAY_BOOST = 1.25
-- ViewportSize can read (1, 1) before the first frame, which would pass for a
-- tiny phone, so this stands in until a real size arrives.
const FALLBACK_VIEWPORT = Vector2.new(1920, 1080)

local realViewport = source(FALLBACK_VIEWPORT)
local prefersTouch = source(false)
local isLargeDisplay = source(false)
local viewportConnection: RBXScriptConnection? = nil

local Module = {}

local function refresh()
	const camera = workspace.CurrentCamera
	-- One batch, so a device switch reruns each binding once, with every fact
	-- already updated.
	batch(function()
		if camera and camera.ViewportSize.X > 1 and camera.ViewportSize.Y > 1 then
			realViewport(camera.ViewportSize)
		end
		prefersTouch(UserInputService.PreferredInput == Enum.PreferredInput.Touch)
		isLargeDisplay(GuiService.ViewportDisplaySize == Enum.DisplaySize.Large)
	end)
end

local function watchCamera()
	if viewportConnection then
		viewportConnection:Disconnect()
	end
	const camera = workspace.CurrentCamera
	if camera then
		viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(refresh)
	end
	refresh()
end

--[[
	How much the whole UI grows on this screen: 1 up to a 1080-tall screen,
	more above it, and a quarter more on a TV. Bind it to a UIScale under every
	ScreenGui the game builds.
]]
function Module.uiScale(): number
	const view = realViewport()
	const boost = if isLargeDisplay() then LARGE_DISPLAY_BOOST else 1
	return math.clamp(
		math.min(view.X, view.Y) / REFERENCE_SHORT_SIDE * boost,
		MINIMUM_SCALE,
		MAXIMUM_SCALE
	)
end

--[[
	The viewport in real pixels, as the engine reports it.
]]
function Module.viewport(): Vector2
	return realViewport()
end

--[[
	Whether touch is the primary input, which is when Roblox shows its
	thumbstick and jump button.
]]
function Module.isTouch(): boolean
	return prefersTouch()
end

-- Connections only in a running game: UI Labs and specs load a fresh copy of
-- this module on every reload, and a connection would keep each copy alive.
if RunService:IsRunning() then
	watchCamera()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
	GuiService:GetPropertyChangedSignal("ViewportDisplaySize"):Connect(refresh)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(refresh)
else
	refresh()
end

return Module
