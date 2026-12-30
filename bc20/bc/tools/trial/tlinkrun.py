"""The order module and the run of TLINK for link.py."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from orig import *; from filler import *; from omfw import *; import dos
from paths import HOME, TABLES; WORK = os.path.join(HOME, 'work'); OUT = os.path.join(HOME, 'out')
TC = os.path.join(ROOT, 'toolchains')
PROGRAM, MAP = ('TC.EXE', 'TES.MAP') if TC101 else ('BCX.TMP', 'TE.MAP') if BCX else ('BC.EXE', 'G:\\BC.MAP')      # TLINK writes the name into the program, and the beginning of the map's behind it


def order_objects(B, names=(), first=()):
    """two modules that declare every segment in the order of TLINK's table: the resident ones and DGROUP's, and the overlays"""
    o = Obj('ORDER'); d = {}
    for i in list(range(0, STUBS + 1)) + list(PARTS):
        n, c, a, k = segment_of(B, i); d[i] = o.segment(n, c, a, k)
    o.segment('_BSSEND', 'BSSEND', 2); d['END'] = len(o.segs); d['STACK'] = o.segment('_STACK', 'STACK', 3, 5, B.stack_size)
    o.group('DGROUP', [*(d[r] for r in PARTS), d['END'], d['STACK']]); o.group('_OVRGROUP_', [d[i] for i in B.manager])
    o.segment('LINKER_VARIABLES', '__GHOST__', 3, 2, 0)            # its place; TLDATA.ASM has the variables
    for n in ('__SEGTABLE__', '__SEGTABEND__', '__EXENAME__', '__EXEDATE__'): o.extern(n)
    for n in first: o.public(n, d['BSS'], 0, 1)             # names for the beginning of _BSS
    for n, off in names: o.public(n, *((d['STACK'], off - B.stack) if off >= B.stack else (d['END'], off - B.bss_end)), 1)
    o.start(1, 0)
    return o.write()


DAY = (0xC6, 0x07, 0x18, 0x09) if TC101 else (0xC7, 0x07, 0x1F, 0x01)               # 24 September 1990; 31 January 1991
SETDATE = bytes([0xB4, 0x2B, 0xB9, *DAY[:2], 0xBA, *DAY[2:], 0xCD, 0x21, 0xB8, 0, 0x4C, 0xCD, 0x21])


def listed(order, overlaid):
    """the list of objects with /oCODE before the first of a row of overlaid modules and /o- behind them: so the class stays the compiler's"""
    out, on = [], False
    for n in order:
        if (n in overlaid) != on: on = not on; n = ('/oCODE ' if on else '/o- ') + n
        out.append(n)
    return out


def link(files, order, overlaid=(), version=os.environ.get('TRIAL_TLINK', 'TC101' if TC101 else 'BC20'), options='/c /m /s'):
    if len(order) % 256 == 0: raise SystemExit('one more object: TLINK counts them in a byte')
    p = os.path.join(WORK, 'LINK.RSP')
    open(p, 'w', newline='').write((options + ' ' + ' +\n'.join(listed(order, overlaid)) + '\n' + (PROGRAM + '\n' + MAP).lower() * BCX + (PROGRAM + '\n' + MAP) * (not BCX) + '\n\n').replace('\n', '\r\n'))
    files['LINK.RSP'] = p; files['TLINK.EXE'] = os.path.join(TC, version, 'BIN', 'TLINK.EXE')
    done, t = dos.run(OUT, files, ['SETDATE', 'TLINK @LINK.RSP > TLINK.LOG'], [PROGRAM, MAP.split('\\')[-1], 'TLINK.LOG'])
    print('done' if done else 'NOT finished', '%.0f seconds' % t); print(open(os.path.join(OUT, 'TLINK.LOG')).read()[:2500] if os.path.exists(os.path.join(OUT, 'TLINK.LOG')) else 'no log')

