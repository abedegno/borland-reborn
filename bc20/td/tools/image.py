"""TD.EXE as TLINK laid it out: segments, overlay stubs, functions, references.

Image(path) reads any Borland MZ program with an FBOV block (TD.EXE and TPROF.EXE here).

.segs           list of Seg, one for each entry of TLINK's segment table: index, para (load paragraph), start and
                end offsets in it, flags (1 code, 2 overlaid, 4 uninitialised), base (file offset of its bytes), code
.name(index)    segNNN for a resident segment, ovrNNN for an overlaid one: NNN is the index in that table
.resolve(value, off, overlaid)
                what a far address in code means: (segment index, offset of the body). In overlaid code the
                segment word is 8 * the index; in resident code and data it is a load paragraph. An address of
                an overlay stub is followed to the function's body.
.functions(seg) [(offset, size, near?)] of a code segment, by following the code from the entries that
                calls, stubs and pointers name; the bytes between functions that nothing reaches are listed as well
.symbols(path)  names from the program's symbols.tsv, for listings
.program        what belongs to the program: see Program

The tools serve two programs that Borland built from one source tree: TD.EXE, whose tables are here, and TPROF.EXE,
whose tables are in ../tprof. choose(arguments) takes the switch --tprof out of a list of arguments and gives the program."""
import bisect, collections, os, re, struct, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TOOLCHAINS = os.path.join(R, 'toolchain') if os.path.isdir(os.path.join(R, 'toolchain')) else os.path.join(R, '..', '..', 'toolchains')
TD = os.path.join(TOOLCHAINS, 'BC20', 'IDE', 'TD.EXE')
TPROF = os.path.join(TOOLCHAINS, 'BC20', 'IDE', 'TPROF.EXE')
TDW = os.path.join(TOOLCHAINS, 'BC20', 'IDE', 'TDW.EXE')
TD286 = os.path.join(TOOLCHAINS, 'BC20', 'IDE', 'TD286.EXE')
TD30, TPROF30, TDW30, TPROFW30 = (os.path.join(TOOLCHAINS, 'BC30', 'IDE', n + '.EXE') for n in ('TD', 'TPROF', 'TDW', 'TPROFW'))
TD286_30 = os.path.join(TOOLCHAINS, 'BC30', 'IDE', 'TD286.EXE')     # Turbo Debugger 3.0

from iced_x86 import Code, Decoder, FlowControl, Formatter, FormatterSyntax, Mnemonic, OpKind, Register


def own_switches(path, keyword):
    """what a source says in its line `KEYWORD opts:`, as a match, or None"""
    return re.search(r'/\* %s opts: (.*?) \*/' % keyword, open(path, encoding='latin1').read(4000))


def dos_switches_of_3_0(path, switches, keyword):
    """the switches of a source for TD.EXE and TPROF.EXE of 3.0: those of its line `KEYWORD opts:`; or those of `opts30:`, which the installers
    use too, with the -Y of a program that has overlays; or SWITCHES, the usual ones"""
    m = own_switches(path, keyword)
    if m:
        return m[1]
    m = re.search(r'/\* opts30: (.*?) \*/', open(path, encoding='latin1').read(4000))
    return m[1] + ' -Y' if m else switches


def windows_switches(path, switches, keyword='tdw'):
    """the switches of a source for a Windows program: those of its line `KEYWORD opts:` or `tdw opts:`, or its usual ones for TDW.EXE. TPROFW.EXE has
    those of 3.0's, but without -Fc, unless its own line has it: its public uninitialized variables are not communal"""
    profiler = keyword.startswith('tprofw')
    own = own_switches(path, keyword); m = own or profiler and own_switches(path, 'tdw bc30') or own_switches(path, 'tdw')
    if m or path.upper().endswith('.ASM'):
        found = m.group(1) if m else switches
    else:
        found = ' '.join(['-mm -2 -WS -O -d -Z -v -Fc'] + [x for x in switches.split() if x[:3] in ('-zR', '-zT', '-zS', '-zC', '-r-', '-B')])
    return ' '.join(x for x in found.split() if x != '-Fc') if profiler and not own else found


