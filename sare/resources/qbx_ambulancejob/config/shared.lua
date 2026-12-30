-- qbx_ambulancejob's config/shared.lua with places at Meridian General in Port
-- Meridian (sare-rp-meridian). Copied over the original by sare/install-vps.sh.
return {
    checkInCost = 2000, -- Price for using the hospital check-in system
    minForCheckIn = 2, -- Minimum number of people with the ambulance job to prevent the check-in system from being used

    locations = { -- Various interaction points
        duty = {
            vec3(2642.6, -1400.0, 12.9), -- the counter in the staff room
        },
        vehicle = {
            vec4(2691.0, -1371.0, 12.7, 180.0), -- under the canopy of the emergency door
        },
        helicopter = {}, -- SARE has no aircraft
        armory = {
            {
                shopType = 'AmbulanceArmory',
                name = 'Armory',
                groups = { ambulance = 0 },
                inventory = {
                    { name = 'radio', price = 0 },
                    { name = 'bandage', price = 0 },
                    { name = 'painkillers', price = 0 },
                    { name = 'firstaid', price = 0 },
                    -- no weapons: SARE has none as items yet
                },
                locations = {
                    vec3(2639.4, -1410.8, 12.9), -- the lockers, right
                }
            }
        },
        roof = {},
        main = {},
        stash = {
            {
                name = 'ambulanceStash',
                label = 'Personal stash',
                weight = 100000,
                slots = 30,
                groups = { ambulance = 0 },
                owner = true, -- Set to false for group stash
                location = vec3(2644.2, -1410.8, 12.9) -- the lockers, left
            }
        },

        ---@class Bed
        ---@field coords vector4
        ---@field model number

        ---@type table<string, {coords: vector3, checkIn?: vector3|vector3[], beds: Bed[]}>
        hospitals = {
            meridian = {
                coords = vec3(2678.0, -1400.5, 12.9),
                checkIn = vec3(2661.0, -1387.2, 12.9), -- the reception
                -- The ward. SARE has no separate bed objects, so the model is not used.
                beds = {
                    { coords = vec4(2691.12, -1411.57, 13.70, 180.0), model = `v_med_bed2` },
                    { coords = vec4(2687.25, -1411.57, 13.70, 180.0), model = `v_med_bed2` },
                    { coords = vec4(2683.37, -1411.57, 13.70, 180.0), model = `v_med_bed2` },
                    { coords = vec4(2679.50, -1411.57, 13.70, 180.0), model = `v_med_bed2` },
                    { coords = vec4(2694.00, -1397.61, 13.70, 0.0), model = `v_med_bed2` },
                    { coords = vec4(2691.00, -1397.61, 13.70, 0.0), model = `v_med_bed2` },
                    { coords = vec4(2684.20, -1397.61, 13.70, 0.0), model = `v_med_bed2` },
                    { coords = vec4(2681.00, -1397.61, 13.70, 0.0), model = `v_med_bed2` },
                    { coords = vec4(2673.50, -1411.35, 13.70, 180.0), model = `v_med_bed2` },  -- intensive care
                    { coords = vec4(2669.81, -1411.35, 13.70, 180.0), model = `v_med_bed2` },
                    { coords = vec4(2665.94, -1411.35, 13.70, 180.0), model = `v_med_bed2` },
                },
            },
            jail = { -- there is no prison yet: the same ward
                coords = vec3(2678.0, -1400.5, 12.9),
                beds = {
                    { coords = vec4(2665.94, -1411.35, 13.70, 180.0), model = `v_med_bed2` },
                },
            },
        },

        stations = {
            {label = 'Meridian General', coords = vec4(2659.0, -1379.0, 12.7, 0.0)},
        }
    },
}