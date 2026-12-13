local CombatSystem = {}

function CombatSystem.GivePvPWeapon(player)
    if player:GetAttribute("Role") ~= "PvP" then return end
    local backpack = player:FindFirstChild("Backpack")
    if not backpack then return end

    local tool = Instance.new("Tool")
    tool.Name = "EnergyBlade"
    tool.RequiresHandle = true

    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(0.8, 0.8, 4.5)
    handle.Color = player.Team and player.Team.TeamColor.Color or Color3.fromRGB(255, 255, 255)
    handle.Material = Enum.Material.Neon
    handle.Parent = tool

    local debounce = false
    handle.Touched:Connect(function(hit)
        if debounce then return end
        local targetChar = hit.Parent
        local targetHum = targetChar and targetChar:FindFirstChildOfClass("Humanoid")
        local targetPlayer = game:GetService("Players"):GetPlayerFromCharacter(targetChar)

        if targetHum and targetPlayer and targetPlayer ~= player then
            -- Cegah melukai rekan satu tim
            if targetPlayer.Team == player.Team then return end
            debounce = true
            targetHum:TakeDamage(25)
            task.delay(0.45, function() debounce = false end)
        end
    end)

    tool.Parent = backpack
end

return CombatSystem
