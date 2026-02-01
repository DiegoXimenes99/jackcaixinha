local QBCore = exports['qb-core']:GetCoreObject()
local caixasRoubadas = {} -- para controlar cooldown de cada caixinha

-- Função para chamar a polícia
local function chamarPolicia()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local street1, street2 = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local streetName = GetStreetNameFromHashKey(street1)

    if street2 ~= 0 then
        streetName = streetName .. " / " .. GetStreetNameFromHashKey(street2)
    end

    exports["ps-dispatch"]:CustomAlert({
        coords = coords,
        job = Config.PoliceJobs,
        message = 'Assalto caixinha',
        dispatchCode = '10-90',
        firstStreet = streetName,
        description = 'Roubo a caixinha',
        radius = 0,
        sprite = 628,
        color = 1,
        scale = 1.0,
        length = 3,
    })
end

-- Função para iniciar o roubo
local function iniciarRoubo(entity)
    local ped = PlayerPedId()
    local networkId = NetworkGetNetworkIdFromEntity(entity)

    -- Verifica cooldown
    if caixasRoubadas[networkId] and (GetGameTimer() - caixasRoubadas[networkId]) < (Config.Cooldown * 1000) then
        local restante = math.ceil((Config.Cooldown * 1000 - (GetGameTimer() - caixasRoubadas[networkId])) / 1000)
        QBCore.Functions.Notify("Esta caixinha está em cooldown por "..restante.."s", "error")
        print("DEBUG: Caixinha "..networkId.." em cooldown. Restante: "..restante.."s") -- Debug
        return
    end

    -- Checa lockpick
    if exports.ox_inventory:Search('count', 'lockpick') < 1 then
        QBCore.Functions.Notify("Você não tem uma lockpick!", "error")
        return
    end

    -- Marca cooldown IMEDIATAMENTE para evitar spam
    caixasRoubadas[networkId] = GetGameTimer()
    print("DEBUG: Cooldown marcado para caixinha "..networkId.." às "..GetGameTimer()) -- Debug

    -- Congela jogador
    FreezeEntityPosition(ped, true)

    -- Função para descongelar com segurança
    local function descongelar()
        if FreezeEntityPosition then
            FreezeEntityPosition(ped, false)
        end
        ClearPedTasks(ped)
    end

    -- Animação de roubo
    local dict = "anim@heists@money_grab@duffel"
    local anim = "loop"
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do Wait(10) end
    TaskPlayAnim(ped, dict, anim, 2.0, 2.0, -1, 49, 0, false, false, false)

    -- Progressbar usando QBCore (funcional)
    QBCore.Functions.Progressbar("roubar_caixa", "Roubando caixinha...", Config.Progress.duracao, false, true,
    {
        disableMovement = true,
        disableCombat = true,
        disableCarMovement = true,
        disableMouse = false,
        disableSprint = true,
    }, {}, {}, {}, function()
        -- Callback quando termina o progressbar
        
        -- Minigame / SkillCheck (apenas easy e medium)
        local sucesso = exports['bl_ui']:Progress(1, 85) -- 1 iteração, dificuldade 50
        descongelar()

        -- Remove lockpick sempre
        TriggerServerEvent("caixinha:removerLockpick")

        if sucesso then
            TriggerServerEvent("caixinha:sucessoRoubo")
            -- Chama a polícia quando o roubo é bem-sucedido
            chamarPolicia()
        else
            QBCore.Functions.Notify("Você falhou e quebrou a lockpick!", "error")
        end

    end, function()
        -- Callback se o jogador cancelar
        descongelar()
        QBCore.Functions.Notify("Roubo cancelado", "error")
        -- Se cancelar, remove o cooldown para permitir tentar novamente
        caixasRoubadas[networkId] = nil
    end)
end

CreateThread(function()
    for _, prop in ipairs(Config.CaixaProps) do
        exports.ox_target:addModel(prop, {
            {
                name = 'roubar_caixinha',
                icon = 'fa-solid fa-sack-dollar',
                label = 'Roubar Caixinha',
                distance = 1.5,
                onSelect = function(data)
                    iniciarRoubo(data.entity)
                end
            }
        })
    end
end)

-- Comando de teste para prism_uipack
RegisterCommand('testprogress', function()
    print("Testando prism_uipack...")
    
    -- Testa se o prism_uipack está disponível
    if GetResourceState('prism_uipack') ~= 'started' then
        print("prism_uipack não está rodando")
        return
    end
    
    -- Testa diferentes exports
    local exports_to_try = {'progressBar', 'ProgressBar', 'Progress', 'progress'}
    
    for _, exportName in ipairs(exports_to_try) do
        print("Tentando export: " .. exportName)
        local success, result = pcall(function()
            return exports.prism_uipack[exportName]({
                label = "Teste prism_uipack",
                duration = 3000,
                canCancel = true,
                disable = {
                    move = true,
                    car = true,
                    combat = true
                }
            })
        end)
        
        if success then
            print("SUCCESS: Export " .. exportName .. " funcionou!")
            return
        else
            print("ERRO: Export " .. exportName .. " falhou: " .. tostring(result))
        end
    end
    
    print("Nenhum export do prism_uipack funcionou")
end, false)