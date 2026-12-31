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
            { name = 'screwdriverset', price = 150 },
            { name = 'repairkit', price = 250 },
            { name = 'cleaningkit', price = 50 },
        },
        locations = {
            vec3(3084.50, -1788.50, 6.31),
        },
    },

    MechanicParts = {
        name = 'Workshop Supplies',
        groups = { mechanic = 0 },
        inventory = {
            { name = 'metalscrap', price = 10 },
            { name = 'plastic', price = 10 },
            { name = 'steel', price = 15 },
            { name = 'aluminum', price = 15 },
            { name = 'copper', price = 20 },
            { name = 'iron', price = 15 },
            { name = 'advancedrepairkit', price = 500 },
        },
        locations = {
            vec3(3082.50, -1779.60, 6.31), -- the workbench in bay 3
        },
    },

    PoliceArmoury = {
        name = 'Police Armoury',
        groups = shared.police,
        inventory = {
            { name = 'handcuffs', price = 0 },
            { name = 'radio', price = 0 },
            { name = 'armour', price = 0 },
            { name = 'bandage', price = 0 },
            { name = 'empty_evidence_bag', price = 0 },
            { name = 'repairkit', price = 0 },
        },
        locations = {
            vec3(2472.50, -1801.60, 6.31), -- the armoury, by the tool shelf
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

    Bait = {
        name = 'Bait & Ice',
        inventory = {
            { name = 'fishing_rod', price = 120 },
            { name = 'fishing_rod_pro', price = 1500 },
            { name = 'bait_worm', price = 2 },
            { name = 'bait_shrimp', price = 4 },
        },
        locations = {
            vec3(1478.90, -1723.40, 6.50), -- the fishing house at the end of the pier
        },
    },
}
