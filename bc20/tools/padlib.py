"""Padded-build tests: the shared part of each project's tools/padtest.py.

A padded-build test proves that an assembler source is position-independent: that bytes
added anywhere move everything after them and the program still works. For each
configuration (a set of pads) it

1. copies the project's src/ to a scratch directory (the project itself is not touched),
2. puts in the pads: lines of `db n dup (90h)` (code), `db n dup (0A5h)` (initialized data)
   or `db n dup (?)` (uninitialized data), before or after one line of a source file found
   by a regular expression (the `;@ADDR` comments are the steadiest anchors), and any edits
   (a regular expression replaced once, for sizes that must change with a pad),
3. builds the copy with the project's own tools/build.py (its R and B pointed at the copy),
4. runs the padded program and Borland's original on the project's tests (tests/), and
5. compares their outputs, with dates, times and the memory left masked.

Configurations marked `expect='differ'` are negative controls: pads put where the source is
known not to be position-independent (inside an item the code addresses as NAME+k). They
pass when the padded program's output differs, which shows the tests can see a broken
layout. The configuration with no pads, `control`, shows that the comparison gives "same"
for an unpadded build, and reports whether that build is byte-identical to the original.

A project's tools/padtest.py makes a Suite and calls main(suite). To add a project (for
example bc20/tkernel), give the Suite its anchors (Pad), its configurations and a
run_tests(padded, original, work, shared) that runs both programs and returns
{output name: (padded bytes, original bytes)}; see bc20/tasm/tools/padtest.py.

Each configuration runs in its own process (-j runs several at once). The exit status is 0
when every configuration met its expectation."""
import argparse, contextlib, importlib.util, io, json, os, re, shutil, subprocess, sys, tempfile, time

BC20 = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT = os.path.dirname(BC20)
DOSRUN = os.path.join(ROOT, 'exhume', 'tools', 'dosrun.mjs')
BINARY = ('.OBJ', '.EXE', '.COM', '.LIB', '.DLL', '.OVL')

PAD_LINE = {'code': '\tdb\t%d dup (90h)\t; padtest', 'data': '\tdb\t%d dup (0A5h)\t; padtest',
            'bss': '\tdb\t%d dup (?)\t; padtest'}


class PadError(Exception):
    pass


class Pad:
    """a place for a pad: before (or after) the one line of FILE (under src/) that matches
    ANCHOR; KIND is code, data or bss"""
    def __init__(self, file, anchor, kind='code', where='before'):
        assert kind in PAD_LINE and where in ('before', 'after')
        self.file, self.anchor, self.kind, self.where = file, anchor, kind, where


class Edit:
    """a change that goes with pads: PATTERN (matching exactly once in FILE) becomes REPL"""
    def __init__(self, file, pattern, repl, label):
        self.file, self.pattern, self.repl, self.label = file, pattern, repl, label


class Config:
    """NAME: pads [(point name, size)], edits [Edit], expect 'same' or 'differ'; default False:
    run only when named (a known failure, kept to be run again once the source is fixed)"""
    def __init__(self, name, pads=(), edits=(), expect='same', note='', default=True):
        self.name, self.pads, self.edits, self.expect, self.note = name, list(pads), list(edits), expect, note
        self.default = default


class Suite:
    """name: the project's name; project: its directory; built: the built program, relative
    to the build's B (build/link); original: Borland's program; points: {name: Pad};
    configs: [Config]; run_tests(padded, original, work, shared): {output: (padded bytes or
    None, original bytes or None)}; required: outputs the original must give (a check that the
    tests ran at all); prepare(shared): optional, run once before the configurations;
    requirements(): optional, a message when something needed is missing, else None;
    mask(name, data): optional, more masking after padlib.mask; build_args: arguments for the
    main() of the project's tools/build.py; borrowed: [(a source of another project, its place
    under src/)], copied so that a pad does not go into that project."""
    def __init__(self, name, project, built, original, points, configs, run_tests, required=(),
                 prepare=None, requirements=None, mask=None, build_args=(), borrowed=()):
        self.name, self.project, self.built, self.original = name, project, built, original
        self.points, self.configs, self.run_tests, self.required = points, configs, run_tests, list(required)
        self.prepare, self.requirements, self.mask = prepare, requirements, mask
        self.build_args = build_args
        self.borrowed = borrowed


# ---------------------------------------------------------------------------------------
# pads

