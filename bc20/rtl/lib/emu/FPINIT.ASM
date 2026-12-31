; opts: /T /ML /e
; library: EMU
; models: s
; FPINIT.ASM: starts and ends floating point: finds out whether there is a coprocessor, and takes over the
; interrupts that a program built for emulation has in place of 8087 instructions. The first time one is
; reached with a coprocessor there, it is changed back into the instruction.
; Turbo C++ 1.01 and Borland C++ 3.0 have some instructions on words where 2.0 has them on bytes,
; and look at BX, what the environment variable 87 says, before anything else.
IFDEF TC101
NOT_BC20	equ	1
ENDIF
IFDEF BC30
NOT_BC20	equ	1
ENDIF
	INCLUDE	_EMULATE.INC
	.286
	.287
	LOCALS

_TEXT	SEGMENT BYTE PUBLIC 'CODE'
_TEXT	ENDS
_DATA	SEGMENT PARA PUBLIC 'DATA'
	EXTRN	__version:WORD, __psp:WORD, __protected:BYTE, __LDT:WORD, __default87:WORD
	EXTRN	__fpstklen:WORD, __stklen:WORD, __turboCvt:WORD	; match: declared, not used
_DATA	ENDS
DGROUP	GROUP	_DATA
IFDEF BC30
DATA_FRAME	equ	_DATA		; what DS is loaded with
ELSE
DATA_FRAME	equ	DGROUP
ENDIF
EMU_PROG	SEGMENT PARA PUBLIC 'CODE'
EMU_PROG	ENDS
E87_PROG	SEGMENT PARA PUBLIC 'CODE'
E87_PROG	ENDS

_INIT_	SEGMENT	WORD PUBLIC 'INITDATA'	; run at start-up: a near call, priority 16
	db	0, 16
	dw	offset initialize, 0
_INIT_	ENDS
_EXIT_	SEGMENT	WORD PUBLIC 'EXITDATA'	; and at exit
	db	0, 16
	dw	offset terminate, 0
_EXIT_	ENDS

	EXTRN	__emu:emuData		; in the stack segment
_TEXT	SEGMENT
	EXTRN	__fperror:NEAR
	EXTRN	_abort:NEAR		; match: declared, not used
_TEXT	ENDS
EMU_PROG	SEGMENT
	EXTRN	e086_Entry:FAR, e086_Shortcut:FAR
EMU_PROG	ENDS
E87_PROG	SEGMENT
	EXTRN	e087_Entry:FAR, e087_Shortcut:FAR, e087_Trap:FAR
E87_PROG	ENDS

; what the linker adds to the first word (FI.) and to the second (FJ.) of an emulated instruction, for
; each segment prefix, for none (FID) and for FWAIT (FIW): they turn FWAIT
; and the ESC byte into int 34h to 3Bh.
	PUBLIC	FIARQQ, FICRQQ, FIDRQQ, FISRQQ, FIWRQQ, FIERQQ, FJARQQ, FJCRQQ, FJSRQQ
FIARQQ	equ	0FE32h
FICRQQ	equ	0E32h
FIDRQQ	equ	5C32h
FISRQQ	equ	632h
FIWRQQ	equ	0A23Dh
FIERQQ	equ	1632h
FJARQQ	equ	4000h
FJCRQQ	equ	0C000h
FJSRQQ	equ	8000h

FIRST_INT	equ	34h		; the emulator's interrupts: 34h to 3Bh for ESC, 3Ch for ESC with a
					; segment prefix, 3Dh for FWAIT,
SHORTCUT_INT	equ	3Eh		; and this one for the library's shortcuts
COPROCESSOR_INT	equ	75h		; the 80287's exceptions

_DATA	SEGMENT
	PUBLIC	__8087
__8087	dw	-1		; 0: no coprocessor, 1: 8087, 2: 80287, 3: 80387; -1: not known yet
_DATA	ENDS

_TEXT	SEGMENT
	ASSUME	CS:_TEXT, DS:DGROUP
	PUBLIC	___fpreset
	NOEMUL

oldVectors	dd	13 dup (?)	; of the emulator's 11 interrupts, of COPROCESSOR_INT and of int 2
infinity	dd	7F800000h

