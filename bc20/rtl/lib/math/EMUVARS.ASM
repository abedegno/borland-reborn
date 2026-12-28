; opts: /T
; library: MATH
; The variables of the 8087 emulator, in the segment that SS holds: with the program's data in the
; small data models, in the stack in the others. lib/include/_MATH.H names those the library reads.

EMU_SIZE	EQU	110h

IFDEF	__SMALL__
NEAR_DATA	EQU	1
ENDIF
IFDEF	__MEDIUM__
NEAR_DATA	EQU	1
ENDIF

IFDEF	NEAR_DATA
_DATA	SEGMENT	PARA PUBLIC 'DATA'
	PUBLIC	__emu
__emu	DB	EMU_SIZE DUP (?)
_DATA	ENDS
ELSE
_STACK	SEGMENT	PARA COMMON 'STACK'
	PUBLIC	__emu
__emu	DB	EMU_SIZE DUP (?)
_STACK	ENDS
ENDIF
	END
