-- resource/init.lua refuses to start without ox_lib's built web page. SARE does
-- not use it, so ox_lib can come from its source code as well.
local loadResourceFile = LoadResourceFile

function LoadResourceFile(resource, file)
    return file == 'web/build/index.html' and '' or loadResourceFile(resource, file)
end
