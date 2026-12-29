-- qb-phone's server side, written for Qbox on SARE. The original trusts what a
-- player's game says about money, senders and other players' phones. Here the
-- server looks all of that up itself, and texts lose what could be HTML.

local QBCore = exports['qb-core']:GetCoreObject()
local createCallback = QBCore.Functions.CreateCallback
local MAX_MESSAGES = 100 -- in one conversation
local MAX_TWEETS = 50
local MAX_CONTACTS = 100
local MAX_MAILS = 50

local adverts = {}
local hashtags = {}
local mentions = {}

local function now() return os.time() * 1000 end

---What a player wrote, as plain text of at most `max` letters.
---@param text any
---@param max integer
---@return string? text nil if there is nothing in it
local function clean(text, max)
    if type(text) ~= 'string' and type(text) ~= 'number' then return end
    text = tostring(text):gsub('[%c<>"`\\]', ' '):gsub('^%s+', '')
    local length = utf8.len(text)
    if not length then return end
    if length > max then text = text:sub(1, utf8.offset(text, max + 1) - 1) end
    text = text:gsub('%s+$', '')
    return text ~= '' and text or nil
end

---@param number any
---@return string?
local function phoneNumber(number)
    number = tostring(number or '')
    return number:match('^%d+$') and #number <= 20 and number or nil
end

---@param source integer
local function getPlayer(source)
    local player = exports.qbx_core:GetPlayer(source)
    return player, player and player.PlayerData
end

local last = {}
---Whether the player did this less than `seconds` ago. Answers no once, then waits.
---@param source integer
---@param what string
---@param seconds number
local function tooSoon(source, what, seconds)
    local key, time = source .. what, GetGameTimer()
    if last[key] and time - last[key] < seconds * 1000 then return true end
    last[key] = time
    return false
end

---The player with this number or bank account, also when they are not here.
---@param field 'phone' | 'account'
---@param value string
---@return string? citizenid
local function findCitizen(field, value)
    return MySQL.scalar.await(("SELECT citizenid FROM players WHERE JSON_VALUE(charinfo, '$.%s') = ?"):format(field), { value })
end

---@param source integer
---@param title string
---@param text string
---@param icon? string
---@param color? string
local function notify(source, title, text, icon, color)
    TriggerClientEvent('qb-phone:client:CustomNotification', source, title, text, icon or 'fas fa-phone', color or '#e84118', 3000)
end

-- Mail

---@param citizenid string
local function getMails(citizenid)
    local mails = MySQL.query.await('SELECT * FROM player_mails WHERE citizenid = ? ORDER BY mailid DESC LIMIT ?', { citizenid, MAX_MAILS })
    for _, mail in ipairs(mails) do
        mail.button = mail.button and json.decode(mail.button) or nil
    end
    return mails
end

---Sends a mail to a character, who gets a notice when they are here.
---Usage: exports['qb-phone']:sendNewMailToOffline(citizenid, { sender = 'City Hall', subject = 'Welcome', message = 'Hello!' })
---@param citizenid string
---@param mail { sender: string, subject: string, message: string, button?: table }
local function sendMail(citizenid, mail)
    if type(citizenid) ~= 'string' or type(mail) ~= 'table' then return end
    local sender, subject = clean(mail.sender, 50) or 'Unknown', clean(mail.subject, 100) or ''
    MySQL.insert.await('INSERT INTO player_mails (citizenid, sender, subject, message, date, button) VALUES (?, ?, ?, ?, ?, ?)', {
        citizenid, sender, subject, tostring(mail.message or ''):sub(1, 4000), now(), mail.button and json.encode(mail.button) or nil
    })
    MySQL.query.await('DELETE FROM player_mails WHERE citizenid = ? AND mailid NOT IN (SELECT mailid FROM player_mails WHERE citizenid = ? ORDER BY mailid DESC LIMIT ?)', { citizenid, citizenid, MAX_MAILS })
    local player = exports.qbx_core:GetPlayerByCitizenId(citizenid)
    if not player then return end
    TriggerClientEvent('qb-phone:client:UpdateMails', player.PlayerData.source, getMails(citizenid))
    TriggerClientEvent('qb-phone:client:NewMailNotify', player.PlayerData.source, { sender = sender })
