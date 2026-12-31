"""Make the start-up module and the two libraries that TDW.EXE was linked with, and compare its segment 1 with them.

    ../../.venv/bin/python tools/library.py [--keep] [--spoil OFFSET] [-v]

Everything goes to build/lib: C0WM.OBJ, NEARHEAP.OBJ, CWINM.LIB and CM.LIB. --keep uses what is there already; --spoil changes one byte of the
code from the libraries, which the comparison must find; -v lists the modules.

C0WM.OBJ    Borland C++ 2.0's C0W.ASM without what the older one that TDW.EXE has did not have yet (STARTUP below)
NEARHEAP.OBJ  Turbo Debugger's own malloc() (../tdconvrt/rtl/NEARHEAP.ASM). Here it calls brk() and sbrk() in another segment
CWINM.LIB   Borland C++ 2.0's, with FIRST in front, in the order that TDW.EXE has. HEAP is an older one (src/lib) and so is
            IOCTL (../wrsetup/rtl); EXIT has the released source. The three are compiled with TDW's own compiler
CM.LIB      Borland C++ 2.0's, with OPEN and VPRINTER of Turbo C++ 1.01, and with AGAIN compiled anew: the released source of
            ../rtl (IOERROR: src/lib), but a compiler with one change alone, the first of windows.py's, which decides between two
            variables that are equally good for a register. So Borland had compiled its library with a later build than the
            released one, or an earlier; which, the code does not say

TPROFW.EXE of Borland C++ 3.0 has the same library and shows more of its modules (tools/link_windows.py of ../../bc30/td proves them):
CWINM.LIB   ABORT, and SETARGV, ERREXIT and SIGNAL of src/lib, by a third compiler: the program's own without the second of windows.py's
            changes and without the sixth of setup.py's. SETENV, SETENVRN and SETARGV0 (LATER) were not in it yet
CM.LIB      FFLUSH and PUTC of Turbo C++ 1.01; CTIME from its source, compiled anew, and FSEEK of src/lib

Segment 1 is C0WM, NEARHEAP, then REALCVT.C and XCVT.C of the program (PROGRAM below), then the library's: of CWINM.LIB first, then of
CM.LIB, each in the library's order. The comparison lays out the code in this way. An address that the linker fills in is not
compared (that is for the comparison of the whole file); everything else is, and so is the place of each module."""
import os, re, shutil, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
ROOT = os.path.abspath(os.path.join(R, '..', '..'))
sys.path[:0] = [os.path.join(R, '..', 'tools'), os.path.join(ROOT, 'scripts'), os.path.join(ROOT, 'exhume', 'tools'),
                os.path.join(R, '..', 'wrsetup', 'tools')]
import padlib, interim_rtl as rtl, windows
import neimage
from fixups import fixups

TC = os.path.join(ROOT, 'toolchains')
OUT = os.path.join(R, 'build', 'lib')
RTL = os.path.join(R, '..', 'rtl', 'lib')

FIRST = ['IOCTL', 'REALCVT', 'ABORT', 'SETARGV', 'HEAP', 'EXIT', 'ERREXIT', 'SIGNAL', 'F_SCOPY', 'N_SCOPY', 'INTDOS']
WINDOWS = {'IOCTL': '../wrsetup/rtl/IOCTL.C', 'HEAP': 'src/lib/HEAP.C', 'EXIT': '../rtl/lib/clib/EXIT.C'}      # the program's compiler
WINDOWS.update((n, '../rtl/lib/win/%s.C' % n) for n in ('ABORT',))
WINDOWS.update((n, 'src/lib/%s.C' % n) for n in ('SETARGV', 'ERREXIT', 'SIGNAL'))
LATER = ['SETENV', 'SETENVRN', 'SETARGV0']                  # this library did not have them yet: SETARGV.C does their work, and SETENVP of CM.LIB
TC101 = ['OPEN', 'VPRINTER', 'FFLUSH', 'PUTC']
OLD_ENTRY = ('EXIT', 'ABORT')      # with -W, not -WE
AGAIN = {n: '../rtl/lib/clib/%s.C' % n for n in ('INTDOS', 'SPRINTF', 'STRTOK', 'ATOL', 'LTOA', 'MEMSET', 'MOVMEM', 'ACCESS', 'CTIME', 'FOPEN', 'FPRINTF', 'SETBUF', 'TELL', 'TMPNAM')}
AGAIN['IOERROR'] = 'src/lib/IOERROR.C'; AGAIN['CREAT'] = 'src/lib/CREAT.C'; AGAIN['FSEEK'] = 'src/lib/FSEEK.C'

