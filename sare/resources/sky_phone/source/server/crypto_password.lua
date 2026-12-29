-- SARE: instead of crypto_password.js, because SARE runs Lua only.
exports('CryptoHashPassword', function(password)
    if type(password) ~= 'string' or #password < 8 or #password > 72 then return nil end
    return GetPasswordHash(password)
end)

exports('CryptoVerifyPassword', function(password, encoded)
    if type(password) ~= 'string' or type(encoded) ~= 'string' then return false end
    return VerifyPasswordHash(password, encoded)
end)

exports('CryptoRandomInt', function(minimum, maximum)
    if math.type(minimum) ~= 'integer' or math.type(maximum) ~= 'integer' or minimum >= maximum then return nil end
    return math.random(minimum, maximum - 1)
end)
