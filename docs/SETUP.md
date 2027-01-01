# Setting up and rebuilding

This guide takes you from a fresh clone to a rebuilt `BCC.EXE` that is byte-identical to
Borland's. Expect about 20 minutes, most of it the DOS emulator assembling and compiling.

## 1. What you need

| Tool | Why | Install |
|---|---|---|
| Python 3.11 or later | build tools, checks | python.org, or your package manager |
| Node.js 18 or later | drives the DOS emulator | nodejs.org, `brew install node`, `apt install nodejs` |
| DOSBox-X | runs Borland's DOS compiler, assembler and linker | `brew install --cask dosbox-x`, `apt install dosbox-x`, dosbox-x.com |
| 7-Zip | unpacks the WinWorld archives | `brew install p7zip`, `apt install p7zip-full` |
| mtools | reads files off the floppy images | `brew install mtools`, `apt install mtools` |
| QEMU (optional) | runs TKERNEL, BCCX and TLINKX for their padded-build tests, and Turbo Debugger's tests | `brew install qemu`, `apt install qemu-system-x86` |
| unzip | unpacks Borland's disk archives | usually preinstalled |

Tested on macOS (Apple silicon) and Linux. Windows users can use WSL.

## 2. Get the code

```sh
git clone --recurse-submodules https://github.com/abedegno/borland-reborn
cd borland-reborn
python3 -m venv .venv
.venv/bin/pip install -r exhume/tools/requirements.txt
```

