"""Build the class libraries of Borland C++ 3.0 from the source and by the makefile that Borland shipped, and compare
the .LIB files with the originals.

    ../../.venv/bin/python tools/classlib.py [TCLASSS TCLASDBS BIDSS BIDSDBS TCLASS.DLL BIDS.DLL] [-j N]

The source is Borland's own, so it is not in this repository: scripts/setup-toolchains.py puts it, from the archives
CLASSSRC, CLASSINC and CLASSBLD of the product's disks, in toolchains/BC30/CLASSLIB. TCLASS is the library of the
object-based containers, BIDS the one that is made of templates; DB is the debugging version, which tests what its
functions are given. The disks have these libraries for the small model only. The other models are for the user to build,
and --all-models makes them as well. TCLASS.DLL and BIDS.DLL are the libraries as DLLs, for programs in the large model;
TCLASDLL.LIB and BIDSDLL.LIB, their import libraries, are made with them. These two have the same modules and names as
the originals, but the index of the names is in another order: no switch of IMPLIB or TLIB that was tried gives
Borland's."""
import argparse, hashlib, os, re, shutil, struct, sys
from concurrent.futures import ThreadPoolExecutor
import libmatch as lm

KINDS = {'TCLASS': ('', ''), 'TCLASDB': ('', 'DBG'), 'BIDS': ('TEMPLATES', ''), 'BIDSDB': ('TEMPLATES', 'DBG')}

# The libraries on the disks were made from a source a little older than the one beside them: these are the
# differences, as (file, the text on the disks, what the libraries have). --as-shipped builds without them.
OLDER = [
    # an empty list's first object is a null reference, not NOOBJECT: Deque::getLeft() of an empty Deque ends the
    # program with the library on the disks, and gives NOOBJECT with one built from the source (run)
    ('INCLUDE/DBLLIST.H', 'ptrToRef(head->next->data)', '*(head->next->data)'),
    # there was one operator [] for both kinds of vector
    ('INCLUDE/VECTIMP.H', """    T _FAR * _FAR & operator [] ( unsigned index )
        {
        PRECONDITION( lim == 0 || data != 0 && index < lim );
        return (T _FAR *)(data[index]);
        }

    T _FAR * _FAR & operator [] ( unsigned index ) const
        {
        PRECONDITION( lim > 0 && data != 0 && index < lim );
""", """    T _FAR * _FAR & operator [] ( unsigned index ) const
        {
        PRECONDITION( lim == 0 || data != 0 && index < lim );
"""),
    # STDLIB.H had no macro that makes _rotl() one instruction
    ('SOURCE/STRNG.CPP', '#ifndef __STRING_H\n', '#undef _rotl\n#ifndef __STRING_H\n'),
]

IMPORTS = {'BIDS': 'BIDSDLL', 'TCLASS': 'TCLASDLL'}       # the DLLs and their import libraries
DLLS = [n + '.DLL' for n in IMPORTS]


def modules(templates):
    """the objects in the order of the makefile's TLIB command"""
    text = open(os.path.join(lm.TC, 'CLASSLIB', 'MAKEFILE'), encoding='latin1').read()
    lists = [re.findall(r'^\s*-\+\$\(\.PATH\.obj\)\\(\w+)\.obj', part, re.M) for part in text.split('LINKOBJS =')[1:3]]
    return ['timer'] + lists[0 if templates else 1]


def source(path, out, as_shipped):
    """a copy of one of Borland's files in OUT, with the changes of OLDER; its path"""
    text = open(os.path.join(lm.TC, 'CLASSLIB', path), encoding='latin1', newline='').read()
    for name, shipped, older in () if as_shipped else OLDER:
        if name != path: continue
        shipped, older = shipped.replace('\n', '\r\n'), older.replace('\n', '\r\n')
        if text.count(shipped) != 1: sys.exit('%s is not the file of Borland C++ 3.0' % path)
        text = text.replace(shipped, older)
    p = os.path.join(out, os.path.basename(path))
    open(p, 'w', encoding='latin1', newline='').write(text)
    return p


