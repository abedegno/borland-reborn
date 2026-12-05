"""decode.py [ADDR...]: turn TASM's undecoded code bytes into instructions, in place.

The generated draft wrote what it could not trace as raw `db` lines. Now that the source carries
names and comments it cannot be generated again, so this decodes such stretches where they are:

1. Each run of raw db lines in a code segment (no instruction comment), or only the runs that
   start at the given hex addresses, is disassembled from its first byte.
2. An instruction becomes source text when it can be written plainly. A jump or call needs a
   label it can use: one already at the target, or a new one, `@@Lnnnnn` when the target is in
   the same local-label scope, else `Lnnnnn` where adding it splits no @@ reference.
3. tools/build.py assembles and links; where the result differs (or TASM reports an error), the
   instruction at the first difference goes back to bytes, and the build runs again, until the
   image is identical.

Instructions written back as bytes keep the decoded text in a comment (`db 0E8h, 12h, 34h ;
call L0F435`), as the generator did, so a second run leaves them alone."""
import glob, os, re, struct, subprocess, sys
import capstone
from capstone import x86

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
EXE = os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TASM.EXE')
BUILT = os.path.join(R, 'build', 'link', 'out', 'TASM.EXE')
FRAMES = {'CODE0': 0x0, 'C0F9B': 0xF9B, 'C1455': 0x1455, 'C1459': 0x1459}
MARK = re.compile(r';@([0-9A-F]{5})\s*$')
class _Raw:
    """a raw db line: db, then nothing after its bytes but the image mark (quotes may hold ';')"""
    def match(self, l):
        if not re.match(r'^\S*\s+db\s', l): return False
        rest = re.sub(r"'[^']*'", "''", l)
        rest = re.sub(r';@[0-9A-F]{5}\s*$', '', rest)
        return ';' not in rest
RAWDB = _Raw()
LABEL = re.compile(r'^([A-Za-z_@$?][\w@$?]*):')

d = open(EXE, 'rb').read()
HDR = struct.unpack_from('<H', d, 8)[0] * 16
IMG = d[HDR:]
md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_16); md.detail = True


def hx(v):
    if v < 10: return str(v)
    s = '%Xh' % v
    return ('0' + s) if s[0] in 'ABCDEF' else s


def dbtext(b):
    return 'db\t' + ', '.join(hx(x) for x in b)


class Src:
    """the source files as lines, with each line's segment and image address"""
    def __init__(self):
        self.files = {f: open(f, encoding='latin1').read().split('\n')
                      for f in sorted(glob.glob(os.path.join(R, 'src', '*.ASM')))}

    def save(self):
        for f, L in self.files.items():
            open(f, 'w', encoding='latin1').write('\n'.join(L))

    def scan(self, f):
        """per line: (segment name or None, address or None)"""
        seg = None; out = []
        for l in self.files[f]:
            m = re.match(r'^(\w+)\s+segment\b', l)
            if m: seg = m.group(1)
            if re.match(r'^\w+\s+ends\b', l): seg = None
            a = MARK.search(l)
            out.append((seg, int(a.group(1), 16) if a else None))
        return out


def scopes(lines):
    """scope number per line: a non-local label starts a new local-label scope"""
    s = 0; out = []
    for l in lines:
        m = LABEL.match(l)
        if m and not m.group(1).startswith('@@'): s += 1
        out.append(s)
    return out


DATA_IN_CODE = {0x15C46}     # the option table among C1459's code
EXPORTS = {}; IMPORTS = {}      # file -> names to declare public / extrn near


