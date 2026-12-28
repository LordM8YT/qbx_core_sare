-- qbx_scrapyard's config/client.lua with places at Big Lou Scrap in Port Meridian
-- (sare-rp-meridian). Copied over the original by sare/install-vps.sh.
return {
    useTarget = false,
    debugPoly = false,
    useBlips = true,
    locations = {
        main = {
            coords = vec4(3227.6, -1445.4, 12.0, 0.0), -- the door of the office hut
            blipName = 'Scrap Yard',
            blipIcon = 380,
            pedModel = 'a_m_m_hillbilly_01'
        },
        deliver = {
            coords = vec3(3284.0, -1434.0, 12.4), -- inside the gate, below the crane
            blipName = 'Scrap Yard Delivery',
            blipIcon = 810,
        }
    }
}
