-- MISPRINT, the print shop at Harbor Avenue in Port Meridian: honest work at the
-- counter, and counterfeit money behind a shelf. Written for this server.
fx_version 'cerulean'
game 'gta5'

name 'misprint'
description 'Print shop job and counterfeit money'
version '1.0.0'

shared_script '@ox_lib/init.lua'
client_script 'client/main.lua'
server_script 'server/main.lua'

files {
    'config/shared.lua',
}

dependencies {
    'ox_lib',
    'qbx_core',
    'ox_inventory',
}

lua54 'yes'
use_experimental_fxv2_oal 'yes'
