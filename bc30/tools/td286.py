"""Compare the functions of Borland C++ 3.0's TD286.EXE with those of 2.0's, which has its source in ../bc20/td and ../bc20/td286.

    ../.venv/bin/python tools/td286.py [segNNN ...]     the totals, or each function of these segments of 3.0's
    ../.venv/bin/python tools/td286.py -l segNNN[:OFFSET] ...    listings of 3.0's, with the names that are known
    ../.venv/bin/python tools/td286.py --names          write td286/map/names.tsv

names.tsv is for listings alone. Its names come from 2.0's: equal instructions in paired functions vote for what an address of 3.0's is called
there. The names in td286/symbols.tsv come from sources that are equal, and go before them.

Instructions are compared as text, without the addresses, the targets of calls and jumps, and numbers from 100h. So "same" does not
prove that a function is equal: a call to another function does not show. Functions are paired in the order of the file, and what is left
between two pairs by likeness."""
import collections, difflib, os, re, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
arguments, sys.argv = sys.argv[1:], sys.argv[:1]
sys.path.insert(0, os.path.join(R, '..', 'bc20', 'td', 'tools'))
import image

Function = collections.namedtuple('Function', 'segment offset size code name')


def functions(im):
    out = []
    for s in im.codesegs():
        for offset, size, near in im.functions(s):
            code = []
            for _, t, _ in im.listing(s, offset, size):
                if t.startswith('call'): t = ' '.join(t.split()[:2])
                elif re.match('j|loop', t): t = t.split()[0]
                code.append(re.sub(r'\b0?[0-9A-F]{3,4}h\b', 'N', t))
            out.append(Function(s.index, offset, size, tuple(code), im.label(s.index, offset)))
    return out


def pair(old, new):
    """{number in NEW: (number in OLD, likeness)}"""
    x, y, pairs, used = [f.code for f in old], [f.code for f in new], {}, set()
    for kind, i1, i2, j1, j2 in difflib.SequenceMatcher(None, x, y, False).get_opcodes():
        if kind == 'equal':
            for k in range(i2 - i1): pairs[j1 + k] = i1 + k, 1.0; used.add(i1 + k)
        elif kind == 'replace':
            found = []
            for i in range(i1, i2):
                for j in range(j1, j2):
                    if max(len(x[i]), len(y[j])) < 4 * min(len(x[i]), len(y[j])) + 8:
                        r = 1.0 if x[i] == y[j] else difflib.SequenceMatcher(None, x[i], y[j], False).ratio()
                        if r > .4: found.append((r, i, j))
            for r, i, j in sorted(found, reverse=True):
                if i not in used and j not in pairs: used.add(i); pairs[j] = i, r
    rest = collections.defaultdict(list)                # moved, but the same
    for i in range(len(old)):
        if i not in used: rest[x[i]].append(i)
    for j in range(len(new)):
        if j not in pairs and rest[y[j]]: pairs[j] = rest[y[j]].pop(), 1.0
    return pairs


NAMES = os.path.join(R, 'td286', 'map', 'names.tsv')


def operands(im, f):
    """[(the instruction without its addresses, what it names: 'DS:XXXX', or 'PARA:XXXX' of a function)]"""
    s, out = im.segs[f.segment], []
    for (p, t, _), plain in zip(im.listing(s, f.offset, f.size), f.code):
        named = []
        m = re.match(r'call (?:far|near) (\S+)', t)
        ins = image.Decoder(16, s.code[p - s.start:p - s.start + 16], ip=p).decode()
        if m and ins.op0_kind == image.OpKind.FAR_BRANCH16:
            a = im.resolve(ins.far_branch_selector, ins.far_branch16, 0)
            named = ['%04X:%04X' % (im.segs[a[0]].para, a[1])] if a else []
        elif m and ins.op0_kind == image.OpKind.NEAR_BRANCH16: named = ['%04X:%04X' % (s.para, ins.near_branch16)]
        else:
            for k in range(ins.op_count):
                if ins.op_kind(k) == image.OpKind.MEMORY and ins.memory_base != image.Register.BP and ins.memory_displ_size == 2: named.append('DS:%04X' % ins.memory_displacement)
                elif ins.op_kind(k) == image.OpKind.IMMEDIATE16 and ins.immediate(k) > 0x200: named.append('DS:%04X' % ins.immediate(k))
        out.append((plain, named))
    return out


