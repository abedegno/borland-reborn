; DOS functions (INT 21h, AH) that the program calls
DOS_PUTCHAR		equ	2
DOS_PRINT		equ	9
DOS_SET_DTA		equ	1Ah
DOS_SET_VECTOR		equ	25h
DOS_PARSE_NAME		equ	29h		; a file name into an FCB
DOS_SET_DATE		equ	2Bh
DOS_GET_DTA		equ	2Fh
DOS_KEEP		equ	31h		; ends the program and stays resident
DOS_GET_DPB		equ	32h		; a drive's parameter block
DOS_GET_VECTOR		equ	35h
DOS_CREATE		equ	3Ch
DOS_OPEN		equ	3Dh
DOS_CLOSE		equ	3Eh
DOS_READ		equ	3Fh
DOS_WRITE		equ	40h
DOS_SEEK		equ	42h
DOS_IOCTL		equ	44h
DOS_DUP			equ	45h
DOS_ALLOC		equ	48h
DOS_FREE		equ	49h
DOS_SETBLOCK		equ	4Ah		; changes the size of a block of memory
DOS_EXEC		equ	4Bh
DOS_EXIT		equ	4Ch
DOS_EXIT_CODE		equ	4Dh
DOS_SET_PSP		equ	50h
DOS_CURRENT_PSP		equ	51h
DOS_GET_LISTS		equ	52h
DOS_MAKE_PSP		equ	55h		; a PSP made as a child of the current one
DOS_TRUENAME		equ	60h
DOS_GET_PSP		equ	62h
; expanded memory functions (INT 67h, AH)
EMS_GET_FRAME		equ	41h
EMS_PAGE_COUNT		equ	42h
EMS_ALLOC		equ	43h
EMS_MAP			equ	44h
EMS_FREE		equ	45h
; and those of the Virtual Control Program Interface (INT 67h, AX)
VCPI_PRESENT		equ	0DE00h
VCPI_GET_INTERFACE	equ	0DE01h
VCPI_MAX_PAGE		equ	0DE02h
VCPI_PAGE_ADDRESS	equ	0DE06h
VCPI_GET_PIC_BASES	equ	0DE0Ah
VCPI_SWITCH_MODE	equ	0DE0Ch
