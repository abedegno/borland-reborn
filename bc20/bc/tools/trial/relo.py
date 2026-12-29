from parts import *; import region
B=Original(open(HOME+'/tree.txt').read().strip()); im=B.im; g=open(HOME+'/out/BC.EXE','rb').read(); a,b=region.layout(B.d),region.layout(g)
mods=[(r,q,w,n) for l in open(HOME+'/work/MODULES.txt') for m,n,p in [l.rstrip('\n').split('\t')] for x in p.split() for r in [x.split(':')[0]] for q,w in [[int(z,16) for z in x.split(':')[1].split('-')]]]
who=lambda r,o: next((os.path.basename(n) for x,q,w,n in mods if x==str(r) and q<=o<w),'?')
def runs(l,r):
    out=[]
    for o in l:
        n=who(r,o)
        if not out or out[-1][0]!=n: out.append([n,[]])
        out[-1][1].append('%X'%o)
    return ' '.join('%s[%s]'%(n,' '.join(x[:14])) for n,x in out)
for s in im.segs:
    if s.flags&2:
        f=lambda d,x:[struct.unpack_from('<H',d,x['end']+16+struct.unpack_from('<IHHH',d,x['hdr']+x['segs'][s.index][0]*16+4)[0]+struct.unpack_from('<IHHH',d,x['hdr']+x['segs'][s.index][0]*16+4)[1]+2*i)[0] for i in range(struct.unpack_from('<IHHH',d,x['hdr']+x['segs'][s.index][0]*16+4)[2]//2)]
        p,q=f(B.d,a),f(g,b)
        if p!=q:
            i=next((i for i in range(min(len(p),len(q))) if p[i]!=q[i]),0); print(im.name(s.index),len(p),len(q),'from',i,'\n  want',runs(p[i:i+30],s.index)[:500],'\n  have',runs(q[i:i+30],s.index)[:500])

# the header's table: runs that differ, resident
name=lambda z: B.region(im.hdr+z[0]*16+z[1])
p,q=[name(z) for z in a['rel']],[name(z) for z in b['rel']]
d=[i for i in range(len(p)) if p[i]!=q[i]] if len(p)==len(q) else []
k=0
while k<len(d):
    j=k
    while j+1<len(d) and d[j+1]-d[j]<3: j+=1
    i,e=d[k],d[j]+1; print('header table %d: want %s\n%18s have %s'%(i,' '.join('%s:%04X'%z for z in p[i:e])[:300],'',' '.join('%s:%04X'%z for z in q[i:e])[:300]),'  ',who(*p[i])); k=j+1
