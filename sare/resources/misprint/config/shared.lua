-- Places are counted from the middle of the shop's front door (sare/world/place.py
-- puts the building there): x to the right, y into the shop, z up.
local door = vec3(3042.25, -1835.7, 6.26)
local function at(x, y, z) return door + vec3(x, y, z or 0.0) end

return {
    blip = { coords = at(0.0, -2.0), sprite = 77, colour = 8, label = 'Misprint' },
    reach = 1.1, -- metres from a place to press E there

    -- The counter: open to everybody, beside the job they have.
    work = {
        desk = at(3.0, 7.15),
        stations = {
            paper = { coords = at(-2.9, 6.1), label = 'Take paper from the shelf', doing = 'Finding the right paper', time = 4000 },
            copier = { coords = at(3.3, 3.55), label = 'Copy the order', doing = 'Copying', time = 7000 },
            printer = { coords = at(1.55, 9.7), label = 'Print the order', doing = 'Printing', time = 8000, skill = { 'easy' } },
            cutter = { coords = at(-0.4, 9.7), label = 'Cut the sheets', doing = 'Cutting', time = 5000, skill = { 'easy', 'easy' } },
            pickup = { coords = at(1.15, 5.0), label = 'Put the order in pick-up', doing = 'Wrapping it up', time = 3000 },
        },
        -- What customers order. Pay is in cash, with a tip for work without mistakes.
        orders = {
            { label = '200 copies for the city hall', steps = { 'paper', 'copier', 'pickup' }, pay = 70 },
            { label = 'Menus for the diner', steps = { 'paper', 'copier', 'cutter', 'pickup' }, pay = 95 },
            { label = 'Gig posters for The Offsets', steps = { 'paper', 'printer', 'cutter', 'pickup' }, pay = 110 },
            { label = '40 zines about a cat', steps = { 'paper', 'printer', 'copier', 'cutter', 'pickup' }, pay = 135 },
        },
        tip = 25,
    },

    -- The shelf opens for those who have finished this many orders, and for police on duty.
    trust = 10,
    policeCanOpen = true,
    doorTime = 6, -- seconds until the shelf and the back door shut again
    doors = {
        shelf = { object = 'Misprint door_3', middle = at(-3.75, 7.9), outside = at(-2.7, 7.9), inside = at(-4.9, 7.9), label = 'Push the shelf' },
        back = { object = 'Misprint door_4', middle = at(-8.7, -0.6, 0.43), outside = at(-8.7, -1.4, 0.43), inside = at(-8.7, 0.0, 0.43), label = 'Back door' },
    },

    -- Behind the shelf.
    crime = {
        minimumCops = 0,
        computer = at(-9.2, 7.75),
        press = at(-6.0, 6.3),
        pile = at(-8.0, 7.95),
        washer = at(-5.0, 8.3),
        table = at(-10.1, 3.65),

        supplies = { price = 600, paper = 4, ink = 1, minutes = 20 }, -- one delivery is one full press
        printTime = 60,       -- seconds the press runs. It is one machine that everybody shares
        washTime = 9000,      -- milliseconds for one sheet pile
        cutTime = 8000,
        notes = { 32, 40 },   -- fake $100 notes from one pile: with a mistake at the table, and without
        price = 27,           -- what a buyer gives for one of them
        maxSale = 160,        -- notes in one sale
        saleTime = 10000,
        saleCooldown = 10,    -- minutes before the same person finds a new buyer
        alert = { pickup = 0.15, sale = 0.35 }, -- how often somebody calls the police

        pickups = {
            { label = 'East Quay', coords = vec3(2920.0, -2023.5, 6.29) },
            { label = 'West End', coords = vec3(1853.91, -2026.51, 6.15) },
            { label = 'South Beach', coords = vec3(2482.5, -2250.0, 3.31) },
            { label = 'Hillside', coords = vec3(2205.14, -1320.1, 13.9) },
        },
        buyers = {
            { label = 'North Avenue', coords = vec3(2732.07, -1320.1, 13.41) },
            { label = 'Pier Street', coords = vec3(2794.58, -2125.4, 6.57) },
            { label = 'Harborlight Market', coords = vec3(2624.16, -2094.6, 6.57) },
        },
    },
}
