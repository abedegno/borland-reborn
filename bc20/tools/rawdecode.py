"""rawdecode.py FILE.ASM REF.EXE [--tables T.json] ENTRY... : decode the db runs of a draft module
from the given image addresses (hex) into instructions, written in TASM syntax.

REF.EXE is the program the module's ;@ addresses belong to (a byte-identical build of it). The
disassembler is LLVM's llvm-mc (16-bit), so capstone is not needed. From each entry it decodes
until an unconditional jump, a return or an instruction it does not accept (8086/286/287 only),
following jump and call targets that are still bytes. Targets get labels L<address>; inside an
existing routine (where @@ labels are used further on) the label is an equate to $, so that the
routine's local scope is not cut. --tables T.json ({"start": count}) turns word tables of near
offsets (from TBASE) into dw offset LABEL lines and decodes their targets. Far jumps to the
selectors in SELBASE are written as db 0EAh and dw offset LABEL, selector.

Then run rawfix.py: it assembles the module, and every decoded line TASM rejects or encodes
differently goes back to bytes. Written for TKERNEL; TBASE and SELBASE are TKERNEL's."""
import os, re, sys, struct, subprocess, shutil
LLVM = os.environ.get('LLVM_MC') or shutil.which('llvm-mc') or '/opt/homebrew/opt/llvm/bin/llvm-mc'
src, ref = sys.argv[1], sys.argv[2]
args = sys.argv[3:]; TABLES = {}
if args[:1] == ['--tables']:
    import json as _j; TABLES = {int(k, 16): v for k, v in _j.load(open(args[1])).items()}; args = args[2:]
TBASE = 0x2840
SELBASE = {0x100: 0x2260, 0x20: 0x2840}
entries = [int(x, 16) for x in args]
d = open(ref, 'rb').read(); IMG = d[struct.unpack_from('<H', d, 8)[0] * 16:]
L = open(src, encoding='latin1', newline='').read().split('\r\n')
def splitc(l):
    q = False
    for i, ch in enumerate(l):
        if ch == "'": q = not q
        elif ch == ';' and not q: return l[:i], ';', l[i + 1:]
    return l, '', ''
# merge each db run's continuation lines (no label, no address) into its first line
M = []
for l in L:
    if M and re.match(r'^\s+db\s', l) and not splitc(l)[1] and re.match(r'^(\w+)?\s+db\s', M[-1]) and re.fullmatch(r'(@[0-9A-F]{5})?\s*', splitc(M[-1])[2].strip()):
        prev = M[-1]; code, sep, com = splitc(prev)
        M[-1] = code.rstrip() + ', ' + l.split('db', 1)[1].strip() + ('\t;' + com if sep else '')
    else: M.append(l)
L = M

def db_bytes(ops):
    out = []
    for tok in re.findall(r"\s*('[^']*'|[^,]+)", ops):
        tok = tok.strip()
        if not tok: continue
        if tok.startswith("'"): out += [ord(c) for c in tok[1:-1]]; continue
        m = re.match(r'(\w+)\s+dup\s*\((.*)\)', tok)
        if m:
            n = num(m.group(1)); v = m.group(2).strip(); out += [None if v == '?' else num(v)] * n; continue
        out.append(num(tok))
    return out
def num(t):
    t = t.strip()
    if t.lower().endswith('h'): return int(t[:-1], 16)
    return int(t)

# map every db byte to (line, index); runs
dbmap = {}; lineaddr = {}; cur = None
for i, l in enumerate(L):
    code = splitc(l)[0]
    m = re.match(r'^(\w+)?(\s+)db\s+(.*?)\s*$', code)
    at = re.search(r';@([0-9A-F]{5})', l)
    if m and m.group(1) and m.group(1).startswith('@@'): m = None
    if m:
        try: bs = db_bytes(m.group(3))
        except Exception: cur = None; continue
        if at: cur = int(at.group(1), 16)
        if cur is None: continue
        lineaddr[i] = cur
        for k, b in enumerate(bs): dbmap[cur + k] = (i, k)
        cur += len(bs)
    else:
        cur = None
        if at: lineaddr[i] = int(at.group(1), 16)
labels = {}
for i, l in enumerate(L):
    m = re.match(r'^([A-Za-z_]\w*)(:|\s+(db|dw|label))', l)
    if m and i in lineaddr: labels.setdefault(lineaddr[i], m.group(1))

def disasm(addr, n=12):
    b = IMG[addr:addr + n]
    r = subprocess.run([LLVM, '--disassemble', '-triple=i386-unknown-unknown-code16', '--output-asm-variant=1', '--show-encoding'],
                       input=' '.join('0x%02x' % x for x in b), capture_output=True, text=True)
    for l in r.stdout.split('\n'):
        l = l.strip()
        if not l or l.startswith('.'): continue
        if 'encoding' not in l: return None
        text = l.split('#')[0].strip(); enc = l.split('encoding: [')[1].rstrip(']')
        return text, len(enc.split(','))
    return None

