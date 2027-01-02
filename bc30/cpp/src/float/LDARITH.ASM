; segment: 17 at 0B9C
; in BCC: 2 at 2D49
; opts: /ml
; in the IDE: 64 at 0E7E
; LDARITH.ASM: arithmetic with long doubles without a coprocessor, for constants in the program. Each function is
;	void far pascal f(long double far *a, long double far *b);	*a = *a op *b
; and works on unpacked copies of the numbers on the stack: struct UNPACKED, made by RTL_LDOUBLE_UNPACK.
; Compared with Borland C++ 2.0: the division computes the last word of the quotient with the whole divisor, where it used
; to estimate it from the first words, and a subtraction that leaves only the last bit does not give 0 any more.

UNPACKED	struc
mantissa	dw	4 dup (?)
exponent	dw	?
negative	dw	?
UNPACKED	ends

DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends

CODE9		segment byte public 'CODE'
		assume	cs:CODE9,ds:DGROUP
		extrn	RTL_LDOUBLE_UNPACK:near
		extrn	BCC_EXTENDED_HAS_PAYLOAD:near

		public	RTL_LDOUBLE_ADDSUB

; a near function: ADD and SUB push the far pointers and the flag
FLIP_B		equ	<byte ptr [bp+0Ch]>	; 1: subtract; then, whether the signs differ
A_ADDRESS	equ	<[bp+8]>
B_ADDRESS	equ	<[bp+4]>
SHIFT		equ	<byte ptr [bp-1]>	; how far B's mantissa still goes right
GUARD		equ	<byte ptr [bp-2]>	; the bits that it lost
A_NUMBER	equ	<[bp-0Eh]>		; also the result
B_NUMBER	equ	<[bp-1Ah]>
RTL_LDOUBLE_ADDSUB	proc	near
		push	bp
		mov	bp,sp
		sub	sp,1Ah
		push	si
		push	di
		push	ds
		lds	si,A_ADDRESS
		lea	di,A_NUMBER
		call	RTL_LDOUBLE_UNPACK
		lds	si,B_ADDRESS
		lea	di,B_NUMBER
		call	RTL_LDOUBLE_UNPACK
		pop	ds
		lea	si,A_NUMBER
		lea	di,B_NUMBER
		mov	al,FLIP_B
		xor	al,byte ptr B_NUMBER.negative
		mov	byte ptr B_NUMBER.negative,al
		xor	al,byte ptr A_NUMBER.negative
		mov	FLIP_B,al
		mov	ax,A_NUMBER.exponent
		mov	bx,B_NUMBER.exponent
		cmp	ax,7FFFh
		jnc	LDADD_INF_CHECK
		cmp	bx,7FFFh
		jnc	LDADD_B_SPECIAL
		cmp	ax,bx
		jnc	LDADD_ORDERED
		mov	cl,byte ptr B_NUMBER.negative
		mov	byte ptr A_NUMBER.negative,cl
		mov	A_NUMBER.exponent,bx
		xchg	ax,bx
		xchg	si,di
LDADD_ORDERED:
		or	bx,bx
		ja	LDADD_ALIGN
		jmp	short LDADD_RETURN_LARGER
LDADD_B_SPECIAL:
		mov	si,di
		mov	ax,B_NUMBER.exponent
		mov	A_NUMBER.exponent,ax
		mov	ax,B_NUMBER.negative
		mov	A_NUMBER.negative,ax
LDADD_INF_CHECK:
		mov	ax,A_NUMBER.exponent
		cmp	ax,B_NUMBER.exponent
		jne	LDADD_RETURN_LARGER
		mov	ax,A_NUMBER.negative
		cmp	ax,B_NUMBER.negative
		je	LDADD_RETURN_LARGER
		mov	A_NUMBER.negative,0
		mov	ax,0
		mov	bx,0
		mov	cx,0
		mov	dx,0C000h
		jmp	LDADD_STORE
LDADD_RETURN_LARGER:
		mov	ax,word ptr ss:[si]
		mov	bx,word ptr ss:[si+2]
		mov	cx,word ptr ss:[si+4]
		mov	dx,word ptr ss:[si+6]
		jmp	LDADD_STORE
