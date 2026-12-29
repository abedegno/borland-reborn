"""Build TD.EXE from src/ and compare the whole file with Borland's; with --tprof TPROF.EXE, from src/ and ../tprof/src.

    ../../.venv/bin/python tools/link.py [--tprof] [--objects] [--corrected] [-v]

1. The start-up module: the C0.ASM that tools/setup.py leaves in build/lib, with the changes in STARTUP below, assembled as there.
2. The library: tools/setup.py's build/lib/lib/CM.LIB with the modules that tools/seg001.py found to be other ones (map/library.tsv),
   put together again by TLIB in the library's order.
3. The sources of src/, each with the switches of its `opts:` line. An overlaid one, whose `target:` is an ovrNNN, also gets
   -zAOVRCODE, the class of its code; #pragma codeseg takes over the class. The two whose code is resident and whose texts are
   data in an overlay, and VIEWFILE.C, which has both, name the class themselves.
4. TLINK 3.0 of Turbo C++ 1.00 links them in the order of ORDER. SETDATE sets the date to 23 April 1991 first, which TLINK
   writes into the overlay manager's data.
5. Every byte of the .EXE in build/program/out is compared with toolchains/BC20/IDE/TD.EXE, and what differs is listed. Exit
   status 0 when the two are identical.

6. The map is compared with LAYOUT: what the sources take for granted about the places of variables, and no compiler or linker checks.

--objects links the objects of the last run again. -v lists each byte that differs. --corrected defines CORRECTED: a few bugs that do
other harm in a program whose addresses have changed are then repaired, and the file is not Borland's.

What belongs to one program only is in LINKS.

What the .EXE says about the link:
- /oOVRCODE has to come last, before a blank: TLINK 3.0 takes all that follows for the class's name. 3.01 and 4.0 lay out the file in
  another way (432,992 bytes). The name of the class is not in the file; any one but CODE gives the same.
- The three characters after the program's name, `..\\`, are left from the name of the map file: it was written to the directory above.
- Between two overlays TLINK leaves what was in its memory, and that depends on all it has read. Without the records about the headers
  (without_headers) it is the original's: they hold the dates of our files. If only such bytes differ after a change of names, that is why.
- The classes come in the order CODE, OVRINFO, STUBSEG. No object of the program has them in this order, so an object
  in front of the start-up module must have had them; SEGORDER is a stand-in.
- TPROF.EXE needs no NOCODE: its three empty segments of code are those of PROFTEXT, PROFERR and MSGTEXT.
- In TD.EXE segment 26, between CURSOR's and TASKS's, is empty. Whose it is, is not known; NOCODE is a stand-in."""
import hashlib, os, re, shutil, struct, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import image, targets          # before seg001, which puts exhume's modules in front
import seg001, setup
sys.path.insert(0, os.path.join(image.R, '..', '..', 'scripts'))
import interim_rtl as rtl

R = image.R
OVERLAID = '-zAOVRCODE'

# TD.EXE's files in the order of the link, by the segments, the data, the uninitialised data and the relocation table
ORDER = '''
SEGORDER C0M OVRMAN OVRSWAP OVRHALT OVRDATA OVRDAT OVRDETEC WATCHES LOGWIN SERIAL EMPTY UNMANGLE VIEWFILE EMS EMSERROR
RESIDENT FILENAME MENUS MEMORY PARSER MEMBNODE CASTS EVALUATE EXPRTEXT OPERATE CALLNODE EVALNODE HWBREAK MINMAX
HINTLINE SCREENS TABPAGES CLOCK CELLMEM NUMBEROF ICONS SYMLOAD NOPROG ASSEMBLE ASMOPER DISASM UNDOCLOS HWDIALOG
DUMPCMDS DUMPWIN CPUDRAW EVALDLG DOSSHELL BLIT KEYS KEYLOG KEYHOOK LIST MAINLOOP HINTTEXT COMMANDS MOUSE WINDOWS TOOLS
HEXTOOLS FARMEM VECTORS WINOPEN READFILE CURSOR NOCODE TASKS HISTORY HIERWIN CLASSWIN CLASSES ADAPTER VIDEO
VIRTBASE SCRNINIT IDADAPT DIALOG CLSTREE RECTS BEEP BREAKS DISKTAB BREAKWIN CPUWIN FILEWIN MAIN CMDLINE CONFFILE
CONFIG STARTUP SAVEOPTS OPTIONS OPENPROG CPARSE CCASTS PASPARSE ASMPARSE SYMRECS SEARCH ADDRLOOK SYMBOLS NAMELIST VALUES
FINDVAR OVERLAYS CURSTATE TEXTS ARRAY LISTPANE RUN PROGMEM PAIRS PAIRSORT LOADPROG HANDLERS SWITCH HELP BITFIELD PASUNITS
ASKFILE MEMINFO MEMBLOCK REMOTE GETINFO HOTKEYS ASKADDR PICKLIST STEPDONE LINESCAN ERRTEXT MSGTEXT STRINGS ASKTEXT
DRAG MSGBOX YESNO ASKBYTES HISTWIN MODWIN FPUWIN VARWIN INSPECT STACKWIN NEARHEAP SETARGV USERSCRN MSGWIN
DLLS MSGNAMES TABLESET LDARITH LDCMP LDROUND FLTTOLD LDINT PASREAL XCVT REALCVT LDPOW10 TEXTTOLD LDTOTEXT
'''.split()

