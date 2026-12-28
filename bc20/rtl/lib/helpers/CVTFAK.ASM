; opts: /T
; CVTFAK: stands in for the floating point conversions of printf and scanf when a program does
; not link them: the first %e, %f or %g reports the fault and aborts.
	INCLUDE	RULES.ASI

STDERR		EQU	2
DOS_WRITE	EQU	40h
WORD_LEN	EQU	5		; printMsg, scanMsg
REST_LEN	EQU	39		; restMsg

ExtProc@	abort, __CDECL__

	PUBLIC	__cvtfak	; SCANTOD and the printf modules name it to pull this module in
__cvtfak	EQU	0

IFDEF __HUGE__
	EXTRN	DGROUP@:WORD
ENDIF

Code_Seg@
	ASSUME	DS:DGROUP
printFault:
	mov	dx, OFFSET DGROUP:printMsg
	jmp	SHORT report
scanFault:
	mov	dx, OFFSET DGROUP:scanMsg
report:
IFDEF __HUGE__
	mov	ds, cs:DGROUP@
ENDIF
	mov	cx, WORD_LEN		; match: the data comes last, or the fixups change order
	mov	ah, DOS_WRITE
	mov	bx, STDERR
	int	21h
	mov	cx, REST_LEN
	mov	dx, OFFSET DGROUP:restMsg
	mov	ah, DOS_WRITE
	int	21h
	jmp	NEAR PTR abort@		; match: near in every model; abort never returns
Code_EndS@

; The same tables REALCVT and SCANTOD jump through, all pointing at the fault.
CVT_Seg@
	DW	printFault
CVT_EndS@

SCN_Seg@
	DW	scanFault
	DW	scanFault
	DW	scanFault
SCN_EndS@

Data_Seg@
; Either word is written first, then the rest of the message.
printMsg	DB	'print'
scanMsg		DB	' scan'
restMsg		DB	'f : floating point formats not linked', 0Dh, 0Ah
Data_EndS@
	END
