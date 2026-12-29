local config = require 'config.shared'
local work, crime = config.work, config.crime

local orders = {}  -- by player: the order they are working on
local runs = {}    -- by player: a delivery to fetch, or a buyer who waits
local lastSale = {} -- by character
local busy = {}    -- by player: something that takes time, { what, untilTime }
local press = { state = 'empty', sheets = 0 }

---@param source number
---@param text string
---@param kind? string
local function notify(source, text, kind)
    exports.qbx_core:Notify(source, text, kind or 'inform')
end

---@param source number
---@param coords vector3
---@param distance? number
local function isNear(source, coords, distance)
    local ped = GetPlayerPed(source)
    return ped ~= 0 and #(GetEntityCoords(ped) - coords) <= (distance or 2.5)
end

---Can this player do something with their hands?
---@param source number
local function getPlayer(source)
    local player = exports.qbx_core:GetPlayer(source)
    local data = player and player.PlayerData
    if not data or data.metadata.isdead or data.metadata.inlaststand or data.metadata.ishandcuffed then return end
    return player
end

local function isPolice(player)
    local job = player.PlayerData.job
    return job.type == 'leo' and job.onduty
end

local function done(player) return tonumber(player.PlayerData.metadata.misprint) or 0 end

local function knowsShelf(player)
    return done(player) >= config.trust or config.policeCanOpen and isPolice(player)
end

---Everything that takes time is started here and finished with `finish`, so that
---a changed game cannot be faster than the clock.
local function begin(source, what, milliseconds, data)
    busy[source] = { what = what, ready = GetGameTimer() + milliseconds - 750, data = data }
end

local function finish(source, what)
    local job = busy[source]
    busy[source] = nil
    if job and job.what == what and GetGameTimer() >= job.ready then return job end
end

---@param source number
---@param chance number
---@param text string
local function callPolice(source, chance, text)
    if math.random() < chance then
        TriggerEvent('police:server:policeAlert', text, nil, source)
    end
end