def safe_split(L, k):
    """a non-local label at line K would split no @@ label from its uses"""
    s = k
    while s > 0 and not (LABEL.match(L[s - 1]) and not LABEL.match(L[s - 1]).group(1).startswith('@@')): s -= 1
    s -= 1
    e = k + 1
    while e < len(L) and not (LABEL.match(L[e]) and not LABEL.match(L[e]).group(1).startswith('@@')): e += 1
    code = lambda a, b: ' '.join(re.sub(r"'[^']*'", '', l).split(';')[0] for l in L[max(a, 0):b])
    defs = lambda a, b: set(m.group(1) for l in L[max(a, 0):b] for m in [LABEL.match(l)] if m and m.group(1).startswith('@@'))
    before, after = code(s, k), code(k, e)
    return not any(re.search(r'(?<![\w@$?])%s(?![\w@$?])' % re.escape(x), after) for x in defs(s, k)) and \
        not any(re.search(r'(?<![\w@$?])%s(?![\w@$?])' % re.escape(x), before) for x in defs(k, e))


def declare(src):
    """add the public and extrn lines the decoded calls need"""
    for f, names in EXPORTS.items():
        L = src.files[f]
        have = set(re.findall(r'^\s+public\s+(\S+)', '\n'.join(L), re.M))
        k = max([j for j, l in enumerate(L[:400]) if re.match(r'^\s+public\s', l)] or
                [j for j, l in enumerate(L) if l.startswith('DGROUP')])
        for nm in sorted(names - have): L.insert(k + 1, '\tpublic\t' + nm)
    for f, names in IMPORTS.items():
        L = src.files[f]
        have = set(re.findall(r'^\s+extrn\s+([^:\s]+)', '\n'.join(L), re.M))
        k = max([j for j, l in enumerate(L[:600]) if re.match(r'^\s+(extrn|public)\s', l)] or
                [j for j, l in enumerate(L) if l.startswith('DGROUP')])
        for nm in sorted(names - have): L.insert(k + 1, '\textrn\t%s:near' % nm)


def runs(src, only):
    """(file, first line, last line + 1, start address, end address) of raw code runs"""
    out = []
    for f, L in src.files.items():
        info = src.scan(f); k = 0
        while k < len(L):
            seg, a = info[k]
            if seg in FRAMES and a is not None and RAWDB.match(L[k]) and not (only and a not in only):
                j = k + 1
                while j < len(L) and RAWDB.match(L[j]) and info[j][1] is None: j += 1
                # the run ends where the next marked line starts
                n = j
                while n < len(L) and info[n][1] is None: n += 1
                end = info[n][1] if n < len(L) else None
                # whole runs only (no relocated dw line inside; comments may follow), and not the data kept in code
                # segments: text, the 1-byte pads, the table at 15C46h
                quiet = all(re.match(r'^\s*(;.*)?$', L[x]) for x in range(j, n))   # comments only
                if end and end > a and quiet and end - a > 1 and a not in DATA_IN_CODE:
                    text = sum(32 <= c < 127 for c in IMG[a:end]) / (end - a)
                    if text < 0.8: out.append((f, k, j, a, end))
                k = j
            else:
                k += 1
    return out


