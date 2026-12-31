; opts: /T /o
; library: CWIN
; FPINIT.ASM: starts and ends floating point. Windows' emulator, WIN87EM.DLL, does the work, and __FPMATH is its only
; entry, with a function number in BX.
	LOCALS

FPM_INIT	equ	0		; start
FPM_TERMINATE	equ	2		; end
FPM_SET_HANDLER	equ	3		; DX:AX: what to call for an error

HANDLER_INT	equ	3Eh		; its vector goes back to WIN87EM as the error handler at the end, so it
					; probably holds the handler

; what the linker adds to the first word (FI.) and to the second (FJ.) of an emulated instruction, as in the
; FPINIT of EMU.LIB
	PUBLIC	__windowsFloat
	PUBLIC	FIARQQ, FICRQQ, FIDRQQ, FISRQQ, FIWRQQ, FIERQQ, FJARQQ, FJCRQQ, FJSRQQ
	PUBLIC	__cvtfak
__windowsFloat	equ	0
FIARQQ	equ	0FE32h
FICRQQ	equ	0E32h
FIDRQQ	equ	5C32h
FISRQQ	equ	632h
FIWRQQ	equ	0A23Dh
FIERQQ	equ	1632h
FJARQQ	equ	4000h
FJCRQQ	equ	0C000h
FJSRQQ	equ	8000h
__cvtfak	equ	0		; printf's and scanf's floating point is linked, not CVTFAK's fault

	EXTRN	__FPMATH:FAR, LOADLIBRARY:FAR
	EXTRN	__fperr:FAR

_TEXT	SEGMENT BYTE PUBLIC 'CODE'
_TEXT	ENDS
_DATA	SEGMENT WORD PUBLIC 'DATA'
	EXTRN	__turboFloat:WORD, __turboCvt:WORD	; match: declared, not used
	EXTRN	__FPVector:DWORD			; for the program: where __FPMATH is
IFNDEF BC30
	EXTRN	_signal:WORD				; match: declared, not used
ENDIF
library		db	'WIN87EM', 0
oldHandler	dd	0		; HANDLER_INT's vector at the start
_DATA	ENDS
_INIT_	SEGMENT WORD PUBLIC 'INITDATA'	; run at start-up: a near call, priority 1
	db	0, 1
	dw	offset initialize, ?
_INIT_	ENDS
_EXIT_	SEGMENT WORD PUBLIC 'EXITDATA'	; and at exit
	db	0, 1
	dw	offset terminate, ?
_EXIT_	ENDS
DGROUP	GROUP	_DATA

_TEXT	SEGMENT
	ASSUME	CS:_TEXT, DS:DGROUP

IFNDEF BC30
terminate	PROC	NEAR
	push	ds
	mov	ax, word ptr oldHandler
	mov	dx, word ptr oldHandler+2
	mov	bx, FPM_SET_HANDLER
	call	__FPMATH
	mov	bx, FPM_TERMINATE
	call	__FPMATH
	pop	ds
	ret
terminate	ENDP

; bug: the library is never freed, and when it cannot be loaded, __FPMATH is called all the same.
initialize	PROC	NEAR
	push	ds
	mov	word ptr __FPVector, offset __FPMATH
	mov	word ptr __FPVector+2, seg __FPMATH
	push	ds
	mov	ax, offset DGROUP:library
	push	ax
	call	LOADLIBRARY
	xor	bx, bx			; FPM_INIT
	call	__FPMATH
	push	ds
	mov	ax, 3500h+HANDLER_INT
	int	21h
	pop	ds
	mov	word ptr oldHandler, bx
	mov	word ptr oldHandler+2, es
	mov	ax, offset __fperr
	mov	dx, seg __fperr
	mov	bx, FPM_SET_HANDLER
	call	__FPMATH
	pop	ds
	ret
initialize	ENDP

ELSE

terminate	PROC	NEAR
	mov	bx, FPM_TERMINATE
	call	__FPMATH
	ret
terminate	ENDP

; bug: as in 2.0, the library is never freed, and __FPMATH is called even when it cannot be loaded.
initialize	PROC	NEAR
	mov	ax, seg DGROUP
	push	ds
	mov	ds, ax
	push	ax
	mov	ax, offset DGROUP:library
	push	ax
	call	LOADLIBRARY
	mov	word ptr __FPVector, offset __FPMATH
	mov	word ptr __FPVector+2, seg __FPMATH
	xor	bx, bx			; FPM_INIT
	call	__FPMATH
	mov	ax, 3500h+HANDLER_INT
	int	21h
	push	bx
	push	es
	mov	ax, offset __fperr
	mov	dx, seg __fperr
	mov	bx, FPM_SET_HANDLER
	call	__FPMATH
	pop	dx
	pop	ax
	mov	word ptr oldHandler, ax
	mov	word ptr oldHandler+2, dx
	pop	ds
	ret
initialize	ENDP
ENDIF
_TEXT	ENDS
	END
