"""Search for the spelling of a source that Borland C++ 3.0 turns into the original's instructions.

    ../../.venv/bin/python tools/respell.py --tdbc30|--tprofbc30 [--write] [--rounds N] [FILE.C ...]

Its compiler shows more of the source than that of 2.0 did: whether a value is given in an `if' or before it, and the order of the local variables.
Each candidate is the source with one change of these kinds:

    split     if ((x = f()) != 0)   becomes   x = f(); if (x)          and the other way round
    move      a local variable is declared in another place of its block
    guard     what was only for TD286 or TDW is for 3.0 too, or what was for 3.0 is only for TD286
    break     the last case of a switch has one, or not
    else      if (c) { ...; return x; } ... return y;   becomes   if (c) { ... } else { ... return y; } return x;   and the other way round

A candidate is compiled and the instructions of each function compared with those of the function that it has to be. The changes that bring it nearer are
put together, one after the other, and the search goes on from there. In the end each change is compiled for the other programs that have the source;
one that would change their code goes under an #if. Without --write only the changes are shown. A better score proves nothing:
check.py has to follow, for all programs that share the source, and the installers have to be made."""
import collections, difflib, os, re, shutil, sys, tempfile
from concurrent.futures import ThreadPoolExecutor

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
arguments, sys.argv = sys.argv[1:], sys.argv[:1]
sys.path[:0] = [os.path.join(R, 'tools'), os.path.join(R, '..', '..', 'bc20', 'td', 'tools'), os.path.join(R, '..', '..', 'exhume', 'tools')]
import image, targets, build
from omf import module_masked
from iced_x86 import Decoder, OpKind

BOXES, EACH = int(os.environ.get('BOXES', 10)), 14        # DOS sessions at a time, and compilations in one


def lines_of(code, mask=None):
    """an instruction a line, without what the linker writes and where a jump goes"""
    out = []
    for i in Decoder(16, bytes(code), ip=0):
        w = [str(int(i.code))]
        if i.is_call_far or i.is_call_near or code[i.ip] == 0x0E: continue
        for k in range(i.op_count):
            o = i.op_kind(k)
            if o == OpKind.REGISTER: w.append('r%d' % i.op_register(k))
            elif o == OpKind.MEMORY:
                d = i.memory_displacement & 0xffff; near = d < 0x300 or d >= 0xfd00
                w.append('m%d,%d,%d,%s' % (i.segment_prefix, i.memory_base, i.memory_index, d if near and (i.memory_base or i.memory_index) else 'far'))
            elif o in (OpKind.NEAR_BRANCH16, OpKind.FAR_BRANCH16): w[0] = 'j%d' % int(i.mnemonic)
            elif o in (OpKind.IMMEDIATE8, OpKind.IMMEDIATE16, OpKind.IMMEDIATE8TO16):
                v = i.immediate(k) & 0xffff; w.append(str(v if (v < 0x100 or v >= 0xff00) and not (mask and mask[i.ip + i.len - 1]) else 'word'))
        out.append(' '.join(w))
    return out


DECLARATION = re.compile(r'\t+(?!return\b|goto\b|case\b|else\b|break\b|continue\b|static\b|extern\b)(?:(?:unsigned|struct|union|register|const) )*[A-Za-z_]\w*(?: (?:far|near|huge|int|char|long))*(?: \**| ?\*+ ?)(?:far \*+)?\w+(?:\[[^;]*\])*(?: = [^;]*)?(?:, ?(?:far )?\**\w+(?:\[[^;]*\])*(?: = [^;]*)?)*;[ \t]*(?:/\*.*\*/)?$')


