"""Pseudo-code of every method of an AIR client (expression level, gotos kept). Usage: decomp.py <client folder> <output.txt>"""
import sys, os, glob
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from swfabc import *

BIN = {0xa0:'+',0xa1:'-',0xa2:'*',0xa3:'/',0xa4:'%',0xa5:'<<',0xa6:'>>',0xa7:'>>>',0xa8:'&',0xa9:'|',0xaa:'^',0xab:'==',0xac:'===',0xad:'<',0xae:'<=',0xaf:'>',0xb0:'>=',0xc5:'-',0xc6:'-',0xc7:'*',0xc5:'+',0xb4:'in',0xb1:'instanceof',0xb3:'is',0x87:'as'}
CMP = {0x0c:'!<',0x0d:'!<=',0x0e:'!>',0x0f:'!>=',0x13:'==',0x14:'!=',0x15:'<',0x16:'<=',0x17:'>',0x18:'>=',0x19:'===',0x1a:'!=='}
def sh(n): return n.split('::')[-1]

def rt(a, i):
    k = a.mns[i][0] if i else 'Q'
    return {'ML':1,'RTQ':1,'RTQL':2}.get(k, 0)

def body(a, code, params, funcs):
    r = R(code); ins = []; targets = set()
    while r.p < len(code):
        at = r.p; op = r.u8()
        if op == 0x1b:
            d = at + r.s24(); c = r.u30(); cs = [at + r.s24() for _ in range(c + 1)]
            ins.append((at, op, [cs, d])); targets |= set(cs) | {d}; continue
        if op == 0xef: r.u8(); r.u30(); r.u8(); r.u30(); continue
        f = OPS.get(op)
        if f is None: ins.append((at, op, None)); break
        if f == '': arg = None
        elif f == 'm': arg = r.u30()
        elif f == 'ma': arg = (r.u30(), r.u30())
        elif f == 's': arg = a.strs[r.u30()]
        elif f == 'j': d = r.s24(); arg = r.p + d; targets.add(arg)
        elif f == 'u': arg = r.u30()
        elif f == 'b': arg = r.u8(); arg = arg - 256 if op == 0x24 and arg > 127 else arg
        elif f == 'uu': arg = (r.u30(), r.u30())
        if op in (0xf0, 0xf1, 0xf2): continue
        ins.append((at, op, arg))
    out = []; st = []; pend = {}; dead = False
    def pop(n=1):
        v = [st.pop() if st else '<?>' for _ in range(n)]
        return v[::-1]
    def loc(n): return 'this' if n == 0 else ('a%d' % n if n <= params else 'v%d' % n)
    def name(m):
        k = rt(a, m)
        if k == 1:
            x = pop()[0]; return '[' + x + ']' if a.mns[m][0] == 'ML' else sh(a.mn(m))
        if k == 2: x = pop(2); return '[' + x[1] + ']'
        return sh(a.mn(m))
    def dot(o, n): return n if o in ('', 'scope') else (o + n if n.startswith('[') else o + '.' + n)
    def emit(s): out.append('    ' + s)
    prev = None
    for idx, (at, op, g) in enumerate(ins):
        if at in targets:
            if at in pend:
                for kind, lhs in reversed(pend.pop(at)):
                    if dead and kind == '?': st.append(lhs); dead = False; continue
                    if kind == '?': x = pop()[0]; st.append('{%s | %s}' % (lhs, x))
                    else: x = pop()[0]; st.append('(%s %s %s)' % (lhs, kind, x))
            out.append('  L%d:' % at)
        dead = False
        if op in (0x02, 0x09, 0x30, 0x1d, 0x08, 0x1c, 0x03): 
            if op in (0x30, 0x1c): pop()
            if op == 0x03: emit('throw ' + pop()[0])
        elif op in (0x70,0x73,0x74,0x75,0x76,0x77,0x82,0x85,0x72,0x78,0x81,0x83,0x84,0x71,0x88,0x80): pass
        elif op == 0x20: st.append('null')
        elif op == 0x21: st.append('undefined')
        elif op in (0x24, 0x25): st.append(str(g - 65536 if op == 0x25 and g > 32767 else g))
        elif op == 0x26: st.append('true')
        elif op == 0x27: st.append('false')
        elif op == 0x28: st.append('NaN')
        elif op == 0x2c: st.append(repr(g))
        elif op == 0x2d: st.append(str(a.ints[g]))
        elif op == 0x2e: st.append(str(a.uints[g]))
        elif op == 0x2f: st.append(str(a.dbls[g]))
        elif op == 0x31: st.append('ns')
        elif op == 0x2a: x = pop()[0]; st += [x, x]
        elif op == 0x2b: x = pop(2); st += [x[1], x[0]]
        elif op == 0x29:
            x = pop()[0]
            nx = ins[idx-1]
            if '(' in x and nx[1] not in CMP and nx[1] not in (0x11, 0x12): emit(x)
        elif 0xd0 <= op <= 0xd3: st.append(loc(op - 0xd0))
        elif op == 0x62: st.append(loc(g))
        elif op == 0x63: emit('%s = %s' % (loc(g), pop()[0]))
        elif 0xd4 <= op <= 0xd7: emit('%s = %s' % (loc(op - 0xd4), pop()[0]))
        elif op == 0x57: st.append('activation')
        elif op == 0x64: st.append('')
        elif op == 0x65: st.append('' if g == 0 else 'scope')
        elif op in (0x5d, 0x5e): name(g); st.append('')
        elif op == 0x60: st.append(sh(a.mn(g)))
        elif op == 0x66: n = name(g); st.append(dot(pop()[0], n))
        elif op == 0x04: n = name(g); st.append('super.' + n); 
        elif op in (0x61, 0x68): v = pop()[0]; n = name(g); emit('%s = %s' % (dot(pop()[0], n), v))
        elif op == 0x05: v = pop()[0]; n = name(g); pop(); emit('super.%s = %s' % (n, v))
        elif op == 0x6a: n = name(g); st.append('delete ' + dot(pop()[0], n))
        elif op == 0x59: name(g); pop(); st.append('xml')
        elif op in (0x46, 0x4c, 0x4f, 0x4a, 0x45, 0x4e):
            args = ', '.join(pop(g[1])); n = name(g[0]); o = pop()[0]
            if op in (0x45, 0x4e): o = 'super'
            e = ('new ' if op == 0x4a else '') + dot(o, n) + '(' + args + ')'
            if op in (0x4f, 0x4e): emit(e)
            else: st.append(e)
        elif op == 0x41: args = ', '.join(pop(g)); pop(); f = pop()[0]; st.append('%s(%s)' % (f, args))
        elif op == 0x42: args = ', '.join(pop(g)); st.append('new %s(%s)' % (pop()[0], args))
        elif op == 0x49: args = ', '.join(pop(g)); pop(); emit('super(%s)' % args)
        elif op == 0x53: args = ','.join(pop(g)); st.append('%s.<%s>' % (pop()[0], args))
        elif op == 0x55: x = pop(2 * g); st.append('{' + ', '.join(x[i] + ':' + x[i+1] for i in range(0, len(x), 2)) + '}')
        elif op == 0x56: st.append('[' + ', '.join(pop(g)) + ']')
        elif op == 0x40: st.append('function#%d' % g); funcs.append(g)
        elif op == 0x58: pop(); st.append('newclass')
        elif op == 0x5a: st.append('error')
        elif op in (0x6c,): st.append(pop()[0] + '.slot%d' % g)
        elif op == 0x6d: v = pop(2); emit('%s.slot%d = %s' % (v[0], g, v[1]))
        elif op in BIN: x = pop(2); st.append('(%s %s %s)' % (x[0], BIN[op], x[1]))
        elif op == 0x86: st[-1:] = ['(%s as %s)' % ((st or ['?'])[-1], sh(a.mn(g)))]
        elif op == 0xb2: st[-1:] = ['(%s is %s)' % ((st or ['?'])[-1], sh(a.mn(g)))]
        elif op == 0x96: st.append('!' + pop()[0])
        elif op == 0x97: st.append('~' + pop()[0])
        elif op == 0x95: st.append('typeof ' + pop()[0])
        elif op in (0x90, 0xc4): st.append('-' + pop()[0])
        elif op in (0x91, 0xc0): st.append('(%s + 1)' % pop()[0])
        elif op in (0x93, 0xc1): st.append('(%s - 1)' % pop()[0])
        elif op in (0x92, 0xc2): emit(loc(g) + '++')
        elif op in (0x94, 0xc3): emit(loc(g) + '--')
        elif op == 0x32: st.append('hasnext(%s)' % loc(g[0]))
        elif op in (0x1e, 0x23): x = pop(2); st.append('%s(%s)' % ('nextname' if op == 0x1e else 'nextvalue', x[0]))
        elif op == 0x10:
            if g > at and st: pend.setdefault(g, []).append(('?', st.pop()))
            emit('goto L%d' % g); dead = True
        elif op in (0x11, 0x12):
            c = pop()[0]
            if idx + 1 < len(ins) and ins[idx+1][1] == 0x29 and st and g > at:
                pend.setdefault(g, []).append(('||' if op == 0x11 else '&&', c))
            else: emit('if (%s%s) goto L%d' % ('' if op == 0x11 else 'not ', c, g))
        elif op in CMP: x = pop(2); emit('if (%s %s %s) goto L%d' % (x[0], CMP[op], x[1], g))
        elif op == 0x1b: emit('switch %s cases %s default L%d' % (pop()[0], ['L%d' % x for x in g[0]], g[1]))
        elif op == 0x47: emit('return')
        elif op == 0x48: emit('return ' + pop()[0])
        else: emit('?op%02x %s' % (op, g))
    return out

