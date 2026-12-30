local config = require 'config.shared'
local work, crime = config.work, config.crime

local state = { trusted = false } -- what the server says about this player
local room = { press = 'empty', line = 'empty' }
local walls = {}   -- posters that hang somewhere, by number
local acting = false
local web = false  -- can this player see the web screens?
local waiting      -- what waits for the page's answer
local hanging      -- the poster in the player's hands: { slot }
local runBlip

---Moves the player's hands, until `rest` or for `ms` milliseconds.
local moving = false
local function move(clip, ms)
    moving = ms == nil
    TaskPlayAnim(cache.ped, 'sare', clip, 8.0, 8.0, ms or -1, ms and 0 or 1, 0.0, false, false, false)
end
local function rest() if moving then moving = false ClearPedTasks(cache.ped) end end

local buyer -- the person who waits at the meeting place, only in this player's game
local function buyerGone()
    local ped = buyer
    buyer = nil
    if ped then SetTimeout(4000, function() DeleteEntity(ped) end) end
end
local function buyerStands(run)
    local me = GetEntityCoords(cache.ped)
    if not buyer then
        local model = joaat(crime.buyerModel)
        lib.requestModel(model)
        buyer = CreatePed(4, model, run.coords.x, run.coords.y, run.coords.z, 0.0, false, false)
        FreezeEntityPosition(buyer, true)
        TaskPlayAnim(buyer, 'sare', 'armscrossed', 8.0, 8.0, -1, 1, 0.0, false, false, false)
    end
    -- Turns to whoever comes close.
    if #(me - run.coords) < 8.0 then SetEntityHeading(buyer, math.deg(math.atan(me.x - run.coords.x, -(me.y - run.coords.y)))) end
end

