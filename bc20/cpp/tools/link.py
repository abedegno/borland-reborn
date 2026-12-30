"""Link CPP.EXE exactly from the matched objects and the data sources, then compare.

    python3 tools/link.py [tc101 | tc100] [--map]

tc101 links Turbo C++ 1.01's CPP.EXE: exhume-tc101.toml, tc101/data, its TLINK 3.01; tc100
1.00's: exhume-tc100.toml, tc100/data, its TLINK 3.0.

1. Assembles src/data/*.ASM (tools/gendata.py writes them) with TASM /ml into
   <build>/DATA/STEM.OBJ (DOS run).
2. The link order: src/data/ORDER.ASM first (CPP.EXE's segment order), then every module
   of map/modules.tsv in image order (each one's object from <build>/STEM/STEM.OBJ, built
   by tools/build.py), each data piece of src/data/PIECES.TSV right after the module that
   owns its relocations, and DBSS last.
   One object, HPSHRINK, is linked from a copy whose fixup subrecords tools/fixorder.py
   has put in CPP.EXE's order (tools/fixorder.tsv gives the order and why); nothing else
   in it changes.
3. TLINK 4.0 (BC 2.0) in DOS: `TLINK /c /n [/m /s] @LINK.RSP`: case-sensitive (the
   sources mix pascal upper case and cdecl names), no default libraries (CPP.EXE is
   self-contained: its run-time modules are sources here).
   For tc101 and tc100 the header's SS:SP is then counted from DGROUP (see the code).
4. exediff against the original. Exit status: exediff's (0 = byte-identical).
The EXE is <build>/LINK/out/CPP.EXE, the map (with --map) <build>/LINK/out/CPP.MAP."""
import os, sys, subprocess, shutil, glob
here = os.path.dirname(os.path.abspath(__file__)); R = os.path.abspath(os.path.join(here, '..'))
EXHUME = next((p for p in (os.path.join(R, 'exhume'), os.path.join(R, '..', '..', 'exhume')) if os.path.exists(os.path.join(p, 'tools', 'gate.py'))), os.path.join(R, 'exhume'))   # ./exhume here, ../../exhume in the borland-reborn repo
sys.path.insert(0, os.path.join(EXHUME, 'tools')); sys.path.insert(0, here)
import config
VERSION = next((v for v in ('tc101', 'tc100') if v in sys.argv[1:]), 'bc20')
CONFIG = os.path.join(R, 'exhume.toml' if VERSION == 'bc20' else f'exhume-{VERSION}.toml'); DATA = os.path.join(R, 'src' if VERSION == 'bc20' else VERSION, 'data')
cfg = config.load(CONFIG)
B = cfg.build
want_map = '--map' in sys.argv
DOSRUN = os.path.join(EXHUME, 'tools', 'dosrun.mjs')
BIN = os.path.join(R, 'toolchain', 'BC20', 'BIN')         # TASM
LINKBIN = os.path.join(R, 'toolchain', VERSION.upper(), 'BIN')

