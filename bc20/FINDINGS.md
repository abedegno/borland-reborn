# Borland C++ 2.0: bugs and oddities in the original programs

Decoding the tools turned up mistakes in Borland's own code. They are kept as they are: every
program here rebuilds byte for byte, bugs included. Each one has a comment at its place in the
source. This page lists them in one place; the tool's README and source say more.

Addresses are those the sources carry in their `;@` comments (image addresses), or the routine
names where a source has no addresses. "Inferred" marks a reading of the code that has not been
tested by running the program.

## The compiler and preprocessor

[bcc/docs/FINDINGS.md](bcc/docs/FINDINGS.md) has the compiler's list. Among them, `strrchr`
reads one byte before an empty string, and freed precompiled-header file space is never reused.
Also, in the overlay manager's extended-memory code (bcc's and cpp's OVREXMEM.ASM), the XMS
version check `cmp [bp-22h],31h` is always true, because the major version is in the high
byte, so XMS is always tried.

- **Some ordinary `double` constants are stored slightly wrong.** `0.0018262` becomes 0.00182619999999822, and `0.0009131`,
  `0.0067971` and `0.0135942` are off in the same way, by about 1 part in 10^12. When a constant is rounded from `long double` to
  `double`, a carry is lost if the 13 bits above the cut are all ones: `sub bx, bx` clears the carry flag just before the
  `adc`s that need it (`RTL_LDOUBLE_ROUND_TO_DOUBLE`, [LDRNDDBL.ASM](bcc/src/float/LDRNDDBL.ASM)). About 1 in 34,000 constants with
  six or seven decimal places is affected; one with five or fewer cannot be. `float` constants are right. Seen by compiling
  with Turbo C 2.01, Turbo C++ 1.00 and 1.01 and Borland C++ 2.0; Turbo C 1.5 stores all of them correctly. Turbo
  Debugger has the same code.

- **In C++, two based pointers with different bases count as one type.** After `int _seg *sa; int near * "sa" a;` and the same with `sb` and
  `b`, the function `int fb(void) { return *b; }` loads its segment from `sa`: wrong code, without a message. As C the same source is
  right, and so is the IDE's compiler (`BC /b`), which has the function in C. The compiler's assembly version compares one
  field twice and the base never (`FIND_EQUIVALENT_TYPE`, [CPPSCOPE.C](bcc/src/cpp/CPPSCOPE.C)). It takes the undocumented
  form with the base in quotation marks. Seen by compiling with the original `BCC.EXE`.

- **Some legal inline functions hang the compiler.** After `int h(int); inline void f(int a) { int(h(a)); }` a call `f(1);`
  never compiles: BCC stops there for ever, without a message. A statement in an inline function that starts with the name of a
  built-in type has no value in the code that expands it (`PARSE_INLINE_STATEMENT`, [INLINEXP.C](bcc/src/expr/INLINEXP.C)). `(int)h(a);`
  is all right, and so is the same function with `-vi-` or `-v`, which do not expand it. Seen by compiling with the original `BCC.EXE`.

- **`__emit__` with a long constant is a fatal error** ("Bad call of intrinsic function"), though the code for it is there: a
  `return` is missing. With an argument that is no constant the same error comes again and again until the error limit; with `-j0` it
  never stops ([INTRINS.C](bcc/src/codegen/INTRINS.C)). Both seen by running.

- **In C, comparisons that are always true get no warning.** `u >= 0`, with an unsigned `u`, and `c <= 127`, with a `char`, are
  silent; as C++ both give "Constant out of range in comparison". The check gets the operator of the left operand, not of the comparison
  ([EXPRPARS.C](bcc/src/expr/EXPRPARS.C)), so `(a <= b) == 32767` gets the warning and `(a < b) == 32767` does not. Seen by running.

## TLINK and TLINKX.OVY's core

The entries marked (run) were seen by running TLINK.EXE on small modules ([tests/bugs](tests/bugs)).


- SUM_DEBUG_COUNTS (TLINK 04AD1; TLINKX.OVY 04AA1) adds the modules' coverage-record count to `es:[3E6h]`, which
  is RECORD_DATA_SEGMENT. All the other totals go to the debug header at 4D8h, and pass 2
  overwrites 3E6h before anything reads it, so this total is lost.
- Unknown OMF record types are skipped without a message (run): BAD_RECORD and SKIP_TYPDEF fall into
  LEAVE_REST_OF_RECORD. SKIPPED_RECORD_COUNT is counted and cleared but never read.
- WRITE_FAR_STRING reads OUTPUT_POINTER through the string's segment. It works only because its
  one caller passes a string in TLINK's own tables.
- An EXPDEF export keeps the raw OMF flag byte, which later code reads with the `.DEF` meanings,
  so its ordinal is lost and its name is always resident (run).
- **Export ordinals with a gap of more than 255 go wrong** (run). A `.DEF` file with the ordinals 1, 2 and 300 gives an entry
  table in which the third entry is number 44, without a message, while the table of names says 300. The gap is
  written as one byte (`SKIP_ORDINALS_BUNDLE`, [DEFFILE.ASM](tlink/src/core/DEFFILE.ASM)).
- Ordinals from 32768 up are compared as signed numbers (run): with 1, 2 and 40000 TLINK warns of "Duplicate ordinal (1)" and
  leaves 1 and 2 out of the entry table.
- A number after the class on a `.DEF` SEGMENTS line is stored but never read (run: it changes nothing).
- P1_COMDEF_NAMES (TLINK 022C4; TLINKX.OVY 02294) gives each COMDEF or LCOMDEF name its
  externals-table slot in one place only. When a name is already communal with the other kind
  (typed segment against far or near), it warns "%s conflicts with module %s" and jumps to the next
  name (TLINK 024BF; TLINKX.OVY 0248F) without adding a slot. External indexes count slots from
  the module's first one, and pass 2 skips EXTDEF and COMDEF records and uses the pass 1 table
  (DECODE_FIXUP has no bounds check). So after a conflict, every later external index of that
  module, and any fixup to the dropped name, gets the next slot's symbol. The module's last index
  reads the next module's first slot. A warning leaves the exit code at 0, so wrong fixups are
  written with no error (run: `_one` got the address of `_two`, and `_two` that of `_three`). Library modules read through an extended dictionary are not affected:
  their slots come from ADDEXTERN, which drops nothing.
