-- qbx_towjob's config/shared.lua with places in Port Meridian (sare-rp-meridian)
-- and SARE's cars. Copied over the original by sare/install-vps.sh.

return {
    locations = {
        ['main'] = {
            label = 'Towing HQ',
            coords = vec4(3091.40, -1793.00, 6.31, 0.0),
        },
        ['vehicle'] = {
            label = 'Tow truck',
            coords = vec4(3118.00, -1808.00, 6.23, 90.0),
        },
        ['dropoff'] = {
            label = 'Vehicle Drop Off Location',
            coords = vec3(3100.00, -1808.00, 6.25),
        },
        -- Broken-down cars at the kerb. They stand with heading 0, so facing south
        ['towspots'] = {
            { model = 'compact', coords = vec3(2726.0, -1570.0, 8.60) }, -- Kestrel Street
            { model = 'sedan', coords = vec3(2866.0, -1635.0, 8.03) }, -- Foundry Street
            { model = 'suv', coords = vec3(3013.5, -2030.0, 4.71) }, -- Harbor Avenue
            { model = 'pickup', coords = vec3(2146.0, -1570.0, 9.34) }, -- Linden Street
            { model = 'sports', coords = vec3(3156.0, -1625.0, 8.26) }, -- Forge Street
            { model = 'compact', coords = vec3(2586.0, -1440.0, 11.85) }, -- Union Street
            { model = 'sedan', coords = vec3(3013.5, -1435.0, 12.00) }, -- Harbor Avenue
            { model = 'suv', coords = vec3(2291.0, -1700.0, 6.83) }, -- Arcade Street
            { model = 'pickup', coords = vec3(1881.0, -1640.0, 8.01) }, -- Second Avenue
            { model = 'sports', coords = vec3(2726.0, -1920.0, 6.01) }, -- Kestrel Street
            { model = 'compact', coords = vec3(2866.0, -1930.0, 6.00) }, -- Foundry Street
            { model = 'sedan', coords = vec3(2586.0, -1920.0, 6.01) }, -- Union Street
            { model = 'suv', coords = vec3(2146.0, -1760.0, 6.30) }, -- Linden Street
            { model = 'pickup', coords = vec3(3156.0, -1400.0, 13.72) }, -- Forge Street
            { model = 'sports', coords = vec3(2291.0, -1410.0, 12.54) }, -- Arcade Street
        }
    }
}
