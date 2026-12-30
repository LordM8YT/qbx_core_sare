-- qbx_police's config/shared.lua with places in Port Meridian (sare-rp-meridian).
-- Copied over the original by sare/install-vps.sh. The fields are explained in
-- the original: https://github.com/Qbox-project/qbx_police
return {
    timeout = 10000,
    maxSpikes = 0, -- tyres cannot burst in SARE yet
    policePlatePrefix = 'PMPD',
    fineLogger = false,
    maxFine = 100000, -- the most that /fine takes
    objects = { -- props of the map (its props.json)
        cone = { model = `road_cone`, freeze = false },
        barrier = { model = `wo_jersey`, freeze = true },
        roadsign = { model = `stop_sign`, freeze = true },
        tent = { model = `sh_gazebo0`, freeze = true },
        light = { model = `street_lamp`, freeze = true },
        chair = { model = `ho_chair_white`, freeze = true },
        tabe = { model = `picnic_table`, freeze = true }, -- spelled as in the original
    },

    locations = {
        duty = {
            vec3(2493.0, -1811.8, 6.31), -- the reception
        },
        vehicle = { -- the lane behind the gate, cars face the street
            vec4(2532.0, -1786.0, 6.23, 0.0),
            vec4(2536.5, -1786.0, 6.23, 0.0),
        },
        stash = {},
        impound = {
            vec3(2482.0, -1775.0, 6.23), -- by the mesh in the yard
        },
        helicopter = {}, -- SARE has no aircraft
        armory = {},
        trash = {
            vec3(2475.0, -1793.4, 6.23), -- the bin outside the back door
        },
        fingerprint = {
            vec3(2504.5, -1807.5, 6.31), -- the interview room
        },
        evidence = {},
        stations = {
            { label = 'Meridian Police', coords = vec3(2493.0, -1826.0, 6.31) },
        },
    },

    radars = {
        speedFines = {
            { fine = 25, maxSpeed = 10 },
            { fine = 50, maxSpeed = 30 },
            { fine = 250, maxSpeed = 80 },
            { fine = 500, maxSpeed = 180 },
        },
    },
}