---What a player's game needs to know to show the right places.
local function view(source, player)
    local order, run = orders[source], runs[source]
    return {
        order = order and { label = order.type.label, step = order.type.steps[order.step], index = order.step, total = #order.type.steps },
        trusted = knowsShelf(player),
        run = run and { kind = run.kind, label = run.place.label, coords = run.place.coords },
    }
end

local function refresh(source)
    local player = exports.qbx_core:GetPlayer(source)
    if player then TriggerClientEvent('misprint:client:view', source, view(source, player)) end
end

local function pressView() return { state = press.state, sheets = press.sheets } end

lib.callback.register('misprint:server:view', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    if player then return view(source, player), pressView() end
end)

-- Honest work

lib.callback.register('misprint:server:takeOrder', function(source)
    local player = getPlayer(source)
    if not player or orders[source] or not isNear(source, work.desk) then return false end
    orders[source] = { type = work.orders[math.random(#work.orders)], step = 1, clean = true }
    refresh(source)
    notify(source, ('New order: %s'):format(orders[source].type.label))
    return true
end)

lib.callback.register('misprint:server:startStep', function(source)
    local order = getPlayer(source) and orders[source]
    if not order then return false end
    local name = order.type.steps[order.step]
    if not isNear(source, work.stations[name].coords) then return false end
    begin(source, 'step', work.stations[name].time)
    return true
end)

lib.callback.register('misprint:server:finishStep', function(source, clean)
    local player, order = getPlayer(source), orders[source]
    if not finish(source, 'step') or not player or not order then return false end
    if not isNear(source, work.stations[order.type.steps[order.step]].coords) then return false end
    order.clean = order.clean and clean == true
    order.step += 1
    if order.step > #order.type.steps then
        orders[source] = nil
        local pay = order.type.pay + (order.clean and work.tip or 0)
        player.Functions.AddMoney('cash', pay, 'misprint-order')
        local count = done(player) + 1
        player.Functions.SetMetaData('misprint', count)
        notify(source, order.clean and ('$%d, with a tip for good work'):format(pay) or ('$%d'):format(pay), 'success')
        if count == config.trust then
            -- The sign on the staff door is for him too.
            local text = 'You work hard. Give the shelf next to the staff door a push some time. Tell nobody. - Dave'
            notify(source, text)
            pcall(function() exports.sky_phone:SendServiceMessage(player.PlayerData.citizenid, 'Dave', text) end)
        end
    end
    refresh(source)
    return true
end)

lib.callback.register('misprint:server:dropOrder', function(source)
    if not orders[source] or not isNear(source, work.desk) then return false end
    orders[source] = nil
    refresh(source)
    return true
end)

-- The shelf and the back door. SARE keeps them the same for everybody.

local openUntil = {}

local function setDoor(door, open)
    SetWorldObjectVisible(door.object, not open)
    SetWorldObjectVisible(door.object .. ' open', open)
end

lib.callback.register('misprint:server:door', function(source, name)
    local door = config.doors[name]
    local player = door and getPlayer(source)
    if not player then return false end
    local inside = isNear(source, door.inside, 1.8)
    if not inside and not (isNear(source, door.outside, 2.0) and knowsShelf(player)) then return false end
    setDoor(door, true)
    local running = openUntil[name]
    openUntil[name] = GetGameTimer() + config.doorTime * 1000
    if running then return true end
    CreateThread(function()
        while true do
            Wait(500)
            if GetGameTimer() >= openUntil[name] then
                -- Not on top of somebody who stands in it.
                local free = true
                for _, id in ipairs(GetPlayers()) do
                    if isNear(tonumber(id), door.middle, 1.6) then free = false break end
                end
                if free then break end
            end
        end
        openUntil[name] = nil
        setDoor(door, false)
    end)
    return true
end)

-- Behind the shelf

---@return table? player who may do this here and now
local function crook(source, coords)
    local player = getPlayer(source)
    if not player or not isNear(source, coords) then return end
    if isPolice(player) then notify(source, 'You are on duty', 'error') return end
    if crime.minimumCops > 0 and exports.qbx_core:GetDutyCountType('leo') < crime.minimumCops then
        notify(source, 'It is too quiet in town for this', 'error')
        return
    end
    return player
end

lib.callback.register('misprint:server:orderSupplies', function(source)
    local player = crook(source, crime.computer)
    if not player then return false end
    if runs[source] then notify(source, 'Finish the last errand first', 'error') return false end
    if not player.Functions.RemoveMoney('cash', crime.supplies.price, 'misprint-supplies') then
        notify(source, ('It costs $%d in cash'):format(crime.supplies.price), 'error')
        return false
    end
    local place = crime.pickups[math.random(#crime.pickups)]
    runs[source] = { kind = 'pickup', place = place, ends = os.time() + crime.supplies.minutes * 60 }
    refresh(source)
    notify(source, ('A crate waits behind the bins at %s. You have %d minutes'):format(place.label, crime.supplies.minutes))
    return true
end)

lib.callback.register('misprint:server:findBuyer', function(source)
    local player = crook(source, crime.computer)
    if not player then return false end
    if runs[source] then notify(source, 'Finish the last errand first', 'error') return false end
    local wait = (lastSale[player.PlayerData.citizenid] or 0) + crime.saleCooldown * 60 - os.time()
    if wait > 0 then notify(source, ('Nobody answers. Try again in %d minutes'):format(math.ceil(wait / 60)), 'error') return false end
    if exports.ox_inventory:GetItemCount(source, 'fake_note') < 1 then notify(source, 'You have nothing to sell', 'error') return false end
    local place = crime.buyers[math.random(#crime.buyers)]
    runs[source] = { kind = 'sale', place = place, ends = os.time() + 20 * 60 }
    refresh(source)
    notify(source, ('A buyer waits at %s for 20 minutes'):format(place.label))
    return true
end)

lib.callback.register('misprint:server:startRun', function(source)
    local run = runs[source]
    if not run or not crook(source, run.place.coords) then return false end
    local time = run.kind == 'sale' and crime.saleTime or 5000
    begin(source, 'run', time)
    return time
end)

lib.callback.register('misprint:server:finishRun', function(source)
    local run = runs[source]
    if not finish(source, 'run') or not run then return false end
    local player = crook(source, run.place.coords)
    if not player then return false end
    if run.kind == 'pickup' then
        local inventory, supplies = exports.ox_inventory, crime.supplies
        if not inventory:CanCarryItem(source, 'note_paper', supplies.paper) or not inventory:CanCarryItem(source, 'note_ink', supplies.ink) then
            notify(source, 'You cannot carry the crate', 'error')
            return false
        end
        runs[source] = nil
        inventory:AddItem(source, 'note_paper', supplies.paper)
        inventory:AddItem(source, 'note_ink', supplies.ink)
        callPolice(source, crime.alert.pickup, 'Somebody is going through crates behind the bins')
    else
        local count = math.min(exports.ox_inventory:GetItemCount(source, 'fake_note'), crime.maxSale)
        if count < 1 or not exports.ox_inventory:RemoveItem(source, 'fake_note', count) then return false end
        runs[source] = nil
        lastSale[player.PlayerData.citizenid] = os.time()
        player.Functions.AddMoney('cash', count * crime.price, 'misprint-sale')
        notify(source, ('Sold %d notes for $%d'):format(count, count * crime.price), 'success')
        callPolice(source, crime.alert.sale, 'Suspicious deal: a bag of money changed hands')
    end
    refresh(source)
    return true
end)

CreateThread(function()
    while true do
        Wait(5000)
        for source, run in pairs(runs) do
            if os.time() > run.ends then
                runs[source] = nil
                notify(source, run.kind == 'sale' and 'The buyer has left' or 'Somebody else took the crate', 'error')
                refresh(source)
            end
        end
    end
end)

local function sharePress() TriggerClientEvent('misprint:client:press', -1, pressView()) end

lib.callback.register('misprint:server:runPress', function(source)
    if not crook(source, crime.press) then return false end
    if press.state ~= 'empty' then return false end
    local inventory = exports.ox_inventory
    local paper = math.min(inventory:GetItemCount(source, 'note_paper'), crime.supplies.paper)
    if paper < 1 or inventory:GetItemCount(source, 'note_ink') < 1 then
        notify(source, 'The press needs banknote paper and green ink', 'error')
        return false
    end
    press.state = 'loading' -- nobody else can load it now
    local ink = inventory:RemoveItem(source, 'note_ink', 1)
    if not ink or not inventory:RemoveItem(source, 'note_paper', paper) then
        if ink then inventory:AddItem(source, 'note_ink', 1) end
        press.state = 'empty'
        return false
    end
    press = { state = 'running', sheets = paper }
    sharePress()
    notify(source, ('The press runs. It takes %d seconds'):format(crime.printTime))
    SetTimeout(crime.printTime * 1000, function()
        press.state = 'ready'
        sharePress()
    end)
    return true
end)

lib.callback.register('misprint:server:emptyPress', function(source)
    if not crook(source, crime.pile) or press.state ~= 'ready' then return false end
    if not exports.ox_inventory:CanCarryItem(source, 'note_sheets', press.sheets) then
        notify(source, 'You cannot carry them all', 'error')
        return false
    end
    local sheets = press.sheets
    press = { state = 'empty', sheets = 0 }
    exports.ox_inventory:AddItem(source, 'note_sheets', sheets)
    sharePress()
    return true
end)

-- One pile of sheets at a time: from, to, where and how long.
local steps = {
    wash = { from = 'note_sheets', to = 'note_sheets_aged', coords = crime.washer, time = crime.washTime },
    cut = { from = 'note_sheets_aged', to = 'fake_note', coords = crime.table, time = crime.cutTime },
}

lib.callback.register('misprint:server:startPile', function(source, name)
    local step = steps[name]
    if not step or not crook(source, step.coords) then return false end
    if exports.ox_inventory:GetItemCount(source, step.from) < 1 then
        notify(source, name == 'wash' and 'You have no new sheets' or 'You have no aged sheets', 'error')
        return false
    end
    begin(source, name, step.time)
    return true
end)

lib.callback.register('misprint:server:finishPile', function(source, name, clean)
    local step = steps[name]
    if not step or not finish(source, name) or not crook(source, step.coords) then return false end
    local count = name == 'wash' and 1 or crime.notes[clean == true and 2 or 1]
    if not exports.ox_inventory:RemoveItem(source, step.from, 1) then return false end
    if not exports.ox_inventory:AddItem(source, step.to, count) then
        exports.ox_inventory:AddItem(source, step.from, 1)
        notify(source, 'Your pockets are full', 'error')
        return false
    end
    return exports.ox_inventory:GetItemCount(source, step.from) > 0
end)

local function forget(source)
    orders[source], runs[source], busy[source] = nil, nil, nil
end

AddEventHandler('playerDropped', function() forget(source) end)
AddEventHandler('qbx_core:server:playerLoggedOut', forget)
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    for _, door in pairs(config.doors) do setDoor(door, false) end
end)
