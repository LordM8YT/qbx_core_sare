-- Older games stop at an error further down, which players only see with F8.
if not IsDuplicityVersion() and not (debug and debug.getinfo) then
    UI.showTextUI('This server needs a newer SARE. Close the game, open SARE Client and let it update.')
end

-- SARE's own clock and health are in the top right corner, where ox_lib shows
-- its messages. Players choose another place with /ox_lib.
if not IsDuplicityVersion() and not GetResourceKvpString('notification_position') then
    SetResourceKvp('notification_position', 'center-right')
end

-- Without the browser for web pages nobody can make a character here, and
-- SARE asks about it only once each time a player joins. ox_lib's page says
-- 'init' when it has opened.
if not IsDuplicityVersion() then
    local opened = false
    local register = RegisterNUICallback
    function RegisterNUICallback(name, fn)
        if name ~= 'init' then return register(name, fn) end
        register(name, function(...)
            if not opened then UI.hideTextUI() end
            opened = true
            fn(...)
        end)
    end
    SetTimeout(5000, function()
        if opened then return end
        UI.showTextUI('Waiting for this server\'s own screens. You need them to play here: choose Download if SARE asks. Did you choose Not now? Leave the server and join again.')
    end)
end
