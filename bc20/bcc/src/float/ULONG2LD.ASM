; /* target: CODE_12_R12FROMU */
; /* opts: /ml */
; /* in 3.0: 64 at 1D51 */
;
; CODE_12:019D..01CB, Borland run-time library (hand-written assembly).
; pascal (unsigned long v, long double far *dst): zero-extends and converts
; through I642LD.

DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends

CODE12	segment byte public 'CODE'
		assume	cs:CODE12,ds:DGROUP


		extrn	RTL_INT64_TO_LDOUBLE:near
		public	RTL_ULONG_TO_LDOUBLE

RTL_ULONG_TO_LDOUBLE	proc	far
		push	BP
		mov	BP,SP
		sub	SP,8
		mov	AX,word ptr [BP+0Ah]
		mov	word ptr [BP-8],AX
		mov	AX,word ptr [BP+0Ch]
		mov	word ptr [BP-6],AX
		sub	AX,AX
		mov	word ptr [BP-4],AX
		mov	word ptr [BP-2],AX
		push	SS
		lea	AX,[BP-8]
		push	AX
		push	word ptr [BP+8]
		push	word ptr [BP+6]
		push	CS
		call	RTL_INT64_TO_LDOUBLE	; far, in the same segment: push cs and a near call
		mov	SP,BP
		pop	BP
		retf	8
RTL_ULONG_TO_LDOUBLE	endp
CODE12	ends
		end