def apply(srcdir, points, config):
    """put CONFIG's edits and pads into the sources under SRCDIR; returns a description"""
    files = {}
    for e in config.edits:
        files.setdefault(e.file, ([], []))[0].append(e)
    for name, size in config.pads:
        p = points[name]
        files.setdefault(p.file, ([], []))[1].append((name, p, size))
    done = []
    for f, (edits, pads) in files.items():
        path = os.path.join(srcdir, f)
        data = open(path, 'rb').read()
        eol = '\r\n' if b'\r\n' in data else '\n'
        text = data.decode('latin1')
        for e in edits:
            n = len(re.findall(e.pattern, text, re.M))
            if n != 1:
                raise PadError('%s: edit %s: pattern %r matches %d times' % (f, e.label, e.pattern, n))
            text = re.sub(e.pattern, e.repl, text, count=1, flags=re.M)
            done.append('%s (%s)' % (e.label, f))
        lines = text.split(eol)
        inserts = []
        for name, p, size in pads:
            hits = [i for i, l in enumerate(lines) if re.search(p.anchor, l)]
            if len(hits) != 1:
                raise PadError('%s: point %r: anchor %r matches %d lines (the source changed? update the '
                               'anchor in tools/padtest.py)' % (f, name, p.anchor, len(hits)))
            inserts.append((hits[0] + (p.where == 'after'), PAD_LINE[p.kind] % size))
            done.append('%d %s (%s)' % (size, name, p.kind))
        for i, line in sorted(inserts, key=lambda x: -x[0]):
            lines.insert(i, line)
        open(path, 'wb').write(eol.join(lines).encode('latin1'))
    return done


# ---------------------------------------------------------------------------------------
# build

def stage_project(project, work):
    """WORK/bc20/NAME: src/ copied, everything else linked to the project; the other projects
    and exhume/, scripts/ and toolchains/ are linked beside it, where tools/build.py looks"""
    proj = os.path.join(work, 'bc20', os.path.basename(project))
    os.makedirs(proj)
    for e in os.listdir(project):
        if e not in ('src', 'build', 'tests'):
            os.symlink(os.path.join(project, e), os.path.join(proj, e))
    shutil.copytree(os.path.join(project, 'src'), os.path.join(proj, 'src'))
    # the other projects, and what the build takes from the repository's root
    for e in os.listdir(BC20):
        if e != os.path.basename(project) and os.path.isdir(os.path.join(BC20, e)):
            os.symlink(os.path.join(BC20, e), os.path.join(work, 'bc20', e))
    for e in ('exhume', 'scripts', 'toolchains'):
        os.symlink(os.path.join(ROOT, e), os.path.join(work, e))
    return proj


def build(project, proj, args=()):
    """run PROJECT's tools/build.py on the copy PROJ; (status, output): status 'identical',
    'differs' or 'failed'"""
    spec = importlib.util.spec_from_file_location('padtest_build', os.path.join(project, 'tools', 'build.py'))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    mod.R, mod.B = proj, os.path.join(proj, 'build', 'link')
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        try:
            rc = mod.main(*args)
        except SystemExit as e:
            rc = e.code
            if not isinstance(rc, int):
                print(rc)
                rc = 2
    return {0: 'identical', 1: 'differs'}.get(rc, 'failed'), buf.getvalue()


# ---------------------------------------------------------------------------------------
# running DOS programs

def dosrun(outdir, files=(), lines=(), outputs=(), stage=(), timeout=300, retries=2, dos=None):
    """exhume's dosrun.mjs: FILES [(path, DOS name)] staged in C:\\, LINES run, OUTPUTS (all
    optional) copied back to OUTDIR; DOS picks the emulator (EXHUME_DOS), else exhume's
    choice"""
    cmd = ['node', DOSRUN, outdir, '-t', str(timeout), '--retries', str(retries)]
    for s in stage:
        cmd += ['--stage', s]
    for path, name in files:
        cmd += ['-f', '%s=%s' % (path, name) if name else path]
    for l in lines:
        cmd += ['-c', l]
    for o in outputs:
        cmd += ['-O', o]
    env = dict(os.environ)
    if dos:
        env['EXHUME_DOS'] = dos
    r = subprocess.run(cmd, capture_output=True, text=True, env=env)
    return r.returncode, r.stdout + r.stderr


