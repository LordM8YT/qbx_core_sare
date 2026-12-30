---Is the player at work? Tells them if not. The game says where to clock in (sare/clockin.lua).
---@param source Source
---@return boolean
exports('ClockedIn', function(source)
    local player = GetPlayer(source)
    if not player then return false end
    if player.PlayerData.job.onduty then return true end
    Notify(source, 'Clock in first', 'error')
    return false
end)
