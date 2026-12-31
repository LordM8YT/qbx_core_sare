-- Character selection on SARE: client/character.lua with menus and dialogs only.
-- SARE has no scripted cameras or GTA V ped models, so there is no preview.

local config = require 'config.client'.characters

if config.useExternalCharacters then return end

local chooseCharacter
local asking = 0 -- how many answers from the server the menus wait for

---@param name string
---@return any ... nothing when the server failed to answer
local function ask(name, ...)
    asking = asking + 1
    local answer = table.pack(pcall(lib.callback.await, name, false, ...))
    asking = asking - 1
    if answer[1] then return table.unpack(answer, 2, answer.n) end
    lib.print.error(answer[2])
end

---@param isNew? boolean
local function enterWorld(isNew)
    TriggerServerEvent('qbx_core:server:sareSpawn', isNew)
    TriggerServerEvent('QBCore:Server:OnPlayerLoaded')
    TriggerEvent('QBCore:Client:OnPlayerLoaded')
    if isNew then TriggerEvent('qb-clothes:client:CreateFirstCharacter') end
end

---@param text string
---@return boolean
local function isAllowed(text)
    local words = { string.strsplit(' ', text) }
    if #words > 5 or config.profanityWords[text:lower()] then return false end
    for i = 1, #words do
        if config.profanityWords[words[i]:lower()] then return false end
    end
    return true
end

---@param text string letters such as ø are bytes from 128 up, and stay as typed
---@return string
local function capitalize(text)
    return (text:gsub("([%w\128-\255])([%w'\128-\255]*)", function(first, rest) return first:upper() .. rest:lower() end))
end

---@param date string YYYY-MM-DD
---@return boolean
local function isValidDate(date)
    local month, day = date:match('^%d%d%d%d%-(%d%d)%-(%d%d)$')
    month, day = tonumber(month), tonumber(day)
    return month ~= nil and month >= 1 and month <= 12 and day >= 1 and day <= 31
        and date >= config.dateMin and date <= config.dateMax
end

---@return table? registration nil when the player closed the dialog
local function askForRegistration()
    local values = {}
    while true do
        values = lib.inputDialog(locale('info.character_registration_title'), {
            { type = 'input', required = true, label = locale('info.first_name'), default = values[1] },
            { type = 'input', required = true, label = locale('info.last_name'), default = values[2] },
            { type = 'input', required = true, label = locale('info.nationality'), default = values[3] },
            {
                type = 'select', required = true, label = locale('info.gender'), default = values[4],
                options = { { value = locale('info.char_male') }, { value = locale('info.char_female') } },
            },
            {
                type = 'date', required = true, label = locale('info.birth_date'), format = config.dateFormat, returnString = true,
                default = values[5] or config.dateMax,
            },
        })
        if not values then return end

        if not (isAllowed(values[1]) and isAllowed(values[2]) and isAllowed(values[3])) then
            Notify(locale('error.no_match_character_registration'), 'error', 10000)
        elseif not isValidDate(values[5]) then
            Notify(('%s: %s, %s to %s'):format(locale('info.birth_date'), config.dateFormat, config.dateMin, config.dateMax), 'error', 10000)
        else
            return {
                firstname = capitalize(values[1]),
                lastname = capitalize(values[2]),
                nationality = capitalize(values[3]),
                gender = values[4] == locale('info.char_male') and 0 or 1,
                birthdate = values[5],
            }
        end
    end
end

local function createCharacter()
    local registration = askForRegistration()
    if not registration then return chooseCharacter() end

    if ask('qbx_core:server:createCharacter', registration) then
        return enterWorld(true)
    end
    Notify(locale('error.character_create_failed'), 'error')
    chooseCharacter()
end

---@param character PlayerEntity
local function deleteCharacter(character)
    local answer = lib.alertDialog({
        header = locale('info.delete_character'),
        content = locale('info.confirm_delete'),
        cancel = true,
    })
    if answer == 'confirm' then
        local deleted = ask('qbx_core:server:deleteCharacter', character.citizenid)
        Notify(deleted and locale('success.character_deleted') or locale('error.character_delete_failed'), deleted and 'success' or 'error')
    end
    chooseCharacter()
end

function chooseCharacter()
    local characters, amount = ask('qbx_core:server:getCharacters')
    if not characters then return end -- the loop below tries again

    local options = {}
    for i = 1, amount do
        local character = characters[i]
        if character then
            local name = ('%s %s'):format(character.charinfo.firstname, character.charinfo.lastname)
            local id = 'qbx_core_character_' .. i
            options[i] = {
                title = name,
                description = ('%s, %s\nCash %s, bank %s'):format(character.job.label, character.job.grade.name,
                    lib.math.groupdigits(character.money.cash), lib.math.groupdigits(character.money.bank)),
                menu = id,
            }
            lib.registerContext({
                id = id,
                title = name,
                canClose = false,
                menu = 'qbx_core_characters',
                options = {
                    {
                        title = locale('info.play'),
                        description = locale('info.play_description', name),
                        onSelect = function()
                            ask('qbx_core:server:loadCharacter', character.citizenid)
                            enterWorld()
                        end,
                    },
                    config.enableDeleteButton and {
                        title = locale('info.delete_character'),
                        description = locale('info.delete_character_description', name),
                        onSelect = function() deleteCharacter(character) end,
                    } or nil,
                },
            })
        else
            options[i] = { title = locale('info.multichar_new_character', i), onSelect = createCharacter }
        end
    end

    lib.registerContext({ id = 'qbx_core_characters', title = locale('info.multichar_title'), canClose = false, options = options })
    lib.showContext('qbx_core_characters')
end

RegisterNetEvent('qbx_core:client:playerLoggedOut', function()
    if GetInvokingResource() then return end -- Make sure this can only be triggered from the server
    chooseCharacter()
end)

CreateThread(chooseCharacter)

-- Without a character a player can do nothing, so the menu comes back if it is
-- gone: after an error, or when the player held Esc, which closes any page.
CreateThread(function()
    local gone = 0
    while true do
        Wait(1000)
        gone = (QBX.IsLoggedIn or asking > 0 or IsNuiFocused()) and 0 or gone + 1
        if gone >= 5 then
            gone = 0
            -- What was open closes, and leads back to the menu by itself.
            lib.closeInputDialog()
            lib.closeAlertDialog()
            Wait(500)
            if not QBX.IsLoggedIn and asking == 0 and not IsNuiFocused() then CreateThread(chooseCharacter) end
        end
    end
end)
