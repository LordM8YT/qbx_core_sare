-- qbx_scoreboard's config/server.lua without Qbox's robberies, which do not run on
-- SARE yet. Copied over the original by sare/install-vps.sh. A resource can add its
-- own: exports.qbx_scoreboard:RegisterActivity('myrobbery', { label = 'My Robbery', minimumPolice = 2 })
return {
    illegalActions = {}
}
