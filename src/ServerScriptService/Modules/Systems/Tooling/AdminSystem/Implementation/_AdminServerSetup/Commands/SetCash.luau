--!strict

return {
	Name = "setcash",
	Description = "Sets a player's cash.",
	Group = "Admin",
	Args = {
		{
			Type = "player",
			Name = "player",
			Description = "Whose cash to set",
		},
		{
			Type = "nonNegativeInteger",
			Name = "amount",
			Description = "Their new cash, 0 or more",
		},
	},
}
