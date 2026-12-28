-- The client part of ox_lib on SARE. ox_lib draws its interface with a web page
-- (NUI), which SARE does not have, so the same functions call SARE's own `UI`.
-- Options that SARE cannot show (icons, colours, positions) are ignored.
-- Licensed like ox_lib: LGPL-3.0-or-later.

---Same rule as resource/init.lua: other resources reach these as exports.
---@param name string
---@param fn function
local function define(name, fn)
    rawset(lib, name, fn)
    exports(name, fn)
end

-- Cache ----------------------------------------------------------------------

cache.playerId = PlayerId()
cache.serverId = GetPlayerServerId(cache.playerId)
cache.ped = PlayerPedId()
cache.vehicle, cache.seat, cache.weapon = false, false, false

local function setCache(key, value)
    if cache[key] == value then return end
    local old = cache[key]
    cache[key] = value
    TriggerEvent(('ox_lib:cache:%s'):format(key), value, old)
end

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        setCache('playerId', PlayerId())
        setCache('serverId', GetPlayerServerId(PlayerId()))
        setCache('ped', ped)
        -- Only the driver sits in a SARE vehicle
        local vehicle = GetVehiclePedIsIn and GetVehiclePedIsIn(ped, false) or 0
        if vehicle == 0 then vehicle = false end
        if vehicle ~= cache.vehicle then setCache('seat', false) end
        setCache('vehicle', vehicle)
        setCache('seat', vehicle and -1)
        Wait(100)
    end
end)

define('cache', function(key) return cache[key] end)

-- Locale ---------------------------------------------------------------------

local localeKey = GetConvar('ox:locale', 'en')

define('getLocaleKey', function() return localeKey end)
define('setLocale', function(key)
    localeKey = key
    TriggerEvent('ox_lib:setLocale', key)
end)

-- Notifications and text -----------------------------------------------------

local types = { info = 'inform', inform = 'inform', success = 'success', warning = 'warning', error = 'error' }

local function notify(data)
    -- `inform` in older scripts, `status` in lib.defaultNotify
    UI.notify({
        title = data.title,
        description = data.description,
        type = types[data.type or data.status] or 'inform',
        duration = data.duration,
    })
end

define('notify', notify)
define('defaultNotify', notify)
RegisterNetEvent('ox_lib:notify', notify)
RegisterNetEvent('ox_lib:defaultNotify', notify)

local shownText
define('showTextUI', function(text)
    shownText = text
    -- Markdown in ox_lib; SARE shows plain text.
    UI.showTextUI((text:gsub('%*%*(.-)%*%*', '%1'):gsub(' +\n', '\n')))
end)
define('hideTextUI', function()
    shownText = nil
    UI.hideTextUI()
end)
define('isTextUIOpen', function() return shownText ~= nil, shownText end)

-- Context menus --------------------------------------------------------------

---@type table<string, table>
local contexts = {}
local openContext

