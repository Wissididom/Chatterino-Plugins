function cmdDeepL(ctx)
    local config_file = io.open('config', 'r')
    if not config_file then
        ctx.channel:add_system_message("Failed to open config file")
        return
    end
    local api_key = config_file:read('a')
    if not api_key then
        ctx.channel:add_system_message("Failed to read API key")
        return
    end
    config_file:close()
    ctx.channel:add_system_message(api_key)
    local req = c2.HTTPRequest.create(c2.HTTPMethod.Post, "https://api.deepl.com/v2/translate")
    req:set_timeout(10000)
    req:set_header("Authorization", "DeepL-Auth-Key " .. api_key)
    req:set_header("Content-Type", "application/json")
    table.remove(ctx.words, 1)
    local payload = "{\"text\":[\"" .. table.concat(ctx.words, " ") .. "\"],\"target_lang\":\"EN\"}"
    ctx.channel:add_system_message("Payload: " .. payload)
    req:set_payload("{\"text\":[\"" .. table.concat(ctx.words, " ") .. "\"],\"target_lang\":\"EN\"}")
    req:on_success(function (res)
        ctx.channel:add_system_message("Lua-Success: " .. (res.data or "No data"))
        ctx.channel:add_system_message("Full Response: " .. table.concat(res, ", "))
    end)
    req:on_error(function (res)
        ctx.channel:add_system_message("Lua-Error: " .. (res.data or "No data"))
        ctx.channel:add_system_message("Full Response: " .. table.concat(res, ", "))
    end)
    req:finally(function ()
        ctx.channel:add_system_message("Lua-Finally")
    end)
    req:execute()
end

c2.register_command("/lua-deepl", cmdDeepL)