def render(i, seg, target_name):
    """TASM text for a capstone instruction, or None"""
    m = i.mnemonic; ops = i.operands
    if i.bytes[0] in (0x9a, 0xea) or m in ('ljmp', 'lcall', 'retf' if False else ''): return None
    if i.bytes[0] in (0x66, 0x67, 0x0F): return None        # 386 forms: the modules are .286
    isbr = m in ('call', 'jmp', 'loop', 'loope', 'loopne', 'jcxz') or m.startswith('j')
    if isbr and ops and ops[0].type == x86.X86_OP_IMM:
        t = seg * 16 + (ops[0].imm & 0xFFFF)
        L = target_name(t)
        if L is None: return None
        a = i.address + seg * 16
        if m == 'jmp':
            if i.bytes[0] == 0xEB: return ('jmp\tshort ' + L) if t > a else ('jmp\t' + L)
            if -128 <= t - (a + 2) <= 127: return 'jmp\tnear ptr ' + L
        return m + '\t' + L
    sm = re.match(r'(rep[a-z]* )?(movs|stos|lods|scas|cmps|ins|outs)([bw])$', m)
    if sm:
        if any(op.type == x86.X86_OP_MEM and op.mem.segment not in (0, x86.X86_REG_DS, x86.X86_REG_ES) for op in ops):
            return None
        return m
    if m == 'xlatb': return 'xlat' if i.bytes[0] == 0xD7 else None
    m = {'cwde': 'cbw', 'cdq': 'cwd', 'popaw': 'popa', 'pushaw': 'pusha'}.get(m, m)
    out = []
    for op in ops:
        if op.type == x86.X86_OP_REG:
            out.append(i.reg_name(op.reg))
        elif op.type == x86.X86_OP_IMM:
            w = op.size or 2
            v = op.imm & ((1 << (8 * w)) - 1)
            ob = [b for b in i.bytes if b not in (0x26, 0x2e, 0x36, 0x3e, 0xf2, 0xf3)]
            out.append('-' + hx(0x10000 - v) if w == 2 and ob and ob[0] == 0x83 and v >= 0x8000 else hx(v))
        elif op.type == x86.X86_OP_MEM:
            mm = op.mem
            sz = {1: 'byte ptr ', 2: 'word ptr ', 4: 'dword ptr '}.get(op.size, '')
            if m in ('les', 'lds'): sz = 'dword ptr '
            if m == 'lea': sz = ''
            sr = {x86.X86_REG_CS: 'cs:', x86.X86_REG_ES: 'es:', x86.X86_REG_SS: 'ss:', x86.X86_REG_DS: 'ds:'}.get(mm.segment, '')
            regs = [i.reg_name(r) for r in (mm.base, mm.index) if r]
            disp = mm.disp
            if not regs:
                out.append(sz + (sr or 'ds:') + '[' + hx(disp & 0xFFFF) + ']')
            else:
                inner = '+'.join(regs)
                if disp: inner += ('-' + hx(-disp)) if disp < 0 else ('+' + hx(disp))
                out.append(sz + sr + '[' + inner + ']')
        else:
            return None
    if m == 'test' and len(ops) == 2 and all(o.type == x86.X86_OP_REG for o in ops) and i.bytes[0] in (0x84, 0x85):
        out = out[::-1]
    if m == 'xchg' and len(out) == 2 and all(o.type == x86.X86_OP_REG for o in ops): out = out[::-1]
    return (m + '\t' + ', '.join(out)).rstrip()


def decode_run(src, f, k0, k1, a0, a1, fallback):
    """replace lines k0..k1 of F (bytes a0..a1) with decoded lines; returns the new line count"""
    L = src.files[f]; info = src.scan(f)
    seg = FRAMES[info[k0][0]]
    head = LABEL.match(L[k0])
    # instructions of the run
    ins = []; a = a0
    while a < a1:
        i = next(md.disasm(IMG[a:a + 16], a - seg * 16), None)
        if i is None or a + i.size > a1 or a in fallback:
            n = i.size if (i is not None and a + i.size <= a1) else 1
            ins.append((a, None, IMG[a:a + n])); a += n; continue
        ins.append((a, i, IMG[a:a + i.size])); a += i.size
    starts = {x[0] for x in ins}
    sc = scopes(L); myscope = sc[k0]
    # labels already in the file: address -> (line, name)
    have = {}
    for k, l in enumerate(L):
        m = LABEL.match(l)
        if m and info[k][1] is not None: have.setdefault(info[k][1], (k, m.group(1)))
    new_inner = {}       # address in the run -> label
    add_outer = {}       # line -> label to add there

    def target_name(t):
        if a0 <= t < a1:
            if t not in starts: return None
            if t in have and have[t][0] == k0: return have[t][1]
            return new_inner.setdefault(t, '@@L%05X' % t)
        if t in have:
            k, nm = have[t]
            if not nm.startswith('@@') or sc[k] == myscope: return nm
            return None
        ks = [k for k, (s, ad) in enumerate(info) if ad == t and s == info[k0][0] and not RAWDB.match(L[k])]
        if ks:
            k = ks[0]
            if sc[k] == myscope: return add_outer.setdefault(k, '@@L%05X' % t)
            if (k not in add_outer or not add_outer[k].startswith('@@')) and safe_split(L, k):
                return add_outer.setdefault(k, 'L%05X' % t)
            return None
        # another module: a label (or a line to label) in the same segment, made public there
        for g, M in src.files.items():
            if g == f: continue
            gi = src.scan(g)
            for k, (s, ad) in enumerate(gi):
                if ad != t or s != info[k0][0]: continue
                lm = LABEL.match(M[k])
                if lm and not lm.group(1).startswith('@@'):
                    nm = lm.group(1)
                elif not lm and not RAWDB.match(M[k]) and safe_split(M, k):
                    nm = 'L%05X' % t; M[k] = nm + ':' + M[k]
                else:
                    return None
                EXPORTS.setdefault(g, set()).add(nm); IMPORTS.setdefault(f, set()).add(nm)
                return nm
        return None
    lines = []
    for a, i, b in ins:
        txt = render(i, seg, target_name) if i is not None else None
        if txt is None:
            com = ('\t; %s %s' % (i.mnemonic, i.op_str)) if i is not None else ''
            lines.append([a, '\t' + dbtext(b) + com])
        else:
            lines.append([a, '\t' + txt])
    for ln in lines:
        lab = new_inner.get(ln[0])
        if ln[0] == a0 and head: lab = head.group(1)
        ln[1] = (lab + ':' if lab else '') + ln[1] + '\t;@%05X' % ln[0]
    # a decoded line that is still bytes keeps the generator's form: one comment per db line
    L[k0:k1] = [x[1] for x in lines]
    shift = len(lines) - (k1 - k0)
    for k, nm in sorted(add_outer.items()):
        kk = k + (shift if k >= k1 else 0)
        L[kk] = nm + ':' + L[kk] if not L[kk].startswith('\t') else nm + ':' + L[kk]
    return lines


