local REPO_URL = "https://raw.githubusercontent.com/muharis112/roblox-maze-game/main/"

local function loadModule(name)
    if script and script:FindFirstChild(name) then
        return require(script[name])
    else
        return loadstring(game:HttpGet(REPO_URL .. name .. ".lua"))()
    end
end

local MazeGenerator  = loadModule("maze_generator")
local PuzzleSystem   = loadModule("puzzle_system")
local PvPArena       = loadModule("pvp_arena")
local TeamManager    = loadModule("team_manager")
local CombatSystem   = loadModule("combat_system")
local SabotageSystem = loadModule("sabotage_system")
local MazeHazards    = loadModule("maze_hazards")
local HudUI          = loadModule("hud_ui")
local RoundManager   = loadModule("round_manager")

local function buildNewRound()
    -- Bersihkan map ronde sebelumnya
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj.Name == "PvPArena" or obj.Name == "GeneratedMaze" or obj.Name:match("_PuzzleRoom$") then
            obj:Destroy()
        end
    end

    local players = game:GetService("Players"):GetPlayers()
    local teamCount = math.clamp(math.ceil(#players / 4), 2, 4)

    -- 1. Siapkan 2-4 Tim & Bagi Peran (2 PvP + 2 Puzzle)
    local activeTeams = TeamManager.SetupTeams(teamCount)
    TeamManager.AssignPlayersAndRoles(players, activeTeams)

    -- 2. Bagikan Senjata PvP & Pasang HUD UI
    for _, plr in ipairs(players) do
        CombatSystem.GivePvPWeapon(plr)
        HudUI.AttachToPlayer(plr, "Selesaikan Puzzle / Kuasai Arena!")
    end

    -- 3. Bangun Arena PvP + Hubungkan Sabotase Control Shrine
    local _, shrine = PvPArena.Build(Vector3.new(0, 0, 0), 80)
    shrine.Touched:Connect(function(hit)
        local plr = game:GetService("Players"):GetPlayerFromCharacter(hit.Parent)
        if plr and plr.Team then
            SabotageSystem.TriggerShrineSabotage(plr.Team.Name)
        end
    end)

    -- 4. Bangun Ruang Puzzle tiap tim + Hubungkan Buff ke rekan PvP
    for _, teamData in ipairs(activeTeams) do
        local cfg = teamData.Config
        local roomOrigin = Vector3.new(cfg.PuzzlePos.X, 0, cfg.PuzzlePos.Z)
        PuzzleSystem.BuildTeamRoom(
            cfg.Name,
            cfg.Color,
            roomOrigin,
            function(teamName) SabotageSystem.TriggerPuzzleBuff(teamName) end,
            function(solvedTeam)
                for _, p in ipairs(players) do
                    HudUI.AttachToPlayer(p, "Tim " .. solvedTeam .. " masuk ke Maze!")
                end
            end
        )
    end

    -- 5. Bangun Labirin Acak + Jebakan Hazard
    local mazeFolder, finishPortal = MazeGenerator.Build(Vector3.new(-60, 0, 80), 12, 12, 10, 12)
    MazeHazards.Populate(mazeFolder, Vector3.new(-60, 0, 80), 12, 12, 10)

    finishPortal.Touched:Connect(function(hit)
        if workspace:GetAttribute("RoundOver") then return end
        local plr = game:GetService("Players"):GetPlayerFromCharacter(hit.Parent)
        if plr and plr.Team then
            workspace:SetAttribute("RoundOver", true)
            for _, p in ipairs(players) do
                HudUI.AttachToPlayer(p, "PEMENANG: TIM " .. plr.Team.Name:upper() .. "!")
            end
        end
    end)
end

-- Jalankan siklus ronde otomatis
RoundManager.StartLoop(buildNewRound)
print("Seluruh 8 modul sistem game berhasil dimuat!")