LDADD_ALIGN:
		sub	ax,bx
		cmp	ax,40h
		jg	LDADD_RETURN_LARGER
		mov	SHIFT,al
		mov	ax,word ptr ss:[di]
		mov	bx,word ptr ss:[di+2]
		mov	cx,word ptr ss:[di+4]
		mov	dx,word ptr ss:[di+6]
		mov	GUARD,0
		sub	SHIFT,8
		jl	LDADD_SHIFT_BITS
LDADD_SHIFT_BYTE_LOOP:
		mov	GUARD,al
		mov	al,ah
		mov	ah,bl
		mov	bl,bh
		mov	bh,cl
		mov	cl,ch
		mov	ch,dl
		mov	dl,dh
		mov	dh,0
		sub	SHIFT,8
		jge	LDADD_SHIFT_BYTE_LOOP
LDADD_SHIFT_BITS:
		and	SHIFT,7
		je	LDADD_ADD_OR_SUB
LDADD_SHIFT_BIT_LOOP:
		shr	dx,1
		rcr	cx,1
		rcr	bx,1
		rcr	ax,1
		rcr	GUARD,1
		dec	SHIFT
		jne	LDADD_SHIFT_BIT_LOOP
LDADD_ADD_OR_SUB:
		sub	di,di
		cmp	FLIP_B,0
		jne	LDADD_SUBTRACT
		add	ax,word ptr ss:[si]
		adc	bx,word ptr ss:[si+2]
		adc	cx,word ptr ss:[si+4]
		adc	dx,word ptr ss:[si+6]
		jnc	LDADD_ROUND
		rcr	dx,1
		rcr	cx,1
		rcr	bx,1
		rcr	ax,1
		rcr	GUARD,1
		inc	A_NUMBER.exponent
		jmp	short LDADD_ROUND
LDADD_SUBTRACT:
		xor	byte ptr A_NUMBER.negative,1
		sub	ax,word ptr ss:[si]
		sbb	bx,word ptr ss:[si+2]
		sbb	cx,word ptr ss:[si+4]
		sbb	dx,word ptr ss:[si+6]
		jnc	LDADD_NORMALIZE
		xor	byte ptr A_NUMBER.negative,1
		not	dx
		not	cx
		not	bx
		not	ax
		neg	GUARD
		cmc
		adc	ax,di
		adc	bx,di
		adc	cx,di
		adc	dx,di
LDADD_NORMALIZE:
		mov	si,40h
		or	dh,dh
		js	LDADD_ROUND
LDADD_NORM_LOOP:
		dec	si
		je	LDADD_RESULT_ZERO
LDADD_NORM_SHIFT:
		shl	GUARD,1
		rcl	ax,1
		rcl	bx,1
		rcl	cx,1
		adc	dx,dx
		jns	LDADD_NORM_LOOP
		sub	si,40h
		add	A_NUMBER.exponent,si
		jmp	short LDADD_ROUND
LDADD_RESULT_ZERO:
		or	dx,dx			; the last word may have come up
		jne	LDADD_NORM_SHIFT
		mov	A_NUMBER.exponent,0
		mov	byte ptr A_NUMBER.negative,0
		jmp	short LDADD_STORE
LDADD_ROUND:
		shl	GUARD,1
		adc	ax,di
		adc	bx,di
		adc	cx,di
		adc	dx,di
		jnc	LDADD_CHECK_RANGE
		rcr	dx,1
		inc	A_NUMBER.exponent
LDADD_CHECK_RANGE:
		cmp	A_NUMBER.exponent,7FFFh
		jnc	LDADD_OVERFLOW
		cmp	A_NUMBER.exponent,0
		je	LDADD_UNDERFLOW
LDADD_STORE:
		les	di,A_ADDRESS
		cld
		stosw
		xchg	ax,bx
		stosw
		xchg	ax,cx
		stosw
		xchg	ax,dx
		stosw
		mov	ax,A_NUMBER.exponent
		shl	ax,1
		or	al,byte ptr A_NUMBER.negative
		ror	ax,1
		stosw
		jmp	short LDADD_RETURN
