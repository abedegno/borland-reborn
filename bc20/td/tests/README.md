# bc20/td/tests: TD.EXE and TPROF.EXE, run without a person

These tests start Turbo Debugger 2.51 and Turbo Profiler 1.11 in FreeDOS in QEMU, without a window, press keys and look at the
screen. They show bugs that the sources describe, in Borland's files or in those built from source. A test is good when the bug is
there: both files have to behave alike.

    python3 run.py                  Borland's programs, from toolchains/BC20/IDE
    python3 run.py --built          those that `make build` left here and in ../../tprof
    python3 run.py compare ../build/tests/original ../build/tests/built

The first two say `ok` or `FAILED` for each thing that a screen has to show, and keep the screens (`.txt`) and their colours (`.att`)
in `../build/tests/original` and `../build/tests/built`. The third compares the texts of two such directories without times, dates and
what follows from them, such as the order of a list that is sorted by time.
`--td FILE`, `--tprof FILE` and `--out DIR` take other programs, a changed one for example; names behind the options run only these
tests, and `--list` shows them. `run.py` describes the other options at its top.

What has to be installed is what `../../tools/qemudos.py` needs: QEMU (`qemu-system-i386` on the PATH, or `EXHUME_QEMU`), mtools, and
the FreeDOS boot floppy of `scripts/setup-toolchains.py --freedos`; and Borland C++ 2.0 in `toolchains/`
([../../../docs/SETUP.md](../../../docs/SETUP.md)). Nothing runs in parallel, because a second machine takes time from the first.

| | |
|---|---|
| [run.py](run.py) | runs the tests and compares screens |
| [profiler.py](profiler.py), [debugger.py](debugger.py) | the tests; the first line of each names the source and the function |
| [lab.py](lab.py) | what they share: menus, a profile run, Evaluate, printing to a file |
| [rundos.py](rundos.py) | the machine: keys, screen, memory, files. It can be used for any DOS program with a full screen |
| [mk.py](mk.py) | compiles the test programs with Borland C++ 2.0 and `-v` |
| [programs/](programs/) | the test programs |

To look at one screen of a program, for example of a TD.EXE that was just built:

    python3 rundos.py -w 'Module: BUG' -k 'alt-v c' ../build/program/out/TD.EXE ../build/tests/programs/BUG.EXE programs/BUG.C -- 'TD BUG'

After each key `rundos.py` waits until the program has taken it. On a very busy computer one still gets lost now and then. A test that
failed is therefore done again, up to three times, and the last lines say which tests needed it. `--once` leaves that out. A test that
fails each time is a real difference, or a computer with too much to do.

A new test is a function with `@test('PROGRAM')`. Three things to know:

- A key that comes while the program loads or draws can get lost. `quiet()` waits until the screen stands still, and `type()` of a Lab
  looks whether the whole line is there before it presses Enter.
- In active mode the profiler stops the program at each line with an area. A `while` that takes one line hits that stop in every
  round, and nearly all its time is then the profiler's own, which is left out. `TEST.C` waits in a loop inside one line.
- With many windows open TPROF has "Not enough memory for selected operation". `alt-f3` closes one.
