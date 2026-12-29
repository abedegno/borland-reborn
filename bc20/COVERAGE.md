# What Borland C++ 2.0 consists of, and what of it has a source here

Every file on the eleven disks (3.5", 720K), the archives unpacked. `tools/coverage.py` makes this page from the
READMEs of this directory: do not edit it, run the script. The same file in two archives counts once in the
first table.

| Word | Files | Bytes | |
|---|---:|---:|---|
| source | 85 | 5,272,293 | the repository has source that rebuilds the file, or links the same (its README says which) |
| partly | 4 | 3,011,137 | the repository has a part of the source, but does not build the file |
| none | 4 | 209,408 | Borland's, and there is no source here |
| shipped | 422 | 2,249,139 | source that Borland shipped, or built from source on the same disks |
| data | 97 | 4,531,557 | not a program: text, help, pictures, fonts, project files, import libraries |
| Microsoft | 4 | 365,846 | Microsoft's program, or probably so |
| others | 2 | 202,996 | another company's program |

## What is left

| File | Bytes | | |
|---|---:|---|---|
| `CWINC.LIB` | 52,736 | none |  |
| `CWINL.LIB` | 52,736 | none |  |
| `CWINM.LIB` | 52,224 | none |  |
| `CWINS.LIB` | 51,712 | none |  |
| `TDW.EXE` | 461,824 | partly | [`tdw/`](tdw/) |
| `TD286.EXE` | 509,661 | partly | [`td286/`](td286/) |
| `BC.EXE` | 1,018,928 | partly | [`bc/`](bc/) |
| `BCX.OVY` | 1,020,724 | partly | [`bcx/`](bcx/) |

## All files

SHA-256: the first 12 digits. Archives that are split over several disks have all their numbers.

| Disk | Archive | File | Bytes | SHA-256 | | Where |
|---|---|---|---:|---|---|---|
| 1 | BGI | `ATT.BGI` | 6,348 | `7c1cc00032c3` | source | [`bgi/`](bgi/) |
| 1 | BGI | `BGIDEMO.C` | 40,195 | `3b043e4bf7c7` | shipped |  |
| 1 | BGI | `BGIOBJ.EXE` | 11,400 | `6dd2ca0cba51` | source | [`bgiobj/`](bgiobj/) |
| 1 | BGI | `CGA.BGI` | 6,332 | `39f62d350c5d` | source | [`bgi/`](bgi/) |
| 1 | BGI | `EGAVGA.BGI` | 5,554 | `7ae39c91fc70` | source | [`bgi/`](bgi/) |
| 1 | BGI | `GOTH.CHR` | 18,063 | `8620ae9db9dd` | data |  |
| 1 | BGI | `HERC.BGI` | 6,204 | `6c603cfd4a86` | source | [`bgi/`](bgi/) |
| 1 | BGI | `IBM8514.BGI` | 6,665 | `f72410774670` | source | [`bgi/`](bgi/) |
| 1 | BGI | `LITT.CHR` | 5,131 | `8a6ecee33788` | data |  |
| 1 | BGI | `PC3270.BGI` | 6,012 | `18138fd677df` | source | [`bgi/`](bgi/) |
| 1 | BGI | `SANS.CHR` | 13,596 | `edd4db0e5735` | data |  |
| 1 | BGI | `TRIP.CHR` | 16,677 | `831963618a5d` | data |  |
| 1 | CLASSINC | `ABSTARRY.H` | 8,224 | `c994ad7d57b7` | shipped |  |
| 1 | CLASSINC | `ARRAY.H` | 5,788 | `5f727ff2d31c` | shipped |  |
| 1 | CLASSINC | `ASSOC.H` | 2,488 | `837996c62243` | shipped |  |
| 1 | CLASSINC | `BAG.H` | 2,284 | `734eec3a8c45` | shipped |  |
| 1 | CLASSINC | `CLSDEFS.H` | 2,486 | `160892a9e889` | shipped |  |
| 1 | CLASSINC | `CLSTYPES.H` | 5,843 | `429c9f940bca` | shipped |  |
| 1 | CLASSINC | `COLLECT.H` | 3,401 | `97e64248aa36` | shipped |  |
| 1 | CLASSINC | `CONTAIN.H` | 5,369 | `056da857b45f` | shipped |  |
| 1 | CLASSINC | `DBLLIST.H` | 9,273 | `67b616a018e4` | shipped |  |
| 1 | CLASSINC | `DEQUE.H` | 3,856 | `a7759db003ca` | shipped |  |
| 1 | CLASSINC | `DICT.H` | 3,325 | `6a1e0df92f37` | shipped |  |
| 1 | CLASSINC | `DLSTELEM.H` | 2,012 | `698a1f9068d4` | shipped |  |
| 1 | CLASSINC | `HASHTBL.H` | 7,268 | `cb5ee910730f` | shipped |  |
| 1 | CLASSINC | `LDATE.H` | 2,853 | `3c9d1c3868a8` | shipped |  |
| 1 | CLASSINC | `LIST.H` | 5,523 | `e442aa5c5a99` | shipped |  |
| 1 | CLASSINC | `LSTELEM.H` | 1,789 | `96ff2b26ff63` | shipped |  |
| 1 | CLASSINC | `LTIME.H` | 11,542 | `0f72bdc350fb` | shipped |  |
| 1 | CLASSINC | `OBJECT.H` | 10,065 | `72bba4516196` | shipped |  |
| 1 | CLASSINC | `QUEUE.H` | 3,501 | `09bb67d7bdb3` | shipped |  |
| 1 | CLASSINC | `RESOURCE.H` | 2,854 | `649b0942e6f4` | shipped |  |
| 1 | CLASSINC | `SET.H` | 2,088 | `17093f03e5d2` | shipped |  |
| 1 | CLASSINC | `SORTABLE.H` | 6,156 | `16ba19860787` | shipped |  |
| 1 | CLASSINC | `SORTARRY.H` | 4,395 | `316146333a6c` | shipped |  |
| 1 | CLASSINC | `STACK.H` | 2,262 | `63d1a2e261e7` | shipped |  |
| 1 | CLASSINC | `STRNG.H` | 4,663 | `4ff2a1dde83c` | shipped |  |
| 1 |  | `DISK1.DSK` | 5 | `2f5776dc5bad` | data |  |
| 1 |  | `FILELIST.DOC` | 36,578 | `fb5d06b03c1f` | data |  |
| 1 |  | `INSTALL.EXE` | 64,332 | `10a339e8dae4` | source | [`install/`](install/) |
| 1 |  | `README` | 24,969 | `7e91225d236f` | data |  |
| 1 |  | `README.COM` | 4,217 | `0424eab73745` | source | [`readme/`](readme/) |
| 1 | STARTUP | `BUILD-C0.BAT` | 2,166 | `bdae88682496` | shipped |  |
| 1 | STARTUP | `C0.ASM` | 23,726 | `09917c8800b6` | shipped |  |
| 1 | STARTUP | `C0D.ASM` | 11,836 | `f4edc8b7b9f8` | shipped |  |
| 1 | STARTUP | `C0W.ASM` | 11,417 | `e541ad4f6eb3` | shipped |  |
| 1 | STARTUP | `RULES.ASI` | 19,011 | `f47331b47b8a` | shipped |  |
| 1 | THELP | `TASM.TAH` | 166,816 | `e0f4f4682528` | data |  |
| 1 | THELP | `THELP.COM` | 10,448 | `f25591824c44` | source | [`thelp/`](thelp/) |
| 1 |  | `UNZIP.EXE` | 23,044 | `0d2c9522c33f` | others | PKWARE |
| 2 | BIN | `EMSTEST.COM` | 19,664 | `eb811fd7c038` | source | [`emstest/`](emstest/) |
| 2 | BIN | `GREP.COM` | 7,023 | `a4c9faa6988b` | source | [`grep/`](grep/) |
| 2 | BIN | `OBJXREF.COM` | 37,957 | `835a536ac3c0` | source | [`objxref/`](objxref/) |
| 2 | BIN | `THELP.COM` | 10,448 | `f25591824c44` | source | [`thelp/`](thelp/) |
| 2 | BIN | `TKERNEL.EXE` | 104,771 | `ffe579ec98d0` | source | [`tkernel/`](tkernel/) |
| 2 | BIN | `TKINST.EXE` | 33,962 | `6f84a44c7334` | source | [`tkinst/`](tkinst/) |
| 2 | BIN | `TLIB.EXE` | 34,864 | `b06333a799af` | source | [`tlib/`](tlib/) |
| 2 | BIN | `TOUCH.COM` | 5,124 | `8a7077f35a0e` | source | [`touch/`](touch/) |
| 2 | BIN | `TRANCOPY.EXE` | 17,620 | `bb66a1e924f5` | source | [`trancopy/`](trancopy/) |
| 2 | BIN | `TRIGRAPH.EXE` | 12,150 | `b9810f093f6a` | source | [`trigraph/`](trigraph/) |
| 2 | CLASSEXM | `DIRECTRY.CPP` | 4,747 | `614e18dd20c4` | shipped |  |
| 2 | CLASSEXM | `DIRECTRY.H` | 2,782 | `f173e6f629df` | shipped |  |
| 2 | CLASSEXM | `DIRECTRY.PRJ` | 7,030 | `7c8d9eb0bf46` | data |  |
| 2 | CLASSEXM | `FILEDATA.CPP` | 5,990 | `cdecb432efe7` | shipped |  |
| 2 | CLASSEXM | `FILEDATA.H` | 7,816 | `e0f42452f879` | shipped |  |
| 2 | CLASSEXM | `LOOKUP.CPP` | 5,929 | `d5f74f4f0f01` | shipped |  |
| 2 | CLASSEXM | `LOOKUP.PRJ` | 5,274 | `1463c1eb4dba` | data |  |
| 2 | CLASSEXM | `QUEUETST.CPP` | 2,330 | `59c309411251` | shipped |  |
| 2 | CLASSEXM | `QUEUETST.PRJ` | 6,302 | `2f27624bccc0` | data |  |
| 2 | CLASSEXM | `REVERSE.CPP` | 2,383 | `3f045e70b5dd` | shipped |  |
| 2 | CLASSEXM | `REVERSE.PRJ` | 5,274 | `29eb455f65ac` | data |  |
| 2 | CLASSEXM | `STRNGMAX.CPP` | 2,299 | `352d2966c2ab` | shipped |  |
| 2 | CLASSEXM | `STRNGMAX.PRJ` | 5,274 | `c8050d98977e` | data |  |
| 2 | CLASSEXM | `TESTDIR.CPP` | 3,058 | `0a941280432e` | shipped |  |
| 2 |  | `DISK2.DSK` | 5 | `6b55915014d3` | data |  |
| 2 | IDE | `BCINST.EXE` | 110,608 | `6a43bdc84839` | source | [`bcinst/`](bcinst/) |
| 2 | IDE | `GREP2MSG.EXE` | 7,316 | `a1cef9d970a4` | source | [`msgfilters/`](msgfilters/) |
| 2 | IDE | `PRJ2MAK.EXE` | 33,076 | `3bb9c85337a1` | source | [`prj2mak/`](prj2mak/) |
| 2 | IDE | `PRJCFG.EXE` | 31,190 | `429bc1a26f67` | source | [`prjcfg/`](prjcfg/) |
| 2 | IDE | `PRJCNVT.EXE` | 16,186 | `487a2078cad5` | source | [`prjcnvt/`](prjcnvt/) |
| 2 | IDE | `TASM2MSG.EXE` | 8,334 | `6ed1f40fdbda` | source | [`msgfilters/`](msgfilters/) |
| 2 | IDE | `TEMC.EXE` | 47,968 | `228da2731526` | source | [`temc/`](temc/) |
| 2 | INCLUDE | `ALLOC.H` | 3,076 | `93e7928a44da` | shipped |  |
| 2 | INCLUDE | `ASSERT.H` | 803 | `964c3442b163` | shipped |  |
| 2 | INCLUDE | `BCD.H` | 8,576 | `317762ea0c09` | shipped |  |
| 2 | INCLUDE | `BIOS.H` | 3,869 | `7f5d2caa4aa8` | shipped |  |
| 2 | INCLUDE | `COMPLEX.H` | 7,105 | `9d71646f02e2` | shipped |  |
| 2 | INCLUDE | `CONIO.H` | 4,324 | `31cedaf57f05` | shipped |  |
| 2 | INCLUDE | `CTYPE.H` | 2,236 | `defd40482bc6` | shipped |  |
| 2 | INCLUDE | `DIR.H` | 2,266 | `4ff56375bdb4` | shipped |  |
| 2 | INCLUDE | `DIRECT.H` | 249 | `549ca535d722` | shipped |  |
| 2 | INCLUDE | `DOS.H` | 14,056 | `646abfb795d9` | shipped |  |
| 2 | INCLUDE | `ERRNO.H` | 3,506 | `1eb553ae3a61` | shipped |  |
| 2 | INCLUDE | `FCNTL.H` | 1,624 | `99e16eaf2358` | shipped |  |
| 2 | INCLUDE | `FLOAT.H` | 5,076 | `17c035205362` | shipped |  |
| 2 | INCLUDE | `FSTREAM.H` | 5,704 | `3d7d5627a723` | shipped |  |
| 2 | INCLUDE | `GENERIC.H` | 1,643 | `dba28430fa46` | shipped |  |
| 2 | INCLUDE | `GRAPHICS.H` | 12,848 | `25938929ade9` | shipped |  |
| 2 | INCLUDE | `IO.H` | 3,380 | `11216d964444` | shipped |  |
| 2 | INCLUDE | `IOMANIP.H` | 6,549 | `6bfdb1af20af` | shipped |  |
| 2 | INCLUDE | `IOSTREAM.H` | 28,895 | `85030e1e3de3` | shipped |  |
| 2 | INCLUDE | `LIMITS.H` | 1,144 | `d4cbb2ddff8a` | shipped |  |
| 2 | INCLUDE | `LOCALE.H` | 1,304 | `770389290a79` | shipped |  |
| 2 | INCLUDE | `MALLOC.H` | 989 | `106a123afb43` | shipped |  |
| 2 | INCLUDE | `MATH.H` | 3,801 | `779df76b1858` | shipped |  |
| 2 | INCLUDE | `MEM.H` | 3,000 | `884c0b6a646e` | shipped |  |
| 2 | INCLUDE | `MEMORY.H` | 149 | `3b76cfd0adbc` | shipped |  |
| 2 | INCLUDE | `NEW.H` | 567 | `f575b73e1b4b` | shipped |  |
| 2 | INCLUDE | `PROCESS.H` | 2,596 | `3dda456975b8` | shipped |  |
| 2 | INCLUDE | `SEARCH.H` | 1,342 | `91d4849dafd8` | shipped |  |
| 2 | INCLUDE | `SETJMP.H` | 1,058 | `8b04b0408f06` | shipped |  |
| 2 | INCLUDE | `SHARE.H` | 554 | `1a751eed0fa0` | shipped |  |
| 2 | INCLUDE | `SIGNAL.H` | 1,194 | `8339cea5d749` | shipped |  |
| 2 | INCLUDE | `STAT.H` | 1,332 | `b90190f827fe` | shipped |  |
| 2 | INCLUDE | `STDARG.H` | 1,048 | `f4cd6f446d68` | shipped |  |
| 2 | INCLUDE | `STDDEF.H` | 1,000 | `ac1e606e026f` | shipped |  |
| 2 | INCLUDE | `STDIO.H` | 8,082 | `cc4f106b4422` | shipped |  |
| 2 | INCLUDE | `STDIOSTR.H` | 1,633 | `c5b1bf8c1daa` | shipped |  |
| 2 | INCLUDE | `STDLIB.H` | 6,725 | `c64195dabca7` | shipped |  |
| 2 | INCLUDE | `STREAM.H` | 9,781 | `b346a6f6e83e` | shipped |  |
| 2 | INCLUDE | `STRING.H` | 6,445 | `3e06db50bbf7` | shipped |  |
| 2 | INCLUDE | `STRSTREA.H` | 3,119 | `48e836fb8d31` | shipped |  |
| 2 | INCLUDE | `TIME.H` | 1,757 | `cdee4e1a8f35` | shipped |  |
| 2 | INCLUDE | `TIMEB.H` | 684 | `87a5d9413a44` | shipped |  |
| 2 | INCLUDE | `TYPES.H` | 214 | `907b8e3cd494` | shipped |  |
| 2 | INCLUDE | `VALUES.H` | 1,256 | `38866e6eded1` | shipped |  |
| 2 | INCLUDE | `VARARGS.H` | 951 | `50fe3b60ff24` | shipped |  |
| 3 |  | `DISK3.DSK` | 5 | `faec424a1982` | data |  |
| 4 |  | `DISK4.DSK` | 5 | `7c27f393d707` | data |  |
| 4 | HELPTNT | `HELPME!.TNT` | 34,263 | `a00d65f5d234` | data |  |
| 4 | TCALC | `TCALC.C` | 3,626 | `f4bfb6d1efdd` | shipped |  |
| 4 | TCALC | `TCALC.DOC` | 2,211 | `1043fe36916b` | data |  |
| 4 | TCALC | `TCALC.H` | 7,791 | `313c5c40385f` | shipped |  |
| 4 | TCALC | `TCALC.PRJ` | 6,479 | `2a999b6a1242` | data |  |
| 4 | TCALC | `TCDISPLY.C` | 6,692 | `d3abbd1f994a` | shipped |  |
| 4 | TCALC | `TCINPUT.C` | 4,233 | `d1989ecfd3b3` | shipped |  |
| 4 | TCALC | `TCOMMAND.C` | 18,982 | `7eb1e458a298` | shipped |  |
| 4 | TCALC | `TCPARSER.C` | 12,234 | `763826929e56` | shipped |  |
| 4 | TCALC | `TCUTIL.C` | 15,130 | `19bda0e7f9f5` | shipped |  |
| 5 | BCC | `BCCX.EXE` | 32,850 | `f23dd2a18f32` | source | [`xloader/`](xloader/) |
| 5 | BCC | `BCCX.OVY` | 502,676 | `b94b4fae451d` | source | [`xloader/`](xloader/) |
| 5 | CLASSLIB | `TCLASSS.LIB` | 56,832 | `b2fd68f92302` | shipped | CLASSSRC.ZIP |
| 5 |  | `DISK5.DSK` | 5 | `2e016c9b813d` | data |  |
| 5 |  | `TDH386.SYS` | 7,983 | `58e8f3504e5c` | source | [`tdh386/`](tdh386/) |
| 6 | CLIB | `C0C.OBJ` | 2,184 | `d6b09c73e685` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 6 | CLIB | `C0DC.OBJ` | 1,508 | `d4c8a3426cbd` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 6 | CLIB | `C0FC.OBJ` | 2,209 | `9249d30acfd1` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 6 | CLIB | `CC.LIB` | 249,856 | `37702dee5186` | source | [`rtl/`](rtl/) |
| 6 | CLIB | `MATHC.LIB` | 21,004 | `fb04a08460f5` | source | [`rtl/`](rtl/) |
| 6 | CLIB | `OLDSTRMC.LIB` | 13,824 | `250de5dcff4b` | source | [`rtl/`](rtl/) |
| 6 |  | `DISK6.DSK` | 5 | `6ee910e0b991` | data |  |
| 6 | EXAMPLES | `BARCHART.C` | 1,451 | `3dc629ded83e` | shipped |  |
| 6 | EXAMPLES | `CIRCLE.CPP` | 2,643 | `1a0d402308c5` | shipped |  |
| 6 | EXAMPLES | `CIRCLE.PRJ` | 6,491 | `2d73f8668d90` | data |  |
| 6 | EXAMPLES | `CPASDEMO.C` | 1,685 | `dbeccf626dc1` | shipped |  |
| 6 | EXAMPLES | `CPASDEMO.PAS` | 4,546 | `9988b4c7d267` | shipped |  |
| 6 | EXAMPLES | `CTOPAS.CFG` | 84 | `0c4ab7e1fd0a` | shipped |  |
| 6 | EXAMPLES | `CTOPAS.PRJ` | 4,039 | `bed0cb213953` | data |  |
| 6 | EXAMPLES | `DCOPY.CPP` | 1,356 | `a74714219643` | shipped |  |
| 6 | EXAMPLES | `DEF.CPP` | 690 | `f707844973c4` | shipped |  |
| 6 | EXAMPLES | `DEF.H` | 518 | `050802391ceb` | shipped |  |
| 6 | EXAMPLES | `DEF2.CPP` | 627 | `56562532a90d` | shipped |  |
| 6 | EXAMPLES | `DEF2.H` | 559 | `b7d74de2c2cb` | shipped |  |
| 6 | EXAMPLES | `DICTION.CPP` | 946 | `90652cf1430f` | shipped |  |
| 6 | EXAMPLES | `DICTION.H` | 589 | `371d5cac2cee` | shipped |  |
| 6 | EXAMPLES | `DYNPOINT.CPP` | 609 | `38d594c2c9ac` | shipped |  |
| 6 | EXAMPLES | `DYNPOINT.PRJ` | 7,771 | `ffd1787a7b29` | data |  |
| 6 | EXAMPLES | `EX1.CPP` | 231 | `d62cfd1936a0` | shipped |  |
| 6 | EXAMPLES | `EX2.CPP` | 698 | `19d84e6371ce` | shipped |  |
| 6 | EXAMPLES | `EX3.CPP` | 385 | `c4c687bee68b` | shipped |  |
| 6 | EXAMPLES | `EX4.CPP` | 907 | `ee2457570ee7` | shipped |  |
| 6 | EXAMPLES | `EX5.CPP` | 688 | `f0920970d92e` | shipped |  |
| 6 | EXAMPLES | `EX5.PRJ` | 7,259 | `549b0ce571c7` | data |  |
| 6 | EXAMPLES | `EX6.CPP` | 660 | `802a84a4f2f9` | shipped |  |
| 6 | EXAMPLES | `EX6.PRJ` | 6,855 | `ed90f13dc6e1` | data |  |
| 6 | EXAMPLES | `EX7.CPP` | 309 | `c585500b8af1` | shipped |  |
| 6 | EXAMPLES | `EX7.PRJ` | 5,979 | `683954021fb2` | data |  |
| 6 | EXAMPLES | `EX8.CPP` | 291 | `d6aa43d2fb6d` | shipped |  |
| 6 | EXAMPLES | `EX8.PRJ` | 6,343 | `402fbec7d0de` | data |  |
| 6 | EXAMPLES | `EX9.CPP` | 680 | `260f1008b25f` | shipped |  |
| 6 | EXAMPLES | `EX9.PRJ` | 7,367 | `fb51981f837d` | data |  |
| 6 | EXAMPLES | `FIGDEMO.CPP` | 1,592 | `e841e65b0335` | shipped |  |
| 6 | EXAMPLES | `FIGDEMO.PRJ` | 5,979 | `812c2e07e849` | data |  |
| 6 | EXAMPLES | `FIGURES.CPP` | 3,357 | `90a56884660d` | shipped |  |
| 6 | EXAMPLES | `FIGURES.H` | 1,491 | `4e5c121f9d8f` | shipped |  |
| 6 | EXAMPLES | `FILTER.H` | 331 | `7b92db1d0f07` | shipped |  |
| 6 | EXAMPLES | `GETOPT.C` | 4,206 | `5868b95d1c2d` | shipped |  |
| 6 | EXAMPLES | `GREP2MSG.C` | 9,217 | `eec191f32752` | shipped |  |
| 6 | EXAMPLES | `HELLO.C` | 189 | `d5fc93c7a515` | shipped |  |
| 6 | EXAMPLES | `IMPL2MSG.C` | 10,895 | `a238e02498f2` | shipped |  |
| 6 | EXAMPLES | `LIST.CPP` | 730 | `fdd561e07277` | shipped |  |
| 6 | EXAMPLES | `LIST.H` | 647 | `9582e9a62dab` | shipped |  |
| 6 | EXAMPLES | `LIST2.CPP` | 634 | `20f49238f577` | shipped |  |
| 6 | EXAMPLES | `LIST2.H` | 797 | `183b4c3a3939` | shipped |  |
| 6 | EXAMPLES | `LISTDEMO.CPP` | 5,076 | `c0928c606425` | shipped |  |
| 6 | EXAMPLES | `LISTDEMO.PRJ` | 6,235 | `4255b82a55a0` | data |  |
| 6 | EXAMPLES | `MCIRCLE.CPP` | 3,246 | `a9627a95a2a4` | shipped |  |
| 6 | EXAMPLES | `MCIRCLE.PRJ` | 6,235 | `fa55e70fcadf` | data |  |
| 6 | EXAMPLES | `PIXEL.CPP` | 1,048 | `f64f5ad0ca6e` | shipped |  |
| 6 | EXAMPLES | `PIXEL.PRJ` | 5,979 | `4708b7b79811` | data |  |
| 6 | EXAMPLES | `POINT.CPP` | 1,030 | `53afc692377e` | shipped |  |
| 6 | EXAMPLES | `POINT.H` | 952 | `12996cc35e4d` | shipped |  |
| 6 | EXAMPLES | `POINT2.CPP` | 1,268 | `90027631047d` | shipped |  |
| 6 | EXAMPLES | `RC2MSG.C` | 11,092 | `f19896514854` | shipped |  |
| 6 | EXAMPLES | `STACK.CPP` | 651 | `d910d33e15f2` | shipped |  |
| 6 | EXAMPLES | `STACK.H` | 332 | `2044ee4e8e34` | shipped |  |
| 6 | EXAMPLES | `STACK2.CPP` | 575 | `68a6ddc4fa17` | shipped |  |
| 6 | EXAMPLES | `STACK2.H` | 399 | `d7df31d5ffae` | shipped |  |
| 6 | EXAMPLES | `STRING.CPP` | 1,721 | `9c54f6b8183f` | shipped |  |
| 6 | EXAMPLES | `TASM2MSG.C` | 17,072 | `1524c317279b` | shipped |  |
| 6 | EXAMPLES | `VCIRC.CPP` | 2,526 | `f354a9cabf57` | shipped |  |
| 6 | EXAMPLES | `VCIRC.PRJ` | 7,259 | `a97b8328be97` | data |  |
| 6 | EXAMPLES | `VPOINT.CPP` | 1,273 | `ad908b39aa9d` | shipped |  |
| 6 | EXAMPLES | `VPOINT.H` | 1,037 | `a91e80a11e86` | shipped |  |
| 6 | EXAMPLES | `XSTRING.CPP` | 1,837 | `408aef544b13` | shipped |  |
| 6 | LLIB | `C0DL.OBJ` | 1,508 | `f15870cacfd8` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 6 | LLIB | `C0FL.OBJ` | 2,214 | `f5cf4fcb3045` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 6 | LLIB | `C0L.OBJ` | 2,189 | `a9bba9130a47` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 6 | LLIB | `CL.LIB` | 252,416 | `e46928b89fd1` | source | [`rtl/`](rtl/) |
| 6 | LLIB | `MATHL.LIB` | 21,004 | `797aa5ab32eb` | source | [`rtl/`](rtl/) |
| 6 | LLIB | `OLDSTRML.LIB` | 13,824 | `b76b6c2b28ab` | source | [`rtl/`](rtl/) |
| 6 | MANUAL | `BASIC.DOC` | 37,393 | `70b7a52c9284` | data |  |
| 6 | MANUAL | `PROLOG.DOC` | 22,788 | `4a97d73aa24c` | data |  |
| 6 | MANUAL | `TCREF.DOC` | 4,954 | `f77737162f72` | data |  |
| 6 | MLIB | `C0DM.OBJ` | 1,534 | `bdcaa69ae97d` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 6 | MLIB | `C0FM.OBJ` | 2,320 | `0da65b8b21f5` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 6 | MLIB | `C0M.OBJ` | 2,320 | `0da65b8b21f5` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 6 | MLIB | `CM.LIB` | 237,568 | `70bff7e8c8a2` | source | [`rtl/`](rtl/) |
| 6 | MLIB | `MATHM.LIB` | 20,436 | `7b4c51061f7a` | source | [`rtl/`](rtl/) |
| 6 | MLIB | `OLDSTRMM.LIB` | 11,264 | `68c28f87c20b` | source | [`rtl/`](rtl/) |
| 6 | MMACROS | `BIOS.INC` | 4,364 | `07d4fbae49bd` | shipped |  |
| 6 | MMACROS | `DOS.INC` | 6,052 | `7babcdc32d25` | shipped |  |
| 6 | MMACROS | `KBD.INC` | 3,441 | `49ec768ca9fc` | shipped |  |
| 6 | MMACROS | `MBIOS.MAC` | 13,380 | `bc481e59aeec` | shipped |  |
| 6 | MMACROS | `MDOS.MAC` | 40,482 | `b9b923846346` | shipped |  |
| 6 | MMACROS | `MMACROS.MAC` | 9,345 | `fee9da3af432` | shipped |  |
| 6 | WEXAMPLE | `BITMAP.CPP` | 1,253 | `8b242fd48eaf` | shipped |  |
| 6 | WEXAMPLE | `BITMAP.DEF` | 198 | `190ed53ae336` | shipped |  |
| 6 | WEXAMPLE | `BITMAP.DLL` | 9,133 | `da11d675154a` | shipped | the same archive |
| 6 | WEXAMPLE | `BITMAP.H` | 1,089 | `8a5cfd4ea46e` | shipped |  |
| 6 | WEXAMPLE | `BITMAP.PRJ` | 4,680 | `676772d987e9` | data |  |
| 6 | WEXAMPLE | `BITMAP.RC` | 20 | `cdccbe1c5e50` | shipped |  |
| 6 | WEXAMPLE | `BULLET.BMP` | 342 | `283f7fad6e49` | data |  |
| 6 | WEXAMPLE | `CHKBOFF.BMP` | 122 | `9c3f12a30d68` | data |  |
| 6 | WEXAMPLE | `CHKBON.BMP` | 122 | `687a714420d6` | data |  |
| 6 | WEXAMPLE | `CODEC.BMP` | 1,014 | `bb1370dfcccb` | data |  |
| 6 | WEXAMPLE | `CONTINUE.BMP` | 822 | `db0d4b71a100` | data |  |
| 6 | WEXAMPLE | `DDECLNT.C` | 15,836 | `dea67fd2d681` | shipped |  |
| 6 | WEXAMPLE | `DDECLNT.H` | 712 | `5097d9607784` | shipped |  |
| 6 | WEXAMPLE | `DDESRVR.C` | 11,231 | `821f2a65c34b` | shipped |  |
| 6 | WEXAMPLE | `DDESRVR.H` | 690 | `f0bd45e3acc8` | shipped |  |
| 6 | WEXAMPLE | `DLLDEMO.CPP` | 9,676 | `30fb630d5820` | shipped |  |
| 6 | WEXAMPLE | `DLLDEMO.DEF` | 204 | `ed05c4d27456` | shipped |  |
| 6 | WEXAMPLE | `DLLDEMO.ICO` | 766 | `60347012c3f3` | data |  |
| 6 | WEXAMPLE | `DLLDEMO.PRJ` | 4,857 | `22291899bfa5` | data |  |
| 6 | WEXAMPLE | `DLLDEMO.RC` | 152 | `d8abc4c5a4df` | shipped |  |
| 6 | WEXAMPLE | `DLLDEMO1.BMP` | 10,558 | `25c2ad6a50c5` | data |  |
| 6 | WEXAMPLE | `DLLDEMO2.BMP` | 10,078 | `84154eb9395c` | data |  |
| 6 | WEXAMPLE | `DLLSHELL.CPP` | 907 | `43ff4ba79a77` | shipped |  |
| 6 | WEXAMPLE | `DONE.BMP` | 822 | `a6fe9e9071e7` | data |  |
| 6 | WEXAMPLE | `FFIND.C` | 31,357 | `7c18d3642fe3` | shipped |  |
| 6 | WEXAMPLE | `FFIND.DEF` | 362 | `d491aec22b4c` | shipped |  |
| 6 | WEXAMPLE | `FFIND.H` | 810 | `186b43b30d7b` | shipped |  |
| 6 | WEXAMPLE | `FFIND.ICO` | 1,094 | `91cfac6af3da` | data |  |
| 6 | WEXAMPLE | `FFIND.PRJ` | 4,810 | `e6f4560d20f0` | data |  |
| 6 | WEXAMPLE | `FFIND.RC` | 2,608 | `bb46d0c64e54` | shipped |  |
| 6 | WEXAMPLE | `HDUMP.C` | 35,593 | `ce301bb6fc2b` | shipped |  |
| 6 | WEXAMPLE | `HDUMP.DEF` | 383 | `a5aa344d8774` | shipped |  |
| 6 | WEXAMPLE | `HDUMP.H` | 443 | `562f3c30fd23` | shipped |  |
| 6 | WEXAMPLE | `HDUMP.ICO` | 1,094 | `05797b05b7d0` | data |  |
| 6 | WEXAMPLE | `HDUMP.PRJ` | 4,810 | `e71a34886e7a` | data |  |
| 6 | WEXAMPLE | `HDUMP.RC` | 1,979 | `592efa4e4ed5` | shipped |  |
| 6 | WEXAMPLE | `HELP.CUR` | 326 | `f147f6177795` | data |  |
| 6 | WEXAMPLE | `HELPEX.C` | 13,317 | `6670ae405410` | shipped |  |
| 6 | WEXAMPLE | `HELPEX.DEF` | 255 | `2f60185194a1` | shipped |  |
| 6 | WEXAMPLE | `HELPEX.DLG` | 323 | `9f9e40f33308` | shipped |  |
| 6 | WEXAMPLE | `HELPEX.H` | 814 | `c2f9b701b9cd` | shipped |  |
| 6 | WEXAMPLE | `HELPEX.HLP` | 30,232 | `96f244dc9366` | data |  |
| 6 | WEXAMPLE | `HELPEX.HPJ` | 706 | `5e771d47d8b6` | shipped |  |
| 6 | WEXAMPLE | `HELPEX.PH` | 2,483 | `289fba73f970` | shipped |  |
| 6 | WEXAMPLE | `HELPEX.PRJ` | 4,556 | `cdddd5ace46c` | data |  |
| 6 | WEXAMPLE | `HELPEX.RC` | 1,407 | `85e3ebb91da7` | shipped |  |
| 6 | WEXAMPLE | `HELPEX.RTF` | 35,554 | `f6a65fc11ab7` | shipped |  |
| 6 | WEXAMPLE | `HELPICON.BMP` | 178 | `baaa32467c9f` | data |  |
| 6 | WEXAMPLE | `HELPIDS.H` | 595 | `b2ab09694b81` | shipped |  |
| 6 | WEXAMPLE | `KEYS.RTF` | 14,030 | `8819e68ebd40` | shipped |  |
| 6 | WEXAMPLE | `MAX2ICON.BMP` | 146 | `59652fc6746b` | data |  |
| 6 | WEXAMPLE | `MOUSE.BMP` | 194 | `5751ccf98ee9` | data |  |
| 6 | WEXAMPLE | `MSGPROC.C` | 4,305 | `1feae5f1674e` | shipped |  |
| 6 | WEXAMPLE | `MSGPROC.H` | 352 | `436b66222c7c` | shipped |  |
| 6 | WEXAMPLE | `MSGWND.C` | 31,377 | `59f8e6effef5` | shipped |  |
| 6 | WEXAMPLE | `MSGWND.DEF` | 386 | `3bfd842a21f7` | shipped |  |
| 6 | WEXAMPLE | `MSGWND.H` | 310 | `ee64180cb105` | shipped |  |
| 6 | WEXAMPLE | `MSGWND.ICO` | 1,094 | `0826df4054a0` | data |  |
| 6 | WEXAMPLE | `MSGWND.PRJ` | 5,695 | `22841e137064` | data |  |
| 6 | WEXAMPLE | `MSGWND.RC` | 927 | `75d273a936fc` | shipped |  |
| 6 | WEXAMPLE | `TERMS.RTF` | 1,981 | `89b5bb63f374` | shipped |  |
| 6 | WEXAMPLE | `TODO.DEF` | 206 | `577a26d97f1c` | shipped |  |
| 6 | WEXAMPLE | `TODO.PRJ` | 6,142 | `a7b0ad685095` | data |  |
| 6 | WEXAMPLE | `TODODEFS.H` | 920 | `de58e58b1ddd` | shipped |  |
| 6 | WEXAMPLE | `TODODLGS.CPP` | 14,775 | `a301974c19f8` | shipped |  |
| 6 | WEXAMPLE | `TODODLGS.H` | 5,919 | `de2227b7d9d7` | shipped |  |
| 6 | WEXAMPLE | `TODOLIST.CPP` | 17,325 | `3f19bb6cee48` | shipped |  |
| 6 | WEXAMPLE | `TODOLIST.H` | 11,947 | `97d912034f88` | shipped |  |
| 6 | WEXAMPLE | `TODOWIN.CPP` | 3,933 | `631a2d8dac19` | shipped |  |
| 6 | WEXAMPLE | `TODOWIN.H` | 9,937 | `8b9a4b3d2f5f` | shipped |  |
| 6 | WEXAMPLE | `TODOWIN.RC` | 3,273 | `855de80d196a` | shipped |  |
| 6 | WEXAMPLE | `TSTAPP.C` | 27,072 | `60391e266ec8` | shipped |  |
| 6 | WEXAMPLE | `TSTAPP.DEF` | 386 | `3f83b4c97771` | shipped |  |
| 6 | WEXAMPLE | `TSTAPP.H` | 391 | `b28f388453f2` | shipped |  |
| 6 | WEXAMPLE | `TSTAPP.ICO` | 1,094 | `3a8a54bab546` | data |  |
| 6 | WEXAMPLE | `TSTAPP.PRJ` | 5,881 | `9db15ae5465b` | data |  |
| 6 | WEXAMPLE | `TSTAPP.RC` | 1,057 | `f6bfdff00cb3` | shipped |  |
| 6 | WEXAMPLE | `WHELLO.CPP` | 9,139 | `c3f7ad21a295` | shipped |  |
| 6 | WEXAMPLE | `WHELLO.DEF` | 206 | `3be7d42869c9` | shipped |  |
| 6 | WEXAMPLE | `WHELLO.ICO` | 766 | `60347012c3f3` | data |  |
| 6 | WEXAMPLE | `WHELLO.MAK` | 434 | `07edd45f97ac` | shipped |  |
| 6 | WEXAMPLE | `WHELLO.PRJ` | 4,722 | `20850c79128f` | data |  |
| 6 | WEXAMPLE | `WHELLO.RC` | 24 | `4acda3b05937` | shipped |  |
| 6 | WEXAMPLE | `WINWORD.BMP` | 438 | `023142e8be9b` | data |  |
| 6 | WINCLUDE | `CUSTCNTL.H` | 2,826 | `84b692dd1612` | shipped |  |
| 6 | WINCLUDE | `DDE.H` | 3,917 | `b228406a0372` | shipped |  |
| 6 | WINCLUDE | `DRIVINIT.H` | 5,251 | `26688c122314` | shipped |  |
| 6 | WINCLUDE | `WINDOWS.H` | 120,094 | `82658f31ca25` | shipped |  |
| 6 | WINCLUDE | `WINDOWS.INC` | 58,084 | `a38b017ccef4` | shipped |  |
| 6 | XLIB | `EMU.LIB` | 17,410 | `7c67041c3dd7` | source | [`rtl/`](rtl/) |
| 6 | XLIB | `FP87.LIB` | 5,072 | `838f13e5f55e` | source | [`rtl/`](rtl/) |
| 6 | XLIB | `GRAPHICS.LIB` | 29,263 | `65527e0caf50` | source | [`rtl/`](rtl/) |
| 6 | XLIB | `IMPORT.LIB` | 70,656 | `519b6e63eacf` | data | an import library: names and numbers, no code |
| 6 | XLIB | `MATHERR.C` | 4,715 | `ac9c4ff6150b` | shipped |  |
| 6 | XLIB | `OVERLAY.LIB` | 16,384 | `2d79ea89cadf` | source | [`rtl/`](rtl/) |
| 6 | XLIB | `WILDARGS.OBJ` | 242 | `fc24a6dc55f4` | source | [`rtl/`](rtl/) |
| 7 |  | `DISK7.DSK` | 5 | `c0d928b0ec49` | data |  |
| 8 |  | `DISK8.DSK` | 5 | `77e7acf04d5b` | data |  |
| 8 | DOC | `DEFAULTS.TEM` | 4,877 | `7b9fcaa6f3b8` | shipped |  |
| 8 | DOC | `HELPME!.DOC` | 41,048 | `38c3d5f0fa0d` | data |  |
| 8 | DOC | `OLDSTR.DOC` | 37,627 | `f87a91377811` | data |  |
| 8 | DOC | `UTIL.DOC` | 110,510 | `3a81a7993829` | data |  |
| 8 | DOC | `WINPRIMR.DOC` | 42,195 | `3848dab639ff` | data |  |
| 8 | SLIB | `C0DS.OBJ` | 1,534 | `e8f3e658dc69` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 8 | SLIB | `C0FS.OBJ` | 2,315 | `e46157ce6111` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 8 | SLIB | `C0FT.OBJ` | 2,146 | `1e3bcd643198` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 8 | SLIB | `C0S.OBJ` | 2,315 | `e46157ce6111` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 8 | SLIB | `C0T.OBJ` | 2,146 | `1e3bcd643198` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 8 | SLIB | `CS.LIB` | 234,496 | `ad4b308d7689` | source | [`rtl/`](rtl/) |
| 8 | SLIB | `MATHS.LIB` | 20,436 | `5385666ec65b` | source | [`rtl/`](rtl/) |
| 8 | SLIB | `OLDSTRMS.LIB` | 11,264 | `7bfba71592d4` | source | [`rtl/`](rtl/) |
| 8 | WINLIB | `C0WC.OBJ` | 1,638 | `1d39ebf2d165` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 8 | WINLIB | `C0WL.OBJ` | 1,641 | `5a1f39915886` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 8 | WINLIB | `C0WM.OBJ` | 1,668 | `25ff12aef9e5` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 8 | WINLIB | `C0WS.OBJ` | 1,665 | `9490c990299c` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 8 | WINLIB | `CWINC.LIB` | 52,736 | `0c448fdd70a6` | none |  |
| 8 | WINLIB | `CWINL.LIB` | 52,736 | `117ff393d1df` | none |  |
| 8 | WINLIB | `CWINM.LIB` | 52,224 | `0706020b3278` | none |  |
| 8 | WINLIB | `CWINS.LIB` | 51,712 | `8c2bcccac75b` | none |  |
| 9 | CHAPXMPL | `ADD.ASM` | 1,294 | `95773f656338` | shipped |  |
| 9 | CHAPXMPL | `ADDPRO.PRO` | 429 | `3e9aa36a072d` | shipped |  |
| 9 | CHAPXMPL | `ASMPROC.ASM` | 1,061 | `8600942d7f20` | shipped |  |
| 9 | CHAPXMPL | `AVERAGE.ASM` | 1,685 | `0a62bd5d849a` | shipped |  |
| 9 | CHAPXMPL | `CALCAVG.CPP` | 774 | `cea5db6d2613` | shipped |  |
| 9 | CHAPXMPL | `CALLCT.CPP` | 613 | `5ae834b2ca51` | shipped |  |
| 9 | CHAPXMPL | `CNTWORDS.ASM` | 8,065 | `717930c1a872` | shipped |  |
| 9 | CHAPXMPL | `COUNT.ASM` | 2,461 | `8d38ebfe401a` | shipped |  |
| 9 | CHAPXMPL | `COUNTLG.ASM` | 2,733 | `926372a428a7` | shipped |  |
| 9 | CHAPXMPL | `DOTOTAL.ASM` | 1,462 | `dcbc4cf5cd49` | shipped |  |
| 9 | CHAPXMPL | `DOTOTAL2.ASM` | 1,275 | `975569886110` | shipped |  |
| 9 | CHAPXMPL | `ENVSTR.ASM` | 3,859 | `7b1467cdfec3` | shipped |  |
| 9 | CHAPXMPL | `ENVTEST.PAS` | 707 | `e31c7b2e4e87` | shipped |  |
| 9 | CHAPXMPL | `FROM_ASM.ASM` | 671 | `c96f0ecc028f` | shipped |  |
| 9 | CHAPXMPL | `FROM_NEW.ASM` | 517 | `a4b8f5fab24c` | shipped |  |
| 9 | CHAPXMPL | `FUNC.PRO` | 327 | `c76e37bc71ec` | shipped |  |
| 9 | CHAPXMPL | `HELLO.ASM` | 713 | `3cf790c109db` | shipped |  |
| 9 | CHAPXMPL | `HELLO2.ASM` | 1,832 | `57760743bc8d` | shipped |  |
| 9 | CHAPXMPL | `HELLOPRN.ASM` | 887 | `ba303502ada9` | shipped |  |
| 9 | CHAPXMPL | `HEXSTR.ASM` | 2,394 | `348f0121ab66` | shipped |  |
| 9 | CHAPXMPL | `HEXTEST.PAS` | 538 | `1325876a030a` | shipped |  |
| 9 | CHAPXMPL | `IDLEXMPL.ASM` | 2,447 | `cc3421fb90d6` | shipped |  |
| 9 | CHAPXMPL | `IFUNC.ASM` | 1,104 | `f9d16d8abdc7` | shipped |  |
| 9 | CHAPXMPL | `MAIN.ASM` | 921 | `b1c74350528c` | shipped |  |
| 9 | CHAPXMPL | `MASEXMPL.ASM` | 3,152 | `e4f633c21209` | shipped |  |
| 9 | CHAPXMPL | `MULT_C&D.ASM` | 4,336 | `9e4e959db2c3` | shipped |  |
| 9 | CHAPXMPL | `MYASM.ASM` | 767 | `24faba5ef3dd` | shipped |  |
| 9 | CHAPXMPL | `MYPROLOG.PRO` | 352 | `177e5d45e679` | shipped |  |
| 9 | CHAPXMPL | `PLUSONE.C` | 542 | `df7baf368896` | shipped |  |
| 9 | CHAPXMPL | `PRIMES.ASM` | 3,871 | `946a6c488d57` | shipped |  |
| 9 | CHAPXMPL | `REVERSE.ASM` | 2,148 | `fa5759867f7e` | shipped |  |
| 9 | CHAPXMPL | `SAMPLE.PAS` | 1,237 | `1ed93862a947` | shipped |  |
| 9 | CHAPXMPL | `SCROL.ASM` | 1,977 | `748fe62b879e` | shipped |  |
| 9 | CHAPXMPL | `SCROLLH.PRO` | 729 | `5601b53c0c76` | shipped |  |
| 9 | CHAPXMPL | `SHOWMESS.PRO` | 655 | `becfb46827ba` | shipped |  |
| 9 | CHAPXMPL | `SHOWNEW.PRO` | 811 | `a6e524edbd84` | shipped |  |
| 9 | CHAPXMPL | `SHOWTOT.CPP` | 487 | `68a754194e75` | shipped |  |
| 9 | CHAPXMPL | `SQRETBLE.C` | 882 | `5df9b72ec342` | shipped |  |
| 9 | CHAPXMPL | `SQRTBLE2.C` | 890 | `de28b898f6c9` | shipped |  |
| 9 | CHAPXMPL | `STDSEG.ASM` | 882 | `2e940fc537f0` | shipped |  |
| 9 | CHAPXMPL | `STRINGUP.C` | 3,230 | `eb03bffd30d3` | shipped |  |
| 9 | CHAPXMPL | `SUB1.ASM` | 1,612 | `c3d7cd456002` | shipped |  |
| 9 | CHAPXMPL | `TOGLFLAG.ASM` | 764 | `ffd1edd1e382` | shipped |  |
| 9 | CHAPXMPL | `TOGLFLAG.C` | 383 | `72eb5b976e44` | shipped |  |
| 9 | CHAPXMPL | `TSAMPLE.PAS` | 59 | `75663eed2768` | shipped |  |
| 9 | CHAPXMPL | `XCHANGE.ASM` | 1,850 | `4d8b924857ce` | shipped |  |
| 9 | CHAPXMPL | `XCHANGE.PAS` | 1,402 | `708b4a34f77e` | shipped |  |
| 9 |  | `DISK9.DSK` | 5 | `4f99cbc7d285` | data |  |
| 9 | HLIB | `C0FH.OBJ` | 2,110 | `8776b7313ec4` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 9 | HLIB | `C0H.OBJ` | 2,110 | `8776b7313ec4` | shipped | C0.ASM, C0D.ASM, C0W.ASM in STARTUP.ZIP; rebuilt in rtl/ |
| 9 | HLIB | `CH.LIB` | 248,320 | `3e4948c1666c` | source | [`rtl/`](rtl/) |
| 9 | HLIB | `MATHH.LIB` | 20,241 | `70f05415e3d4` | source | [`rtl/`](rtl/) |
| 9 | HLIB | `OLDSTRMH.LIB` | 14,848 | `91be42978e9b` | source | [`rtl/`](rtl/) |
| 9 | TAEXMPL1 | `BIOS.INC` | 4,364 | `07d4fbae49bd` | shipped |  |
| 9 | TAEXMPL1 | `BIOSMAC.DOC` | 16,405 | `f4113ab4a212` | data |  |
| 9 | TAEXMPL1 | `DEMO1.BAT` | 21 | `699b08be5169` | shipped |  |
| 9 | TAEXMPL1 | `DOS.INC` | 6,052 | `7babcdc32d25` | shipped |  |
| 9 | TAEXMPL1 | `DOSMAC.DOC` | 51,638 | `d6b084cf31e1` | data |  |
| 9 | TAEXMPL1 | `IASCIIZS.ASM` | 2,651 | `17950a2acb75` | shipped |  |
| 9 | TAEXMPL1 | `IBIOS.MAC` | 13,403 | `7c9d94ce0af1` | shipped |  |
| 9 | TAEXMPL1 | `IBYTECPY.ASM` | 3,677 | `935e7cc45488` | shipped |  |
| 9 | TAEXMPL1 | `IDELCHAR.ASM` | 2,167 | `f2237c9d5527` | shipped |  |
| 9 | TAEXMPL1 | `IDOS.INC` | 2,760 | `aed3f1eab063` | shipped |  |
| 9 | TAEXMPL1 | `IDOS.MAC` | 40,476 | `05817c9e57bf` | shipped |  |
| 9 | TAEXMPL1 | `IEXECDOS.ASM` | 17,594 | `0562b79d1061` | shipped |  |
| 9 | TAEXMPL1 | `IFINDBYT.ASM` | 3,968 | `d008e4fc0b1e` | shipped |  |
| 9 | TAEXMPL1 | `IFINDFIL.ASM` | 13,697 | `fd5719011a9c` | shipped |  |
| 9 | TAEXMPL1 | `IFINDREP.ASM` | 2,557 | `ebdd190106a7` | shipped |  |
| 9 | TAEXMPL1 | `ILOCSTRG.ASM` | 2,569 | `d0db19567bc5` | shipped |  |
| 9 | TAEXMPL1 | `IMACROS.MAC` | 9,381 | `0d70f0239035` | shipped |  |
| 9 | TAEXMPL1 | `IPARAM.ASM` | 12,743 | `c4bb396de5c4` | shipped |  |
| 9 | TAEXMPL1 | `IPARSEFN.ASM` | 6,567 | `777760198a97` | shipped |  |
| 9 | TAEXMPL1 | `ISKPWHIT.ASM` | 2,171 | `d5baa4b36cb7` | shipped |  |
| 9 | TAEXMPL1 | `IWHEREIS.ASM` | 18,071 | `620d2fc751bd` | shipped |  |
| 9 | TAEXMPL1 | `IWHGLOBL.INC` | 1,160 | `9d57dbff1b99` | shipped |  |
| 9 | TAEXMPL1 | `IWRITEPS.ASM` | 2,805 | `7f73764c6c7a` | shipped |  |
| 9 | TAEXMPL1 | `KBD.INC` | 3,441 | `49ec768ca9fc` | shipped |  |
| 9 | TAEXMPL1 | `WHEREIS.DOC` | 4,253 | `6089fec4e632` | data |  |
| 9 | TAEXMPL1 | `WHEREIS.MAK` | 1,721 | `c2342c838b94` | shipped |  |
| 9 | TAEXMPL1 | `WHUSAGE.INC` | 1,634 | `a6c9c45d4c89` | shipped |  |
| 9 | TFEXMPL | `CALLTEST.C` | 389 | `3ee4438cce73` | shipped |  |
| 9 | TFEXMPL | `CALLTEST.EXE` | 6,477 | `4f6cc9ee183c` | shipped | the same archive |
| 9 | TFEXMPL | `OVRDEMO.EXE` | 9,253 | `332dbd860f2b` | shipped | the same archive |
| 9 | TFEXMPL | `OVRDEMO.OVR` | 118 | `4406b731d1d1` | shipped | the same archive |
| 9 | TFEXMPL | `OVRDEMO.PAS` | 1,603 | `ba2a951ef02e` | shipped |  |
| 9 | TFEXMPL | `OVRDEMO1.PAS` | 246 | `74743fe30cee` | shipped |  |
| 9 | TFEXMPL | `OVRDEMO2.PAS` | 246 | `810f58de72d6` | shipped |  |
| 9 | TFEXMPL | `PLOST.C` | 512 | `63fa9e42e72a` | shipped |  |
| 9 | TFEXMPL | `PLOST.EXE` | 9,254 | `5bf3e9a7e7ba` | shipped | the same archive |
| 9 | TFEXMPL | `PLOSTPAS.EXE` | 6,829 | `8f894acf7c31` | shipped | the same archive |
| 9 | TFEXMPL | `PLOSTPAS.PAS` | 486 | `8d04f8da3300` | shipped |  |
| 9 | TFEXMPL | `PRIME0.C` | 725 | `0abf026e86f1` | shipped |  |
| 9 | TFEXMPL | `PRIME0.EXE` | 10,996 | `0ef594ab458e` | shipped | the same archive |
| 9 | TFEXMPL | `PRIME0PA.EXE` | 4,433 | `f7976fe9ca00` | shipped | the same archive |
| 9 | TFEXMPL | `PRIME0PA.PAS` | 1,008 | `ef67cf3e0e41` | shipped |  |
| 9 | TFEXMPL | `PRIME1.C` | 275 | `d09a017c70ca` | shipped |  |
| 9 | TFEXMPL | `PRIME1.EXE` | 8,912 | `81d221914ae4` | shipped | the same archive |
| 9 | TFEXMPL | `PRIME1PA.EXE` | 3,966 | `ad2cdb9ed7e8` | shipped | the same archive |
| 9 | TFEXMPL | `PRIME1PA.PAS` | 395 | `ff850866423c` | shipped |  |
| 9 | TFEXMPL | `PRIME2.C` | 356 | `4889031149e2` | shipped |  |
| 9 | TFEXMPL | `PRIME2.EXE` | 26,028 | `1dd059c00233` | shipped | the same archive |
| 9 | TFEXMPL | `PRIME2PA.EXE` | 6,080 | `cf9704357ff0` | shipped | the same archive |
| 9 | TFEXMPL | `PRIME2PA.PAS` | 483 | `ddcd3e13cc41` | shipped |  |
| 9 | TFEXMPL | `PRIME3.C` | 380 | `c061b56c533b` | shipped |  |
| 9 | TFEXMPL | `PRIME3.EXE` | 26,063 | `b41cd8fbfb8e` | shipped | the same archive |
| 9 | TFEXMPL | `PRIME3PA.EXE` | 6,115 | `e6abeabaef31` | shipped | the same archive |
| 9 | TFEXMPL | `PRIME3PA.PAS` | 509 | `0e3acdb94aa0` | shipped |  |
| 9 | TFEXMPL | `PRIME4.C` | 389 | `436cf61fdca9` | shipped |  |
| 9 | TFEXMPL | `PRIME4.EXE` | 9,016 | `e3e70cb5c75d` | shipped | the same archive |
| 9 | TFEXMPL | `PRIME4PA.EXE` | 4,122 | `bf7a9882b300` | shipped | the same archive |
| 9 | TFEXMPL | `PRIME4PA.PAS` | 617 | `a1f557dfccb7` | shipped |  |
| 9 | TFEXMPL | `PRIME5.C` | 421 | `9da3773b7f7f` | shipped |  |
| 9 | TFEXMPL | `PRIME5.EXE` | 10,902 | `45437d3448b9` | shipped | the same archive |
| 9 | TFEXMPL | `PRIME5PA.EXE` | 7,009 | `660f1faeb711` | shipped | the same archive |
| 9 | TFEXMPL | `PRIME5PA.PAS` | 626 | `98a5ce9bb5cf` | shipped |  |
| 9 | TFEXMPL | `PRIME6.C` | 418 | `ae91eb1fd0ad` | shipped |  |
| 9 | TFEXMPL | `PRIME6.EXE` | 10,902 | `250ddc4025ea` | shipped | the same archive |
| 9 | TFEXMPL | `PRIME6PA.EXE` | 4,218 | `bda734a30aaf` | shipped | the same archive |
| 9 | TFEXMPL | `PRIME6PA.PAS` | 619 | `49c535a8bdc3` | shipped |  |
| 9 | TFEXMPL | `PTOLL.C` | 563 | `41f9f658e4e9` | shipped |  |
| 9 | TFEXMPL | `PTOLL.EXE` | 9,346 | `8a6e52a71dd7` | shipped | the same archive |
| 9 | TFEXMPL | `PTOLLPAS.EXE` | 6,908 | `ca2ff617d7a9` | shipped | the same archive |
| 9 | TFEXMPL | `PTOLLPAS.PAS` | 500 | `91a7bdf53305` | shipped |  |
| 10 |  | `DISK10.DSK` | 6 | `9657e5102a40` | data |  |
| 10 | TDEXMPL | `TCDEMO.C` | 5,710 | `2d9b7dc49944` | shipped |  |
| 10 | TDEXMPL | `TCDEMO.EXE` | 27,543 | `6236a90b75ff` | shipped | the same archive |
| 10 | TDEXMPL | `TCDEMOB.C` | 5,688 | `3fd876dddc23` | shipped |  |
| 10 | TDEXMPL | `TCDEMOB.EXE` | 27,542 | `a92b464c9223` | shipped | the same archive |
| 10 | TDEXMPL | `TPDEMO.EXE` | 22,389 | `2d2fefda7962` | shipped | the same archive |
| 10 | TDEXMPL | `TPDEMO.PAS` | 5,373 | `848c611253e9` | shipped |  |
| 10 | TDEXMPL | `TPDEMOB.EXE` | 22,362 | `9c95734b00de` | shipped | the same archive |
| 10 | TDEXMPL | `TPDEMOB.PAS` | 5,665 | `c13088f20ef6` | shipped |  |
| 10 | TDW | `TDW.EXE` | 461,824 | `75b2194c9755` | partly | [`tdw/`](tdw/) |
| 10 | TDW | `TDWHELP.TDH` | 134,265 | `d0ac5fc3fc41` | data |  |
| 10 | TDW | `WINDEBUG.DLL` | 12,800 | `9845fa72b6b8` | Microsoft | [`windebug/`](windebug/) |
| 10 | TDW | `WREMOTE.EXE` | 22,528 | `c3c7c46e2d7f` | source | [`wremote/`](wremote/) |
| 10 | TDW | `WRSETUP.EXE` | 10,752 | `bc1d64323cf0` | source | [`wrsetup/`](wrsetup/) |
| 10 | TPROF | `TF386.EXE` | 24,614 | `65e4b20b3211` | source | [`td386/`](td386/) |
| 10 | TPROF | `TFHELP.TFH` | 69,887 | `b176455d9cfd` | data |  |
| 10 | TPROF | `TFINST.EXE` | 105,822 | `c239276a9436` | source | [`tdinst/`](tdinst/) |
| 10 | TPROF | `TFREMOTE.EXE` | 24,170 | `d5caf5db5581` | source | [`tfremote/`](tfremote/) |
| 10 | TPROF | `TPROF.EXE` | 331,104 | `efb56ba6da63` | source | [`tprof/`](tprof/) |
| 11 | CLASSSRC | `ABSTARRY.CPP` | 13,791 | `11ca2d221667` | shipped |  |
| 11 | CLASSSRC | `ARRAY.CPP` | 4,004 | `5f084bd36e32` | shipped |  |
| 11 | CLASSSRC | `ASSOC.CPP` | 4,000 | `aee303e5c639` | shipped |  |
| 11 | CLASSSRC | `BAG.CPP` | 1,814 | `71112c4ee889` | shipped |  |
| 11 | CLASSSRC | `BUILD.BAT` | 893 | `bffd8a6d3c91` | shipped |  |
| 11 | CLASSSRC | `CLASSLIB.RSP` | 270 | `3c957a114157` | shipped |  |
| 11 | CLASSSRC | `COLLECT.CPP` | 2,917 | `cc3fd24a5e64` | shipped |  |
| 11 | CLASSSRC | `CONTAIN.CPP` | 12,903 | `4e66242ec419` | shipped |  |
| 11 | CLASSSRC | `DBLLIST.CPP` | 14,596 | `92cc23f0c592` | shipped |  |
| 11 | CLASSSRC | `DEQUE.CPP` | 4,554 | `91cd5b46189a` | shipped |  |
| 11 | CLASSSRC | `DICT.CPP` | 3,460 | `c9f27e8c17d7` | shipped |  |
| 11 | CLASSSRC | `HASHTBL.CPP` | 10,576 | `f5ab1278ced2` | shipped |  |
| 11 | CLASSSRC | `LDATE.CPP` | 3,821 | `14b4ce86a029` | shipped |  |
| 11 | CLASSSRC | `LIST.CPP` | 7,989 | `49022488b94b` | shipped |  |
| 11 | CLASSSRC | `LTIME.CPP` | 4,350 | `70ef40983214` | shipped |  |
| 11 | CLASSSRC | `OBJECT.CPP` | 10,859 | `0e95a3ea91f3` | shipped |  |
| 11 | CLASSSRC | `QUEUE.CPP` | 3,544 | `6cb791dc549b` | shipped |  |
| 11 | CLASSSRC | `SET.CPP` | 2,331 | `e947394c244f` | shipped |  |
| 11 | CLASSSRC | `SORTABLE.CPP` | 1,597 | `c0a30505e4ac` | shipped |  |
| 11 | CLASSSRC | `SORTARRY.CPP` | 5,020 | `83520b994252` | shipped |  |
| 11 | CLASSSRC | `STACK.CPP` | 4,593 | `21d94ae9ce0f` | shipped |  |
| 11 | CLASSSRC | `STRNG.CPP` | 5,830 | `d87c1fca05a1` | shipped |  |
| 11 |  | `DISK11.DSK` | 6 | `4ff2d2e93809` | data |  |
| 11 | MANTNT | `MANUAL.TNT` | 56,700 | `2702e60a08da` | data |  |
| 11 | TAEXMPL2 | `CONVERT1.INC` | 3,521 | `3b2f6d8a50e1` | shipped |  |
| 11 | TAEXMPL2 | `CONVERT2.INC` | 6,053 | `f7ccf38fb0c8` | shipped |  |
| 11 | TAEXMPL2 | `DEMO2.BAT` | 33 | `9f5fa35636f2` | shipped |  |
| 11 | TAEXMPL2 | `DEMO3.BAT` | 18 | `c95ed0b4d9c1` | shipped |  |
| 11 | TAEXMPL2 | `FILT.ASM` | 8,914 | `650061707405` | shipped |  |
| 11 | TAEXMPL2 | `FILT.DOC` | 7,752 | `8005425af40a` | data |  |
| 11 | TAEXMPL2 | `FILT.MAK` | 1,872 | `6349207d6b76` | shipped |  |
| 11 | TAEXMPL2 | `FILT.RSP` | 456 | `76e61c25da49` | shipped |  |
| 11 | TAEXMPL2 | `GLOBALS.INC` | 2,486 | `b3d52f0598f6` | shipped |  |
| 11 | TAEXMPL2 | `OBYTEHI.ASM` | 1,459 | `694e0052e2f7` | shipped |  |
| 11 | TAEXMPL2 | `OBYTELOW.ASM` | 2,683 | `1ecb9351a20a` | shipped |  |
| 11 | TAEXMPL2 | `OBYTENRM.ASM` | 3,066 | `8ae90ea669ee` | shipped |  |
| 11 | TAEXMPL2 | `OCMDNUM.ASM` | 1,563 | `8cd5baa8095c` | shipped |  |
| 11 | TAEXMPL2 | `OERREXIT.ASM` | 1,726 | `17204b085447` | shipped |  |
| 11 | TAEXMPL2 | `OFCREATE.ASM` | 1,358 | `c132fd09ccd6` | shipped |  |
| 11 | TAEXMPL2 | `OFILALOC.ASM` | 1,598 | `406d8a52c3b0` | shipped |  |
| 11 | TAEXMPL2 | `OFILCLOS.ASM` | 1,394 | `3c6bba4f46a9` | shipped |  |
| 11 | TAEXMPL2 | `OFILEFIL.ASM` | 1,476 | `6cea98202d57` | shipped |  |
| 11 | TAEXMPL2 | `OFILFREE.ASM` | 1,072 | `0b1c034b77fe` | shipped |  |
| 11 | TAEXMPL2 | `OFILREAD.ASM` | 1,921 | `a221f2051387` | shipped |  |
| 11 | TAEXMPL2 | `OFILWRIT.ASM` | 1,916 | `6ad7d3b18d79` | shipped |  |
| 11 | TAEXMPL2 | `OFLFLUSH.ASM` | 1,791 | `07ff46a8d11c` | shipped |  |
| 11 | TAEXMPL2 | `OFOPENR.ASM` | 1,466 | `eb3d410a0c3c` | shipped |  |
| 11 | TAEXMPL2 | `OFOPENW.ASM` | 1,456 | `214d44a9ff41` | shipped |  |
| 11 | TAEXMPL2 | `OLOCASE.ASM` | 1,069 | `894df83cac5e` | shipped |  |
| 11 | TAEXMPL2 | `OPARSCMD.ASM` | 2,703 | `1013f73b5d4b` | shipped |  |
| 11 | TAEXMPL2 | `OPRCBYTE.ASM` | 2,710 | `c19683489a4f` | shipped |  |
| 11 | TAEXMPL2 | `OPROCDOC.ASM` | 1,841 | `7a7d04498237` | shipped |  |
| 11 | TAEXMPL2 | `OPROCLIN.ASM` | 5,458 | `c8c9b25dfec8` | shipped |  |
| 11 | TAEXMPL2 | `OSETOPTN.ASM` | 3,310 | `1a99416a3664` | shipped |  |
| 11 | TAEXMPL2 | `OSPACES.ASM` | 1,208 | `63281ab72c93` | shipped |  |
| 11 | TAEXMPL2 | `OSTORSPC.ASM` | 1,237 | `b0bf512f2e7e` | shipped |  |
| 11 | TAEXMPL2 | `OSTORTAB.ASM` | 1,307 | `cf9b78130fe1` | shipped |  |
| 11 | TAEXMPL2 | `OTABCLR.ASM` | 1,148 | `da69f183b711` | shipped |  |
| 11 | TAEXMPL2 | `OTABNEXT.ASM` | 2,234 | `74e61d6c2806` | shipped |  |
| 11 | TAEXMPL2 | `OTABRSET.ASM` | 1,419 | `fed7c2e9c58f` | shipped |  |
| 11 | TAEXMPL2 | `OTABSET.ASM` | 1,243 | `a13ef61bf870` | shipped |  |
| 11 | TAEXMPL2 | `OUPCASE.ASM` | 1,071 | `9ee2bbb076a7` | shipped |  |
| 11 | TAEXMPL2 | `SHOW87.ASM` | 46,151 | `9986411dd101` | shipped |  |
| 11 | TAEXMPL2 | `SHOW87.DOC` | 2,949 | `f5ed14300129` | data |  |
| 11 | TAEXMPL2 | `VIDEO1.INC` | 6,207 | `47edec2afdf2` | shipped |  |
| 11 | TAEXMPL2 | `VIDEO2.INC` | 17,357 | `b5cdffa2b483` | shipped |  |
| 11 | TASM | `DPMILOAD.EXE` | 10,864 | `9a84d9da9077` | source | [`dpmiload/`](dpmiload/) |
| 11 | TASM | `GREP.COM` | 7,023 | `a4c9faa6988b` | source | [`grep/`](grep/) |
| 11 | TASM | `MAKE.EXE` | 41,174 | `cdcc73cc5ec3` | source | [`make/`](make/) |
| 11 | TASM | `OBJXREF.COM` | 37,957 | `835a536ac3c0` | source | [`objxref/`](objxref/) |
| 11 | TASM | `TASM.EXE` | 106,521 | `712e4127e470` | source | [`tasm/`](tasm/) |
| 11 | TASM | `TASMX.EXE` | 109,234 | `d1cf3399545b` | source | [`tasmx/`](tasmx/) |
| 11 | TASM | `TCREF.EXE` | 7,856 | `78570a175e80` | source | [`tcref/`](tcref/) |
| 11 | TASM | `TLIB.EXE` | 34,864 | `b06333a799af` | source | [`tlib/`](tlib/) |
| 11 | TASM | `TLINK.EXE` | 72,585 | `81701462d0c3` | source | [`tlink/`](tlink/) |
| 11 | TASM | `TOUCH.COM` | 5,124 | `8a7077f35a0e` | source | [`touch/`](touch/) |
| 11 | TDUTIL | `TD286INS.EXE` | 31,595 | `5e7e53bacfce` | source | [`td286ins/`](td286ins/) |
| 11 | TDUTIL | `TDCONVRT.EXE` | 35,366 | `0b6a0daa7c75` | source | [`tdconvrt/`](tdconvrt/) |
| 11 | TDUTIL | `TDDEV.EXE` | 8,544 | `3303365054a2` | source | [`tddev/`](tddev/) |
| 11 | TDUTIL | `TDHELP.TDH` | 135,655 | `8cae2859cd9d` | data |  |
| 11 | TDUTIL | `TDINST.EXE` | 108,038 | `2efa19d3986d` | source | [`tdinst/`](tdinst/) |
| 11 | TDUTIL | `TDMAP.EXE` | 17,920 | `e15bc85a8af2` | source | [`tdmap/`](tdmap/) |
| 11 | TDUTIL | `TDMEM.EXE` | 14,256 | `b600157942d3` | source | [`tdmem/`](tdmem/) |
| 11 | TDUTIL | `TDNMI.COM` | 644 | `61eab1f60015` | source | [`tdnmi/`](tdnmi/) |
| 11 | TDUTIL | `TDPACK.EXE` | 25,600 | `e30873a836b0` | source | [`tdpack/`](tdpack/) |
| 11 | TDUTIL | `TDREMOTE.EXE` | 20,738 | `9e2767bb256a` | source | [`tdremote/`](tdremote/) |
| 11 | TDUTIL | `TDRF.EXE` | 17,378 | `e0e177843383` | source | [`tdrf/`](tdrf/) |
| 11 | TDUTIL | `TDSTRIP.EXE` | 13,788 | `9708a2c4b175` | source | [`tdstrip/`](tdstrip/) |
| 11 | TDUTIL | `TDUMP.EXE` | 79,394 | `a475261d4b68` | source | [`tdump/`](tdump/) |
| 11 | TDWEXMPL | `BCWDEMO.C` | 15,142 | `5e2a2df7649c` | shipped |  |
| 11 | TDWEXMPL | `BCWDEMO.DEF` | 365 | `4503fb9530f0` | shipped |  |
| 11 | TDWEXMPL | `BCWDEMO.EXE` | 15,023 | `cb3cf53a74b0` | shipped | the same archive |
| 11 | TDWEXMPL | `BCWDEMO.H` | 548 | `c951349984aa` | shipped |  |
| 11 | TDWEXMPL | `BCWDEMO.ICO` | 766 | `c51f10ef1890` | data |  |
| 11 | TDWEXMPL | `BCWDEMO.PRJ` | 4,664 | `a02b03350116` | data |  |
| 11 | TDWEXMPL | `BCWDEMO.RC` | 799 | `c33471cec1aa` | shipped |  |
| 11 | TDWEXMPL | `BCWDEMOA.C` | 15,378 | `d6a44ac1dfb5` | shipped |  |
| 11 | TDWEXMPL | `BCWDEMOA.EXE` | 15,023 | `8015a8c6cb35` | shipped | the same archive |
| 11 | TDWEXMPL | `BCWDEMOA.PRJ` | 4,665 | `aaecb9e1c7d2` | data |  |
| 11 | TDWEXMPL | `BCWDEMOB.C` | 15,388 | `bcc33e67fbe5` | shipped |  |
| 11 | TDWEXMPL | `BCWDEMOB.EXE` | 15,025 | `bf008726bc94` | shipped | the same archive |
| 11 | TDWEXMPL | `BCWDEMOB.PRJ` | 4,665 | `b4a99f1bd2a2` | data |  |
| 1, 9 | TD | `TD.EXE` | 433,008 | `f5d7c7ed5f69` | source | [`td/`](td/) |
| 1, 9 | TD | `TD286.EXE` | 509,661 | `592d98a785ce` | partly | [`td286/`](td286/) |
| 1, 9 | TD | `TD386.EXE` | 24,614 | `60a5d2d5bb30` | source | [`td386/`](td386/) |
| 1, 2, 8 | WHELP | `TCHELPW.TCH` | 1,636,621 | `736b45c8f9a3` | data |  |
| 3, 8 | CMDLINE | `BCC.EXE` | 502,432 | `dd5744b99c6f` | source | [`bcc/`](bcc/) |
| 3, 8 | CMDLINE | `CPP.EXE` | 117,332 | `39879c608c26` | source | [`cpp/`](cpp/) |
| 3, 8 | CMDLINE | `MAKE.EXE` | 41,174 | `cdcc73cc5ec3` | source | [`make/`](make/) |
| 3, 8 | CMDLINE | `TLINK.EXE` | 72,585 | `81701462d0c3` | source | [`tlink/`](tlink/) |
| 3, 8 | CMDLINE | `TLINKX.EXE` | 31,568 | `cbe244063f5c` | source | [`xloader/`](xloader/) |
| 3, 8 | CMDLINE | `TLINKX.OVY` | 136,772 | `2a7922547c0a` | source | [`xloader/`](xloader/) |
| 3, 4 | WBIN | `BC.ICO` | 766 | `b9fddcfe2828` | data |  |
| 3, 4 | WBIN | `HC.EXE` | 165,334 | `8d775e4f8009` | Microsoft | the help compiler |
| 3, 4 | WBIN | `IMPDEF.EXE` | 41,366 | `5d5d8442cd0f` | source | [`impdef/`](impdef/) |
| 3, 4 | WBIN | `IMPL2MSG.EXE` | 7,020 | `242fc50158da` | source | [`msgfilters/`](msgfilters/) |
| 3, 4 | WBIN | `IMPLIB.EXE` | 37,990 | `5e69545c1443` | source | [`implib/`](implib/) |
| 3, 4 | WBIN | `RC.EXE` | 57,805 | `2eee20462c1c` | Microsoft | the resource compiler |
| 3, 4 | WBIN | `RC2MSG.EXE` | 7,204 | `07668f120afb` | source | [`msgfilters/`](msgfilters/) |
| 3, 4 | WBIN | `RCPP.ERR` | 14,393 | `53c4d172d684` | data |  |
| 3, 4 | WBIN | `RCPP.EXE` | 129,907 | `f7fba2e6f2fa` | Microsoft | its preprocessor |
| 3, 4 | WBIN | `WINSTUB.EXE` | 578 | `e2f123dddba2` | source | [`winstub/`](winstub/) |
| 3, 4 | WBIN | `WRT.DAT` | 93 | `09d214ef4b06` | data |  |
| 3, 4 | WBIN | `WRT.EXE` | 179,952 | `accb531f0d5c` | others | Whitewater Resource Toolkit |
| 3, 4 | WBIN | `WRT.FON` | 11,264 | `d36e8a1c7a91` | data |  |
| 3, 4 | WBIN | `WRT.HLP` | 171,520 | `c1045fef6c26` | data |  |
| 3, 4 | WBIN | `WRT.IMA` | 481,412 | `71b746749b38` | data |  |
| 4, 5 | HELP | `TCHELP.TCH` | 808,813 | `927e95ad140d` | data |  |
| 5, 7 | BC | `BC.EXE` | 1,018,928 | `9b3de33862fc` | partly | [`bc/`](bc/) |
| 5, 7 | BC | `BCX.EXE` | 33,918 | `913811d85412` | source | [`xloader/`](xloader/) |
| 5, 7 | BC | `BCX.OVY` | 1,020,724 | `68c403b67079` | partly | [`bcx/`](bcx/) |
