; TDH386.SYS: the 80386 device driver of Turbo Debugger 2.5 (it calls itself version 2.51), and, with
; BC30 not 0, that of Turbo Debugger 3.0 from Borland C++ 3.0.
;
;	DEVICE = TDH386.SYS [-E[:|=]<bytes>] [-R] [-B] [-V[:|=]<interrupt>]
;
; Two things in one file:
;
; 1. The driver for hardware breakpoints that Turbo Debugger looks for, the device TDHDEBUG. The
;    debugger writes a HARDWARE_REQUEST to it and reads a HARDWARE_REPLY back. It uses the 80386's
;    debug registers. TD386, when it is there, does the breakpoints that are too much for them.
; 2. The part of TD386.EXE that has to run in virtual-86 mode. TD386 moves itself and the debugger
;    into extended memory, so the program can be loaded at the address it has without a debugger;
;    only this driver stays below. TD386 uses the code and the buffers through INTERFACE, and the
;    code calls TD386 with INT 0FFh, the function's number in BX (MON_...).
;
;	-E	bytes for a copy of the program's environment (decimal)
;	-R	do not use the debug registers for breakpoints
;	-B	do not use TD386 for breakpoints
;	-V	the number (hex) of the interrupt in CALL_MONITOR, which nothing uses
;	-R- and -B- are accepted and do nothing.
;
; Everything is in one segment that begins at 0. DS is this segment in the driver's code. The code
; that TD386 runs in virtual-86 mode has any DS, so it uses CS: overrides.

; `nosmart' keeps TASM from using the short form of AND: Borland's file has the long one.

ifndef BC30
BC30		equ	0
endif

	locals
	nosmart
	.386p

CR		equ	13
LF		equ	10

DOS_PRINT	equ	9		; INT 21h functions
DOS_READ	equ	3Fh
DOS_WRITE	equ	40h
DOS_ALLOCATE	equ	48h
DOS_FREE	equ	49h
DOS_EXEC	equ	4Bh

XMS_A20_OFF	equ	4		; functions of the XMS driver: "global disable A20"
XMS_LOCAL_A20_OFF	equ	6
XMS_FREE	equ	0Ah
XMS_UNLOCK	equ	0Dh

JMP_SHORT	equ	0EBh		; the instructions an XMS driver can begin with
JMP_NEAR	equ	0E9h
JMP_FAR		equ	0EAh

MOUSE_SET_HANDLER	equ	0Ch	; INT 33h functions
MOUSE_SWAP_HANDLER	equ	14h
MOUSE_SET_ALTERNATE	equ	18h
MOUSE_GET_ALTERNATE	equ	19h

INT_39		equ	39CDh		; the instruction `int 39h' as a word

PORT_B		equ	61h		; the speaker port, and the parity check
CMOS_INDEX	equ	70h		; bit 7 of this port blocks the NMI
PS2_PORT_A	equ	92h
PS2_A20		equ	2
KBC_DATA	equ	60h		; the keyboard controller
KBC_COMMAND	equ	64h
KBC_BUSY	equ	2
KBC_WRITE_OUTPUT equ	0D1h
KBC_A20_OFF	equ	0DDh

FLAGS_286	equ	7000h		; NT and IOPL
DR6_SINGLE_STEP	equ	4000h
DR7_EXACT	equ	300h		; LE and GE: exact data breakpoints
DR7_FIRST_FIELD	equ	0F0000h		; the access type and the length for register 0

; TD386's functions (INT 0FFh, the number in BX)
MON_SET_DR0	equ	0
MON_SET_DR1	equ	1
MON_SET_DR2	equ	2
MON_SET_DR3	equ	3
MON_GET_DR6	equ	4
MON_SET_DR6	equ	6
MON_SET_DR7	equ	7
MON_CALL_DONE	equ	0Fh
MON_PROGRAM_ENDED	equ	16h
MON_CTRL_C	equ	17h
MON_DEBUGGER_ENDED	equ	1Bh
MON_PROGRAM_CALL_1	equ	1Dh
MON_BREAK_HANDLER	equ	20h
MON_DISARM_BREAKS	equ	22h
MON_ADD_BREAK	equ	23h
MON_REMOVE_BREAK	equ	24h
MON_BREAK_HIT	equ	25h
MON_BREAK_AFTER_DOS	equ	2Fh
MON_PROGRAM_CALL_2	equ	33h

; The header of a device driver
DEVICE	struc
DEV_NEXT	dd	-1
DEV_ATTRIBUTES	dw	?
DEV_STRATEGY	dw	?
DEV_INTERRUPT	dw	?
DEV_NAME	db	'        '
DEVICE	ends

DEV_CHARACTER	equ	8000h		; DEV_ATTRIBUTES: a character device

; DOS's request to a driver
DRIVER_REQUEST	struc
DR_LENGTH	db	?
DR_UNIT		db	?
DR_COMMAND	db	?
DR_STATUS	dw	?
		db	8 dup (?)
DR_CHARACTER	db	?		; for "read, but leave the character"
DR_ADDRESS	dd	?		; the data; for "initialise" the end of the driver
DR_COUNT	dw	?		; read and write
		dw	?
DRIVER_REQUEST	ends

DR_COMMAND_LINE	equ	DR_COUNT	; initialise: a far pointer

DR_DONE		equ	100h		; DR_STATUS
DR_UNKNOWN_COMMAND	equ	8003h
LAST_COMMAND	equ	10h

; What the debugger writes to the device
HARDWARE_REQUEST	struc
RQ_COMMAND	db	0		; RQ_...
RQ_ACCESS	db	0		; 0 reads, 1 writes, 2 both, 3 to 5 the same for ports, 6 execution;
					;   RQ_CLEAR: the breakpoint's number
RQ_ADDRESS_MATCH	db	0	; MATCH_EQUAL or MATCH_INSIDE
RQ_ADDRESS	dd	0		; linear addresses
RQ_ADDRESS_END	dd	0
RQ_PASS_COUNT	dw	0
		dw	0		; not looked at (probably the size of the data)
RQ_DATA_MATCH	db	0		; MATCH_...
RQ_DATA		dd	0
RQ_DATA_END	dd	0
RQ_DATA_MASK	dd	0
HARDWARE_REQUEST	ends

RQ_POINTER	equ	RQ_ACCESS	; RQ_INSTALL and RQ_INTERFACE: a far pointer here
RQ_INTERFACE	equ	8		; the last command (see REQUESTS): a pointer to INTERFACE for TD386

MATCH_ANY	equ	0
MATCH_EQUAL	equ	1
MATCH_NOT_EQUAL	equ	2
MATCH_ABOVE	equ	3
MATCH_BELOW	equ	4
MATCH_NOT_ABOVE	equ	5
MATCH_NOT_BELOW	equ	6
MATCH_INSIDE	equ	7
MATCH_OUTSIDE	equ	8

; What it can read back. The names from RP_SOFTWARE to RP_DATA are inferred from the values.
HARDWARE_REPLY	struc
RP_STATUS	db	0		; RP_...
RP_VERSION	dw	0		; RQ_STATUS: the interface's version
RP_SOFTWARE	dw	0		;   the driver's version
RP_BREAKS	db	0		;   how many breakpoints there are
RP_FEATURES	db	0
RP_ACCESSES	db	0		;   a bit for each RQ_ACCESS
RP_ADDRESSES	dw	0		;   a bit for each RQ_ADDRESS_MATCH
RP_DATA		dw	0		;   a bit for each RQ_DATA_MATCH
		db	5 dup (0)
