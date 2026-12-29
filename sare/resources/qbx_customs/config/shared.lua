-- Port Meridian: the paint shop in the yard of Torque & Sons.
return {
    ---@type ZoneOptions[]
    zones = {
        {
            hideBlip = false,
            blip = {
                sprite = 72,
                color = 3,
                scale = 0.8,
                label = 'Torque & Sons Customs',
            },
            points = {
                vec3(3101.0, -1812.0, 6.25),
                vec3(3108.0, -1812.0, 6.25),
                vec3(3108.0, -1821.0, 6.25),
                vec3(3101.0, -1821.0, 6.25),
            }
        },
    },

    -- SARE's cars have an engine, brakes, a gearbox and a turbo to improve.
    prices = {
        ['cosmetic'] = 500,
        ['colors'] = 1000,
        [11] = { 0, 10000, 20000, 30000, 40000 }, -- Engine
        [12] = { 0, 2500, 5000, 7500 },           -- Brakes
        [13] = { 0, 5000, 10000, 15000 },         -- Transmission
        [18] = 10000                              -- Turbo
    }
}
