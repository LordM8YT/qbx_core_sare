#!/usr/bin/env bash
# Changes a SARE server made with SARE's tools/server/install-vps.sh from SARE
# Box / SARE RP to Qbox, on the same map (Port Meridian).
#
#   sudo bash install-vps.sh          Qbox (also run this again to update it)
#   sudo bash install-vps.sh --clean  the same, and removes SARE Box, SARE RP and
#                                     the examples (a copy stays on the machine)
#   sudo bash install-vps.sh --undo   back to the scripts from before
#
# With --auto (together with --clean or alone) the server also looks for a new
# version of this repository's main branch every night, and changes to it while
# it restarts at midnight. It also gets restarts at 00:00, 12:00 and 18:00, if it
# has no times of its own. A version that does not start is taken out again.
# --no-auto turns the updates off; the restarts are a setting in the admin panel.
#
# The admin panel, its accounts, in-game staff, bans, reports, the server's name
# and its address stay as they are. Characters do not move over: Qbox has a
# database of its own (db/qbox.db). The old one is kept, so --undo brings
# everybody's character back.
set -euo pipefail
umask 022

ROOT=${SARE_ROOT:-/opt/sare}
DATA=$ROOT/server-data
CFG=$DATA/server.cfg
OLD=/var/backups/sare/before-qbox.tar.gz   # what --clean removed, for --undo
QBX="$DATA/resources/[local]/[qbx]"   # [local] is kept when SARE's scripts are updated
FORK=https://github.com/LordM8YT/qbx_core_sare
FORK_REF=${QBX_REF:-main}
# Qbox's own resources and two of ox's, unchanged but for the places in sare/resources. In the
# order they start.
RESOURCES="
qbx_vehicles    53aca143103cd1b505aacd9b66f8ac5d100d0a88
ox_target       3e676adeedff1530bbcaae6b42b5931f95a1d9e6
ox_fuel         8d37f9747952f651b6bdf3bbad56bcb436e810c2
qbx_cityhall    069a5533d2cb34bd06cd0443186386da74e308d5
qbx_garages     5215769ebfbefe218f9ada46a8e0c69d2ace2959
qbx_vehiclekeys c756e1b24f86e747890af0d9d4ab14d5b0665253
qbx_vehicleshop b2e4a9ce808800385150a59501ffe46795975cf7
qbx_management  74be24cffb8f83bbb626e752d9a937de85073887
qbx_garbagejob  ffb8be8d211ce4d0737b16d038e003b3052f95f5
qbx_truckerjob  6fc61c5ef7babae5648295287b4d026b89da6cb6
qbx_taxijob     15b8d86816efaba5461b6bdb9a241f92aae0d218
qbx_busjob      c4ba2cb30ff868b9abdb781b111b228e826e0972
qbx_towjob      091c916f2fb6540b45031f7e95a81f60eaac507e
qbx_mechanicjob 791cdbf2aa58648915647e35483b74a97984423d
qbx_medical     731cfad3f9b8b804ca029c877ca812036ee020b6
qbx_ambulancejob c337edf321e45aa6861ba08a73503a839eaa8b9b
qbx_police      efe8c5a52c8e8ebce1ab77d6ee2518c06d5c79d5
qbx_seatbelt    c90bca42334a1825546a27c0386e8330437041a2
qbx_adminmenu   082dd5895542e4fba9c9a5bf6f425e17a05a960c
qbx_scoreboard  15aea78702e19d4c390d40a46a647bdb7326b53e
qbx_scrapyard   4fdd7e5cbcd375e82231a8a71b39492147e60d4d
qbx_pawnshop    7fcc2ac0e80d465eb35fe9d1277731951d5b168e
qbx_recyclejob  f41398fade063da04f379002c5e3544d50a8faf6
qbx_carwash     02a49af8604546bd80248a14569a4a6edb43f792
qbx_storerobbery fe573f21011f8a74fbf84507a113fe8f01e03c78
qbx_houserobbery 9533c8db9257507295fae57b54a3ff50bb62bfcd
qbx_vehiclesales 13b99587a6fd34eaa8c5c72681556d6410aff1e8
qbx_streetraces 90a80d1011f7e7cb03881af08282d0758fe4230e
qbx_smallresources 1d3072204b1b1e0b304fc72f4fa87da15ff59523
qbx_customs     7f769e46b99d5ae2ffa00c76aee51355280b0687
qbx_diving      d45157b3b244dea42194fe9e35c35fe9f5573b7d
qbx_hud         deed9dcdd46307506d11a2ca0c6f5ee37043b8b4
qbx_radialmenu  416778bda6745c86c4d365d10e69af6f80488897
qbx_radio       adca92617a13b25ec5197ab94751b0f09c86de2a
"
# ox_inventory needs qbx_vehicles, the others need ox_inventory, and the radio pma-voice.
NAMES=$(awk 'NF { print $1 } $1 == "qbx_vehicles" { print "ox_inventory"; print "pma-voice" } END { print "sky_phone"; print "misprint"; print "fishing" }' <<< "$RESOURCES")
SARE=0.99.0   # the oldest SARE that runs all this
OX_LIB=https://github.com/communityox/ox_lib/releases/download/v3.32.3/ox_lib.zip
OX_LIB_SUM=10a328352906073f18646e5ba148545fb6cfd986c298dc93e99023d80c6505e2
OX_INVENTORY=https://github.com/communityox/ox_inventory/releases/download/v2.45.0/ox_inventory.zip
OX_INVENTORY_SUM=fc612a47c71eac8cd8b7564d75ab4453e78e76bd3c4772ccd012e54af7701d1b
SKY_PHONE=https://github.com/sky-systems/sky_phone/releases/download/1.8.0/sky_phone-1.8.0.zip
SKY_PHONE_SUM=6906fb455bf9baa00d3aedb1e3eb854c35c73188639afa0bc505487447b62bc6
WORLD=$DATA/content/sare-rp-meridian   # the map the players get
# The Port Meridian that servers with an older one change to, if nobody has built on theirs.
MAP=https://github.com/LordM8YT/SARE/releases/download/community-sare-rp-meridian-0.3.0/sare-rp-meridian-0.3.0.zip
MAP_SUM=ce3fd4d19490491731da305fd7fb5a93ab89beba9b027d04f53eaa318719ed39

