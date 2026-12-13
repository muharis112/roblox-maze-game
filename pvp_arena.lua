local PvPArena = {}

local function createPart(parent, size, pos, color, material)
    local p = Instance.new("Part")
    p.Size = size
    p.Position = pos
    p.Color = color
    p.Material = material or Enum.Material.Concrete
    p.Anchored = true
    p.Parent = parent
    return p
end

function PvPArena.Build(originPos, arenaSize)
    local folder = Instance.new("Folder")
    folder.Name = "PvPArena"
    folder.Parent = workspace

    createPart(folder, Vector3.new(arenaSize, 2, arenaSize), originPos + Vector3.new(0, -1, 0), Color3.fromRGB(45, 48, 56), Enum.Material.Concrete)

    local offset = arenaSize * 0.25
    for _, off in ipairs({
        Vector3.new(-offset, 4, -offset),
        Vector3.new(offset, 4, -offset),
        Vector3.new(-offset, 4, offset),
        Vector3.new(offset, 4, offset)
    }) do
        createPart(folder, Vector3.new(6, 8, 6), originPos + off, Color3.fromRGB(75, 80, 95), Enum.Material.Brick)
    end

    local shrine = createPart(folder, Vector3.new(10, 1, 10), originPos + Vector3.new(0, 0.5, 0), Color3.fromRGB(255, 255, 255), Enum.Material.Neon)
    shrine.Name = "ControlShrine"

    shrine.Touched:Connect(function(hit)
        local hum = hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = 24
            task.delay(6, function()
                if hum then hum.WalkSpeed = 16 end
            end)
        end
    end)

    return folder, shrine
end

return PvPArena
