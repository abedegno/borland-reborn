"""a short reading form of functions of BCC.EXE, for a first look: what is called, tested and stored, with the names of symbols.tsv.

    cd bc30/cpp; ../../.venv/bin/python ../bcc/tools/lift.py 26:0248 ...

a6 is a parameter, v4 a local variable, ':' a far pointer, '.b' a byte, NAME+2 the upper half of a pointer or a field of a struct."""
import sys,re,struct,collections; sys.path.insert(0,'tools'); import match
from iced_x86 import *
match.compiler_itself(); P=match.Program(); BY={w:n for n,w in match.symbols().items()}; M=Mnemonic; R=Register; DG=P.code[8]
RN={getattr(R,n.upper()):n for n in 'ax bx cx dx si di es ds ss cs bp sp al ah bl bh cl ch dl dh'.split()}
def name(s,o,exact=False):
    for b in range(0,1 if exact or s!=8 else 24):
        n=BY.get('%d:%04X'%(s,o-b))
        if n: return n+('+%X'%b if b else '')
    return '%d:%04X'%(s,o)
def hx(v): return str(v) if v<10 else ('0%X'%v if v>0xffff else '%Xh'%v)
def retn(s,o,c={}):
    if (s,o) not in c:
        c[s,o]=None; n=0
        for i in match.instructions(P.code[s],o,len(P.code[s])):
            n+=1
            if i.mnemonic in (M.RET,M.RETF): c[s,o]=i.immediate(0) if i.op_count else 0; break
            if n>6000: break
    return c[s,o]
def show(v):
    if isinstance(v,str): return v
    k=v[0]
    if k=='c': return hx(v[1]) if v[1]<0xff00 or v[1]>0xffff else '-'+hx(0x10000-v[1])
    if k=='m':
        _,b,o,s=v; t={1:'.b',2:'',4:':'}.get(s,'.%d'%s)
        if b=='bp': return ('a%X'%o if o>0 else 'v%X'%-o)+t
        if b=='dg': return name(8,o&0xffff)+t
        if b[0]=='dgx': return '%s[%s]%s'%(name(8,o&0xffff) if o>0x100 else hx(o),show(b[1]),t)
        if b[0]=='near': return '%s=>%X%s'%(show(b[1]),o,t)
        if b[0]=='tab': return '%s[%s].%X%s'%(b[1],show(b[2]),o,t)
        return '%s->%X%s'%(show(b[1]),o,t)
    if k=='r': return 'r%d%s'%(v[1],{'ax':'','dx':'h','long':':'}.get(v[2],v[2]))
    if k=='o': return '(%s%s%s)'%(show(v[2]),v[1],show(v[3]))
    if k=='p': return '<%s|%s>'%(show(v[1]),show(v[2]))
    if k=='s': return v[1]
def join(h,l):
    if h[0]=='m' and l[0]=='m' and h[1]==l[1] and h[3]==l[3]==2 and h[2]==l[2]+2: return ('m',l[1],l[2],4)
    if h[0]=='r' and l[0]=='r' and h[1]==l[1] and (h[2],l[2])==('dx','ax'): return ('r',l[1],'long')
    if h==('s','ss') and l[0]=='p&': return l
    return None
