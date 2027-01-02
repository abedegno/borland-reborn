; segment: 17 at 17FD
; in BCC: 2 at 36EA
; opts: /ml
; in the IDE: 64 at 1CBD
; LD2LONG.ASM: long far pascal f(long double far *x); a number that does not fit gives 80000000h.

DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends

CODE12	segment byte public 'CODE'
		assume	cs:CODE12,ds:DGROUP
		extrn	RTL_LDOUBLE_TO_INT64:near
		public	RTL_LDOUBLE_TO_LONG

RTL_LDOUBLE_TO_LONG	proc	far
		push	BP
		mov	BP,SP
		sub	SP,8
		push	word ptr [BP+8]
		push	word ptr [BP+6]
		push	SS
		lea	AX,[BP-8]
		push	AX
		push	CS
		call	RTL_LDOUBLE_TO_INT64	; far, in the same segment: push cs and a near call
		mov	AX,word ptr [BP-6]
		cwd
		cmp	DX,word ptr [BP-4]
		jne	short LD2LONG_OUT_OF_RANGE
		cmp	DX,word ptr [BP-2]
		jne	short LD2LONG_OUT_OF_RANGE
		xchg	AX,DX
		mov	AX,word ptr [BP-8]
		jmp	short LD2LONG_EPILOGUE
LD2LONG_OUT_OF_RANGE:
		sub	AX,AX
		mov	DX,8000h
LD2LONG_EPILOGUE:
		jmp	short LD2LONG_RETURN
LD2LONG_RETURN:
		mov	SP,BP
		pop	BP
		retf	4
RTL_LDOUBLE_TO_LONG	endp
CODE12	ends
		end
