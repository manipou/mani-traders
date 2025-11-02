fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'ManiMods'
description 'Trader System'
version '1.0.0'

ui_page 'web/build/index.html'

client_scripts {
    'client/*.lua',
}

server_scripts {   
    'server/*.lua',
}

shared_scripts {
    '@ox_lib/init.lua',
}

files {
    'config.lua',
    'locales/*.json',
    'web/build/index.html',
    'web/build/**/*'
}