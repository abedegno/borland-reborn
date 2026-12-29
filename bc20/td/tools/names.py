"""Choose names for the functions of an overlaid file that agree with the order of its stubs.

    ../../.venv/bin/python tools/names.py FILE

The compiler lists the publics of a file by a key it makes of the name (as the source spells it), and TLINK gives out the stubs in that order, so
an overlaid function's place among the stubs limits what it can have been called. FILE has one line for every function,
in the order of the stubs: words to combine, as in

    pascal (lower|small|to) (case|letters)      ->  lowerCase, toLetters ...
    cdecl  (word|name) (at|of|in) (|line)       ->  wordAt, nameInLine ...

Prints the choice that takes the earliest possible words, with the keys; or how far it got."""
import itertools, os, re, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'profile'))
import bssorder



def candidates(line):
    kind, *groups = re.sub(r'\(([^)]*)\)', lambda m: '(' + m.group(1).replace(' ', '') + ')', line.split('#')[0]).split()
    sets = [g.strip('()').split('|') for g in groups]
    out = []
    for c in sorted(itertools.product(*[range(len(s)) for s in sets]), key=sum):
        words = [w for w in (s[i] for s, i in zip(sets, c)) if w]
        name = words[0] + ''.join(w[0].upper() + w[1:] for w in words[1:])
        out.append((sum(c), bssorder._m.key(name), name))
    return out


def main(path):
    best = {-1: (0, [])}                # last key -> (cost, names)
    for n, line in enumerate(l for l in open(path) if l.strip() and l[0] != '#'):
        new = {}
        for cost, key, name in candidates(line):
            c = min(((v[0], k) for k, v in best.items() if k < key), default=None)
            if c and (key not in new or c[0] + cost < new[key][0]):
                new[key] = (c[0] + cost, best[c[1]][1] + [(key, name)])
        if not new:
            k = min(best)
            sys.exit('stuck at line %d (%s); so far %s' % (n + 1, line.strip(), best[k][1]))
        best = new
    for key, name in min(best.values())[1]:
        print('%5d  %s' % (key, name))


if __name__ == '__main__':
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
