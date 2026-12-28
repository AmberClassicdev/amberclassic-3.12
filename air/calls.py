"""Remote calls of an AIR client: every method that calls invokeService, with the string constants it pushes.
Usage: calls.py <disassembly from disall.py>"""
import sys,re
def calls(path):
    out={}; cur=None; body=[]
    def flush():
        if cur and any('invokeService' in l for l in body):
            m=re.match(r'### (.*?) :: (.*?)  \[(.*?)\] \((.*)\)',cur)
            st=[l[12:-1] for l in body if l.startswith("pushstring '")]
            lx=[l.split('::')[-1] for l in body if l.startswith('getlex') or (l.startswith('getproperty') and re.search(r'SERVICE|_NAME',l))]
            n=[l.split()[1] for l in body if l.startswith('newarray')]
            out[m[1].split('::')[-1]+'.'+m[2]]=(st,n,lx,m[4])
    for l in open(path):
        if l.startswith('###'): flush(); cur=l.strip(); body=[]
        else: body.append(l.strip())
    flush(); return out
if __name__=='__main__':
    for k,v in sorted(calls(sys.argv[1]).items()): print(k,'|',v[0],'| args',v[1],'|',v[3])
