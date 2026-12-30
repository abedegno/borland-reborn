; /* target: CODE_0_C0 */
; /* opts: /ml */
;
; Hand-written assembly: BCC's start-up code (C0).
;   BCC_START: the program entry.  Fills the DGROUP start-up words
;         (+04h..+1Dh) from the PSP and stack, probes a DOS extender
;         (int 21h AX=E800h/E802h), copies the command tail onto the stack
;         and splits it into argv, adds the program path (DOS 3+), moves
;         SS to DGROUP, clears the BSS and stack, and calls the main
;         driver (COMPILER_MAIN_ENTRY).
;   C0_TERMINATE (terminate): int 21h AH=4Ch with the status at [bp+4].
;   C0_INT_DISPATCH_HANDLER: an INT handler dispatching through HANDLER_TABLE
;         by the byte after the caller's INT instruction.
;   HANDLER_TABLE (128 words, 9090h until filled).
;   retf / int 40h / retf stubs (the first is the overlay manager's default
;         OVR_HEAP_HOOK, see overlay/OVRMGR.ASM).
;   OVERLAY_ERROR: "Runtime overlay error"
;   _abort: report through the status hook, print the message on
;         stderr and exit with status 4.
; BSS_START, BSS_CLEAR_END and STACK_BOTTOM are the start and end of the area cleared
; at start-up and the bottom of the stack; src/data/DGROUP.ASM defines them.
;
; This is not Borland's C0.ASM (BC++ 2.0's STARTUP\C0.ASM, STARTX): it has no
; SaveVectors, no environment count, no _setargv and no exit-procedure table.  Of
; Borland's names only _abort applies; the local labels are (inferred).  The command
; line splitter is the one in ../../../cpp/src/driver/C0.ASM, by the same author.
;
; Turbo C++ 1.01 has two start-up codes from this file: TCC.EXE's is the preprocessor's (TCC101
; below), TC.EXE's is the one for 2.0 without the call E802h.
ifdef IDE
ifndef TC101
BC20IDE		equ	1
endif
else
ifdef TC101
TCC101		equ	1
endif
endif

; The start-up words are written as numbers (es:[16h]) in the code, as names below.
; They are plain EQUs with the offsets of DGROUP.ASM's names (DATA.H), so they assemble
; exactly as the numbers did; 0Ch and 10h have no name there.
ifdef TCC101
HEAP_END_SEG	equ	000Eh	; word: the paragraph past the far heap; its start is linked in
else
HEAP_START_SEG	equ	0004h	; word: the first paragraph of the far heap
HEAP_END_SEG	equ	0008h	; word: the paragraph past it (DOS only)
endif
_PSP		equ	0012h	; word: the PSP's segment
ifdef TCC101
HEAP_MIDDLE_SEG	equ	0016h	; word: halfway up the far heap
PROGRAM_PSP	equ	001Ch
ENVIRONMENT_SEG	equ	001Eh
else
ENVIRONMENT_SEG	equ	0014h	; word: the environment's segment
PROGRAM_PSP	equ	0016h	; word: the PSP's segment (also tested for 7, below)
endif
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
ifdef TCC101
		extrn	SAVED_INT18_VECTOR:dword
endif
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends
		extrn	COMPILER_MAIN_ENTRY:far
		extrn	BSS_START:byte,BSS_CLEAR_END:byte,STACK_BOTTOM:byte
		.186
		locals