def hx(v):
    s = '%Xh' % v
    return ('0' + s if s[0] in 'ABCDEF' else s) if v > 9 else str(v)
OK = set("""aaa aad aam aas adc add and arpl bound call cbw clc cld cli clts cmc cmp cmpsb cmpsw cwd daa das dec div enter hlt idiv imul in inc insb insw int into iret ja jae jb jbe jcxz je jg jge jl jle jmp jne jno jnp jns jo jp js lahf lar lds lea leave les lgdt lidt lldt lmsw lodsb lodsw loop loope loopne lsl ltr mov movsb movsw mul neg nop not or out outsb outsw pop popa popf push pusha pushf rcl rcr ret retf rol ror sahf sal sar sbb scasb scasw sgdt shl shr sidt sldt smsw stc std sti stosb stosw str sub test verr verw wait xchg xlat xor
fninit fnsave frstor fnstsw fnstcw fldcw fld fst fstp fild fist fistp fadd fsub fmul fdiv fldz fld1 fchs fabs fcom fcomp fcompp ftst fxch fwait fnclex""".split())
def conv(text, addr, size):
    """llvm intel text -> TASM; returns (tasm, target or None)"""
    text = text.replace('pushaw', 'pusha').replace('popaw', 'popa').replace('pushfw', 'pushf').replace('popfw', 'popf').replace('iretw','iret').replace('lretw','retf').replace('lret','retf').replace('int3', 'int\t3')
    t = re.sub(r'\s+', ' ', text).replace(' + ', '+').replace(' - ', '-').replace('[ ', '[').replace(' ]', ']')
    op, _, rest = t.partition(' ')
    b0 = IMG[addr]
    tgt = None
    if op == 'ljmp' and b0 == 0xEA:
        o, s = struct.unpack_from('<HH', IMG, addr + 1)
        if s in SELBASE: return ('LJMP %d' % s, SELBASE[s] + o)
        return (None, None)
    if op in ('jmp', 'call') or (op.startswith('j') and op != 'jmp') or op in ('loop', 'jcxz', 'loope', 'loopne'):
        if b0 in (0xE8, 0xE9, 0xEB) or 0x70 <= b0 <= 0x7F or b0 in (0xE0, 0xE1, 0xE2, 0xE3):
            disp = int(rest)
            tgt = (addr + size + disp) & 0xFFFFF if False else addr + size + disp
            return (op, tgt)
    # numbers: decimal -> hex
    def nfix(m):
        v = int(m.group(0)); return hx(v) if v >= 10 or v < 0 else str(v)
    rest = re.sub(r'(?<![\w@])-?\d+(?![\w])', lambda m: hx(int(m.group(0))) if int(m.group(0)) >= 0 else '-' + hx(-int(m.group(0))), rest)
    rest = re.sub(r'(byte|word|dword) ptr \[', r'\1 ptr ds:[', rest) if re.search(r'ptr \[[0-9]', rest) else rest
    rest = re.sub(r'(?<!:)\[([0-9][0-9A-F]*h?)\]', r'ds:[\1]', rest)
    if op not in OK: return (None, None)
    if op in ('shl','shr','sar','sal','rol','ror','rcl','rcr') and ',' not in rest: rest += ', 1'
    if re.match(r'(lods|stos|movs|cmps|scas|ins|outs)[bw]$', op):
        if re.search(r'(es|cs|ss):', rest) and not op.startswith(('stos','scas','ins')) and not (op.startswith(('movs','cmps')) and rest.count(':')>1 and 'es:' in rest.split(',')[0] and rest.split(',')[1].strip().startswith('es')):
            return (None, None)
        rest = ''
    if op in ('enter',): pass
    return (op + ('\t' + rest if rest else ''), None)

# decode
tabword = {}
for s, n in TABLES.items():
    for k in range(n): tabword[s + 2 * k] = TBASE + struct.unpack_from('<H', IMG, s + 2 * k)[0]
work = list(entries) + [v for v in tabword.values()]; done = {}; newlabels = set(entries) | set(tabword.values()); covered = {a + k: None for a in tabword for k in (0, 1)}
while work:
    a = work.pop()
    while a in dbmap and a not in done and a not in covered:
        r = disasm(a)
        if not r: break
        text, n = r
        if any((a + k) not in dbmap or (a + k) in covered for k in range(n)): break
        ins, tgt = conv(text, a, n)
        if ins is None: break
        done[a] = (ins, tgt, n)
        for k in range(n): covered[a + k] = a
        op = ins.split('\t')[0]
        if tgt is not None:
            newlabels.add(tgt)
            if tgt in dbmap and tgt not in done: work.append(tgt)
        if op in ('ret', 'retf', 'iret', 'jmp', 'LJMP') or text.startswith(('ret', 'lret', 'iret', 'jmp', 'ljmp')): break
        a += n