die() { echo "ERROR: $*" >&2; exit 1; }
step() { echo; echo "== $*"; }

# With --auto, unless the server has these settings already (SARE newer than 0.99.0 reads them).
RESTARTS="00:00 12:00 18:00"
ZONE=Europe/Oslo   # of the restarts and of the nightly update

AUTO=/usr/local/sbin/sare-qbox-update
UNITS=/etc/systemd/system
STATE=/var/lib/sare-qbox   # the commit that runs, and the last one tried

undo=
clean=
auto=
for option; do
    case $option in
        --undo) undo=1 ;;
        --clean) clean=1 ;;
        --auto) auto=on ;;
        --no-auto) auto=off ;;
        *) die "unknown option $option" ;;
    esac
done
[[ $EUID -eq 0 ]] || die "run this with sudo"
[[ -f $CFG ]] || die "there is no SARE server in $ROOT"
[[ -n $undo || -x $ROOT/server/sa-server ]] || die "there is no SARE server program in $ROOT"

work=$(mktemp -d)
changing=   # set while what ran before is out of its place
trap '[[ -z $changing ]] || back; rm -rf "$work"' EXIT

# Writes server.cfg with Qbox on or off. Turning it off gives back exactly the
# lines that were there, with changes made to other lines since then.
write_cfg() {
    python3 -I - "$CFG" "$1" $NAMES > "$work/server.cfg" <<'PY'
import re, sys
path, mode, *names = sys.argv[1:]
BEGIN, END, OFF = "# >>> qbox", "# <<< qbox", "#qbox-off# "
BLOCK = f"""{BEGIN} (written by qbx_core/sare/install-vps.sh, --undo removes it)
set sare_db_file "db/qbox.db"
set onesync_enableInfinity 1
set sv_stateBagStrictMode false
set sv_clientHealth true
set sv_respawnTime 0
setr inventory:framework qbx
setr inventory:slots 50
setr inventory:weight 85000
setr inventory:keys ["TAB", "K", "F2"]
setr inventory:police ["police", "bcso", "sasp"]
set inventory:clearstashes ""
set inventory:versioncheck false
set qbx:acknowledge true
setr ox_target:defaults 0
setr voice_use3dAudio true
setr voice_defaultCycle GRAVE
setr voice_defaultRadio CAPITAL
setr voice_defaultRadioVolume 60
setr voice_defaultCallVolume 80
setr voice_enableRadioAnim 0
add_ace group.admin admin allow
add_ace group.mod mod allow
add_ace group.support support allow
add_principal group.admin group.mod
add_principal group.mod group.support
add_ace resource.sky_phone command.add_ace allow
add_ace resource.sky_phone command.remove_ace allow
ensure sare-rp-map
ensure oxmysql
ensure ox_lib
ensure qbx_core
{chr(10).join("ensure " + name for name in names)}
{END}
"""
# SARE Box, SARE RP, their add-ons and other game modes do not run beside Qbox.
OTHERS = re.compile(r"\s*(ensure|start)\s+[\"']?(\[?sare[-_]?box\S*|\[?sare[-_]rp\S*|sare_\S+|basic-gamemode|oxmysql)", re.I)
out, inside = [], False
for line in open(path, encoding="utf-8").read().splitlines(keepends=True):
    if line.startswith(BEGIN): inside = True
    if not inside: out.append(line.removeprefix(OFF))
    if line.startswith(END): inside = False
if inside: sys.exit("server.cfg has a Qbox block without an end")
if mode == "on":
    at = [i for i, line in enumerate(out) if OTHERS.match(line)]
    if not at:
        at = [i + 1 for i, line in enumerate(out) if re.match(r"\s*ensure\s", line)][-1:]
    if not at: sys.exit("server.cfg has no ensure lines")
    out = [OFF + line if OTHERS.match(line) else line for line in out]
    out.insert(at[0], BLOCK)
sys.stdout.write("".join(out))
PY
    # Same owner and rights as before: it can hold passwords.
    cat "$work/server.cfg" > "$CFG"
}

