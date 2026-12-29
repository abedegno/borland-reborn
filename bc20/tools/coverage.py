"""Make bc20/COVERAGE.md: every file on the disks of Borland C++ 2.0, and whether its source is known.

    python3 bc20/tools/coverage.py                write bc20/COVERAGE.md again
    python3 bc20/tools/coverage.py --check        only say whether it is up to date (exit status 1 if not)
    python3 bc20/tools/coverage.py --disks PATH   read the list of files anew from the floppy images

The list of files (disk, archive, name, size, SHA-256) does not change: it is kept in COVERAGE.md itself, and
needs the images only once (a folder with DISK01.IMG .. DISK11.IMG, or with a folder of files for each; needs
unzip, and mtools for images). What changes is the last two columns. They are made from

  - the tables of bc20/README.md, and the READMEs of the directories: is a program there, and complete?
  - the kind of the file, for what Borland shipped as source and for data;
  - FOREIGN and BUILT below, for what no README says.

The files in toolchains/BC20 are checked against the list as well."""
import argparse, collections, hashlib, re, subprocess, sys, tempfile
from pathlib import Path


def repository():
    for p in Path(__file__).resolve().parents:
        if (p / 'toolchains').exists() or (p / 'scripts' / 'setup-toolchains.py').exists():
            return p
    sys.exit('coverage: not inside the repository')


ROOT = repository()
BC20 = ROOT / 'bc20'
OUT = BC20 / 'COVERAGE.md'

WORDS = [('source', 'the repository has source that rebuilds the file, or links the same (its README says which)'),
         ('partly', 'the repository has a part of the source, but does not build the file'),
         ('none', "Borland's, and there is no source here"),
         ('shipped', 'source that Borland shipped, or built from source on the same disks'),
         ('data', 'not a program: text, help, pictures, fonts, project files, import libraries'),
         ('Microsoft', "Microsoft's program, or probably so"),
         ('others', "another company's program")]

PROGRAMS = {'EXE', 'COM', 'DLL', 'OVY', 'SYS', 'BGI', 'LIB', 'OBJ', 'OVR'}
SOURCES = {'C', 'CPP', 'H', 'HPP', 'ASM', 'INC', 'ASI', 'MAC', 'PAS', 'PRO', 'RC', 'DLG', 'DEF', 'MAK', 'BAT', 'RSP',
           'CFG', 'HPJ', 'RTF', 'PH', 'TEM'}
# what bc20/README.md says in a sentence only
FOREIGN = {'HC.EXE': ('Microsoft', 'the help compiler'), 'RC.EXE': ('Microsoft', 'the resource compiler'),
           'RCPP.EXE': ('Microsoft', 'its preprocessor'), 'WRT.EXE': ('others', 'Whitewater Resource Toolkit'),
           'UNZIP.EXE': ('others', 'PKWARE')}
# programs whose source is on the disks: (archive, name) to the place
BUILT = [('', r'C0\w+\.OBJ', 'C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/'),
         ('CLASSLIB', r'TCLASSS\.LIB', 'CLASSSRC.ZIP'),
         ('TDEXMPL', r'.*\.EXE', 'the same archive'), ('TDWEXMPL', r'.*\.EXE', 'the same archive'),
         ('TFEXMPL', r'.*\.(EXE|OVR)', 'the same archive'), ('WEXAMPLE', r'.*\.DLL', 'the same archive'),
         ('IDE', r'(GREP2MSG|TASM2MSG)\.EXE', None), ('WBIN', r'(IMPL2MSG|RC2MSG)\.EXE', None)]
# the libraries of rtl/README.md's table
LIBRARIES = r'(C[SCMLH]|CWIN[SCML]|MATH[SCMLH]|OLDSTRM[SCMLH]|EMU|FP87|GRAPHICS|OVERLAY)\.LIB|WILDARGS\.OBJ'


