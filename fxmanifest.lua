fx_version 'cerulean'
game 'gta5'

name 'emergency_tracker'
author 'OpenAI Codex'
description 'Server-authoritative emergency services tracker for QBCore and QBX Core'
version '1.0.0'

lua54 'yes'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'shared/utils.lua'
}

client_scripts {
    'client/blips.lua',
    'client/tracker.lua',
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/database.lua',
    'server/tracker.lua',
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'ox_inventory',
    'oxmysql'
}

