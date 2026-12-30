-- Places are counted from the middle of the shop's front door (sare/world/place.py
-- puts the building there): x to the right, y into the shop, z up.
local door = vec3(3042.25, -1835.7, 6.26)
local function at(x, y, z) return door + vec3(x, y, z or 0.0) end

return {
    blip = { coords = at(0.0, -2.0), sprite = 77, colour = 8, label = 'Misprint' },
    reach = 1.1, -- metres from a place to press E there
    -- Which way the player turns to work at a place (0 is south, 90 east, 180 north).
    faces = {
        desk = 0, paper = -90, copier = 90, printer = 180, cutter = 180, pickup = 180,
        computer = -90, press = -90, pile = 0, washer = 180, line = -90, table = -90, uv = 180,
    },
    -- What the hands do, for everybody to see: SARE's own movements (docs/client-scripts.md there).
    moves = {
        design = 'write', paper = 'work', copier = 'operate', printer = 'operate', cutter = 'work', pickup = 'work',
        crate = 'work', ink = 'operate', plates = 'work', run = 'operate', wash = 'operate', cut = 'work', sort = 'work',
        computer = 'type', stack = 'work', hang = 'work',
    },

    -- The counter: open to everybody, beside the job they have. Every step is a small
    -- piece of work on the screen, scored from 0 to 100.
    work = {
        desk = at(3.0, 7.15),
        stations = {
            paper = { coords = at(-2.9, 6.1), label = 'Find the right paper' },
            copier = { coords = at(3.3, 3.55), label = 'Set up the copier' },
            printer = { coords = at(1.55, 9.7), label = 'Line up the colours and print' },
            cutter = { coords = at(-0.4, 9.7), label = 'Cut the sheets' },
            pickup = { coords = at(1.15, 5.0), label = 'Put the order in pick-up' },
        },
        choices = 3, -- orders on the board at a time
        -- What customers order. Pay is in cash. `paper` is what the ticket says.
        orders = {
            { label = 'Copies for the city hall', copies = 200, paper = { 'A4', '80 g', 'White' }, steps = { 'paper', 'copier', 'pickup' }, pay = 80 },
            { label = 'Lost cat, all over town', copies = 60, paper = { 'A4', '80 g', 'Yellow' }, steps = { 'paper', 'copier', 'pickup' }, pay = 75 },
            { label = 'Menus for the diner', copies = 45, paper = { 'A5', '200 g', 'Cream' }, steps = { 'paper', 'copier', 'cutter', 'pickup' }, pay = 115 },
            { label = 'Business cards for a lawyer', copies = 250, paper = { 'A4', '300 g', 'White' }, steps = { 'paper', 'copier', 'cutter', 'pickup' }, pay = 120 },
            { label = 'Zines about a cat', copies = 40, paper = { 'A4', '120 g', 'Pink' }, art = { motif = 'cat', inks = 'kiosk' }, steps = { 'paper', 'printer', 'copier', 'cutter', 'pickup' }, pay = 160 },
            { label = 'Surf school flyers', copies = 120, paper = { 'A5', '120 g', 'White' }, art = { motif = 'wave', inks = 'riso' }, steps = { 'paper', 'printer', 'cutter', 'pickup' }, pay = 135 },
            -- With a brief: the player draws the poster too, and one copy is theirs.
            { label = 'Gig poster for The Offsets', brief = { text = 'We play the pier on Friday. Put OFFSETS in the title, a cassette on it, and use the riso inks.', word = 'OFFSETS', motif = 'cassette', inks = 'riso' }, paper = { 'A3', '120 g', 'White' }, steps = { 'design', 'paper', 'printer', 'cutter', 'pickup' }, pay = 230 },
            { label = 'Poster for the summer market', brief = { text = 'It should say MARKET, with a big sun. Something warm, traffic inks please.', word = 'MARKET', motif = 'sun', inks = 'traffic' }, paper = { 'A3', '120 g', 'Cream' }, steps = { 'design', 'paper', 'printer', 'cutter', 'pickup' }, pay = 230 },
            { label = 'Poster for a flower shop', brief = { text = 'BLOOM is the name. A flower of course, in the mint inks.', word = 'BLOOM', motif = 'flower', inks = 'mint' }, paper = { 'A3', '200 g', 'White' }, steps = { 'design', 'paper', 'printer', 'cutter', 'pickup' }, pay = 240 },
            { label = 'Poster for a street race', brief = { text = 'Just write MIDNIGHT and show a car. Lemon paper, so people see it. We were never here.', word = 'MIDNIGHT', motif = 'car', inks = 'lemon' }, paper = { 'A3', '120 g', 'Yellow' }, steps = { 'design', 'paper', 'printer', 'cutter', 'pickup' }, pay = 250 },
        },
        tip = 0.3,      -- on top of the pay for work without mistakes (90 or better)
        poor = 0.6,     -- share of the pay for bad work (below 50)
        ranks = { { 0, 'Trainee', 1.0 }, { 10, 'Printer', 1.1 }, { 40, 'Master printer', 1.25 } }, -- orders done, name, pay
    },

    -- Players' own posters.
    posters = {
        price = 12,      -- for each copy
        most = 10,       -- copies at a time
        saved = 6,       -- drawings the shop keeps for each character
        hung = 40,       -- on all walls together (the oldest goes first)
        hungEach = 4,    -- by one character
        hours = 48,      -- how long one hangs
        reach = 3.0,     -- metres from the wall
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

        line = at(-8.7, 2.3),
        uv = at(-8.75, 8.45),

        supplies = { price = 600, paper = 4, ink = 1, minutes = 20 }, -- one delivery is one full press
        printTime = 28,       -- seconds somebody has to stand at the press. It is one machine that everybody shares
        dryTime = 45,         -- seconds on the line
        notes = 40,           -- fake $100 notes from one pile of sheets
        -- What a buyer gives for one note, and how much more or less often the police hear of it.
        grades = {
            { from = 85, name = 'Perfect', price = 34, alert = 0.5 },
            { from = 60, name = 'Good', price = 26, alert = 1.0 },
            { from = 0, name = 'Poor', price = 16, alert = 1.8 },
        },
        maxSale = 160,        -- notes in one sale
        saleCooldown = 10,    -- minutes before the same person finds a new buyer
        alert = { pickup = 0.15, sale = 0.3 }, -- how often somebody calls the police

        pickups = {
            { label = 'East Quay', coords = vec3(2920.0, -2023.5, 6.29) },
            { label = 'West End', coords = vec3(1853.91, -2026.51, 6.15) },
            { label = 'South Beach', coords = vec3(2482.5, -2250.0, 3.31) },
            { label = 'Hillside', coords = vec3(2205.14, -1320.1, 13.9) },
        },
        buyerModel = 'a_m_m_business_01',
        buyers = {
            { label = 'North Avenue', coords = vec3(2732.07, -1320.1, 13.41) },
            { label = 'Pier Street', coords = vec3(2794.58, -2125.4, 6.57) },
            { label = 'Harborlight Market', coords = vec3(2624.16, -2094.6, 6.57) },
        },
    },
}
