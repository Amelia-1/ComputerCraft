local UPDATE_PROTOCOL = "UPDATE_CLIENT"
local MANAGER_PROTOCOL = "UPDATE_MANAGER"
local INTERNAL_PROTOCOL = "UPDATE_INTERNAL"


local server_IDs = {}
local drive = nil
local path = nil
local manager_ID = nil

local function handle_manager_protocol(id, message)

    print("Server broadcast received from Server with ID " .. id)

    if message == "connect" then
        server_IDs[id] = true
        print("Server ID " ..id.. " initialized!")
    elseif message == "finished" then
        server_IDs[id] = true
        print("Server "..id.." open for requests")
    end
    rednet.send(id, "manager", MANAGER_PROTOCOL)

end

local function handle_update_protocol(clientID, program_request)
    print("Received Update broadcast for program "..program_request.." from ID " ..clientID)
    local file_path = fs.combine(path, program_request)
    print("Filepath: " ..file_path)
    if fs.exists(file_path) then
        print("File was found. Handing of to Server")
        for serverID, status in pairs(server_IDs) do
            if status then
                server_IDs[serverID] = false
                print("Handing of to Server ID " ..serverID)
                print("Sending ServerID to Client " ..clientID)
                local fails = 0
                ::jump::
                rednet.send(serverID, clientID, INTERNAL_PROTOCOL)
                
                
                local id, message = rednet.receive(INTERNAL_PROTOCOL,2)
                if not id and fails < 3 then
                    print("Timed out, server did not respond, retrying!")
                    server_IDs[serverID] = true
                    fails = fails + 1
                    goto jump
                elseif not id and fails == 3 then
                    print("Timed out too much, server "..serverID.. " marked as offline")
                    server_IDs[serverID] = false
                    goto continue
                end
                rednet.send(clientID, serverID, UPDATE_PROTOCOL)
                print("Returning to listening for requests")
                return
            else
                print("Server ID "..serverID.. " unavailable, trying next Server!")
            end
            ::continue::
        end
        print("All Servers offline or busy, returning to listening")
        return
    else
        print("File not found, blocking request")
        rednet.send(clientID, false, UPDATE_PROTOCOL)
    end

end
local function wait_for_broadcast()
    
    local id, message, protocol = rednet.receive()
    if protocol == MANAGER_PROTOCOL then
        handle_manager_protocol(id, message)
    elseif protocol == UPDATE_PROTOCOL then
        handle_update_protocol(id, message)
    end

    
    
end

local function run_program()
    while true do
        print("Listening for broadcasts")
        wait_for_broadcast()
    end
end

local function setup()
    print("Initializing...")
    peripheral.find("modem", rednet.open)
    drive = peripheral.find("drive")
    path = drive and drive.getMountPath()
    manager_ID = os.getComputerID()
    print("Initialization complete!")
    print("Running manager")
    run_program()
end

setup()
