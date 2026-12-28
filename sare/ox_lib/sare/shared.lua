-- resource/init.lua refuses to start without ox_lib's built web page. SARE does
-- not use it, so ox_lib can come from its source code as well.
local loadResourceFile = LoadResourceFile

function LoadResourceFile(resource, file)
    return file == 'web/build/index.html' and '' or loadResourceFile(resource, file)
end

-- Older games stop at an error further down, which players only see with F8.
if not IsDuplicityVersion() and not (debug and debug.getinfo) then
    UI.showTextUI('This server needs SARE 0.65.0 or newer. Close the game, open SARE Client and let it update.')
end
