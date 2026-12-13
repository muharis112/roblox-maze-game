local SabotageSystem = {}

-- Buff ke pemain PvP saat rekan Puzzle menyelesaikan tahapan
function SabotageSystem.TriggerPuzzleBuff(teamName)
    for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
        if plr.Team and plr.Team.Name == teamName and plr:GetAttribute("Role") == "PvP" then
            local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.WalkSpeed = 24
                hum.Health = math.min(hum.MaxHealth, hum.Health + 35)
                task.delay(8, function()
                    if hum then hum.WalkSpeed = 16 end
                end)
            end
        end
    end
end

-- Sabotase ke pemain Puzzle lawan saat tim menguasai Control Shrine
function SabotageSystem.TriggerShrineSabotage(attackerTeamName)
    for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
        if plr.Team and plr.Team.Name ~= attackerTeamName and plr:GetAttribute("Role") == "Puzzle" then
            local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.WalkSpeed = 8 -- Melambatkan gerakan pemain puzzle lawan selama 5 detik
                task.delay(5, function()
                    if hum then hum.WalkSpeed = 16 end
                end)
            end
        end
    end
end

return SabotageSystem