class Program:
    """One of the programs that are made of these sources.

    home     the directory of its tables: exhume.toml, symbols.tsv, dgroup.tsv, matched.txt, map/, and src/ and build/
    keyword  the line in a source that names its segments there: `target:` or `tprof:`
    define   the macros that its files are compiled with, with spaces between them, or None
    windows  a New Executable, compiled by another compiler: the switches in a source's opts line are translated"""
    def __init__(self, key, title, exe, sha, home, keyword, define, windows=False):
        self.windows = windows
        self.key, self.title, self.exe, self.sha, self.home, self.keyword, self.define = key, title, exe, sha, home, keyword, define
        self.near_calls = 'bc30' in key        # its linker made far calls within a segment near ones, in code that is not overlaid, too
        self._cfg = None

    def path(self, *names):
        return os.path.join(self.home, *names)

    def places(self):
        """the src/ directories that its sources are in"""
        more = {'tprofbc30': ['tprof'], 'tdwbc30': ['tdw'], 'tprofwbc30': ['tprof', 'tdw']}.get(self.key, [])
        found = [os.path.join(R, 'src'), self.path('src')]
        if 'bc30' in self.key and self.key != 'td286bc30':
            found += [os.path.join(R, '..', '..', 'bc30', 'td', 'src')]
            if self.key == 'tprofwbc30':         # it has what is new in the two others
                found += [os.path.join(R, '..', '..', 'bc30', d, 'src') for d in more]
            found += [os.path.join(R, '..', d, 'src') for d in more]
        return list(dict.fromkeys(os.path.abspath(d) for d in found))

    def config(self):
        """Exhume's configuration for it, with the macro and the directories of headers"""
        if self._cfg is None:
            tools = os.path.join(R, '..', '..', 'exhume', 'tools')
            if tools not in sys.path:
                sys.path.append(tools)
            import config
            c = config.load(self.path('exhume.toml'))
            if self is not PROGRAMS['td']:          # its own headers come first, then the shared ones
                c.includes.insert(1, os.path.join(R, 'src', 'include'))
                c.stage.append(find_source('SYMRECS.C'))     # ADDRLOOK.C includes it: one module in the profiler
            if 'bc30' in self.key:                  # the sources that came with 3.0, and what the profiler had before
                c.includes[1:1] = [os.path.join(d, 'include') for d in self.places()[2:]]
                c.includes.append(os.path.join(R, '..', 'tdrf', 'src', 'include'))       # NETBIOS.H
                c.stage += [f for f in [find_source('NETBIOS.C', os.path.join(R, '..', 'tdrf', 'src'))] if f]
            if self.windows:
                # sources that others include there: WINDOWS.C, ICONS.C, PARSER.C, CPARSE.C, EVALUATE.C, OPERATE.C, CLASSES.C
                c.stage += [find_source(f) for f in ('WINOPEN.C', 'UNDOCLOS.C', 'MEMBNODE.C', 'CASTS.C',
                                                 'CCASTS.C', 'EXPRTEXT.C', 'DUMPWIN.C', 'CALLNODE.C', 'EVALNODE.C',
                                                 'VIRTBASE.C', 'LOADPROG.C')]
                # and TABPAGES.C and ADDRLOOK.C
                c.stage += [find_source(f) for f in ('NUMBEROF.C', 'SEARCH.C', 'SYMBOLS.C', 'NAMELIST.C')]
                # the long double library is Turbo C 2.01's in this program too, with the switches of its opts line
                c.directives = lambda src, read=c.directives: (read(src)[0], read(src)[1] if c.compiler(src)
                                                               else windows_switches(src, read(src)[1], self.keyword))
            elif 'bc30' in self.key and self.key != 'td286bc30':
                c.directives = lambda src, read=c.directives: (read(src)[0], dos_switches_of_3_0(src, read(src)[1], self.keyword))
            if self.key == 'tprofwbc30':            # ROUTINES.C includes these there
                c.stage += [find_source(f, *self.places()) for f in ('ISROUT.C', 'ROUTSYM.C', 'ROUTCNT.C', 'MODLINES.C', 'FINDNAME.C', 'BLOCKS.C')]
            if self.key == 'tdbc30':
                c.stage.append(find_source('PARSER.C'))      # CASTS.C includes it
            if 'bc30' in self.key:                  # its compiler takes sources that others include only with CRLF
                c.stage[:] = [with_crlf(f, self.path('build', 'crlf')) if f[-2:] == '.C' else f for f in c.stage]
            if self.define:
                cc, asm = c.profile['c'], c.profile['asm']
                cc['command'] = cc['command'].replace('{opts}', '{opts}' + ''.join(' -D' + m for m in self.define.split()))
                asm['command'] = asm['command'].replace('{opts}', '{opts}' + ''.join(' /d' + m for m in self.define.split()))
                for x in c.compilers.values():
                    x['c_command'] = x['c_command'].replace('{opts}', '{opts}' + ''.join(' -D' + m for m in self.define.split()))
            self._cfg = c
        return self._cfg


