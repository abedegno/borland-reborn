"""ovysurvey.py: which of BC.EXE's functions are in BCX.OVY. Writes ../functions.tsv, a line for each function of BC.EXE, and prints the sums.

exact    the same bytes when what an address can change is left out: far addresses, near calls, offsets in DGROUP, words of 16 bits as constants,
         tables of a switch. Everything else counts: registers, places on the stack, jumps, bytes, the order of the instructions
shape    the same instructions with the same kinds of operands, by votes and difflib, 0 to 100, in the segment that has the neighbours
A function under 12 bytes says nothing and is counted apart.
The words that are left out are kept in build/survey.pkl."""
from ovyimage import *
import bisect, difflib, re
from collections import Counter, defaultdict


def fields(im, s, a, n):
    """[(offset, length, kind)] of the places of a function that an address can change; the code of the instructions, as ranges"""
    out, p, end, tables = [], a, a + n, []
    seen, todo = set(), [a]
    while todo:
        p = todo.pop()
        while a <= p < end and p not in seen:
            i = Decoder(16, s.code[p - s.start:p - s.start + 16], ip=p).decode()
            if i.is_invalid: break
            seen.add(p); q = p + i.len; b = s.code[p - s.start:q - s.start]; fc = i.flow_control
            if i.op_count and i.op0_kind == OpKind.FAR_BRANCH16: out.append((q - 4, 2, 'fo')); out.append((q - 2, 2, 'fs'))
            elif i.op_count and i.op0_kind == OpKind.NEAR_BRANCH16:
                t = i.near_branch16
                if fc == FlowControl.CALL or not a <= t < end: out.append((q - 2, 2, 'nc') if i.len > 2 else (q - 1, 1, 'nj'))
                else: todo.append(t)
            else:
                f = Decoder(16, s.code[p - s.start:p - s.start + 16], ip=p)
                c = f.get_constant_offsets(f.decode())
                if c.has_displacement and c.displacement_size == 2 and i.memory_base not in (Register.BP,): out.append((p + c.displacement_offset, 2, 'cs' if i.segment_prefix == Register.CS else 'd'))
                if c.has_immediate and c.immediate_size == 2: out.append((p + c.immediate_offset, 2, 'i'))
            tables.append((p, q))
            if fc == FlowControl.INDIRECT_BRANCH and i.op0_kind == OpKind.MEMORY and i.segment_prefix == Register.CS and i.memory_base == Register.BX:
                todo += im._table(s, a, p, im._base(s, p, i.memory_displacement))
            if fc in (FlowControl.RETURN, FlowControl.UNCONDITIONAL_BRANCH, FlowControl.INDIRECT_BRANCH) or i.mnemonic == Mnemonic.IRET: break
            p = q
    return sorted(set(out)), sorted(tables)


def pattern(im, s, a, n):
    """the function as a regular expression over bytes; and its fields"""
    f, code = fields(im, s, a, n); mask = bytearray(n)
    for p, q in code: mask[p - a:q - a] = b'\1' * (q - p)
    for p, l, _ in f: mask[p - a:p - a + l] = b'\0' * l
    b = s.code[a - s.start:a - s.start + n]; r = b''; k = 0
    while k < n:
        j = k
        while j < n and mask[j] == mask[k]: j += 1
        r += re.escape(b[k:j]) if mask[k] else b'[\\s\\S]{%d}' % (j - k); k = j
    return r, f, sum(mask)


def tokens(s, a, n):
    out = []
    for i in Decoder(16, s.code[a - s.start:a - s.start + n], ip=a):
        t = [i.mnemonic]
        for k in range(i.op_count):
            kd = i.op_kind(k)
            if kd == OpKind.REGISTER:
                r = i.op_register(k); t.append(1 if r < Register.AX else 3 if Register.ES <= r <= Register.GS else 2)
            elif kd == OpKind.MEMORY: t.append(4 if i.memory_base != Register.BP else 5)
            else: t.append(6)
        out.append(tuple(t))
    return out


def code_segments(im, more=()):
    return [s for s in im.segs if s.code and (s.flags & 1 or s.index in more)]


