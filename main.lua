local REPO_URL = "https://raw.githubusercontent.com/muharis112/roblox-maze-game/main/"

local function loadModule(name)
    if script and script:FindFirstChild(name) then
        return require(script[name])
    else
        return loadstring(game:HttpGet(REPO_URL .. name .. ".lua"))()
    end
end

local MazeGenerator = loadModule("maze_generator")
local PuzzleSystem  = loadModule("puzzle_system")
local PvPArena      = loadModule("pvp_arena")
local TeamManager   = loadModule("team_manager")

-- Bersihkan map lama
for _, obj in ipairs(workspace:GetChildren()) do
    if obj.Name == "PvPArena" or obj.Name == "GeneratedMaze" or obj.Name:match("_PuzzleRoom$") then
        obj:Destroy()
    end
end

local players = game:GetService("Players"):GetPlayers()
-- Tentukan jumlah tim otomatis (2 tim jika <= 8 pemain, 3 tim jika <= 12, 4 tim jika > 12)
local teamCount = math.clamp(math.ceil(#players / 4), 2, 4)

-- 1. Siapkan Tim & Bagi Peran (2 PvP + 2 Puzzle per tim)
local activeTeams = TeamManager.SetupTeams(teamCount)
local roleList = TeamManager.AssignPlayersAndRoles(players, activeTeams)

-- 2. Bangun Arena PvP Tengah
PvPArena.Build(Vector3.new(0, 0, 0), 80)

-- 3. Bangun Ruang Puzzle untuk tiap tim aktif
for _, teamData in ipairs(activeTeams) do
    local cfg = teamData.Config
    local roomOrigin = Vector3.new(cfg.PuzzlePos.X, 0, cfg.PuzzlePos.Z)
    PuzzleSystem.BuildTeamRoom(cfg.Name, cfg.Color, roomOrigin, function(solvedTeam)
        print("[GERBANG TERBUKA] Tim " .. solvedTeam .. " selesai puzzle dan masuk ke Maze!")
    end)
end

-- 4. Bangun Labirin Acak di ujung Ruang Puzzle
local _, finishPortal = MazeGenerator.Build(Vector3.new(-60, 0, 80), 12, 12, 10, 12)

finishPortal.Touched:Connect(function(hit)
    local player = game:GetService("Players"):GetPlayerFromCharacter(hit.Parent)
    if player and player.Team then
        print("PEMENANG RONDE: Tim " .. player.Team.Name .. " (Disentuh oleh " .. player.Name .. ")")
    end
end)

print("Map & " .. teamCount .. " Tim siap bertanding!")
