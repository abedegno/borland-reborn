"""The start-up module, as changes to Turbo C++ 1.00's STARTUP/C0.ASM: the older banner, the call of
__setupio that TDSTRIP's start-up module has too, and two jumps that TASM did not shorten."""
import os, sys

ASSEMBLE = 'TASM /D__LARGE__ /M /MX /T C0,C0L'

EDITS = [
    # the banner, and the null-pointer check's sum of its bytes (no check in the large model)
    ("'Turbo C++ - Copyright 1990 Borland Intl.'", "'Turbo C - Copyright 1990 Borland Intl.'"),
    ('00CA5h', '00C4Fh'),
    ('\n\t\txor\tbp,bp\t\t\t; set BP to 0 for overlay mgr\n',
     '\n\t\txor\tbp,bp\t\t\t; set BP to 0 for overlay mgr\n                call    __setupio       ; the standard streams\n'),
    ('                call    DIST ptr __restorezero\t; restore captured INT vectors\n',
     '                NOSMART\n                call    DIST ptr __restorezero\t; restore captured INT vectors\n                SMART\n'),
    ('                call    __exit           ; _exit(3);\n\t\tENDP\n',
     '                NOSMART\n                call    __exit           ; _exit(3);\n                SMART\n\t\tENDP\n'),
]


def source(tc):
    """the text of C0.ASM, as bytes; tc: the toolchains folder"""
    s = open(os.path.join(tc, 'TC100', 'STARTUP', 'C0.ASM'), encoding='latin1', newline='').read().replace('\r\n', '\n')
    for old, new in EDITS:
        if s.count(old) != 1:
            sys.exit('toolchains/TC100/STARTUP/C0.ASM is not the expected file: %r' % old[:60])
        s = s.replace(old, new)
    return s.replace('\n', '\r\n').encode('latin1')
