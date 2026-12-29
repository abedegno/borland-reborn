; /* target: RDIV */
; /* opts: /ml */
; The same file as bcc's src/rtl/RDIV.ASM.
;
; Borland run-time library (hand-written assembly).
; Long division helpers called by BCC-generated code: F_LDIV@ (signed /),
; F_LUDIV@ (unsigned /), F_LMOD@ (signed %) and F_LUMOD@ (unsigned %).
; Dividend and divisor are longs on the stack (dividend first); result in
; DX:AX; ret 8.  CX selects the operation for the shared body (bit 0
; unsigned, bit 1 remainder); a 16-bit divisor with a 16-bit dividend
; takes the single div.

DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends
CODE0	segment byte public 'CODE'
		assume	cs:CODE0,ds:DGROUP
		public	F_LDIV@
		public	LDIV@
		public	F_LUDIV@
		public	F_LMOD@
		public	LMOD@
		public	F_LUMOD@

LDIV@	label	far		; link: the Turbo C 2.01 name of the same helper (TC 2.01 code calls it without the F_ prefix)
F_LDIV@	proc	far
		xor	CX,CX
		jmp	short DIVIDE_LONGS
F_LDIV@	endp
F_LUDIV@	proc	far
		mov	CX,1
		jmp	short DIVIDE_LONGS
F_LUDIV@	endp
LMOD@	label	far		; link: the Turbo C 2.01 name of the same helper (TC 2.01 code calls it without the F_ prefix)
F_LMOD@	proc	far
		mov	CX,2
		jmp	short DIVIDE_LONGS
F_LMOD@	endp
F_LUMOD@	proc	far
		mov	CX,3
DIVIDE_LONGS:
		push	BP
		push	SI
		push	DI
		mov	BP,SP
		mov	DI,CX
		mov	AX,word ptr [BP+0Ah]
		mov	DX,word ptr [BP+0Ch]
		mov	BX,word ptr [BP+0Eh]
		mov	CX,word ptr [BP+10h]
		or	CX,CX
		jne	short CHECK_SIGNS
		or	DX,DX
		je	short SMALL_DIVIDE
		or	BX,BX
		je	short SMALL_DIVIDE
CHECK_SIGNS:
		test	DI,1
		jne	short START_DIVISION
		or	DX,DX
		jns	short CHECK_DIVISOR
		neg	DX
		neg	AX
		sbb	DX,0
		or	DI,0Ch
CHECK_DIVISOR:
		or	CX,CX
		jns	short START_DIVISION
		neg	CX
		neg	BX
		sbb	CX,0
		xor	DI,4
START_DIVISION:
		mov	BP,CX
		mov	CX,20h
		push	DI
		xor	DI,DI
		xor	SI,SI
NEXT_BIT:
		shl	AX,1
		rcl	DX,1
		rcl	SI,1
		rcl	DI,1
		cmp	DI,BP
		jc	short BIT_DONE
		ja	short SUBTRACT_DIVISOR
		cmp	SI,BX
		jc	short BIT_DONE
SUBTRACT_DIVISOR:
		sub	SI,BX
		sbb	DI,BP
		inc	AX
BIT_DONE:
		loop	NEXT_BIT
		pop	BX
		test	BX,2
		je	short SET_SIGN
		mov	AX,SI
		mov	DX,DI
		shr	BX,1
SET_SIGN:
		test	BX,4
		je	short DIVISION_DONE
		neg	DX
		neg	AX
		sbb	DX,0
DIVISION_DONE:
		pop	DI
		pop	SI
		pop	BP
		retf	8
SMALL_DIVIDE:
		div	BX
		test	DI,2
		je	short SMALL_DONE
		mov	AX,DX
SMALL_DONE:
		xor	DX,DX
		jmp	short DIVISION_DONE
F_LUMOD@	endp
CODE0	ends
		end
