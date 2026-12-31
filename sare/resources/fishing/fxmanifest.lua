-- Fishing in Port Meridian: from the pier, the marina, the quays and the beach.
-- Written for this server.
fx_version 'cerulean'
game 'gta5'

name 'fishing'
description 'Fishing, a log of catches, a fish buyer and buried treasure'
version '1.0.0'

shared_script '@ox_lib/init.lua'
client_script 'client/main.lua'
server_script 'server/main.lua'

ui_page 'web/index.html'

files {
    'config/shared.lua',
    'web/index.html',
    'web/style.css',
    'web/app.js',
    'web/fonts/*.ttf',
}

dependencies {
    'ox_lib',
    'qbx_core',
    'ox_inventory',
}

lua54 'yes'
use_experimental_fxv2_oal 'yes'
