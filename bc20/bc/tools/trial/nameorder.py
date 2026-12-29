"""The compiler part's public names against the order of the stubs in both programs.   nameorder.py -> link/nameorder.tsv

BCC writes public names by key(name) (bssorder.py from 960), ascending in the stub; a module that goes through TASM (-B) by TASM's key, descending
(tasmkey.py). For each module: the fewest names that cannot stay (all but a longest sequence in order), and the keys which are free for them."""
from parts import *
from paths import HOME, TABLES; import tasmkey
B=Original(open(HOME+'/tree.txt').read().strip()); im=B.im; bkey=order_key
# BCC.EXE: names by entry
bccn=collections.defaultdict(dict)
for l in open(ROOT+'/bc20/bcc/symbols.tsv'):
    r=l.rstrip().split('\t')
    if l[0]=='#' or r[1][:2]=='DS': continue
    if r[1].count(':')!=1: continue
    p,o=r[1].split(':'); bccn[int(p,16)].setdefault(int(o,16),r[0])
place={n:(p,o) for p,d in bccn.items() for o,n in d.items()}
O=objects([r for r in rows(TABLES+'/link.tsv') if r[0].startswith('bcc/')],B)
b=__import__('parts')._bcc()
def longest(v):
    """indexes of a longest non-descending subsequence"""
    best=[]; prev=[]; 
    for i,x in enumerate(v):
        c=[(best[j],j) for j in range(i) if v[j]<=x]; m=max(c,default=(0,-1)); best.append(m[0]+1); prev.append(m[1])
    i=max(range(len(v)),key=lambda i:best[i]); r=[]
    while i>=0: r.append(i); i=prev[i]
    return set(r)
rowsout=[]; total=collections.Counter(); modules=0
for n,p in sorted(O.items()):
    if '+' in n or n.endswith('.ASM'): paths=[os.path.join(BC,'..',x) for x in n.split('+')]
    else: paths=[os.path.join(BC,'..',n)]
    paths=[patched(os.path.normpath(x)) for x in paths]
    ide=' -B' in b.command(paths[0])[1] or n.endswith('.ASM'); own=' -B' in b.command(paths[0],None)[1] or n.endswith('.ASM')
    for i,(r,a) in p.at.items():
        if not isinstance(r,int) or not im.segs[r].stubs: continue
        s=im.segs[r]; body=collections.defaultdict(list)
        for m,(j,x) in p.o['pubs'].items():
            if j==i: body[a+x].append(m)
        seq=[body[f][0] for e,f in sorted(s.stubs.items()) if f in body]
        if len(seq)<2: continue
        for prog,via,l in (('BC',ide,seq),('BCC',own,sorted([m for m in seq if m in place],key=lambda m:place[m]))):
            if len(l)<2: continue
            v=[-tasmkey.key(m) for m in l] if via else [bkey(m) for m in l]; stay=longest(v); total[prog,len(stay)==len(l)]+=1; total[prog+' names that cannot stay']+=len(l)-len(stay)
            for k,m in enumerate(l):
                lo=max((v[j] for j in stay if j<k),default=None); hi=min((v[j] for j in stay if j>k),default=None)
                f=lambda x:'' if x is None else str(abs(x))
                rowsout.append((os.path.basename(n.split('+')[0])+('+' if '+' in n else ''),im.name(r),prog,'TASM' if via else 'BCC',str(k),m,str(abs(v[k])),'' if k in stay else 'change',f(lo) if k not in stay else '',f(hi) if k not in stay else ''))
open(TABLES+'/nameorder.tsv','w').write('# module, overlay in BC.EXE, program, whose key, position in the stub, name, its key, change, the key of the neighbour that stays before and behind\n'+''.join('\t'.join(x)+'\n' for x in rowsout))
print(total); a=b_=0
ch=lambda prog:{(x[0],x[5]) for x in rowsout if x[2]==prog and x[7]}
print(len(ch('BC')),len(ch('BCC')),len(ch('BC')|ch('BCC')))
