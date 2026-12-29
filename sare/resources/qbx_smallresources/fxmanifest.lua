-- The parts of Qbox's own qbx_smallresources that do something in SARE. The
-- others turn off GTA V's traffic police, idle camera, pickups and the like.
fx_version 'cerulean'
game 'gta5'

name 'qbx_smallresources'
description 'Collection of small scripts'
repository 'https://github.com/Qbox-project/qbx_smallresources'
version '0.3.0'

ox_lib 'locale'

shared_scripts {
    '@ox_lib/init.lua',
    '@qbx_core/modules/lib.lua'
}

client_scripts {
    '@qbx_core/modules/playerdata.lua',
    'qbx_consumables/client.lua',
    'qbx_tackle/client.lua'
}

server_scripts {
    'qbx_consumables/server.lua',
    'qbx_tackle/server.lua'
}

files {
    'locales/*.json',
    '**/config.json',
    '**/config.lua'
}

dependencies {
    'ox_lib',
    'qbx_core'
}

lua54 'yes'
use_experimental_fxv2_oal 'yes'
