"""Check a source against the image alone, without exhume's tables: whole segments, every address, the data. For TD.EXE that
is a source whose code goes into several segments with #pragma codeseg; for TPROF.EXE and TDW.EXE every C source.

    ../../.venv/bin/python tools/multiseg.py [--tprof|--tdw] FILE.C [-d FUNCTION|all] [-n] [-q]

The segments are those of the lines `target:` and `also target:`, or `tprof:`. -d shows a function's difference, -n compares the last
build, -q shows less. tools/check.py runs this for such a source.

The code segments of the object are taken in their order. Every fixup is resolved with the bytes of the program: a name must
have one address, and that of symbols.tsv; the file's own names the address that the object gives them; _DATA and _BSS
one base each; _DATA must be equal; the publics in the order of the stubs. For TPROF.EXE it also keeps dgroup.tsv, as exhume's
verify.py does for TD.EXE: _DATA and _BSS must have a place, and not lie in another file's.

TDW.EXE has the code of several sources in one segment. Its line `tdw:` gives the segment and the offset where the source's code
begins, as in seg016_12A4; the object says how long it is. TLINK makes near calls also to the other sources of the segment."""
import sys,os,re,struct,difflib,collections,contextlib,fcntl
H=os.path.dirname(os.path.abspath(__file__)); R=os.path.abspath(os.path.join(H,'..'))
sys.path[:0]=[os.path.join(R,'tools'),os.path.join(R,'..','..','exhume','tools')]
import image,targets as source,compare
from build import build
from fixups import fixups
from omf import module_masked
TD=image.PROGRAMS['td']
segments=source.segments


@contextlib.contextmanager
def alone(program):
    """several checks may run at once: only one of them reads and writes the tables at a time"""
    with open(program.path('build','lock'),'w') as f:
        fcntl.flock(f,fcntl.LOCK_EX); yield


def write_table(path,text):
    """in one step, so that nobody reads half a table"""
    new='%s.%d.new'%(path,os.getpid())
    with open(new,'w') as f: f.write(text)
    os.replace(new,path)


def own_data(program,stem,segs,base,update):
    """problems with the places of a file's _DATA and _BSS; with UPDATE they go into dgroup.tsv"""
    table=program.path('dgroup.tsv'); out=[]; mine=[]; rows=[]
    if os.path.exists(table):
        rows=[(f[0],f[1],int(f[2],16),int(f[3],16)) for f in (l.rstrip('\n').split('\t') for l in open(table) if l.strip() and l[0]!='#') if f[0]!=stem]
    for n,_,z in segs:
        if n not in ('_DATA','_BSS') or not z: continue
        if n not in base: out.append('%s has %d bytes, but no reference shows where they are'%(n,z)); continue
        mine.append((stem,n,base[n],z))
        out+=['%s DS:%04X-%04X lies in the %s of %s, DS:%04X-%04X'%(n,base[n],base[n]+z-1,q,other,p,p+k-1) for other,q,p,k in rows if base[n]<p+k and p<base[n]+z]
    if update and not out:
        write_table(table,'# near data of each verified file (check.py --update): file, segment, DS offset, length\n'+
                    ''.join('%s\t%s\t%04X\t%X\n'%r for r in sorted(rows+mine,key=lambda r:(r[2],r[0]))))
    return out


def far_data(im,path,segs):
    """{segment of the object: (segment of TDW.EXE, offset)} for data outside DGROUP: the source's line `tdw data: seg046', or seg046_0010.
    A second place in the line is that of the second segment, and so on; without one they follow each other"""
    m=im.program.windows and re.search(r'/\* %s data: (seg\d{3}[^*]*) \*/'%im.program.keyword.rstrip(':'),open(path,encoding='latin1').read(1000))
    if not m: return {}
    places=[(int(a),int(b or '0',16)) for a,b in re.findall(r'seg(\d{3})(?:_([0-9A-F]{4}))?',m[1])]
    out={}; number,at=places.pop(0)
    for i,(n,c,z) in enumerate((x[:3] for x in segs),1):
        if z and not c.endswith('CODE') and n not in ('_DATA','_BSS'):
            if out and places: number,at=places.pop(0)
            out[i]=(im.segs[number],at); at+=z
    return out


