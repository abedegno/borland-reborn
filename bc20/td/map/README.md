# The map of TD.EXE

`tools/survey.py` writes `segments.tsv`, `library.tsv` and `data.tsv`. `roles.tsv` is written by hand and goes into
`segments.tsv`. `tools/evidence.py` writes `compiler.tsv` and `tools/linktest.py` writes `linker.txt`.

A segment is `segNNN` when it is resident and `ovrNNN` when it is overlaid; NNN is its place in TLINK's own table of
segments. A function without a name is called by its segment and offset: `seg020_053F`.

## segments.tsv

| Column | |
|---|---|
| segment, para, file, size | the paragraph is that of the stub for an overlay; `file` is where the code begins in TD.EXE |
| functions, near, stubs, frames | how many functions, how many of them end in a near return, how many have an overlay entry, and how many begin with `push bp; mov bp, sp`. Few frames mean assembler |
| class | library, overlay manager, C, "C with asm" (inline assembler), or TASM |
| package | the work package in [../PLAN.md](../PLAN.md); `done` when there is a source |
| source | the matched file |
| tprof, similar | the segment of TPROF.EXE, the profiler of the same product, whose instructions are most alike, from 0 to 100. Only instructions, registers and stack offsets are compared, so 100 is the same shape and not the same bytes. Below about 60 it means nothing |
| callers, calls | how many segments call it, and how many it calls |
| data, bss | first and last DGROUP offset that only this segment names, and how many there are. Offsets far from the others are left out. The ranges follow the order of the link, but their ends are a guess |
| role | what the segment does |

Sizes, counts, stubs and callers are measured. **The class, role and package are inferred** from strings, callers and
instructions, except for the segments that are `done`. Expect some roles to be wrong. A function that is only reached
through a pointer that the tools do not see is counted as part of the bytes and not as a function.

## data.tsv

DGROUP is `seg354`. Its data ends at 7DD7h and the rest is uninitialised. `seg303`, `seg304`, `seg348` and `seg349` are tables of messages: errors, titles of
prompts, other messages, and titles of lists. Each text has a segment of its own (`seg191` and on). An error is shown by
giving its place in the table to `ovr170_019A`.

Some texts in DGROUP belong to no file that uses them: a block at 5443h to 5605h and one at about 5AF0h to 5BC8h are
shared by up to ten segments. They must be arrays with names, not strings in the code. TD.H has three of them.
