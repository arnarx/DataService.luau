--!strict

-- i already made the defalt settings!
-- (atleast recommended ssettings)

export type Settings = {
	DataStoreName: string, -- must be a datastore name to ssave
	AutoSaveEnabled : boolean?, -- optional (i recommend tho!)
	AutoSaveInterval: number?, -- just set the time, i recommend 60!
}

export type PlayerData = {
	leaderstatNames: {string},
}

export type DataConfig = {
	Settings: Settings,
	PlayerData: PlayerData,
}

-- HERE YOU ACTUALLY TYPE YOUR OWN SETTINGS
local Config: DataConfig = {
	Settings = {
		DataStoreName = "PlayerData", -- this will be the name of the datastore! (changing datastores starts completly new data!)
		AutoSaveEnabled = true, -- self explantory, but saves every 10 seconds!
		AutoSaveInterval = 60, -- DONT BUT BELOW 30! IT WILL JUST SPAM TOO MANY REQUESTS
	},
	
	PlayerData = {
		leaderstatNames = {
			"Money",
			"Level",
		}
	}
}

return Config