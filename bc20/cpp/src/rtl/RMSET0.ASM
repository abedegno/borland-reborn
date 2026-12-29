; /* target: RMSET0 */
; /* opts: /ml */
; The same file as bcc's src/rtl/RMSET0.ASM.
;
; Borland run-time library (hand-written assembly).
; void pascal itoa10(char far *buf, int v): makes v a long and calls the signed
; core RTL_LTOA_CORE; retf 6.

DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends

CODE_40	segment byte public 'CODE'
		assume	cs:CODE_40,ds:DGROUP
		public	RTL_ITOA10

RTL_ITOA10	proc	far
		push	BP
		mov	BP,SP
		push	SI
		push	DI
		push	DS
		les	DI,[BP+6]
		mov	AX,word ptr [BP+0Ah]
		cwd
		call	near ptr $-6Ah	; RTL_LTOA_CORE (RAHELP), in another module: a fixed displacement, no fixup
		pop	DS
		pop	DI
		pop	SI
		pop	BP
		retf	6
RTL_ITOA10	endp
CODE_40	ends
		end
