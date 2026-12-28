-- qbx_garbagejob's config/server.lua for SARE: a pickup, as the map has no garbage truck, and no
-- cryptostick, which is not one of the items.

return {
    vehicle = 'pickup',
    giveItemReward = false,
    itemRewardChance = 75,
    itemRewardName = 'cryptostick',
    minStops = 5,
    bagUpperWorth = 100,
    bagLowerWorth = 50,
    minBagsPerStop = 2,
    maxBagsPerStop = 5
}