# Did all of Qbox start, without errors in its files?
started() {
    local name
    for name in ox_lib qbx_core $NAMES; do
        grep -qx "Started resource $name" "$work/log" || return 1
    done
}

# Starts the server and waits until it takes players.
start() {
    local since=$EPOCHSECONDS
    systemctl start sare || return 1
    for _ in $(seq 60); do
        journalctl -u sare --since "@$since" --no-pager -o cat > "$work/log" 2>/dev/null || true
        if ss -Hltn 'sport = :7777' | grep -q . && { [[ $1 == off ]] || started; }; then
            sleep 3
            systemctl is-active --quiet sare && return 0
        fi
        sleep 1
    done
    return 1
}

# How many play now, from what the server has said.
players() {
    journalctl -u sare --since "-30 days" --no-pager -o cat | awk '
        /^Server started/ { n = 0 }
        /^Player .* \([0-9]+\) joined, / { n++ }
        /^Player .* \([0-9]+\) left \(/ { if (n) n-- }
        END { print n + 0 }'
}

# Waits until the server begins its restart at midnight. Fails if none comes.
midnight() {
    local now=$EPOCHSECONDS end
    end=$(TZ=$ZONE date -d "tomorrow 00:05" +%s)
    # Begun after midnight, or by hand in the daytime: do not wait a whole day.
    (( end - now <= 3600 )) || return 1
    grep -qm1 '^Stopping server: Scheduled restart' \
        < <(timeout $(( end - now )) journalctl -u sare --since "@$now" --no-tail -f -o cat)
}

no_auto() {
    [[ ! -e $UNITS/sare-qbox-update.timer ]] || systemctl disable --now sare-qbox-update.timer
    rm -f "$UNITS/sare-qbox-update.timer" "$UNITS/sare-qbox-update.service" "$AUTO"
}

if [[ $auto == off ]]; then
    no_auto
    echo "Qbox no longer updates itself. To update it: run this script again."
    exit 0
fi

if [[ -n $undo ]]; then
    no_auto
    systemctl stop sare
    [[ ! -f $OLD ]] || tar -xzf "$OLD" -C "$DATA" --skip-old-files
    [[ ! -f $QBX/qbx_core/sare/world/place.py ]] || python3 -I "$QBX/qbx_core/sare/world/place.py" "$WORLD" --remove
    write_cfg off
    start off || { journalctl -u sare -n 40 --no-pager >&2; die "the server did not start"; }
    [[ ! -f $OLD ]] || mv "$OLD" "${OLD%.tar.gz}-$(date +%F-%H%M%S).tar.gz"
    echo
    echo "THE OLD SCRIPTS ARE BACK. Qbox characters are kept in $DATA/db/qbox.db."
    exit 0
fi

has=$(grep -aoE 'SARE-Server/[0-9]+\.[0-9]+\.[0-9]+' "$ROOT/server/sa-server" | head -n 1 | cut -d/ -f2 || true)
[[ $(printf '%s\n' "$SARE" "${has:-0}" | sort -V | head -n 1) == "$SARE" ]] ||
    die "this Qbox needs SARE $SARE, and the server has ${has:-an older one}. It looks for updates every half hour and takes them when nobody plays; run this again after that"

step "Packages"
export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get install -yq git curl unzip python3 iproute2 tzdata

# get <repository> <commit or branch> <folder>
get() {
    git init -q "$3"
    git -C "$3" fetch -q --depth 1 "$1" "$2" || die "could not download $1"
    git -C "$3" checkout -q FETCH_HEAD
    commit=$(git -C "$3" rev-parse HEAD)
    rm -rf "$3/.git"
}

# release <name> <address> <checksum>
release() {
    curl -fsSL --retry 3 -o "$work/$1.zip" "$2" || die "could not download $1"
    echo "$3  $work/$1.zip" | sha256sum --check --quiet || die "$1 does not match its checksum"
    unzip -q "$work/$1.zip" -d "$new"
}

step "Qbox"
new=$work/qbx
mkdir "$new"
get "$FORK" "$FORK_REF" "$new/qbx_core"
version=$commit
release ox_lib "$OX_LIB" "$OX_LIB_SUM"
release ox_inventory "$OX_INVENTORY" "$OX_INVENTORY_SUM"
# Qbox's own items and their pictures, as in its recipe for txAdmin.
get https://github.com/Qbox-project/txAdminRecipe 49475039662d3177c96c520bfd0b37e049493399 "$work/recipe"
get https://github.com/Qbox-project/qbx_invimages 817472083aca92bd21145eec4a78f6b5052f07a1 "$work/images"
cp "$work/recipe/items.lua" "$new/ox_inventory/data/items.lua"
cp -a "$work/images/images/." "$new/ox_inventory/web/images/"
cp -a "$new/qbx_core/sare/ox_lib/." "$new/ox_lib/"
while read -r name ref; do
    owner=Qbox-project
    [[ $name != ox_* ]] || owner=communityox
    [[ -z $name ]] || get "https://github.com/$owner/$name" "$ref" "$new/$name"
done <<< "$RESOURCES"
# Voices: whisper, talk or shout, radio and calls. /muteply is in JavaScript, and SARE has /mute.
get https://github.com/AvarianKnight/pma-voice 6c9d96ed7a02e30912f1a0ce92629bf9afbbca8c "$new/pma-voice"
sed -i "\\|server/\*\*/\*.js|d" "$new/pma-voice/fxmanifest.lua"
! grep -q '\.js.$' "$new/pma-voice/fxmanifest.lua" || die "pma-voice has changed"
sed -i "s/'mm_radio:client:use'/'qbx_radio:client:use'/" "$new/ox_inventory/data/items.lua"
grep -q "'qbx_radio:client:use'" "$new/ox_inventory/data/items.lua" || die "the radio in Qbox's items has changed"
# The items of the print shop and of fishing, before the last line of the list, and their pictures.
sed -i '$ { /^}/d }' "$new/ox_inventory/data/items.lua"
cat "$new/qbx_core/sare/world/items.lua" >> "$new/ox_inventory/data/items.lua"
cp -a "$new/qbx_core/sare/world/images/." "$new/ox_inventory/web/images/"
[[ $(tail -n 1 "$new/ox_inventory/data/items.lua") == '}' ]] || die "Qbox's items have changed"
# Its building, in a copy of the map. The map itself is kept for when this version does not start.
mkdir "$work/map" "$work/placed"
cp -p "$WORLD/layout.json" "$WORLD/props.json" "$work/map/" || die "there is no Port Meridian in $WORLD"
new_map=
made=$(python3 -I "$new/qbx_core/sare/world/place.py" "$WORLD" --unchanged)
OLD_MAP=/var/backups/sare/port-meridian-${made%% *}   # where the map from before is kept
case $made in
    '0.1.0 as made' | '0.2.0 as made')
        new_map=$work/world
        mkdir "$new_map"
        curl -fsSL --retry 3 -o "$work/map.zip" "$MAP" || die "could not download the new Port Meridian"
        echo "$MAP_SUM  $work/map.zip" | sha256sum --check --quiet || die "the new Port Meridian does not match its checksum"
        unzip -q "$work/map.zip" -d "$new_map"
        rm "$work/map.zip"
        cp -p "$new_map/layout.json" "$new_map/props.json" "$work/placed/" || die "the new Port Meridian is not complete"
        ;;
    '0.1.0 changed' | '0.2.0 changed')
        echo "Somebody has built on this Port Meridian, so it stays at ${made%% *}. The places of the jobs are"
        echo "made for the newest one: the hospital's beds stand elsewhere in yours." ;;