LDADD_OVERFLOW:
		mov	A_NUMBER.exponent,7FFFh
		jmp	short LDADD_ZERO_MANTISSA
LDADD_UNDERFLOW:
		mov	A_NUMBER.exponent,0
LDADD_ZERO_MANTISSA:
		sub	ax,ax
		mov	bx,ax
		mov	cx,ax
		mov	dx,ax
		jmp	short LDADD_STORE
LDADD_RETURN:
		pop	di
		pop	si
		mov	sp,bp
		pop	bp
		ret	0Ah
RTL_LDOUBLE_ADDSUB	endp

		public	RTL_LDOUBLE_ADD

RTL_LDOUBLE_ADD	proc	far
		push	bp
		mov	bp,sp
		mov	al,0
		push	ax
		push	word ptr [bp+0Ch]
		push	word ptr [bp+0Ah]
		push	word ptr [bp+8]
		push	word ptr [bp+6]
		call	RTL_LDOUBLE_ADDSUB
		pop	bp
		retf	8
RTL_LDOUBLE_ADD	endp

		public	RTL_LDOUBLE_SUB

RTL_LDOUBLE_SUB	proc	far
		push	bp
		mov	bp,sp
		mov	al,1
		push	ax
		push	word ptr [bp+0Ch]
		push	word ptr [bp+0Ah]
		push	word ptr [bp+8]
		push	word ptr [bp+6]
		call	RTL_LDOUBLE_ADDSUB
		pop	bp
		retf	8
RTL_LDOUBLE_SUB	endp

		public	RTL_LDOUBLE_MUL

A_ADDRESS	equ	<[bp+0Ah]>
B_ADDRESS	equ	<[bp+6]>
A_NUMBER	equ	<[bp-0Ch]>
B_NUMBER	equ	<[bp-18h]>
RTL_LDOUBLE_MUL	proc	far
		push	bp
		mov	bp,sp
		sub	sp,18h
		push	si
		push	di
		push	ds
		lds	si,A_ADDRESS
		lea	di,A_NUMBER
		call	RTL_LDOUBLE_UNPACK
		lds	si,B_ADDRESS
		lea	di,B_NUMBER
		call	RTL_LDOUBLE_UNPACK
		pop	ds
		mov	cl,byte ptr B_NUMBER.negative
		xor	byte ptr A_NUMBER.negative,cl
		mov	bx,B_NUMBER.exponent
		mov	ax,A_NUMBER.exponent
		cmp	ax,7FFFh
		jnc	LDMUL_A_SPECIAL
		cmp	bx,7FFFh
		jnc	LDMUL_B_SPECIAL
		cmp	ax,bx
		jc	LDMUL_SUM_EXPONENTS
		xchg	ax,bx
LDMUL_SUM_EXPONENTS:
		or	ax,ax
		je	LDMUL_RESULT_ZERO
		add	ax,bx
		sub	ax,3FFEh
		jc	LDMUL_RESULT_ZERO
		jmp	LDMUL_MULTIPLY
LDMUL_OVERFLOW:
		mov	di,7FFFh
		mov	dx,8000h
		jmp	short LDMUL_CLEAR_LOW
LDMUL_RESULT_ZERO:
		sub	di,di
		mov	dx,0
LDMUL_CLEAR_LOW:
		sub	ax,ax
		mov	bx,ax
		mov	cx,ax
		jmp	LDMUL_STORE
LDMUL_A_SPECIAL:
		cmp	B_NUMBER.exponent,0
		je	LDMUL_A_NAN
		push	ss
		lea	ax,A_NUMBER
		push	ax
		call	BCC_EXTENDED_HAS_PAYLOAD
		or	ax,ax
		je	LDMUL_A_INFINITE
LDMUL_A_NAN:
		jmp	short LDMUL_DEFAULT_NAN
LDMUL_A_INFINITE:
		les	bx,A_ADDRESS
		and	word ptr es:[bx+8],7FFFh
		test	A_NUMBER.negative,0FFh
		je	LDMUL_A_INF_DONE
		les	bx,A_ADDRESS
		xor	word ptr es:[bx+8],8000h
