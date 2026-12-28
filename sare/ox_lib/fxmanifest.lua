-- ox_lib's manifest for a SARE server. Copy this folder over ox_lib
-- (see sare/README.md in qbx_core_sare). The server part is ox_lib's own;
-- on the client, sare/client.lua replaces the parts that need NUI.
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

files {
    'init.lua',
    'sare/natives.lua',
    'imports/**/client.lua',
    'imports/**/shared.lua',
    'locales/*.json',
}

shared_script 'sare/shared.lua'
shared_script 'resource/init.lua'
shared_script 'resource/callbacks/shared.lua'
shared_script 'resource/version/shared.lua'

client_scripts {
    'sare/client.lua',
    'sare/vehicle.lua',
}

server_scripts {
    'imports/callback/server.lua',
    'imports/getFilesInDirectory/server.lua',
    'resource/**/server.lua',
    'resource/**/server/*.lua',
    'sare/vehicle.lua',
}
