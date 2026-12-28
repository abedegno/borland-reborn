"""The start-up module of the Turbo Debugger 2.5 utilities (TDSTRIP, TDRF and TDCONVRT have the same one).

It is an older relative of the C0M.OBJ that came with Turbo C++ 1.01. source() makes its text from the
C0.ASM in toolchains/TC101/STARTUP by the replacements in EDITS, so that Borland's file is not copied
here. What it does that Turbo C++ 1.01's does not:

- A switch -mN or /mN among those the command line starts with sets _heaplen to N KB. Less than 7 makes
  7; 0 and more than 18 change nothing. The programs' own options do not know the switch.
- It calls __setupio itself; in Turbo C++ 1.01 the start-up table does that.
- When the byte at DS:98h is not 0, it calls interrupt 0FFh with bx = 10h just before the program ends.
  No code in these programs sets the byte; what answered the interrupt is not known.
- After _abort there is a handler for a software interrupt with a function number behind it, with a
  table of 128 routines of which none is filled in. Nothing refers to it.
- StartExit goes through a table by priority: upwards at the start, and downwards at the end after two
  bytes of it have been changed. Here they are changed after main() has returned, in Turbo C++ 1.01
  before it is called. bug: so after an exit() inside main() the exit routines run in the wrong order.

Assemble it with ASSEMBLE below. TASM's single pass leaves a NOP where a constant is defined further
down, and keeps the far calls that TASM would make near ones."""
import os, sys

ASSEMBLE = 'TASM /D__MEDIUM__ /MX /T C0,C0M'

HEAP_SWITCH = '''
;       Look for -mN or /mN among the switches the command line starts with:
;       the near heap's size in KB
;
                mov     es, _psp@
                mov     si, PSPCmd
                lods    byte ptr es:[si]
                cbw
                mov     cx, ax          ; CX = length of the command line
@@NextSwitch:
                jcxz    @@SwitchesDone
                dec     cx
                lods    byte ptr es:[si]
                cmp     al, ' '
                je      @@NextSwitch
                cmp     al, '-'
                je      @@Letter
                cmp     al, '/'
                jne     @@SwitchesDone
@@Letter:
                jcxz    @@SwitchesDone
                lods    byte ptr es:[si]
                dec     cx
                cmp     al, 'm'
                je      @@HeapSize
@@SkipSwitch:
                jcxz    @@SwitchesDone
                lods    byte ptr es:[si]
                dec     cx
                cmp     al, ' '
                je      @@NextSwitch
                jmp     short @@SkipSwitch

@@HeapSize:
                xor     bx, bx
@@Digit:                                ; does not count CX down: the CR at the end stops it
                lods    byte ptr es:[si]
                sub     al, '0'
                cmp     al, 0
                jl      @@SizeRead
                cmp     al, 9
                jg      @@SizeRead
                cbw
                shl     bx, 1
                jc      @@TooLarge
                mov     dx, bx
                shl     bx, 1
                jc      @@TooLarge
                shl     bx, 1
                jc      @@TooLarge
                add     bx, dx
                jc      @@TooLarge
                add     bx, ax
                jc      @@TooLarge
                jmp     short @@Digit

InitFailed      label   near
                jmp     near ptr _abort

@@TooLarge:
                mov     bx, 0
@@SizeRead:
                cmp     bx, MAXHEAP
                ja      @@TooLarge
                cmp     bx, 0
                je      @@SetHeap
                cmp     bx, MINHEAP
                jae     @@SetHeap
                mov     bx, MINHEAP
@@SetHeap:
                mov     cl, 10
                shl     bx, cl
                cmp     bx, 0
                je      @@SwitchesDone  ; no size, 0 or too large
                mov     __heaplen, bx
@@SwitchesDone:
'''