LDMUL_A_INF_DONE:
		jmp	LDMUL_RETURN
LDMUL_B_SPECIAL:
		cmp	A_NUMBER.exponent,0
		je	LDMUL_B_NAN
		push	ss
		lea	ax,B_NUMBER
		push	ax
		call	BCC_EXTENDED_HAS_PAYLOAD
		or	ax,ax
		je	LDMUL_B_INFINITE
LDMUL_B_NAN:
		jmp	short LDMUL_DEFAULT_NAN
LDMUL_B_INFINITE:
		mov	di,7FFFh
		mov	ax,B_NUMBER.mantissa
		mov	bx,B_NUMBER.mantissa+2
		mov	cx,B_NUMBER.mantissa+4
		mov	dx,B_NUMBER.mantissa+6
		jmp	LDMUL_STORE
LDMUL_DEFAULT_NAN:
		mov	dx,0C000h
		mov	di,7FFFh
		jmp	short LDMUL_CLEAR_LOW
LDMUL_MULTIPLY:
		mov	A_NUMBER.exponent,ax
		sub	di,di
		mov	cx,di
		mov	si,di
		test	byte ptr B_NUMBER.mantissa+3,80h
		je	LDMUL_TEST_A_BIT31
		mov	cx,A_NUMBER.mantissa
		mov	si,A_NUMBER.mantissa+2
LDMUL_TEST_A_BIT31:
		test	byte ptr A_NUMBER.mantissa+3,80h
		je	LDMUL_PARTIAL_PRODUCTS
		add	cx,B_NUMBER.mantissa
		adc	si,B_NUMBER.mantissa+2
		adc	di,di
		test	byte ptr B_NUMBER.mantissa+3,80h
		je	LDMUL_PARTIAL_PRODUCTS
		dec	di
LDMUL_PARTIAL_PRODUCTS:
		sub	bx,bx
		mov	ax,B_NUMBER.mantissa
		mul	A_NUMBER.mantissa+4
		add	cx,ax
		adc	si,dx
		adc	di,0
		mov	ax,B_NUMBER.mantissa+4
		or	ax,ax
		je	LDMUL_SKIP_B_W2_LOW
		mul	A_NUMBER.mantissa
		add	cx,ax
		adc	si,dx
		adc	di,0
		mov	ax,B_NUMBER.mantissa+4
		mul	A_NUMBER.mantissa+2
		add	si,ax
		adc	di,dx
		adc	bx,0
LDMUL_SKIP_B_W2_LOW:
		mov	ax,B_NUMBER.mantissa
		mul	A_NUMBER.mantissa+6
		add	si,ax
		adc	di,dx
		adc	bx,0
		mov	ax,B_NUMBER.mantissa+2
		mul	A_NUMBER.mantissa+4
		add	si,ax
		adc	di,dx
		adc	bx,0
		mov	ax,B_NUMBER.mantissa+6
		or	ax,ax
		je	LDMUL_HIGH_COLUMNS
		mul	A_NUMBER.mantissa
		add	si,ax
		adc	di,dx
		adc	bx,0
LDMUL_HIGH_COLUMNS:
		sub	cx,cx
		push	si
		mov	si,cx
		mov	ax,B_NUMBER.mantissa+2
		mul	A_NUMBER.mantissa+6
		add	di,ax
		adc	bx,dx
		adc	cx,0
		mov	ax,B_NUMBER.mantissa+4
		or	ax,ax
		je	LDMUL_SKIP_B_W2_HIGH
		mul	A_NUMBER.mantissa+4
		add	di,ax
		adc	bx,dx
		adc	cx,0
		mov	ax,B_NUMBER.mantissa+4
		mul	A_NUMBER.mantissa+6
		add	bx,ax
		adc	cx,dx
		adc	si,0
LDMUL_SKIP_B_W2_HIGH:
		mov	ax,B_NUMBER.mantissa+6
		or	ax,ax
		je	LDMUL_NORMALIZE
		mul	A_NUMBER.mantissa+2
		add	di,ax
		adc	bx,dx
		adc	cx,0
		adc	si,0
		mov	ax,B_NUMBER.mantissa+6
		mul	A_NUMBER.mantissa+4
		add	bx,ax
		adc	cx,dx
		adc	si,0
		mov	ax,B_NUMBER.mantissa+6
		mul	A_NUMBER.mantissa+6
		add	cx,ax
		adc	si,dx
