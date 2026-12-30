# bc20/cpp: Borland C++ 2.0's preprocessor, CPP.EXE, as source

CPP.EXE is the standalone preprocessor of Borland C++ 2.0 (1991): `CPP [options] file[s]`
writes the preprocessed text of each C or C++ source to a `.i` file. Each line is prefixed
with its file name and line number unless `-P-` is given. This directory holds C and TASM
sources that rebuild it with the original tools: Borland C++ 2.0's compiler, Turbo C 2.01,
TASM 2.51 and TLINK 4.0.

CPP.EXE was built from the same source files as the compiler BCC.EXE, which is reconstructed
in [../bcc](../bcc). The preprocessor build left out the code generator, the C++ front
end, precompiled headers, the overlay manager and the TASM/TLINK steps, and kept the lexer,
the directive processor, the macro table and the full C expression machinery that `#if`
uses (a parser, constant folding, type sizes for `sizeof`). [FINDINGS.md](docs/FINDINGS.md) has
the details.

## Status

| | |
|---|---|
| The original | `CPP.EXE`, 117,332 bytes, SHA-256 `39879c608c26eea11b984f85bd7c3259b656db908109adbc9ba76383c2960513` |
| Sources | 151 (C compiled by Borland C++ 2.0 or Turbo C 2.01, and TASM), plus the data modules that `scripts/prepare.py` generates |
| Match | every source compiles to its original bytes (`match.py`: WHOLE SEGMENT MATCHES) |
| Verify | every relocation target, public, data and BSS placement checked (`verify.py`), and `symbols.tsv` (702 names) rebuilt from scratch |
| Link | **byte-identical** to the original (`cmp` and SHA-256 equal). One documented link step besides TLINK, `tools/fixorder.py`, puts the fixups of one object in CPP.EXE's order ([FINDINGS.md](docs/FINDINGS.md), "The 2 bytes") |
| Runs | `tools/runcheck.sh` preprocesses six test files with both executables in emu2: the outputs are identical |

The same sources also rebuild the `CPP.EXE` of **Turbo C++ 1.01** (1990, 114,900 bytes, SHA-256 `75c78cdc...`)
byte for byte, with `-DTC101`: see [FINDINGS.md](docs/FINDINGS.md), "Turbo C++ 1.01's CPP.EXE". `make -C ../../tc101 cpp`
builds and checks it. It needs Turbo C++ 1.01 and Turbo C 2.0, too. The version of **Turbo C++ 1.00** is next.

## The version of Turbo C++ 1.00

With `-DTC101 -DTC100` the sources rebuild the `CPP.EXE` of Turbo C++ 1.00 (1990, 114,084 bytes, SHA-256 `cc42897d...`) byte for byte:

```sh
../../.venv/bin/python scripts/prepare.py tc100
../../.venv/bin/python ../../exhume/tools/gate.py check --all --config exhume-tc100.toml
sh tools/runcheck.sh tc100
```

- **How it was built.** Turbo C++ 1.00's own `TCC` compiled the front end, Turbo C 2.0 the heap and run-time files, and TLINK 3.0
  linked it. The switches are those of 1.01. As in 1.01, two steps come after or beside the link: the fixup order of `HPSHRINK` and
  the header's `SS:SP`, counted from `DGROUP`.
- **What a user would notice** (both programs were run):
  - `.i` is added to a `-o` name that already has an extension: `-ozz` writes `zz.i.i` and `-ozz.q` writes `zz.q.i`. 1.01 writes `zz.i` and `zz.q`.
  - when the output file cannot be created, the message can name no file: "Unable to create output file ''";
  - a string without an end in the arguments of a macro does not end the arguments. 1.00 reports the string, then reads on over
    the next lines until it finds `)`;
  - `#if 0x1.5` does not give "Incorrect number format", only "Constant expression required".
  - `__TURBOC__` is `0x0295` (`0x0296` in 1.01).
- [FINDINGS.md](docs/FINDINGS.md), "Turbo C++ 1.00's CPP.EXE", has the other differences and what is uncertain.

## Layout

- `src/`: one source per original module, in subsystem directories (`driver`, `lexer`,
  `preproc`, `expr`, `parser`, `types`, `cpp`, `diag`, `heap`, `overlay`, `rtl`, `float`).
  Shared headers are in `src/include`. Generated data modules go in `src/data` (not
  committed). [SOURCE-MAP.md](docs/SOURCE-MAP.md) lists every file.
