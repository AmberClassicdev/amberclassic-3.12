"""Lit les scripts .luaobj de deux versions et dit lesquels portent du code (blocs ou fonctions) et lesquels n'ont que des réglages.

    python3 -I scripts.py <dossier du jeu> <sortie.json>
"""
import collections, hashlib, json, os, struct, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lupa.lua51 as L
from conv import conv

NOPS = ('dofile', 'DoLuaShared', 'GetAttackRange', 'require')
rt = L.LuaRuntime(unpack_returned_tuples=True, encoding='latin-1', register_eval=False, register_builtins=False)
rt.execute("NOPS = {'dofile', 'DoLuaShared', 'GetAttackRange', 'require'}")
rt.execute('''STD = {pairs=1, ipairs=1, math=1, table=1, string=1, type=1, tostring=1, tonumber=1, next=1, unpack=1}''')
dump = rt.eval('string.dump')
charge = rt.eval("""function(s)
  local f, e = loadstring(s); if not f then return nil, e end
  local env = setmetatable({}, {__index = function(t, k)
    if STD[k] then return _G[k] end
    return '$' .. tostring(k)
  end})
  for _, n in ipairs(NOPS) do rawset(env, n, function() return 0 end) end
  rawset(env, 'Make3DPoint', function(x, y, z) return {x = x, y = y, z = z} end)
  setfenv(f, env)
  local n = 0
  debug.sethook(function() error('trop long') end, '', 2000000)
  local ok, er = pcall(f); debug.sethook()
  return env, (not ok) and tostring(er) or nil
end""")


def empreinte(b):
    """Empreinte d'une fonction sans ses numéros de ligne ni ses noms de débogage : seul le code et ses constantes comptent."""
    h = hashlib.md5(); p = 12

    def i32():
        nonlocal p
        v = struct.unpack_from('<i', b, p)[0]; p += 4
        return v

    def ch():
        nonlocal p
        n = struct.unpack_from('<Q', b, p)[0]; p += 8 + n
        return b[p - n:p]

    def proto():
        nonlocal p
        ch(); i32(); i32(); h.update(b[p:p + 4]); p += 4
        n = i32(); h.update(b[p:p + 4 * n]); p += 4 * n
        for _ in range(i32()):
            t = b[p]; p += 1; h.update(bytes([t]))
            if t == 1: h.update(b[p:p + 1]); p += 1
            elif t == 3: h.update(b[p:p + 8]); p += 8
            elif t == 4: h.update(ch())
        for _ in range(i32()): proto()
        n = i32(); p += 4 * n
        for _ in range(i32()): ch(); i32(); i32()
        for _ in range(i32()): ch()
    proto()
    assert p == len(b), (p, len(b))
    return h.hexdigest()[:8]


def py(v, d=0):
    t = L.lua_type(v)
    if d > 40: return '<profond>'
    if t == 'table':
        k = list(v.keys())
        if k and all(isinstance(x, int) for x in k): return [py(v[x], d + 1) for x in sorted(k)]
        return {str(x): py(v[x], d + 1) for x in k}
    if t == 'function': return '<fonction>' if d == 0 else '<fonction ' + empreinte(dump(v).encode('latin-1')) + '>'
    return v


def blocs(v, c):
    if isinstance(v, dict):
        if isinstance(v.get('Function'), str): c[v['Function'].lstrip('$')] += 1
        for x in v.values(): blocs(x, c)
    elif isinstance(v, list):
        for x in v: blocs(x, c)


def main():
    racine, sortie = sys.argv[1:3]
    res = {}
    for b, _, fs in os.walk(racine):
        for f in sorted(fs):
            if not f.lower().endswith('.luaobj'): continue
            p = os.path.join(b, f); rel = os.path.relpath(p, racine).replace('\\', '/')
            try:
                env, err = charge(conv(open(p, 'rb').read()))
                g = {k: v for k, v in py(env).items() if k not in NOPS + ('Make3DPoint',)} if env is not None else {}
                g = g if isinstance(g, dict) else {str(i + 1): x for i, x in enumerate(g)}
            except Exception as e:
                g, err = {}, repr(e)
            c = collections.Counter(); blocs(g, c)
            fn = [k for k, v in g.items() if isinstance(v, str) and v.startswith('<fonction ')]
            utiles = {k: n for k, n in c.items() if not k.startswith('BBPreload')}
            res[rel] = dict(globales=g, blocs=dict(c), blocs_utiles=utiles, fonctions=fn, erreur=err)
    json.dump(res, open(sortie, 'w'), indent=0, sort_keys=True, default=str)
    print(len(res), 'scripts ;', sum(1 for r in res.values() if r['blocs_utiles']), 'avec blocs ;', sum(1 for r in res.values() if r['fonctions']),
          'avec fonctions ;', sum(1 for r in res.values() if r['erreur']), 'erreurs')


if __name__ == '__main__': main()