def candidates(L):
    """[(what, first line, lines to replace, new lines)]"""
    out = []; k = 0
    for k, l in enumerate(L):
        m = re.match(r'(\t+)if \(\(([*\w.\[\]>-]+) = (.*?)\) (!=|==) (0|NULL)(\)| && .*\)| \|\| .*\))( \{| ?[^{]*;)?((?:\s*/\*.*)?)$', l)
        if m and m[3].count('(') == m[3].count(')') and not re.search(r'(\)|\belse|\bdo)\s*(/\*.*\*/)?$', L[k - 1]):
            out.append(('split', k, 1, [m[1] + m[2] + ' = ' + m[3] + ';' + (m[8] or ''), m[1] + 'if (' + ('!' if m[4] == '==' else '') + m[2] + m[6] + (m[7] or '')]))
        if k + 1 < len(L):
            a, b = re.match(r'(\t+)([*\w.\[\]>-]+) = (.*);((?:\s*/\*.*\*/)?)$', l), re.match(r'(\t+)if \((!?)([*\w.\[\]>-]+)(\)| && .*\)| \|\| .*\))(.*)$', L[k + 1])
            if a and b and a[1] == b[1] and a[2] == b[3]:
                out.append(('join', k, 2, [b[1] + 'if ((' + a[2] + ' = ' + a[3] + ') ' + ('==' if b[2] else '!=') + ' 0' + b[4] + b[5] + (a[4] if '/*' not in b[5] else '')]))
        if re.match(r'#\s*if', l) and 'TD286' in l:
            n = re.sub(r'^#\s*ifdef TD286\b', '#if defined(TD286) || defined(BC30) && !defined(INSTALLER)', l)
            n = re.sub(r'^#\s*ifndef TD286\b', '#if !defined(TD286) && (!defined(BC30) || defined(INSTALLER))', n)
            n = re.sub(r'defined\(TD286\) && defined\(BC30\)|defined\(BC30\) && defined\(TD286\)', 'defined(BC30) && !defined(INSTALLER)', n)
            n = re.sub(r'!defined\(TD286\) \|\| !defined\(BC30\)|!defined\(BC30\) \|\| !defined\(TD286\)', '!defined(BC30) || defined(INSTALLER)', n)
            if n != l: out.append(('guard', k, 1, [n]))
        elif re.match(r'#\s*ifn?def TDW\b', l) and k > 20:
            out.append(('guard', k, 1, ['#if ' + ('defined(TDW) || defined(BC30) && !defined(INSTALLER)' if 'ifdef' in l else '!defined(TDW) && (!defined(BC30) || defined(INSTALLER))')
                                        + re.sub(r'^#\s*ifn?def TDW', '', l)]))
        elif re.match(r'#\s*if(def)? .*BC30', l) and k > 20:
            n = re.sub(r'^#\s*ifdef BC30\b', '#if defined(BC30) && (defined(TD286) || defined(INSTALLER))', l)
            n = re.sub(r'defined\(BC30\) && !defined\(INSTALLER\)', 'defined(TD286) && defined(BC30)', n)
            if n != l: out.append(('guard', k, 1, [n]))
    for a, e in functions_in(L):
        for k in range(a, e):
            m = re.match(r'(\t+)switch \(.*\) \{', L[k])
            if m:                                       # the last case of a switch with a break, or without
                z = next((j for j in range(k + 1, e) if re.match(m[1] + r'\}', L[j])), None)
                if z and re.match(m[1] + r'\tbreak;', L[z - 1]): out.append(('break', z - 1, 1, []))
                elif z and not re.match(m[1] + r'\t(return|goto|continue)\b', L[z - 1]) and L[z - 1][:1] != '#': out.append(('break', z, 0, [m[1] + '\tbreak;']))
            m = re.match(r'\tif \((.*)\) \{$', L[k])     # if (c) { ...; return x; } ... return y;   and   if (c) ... else { ...; return y; } return x;
            z = m and next((j for j in range(k + 1, e) if re.match(r'\t\}', L[j])), None)
            if z and z + 1 < e - 1 and L[z] == '\t}' and re.match(r'\t\treturn\b', L[z - 1]) and re.match(r'\treturn\b', L[e - 2]) \
                    and not any(l[:1] == '#' or re.match(r'\w+:', l) for l in L[z:e]):
                out.append(('else', k, e - 1 - k, L[k:z - 1] + ['\t} else {'] + ['\t' + l if l else l for l in L[z + 1:e - 1]] + ['\t}', L[z - 1][1:]]))
            if z and L[z] == '\t} else {' and re.match(r'\t(return\b.*;)', L[e - 2]) and L[e - 3] == '\t}' and re.match(r'\t\treturn\b', L[e - 4]) \
                    and not any(l[:1] == '#' for l in L[z:e]):
                out.append(('else', k, e - 1 - k, L[k:z] + ['\t' + L[e - 2], '\t}'] + [l[1:] for l in L[z + 1:e - 3]]))
    k = 0
    while k < len(L):
        if not (L[k].rstrip().endswith('{') and k + 1 < len(L) and DECLARATION.match(L[k + 1])):
            k += 1; continue
        a = k = k + 1
        while k < len(L) and DECLARATION.match(L[k]): k += 1
        block = []                                      # one variable a line
        for l in L[a:k]:
            code = l.split('/*')[0].rstrip()
            if ',' in code and '(' not in code and '[' not in code and '{' not in code and '=' not in code:
                m = re.match(r'(\t+(?:(?:unsigned|struct|union|register|const) )*\w+(?: (?:far|int|char|long))*) ?(.*);$', code); names = [x.strip() for x in m[2].split(',')]
                block.append((m[1], names, l))
            else: block.append((None, [code], l))
        flat = [(i, j) for i, (_, names, _) in enumerate(block) for j in range(len(names))]
        if len(flat) < 2: continue
        single = lambda i, j: block[i][2] if block[i][0] is None else block[i][0] + ' ' + block[i][1][j] + ';'
        near = len(flat) > 9
        for x in range(len(flat)):
            for y in range(len(flat)):
                if x == y or y == x - 1 or near and abs(x - y) > 2 and y not in (0, len(flat) - 1): continue
                order = [f for f in flat if f != flat[x]]; order.insert(y, flat[x]); new = []
                for i, j in order:                       # those that stood together stay so where they can
                    if new and block[i][0] is not None and new[-1][0] == i: new[-1][1].append(j)
                    elif block[i][0] is not None: new.append((i, [j]))
                    else: new.append((i, [0]))
                text = [block[i][2] if block[i][0] is None or js == list(range(len(block[i][1]))) else block[i][0] + ' ' + ', '.join(block[i][1][j] for j in js) + ';' for i, js in new]
                out.append(('move', a, k - a, text))
    return out


