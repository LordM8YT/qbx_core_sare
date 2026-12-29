-- What the shop and the room behind it share.
local config = require 'config.shared'

local base = {
    tasks = {},   -- by name: the pieces of work, see `base.task`
    busy = {},    -- by player: the one they are doing, { name, ready, puzzle }
    views = {},   -- functions that add to what a player's game knows
    forgets = {}, -- functions that tidy up when a player leaves
}

---@param source number
---@param text string
---@param kind? string
function base.notify(source, text, kind)
    exports.qbx_core:Notify(source, text, kind or 'inform')
end

---@param source number
---@param coords vector3
---@param distance? number
function base.isNear(source, coords, distance)
    local ped = GetPlayerPed(source)
    return ped ~= 0 and #(GetEntityCoords(ped) - coords) <= (distance or 2.5)
end

---Can this player do something with their hands?
---@param source number
function base.getPlayer(source)
    local player = exports.qbx_core:GetPlayer(source)
    local data = player and player.PlayerData
    if not data or data.metadata.isdead or data.metadata.inlaststand or data.metadata.ishandcuffed then return end
    return player
end

function base.isPolice(player)
    local job = player.PlayerData.job
    return job.type == 'leo' and job.onduty
end

---Orders this character has finished.
function base.done(player) return tonumber(player.PlayerData.metadata.misprint) or 0 end

function base.knowsShelf(player)
    return base.done(player) >= config.trust or config.policeCanOpen and base.isPolice(player)
end

---@param chance number
---@param text string
function base.callPolice(source, chance, text)
    if math.random() < chance then
        TriggerEvent('police:server:policeAlert', text, nil, source)
    end
end

---Sends a player's game what it needs to show the right places.
function base.view(source, player)
    local view = { trusted = base.knowsShelf(player) }
    for _, add in ipairs(base.views) do add(view, source, player) end
    return view
end

function base.refresh(source)
    local player = exports.qbx_core:GetPlayer(source)
    if player then TriggerClientEvent('misprint:client:view', source, base.view(source, player)) end
end

---A number from the player's game, never outside its limits.
function base.number(value, low, high)
    value = tonumber(value)
    if not value or value ~= value then return end
    return math.max(low, math.min(high, value))
end

---A piece of work the player does on the screen.
--- `game`: the page in web/games.js. `least`: milliseconds nobody can be faster than.
--- `start(source)` gives what the page needs, or nothing when it cannot be done now.
--- `finish(source, answer, puzzle)` gives the score from 0 to 100 and what to say.
--- `stop(source, puzzle)`: the player gave up.
---The server makes the puzzle and judges the answer; the page only shows it.
function base.task(name, task) base.tasks[name] = task end

local function drop(source)
    local job = base.busy[source]
    base.busy[source] = nil
    if job and base.tasks[job.name].stop then base.tasks[job.name].stop(source, job.puzzle) end
end

lib.callback.register('misprint:server:start', function(source, name, argument)
    local task = base.tasks[name]
    if not task then return false end
    drop(source)
    local puzzle = task.start(source, argument)
    if not puzzle then return false end
    base.busy[source] = { name = name, ready = GetGameTimer() + task.least, puzzle = puzzle }
    return { game = task.game, data = puzzle }
end)

lib.callback.register('misprint:server:finish', function(source, name, answer)
    local job = base.busy[source]
    if not job or job.name ~= name then return false end
    if type(answer) ~= 'table' or GetGameTimer() < job.ready then drop(source) return false end
    base.busy[source] = nil
    local task = base.tasks[name]
    local score, text = task.finish(source, answer, job.puzzle)
    if not score then
        if task.stop then task.stop(source, job.puzzle) end
        return false
    end
    return { score = math.floor(score + 0.5), text = text }
end)

RegisterNetEvent('misprint:server:stop', function() drop(source) end)

---The score of a page that a player without the web screens cannot see: they had a
---skill check instead, and can do well but not perfectly.
function base.blind(answer)
    if answer.blind == nil then return end
    return answer.blind == true and 75 or 40
end

function base.forget(source)
    drop(source)
    for _, tidy in ipairs(base.forgets) do tidy(source) end
end

---How well sheets were cut: how far from the line each cut was, on average.
function base.cutScore(answer, lines)
    local sum = 0
    for i = 1, lines do
        local off = type(answer.off) == 'table' and base.number(answer.off[i], 0, 30)
        if not off then return 0 end
        sum += math.max(0, off - 1.2)
    end
    return math.max(0, 100 - 9 * sum / lines)
end

---How well the layers of a print lie on top of each other.
function base.registerScore(answer, layers)
    local worst = 0
    for i = 1, layers do
        local at = type(answer.at) == 'table' and answer.at[i]
        local x, y = base.number(type(at) == 'table' and at[1], -99, 99), base.number(type(at) == 'table' and at[2], -99, 99)
        if not x or not y then return 0 end
        worst = math.max(worst, math.sqrt(x * x + y * y))
    end
    return math.max(0, 100 - 10 * math.max(0, worst - 0.8))
end

---Layers that lie wrong, each its own way.
function base.crooked(layers)
    local at = {}
    for i = 1, layers do
        local angle, far = math.random() * math.pi * 2, math.random(16, 34)
        at[i] = { math.floor(math.cos(angle) * far), math.floor(math.sin(angle) * far) }
    end
    return at
end

return base
