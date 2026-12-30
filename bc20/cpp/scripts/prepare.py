"""Generate the inputs the exact link needs that cannot be committed (they are derived from
Borland's CPP.EXE): src/data/*.ASM, CPP.EXE's data segment as assembly, written from your own
verified copy of CPP.EXE by tools/gendata.py.

    python3 scripts/prepare.py [tc101 | tc100]  (from bc20/cpp/, after the toolchains are installed)

With tc101: tc101/data/*.ASM, from Turbo C++ 1.01's CPP.EXE; with tc100: tc100/data, from 1.00's.

gendata.py reads symbols.tsv and the objects of the two sources that define data of their own
(TOKADV.C and PREPROC.C), so those are compiled first."""
import os, subprocess, sys, hashlib
R = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
EXHUME = next(p for p in (os.path.join(R, 'exhume'), os.path.join(R, '..', '..', 'exhume')) if os.path.exists(os.path.join(p, 'tools', 'gate.py')))
VERSION = next((v for v in ('tc101', 'tc100') if v in sys.argv[1:]), 'bc20')
exe = os.path.join(R, 'toolchain', VERSION.upper(), 'BIN', 'CPP.EXE')
want = {'tc100': 'cc42897d13c49f47169b36eb5ff5f4f6e5fbe4ba8055f4a67e98e87a25fb0dbb',
        'tc101': '75c78cdc2b149a1793fe01de317aaf8832e5899643dfde3c6d4d342eb5b2a9d8',
        'bc20': '39879c608c26eea11b984f85bd7c3259b656db908109adbc9ba76383c2960513'}[VERSION]
got = hashlib.sha256(open(exe, 'rb').read()).hexdigest()
if got != want: sys.exit(f'{exe}: SHA-256 {got}, expected {want} (a different CPP.EXE)')
env = dict(os.environ, PYTHONDONTWRITEBYTECODE='1', EXHUME_CONFIG=os.path.join(R, 'exhume.toml' if VERSION == 'bc20' else f'exhume-{VERSION}.toml'))
run = lambda *a: subprocess.run([sys.executable] + list(a), cwd=R, env=env, check=True)
run(os.path.join(EXHUME, 'tools', 'build.py'), 'src/lexer/TOKADV.C', 'src/preproc/PREPROC.C')
run(os.path.join(R, 'tools', 'gendata.py'), *([] if VERSION == 'bc20' else [VERSION]))
print('prepared: %s/*.ASM' % ('src/data' if VERSION == 'bc20' else VERSION + '/data'))
