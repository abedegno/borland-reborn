; /* target: seg384 */
; /* opts: /mu */
; Turbo C++ 1.01: the first variables of DGROUP, those of the start code and the heap. In 2.0 bcc/src/data/DGROUP.ASM has them, with the same
; layout as here and not as TCC.EXE 1.01 (bcc/tc101/data/DATA0.ASM)
DGROUP	group	_DATA,_BSS
_BSS	segment word public 'BSS'
	extrn	BSS_CLEAR_END:byte
_BSS	ends
_DATA	segment word public 'DATA'
	public	ACTIVE_HEAP, ERRNO, HEAP_START_SEG, HEAP_END_SEG, _PSP, ENVIRONMENT_SEG, PROGRAM_PSP
ACTIVE_HEAP	label	byte
ERRNO		dw	0,0
HEAP_START_SEG	dw	0,0
HEAP_END_SEG	dw	0,0,0,0,0
_PSP		dw	0
ENVIRONMENT_SEG	dw	0
PROGRAM_PSP	dw	0
		dw	offset DGROUP:BSS_CLEAR_END
		dw	0
_DATA	ends
	end
