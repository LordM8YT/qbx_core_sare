-- qbx_garages' config/server.lua with places in Port Meridian (sare-rp-meridian).
-- Copied over the original by sare/install-vps.sh. The fields are explained in
-- the original: https://github.com/Qbox-project/qbx_garages

return {
    autoRespawn = false,
    warpInVehicle = false,
    doorsLocked = true,
    distanceCheck = 3.0,
    calculateImpoundFee = require 'server.default-calculate-impound-fee',
    logging = {
        webhook = {
            error = nil,
            default = nil,
            anticheat = nil,
        },
    },

    ---@type table<string, GarageConfig>
    garages = {
        harborlight = {
            label = 'Harborlight Parking',
            vehicleType = VehicleType.CAR,
            accessPoints = {
                {
                    blip = { name = 'Public Parking', sprite = 357, color = 3 },
                    coords = vec4(2803.0, -1823.2, 6.28, 90.0),
                    spawn = vec4(2812.0, -1816.0, 6.28, 270.0),
                    useRadius = 1.5,
                    dropUseRadius = 3.5,
                },
            },
        },
        police = {
            label = 'Police Garage',
            vehicleType = VehicleType.CAR,
            groups = 'police',
            accessPoints = {
                {
                    coords = vec4(2530.0, -1801.0, 6.23, 0.0),
                    spawn = vec4(2535.0, -1798.0, 6.23, 0.0),
                    useRadius = 1.5,
                    dropUseRadius = 3.5,
                },
            },
        },
        -- Cars that were left outside, and impounded ones
        impoundlot = {
            label = 'Impound Lot',
            type = GarageType.DEPOT,
            states = { VehicleState.OUT, VehicleState.IMPOUNDED },
            skipGarageCheck = true,
            vehicleType = VehicleType.CAR,
            accessPoints = {
                {
                    blip = { name = 'Impound Lot', sprite = 68, color = 3 },
                    coords = vec4(3091.4, -1793.0, 6.31, 0.0),
                    spawn = vec4(3118.0, -1808.0, 6.23, 90.0),
                    useRadius = 1.5,
                },
            },
        },
    },
}
