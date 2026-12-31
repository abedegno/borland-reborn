; td286l: 0000
; td286l part: 049C-04C3
; td286l bc30: 0000
; td286l bc30 part: 0486-04AD
; td286l bc30 data: _DATA=0532 _CVTSEG=05EC _SCNSEG=05F0
; td286l data: _DATA=053C _CVTSEG=060A _SCNSEG=060E
; NOFLOAT.ASM: what printf() and scanf() come to in a program that has no floating point: the vectors through which
; they convert such numbers lead here, where a message is written and the program is ended. A module of the library's
; segment of TD286L, the real-mode program in front of TD286.EXE's protected-mode image. Behind it stands __REALCVT,
; the four bytes through which the library reaches the first vector; whether that is a module of its own is not known.
; Inferred: that the module is Turbo C's (no released library was compared), and every name; the vectors' names are
; those that the start-up module has for the two segments.
; The assembler made one pass: the two lengths are defined behind their use, and each left a NOP. Turbo Assembler
; 1.01 gives these bytes.

DOS		EQU	21h
DOS_WRITE	EQU	40h
STDERR		EQU	2

; what the linker adds to a floating point instruction with its wait: `wait / esc 5' becomes INT 39h, for the emulator, as in
; Turbo C's EMU.LIB. SWITREAL.C has two, for the emulator of the program under test. Where Borland's link got it is not known
	PUBLIC	FIDRQQ
FIDRQQ		EQU	5C32h

DGROUP	GROUP	_DATA, _CVTSEG, _SCNSEG
	EXTRN	_abort:FAR

_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT, DS:DGROUP

NoRealCvt	PROC	FAR
	mov	dx, OFFSET DGROUP:PrintMSG
	jmp	SHORT NotLinked
NoRealCvt	ENDP

NoScanTod	PROC	FAR
	mov	dx, OFFSET DGROUP:ScanMSG
NotLinked:
	mov	cx, lgth_Name
	mov	ah, DOS_WRITE
	mov	bx, STDERR
	int	DOS
	mov	cx, lgth_NotLinkedMSG
	mov	dx, OFFSET DGROUP:NotLinkedMSG
	mov	ah, DOS_WRITE
	int	DOS
	jmp	_abort
NoScanTod	ENDP

; converts a floating point number for printf(), through the vector
	PUBLIC	__REALCVT
__REALCVT	PROC	FAR
	jmp	DWORD PTR __RealCvtVector
__REALCVT	ENDP
_TEXT	ENDS

_DATA	SEGMENT	WORD PUBLIC 'DATA'
; "printf" or " scanf", in two pieces that share the f
PrintMSG	DB	'print'
lgth_Name	EQU	$ - PrintMSG
ScanMSG		DB	' scan'
NotLinkedMSG	DB	'f : floating point formats not linked', 13, 10
lgth_NotLinkedMSG	EQU	$ - NotLinkedMSG
_DATA	ENDS

; the vectors, in the segments that the start-up module names. A module with the real conversions puts its own there
_CVTSEG	SEGMENT	WORD PUBLIC 'DATA'
__RealCvtVector	DD	NoRealCvt
_CVTSEG	ENDS

_SCNSEG	SEGMENT	WORD PUBLIC 'DATA'
	DD	NoScanTod
	DD	NoScanTod
	DD	NoScanTod
_SCNSEG	ENDS
	END
