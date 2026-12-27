-- The items of this server, in ox_inventory's format (see sare/inventory.lua).
-- `hunger` and `thirst` are what one item gives back when it is used.
return {
    ['money'] = { label = 'Money' },
    ['phone'] = { label = 'Phone', weight = 190, stack = false },
    ['id_card'] = { label = 'ID card', weight = 5, stack = false },
    ['driver_license'] = { label = 'Driver license', weight = 5, stack = false },
    ['weaponlicense'] = { label = 'Weapon license', weight = 5, stack = false },
    ['water'] = { label = 'Water', weight = 500, thirst = 35 },
    ['sandwich'] = { label = 'Sandwich', weight = 200, hunger = 35 },
    ['bandage'] = { label = 'Bandage', weight = 115 },
    ['lockpick'] = { label = 'Lockpick', weight = 160 },
    ['repairkit'] = { label = 'Repair kit', weight = 2500 },
    ['radio'] = { label = 'Radio', weight = 1000, stack = false },
}