LDMUL_NORMALIZE:
		mov	dx,si
		xchg	ax,di
		pop	si
		mov	di,A_NUMBER.exponent
		or	dx,dx
		js	LDMUL_ROUND
		dec	di
		shl	si,1
		rcl	ax,1
		rcl	bx,1
		rcl	cx,1
		rcl	dx,1
LDMUL_ROUND:
		shl	si,1
		adc	ax,0
		adc	bx,0
		adc	cx,0
		adc	dx,0
		jnc	LDMUL_CHECK_OVERFLOW
		rcr	dx,1
		inc	di
LDMUL_CHECK_OVERFLOW:
		cmp	di,7FFFh
		jc	LDMUL_STORE
		jmp	LDMUL_OVERFLOW
LDMUL_STORE:
		mov	si,di
		les	di,A_ADDRESS
		cld
		stosw
		xchg	ax,bx
		stosw
		xchg	ax,cx
		stosw
		xchg	ax,dx
		stosw
		xchg	ax,si
		shl	ax,1
		or	al,byte ptr A_NUMBER.negative
		ror	ax,1
		stosw
LDMUL_RETURN:
		pop	di
		pop	si
		mov	sp,bp
		pop	bp
		retf	8
RTL_LDOUBLE_MUL	endp

		public	RTL_LDOUBLE_DIV

REST_LOW	equ	<word ptr [bp-2]>	; the word below A's mantissa
QUOTIENT_TOP	equ	<byte ptr [bp-3]>	; the bit above the quotient
A_NUMBER	equ	<[bp-10h]>		; what is left to divide
B_NUMBER	equ	<[bp-1Ch]>
NEGATIVE	equ	<byte ptr [bp-1Eh]>
EXPONENT	equ	<word ptr [bp-20h]>
QUOTIENT	equ	<word ptr [bp-28h]>	; four words
RTL_LDOUBLE_DIV	proc	far
		push	bp
		mov	bp,sp
		sub	sp,28h
		push	si
		push	di
		mov	REST_LOW,0
		push	ds
		lds	si,A_ADDRESS
		lea	di,A_NUMBER
		call	RTL_LDOUBLE_UNPACK
		lds	si,B_ADDRESS
		lea	di,B_NUMBER
		call	RTL_LDOUBLE_UNPACK
		pop	ds
		mov	al,byte ptr A_NUMBER.negative
		xor	al,byte ptr B_NUMBER.negative
		mov	byte ptr NEGATIVE,al
		mov	si,B_NUMBER.exponent
		mov	ax,A_NUMBER.exponent
		cmp	si,7FFFh
		jnc	LDDIV_RESULT_ZERO
		cmp	ax,7FFFh
		jnc	LDDIV_RETURN_A
		or	si,si
		je	LDDIV_INFINITY
		or	ax,ax
		je	LDDIV_RETURN_A
		add	ax,3FFEh
		sub	ax,si
		jc	LDDIV_RESULT_ZERO
		jmp	short LDDIV_DIVIDE
LDDIV_INFINITY:
		mov	dx,7FFFh
		mov	si,8000h
		or	ax,ax
		jne	LDDIV_CLEAR_LOW
LDDIV_DEFAULT_NAN:
		mov	dx,7FFFh
		mov	si,0C000h
		jmp	short LDDIV_CLEAR_LOW
LDDIV_RESULT_ZERO:
		sub	dx,dx
		sub	si,si
		cmp	ax,7FFFh
		je	LDDIV_DEFAULT_NAN
LDDIV_CLEAR_LOW:
		sub	ax,ax
		mov	bx,ax
		mov	cx,ax
		jmp	LDDIV_STORE
LDDIV_RETURN_A:
		les	bx,A_ADDRESS
		and	word ptr es:[bx+8],7FFFh
		test	word ptr NEGATIVE,0FFh
		je	LDDIV_RETURN_A_DONE
		les	bx,A_ADDRESS
		xor	word ptr es:[bx+8],8000h