PROGRAMS = {
    'td': Program('td', 'TD.EXE', TD, 'f5d7c7ed5f6985c3523ad9397d33382020ab64ca44b15bb35fab33c7905ba54c', R, 'target', None),
    'tprof': Program('tprof', 'TPROF.EXE', TPROF, 'efb56ba6da635c8ac0defeea819457a8a37cd5d221d410cf7806ef5ef1b5ac6a',
                     os.path.abspath(os.path.join(R, '..', 'tprof')), 'tprof', 'PROFILER'),
    'td286': Program('td286', 'TD286.EXE', TD286, '592d98a785ce6fc06ea38f8e47b1c531765d4f1e7d6e8b9ec1fee3521f905831',
                     os.path.abspath(os.path.join(R, '..', 'td286')), 'td286', 'TD286'),
    'td286bc30': Program('td286bc30', 'TD286.EXE of 3.0', TD286_30, '120041529c68c17b53e68d63d158f880bcd05873ee58045d307be550c2b107e4',
                         os.path.abspath(os.path.join(R, '..', '..', 'bc30', 'td286')), 'td286 bc30', 'TD286 BC30'),
    'tdbc30': Program('tdbc30', 'TD.EXE of 3.0', TD30, '100f542d0a86f2393441a54a5ba3ce66a219509c78892bac118b8471e10ac6ef',
                       os.path.abspath(os.path.join(R, '..', '..', 'bc30', 'td')), 'td bc30', 'BC30'),
    'tprofbc30': Program('tprofbc30', 'TPROF.EXE of 3.0', TPROF30, 'd602c70a1e7ad60ab0b8508e78168fe3d86bf03bf0a623049c78663b1c5ee3c4',
                       os.path.abspath(os.path.join(R, '..', '..', 'bc30', 'tprof')), 'tprof bc30', 'PROFILER BC30'),
    'tdwbc30': Program('tdwbc30', 'TDW.EXE of 3.0', TDW30, '69499bf21c1639430d59fd3f446e4c368cf6cc9deeaed7f879bd0317e545f3c5',
                       os.path.abspath(os.path.join(R, '..', '..', 'bc30', 'tdw')), 'tdw bc30', 'TDW BC30', windows=True),
    'tprofwbc30': Program('tprofwbc30', 'TPROFW.EXE of 3.0', TPROFW30, 'f80042f478c0f3f9d2bfb468e9daaf1a5d78908a225db2aec00960e09588e898',
                       os.path.abspath(os.path.join(R, '..', '..', 'bc30', 'tprofw')), 'tprofw bc30', 'TDW PROFILER BC30', windows=True),
    'tdw': Program('tdw', 'TDW.EXE', TDW, '75b2194c975590b6a788b40699224a8d08697d97ecf1f67a801f33f71acd4501',
                   os.path.abspath(os.path.join(R, '..', 'tdw')), 'tdw', 'TDW', windows=True)}


def with_crlf(path, directory):
    """a copy of a source with CRLF line ends in DIRECTORY; several tools may make it at once"""
    data = open(path, 'rb').read().replace(b'\r', b'').replace(b'\n', b'\r\n'); copy = os.path.join(directory, os.path.basename(path))
    os.makedirs(directory, exist_ok=True)
    if not os.path.exists(copy) or open(copy, 'rb').read() != data:
        new = '%s.%d' % (copy, os.getpid()); open(new, 'wb').write(data); os.replace(new, copy)
    return copy


def choose(arguments):
    """the program that a tool shall work on; takes --tprof out of the list"""
    for key in PROGRAMS:
        if '--' + key in arguments:
            arguments.remove('--' + key)
            return PROGRAMS[key]
    return PROGRAMS['td']


