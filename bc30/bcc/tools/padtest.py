"""Tests of the built BCC.EXE 3.0, and of copies of another size: proof that src/ can change its size.

    ../../.venv/bin/python tools/padtest.py [CONFIG ...] [-j N] [--keep]
    make bcc-padtest        (in bc30)

Run tools/build.py first. Each configuration copies src/ and ../cpp/src, puts a function, an initialized array and an array without a
value into every C file and pads into the assembler files, and builds the copy. Then the new compiler compiles

    its own sources, which use the built-in assembler, TASM, and all memory of the compiler
    Borland's class library (toolchains/BC30/CLASSLIB), with two of five sets of switches for each file
    ../cpp/tests, for the messages, and tests/SHAPES.CPP, with precompiled headers and assembler output

and what it writes has to be the same as from Borland's BCC.EXE. The dates of the source files are left out of the objects.

    control    no pads
    odd        1, 3, 5 or 7 bytes everywhere
    p16        16 bytes everywhere
    p300       about 300 bytes of code everywhere, and 16 in the built-in assembler, whose jumps are short, and of data, as all
               data has to fit into 64 KB
    negative   2 bytes inside the table that gives the class of a character: it passes when the outputs differ"""
import argparse, glob, importlib.util, os, re, shutil, struct, sys
from concurrent.futures import ThreadPoolExecutor

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))


def load(name, *path):
    spec = importlib.util.spec_from_file_location(name, os.path.join(R, *path))
    module = importlib.util.module_from_spec(spec); spec.loader.exec_module(module)
    return module


build = load('bcc_build', 'tools', 'build.py')
cpp_test = load('cpp_padtest', '..', 'cpp', 'tools', 'padtest.py')
padlib = cpp_test.padlib
tc, LINK, CPP_SRC, SRC = build.tc, build.B, build.SOURCES[0], build.SOURCES[1]
WORK = os.path.join(R, 'build', 'padtest%d' % os.getpid())     # so that two runs can go on at the same time
# routines of the assembler that no short jump passes
ASSEMBLER = ('do_xor', 'do_offset', 'parse_term', 'add_operands', 'need_known_value', 'skip_blanks')
CONFIGS = {'control': (0, 0), 'odd': (-1, -1), 'p16': (16, 16), 'p300': (300, 16), 'negative': (0, 0)}
ODD = (3, 5, 7, 1)


def add_pads(copies, config):
    """pads for a configuration in the copies of ../cpp/src and src"""
    code, data = CONFIGS[config]
    if config == 'negative':
        padlib.apply(copies[0], cpp_test.POINTS, padlib.Config(config, [('inside a table', 2)]))
    if not code: return 0
    count = 0
    for root in copies:
        for f in sorted(glob.glob(os.path.join(root, '*', '*.C'))):
            text = open(f, encoding='latin1', newline='').read()
            if '/* cc: TC' in text or not re.search(r'^#include "', text, re.M): continue       # the library
            n, d = (ODD[count % 4],) * 2 if code < 0 else (code + count % 2, data)
            name = os.path.basename(f)[:-2]
            pad = 'char padd%s[%d] = "%s";\nchar padb%s[%d];\nvoid __emit__();\nvoid pad%s(void)\n{\n%s}\n' % (
                name, d + 1, 'x' * d, name, d, name, '    __emit__((char) 0x90);\n' * n)
            text, done = re.subn(cpp_test.INCLUDES, lambda m: m.group(1) + pad, text, count=1, flags=re.M)
            assert done, f
            open(f, 'w', encoding='latin1', newline='').write(text)
            count += 1
    sizes = [(p, abs(code) if code > 0 else ODD[i % 4]) for i, p in enumerate(cpp_test.PLACES) if code < 100 or p not in cpp_test.SHORT_JUMPS]
    sizes = [(p, n if n < 100 or cpp_test.POINTS[p].kind == 'code' else data) for p, n in sizes]
    padlib.apply(copies[0], cpp_test.POINTS, padlib.Config(config, sizes))
    points = {n: padlib.Pad('inlasm/INLINASM.ASM', r'^%s\t+proc' % n) for n in ASSEMBLER}
    padlib.apply(copies[1], points, padlib.Config(config, [(n, ODD[i % 4] if code < 0 else 16) for i, n in enumerate(ASSEMBLER)]))
    count += len(ASSEMBLER)
    return count + len(sizes)


def records(data):
    """the records of an object, without the comments that have the date of a source file"""
    at, out = 0, []
    while data and at < len(data):
        n = struct.unpack_from('<H', data, at + 1)[0] + 3
        if not (data[at] == 0x88 and data[at + 4] in (0xE8, 0xE9)): out.append(data[at:at + n])
        at += n
    return out


def read(path): return open(path, 'rb').read() if os.path.exists(path) else None


def own_sources(compiler, folder):
    """the objects of the sources of BCC.EXE that Borland's 3.0 compiles, made by COMPILER"""
    build.SOURCES, build.B = [CPP_SRC, SRC], folder
    build.tc = lambda *a: compiler if a == ('BC30', 'BIN', 'BCC.EXE') else tc(*a)
    jobs = [(f, m) for f, m in build.MODULES if not os.path.isabs(f) and build.source(f, m).endswith('.C')
            and '/* cc: ' not in open(build.source(f, m), encoding='latin1').read()]
    try: list(POOL.map(build.compile_one, jobs))
    finally: build.tc = tc
    return {'own ' + m: records(read(os.path.join(folder, m, m + '.OBJ'))) for _, m in jobs}