def crlf_tests(testdir, dst):
    """copy the project's tests/ to DST with DOS line ends (the sources are kept with LF;
    TLINK's .DEF and .CFG reader wants CRLF); returns DST's file names"""
    os.makedirs(dst, exist_ok=True)
    names = []
    for f in sorted(os.listdir(testdir)):
        p = os.path.join(testdir, f)
        if not os.path.isfile(p) or f.startswith('.') or f.upper() == 'README.MD':
            continue
        data = open(p, 'rb').read().replace(b'\r\n', b'\n').replace(b'\n', b'\r\n')
        open(os.path.join(dst, f.upper()), 'wb').write(data)
        names.append(f.upper())
    return names


def read(path):
    return open(path, 'rb').read() if os.path.exists(path) else None


def omf_times(data):
    """an object file with the source files' times (Borland's COMENT classes E8h and E9h, the
    source file and dependency records) and their checksums zeroed, for runs in different DOS
    sessions"""
    out, p = bytearray(data), 0
    while p + 3 <= len(out):
        t, n = out[p], out[p + 1] | out[p + 2] << 8
        if p + 3 + n > len(out):
            break
        if t == 0x88 and n >= 7 and out[p + 4] == 0xE9:        # time, date, name
            out[p + 5:p + 9] = b'\0\0\0\0'
            out[p + 2 + n] = 0
        elif t == 0x88 and n >= 7 and out[p + 4] == 0xE8:      # (/zd /zi) 0, name, time, date
            out[p + n - 2:p + n + 2] = b'\0\0\0\0'
            out[p + 2 + n] = 0
        p += 3 + n
    return bytes(out)


def mask(name, data):
    """what may differ between two runs of the same program: dates, times, the memory left
    (a bigger program leaves less), and the O_/P_ prefixes of the output names; in an object
    file the source files' times"""
    if data is None:
        return data
    if name.upper().endswith('.OBJ'):
        return omf_times(data)
    if name.upper().endswith(BINARY):
        return data
    data = re.sub(rb'\b\d\d/\d\d/\d\d\b', b'xx/xx/xx', data)
    data = re.sub(rb'\b\d?\d:\d\d:\d\d(\.\d\d)?\b', b'xx:xx:xx', data)
    data = re.sub(rb'(Remaining memory:\s+)\d+k?( bytes)?', rb'\1xxx', data)
    data = re.sub(rb'\b[OP]_', b'X_', data)
    return data


# ---------------------------------------------------------------------------------------
# one configuration (a worker process)

def run_config(suite, config, work, shared):
    t0 = time.time()
    res = {'config': config.name, 'expect': config.expect, 'pads': [], 'build': None,
           'equal': [], 'differ': [], 'error': None}
    try:
        proj = stage_project(suite.project, work)
        for f, place in suite.borrowed:
            shutil.copy(f, os.path.join(proj, 'src', place))
        res['pads'] = apply(os.path.join(proj, 'src'), suite.points, config)
        status, out = build(suite.project, proj, suite.build_args)
        res['build'] = status
        open(os.path.join(work, 'build.log'), 'w').write(out)
        exe = os.path.normpath(os.path.join(proj, 'build', 'link', suite.built))
        if status == 'failed' or not os.path.exists(exe):
            res['error'] = 'build failed: ' + out.strip().splitlines()[-1] if out.strip() else 'build failed'
        else:
            outs = suite.run_tests(exe, suite.original, work, shared)
            m = (lambda n, d: suite.mask(n, mask(n, d))) if suite.mask else mask
            for name in sorted(outs):
                p, o = outs[name]
                (res['equal'] if m(name, p) == m(name, o) else res['differ']).append(name)
            missing = [n for n in suite.required if outs.get(n, (None, None))[1] is None]
            if missing:
                res['error'] = 'the original gave no %s: the tests did not run (see %s)' % (', '.join(missing), work)
    except PadError as e:
        res['error'] = str(e)
    except Exception as e:      # report, do not hide, a harness failure
        import traceback
        res['error'] = 'harness: %s\n%s' % (e, traceback.format_exc())
    if res['error']:
        res['ok'] = False
    elif config.expect == 'same':
        res['ok'] = not res['differ']
    else:
        res['ok'] = bool(res['differ'])
    res['seconds'] = round(time.time() - t0)
    return res


# ---------------------------------------------------------------------------------------
# the command line

def tree(suite):
    """the directory the project is in: bc20, bc30"""
    return os.path.basename(os.path.dirname(suite.project))


