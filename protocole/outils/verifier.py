#!/usr/bin/env python3
"""Passe des replays decodes par replay/lrf.py dans formats312.py et replication312.py.

usage : verifier.py replay.jsonl.gz [...]
Chaque paquet distinct des canaux 1 a 4 doit etre lu jusqu'a son dernier octet. Code de sortie 1 au moindre ecart.
"""
import collections
import concurrent.futures
import gzip
import json
import struct
import sys

import formats312
import replication312


def unbatch(b):
    """Lot 0xFF : u8 nombre, u8 taille + premier paquet, puis octet de bits (0 : meme numero, 1 : net id relatif, 2-7 : taille)."""
    size = b[2]
    p = 3 + size
    out = [b[3:p]]
    op, unit = b[3], struct.unpack_from('<I', b, 4)[0]
    for _ in range(b[1] - 1):
        bits = b[p]
        p += 1
        size = bits >> 2
        if not bits & 1:
            op = b[p]
            p += 1
        if bits & 2:
            unit = (unit + struct.unpack_from('<b', b, p)[0]) & 0xFFFFFFFF
            p += 1
        else:
            unit, = struct.unpack_from('<I', b, p)
            p += 4
        if size == 63:
            size = b[p]
            p += 1
        out.append(bytes([op]) + struct.pack('<I', unit) + b[p:p + size])
        p += size
    if p != len(b):
        raise ValueError(f'lot lu jusqu\'a {p} sur {len(b)}')
    return out


def replicated(b, sets_of):
    for unit, sets in replication312.sets(b):
        sets_of[unit].extend(sets.items())


def fits(table, sets):
    try:
        for s, (bits, raw) in sets:
            v = replication312.values(table[s], bits, raw)
            if v.get('mIsTargetable', 0) > 1 or any(isinstance(x, float) and not abs(x) < 1e9 for x in v.values()):
                return False
        return True
    except (KeyError, ValueError):
        return False


def check(path):
    good, bad, sets_of, seen = 0, collections.Counter(), collections.defaultdict(list), set()
    with gzip.open(path, 'rt') as f:
        header = json.loads(next(f))['header']
        for line in f:
            p = json.loads(line)
            if p.get('ch') not in (1, 2, 3, 4) or 'hex' not in p or p['hex'] in seen:
                continue
            seen.add(p['hex'])
            b = bytes.fromhex(p['hex'])
            for q in unbatch(b) if b[:1] == b'\xff' and not header.get('spectatorMode') else [b]:
                try:
                    formats312.check(q)
                    good += 1
                    if q[0] == 0xC4:
                        replicated(q, sets_of)
                except KeyError:
                    bad[f'{formats312.opcode(q):03X} sans regle'] += 1
                except ValueError as error:
                    bad[f'{formats312.opcode(q):03X} {error}'] += 1
    orphans = sum(not any(fits(t, s) for t in replication312.TABLES.values()) for s in sets_of.values())
    return path, header.get('clientVersion'), good, bad, len(sets_of), orphans


def main(paths):
    failed = False
    with concurrent.futures.ProcessPoolExecutor() as pool:
        for path, version, good, bad, units, orphans in pool.map(check, paths):
            print(f'{path} ({version}) : {good} paquets conformes, {sum(bad.values())} ecarts ; '
                  f'{units} unites repliquees, {orphans} sans table')
            for what, n in bad.most_common(20):
                print(f'    {n} x {what}')
            failed |= bool(bad or orphans)
    return failed


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
