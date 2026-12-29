-- The weather and the clock, for admins: /weather rain, /time 14, and the events that
-- qbx_adminmenu sends. Without a value the server's own weather and clock run on.

---@type table<string, string?> what SARE makes of GTA V's weather; anything else is clear
local kinds = {
    foggy = 'fog', smog = 'fog', fog = 'fog',
    overcast = 'cloudy', clouds = 'cloudy', cloudy = 'cloudy', clearing = 'cloudy',
    rain = 'rain', thunder = 'rain',
}

---@param weather string?
local function setWeather(weather)
    SetWorldWeather(weather and (kinds[weather:lower()] or 'clear'))
end

---@param hour string | integer | nil
local function setTime(hour)
    hour = tonumber(hour)
    SetWorldHour(hour and math.floor(hour) % 24 or nil)
end

for name, set in pairs({ setWeather = setWeather, setTime = setTime }) do
    RegisterNetEvent('qb-weathersync:server:' .. name, function(value)
        if type(value) ~= 'string' or not IsPlayerAceAllowed(source, 'admin') or not IsOptin(source) then return end
        set(value)
    end)
end

lib.addCommand('weather', {
    help = 'Changes the weather',
    params = { { name = 'weather', type = 'string', help = 'clear, cloudy, rain or fog. Nothing lets it change by itself', optional = true } },
    restricted = 'group.admin',
}, function(_, args) setWeather(args.weather) end)

lib.addCommand('time', {
    help = 'Stops the clock at an hour',
    params = { { name = 'hour', type = 'number', help = '0 to 23. Nothing lets it run', optional = true } },
    restricted = 'group.admin',
}, function(_, args) setTime(args.hour) end)
