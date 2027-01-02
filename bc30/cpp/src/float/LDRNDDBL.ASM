; segment: 17 at 14C0
; in BCC: 2 at 34E2
; opts: /ml
; in the IDE: 64 at 1980
; LDRNDDBL.ASM: void far pascal f(long double far *x): rounds to the precision of double, to the nearest.
; Borland C++ 2.0 cleared bx after the addition and lost its carry.

DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends

CODE11	segment byte public 'CODE'
		assume	cs:CODE11,ds:DGROUP


		public	RTL_LDOUBLE_ROUND_TO_DOUBLE

RTL_LDOUBLE_ROUND_TO_DOUBLE	proc	far
		push	BP
		mov	BP,SP
		push	SI
		push	DI
		push	DS
		lds	SI,[BP+6]
		mov	AX,word ptr [SI+1]
		mov	DH,3
		and	DH,AL
		or	DH,byte ptr [SI]
		jne	short LDRNDDBL_ROUND_UP
		test	AL,8
		je	short LDRNDDBL_TRUNCATE
LDRNDDBL_ROUND_UP:
		sub	BX,BX
		add	AX,4
		jnc	short LDRNDDBL_TRUNCATE
		adc	word ptr [SI+3],BX
		adc	word ptr [SI+5],BX
		adc	byte ptr [SI+7],BL
		jnc	short LDRNDDBL_TRUNCATE
		inc	word ptr [SI+8]
		mov	DI,7FFFh
		and	DI,word ptr [SI+8]
		inc	DI
		jo	short LDRNDDBL_SET_INFINITY
LDRNDDBL_TRUNCATE:
		and	AL,0F8h
		mov	byte ptr [SI],0
		mov	word ptr [SI+1],AX
LDRNDDBL_DONE:
		pop	DS
		jmp	short LDRNDDBL_EPILOGUE
LDRNDDBL_SET_INFINITY:
		mov	word ptr [SI],BX
		mov	word ptr [SI+2],BX
		mov	word ptr [SI+4],BX
		mov	word ptr [SI+6],8000h
		jmp	short LDRNDDBL_DONE
LDRNDDBL_EPILOGUE:
		pop	DI
		pop	SI
		pop	BP
		retf	4
RTL_LDOUBLE_ROUND_TO_DOUBLE	endp
CODE11	ends
		end