# what the program itself puts between the start-up module and the library: (place in segment 1, end, name)
PROGRAM = [(0x409, 0x639, 'REALCVT, XCVT')]
# the library's modules in segment 1; the linker takes from a library only what is needed
USED_WINDOWS = ['IOCTL', 'HEAP', 'EXIT', 'F_SCOPY', 'N_SCOPY', 'INTDOS']         # the program has a REALCVT of its own
USED_C = '''ATEXIT CLOSE GETDATE SPRINTF STRNCAT STRRCHR STRTOK WRITE XCLOSE ABS ATOL BDOS BDOSPTR BIOSEQU CHDIR CHMODA CLOSEA CREAT
FINDFIRS GETCURDI GETDTA GETFTIME INPORT IOERROR LSEEK LTOA MEMCMP MEMCPY MEMSET MOVEDATA MOVMEM OPEN OPENA OUTPORT READ READA
RENAME SEGREAD SETDTA SETJMP STRCAT STRCHR STRCMP STRCPY STRICMP STRLEN STRNCMP STRNCPY UNLINK VPRINTER WRITEA
F_LXMUL H_LDIV H_LLSH H_LRSH H_LURSH H_SPUSH N_LXMUL'''.split()
END = 0x1BBF                                                # TABPAGES.C begins at the next paragraph or word


# the lines of C0W.ASM that the older start-up module has in another way, or not at all
STARTUP = [
    ('''                jnz     @@InitOK
                jmp     @@Fail
@@InitOK:
''', '''                jz      @@Fail
'''),
    ('''                mov     ah, 30h
                int     21h
                mov     __version, ax   ; save minor and major revision
''', ''),
    ('''                test    dx,04h          ; WF_8087 = 0x0400
                jz      @@no8087
                mov     __8087, 1
@@no8087:
''', ''),
    ('''                mov     ax,ds
                mov     es,ax
                mov     si,offset DGROUP:InitStart''', '''                mov     ax,IGROUP
                mov     es,ax
                mov     si,offset IGROUP:InitStart'''),
    ('mov     di,offset DGROUP:InitEnd', 'mov     di,offset IGROUP:InitEnd'),
    ('''                mov     ax,ds
                mov     es,ax
                mov     si,offset DGROUP:ExitStart''', '''                mov     ax,EGROUP
                mov     es,ax
                mov     si,offset EGROUP:ExitStart'''),
    ('mov     di,offset DGROUP:ExitEnd', 'mov     di,offset EGROUP:ExitEnd'),
    # its data end with the time of the start. The debugger has a variable __8087 of its own (DLLS.C)
    ('''                public __8087
__8087          dw      0
''', ''),
    ('''                public __version
__version       label word
                public __osversion
__osversion     label word
                public __osmajor
__osmajor       db      0
                public __osminor
__osminor       db      0
                public __osmode         ; Used for OS/2 protected mode by MS, 
__osmode        db      0               ; currently set to 0 under Windows
''', ''),
    ('''CopyRight       db      'Turbo C++ - Copyright 1990 Borland Intl.',0
''', ''),
]


# the older start-up module had groups of their own for the tables of functions, and these in front of the data, as in Turbo C++ 1.01's
# C0.ASM: both tables are empty in TDW.EXE, and their offsets are 0 there
TABLES = ',_INIT_,_INITEND_,_EXIT_,_EXITEND_'


