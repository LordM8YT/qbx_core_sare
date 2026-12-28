-- The accounts of jobs and gangs: fines go to the police, bills to the hospital.
-- Answers to the name Renewed-Banking, whose licence does not allow it here, with
-- the three functions that Qbox's resources use. It has no bank screen.
-- Usage: exports['Renewed-Banking']:addAccountMoney('police', 250)

---@param name string a job or a gang
---@return integer | false money false if there is no such account
local function getAccountMoney(name)
    if type(name) ~= 'string' or not (GetJob(name) or GetGang(name)) then return false end
    return MySQL.scalar.await('SELECT money FROM society_accounts WHERE name = ?', { name }) or 0
end

---@param amount any
local function isAmount(amount)
    return math.type(amount) == 'integer' and amount > 0
end

exports('getAccountMoney', getAccountMoney)

---@param name string
---@param amount integer
---@return boolean success
exports('addAccountMoney', function(name, amount)
    amount = math.tointeger(amount)
    if not isAmount(amount) or not getAccountMoney(name) then return false end
    MySQL.query.await('INSERT INTO society_accounts (name, money) VALUES (?, ?) ON DUPLICATE KEY UPDATE money = money + ?', { name, amount, amount })
    return true
end)

---@param name string
---@param amount integer
---@return boolean success false if there is not enough money
exports('removeAccountMoney', function(name, amount)
    amount = math.tointeger(amount)
    if not isAmount(amount) then return false end
    return MySQL.update.await('UPDATE society_accounts SET money = money - ? WHERE name = ? AND money >= ?', { amount, name, amount }) == 1
end)

lib.addCommand('society', { help = "Shows the money in your job's account" }, function(source)
    local player = GetPlayer(source)
    if not player then return end
    local job = player.PlayerData.job
    if not job.isboss then return Notify(source, 'Only the boss can see that', 'error') end
    Notify(source, ('%s has $%s'):format(job.label, getAccountMoney(job.name) or 0), 'inform')
end)
