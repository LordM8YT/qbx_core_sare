-- qbx_houserobbery's config/shared.lua with homes in Port Meridian
-- (sare-rp-meridian 0.4.0 or newer). Copied over the original by sare/install-vps.sh.
-- The rooms lie under Southside. The doors below lead to them, each door to a world of
-- its own (routing bucket), so two burglaries never meet.

-- Doors, by the rooms behind them.
local doors = {
    [1] = { -- small houses, flats and house boats
        vec3(2609.26, -1994.00, 6.54), -- southside_01
        vec3(2821.01, -1994.60, 6.54), -- southside_11
        vec3(2699.28, -2025.40, 6.54), -- southside_23
        vec3(2656.20, -2094.00, 6.54), -- southside_33
        vec3(2744.80, -2048.30, 6.54), -- southside_44
        vec3(2540.61, -2125.40, 6.54), -- southside_63
        vec3(2921.00, -1996.50, 6.15), -- flats_1
        vec3(2971.00, -2023.50, 6.05), -- flats_3
        vec3(2920.00, -2196.50, 6.12), -- flats_4
        vec3(2658.30, -2280.00, 0.67), -- float_2
    },
    [2] = { -- houses
        vec3(2539.31, -1994.00, 6.54), -- southside_17
        vec3(2574.60, -2073.49, 6.54), -- southside_39
        vec3(2854.60, -2043.44, 6.53), -- southside_51
        vec3(2539.12, -2195.20, 6.54), -- southside_68
        vec3(2796.17, -2195.80, 6.53), -- southside_82
        vec3(2385.83, -1244.53, 29.22), -- vista_02
        vec3(2125.66, -1227.13, 28.76), -- vista_10
        vec3(2333.15, -1262.39, 31.12), -- vista_16
        vec3(2132.34, -1253.33, 27.86), -- vista_23
        vec3(2238.60, -1202.47, 35.58), -- vista_33
        vec3(2219.36, -1320.10, 13.95), -- vista_44
        vec3(2617.42, -1320.10, 13.39), -- vista_57
        vec3(2782.43, -1320.10, 13.56), -- vista_64
    },
    [3] = { -- villas on The Crest
        vec3(2501.19, -1192.72, 40.32), -- crest_1
        vec3(2784.30, -1192.85, 35.23), -- crest_4
        vec3(2835.42, -1211.51, 27.65), -- crest_6
        vec3(2331.69, -1013.72, 93.69), -- crest_10
        vec3(2760.89, -1084.02, 61.08), -- crest_12
        vec3(2292.92, -1046.26, 94.45), -- crest_belmonte
    },
}

-- How many places can be searched, and how many things carried out, each time.
local setup = {
    [1] = { loot = { min = 4, max = 8 }, pickups = { min = 1, max = 2 } },
    [2] = { loot = { min = 6, max = 12 }, pickups = { min = 1, max = 3 } },
    [3] = { loot = { min = 8, max = 15 }, pickups = { min = 2, max = 3 } },
}

local houses = {}
for interior = 1, #doors do
    for _, coords in ipairs(doors[interior]) do
        houses[#houses + 1] = {
            routingbucket = 600 + #houses,
            interior = interior,
            opened = false,
            coords = coords,
            setup = setup[interior],
            loot = {},
            pickups = {},
        }
    end
end

