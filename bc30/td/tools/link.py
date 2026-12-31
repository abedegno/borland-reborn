"""Build TD.EXE or TPROF.EXE of Borland C++ 3.0 from the sources and compare the whole file with Borland's.

    ../../.venv/bin/python tools/link.py [--tprof] [--objects] [-v]

As ../../bc20/td/tools/link.py does it for 2.0, with these differences:
- 3.0's own TLINK links the objects, and it makes a near call of a far one that stays in its segment.
- The library is 2.0's CM.LIB as sold. The start-up module is 2.0's Turbo Debugger's.
- ORDER is the order of the code, the data and the uninitialized data, which agree. The sources that have no code stand where the program has
  an empty segment.
--objects links the objects of the last run again. -v lists each byte that differs."""
import os, re, shutil, struct, sys

H = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
arguments, sys.argv = sys.argv[1:], sys.argv[:1]
sys.path[:0] = [os.path.join(H, '..', '..', 'bc20', 'td', 'tools'), os.path.join(H, '..', '..', 'bc20', 'tools')]
import link as td
import image, padlib, targets
import library as lib

ORDER = '''
SEGORDER C0M OVRMAN OVRSWAP OVRHALT OVRDATA OVRDAT OVRDETEC WATCHES LOGWIN SERIAL EMPTY UNMANGLE VIEWFILE EMS EMSERROR
RESIDENT FILENAME MENUS MEMORY PARSER MEMBNODE CASTS EVALUATE EXPRTEXT OPERATE CALLNODE EVALNODE HWBREAK MINMAX
HINTLINE SCREENS TABPAGES CLOCK CELLMEM NUMBEROF ICONS SYMLOAD NOPROG ASSEMBLE ASMOPER DISASM UNDOCLOS HWDIALOG GROUPDLG
DUMPCMDS DUMPWIN CPUDRAW CPUPANES EVALDLG DOSSHELL BLIT KEYS KEYLOG KEYHOOK LIST MAINLOOP HINTTEXT COMMANDS MOUSE WINDOWS TOOLS
HEXTOOLS FARMEM VECTORS WINOPEN READFILE CURSOR NOCODE TASKS HISTORY HIERWIN CLASSWIN CLASSES ADAPTER VIDEO
VIRTBASE SCRNINIT IDADAPT DIALOG CLSTREE RECTS BEEP DISKTAB BREAKS BRKGROUP BREAKWIN CPUWIN FILEWIN MAIN CMDLINE CONFFILE
CONFIG STARTUP SAVEOPTS OPTIONS OPENPROG CPARSE CCASTS PASPARSE ASMPARSE NAMEHASH SYMRECS SEARCH ADDRLOOK SYMBOLS NAMELIST VALUES
FINDVAR OVERLAYS CURSTATE TEXTS ARRAY LISTPANE RUN PROGMEM PAIRS PAIRSORT LOADPROG HANDLERS SWITCH HELP BITFIELD PASUNITS
ASKFILE MEMINFO MEMBLOCK REMOTE GETINFO HOTKEYS ASKADDR PICKLIST STEPDONE LINESCAN ERRTEXT MSGTEXT STRINGS ASKTEXT
DRAG MSGBOX YESNO ASKBYTES CLIPWIN CLIPBRD HISTWIN MODWIN FPUWIN VARWIN INSPECT STACKWIN NEARHEAP SETARGV USERSCRN NETBIOS MSGWIN
DLLS MSGNAMES TABLESET LDARITH LDCMP LDROUND FLTTOLD LDINT PASREAL XCVT REALCVT LDPOW10 TEXTTOLD LDTOTEXT
'''.split()
TPROF_ORDER = '''
SEGORDER C0M OVRMAN OVRSWAP OVRHALT OVRDAT OVRDETEC OVRDATA CMDLINE MAINCMDS TIMES OPTIONS PRINT RUNNING MAIN PROFTEXT TABLESET DLLS MSGCOUNT
ROUTWIN SRCWIN AREAWIN PROFWIN OVERWIN FILESWIN INTWIN CALLWIN CODEWIN COLLECT TIMER INTCOUNT ADDRTEXT AREALIST AREAS BLKCOUNT
SEARCH ADDRLOOK SYMBOLS NAMELIST CLASSES VIRTBASE PROFERR ROUTINES ISROUT ROUTSYM ROUTCNT MODLINES FINDNAME BLOCKS VECTORS RECTS
BEEP LEAVE USERSCRN HINTLIST DISKTAB CONFFILE SERIAL CURSTATE ARRAY PAIRS PAIRSORT LISTPANE DISASM VIEWFILE EMSERROR EMS
FILENAME HELP HINTLINE SCREENS BLIT STARTUP NAMEHASH KEYS LIST CONFIG MEMINFO UNMANGLE MOUSE MENUS MEMORY MINMAX MAINLOOP
SAVEOPTS ASKTEXT DRAG MSGBOX YESNO PICKLIST OLDLIST PROGMEM LOADPROG DOSSHELL REMOTE ASKFILE MSGTEXT STRINGS
SYMLOAD OVERLAYS TABPAGES NUMBEROF PASUNITS DIALOG TASKS CLOCK CELLMEM UNDOCLOS MSGNAMES ICONS WINDOWS TOOLS HEXTOOLS
FARMEM WINOPEN EMPTY READFILE SCRNINIT VIDEO ADAPTER IDADAPT NEARHEAP COVERWIN CURSOR FILEWIN NETBIOS LDARITH FLTTOLD LDINT XCVT
REALCVT LDPOW10 LDTOTEXT
'''.split()
NO_LINE = ['ERRTEXT', 'MSGTEXT', 'TEXTS', 'PROFTEXT', 'PROFERR']       # sources without code
EARLIER = ['XCVT', 'REALCVT']                 # these have the code of 2.0's program, so they were not compiled again


