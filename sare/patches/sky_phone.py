#!/usr/bin/env python3
"""Makes Sky Phone 1.8.0 fit SARE and Port Meridian: sky_phone.py <its folder>.

Run once on a fresh copy of the release, after sare/resources/sky_phone was
copied over it. Stops when the phone is not the version this was written for.
"""
import glob
import os
import re
import shutil
import sys

ROOT = sys.argv[1]


def edit(name, *pairs):
    """Every (old, new) pair must fit exactly once, or `count` times."""
    path = os.path.join(ROOT, name)
    text = open(path, encoding='utf-8').read()
    for old, new, *count in pairs:
        wanted = count[0] if count else 1
        if text.count(old) != wanted:
            sys.exit(f'{name} has changed: {text.count(old)} times {old!r}')
        text = text.replace(old, new)
    open(path, 'w', encoding='utf-8').write(text)


def page(name):
    found = glob.glob(f'{ROOT}/source/html/assets/{name}')
    if len(found) != 1:
        sys.exit(f'{name} is not in the phone')
    return os.path.relpath(found[0], ROOT)


# --- What SARE cannot use --------------------------------------------------------
# The phone boxes, masts and a car are GTA V's models, and so are the maps.
for folder in ('stream', 'stream_enhanced', 'data'):
    shutil.rmtree(f'{ROOT}/{folder}')
for name in ('gtav-map.svg', 'cayo-perico.svg', 'map_atlas_4096.webp', 'map_roads_4096.webp', 'map_satellite_4096.webp'):
    os.remove(f'{ROOT}/source/html/img/maps/{name}')
path = f'{ROOT}/fxmanifest.lua'
text = open(path, encoding='utf-8').read()
text = re.sub(r"\ndata_file [^\n]*|\n    'data/[^\n]*", '', text)
open(path, 'w', encoding='utf-8').write(text)
edit('fxmanifest.lua',
     ('crypto_password.js', 'crypto_password.lua'), ("node_version '22'\n", ''),
     # Seven megabytes of languages would be loaded by every player.
     ("'config/locales/*.lua'", "'config/locales/en.lua'", text.count("'config/locales/*.lua'")),
     # The version is pinned by install-vps.sh.
     ("    'source/server/update_check.lua',\n", ''),
     ("    'source/server/billing.lua',\n", "    'source/server/billing.lua',\n    '@oxmysql/lib/MySQL.lua',\n    'source/server/sare.lua',\n"))
os.remove(f'{ROOT}/source/server/crypto_password.js')

# --- Settings --------------------------------------------------------------------
LOGO = 'https://cfx-nui-sky_phone/source/html/img/companies/'
config = f'{ROOT}/config/config.lua'
text = open(config, encoding='utf-8').read()
for name in ('Sim', 'CellTowers', 'Realtime', 'Payphones', 'Animations'):
    text, n = re.subn(r'(\nConfig\.' + name + r' = \{(?:\n(?!\}).*)*?\n    Enabled = )true', r'\1false', text)
    if n != 1:
        sys.exit(f'config.lua has changed: {name}')
# Port Meridian has no fire department.
text, n = re.subn(r'\n            fire = \{\n.*?\n            \},(?=\n)', '', text, flags=re.S)
if n != 1:
    sys.exit('config.lua has changed: fire')
