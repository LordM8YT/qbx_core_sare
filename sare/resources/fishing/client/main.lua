local config = require 'config.shared'

local E, G, BACK = 38, 47, 177
local rod          -- the name of the rod in the player's hands
local web = false  -- can this player see the web page?
local bitten       -- when the fish bit, by the game's clock
local others = {}  -- players near by who fish: { ped, at }
local spot, spotBlip -- where the message in the bottle says to dig

local function call(name, ...) return lib.callback.await('fishing:server:' .. name, false, ...) end
local function notify(text, kind) exports.qbx_core:Notify(text, kind or 'inform') end

-- The page. Its small panel at the bottom takes no mouse; the log and the buyer do.

local shown
---@param mode? string what the panel shows, or nothing to take it away
local function panel(mode, data)
    if not web then
        local text = data and data.text
        if text ~= shown then
            shown = text
            if text then lib.showTextUI(text) else lib.hideTextUI() end
        end
        return
    end
    data = data or {}
    data['do'], data.mode = 'panel', mode
    SendNUIMessage(data)
end

local function window(name, data)
    SendNUIMessage({ ['do'] = name, data = data })
    SetNuiFocus(true, true)
end

RegisterNUICallback('ready', function(_, answer) web = true answer(true) end)
RegisterNUICallback('close', function(_, answer) SetNuiFocus(false, false) answer(true) end)
RegisterNUICallback('sell', function(data, answer)
    if call('sell', data.item) then answer(call('offer')) else answer(false) end
end)

-- The rod, the line and the float, drawn for everybody who fishes near by

local function toward(heading) -- 0 looks south, 90 east
    local h = math.rad(heading)
    return math.sin(h), -math.cos(h)
end

---@param at? vector3 the float
---@param bend number 0 to 1
local function drawRod(ped, at, bend)
    local feet = GetEntityCoords(ped)
    local fx, fy = toward(GetEntityHeading(ped))
    local rx, ry = -fy, fx
    local hand = vec3(feet.x + fx * 0.32 - rx * 0.16, feet.y + fy * 0.32 - ry * 0.16, feet.z + 1.0)
    local last = hand
    for i = 1, 6 do
        local t = i / 6
        local out, up = 1.7 * t + 0.35 * bend * t * t, 1.45 * t - 1.1 * bend * t * t
        local point = vec3(hand.x + fx * out, hand.y + fy * out, hand.z + up)
        local shade = i < 3 and 20 or 60
        for side = -1, 1 do
            local w = side * 0.012 * (1.2 - t)
            DrawLine(last.x + rx * w, last.y + ry * w, last.z, point.x + rx * w, point.y + ry * w, point.z, shade, shade, shade + 10, 255)
        end
        last = point
    end
    if not at then return end
    local sag = (1.0 - bend) * 0.9
    local from = last
    for i = 1, 8 do
        local t = i / 8
        local point = last + (at - last) * t - vec3(0.0, 0.0, sag * 4.0 * t * (1.0 - t))
        DrawLine(from.x, from.y, from.z, point.x, point.y, point.z, 235, 240, 245, 170)
        from = point
    end
    DrawMarker(28, at.x, at.y, at.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.13, 0.13, 0.13, 255, 92, 46, 255, false, false, 2, false, nil, nil, false)
end

---Up and down on the waves.
local function bob(at, more)
    local t = GetGameTimer() / 1000
    return vec3(at.x, at.y, 0.06 + math.sin(t * 2.1) * 0.05 - (more or 0.0) * (0.5 + 0.5 * math.sin(t * 17.0)))
end

CreateThread(function()
    while true do
        Wait(500)
        local near, me = {}, GetEntityCoords(cache.ped)
        for _, id in ipairs(GetActivePlayers()) do
            local server = GetPlayerServerId(id)
            local at = server ~= cache.serverId and Player(server).state.fishing
            local ped = at and GetPlayerPed(id) or 0
            if ped ~= 0 and #(GetEntityCoords(ped) - me) < 70.0 then near[#near + 1] = { ped = ped, at = at } end
        end
        if #near > 0 and #others == 0 then
            others = near
            CreateThread(function()
                while #others > 0 do
                    for _, it in ipairs(others) do
                        if DoesEntityExist(it.ped) then drawRod(it.ped, bob(it.at), 0.15) end
                    end
                    Wait(0)
                end
            end)
        end
        others = near
    end
end)

-- Fishing

