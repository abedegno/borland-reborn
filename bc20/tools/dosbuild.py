"""dosbuild.py: assemble and link in headless DOS for the bc20 build and generator scripts.

    assemble(files, out, opts='/ml', listing=True)  TASM 2.51 on each file; returns {stem: obj}
    link(objs, out, cmd, linker='BC20', extra=())    TLINK (BC20: 4.0, TC201: 2.0) with CMD,
                                                     e.g. 'C0L {objs},TL,TL,CLI'; returns the EXE
    listing(path)                                    a TASM listing's lines as
                                                     (address, offset, bytes, wild, text)

Every run goes through Exhume's tools/dosrun.mjs; a failed run prints its RUN.LOG and raises
DosError. A long object list goes to TLINK through a response file (DOS command lines end at
127 characters)."""
import os, re, shutil, subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
TC = os.path.join(ROOT, 'toolchains')
DOSRUN = os.path.join(ROOT, 'exhume', 'tools', 'dosrun.mjs')
LINKERS = {'BC20': os.path.join(TC, 'BC20', 'BIN', 'TLINK.EXE'), 'TC201': os.path.join(TC, 'TC201', 'BIN', 'TLINK.EXE')}


class DosError(Exception):
    pass


def run(out, args, timeout=1800):
    shutil.rmtree(out, ignore_errors=True)
    r = subprocess.run(['node', DOSRUN, out, '-t', str(timeout)] + args, capture_output=True, text=True)
    log = os.path.join(out, 'RUN.LOG')
    return open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr


def assemble(files, out, opts='/ml', listing=True):
    args = ['-f', os.path.join(TC, 'BC20', 'BIN', 'TASM.EXE')]
    stems = []
    for f in files:
        stem = os.path.basename(f).rsplit('.', 1)[0].upper(); stems.append(stem)
        args += ['-f', f + '=' + stem + '.ASM', '-c', 'TASM %s%s %s.ASM' % ('/l ' if listing else '', opts, stem),
                 '-O', stem + '.OBJ'] + (['-O', stem + '.LST'] if listing else [])
    log = run(out, args)
    objs = {s: os.path.join(out, s + '.OBJ') for s in stems}
    if not all(os.path.exists(o) for o in objs.values()):
        raise DosError(log)
    return objs, log


def link(objs, out, cmd, linker='BC20', extra=()):
    """CMD names the objects as {objs}; they go in a response file when the line gets long"""
    args = ['-f', LINKERS[linker]]
    for o in objs:
        args += ['-f', o]
    for e in extra:
        args += ['-f', e]
    stems = [os.path.basename(o)[:-4] for o in objs]
    line = cmd.format(objs=' '.join(stems))
    if len(line) > 110:
        os.makedirs(out + '.rsp', exist_ok=True)
        rsp = os.path.join(out + '.rsp', 'LINK.RSP')
        head, tail = cmd.split('{objs}')
        open(rsp, 'w', newline='\r\n').write(head + ' +\n'.join(stems) + tail + '\n')
        args += ['-f', rsp, '-c', 'TLINK @LINK.RSP']
    else:
        args += ['-c', 'TLINK ' + line]
    exe = line.split(',')[1].strip() if ',' in line else stems[0]
    args += ['-O', exe + '.EXE', '-O', exe + '.MAP']
    log = run(out, args)
    path = os.path.join(out, exe + '.EXE')
    if not os.path.exists(path):
        raise DosError(log)
    return path, log


LST = re.compile(r'^\s*\d+\s+([0-9A-F]{4})\s\s(.*)$')
MARK = re.compile(r';@([0-9A-F]{5})\s*$')


def listing(path):
    """(image address from the ;@ mark, listing offset, assembled bytes, wild flags, text) for
    every marked line of a TASM listing. Words are little-endian; a byte or word with a letter
    after it (r, s, e) is a fixup and wild; dup lines carry no bytes."""
    out = []
    for l in open(path, encoding='latin1'):
        m = LST.match(l.rstrip('\r\n'))
        if not m:
            continue
        mk = MARK.search(l)
        if not mk:
            continue
        field = m.group(2)[:24].replace(':', ' ')
        bs = []; wild = []
        if '*(' not in m.group(2):
            for tok in field.split():
                t = re.match(r'^([0-9A-F]+)([a-z+]?)$', tok)
                if not t or len(t.group(1)) not in (2, 4):
                    break
                v = t.group(1); w = bool(t.group(2))
                if len(v) == 2:
                    bs.append(int(v, 16)); wild.append(w)
                else:
                    bs += [int(v[2:], 16), int(v[:2], 16)]; wild += [w, w]
        out.append((int(mk.group(1), 16), int(m.group(1), 16), bytes(bs), wild, l.rstrip()))
    return out
