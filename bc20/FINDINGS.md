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

## TLINK and TLINKX.OVY's core

- SUM_DEBUG_COUNTS (TLINK 04AA1) adds the modules' coverage-record count to `es:[3E6h]`, which
  is RECORD_DATA_SEGMENT. All the other totals go to the debug header at 4D8h, and pass 2
  overwrites 3E6h before anything reads it, so this total is lost.
- Unknown OMF record types are skipped without a message: BAD_RECORD and SKIP_TYPDEF fall into
  SKIP_RECORD. SKIPPED_RECORD_COUNT is counted and cleared but never read.
- PUT_FAR_STRING reads OUTPUT_POINTER through the string's segment. It works only because its
  one caller passes a string in TLINK's own tables.
- An EXPDEF export keeps the raw OMF flag byte, which later code reads with the `.DEF` meanings,
  so its resident flag and ordinal seem to be lost (inferred). ORDINAL_BELOW compares ordinals
  as signed numbers.
- A number after the class on a `.DEF` SEGMENTS line is stored but never read.

## TASM and TASMX

- TASMX at 06584 loads the left operand's offset word into DS, where TASM.EXE loads its segment:
  probably a slip in the conversion to protected mode (inferred; not shown to misbehave).
- In TASMX, RETURN_CARRY_FAR always returns carry set, so the retry after a failed DOS
  allocation (INT 21h function 48h) is never taken.
- WRITE_TYPEDEF_2 to _7 in TASM's M5 have no direct callers; they are reached through a table.

## TKERNEL

[tkernel/README.md](tkernel/README.md), "Findings", lists each with its address. In short:
- TAKE_ANSWER (0B5FA): on an empty answer queue it pops one word more than it pushed.
- TRACE_CHAR (0BBC3) reads its wrap limit after DS has been switched to the screen.
- FCB_RANDOM_BLOCK_WRITE (09D6E) pops the pushed ES as the byte count, so each 4 KB chunk
  copies as many bytes as the selector's value.
- On reads and writes over 4 KB, the extended-FCB header is not skipped (09B6F, 09CF5).
- ALLOC_MEMORY (03CF4) and ALLOC_DOS_MEMORY (03D70) pass the LDT index as the 386 "big" bit.
- RETURN_ZERO_AX clears carry, so error 1Ch can never be returned (03F86, 0411B).
- A byte count goes to DOS function 48h as a paragraph count (06C02).
- SVC_DOS_CALL (driver 02244) overwrites the DI the DOS call returned.
- INT21_E4 (0546B) checks its subfunction with `ja` where `jae` was meant: subfunction 4 jumps
  through the routine's own first word.
- RESIZE_SEGMENT (03BF5) stores the new size through ES while ES still holds the communication
  area.
- SELECTOR_KINDS and IS_INSTRUCTION_PREFIX skip 34h and 35h as prefixes; 64h and 65h (FS, GS)
  were probably meant (inferred).
- The driver's slot loops visit 33 slots, not 32; the 33rd lies on LOAD_SLOT_FILE's buffer.
  CLOSE_OWNER_SLOTS never clears its slot counter.
- Only 2Bh of the driver's 48h request-table entries can be reached through WAIT_FOR_BASE.

## TLINKX.EXE and BCCX.EXE (the loaders)

- DEBUG_ATTACH saves the INT 1Bh vector with its two words swapped, so INT1B_HOOK would jump to
  a wrong address if it passed control on.
- PROGRAM_EXITED loads SP from `[0F10h]`, a variable, where LOAD_FOR_DEBUG uses the constant
  0F10h; the constant was probably meant.
- LOAD_FOR_DEBUG reads `ds:[2Eh]` and `[30h]` as if DS held a PSP; it holds the server's data.
- INSTR_LENGTH tests prefix 26h twice, so its third prefix compare can never match.
- STEP_INSTRUCTION compares IP with INT9_HOOK's offset but CS with its own segment, so the
  check can never match.
- EMS_FIND, EMS_OPEN, EMS_CLOSE, the extended-memory routines and 26 kernel request stubs are
  never called.

## DPMILOAD

- AllocateMemory computes a linear base as segment × 4 instead of × 16.
- The module file is opened on every demand load and never closed.
- Two messages in the code segment are printed with DS not equal to CS, so they never print
  correctly.
- UNLOAD_SEGMENTS frees the first N table entries, not the segments that were loaded.

## MAKE and the run-time library

- MACRO.C `expand()` writes a `:old=new` replacement into the stored macro value without moving
  the rest, so a longer replacement overruns the text after it.
- MACRO.C `put()` writes the closing 0 one byte past the 2,048-byte `expbuf` when it is full.
- IFEXPR.C `charconst()` and `escchar()` read past the end of the string on an unclosed `'`.
- The swap stub (SWAP.ASM) keeps using the old file handle after reopening the swap file; this
  works only because DOS gives back the same number (inferred).
- The run-time's `__searchpath` tests `file != NULL || *file` where `&&` was meant.

## TCREF

- On DOS 3, the country information call writes 34 bytes into a 32-byte buffer, over XRF_FIRST
  and XRF_LAST. It does no harm, because those are set up later.
- The date and time separators are forced to `/` and `:` on DOS 2.11 and later, which looks
  reversed.

## TKINST

- The reset methods 9, 0Ah and 9P load their IDTR through CS, so they read 6 bytes of
  analyze()'s own code as the IDTR. It works anyway, because any bad IDT resets the machine.
- VCPI_PRESENT is never set, so the VCPI path can never run.