def apply(L, change):
    _, at, n, new = change
    return L[:at] + new + L[at + n:]


def pieces(code):
    """[(start, end)] of the functions of a segment: one begins with push bp / mov bp,sp behind a return, or behind a table of a switch"""
    at = [m.start() for m in re.finditer(rb'\x55\x8B\xEC', code)]
    good = [a for a in at if a == 0 or code[a - 1] in (0xC3, 0xCB) or a > 2 and code[a - 3] in (0xC2, 0xCA) or a > 2 and code[a - 2] in (0xC3, 0xCB, 0) or code[a - 1] < 0x40]
    if not good or good[0]: good.insert(0, 0)
    return list(zip(good, good[1:] + [len(code)]))


def functions_in(L):
    """[(first line, line behind the end)] of the functions of a source"""
    out = []
    for k, l in enumerate(L):
        if l.rstrip() == '{':
            a = k
            while a and L[a - 1].strip() and not re.match(r'[#}/]|.*;\s*$|.*\*/\s*$', L[a - 1]): a -= 1
            e = next((j for j in range(k, len(L)) if re.match(r'\}\s*(/\*.*)?$', L[j])), len(L) - 1); out.append((a, e + 1))
    return out


def line_numbers(obj):
    """{segment: [(line, offset)]} from the LINNUM records that -y makes"""
    out, i = collections.defaultdict(list), 0
    while i < len(obj):
        n = int.from_bytes(obj[i + 1:i + 3], 'little'); r = obj[i + 3:i + 2 + n]
        if obj[i] & 0xFE == 0x94:
            w = 4 if obj[i] & 1 else 2; k = 1; seg = r[1] if r[1] < 0x80 else (r[1] & 0x7f) << 8 | r[2]; k = 2 if r[1] < 0x80 else 3
            for j in range(k, len(r) - 1 - w, 2 + w): out[seg].append((int.from_bytes(r[j:j + 2], 'little'), int.from_bytes(r[j + 2:j + 2 + w], 'little')))
        i += 3 + n
    return out


