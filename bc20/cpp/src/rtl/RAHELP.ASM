; /* target: RAHELP */
; /* opts: /ml */
; The same file as bcc's src/rtl/RAHELP.ASM.
;
; Borland run-time library (hand-written assembly).
; Near.  RTL_ULTOA_CORE: unsigned DX:AX to decimal at ES:DI; RTL_LTOA_CORE: signed
; (writes '-' first).

DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends

CODE_40	segment byte public 'CODE'
		assume	cs:CODE_40,ds:DGROUP
		public	RTL_ULTOA_CORE
		public	RTL_LTOA_CORE

RTL_ULTOA_CORE	proc	near
		mov	byte ptr ES:[DI],0
		xor	BP,BP
NEXT_DIGIT:
		mov	BX,AX
		or	BX,DX
		je	short DIGITS_DONE
		push	DI
		call	near ptr $-3Ah	; RTL_ULDIV10, in another module: a fixed displacement, no fixup
		pop	DI
		mov	BX,SI
		add	BL,30h
		mov	word ptr ES:[DI],BX
		inc	DI
		inc	BP
		jmp	short NEXT_DIGIT
DIGITS_DONE:
		or	BP,BP
		jne	short REVERSE_DIGITS
		mov	word ptr ES:[DI],30h
		inc	DI
		inc	BP
REVERSE_DIGITS:
		mov	BX,BP
		sub	DI,BX
		dec	BX
SWAP_PAIR:
		jle	short REVERSED
		mov	AL,byte ptr ES:[DI]
		mov	AH,byte ptr ES:[BX+DI]
		mov	byte ptr ES:[DI],AH
		mov	byte ptr ES:[BX+DI],AL
		inc	DI
		dec	BX
		dec	BX
		jmp	short SWAP_PAIR
REVERSED:
		ret
RTL_ULTOA_CORE	endp

RTL_LTOA_CORE	proc	near
		or	DX,DX
		jns	short NOT_NEGATIVE
		mov	byte ptr ES:[DI],2Dh
		inc	DI
		not	DX
		not	AX
		add	AX,1
		adc	DX,0
NOT_NEGATIVE:
		jmp	short RTL_ULTOA_CORE
RTL_LTOA_CORE	endp
CODE_40	ends
		end