RP_FLAG_SEGMENT	dw	0		;   the segment whose byte 0 is PROGRAM_RUNS
HARDWARE_REPLY	ends

RP_HANDLE	equ	RP_VERSION	; RQ_SET: the breakpoint's number, a byte

CAN_TYPES	equ	46h		; writes, both, execution
CAN_ADDRESSES	equ	82h		; MATCH_EQUAL, MATCH_INSIDE
CAN_DATA	equ	1		; MATCH_ANY (though SET_BREAK does nearly all of them)

RP_OK		equ	0
RP_BAD_HANDLE	equ	1
RP_NOT_POSSIBLE	equ	3
RP_NO_MORE	equ	4
RP_NO_HARDWARE	equ	5
RP_BAD_REQUEST	equ	7
RP_NOT_INSTALLED	equ	8

NO_HANDLE	equ	0FFh
FIRST_MONITOR_HANDLE	equ	10

; One of our breakpoints: how to compare the data
HARDWARE_BREAK	struc
HB_ADDRESS	dd	0		; as segment:offset
HB_MASK		dd	0		; the bits that count; 0: any data will do
HB_LOW		dd	0
HB_HIGH		dd	0
HARDWARE_BREAK	ends

HARDWARE_BREAK_SHIFT	equ	4	; size HARDWARE_BREAK is 16
DEBUG_REGISTERS	equ	4
BAD_ACCESS	equ	2		; ACCESS_CODES: the 80386 has no such breakpoint
HIT_IN_DRIVER	equ	0FEh		; the number for a breakpoint hit in this driver

TS_READING	equ	1		; TRANSFER_STATE
TS_WRITING	equ	2

; The parameters for DOS_EXEC
EXEC_BLOCK	struc
EX_ENVIRONMENT	dw	0
EX_TAIL		dw	0, 0
EX_FCB_1	dw	0, 0
EX_FCB_2	dw	0, 0
EX_STACK	dd	0		; where DOS puts the program's SS:SP and CS:IP
EX_START	dd	0
EXEC_BLOCK	ends

PATH_SIZE	equ	80
IO_SIZE		equ	800h
FPU_STATE_SIZE	equ	108		; what FNSAVE writes with 32-bit operands

CODE	segment	para public use16 'CODE'
	assume	cs:CODE, ds:CODE, es:nothing, ss:nothing

DEVICE_HEADER	DEVICE <-1, DEV_CHARACTER, STRATEGY, INTERRUPT, 'TDHDEBUG'>

	align	16

; Not zero while the debugged program runs. While it is 0, INT_1 lets debug exceptions pass. The
; debugger sets it through REPLY.RP_FLAG_SEGMENT, whose offset 0 is this byte: so the byte has to
; be at a paragraph's start.
PROGRAM_RUNS	db	0

; What TD386.EXE needs to know of this driver, in the order of TD386's DRIVER_... variables. TD386
; gets the table's address with the request RQ_INTERFACE. The code from here to INT_1 is not used
; by the driver itself: it runs in virtual-86 mode for TD386, which has no memory of its own there.
INTERFACE	dw	DEBUGGER_PATH	; the debugger's path, for EXEC
	dw	PROGRAM_PATH		; the program's path
	dw	COMMAND_TAIL		; the command tail
	dw	FCB_1
	dw	FCB_2
	dw	DEBUGGER_EXEC		; EXEC parameters for the debugger
	dw	PROGRAM_EXEC		; and for the program
	dw	SPARE_SEGMENT		; the segment of START_DEBUGGER's memory block
	dw	START_DEBUGGER		; virtual-86 mode starts here
	dw	DO_INT_21		; a DOS call for TD386
	dw	INT_21_DONE		; what INT 21h is to return to
	dw	PROGRAM_ENDED		; the program's terminate address
	dw	PROGRAM_CTRL_C		; the program's Ctrl-C address
	dw	V86_STACK
	dw	PROGRAM_CALL_1		; a breakpoint that the program can call
	dw	LEAVE_PROTECTED		; the way back to real mode
	dw	INITIALISE		; the size of the driver without the -E space
ENVIRONMENT_SPACE	dw	12Ch	; bytes for a copy of the environment (-E): not an address
	dw	DO_FPU_STATE
	dw	FPU_OPERATION
	dw	FPU_STATE
	dw	FPU_IS_REAL
	dw	IO_CHUNKS
	dw	IO_BUFFER
	dw	DEBUGGER_AREA
	dw	DEBUGGER_EXEC		; the same block again
	dw	INT_21
	dw	STOP_AFTER_DOS
	dw	OLD_INT_21
	dw	DOS_DEPTH
	dw	BREAK_WANTED
	dw	DO_INTERRUPT
	dw	DO_INTERRUPT+1
	dw	MONITOR_RUNS
	dw	JUMP_TO_EBX
	dw	XMS_ENTRY
	dw	XMS_HANDLE
if BC30
	dw	KEEP_A20
endif
	dw	PROGRAM_CALL_2
	dw	INT_33
	dw	PROGRAM_IS_IN

DEBUGGER_PATH	db	PATH_SIZE dup (0)
PROGRAM_PATH	db	PATH_SIZE dup (0)
COMMAND_TAIL	db	PATH_SIZE dup (0)
FCB_1	db	12 dup (0)
FCB_2	db	12 dup (0)
SPARE_SEGMENT	dw	0
DEBUGGER_AREA	db	622h dup (0)		; TD386 gives its address to the debugger
XMS_ENTRY	dd	0		; the XMS driver, and TD386's block of extended memory
XMS_HANDLE	dw	0
if BC30
XMS_START	db	5 dup (90h)	; the XMS driver's first five bytes, which HOOK_XMS replaces
XMS_REST	dd	0		; where the jump there goes
XMS_IS_HOOKED	db	0
KEEP_A20	db	0		; TD386 sets it: leave A20 and the ports as they are at the end
endif

; DOS comes here when the program has ended.
PROGRAM_ENDED:
	mov	cs:DOS_DEPTH, 0
	jmp	REPORT_ENDED

	db	246 dup (0)

DEBUGGER_EXEC	EXEC_BLOCK <0, COMMAND_TAIL, FCB_1, FCB_2>
PROGRAM_EXEC	EXEC_BLOCK <0, COMMAND_TAIL, FCB_1, FCB_2>

; The mouse handlers of the program and of the debugger, and the mouse driver.
PROGRAM_MOUSE	dd	0
DEBUGGER_MOUSE	dd	0
OLD_INT_33	dd	0

; INT 33h, the mouse. The driver is told to call MOUSE_EVENT in place of any handler it is given:
; program and debugger each have a handler, and only the one whose memory is mapped may be called.
;
; bug: BX is lost, and ES:DX comes back changed for every function, which is right for 14h only. For
; 19h, which asks for a handler, ES:DX is not an address, but it is stored as the new handler.
INT_33:
	cmp	ax, MOUSE_SET_HANDLER
	je	short @@1
	cmp	ax, MOUSE_SWAP_HANDLER
	je	short @@1
	cmp	ax, MOUSE_SET_ALTERNATE
	je	short @@1
	cmp	ax, MOUSE_GET_ALTERNATE
	je	short @@1
	jmp	short @@4
@@1:
	cli
	cmp	cs:PROGRAM_IS_IN, 0
	jne	short @@2
	mov	bx, offset DEBUGGER_MOUSE
	jmp	short @@3