def read_disks(path):
    """[disk, archive, name, size, hash] of every file; the parts of a split archive are joined"""
    path = Path(path).expanduser()
    disks = {}
    with tempfile.TemporaryDirectory() as tmp:
        for p in sorted(path.iterdir()):
            m = re.match(r'DISK0*(\d+)', p.name.upper())
            if not m:
                continue
            d = p
            if p.is_file():
                d = Path(tmp) / p.stem
                d.mkdir()
                subprocess.run(['mcopy', '-s', '-n', '-o', '-i', str(p), '::*', str(d)], check=True, capture_output=True)
            disks[int(m[1])] = {f.name.upper(): f.read_bytes() for f in sorted(d.iterdir()) if f.is_file()}
    if len(disks) != 11:
        sys.exit(f'coverage: {len(disks)} disks in {path}, 11 expected')
    rows, parts = [], collections.defaultdict(dict)

    def add(disk, archive, name, data):
        rows.append([disk, archive, name.upper(), len(data), hashlib.sha256(data).hexdigest()[:12]])

    def unpack(disk, archive, data):
        # unzip: Python has no method for these archives' older compression
        with tempfile.TemporaryDirectory() as tmp:
            z = Path(tmp) / 'A.ZIP'
            z.write_bytes(data)
            r = subprocess.run(['unzip', '-qq', '-o', str(z), '-d', tmp + '/files'], capture_output=True, text=True)
            if r.returncode > 1:
                sys.exit(f'coverage: unzip {archive}: {r.stderr.strip()}')
            for f in sorted((Path(tmp) / 'files').rglob('*')):
                if f.is_file():
                    add(disk, archive, f.name, f.read_bytes())

    for n, files in sorted(disks.items()):
        for name, data in files.items():
            stem, _, ext = name.partition('.')
            if ext == 'ZIP':
                unpack(str(n), stem, data)
            elif re.fullmatch(r'CA\d', ext):
                parts[stem][ext] = (n, data[4:])
            else:
                add(str(n), '', name, data)
    for stem, p in parts.items():
        ordered = [p[k] for k in sorted(p)]
        unpack(', '.join(str(n) for n in sorted({n for n, _ in ordered})), stem, b''.join(d for _, d in ordered))
    return rows


def read_list():
    if not OUT.exists():
        sys.exit('coverage: no bc20/COVERAGE.md yet: use --disks')
    rows = []
    for l in OUT.read_text().splitlines():
        m = re.match(r'\| ([\d, ]+) \| (\w*) ?\| `([^`]+)` \| ([\d,]+) \| `(\w+)` \|', l)
        if m:
            rows.append([m[1], m[2], m[3], int(m[4].replace(',', '')), m[5]])
    return rows


def table_files(cell):
    """the files a table's cell names: `A.EXE`, and `A.EXE`/`.OVY`"""
    found = []
    for n in re.findall(r'`([^`]+)`', cell):
        if n.startswith('.') and found:
            found.append(found[-1].split('.')[0] + n.upper())
        elif re.fullmatch(r'[\w&]+\.\w{3}', n):
            found.append(n.upper())
    return found


def readmes():
    """{file: (word, where)} from the READMEs"""
    known = {}
    for l in (BC20 / 'README.md').read_text().splitlines():
        cells = [c.strip() for c in l.strip().strip('|').split(' | ')]
        link = re.match(r'\[`?(\w+)/', cells[0])
        if not link or len(cells) < 3:
            continue
        status = cells[-1]
        word = ('source' if re.match(r'Complete|Rebuilds byte-identical', status) else
                'Microsoft' if 'Microsoft' in status else 'partly')
        for f in table_files(cells[1]):
            known.setdefault(f, (word, link[1] + '/'))
        if link[1] == 'rtl':
            known.setdefault('rtl', (word, 'rtl/'))
    # directories that the table does not have yet: the program is in the README's title or first lines
    for r in sorted(BC20.glob('*/README.md')):
        text = r.read_text()
        where = r.parent.name + '/'
        # a table with a row for each file
        for l in text.splitlines():
            m = re.match(r'\| `(\w+\.BGI)` \|(.*)', l)
            if m:
                known[m[1]] = ('source' if '**byte-identical**' in m[2] else 'partly', where)
        # the title's programs, or `NAME.EXE` in the first paragraph with the directory's own name
        title = text.splitlines()[0]
        names = set(re.findall(r'\b([A-Z0-9]+\.(?:EXE|COM|DLL|SYS|OVY))\b', title))
        first = '\n'.join(text.splitlines()[:6])
        names |= {n for n in re.findall(r'\b([A-Z0-9]+\.(?:EXE|OVY))\b', first)
                  if n.split('.')[0].lower() == r.parent.name}
        for n in names:
            known.setdefault(n, ('source' if '**byte-identical**' in text else 'partly', where))
    return known


