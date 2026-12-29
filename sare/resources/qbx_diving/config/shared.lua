-- Port Meridian: the sea off Palm Shore. Swimmers here stay at the surface, so
-- the corals are picked from it and no diving gear is needed.
return {
    sellLocations = {
        {coords = vec4(1725.00, -1745.00, 7.12, 90.0), model = 'a_m_m_salton_01', zoneDimensions = vec3(5, 5, 4)}
    },
    coralLocations = {
        { -- South of the pier
            blip = vec3(1615.0, -1850.0, 0.0),
            corals = {
                {coords = vec3(1620.0, -1790.0, -0.5), boxDimensions = vec4(6, 6, 6, 0.0)},
                {coords = vec3(1608.0, -1820.0, -0.5), boxDimensions = vec4(6, 6, 6, 0.0)},
                {coords = vec3(1616.0, -1855.0, -0.5), boxDimensions = vec4(6, 6, 6, 0.0)},
                {coords = vec3(1602.0, -1885.0, -0.5), boxDimensions = vec4(6, 6, 6, 0.0)},
                {coords = vec3(1610.0, -1915.0, -0.5), boxDimensions = vec4(6, 6, 6, 0.0)},
            },
            maxHarvestAmount = 4,
        },
        { -- North of the pier
            blip = vec3(1615.0, -1550.0, 0.0),
            corals = {
                {coords = vec3(1615.0, -1610.0, -0.5), boxDimensions = vec4(6, 6, 6, 0.0)},
                {coords = vec3(1604.0, -1580.0, -0.5), boxDimensions = vec4(6, 6, 6, 0.0)},
                {coords = vec3(1612.0, -1550.0, -0.5), boxDimensions = vec4(6, 6, 6, 0.0)},
                {coords = vec3(1620.0, -1520.0, -0.5), boxDimensions = vec4(6, 6, 6, 0.0)},
                {coords = vec3(1628.0, -1485.0, -0.5), boxDimensions = vec4(6, 6, 6, 0.0)},
            },
            maxHarvestAmount = 4,
        },
        { -- Down the beach
            blip = vec3(1650.0, -2025.0, 0.0),
            corals = {
                {coords = vec3(1632.0, -1980.0, -0.5), boxDimensions = vec4(6, 6, 6, 0.0)},
                {coords = vec3(1642.0, -2005.0, -0.5), boxDimensions = vec4(6, 6, 6, 0.0)},
                {coords = vec3(1650.0, -2030.0, -0.5), boxDimensions = vec4(6, 6, 6, 0.0)},
                {coords = vec3(1662.0, -2055.0, -0.5), boxDimensions = vec4(6, 6, 6, 0.0)},
                {coords = vec3(1674.0, -2075.0, -0.5), boxDimensions = vec4(6, 6, 6, 0.0)},
            },
            maxHarvestAmount = 4,
        },
    }
}
