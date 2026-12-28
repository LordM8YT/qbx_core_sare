-- Mail that Qbox's resources send to a phone, shown as a message on the screen,
-- because no phone runs on SARE yet. Delete the line in fxmanifest.lua when one does.
RegisterNetEvent('qb-phone:server:sendNewMail', function(mail)
    if type(mail) ~= 'table' then return end
    local text = tostring(mail.message or ''):gsub('<br%s*/?>', '\n'):gsub('<[^>]+>', '')
    TriggerClientEvent('ox_lib:alertDialog', source, {
        header = ('%s: %s'):format(mail.sender or 'Mail', mail.subject or ''),
        content = text,
    })
end)