esac
[[ -n $new_map ]] || cp -p "$work/map/"* "$work/placed/"
[[ ! -d $WORLD/misprint ]] || cp -a "$WORLD/misprint" "$work/map/"
python3 -I "$new/qbx_core/sare/world/place.py" "$work/placed" "$new/qbx_core/sare/world" || die "the print shop does not fit in this map"
release sky_phone "$SKY_PHONE" "$SKY_PHONE_SUM"
cp -a "$new/qbx_core/sare/resources/." "$new/"
python3 -I "$new/qbx_core/sare/patches/sky_phone.py" "$new/sky_phone" || die "Sky Phone has changed"
python3 -I "$new/qbx_core/sare/patches/clockin.py" "$new" || die "one of Qbox's jobs has changed"
# The city hall in Port Meridian, in place of the one in Los Santos.
sed -i 's/vec3(-265.0, -963.6, 31.2)/vec3(2660.0, -1541.1, 10.34)/' "$new/qbx_cityhall/config/shared.lua"
sed -i 's/vec4(-262.79, -964.18, 30.22, 181.71)/vec4(2660.0, -1541.1, 10.34, 0.0)/' "$new/qbx_cityhall/config/client.lua"
grep -q 2660.0 "$new/qbx_cityhall/config/shared.lua" && grep -q 2660.0 "$new/qbx_cityhall/config/client.lua" ||
    die "qbx_cityhall's config has changed"

