-- Places are in Port Meridian (sare-rp-meridian). The sea is at height 0 there.
return {
    blips = {
        { coords = vec3(1489.0, -1722.0, 6.5), sprite = 68, colour = 3, label = 'Fishing pier' },
        { coords = vec3(2489.0, -2312.0, 6.3), sprite = 317, colour = 47, label = 'The Gilded Gull (fish buyer)' },
    },

    -- Buys fish for cash, by weight. One kind a day pays `special` times as much.
    buyer = { coords = vec3(2489.0, -2311.6, 6.27), faces = 0, model = 'a_m_m_farmer_01', special = 2.0 },
    log = vec3(1480.6, -1719.0, 6.5), -- the board beside the bait shop. /fishlog opens it anywhere

    -- `cast`: metres. `strength`: how much the line holds. `most`: kg it can lift.
    rods = {
        fishing_rod = { label = 'Fishing Rod', cast = 15.0, strength = 1.0, most = 18.0 },
        fishing_rod_pro = { label = 'Deep Sea Rod', cast = 24.0, strength = 1.5, most = 150.0 },
    },

    -- In the order G goes through them. `luck` moves the odds from common to rare, and small to big.
    baits = {
        { item = 'bait_worm', label = 'Worms', luck = 0.0 },
        { item = 'bait_shrimp', label = 'Shrimp', luck = 0.5 },
        { item = 'fish_sardine', label = 'Sardine', luck = 1.0 }, -- a small fish catches a big one
    },

    wait = { 4000, 12000 },  -- milliseconds until something bites
    window = 1500,           -- milliseconds to press E when it does
    junk = 0.09,             -- how often it is not a fish

    -- Where the player stands: a line along the water, and how far from it still counts.
    -- The first that fits is used. The game checks that there is water where the line lands.
    waters = {
        { id = 'pier', label = 'Halcyon Pier', reach = 42.0, line = { vec2(1690.0, -1696.0), vec2(1475.0, -1723.0) } },
        { id = 'marina', label = 'The marina', reach = 30.0, line = { vec2(2510.0, -2330.0), vec2(2510.0, -2232.0), vec2(2600.0, -2240.0), vec2(2685.0, -2232.0), vec2(2685.0, -2330.0) } },
        { id = 'quay', label = 'The harbour', reach = 30.0, line = { vec2(2715.0, -2335.0), vec2(2740.0, -2380.0), vec2(3430.0, -2380.0) } },
        { id = 'beach', label = 'Palm Shore', reach = 60.0, line = { vec2(1600.0, -970.0), vec2(1620.0, -1190.0), vec2(1650.0, -1420.0), vec2(1675.0, -1610.0), vec2(1665.0, -1790.0), vec2(1700.0, -1960.0), vec2(1765.0, -2110.0), vec2(1875.0, -2230.0), vec2(2020.0, -2302.0), vec2(2200.0, -2330.0), vec2(2380.0, -2338.0), vec2(2500.0, -2335.0) } },
    },

    -- What swims there. `often`: how likely, against the others in the same water.
    -- `kg`: from, to; small ones are more common. `price`: for the fish, and for each kg.
    -- `fight`: 0 to 1. `night`: only then. `deep`: needs the Deep Sea Rod.
    fish = {
        { item = 'fish_sardine', label = 'Sardine', waters = { 'pier', 'marina', 'quay', 'beach' }, often = 26, kg = { 0.1, 0.1 }, price = { 6, 0 }, fight = 0.05 },
        { item = 'fish_mackerel', label = 'Mackerel', waters = { 'pier', 'beach', 'quay' }, often = 28, kg = { 0.3, 1.8 }, price = { 12, 10 }, fight = 0.2 },
        { item = 'fish_mullet', label = 'Mullet', waters = { 'marina', 'beach' }, often = 26, kg = { 0.5, 3.0 }, price = { 12, 8 }, fight = 0.2 },
        { item = 'fish_flounder', label = 'Flounder', waters = { 'beach' }, often = 22, kg = { 0.4, 3.5 }, price = { 14, 9 }, fight = 0.15 },
        { item = 'fish_crab', label = 'Harbor Crab', waters = { 'marina', 'quay' }, often = 16, kg = { 0.3, 1.6 }, price = { 18, 12 }, fight = 0.1 },
        { item = 'fish_bass', label = 'Sea Bass', waters = { 'pier', 'quay', 'marina' }, often = 15, kg = { 1.0, 7.0 }, price = { 18, 7 }, fight = 0.4 },
        { item = 'fish_cod', label = 'Cod', waters = { 'quay' }, often = 18, kg = { 1.5, 14.0 }, price = { 16, 5 }, fight = 0.4 },
        { item = 'fish_snapper', label = 'Red Snapper', waters = { 'pier' }, often = 13, kg = { 1.0, 8.0 }, price = { 22, 8 }, fight = 0.45 },
        { item = 'fish_squid', label = 'Squid', waters = { 'pier', 'quay' }, often = 24, kg = { 0.3, 3.5 }, price = { 22, 12 }, fight = 0.3, night = true },
        { item = 'fish_eel', label = 'Eel', waters = { 'marina' }, often = 24, kg = { 0.5, 4.5 }, price = { 24, 11 }, fight = 0.45, night = true },
        { item = 'fish_ray', label = 'Stingray', waters = { 'beach', 'pier' }, often = 5, kg = { 4.0, 18.0 }, price = { 30, 4 }, fight = 0.6 },
        { item = 'fish_barracuda', label = 'Barracuda', waters = { 'pier', 'quay' }, often = 5, kg = { 3.0, 17.0 }, price = { 34, 6 }, fight = 0.75 },
        { item = 'fish_tuna', label = 'Tuna', waters = { 'pier', 'quay' }, often = 5, kg = { 15.0, 95.0 }, price = { 50, 2 }, fight = 0.85, deep = true },
        { item = 'fish_shark', label = 'Blue Shark', waters = { 'pier' }, often = 6, kg = { 30.0, 140.0 }, price = { 70, 1.5 }, fight = 0.95, night = true, deep = true },
        { item = 'fish_legend', label = 'Old Halcyon', waters = { 'pier' }, often = 0.4, kg = { 110.0, 150.0 }, price = { 700, 3 }, fight = 1.0, deep = true },
    },
    pocket = 12.0, -- kg: no fish weighs more than this in the inventory

    junkItems = { { item = 'old_boot', often = 3 }, { item = 'bottle_message', often = 2 } },

    -- Fish landed, the name, how fast they bite and how much bigger they get.
    ranks = {
        { 0, 'Beginner', 1.0, 0.0 },
        { 15, 'Angler', 0.9, 0.2 },
        { 60, 'Skipper', 0.8, 0.45 },
        { 150, 'Old Salt', 0.7, 0.8 },
    },

    -- A message in a bottle marks one of these on the map: somewhere to dig on the beach.
    treasure = {
        spots = {
            vec2(1680.0, -1462.0), vec2(1690.0, -1530.0), vec2(1697.0, -1660.0), vec2(1690.7, -1778.7), vec2(1704.0, -1868.0), vec2(1725.6, -1956.1),
            vec2(1762.0, -2040.0), vec2(1805.6, -2117.3), vec2(1870.0, -2184.0), vec2(1940.4, -2234.6), vec2(2025.0, -2268.0), vec2(2110.5, -2290.8),
        },
        time = 6000,
        cash = { 120, 320 },
        items = { 'goldchain', 'diamond_ring', 'rolex' }, -- Pawn & Loan buys them
        count = { 1, 3 },
    },
}
