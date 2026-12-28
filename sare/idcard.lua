-- Stands in for qbx_idcard, which shows cards on a web page (NUI). The card is an
-- ordinary item with the holder's details in its metadata.
-- Usage: exports.qbx_idcard:CreateMetaLicense(source, 'id_card')

---@param source Source
---@param cards string | string[]
---@return boolean given every card was given
exports('CreateMetaLicense', function(source, cards)
    local player = GetPlayer(source)
    if not player then return false end

    local info = player.PlayerData.charinfo
    local given = true
    for _, card in ipairs(type(cards) == 'table' and cards or { cards }) do
        given = exports.ox_inventory:AddItem(source, card, 1, {
            citizenid = player.PlayerData.citizenid,
            firstname = info.firstname,
            lastname = info.lastname,
            birthdate = info.birthdate,
            nationality = info.nationality,
        }) and given
    end
    return given
end)
