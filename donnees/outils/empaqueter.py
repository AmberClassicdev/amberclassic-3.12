"""Met un dossier dans une archive .tar.zst.   python3 -I empaqueter.py <dossier> <sortie.tar.zst> [--ext .a,.b]"""
import os, sys, tarfile
import zstandard
d, s = sys.argv[1:3]
ext = tuple(sys.argv[4].split(',')) if len(sys.argv) > 4 else None
n = 0
with open(s, 'wb') as f, zstandard.ZstdCompressor(level=3, threads=3).stream_writer(f) as z, tarfile.open(fileobj=z, mode='w|') as t:
    for b, ds, fs in os.walk(d):
        ds.sort()
        for x in sorted(fs):
            if ext is None or x.lower().endswith(ext):
                p = os.path.join(b, x); t.add(p, os.path.relpath(p, d)); n += 1
print(n, os.path.getsize(s))
