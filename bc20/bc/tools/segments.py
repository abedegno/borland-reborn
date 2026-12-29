#!/usr/bin/env python3
"""segments.py: writes ../segments.tsv, every code segment of BC.EXE with the BCC source it is compiled from, and a
guess of what it is where BCC has no source for it. Uses the result of the last full run of compare.py (build/state.json) and of gather.py (build/gather.json)."""
import collections, json, os
from image import Image

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# What the segments without a BCC source seem to be. The evidence is the text they use (S), the segments they call and
# are called from (C), or neither (?).
GUESS = {}
for line in '''
0043 ? run-time or memory helpers in assembler
006C ? long arithmetic helper
0074 S driver of the IDE: compile, make, link and transfer to other programs
01E0 C small helper of the project manager
01E9 S starting DOS programs and the DOS shell; swapping the IDE out
02C3 C fatal errors of the memory manager
02D0 C searching and copying in assembler
02E4 C small helper of the memory manager
02EE S memory manager: EMS, extended memory and the swap file
038B S screen modes and interrupt vectors
03A0 S message and error text
03FF S screen and windows
0496 S critical errors and system messages
04EF C screen output in assembler
0503 C debugger: exchanging the user's screen
0524 C room left in the heap
0528 C screen output in assembler
053C C memory manager
056B C memory manager
0AC8 C handles of the memory manager
0AF3 C directory list
0B03 S file names and paths; critical disk errors
0BFC C small helper of the search
0BFD C small helper
0BFF C interrupt vectors
0C06 S string and number helpers in assembler
0C25 S memory manager and overlays
0CD7 ? run-time library
0D30 C run-time library: interrupt vectors
0D54 ? run-time library
0D58 ? run-time library
0E1E C run-time library: floating point for the debugger
0E68 C run-time library: floating point output
115B ? empty but for 16 bytes
115C S options dialog: code generation, memory model
115E S status box of compile, link and make
1164 S options dialog: entry and exit code
1166 S main menu and the table of commands
1168 C commands of the menu
1171 S options dialogs: make, linker, directories
1173 S running the compiler from the IDE
1177 C calling TLINK in the IDE
117A S File menu
117C S message window
1183 S options dialog: optimisation
1185 S options dialog: source
118A S options dialogs: compiler messages
118C ? helper of the keyboard or the editor
1190 C editor windows
1194 C long arithmetic helper
1197 S breakpoints
11A3 S breakpoint dialogs
11A5 ? screen data
11A7 S project and configuration files (TCCONFIG.TC, .PRJ, .DSK)
11AE C file names
11B2 C debugger: running and stepping
11B5 S file dialogs
11B7 S start and end of the IDE
11C0 S evaluate and modify dialog
11C2 S DOS shell
11C6 C window list
11CD S about and error boxes
11CF S opening files
11D6 S dialog boxes and menus
11EC S directory lists of the file dialogs
11F4 S editor
1205 C editor helper
120A S editor: files (NONAME.CPP)
1217 S options dialogs: environment
1219 S editor: saving files and backups
121F S search dialogs: find, replace, go to line
1221 C help window
1225 C help window
122A S help file (TCHELP.TCH)
122E C help file
1231 S help: text and index
1238 S command line of BC
123A S start of the IDE: configuration and project
123E S inspector windows
1245 S inspectors and expression evaluation
124A C editor windows
1250 C editor windows
1254 C editor or window helper
125A C window helper
125F S project window
1266 S project dialogs
1268 C main loop: keys and commands
1270 C commands of the editor
1281 S input fields and history lists
1298 ? six bytes
129A C watch window or menus
129E C numbers in assembler formats; windows
12A1 C window drawing
12A4 S status line
12A6 S message texts
12A8 C small helper of the main loop
12AB S transfer to other programs and their message filters
12B5 C compiler's file input from the editor's buffers
12BA C lists in handles
12BF C start of a compilation
12C5 C windows
12D8 C help window
12DC S transfer programs: list and dialog
12DE S transfer programs: defaults
12E0 S inline assembler tables
12EC S message window: compiler and linker messages
12F5 C debugger: symbol tables
1300 C debugger: symbol tables
1304 C debugger: values
1307 S debugger: program start and names of the run-time library
130B S debugger: types and values as text
1314 S debugger: values as text
131A S debugger: evaluation of expressions
1326 C releases the debugger's pool
1329 S debugger: format of values
1330 C debugger: format of values
157A S TLINK
15B0 S messages of the linker and IMPLIB
15B6 C screen and window primitives in assembler
15D2 C screen or keyboard in assembler
15DA C memory manager in assembler
15E8 C strings in assembler
15FB C main loop helper in assembler
1604 C main loop helper in assembler
160B C search in assembler
1628 C small helper of the editor
1639 C text buffers of the editor, in assembler
164A C text buffers of the editor, in assembler
1653 C editing commands, in assembler
1676 ? not known
'''.strip().split('\n'):
    para, how, what = line.split(None, 2); GUESS[int(para, 16)] = (how, what)
HOW = {'S': 'from its text', 'C': 'from its calls', '?': 'weak'}


def x_part(source):
    """does gather.tsv name single functions of SOURCE?"""
    return any(l.split('\t')[1] == source and len(l.rstrip('\n').split('\t')) > 2 and l.split('\t')[2].strip() for l in open(HERE + '/gather.tsv') if l[0] != '#')


def main():
    I = Image(); state = json.load(open(HERE + '/build/state.json')); by = collections.defaultdict(list)
    for r in state:
        if r.get('seg'): by[int(r['seg'], 16)].append(r)
    made = json.load(open(HERE + '/build/gather.json'))        # segments made of single functions of several sources
    out = ['paragraph\tkind\tbytes\tstate\tsource or guess\tbasis\n']; n = collections.Counter(); size = collections.Counter()
    for g in I.code:
        length = len(g.code); rs = sorted((r for r in by[g.para] if r['ratio'] >= .3 or r['exact']), key=lambda r: (r['at'] or 0, r['file']))
        if not length: st, what, how = 'empty', 'only the header of the overlay', ''
        elif made.get('%04X' % g.para, {}).get('exact'):
            src = made['%04X' % g.para]['sources']; st, how = 'exact', 'compiled'
            what = ' '.join(x.replace('../../', 'bc20/') for x in src) + (' (some functions of it)' if len(src) == 1 and x_part(src[0]) else ' (some functions of each)' if len(src) > 1 else '')
        elif rs and all(r['exact'] for r in rs) and sum(r['size'] for r in rs) >= length - 2: st, what, how = 'exact', ' '.join(r['file'] for r in rs), 'compiled'
        elif rs and (sum(r['size'] for r in rs) > length * .5 or g.para not in GUESS):
            st, what, how = 'partial', ' '.join(r['file'] + ('' if r['exact'] else ' (%.1f%%)' % min(100 * r['ratio'], 99.9)) for r in rs), 'compiled'
        else:
            how, what = GUESS.get(g.para, ('?', 'not known')); how = HOW[how]; st = 'none'
            if rs: what += '; holds ' + ' '.join(r['file'] for r in rs if r['exact'])  if any(r['exact'] for r in rs) else ''
        n[st] += 1; size[st] += length
        out.append('%04X\t%s\t%d\t%s\t%s\t%s\n' % (g.para, 'overlaid' if g.overlay else 'resident', length, st, what, how))
    open(HERE + '/segments.tsv', 'w').writelines(out)
    for k in ('exact', 'partial', 'none', 'empty'): print('%-8s %4d segments %7d bytes' % (k, n[k], size[k]))


if __name__ == '__main__': main()
