; segment: 17 at 1833
; in BCC: 2 at 3720
; opts: /ml
; in the IDE: 64 at 1CF3
; LD2ULONG.ASM: unsigned long far pascal f(long double far *x); a number that does not fit gives 0FFFFFFFFh.

DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends

CODE12	segment byte public 'CODE'
		assume	cs:CODE12,ds:DGROUP
		extrn	RTL_LDOUBLE_TO_INT64:near
		public	RTL_LDOUBLE_TO_ULONG

RTL_LDOUBLE_TO_ULONG	proc	far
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
		mov	AX,word ptr [BP-8]
		mov	DX,word ptr [BP-6]
		mov	CX,word ptr [BP-4]
		or	CX,word ptr [BP-2]
		je	short LD2ULONG_DONE
		mov	AX,0FFFFh
		mov	DX,AX
LD2ULONG_DONE:
		jmp	short LD2ULONG_RETURN
LD2ULONG_RETURN:
		mov	SP,BP
		pop	BP
		retf	4
RTL_LDOUBLE_TO_ULONG	endp
CODE12	ends
		end
