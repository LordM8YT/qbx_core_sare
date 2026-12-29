-- Behind the shelf: ink, plates, press, wash, line, knife and lamp, and then a buyer.
-- Every step leaves its mark on how good the notes are, and that decides the price
-- and how often somebody calls the police.
local config = require 'config.shared'
local base = require 'server.base'
local crime = config.crime
local inventory = exports.ox_inventory

local runs = {}     -- by player: a delivery to fetch, or a buyer who waits
local deals = {}    -- by player: what the buyer says
local lastSale = {} -- by character
-- One press and one line, shared by everybody. `user` works at the press now.
local press = { state = 'empty', sheets = 0, scores = {} }
local line = { state = 'empty', sheets = 0 }

---@return table? player who may do this here and now
local function crook(source, coords)
    local player = base.getPlayer(source)
    if not player or not base.isNear(source, coords) then return end
    if base.isPolice(player) then base.notify(source, 'You are on duty', 'error') return end
    if crime.minimumCops > 0 and exports.qbx_core:GetDutyCountType('leo') < crime.minimumCops then
        base.notify(source, 'It is too quiet in town for this', 'error')
        return
    end
    return player
end

local function room()
    return { press = press.state, sheets = press.sheets, line = line.state, hanging = line.sheets, dry = line.ready and math.max(0, line.ready - os.time()) }
end
local function share() TriggerClientEvent('misprint:client:room', -1, room()) end
lib.callback.register('misprint:server:room', room)

