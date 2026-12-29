-- MISPRINT, the print shop at Harbor Avenue in Port Meridian: honest work at the
-- counter, posters of your own, and counterfeit money behind a shelf. Written for
-- this server.
fx_version 'cerulean'
game 'gta5'

name 'misprint'
description 'Print shop job, posters and counterfeit money'
version '2.0.0'

shared_script '@ox_lib/init.lua'
client_script 'client/main.lua'
server_script 'server/main.lua'

ui_page 'web/index.html'

files {
    'config/shared.lua',
    'config/art.lua',
    'web/index.html',
    'web/style.css',
    'web/art.js',
    'web/games.js',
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
