local config = require 'config.shared'
local work, crime = config.work, config.crime

local state = { trusted = false } -- what the server says about this player
local press = { state = 'empty', sheets = 0 }
local acting = false
local runBlip

---@param label string
---@param time integer
local function progress(label, time)
    return lib.progressBar({
        duration = time,
        label = label,
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
    })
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
RegisterNetEvent('misprint:client:press', function(new) press = new end)

local function doStep()
    local station = work.stations[state.order.step]
    if not lib.callback.await('misprint:server:startStep', false) then return end
    local clean = not station.skill or lib.skillCheck(station.skill, { 'e' })
    if not clean then exports.qbx_core:Notify('A bit crooked. They will not notice', 'error') end
    if progress(station.doing, station.time) then
        lib.callback.await('misprint:server:finishStep', false, clean)
    end
end

local function doPile(name, label, time)
    local more = true
    while more do
        if not lib.callback.await('misprint:server:startPile', false, name) then return end
        local clean = name ~= 'cut' or lib.skillCheck({ 'easy', 'medium' }, { 'e' })
        if not progress(label, time) then return end
        more = lib.callback.await('misprint:server:finishPile', false, name, clean)
    end
end

local function useComputer()
    lib.registerContext({
        id = 'misprint_computer',
        title = 'Dave\'s computer',
        options = {
            {
                title = 'Order paper and ink',
                description = ('$%d in cash. You fetch the crate yourself'):format(crime.supplies.price),
                disabled = state.run ~= nil,
                onSelect = function() lib.callback.await('misprint:server:orderSupplies', false) end,
            },
            {
                title = 'Find a buyer',
                description = ('$%d for each fake $100 note, up to %d at a time'):format(crime.price, crime.maxSale),
                disabled = state.run ~= nil,
                onSelect = function() lib.callback.await('misprint:server:findBuyer', false) end,
            },
        },
    })
    lib.showContext('misprint_computer')
end

-- Every place: where, what it says now (nothing: not in use), and what E does.
local places = {
    {
        coords = work.desk,
        text = function() return state.order and 'Give up the order' or 'Take an order' end,
        use = function()
            if not state.order then return lib.callback.await('misprint:server:takeOrder', false) end
            if lib.alertDialog({ header = 'Misprint', content = 'Give up this order? You get no pay for it.', centered = true, cancel = true }) == 'confirm' then
                lib.callback.await('misprint:server:dropOrder', false)
            end
        end,
    },
    { coords = crime.computer, text = function() return 'Use the computer' end, use = useComputer },
    {
        coords = crime.press,
        text = function()
            if press.state == 'running' then return 'The press is running' end
            return press.state == 'ready' and 'Take the sheets at the end of the press first' or 'Load the press'
        end,
        use = function() if press.state == 'empty' then lib.callback.await('misprint:server:runPress', false) end end,
    },
    {
        coords = crime.pile,
        text = function() return press.state == 'ready' and 'Take the printed sheets' or nil end,
        use = function() lib.callback.await('misprint:server:emptyPress', false) end,
    },
    { coords = crime.washer, text = function() return 'Wash new sheets so they look used' end, use = function() doPile('wash', 'Washing money', crime.washTime) end },
    { coords = crime.table, text = function() return 'Cut and count the notes' end, use = function() doPile('cut', 'Cutting notes', crime.cutTime) end },
}
for name, station in pairs(work.stations) do
    places[#places + 1] = {
        coords = station.coords,
        text = function() return state.order and state.order.step == name and station.label or nil end,
        use = doStep,
    }
end
for name, door in pairs(config.doors) do
    local function open() lib.callback.await('misprint:server:door', false, name) end
    -- Outside, only those who know about it see anything at all.
    places[#places + 1] = { coords = door.outside, text = function() return state.trusted and door.label or nil end, use = open }
    places[#places + 1] = { coords = door.inside, text = function() return door.label end, use = open }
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
        return {
            use = function()
                local time = lib.callback.await('misprint:server:startRun', false)
                if time and progress(run.kind == 'sale' and 'Counting the money' or 'Opening the crate', time) then
                    lib.callback.await('misprint:server:finishRun', false)
                end
            end,
        }, run.kind == 'sale' and 'Sell the notes' or 'Take the crate'
    end
    return best, text
end

---An arrow over the next place of the order, or the errand.
local function marker(coords)
    DrawMarker(2, coords.x, coords.y, coords.z + 2.1, 0.0, 0.0, 0.0, 180.0, 0.0, 0.0, 0.3, 0.3, 0.3, 255, 220, 0, 160, false, false, 2, true, nil, nil, false)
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
            if home or run and #(coords - run.coords) < 40.0 then
                wait = 0
                local target = home and (state.order and work.stations[state.order.step].coords or not run and work.desk) or run and run.coords
                if target and #(coords - target) > 1.0 and (state.order or not home or #(coords - work.desk) < 9.0) then marker(target) end
                local place, label = nil, nil
                if not acting and not cache.vehicle then place, label = nearest(coords) end
                text = label
                if place and IsControlJustPressed(0, 38) then
                    acting, text = true, nil
                    CreateThread(function()
                        pcall(place.use)
                        acting = false
                    end)
                end
            end
        end
        if text ~= shown then
            shown = text
            if text then lib.showTextUI(('[E] %s'):format(text)) else lib.hideTextUI() end
        end
        Wait(wait)
    end
end)

local function load()
    local view, machine = lib.callback.await('misprint:server:view', false)
    if view then state, press = view, machine updateBlip() end
end

AddStateBagChangeHandler('isLoggedIn', ('player:%s'):format(cache.serverId), function(_, _, loggedIn)
    if loggedIn then SetTimeout(1000, load) else state = { trusted = false } updateBlip() end
end)
-- Going on or off duty changes what the police know.
RegisterNetEvent('QBCore:Client:SetDuty', function() SetTimeout(500, load) end)
RegisterNetEvent('QBCore:Client:OnJobUpdate', function() SetTimeout(500, load) end)
CreateThread(function() if LocalPlayer.state.isLoggedIn then load() end end)
