"""Generate the inputs the exact link needs that cannot be committed (they are derived from
Borland's CPP.EXE): src/data/*.ASM, CPP.EXE's data segment as assembly, written from your own
verified copy of CPP.EXE by tools/gendata.py.

    python3 scripts/prepare.py [tc101]  (from bc20/cpp/, after the toolchains are installed)

With tc101: tc101/data/*.ASM, from Turbo C++ 1.01's CPP.EXE.

gendata.py reads symbols.tsv and the objects of the two sources that define data of their own
(TOKADV.C and PREPROC.C), so those are compiled first."""
import os, subprocess, sys, hashlib
R = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
EXHUME = next(p for p in (os.path.join(R, 'exhume'), os.path.join(R, '..', '..', 'exhume')) if os.path.exists(os.path.join(p, 'tools', 'gate.py')))
TC101 = 'tc101' in sys.argv[1:]
exe = os.path.join(R, 'toolchain', 'TC101' if TC101 else 'BC20', 'BIN', 'CPP.EXE')
want = ('75c78cdc2b149a1793fe01de317aaf8832e5899643dfde3c6d4d342eb5b2a9d8' if TC101 else
        '39879c608c26eea11b984f85bd7c3259b656db908109adbc9ba76383c2960513')
got = hashlib.sha256(open(exe, 'rb').read()).hexdigest()
if got != want: sys.exit(f'{exe}: SHA-256 {got}, expected {want} (a different CPP.EXE)')
env = dict(os.environ, PYTHONDONTWRITEBYTECODE='1', EXHUME_CONFIG=os.path.join(R, 'exhume-tc101.toml' if TC101 else 'exhume.toml'))
run = lambda *a: subprocess.run([sys.executable] + list(a), cwd=R, env=env, check=True)
run(os.path.join(EXHUME, 'tools', 'build.py'), 'src/lexer/TOKADV.C', 'src/preproc/PREPROC.C')
run(os.path.join(R, 'tools', 'gendata.py'), *(['tc101'] if TC101 else []))
print('prepared: %s/*.ASM' % ('tc101/data' if TC101 else 'src/data'))
