"""Compile the sources of BC.EXE with -DBCX and require that their segments equal BCX.OVY's: code, every address, _DATA, the order of the stubs.

    ../../.venv/bin/python tools/ovycheck.py [--src DIR] [--tables DIR] [-u] [-q] [-n] [-d OFFSET|all] [FILE ...]

It is ../bc/tools/idecheck.py with BCX.OVY as the original; that file explains the switches and the lines at the top of a source. DIR is ../bc/src
unless --src names a copy. A source names its segment by BC.EXE's number, and segments.tsv says which one of BCX.OVY that is; messages use BC.EXE's
numbers too. Where the places differ, a source has `/* bcx part: */` or `; /* bcx place: */` besides `part:` and `place:`.
The tables are this directory's: symbols.tsv, dgroup.tsv, matched.txt. They hold only what equal sources have proved.
--tables names a directory with other copies of the three, for a trial."""
from ovyimage import *
import ideimage, glob
import idecheck

SEGMENTS = {r[0]: r[1] for r in rows(os.path.join(BCX, 'segments.tsv')) if r[0] != '-'}


NOTHING, NO_PAIR = 2, set()         # an empty segment, in place of one that BCX.OVY does not have; and the names of those


class Named(OvyImage):
    """BCX.OVY whose segments have the numbers of BC.EXE in their names"""
    def __init__(self, path=OVY):
        self._to = {int(a[3:]): int(b[3:]) for a, b in SEGMENTS.items()}
        # the empty segments, of modules with nothing but data, are not in the table: they follow their neighbour in both programs
        taken, before = set(self._to.values()), 0
        for i in range(1, 119):
            if abs(self._to.get(i, i) - i) > 4:                 # a segment that has moved elsewhere
                continue
            if i not in self._to and before + 1 not in taken:
                self._to[i] = before + 1
            before = self._to.get(i, before)
        self._from = {b: a for a, b in self._to.items()}
        super().__init__(path)

    def name(self, i):
        return super().name(i)[:3] + '%03d' % self._from[i] if i in self._from else 'new%03d' % i

    def index(self, name):
        if name[:3] == 'new':
            return int(name[3:6])
        i = super().index(name)
        if i not in self._to:
            NO_PAIR.add(name); return NOTHING
        return self._to[i]


def own_places(path):
    """{segment: (name, offset)} of the lines "bcx place:" in an assembler source"""
    return dict((n, (s, int(o, 16))) for n, s, o in re.findall(r'/\* bcx place: (\w+) (\w+):(\w+) \*/', open(path, encoding='latin1').read(4000)))


class Bcx(ideimage.Ide):
    TABLES = {'ide-symbols.tsv': 'symbols.tsv', 'ide-dgroup.tsv': 'dgroup.tsv', 'ide-matched.txt': 'matched.txt'}

    def __init__(self, src, tables=BCX):
        self.source, self.tables = os.path.abspath(src), os.path.abspath(tables)
        super().__init__(BCX)
        self.key, self.title, self.exe, self.define = 'bcx', 'BCX.OVY', OVY, 'BCX'

    def path(self, *names):
        if names[0] in self.TABLES:
            return os.path.join(self.tables, self.TABLES[names[0]])
        if names[0] == 'src':
            return os.path.join(self.source, *names[1:])
        return super().path(*names)

    def config(self):
        if self._cfg is None:
            c = super().config()
            c.build = os.path.join(BCX, 'build', 'obj')
            cc, asm = c.profile['c'], c.profile['asm']
            cc['command'] = cc['command'].replace('{opts}', '{opts} -DBCX')
            asm['command'] = asm['command'].replace('{opts}', '{opts} /dBCX')
            c.profile.setdefault('log', {})['fatal'] = r'^\*?(Error|Fatal)'       # not a warning that names a function with Error in it
            for x in c.compilers.values():
                x['c_command'] = x['c_command'].replace('{opts}', '{opts} -DBCX')
        return self._cfg

    def compiler_names(self):
        return {}


def distance(at):
    """how much further an address of BC.EXE's DGROUP is in BCX.OVY: from the nearest one that is known"""
    t = [(int(r[0], 16), int(r[1], 16), int(r[2])) for r in rows(os.path.join(BCX, 'dgroup-map.tsv'))]
    return min(t, key=lambda r: max(r[0] - at, at - r[1], 0))[2]


def main(a):
    src = os.path.join(BC, 'src')
    if '--src' in a:
        i = a.index('--src'); src = a[i + 1]; del a[i:i + 2]
    tables = BCX
    if '--tables' in a:
        i = a.index('--tables'); tables = a[i + 1]; del a[i:i + 2]
    program = Bcx(src, tables)

    def opened(path=None, home=None):
        im = Named(); im.program = program; program.image = im
        program.table(); im.symbols(program.path('symbols.tsv'))
        return im
    idecheck.load = opened
    import ideasm
    bc, read = ideimage.load(), ideasm.notes

    def notes(path, includes=()):
        """the places in an assembler source, for BCX.OVY"""
        place, opts, absolute = read(path, includes); im = program.image
        own = own_places(path)
        place.update({n: v for n, v in own.items() if n not in place})     # a segment that BC.EXE does not have
        for n, (s, at) in place.items():
            if n in own:
                place[n] = own[n]
            elif s == 'DS':
                place[n] = (s, at + distance(at))
            else:                                               # a resident segment does not begin at the same place in its paragraph
                place[n] = (s, at + im.segs[im.index(s)].start - bc.segs[bc.index(s)].start)
        return place, opts, absolute
    ideasm.notes = notes
    compare = ideasm.compare

    def compared(*args, **more):
        try:
            bad, new, said = compare(*args, **more)
            # the file has no list of relocations for the resident code and the data, and OvyImage's is a guess. The selectors have been compared
            for i, line in enumerate(said):
                m = re.match(r'(\S+ +(\w+):\w+ +\d+ bytes  )the relocations DIFFER', line)
                if m and not program.image.segs[program.image.index(m[2])].flags & 2:
                    said[i] = m[1] + 'equal'; bad -= 1
            return bad, new, said
        except struct.error as e:                               # the module reaches beyond the original's segment
            return 1, {}, ['    the module is longer than the segment: %s' % e]
    ideasm.compare = compared
    status = idecheck.main(a)
    if NO_PAIR:
        print('segments that BCX.OVY does not have (segments.tsv):', ' '.join(sorted(NO_PAIR)))
    return status


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
