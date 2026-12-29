"""Draw with Borland's drivers and with builds of ours that have pads in them, and compare the pictures.

    python3 tools/padtest.py [--only DRIVER ...] [--keep]

Needs DOSBox-X (`dosbox-x` on the PATH, or EXHUME_DOSBOX_X naming the binary) and what tools/build.py needs.
Work files go to build/padtest/.

A byte-identical build does not show an address that is written as a number. A pad moves everything behind it,
so such an address then points to something else. The builds:

  borland  toolchains/BC20/BGI, the reference
  odd      3 bytes behind the function table and at the start of each other module
  para     16 bytes there
  big      21 bytes there
  spread   1 byte behind every RET, RETF and JMP that ends a procedure
  wrong    no pad, but one wrong byte in the fill pattern LTSLASH_FILL: this one must differ

tests/PICTURES.C, compiled with Borland C++ 2.0, draws the same pictures with each. Compared are the screen's
memory after every picture (all four planes of the EGA and VGA), the calls of the video BIOS, and what the
driver's functions return. Its lines with "note:" are printed: they answer questions about the drivers.

What the emulated machine has not:

  ATT, PC3270   the ATT's 640 x 400 and the 3270 PC's mode. In their place comes a Hercules card's memory. So
                the bytes they write are compared, but nothing shows them and their modes are not tried.
  IBM8514       the adapter. PICTURES plays IBM's adapter interface and writes down the calls."""
import argparse, os, re, shutil, subprocess, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build

R, TC = build.R, build.TC
WORK = os.path.join(R, 'build', 'padtest')
RET = re.compile(r'\t(ret|retf|jmp)\b')

# the machine, and runs: driver file, PICTURES' name for the run, initgraph's driver and mode, more arguments
RUNS = [
    ('vgaonly', [('CGA', 'CGA0', 2, 0, ''), ('CGA', 'CGA1', 2, 1, ''), ('CGA', 'CGA2', 2, 2, ''),
                 ('CGA', 'CGA3', 2, 3, ''), ('CGA', 'CGA4', 2, 4, ''), ('CGA', 'CGA5', 2, 5, ''),
                 ('ATT', 'ATT0', 8, 0, ''),
                 ('EGAVGA', 'EGA0', 3, 0, ''), ('EGAVGA', 'EGA1', 3, 1, ''), ('EGAVGA', 'EGA64', 4, 1, ''),
                 ('EGAVGA', 'VGA0', 9, 0, ''), ('EGAVGA', 'VGA1', 9, 1, ''), ('EGAVGA', 'VGA2', 9, 2, ''),
                 ('IBM8514', 'IBM0', 6, 0, ''), ('IBM8514', 'IBM1', 6, 1, ''), ('IBM8514', 'NONE', 6, 0, 'none')]),
    ('hercules', [('HERC', 'HERC', 7, 0, ''), ('ATT', 'ATT5', 8, 5, ''), ('PC3270', 'PC3270', 10, 0, '')]),
]

CONF = """[dosbox]
machine=%s
[sdl]
output=surface
[cpu]
core=dynamic
cycles=max
[mixer]
nosound=true
[dos]
lfn=false
hard drive data rate limit=0
"""


def pad_modules(name, n):
    """the lines `db n dup (0)` in the source of driver `name`, by file"""
    def change(file, text):
        first = build.DRIVERS[name][1][1] + '.ASM'
        pad = f'\tdb\t{n} dup (0)\t\t; padtest\n'
        if file == first:                   # the image must start with DriverEntry and the function table
            i = text.index('\n', text.rindex('offset unsupported')) + 1
        elif file == 'HEADER.ASM' or not file.endswith('.ASM'):
            return text
        else:
            i = text.index('\n', re.search(r'^CODE\tsegment', text, re.M).start()) + 1
        return text[:i] + pad + text[i:]
    return change


def spread(file, text):
    if file == 'HEADER.ASM':
        return text
    lines = text.split('\n')
    out = []
    for i, line in enumerate(lines):
        out.append(line)
        if RET.match(line) and i + 1 < len(lines) and lines[i + 1] == '':
            out.append('\tdb\t0\t\t\t; padtest')
    return '\n'.join(out)


