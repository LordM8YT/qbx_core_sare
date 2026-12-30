#!/usr/bin/env python3
"""Makes Qbox's jobs start only for players who have clocked in: clockin.py <the folder of the resources>.

Only the start of a job asks. Who clocks out on the way still brings the car back and gets paid.
"""
import os
import sys

HERE = 'exports.qbx_core:ClockedIn()'
THERE = 'exports.qbx_core:ClockedIn(source)'
EDITS = {
    'qbx_taxijob/client/main.lua': [
        ('local function taxiGarage()\n', f'    if not {HERE} then return end\n'),
        ("RegisterNetEvent('qb-taxi:client:DoTaxiNpc', function()\n", f'    if not {HERE} then return end\n')],
    'qbx_taxijob/server/main.lua': [
        ("lib.callback.register('qb-taxi:server:spawnTaxi', function(source, model, coords)\n", f'    if not {THERE} then return end\n')],
    'qbx_busjob/client/main.lua': [('local function busGarage()\n', f'    if not {HERE} then return end\n')],
    'qbx_busjob/server/main.lua': [
        ("lib.callback.register('qbx_busjob:server:spawnBus', function(source, model)\n", f'    if not {THERE} then return end\n')],
    'qbx_garbagejob/client/main.lua': [
        ("AddEventHandler('qb-garbagejob:client:RequestRoute', function()\n", f'    if not {HERE} then return end\n')],
    'qbx_garbagejob/server/main.lua': [
        ("lib.callback.register('garbagejob:server:newShift', function(source)\n", f'    if not {THERE} then return false end\n')],
    'qbx_truckerjob/client/main.lua': [('local function openMenuGarage()\n', f'    if not {HERE} then return end\n')],
    'qbx_truckerjob/server/main.lua': [
        ("RegisterNetEvent('qbx_truckerjob:server:doBail', function(veh)\n", f'    if not {THERE} then return end\n')],
    'qbx_towjob/client/main.lua': [
        ("RegisterNetEvent('qb-tow:client:TakeOutVehicle', function(data)\n", f'    if not {HERE} then return end\n'),
        # Clocking out does not keep anybody from ending the search for wrecks.
        ('            NpcOn = true\n            createPickup()\n', None)],
    'qbx_towjob/server/main.lua': [
        ("RegisterNetEvent('qb-tow:server:DoBail', function(takeBail, vehInfo)\n", f'    if takeBail and not {THERE} then return end\n')],
}

for name, edits in EDITS.items():
    path = os.path.join(sys.argv[1], name)
    with open(path, encoding='utf-8', newline='') as f:
        text = f.read()
    end = '\r\n' if '\r\n' in text else '\n'
    text = text.replace('\r\n', '\n')
    for start, line in edits:
        if text.count(start) != 1:
            sys.exit(f'{name} has changed: {text.count(start)} times {start!r}')
        new = start + line if line else f'            if not {HERE} then return end\n{start}'
        text = text.replace(start, new)
    with open(path, 'w', encoding='utf-8', newline='') as f:
        f.write(text.replace('\n', end))
