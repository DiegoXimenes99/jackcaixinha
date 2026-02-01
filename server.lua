local QBCore = exports['qb-core']:GetCoreObject()

RegisterNetEvent("caixinha:removerLockpick", function()
    local src = source
    exports.ox_inventory:RemoveItem(src, 'lockpick', 1)
end)

RegisterNetEvent("caixinha:sucessoRoubo", function()
    local src = source
    local recompensa = math.random(Config.Recompensa.min, Config.Recompensa.max)

    if Config.Recompensa.tipo == "money" then
        exports.ox_inventory:AddItem(src, Config.Recompensa.item, recompensa)
    else
        exports.ox_inventory:AddItem(src, Config.Recompensa.item, 1)
    end

    TriggerClientEvent('QBCore:Notify', src, "Você roubou "..recompensa.." "..Config.Recompensa.item, "success")
end)