def build(name, as_shipped=False):
    """the .LIB file's bytes, or None, and the log"""
    templates, debug = KINDS[name[:-1]]
    model = name[-1].lower()
    d = os.path.join(lm.TC, 'CLASSLIB')
    out = os.path.join(lm.R, 'build', 'libs30')
    work, src = os.path.join(out, name + '_work'), os.path.join(out, name + '_in')
    for x in (work, src): shutil.rmtree(x, ignore_errors=True)
    os.makedirs(os.path.join(src, 'INCLUDE'))
    config = '-v- -D__DEBUG=%d -m%s %s\r\n-c -nOBJS -IBCINC;include\r\n' % (bool(debug), model, '-DTEMPLATES' if templates else '')
    names = modules(templates)
    open(os.path.join(src, 'TURBOC.CFG'), 'w', newline='').write(config)
    open(os.path.join(src, 'MODULES.RSP'), 'w', newline='').write(' &\r\n'.join('-+OBJS\\%s.obj' % n for n in names) + '\r\n')
    files = [(os.path.join(src, f), f) for f in ('TURBOC.CFG', 'MODULES.RSP')]
    for f in sorted(os.listdir(os.path.join(d, 'INCLUDE'))): source('INCLUDE/' + f, os.path.join(src, 'INCLUDE'), as_shipped)
    # the debugging version has these directories' names in its messages
    files += [(os.path.join(src, 'INCLUDE'), 'INCLUDE'), (os.path.join(lm.TC, 'INCLUDE'), 'BCINC')]
    files += [(source('SOURCE/%s.CPP' % n.upper(), src, as_shipped), 'SOURCE/%s.CPP' % n.upper()) for n in names]
    lines = ['MD OBJS'] + ['BCC %sSOURCE\\%s' % ('' if n == 'timer' or model == 'h' else '-WE ', n + ('' if n == 'timer' else '.cpp')) for n in names]
    lines.append('TLIB /0 %s @MODULES.RSP' % name)
    stage = [os.path.join(lm.TC, 'BIN', f) for f in ['TLIB.EXE', 'BCC.EXE'] + lm.EXTENDER]
    rc, log = lm.padlib.dosrun(work, files, lines, [name + '.LIB'], stage=stage, timeout=200, retries=1)
    data = lm.padlib.read(os.path.join(work, name + '.LIB'))
    if data is not None: open(os.path.join(out, name + '.LIB'), 'wb').write(data)
    for x in (work, src): shutil.rmtree(x, ignore_errors=True)
    return data, log


def build_dll(name, as_shipped=False):
    """{file: bytes} of BIDS.DLL or TCLASS.DLL and its import library, and the log"""
    templates = name == 'BIDS'
    d = os.path.join(lm.TC, 'CLASSLIB')
    out = os.path.join(lm.R, 'build', 'libs30')
    work, src = os.path.join(out, name + 'DLL_work'), os.path.join(out, name + 'DLL_in')
    for x in (work, src): shutil.rmtree(x, ignore_errors=True)
    os.makedirs(os.path.join(src, 'INCLUDE'))
    names = ['clasmain', 'tmplinst'] + modules(templates)[1:]
    first, lib = ['clasmain'] + (['babstary', 'bdict', 'bsortary', 'tmplinst'] if templates else ['abstarry', 'array', 'deque', 'dict', 'sortarry', 'stack']), IMPORTS[name]
    order = first + [n for n in names if n not in first and n != 'tmplinst']
    config = '-v- -D_CLASSDLL -D__DEBUG=0 -ml %s\r\n-c -nOBJS -IBCINC;include -D_BUILDRTLDLL\r\n' % ('-DTEMPLATES' if templates else '')
    open(os.path.join(src, 'TURBOC.CFG'), 'w', newline='').write(config)
    open(os.path.join(src, 'LINK.RSP'), 'w', newline='').write('LIB\\C0DL.OBJ+\r\n' + '+\r\n'.join('OBJS\\' + n for n in order) +
        '\r\n%s.DLL\r\n/C/c/x/Twd\r\nLIB\\CRTLDLL+\r\nLIB\\IMPORT+\r\nLIB\\MATHWL+\r\nLIB\\CWL\r\nSOURCE\\%s.DEF\r\n' % (name, name))
    files = [(os.path.join(src, f), f) for f in ('TURBOC.CFG', 'LINK.RSP')]
    for f in sorted(os.listdir(os.path.join(d, 'INCLUDE'))): source('INCLUDE/' + f, os.path.join(src, 'INCLUDE'), as_shipped)
    files += [(os.path.join(src, 'INCLUDE'), 'INCLUDE'), (os.path.join(lm.TC, 'INCLUDE'), 'BCINC')]
    files += [(source('SOURCE/%s.CPP' % n.upper(), src, as_shipped), 'SOURCE/%s.CPP' % n.upper()) for n in names]
    files.append((source('SOURCE/%s.DEF' % name, src, as_shipped), 'SOURCE/%s.DEF' % name))
    files += [(os.path.join(lm.TC, 'LIB', f), 'LIB/' + f) for f in ('C0DL.OBJ', 'CRTLDLL.LIB', 'IMPORT.LIB', 'MATHWL.LIB', 'CWL.LIB')]
    lines = ['MD OBJS'] + ['BCC -WDE SOURCE\\%s.cpp' % n for n in names]
    lines += ['TLINK @LINK.RSP', 'RC %s.DLL' % name, 'IMPLIB %s.LIB %s.DLL' % (lib, name)]
    stage = [os.path.join(lm.TC, 'BIN', f) for f in ['TLINK.EXE', 'IMPLIB.EXE', 'BCC.EXE'] + lm.EXTENDER] + [os.path.join(lm.TC, 'IDE', f) for f in ('RC.EXE', 'RCPP.EXE', 'RCPP.ERR')]
    outs = [name + '.DLL', lib + '.LIB']
    rc, log = lm.padlib.dosrun(work, files, lines, outs, stage=stage, timeout=200, retries=1)
    p = os.path.join(work, 'RUN.LOG')
    if os.path.exists(p): log = open(p, encoding='latin1').read()
    data = {f: lm.padlib.read(os.path.join(work, f)) for f in outs}
    for f, b in data.items():
        if b is not None: open(os.path.join(out, f), 'wb').write(b)
    for x in (work, src): shutil.rmtree(x, ignore_errors=True)
    return data, log


