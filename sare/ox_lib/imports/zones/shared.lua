-- lib.zones for SARE: the same functions and fields as ox_lib's, written
-- without FiveM's `glm` library. Boxes turn around the vertical axis only, and
-- `debug` draws nothing.
-- Licensed like ox_lib: LGPL-3.0-or-later.

---@type table<integer, table>
local zones, current, nearby = {}, {}, {}
local nextId = 0
-- ox_target looks here
Zones = zones

local function vector(value)
    return vec3(value.x or value[1], value.y or value[2], value.z or value[3])
end

---Even-odd rule: a line from the point crosses the border an odd number of times.
local function insidePolygon(points, x, y)
    local inside = false
    local last = points[#points]
    for i = 1, #points do
        local point = points[i]
        if (point.y > y) ~= (last.y > y) and x < (last.x - point.x) * (y - point.y) / (last.y - point.y) + point.x then
            inside = not inside
        end
        last = point
    end
    return inside
end

local function containsPolygon(self, coords, updateDistance)
    if updateDistance then self.distance = #(self.coords - coords) end
    return math.abs(coords.z - self.coords.z) <= self.thickness / 2 and insidePolygon(self.polygon, coords.x, coords.y)
end

local function containsSphere(self, coords, updateDistance)
    local distance = #(self.coords - coords)
    if updateDistance then self.distance = distance end
    return distance < self.radius
end

local function remove(self)
    zones[self.id], current[self.id] = nil, nil
end

local function add(zone, kind, contains)
    nextId += 1
    zone.id = nextId
    zone.__type = kind
    zone.contains = contains
    zone.remove = remove
    zone.setDebug = noop
    zones[zone.id] = zone
    return zone
end

-- Client: enter, exit and inside ----------------------------------------------

---One zone's failing callback must not stop the others.
local function call(zone, event)
    if not zone[event] then return end
    local ok, err = pcall(zone[event], zone)
    if not ok then lib.print.error(err) end
end

if lib.context == 'client' then
    CreateThread(function()
        while true do
            local coords = GetEntityCoords(cache.ped)
            cache.coords = coords
            nearby = {}

            local entered = {}
            for id, zone in pairs(zones) do
                local contains = zone:contains(coords, true)
                if zone.distance < 100 then nearby[#nearby + 1] = zone end
                if contains and not current[id] then
                    entered[#entered + 1] = zone
                elseif not contains and current[id] then
                    current[id], zone.insideZone = nil, false
                    -- Leaving comes before entering, as in ox_lib
                    CreateThread(function() call(zone, 'onExit') end)
                end
            end
            for i = 1, #entered do
                local zone = entered[i]
                current[zone.id], zone.insideZone = zone, true
                CreateThread(function() call(zone, 'onEnter') end)
            end

            Wait(300)
        end
    end)

    CreateThread(function()
        while true do
            -- A copy, because a zone may remove itself
            for _, zone in pairs(table.clone(current)) do call(zone, 'inside') end
            Wait(next(current) and 0 or 100)
        end
    end)
end

-- API --------------------------------------------------------------------------

lib.zones = {}

---@param data { points: vector3[], thickness?: number, [string]: any }
function lib.zones.poly(data)
    data.thickness = data.thickness or 4
    data.polygon = {}
    local sum = vec3(0, 0, 0)
    for i, point in ipairs(data.points) do
        data.polygon[i] = vector(point)
        sum += data.polygon[i]
    end
    data.coords = sum / #data.polygon
    data.radius = 0
    for _, point in ipairs(data.polygon) do data.radius = math.max(data.radius, #(point - data.coords)) end
    return add(data, 'poly', containsPolygon)
end

---@param data { coords: vector3, size?: vector3, rotation?: number, [string]: any }
function lib.zones.box(data)
    data.coords = vector(data.coords)
    data.size = data.size and vector(data.size) / 2 or vec3(2, 2, 2)
    data.thickness = data.size.z * 2
    data.width, data.length = data.size.x * 2, data.size.y * 2
    local rotation = data.rotation or 0
    local angle = math.rad(type(rotation) == 'number' and rotation or rotation.z)
    local sin, cos = math.sin(angle), math.cos(angle)
    data.polygon = {}
    for i, corner in ipairs({ { 1, 1 }, { -1, 1 }, { -1, -1 }, { 1, -1 } }) do
        local x, y = corner[1] * data.size.x, corner[2] * data.size.y
        data.polygon[i] = data.coords + vec3(x * cos - y * sin, x * sin + y * cos, 0)
    end
    return add(data, 'box', containsPolygon)
end

---@param data { coords: vector3, radius?: number, [string]: any }
function lib.zones.sphere(data)
    data.coords = vector(data.coords)
    data.radius = (data.radius or 2) + 0.0
    return add(data, 'sphere', containsSphere)
end

function lib.zones.getAllZones() return zones end
function lib.zones.getCurrentZones() return current end
function lib.zones.getNearbyZones() return nearby end

return lib.zones