end

exports('sendNewMailToOffline', sendMail)
-- From other resources on the server. A player's game cannot send these two.
AddEventHandler('qb-phone:server:sendNewMailToOffline', sendMail)
AddEventHandler('qb-phone:server:sendNewEventMail', sendMail)

-- Qbox's jobs send mails to the player themselves with this.
RegisterNetEvent('qb-phone:server:sendNewMail', function(mail)
    local player, data = getPlayer(source)
    if not player or type(mail) ~= 'table' or tooSoon(source, 'mail', 1) then return end
    sendMail(data.citizenid, mail)
end)

RegisterNetEvent('qb-phone:server:RemoveMail', function(id)
    local source = source
    local player, data = getPlayer(source)
    if not player then return end
    MySQL.query.await('DELETE FROM player_mails WHERE mailid = ? AND citizenid = ?', { tonumber(id) or 0, data.citizenid })
    TriggerClientEvent('qb-phone:client:UpdateMails', source, getMails(data.citizenid))
end)

RegisterNetEvent('qb-phone:server:ClearButtonData', function(id)
    local source = source
    local player, data = getPlayer(source)
    if not player then return end
    MySQL.update.await('UPDATE player_mails SET button = NULL WHERE mailid = ? AND citizenid = ?', { tonumber(id) or 0, data.citizenid })
    TriggerClientEvent('qb-phone:client:UpdateMails', source, getMails(data.citizenid))
end)

-- Contacts

---@param citizenid string
local function getContacts(citizenid)
    local contacts = MySQL.query.await('SELECT name, number, iban FROM player_contacts WHERE citizenid = ? ORDER BY name', { citizenid })
    for _, contact in ipairs(contacts) do
        contact.status = exports.qbx_core:GetPlayerByPhone(contact.number) ~= nil
    end
    return contacts
end

RegisterNetEvent('qb-phone:server:AddNewContact', function(name, number, iban)
    local player, data = getPlayer(source)
    name, number = clean(name, 50), phoneNumber(number)
    if not player or not name or not number then return end
    if MySQL.scalar.await('SELECT COUNT(*) FROM player_contacts WHERE citizenid = ?', { data.citizenid }) >= MAX_CONTACTS then return end
    MySQL.insert.await('INSERT INTO player_contacts (citizenid, name, number, iban) VALUES (?, ?, ?, ?)', { data.citizenid, name, number, clean(iban, 50) or '' })
end)

RegisterNetEvent('qb-phone:server:EditContact', function(name, number, iban, oldName, oldNumber)
    local player, data = getPlayer(source)
    name, number = clean(name, 50), phoneNumber(number)
    if not player or not name or not number then return end
    MySQL.update.await('UPDATE player_contacts SET name = ?, number = ?, iban = ? WHERE citizenid = ? AND name = ? AND number = ?', {
        name, number, clean(iban, 50) or '', data.citizenid, tostring(oldName), tostring(oldNumber)
    })
end)

RegisterNetEvent('qb-phone:server:RemoveContact', function(name, number)
    local player, data = getPlayer(source)
    if not player then return end
    MySQL.query.await('DELETE FROM player_contacts WHERE citizenid = ? AND name = ? AND number = ?', { data.citizenid, tostring(name), tostring(number) })
end)

RegisterNetEvent('qb-phone:server:GiveContactDetails', function(target)
    local source = source
    target = tonumber(target)
    local player, data = getPlayer(source)
    if not player or not target or not getPlayer(target) or tooSoon(source, 'details', 2) then return end
    if #(GetEntityCoords(GetPlayerPed(source)) - GetEntityCoords(GetPlayerPed(target))) > 5.0 then return end
    local info = data.charinfo
    TriggerClientEvent('qb-phone:client:AddNewSuggestion', target, {
        name = { clean(info.firstname, 50), clean(info.lastname, 50) },
        number = info.phone,
        bank = info.account,
    })
end)

