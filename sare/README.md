# Qbox on SARE

This fork runs `qbx_core` on a [SARE](https://github.com/LordM8YT/SARE) server.
It keeps Qbox's code, exports, events and data, and changes only what needs
FiveM or GTA V. The fork has the licence of the original (GPL-3.0, with parts
LGPL-3.0); Qbox is made by the [Qbox Project](https://github.com/Qbox-project).

**Early version.** Tested with automated players on `sa-server`: making a
character, logging in and out, jobs, money, items and position, and Qbox's own
`qbx_cityhall`. Not yet tested by people in the game.

## Install

You need SARE 0.65.0 or newer, both the server and the game.

1. Download [ox_lib 3.32.3](https://github.com/communityox/ox_lib/releases) and
   put it in `server-data/resources/[qbx]/ox_lib`.
2. Copy everything in this repository's `sare/ox_lib` over that folder and
   replace the files that are there.
3. Put this repository in `server-data/resources/[qbx]/qbx_core`. The folder must
   have that name.
4. In `server.cfg`, use these lines in place of SARE Box's and SARE RP's
   `ensure` lines. Qbox is a framework of its own and does not run beside them.

   ```cfg
   set sare_db_file "db/qbox.db"
   set onesync_enableInfinity 1
   set inventory:framework qbx

   ensure mapmanager
   ensure chat
   ensure spawnmanager
   ensure sare-map-grove
   ensure oxmysql
   ensure ox_lib
   ensure qbx_core
   ```

   The database file must be Qbox's own: SARE Box also has a table called
   `players`. The tables are made at the first start.
5. Start the server and join. The character menu opens by itself.

### A server made with SARE's `install-vps.sh`

`sudo bash sare/install-vps.sh` does all of this on a server that runs SARE RP
Port Meridian, with `qbx_cityhall` too. It keeps the admin panel, its accounts,
staff, bans and the server's name, and `--undo` brings the old scripts back.
Characters do not move over, and the old ones are kept for `--undo`. Add `--clean`
to also remove what Qbox does not use, with a copy in `/var/backups/sare`.

`oxmysql` comes with SARE. Do not install the original, or `ox_inventory`,
`qbx_idcard` or `qb-core`: this resource answers to those last three names.

## Try it

In the game: `/inventory`, `/use water`, `/me waves`. Admins: `/optin` first, then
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

`qbx_cityhall` works like that, with no change to its code: walk to it, press E,
buy a licence, choose a job.

| Works | Does not work |
| --- | --- |
| `exports.qbx_core`, `QBCore` through `qb-core`, player data, groups | Web pages (`ui_page`, `SendNUIMessage`), so no original `ox_inventory` or phone |
| `lib.callback`, `lib.addCommand`, `lib.zones`, `lib.notify`, `lib.showTextUI`, context menus, input dialogs, progress bars | Icons, colours and positions in those menus; lines and markers in the world |
| `exports.ox_inventory` on the server: `AddItem`, `RemoveItem`, `GetItemCount`, `CanCarryItem`, `Search` and more | Stashes, shops, dropping items, weapons as items |
| `MySQL.query`, `insert`, `update`, `prepare`, `transaction` | SQL that SQLite does not have; see SARE's `docs/database.md` |
| `IsControlJustPressed(0, 38)`, blips | `ox_target`, peds made by a client script (their zones and menus work, but nobody stands there), GTA V animations and scenarios |

Also different:

- `cache.vehicle` is always `false`: a client script cannot see which car the
  player sits in.
- The saved position belongs to the map. After you change the map, characters
  can wake up in the wrong place.
- There is no armour.

## Where things are

| File | What it does |
| --- | --- |
| `sare/natives.lua`, `sare/client-natives.lua` | Stand-ins for FiveM functions SARE does not have |
| `sare/character.lua` | Character menu, in place of `client/character.lua` |
| `sare/spawn.lua` | Puts a character back where it was |
| `sare/inventory.lua`, `data/items.lua` | A small inventory behind `exports.ox_inventory` |
| `sare/idcard.lua` | Cards behind `exports.qbx_idcard` |
| `sare/install-vps.sh` | Changes a rented SARE server to Qbox and back |
| `sare/ox_lib/` | Files to copy over ox_lib |
| `migrations/001_qbx_core.sql` | The tables, for SQLite |
