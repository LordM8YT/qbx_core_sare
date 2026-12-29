-- Vehicle properties on SARE, in place of resource/vehicleProperties: the plate,
-- lock, damage, fuel, dirt and paint. Parts, neon and tyres are GTA V's.
-- The server owns vehicles, so it sets the properties itself.
-- Licensed like ox_lib: LGPL-3.0-or-later.

local isServer = IsDuplicityVersion()

local function round(value) return math.floor(value + 0.5) end

local function define(name, fn)
    rawset(lib, name, fn)
    exports(name, fn)
end

---@param vehicle number
---@return VehicleProperties?
define('getVehicleProperties', function(vehicle)
    if not DoesEntityExist(vehicle) then return end
    return {
        model = GetEntityModel(vehicle),
        plate = GetVehicleNumberPlateText(vehicle),
        lockState = GetVehicleDoorLockStatus(vehicle),
        bodyHealth = round(GetVehicleBodyHealth(vehicle)),
        engineHealth = round(GetVehicleEngineHealth(vehicle)),
        tankHealth = round(GetVehiclePetrolTankHealth(vehicle)),
        fuelLevel = round(GetVehicleFuelLevel(vehicle)),
        dirtLevel = round(GetVehicleDirtLevel(vehicle)),
        color1 = GetIsVehiclePrimaryColourCustom(vehicle) and { GetVehicleCustomPrimaryColour(vehicle) } or nil,
    }
end)

---@param vehicle number
---@param props VehicleProperties
---@return boolean isEntityOwner
define('setVehicleProperties', function(vehicle, props)
    if not DoesEntityExist(vehicle) then
        error(("Unable to set vehicle properties for '%s' (entity does not exist)"):format(vehicle))
    end
    if (isServer or vehicle < 0) and props.plate then SetVehicleNumberPlateText(vehicle, props.plate) end
    if props.lockState then SetVehicleDoorsLocked(vehicle, props.lockState) end
    if props.bodyHealth then SetVehicleBodyHealth(vehicle, props.bodyHealth + 0.0) end
    if props.engineHealth then SetVehicleEngineHealth(vehicle, props.engineHealth + 0.0) end
    if props.fuelLevel then SetVehicleFuelLevel(vehicle, props.fuelLevel + 0.0) end
    if props.dirtLevel then SetVehicleDirtLevel(vehicle, props.dirtLevel + 0.0) end
    -- A vehicle that only this game has is its own to paint.
    if (isServer or vehicle < 0) and type(props.color1) == 'table' then
        SetVehicleCustomPrimaryColour(vehicle, props.color1[1], props.color1[2], props.color1[3])
    end
    return isServer or NetworkGetEntityOwner(vehicle) == cache.serverId
end)
