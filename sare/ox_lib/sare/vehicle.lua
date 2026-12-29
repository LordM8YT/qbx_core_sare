-- Vehicle properties on SARE, in place of resource/vehicleProperties: the plate,
-- lock, damage, fuel, dirt, paint and upgrades. Neon, wheels and tyres are GTA V's.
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
    local color1, color2 = GetVehicleColours(vehicle)
    -- -1 is the model's own paint, which GTA V has no number for.
    if GetIsVehiclePrimaryColourCustom(vehicle) then
        color1 = { GetVehicleCustomPrimaryColour(vehicle) }
    elseif color1 < 0 then
        color1, color2 = nil, nil
    end
    return {
        model = GetEntityModel(vehicle),
        plate = GetVehicleNumberPlateText(vehicle),
        lockState = GetVehicleDoorLockStatus(vehicle),
        bodyHealth = round(GetVehicleBodyHealth(vehicle)),
        engineHealth = round(GetVehicleEngineHealth(vehicle)),
        tankHealth = round(GetVehiclePetrolTankHealth(vehicle)),
        fuelLevel = round(GetVehicleFuelLevel(vehicle)),
        dirtLevel = round(GetVehicleDirtLevel(vehicle)),
        color1 = color1,
        color2 = color2,
        modEngine = GetVehicleMod(vehicle, 11),
        modBrakes = GetVehicleMod(vehicle, 12),
        modTransmission = GetVehicleMod(vehicle, 13),
        modTurbo = IsToggleModOn(vehicle, 18),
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
    if isServer or vehicle < 0 then
        if type(props.color1) == 'table' then
            SetVehicleCustomPrimaryColour(vehicle, props.color1[1], props.color1[2], props.color1[3])
        elseif props.color1 then
            SetVehicleColours(vehicle, props.color1, type(props.color2) == 'number' and props.color2 or 0)
        end
        if props.modEngine then SetVehicleMod(vehicle, 11, props.modEngine) end
        if props.modBrakes then SetVehicleMod(vehicle, 12, props.modBrakes) end
        if props.modTransmission then SetVehicleMod(vehicle, 13, props.modTransmission) end
        if props.modTurbo ~= nil then ToggleVehicleMod(vehicle, 18, props.modTurbo) end
    end
    return isServer or NetworkGetEntityOwner(vehicle) == cache.serverId
end)