open(config, 'w', encoding='utf-8').write(text)
edit('config/config.lua',
     # Settings live in this file, so that an update brings them along.
     ('PhoneConfigurator = {\n    Enabled = true', 'PhoneConfigurator = {\n    Enabled = false'),
     ('Framework = "auto"', 'Framework = "qbox"'), ('Inventory = "auto"', 'Inventory = "ox"'),
     ('DeviceName = "iFruit Phone"', 'DeviceName = "Sky Phone"'), ('Domain = "ifruit.com"', 'Domain = "meridian.mail"'),
     # One phone per character. It opens without the item in a slot of its own.
     ('    Unique = true,', '    Unique = false,'),
     ('Name = "Los Santos Police Department"', 'Name = "Meridian Police"'),
     ('Mission Row Police Station', 'Meridian Police', 2), ('"Mission Row"', '"Downtown"'),
     ('vector3(425.1, -979.5, 30.7)', 'vector3(2493.0, -1826.0, 6.3)'),
     ('Name = "Emergency Medical Services"', 'Name = "Meridian General Hospital"'),
     ('Pillbox Hill Medical Center', 'Meridian General Hospital', 2), ('"Pillbox Hill"', '"Downtown"'),
     ('vector3(307.2, -595.3, 43.3)', 'vector3(2676.0, -1404.0, 12.9)'),
     ('"Los Santos Customs"', '"Meridian Customs"', 2), ('"Burton"', '"Eastworks"'), ('"Carcer Way"', '"Harbor Avenue"'),
     ('vector3(-337.3, -136.9, 39.0)', 'vector3(3064.4, -1806.0, 6.3)'),
     ('"East Vinewood"', '"Southside"'), ('"Tangerine Street"', '"Willow Street"'),
     ('vector3(895.0, -179.2, 74.7)', 'vector3(2515.0, -2045.5, 7.2)'),
     ('Los Santos and Blaine County', 'Port Meridian'),
     # A company is open while somebody is at work there, as in the phone's own Companies app.
     ('AutoOpenOnFirstDuty = false', 'AutoOpenOnFirstDuty = true'),
     ('AutoCloseWhenNoStaffOnDuty = false', 'AutoCloseWhenNoStaffOnDuty = true'),
     # Pages cannot reach other sites' pictures.
     *((f'https://picsum.photos/seed/companies-{old}-logo/180/180', f'{LOGO}{new}.svg')
       for old, new in (('police', 'police'), ('ems', 'ambulance'), ('mechanic', 'mechanic'), ('taxi', 'taxi'))),
     # Pictures of GTA V's cars, from another site.
     ('    VehicleImages = {\n        Enabled = true', '    VehicleImages = {\n        Enabled = false'),
     # Nobody in SARE can drive the car to you.
     ('    Valet = {\n        Enabled = true', '    Valet = {\n        Enabled = false'),
     # SkyRide's places.
     ('"Legion Square"', '"Meridian Square"'), ('vector3(-265.1, -960.2, 31.2)', 'vector3(2660.0, -1665.0, 8.0)'),
     ('"Diamond Casino"', '"Meridian General Hospital"'), ('vector3(925.2, 46.4, 81.1)', 'vector3(2676.0, -1404.0, 12.9)'),
     ('"Los Santos Airport"', '"Meridian Police"'), ('vector3(-1037.7, -2737.8, 20.2)', 'vector3(2493.0, -1826.0, 6.3)'),
     ('Label = "Vinewood"', 'Label = "The Crest"'), ('vector3(-594.4, -929.9, 23.9)', 'vector3(2220.0, -990.0, 40.0)'))
edit('source/client/weather.lua',
     ('    if coords.x > 2500.0 and coords.y < -3000.0 then\n        return "cayo_perico"\n    end\n'
      '    if coords.y > 900.0 then\n        return "blaine_county"\n    end\n', ''))

# The names of the cars come from Qbox.
edit('source/client/garage.lua',
     ('''            local display_name = GetDisplayNameFromVehicleModel(model_hash)
            local label = display_name and GetLabelText(display_name) or nil
''', '''            local known = exports.qbx_core:GetVehiclesByHash(model_hash)
            local label = known and ("%s %s"):format(known.brand, known.name) or nil
'''))

# --- Names, in the texts and in the page's own copy of them -------------------------
main = page('sky-main-*.js')
# /bill needs the Billing app, and calls for the police the Companies app.
edit(main,
     ('["banking","garage","skyride"]', '["banking","billing","companies","garage","skyride"]'),
     ('["banking","garage","skyride","citymarkt","picstagram","snake"]',
      '["banking","billing","companies","garage","skyride","citymarkt"]'))
NAMES = (('South Los Santos', 'Southside'), ('Los Santos Airport', 'Meridian Police'), ('Los Santos', 'Port Meridian'),
         ('Legion Square', 'Meridian Square'), ('Diamond Casino', 'Meridian General Hospital'),
         ('Vinewood', 'The Crest'), ('Vespucci', 'Palm Shore'), ('Sandy Shores', 'Dry Flats'), ('Paleto Bay', 'Port'),
         ('Blaine County', 'Eastworks'), ('Weazel News', 'Meridian News'), ('WEAZEL NEWS', 'MERIDIAN NEWS'),
         ('ifruit.com', 'meridian.mail'), ('an iFruit', 'a Sky'), ('iFruit', 'Sky'))
for name in ('config/locales/en.lua', main, page('sky-CityWarnApp-*.js')):
    path = os.path.join(ROOT, name)
    text = open(path, encoding='utf-8').read()
    for old, new in NAMES:
        text = text.replace(old, new)
    open(path, 'w', encoding='utf-8').write(text)

# --- The map: SARE's picture covers 2000 m both ways around 2500, -1670 ---------------
edit(main, ('{minX:-4015.07959,minY:-4146.092,width:8837.37159,height:12432.11,yFlipOffset:4139.926}',
            '{minX:1500,minY:670,width:2000,height:2000,yFlipOffset:0}'),
     ('{centerX:4704.5,centerY:-5139.09,width:1990.65,height:1994.4}', '{centerX:2500,centerY:-1670,width:1,height:1}'))
for name in ('MapApp', 'CrewLinkApp'):
    edit(page(f'sky-{name}-*.js'),
         ('{minX:-4096,maxX:4096,minY:-4096,maxY:4096}', '{minX:1500,maxX:3500,minY:-2670,maxY:-670}'),
         ('{x:-336.8,y:-1412.2}', '{x:0,y:0}'), ('{x:-2340/-1548.1,y:291/189.3}', '{x:1,y:1}'),
         ('map_atlas_4096.webp', 'port-meridian.webp'), ('map_roads_4096.webp', 'port-meridian.webp'),
         ('map_satellite_4096.webp', 'port-meridian.webp'))