@@2:
	mov	bx, offset PROGRAM_MOUSE
@@3:
	push	dword ptr cs:[bx]	; the handler until now, for the caller
	mov	cs:[bx], dx
	mov	cs:[bx+2], es
	mov	bx, cs
	mov	es, bx
	mov	dx, offset MOUSE_EVENT
	sti
	pushf
	call	cs:OLD_INT_33
	pop	dx
	pop	es
	iret
@@4:
	jmp	cs:OLD_INT_33

; The mouse driver calls this.
MOUSE_EVENT:
	cmp	cs:PROGRAM_IS_IN, 0
	jne	short @@1
	jmp	cs:DEBUGGER_MOUSE
@@1:
	jmp	cs:PROGRAM_MOUSE

NO_MOUSE:
	retf

if BC30

; In front of the XMS driver: nobody may switch the address line A20 off while TD386 runs in the
; memory above 1M. The caller is told that it is done.
XMS_HOOK:
	cmp	ah, XMS_A20_OFF
	je	short @@1
	cmp	ah, XMS_LOCAL_A20_OFF
	je	short @@1
	jmp	cs:XMS_REST
@@1:
	mov	ax, 1
	retf

; Puts a jump to XMS_HOOK at the start of the XMS driver. The XMS standard has a jump there for this
; purpose: a short one with three spare bytes, a near one or a far one. ES is this segment.
HOOK_XMS:
	cmp	cs:XMS_HANDLE, 0
	je	short @@5
	push	ds
	push	es
	lds	si, cs:XMS_ENTRY
	mov	di, offset XMS_START
	mov	cx, 5
	cld
	rep movsb
	sub	si, 5
	mov	di, offset XMS_REST
	cmp	byte ptr [si], JMP_NEAR
	jne	short @@1
	inc	si
	lodsw
	add	ax, si
	stosw
	mov	ax, ds
	stosw
	jmp	short @@3
@@1:
	cmp	byte ptr [si], JMP_FAR
	jne	short @@2
	inc	si
	movsw
	movsw
	jmp	short @@3
@@2:
	cmp	byte ptr [si], JMP_SHORT
	jne	short @@4
	inc	si
	lodsb
	cbw
	add	ax, si
	stosw
	mov	ax, ds
	stosw
@@3:
	cli
	les	di, es:XMS_ENTRY
	mov	al, JMP_FAR
	stosb
	mov	ax, offset XMS_HOOK
	stosw
	mov	ax, cs
	stosw
	sti
	mov	ax, cs
	mov	ds, ax
	inc	cs:XMS_IS_HOOKED
@@4:
	pop	es
	pop	ds
@@5:
	ret

; Gives the XMS driver its first bytes back. DS is this segment.
UNHOOK_XMS:
	cmp	cs:XMS_IS_HOOKED, 0
	je	short @@1
	push	ds
	push	es
	cli
	les	di, cs:XMS_ENTRY
	mov	si, offset XMS_START
	mov	cx, 5
	cld
	rep movsb
	sti
	dec	cs:XMS_IS_HOOKED
	pop	es
	pop	ds
@@1:
	ret

endif

; The first code in virtual-86 mode: takes INT 33h, puts aside 4K for TD386 and starts the debugger.
; TD386 gets the result in DL: 0 no memory, 1 the debugger ran, 2 it could not be started.
START_DEBUGGER:
	mov	ax, cs
	mov	ds, ax
	mov	es, ax
	mov	ss, ax
	mov	sp, offset V86_STACK
if BC30
	call	HOOK_XMS
endif
	push	es
	xor	ax, ax
	mov	es, ax
	mov	bx, 33h*4
	cli
	mov	eax, es:[bx]
	mov	cs:OLD_INT_33, eax
	sti
	mov	word ptr cs:DEBUGGER_MOUSE+2, cs
	mov	word ptr cs:DEBUGGER_MOUSE, offset NO_MOUSE
	mov	word ptr cs:PROGRAM_MOUSE+2, cs
	mov	word ptr cs:PROGRAM_MOUSE, offset NO_MOUSE
	pop	es
	mov	ah, DOS_ALLOCATE
	mov	bx, 100h
	int	21h
	mov	cs:SPARE_SEGMENT, ax
	mov	dl, 0
	jb	short @@1
	mov	bx, offset DEBUGGER_EXEC
	mov	dx, offset DEBUGGER_PATH
	mov	ax, DOS_EXEC*256
	int	21h
	pushf
	mov	ah, DOS_FREE
	mov	es, cs:SPARE_SEGMENT
	int	21h
	popf
	mov	dl, 1
	adc	dl, 0
@@1:
	mov	bx, MON_DEBUGGER_ENDED
	int	0FFh

; A software interrupt for the debugger. TD386 changes the number, which is DDh in the file.
DO_INTERRUPT:
	int	0DDh

	push	bx
	mov	bx, MON_CALL_DONE
	int	0FFh

; A DOS call for TD386. DOS's carry flag travels to TD386 in bit 31 of EAX.
DO_INT_21:
	int	21h
INT_21_DONE:
	rcl	eax, 1
	ror	eax, 1
	push	bx
	mov	bx, MON_CALL_DONE
	int	0FFh

REPORT_ENDED:
	mov	bx, MON_PROGRAM_ENDED
	int	0FFh

; INT 23h of the program.
PROGRAM_CTRL_C:
	mov	bx, MON_CTRL_C
	int	0FFh

; Two far routines whose addresses TD386 writes into the program, which calls them: a call stops the
; program and brings the debugger back.
PROGRAM_CALL_1:
	mov	cx, bx
	mov	bx, MON_PROGRAM_CALL_1
	int	0FFh
	retf

PROGRAM_CALL_2:
	mov	cx, bx
	mov	bx, MON_PROGRAM_CALL_2
	int	0FFh
	retf

; Saves or restores the coprocessor's state in FPU_STATE through a coprocessor instruction in the
; emulator's form, INT 39h for DDh. TD386 first writes the second byte: 36h for FNSAVE, 26h for FRSTOR.
; Where there is a coprocessor, the emulator's interrupt replaces the INT 39h with the real
; instruction; so if INT 39h is still there afterwards, the emulator did the work.
FPU_IS_REAL	db	0
DO_FPU_STATE:
	mov	word ptr cs:FPU_INSTRUCTION, INT_39
FPU_INSTRUCTION:
	int	39h
FPU_OPERATION	db	0
	dw	FPU_STATE
	xor	al, al
	cmp	word ptr cs:FPU_INSTRUCTION, INT_39
	je	short @@1
	inc	al
@@1:
	mov	cs:FPU_IS_REAL, al
	mov	bx, MON_CALL_DONE
	int	0FFh

FPU_STATE	db	FPU_STATE_SIZE dup (0)

; Jumps to the far address in EBX.
JUMP_TO_EBX:
	push	ebx
	retf

; TD386 leaves protected mode by a jump to here: takes its INT 21h hook out, sets the address line
; A20 and the speaker port back and gives the extended memory back. BL is for port 61h, CX is not 0
; on a machine with a PS/2's port 92h. TD386 has put 4Ch and the exit code in AX, and the RETF goes to
; the address it has put in V86_STACK.
LEAVE_PROTECTED:
	mov	ax, cs
	mov	es, ax
	mov	ds, ax
	mov	ss, ax
	mov	sp, offset V86_STACK
	push	edx
	push	ax
	push	es
	xor	ax, ax
	mov	es, ax
	mov	eax, OLD_INT_21
	mov	dword ptr es:[21h*4], eax
	pop	es
