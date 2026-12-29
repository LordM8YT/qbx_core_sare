-- Posters players draw themselves: the drawings they keep, the item, and the walls.
local config = require 'config.shared'
local art = require 'config.art'
local base = require 'server.base'
local limits = config.posters

local posters = {}
local hung = {}     -- by number: { id, at, heading, design, by, ends, entity }
local count = 0

local function known(list, value) return lib.table.contains(list, value) and value or nil end

---Words from a player, on one line.
local function words(text, most)
    if type(text) ~= 'string' then return '' end
    text = text:gsub('[%c<>~^]', ' '):gsub('%s+', ' '):match('^%s*(.-)%s*$')
    local ends = utf8.len(text) and utf8.offset(text, most + 1)
    return utf8.len(text) and (ends and text:sub(1, ends - 1) or text) or ''
end

---A drawing with nothing in it but what a poster can have.
function posters.clean(design)
    if type(design) ~= 'table' then return end
    local new = {
        title = words(design.title, art.title), line = words(design.line, art.line),
        motif = known(art.motifs, design.motif), inks = known(art.inks, design.inks), layout = known(art.layouts, design.layout),
    }
    if new.title == '' or not new.motif or not new.inks or not new.layout then return end
    return new
end

local function key(player) return 'drawings:' .. player.PlayerData.citizenid end

function posters.saved(player) return json.decode(GetResourceKvpString(key(player)) or '[]') or {} end

lib.callback.register('misprint:server:saveDrawing', function(source, slot, design)
    local player = base.getPlayer(source)
    if not player or not base.isNear(source, config.work.desk) then return false end
    local list = posters.saved(player)
    slot = math.floor(base.number(slot, 1, limits.saved) or 1)
    if design == nil then
        if not list[slot] then return false end
        table.remove(list, slot)
    else
        design = posters.clean(design)
        if not design then return false end
        list[math.min(slot, #list + 1)] = design
    end
    SetResourceKvp(key(player), json.encode(list))
    return list
end)

---@return string? title when the player had room for them
function posters.give(source, design, copies, score)
    local quality = score >= 90 and 'Perfect print' or score >= 50 and 'Good print' or 'The colours are a bit off'
    local given = exports.ox_inventory:AddItem(source, 'poster', copies, {
        label = 'Poster: ' .. design.title, description = quality, design = design,
    })
    return given and design.title or nil
end

local function use(source, item)
    local design = item.metadata and posters.clean(item.metadata.design)
    if not design then return end
    TriggerClientEvent('misprint:client:poster', source, design, item.slot)
end
exports.qbx_core:CreateUseableItem('poster', use)

---Holds a poster up for everybody close by.
RegisterNetEvent('misprint:server:showPoster', function(slot)
    local source = source
    local item = base.getPlayer(source) and exports.ox_inventory:GetSlot(source, tonumber(slot))
    local design = item and item.name == 'poster' and posters.clean(item.metadata.design)
    if not design then return end
    local coords = GetEntityCoords(GetPlayerPed(source))
    for _, id in ipairs(GetPlayers()) do
        id = tonumber(id)
        if id ~= source and base.isNear(id, coords, 5.0) then TriggerClientEvent('misprint:client:shown', id, design) end
    end
end)

-- On the walls

local function store()
    local list = {}
    for _, poster in pairs(hung) do
        list[#list + 1] = { at = { poster.at.x, poster.at.y, poster.at.z }, heading = poster.heading, design = poster.design, by = poster.by, ends = poster.ends }
    end
    SetResourceKvp('walls', json.encode(list))
end

local function shown(poster) return { id = poster.id, at = poster.at, design = poster.design } end

local function put(at, heading, design, by, ends)
    count += 1
    local poster = { id = count, at = at, heading = heading, design = design, by = by, ends = ends }
    local entity = CreateObject(('Misprint poster %s %s'):format(design.motif, design.inks), at.x, at.y, at.z, true, true, false)
    if entity and entity ~= 0 then
        SetEntityHeading(entity, heading)
        FreezeEntityPosition(entity, true)
        poster.entity = entity
    end
    hung[count] = poster
    return poster
end

local function take(poster)
    hung[poster.id] = nil
    if poster.entity then DeleteEntity(poster.entity) end
    TriggerClientEvent('misprint:client:wall', -1, poster.id, nil)
end

lib.callback.register('misprint:server:hang', function(source, slot, at, heading)
    local player = base.getPlayer(source)
    local item = player and exports.ox_inventory:GetSlot(source, tonumber(slot))
    local design = item and item.name == 'poster' and posters.clean(item.metadata.design)
    heading = base.number(heading, -720, 720)
    if not design or type(at) ~= 'vector3' or not heading or not base.isNear(source, at, limits.reach + 1.5) then return false end
    local mine, oldest, total = 0, nil, 0
    for _, poster in pairs(hung) do
        total += 1
        if poster.by == player.PlayerData.citizenid then mine += 1 end
        if not oldest or poster.id < oldest.id then oldest = poster end
        if #(poster.at - at) < 0.7 then base.notify(source, 'There is a poster there already', 'error') return false end
    end
    if mine >= limits.hungEach then base.notify(source, ('You have %d posters up. Take one down first'):format(mine), 'error') return false end
    if not exports.ox_inventory:RemoveItem(source, 'poster', 1, nil, item.slot) then return false end
    if total >= limits.hung then take(oldest) end
    local poster = put(at, heading, design, player.PlayerData.citizenid, os.time() + limits.hours * 3600)
    TriggerClientEvent('misprint:client:wall', -1, poster.id, shown(poster))
    store()
    return true
end)

---Who hung it gets it back. For everybody else it tears.
lib.callback.register('misprint:server:takeDown', function(source, id)
    local player, poster = base.getPlayer(source), hung[tonumber(id) or 0]
    if not player or not poster or not base.isNear(source, poster.at, 3.5) then return false end
    take(poster)
    store()
    if poster.by == player.PlayerData.citizenid then posters.give(source, poster.design, 1, 60) else base.notify(source, 'It tore') end
    return true
end)

lib.callback.register('misprint:server:walls', function()
    local list = {}
    for _, poster in pairs(hung) do list[#list + 1] = shown(poster) end
    return list
end)

CreateThread(function()
    for _, old in ipairs(json.decode(GetResourceKvpString('walls') or '[]') or {}) do
        local design = posters.clean(old.design)
        if design and old.ends > os.time() then put(vec3(old.at[1], old.at[2], old.at[3]), old.heading, design, old.by, old.ends) end
    end
    while true do
        Wait(60000)
        local gone = false
        for _, poster in pairs(hung) do
            if os.time() > poster.ends then take(poster) gone = true end
        end
        if gone then store() end
    end
end)

return posters