def judge(row, known):
    disk, archive, name, *_ = row
    ext = name.rpartition('.')[2] if '.' in name else ''
    if name in FOREIGN:
        return FOREIGN[name]
    for a, pattern, where in BUILT:
        if a in ('', archive) and re.fullmatch(pattern, name):
            return ('shipped', where) if where else ('source', known.get(name, ('', 'msgfilters/'))[1])
    if ext not in PROGRAMS:
        return ('shipped', '') if ext in SOURCES else ('data', '')
    if name == 'IMPORT.LIB':
        return 'data', 'an import library: names and numbers, no code'
    if re.fullmatch(LIBRARIES, name):
        return known.get('rtl', ('none', ''))
    return known.get(name, ('none', ''))


def installed(rows):
    """what toolchains/BC20 has that the list does not, or with other bytes"""
    top = ROOT / 'toolchains' / 'BC20'
    have = {(r[2], r[4]) for r in rows}
    names = {r[2] for r in rows}
    if not top.exists():
        return ['toolchains/BC20 is not installed: not compared']
    bad = []
    for f in sorted(top.rglob('*')):
        if f.is_file() and not f.name.startswith('.'):
            n = f.name.upper()
            if (n, hashlib.sha256(f.read_bytes()).hexdigest()[:12]) not in have:
                bad.append(f'{f.relative_to(top)}: ' + ('other bytes than on the disks' if n in names else 'not on the disks'))
    return bad


def page(rows):
    known = readmes()
    judged = [(r, *judge(r, known)) for r in rows]
    count, size = collections.Counter(), collections.Counter()
    seen = set()
    for r, word, _ in judged:
        if (r[2], r[4]) not in seen:            # a file that is there twice counts once
            seen.add((r[2], r[4]))
            count[word] += 1
            size[word] += r[3]
    out = ['# What Borland C++ 2.0 consists of, and what of it has a source here', '',
           'Every file on the eleven disks (3.5", 720K), the archives unpacked. `tools/coverage.py` makes this page from the',
           'READMEs of this directory: do not edit it, run the script. The same file in two archives counts once in the',
           'first table.', '',
           '| Word | Files | Bytes | |', '|---|---:|---:|---|']
    out += [f'| {w} | {count[w]} | {size[w]:,} | {t} |' for w, t in WORDS]
    out += ['', '## What is left', '', '| File | Bytes | | |', '|---|---:|---|---|']
    listed = set()
    for r, word, where in judged:
        if word in ('none', 'partly') and r[2] not in listed:
            listed.add(r[2])
            link = f'[`{where}`]({where})' if where else ''
            out.append(f'| `{r[2]}` | {r[3]:,} | {word} | {link} |')
    if not listed:
        out.append('| nothing | | | |')
    out += ['', '## All files', '', 'SHA-256: the first 12 digits. Archives that are split over several disks have all their numbers.', '',
            '| Disk | Archive | File | Bytes | SHA-256 | | Where |', '|---|---|---|---:|---|---|---|']
    for (disk, archive, name, n, sha), word, where in judged:
        link = f'[`{where}`]({where})' if re.fullmatch(r'\w+/', where) else where
        out.append(f'| {disk} | {archive} | `{name}` | {n:,} | `{sha}` | {word} | {link} |')
    return '\n'.join(out) + '\n'


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n\n')[0])
    ap.add_argument('--check', action='store_true')
    ap.add_argument('--disks', metavar='PATH')
    a = ap.parse_args()
    rows = read_disks(a.disks) if a.disks else read_list()
    text = page(rows)
    problems = installed(rows)
    for p in problems:
        print('note:', p)
    old = OUT.read_text() if OUT.exists() else ''
    if a.check:
        print('bc20/COVERAGE.md is ' + ('up to date' if old == text else 'old: run bc20/tools/coverage.py'))
        return 0 if old == text else 1
    OUT.write_text(text)
    print(f'bc20/COVERAGE.md: {len(rows)} files' + ('' if old != text else ', no change'))
    return 0


if __name__ == '__main__':
    sys.exit(main())
