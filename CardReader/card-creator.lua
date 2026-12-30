local manipulator = peripheral.find("magnetic_card_manipulator")
local drive = peripheral.find("drive_1")
local args = {...}

local function create_card(sec_level)
    
    if manipulator.hasCard() then
        manipulator.writeCard(sec_level)
        if sec_level == "5" then
            manipulator.setLabel("O5 KEYCARD")
        else
            manipulator.setLabel(string.format("L%s Keycard", sec_level))
        end
        
        
        
    end
end


create_card(args[1])