---Shows the errand on the map.
local function updateBlip()
    if runBlip then RemoveBlip(runBlip) runBlip = nil end
    local run = state.run
    if not run then return end
    runBlip = AddBlipForCoord(run.coords.x, run.coords.y, run.coords.z)
    SetBlipSprite(runBlip, 1)
    SetBlipColour(runBlip, 5)
    SetBlipRoute(runBlip, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(run.kind == 'sale' and 'Buyer' or 'Crate')
    EndTextCommandSetBlipName(runBlip)
end

RegisterNetEvent('misprint:client:view', function(new)
    state = new
    updateBlip()
end)
RegisterNetEvent('misprint:client:room', function(new) room = new end)
RegisterNetEvent('misprint:client:wall', function(id, poster) walls[id] = poster end)

-- The page

local function call(name, ...) return lib.callback.await('misprint:server:' .. name, false, ...) end

local function show(message)
    SendNUIMessage(message)
    SetNuiFocus(true, true)
end

local function hide()
    SetNuiFocus(false, false)
    SendNUIMessage({ ['do'] = 'close' })
end

---Answers the page, and runs `fn` with what it sent.
local function on(name, fn)
    RegisterNUICallback(name, function(data, answer)
        local ok, result = pcall(fn, data)
        answer(ok and result or false)
    end)
end

on('ready', function() web = true return true end)
on('close', function()
    rest()
    SetNuiFocus(false, false)
    if waiting then waiting:resolve(false) end
    return true
end)
on('answer', function(data)
    if waiting then waiting:resolve(data) end
    return true
end)

---One piece of work: the server's puzzle, the page, and what the server thinks of it.
---@param back? boolean is it behind the shelf?
---@return boolean done
local function play(name, back)
    local task = call('start', name)
    if not task then return false end
    local answer
    move(config.moves[name])
    if web then
        waiting = promise.new()
        show({ ['do'] = 'play', game = task.game, data = task.data, back = back })
        answer = Citizen.Await(waiting)
        waiting = nil
    elseif task.game == 'brief' then
        exports.qbx_core:Notify('This needs the web screens. Say yes when SARE asks to download them', 'error')
    else
        -- They said no to the web screens, so they get a plain skill check.
        local good = lib.skillCheck({ 'easy', 'easy', 'medium' }, { 'e' })
        local time = name == 'run' and crime.printTime * 1000 + 500 or 5000
        if lib.progressBar({ duration = time, label = 'Working', canCancel = true, disable = { move = true, car = true, combat = true } }) then
            answer = { blind = good == true }
        end
    end
    hide()
    rest()
    if not answer then TriggerServerEvent('misprint:server:stop') return false end
    local result = call('finish', name, answer)
    if not result then return false end
    if web then
        SendNUIMessage({ ['do'] = 'result', score = result.score, text = result.text, back = back })
    elseif result.text then
        exports.qbx_core:Notify(result.text, 'inform')
    end
    return true
end

---Runs work that the page asked for, after the page's own window has gone.
local function after(fn)
    hide()
    CreateThread(function()
        Wait(100)
        acting = true
        pcall(fn)
        acting = false
    end)
end

-- The counter

local function useDesk()
    local desk = call('desk')
    if not desk then return end
    if web then return show({ ['do'] = 'counter', data = desk }) end
    local options = {}
    if desk.order then
        options[1] = { title = 'Give up the order', description = desk.order.label, onSelect = function() call('dropOrder') end }
    else
        for i, order in ipairs(desk.board) do
            options[i] = { title = order.label, description = ('$%d'):format(order.pay), disabled = order.brief ~= nil, onSelect = function() call('takeOrder', i) end }
        end
    end
    lib.registerContext({ id = 'misprint_desk', title = 'Misprint', options = options })
    lib.showContext('misprint_desk')
end

on('take', function(data)
    if not call('takeOrder', data.choice) then return false end
    -- With a brief the first step is here at the counter.
    if state.order and state.order.step == 'design' then after(function() play('design') end) else hide() end
    return true
end)
on('design', function() after(function() play('design') end) return true end)
on('drop', function() return call('dropOrder') end)
on('save', function(data) return call('saveDrawing', data.slot, data.design) end)
on('print', function(data) return call('printOwn', data.design, data.copies) end)

-- Dave's computer and the buyer

local function useComputer()
    local data = call('computer')
    if not data then return end
    if web then move(config.moves.computer) return show({ ['do'] = 'computer', data = data }) end
    lib.registerContext({
        id = 'misprint_computer', title = 'Dave\'s computer', options = {
            { title = 'Order paper and ink', description = ('$%d in cash. You fetch the crate yourself'):format(data.price), disabled = data.run ~= nil, onSelect = function() call('orderSupplies') end },
            { title = 'Find a buyer', description = ('Up to %d notes at a time'):format(data.most), disabled = data.run ~= nil, onSelect = function() call('findBuyer') end },
        },
    })
    lib.showContext('misprint_computer')
end
on('supplies', function() return call('orderSupplies') end)
on('buyer', function() return call('findBuyer') end)

local function handOver()
    move('give', 1600)
    if buyer then TaskPlayAnim(buyer, 'sare', 'give', 8.0, 8.0, 1600, 0, 0.0, false, false, false) end
end

local function meetBuyer()
    local offer = call('meetBuyer')
    if not offer then return end
    if web then return show({ ['do'] = 'deal', data = offer }) end
    if lib.alertDialog({ header = 'The buyer', content = ('%s %d notes for $%d.'):format(offer.words, offer.count, offer.offer), centered = true, cancel = true }) == 'confirm' and call('sell') then handOver() end
end
on('more', function() return call('askMore') end)
on('sell', function()
    local sold = call('sell')
    if sold then handOver() end
    return sold
end)

-- Posters: in the hand, held up, and on walls

local open -- the poster on the screen: { slot } or { wall }

RegisterNetEvent('misprint:client:poster', function(design, slot)
    if not web then exports.qbx_core:Notify('This needs the web screens. Say yes when SARE asks to download them', 'error') return end
    Wait(300) -- the inventory closes first
    open = { slot = slot, design = design }
    show({ ['do'] = 'poster', design = design, buttons = { { 'hang', 'Hang it up' }, { 'show', 'Show it to people here' } } })
end)
RegisterNetEvent('misprint:client:shown', function(design) SendNUIMessage({ ['do'] = 'shown', design = design }) end)

on('poster', function(data)
    if not open then return false end
    if data.action == 'hang' then hanging = { slot = open.slot }
    elseif data.action == 'show' then
        TriggerServerEvent('misprint:server:showPoster', open.slot)
        SendNUIMessage({ ['do'] = 'shown', design = open.design })
    elseif data.action == 'down' then call('takeDown', open.wall) end
    return true
end)

---The wall in front of the player, the way the camera points: where a poster would
---hang, and which way it faces.
local function wallAhead()
    local from, rot = GetEntityCoords(cache.ped) + vec3(0.0, 0.0, 1.95), GetGameplayCamRot(2)
    local pitch, yaw = math.rad(rot.x), math.rad(rot.z)
    local way = vec3(-math.sin(yaw) * math.cos(pitch), math.cos(yaw) * math.cos(pitch), math.sin(pitch))
    local to = from + way * config.posters.reach
    local ray = StartShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, 1, cache.ped, 4)
    local ready, hit, at, side
    repeat
        ready, hit, at, side = GetShapeTestResult(ray)
        if ready == 1 then Wait(0) end
    until ready ~= 1
    if ready ~= 2 or not hit or hit == 0 then return end
    local flat = math.sqrt(side.x * side.x + side.y * side.y)
    if math.abs(side.z) > 0.3 or flat < 0.5 then return end
    local x, y = side.x / flat, side.y / flat
    if x * way.x + y * way.y > 0 then x, y = -x, -y end
    return vec3(at.x + x * 0.03, at.y + y * 0.03, at.z), vec3(x, y, 0.0)