# The HUD: icons from Font Awesome Free, no font from a site that SARE blocks, and km/h.
hud=$new/qbx_hud/html
sed -i 's|https://pro.fontawesome.com/releases/v5.13.0/css/all.css|https://cdn.jsdelivr.net/npm/@fortawesome/fontawesome-free@5.15.4/css/all.min.css|' "$hud/index.html"
sed -i -E 's/@import url\([^)]*cdnfonts[^)]*\);//' "$hud/styles.css"
sed -i 's|content: "MPH";|content: "KM/H";|' "$hud/styles.css"
cat "$new/qbx_core/sare/hud.css" >> "$hud/styles.css"
# Its settings say that health always shows, as sare/resources/qbx_hud/config/shared.lua does.
sed -i '/initIsDynamicHealthChecked: function/,/},/s/return false;/return true;/' "$hud/app.js"
grep -A5 'initIsDynamicHealthChecked: function' "$hud/app.js" | grep -q 'return true;' || die "qbx_hud's page has changed"
grep -q fontawesome-free "$hud/index.html" && grep -q KM/H "$hud/styles.css" || die "qbx_hud's page has changed"

# A mark on the map has no height, so the finish of a race is a place on the map.
race=$new/qbx_streetraces/server/main.lua
sed -i 's/#(GetEntityCoords(ped) - finishCoords) > 20.0/#(GetEntityCoords(ped).xy - finishCoords.xy) > 20.0/' "$race"
grep -q 'finishCoords.xy' "$race" || die "qbx_streetraces has changed"

