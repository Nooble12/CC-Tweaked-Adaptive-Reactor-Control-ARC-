--[[
@author Nooble12 | https://github.com/Nooble12
@repo https://github.com/Nooble12/CC-Tweaked-Adaptive-Reactor-Control-ARC-
A relay program for ARC that listens for manager messages and then sends the message(s) to a Discord server via a webhook.
]]

local webhookURL = "https://discord.com/api/webhooks/1587298475782176778/PJmCwTAZtpqAw8B_a6My5zpHFpfI8svl4AVZ74Kg5EpexZlPIQFdtnJDcbWlxlb8BnSy"


--[[
Takes the warning data and turns it into a single string
]]
local function BuildMessage(warningData)
    local strTable = {}
    for message, _ in pairs(warningData) do
        table.insert(strTable, message)
    end

    return table.concat(strTable, "\n")
end

local function SendToDiscord(message, reactorName)

    local payload = 
    {
    username = "Adaptive Reactor Control",
    content = "",
    embeds = {{
        title = "ATTENTION: " .. reactorName,
        description = message,
        color = 16711680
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
    
    local cooldown = 30 -- seconds
    local sentWarnings = {} -- list of warnings already sent to prevent repeating.
    local lastMessage = nil
    local start_time = os.clock()
    while true do
        local senderID, message, protocol = rednet.receive(nil, 3) -- 3 seconds until disconnect if no message
        local elapsed = os.clock() - start_time
        print(elapsed)

        if type(message) == "table" and message.type == "reactorData" then
            if (next(message.warningData)) then
                local newMessage = BuildMessage(message.warningData)
                -- Do not print the same warning for 60 seconds.
                if (sentWarnings[newMessage] == nil) then
                    sentWarnings[newMessage] = true
                    SendToDiscord(newMessage, message.reactorName)
                    lastMessage = newMessage 
                    start_time = os.clock()
                else
                    print("Message Already Sent!")
                end
            end
        end

       -- Clears the dict to prevent memory leak
        if (elapsed > cooldown) then
            print("Clearing Table!")
            sentWarnings = {}
            start_time = os.clock()
            elapsed = 0
        end

        os.sleep(0)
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