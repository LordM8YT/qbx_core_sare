-- FiveM natives that qbx_core's client files call while they load and SARE does
-- not have. Only what is missing is filled in, so a newer SARE takes over by itself.
-- Natives that only run when a script calls a bridge function are not here:
-- those functions fail with the name of the missing native.

local function nothing() end

local standIns = {
    -- Text of the GTA V pause menu and vehicle names
    AddTextEntry = nothing,
    AddTextEntryByHash = nothing,
    GetDisplayNameFromVehicleModel = tostring,
    GetAllVehicleModels = function()
        local models = {}
        for model in pairs(require 'sare.vehicles') do models[#models + 1] = model end
        return models
    end,
    GetGameBuildNumber = function() return 0 end,
    -- The game shows and hides its own loading screen
    ShutdownLoadingScreen = nothing,
    ShutdownLoadingScreenNui = nothing,
    -- Health belongs to the server (SetEntityHealth there)
    SetEntityHealth = nothing,
    -- Whether players can hurt each other is a server setting in SARE
    SetCanAttackFriendly = nothing,
    NetworkSetFriendlyFireOption = nothing,
    NetworkEndTutorialSession = nothing,
    GetPlayerFromStateBagName = function(bagName)
        local serverId = tonumber(bagName:match('^player:(%d+)$'))
        return serverId and GetPlayerFromServerId(serverId) or 0
    end,
    NetworkIsInTutorialSession = function() return false end,
}

for name, fn in pairs(standIns) do
    if not _G[name] then _G[name] = fn end
end

-- The hospital sends prisoners back to jail with this (see sare/jail.lua).
AddEventHandler('prison:client:Enter', function() TriggerServerEvent('qbx_core:server:sareJail') end)
