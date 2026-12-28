-- Puts a character that was played before back where it was saved. A new one
-- stays where the map's spawnmanager put the player.
-- The server moves the player, because SARE checks how far a game says it moved.
RegisterNetEvent('qbx_core:server:sareSpawn', function(isNew)
    local src = source
    local player = GetPlayer(src)
    if not player or isNew then return end
    local position = player.PlayerData.position
    SetEntityCoords(GetPlayerPed(src), position.x, position.y, position.z)
    SetEntityHeading(GetPlayerPed(src), position.w)
end)
