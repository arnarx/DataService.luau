--!strict

--// made by arnarx >:D

--// heads up!
--[[
- VS Code doesnt recognize "const"
- its a rather newer feature in luau
- it might warn you
- but just keep in mind it works in studio!
]]

--// Services
const DataStoreService = game:GetService("DataStoreService")
const Players = game:GetService("Players")

--// The config module!!
const Config = require(script.Parent.Config) -- make sure this is right

--// DataStore!
const DataStore = DataStoreService:GetDataStore(Config.Settings.DataStoreName)

local DataService = {}

--// Table to store loaded players!
local loadedPlayers: {[Player]: boolean} = {}

--// function to use the key
local function getKey(player: Player)
	return "Player_"..player.UserId -- this is the key the playerss data will be stored on!
end

--// lil function to create leaderstats!
local function createLeaderstats(player: Player): (Folder, {[string]: IntValue})
	local leaderstats = Instance.new("Folder", player) -- sets player as parent too!
	leaderstats.Name = "leaderstats" -- never change this name!!
	
	-- table to store all leaderstats
	local leaderstatsTable: {[string]: IntValue } = {}
	
	--// loops through all of the leaderstat names and creates them
	for _, leaderstatName: string in Config.PlayerData.leaderstatNames do
		local leaderstat = Instance.new("IntValue", leaderstats)
		leaderstat.Name = leaderstatName
		leaderstat.Value = 0 -- default value
		
		leaderstatsTable[leaderstatName] = leaderstat -- we add it to the table
	end
	
	return leaderstats, leaderstatsTable -- we return this for later use!
end

function DataService.LoadData(player: Player)
	--// check for leaderstat
	local leaderstats, leaderstatsTable = createLeaderstats(player)
	if not leaderstats or not leaderstatsTable then
		warn("[DataService] could not find leaderstats for: "..player.Name)
		return
	end
	
	--// in this function we fetch the data!
	local success, data = pcall(function()
		return DataStore:GetAsync(getKey(player))
	end)
	
	--// check if the data loaded!
	if success then
		loadedPlayers[player] = true -- put player in table!
		
		if data ~= nil then
			print(player.Name.." data loaded!")
			
			for statName, statInstance in leaderstatsTable do
				local statValue = data[statName]
				
				if typeof(statValue) == "number" then
					statInstance.Value = math.max(0, math.floor(statValue)) --// we floor the value and make sure it is not negative
				else
					warn("Invalid data for: "..player.Name)
				end
				
			end
		else
			print("No data found for: "..player.Name)
		end
			
	--// handle errors
	elseif not success then
		warn(player.Name.." data NOT loaded, kicking player")
		player:Kick("Your data failed to load, please rejoin!") --// kick the player (so we dont overwrite)
	end
end

--// function to save data
function DataService.SaveData(player: Player)
	-- check if is in loaded table, else dont ssave
	if not loadedPlayers[player] then
		warn(player.Name.." data is not loaded, so it will not save")
		return
	end
	
	--// find the player's existing leaderstats folder
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats or not leaderstats:IsA("Folder") then
		warn("[DataService] could not find leaderstats for: " .. player.Name)
		return
	end
	
	local data: {[string]: number} = {}
	
	for _, leaderstat in leaderstats:GetChildren() do
		if leaderstat:IsA("IntValue") then
			data[leaderstat.Name] = leaderstat.Value
		end
	end
	
	--// here we handle saving data!
	local success, err = pcall(function()
		DataStore:UpdateAsync(getKey(player), function()-- UpdateAsync is better than SetAsync im pretty sure!
			return data
		end)
	end)
	
	if success then
		print("Data saved for: "..player.Name)
	else
		warn("Data not saved for: "..player.Name.." reason: "..tostring(err))
	end
end

--// function to save EVERYONES data incase something happens!
--(lil AI assisted for the remaining thing btw)
function DataService.SaveAll()
	local remaining = 0

	for player: Player, isLoaded in pairs(loadedPlayers) do
		if isLoaded then
			remaining += 1

			task.spawn(function()
				DataService.SaveData(player)
				remaining -= 1
			end)
		end
	end

	while remaining > 0 do
		task.wait()
	end
end

function DataService.StartAutoSave(player: Player)
	local autoSaveEnabled: boolean? = Config.Settings.AutoSaveEnabled
	local autoSaveInterval: number? = Config.Settings.AutoSaveInterval or 60
	
	if autoSaveEnabled then
		while player:IsDescendantOf(Players) do
			task.wait(autoSaveInterval)
			DataService.SaveData(player)
		end
	end
end

--// Master function (init)
function DataService.Init()
	Players.PlayerAdded:Connect(function(player: Player)
		DataService.LoadData(player)
		DataService.StartAutoSave(player)
	end)
	
	Players.PlayerRemoving:Connect(function(player: Player)
		DataService.SaveData(player)
		loadedPlayers[player] = nil
	end)
	
	game:BindToClose(function()
		DataService.SaveAll()
	end)
end

return DataService