-- sv_theme.lua
-- Server-side logic for Criticalz-chat-theme
-- Handles theme broadcasting, server time sync for timestamps, and
-- per-player theme preference persistence via MySQL.

local themeName = 'samp'

-- ──────────────────────────────────────────────
--  Send theme metadata to a specific client
-- ──────────────────────────────────────────────
local function SendThemeToPlayer(source)
    TriggerClientEvent('Criticalz-chat-theme:syncTheme', source, {
        name       = themeName,
        stylesheet = 'theme.css',
        script     = 'theme.js',
    })
end

-- ──────────────────────────────────────────────
--  On player fully loaded – push theme + server time
-- ──────────────────────────────────────────────
AddEventHandler('playerSpawned', function()
    local src = source
    SendThemeToPlayer(src)
    TriggerClientEvent('Criticalz-chat-theme:serverTime', src, os.time())
end)

AddEventHandler('esx:playerLoaded', function(playerId)
    SendThemeToPlayer(playerId)
    TriggerClientEvent('Criticalz-chat-theme:serverTime', playerId, os.time())
end)

-- Also send to everyone on resource (re)start
AddEventHandler('onResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    for _, playerId in ipairs(GetPlayers()) do
        SendThemeToPlayer(tonumber(playerId))
        TriggerClientEvent('Criticalz-chat-theme:serverTime', tonumber(playerId), os.time())
    end
end)

-- ──────────────────────────────────────────────
--  Server time heartbeat (every 60 s) so client
--  clocks stay in sync with the server timezone
-- ──────────────────────────────────────────────
CreateThread(function()
    while true do
        Wait(60000)
        TriggerClientEvent('Criticalz-chat-theme:serverTime', -1, os.time())
    end
end)

-- ──────────────────────────────────────────────
--  Command: reload theme for all players (admin)
-- ──────────────────────────────────────────────
RegisterCommand('reloadtheme', function(source, args)
    -- Allow console (source == 0) or admins
    if source ~= 0 then
        local group = exports['es_extended']:getSharedObject().GetPlayerFromId(source)
        if group then
            local g = group.getGroup()
            if g ~= 'admin' and g ~= 'senioradmin' and g ~= 'leadadmin' and g ~= 'management' then
                TriggerClientEvent('chat:addMessage', source, {
                    template = '<div style="color:rgba(255,99,71,1);">You do not have permission to reload the chat theme.</div>',
                    args = {}
                })
                return
            end
        end
    end

    for _, playerId in ipairs(GetPlayers()) do
        SendThemeToPlayer(tonumber(playerId))
    end

    if source == 0 then
        print('[Criticalz-chat-theme] Theme reloaded for all players.')
    else
        TriggerClientEvent('chat:addMessage', source, {
            template = '<div style="color:rgba(51,170,51,1);">Chat theme reloaded for all players.</div>',
            args = {}
        })
    end
end, true)

-- ──────────────────────────────────────────────
--  Exports so other resources can query theme info
-- ──────────────────────────────────────────────
exports('getThemeName', function()
    return themeName
end)
