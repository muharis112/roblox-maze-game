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

function PuzzleSystem.BuildTeamRoom(teamName, teamColor, originPos, onStepBuff, onCompleteCallback)
    local folder = Instance.new("Folder")
    folder.Name = teamName .. "_PuzzleRoom"
    folder.Parent = workspace

    createPart(folder, Vector3.new(30, 2, 30), originPos + Vector3.new(0, -1, 0), Color3.fromRGB(30, 30, 35), Enum.Material.Slate)
    createPart(folder, Vector3.new(2, 12, 30), originPos + Vector3.new(-14, 6, 0), teamColor, Enum.Material.Metal)
    createPart(folder, Vector3.new(2, 12, 30), originPos + Vector3.new(14, 6, 0), teamColor, Enum.Material.Metal)
    createPart(folder, Vector3.new(30, 12, 2), originPos + Vector3.new(0, 6, -14), teamColor, Enum.Material.Metal)

    local gate = createPart(folder, Vector3.new(26, 12, 2), originPos + Vector3.new(0, 6, 14), teamColor, Enum.Material.Neon)
    gate.Name = "MazeGate"
    gate.Transparency = 0.25

    -- Bagian A: Sequence 4 Tombol Warna
    local colors = {
        Color3.fromRGB(255, 65, 65),
        Color3.fromRGB(65, 170, 255),
        Color3.fromRGB(255, 220, 50),
        Color3.fromRGB(80, 255, 120)
    }

    local currentStep = 1
    local seqSolved = false
    local coopSolved = false
    local buttons = {}

    local function checkAllSolved()
        if seqSolved and coopSolved then
            gate.CanCollide = false
            gate.Transparency = 0.85
            gate.Color = Color3.fromRGB(0, 255, 170)
            if onCompleteCallback then onCompleteCallback(teamName) end
        end
    end

    for i = 1, 4 do
        local btn = createPart(folder, Vector3.new(4, 2, 4), originPos + Vector3.new(-9 + (i - 1) * 6, 1, -4), colors[i], Enum.Material.Neon)
        local cd = Instance.new("ClickDetector")
        cd.MaxActivationDistance = 15
        cd.Parent = btn
        buttons[i] = btn

        cd.MouseClick:Connect(function()
            if seqSolved then return end
            if i == currentStep then
                btn.Transparency = 0.5
                currentStep += 1
                if onStepBuff then onStepBuff(teamName) end
                if currentStep > 4 then
                    seqSolved = true
                    checkAllSolved()
                end
            else
                currentStep = 1
                for _, b in ipairs(buttons) do b.Transparency = 0 end
            end
        end)
    end

    -- Bagian B: Co-op Dual Switch (2 pemain wajib menekan 2 saklar dalam 1.5 detik)
    local switchTimeA, switchTimeB = 0, 0
    local swA = createPart(folder, Vector3.new(4, 2, 4), originPos + Vector3.new(-9, 1, 6), Color3.fromRGB(255, 120, 0), Enum.Material.Neon)
    local swB = createPart(folder, Vector3.new(4, 2, 4), originPos + Vector3.new(9, 1, 6), Color3.fromRGB(255, 120, 0), Enum.Material.Neon)

    local cdA = Instance.new("ClickDetector"); cdA.Parent = swA
    local cdB = Instance.new("ClickDetector"); cdB.Parent = swB

    local function verifyCoop()
        if coopSolved then return end
        if math.abs(switchTimeA - switchTimeB) <= 1.5 and switchTimeA > 0 and switchTimeB > 0 then
            coopSolved = true
            swA.Color = Color3.fromRGB(0, 255, 170)
            swB.Color = Color3.fromRGB(0, 255, 170)
            if onStepBuff then onStepBuff(teamName) end
            checkAllSolved()
        end
    end

    cdA.MouseClick:Connect(function() switchTimeA = os.clock(); verifyCoop() end)
    cdB.MouseClick:Connect(function() switchTimeB = os.clock(); verifyCoop() end)

    return folder, gate
end

return PuzzleSystem