def sources(key, order):
    p = image.PROGRAMS[key]
    wanted = [n for n in order if n in NO_LINE + ['OVRHALT', 'SETARGV']]
    extra = [f for d in p.places() for f in image.sources_in(d) if os.path.splitext(os.path.basename(f))[0].upper() in wanted]
    network = os.path.join(image.R, '..', 'tdrf', 'src', 'NETBIOS.C')          # TDREMOTE and TDRF have it, too
    return sorted(set(targets.sources(p, '.C', '.ASM')) | set(extra) | {network})


LINKS = {'--td': td.Link('tdbc30', ORDER, (1991, 11, 1), td.STARTUP, (), set(), lambda: sources('tdbc30', ORDER)),
         '--tprof': td.Link('tprofbc30', TPROF_ORDER, (1991, 10, 29), td.STARTUP, (), set(), lambda: sources('tprofbc30', TPROF_ORDER))}


def link(k, objects):
    put, add = [], None
    tc = lambda *n: os.path.join(lib.TC, *n)
    put += [(tc('TC101', 'STARTUP', 'RULES.ASI'), 'RULES.ASI'), (tc('BC20', 'LIB', 'CM.LIB'), 'CM.LIB')]
    put += [(os.path.join(k.build, f), f) for f in ('C0.ASM', 'LINK.RSP', 'SEGORDER.ASM', 'SETDATE.ASM')]
    os.makedirs(os.path.join(k.build, 'O'), exist_ok=True)
    for f in k.order:
        if f not in ('SEGORDER', 'C0M', 'NEARHEAP') and f in objects:
            o = os.path.join(k.build, 'O', f + '.OBJ')
            open(o, 'wb').write(td.without_headers(objects[f])); put.append((o, f + '.OBJ'))
    put.append((os.path.join(image.R, 'build', 'lib', 'near', 'NEARHEAP.OBJ'), 'NEARHEAP.OBJ'))
    order = [f for f in k.order if f in objects or f in ('SEGORDER', 'C0M', 'NEARHEAP')]
    td.write(os.path.join(k.build, 'LINK.RSP'), '/m/s/c /o#FE /oOVRCODE ' + ' +\n'.join(order) + '\n%s\n..\\%s.MAP\nCM.LIB\n' % (k.exe, k.name))
    lines = ['TASM /D__MEDIUM__ /MX /T C0,C0M', 'TASM SEGORDER', 'TASM SETDATE', 'TLINK /t SETDATE', 'SETDATE', 'TLINK @LINK.RSP']
    stage = [tc('BC20', 'BIN', 'TASM.EXE')] + [tc('BC30', 'BIN', n) for n in ('TLINK.EXE', 'DPMI16BI.OVL', 'DPMILOAD.EXE', 'DPMIMEM.DLL')]
    _, text = padlib.dosrun(k.out, put, lines, [k.exe, k.name + '.MAP'], stage=stage)
    log = os.path.join(k.out, 'RUN.LOG')
    log = open(log, encoding='latin1').read() if os.path.exists(log) else text
    said = [l for l in log.splitlines() if re.search(r'Error|Fatal|Warning|Undefined', l) and 'messages:' not in l]
    print('\n'.join(said))
    if not os.path.exists(os.path.join(k.out, k.exe)):
        sys.exit(log[-3000:])


def main(a):
    if set(a) - {'--objects', '-v', '--tprof'}:
        sys.exit(__doc__)
    k, keep = LINKS['--tprof' if '--tprof' in a else '--td'], '--objects' in a
    if not keep:
        shutil.rmtree(k.build, ignore_errors=True)
    shutil.rmtree(k.out, ignore_errors=True); os.makedirs(k.out)
    for n, t in td.STAND_INS.items():
        td.write(os.path.join(k.build, n), t.format(k.date[0], k.date[1] * 256 + k.date[2]) if n == 'SETDATE.ASM' else t)
    objects = {f: os.path.join(k.obj, f, f + '.OBJ') for f in os.listdir(k.obj)} if keep else td.compile_all(k)
    from build import build
    cfg = k.program.config(); cfg.build = k.obj
    old = image.PROGRAMS['td'].config(); old.build = os.path.join(k.build, 'old')
    for f, (ok, said) in build(old, [image.find_source(f + '.C') for f in EARLIER]).items():
        if not ok:
            sys.exit('%s: %s' % (f, said))
        objects[f] = old.obj(f)
    if 'NOCODE' in k.order:
        objects['NOCODE'] = cfg.obj('NOCODE')
        if not build(cfg, [os.path.join(k.build, 'NOCODE.C')])['NOCODE'][0]:
            sys.exit('NOCODE.C does not compile')
    objects = {f: o for f, o in objects.items() if f in k.order}
    wrong = set(objects) ^ set(k.order) - {'SEGORDER', 'C0M', 'NEARHEAP'}
    if wrong:
        print('the order of the link and the sources have not the same files: ' + ' '.join(sorted(wrong)))
    td.write(os.path.join(k.build, 'C0.ASM'), td.startup(k))
    link(k, objects)
    return int(td.differences(k, '-v' in a) != 0)


if __name__ == '__main__':
    sys.exit(main(arguments))
