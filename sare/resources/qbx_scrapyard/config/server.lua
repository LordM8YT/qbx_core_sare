-- qbx_scrapyard's config/server.lua with the cars that drive in Port Meridian
-- (sare/vehicles.lua). Copied over the original by sare/install-vps.sh. Each model can be
-- scrapped once an hour.
return {
    items = {
        'metalscrap',
        'plastic',
        'copper',
        'iron',
        'aluminum',
        'steel',
        'glass',
    },
    vehicles = {
        'compact',
        'sedan',
        'pickup',
        'suv',
        'sports',
    }
}