end

---Shows where the poster goes, until E or Backspace.
local function hang()
    local slot = hanging.slot
    lib.showTextUI('Look at a wall   \n[E] Hang it here   \n[Backspace] Put it away')
    while hanging do
        Wait(0)
        local at, side = wallAhead()
        if at then
            local rx, ry = -side.y * 0.3, side.x * 0.3
            local a, b = vec3(at.x - rx, at.y - ry, at.z - 0.42), vec3(at.x + rx, at.y + ry, at.z + 0.42)
            DrawLine(a.x, a.y, a.z, b.x, b.y, a.z, 255, 79, 139, 255)
            DrawLine(b.x, b.y, a.z, b.x, b.y, b.z, 255, 79, 139, 255)
            DrawLine(b.x, b.y, b.z, a.x, a.y, b.z, 255, 79, 139, 255)
            DrawLine(a.x, a.y, b.z, a.x, a.y, a.z, 255, 79, 139, 255)
            if IsControlJustPressed(0, 38) and call('hang', slot, at, math.deg(math.atan(side.x, -side.y))) then hanging = nil move(config.moves.hang, 1200) end
        end
        if IsControlJustPressed(0, 177) or cache.vehicle or LocalPlayer.state.isDead then hanging = nil end
    end
    lib.hideTextUI()
end

---The poster on a wall the player stands in front of.
local function posterHere(coords)
    local best, distance = nil, 1.6
    for _, poster in pairs(walls) do
        local away = #(vec2(coords.x, coords.y) - vec2(poster.at.x, poster.at.y))
        if away < distance and math.abs(coords.z - poster.at.z) < 2.5 then best, distance = poster, away end
    end
    if not best then return end
    return {
        use = function()
            open = { wall = best.id }
            show({ ['do'] = 'poster', design = best.design, buttons = { { 'down', 'Take it down' } } })
        end,
    }, 'Look at the poster'
end

-- Behind the shelf

---The press takes three steps, one after the other. Whoever comes later goes on where it was.
local function usePress()
    if room.press == 'empty' and not play('ink', true) then return end
    Wait(900)
    if room.press == 'inked' and not play('plates', true) then return end
    Wait(900)
    if room.press == 'plated' then play('run', true) end
end

local function short(label, time, name, clip)
    move(clip)
    local done = lib.progressBar({ duration = time, label = label, useWhileDead = false, canCancel = true, disable = { move = true, car = true, combat = true } })
    rest()
    if done then call(name) end
end

local PRESS = { empty = 'Ink the press', inked = 'Set the plates', plated = 'Run the press', ready = 'Take the sheets at the end of the press first' }

-- Every place: where, what it says now (nothing: not in use), and what E does.
local places = {
    { coords = work.desk, faces = config.faces.desk, text = function() return 'Use the counter' end, use = useDesk },
    { coords = crime.computer, faces = config.faces.computer, text = function() return 'Use the computer' end, use = useComputer },
    { coords = crime.press, faces = config.faces.press, text = function() return PRESS[room.press] end, use = function() if room.press ~= 'ready' then usePress() end end },
    { coords = crime.pile, faces = config.faces.pile, text = function() return room.press == 'ready' and 'Take the printed sheets' or nil end, use = function() short('Stacking the sheets', 3000, 'emptyPress', config.moves.stack) end },
    { coords = crime.washer, faces = config.faces.washer, text = function() return 'Wash new sheets so they look used' end, use = function() play('wash', true) end },
    {
        coords = crime.line, faces = config.faces.line,
        text = function() return room.line == 'wet' and 'The sheets are drying' or room.line == 'dry' and 'Take the dry sheets' or 'Hang wet sheets on the line' end,
        use = function()
            if room.line == 'dry' then short('Taking them down', 3000, 'takeSheets', config.moves.hang) elseif room.line == 'empty' then short('Hanging the sheets', 5000, 'hangSheets', config.moves.hang) end
        end,
    },
    { coords = crime.table, faces = config.faces.table, text = function() return 'Cut dry sheets' end, use = function() play('cut', true) end },
    { coords = crime.uv, faces = config.faces.uv, text = function() return 'Sort loose notes under the lamp' end, use = function() play('sort', true) end },
}
for name, station in pairs(work.stations) do
    places[#places + 1] = {
        coords = station.coords, faces = config.faces[name],
        text = function() return state.order and state.order.step == name and station.label or nil end,
        use = function() play(name) end,
    }
