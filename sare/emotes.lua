-- Stands in for scully_emotemenu, whose emotes are GTA V animations. Scripts that
-- start one around a progress bar run on, and the player stands still.
for _, name in ipairs({ 'playEmote', 'playEmoteByCommand', 'cancelEmote' }) do
    exports(name, function() end)
end
