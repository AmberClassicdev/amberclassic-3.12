"""Differences between two AIR clients: class aliases, fields, remote calls.
Usage: cmp.py <classes A.json> <classes B.json> <dis A.txt> <dis B.txt>   (dto.py and disall.py outputs)"""
import json,sys
from ops2 import ops
a,b=[json.load(open(p)) for p in sys.argv[1:3]]
print('## alias retires'); [print(' -',x) for x in sorted(set(a)-set(b))]
print('## alias nouveaux'); [print(' +',x,b[x]['fields']) for x in sorted(set(b)-set(a))]
print('## champs changes')
for x in sorted(set(a)&set(b)):
    A,B=a[x]['fields'],b[x]['fields']; o=[]
    o+=['-%s:%s'%(k,A[k]) for k in sorted(set(A)-set(B))]+['+%s:%s'%(k,B[k]) for k in sorted(set(B)-set(A))]+['~%s:%s>%s'%(k,A[k],B[k]) for k in sorted(set(A)&set(B)) if A[k]!=B[k]]
    if a[x]['externalizable']!=b[x]['externalizable']: o.append('EXT %s>%s'%(a[x]['externalizable'],b[x]['externalizable']))
    if o: print(' *',x,' '.join(o))
p,q=ops(sys.argv[3]),ops(sys.argv[4])
f=lambda s:sorted({(str(n),pr) for n,_,pr in s})
print('## operations retirees',len(p),len(q)); [print(' -','.'.join(x)) for x in sorted(set(p)-set(q))]
print('## operations nouvelles'); [print(' +','.'.join(x),sorted(q[x],key=str)) for x in sorted(set(q)-set(p))]
print('## signatures changees'); [print(' *','.'.join(x),f(p[x]),'>',f(q[x])) for x in sorted(set(p)&set(q)) if f(p[x])!=f(q[x])]
