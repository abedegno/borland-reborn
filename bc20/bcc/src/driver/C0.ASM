; /* target: CODE_0_C0 */
; /* opts: /ml */
;
; CODE_0:0000..02C9, hand-written assembly: BCC's start-up code (C0).
;   0000  BCC_START: the program entry (declared by the link, CB000).  Fills the DGROUP start-up words
;         (+04h..+1Dh) from the PSP and stack, probes a DOS extender
;         (int 21h AX=E800h/E802h), copies the command tail onto the stack
;         and splits it into argv, adds the program path (DOS 3+), moves
;         SS to DGROUP, clears the BSS and stack, and calls the main
;         driver (COMPILER_MAIN_ENTRY).
;   0146  C0_TERMINATE (terminate): int 21h AH=4Ch with the status at [bp+4].
;   014F  C0_INT_DISPATCH_HANDLER: an INT handler dispatching through HANDLER_TABLE
;         by the byte after the caller's INT instruction.
;   0180  HANDLER_TABLE (128 words, 9090h until filled).
;   0280  retf / int 40h / retf stubs (0000:0280 is the overlay manager's default
;         OVR_HEAP_HOOK, see overlay/OVRMGR.ASM).
;   0284  OVERLAY_ERROR: "Runtime overlay error"
;   029B  _abort: report through the status hook, print the message on
;         stderr and exit with status 4.
; BSS_START, BSS_CLEAR_END and STACK_BOTTOM (DGROUP 5C96h, 8C4Eh and 8C50h in the
; original link) are the start and end of the area cleared at start-up and the bottom of
; the stack; src/data/DGROUP.ASM defines them.
;
; This is not Borland's C0.ASM (BC++ 2.0's STARTUP\C0.ASM, STARTX): it has no
; SaveVectors, no environment count, no _setargv and no exit-procedure table.  Of
; Borland's names only _abort applies; the local labels are (inferred).  The command
; line splitter is the one in ../../../cpp/src/driver/C0.ASM, by the same author.
;
; The start-up words are written as numbers (es:[16h]) in the code, as names below.
; They are plain EQUs with the offsets of DGROUP.ASM's names (DATA.H), so they assemble
; exactly as the numbers did; 0Ch and 10h have no name there.
HEAP_START_SEG	equ	0004h	; word: the first paragraph of the far heap
HEAP_END_SEG	equ	0008h	; word: the paragraph past it (DOS only)
_PSP		equ	0012h	; word: the PSP's segment
ENVIRONMENT_SEG	equ	0014h	; word: the environment's segment
PROGRAM_PSP	equ	0016h	; word: the PSP's segment (also tested for 7, below)
DOS_HOST_MODE	equ	001Ah	; byte: 8 when running under the DOS extender
EXTENDER_HEAP_TOP equ	001Bh	; word: the extender's answer to E802h
EXTENDER_BASE	equ	001Dh	; word: the paragraph past the start-up stack
; the PSP
PSP_MEMORY_TOP	equ	0002h	; word: the paragraph past the program's memory
PSP_ENVIRONMENT	equ	002Ch	; word: the environment's segment
PSP_TAIL_LENGTH	equ	0080h	; byte: the command tail's length
PSP_TAIL	equ	0081h	; the command tail
DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
		extrn	HEAP_STATUS:word,HEAP_HOOK_CALLSITE:dword
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends
		extrn	COMPILER_MAIN_ENTRY:far
		extrn	BSS_START:byte,BSS_CLEAR_END:byte,STACK_BOTTOM:byte
		.186
		locals
CODE0		segment byte public 'CODE'
		assume	cs:CODE0
		public	BCC_START
		public	C0_TERMINATE
		public	C0_INT_DISPATCH_HANDLER
		public	_abort

