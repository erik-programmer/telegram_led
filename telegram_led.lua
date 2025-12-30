local https     = require("ssl.https")
local json      = require("cjson")
local GPIO      = require("periphery").GPIO
local BOT_TOKEN = "FAKE"
local CHAT_ID   = "FAKE"
local offset    = 0
local gpio27    = GPIO("/dev/gpiochip0", 27, "out")
while true do
    local url          = "https://api.telegram.org/bot" .. BOT_TOKEN .. "/getUpdates?offset=" .. offset
    local response     = https.request(url)
    local lua_response = json.decode(response)
    for index, entry in ipairs(lua_response.result) do
        print(entry.message.message_id, entry.message.text)
        offset = entry.update_id + 1
        if entry.message.text == "off" then
            gpio27:write(false)
            https.request("https://api.telegram.org/bot" .. BOT_TOKEN .. "/sendMessage?chat_id=" .. CHAT_ID ..
                "&text=Done")
        end
        if entry.message.text == "on" then
            gpio27:write(true)
            https.request("https://api.telegram.org/bot" .. BOT_TOKEN .. "/sendMessage?chat_id=" .. CHAT_ID ..
                "&text=Done")
        end
    end
    os.execute("sleep 5")
end