def rules():
    t = open(windows.tool('RULES.ASI', 'STARTUP'), encoding='latin1', newline='').read()
    i = t.index('_INIT_          SEGMENT'); j = t.index('IFNDEF __HUGE__', i); segments = t[i:j]; t = t[:i] + t[j:]
    i = t.index('IFDEF __WINDOWS__\r\nNULL'); t = t[:i] + segments + t[i:]
    i = t.index('IFDEF __WINDOWS__\r\n\r\n  IFDEF  __HUGE__'); j = t.index('ENDIF', i); assert t[i:j].count(TABLES) == 2
    return t[:i] + 'IGROUP GROUP _INIT_,_INITEND_\r\nEGROUP GROUP _EXIT_,_EXITEND_\r\n' + t[i:j].replace(TABLES, '') + t[j:]


NEARHEAP = '../tdconvrt/rtl/NEARHEAP.ASM'
NEAR_CALLS, FAR_CALLS = '___brk:NEAR, ___sbrk:NEAR', '___brk:FAR, ___sbrk:FAR'


def even(raw):
    """F_SCOPY with its code at an even place. TDW.EXE has a byte in front of it, and the released object does not ask for that. So the
    one that Borland linked was another, but its code is the same"""
    raw = bytearray(raw); p = 0
    while raw[p] != 0x98:                                   # the first segment record is that of the code
        p += 3 + raw[p + 1] + 256 * raw[p + 2]
    assert raw[p + 3] == 0x28; raw[p + 3] = 0x48
    end = p + 2 + raw[p + 1] + 256 * raw[p + 2]; raw[end] = -sum(raw[p:end]) & 0xFF
    return bytes(raw)


def for_the_loader(raw, helper):
    """HEAP.OBJ with the fixup of its call of HELPER as one that the loader does (location 5, not 1). TDW.EXE has a relocation there, which
    no other call of its kind has: so the compiler that made Borland's library wrote it, and ours do not. The code is the same"""
    raw = bytearray(raw); p = 0; names = ['']
    while p < len(raw):
        kind, end = raw[p], p + 3 + raw[p + 1] + 256 * raw[p + 2]; q = p + 3
        if kind == 0x8C:
            while q < end - 1:
                names.append(raw[q + 1:q + 1 + raw[q]].decode('latin1')); q += raw[q] + 2
        elif kind == 0x9C:                                  # our compilers write no threads: place (2), method, target, and the displacement
            while q < end - 1:
                at, method = q, raw[q + 2]; assert raw[q] & 0x80 and not method & 0x88
                q += 3 + (method >> 4 < 3) + 1 + (0 if method & 4 else 2)
                target = raw[at + 3 + (method >> 4 < 3)]
                if raw[at] >> 2 & 0x1F == 1 and method & 3 == 2 and names[target] == helper:
                    raw[at] += 4 << 2; raw[end - 1] = -sum(raw[p:end - 1]) & 0xFF
                    return bytes(raw)
        p = end
    sys.exit('no call of ' + helper)


def startup():
    t = windows.startup().decode('latin1').replace('\r\n', '\n')
    for old, new in STARTUP:
        assert t.count(old) == 1, old
        t = t.replace(old, new)
    return t.replace('\n', '\r\n').encode('latin1')


def switches(path, windows_line):
    t = open(path, encoding='latin1').read()
    m = windows_line and re.search(r'/\* windows: (.*?) \*/', t) or re.search(r'/\* opts: (.*?) \*/', t)
    return m[1]