# Cars here have no spoilers, wheels or plates to choose between, and their
# coordinates are on the ground, so the camera begins higher and further away.
customs=$new/qbx_customs/client/menus/main.lua
sed -i -E '/^        \{\r?$/{N;/menus.main.parts/{N;N;N;N;N;d}}' "$customs"
cam=$new/qbx_customs/client/dragcam.lua
sed -i 's/^local angleY = 0.0/local angleY = 15.0/; s/initial or 5.0/initial or 7.0/' "$cam"
grep -q 'angleY = 15.0' "$cam" && grep -q 'or 7.0' "$cam" && ! grep -q 'menus.parts' "$customs" && grep -q 'menus.colors' "$customs" || die "qbx_customs has changed"

# What burglars can carry out stands in the rooms as props. A map without the rooms has no doors to them.
burglary=$new/qbx_houserobbery
sed -i "s|^    'client/main.lua'|&,\n    'client/props.lua',|" "$burglary/fxmanifest.lua"
grep -q "'client/props.lua'" "$burglary/fxmanifest.lua" || die "qbx_houserobbery has changed"
if ! grep -q '"home_tv"' "$work/placed/props.json"; then
    sed -i 's/^    houses = houses,/    houses = {}, -- this Port Meridian is older than its homes/' "$burglary/config/shared.lua"
    grep -q 'houses = {}, --' "$burglary/config/shared.lua" || die "qbx_houserobbery's config has changed"
fi

cat "$new/qbx_core/sare/lockpick.css" >> "$new/qbx_storerobbery/html/style.css"

# The hospital: which way 0 looks differs in SARE, and the duty texts were swapped.
ems=$new/qbx_ambulancejob/client
sed -i '/heading = (heading > 180) and heading - 180 or heading + 180/d' "$ems/hospital.lua"
sed -i "s/onduty and locale('text.onduty_button') or locale('text.offduty_button')/onduty and locale('text.offduty_button') or locale('text.onduty_button')/" "$ems/job.lua"
! grep -q 'heading > 180' "$ems/hospital.lua" && grep -q "onduty and locale('text.offduty_button')" "$ems/job.lua" ||
    die "qbx_ambulancejob has changed"

# Two metres to the middle of a car is too short here: a player beside it is not found.
police=$new/qbx_police/client
sed -i 's/lib.getClosestVehicle(coords)/lib.getClosestVehicle(coords, 4.0)/' "$police/interactions.lua" "$police/job.lua"
# SARE's players stand on their coordinates, GTA V's a metre above the ground.
sed -i -E 's/, 1, true\)$/, 0.0, true)/; s/, 0\.3\)$/, 0.0)/' "$new/qbx_police/server/objects.lua"
grep -q 'coords, 4.0' "$police/interactions.lua" && grep -q 'coords, 4.0' "$police/job.lua" &&
    ! grep -qE ', (1, true|0\.3)\)$' "$new/qbx_police/server/objects.lua" || die "qbx_police has changed"

