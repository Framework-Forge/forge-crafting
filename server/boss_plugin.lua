local boss = 'forge-boss'
local resource = GetCurrentResourceName()
local connected = false

local function register()
    if connected or GetResourceState(boss) ~= 'started' or GetResourceState(resource) ~= 'started' then return end

    local called, registered, reason = pcall(function()
        return exports[boss]:RegisterPlugin({
            id = 'forge-crafting', label = 'Forge Crafting', icon = 'bi-hammer',
            category = 'inventario', categoryLabel = 'Inventário',
            description = 'Gerencie bancadas, modelos DUI, receitas e o visual do Crafting.',
            requiredPerms = ForgeCraftingAdminAces,
            context = { handler = 'ForgeBossContext' },
        })
    end)

    if called and registered then
        connected = true
        print('[forge-crafting] Plugin registrado no Forge Boss.')
    else
        print(('[forge-crafting] Plugin do Boss indisponível: %s'):format(tostring(reason or registered)))
    end
end

AddEventHandler('forge-boss:server:pluginsReady', register)
AddEventHandler('onServerResourceStart', function(name)
    if name == resource or name == boss then register() end
end)
AddEventHandler('onResourceStop', function(name)
    if name == boss then connected = false end
end)