---Metadata is a hover card and progress a bar in ox_lib. Here they follow the description.
---@param option table
---@return string?
local function describe(option)
    local lines = { option.description }
    if option.progress then lines[#lines + 1] = ('%d%%'):format(math.floor(option.progress + 0.5)) end
    local metadata = option.metadata
    if type(metadata) == 'string' then
        lines[#lines + 1] = metadata
    elseif type(metadata) == 'table' then
        local keys = {}
        for key in pairs(metadata) do keys[#keys + 1] = key end
        table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
        for _, key in ipairs(keys) do
            local value = metadata[key]
            if type(value) == 'table' then
                lines[#lines + 1] = ('%s: %s'):format(value.label, value.value)
            elseif type(key) == 'number' then
                lines[#lines + 1] = tostring(value)
            else
                lines[#lines + 1] = ('%s: %s'):format(key, value)
            end
        end
    end
    return #lines > 0 and table.concat(lines, '\n') or nil
end

local function showContext(id)
    local context = contexts[id]
    if not context then error(('No context menu of id %s found.'):format(id)) end

    local options = {}
    if context.menu then
        options[1] = {
            title = '← Back',
            onSelect = function()
                if context.onBack then context.onBack() end
                showContext(context.menu)
            end,
        }
    end

    local keys = {}
    for key in pairs(context.options) do keys[#keys + 1] = key end
    table.sort(keys, function(a, b)
        if type(a) == type(b) then return a < b end
        return type(a) == 'number'
    end)
    for _, key in ipairs(keys) do
        local option = context.options[key]
        if option then
            local does = option.menu or option.onSelect or option.event or option.serverEvent
            options[#options + 1] = {
                title = option.title or tostring(key),
                description = describe(option),
                disabled = option.disabled or option.readOnly or not does,
                onSelect = function()
                    openContext = nil
                    if option.menu then return showContext(option.menu) end
                    if option.onSelect then option.onSelect(option.args) end
                    if option.event then TriggerEvent(option.event, option.args) end
                    if option.serverEvent then TriggerServerEvent(option.serverEvent, option.args) end
                end,
            }
        end
    end

    UI.registerContext({
        id = id,
        title = context.title,
        canClose = context.canClose,
        options = options,
        onExit = function()
            openContext = nil
            if context.onExit then context.onExit() end
        end,
    })
    openContext = id
    UI.showContext(id)
end

define('showContext', showContext)
define('registerContext', function(context)
    if context.id then
        contexts[context.id] = context
    else
        for _, item in ipairs(context) do contexts[item.id] = item end
    end
end)
define('getOpenContextMenu', function() return openContext end)
define('hideContext', function(onExit)
    local context = contexts[openContext]
    openContext = nil
    UI.hideContext()
    if context and onExit and context.onExit then context.onExit() end
end)

-- lib.registerMenu is the keyboard version of the same list ------------------

local menus = {}

---What is chosen with the arrow keys in ox_lib is a list of its own here.
---@param option table
---@param pick fun(index: integer)
---@param back function
local function showValues(option, pick, back)
    local options = { { title = '← Back', onSelect = back } }
    for i, value in ipairs(option.values) do
        local isTable = type(value) == 'table'
        options[i + 1] = {
            title = tostring(isTable and value.label or value),
            description = isTable and value.description or nil,
            onSelect = function() pick(i) end,
        }
    end
    contexts['menu:values'] = { id = 'menu:values', title = option.label, options = options, onExit = back }
    showContext('menu:values')
end

local function showMenu(id)
    local menu = menus[id]
    if not menu then error(('No menu with id %s was found'):format(id)) end
    local options = {}
    -- Backspace in ox_lib. Escape closes them all.
    if menu.onClose and menu.canClose ~= false then
        options[1] = { title = '← Back', onSelect = function() menu.onClose('Backspace') end }
    end
    for i, option in ipairs(menu.options) do
        local function choose(index)
            if index then
                option.defaultIndex = index
                if menu.onSideScroll then menu.onSideScroll(i, index, option.args) end
            elseif option.checked ~= nil then
                option.checked = not option.checked
                if menu.onCheck then menu.onCheck(i, option.checked, option.args) end
            end
            if menu.cb then menu.cb(i, index or option.defaultIndex, option.args, option.checked) end
            if option.close == false and not openContext then showMenu(id) end
        end
        local label = option.label
        if option.checked ~= nil then label = ('%s: %s'):format(label, option.checked and 'on' or 'off') end
        options[#options + 1] = {
            title = label,
            description = option.description,
            onSelect = function()
                if menu.onSelected then menu.onSelected(i, option.defaultIndex, option.args) end
                if not option.values then return choose() end
                showValues(option, choose, function() showMenu(id) end)
            end,
        }
    end
    contexts['menu:' .. id] = {
        id = 'menu:' .. id,
        title = menu.title,
        options = options,
        canClose = menu.canClose,
        onExit = function() if menu.onClose then menu.onClose('Escape') end end,
    }
    showContext('menu:' .. id)
end

define('registerMenu', function(menu, cb)
    menu.cb = cb
    menus[menu.id] = menu
end)
define('showMenu', showMenu)
define('hideMenu', function(onExit) lib.hideContext(onExit) end)
define('setMenuOptions', function(id, options, index)
    if index then menus[id].options[index] = options else menus[id].options = options end
end)
define('getOpenMenu', function() return openContext and openContext:match('^menu:(.*)') end)

-- The radial menu is a context menu here --------------------------------------

---@type table<string, table>
local radials = {}
---@type table[] items of the first menu
local radialItems = {}
local openRadial
local radialDisabled = false

---@param id string? the first menu without one
---@param back string[]? the menus on the way here; '' is the first
local function showRadial(id, back)
    back = back or {}
    local radial = id and radials[id]
    if id and not radial then error('No radial menu with such id found.') end
    local options = {}
    if #back > 0 then
        options[1] = {
            title = '← Back',
            onSelect = function()
                local to = table.remove(back)
                showRadial(to ~= '' and to or nil, back)
            end,
        }
    end
    for i, item in ipairs(radial and radial.items or radialItems) do
        options[#options + 1] = {
            -- Labels have hard line breaks to fit in a slice
            title = tostring(item.label):gsub('%s*\n%s*', ' '),
            onSelect = function()
                local onSelect, resource = item.onSelect, radial and radial.resource or item.resource
                if item.menu then
                    back[#back + 1] = id or ''
                    showRadial(item.menu, back)
                elseif item.keepOpen then
                    showRadial(id, back)
                else
                    openRadial = nil
                end
                if type(onSelect) == 'string' then
                    exports[resource][onSelect](0, id, i)
                elseif onSelect then
                    onSelect(id, i)
                end
            end,
        }
    end
    openRadial = { id = id, back = back }
    contexts['ox_lib:radial'] = {
        id = 'ox_lib:radial',
        title = radial and 'Menu' or 'Actions',
        options = options,
        onExit = function() openRadial = nil end,
    }
    showContext('ox_lib:radial')
end

local function hideRadial()
    if not openRadial then return end
    openRadial = nil
    if openContext == 'ox_lib:radial' then lib.hideContext() end
end

---Show the menu again when what it shows changed.
local function refreshRadial(id)
    if openRadial and openRadial.id == id then showRadial(id, openRadial.back) end
end

define('registerRadial', function(radial)
    radial.resource = GetInvokingResource()
    radials[radial.id] = radial
    refreshRadial(radial.id)
end)
define('getCurrentRadialId', function() return openRadial and openRadial.id end)
define('hideRadial', hideRadial)
define('addRadialItem', function(items)
    if table.type(items) ~= 'array' then items = { items } end
    for _, item in ipairs(items) do
        item.resource = GetInvokingResource()
        local place = #radialItems + 1
        for i, other in ipairs(radialItems) do
            if other.id == item.id then place = i end
        end
        radialItems[place] = item
    end
    refreshRadial(nil)
end)
define('removeRadialItem', function(id)
    for i, item in ipairs(radialItems) do
        if item.id == id then
            table.remove(radialItems, i)
            return refreshRadial(nil)
        end
    end
end)
define('clearRadialItems', function()
    table.wipe(radialItems)
    refreshRadial(nil)
end)
define('disableRadial', function(state)
    radialDisabled = state
    if state then hideRadial() end
end)
AddEventHandler('onClientResourceStop', function(resource)
    for i = #radialItems, 1, -1 do
        if radialItems[i].resource == resource then table.remove(radialItems, i) end
    end
end)
lib.addKeybind({
    name = 'ox_lib-radial',
    description = 'Open the action menu',
    defaultKey = 'Z',
    onPressed = function()
        if openRadial then return hideRadial() end
        if radialDisabled or openContext or #radialItems == 0 or IsPauseMenuActive() then return end
        showRadial()
    end,
})

-- Dialogs --------------------------------------------------------------------

local dialogOpen = false

---@param heading string
---@param rows (string | table)[]
---@return table? values
define('inputDialog', function(heading, rows)
    if dialogOpen then return end
    dialogOpen = true

    local simple = {}
    for i, row in ipairs(rows) do
        if type(row) == 'string' then row = { type = 'input', label = row } end
        local kind = row.type
        local label = row.label
        if kind == 'slider' then kind = 'number' end
        if kind == 'date' then label = ('%s (%s)'):format(label, type(row.format) == 'string' and row.format or 'DD/MM/YYYY') end
        simple[i] = {
            type = (kind == 'number' or kind == 'checkbox' or kind == 'select') and kind or 'input',
            label = label,
            options = row.options,
            required = row.required,
            -- Dates are often given as `true`, which means today
            default = row.default ~= true and row.default or row.checked,
        }
    end

    local values = UI.inputDialog(heading, simple)
    dialogOpen = false
    -- SARE's list answers with text; the script wants the value it gave
    for i, row in ipairs(values and rows or {}) do
        for _, option in ipairs(type(row) == 'table' and row.type == 'select' and row.options or {}) do
            if type(option) == 'table' and tostring(option.value) == tostring(values[i]) then values[i] = option.value end
        end
    end
    return values
end)

---@param data { header: string, content: string, cancel?: boolean, labels?: { cancel?: string, confirm?: string } }
---@return 'confirm' | 'cancel'
define('alertDialog', function(data)
    local answer = promise.new()
    local labels = data.labels or {}
    local options = {
        { title = labels.confirm or 'Confirm', description = data.content, onSelect = function() answer:resolve('confirm') end },
    }
    if data.cancel then
        options[2] = { title = labels.cancel or 'Cancel', onSelect = function() answer:resolve('cancel') end }
    end
    contexts['ox_lib:alert'] = {
        id = 'ox_lib:alert',
        title = data.header,
        options = options,
        onExit = function() answer:resolve('cancel') end,
    }
    showContext('ox_lib:alert')
    return Citizen.Await(answer)
end)
RegisterNetEvent('ox_lib:alertDialog', function(data) lib.alertDialog(data) end)

-- Progress -------------------------------------------------------------------

local progressing = false

-- What a running bar can keep the player from, by GTA's control numbers.
local blocked = {
    move = { 21, 30, 31, 36 },
    sprint = { 21 },
    car = { 63, 64, 71, 72, 75 },
    mouse = { 1, 2, 106 },
    combat = { 24, 25 },
}

local function progress(data)
    while progressing do Wait(0) end
    progressing = true
    if data.disable then
        CreateThread(function()
            while progressing do
                for what, controls in pairs(blocked) do
                    if data.disable[what] then
                        for _, control in ipairs(controls) do DisableControlAction(0, control, true) end
                    end
                end
                Wait(0)
            end
        end)
    end
    local finished = UI.progressBar({ label = data.label or '', duration = data.duration })
    progressing = false
    return finished
end

define('progressBar', progress)
define('progressCircle', progress)
define('progressActive', function() return progressing ~= false end)
define('cancelProgress', function()
    if not progressing then error('No progress bar is active') end
    UI.cancelProgress()
end)
