# Borland C++ 3.0: bugs and oddities in the original programs

What was found while the run-time libraries of 3.0 and `CPP.EXE` were made into source. [2.0's list](../bc20/FINDINGS.md) says what
was wrong before. "Run" means that a test program linked with Borland's own library, or with the module named, showed it.
The floating-point tests used Borland's emulator (`87=N`).

## New in 3.0

- **The far heap of Windows programs damages the program's data** (ASMMEM.ASM, `_RLSMEM`; run with Borland's module in
  a DOS program, and other code in place of Windows' global blocks). Small blocks are cut out of 4 KB pools. When the last block of the
  newest pool is freed while there is another pool, the code takes one word too many from the stack. The next words it
  puts there go over its pointer to the heap's data. The count of pools stays 2 where it should become 1. In its place
  the word at the pool's segment number + 4 in the program's data segment is made one less. With the pool at segment
  0A72h it was the word at 0A76h.
- **`coshl` is wrong near 0** (run). `coshl(0)` gives 0 and `coshl(1e-6)` gives -1e-6; both should be 1. The code
  for small arguments finds one number more on the coprocessor's stack than it was written for. `cosh` is right.
- **`coshl` of a large negative number is 0** (run). `coshl(-12000)` gives 0 and no error, and `coshl(12000)` overflows,
  as it should.
- **`sinhl` has the wrong sign near its lower limit** (run). `sinhl(-11000)` is +8.675e+4776. It is right at -5000 and at -12000.
- **`strtol("-0")`** gives -2147483648, and sets `errno` to 34, "Result too large" (run). 2.0 gives 0.
- **A stream with a precision above 20 writes 0** (run). With `precision(25)`, 0.1 comes out as `0`. 2.0 writes the
  digits.
- **`getLeft()` of an empty `Deque`** ends the program (run). The library on the disks has this mistake, and
  the source beside it does not: see [the class libraries](../bc20/rtl/README.md#the-libraries-of-borland-c-30).

Only read in the code:

- `bioskey(1)`: Ctrl-Break leaves a key of 0, which should be given as -1. The test for it leaves out function 1,
  the one that needs it, so the key looks like no key.
- `_dos_allocmem` and `_dos_setblock` store the offset of the caller's variable in it, not DOS's result, in the models with far data.
- `searchpath`'s core tests `file != NULL || *file` where it wants `&&`.
- `_hqsort` works out its offsets in 16 bits, so it does not sort an array of more than 64 KB.
- `delete` for an array of objects with far pointers reads one byte of an offset that has two, if the array was moved
  up to keep an object from going over the end of a segment.
- Windows only: `_GETMEM` can free the wrong global block when Windows gives it one that does not start at offset 0.
  A block that cannot be locked is never freed. `_fcalloc` without memory clears memory at address 0.
- EasyWin asks for the state of the wrong key, `GetKeyState(VK_CONTROL < 0)`, so the keys that scroll with Ctrl do not
  work. A line that is longer than the program's buffer is given to it without its end.

In `BC30RTL.DLL`, the run-time library that several Windows programs share (only read in the code):

- The eleventh program to use the DLL at once takes the data of the first. The table of programs has room for ten and is made larger
  for the next, but the entry that it then gives out is the first one. The first program gets new data the next
  time it calls the library: its streams, its `errno` and what `strtok` remembers are as at the start.
- The data of a program that has ended stay in memory, and so does its entry. The function that removes an entry
  is there, and nothing calls it. The functions that free a table or a block test the result of `LocalUnlock` and
  `GlobalUnlock` the wrong way round, so they would free nothing.
- `clock()` counts from a wrong time, because the two halves of the start time are stored the wrong way round.
- A handler called by `raise()` gets a byte of the program's own data as its second argument. The library
  goes over to the program's data segment before it reads the code from its own.
- `utime()` sets the seconds to half of what they should be. The ordinary library has this right.

In `CPP.EXE`, and so probably in the compiler, which is made from the same sources (run with Borland's programs, 2.0's too):

| | 2.0 | 3.0 |
|---|---|---|
| `#if !0x10000` | false, as it should be | true: only the low 16 bits are tested |
| `-A`, `#define U http://x/y`, then `U` | `http://x/y` | `http:/x/y` |
| `#define OBJ a\xb`, then `OBJ` | `axb`, and an error | `axb`, and no error |
| `'\1a'`, which is two characters | too long | "must be one or two characters long" |
| a macro defined again with other names for its parameters | no warning | no warning |

Only read in the code of `CPP.EXE`; most of it matters only in the compiler:

- The handlers of Ctrl-C and of device errors are put back with the wrong offset: the old one is loaded, and the new one over it.
- The names of a macro's parameters are kept only in half, because words and bytes are mixed up.
- The table that says whether an operator groups from the left has no entry for `.*` and `->*`, which read the next table.
- A number added to a `void _seg *` gives a pointer whose type was never set. The address of an array is taken as if the array always had a name.
- The difference of two constant huge pointers keeps 16 bits. A `switch` over the kinds of numbers in an assignment leaves out `long double`.
- Two pointers to members are compared with one flag against itself, so they can pass as the same type.
- `long float` is accepted.

## The built-in assembler of `BCC`

Since 3.0 `BCC` translates `asm` by itself. These were run with the original `BCC.EXE`:

| Source | What `BCC` 3.0 does |
|---|---|
| `asm dd 70000` | writes 4464: a carry is lost |
| `asm call near ptr g`, `g` a far function in the same file | the linker is asked for the segment of `g` instead of the distance to it |
| `asm fldln2` | "286/287 instructions not enabled" without `-2`, but the 8087 has this instruction |
| `char buf[94]; asm fsave buf` | "Invalid combination of opcode and operands": only four bits of the size 94 arrive |
| `asm mov ax, [bx]-[si]` | taken as `[bx+si]`, without an error |
| `asm mov ax, ss:es:[bx]` | taken as `ss:[bx]`, without an error |
| `asm ret` in a far function | a near `ret`; `retf` has to be written |

## Wrong code from the optimizer of `BCC`

The optimizations of a whole function are new in 3.0. One program with these functions was compiled by the original `BCC.EXE` with `-ml -O2`
and with `-ml -Od`, and run. The last column says what goes wrong in the source.

| Function | `-Od`, right | `-O2` | Cause |
|---|---|---|---|
| `long lost(long x) { long q; long *p = &q; q = x; return *p + 1; }`, called with 41 | 42 | 33556314 (whatever is on the stack) | `LIVEVARS.C`: a `long` read through a pointer does not count as a read, so `q = x` is dropped |
| `int f(int *q) { int x = *q, *p = &x, a; a = *p + 3; x = *q * 7; return a + (*p + 3); }` with `*q` = 5 | 46 | 16 | `SUBEXPR.C`: a store to a local variable does not forget what was read through a pointer |
| `for (i = n; i <= 9; i++) wa[i] = 0;` with `n` = 5 | clears 5 to 9 | clears 5 to 10 | `FLOWLOOP.C`: one too many when the start is a variable |
| `for (i = 0; i <= n; i++) ca[i] = 0; return i;` with `n` = 9 | 10 | 9 | `FLOWLOOP.C`: the counter gets the limit |
| `for (i = 0; i < 10; i++) ca[i] = -2;` with `char ca[]` | ten times -2 | -2 -1 -2 -1 ... | `FLOWLOOP.C`: filled with words of FFFEh |
| `for (i = 0; i < 10; i++) *(int *)(p + i) = 0x1234;` with `char *p` | words that overlap, 11 bytes | ten words side by side, 20 bytes | `FLOWLOOP.C`: the step of the address is not compared with the size |
| `for (i = 0; i < 10; i++) (a + i)[i] = 1;` | every second element | nothing in the array is set | `FLOWLOOP.C`: the counter is in the address, too |
| `for (i = 9; i > 0; i--) s += a[10 - i];` with `a[n]` = n | 45 | 12864 (memory before the array) | `LOOPVARS.C`: the new variable goes down, not up |

## Put right since 2.0

These were run with both libraries:

| | 2.0 | 3.0 |
|---|---|---|
| `mktime` for 29 February | never returns | right |
| `printf("%05d", -42)` | `-00042` | `-0042` |
| `fputs("")` | -1, as after an error | 0 |
| `strxfrm` | no 0 at the end | right |
| `unixtodos` for 1 January 1993 | month 16 of 1992 | right |
| `ios::bitalloc()` | always 0 | a new bit each time |
| `new Four[16385]`, 4 bytes each, in the large model | a block for one object, 16,385 constructors run | NULL |

## Still wrong

These gave the same wrong result with both libraries: `ldiv` with a negative divisor, `%U` and `%W` of `strftime` in a
year that starts on a Sunday, `%p` of `scanf`, which takes text that is no number, and `%*n`, `realloc` for 65,534
bytes and `farcalloc` for more than 4 GB (each gives a block), `sinh(-705)`, which is positive, `ldexp(1, -1070)`, which
gives 0, and 70000 read from a stream into an `int`, which gives 4464 without an error.

`new Four[16385]` is put right only for far pointers: in the small model it still gives a block for one object and runs
16,385 constructors.