SERVICE = '''
;       The handler of an interrupt that is followed by a service number:
;               int     n
;               db      number
;       It goes on in the near routine ServiceTable holds for the number, with BX, the flags and
;       the stack as at the interrupt but for the address to return to, which is the one after
;       the number, for a far return.
Service         PROC    FAR
                sti
                push    bx
                push    bp
                mov     bp, sp
                push    es
                mov     bx, [bp+4]              ; turn BX, IP, CS and the flags round into
                xchg    bx, [bp+6]              ; the flags, the routine, IP and CS
                xchg    bx, [bp+8]
                xchg    bx, [bp+2]
                mov     [bp+4], bx              ; BX, until the routine takes its place
                les     bx, [bp+6]
                inc     word ptr [bp+6]         ; past the number
                mov     bl, es:[bx]
                mov     bh, 0
                shl     bx, 1
                neg     bx                      ; the table goes down
                mov     bx, cs:ServiceTable[bx]
                xchg    bx, [bp+4]
                pop     es
                pop     bp
                popf
                retn
Service         ENDP
                dw      (SERVICES-1) dup (9090h)        ; nothing filled in
ServiceTable    dw      9090h                           ; number 0
'''

EDITS = [
    # the banner, and the null-pointer check's sum of its bytes
    ("'Turbo C++ - Copyright 1990 Borland Intl.'", "'Turbo C - Copyright 1989 Borland Intl.'"),
    ('00CA5h', '00C57h'),
    ('; minimal stack size in words\nENDIF\n;\n',
     '''; minimal stack size in words
ENDIF

MINHEAP         equ     7       ; the least and the most KB for -m
MAXHEAP         equ     18
SERVICES        equ     128     ; entries of ServiceTable
;
'''),
    ('                mov     _envSize@, bx   ; Save Environment Variables Nb.\n',
     '                mov     _envSize@, bx   ; Save Environment Variables Nb.\n' + HEAP_SWITCH),
    # initialization errors go to _abort from above
    ('''InitFailed      label   near
                jmp     near ptr _abort

;       Return to DOS''', ';       Return to DOS'),
    ('\n\t\txor\tbp,bp\t\t\t; set BP to 0 for overlay mgr\n', '\n                call    __setupio       ; the standard streams\n'),
    # the patches of the table's scan come after main
    ('''                mov     byte ptr cs:JA_JB,72h
                mov     byte ptr cs:StartExit+1,0
''', ''),
    ('                call    _main\n', '''                call    _main

                mov     byte ptr cs:JA_JB,72h
                mov     byte ptr cs:StartExit+1,0
'''),
    ('ExitToDOS       label   near\n                mov     bp,sp\n',
     '''ExitToDOS       label   near
                mov     bp,sp
                cmp     exitNotice, 0
                je      @@Leave
                mov     bx, 10h
                int     0FFh
@@Leave:
'''),
    ('                call    DIST ptr __restorezero\t; restore captured INT vectors\n',
     '                NOSMART\n                call    DIST ptr __restorezero\t; restore captured INT vectors\n                SMART\n'),
    ('                call    __exit           ; _exit(3);\n\t\tENDP\n',
     '                NOSMART\n                call    __exit           ; _exit(3);\n                SMART\n\t\tENDP\n' + SERVICE),
    ('\n\t\tpublic __MMODEL\n__MMODEL\tdw\tMMODEL\n', '\n'),
    ('_StartTime,     <dw   0,0>,             __CDECL__\n',
     '''_StartTime,     <dw   0,0>,             __CDECL__
                dw      0               ; not used
exitNotice      db      0               ; not 0: interrupt 0FFh before the end
'''),
    ('PubSym@         __brklvl,       <dw   DGROUP:edata@>,   __CDECL__\n',
     '''PubSym@         __brklvl,       <dw   DGROUP:edata@>,   __CDECL__
                dw      DGROUP:edata@   ; not used
'''),
]


def source(tc):
    """the text of C0.ASM, as bytes; tc: the toolchains folder"""
    s = open(os.path.join(tc, 'TC101', 'STARTUP', 'C0.ASM'), encoding='latin1', newline='').read().replace('\r\n', '\n')
    for old, new in EDITS:
        if s.count(old) != 1:
            sys.exit('toolchains/TC101/STARTUP/C0.ASM is not the expected file: %r' % old[:60])
        s = s.replace(old, new)
    return s.replace('\n', '\r\n').encode('latin1')