; ---------------------------------------------------------------------------
; 0000 BCC_START: the program entry, DS = ES = the PSP.  Under the DOS extender (the
; PSP is selector 7) takes the far heap from the extender: the largest block
; (E800h, asked twice for FFFFFFFFh bytes) and its top (E802h), and sets
; DOS_HOST_MODE to 8; under DOS the heap is the memory from the paragraph past the
; start-up stack to the PSP's top of memory.  Keeps the PSP and environment
; segments.  Copies the command tail onto the stack and splits it at blanks and tabs
; into far argv pointers, built backwards, with a far 0 at the end; argv[0] is the
; program's path from after the environment under DOS 3 or later, else the tail
; itself.  Clears the BSS (BSS_START..BSS_CLEAR_END), moves SS:SP into DGROUP
; (under the extender the old stack is taken to start at STACK_BOTTOM), clears the
; stack below SP down to STACK_BOTTOM and calls COMPILER_MAIN_ENTRY(argc, argv),
; cdecl, with BP = 0.  Its result falls into C0_TERMINATE as the exit status.
ifdef IDE
BCC_START:
		jmp	short @@start
		db	0,0,0,0,1,0,2		; seven bytes that only the IDE has
@@start:
else
BCC_START:
endif
		mov	dx,DGROUP		; 0000
		mov	es, dx		; 0003
		mov	di, sp		; 0005
		mov	word ptr es:[PROGRAM_PSP], ds		; 0007
		mov	bx, ss		; 000C: BX = the paragraph past the start-up stack
		mov	ax, di		; 000E
		add	ax, 0Fh		; 0010
		shr	ax, 1		; 0013
		shr	ax, 1		; 0015
		shr	ax, 1		; 0017
		shr	ax, 1		; 0019
		add	bx, ax		; 001B
		cmp	word ptr es:[PROGRAM_PSP], 7		; 001D: selector 7: the DOS extender
		jne	@@dos_memory		; 0023
		push	dx		; 0025
		mov	ax, 0E800h		; 0026: the largest block (asked twice)
		mov	cx, 0FFFFh		; 0029
		mov	dx, cx		; 002C
		int	21h		; 002E
		mov	ax, 0E800h		; 0030
		int	21h		; 0033
		mov	word ptr es:[HEAP_START_SEG], ax		; 0035
		mov	word ptr es:[0Ch], ax		; 0039: unnamed in DGROUP.ASM
		mov	byte ptr es:[DOS_HOST_MODE], 8		; 003D
		mov	ax, 0E802h		; 0043: the top of the heap
		mov	cx, 0FFFFh		; 0046
		mov	dx, cx		; 0049
		int	21h		; 004B
		mov	ax, 0E802h		; 004D
		int	21h		; 0050
		mov	word ptr es:[EXTENDER_HEAP_TOP], ax		; 0052
		mov	word ptr es:[EXTENDER_BASE], bx		; 0056
		pop	dx		; 005B
		jmp	short @@save_psp		; 005C
@@dos_memory:
		mov	word ptr es:[HEAP_START_SEG], bx		; 005E
		mov	word ptr es:[0Ch], bx		; 0063
		mov	ax, bx		; 0068
		mov	cx, word ptr ds:[PSP_MEMORY_TOP]		; 006A
		mov	word ptr es:[HEAP_END_SEG], cx		; 006E
		mov	word ptr es:[10h], cx		; 0073: unnamed in DGROUP.ASM
		sub	cx, ax		; 0078
@@save_psp:
		mov	word ptr es:[_PSP], ds		; 007A
		mov	cx, word ptr ds:[PSP_ENVIRONMENT]		; 007F
		mov	word ptr es:[ENVIRONMENT_SEG], cx		; 0083
		mov	ch, 0		; 0088
		mov	si, PSP_TAIL		; 008A
		mov	cl, byte ptr ds:[PSP_TAIL_LENGTH]		; 008D
		mov	ax, cx		; 0091
		sub	di, cx		; 0093: room for the tail below SP, word aligned
		dec	di		; 0095
		and	di, 0FFFEh		; 0096
		mov	sp, di		; 0099
		push	ss		; 009B
		pop	es		; 009C
		cld		; 009D
		rep movsb		; 009E
		mov	bp, di		; 00A0: BP = the end of the copy
		mov	ds, dx		; 00A2
		mov	es, dx		; 00A4
		push	ax		; 00A6
		xor	ax, ax		; 00A7
		mov	cx, offset DGROUP:BSS_CLEAR_END		; 00A9
		mov	di, offset DGROUP:BSS_START		; 00AC
		sub	cx, di		; 00AF
		rep stosb		; 00B1
		pop	cx		; 00B3
		mov	bx, 1		; 00B4: argc: argv[0] counts
		push	ax		; 00B7: argv[argc] = far 0
		push	ax		; 00B8
		mov	byte ptr [bp], al		; 00B9: end the last argument
		jcxz	@@tail_done		; 00BC
