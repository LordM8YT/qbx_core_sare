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
    -- Peds have no will of their own and one look
    SetBlockingOfNonTemporaryEvents = nothing,
    SetPedDefaultComponentVariation = nothing,
}

for name, fn in pairs(natives) do
    if not _G[name] then _G[name] = fn end
end