def program_at(directory):
    """the program whose tables are in a directory"""
    return next((p for p in PROGRAMS.values() if os.path.realpath(p.home) == os.path.realpath(directory)), PROGRAMS['td'])


def sources_in(src, *kinds):
    """the sources in the directories of SRC, a src/; KINDS are the ends of their names. The headers in include/ are none"""
    return sorted(os.path.join(r, f) for r, ds, fs in os.walk(src) for f in fs
                  if f.endswith(kinds or ('.C', '.ASM')) and os.path.relpath(r, src).split(os.sep)[0] != 'include')


def find_source(name, *places):
    """the path of a source by its name alone, which no other one has; from ../td/src, or from the src/ directories PLACES. Or None"""
    return next((f for d in places or (os.path.join(R, 'src'),) for f in sources_in(d) if os.path.basename(f) == os.path.basename(name)), None)


Seg = collections.namedtuple('Seg', 'index para start end flags base code stubs relocs')


class Image:
    def __new__(cls, path=TD):
        if isinstance(path, Program) and path.windows:
            sys.path.append(os.path.join(R, '..', 'tdw', 'tools'))
            import neimage
            cls = neimage.NeImage
        return object.__new__(cls)

    def __init__(self, path=TD):
        if isinstance(path, Program):
            path = path.exe
        self.program = next((p for p in PROGRAMS.values() if p.exe == path), None)     # None for any other file
        d = self.d = open(path, 'rb').read()
        self._names, self._funcs = {}, None
        header = struct.unpack_from('<H', d, 8)[0] * 16
        if d[header - 0x200:header - 0x1FE] == b'AI':
            return self._protected(struct.unpack_from('<I', d, header - 0x200 + 12)[0])
        last, pages, nrel, hp = struct.unpack_from('<4H', d, 2)
        self.hdr = hdr = hp * 16
        self.end = end = (pages - 1) * 512 + last if last else pages * 512
        if d[end:end + 4] != b'FBOV':
            sys.exit(path + ': no FBOV block')
        self.ovr = end + 16
        self.segtab, n = struct.unpack_from('<II', d, end + 8)
        rt = struct.unpack_from('<H', d, 0x18)[0]
        self.rel = sorted(hdr + s * 16 + o for o, s in (struct.unpack_from('<2H', d, rt + 4 * i) for i in range(nrel)))
        self.segs = []
        for i in range(n):
            para, mx, fl, mn = struct.unpack_from('<4H', d, self.segtab + 8 * i)
            stubs, relocs = {}, []
            if fl & 2:
                s = hdr + para * 16
                pos, size, relsize, count = struct.unpack_from('<IHHH', d, s + 4)
                base = self.ovr + pos
                code = d[base:base + size]
                relocs = list(struct.unpack_from('<%dH' % (relsize // 2), d, base + size))
                stubs = {0x20 + 5 * k: struct.unpack_from('<H', d, s + 0x22 + 5 * k)[0] for k in range(count)}
                start, stop = 0, size
            else:
                base = hdr + para * 16 + mn; start, stop = mn, mx
                code = d[base:hdr + para * 16 + mx] if mx > mn and not fl & 4 and mx != 0xffff else b''
                if fl & 1:
                    a, b = bisect.bisect_left(self.rel, base), bisect.bisect_left(self.rel, base + len(code))
                    relocs = [x - base + mn for x in self.rel[a:b]]
            self.segs.append(Seg(i, para, start, stop, fl, base, code, stubs, relocs))
        self.bypara = collections.defaultdict(list)
        for s in self.segs:
            if s.end > s.start or s.stubs:
                self.bypara[s.para].append(s)
        # DGROUP: the segment with the start-up module's banner 4 bytes in
        banner = d.find(b' - Copyright 1989 Borland Intl.')
        self.dgroup = next(s for s in self.segs if not s.flags & 1 and s.base <= banner < s.base + len(s.code))

    # ---- a protected-mode program of the A.I. Architects extender (TD286.EXE)
    def _protected(self, at):
        """The program behind the driver and the kernel: a header 'XP' of 68h bytes, the descriptors, the image. There are no
        overlays and no relocations left: a far address holds a selector. Each segment has a data selector (k * 16 + 7) and a code
        selector (k * 16 + 15), and .para is the latter, but for DGROUP. A descriptor gives the paragraph where a segment
        begins, not the byte, nor its length: .start is found from the code, and .end is where the next one starts"""
        d = self.d
        if d[at:at + 2] != b'XP':
            sys.exit('no protected-mode program in it')
        table, count, image, size = struct.unpack_from('<4I', d, at + 4)
        self.hdr, self.end, self.segtab = at + image - 0x100, len(d), at + table        # the 100h bytes in front are the PSP's
        self.selectors = {}
        for k in range(count):
            limit, low, high, kind = struct.unpack_from('<HHBB', d, at + table + 8 * k)
            self.selectors[8 * k + 7] = (low | high << 16, limit, kind)
        base = lambda s: self.selectors[s][0]
        group = d.find(b'Turbo-C - Copyright', self.hdr) - self.hdr - 4
        data = next(s for s, x in self.selectors.items() if x[0] == group and s > 15)
        code = [s for s in sorted(self.selectors) if s % 16 == 15 and s > 15 and base(s) < group]
        # where each begins: behind the last function of the segment before it, and not behind the first place in it that a far
        # call names
        first = [self.hdr + base(s) for s in code] + [self.hdr + group]
        called = collections.defaultdict(set)
        for m in re.finditer(b'\x9a(?=(..)(..))', d[first[0]:first[-1]], re.S):
            o, v = struct.unpack('<2H', m.group(1) + m.group(2))
            called[v].add(o)
        for m in re.finditer(b'\xb8(..)\x50\xb8(..)\x50', d[first[0]:first[-1]], re.S):      # a pointer to a function as an argument
            v, o = struct.unpack('<2H', m.group(1) + m.group(2))
            if v in code: called[v].add(o)
        z = self.hdr + group
        pointed = collections.defaultdict(set)          # and the data: a function that does nothing is only a `retf' (SERIAL.C)
        for p in range(z, min(z + 0x10000, len(d)) - 3):
            o, v = struct.unpack_from('<2H', d, p)
            pointed[v].add(o)
        starts = [0]
        for k in range(1, len(code)):
            a, z = first[k - 1], first[k]
            if z == a:                                      # two segments begin in one paragraph: the first one has only one function
                starts.append(self._one(Seg(0, 0, 0, first[k + 1] - z + 16, 1, z, d[z:first[k + 1] + 16], {}, []), starts[-1])[0])
                continue
            small = first[k + 1] == z                       # which may be a single `retf' (EMPTY.C)
            before = Seg(0, 0, 0, z - a + 16, 1, a, d[a:z + 16], {}, [])
            after = Seg(0, 0, 0, first[k + 1] - z + 16, 1, z, d[z:first[k + 1] + 16], {}, [])
            low = max([self._one(before, o)[0] - (z - a) for o in called[code[k - 1]] if z - a - 0x600 < o < z - a + 16]
                      + [self._one(before, o)[0] - (z - a) for o in pointed[code[k - 1]] if z - a <= o < z - a + 16 and d[a + o - 1] == 0xCB] + [0])
            high = min([o for o in called[code[k]] if o >= low] + [15])
            begin = max(low, 0)
            for o in range(max(low, 0), min(high, 15) + 1):
                e = d[z + o - 3:z + o]
                if e[2] == 0xCF and re.match(rb'(\x5f)?(\x5e)?(\x8b\xe5)?\x5d[\xc3\xcb]', d[z + o:z + o + 6]): continue     # after an `iret' in C
                if d[z + o:z + o + 3] == b'\xCD\x21\xCB': continue            # `int 21h, retf' is an end, not a function (AIKERNEL.ASM)
                if e[2] in (0xC3, 0xCB, 0xCF) or e[0] in (0xCA, 0xC2) and e[2] == 0:
                    end, near, _ = self._one(after, o)
                    if (end > o + 1 or small or o in pointed[code[k]]) and not any(n > after.end for n in near):
                        begin = o
                        break
            else:
                begin = min(high, 15) if high < 15 else begin
                if not begin and d[z - 1]:              # texts end the segment before (HINTTEXT.C): their last zero is its, too
                    begin = d.find(0, z, z + 15) - z + 1 if all(31 < x < 127 for x in d[z - 3:z]) else int(d[z] == 0)
            starts.append(min(begin, 15))
        self.segs, self.bypara, self.ovr, self.rel = [Seg(0, 0, 0, 0, 1, 0, b'', {}, [])], collections.defaultdict(list), None, []
        for k, s in enumerate(code):
            a, b = first[k] + starts[k], first[k + 1] + (starts[k + 1] if k + 1 < len(code) else 0)
            self.segs.append(Seg(k + 1, s, starts[k], b - first[k], 1, a, d[a:b], {}, []))
        z = self.hdr + group
        self.segs.append(Seg(len(code) + 1, data, 0, 0x10000, 0, z, d[z:z + 0x10000], {}, []))
        for s in self.segs[1:]:
            self.bypara[s.para].append(s); self.bypara[s.para - 8 if s.flags & 1 else s.para].append(s)
        for s, t in zip(self.segs[1:], self.segs[2:]):
            if s.base - s.start == t.base - t.start:        # calls have the second one's selector for both
                self.bypara[t.para].append(s)
        self.dgroup = self.segs[-1]
        for s in self.codesegs():                   # the selectors in the instructions
            for i in Decoder(16, s.code, ip=s.start):
                n = i.len
                if i.is_invalid or i.flow_control != FlowControl.CALL and i.mnemonic not in (Mnemonic.MOV, Mnemonic.PUSH, Mnemonic.JMP):
                    continue
                v = struct.unpack_from('<H', s.code, i.ip - s.start + n - 2)[0] if n > 2 else 0
                if s.code[i.ip - s.start] in (0x9A, 0xEA) and v in self.bypara or n >= 3 and v > 15 and v in self.bypara and i.op_kind(i.op_count - 1) == OpKind.IMMEDIATE16 and v % 16 in (7, 15):
                    s.relocs.append(i.ip + n - 2)
        for p in range(z, z + 0x10000 - 4):         # and in the data: a pointer to a function
            o, v = struct.unpack_from('<2H', d, p)
            if v % 16 == 15 and v in self.bypara and self.segs[self.bypara[v][0].index].start <= o < self.bypara[v][0].end:
                self.rel.append(p + 2)

    def name(self, i):
        return ('ovr' if self.segs[i].flags & 2 else 'seg') + '%03d' % i

    def index(self, name):
        return int(re.fullmatch(r'(?:seg|ovr)?(\d+)(?:_\w+)?', name).group(1))

    def codesegs(self):
        return [s for s in self.segs if s.flags & 1 and s.code]

    def ds(self, off, n):
        return self.d[self.dgroup.base + off:self.dgroup.base + off + n]

    def resolve(self, value, off, overlaid):
        if overlaid:
            if value % 8 or value // 8 >= len(self.segs):
                return None
            s = self.segs[value // 8]
        else:
            c = [s for s in self.bypara.get(value, []) if s.stubs or s.start <= off < max(s.end, s.start + 1)]
            if not c:
                return None
            s = c[0]
        if s.stubs:
            return (s.index, s.stubs[off]) if off in s.stubs else None
        # an overlaid caller may name one of several segments that share a paragraph
        if not s.start <= off < s.end:
            for t in self.bypara.get(s.para, []):
                if t.start <= off < t.end:
                    s = t
        return s.index, off

    # ---- functions
    def far_targets(self):
        """{segment index: {offset}}: every far address held in a relocated place of code or data"""
        out = collections.defaultdict(set)
        for s in self.segs:
            for a, b in s.stubs.items():
                out[s.index].add(b)
        word = lambda p: struct.unpack_from('<H', self.d, p)[0]
        for s in self.codesegs():
            for r in s.relocs:
                p = s.base + r - s.start
                if self.d[p - 3] in (0x9A, 0xEA):
                    t = self.resolve(word(p), word(p - 2), s.flags & 2)
                    if t:
                        out[t[0]].add(t[1])
        for s in self.segs:
            if not s.flags & 1 and s.code:
                a, b = bisect.bisect_left(self.rel, s.base), bisect.bisect_left(self.rel, s.base + len(s.code))
                for p in self.rel[a:b]:
                    t = self.resolve(word(p), word(p - 2), 0)
                    if t and self.segs[t[0]].flags & 1:
                        out[t[0]].add(t[1])
        return out

    def functions(self, s):
        if self._funcs is None:
            self._funcs = {}
            self._targets = self.far_targets()
        if s.index not in self._funcs:
            self._funcs[s.index] = self._follow(s, self._targets[s.index])
        return self._funcs[s.index]

    def _follow(self, s, entries):
        done, todo, spans = set(), sorted(entries), []
        cut = lambda o: s.code[o - s.start:o - s.start + 16]
        while True:
            while todo:
                f = todo.pop(0)
                if f in done or not s.start <= f < s.end:
                    continue
                done.add(f)
                end, calls, near = self._one(s, f)
                spans.append((f, end - f, near))
                todo += calls
            # what follows a function directly is a function when it starts like one
            spans.sort(); ends = {a + n for a, n, _ in spans} | {s.start}
            starts = [a for a, _, _ in spans]
            for e in sorted(ends):
                k = bisect.bisect_left(starts, e)
                inside = k and spans[k - 1][0] + spans[k - 1][1] > e
                if e in done or inside or e >= s.end:
                    continue
                h = cut(e)
                if h[:3] == b'\x55\x8b\xec' or h[:2] in (b'\x56\x57', b'\x50\x53') or h[:1] in (b'\x56', b'\x57', b'\x1e', b'\x55'):
                    todo.append(e)
            if not todo:
                break
        # one that begins inside another is an entry or a label of it, not a function
        out = []
        for a, n, near in spans:
            if out and a < out[-1][0] + out[-1][1]:
                continue
            out.append((a, n, near))
        return out

    def _one(self, s, f):
        """follow one function from F: (end, near functions it calls, returns near?)"""
        seen, todo, end, calls, near = set(), [f], f, [], None
        while todo:
            p = todo.pop()
            while p not in seen and s.start <= p < s.end:
                ins = Decoder(16, s.code[p - s.start:p - s.start + 16], ip=p).decode()
                if ins.is_invalid:
                    break
                seen.add(p); end = max(end, p + ins.len)
                fc = ins.flow_control
                nxt = p + ins.len
                if fc == FlowControl.RETURN:
                    near = ins.mnemonic == Mnemonic.RET; break
                if fc in (FlowControl.CONDITIONAL_BRANCH, FlowControl.UNCONDITIONAL_BRANCH) and ins.op0_kind == OpKind.NEAR_BRANCH16:
                    t = ins.near_branch16
                    if fc == FlowControl.CONDITIONAL_BRANCH or t >= f:
                        todo.append(t)
                    if fc == FlowControl.UNCONDITIONAL_BRANCH:
                        break
                elif fc == FlowControl.CALL and ins.op0_kind == OpKind.NEAR_BRANCH16:
                    calls.append(ins.near_branch16)
                elif fc == FlowControl.INDIRECT_BRANCH:
                    if ins.op0_kind == OpKind.MEMORY and ins.segment_prefix == Register.CS and ins.memory_base == Register.BX:
                        t = self._base(s, p, ins.memory_displacement)
                        ent = self._table(s, f, p, t)
                        todo += ent; end = max(end, t + 2 * len(ent))
                    break
                elif ins.mnemonic in (Mnemonic.IRET, Mnemonic.JMP) and ins.op0_kind != OpKind.NEAR_BRANCH16:
                    break
                p = nxt
        return end, calls, near

    def _base(self, s, at, t):
        # a switch with two tables (values, then addresses) has the second at BX + displacement
        m = list(re.finditer(rb'\xb9(..)\xbb(..)\x2e\x8b\x07', s.code[max(0, at - 32 - s.start):at - s.start], re.S))
        return (struct.unpack('<H', m[-1].group(2))[0] + t) & 0xffff if m else t

    def _table(self, s, f, at, t):
        """the targets in a switch's jump table at T"""
        w = lambda o: struct.unpack_from('<H', s.code, o - s.start)[0] if s.start <= o <= s.end - 2 else 0xffff
        head = s.code[max(0, at - 32 - s.start):at - s.start]
        m = list(re.finditer(rb'\xb9(..)\xbb(..)\x2e\x8b\x07', head, re.S))        # values and addresses
        if m:
            n = struct.unpack('<H', m[-1].group(1))[0]
        else:
            m = list(re.finditer(rb'\x83\xfb(.)', head, re.S)) or list(re.finditer(rb'\x3d(..)|\x81\xfb(..)', head, re.S))
            if not m:
                n = 0
            else:
                g = next(x for x in m[-1].groups() if x)
                n = int.from_bytes(g, 'little') + 1
        return [w(t + 2 * k) for k in range(n)] if n < 600 else []

    # ---- names and listings
    def symbols(self, path=None):
        path = path or self.program and self.program.path('symbols.tsv')
        if path and os.path.exists(path):
            for l in open(path):
                if l[0] == '#' or not l.strip():
                    continue
                n, a = l.split('\t')[:2]
                self._names[a.strip()] = n
        return self._names

    def label(self, i, off):
        s = self.segs[i]
        keys = ['%04X:%04X' % (s.para, off)]
        if s.stubs:
            keys = ['%04X:%04X' % (s.para, e) for e, b in s.stubs.items() if b == off] + ['OVL:%04X:%04X' % (i, off)]
        for k in keys:
            if k in self._names:
                return self._names[k]
        return '%s_%04X' % (self.name(i), off)

    def listing(self, s, start, size):
        f = Formatter(FormatterSyntax.MASM)
        out, p, end, rel = [], start, start + size, set(s.relocs)
        tables = {}
        while p < end:
            if tables.get(p):                       # a table whose size is not known has 0 here
                n = tables[p]
                for k in range(n):
                    if p >= end: break
                    out.append((p, 'dw', '%04X' % struct.unpack_from('<H', s.code, p - s.start)[0])); p += 2
                continue
            ins = Decoder(16, s.code[p - s.start:p - s.start + 16], ip=p).decode()
            t = f.format(ins); note = ''
            if ins.mnemonic == Mnemonic.CALL and ins.op0_kind == OpKind.FAR_BRANCH16:
                r = self.resolve(ins.far_branch_selector, ins.far_branch16, s.flags & 2)
                t = 'call far ' + (self.label(*r) if r else '?%04X:%04X' % (ins.far_branch_selector, ins.far_branch16))
            elif ins.op0_kind == OpKind.NEAR_BRANCH16 and ins.op_count:
                if ins.mnemonic == Mnemonic.CALL:
                    t = 'call near ' + self.label(s.index, ins.near_branch16)
                else:
                    t = t.split()[0] + ' %04X' % ins.near_branch16
            else:
                off = None
                for k in range(ins.op_count):
                    kd = ins.op_kind(k)
                    if kd == OpKind.MEMORY and ins.memory_base != Register.BP and ins.memory_displ_size == 2:
                        off = ins.memory_displacement
                    elif kd == OpKind.IMMEDIATE16 and ins.immediate(k) > 0x90:
                        off = ins.immediate(k)
                sg = next((p + k for k in range(1, ins.len - 1) if p + k in rel), None)
                if sg is not None:
                    v = struct.unpack_from('<H', s.code, sg - s.start)[0]
                    q = self.segs[v // 8] if s.flags & 2 and v // 8 < len(self.segs) else next(iter(self.bypara.get(v, [])), None)
                    note = 'segment ' + (self.name(q.index) if q else '?')
                elif off is not None and ins.segment_prefix != Register.CS:
                    nm = self._names.get('DS:%04X' % off)
                    raw = self.ds(off, 40)
                    z = raw.split(b'\0')[0]
                    if nm:
                        note = nm
                    elif len(z) > 2 and all(32 <= c < 127 or c in (10, 13, 9) for c in z) and off < len(self.dgroup.code):
                        note = repr(z.decode('latin1'))
                if ins.flow_control == FlowControl.INDIRECT_BRANCH and ins.segment_prefix == Register.CS and ins.memory_displ_size:
                    n = len(self._table(s, start, p, ins.memory_displacement)); T = self._base(s, p, ins.memory_displacement)
                    tables[T] = n
                    head = s.code[max(0, p - 32 - s.start):p - s.start]
                    m = list(re.finditer(rb'\xb9(..)\xbb(..)\x2e\x8b\x07', head, re.S))
                    if m: tables[T - 2 * n] = n
            out.append((p, t, note)); p += max(ins.len, 1)
        return out
