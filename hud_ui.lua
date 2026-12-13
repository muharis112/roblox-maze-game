local HudUI = {}

function HudUI.AttachToPlayer(player, statusText)
    local pGui = player:FindFirstChild("PlayerGui")
    if not pGui then return end

    local old = pGui:FindFirstChild("MazeGameHUD")
    if old then old:Destroy() end

    local sg = Instance.new("ScreenGui")
    sg.Name = "MazeGameHUD"
    sg.ResetOnSpawn = false
    sg.Parent = pGui

    local topBar = Instance.new("Frame")
    topBar.Size = UDim2.new(0, 320, 0, 54)
    topBar.Position = UDim2.new(0.5, -160, 0, 12)
    topBar.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
    topBar.BackgroundTransparency = 0.2
    topBar.Parent = sg

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = topBar

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -16, 1, -8)
    label.Position = UDim2.new(0, 8, 0, 4)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    local role = player:GetAttribute("Role") or "Spectator"
    local team = player.Team and player.Team.Name or "None"
    label.Text = string.format("[%s | Role: %s]\n%s", team, role, statusText or "Match Berlangsung")
    label.Parent = topBar
end

return HudUI
