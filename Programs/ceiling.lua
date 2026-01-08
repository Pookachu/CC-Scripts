local tArgs = { ... }
if #tArgs ~= 2 then
    print("Usage: ceiling <width> <length>")
    return
end

local width, length = tonumber(tArgs[1]), tonumber(tArgs[2])
local xPos, zPos, face = 0, 0, 0 -- 0:North, 1:East, 2:South, 3:West

-- Helper: Turn and track direction
local function turn(dir)
    if dir == "right" then
        turtle.turnRight()
        face = (face + 1) % 4
    else
        turtle.turnLeft()
        face = (face - 1) % 4
    end
end

-- Helper: Move and track coordinates
local function move()
    while not turtle.forward() do
        turtle.dig()
        sleep(0.5)
    end
    if face == 0 then zPos = zPos + 1
    elseif face == 1 then xPos = xPos + 1
    elseif face == 2 then zPos = zPos - 1
    elseif face == 3 then xPos = xPos - 1
    end
end

-- Navigation: Go to specific coordinate
local function goTo(targetX, targetZ)
    -- Align X
    while xPos < targetX do while face ~= 1 do turn("right") end move() end
    while xPos > targetX do while face ~= 3 do turn("right") end move() end
    -- Align Z
    while zPos < targetZ do while face ~= 0 do turn("right") end move() end
    while zPos > targetZ do while face ~= 2 do turn("right") end move() end
end

local function hasBlocks()
    for i = 1, 16 do
        if turtle.getItemCount(i) > 0 then return true end
    end
    return false
end

local function handleRefill()
    print("Out of blocks! Returning to base...")
    local savedX, savedZ, savedFace = xPos, zPos, face
    
    goTo(0, 0) -- Return to start
    print("Waiting for blocks in inventory...")
    
    while not hasBlocks() do
        os.pullEvent("turtle_inventory") -- Resumes when inventory changes
    end
    
    print("Blocks received! Resuming...")
    goTo(savedX, savedZ)
    while face ~= savedFace do turn("right") end
end

local function placeCeiling()
    if not hasBlocks() then handleRefill() end
    if turtle.detectUp() then turtle.digUp() end
    
    for i = 1, 16 do
        if turtle.getItemCount(i) > 0 then
            turtle.select(i)
            if turtle.placeUp() then return end
        end
    end
end

-- Main Loop
print("Starting " .. width .. "x" .. length .. " ceiling.")
for w = 1, width do
    for l = 1, length do
        placeCeiling()
        if l < length then move() end
    end
    
    if w < width then
        if w % 2 ~= 0 then
            turn("right") move() turn("right")
        else
            turn("left") move() turn("left")
        end
    end
end

print("Finished! Returning home...")
goTo(0, 0)
while face ~= 0 do turn("right") end
print("Task complete.")