# bc30/bcc: Borland C++ 3.0's BCC.EXE, the plan

631,487 bytes, a program for Borland's DOS extender in 69 segments: 476 KB of code in 1,687 functions, and 42 KB of data. Steps 1 and 3
below are done but for a few functions. What is known comes from [tools/survey.py](tools/survey.py), which takes half a minute:

| Code | Bytes | Share | What it means |
|---|---|---|---|
| like a function of `CPP.EXE` 3.0 | 72,400 | 15% | the source is in [../cpp](../cpp); `BCC` has the same files in the same order, and more in some functions |
| like a function of 2.0's `BCC`, 60% of the instructions or more | 106,400 | 22% | [2.0's source](../../bc20/bcc) can be taken over and changed |
| like one of 2.0's, 45 to 60% | 74,700 | 16% | the same, with more work, and some of it may be chance |
| like neither | 211,200 | 44% | to be written from the program, with 2.0's source as the guide to what it does |
| small functions, not compared | 11,100 | 2% | |

The survey compares instructions. A function can have a predecessor in 2.0 and be rewritten so far that it does not show: 2.0 kept its records
in a heap with a swap file, and 3.0 reaches them with far pointers.

## What the survey says about the parts

- **Near `CPP`:** the start, the memory, files, expression parser, types, constants, options and declarators (segments 1, 2, 5, 18, 20, 27, 30, 31, 33, 36, 38, 48).
  16 KB is equal down to the record fields. In functions that are all but equal the differences are addresses of variables, a few record fields that
  stand 4 bytes further on, and places where the compiler does more. So **one source serves both**, with the differences under `#ifdef`.
- **Near 2.0:** the back end. Statements in C (25), the switches, jumps, registers, frames, calls, code bytes, object file, assembler text and debug information
  (41, 49 to 52, 54 to 63), precompiled headers (15) and the names of C++ (46).
- **Like neither:** most of C++ (3, 23, 29, 39, 42, 44, 45), where templates are new; the built-in assembler (19), whose 2.0 version is assembler and is
  not in the comparison; and 64 and 66 to 69, which stand behind the back end and are probably the new optimizations of `-O2`.

## Order of work

1. Let [../cpp/tools/match.py](../cpp/tools/match.py) compare with `BCC` too, and match the files that `CPP` has. They give the record layouts, the
   addresses of the variables and the names of the functions that everything else calls. `CPP.EXE` has to stay byte-identical.
   Done, except for one instruction:
   - All files that `CPP` has are equal in both programs, with the parts that only the compiler has: 41 files, 429 functions, 113 KB of code.
   - Open: `READ_CONFIG_AND_ARGS` in `CONFIG` (34:0082). Borland pushes the address of the default name of the header file as a constant, and ours reads it back
     from the variable, which is one byte longer.
   - Larger parts that only the compiler has are in `src`: `driver/TOPLEVEL.INC` and `BUILTINS.INC`, `expr/*.INC`, `lexer/PRAGMA.INC`, `STRINGS.INC` and
     `TOKSTRM.C`, `parser/TAGS.INC` and `DECLARE.INC`, `types/TYPES.C`. Their headers are `include/COMPILER.H`, `CPPEXPR.H` and `CPPFILE.H`.
   - `symbols.tsv` has the names of the functions and variables. Those of files that are not written yet come from how they are called; check them when the file is done.
     A name with an address in it (`FLAG_7CCC`, `sub_29_282B`) is one whose meaning is not known.
   - How to work: a line `in BCC: SEGMENT at OFFSET` in the source, `#ifdef BCC` for the differences, and `cpp/tools/match.py --bcc FILE --plain --dis all`.
     `bcc/tools/lift.py SEGMENT:OFFSET` prints a function in a short readable form.
     `--update --parts` records the names of the functions that are equal.