def dos(outdir, files, lines, outs, optional=()):
    os.makedirs(outdir, exist_ok=True)
    cmd = ['node', DOSRUN, outdir, '-t', '600']
    for f in files: cmd += ['-f', f]
    for l in lines: cmd += ['-c', l]
    for o in outs: cmd += ['-o', o]
    for o in optional: cmd += ['-O', o]
    r = subprocess.run(cmd, capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr

# 1. data modules
data_dir = os.path.join(B, 'DATA'); shutil.rmtree(data_dir, ignore_errors=True)
asms = sorted(glob.glob(os.path.join(DATA, '*.ASM')))
stage = os.path.join(B, 'DATA.stage'); shutil.rmtree(stage, ignore_errors=True)
rc, out = dos(data_dir, [os.path.join(BIN, 'TASM.EXE')] + [f'{a}={os.path.basename(a)}' for a in asms],
              [f'TASM /ml {os.path.basename(a)} >> TASM.LOG' for a in asms],
              [os.path.splitext(os.path.basename(a))[0] + '.OBJ' for a in asms], ['TASM.LOG'])
log = open(os.path.join(data_dir, 'TASM.LOG'), encoding='latin1').read() if os.path.exists(os.path.join(data_dir, 'TASM.LOG')) else out
if rc or any(l.startswith(('**Error**', '**Fatal**')) for l in log.splitlines()):
    print(log); sys.exit('data modules did not assemble')

# 2. link order
pieces = [l.rstrip('\n').split('\t') for l in open(os.path.join(DATA, 'PIECES.TSV')) if not l.startswith('#')]
after = {}
for n, a in pieces: after.setdefault(a, []).append(os.path.splitext(n)[0])
order = [os.path.join(data_dir, 'ORDER.OBJ')]
# the run-time library modules (image 1076Bh..11FF0h: float helpers to RSCAT) were linked
# after every other module, as a library's are: their relocations come last in CPP.EXE's table
LIB = {'bc20': (0x1076B, 0x11FF0), 'tc101': (0x2F28, 0x47B0), 'tc100': (0x10209, 0x11A90)}[VERSION]
mods = [l.rstrip('\n').split('\t') for l in open(os.path.join(cfg.map, 'modules.tsv')) if not l.startswith('#')]
stem_of = lambda m: os.path.splitext(os.path.basename(m[8]))[0].upper()
libmods = [stem_of(m) for m in mods if LIB[0] <= int(m[2], 16) < LIB[1]]
mods = [m for m in mods if not LIB[0] <= int(m[2], 16) < LIB[1]]
if VERSION == 'tc101':   # CPPMAIN is the first after C0: its relocations follow C0's, though its code (class FCODE) lies after the library's
    mods.insert(1, mods.pop(next(i for i, m in enumerate(mods) if stem_of(m) == 'CPPMAIN')))
if VERSION == 'tc100':   # POOLS was linked before the heap, though its code (class FCODE) lies after the library's
    pools = mods.pop(next(i for i, m in enumerate(mods) if stem_of(m) == 'POOLS'))
    mods.insert(next(i for i, m in enumerate(mods) if stem_of(m) == 'RHCYCLE'), pools)
for m in mods:
    stem = stem_of(m)
    order.append(cfg.obj(stem))
    for p in after.get(stem, []): order.append(os.path.join(data_dir, p + '.OBJ'))
for p in after.get('None', []): order.append(os.path.join(data_dir, p + '.OBJ'))
# The run-time modules are linked last, as objects in image order. (A library would order
# their relocations by library order, which could explain DPRINTF/DVPRINTF, but TLINK then
# leaves out the modules nothing references, and CPP.EXE has them all: see docs/FINDINGS.md.)
for st in libmods: order.append(cfg.obj(st))
order.append(order.pop(order.index(os.path.join(data_dir, 'DBSS.OBJ'))))
missing = [o for o in order if not os.path.exists(o)]
if missing: sys.exit(f'missing objects: {missing[:5]}')
# the one link step besides TLINK: fixup order for the objects of tools/fixorder.tsv
import fixorder as _fixorder
fixdir = os.path.join(B, 'LINK', 'FIX'); shutil.rmtree(fixdir, ignore_errors=True); os.makedirs(fixdir)
for stem, want in _fixorder.load_table().items():
    src = cfg.obj(stem); dst = os.path.join(fixdir, os.path.basename(src))
    try: data = _fixorder.reorder(open(src, 'rb').read(), want)
    except ValueError as e: sys.exit(f'fixorder: {stem}: {e}')
    open(dst, 'wb').write(data); order[order.index(src)] = dst
names = [os.path.basename(o) for o in order]
assert len(set(names)) == len(names), 'object names must be unique'

# 3. TLINK
outdir = os.path.join(B, 'LINK', 'out'); shutil.rmtree(outdir, ignore_errors=True)
rsp = os.path.join(B, 'LINK', 'LINK.RSP'); os.makedirs(os.path.dirname(rsp), exist_ok=True)
with open(rsp, 'w', newline='\r\n') as f:
    f.write(' +\n'.join(names) + '\n')
    f.write('CPP.EXE\n' + ('CPP.MAP\n' if want_map else 'NUL\n') + '\n')
opts = '/c /n' + (' /m /s' if want_map else ' /x')
rc, out = dos(outdir, [os.path.join(LINKBIN, 'TLINK.EXE'), f'{rsp}=LINK.RSP'] + [f'{o}={n}' for o, n in zip(order, names)],
              [f'TLINK {opts} @LINK.RSP > TLINK.LOG'], ['TLINK.LOG'], ['CPP.EXE', 'CPP.MAP'])
print(open(os.path.join(outdir, 'TLINK.LOG'), encoding='latin1').read().strip())
exe = os.path.join(outdir, 'CPP.EXE')
if not os.path.exists(exe): sys.exit('no EXE')
if VERSION != 'bc20':
    # The header's SS:SP. TLINK (3.0, 3.01 and 4.0 were tried, with the stack in and out of DGROUP
    # and with DOSSEG) always writes the paragraph of the stack segment, in 1.01 1915:1800. CPP.EXE
    # and TCC.EXE of Turbo C++ 1.0 and 1.01 have the same address counted from DGROUP,
    # 11E1:8B40 in 1.01 and 11BE:8A40 in 1.00, and the release's other programs do not. So Borland wrote these two words
    # after the link. C0 loads the same values itself, so nothing depends on them.
    import struct
    e = bytearray(open(exe, 'rb').read()); ss, sp = struct.unpack_from('<HH', e, 14)
    struct.pack_into('<HH', e, 14, cfg.dgroup_para, ((ss - cfg.dgroup_para) << 4) + sp)
    open(exe, 'wb').write(e)
# 4. compare
r = subprocess.run([sys.executable, os.path.join(EXHUME, 'tools', 'exediff.py'), exe, '--config', CONFIG])
sys.exit(r.returncode)
