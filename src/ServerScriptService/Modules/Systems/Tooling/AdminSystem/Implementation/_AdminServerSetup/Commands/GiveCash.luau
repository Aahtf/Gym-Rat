--!strict

return {
	Name = "givecash",
	Description = "Gives a player cash. A negative amount takes it away, never below 0.",
	Group = "Admin",
	Args = {
		{
			Type = "player",
			Name = "player",
			Description = "Who gets the cash",
		},
		{
			Type = "integer",
			Name = "amount",
			Description = "Cash to give, or a negative amount to take",
		},
	},
}