# Noclip: SARE's headings are half a turn from GTA V's, and its players stand on their coordinates.
noclip=$new/qbx_adminmenu/client/admin.lua
sed -i 's/(360 + camRot.z) % 360/(180 + camRot.z) % 360/; s/0.0, 0.0, rot.z, 75.0/0.0, 0.0, rot.z + 180.0, 75.0/
    s/AttachCamToEntity(noclipCam, ent, 0.0, 0.0, 0.0, true)/AttachCamToEntity(noclipCam, ent, 0.0, 0.0, 1.7, true)/' "$noclip"
grep -q '180 + camRot' "$noclip" && grep -q 'rot.z + 180' "$noclip" && grep -q 'ent, 0.0, 0.0, 1.7' "$noclip" || die "qbx_adminmenu has changed"

# It picks 40 different cars, and would look for them forever: Port Meridian has five.
sed -i 's/while #currentVehicles < 40 do/while #currentVehicles < math.min(40, #config.vehicles) do/' "$new/qbx_scrapyard/server/main.lua"
grep -q 'math.min(40' "$new/qbx_scrapyard/server/main.lua" || die "qbx_scrapyard has changed"

step "Backup"
# Take Qbox's database along in the nightly backup too.
if [[ -f /usr/local/sbin/sare-backup ]] && ! grep -q qbox.db /usr/local/sbin/sare-backup; then
    sed -i "s|^\[\[ ! -f db/sare.db \]\].*|&\n[[ ! -f db/qbox.db ]] \|\| sqlite3 db/qbox.db \".backup '\$out/db/qbox.db'\"|" /usr/local/sbin/sare-backup
fi
[[ ! -x /usr/local/sbin/sare-backup ]] || /usr/local/sbin/sare-backup

if [[ -n ${QBX_AT_MIDNIGHT:-} ]]; then
    step "Waiting for the restart at midnight"
    if ! midnight && [[ $(players) != 0 ]]; then
        echo "There was no restart and somebody is playing. Next night."
        exit 0
    fi
fi

# Puts back what ran before, however far the change came, and starts it.
back() {
    set +e
    changing=
    systemctl stop sare
    if [[ -n $map_moved ]]; then
        rm -rf "$WORLD"
        mv "$OLD_MAP" "$WORLD"
    else
        rm -rf "$WORLD/misprint"
        cp -a "$work/map/." "$WORLD/"
    fi
    if [[ -n $qbx_moved ]]; then
        rm -rf "$QBX"
        [[ ! -d $before ]] || mv "$before" "$QBX"
    fi
    cat "$work/before.cfg" > "$CFG"
    systemctl start sare
    echo "ERROR: This Qbox did not start. What ran before is running again; the log is above" >&2
}

step "Change over"
cp -p "$CFG" "$work/before.cfg"
map_moved=
qbx_moved=
before=$work/before
changing=1
systemctl stop sare
mkdir -p "$(dirname "$QBX")" "$STATE"
echo "$version" > "$STATE/tried"
# The Qbox from before, for when the new one does not start.
[[ ! -d $QBX ]] || mv "$QBX" "$before"
qbx_moved=1
mv "$new" "$QBX"
chown -R --reference="$DATA/resources" "$DATA/resources/[local]"
# ox_inventory asks for a version of the original oxmysql. SARE's own says which
# one it follows since 0.74.0, but a server keeps the scripts it was made with.
sed -i "s/^version '1\.0\.0'/version '2.7.3'/" "$DATA/resources/[system]/oxmysql/fxmanifest.lua"
chown -R --reference="$WORLD/layout.json" "$work/placed" ${new_map:+"$new_map"}
if [[ -n $new_map ]]; then
    mkdir -p "$(dirname "$OLD_MAP")"
    rm -rf "$OLD_MAP"
    mv "$WORLD" "$OLD_MAP"
    map_moved=1
    mv "$new_map" "$WORLD"
