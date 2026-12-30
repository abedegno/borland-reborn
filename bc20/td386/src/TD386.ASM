; TD386.EXE and TF386.EXE: they run Turbo Debugger 2.51 and Turbo Profiler 1.11 in virtual-86 mode.
; TPROF is defined for TF386.EXE. BC30 not 0 gives the two programs of Borland C++ 3.0.
;
;	TD386 [-b] [-e<K>] [-f<segment>] [-w] [-h] [-q<IRQ>] [-z] [debugger's options] [program]
;
; TD386 switches the 80386 to protected mode, turns on paging, moves itself to the end of extended
; memory and goes on with DOS as a virtual-86 task. It starts TD.EXE in it. TD asks through INT 0FFh for
; a memory of its own: TD386 copies all conventional memory from its own old place on to extended memory
; and gives the debugger a page table that shows the copy there. The real memory is free for the
; program, which is loaded where TD386 was. Two page tables, one for the program and one for the
; debugger, are changed whenever one hands over to the other: SWITCH_MEMORY.
;
; In real memory only the driver TDH386.SYS stays. It has the code that must run in virtual-86 mode for
; TD386, and it calls TD386 by INT 0FFh too (bc20/tdh386).
;
; All 256 interrupts come to DISPATCH, which passes them on to DOS, the BIOS or the program by hand,
; or to the debugger if that has set a hook. Breakpoints that are too much for the debug registers are
; done with page faults (MON_ARM_BREAKS, PAGE_FAULT, CHECK_INSTRUCTION) and with the I/O permission map.
;
; There are two segments. CODE begins with the start in real mode, whose memory is used again as a
; buffer (FILE_BUFFER). In protected mode CODE and DATA are in the copy and have the same offsets.
; `nosmart' keeps TASM from using the short form of AND, OR and XOR: Borland's file has the long one.

ifndef BC30
BC30		equ	0
endif

	locals
	nosmart
	.386p

IFDEF TPROF
SELF		equ	<'TF386'>
PROGRAM		equ	<'TPROF'>
ELSE
SELF		equ	<'TD386'>
PROGRAM		equ	<'TD'>
ENDIF

CR		equ	13
LF		equ	10

DOS_CLOSE	equ	3Eh		; INT 21h functions
DOS_PRINT	equ	9
DOS_READ_LINE	equ	0Ah
DOS_PUT_CHAR	equ	2
DOS_VERSION	equ	30h
DOS_CREATE	equ	3Ch
DOS_OPEN	equ	3Dh
DOS_READ	equ	3Fh
DOS_WRITE	equ	40h
DOS_SEEK	equ	42h
DOS_IOCTL	equ	44h
DOS_ALLOCATE	equ	48h
DOS_FREE	equ	49h
DOS_EXEC	equ	4Bh
DOS_EXIT	equ	4Ch
DOS_EXIT_CODE	equ	4Dh
DOS_SET_PSP	equ	50h
DOS_GET_PSP	equ	51h
DOS_LIST_OF_LISTS equ	52h
DOS_MAKE_PSP	equ	55h
DEVICE_RAW	equ	20h		; DOS_IOCTL: no text mode

PSP_MEMORY_END	equ	2		; a program's PSP
PSP_TERMINATE	equ	0Ah
PSP_CTRL_C	equ	0Eh
PSP_ENVIRONMENT	equ	2Ch
PSP_COMMAND_TAIL equ	80h
PSP_FILES	equ	20		; so many files can be open
STANDARD_FILES	equ	5

BLOCK_LAST	equ	'Z'		; a memory control block
BLOCK_OWNER	equ	1
BLOCK_SIZE	equ	3

XMS_CHECK	equ	4300h		; INT 2Fh
XMS_PRESENT	equ	80h
XMS_GET_ENTRY	equ	4310h
XMS_QUERY_A20	equ	7		; functions of the XMS driver
XMS_QUERY_FREE	equ	8
XMS_ALLOCATE	equ	9
XMS_FREE	equ	0Ah
XMS_LOCK	equ	0Ch
XMS_UNLOCK	equ	0Dh
XMS_VDISK	equ	81h		; error: VDISK uses the memory

BIOS_BLOCK_MOVE	equ	87h		; INT 15h
BIOS_EXTENDED_SIZE equ	88h
BIOS_SHIFTS	equ	417h		; the state of the shift keys
ROM_SEGMENT	equ	0FFFFh
MODEL_BYTE	equ	0Eh
MODEL_PS2_386	equ	0F8h
VIDEO_SEGMENT	equ	0A000h
VIDEO_PAGE	equ	0A0h		; its number as a page of 4K

EMS_STATUS	equ	40h		; INT 67h
EMS_SAVE_MAP	equ	47h
EMS_RESTORE_MAP	equ	48h
EMS_BAD_FUNCTION equ	84h		; errors
EMS_NO_HANDLES	equ	85h
EMS_HANDLES_COUNT equ	10
EMS_FRAME_ENTRIES equ	16		; page table entries for the 64K of the page frame
EMS_PAGE_SHIFT	equ	14		; a page of 16K

PIC_1		equ	20h		; the interrupt controller
PIC_1_MASK	equ	21h
PIC_END		equ	20h
MASK_TIMER	equ	1
MASK_KEYBOARD	equ	2
MASK_SERIAL	equ	18h
IRQ_0_INTERRUPT	equ	8
IRQ_8_INTERRUPT	equ	70h
WATCHDOG_CONTROL equ	47h		; a PS/2's watchdog timer
WATCHDOG_OFF	equ	10h
KBC_DATA	equ	60h		; the keyboard controller
KBC_COMMAND	equ	64h
KBC_BUSY	equ	2
KBC_WRITE_OUTPUT equ	0D1h
KBC_A20_ON	equ	0DFh
KEYBOARD_ACKNOWLEDGE equ 80h		; PORT_B
PORT_B		equ	61h
PORT_B_RESET_TIMER equ	80h
CMOS_INDEX	equ	70h
CMOS_NMI_OFF	equ	80h
PS2_PORT_A	equ	92h
PS2_A20		equ	2

SCAN_CTRL	equ	1Dh		; scan codes
SCAN_LEFT_SHIFT	equ	2Ah
SCAN_RIGHT_SHIFT equ	36h
SCAN_ALT	equ	38h
SCAN_DEL	equ	53h
KEY_RELEASED	equ	80h
SHIFT_RIGHT	equ	1		; SHIFTS_DOWN, BREAK_SHIFTS: as in the BIOS's byte
SHIFT_LEFT	equ	2
SHIFT_CTRL	equ	4
SHIFT_ALT	equ	8

ERROR_COLOR	equ	0Eh

; ---- the processor ----

FLAGS_286	equ	7000h		; NT and IOPL
FLAG_CARRY	equ	1
TF_HIGH		equ	1		; the trap flag, the interrupt flag and the I/O privilege level in
IF_HIGH		equ	2		;   the flags' second byte
IOPL_HIGH	equ	30h
EFLAGS_IOPL	equ	3000h
EFLAGS_V86	equ	20000h
CR0_PROTECTED	equ	1
CR0_FLAGS	equ	1Fh
CR0_PAGING	equ	80000000h
DR6_SINGLE_STEP	equ	4000h

EXC_DEBUG	equ	1		; exceptions
EXC_BREAKPOINT	equ	3
EXC_INVALID_OPCODE equ	6
EXC_DOUBLE_FAULT equ	8
EXC_BAD_TASK	equ	0Ah
EXC_PROTECTION	equ	0Dh
EXC_PAGE_FAULT	equ	0Eh
FAULT_WRITE	equ	2		; a page fault's error code

PAGE_SIZE	equ	1000h
PAGE_PRESENT	equ	1		; page table entries
PAGE_WRITABLE	equ	2
PAGE_USER	equ	4
PAGE_OPEN	equ	PAGE_PRESENT+PAGE_WRITABLE+PAGE_USER
LINEAR_TABLES	equ	4		; page tables of PROGRAM_TABLE: 4 MB each
ONE_MEGABYTE	equ	100000h

OPERAND_SIZE	equ	66h		; prefixes and opcodes
ADDRESS_SIZE	equ	67h
OP_SEGMENT_ES	equ	26h
OP_SEGMENT_FS	equ	64h
OP_REP		equ	0F3h
OP_EXTENDED	equ	0Fh
OP_PUSHF	equ	9Ch
OP_POPF		equ	9Dh
OP_INT		equ	0CDh
OP_INT_6	equ	6CDh		; `int 6' as a word
OP_IRET		equ	0CFh
OP_CLI		equ	0FAh
OP_STI		equ	0FBh
OP_WORD		equ	1		; the lowest bit of many opcodes: not a byte
OP_LOADALL_REP_MOVSW equ 0A5F3050Fh
LOADALL_TABLE	equ	800h
LONGEST_INSTRUCTION equ	20
MOD_BITS	equ	0C0h		; the byte after the opcode
MOD_BYTE	equ	40h
REG_BITS	equ	38h

; A segment descriptor
DESCRIPTOR	struc
DS_LIMIT	dw	?
DS_BASE		dw	?
DS_BASE_16	db	?
DS_ACCESS	db	0
DS_LIMIT_16	db	0		; IN_PAGES: the limit counts pages of 4K
DS_BASE_24	db	0
DESCRIPTOR	ends

DATA_SEGMENT	equ	92h		; DS_ACCESS
CODE_SEGMENT	equ	9Ah
TASK_SEGMENT	equ	89h
IN_PAGES	equ	80h
INTERRUPT_GATE	equ	0EE00h		; a 386 interrupt gate for all privilege levels

SEL_GDT		equ	0		; selectors
SEL_REAL_DATA	equ	8		; DATA and CODE where DOS has loaded them
SEL_REAL_CODE	equ	10h
SEL_DATA	equ	18h		; and in the copy
SEL_CODE	equ	20h
SEL_WORK_1	equ	28h		; the debugger's DS
SEL_WORK_2	equ	30h		; the program's PSP
SEL_COLOR	equ	38h		; the screens
SEL_MONO	equ	40h
SEL_VECTORS	equ	48h		; the interrupt vectors
SEL_MEMORY	equ	50h		; all memory, from 0
SEL_DRIVER	equ	58h		; TDH386.SYS
SEL_BLOCK_HEADER equ	60h		; the memory control block that SWITCH_MEMORY changes
SEL_FROM	equ	68h		; for copies
SEL_TO		equ	70h
SEL_TASK	equ	78h
SEL_VECTOR_COPY	equ	80h

; What LGDT, LIDT and SIDT use
TABLE_POINTER	struc
PT_LIMIT	dw	0
PT_BASE		dd	0
TABLE_POINTER	ends

; The task state. The processor only uses the ring 0 stack in it, and the I/O permission map.
TASK	struc
TS_LINK		dd	?
TS_ESP0		dd	?
TS_SS0		dd	?
		dd	4 dup (?)	; rings 1 and 2
TS_CR3		dd	?
TS_REGISTERS	dd	16 dup (?)	; EIP, EFLAGS, the registers
TS_LDT		dd	?
TS_TRAP		dw	?
TS_IO_MAP	dw	?
TASK	ends

IO_MAP_SIZE	equ	2000h		; a bit for each port

; What an interrupt in virtual-86 mode pushes on the ring 0 stack, after the PUSH EBP of DISPATCH
FRAME	struc
FR_EBP		dd	?
FR_EIP		dd	?
FR_CS		dd	?
FR_EFLAGS	dd	?
FR_ESP		dd	?
FR_SS		dd	?
FR_ES		dd	?
FR_DS		dd	?
FR_FS		dd	?
FR_GS		dd	?
FRAME	ends

INTERRUPT_FRAME	equ	6		; what it pushes in real mode
BREAK_FRAME	equ	12		; for the debugger's break routine: a number, AX, IP, CS, flags
DRIVER_FRAME	equ	12		; the driver's INT_1: EBX, AX, IP, CS, flags

; ---- the driver ----

MONITOR_INTERRUPT equ	0FFh		; our functions, for the driver and the debugger
MONITOR_SIZE	equ	10000h		; memory that TD386 needs before the debugger's
FPU_STATE_SIZE	equ	108		; what FNSAVE writes with 32-bit operands
FPU_SAVE	equ	36h		; the second byte of FNSAVE and FRSTOR
FPU_RESTORE	equ	26h
PATH_SIZE	equ	80
REQUEST_SIZE	equ	1Ch

; The debugger's request for a breakpoint, as TDH386.SYS gets it
HARDWARE_REQUEST	struc
RQ_COMMAND	db	0
RQ_ACCESS	db	0		; 0 reads, 1 writes, 2 both, 3 to 5 the same for ports, 6 execution
RQ_ADDRESS_MATCH	db	0	; MATCH_...
RQ_ADDRESS	dd	0		; linear addresses
RQ_ADDRESS_END	dd	0
RQ_PASS_COUNT	dw	0
		dw	0
RQ_DATA_MATCH	db	0		; MATCH_...
RQ_DATA		dd	0
RQ_DATA_END	dd	0
RQ_DATA_MASK	dd	0
HARDWARE_REQUEST	ends

RQ_INTERFACE	equ	8		; RQ_COMMAND: tell where INTERFACE is
MATCH_ANY	equ	0
RP_NOT_POSSIBLE	equ	3		; answers
RP_NO_MORE	equ	4
FIRST_MONITOR_HANDLE equ 10

; The parameters for DOS_EXEC
EXEC_BLOCK	struc
EX_ENVIRONMENT	dw	0
EX_TAIL		dw	0, 0
EX_FCB_1	dw	0, 0
EX_FCB_2	dw	0, 0
EX_STACK	dw	0, 0		; where DOS puts the program's SS:SP and CS:IP
EX_START	dw	0, 0
EXEC_BLOCK	ends
EXEC_BLOCK_SIZE	equ	size EXEC_BLOCK

; ---- our own ----

SIGNATURE_WORDS	equ	4
OPTION_WORDS	equ	5
FILE_BUFFER_SIZE equ	800h
STUB_SIZE	equ	4
STUB_SHIFT	equ	2

BUSY_WRITING	equ	1		; BUSY: DISPATCH writes to the program's stack
BUSY_PAGE_FAULT	equ	2		; and a breakpoint of this kind was there
BUSY_DEBUG	equ	4

ACCESS_READ	equ	1		; what a breakpoint watches
ACCESS_WRITE	equ	2
ACCESS_EXECUTE	equ	4
ACCESS_IN	equ	8
ACCESS_OUT	equ	10h

PX_OPERAND	equ	1		; PROTECTION_FAULT: the prefixes in BH
PX_ADDRESS	equ	2
PX_REP		equ	4
PX_OUT		equ	8		; OUTS

; A breakpoint
BREAK	struc
BK_USED		db	0
BK_ACCESS	db	0
BK_ADDRESS_MATCH	db	0
BK_DATA_MATCH	db	0		; MATCH_ANY: BK_LOW to BK_MASK are not used
BK_NUMBER	db	0		; the debug register's, or NO_NUMBER when it is done here
		db	0
BK_FROM		dd	0
BK_TO		dd	0		; the first address behind it
BK_LOW		dd	0
BK_HIGH		dd	0
BK_MASK		dd	0
BREAK	ends

MAX_BREAKS	equ	32
NO_NUMBER	equ	0FFh
CHANGED_PAGE_SIZE equ	3		; an entry of CHANGED_PAGES
INSTRUCTION_SIZE equ	20

; What an opcode does with the memory
OPCODE	struc
OP_STACK	db	0		; PUSH_... and POP_...
OP_IMMEDIATE	db	0		; bytes that follow, IMMEDIATE_GROWS: 2 more for a 32-bit operand
OP_MEMORY	db	0		; the operand: R_, W_, RW_...; or SP_... when OP_SPECIAL is 1
OP_SPECIAL	db	0
OPCODE	ends

IS_GROUP	equ	0FFh		; OP_STACK

OPCODE_GROUP	struc
		dw	IS_GROUP*101h
		dw	?		; the table for the middle bits of the next byte
OPCODE_GROUP	ends

IMMEDIATE_GROWS	equ	80h
NONE		equ	0

; OP_MEMORY: ACCESS_... in the lowest two bits, the size in the next four, and in the last two how many
; bytes more a 32-bit operand has (GROWS_2)
GROWS_2		equ	2*40h
BYTE_NO_ACCESS	equ	1*4		; LEA, which touches nothing
R_BYTE		equ	1*4+ACCESS_READ
W_BYTE		equ	1*4+ACCESS_WRITE
RW_BYTE		equ	1*4+ACCESS_READ+ACCESS_WRITE
R_WORD		equ	2*4+ACCESS_READ	; always a word
W_WORD		equ	2*4+ACCESS_WRITE
RW_WORD		equ	2*4+ACCESS_READ+ACCESS_WRITE
R_VAR		equ	GROWS_2+R_WORD	; a word or a dword
W_VAR		equ	GROWS_2+W_WORD
RW_VAR		equ	GROWS_2+RW_WORD
R_FAR		equ	GROWS_2+4*4+ACCESS_READ
R_QUAD		equ	8*4+ACCESS_READ	; LGDT and the like
W_QUAD		equ	8*4+ACCESS_WRITE

; OP_STACK: the same, but the size counts words, and the last two bits choose one of SIZE_ROUTINES
PLUS_2		equ	1*40h
TIMES_2		equ	2*40h
PUSH_1		equ	PLUS_2+1*4+ACCESS_WRITE
PUSH_2		equ	PLUS_2+2*4+ACCESS_WRITE
PUSH_4		equ	PLUS_2+4*4+ACCESS_WRITE
POP_1		equ	PLUS_2+1*4+ACCESS_READ
POP_2		equ	PLUS_2+2*4+ACCESS_READ
PUSH_3X		equ	TIMES_2+3*4+ACCESS_WRITE
POP_3X		equ	TIMES_2+3*4+ACCESS_READ
PUSH_8X		equ	TIMES_2+8*4+ACCESS_WRITE
POP_8X		equ	TIMES_2+8*4+ACCESS_READ

; OP_MEMORY with OP_SPECIAL: a place in SPECIAL_ROUTINES
SP_LOAD_AL         equ	0
SP_LOAD_AX         equ	2
SP_STORE_AL        equ	4
SP_STORE_AX        equ	6
SP_TRANSLATE       equ	8
SP_FPU_OPERAND     equ	0Ah
SP_ENTER_FRAMES    equ	0Ch
SP_LEAVE_FRAME     equ	0Eh
SP_NOT_USED_1      equ	10h
SP_NOT_USED_2      equ	12h
SP_COMPARE_STRING  equ	14h
SP_STORE_STRING    equ	16h
SP_LOAD_STRING     equ	18h
SP_MOVE_STRING     equ	1Ah
SP_SCAN_STRING     equ	1Ch

; What a coprocessor instruction does with the memory
FPU_ACCESS	struc
FP_SIZE		dw	0
FP_ACCESS	dw	0		; ACCESS_...
FPU_ACCESS	ends

FPU_ENVIRONMENT	equ	14		; FNSTENV; 14 more for FNSTENV and FNSAVE with a 32-bit operand
FPU_STATE_16	equ	94

CODE	segment	para public use16 'CODE'	; (CODE comes first in the file)
CODE	ends

DATA	segment	para public use16 'DATA'

; 0: not used, holds the address for LGDT
GDT	DESCRIPTOR <GDT_SIZE-1, offset GDT>
	DESCRIPTOR <-1, 0, 0, DATA_SEGMENT>				; SEL_REAL_DATA
	DESCRIPTOR <-1, 0, 0, CODE_SEGMENT>				; SEL_REAL_CODE
	DESCRIPTOR <-1, 0, 0, DATA_SEGMENT>				; SEL_DATA
	DESCRIPTOR <-1, 0, 0, CODE_SEGMENT>				; SEL_CODE
	DESCRIPTOR <-1, 0, 0, DATA_SEGMENT>				; SEL_WORK_1
	DESCRIPTOR <-1, 0, 0, DATA_SEGMENT>				; SEL_WORK_2
	DESCRIPTOR <1ADFh, 8000h, 0Bh, DATA_SEGMENT>			; SEL_COLOR
	DESCRIPTOR <1ADFh, 0, 0Bh, DATA_SEGMENT>				; SEL_MONO
	DESCRIPTOR <0FFh*4-1, 0, 0, DATA_SEGMENT>			; SEL_VECTORS (without INT 0FFh)
	DESCRIPTOR <-1, 0, 0, DATA_SEGMENT, IN_PAGES>			; SEL_MEMORY: all
	DESCRIPTOR <-1, 0, 0, DATA_SEGMENT>				; SEL_DRIVER
	DESCRIPTOR <0Fh, 0, 0, DATA_SEGMENT>				; SEL_BLOCK_HEADER
	DESCRIPTOR <-1, 0, 0, DATA_SEGMENT, IN_PAGES>			; SEL_FROM
	DESCRIPTOR <-1, 0, 0, DATA_SEGMENT, IN_PAGES>			; SEL_TO
	DESCRIPTOR <size TASK+IO_MAP_SIZE, offset TASK_STATE, 0, TASK_SEGMENT> ; SEL_TASK
	DESCRIPTOR <101h*4, offset VECTOR_COPY, 0, DATA_SEGMENT>		; SEL_VECTOR_COPY
GDT_SIZE	equ	$-GDT

IDT_POINTER	TABLE_POINTER <256*8-1, offset IDT>
REAL_IDT	TABLE_POINTER <>	; what real mode had: the interrupt table,
REAL_CR0	dd	0
REAL_CR3	dd	0
MONITOR_SS	dw	0		; (also the stack of an error, for SHOW_ERROR)
MONITOR_ESP	dd	0
VIRTUAL_MODE	dw	0		; 1: in virtual-86 mode; 0: in the monitor
IS_PS2	dw	0			; not 0: a PS/2 with an 80386, for A20
OLD_PORT_B	db	0
MEMORY_IS_SPLIT	db	0		; MON_SPLIT_MEMORY has been called
	db	0
DEBUGGER_RUNS	db	1		; 1: the debugger is running, 0: the program
	db	0
PROGRAM_MAPPED	db	1		; 0: DEBUGGER_TABLE is in use, 1: PROGRAM_TABLE
	db	0
PROGRAM_SS	dw	0
PROGRAM_ESP	dd	0
DEBUGGER_SS	dw	0
DEBUGGER_ESP	dd	0
DEBUGGER_ESP_0	dd	0		; (not used)
	db	0, 0, 0

IDT	label	byte
	STUB = 0
	rept	256
	dw	STUBS+STUB*STUB_SIZE, SEL_CODE, INTERRUPT_GATE, 0
	STUB = STUB+1
	endm

if BC30
BANNER	db	SELF, ' Virtual-86 Driver v3.0 Copyright (c) 1988, 1991 Borland International', CR, LF, '$'
else
BANNER	db	SELF, ' Virtual-86 Driver v2.51 Copyright (c) 1988, 1991 Borland International', CR, LF, '$'
endif
ALREADY_VIRTUAL	db	CR, LF
	db	'Cannot run ', SELF, ': processor is already in V8086 mode.', CR, LF, 0
	db	'$'
XMS_CONFLICT	db	SELF, ' error: XMS/VDISK incompatable.', CR, LF
XMS_NO_MEMORY	db	SELF, ' error: XMS memory allocation error.', CR, LF, '$'
XMS_ENTRY	dd	0
XMS_HANDLE	dw	0
if BC30
A20_WAS_ON	db	0
endif
DEBUGGER_NAME	db	PROGRAM, '.EXE', 0
DEBUGGER_NAME_SIZE	equ	$-DEBUGGER_NAME
DEBUGGER_SWITCH	db	'-ye0 '		; always the debugger's first option
DEBUGGER_SWITCH_SIZE	equ	$-DEBUGGER_SWITCH

; Segments in the file, from which the sizes come
DATA_AT	dw	DATA
START_AT	dw	CODE
END_AT	dw	STACK_SEGMENT
COPY_DATA_ADDRESS	dd	0	; of DATA in the copy
ENVIRONMENT	dw	0
OWN_NAME	db	SELF, '.EXE', 0	; for DOS 2, which does not tell it
NO_A20	db	SELF, " error: can't enable the A20 address line", CR, LF, '$'
NO_EXTENDED_MEMORY	db	SELF, ' error: not enough Extended Memory available', CR, LF, '$'
NO_DEBUGGER	db	SELF, " error: can't find ", PROGRAM, ".EXE", CR, LF, '$'
WRONG_CPU	db	SELF, ' error: wrong CPU type (not a 80386)', CR, LF, '$'
INVALID_SWITCH	db	SELF, ' error: invalid switch value', CR, LF, '$'
HELP_TEXT	db	LF
	db	'Syntax:  ', SELF, ' [', SELF, '_options] [', PROGRAM, '_options] [program [arguments]]'
	db	CR, LF
	db	LF
	db	SELF, ' options:', CR, LF
	db	LF
	db	'  -B       Allow break even when interrupts are disabled', CR, LF
	db	'  -E####   Specify amount of Extended Memory (in K) used by other programs', CR, LF
	db	'           (such as VDISK/E)', CR, LF
	db	'  -F####   Set page frame segment (in hex) for EMS emulation (e.g. D000)', CR, LF
	db	'  -H,-?    Display this help screen', CR, LF
	db	'  -W       Modify ', SELF, '.EXE with new values for -B, -E, and -F', CR, LF
	db	LF
	db	'$'
CANNOT_CREATE	db	SELF, ' error: cannot open/create new program file', CR, LF, '$'
CANNOT_READ	db	SELF, ' error: cannot read old program file', CR, LF, '$'
CANNOT_WRITE	db	SELF, ' error: cannot write new program file', CR, LF, '$'
WRONG_PROGRAM	db	SELF, ' error: program file corrupted or wrong version', CR, LF, '$'
CANNOT_OPEN	db	SELF, " error: cannot open original program file '$"
CLOSING_QUOTE	db	"'$", CR, LF
NEW_LINE	db	CR, LF, '$'

; WRITE_OPTIONS looks for these four words in TD386.EXE and changes the options after them.
	align	16
SIGNATURE	dw	1234h
	db	'V8086 '
OTHERS_END	dd	100000h		; -e: extended memory from here to COPIES_END is TD386's
EMS_FRAME_SEGMENT	dw	0	; -f
PROGRAM_BREAKS	db	0		; -z: INT 1 and 3 go to the program once it has set their vectors
KEEP_INTERRUPTS	db	0		; -b: CLI in the program does not stop interrupts
DEBUGGER_IRQS	dw	0		; -q: a bit for each request

; Where the copies are: addresses, and divided by 16
COPY_AT	dd	2A000h			; of TD386
COPY_ADDRESS	dd	2A0000h
DEBUGGER_AT	dd	2B000h		; of the conventional memory, for the debugger
DEBUGGER_ADDRESS	dd	2B0000h
CONVENTIONAL_END	dd	0A0000h
COPIES_END	dd	0
DEBUGGER_READY	db	0		; the program has been started at least once
DEVICE_NAME	db	'TDHDEBUG', 0
INTERFACE_ADDRESS	dw	0	; the driver's INTERFACE
DRIVER_SEGMENT	dw	0
CANNOT_EXECUTE	db	CR, LF
	db	SELF, " error: couldn't execute '", 0
CANNOT_EXECUTE_END	db	"'", CR, LF, 0
WRONG_DEBUGGER	db	CR, LF
	db	SELF, " error: '", 0
WRONG_DEBUGGER_END	db	"' is corrupt or wrong version", CR, LF, 0
PATH_NAME	db	'PATH='
PATH_NAME_SIZE	equ	$-PATH_NAME
COMSPEC_NAME	db	'COMSPEC='
COMSPEC_NAME_SIZE	equ	$-COMSPEC_NAME
SHELL_PATH	db	80 dup (0)
SHELL_PATH_END	dw	0		; 0: there is no COMSPEC
EMPTY_PATH	db	0
PROGRAM_NAME	dw	0		; TD386's own path, in the environment; or 0
COMMAND_LINE_END	dw	0
M_SWITCH_SIZE	dw	0		; 3 for "-m ", or 0
MODIFY	dw	0			; -w
OLD_NAME	dw	0		; the file to copy: offset and segment
	dw	0
ASK_NAME	db	'Enter pathname for modified program file [$'
ASK_NAME_END	db	']: $'
BUFFERED_NAME	db	128, 0, 128 dup (0)

EMS_ENTRIES	dw	0		; the page frame in DEBUGGER_TABLE
EMS_START	dd	0
EMS_NEXT	dd	0		; the next free address
EMS_BLOCKS	dd	EMS_HANDLES_COUNT dup (0)	; the address of each handle's memory, or 0
EMS_SIZES	dd	EMS_HANDLES_COUNT dup (0)
EMS_CLOSED	dw	1		; how often the page frame was given to the program
EMS_KEPT_ENTRIES	dd	EMS_FRAME_ENTRIES dup (0)
FIRST_INT_1	dd	-1	; the vectors when the program was loaded
FIRST_INT_3	dd	-1
FORCED_BREAK	dw	0
HOOK_INT_21	dw	1
PROGRAM_IOPL	db	IOPL_HIGH	; or 0 with -b
	db	0
DRIVER_MISSING	db	SELF, ' error: 80386 device driver missing or wrong version', CR, LF, '$'
ENVIRONMENT_LONG	db	SELF, ' error: environment too long; use -e#### switch with TDH386.SYS', CR, LF, '$'
NEW_FILE	dw	0
OLD_FILE	dw	0
BYTES_COPIED	dw	0		; (a long)
	dw	0
BYTES_LEFT	dw	0		; (a long); OPEN_DRIVER uses it as its request
	dw	0
BLOCK_LENGTH	dw	0
	db	0, 0, 0, 0, 0

; The registers when DISPATCH was entered. EDX, ESI and EDI: UNEXPECTED only.
CALLER_EAX	dd	0
CALLER_EBX	dd	0
CALLER_ECX	dd	0
CALLER_EDX	dd	0
CALLER_ESI	dd	0
CALLER_EDI	dd	0
CALLER_EBP	dd	0
KEPT_DX	dw	0
INTERRUPT	dw	0
ERROR_CS	dd	0
ERROR_EIP	dd	0
ERROR_FLAGS	dd	0
ERROR_CODE	dd	0
HAS_ERROR_CODE	dw	0
COLOR_SCREEN	dw	0		; SHOW_ERROR writes to both
	dw	SEL_COLOR
MONO_SCREEN	dw	0
	dw	SEL_MONO
ERROR_TEXT_1	db	'Unexpected interrupt '
AT_NUMBER	db	'## at '
AT_CS	db	'####:'
AT_EIP	db	'######## (flags='
AT_FLAGS	db	'########)  error code = '
AT_ERROR_CODE	db	'########', 0
NO_ERROR_CODE	db	'NONE    '
ERROR_TEXT_2	db	'EAX = '
AT_EAX	db	'######## EBX = '
AT_EBX	db	'######## ECX = '
AT_ECX	db	'######## EDX = '
AT_EDX	db	'########                     ESI = '
AT_ESI	db	'######## EDI = '
AT_EDI	db	'######## EBP = '
AT_EBP	db	'######## stk = '
AT_SS	db	'####:'
AT_ESP	db	'######## Map = '
AT_MAP	db	'##       Stack contents: ', 0
IN_SHELL	dw	0		; not 0: MON_SHELL is running
ERROR_HANDLER	dw	0		; the debugger's: offset and segment
	dw	0
PROGRAM_IRQS_OFF	db	0	; the interrupt mask while the program runs
STEP_IRQS_ON	db	0FFh		; the bits of it that are for a single step only are 0

; For calls into virtual-86 mode
CALL_EAX	dd	0
CALL_EBX	dd	0
CALL_ESI	dd	0
CALL_EDI	dd	0
CALL_EBP	dd	0
CALL_RETURN	dw	0
CALL_IP	dw	0
CALL_CS	dw	0
CALL_ESP	dd	0
CALL_SS	dw	0
BLOCK_HEADER	db	16 dup (0)			; the memory control block that is not mapped now
OTHER_BLOCK_HEADER	db	16 dup (0)
IN_LARGE_CALL	dw	0

MON_FUNCTIONS	dw	MON_SET_DR0, MON_SET_DR1, MON_SET_DR2, MON_SET_DR3	; 0 to 3
	dw	MON_GET_DR6, MON_GET_DR7, MON_SET_DR6, MON_SET_DR7	; 4 to 7
	dw	MON_LOAD_PROGRAM, MON_PEEK, MON_POKE, MON_BAD_B		; 8 to 0Bh
	dw	MON_BAD_C, MON_RUN_PROGRAM, MON_RESUME_PROGRAM, MON_CALL_DONE ; 0Ch to 0Fh
	dw	MON_EXIT, MON_SET_HOOK, MON_CLEAR_HOOK, MON_GET_STACK	; 10h to 13h
	dw	MON_SET_STACK, MON_BAD_15, MON_PROGRAM_ENDED, MON_CTRL_C ; 14h to 17h
	dw	MON_SPLIT_MEMORY, MON_MAKE_PSP, MON_FREE_PSP, MON_DEBUGGER_ENDED ; 18h to 1Bh
	dw	MON_SET_CALL_1, MON_PROGRAM_CALL_1, MON_FREE_MEMORY, MON_SHELL ; 1Ch to 1Fh
	dw	MON_BREAK_HANDLER, MON_ARM_BREAKS, MON_DISARM_BREAKS, MON_ADD_BREAK ; 20h to 23h
	dw	MON_REMOVE_BREAK, MON_BREAK_HIT, MON_USE_HOOKS, MON_FPU_STATE ; 24h to 27h
	dw	MON_SET_ERROR_HANDLER, MON_START_EMS, MON_PROGRAM_EMS, MON_DEBUGGER_EMS ; 28h to 2Bh
	dw	MON_GET_DEBUGGER_AREA, MON_OLD_INTERRUPT, MON_BAD_2E, MON_BREAK ; 2Ch to 2Fh
	dw	MON_SET_BREAK_KEY, MON_RUN_IN_DOS, MON_SET_CALL_2, MON_PROGRAM_CALL_2 ; 30h to 33h
	dw	MON_SET_VECTOR						; 34h
MON_FUNCTIONS_COUNT	equ	($-MON_FUNCTIONS)/2

COPIED_FROM	dw	0		; MON_SPLIT_MEMORY: the first segment that is copied
COPIED_FROM_ADDRESS	dd	0
KEPT_AX	dw	0
PROGRAM_PSP	dw	0
LOAD_PATH	dw	0		; MON_LOAD_PROGRAM's arguments
LOAD_TAIL	dw	0
LOAD_PARAMETERS	dw	0

; Where the debugger goes on (offset and segment): at the end of the program, Ctrl-C, the two calls
ENDED_ROUTINE	dd	0
CTRL_C_ROUTINE	dd	0
CALL_1_ROUTINE	dw	0
	dw	0
CALL_2_ROUTINE	dw	0
	dw	0
CALLED_FROM	dd	0		; the program's address for MON_RESUME_PROGRAM
CALLED_FROM_CS	dw	0
IN_HOOK	dw	0			; 1 while TO_HOOK decides (nobody looks at it)
STEPPING	dw	0		; PAGE_FAULT has set the trap flag
ALL_HOOKS	db	0		; MON_USE_HOOKS
	db	0
DEBUGGER_STARTS	db	1		; until MON_SPLIT_MEMORY: skip invalid opcodes
HOOKS	dd	256 dup (-1)			; the debugger's handlers; -1: none
EMS_FUNCTIONS	dw	EMS_STATUS_OK, EMS_FRAME, EMS_PAGES	; 40h to 42h
	dw	EMS_ALLOCATE, EMS_MAP, EMS_FREE	; 43h to 45h
	dw	EMS_VERSION, EMS_SAVE, EMS_RESTORE	; 46h to 48h
EMS_FUNCTIONS_COUNT	equ	($-EMS_FUNCTIONS)/2
	db	0
KEPT_EBP	dd	0
BUSY	dw	0			; BUSY_...
FRAME_AT	dd	0		; where DISPATCH has put flags, CS and IP
VECTOR_AT	dd	0		; and taken the vector from; -1: from HOOKS
KEPT_DR7	dd	0
	dw	0
PAGES_ARE_OPEN	dw	0
IN_OUT_ROUTINES	dw	DO_IN_BYTE, DO_IN_WORD, DO_OUT_BYTE, DO_OUT_WORD
SEGMENT_FIELDS	dw	FR_ES, FR_CS, FR_SS, FR_DS
INS_ROUTINES	dw	DO_INSB, DO_INSW, DO_INSD
OUTS_ROUTINES	dw	DO_OUTSB, DO_OUTSW, DO_OUTSD
INSTRUCTION_LENGTH	dw	0
SAVED_ECX	dd	0
SAVED_ESI	dd	0
SAVED_EDI	dd	0
STRING_BASE	dd	0		; -1: no segment prefix
; The program's interrupt flag, when CLI and STI come here
VIRTUAL_IF	db	IF_HIGH
WAITING_COUNT	db	0
WAITING_1	db	8 dup (0)			; not 0: the request came while VIRTUAL_IF was 0
WAITING_2	db	8 dup (0)
IS_INT_INSTRUCTION	db	0	; 1: DO_INT, no request
	db	0
SHIFTS_DOWN	db	0		; SHIFT_...
SHIFT_CODES	db	SCAN_CTRL, SCAN_LEFT_SHIFT, SCAN_RIGHT_SHIFT, SCAN_ALT
SHIFT_KEYS	equ	$-SHIFT_CODES
SHIFT_MASKS	db	SHIFT_CTRL, SHIFT_LEFT, SHIFT_RIGHT, SHIFT_ALT
	db	0
ACCESS_BITS	db	ACCESS_READ, ACCESS_WRITE, ACCESS_READ+ACCESS_WRITE	; by RQ_ACCESS
	db	ACCESS_IN, ACCESS_OUT, ACCESS_IN+ACCESS_OUT, ACCESS_EXECUTE
LIMIT_ROUTINES	dw	LIMITS_ANY, LIMITS_EQUAL, LIMITS_NOT_POSSIBLE		; by MATCH_...
	dw	LIMITS_ABOVE, LIMITS_BELOW, LIMITS_NOT_ABOVE
	dw	LIMITS_NOT_BELOW, LIMITS_INSIDE, LIMITS_NOT_POSSIBLE
BREAKS	BREAK	MAX_BREAKS dup (<>)
BREAK_HIT_ROUTINE	dw	0	; the debugger's: offset and segment
	dw	0
WATCHED	db	0			; ACCESS_...: what any breakpoint watches
FAULT_ADDRESS	dd	0
INSTRUCTION_ADDRESS	dd	0
FAULT_CODE	dw	0

; The registers at the page fault, in the order of the processor's numbers
REG_EAX	dd	0
REG_ECX	dd	0
REG_EDX	dd	0
REG_EBX	dd	0
REG_ESP	dd	0
REG_EBP	dd	0
REG_ESI	dd	0
REG_EDI	dd	0
REG_ES	dw	0
REG_CS	dw	0
REG_SS	dw	0
REG_DS	dw	0
REG_FS	dw	0
REG_GS	dw	0
REG_EIP	dd	0
REG_EFLAGS	dd	0
REGISTERS_SIZE	equ	$-REG_EAX
INSTRUCTION	db	INSTRUCTION_SIZE dup (0)
BREAKS_ARMED	dw	0
NEW_LOW	dd	0
NEW_HIGH	dd	0
CHANGED_PAGES_END	dw	CHANGED_PAGES
CHANGED_PAGES_COUNT	dw	0
BIT_MASKS	db	1, 2, 4, 8, 10h, 20h, 40h, 80h
SIZE_MASKS	dd	0FFh, 0FFFFh, 0FFFFFFh, -1

; For DECODE_INSTRUCTION: what each opcode does with the memory (see OPCODE).
OPCODES	label	OPCODE
	OPCODE <NONE, 0, RW_BYTE>	; 00
	OPCODE <NONE, 0, RW_VAR>	; 01
	OPCODE <NONE, 0, R_BYTE>	; 02
	OPCODE <NONE, 0, R_VAR>	; 03
	OPCODE <NONE, 1>	; 04
	OPCODE <NONE, IMMEDIATE_GROWS+2>	; 05
	OPCODE <PUSH_1>	; 06
	OPCODE <POP_1>	; 07
	OPCODE <NONE, 0, RW_BYTE>	; 08
	OPCODE <NONE, 0, RW_VAR>	; 09
	OPCODE <NONE, 0, R_BYTE>	; 0A
	OPCODE <NONE, 0, R_VAR>	; 0B
	OPCODE <NONE, 1>	; 0C
	OPCODE <NONE, IMMEDIATE_GROWS+2>	; 0D
	OPCODE <PUSH_1>	; 0E
	OPCODE <>	; 0F
	OPCODE <NONE, 0, RW_BYTE>	; 10
	OPCODE <NONE, 0, RW_VAR>	; 11
	OPCODE <NONE, 0, R_BYTE>	; 12
	OPCODE <NONE, 0, R_VAR>	; 13
	OPCODE <NONE, 1>	; 14
	OPCODE <NONE, IMMEDIATE_GROWS+2>	; 15
	OPCODE <PUSH_1>	; 16
	OPCODE <POP_1>	; 17
	OPCODE <NONE, 0, RW_BYTE>	; 18
	OPCODE <NONE, 0, RW_VAR>	; 19
	OPCODE <NONE, 0, R_BYTE>	; 1A
	OPCODE <NONE, 0, R_VAR>	; 1B
	OPCODE <NONE, 1>	; 1C
	OPCODE <NONE, IMMEDIATE_GROWS+2>	; 1D
	OPCODE <PUSH_1>	; 1E
	OPCODE <POP_1>	; 1F
	OPCODE <NONE, 0, RW_BYTE>	; 20
	OPCODE <NONE, 0, RW_VAR>	; 21
	OPCODE <NONE, 0, R_BYTE>	; 22
	OPCODE <NONE, 0, R_VAR>	; 23
	OPCODE <NONE, 1>	; 24
	OPCODE <NONE, IMMEDIATE_GROWS+2>	; 25
	OPCODE 2 dup (<>)	; 26 to 27
	OPCODE <NONE, 0, RW_BYTE>	; 28
	OPCODE <NONE, 0, RW_VAR>	; 29
	OPCODE <NONE, 0, R_BYTE>	; 2A
	OPCODE <NONE, 0, R_VAR>	; 2B
	OPCODE <NONE, 1>	; 2C
	OPCODE <NONE, IMMEDIATE_GROWS+2>	; 2D
	OPCODE 2 dup (<>)	; 2E to 2F
	OPCODE <NONE, 0, RW_BYTE>	; 30
	OPCODE <NONE, 0, RW_VAR>	; 31
	OPCODE <NONE, 0, R_BYTE>	; 32
	OPCODE <NONE, 0, R_VAR>	; 33
	OPCODE <NONE, 1>	; 34
	OPCODE <NONE, IMMEDIATE_GROWS+2>	; 35
	OPCODE 2 dup (<>)	; 36 to 37
	OPCODE <NONE, 0, R_BYTE>	; 38
	OPCODE <NONE, 0, R_VAR>	; 39
	OPCODE <NONE, 0, R_BYTE>	; 3A
	OPCODE <NONE, 0, R_VAR>	; 3B
	OPCODE <NONE, 1>	; 3C
	OPCODE <NONE, IMMEDIATE_GROWS+2>	; 3D
	OPCODE 18 dup (<>)	; 3E to 4F
	OPCODE 8 dup (<PUSH_1>)	; 50 to 57
	OPCODE 8 dup (<POP_1>)	; 58 to 5F
	OPCODE <PUSH_8X>	; 60
	OPCODE <POP_8X>	; 61
	OPCODE <>	; 62
	OPCODE <NONE, 0, RW_WORD>	; 63
	OPCODE 4 dup (<>)	; 64 to 67
	OPCODE <PUSH_1, IMMEDIATE_GROWS+2>	; 68
	OPCODE <NONE, IMMEDIATE_GROWS+2, R_VAR>	; 69
	OPCODE <PUSH_1, 1>	; 6A
	OPCODE <NONE, 1, R_VAR>	; 6B
	OPCODE 2 dup (<NONE, 0, SP_STORE_STRING, 1>)	; 6C to 6D
	OPCODE 2 dup (<NONE, 0, SP_LOAD_STRING, 1>)	; 6E to 6F
	OPCODE 16 dup (<NONE, 1>)	; 70 to 7F
	OPCODE_GROUP <, GROUP_80>	; 80
	OPCODE_GROUP <, GROUP_81>	; 81
	OPCODE <>	; 82
	OPCODE_GROUP <, GROUP_83>	; 83
	OPCODE <NONE, 0, R_BYTE>	; 84
	OPCODE <NONE, 0, R_VAR>	; 85
	OPCODE <NONE, 0, R_BYTE>	; 86
	OPCODE <NONE, 0, R_VAR>	; 87
	OPCODE <NONE, 0, W_BYTE>	; 88
	OPCODE <NONE, 0, W_VAR>	; 89
	OPCODE <NONE, 0, R_BYTE>	; 8A
	OPCODE <NONE, 0, R_VAR>	; 8B
	OPCODE <NONE, 0, W_WORD>	; 8C
	OPCODE <NONE, 0, BYTE_NO_ACCESS>	; 8D
	OPCODE <NONE, 0, R_WORD>	; 8E
	OPCODE <POP_1, 0, W_VAR>	; 8F
	OPCODE 10 dup (<>)	; 90 to 99
	OPCODE <PUSH_4, IMMEDIATE_GROWS+4>	; 9A	bug: a far call pushes two words: PUSH_2
	OPCODE <>	; 9B
	OPCODE <PUSH_1>	; 9C
	OPCODE <POP_1>	; 9D
	OPCODE 2 dup (<>)	; 9E to 9F
	OPCODE <NONE, 0, SP_LOAD_AL, 1>	; A0
	OPCODE <NONE, 0, SP_LOAD_AX, 1>	; A1
	OPCODE <NONE, 0, SP_STORE_AL, 1>	; A2
	OPCODE <NONE, 0, SP_STORE_AX, 1>	; A3
	OPCODE 2 dup (<NONE, 0, SP_MOVE_STRING, 1>)	; A4 to A5
	OPCODE 2 dup (<NONE, 0, SP_COMPARE_STRING, 1>)	; A6 to A7
	OPCODE <NONE, 1>	; A8
	OPCODE <NONE, IMMEDIATE_GROWS+2>	; A9
	OPCODE 2 dup (<NONE, 0, SP_STORE_STRING, 1>)	; AA to AB
	OPCODE 2 dup (<NONE, 0, SP_LOAD_STRING, 1>)	; AC to AD
	OPCODE 2 dup (<NONE, 0, SP_SCAN_STRING, 1>)	; AE to AF
	OPCODE 8 dup (<NONE, 1>)	; B0 to B7
	OPCODE 8 dup (<NONE, IMMEDIATE_GROWS+2>)	; B8 to BF
	OPCODE <NONE, 1, RW_BYTE>	; C0
	OPCODE <NONE, 1, RW_VAR>	; C1
	OPCODE <POP_1, 2>	; C2
	OPCODE <POP_1>	; C3
	OPCODE 2 dup (<NONE, 0, R_FAR>)	; C4 to C5
	OPCODE <NONE, 1, W_BYTE>	; C6
	OPCODE <NONE, IMMEDIATE_GROWS+2, W_VAR>	; C7
	OPCODE <NONE, 0, SP_ENTER_FRAMES, 1>	; C8
	OPCODE <NONE, 0, SP_LEAVE_FRAME, 1>	; C9
	OPCODE <POP_2, 2>	; CA
	OPCODE <POP_2>	; CB
	OPCODE <PUSH_3X>	; CC
	OPCODE <PUSH_3X, 1>	; CD
	OPCODE <>	; CE
	OPCODE <POP_3X>	; CF
	OPCODE <NONE, 0, W_BYTE>	; D0
	OPCODE <NONE, 0, W_VAR>	; D1
	OPCODE <NONE, 0, W_BYTE>	; D2
	OPCODE <NONE, 0, W_VAR>	; D3
	OPCODE 4 dup (<>)	; D4 to D7
	OPCODE 8 dup (<NONE, 0, SP_FPU_OPERAND, 1>)	; D8 to DF
	OPCODE 8 dup (<NONE, 1>)	; E0 to E7
	OPCODE <PUSH_1, IMMEDIATE_GROWS+2>	; E8
	OPCODE <NONE, IMMEDIATE_GROWS+2>	; E9
	OPCODE <NONE, IMMEDIATE_GROWS+4>	; EA
	OPCODE <NONE, 1>	; EB
	OPCODE 10 dup (<>)	; EC to F5
	OPCODE_GROUP <, GROUP_F6>	; F6
	OPCODE_GROUP <, GROUP_F7>	; F7
	OPCODE 6 dup (<>)	; F8 to FD
	OPCODE_GROUP <, GROUP_FE>	; FE
	OPCODE_GROUP <, GROUP_FF>	; FF

EXTENDED_OPCODES	label	OPCODE
	OPCODE_GROUP <, GROUP_0F00>	; 0F 00
	OPCODE_GROUP <, GROUP_0F01>	; 0F 01
	OPCODE 2 dup (<NONE, 0, R_BYTE>)	; 0F 02 to 0F 03
	OPCODE 124 dup (<>)	; 0F 04 to 0F 7F
	OPCODE 16 dup (<NONE, 2>)	; 0F 80 to 0F 8F
	OPCODE 16 dup (<>)	; 0F 90 to 0F 9F
	OPCODE <PUSH_1>	; 0F A0
	OPCODE <POP_1>	; 0F A1
	OPCODE <>	; 0F A2
	OPCODE <NONE, 0, R_VAR>	; 0F A3
	OPCODE <NONE, 1, RW_VAR>	; 0F A4
	OPCODE <NONE, 0, RW_VAR>	; 0F A5
	OPCODE 2 dup (<>)	; 0F A6 to 0F A7
	OPCODE <PUSH_1>	; 0F A8
	OPCODE <POP_1>	; 0F A9
	OPCODE <>	; 0F AA
	OPCODE <NONE, 0, R_VAR>	; 0F AB
	OPCODE <NONE, 1, RW_VAR>	; 0F AC
	OPCODE <NONE, 0, RW_VAR>	; 0F AD
	OPCODE 4 dup (<>)	; 0F AE to 0F B1
	OPCODE <NONE, 0, R_FAR>	; 0F B2
	OPCODE <>	; 0F B3
	OPCODE 2 dup (<NONE, 0, R_FAR>)	; 0F B4 to 0F B5
	OPCODE <NONE, 0, R_BYTE>	; 0F B6
	OPCODE <NONE, 0, R_WORD>	; 0F B7
	OPCODE 2 dup (<>)	; 0F B8 to 0F B9
	OPCODE_GROUP <, GROUP_0FBA>	; 0F BA
	OPCODE <>	; 0F BB
	OPCODE 2 dup (<NONE, 0, R_FAR>)	; 0F BC to 0F BD
	OPCODE <NONE, 0, R_BYTE>	; 0F BE
	OPCODE <NONE, 0, R_WORD>	; 0F BF
	OPCODE 64 dup (<>)	; 0F C0 to 0F FF

GROUP_80	label	OPCODE		; 80
	OPCODE 7 dup (<NONE, 1, RW_BYTE>)	; /0 to /6
	OPCODE <NONE, 1, R_BYTE>	; /7

GROUP_81	label	OPCODE		; 81
	OPCODE 7 dup (<NONE, IMMEDIATE_GROWS+2, RW_VAR>)	; /0 to /6
	OPCODE <NONE, IMMEDIATE_GROWS+2, R_VAR>	; /7

GROUP_83	label	OPCODE		; 83
	OPCODE 7 dup (<NONE, 1, RW_VAR>)	; /0 to /6
	OPCODE <NONE, 1, R_VAR>	; /7

GROUP_F6	label	OPCODE		; F6
	OPCODE <NONE, 1, R_BYTE>	; /0
	OPCODE <>	; /1
	OPCODE 2 dup (<NONE, 0, RW_BYTE>)	; /2 to /3
	OPCODE 4 dup (<NONE, 0, R_BYTE>)	; /4 to /7

GROUP_F7	label	OPCODE		; F7
	OPCODE <NONE, IMMEDIATE_GROWS+2, R_VAR>	; /0
	OPCODE <>	; /1
	OPCODE 2 dup (<NONE, 0, RW_VAR>)	; /2 to /3
	OPCODE 4 dup (<NONE, 0, R_VAR>)	; /4 to /7

GROUP_FE	label	OPCODE		; FE
	OPCODE 2 dup (<NONE, 0, RW_BYTE>)	; /0 to /1
	OPCODE 6 dup (<>)	; /2 to /7

GROUP_FF	label	OPCODE		; FF
	OPCODE 2 dup (<NONE, 0, RW_VAR>)	; /0 to /1
	OPCODE <PUSH_1, 0, R_VAR>	; /2
	OPCODE <PUSH_2, 0, R_FAR>	; /3
	OPCODE <NONE, 0, R_VAR>	; /4
	OPCODE <NONE, 0, R_FAR>	; /5
	OPCODE <PUSH_1, 0, R_VAR>	; /6
	OPCODE <>	; /7

GROUP_0F00	label	OPCODE		; 0F 00
	OPCODE 2 dup (<NONE, 0, W_WORD>)	; /0 to /1
	OPCODE 4 dup (<NONE, 0, R_WORD>)	; /2 to /5
	OPCODE 2 dup (<>)	; /6 to /7

GROUP_0F01	label	OPCODE		; 0F 01
	OPCODE 2 dup (<NONE, 0, W_QUAD>)	; /0 to /1
	OPCODE 2 dup (<NONE, 0, R_QUAD>)	; /2 to /3
	OPCODE <NONE, 0, W_WORD>	; /4
	OPCODE <>	; /5
	OPCODE <NONE, 0, R_WORD>	; /6
	OPCODE <>	; /7

GROUP_0FBA	label	OPCODE		; 0F BA
	OPCODE 4 dup (<>)	; /0 to /3
	OPCODE <NONE, 1, R_VAR>	; /4
	OPCODE 3 dup (<NONE, 1, RW_VAR>)	; /5 to /7

; The coprocessor: size and access, by the opcode (D8 to DF) and the middle bits of the next byte.
FPU_OPERANDS	label	FPU_ACCESS
	FPU_ACCESS 9 dup (<4, ACCESS_READ>)	; D8 /0 to D9 /0
	FPU_ACCESS <>	; D9 /1
	FPU_ACCESS 2 dup (<4, ACCESS_WRITE>)	; D9 /2 to D9 /3
	FPU_ACCESS <FPU_ENVIRONMENT, ACCESS_READ>	; D9 /4
	FPU_ACCESS <2, ACCESS_READ>	; D9 /5
	FPU_ACCESS <FPU_ENVIRONMENT, ACCESS_WRITE>	; D9 /6
	FPU_ACCESS <2, ACCESS_WRITE>	; D9 /7
	FPU_ACCESS 9 dup (<4, ACCESS_READ>)	; DA /0 to DB /0
	FPU_ACCESS <>	; DB /1
	FPU_ACCESS 2 dup (<4, ACCESS_WRITE>)	; DB /2 to DB /3
	FPU_ACCESS <>	; DB /4
	FPU_ACCESS <10, ACCESS_READ>	; DB /5
	FPU_ACCESS <>	; DB /6
	FPU_ACCESS <10, ACCESS_WRITE>	; DB /7
	FPU_ACCESS 9 dup (<8, ACCESS_READ>)	; DC /0 to DD /0
	FPU_ACCESS <>	; DD /1
	FPU_ACCESS 2 dup (<8, ACCESS_WRITE>)	; DD /2 to DD /3
	FPU_ACCESS <FPU_STATE_16, ACCESS_READ>	; DD /4
	FPU_ACCESS <>	; DD /5
	FPU_ACCESS <FPU_STATE_16, ACCESS_READ>	; DD /6
	FPU_ACCESS <2, ACCESS_WRITE>	; DD /7
	FPU_ACCESS 9 dup (<2, ACCESS_READ>)	; DE /0 to DF /0
	FPU_ACCESS <>	; DF /1
	FPU_ACCESS 2 dup (<2, ACCESS_WRITE>)	; DF /2 to DF /3
	FPU_ACCESS <10, ACCESS_READ>	; DF /4
	FPU_ACCESS <4, ACCESS_READ>	; DF /5
	FPU_ACCESS <10, ACCESS_WRITE>	; DF /6
	FPU_ACCESS <4, ACCESS_WRITE>	; DF /7
OPERAND_32	db	0		; 1: the operands have 32 bits
	db	0
OPERAND_WORDS	dw	0		; (1 or 2)
ADDRESS_32	db	0
	db	0
ADDRESS_WORDS	dw	0
ADDRESS_MASK	dd	0
SEGMENT_PREFIX	dw	0		; 0, or the segment's place behind REG_ES
SEGMENT_BASE	dd	0
	dw	0
OPCODE_BYTES	dw	0		; the opcode and the byte after it
SIZE_ROUTINES	dw	SIZE_FIXED, SIZE_PLUS_2, SIZE_DOUBLES
SPECIAL_ROUTINES	dw	LOAD_AL, LOAD_AX, STORE_AL, STORE_AX, TRANSLATE, FPU_OPERAND
	dw	ENTER_FRAMES, LEAVE_FRAME, NOT_USED_1, NOT_USED_2, COMPARE_STRING
	dw	STORE_STRING, LOAD_STRING, MOVE_STRING, SCAN_STRING

; ---- not in the file ----

	db	10 dup (?)
TASK_STATE	TASK	<>
IO_MAP	db	IO_MAP_SIZE dup (?)
	db	?
VECTOR_COPY	dd	256 dup (?)			; the interrupt vectors that the debugger sees
	db	4B8Eh-4989h dup (?)
STACK_TOP	label	byte

; Where the page tables are, as offsets
DIRECTORY_AT	dw	?
PROGRAM_TABLE_AT	dw	?
DEBUGGER_TABLE_AT	dw	?
DIRECTORY_ADDRESS	dd	?	; and as addresses
PROGRAM_TABLE_ADDRESS	dd	?
DEBUGGER_TABLE_ADDRESS	dd	?
PAGE_TABLES	db	0BBA0h-4BA0h dup (?)		; six pages on a multiple of 4K, and a page to spare
V86_FRAME	FRAME	<>				; the FRAME of the driver's MON_CALL_DONE

; The driver's INTERFACE: offsets in its segment
DRV_DEBUGGER_PATH	dw	?
DRV_PROGRAM_PATH	dw	?
DRV_COMMAND_TAIL	dw	?
DRV_FCB_1	dw	?
DRV_FCB_2	dw	?
DRV_DEBUGGER_EXEC	dw	?
DRV_PROGRAM_EXEC	dw	?
DRV_SPARE_SEGMENT	dw	?	; (here the segment itself)
DRV_START_DEBUGGER	dw	?
DRV_DO_INT_21	dw	?
DRV_INT_21_DONE	dw	?
DRV_PROGRAM_ENDED	dw	?
DRV_PROGRAM_CTRL_C	dw	?
DRV_V86_STACK	dw	?
DRV_PROGRAM_CALL_1	dw	?
DRV_LEAVE_PROTECTED	dw	?
DRV_SIZE	dw	?		; (bytes)
DRV_ENVIRONMENT_SPACE	dw	?	; (bytes)
DRV_DO_FPU_STATE	dw	?
DRV_FPU_OPERATION	dw	?
DRV_FPU_STATE	dw	?
DRV_FPU_IS_REAL	dw	?
DRV_IO_CHUNKS	dw	?
DRV_IO_BUFFER	dw	?
DRV_DEBUGGER_AREA	dw	?
DRV_DEBUGGER_EXEC_2	dw	?
DRV_INT_21	dw	?
DRV_STOP_AFTER_DOS	dw	?
DRV_OLD_INT_21	dw	?
DRV_DOS_DEPTH	dw	?
DRV_BREAK_WANTED	dw	?
DRV_DO_INTERRUPT	dw	?
DRV_DO_INTERRUPT_NUMBER	dw	?
DRV_MONITOR_RUNS	dw	?
DRV_JUMP_TO_EBX	dw	?
DRV_XMS_ENTRY	dw	?
DRV_XMS_HANDLE	dw	?
if BC30
DRV_KEEP_A20	dw	?
endif
DRV_PROGRAM_CALL_2	dw	?
DRV_INT_33	dw	?
DRV_PROGRAM_IS_IN	dw	?
DRIVER_WORDS	equ	($-DRV_DEBUGGER_PATH)/2

OLD_CTRL_C	dd	?		; TD386's own (not used)
NEW_ENVIRONMENT	dw	?		; the segment of the environment's copy

; The vectors when TD386 started
OLD_INT_0	dd	?
OLD_INT_9	dd	?
OLD_INT_1B	dd	?
OLD_INT_21	dd	?
KEPT_INT_23	dd	?
BREAK_SCAN_CODE	db	?
BREAK_SHIFTS	db	?
BREAK_ROUTINE	dw	?		; the debugger's: offset and segment
	dw	?
PARENT_RETURN	dd	?		; TD386's terminate address
KEPT_IRQ_MASK	db	?
	db	?
CHANGED_PAGES	db	ONE_MEGABYTE/PAGE_SIZE*CHANGED_PAGE_SIZE dup (?)
DATA	ends

CODE	segment
	assume	cs:CODE, ds:DATA, es:nothing, ss:nothing

PSP_SEGMENT	dw	0

; ---- the start, in real mode ----

START:
	mov	cs:PSP_SEGMENT, ds
	mov	ax, DATA
	mov	ds, ax
	mov	es, ax
	mov	ss, ax
	mov	sp, offset STACK_TOP
	mov	dx, offset BANNER
	mov	ah, DOS_PRINT
	int	21h
	push	sp			; an 8086 pushes SP after the decrement
	pop	bx
	cmp	bx, sp
	jne	short @@1
	mov	bx, FLAGS_286
	push	bx
	popf
	pushf
	pop	bx
	and	bx, FLAGS_286		; in real mode a 286 keeps these bits 0
	jne	short @@2
@@1:
	mov	dx, offset WRONG_CPU
	jmp	short PRINT_AND_EXIT
@@2:
	movzx	esp, sp			; ESP's high word is used from here on
	cld
	smsw	ax
	test	al, CR0_PROTECTED
	je	short PREPARE
	mov	dx, offset ALREADY_VIRTUAL
PRINT_AND_EXIT:
	mov	ah, DOS_PRINT
	int	21h
	mov	ah, DOS_EXIT
	int	21h

; Ends TD386 with the message in DX, after the driver was found.
FAIL:
	mov	es, DRIVER_SEGMENT
	mov	di, DRV_MONITOR_RUNS
	dec	byte ptr es:[di]	; TDH386.SYS's MONITOR_RUNS
	jmp	PRINT_AND_EXIT

; Finds the program's own path (behind the environment on DOS 3 and later) and the driver, notes the
; interrupt vectors and goes over the options.
PREPARE:
	mov	ah, DOS_VERSION
	int	21h
	mov	es, cs:PSP_SEGMENT
	mov	es, es:[PSP_ENVIRONMENT]
	mov	ENVIRONMENT, es
	xor	si, si
; bug: AL is the major version, and AX is 4 on DOS 4.0 only: the first test is of no use
	cmp	ax, 4
	je	short @@1
	nop
	cmp	al, 3
	jb	short @@3
@@1:
	mov	bx, di
	xor	ax, ax
	mov	di, ax
	mov	cx, 0FFFFh
@@2:
	repne scasb
	scasb
	jne	@@2
	lea	si, [di+2]
@@3:
	mov	PROGRAM_NAME, si
	call	OPEN_DRIVER
	push	es
	xor	ax, ax
	mov	es, ax
	mov	eax, es:[0*4]
	mov	OLD_INT_0, eax
	mov	eax, es:[9*4]
	mov	OLD_INT_9, eax
	mov	eax, es:[1Bh*4]
	mov	OLD_INT_1B, eax
	mov	eax, es:[21h*4]
	mov	OLD_INT_21, eax
	mov	es, DRIVER_SEGMENT
	mov	di, DRV_OLD_INT_21
	stosd
	pop	es
	mov	M_SWITCH_SIZE, 3
	push	ds
	pop	es
	mov	ds, cs:PSP_SEGMENT
	mov	si, PSP_COMMAND_TAIL
	lodsb
	movzx	bx, al
	mov	byte ptr [bx+si], 0
	lea	dx, [bx+si]
	mov	es:COMMAND_LINE_END, dx	; the end of the command line
NEXT_OPTION:
	lodsb
	and	al, al
	je	short PASS_COMMAND_LINE
	cmp	al, ' '
	jbe	NEXT_OPTION
	cmp	al, '/'
	je	short @@1
	cmp	al, '-'
	jne	short PASS_COMMAND_LINE
@@1:
	mov	al, [si]
	cmp	al, 'A'
	jb	short @@2
	cmp	al, 'Z'
	ja	short @@2
	add	al, 'a'-'A'
@@2:
	cmp	al, 'e'
	jne	short @@3
	jmp	OPTION_E
@@3:
	cmp	al, 'w'
	je	OPTION_W
	cmp	al, 'f'
	je	OPTION_F
	cmp	al, 'h'
	je	OPTION_HELP
	cmp	al, '?'
	je	OPTION_HELP
	cmp	al, 'z'
	je	OPTION_Z
	cmp	al, 'b'
	je	OPTION_B
	cmp	al, 'q'
	je	OPTION_Q
; The rest is for the debugger, which gets "-m" as its first option unless the line has one.
DEBUGGER_OPTIONS:
	push	si
@@1:
	lodsb
	cmp	al, 'm'
	je	short @@4
@@2:
	lodsb
	and	al, al
	je	short @@5
	cmp	al, ' '
	ja	@@2
@@3:
	lodsb
	and	al, al
	je	short @@5
	cmp	al, ' '
	jbe	@@3
	cmp	al, '-'
	je	@@1
	jmp	short @@5
@@4:
	mov	es:M_SWITCH_SIZE, 0
@@5:
	pop	si
PASS_COMMAND_LINE:
	dec	si
	mov	cx, es:COMMAND_LINE_END
	sub	cx, si
	mov	bx, es:M_SWITCH_SIZE
	add	cx, bx
	dec	si
	add	cl, DEBUGGER_SWITCH_SIZE
	mov	[si], cl
	sub	cl, DEBUGGER_SWITCH_SIZE
	push	es
	mov	di, es:DRV_COMMAND_TAIL
	mov	es, es:DRIVER_SEGMENT
	movsb				; the length byte
	and	bx, bx
	je	short @@1
	mov	ax, 'm'*256+'-'
	stosw
	mov	al, ' '
	stosb
@@1:
	push	ds
	push	si
	push	cx
	mov	ax, DATA
	mov	ds, ax
	mov	si, offset DEBUGGER_SWITCH
	mov	cx, DEBUGGER_SWITCH_SIZE
	rep movsb
	pop	cx
	pop	si
	pop	ds
	rep movsb
	pop	ds
	jmp	SIZE_MEMORY

; -e<n>: the K of extended memory that others use, rounded up to a page.
OPTION_E:
	inc	si
	xor	bp, bp
@@1:
	lodsb
	and	al, al
	je	short BAD_OPTION
	cmp	al, ' '
	jbe	@@1
	cmp	al, '='
	je	@@1
	cmp	al, ':'
	je	@@1
	cmp	al, '0'
	jb	short BAD_OPTION
	cmp	al, '9'
	ja	short BAD_OPTION
@@2:
	sub	al, '0'
	xor	ah, ah
	imul	bp, bp, 10
	jo	short BAD_OPTION
	add	bp, ax
	jb	short BAD_OPTION
	lodsb
	cmp	al, '0'
	jb	short @@3
	cmp	al, '9'
	jbe	@@2
@@3:
	dec	si
	add	bp, 3
	jb	short BAD_OPTION
	and	bp, not 3
	movzx	eax, bp
	shl	eax, 10
	add	eax, ONE_MEGABYTE
	mov	es:OTHERS_END, eax
	jmp	NEXT_OPTION

; -z and -z-
OPTION_Z:
	inc	si
	mov	bl, 0
	lodsb
	cmp	al, '-'
	je	short @@1
	inc	bl
	dec	si
@@1:
	mov	es:PROGRAM_BREAKS, bl
	jmp	NEXT_OPTION

; -b and -b-
OPTION_B:
	inc	si
	mov	bl, 0
	lodsb
	cmp	al, '-'
	je	short @@1
	inc	bl
	dec	si
@@1:
	mov	es:KEEP_INTERRUPTS, bl
	jmp	NEXT_OPTION

BAD_OPTION:
	push	es
	pop	ds
	mov	dx, offset INVALID_SWITCH
	jmp	FAIL

; -w: write the options into TD386.EXE.
OPTION_W:
	inc	si
	mov	es:MODIFY, 1
	jmp	NEXT_OPTION

; -f<segment>: the EMS page frame, in hex and on a multiple of 64K. -f- : no EMS.
OPTION_F:
	inc	si
	xor	bp, bp
	lodsb
	cmp	al, '-'
	je	short @@5
	dec	si
	xor	bl, bl
@@1:
	lodsb
	cmp	al, ' '
	jbe	@@1
	cmp	al, '='
	je	@@1
	cmp	al, ':'
	je	@@1
	dec	si
@@2:
	lodsb
	sub	al, '0'
	jb	short @@4
	cmp	al, 0Ah
	jb	short @@3
	sub	al, 'A'-'0'-10		; (: ; < = > ? and @ get through as 3 to 9, but only 0 is allowed after the first digit)
	cmp	al, 10h
	jb	short @@3
	sub	al, 'a'-'A'
	cmp	al, 10h
	jae	short @@4
@@3:
	cmp	bp, 0FFFh
	ja	BAD_OPTION
	shl	bp, 4
	mov	ah, 0
	or	bp, ax
	inc	bl
	jmp	@@2
@@4:
	dec	si
	and	bl, bl
	je	BAD_OPTION
	cmp	bp, VIDEO_SEGMENT
	jb	BAD_OPTION
	test	bp, 0FFFh
	jne	BAD_OPTION
@@5:
	mov	es:EMS_FRAME_SEGMENT, bp
	jmp	NEXT_OPTION

OPTION_HELP:
	push	es
	pop	ds
	mov	dx, offset HELP_TEXT
	jmp	FAIL

; -q<n>: an interrupt request (0 to 15) of the debugger's: see DEBUGGER_IRQS. -q- : none.
OPTION_Q:
	inc	si
	xor	bp, bp
	xor	bl, bl
	lodsb
	cmp	al, '-'
	jne	short @@1
	mov	es:DEBUGGER_IRQS, 0
	jmp	NEXT_OPTION
@@1:
	dec	si
@@2:
	lodsb
	cmp	al, ' '
	je	@@2
	cmp	al, '='
	je	@@2
	cmp	al, ':'
	je	@@2
	cmp	al, '#'
	je	@@2
	dec	si
@@3:
	lodsb
	sub	al, '0'
	jb	short @@4
	cmp	al, 9
	ja	short @@4
	shl	bp, 8
	mov	ah, 0
	or	bp, ax
	inc	bl
	jmp	@@3
@@4:
	dec	si
	and	bl, bl
	jne	short @@5
	jmp	BAD_OPTION
@@5:
	cmp	bl, 2
	jbe	short @@6
	jmp	BAD_OPTION
@@6:
	mov	ax, bp
	aad
	cmp	ax, 0Fh
	jbe	short @@7
	jmp	BAD_OPTION
@@7:
	mov	cl, al
	mov	ax, 1
	shl	ax, cl
	or	es:DEBUGGER_IRQS, ax
	jmp	NEXT_OPTION

; Works out where the debugger's copy of memory can go. With an XMS driver TD386 takes one block of
; all but the -e memory; else everything that the BIOS reports.
SIZE_MEMORY:
	cmp	MODIFY, 0
	je	short @@1
	jmp	WRITE_OPTIONS
@@1:
	int	12h
	movzx	eax, ax
	shl	eax, 10
	add	eax, PAGE_SIZE-1
	and	ax, not (PAGE_SIZE-1)
	mov	CONVENTIONAL_END, eax
	mov	ax, XMS_CHECK
	int	2Fh
	cmp	al, XMS_PRESENT
	jne	NO_XMS
	mov	ax, XMS_GET_ENTRY
	int	2Fh
	mov	word ptr XMS_ENTRY, bx
	mov	word ptr XMS_ENTRY+2, es
if BC30
	mov	ah, XMS_QUERY_A20
	call	XMS_ENTRY
	mov	A20_WAS_ON, ah		; bug: the answer, 1 or 0, is in AX, so AH is always 0
endif
	mov	ah, XMS_QUERY_FREE
	call	XMS_ENTRY
	mov	dx, ax
	mov	eax, OTHERS_END
	shr	eax, 10
	sub	ax, 1024
	sub	dx, ax			; bug: with less free memory than -e asks for, this goes below 0
	push	dx
	mov	ah, XMS_ALLOCATE
	call	XMS_ENTRY
	or	ax, ax
	je	short @@2
	mov	XMS_HANDLE, dx
	push	es
	mov	es, DRIVER_SEGMENT
	mov	di, DRV_XMS_HANDLE
	mov	ax, XMS_HANDLE
	mov	es:[di], ax
	mov	di, DRV_XMS_ENTRY
	mov	eax, XMS_ENTRY
	mov	es:[di], eax
if BC30
	mov	di, DRV_KEEP_A20
	mov	ah, A20_WAS_ON
	mov	es:[di], ah
endif
	pop	es
	mov	ah, XMS_LOCK
	call	XMS_ENTRY
	or	ax, ax
	je	short @@2
	shl	edx, 16			; DX:BX: the block's address
	mov	dx, bx
	mov	OTHERS_END, edx
	pop	bx			; the K that were asked for
	movzx	ebx, bx
	shl	ebx, 10
	add	edx, ebx
	mov	COPIES_END, edx
	mov	eax, edx
	jmp	short PLACE_COPIES
@@2:
	cmp	bx, XMS_VDISK		; (bug: the error is in BL alone, BH is what it was)
	jne	short @@3
	mov	dx, offset XMS_CONFLICT
	jmp	short XMS_FAILED
@@3:
	mov	dx, offset XMS_NO_MEMORY
XMS_FAILED:
	push	dx
	mov	dx, XMS_HANDLE
	cmp	dx, 0
	je	short @@1
	mov	ah, XMS_UNLOCK
	call	XMS_ENTRY
	mov	ah, XMS_FREE
	call	XMS_ENTRY
@@1:
	pop	dx
	jmp	FAIL
NO_XMS:
	mov	ah, BIOS_EXTENDED_SIZE
	int	15h
	add	ax, 1024
	movzx	eax, ax
	shl	eax, 10
	and	ax, not (PAGE_SIZE-1)
	mov	COPIES_END, eax
PLACE_COPIES:
	mov	bx, cs:PSP_SEGMENT	; EAX: the end of the extended memory
	mov	es, bx
	cmp	bx, es:[PSP_ENVIRONMENT]
	jb	short @@1
	mov	bx, es:[PSP_ENVIRONMENT]
@@1:
	movzx	ebx, bx			; the lower of the program and its environment
	shl	ebx, 4
	add	ebx, PAGE_SIZE-1
	and	bx, not (PAGE_SIZE-1)
	mov	ecx, CONVENTIONAL_END
	sub	ecx, ebx
	cmp	eax, ecx
	jb	short @@2
	sub	eax, ecx		; the debugger's memory goes to the very end
	mov	DEBUGGER_ADDRESS, eax
	shr	eax, 4
	mov	DEBUGGER_AT, eax
	shl	eax, 4
	sub	eax, MONITOR_SIZE	; TD386 itself before it, on a multiple of 16
	jb	short @@2
	cmp	eax, OTHERS_END
	jae	short FIND_DEBUGGER
@@2:
	mov	dx, offset NO_EXTENDED_MEMORY
	jmp	XMS_FAILED

; Finds TD.EXE: in TD386's directory, in the current directory, then along PATH.
FIND_DEBUGGER:
	mov	COPY_ADDRESS, eax
	shr	eax, 4
	mov	COPY_AT, eax
	mov	si, PROGRAM_NAME
	and	si, si
	je	short @@1
	mov	es, ENVIRONMENT
	mov	bp, 1
	call	TRY_PATH
	jae	short FIND_SHELL
@@1:
	push	ds
	pop	es
	mov	si, offset EMPTY_PATH
	xor	bp, bp
	call	TRY_PATH
	jae	short FIND_SHELL
	mov	si, offset PATH_NAME
	mov	cx, PATH_NAME_SIZE
	call	FIND_VARIABLE
	jb	short @@4
	mov	si, di			; what comes after "PATH="
	xor	bp, bp
@@2:
	push	es
	push	si
	call	TRY_PATH
	pop	si
	pop	es
	jae	short FIND_SHELL
@@3:
	lods	byte ptr es:[si]
	and	al, al
	je	short @@4
	cmp	al, ';'
	jne	@@3
	jmp	@@2
@@4:
	mov	dx, offset NO_DEBUGGER
	jmp	FAIL

; Finds COMSPEC, for "DOS shell".
FIND_SHELL:
	mov	si, offset COMSPEC_NAME
	mov	cx, COMSPEC_NAME_SIZE
	call	FIND_VARIABLE
	jb	short OPEN_A20
	push	ds
	push	es
	pop	ds
	pop	es
	mov	si, di
	mov	di, offset SHELL_PATH
	call	COPY_TEXT
	push	ds
	push	es
	pop	ds
	pop	es
	dec	di
	mov	SHELL_PATH_END, di

; Switches on the address line A20.
OPEN_A20:
	in	al, PORT_B
	mov	OLD_PORT_B, al
	push	ds
	mov	ax, ROM_SEGMENT
	mov	ds, ax
	cmp	byte ptr ds:[MODEL_BYTE], MODEL_PS2_386
	pop	ds
	jne	short @@1
	inc	IS_PS2
@@1:
	mov	ah, KBC_A20_ON
	cli
	call	SET_A20
	sti
	and	al, al
	je	short ENTER_PROTECTED
	mov	dx, offset NO_A20
	jmp	FAIL

; Into protected mode. The first descriptors have the real-mode addresses.
ENTER_PROTECTED:
	cmp	KEEP_INTERRUPTS, 0
	je	short @@1
	mov	PROGRAM_IOPL, 0		; -b: CLI, STI, PUSHF and the like in the program come to us
@@1:
	mov	ax, ds
	mov	si, SEL_GDT
	call	ADD_BASE
	mov	ax, ds
	mov	si, SEL_REAL_DATA
	call	ADD_BASE
	mov	ax, cs
	mov	si, SEL_REAL_CODE
	call	ADD_BASE
	mov	ecx, cr3
	mov	REAL_CR3, ecx
	mov	ecx, cr0
	and	ecx, CR0_FLAGS
	mov	REAL_CR0, ecx
	sidt	fword ptr REAL_IDT
	mov	MONITOR_SS, ss
	mov	MONITOR_ESP, esp
	lgdt	fword ptr GDT
	cli
	in	al, PIC_1_MASK
	mov	PROGRAM_IRQS_OFF, al
	mov	al, 0FFh
	out	PIC_1_MASK, al
	mov	eax, cr0
	inc	ax			; CR0_PROTECTED
	and	eax, not CR0_PAGING
	mov	cr0, eax
	db	0EAh			; jmp far
	dw	PROTECTED, SEL_REAL_CODE

; Protected mode: moves TD386 to extended memory, then sets the descriptors to the copy.
PROTECTED:
	mov	ax, SEL_REAL_DATA
	mov	ds, ax
	mov	es, ax
	mov	ss, ax
	mov	ebx, COPY_ADDRESS	; where the copy begins
	xor	eax, eax
	mov	ax, DATA_AT
	sub	ax, START_AT
	shl	eax, 4
	add	eax, ebx		; and its DATA
	mov	COPY_DATA_ADDRESS, eax
	add	IDT_POINTER.PT_BASE, eax
	mov	edx, ebx
	mov	di, SEL_CODE
	call	SET_BASE
	xor	edx, edx
	add	edx, eax
	mov	di, SEL_DATA
	call	SET_BASE
	xor	edx, edx
	mov	dx, offset GDT
	add	edx, eax
	mov	di, SEL_GDT
	call	SET_BASE
	xor	edx, edx
	mov	dx, offset TASK_STATE
	add	edx, eax
	mov	di, SEL_TASK
	call	SET_BASE
	xor	edx, edx
	mov	dx, offset VECTOR_COPY
	add	edx, eax
	mov	di, SEL_VECTOR_COPY
	call	SET_BASE
	mov	ax, ds
	mov	es, ax
	xor	esi, esi
	mov	si, START_AT
	mov	edi, COPY_AT
	xor	ecx, ecx
	mov	cx, END_AT
	sub	cx, START_AT
	shl	ecx, 4
	call	COPY_MEMORY
	mov	ax, SEL_CODE
	push	ax
	mov	ax, offset IN_COPY
	push	ax
	retf

; In the copy. Turns on paging: PROGRAM_TABLE gets every page at its own address, up to 16 MB.
IN_COPY:
	mov	ax, SEL_DATA
	mov	ds, ax
	mov	es, ax
	mov	ss, ax
	mov	word ptr GDT+SEL_REAL_CODE.DS_ACCESS, DATA_SEGMENT ; (and DS_LIMIT_16)
	lgdt	fword ptr GDT
	lidt	fword ptr IDT_POINTER
	xor	eax, eax
	mov	ax, DATA_AT
	sub	ax, START_AT
	shl	ax, 4
	add	ax, offset PAGE_TABLES
	and	ax, PAGE_SIZE-1
	mov	bx, PAGE_SIZE
	sub	bx, ax
	mov	ax, offset PAGE_TABLES
	add	ax, bx
	mov	edx, COPY_DATA_ADDRESS
	add	edx, eax
	mov	DIRECTORY_AT, ax	; the first multiple of a page
	mov	DIRECTORY_ADDRESS, edx
	or	dx, PAGE_OPEN
	add	ax, PAGE_SIZE
	add	edx, PAGE_SIZE
	mov	PROGRAM_TABLE_AT, ax
	mov	PROGRAM_TABLE_ADDRESS, edx
	add	ax, LINEAR_TABLES*PAGE_SIZE
	add	edx, LINEAR_TABLES*PAGE_SIZE
	mov	DEBUGGER_TABLE_AT, ax
	mov	DEBUGGER_TABLE_ADDRESS, edx
	mov	eax, PROGRAM_TABLE_ADDRESS
	mov	di, DIRECTORY_AT
	mov	cx, LINEAR_TABLES
@@1:
	stosd
	add	eax, PAGE_SIZE
	loop	@@1
	mov	eax, PAGE_OPEN
	mov	cx, LINEAR_TABLES*PAGE_SIZE/4
	mov	di, PROGRAM_TABLE_AT
@@2:
	stosd
	add	eax, PAGE_SIZE
	loop	@@2
	mov	eax, DIRECTORY_ADDRESS
	mov	cr3, eax
	mov	eax, cr0
	or	eax, CR0_PAGING
	mov	cr0, eax
	pushfd
	pop	eax
	and	ax, 0FFFh
	push	eax
	popfd
	mov	bx, offset TASK_STATE
	mov	[bx].TS_ESP0, esp
	mov	word ptr [bx].TS_SS0, ss
	mov	eax, cr3
	mov	[bx].TS_CR3, eax
	mov	word ptr [bx].TS_LDT, 0
	mov	ax, ds
	mov	es, ax
	mov	di, size TASK
	mov	[bx].TS_IO_MAP, di
	add	di, bx
	xor	ax, ax
	mov	cx, IO_MAP_SIZE/2
	rep stosw
	dec	al			; AL: the FFh that must follow the map
	stosb
	mov	ax, SEL_TASK
	ltr	ax
	push	ds
	push	es
	mov	ax, SEL_MEMORY
	mov	ds, ax
	mov	ax, SEL_VECTOR_COPY
	mov	es, ax
	xor	edi, edi
	xor	esi, esi
	mov	cx, 256
	rep movsd
	pop	es
	pop	ds
	mov	ax, SEL_DATA
	mov	ds, ax
	mov	es, ax
	mov	fs, ax
	mov	gs, ax
	cli
	xor	eax, eax
	mov	edx, esp		; the stack, at its top
	mov	ax, DATA		; GS, FS, DS, ES, SS
	push	eax
	push	eax
	push	eax
	push	eax
	push	eax
	push	edx
	pushfd
	pop	eax
	and	eax, not 0F000h
	or	eax, EFLAGS_V86
	or	eax, EFLAGS_IOPL
	push	eax
	xor	ebx, ebx
	mov	bx, CODE
	push	ebx
	mov	bx, offset IN_V86
	push	ebx
	mov	VIRTUAL_MODE, 1
	iretd

; In virtual-86 mode. Ends the real-mode program and gives its memory back; the driver carries on as
; the program's terminate address.
IN_V86:
	cli
	mov	es, cs:PSP_SEGMENT
	mov	al, PROGRAM_IRQS_OFF
	out	PIC_1_MASK, al
	mov	ax, DRV_START_DEBUGGER
	mov	es:[PSP_TERMINATE], ax
	mov	ax, DRIVER_SEGMENT
	mov	es:[PSP_TERMINATE+2], ax
	mov	ax, DRIVER_SEGMENT
	mov	es, ax
	mov	di, DRV_PROGRAM_IS_IN
	mov	word ptr es:[di], 1
	mov	ah, DOS_EXIT
	int	21h

NO_DRIVER:
	mov	dx, offset DRIVER_MISSING
	jmp	PRINT_AND_EXIT

; Opens TDH386.SYS and copies its INTERFACE to DRV_DEBUGGER_PATH and on; copies the environment to the driver.
OPEN_DRIVER:
	mov	dx, offset DEVICE_NAME
	mov	ax, DOS_OPEN*256+2
	int	21h
	jb	NO_DRIVER
	mov	bx, ax
	mov	ax, DOS_IOCTL*256
	int	21h
	mov	dh, 0
	or	dl, DEVICE_RAW
	mov	ax, DOS_IOCTL*256+1
	int	21h
	mov	dx, offset BYTES_LEFT
	mov	si, dx
	mov	byte ptr [si], RQ_INTERFACE
	mov	word ptr [si+1], offset INTERFACE_ADDRESS
	mov	word ptr [si+3], DATA
	mov	cx, REQUEST_SIZE
	mov	ah, DOS_WRITE
	int	21h
	pushf
	mov	ah, DOS_CLOSE
	int	21h
	popf
	jb	NO_DRIVER
	cmp	dword ptr INTERFACE_ADDRESS, 0
	je	NO_DRIVER
	mov	bx, SEL_DRIVER
	movzx	eax, DRIVER_SEGMENT
	shl	eax, 4
	mov	[bx].DS_BASE, ax
	shr	eax, 16
	mov	[bx].DS_BASE_16, al
	mov	[bx].DS_BASE_24, ah
	push	ds
	pop	es
	lds	si, dword ptr INTERFACE_ADDRESS
	mov	di, offset DRV_DEBUGGER_PATH
	mov	cx, DRIVER_WORDS
	rep movsw
	push	es
	pop	ds
	mov	es, cs:PSP_SEGMENT
	mov	ax, es:[PSP_CTRL_C]
	mov	word ptr OLD_CTRL_C, ax
	mov	ax, es:[PSP_CTRL_C+2]
	mov	word ptr OLD_CTRL_C+2, ax
	mov	ax, DRV_LEAVE_PROTECTED
	mov	word ptr cs:EXIT_ADDRESS, ax
	mov	ax, DRIVER_SEGMENT
	mov	word ptr cs:EXIT_ADDRESS+2, ax
	mov	eax, es:[PSP_TERMINATE]
	mov	PARENT_RETURN, eax
	mov	es, ENVIRONMENT
	xor	ax, ax
	mov	di, ax
	mov	cx, 0FFFFh
@@1:
	repne scasb
	scasb
	jne	@@1
	lea	cx, [di+PATH_SIZE+3]
	cmp	cx, DRV_ENVIRONMENT_SPACE
	ja	short ENVIRONMENT_TOO_LONG
	sub	cx, PATH_SIZE
	mov	di, DRV_SIZE
	add	di, 0Fh
	shr	di, 4
	mov	ax, DRIVER_SEGMENT
	add	di, ax
	mov	NEW_ENVIRONMENT, di
	push	ds
	mov	es, di
	xor	di, di
	mov	si, di
	mov	ds, ENVIRONMENT
	rep movsb
	pop	ds
	mov	ax, NEW_ENVIRONMENT
	mov	di, DRV_DEBUGGER_EXEC
	mov	es, DRIVER_SEGMENT
	mov	es:[di], ax
	mov	di, DRV_MONITOR_RUNS
	inc	byte ptr es:[di]
	mov	DEBUGGER_SS, es
	movzx	eax, DRV_DEBUGGER_EXEC_2
	mov	DEBUGGER_ESP, eax
	mov	DEBUGGER_ESP_0, eax
	ret

ENVIRONMENT_TOO_LONG:
	mov	dx, offset ENVIRONMENT_LONG
	jmp	PRINT_AND_EXIT

; Puts a directory and "TD.EXE" into the driver's DEBUGGER_PATH and looks whether the file is there.
; ES:SI is the directory, up to a 0 or a `;'; with BP not 0 it is a file name, whose directory is
; taken. Carry: no file.
TRY_PATH:
	push	ds
	push	es
	mov	di, DRV_DEBUGGER_PATH
	mov	es, DRIVER_SEGMENT
	mov	bx, di
	pop	ds
	xor	dx, dx
@@1:
	lodsb
	stosb
	and	bp, bp
	je	short @@3
	cmp	al, '/'
	je	short @@2
	cmp	al, '\'
	je	short @@2
	cmp	al, ':'
	jne	short @@3
@@2:
	mov	dx, di
@@3:
	cmp	al, ';'
	je	short @@4
	and	al, al
	jne	@@1
@@4:
	dec	di
	pop	ds
	and	bp, bp
	je	short @@5
	mov	di, bx
	and	dx, dx
	je	short @@6
	mov	di, dx
	jmp	short @@6
@@5:
	mov	al, es:[di-1]
	cmp	al, '\'
	je	short @@6
	mov	al, '\'
	stosb
@@6:
	mov	es, DRIVER_SEGMENT
	mov	si, offset DEBUGGER_NAME
	mov	cx, DEBUGGER_NAME_SIZE
	rep movsb
	xor	al, al
	stosb
	mov	al, '$'
	stosb
	mov	dx, bx
	push	ds
	push	es
	pop	ds
	mov	ax, DOS_OPEN*256
	int	21h
	jb	short @@7
	mov	bx, ax
	mov	ah, DOS_CLOSE
	int	21h
@@7:
	pop	ds
	ret

; Finds a variable of the environment: SI its name with the `=', CX the length. ES:DI: the value.
; Carry: there is none.
FIND_VARIABLE:
	mov	es, ENVIRONMENT
	xor	di, di
	mov	bx, si
	mov	dx, cx
@@1:
	mov	si, bx
	mov	cx, dx
	push	di
	repe cmpsb
	pop	di
	je	short @@2
	xor	al, al
	mov	cx, 0FFFFh
	repne scasb
	cmp	byte ptr es:[di], 0
	jne	@@1
	xor	di, di
	stc
	ret
@@2:
	add	di, dx
	clc
	ret

; Copies a text with its 0.
COPY_TEXT:
	lodsb
	stosb
	and	al, al
	jne	COPY_TEXT
	ret

; ---- -w: writes a TD386.EXE with the options of this command line ----

; Copies the file and looks for the four words of SIGNATURE on the way; the option variables follow
; them.
WRITE_OPTIONS:
	mov	es, ENVIRONMENT
	mov	si, PROGRAM_NAME
	and	si, si
	jne	short @@1
	push	ds
	pop	es
	mov	si, offset OWN_NAME
@@1:
	mov	OLD_NAME, si
	mov	OLD_NAME+2, es
	push	ds
	push	es
	pop	ds
	mov	dx, si
	mov	ax, DOS_OPEN*256
	int	21h
	pop	ds
	jb	NO_ORIGINAL
	mov	OLD_FILE, ax
	mov	dx, offset ASK_NAME
	mov	ah, DOS_PRINT
	int	21h
	call	PRINT_PROGRAM_NAME
	mov	dx, offset ASK_NAME_END
	mov	ah, DOS_PRINT
	int	21h
	mov	dx, offset BUFFERED_NAME
	mov	ah, DOS_READ_LINE
	int	21h
	mov	dx, offset NEW_LINE
	mov	ah, DOS_PRINT
	int	21h
	les	si, dword ptr OLD_NAME
	mov	bx, offset BUFFERED_NAME+2
	movzx	cx, byte ptr [bx-1]
	jcxz	@@2
	push	ds
	pop	es
	mov	si, bx
	add	bx, cx
	mov	byte ptr [bx], 0
@@2:
	push	ds
	mov	dx, si
	push	es
	pop	ds
	mov	ax, DOS_OPEN*256+1
	int	21h
	jae	short @@3
	mov	ah, DOS_CREATE
	xor	cx, cx
	int	21h
	jae	short @@3
	pop	ds
	mov	dx, offset CANNOT_CREATE
	jmp	FAIL
@@3:
	pop	ds
	mov	NEW_FILE, ax
	mov	bx, OLD_FILE
	xor	cx, cx
	xor	dx, dx
	mov	ax, DOS_SEEK*256+2
	int	21h
	jae	short OLD_FILE_OPENED
READ_FAILED:
	mov	dx, offset CANNOT_READ
CLOSE_AND_FAIL:
	push	dx
	mov	bx, OLD_FILE
	mov	ah, DOS_CLOSE
	int	21h
	mov	bx, NEW_FILE
	mov	ah, DOS_CLOSE
	int	21h
	pop	dx
	jmp	FAIL
OLD_FILE_OPENED:
	mov	BYTES_LEFT, ax
	mov	BYTES_LEFT+2, dx
	mov	bx, OLD_FILE
	xor	cx, cx
	xor	dx, dx
	mov	BYTES_COPIED, cx
	mov	BYTES_COPIED+2, cx
	mov	ax, DOS_SEEK*256
	int	21h
	push	cs
	pop	es
@@1:
	mov	bx, OLD_FILE
	mov	dx, offset FILE_BUFFER
	mov	cx, FILE_BUFFER_SIZE
	mov	ah, DOS_READ
	push	ds
	push	es
	pop	ds
	pop	es
	int	21h
	push	ds
	push	es
	pop	ds
	pop	es
	jb	READ_FAILED
	and	ax, ax
	je	READ_FAILED
	mov	BLOCK_LENGTH, ax
	shr	ax, 1
	mov	dx, ax
@@2:
	mov	si, offset SIGNATURE
	lodsw
	mov	di, offset FILE_BUFFER
	mov	cx, dx
	repne scasw
	jne	short @@3		; bug: a signature that is not whole in one block is not found
	cmp	cx, SIGNATURE_WORDS-1
	jb	short @@3
	mov	dx, cx
	push	di
	mov	cx, SIGNATURE_WORDS-1
	repe cmpsw
	pop	di
	jne	@@2
	add	di, 2*(SIGNATURE_WORDS-1)
	mov	si, offset OTHERS_END
	mov	cx, OPTION_WORDS
	rep movsw
	mov	MODIFY, 0		; found
@@3:
	mov	bx, NEW_FILE
	mov	dx, offset FILE_BUFFER
	mov	cx, BLOCK_LENGTH
	mov	ah, DOS_WRITE
	push	ds
	push	es
	pop	ds
	pop	es
	int	21h
	push	ds
	push	es
	pop	ds
	pop	es
	cmp	ax, BLOCK_LENGTH
	jne	short WRITE_FAILED
	mov	ax, BLOCK_LENGTH
	sub	BYTES_LEFT, ax
	sbb	BYTES_LEFT+2, 0
	add	BYTES_COPIED, ax
	adc	BYTES_COPIED+2, 0
	mov	ax, BYTES_LEFT
	or	ax, BYTES_LEFT+2
	jne	@@1
	cmp	MODIFY, 0
	je	short @@4
	mov	dx, offset WRONG_PROGRAM
	jmp	CLOSE_AND_FAIL
@@4:
	mov	bx, OLD_FILE
	mov	ah, DOS_CLOSE
	int	21h
	mov	bx, NEW_FILE
	mov	ah, DOS_CLOSE
	int	21h
	mov	ax, DOS_EXIT*256
	int	21h
WRITE_FAILED:
	mov	dx, offset CANNOT_WRITE
	jmp	CLOSE_AND_FAIL

; The file buffer lies over the code from here on, which is not needed any more. (NO_ORIGINAL runs
; only when no file was read.)
FILE_BUFFER	label	byte
NO_ORIGINAL:
	mov	dx, offset CANNOT_OPEN
	mov	ah, DOS_PRINT
	int	21h
	call	PRINT_PROGRAM_NAME
	mov	dx, offset CLOSING_QUOTE
	jmp	FAIL

; Prints the file name at PROGRAM_NAME.
; bug: LDS loads DX, but the loop reads from SI. That is right only because SI still has the same
; offset from before.
PRINT_PROGRAM_NAME:
	push	ds
	lds	dx, dword ptr OLD_NAME
@@1:
	lodsb
	and	al, al
	je	short @@2
	mov	dl, al
	mov	ah, DOS_PUT_CHAR
	push	si
	int	21h
	pop	si
	jmp	@@1
@@2:
	pop	ds
	ret

; Switches A20 on. AH is the byte for the keyboard controller. Z and AL 0: done.
SET_A20:
	cmp	IS_PS2, 0
	jne	short @@2
	call	WAIT_KBC
	jne	short @@1
	mov	al, KBC_WRITE_OUTPUT
	out	KBC_COMMAND, al
	call	WAIT_KBC
	jne	short @@1
	mov	al, ah
	out	KBC_DATA, al
	call	WAIT_KBC
@@1:
	ret
@@2:
	in	al, PS2_PORT_A		; a PS/2
	or	al, PS2_A20
	jmp	short @@3
@@3:
	out	PS2_PORT_A, al
	in	al, PORT_B
	or	al, PORT_B_RESET_TIMER
	jmp	short @@4
@@4:
	out	PORT_B, al
	mov	al, WATCHDOG_OFF	; stop the watchdog timer
	out	WATCHDOG_CONTROL, al
	xor	al, al
	ret

; Waits until the keyboard controller takes a byte. Not Z: it does not.
WAIT_KBC:
	xor	cx, cx
@@1:
	in	al, KBC_COMMAND
	and	al, KBC_BUSY
	loopne	@@1
	ret

; Sets the base of the descriptor DI to EDX.
SET_BASE:
	mov	[di].DS_BASE, dx
	shr	edx, 16
	mov	[di].DS_BASE_16, dl
	mov	[di].DS_BASE_24, dh
	ret

; Adds the segment AX to the base of the descriptor SI, real mode.
ADD_BASE:
	movzx	eax, ax
	shl	eax, 4
	mov	ebx, eax
	shr	ebx, 16
	add	[si].DS_BASE, ax
	adc	[si].DS_BASE_16, bl
	ret

; ---- interrupts that should not happen ----

; An exception in TD386, in the debugger, or in DOS while the shell runs: shows the registers on both
; screens and stops the machine. In the program it goes to the debugger, if that has given an
; ERROR_HANDLER.
UNEXPECTED:
	push	ds
	pop	es
	xor	bx, bx
	mov	word ptr ERROR_CODE, bx
	mov	al, byte ptr INTERRUPT
	cmp	al, EXC_DOUBLE_FAULT
	je	short @@1
	cmp	al, EXC_BAD_TASK
	jb	short @@2
; bug: the page fault (0Eh) has an error code too, and is shown with its values one place off
	cmp	al, EXC_PROTECTION
	ja	short @@2
@@1:
	pop	ERROR_CODE
	inc	bx
@@2:
	mov	HAS_ERROR_CODE, bx
	cmp	VIRTUAL_MODE, 0
	je	short @@3
	cmp	IN_SHELL, 0
	jne	short @@3
	cmp	PROGRAM_MAPPED, 0
	je	short @@3
	cmp	dword ptr ERROR_HANDLER, 0
	jne	REPORT_EXCEPTION
@@3:
	mov	VIRTUAL_MODE, 0
	pop	ERROR_EIP
	pop	ERROR_CS
	pop	ERROR_FLAGS
	pop	MONITOR_ESP
	pop	MONITOR_SS
	mov	CALLER_ECX, ecx
	mov	CALLER_EDX, edx
	mov	CALLER_ESI, esi
	mov	CALLER_EDI, edi
	mov	CALLER_EBP, ebp
	mov	di, offset AT_NUMBER
	mov	dh, byte ptr INTERRUPT
	call	HEX_BYTE
	mov	di, offset AT_CS
	mov	dx, word ptr ERROR_CS
	call	HEX_WORD
	mov	di, offset AT_EIP
	mov	dx, word ptr ERROR_EIP+2
	call	HEX_WORD
	mov	dx, word ptr ERROR_EIP
	call	HEX_WORD
	mov	di, offset AT_FLAGS
	mov	dx, word ptr ERROR_FLAGS+2
	call	HEX_WORD
	mov	dx, word ptr ERROR_FLAGS
	call	HEX_WORD
	mov	di, offset AT_ERROR_CODE
	cmp	HAS_ERROR_CODE, 0
	je	short @@4
	mov	dx, word ptr ERROR_CODE+2
	call	HEX_WORD
	mov	dx, word ptr ERROR_CODE
	call	HEX_WORD
	jmp	short @@5
@@4:
	mov	si, offset NO_ERROR_CODE
	movsw
	movsw
	movsw
	movsw
@@5:
	mov	di, offset AT_EAX
	mov	edx, CALLER_EAX
	ror	edx, 16
	call	HEX_WORD
	ror	edx, 16
	call	HEX_WORD
	mov	di, offset AT_EBX
	mov	edx, CALLER_EBX
	ror	edx, 16
	call	HEX_WORD
	ror	edx, 16
	call	HEX_WORD
	mov	di, offset AT_ECX
	mov	edx, CALLER_ECX
	ror	edx, 16
	call	HEX_WORD
	ror	edx, 16
	call	HEX_WORD
	mov	di, offset AT_EDX
	mov	edx, CALLER_EDX
	ror	edx, 16
	call	HEX_WORD
	ror	edx, 16
	call	HEX_WORD
	mov	di, offset AT_ESI
	mov	edx, CALLER_ESI
	ror	edx, 16
	call	HEX_WORD
	ror	edx, 16
	call	HEX_WORD
	mov	di, offset AT_EDI
	mov	edx, CALLER_EDI
	ror	edx, 16
	call	HEX_WORD
	ror	edx, 16
	call	HEX_WORD
	mov	di, offset AT_EBP
	mov	edx, CALLER_EBP
	ror	edx, 16
	call	HEX_WORD
	ror	edx, 16
	call	HEX_WORD
	mov	di, offset AT_ESP
	mov	edx, MONITOR_ESP
	ror	edx, 16
	call	HEX_WORD
	ror	edx, 16
	call	HEX_WORD
	mov	di, offset AT_SS
	mov	dx, MONITOR_SS
	call	HEX_WORD
	mov	di, offset AT_MAP	; 1: the debugger, 0: the program
	mov	dh, DEBUGGER_RUNS
	call	HEX_BYTE
	les	di, dword ptr COLOR_SCREEN
	call	SHOW_ERROR
	les	di, dword ptr MONO_SCREEN
	call	SHOW_ERROR
@@6:
	jmp	@@6			; for ever

; Shows both lines and the 13 words at the top of the stack at ES:DI, the screen.
SHOW_ERROR:
	mov	si, offset ERROR_TEXT_1
	call	SHOW_TEXT
	mov	si, offset ERROR_TEXT_2
	call	SHOW_TEXT
	push	es
	push	di
	mov	eax, MONITOR_ESP
	mov	dx, KEPT_DX
	call	POINT_TO
	mov	si, di
	push	es
	pop	fs
	pop	di
	pop	es
	mov	cx, 13
	mov	ah, ERROR_COLOR
@@1:
	mov	dx, fs:[si]
	call	SHOW_WORD
	mov	al, ' '
	stosw
	add	si, 2
	loop	@@1
	ret

; Writes to a port that logic analysers and the like show. Nothing calls it.
DEBUG_PORT:
	out	5Fh, al
	ret

; Hands an exception to the debugger: a frame with the number, the error code and the place on its
; stack, and on with ERROR_HANDLER.
REPORT_EXCEPTION:
	push	ebp
	mov	ebp, esp
	pushad
	cmp	DEBUGGER_RUNS, 0
	jne	short @@1
	call	SWITCH_MEMORY
	mov	dx, word ptr [ebp].FR_SS
	mov	PROGRAM_SS, dx
	mov	eax, [ebp].FR_ESP
	mov	PROGRAM_ESP, eax
	mov	eax, DEBUGGER_ESP
	mov	[ebp].FR_ESP, eax
	mov	dx, DEBUGGER_SS
	mov	word ptr [ebp].FR_SS, dx
	call	DEBUGGER_IRQ_MASK
@@1:
	mov	eax, [ebp].FR_ESP
	sub	eax, 10
	mov	[ebp].FR_ESP, eax
	mov	dx, word ptr [ebp].FR_SS
	call	POINT_TO
	mov	ax, INTERRUPT
	stosw
	mov	ax, word ptr ERROR_CODE
	stosw
	mov	ax, word ptr [ebp].FR_EIP
	stosw
	mov	ax, word ptr [ebp].FR_CS
	stosw
	mov	ax, word ptr [ebp].FR_EFLAGS
	stosw
	movzx	eax, ERROR_HANDLER
	mov	[ebp].FR_EIP, eax
	mov	dx, ERROR_HANDLER+2
	mov	word ptr [ebp].FR_CS, dx
	and	byte ptr [ebp].FR_EFLAGS+1, not IF_HIGH
	or	byte ptr [ebp].FR_EFLAGS+1, IOPL_HIGH
	popad
	mov	STEPPING, 0
	jmp	GO_BACK

; Text at SI to the screen at ES:DI.
SHOW_TEXT:
	mov	ah, ERROR_COLOR
@@1:
	lodsb
	and	al, al
	je	short @@2
	stosw
	jmp	@@1
@@2:
	ret

; DX, or DH, in hex to ES:DI.
HEX_WORD:
	mov	ah, 7
	call	HEX_BYTE
	mov	dh, dl
HEX_BYTE:
	mov	al, dh
	shr	al, 1
	shr	al, 1
	shr	al, 1
	shr	al, 1
	call	HEX_DIGIT
	mov	al, dh
	and	al, 0Fh
HEX_DIGIT:
	add	al, '0'
	cmp	al, '9'
	jbe	short @@1
	add	al, 'A'-'0'-10
@@1:
	stosb
	ret

; DX in hex to the screen, with AH as the colour.
SHOW_WORD:
	call	SHOW_BYTE
	mov	dh, dl
SHOW_BYTE:
	mov	al, dh
	shr	al, 1
	shr	al, 1
	shr	al, 1
	shr	al, 1
	call	SHOW_DIGIT
	mov	al, dh
	and	al, 0Fh
SHOW_DIGIT:
	add	al, '0'
	cmp	al, '9'
	jbe	short @@1
	add	al, 'A'-'0'-10
@@1:
	stosw
	ret

; The interrupt requests while the debugger is in (some off), and the program's again.
DEBUGGER_IRQ_MASK:
	push	ax
	in	al, PIC_1_MASK
	and	al, STEP_IRQS_ON	; undo what LEAVE_DEBUGGER added
	mov	STEP_IRQS_ON, 0FFh
	mov	PROGRAM_IRQS_OFF, al
	or	al, MASK_SERIAL
	out	PIC_1_MASK, al
	pop	ax
	ret
PROGRAM_IRQ_MASK:
	push	ax
	mov	al, PROGRAM_IRQS_OFF
	out	PIC_1_MASK, al
	pop	ax
	ret

; Copies ECX bytes from the segment ESI to the segment EDI (addresses / 16).
COPY_MEMORY:
	jecxz	@@1
	mov	eax, esi
	shl	eax, 4
	mov	bx, SEL_FROM
	mov	[bx].DS_BASE, ax
	shr	eax, 16
	mov	[bx].DS_BASE_16, al
	mov	[bx].DS_BASE_24, ah
	mov	eax, edi
	shl	eax, 4
	mov	bx, SEL_TO
	mov	[bx].DS_BASE, ax
	shr	eax, 16
	mov	[bx].DS_BASE_16, al
	mov	[bx].DS_BASE_24, ah
	push	ds
	push	es
	mov	ax, SEL_FROM
	mov	ds, ax
	mov	ax, SEL_TO
	mov	es, ax
	xor	esi, esi
	xor	edi, edi
	shr	ecx, 2
	cld
	db	ADDRESS_SIZE, OPERAND_SIZE
	rep movsw	; as a dword, with ESI and EDI
	pop	es
	pop	ds
@@1:
	ret

; INT 15h function 87h, the BIOS's block move: CX words, a descriptor table at ES:SI. AH FFh and carry
; for an address in TD386's extended memory.
BLOCK_MOVE:
	pushad
	movzx	eax, word ptr [bp].FR_ES
	shl	eax, 4
	movzx	esi, si
	add	eax, esi
	mov	bx, SEL_FROM
	mov	[bx].DS_BASE, ax
	shr	eax, 16
	mov	[bx].DS_BASE_16, al
	mov	[bx].DS_BASE_24, 0
	mov	ax, SEL_FROM
	mov	es, ax
	xor	si, si
	movzx	ecx, cx
	mov	bx, SEL_FROM
	mov	eax, dword ptr es:[si+2*8].DS_BASE
	and	eax, 0FFFFFFh
	cmp	eax, COPIES_END
	jae	short @@1		; (bug: ECX counts words here, not bytes)
	lea	edx, [eax+ecx]
	cmp	edx, OTHERS_END
	ja	short @@3
@@1:
	mov	[bx].DS_BASE, ax
	shr	eax, 16
	mov	[bx].DS_BASE_16, al
	mov	[bx].DS_BASE_24, 0
	mov	bx, SEL_TO
	mov	eax, dword ptr es:[si+3*8].DS_BASE
	and	eax, 0FFFFFFh
	cmp	eax, COPIES_END
	jae	short @@2
	lea	edx, [eax+ecx]
	cmp	edx, OTHERS_END
	ja	short @@3
@@2:
	mov	[bx].DS_BASE, ax
	shr	eax, 16
	mov	[bx].DS_BASE_16, al
	mov	[bx].DS_BASE_24, 0
	push	ds
	mov	ax, SEL_FROM
	mov	ds, ax
	mov	ax, SEL_TO
	mov	es, ax
	xor	esi, esi
	xor	edi, edi
	rep movsw
	pop	ds
	popad
	xor	ah, ah
	ret
@@3:
	popad
	mov	ah, 0FFh
	or	byte ptr [ebp].FR_EFLAGS, FLAG_CARRY
	ret

; ---- calls into virtual-86 mode ----

; DOS_CALL runs INT 21h with the registers as they are (DS is SI, ES is DI). RUN_INTERRUPT does the
; same with the interrupt in the driver's DO_INTERRUPT, CALL_V86 with any far routine BX:AX. They leave
; by IRETD into the driver; its MON_CALL_DONE comes back to CALL_DONE, and that to the address in
; CALL_RETURN, with the ring 0 stack that was here.
RUN_INTERRUPT:
	mov	CALL_EAX, eax
	mov	CALL_EBX, ebx
	mov	ax, DRV_DO_INTERRUPT
	mov	bx, DRIVER_SEGMENT
	mov	CALL_IP, ax
	mov	CALL_CS, bx
	push	TASK_STATE.TS_ESP0	; the interrupt that brought us here needs its stack again
	mov	TASK_STATE.TS_ESP0, esp
	movzx	eax, ax
	push	[ebp].FR_GS
	push	[ebp].FR_FS
	push	[ebp].FR_DS
	push	[ebp].FR_ES
	mov	ax, PROGRAM_SS
	push	eax
	push	PROGRAM_ESP
	push	[ebp].FR_EFLAGS
	pop	ebx
	or	ebx, EFLAGS_V86
	push	ebx
	mov	ax, CALL_CS
	push	eax
	mov	ax, CALL_IP
	push	eax
	mov	CALL_RETURN, offset INTERRUPT_DONE
	mov	eax, CALL_EAX
	mov	ebx, CALL_EBX
	mov	esi, CALL_ESI
	mov	edi, CALL_EDI
	mov	ebp, CALL_EBP
	jmp	ENTER_V86

; Takes BX from the virtual stack, where the driver pushed it.
INTERRUPT_DONE:
	push	eax
	push	es
	mov	ax, SEL_MEMORY
	mov	es, ax
	movzx	eax, word ptr V86_FRAME.FR_SS
	shl	eax, 4
	add	eax, V86_FRAME.FR_ESP
	mov	bx, es:[eax]
	pop	es
	pop	eax
	pop	TASK_STATE.TS_ESP0
	ret

DOS_CALL:
	mov	CALL_EAX, eax
	mov	CALL_EBX, ebx
	mov	ax, DRIVER_SEGMENT
	mov	CALL_SS, ax
	movzx	eax, DRV_V86_STACK
	mov	CALL_ESP, eax
CALL_DRIVER:
	mov	ax, DRV_DO_INT_21
	mov	bx, DRIVER_SEGMENT
CALL_DRIVER_AT:
	mov	CALL_IP, ax
	mov	CALL_CS, bx
	mov	TASK_STATE.TS_ESP0, esp
	movzx	eax, ax
	push	esi
	push	esi
	push	esi
	push	edi
	push	dword ptr CALL_SS
	push	CALL_ESP
	pushfd
	pop	ebx
	or	ebx, EFLAGS_V86
	push	ebx
	mov	ax, CALL_CS
	push	eax
	mov	ax, CALL_IP
	push	eax
	mov	eax, CALL_EAX
	mov	ebx, CALL_EBX
	mov	esi, CALL_ESI
	mov	edi, CALL_EDI
	mov	CALL_RETURN, offset DOS_CALL_DONE
	jmp	ENTER_V86

; Takes BX from the virtual stack too, and the carry flag from EAX's bit 31.
DOS_CALL_DONE:
	push	eax
	push	es
	mov	ax, SEL_MEMORY
	mov	es, ax
	movzx	eax, CALL_SS
	shl	eax, 4
	add	eax, CALL_ESP
	sub	eax, 2
	mov	bx, es:[eax]
	pop	es
	pop	eax
	rol	eax, 1
	pushf
	ror	eax, 1
	popf
	ret

; Makes SEL_FROM point to DX:AX. ES:EDI: the place.
POINT_TO:
	movzx	eax, ax
	movzx	edx, dx
	shl	edx, 4
	add	eax, edx
	mov	bx, SEL_FROM
	mov	[bx].DS_BASE, ax
	shr	eax, 16
	mov	[bx].DS_BASE_16, al
	mov	[bx].DS_BASE_24, ah
	mov	ax, SEL_FROM
	mov	es, ax
	xor	edi, edi
	ret

; Changes between the program's memory and the debugger's: the page table for the first 4 MB, the last
; memory control block of the driver's spare block, where DOS's two chains of blocks part, and the flags.
SWITCH_MEMORY:
	push	es
	push	si
	push	di
	xor	DEBUGGER_RUNS, 1
	xor	PROGRAM_MAPPED, 1
	mov	ax, SEL_DRIVER
	mov	es, ax
	mov	di, DRV_PROGRAM_IS_IN
	xor	word ptr es:[di], 1
	mov	eax, PROGRAM_TABLE_ADDRESS
	mov	si, offset OTHER_BLOCK_HEADER
	mov	di, offset BLOCK_HEADER
	cmp	PROGRAM_MAPPED, 0
	jne	short @@1
	mov	eax, DEBUGGER_TABLE_ADDRESS
	xchg	si, di
@@1:
	push	si
	push	eax
	push	ds
	pop	es
	mov	ax, SEL_BLOCK_HEADER
	mov	ds, ax
	xor	si, si
	movsd
	movsd
	movsd
	movsd
	push	es
	pop	ds
	pop	eax
	mov	bx, DIRECTORY_AT
	mov	[bx], eax
	mov	eax, DIRECTORY_ADDRESS
	mov	cr3, eax
	pop	si
	mov	ax, SEL_BLOCK_HEADER
	mov	es, ax
	xor	di, di
	movsd
	movsd
	movsd
	movsd
	pop	di
	pop	si
	pop	es
	ret

; ---- the functions of INT 0FFh, for the driver and the debugger ----

; The number is in BX (on entry of a function: BX = number * 2), EAX has the program's EAX. The result
; goes back in EAX and in the variables CALLER_EAX, CALLER_EBX and so on. BP or EBP is the FRAME.

MON_SET_DR0:
	mov	dr0, eax
	ret
MON_SET_DR1:
	mov	dr1, eax
	ret
MON_SET_DR2:
	mov	dr2, eax
	ret
MON_SET_DR3:
	mov	dr3, eax
	ret
MON_GET_DR6:
	mov	eax, dr6
	ret
MON_GET_DR7:
	mov	eax, dr7
	ret
MON_SET_DR6:
	mov	dr6, eax
	ret
MON_SET_DR7:
	mov	dr7, eax
	ret

; Loads the program: DS:AX its path, CX the command tail, DX the parameters for DOS_EXEC. Copies all to
; the driver, whose memory both sides have, and runs DOS_EXEC with subfunction 1 (load, do not start).
; AX 0, or DOS's error.
MON_LOAD_PROGRAM:
	mov	LOAD_PATH, ax
	mov	LOAD_TAIL, cx
	mov	LOAD_PARAMETERS, dx
	call	SWITCH_MEMORY
	mov	ax, SEL_WORK_1
	mov	es, ax
	mov	ax, ds
	mov	gs, ax
	mov	si, LOAD_PATH
	mov	ax, SEL_WORK_1
	mov	ds, ax
	mov	di, gs:DRV_PROGRAM_PATH
	mov	ax, SEL_DRIVER
	mov	es, ax
	call	COPY_PATH
	xor	al, al
	stosb
	mov	si, gs:LOAD_TAIL
	mov	di, gs:DRV_COMMAND_TAIL
	inc	di
	call	COPY_PATH
	dec	di
	mov	bx, gs:DRV_COMMAND_TAIL
	mov	es:[bx], cl
	mov	ax, CR
	stosw
	push	ds
	push	es
	pop	fs
	pop	es
	mov	ax, gs
	mov	ds, ax
	mov	bx, LOAD_PARAMETERS
	mov	ax, NEW_ENVIRONMENT
	mov	si, DRV_PROGRAM_EXEC
	mov	fs:[si], ax		; (the environment)
	mov	eax, dword ptr es:[bx].EX_FCB_1
	mov	ENDED_ROUTINE, eax
	mov	eax, dword ptr es:[bx].EX_FCB_2
	mov	CTRL_C_ROUTINE, eax
	mov	dx, DRV_PROGRAM_PATH
	mov	si, DRIVER_SEGMENT
	mov	bx, DRV_PROGRAM_EXEC
	mov	di, DRIVER_SEGMENT
	mov	ax, DOS_EXEC*256+1
	call	DOS_CALL
	jb	@@2
	mov	ax, SEL_MEMORY
	mov	es, ax
	mov	eax, es:[1*4]
	mov	FIRST_INT_1, eax
	mov	eax, es:[3*4]
	mov	FIRST_INT_3, eax
	mov	HOOK_INT_21, 1		; the next PROGRAM_STOPPED takes INT 21h
	push	ds
	mov	di, LOAD_PARAMETERS
	mov	ax, SEL_WORK_1
	mov	es, ax
; bug: the block still has what the debugger put there; DOS's answer is copied to it below.
	mov	ax, es:[di].EX_STACK+2
	mov	PROGRAM_SS, ax
	movzx	eax, es:[di].EX_STACK
	mov	PROGRAM_ESP, eax
	mov	si, DRV_PROGRAM_EXEC
	mov	ax, SEL_DRIVER
	mov	ds, ax
	mov	cx, EXEC_BLOCK_SIZE/2
	rep movsw
	pop	ds
	mov	ah, DOS_GET_PSP
	call	DOS_CALL
	mov	PROGRAM_PSP, bx
	movzx	ebx, bx
	shl	ebx, 4
	mov	di, SEL_WORK_2
	mov	[di].DS_BASE, bx
	shr	ebx, 16
	mov	[di].DS_BASE_16, bl
	mov	ax, SEL_WORK_2
	mov	es, ax
	mov	dx, DRIVER_SEGMENT
	mov	ax, DRV_PROGRAM_ENDED
	mov	es:[PSP_TERMINATE], ax
	mov	es:[PSP_TERMINATE+2], dx
	mov	ax, DRV_PROGRAM_CTRL_C
	mov	es:[PSP_CTRL_C], ax
	mov	es:[PSP_CTRL_C+2], dx
	mov	bx, STANDARD_FILES	; the program gets the standard files only
@@1:
	push	bx
	mov	ah, DOS_CLOSE
	call	DOS_CALL
	pop	bx
	inc	bx
	cmp	bx, PSP_FILES
	jb	@@1
	xor	ax, ax
@@2:
	push	ax
	call	SWITCH_MEMORY
	pop	ax
	ret

; A word of the program's memory from ES:DI, and a byte to there.
MON_PEEK:
	push	di
	call	SWITCH_MEMORY
	pop	ax
	movzx	eax, ax
	mov	dx, word ptr [bp].FR_ES
	call	POINT_TO
	push	word ptr es:[0]
	call	SWITCH_MEMORY
	pop	ax
	xor	ah, ah
	ret
MON_POKE:
	push	di
	call	SWITCH_MEMORY
	pop	di
	mov	dx, word ptr [bp].FR_ES
	movzx	eax, di
	call	POINT_TO
	mov	al, byte ptr CALLER_EAX
	stosb
	call	SWITCH_MEMORY
	ret

; No function: these stop with the error screen.
MON_BAD_B:
	int	0
MON_BAD_C:
	int	0

; The debugger goes to the program: the frame on its stack has the new BX, IP, CS and flags.
; ENTER_PROGRAM does it: the program's stack, the interrupt flag, the memory.
MON_RUN_PROGRAM:
	pushad
	cmp	HOOK_INT_21, 0
	je	short @@1		; the first time: INT 21h goes to the driver
	mov	HOOK_INT_21, 0
	mov	ax, SEL_MEMORY
	mov	es, ax
	mov	di, 21h*4
	mov	ax, DRV_INT_21
	stosw
	mov	ax, DRIVER_SEGMENT
	stosw
	mov	DEBUGGER_READY, 1
@@1:
	mov	dx, word ptr [ebp].FR_SS
	mov	DEBUGGER_SS, dx
	mov	eax, [ebp].FR_ESP
	lea	ebx, [eax+8]
	mov	DEBUGGER_ESP, ebx
	call	POINT_TO
	mov	bx, es:[di]
	mov	word ptr CALLER_EBX, bx
	movzx	eax, word ptr es:[di+2]
	mov	[ebp].FR_EIP, eax
	mov	ax, es:[di+4]
	mov	word ptr [ebp].FR_CS, ax
	mov	ax, es:[di+6]
	and	ah, not IOPL_HIGH
; 0 as the I/O privilege level: CLI, STI, PUSHF and the like come to us
	or	ah, PROGRAM_IOPL
	mov	word ptr [ebp].FR_EFLAGS, ax
ENTER_PROGRAM:
	mov	eax, PROGRAM_ESP
	mov	[ebp].FR_ESP, eax
	mov	ax, PROGRAM_SS
	mov	word ptr [ebp].FR_SS, ax
	cmp	KEEP_INTERRUPTS, 0
	je	short @@1
	mov	al, byte ptr [ebp].FR_EFLAGS+1
	and	al, IF_HIGH
	mov	VIRTUAL_IF, al
	or	byte ptr [ebp].FR_EFLAGS+1, IF_HIGH
	and	byte ptr [ebp].FR_EFLAGS+1, not IOPL_HIGH
@@1:
	push	es
	mov	ax, SEL_DRIVER
	mov	es, ax
	mov	di, DRV_BREAK_WANTED
	mov	byte ptr es:[di], 0
	pop	es
	call	SWITCH_MEMORY
	test	byte ptr [ebp].FR_EFLAGS+1, TF_HIGH
	je	short @@2		; single step: no timer and keyboard in between
	or	PROGRAM_IRQS_OFF, MASK_TIMER+MASK_KEYBOARD
	mov	STEP_IRQS_ON, not (MASK_TIMER+MASK_KEYBOARD)
@@2:
	call	PROGRAM_IRQ_MASK
	popad
	ret

; Back to the program after one of its calls to PROGRAM_CALL_1 or _2.
MON_RESUME_PROGRAM:
	pushad
	mov	eax, CALLED_FROM
	mov	[ebp].FR_EIP, eax
	mov	ax, CALLED_FROM_CS
	mov	word ptr [ebp].FR_CS, ax
	jmp	ENTER_PROGRAM

; The driver has done a call for us: keeps the virtual registers and goes on in ring 0.
MON_CALL_DONE:
	pushad
	mov	esi, ebp
	mov	edi, offset V86_FRAME
	push	es
	push	ds
	pop	es
	push	ss
	pop	ds
	mov	cx, size FRAME/4
	cld
	rep movsd
	push	es
	pop	ds
	pop	es
	popad
	mov	esp, TASK_STATE.TS_ESP0
	mov	TASK_STATE.TS_ESP0, offset STACK_TOP
	jmp	CALL_RETURN

; Ends TD386: AL is the exit code. Clears MONITOR_RUNS, gives INT 21h back, goes back to real mode and
; to the driver's LEAVE_PROTECTED.
MON_EXIT:
	push	ax
	mov	ax, SEL_DRIVER
	mov	es, ax
	mov	di, DRV_MONITOR_RUNS
	dec	byte ptr es:[di]
	mov	ax, SEL_MEMORY
	mov	es, ax
	mov	eax, OLD_INT_21
	mov	es:[21h*4], eax
	call	SWITCH_MEMORY
	mov	dword ptr ERROR_HANDLER, 0
	pop	ax
EXIT_WITH_CODE:
	mov	edx, PARENT_RETURN	; where LEAVE_PROTECTED is to go in the end
LEAVE_PROTECTED_MODE:
	push	ax
	push	edx
	cli
	mov	eax, cr0
	and	eax, not CR0_PAGING
	mov	cr0, eax
	mov	cr3, eax
	mov	bx, SEL_DATA
	mov	ds, bx
	mov	es, bx
	mov	fs, bx
	mov	gs, bx
	mov	al, CMOS_NMI_OFF
	out	CMOS_INDEX, al
	lidt	fword ptr REAL_IDT
	mov	cx, IS_PS2
	mov	bl, OLD_PORT_B
	pop	edx
	pop	ax
	clc
	mov	ah, DOS_EXIT
	mov	esi, REAL_CR3
	mov	cr3, esi
	mov	esi, REAL_CR0
	mov	cr0, esi
	db	0EAh			; jmp far: PREPARE has put the driver's LEAVE_PROTECTED here
EXIT_ADDRESS	dw	0, 0

; The debugger's handler for interrupt AL: DX:CX. And none.
MON_SET_HOOK:
	movzx	bx, al
	shl	bx, 2
	mov	word ptr HOOKS[bx], cx
	mov	word ptr HOOKS+2[bx], dx
	ret
MON_CLEAR_HOOK:
	movzx	bx, al
	shl	bx, 2
	mov	word ptr HOOKS[bx], -1
	mov	word ptr HOOKS+2[bx], -1
	ret

; The program's stack, in DX:EAX.
MON_GET_STACK:
	mov	dx, PROGRAM_SS
	mov	eax, PROGRAM_ESP
	ret
MON_SET_STACK:
	mov	PROGRAM_SS, dx
	mov	PROGRAM_ESP, eax
	ret

MON_BAD_15:
	int	0DDh
	ret

; The program has ended or stopped: back to the debugger, to the address in ENDED_ROUTINE or
; one of the three after it. AX goes along.
MON_PROGRAM_ENDED:
	mov	bx, offset ENDED_ROUTINE
STOP_PROGRAM:
	mov	DEBUGGER_READY, 0
STOP_AT:
	movzx	eax, word ptr [bx]
	mov	[ebp].FR_EIP, eax
	mov	ax, [bx+2]
	mov	[ebp].FR_CS, eax
	mov	eax, DEBUGGER_ESP
	mov	[ebp].FR_ESP, eax
	mov	ax, DEBUGGER_SS
	mov	word ptr [ebp].FR_SS, ax
	and	byte ptr [ebp].FR_EFLAGS+1, not IF_HIGH
	or	byte ptr [ebp].FR_EFLAGS+1, IOPL_HIGH
	call	SWITCH_MEMORY
	call	DEBUGGER_IRQ_MASK
	mov	eax, CALLER_EAX
	ret

MON_CTRL_C:
	mov	bx, offset CTRL_C_ROUTINE
	jmp	STOP_AT

; The debugger has started and wants a memory of its own; it calls this once, AX being its PSP.
; Everything from TD386's old place to the end of memory (with the debugger in it) is copied to
; DEBUGGER_ADDRESS and DEBUGGER_TABLE filled, which shows the copy at the old addresses. Then DOS ends the debugger in the program's memory, which
; frees all of it, with INT_21_DONE as its terminate address.
MON_SPLIT_MEMORY:
	mov	KEPT_AX, ax
	mov	DEBUGGER_STARTS, 0
	push	es
	mov	ax, SEL_VECTORS
	mov	es, ax
	mov	eax, OLD_INT_0
	mov	es:[0], eax
	pop	es
	movzx	esi, START_AT		; the PSP
	sub	si, 10h
	shl	esi, 4
	add	esi, PAGE_SIZE-1
	and	si, not (PAGE_SIZE-1)
	mov	COPIED_FROM_ADDRESS, esi
	mov	ecx, CONVENTIONAL_END
	sub	ecx, esi
	shr	esi, 4
	mov	COPIED_FROM, si
	mov	edi, DEBUGGER_AT
	call	COPY_MEMORY
	xor	eax, eax
	mov	ax, word ptr [ebp].FR_DS
	sub	ax, COPIED_FROM		; the debugger's DS in the copy
	shl	eax, 4
	add	eax, DEBUGGER_ADDRESS
	mov	bx, SEL_WORK_1
	mov	[bx].DS_BASE, ax
	shr	eax, 16
	mov	[bx].DS_BASE_16, al
	mov	dx, PAGE_SIZE/4
	mov	eax, PAGE_OPEN
	mov	cx, COPIED_FROM
	shr	cx, 8			; pages below the copied part
	sub	dx, cx
	mov	di, DEBUGGER_TABLE_AT
@@1:
	stosd
	add	eax, PAGE_SIZE
	loop	@@1
	mov	ebx, eax
	mov	eax, DEBUGGER_ADDRESS
	or	ax, PAGE_OPEN
	mov	cx, dx
	mov	dx, PAGE_SIZE/4-VIDEO_PAGE
	sub	cx, dx
@@2:
	stosd
	add	eax, PAGE_SIZE
	add	ebx, PAGE_SIZE
	loop	@@2
	mov	eax, ebx		; from the video memory on
	mov	cx, dx
@@3:
	stosd
	add	eax, PAGE_SIZE
	loop	@@3
	mov	ax, SEL_DRIVER
	mov	es, ax
	mov	di, INTERFACE_ADDRESS
	mov	di, es:[di+DRV_SPARE_SEGMENT-DRV_DEBUGGER_PATH]
	movzx	eax, word ptr es:[di]
	mov	DRV_SPARE_SEGMENT, ax
	dec	eax
	shl	eax, 4
	mov	bx, SEL_BLOCK_HEADER
	mov	[bx].DS_BASE, ax
	shr	eax, 16
	mov	[bx].DS_BASE_16, al
	mov	[bx].DS_BASE_24, ah
	push	ds
	pop	es
	mov	ax, SEL_BLOCK_HEADER
	mov	ds, ax
	xor	si, si
	mov	di, offset BLOCK_HEADER
	movsd
	movsd
	movsd
	movsd
	push	es
	pop	ds
	mov	dx, KEPT_AX
	mov	eax, PSP_TERMINATE
	call	POINT_TO
	mov	ax, DRV_INT_21_DONE
	stosw
	mov	ax, DRIVER_SEGMENT
	stosw
	mov	ax, DOS_EXIT*256
	call	DOS_CALL
	mov	bx, -1
	mov	ah, DOS_ALLOCATE
	call	DOS_CALL		; (how much is free: nobody looks at BX)
	mov	di, DRV_SPARE_SEGMENT
	mov	ah, DOS_FREE
	call	DOS_CALL
	mov	bx, -1
	mov	ah, DOS_ALLOCATE
	call	DOS_CALL
	mov	MEMORY_IS_SPLIT, 1
	mov	DEBUGGER_RUNS, 0
	call	SWITCH_MEMORY
	ret

; Makes a memory block with a PSP for the program (up to 64K), for a program that DOS does not load.
; AX is the parent, whose memory end the PSP gets. Returns its segment in AX, or 0.
MON_MAKE_PSP:
	push	ax
	in	al, PIC_1_MASK
	mov	KEPT_IRQ_MASK, al
	or	al, MASK_KEYBOARD
	out	PIC_1_MASK, al
	call	SWITCH_MEMORY
	mov	ah, DOS_ALLOCATE
	mov	bx, -1
	call	DOS_CALL
	cmp	bx, 1000h
	jbe	short @@1
	mov	bx, 1000h
@@1:
	mov	ah, DOS_ALLOCATE
	call	DOS_CALL
	pop	dx
	mov	cx, 0
	jb	short @@2
	mov	PROGRAM_PSP, ax
	mov	eax, PSP_MEMORY_END
	call	POINT_TO
	mov	ax, es:[di]
	mov	word ptr CALL_ESI, ax
	mov	dx, PROGRAM_PSP
	mov	bx, dx
	dec	bx
	mov	ah, DOS_MAKE_PSP
	call	DOS_CALL
	movzx	ebx, PROGRAM_PSP
	shl	ebx, 4
	mov	di, SEL_WORK_2
	mov	[di].DS_BASE, bx
	shr	ebx, 16
	mov	[di].DS_BASE_16, bl
	mov	ax, SEL_WORK_2
	mov	es, ax
	mov	word ptr es:[PSP_ENVIRONMENT], 0
	mov	cx, PROGRAM_PSP
@@2:
	push	cx
	call	SWITCH_MEMORY
	mov	al, KEPT_IRQ_MASK
	out	PIC_1_MASK, al
	pop	ax
	ret

; The end of such a program CX: closes its files, makes DX the current program, and frees every block
; that belongs to CX.
MON_FREE_PSP:
	in	al, PIC_1_MASK
	mov	KEPT_IRQ_MASK, al
	or	al, MASK_KEYBOARD
	out	PIC_1_MASK, al
	mov	PROGRAM_PSP, cx
	mov	KEPT_AX, dx
	call	SWITCH_MEMORY
	mov	ax, SEL_WORK_2
	mov	es, ax
	mov	ax, es:[PSP_ENVIRONMENT]
	and	ax, ax
	je	short @@1
	mov	di, ax
	mov	ah, DOS_FREE
	call	DOS_CALL
@@1:
	mov	bx, PROGRAM_PSP
	mov	ah, DOS_SET_PSP
	call	DOS_CALL
	xor	bx, bx
@@2:
	push	bx
	mov	ah, DOS_CLOSE
	call	DOS_CALL
	pop	bx
	inc	bx
	cmp	bx, PSP_FILES
	jb	@@2
	mov	bx, KEPT_AX
	mov	ah, DOS_SET_PSP
	call	DOS_CALL
	mov	ah, DOS_FREE
	mov	di, PROGRAM_PSP
	call	DOS_CALL
	mov	ah, DOS_LIST_OF_LISTS
	call	DOS_CALL
	mov	edi, offset V86_FRAME
	mov	ax, word ptr [edi].FR_ES
	movzx	eax, ax
	shl	eax, 4
	sub	bx, 2			; the first memory block's segment is before the list
	movzx	ebx, bx
	mov	cx, SEL_MEMORY
	mov	es, cx
	mov	ax, es:[eax+ebx]
	mov	cx, ax
	jmp	short @@4
@@3:
	mov	bx, es:[eax].BLOCK_SIZE
	inc	bx
	shr	eax, 4
	add	ax, bx
@@4:
	movzx	eax, ax
	shl	eax, 4
	mov	bx, es:[eax].BLOCK_OWNER
	cmp	bx, PROGRAM_PSP
	jne	short @@5
	push	es
	push	eax
	shr	eax, 4
	mov	di, ax
	inc	di
	mov	ah, DOS_FREE
	call	DOS_CALL
	pop	eax
	pop	es
@@5:
	cmp	byte ptr es:[eax], BLOCK_LAST
	jne	@@3
	call	SWITCH_MEMORY
	mov	al, KEPT_IRQ_MASK
	out	PIC_1_MASK, al
	ret

; START_DEBUGGER is through, DL being 0, 1 or 2: a message that the debugger's file cannot be started,
; or (1) is the wrong one, and TD386 ends.
MON_DEBUGGER_ENDED:
	mov	si, offset CANNOT_EXECUTE
	mov	bx, offset CANNOT_EXECUTE_END
	cmp	dl, 1
	jne	short @@1
	mov	si, offset WRONG_DEBUGGER
	mov	bx, offset WRONG_DEBUGGER_END
@@1:
	push	bx
	call	PUT_TEXT
	push	ds
	pop	es
	mov	si, DRV_DEBUGGER_PATH
	mov	ax, SEL_DRIVER
	mov	ds, ax
	call	PUT_TEXT
	push	es
	pop	ds
	pop	si
	call	PUT_TEXT
	mov	al, 0FFh
	jmp	EXIT_WITH_CODE
PUT_TEXT:
	lodsb
	and	al, al
	je	short @@1
	mov	dl, al
	mov	ah, DOS_PUT_CHAR
	push	si
	push	ds
	push	es
	pop	ds
	call	DOS_CALL
	pop	ds
	pop	si
	jmp	PUT_TEXT
@@1:
	ret

; Writes the address of PROGRAM_CALL_1 into the program at ES:DI. DX:AX is the debugger's routine for
; its calls.
MON_SET_CALL_1:
	mov	CALL_1_ROUTINE, ax
	mov	CALL_1_ROUTINE+2, dx
	push	di
	call	SWITCH_MEMORY
	pop	di
	mov	dx, word ptr [ebp].FR_ES
	movzx	eax, di
	call	POINT_TO
	mov	ax, DRV_PROGRAM_CALL_1
	stosw
	mov	ax, DRIVER_SEGMENT
	stosw
	call	SWITCH_MEMORY
	ret

; The program called PROGRAM_CALL_1. CX is its BX.
MON_PROGRAM_CALL_1:
	mov	ax, word ptr [ebp].FR_SS
	mov	PROGRAM_SS, ax
	mov	eax, [ebp].FR_ESP
	mov	PROGRAM_ESP, eax
	mov	eax, [bp].FR_EIP
	mov	CALLED_FROM, eax
	mov	ax, word ptr [bp].FR_CS
	mov	CALLED_FROM_CS, ax
	mov	ax, word ptr CALLER_ECX
	mov	word ptr CALLER_EBX, ax
	mov	bx, offset CALL_1_ROUTINE
	jmp	STOP_AT

; How much memory is free in the program's memory: AX paragraphs.
MON_FREE_MEMORY:
	in	al, PIC_1_MASK
	mov	KEPT_IRQ_MASK, al
	or	al, MASK_KEYBOARD
	out	PIC_1_MASK, al
	call	SWITCH_MEMORY
	mov	bx, -1
	mov	ah, DOS_ALLOCATE
	call	DOS_CALL
	push	bx
	call	SWITCH_MEMORY
	mov	al, KEPT_IRQ_MASK
	out	PIC_1_MASK, al
	pop	ax
	ret

; Runs the command DS:DX in the program's memory with COMMAND.COM, or COMMAND.COM alone for DX 0.
; AX is the exit code, -1 when it did not start.
MON_SHELL:
	mov	di, SHELL_PATH_END
	and	di, di
	jne	short @@1
	mov	ax, -1
	ret
@@1:
	push	dx
	mov	si, offset SHELL_PATH
	mov	di, DRV_PROGRAM_PATH
	mov	dx, di
	mov	ax, SEL_DRIVER
	mov	es, ax
	call	COPY_TEXT
	pop	si
	mov	di, DRV_COMMAND_TAIL
	inc	di
	mov	bx, di
	and	si, si
	je	short @@2
	mov	ax, '/ '
	stosw
	mov	ax, ' c'
	stosw
	push	ds
	mov	ax, SEL_WORK_1
	mov	ds, ax
	call	COPY_TEXT
	pop	ds
	mov	cx, di
	sub	cx, bx
	mov	es:[bx-1], cl
	dec	di
	mov	al, ' '			; (no CR comes after it)
	stosb
	jmp	short @@3
@@2:
	mov	cx, di
	sub	cx, bx
	mov	es:[bx-1], cl
	xor	al, al
	stosb
@@3:
	mov	ax, NEW_ENVIRONMENT
	mov	di, DRV_PROGRAM_EXEC
	mov	es:[di], ax
	call	SWITCH_MEMORY
	mov	bx, DRV_PROGRAM_EXEC
	mov	si, DRIVER_SEGMENT
	mov	dx, DRV_PROGRAM_PATH
	mov	di, DRIVER_SEGMENT
	mov	ax, DOS_EXEC*256
	inc	IN_SHELL
	call	DOS_CALL
	mov	ax, -1
	jb	short @@4
	mov	ah, DOS_EXIT_CODE
	call	DOS_CALL
@@4:
	push	ax
	dec	IN_SHELL
	call	SWITCH_MEMORY
	pop	ax
	ret

; Which interrupts are to go to the debugger's handlers while the program runs: AL FFh all but 24h,
; AL 0 only 24h.
MON_USE_HOOKS:
	mov	word ptr ALL_HOOKS, ax
	ret

; Saves (AL 36h) or restores (26h) the state of the program's coprocessor at DS:DX: a byte, not 0
; when it is real, and FPU_STATE_SIZE bytes.
MON_FPU_STATE:
	push	ax
	push	cx
	mov	bx, SEL_DRIVER
	mov	es, bx
	mov	di, DRV_FPU_OPERATION
	stosb
	cmp	al, FPU_RESTORE
	jne	short @@1
	push	ds
	mov	di, DRV_FPU_STATE
	mov	si, dx
	mov	ax, SEL_WORK_1
	mov	ds, ax
	mov	cx, FPU_STATE_SIZE/2
	rep movsw
	pop	ds
@@1:
	push	dx
	call	SWITCH_MEMORY
	mov	ax, PROGRAM_SS
	mov	CALL_SS, ax
	mov	eax, PROGRAM_ESP
	mov	CALL_ESP, eax
	mov	ax, DRV_DO_FPU_STATE
	mov	bx, DRIVER_SEGMENT
	mov	si, bx
	mov	di, bx
	call	CALL_DRIVER_AT
	call	SWITCH_MEMORY
	pop	dx
	pop	di
	pop	ax
	cmp	al, FPU_SAVE
	jne	short @@2
	mov	si, DRV_FPU_STATE
	mov	bx, DRV_FPU_IS_REAL
	push	ds
	mov	ax, SEL_WORK_1
	mov	es, ax
	mov	ax, SEL_DRIVER
	mov	ds, ax
	mov	al, [bx]
	stosb
	mov	di, dx
	mov	cx, FPU_STATE_SIZE/2
	rep movsw
	pop	ds
@@2:
	ret

; DX:CX: where the debugger wants exceptions of the program (ERROR_HANDLER).
MON_SET_ERROR_HANDLER:
	mov	ERROR_HANDLER, cx
	mov	ERROR_HANDLER+2, dx
	ret

; The debugger wants EMS memory: AX 1 if there is a page frame.
MON_START_EMS:
	mov	ax, EMS_FRAME_SEGMENT
	and	ax, ax
	je	short @@1
	mov	ax, EMS_FRAME_SEGMENT
	shr	ax, 6
	add	ax, DEBUGGER_TABLE_AT
	mov	EMS_ENTRIES, ax
	mov	eax, OTHERS_END
	mov	EMS_NEXT, eax
	mov	EMS_START, eax
	mov	ax, 1
@@1:
	ret

; The program's page frame, and the debugger's.
MON_PROGRAM_EMS:
	mov	EMS_CLOSED, 0
	ret
MON_DEBUGGER_EMS:
	call	CLOSE_FRAME
	mov	EMS_CLOSED, 1
	ret

; DX:CX: DEBUGGER_AREA in the driver.
MON_GET_DEBUGGER_AREA:
	mov	dx, DRIVER_SEGMENT
	mov	cx, DRV_DEBUGGER_AREA
	ret

; Lets the debugger's handler for interrupt BH run: in the debugger's memory and with its registers,
; through the driver's DO_INTERRUPT. Everything that the switch changes is kept on the stack.
RUN_DEBUGGER_INTERRUPT:
	push	es
	push	dx
	mov	dx, bx
	mov	bx, SEL_DRIVER
	mov	es, bx
	mov	bx, DRV_DO_INTERRUPT_NUMBER
	mov	es:[bx], dh
	pop	dx
	pop	es
	push	DEBUGGER_SS
	push	DEBUGGER_ESP
	push	PROGRAM_SS
	push	PROGRAM_ESP
	push	IN_HOOK
	push	CALLER_EBP
	push	CALLER_ECX
	push	CALL_RETURN
	call	SWITCH_MEMORY
	mov	CALL_ESI, esi
	mov	CALL_EDI, edi
	mov	esi, CALLER_EBP
	mov	CALL_EBP, esi
	mov	eax, CALLER_EAX
	mov	ebx, CALLER_EBX
	mov	si, word ptr [ebp].FR_DS
	mov	di, word ptr [ebp].FR_ES
	push	ebp
	call	RUN_INTERRUPT
	mov	ebp, CALLER_EBP
	mov	KEPT_EBP, ebp
	pop	ebp
	mov	CALLER_EAX, eax
	mov	CALLER_EBX, ebx
	lahf
	or	ah, IOPL_HIGH
	mov	byte ptr [ebp].FR_EFLAGS+1, ah
	mov	eax, V86_FRAME.FR_ES
	mov	[ebp].FR_ES, eax
	mov	eax, V86_FRAME.FR_DS
	mov	[ebp].FR_DS, eax
	mov	eax, V86_FRAME.FR_FS
	mov	[ebp].FR_FS, eax
	mov	eax, V86_FRAME.FR_GS
	mov	[ebp].FR_GS, eax
	call	SWITCH_MEMORY
	pop	CALL_RETURN
	pop	CALLER_ECX
	pop	CALLER_EBP
	pop	IN_HOOK
	pop	PROGRAM_ESP
	pop	PROGRAM_SS
	pop	DEBUGGER_ESP
	pop	DEBUGGER_SS
	ret

; A handler of the debugger calls the program's old handler of interrupt BH: with the hook taken out.
MON_OLD_INTERRUPT:
	mov	ebx, CALLER_EBX
	movzx	bx, bh
	shl	bx, 2
	push	word ptr HOOKS+2[bx]
	push	word ptr HOOKS[bx]
	push	bx
	mov	word ptr HOOKS[bx], -1
	mov	word ptr HOOKS+2[bx], -1
	mov	bx, word ptr CALLER_EBX
	push	bx
	push	es
	movzx	ebx, word ptr [ebp].FR_SS
	mov	DEBUGGER_SS, bx
	mov	eax, [ebp].FR_ESP
	add	eax, 2
	mov	DEBUGGER_ESP, eax
	shl	ebx, 4
	add	ebx, eax
	mov	ax, SEL_MEMORY
	mov	es, ax
	mov	bx, es:[ebx-2]		; the BX that the caller pushed
	pop	es
	mov	word ptr CALLER_EBX, bx
	pop	bx
	call	RUN_DEBUGGER_INTERRUPT
	mov	ax, DEBUGGER_SS
	mov	word ptr [ebp].FR_SS, ax
	mov	eax, DEBUGGER_ESP
	mov	[ebp].FR_ESP, eax
	pop	bx
	pop	word ptr HOOKS[bx]
	pop	word ptr HOOKS+2[bx]
	pop	ax			; the return address, and what DISPATCH has pushed
	pop	eax
	pop	eax
	pop	eax
RESUME_AFTER_HOOK:
	pop	eax
	mov	eax, V86_FRAME.FR_EFLAGS
	mov	[ebp].FR_EFLAGS, eax
	mov	ebp, KEPT_EBP
	mov	eax, CALLER_EAX
	mov	ebx, CALLER_EBX
	mov	VIRTUAL_MODE, 1
	clts
	iretd

; No function.
MON_BAD_2E:
	int	0DDh

; The driver's STOP_AFTER_DOS: the break key was pressed inside DOS, and DOS is done now; or, with
; FORCED_BREAK, the key was pressed twice and DOS has called INT 23h. A frame for the debugger, and on
; with BREAK_ROUTINE.
MON_BREAK:
	pushad
	cmp	FORCED_BREAK, 0
	je	short @@1
	mov	ax, SEL_MEMORY
	mov	es, ax
	mov	eax, KEPT_INT_23
	mov	es:[23h*4], eax
	jmp	short @@2
@@1:
	call	END_KEYBOARD
@@2:
	mov	dx, word ptr [ebp].FR_SS
	mov	PROGRAM_SS, dx
	mov	eax, [ebp].FR_ESP
	lea	ebx, [eax+0Ah]
	mov	PROGRAM_ESP, ebx
	call	POINT_TO
	mov	ax, es:[di]
	mov	word ptr CALLER_EBX, ax
	push	dword ptr es:[di+6]
	push	dword ptr es:[di+2]
	call	SWITCH_MEMORY
	mov	eax, DEBUGGER_ESP
	sub	ax, 0Ch
	mov	[ebp].FR_ESP, eax
	mov	dx, DEBUGGER_SS
	mov	word ptr [ebp].FR_SS, dx
	call	POINT_TO
	pop	dword ptr es:[di+4]
	pop	dword ptr es:[di+8]
	cmp	KEEP_INTERRUPTS, 0
	je	short @@3
	mov	ax, es:[di+0Ah]
	call	VIRTUAL_FLAGS
	mov	es:[di+0Ah], ax
	or	byte ptr [ebp].FR_EFLAGS+1, IOPL_HIGH
@@3:
	and	byte ptr [ebp].FR_EFLAGS+1, not IF_HIGH
	call	DEBUGGER_IRQ_MASK
	cmp	FORCED_BREAK, 0
	jne	short @@4
	mov	byte ptr [ebp-2*4-4-2-4], 0Ah	; AL in the PUSHAD at the start, for the debugger
	jmp	short @@5
@@4:
	mov	FORCED_BREAK, 0
	mov	byte ptr [ebp-2*4-4-2-4], 1
@@5:
	mov	ax, BREAK_ROUTINE
	mov	word ptr [ebp].FR_EIP, ax
	mov	ax, BREAK_ROUTINE+2
	mov	word ptr [ebp].FR_CS, ax
	popad
	ret

; Acknowledges a keyboard interrupt.
END_KEYBOARD:
	in	al, PORT_B
	mov	ah, al
	or	al, KEYBOARD_ACKNOWLEDGE
	out	PORT_B, al
	mov	al, ah
	out	PORT_B, al
	mov	al, PIC_END
	out	PIC_1, al
	ret

; The break key: CL its scan code, CH the shift keys, DX:AX the debugger's routine.
MON_SET_BREAK_KEY:
	mov	BREAK_SCAN_CODE, cl
	mov	BREAK_SHIFTS, ch
	mov	BREAK_ROUTINE, ax
	mov	BREAK_ROUTINE+2, dx
	ret

; The program goes on inside DOS, at the start of its INT 21h.
MON_RUN_IN_DOS:
	pushad
	mov	bx, DRIVER_SEGMENT
	mov	word ptr [bp].FR_CS, bx
	movzx	ebx, DRV_JUMP_TO_EBX
	mov	[bp].FR_EIP, ebx
	push	es
	push	di
	mov	ax, SEL_DRIVER
	mov	es, ax
	mov	di, DRV_DOS_DEPTH
	inc	word ptr es:[di]
	pop	di
	pop	es
	mov	ebx, PARENT_RETURN
	mov	CALLER_EBX, ebx
	jmp	ENTER_PROGRAM

; The same as MON_SET_CALL_1 and MON_PROGRAM_CALL_1 for the second routine.
MON_SET_CALL_2:
	mov	CALL_2_ROUTINE, ax
	mov	CALL_2_ROUTINE+2, dx
	push	di
	call	SWITCH_MEMORY
	pop	di
	mov	dx, word ptr [ebp].FR_ES
	movzx	eax, di
	call	POINT_TO
	mov	ax, DRV_PROGRAM_CALL_2
	stosw
	mov	ax, DRIVER_SEGMENT
	stosw
	call	SWITCH_MEMORY
	ret
MON_PROGRAM_CALL_2:
	mov	ax, word ptr [ebp].FR_SS
	mov	PROGRAM_SS, ax
	mov	eax, [ebp].FR_ESP
	mov	PROGRAM_ESP, eax
	mov	eax, [bp].FR_EIP
	mov	CALLED_FROM, eax
	mov	ax, word ptr [bp].FR_CS
	mov	CALLED_FROM_CS, ax
	mov	ax, word ptr CALLER_ECX
	mov	word ptr CALLER_EBX, ax
	mov	bx, offset CALL_2_ROUTINE
	jmp	STOP_AT

; DX:CX as the vector of interrupt AL in VECTOR_COPY.
MON_SET_VECTOR:
	push	es
	push	bx
	push	SEL_VECTOR_COPY
	pop	es
	movzx	bx, al
	shl	bx, 2
	mov	ax, dx
	shl	eax, 16
	mov	ax, cx
	mov	es:[bx], eax
	pop	bx
	pop	es
	ret

; Copies a text with its 0. CX: its length.
COPY_PATH:
	xor	cx, cx
@@1:
	lodsb
	stosb
	inc	cx
	and	al, al
	jne	@@1
	dec	cx
	ret

; The program is stopped for an interrupt that goes to the debugger: the frame of the interrupt goes on
; the debugger's stack.
LEAVE_PROGRAM:
	pushad
	mov	dx, word ptr [ebp].FR_SS
	mov	PROGRAM_SS, dx
	mov	eax, [ebp].FR_ESP
	mov	PROGRAM_ESP, eax
	call	SWITCH_MEMORY
	mov	eax, DEBUGGER_ESP
	sub	ax, INTERRUPT_FRAME
	mov	[ebp].FR_ESP, eax
	mov	dx, DEBUGGER_SS
	mov	word ptr [ebp].FR_SS, dx
	call	POINT_TO
	mov	ax, word ptr [ebp].FR_EIP
	stosw
	mov	ax, word ptr [ebp].FR_CS
	stosw
	mov	ax, word ptr [ebp].FR_EFLAGS
	call	VIRTUAL_FLAGS
	stosw
	mov	word ptr [ebp].FR_EFLAGS, ax
	or	byte ptr [ebp].FR_EFLAGS+1, IOPL_HIGH
	call	DEBUGGER_IRQ_MASK
	popad
	ret

; ---- instructions that virtual-86 mode refuses ----

; A general protection fault. The error code is on top of the FRAME here. In the program: with I/O
; privilege level 0 the CLI, STI, PUSHF, POPF, INT and IRET, which change VIRTUAL_IF in place of the
; real interrupt flag; and any IN, OUT, INS and OUTS whose port has a breakpoint. Everything
; else is an error.
PROTECTION_FAULT:
	cmp	DEBUGGER_RUNS, 0
	jne	UNEXPECTED
	mov	SAVED_ECX, ecx
	mov	SAVED_ESI, esi
	mov	SAVED_EDI, edi
	pop	ERROR_CODE
	push	ebp
	mov	ebp, esp
	push	cx
	push	edx
	push	esi
	push	edi
	xor	cx, cx
	movzx	esi, word ptr [ebp].FR_CS
	shl	esi, 4
	add	esi, [ebp].FR_EIP
	mov	ax, SEL_MEMORY
	mov	es, ax
	xor	bx, bx
	mov	ax, es:[esi]
	inc	esi			; BX: BH the prefixes, CX the instruction's length so far
	inc	cx
	cmp	al, OPERAND_SIZE
	jne	short @@1
	inc	bh
	mov	al, ah
	inc	esi
	inc	cx
@@1:
	mov	IS_INT_INSTRUCTION, 0
	cmp	KEEP_INTERRUPTS, 0
	je	short @@2
	cmp	al, OP_IRET
	je	DO_IRET
	cmp	al, OP_INT
	je	DO_INT
	cmp	al, OP_PUSHF
	je	DO_PUSHF
	cmp	al, OP_POPF
	je	DO_POPF
	cmp	al, OP_CLI
	je	DO_CLI
	cmp	al, OP_STI
	je	DO_STI
@@2:
	mov	ah, al
	and	ah, 0F4h		; E4 to E7 and EC to EF: IN and OUT
	cmp	ah, 0E4h
	je	DO_IN_OUT
	mov	STRING_BASE, -1
	sub	esi, 2
	xor	cx, cx
@@3:
	inc	esi
	inc	cx
	mov	al, es:[esi]
	cmp	al, ADDRESS_SIZE
	je	short @@5
	cmp	al, OPERAND_SIZE
	je	short @@4
	mov	ah, al
	and	ah, 0E7h		; 26, 2E, 36, 3E: ES to DS
	cmp	ah, 26h
	je	short @@7
	mov	ah, al
	and	ah, 0FEh		; 64, 65: FS and GS
	cmp	ah, 64h
	je	short @@8
	cmp	al, OP_REP
	je	short @@6
	mov	ah, al
	and	ah, 0FCh		; 6C to 6F: INS and OUTS
	cmp	ah, 6Ch
	je	DO_STRING_IO
	pop	edi
	pop	esi
	pop	edx
	pop	cx
	pop	ebp
	push	ERROR_CODE
	jmp	UNEXPECTED
@@4:
	or	bh, PX_OPERAND
	jmp	@@3
@@5:
	or	bh, PX_ADDRESS
	jmp	@@3
@@6:
	or	bh, PX_REP
	jmp	@@3
; bug: the segment prefixes spoil what is needed for the rest of the instruction. SI is a part of ESI, its
; address, and BX here clears BH, the prefixes before this one.
@@7:
	and	ax, 18h
	shr	ax, 2
	mov	bx, ax
	mov	si, SEGMENT_FIELDS[bx]	; where the segment is in FRAME
	movzx	eax, word ptr [bp+si]
	shl	eax, 4
	mov	STRING_BASE, eax
	jmp	@@3
@@8:
	and	ax, 1
	shl	ax, 2
	mov	si, ax
	movzx	eax, word ptr [bp+si].FR_FS
	shl	eax, 4
	mov	STRING_BASE, eax
	jmp	@@3

; IN and OUT. DI chooses one of the four; the breakpoints are looked at after the instruction.
DO_IN_OUT:
	add	word ptr [ebp].FR_EIP, cx
	test	al, 8			; bit 3: the port is in DX
	jne	short @@1
	movzx	dx, byte ptr es:[esi]
	inc	word ptr [ebp].FR_EIP
@@1:
	and	ax, 3
	shl	al, 1
	mov	di, ax
	xor	eax, eax
	mov	bl, ACCESS_IN
	call	IN_OUT_ROUTINES[di]
	movzx	edx, dx
	mov	cx, 1
	call	FIND_BREAK
	jae	short IN_OUT_BREAK
	pop	edi
	pop	esi
	pop	edx
	pop	cx
	test	byte ptr [ebp].FR_EFLAGS+1, TF_HIGH
	je	GO_BACK
SINGLE_STEP:
	mov	byte ptr INTERRUPT, EXC_DEBUG
	mov	ebx, dr6
	or	bh, DR6_SINGLE_STEP/256
	mov	dr6, ebx
	jmp	CLEAR_STEP
IN_OUT_BREAK:
	mov	byte ptr INTERRUPT, al	; AL: the breakpoint's number
	pop	edi
	pop	esi
	pop	edx
	pop	cx
	mov	al, byte ptr INTERRUPT
	jmp	REPORT_BREAK

DO_IN_BYTE:
	in	al, dx
	mov	byte ptr CALLER_EAX, al
	ret
DO_IN_WORD:
	and	bh, bh
	jne	short @@1
	in	ax, dx
	mov	word ptr CALLER_EAX, ax
	ret
@@1:
	in	eax, dx
	mov	CALLER_EAX, eax
	ret
DO_OUT_BYTE:
	mov	bl, ACCESS_OUT
	mov	al, byte ptr CALLER_EAX
	out	dx, al
	ret
DO_OUT_WORD:
	mov	bl, ACCESS_OUT
	and	bh, bh
	jne	short @@1
	mov	ax, word ptr CALLER_EAX
	out	dx, ax
	ret
@@1:
	mov	eax, CALLER_EAX
	out	dx, eax
	ret

; INS and OUTS, once or with REP, until a breakpoint fits.
; bug: SI and DI always go up, whatever the direction flag says, and REP with CX 0 runs 65,536 times.
DO_STRING_IO:
	mov	INSTRUCTION_LENGTH, cx
	movzx	ecx, word ptr [bp].FR_ES
	mov	si, offset SAVED_EDI
	test	al, 2
	je	short @@1
	or	bh, PX_OUT
	mov	si, offset SAVED_ESI
	cmp	STRING_BASE, -1
	jne	short @@2
	movzx	ecx, word ptr [bp].FR_DS
@@1:
	shl	ecx, 4
	mov	STRING_BASE, ecx
@@2:
	movzx	esi, word ptr [si]
	add	esi, STRING_BASE
	mov	ax, SEL_MEMORY
	mov	fs, ax
; The size: 0 a byte, 1 a word, 2 a dword.
; bug: AX is SEL_MEMORY now, not the opcode, and so always 0 here: the words and dwords are done as bytes.
	and	ax, 1
	je	short @@3
	test	bh, PX_OPERAND
	je	short @@3
	inc	ax
@@3:
	shl	ax, 1
	mov	di, offset INS_ROUTINES
	mov	bl, ACCESS_IN
	test	bh, PX_OUT
	je	short @@4
	mov	di, offset OUTS_ROUTINES
	mov	bl, ACCESS_OUT
@@4:
	add	di, ax
	mov	di, [di]
@@5:
	xor	eax, eax
	call	di
	push	bx
	push	dx
	push	esi
	push	di
	mov	cx, 1
	call	FIND_BREAK
	pop	di
	pop	esi
	pop	edx
	pop	bx
	pushf
	test	bh, PX_REP
	je	short @@6
	dec	word ptr SAVED_ECX
@@6:
	popf
	jae	short @@8
	test	bh, PX_REP
	je	short @@7
	cmp	word ptr SAVED_ECX, 0
	jne	@@5
@@7:
	mov	ax, INSTRUCTION_LENGTH
	add	word ptr [ebp].FR_EIP, ax
	pop	edi
	pop	esi
	pop	edx
	pop	cx
	mov	ecx, SAVED_ECX
	mov	esi, SAVED_ESI
	mov	edi, SAVED_EDI
	jmp	GO_BACK_NOW
@@8:
	mov	byte ptr INTERRUPT, al
	test	bh, PX_REP
	jne	short @@9
	mov	ax, INSTRUCTION_LENGTH
	add	word ptr [ebp].FR_EIP, ax
@@9:
	pop	edi
	pop	esi
	pop	edx
	pop	cx
	mov	ecx, SAVED_ECX
	mov	esi, SAVED_ESI
	mov	edi, SAVED_EDI
	mov	al, byte ptr INTERRUPT
	jmp	REPORT_BREAK

DO_INSB:
	in	al, dx
	mov	fs:[esi], al
	inc	esi
	inc	word ptr SAVED_EDI
	ret
DO_INSW:
	in	ax, dx
	mov	fs:[esi], ax
	add	esi, 2
	add	word ptr SAVED_EDI, 2
	ret
DO_INSD:
	in	eax, dx
	mov	fs:[esi], eax
	add	esi, 4
	add	word ptr SAVED_EDI, 4
	ret
DO_OUTSB:
	mov	al, fs:[esi]
	inc	esi
	inc	word ptr SAVED_ESI
	out	dx, al
	ret
DO_OUTSW:
	mov	ax, fs:[esi]
	add	esi, 2
	add	word ptr SAVED_ESI, 2
	out	dx, ax
	ret
DO_OUTSD:
; bug: a word is read, but a dword is written (never reached: see DO_STRING_IO)
	mov	ax, fs:[esi]
	add	esi, 4
	add	word ptr SAVED_ESI, 4
	out	dx, eax
	ret

; INT n: goes on as if the interrupt had come through its own gate. When a breakpoint watches writes,
; the stack is looked at first.
DO_INT:
	mov	al, es:[esi]
	mov	byte ptr INTERRUPT, al
	inc	cx
	add	word ptr [ebp].FR_EIP, cx
	test	WATCHED, ACCESS_WRITE
	je	short DO_INT_NOW
	movzx	edi, word ptr [ebp].FR_SS
	shl	edi, 4
	movzx	eax, word ptr [ebp].FR_ESP
	add	edi, eax
	mov	ax, SEL_MEMORY
	mov	es, ax
	lea	edx, [edi-INTERRUPT_FRAME]
	push	edx
	mov	bl, ACCESS_WRITE
	mov	cx, INTERRUPT_FRAME
	call	CHECK_ACCESS
	pop	edx
	jae	INT_BREAK_HIT
DO_INT_NOW:
	pop	edi
	pop	esi
	pop	edx
	pop	cx
	pop	ebp
	mov	al, byte ptr INTERRUPT
	mov	IS_INT_INSTRUCTION, 1
	jmp	REFLECT_INT

DO_PUSHF:
	add	word ptr [ebp].FR_EIP, cx
	and	bh, bh
	jne	short @@2
	sub	word ptr [ebp].FR_ESP, 2
	movzx	edi, word ptr [ebp].FR_SS
	shl	edi, 4
	movzx	eax, word ptr [ebp].FR_ESP
	add	edi, eax
	mov	ax, SEL_MEMORY
	mov	es, ax
	mov	ax, word ptr [ebp].FR_EFLAGS
	and	ah, not IF_HIGH
	or	ah, VIRTUAL_IF
	mov	es:[edi], ax
	mov	cx, 2
@@1:
	test	WATCHED, ACCESS_WRITE
	je	INSTRUCTION_DONE
	mov	edx, edi
	mov	bl, ACCESS_WRITE
	call	CHECK_ACCESS
	jae	BREAK_HIT
	jmp	INSTRUCTION_DONE
@@2:
	sub	word ptr [ebp].FR_ESP, 4
	movzx	edi, word ptr [ebp].FR_SS
	shl	edi, 4
	movzx	eax, word ptr [ebp].FR_ESP
	add	edi, eax
	mov	ax, SEL_MEMORY
	mov	es, ax
	mov	eax, [ebp].FR_EFLAGS
	and	ah, not IF_HIGH
	or	ah, VIRTUAL_IF
	mov	es:[edi], eax
	mov	cx, 4
	jmp	@@1

; IRET and POPF. BX: the bytes that come from the stack.
DO_IRET:
	movzx	edi, word ptr [ebp].FR_SS
	shl	edi, 4
	movzx	eax, word ptr [ebp].FR_ESP
	add	edi, eax
	mov	ax, SEL_MEMORY
	mov	es, ax
	xor	cx, cx
	and	bh, bh
	jne	short @@1
	movzx	eax, word ptr es:[edi]
	mov	[ebp].FR_EIP, eax
	mov	ax, es:[edi+2]
	mov	[ebp].FR_CS, eax
	mov	ax, es:[edi+4]
	mov	bx, INTERRUPT_FRAME
	jmp	short TAKE_FLAGS
@@1:
	mov	eax, es:[edi]
	mov	[ebp].FR_EIP, eax
	mov	ax, es:[edi+4]
	mov	word ptr [ebp].FR_CS, ax
	mov	ax, es:[edi+8]
	mov	bx, 2*INTERRUPT_FRAME
TAKE_FLAGS:
	add	word ptr [ebp].FR_ESP, bx
	mov	cx, bx
	push	ax
	or	ah, IF_HIGH
	and	ah, not IOPL_HIGH
	mov	word ptr [ebp].FR_EFLAGS, ax
	test	WATCHED, ACCESS_READ
	je	short @@1
	mov	edx, edi
	mov	bl, ACCESS_READ
	call	CHECK_ACCESS
	jae	FLAGS_BREAK_HIT
@@1:
	pop	ax
	and	ah, IF_HIGH
	cmp	VIRTUAL_IF, ah
	je	short INSTRUCTION_DONE
	mov	VIRTUAL_IF, ah
	and	ah, ah
	je	short INSTRUCTION_DONE
	xor	cx, cx			; (the instruction pointer is right already)
	jmp	short INTERRUPTS_ON

DO_POPF:
	add	word ptr [ebp].FR_EIP, cx
	movzx	edi, word ptr [ebp].FR_SS
	shl	edi, 4
	movzx	eax, word ptr [ebp].FR_ESP
	add	edi, eax
	mov	ax, SEL_MEMORY
	mov	es, ax
	and	bh, bh
	jne	short @@1
	mov	ax, es:[edi]
	mov	bx, 2
	jmp	TAKE_FLAGS
@@1:
	mov	ax, es:[edi]
	mov	bx, 4
	jmp	TAKE_FLAGS

; CLI and STI. When the interrupts come on again, one that has waited is delivered.
DO_CLI:
	mov	VIRTUAL_IF, 0
	jmp	short SKIP_INSTRUCTION
DO_STI:
	cmp	VIRTUAL_IF, 0
	jne	short SKIP_INSTRUCTION
	mov	VIRTUAL_IF, IF_HIGH
INTERRUPTS_ON:
	test	byte ptr [ebp].FR_EFLAGS+1, TF_HIGH
	jne	short SKIP_INSTRUCTION
	cmp	WAITING_COUNT, 0
	jne	short DELIVER_IRQ
SKIP_INSTRUCTION:
	add	word ptr [ebp].FR_EIP, cx
INSTRUCTION_DONE:
	pop	edi
	pop	esi
	pop	edx
	pop	cx
	test	byte ptr [ebp].FR_EFLAGS+1, TF_HIGH
	je	GO_BACK
	jmp	SINGLE_STEP

; Delivers the waiting request with the highest priority: the first of WAITING_1, and in place of its
; request 2 those of WAITING_2.
DELIVER_IRQ:
	dec	WAITING_COUNT
	add	word ptr [ebp].FR_EIP, cx
	push	ds
	pop	es
	mov	di, offset WAITING_1
	mov	cx, 8
	xor	al, al
	repe scasb
	je	INSTRUCTION_DONE
	dec	byte ptr [di-1]
	lea	bx, [di-1+IRQ_0_INTERRUPT]
	sub	bx, offset WAITING_1
	cmp	bx, IRQ_0_INTERRUPT+2
	jne	short @@1
	mov	di, offset WAITING_2
	mov	cx, 8
	xor	al, al
	repe scasb
	je	INSTRUCTION_DONE
	dec	byte ptr [di-1]
	lea	bx, [di-1+IRQ_8_INTERRUPT]
	sub	bx, offset WAITING_2
@@1:
	mov	INTERRUPT, bx
	jmp	DO_INT_NOW

; A breakpoint on the stack or a port has been hit, AL being its number.
FLAGS_BREAK_HIT:
	pop	bx
	and	bh, IF_HIGH
	mov	VIRTUAL_IF, bh
BREAK_HIT:
	mov	byte ptr INTERRUPT, al
	pop	edi
	pop	esi
	pop	edx
	pop	cx
	mov	al, byte ptr INTERRUPT
	jmp	REPORT_BREAK

; INT n wrote on a watched stack. With no hook, the interrupt is done here before the breakpoint is
; reported.
INT_BREAK_HIT:
	mov	bx, INTERRUPT
	shl	bx, 1
	shl	bx, 1
	cmp	word ptr HOOKS[bx], -1
	jne	DO_INT_NOW
	push	ax
	mov	ax, SEL_MEMORY
	mov	es, ax
	sub	word ptr [ebp].FR_ESP, INTERRUPT_FRAME
	mov	ax, word ptr [ebp].FR_EIP
	mov	es:[edx], ax
	mov	ax, word ptr [ebp].FR_CS
	mov	es:[edx+2], ax
	mov	ax, word ptr [ebp].FR_EFLAGS
	and	ah, not IF_HIGH
	or	ah, VIRTUAL_IF
	mov	es:[edx+4], ax
	mov	ax, SEL_VECTORS
	mov	es, ax
	movzx	eax, word ptr es:[bx]
	mov	[ebp].FR_EIP, eax
	mov	ax, es:[bx+2]
	mov	word ptr [ebp].FR_CS, ax
	mov	VIRTUAL_IF, 0
	pop	ax
	jmp	BREAK_HIT

; Puts the program's interrupt flag into the flags in AX.
VIRTUAL_FLAGS:
	cmp	KEEP_INTERRUPTS, 0
	je	short @@1
	and	ah, not IF_HIGH
	or	ah, VIRTUAL_IF
@@1:
	ret

; The invalid opcode 0F05h, the 286's LOADALL, which loads all registers from the table at 0:800. Only
; what a block move with it (as RAMDRIVE does) needs: the registers, the bases of DS and ES, and
; the REP MOVSW that comes after it.
DO_LOADALL:
	push	ebp
	mov	ebp, esp
	mov	ax, SEL_MEMORY
	mov	es, ax
	movzx	eax, word ptr [ebp].FR_CS
	shl	eax, 4
	add	eax, [ebp].FR_EIP
	pop	ebp
	cmp	dword ptr es:[eax], OP_LOADALL_REP_MOVSW
	jne	UNEXPECTED
	mov	ax, SEL_MEMORY
	mov	es, ax
	mov	bx, LOADALL_TABLE
	mov	ax, es:[bx+34h]
	mov	word ptr CALLER_EAX, ax
	mov	cx, es:[bx+32h]
	mov	dx, es:[bx+30h]
	mov	bp, es:[bx+2Ah]
	mov	si, es:[bx+28h]
	mov	di, es:[bx+26h]
	push	ebp
	mov	ebp, esp
	push	ds
	push	si
	mov	si, SEL_TO
	mov	eax, es:[bx+36h]	; ES's base
	mov	[si].DS_BASE, ax
	shr	eax, 16
	mov	[si].DS_BASE_16, al
	mov	[si].DS_BASE_24, 0
	mov	si, SEL_FROM
	mov	eax, es:[bx+48h]	; DS's base
	mov	[si].DS_BASE, ax
	shr	eax, 16
	mov	[si].DS_BASE_16, al
	mov	[si].DS_BASE_24, 0
	mov	ax, SEL_TO
	mov	es, ax
	mov	ax, SEL_FROM
	mov	ds, ax
	pop	si
	rep movsw
	pop	ds
	add	word ptr [ebp].FR_EIP, 4
	jmp	GO_BACK_NOW

; An exception inside DISPATCH while it wrote to the program's stack or read a vector (BUSY). Meant to
; note a breakpoint there and let the instruction go on. But it is never needed for a page fault: the
; 80386 does not apply the two bits that ARM_BREAKS clears to ring 0.
; bug: it would not work. The error code of the page fault is left on the stack for the IRETD.
FAULT_IN_MONITOR:
	clts
	pop	bx
; bug: this is the low byte of an address in STUBS, not the number, and never 1
	cmp	bl, EXC_DEBUG
	je	short @@1
	or	BUSY, BUSY_PAGE_FAULT
	push	eax
	call	OPEN_PAGES
	pop	eax
	iretd
@@1:
	or	BUSY, BUSY_DEBUG
	mov	ebx, dr7
	mov	KEPT_DR7, ebx
	xor	ebx, ebx
	mov	dr7, ebx
	iretd

; Interrupts 6 and 8 to 0Eh may be exceptions or the program's INT, or requests. An exception has other
; things on the ring 0 stack, or no INT n in front of its address.
MAYBE_EXCEPTION:
	mov	IS_INT_INSTRUCTION, 0
	cmp	byte ptr INTERRUPT, EXC_INVALID_OPCODE
	jne	short @@2
	cmp	DEBUGGER_STARTS, 1	; while the debugger starts: skip two bytes
	jne	short @@1
	push	ebp
	mov	ebp, esp
	inc	[ebp].FR_EIP
	inc	[ebp].FR_EIP
	pop	ebp
	jmp	NOT_EXCEPTION
@@1:
	push	ebp
	mov	ebp, esp
	movzx	ebx, word ptr [ebp].FR_CS
	shl	ebx, 4
	add	ebx, [ebp].FR_EIP
	push	ds
	mov	ax, SEL_MEMORY
	mov	ds, ax
	mov	ax, [ebx-2]
	pop	ds
	pop	ebp
	cmp	ax, OP_INT_6
	je	NOT_EXCEPTION
	jmp	short EXCEPTION
@@2:
	mov	eax, TASK_STATE.TS_ESP0
	sub	eax, esp
	cmp	eax, size FRAME-4	; an interrupt has pushed so much, an exception 4 more
	je	NOT_EXCEPTION
EXCEPTION:
	mov	al, byte ptr INTERRUPT
	cmp	al, EXC_INVALID_OPCODE
	je	DO_LOADALL
	cmp	al, EXC_PROTECTION
	je	PROTECTION_FAULT
	cmp	al, EXC_PAGE_FAULT
	jne	UNEXPECTED
	cmp	BREAKS_ARMED, 0
	je	UNEXPECTED
	cmp	PROGRAM_MAPPED, 0
	je	UNEXPECTED
	mov	ebx, cr2
	cmp	ebx, ONE_MEGABYTE
	jae	UNEXPECTED
	jmp	PAGE_FAULT

REARM_FIRST:
	call	CLOSE_PAGES
	jmp	short REFLECT

; ---- all interrupts ----

MONITOR_DS	dw	SEL_DATA

; All 256 gates come here through STUBS, whose return address gives the number.
DISPATCH:
	cld
	mov	ds, cs:MONITOR_DS
	mov	es, cs:MONITOR_DS
	mov	CALLER_EAX, eax
	mov	CALLER_EBX, ebx
	mov	CALLER_ECX, ecx
	mov	CALLER_EBP, ebp
	cmp	BUSY, 0
	jne	FAULT_IN_MONITOR
	pop	ax
	sub	ax, offset STUBS
	shr	ax, STUB_SHIFT
	mov	INTERRUPT, ax
	cmp	VIRTUAL_MODE, 0
	je	UNEXPECTED		; the monitor's own error
	cmp	PAGES_ARE_OPEN, 0
	jne	REARM_FIRST
REFLECT:
	mov	IS_INT_INSTRUCTION, 0
REFLECT_INT:
	cmp	al, EXC_INVALID_OPCODE
	je	MAYBE_EXCEPTION
	cmp	al, EXC_DOUBLE_FAULT
	jb	short NOT_EXCEPTION
	cmp	al, EXC_PAGE_FAULT
	jbe	MAYBE_EXCEPTION
NOT_EXCEPTION:
	mov	VIRTUAL_MODE, 0
	push	ebp
	mov	ebp, esp
	cmp	STEPPING, 0
	je	short CHECK_DEBUG
	test	byte ptr [ebp].FR_EFLAGS+1, TF_HIGH
	jne	STEPPED
CHECK_DEBUG:
	cmp	byte ptr INTERRUPT, EXC_DEBUG
	jne	short CHECK_FUNCTION
CLEAR_STEP:
	and	byte ptr [ebp].FR_EFLAGS+1, not TF_HIGH
CHECK_FUNCTION:
	cmp	byte ptr INTERRUPT, MONITOR_INTERRUPT
	jne	short @@1
	movzx	bx, byte ptr CALLER_EBX
	cmp	bx, MON_FUNCTIONS_COUNT
	jae	LOAD_EBX
	mov	eax, CALLER_EAX
	push	ebp
	push	esi
	push	edi
	shl	bx, 1
	call	MON_FUNCTIONS[bx]
	pop	edi
	pop	esi
	pop	ebp
	jmp	LOAD_EBX

; INT 21h functions 3Fh and 40h of the debugger with 128 bytes or more, when the buffer ends above the
; memory that DOS sees: in pieces through the driver's IO_BUFFER.
@@1:
	cmp	byte ptr INTERRUPT, 21h
	jne	@@3
	cmp	cx, 128
	jb	@@3
	cmp	DEBUGGER_RUNS, 0
	je	@@3
	cmp	MEMORY_IS_SPLIT, 0
	je	@@3
	cmp	IN_LARGE_CALL, 0
	jne	short @@3
	cmp	byte ptr CALLER_EAX+1, DOS_READ
	je	short @@2
	cmp	byte ptr CALLER_EAX+1, DOS_WRITE
	jne	short @@3
@@2:
	movzx	eax, word ptr [ebp].FR_DS
	shl	eax, 4
	movzx	ebx, dx
	add	eax, ebx
	mov	bx, cx
	add	eax, ebx
	cmp	eax, COPIED_FROM_ADDRESS
	jbe	short @@3
	mov	eax, CALLER_EAX
	mov	CALL_EAX, eax
	mov	eax, CALLER_EBX
	mov	CALL_EBX, eax
	pushad
	movzx	eax, DRV_IO_BUFFER
	mov	CALL_ESP, eax
	mov	bx, DRIVER_SEGMENT
	mov	CALL_SS, bx
	mov	ax, DRV_IO_CHUNKS
	mov	si, word ptr [ebp].FR_DS
	inc	IN_LARGE_CALL
	push	ebp
	call	CALL_DRIVER_AT
	pop	ebp
	dec	IN_LARGE_CALL
	mov	word ptr CALLER_EAX, ax
	and	byte ptr [ebp].FR_EFLAGS, not FLAG_CARRY
	and	cl, FLAG_CARRY
	or	byte ptr [ebp].FR_EFLAGS, cl
	popad
	jmp	GO_BACK

; INT 67h: EMS for the debugger, functions 40h to 48h, from the space between TD386 and the end of the
; extended memory. The program does not get any, but for 4Dh; it may save and restore.
@@3:
	cmp	byte ptr INTERRUPT, 67h
	jne	short @@7
	cmp	EMS_FRAME_SEGMENT, 0
	je	short @@7
	cmp	MEMORY_IS_SPLIT, 0
	je	short @@7
	cmp	DEBUGGER_RUNS, 0
	je	short @@7		; (1: the debugger)
	mov	al, byte ptr CALLER_EAX+1
	cmp	al, 4Dh
	je	short @@7
	cmp	al, EMS_SAVE_MAP
	je	short @@4
	cmp	al, EMS_RESTORE_MAP
	je	short @@4
	movzx	ebx, word ptr [ebp].FR_CS
	shl	ebx, 4
	cmp	ebx, COPIED_FROM_ADDRESS
	jb	short @@7
@@4:
	sub	al, EMS_STATUS
	jb	short @@6
	cmp	al, EMS_FUNCTIONS_COUNT
	jae	short @@6
	pushad
	movzx	si, al
	shl	si, 1
	mov	ax, word ptr CALLER_EAX
	mov	bx, word ptr CALLER_EBX
	call	EMS_FUNCTIONS[si]
	jb	short @@5
	mov	word ptr CALLER_EAX, ax
	mov	word ptr CALLER_EBX, bx
	mov	KEPT_DX, dx
	popad
	mov	dx, KEPT_DX
	jmp	GO_BACK
@@5:
	popad
	jmp	short @@7
@@6:
	mov	byte ptr CALLER_EAX+1, EMS_BAD_FUNCTION
	jmp	GO_BACK

; INT 15h: the block move, and the size of the extended memory (what -e left).
@@7:
	cmp	byte ptr INTERRUPT, 15h
	jne	short @@9
	cmp	byte ptr CALLER_EAX+1, BIOS_BLOCK_MOVE
	jne	short @@8
	call	BLOCK_MOVE
	jmp	LOAD_EBX
@@8:
	cmp	byte ptr CALLER_EAX+1, BIOS_EXTENDED_SIZE
	jne	short @@9
	mov	eax, OTHERS_END
	shr	eax, 10
	sub	ax, 1024
	mov	word ptr CALLER_EAX, ax
	jmp	LOAD_EBX

; INT 9, the keyboard: Ctrl-Alt-Del, the break key, and the state of the shift keys.
@@9:
	cmp	IS_INT_INSTRUCTION, 0
	jne	NOT_WAITING
	cmp	byte ptr INTERRUPT, 9
	jne	NOT_BREAK_KEY
	in	al, KBC_DATA
	cmp	al, SCAN_DEL
	jne	short @@10
	mov	ah, SHIFTS_DOWN
	cmp	ah, SHIFT_CTRL+SHIFT_ALT
	jne	NOT_BREAK_KEY
; To real mode, and on with the BIOS's INT 9, which restarts the machine
	mov	edx, OLD_INT_9
	jmp	LEAVE_PROTECTED_MODE
@@10:
	push	ax
	mov	al, PIC_END
	out	PIC_1, al
	pop	ax
	cmp	PROGRAM_MAPPED, 0
	je	short UPDATE_SHIFTS
	cmp	IN_SHELL, 0
	jne	short UPDATE_SHIFTS
	cmp	al, BREAK_SCAN_CODE
	jne	short UPDATE_SHIFTS
	mov	ah, SHIFTS_DOWN
	cmp	ah, BREAK_SHIFTS
	jne	short UPDATE_SHIFTS
	call	END_KEYBOARD
	push	es
	mov	ax, SEL_DRIVER
	mov	es, ax
	mov	bx, DRV_DOS_DEPTH
	cmp	word ptr es:[bx], 0	; not inside DOS: stop now
	je	BREAK_KEY
	mov	bx, DRV_BREAK_WANTED
	cmp	byte ptr es:[bx], 0	; inside DOS, for the second time: DOS has to stop
	jne	BREAK_KEY_AGAIN
	mov	byte ptr es:[bx], 1	; inside DOS: stop when DOS is done
	pop	es
	jmp	GO_BACK
UPDATE_SHIFTS:
	push	cx
	push	di
	mov	ah, al
	mov	di, offset SHIFT_CODES
	mov	cx, SHIFT_KEYS
	and	al, not KEY_RELEASED
	repne scasb
	jne	short @@2
	mov	al, [di-1+SHIFT_MASKS-SHIFT_CODES]
	and	ah, ah
	jle	short @@1
	or	SHIFTS_DOWN, al
	jmp	short @@2
@@1:
	not	al
	and	SHIFTS_DOWN, al
	push	es
	mov	bx, SEL_MEMORY
	mov	es, bx
	and	es:[BIOS_SHIFTS], al
	pop	es
@@2:
	pop	di
	pop	cx

; A request while the program has its interrupts off (VIRTUAL_IF 0): it waits until they are on.
NOT_BREAK_KEY:
	test	byte ptr [ebp].FR_EFLAGS+1, IOPL_HIGH
	jne	short NOT_WAITING
	cmp	VIRTUAL_IF, 0
	jne	short NOT_WAITING
	mov	bx, INTERRUPT
	cmp	bl, IRQ_0_INTERRUPT
	jb	short @@2
	cmp	bl, IRQ_0_INTERRUPT+8
	jae	short @@2
	push	es
	mov	ax, SEL_MEMORY
	mov	es, ax
	movzx	eax, word ptr [ebp].FR_CS
	shl	eax, 4
	add	eax, [ebp].FR_EIP
	mov	bh, OP_INT
	xchg	bl, bh
	cmp	es:[eax-2], bx
	pop	es
; bug: this should be JE. As it is only an INT n would wait, and requests 0 to 7 go to the program at once,
; although it has its interrupts off.
	jne	short @@2
	mov	bx, INTERRUPT
	sub	bl, IRQ_0_INTERRUPT
	cmp	WAITING_1[bx], 0
	jne	short @@1
	mov	WAITING_1[bx], 1
	inc	WAITING_COUNT
@@1:
	mov	al, PIC_END
	out	PIC_1, al
	jmp	GO_BACK_NOW
@@2:
	cmp	bl, IRQ_8_INTERRUPT
	jb	short NOT_WAITING
	cmp	bl, IRQ_8_INTERRUPT+8
	jae	short NOT_WAITING
	sub	bl, IRQ_8_INTERRUPT
	cmp	WAITING_2[bx], 0
	jne	@@1
	mov	WAITING_2[bx], 1
	mov	WAITING_1+2, 1
	mov	al, PIC_END
	out	PIC_1, al
	inc	WAITING_COUNT
	jmp	GO_BACK_NOW

; Requests in DEBUGGER_IRQS (-q) go to the debugger's handler even while the program runs.
NOT_WAITING:
	mov	IS_INT_INSTRUCTION, 0
	cmp	DEBUGGER_RUNS, 0
	je	short PASS_ON
	cmp	DEBUGGER_IRQS, 0
	je	short PASS_ON
	cmp	DEBUGGER_READY, 0
	je	short PASS_ON
	mov	bx, INTERRUPT
	cmp	bl, IRQ_0_INTERRUPT
	jb	short @@1
	cmp	bl, IRQ_0_INTERRUPT+8
	jae	short @@1
	push	es
	mov	ax, SEL_MEMORY
	mov	es, ax
	movzx	eax, word ptr [ebp].FR_CS
	shl	eax, 4
	add	eax, [ebp].FR_EIP
	mov	bh, OP_INT
	xchg	bl, bh
	cmp	es:[eax-2], bx
	pop	es
	je	short @@1
	mov	bx, INTERRUPT
	sub	bl, IRQ_0_INTERRUPT
	jmp	short @@2
@@1:
	cmp	bl, IRQ_8_INTERRUPT
	jb	short PASS_ON
	cmp	bl, IRQ_8_INTERRUPT+8
	jae	short PASS_ON
	sub	bl, IRQ_8_INTERRUPT-8
@@2:
	xor	bh, bh
	bt	DEBUGGER_IRQS, bx
	jae	short PASS_ON
	mov	bx, INTERRUPT
	mov	bh, bl
	call	RUN_DEBUGGER_INTERRUPT
	jmp	RESUME_AFTER_HOOK

; Passes the interrupt on: to the debugger's hook, if there is one and it is wanted, or to the vector.
; FLAGS, CS and IP go on the virtual stack.
PASS_ON:
	mov	bx, INTERRUPT
	shl	bx, 2
	push	bx
	cmp	IN_SHELL, 0
	jne	short TO_VECTOR
	mov	al, ALL_HOOKS
	cmp	byte ptr INTERRUPT, 24h	; (DOS's critical error)
	jne	short @@1
	not	al
@@1:
	and	al, al
	je	short TO_VECTOR
	cmp	word ptr HOOKS[bx], -1
	jne	TO_HOOK
TO_VECTOR:
	push	edi
	mov	BUSY, 1
	mov	ax, SEL_MEMORY
	mov	es, ax
	sub	word ptr [ebp].FR_ESP, INTERRUPT_FRAME
	jae	short @@2		; a page fault in here is from a breakpoint: see FAULT_IN_MONITOR
; The frame goes over the start of the segment: word by word
	add	word ptr [ebp].FR_ESP, INTERRUPT_FRAME
	movzx	edi, word ptr [ebp].FR_SS
	shl	edi, 4
	movzx	ebx, word ptr [ebp].FR_ESP
	dec	bx
	dec	bx
	mov	ax, word ptr [ebp].FR_EFLAGS
	test	ah, IOPL_HIGH
	jne	short @@1
	and	ah, not IF_HIGH
	or	ah, VIRTUAL_IF
@@1:
	mov	es:[edi+ebx], ax
	dec	bx
	dec	bx
	mov	ax, word ptr [ebp].FR_CS
	mov	es:[edi+ebx], ax
	dec	bx
	dec	bx
	mov	ax, word ptr [ebp].FR_EIP
	mov	es:[edi+ebx], ax
	mov	word ptr [ebp].FR_ESP, bx
	add	edi, ebx
	mov	FRAME_AT, edi
	jmp	short @@4
@@2:
	movzx	edi, word ptr [ebp].FR_SS
	shl	edi, 4
	movzx	eax, word ptr [ebp].FR_ESP
	add	edi, eax
	mov	FRAME_AT, edi
	mov	ax, word ptr [ebp].FR_EIP
	mov	es:[edi], ax
	mov	ax, word ptr [ebp].FR_CS
	mov	es:[edi+2], ax
	mov	ax, word ptr [ebp].FR_EFLAGS
	test	ah, IOPL_HIGH
	jne	short @@3
	and	ah, not IF_HIGH
	or	ah, VIRTUAL_IF
@@3:
	mov	es:[edi+4], ax
@@4:
	pop	edi
	mov	ax, SEL_VECTORS
	mov	es, ax
	pop	bx
	movzx	ebx, bx
	mov	VECTOR_AT, ebx
	cmp	FORCED_BREAK, 0
	je	short GO_TO_HANDLER
	cmp	byte ptr INTERRUPT, 1Bh
	jne	short GO_TO_HANDLER
	push	ds
	pop	es
	mov	bx, offset OLD_INT_1B	; the vector that was there before the debugger
	jmp	short GO_TO_HANDLER

; A hook of the debugger. Interrupts 1 and 3 only go there when the program itself has not taken the
; vector (looked at with -z only: FIRST_INT_1, FIRST_INT_3), and INT 1 only from a single step, or when the
; debugger has no BREAK_HIT_ROUTINE.
TO_HOOK:
	mov	IN_HOOK, 1
	cmp	PROGRAM_MAPPED, 0
	je	TO_VECTOR
	cmp	INTERRUPT, EXC_DEBUG
	jne	short @@2
	mov	eax, FIRST_INT_1
	mov	ebx, dr6
	test	bh, DR6_SINGLE_STEP/256
	mov	bx, 1*4
	jne	short @@1
	cmp	dword ptr BREAK_HIT_ROUTINE, 0
	jne	TO_VECTOR
@@1:
	cmp	PROGRAM_BREAKS, 0
	je	short @@3
	push	es
	push	SEL_MEMORY
	pop	es
	cmp	eax, es:[bx]
	pop	es
	jne	TO_VECTOR
	jmp	short @@3
@@2:
	mov	eax, FIRST_INT_3
	mov	bx, 3*4
	cmp	INTERRUPT, EXC_BREAKPOINT
	je	@@1
@@3:
	mov	IN_HOOK, 0
	call	LEAVE_PROGRAM
	pop	bx
	add	bx, offset HOOKS
	push	ds
	pop	es
	mov	VECTOR_AT, -1

; ES:BX is where the address of the handler is.
GO_TO_HANDLER:
IFNDEF TPROF		; (TF386 shows the profiler the vectors of now)
	cmp	DEBUGGER_RUNS, 0
	je	short @@1
	mov	ax, es
	cmp	ax, SEL_VECTORS
	jne	short @@1
	cmp	bx, 0FEh*4
	je	short @@1
	mov	ax, SEL_VECTOR_COPY	; the debugger sees the vectors from before TD386
	mov	es, ax
ENDIF
@@1:
	cmp	byte ptr INTERRUPT, 33h
	jne	short @@2
	movzx	eax, DRV_INT_33
	mov	[ebp].FR_EIP, eax
	mov	ax, DRIVER_SEGMENT
	mov	word ptr [ebp].FR_CS, ax
	jmp	short @@3
@@2:
	movzx	eax, word ptr es:[bx]
	mov	[ebp].FR_EIP, eax
	mov	ax, es:[bx+2]
	mov	word ptr [ebp].FR_CS, ax
@@3:
	test	byte ptr [ebp].FR_EFLAGS+1, IOPL_HIGH
	jne	short @@4
	or	byte ptr [ebp].FR_EFLAGS+1, IF_HIGH
	mov	VIRTUAL_IF, 0
	jmp	short @@5
@@4:
	and	byte ptr [ebp].FR_EFLAGS+1, not IF_HIGH
@@5:
	cmp	BUSY, BUSY_WRITING
	ja	short CHECK_FRAME
	cmp	BREAKS_ARMED, 0
	jne	short CHECK_FRAME

; Back to virtual-86 mode.
GO_BACK:
	cmp	STEPPING, 0
	jne	STEPPED
GO_BACK_NOW:
	mov	BUSY, 0
LOAD_REGISTERS:
	mov	eax, CALLER_EAX
LOAD_EBX:
	pop	ebp
	mov	ebx, CALLER_EBX
ENTER_V86:
	mov	VIRTUAL_MODE, 1
	clts
	iretd

; The frame or the vector was on a page with a breakpoint: is it this breakpoint?
CHECK_FRAME:
	cmp	PROGRAM_MAPPED, 0
	je	GO_BACK
	push	cx
	push	edx
	push	si
	test	BUSY, BUSY_PAGE_FAULT
	je	short @@1
	call	CLOSE_PAGES
@@1:
	test	BUSY, BUSY_DEBUG
	je	short @@2
	mov	ebx, KEPT_DR7
	mov	dr7, ebx
@@2:
	mov	BUSY, 0
	mov	bl, ACCESS_WRITE
	test	WATCHED, bl
	je	short @@3
	mov	edx, FRAME_AT
	mov	cx, INTERRUPT_FRAME
	call	CHECK_ACCESS
	jae	short @@5
@@3:
	mov	bl, ACCESS_READ
	test	WATCHED, bl
	je	short @@4
	mov	edx, VECTOR_AT
	cmp	edx, -1
	je	short @@4
	mov	cx, 4
	call	CHECK_ACCESS
	jae	short @@5
@@4:
	pop	si
	pop	edx
	pop	cx
	jmp	GO_BACK
@@5:
	pop	si
	pop	edx
	pop	cx
	jmp	REPORT_BREAK

; The break key outside DOS: a frame with the registers for the debugger, and on with BREAK_ROUTINE.
BREAK_KEY:
	pop	ax
	pushad
	mov	dx, word ptr [ebp].FR_SS
	mov	PROGRAM_SS, dx
	mov	eax, [ebp].FR_ESP
	mov	PROGRAM_ESP, eax
	call	SWITCH_MEMORY
	mov	eax, DEBUGGER_ESP
	sub	ax, BREAK_FRAME
	mov	[ebp].FR_ESP, eax
	mov	dx, DEBUGGER_SS
	mov	word ptr [ebp].FR_SS, dx
	call	POINT_TO
	add	di, 4			; (its first two words stay as they are)
	mov	ax, word ptr CALLER_EAX
	stosw
	mov	ax, word ptr [ebp].FR_EIP
	stosw
	mov	ax, word ptr [ebp].FR_CS
	stosw
	mov	ax, word ptr [ebp].FR_EFLAGS
	call	VIRTUAL_FLAGS
	stosw
	or	byte ptr [ebp].FR_EFLAGS+1, IOPL_HIGH
	and	byte ptr [ebp].FR_EFLAGS+1, not IF_HIGH
	mov	ax, BREAK_ROUTINE
	mov	word ptr [ebp].FR_EIP, ax
	mov	ax, BREAK_ROUTINE+2
	mov	word ptr [ebp].FR_CS, ax
	mov	byte ptr CALLER_EAX, 0Ah
	call	DEBUGGER_IRQ_MASK
	popad
	jmp	LOAD_REGISTERS

; The break key for the second time inside DOS: INT 1Bh for the program, so that DOS calls INT 23h,
; which goes to the driver's STOP_AFTER_DOS for now.
BREAK_KEY_AGAIN:
	mov	byte ptr es:[bx], 0
	mov	ax, SEL_MEMORY
	mov	es, ax
	mov	di, 23h*4
	mov	eax, es:[di]
	mov	KEPT_INT_23, eax
	mov	ax, DRV_STOP_AFTER_DOS
	stosw
	mov	ax, DRIVER_SEGMENT
	stosw
	pop	es
	mov	INTERRUPT, 1Bh
	mov	FORCED_BREAK, 1
	jmp	PASS_ON

; One for each interrupt: the return address tells the number.
STUBS:
	rept	256
	call	DISPATCH
	nop
	endm

; ---- breakpoints with page faults ----

; EAX: the debugger's routine for a breakpoint.
MON_BREAK_HANDLER:
	mov	dword ptr BREAK_HIT_ROUTINE, eax
	ret

; The program is about to run: takes the rights from the pages with breakpoints, and closes the ports.
; CHANGED_PAGES gets the changed table entries (offset, and the new low byte).
MON_ARM_BREAKS:
	mov	ax, ds
	mov	es, ax
	mov	WATCHED, 0
	mov	CHANGED_PAGES_END, offset CHANGED_PAGES
	mov	CHANGED_PAGES_COUNT, 0
	mov	si, offset BREAKS
	mov	cx, MAX_BREAKS
@@1:
	cmp	[si].BK_USED, 0
	je	short @@6
	cmp	[si].BK_NUMBER, NO_NUMBER	; a debug register does this one
	jne	short @@6
	test	[si].BK_ACCESS, ACCESS_IN+ACCESS_OUT
	jne	short @@7
	mov	ebx, [si].BK_FROM
	and	bx, not (PAGE_SIZE-1)
	mov	edx, [si].BK_TO
	and	dx, not (PAGE_SIZE-1)
	shr	ebx, 10			; 4 bytes for a page of 4K
	shr	edx, 10
	add	bx, PROGRAM_TABLE_AT
	add	dx, PROGRAM_TABLE_AT
	push	si
	push	cx
	mov	ah, [si].BK_ACCESS
	or	WATCHED, ah
	mov	al, not PAGE_WRITABLE
	test	ah, ACCESS_READ+ACCESS_EXECUTE
	je	short @@2
	mov	al, not PAGE_USER
@@2:
	and	[bx], al
	push	ax
	mov	cx, CHANGED_PAGES_COUNT
	jcxz	@@4
	mov	si, offset CHANGED_PAGES
@@3:
	lodsw
	cmp	ax, bx
	je	short @@5
	inc	si
	loop	@@3
@@4:
	mov	si, CHANGED_PAGES_END
	add	CHANGED_PAGES_END, CHANGED_PAGE_SIZE
	inc	CHANGED_PAGES_COUNT
	mov	[si], bx
	inc	si
	inc	si
@@5:
	mov	ah, [bx]
	mov	[si], ah
	pop	ax
	add	bx, 4
	cmp	bx, dx
	jbe	@@2
	pop	cx
	pop	si
	mov	BREAKS_ARMED, 1
@@6:
	add	si, size BREAK
	dec	cx
	jne	@@1
	ret
@@7:
	mov	eax, [si].BK_FROM	; ports: set their bits in the I/O permission map
	mov	edi, [si].BK_TO
	cmp	edi, eax
	jb	@@6
	cmp	eax, 0FFFFh
	ja	@@6
	push	si
	mov	si, offset TASK_STATE
	add	si, [si].TS_IO_MAP
	cmp	di, 0FFFFh
	jbe	short @@8
	mov	di, 0FFFFh
@@8:
	mov	bx, ax
	and	bx, 7
	mov	dl, BIT_MASKS[bx]
	mov	bx, ax
	shr	bx, 3
	or	[bx+si], dl
	inc	ax
	cmp	ax, di			; bug: a range that ends at port FFFFh lacks that port
	jb	@@8
	pop	si
	jmp	@@6

; The program has stopped: gives all pages of the first megabyte and all ports back.
MON_DISARM_BREAKS:
	mov	si, PROGRAM_TABLE_AT
	mov	cx, ONE_MEGABYTE/PAGE_SIZE
	mov	al, PAGE_OPEN
@@1:
	or	[si], al
	add	si, 4
	loop	@@1
	mov	BREAKS_ARMED, 0
	mov	di, offset TASK_STATE
	add	di, [di].TS_IO_MAP
	xor	ax, ax
	mov	cx, IO_MAP_SIZE/2
	cld
	rep stosw
	dec	al
	stosb
	ret

; Adds the breakpoint in the driver's HARDWARE_REQUEST at DS:SI. AL is its debug register's number, or
; NO_NUMBER when this has to do it. AL: 0 (AH: the number), RP_NOT_POSSIBLE or RP_NO_MORE.
MON_ADD_BREAK:
	mov	dx, word ptr [ebp].FR_DS
	movzx	eax, si
	call	POINT_TO
	cmp	es:[di].RQ_PASS_COUNT, 1
	jg	@@3
	movzx	bx, es:[di].RQ_ACCESS
	mov	dl, ACCESS_BITS[bx]
	mov	WATCHED, dl
	cmp	dl, -1
	je	short @@3
	mov	eax, es:[di].RQ_DATA
	mov	ebx, es:[di].RQ_DATA_END
	mov	ecx, -1
	movzx	si, es:[di].RQ_DATA_MATCH
	push	dx
	mov	dl, ACCESS_IN+ACCESS_OUT	; (so that MATCH_ANY is allowed)
	call	FIND_LIMITS
	pop	dx
	jb	short @@3
	mov	NEW_LOW, eax
	mov	NEW_HIGH, ebx
	mov	eax, es:[di].RQ_ADDRESS
	mov	ebx, es:[di].RQ_ADDRESS_END
	inc	ebx			; BK_TO is the first address behind
	mov	ecx, ONE_MEGABYTE-1
	movzx	si, es:[di].RQ_ADDRESS_MATCH
	call	FIND_LIMITS
	jb	short @@3
	test	WATCHED, ACCESS_IN+ACCESS_OUT
	jne	short @@1
	cmp	es:[di].RQ_DATA_MATCH, MATCH_ANY
	je	short @@1
	mov	edx, ebx
	sub	edx, eax
	cmp	edx, 4			; bug: 4 bytes cannot have a data condition: this should be JA
	jae	short @@3
@@1:
	mov	si, offset BREAKS
	mov	cx, MAX_BREAKS
@@2:
	cmp	[si].BK_USED, 0
	je	short @@4
	add	si, size BREAK
	loop	@@2
	mov	al, RP_NO_MORE
	ret
@@3:
	mov	al, RP_NOT_POSSIBLE
	ret
@@4:
	mov	dl, byte ptr CALLER_EAX
	mov	[si].BK_NUMBER, dl
	mov	[si].BK_FROM, eax
	mov	[si].BK_TO, ebx
	mov	eax, NEW_LOW
	mov	[si].BK_LOW, eax
	mov	eax, NEW_HIGH
	mov	[si].BK_HIGH, eax
	mov	eax, -1
	test	WATCHED, ACCESS_IN+ACCESS_OUT
	jne	short @@5
	mov	bx, word ptr [si].BK_TO
; BX: the size. bug: with any data the size may be anything, and the mask is read from behind the table
; (nobody uses it then)
	sub	bx, word ptr [si].BK_FROM
	shl	bx, 2
	mov	eax, dword ptr SIZE_MASKS[bx-4]
@@5:
	and	eax, es:[di].RQ_DATA_MASK
	mov	[si].BK_MASK, eax
	movzx	bx, es:[di].RQ_ACCESS
	mov	al, ACCESS_BITS[bx]
	mov	[si].BK_ACCESS, al
	mov	al, es:[di].RQ_ADDRESS_MATCH
	mov	[si].BK_ADDRESS_MATCH, al
	mov	al, es:[di].RQ_DATA_MATCH
	mov	[si].BK_DATA_MATCH, al
	mov	[si].BK_USED, 1
	mov	ah, byte ptr CALLER_EAX
	cmp	ah, NO_NUMBER
	jne	short @@6
	mov	ah, MAX_BREAKS+1	; the number of the entry, from 1
	sub	ah, cl
@@6:
	xor	al, al
	ret

; Turns the value EAX (EBX: the end of a range) into the limits EAX and EBX for the way of comparing in
; SI. ECX is the highest value. Carry: not possible.
; bug: EBX is the first address behind the range, but the last value of the data. So "equal" fits the next
; value of the data too, and "below" and "not above" miss the last address.
FIND_LIMITS:
	shl	si, 1
	clc
	jmp	LIMIT_ROUTINES[si]
LIMITS_EQUAL:
	mov	ebx, eax
	inc	ebx
	ret
LIMITS_ABOVE:
	inc	eax
LIMITS_NOT_BELOW:
	mov	ebx, ecx
	clc
LIMITS_INSIDE:
	ret
LIMITS_BELOW:
	lea	ebx, [eax-1]
	xor	eax, eax
	ret
LIMITS_NOT_ABOVE:
	mov	ebx, eax
	xor	eax, eax
	ret
LIMITS_ANY:
	test	dl, ACCESS_IN+ACCESS_OUT	; for addresses only with ports
	je	short LIMITS_NOT_POSSIBLE
	xor	eax, eax
	mov	ebx, ecx
	ret
LIMITS_NOT_POSSIBLE:
	stc
	ret

; Removes the breakpoint AL.
MON_REMOVE_BREAK:
	dec	al
	cbw
	imul	si, ax, size BREAK
	mov	BREAKS[si].BK_USED, 0
	ret

; The driver's INT_1 has found one of its breakpoints: takes what that has pushed off the program's
; stack, and goes to the debugger with the frame of the exception.
MON_BREAK_HIT:
	pushad
	mov	dx, word ptr [ebp].FR_SS
	mov	PROGRAM_SS, dx
	mov	eax, [ebp].FR_ESP
	mov	ebx, eax
	add	bx, DRIVER_FRAME
	mov	PROGRAM_ESP, ebx
	call	POINT_TO
	mov	eax, es:[di]
	mov	CALLER_EBX, eax
	push	word ptr es:[di+0Ah]
	push	word ptr es:[di+8]
	push	word ptr es:[di+6]
	push	word ptr es:[di+4]

; The debugger's routine gets AX, IP, CS and the flags on its stack. They are on ours here.
GO_TO_DEBUGGER:
	call	SWITCH_MEMORY
	mov	eax, DEBUGGER_ESP
	sub	ax, 4*2
	mov	[ebp].FR_ESP, eax
	mov	dx, DEBUGGER_SS
	mov	word ptr [ebp].FR_SS, dx
	call	POINT_TO
	pop	ax
	stosw
	pop	ax
	stosw
	pop	ax
	stosw
	pop	ax
	call	VIRTUAL_FLAGS
	stosw
	movzx	eax, BREAK_HIT_ROUTINE
	mov	[ebp].FR_EIP, eax
	mov	ax, BREAK_HIT_ROUTINE+2
	mov	word ptr [ebp].FR_CS, ax
	and	byte ptr [ebp].FR_EFLAGS+1, not IF_HIGH
	or	byte ptr [ebp].FR_EFLAGS+1, IOPL_HIGH
	call	DEBUGGER_IRQ_MASK
	popad
	ret

; Gives the program its rights to the pages in CHANGED_PAGES, for one instruction, and takes them away.
OPEN_PAGES:
	push	si
	push	di
	push	ax
	push	bx
	push	cx
	mov	si, offset CHANGED_PAGES
	mov	cx, CHANGED_PAGES_COUNT
	mov	bl, PAGE_OPEN
@@1:
	lodsw
	mov	di, ax
	or	[di], bl
	inc	si
	loop	@@1
	pop	cx
	pop	bx
	pop	ax
	pop	di
	pop	si
	mov	PAGES_ARE_OPEN, 1
	ret

CLOSE_PAGES:
	push	ax
	push	cx
	push	si
	push	di
	mov	si, offset CHANGED_PAGES
	mov	cx, CHANGED_PAGES_COUNT
@@1:
	lodsw
	mov	di, ax
	movsb
	loop	@@1
	mov	eax, cr3		; (empties the processor's copy of the tables)
	mov	cr3, eax
	pop	di
	pop	si
	pop	cx
	pop	ax
	mov	PAGES_ARE_OPEN, 0
	ret

; A page fault of the program below 1 MB with breakpoints on: runs the instruction. CLI, STI, PUSHF,
; POPF and IRET are done here. The others run as they are, with the pages open and the trap flag set,
; and the debug exception after them comes to STEPPED.
PAGE_FAULT:
	mov	BUSY, 0
	pop	eax
	mov	FAULT_CODE, ax
	push	ebp
; Copies the registers from the FRAME, EAX to EDI, segments, EIP, flags
	mov	ebp, esp
	push	[ebp].FR_EFLAGS
	push	[ebp].FR_EIP		; (EIP; the pushes go from the end of the variables to the start)
	push	word ptr [ebp].FR_GS
	push	word ptr [ebp].FR_FS
	push	word ptr [ebp].FR_DS
	push	word ptr [ebp].FR_SS
	push	word ptr [ebp].FR_CS
	push	word ptr [ebp].FR_ES
	push	edi
	push	esi
	push	dword ptr [ebp]
	push	[ebp].FR_ESP
	push	CALLER_EBX
	push	edx
	push	ecx
	push	CALLER_EAX
	mov	si, sp
	mov	di, offset REG_EAX
	mov	cx, REGISTERS_SIZE/4
	push	ds
	pop	es
	rep movsd
	add	sp, REGISTERS_SIZE
	push	REG_ECX			; what the code at BREAK_FOUND takes off again: ECX, EDX, ESI, EDI
	push	edx
	push	REG_ESI
	push	REG_EDI
	mov	eax, cr2
	mov	FAULT_ADDRESS, eax
	movzx	eax, word ptr [ebp].FR_CS
	shl	eax, 4
	add	eax, [ebp].FR_EIP
	mov	INSTRUCTION_ADDRESS, eax
	mov	bx, SEL_MEMORY
	mov	es, bx
	mov	bx, es:[eax]
	mov	byte ptr INTERRUPT, EXC_DEBUG
	cmp	bl, OP_IRET
	je	short STEP_IRET
	cmp	bx, OP_IRET*256+OPERAND_SIZE
	je	STEP_IRETD
	cmp	bl, OP_PUSHF
	je	STEP_PUSHF
	cmp	bx, OP_PUSHF*256+OPERAND_SIZE
	je	STEP_PUSHFD
	cmp	bl, OP_POPF
	je	STEP_POPF
	cmp	bx, OP_POPF*256+OPERAND_SIZE
	je	STEP_POPFD
	cmp	bl, OP_CLI
	je	STEP_CLI
	cmp	bl, OP_STI
	je	STEP_STI
	and	byte ptr [ebp].FR_EFLAGS+1, not IF_HIGH
	or	byte ptr [ebp].FR_EFLAGS+1, TF_HIGH
	mov	STEPPING, 1
	call	OPEN_PAGES
	pop	edi
	pop	esi
	pop	edx
	pop	ecx
	jmp	GO_BACK_NOW

STEP_IRET:
	movzx	edi, word ptr [ebp].FR_SS
	shl	edi, 4
	movzx	eax, word ptr [ebp].FR_ESP
	add	edi, eax
	mov	ax, SEL_MEMORY
	mov	es, ax
	add	word ptr [ebp].FR_ESP, INTERRUPT_FRAME
	movzx	eax, word ptr es:[edi]
	mov	[ebp].FR_EIP, eax
	mov	ax, es:[edi+2]
	mov	[ebp].FR_CS, eax
	mov	ax, es:[edi+4]
STEP_FLAGS:
	or	ah, IOPL_HIGH
	mov	word ptr [ebp].FR_EFLAGS, ax
	cmp	KEEP_INTERRUPTS, 0
	je	CHECK_INSTRUCTION
	and	ah, not IOPL_HIGH
	mov	al, ah
	and	al, IF_HIGH
	mov	VIRTUAL_IF, al
	or	ah, IF_HIGH
	mov	byte ptr [ebp].FR_EFLAGS+1, ah
	jmp	CHECK_INSTRUCTION

STEP_IRETD:
	movzx	edi, word ptr [ebp].FR_SS
	shl	edi, 4
	movzx	eax, word ptr [ebp].FR_ESP
	add	edi, eax
	mov	ax, SEL_MEMORY
	mov	es, ax
	add	word ptr [ebp].FR_ESP, 2*INTERRUPT_FRAME
	mov	eax, es:[edi]
	mov	[ebp].FR_EIP, eax
	mov	ax, es:[edi+4]
	mov	word ptr [ebp].FR_CS, ax
	mov	ax, es:[edi+8]
	jmp	STEP_FLAGS

STEP_POPF:
	movzx	edi, word ptr [ebp].FR_SS
	shl	edi, 4
	movzx	eax, word ptr [ebp].FR_ESP
	add	edi, eax
	mov	ax, SEL_MEMORY
	mov	es, ax
	add	word ptr [ebp].FR_ESP, 2
	inc	word ptr [ebp].FR_EIP
	mov	ax, es:[edi]
	jmp	STEP_FLAGS
STEP_POPFD:
	movzx	edi, word ptr [ebp].FR_SS
	shl	edi, 4
	movzx	eax, word ptr [ebp].FR_ESP
	add	edi, eax
	mov	ax, SEL_MEMORY
	mov	es, ax
	add	word ptr [ebp].FR_ESP, 4
	add	word ptr [ebp].FR_EIP, 2
	mov	ax, es:[edi]
	jmp	STEP_FLAGS

STEP_PUSHF:
	sub	word ptr [ebp].FR_ESP, 2
	movzx	edi, word ptr [ebp].FR_SS
	shl	edi, 4
	movzx	eax, word ptr [ebp].FR_ESP
	add	edi, eax
	mov	ax, SEL_MEMORY
	mov	es, ax
	mov	ax, word ptr [ebp].FR_EFLAGS
	call	VIRTUAL_FLAGS
	mov	es:[edi], ax
	inc	word ptr [ebp].FR_EIP
	jmp	CHECK_INSTRUCTION
STEP_PUSHFD:
	sub	word ptr [ebp].FR_ESP, 4
	movzx	edi, word ptr [ebp].FR_SS
	shl	edi, 4
	movzx	eax, word ptr [ebp].FR_ESP
	add	edi, eax
	mov	ax, SEL_MEMORY
	mov	es, ax
	mov	eax, [ebp].FR_EFLAGS
	call	VIRTUAL_FLAGS
	mov	es:[edi], eax
	add	word ptr [ebp].FR_EIP, 2
	jmp	short CHECK_INSTRUCTION

STEP_CLI:
	inc	word ptr [ebp].FR_EIP
	cmp	KEEP_INTERRUPTS, 0
	je	short @@1
	mov	VIRTUAL_IF, 0
	jmp	short CHECK_INSTRUCTION
@@1:
	and	byte ptr [ebp].FR_EFLAGS+1, not IF_HIGH
	jmp	short CHECK_INSTRUCTION
STEP_STI:
	inc	word ptr [ebp].FR_EIP
	cmp	KEEP_INTERRUPTS, 0
	je	short @@1
	mov	VIRTUAL_IF, IF_HIGH
	jmp	short CHECK_INSTRUCTION
@@1:
	or	byte ptr [ebp].FR_EFLAGS+1, IF_HIGH
	jmp	short CHECK_INSTRUCTION

; The debug exception after an instruction of PAGE_FAULT: puts the interrupt flag back.
STEPPED:
	mov	STEPPING, 0
	and	byte ptr [ebp].FR_EFLAGS+1, not TF_HIGH
	mov	al, byte ptr REG_EFLAGS+1
	and	al, IF_HIGH
	and	byte ptr [ebp].FR_EFLAGS+1, not IF_HIGH
	or	byte ptr [ebp].FR_EFLAGS+1, al
	push	ecx
	push	edx
	push	esi
	push	edi

; The instruction has been done: which breakpoint does it hit? First the address of the page fault.
CHECK_INSTRUCTION:
	mov	ax, SEL_DATA
	mov	es, ax
	mov	edx, FAULT_ADDRESS
	mov	bl, ACCESS_WRITE
	test	FAULT_CODE, FAULT_WRITE
	jne	short @@1
	mov	eax, INSTRUCTION_ADDRESS
	cmp	edx, eax
	mov	bl, ACCESS_EXECUTE
	je	short @@1
	mov	bl, ACCESS_READ
	jb	short @@1
	add	eax, LONGEST_INSTRUCTION	; (probably the instruction itself)
	cmp	edx, eax
	jb	short DECODE_INSTRUCTION
@@1:
	mov	cx, 1
	call	CHECK_ACCESS
	jb	short DECODE_INSTRUCTION
BREAK_FOUND:
	pop	edi
	pop	esi
	pop	edx
	pop	ecx

; To the debugger with breakpoint AL.
REPORT_BREAK:
	push	offset GO_BACK		; where GO_TO_DEBUGGER returns to
	pushad
	mov	dx, word ptr [ebp].FR_SS
	mov	PROGRAM_SS, dx
	mov	edx, [ebp].FR_ESP
	mov	PROGRAM_ESP, edx
	push	word ptr [ebp].FR_EFLAGS
	push	word ptr [ebp].FR_CS
	push	word ptr [ebp].FR_EIP
	push	word ptr CALLER_EAX
	add	al, FIRST_MONITOR_HANDLE
	mov	byte ptr CALLER_EAX+1, al	; (AH, as the debug driver gives it)
	jmp	GO_TO_DEBUGGER

; Then every other access of the instruction, which is taken apart here.
DECODE_INSTRUCTION:
	push	ds
	pop	es
	mov	esi, INSTRUCTION_ADDRESS
	mov	edi, offset INSTRUCTION
	mov	ax, SEL_MEMORY
	mov	ds, ax
	mov	ecx, INSTRUCTION_SIZE/4
	rep movs dword ptr es:[edi], dword ptr ds:[esi]
	push	es
	pop	ds
	mov	ah, byte ptr INTERRUPT
	cmp	ah, 1
	je	short @@1		; it was an INT that DISPATCH passed on
	mov	al, OP_INT
	mov	word ptr INSTRUCTION, ax
	and	byte ptr [ebp].FR_EFLAGS+1, not IF_HIGH
@@1:
	mov	si, offset INSTRUCTION
	xor	dx, dx			; DL, DH: operand and address size prefixes, BX: the segment prefix
	xor	bx, bx
	mov	ADDRESS_MASK, 0FFFFh
@@2:
	lodsb
	cmp	al, OP_REP		; (REP: only the last round is looked at)
	je	@@2
	cmp	al, OPERAND_SIZE
	je	short @@4
	cmp	al, ADDRESS_SIZE
	je	short @@5
	mov	ah, al
	and	ah, not 18h
	cmp	ah, OP_SEGMENT_ES
	je	short @@3
	mov	ah, al
	and	ah, not 1
	cmp	ah, OP_SEGMENT_FS
	jne	short @@6
	and	ax, 1
	add	al, 4
	shl	al, 1
	mov	bx, ax
	jmp	@@2
@@3:
	shr	al, 1
	shr	al, 1
	and	ax, 6
	mov	bx, ax
	jmp	@@2
@@4:
	inc	dl
	mov	ADDRESS_MASK, -1	; bug: this belongs to the address size prefix, the next one
	jmp	@@2
@@5:
	inc	dh
	jmp	@@2
@@6:
	dec	si
	mov	OPERAND_32, dl
	mov	ADDRESS_32, dh
	add	dx, 101h
	mov	byte ptr OPERAND_WORDS, dl
	mov	byte ptr ADDRESS_WORDS, dh
	movzx	eax, REG_DS
	and	bx, bx			; bug: BX is 0 for the prefix ES: too, which so counts as DS:
	je	short @@7
	movzx	eax, REG_ES[bx]
@@7:
	shl	eax, 4
	mov	SEGMENT_BASE, eax
	mov	SEGMENT_PREFIX, bx
	mov	word ptr SEGMENT_BASE+4, 0
	lodsb
	movzx	bx, al
	mov	dx, offset OPCODES
	cmp	al, OP_EXTENDED
	jne	short @@8
	lodsb
	movzx	bx, al
	mov	dx, offset EXTENDED_OPCODES
@@8:
	imul	bx, bx, size OPCODE
	add	bx, dx
	cmp	[bx].OP_STACK, IS_GROUP
	jne	short @@9
	mov	dx, word ptr [bx].OP_MEMORY	; the group's table: by the middle bits of the next byte
	movzx	bx, byte ptr [si+1]
; bug: the byte after the next one is used, and only two of the three bits
	shr	bl, 3
	and	bl, 3
	imul	bx, bx, size OPCODE
	add	bx, dx
@@9:
	mov	ax, [si-1]
	mov	OPCODE_BYTES, ax
	movzx	ax, [bx].OP_STACK
	and	al, al
	je	short @@10
	push	bx
	push	si
	mov	bx, ax
	and	al, ACCESS_READ+ACCESS_WRITE
	shr	bx, 2
	mov	cx, bx
	and	cx, 0Fh
	shl	cx, 1
	shr	bx, 3
	and	bl, 0FEh
	call	SIZE_ROUTINES[bx]
	mov	bl, al
	call	CHECK_STACK
	pop	si
	pop	bx
	jae	short @@14
@@10:
	mov	ax, word ptr [bx].OP_MEMORY
	and	ax, ax
	je	short @@12
	push	bx
	and	ah, ah			; AH: OP_SPECIAL
	jne	@@15
	mov	bl, al
	and	bl, ACCESS_READ+ACCESS_WRITE
	stc
	je	short @@11
	shr	ax, 2
	mov	cx, ax
	and	cx, 0Fh
	shr	al, 4
	mul	OPERAND_32
	add	cx, ax
	push	bx
	push	cx
	call	OPERAND_ADDRESS
	pop	cx
	pop	bx
	jb	short @@11
	add	edx, SEGMENT_BASE
	push	si
	call	CHECK_ACCESS
	pop	si
@@11:
	pop	bx
	jae	short @@14
@@12:
	movzx	ax, [bx].OP_IMMEDIATE
	and	al, al
	jns	short @@13
	xor	al, IMMEDIATE_GROWS
	cmp	OPERAND_32, 0
	je	short @@13
	inc	ax			; 2 bytes more with a 32-bit operand
	inc	ax
@@13:
	mov	cx, si
	sub	cx, offset INSTRUCTION
	add	cx, ax
	mov	edx, INSTRUCTION_ADDRESS
	mov	bl, ACCESS_EXECUTE	; reading the instruction itself
	call	CHECK_ACCESS
@@14:
	jae	BREAK_FOUND
	mov	BUSY, 0
	pop	edi
	pop	esi
	pop	edx
	pop	ecx
	cmp	byte ptr INTERRUPT, EXC_DEBUG
	jne	CHECK_DEBUG
	test	byte ptr REG_EFLAGS+1, TF_HIGH	; the program was single stepping by itself
	je	GO_BACK
	mov	byte ptr INTERRUPT, EXC_DEBUG
	jmp	PASS_ON
@@15:
	movzx	bx, al
	call	SPECIAL_ROUTINES[bx]
	pop	bx
	jae	@@14
	jmp	@@12

; How the size CX grows with a 32-bit operand: it doubles, 2 bytes more, not at all.
SIZE_DOUBLES:
	mov	dx, word ptr OPERAND_32
	inc	dx
	imul	cx, dx
	ret
SIZE_PLUS_2:
	add	cx, word ptr OPERAND_32
	add	cx, word ptr OPERAND_32
SIZE_FIXED:
	ret

; The address of the operand from the byte at SI and what follows. EDX: the offset in the segment;
; SEGMENT_BASE is changed to SS for BP. Carry: it is a register.
OPERAND_ADDRESS:
	xor	edx, edx
	lodsb
	mov	ch, al
	and	ch, MOD_BITS
	cmp	ch, MOD_BITS
	je	short @@3
	and	al, not REG_BITS
	mov	bl, al
	cmp	ADDRESS_32, 0		; AL: `mod' and `r/m'
	jne	OPERAND_ADDRESS_32
	test	bl, 4			; 0 to 3: BX or BP with SI or DI
	jne	short @@4
	mov	dx, word ptr REG_EBX
	test	bl, 2
	je	short @@1
	mov	dx, word ptr REG_EBP
	cmp	SEGMENT_PREFIX, 0
	jne	short @@1
	movzx	eax, REG_SS[bx]
	shl	eax, 4
	mov	SEGMENT_BASE, eax
@@1:
	mov	ax, word ptr REG_ESI
	test	bl, 1
	je	short @@2
	mov	ax, word ptr REG_EDI
@@2:
	add	dx, ax
	jmp	short @@6
@@3:
	stc
	ret
@@4:
	test	bl, 2			; 4, 5: SI, DI; 6: BP; 7: BX
	je	@@1
	cmp	bl, 6
	je	short @@5
	mov	dx, word ptr REG_EBX
	test	bl, 1
	jne	short @@6
	mov	dx, word ptr REG_EBP
	cmp	SEGMENT_PREFIX, 0
	jne	short @@6
	movzx	eax, REG_SS[bx]
	shl	eax, 4
	mov	SEGMENT_BASE, eax
	jmp	short @@6
@@5:
	lodsw
	add	dx, ax
@@6:
	and	bl, MOD_BITS
	je	short @@7
	cmp	bl, MOD_BYTE
	jne	short @@8
	lodsb
	cbw
	add	dx, ax
@@7:
	clc
	ret
@@8:
	lodsw
	add	dx, ax
	clc
	ret

; The same with 32-bit addresses.
; bug: EBP and ESP as the base do not choose SS.
OPERAND_ADDRESS_32:
	and	al, 7
	cmp	al, 4			; a second byte with scale, index and base
	je	short @@4
	mov	al, bl
	and	al, not REG_BITS
	cmp	al, 5
	jne	short @@2
@@1:
	add	edx, [si]
	add	si, 4
	clc
	ret
@@2:
	mov	al, bl
	call	ADD_REGISTER
	mov	al, bl
	and	al, MOD_BITS
	je	short @@3
	cmp	al, MOD_BYTE
	jne	@@1
	lodsb
	cbw
	cwde
	add	edx, eax
	clc
@@3:
	ret
@@4:
	push	bx
	lodsb
	push	ax
	cmp	bl, 3Fh
	ja	short @@5
	mov	ah, al
	and	ah, 7
	cmp	ah, 5
	jne	short @@5
	add	edx, [si]
	add	si, 4
	jmp	short @@6
@@5:
	call	ADD_REGISTER
@@6:
	pop	dx
	xor	cx, cx
	mov	ah, dl
	and	ah, MOD_BITS
	je	short @@7
	inc	cx
	cmp	ah, 40h
	je	short @@7
	inc	cx
	cmp	ah, 80h
	je	short @@7
	inc	cx
@@7:
	mov	al, dl
	shr	al, 1
	shr	al, 1
	shr	al, 1
	call	ADD_INDEX
	pop	ax
; bug: AL (the modes) is lost, see ADD_INDEX: adds the index again, and no displacement
	jmp	@@2

; Adds the register AL (0 to 7), shifted by CL, to EDX. All registers are in the order of the numbers.
; bug: index 4 means "none", but ESP is added.
ADD_REGISTER:
	xor	cx, cx
ADD_INDEX:
	push	ax
	push	bx
	mov	bl, al
	and	bx, 7
	shl	bx, 2
	add	bx, offset REG_EAX
	mov	eax, [bx]
	shl	eax, cl
	add	edx, eax
; AX and BX change places: right when BL was AL before, but not for an index
	pop	ax
	pop	bx
	ret

; The operands that are not in a "mod r/m" byte. AL or AX to and from a fixed address:
LOAD_AL:
	mov	bl, ACCESS_READ
FIXED_BYTE:
	mov	cx, 1
FIXED_ADDRESS:
	mov	edx, SEGMENT_BASE
	lodsw
	movzx	eax, ax
	cmp	ADDRESS_32, 0
	je	short @@1
	ror	eax, 16
	lodsw
	ror	eax, 16
@@1:
	add	edx, eax
	jmp	CHECK_ACCESS
LOAD_AX:
	mov	bl, ACCESS_READ
	mov	cx, OPERAND_WORDS
	jmp	FIXED_ADDRESS
STORE_AL:
	mov	bl, ACCESS_WRITE
	jmp	FIXED_BYTE
STORE_AX:
	mov	bl, ACCESS_WRITE
	mov	cx, OPERAND_WORDS
	jmp	FIXED_ADDRESS

TRANSLATE:
	mov	edx, REG_EBX
	and	edx, ADDRESS_MASK
	add	edx, SEGMENT_BASE
	mov	al, byte ptr REG_EAX
	and	eax, 0FFh
	add	edx, eax
	mov	cx, 1
	mov	bl, ACCESS_READ
	jmp	CHECK_ACCESS

; The coprocessor's instructions: FPU_OPERANDS has size and access, by the opcode and the middle bits.
FPU_OPERAND:
	mov	bx, [si-1]
	cmp	bh, MOD_BITS
	jae	short @@2
	and	bl, 7
	and	bh, REG_BITS
	shl	bl, 3
	shr	bh, 3
	or	bl, bh
	and	bx, 3Fh
	imul	bx, bx, size FPU_ACCESS
	add	bx, offset FPU_OPERANDS
	push	bx
	call	OPERAND_ADDRESS
	pop	bx
	jb	short @@2
	add	edx, SEGMENT_BASE
	mov	cx, [bx].FP_SIZE
	mov	bl, byte ptr [bx].FP_ACCESS
	cmp	cx, FPU_ENVIRONMENT
	jb	short @@1
	cmp	OPERAND_32, 0
	je	short @@1
	add	cx, FPU_ENVIRONMENT	; 32-bit operands: the environment has twice the size
@@1:
	jcxz	@@2
	push	si
	call	CHECK_ACCESS
	pop	si
	ret
@@2:
	stc
	ret

; ENTER: writes BP, the copies of the outer frames and the new frame pointer; reads the outer frames.
ENTER_FRAMES:
	inc	si
	inc	si
	lodsb
	mov	ah, 0
	shl	ax, 1
	movzx	edx, REG_SS
	shl	edx, 4
	push	ax
	push	edx
	add	ax, 2
	mul	OPERAND_WORDS
	mov	cx, ax
	movzx	eax, ax
	sub	edx, eax
	movzx	ebx, word ptr REG_ESP
	cmp	OPERAND_32, 0
	je	short @@1
	mov	ebx, REG_ESP
@@1:
	add	edx, ebx
	mov	bl, ACCESS_WRITE
	call	CHECK_ACCESS
	pop	edx
	pop	bx
	jae	short @@3
	mov	ax, OPERAND_WORDS
	mul	bx
	clc
	je	short @@3
	movzx	ecx, ax
	sub	edx, ecx
	movzx	ebx, word ptr REG_EBP
	cmp	OPERAND_32, 0
	je	short @@2
	mov	ebx, REG_EBP
@@2:
	add	edx, ebx
	mov	bl, ACCESS_READ
	call	CHECK_ACCESS
@@3:
	ret

; LEAVE: SP becomes BP, and BP is read.
LEAVE_FRAME:
	mov	cx, OPERAND_WORDS
	shl	cx, 1
	movzx	eax, word ptr REG_EBP
	mov	word ptr REG_ESP, ax
	cmp	cx, 2
	je	short @@1
	mov	eax, REG_EBP
	mov	REG_ESP, eax
@@1:
	movzx	edx, REG_SS
	shl	edx, 4
	add	edx, eax
	mov	bl, ACCESS_READ
	call	CHECK_ACCESS
	ret

NOT_USED_1:
	stc
	ret
NOT_USED_2:
	stc
	ret

; The string instructions: BH the access at DS:SI, BL at ES:DI.
COMPARE_STRING:
	mov	bx, ACCESS_READ*256+ACCESS_READ
STRING_OPERANDS:
	mov	cx, 1
	test	byte ptr OPCODE_BYTES, OP_WORD	; (the opcode's lowest bit)
	je	short @@1
	mov	cx, OPERAND_WORDS
@@1:
	and	bh, bh
	je	short @@2
	push	bx
	push	cx
	mov	edx, REG_ESI
	and	edx, ADDRESS_MASK
	add	edx, SEGMENT_BASE
	mov	bl, bh
	call	CHECK_ACCESS
	pop	cx
	pop	bx
	jae	short @@3
@@2:
	and	bl, bl
	stc
	je	short @@3
; bug: EDI is loaded and lost: this should be AND EAX, ADDRESS_MASK. So ES:DI is always wrong
	movzx	edx, REG_ES
	shl	edx, 4
	mov	eax, REG_EDI
	mov	eax, SEGMENT_BASE
	add	edx, eax
	call	CHECK_ACCESS
@@3:
	ret
STORE_STRING:
	mov	bx, ACCESS_WRITE
	jmp	STRING_OPERANDS
LOAD_STRING:
	mov	bx, ACCESS_READ*256
	jmp	STRING_OPERANDS
MOVE_STRING:
	mov	bx, ACCESS_READ*256+ACCESS_WRITE
	jmp	STRING_OPERANDS
SCAN_STRING:
	mov	bx, ACCESS_READ
	jmp	STRING_OPERANDS

; An access BL of CX bytes on the stack. The stack pointer is the one from before the instruction.
CHECK_STACK:
	movzx	edx, REG_SS
	shl	edx, 4
	add	edx, REG_ESP
	cmp	bl, ACCESS_READ
	je	short CHECK_ACCESS
	movzx	ecx, cx
	sub	edx, ecx

; Looks for a breakpoint on the CX bytes from EDX with access BL. EAX is the data for a port; for memory
; it is read here. Carry: none; else AL is its number.
CHECK_ACCESS:
	test	WATCHED, bl
	je	short NO_BREAK
FIND_BREAK:
	push	si
	push	edi
	mov	edi, eax
	mov	ah, bl
	movzx	ebx, cx
	add	ebx, edx
	mov	si, SEL_MEMORY
	mov	es, si
	mov	si, offset BREAKS
	mov	cx, MAX_BREAKS
	xor	al, al
@@1:
	inc	al
	cmp	[si].BK_USED, 0
	je	short @@3
	test	[si].BK_ACCESS, ah
	je	short @@3
	cmp	ebx, [si].BK_FROM
	jbe	short @@3
	cmp	edx, [si].BK_TO
	jae	short @@3
	cmp	[si].BK_DATA_MATCH, MATCH_ANY
	je	short BREAK_HERE
	test	ah, ACCESS_IN+ACCESS_OUT
	jne	short @@2
	mov	edi, [si].BK_FROM
	mov	edi, es:[edi]
	and	edi, [si].BK_MASK
@@2:
	cmp	edi, [si].BK_LOW
	jb	short @@3
	cmp	edi, [si].BK_HIGH
	jbe	short BREAK_HERE
@@3:
	add	si, size BREAK
	loop	@@1
	pop	edi
	mov	bx, ds
	mov	es, bx
	pop	si
NO_BREAK:
	stc
	ret
BREAK_HERE:
	mov	ah, [si].BK_NUMBER
	cmp	ah, NO_NUMBER
	je	short @@1
	mov	al, ah
@@1:
	clc
	pop	edi
	mov	bx, ds
	mov	es, bx
	pop	si
	ret

; ---- expanded memory for the debugger ----

; INT 67h functions 40h to 48h: AL what the caller had, BX, DX as there. Out: AH, BX, DX. Carry: the
; interrupt goes on to the program's EMS driver.
; bug: nothing checks the handles, the pages, or that there is enough memory: see EMS_ALLOCATE.
EMS_STATUS_OK:
	xor	ah, ah
	ret

EMS_FRAME:
	mov	bx, EMS_FRAME_SEGMENT
	xor	ah, ah
	ret

; BX: free pages, DX: all pages. bug: both are the same number, whatever has been allocated.
EMS_PAGES:
	mov	ebx, COPY_ADDRESS
	sub	ebx, EMS_START
	shr	ebx, EMS_PAGE_SHIFT
	mov	dx, bx
	xor	ah, ah
	ret

; bug: gives as many pages as are asked for, over TD386 and the debugger's memory if need be.
EMS_ALLOCATE:
	xor	si, si
	mov	cx, EMS_HANDLES_COUNT
@@1:
	cmp	word ptr EMS_BLOCKS+2[si], 0
	je	short @@2
	add	si, 4
	loop	@@1
	mov	ah, EMS_NO_HANDLES
	clc
	ret
@@2:
	mov	eax, EMS_NEXT
	movzx	ebx, bx
	shl	ebx, EMS_PAGE_SHIFT
	add	EMS_NEXT, ebx
	mov	EMS_BLOCKS[si], eax
	mov	EMS_SIZES[si], ebx
	mov	dx, si			; the handle: 1, 5, 9 and so on
	inc	dx
	xor	ah, ah
	ret

EMS_MAP:
	shl	al, 4			; four table entries of 4 bytes for a page of 16K
	movzx	di, al
	add	di, EMS_ENTRIES
	mov	si, dx
	dec	si
	movzx	ebx, bx
	shl	ebx, EMS_PAGE_SHIFT
	add	ebx, EMS_BLOCKS[si]
	lea	eax, [ebx+PAGE_OPEN]
	stosd
	add	eax, PAGE_SIZE
	stosd
	add	eax, PAGE_SIZE
	stosd
	add	eax, PAGE_SIZE
	stosd
	mov	eax, cr3
	mov	cr3, eax
	xor	ah, ah
	ret

; bug: only the last block can be given back. After any other the next block lies over one in use.
EMS_FREE:
	mov	si, dx
	dec	si
	mov	word ptr EMS_BLOCKS+2[si], 0
	mov	eax, EMS_SIZES[si]
	sub	EMS_NEXT, eax
	xor	ah, ah
	ret

EMS_VERSION:
	mov	ax, 32h
	clc
	ret

; Save and restore the page frame: the program's EMS driver has to do it too.
EMS_SAVE:
	inc	EMS_CLOSED
	cmp	EMS_CLOSED, 1
	jne	short EMS_PASS_ON

; Keeps the page frame's table entries and lets them show the memory at its own address.
CLOSE_FRAME:
	mov	si, EMS_ENTRIES
	mov	di, offset EMS_KEPT_ENTRIES
	mov	cx, EMS_FRAME_ENTRIES
	movzx	eax, EMS_FRAME_SEGMENT
	shl	eax, 4
	or	al, PAGE_OPEN
@@1:
	movsd
	mov	[si-4], eax
	add	eax, PAGE_SIZE
	loop	@@1
EMS_PASS_ON:
	stc
	ret

EMS_RESTORE:
	dec	EMS_CLOSED
	jne	short @@1
	mov	si, offset EMS_KEPT_ENTRIES
	mov	di, EMS_ENTRIES
	mov	cx, EMS_FRAME_ENTRIES
	rep movsd
@@1:
	stc
	ret
CODE	ends

STACK_SEGMENT	segment	para stack 'STACK'
	db	80h dup (?)
STACK_SEGMENT	ends
	end	START
