local TeamManager = {}

TeamManager.TeamsConfig = {
    { Name = "Red",    Color = Color3.fromRGB(235, 65, 65),  BrickColor = BrickColor.new("Bright red"),    PuzzlePos = Vector3.new(-45, 3, 60), PvPSpawn = Vector3.new(-25, 3, -25) },
    { Name = "Blue",   Color = Color3.fromRGB(65, 145, 255), BrickColor = BrickColor.new("Bright blue"),   PuzzlePos = Vector3.new(-15, 3, 60), PvPSpawn = Vector3.new(25, 3, -25) },
    { Name = "Green",  Color = Color3.fromRGB(70, 220, 110), BrickColor = BrickColor.new("Bright green"),  PuzzlePos = Vector3.new(15, 3, 60),  PvPSpawn = Vector3.new(-25, 3, 25) },
    { Name = "Yellow", Color = Color3.fromRGB(255, 215, 50), BrickColor = BrickColor.new("Bright yellow"), PuzzlePos = Vector3.new(45, 3, 60),  PvPSpawn = Vector3.new(25, 3, 25) }
}

-- Daftarkan objek Team ke layanan Teams Roblox
function TeamManager.SetupTeams(teamCount)
    local TeamsService = game:GetService("Teams")
    for _, oldTeam in ipairs(TeamsService:GetChildren()) do
        oldTeam:Destroy()
    end

    local activeTeams = {}
    local count = math.clamp(teamCount or 2, 2, 4)

    for i = 1, count do
        local cfg = TeamManager.TeamsConfig[i]
        local teamObj = Instance.new("Team")
        teamObj.Name = cfg.Name
        teamObj.TeamColor = cfg.BrickColor
        teamObj.AutoAssignable = false
        teamObj.Parent = TeamsService
        table.insert(activeTeams, { Instance = teamObj, Config = cfg, Members = {} })
    end

    return activeTeams
end

-- Acak daftar pemain dan bagi menjadi 2 PvP + 2 Puzzle per tim
function TeamManager.AssignPlayersAndRoles(playerList, activeTeams)
    -- Acak urutan pemain (Fisher-Yates Shuffle)
    local shuffled = { table.unpack(playerList) }
    for i = #shuffled, 2, -1 do
        local j = math.random(1, i)
        shuffled[i], shuffled[j] = shuffled[j], shuffled[i]
    end

    local assignments = {}
    local teamCount = #activeTeams

    for idx, player in ipairs(shuffled) do
        local teamIndex = ((idx - 1) % teamCount) + 1
        local teamData = activeTeams[teamIndex]
        table.insert(teamData.Members, player)

        -- Urutan ke-1 dan ke-2 di tim -> PvP | Urutan ke-3 dan ke-4 -> Puzzle
        local memberOrder = #teamData.Members
        local role = (memberOrder <= 2) and "PvP" or "Puzzle"

        player.Team = teamData.Instance
        player:SetAttribute("Role", role)

        -- Teleport karakter ke zona sesuai peran
        local spawnPos = (role == "PvP") and teamData.Config.PvPSpawn or teamData.Config.PuzzlePos
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            player.Character.HumanoidRootPart.CFrame = CFrame.new(spawnPos)
        end

        table.insert(assignments, {
            Player = player.Name,
            Team = teamData.Config.Name,
            Role = role,
            SpawnPos = spawnPos
        })
    end

    return assignments
end

return TeamManager