if BC30
	call	UNHOOK_XMS
	cmp	cs:KEEP_A20, 0
	jne	short @@2
	call	RESTORE_PORTS
@@2:
else
	call	RESTORE_PORTS
endif
	cmp	cs:XMS_HANDLE, 0
	je	short @@1
	push	edx
	mov	ah, XMS_UNLOCK
	mov	dx, cs:XMS_HANDLE
	call	cs:XMS_ENTRY
	mov	ah, XMS_FREE
	call	cs:XMS_ENTRY
	mov	cs:XMS_HANDLE, 0
	pop	edx
@@1:
	pop	ax
	retf

; Port 61h from BL, NMI on, A20 off: port 92h when CX is not 0, else the keyboard controller.
; 3.0 leaves A20 to the XMS driver when TD386 has its memory from there, and does not touch the ports.
RESTORE_PORTS:
if BC30
	cmp	cs:XMS_HANDLE, 0
	je	short @@3
	mov	ah, XMS_A20_OFF
	call	cs:XMS_ENTRY
	ret
@@3:
endif
	mov	al, bl
	out	PORT_B, al
	mov	al, 0
	out	CMOS_INDEX, al
	jcxz	@@2
	in	al, PS2_PORT_A
	and	al, not PS2_A20
	jmp	short @@1
@@1:
	out	PS2_PORT_A, al
	ret

@@2:
	call	WAIT_KBC
	mov	al, KBC_WRITE_OUTPUT
	out	KBC_COMMAND, al
	call	WAIT_KBC
	mov	al, KBC_A20_OFF
	out	KBC_DATA, al
	ret

; Waits until the keyboard controller takes a byte.
WAIT_KBC:
	xor	cx, cx
@@1:
	in	al, KBC_COMMAND
	test	al, KBC_BUSY
	loopne	@@1
	ret

DOS_DEPTH	dw	0		; INT 21h calls that have not returned
OLD_INT_21	dd	0
BREAK_WANTED	db	0		; the break key was pressed inside DOS: stop on the way out

; INT 21h: counts the calls, because the debugger may not stop the program inside DOS.
INT_21:
	inc	cs:DOS_DEPTH
	pushf
	call	cs:OLD_INT_21
	push	bp
	mov	bp, sp
	push	ax
	lahf				; the flags DOS returned, into the caller's
	mov	[bp+6], ah
	pop	ax
	pop	bp
	dec	cs:DOS_DEPTH
	jne	short @@1
	cmp	cs:BREAK_WANTED, 0
	jne	short STOP_AFTER_DOS
@@1:
	iret
STOP_AFTER_DOS:
	push	ax
	push	bx
	mov	cs:BREAK_WANTED, 0
	mov	bx, MON_BREAK_AFTER_DOS
	int	0FFh

	db	128 dup (0)
V86_STACK	label	byte			; the stack's top
	db	256 dup (0)
IO_STACK	label	byte
IO_BUFFER	db	IO_SIZE dup (0)

; Reads or writes a file for TD386 (AH is DOS_READ or DOS_WRITE, BX the handle, DS:DX the data, CX the
; size), IO_SIZE bytes at a time through IO_BUFFER. The data may be in memory that DOS cannot reach.
IO_CHUNKS:
	mov	si, cx
	xor	di, di
	cld
@@1:
	mov	cx, IO_SIZE
	cmp	cx, si
	jbe	short @@2
	mov	cx, si
@@2:
	sub	si, cx
	cmp	ah, DOS_WRITE
	jne	short @@3
	push	si
	push	di
	push	cx
	push	cs
	pop	es
	mov	si, dx
	mov	di, offset IO_BUFFER
	shr	cx, 2
	rep movsd
	pop	cx
	push	cx
	and	cx, 3
	rep movsb
	pop	cx
	pop	di
	pop	si