for name in ('MapApp', 'CrewLinkApp', 'CityWarnApp', 'KnowayApp'):
    path = os.path.join(ROOT, page(f'sky-{name}-*.js'))
    text = open(path, encoding='utf-8').read()
    text = text.replace('gtav-map.svg', 'port-meridian.webp').replace('cayo-perico.svg', 'none.svg')
    open(path, 'w', encoding='utf-8').write(text)
# Pictures of apps in the App Store that show GTA V's map.
for name in ('sky-map-*.jpg', 'sky-crewlink-*.jpg', 'sky-knoway-*.jpg'):
    shutil.copy(f'{ROOT}/source/html/img/maps/preview.jpg', os.path.join(ROOT, page(name)))

# --- The database is SQLite: it has no character sets ----------------------------------
edit('source/bridge/server/migrations.lua',
     ('current and ((column', 'current and current.character_set and ((column'),
     ('elseif (column.characterSet and', 'elseif current.character_set and (column.characterSet and'))
# MySQL can change three tables at once.
edit('source/server/skypic.lua',
     ("""            friendship.`accepted_at` = CURRENT_TIMESTAMP,
            profile_a.`friend_count` = profile_a.`friend_count` + 1,
            profile_b.`friend_count` = profile_b.`friend_count` + 1
""", """            friendship.`accepted_at` = CURRENT_TIMESTAMP
"""),
     ("""        return { success = false, error = "friendship_not_found" }
    end
    local friendship = active_friendship(profile.profile_id, friendship_id)
""", """        return { success = false, error = "friendship_not_found" }
    end
    Bridge.Database.Query([[
        UPDATE `sky_phone_skypic_profiles` SET `friend_count` = `friend_count` + 1
        WHERE `id` IN (SELECT `profile_a_id` FROM `sky_phone_skypic_friendships` WHERE `id` = ?
            UNION SELECT `profile_b_id` FROM `sky_phone_skypic_friendships` WHERE `id` = ?)
    ]], { friendship_id, friendship_id })
    local friendship = active_friendship(profile.profile_id, friendship_id)
"""))

# --- For sare.lua, and the job gets the money of a paid bill --------------------------------
edit('source/server/messages.lua',
     ('Bridge.Callbacks.Register("sky_phone:messages:conversations"',
      'SkyPhoneMessages = { Id = uuid, Format = format_message, Notify = notify_sim }\n\n'
      'Bridge.Callbacks.Register("sky_phone:messages:conversations"'))
edit('source/server/billing.lua',
     ('    if (Config.Banking.Provider or "framework") ~= "framework" then\n        Bridge.Finance.RecordInvoicePayment(',
      '    exports["Renewed-Banking"]:addAccountMoney(row.issuer_account, amount)\n'
      '    if (Config.Banking.Provider or "framework") ~= "framework" then\n        Bridge.Finance.RecordInvoicePayment('))

# --- Passwords are kept as hashes, and an administrator cannot read them -----------------
edit('source/server/phone_accounts.lua',
     ('            { email, password }\n        )\n        if affected_rows',
      '            { email, GetPasswordHash(password) }\n        )\n        if affected_rows'),
     ("""        "SELECT `id`, `email` FROM `sky_phone_accounts` WHERE `email` = ? AND `password` = ? LIMIT 1",
        { email, password }
    )
    if not accounts[1] then""",
      """        "SELECT `id`, `email`, `password` FROM `sky_phone_accounts` WHERE `email` = ? LIMIT 1",
        { email }
    )
    if not accounts[1] or not VerifyPasswordHash(password, accounts[1].password) then"""),
     ('    return link_account(source, accounts[1])',
      '    accounts[1].password = nil\n    return link_account(source, accounts[1])'),
     ("""SELECT `id` FROM `sky_phone_accounts` WHERE `id` = ? AND `password` = ? LIMIT 1", {
        account.id,
        data.password,
    })
    if not passwords[1] then""",
      """SELECT `password` FROM `sky_phone_accounts` WHERE `id` = ? LIMIT 1", {
        account.id,
    })
    if not passwords[1] or not VerifyPasswordHash(data.password, passwords[1].password) then"""))
edit('source/server/marketplace.lua',
     ("""        SELECT `id` FROM `sky_phone_accounts`
        WHERE `id` = ? AND `email` = ? AND `password` = ?
        LIMIT 1
    ]], { account.id, account.email, data.password })
    if not credentials[1] then""",
      """        SELECT `password` FROM `sky_phone_accounts`
        WHERE `id` = ? AND `email` = ?
        LIMIT 1
    ]], { account.id, account.email })
    if not credentials[1] or not VerifyPasswordHash(data.password, credentials[1].password) then"""))
edit('source/server/admin.lua',
     ('passwordAvailable = true', 'passwordAvailable = false'),
     ('            password = accounts[1].password,\n', ''),
     ('account.`email`, account.`password`', 'account.`email`'))