def make():
    shutil.rmtree(OUT, ignore_errors=True); os.makedirs(os.path.join(OUT, 'M'))
    win = dict(rtl.lib_modules(os.path.join(TC, 'BC20', 'LIB', 'CWINM.LIB')))
    new = dict(rtl.lib_modules(os.path.join(TC, 'BC20', 'LIB', 'CM.LIB')))
    old = dict(rtl.lib_modules(os.path.join(TC, 'TC101', 'LIB', 'CM.LIB')))
    # the second compiler: the first of the three changes alone
    bcc = bytearray(open(windows.tool('BCC.EXE'), 'rb').read()); at, was, now = windows.CHANGES[0]
    assert bcc[at] == int(was, 16); bcc[at] = int(now, 16); open(os.path.join(OUT, 'BCCLIB.EXE'), 'wb').write(bcc)
    # and a third for the start-up group under Windows: the program's own without the second of windows.py's changes and without the sixth of setup.py's
    import importlib.util
    spec = importlib.util.spec_from_file_location('tdw_setup', os.path.join(R, 'tools', 'setup.py')); rules_of = importlib.util.module_from_spec(spec); spec.loader.exec_module(rules_of)
    bcc = bytearray(open(os.path.join(R, 'build', 'toolchain', 'BCC.EXE'), 'rb').read())
    for at, was, now in [windows.CHANGES[1]] + rules_of.INTERRUPT_RULE:
        was, now = bytes.fromhex(was), bytes.fromhex(now); assert bcc[at:at + len(now)] == now; bcc[at:at + len(now)] = was
    open(os.path.join(OUT, 'BCCWIN.EXE'), 'wb').write(bcc)
    open(os.path.join(OUT, 'C0W.ASM'), 'wb').write(startup())
    open(os.path.join(OUT, 'RULES.ASI'), 'w', encoding='latin1', newline='').write(rules())
    t = open(os.path.join(R, NEARHEAP), encoding='latin1').read(); assert t.count(NEAR_CALLS) == 1
    open(os.path.join(OUT, 'NEARHEAP.ASM'), 'w', encoding='latin1', newline='\r\n').write(t.replace(NEAR_CALLS, FAR_CALLS))
    win['F_SCOPY'] = even(win['F_SCOPY'])
    order = {'W': FIRST + [n for n in win if n not in FIRST + LATER and not n.startswith('NOTIMP')], 'C': list(new)}   # NOTIMP: stubs
    files = [(windows.tool('', 'INCLUDE').rstrip('/'), 'INCLUDE'), (os.path.join(OUT, 'RULES.ASI'), 'RULES.ASI'),
             (windows.tool('TLIB.EXE'), 'TLIB.EXE'), (os.path.join(OUT, 'C0W.ASM'), 'C0W.ASM'), (os.path.join(OUT, 'NEARHEAP.ASM'), 'NEARHEAP.ASM'), (os.path.join(OUT, 'BCCLIB.EXE'), 'BCCLIB.EXE'), (os.path.join(OUT, 'BCCWIN.EXE'), 'BCCWIN.EXE'),
             (os.path.join(OUT, 'M'), 'M')]
    inc = os.path.join(RTL, 'include')
    files += [(os.path.join(inc, f), 'LIBINC/' + f.upper()) for f in sorted(os.listdir(inc)) if f[0] != '.']
    lines = ['TASM /M /MX /Q /T /D__MEDIUM__ /D__WINDOWS__ C0W,C0WM', 'TASM /jNOSMART /MX /T NEARHEAP']
    for cc, table in (('BCC', WINDOWS), ('BCCLIB', AGAIN)):
        for n, p in table.items():
            p = os.path.join(R, p); files.append((p, n + '.C'))
            o = '-W -O -Z' if n in OLD_ENTRY else switches(p, n == 'INTDOS')
            if n == 'CTIME':
                o += ' -DTC101'                             # as in Turbo C++ 1.01
            lines.append('%s -c -mm -zC_TEXT %s -ILIBINC -IINCLUDE -o%s.OBJ %s.C' % ('BCCWIN' if n in ('ABORT', 'SETARGV', 'ERREXIT', 'SIGNAL') else cc, o, n, n))
    made = {'W': [n for n in [*WINDOWS, *AGAIN] if n in FIRST], 'C': [n for n in AGAIN if n not in FIRST]}
    for d, lib, mods in (('W', 'CWINM', win), ('C', 'CM', {n: old[n] if n in TC101 else m for n, m in new.items()})):
        for n in order[d]:
            if n not in made[d]:
                os.makedirs(os.path.join(OUT, 'M', d), exist_ok=True); open(os.path.join(OUT, 'M', d, n + '.OBJ'), 'wb').write(mods[n])
        rsp = os.path.join(OUT, d + '.RSP')
        open(rsp, 'w', newline='\r\n').write(' &\n'.join('+%s.OBJ' % (n if n in made[d] else 'M\\%s\\%s' % (d, n)) for n in order[d]) + '\n')
        files.append((rsp, d + '.RSP')); lines.append('TLIB /C /0 %s.LIB @%s.RSP > %s.LOG' % (lib, d, d))
    code, log = padlib.dosrun(OUT, files, lines, ['C0WM.OBJ', 'NEARHEAP.OBJ', 'CWINM.LIB', 'CM.LIB', 'W.LOG', 'C.LOG'], stage=[os.path.join(R, 'build', 'toolchain')], timeout=300)
    missing = [f for f in ('C0WM.OBJ', 'NEARHEAP.OBJ', 'CWINM.LIB', 'CM.LIB') if not os.path.exists(os.path.join(OUT, f))]
    if code or missing:
        sys.exit(log + '\nnot made: ' + ' '.join(missing))
    p = os.path.join(OUT, 'CWINM.LIB'); heap = dict(rtl.lib_modules(p))['HEAP']; whole = open(p, 'rb').read(); assert whole.count(heap) == 1
    open(p, 'wb').write(whole.replace(heap, for_the_loader(heap, 'N_LXMUL@')))


