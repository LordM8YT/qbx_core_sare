-- qbx_truckerjob's config/shared.lua with places in Port Meridian (sare-rp-meridian).
-- Copied over the original by sare/install-vps.sh.

---@param label string
---@param x number
---@param y number
---@param z number
local function store(label, x, y, z)
    return { label = label, coords = vec3(x, y, z), size = vec3(40.0, 40.0, 5.0), rotation = 0.0, debug = false }
end

return {
    locations = {
        main = {
            label = 'Truck Shed',
            coords = vec3(3126.0, -2186.0, 3.63),
            size = vec3(3.0, 3.0, 5.0),
            markerType = 2,
            markerRadius = 10.0,
            interactionsRadius = 3.0,
            rotation = 0.0,
            icon = 'fa-solid fa-eye',
            debug = false,
        },
        vehicle = {
            label = 'Truck Storage',
            coords = vec3(3110.0, -2186.0, 3.63),
            markerType = 2,
            markerRadius = 10.0,
            interactionsRadius = 5.0,
            rotation = 0.0,
            debug = false,
        },
        stores = {
            store('Harborlight Market', 2624.16, -2094.6, 6.57),
            store('Pier Street', 2794.58, -2125.4, 6.57),
            store('East Quay', 2920.0, -2023.5, 6.29),
            store('Hilltop', 2197.75, -1264.3, 29.79),
            store('Hillside', 2205.14, -1320.1, 13.9),
            store('North Avenue', 2732.07, -1320.1, 13.41),
            store('Meridian Heights', 2622.89, -1103.45, 56.29),
            store('Workshop Row', 3054.7, -1712.0, 6.76),
            store('West End', 1853.91, -2026.51, 6.15),
            store('South Beach', 2482.5, -2250.0, 3.31),
            store('North Quay', 3242.0, -1327.0, 15.05),
        },
    },
}
