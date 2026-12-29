"""TDINST.EXE and TFINST.EXE for the tools of ../td: the same Image, for programs without overlays.

Such a program has no table of its segments. They are found from the relocations: each paragraph that a far call or a far
pointer names is the frame of a segment, and the segment begins in the 16 bytes after it, behind the last return of the
one before. Everything else is image.Image of ../td/tools, which this file extends when it is imported:

PlainImage(path)   has the same members; .segs has the code segments, then the far data segment, DGROUP and the stack
image.PROGRAMS     gets `tdinst` and `tfinst`; image.Image(program) gives a PlainImage for these two"""
import bisect, re, collections, hashlib, os, struct, sys

H = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path[:0] = [p for p in (os.path.join(H, '..', 'td', 'tools'),) if p not in sys.path]
import image
from image import Seg

IDE = os.path.dirname(image.TD)
KEYS = ('tdinst', 'tfinst')


class Program(image.Program):
    """like image.Program; its files are compiled with INSTALLER defined, and for TFINST.EXE also PROFILER. These programs have
    no overlays: -Y- and -k- take back the -Y that the shared sources name. They were compiled with line numbers, -y (or -v): it
    keeps equal statements of two branches apart, and FILENAME.C and others match only so. DOS.H is the one of Turbo C++ 1.00, with which
    inportb and outportb are calls"""
    def config(self):
        if self._cfg is None:
            sys.path.append(os.path.join(H, '..', '..', 'exhume', 'tools'))
            import config
            c = self._cfg = config.load(self.path('exhume.toml'))
            for d in (os.path.join(H, 'src', 'include'), os.path.join(H, 'build', 'shared', 'include'), os.path.join(image.R, 'src', 'include')):
                if os.path.isdir(d) and d not in map(os.path.abspath, c.includes):
                    c.includes.append(os.path.abspath(d))
            c.stage.append(os.path.join(image.TOOLCHAINS, 'TC100', 'INCLUDE', 'DOS.H'))
            for d in (os.path.join(H, 'build', 'shared'), os.path.join(image.R, 'src')):         # WINDOWS.C includes it
                if os.path.exists(os.path.join(d, 'WINFRAME.C')):
                    c.stage.append(os.path.join(d, 'WINFRAME.C')); break
            names = ['INSTALLER'] + ['PROFILER'] * (self.define == 'PROFILER')
            cc, asm = c.profile['c'], c.profile['asm']
            cc['command'] = cc['command'].replace('{opts}', '{opts} -Y- -k- -y' + ''.join(' -D' + n for n in names))
            asm['command'] = asm['command'].replace('{opts}', '{opts}' + ''.join(' /d' + n for n in names))
            # a shared source with other switches in the installers has them in a line of its own: /* installer: -mm ... */
            given = c.directives

            def directives(src, given=given):
                target, opts = given(src)
                m = re.search(r'/\*\s*installer:\s*([^*]+?)\s*\*/', open(src, encoding='latin1').read(1000))
                return target, m.group(1) if m else opts
            c.directives = directives
        return self._cfg


image.PROGRAMS.update({
    'tdinst': Program('tdinst', 'TDINST.EXE', os.path.join(IDE, 'TDINST.EXE'),
                      '2efa19d3986d66db0e8fbca83f8b9cd342bfdb1eed3b1565101bfbc23d32bebf', H, 'tdinst', 'INSTALLER'),
    'tfinst': Program('tfinst', 'TFINST.EXE', os.path.join(IDE, 'TFINST.EXE'),
                      'c239276a943620716dbf8d06f6eafcf2d587caa50c81f7a48c85a1a4be062b42', os.path.abspath(os.path.join(H, '..', 'tfinst')), 'tfinst', 'PROFILER')})


# modules that nothing calls, so that no relocation names their paragraph: where they begin, found when the source of the module
# before was too short
HIDDEN = {'tdinst': [0x1008 * 16 + 0xD8], 'tfinst': [0xFD3 * 16 + 0xDE]}


def after_return(d, at):
    """does the byte at AT follow a return?"""
    return d[at - 1] in (0xCB, 0xC3) or d[at - 3] in (0xCA, 0xC2) and d[at - 1] == 0


