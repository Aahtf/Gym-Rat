--!strict

return {
	Name = "notify",
	Description = 'Shows a player a toast. Put a message of several words in quotes: notify Lifter good "Gym unlocked"',
	Group = "Admin",
	Args = {
		{
			Type = "player",
			Name = "player",
			Description = "Who sees the toast",
		},
		{
			Type = "string",
			Name = "kind",
			Description = "good, warning, or info",
		},
		{
			Type = "string",
			Name = "message",
			Description = "What the toast says",
		},
	},
}
