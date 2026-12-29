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
            -- By the windows. The cars closer to the street are part of the map.
            showroomVehicles = {
                { coords = vec4(2393.7, -1810.0, 6.8, 90.0), vehicle = 'sedan' },
                { coords = vec4(2393.7, -1805.5, 6.8, 90.0), vehicle = 'compact' },
                { coords = vec4(2393.7, -1797.0, 6.8, 90.0), vehicle = 'suv' },
                { coords = vec4(2393.7, -1779.0, 6.8, 90.0), vehicle = 'pickup' },
                { coords = vec4(2393.7, -1770.0, 6.8, 90.0), vehicle = 'sports' },
            },
        },
    },
}
