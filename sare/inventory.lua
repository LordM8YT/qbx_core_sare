-- A small inventory that answers to ox_inventory's server exports.
--
-- ox_inventory's interface is a web page and SARE has no NUI, so the resource
-- itself cannot run. This file gives qbx_core and other scripts the exports they
-- call most, with the same names and arguments. It is not ox_inventory's code.
-- fxmanifest.lua has `provide 'ox_inventory'`, so `exports.ox_inventory` lands here.

local items = require 'data.items'
local maxSlots = GetConvarInt('inventory:slots', 50)
local maxWeight = GetConvarInt('inventory:weight', 30000)

---@class SareSlot
---@field name string
---@field label string
---@field slot integer
---@field count integer
---@field weight number weight of the whole stack
---@field metadata table

---Loaded inventories by citizen id: slots by number.
---@type table<string, table<integer, SareSlot>>
local loaded = {}

---@param source Source | string
---@return Player?
local function getPlayer(source)
    return QBX.Players[tonumber(source)]
end

---@param player Player
---@return table<integer, SareSlot>
local function getSlots(player)
    local citizenid = player.PlayerData.citizenid
    local slots = loaded[citizenid]
    if slots then return slots end

    slots = {}
    local stored = MySQL.scalar.await('SELECT inventory FROM players WHERE citizenid = ?', { citizenid })
    for _, item in ipairs(stored and json.decode(stored) or {}) do
        local data = items[item.name]
        if data then
            slots[item.slot] = {
                name = item.name,
                label = data.label,
                slot = item.slot,
                count = item.count,
                weight = (data.weight or 0) * item.count,
                metadata = item.metadata or {},
            }
        else
            lib.print.warn(('%s has the item %s, which is not in data/items.lua. It was removed'):format(citizenid, item.name))
        end
    end
    loaded[citizenid] = slots
    return slots
end