; the coprocessor's exceptions on an AT: resets the interrupt, and does what int 2 does on a PC.
int75Handler	PROC	FAR
	push	ax
	xor	al, al
	out	0F0h, al
	mov	al, 20h
	out	0A0h, al		; the end of the interrupt, for both controllers
	out	20h, al
	pop	ax
	int	2
	iret
int75Handler	ENDP

; int 2, the 8087's exceptions on a PC, and where the emulator's go: tells the program, through
; _fperror, or goes on to the old handler when the exception was not one to tell.
int2Handler	PROC	FAR
	push	ax
	mov	ax, seg __emu
	call	e087_Trap
	jb	toProgram
	pop	ax
		db	0EAh		; jmp far, to the old int 2 handler
oldInt2		dw	?, ?
toProgram:
	xchg	bx, ax
	mov	ax, _DATA
	mov	ds, ax
	call	__fperror
	pop	ax
	iret
int2Handler	ENDP

; sets __8087 and __emu, saves the interrupt vectors, and goes on into _fpreset.
initialize	PROC	NEAR
	push	ds
	push	si
	push	di
	mov	ax, offset __emu+EMU_STACK ; the emulated stack
	mov	ss:__emu.emStackLow, ax
	add	ax, EMU_STACK_SIZE
	mov	ss:__emu.emStackEnd, ax
	mov	ax, __LDT
	mov	ss:__emu.emLDT, ax
	mov	al, __protected
	mov	ss:__emu.emProtected, al
	mov	cx, cs			; DS = this segment, to write to
	xor	cl, al
	mov	ds, cx
	ASSUME	DS:_TEXT
	mov	ax, 3500h+FIRST_INT	; save the vectors
	mov	cx, SHORTCUT_INT-FIRST_INT+1
	mov	di, offset oldVectors
@@save:
	int	21h
	mov	[di], bx
	mov	[di+2], es
	add	di, 4
	inc	ax
	loop	@@save
	mov	ax, 3500h+COPROCESSOR_INT
	int	21h
	mov	[di], bx
	mov	[di+2], es
	add	di, 4
	mov	ax, 3502h
	int	21h
	mov	[di], bx
	mov	[di+2], es
	mov	oldInt2, bx
	mov	oldInt2+2, es
	ASSUME	DS:DATA_FRAME
	mov	ax, _DATA
	mov	ds, ax
	mov	bx, -1			; not known
	mov	es, __psp		; the environment variable 87, =Y: there is a coprocessor, =N: there is none
	mov	es, es:[2Ch]
	sub	di, di
	mov	cx, 7FFFh
	mov	al, 0
	cld
@@next_string:
	repne	scasb
	jcxz	@@environment_done
	cmp	al, es:[di]		; the end of the environment
	je	@@environment_done
	cmp	word ptr es:[di], 3738h
	jne	@@next_string
	mov	dx, es:[di+2]
	cmp	dl, 3Dh
	jne	@@next_string
	inc	bx			; 0: use none
	and	dh, 0DFh		; to upper case
	cmp	dh, 59h
	jne	@@environment_done
	inc	bx			; 1: use one
@@environment_done:
	pop	di
	pop	si
IFDEF NOT_BC20
	or	bx, bx
	je	@@store			; 87=N: does not touch the ports
ENDIF
IFNDEF BC30
	xor	ax, ax
	out	0F0h, al		; clear the coprocessor's busy signal, and reset it
	out	0F1h, al
ENDIF
	push	sp			; the 8086 pushes SP as it is after the push
	pop	cx
	cmp	cx, sp
	jne	@@pc
	or	bx, bx
	jg	@@at
IFNDEF NOT_BC20
	je	@@store			; no coprocessor
ENDIF
	int	11h			; the machine's equipment: a coprocessor?
	and	al, 2
	jz	@@found
@@at:
	fninit
	fld	dword ptr cs:infinity	; an 80287 has one infinity: + is -
	fchs
	fcomp	dword ptr cs:infinity
	fstsw	ax
	sahf
	mov	al, 2
	je	@@found
	inc	al
	jmp	short @@found
@@pc:
	fninit
	mov	__8087, 0		; does it write its control word, and is that as FNINIT left it?
	fnstcw	__8087
	mov	cx, 14h
@@wait1:
	loop	@@wait1
	mov	cx, __8087
	and	cx, 0F3Fh
	cmp	cx, 33Fh
	jne	@@found
	mov	__8087, 0FFFFh		; and the status word? no exceptions
	fnstsw	__8087
	mov	cx, 14h
