-- What Qbox's jobs did with qb-phone, on Sky Phone: their mails arrive as messages,
-- and /bill sends a bill that is paid in the Billing app.

local MAX_BILL = 100000
local BILLING_JOBS = { police = true, bcso = true, sasp = true, ambulance = true, mechanic = true, taxi = true, tow = true }

---Plain text of a mail that was written for a web page.
---@param text any
---@param max integer
---@return string
local function plain(text, max)
    text = tostring(text or ''):gsub('<br%s*/?>', '\n'):gsub('<[^<>]*>', ''):gsub('^%s+', ''):gsub('%s+$', '')
    local length = utf8.len(text)
    if not length then return '' end
    return length > max and text:sub(1, utf8.offset(text, max + 1) - 1) or text
end

---Every sender has a number of their own, so that their messages stay together.
---@param sender string
local function numberOf(sender)
    return ('555%07d'):format(joaat(sender) % 10000000)
end

---Sends a message to a character, also when they are not here.
---Usage: exports.sky_phone:SendServiceMessage(citizenid, 'City Hall', 'Welcome!')
---@param citizenid string
---@param sender string
---@param text string
---@return boolean
local function sendMessage(citizenid, sender, text)
    sender, text = plain(sender, 40), plain(text, 1500)
    if type(citizenid) ~= 'string' or text == '' or not SkyPhoneMessages then return false end
    local device = SkyPhoneDeviceDirectory.GetStoredDeviceByIdentifier(citizenid)
    local sim = device and MySQL.single.await('SELECT s.id, s.phone_number FROM sky_phone_sims s JOIN sky_phone_devices d ON d.sim_id = s.id WHERE d.imei = ?', { device.imei })
    if not sim then return false end
    local id, number = SkyPhoneMessages.Id(), numberOf(sender)
    MySQL.insert.await('INSERT INTO sky_phone_sms_messages (id, recipient_sim_id, sender_number, recipient_number, body) VALUES (?, ?, ?, ?, ?)', {
        id, sim.id, number, sim.phone_number, sender ~= '' and ('%s:\n%s'):format(sender, text) or text
    })
    local row = MySQL.single.await("SELECT *, 'received' AS direction FROM sky_phone_sms_messages WHERE id = ?", { id })
    SkyPhoneMessages.Notify(sim.id, 'sky_phone:messages:new', {
        message = SkyPhoneMessages.Format(row), phoneNumber = number, sender = sender ~= '' and sender or number, voice = false
    })
    return true
end

exports('SendServiceMessage', sendMessage)

---@param citizenid string
---@param mail { sender: string, subject: string, message: string }
local function sendMail(citizenid, mail)
    if type(mail) ~= 'table' then return end
    local subject = plain(mail.subject, 100)
    sendMessage(citizenid, mail.sender, (subject ~= '' and subject .. '\n\n' or '') .. plain(mail.message, 1300))
end

-- From other resources on the server. A player's game cannot send these two.
AddEventHandler('qb-phone:server:sendNewMailToOffline', sendMail)
AddEventHandler('qb-phone:server:sendNewEventMail', sendMail)

-- Qbox's jobs send mails to the player themselves with this.
local last = {}
RegisterNetEvent('qb-phone:server:sendNewMail', function(mail)
    local player = exports.qbx_core:GetPlayer(source)
    if not player or last[source] and GetGameTimer() - last[source] < 1000 then return end
    last[source] = GetGameTimer()
    sendMail(player.PlayerData.citizenid, mail)
end)
AddEventHandler('playerDropped', function() last[source] = nil end)

RegisterCommand('bill', function(source, args)
    local function say(text, kind)
        if source == 0 then print(text) else exports.qbx_core:Notify(source, text, kind or 'error') end
    end
    local player, target = exports.qbx_core:GetPlayer(source), exports.qbx_core:GetPlayer(tonumber(args[1]))
    local amount = math.tointeger(tonumber(args[2]))
    local job = player and player.PlayerData.job
    if not player then return say('Only for players') end
    if not BILLING_JOBS[job.name] then return say('Your job does not send bills') end
    if not job.onduty then return say('You are not on duty') end
    if not target then return say('Use /bill <player ID> <amount> <reason>') end
    if target.PlayerData.source == source then return say('You cannot bill yourself') end
    if not amount or amount < 1 or amount > MAX_BILL then return say(('The amount must be from 1 to %d'):format(MAX_BILL)) end
    local reason = plain(table.concat(args, ' ', 3), 160)
    local id = exports.sky_phone:CreateInvoice({
        recipientSource = target.PlayerData.source, issuerSource = source, issuerAccount = job.name, issuerLabel = job.label,
        title = reason ~= '' and reason or job.label, amount = amount,
    })
    if not id then return say('The bill was not sent') end
    say('Bill sent', 'success')
    exports.qbx_core:Notify(target.PlayerData.source, ('You got a bill of $%d. Pay it in Billing on your phone'):format(amount), 'inform')
end, false)
