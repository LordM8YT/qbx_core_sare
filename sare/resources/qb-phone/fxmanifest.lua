-- qb-phone with its own page and client, and the server side made for SARE.
-- Copied over the original by sare/install-vps.sh, which also applies
-- sare/patches/qb-phone.patch.
fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'qb-phone'
author 'Kakarot, QBCore. Adapted to Qbox on SARE'
description 'Phone with contacts, messages, mail, bank, garage, adverts and services'
version '1.5.0'

shared_scripts {
    'config.lua',
    'apps.lua',
}

client_script 'client.lua'

server_scripts {
    '@ox_lib/init.lua',
    '@qbx_core/modules/lib.lua',
    '@oxmysql/lib/MySQL.lua',
    'server.lua',
}

ui_page 'html/index.html'

files {
    'html/*.html',
    'html/js/*.js',
    'html/img/*.png',
    'html/css/*.css',
    'html/img/backgrounds/*.png',
    'html/img/apps/*.png',
}

dependencies { 'ox_lib', 'oxmysql', 'qbx_core', 'qbx_vehicles' }