# TPROF.EXE's. The overlay manager's data come last there. Its empty segments are those of PROFTEXT, PROFERR and MSGTEXT
TPROF_ORDER = '''
SEGORDER C0M OVRMAN OVRSWAP OVRHALT OVRDAT OVRDETEC OVRDATA CMDLINE MAINCMDS TIMES OPTIONS PRINT RUNNING MAIN PROFTEXT
ROUTWIN SRCWIN AREAWIN PROFWIN OVERWIN FILESWIN INTWIN CALLWIN CODEWIN COLLECT TIMER INTCOUNT ADDRTEXT AREALIST AREAS
SEARCH ADDRLOOK PROFERR SYMBOLS NAMELIST CLASSES VIRTBASE ROUTINES ISROUT ROUTSYM ROUTCNT MODLINES FINDNAME VECTORS RECTS
BEEP LEAVE USERSCRN HINTLIST DISKTAB CONFFILE SERIAL CURSTATE ARRAY PAIRS PAIRSORT LISTPANE DISASM VIEWFILE EMSERROR EMS
FILENAME HELP HINTLINE SCREENS BLIT KEYS LIST STARTUP CONFIG MEMINFO UNMANGLE MOUSE MENUS MEMORY MINMAX MAINLOOP
SAVEOPTS ASKTEXT DRAG MSGBOX YESNO PICKLIST OLDLIST PROGMEM LOADPROG DOSSHELL REMOTE ASKFILE MSGTEXT STRINGS
SYMLOAD OVERLAYS TABPAGES NUMBEROF PASUNITS DIALOG TASKS CLOCK CELLMEM UNDOCLOS MSGNAMES ICONS WINDOWS TOOLS HEXTOOLS
FARMEM WINOPEN EMPTY READFILE SCRNINIT VIDEO ADAPTER IDADAPT CURSOR LDARITH FLTTOLD LDINT NEARHEAP FILEWIN XCVT
REALCVT LDPOW10 LDTOTEXT
'''.split()

# (what is in C0.ASM, what Turbo Debugger's has instead)
STARTUP = [
    # the segments behind the tables of start-up and exit functions are in no group
    ('GROUP _INIT_,_INITEND_', 'GROUP _INIT_', 0),
    ('GROUP _EXIT_,_EXITEND_', 'GROUP _EXIT_', 0),
    ("_FARDATA\tSEGMENT PARA PUBLIC 'FAR_DATA'", "_FARDATA\tSEGMENT BYTE PUBLIC 'FAR_DATA'", 1),
    # what TD's sources use of it: the names are ours
    ('Service         PROC    FAR', '                PUBLIC  _numberedCall, _interruptCode\r\n_numberedCall   LABEL   FAR\r\nService         PROC    FAR', 1),
    ('                dw      (SERVICES-1) dup (9090h)', '_interruptCode  LABEL   WORD\r\n                dw      (SERVICES-1) dup (9090h)', 1),
    ('exitNotice      db', '                PUBLIC  _monitorRuns\r\n_monitorRuns    LABEL   BYTE\r\nexitNotice      db', 1),
]