def code_of(raw):
    """a module's code, the places in it that the linker fills in, its alignment"""
    o = fixups(raw); i = next(i for i, s in enumerate(o['segs']) if s and s[0] == '_TEXT'); size = o['segs'][i][2]
    holes, calls = set(), set()
    for f in o['fixups']:
        if f['seg'] == i:
            holes |= set(range(f['off'], f['off'] + {0: 1, 1: 2, 2: 2, 3: 4, 4: 1, 5: 2}[f['loc']]))
            if f['loc'] == 3:
                calls.add(f['off'] - 1)
    p, k = 0, 0
    while p < len(raw):                                     # the alignment is in the segment's own record
        n = int.from_bytes(raw[p + 1:p + 3], 'little')
        if raw[p] == 0x98:
            k += 1
            if k == i:
                align = {1: 1, 2: 2, 3: 16, 4: 256}[raw[p + 3] >> 5]
        p += 3 + n
    return bytearray(bytes(o['data'].get(i, b'')).ljust(size, b'\0')), holes, calls, align


def compare(a):
    libs = {n: dict(rtl.lib_modules(os.path.join(OUT, n + '.LIB'))) for n in ('CWINM', 'CM')}
    want = neimage.NeImage().segs[1].code; at, bad, total, masked = 0, [], 0, 0
    spoil = int(a[a.index('--spoil') + 1], 16) if '--spoil' in a else None
    modules = [(n, open(os.path.join(OUT, n + '.OBJ'), 'rb').read()) for n in ('C0WM', 'NEARHEAP')] + [None] + \
              [(n, libs['CWINM'][n]) for n in USED_WINDOWS] + [(n, libs['CM'][n]) for n in USED_C]
    for m in modules:
        if m is None:
            at = PROGRAM[-1][1]; continue                   # check.py compares the program's own
        name, raw = m; code, holes, calls, align = code_of(raw); at += -at % align
        if spoil is not None and at <= spoil < at + len(code):
            code[spoil - at] ^= 1; holes -= {spoil - at}
        for c in calls:                                     # TLINK makes a far call within the segment: nop / push cs / call near
            if code[c] == 0x9A and want[at + c:at + c + 3] == b'\x90\x0e\xe8':
                holes.add(c)
        wrong = [k for k in range(len(code)) if k not in holes and code[k] != want[at + k]]
        if wrong:
            bad.append('%s at %04X: %d bytes differ, the first at %04X' % (name, at, len(wrong), at + wrong[0]))
        if '-v' in a:
            print('%04X %5d  %s' % (at, len(code), name))
        at += len(code); total += len(code); masked += len(holes)
    if at != END:
        bad.append('the library ends at %04X, not at %04X' % (at, END))
    print('segment 1: %d modules, %d bytes from the libraries and the start-up module, %d of them filled in by the linker: %s' %
          (len(modules) - 1, total, masked, 'DIFFERENT\n' + '\n'.join(bad) if bad else 'all equal'))
    return 1 if bad else 0


if __name__ == '__main__':
    if '--keep' not in sys.argv:
        make()
    sys.exit(compare(sys.argv[1:]))
