--!strict

export type Theme = {
	Panel: Color3,
	Outline: Color3,
	Text: Color3,
	Accent: Color3,
	MeterTrack: Color3,
	FullPanel: Color3,
	FullText: Color3,
	GoodPanel: Color3,
	GoodText: Color3,
	-- Outlines text drawn straight over the world, so it reads on any backdrop.
	TextStroke: Color3,
}

local Module = {}

-- Everywhere but a rival gym: cream panels, navy outlines, orange highlights.
Module.Day = table.freeze({
	Panel = Color3.fromRGB(255, 244, 222),
	Outline = Color3.fromRGB(27, 38, 79),
	Text = Color3.fromRGB(27, 38, 79),
	Accent = Color3.fromRGB(255, 140, 0),
	MeterTrack = Color3.fromRGB(232, 214, 186),
	FullPanel = Color3.fromRGB(214, 48, 49),
	FullText = Color3.fromRGB(255, 255, 255),
	GoodPanel = Color3.fromRGB(39, 160, 72),
	GoodText = Color3.fromRGB(255, 255, 255),
	TextStroke = Color3.fromRGB(27, 38, 79),
}) :: Theme

-- Inside a rival gym: dark navy panels with night-vision green.
Module.Heist = table.freeze({
	Panel = Color3.fromRGB(14, 20, 44),
	Outline = Color3.fromRGB(46, 204, 113),
	Text = Color3.fromRGB(120, 255, 160),
	Accent = Color3.fromRGB(120, 255, 160),
	MeterTrack = Color3.fromRGB(32, 44, 78),
	FullPanel = Color3.fromRGB(214, 48, 49),
	FullText = Color3.fromRGB(255, 255, 255),
	GoodPanel = Color3.fromRGB(39, 160, 72),
	GoodText = Color3.fromRGB(255, 255, 255),
	TextStroke = Color3.fromRGB(14, 20, 44),
}) :: Theme

return Module
