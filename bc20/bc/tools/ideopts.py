"""Which switches does a source need? The check of files under several sets of them.

    tools/ideopts.py [--home MIRROR] FILE.C ..."""
from ideimage import *
import contextlib, io

SETS = [b + x for b in ('-mm -p -Y', '-mm -p -Y -O') for x in ('', ' -d', ' -Z', ' -d -Z', ' -y', ' -d -y', ' -Z -d -y')] + ['-mm -p -O -d -y'] + ['-mm -p -Y -O -Z -d -y ' + x for x in ('-G', '-r-', '-a', '-1', '-K', '-N')]


def main(a):
    im = load(home=take_home(a)); p = im.program; todo = []
    for f in a:
        t = open(f, encoding='latin1', newline='').read()
        for i, s in enumerate(SETS):
            q = os.path.join(p.work, '%s%02d.C' % (p.config().stem(f)[:5], i)); todo.append((f, s, q))
            open(q, 'w', encoding='latin1', newline='').write(re.sub(r'/\* opts: .*? \*/', '/* opts: %s */' % s, t, count=1))
    p.config().build = os.path.join(p.work, 'obj')
    built = multiseg.build(p.config(), [q for _, _, q in todo])
    for f, s, q in todo:
        o = io.StringIO(); fine = built[p.config().stem(q)][0]
        with contextlib.redirect_stdout(o):
            ok = fine and multiseg.run(q, segments(q), (), True, True, im)
        l = re.findall(r'\w+: \d+ bytes, want .*|PROBLEM .*', o.getvalue())
        print('%-14s %-22s %s' % (os.path.basename(f), s, 'equal' if ok else ' | '.join(l[:2])[:110] if fine else 'does not compile'))


if __name__ == '__main__':
    main(sys.argv[1:])
