local UPDATE_PROTOCOL = "UPDATE_CLIENT"
local MANAGER_PROTOCOL = "UPDATE_MANAGER"
local INTERNAL_PROTOCOL = "UPDATE_INTERNAL"

local serverID = os.getComputerID()
local managerID = nil
local clientID = nil


print("Initializing...")
peripheral.find("modem", rednet.open)
local drive = peripheral.find("drive")
local drive_path = drive and drive.getMountPath()



local function connect_to_manager()
    repeat
        print("Connecting to Manager...")
        rednet.broadcast("connect", MANAGER_PROTOCOL)
        local id, msg = rednet.receive(MANAGER_PROTOCOL, 5)
        if msg == "manager" then
            managerID = id
        end
    until managerID ~= nil
    print("Connected to Manager with ID " ..managerID)
    print("Open for requests!")
    

end


local function reset()
    while true do
        print("resetting")
        rednet.send(managerID, "finished", MANAGER_PROTOCOL)
        local id, message = rednet.receive(MANAGER_PROTOCOL, 5)
        if not id then
            print("Timed Out, trying again!")
        else
            break
        end
    end
    
end

connect_to_manager()

while true do
    ::continue::
    print("Waiting for requests!")
    local id, message = rednet.receive(INTERNAL_PROTOCOL)
    
    if id ~= managerID then
        print("ERROR: RECEIVED INTERNAL PROTOCOL FROM POTENTIALLY MALICIOUS 3RD PARTY. ID: " ..id, 0)
        goto continue
    end
    rednet.send(managerID, true, INTERNAL_PROTOCOL)
    clientID = message
    print("Waiting for Client")
    local count = 0
    ::jump::
    
    local id, program_name = rednet.receive(UPDATE_PROTOCOL, 5)
    if not id then
        print("Request Timed Out, restarting")
        reset()
        goto continue
    elseif id ~= clientID and count < 10 then
        count = count + 1
        print("Received Message from wrong Client ID " ..id.. "retrying")
        goto jump
    elseif id ~= clientID and count == 10 then
        print("Too many requests from 3rd party actor with id: "..id)
        reset()
        goto continue
    end
    local file_path = fs.combine(drive_path, program_name)
    local file = fs.open(file_path, "r")
    local data = file.readAll()
    rednet.send(clientID, data, UPDATE_PROTOCOL)
    file.close()
    print("file transfered, restarting")
    



    
    reset()
end

