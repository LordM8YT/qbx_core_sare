-- qbx_management's config/server.lua with places in Port Meridian (sare-rp-meridian).
-- Copied over the original by sare/install-vps.sh. The fields are explained in
-- the original: https://github.com/Qbox-project/qbx_management

---@param coords vector3
---@return ZoneInfo
local function office(coords)
    return { coords = coords, size = vec3(1.5, 1.5, 2.5), rotation = 0.0, type = 'job' }
end

return {
    discordWebhook = nil,
    minOnDutyLogTimeMinutes = 30,
    formatDateTime = '%m-%d-%Y %H:%M',

    ---@type table<GroupName, ZoneInfo|ZoneInfo[]>
    menus = {
        police = office(vec3(2474.0, -1798.2, 6.31)),
        ambulance = office(vec3(2642.0, -1410.6, 12.91)),
        mechanic = office(vec3(3077.8, -1794.5, 6.31)),
        taxi = office(vec3(2499.8, -2040.9, 6.23)),
    },
}
