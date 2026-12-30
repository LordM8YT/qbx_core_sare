#!/usr/bin/env python3
"""Puts the MISPRINT print shop into the Port Meridian of a server, or takes it out.

    python3 place.py <content/sare-rp-meridian> <folder with misprint/>
    python3 place.py <content/sare-rp-meridian> --remove
    python3 place.py <content/sare-rp-meridian> --unchanged

It adds files in misprint/, objects called "Misprint ..." in layout.json and one
prop in props.json, and takes away one fig tree that would grow into the back room.
Running it again replaces the shop, and --remove also puts the tree back. Prints
what it did. --unchanged changes nothing: it prints the map's version and whether
somebody has built on it, not counting the shop.
"""
import hashlib
import json
import os
import shutil
import sys

AT = (542.25, -165.7, 6.22)     # the middle of the shop door, in the world's metres
TREE = ('fig_tree', 529.5, -162.523, 6.174, 4.236, 0.849)
PROP = 'misprint_inside'        # what is inside: a prop, so it is left out from far away
# What `number` gives for each version of Port Meridian.
MADE = {
    '0.1.0': '597bf1008a3e6d146f3d79918ad7ac47c921b526c10da7be1315f19f03c378fd',
    '0.2.0': 'b22ec6c5021332126bc0ed0e81c9f372ff241ed484a5133d7ca243bbf6f04a4a',
    '0.3.0': '60d5ff90a764b5ca3486e86487436ea89e89fcd2b916c580c42cb1a7a94229d4',
}


def read(path):
    with open(path, encoding='utf-8') as f:
        return json.load(f)


def write(path, data):
    """Whole or not at all, with the owner and rights the file had."""
    old = os.stat(path)
    with open(path + '.new', 'w', encoding='utf-8') as f:
        json.dump(data, f, separators=(',', ':'))
    os.chmod(path + '.new', old.st_mode & 0o777)
    if hasattr(os, 'chown'):
        os.chown(path + '.new', old.st_uid, old.st_gid)
    os.replace(path + '.new', path)


def number(pack):
    """A number for everything that stands in the map, but for the shop and its tree."""
    layout, props = read(os.path.join(pack, 'layout.json')), read(os.path.join(pack, 'props.json'))
    names = [m['name'] for m in props['models']]
    nodes = [n for n in layout['nodes'] if n['name'] != 'Misprint' and not n['name'].startswith('Misprint ')]
    things = sorted([names[i[0]], *i[1:]] for i in props['instances']
                    if names[i[0]] != PROP and [names[i[0]], *i[1:3]] != list(TREE[:3]))
    return hashlib.sha256(json.dumps([layout['settings'], nodes, things], sort_keys=True).encode()).hexdigest()


def main(pack, source):
    layout_file, props_file = os.path.join(pack, 'layout.json'), os.path.join(pack, 'props.json')
    layout, props = read(layout_file), read(props_file)
    ours = {n['id'] for n in layout['nodes'] if n['name'] == 'Misprint' or n['name'].startswith('Misprint ')}
    layout['nodes'] = [n for n in layout['nodes'] if n['id'] not in ours]
    # Copies name their model by its number, so ours has to be the last one.
    at = next((i for i, m in enumerate(props['models']) if m['name'] == PROP), None)
    if at is not None:
        if at != len(props['models']) - 1:
            sys.exit('props.json has other props after the print shop')
        props['models'].pop()
        props['instances'] = [i for i in props['instances'] if i[0] != at]
    tree = next((i for i, m in enumerate(props['models']) if m['name'] == TREE[0]), None)
    if tree is not None:
        props['instances'] = [i for i in props['instances'] if [i[0], *i[1:3]] != [tree, *TREE[1:3]]]
        if source is None:
            props['instances'].append([tree, *TREE[1:]])
    if source is not None:
        for name in ('outside', 'inside-0', 'inside-1', 'inside-2', 'door_1', 'door_2', 'door_3', 'door_4'):
            if not os.path.isfile(os.path.join(source, 'misprint', name + '.glb')):
                sys.exit(f'{name}.glb is missing')
        nodes = read(os.path.join(source, 'misprint', 'nodes.json'))
        # Lamps hang on the prop: SARE 0.95.0 does not light objects that are only a lamp.
        lamps = [n for n in nodes if 'light' in n and 'asset' not in n]
        nodes = [n for n in nodes if n not in lamps]
        lights = [{**n['light'], 'offset': [round(a + b, 4) for a, b in zip(n['position'], n['light']['offset'])]} for n in lamps]
        props['models'].append({'name': PROP, 'lods': [f'misprint/inside-{i}.glb' for i in range(3)], 'lights': lights})
        props['instances'].append([len(props['models']) - 1, *AT, 0.0, 1.0])
        # Numbers after the world's own, which keep theirs.
        number = max([n['id'] for n in layout['nodes']] + [layout['next_id']])
        for n in nodes:
            number += 1
            place = [round(a + b, 4) for a, b in zip(AT, n.pop('position', (0, 0, 0)))]
            layout['nodes'].append({
                'id': number, 'name': n.pop('name'),
                'transform': {'position': place, 'rotation': [0, 0, n.pop('turn', 0)], 'scale': [1, 1, 1]}, **n})
        # A door's behaviour names the objects it moves; the world wants their numbers.
        numbers = {n['name']: n['id'] for n in layout['nodes'] if n['name'].startswith('Misprint ')}
        for n in layout['nodes']:
            if n['name'] in numbers and 'gameplay' in n:
                for action in n['gameplay']['actions']:
                    action['node'] = numbers[action['node']]
        layout['next_id'] = number + 1
        shutil.rmtree(os.path.join(pack, 'misprint'), ignore_errors=True)
        shutil.copytree(os.path.join(source, 'misprint'), os.path.join(pack, 'misprint'),
                        ignore=shutil.ignore_patterns('nodes.json'))
    write(props_file, props)
    write(layout_file, layout)
    if source is None:
        shutil.rmtree(os.path.join(pack, 'misprint'), ignore_errors=True)
    print('The print shop is ' + ('gone.' if source is None else 'at Harbor Avenue and Commerce Avenue.'))


if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    if sys.argv[2] == '--unchanged':
        made = read(os.path.join(sys.argv[1], 'content.json'))['version']
        print(made, 'as made' if number(sys.argv[1]) == MADE.get(made) else 'changed')
        sys.exit()
    main(sys.argv[1], None if sys.argv[2] == '--remove' else sys.argv[2])
