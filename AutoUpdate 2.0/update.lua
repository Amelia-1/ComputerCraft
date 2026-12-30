local UPDATE_PROTOCOL = "UPDATE_CLIENT"

local args = {...}
local program_name = args[1]

local function hasExtension(filename)
    local ext = filename:match("%.([^%.]+)$")
    return ext ~= nil, ext
end


peripheral.find("modem", rednet.open)

if not program_name then
    print("Error, please provide program name and optional file extension for non-lua files")
    print("Usage: update <programName>")
    return
end

local program_path = nil

if not hasExtension(program_name) then
    program_path = program_name .. ".lua"
else
    program_path = program_name
end


print("Updating " ..program_name)
print("Contacting Update Server")





local function run_update(message)
    if message == false then
        error("Error: Filename not found on Server!", 0)
    end
    local serverID = tonumber(message)
    rednet.send(serverID, program_path, UPDATE_PROTOCOL)
    print("Waiting for Update Data")
    local id, data = rednet.receive(UPDATE_PROTOCOL, 5)
    if not id then
        error("Error: Update Servers are not responding, contact Amelia or try again later!", 0)
    end
    print("Data received, updating " ..program_name)
    local file = fs.open(program_path, "w")
    file.write(data)
    file.close()
    print("Successfully updated/installed "..program_name.. "!")
    print("Press Enter to Exit Program!")
    read()
    print()
    term.clear()


end



local tries = 0

while true do
    rednet.broadcast(program_path, UPDATE_PROTOCOL)
    local id, message = rednet.receive(UPDATE_PROTOCOL, 5)

    if id == nil and tries < 3 then
        print("Timed out! Trying again...")
        tries = tries + 1
    elseif tries == 3 then
        error("Error: Update Servers are not responding, contact Amelia or try again later!", 0)
        break
    else
        print("Connected to Server!")
        run_update(message)
        break
    end
end

return