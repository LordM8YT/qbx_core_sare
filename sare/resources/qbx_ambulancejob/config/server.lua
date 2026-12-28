-- qbx_ambulancejob's config/server.lua without Renewed-Banking, whose licence
-- does not allow it here. Copied over the original by sare/install-vps.sh.
return {
    doctorCallCooldown = 1, -- Time in minutes for cooldown between doctors calls
    wipeInvOnRespawn = true, -- Enable to disable removing all items from player on respawn
    depositSociety = function() end, -- there are no company accounts yet
}