@@3:
	push	ax
	push	ds
	push	dx
	push	cs
	pop	ds
	mov	dx, offset IO_BUFFER
	int	21h
	pop	dx
	pop	ds
	jb	short @@7
	add	di, ax
	cmp	ax, cx
	pop	ax
	pushf				; of `cmp ax, cx': not equal at the end of the file or on a full disk
	cmp	ah, DOS_READ
	jne	short @@4
	push	si
	push	di
	push	cx
	push	ds
	push	cs
	pop	ds
	pop	es
	mov	si, offset IO_BUFFER
	mov	di, dx
	shr	cx, 2
	rep movsd
	pop	cx
	push	cx
	and	cx, 3
	rep movsb
	push	es
	pop	ds
	pop	cx
	pop	di
	pop	si
@@4:
	add	dx, cx
	popf
	jne	short @@6
	and	si, si
	jne	@@1
	mov	ax, di
@@5:
	pushf
	pop	cx
	mov	bx, MON_CALL_DONE
	int	0FFh
@@6:
	mov	ax, di
	clc
	jmp	@@5
@@7:
	pop	di
	jmp	@@5

; ---- the hardware breakpoint driver ----

; What the debugger writes to the device, and what it can read back.
REQUEST	HARDWARE_REQUEST <>
REPLY	HARDWARE_REPLY <0, 1, 1, 4, 0, CAN_TYPES, CAN_ADDRESSES, CAN_DATA>

DEVICE_COMMANDS	dw	INITIALISE	; 0: initialise
	dw	BAD_COMMAND, BAD_COMMAND, BAD_COMMAND	; 1 to 3: media check, BPB, IOCTL
	dw	READ_REPLY		; 4: read
	dw	PEEK_REPLY		; 5: read, but leave the character
	dw	DO_NOTHING, DO_NOTHING	; 6, 7: the input's state, empty it
	dw	WRITE_REQUEST, WRITE_REQUEST	; 8, 9: write
	dw	DO_NOTHING, DO_NOTHING	; 10, 11: the output's state, empty it
	dw	BAD_COMMAND, BAD_COMMAND, BAD_COMMAND, BAD_COMMAND, BAD_COMMAND	; 12 to 15, and all above

REQUESTS	dw	INSTALL		; RQ_INSTALL
	dw	GET_STATUS		; RQ_STATUS
	dw	ENABLE			; RQ_ENABLE
	dw	DISABLE			; RQ_DISABLE
	dw	SET_BREAK		; RQ_SET
	dw	CLEAR_BREAK		; RQ_CLEAR
	dw	SET_IO_BASE		; RQ_IO_BASE
	dw	RESTORE			; RQ_RESTORE
	dw	GET_INTERFACE		; RQ_INTERFACE

CHUNK_SIZES	db	4, 1, 2, 1	; the longest piece from an address, by its lowest two bits
LENGTH_CODES	db	0, 0, 4, 0, 0Ch	; a piece's length in DR7, by its size (1, 2, 4)
CALLER_SS	dw	0
CALLER_SP	dw	0
	db	128 dup (0)
DRIVER_STACK	label	byte
DOS_REQUEST	dd	0		; the address of DOS's request
OLD_INT_1	dd	0
BREAK_HANDLER	dd	0		; the debugger's
DR7_VALUE	dd	0		; DR7 with the breakpoints on, but for its bits 8 and 9
IS_386	db	0
IS_INSTALLED	db	0
REGISTER_OWNERS	db	0, 0, 0, 0	; the number of each debug register's breakpoint (from 1), or 0
ACCESS_CODES	db	BAD_ACCESS, 1, 3, BAD_ACCESS, BAD_ACCESS, BAD_ACCESS, 0	; DR7's codes, by RQ_ACCESS
REGISTERS_FREE	db	DEBUG_REGISTERS
DATA_SIZE_LESS_1	dw	0
HARDWARE_BREAKS	HARDWARE_BREAK	DEBUG_REGISTERS dup (<>)
SIZE_MASKS	dd	0FFh, 0FFFFh, 0FFFFFFh, 0FFFFFFFFh
TRANSFER_STATE	db	0		; TS_...
BYTES_DONE	dw	0		; of the request or the reply, so far

; The debug registers a range takes, or 0 for more than four: a row for each size from 1 to 16, and in
; it a column for each value of the address's lowest two bits.
REGISTERS_NEEDED	db	1, 1, 1, 1
	db	1, 2, 1, 2
	db	2, 2, 2, 2
	db	1, 3, 2, 3
	db	2, 3, 3, 2
	db	2, 4, 2, 3
	db	3, 3, 3, 3
	db	2, 4, 3, 4
	db	3, 4, 4, 3
	db	3, 0, 3, 4
	db	4, 4, 4, 4
	db	3, 0, 4, 0
	db	4, 0, 0, 4
	db	4, 0, 4, 0
	db	0, 0, 0, 4
	db	4, 0, 0, 0
NO_REGISTERS	db	0		; -R: never use the debug registers
NO_MONITOR	db	0		; -B: never give breakpoints to TD386
MONITOR_RUNS	db	0		; TD386 is in control: it owns the debug registers
PROGRAM_IS_IN	dw	7		; TD386 sets it: 1 the program's memory is mapped, 0 the debugger's

; The device's strategy and interrupt routines.
STRATEGY:
	mov	word ptr cs:DOS_REQUEST+2, es
	mov	word ptr cs:DOS_REQUEST, bx
	retf
INTERRUPT:
	push	es
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	ds
	mov	ax, cs
	mov	ds, ax
	mov	CALLER_SS, ss
	mov	CALLER_SP, sp
	mov	ss, ax
	mov	sp, offset DRIVER_STACK
	les	bx, DOS_REQUEST
	mov	al, es:[bx].DR_COMMAND
	cmp	al, LAST_COMMAND
	jl	short @@1
	mov	al, LAST_COMMAND
@@1:
	cbw
	add	ax, ax
	mov	si, ax
	call	DEVICE_COMMANDS[si]
	les	bx, DOS_REQUEST
	or	ah, DR_DONE/256
	mov	es:[bx].DR_STATUS, ax
	mov	ss, CALLER_SS
	mov	sp, CALLER_SP
	pop	ds
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	es
	retf

DO_NOTHING:
	xor	ax, ax
	ret

BAD_COMMAND:
	mov	ax, DR_UNKNOWN_COMMAND
	ret

; Reads the next bytes of REPLY. The first read after a write starts at its beginning.
READ_REPLY:
	cmp	TRANSFER_STATE, TS_READING
	je	short @@1
	mov	BYTES_DONE, 0
	mov	TRANSFER_STATE, TS_READING
@@1:
	mov	cx, es:[bx].DR_COUNT
	les	di, es:[bx].DR_ADDRESS
	cld
	mov	si, offset REPLY
	add	si, BYTES_DONE
@@2:
	movsb
	inc	BYTES_DONE
	loop	@@2
	xor	ax, ax
	ret

PEEK_REPLY:
	mov	al, REPLY.RP_STATUS
	mov	es:[bx].DR_CHARACTER, al
	xor	ax, ax
	ret

; Collects a request. When all of it is there, does it: the state goes to REPLY.
;
; bug: BYTES_DONE is only set back when there was a read since. A second request without a read in
; between goes behind the first one, over REPLY and DEVICE_COMMANDS.
WRITE_REQUEST:
	cmp	TRANSFER_STATE, TS_WRITING
	je	short @@1
	mov	BYTES_DONE, 0
	mov	TRANSFER_STATE, TS_WRITING
@@1:
	mov	cx, es:[bx].DR_COUNT
	les	di, es:[bx].DR_ADDRESS
	mov	si, offset REQUEST
	add	si, BYTES_DONE
@@2:
	mov	al, es:[di]
	inc	di
	mov	[si], al
	inc	si
	inc	BYTES_DONE
	cmp	BYTES_DONE, size HARDWARE_REQUEST
	je	short @@3
	loop	@@2
	jmp	short @@5
@@3:
	mov	al, REQUEST.RQ_COMMAND
	cmp	al, RQ_INTERFACE+1
	jge	short @@7
	cbw
	add	ax, ax
	je	short @@4
	cmp	al, RQ_INTERFACE*2
	je	short @@4
	cmp	IS_INSTALLED, 0
	je	short @@6
@@4:
	mov	di, ax
	mov	REPLY.RP_STATUS, RP_OK
	call	REQUESTS[di]
@@5:
	xor	ax, ax
	ret
@@6:
	mov	REPLY.RP_STATUS, RP_NOT_INSTALLED
	xor	ax, ax
	ret
@@7:
	mov	REPLY.RP_STATUS, RP_BAD_REQUEST
	xor	ax, ax
	ret

; Gives TD386 the address of INTERFACE.
GET_INTERFACE:
	les	di, dword ptr REQUEST.RQ_POINTER
	mov	word ptr es:[di], offset INTERFACE
	mov	es:[di+2], cs
	xor	ax, ax
	mov	BYTES_DONE, ax		; the next request starts at the beginning again
	ret

; Takes INT 1. RQ_POINTER is the debugger's routine for a breakpoint.
INSTALL:
	cmp	IS_386, 0
	je	short @@4
	mov	eax, dword ptr REQUEST.RQ_POINTER
	mov	BREAK_HANDLER, eax
	xor	eax, eax
	mov	DR7_VALUE, eax
	xor	eax, eax
	cmp	MONITOR_RUNS, 0
	je	short @@1
	mov	bx, MON_SET_DR7
	int	0FFh
	jmp	short @@2
@@1:
	mov	dr7, eax
@@2:
	mov	es, ax
	mov	eax, dword ptr es:[1*4]
	mov	OLD_INT_1, eax
	mov	word ptr es:[1*4], offset INT_1
	mov	word ptr es:[1*4+2], cs
	inc	IS_INSTALLED
	cmp	MONITOR_RUNS, 0
	je	short @@3
	mov	eax, dword ptr REQUEST.RQ_POINTER
	mov	bx, MON_BREAK_HANDLER
	int	0FFh
@@3:
	mov	ax, cs
	mov	es, ax
	xor	al, al
	mov	di, offset REGISTER_OWNERS
	mov	cx, 4
	cld
	rep stosb
	mov	REGISTERS_FREE, DEBUG_REGISTERS
	ret
@@4:
	mov	REPLY.RP_STATUS, RP_NO_HARDWARE
	ret

; SET_BREAK's RP_HANDLE is in the place of the version, so that has to be put back. The rest of the
; answer never changes.
GET_STATUS:
	mov	REPLY.RP_VERSION, 1
	ret

; The debugger is about to start the program: breakpoints on.
ENABLE:
	call	CLEAR_DR6
	mov	PROGRAM_RUNS, 0
	mov	eax, DR7_VALUE
	or	ah, DR7_EXACT/256
	cmp	MONITOR_RUNS, 0
	je	short @@1
	mov	bx, MON_SET_DR7
	int	0FFh
	jmp	short @@2
@@1:
	mov	dr7, eax
@@2:
	ret

; The program has stopped: breakpoints off.
DISABLE:
	mov	PROGRAM_RUNS, 0
	xor	ax, ax
	cmp	MONITOR_RUNS, 0
	je	short @@1
	mov	bx, MON_SET_DR7
	int	0FFh
	mov	bx, MON_DISARM_BREAKS
	int	0FFh
	jmp	short @@2
@@1:
	mov	dr7, eax
@@2:
	ret

; Sets a breakpoint on the memory from RQ_ADDRESS to RQ_ADDRESS_END. The debug registers can do up to
; 16 bytes, in up to four aligned pieces of 1, 2 or 4 bytes, for writes, for reads and writes together,
; and for execution. What they cannot do goes to TD386, which has its own way with page faults.
; RP_HANDLE is the breakpoint's number: 1 to 4 here, FIRST_MONITOR_HANDLE and up for TD386's.
SET_BREAK:
	push	eax
	cmp	NO_REGISTERS, 0
	jne	@@11
	cmp	REQUEST.RQ_DATA_MATCH, MATCH_OUTSIDE
	je	@@13
	cmp	REQUEST.RQ_DATA_MATCH, MATCH_NOT_EQUAL
	je	@@13
	cmp	REQUEST.RQ_PASS_COUNT, 1
	jg	@@13
	cmp	REQUEST.RQ_ADDRESS_MATCH, MATCH_INSIDE
	je	short @@1
	cmp	REQUEST.RQ_ADDRESS_MATCH, MATCH_EQUAL
	jne	@@13
	xor	eax, eax
	jmp	short @@2
@@1:
	mov	eax, REQUEST.RQ_ADDRESS_END
	sub	eax, REQUEST.RQ_ADDRESS
	cmp	eax, 10h
	jge	@@13
	cmp	eax, 4			; only up to 4 bytes can be compared
	jb	short @@2
	cmp	REQUEST.RQ_DATA_MATCH, MATCH_ANY
	jg	@@13
@@2:
	mov	DATA_SIZE_LESS_1, ax
	xor	dx, dx
	xor	bh, bh
	mov	bl, REQUEST.RQ_ACCESS
	mov	dl, ACCESS_CODES[bx]
	cmp	dl, BAD_ACCESS
	je	@@13
	mov	dl, al
	inc	dl			; DL: bytes to go
	mov	bx, word ptr REQUEST.RQ_ADDRESS
	and	bx, 3
	shl	ax, 1
	shl	ax, 1
	add	bx, ax
	mov	al, REGISTERS_NEEDED[bx]
	cmp	al, 0
	je	@@13
	cmp	al, REGISTERS_FREE
	jg	@@11
	mov	byte ptr REPLY.RP_HANDLE, NO_HANDLE
	mov	eax, REQUEST.RQ_ADDRESS
	xor	ecx, ecx
	xor	ebx, ebx
@@3:
	mov	di, ax
	and	di, 3
	mov	cl, CHUNK_SIZES[di]
@@4:
	cmp	cl, dl			; halve the piece until it is no longer than the rest
	jle	short @@5
	shr	cl, 1
	jmp	@@4
@@5:
	sub	dl, cl
@@6:
	cmp	REGISTER_OWNERS[bx], 0
	je	short @@7
	inc	bx
if BC30
	cmp	bx, DEBUG_REGISTERS	; REGISTERS_FREE can be too high (see CLEAR_BREAK)
	jge	@@11
endif
	jmp	@@6
@@7:
	cmp	byte ptr REPLY.RP_HANDLE, NO_HANDLE
	jne	short @@8
	mov	byte ptr REPLY.RP_HANDLE, bl
@@8:
	push	bx
	push	eax
	mov	al, byte ptr REPLY.RP_HANDLE
	inc	al
	mov	REGISTER_OWNERS[bx], al
	push	ecx
	mov	di, 3			; the register's two enable bits
	mov	cl, bl
	shl	cl, 1
	shl	di, cl
	or	word ptr DR7_VALUE, di
	shl	cl, 1
	mov	eax, DR7_FIRST_FIELD
	shl	eax, cl
	not	eax
	and	DR7_VALUE, eax
	xor	bx, bx
	mov	bl, REQUEST.RQ_ACCESS
	mov	al, ACCESS_CODES[bx]
	pop	bx
	push	bx
	or	al, LENGTH_CODES[bx]
	add	cl, 10h			; EAX's high bits do not matter: they are shifted out or are 0
	shl	eax, cl
	or	DR7_VALUE, eax
	pop	ecx
	pop	eax
	pop	bx
	call	SET_ADDRESS[ebx*2]
	add	eax, ecx
	dec	REGISTERS_FREE
	cmp	dl, 0
	jne	@@3
	movzx	si, byte ptr REPLY.RP_HANDLE
	shl	si, HARDWARE_BREAK_SHIFT
	add	si, offset HARDWARE_BREAKS
	xor	ebx, ebx
	mov	[si].HB_MASK, ebx
	mov	di, DATA_SIZE_LESS_1
	cmp	di, 4
	jae	short @@9
	shl	di, 2
	mov	eax, SIZE_MASKS[di]
	and	eax, REQUEST.RQ_DATA_MASK
	mov	[si].HB_MASK, eax
	movzx	di, REQUEST.RQ_DATA_MATCH
	shl	di, 1
	mov	eax, REQUEST.RQ_DATA
	mov	ecx, -1
	call	DATA_LIMITS[di]
	and	eax, [si].HB_MASK
	mov	[si].HB_LOW, eax
	and	ebx, [si].HB_MASK
	mov	[si].HB_HIGH, ebx
	mov	eax, REQUEST.RQ_ADDRESS
	push	ax
	and	ax, 0Fh
	mov	word ptr [si].HB_ADDRESS, ax
	pop	ax
	shr	eax, 4
	mov	word ptr [si].HB_ADDRESS+2, ax
@@9:
	inc	byte ptr REPLY.RP_HANDLE
	cmp	NO_MONITOR, 0
	jne	short @@10
	cmp	MONITOR_RUNS, 0
	je	short @@10
	push	si
	push	bx
	mov	si, offset REQUEST
	mov	al, byte ptr REPLY.RP_HANDLE
	mov	bx, MON_ADD_BREAK	; for TD386 itself, which writes there without the program
	int	0FFh
	pop	bx
	pop	si
@@10:
	pop	eax
	ret
@@11:
	cmp	NO_MONITOR, 0
	jne	short @@12
	cmp	MONITOR_RUNS, 0
	jne	short @@14
@@12:
	mov	REPLY.RP_STATUS, RP_NO_MORE
	jmp	@@10
@@13:
	cmp	NO_MONITOR, 0
	jne	short @@15
	cmp	MONITOR_RUNS, 0
	je	short @@15
@@14:
	mov	si, offset REQUEST
	mov	al, NO_HANDLE
	mov	bx, MON_ADD_BREAK
	int	0FFh
	mov	REPLY.RP_STATUS, al
	add	ah, FIRST_MONITOR_HANDLE
	mov	byte ptr REPLY.RP_HANDLE, ah
	jmp	@@10
@@15:
	mov	REPLY.RP_STATUS, RP_NOT_POSSIBLE
	jmp	@@10

; For each way to compare the data: turns the value in EAX (EBX for the end of a range) into the lowest
; and the highest value that match, in EAX and EBX. ECX is -1.
; bug: "below 0" and "above" the highest value match everything.
DATA_LIMITS	dw	LIMITS_ANY	; MATCH_ANY
	dw	LIMITS_EQUAL		; MATCH_EQUAL
	dw	0			; MATCH_NOT_EQUAL: refused before
	dw	LIMITS_ABOVE		; MATCH_ABOVE
	dw	LIMITS_BELOW		; MATCH_BELOW
	dw	LIMITS_NOT_ABOVE	; MATCH_NOT_ABOVE
	dw	LIMITS_NOT_BELOW	; MATCH_NOT_BELOW
	dw	LIMITS_INSIDE		; MATCH_INSIDE

LIMITS_ANY:
	xor	eax, eax
	mov	ebx, ecx
	ret

LIMITS_EQUAL:
	mov	ebx, eax
	ret

LIMITS_BELOW:
	dec	eax
LIMITS_NOT_ABOVE:
	mov	ebx, eax
	xor	eax, eax
	ret

LIMITS_ABOVE:
	inc	eax
LIMITS_NOT_BELOW:
	mov	ebx, ecx
	ret

LIMITS_INSIDE:
	mov	ebx, REQUEST.RQ_DATA_END
	ret

; Load the address in EAX into a debug register, or have TD386 do it.
ASK_MONITOR:
	int	0FFh
	ret
SET_DR0:
	mov	bx, MON_SET_DR0
	cmp	MONITOR_RUNS, 0
	jne	ASK_MONITOR
	mov	dr0, eax
	ret
SET_DR1:
	mov	bx, MON_SET_DR1
	cmp	MONITOR_RUNS, 0
	jne	ASK_MONITOR
	mov	dr1, eax
	ret
SET_DR2:
	mov	bx, MON_SET_DR2
	cmp	MONITOR_RUNS, 0
	jne	ASK_MONITOR
	mov	dr2, eax
	ret
SET_DR3:
	mov	bx, MON_SET_DR3
	cmp	MONITOR_RUNS, 0
	jne	ASK_MONITOR
	mov	dr3, eax
	ret

SET_ADDRESS	dw	SET_DR0
	dw	SET_DR1
	dw	SET_DR2
	dw	SET_DR3

; Clears the breakpoint whose number is in RQ_ACCESS.
; bug: number 0 is taken for the owner of the free registers, and each is counted as free once more.
CLEAR_BREAK:
	mov	al, REQUEST.RQ_ACCESS
	cmp	al, FIRST_MONITOR_HANDLE
	jb	short @@1
	sub	al, FIRST_MONITOR_HANDLE
	mov	bx, MON_REMOVE_BREAK
	int	0FFh
	jmp	short @@5
@@1:
	xor	cl, cl			; CL: the enable bits to clear
	mov	bl, 3
	mov	dl, REGISTERS_FREE
	mov	si, offset REGISTER_OWNERS
@@2:
	cmp	[si], al
	jne	short @@3
	mov	byte ptr [si], 0
	inc	REGISTERS_FREE
	or	cl, bl
@@3:
	shl	bl, 1
	shl	bl, 1
	inc	si
	cmp	si, offset REGISTER_OWNERS+DEBUG_REGISTERS
	jl	@@2
	cmp	dl, REGISTERS_FREE
	je	short @@4
	mov	eax, DR7_VALUE
	not	cl
	and	al, cl
	mov	DR7_VALUE, eax
	ret
@@4:
	mov	al, RP_BAD_HANDLE
@@5:
	mov	REPLY.RP_STATUS, al
	ret

SET_IO_BASE:
	ret				; (for boards with a port address)

RESTORE:
	xor	eax, eax
	cmp	MONITOR_RUNS, 0
	je	short @@1
	mov	bx, MON_SET_DR7
	int	0FFh
	jmp	short @@2
@@1:
	mov	dr7, eax
@@2:
	mov	es, ax
	mov	eax, OLD_INT_1
	mov	dword ptr es:[1*4], eax
	cmp	MONITOR_RUNS, 0
	je	short @@3
	xor	eax, eax
	mov	bx, MON_BREAK_HANDLER
	int	0FFh
@@3:
	mov	IS_INSTALLED, 0
	ret

CLEAR_DR6:
	push	eax
	xor	eax, eax
	cmp	cs:MONITOR_RUNS, 0
	je	short @@1
	push	bx
	mov	bx, MON_SET_DR6
	int	0FFh
	pop	bx
	jmp	short @@2
@@1:
	mov	dr6, eax
@@2:
	pop	eax
	ret

SAVED_BX	dw	0
DRIVER_SEGMENT	dw	0
SAVED_BP	dw	0
SAVED_EAX	dd	0

; INT 1, the debug exception. Finds the breakpoint, compares the data, and goes to the debugger with its
; number in AH and the program's AX on the stack. The single step goes to the handler before this one.
INT_1:
	mov	cs:SAVED_EAX, eax
	xor	eax, eax
	cmp	cs:MONITOR_RUNS, 0
	je	short @@1
	mov	cs:SAVED_BX, bx
	mov	bx, MON_SET_DR7
	int	0FFh
	mov	bx, cs:SAVED_BX
	jmp	short @@2
@@1:
	mov	dr7, eax
@@2:
	mov	eax, cs:SAVED_EAX
	cmp	cs:MONITOR_RUNS, 0
	jne	short @@3		; TD386 has looked at this already
	mov	cs:SAVED_BP, bp
	mov	bp, sp
	mov	bp, [bp+2]
	cmp	bp, cs:DRIVER_SEGMENT
	mov	bp, cs:SAVED_BP
	jne	short @@3
	cmp	cs:PROGRAM_RUNS, 0
	je	short @@4
	add	sp, 6			; the breakpoint was hit in this driver: report that to the program under it
	push	ax
	push	ebx
	mov	ah, HIT_IN_DRIVER
	jmp	@@14
@@3:
	cmp	cs:PROGRAM_RUNS, 0
	jne	short @@7
@@4:
	call	CLEAR_DR6
	pop	word ptr cs:RETURN_ADDRESS
	pop	word ptr cs:RETURN_ADDRESS+2
	mov	eax, cs:DR7_VALUE
	or	ah, DR7_EXACT/256
	popf
	cmp	cs:MONITOR_RUNS, 0
	je	short @@5
	mov	cs:SAVED_BX, bx
	mov	bx, MON_SET_DR7
	int	0FFh
	mov	bx, cs:SAVED_BX
	jmp	short @@6
@@5:
	mov	dr7, eax
@@6:
	mov	eax, cs:SAVED_EAX
	jmp	cs:RETURN_ADDRESS

RETURN_ADDRESS	dd	0
@@7:
	push	ax
	push	ebx
	cmp	cs:MONITOR_RUNS, 0
	je	short @@8
	push	eax
	mov	bx, MON_GET_DR6
	int	0FFh
	mov	ebx, eax
	pop	eax
	jmp	short @@9
@@8:
	mov	ebx, dr6
@@9:
	call	CLEAR_DR6
	test	bx, DR6_SINGLE_STEP
	jne	short @@11
	xor	ax, ax
@@10:
	shr	bx, 1
	jb	short @@12
	inc	al
	cmp	al, DEBUG_REGISTERS
	jl	@@10
@@11:
	pop	ebx
	pop	ax
	jmp	cs:OLD_INT_1
@@12:
	mov	bx, ax
	mov	ah, cs:REGISTER_OWNERS[bx]
	movzx	bx, ah
	shl	bx, HARDWARE_BREAK_SHIFT
	add	bx, offset HARDWARE_BREAKS-size HARDWARE_BREAK
	push	eax
	mov	eax, cs:[bx].HB_MASK
	and	eax, eax
	je	short @@13
	push	ds
	push	bx
	lds	bx, cs:[bx].HB_ADDRESS
	and	eax, [bx]
	pop	bx
	pop	ds
	cmp	eax, cs:[bx].HB_LOW
	jb	short @@16
	cmp	eax, cs:[bx].HB_HIGH
	ja	short @@16
@@13:
	pop	eax
@@14:
	cmp	cs:MONITOR_RUNS, 0
	je	short @@15
	mov	bx, MON_BREAK_HIT
	int	0FFh
@@15:
	pop	ebx
	jmp	cs:BREAK_HANDLER
@@16:
	call	CLEAR_DR6		; the data does not match: go on
	mov	eax, cs:DR7_VALUE
	or	ah, DR7_EXACT/256
	cmp	cs:MONITOR_RUNS, 0
	je	short @@17
	mov	cs:SAVED_BX, bx
	mov	bx, MON_SET_DR7
	int	0FFh
	mov	bx, cs:SAVED_BX
	jmp	short @@18
@@17:
	mov	dr7, eax
@@18:
	pop	eax
	pop	ebx
	pop	ax
	mov	cs:PROGRAM_RUNS, 1
	iret

; An interrupt whose number -V sets. Nothing calls it.
CALL_ADDRESS	dw	0
CALL_MONITOR:
	pop	cs:CALL_ADDRESS
CALL_NUMBER	equ	$+1
	int	0FFh
	push	cs:CALL_ADDRESS
	ret

; ---- the start: DOS overwrites it afterwards ----

INITIALISE:
	mov	DRIVER_SEGMENT, cs
	mov	dx, offset BANNER
	mov	ah, DOS_PRINT
	int	21h
	push	sp			; an 8086 pushes SP after the decrement
	pop	ax
	cmp	ax, sp
	jne	short @@1
	mov	ax, FLAGS_286
	push	ax
	popf
	pushf
	pop	ax
	and	ax, FLAGS_286
	jne	short @@2		; in real mode a 286 keeps these bits 0
@@1:
	push	bx
	push	es
	mov	dx, offset WRONG_CPU
	jmp	short @@6
@@2:
	inc	IS_386
	mov	ax, cs
	push	bx
	mov	bx, offset PROGRAM_RUNS
	shr	bx, 4
	add	ax, bx
	mov	REPLY.RP_FLAG_SEGMENT, ax
	mov	DEBUGGER_EXEC.EX_FCB_1+2, cs
	mov	DEBUGGER_EXEC.EX_FCB_2+2, cs
	mov	DEBUGGER_EXEC.EX_TAIL+2, cs
	mov	PROGRAM_EXEC.EX_FCB_1+2, cs
	mov	PROGRAM_EXEC.EX_FCB_2+2, cs
	mov	PROGRAM_EXEC.EX_TAIL+2, cs
	push	es
	push	ds
	pop	es
	lds	bx, DOS_REQUEST
	lds	si, dword ptr [bx].DR_COMMAND_LINE
@@3:
	lodsb				; past the driver's name
	cmp	al, CR
	je	short @@7
	cmp	al, LF
	je	short @@7
	cmp	al, ' '
	jne	@@3
@@4:
	lodsb
	cmp	al, LF
	je	short @@7
	cmp	al, CR
	je	short @@7
	cmp	al, ' '
	jbe	@@4
	cmp	al, '-'
	je	short @@8
	cmp	al, '/'
	je	short @@8
@@5:
	push	cs
	pop	ds
	mov	dx, offset BAD_COMMAND_LINE
@@6:
	mov	ah, DOS_PRINT
	int	21h
	mov	word ptr DEVICE_HEADER.DEV_NAME, 0	; no name, so that nobody can open it
@@7:
	push	cs
	pop	ds
	mov	ax, offset INITIALISE
	add	ax, ENVIRONMENT_SPACE
	pop	es
	pop	bx
	mov	word ptr es:[bx].DR_ADDRESS, ax
	mov	word ptr es:[bx].DR_ADDRESS+2, cs
	xor	ax, ax
	ret
@@8:
	lodsb
	cmp	al, 'E'
	je	short @@12
	cmp	al, 'R'
	je	short @@9
	cmp	al, 'B'
	je	short @@10
	cmp	al, 'V'
	je	short @@16
	jmp	@@5
@@9:
	lodsb				; -R- turns the option off
	cmp	al, '-'
	je	@@4
	dec	si
	inc	es:NO_REGISTERS
	jmp	@@4
@@10:
	lodsb
	cmp	al, '-'
	je	@@4
	dec	si
	inc	es:NO_MONITOR
	jmp	@@4
@@11:
	jmp	@@5
@@12:
	xor	bp, bp			; -E: decimal
@@13:
	lodsb
	cmp	al, CR
	je	@@11
	cmp	al, LF
	je	@@11
	cmp	al, ' '
	jbe	@@13
	cmp	al, '='
	je	@@13
	cmp	al, ':'
	je	@@13
	cmp	al, '0'
	jb	@@11
	cmp	al, '9'
	ja	@@11
@@14:
	sub	al, '0'
	xor	ah, ah
	imul	bp, bp, 10
	jo	@@11
	add	bp, ax
	jb	@@11
	cmp	bp, 8000h
	jae	@@11
	lodsb
	cmp	al, '0'
	jb	short @@15
	cmp	al, '9'
	jbe	@@14
@@15:
	dec	si
	mov	es:ENVIRONMENT_SPACE, bp
	jmp	@@4
@@16:
	xor	bl, bl			; -V: hex
@@17:
	lodsb
	cmp	al, CR
	je	@@11
	cmp	al, LF
	je	@@11
	cmp	al, ' '
	jbe	@@17
	cmp	al, '='
	je	@@17
	cmp	al, ':'
	je	@@17
	cmp	al, '0'
	jb	@@11
	cmp	al, '9'
	jbe	short @@19
	cmp	al, 'A'
	jb	@@11
	cmp	al, 'F'
	ja	@@11
@@18:
	sub	al, 'A'-'0'-10
@@19:
	cmp	bl, 0Fh
	ja	@@11
	sub	al, '0'
	mov	cl, 4
	shl	bl, cl
	or	bl, al
	lodsb
	cmp	al, '0'
	jb	short @@20
	cmp	al, '9'
	jbe	@@19
	cmp	al, 'A'
	jb	short @@20
	cmp	al, 'F'
	jbe	@@18
@@20:
	dec	si
	mov	byte ptr cs:CALL_NUMBER, bl
	jmp	@@4

if BC30
BANNER	db	'Turbo Debugger 80386 Device Driver Version 3.0', CR, LF
else
BANNER	db	'Turbo Debugger 80386 Device Driver Version 2.51', CR, LF
endif
	db	'Copyright (C) 1988, 1991 by Borland International, Inc.', CR, LF
	db	'$'
WRONG_CPU	db	'Wrong CPU type - TDH80386 driver not installed.', CR, LF
	db	'$'
BAD_COMMAND_LINE	db	'Invalid command line - TDH80386 driver not installed.', CR, LF
	db	'$'

CODE	ends
	end