-- Messages

---@param citizenid string
---@param number string
---@param messages table
local function saveChat(citizenid, number, messages)
    MySQL.query.await('INSERT INTO phone_messages (citizenid, number, messages) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE messages = ?', {
        citizenid, number, json.encode(messages), json.encode(messages)
    })
end

---Adds a message to one side of a conversation, which is a list of days.
---@param citizenid string whose phone
---@param number string who they talk with
---@param day string
---@param message table
---@return table messages
local function addMessage(citizenid, number, day, message)
    local stored = MySQL.scalar.await('SELECT messages FROM phone_messages WHERE citizenid = ? AND number = ?', { citizenid, number })
    local days = stored and json.decode(stored) or {}
    if not days[#days] or days[#days].date ~= day then
        days[#days + 1] = { date = day, messages = {} }
    end
    local today = days[#days].messages
    today[#today + 1] = message
    local count = 0
    for _, other in ipairs(days) do count += #other.messages end
    if count > MAX_MESSAGES then
        table.remove(days[1].messages, 1)
        if #days[1].messages == 0 then table.remove(days, 1) end
    end
    saveChat(citizenid, number, days)
    return days
end

-- Answers with the sender's side of the conversation, or nothing if it was not sent.
createCallback('qb-phone:server:SendMessage', function(source, cb, data)
    local player, me = getPlayer(source)
    if not player or type(data) ~= 'table' or tooSoon(source, 'message', 0.5) then return cb(nil) end
    local number = phoneNumber(data.ChatNumber)
    -- The day and the time are those of the player's own computer, as the page shows them.
    local day = tostring(data.ChatDate):match('^%d%d?%-%d%d?%-%d%d%d%d$')
    local time = tostring(data.ChatTime):match('^%d%d:%d%d$')
    if not number or not day or not time then return cb(nil) end

    local message = { time = time, sender = me.citizenid, type = 'message', data = {} }
    if data.ChatType == 'location' then
        local coords = GetEntityCoords(GetPlayerPed(source))
        message.type, message.message, message.data = 'location', 'Shared Location', { x = coords.x, y = coords.y }
    else
        message.message = clean(data.ChatMessage, 500)
    end
    if not message.message then return cb(nil) end

    local citizenid = findCitizen('phone', number)
    if not citizenid or citizenid == me.citizenid then
        notify(source, 'Phone', citizenid and "You can't write to yourself" or 'Nobody has this number')
        return cb(nil)
    end
    local new = MySQL.scalar.await('SELECT 1 FROM phone_messages WHERE citizenid = ? AND number = ?', { citizenid, me.charinfo.phone }) == nil
    local theirs = addMessage(citizenid, me.charinfo.phone, day, message)
    cb(addMessage(me.citizenid, number, day, message))

    local target = exports.qbx_core:GetPlayerByCitizenId(citizenid)
    if target then
        TriggerClientEvent('qb-phone:client:UpdateMessages', target.PlayerData.source, theirs, me.charinfo.phone, new)
    end
end)

-- Pictures of your own come from other sites, which SARE's pages cannot show, so all have the same one.
createCallback('qb-phone:server:GetContactPictures', function(_, cb, chats)
    for _, chat in pairs(chats or {}) do chat.picture = 'default' end
    cb(chats)
end)

createCallback('qb-phone:server:GetContactPicture', function(_, cb, chat)
    if chat then chat.picture = 'default' end
    cb(chat)
end)

createCallback('qb-phone:server:GetPicture', function(_, cb) cb('default') end)

-- Calls. The server keeps who talks with whom and puts both in one call channel of
-- pma-voice, so a player's game cannot answer for someone else.

---@type table<integer, { other: integer, caller: boolean, answered: boolean?, from: { number: string, anonymous: boolean } }> by player
local calls = {}
local channel = 0

---@param number any
---@return integer? source of the player with this number who can take a call
local function reachable(number)
    local target = phoneNumber(number) and exports.qbx_core:GetPlayerByPhone(phoneNumber(number))
    local source = target and target.PlayerData.source
    return source and exports.ox_inventory:Search(source, 'count', 'phone') > 0 and source or nil
end

---Hangs up for both.
---@param source integer who hung up, and knows it already
---@param gone? boolean they left the server
local function endCall(source, gone)
    local call = calls[source]
    if not call then return end
    local other = call.other
    calls[source], calls[other] = nil, nil
    if call.answered then
        if not gone then exports['pma-voice']:setPlayerCall(source, 0) end
        exports['pma-voice']:setPlayerCall(other, 0)
    elseif not gone or call.caller then
        TriggerClientEvent('qb-phone:client:AddRecentCall', call.caller and other or source, call.from, os.date('%H:%M'), 'missed')
    end
    TriggerClientEvent('qb-phone:client:CancelCall', other)
end

createCallback('qb-phone:server:GetCallState', function(source, cb, contact)
    local target = reachable(type(contact) == 'table' and contact.number)
    cb(target ~= nil and target ~= source and not calls[target] and not calls[source], target ~= nil)
end)

RegisterNetEvent('qb-phone:server:CallContact', function(contact, _, anonymous)
    local source = source
    local _, data = getPlayer(source)
    local target = reachable(type(contact) == 'table' and contact.number)
    if not data or not target or target == source or calls[source] or calls[target] or tooSoon(source, 'call', 2) then
        return TriggerClientEvent('qb-phone:client:CancelCall', source)
    end
    anonymous = anonymous == true
    local from = { number = anonymous and '' or data.charinfo.phone, anonymous = anonymous }
    calls[source] = { other = target, caller = true, from = from }
    calls[target] = { other = source, caller = false, from = from }
    TriggerClientEvent('qb-phone:client:AddRecentCall', source, { number = phoneNumber(contact.number) }, os.date('%H:%M'), 'outgoing')
    TriggerClientEvent('qb-phone:client:GetCalled', target, from.number, 0, anonymous)
end)

RegisterNetEvent('qb-phone:server:AnswerCall', function()
    local source = source
    local call = calls[source]
    if not call or call.caller or call.answered then return end
    call.answered, calls[call.other].answered = true, true
    channel += 1
    for _, player in ipairs({ source, call.other }) do
        exports['pma-voice']:setPlayerCall(player, channel)
        exports.qbx_core:Notify(player, 'Hold N to speak in the call', 'inform')
    end
    TriggerClientEvent('qb-phone:client:AnswerCall', call.other)
end)

RegisterNetEvent('qb-phone:server:CancelCall', function() endCall(source) end)
-- The server knows these itself.
RegisterNetEvent('qb-phone:server:SetCallState', function() end)
RegisterNetEvent('qb-phone:server:AddRecentCall', function() end)
AddEventHandler('QBCore:Server:OnPlayerUnload', function(source)
    if calls[source] then TriggerClientEvent('qb-phone:client:CancelCall', source) end
    endCall(source)
end)

-- Twitter

---@return table[] tweets the oldest first
local function getTweets()
    local tweets = MySQL.query.await('SELECT * FROM (SELECT * FROM phone_tweets WHERE date > ? ORDER BY id DESC LIMIT ?) ORDER BY id', {
        now() - Config.TweetDuration * 3600000, MAX_TWEETS
    })
    for _, tweet in ipairs(tweets) do
        tweet.tweetId, tweet.picture, tweet.url, tweet.time = tostring(tweet.id), 'default', '', tweet.date
    end
    return tweets
end

RegisterNetEvent('qb-phone:server:PostTweet', function(text)
    local source = source
    local player, data = getPlayer(source)
    text = clean(text, 280)
    if not player or not text then return end
    if tooSoon(source, 'tweet', 5) then return notify(source, 'Twitter', 'Wait a little before the next one', 'fab fa-twitter', '#1DA1F2') end
    local info = data.charinfo
    MySQL.insert.await('INSERT INTO phone_tweets (citizenid, firstName, lastName, message, date) VALUES (?, ?, ?, ?, ?)', {
        data.citizenid, clean(info.firstname, 50) or '', clean(info.lastname, 50) or '', text, now()
    })
    MySQL.query.await('DELETE FROM phone_tweets WHERE date <= ?', { now() - Config.TweetDuration * 3600000 })
    local tweets = getTweets()
    local tweet = tweets[#tweets]
    TriggerClientEvent('qb-phone:client:UpdateTweets', -1, source, tweets, tweet, false)

    local tags = 0
    for tag in text:gmatch('#([%w_]+)') do
        tags += 1
        if tags > 3 then break end
        hashtags[tag] = hashtags[tag] or { hashtag = tag, messages = {} }
        local messages = hashtags[tag].messages
        messages[#messages + 1] = tweet
        if #messages > MAX_TWEETS then table.remove(messages, 1) end
        TriggerClientEvent('qb-phone:client:UpdateHashtags', -1, tag, tweet)
    end

    -- @Firstname_Lastname
    for _, other in pairs(exports.qbx_core:GetQBPlayers()) do
        local them = other.PlayerData
        local handle = ('@%s_%s'):format(them.charinfo.firstname, them.charinfo.lastname):gsub(' ', '_')
        if them.source ~= source and text:find(handle, 1, true) then
            local list = mentions[them.citizenid] or {}
            mentions[them.citizenid] = list
            list[#list + 1] = tweet
            if #list > MAX_TWEETS then table.remove(list, 1) end
            TriggerClientEvent('qb-phone:client:GetMentioned', them.source, tweet, 1)
        end
    end
end)

-- Adverts

local function advertName(info)
    return clean(('@%s%s'):format(info.firstname, info.lastname), 60)
end

RegisterNetEvent('qb-phone:server:AddAdvert', function(text)
    local source = source
    local player, data = getPlayer(source)
    text = clean(text, 280)
    if not player or not text then return end
    if tooSoon(source, 'advert', 10) then return notify(source, 'Advertisement', 'Wait a little before the next one', 'fas fa-ad', '#ff8f1a') end
    local name = advertName(data.charinfo)
    adverts[data.citizenid] = { message = text, name = name, number = data.charinfo.phone }
    TriggerClientEvent('qb-phone:client:UpdateAdverts', -1, adverts, name)
end)

RegisterNetEvent('qb-phone:server:DeleteAdvert', function()
    local player, data = getPlayer(source)
    if not player or not adverts[data.citizenid] then return end
    adverts[data.citizenid] = nil
    TriggerClientEvent('qb-phone:client:UpdateAdvertsDel', -1, adverts)
end)

-- Bank

createCallback('qb-phone:server:CanTransferMoney', function(source, cb, amount, account)
    local player, data = getPlayer(source)
    amount, account = math.tointeger(tonumber(amount)), clean(account, 50)
    if not player or not amount or amount < 1 or not account or tooSoon(source, 'transfer', 1) then return cb(false) end
    local citizenid = findCitizen('account', account)
    if not citizenid or citizenid == data.citizenid then return cb(false) end
    if not exports.qbx_core:RemoveMoney(source, 'bank', amount, 'phone-transfered-to-' .. citizenid) then return cb(false) end
    -- Also saves it for someone who is not here.
    if not exports.qbx_core:AddMoney(citizenid, 'bank', amount, 'phone-transfered-from-' .. data.citizenid) then
        exports.qbx_core:AddMoney(source, 'bank', amount, 'phone-transfer-failed')
        return cb(false)
    end
    cb(true)
    local target = exports.qbx_core:GetPlayerByCitizenId(citizenid)
    if target then
        TriggerClientEvent('qb-phone:client:TransferMoney', target.PlayerData.source, amount, target.PlayerData.money.bank)
    end
end)

createCallback('qb-phone:server:GetInvoices', function(source, cb)
    local player, data = getPlayer(source)
    cb(player and MySQL.query.await('SELECT * FROM phone_invoices WHERE citizenid = ?', { data.citizenid }) or {})
end)

local busy = {} -- bills that are being paid

---@param source integer
---@param id any
---@param pay boolean
local function answerInvoice(source, id, pay)
    local player, data = getPlayer(source)
    id = math.tointeger(tonumber(id))
    if not player or not id or busy[id] then return false end
    busy[id] = true
    local invoice = MySQL.single.await('SELECT * FROM phone_invoices WHERE id = ? AND citizenid = ?', { id, data.citizenid })
    local done = invoice ~= nil and (pay and exports.qbx_core:RemoveMoney(source, 'bank', invoice.amount, 'paid-invoice') or not pay and invoice.candecline == 1)
    if done then MySQL.query.await('DELETE FROM phone_invoices WHERE id = ?', { id }) end
    busy[id] = nil
    if not done then return false end

    if pay then exports['Renewed-Banking']:addAccountMoney(invoice.society, invoice.amount) end
    TriggerEvent(pay and 'qb-phone:server:paidInvoice' or 'qb-phone:server:declinedInvoice', source, id)
    sendMail(invoice.sendercitizenid, {
        sender = 'Billing Department',
        subject = pay and 'Bill paid' or 'Bill declined',
        message = ('%s %s %s your bill of $%s.'):format(clean(data.charinfo.firstname, 50), clean(data.charinfo.lastname, 50), pay and 'paid' or 'declined', invoice.amount),
    })
    return true
end

createCallback('qb-phone:server:PayInvoice', function(source, cb, _, _, id) cb(answerInvoice(source, id, true)) end)
createCallback('qb-phone:server:DeclineInvoice', function(source, cb, _, _, id) cb(answerInvoice(source, id, false)) end)

lib.addCommand('bill', {
    help = 'Send a bill to a player, for your job',
    params = {
        { name = 'id', type = 'playerId', help = 'Player ID' },
        { name = 'amount', type = 'number', help = 'Amount' },
        { name = 'reason', type = 'longString', help = 'What it is for', optional = true },
    },
}, function(source, args)
    local player, data = getPlayer(source)
    local target, them = getPlayer(args.id)
    local amount = math.tointeger(args.amount)
    local problem = not player and 'Only for players'
        or not Config.BillingJobs[data.job.name] and 'Your job does not send bills'
        or not data.job.onduty and 'You are not on duty'
        or not target and 'Player not online'
        or args.id == source and 'You cannot bill yourself'
        or (not amount or amount < 1 or amount > Config.MaxBill) and ('The amount must be from 1 to %d'):format(Config.MaxBill)
    if problem then
        if player then exports.qbx_core:Notify(source, problem, 'error') end
        return
    end
    MySQL.insert.await('INSERT INTO phone_invoices (citizenid, amount, society, sender, sendercitizenid, reason) VALUES (?, ?, ?, ?, ?, ?)', {
        them.citizenid, amount, data.job.name, clean(data.charinfo.firstname .. ' ' .. data.charinfo.lastname, 50) or '', data.citizenid, clean(args.reason, 200)
    })
    exports.qbx_core:Notify(source, 'Bill sent', 'success')
    exports.qbx_core:Notify(args.id, ('You got a bill of $%d. Pay it in the bank app on your phone'):format(amount), 'inform')
end)

-- Garage

createCallback('qb-garages:server:GetPlayerVehicles', function(source, cb)
    local player, data = getPlayer(source)
    if not player then return cb({}) end
    local garages = exports.qbx_garages:GetGarages()
    local models = exports.qbx_core:GetVehiclesByName()
    local vehicles = {}
    for _, vehicle in ipairs(exports.qbx_vehicles:GetPlayerVehicles({ citizenid = data.citizenid })) do
        local model, props = models[vehicle.modelName] or {}, vehicle.props or {}
        local garage = garages[vehicle.garage]
        vehicles[#vehicles + 1] = {
            brand = model.brand or 'Unknown',
            model = model.name or vehicle.modelName,
            fullname = ('%s %s'):format(model.brand or '', model.name or vehicle.modelName),
            plate = props.plate,
            garage = garage and garage.label or 'None',
            state = ({ [0] = 'Out', 'Garaged', 'Impounded' })[vehicle.state],
            fuel = props.fuelLevel or 100,
            engine = props.engineHealth or 1000,
            body = props.bodyHealth or 1000,
        }
    end
    cb(vehicles)
end)

-- Where the player's own vehicle is, wherever on the map.
createCallback('qb-phone:server:FindVehicle', function(source, cb, plate)
    local player, data = getPlayer(source)
    if not player or type(plate) ~= 'string' then return cb(nil) end
    for _, vehicle in ipairs(exports.qbx_vehicles:GetPlayerVehicles({ citizenid = data.citizenid })) do
        if vehicle.props and vehicle.props.plate == plate then
            for _, entity in ipairs(GetAllVehicles()) do
                if qbx.string.trim(GetVehicleNumberPlateText(entity)) == qbx.string.trim(plate) then
                    local coords = GetEntityCoords(entity)
                    return cb({ x = coords.x, y = coords.y })
                end
            end
        end
    end
    cb(nil)
end)

-- Services

createCallback('qb-phone:server:GetCurrentLawyers', function(_, cb)
    local shown = { lawyer = true, realestate = true, mechanic = true, taxi = true, police = true, ambulance = true }
    local workers = {}
    for _, player in pairs(exports.qbx_core:GetQBPlayers()) do
        local job, info = player.PlayerData.job, player.PlayerData.charinfo
        if job.onduty and shown[job.name] then
            workers[#workers + 1] = { name = clean(info.firstname .. ' ' .. info.lastname, 60), phone = info.phone, typejob = job.name }
        end
    end
    cb(workers)
end)

-- The phone itself

createCallback('qb-phone:server:HasPhone', function(source, cb)
    cb(exports.ox_inventory:Search(source, 'count', 'phone') > 0)
end)

createCallback('qb-phone:server:GetPhoneData', function(source, cb)
    local player, data = getPlayer(source)
    if not player then return end
    cb({
        Applications = {},
        PlayerContacts = getContacts(data.citizenid),
        MentionedTweets = mentions[data.citizenid] or {},
        Chats = MySQL.query.await('SELECT number, messages FROM phone_messages WHERE citizenid = ?', { data.citizenid }),
        Hashtags = hashtags,
        Mails = getMails(data.citizenid),
        Adverts = adverts,
        Tweets = getTweets(),
        InstalledApps = {},
    })
end)

-- The background is one of those in the phone.
RegisterNetEvent('qb-phone:server:SaveMetaData', function(phone)
    local player = getPlayer(source)
    local background = type(phone) == 'table' and tostring(phone.background):match('^[%w%-_]+$')
    if player and background then exports.qbx_core:SetMetadata(source, 'phone', { background = background }) end
end)

-- The number of unread things is kept by the player's game.
RegisterNetEvent('qb-phone:server:SetPhoneAlerts', function() end)

exports.qbx_core:CreateUseableItem('phone', function(source)
    TriggerClientEvent('qb-phone:client:Use', source)
end)

AddEventHandler('playerDropped', function()
    endCall(source, true)
    local prefix = tostring(source)
    for key in pairs(last) do
        if key:match('^%d+') == prefix then last[key] = nil end
    end
end)
