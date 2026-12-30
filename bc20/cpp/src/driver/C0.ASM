; /* target: C0 */
;
; The start-up code, hand-written assembly. A smaller variant of BCC.EXE's driver/C0.ASM (same author, same
; command-line splitting, same INT dispatch table idea):
;   0000  CPP_START: the program entry. Moves SS:SP to DGROUP:9030h
;         (the header's SS:SP is the same address), fills the DGROUP start-up words
;         from the PSP and the far data segment, copies the command tail onto the stack,
;         clears the BSS, splits the tail into argv and calls main.
;   00B1  _exit: cdecl exit(status). Puts back INT 18h if main hooked it, then
;         int 21h AH=4Ch with the status at [bp+4].
;   00CC  C0_INT_DISPATCH_HANDLER: an INT handler dispatching through HANDLER_TABLE by
;         the byte after the caller's INT instruction (installed as INT 18h by main).
;   00F0  HANDLER_TABLE (128 words, 9090h until filled).
;   01F0  retf / int 40h / retf stubs.
; Differences from bcc's C0.ASM: no DOS-extender probe (int 21h E800h/E802h), no
; program path in argv (DOS 3+ environment scan), no second move of SS and no stack
; clear; SS:SP is set first. The start-up words are at DGROUP 0Eh..21h instead of
; 04h..1Dh, and the heap words are set from the far data segment (the paragraph after
; DGROUP's stack). exit is a cdecl entry here (BCC: C0_TERMINATE, reached through
; pascal EXIT) and also restores INT 18h. No _abort / overlay error message.
; The DGROUP offsets of the start-up words are written as numbers, as in BCC's C0.ASM
; (es:[16h] etc.); SP's start, 9030h, is the end of DGROUP (the stack's top).
; Borland's own C0.ASM (toolchains/BC20/STARTUP, TC101/STARTUP) has no in-line
; command-line splitting and no INT 18h restore, so the local labels below have
; no names of Borland's: they are ours.
		locals

DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
		extrn	SAVED_INT18_VECTOR:dword	; set by main
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends
		extrn	_main:far
		; The cleared area runs from the BSS's first variable (ERROR_COUNT,
		; which BCC's C0 calls BSS_START) to BSS_CLEAR_END.  In 1.00
		; the first variable is MALLOC_POOL_SEG.
ifdef TC100
FIRST_BSS	equ	MALLOC_POOL_SEG
else
FIRST_BSS	equ	ERROR_COUNT
endif
		extrn	FIRST_BSS:byte,BSS_CLEAR_END:byte
CODE0		segment byte public 'CODE'
		assume	cs:CODE0
		public	CPP_START
		public	_exit
		public	C0_INT_DISPATCH_HANDLER
		public	C0_EMPTY_FAR_HOOK

; ---------------------------------------------------------------------------
; 0000 CPP_START: the program entry, entered from DOS with DS = ES = the PSP.
; Sets SS:SP to the top of DGROUP, fills the start-up words, copies the command
; tail onto the stack and clears the BSS, then splits the copy in place into
; blank- or tab-separated words, scanning it backwards: each word end becomes a
; 0 and a far pointer to the word is pushed, so argv comes out in order on the
; stack above a NULL entry.  argv[0] is the tail's first byte (normally DOS's
; leading blank, now 0: an empty string).  Calls main(argc, argv) far, cdecl,
; and falls into _exit with its result.
CPP_START:
		mov	dx,DGROUP		; 0000
		mov	es, dx
		cli
		mov	ss, dx
ifdef TC100
		mov	sp, 8A40h		; the top of DGROUP
else
ifdef TC101
		mov	sp, 8B40h		; the top of DGROUP
else
		mov	sp, 9030h		; the top of DGROUP
endif
endif
		sti
		mov	ax, seg CPP_FAR_DATA	; 000C: the far data segment (forward reference)
		mov	bx, ax
		mov	cx, word ptr ds:[2]	; PSP: top of memory
		mov	word ptr es:[0Eh], cx
		mov	word ptr es:[12h], cx
		sub	cx, ax
		shr	cx, 1
		add	cx, bx			; halfway between that segment and the top
		mov	word ptr es:[16h], cx
		mov	word ptr es:[1Ah], cx
		mov	word ptr es:[1Ch], ds	; the PSP
		mov	word ptr es:[20h], ds
		mov	cx, word ptr ds:[2Ch]	; the environment segment
		mov	word ptr es:[1Eh], cx
		mov	di, sp			; 0042
		mov	si, 81h
		mov	ch, 0
		mov	cl, byte ptr ds:[80h]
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
		mov	cx, offset DGROUP:BSS_CLEAR_END	; 0065
		mov	di, offset DGROUP:FIRST_BSS	; the start of the BSS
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
		call	far ptr _main		; 00A9
		push	ax
		push	ax
		push	ax			; so that [bp+4] in _exit is main's result

; ---------------------------------------------------------------------------
; 00B1 _exit(status): cdecl, far frame layout ([bp+4] after "mov bp, sp").  Puts
; INT 18h back if main hooked it (SAVED_INT18_VECTOR not 0), then ends the
; program with int 21h AH=4Ch and the status's low byte.  Does not return.
_exit:
		mov	ax, word ptr ds:SAVED_INT18_VECTOR	; 00B1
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

; ---------------------------------------------------------------------------
; 00CC C0_INT_DISPATCH_HANDLER: an interrupt handler (main installs it as INT 18h)
; used as a call gate: the byte after the caller's INT instruction picks a word of
; HANDLER_TABLE (counted down from its end).  It steps the return offset over that
; byte and replaces its own pushed AX with the handler's address, so its near ret
; jumps to the handler with the interrupt frame (IP, CS, flags) still on the stack
; and all registers kept.
C0_INT_DISPATCH_HANDLER:
		push	ax			; 00CC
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
		db	90h			; 00EF
HANDLER_TABLE	label	word		; 00F0: 128 words filled at run time; the handler
					; at 00CC indexes them down from 01EEh
		dw	9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h
		dw	9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h
		dw	9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h
		dw	9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h
		dw	9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h
		dw	9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h
		dw	9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h
		dw	9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h,9090h
; 01F0 C0_EMPTY_FAR_HOOK: far, does nothing; followed by an unreferenced
; int 40h / retf pair.
C0_EMPTY_FAR_HOOK label far		; 01F0: an empty far routine; the far data segment's
					; callback slot at 1B2D:0076 points here (the name is ours)
		retf			; 01F0
		int	40h
		retf

CODE0		ends
; CPP_FAR_DATA is the far data segment right after DGROUP's stack (1B2Dh; it starts with
; the heap's "VDISK" extended-memory block). It is declared only here, after its use: the
; MZ relocations of this module come in the order 0001, 00AC, 000D, and TASM writes the
; fixup of `mov ax,seg CPP_FAR_DATA` after the call's only when the symbol is a forward
; reference (declared before use, the order is 0001, 000D, 00AC; tested). A segment
; defined at this point gives the same order; which of the two the original had and the
; symbol's name are not known.
		extrn	CPP_FAR_DATA:far
		end
