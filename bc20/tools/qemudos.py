"""Run a batch of DOS commands under FreeDOS in QEMU, headless.

For the programs DOSBox and emu2 cannot run: TKERNEL.EXE switches tasks through 286 task state
segments (a far jump to a TSS, descriptor type 1), which QEMU emulates and DOSBox-X does not.

    import qemudos
    r = qemudos.run(work, files, lines, outputs, timeout=60)
    r.finished, r.why, r.out[name] (bytes, or None when the program did not write it)

WORK is a scratch directory; FILES [(path, DOS name)] are put on C: (a directory is copied whole;
the DOS name may hold a directory, LIB/CS.LIB); LINES are the batch; OUTPUTS are read back
afterwards. Every session boots the FreeDOS 1.3 boot floppy (a copy: FDCONFIG.SYS and the batch
are replaced) with a 63 MB FAT16 hard disk, a 486, 8 MB, no drivers and no network, and a fixed
clock and file times, so two runs of one program write the same bytes. The last command writes
to QEMU's debug-exit port, which ends the session; a hung program is stopped after TIMEOUT
seconds, and r.why then has the screen's text.

    python3 tools/qemudos.py DIR ['COMMAND' ...]     run commands with DIR's files on C:

Needs qemu-system-i386 (EXHUME_QEMU names another), mtools, and the FreeDOS boot floppy that
scripts/setup-toolchains.py --freedos installs (docs/SETUP.md).

For programs with a full screen, that need keys while they run, there is ../td/tests/rundos.py. It uses the same machine: disks()
and machine() make it, fetch() reads its files."""
import os, re, shutil, struct, subprocess, sys, time

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
BOOT = os.path.join(ROOT, 'toolchains', 'FREEDOS', 'X86BOOT.IMG')
CLOCK = '1991-02-13T02:00:00'
STAMP = time.mktime((1991, 2, 13, 2, 0, 0, 0, 0, -1))
CYLINDERS, HEADS, SECTORS = 128, 16, 63
FIRST = SECTORS                                  # the partition's first sector
CONFIG = 'LASTDRIVE=Z\nFILES=40\nBUFFERS=20\n%sSHELL=A:\\FREEDOS\\BIN\\COMMAND.COM A:\\FREEDOS\\BIN /E:1024 /P=A:\\GO.BAT\n'
GO = '@echo off\nPATH C:\\;A:\\FREEDOS\\BIN\nC:\ncall RUN.BAT\nA:\\QEXIT.COM\n'
# mov ah,0Dh / int 21h (flush the disk) / mov dx,501h / xor ax,ax / out dx,al / jmp $-1
QEXIT = b'\xb4\x0d\xcd\x21\xba\x01\x05\x31\xc0\xee\xeb\xfd'


class Result:
    def __init__(self, finished, why, out, seconds):
        self.finished, self.why, self.out, self.seconds = finished, why, out, seconds


def qemu():
    return os.environ.get('EXHUME_QEMU') or shutil.which('qemu-system-i386')


def missing():
    """what is not installed (a message), or None"""
    if not qemu(): return 'QEMU is needed (qemu-system-i386 on the PATH, or EXHUME_QEMU)'
    if not shutil.which('mcopy'): return 'mtools is needed (mcopy, mformat)'
    if not os.path.exists(BOOT): return 'the FreeDOS boot floppy is needed: scripts/setup-toolchains.py --freedos (docs/SETUP.md)'
    return None


def _mtool(*cmd, check=True):
    r = subprocess.run(cmd, capture_output=True, text=True, env=dict(os.environ, MTOOLS_SKIP_CHECK='1'))
    if check and r.returncode:
        raise RuntimeError('%s: %s' % (' '.join(cmd[:4]), r.stderr.strip()))
    return r.returncode


def _disk(path):
    """an empty hard disk with one FAT16 partition; returns mtools' name for the partition"""
    total = CYLINDERS * HEADS * SECTORS
    mbr = bytearray(512)
    last = CYLINDERS - 1
    mbr[446:462] = struct.pack('<BBBBBBBBII', 0x80, 1, 1, 0, 6, HEADS - 1, SECTORS | (last >> 8) << 6, last & 255,
                               FIRST, total - FIRST)
    mbr[510:] = b'\x55\xaa'
    with open(path, 'wb') as f:
        f.truncate(total * 512)
        f.write(mbr)
    part = '%s@@%d' % (path, FIRST * 512)
    _mtool('mformat', '-i', part, '-h', str(HEADS), '-s', str(SECTORS), '-H', str(FIRST), '-T', str(total - FIRST), '::')
    return part


def _screen(p):
    """the text on the hung session's screen, and where the processor is; ends QEMU"""
    try:
        text = p.communicate(b'info registers\nxp /1000hx 0xb8000\nquit\n', timeout=10)[0].decode('latin1')
    except subprocess.TimeoutExpired:
        p.kill(); p.communicate()
        return ''
    cells = ''
    for l in text.splitlines():
        m = re.match(r'[0-9a-f]+: ((?:0x[0-9a-f]{4} ?)+)', l.strip())
        if m: cells += ''.join(chr(int(h, 16) & 0xFF) if 32 <= int(h, 16) & 0xFF < 127 else ' ' for h in m[1].split())
    rows = [cells[i:i + 80].rstrip() for i in range(0, len(cells), 80)]
    regs = re.findall(r'^(?:EIP=\w+|CS =\w+|TR =\w+|CR0=\w+)', text, re.M)
    return ' | '.join([r for r in rows if r][-6:] + [' '.join(regs)])


