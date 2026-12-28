-- qbx_recyclejob's config/client.lua with places in Hall 9 at the port of Port
-- Meridian (sare-rp-meridian). Copied over the original by sare/install-vps.sh.
return {
    useTarget = false,
    debugPoly = false,

    outsideLocation = vector4(3266.1, -2148.9, 3.4, 0.0), -- Hall 9 at the port, the small door
    insideLocation = vector4(3266.1, -2145.4, 3.5, 180.0),
    dutyLocation = vector4(3262.0, -2143.0, 3.5, 180.0),
    dropLocation = vector4(3262.0, -2134.0, 3.5, 180.0),

    drawPackageLocationBlip = true,
    drawDropLocationBlip = true,

    pickupActionDuration 	= math.random(4000, 6000),
    deliveryActionDuration 	= 5000,

    pickupLocations = { -- along the racks and the west wall
        vector4(3243.0, -2120.1, 3.5, 0.0),
        vector4(3245.7, -2120.1, 3.5, 0.0),
        vector4(3248.4, -2120.1, 3.5, 0.0),
        vector4(3251.1, -2120.1, 3.5, 0.0),
        vector4(3253.8, -2120.1, 3.5, 0.0),
        vector4(3256.5, -2120.1, 3.5, 0.0),
        vector4(3242.0, -2140.0, 3.5, 0.0),
        vector4(3242.0, -2136.5, 3.5, 0.0),
        vector4(3242.0, -2133.0, 3.5, 0.0),
        vector4(3242.0, -2129.5, 3.5, 0.0),
        vector4(3242.0, -2126.0, 3.5, 0.0),
    },
    warehouseObjects = {
        [1] = 'prop_boxpile_05a',
        [2] = 'prop_boxpile_04a',
        [3] = 'prop_boxpile_06b',
        [4] = 'prop_boxpile_02c',
        [5] = 'prop_boxpile_02b',
        [6] = 'prop_boxpile_01a',
        [7] = 'prop_boxpile_08a',
    },
    pickupBoxModel = 'prop_cs_cardbox_01',
}
