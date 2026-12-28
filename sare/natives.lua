-- FiveM natives that qbx_core calls on the server and SARE does not have.
-- Only what is missing is filled in, so a newer SARE takes over by itself.

local function nothing() end

local standIns = {
    -- SARE's server owns every networked entity, so there is nothing to lock down
    -- and no entity is left behind by a player.
    SetRoutingBucketEntityLockdownMode = nothing,
    SetEntityOrphanMode = nothing,
    -- SARE has no armour. PlayerData.metadata.armor is still stored.
    SetPedArmour = nothing,
    GetPedArmour = function() return 0 end,
    GetVehicleNumberPlateText = function(vehicle) return Entity(vehicle).state.plate or '' end,
    -- The driver has a server vehicle's controls, otherwise the server has them.
    NetworkGetEntityOwner = function(entity)
        if DoesPlayerExist(entity) then return entity end
        return GetPedInVehicleSeat(entity, -1)
    end,
    SetPedIntoVehicle = function(ped, vehicle, seat) TaskWarpPedIntoVehicle(ped, vehicle, seat) end,
}

for name, fn in pairs(standIns) do
    if not _G[name] then _G[name] = fn end
end