print('decoded', len(done), 'instructions from', len(entries), 'entries')
# names for targets
def lab(t):
    if t in labels: return labels[t]
    return 'L%05X' % t
# rewrite: for each db line touched, re-emit the line as pieces
def inscope(i):
    for j in range(i + 1, min(len(L), i + 4000)):
        if L[j].startswith('@@') or re.search(r'\t[^;]*@@\d', L[j]): return True
        if re.match(r'^[A-Za-z_]\w*:', L[j]) or re.match(r'^\w+\s+(segment|ends|proc|endp)\b', L[j]): return False
    return False
touched = sorted({dbmap[a][0] for a in done} | {dbmap[a][0] for a in tabword if a in dbmap} | {dbmap[a][0] for a in newlabels if a in dbmap and a not in labels})
for i in reversed(touched):
    base = lineaddr[i]; code, _, com = splitc(L[i])
    m = re.match(r'^(\w+)?(\s+)db\s+(.*?)\s*$', code)
    bs = db_bytes(m.group(3)); out = []; pend = []; k = 0
    first_label = m.group(1)
    EQ = inscope(i)
    def mk(a):
        if EQ: out.append('L%05X\tequ\t$\t; (an equate: a label here would end the routine\'s @@ scope)' % a); return ''
        return lab(a) + ':'
    def flush(start):
        if pend:
            pre = mk(start) if (start in newlabels and start not in labels) else ''
            out.append(pre + '\tdb\t' + ', '.join(hx(x) for x in pend) + '\t;@%05X' % start)
    start = base
    while k < len(bs):
        a = base + k
        if a in tabword and k + 1 < len(bs):
            if pend: flush(start); pend = []
            out.append('\tdw\toffset ' + lab(tabword[a]) + '\t;@%05X' % a)
            k += 2; start = base + k; continue
        if a in done:
            if pend: flush(start); pend = []
            ins, tgt, n = done[a]
            if ins.startswith('LJMP'):
                pre = mk(a) if (a in newlabels and a not in labels) else ''
                out.append(pre + '\tdb\t0EAh\t; jmp far %Xh:%s\t;@%05X' % (int(ins.split()[1]), lab(tgt), a))
                out.append('\tdw\toffset %s, %s' % (lab(tgt), hx(int(ins.split()[1]))))
                k += n; start = base + k; continue
            if tgt is not None:
                op = ins
                if IMG[a] == 0xEB: ins = 'jmp\tshort ' + lab(tgt)
                elif IMG[a] == 0xE9: ins = 'jmp\tnear ptr ' + lab(tgt)
                else: ins = op + '\t' + lab(tgt)
            pre = mk(a) if (a in newlabels and a not in labels) else ''
            out.append(pre + '\t' + ins + '\t;@%05X' % a)
            k += n; start = base + k
        else:
            if (a in newlabels and a not in labels) and pend: flush(start); pend = []; start = a
            if not pend: start = a
            pend.append(bs[k]); k += 1
            if (a + 1) in newlabels and (a + 1) not in labels: flush(start); pend = []; start = a + 1
    if pend: flush(start)
    if first_label: out[0] = first_label + (' ' if out[0].startswith('\tdb') else '') + out[0].lstrip(':') if not out[0].startswith('\t') else first_label + out[0]
    L[i:i + 1] = out
# labels at targets inside remaining db or existing lines without label: report
missing = [t for t in newlabels if t not in labels and t not in done and t not in dbmap]
idx = {}
for i, l in enumerate(L):
    m = re.search(r';@([0-9A-F]{5})', l)
    if m and not l.lstrip().startswith(';'): idx.setdefault(int(m.group(1), 16), i)
for tg in sorted(missing):
    i = idx.get(tg)
    if i is None: print('no line for target %05X' % tg); continue
    L[i:i] = ['L%05X\tequ\t$\t; (an equate: a label here would end the routine\'s @@ scope)' % tg]
    idx = {k: (v + 1 if v >= i else v) for k, v in idx.items()}
import json
json.dump({'%05X' % a: n for a, (ins, tgt, n) in done.items()}, open(src + '.len.json', 'w'))
def wrap(l):
    c_, s_, k_ = splitc(l); m = re.match(r'^(\S*)(\s+)db\s+(.*?)\s*$', c_)
    if not m or len(l) < 110: return [l]
    toks = [x.strip() for x in re.findall(r"\s*('[^']*'|[^,]+)", m.group(3)) if x.strip()]
    out = []; cur = []
    for tk in toks:
        if cur and (len(cur) >= 16 or len(', '.join(cur + [tk])) > 80): out.append(cur); cur = []
        cur.append(tk)
    if cur: out.append(cur)
    res = [m.group(1) + '\tdb\t' + ', '.join(out[0]) + ('\t;' + k_ if s_ else '')]
    res += ['\tdb\t' + ', '.join(c) for c in out[1:]]
    return res
W = []
for l in L: W += wrap(l)
L = W
open(src, 'w', encoding='latin1', newline='').write('\r\n'.join(L))
