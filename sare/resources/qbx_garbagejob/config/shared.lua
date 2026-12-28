-- qbx_garbagejob's config/shared.lua with places in Port Meridian (sare-rp-meridian).
-- Copied over the original by sare/install-vps.sh.

return {
    truckPrice = 250,
    locations = {
        main = {
            label = 'Garbage Depot',
            coords = vec3(3110.0, -2182.4, 3.63),
        },
        vehicle = {
            label = 'Garbage Truck Storage',
            coords = {
                vec4(3082.8, -2182.4, 3.63, 0.0),
                vec4(3090.8, -2182.4, 3.63, 0.0),
            },
        },
        paycheck = {
            label = 'Payslip Collection',
            coords = vec3(3131.0, -2174.8, 3.71),
        },
        trashcan = {
            { name = 'Harborlight Market', coords = vec4(2624.16, -2094.6, 6.57, 180.0) },
            { name = 'Pier Street', coords = vec4(2794.58, -2125.4, 6.57, 0.0) },
            { name = 'East Quay', coords = vec4(2920.0, -2023.5, 6.29, 0.0) },
            { name = 'Hillside', coords = vec4(2205.14, -1320.1, 13.9, 180.0) },
            { name = 'North Avenue', coords = vec4(2732.07, -1320.1, 13.41, 180.0) },
            { name = 'Workshop Row', coords = vec4(3054.7, -1712.0, 6.76, 0.0) },
            { name = 'West End', coords = vec4(1853.91, -2026.51, 6.15, 0.0) },
            { name = 'South Beach', coords = vec4(2482.5, -2250.0, 3.31, 270.0) },
        },
    },
}