def main(suite):
    ap = argparse.ArgumentParser(description='Padded-build tests of %s/%s: pads the source, builds it, '
                                 'and compares the padded program with the original on tests/.' % (tree(suite), suite.name))
    ap.add_argument('configs', nargs='*', help='configurations to run (default: all but the known failures; '
                    '--list names them)')
    ap.add_argument('-j', '--jobs', type=int, default=3, help='configurations run at once (default 3)')
    ap.add_argument('--keep', action='store_true', help='keep the scratch directory')
    ap.add_argument('--work', help='scratch directory (default: a new one under $TMPDIR)')
    ap.add_argument('--list', action='store_true', help='list the configurations and their pads')
    ap.add_argument('--worker', help=argparse.SUPPRESS)
    ap.add_argument('--shared', help=argparse.SUPPRESS)
    a = ap.parse_args()
    byname = {c.name: c for c in suite.configs}

    if a.worker:
        res = run_config(suite, byname[a.worker], a.work, a.shared)
        json.dump(res, open(os.path.join(a.work, 'result.json'), 'w'), indent=1)
        return 0

    if a.list:
        for c in suite.configs:
            print('%-10s %-6s %s%s' % (c.name, c.expect, c.note, '' if c.default else ' (run only when named)'))
            for name, size in c.pads:
                print('           %4d  %s' % (size, name))
            for e in c.edits:
                print('                 %s' % e.label)
        return 0
    names = a.configs or [c.name for c in suite.configs if c.default]
    for n in names:
        if n not in byname:
            sys.exit('no configuration %r (have: %s)' % (n, ', '.join(byname)))
    if suite.requirements:
        msg = suite.requirements()
        if msg:
            sys.exit('%s/%s padtest: %s' % (tree(suite), suite.name, msg))
    if not os.path.exists(suite.original):
        sys.exit('no %s: run scripts/setup-toolchains.py (docs/SETUP.md)' % suite.original)

    t0 = time.time()
    work = a.work or tempfile.mkdtemp(prefix='padtest-%s-' % suite.name)
    os.makedirs(work, exist_ok=True)
    shared = os.path.join(work, 'shared')
    os.makedirs(shared, exist_ok=True)
    print('%s/%s padtest: %d configurations, scratch %s' % (tree(suite), suite.name, len(names), work), flush=True)
    if suite.prepare:
        suite.prepare(shared)
    me = os.path.abspath(sys.argv[0])
    pending, running, results = list(names), {}, {}
    while pending or running:
        while pending and len(running) < max(1, a.jobs):
            n = pending.pop(0)
            d = os.path.join(work, n)
            shutil.rmtree(d, ignore_errors=True)
            os.makedirs(d)
            running[n] = subprocess.Popen([sys.executable, me, '--worker', n, '--work', d, '--shared', shared])
        for n, p in list(running.items()):
            if p.poll() is not None:
                del running[n]
                f = os.path.join(work, n, 'result.json')
                r = json.load(open(f)) if os.path.exists(f) else {'config': n, 'ok': False, 'error': 'worker died',
                                                                   'equal': [], 'differ': [], 'build': None,
                                                                   'expect': byname[n].expect, 'seconds': 0, 'pads': []}
                results[n] = r
                report(r)
        time.sleep(0.5)
    ok = all(results[n]['ok'] for n in names)
    print('%s/%s padtest: %d of %d configurations as expected, %d s%s' % (
        tree(suite), suite.name, sum(results[n]['ok'] for n in names), len(names), round(time.time() - t0),
        '' if ok else ' (FAILED: %s)' % ', '.join(n for n in names if not results[n]['ok'])))
    if ok and not a.keep and not a.work:
        shutil.rmtree(work, ignore_errors=True)
    else:
        print('scratch kept: %s' % work)
    return 0 if ok else 1


def report(r):
    n_eq, n_all = len(r['equal']), len(r['equal']) + len(r['differ'])
    what = {'same': 'outputs same', 'differ': 'negative control'}[r['expect']]
    verdict = 'PASS' if r['ok'] else 'FAIL'
    line = '%s %-10s build %-9s %d/%d outputs equal  (%s, %d changes, %d s)' % (
        verdict, r['config'], r['build'] or '-', n_eq, n_all, what, len(r['pads']), r['seconds'])
    print(line, flush=True)
    if r['differ']:
        print('     differ: %s' % ', '.join(r['differ']))
    if r['error']:
        print('     error: %s' % r['error'])
