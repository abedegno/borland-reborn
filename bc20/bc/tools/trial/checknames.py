"""Do public names give the stub order of BC.EXE and of BCC.EXE?   python checknames.py [RENAMES.tsv] [MODULE...]

RENAMES.tsv: old name, tab, new name. Reads link/nameorder.tsv (nameorder.py). Per module and program: names in order / all, before and after,
and whose key: BCC ascending (key-960)&1023, TASM descending. Both keys are tried, for the switch used in one program is not always certain."""
import sys,os,bisect,collections
from orig import ROOT
from paths import TABLES as H
sys.path.insert(0,os.path.join(ROOT,'exhume','profiles','borland-tc101'))
import tasmkey,bssorder
KEY={'BCC':lambda n:bssorder.order_key(n,960),'TASM':lambda n:-tasmkey.key(n)}
def stay(l,k):
    t=[]
    for x in map(KEY[k],l): i=bisect.bisect_right(t,x); t[i:i+1]=[x]
    return len(t)
a=sys.argv[1:]; new={}
if a and os.path.isfile(a[0]): new=dict(l.rstrip('\n').split('\t')[:2] for l in open(a.pop(0)) if '\t' in l and l[0]!='#')
G=collections.OrderedDict()
for l in list(open(H+'/nameorder.tsv'))[1:]:
    r=l.rstrip('\n').split('\t'); G.setdefault((r[0],r[1],r[2]),[]).append(r[5])
for (m,o,p),l in G.items():
    if a and m not in a and m.split('.')[0] not in a: continue
    n=[new.get(x,x) for x in l]
    if new and n==l: continue
    print('%-14s %s %-3s %2d names'%(m,o,p,len(l)),*('%s key: %d -> %d%s'%(k,stay(l,k),stay(n,k),' IN ORDER' if stay(n,k)==len(n) else '') for k in KEY))
