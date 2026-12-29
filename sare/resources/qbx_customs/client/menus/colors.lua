-- In place of Qbox's own: SARE's cars have one paint. Neon, tinted windows,
-- coloured smoke and the rest are GTA V's.
local config = require 'config.client'

-- They change with the light in GTA V, or shine like metal.
config.paints.Chameleon = nil
config.paints.Metal = nil

ColorsLastIndex = 1

local menu = {
    id = 'customs-colors',
    title = locale('menus.colors.cosmetics_colors'),
    canClose = true,
    disableInput = false,
    position = 'top-left',
    options = {
        {
            label = locale('menus.colors.primary'),
            close = true,
            args = { menu = 'client.menus.paint', menuArgs = { true } },
        },
    },
}

menu.onClose = function() lib.showMenu(mainMenuId, mainLastIndex) end

return function()
    lib.registerMenu(menu, function(_, _, args)
        lib.showMenu(require(args.menu)(table.unpack(args.menuArgs)), 1)
    end)
    return menu.id
end