`exhume/` is the [Exhume](https://github.com/abedegno/Exhume) toolkit, pinned as a git
submodule. If you cloned without `--recurse-submodules`, run `git submodule update --init`.

## 3. Download the original Borland programs

The compiler (`bc20/bcc`) and the preprocessor (`bc20/cpp`) need two Borland products, the first two of this
table. **Install Turbo C++ 1.01 as well when you want to build anything else:** the build scripts of most
other directories stop without it ("no toolchains with TC101 and BC20/LIB"), also where the README there names only
Borland C++ 2.0. None of the
products is included in this repository (see [NOTICE.md](../NOTICE.md)). They are on [WinWorld](https://winworldpc.com), which preserves
historic software:

| Product | WinWorld page | Download to pick | Size |
|---|---|---|---|
| Borland C++ 2.0 (DOS) | [winworldpc.com/product/borland-c/20](https://winworldpc.com/product/borland-c/20) | **Borland CPP 2.0 (1991) (3.5-720k)**: eleven 3.5" 720 KB floppy images | 12 MB |
| Borland Turbo C 2.0 (only for [`tc101/`](../tc101/)) | [winworldpc.com/product/borland-turbo-c/2x](https://winworldpc.com/product/borland-turbo-c/2x) | **Borland Turbo C 2.0 (3.5-720k)**: its libraries, startup modules and compiler, with `--tc20` | 3 MB |
| Borland Turbo C 2.01 | [winworldpc.com/product/borland-turbo-c/2x](https://winworldpc.com/product/borland-turbo-c/2x) | **Borland Turbo C 2.01 (1989) (3.5-720k)**: three 3.5" 720 KB floppy images | 3 MB |
| Borland Turbo C++ 1.01 (for most directories, but not for `bc20/bcc`, `bc20/cpp` and `bc20/port`) | [winworldpc.com/product/turbo-c/1x](https://winworldpc.com/product/turbo-c/1x) | **Turbo C++ 1.01 (3.5)**: four 3.5" 720 KB floppy images | 3 MB |
| Borland Turbo C++ 1.00 (for `bc20/tdump`, Turbo Debugger, Turbo Profiler and most of their small programs) | [winworldpc.com/product/turbo-c/1x](https://winworldpc.com/product/turbo-c/1x) | **Borland Turbo CPP 1.00 (5.25-360k)**: eight 5.25" 360 KB floppy images | 3 MB |
| Turbo Assembler 1.01 (optional: for `bc20/rtl/tools/overlay101.py` and the library of `bc20/td286`) | [winworldpc.com/product/turbo-assembler/1x](https://winworldpc.com/product/turbo-assembler/1x) | **Borland Turbo Assembler 1.01 (5.25-360k)**: two 5.25" 360 KB floppy images | 1 MB |
| Turbo Pascal 5.5 (only for `bc20/tdmem`, `bc20/tddev` and `bc20/bcinst`) | [winworldpc.com/product/turbo-pascal/5x](https://winworldpc.com/product/turbo-pascal/5x) | **Turbo Pascal 5.5 (5.25)** | 1 MB |
| Turbo Pascal 6.0 (only for `bc20/tdmap` and `bc20/tdpack`) | [winworldpc.com/product/turbo-pascal/6x](https://winworldpc.com/product/turbo-pascal/6x) | **Borland Turbo Pascal 6.0 (10-23-1990) (3.5-720k)** | 2 MB |
| Borland C++ 3.0 (optional: for `bc30`, and its DPMI host for `bc20/tasmx`'s padded-build test) | [winworldpc.com/product/borland-c/30](https://winworldpc.com/product/borland-c/30) | **Borland CPP 3.0 (3.5-1.44mb)**: eight 3.5" 1.44 MB floppy images | 10 MB |

`bc20/emstest` needs Turbo Pascal 3.02A, which the setup script does not install:
[its README](../bc20/emstest/README.md) says where to put it.

The padded-build tests (builds with bytes put in, to show that a program may change its size) of
`bc20/tkernel` and `bc20/xloader`, and the tests of Turbo Debugger in `bc20/td/tests`, run in QEMU, which starts from the
boot floppy of FreeDOS 1.3 (free software): `FD13-FloppyEdition.zip`, 21 MB, from
[freedos.org](https://www.freedos.org/download/).

Pick exactly these sets. Other disk sets of the same products exist, and a different release
(even a 5.25" set) may contain different files. The setup script checks every file it
installs against [scripts/toolchain-manifest.sha256](../scripts/toolchain-manifest.sha256),
so a wrong set is caught at once. WinWorld gives the Turbo C 2.01 set's SHA-1 as
`38be5268aed873fbecea89843c79553ae77f19da`.

Borland C++ 2.0 provides the compiler `BCC.EXE` that is rebuilt, and the Borland C++ 2.0
compiler, TASM 2.51 and TLINK 4.0 that rebuild it. Turbo C 2.01 compiled 28 of BCC.EXE's
run-time library modules, so they are recompiled with it. Turbo C++ 1.01 compiled TOUCH, and many
other utilities have modules of its library.

## 4. Install the toolchains

```sh
python3 scripts/setup-toolchains.py \
    --bc20  ~/Downloads/"Borland CPP 2.0 (1991) (3.5-720k).7z" \
    --tc201 ~/Downloads/"Borland Turbo C 2.01 (1989) (3.5-720k).7z" \
    --tc20 ~/Downloads/"Borland Turbo C 2.0 (1988) (3.5-720k).7z" \
    --tc101 ~/Downloads/"Borland Turbo C++ 1.01 (3.5).7z" \
    --tc100 ~/Downloads/"Borland Turbo CPP 1.00 (5.25-360k).7z" \
    --tasm101 ~/Downloads/"Borland Turbo Assembler 1.01 (5.25-360k).7z" \
    --tp55 ~/Downloads/"Turbo Pascal 5.5 (5.25).7z" \
    --tp60 ~/Downloads/"Borland Turbo Pascal 6.0 (10-23-1990) (3.5-720k).7z" \
    --bc30  ~/Downloads/"Borland CPP 3.0 (3.5-1.44mb).7z" \
    --tc15  ~/Downloads/"Borland Turbo C 1.5 (5.25).7z" \
    --freedos ~/Downloads/FD13-FloppyEdition.zip
```

This unpacks the floppy images into folders of `toolchains/` (BC20, TC201, TC20, TC101, TC100,
TASM101, TP55, TP60, BC30, TC15 and FREEDOS; git ignores them all). `--tc20`, `--tc101`, `--tc100`,
`--tasm101` (`TASM.EXE` only), `--tp55` and `--tp60` (`TPC.EXE` and `TURBO.TPL`), `--bc30`, `--tc15` and
`--freedos` (one boot floppy) are optional, and each product can be
installed in a run of its own. It also installs the sources of Borland's example programs and container class
library, which the modding build's tests compile. It verifies every installed file against the manifest, then links each version's
`toolchain/` folder to them. No DOS installer is run. The command-line tools are in an
archive that Borland's installer splits across disks 3 and 8; the script joins the two parts.
You can also pass folders that hold the extracted `.IMG` files.

## 5. Generate the link inputs

```sh
cd bc20/bcc
../../.venv/bin/python scripts/prepare.py
```

The exact link needs some inputs that cannot be committed, because they are derived from
Borland's program. This step makes them on your machine from your own verified `BCC.EXE`:

- `memory_blocks/`: the original's resident code as DOS loads it;
- `groupobj/`: the link-group sources assembled with TASM;
- `linktest/`: small objects used to read TLINK's behaviour.

It takes from less than a minute to 10 minutes, depending on the computer, and checks every object it makes.

## 6. Build and verify everything

```sh
../../.venv/bin/python ../../exhume/tools/gate.py check --all
```

The gate:

1. compiles all 299 sources in DOS with the original compiler and assembler;
2. compares every function with the original executable, byte for byte (`match`);
3. checks what that comparison cannot see: every relocation target, public name, data and
   BSS layout (`verify`);
4. rebuilds the symbol table from scratch and checks it equals the committed `symbols.tsv`;
5. links the whole program with TLINK and compares the result with Borland's `BCC.EXE`.

A run ends with:

```
pass  match + verify             299/299 sources
pass  symbols.tsv from scratch   2761 names
pass  exact link                 byte-identical to the original

CHECK PASSED
```

The rebuilt executable is `build-source/SOURCELINK/run/BCC.EXE`. To see how two executables
differ, run `../../exhume/tools/exediff.py FILE --original toolchain/BC20/BIN/BCC.EXE`.

## Building with changes

The exact link fixes every address, so it only proves the sources. To change them, use the
modding build, which lets TLINK lay the program out:

```sh
sh ../../exhume/tools/setup-emu2.sh                      # once: the DOS emulator the comparison uses
../../.venv/bin/python tools/modlink.py                  # build-source/MODLINK/run/BCC.EXE
../../.venv/bin/python tools/fetch-testsuites.py         # once, optional: GCC's and cfront's tests (git)
../../.venv/bin/python tools/modtest.py                  # 1836 compiles, compared with Borland's BCC.EXE
sh ../../exhume/tools/setup-emu2-trace.sh                # once, optional: the tracing emu2
../../.venv/bin/python tools/modtrace.py                 # which data words are pointers, which code runs
../../.venv/bin/python tools/modedits.py                 # new files and edited context sources, tested
cp -R src ../my-src                                   # edit the copy, then:
../../.venv/bin/python tools/modlink.py --src ../my-src --out build-source/MYBUILD
```

It needs the objects that `gate.py check` compiles. [bc20/bcc/docs/MODDING.md](../bc20/bcc/docs/MODDING.md)
explains how it works, how it is checked and what cannot be changed yet.

## The preprocessor, CPP.EXE

`bc20/cpp/` rebuilds Borland C++ 2.0's standalone preprocessor with the same toolchains:

```sh
cd ../cpp
../../.venv/bin/python scripts/prepare.py                # its data modules, from your own CPP.EXE
../../.venv/bin/python ../../exhume/tools/gate.py check --all
sh tools/runcheck.sh                                  # needs emu2 (see above)
```

The link is byte-identical to CPP.EXE. One link step restores the original order of one
object's fixups, which no source given to Borland's tools reproduces; it is explained in
[bc20/cpp/docs/FINDINGS.md](../bc20/cpp/docs/FINDINGS.md).

## Working on one file

```sh
../../.venv/bin/python ../../exhume/tools/match.py src/codegen/SWITCH.C    # compile and compare one source
../../.venv/bin/python ../../exhume/tools/verify.py src/codegen/SWITCH.C   # check its relocations and names
../../.venv/bin/python ../../exhume/tools/gate.py check --fast             # every changed source, no link
```

Each source starts with its build lines: `/* target: */` names the piece of BCC.EXE it
rebuilds, `/* opts: */` gives the compiler switches, and `/* compiler: TC201 */` marks the
Turbo C modules. These lines must stay within the first 4,000 bytes of the file.

## Troubleshooting

- **`setup-toolchains: these files do not match the manifest`**: a different release or a
  damaged download. Use the exact sets named above.
- **`node is needed` / DOS runs fail**: check `node --version` and that `dosbox-x` is on your
  PATH. The emulator can be chosen with `EXHUME_DOS` (see Exhume's documentation).
- **A source no longer matches after an edit**: run `match.py SRC --dis FUNCTION` for an
  instruction diff. The code shapes that look odd in the sources are kept for the byte match;
  their comments say so (`match:` notes).
