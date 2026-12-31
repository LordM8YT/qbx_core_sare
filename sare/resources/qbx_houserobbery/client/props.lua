-- The things that can be carried out of a home. In GTA V they are part of the rooms; here they are
-- props that only this player's game has, made on the way in and gone when somebody takes them.
local shared = require 'config.shared'
local props = {}

local function clear()
    for id, prop in pairs(props) do
        DeleteEntity(prop)
        props[id] = nil
    end
end

-- The server tells only where one stands to take it.
local function put(house, pickup)
    for _, place in pairs(shared.interiors[house.interior].pickups) do
        if place.model == pickup.prop then
            local prop = CreateObject(place.model, place.at.x, place.at.y, place.at.z, false, false, false)
            SetEntityHeading(prop, place.heading)
            FreezeEntityPosition(prop, true)
            return prop
        end
    end
end

CreateThread(function()
    local inside
    while true do
        local id = LocalPlayer.state.houseRobbery
        local house = id and shared.houses[id]
        if id ~= inside then
            clear()
            inside = id
        end
        for k, pickup in pairs(house and house.pickups or {}) do
            if pickup.isOpened then
                if props[k] then DeleteEntity(props[k]) end
                props[k] = nil
            elseif not props[k] then
                props[k] = put(house, pickup)
            end
        end
        Wait(house and 250 or 1000)
    end
end)

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() then clear() end
end)
