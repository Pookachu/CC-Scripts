-- Wrap the peripheral on the back
local chest = peripheral.wrap("back")

-- Safety check to ensure a chest is actually there
if not chest then
    print("Error: No inventory found on the back!")
    return
end

print("Monitoring chest... Press Ctrl+T to stop.")

while true do
    local isFull = true
    local size = chest.size()
    
    -- Check every slot in the chest
    for slot = 1, size do
        local item = chest.getItemDetail(slot)
        
        -- If any slot is empty (nil), the chest isn't full
        if not item then
            isFull = false
            break
        end
        
        -- Optional: Check if the stack is at its max capacity
        -- This ensures it's truly "full" and not just "has one item in every slot"
        if item.count < 64 then
            isFull = false
            break
        end
    end

    -- Output redstone signal to the top
    if isFull then
        redstone.setOutput("top", true)
        print("Status: Chest Full - Signal ON ")
    else
        redstone.setOutput("top", false)
        print("Status: Space available - Signal OFF")
    end

    -- Wait 2 seconds before checking again to prevent lag
    sleep(2)
end