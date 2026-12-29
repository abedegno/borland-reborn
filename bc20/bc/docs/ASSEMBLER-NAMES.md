# What the link of BC.EXE says about its assembler modules

Two things found while the editor engine was recovered. Both concern every overlay module written in assembler.

## The order of an overlay's stub entries shows the names of assembler modules

Each public function of an overlay has an entry in the overlay's stub. For modules assembled by TASM the order of
these entries depends on the spelling of the public names, so it is evidence about names that are not in BC.EXE.

**The rule** (run: TASM 2.51 with `/ml /m3`, TLINK 4.0 with `/o`, 12 functions in three modules of one segment):

- TASM hashes a name with `h = rol16(h, 5) xor c`, from 0 on, for each character. The place in its table is
  `h and 8191`; when that is taken, 11 further. It writes the public names in ascending order of the place. The
  order in the source does not matter. Every symbol of the module takes a place, and
  TASM's own words (`END`, `LSL` and about 760 more) took theirs before, so only a real assembly shows the order
  for certain.
- TLINK makes the entries of one module in the reverse of that order.
- The modules of a segment come in the order: the first one, then from the last one to the second.

This holds for TASM. BCC orders its public names by another key (`exhume/profiles/borland-tc101/bssorder.py`).

**The editor's commands were very probably called `MCMD_...`.** A prefix changes the hash of a name only through one
16-bit state, so all possible common prefixes can be tried with 65,536 states. TEMC's command names, in upper case
with underscores (`CURSOR_LEFT`), give 60 pairs of neighbours in the stubs. One state puts 50 of them in the
original order. That is the state of `MCMD_`. Over all states of the same names the mean is 30.0 and the standard
deviation 2.7; the next best state has 44. In the same way `EK_` puts 16 of 17 inner functions, named after their
commands, between the right neighbours; the next best state has 14.

**Not proved:**

- The prefixes. This is statistics, and other strings have the same state; `MCMD_` is the one of them that reads
  like a prefix. `EK_` rests on 17 names only, and those were our choice.
- The single names. 11 of TEMC's command names have other words in our sources, because with `MCMD_` they do not give the
  order, and most inner functions have no known name. For these we chose words that give the order. Such words can nearly always be found, so the order does not confirm them.
- The order of the editor's own modules in a link of BC.EXE. The rule for modules was run with three small ones.

## An assembler module can have equal bytes and still not link

Nine modules of the editor engine had every byte and every relocation of the original, and TLINK refused the
only one of them that was linked in a test, EDITMEM.ASM, with "Fixup overflow". They have `assume ds:EDITDATA`, a segment `at 0`, and read variables of DGROUP with
`ds:editData`. TASM then writes a fixup that counts from EDITDATA and not from DGROUP. The bytes of the object are the same,
and a check that puts the known address in does not look at what a fixup counts from.

There were 64 such references. `assume ds:DGROUP` at these places cures them, and `bc/tools/ideasm.py` tests for it.
EDITMEM, EDITUNDO and EDITOPT were then linked with a small test program, which ran.

## The order of the relocations shows where names were declared

- **The rule** (read in TASM 2.51's source, [OBJECT.ASM](../../tasm/src/OBJECT.ASM); a simulation of it gave the order of TASM's own objects in all 13
  sources tried): a line that uses a name not declared yet gives no fixup at first. At `END` TASM takes these lines again, in order, and puts their fixups
  as a group in front of the data that is being written there. TLINK keeps the order in the relocation table.
- So an `EXTRN` behind the code gives another order than one in front of it, with the same bytes. `global` acts like a late `EXTRN` here.
- A field of a segment `at 0` makes a fixup, a field of a structure none. The number of fixups moves the groups, too.
- Seven modules came out in the original order this way (run): six of the editor engine with their `EXTRN` lines at the end, and TLINK's REPORT.ASM.
  That Borland's sources looked like this is inferred: another source can give the same order.
- BCC writes the fixups of a record (up to 1,024 bytes) from the last to the first. One falling run across two C files shows that they were one file.