def padding(d, end):
    """the end of a segment without the zeros that only align the next one"""
    e = end
    while end - e < 15 and not d[e - 1]:
        e -= 1
    return next((x for x in (e, e + 1) if x <= end and after_return(d, x)), end)


class PlainImage(image.Image):
    def __init__(self, path):
        program = path if isinstance(path, image.Program) else None
        path = program.exe if program else path
        self.program = program or next((p for p in image.PROGRAMS.values() if p.exe == path), None)
        d = self.d = open(path, 'rb').read()
        last, pages, nrel, hp = struct.unpack_from('<4H', d, 2)
        self.hdr = hdr = hp * 16
        self.end = end = (pages - 1) * 512 + last if last else pages * 512
        self.ovr = self.segtab = None
        ss = struct.unpack_from('<H', d, 0x0E)[0]
        rt = struct.unpack_from('<H', d, 0x18)[0]
        self.rel = sorted(hdr + s * 16 + o for o, s in (struct.unpack_from('<2H', d, rt + 4 * i) for i in range(nrel)))
        word = lambda p: struct.unpack_from('<H', d, p)[0]
        named = {word(p) for p in self.rel}
        banner = d.find(b' - Copyright 1989 Borland Intl.')
        dg = max(p for p in named if hdr + p * 16 <= banner)
        far = collections.defaultdict(set)              # the offsets that far calls name in each paragraph
        for p in self.rel:
            if d[p - 3] in (0x9A, 0xEA):
                far[word(p)].add(word(p - 2))
        code = sorted(far)                              # a paragraph without a far call has data
        starts = []
        for p in code:
            at = hdr + p * 16
            k = 0
            if p and not (after_return(d, at) and min(far[p]) == 0):
                k = next((k for k in range(16) if after_return(d, at + k)), min(min(far[p]), 15))      # or behind a jump table
            if k > min(far[p]):
                k = 0
            while p and not d[at + k]:                  # a zero before a segment that begins at an even address
                k += 1
            starts.append(at + k)
        for at in HIDDEN.get(self.program.key if self.program else '', ()):
            k = bisect.bisect_left(starts, hdr + at); starts.insert(k, hdr + at); code.insert(k, at >> 4)
        data = sorted(p for p in named if p not in far)
        self.segs = []
        stops = [padding(d, e) for e in starts[1:] + [hdr + min(data) * 16]]
        for i, (p, a, b) in enumerate(zip(code, starts, stops), 1):
            o = hdr + p * 16
            x, y = bisect.bisect_left(self.rel, a), bisect.bisect_left(self.rel, b)
            self.segs.append(Seg(i, p, a - o, b - o, 1, a, d[a:b], {}, [r - o for r in self.rel[x:y]]))
        for p, q in zip(data, data[1:] + [(end - hdr + 15) // 16]):
            a, b = hdr + p * 16, min(hdr + q * 16, end)
            self.segs.append(Seg(len(self.segs) + 1, p, 0, b - a, 0, a, d[a:b], {}, []))
        self.segs.append(Seg(len(self.segs) + 1, ss, 0, 0x80, 4, end, b'', {}, []))
        self.segs.insert(0, Seg(0, 0, 0, 0, 0, hdr, b'', {}, []))        # so that the index is the place in the list
        self.bypara = collections.defaultdict(list)
        for s in self.segs:
            if s.end > s.start:
                self.bypara[s.para].append(s)
        self.dgroup = next(s for s in self.segs if s.para == dg and not s.flags & 1)
        self._names, self._funcs = {}, None


_Image = image.Image


def Image(path=image.TD):
    """image.Image, or a PlainImage for the two installers"""
    exe = path.exe if isinstance(path, image.Program) else path
    return PlainImage(path) if os.path.basename(exe)[:6].upper() in ('TDINST', 'TFINST') else _Image(path)


if __name__ == '__main__':
    for key in KEYS:
        im = PlainImage(image.PROGRAMS[key]); print(key, hashlib.sha256(im.d).hexdigest())
        for s in im.segs:
            print(im.name(s.index), '%04X:%04X' % (s.para, s.start), s.end - s.start, s.flags, len(im.functions(s)) if s.flags & 1 else '', s.code[:8].hex())
