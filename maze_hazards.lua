local MazeHazards = {}

function MazeHazards.Populate(mazeFolder, originPos, cols, rows, cellSize)
    local count = math.floor((cols * rows) * 0.15) -- 15% dari total sel berisi hazard/buff

    for i = 1, count do
        local rx = math.random(2, cols - 1)
        local rz = math.random(2, rows - 1)
        local pos = originPos + Vector3.new((rx - 0.5) * cellSize, 0.3, (rz - 0.5) * cellSize)

        local isTrap = (math.random() > 0.45)
        local pad = Instance.new("Part")
        pad.Size = Vector3.new(cellSize * 0.6, 0.5, cellSize * 0.6)
        pad.Position = pos
        pad.Anchored = true
        pad.CanCollide = false
        pad.Material = Enum.Material.Neon
        pad.Color = isTrap and Color3.fromRGB(255, 40, 60) or Color3.fromRGB(40, 220, 255)
        pad.Name = isTrap and "LaserHazard" or "SpeedPad"
        pad.Parent = mazeFolder

        pad.Touched:Connect(function(hit)
            local hum = hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
            if not hum then return end
            if isTrap then
                hum:TakeDamage(20)
            else
                hum.WalkSpeed = 26
                task.delay(3, function() if hum then hum.WalkSpeed = 16 end end)
            end
        end)
    end
end

return MazeHazards