end
for name, door in pairs(config.doors) do
    local function use() call('door', name) end
    -- Outside, only those who know about it see anything at all.
    places[#places + 1] = { coords = door.outside, text = function() return state.trusted and door.label or nil end, use = use }
    places[#places + 1] = { coords = door.inside, text = function() return door.label end, use = use }
end

---The place the player stands at, and what it says.
local function nearest(coords)
    local best, text, distance = nil, nil, config.reach
    for _, place in ipairs(places) do
        local away = #(coords - place.coords)
        if away < distance then
            local label = place.text()
            if label then best, text, distance = place, label, away end
        end
    end
    local run = state.run
    if run and #(coords - run.coords) < 2.0 then
        if run.kind == 'sale' then return { use = meetBuyer }, 'Talk to the buyer' end
        return { use = function() play('crate', true) end }, 'Open the crate'
    end
    if best then return best, text end
    return posterHere(coords)
end

---An arrow over the next place of the order, or the errand.
local function marker(coords)
    DrawMarker(2, coords.x, coords.y, coords.z + 2.1, 0.0, 0.0, 0.0, 180.0, 0.0, 0.0, 0.3, 0.3, 0.3, 255, 220, 0, 160, false, false, 2, true, nil, nil, false)
end

---Where the order goes on: the first step of one with a brief is at the counter.
local function orderPlace()
    local station = state.order and work.stations[state.order.step]
    return station and station.coords or work.desk
end

CreateThread(function()
    local blip = AddBlipForCoord(config.blip.coords.x, config.blip.coords.y, config.blip.coords.z)
    SetBlipSprite(blip, config.blip.sprite)
    SetBlipColour(blip, config.blip.colour)
    SetBlipScale(blip, 0.8)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(config.blip.label)
    EndTextCommandSetBlipName(blip)

    local shown
    while true do
        local wait = 1000
        local text
        if LocalPlayer.state.isLoggedIn then
            local coords = GetEntityCoords(cache.ped)
            local run = state.run
            local home = #(coords - work.desk) < 30.0
            if run and run.kind == 'sale' and #(coords - run.coords) < 40.0 then buyerStands(run)
            elseif not (run and run.kind == 'sale') then buyerGone() end
            if hanging then
                if shown then lib.hideTextUI() shown = nil end
                acting = true
                pcall(hang)
                hanging, acting = nil, false
            end
            local poster = not home and posterHere(coords)
            if home or poster or run and #(coords - run.coords) < 40.0 then
                wait = 0
                local target = home and (state.order and orderPlace() or not run and work.desk) or run and run.coords
                if target and #(coords - target) > 1.0 and (state.order or not home or #(coords - work.desk) < 9.0) then marker(target) end
                local place, label = nil, nil
                if not acting and not cache.vehicle and not IsNuiFocused() then place, label = nearest(coords) end
                text = label
                if place and IsControlJustPressed(0, 38) then
                    acting, text = true, nil
                    CreateThread(function()
                        if place.faces then SetEntityHeading(cache.ped, place.faces + 0.0) end
                        local ok, problem = pcall(place.use)
                        if not ok then print(problem) hide() rest() end
                        acting = false
                    end)
                end
            end
        end
        if text ~= shown then
            shown = text
            if text then lib.showTextUI(('[E] %s'):format(text)) else lib.hideTextUI() end
        end
        Wait(hanging and 0 or wait)
    end
end)

local function load()
    local view = call('view')
    if view then state = view updateBlip() end
    room = call('room') or room
    walls = {}
    for _, poster in ipairs(call('walls') or {}) do walls[poster.id] = poster end
end

AddStateBagChangeHandler('isLoggedIn', ('player:%s'):format(cache.serverId), function(_, _, loggedIn)
    if loggedIn then SetTimeout(1000, load) else state = { trusted = false } hanging = nil updateBlip() end
end)
-- Going on or off duty changes what the police know.
RegisterNetEvent('QBCore:Client:SetDuty', function() SetTimeout(500, load) end)
RegisterNetEvent('QBCore:Client:OnJobUpdate', function() SetTimeout(500, load) end)
CreateThread(function() if LocalPlayer.state.isLoggedIn then load() end end)