def main():
    o, b = load_ovy(), load()
    B, O = code_segments(b, range(103, 112)), code_segments(o)
    # where the sources are: whole BC segments
    rows_, found = [], defaultdict(list)
    for s in B:
        for a, n, near in b.functions(s):
            r, f, solid = pattern(b, s, a, n)
            hits = []
            if n >= 12:
                x = re.compile(r)
                for t in O:
                    p = 0
                    while True:
                        m = x.search(t.code, p)
                        if not m: break
                        hits.append((t, m.start() + t.start)); p = m.start() + 1
            rows_.append((s, a, n, near, solid, hits, f))
    # one place of many: by the segment that most of the neighbours name
    votes = defaultdict(Counter)
    for s, a, n, near, solid, hits, f in rows_:
        if len({h[0].index for h in hits}) == 1: votes[s.index][hits[0][0].index] += n
    out, used, pairs = [], defaultdict(list), []
    for s, a, n, near, solid, hits, f in rows_:
        pick = None
        if hits:
            order = [k for k, _ in votes[s.index].most_common()]
            hits.sort(key=lambda h: (order.index(h[0].index) if h[0].index in order else 999, abs(h[1] - a))); pick = hits[0]
            used[pick[0].index].append((pick[1], n)); pairs.append((s, a, n, pick, f))
        out.append([s, a, n, near, solid, pick, len(hits), 100 if pick else None])
    # the rest by shape, in the places that are not taken yet
    free = {}
    for t in O:
        u = sorted(used[t.index]); fs = [(a, n) for a, n, _ in o.functions(t) if not any(p <= a < p + q for p, q in u)]
        free[t.index] = [(a, n, tokens(t, a, n)) for a, n in fs]
    T = {t.index: t for t in O}
    every = [(t, a, n, k) for t in free for a, n, k in free[t]]
    for r in out:
        s, a, n = r[:3]
        if r[5] or n < 12: continue
        k = tokens(s, a, n); near_ = [x for x, _ in votes[s.index].most_common(2)]
        best = (0, None)
        for t, fa, fn, fk in every:
            if not (0.5 < (len(fk) + 1) / (len(k) + 1) < 2) or (t not in near_ and Counter(k) - Counter(fk) and sum((Counter(k) & Counter(fk)).values()) < 0.8 * max(len(k), len(fk))): continue
            q = round(100 * difflib.SequenceMatcher(None, k, fk, False).ratio()) + (0.5 if t in near_ else 0)
            if q > best[0]: best = (q, (T[t], fa))
        r[7] = int(best[0]); r[5] = best[1] if best[0] >= 60 else None
    with open(os.path.join(BCX, 'functions.tsv'), 'w') as g:
        g.write('# every function of BC.EXE, and where BCX.OVY has it; written by tools/ovysurvey.py. likeness: exact, or 0 to 100 by shape; -: under 12 bytes\n')
        g.write('# segment\toffset\tbytes\tlikeness\tplace in BCX.OVY\n')
        for s, a, n, near, solid, pick, h, q in out:
            exact = h > 0
            g.write('%s\t%04X\t%d\t%s\t%s\n' % (b.name(s.index), a, n, 'exact' if exact else '-' if q is None else q, '%s:%04X' % (o.name(pick[0].index), pick[1]) if pick else ''))
    import pickle
    pickle.dump(([(s.index, a, n, q if not h else 'exact', (pick[0].index, pick[1]) if pick else None) for s, a, n, near, solid, pick, h, q in out],
                 [(s.index, a, n, (p[0].index, p[1]), f) for s, a, n, p, f in pairs]), open(os.path.join(BCX, 'build', 'survey.pkl'), 'wb'))
    tot = Counter(); num = Counter()
    for s, a, n, near, solid, pick, h, q in out:
        c = 'exact' if h else 'tiny' if q is None else 'shape 90+' if q >= 90 else 'shape 60-89' if q >= 60 else 'none'
        tot[c] += n; num[c] += 1
    print('BC.EXE: %d functions, %d bytes in them, of %d bytes of code segments' % (len(out), sum(tot.values()), sum(len(s.code) for s in B)))
    for c in tot: print('  %-12s %5d functions %7d bytes' % (c, num[c], tot[c]))


if __name__ == '__main__':
    main()