class Search:
    """The functions of a source are searched each for itself, but many together: a compilation tries one change in each function."""
    def __init__(self, program, path):
        self.program, self.path = program, path
        self.im = image.Image(program); self.cfg = program.config(); self.theirs = []
        raw = open(path, encoding='latin1', newline='').read()
        self.nl = '\r\n' if '\r\n' in raw else '\n'; self.lines = raw.split(self.nl)
        m = re.search(r'/\* %s part: ([0-9A-F]+)-([0-9A-F]+)' % program.keyword, raw)
        for name in targets.segments(path, program):
            start = int(name[7:], 16) if re.match(r'seg\d+_', name) else 0
            s = self.im.segs[self.im.index(name[:6])]
            for off, size, _ in self.im.functions(s):
                if off >= start and (not m or int(m[1], 16) <= off < int(m[2], 16)): self.theirs.append(lines_of(s.code[off - s.start:off - s.start + size]))
        self.bags = [collections.Counter(t) for t in self.theirs]
        self.work = tempfile.mkdtemp(prefix='respell-'); self.cfg.build = os.path.join(self.work, 'obj')
        self.known = {}

    def objects(self, texts, pool, more=''):
        where = tempfile.mkdtemp(dir=self.work); files = []
        old = self.cfg.directives
        if more: self.cfg.directives = lambda src: (old(src)[0], old(src)[1] + more)
        for k, t in enumerate(texts):
            f = os.path.join(where, 'V%04d.C' % k); files.append(f)
            with open(f, 'w', encoding='latin1', newline='') as h: h.write(self.nl.join(t))
            p = self.cfg.obj(self.cfg.stem(f))
            if os.path.exists(p): os.remove(p)
        try: list(pool.map(lambda fs: build._session(self.cfg, fs, 600), [files[k:k + EACH] for k in range(0, len(files), EACH)]))
        finally: self.cfg.directives = old
        out = [open(p, 'rb').read() if os.path.exists(p) else None for p in (self.cfg.obj(self.cfg.stem(f)) for f in files)]
        shutil.rmtree(where); return out

    def parts(self, obj):
        """the functions of an object: [(segment, start, its instructions)]"""
        if obj is None: return None
        _, segs, data, mask, _ = module_masked(obj); out = []
        for i, s in enumerate(segs, 1):
            if s[1].endswith('CODE') and s[2]:
                code = bytes(data[i]); out += [(i, a, lines_of(code[a:e], mask[i][a:e])) for a, e in pieces(code)]
        return out

    def distance(self, t, j):
        key = tuple(t), j
        if key not in self.known:
            n, u = 0, self.theirs[j]
            for op, i, e, x, y in difflib.SequenceMatcher(None, t, u, False).get_opcodes():
                if op == 'replace' and e - i == y - x:  # an address that the linker writes can be a small number, as that of a stub is
                    n += 2 * sum(a != b and not (a.endswith('word') and a.split()[:-1] == b.split()[:-1]) for a, b in zip(t[i:e], u[x:y]))
                elif op != 'equal': n += e - i + y - x
            self.known[key] = n
        return self.known[key]

    def run(self, rounds, pool):
        name = os.path.basename(self.path)
        plain, numbered = self.objects([self.lines], pool)[0], self.objects([self.lines], pool, ' -y')[0]
        if plain is None: print(name + ': does not compile', flush=True); return []
        now, other = self.parts(plain), self.parts(numbered)
        if len(now) != len(other): other = now
        goal = []                                       # the function of the original that each of ours has to become
        for _, _, t in now:
            bag = collections.Counter(t); score = [2 * sum((bag & b).values()) / max(1, len(t) + sum(b.values())) for b in self.bags]
            j = max(range(len(score)), key=score.__getitem__); goal.append(j if score[j] > .4 else None)
        spans, numbers = functions_in(self.lines), line_numbers(numbered); place = {}
        for n, (a, e) in enumerate(spans):
            at = [(seg, off) for seg, l in numbers.items() for line, off in l if a < line <= e]
            if at:
                seg, off = min(at); k = [k for k, (s, start, _) in enumerate(other) if s == seg and start <= off]
                if k: place[n] = k[-1]
        cost = lambda p: [self.distance(t, g) if g is not None else 0 for (_, _, t), g in zip(p, goal)] if p and len(p) == len(goal) else None
        base = first = cost(now); done, tried = [], set()
        for _ in range(rounds):
            if not sum(base): break
            spans, groups, alone = functions_in(self.lines), collections.defaultdict(list), []
            for c in candidates(self.lines):
                key = (tuple(self.lines[c[1] - 1:c[1] + c[2] + 1]), tuple(c[3]))
                n = next((n for n, (a, e) in enumerate(spans) if a <= c[1] < e), None)
                if n is None: alone.append(c)
                elif n in place and goal[place[n]] is not None and base[place[n]] and key not in tried: groups[n].append(c)
            variants = [[(n, g[k]) for n, g in groups.items() if k < len(g)] for k in range(max(map(len, groups.values()), default=0))]
            texts = []
            for v in variants:
                t = self.lines
                for _, c in sorted(v, key=lambda x: -x[1][1]): t = apply(t, c)
                texts.append(t)
            objs = list(pool.map(self.parts, self.objects(texts + [apply(self.lines, c) for c in alone], pool)))
            best, again = {}, []
            for v, p in zip(variants, objs):
                s = cost(p)
                if s is None: again += v; continue
                for n, c in v:
                    k = place[n]
                    if s[k] < base[k] and (n not in best or s[k] < best[n][0]): best[n] = s[k], c
            for (n, c), p in zip(again, map(self.parts, self.objects([apply(self.lines, c) for _, c in again], pool))) if len(again) < 150 else ():
                s = cost(p)
                if s and s[place[n]] < base[place[n]] and (n not in best or s[place[n]] < best[n][0]): best[n] = s[place[n]], c
            chosen = [c for _, c in best.values()]
            for c, p in zip(alone, objs[len(variants):]):
                s = cost(p)
                if s and sum(s) < sum(base): chosen.append(c)
            if not chosen: break
            text = self.lines
            for c in sorted(chosen, key=lambda c: -c[1]): text = apply(text, c)
            s = cost(self.parts(self.objects([text], pool)[0]))
            if s is None or sum(s) >= sum(base):        # they do not go together: only the best one
                if not best: break
                chosen = [min(best.items(), key=lambda x: x[1][0] - base[place[x[0]]])[1][1]]; text = apply(self.lines, chosen[0])
                s = cost(self.parts(self.objects([text], pool)[0]))
                if s is None or sum(s) >= sum(base): break
            done += [c[0] for c in chosen]; self.lines, base = text, s
        print('%-14s %4d -> %4d instructions, %d of %d functions equal, %d without a counterpart  %s' % (name, sum(first), sum(base), sum(not x and g is not None for x, g in zip(base, goal)), len(goal),
              goal.count(None), ' '.join('%d %s' % (n, w) for w, n in collections.Counter(done).items())), flush=True)
        return done


