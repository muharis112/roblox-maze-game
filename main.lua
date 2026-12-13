local REPO_URL = "https://raw.githubusercontent.com/muharis112/roblox-maze-game/main/"

local function loadModule(name)
    if script and script:FindFirstChild(name) then
        return require(script[name])
    else
        return loadstring(game:HttpGet(REPO_URL .. name .. ".lua"))()
    end
end

local MazeGenerator = loadModule("maze_generator")
local PuzzleSystem = loadModule("puzzle_system")
local PvPArena = loadModule("pvp_arena")

for _, objName in ipairs({"PvPArena", "Red_PuzzleRoom", "Blue_PuzzleRoom", "GeneratedMaze"}) do
    local old = workspace:FindFirstChild(objName)
    if old then old:Destroy() end
end

PvPArena.Build(Vector3.new(0, 0, 0), 80)

PuzzleSystem.BuildTeamRoom("Red", Color3.fromRGB(235, 65, 65), Vector3.new(-25, 0, 60), function(team)
    print(team .. " membuka gerbang Maze!")
end)

PuzzleSystem.BuildTeamRoom("Blue", Color3.fromRGB(65, 145, 255), Vector3.new(25, 0, 60), function(team)
    print(team .. " membuka gerbang Maze!")
end)

local _, finishPortal = MazeGenerator.Build(Vector3.new(-60, 0, 80), 12, 12, 10, 12)

finishPortal.Touched:Connect(function(hit)
    local player = game.Players:GetPlayerFromCharacter(hit.Parent)
    if player then
        print("PEMENANG RONDE: " .. player.Name)
    end
end)

print("Map Teamwork Puzzle-Maze + PvP berhasil dibangun!")
