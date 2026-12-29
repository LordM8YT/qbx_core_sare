-- The apps on the phone. These need something that does not run on SARE:
-- a camera, houses, crypto, races made by players, and the old police app.
for _, name in ipairs({ 'camera', 'gallery', 'houses', 'crypto', 'racing', 'meos' }) do
    Config.PhoneApplications[name] = nil
end
Config.StoreApps = {}

-- No gaps between those that are left.
local apps = {}
for _, app in pairs(Config.PhoneApplications) do apps[#apps + 1] = app end
table.sort(apps, function(a, b) return a.slot < b.slot end)
for slot, app in ipairs(apps) do app.slot = slot end

-- Jobs that can send bills with /bill, and how much one can be.
Config.BillingJobs = { police = true, ambulance = true, mechanic = true, taxi = true, tow = true }
Config.MaxBill = 100000
