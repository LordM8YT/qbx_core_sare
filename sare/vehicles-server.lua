-- qbx_vehiclekeys stores a lock in the state `doorslockstate`, and every player's
-- game locks its own copy of the car. In SARE the server decides who gets in.
AddStateBagChangeHandler('doorslockstate', '', function(bagName, _, value)
    local vehicle = GetEntityFromStateBagName(bagName)
    if vehicle and vehicle ~= 0 and value then SetVehicleDoorsLocked(vehicle, value) end
end)
