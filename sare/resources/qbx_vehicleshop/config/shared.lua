-- qbx_vehicleshop's config/shared.lua with Vanterra Motors in Port Meridian
-- (sare-rp-meridian). Copied over the original by sare/install-vps.sh. The fields
-- are explained in the original: https://github.com/Qbox-project/qbx_vehicleshop

return {
    finance = {
        minimumDown = 10,
        maximumPayments = 24,
        enable = true,
        zone = vec3(2380.9, -1788.0, 7.31),
    },

    enableFreeUseBuy = true,
    enableTestDrive = true,

    vehicles = {
        default = 'pdm',
        categories = {},
        models = {},
        blocklist = { 'police', 'ambulance', 'taxi', 'towtruck' },
    },

    ---@type table<string, Dealership>
    shops = {
        pdm = {
            type = 'free-use',
            zone = {
                shape = {
                    vec3(2343.0, -1821.0, 7.5),
                    vec3(2407.0, -1821.0, 7.5),
                    vec3(2407.0, -1755.0, 7.5),
                    vec3(2343.0, -1755.0, 7.5),
                },
                size = vec3(8, 4.4, 5), -- along the map, whatever way the car faces
                targetDistance = 1,
            },
            blip = {
                label = 'Vanterra Motors',
                coords = vec3(2380.9, -1788.0, 6.31),
                show = true,
                sprite = 326,
                color = 3,
            },
            categories = {
                compacts = 'Compacts',
                sedans = 'Sedans',
                suvs = 'SUVs',
                vans = 'Pickups',
                sports = 'Sports',
            },
            testDrive = {
                limit = 5.0,
                endBehavior = 'return',
            },
            returnLocation = vec3(2380.9, -1788.0, 6.31),
            vehicleSpawns = {
                vec4(2402.0, -1788.0, 6.23, 90.0),
                vec4(2402.0, -1794.0, 6.23, 90.0),
                vec4(2402.0, -1782.0, 6.23, 90.0),
            },
            -- The cars that are part of the map, in front of the building
            showroomVehicles = {
                { coords = vec4(2401.6, -1815.0, 6.8, 90.0), vehicle = 'sedan' },
                { coords = vec4(2401.6, -1810.6, 6.8, 90.0), vehicle = 'compact' },
                { coords = vec4(2401.6, -1806.2, 6.8, 90.0), vehicle = 'suv' },
                { coords = vec4(2401.6, -1778.0, 6.8, 90.0), vehicle = 'pickup' },
                { coords = vec4(2401.6, -1768.8, 6.8, 90.0), vehicle = 'sports' },
            },
        },
    },
}
