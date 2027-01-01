"""Compile the sources of the IDE's own code and require that their segments equal BC.EXE's: code, every address, _DATA, the order of the stubs.

    ../../.venv/bin/python tools/idecheck.py [--home MIRROR] [-u] [-q] [-n] [-d OFFSET|all] [FILE.C ...]

With no file: all of src/ and the linker in ../tlink/src/core, and ide-matched.txt must list exactly these files; then the names are checked too (tools/idenames.py).
-u  writes new names to ide-symbols.tsv, places in _DATA and _BSS to ide-dgroup.tsv and the file to ide-matched.txt, when the file is equal
-d  shows the difference of one function, or of all; -n compares the last build again; -q shows one line for a file
--home  the sources and tables of a private mirror (tools/idemirror.py). -u then writes there.

A source begins with
    /* target: ovr181 */                    the segment, by tools/idelist.py; `/* also target: ... */` for more
    /* target: ovr146_0000 */               only a part of the segment: its first offset, and the next line
    /* part: 0000-02A3 */                   from here to before there
    /* opts: -mm -p -Y -O -d */
An .ASM file is checked by tools/ideasm.py, one with data in its code segment (`-zT` in its opts) by tools/idedata.py. Exit status 0: all equal."""
from ideimage import *
import contextlib, glob, importlib, io

# sources that another program has too: the linker is TLINK's core, with IFDEF IDE
OUTSIDE = [os.path.join('..', 'tlink', 'src', 'core', f + '.ASM') for f in (
    'TLSTART PASS1 PASS2 DEBUGINF POOLS LINK SUPPORT TEXTOUT NEWEXE DEFFILE IDEHOST LASTERR REPORT TLDATA').split()]
# folders of src/ besides include/
FOLDERS = ['debugger', 'dialogs', 'editor', 'eval', 'float', 'help', 'keys', 'main', 'make', 'overlay', 'pages',
           'project', 'screen', 'symbols', 'texts', 'tools', 'transfer', 'windows']
# the overlay manager's data. Not equal yet by this check, for bytes that only a link can show; not counted
OPEN = ['OVRDAT.ASM',    # seg112:01A2, an offset that the check counts from the group
        'OVRDATA.ASM']   # seg112:0120, the int 3Fh that TLINK fills in

# sources of BCX.OVY alone, the IDE for protected mode: bc20/bcx checks them
ONLY_BCX = ['LONGTEXT.C']


def special(path):
    """the module that checks a file which is not C code, or None"""
    t = open(path, encoding='latin1').read(4000)
    asm = path.upper().endswith('.ASM')
    name = 'idedata' if asm and '; only data' in t else 'ideasm' if asm else 'idedata' if re.search(r'opts:.* -zT', t) else None
    if name and not os.path.exists(os.path.join(TOOLS, name + '.py')):
        sys.exit('%s needs tools/%s.py, which is not there yet' % (path, name))
    return name and importlib.import_module(name)


def main(a):
    home = take_home(a); flag = lambda x: x in a and (a.remove(x) or True)
    update, quiet, nobuild = flag('-u'), flag('-q'), flag('-n'); show = ()
    if '-d' in a:
        i = a.index('-d'); show = a[i + 1].split(','); del a[i:i + 2]
    if any(x[0] == '-' for x in a):
        sys.exit(__doc__)
    im = load(home=home); p = im.program
    files = a or [f for d in FOLDERS for f in sorted(glob.glob(p.path('src', d, '*.C')) + glob.glob(p.path('src', d, '*.ASM')))
                  if os.path.basename(f) not in OPEN + ONLY_BCX] + [
        os.path.join(os.path.dirname(TOOLS), f) for f in OUTSIDE]
    plain = [f for f in files if not special(f)]
    built = {} if nobuild or not plain else multiseg.build(p.config(), [os.path.abspath(f) for f in plain])
    asm = [f for f in files if getattr(special(f), '__name__', '') == 'ideasm']
    if len(asm) > 1:
        importlib.import_module('ideasm').prepare(asm, im)
    good, bad, size = [], [], 0
    for f in files:
        said = io.StringIO(); im.checked = 0; stem = p.config().stem(f)
        with contextlib.redirect_stdout(said):
            if f not in plain:
                ok = special(f).check(f, im, update)
            else:
                fine, messages = built.get(stem, (True, []))
                print('\n'.join(messages))
                ok = fine and multiseg.run(f, segments(f), show, True, False, im, update)
        n = sum(len(part(im, f)[0].code if '_' in t else im.segs[im.index(t)].code) for t in segments(f)) if ok else 0
        n = im.checked if ok and im.checked else n              # a module that is only a part of its segment
        size += n; (good if ok else bad).append(os.path.basename(f))
        if ok and update:
            new = p.keep(stem)
            if new and not quiet:
                print('   new: ' + ', '.join('%s %s' % z for z in sorted(new.items())))
        print('%-14s %-24s %5s  %s' % (os.path.basename(f), ' '.join(segments(f)), n or '', 'equal' if ok else 'DIFFERS'))
        if not quiet or not ok:
            print('\n'.join('    ' + l for l in said.getvalue().splitlines() if l.strip()))
    m = p.path('ide-matched.txt'); listed = set(open(m).read().split()) if os.path.exists(m) else set()
    if update and set(good) - listed:
        listed |= set(good); open(m, 'w').write(''.join(x + '\n' for x in sorted(listed)))
    if not a:
        if listed != {os.path.basename(f) for f in files}:
            print('ide-matched.txt and src/ have not the same files:', *sorted(listed ^ {os.path.basename(f) for f in files})); bad.append('ide-matched.txt')
        import idenames
        if idenames.conflicts(p):
            bad.append('ide-symbols.tsv')
    print('%d of %d files equal, %d bytes%s' % (len(good), len(files), size, '; NOT: ' + ' '.join(bad) if bad else ''))
    if not a:
        print('open, not checked: ' + ' '.join(OPEN))
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