def write_names(ours, theirs, old, new, pairs):
    votes = collections.defaultdict(collections.Counter)
    for j, (i, _) in pairs.items():
        a, b = operands(ours, old[i]), operands(theirs, new[j])
        votes['%04X:%04X' % (theirs.segs[new[j].segment].para, new[j].offset)]['%04X:%04X' % (ours.segs[old[i].segment].para, old[i].offset)] += 2
        for x, y, n in difflib.SequenceMatcher(None, [q[0] for q in a], [q[0] for q in b], False).get_matching_blocks():
            for k in range(n):
                for u, v in zip(a[x + k][1], b[y + k][1]): votes[v][u] += 1
    names, used, rows = ours._names, {}, []
    for v, c in sorted(votes.items(), key=lambda z: -z[1].most_common(1)[0][1]):
        best = [(n, u) for u, n in c.most_common() if u in names]
        if best and 2 * best[0][0] > sum(c.values()) and names[best[0][1]] not in used:
            used[names[best[0][1]]] = v; rows.append((names[best[0][1]], v, '%d of %d' % (best[0][0], sum(c.values()))))
    open(NAMES, 'w').write('# drafts for listings, not proved: name, address in 3.0, votes\n' + ''.join('%s\t%s\t%s\n' % r for r in sorted(rows, key=lambda r: r[0].lower())))
    print('%d names' % len(rows))


def main():
    if arguments[:1] == ['-l']:
        im = image.Image(image.PROGRAMS['td286bc30']); im.symbols(NAMES); im.symbols()
        for a in arguments[1:]:
            seg, _, at = a.partition(':'); s = im.segs[im.index(seg)]
            for offset, size, near in im.functions(s):
                if at and not offset <= int(at, 16) < offset + size: continue
                print('\n%s: %s:%04X, %d bytes%s' % (im.label(s.index, offset), seg, offset, size, ', near' if near else ''))
                for p, t, note in im.listing(s, offset, size): print('%04X  %-44s %s' % (p, t, note))
        return
    ours = image.Image(image.PROGRAMS['td286']); ours.symbols()
    theirs = image.Image(os.path.join(image.TOOLCHAINS, 'BC30', 'IDE', 'TD286.EXE'))
    old, new = functions(ours), functions(theirs)
    pairs = pair(old, new)
    if arguments == ['--names']: return write_names(ours, theirs, old, new, pairs)
    if arguments:
        for j, f in enumerate(new):
            if theirs.name(f.segment) in arguments:
                i, r = pairs.get(j, (None, 0))
                print('%s:%04X %5d  %s' % (theirs.name(f.segment), f.offset, f.size,
                                           'new' if i is None else '%3d%%  %s:%04X %s' % (r * 100, ours.name(old[i].segment), old[i].offset, old[i].name)))
        return
    kinds = collections.OrderedDict((k, [0, 0]) for k in ('same', 'more than 90%', '40 to 90%', 'new'))
    changed = set()
    for j, f in enumerate(new):
        r = pairs.get(j, (0, 0))[1]
        k = kinds['same' if r == 1 else 'more than 90%' if r > .9 else '40 to 90%' if r else 'new']
        k[0] += 1; k[1] += f.size
        if r != 1: changed.add(f.segment)
    for name, im, l in (('2.0', ours, old), ('3.0', theirs, new)):
        print('%s: %d segments, %d functions, %d bytes' % (name, len(im.codesegs()), len(l), sum(f.size for f in l)))
    for k, (n, size) in kinds.items(): print('%-14s %5d functions %7d bytes' % (k, n, size))
    print('%d segments have only functions that are the same' % len({f.segment for f in new} - changed))


if __name__ == '__main__':
    main()
