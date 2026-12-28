; _EMULATE.INC: what the floating-point emulator's modules share: __emu, and the emulator's registers.

; __emu, the data of the floating-point run-time, which C0 keeps at the bottom of the stack segment.
; It is reached as SS:[__emu.field], or through DS when DS = SS.

emuData		STRUC
emStatus	dw	?	; the emulated 8087's status word
emControl	dw	?	; its control word. For a real one: the exceptions the program wants
emPop		dw	?	; bytes to add to emTop after the instruction
emType		db	?	; __8087: 0 no coprocessor, 1 8087, 2 80287, 3 80387
emProtected	db	?	; __protected
emError		dw	?	; __fperror's error number
emLDT		dw	?	; __LDT
emTop		dw	?	; the emulated stack's top register; the real 8087's trap uses it too
emStackLow	dw	?	; the emulated stack's registers are from here ..
emStackEnd	dw	?	; .. to here
emEnvironment	dw	7 dup (?)	; FSTENV's result in the trap handler
emUser		dd	?	; set to 0 by _fpreset
emSticky	dw	?	; the exceptions so far, of a real 8087
emTemp		dt	?
emTemp2		dw	?	; a status or control word on its way to a register
emSP		dw	?	; the stack pointer at the emulator's entry, after the registers
emMark		dd	?	; from FINIT: 'em', 8775h
emMark2		dw	?	; and 2
		db	?
emAnySign	db	?	; 1: the next store of an integer lets 8000h.. pass
		dd	?
emHandler	dd	?	; the int 2 handler, to jump to for an exception
emuData		ENDS

EMU_REGISTER	equ	12	; bytes of an emulated register
REG_EXPONENT	equ	8	; in a register: after 8 bytes of mantissa its exponent, a word
REG_SIGN	equ	0Ah	; 0 or 1
EMU_STACK	equ	44h	; where the emulated stack is in __emu
EMU_STACK_SIZE	equ	16 * EMU_REGISTER

; a constant as an emulated register has it: the mantissa is a fraction from 1/2 up to 1
emReal		STRUC
erMantissa	dq	0
erExponent	dw	0
erSign		db	0
		db	?
emReal		ENDS
