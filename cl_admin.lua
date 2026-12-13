local admin = {}
ForgeCraftingAdmin = admin

local root = 'forge-crafting:admin'
local menus = {}
local ui = pr_lib
local host

function admin.hosted()
    return host and host.active()
end

function admin.bindMenu(event, open)
    menus[event] = open
    RegisterNetEvent(event, function(...)
        if not admin.hosted() then open(...) end
    end)
end

function admin.open(event, ...)
    return menus[event](...)
end

local function menuId(id)
    return admin.hosted() and (root .. ':' .. id) or id
end

function admin.registerContext(context)
    if admin.hosted() then
        context.id = menuId(context.id)
        context.menu = context.menu and context.menu ~= 'menu_crafting' and menuId(context.menu) or nil
    end
    return ui.registerContext(context)
end

function admin.showContext(id)
    return ui.showContext(menuId(id))
end

function admin.inputDialog(...)
    return ui.inputDialog(...)
end

function admin.alertDialog(...)
    return ui.alertDialog(...)
end

function admin.notify(message, severity)
    return host and host.notify(message, severity == 'inform' and 'info' or severity)
end

function admin.world(fn, ...)
    if host then return host.world(fn, ...) end
    return fn(...)
end

local function request(route, ...)
    local session = host.session()
    if not session then return false, 'A sessão do Forge Boss foi encerrada.' end
    local ok, results = pcall(function(...)
        return table.pack(pr_lib.callback.await('forge-crafting:bossAdmin', 10000, session, route, ...))
    end, ...)
    if not ok or results.n == 0 then return false, 'O Crafting não respondeu.' end
    return table.unpack(results, 1, results.n)
end

function admin.call(route, done, ...)
    if not admin.hosted() then return pr_lib.callback.trigger(route, done, ...) end
    return done(request(route, ...))
end

function admin.write(route, ...)
    if not admin.hosted() then
        TriggerServerEvent(route, ...)
        return true
    end
    local ok, reason = request(route, ...)
    if ok ~= true then admin.notify(reason or 'Não foi possível salvar a alteração.', 'error') end
    return ok == true
end

assert(pr_lib.addExports('ForgeBossContext', function(packet, publish)
    if GetInvokingResource() ~= 'forge-boss' or type(packet) ~= 'table' then return { error = 'no_permission' } end
    if packet.op == 'open' and (IsBenchDuiActive() or pr_lib.getOpenContextMenu()) then
        return { error = 'plugin_busy' }
    end
    if not host then
        local create = pr_lib.load('@forge-boss/context_adapter', nil, true)
        if not create then return { error = 'plugin_unavailable' } end
        host = create(root, function() admin.open('forge-crafting:EditMenu') end)
        ui = host
    end
    return host.handle(packet, publish)
end))