- Frame threads are decoded with `shl` where `shr` was needed (TLINK 0212E in P1_FIXUPP_NE and
  04117 in FIXUPP2; TLINKX.OVY 020FE and 040E7). The stored method is the thread number's low
  bit times 4, so 0 or 4. An F3, F4 or F5 thread then puts the parse out of step, and in pass 2
  only an F0 thread on an even number or an F1 thread on an odd number gets the right frame (run).
  Programs for DOS suffer too, for only their pass 1 (FIXUPP1) uses `shr`: with the group in thread 0 a word got the
  offset 35h in place of 25h without a message. For Windows the same module gave "Fixup overflow".
- Pass 1 masks a fixup's data offset with `and di,3Fh` (TLINK 01E92 and 02174; TLINKX.OVY 01E62
  and 02144), keeping 6 of its 10 bits, before it looks up the LIDATA repeat count. A fixup past
  byte 63 of LIDATA data can get the wrong repeat count, so the relocation totals are wrong. Run: with 200
  segment addresses in a repeated block after the 64th byte, the EXE got a header of 512 bytes for a table of 800, and the
  rest of the table lay over the start of the program. There was no message.
- Every segment index is turned into its 10-byte entry with an 8-bit `mul ah` (first at TLINK
  016DA; TLINKX.OVY 016AA), so only the low byte of the index counts. A module with more than 256
  segments gets wrong segments without an error (run: the data of segment 257 lay over that of segment 1).
- DEF_CLASS_NUMBER (TLINK 0A8F9; TLINKX.OVY 0A609): in a `.DEF` file, a decimal number that starts
  with 0 counts its next digit twice (run: `HEAPSIZE 012` gives 112). Hex numbers (0x...) are read correctly.
- SEGMENT_OVER_64K_REPORTED is tested (TLINK 06C2E; TLINKX.OVY 06A5E) but nothing sets it, so the
  "segment over 64K" error is not limited to one report.
- ASSIGN_FRAMES never resets its current group (CG_CURRENT_GROUP) when a group ends, so a later
  ungrouped frame over 64K is reported as a group over 64K, with the old group's name (run: "Group GRP exceeds 64K"
  for a group of 4 bytes).
- FAIL_EXIT (formerly FINISH) always ends with errorlevel 2. The usage screen (/h, /?, or no
  object file) ends there too (run).

## TASM and TASMX

- TASMX at 06584 loads the left operand's offset word into DS, where TASM.EXE loads its segment:
  probably a slip in the conversion to protected mode (inferred; not shown to misbehave).
