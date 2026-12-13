local PuzzleSystem = {}

local function createPart(parent, size, pos, color, material)
    local p = Instance.new("Part")
    p.Size = size
    p.Position = pos
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.Anchored = true
    p.Parent = parent
    return p
end

-- Bangun Ruang Puzzle Tim dengan Minigame Sequence Tombol
function PuzzleSystem.BuildTeamRoom(teamName, teamColor, originPos, onCompleteCallback)
    local folder = Instance.new("Folder")
    folder.Name = teamName .. "_PuzzleRoom"
    folder.Parent = workspace

    -- Lantai & Dinding Ruang Puzzle (30x30 studs)
    createPart(folder, Vector3.new(30, 2, 30), originPos + Vector3.new(0, -1, 0), Color3.fromRGB(30, 30, 35), Enum.Material.Slate)
    createPart(folder, Vector3.new(2, 12, 30), originPos + Vector3.new(-14, 6, 0), teamColor, Enum.Material.Metal)
    createPart(folder, Vector3.new(2, 12, 30), originPos + Vector3.new(14, 6, 0), teamColor, Enum.Material.Metal)
    createPart(folder, Vector3.new(30, 12, 2), originPos + Vector3.new(0, 6, -14), teamColor, Enum.Material.Metal)

    -- Gerbang Utama menuju Maze (Tertutup sampai puzzle selesai)
    local gate = createPart(folder, Vector3.new(26, 12, 2), originPos + Vector3.new(0, 6, 14), teamColor, Enum.Material.Neon)
    gate.Name = "MazeGate"
    gate.Transparency = 0.25

    -- 4 Tombol Puzzle Warna (Harus ditekan berurutan 1 -> 2 -> 3 -> 4)
    local buttonColors = {
        Color3.fromRGB(255, 65, 65),   -- Merah
        Color3.fromRGB(65, 170, 255),  -- Biru
        Color3.fromRGB(255, 220, 50),  -- Kuning
        Color3.fromRGB(80, 255, 120)   -- Hijau
    }

    local currentStep = 1
    local solved = false
    local buttons = {}

    for i = 1, 4 do
        local btnPos = originPos + Vector3.new(-9 + (i - 1) * 6, 1, 0)
        local btn = createPart(folder, Vector3.new(4, 2, 4), btnPos, buttonColors[i], Enum.Material.Neon)
        btn.Name = "PuzzleButton_" .. i

        local cd = Instance.new("ClickDetector")
        cd.MaxActivationDistance = 15
        cd.Parent = btn

        buttons[i] = btn

        cd.MouseClick:Connect(function()
            if solved then return end
            if i == currentStep then
                btn.Material = Enum.Material.SmoothPlastic
                btn.Transparency = 0.5
                currentStep += 1

                if currentStep > 4 then
                    solved = true
                    gate.CanCollide = false
                    gate.Transparency = 0.85
                    gate.Color = Color3.fromRGB(0, 255, 170)
                    if onCompleteCallback then
                        onCompleteCallback(teamName)
                    end
                end
            else
                -- Reset urutan jika salah tekan
                currentStep = 1
                for _, b in ipairs(buttons) do
                    b.Material = Enum.Material.Neon
                    b.Transparency = 0
                end
            end
        end)
    end

    return folder, gate
end

return PuzzleSystem
