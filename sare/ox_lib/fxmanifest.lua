-- ox_lib's manifest for a SARE server. Copy this folder over ox_lib
-- (see sare/README.md in qbx_core_sare). Everything is ox_lib's own, except the
-- vehicle properties and what stands in for functions SARE does not have.
fx_version 'cerulean'
use_experimental_fxv2_oal 'yes'
lua54 'yes'
game 'gta5'

name 'ox_lib'
author 'Overextended'
version '3.32.3'
license 'LGPL-3.0-or-later'
repository 'https://github.com/communityox/ox_lib'
description 'A library of shared functions to utilise in other resources.'

ui_page 'web/build/index.html'

files {
    'init.lua',
    'resource/settings.lua',
    'sare/natives.lua',
    'imports/**/client.lua',
    'imports/**/shared.lua',
    'web/build/index.html',
    'web/build/**/*',
    'locales/*.json',
}

shared_script 'sare/shared.lua'
shared_script 'resource/init.lua'
shared_script 'resource/callbacks/shared.lua'
shared_script 'resource/version/shared.lua'

client_scripts {
    'resource/client.lua',
    'resource/cache/client.lua',
    'resource/locale/client.lua',
    'resource/zoneCreator/client.lua',
    'resource/interface/client/*.lua',
    'sare/vehicle.lua',
}

server_scripts {
    'imports/callback/server.lua',
    'imports/getFilesInDirectory/server.lua',
    'resource/**/server.lua',
    'resource/**/server/*.lua',
    'sare/vehicle.lua',
}