def wrong(file, text):
    if file != 'PATTERNS.ASM':
        return text
    # the first byte of the line that has the pattern after LINE_FILL
    new = re.sub(r'(db\t0?)1(, 2, 4, 8, 10h)', r'\g<1>3\2', text, count=1)
    if new == text:
        sys.exit('padtest: the pattern to spoil was not found')
    return new


def make(variant, change, names):
    """builds of the drivers in WORK/variant"""
    top = os.path.join(WORK, variant)
    shutil.copytree(os.path.join(R, 'src'), os.path.join(top, 'src'))
    for name in names:
        src = os.path.join(top, 'src')
        for f in os.listdir(os.path.join(R, 'src')):
            text = open(os.path.join(R, 'src', f), newline='').read()
            open(os.path.join(src, f), 'w', newline='').write(change(name)(f, text))
        build.SRC, build.B = src, os.path.join(top, 'build')
        build.build(name, quiet=True)
        data = open(os.path.join(build.B, name, name + '.BGI'), 'rb').read()
        reference = open(build.original(name), 'rb').read()
        if data == reference:
            sys.exit(f'padtest: {variant} did not change {name}')
        print(f'built {variant:7} {name:8} {len(data)} bytes ({len(data) - len(reference):+d})')
        open(os.path.join(WORK, 'c', variant.upper(), name + '.BGI'), 'wb').write(data)


def compile_test():
    out = os.path.join(WORK, 'test')
    cmd = ['node', os.path.join(build.EXHUME, 'tools', 'dosrun.mjs'), out, '-t', '120']
    for f in ('BIN/BCC.EXE', 'BIN/TLINK.EXE'):
        cmd += ['-f', os.path.join(TC, f)]
    cmd += ['-f', os.path.join(TC, 'INCLUDE') + '=INCLUDE']
    for f in ('C0L.OBJ', 'CL.LIB', 'EMU.LIB', 'MATHL.LIB', 'GRAPHICS.LIB'):
        cmd += ['-f', os.path.join(TC, 'LIB', f)]
    cmd += ['-f', os.path.join(R, 'tests', 'PICTURES.C'), '-c', 'BCC -ml -r- -w -IINCLUDE -L. PICTURES.C GRAPHICS.LIB',
            '-o', 'PICTURES.EXE']
    r = subprocess.run(cmd, capture_output=True, text=True)
    log = os.path.join(out, 'RUN.LOG')
    text = open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr
    exe = os.path.join(out, 'PICTURES.EXE')
    if r.returncode or not os.path.exists(exe) or re.search(r'^(Error|Warning)', text, re.M):
        print(text)
        if not os.path.exists(exe):
            sys.exit('padtest: tests/PICTURES.C was not compiled')
    return exe


def dosbox(machine, lines, timeout=300):
    exe = os.environ.get('EXHUME_DOSBOX_X') or shutil.which('dosbox-x')
    if not exe:
        sys.exit('padtest: DOSBox-X is needed (dosbox-x on the PATH, or EXHUME_DOSBOX_X)')
    c = os.path.join(WORK, 'c')
    done = os.path.join(c, 'DONE.TXT')
    if os.path.exists(done):
        os.remove(done)
    with open(os.path.join(c, 'RUN.BAT'), 'w', newline='') as f:
        f.write('\r\n'.join(['@echo off'] + lines + ['echo done > C:\\DONE.TXT', '']))
    conf = os.path.join(WORK, machine + '.conf')
    open(conf, 'w').write(CONF % machine)
    env = dict(os.environ, SDL_VIDEODRIVER='dummy', SDL_AUDIODRIVER='dummy')
    args = [exe, '-defaultconf', '-conf', conf, '-silent', '-fastlaunch', '-nogui', '-nomenu',
            '-c', f'mount c "{c}"', '-c', 'c:', '-c', 'call RUN.BAT', '-c', 'exit']
    with open(os.path.join(WORK, machine + '.out'), 'w') as log:
        p = subprocess.Popen(args, cwd=c, env=env, stdout=log, stderr=subprocess.STDOUT)
        try:
            p.wait(timeout)
        except subprocess.TimeoutExpired:
            p.kill()
            p.wait()
    if not os.path.exists(done):
        print(f'padtest: DOSBox-X ({machine}) did not finish: {WORK}/{machine}.out')