def lift(seg,lo):
    d=P.code[seg]; hi=min([f for f in P.functions(seg) if f>lo],default=len(d)); ins=list(match.instructions(d,lo,hi)); to=P.points[seg]; print('==== %d:%04X %s  len %d ret %s'%(seg,lo,BY.get('%d:%04X'%(seg,lo),''),hi-lo,retn(seg,lo)))
    tables={}; leaders={lo}; succ=collections.defaultdict(set)
    at=[i.ip16 for i in ins]; idx={a:n for n,a in enumerate(at)}
    for n,i in enumerate(ins):
        if i.mnemonic==M.JMP and i.op0_kind==OpKind.MEMORY and i.segment_prefix==R.CS:
            t=i.memory_displacement&0xffff; vals=None
            for b in ins[max(0,n-8):n][::-1]:
                if b.mnemonic==M.MOV and b.op0_register==R.BX and b.op1_kind==OpKind.IMMEDIATE16: q=b.immediate(1); vals=[struct.unpack_from('<H',d,q+2*k)[0] for k in range(t//2)]; t+=q; break
                if b.mnemonic==M.CMP and b.op0_register==R.BX: vals=list(range(b.immediate(1)+1)); break
            cs=collections.defaultdict(list)
            for k,v in enumerate(vals or []): cs[struct.unpack_from('<H',d,t+2*k)[0]].append(v)
            tables[i.ip16]=cs; leaders|=set(cs); succ[n]|=set(cs)
        elif i.op_count and i.op0_kind==OpKind.NEAR_BRANCH16 and i.mnemonic!=M.CALL:
            leaders.add(i.near_branch16); succ[n].add(i.near_branch16)
            if i.mnemonic!=M.JMP and n+1<len(ins): leaders.add(at[n+1]); succ[n].add(at[n+1])
        elif i.mnemonic in (M.RET,M.RETF): u={'ax'}
        elif n+1<len(ins): succ[n].add(at[n+1])
        if i.mnemonic in (M.JMP,M.RET,M.RETF) and n+1<len(ins): leaders.add(at[n+1])
    pred=collections.Counter(t for s in succ.values() for t in s)
    F=InstructionInfoFactory(); regs=('ax','bx','cx','dx','es'); big=lambda r: {'al':'ax','ah':'ax','bl':'bx','bh':'bx','cl':'cx','ch':'cx','dl':'dx','dh':'dx'}.get(r,r)
    ud=[]
    for i in ins:
        u,w=set(),set()
        if i.mnemonic==M.CALL: w=set(regs)
        elif i.mnemonic in (M.RET,M.RETF): u={'ax'}
        elif i.mnemonic==M.XOR and i.op0_kind==OpKind.REGISTER==i.op1_kind and i.op0_register==i.op1_register: w={big(RN[i.op0_register])}
        else:
            for r in F.info(i).used_registers():
                n=RN.get(r.register)
                if n is None: continue
                if r.access in (OpAccess.READ,OpAccess.READ_WRITE,OpAccess.COND_READ,OpAccess.READ_COND_WRITE): u.add(big(n))
                if r.access in (OpAccess.WRITE,OpAccess.READ_WRITE):
                    w.add(big(n))
        ud.append((u&set(regs),w&set(regs)))
    live=[set() for _ in ins]+[set()]; ch=True
    while ch:
        ch=False
        for n in range(len(ins)-1,-1,-1):
            o=set().union(*[live[idx[t]] for t in succ[n] if t in idx]) if succ[n] else set()
            v=ud[n][0]|(o-ud[n][1])
            if v!=live[n]: live[n]=v; ch=True
    out=[]; st={}; flags=None; pend=[]; rc=[0]; states={}
    def fresh(): return {r:('s',r) for r in 'ax bx cx dx si di es ds ss cs bp sp'.split()}
    def emit(t): out.append(t)
    def getr(r):
        n=RN[r]
        if n in st: return st[n]
        b=st[big(n)]; 
        if b[0]=='c': return ('c',b[1]&255 if n[1]=='l' else b[1]>>8)
        return ('s',show(b)+'.'+n[1]) if b!=('s',big(n)) else ('s',n)
    def mem(i,size):
        b,x=i.memory_base,i.memory_index; o=i.memory_displacement&0xffff; so=o-65536 if o>=0x8000 else o; sg=i.segment_prefix
        if b==R.BP and x==R.NONE: return ('m','bp',so,size)
        v=None
        if b!=R.NONE: v=st[RN[b]]
        if x!=R.NONE: v=('o','+',v,st[RN[x]]) if v is not None else st[RN[x]]
        if sg==R.ES:
            e=st['es']
            if v is None: return ('m',('far',('p',e,('c',0))),o,size)
            j=join(e,v)
            if j: return ('m',('far',j),so,size)
            if e[0]=='m' and e[1]=='dg': return ('m',('tab',show(e),v),so,size)
            return ('m',('far',('p',e,v)),so,size)
        if sg==R.SS: return ('m',('near',('s','ss:'+show(v))),so,size)
        if v is None: return ('m','dg',o,size)
        if x!=R.NONE and False: pass
        return ('m',('dgx',v),o,size)
    SZ={MemorySize.UINT8:1,MemorySize.INT8:1,MemorySize.UINT16:2,MemorySize.INT16:2,MemorySize.UINT32:4,MemorySize.SEG_PTR16:4,MemorySize.INT32:4}
    def val(i,k,n):
        q=i.op_kind(k)
        if q==OpKind.REGISTER: return getr(i.op_register(k))
        if q==OpKind.MEMORY: return mem(i,SZ.get(i.memory_size,2))
        for p in range(i.ip16,i.ip16+i.len):
            if p in to: return ('s','SEG(%s)'%name(*to[p][1]) if to[p][0]==2 else '&'+name(*to[p][1]))
        v=i.immediate(k)&0xffff
        if i.op0_kind==OpKind.REGISTER and RN.get(i.op0_register,'')[1:] in('l','h') : v&=0xff
        return ('c',v)
    def store(dst,v):
        if dst[0]=='m' and out and out[-1][0]=='st':
            _,pd,pv=out[-1]; j=join(pd,dst)
            if j:
                jv=join(pv,v)
                if jv: out[-1]=('st',j,jv); return
                if pv==v==('c',0): out[-1]=('st',j,('c',0)); return
        emit(('st',dst,v))
    def setr(r,v):
        n=RN[r]
        if n in('si','di'):
            emit(('st',('s',n),v)); 
            for k in st:
                if st[k]==('s',n) and k!=n: pass
            return
        if n in ('bp','sp','ss','ds'): return
        if n in regs: st[n]=v
        else:
            b=big(n); o=st[b]
            if n[1]=='h' and v==('c',0): st[b]=('s','(u)'+show(('s',show(o)[:-2])) ) if show(o).endswith('.L') else ('s','(u)'+show(o))
            elif n[1]=='l': st[b]=('s',show(v)+'.L') if v[0]!='c' else v
            else: st[b]=('s','{%s=%s,%s}'%(n,show(v),show(o)))
    def call(nm,nbytes,near):
        nonlocal pend
        if nbytes is None: a,pend=pend,[]
        else: k=nbytes//2; a,pend=(pend[len(pend)-k:],pend[:len(pend)-k]) if k else ([],pend)
        r=[]; k=0
        while k<len(a):
            j=join(a[k],a[k+1]) if k+1<len(a) else None
            if j: r.append(show(j)); k+=2
            elif k+1<len(a) and a[k]==('s','ds') and a[k+1][0]=='c' and a[k+1][1]>9:
                v=a[k+1][1]; s=DG[v:v+30].split(b'\0')[0]; r.append('ds:%s%s'%(name(8,v),repr(s.decode('latin1')) if s and all(31<c<127 for c in s) else '')); k+=2
            else: r.append(show(a[k])); k+=1
        rc[0]+=1; emit('r%d = %s%s(%s)'%(rc[0],'n.' if near else '',nm,', '.join(r)))
        for x in regs: st[x]=('s','?'+x)
        st['ax']=('r',rc[0],'ax'); st['dx']=('r',rc[0],'dx')
    def flush(n,live_):
        for x in sorted(live_):
            if st[x]!=('s',x) and st[x]!=('s','?'+x): emit('%s=%s'%(x,show(st[x]))); st[x]=('s',x)
    CC={M.JE:'==',M.JNE:'!=',M.JL:'<',M.JGE:'>=',M.JG:'>',M.JLE:'<=',M.JB:'<u',M.JAE:'>=u',M.JA:'>u',M.JBE:'<=u',M.JS:'js',M.JNS:'jns',M.JCXZ:'jcxz'}
    st=fresh(); prevfall=False
    for n,i in enumerate(ins):
        a=i.ip16; m=i.mnemonic
        if a in leaders:
            if pred[a]==1 and a in states: st=dict(states[a])
            elif n:
                if prevfall: flush(n,live[n])
                st=fresh()
            emit('L%X:'%a) if pred[a]>(1 if prevfall else 0) or not prevfall else None
        nxt=at[n+1] if n+1<len(ins) else None; prevfall=m not in (M.JMP,M.RET,M.RETF)
        if m==M.CALL:
            if i.op0_kind==OpKind.NEAR_BRANCH16: t=(seg,i.near_branch16); 
            elif a+1 in to: t=to[a+1][1]
            else: t=None
            if t and pend and pend[-1]==('s','cs'): pend.pop()
            nb=retn(*t) if t else None
            if nb==0:
                j=ins[n+1] if n+1<len(ins) else None
                nb=0
                if j and j.mnemonic==M.ADD and j.op0_kind==OpKind.REGISTER and j.op0_register==R.SP: nb=j.immediate(1)
                elif j and j.mnemonic==M.POP : nb=2
            call(name(*t) if t else show(mem(i,4)),nb,i.op0_kind==OpKind.NEAR_BRANCH16)
        elif m==M.PUSH: pend.append(val(i,0,n))
        elif m==M.POP: 
            if i.op0_kind==OpKind.REGISTER and RN[i.op0_register] in('si','di'): pass
            elif pend and i.op0_kind==OpKind.REGISTER: setr(i.op0_register,pend.pop())
        elif m in (M.LEAVE,M.ENTER,M.NOP): pass
        elif m in(M.RET,M.RETF): emit('return   {%s}'%(show(join(st['dx'],st['ax'])) if join(st['dx'],st['ax']) else 'dx=%s ax=%s'%(show(st['dx']),show(st['ax']))))
        elif m==M.LES:
            v=mem(i,4)
            st[RN[i.op0_register]] = ('m',v[1],v[2],2) if RN[i.op0_register] in st else None
            st['es']=('m',v[1],v[2]+2,2)
            if RN[i.op0_register] in('si','di'): emit(('st',('s',RN[i.op0_register]),('m',v[1],v[2],2))); st[RN[i.op0_register]]=('s',RN[i.op0_register])
        elif m==M.LEA:
            v=mem(i,2); setr(i.op0_register,('s','&'+show(v)))
        elif m==M.MOV:
            v=val(i,1,n)
            if i.op0_kind==OpKind.REGISTER: setr(i.op0_register,v)
            else: store(mem(i,SZ.get(i.memory_size,2)),v)
        elif m==M.XOR and i.op0_kind==OpKind.REGISTER==i.op1_kind and i.op0_register==i.op1_register: setr(i.op0_register,('c',0))
        elif m in (M.CMP,M.TEST): flags=(m,val(i,0,n),val(i,1,n))
        elif m==M.OR and i.op0_kind==OpKind.REGISTER==i.op1_kind and i.op0_register==i.op1_register: flags=(M.CMP,getr(i.op0_register),('c',0))
        elif m in tables or a in tables: 
            emit('switch [%s]: %s'%(show(st['bx']),'  '.join('%s->L%X'%(','.join(hx(x) for x in v),t) for t,v in sorted(tables[a].items()))))
            for t in tables[a]: states.setdefault(t,dict(st))
        elif m==M.JMP:
            t=i.near_branch16; 
            if pred[t]>1: flush(n,live[idx[t]] if t in idx else set())
            else: states[t]=dict(st)
            emit('goto L%X'%t)
        elif m in CC:
            t=i.near_branch16; c=CC[m]
            lv=live[idx[t]] if t in idx and pred[t]>1 else set()
            f=flags
            if f and f[0]==M.TEST: s='(%s & %s) %s 0'%(show(f[1]),show(f[2]),c)
            elif f and f[0]==M.CMP: s='%s %s %s'%(show(f[1]),c,show(f[2]))
            else: s='%s %s'%(show(f[1]) if f else '',c)
            flush(n,lv); states[t]=dict(st); states[nxt]=dict(st)
            emit('if %s goto L%X'%(s,t))
        elif m in (M.ADD,M.SUB,M.AND,M.OR,M.XOR,M.ADC,M.SBB,M.SHL,M.SHR,M.SAR,M.INC,M.DEC,M.NEG,M.NOT,M.IMUL,M.ROL,M.ROR,M.SAL):
            if i.op0_kind==OpKind.REGISTER and i.op0_register==R.SP: continue
            o={M.ADD:'+',M.SUB:'-',M.AND:'&',M.OR:'|',M.XOR:'^',M.ADC:'+c',M.SBB:'-b',M.SHL:'<<',M.SAL:'<<',M.SHR:'>>u',M.SAR:'>>',M.INC:'+',M.DEC:'-',M.NEG:'neg',M.NOT:'not',M.IMUL:'*',M.ROL:'rol',M.ROR:'ror'}[m]
            if m==M.IMUL and i.op_count==1: setr(R.AX,('o','*',st['ax'],val(i,0,n))); continue
            x=val(i,0,n); 
            if m==M.IMUL and i.op_count==3: x=val(i,1,n); y=val(i,2,n)
            else: y=val(i,1,n) if i.op_count>1 else ('c',1)
            if i.op0_kind==OpKind.REGISTER:
                e=('o',o,x,y); flags=(M.CMP,e,('c',0)); 
                if RN[i.op0_register] in('si','di'): emit('%s %s= %s'%(RN[i.op0_register],o,show(y)))
                else: setr(i.op0_register,e)
            else: emit('%s %s= %s'%(show(x),o,show(y))); flags=(M.CMP,x,('c',0))
        elif m==M.CWD: st['dx']=('s','sx(%s)'%show(st['ax']))
        elif m==M.CBW: st['ax']=('s','(s)%s'%show(getr(R.AL)))
        else:
            emit('ASM '+match.FMT.format(i)+'   {ax=%s dx=%s bx=%s cx=%s}'%tuple(show(st[x]) for x in('ax','dx','bx','cx')))
            for r in ud[n][1]: st[r]=('s',r+"'")
    cur=''
    for t in out:
        if isinstance(t,tuple): t='%s = %s'%(show(t[1]),show(t[2]))
        if re.match(r'L[0-9A-F]+:$',t):
            if cur: print('   '+cur if cur[:1]!='L' else cur)
            cur=t
        else:
            if len(cur)+len(t)>170: print('   '+cur if cur[:1]!='L' else cur); cur=''
            cur+=(('; ' if cur[-1:]!=':' else ' ') if cur else '')+t
            if t.startswith(('if ','goto','return','switch')): print('   '+cur if cur[:1]!='L' else cur); cur=''
    if cur: print('   '+cur)
for a in sys.argv[1:]: s,o=a.split(':'); lift(int(s),int(o,16))