LDDIV_RETURN_A_DONE:
		jmp	LDDIV_RETURN
LDDIV_DIVIDE:
		mov	EXPONENT,ax
		sub	cx,cx
		mov	dx,A_NUMBER.mantissa+6
		mov	si,B_NUMBER.mantissa+6
		cmp	si,dx
		ja	LDDIV_Q1_ESTIMATE
		sub	dx,si
		inc	cx
LDDIV_Q1_ESTIMATE:
		mov	ax,A_NUMBER.mantissa+4
		div	si
		adc	ax,1
		adc	cl,ch
		mov	QUOTIENT_TOP,cl
		mov	QUOTIENT+6,ax
		push	ax
		mov	ax,B_NUMBER.mantissa
		mov	bx,B_NUMBER.mantissa+2
		jcxz	LDDIV_Q1_MULSUB
		mov	dx,B_NUMBER.mantissa+4
LDDIV_Q1_SUB_LOOP:
		sub	A_NUMBER.mantissa,ax
		sbb	A_NUMBER.mantissa+2,bx
		sbb	A_NUMBER.mantissa+4,dx
		sbb	A_NUMBER.mantissa+6,si
		loop	LDDIV_Q1_SUB_LOOP
LDDIV_Q1_MULSUB:
		pop	si
		mul	si
		mov	REST_LOW,ax
		xchg	ax,dx
		xchg	ax,bx
		mul	si
		add	bx,ax
		adc	cx,dx
		mov	ax,B_NUMBER.mantissa+4
		mul	si
		add	cx,ax
		adc	dx,0
		xchg	ax,dx
		xchg	ax,si
		mul	B_NUMBER.mantissa+6
		add	ax,si
		adc	dx,0
		sub	bx,A_NUMBER.mantissa
		sbb	cx,A_NUMBER.mantissa+2
		sbb	ax,A_NUMBER.mantissa+4
		sbb	dx,A_NUMBER.mantissa+6
		mov	A_NUMBER.mantissa,bx
		mov	A_NUMBER.mantissa+2,cx
		mov	A_NUMBER.mantissa+4,ax
		mov	si,B_NUMBER.mantissa+6
		div	si
		xchg	ax,cx
		div	si
		sub	dx,dx
		stc
		adc	ax,dx
		adc	cx,dx
		sub	dx,ax
		mov	QUOTIENT+4,dx
		sbb	QUOTIENT+6,cx
		sbb	QUOTIENT_TOP,0
		push	ax
		mov	ax,B_NUMBER.mantissa
		mov	bx,B_NUMBER.mantissa+2
		jcxz	LDDIV_Q2_MULSUB
		mov	dx,B_NUMBER.mantissa+4
LDDIV_Q2_SUB_LOOP:
		sub	REST_LOW,ax
		sbb	A_NUMBER.mantissa,bx
		sbb	A_NUMBER.mantissa+2,dx
		sbb	A_NUMBER.mantissa+4,si
		loop	LDDIV_Q2_SUB_LOOP
LDDIV_Q2_MULSUB:
		pop	si
		mul	si
		xchg	ax,dx
		xchg	ax,bx
		mul	si
		add	bx,ax
		adc	cx,dx
		mov	ax,B_NUMBER.mantissa+4
		mul	si
		add	cx,ax
		adc	dx,0
		xchg	ax,dx
		xchg	ax,si
		mul	B_NUMBER.mantissa+6
		add	ax,si
		adc	dx,0
		sub	bx,REST_LOW
		sbb	cx,A_NUMBER.mantissa
		sbb	ax,A_NUMBER.mantissa+2
		sbb	dx,A_NUMBER.mantissa+4
		mov	REST_LOW,bx
		mov	A_NUMBER.mantissa,cx
		mov	A_NUMBER.mantissa+2,ax
		mov	si,B_NUMBER.mantissa+6
		div	si
		xchg	ax,cx
		div	si
		sub	dx,dx
		stc
		adc	ax,dx
		adc	cx,dx
		mov	QUOTIENT+2,ax
		add	QUOTIENT+4,cx
		adc	QUOTIENT+6,dx
		adc	QUOTIENT_TOP,dl
		xchg	ax,si
		mov	dx,B_NUMBER.mantissa+2
		xchg	ax,dx
		mov	bx,B_NUMBER.mantissa+4
		jcxz	LDDIV_Q3_MULSUB