def disks(work, files, go=GO, config=''):
    """a new WORK with the machine's two disks: the boot floppy a.img, whose GO.BAT is GO and whose CONFIG.SYS has the lines CONFIG
    more, and the hard disk c.img with FILES. A path in FILES may be the bytes themselves. Returns mtools' name for drive C:"""
    bad = missing()
    if bad: sys.exit('qemudos: ' + bad)
    shutil.rmtree(work, ignore_errors=True)
    stage = os.path.join(work, 'c')
    os.makedirs(stage)
    for path, name in files:
        dst = os.path.join(stage, name)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        if isinstance(path, bytes): open(dst, 'wb').write(path)
        else: shutil.copytree(path, dst) if os.path.isdir(path) else shutil.copyfile(path, dst)
    def dos(name, text): open(os.path.join(work, name), 'wb').write(text.replace('\n', '\r\n').encode('latin1'))
    dos('FDCONFIG.SYS', CONFIG % (config + '\n' if config else ''))
    dos('GO.BAT', go)
    open(os.path.join(work, 'QEXIT.COM'), 'wb').write(QEXIT)
    for d, _, names in os.walk(stage):
        for n in names: os.utime(os.path.join(d, n), (STAMP, STAMP))
    floppy = os.path.join(work, 'a.img')
    shutil.copyfile(BOOT, floppy)
    for n in ('FDCONFIG.SYS', 'GO.BAT', 'QEXIT.COM'):
        _mtool('mcopy', '-o', '-i', floppy, os.path.join(work, n), '::/' + n)
    part = _disk(os.path.join(work, 'c.img'))
    names = [os.path.join(stage, n) for n in sorted(os.listdir(stage))]
    if names: _mtool('mcopy', '-s', '-m', '-i', part, *names, '::/')
    return part


def machine(monitor, memory=8, more=()):
    """QEMU's command line, to be started in the directory of the disks. MONITOR is where its monitor listens"""
    return [qemu(), '-machine', 'pc', '-cpu', '486', '-m', str(memory), '-display', 'none', '-nic', 'none', '-boot', 'a',
            '-rtc', 'base=%s,clock=vm' % CLOCK, '-no-reboot', '-monitor', monitor,
            '-device', 'isa-debug-exit,iobase=0x501,iosize=1',
            '-drive', 'file=a.img,format=raw,if=floppy', '-drive', 'file=c.img,format=raw,if=ide', *more]


def fetch(part, name, dst):
    """the file NAME of drive C: as bytes, by way of the file DST; None when there is none"""
    os.makedirs(os.path.dirname(os.path.abspath(dst)), exist_ok=True)
    if os.path.exists(dst): os.remove(dst)
    _mtool('mcopy', '-n', '-o', '-i', part, '::/' + name, dst, check=False)
    return open(dst, 'rb').read() if os.path.exists(dst) else None


def run(work, files, lines, outputs, timeout=60, config='', memory=8):
    """CONFIG: more lines for CONFIG.SYS"""
    work = os.path.abspath(work)
    batch = '\n'.join(['@echo off'] + list(lines) + ['echo done > DONE.TXT', '']).replace('\n', '\r\n').encode('latin1')
    part = disks(work, list(files) + [(batch, 'RUN.BAT')], config=config)
    t = time.time()
    p = subprocess.Popen(machine('stdio', memory), cwd=work, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    try:
        p.wait(timeout)
        said = p.communicate()[0].decode('latin1')
        why = '' if p.returncode == 1 else 'QEMU ended (%d): %s' % (p.returncode, said[-300:].strip())
    except subprocess.TimeoutExpired:
        why = 'timed out after %d s; screen: %s' % (timeout, _screen(p))
    out = {n: fetch(part, n, os.path.join(work, 'out', n)) for n in list(outputs) + ['DONE.TXT']}
    finished = out.pop('DONE.TXT') is not None and not why
    for n in ('a.img', 'c.img'): os.remove(os.path.join(work, n))
    return Result(finished, why or ('' if finished else 'the batch did not finish'), out, time.time() - t)


def main():
    if len(sys.argv) < 3: sys.exit(__doc__)
    import tempfile
    d = sys.argv[1]
    with tempfile.TemporaryDirectory() as tmp:
        lines = ['%s%s' % (l, '' if '>' in l else ' >> RUN.LOG') for l in sys.argv[2:]]
        r = run(os.path.join(tmp, 'q'), [(os.path.join(d, n), n) for n in os.listdir(d)], lines, ['RUN.LOG'])
        print((r.out['RUN.LOG'] or b'').decode('latin1').replace('\r\n', '\n'), end='')
        print('%s (%.1f s)' % ('finished' if r.finished else r.why, r.seconds))
        return 0 if r.finished else 1


if __name__ == '__main__':
    sys.exit(main())
