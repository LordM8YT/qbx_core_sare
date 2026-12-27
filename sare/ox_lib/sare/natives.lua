-- FiveM natives that many resources call and SARE does not have, for every
-- resource that includes @ox_lib/init.lua. Only what is missing is filled in, so
-- a newer SARE takes over by itself. Other missing natives still fail with their
-- name, so that nobody searches for a silent error.
-- Licensed like ox_lib: LGPL-3.0-or-later.

if IsDuplicityVersion() then return end

local function nothing() end
local function yes() return true end

-- The game loads the models it draws by itself.
local natives = {
    IsModelValid = yes,
    IsModelInCdimage = yes,
    HasModelLoaded = yes,
    RequestModel = nothing,
    SetModelAsNoLongerNeeded = nothing,
    -- Every blip is a dot of one size
    SetBlipDisplay = nothing,
    SetBlipScale = nothing,
    SetBlipCategory = nothing,
    SetBlipHighDetail = nothing,
}

-- SARE has no local peds. A script's own ped gets a handle, so that the rest of
-- the script (zones, menus) works, but nobody stands there.
local peds, lastPed = {}, -1
local exists = DoesEntityExist
function natives.CreatePed(_, model, x, y, z)
    lastPed -= 1
    peds[lastPed] = true
    lib.print.warn(('ped %s at %.1f, %.1f, %.1f is not shown: SARE has no local peds'):format(model, x, y, z))
    return lastPed
end
function natives.DeletePed(ped) peds[ped] = nil end
for _, name in ipairs({
    'FreezeEntityPosition', 'SetEntityInvincible', 'SetBlockingOfNonTemporaryEvents',
    'TaskStartScenarioInPlace', 'SetPedDefaultComponentVariation',
}) do
    natives[name] = function(entity)
        if not peds[entity] then error(('SARE has no %s for entities of the game'):format(name), 2) end
    end
end

if not CreatePed then
    function DoesEntityExist(entity) return peds[entity] or exists(entity) end
end
for name, fn in pairs(natives) do
    if not _G[name] then _G[name] = fn end
end
