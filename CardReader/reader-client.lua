local LEVEL = 1
local PLAYER_DETECTOR_NUM = "1"
local READ_PLAYER = true
local OUTPUT = "left"



local card = peripheral.find("magnetic_card_manipulator")
local player = peripheral.find("playerDetector_" ..PLAYER_DETECTOR_NUM)

local function readCard()
    local data = "0"
    if card.hasCard() then
        data = card.readCard()
        card.ejectCard()
        if data == nil then
            data = "0"
        end
        if tonumber(data) >= LEVEL then
            if READ_PLAYER then
                local banned = ReadPlayer()
                if banned then
                    return false
                end
            end
            redstone.setOutput(OUTPUT, true)
            os.sleep(5)
            redstone.setOutput(OUTPUT,false)
        end
    end
    os.sleep(1)
    
end

function ReadPlayer()
    rednet.open("front")
    local event, username, device = os.pullEvent("playerClick")
    print(username)
    rednet.send(49,username)
    local id,message = rednet.receive()
    if message then
        return true
    else
        return false
    end
end

while true do
    readCard()
end

