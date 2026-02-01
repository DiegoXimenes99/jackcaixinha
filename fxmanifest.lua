fx_version 'cerulean'
game 'gta5'

author 'SeuNome'
description 'Sistema de roubo de caixinhas com QBCore, ox_target e ox_inventory + bl_ui'
version '1.0.1'

-- Scripts compartilhados
shared_scripts {
    'config.lua'
}

-- Scripts do servidor
server_scripts {
    'server.lua'
}

-- Scripts do cliente
client_scripts {
    'client.lua'
}

-- Dependências essenciais
dependencies {
    'qb-core',
    'ox_inventory',
    'ox_target',
    'ox_lib',
    'bl_ui',
    'ps-dispatch'
}
