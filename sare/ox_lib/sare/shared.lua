-- Older games stop at an error further down, which players only see with F8.
if not IsDuplicityVersion() and not (debug and debug.getinfo) then
    UI.showTextUI('This server needs a newer SARE. Close the game, open SARE Client and let it update.')
end

-- SARE's own clock and health are in the top right corner, where ox_lib shows
-- its messages. Players choose another place with /ox_lib.
if not IsDuplicityVersion() and not GetResourceKvpString('notification_position') then
    SetResourceKvp('notification_position', 'center-right')
end