# What a changed program has to keep: (program or None for both, a public name, another one, how far behind the first it has to be, why).
# All but the last two are about the settings, which TDINST and TFINST change in the .EXE and a configuration file has as blocks
LAYOUT = [
    (None, '_settingsMark', '_desktopCharacter', 10, 'TDINST and TFINST find the settings by the mark in front of them'),
    ('td', '_settingsMark', '_macroKeys', 0x321, 'TDINST changes what lies up to there, and macroKeys[] itself'),
    ('tprof', '_settingsMark', '_macroKeys', 0x322, 'TFINST changes what lies up to there, and macroKeys[] itself'),
    (None, '_desktopCharacter', '_displayMode', 18, 'CONFIG.C reads and writes generalOptions as one block'),
    ('td', '_displayMode', '_chosenLanguage', 14, 'CONFIG.C reads and writes switchOptions as one block'),
    ('tprof', '_displayMode', '_collectingOff', 14, 'CONFIG.C reads and writes switchOptions as one block'),
    ('td', '_chosenLanguage', '_recordAll', 9, 'CONFIG.C reads and writes displayOptions as one block'),
    ('tprof', '_collectingOff', '_nameWidth', 10, 'CONFIG.C reads and writes displayOptions as one block'),
    ('td', '_recordAll', '_unusedHistory', 2, 'CONFIG.C reads and writes historyOptions as one block'),
    ('tprof', '_nameWidth', '_unusedHistory', 2, 'CONFIG.C reads and writes historyOptions as one block'),
    ('td', '_names486', '_floatNames', 12, 'the end of names486[] is the 0 that floatNames[] begins with'),
    ('tprof', '_modeTexts', '_settingTexts', 4, 'MAINCMDS.C takes the text for the third mode from settingTexts[]'),
]
# tables that code reaches by adding to BL alone: (program, public name, bytes)
SAME_256 = [('tprof', 'slotDepth', 6)]

STAND_INS = {
    'SEGORDER.ASM': '''; SEGORDER.ASM: a stand-in for the object that gave the classes their order
ORDER_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
ORDER_TEXT	ENDS
ORDER_OVR	SEGMENT	PARA PUBLIC 'OVRINFO'
ORDER_OVR	ENDS
ORDER_STUB	SEGMENT	PARA PUBLIC 'STUBSEG'
ORDER_STUB	ENDS
	END
''',
    'NOCODE.C': '''/* opts: -mm -O -d -Y -Z */
/* NOCODE.C: a stand-in for the object whose empty segment is number 26 */
extern int nothing;
''',
    'SETDATE.ASM': '''; SETDATE.ASM: sets the date to that of the original link
	.MODEL	TINY
	.CODE
	ORG	100h
start:	mov	ah, 2Bh
	mov	cx, {0}		; the year
	mov	dx, {1}		; 256 times the month, and the day
	int	21h
	mov	ax, 4C00h
	int	21h
	END	start
'''}


class Link:
    """what is particular to one program"""
    def __init__(self, key, order, date, startup, explicit, unused, sources):
        self.program = image.PROGRAMS[key]
        self.exe = os.path.basename(self.program.exe); self.name = self.exe.split('.')[0]
        self.order, self.date, self.startup = order, date, startup
        self.explicit = explicit        # modules of the library that ORDER names: those with these names in the library are not used
        self.unused = unused            # sources that go into the library
        self.sources = sources          # () -> the paths of all sources
        self.build = self.program.path('build', 'program')
        self.obj, self.out = os.path.join(self.build, 'obj'), os.path.join(self.build, 'out')


def sources():
    return image.sources_in(os.path.join(R, 'src'))


def tprof_sources():
    """those with a line for the program's segments or its data, in either src/"""
    p = image.PROGRAMS['tprof']
    d = [f for h in (R, p.home) for f in image.sources_in(os.path.join(h, 'src'), '.C')]
    return sorted(set(targets.sources(p)) | {f for f in d if '/* tprof data: ' in open(f, encoding='latin1').read(300)})


