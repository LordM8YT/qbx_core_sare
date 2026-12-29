-- qbx_police's config/client.lua for Port Meridian (sare-rp-meridian). Copied over
-- the original by sare/install-vps.sh. The fields are explained in the original:
-- https://github.com/Qbox-project/qbx_police
local cars = { police = 'Police Cruiser' }

return {
    useTarget = false,
    polyDebug = false,

    handcuffItems = 'handcuffs',
    policeHelicopter = 'polmav',

    breakCuffs = true,
    breakCuffsDifficulty = { 'medium', 'hard', 'medium' },
    breakCuffsKeys = { 'w', 'a', 's', 'd' },

    -- r is a camera's rotation like in GTA V: x up and down, z from north to the left.
    securityCameras = {
        hideRadar = false,
        cameras = {
            { label = 'Meridian Police - Reception', coords = vec3(2485.8, -1819.2, 9.2), r = { x = -25.0, y = 0.0, z = -45.0 }, canRotate = true, isOnline = true },
            { label = 'Meridian Police - Yard', coords = vec3(2523.4, -1780.0, 10.8), r = { x = -25.0, y = 0.0, z = -100.0 }, canRotate = true, isOnline = true },
        },
    },

    authorizedVehicles = { [0] = cars, cars, cars, cars, cars }, -- by grade
    whitelistedVehicles = {},

    -- Speed cameras that fine every driver.
    radars = {
        enableRadars = false,
        useMPH = false,
        locations = {},
    },

    carItems = {},
    vehicleSettings = {},
}