def far_tables(im,segs,data,mask):
    """{segment of the object: (segment of the program, 0)} for the far data of a DOS program of 3.0: each table of a menu has a segment of its own, and those of
    a source follow each other. The run of segments with the same sizes and the same bytes, but for the addresses, is theirs"""
    mine=[i for i,(n,c,z) in enumerate((x[:3] for x in segs),1) if c=='FAR_DATA' and z]
    if 'bc30' not in im.program.key or not mine: return {}
    runs=[]
    for k in range(len(im.segs)-len(mine)+1):
        there=im.segs[k:k+len(mine)]
        if any(s.flags&1 or len(s.code)!=segs[i-1][2] for s,i in zip(there,mine)): continue
        runs.append((sum(a!=b and not m for s,i in zip(there,mine) for a,b,m in zip(s.code,data[i],mask[i])),k))
    if not runs: print('no segments of the sizes of its far data: %s'%[segs[i-1][2] for i in mine]); return {}
    return {i:(im.segs[min(runs)[1]+n],0) for n,i in enumerate(mine)}


def compare_far_table(im,o,si,data,s,far,T,segs,base,names,prob):
    """the bytes of such a segment, with each address in it"""
    b=bytearray(data[si]); want=bytes(s.code)
    for f in o['fixups']:
        if f['seg']!=si: continue
        at,loc,(tm,ti)=f['off'],f['loc'],f['target']
        w=struct.unpack_from('<H',want,at)[0]; add=(struct.unpack_from('<H',b,at)[0]+f['disp'])&0xffff
        if loc==3:
            sg=struct.unpack_from('<H',want,at+2)[0]; v=im.resolve(sg,(w-add)&0xffff if tm==2 else w,False); name=segs[ti-1][0] if tm==0 else ''
            if tm==2: names.setdefault(o['ext'][ti],set()).add(('F',)+tuple(v[:2]) if v else ('?',w))
            elif not (ti in T and v and tuple(v[:2])==(T[ti].index,T[ti].start+add) or ti in far and (sg,w)==(far[ti][0].para,add) or name in base and (sg,w)==(im.dgroup.para,(add+base[name])&0xffff)):
                prob.append('pointer in far data at %s:%04X'%(im.name(s.index),at)); continue
            b[at:at+4]=want[at:at+4]
        elif loc in (1,5):
            if tm==2: names.setdefault(o['ext'][ti],set()).add(('D',(w-add)&0xffff))
            elif base.get(segs[ti-1][0])!=(w-add)&0xffff: prob.append('address in far data at %s:%04X'%(im.name(s.index),at)); continue
            b[at:at+2]=want[at:at+2]
        else: prob.append('far data: address at %04X of a kind that is not known here'%at)
    n=[i for i in range(len(b)) if b[i]!=want[i]]
    print('%s, data: %s'%(im.name(s.index),'%d bytes, equal'%len(b) if not n else '%d bytes DIFFER, first at %04X'%(len(n),n[0])))
    if n: prob.append('far data')


def compare_far_data(im,o,si,data,seg,start,far,names,prob):
    """the bytes of such a segment, with each address in it. What leads to another file's name goes into NAMES"""
    b=bytearray(data[si]); want=bytes(seg.code[start:start+len(b)])
    if not seg.code and not any(b) and im.need.get(seg.index)==start+len(b): print('%s %04X-%04X, uninitialized: equal'%(im.name(seg.index),start,start+len(b)-1)); return
    if len(want)<len(b): prob.append('far data: %d bytes, there are %d'%(len(b),len(want))); return
    for f in o['fixups']:
        if f['seg']!=si: continue
        at,loc,(tm,ti)=f['off'],f['loc'],f['target']; size=4 if loc==3 else 2
        w=struct.unpack_from('<H',want,at)[0]; add=(struct.unpack_from('<H',b,at)[0]+f['disp'])&0xffff
        if tm==2 and o['ext'][ti] in o['pubs']: ti,off=o['pubs'][o['ext'][ti]]; tm=0; add+=off
        if tm==0 and ti in far:
            t,o2=far[ti]
            if loc!=2: struct.pack_into('<H',b,at,(add+o2)&0xffff)
            if loc in (2,3): struct.pack_into('<H',b,at+size-2,t.index)
        elif tm==2 and loc in (1,3,5):
            v=im.resolve(struct.unpack_from('<H',want,at+2)[0],(w-add)&0xffff,False) if loc==3 else None
            names.setdefault(o['ext'][ti],set()).add(('F',)+tuple(v[:2]) if v else ('D',(w-add)&0xffff)); b[at:at+size]=want[at:at+size]
        else: prob.append('far data: address at %04X of a kind that is not known here'%(start+at))
    n=[i for i in range(len(b)) if b[i]!=want[i]]
    print('%s %04X-%04X, data: %s'%(im.name(seg.index),start,start+len(b)-1,'equal' if not n else '%d bytes DIFFER, first at %04X'%(len(n),start+n[0])))
    if n: prob.append('far data')


