; opts: /T /e
; library: CWIN
; winmodule30: WINTRANS
; E87TRANS.ASM: sine, logarithm, exponential and their like on the top of the 8087's stack, for the math functions.
; For DOS the emulator does this, on int 3Eh. (_F87FUNC.INC has what is different under BC30.)
	LOCALS
	EMUL
_Windows	EQU	1

sine		EQU	<__f87_Sine>	; the names in _F87FUNC.INC
cosine		EQU	<__f87_Cosine>
tangent		EQU	<__f87_Tangent>
arctangent	EQU	<__f87_ArcTan>
log2		EQU	<__f87_Log2>
log10		EQU	<__f87_Log10>
ln		EQU	<__f87_Log>
exp2		EQU	<__f87_Exp2>
exp10		EQU	<__f87_Exp10>
exp		EQU	<__f87_Exp>

_TEXT	SEGMENT BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT
	PUBLIC	__f87_Sine, __f87_Cosine, __f87_Tangent, __f87_ArcTan
	PUBLIC	__f87_Log2, __f87_Log10, __f87_Log
	PUBLIC	__f87_Exp2, __f87_Exp10, __f87_Exp

	INCLUDE	_F87FUNC.INC
_TEXT	ENDS

_DATA	SEGMENT WORD PUBLIC 'DATA'
_DATA	ENDS
DGROUP	GROUP	_DATA
	END
