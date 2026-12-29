local config = require 'config.shared'
local base = require 'server.base'
require 'server.posters'
require 'server.shop'
require 'server.crime'

lib.callback.register('misprint:server:view', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    if player then return base.view(source, player) end
end)

-- The shelf and the back door. SARE keeps them the same for everybody.

local openUntil = {}

local function setDoor(door, open)
    SetWorldObjectVisible(door.object, not open)
    SetWorldObjectVisible(door.object .. ' open', open)
end

lib.callback.register('misprint:server:door', function(source, name)
    local door = config.doors[name]
    local player = door and base.getPlayer(source)
    if not player then return false end
    local inside = base.isNear(source, door.inside, 1.8)
    if not inside and not (base.isNear(source, door.outside, 2.0) and base.knowsShelf(player)) then return false end
    setDoor(door, true)
    local running = openUntil[name]
    openUntil[name] = GetGameTimer() + config.doorTime * 1000
    if running then return true end
    CreateThread(function()
        while true do
            Wait(500)
            if GetGameTimer() >= openUntil[name] then
                -- Not on top of somebody who stands in it.
                local free = true
                for _, id in ipairs(GetPlayers()) do
                    if base.isNear(tonumber(id), door.middle, 1.6) then free = false break end
                end
                if free then break end
            end
        end
        openUntil[name] = nil
        setDoor(door, false)
    end)
    return true
end)

AddEventHandler('playerDropped', function() base.forget(source) end)
AddEventHandler('qbx_core:server:playerLoggedOut', base.forget)
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    for _, door in pairs(config.doors) do setDoor(door, false) end
end)
