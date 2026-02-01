Config = {}

-- Jobs da polícia para receber o dispatch
Config.PoliceJobs = {'police', 'sheriff', 'state'}

-- Props das caixinhas no mapa
Config.CaixaProps = {
    GetHashKey("prop_till_01"),
    GetHashKey("prop_till_02"),
    GetHashKey("prop_till_03"),
    GetHashKey("prop_till_04")
}


-- Recompensa
Config.Recompensa = {
    tipo = "money",      -- "money" ou "item"
    item = "black_money",      -- item a receber se tipo = item
    min = 1000,           -- mínimo
    max = 2500            -- máximo
}

-- Tempo da progressbar
Config.Progress = {
    duracao = 1000,                      -- em ms
    texto = "Você esta roubando a caxinha..."       -- mensagem
}

-- SkillCheck do ox_lib
Config.SkillCheck = {
    dificuldades = { 'easy', 'medium'},
    teclas = { 'w', 'a', 's', 'd' }
}

-- Cooldown por caixinha (em segundos)
Config.Cooldown = 60  
