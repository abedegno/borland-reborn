"""Build TDINST.EXE and TFINST.EXE from their sources and compare the whole files with Borland's.

    ../../.venv/bin/python tools/linkinst.py [tdinst|tfinst] [--objects] [-v] [--control]

The compiler, the start-up module and the library are those of ../td/tools/link.py, which this file uses. The modules of the library that differ
from it are taken as map/library.tsv says. TLINK 3.0 links the objects in the order of ORDER: that is the order of the code segments, and two files
that have only data are put in by the place of these. --objects links the objects of the last run again, -v lists each byte that differs, --control
changes a letter in one object, which must be found. Exit status 0 when the files are identical."""
import os, re, shutil, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import plain, image, checkinst
import link as td_link, seg001, setup
import library as lib
image.Image = plain.Image          # for differences() of link.py

ORDER = {'tdinst': '''
C0M RECTS BEEP CONFFILE COLOURS INSTEXE INSTMAIN INSTMENU INSTTEXT INSTMSG CURSTATE ARRAY DIALOG PAIRS2 LISTPANE FILENAME HINTLINE SCREENS BLIT
STARTUP KEYS INSTCONF LIST MENUS MOUSE MEMORY MINMAX ASKTEXT DRAG MESSAGE QUESTION OLDLIST STRINGS CLOCK SCRNINIT VIDEO ADAPTER IDADAPT COVERED
WINDOWS TOOLS FARMEM VECTORS CURSOR NEARHEAP
'''.split(), 'tfinst': '''
C0M RECTS BEEP INSTMSG INSTEXE COLOURS INSTMENU INSTMAIN INSTTEXT VECTORS CONFFILE CURSTATE STARTUP ARRAY PAIRS2 DIALOG LISTPANE FILENAME HINTLINE
SCREENS BLIT KEYS INSTCONF LIST MENUS MEMORY MOUSE MINMAX ASKTEXT DRAG MESSAGE QUESTION OLDLIST STRINGS CLOCK COVERED WINDOWS TOOLS FARMEM VIDEO
SCRNINIT ADAPTER CURSOR IDADAPT NEARHEAP
'''.split()}


def library(k, objects):
    """the library's modules in M, the changed ones too, and TLIB's list of them"""
    m = os.path.join(k.build, 'M'); os.makedirs(m)
    old = lambda l: {os.path.splitext(n)[0].upper(): bytes(raw) for n, _, _, _, raw in seg001.libscan.modules(l)}
    ours, tc100 = old(os.path.join(td_link.R, 'build', 'lib', 'lib', 'CM.LIB')), old(os.path.join(image.TOOLCHAINS, 'TC100', 'LIB', 'CM.LIB'))
    rows = [l.rstrip('\n').split('\t') for l in open(k.program.path('map', 'library.tsv')) if l[0] != '#']
    ours.update({n: tc100[n] for _, _, n, equal in rows if equal == 'TC100'})
    ours['EXEC'] = open(objects['EXEC'], 'rb').read()            # an older one than any released
    for n, raw in ours.items():
        open(os.path.join(m, n + '.OBJ'), 'wb').write(raw)
    td_link.write(os.path.join(k.build, 'LIB.RSP'), ' &\n'.join('+M\\' + n + '.OBJ' for n in ours) + '\n')


def compiled(k, keep):
    from build import build
    cfg = k.program.config(); cfg.build = k.obj
    src = [checkinst.place(f + e) for f in k.order for e in ('.C', '.ASM') if checkinst.place(f + e)] + [os.path.join(td_link.R, 'src', 'EXEC.ASM')]
    if not keep:
        done = build(cfg, src)
        bad = [m for s in done if not done[s][0] for m in [s] + done[s][1]]
        if bad:
            sys.exit('\n'.join(bad))
    return {cfg.stem(s): cfg.obj(cfg.stem(s)) for s in src}


def link(k, objects):
    args = []
    add = lambda path, name=None: args.extend(['-f', path + ('=' + name if name else '')])
    for tc, f in (('BC20', 'TASM.EXE'), ('BC20', 'TLIB.EXE'), ('TC100', 'TLINK.EXE')):
        add(lib.tool(tc, f))
    add(os.path.join(lib.TC, 'TC101', 'STARTUP', 'RULES.ASI'))
    for f in ('C0.ASM', 'LIB.RSP', 'LINK.RSP', 'M'):
        add(os.path.join(k.build, f), f)
    for f in k.order:
        if f in objects:
            add(objects[f], f + '.OBJ')
    add(os.path.join(td_link.R, 'build', 'lib', 'near', 'NEARHEAP.OBJ'))
    td_link.write(os.path.join(k.build, 'LINK.RSP'), '/m/s/c ' + ' +\n'.join(k.order) + '\n%s\n%s.MAP\nCMLIB.LIB\n' % (k.exe, k.name))
    for c in ('TASM /D__MEDIUM__ /MX /T C0,C0M', 'TLIB CMLIB.LIB /C @LIB.RSP > TLIB.LOG', 'TLINK @LINK.RSP'):
        args += ['-c', c]
    r = subprocess.run(['node', os.path.join(td_link.R, '..', '..', 'exhume', 'tools', 'dosrun.mjs'), k.out, '-t', '300', *args,
                        '-O', 'TLIB.LOG', '-O', k.name + '.MAP', '-O', k.exe], capture_output=True, text=True)
    log = os.path.join(k.out, 'RUN.LOG'); log = open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr
    said = [l for l in log.splitlines() if re.search(r'Error|Fatal|Warning|Undefined', l) and 'messages:' not in l]
    if r.returncode or said or not os.path.exists(os.path.join(k.out, k.exe)):
        sys.exit('\n'.join(said) or log)


def run(key, a):
    k = td_link.Link(key, ORDER[key], None, td_link.STARTUP, (), set(), None); keep = '--objects' in a
    if not keep:
        shutil.rmtree(k.build, ignore_errors=True)
    shutil.rmtree(os.path.join(k.build, 'M'), ignore_errors=True); shutil.rmtree(k.out, ignore_errors=True); os.makedirs(k.out)
    objects = compiled(k, keep)
    if '--control' in a:
        raw = open(objects['INSTTEXT'], 'rb').read(); i = raw.index(b'Installation'); bad = os.path.join(k.build, 'INSTTEXT.OBJ')
        open(bad, 'wb').write(raw[:i] + b'J' + raw[i + 1:]); objects['INSTTEXT'] = bad         # the check sum of the record is not looked at by TLINK 3.0
    td_link.write(os.path.join(k.build, 'C0.ASM'), td_link.startup(k))
    library(k, objects); link(k, objects)
    n = td_link.differences(k, '-v' in a)
    if '--control' in a:
        print('the control was ' + ('found' if n == 1 else 'NOT found')); return n != 1
    return n != 0


def main(a):
    if set(a) - {*plain.KEYS, '--objects', '-v', '--control'}:
        sys.exit(__doc__)
    if not os.path.isdir(os.path.join(td_link.R, 'build', 'toolchain')) or not os.path.exists(os.path.join(td_link.R, 'build', 'lib', 'lib', 'CM.LIB')):
        setup.main()
    return int(any([run(k, a) for k in plain.KEYS if k in a or not set(a) & set(plain.KEYS)]))


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
