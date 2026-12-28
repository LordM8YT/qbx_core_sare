-- qbx_taxijob's config/server.lua with places in Port Meridian (sare-rp-meridian).
-- Copied over the original by sare/install-vps.sh.

return {
    allowedVehicleModels = {
        'taxi',
    },
    maxFare = 2000,
    payCooldownSeconds = 5,
    cabSpawns = {
        vec4(2499.8, -2040.9, 6.23, 270.0),
        vec4(2493.5, -2040.9, 6.23, 270.0),
    },
    spawnPointMaxDistance = 25.0,
    deliverLocationMaxDistance = 20.0,
    chanceItemEnabled = true,
    chanceItem = 'cryptostick',
    chancePercent = 26,
}
