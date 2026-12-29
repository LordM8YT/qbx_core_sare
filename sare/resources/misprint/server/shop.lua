-- Honest work: the orders at the counter.
local config = require 'config.shared'
local base = require 'server.base'
local posters = require 'server.posters'
local work = config.work

local orders = {} -- by player: the order they are working on
local boards = {} -- by player: the orders they can choose from

local SIZES, WEIGHTS, COLOURS = { 'A3', 'A4', 'A5' }, { '80 g', '120 g', '200 g', '300 g' }, { 'White', 'Cream', 'Yellow', 'Pink' }

local function rank(player)
    local best = work.ranks[1]
    for _, step in ipairs(work.ranks) do
        if base.done(player) >= step[1] then best = step end
    end
    return best
end

local function nextRank(player)
    for _, step in ipairs(work.ranks) do
        if base.done(player) < step[1] then return step end
    end
end

local function board(source)
    if not boards[source] then
        local left, list = {}, {}
        for i in ipairs(work.orders) do left[i] = i end
        for i = 1, math.min(work.choices, #left) do list[i] = table.remove(left, math.random(#left)) end
        boards[source] = list
    end
    return boards[source]
end

base.views[#base.views + 1] = function(view, source)
    local order = orders[source]
    if order then
        view.order = { label = order.label, step = order.steps[order.step], index = order.step, total = #order.steps, own = order.own }
    end
end

---What the screen at the counter shows.
lib.callback.register('misprint:server:desk', function(source)
    local player = base.getPlayer(source)
    if not player or not base.isNear(source, work.desk) then return false end
    local list, step, after = {}, rank(player), nextRank(player)
    for i, index in ipairs(board(source)) do
        local order = work.orders[index]
        list[i] = { label = order.label, steps = order.steps, pay = math.floor(order.pay * step[3]), brief = order.brief and order.brief.text, copies = order.copies }
    end
    local order = orders[source]
    return {
        board = list,
        order = order and { label = order.label, steps = order.steps, step = order.step, brief = order.brief and order.brief.text, own = order.own },
        name = player.PlayerData.charinfo.firstname, done = base.done(player), rank = step[2],
        next = after and { after[2], after[1] - base.done(player) },
        saved = posters.saved(player), price = config.posters.price, most = config.posters.most, tip = work.tip,
    }
end)

lib.callback.register('misprint:server:takeOrder', function(source, choice)
    local player = base.getPlayer(source)
    if not player or orders[source] or not base.isNear(source, work.desk) then return false end
    local order = work.orders[board(source)[tonumber(choice)] or 0]
    if not order then return false end
    boards[source] = nil
    orders[source] = {
        label = order.label, steps = order.steps, step = 1, scores = {}, pay = order.pay * rank(player)[3],
        copies = order.copies, paper = order.paper, brief = order.brief,
        art = order.art and { title = '', line = '', motif = order.art.motif, inks = order.art.inks, layout = 'top' },
    }
    base.refresh(source)
    return true
end)

---Copies of a drawing the player pays for and keeps.
lib.callback.register('misprint:server:printOwn', function(source, design, copies)
    local player = base.getPlayer(source)
    design, copies = posters.clean(design), base.number(copies, 1, config.posters.most)
    if not player or not design or not copies or not base.isNear(source, work.desk) then return false end
    if orders[source] then base.notify(source, 'Finish the order you have first', 'error') return false end
    copies = math.floor(copies)
    if not player.Functions.RemoveMoney('cash', copies * config.posters.price, 'misprint-posters') then
        base.notify(source, ('It costs $%d in cash'):format(copies * config.posters.price), 'error')
        return false
    end
    orders[source] = { label = ('Your own: %s'):format(design.title), steps = { 'printer', 'cutter' }, step = 1, scores = {}, own = true, copies = copies, art = design }
    base.refresh(source)
    return true
end)

lib.callback.register('misprint:server:dropOrder', function(source)
    if not orders[source] or not base.isNear(source, work.desk) then return false end
    orders[source] = nil
    base.refresh(source)
    return true
end)

---@return table? order the player stands at the right place for
local function at(source, step)
    local order = base.getPlayer(source) and orders[source]
    if not order or order.steps[order.step] ~= step then return end
    if not base.isNear(source, step == 'design' and work.desk or work.stations[step].coords) then return end
    return order
end

local function pay(source, player, order)
    local sum = 0
    for _, score in ipairs(order.scores) do sum += score end
    local score = sum / #order.scores
    if order.own then
        local name = posters.give(source, order.art, order.copies, score)
        base.notify(source, name and ('%d x %s'):format(order.copies, name) or 'You had no room for them', name and 'success' or 'error')
        return
    end
    local amount = order.pay * (score >= 90 and 1 + work.tip or score < 50 and work.poor or 1)
    amount = math.floor(amount + 0.5)
    player.Functions.AddMoney('cash', amount, 'misprint-order')
    local count = base.done(player) + 1
    local before = rank(player)
    player.Functions.SetMetaData('misprint', count)
    base.notify(source, score >= 90 and ('$%d, with a tip for good work'):format(amount) or score < 50 and ('$%d. They wanted a discount'):format(amount) or ('$%d'):format(amount), 'success')
    if order.brief then posters.give(source, order.art, 1, score) end
    player = exports.qbx_core:GetPlayer(source)
    if rank(player) ~= before then base.notify(source, ('You are a %s now. Orders pay more'):format(rank(player)[2]:lower()), 'success') end
    if count == config.trust then
        -- The sign on the staff door is for him too.
        local text = 'You work hard. Give the shelf next to the staff door a push some time. Tell nobody. - Dave'
        base.notify(source, text)
        pcall(function() exports.sky_phone:SendServiceMessage(player.PlayerData.citizenid, 'Dave', text) end)
    end
end

---One step of an order. `make(order)` gives the puzzle, `judge(answer, puzzle, order)` the score.
local function step(name, game, least, make, judge)
    base.task(name, {
        game = game, least = least,
        start = function(source)
            local order = at(source, name)
            return order and make(order, source)
        end,
        finish = function(source, answer, puzzle)
            local order = at(source, name)
            if not order then return end
            local score, text = base.blind(answer), nil
            if not score then score, text = judge(answer, puzzle, order, source) end
            if not score then return end
            order.scores[#order.scores + 1] = score
            order.step += 1
            if order.step > #order.steps then
                orders[source] = nil
                pay(source, exports.qbx_core:GetPlayer(source), order)
            end
            base.refresh(source)
            return score, text
        end,
    })
end

step('design', 'brief', 4000, function(order)
    return { brief = order.brief.text }
end, function(answer, _, order)
    local design = posters.clean(answer.design)
    if not design then return end
    order.art = design
    local brief, score, missing = order.brief, 100, {}
    if not design.title:upper():find(brief.word, 1, true) then score -= 35 missing[#missing + 1] = 'the title' end
    if design.motif ~= brief.motif then score -= 35 missing[#missing + 1] = 'the picture' end
    if design.inks ~= brief.inks then score -= 30 missing[#missing + 1] = 'the inks' end
    return score, #missing > 0 and ('Not what they asked for: %s'):format(table.concat(missing, ', ')) or 'Just what they asked for'
end)

step('paper', 'paper', 800, function(order)
    local right = order.paper
    local list, seen = { right }, { [table.concat(right)] = true }
    while #list < 6 do
        local other = { right[1], right[2], right[3] }
        for _ = 1, math.random(2) do
            local part = math.random(3)
            local from = part == 1 and SIZES or part == 2 and WEIGHTS or COLOURS
            other[part] = from[math.random(#from)]
        end
        local key = table.concat(other)
        if not seen[key] then seen[key] = true list[#list + 1] = other end
    end
    for i = #list, 2, -1 do
        local j = math.random(i)
        list[i], list[j] = list[j], list[i]
    end
    return { label = order.label, ticket = right, packs = list }
end, function(answer, puzzle)
    local pack = puzzle.packs[tonumber(answer.pack) or 0]
    if not pack then return end
    if table.concat(pack) == table.concat(puzzle.ticket) then return 100, 'The right paper' end
    return 30, 'That is not what the ticket says'
end)

step('copier', 'copier', 1500, function(order)
    return { label = order.label, copies = order.copies, dark = math.random(20, 85) }
end, function(answer, puzzle)
    local copies, dark = base.number(answer.copies, 0, 9999), base.number(answer.dark, 0, 100)
    if not copies or not dark then return end
    if math.floor(copies) ~= puzzle.copies then return 25, ('%d copies, not %d'):format(math.floor(copies), puzzle.copies) end
    return math.max(20, 100 - 4 * math.max(0, math.abs(dark - puzzle.dark) - 3))
end)

step('printer', 'register', 1500, function(order)
    return { art = order.art, at = base.crooked(2) }
end, function(answer) return base.registerScore(answer, 2) end)

step('cutter', 'cut', 2000, function(order, source)
    if order.own and not exports.ox_inventory:CanCarryItem(source, 'poster', order.copies) then
        base.notify(source, 'You cannot carry the posters', 'error')
        return
    end
    return { art = order.art, lines = 3 }
end, function(answer, puzzle) return base.cutScore(answer, puzzle.lines) end)

step('pickup', 'wrap', 1200, function(order)
    return { label = order.label }
end, function(answer)
    local knots = base.number(answer.knots, 0, 100)
    return knots
end)

base.forgets[#base.forgets + 1] = function(source) orders[source], boards[source] = nil, nil end