- `targets/`: one table per source. Each gives where its code lies in CPP.EXE (file base,
  size, org) and its functions.
- `exhume-tc101.toml` and `tc101/`: the configuration, tables, names and module map of Turbo C++ 1.01's version;
  `exhume-tc100.toml` and `tc100/` the same for 1.00's.
- `symbols.tsv`: every name at its CPP.EXE address (`DS:offset` or `segment:offset`).
- `map/`: `modules.tsv` (the module list in image order), `names.tsv` (renames with their
  basis and evidence) and the first-pass map files.
- `tools/`: `link.py` (the exact link), `fixorder.py` and `fixorder.tsv` (the one link step
  besides TLINK: the fixup order of HPSHRINK's object), `gendata.py` (the data modules), `runcheck.sh` (the
  run check), and the analysis tools used to map and match (`segdiff.py`, `dis.py`, `reldiff.py`,
  `mzinfo.py` and others).
- `tests/run/`: inputs for the run check.

## Building, inside the borland-reborn repository

bc20/cpp sits next to [../bcc](../bcc). It shares the repository's toolchains and the `exhume`
submodule. Follow [../../docs/SETUP.md](../../docs/SETUP.md) steps 1 to 4 first: tools, clone,
WinWorld downloads, `scripts/setup-toolchains.py`. bc20/cpp needs the same two products,
Borland C++ 2.0 (its `BIN/CPP.EXE` is the original) and Turbo C 2.01.

```sh
cd bc20/cpp                                          # setup-toolchains.py has linked toolchain -> ../../toolchains
../../.venv/bin/python scripts/prepare.py             # checks CPP.EXE's SHA-256, writes src/data/
../../.venv/bin/python ../../exhume/tools/gate.py check --all
sh ../../exhume/tools/setup-emu2.sh                   # once, for the run check
sh tools/runcheck.sh                               # preprocess tests/run with both executables
```

`scripts/setup-toolchains.py` links every version directory that has an `exhume.toml`
(`bc20/cpp/toolchain -> ../../toolchains`).

The gate compiles all sources in DOS (DOSBox-X), matches and verifies each, rebuilds
`symbols.tsv` from scratch, links with TLINK and compares with the original. It ends with:

```
pass  match + verify             154/154 sources
pass  symbols.tsv from scratch   702 names
pass  exact link                 byte-identical to the original
CHECK PASSED
```

The rebuilt executable is `build/LINK/out/CPP.EXE`; `cmp` finds no difference from the
original.

The link (`tools/link.py`) assembles the data modules, then runs TLINK 4.0 on every object
in CPP.EXE's order. Before TLINK it runs one more step: `tools/fixorder.py` copies HPSHRINK's
object with the subrecords of its FIXUPP record in the order `tools/fixorder.tsv` gives, so
that TLINK writes 4 relocation entries in CPP.EXE's order. It changes no byte, target or data
record, and it refuses if the object's fixups are not exactly the ones in the table. No
source we could write gives that order through Turbo C 2.01 and TASM; FINDINGS.md has the
evidence.

**Exhume version.** bc20/cpp needed seven small changes to Exhume's `tools/verify.py`, all for
non-overlaid executables (no FBOV overlay block, data that points into its own module). They
are in the Exhume version the repository pins as its `exhume` submodule.

### Working on one file

```sh
../../.venv/bin/python ../../exhume/tools/match.py src/preproc/PREPROC.C   # compile and compare one source
../../.venv/bin/python ../../exhume/tools/verify.py src/preproc/PREPROC.C  # check its relocations and names
../../.venv/bin/python tools/segdiff.py src/preproc/PREPROC.C           # whole-segment instruction diff
../../.venv/bin/python ../../exhume/tools/gate.py check --fast             # every changed source, no link
```

Each source starts with its build lines:
- `/* target: */` names its table;
- `/* opts: */` gives the switches;
- `/* compiler: TC201 */` marks Turbo C 2.01 files;
- `/* link: */` notes explain what the link needs from the file (a shared segment name, a
  code class, a public).

A comment that begins with `CPP.EXE:` marks where CPP's source differs from BCC's. `match:` marks a
code shape kept for the byte match.