SWITCHES = ['-ml -O2', '-ms -v', '-mh -Od -S', '-ml -WE -O1', '-mc -Ob -Ol -Ox -2']


def library_jobs():
    lib = tc('BC30', 'CLASSLIB')
    headers = glob.glob(os.path.join(lib, 'INCLUDE', '*.H'))
    for i, f in enumerate(sorted(glob.glob(os.path.join(lib, 'SOURCE', '*.CPP')))):
        name = os.path.basename(f)[:-4]
        for s in (i % 5, (i + 2) % 5):
            out = name + ('.ASM' if '-S' in SWITCHES[s] else '.OBJ')
            yield '%s %s' % (name, SWITCHES[s]), [f] + headers, ['BCC -c -IINCLUDE;. %s %s.CPP' % (SWITCHES[s], name)], [out]
    tests = [os.path.join(WORK, 'tests', n) for n in sorted(os.listdir(os.path.join(WORK, 'tests')))]
    yield 'errors', tests, ['BCC -c -w -IINCLUDE ERRORS.C', 'BCC -c -IINCLUDE FATAL.C', 'BCC -c NOFILE.C', 'BCC -c -Qz'], []
    yield 'messages', tests, ['BCC -c -H -ml -WE -IINCLUDE WIN.CPP', 'BCC -c -IINCLUDE MACROS.C', 'BCC -S -IINCLUDE TOKENS.C'], []
    shapes = os.path.join(WORK, 'tests', 'SHAPES.CPP')
    for s in ('-ml -O2', '-ms -v -2', '-mh -f- -Oi -Z'):        # the second time the headers come from the file that the first one writes
        line = 'BCC -c -H -IINCLUDE %s SHAPES.CPP' % s
        yield 'shapes ' + s, [shapes], [line, 'DEL SHAPES.OBJ', line, 'BCC -S -IINCLUDE %s SHAPES.CPP' % s], ['SHAPES.OBJ', 'SHAPES.ASM']


def library(compiler, folder, only=None, timeout=60):
    def run(job):
        name, files, lines, outputs = job
        d = os.path.join(folder, re.sub(r'\W+', '_', name))
        log = build.cpp.dos(d, files + [compiler, tc('BC30', 'INCLUDE') + '=INCLUDE'] + build.EXTENDER, lines, outputs, timeout=timeout)
        out = {name + ' log': re.sub(r'(Available memory )\d+', r'\1xxx', log)}
        for o in outputs:
            data = read(os.path.join(d, o))
            out[name + ' ' + o] = records(data) if o.endswith('.OBJ') else data
        return out
    return {k: v for r in POOL.map(run, [j for j in library_jobs() if not only or j[0] in only]) for k, v in r.items()}


def test(compiler, folder):
    return {**own_sources(compiler, os.path.join(folder, 'own')), **library(compiler, os.path.join(folder, 'library'))}


def build_copy(config):
    folder = os.path.join(WORK, config)
    copies = [os.path.join(folder, 'cpp'), os.path.join(folder, 'src')]
    for a, b in zip((CPP_SRC, SRC), copies): shutil.copytree(a, b)
    pads = add_pads(copies, config)
    build.SOURCES, build.B = copies, os.path.join(folder, 'link')
    try: build.main([])
    except SystemExit as e:
        if e.code: raise
    return os.path.join(build.B, 'out', 'BCC.EXE'), pads


if __name__ == '__main__':
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('config', nargs='*', help='one of ' + ', '.join(CONFIGS))
    p.add_argument('-j', type=int, default=10)
    p.add_argument('--keep', action='store_true', help='keep the folder build/padtest...')
    a = p.parse_args()
    unknown = set(a.config) - set(CONFIGS)
    if unknown: p.error('no such configuration: ' + ', '.join(unknown))
    shutil.rmtree(WORK, ignore_errors=True); os.makedirs(WORK)
    for tests in (os.path.join(R, '..', 'cpp', 'tests'), os.path.join(R, 'tests')): padlib.crlf_tests(tests, os.path.join(WORK, 'tests'))
    failed = 0
    with ThreadPoolExecutor(a.j) as POOL:
        theirs = test(build.ORIGINAL, os.path.join(WORK, 'original'))
        empty = [k for k, v in theirs.items() if not v]
        if empty: sys.exit('Borland\'s compiler gives nothing for ' + ', '.join(empty))
        for config in a.config or CONFIGS:
            exe, pads = build_copy(config)
            folder = os.path.join(WORK, config, 'test')
            # the broken compiler can hang, so it gets two jobs and little time
            ours = library(exe, folder, ('errors', 'messages'), 15) if config == 'negative' else test(exe, folder)
            different = [k for k in (ours if config == 'negative' else theirs) if ours.get(k) != theirs[k]]
            good = bool(different) == (config == 'negative')
            failed += not good
            print('%-9s %d pads, %d bytes: %d of %d outputs differ%s  %s' % (config, pads, os.path.getsize(exe), len(different), len(ours),
                  ' (' + ', '.join(different[:4]) + ')' if different else '', 'PASS' if good else 'FAIL'), flush=True)
    if not a.keep and not failed: shutil.rmtree(WORK)
    sys.exit(1 if failed else 0)