OTHERS = ['td', 'tprof', 'tdw', 'td286', 'td286bc30', 'tdbc30', 'tprofbc30']


def hunks(a, b):
    """what changed, as changes of A for apply(); the two ends of a move are one"""
    out = []
    for op, i, j, x, y in difflib.SequenceMatcher(None, a, b, False).get_opcodes():
        if op == 'equal': continue
        between = a[out[-1][1] + out[-1][2]:i] if out else []
        if out and (len(between) < 40 and all(DECLARATION.match(l) for l in between) or len(between) < 6 and all(l[:1] not in ('}', '#') for l in between)):
            _, at, n, new = out.pop(); out.append(('', at, j - at, new + a[at + n:i] + b[x:y]))
        else: out.append(('', i, j - i, b[x:y]))
    return out


def for_all(search, before, after, pool):
    """AFTER with an #if around each change that another program does not bear"""
    def codes(program, texts):
        cfg = program.config(); cfg.build = os.path.join(search.work, 'obj-' + program.key)
        if '286' in program.key:                        # Turbo C 2.01 compiled it: ../../../bc20/td286/tools/check286.py
            m = image.own_switches(search.path, program.keyword) or image.own_switches(search.path, 'td286')
            cfg.compiler = lambda f: 'TC201'; cfg.directives = lambda f: (None, '-mm -O -Z -d -Dregister= ' + (m[1] if m else '')); cfg.profile.setdefault('stage', {})['crlf'] = True
        where = tempfile.mkdtemp(dir=search.work); files = []
        for k, t in enumerate(texts):
            f = os.path.join(where, 'V%04d.C' % k); files.append(f)
            with open(f, 'w', encoding='latin1', newline='') as h: h.write(search.nl.join(t))
        for k in range(0, len(files), EACH): build._session(cfg, files[k:k + EACH], 600)
        out = []
        for f in files:
            p = cfg.obj(cfg.stem(f)); m = module_masked(open(p, 'rb').read()) if os.path.exists(p) else None
            out.append(m and [bytes(m[2][i]) for i, g in enumerate(m[1], 1) if g[1].endswith('CODE') or g[0] == '_DATA'])
        return out
    # the installers of 3.0 come from the same compiler; build30.py of ../../../bc20/tdinst checks them
    changes = hunks(before, after); others = [image.PROGRAMS[k] for k in OTHERS if k != search.program.key and targets.segments(search.path, image.PROGRAMS[k])]
    results = list(pool.map(lambda p: codes(p, [before] + [apply(before, c) for c in changes]), others)); text, notes = before, []
    for n in reversed(range(len(changes))):
        _, at, k, new = changes[n]
        altered = {p.key for p, r in zip(others, results) if r[0] is None or r[0] != r[n + 1]}
        if altered and any(l[:1] == '#' for l in before[at:at + k] + new): notes.append('line %d, a change of an #if, not taken' % (at + 1)); continue
        if altered:
            for condition, holds in (('#ifdef BC30', lambda k: 'bc30' in k), ('#ifndef TD286', lambda k: '286' not in k),
                                     ('#ifndef PROFILER', lambda k: 'prof' not in k), ('#if defined(BC30) && !defined(TD286)', lambda k: 'bc30' in k and '286' not in k),
                                     ('#if defined(BC30) && !defined(PROFILER)', lambda k: 'bc30' in k and 'prof' not in k)):
                if holds(search.program.key) and not any(holds(x) for x in altered): break
            else: notes.append('line %d changes %s' % (at + 1, ' '.join(sorted(altered)))); continue
            old = before[at:at + k]; a = 0
            while a < min(len(old), len(new)) and old[a] == new[a]: a += 1
            z = 0
            while z < min(len(old), len(new)) - a and old[-1 - z] == new[-1 - z]: z += 1
            cut = lambda t: t[a:len(t) - z]
            new = new[:a] + [condition] + cut(new) + (['#else'] if cut(old) else []) + cut(old) + ['#endif'] + new[len(new) - z:]
            notes.append('line %d: %s' % (at + 1, condition))
        text = text[:at] + new + text[at + k:]
    if notes: print('    ' + '; '.join(notes), flush=True)
    return text


def main(a):
    program = image.choose(a); write = '--write' in a; rounds = 6
    if '--rounds' in a: k = a.index('--rounds'); rounds = int(a[k + 1]); del a[k:k + 2]
    named = [os.path.basename(x) for x in a if x[0] != '-']
    with ThreadPoolExecutor(BOXES) as pool:
        for f in targets.sources(program, '.C'):
            if named and os.path.basename(f) not in named or not targets.segments(f, program): continue
            s = Search(program, f); before = s.nl.join(s.lines)
            try:
                if s.run(rounds, pool):
                    text = s.nl.join(for_all(s, before.split(s.nl), s.lines, pool))
                    if write: open(f, 'w', encoding='latin1', newline='').write(text)
                    elif named: print('\n'.join(l for l in difflib.unified_diff(before.split(s.nl), text.split(s.nl), lineterm='', n=0) if l[:3] not in ('---', '+++')))
            finally: shutil.rmtree(s.work, ignore_errors=True)


if __name__ == '__main__':
    sys.exit(main(arguments))
