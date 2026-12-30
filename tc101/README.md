# Turbo C++ 1.01 (1990)

The programs of Turbo C++ 1.01, the product before [Borland C++ 2.0](../bc20/). The eighteen programs that it installs in `BIN` rebuild byte for byte, among them the command-line compiler `TCC.EXE` and the IDE, `TC.EXE`.
Where a program has the same source in both products, there is one source, in `../bc20`, with the differences in an `ifdef`. `MAKE` changed too much for that and has its source in [make](make/). The tour's program is only in this one.

    make check        builds what is done and compares it with Borland's files

It needs Turbo C++ 1.01 and 1.00, Turbo C 2.0, Turbo C 2.01, Turbo Assembler 1.01, Turbo Pascal 5.5 and 6.0, and Borland C++ 2.0 in `../toolchains` ([../docs/SETUP.md](../docs/SETUP.md)).

| Program | Bytes | Also in Borland C++ 2.0 | Status |
|---|---|---|---|
| `GREP.COM` | 7,029 | 100% | **Complete**: byte-identical, from [../bc20/grep](../bc20/grep/) with `/dTC101`. The copyright line and one byte of the ID block differ. Turbo C++ 1.00 has the same file |
| `THELP.COM` | 10,448 | the same file | **Complete**: [../bc20/thelp](../bc20/thelp/) |
| `TOUCH.COM` | 5,118 | 32% | **Complete**: byte-identical, from [../bc20/touch](../bc20/touch/) with `-DTC101`. Built with Turbo C 2.01 and Turbo C 2.0's library. Turbo C++ 1.00 has the same file |
| `OBJXREF.COM` | 37,866 | 90% | **Complete**: byte-identical, from [../bc20/objxref](../bc20/objxref/) with `-DTC101`. Turbo C++ 1.00 has the same file |
| `TLIB.EXE` | 35,668 | 60% | **Complete**: byte-identical, from [../bc20/tlib](../bc20/tlib/) with `-DTC101`; the version of Turbo C++ 1.00, too |
| `TRIGRAPH.EXE` | 13,126 | 69% | **Complete**: byte-identical, from [../bc20/trigraph](../bc20/trigraph/) with `-DTC101` |
| `MAKE.EXE` | 37,056 | 40% | **Complete**: byte-identical, from [make](make/), a source of its own (MAKE 3.0; Borland C++ 2.0 has 3.5). The version of Turbo C++ 1.00, too |
| `CPP.EXE` | 114,900 | 59% | **Complete**: byte-identical, from [../bc20/cpp](../bc20/cpp/) with `-DTC101`. After the link, four bytes of the header (the stack's address) are written in another form; see [its findings](../bc20/cpp/docs/FINDINGS.md). The version of Turbo C++ 1.00 (114,084 bytes), too |
| `TLINK.EXE` | 53,510 | 43% | **Complete**: byte-identical, from [../bc20/tlink](../bc20/tlink/) with `/dTC101` (TLINK 3.01; Borland C++ 2.0 has 4.0). The version of Turbo C++ 1.00, 3.00, too |
| `TCC.EXE` | 465,680 | 42% | **Complete**: byte-identical, from [../bc20/bcc](../bc20/bcc/) with `-DTC101`: 275 objects. Four things in the finished file are not made by TLINK 3.01 and are written after the link; see [bcc/tc101](../bc20/bcc/tc101/README.md) |
| `TEMC.EXE` | 34,032 | 33% | **Complete**: byte-identical, from [../bc20/temc](../bc20/temc/) with `-DTC101`. Built with Turbo C 2.01 and Turbo C 2.0's library. The version of Turbo C++ 1.00, too |
| `PRJCNVT.EXE` | 20,458 | 23% | **Complete**: byte-identical, from [../bc20/prjcnvt](../bc20/prjcnvt/) with `-DTC101` |
| `PRJ2MAK.EXE` | 40,308 | 14% | **Complete**: byte-identical, from [../bc20/prj2mak](../bc20/prj2mak/) with `-DTC101`; five files are its own |
| `TC.EXE`, the IDE | 887,104 | | **Complete**: byte-identical, from [../bc20/bc](../bc20/bc/), [../bc20/bcc](../bc20/bcc/) and [../bc20/tlink](../bc20/tlink/) with `TC101`: 558 sources. The order of 9 runs of relocations is written after the link. It can change size, and a larger one ran like Borland's; see [bc/tc101](../bc20/bc/tc101/README.md) |
| `TCINST.EXE` | 106,432 | not measured | **Complete**: byte-identical, from [../bc20/bcinst](../bc20/bcinst/) with `/DTC101`: Turbo Pascal 5.5. The version of Turbo C++ 1.00, too |
| `EMSTEST.COM` | 19,664 | all but the title | **Complete**: byte-identical, from [../bc20/emstest](../bc20/emstest/); needs Turbo Pascal 3.02A. Turbo C++ 1.00 has the same file |
| `GREP2MSG.EXE`, `TASM2MSG.EXE` | 5,934 and 6,984 | not measured | **Complete**: byte-identical, from the C sources that Borland shipped as examples; see [../bc20/msgfilters](../bc20/msgfilters/). The versions of Turbo C++ 1.00, too |
| `INSTALL.EXE` | 54,716 | 76% | **Complete**: byte-identical, from [../bc20/install](../bc20/install/) with `-DTC101`; the installation script is its own. That of Turbo C++ 1.00 is not done: it was built with Turbo C 2.01's library |
| `BGIOBJ.EXE` | 11,400 | all but the title | **Complete**: byte-identical, from [../bc20/bgiobj](../bc20/bgiobj/) with `-DTC101`. Turbo C++ 1.00 has the same file |
| `ATT`, `CGA`, `EGAVGA`, `HERC`, `IBM8514`, `PC3270.BGI` | 5,554 to 6,665 | the same files | **Complete**: [../bc20/bgi](../bc20/bgi/). Turbo C++ 1.00 has the same files, too |
| `CS` to `CH`, `MATHS` to `MATHH`, `OLDSTRMS` to `OLDSTRMH`, `EMU`, `FP87.LIB` | 5,072 to 194,048 | mostly | **Complete**: byte-identical, 17 libraries, from [../bc20/rtl](../bc20/rtl/) with `TC101` |
| `OVERLAY`, `GRAPHICS.LIB` | 14,336 and 29,247 | mostly | **Complete**: they link the same; some object files are arranged differently. See [the libraries of Turbo C++ 1.01](../bc20/rtl/README.md#the-libraries-of-turbo-c-101) |
| `C0T` to `C0H`, `WILDARGS.OBJ` | 224 to 2,291 | | **Complete**: byte-identical; `C0` from the source Borland shipped |
| `TCTOUR.EXE` | 4,048 | not in it | **Complete**: byte-identical, from [tour](tour/), in Turbo Pascal. It starts the guided tour |

The third column is the part of the program's bytes that stands in the later version, too, in runs of 10 bytes or more. Addresses differ between two
programs, and so do the instructions of another compiler, so the share of the source that is the same should be higher. It says which program is near, not
how much work is left. `TOUCH.COM` shows it: 32% of the bytes are the same, but nearly all of the source.

With that, every program and library of Borland's on the disks of 1.01 has its source. `TCLASSS.LIB`, the class library, is not here:
Borland shipped its source and batch file in `CLASSSRC.ZIP`, and we have not rebuilt it. These are not Borland's:
`TCTOUR.OVL`, the player of the tour, is the run-time program of Software Garden's Demo II, built with
Microsoft C, and its `.CBT` files are data; `UNZIP.EXE` is PKWARE's. `README.COM` is the file of Borland C++
2.0 ([../bc20/readme](../bc20/readme/)).