LINKS = {'td': Link('td', ORDER, (1991, 4, 23), STARTUP, ('NEARHEAP', 'SETARGV', 'XCVT', 'REALCVT'), {'EXEC'}, sources),
         'tprof': Link('tprof', TPROF_ORDER, (1991, 4, 23), STARTUP, ('NEARHEAP', 'XCVT', 'REALCVT'), {'EXEC', 'STIME'}, tprof_sources)}


def write(path, text):
    open(path, 'w', encoding='latin1', newline='').write(re.sub(r'\r?\n', '\r\n', text))


def startup(k):
    t = open(os.path.join(R, 'build', 'lib', 'C0.ASM'), encoding='latin1', newline='').read()
    for old, new, times in k.startup:
        n = t.count(old)
        if not n or times and n != times:
            sys.exit('build/lib/C0.ASM has changed: ' + old)
        t = t.replace(old, new)
    return t


def compile_all(k, define=''):
    """every source to an object, the overlaid ones with the class of their code"""
    from build import build
    import dosbatch
    cfg = k.program.config(); cfg.build = k.obj
    plain = cfg.directives

    def directives(src):
        target, opts = plain(src)
        s = targets.segments(src, k.program)
        if define and src.endswith('.C'):
            opts += ' -D' + define
        return target, opts + ' ' + OVERLAID if s and s[0][:3] == 'ovr' else opts
    cfg.directives = directives
    src = k.sources()
    # the largest first, one to a session in turn, so that all sessions end at about the same time
    src.sort(key=os.path.getsize, reverse=True); jobs = dosbatch.sessions(); batch = -(-len(src) // jobs)
    dealt = [f for i in range(jobs) for f in src[i::jobs]] if len(src) > jobs else src
    done = dosbatch.compile_many(cfg, dealt, batch=batch, jobs=jobs)
    bad = [s for s in sorted(done) if not done[s][0]]
    if bad:
        sys.exit('\n'.join('%s: %s' % (s, m) for s in bad for m in done[s][1]))
    return {s: cfg.obj(s) for s in done}


def library(k):
    """write the modules of the library, and TLIB's list of them"""
    m = os.path.join(k.build, 'M'); os.makedirs(m)
    other = {n: raw for n, src, raw in seg001.objects(k.program) if n not in ('C0', 'OVERLAY?')}
    names = []
    for n, raw in rtl.lib_modules(os.path.join(R, 'build', 'lib', 'lib', 'CM.LIB')):
        raw = other.pop(n, raw) if n not in k.explicit else raw
        open(os.path.join(m, n + '.OBJ'), 'wb').write(raw); names.append(n)
    if set(other) - set(k.explicit):
        sys.exit('the library has no ' + ' '.join(sorted(set(other) - set(k.explicit))))
    write(os.path.join(k.build, 'LIB.RSP'), ' &\n'.join('+M\\' + n + '.OBJ' for n in names) + '\n')
    return other


def without_headers(obj):
    """an object without the records that name the headers it was made from, with their dates (COMENT, class E9h; MAKE reads them)"""
    d, i, out = open(obj, 'rb').read(), 0, b''
    while i < len(d):
        n = 3 + struct.unpack_from('<H', d, i + 1)[0]
        if not (d[i] == 0x88 and d[i + 4] == 0xE9):
            out += d[i:i + n]
        i += n
    return out


def link(k, objects):
    import library as lib
    args, commands = [], []
    add = lambda path, name=None: args.extend(['-f', path + ('=' + name if name else '')])
    for tc, f in (('BC20', 'TASM.EXE'), ('BC20', 'TLIB.EXE'), ('TC100', 'TLINK.EXE')):
        add(lib.tool(tc, f))
    add(os.path.join(lib.TC, 'TC101', 'STARTUP', 'RULES.ASI'))
    for f in ('C0.ASM', 'LIB.RSP', 'LINK.RSP', 'M', 'SEGORDER.ASM', 'SETDATE.ASM'):
        add(os.path.join(k.build, f), f)
    os.makedirs(os.path.join(k.build, 'O'), exist_ok=True)
    for f in k.order:
        if f not in ('SEGORDER', 'C0M', 'NEARHEAP'):
            o = os.path.join(k.build, 'O', f + '.OBJ')
            open(o, 'wb').write(without_headers(objects[f])); add(o, f + '.OBJ')
    add(os.path.join(R, 'build', 'lib', 'near', 'NEARHEAP.OBJ'))
    commands = ['TASM /D__MEDIUM__ /MX /T C0,C0M', 'TASM SEGORDER', 'TASM SETDATE', 'TLINK /t SETDATE', 'TLIB CMLIB.LIB /C @LIB.RSP > TLIB.LOG', 'SETDATE',
                'TLINK @LINK.RSP']
    write(os.path.join(k.build, 'LINK.RSP'), '/m/s/c/o#fe /oOVRCODE ' + ' +\n'.join(k.order) + '\n%s\n..\\%s.MAP\nCMLIB.LIB\n' % (k.exe, k.name))
    for c in commands:
        args += ['-c', c]
    tool = os.path.join(R, '..', '..', 'exhume', 'tools', 'dosrun.mjs')
    r = subprocess.run(['node', tool, k.out, '-t', '300', *args, '-O', 'TLIB.LOG', '-O', 'CMLIB.LIB', '-O', k.name + '.MAP', '-O', k.exe], capture_output=True, text=True)
    log = open(os.path.join(k.out, 'RUN.LOG'), encoding='latin1').read() if os.path.exists(os.path.join(k.out, 'RUN.LOG')) else r.stdout + r.stderr
    said = [l for l in log.splitlines() if re.search(r'Error|Fatal|Warning|Undefined', l) and 'messages:' not in l]
    exe = os.path.join(k.out, k.exe)
    if r.returncode or said or not os.path.exists(exe):
        sys.exit('\n'.join(said) or log)
    return exe


def room(k):
    """bytes left in DGROUP. The start-up code adds _stklen and _heaplen to the end of the data, and when the sum passes 64 KB the program
    ends at once with "Abnormal program termination\""""
    text = open(os.path.join(k.out, k.name + '.MAP'), encoding='latin1').read(); exe = open(os.path.join(k.out, k.exe), 'rb').read()
    header = struct.unpack_from('<H', exe, 8)[0] * 16
    at = {m[3]: (int(m[1], 16), int(m[2], 16)) for m in re.finditer(r'^ ([0-9A-F]{4}):([0-9A-F]{4})\s+(?:idle\s+)?(__stklen|__heaplen)\s*$', text, re.M)}
    group = at['__stklen'][0] * 16; end = int(re.search(r'^ [0-9A-F]+H ([0-9A-F]+)H [0-9A-F]+H _BSS ', text, re.M)[1], 16) + 1
    return 0x10000 - (end - group) - sum(struct.unpack_from('<H', exe, header + s * 16 + o)[0] for s, o in at.values())


def layout(k):
    """compare the map with LAYOUT and SAME_256, and DGROUP with 64 KB; the number of rules that are broken"""
    text = open(os.path.join(k.out, k.name + '.MAP'), encoding='latin1').read(); bad = 0
    at = {m[3]: (int(m[1], 16), int(m[2], 16)) for m in re.finditer(r'^ ([0-9A-F]{4}):([0-9A-F]{4})\s+(?:(?:idle|Abs|Res)\s+)?(\S+)\s*$', text, re.M)}
    for key, a, b, n, why in LAYOUT:
        if key in (None, k.program.key) and at[b] != (at[a][0], at[a][1] + n):
            print('%s has to be %d bytes behind %s: %s' % (b, n, a, why)); bad += 1
    for key, a, n in SAME_256:
        if key == k.program.key and (at[a][1] & 0xFF) + n > 256:
            print('the %d bytes of %s must not go over a multiple of 256 (%04X)' % (n, a, at[a][1])); bad += 1
    if room(k) < 0:
        print('DGROUP is %d bytes too large with _stklen and _heaplen (CMDLINE.C): the program will not start' % -room(k)); bad += 1
    return bad


def differences(k, verbose):
    """compare the two files; the number of bytes that differ, or None when their size does"""
    want, got = (open(f, 'rb').read() for f in (k.program.exe, os.path.join(k.out, k.exe)))
    digest = lambda d: hashlib.sha256(d).hexdigest()
    if want == got:
        print('%s: byte-identical to the original (%d bytes, SHA-256 %s)' % (k.exe, len(got), digest(got)))
        return 0
    im = image.Image(k.program)
    if len(want) != len(got):
        print('%s has %d bytes, the original %d' % (k.exe, len(got), len(want)))
        a, b = struct.unpack_from('<14H', want, 0), struct.unpack_from('<14H', got, 0)
        print('header words of the original:', ' '.join('%04X' % x for x in a)); print('and of this one:             ', ' '.join('%04X' % x for x in b))
        return None
    d = [i for i in range(len(want)) if want[i] != got[i]]
    n, table = struct.unpack_from('<H', want, 6)[0], struct.unpack_from('<H', want, 0x18)[0]
    where = {}
    for i in d:
        where.setdefault('the header' if i < table else 'the relocation table' if i < table + 4 * n else place(im, i), []).append(i)
    print('%s: %d of %d bytes differ from the original' % (k.exe, len(d), len(want)))
    for w, l in where.items():
        print('  %5d in %s, the first at %05X of the file' % (len(l), w, l[0]))
        if w == 'the relocation table':
            entry = lambda f, k: struct.unpack_from('<2H', f, table + 4 * k)[::-1]
            wrong = sorted({(i - table) // 4 for i in l}); by = {}
            for x in wrong:
                by.setdefault(place(im, im.hdr + entry(want, x)[0] * 16 + entry(want, x)[1]), []).append(x)
            same = sorted(entry(want, x) for x in range(n)) == sorted(entry(got, x) for x in range(n))
            print('        %s: %s' % ('the same entries, in another order' if same else 'NOT the same entries', ', '.join('%d of %s' % (len(v), s) for s, v in by.items())))
            if verbose:
                print('\n'.join('        entry %5d: %04X:%04X, here %04X:%04X' % (x, *entry(want, x), *entry(got, x)) for x in wrong))
        elif verbose:
            print('        ' + ' '.join('%05X:%02X/%02X' % (i, want[i], got[i]) for i in l[:200]))
    return len(d)


def place(im, i):
    """the segment in which byte I of the file is"""
    for s in im.segs:
        if s.flags & 2 and s.base <= i < s.base + len(s.code) + 2 * len(s.relocs):
            return im.name(s.index)
    a = i - im.hdr
    best = max((s for s in im.segs if not s.flags & 2 and s.end > s.start and s.para * 16 + s.start <= a), key=lambda s: s.para * 16 + s.start, default=None)
    return im.name(best.index) if best else 'the program'


def main(a):
    a = list(a); k = LINKS.get(image.choose(a).key)
    if not k or set(a) - {'--objects', '--corrected', '-v'}:
        sys.exit(__doc__)
    if not os.path.isdir(os.path.join(R, 'build', 'toolchain')) or not os.path.exists(os.path.join(R, 'build', 'lib', 'lib', 'CM.LIB')):
        setup.main()
    keep = '--objects' in a
    if not keep:
        shutil.rmtree(k.build, ignore_errors=True)
    shutil.rmtree(os.path.join(k.build, 'M'), ignore_errors=True); shutil.rmtree(k.out, ignore_errors=True)
    os.makedirs(k.out)
    for n, t in STAND_INS.items():
        write(os.path.join(k.build, n), t.format(k.date[0], k.date[1] * 256 + k.date[2]) if n == 'SETDATE.ASM' else t)
    if keep:
        objects = {f: os.path.join(k.obj, f, f + '.OBJ') for f in os.listdir(k.obj)}
    else:
        objects = compile_all(k, 'CORRECTED' if '--corrected' in a else '')
    if 'NOCODE' in k.order:
        from build import build
        cfg = k.program.config(); cfg.build = k.obj
        objects['NOCODE'] = cfg.obj('NOCODE')
        if not build(cfg, [os.path.join(k.build, 'NOCODE.C')])['NOCODE'][0]:
            sys.exit('NOCODE.C does not compile')
    wrong = (set(objects) ^ set(k.order) - {'SEGORDER', 'C0M', 'NEARHEAP'}) - k.unused
    if wrong:
        sys.exit('the order of the link and the sources have not the same files: ' + ' '.join(sorted(wrong)))
    write(os.path.join(k.build, 'C0.ASM'), startup(k))
    library(k)
    link(k, objects)
    broken = layout(k)
    return int(differences(k, '-v' in a) != 0 or broken != 0)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