def build():
    r = subprocess.run([sys.executable, os.path.join(R, 'tools', 'build.py')], capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


def first_difference():
    if not os.path.exists(BUILT): return None
    b = open(BUILT, 'rb').read()
    if b == d: return -1
    hb = struct.unpack_from('<H', b, 8)[0] * 16
    bi = b[hb:]
    for k in range(min(len(bi), len(IMG))):
        if bi[k] != IMG[k]: return k
    return min(len(bi), len(IMG))


def main():
    only = set(int(x, 16) for x in sys.argv[1:])
    fallback = set()
    original = {f: list(L) for f, L in Src().files.items()}
    for it in range(400):
        src = Src(); src.files = {f: list(L) for f, L in original.items()}
        done = []
        for f, k0, k1, a0, a1 in sorted(runs(src, only), key=lambda r: (r[0], -r[1])):
            lines = decode_run(src, f, k0, k1, a0, a1, fallback)
            done += [(f, x[0]) for x in lines]
        declare(src); EXPORTS.clear(); IMPORTS.clear()
        src.save()
        rc, log = build()
        diff = first_difference()
        if rc == 0 and diff == -1:
            n = sum(1 for f, L in src.files.items() for l in L if RAWDB.match(l))
            print('identical after %d builds; %d instructions left as bytes' % (it + 1, len(fallback)))
            return 0
        err = re.search(r'\*\*Error\*\* (\w+\.ASM)\((\d+)\)', log)
        culprit = None
        if err:
            f = os.path.join(R, 'src', err.group(1)); ln = int(err.group(2)) - 1
            for k in range(ln, -1, -1):
                m = MARK.search(src.files[f][k])
                if m: culprit = int(m.group(1), 16); break
        elif diff is not None and diff >= 0:
            starts = sorted(a for f, a in done if a <= diff)
            culprit = starts[-1] if starts else None
        if culprit is None or culprit in fallback:
            if os.environ.get('KEEP'): print('source kept for inspection'); return 1
            for f, L in original.items(): open(f, 'w', encoding='latin1').write('\n'.join(L))
            print('cannot place the difference (%s); source restored' % (err.group(0) if err else hex(diff or 0)))
            print(log[-2000:])
            return 1
        fallback.add(culprit)
        print('build %d: back to bytes at %05X' % (it + 1, culprit))
    return 1


if __name__ == '__main__':
    sys.exit(main())
