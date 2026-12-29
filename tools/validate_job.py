#!/usr/bin/env python3
"""Structural validator for tiered LuAshitacast job files (NIN/BST format).
usage: python3 -I validate_job.py JOB.lua [JOB2.lua ...]   (every file given is checked)
Checks: syntax (luaparse), every gear slot is a list, any optional ranks strictly descending per slot,
Name/Level present, required engine pieces present."""
import os, re, subprocess, sys
SYNTAX = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'syntax.js')

def check(path):
    src = open(path, encoding='utf-8').read()
    lines = src.split('\n')
    errs, warns = [], []
    r = subprocess.run(['node', SYNTAX, path], capture_output=True, text=True)
    if r.returncode != 0: errs.append(r.stdout.strip())
    SLOTS = {'Main','Sub','Range','Ammo','Head','Neck','Ear1','Ear2','Body','Hands','Ring1','Ring2','Back','Waist','Legs','Feet'}
    ent = re.compile(r"^\s*\{\s*Name\s*=\s*'((?:[^'\\]|\\.)*)'(.*)\},?\s*(--.*)?$")
    in_sets = False; set_name = None; slot = None; last_rank = None; n_entries = 0; n_slots = 0
    for i, ln in enumerate(lines, 1):
        s = ln.rstrip()
        if re.match(r'^local\s+sets\s*=\s*\{', s): in_sets = True; continue
        if not in_sets: 
            m = re.match(r'^local\s+(\w+)\s*=\s*\{', s)
            if m and not s.strip().endswith('}'): set_name = m.group(1); slot = None
            elif re.match(r'^\}', s): set_name = None; slot = None
        else:
            if re.match(r'^\}', s): in_sets = False; set_name = None; slot = None; continue
            m = re.match(r'^    (\w+)\s*=\s*\{(.*)$', s)
            if m: set_name = m.group(1); slot = None; continue
            if re.match(r'^    \},?', s): set_name = None; slot = None; continue
        m = re.match(r'^\s{8}(\w+)\s*=\s*(.*)$', s) if in_sets else re.match(r'^\s{4}(\w+)\s*=\s*(.*)$', s) if set_name else None
        if m and m.group(1) in SLOTS:
            rest = m.group(2).strip()
            if rest.startswith('{') : slot = m.group(1); last_rank = None; n_slots += 1
            else: errs.append(f'{i}: [{set_name}.{m.group(1)}] plain (non-list) slot: {rest[:50]}'); slot = None
            continue
        if slot:
            m = ent.match(s)
            if m:
                n_entries += 1; name, rest = m.group(1), m.group(2)
                lv = re.search(r'Level\s*=\s*(-?\d+)', rest); rk = re.search(r'Rank\s*=\s*(-?\d+)', rest)
                if not lv: errs.append(f'{i}: [{set_name}.{slot}] {name}: missing Level')
                if not rk: continue
                rk = int(rk.group(1))
                if last_rank is not None and rk >= last_rank: errs.append(f'{i}: [{set_name}.{slot}] {name}: Rank {rk} not < previous {last_rank}')
                last_rank = rk
            elif re.match(r'^\s*\},?\s*(--.*)?$', s): slot = None
            elif s.strip() and not s.strip().startswith('--'): warns.append(f'{i}: [{set_name}.{slot}] unrecognised line: {s.strip()[:60]}')
    REQ = ['RefreshTierSets', 'BuildLevelSet', 'weapon_override_below_level', 'GetLevelWeaponSet', 'Idle_Priority', 'tierDefs', 'GetResource', 'CountOwned', 'resource.Level']
    for k in REQ:
        if k not in src: errs.append(f'engine: missing "{k}"')
    if 'RefreshTierSets(true)' not in src: errs.append('engine: OnLoad must call RefreshTierSets(true)')
    for fn in re.findall(r'profile\.(Handle(?:Ability|Preshot|Midshot|Weaponskill|Default|Precast|Midcast))\s*=\s*function', src):
        body = src.split('profile.'+fn, 1)[1][:400]
        if 'RefreshTierSets' not in body: warns.append(f'{fn}: does not call RefreshTierSets() near its start')
    print(f'{path}: {n_slots} slots, {n_entries} entries, {len(errs)} errors, {len(warns)} warnings')
    for e in errs[:60]: print('  ERROR', e)
    for w in warns[:20]: print('  warn ', w)
    if len(errs) > 60: print(f'  ... {len(errs)-60} more errors')
    return not errs

if len(sys.argv) < 2: sys.exit(__doc__)
results = [check(p) for p in sys.argv[1:]]
sys.exit(0 if all(results) else 1)
