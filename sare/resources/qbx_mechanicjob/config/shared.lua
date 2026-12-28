-- qbx_mechanicjob's config/shared.lua with places at Torque & Sons in Port
-- Meridian (sare-rp-meridian). Copied over the original by sare/install-vps.sh.
return {
    maxStatusValues = {
        engine = 1000.0,
        body = 1000.0,
        radiator = 100,
        axle = 100,
        brakes = 100,
        clutch = 100,
        fuel = 100,
    },
    repairCost = {
        body = 'plastic',
        radiator = 'plastic',
        axle = 'steel',
        brakes = 'iron',
        clutch = 'aluminum',
        fuel = 'plastic',
    },
    repairCostAmount = {
        engine = {
            item = 'metalscrap',
            costs = 2,
        },
        body = {
            item = 'plastic',
            costs = 3,
        },
        radiator = {
            item = 'steel',
            costs = 5,
        },
        axle = {
            item = 'aluminum',
            costs = 7,
        },
        brakes = {
            item = 'copper',
            costs = 5,
        },
        clutch = {
            item = 'copper',
            costs = 6,
        },
        fuel = {
            item = 'plastic',
            costs = 5,
        },
    },
    plates = {
        {
            coords = vec4(3073.40, -1788.00, 6.31, 180.0), -- on the low lift
            boxData = {
                heading = 0,
                length = 6.5,
                width = 5,
                debugPoly = false
            },
            AttachedVehicle = nil,
        },
        {
            coords = vec4(3064.40, -1806.00, 6.25, 180.0), -- on the lane outside bay 1
            boxData = {
                heading = 0,
                length = 6.5,
                width = 5,
                debugPoly = false
            },
            AttachedVehicle = nil,
        },
    },
    locations = {
        exit = vec3(3078.00, -1810.00, 6.25),
        duty = vec3(3089.00, -1785.50, 6.80), -- the back office
        stash = vec3(3092.50, -1780.30, 6.80), -- its lockers
        vehicle = vec4(3122.00, -1818.00, 6.25, 270.0),
    }
}
