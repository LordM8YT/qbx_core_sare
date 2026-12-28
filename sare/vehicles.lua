-- The vehicles players can own in SARE, in place of GTA V's in shared/vehicles.lua.
-- The models are the ones of the map's content pack (`vehicles` in its
-- content.json). Add your own cars here with the same fields.

---@type table<string, Vehicle>
local vehicles = {
    compact = { name = 'Compact', brand = 'Vanterra', price = 4500, category = 'compacts' },
    sedan = { name = 'Sedan', brand = 'Vanterra', price = 9000, category = 'sedans' },
    pickup = { name = 'Pickup', brand = 'Vanterra', price = 14000, category = 'vans' },
    suv = { name = 'SUV', brand = 'Vanterra', price = 16500, category = 'suvs' },
    sports = { name = 'Sports', brand = 'Vanterra', price = 42000, category = 'sports' },
    taxi = { name = 'Taxi', brand = 'Vanterra', price = 12000, category = 'service' },
    towtruck = { name = 'Tow Truck', brand = 'Vanterra', price = 30000, category = 'utility' },
    police = { name = 'Police Cruiser', brand = 'Vanterra', price = 35000, category = 'emergency' },
    ambulance = { name = 'Ambulance', brand = 'Vanterra', price = 35000, category = 'emergency' },
}

for model, vehicle in pairs(vehicles) do
    vehicle.model = model
    vehicle.type = 'automobile'
    vehicle.hash = joaat(model)
end

return vehicles