2. The data: option tables, messages, keywords, and the order of the files in `DGROUP`.
3. The back end from 2.0's source, file by file. Segments 49 to 64 and the tables in 48 are written: 32 files, 107 KB, all but one of 430 functions equal.
   - Open: `SPLIT_COMMON_TAIL` in `CROSSJMP` (52:0CA1). A comment in the source says what differs.
   - `src/include/CODE.H` has the records (operations, blocks, variables, registers) and the accessors, `OPCODE.H` the numbers of the operations, `OUTPUT.H`
     segments, source files and what writes the object file or the assembler text, `OPERAND.H` the operands of an instruction.
   - The records lie in segments of their own. Borland's functions have the place of a record in a near pointer (`struct Variable near *variable`, `OPERATION op`).
     With an `unsigned` for it the compiler keeps values that it has read, and the code differs.
   - What the back end connects to is written too, and equal: the operators (`CGOPER`, 2:154C), what it asks of symbols and the lists of symbols (40),
     and the debug information (41).
4. The statements, and C++.
   Done, except for one instruction. The statements are in 25 and 26, the asm statement in 14, and C++ has 28 files:
   - classes and their members (`CLASSDEF`, `OPNAMES`, `BASES`), expressions and calls (`CPPEXPR`, `CPPCALL`, `EXPRPACK`, `EXPRNOD2`, `MEMBPTR`)
   - what the compiler makes by itself (`SPECMEMB`, `CTORBODY`, `CPPINIT`), inline functions (`INLINEBD`), and templates (`TEMPLATE`, whose head says how they work)
   - symbols and access (`SYMBOLS`, `NEWSYM`, `ACCESS`, `FUNCDEF`, `LOOKAHD`), the choice of a function (`OVERLOAD`), and names for messages and for the linker
     (`TYPESPEL`, `MANGLE`)
   - initializer lists, of C too (`INITLIST`), and what has to be made at the end of a file, with the destruction of objects (`CPPFINAL`)
   - precompiled headers (`PCH`, whose head has the layout of the file; `KEEPCONV`, `KEEPADDR`, `STRMFILE`, `TOKCONV`)
   - Open: `MANGLE_PARAMETERS` in `MANGLE` (46:1210). Borland has `mov si,dx; test si,80h` where ours has `test dx,80h`. A label that is jumped to before the test
     gives Borland's form, so the source probably has a jump there that the optimizer takes out later.
   - Headers: `CLASSES.H` (classes, members and the nodes that only C++ has), `COMPILER.H` (templates, the class being read, destructions), `CPPFILE.H` (what waits
     for the end of the file), `PCH.H`, `STREAM.H`.

5. The new optimizations and the built-in assembler. Done, all equal:
   - `FLOWLOOP` (67): which block leads to which, the loops, and loops that become a string instruction
   - `LOOPVARS` (68): products of a loop's counter become variables that grow, and the test of a loop moves to its end
   - `SUBEXPR` (66): a value that is known is not computed again, and what does not change moves out of the loop
   - `LIVEVARS` (69): where a variable is still needed, and stores that nobody needs
   - `OPTIMIZE.H` has the records that they share. The head of each file explains its pass with examples in C.
   - `src/inlasm` (19): the assembler, in assembler, with its tables built by macros; `ASMOPND.C` is its connection to the compiler.

   With this 121 files are written and 118 of them are equal. In each of the other three (`CONFIG`, `CROSSJMP`, `MANGLE`) one function differs by itself.
   Besides them 8 KB in 1, 2 and 5 are left, which are the library and the interface of the memory manager, as `CPP` has them:
   `../cpp/tools/build.py` shows where they come from.
   Data that no source has yet, 5.8 KB of 24 KB before the variables without a value:
   - 8:3E5C to 5138, 4.8 KB: the tables of the code generator (`OPERATIONS`, `CLASS_REGISTERS`, `REGISTER_SETS`, the names of the instructions)
   - 8:5138 to 51CA (`REGISTER_NEEDS`, `OPERATOR_CLASSES`), and six masks of registers at 52D3
   - `TOKENS`, `KINDS` and `CTYPE`, whose sources in `CPP` give the same bytes here, and `PROMOTE`, whose table is one entry shorter in `BCC`
   - about 60 bytes in small pieces, of which some are only padding
6. The link, with what [../cpp](../cpp/README.md#how-borland-built-it) taught about entries, relocations and segment attributes.

The IDE of 3.0 has the compiler in it, as 2.0's had, so most of this should serve it too.