---Is there open water here? The sea itself stops nothing, so the first thing below is
---the bottom, a boat or land.
local function isWater(x, y)
    local ray = StartShapeTestLosProbe(x, y, 9.0, x, y, -20.0, 1, cache.ped, 4)
    local ready, hit, at
    repeat
        ready, hit, at = GetShapeTestResult(ray)
        if ready == 1 then Wait(0) end
    until ready ~= 1
    return ready == 2 and (not hit or hit == 0 or at.z < -0.4)
end

---Bait the player has, from `from` on.
local function findBait(from)
    for i = 0, #config.baits - 1 do
        local index = (from - 1 + i) % #config.baits + 1
        local count = exports.ox_inventory:GetItemCount(config.baits[index].item)
        if count > 0 then return index, count end
    end
end

---Something that ends it: put away, in a car, knocked out.
local function over()
    return not rod or IsControlJustPressed(0, BACK) or cache.vehicle or LocalPlayer.state.isDead or not LocalPlayer.state.isLoggedIn
end

---Waits for the cast. Gives the place and the power, or nothing to stop.
local function aim(bait)
    local reach = config.rods[rod].cast
    local index, count = findBait(bait)
    local told
    while true do
        if over() then return end
        if not index then notify('You are out of bait. They sell it at the end of the pier', 'error') return end
        if IsControlJustPressed(0, G) then
            index, count = findBait(index % #config.baits + 1)
            told = nil
        end
        if told ~= index then
            told = index
            local it = config.baits[index]
            panel('ready', { item = it.item, bait = it.label, count = count, text = ('[E] Hold to cast  \n[G] Bait: %s (%d)  \n[Backspace] Put the rod away'):format(it.label, count) })
        end
        drawRod(cache.ped, nil, 0.0)
        if IsControlJustPressed(0, E) then
            local since, power = GetGameTimer(), 0.0
            local way = math.rad(GetGameplayCamRot(2).z)
            local x, y = -math.sin(way), math.cos(way)
            SetEntityHeading(cache.ped, math.deg(math.atan(x, -y)))
            local sent = 0
            while IsControlPressed(0, E) do
                if over() then return end
                -- Up in 1.1 seconds, and down again.
                power = 1.0 - math.abs((GetGameTimer() - since) / 1100 % 2.0 - 1.0)
                if GetGameTimer() - sent > 40 then sent = GetGameTimer() panel('cast', { power = power, text = ('Power: %d%%'):format(math.floor(power * 10) * 10) }) end
                drawRod(cache.ped, nil, -0.5 * power)
                Wait(0)
            end
            told = nil
            local me, far = GetEntityCoords(cache.ped), reach * (0.35 + 0.65 * power)
            local at = vec2(me.x + x * far, me.y + y * far)
            if isWater(at.x, at.y) then return index, at, power end
            notify('The line has to land in open water', 'error')
        end
        Wait(0)
    end
end

---The fight: hold E to reel in, let go when it runs. Gives true when it is landed,
---and why not when it is lost.
local function fight(it, at)
    if not web then
        local rounds = {}
        for i = 1, 2 + math.floor(it.fight * 4) do rounds[i] = it.fight > 0.6 and 'medium' or 'easy' end
        local ends = GetGameTimer() + it.meters / 3.0 * 1000
        lib.hideTextUI()
        shown = nil
        if not lib.skillCheck(rounds, { 'e' }) then return false, 'It got off the hook' end
        while GetGameTimer() < ends do drawRod(cache.ped, bob(at), 0.6) Wait(0) end
        return true
    end
    local me = GetEntityCoords(cache.ped)
    local far, most, hard = it.meters, it.meters + 22.0, it.fight
    local dx, dy = (at.x - me.x) / far, (at.y - me.y) / far
    local pull, slack = 0.35, 0.0
    local runs, change = false, GetGameTimer() + 1200
    local last, sent = GetGameTimer(), 0
    while true do
        Wait(0)
        if over() then return false end
        local now = GetGameTimer()
        local dt = math.min(0.1, (now - last) / 1000)
        last = now
        if now >= change then
            runs = not runs
            change = now + (runs and math.random(600, 1100) + hard * 500 or math.random(1500, 2800) - hard * 400)
        end
        if IsControlPressed(0, E) then
            far -= (runs and 0.3 or 2.8 - 0.5 * hard) * dt
            pull += (runs and 0.45 + 0.6 * hard or 0.12 + 0.16 * hard) / it.strength * dt
        else
            far += (runs and 0.4 + 0.7 * hard or 0.1) * dt
            pull -= (runs and 0.2 or 0.55) * dt
        end
        pull = math.max(0.0, pull)
        slack = pull < 0.03 and slack + dt or 0.0
        if pull >= 1.0 then return false, 'The line snapped' end
        if slack > 2.5 then return false, 'The line went slack and it got off the hook' end
        if far > most then return false, 'It took all your line' end
        if far <= 1.0 then return true end
        local wobble = runs and math.sin(now / 90) * 0.5 or 0.0
        drawRod(cache.ped, bob(vec2(me.x + dx * far - dy * wobble, me.y + dy * far + dx * wobble), runs and 0.25 or 0.0), 0.3 + 0.7 * pull)
        if now - sent > 45 then
            sent = now
            panel('fight', { pull = pull, far = far, most = most, runs = runs })
        end
    end
end

local function showCatch(card)
    if card.junk then
        notify(card.item == 'bottle_message' and 'A bottle with a paper in it. Use it to read what it says' or 'An old boot. Somebody misses it')
    elseif web then
        SendNUIMessage({ ['do'] = 'catch', data = card })
    else
        notify(('%s, %.1f kg. Worth $%d'):format(card.label, card.kg, card.price), 'success')
    end
    if card.lost then notify('You cannot carry it, so it went back in the sea', 'error') end
    if card.rank then notify(('You are a %s now. They bite faster and grow bigger'):format(card.rank), 'success') end
end

---One line out and in. Gives false when the player is done.
local function round(state)
    local index, at, power = aim(state.bait)
    if not index then return false end
    state.bait = index
    bitten = nil
    if not call('cast', rod, config.baits[index].item, at, power, GetClockHours() >= 20 or GetClockHours() < 6) then return false end

    panel('wait', { text = 'Wait for a bite  \n[Backspace] Reel in' })
    while not bitten do
        Wait(0)
        if over() then return false end
        if IsControlJustPressed(0, E) then
            TriggerServerEvent('fishing:server:stop')
            notify('Too early. Wait until the float goes under')
            return true
        end
        drawRod(cache.ped, bob(at), 0.1)
    end

    panel('bite', { text = '[E] Now!' })
    local hooked = false
    while GetGameTimer() - bitten < config.window do
        Wait(0)
        if over() then return false end
        if IsControlJustPressed(0, E) then hooked = true break end
        drawRod(cache.ped, bob(at, 0.35), 0.45)
    end
    local it = hooked and call('hook')
    if not it then
        TriggerServerEvent('fishing:server:stop')
        notify('It took the bait and left', 'error')
        return true
    end

    local won, why = fight(it, at)
    if not won then
        TriggerServerEvent('fishing:server:stop')
        if why then notify(why, 'error') end
        return why ~= nil
    end
    local card = call('land')
    if card then showCatch(card) end
    return true
end

RegisterNetEvent('fishing:client:bite', function() bitten = GetGameTimer() end)

RegisterNetEvent('fishing:client:rod', function(name)
    if rod then rod = nil return end -- using it again puts it away
    if cache.vehicle or IsPedSwimming(cache.ped) then return end
    rod = name
    Wait(300) -- the inventory closes first
    FreezeEntityPosition(cache.ped, true)
    TaskPlayAnim(cache.ped, 'sare', 'operate', 8.0, 8.0, -1, 1, 0.0, false, false, false)
    local state = { bait = 1 }
    local ok, more
    repeat
        ok, more = pcall(round, state)
        if not ok then print(more) end
        Wait(0)
    until not ok or not more or not rod
    rod = nil
    TriggerServerEvent('fishing:server:stop')
    panel()
    ClearPedTasks(cache.ped)
    FreezeEntityPosition(cache.ped, false)
end)

-- The log and the buyer

local function openLog()
    local data = call('log')
    if not data then return end
    if web then return window('log', data) end
    local options = {}
    for i, fish in ipairs(data.fish) do
        options[i] = { title = fish.label or '???', description = fish.label and ('Caught %d%s'):format(fish.n, fish.best and (', best %.1f kg'):format(fish.best) or '') or table.concat(fish.waters, ', ') }
    end
    lib.registerContext({ id = 'fishing_log', title = ('%s, %d fish'):format(data.rank, data.count), options = options })
    lib.showContext('fishing_log')
end
RegisterCommand('fishlog', openLog, false)
TriggerEvent('chat:addSuggestion', '/fishlog', 'What you have caught, and what is left to find')

local function openBuyer()
    local data = call('offer')
    if not data then return end
    if web then return window('buyer', data) end
    local options = { {
        title = ('Sell everything for $%d'):format(data.total),
        disabled = data.total == 0,
        onSelect = function()
            if call('sell') then openBuyer() end
        end,
    } }
    for _, kind in ipairs(data.kinds) do
        options[#options + 1] = {
            title = ('%d x %s'):format(kind.count, kind.label),
            description = ('$%d'):format(kind.pay),
            onSelect = function()
                if call('sell', kind.item) then openBuyer() end
            end,
        }
    end
    lib.registerContext({ id = 'fishing_buyer', title = 'The Gilded Gull', options = options })
    lib.showContext('fishing_buyer')
end

local function blip(it, route)
    local new = AddBlipForCoord(it.coords.x, it.coords.y, it.coords.z)
    SetBlipSprite(new, it.sprite)
    SetBlipColour(new, it.colour)
    SetBlipScale(new, 0.8)
    SetBlipAsShortRange(new, not route)
    if route then SetBlipRoute(new, true) end
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(it.label)
    EndTextCommandSetBlipName(new)
    return new
end

local function setTreasure(at)
    if spotBlip then RemoveBlip(spotBlip) spotBlip = nil end
    spot = at or nil
    if spot then spotBlip = blip({ coords = vec3(spot.x, spot.y, 3.0), sprite = 587, colour = 46, label = 'The cross on the paper' }, true) end
end
RegisterNetEvent('fishing:client:treasure', function(at, new)
    setTreasure(at)
    if new then notify('A drawing of Palm Shore with a cross on it. Your map shows where') end
end)

local function dig()
    TaskPlayAnim(cache.ped, 'sare', 'kneel', 8.0, 8.0, -1, 1, 0.0, false, false, false)
    local done = lib.progressBar({ duration = config.treasure.time, label = 'Digging', canCancel = true, disable = { move = true, car = true, combat = true } })
    ClearPedTasks(cache.ped)
    if done then call('dig') end
end

CreateThread(function()
    for _, it in ipairs(config.blips) do blip(it) end
    local man
    local text
    while true do
        local wait, new, use = 800, nil, nil
        if LocalPlayer.state.isLoggedIn and not rod then
            local me = GetEntityCoords(cache.ped)
            local buyer = #(me - config.buyer.coords)
            if buyer < 60.0 and not man then
                local model = joaat(config.buyer.model)
                lib.requestModel(model)
                local fx, fy = toward(config.buyer.faces)
                -- Behind the place where the player stands.
                man = CreatePed(4, model, config.buyer.coords.x - fx, config.buyer.coords.y - fy, config.buyer.coords.z, config.buyer.faces + 0.0, false, false)
                FreezeEntityPosition(man, true)
            elseif buyer > 80.0 and man then
                DeleteEntity(man)
                man = nil
            end
            if buyer < 12.0 or #(me - config.log) < 8.0 or spot and #(me.xy - spot) < 60.0 then
                wait = 0
                if buyer < 1.8 then new, use = '[E] Sell fish', openBuyer
                elseif #(me - config.log) < 1.6 then new, use = '[E] Look at the fishing log', openLog
                elseif spot then
                    DrawMarker(1, spot.x, spot.y, me.z - 0.3, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.4, 1.4, 0.5, 255, 190, 60, 140, false, false, 2, false, nil, nil, false)
                    if #(me.xy - spot) < 2.0 then new, use = '[E] Dig', dig end
                end
                if cache.vehicle or IsNuiFocused() or lib.progressActive() then new, use = nil, nil end
            end
        end
        if new ~= text then
            text = new
            if text then lib.showTextUI(text) else lib.hideTextUI() end
        end
        if use and IsControlJustPressed(0, E) then
            lib.hideTextUI()
            text = nil
            use()
        end
        Wait(wait)
    end
end)

local function load() setTreasure(call('treasure')) end
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function() SetTimeout(1500, load) end)
RegisterNetEvent('QBCore:Client:OnPlayerUnload', function() rod = nil setTreasure() end)
CreateThread(function() if LocalPlayer.state.isLoggedIn then load() end end)
AddEventHandler('onResourceStop', function(name) if name == GetCurrentResourceName() and rod then lib.hideTextUI() end end)
