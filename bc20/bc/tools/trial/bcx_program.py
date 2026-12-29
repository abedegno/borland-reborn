"""BCX.OVY for the trial link: the DOS program behind it (bcx/tools/dosform.py) with the names of bcx's tables.

    load(sources)       the image; SOURCES: a copy of bc/src
    names(B)            fill the tables of names of an Original
    to_ovy(exe, out)    a linked program in BCX.OVY's format"""
import os, sys
import ideimage
from ideimage import ROOT
HOME = os.path.join(ROOT, 'bc20', 'bcx')
sys.path.insert(1, os.path.join(HOME, 'tools'))
import ovyimage, ovycheck, dosform
from paths import HOME as WORK
to_ovy = dosform.to_ovy


def tables():
    """the directory of symbols.tsv for the IDE's names; tables.txt names another one than bcx's own for a trial"""
    p = os.path.join(WORK, 'tables.txt')
    return open(p).read().strip() if os.path.exists(p) else HOME


def load(sources):
    o = ovyimage.load_ovy(); exe = os.path.join(WORK, 'BCXDOS.EXE'); d = dosform.to_dos(o)
    open(exe, 'wb').write(d)
    im = ideimage.image.Image(exe); im.ovy = o; im.program = ovycheck.Bcx(sources, tables())
    return im


def table(B):
    """the compiler's names as bc/symbols.tsv has BC.EXE's: {name: [DS:OFFSET or PARAGRAPH:OFFSET]}"""
    return {n: ['DS:%04X' % k[1] if k[0] == 'DS' else '%04X:%04X' % (B.im.segs[k[0]].para, k[1])] for n, k in B.names.items()}


def names(B):
    im = B.im; o = im.ovy
    for table in ('symbols.tsv', 'compiler-symbols.tsv'):
        for r in ovyimage.rows(os.path.join(tables() if table == 'symbols.tsv' else HOME, table)):
            place, off = r[1].split(':'); off = int(off, 16)
            if place == 'DS': k = 'DS', off
            elif place[:3] in ('seg', 'ovr'): k = int(place[3:]), off
            else:
                l = [s for s in o.bypara.get(int(place, 16), []) if s.flags & 2 or s.start <= off < s.end]
                if not l: print('%s: no segment at %s' % (r[0], r[1])); continue
                k = l[0].index, off
                if k[0] == o.dgroup.index: k = 'DS', off           # data of which a source takes the segment too
                if off in l[0].stubs and off not in l[0].stubs.values(): k = l[0].index, l[0].stubs[off]
            if r[0] in B.names and B.names[r[0]] != k: B.double[r[0]] = B.names[r[0]], k; continue
            if r[0] not in B.names: B.names[r[0]] = k; (B.data_names[off] if k[0] == 'DS' else B.code_names[k]).append(r[0])
