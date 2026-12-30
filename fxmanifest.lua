fx_version 'cerulean'
game 'gta5'

name 'qbx_core'
description 'The core resource for the Qbox Framework'
repository 'https://github.com/LordM8YT/qbx_core_sare'
version '1.25.0'

ox_lib 'locale'

shared_scripts {
    '@ox_lib/init.lua',
    'modules/lib.lua',
    'shared/locale.lua',
    'shared/functions.lua',
}

client_scripts {
    'sare/client-natives.lua',
    'client/main.lua',
    'client/groups.lua',
    'client/functions.lua',
    'client/loops.lua',
    'client/events.lua',
    'sare/character.lua',
    'sare/clockin.lua',
    'sare/emotes.lua',
    'sare/streets.lua',
    'bridge/qb/client/main.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'sare/natives.lua',
    'server/motd.lua',
    'server/main.lua',
    'server/groups.lua',
    'server/functions.lua',
    'server/player.lua',
    'server/events.lua',
    'server/commands.lua',
    'server/loops.lua',
    'server/character.lua',
    'server/vehicle-persistence.lua',
    'sare/clockin-server.lua',
    'sare/idcard.lua',
    'sare/jail.lua',
    'sare/society.lua',
    'sare/spawn.lua',
    'sare/vehicles-server.lua',
    'sare/weather.lua',
    'bridge/qb/server/main.lua',
}

files {
    'modules/*.lua',
    'data/*.lua',
    'shared/gangs.lua',
    'shared/items.lua',
    'shared/jobs.lua',
    'shared/locations.lua',
    'shared/main.lua',
    'sare/vehicles.lua',
    'shared/weapons.lua',
    'bridge/qb/client/functions.lua',
    'bridge/qb/client/drawtext.lua',
    'bridge/qb/client/events.lua',
    'bridge/qb/shared/main.lua',
    'bridge/qb/shared/export-function.lua',
    'config/client.lua',
    'config/shared.lua',
    'locales/*.json'
}

dependencies {
    '/server:10731',
    '/sare:0.83',
    '/onesync',
    'ox_lib',
    'oxmysql',
}

provide 'qb-core'
provide 'qbx_idcard' -- sare/idcard.lua
provide 'qbx_prison' -- sare/jail.lua
provide 'Renewed-Banking' -- sare/society.lua
provide 'scully_emotemenu' -- sare/emotes.lua
lua54 'yes'
use_experimental_fxv2_oal 'yes'