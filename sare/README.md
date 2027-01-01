# Qbox on SARE

This fork runs `qbx_core` on a [SARE](https://github.com/LordM8YT/SARE) server.
It keeps Qbox's code, exports, events and data, and changes only what needs
FiveM or GTA V. The fork has the licence of the original (GPL-3.0, with parts
LGPL-3.0); Qbox is made by the [Qbox Project](https://github.com/Qbox-project).

**Early version.** Tried in the game: making a character, jobs, money, items,
`qbx_cityhall`, buying, test driving and financing a car, locking it, parking it,
the impound lot, the boss menu, `ox_inventory` with shops, boots and glove boxes, and
the garbage, trucker, taxi, bus, tow, mechanic, ambulance and police jobs, jail, injuries and the
hospital, the scrap yard, the pawn shop, the recycling job, the scoreboard, the HUD, petrol, the car wash, robbing a shop, the used car lot and street races. Not tried yet: a medic who helps another player.

## Install

You need SARE 0.99.0 or newer, both the server and the game.

1. Download [ox_lib 3.32.3](https://github.com/communityox/ox_lib/releases) and
   put it in `server-data/resources/[qbx]/ox_lib`.
2. Copy everything in this repository's `sare/ox_lib` over that folder and
   replace the files that are there.
3. Download [ox_inventory 2.45.0](https://github.com/communityox/ox_inventory/releases)
   (the release zip, which has the built web page) and
   [qbx_vehicles](https://github.com/Qbox-project/qbx_vehicles) into `[qbx]` too. Copy
   `sare/resources/ox_inventory` over the first, and put `items.lua` from
   [txAdminRecipe](https://github.com/Qbox-project/txAdminRecipe) in its `data` folder.
4. Put this repository in `server-data/resources/[qbx]/qbx_core`. The folder must
   have that name.
5. In `server.cfg`, use these lines in place of SARE Box's and SARE RP's
   `ensure` lines. Qbox is a framework of its own and does not run beside them.

   ```cfg
   set sare_db_file "db/qbox.db"
   set onesync_enableInfinity 1
   set sv_stateBagStrictMode false
   set sv_clientHealth true
   set sv_respawnTime 0
   setr inventory:framework qbx
   setr inventory:weight 85000
   setr inventory:keys ["TAB", "K", "F2"]
   set inventory:clearstashes ""

   ensure mapmanager
   ensure chat
   ensure spawnmanager
   ensure sare-map-grove
   ensure oxmysql
   ensure ox_lib
   ensure qbx_core
   ensure qbx_vehicles
   ensure ox_inventory
   ```

   Keep `clearstashes` empty. The database does not note when a stash was last
   changed, so ox_inventory would empty those that are in use after six months.

   The database file must be Qbox's own: SARE Box also has a table called
   `players`. The tables are made at the first start.
6. Start the server and join. The character menu opens by itself.

### A server made with SARE's `install-vps.sh`

`sudo bash sare/install-vps.sh` does all of this on a server that runs SARE RP
Port Meridian, with `ox_inventory`, `qbx_cityhall`, `qbx_vehicles`, `qbx_garages`, `qbx_vehiclekeys`,
`qbx_vehicleshop`, `qbx_management`, `qbx_garbagejob`, `qbx_truckerjob`,
`qbx_taxijob`, `qbx_busjob`, `qbx_towjob`, `qbx_mechanicjob`, `qbx_medical`, `qbx_ambulancejob`, `qbx_police`, `qbx_seatbelt`, `qbx_adminmenu`, `qbx_scoreboard`, `qbx_scrapyard`, `qbx_pawnshop`, `qbx_recyclejob`, `ox_target`, `ox_fuel`, `qbx_carwash`, `qbx_storerobbery`, `qbx_houserobbery`, `qbx_vehiclesales`, `qbx_streetraces`, `qbx_customs`, `qbx_smallresources`, `qbx_diving`, `qbx_hud`, `qbx_radialmenu`, `fishing`, and the print shop `misprint` with its building in the map too. It keeps the admin panel, its accounts,
staff, bans and the server's name, and `--undo` brings the old scripts back.
A server on Port Meridian 0.1.0 or 0.2.0 gets 0.3.0, unless somebody has built on it. The old map is
kept in `/var/backups/sare/port-meridian-<version>`.
Characters do not move over, and the old ones are kept for `--undo`. Add `--clean`
to also remove what Qbox does not use, with a copy in `/var/backups/sare`.

With `--auto` the server updates Qbox by itself: it downloads the newest version of this
repository's `main` branch at 23:40 and changes to it in the restart at midnight, Norwegian
time. If no restart comes (somebody cancelled it), it changes only if nobody is playing. It
also gets restarts at 00:00, 12:00 and 18:00, unless `sv_restartTimes` is in one of its cfg
files; change them under Settings in the admin panel (SARE newer than 0.99.0). If the new
version does not start, the one from before runs on. Changes you make inside `[qbx]` are
replaced at an update, so keep your own scripts next to it in `[local]`. `--no-auto`
turns it off.

`oxmysql` comes with SARE. Do not install the original, or `qbx_idcard` or `qb-core`:
this resource answers to those last two names.

## Try it

In the game: Tab for the inventory, 1 to 5 for its first items, `/me waves`. Admins: `/optin` first (it is
remembered, and once more turns it off), then `/admin` for the menu, `/noclip`, `/names`, `/weather rain`, `/time 14`,
`/car taxi` and `/dv`. The cars are the map's own, such as `sedan` and `police`. In the server console, with the
player's server ID:

```
setjob 1 police 2
givemoney 1 cash 250
```

## Add a Qbox resource

1. Put it in `[qbx]` and add `ensure <name>` after `ensure qbx_core`.
2. Change the coordinates in its `config` files. They are places in GTA V.
3. Start the server and join. A missing function is an error with its name in the
   server console or the F8 console.

`qbx_cityhall`, the vehicle resources and the jobs work like that, with no change to their
code. `sare/resources` has their config for Port Meridian: copy those files over
the originals.

| Where | What |
| --- | --- |
| Quickmoon 24/7 and the gas stations | Food, drinks, a phone and a radio: stand at the counter and press E |
| The pumps of a gas station | Step out of the car and press E beside it to fill up. Cars use fuel, and an empty one stops |
| The car wash next to Mesa Fuel | Drive in and press E, for $20 |
| The till of Quickmoon 24/7, Octavo and Mesa Fuel | Hold Left Alt, click the blue dot and Open Register, with a lockpick from Torque & Sons. Move the mouse to turn the pick and hold D to turn the lock. The note you may find has the code of the shop's safe: E beside it. No police needs to be on duty (`minimumCops` in the resource's config) |
| Torque & Sons, at the workshop | Lockpicks, repair kits and cleaning kits |
| Behind a car | K opens the boot. In a car, Tab shows the glove box |
| Vanterra Motors | Stand by a car outside and press E: test drive, buy or finance. The desk inside takes payments |
| Harborlight Parking | Drive in and press E to park. Press E at the machine to take a car out |
| Impound lot, at the workshop | Cars that were left outside, for a fee |
| Police station, hospital, workshop, taxi depot | Boss menu, for the highest grade |
| Courier office by the harbour | Garbage job: talk at the counter for a truck and a route |
| The yard outside it | Trucker job: rent a pickup, load boxes behind it and deliver them; pick up the paycheck there |
| Sunline Cabs, by the door | Taxi job: take a cab, press Z, then Job and NPC Mission. The customer waits at the blip; E picks up and drops off. Park the cab in the yard with E |
| The kerb of Willow Street in front of it | Bus job: E for a bus, then drive from stop to stop. E at the same place ends the shift. SARE has no bus yet, so it is an SUV |
| The workshop (Torque & Sons) | Mechanic job, which a boss or an admin gives (`/setjob 1 mechanic 4`): sign in at the office, get a truck in the yard, drive a worn car onto the lift in bay 1 and press E to repair it. Parts are sold at the workbench in bay 3 (the green marker), and the stash is there too |
| The yard of the workshop | Tow job: walk to the marker for a truck, for a deposit. Press Z, then Job and Toggle NPC, and drive to the blip. Back up to the car and choose Tow Vehicle; do it again in the yard to put it down. Stand by the counter inside for the pay, and drive the truck to the marker to get the deposit back |
| Meridian General Hospital, the reception | Check in with E when you are hurt, for $2000. Only while fewer than two medics are on duty |
| Meridian General Hospital, the staff room | Ambulance job, which a boss or an admin gives (`/setjob 1 ambulance 4`): go on duty at the counter, take bandages and first aid from the lockers. The ambulance is under the canopy outside |
| Meridian Police, the reception | Go on duty with E. The police job comes from a boss or an admin (`/setjob 1 police 4`). Equipment is in the armoury, evidence lockers in the offices, cars in the lane behind the gate, and impounded cars in the yard. Press Z: Citizen, then Interaction, has handcuffs (you need the item) and the car, and Job has escort, search, jail, cones and barriers. `/fine` writes a fine, `/cam 1` and `/cam 2` show the cameras |
| Hall 9 at the port, the small door | Recycling job, open to everyone: clock in, fetch the package below the yellow marker and hand it in for materials |
| Big Lou Scrap, east of town | E at the office hut for the list of cars they take. Drive one below the crane and press E for its materials. Not cars that a player owns |
| The used car lot at Hollow Creek Airfield | Drive your own car to the marker and press E to put it up for sale, or sell it to the lot at once. Other players see it standing there: walk up to it and press E to buy it. The seller gets the money less a fee, also when offline |
| Anywhere, in a car | Street races: put a mark on the map (M, right click) more than 500 m away, then `/createrace 50`. Others drive up and press H to join for the same stake, and `/startrace` counts down. The first at the mark takes the pot. `/stoprace` calls it off, `/quitrace` leaves it |
| Pawn & Loan on Harbor Avenue, the yellow shop | Sell jewellery and electronics, or have it melted to gold bars |
| Bait & Ice, the round house at the end of Halcyon Pier | A fishing rod for $120, a deep sea rod for $1500, worms and shrimp |
| Halcyon Pier, the marina, the harbour and the beach | Fishing: use the rod by the water. Hold E to cast and let go at the top, G for other bait. Press E when it bites, hold E to reel in and let go when the fish runs, or the line snaps. 15 kinds, each with its own places. Some come only at night, and the biggest need the deep sea rod. A sardine is bait too. The board at the end of the pier, or `/fishlog`, shows what you have caught and the records of the town |
| The Gilded Gull, the door toward the sea | Sells your fish for cash. One kind pays double each day |
| A message in a bottle, now and then on the hook | Use it for a cross on the map, and dig there. Pawn & Loan buys what you find |
| Misprint, the print shop at Harbor Avenue and Commerce Avenue | Print shop job, open to everyone: E behind the counter shows the orders, and the yellow arrow shows the next machine. Each step is work on the screen: find the paper, set the copier, line up the colours, cut along the line, tie the parcel. Some customers want a poster drawn too. $75 to $250 in cash, a tip for work without mistakes, and more pay after 10 and 40 orders. Under Your posters at the counter you draw your own, print copies for $12 each, and hang them on any wall (use the item) or show them to people |
| Behind the bookshelf in Misprint | Money printing. The shelf opens for those who have finished ten orders, and for police on duty. Order paper and ink on Dave's computer and break the crate open quietly. At the press: mix the green, line up the plates, and keep the machine running. Then wash the sheets, hang them on the line for 45 seconds, cut them, and sort out the bad notes under the lamp. Better work gives better notes: they pay more, and the police hear of them less often. Bargain with the buyer. Prices, chances and the number of police that must be on duty are in `sare/resources/misprint/config/shared.lua` |

If you run out of health you fall and bleed. Press G to call a medic, or wait and hold E to
wake up in the hospital, without your things. Admins: `/revive 1`, `/kill 1` and `/aheal 1`.

A sentence is in minutes and is served in the cells of the police station. It only runs while
the player is on the server, and at the end they stand outside the door. `/unjail 2` lets
somebody out before that (`sare/jail.lua`).

F1 opens the phone, if you have one: new characters do, and shops sell them. It is [Sky Phone](https://github.com/sky-systems/sky_phone),
with calls, messages, a map of Port Meridian, the bank, your cars, rides, music, games and an App Store for the rest.
The jobs write to it as messages. Police, medics, mechanics and drivers send bills with `/bill 2 250 reason`, which are paid
in the Billing app. To get calls to 911, an officer turns on "take calls" in the Companies app. A company is open
there while somebody is on duty, and closes when the last one clocks out or leaves. Hold N to speak in a call.
Admins look after phones with `/phonepanel`.

Hold N to talk to those near you. The key above Tab changes between whispering (3 m), talking (7 m) and
shouting (15 m). A radio, from a shop, talks to everybody on the same channel: use it, press the right knob,
type a channel and press Enter, then hold Caps Lock to speak. Channels 1 to 10 are for police and medics on duty.

Fines and hospital bills go to the job's account, which the boss sees with `/society`
(`sare/society.lua`). Players have the Banking app.

Everybody starts off duty and gets paychecks only while clocked in. Taxi and bus drivers clock in at the
hatch in Sunline Cabs, garbage and trucker at the parcel desk of the courier office, and tow in the back office of
the workshop: the map shows the place, and E clocks in and out. The police, the hospital and the mechanics have
their own places. The jobs start only for players who are clocked in.

City Hall gives out the jobs. Z opens the action menu, L locks and unlocks your car, and I opens
the HUD's settings. Home shows how many are playing. F2 shows
the items on the number keys. The HUD shows health, hunger, thirst, voice, speed and fuel, and a compass with
street names (`sare/streets.lua`) in a car. B fastens the seat belt: without it a crash throws you out of the car, and with it you cannot get out. Players can choose other keys under Controls in the
menu. Shops and stashes are in `sare/resources/ox_inventory/data`. The cars and their prices are in `sare/vehicles.lua`.

| Works | Does not work |
| --- | --- |
| `exports.qbx_core`, `exports['qb-core']:GetCoreObject()` for scripts made for QBCore, player data, groups | Scripts with a server in JavaScript, such as NPWD, or in locked files |
| `lib.callback`, `lib.addCommand`, `lib.zones`, `lib.notify`, `lib.showTextUI`, context menus, the radial menu, input dialogs, progress bars and skill checks, drawn by ox_lib's own web page as in FiveM | Icons and pictures from other sites, if the player has no connection to them |
| `ox_inventory`, with all its exports: items, shops, stashes, drops, boots and glove boxes | Weapons as items |
| `MySQL.query`, `insert`, `update`, `prepare`, `transaction` | SQL that SQLite does not have; see SARE's `docs/database.md` |
| `IsControlJustPressed(0, 38)`, blips, cars and props of client scripts, objects with the name of one of the map's props (`road_cone`) | Props with GTA V names, GTA V animations and scenarios |

Also different:

- The saved position belongs to the map. After you change the map, characters
  can wake up in the wrong place.
- A hit always lands on the chest: SARE does not know where a shot landed.

- `ox_target`: the eye finds places, cars and people. Doors and boots of cars do not open yet.
- `ox_fuel`: there is no petrol can, because SARE has no weapons as items yet. `qbx_carwash`: a car's dirt is counted, but not drawn.
- `sky_phone`: the camera cannot take pictures, because SARE cannot give a page the picture of the game. English only. A phone is
  not seen in the hand, and there are no phone boxes, masts, robotaxi or cars that are driven to you: those are GTA V's models
  and animations. Passwords are kept as argon2id. Its companies, logos and places are Port Meridian's (`sare/patches/sky_phone.py`).
- `pma-voice` and `qbx_radio`: without `/muteply` (use `/mute`), listening in as a spectator and animations. Players do
  not have the radio in their hand.
- `qbx_smallresources`: only food, drinks, drugs, lock picks and tackling. Most of the rest turns off things GTA V has and SARE does not.
- `qbx_diving`: swimmers stay at the surface, so corals are picked from it, off Palm Shore, and no diving gear is needed.
- `qbx_customs`: a bay in the yard of Torque & Sons sells paint, engine, brakes, gearbox and turbo. One paint covers the whole car. There is no neon, tinted glass, wheels or other body parts, so those menus are left out.
- `qbx_vehiclesales`: a car keeps its paint and upgrades. `qbx_streetraces`: the finish is a place on the map, without a height.
- `qbx_adminmenu`: becoming invisible, other characters, weapons and Tune Vehicle do nothing yet. Others see an admin who flies.
- `qbx_police`: spike strips and helicopters are off, because SARE's tyres cannot burst and it has
  no aircraft. The cone, the barrier, the sign, the tent and the light are the map's own.

## Where things are

| File | What it does |
| --- | --- |
| `sare/natives.lua`, `sare/client-natives.lua` | Stand-ins for FiveM functions SARE does not have |
| `sare/character.lua` | Character menu, in place of `client/character.lua` |
| `sare/spawn.lua` | Puts a character back where it was |
| `sare/patches/sky_phone.py` | What the phone does differently here: settings, names, the map and passwords |
| `sare/resources/sky_phone/source/server/sare.lua` | `/bill`, and the jobs' mails as messages |
| `sare/resources/misprint/` | The print shop job, players' posters and the money printing, with its own web page |
| `sare/resources/qbx_houserobbery/` | Burglary: which doors lead to which home, what lies where, and the things one can carry out as props |
| `sare/resources/fishing/` | Fishing, the fish buyer and the treasure, with its own web page. Prices, fish and places are in `config/shared.lua` |
| `sare/world/` | The print shop's building, `place.py` that puts it in Port Meridian or takes it out, and its items |
| `sare/jail.lua` | The jail behind `exports.qbx_prison` |
| `sare/weather.lua` | The weather and the clock, for admins |
| `sare/clockin.lua`, `sare/clockin-server.lua`, `sare/patches/clockin.py` | Places to clock in, and jobs that ask for it |
| `sare/society.lua` | The accounts of jobs behind `exports['Renewed-Banking']` |
| `sare/idcard.lua` | Cards behind `exports.qbx_idcard` |
| `sare/install-vps.sh` | Changes a rented SARE server to Qbox and back |
| `sare/ox_lib/` | Files to copy over ox_lib |
| `sare/vehicles.lua`, `sare/vehicles-server.lua` | The map's cars, in place of GTA V's, and their locks |
| `sare/resources/` | Config with places in Port Meridian for Qbox's other resources |
| `migrations/` | The tables, for SQLite |