ifdef TCC101
; 1.01 has the rest (from OVR_HEAP_HOOK's default on) as a module of its own, linked after the heap:
; this file is assembled twice for it, the second time with OVERLAY_ABORT defined.
ifdef OVERLAY_ABORT
PART_1		=	0
PART_2		=	1
else
PART_1		=	1
PART_2		=	0
endif
else
PART_1		=	1
PART_2		=	1
endif
CODE0		segment byte public 'CODE'
		assume	cs:CODE0
if PART_1
		public	BCC_START
		public	C0_TERMINATE
		public	C0_INT_DISPATCH_HANDLER
endif
if PART_2
		public	_abort
endif
if PART_1

; ---------------------------------------------------------------------------
; BCC_START: the program entry, DS = ES = the PSP.  Under the DOS extender (the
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
ifdef TCC101
; ---------------------------------------------------------------------------
; 1.01's start-up code is the preprocessor's (../../../cpp/src/driver/C0.ASM): no DOS extender,
; no program path in argv[0], and SS:SP is set to the top of DGROUP first.
BCC_START:
		mov	dx,DGROUP
		mov	es, dx
		cli
		mov	ss, dx
		mov	sp, 9E70h		; the top of DGROUP
		sti
		mov	ax, seg PROGRAM_END	; the paragraph past DGROUP (declared at the end)
		mov	bx, ax
		mov	cx, word ptr ds:[PSP_MEMORY_TOP]	; PSP: top of memory
		mov	word ptr es:[HEAP_END_SEG], cx
		mov	word ptr es:[12h], cx
		sub	cx, ax
		shr	cx, 1
		add	cx, bx			; halfway between that segment and the top
		mov	word ptr es:[HEAP_MIDDLE_SEG], cx
		mov	word ptr es:[1Ah], cx
		mov	word ptr es:[PROGRAM_PSP], ds
		mov	word ptr es:[20h], ds
		mov	cx, word ptr ds:[PSP_ENVIRONMENT]	; the environment segment
		mov	word ptr es:[ENVIRONMENT_SEG], cx
		mov	di, sp
		mov	si, PSP_TAIL
		mov	ch, 0
		mov	cl, byte ptr ds:[PSP_TAIL_LENGTH]
		mov	ax, cx
		sub	di, cx
		dec	di
		and	di, 0FFFEh
		mov	sp, di
		push	ss
		pop	es
		cld
		rep movsb
		mov	bp, di
		mov	ds, dx
		mov	es, dx
		push	ax
		xor	ax, ax
		mov	cx, offset DGROUP:BSS_CLEAR_END
		mov	di, offset DGROUP:BSS_START
		sub	cx, di
		rep stosb
		pop	cx
		mov	bx, 1
		push	ax
		push	ax
		mov	byte ptr [bp], al	; end the copy with a 0; AX = 0: AL the 0 to
		jcxz	@@tail_done		; store, AH not 0 while inside a word
@@scan_char:
		dec	bp			; BP walks the copy backwards
		cmp	byte ptr [bp], 20h
		je	@@separator
		cmp	byte ptr [bp], 9
		je	@@separator
		mov	ah, 1			; inside a word
		jmp	short @@next_char
@@separator:
		or	ah, ah
		mov	byte ptr [bp], al	; a blank or tab ends the word after it
		je	@@next_char
		inc	bp			; push the word's far pointer
		push	ss
		push	bp
		dec	bp
		inc	bx			; argc
		xor	ax, ax
@@next_char:
		loop	@@scan_char
@@tail_done:
		or	ah, ah			; a word at the very start of the tail
		je	@@push_argv0
		inc	bx
		push	ss
		push	bp
@@push_argv0:
		push	ss			; argv[0]
		push	bp
		mov	ax, sp
		push	ss
		push	ax
		push	bx
		xor	bp, bp
		call	far ptr COMPILER_MAIN_ENTRY
		push	ax
		push	ax
		push	ax			; so that [bp+4] in C0_TERMINATE is main's result

; C0_TERMINATE(status): as below, but it puts INT 18h back first if the driver hooked it.
C0_TERMINATE:
		mov	ax, word ptr ds:SAVED_INT18_VECTOR
		or	ax, word ptr ds:SAVED_INT18_VECTOR+2
		je	@@terminate
		lds	dx, dword ptr ds:SAVED_INT18_VECTOR
		mov	ax, 2518h
		int	21h
@@terminate:
		mov	bp, sp
		mov	al, byte ptr [bp+4]
		mov	ah, 4Ch
		int	21h

; Neither has a caller: each writes its text on the console and ends the program with status 4.
OVERLAY_RUNTIME_TEXT	db	'OVERLAY RUNTIME ERROR',13,10,'$'
OVERLAY_INIT_TEXT	db	'OVERLAY INITIALIZATION ERROR',13,10,'$'
OVERLAY_RUNTIME_ERROR:
		mov	dx, offset OVERLAY_RUNTIME_TEXT
PRINT_AND_STOP:
		push	cs
		pop	ds
		mov	ah, 9
		int	21h
		mov	al, 4
		mov	ah, 4Ch
		int	21h
OVERLAY_INIT_ERROR:
		mov	dx, offset OVERLAY_INIT_TEXT
		jmp	short PRINT_AND_STOP

; C0_INT_DISPATCH_HANDLER: as below, with the registers kept in another order.
C0_INT_DISPATCH_HANDLER:
		push	ax
		push	bp
		mov	bp, sp
		pushf
		push	bx
		push	es
		les	bx, dword ptr [bp+4]
		inc	word ptr [bp+4]
		mov	bl, byte ptr es:[bx]
		mov	bh, 0
		shl	bx, 1
		pop	es
		neg	bx
		mov	bx, word ptr cs:[bx+offset HANDLER_TABLE+0FEh]	; table end - 2*n
		mov	word ptr [bp+2], bx
		pop	bx
		popf
		pop	bp
		ret
else
ifdef BC20IDE
BCC_START:
		jmp	short @@start
		db	0,0,0,0,1,0,2		; seven bytes that only the IDE has
@@start:
else
BCC_START:
endif
		mov	dx,DGROUP
		mov	es, dx
		mov	di, sp
		mov	word ptr es:[PROGRAM_PSP], ds
		mov	bx, ss		; BX = the paragraph past the start-up stack
		mov	ax, di
		add	ax, 0Fh
		shr	ax, 1
		shr	ax, 1
		shr	ax, 1
		shr	ax, 1
		add	bx, ax
		cmp	word ptr es:[PROGRAM_PSP], 7		; selector 7: the DOS extender
		jne	@@dos_memory
		push	dx
		mov	ax, 0E800h		; the largest block (asked twice)
		mov	cx, 0FFFFh
		mov	dx, cx
		int	21h
		mov	ax, 0E800h
		int	21h
ifdef TC101
		pop	dx
		mov	word ptr es:[HEAP_START_SEG], ax
		mov	word ptr es:[0Ch], ax		; unnamed in DGROUP.ASM
		mov	byte ptr es:[DOS_HOST_MODE], 8
else
		mov	word ptr es:[HEAP_START_SEG], ax
		mov	word ptr es:[0Ch], ax		; unnamed in DGROUP.ASM
		mov	byte ptr es:[DOS_HOST_MODE], 8
		mov	ax, 0E802h		; the top of the heap
		mov	cx, 0FFFFh
		mov	dx, cx
		int	21h
		mov	ax, 0E802h
		int	21h
		mov	word ptr es:[EXTENDER_HEAP_TOP], ax
		mov	word ptr es:[EXTENDER_BASE], bx
		pop	dx
endif
		jmp	short @@save_psp
@@dos_memory:
		mov	word ptr es:[HEAP_START_SEG], bx
		mov	word ptr es:[0Ch], bx
		mov	ax, bx
		mov	cx, word ptr ds:[PSP_MEMORY_TOP]
		mov	word ptr es:[HEAP_END_SEG], cx
		mov	word ptr es:[10h], cx		; unnamed in DGROUP.ASM
		sub	cx, ax
@@save_psp:
		mov	word ptr es:[_PSP], ds
		mov	cx, word ptr ds:[PSP_ENVIRONMENT]
		mov	word ptr es:[ENVIRONMENT_SEG], cx
		mov	ch, 0
		mov	si, PSP_TAIL
		mov	cl, byte ptr ds:[PSP_TAIL_LENGTH]
		mov	ax, cx
		sub	di, cx		; room for the tail below SP, word aligned
		dec	di
		and	di, 0FFFEh
		mov	sp, di
		push	ss
		pop	es
		cld
		rep movsb
		mov	bp, di		; BP = the end of the copy
		mov	ds, dx
		mov	es, dx
		push	ax
		xor	ax, ax
		mov	cx, offset DGROUP:BSS_CLEAR_END
		mov	di, offset DGROUP:BSS_START
		sub	cx, di
		rep stosb
		pop	cx
		mov	bx, 1		; argc: argv[0] counts
		push	ax		; argv[argc] = far 0
		push	ax
		mov	byte ptr [bp], al		; end the last argument
		jcxz	@@tail_done
@@scan_back:
		dec	bp
		cmp	byte ptr [bp], ' '
		je	@@blank
		cmp	byte ptr [bp], 9		; tab
		je	@@blank
		mov	ah, 1		; AH = 1: inside an argument
		jmp	short @@next_char
@@blank:
		or	ah, ah
		mov	byte ptr [bp], al		; end the argument before this blank
		je	@@next_char
		inc	bp		; push the argument that starts after it
		push	ss
		push	bp
		dec	bp
		inc	bx
		xor	ax, ax
@@next_char:
		loop	@@scan_back
@@tail_done:
		or	ah, ah
		je	@@push_argv0
		inc	bx		; the first argument
		push	ss
		push	bp
@@push_argv0:
		push	ss		; argv[0] = the tail, unless DOS 3+ gives the path
		push	bp
		push	bx
		mov	ah, 30h
		int	21h
		pop	bx
		cmp	al, 3
		jb	@@push_argv
		pop	ax		; drop the tail as argv[0]
		pop	ax
		mov	es, word ptr ds:[ENVIRONMENT_SEG]
		xor	ax, ax
		mov	di, ax
		mov	cx, ax
		dec	cx
@@skip_variable:
		repne scasb
		inc	di
		cmp	byte ptr es:[di-1], al
		jne	@@skip_variable
		inc	di		; skip the string count
		inc	di
		push	es		; argv[0] = the program's path
		push	di
@@push_argv:
		mov	ax, sp		; argv
		push	ss
		push	ax
		push	bx		; argc
		cmp	byte ptr ds:[DOS_HOST_MODE], 8
		jne	@@stack_in_dos
		mov	ax, offset DGROUP:STACK_BOTTOM		; the old stack starts at STACK_BOTTOM (inferred)
		jmp	short @@move_stack
@@stack_in_dos:
		mov	ax, ss		; SS:SP as an offset in DGROUP
		mov	bx, ds
		sub	ax, bx
		mov	cl, 4
		shl	ax, cl
@@move_stack:
		mov	bx, ds
		cli
		mov	ss, bx
		add	sp, ax
		sti
ifndef BC20IDE			; the IDE of 2.0 leaves its stack as it is
		xor	ax, ax
		mov	es, bx
		mov	cx, sp		; clear the stack below SP
		mov	di, offset DGROUP:STACK_BOTTOM
		sub	cx, di
		rep stosb
endif
		xor	bp, bp
		call	far ptr COMPILER_MAIN_ENTRY
		push	ax		; status, for C0_TERMINATE
		push	ax
		push	ax

; ---------------------------------------------------------------------------
; C0_TERMINATE(status): far pascal (pascal EXIT; also the fall-through from
; BCC_START with the status pushed three times).  Ends the program with DOS function
; 4Ch and the status's low byte.  Does not return.
C0_TERMINATE:
		mov	bp, sp
		mov	al, byte ptr [bp+4]
		mov	ah, 4Ch
		int	21h

; ---------------------------------------------------------------------------
; C0_INT_DISPATCH_HANDLER: an interrupt handler.  The INT instruction is
; followed by a byte n; the handler skips it in the return address and goes on, as
; if called far from after that byte, to the near routine in HANDLER_TABLE at
; 027Eh-2n (n = 0 is the last word, n = 127 the first).  The interrupt frame is
; reordered so that flags are restored by popf and BX keeps its value.
C0_INT_DISPATCH_HANDLER:
		sti
		push	bx
		push	bp
		mov	bp, sp
		push	es
		mov	bx, word ptr [bp+4]		; IP
		xchg	word ptr [bp+6], bx		; reorder to: flags, BX, IP, CS
		xchg	word ptr [bp+8], bx
		xchg	word ptr [bp+2], bx
		mov	word ptr [bp+4], bx
		les	bx, dword ptr [bp+6]		; the caller's CS:IP, at the byte
		inc	word ptr [bp+6]		; return past it
		mov	bl, byte ptr es:[bx]
		mov	bh, 0
		shl	bx, 1
		neg	bx
		mov	bx, word ptr cs:[bx+offset HANDLER_TABLE+0FEh]		; the routine for the byte
		xchg	word ptr [bp+4], bx		; it is the near return address
		pop	es
		pop	bp
		popf
		ret
		db	90h
endif
HANDLER_TABLE	label	word		; 128 words filled at run time; C0_INT_DISPATCH_HANDLER
					; indexes them down from the last one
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
; The rest is a module of its own in the IDE: ../../../bc/src/overlay/OVRHALT.ASM.
CODE1		segment byte public 'CODE'
		assume	cs:CODE1
endif
endif	; PART_1
if PART_2
if PART_1 EQ 0
		extrn	C0_TERMINATE:far
endif
ifdef TC101
		public	OVR_DEFAULT_HEAP_HOOK
OVR_DEFAULT_HEAP_HOOK	label	far
endif
		retf		; OVR_HEAP_HOOK's default
		int	40h
		retf
OVERLAY_ERROR	db	'Runtime overlay error',13,10

; ---------------------------------------------------------------------------
; _abort: reached by jmp far, AX = the error code (the overlay manager's 0F00xh).  Puts the
; code in HEAP_STATUS, tells the heap's hook (HEAP_HOOK_CALLSITE(2, code), pascal),
; writes "Runtime overlay error" on stderr and exits with status 4 through
; C0_TERMINATE.  Borland's _abort writes "Abnormal program termination" and exits
; with 3.
_abort:
		mov	bx,DGROUP
		mov	ds, bx
		mov	word ptr ds:HEAP_STATUS, ax
		mov	bx, 2
		push	bx
		push	ax
		call	dword ptr ds:HEAP_HOOK_CALLSITE		; HEAP_HOOK_CALLSITE(2, code)
		mov	cx, 17h
		mov	dx, offset OVERLAY_ERROR
		push	cs
		pop	ds
		mov	ah, 40h		; write to stderr
		mov	bx, 2
		int	21h
		mov	ax, 4
		push	ax
		mov	ax,DGROUP
		mov	ds, ax
		nosmart
		call	far ptr C0_TERMINATE
		smart
endif	; PART_2

ifdef IDE
CODE1		ends
else
CODE0		ends
endif
		ends
ifdef TCC101
; declared after its use, so that TASM writes its fixup after that of the call in BCC_START
		extrn	PROGRAM_END:far
endif
		end