fi
rm -rf "$WORLD/misprint"
cp -a "$work/placed/." "$WORLD/"
write_cfg on
if [[ $auto == on ]]; then
    # public.cfg runs last, and is where the admin panel then changes them.
    own=$DATA/public.cfg
    [[ -f $own ]] || own=$CFG
    for setting in "sv_restartTimes \"$RESTARTS\"" "sv_timeZone \"$ZONE\""; do
        grep -qsE "^[^#]*\b${setting%% *}\b" "$DATA"/*.cfg || printf '\nset %s\n' "$setting" >> "$own"
    done
fi
if ! start on; then
    cat "$work/log" >&2 || true   # there is none if it did not even begin
    exit 1   # and back()
fi
changing=
echo "$version" > "$STATE/installed"

if [[ -n $clean ]]; then
    step "Clean up"
    # What Qbox does not use: everything but the managers, chat, moderation and
    # oxmysql, the map's spawn points, and your own scripts in [local].
    cd "$DATA"
    unused=()
    for item in resources/\[sarebox\] resources/\[examples\] resources/\[gamemodes\] resources/\[sare-rp\]/* db/sare.db*; do
        [[ ! -e $item || $item == */sare-rp-map ]] || unused+=("$item")
    done
    if [[ ${#unused[@]} -gt 0 ]]; then
        # The first copy has everything; do not replace it when run again.
        copy=$OLD
        [[ ! -e $OLD ]] || copy=${OLD%.tar.gz}-$(date +%F-%H%M%S).tar.gz
        mkdir -p "$(dirname "$copy")"
        (umask 077 && tar -czf "$copy" -- "${unused[@]}")
        tar -tzf "$copy" >/dev/null
        systemctl stop sare
        rm -rf -- "${unused[@]}"
        start on || { cat "$work/log" >&2; die "the server did not start; the removed files are in $copy"; }
        printf 'Removed: %s\n' "${unused[@]}"
        echo "A copy is in $copy"
    fi
fi

if [[ $auto == on ]]; then
    step "Automatic updates"
    cat > "$AUTO.new" <<UPDATE
#!/usr/bin/env bash
# Changes to the newest version of $FORK during the restart at midnight.
set -euo pipefail
new=\$(git ls-remote $FORK refs/heads/main | cut -f1)
[[ \$new =~ ^[0-9a-f]{40}\$ ]] || { echo "No answer from GitHub."; exit 1; }
# Also not one that did not start last time. A new map needs its print shop again.
if grep -qx "\$new" $STATE/installed; then
    [[ ! -d $WORLD/misprint ]] || exit 0
elif grep -qx "\$new" $STATE/tried; then
    exit 0
fi
work=\$(mktemp -d); trap 'rm -rf "\$work"' EXIT
git init -q "\$work"
git -C "\$work" fetch -q --depth 1 $FORK "\$new"
git -C "\$work" show FETCH_HEAD:sare/install-vps.sh > "\$work/install.sh"
SARE_ROOT=$ROOT QBX_REF=\$new QBX_AT_MIDNIGHT=1 bash "\$work/install.sh" --auto
UPDATE
    chmod 755 "$AUTO.new"
    mv "$AUTO.new" "$AUTO"   # it may be what runs this
    cat > "$UNITS/sare-qbox-update.service" <<UNIT
[Unit]
Description=Update Qbox on the SARE server
After=network-online.target

[Service]
Type=oneshot
ExecStart=$AUTO
UNIT
    # Early enough to download everything before the restart at midnight.
    cat > "$UNITS/sare-qbox-update.timer" <<UNIT
[Unit]
Description=Nightly update of Qbox

[Timer]
OnCalendar=*-*-* 23:40 $ZONE
AccuracySec=1s

[Install]
WantedBy=timers.target
UNIT
    systemctl daemon-reload
    systemctl enable sare-qbox-update.timer
    systemctl restart sare-qbox-update.timer   # it may run already, with other times
    echo "On, every night in the restart at 00:00. What it did: journalctl -u sare-qbox-update"
fi

cat <<DONE

QBOX IS RUNNING.
Players make a new character when they join. The panel and its accounts are the same.
Back to the old scripts: sudo bash "$QBX/qbx_core/sare/install-vps.sh" --undo
DONE
