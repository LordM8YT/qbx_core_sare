-- A jail: the cells of the police station in Port Meridian. Answers to the name
-- qbx_prison, with the two functions that qbx_police uses. A sentence is in
-- minutes and only runs while the player is on the server.
-- Usage: exports.qbx_prison:JailPlayer(source, 10)
local cells = {
    vec4(2480.9, -1800.5, 6.31, 0.0),
    vec4(2485.1, -1800.5, 6.31, 0.0),
    vec4(2489.3, -1800.5, 6.31, 0.0),
}
local gate = vec4(2493.0, -1827.5, 6.23, 0.0) -- in front of the station
local cellRadius = 4.0
-- Someone who is further away was moved by an admin or lies in the hospital.
local guardRadius = 60.0

---@type table<number, vector4> the cell of each prisoner by player
local prisoners = {}

---@param player Player
---@return integer minutes
local function getSentence(player)
    return tonumber(player.PlayerData.metadata.injail) or 0
end

---@param src number
---@param place vector4
local function put(src, place)
    local ped = GetPlayerPed(src)
    if ped == 0 then return end
    SetEntityCoords(ped, place.x, place.y, place.z)
    SetEntityHeading(ped, place.w)
end

---@param src number
local function lockUp(src)
    prisoners[src] = prisoners[src] or cells[src % #cells + 1]
    TriggerClientEvent('police:client:DeEscort', src)
    put(src, prisoners[src])
    Notify(src, ('You are in jail for %s minutes'):format(getSentence(GetPlayer(src))), 'inform', 8000)
end

---@param src number
local function release(src)
    prisoners[src] = nil
    local player = GetPlayer(src)
    if not player or getSentence(player) <= 0 then return end
    player.Functions.SetMetaData('injail', 0)
    put(src, gate)
    Notify(src, 'You are free to go', 'success', 8000)
end

exports('JailPlayer', function(src, minutes)
    local player = GetPlayer(src)
    minutes = math.tointeger(minutes)
    if not player or not minutes or minutes < 1 then return false end
    player.Functions.SetMetaData('injail', minutes)
    lockUp(src)
    return true
end)

exports('ReleasePlayer', release)

-- From the hospital back to the cell.
RegisterNetEvent('qbx_core:server:sareJail', function()
    local player = GetPlayer(source)
    if player and getSentence(player) > 0 then lockUp(source) end
end)

AddEventHandler('QBCore:Server:PlayerLoaded', function(player)
    if getSentence(player) <= 0 then return end
    local src = player.PlayerData.source
    SetTimeout(5000, function()
        if GetPlayer(src) then lockUp(src) end
    end)
end)

AddEventHandler('QBCore:Server:OnPlayerUnload', function(src) prisoners[src] = nil end)
AddEventHandler('playerDropped', function() prisoners[source] = nil end)

CreateThread(function()
    while true do
        Wait(1000)
        for src, cell in pairs(prisoners) do
            local ped = GetPlayerPed(src)
            local distance = ped == 0 and 0 or #(GetEntityCoords(ped) - cell.xyz)
            if distance > cellRadius and distance < guardRadius then put(src, cell) end
        end
    end
end)

CreateThread(function()
    while true do
        Wait(60000)
        for src in pairs(prisoners) do
            local player = GetPlayer(src)
            local left = player and getSentence(player) - 1 or 0
            if left > 0 then
                player.Functions.SetMetaData('injail', left)
                Notify(src, ('%s minutes left'):format(left), 'inform')
            else
                release(src)
            end
        end
    end
end)
