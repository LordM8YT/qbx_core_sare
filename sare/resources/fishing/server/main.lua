local config = require 'config.shared'
local ox = exports.ox_inventory

local FISH, BAITS = {}, {}
for _, fish in ipairs(config.fish) do FISH[fish.item] = fish end
for _, bait in ipairs(config.baits) do BAITS[bait.item] = bait end

-- By player: the line that is out. { rod, bait, water, catch, bite, meters, hooked }
local lines = {}
local records = json.decode(GetResourceKvpString('records') or '{}') or {} -- by fish: { kg, name }

local function notify(source, text, kind) exports.qbx_core:Notify(source, text, kind or 'inform') end

---The player, if they can do something with their hands.
local function getPlayer(source)
    local player = exports.qbx_core:GetPlayer(source)
    local data = player and player.PlayerData
    if not data or data.metadata.isdead or data.metadata.inlaststand or data.metadata.ishandcuffed then return end
    local ped = GetPlayerPed(source)
    if ped == 0 or GetVehiclePedIsIn(ped, false) ~= 0 then return end
    return player, GetEntityCoords(ped)
end

---What the character has caught: { count, log = { [fish] = { n, best } }, treasure }
local function journal(player)
    local data = player.PlayerData.metadata.fishing
    data = type(data) == 'table' and data or {}
    data.count, data.log = data.count or 0, data.log or {}
    return data
end

local function rank(count)
    local best, after = config.ranks[1], nil
    for _, step in ipairs(config.ranks) do
        if count >= step[1] then best = step elseif not after then after = step end
    end
    return best, after
end

---How far a place is from a line of points, on the map.
local function away(at, line)
    local best = math.huge
    for i = 1, #line - 1 do
        local a, b = line[i], line[i + 1]
        local dx, dy = b.x - a.x, b.y - a.y
        local t = math.max(0.0, math.min(1.0, ((at.x - a.x) * dx + (at.y - a.y) * dy) / (dx * dx + dy * dy)))
        local x, y = at.x - a.x - t * dx, at.y - a.y - t * dy
        best = math.min(best, math.sqrt(x * x + y * y))
    end
    return best
end

local function waterAt(coords)
    for _, water in ipairs(config.waters) do
        if away(coords, water.line) <= water.reach then return water end
    end
end