- In TASMX, RETURN_CARRY_FAR always returns carry set, so the retry after a failed DOS
  allocation (INT 21h function 48h) is never taken: TASMX calls it where TASM calls RECLAIM_MEMORY
  (DOS_ALLOC_SEGMENT, and OBJ_FILE_INIT's record buffer).
- In TASM's M5, WRITE_TYPEDEF, WRITE_TYPEDEF_2, _3, _5, _6 and _7 have no callers by name, and no
  table points at them: OBJ_WRITE_DEBUG (M4, 133C2 onward) picks one with a compare chain on the item
  kind, loads its code offset into SI as a number (44E4h to 459Eh) and calls through SI. WRITE_TYPEDEF_4
  is only the shared tail of _3, reached by falling through.
- TASM's M6 has dead code at 041E6 to 0420A, right after EMIT_LONG_VALUE's closing jump: a routine
  that emits CX copies of AL and lists them (EMIT_FILL_BYTES, our name, with LIST_EMITTED_BYTES as its
  tail). Nothing calls it or jumps to it, by name or by number.
- The split of TASM's source at 0F9B0 cuts through a routine. PARSE_THREE_OPERANDS (M6, 0F95C)
  has no return before the end of M6's CODE0 piece at 0F9AF and runs on into M1's segment C0F9B
  with CS still frame 0. So the `call near ptr $-6Ch` at 0F9B0 (PARSE_THREE_OPERANDS_TAIL) goes to
  0F944 in PARSE_SECOND_OPERAND, not to CS:0FF94h past the end of the program. Borland's own module
  boundary is probably not at 0F9B0 (inferred).
- Bugs in TASM.EXE found by the full review of its names and comments (each checked against the
  code by a second reader; TASMX not checked for them unless said):
  - (Run.) WRITE_LINNUM's 32-bit path: `les di` at 13CC2 overwrites the group index in DI. When the
    record is full (13CCC), the new LINNUM record gets that buffer offset as its group index
    (13D05, 13D18). The 16-bit path reloads DI and is right.
  - WRITE_HEX_BYTES: with fewer than 2 hex digits, HEX_BYTES_SETUP returns with CX = 0 (`jcxz` at
    13D6F) and the LOOP at 13D4F runs 65536 times. Run: after `?debug S "x.c"` the line `?debug C E` makes TASM crash
    and leave an empty object file.
  - MEMBER_SIZE_DATA adds the carry back into the low word of INIT_MEMBER_SIZE (`adc [56A4h],0`
    at 0B6E0) instead of the high word at 56A6h.
  - END_RESPONSE_FILE: when a nested @file ends and the enclosing one is resumed with a full
    200h-byte read, it returns with the zero flag of `cmp ax,cx` at 15AEA set. NEXT_ARG_CHAR
    (15B9A) then gives AL = 0 once, and the command line parse stops if that comes between two
    arguments (the usual case, since @files end in CR LF). Run: with a nested @file in the first line and more than 512 bytes
    of options after it, TASM shows its help text, for it has not seen the file name; without the nested line it assembles.
  - OPERAND_TYPE_KIND jumps past its `pop` at 0593C (from 05937) for a size of 64K or more, so it
    would return through the saved BX. Such a size cannot occur in practice.
  - OFFSET_BODY's tests for address kinds 2 and 3 (066B1 to 066D1) never run: AL is still 0 from
    the `xor` at 06697.
  - The code after MATCH_OPERAND_SIZE at 09113 to 0912A has no label and is never reached.
- Bugs in TASMX only (TASM's code is right):
  - EXPR_MUL, with the number on the left and the register on the right: `mov di,[di+OPND_VALUE_HIGH]`
    at 06733 replaces the pointer in DI with the number's high word, and `mov bl,[di+OPND_VALUE_TOP]`
    at 06736 then reads the sign byte from that address. SIGNED_MUL negates the scale when BL is not
    0, so the scale can come out negated and the overflow test runs on the wrong product. TASM reads
    fixed DGROUP offsets (06320, 06324).
  - DEFINE_COMM_SYMBOL saves and restores `es:[LABEL_LENGTH]` and its high word without BP (0124E,
    01253, 0125B, 01260), while SET_SYMBOL_LOCATION writes `es:[bp+LABEL_LENGTH]` = 1 (01343). So a
    new communal's LABEL_LENGTH is left at 1. NEW_OBJ_COMM has already taken the real count (0122B).

## TKERNEL

[tkernel/README.md](tkernel/README.md), "Findings", lists each with its address. In short:
- TAKE_ANSWER (0B5FA): on an empty answer queue it pops one word more than it pushed.
- TRACE_CHAR (0BBC3) reads its wrap limit after DS has been switched to the screen.
- FCB_RANDOM_BLOCK_WRITE (09D6E) pops the pushed ES as the byte count, so each 4 KB chunk
  copies as many bytes as the selector's value.
- On reads and writes over 4 KB, the extended-FCB header is not skipped (09B6F, 09CF5).
- ALLOC_DOS_BLOCK (03CF4) and SELECTOR_FOR_LINEAR (03D70) pass the LDT index as the 386 "big"
  bit.
- RETURN_ZERO_AX clears carry, so error 1Ch can never be returned (03F86, 0411B).
- A byte count goes to DOS function 48h as a paragraph count (06C02).
- SVC_CALL_PM_CALLBACK (driver 02244) overwrites the DI the callback returned.
- INT21_E4 (0546B) checks its subfunction with `ja` where `jae` was meant: subfunction 4 jumps
  through the routine's own first word.
- RESIZE_SEGMENT (03BF5) stores the new size through ES while ES still holds the communication
  area.
- FIX_SELECTOR_FAULT and IS_INSTRUCTION_PREFIX skip 34h and 35h as prefixes; 64h and 65h (FS, GS)
  were probably meant (inferred).
- The driver's slot loops visit 33 slots, not 32; the 33rd lies on LOAD_SLOT_FILE's buffer.
  CLOSE_OWNER_SLOTS never clears its slot counter, so it starts at its caller's PK_FUNCTION, 2,
  and closes slot n+2 for a match at slot n.
- INT21_49_FREE_SEGMENT (034F5) never advances its index while it searches the reserved-selector
  list, so it loops for ever unless the selector is in the list's first word.
- WAIT_FOR_KERNEL takes only request kinds below 2Bh. The driver's request-table entries from 2Bh
  on are request 4's functions, which REQUEST_04 calls.
- The driver's DEVICE option (LINK_DRIVER_DEVICE, M1 0A2F1) links NUL to the EMMXXXX0
  pseudo-header instead of the AIA_OS header, which cuts off the rest of DOS's device chain.
- `ja` where `jae` was meant also in SVC_ENTRY (driver 00E9F, function 26h) and
  INT13_DISK_HANDLER (0B21C, AH 18h): each jumps through its own code bytes.
- SELECT_PACKET (driver 044AC) and GET_PACKET (0B6AB) compare with the time-out count instead of
  the limit, so the packet search runs past the busy table.
- SVC_SELECTOR_TO_LINEAR (driver 02A60) tests ZF where carry was meant: addresses below 10000h
  come back as 0. SVC_NAME_ADD_2 (02B4D) sends "add" where "delete" was meant.
- SVC_RUN_TASK (driver 02584) gives back the VCPI, XMS and INT 15h hooks after a single step.
- COPY_ENVIRONMENT (driver 02BC3) ignores its length, so the "truncated" environment overflows.
- Stack slips: INT05's BOUND path pushes AX twice (0634E); INT 10h AH 14h to 19h drops two
  return words (05E24); INT21_26 and INT21_50 jump on with words still pushed (066E9, 06719);
  SELECTOR_FOR_LINEAR drops four words where two were pushed (03D4D).
- FIND_NAME_ENTRY (027F7) matches a name against any entry it is a prefix of.
- MOVE_MEMORY_BLOCK (0313E) can leave two end-of-region signatures, losing the freed block.
- ALIAS_TASK_LDT and ALIAS_TASK_TABLES (03355, 033C8) do not test for a full LDT and then
  overwrite GDT entry 28h or the SEG_INFO alias.
- FREE_SELECTOR (03617) does not free the aliases of a pair freed through its code half;
  ALLOC_SELECTOR_PAIR (034E5) can return an odd pair.
- SET_SELECTOR_ATTRIBUTES (0453E) lets index 1000h pass; SET_ALIAS_BASE (044C1) mixes an offset
  and a linear base and patches the wrong descriptor for an alias with aliases.
- ALLOC_TASK_SELECTOR (056AD) loops for ever when its 32 selectors are all in use.
- FREE_RESERVED_SELECTORS (07D81) loses its index registers after the first entry;
  CLEAR_EXCEPTION_OWNER (0A923) compares through the wrong segment and is called with AX 0.
- CREATE_TASK (07795) leaks the task block when the LDT allocation fails.
- INT 21h 5Eh AL 3 copies to DS:DI (0753E); INT 21h 60h doubles the '\' at the root (07431).
- The mouse calls lose CX (0AFDC) and the old handler offset (0B065).
- INT13_READ_SECTORS divides with the caller's DX (0B316) and does not reset SI per chunk
  (0B3B5); DISK_WRITE_SECTORS compares the whole AX with 8, so every write aborts (0B3DF).

## TLINKX.EXE and BCCX.EXE (the loaders)

- DEBUG_ATTACH saves the INT 1Bh vector with its two words swapped, so INT1B_HOOK would jump to
  a wrong address if it passed control on.
- PROGRAM_EXITED loads SP from `[0F10h]`, a variable, where LOAD_FOR_DEBUG uses the constant
  0F10h (0F0Ch in BCCX); the constant was probably meant.
- LOAD_FOR_DEBUG reads `ds:[2Eh]` and `[30h]` as if DS held a PSP; it holds the server's data.
- INSTR_LENGTH tests prefix 26h twice, so its third prefix compare can never match.
- SAVE_TO_PACKET's step loop, after STEP_INSTRUCTION, compares IP with INT9_HOOK's offset but
  CS with its own segment, so the check can never match.
- EMS_FIND, EMS_OPEN, EMS_CLOSE, the extended-memory routines and 26 kernel request stubs are
  never called.
- OPEN_OWN_FILE (TLINKX 04B6F) has TKERNEL's harmless bug: its `pop es` has no push, so the ret
  returns past `call @@1` to the caller with ES a code offset.

## DPMILOAD

- AllocateMemory computes a linear base as segment × 4 instead of × 16.
- The module file is opened on every demand load and never closed.
- Two messages in the code segment are printed with DS not equal to CS, so they never print
  correctly.
- UNLOAD_SEGMENTS frees the first N table entries, not the segments that were loaded.

## MAKE and the run-time library

The first four were seen by running MAKE.EXE.

- **After one `$(name:old=new)`, every macro after it gets the same replacement.** With `A=one.c` and `B=two.c`, the command
  `echo $(A) $(B)` after a line with `$(A:.c=.obj)` becomes `echo one.obj two.obj`, without a message ([MACRO.C](make/src/MACRO.C)).
- **`.IGNORE` in a makefile stops all commands from running.** They are shown but not executed, as with `-n`; it
  should do what `-i` does ([PARSE.C](make/src/PARSE.C)).
- A blank before the `)` in `$(name )` hangs MAKE.
- A makefile that ends in a comment after blanks, with no line end behind it, hangs MAKE. A comment at the start of the line does not.

- MACRO.C `expand()` writes a `:old=new` replacement into the stored macro value without moving
  the rest, so a longer replacement overruns the text after it.
- MACRO.C `put()` writes the closing 0 one byte past the 2,048-byte `expbuf` when it is full.
- IFEXPR.C `charconst()` and `escchar()` read past the end of the string on an unclosed `'`.
- The swap stub (SWAP.ASM) keeps using the old file handle after reopening the swap file; this
  works only because DOS gives back the same number (inferred).
- The run-time's `__searchpath` tests `file != NULL || *file` where `&&` was meant.

## The run-time libraries

The library's mistakes are in every program linked with it. The first list was seen by running
a test program linked with Borland's own library; the second was only read in the code.

Seen running:

- **`mktime`** never returns for 29 February (tried with 1988 and 1992).
- **`printf`** with `0` and a width does not count the sign: `%05d` with -42 and `%+05d` with 42 give six
  characters, -00042 and +00042.
- **`unixtodos`** gives month 13 in the first hour of the year after a leap year: midnight on
  1 January 1993 becomes 1992-13-1.
- **`strftime`**: `%U` is one too low in a year that starts on a Sunday, and `%W` in one that
  starts on a Sunday or a Monday.
- **`ldiv`** gives the remainder the wrong sign when the divisor is negative: 7 / -2 leaves -1.
  `div` and the `%` operator are right.
- **`write`** in text mode returns -2, not -1, when the file cannot be written.
- **`fputs("")`** returns EOF, as if it had failed.
- **`strxfrm`** does not end its result with a 0.
- **Scrolling a text window by one line leaves the old text in the last row.** `cprintf("\r\n")` in the last row, or `delline`,
  shows that row twice; with `directvideo = 0` it is blank, as it should be. `puttext` writes outside the
  screen and says 1 where `gettext` says 0.
- **`fwrite`** to an unbuffered stream reports success when the write failed. **`fgetc`** of an unbuffered stream returns the last character
  again when the read failed. `ftell` after an error gives -20, or some such number, in place of -1.
- **`spawnv`** writes past the end of its block when the arguments are longer than DOS allows; with 252 characters
  `heapcheck` reported a corrupt heap.
- **`new T[n]`** multiplies in 16 bits: `new Four[16385]`, 4 bytes each, gives a block for one object, and 16,385 constructors run.
- A command line of `a"b"` gives two arguments, and `""` none.
- `fread` of a text stream with a one-byte buffer read nothing. `isatty` of a bad handle gives a bit of the old DX. `open` with
  neither read nor write permission makes the file all the same.
- **`realloc`** and **`farrealloc`** do not check for overflow: a request for 65,534 bytes, or
  for 4 GB, gives a small block as if it had worked. `farcalloc` does not check its product.
- **`heapcheckfree`** reports a corrupt heap (-1) where a wrong value (-3) was meant.
  `heapchecknode` calls an empty heap a bad node.
- **`scanf`**: `%[abc]` that matches no character goes on instead of stopping; `%p` takes text
  without a hexadecimal digit for the number 0; after `%*n` the rest of the format is misread;
  `%]` starts a set as `%[` does.
- **`sinh`** has the wrong sign below about -704: `sinh(-705)` is +7.5e305. `ldexp` returns a
  denormal number unscaled. `pow(2, -infinity)` is -infinity and `pow(0.5, +infinity)`
  +infinity; both should be 0.
- **Streams**: `ios::bitalloc()` always returns 0. A buffered `stdiobuf` returns zeros or
  old memory in place of the file's text. `ostrstream::seekp()` changes what `pcount()` counts from.
  `long double` input cannot read exponents beyond a `double`'s, up or down. `double` input leaves
  the variable unset when the number is out of range. `filebuf::sync()` on a text file does not
  count the carriage returns, so text is lost or read again. An unbuffered `filebuf` returns an old
  character on the read after the end of the file. `istream(int size, char *, int)` ignores
  the size. `istream::get` does not find a delimiter above 127. 70000 read into an `int` or `unsigned` is 4464,
  without an error; text that is no number sets a `long` to 0. Writing an infinity ends the program with "Floating point
  error: Overflow" (with the 8087 emulator).

- **The 8087 emulator**, compared with a coprocessor:
  - Storing a 32-bit integer (`FIST` and `FISTP dword`) with the default rounding, to nearest, gives
    80000000h for almost any number: 5, 2.5 and -5 among those tried. C programs do not notice,
    because a cast to `long` sets the rounding to chop first, which works.
  - `FDECSTP` does what `FINCSTP` should, and `FINCSTP` is an invalid operation.
  - `FSCALE` that overflows or underflows can have the wrong sign: 1 * 2^17000 is -infinity.
  - The square root of a negative number is infinity, not a NaN. `FYL2X` takes log2(0) for -16384.
    The shortcut for logarithms gives +infinity for 0.
  - `FSAVE` leaves the control and status words as they were.
- **`exp`** with a coprocessor leaves the rounding and precision changed.
- **`_fpreset`** and the start-up do not take over interrupt 75h on DOS 3.20, the version they test for:
  the two halves of the version number are the wrong way round.
- **Overlays**: `_OvrInitEms` allocates too little when its first page is not 0, and the program stops
  at the first swap. The test of the DOS version always passes.
- **Graphics** (with a test driver that only counts calls): `imagesize` gives 0 without an error for
  an image that is too large, and `installuserfont` loads the same name again as a new font.
- **Old streams**: `form()` writes past its 256-byte buffer; `snextc` loses the eighth bit; `get(char *, n)`
  writes its 0 one byte too far; a `filebuf` on a read/write handle cannot be read; an
  `ostream` on the caller's memory loses its buffer object.

Read in the code only:

- `fopen` can look past the table of streams when all are in use.
- `chsize` gives a
  byte count as the error code when the disk is full, and leaves the file position moved.
- `absread` and `abswrite` keep the drive's kind 12 bytes past their own variable. `hardretn`
  loses its argument. `clock` misses a second midnight. `delay` can be wrong when the timer wraps.
- `cgets` takes a size of 128 or more for a negative one.
- `printf("%.5s")` reads on to the end of an unterminated string.
- `farheapchecknode` can walk past the end of the heap.
- `atan2` passes its arguments to `matherr` the wrong way round.
- `strstreambuf` never sets `next_alloc`; when its array grows the old one is not freed.
  `stdiobuf`'s buffer end is 4 bytes past the memory.

## The run-time libraries for Windows (CWINS, CWINC, CWINM, CWINL.LIB)

Source: bc20/rtl/lib/win, and the `#ifdef _Windows` parts of lib/clib and lib/math.

- **Numbers are rounded wrongly when they are made into text** (UCVT.C, `__xcvt`; run). When rounding up turns an 8
  into a 9, the code takes the 9 for a 10: it writes 0 and carries one to the digit before. `sprintf("%.2g", 1.86)`
  gives 2 instead of 1.9, and `"%.3e"` of 3.88888 gives 4.000e+00 instead of 3.889e+00. The comparison is
  `cmp ..., '9'` with `jl`; it wants `jle`. BCC links this module into every program for Windows that prints
  floating-point numbers (seen in a link map).
- **A 5 after the last digit is rounded to the even digit even when more digits follow** (the same module; run).
  123.456 with one decimal gives 123.4, not 123.5; 1.25001 gives 1.2.
- **A long double is printed as nonsense** (the same module; run). The exponent is read where a double has it. 1.86L
  with `%.4Lg` gives 6.723e+221.
- **`ioctl` never reports an error in the compact and large models** (run). The test of whether DS has to be restored
  clears the carry flag before the jump that looks at it. For a handle that is not open it returns whatever DOS left in
  the registers, and errno stays 0.
- **`int86x` and `intr` with interrupts 25h and 26h** store CX in the code they make on the stack before CX is set (only
  read). The version for DOS sets CX first; the lines were moved when the alias selector was added.
- **`pow` leaves x on the 8087's stack** for a negative x with a power that is not whole (only read). The version for
  DOS has the missing instruction.
- **`_FpeDefault`'s text for a denormal number** is "DeNoraml" (read in the data).
- `assert` without memory for its message writes the message over a constant string that is shorter (only read).

The UCVT and ioctl runs used Borland's own object modules, linked into test programs for DOS, not a program running
under Windows.

## TCREF

- On DOS 3, the country information call writes 34 bytes into a 32-byte buffer, over XRF_FIRST
  and XRF_LAST. It does no harm, because those are set up later.
- The date and time separators are forced to `/` and `:` on DOS 2.11 and later, which looks
  reversed.

## TKINST

- The reset methods 9, 0Ah and 9P load their IDTR through CS, so they read 6 bytes of
  analyze()'s own code as the IDTR. It works anyway, because any bad IDT resets the machine.
- VCPI_PRESENT is never set, so the VCPI path can never run.

## PRJCFG, PRJ2MAK and PRJCNVT

All seen running unless marked.

- PRJCFG deletes its files after any error, the user's own too: `PRJCFG X.CFG` without an
  X.CFG deletes a good X.PRJ.
- PRJCFG cuts a project short when it updates it: the end mark goes over the next section.
- PRJCFG misreads options: `-2-` as `-2`, `-W` as nothing, `-a-` as 39h (the code takes the value for a
  pointer). `-V` options do nothing. `-j` clears `-g`'s number, and `-g` clears `-i`'s. Long
  options overrun its buffers and stop it.
- PRJ2MAK deletes a .CFG with the project's name after an error, though it has not made it.
  `PRJ2MAK A B` uses A.CFG, where its usage text says B.CFG.
- PRJ2MAK writes a rule without `-c` or the file name for a C file with options of its own, and
  takes any library whose name starts with CS, CM, CC, CL or CH for the run-time library.
- PRJCNVT writes an option that the old file does not have as 0, not as the IDE's default. It
  drops dependencies in parentheses, which its usage text says it keeps, and a stray `)` ends the
  project without a message.

## BCX.EXE

Both read in the code only.

- After a version mismatch it puts its keyboard handler in instead of taking it out, and ends;
  the next key goes to freed memory.
- `-X` or `/X` is taken for its option anywhere in the command line, so MY-X.PRJ becomes MY.PRJ.

## IMPLIB and IMPDEF

Seen running, unless marked.

- `IMPLIB X.LIB` without a source file fails, and deletes an X.LIB that was there.
- IMPLIB gives `@5 RESIDENTNAME` in a `.DEF` file the ordinal 0, keeps the quotes in a quoted
  name, and drops letters above 7Fh. Its line numbers are too high after comments.
- IMPLIB refuses a DLL whose table of nonresident names is the last thing in the file.
- IMPLIB does not notice a full disk (read in the code only).
- An apostrophe in a DLL's description makes IMPDEF write a `.DEF` file that IMPLIB rejects.
- IMPDEF leaves an empty `.DEF` file after an error, and prints the message for a file that is no
  DLL with the name and the text swapped.

## TEMC

All seen running.

- The exit code is the wrong way round: 1 after a good run, 0 after errors, so MAKE stops when it worked.
- If the configuration file has no command table, the new one goes after the file's end mark, where
  TEMC itself does not find it; every run adds another.
- More than 8 keys that start a sequence (`Ctrl-K+...`) give a damaged table without a message.
- `InsertText;` and `MoveToMark;` without their parameter run on into the next macro.
- `0x10` is read as 0 and `1.5` as 1. Lines in comments are not counted, so the line numbers in later
  messages are too low.
- `Alt--`, `Alt-=` and some plain keys (`'`, `~`, `#` and others) cannot be assigned.
- Very long names, strings or parameters end or hang the program.

## TDSTRIP and TDRF

Seen running, unless marked. Their READMEs list some more, found in the code only.

- `TDSTRIP -s X.EXE X.EXE` writes the symbols to a file named `.TDS`.
- `TDSTRIP -c` accepts a program that starts at 0, not 100h, and makes a `.COM` file that does not work.
- `TDSTRIP -c` takes every header for 512 bytes long, so it refuses a small program with a 32-byte one.
- TDRF hangs when midnight passes while it waits for TDREMOTE.
- TDRF's `copyfrom X D:\SUB` makes `D:\SUB` the current directory of drive D.
- TDRF's `dir` shows the year 2026 as 126.
- Their library is older than Turbo C++ 1.0's; its `printf` pads past the end of its buffer and gives
  `%.f` the default precision (both read in the code only).

## TDMAP, TDPACK, TDMEM and TDDEV

Seen running. Their READMEs list more, some found in the code only.

- TDPACK makes one type of all C++ references of the same size: `char &` and `long &` become `int &`.
- TDPACK gives wrong type numbers to a type that is the only one of its kind, such as one array.
- TDPACK misses the end of a C++ struct's list of members and writes over its own tables.
- TDPACK says "not found" of a read-only file.
- TDMAP takes the word `idle`, which TLINK 4.0 writes before unused publics in a detailed map (`/s`, `/l`),
  for the symbol's name.
- TDDEV shows segment 0000 for every driver's entry points, and counts unused interrupt vectors as
  the NUL device's.

## BC.EXE

Seen running in Borland's own BC.EXE.

- A breakpoint whose condition has an error (`nosuch > 1`, `i +`) never stops the program, and there is no message.
  Only a condition of one letter gives one: `q` stops with "Undefined symbol 'q'" ([BREAKTAB.C](bc/src/debugger/BREAKTAB.C)).
- Evaluate/modify shows `u2 = u1` for two unions as if it had worked, but `u2` keeps its old value ([SHOWVAL.C](bc/src/eval/SHOWVAL.C)).
- An infinity in a `long double` is shown as `NAN`. One in a `float` or `double` is shown as `INF`.
- `b.*pointer` with a pointer to a virtual function shows the function after the right one: the third for a pointer to the second
  ([EVALUATE.C](bc/src/eval/EVALUATE.C)).
- In a class with an unnamed bit field (`int :4;`), Evaluate says "No type information" for every member behind it.
  The Inspector shows them ([CLASSES.C](bc/src/symbols/CLASSES.C)).
- The Inspector shows a wrong value for the virtual base class of an object that is a member of another: 0 where 500 was right.
- The Inspector of a `_seg` pointer, or of a near pointer with a named segment, shows memory from a wrong segment.
  For the second it is always ABCDh, a number that was never replaced ([INSPITEM.C](bc/src/debugger/INSPITEM.C)).
- With "Treat enums as ints" off, the Inspector leaves out the name of an `enum` value unless the byte behind it is 0.
- The Inspector of element 10000 of an array says "out of scope" after the next step. That of element 9999 stays right.
- In an Inspector with an index range, a new value goes to the wrong element: with the range from 5, 555 for `arr[5]` went to `arr[0]`.
- An Inspector of an object that has only functions, scrolled down, keeps showing old rows when the object is out of scope
  ([INSPWIN.C](bc/src/debugger/INSPWIN.C)).
- Edit|Copy in the Output window crashes the IDE ("Invalid Opcode" from DOS) when the program has left page 1 on the screen, in 80
  columns. With page 0 it works ([USERSCR.C](bc/src/screen/USERSCR.C)).
- Project notes that stand in three small sections of the project file are read wrongly: the third is put over the second. The file was
  made by hand; no way to get one from the IDE itself was found ([TEXTLIST.C](bc/src/transfer/TEXTLIST.C)).
- At the end, a changed option that cannot be saved because `TCCONFIG.TC` is read-only is lost without the question that is
  there for it ([PROJFILE.C](bc/src/project/PROJFILE.C)).
- Without a project, Esc in Project|Open project leaves the IDE in a wrong state: F9 on RANGE.C then makes `TCDEF.EXE`, not `RANGE.EXE`,
  and Close project can be chosen.
- With a damaged `TCDEF.DPR` in the directory, Project|Close project does nothing.
- A step over an instruction with an `SS:` operand, with DS in the video memory, switches to the screen of the program for a moment.
  Borland's test for the prefix has `ES:` twice ([RUNDEBUG.ASM](bc/src/debugger/RUNDEBUG.ASM)).
- A button that is pressed just before midnight can stay down for 10 seconds, and the IDE waits as long ([DELAY.C](bc/src/tools/DELAY.C)).

Read in the code only. For the first one there is a measurement that fits; the runs did not show the last two.

- A dialog that is left with OK does not free the block with its old values ([DIALOG.C](bc/src/dialogs/DIALOG.C)). Get info showed 1K less
  memory after each 25 times OK, twice; 25 times Esc cost 1K the first time and nothing the second time.
- After a hard error in the program, AX has an address on the stack and not the error code ([HARDERR.C](bc/src/main/HARDERR.C)).
- The include files of the first file of a project are read from its object file each time and not kept
  ([PROJITEM.C](bc/src/project/PROJITEM.C)). Its list on the screen is right.
- In a help page, going left by word stops on the second letter of a word at the very start of a line
  ([HELPWIN.C](bc/src/help/HELPWIN.C)). In the 14 topics that were opened no word starts there.

## TD.EXE and TPROF.EXE (Turbo Debugger 2.51, Turbo Profiler 1.11)

"Seen" means seen by running Borland's file; [td/tests](td/tests/README.md) shows it again. The rest is read in the code only and
marked so. The sources in `td/src` and `tprof/src` have a comment `bug (seen by running):` or `bug (read, not run):` at each place, more
than this list.

What a user of the profiler meets:

- **"% of total" is wrong after 36 seconds** in active mode. For a program in which one line takes 99 % of the time, seen: 99 % after
  10 seconds, 19 % after 45 and 27 % after 99. The product 100 * time no longer fits into a `long` (`collectAreas`, PROFWIN.C). Above
  90 seconds the bars are too short as well: 6 characters instead of 43 at 99 seconds.
- **In passive mode with a clock speed from 19 to 36 the clock of DOS stands still** while the program runs, and a program that waits
  for it hangs. Seen at 19, 25 and 36; at 18, 37 and 100 it goes on (`setTimer`, TIMER.C: the divisor goes through an `int`).
- **"When full" does the opposite of what it says.** Seen with 1,500 files: with "Wrap", which is the setting at the start, the list
  stops at 223; with "Stop" the oldest ones go (`whenFullSetting`, FILESWIN.C).
- **"Sort: Frequency" in the Callers window does not sort by frequency.** Seen: callers with 5, 50, 2, 30 and 10 calls come out as 5,
  10, 30, 2, 50: the first caller, then the others from the last to the second (`compareCallFrequency`, CALLWIN.C). The window also
  keeps the old order until something draws it again.
- **A printed list of interrupt events has the two times exchanged.** Seen: "at 0.1004 sec for 0.0127 sec" on the screen is "at 0.0127
  sec for 0.1004 sec" on paper (`printCount`, INTWIN.C). With "Both time and calls" as many lines follow without a name as there were
  real ones, seen too (`printInterrupts`).
- **The last area is missing in the printed list of areas**, and the last module in the module summary. Both seen (`printAreaList`,
  AREAWIN.C; `collectAreas`, PROFWIN.C).
- **A file that could not be opened counts as handle 2.** DOS's error code is taken for the handle, and "File not found" is 2. Seen:
  what the program then writes to its standard error output is listed under the name of the missing file (`fileWithHandle`, FILESWIN.C).
- In the Execution Profile window with "Both", Filter / Current hides another area than the selected one, and what it has hidden comes
  back when the display is changed, though "Filter: Partial" is still there. Both seen (`hideSelectedArea`, `collectAreas`).
- After a wrong address in the CPU window's Goto, the message comes and then the first line of the window is selected. Seen
  (`getCodePlace`, CODEWIN.C).
- The Interrupts window refuses the number 121 but takes 8021, as 21h. Seen (`watchNumber`, INTWIN.C).
- The text in the last line for Print / Options is that of an item of its dialog, and the other way round. Seen (MAINCMDS.C).
- **`-r`, `-rp` and `-rs` do nothing in TPROF.EXE.** The help text offers them ("Use remote analysis"), they are accepted, and the
  code for the serial link is in the file; but nothing starts it. Seen with `-rs1`: the profiler starts on this machine and leaves the
  port alone, where TD.EXE with the same option sets it and waits for the other machine (CMDLINE.C). This was looked at only in the
  TPROF.EXE of Borland C++ 2.0. What these options set is not written by Options / Save either, in both programs: the
  configuration file gets the values from before the command line (CONFIG.C, read).
- In active mode the module summary has 0 seconds for the modules. Seen for the end of the list, after a short run; the code counts for it
  only in passive mode (`sampleProgram`, COLLECT.C).
- Once a very short time was shown as 3599.5 seconds: a write in the File Activity window, in QEMU. It looks like a negative time. The
  cause was not looked for, a later run did not show it again, and it may need this emulator.

What a user of the debugger meets:

- **The assembler of the CPU window makes other instructions than the ones typed**, without a message. All seen (ASSEMBLE.C, ASMOPER.C):
  `push -200d` becomes `push 38h`; `imul ax,bx,200d` multiplies by -56; `mov ax,[bx+cx]` becomes `mov ax,[bx]` and `mov ax,[bx+dx]`
  becomes `mov ax,[si]`, addresses that the processor does not have; `mov eax,[eax*4+10h]` gets EBP as its base.
- **`jecxz` in the CPU window's assembler ends the debugger**: "Invalid Opcode", and DOS is back. Seen. The call to a near function of another
  overlay lands behind the end of its own. The crash hides a second mistake: the jump would go one byte too low, seen with the first one
  repaired (`encode386`, ASSEMBLE.C).
- **`-k` damages the debugger's own data.** The stack of the keyboard hook lies in tables of the assembler, and each recorded key
  overwrites them. Seen in the memory; what it does to a later assembled instruction was not looked at (KEYHOOK.C).
- **A watch can change the program.** `number++` and `number += 1` are refused in a watch, but `++number` is taken, and counts up each time
  the watch is shown. Seen: 105 instead of 101 after three steps (`unaryLevel`, CPARSE.C).
- **Search in the Dump window misses a text whose first letters repeat.** "aab" is not found in "aaab"; "aaab" and "aby" are. Seen
  (`findBytes`, CPUWIN.C).
- **`-sm256` is the same as `-sm0`**, though the help text gives 256 as the most: the number is kept in a byte. Seen: 4 KB for symbols with
  0, 256 and 300, but 104 KB with 100 (CMDLINE.C).
- After a complete `? :` an address with a `:` is refused for the rest of a C expression: `(1 ? 0 : 1) + *(int *)(ds:4)` gives "')'
  expected". Seen (`conditionLevel`, CPARSE.C).
- 32767 has the type `unsigned int` and not `int`. Seen (CPARSE.C).

Read in the code only, not tried:

- When the file of the keystroke log (`-k`) cannot be made, the debugger does not notice: it looks for 0, but `open()` gives -1
  (`startRecording`, KEYLOG.C). Reading a block of memory from a file does not look at all (`loadBlock`, DUMPCMDS.C).
- When there is no memory for the tables of the symbols, SYMLOAD.C goes on with a pointer of 0; in the profiler zeros then go over the
  interrupt vectors, 4 bytes for each module.
- A wait that goes over midnight never ends: the count of the BIOS starts at 0 again and does not reach the end (`waitTicks`, CLOCK.C).
- The name of a DLL is used as the format of `sprintf()`, so a `%` in it does harm (`dllListLine`, MODWIN.C).
- With a remote machine, a block that is read from a file into memory goes in parts of 122 bytes to addresses only 112 apart, so what
  follows lies too low; a block that is written to a file has 10 bytes twice after each 122 (REMOTE.C).
- Texts that can be longer than their room: the arguments of a mangled name above 128 bytes (UNMANGLE.C), a line of the log file above
  119 characters (LOGWIN.C), a watch above 80 (WATCHES.C), the text of a breakpoint above 127 (BREAKWIN.C).
- The profiler writes a `.TFA` file even when there is nothing to keep (AREAWIN.C), and after "Sort: Address" selects the line below the
  area (`selectArea`).
- More than five interrupts in a saved file go over the end of a table (INTCOUNT.C).

## TDW.EXE and TD286.EXE

All of this is read in the code, not tried. The places have a comment `bug (read, not run):`.

- **F11 and F12 with a shift key are other keys in TDW.** Their codes are computed as if they followed F10's: Shift-F11 and Shift-F12 arrive as
  Ctrl-F1 and Ctrl-F2, with Ctrl as Alt-F1 and Alt-F2, and Alt-F12 as Ctrl-Left (WINKEYS.C).
- A command line of 32 words or more goes over the end of `argv[]` in TDW (WINMAIN.C).
- A text of 80 characters or more that the program sends to the debugger's console goes over the end of `text[80]` (`remoteConsole`, TOOLS.C).
- Addresses whose segments are 8000h or more apart are compared the wrong way round (`compareAddresses`, PROGMEM.C).
- TD286's real-mode part: with `--s0` it tests a variable that has no value (`swapOut`), and it reads back as many bytes as the option says, not as many
  as it has written (`swapIn`, TD286L.C). The two words of one interrupt vector are stored the wrong way round (SWITREAL.C).

## TD386, TDH386 and TDNMI

Seen running (TD386 and TDH386 in QEMU). Their READMEs list more, found in the code only.

- With `TD386 -b`, a program that has switched the interrupts off still gets the timer's: one jump has the
  wrong condition.
- TD386's EMS driver gives out 2,000 pages on a machine with 8 MB, its number of free pages never changes,
  and after a block is freed the next one can lie over one that is in use.
- A TD386 breakpoint on 4 bytes cannot have a condition for the data; on 3 bytes it can.
- TDNMI takes the characters `:;<=>?@` for hexadecimal digits, and `-p 280` as address 0.

## TDUMP

Seen running. Its README lists more.

- `-oc` is meant to check the checksums of object records, and never does.
- In a protected-mode overlay it shows only the low half of each 32-bit register, and calls EIP "EDI".
- The line numbers of a 32-bit object file come out as garbage.
- An object file with more than 50 segments, or 500 names, writes past its tables.
- It shows the end mark of a class's member list as a member, "_abort Bad Type ID".

## WREMOTE

Read in the code only: it needs Windows and a second machine.

- The drive of the starting directory is never selected: DOS is asked for drive 60h.
- The request to move memory takes the offset to move to for the length.
- The numeric processor's registers are neither read from the debugged program nor written to it.
- A packet with a length above 129 writes past its buffer.

## INSTALL and TD286INS

Seen running, unless marked.

- INSTALL's menus go up with Right, and in the code down with Left.
- INSTALL loses the second and later files of the tenth subdirectory of the disk it copies from.
- INSTALL's check of a disk's label never asks DOS for it (read in the code only).
- When TD286INS cannot write to TD286.EXE it says both "Cannot access" and "Cannot find": a `break` is missing.
- TD286INS misses the mark of its database when another `!` stands in front of it.

## TDCONVRT, TDREMOTE and TFREMOTE

Seen running, unless marked.

- `TDCONVRT X X` deletes X.EXE.
- TDCONVRT skips the second entry of every module but the first. When that is the line numbers, the module
  loses its lines and symbols, and other tables are damaged.
- TDCONVRT gives a label inside a function its place in the input file as its address.
- TFREMOTE keeps a program's 32-bit registers on a 386 but not on a 486 (read in the code only).

## The graphics drivers

Seen running ([bgi/tools/padtest.py](bgi/tools/padtest.py)), unless marked.

- IBM8514: INSTALL does not report that IBM's adapter interface is missing, and `graphresult` gives 0. Lines and bars then do
  nothing, but `fillpoly` makes a far call to the address in interrupt 0's vector (`fillGiven` in
  [IBM8514.ASM](bgi/src/IBM8514.ASM)).
- IBM8514 draws default characters larger than 8 x 8 pixels over the right and lower edge of the screen.
- IBM8514 asks the adapter interface for one column and one row less than the image has. Pixels are lost if the interface takes the
  numbers as counts, which is not known.
- CGA, ATT, HERC and EGAVGA: a user's font for the characters 80h to FFh is not found if it lies at offset 0 of its segment.
- PC3270 does not clip default characters at the left and upper side of the viewport.
- EGAVGA: after the call that prepares the card for many pixels, one getPixel undoes the preparation but not its flag, and the next
  putPixel writes black. The library never uses that call.

## BCINST

All read in the code, not run, but for the last one.

- After No to "Save changes to ...?" the message about `.TC` and `.PRJ` files comes all the same (`SaveInProgram`).
- Black and White and LCD or Composite store the same value, so after LCD the menu opens with the bar on Black and White (`VideoModes`).
- For an editor command of three keys, the third key's modifier is a variable that was never set (`ReadKeys`).
- Only the first conflict between two editor commands is found at a time ([EDITCMDS.PAS](bcinst/src/EDITCMDS.PAS)).
- The message about a seek error always has the number 0 (`SeekTo`).
- "Pack code segments" on the Linker page is the wrong way round: it shows On when the option (number 248) is 0, and Off when it is 1.
  The IDE's own Linker dialog stores 1 for a box that is ticked ([TOOLDLG.C](bc/src/dialogs/TOOLDLG.C)).
  The linker in the IDE packs when the byte is 1, and `/P` of TLINK sets the same variable to 1 (`PACK_CODE_SEGMENTS` in [CMDLINE.ASM](tlink/src/core/CMDLINE.ASM)).
  PRJ2MAK writes `/P` for 1 and `/P-` for anything else ([SWITCHES.C](prj2mak/src/SWITCHES.C)).
  Seen by running: in Borland's BC.EXE the byte is 0 and BCINST shows On; after a change to Off and a save the byte is 1, no other byte of the file has changed, and the IDE shows the box ticked.