---@param slots table<integer, SareSlot>
---@return SareSlot[] sorted by slot
local function toList(slots)
    local list = {}
    for _, item in pairs(slots) do list[#list + 1] = item end
    table.sort(list, function(a, b) return a.slot < b.slot end)
    return list
end

---Stores the inventory and gives it to PlayerData.items, where QB scripts read it.
---@param player Player
---@param slots table<integer, SareSlot>
local function changed(player, slots)
    local list = toList(slots)
    local rows, copies = {}, {}
    for i, item in ipairs(list) do
        rows[i] = { name = item.name, slot = item.slot, count = item.count, metadata = item.metadata }
        local copy = lib.table.deepclone(item)
        copy.amount, copy.info = copy.count, copy.metadata
        copies[item.slot] = copy
    end
    MySQL.update.await('UPDATE players SET inventory = ? WHERE citizenid = ?', { json.encode(rows), player.PlayerData.citizenid })
    SetPlayerData(player.PlayerData.source, 'items', copies)
end

---@param item SareSlot
---@param name string
---@param metadata? table | string
---@return boolean
local function matches(item, name, metadata)
    if item.name ~= name then return false end
    if not metadata then return true end
    if type(metadata) ~= 'table' then metadata = { type = metadata } end
    for key, value in pairs(metadata) do
        if not lib.table.matches(item.metadata[key], value) then return false end
    end
    return true
end

---@param player Player
---@param name string
---@param metadata? table | string
---@return SareSlot[]
local function find(player, name, metadata)
    local found = {}
    for _, item in ipairs(toList(getSlots(player))) do
        if matches(item, name, metadata) then found[#found + 1] = item end
    end
    return found
end

---@param player Player
---@param name string
---@param metadata? table | string
---@return integer
local function count(player, name, metadata)
    -- Cash is kept in one place only, PlayerData.money
    if name == 'money' then return player.PlayerData.money.cash end
    local total = 0
    for _, item in ipairs(find(player, name, metadata)) do total += item.count end
    return total
end

---@param slots table<integer, SareSlot>
---@return number
local function getWeight(slots)
    local weight = 0
    for _, item in pairs(slots) do weight += item.weight end
    return weight
end

---@param amount any
---@return integer?
local function validAmount(amount)
    amount = tonumber(amount)
    return amount and amount >= 1 and amount < math.huge and math.floor(amount) or nil
end

local inventory = {}

function inventory.Items(name)
    if name then return items[name] end
    return items
end

function inventory.GetInventory(source)
    local player = getPlayer(source)
    if not player then return end
    local slots = getSlots(player)
    return { id = player.PlayerData.source, owner = player.PlayerData.citizenid, type = 'player', items = toList(slots), slots = maxSlots, weight = getWeight(slots), maxWeight = maxWeight }
end

function inventory.GetInventoryItems(source)
    local player = getPlayer(source)
    return player and toList(getSlots(player))
end

function inventory.CanCarryItem(source, name, amount)
    local player, data = getPlayer(source), items[name]
    amount = validAmount(amount or 1)
    if not player or not data or not amount then return false end
    return getWeight(getSlots(player)) + (data.weight or 0) * amount <= maxWeight
end

function inventory.AddItem(source, name, amount, metadata, slot)
    local player, data = getPlayer(source), items[name]
    amount = validAmount(amount or 1)
    if not player then return false, 'invalid_inventory' end
    if not data or not amount then return false, 'invalid_item' end
    if name == 'money' then return AddMoney(player.PlayerData.source, 'cash', amount, 'inventory') end
    if not inventory.CanCarryItem(source, name, amount) then return false, 'inventory_full' end

    if type(metadata) ~= 'table' then metadata = metadata and { type = metadata } or {} end
    local slots = getSlots(player)
    local stacks = data.stack ~= false

    local target = tonumber(slot)
    if target and (target < 1 or target > maxSlots or target % 1 ~= 0) then return false, 'invalid_slot' end
    local function fits(at)
        return not slots[at] or stacks and slots[at].name == name and lib.table.matches(slots[at].metadata, metadata)
    end

    -- Items that do not stack take one slot each
    local targets, left = {}, stacks and 1 or amount
    if target and fits(target) then targets[1], left = target, left - 1 end
    if stacks and left > 0 then
        for i = 1, maxSlots do
            if slots[i] and fits(i) then targets[1], left = i, 0 break end
        end
    end
    for i = 1, maxSlots do
        if left == 0 then break end
        if not slots[i] and i ~= targets[1] then targets[#targets + 1], left = i, left - 1 end
    end
    if left > 0 then return false, 'inventory_full' end

    local each = stacks and amount or 1
    for _, at in ipairs(targets) do
        local item = slots[at] or { name = name, label = data.label, slot = at, count = 0, metadata = lib.table.deepclone(metadata) }
        item.count += each
        item.weight = (data.weight or 0) * item.count
        slots[at] = item
    end
    changed(player, slots)
    return true, slots[targets[1]]
end

function inventory.RemoveItem(source, name, amount, metadata, slot)
    local player, data = getPlayer(source), items[name]
    amount = validAmount(amount or 1)
    if not player then return false, 'invalid_inventory' end
    if not data or not amount then return false, 'invalid_item' end
    if name == 'money' then
        if count(player, name) < amount then return false, 'not_enough_items' end
        return RemoveMoney(player.PlayerData.source, 'cash', amount, 'inventory')
    end

    local slots = getSlots(player)
    local found = find(player, name, metadata)
    slot = tonumber(slot)
    if slot then
        found = slots[slot] and matches(slots[slot], name, metadata) and { slots[slot] } or {}
    end
    local total = 0
    for _, item in ipairs(found) do total += item.count end
    if total < amount then return false, 'not_enough_items' end

    for _, item in ipairs(found) do
        local taken = math.min(item.count, amount)
        amount -= taken
        item.count -= taken
        item.weight = (data.weight or 0) * item.count
        if item.count == 0 then slots[item.slot] = nil end
        if amount == 0 then break end
    end
    changed(player, slots)
    return true
end

function inventory.SetItem(source, name, amount, metadata)
    local player = getPlayer(source)
    -- qbx_core reports its own cash here, which this inventory reads directly
    if name == 'money' then return true end
    if not player or not items[name] then return false end
    local difference = (tonumber(amount) or 0) - count(player, name, metadata)
    if difference > 0 then return inventory.AddItem(source, name, difference, metadata) end
    if difference < 0 then return inventory.RemoveItem(source, name, -difference, metadata) end
    return true
end

function inventory.GetItemCount(source, name, metadata)
    local player = getPlayer(source)
    return player and count(player, name, metadata) or 0
end

function inventory.GetItem(source, name, metadata, returnsCount)
    local player, data = getPlayer(source), items[name]
    if not player or not data then return end
    local total = count(player, name, metadata)
    if returnsCount then return total end
    return { name = name, label = data.label, weight = data.weight or 0, stack = data.stack ~= false, count = total }
end

function inventory.GetSlot(source, slot)
    local player = getPlayer(source)
    return player and getSlots(player)[tonumber(slot)]
end

function inventory.GetSlotsWithItem(source, name, metadata)
    local player = getPlayer(source)
    return player and find(player, name, metadata)
end

function inventory.GetSlotWithItem(source, name, metadata)
    local player = getPlayer(source)
    return player and find(player, name, metadata)[1]
end

function inventory.Search(source, search, names, metadata)
    local player = getPlayer(source)
    if not player then return end
    local function one(name)
        if search == 'count' then return count(player, name, metadata) end
        return find(player, name, metadata)
    end
    if type(names) ~= 'table' then return one(names) end
    local result = {}
    for _, name in pairs(names) do result[name] = one(name) end
    return result
end

function inventory.ClearInventory(source, keep)
    local player = getPlayer(source)
    if not player then return end
    local kept = {}
    for _, name in ipairs(type(keep) == 'table' and keep or { keep }) do kept[name] = true end
    local slots = getSlots(player)
    for slot, item in pairs(slots) do
        if not kept[item.name] then slots[slot] = nil end
    end
    changed(player, slots)
end

for name, fn in pairs(inventory) do exports(name, fn) end

AddEventHandler('QBCore:Server:PlayerLoaded', function(player)
    changed(player, getSlots(player))
end)

local function forget(source)
    local player = getPlayer(source)
    if player then loaded[player.PlayerData.citizenid] = nil end
end

AddEventHandler('QBCore:Server:OnPlayerUnload', forget)
AddEventHandler('QBCore:Server:PlayerDropped', function(player)
    loaded[player.PlayerData.citizenid] = nil
end)

---Uses one item: the callback of CreateUseableItem, or food and drink from data/items.lua.
---@param source Source
---@param item SareSlot
---@return boolean used
local function use(source, item)
    local callback = QBX.UsableItems[item.name]
    if callback then
        local copy = lib.table.deepclone(item)
        copy.amount, copy.info = copy.count, copy.metadata
        callback(source, copy)
        return true
    end

    local data = items[item.name]
    if not data.hunger and not data.thirst then return false end
    if not inventory.RemoveItem(source, item.name, 1, nil, item.slot) then return false end
    for _, need in ipairs({ 'hunger', 'thirst' }) do
        if data[need] then
            SetMetadata(source, need, math.min(100, GetMetadata(source, need) + data[need]))
        end
    end
    return true
end

-- Until there is an inventory screen, items are listed and used with commands.
lib.addCommand('inventory', { help = 'Show what you carry' }, function(source)
    local player = getPlayer(source)
    if not player then return end
    local lines = {}
    for _, item in ipairs(toList(getSlots(player))) do
        lines[#lines + 1] = ('%dx %s (/use %s)'):format(item.count, item.label, item.name)
    end
    Notify(source, #lines > 0 and table.concat(lines, '\n') or 'You carry nothing', 'inform', 8000)
end)

lib.addCommand('use', {
    help = 'Use an item you carry',
    params = { { name = 'item', type = 'string', help = 'Item name, see /inventory' } },
}, function(source, args)
    local player = getPlayer(source)
    local item = player and find(player, args.item:lower())[1]
    if not item then return Notify(source, 'You do not have that item', 'error') end
    if not use(source, item) then Notify(source, ('%s cannot be used'):format(item.label), 'error') end
end)