base.views[#base.views + 1] = function(view, source)
    local run = runs[source]
    if run then view.run = { kind = run.kind, label = run.place.label, coords = run.place.coords } end
end

local function quality(item) return base.number(item.metadata and item.metadata.quality, 0, 100) or 60 end

local function grade(value)
    for _, step in ipairs(crime.grades) do
        if value >= step.from then return step end
    end
end

---The first pile of `name` the player has.
local function pile(source, name)
    for _, item in pairs(inventory:Search(source, 'slots', name) or {}) do
        if item.count > 0 then return item end
    end
end

local function sheetData(value)
    return { quality = value, description = value >= 85 and 'Sharp as the real thing.' or value >= 60 and 'You have to know what to look for.' or 'Smudged, crooked and a bit too green.' }
end

---Swaps a pile for the next kind of thing. Gives it back when there is no room.
local function swap(source, item, count, to, amount, data)
    if not inventory:RemoveItem(source, item.name, count, nil, item.slot) then return false end
    if inventory:AddItem(source, to, amount, data) then return true end
    inventory:AddItem(source, item.name, count, item.metadata)
    base.notify(source, 'You have no room for that', 'error')
    return false
end

-- Dave's computer

lib.callback.register('misprint:server:computer', function(source)
    local player = base.getPlayer(source)
    if not player or not base.isNear(source, crime.computer) then return false end
    local stock = {}
    for _, name in ipairs({ 'note_paper', 'note_ink', 'note_sheets', 'note_sheets_aged', 'note_sheets_dry', 'note_loose' }) do
        stock[name] = inventory:GetItemCount(source, name)
    end
    local notes = {}
    for i, step in ipairs(crime.grades) do notes[i] = { name = step.name, price = step.price, count = 0 } end
    for _, item in pairs(inventory:Search(source, 'slots', 'fake_note') or {}) do
        for i, step in ipairs(crime.grades) do
            if grade(quality(item)) == step then notes[i].count += item.count end
        end
    end
    local wait = (lastSale[player.PlayerData.citizenid] or 0) + crime.saleCooldown * 60 - os.time()
    local run = runs[source]
    return {
        room = room(), stock = stock, notes = notes, price = crime.supplies.price, most = crime.maxSale, minutes = crime.supplies.minutes,
        wait = math.max(0, math.ceil(wait / 60)), run = run and { kind = run.kind, label = run.place.label, left = math.max(0, math.ceil((run.ends - os.time()) / 60)) },
        cash = player.PlayerData.money.cash,
    }
end)

lib.callback.register('misprint:server:orderSupplies', function(source)
    local player = crook(source, crime.computer)
    if not player then return false end
    if runs[source] then base.notify(source, 'Finish the last errand first', 'error') return false end
    if not player.Functions.RemoveMoney('cash', crime.supplies.price, 'misprint-supplies') then
        base.notify(source, ('It costs $%d in cash'):format(crime.supplies.price), 'error')
        return false
    end
    local place = crime.pickups[math.random(#crime.pickups)]
    runs[source] = { kind = 'pickup', place = place, ends = os.time() + crime.supplies.minutes * 60 }
    base.refresh(source)
    base.notify(source, ('A crate waits behind the bins at %s. You have %d minutes'):format(place.label, crime.supplies.minutes))
    return true
end)

lib.callback.register('misprint:server:findBuyer', function(source)
    local player = crook(source, crime.computer)
    if not player then return false end
    if runs[source] then base.notify(source, 'Finish the last errand first', 'error') return false end
    local wait = (lastSale[player.PlayerData.citizenid] or 0) + crime.saleCooldown * 60 - os.time()
    if wait > 0 then base.notify(source, ('Nobody answers. Try again in %d minutes'):format(math.ceil(wait / 60)), 'error') return false end
    if inventory:GetItemCount(source, 'fake_note') < 1 then base.notify(source, 'You have nothing to sell', 'error') return false end
    local place = crime.buyers[math.random(#crime.buyers)]
    runs[source] = { kind = 'sale', place = place, ends = os.time() + 20 * 60 }
    base.refresh(source)
    base.notify(source, ('A buyer waits at %s for 20 minutes'):format(place.label))
    return true
end)

-- The crate: open it with a crowbar

local function atRun(source, kind)
    local run = runs[source]
    if run and run.kind == kind then return crook(source, run.place.coords), run end
end

base.task('crate', {
    game = 'crate', least = 1500,
    start = function(source) return atRun(source, 'pickup') and { nails = 5 } end,
    finish = function(source, answer)
        if not atRun(source, 'pickup') then return end
        local supplies = crime.supplies
        if not inventory:CanCarryItem(source, 'note_paper', supplies.paper) or not inventory:CanCarryItem(source, 'note_ink', supplies.ink) then
            base.notify(source, 'You cannot carry the crate', 'error')
            return
        end
        runs[source] = nil
        inventory:AddItem(source, 'note_paper', supplies.paper)
        inventory:AddItem(source, 'note_ink', supplies.ink)
        -- Noise is what people hear.
        local noise = base.blind(answer) and 2 or base.number(answer.slips, 0, 9) or 9
        base.callPolice(source, math.min(1, crime.alert.pickup * (0.5 + noise * 0.4)), 'Somebody is breaking open crates behind the bins')
        base.refresh(source)
        return math.max(0, 100 - noise * 20), noise > 2 and 'That was loud' or 'Quiet as a mouse'
    end,
})

-- The press: ink, plates, run

---A step at the press, for one player at a time.
local function pressTask(name, game, least, from, make, finish)
    base.task(name, {
        game = game, least = least,
        start = function(source)
            if not crook(source, crime.press) then return end
            if press.user and press.user ~= source then base.notify(source, 'Somebody else is at the press') return end
            if press.state ~= from then return end
            local puzzle = make(source)
            if not puzzle then return end
            press.user = source
            return puzzle
        end,
        finish = function(source, answer, puzzle)
            if press.user ~= source or press.state ~= from or not crook(source, crime.press) then return end
            local score, text = finish(source, answer, puzzle)
            press.user = nil
            if score then share() end
            return score, text
        end,
        stop = function(source)
            if press.user == source then press.user = nil end
        end,
    })
end

local function mixed(c, y, k)
    c, y, k = c / 100, y / 100, k / 100
    return (1 - c) * (1 - k) * 255, (1 - 0.18 * c - 0.05 * y) * (1 - k) * 255, (1 - y) * (1 - 0.25 * c) * (1 - k) * 255
end

pressTask('ink', 'ink', 2500, 'empty', function(source)
    if inventory:GetItemCount(source, 'note_paper') < 1 or inventory:GetItemCount(source, 'note_ink') < 1 then
        base.notify(source, 'The press needs banknote paper and ink', 'error')
        return
    end
    return { target = { math.random(45, 85), math.random(35, 75), math.random(20, 60) } }
end, function(source, answer, puzzle)
    local score = base.blind(answer)
    if not score then
        local mix = type(answer.mix) == 'table' and answer.mix or {}
        local c, y, k = base.number(mix[1], 0, 100), base.number(mix[2], 0, 100), base.number(mix[3], 0, 100)
        if not c or not y or not k then return end
        local r1, g1, b1 = mixed(c, y, k)
        local r2, g2, b2 = mixed(table.unpack(puzzle.target))
        score = math.max(0, 100 - 1.6 * math.max(0, math.sqrt((r1 - r2) ^ 2 + (g1 - g2) ^ 2 + (b1 - b2) ^ 2) - 5))
    end
    local paper = math.min(inventory:GetItemCount(source, 'note_paper'), crime.supplies.paper)
    if paper < 1 or not inventory:RemoveItem(source, 'note_ink', 1) then return end
    if not inventory:RemoveItem(source, 'note_paper', paper) then inventory:AddItem(source, 'note_ink', 1) return end
    press.state, press.sheets, press.scores = 'inked', paper, { score }
    return score, score >= 85 and 'That is the green' or score >= 50 and 'Close enough in the dark' or 'That is not the green'
end)

pressTask('plates', 'register', 1500, 'inked', function() return { note = true, at = base.crooked(2) } end, function(_, answer)
    local score = base.blind(answer) or base.registerScore(answer, 2)
    press.scores[2] = score
    press.state = 'plated'
    return score
end)

pressTask('run', 'press', crime.printTime * 1000, 'plated', function()
    return { seconds = crime.printTime, sheets = press.sheets, jams = { math.random(5, 11), math.random(15, crime.printTime - 6) } }
end, function(_, answer)
    local good = base.blind(answer) or (base.number(answer.good, 0, 1) or 0) * 110
    press.scores[3] = math.min(100, good)
    press.quality = math.floor(press.scores[1] * 0.3 + press.scores[2] * 0.35 + press.scores[3] * 0.35 + 0.5)
    press.state = 'ready'
    return press.scores[3], ('%d piles at the end of the press'):format(press.sheets)
end)

lib.callback.register('misprint:server:emptyPress', function(source)
    if not crook(source, crime.pile) or press.state ~= 'ready' then return false end
    if not inventory:CanCarryItem(source, 'note_sheets', press.sheets) then
        base.notify(source, 'You cannot carry them all', 'error')
        return false
    end
    local sheets, value = press.sheets, press.quality
    press = { state = 'empty', sheets = 0, scores = {} }
    inventory:AddItem(source, 'note_sheets', sheets, sheetData(value))
    share()
    return true
end)

-- The washing machine: used, not worn out

base.task('wash', {
    game = 'wash', least = 3000,
    start = function(source)
        if not crook(source, crime.washer) then return end
        if not pile(source, 'note_sheets') then base.notify(source, 'You have no new sheets', 'error') return end
        return { speed = math.random(85, 125) / 100, at = math.random(58, 76) }
    end,
    finish = function(source, answer, puzzle)
        local item = crook(source, crime.washer) and pile(source, 'note_sheets')
        if not item then return end
        local score = base.blind(answer)
        local wear = base.number(answer.wear, 0, 120)
        if not score then
            if not wear then return end
            score = math.max(0, 100 - 5 * math.max(0, math.abs(wear - puzzle.at) - 3))
        end
        local value = math.floor(quality(item) * 0.75 + score * 0.25 + 0.5)
        if not swap(source, item, item.count, 'note_sheets_aged', item.count, sheetData(value)) then return end
        return score, score >= 85 and 'As if they had been in ten thousand pockets' or wear and wear < puzzle.at and 'They still look new' or 'A bit too worn'
    end,
})

-- The line

lib.callback.register('misprint:server:hangSheets', function(source)
    if not crook(source, crime.line) or line.state ~= 'empty' then return false end
    local item = pile(source, 'note_sheets_aged')
    if not item then base.notify(source, 'You have no wet sheets', 'error') return false end
    if not inventory:RemoveItem(source, 'note_sheets_aged', item.count, nil, item.slot) then return false end
    line = { state = 'wet', sheets = item.count, quality = quality(item), ready = os.time() + crime.dryTime }
    share()
    SetTimeout(crime.dryTime * 1000, function() line.state = 'dry' line.ready = nil share() end)
    return true
end)

lib.callback.register('misprint:server:takeSheets', function(source)
    if not crook(source, crime.line) or line.state ~= 'dry' then return false end
    if not inventory:CanCarryItem(source, 'note_sheets_dry', line.sheets) then base.notify(source, 'You cannot carry them all', 'error') return false end
    local old = line
    line = { state = 'empty', sheets = 0 }
    inventory:AddItem(source, 'note_sheets_dry', old.sheets, sheetData(old.quality))
    share()
    return true
end)

-- The knife

base.task('cut', {
    game = 'cut', least = 2500,
    start = function(source)
        if not crook(source, crime.table) then return end
        if not pile(source, 'note_sheets_dry') then base.notify(source, 'You have no dry sheets', 'error') return end
        return { note = true, lines = 4 }
    end,
    finish = function(source, answer, puzzle)
        local item = crook(source, crime.table) and pile(source, 'note_sheets_dry')
        if not item then return end
        local score = base.blind(answer) or base.cutScore(answer, puzzle.lines)
        local value = math.floor(quality(item) * 0.75 + score * 0.25 + 0.5)
        if not swap(source, item, item.count, 'note_loose', item.count, sheetData(value)) then return end
        return score
    end,
})

-- The lamp: find the bad ones

local FAULTS = { 'strip', 'serial', 'face', 'slip', 'number' }

base.task('sort', {
    game = 'sort', least = 3000,
    start = function(source)
        if not crook(source, crime.uv) then return end
        local item = pile(source, 'note_loose')
        if not item then base.notify(source, 'You have no loose notes', 'error') return end
        -- Worse work leaves more to find.
        local bad = math.min(6, 2 + math.floor((100 - quality(item)) / 20) + math.random(0, 1))
        local notes = {}
        for i = 1, 12 do notes[i] = { serial = ('MP%06d'):format(math.random(0, 999999)) } end
        while bad > 0 do
            local note = notes[math.random(12)]
            if not note.fault then note.fault = FAULTS[math.random(#FAULTS)] bad -= 1 end
        end
        return { notes = notes }
    end,
    finish = function(source, answer, puzzle)
        local item = crook(source, crime.uv) and pile(source, 'note_loose')
        if not item then return end
        local score = base.blind(answer)
        local missed, wrong = 0, 0
        if not score then
            if type(answer.bad) ~= 'table' then return end
            local out = {}
            for _, i in pairs(answer.bad) do out[tonumber(i) or 0] = true end
            for i, note in ipairs(puzzle.notes) do
                if note.fault and not out[i] then missed += 1 elseif not note.fault and out[i] then wrong += 1 end
            end
            score = math.max(0, 100 - 25 * missed - 10 * wrong)
        end
        -- Bad notes that are found are burnt, and lift the rest.
        local value = math.floor(quality(item) * 0.8 + score * 0.2 + 0.5)
        local step = grade(value)
        local each = crime.notes - 2 * wrong
        if not swap(source, item, item.count, 'fake_note', item.count * each, { quality = step.from + (step.from == 0 and 40 or 0), label = ('Fake $100 (%s)'):format(step.name:lower()) }) then return end
        return score, ('%d notes, %s'):format(item.count * each, step.name:lower())
    end,
})

-- The buyer

---The notes that go in this sale, the best ones first.
local function goods(source)
    local slots = {}
    for _, item in pairs(inventory:Search(source, 'slots', 'fake_note') or {}) do slots[#slots + 1] = item end
    table.sort(slots, function(a, b) return quality(a) > quality(b) end)
    local list, count, worth, risk = {}, 0, 0, 0
    for _, item in ipairs(slots) do
        local n = math.min(item.count, crime.maxSale - count)
        if n > 0 then
            local step = grade(quality(item))
            list[#list + 1] = { slot = item.slot, count = n }
            count += n worth += n * step.price risk += n * step.alert
        end
    end
    return list, count, worth, count > 0 and risk / count or 1
end

local function offer(source, words)
    local deal = deals[source]
    return { offer = deal.offer, count = deal.count, words = words }
end

lib.callback.register('misprint:server:meetBuyer', function(source)
    if not atRun(source, 'sale') then return false end
    local _, count, worth = goods(source)
    if count < 1 then base.notify(source, 'You have nothing to sell', 'error') return false end
    local deal = deals[source]
    if not deal or deal.count ~= count or deal.worth ~= worth then
        -- A buyer who has made an offer remembers how patient they still are.
        local patience = deal and deal.patience or math.random(1, 4)
        deals[source] = { count = count, worth = worth, patience = patience, offer = math.floor(worth * math.random(80, 90) / 100), started = GetGameTimer() }
    end
    local each = worth / count
    return offer(source, each >= 32 and 'Is this... are you sure these are not real?' or each >= 22 and 'Not bad. Not bad at all.' or 'Did your kid draw these?')
end)

lib.callback.register('misprint:server:askMore', function(source)
    local deal = deals[source]
    if not deal or not atRun(source, 'sale') then return false end
    deal.patience -= 1
    if deal.patience >= 0 then
        deal.offer = math.floor(deal.offer * math.random(105, 110) / 100)
        return offer(source, deal.patience == 0 and 'That is it. Not a dollar more.' or 'Fine, fine. A little more.')
    end
    if deal.patience < -1 then
        runs[source], deals[source] = nil, nil
        base.refresh(source)
        base.notify(source, 'The buyer walked away', 'error')
        return { gone = true }
    end
    deal.offer = math.floor(deal.offer * 0.85)
    return offer(source, 'You are wasting my time. Now it is less.')
end)

lib.callback.register('misprint:server:sell', function(source)
    local deal = deals[source]
    local player = deal and atRun(source, 'sale')
    if not player or GetGameTimer() < deal.started + 2000 then return false end
    local list, count, worth, risk = goods(source)
    if count ~= deal.count or worth ~= deal.worth then deals[source] = nil return false end
    for _, part in ipairs(list) do
        if not inventory:RemoveItem(source, 'fake_note', part.count, nil, part.slot) then return false end
    end
    runs[source], deals[source] = nil, nil
    lastSale[player.PlayerData.citizenid] = os.time()
    player.Functions.AddMoney('cash', deal.offer, 'misprint-sale')
    base.notify(source, ('Sold %d notes for $%d'):format(count, deal.offer), 'success')
    base.callPolice(source, math.min(1, crime.alert.sale * risk), 'Suspicious deal: a bag of money changed hands')
    base.refresh(source)
    return true
end)

CreateThread(function()
    while true do
        Wait(5000)
        for source, run in pairs(runs) do
            if os.time() > run.ends then
                runs[source], deals[source] = nil, nil
                base.notify(source, run.kind == 'sale' and 'The buyer has left' or 'Somebody else took the crate', 'error')
                base.refresh(source)
            end
        end
    end
end)

base.forgets[#base.forgets + 1] = function(source)
    runs[source], deals[source] = nil, nil
    if press.user == source then press.user = nil end
end
