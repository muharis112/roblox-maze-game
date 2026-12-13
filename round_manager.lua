local RoundManager = {}

function RoundManager.StartLoop(startMatchCallback)
    task.spawn(function()
        while true do
            -- Fase 1: Intermission / Lobby (15 detik)
            for t = 15, 1, -1 do
                workspace:SetAttribute("GameState", "Lobby: " .. t .. "s")
                task.wait(1)
            end

            -- Fase 2: Mulai Ronde Baru
            workspace:SetAttribute("RoundOver", false)
            startMatchCallback()

            -- Fase 3: Tunggu sampai ada pemenang atau waktu 300 detik habis
            local elapsed = 0
            while elapsed < 300 and not workspace:GetAttribute("RoundOver") do
                workspace:SetAttribute("GameState", "Sisa Waktu: " .. (300 - elapsed) .. "s")
                task.wait(1)
                elapsed += 1
            end

            task.wait(5) -- Jeda perayaan pemenang sebelum reset
        end
    end)
end

return RoundManager
