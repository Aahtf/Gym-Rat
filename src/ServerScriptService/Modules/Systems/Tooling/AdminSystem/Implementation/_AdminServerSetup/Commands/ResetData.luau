--!strict

return {
	Name = "resetdata",
	Description = 'Starts a player\'s saved data over. Type "confirm" at the end to do it.',
	Group = "Admin",
	Args = {
		{
			Type = "player",
			Name = "player",
			Description = "Whose data to reset",
		},
		{
			Type = "string",
			Name = "confirm",
			Description = 'Type "confirm" to reset',
			Optional = true,
		},
	},
}