def result(variant, run):
    d = os.path.join(WORK, 'c', variant.upper())
    try:
        log = open(os.path.join(d, run + '.LOG'), encoding='latin1').read()
        return log, open(os.path.join(d, run + '.PIC'), 'rb').read()
    except FileNotFoundError:
        return '', b''


def differences(a, b):
    """the pictures that differ, by name"""
    names = re.findall(r'^picture \d+: (.*)', a[0], re.M)
    found = []
    size = len(a[1]) // len(names) if names else 0
    if size and len(a[1]) == len(b[1]):
        found = [n for i, n in enumerate(names) if a[1][i * size:(i + 1) * size] != b[1][i * size:(i + 1) * size]]
    elif a[1] != b[1]:
        found = ['the number of pictures']
    if a[0] != b[0]:
        # the pictures whose part of the log differs
        cut = lambda t: re.split(r'^(?=picture \d+: )', t, flags=re.M)
        p, q = cut(a[0]), cut(b[0])
        for i in range(max(len(p), len(q))):
            if p[i:i + 1] != q[i:i + 1]:
                n = names[i] if i < len(names) else 'the end'
                found.append(n + ' (log)')
    return found


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n\n')[0])
    ap.add_argument('--only', nargs='+', metavar='DRIVER', default=list(build.DRIVERS))
    ap.add_argument('--keep', action='store_true', help='keep the pictures in build/padtest')
    a = ap.parse_args()
    names = [n.upper() for n in a.only]
    shutil.rmtree(WORK, ignore_errors=True)
    variants = {'odd': lambda n: pad_modules(n, 3), 'para': lambda n: pad_modules(n, 16),
                'big': lambda n: pad_modules(n, 21), 'spread': lambda n: spread, 'wrong': lambda n: wrong}
    for v in ['borland'] + list(variants):
        os.makedirs(os.path.join(WORK, 'c', v.upper()))
        for f in ('TRIP.CHR', 'LITT.CHR'):
            shutil.copy(os.path.join(TC, 'BGI', f), os.path.join(WORK, 'c', v.upper()))
    for n in names:
        shutil.copy(build.original(n), os.path.join(WORK, 'c', 'BORLAND'))
    shutil.copy(compile_test(), os.path.join(WORK, 'c'))
    for v, change in variants.items():
        make(v, change, names)
    runs = []
    for machine, all_runs in RUNS:
        mine = [r for r in all_runs if r[0] in names]
        lines = []
        for v in ['borland'] + list(variants):
            lines.append(f'cd \\{v.upper()}')
            lines += [f'\\PICTURES {d} {m} {run} {more}' for _, run, d, m, more in mine]
        if mine:
            dosbox(machine, lines + ['cd \\'])
        runs += mine
    bad = 0
    notes = {}
    for name, run, *_ in runs:
        first = result('borland', run)
        count = len(re.findall(r'^picture ', first[0], re.M))
        lit = len(first[1]) - first[1].count(0)
        if not first[0].endswith('end\n') or (run not in ('NONE',) and not count):
            print(f'{run:7} FAIL: PICTURES did not finish with Borland\'s driver')
            bad += 1
            continue
        for note in re.findall(r'^note: (.*)', first[0], re.M):
            notes.setdefault(note, []).append(run)
        answer = []
        for v in variants:
            d = differences(first, result(v, run))
            expected = v == 'wrong' and run != 'NONE'
            if bool(d) != expected:
                bad += 1
                answer.append(f'{v} FAIL ({", ".join(d) or "no difference"})')
            else:
                answer.append(v + (' differs: ' + ', '.join(d) if d else ' same'))
        print(f'{run:7} {count} pictures, {lit} bytes not 0, {len(first[0].splitlines())} log lines: {"; ".join(answer)}')
    print()
    for note, where in notes.items():
        print(f'{note}  [{" ".join(where)}]')
    if not a.keep:
        shutil.rmtree(os.path.join(WORK, 'c'), ignore_errors=True)
    print('padtest: ' + ('every comparison as expected' if not bad else f'{bad} failed'))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
