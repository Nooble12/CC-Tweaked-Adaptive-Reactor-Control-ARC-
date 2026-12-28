--[[
@author Nooble12 | https://github.com/Nooble12
@repo https://github.com/Nooble12/CC-Tweaked-Adaptive-Reactor-Control-ARC-
A relay program for ARC that listens for manager messages and then sends the message(s) to a Discord server via a webhook.
]]

local webhookURL = ""


--[[
Takes the warning data and turns it into a single string
]]
local function BuildMessage(warningData)
    local string = warningData[1]
    return string
end

local function SendToDiscord(message)

    local payload = 
    {
    username = "ARC",
    content = "Ok",
    embeds = {{
        title = "Test",
        description = message,
        color = 16711680 -- Decimal color code (0x00FF00 = Green)
    }}    
    }

    local headers = 
    {
        ["Content-Type"] = "application/json"
    }

   local response, err = http.post(webhookURL, textutils.serialiseJSON(payload), headers)

   if (response) then
    print("Success!")
   else
    print("Failed!")
   end
end

--[[
Checks and assigns modem if found
]]
local function CheckForModem()
    if (rednet.isOpen()) then
        print("Modem Found!")
        return true
    else
        print("Modem Not Found!")
        return false
    end
end

--[[
Listens for packages from the Manager Computer. 
On package receive, run UpdateMonitor function.
]]
local function ListenForPackage()

    local lastMessage = "N/A"

    while true do
        local senderID, message, protocol = rednet.receive(nil, 3) -- 3 seconds until disconnect if no message

        if type(message) == "table" and message.type == "reactorData" then
            if (#message.warningData > 0) then

                local newMessage = BuildMessage(message.warningData)
                if (lastMessage ~= newMessage) then
                    SendToDiscord(newMessage) 
                    lastMessage = newMessage
                end
            end
        end

        os.sleep(0.5)
    end
end

--[[
Starts the monitoring code. 
Runs ListenForPackage and ListenForOverrideReponse functions in parallel.
]]
local function InitalizeRelay()
    local rednetModem = peripheral.find("modem", rednet.open)

    local modemFound = CheckForModem()

    while modemFound == false do
        modemFound = CheckForModem()
        os.sleep(1)
    end

    ListenForPackage()
end

InitalizeRelay()