LDDIV_Q3_SUB_LOOP:
		sub	REST_LOW,ax
		sbb	A_NUMBER.mantissa,bx
		sbb	A_NUMBER.mantissa+2,dx
		loop	LDDIV_Q3_SUB_LOOP
LDDIV_Q3_MULSUB:
		mul	si
		xchg	ax,dx
		xchg	ax,bx
		mul	si
		add	bx,ax
		adc	cx,dx
		mov	ax,B_NUMBER.mantissa+6
		mul	si
		add	ax,cx
		adc	dx,0
		mov	cx,bx
		sub	cx,REST_LOW
		sbb	ax,A_NUMBER.mantissa
		sbb	dx,A_NUMBER.mantissa+2
		mov	REST_LOW,cx
		mov	A_NUMBER.mantissa,ax
		mov	si,B_NUMBER.mantissa+6
		div	si
		xchg	ax,cx
		div	si
		sub	dx,dx
		stc
		adc	ax,dx
		adc	cx,dx
		sub	dx,ax
		mov	QUOTIENT,dx
		sbb	QUOTIENT+2,cx
		sbb	QUOTIENT+4,0
		sbb	QUOTIENT+6,0
		sbb	QUOTIENT_TOP,0
		xchg	ax,si
		mov	bx,B_NUMBER.mantissa+4
		xchg	ax,bx
		jcxz	LDDIV_Q4_MULSUB
LDDIV_Q4_SUB_LOOP:
		sub	REST_LOW,ax
		sbb	A_NUMBER.mantissa,bx
		loop	LDDIV_Q4_SUB_LOOP
LDDIV_Q4_MULSUB:
		mul	si
		xchg	ax,dx
		xchg	ax,bx
		mul	si
		add	ax,bx
		adc	dx,cx
		sub	ax,REST_LOW
		sbb	dx,A_NUMBER.mantissa
		shl	ax,1
		rcl	dx,1
		div	B_NUMBER.mantissa+6
		shr	ax,1
		rcr	dh,1			; dh: the bits after the quotient
		sub	bx,bx
		mov	cx,bx
		mov	dl,bl
		mov	si,bx
		add	ax,QUOTIENT
		adc	bx,QUOTIENT+2
		adc	cx,QUOTIENT+4
		adc	si,QUOTIENT+6
		adc	dl,QUOTIENT_TOP
		je	LDDIV_ROUND
		shr	dl,1
		rcr	si,1
		rcr	cx,1
		rcr	bx,1
		rcr	ax,1
		rcr	dh,1
		inc	EXPONENT
LDDIV_ROUND:
		sub	di,di
		add	dh,dh
		adc	ax,di
		adc	bx,di
		adc	cx,di
		adc	si,di
		adc	dl,0
		mov	dx,EXPONENT
		je	LDDIV_CHECK_OVERFLOW			; flags from adc dl,0 (mov keeps them)
		mov	si,8000h
		inc	dx
LDDIV_CHECK_OVERFLOW:
		cmp	dx,7FFFh
		jc	LDDIV_CHECK_AGAIN
		jmp	LDDIV_INFINITY
LDDIV_CHECK_AGAIN:
		cmp	dx,7FFFh		; repeats the test above; never taken
		jc	LDDIV_STORE
		jmp	LDDIV_INFINITY
LDDIV_STORE:
		les	di,A_ADDRESS
		cld
		stosw
		xchg	ax,bx
		stosw
		xchg	ax,cx
		stosw
		xchg	ax,si
		stosw
		xchg	ax,dx
		shl	ax,1
		or	al,byte ptr NEGATIVE
		ror	ax,1
		stosw
LDDIV_RETURN:
		pop	di
		pop	si
		mov	sp,bp
		pop	bp
		ret	8
RTL_LDOUBLE_DIV	endp

CODE9		ends
		end

