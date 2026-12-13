local MazeGenerator = {}

local function createPart(parent, size, pos, color, material, anchored)
    local part = Instance.new("Part")
    part.Size = size
    part.Position = pos
    part.Color = color
    part.Material = material or Enum.Material.SmoothPlastic
    part.Anchored = (anchored == nil) and true or anchored
    part.Parent = parent
    return part
end

function MazeGenerator.Build(originPos, cols, rows, cellSize, wallHeight)
    local folder = Instance.new("Folder")
    folder.Name = "GeneratedMaze"
    folder.Parent = workspace

    local width = cols * cellSize
    local depth = rows * cellSize

    -- Lantai Labirin
    createPart(
        folder,
        Vector3.new(width, 2, depth),
        originPos + Vector3.new(width / 2, -1, depth / 2),
        Color3.fromRGB(35, 35, 45),
        Enum.Material.Slate
    )

    -- Inisialisasi grid sel
    local grid = {}
    for x = 1, cols do
        grid[x] = {}
        for z = 1, rows do
            grid[x][z] = {
                visited = false,
                walls = { north = true, south = true, east = true, west = true }
            }
        end
    end

    -- Algoritma Recursive Backtracker
    local stack = {}
    local current = { x = 1, z = 1 }
    grid[1][1].visited = true

    local function getUnvisitedNeighbors(cx, cz)
        local list = {}
        if cz > 1 and not grid[cx][cz - 1].visited then table.insert(list, { x = cx, z = cz - 1, dir = "north", opp = "south" }) end
        if cz < rows and not grid[cx][cz + 1].visited then table.insert(list, { x = cx, z = cz + 1, dir = "south", opp = "north" }) end
        if cx < cols and not grid[cx + 1][cz].visited then table.insert(list, { x = cx + 1, z = cz, dir = "east", opp = "west" }) end
        if cx > 1 and not grid[cx - 1][cz].visited then table.insert(list, { x = cx - 1, z = cz, dir = "west", opp = "east" }) end
        return list
    end

    while true do
        local neighbors = getUnvisitedNeighbors(current.x, current.z)
        if #neighbors > 0 then
            local nextCell = neighbors[math.random(1, #neighbors)]
            table.insert(stack, current)
            grid[current.x][current.z].walls[nextCell.dir] = false
            grid[nextCell.x][nextCell.z].walls[nextCell.opp] = false
            grid[nextCell.x][nextCell.z].visited = true
            current = { x = nextCell.x, z = nextCell.z }
        elseif #stack > 0 then
            current = table.remove(stack)
        else
            break
        end
    end

    -- Acak posisi baris Start (sisi Barat/Kiri) dan Finish (sisi Timur/Kanan)
    local startRow = math.random(1, rows)
    local finishRow = math.random(1, rows)
    grid[1][startRow].walls.west = false
    grid[cols][finishRow].walls.east = false

    -- Render dinding 3D ke Workspace
    local wallThick = 2
    for x = 1, cols do
        for z = 1, rows do
            local cell = grid[x][z]
            local baseX = originPos.X + (x - 1) * cellSize
            local baseZ = originPos.Z + (z - 1) * cellSize
            local yPos = originPos.Y + (wallHeight / 2)

            if cell.walls.north then
                createPart(folder, Vector3.new(cellSize + wallThick, wallHeight, wallThick), Vector3.new(baseX + cellSize/2, yPos, baseZ), Color3.fromRGB(60, 70, 95), Enum.Material.Brick)
            end
            if cell.walls.west then
                createPart(folder, Vector3.new(wallThick, wallHeight, cellSize + wallThick), Vector3.new(baseX, yPos, baseZ + cellSize/2), Color3.fromRGB(60, 70, 95), Enum.Material.Brick)
            end
            if z == rows and cell.walls.south then
                createPart(folder, Vector3.new(cellSize + wallThick, wallHeight, wallThick), Vector3.new(baseX + cellSize/2, yPos, baseZ + cellSize), Color3.fromRGB(60, 70, 95), Enum.Material.Brick)
            end
            if x == cols and cell.walls.east then
                createPart(folder, Vector3.new(wallThick, wallHeight, cellSize + wallThick), Vector3.new(baseX + cellSize, yPos, baseZ + cellSize/2), Color3.fromRGB(60, 70, 95), Enum.Material.Brick)
            end
        end
    end

    -- Penanda Start & Portal Finish di koordinat baris acak
    local startPos = originPos + Vector3.new(-4, 4, (startRow - 0.5) * cellSize)
    local startMarker = createPart(folder, Vector3.new(2, 10, 10), startPos, Color3.fromRGB(80, 180, 255), Enum.Material.Neon)
    startMarker.Name = "StartMarker"
    startMarker.CanCollide = false
    startMarker.Transparency = 0.6

    local finishPos = originPos + Vector3.new(cols * cellSize + 8, 4, (finishRow - 0.5) * cellSize)
    local finishPortal = createPart(folder, Vector3.new(4, 10, 10), finishPos, Color3.fromRGB(0, 255, 170), Enum.Material.Neon)
    finishPortal.Name = "FinishPortal"
    finishPortal.CanCollide = false

    return folder, finishPortal, startPos
end

return MazeGenerator