@@scan_back:
		dec	bp		; 00BE
		cmp	byte ptr [bp], ' '		; 00BF
		je	@@blank		; 00C3
		cmp	byte ptr [bp], 9		; 00C5: tab
		je	@@blank		; 00C9
		mov	ah, 1		; 00CB: AH = 1: inside an argument
		jmp	short @@next_char		; 00CD
@@blank:
		or	ah, ah		; 00CF
		mov	byte ptr [bp], al		; 00D1: end the argument before this blank
		je	@@next_char		; 00D4
		inc	bp		; 00D6: push the argument that starts after it
		push	ss		; 00D7
		push	bp		; 00D8
		dec	bp		; 00D9
		inc	bx		; 00DA
		xor	ax, ax		; 00DB
@@next_char:
		loop	@@scan_back		; 00DD
@@tail_done:
		or	ah, ah		; 00DF
		je	@@push_argv0		; 00E1
		inc	bx		; 00E3: the first argument
		push	ss		; 00E4
		push	bp		; 00E5
@@push_argv0:
		push	ss		; 00E6: argv[0] = the tail, unless DOS 3+ gives the path
		push	bp		; 00E7
		push	bx		; 00E8
		mov	ah, 30h		; 00E9
		int	21h		; 00EB
		pop	bx		; 00ED
		cmp	al, 3		; 00EE
		jb	@@push_argv		; 00F0
		pop	ax		; 00F2: drop the tail as argv[0]
		pop	ax		; 00F3
		mov	es, word ptr ds:[ENVIRONMENT_SEG]		; 00F4
		xor	ax, ax		; 00F8
		mov	di, ax		; 00FA
		mov	cx, ax		; 00FC
		dec	cx		; 00FE
@@skip_variable:
		repne scasb		; 00FF
		inc	di		; 0101
		cmp	byte ptr es:[di-1], al		; 0102
		jne	@@skip_variable		; 0106
		inc	di		; 0108: skip the string count
		inc	di		; 0109
		push	es		; 010A: argv[0] = the program's path
		push	di		; 010B
@@push_argv:
		mov	ax, sp		; 010C: argv
		push	ss		; 010E
		push	ax		; 010F
		push	bx		; 0110: argc
		cmp	byte ptr ds:[DOS_HOST_MODE], 8		; 0111
		jne	@@stack_in_dos		; 0116
		mov	ax, offset DGROUP:STACK_BOTTOM		; 0118: the old stack starts at STACK_BOTTOM (inferred)
		jmp	short @@move_stack		; 011B
@@stack_in_dos:
		mov	ax, ss		; 011D: SS:SP as an offset in DGROUP
		mov	bx, ds		; 011F
		sub	ax, bx		; 0121
		mov	cl, 4		; 0123
		shl	ax, cl		; 0125
@@move_stack:
		mov	bx, ds		; 0127
		cli		; 0129
		mov	ss, bx		; 012A
		add	sp, ax		; 012C
		sti		; 012E
ifndef IDE			; the IDE leaves its stack as it is
		xor	ax, ax		; 012F
		mov	es, bx		; 0131
		mov	cx, sp		; 0133: clear the stack below SP
		mov	di, offset DGROUP:STACK_BOTTOM		; 0135
		sub	cx, di		; 0138
		rep stosb		; 013A
endif
		xor	bp, bp		; 013C
		call	far ptr COMPILER_MAIN_ENTRY		; 013E
		push	ax		; 0143: status, for C0_TERMINATE
		push	ax		; 0144
		push	ax		; 0145

