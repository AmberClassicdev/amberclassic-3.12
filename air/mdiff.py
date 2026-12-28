"""mdiff.py <src170> <src312> : status per method; writes pickle; or with regex prints unified diffs"""
import sys,re,difflib,collections
def load(p):
    d=collections.OrderedDict();k=None
    for l in open(p):
        l=l.rstrip('\n')
        if l.startswith('### '):
            m=re.match(r'### (.*?) :: (.*?)(\(.*|  \[.*|extends.*)$',l); k=(m[1].split('::')[-1],re.sub(r'function#\d+','fn',m[2])); d.setdefault(k,[]).append(re.sub(r'  \[.*','',l.split(' :: ')[1]))
        else: d[k].append(re.sub(r'function#\d+','fn',re.sub(r'\bL\d+\b','L',l)))
    return d
A,B=load(sys.argv[1]),load(sys.argv[2]); rx=re.compile(sys.argv[3])
for k in [x for x in A if x not in B]+list(B):
    t='%s :: %s'%k
    if not rx.search(t): continue
    a,b=A.get(k,[]),B.get(k,[])
    if a==b: continue
    if any("createUpdateEvent" in l for l in (b or a)) or re.search(r'bindings|bindingExprs|watcherSetup|_mx_|^_embed|cinit',k[1]) or len(b or a)<=2 and k[1]!='CLASS ' and not ('STAT' in sys.argv): continue
    if 'STAT' in sys.argv: print('+' if not a else '-' if not b else '~',t,len(a),len(b)); continue
    print('=== ',t,'(new)' if not a else '(gone)' if not b else '')
    for l in (b if not a else a if not b else list(difflib.unified_diff(a,b,lineterm='',n=2))[2:]): print(l)