def main(root, outp):
    files = sorted(set(glob.glob(root + '/**/*.dat', recursive=True) + glob.glob(root + '/**/*.swf', recursive=True)))
    out = open(outp, 'w')
    for p in files:
        rel = os.path.relpath(p, root)
        if rel.startswith(('assets', 'css')) or '/themes/' in rel: continue
        try: abcs = load_all([p])
        except Exception as e: print('ERR', rel, e); continue
        for _, a in abcs:
            def write(title, mi, depth=0):
                m = a.methods[mi]; 
                if not m['body']: return
                funcs = []
                try: b = body(a, m['body'], len(m['params']), funcs)
                except Exception as e: b = ['    !! %r' % e]
                out.write('### %s(%s): %s  [%s]\n' % (title, ', '.join(sh(a.mn(x)) for x in m['params']), sh(a.mn(m['ret'])), rel)); out.write('\n'.join(b) + '\n')
                for f in funcs:
                    if depth < 5: write(title + '/function#%d' % f, f, depth + 1)
            for i, name, ins, cls in classes(a):
                consts = []
                for t in cls['traits'] + ins['traits']:
                    if t['kind'] in (0, 6) and t.get('vindex'):
                        k = t['vkind']; v = t['vindex']
                        consts.append('%s=%s' % (a.mn(t['name']).split('::')[-1], repr(a.strs[v]) if k == 1 else a.ints[v] if k == 3 else a.uints[v] if k == 4 else a.dbls[v] if k == 6 else {10:'false',11:'true',12:'null'}.get(k)))
                out.write('### %s :: CLASS extends %s  [%s]\n' % (name, a.mn(ins['super']), rel))
                if consts: out.write('    ' + ', '.join(consts) + '\n')
                write('%s :: constructor' % name, ins['iinit']); write('%s :: cinit' % name, cls['cinit'])
                for t in ins['traits'] + cls['traits']:
                    if 'method' in t: write('%s :: %s%s' % (name, sh(a.mn(t['name'])), {2:' get',3:' set'}.get(t['kind'], '')), t['method'])
    out.close()
if __name__ == '__main__': main(*sys.argv[1:3])
