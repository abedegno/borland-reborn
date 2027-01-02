; LOADER.INC: the records that the loader's assembler modules share.

; The registers of the task (the protected-mode program) in a call between it and the loader.  A server function finds them in
; `served`, and what it leaves there goes back.  A request that the loader makes of the task is in the same form.  The function or
; the request is in BX.
requestRegisters	STRUC
qAX		DW	0, 0		; each register has four bytes; only the low word is used
qBX		DW	0, 0
qCX		DW	0, 0
qDX		DW	0, 0
qSP		DW	0, 0
qBP		DW	0, 0
qSI		DW	0, 0
qDI		DW	0, 0
		DW	0		; not used
qIP		DW	0
		DW	0		; not used
qCS		DW	0
qDS		DW	0
qSS		DW	0
qES		DW	0
		DW	0, 0		; not used
requestRegisters	ENDS

; the registers of the program that is being debugged, while it is stopped
registers	STRUC
rAX		DW	0
rBX		DW	0
rCX		DW	0
rDX		DW	0
rBP		DW	0
rSI		DW	0
rDI		DW	0
rDS		DW	0
rES		DW	0
rIP		DW	0
rCS		DW	0
rFlags		DW	0
rSP		DW	0
rSS		DW	0
registers	ENDS

; a trap: an INT 3 in the program that is being debugged
trap		STRUC
trapAt		DD	?		; the segment is a stub's for code in an overlay
trapByte	DB	?		; what was there
trapKind	DB	?
trap		ENDS
TRAP_SIZE	EQU	6

INT3_CODE	EQU	0CCh
INT_3F		EQU	3FCDh		; the first word of an overlay's stub, and of its entries while it is not loaded
STUB_LOADED	EQU	10h		; in an overlay's stub: paragraph of the code, 0 when it is not in memory
TRACE_FLAG	EQU	100h
VECTOR_WORDS	EQU	200h		; in the interrupt vectors
WATCHED_VECTORS	EQU	5		; watchedVectors in HOOKS.ASM: for each the vector's place, what was there, the handler
WATCH_OLD	EQU	2

; expected: the interrupt that may stop the program
EXPECT_NONE	EQU	0
EXPECT_TRACE	EQU	1		; INT 1
EXPECT_INT3	EQU	3

; breakFlags
BREAK_PRESSED	EQU	1
BREAK_SEEN	EQU	2		; it has stopped the program, or will
BREAK_END	EQU	80h		; pressed a second time: leaves the program

; A far function of the same segment.  In 3.0 these calls are near ones with the segment on the stack
ifdef	BC30
CALL_FAR	macro	function
	push	cs
	call	near ptr function
	endm
else
CALL_FAR	macro	function
	call	far ptr function
	endm
endif
; and the functions that ask the IDE something: near ones in 2.0
ifdef	BC30
CALL_ASKER	equ	<CALL_FAR>
else
CALL_ASKER	equ	<call>
endif