@@wait2:
	loop	@@wait2
	test	__8087, 0B8BFh
	jnz	@@found
	inc	al
@@found:
	cbw
	xchg	bx, ax
@@store:
	mov	__8087, bx
	mov	ss:__emu.emType, bl
	pop	ds
initialize	ENDP

; void _fpreset(void): sets the interrupt vectors, resets the coprocessor or the emulator, and loads the
; default control word.
entryPoint	equ	dword ptr [bp-8]
shortcut	equ	dword ptr [bp-4]
control	equ	word ptr [bp-8]
___fpreset	PROC	NEAR
	push	ds
	push	bp
	mov	bp, sp
	sub	sp, 8
	mov	bx, _DATA
	mov	ds, bx
	cmp	__8087, 0
	mov	word ptr entryPoint, offset e087_Entry
	mov	word ptr entryPoint+2, seg e087_Entry
	mov	word ptr shortcut, offset e087_Shortcut
	mov	word ptr shortcut+2, seg e087_Shortcut
	jne	@@set
	mov	word ptr entryPoint, offset e086_Entry
	mov	word ptr entryPoint+2, seg e086_Entry
	mov	word ptr shortcut, offset e086_Shortcut
	mov	word ptr shortcut+2, seg e086_Shortcut
@@set:
	mov	ax, 2500h+FIRST_INT
	mov	cx, SHORTCUT_INT-FIRST_INT
	lds	dx, entryPoint
@@set_vector:
	int	21h
	inc	ax
	loop	@@set_vector
	mov	ax, 2500h+SHORTCUT_INT
	lds	dx, shortcut
	int	21h
	mov	ax, 2502h
	push	cs
	pop	ds
	mov	dx, offset int2Handler
	int	21h
	mov	ds, bx
	cmp	__8087, 0
	je	@@reset
	mov	ax, __version		; bug: AX is right for DOS 3.20 before the exchange;
	xchg	ah, al			; after it this is DOS 20.3: int 75h is never set
	cmp	ax, 1403h
	jne	@@reset
	mov	ax, 2500h+COPROCESSOR_INT
	push	cs
	pop	ds
	mov	dx, offset int75Handler
	int	21h
@@reset:
	int	37h			; FINIT, always as the emulator gets it: it sets up __emu
	db	0E3h
	mov	word ptr ss:__emu.emUser, 0
	mov	word ptr ss:__emu.emUser+2, 0
	mov	ds, bx
	mov	ax, __default87
	mov	control, ax
	cmp	__8087, 3
	jl	@@load
IFDEF NOT_BC20
	or	word ptr control, 2	; an 80387 mends denormal operands itself: no exception
ELSE
	or	byte ptr control, 2	; an 80387 mends denormal operands itself: no exception
ENDIF
@@load:
	EMUL
	fldcw	control
	NOEMUL
	mov	ax, control
	and	ss:__emu.emControl, ax	; and __emu keeps the exceptions the program wants
	xor	ax, ax
	cwd
	mov	sp, bp
	pop	bp
	pop	ds
	ret
___fpreset	ENDP

; resets the coprocessor and puts the old interrupt vectors back.
terminate	PROC	NEAR
	push	ds
	mov	ax, _DATA
	mov	ds, ax
	cmp	__8087, 0		; not initialized
	jl	@@done
	EMUL
	finit
	NOEMUL
	mov	ax, 2500h+FIRST_INT
	mov	bx, offset oldVectors
	mov	cx, SHORTCUT_INT-FIRST_INT+1
@@restore:
	lds	dx, cs:[bx]
	int	21h
	add	bx, 4
	inc	ax
	loop	@@restore
	mov	ax, 2500h+COPROCESSOR_INT
	lds	dx, cs:[bx]
	int	21h
	mov	ax, 2502h
	lds	dx, cs:[bx+4]
	int	21h
@@done:
	pop	ds
	ret
terminate	ENDP
IFDEF BC30

; AX = the interrupt through which exceptions are reported: 2 as on a PC. The emulator asks here, so that a program
; can have a function of its own with another number.
	PUBLIC	__fpuint
__fpuint	PROC	FAR
	mov	ax, 2
	ret
__fpuint	ENDP
ENDIF
_TEXT	ENDS
	END
