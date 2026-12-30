-- Places in Port Meridian to clock in and out, for the jobs whose own scripts have none.
-- Everybody starts off duty. The police, the hospital and the mechanics clock in with
-- their own scripts (`duty` in their config).
local DEPOT = { label = 'the Swiftgull parcel desk', coords = vec3(3134.2, -2175.2, 3.68) }
local CABS = { label = 'the hatch in Sunline Cabs', coords = vec3(2521.4, -2054.8, 6.28) }
local PLACES = {
    taxi = CABS,
    bus = CABS,
    garbage = DEPOT,
    trucker = DEPOT,
    tow = { label = 'the back office of Torque & Sons', coords = vec3(3089.0, -1785.5, 6.28) },
}

local job, zone, blip
local shown

local function hide()
    local _, text = lib.isTextUIOpen()
    if shown and text == shown then lib.hideTextUI() end
    shown = nil
end

local function show()
    shown = job.onduty and '[E] Clock out' or '[E] Clock in'
    lib.showTextUI(shown)
end

local function removeBlip()
    if blip then RemoveBlip(blip) end
    blip = nil
end

---Puts up the place of the player's job, and shows it on the map while they are off duty.
---@param new? Job
local function update(new)
    local place = new and PLACES[new.name]
    local moved = place ~= (job and PLACES[job.name])
    local hint = place and not new.onduty and (moved or not zone)
    job = new
    if moved and zone then
        zone:remove()
        zone = nil
        hide()
    end
    removeBlip()
    if not place then return end

    if zone then
        if shown then show() end
    else
        zone = lib.zones.sphere({
            coords = place.coords + vec3(0.0, 0.0, 0.9),
            radius = 1.4,
            onEnter = show,
            onExit = hide,
            inside = function()
                if not lib.isTextUIOpen() then show() end -- a zone next to it took it down
                if IsControlJustPressed(0, 38) then TriggerServerEvent('QBCore:ToggleDuty') end
            end,
        })
    end
    if job.onduty then return end

    blip = AddBlipForCoord(place.coords.x, place.coords.y, place.coords.z)
    SetBlipSprite(blip, 280)
    SetBlipColour(blip, 5)
    SetBlipScale(blip, 0.7)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName('Clock in')
    EndTextCommandSetBlipName(blip)
    if hint then exports.qbx_core:Notify(('You are off duty. Clock in at %s to work and get paid'):format(place.label), 'inform', 10000) end
end

---Is the player at work? Tells them where to clock in if not.
exports('ClockedIn', function()
    local mine = QBX.PlayerData.job
    if mine and mine.onduty then return true end
    local place = mine and PLACES[mine.name]
    exports.qbx_core:Notify(place and ('Clock in at %s first'):format(place.label) or 'Clock in first', 'error')
    return false
end)

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function() update(QBX.PlayerData.job) end)
RegisterNetEvent('QBCore:Client:OnPlayerUnload', function() update() end)
RegisterNetEvent('QBCore:Client:OnJobUpdate', update)
RegisterNetEvent('QBCore:Client:SetDuty', function(onDuty)
    if not job then return end
    update(lib.table.merge(lib.table.deepclone(job), { onduty = onDuty }))
end)