---The fish the buyer pays more for today.
local function special()
    local list = {}
    for _, fish in ipairs(config.fish) do
        if fish.often >= 10 and fish.price[2] > 0 then list[#list + 1] = fish.item end
    end
    return list[os.date('*t').yday % #list + 1]
end

local function worth(fish, kg)
    local price = fish.price[1] + fish.price[2] * kg
    return math.floor(price * (fish.item == special() and config.buyer.special or 1) + 0.5)
end

local function draw(list)
    local sum = 0
    for _, it in ipairs(list) do sum += it.often end
    local at = math.random() * sum
    for _, it in ipairs(list) do
        at -= it.often
        if at <= 0 then return it end
    end
    return list[#list]
end

---What bites. Decided when the line goes out, and told when it is landed.
local function pick(water, bait, rod, night, step)
    if math.random() < config.junk then return { junk = draw(config.junkItems).item, kg = 0.5, fight = 0.05 } end
    local list = {}
    for _, fish in ipairs(config.fish) do
        local here = lib.table.contains(fish.waters, water.id)
        if here and (night or not fish.night) and (rod.most > 100.0 or not fish.deep) and fish.item ~= bait.item then
            -- Luck takes from the common ones and gives to the rare.
            local often = fish.often * (fish.often >= 20 and 1 - 0.6 * bait.luck or fish.often < 10 and 1 + bait.luck or 1)
            list[#list + 1] = { fish = fish, often = often }
        end
    end
    local fish = draw(list).fish
    local low, high = fish.kg[1], math.min(fish.kg[2], rod.most)
    local kg = low + (high - low) * math.random() ^ (2.6 - step[4] - 0.6 * bait.luck)
    -- A big one of its kind fights harder.
    local size = high > low and (kg - low) / (high - low) or 0
    return { fish = fish, kg = math.max(0.1, math.floor(kg * 10 + 0.5) / 10), fight = math.min(1.0, fish.fight * (0.8 + 0.5 * size)) }
end

local function reelIn(source)
    lines[source] = nil
    if GetPlayerName(source) then Player(source).state:set('fishing', nil, true) end
end

---@param at vector2 where the float lands
---@param power number 0 to 1, how good the cast was
lib.callback.register('fishing:server:cast', function(source, rodName, baitName, at, power, night)
    reelIn(source)
    local rod, bait = config.rods[rodName], BAITS[baitName]
    local player, coords = getPlayer(source)
    if not player or not rod or not bait or type(at) ~= 'vector2' then return false end
    if #(coords.xy - at) > rod.cast + 4.0 then return false end
    local water = waterAt(coords)
    if not water then notify(source, 'Nothing lives in this water', 'error') return false end
    if ox:GetItemCount(source, rodName) < 1 or ox:GetItemCount(source, baitName) < 1 then return false end

    local step = rank(journal(player).count)
    power = math.max(0.0, math.min(1.0, tonumber(power) or 0.0))
    local line = { rod = rod, bait = bait, water = water, catch = pick(water, bait, rod, night == true, step), meters = #(coords.xy - at) }
    lines[source] = line
    Player(source).state:set('fishing', { x = at.x, y = at.y }, true)
    local wait = math.random(config.wait[1], config.wait[2]) * step[3] * (1.15 - 0.4 * power)
    SetTimeout(math.floor(wait), function()
        if lines[source] ~= line then return end
        if not ox:RemoveItem(source, baitName, 1) then reelIn(source) return end
        line.bite = GetGameTimer()
        TriggerClientEvent('fishing:client:bite', source)
    end)
    return true
end)

RegisterNetEvent('fishing:server:stop', function() reelIn(source) end)

---The player pressed E in time: how hard the fight will be.
lib.callback.register('fishing:server:hook', function(source)
    local line = lines[source]
    if not line or not line.bite or line.hooked or GetGameTimer() - line.bite > config.window + 1000 then reelIn(source) return false end
    line.hooked = GetGameTimer()
    return { fight = line.catch.fight, meters = line.meters, strength = line.rod.strength }
end)

---The fish is at the rail. Gives what the page shows.
lib.callback.register('fishing:server:land', function(source)
    local line = lines[source]
    reelIn(source)
    local player = getPlayer(source)
    -- Nobody reels in faster than 3 metres a second.
    if not player or not line or not line.hooked or GetGameTimer() - line.hooked < line.meters / 3.0 * 1000 - 300 then return false end
    local catch = line.catch
    if catch.junk then
        local got = ox:CanCarryItem(source, catch.junk, 1) and ox:AddItem(source, catch.junk, 1)
        return { junk = true, item = catch.junk, lost = not got }
    end

    local fish, kg = catch.fish, catch.kg
    local data = journal(player)
    local before = rank(data.count)
    local mine = data.log[fish.item] or { n = 0, best = 0 }
    local card = { item = fish.item, label = fish.label, kg = kg, price = worth(fish, kg), first = mine.n == 0, best = mine.n > 0 and kg > mine.best, sorted = fish.kg[1] ~= fish.kg[2] }
    data.count += 1
    data.log[fish.item] = { n = mine.n + 1, best = math.max(mine.best, kg) }
    player.Functions.SetMetaData('fishing', data)

    local old = records[fish.item]
    if card.sorted and (not old or kg > old.kg) then
        local info = player.PlayerData.charinfo
        records[fish.item] = { kg = kg, name = ('%s %s'):format(info.firstname, info.lastname) }
        SetResourceKvp('records', json.encode(records))
        card.record = old ~= nil
    end
    local now = rank(data.count)
    if now ~= before then card.rank = now[2] end

    if card.sorted then
        local weight = math.floor(math.min(kg, config.pocket) * 1000)
        card.lost = not (ox:CanCarryWeight(source, weight) and ox:AddItem(source, fish.item, 1, { kg = kg, weight = weight, description = ('%.1f kg'):format(kg) }))
    else
        card.lost = not (ox:CanCarryItem(source, fish.item, 1) and ox:AddItem(source, fish.item, 1))
    end
    return card
end)

for name in pairs(config.rods) do
    exports.qbx_core:CreateUseableItem(name, function(source)
        if getPlayer(source) then TriggerClientEvent('fishing:client:rod', source, name) end
    end)
end

-- The buyer

---Everything the player has that the buyer wants.
local function basket(source)
    local list, total = {}, 0
    for _, slot in pairs(ox:GetInventoryItems(source) or {}) do
        local fish = FISH[slot.name]
        if fish then
            local pay = worth(fish, slot.metadata and tonumber(slot.metadata.kg) or fish.kg[1]) * slot.count
            list[#list + 1] = { slot = slot, fish = fish, pay = pay }
            total += pay
        end
    end
    return list, total
end

local function atBuyer(source)
    local player, coords = getPlayer(source)
    return player and #(coords - config.buyer.coords) < 4.0 and player
end

lib.callback.register('fishing:server:offer', function(source)
    if not atBuyer(source) then return false end
    local list, total = basket(source)
    local kinds = {}
    for _, it in ipairs(list) do
        local kind = kinds[it.fish.item] or { item = it.fish.item, label = it.fish.label, count = 0, pay = 0 }
        kind.count += it.slot.count
        kind.pay += it.pay
        kinds[it.fish.item] = kind
    end
    local sorted = {}
    for _, kind in pairs(kinds) do sorted[#sorted + 1] = kind end
    table.sort(sorted, function(a, b) return a.pay > b.pay end)
    return { kinds = sorted, total = total, special = FISH[special()].label, times = config.buyer.special }
end)

---@param item? string one kind of fish, or all of them
lib.callback.register('fishing:server:sell', function(source, item)
    local player = atBuyer(source)
    if not player then return false end
    local paid = 0
    for _, it in ipairs((basket(source))) do
        if (not item or it.fish.item == item) and ox:RemoveItem(source, it.slot.name, it.slot.count, nil, it.slot.slot) then paid += it.pay end
    end
    if paid == 0 then return false end
    player.Functions.AddMoney('cash', paid, 'fish-sold')
    notify(source, ('$%d for the fish'):format(paid), 'success')
    return true
end)

-- The log

lib.callback.register('fishing:server:log', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return false end
    local data = journal(player)
    local now, after = rank(data.count)
    local fish, today = {}, special()
    for i, it in ipairs(config.fish) do
        local mine, record = data.log[it.item], records[it.item]
        local waters = {}
        for _, water in ipairs(config.waters) do
            if lib.table.contains(it.waters, water.id) then waters[#waters + 1] = water.label end
        end
        fish[i] = {
            item = it.item, label = mine and it.label, n = mine and mine.n or 0, best = mine and it.kg[1] ~= it.kg[2] and mine.best or nil,
            record = record, waters = waters, night = it.night, deep = it.deep, special = it.item == today,
        }
    end
    return {
        name = player.PlayerData.charinfo.firstname, count = data.count, rank = now[2], next = after and { after[2], after[1] - data.count },
        fish = fish, special = FISH[today].label, times = config.buyer.special,
    }
end)

-- Messages in bottles

local function treasure(player)
    return config.treasure.spots[journal(player).treasure or 0]
end

lib.callback.register('fishing:server:treasure', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    return player and treasure(player) or false
end)

exports.qbx_core:CreateUseableItem('bottle_message', function(source)
    local player = getPlayer(source)
    if not player then return end
    if treasure(player) then notify(source, 'Dig up the one you are looking for first', 'error') return end
    if not ox:RemoveItem(source, 'bottle_message', 1) then return end
    local data = journal(player)
    data.treasure = math.random(#config.treasure.spots)
    player.Functions.SetMetaData('fishing', data)
    TriggerClientEvent('fishing:client:treasure', source, config.treasure.spots[data.treasure], true)
end)

lib.callback.register('fishing:server:dig', function(source)
    local player, coords = getPlayer(source)
    local spot = player and treasure(player)
    if not spot or #(coords.xy - spot) > 4.0 then return false end
    local data = journal(player)
    data.treasure = nil
    player.Functions.SetMetaData('fishing', data)
    TriggerClientEvent('fishing:client:treasure', source, nil)
    local cash = math.random(config.treasure.cash[1], config.treasure.cash[2])
    player.Functions.AddMoney('cash', cash, 'buried-treasure')
    local item, count = config.treasure.items[math.random(#config.treasure.items)], math.random(config.treasure.count[1], config.treasure.count[2])
    local got = ox:CanCarryItem(source, item, count) and ox:AddItem(source, item, count)
    notify(source, got and ('A tin with $%d and something that shines. The pawn shop may want it'):format(cash) or ('A tin with $%d'):format(cash), 'success')
    return true
end)

AddEventHandler('playerDropped', function() lines[source] = nil end)
AddEventHandler('qbx_core:server:playerLoggedOut', reelIn)
