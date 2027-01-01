-- qbx_pawnshop's config/shared.lua with the pawn shop in Port Meridian
-- (sare-rp-meridian). Copied over the original by sare/install-vps.sh.
return {
    pawnLocation = {
        {
            coords = vector3(3102.4, -1632.2, 8.4), -- the door of Pawn & Loan on Harbor Avenue
            size = vector3(1.8, 1.8, 3.0),
            heading = 0.0,
            debugPoly = false,
            distance = 3.0
        }
    },
    pawnItems = {
        {
            item = 'goldchain',
            price = math.random(50, 100)
        },
        {
            item = 'diamond_ring',
            price = math.random(50, 100)
        },
        {
            item = 'rolex',
            price = math.random(50, 100)
        },
        {
            item = '10kgoldchain',
            price = math.random(50, 100)
        },
        {
            item = 'small_tv',
            price = math.random(150, 250)
        },
        {
            item = 'microwave',
            price = math.random(60, 120)
        },
        {
            item = 'toaster',
            price = math.random(20, 50)
        },
        {
            item = 'electronickit',
            price = math.random(50, 100)
        },
        {
            item = 'radio',
            price = math.random(50, 100)
        },
        {
            item = 'cryptostick',
            price = math.random(50, 100)
        },
        {
            item = 'tablet',
            price = math.random(50, 100)
        },
        {
            item = 'iphone',
            price = math.random(50, 100)
        },
        {
            item = 'samsungphone',
            price = math.random(50, 100)
        },
        {
            item = 'laptop',
            price = math.random(50, 100)
        }
    },
    meltingItems = { -- meltTime is amount of time in minutes per item
        {
            item = 'goldchain',
            rewards = {
                {
                    item = 'goldbar',
                    amount = 2
                }
            },
            meltTime = 0.15
        },
        {
            item = 'diamond_ring',
            rewards = {
                {
                    item = 'diamond',
                    amount = 1
                },
                {
                    item = 'goldbar',
                    amount = 1
                }
            },
            meltTime = 0.15
        },
        {
            item = 'rolex',
            rewards = {
                {
                    item = 'diamond',
                    amount = 1
                },
                {
                    item = 'goldbar',
                    amount = 1
                },
                {
                    item = 'electronickit',
                    amount = 1
                }
            },
            meltTime = 0.15
        },
        {
            item = '10kgoldchain',
            rewards = {
                {
                    item = 'diamond',
                    amount = 5
                },
                {
                    item = 'goldbar',
                    amount = 1
                }
            },
            meltTime = 0.15
        },
    }
}
