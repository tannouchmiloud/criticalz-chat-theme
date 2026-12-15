-- cl_config.lua
-- SAMP-style: Always show chat (don't fade after timeout)

-- ──────────────────────────────────────────────
--  Wait for chat resource then enable always-visible
-- ──────────────────────────────────────────────
CreateThread(function()
    while GetResourceState('chat') ~= 'started' do
        Wait(500)
    end
    Wait(2000)
    ExecuteCommand('toggleChat visible')
end)

-- ──────────────────────────────────────────────
--  Receive theme metadata from server
-- ──────────────────────────────────────────────
RegisterNetEvent('Criticalz-chat-theme:syncTheme')
AddEventHandler('Criticalz-chat-theme:syncTheme', function(themeData)
    -- Hook available for future dynamic theme swapping.
end)

-- ──────────────────────────────────────────────
--  Server time sync
-- ──────────────────────────────────────────────
local serverEpochAtSync  = 0   -- server unix time at last sync
local clientMsAtSync     = 0   -- GetGameTimer() ms at last sync

RegisterNetEvent('Criticalz-chat-theme:serverTime')
AddEventHandler('Criticalz-chat-theme:serverTime', function(serverEpoch)
    serverEpochAtSync = serverEpoch
    clientMsAtSync    = GetGameTimer()
end)