return {
    houses = houses,
    -- `pool` picks among the numbered lists in config/server.lua.
    interiors = {
        [1] = { -- the flat: 10 x 8 m, one bedroom
            exit = vec4(2639.60, -2063.05, 1.56, 180.0),
            skillcheck = { 'easy', 'medium', 'easy', 'medium' },
            callCopsTimeout = 30000,
            loot = {
                { coords = vec3(2636.00, -2062.20, 1.56), pool = { 1, 4 } }, -- tv bench
                { coords = vec3(2640.30, -2060.90, 1.56), pool = { 2, 7 } }, -- books
                { coords = vec3(2636.80, -2056.95, 1.56), pool = { 1, 3 } }, -- kitchen
                { coords = vec3(2638.78, -2057.05, 1.56), pool = { 1, 3 } }, -- fridge
                { coords = vec3(2641.75, -2056.95, 1.56), pool = { 2, 7 } }, -- nightstand
                { coords = vec3(2644.00, -2059.65, 1.56), pool = { 1, 2 } }, -- wardrobe
                { coords = vec3(2642.75, -2060.17, 1.56), pool = { 2, 4, 7 } }, -- drawers
                { coords = vec3(2644.05, -2062.95, 1.56), pool = { 3 } }, -- bathroom
            },
            -- What stands there until somebody takes it: where one stands to do that, and where the thing is.
            pickups = {
                { coords = vec3(2635.90, -2063.25, 1.56), at = vec3(2635.28, -2062.55, 2.04), heading = 270.0, model = 'home_tv', reward = 'small_tv' },
                { coords = vec3(2635.80, -2056.95, 1.56), at = vec3(2635.30, -2056.30, 2.46), heading = 0.0, model = 'home_microwave', reward = 'microwave' },
                { coords = vec3(2637.80, -2056.95, 1.56), at = vec3(2638.05, -2056.26, 2.46), heading = 0.0, model = 'home_toaster', reward = 'toaster' },
            },
        },
        [2] = { -- the family's house: 14 x 10 m, two bedrooms and a study
            exit = vec4(2659.25, -2064.05, 1.56, 180.0),
            skillcheck = { 'medium', 'easy', 'hard', 'medium' },
            callCopsTimeout = 25000,
            loot = {
                { coords = vec3(2656.25, -2064.15, 1.56), pool = { 1, 4 } }, -- tv bench
                { coords = vec3(2654.00, -2059.75, 1.56), pool = { 2, 4 } }, -- books
                { coords = vec3(2654.60, -2055.95, 1.56), pool = { 1, 3, 7 } }, -- kitchen
                { coords = vec3(2658.10, -2056.05, 1.56), pool = { 1, 3 } }, -- fridge
                { coords = vec3(2661.11, -2057.55, 1.56), pool = { 2, 4 } }, -- nightstand
                { coords = vec3(2662.90, -2056.10, 1.56), pool = { 2, 7 } }, -- wardrobe
                { coords = vec3(2662.95, -2058.05, 1.56), pool = { 2, 6 } }, -- drawers
                { coords = vec3(2661.11, -2063.15, 1.56), pool = { 1, 4 } }, -- children
                { coords = vec3(2662.60, -2061.70, 1.56), pool = { 1, 5 } }, -- toys
                { coords = vec3(2666.00, -2062.35, 1.56), pool = { 4, 7 } }, -- desk
                { coords = vec3(2665.00, -2064.20, 1.56), pool = { 2, 5 } }, -- shelves
                { coords = vec3(2665.01, -2057.10, 1.56), pool = { 3 } }, -- bathroom
            },
            -- What stands there until somebody takes it: where one stands to do that, and where the thing is.
            pickups = {
                { coords = vec3(2655.25, -2064.15, 1.56), at = vec3(2655.60, -2064.74, 2.04), heading = 180.0, model = 'home_tv', reward = 'small_tv' },
                { coords = vec3(2657.15, -2055.95, 1.56), at = vec3(2657.40, -2055.30, 2.46), heading = 0.0, model = 'home_microwave', reward = 'microwave' },
                { coords = vec3(2656.05, -2055.95, 1.56), at = vec3(2656.45, -2055.28, 2.46), heading = 0.0, model = 'home_toaster', reward = 'toaster' },
            },
        },
        [3] = { -- the villa: 20 x 14 m, with a safe and a dressing room
            exit = vec4(2685.75, -2066.05, 1.56, 180.0),
            skillcheck = { 'hard', 'medium', 'hard', 'medium' },
            callCopsTimeout = 20000,
            loot = {
                { coords = vec3(2675.80, -2060.65, 1.56), pool = { 2, 4 } }, -- shelves
                { coords = vec3(2686.05, -2062.95, 1.56), pool = { 4, 5 } }, -- tv bench
                { coords = vec3(2682.40, -2059.15, 1.56), pool = { 2, 7 } }, -- bar
                { coords = vec3(2679.50, -2053.95, 1.56), pool = { 3, 7 } }, -- kitchen
                { coords = vec3(2676.20, -2054.05, 1.56), pool = { 1, 5 } }, -- cupboard
                { coords = vec3(2686.00, -2053.80, 1.56), pool = { 5, 7 } }, -- wine
                { coords = vec3(2688.11, -2057.25, 1.56), pool = { 4, 6 } }, -- nightstand
                { coords = vec3(2691.00, -2055.80, 1.56), pool = { 6, 7 } }, -- drawers
                { coords = vec3(2694.05, -2057.40, 1.56), pool = { 3, 6 } }, -- bathroom
                { coords = vec3(2689.75, -2065.30, 1.56), pool = { 4, 7 } }, -- desk
                { coords = vec3(2690.05, -2063.50, 1.56), pool = { 2, 5 } }, -- shelves office
                { coords = vec3(2688.11, -2066.35, 1.56), pool = { 6, 7 } }, -- safe
                { coords = vec3(2692.11, -2065.30, 1.56), pool = { 2, 7 } }, -- clothes
                { coords = vec3(2694.05, -2064.00, 1.56), pool = { 2, 6 } }, -- bags
                { coords = vec3(2693.05, -2065.30, 1.56), pool = { 6 } }, -- watches
            },
            -- What stands there until somebody takes it: where one stands to do that, and where the thing is.
            pickups = {
                { coords = vec3(2686.15, -2063.95, 1.56), at = vec3(2686.76, -2063.60, 2.08), heading = 90.0, model = 'home_tv', reward = 'small_tv' },
                { coords = vec3(2678.45, -2053.95, 1.56), at = vec3(2678.70, -2053.30, 2.46), heading = 0.0, model = 'home_microwave', reward = 'microwave' },
                { coords = vec3(2680.55, -2053.95, 1.56), at = vec3(2680.05, -2053.26, 2.46), heading = 0.0, model = 'home_toaster', reward = 'toaster' },
            },
        },
    },
}
