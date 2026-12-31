-- qbx_houserobbery's config/server.lua for the Qbox test server.
return {
    minimumPolice = 0, -- raise it when the police are often at work
    notEnoughCopsNotify = true,
    -- An advanced lockpick, or a lockpick with a screwdriver set (sold at Torque & Sons Parts).
    requiredItems = { 'advancedlockpick', 'screwdriverset' },
    -- The numbers are the pools in config/shared.lua. togive: how many different items; toget: how many of each.
    rewards = {
        { items = { 'metalscrap', 'plastic', 'copper', 'iron', 'aluminum', 'steel', 'glass' }, togive = { min = 2, max = 4 }, toget = { min = 2, max = 5 } },
        { items = { 'diamond_ring', 'goldchain', 'rolex', '10kgoldchain' }, togive = { min = 1, max = 2 }, toget = { min = 1, max = 2 } },
        { items = { 'bandage', 'painkillers', 'cleaningkit' }, togive = { min = 1, max = 2 }, toget = { min = 1, max = 3 } },
        { items = { 'electronickit', 'radio', 'cryptostick' }, togive = { min = 1, max = 1 }, toget = { min = 1, max = 1 } },
        { items = { 'metalscrap', 'plastic', 'copper', 'iron', 'aluminum', 'steel', 'glass' }, togive = { min = 3, max = 6 }, toget = { min = 6, max = 15 } },
        { items = { 'diamond_ring', 'goldchain', 'rolex', '10kgoldchain' }, togive = { min = 1, max = 3 }, toget = { min = 2, max = 4 } },
        { items = { 'money' }, togive = { min = 1, max = 1 }, toget = { min = 80, max = 350 } },
    },
}
