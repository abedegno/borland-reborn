"""Compare each program of Borland C++ 3.0 with the 2.0 (or Turbo C++ 1.01) program of the same purpose.

    ../.venv/bin/python tools/survey.py

For each: its size, the share of its bytes that stand in the older file in runs of 10 or more, and the share
of its instructions that do so in runs of 6 or more with addresses and constants left out. The second says
more: a byte changes when anything before it moves. Neither says how much work is left. Libraries are compared
module by module, without their comment records."""
import os, struct, sys
from concurrent.futures import ProcessPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, 'bc20', 'rtl', 'tools'))
T = os.path.join(ROOT, 'toolchains')
BYTES, INSTRUCTIONS = 10, 6
PROGRAMS = ('.EXE', '.COM', '.DLL', '.OVL', '.BGI', '.SYS')
# programs whose predecessor has another name
BEFORE = {'TPROFW.EXE': ['TPROF.EXE', 'TDW.EXE'], 'IMPLIBW.EXE': ['IMPLIB.EXE'], 'MAKER.EXE': ['MAKE.EXE'], 'TDWINST.EXE': ['TDINST.EXE'],
          'TCW.EXE': ['BC.EXE', 'BCC.EXE'], 'TASMX.EXE': ['TASM.EXE', 'TASMX.EXE']}


def same_bytes(a, b):
    known = {b[i:i + BYTES] for i in range(len(b) - BYTES + 1)}
    found = bytearray(len(a))
    for i in range(len(a) - BYTES + 1):
        run = a[i:i + BYTES]
        if run in known and len(set(run)) > 2: found[i:i + BYTES] = b'\1' * BYTES
    return sum(found) / max(1, len(a))


def instruction_runs(data):
    """{hash of a run: [where]} of the runs that have four different instructions or more"""
    from iced_x86 import Decoder, OpKind
    def shape(i, j):
        k = i.op_kind(j)
        if k == OpKind.REGISTER: return i.op_register(j)
        if k == OpKind.MEMORY: return int(i.memory_base), int(i.memory_index), i.memory_displacement if i.memory_base else 0
        return -1
    header = struct.unpack_from('<H', data, 8)[0] * 16 if data[:2] == b'MZ' else 0
    l = [hash((i.code,) + tuple(shape(i, j) for j in range(i.op_count))) for i in Decoder(16, data[header:], ip=0)]
    runs = {}
    for j in range(len(l) - INSTRUCTIONS + 1):
        w = tuple(l[j:j + INSTRUCTIONS])
        if len(set(w)) >= 4: runs.setdefault(hash(w), []).append(j)
    return runs


def compare(job):
    new, olds = job
    data, best = open(new, 'rb').read(), None
    ours = instruction_runs(data)
    covered = lambda hits: len({j + k for h in hits for j in ours[h] for k in range(INSTRUCTIONS)})
    for old in olds:
        before = open(old, 'rb').read()
        if data == before: return new, len(data), old, 1, 1, True
        share = covered(ours.keys() & instruction_runs(before).keys()) / max(1, covered(ours))
        if not best or share > best[4]: best = new, len(data), old, same_bytes(data, before), share, False
    return best or (new, len(data), None, 0, 0, False)


def files(*parts):
    return [os.path.join(d, f) for d, _, fs in os.walk(os.path.join(T, *parts)) for f in fs]


def libraries():
    import libmatch as lm
    content = lambda d: [(k, bytes(b)) for k, b in lm.records(d) if k != 0x88]
    for f in sorted(os.listdir(os.path.join(T, 'BC30', 'LIB'))):
        old = os.path.join(T, 'BC20', 'LIB', f)
        if not f.endswith('.LIB') or f == 'IMPORT.LIB': continue
        a = dict(lm.rtl.lib_modules(os.path.join(T, 'BC30', 'LIB', f)))
        b = dict(lm.rtl.lib_modules(old)) if os.path.exists(old) else {}
        print('%-14s %4d modules, %3d the same as in 2.0, %3d that 2.0 does not have' % (
            f, len(a), sum(n in b and content(a[n]) == content(b[n]) for n in a), sum(n not in b for n in a)))


def main():
    if not os.path.exists(os.path.join(T, 'BC30', 'BIN', 'BCC.EXE')):
        sys.exit('no toolchains/BC30: run scripts/setup-toolchains.py with --bc30 (docs/SETUP.md)')
    before = {}
    for p in files('BC20') + files('TC101', 'IDE'): before.setdefault(os.path.basename(p).upper(), []).append(p)
    jobs = [(p, [q for n in BEFORE.get(os.path.basename(p), [os.path.basename(p)]) for q in before.get(n, [])])
            for p in sorted(files('BC30')) if p.endswith(PROGRAMS)]
    with ProcessPoolExecutor(8) as pool: rows = list(pool.map(compare, jobs))
    for new, size, old, by, ins, same in sorted(rows, key=lambda r: (-r[4], r[0])):
        print('%-13s %9s  %s' % (os.path.basename(new), format(size, ','), 'the same file' if same else 'new' if not old else
              '%3.0f%% of the bytes, %3.0f%% of the instructions: %s' % (100 * by, 100 * ins, os.path.relpath(old, T))))
    libraries()


if __name__ == '__main__':
    main()