; ---------------------------------------------------------------------------
; 0146 C0_TERMINATE(status): far pascal (pascal EXIT; also the fall-through from
; BCC_START with the status pushed three times).  Ends the program with DOS function
; 4Ch and the status's low byte.  Does not return.
C0_TERMINATE:
		mov	bp, sp		; 0146
		mov	al, byte ptr [bp+4]		; 0148
		mov	ah, 4Ch		; 014B
		int	21h		; 014D

; ---------------------------------------------------------------------------
; 014F C0_INT_DISPATCH_HANDLER: an interrupt handler.  The INT instruction is
; followed by a byte n; the handler skips it in the return address and goes on, as
; if called far from after that byte, to the near routine in HANDLER_TABLE at
; 027Eh-2n (n = 0 is the last word, n = 127 the first).  The interrupt frame is
; reordered so that flags are restored by popf and BX keeps its value.
C0_INT_DISPATCH_HANDLER:
		sti		; 014F
		push	bx		; 0150
		push	bp		; 0151
		mov	bp, sp		; 0152
		push	es		; 0154
		mov	bx, word ptr [bp+4]		; 0155: IP
		xchg	word ptr [bp+6], bx		; 0158: reorder to: flags, BX, IP, CS
		xchg	word ptr [bp+8], bx		; 015B
		xchg	word ptr [bp+2], bx		; 015E
		mov	word ptr [bp+4], bx		; 0161
		les	bx, dword ptr [bp+6]		; 0164: the caller's CS:IP, at the byte
		inc	word ptr [bp+6]		; 0167: return past it
		mov	bl, byte ptr es:[bx]		; 016A
		mov	bh, 0		; 016D
		shl	bx, 1		; 016F
		neg	bx		; 0171
		mov	bx, word ptr cs:[bx+offset HANDLER_TABLE+0FEh]		; 0173: the routine for the byte
		xchg	word ptr [bp+4], bx		; 0178: it is the near return address
		pop	es		; 017B
		pop	bp		; 017C
		popf		; 017D
		ret		; 017E
		db	90h			; 017F
HANDLER_TABLE	label	word		; 0180: 128 words filled at run time; the handler at
					; 014F indexes them down from 027Eh
		dw	9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h
		dw	9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h
		dw	9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h
		dw	9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h
		dw	9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h
		dw	9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h
		dw	9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h
		dw	9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h
ifdef IDE
CODE0		ends
; The rest is behind the run-time library's long arithmetic in the IDE, at 0000:03E9.
CODE1		segment byte public 'CODE'
		assume	cs:CODE1
endif
		retf		; 0280: OVR_HEAP_HOOK's default
		int	40h		; 0281
		retf		; 0283
OVERLAY_ERROR	db	'Runtime overlay error',13,10	; 0284

; ---------------------------------------------------------------------------
; 029B _abort: reached by jmp far, AX = the error code (the overlay manager's 0F00xh).  Puts the
; code in HEAP_STATUS, tells the heap's hook (HEAP_HOOK_CALLSITE(2, code), pascal),
; writes "Runtime overlay error" on stderr and exits with status 4 through
; C0_TERMINATE.  Borland's _abort writes "Abnormal program termination" and exits
; with 3.
_abort:
		mov	bx,DGROUP		; 029B
		mov	ds, bx		; 029E
		mov	word ptr ds:HEAP_STATUS, ax		; 02A0
		mov	bx, 2		; 02A3
		push	bx		; 02A6
		push	ax		; 02A7
		call	dword ptr ds:HEAP_HOOK_CALLSITE		; 02A8: HEAP_HOOK_CALLSITE(2, code)
		mov	cx, 17h		; 02AC
		mov	dx, offset OVERLAY_ERROR		; 02AF
		push	cs		; 02B2
		pop	ds		; 02B3
		mov	ah, 40h		; 02B4: write to stderr
		mov	bx, 2		; 02B6
		int	21h		; 02B9
		mov	ax, 4		; 02BB
		push	ax		; 02BE
		mov	ax,DGROUP		; 02BF
		mov	ds, ax		; 02C2
		nosmart
		call	far ptr C0_TERMINATE
		smart		; 02C4

ifdef IDE
CODE1		ends
else
CODE0		ends
endif
		ends
		end