def code_sizes(program,path):
    """the sizes of the code segments in a source's last object"""
    cfg=program.config(); segs=module_masked(open(cfg.obj(cfg.stem(path)),'rb').read())[1]
    return [s[2] for s in segs if s[1].endswith('CODE')]


def run(path,targets,show=(),nobuild=False,quiet=False,im=None,update=False):
    im=im or image.Image()
    program=im.program; cfg=program.config(); cfg.build=os.environ.get('MULTISEG_OUT') or cfg.build; table=program.path('symbols.tsv')
    stem=cfg.stem(path)
    if not nobuild:
        ok,msgs=build(cfg,[os.path.abspath(path)])[stem]
        for l in msgs:
            if not quiet or not ok: print(l)
        if not ok: return None
    d=open(cfg.obj(stem),'rb').read(); o=fixups(d); _,segs,data,mask,_=module_masked(d)
    codes=[i+1 for i,s in enumerate(segs) if s[1].endswith('CODE') and (s[2] or len(targets)<2)]        # an empty one only sets TLINK's order
    if len(codes)!=len(targets): print('PROBLEM %d code segments in the object, %d in the line %s:'%(len(codes),len(targets),program.keyword)); return False
    T=dict(zip(codes,[source.place(im,t,len(data[c])) if im.program.windows else source.part(im,path)[0] if '_' in t else im.segs[im.index(t)] for c,t in zip(codes,targets)]))
    far=far_data(im,path,segs) or far_tables(im,segs,data,mask); pubs=o['pubs']; bad=0; names={}; bases=collections.defaultdict(collections.Counter); within=set()
    prob=[]; raw={}
    cs_data={l[0]:tuple(int(x,16) for x in l[1].split(':')) for l in (x.split('\t') for x in open(table)) if len(l)>1 and re.fullmatch('[0-9A-F]{4}:[0-9A-F]{4}',l[1])} if os.path.exists(table) else {}
    dg=im.dgroup
    funcs={}
    for ci,s in T.items():
        want=bytes(s.code); code=bytearray(data[ci]); m=bytearray(mask[ci])
        fx={f['off']:f for f in o['fixups'] if f['seg']==ci}
        # far calls that TLINK made near. For Windows TLINK 5.0 does so only when the target is in the first source of the segment: in all
        # 55 segments of 3.0's TDW.EXE the last target of a near call lies in front of the first one of a far call
        near=set()
        for at,f in fx.items():
            tm,ti=f['target']
            same=tm==0 and ti==ci or tm==2 and pubs.get(o['ext'][ti],(0,))[0]==ci
            other=(program.windows or program.near_calls) and want[at-1:at+2]==b'\x90\x0e\xe8'     # not all of them: the library's
            if (other or same and (s.flags&2 or program.near_calls and not (program.windows and s.start))) and f['loc']==3 and at and code[at-1]==0x9A:
                near.add(at)
                to=struct.unpack_from('<H',code,at)[0]+(pubs[o['ext'][ti]][1] if same and tm==2 else 0)
                code[at-1:at+2]=b'\x90\x0e\xe8'; struct.pack_into('<H',code,at+2,(to+s.start-at-4-s.start)&0xffff)
                for q in range(4): m[at+q]=q>1 and not same        # the distance to another file's function is seen below, by the names
        n=sum(1 for i in range(max(len(want),len(code))) if i>=len(want) or i>=len(code) or (not m[i] and want[i]!=code[i]))
        print('%s: %d bytes, want %d; %s'%(im.name(s.index),len(code),len(want),'equal' if not n else '%d differ'%n)); bad+=bool(n)
        ps=sorted((off,k) for k,(si,off) in pubs.items() if si==ci)
        if n:
            fs=[(a-s.start,z) for a,z,_ in im.functions(s)]
            # instruction diff over the whole segment, by function
            hide=lambda t: re.sub(r'\b[0-9A-F]+h\b','#',t)
            x=compare.text(want); y0=compare.text(bytes(code))
            sm=difflib.SequenceMatcher(None,[hide(t) for _,t in x],[hide(t) for _,t in y0],autojunk=False)
            c2=bytearray(code)
            for i,j,k in sm.get_matching_blocks():
                for q in range(k):
                    for b in range(16):
                        p,r=x[i+q][0]+b,y0[j+q][0]+b
                        if q+1<k and p>=x[i+q+1][0] or p>=len(want) or r>=len(code): break
                        if m[r]: c2[r]=want[p]
            y=compare.text(bytes(c2)); sm=difflib.SequenceMatcher(None,[t for _,t in x],[t for _,t in y],autojunk=False)
            by=collections.OrderedDict()
            for g in sm.get_grouped_opcodes(2):
                at=x[min(g[0][1]+2,g[0][2],len(x)-1)][0]
                f=([z for z in fs if z[0]<=at] or fs[:1] or [(s.start,)])[-1][0]
                for tag,i1,i2,j1,j2 in g:
                    by.setdefault(f,[]).extend(['      '+t for _,t in x[i1:i2]] if tag=='equal' else ['    - %04X %s'%(s.start+p,t) for p,t in x[i1:i2]]+['    + %s'%t for _,t in y[j1:j2]])
                by[f].append('    ...')
            for f,l in by.items():
                print('== %04X'%(f+s.start), sum(t[4] in '+-' for t in l)); 
                if not show or '%04X'%f in show or 'all' in show: print('\n'.join(l[:200 if show else 40]))
            continue
        ov=bool(s.flags&2); farseg=collections.defaultdict(set)
        for at,f in fx.items():
            if f['loc']==2 and f['target'][0]==2: farseg[f['target'][1]].add(struct.unpack_from('<H',want,at)[0])
        for at,f in sorted(fx.items()):
            tm,ti=f['target']; loc=f['loc']
            if loc==3:
                isnear=at in near
                if isnear: v=(s.index,(struct.unpack_from('<H',want,at+2)[0]+at+4+s.start)&0xffff)
                else:
                    a,b=struct.unpack_from('<2H',want,at); v=im.resolve(b,a,ov)
                add=struct.unpack_from('<H',data[ci],at)[0]+f['disp']
                if tm==2:
                    names.setdefault(o['ext'][ti],set()).add(('F',)+tuple(v[:2]) if add==0 else ('?',v,add))
                    if not isnear: raw[o['ext'][ti]]='%04X:%04X'%(b if program.windows else im.segs[v[0]].para,a)
                    elif program.windows: raw[o['ext'][ti]]='%04X:%04X'%(s.para,v[1])
                elif tm==0:
                    t=T[ti]; w=(t.index,t.start+add)
                    if tuple(v[:2])!=w: prob.append('call at %s:%04X goes to %s, not %s'%(im.name(s.index),at,v,w))
                else: prob.append('target %s'%(f,))
            elif loc in(1,5):
                w=struct.unpack_from('<H',want,at)[0]; add=(struct.unpack_from('<H',data[ci],at)[0]+f['disp'])&0xffff
                if tm==2 and ti in farseg:
                    # a far datum, or a pointer to a function: the segment is in another fixup
                    sg=farseg[ti]
                    if len(sg)>1: prob.append('%s in several segments'%o['ext'][ti])
                    v=im.resolve(min(sg),(w-add)&0xffff,ov)
                    names.setdefault(o['ext'][ti],set()).add(('F',)+tuple(v[:2]) if v else ('?',w))
                    if v: raw[o['ext'][ti]]='%04X:%04X'%(v[0] if program.windows else im.segs[v[0]].para,(w-add)&0xffff)
                elif tm==2 and not f['rel']:     # a near call of another module's function in the same segment
                    v=(w-add+s.start+at+2)&0xffff
                    names.setdefault(o['ext'][ti],set()).add(('F',s.index,v)); raw[o['ext'][ti]]='%04X:%04X'%(s.para,v)
                elif tm==2:
                    # by cs: the offset of a datum that another module has in this code segment (oldMask of HANDLERS.C in SWITCH.C)
                    here=bytes(want[max(at-3,0):at]).find(0x2E)>=0 and cs_data.get(o['ext'][ti])==(s.para,(w-add)&0xffff)
                    names.setdefault(o['ext'][ti],set()).add(('F',s.index,(w-add)&0xffff) if here else ('D',(w-add)&0xffff))
                elif tm==0 and ti in far:
                    if w!=(far[ti][1]+add)&0xffff: prob.append('far data at %04X: %04X, not %04X'%(at,w,far[ti][1]+add))
                elif tm==0:
                    if ti in T and not f['rel']:
                        if w!=(T[ti].start+add-s.start-at-2)&0xffff: prob.append('near call at %04X'%(s.start+at))
                    elif ti in T:
                        if f['rel'] and w!=(T[ti].start+add)&0xffff and T[ti].stubs.get(w)!=add: prob.append('table at %04X: %04X %04X'%(at,w,add))
                    elif f['frame'][0] in (0,5) and segs[ti-1][0]=='_BSS': within.add((w-add)&0xffff)      # not counted from DGROUP: "mov sp" of KEYHOOK.C
                    else: bases[segs[ti-1][0]][(w-add)&0xffff]+=1
                elif tm==1: prob.append('group offset')
            elif loc==2:
                w=struct.unpack_from('<H',want,at)[0]
                if tm==0 and ti in T: k=8*T[ti].index if ov else T[ti].para
                elif tm==0 and ti in far: k=far[ti][0].index if program.windows else 8*far[ti][0].index if ov else far[ti][0].para
                elif tm in(0,1): k=8*dg.index if ov else dg.para
                else: k=w
                if w!=k: prob.append('segment at %04X: %04X, not %04X'%(at,w,k))
            else: prob.append('loc %d'%loc)
        # order of the stubs
    if far and not program.windows:                 # texts that only far tables name
        for f in o['fixups']:
            if f['seg'] in far and f['loc'] in (1,5) and f['target'][0]==0:
                w=struct.unpack_from('<H',bytes(far[f['seg']][0].code),f['off'])[0]; bases[segs[f['target'][1]-1][0]][(w-struct.unpack_from('<H',data[f['seg']],f['off'])[0]-f['disp'])&0xffff]+=1
    if len(within)>1: prob.append('_BSS has several places in its segment')
    for n,c in bases.items():
        print('%s base %s'%(n,' '.join('%04X (%d)'%z for z in c.most_common(4)))); 
        if len(c)>1: prob.append(n+' has several bases')
    base={n:c.most_common(1)[0][0] for n,c in bases.items()}
    # nothing here refers to the segment: other files' references have given its variables their addresses
    if os.path.exists(table):
        there={l[0]:int(l[1][3:],16) for l in (x.split('\t') for x in open(table).read().splitlines()) if len(l)>1 and re.fullmatch('DS:[0-9A-F]{4}',l[1])}
        for i,(n,_,z) in enumerate(segs):
            at={there[k]-off for k,(si,off) in pubs.items() if si==i+1 and k in there}
            if n in ('_DATA','_BSS') and z and n not in base and len(at)==1: base[n]=at.pop()
    for si,(seg,start) in far.items():
        if program.windows and far_data(im,path,segs): compare_far_data(im,o,si,data,seg,start,far,names,prob)
        else: compare_far_table(im,o,si,data,seg,far,T,segs,base,names,prob)
    if '_DATA' in base:
        di=[i+1 for i,s in enumerate(segs) if s[0]=='_DATA'][0]; b=bytearray(data[di]); B=base['_DATA']; want=bytes(dg.code[B:B+len(b)])
        for f in o['fixups']:
            if f['seg']!=di: continue
            at=f['off']; tm,ti=f['target']; w=struct.unpack_from('<H',want,at)[0]; add=struct.unpack_from('<H',b,at)[0]+f['disp']
            if f['loc']==3:         # a pointer to a function
                sg=struct.unpack_from('<H',want,at+2)[0]; v=im.resolve(sg,(w-add)&0xffff if tm==2 else w,False)
                if tm==2:
                    names.setdefault(o['ext'][ti],set()).add(('F',)+tuple(v[:2]) if v else ('?',w))
                    b[at:at+4]=want[at:at+4]
                elif ti in T and v and tuple(v[:2])==(T[ti].index,T[ti].start+add): b[at:at+4]=want[at:at+4]
                elif ti in far and (sg,w)==(far[ti][0].para,add): b[at:at+4]=want[at:at+4]
                elif segs[ti-1][0] in base and sg==dg.para and w==(add+base[segs[ti-1][0]])&0xffff: b[at:at+4]=want[at:at+4]
                else: prob.append('pointer in _DATA at +%04X'%at)
                continue
            if f['loc'] not in (1,5): prob.append('data fixup loc'); continue
            if tm==2: names.setdefault(o['ext'][ti],set()).add(('D',(w-add)&0xffff)); b[at:at+2]=want[at:at+2]
            else:
                sn=segs[ti-1][0]
                if sn=='_BSS': base.setdefault(sn,(w-add)&0xffff)        # static variables that only these data name
                if sn in base: struct.pack_into('<H',b,at,(add+base[sn])&0xffff)
                elif ti in T: struct.pack_into('<H',b,at,(add+T[ti].start)&0xffff)     # a near routine, in a table of an .ASM source
                else: prob.append('data refers '+sn)
        n=[i for i in range(len(b)) if b[i]!=want[i]]
        print('_DATA %04X-%04X: %s'%(B,B+len(b)-1,'equal' if not n else '%d bytes DIFFER, first at %04X'%(len(n),B+n[0])))
        if n:
            prob.append('data')
            i=n[0]&~1; print('   want',want[i:i+48]); print('   have',bytes(b[i:i+48]))
    # a datum of DGROUP to which a far pointer leads is the same as with a near one
    names={n:{('D',v[2]) if v[0]=='F' and v[1]==dg.index else v for v in a} for n,a in names.items()}
    known=dict(l.split('\t')[:2] for l in open(table).read().splitlines() if l and l[0]!='#')
    seg_of={s.index:s for s in im.segs}
    out={}
    for n,v in sorted(names.items()):
        if len(v)>1: prob.append('%s has several addresses: %s'%(n,v)); continue
        out[n]=list(v)[0]
    for n,(si,off) in pubs.items():
        sn=segs[si-1][0]
        if si in T: out[n]=('F',T[si].index,T[si].start+off)
        elif si in far: out[n]=('F',far[si][0].index,far[si][1]+off)
        elif sn in base: out[n]=('D',base[sn]+off)
    # known names: resolve symbols.tsv addresses to bodies
    def body(a):
        if a[:3]=='DS:': return ('D',int(a[3:],16))
        if a[:3]=='seg': return ('F',int(a[3:6]),int(a[7:],16))       # a table of far data, by the number of its segment
        p,q=(int(z,16) for z in a.split(':'))
        if p==im.dgroup.para and not program.windows: return ('D',q)
        r=im.resolve(p,q,False); return ('F',)+tuple(r[:2]) if r else None
    kb={}
    for k,a in known.items():
        try: kb[k]=body(a)
        except Exception as e: kb[k]=None
    rev=collections.defaultdict(list)
    for k,v in kb.items(): rev[v].append(k)
    own={t.index for t in T.values()}
    def place(v): return 16*im.segs[v[1]].para+v[2] if v and v[0]=='F' and not program.windows and not im.segs[v[1]].flags&2 else v
    for n,v in sorted(out.items()):
        # an offset into the source's own code segment, as `cs:name' of another source of that segment gives, is no datum of DGROUP
        if v[0]=='D' and kb.get(n) and kb[n][0]=='F' and kb[n][1] in own and kb[n][2]==v[1]: out[n]=v=kb[n]
        if n in kb and kb[n]!=v and place(kb[n])!=place(v): prob.append('%s: here %s, symbols.tsv %s'%(n,v,known[n]))
        if n not in kb and rev.get(v): prob.append('%s is at %s, which symbols.tsv calls %s'%(n,v,rev[v]))
    inv=collections.defaultdict(list)
    for n,v in out.items(): inv[v].append(n)
    for v,l in inv.items():
        if len(l)>1: prob.append('one address, two names: %s'%l)
    # stubs
    order=[]
    from omf import records,idx
    for t,b,p in records(d):
        if t in(0x90,0x91):
            g,i=idx(b,0); si,i=idx(b,i)
            if not si: i+=2
            while i<len(b):
                l=b[i]; nme=b[i+1:i+1+l].decode('latin1'); i+=1+l+2; _,i=idx(b,i); order.append((si,nme))
    for ci,s in T.items():
        have=[n for si,n in order if si==ci][::-1]
        if not s.flags&2 or not s.stubs and not have: continue       # a public function always has a stub
        st=s.stubs or {}; items=sorted(st.items()) if isinstance(st,dict) else list(st)
        offs=[ (v if isinstance(v,int) else v[-1]) for _,v in items] if items and isinstance(items[0],tuple) else items
        want=[next((n for n,(si,off) in pubs.items() if si==ci and T[si].start+off==x),'%04X'%x) for x in offs]
        ok=have==want
        print('%s: %d stubs, %s'%(im.name(s.index),len(want),'in the right order' if ok else 'WRONG order'))
        if not ok: prob.append('stubs'); print('   want',want); print('   have',have)
    print('\n'.join('PROBLEM '+p for p in prob) or 'no problems'); 
    if not quiet:
        for n,v in sorted(out.items(),key=lambda z:str(z[1])):
            if n not in kb: print('   new', n, 'DS:%04X'%v[1] if v[0]=='D' else '%s_%04X'%(im.name(v[1]),v[2]) if v[0]=='F' else v)
    if program.windows and not bad:                 # data that no code of its own names, as a text for another file: where its bytes are, if only there
        for si,(n,_,z) in enumerate(segs,1):
            if n=='_DATA' and n not in base and z>=16 and not any(f['seg']==si for f in o['fixups']):
                at=[x.start() for x in re.finditer(re.escape(bytes(data[si])),bytes(dg.code))]
                if len(at)==1: base[n]=dg.start+at[0]
    said=re.search(r'/\* %s data: DS:([0-9A-F]{4}) \*/'%program.keyword.rstrip(':'),open(path,encoding='latin1').read(1500))
    if said and not bad and '_DATA' not in base:    # data that nothing refers to: the source says where, and the bytes have to be there
        b=bytes(data[next(i for i,x in enumerate(segs,1) if x[0]=='_DATA')]); base['_DATA']=int(said[1],16); at=base['_DATA']-dg.start
        if bytes(dg.code[at:at+len(b)])!=b: prob.append('_DATA is not at DS:%04X'%base['_DATA']); print('PROBLEM '+prob[-1])
    if program is not TD and not bad:
        with alone(program): more=own_data(program,stem,segs,base,update and not prob)
        for p in more: print('PROBLEM '+p)
        prob+=more
    good=not bad and not prob
    if update and good:
        for n,(si,off) in pubs.items():
            if si in T:
                if not T[si].stubs: raw[n]='%04X:%04X'%(T[si].para,T[si].start+off)
                for e,x in getattr(T[si],'stubs',{}).items():
                    if x==T[si].start+off: raw[n]='%04X:%04X'%(T[si].para,e)
            elif si in far: raw[n]=('%04X:%04X' if program.windows else 'seg%03d:%04X')%(far[si][0].index,far[si][1]+off)
            elif segs[si-1][0] in base: raw[n]='DS:%04X'%(base[segs[si-1][0]]+off)
        for n,v in out.items():
            if v[0]=='D' and program.windows: raw[n]='DS:%04X'%v[1]     # also when only a far pointer has led to it
            elif v[0]=='D': raw.setdefault(n,'DS:%04X'%v[1])
        if not program.windows: raw={n:'DS:'+a[5:] if a[:5]=='%04X:'%im.dgroup.para else a for n,a in raw.items()}
        with alone(program):
            L=open(table).read().splitlines(); d={l.split('\t')[0]:l for l in L if l and l[0]!='#'}
            for n,a in raw.items(): d.setdefault(n,'%s\t%s\tprovisional'%(n,a))
            write_table(table,'\n'.join([l for l in L if l[:1]=='#']+[d[k] for k in sorted(d, key=str.lower)])+'\n')
    return good
if __name__=='__main__':
    a=sys.argv[1:]; prog=image.choose(a); nb='-n' in a; q='-q' in a; a=[x for x in a if x not in('-n','-q')]; show=()
    if '-d' in a: i=a.index('-d'); show=a[i+1].split(','); del a[i:i+2]
    sys.exit(0 if run(a[0],a[1:] or segments(a[0],prog),show,nb,q,image.Image(prog)) else 1)