def contents(library):
    """what the linker finds in a .LIB file: the modules, and which name is in which of them"""
    index, blocks = struct.unpack('<IH', library[3:9])
    names = {}
    for b in range(index, index + blocks * 512, 512):
        block = library[b:b + 512]
        for place in filter(None, block[:37]):
            n = block[2 * place]
            names[block[2 * place + 1:2 * place + 1 + n]] = block[2 * place + 1 + n:2 * place + 3 + n]
    return library[:index], names


def check(names, jobs=4, as_shipped=False):
    """build and compare; how many differ"""
    if not os.path.isdir(os.path.join(lm.TC, 'CLASSLIB')):
        sys.exit("no toolchains/BC30/CLASSLIB, Borland's source of the class libraries: run scripts/setup-toolchains.py with --bc30 again")
    bad = 0
    dlls, names = [n for n in names if n in DLLS], [n for n in names if n not in DLLS]
    with ThreadPoolExecutor(jobs) as pool:
        made = pool.map(lambda n: build_dll(n[:-4], as_shipped), dlls)
        for name, (data, log) in zip(names, pool.map(lambda n: build(n, as_shipped), names)):
            want = lm.padlib.read(os.path.join(lm.TC, 'LIB', name + '.LIB'))
            if data is None:
                print('%s.LIB: did not build\n%s' % (name, log[-1500:])); bad += 1
            elif want is None:
                print('%s.LIB: %d bytes; the disks do not have it' % (name, len(data)))
            elif data == want:
                print("%s.LIB: byte-identical to the original, from Borland's source (SHA-256 %s)" % (name, hashlib.sha256(data).hexdigest()))
            else:
                bad += 1
                made, orig = dict(lm.rtl.lib_modules(os.path.join(lm.R, 'build', 'libs30', name + '.LIB'))), lm.library(name)
                print('%s.LIB: differs from the original: %d bytes, not %d; %s' % (name, len(data), len(want), '; '.join(
                    '%s (%s)' % (n, lm.compare(made[n], orig[n]) if n in made else 'missing') for n in orig if made.get(n) != orig[n]) or 'the modules are the same'))
        for name, (files, log) in zip(dlls, made):
            for f, data in files.items():
                want = lm.padlib.read(os.path.join(lm.TC, 'IDE' if f == name else 'LIB', f))
                if data is None:
                    print('%s: did not build\n%s' % (f, log[-1500:])); bad += 1
                elif data == want:
                    print("%s: byte-identical to the original, from Borland's source (SHA-256 %s)" % (f, hashlib.sha256(data).hexdigest()))
                elif f != name and contents(data) == contents(want):
                    print('%s: links the same as the original; the index of the names is in another order' % f)
                else:
                    print('%s: differs from the original: %d bytes, not %d' % (f, len(data), len(want))); bad += 1
    return bad


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('libraries', nargs='*', default=[k + 'S' for k in KINDS] + DLLS)
    ap.add_argument('--all-models', action='store_true')
    ap.add_argument('--as-shipped', action='store_true', help="build from the source as it is on the disks")
    ap.add_argument('-j', '--jobs', type=int, default=4)
    a = ap.parse_args()
    lm.new_version()
    os.makedirs(os.path.join(lm.R, 'build', 'libs30'), exist_ok=True)
    return 1 if check([k + m for k in KINDS for m in 'SCMLH'] if a.all_models else [n.upper() for n in a.libraries], a.jobs, a.as_shipped) else 0


if __name__ == '__main__':
    sys.exit(main())
