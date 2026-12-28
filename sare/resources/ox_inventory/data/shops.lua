---ox_inventory's shops, in Port Meridian. Stand on the marker and press E or the
---inventory key. Prices move a little with `inventory:randomprices`.
---Weapon shops are left out until SARE's players can hold a script's weapon.
return {
    General = {
        name = 'Shop',
        blip = { id = 59, colour = 69, scale = 0.8 },
        inventory = {
            { name = 'burger', price = 10 },
            { name = 'sandwich', price = 8 },
            { name = 'water', price = 10 },
            { name = 'cola', price = 10 },
            { name = 'phone', price = 850 },
            { name = 'radio', price = 250 },
        },
        locations = {
            vec3(2013.80, -2130.54, 6.31), -- Quickmoon 24/7
            vec3(2796.50, -2074.20, 6.31), -- the gas stations
            vec3(3228.50, -1547.80, 9.93),
        },
    },

    YouTool = {
        name = 'Torque & Sons Parts',
        blip = { id = 402, colour = 69, scale = 0.8 },
        inventory = {
            { name = 'lockpick', price = 10 },
            { name = 'repairkit', price = 250 },
            { name = 'cleaningkit', price = 50 },
        },
        locations = {
            vec3(3084.50, -1788.50, 6.31),
        },
    },

    Medicine = {
        name = 'Medicine Cabinet',
        groups = { ambulance = 0 },
        blip = { id = 403, colour = 69, scale = 0.8 },
        inventory = {
            { name = 'firstaid', price = 26 },
            { name = 'bandage', price = 5 },
            { name = 'painkillers', price = 5 },
        },
        locations = {
            vec3(2642.00, -1410.60, 12.91), -- the hospital's staff room
        },
    },
}
