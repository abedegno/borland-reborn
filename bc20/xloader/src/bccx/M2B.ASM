	.286p
	locals
	public	S32C_START
	public	SERVER_BP, SERVER_SP, SRV_TASK, SRV_FRAME_SIZE, SRV_PSP, SRV_ENVSEG
	public	SRV_PACKET, SAVED_STACK, SAVED_SP, SAVED_BP, SAVED_WORDS, KREQ_PTR
	public	SERVER_TABLE, SERVER_FUNCTIONS
	public	DBG_REGS, DBG_REGS_PTR, REGS_COPY, REGS_TARGET, PROG_PSP, EXEC_BLOCK, PROG_STACK, PROG_START
	public	LOADER_SP, LOADER_SS, PSP_STACK_SAVE, PROG_PATH, EXEC_STACK_TOP, PROG_STATE, PREV_PSP
	public	DEBUG_INFO, DEBUG_INFO_REGS, SEGMENT_BREAKPOINTS
	public	SEND_REG_PACKET
	public	RETURN_TO_DEBUGGER
	public	REQUEST_REGISTERS
	public	S6BE_START
	public	DEBUG_ATTACH
	public	_debug_version, _task_version_ofs	; for MAIN.C
	extrn	KERNEL_REQUEST:far
	extrn	_KERNEL_CALL_14:far
	extrn	_KERNEL_CALL_15:far
	extrn	S6F2_START:byte
	extrn	SRV_DEBUG_INIT:near, SRV_LOAD:near, SRV_ATTACH:near, SRV_RUN:near
	extrn	SRV_TERMINATE:near, SRV_BP_HOOK:near, SRV_FAR_CALL:near
; The records this module works on.
; REQ_PACKET: the task's registers as a server function sees them (_FILL_KERNEL_PARAMS copies
; them from MAIN.C's our_task_regs and back), and as a request made of the task through
; KERNEL_REQUEST: eight register slots of four bytes, then the segment registers. The function
; number is in BX (the slot MAIN.C prints as "unhandled server function"); a request's number
; also goes in BX (REQUEST_RANGE, REQUEST_3, REQUEST_REGISTERS).
REQ_PACKET	struc
RP_AX	dw	0, 0
RP_BX	dw	0, 0
RP_CX	dw	0, 0
RP_DX	dw	0, 0
RP_SP	dw	0, 0
RP_BP	dw	0, 0
RP_SI	dw	0, 0
RP_DI	dw	0, 0
RP_20	dw	0	; not copied
RP_IP	dw	0
RP_24	dw	0	; not copied
RP_CS	dw	0
RP_DS	dw	0
RP_SS	dw	0
RP_ES	dw	0
RP_2E	dw	0, 0	; not copied (REQUEST_REGISTERS sends them)
REQ_PACKET	ends
; DBG_REGISTERS: the debugged program's registers, in the order SAVE_TO_PACKET stores them from
; a trap (the interrupt frame's IP, CS and flags at 12h..16h).
DBG_REGISTERS	struc
DR_AX	dw	0
DR_BX	dw	0
DR_CX	dw	0
DR_DX	dw	0
DR_BP	dw	0
DR_SI	dw	0
DR_DI	dw	0
DR_DS	dw	0
DR_ES	dw	0
DR_IP	dw	0
DR_CS	dw	0
DR_FLAGS	dw	0
DR_SP	dw	0
DR_SS	dw	0
DBG_REGISTERS	ends
; a breakpoint, in BP_TABLE and in the lists DEBUG_RUN is given (6 bytes)
BRK_ADDR	equ	0	; where (offset, segment)
BRK_BYTE	equ	4	; the byte the INT 3 replaced
BRK_FLAGS	equ	5	; nonzero: in use (REMOVE_BREAKPOINTS); 2 tested by DEBUG_RUN
BRK_SIZE	equ	6
; VECTOR_HOOKS's entries (8 bytes): the vector's address in the IVT, the vector it had, the
; handler in S6BE put there
VH_VECTOR	equ	0
VH_OLD	equ	2
VH_HANDLER	equ	6
; a Borland overlay stub segment: it starts with INT 3Fh (3FCDh as a word); at 10h the
; segment its code is loaded at, 0 while it is not loaded
OVL_STUB_INT	equ	0
OVL_STUB_BUFSEG	equ	10h
; a PSP: the parent's PSP, the SS:SP DOS keeps for the process
PSP_PARENT	equ	16h
PSP_STACK	equ	2Eh
; interrupt vectors, in segment 0
IVT_INT1	equ	1*4
IVT_INT1B	equ	1Bh*4
BIOS_BREAK_FLAG	equ	471h	; 0:471h, the BIOS's Ctrl-Break flag (bit 7)
; DEBUG_RUN's arguments, which REMOVE_BREAKPOINTS reads through DEBUG_RUN's BP
RUN_MODE	equ	6	; how to run: 0 into calls, 1 over calls, 2 run (no walk, only the caller's breakpoints; also forced when CS:IP has no code range)
RUN_BP_ARG	equ	8	; the caller's breakpoint list (far), and
RUN_BP_N	equ	0Ch	; how many
; OPCODE_TABLE's entries (INSTR_LENGTH)
OPCODE_ENTRY	struc
OPC_MASK	dw	0	; the bits of the opcode byte (low) and the ModR/M byte (high) compared,
OPC_VALUE	dw	0	; their value,
OPC_LEN	db	0	; the length, or minus twice the index in LEN_HANDLERS of the routine that works it out,
OPC_KIND	db	0	; and the kind (IK_)
OPCODE_ENTRY	ends
; the kinds of instruction INSTR_LENGTH tells apart (0: any other)
IK_RETURN	equ	1	; RET, RETF, IRET
IK_JUMP	equ	2
IK_BRANCH	equ	3	; a conditional jump, LOOP, JCXZ
IK_CALL	equ	4
IK_INT	equ	5	; INT, DIV, IDIV
IK_DS	equ	6	; a memory operand through DS: no CS: or ES: prefix, not BP-based, not a plain [address] ModR/M operand (MOV AL/AX with a direct address counts); SS: and DS: prefixes are not told apart
IK_ES	equ	7	; a memory operand through ES
IK_STRING	equ	8	; a string instruction that reads DS:SI and ES:DI
IK_INDIRECT	equ	80h	; with IK_JUMP or IK_CALL: through a register or memory
; the kinds of the walker's breakpoints (BRK_FLAGS in BP_TABLE), what each is put on
BK_DS	equ	0	; an IK_DS instruction
BK_ES	equ	1	; an IK_ES instruction
BK_STRING	equ	2	; an IK_STRING instruction
BK_CALL	equ	3	; a call not followed
BK_INT	equ	4	; an IK_INT instruction
BK_RETURN	equ	5	; a return
BK_TARGET	equ	6	; a jump's or call's target in another code range
BK_INDIRECT_CALL	equ	7
BK_INDIRECT_JUMP	equ	8	; (also a jump whose target has no code range)
BK_LOOP	equ	9	; the start of the code walked, jumped back to

S32C	segment byte public 'CODE'
	assume	cs:S32C
; S32C: the server's data (DS while a server function runs, DATA_SEG). Most of it serves the
; debugger functions (1000h, 1001h, DEBUG_DISPATCH); the rest the server functions in M3.
S32C_START	label	byte
ifndef BCX
	db	0	; (BCCX.EXE only: the data starts at an even address)
endif
SERVER_BP	dw	0	; the loader's BP and SP in _FILL_KERNEL_PARAMS, for KERNEL_REQUEST	;@032C1
SERVER_SP	dw	0	; to return to while the task serves a request
SRV_TASK	dw	0	; _FILL_KERNEL_PARAMS: MAIN.C's task,
SRV_FRAME_SIZE	dw	0	; frame_size,
SRV_PSP	dw	0	; C0's _psp
SRV_ENVSEG	dw	0	; and _envseg
SRV_PACKET	REQ_PACKET	<>	; the request being served: the task's registers (REQ_PACKET)
SAVED_STACK	label	byte	; KERNEL_REQUEST: the server routine's stack, kept while the task works
ifdef BCX
	db	3C2h dup (0)
else
	db	3C0h dup (0)
endif
KREQ_PACKET	REQ_PACKET	<>	; the request REQUEST_RANGE, REQUEST_3, REQUEST_REGISTERS make (at frame offset 400h in all three programs: SAVED_STACK sizes it)
ifdef BCX
	db	0Ch dup (0)
else
	db	0Eh dup (0)
endif
SAVED_SP	dw	0	; KERNEL_REQUEST: the server routine's SP,
SAVED_BP	dw	0	; BP,
SAVED_WORDS	dw	0	; the words of stack kept in SAVED_STACK,
KREQ_PTR	dd	0	; and the request (ES:DI) it made
CODE_MAP	db	100h dup (0)	; a bit for each code byte looked at (CODE_MAP_PTR)
BREAKPOINTS	db	100h dup (0)	; the debugger's own breakpoints, BRK_SIZE bytes each (BP_TABLE)
DBG_REGS	DBG_REGISTERS	<>	; the debugged program's registers (DBG_REGISTERS)
DBG_REGS_PTR	dd	DBG_REGS	; their address
RANGE_STEP	dw	0	; set while stepping by the task's code ranges (DEBUG_RUN: 1 less NO_RANGES)
REGS_COPY	DBG_REGISTERS	<>	; a second register block: function 1100h gives the task its address (DI:SI); not used here
DEBUGGEE_PSP	dw	0	; the debugged program's PSP,
OWN_PSP	dw	0	; and the loader's, made current in turn
SAVED_VECTORS	db	400h dup (0)	; the other side's interrupt vectors (SAVE_VECTOR_TABLE swaps them)
TEMP_BP_BYTE	dw	0	; a one-time breakpoint: the byte under it (FFFFh: none),
TEMP_BP_ADDR	dd	0	; its address,
TEMP_BP_ON	dw	0	; and set while one may be placed
RUN_BP_COUNT	dw	0	; DEBUG_RUN's caller's breakpoints: how many,
RUN_BP_LIST	dd	0	; and where
CUR_SEG	dw	0	; the segment of the code being looked at (a breakpoint's segment, an overlay stub's, or CS through CALL_USER_HOOK in STEP_INSTRUCTION); REQUEST_RANGE maps it
DATA_SEG	dw	S32C	; this segment
BIOS_DEPTH	dw	0	; INT 10h, 13h and 21h calls under way (the S6BE hooks count them)
TRAP_MODE	dw	0	; which trap stops the program: 1 INT 1 (a step), 3 INT 3, 0 neither
IN_EXEC	db	0	; set during an INT 21h EXEC (AH=4Bh)
STOP_FLAGS	db	0	; 1 Ctrl-Break seen (INT1B_HOOK), 2 INT9_HOOK saw one (BREAK_KEY), 80h a Ctrl-Break after one was dealt with: no more breakpoints, stop at once; 82h set together (BREAK_STOP, SAVE_TO_PACKET)
RUN_RESULT	dd	0	; what DEBUG_RUN returns in DX:AX
STEP_RANGE	dd	0	; the code range being stepped through: start,
STEP_RANGE_LEN	dw	0	; length,
STEP_RANGE_END	dw	0	; end
	db	6 dup (0)
SKIP_BP_ON	dw	0	; set while a breakpoint of the caller's list at CS:IP is left out for a step,
SKIP_BP_BYTE	dd	0	; and its BRK_BYTE field, where REARM_SKIPPED_BP puts the byte back
ASKED_RANGE	dd	0	; the range request 1 (REQUEST_RANGE) answers: start,
ASKED_RANGE_LEN	dw	0	; length
DBG_BP	dw	0	; DEBUG_RUN's BP, SP and SS, to come back to
DBG_SP	dw	0
DBG_SS	dw	0
STOP_SEG	dw	0	; the segment of the code range being stepped (request 1's, SET_STEP_RANGE; after Ctrl-Break CS through CALL_USER_HOOK); FFFFh: none yet
PARENT_STACK	dd	0	; the SS:SP saved in the program's parent PSP, put in the loader's own PSP before each run
	db	4 dup (0)
STEP_FROM	dd	0	; the CS:IP a step started at (IP FFFFh: none)
RESULT_CX	dw	0	; what DEBUG_RUN returns in CX
HIT_LIST_ENTRY	dw	0	; DEBUG_RUN: the entry of the caller's breakpoint list the program stopped at
DEBUG_FUNCTIONS	dw	offset DEBUG_GO, offset SET_SEG_HOOK	; server functions 1000h and 1001h (DEBUG_DISPATCH)
NO_RANGES	db	0	; nonzero: step by instructions, not by the task's code ranges (never set here)
SEG_HOOK_ON	db	0	; set when the segment hook is to be called,
SEG_HOOK	dd	0	; and the hook (function 1001h sets both)
LOOP_PASSES	db	0	; the times the walk's loop-start breakpoint (BK_LOOP) was reached
SHARED_KIND	db	0	; the kind of a breakpoint a BK_LOOP one took the place of (FFh: none)
CODE_MAP_PTR	dd	0	; the code bit map,
CODE_MAP_BITS	dw	0	; its size in bits
BP_TABLE	dd	0	; the debugger's breakpoint table,
BP_NEXT	dw	0	; its first free entry,
BP_END	dw	0	; its end,
BP_COUNT	dw	0	; and the breakpoints in it
; the code walker's variables (WALK_CODE)
WALK_SP	dw	0	; the stack of code still to walk: it grows down from BP_END towards BP_NEXT
WALK_START	dw	0	; the code walked: its start,
WALK_SEG	dw	0	; its segment (FOLLOW_ALIAS applied),
WALK_CS	dw	0	; the segment as the program sees it,
WALK_END	dw	0	; its end,
WALK_IP	dw	0	; the instruction looked at,
WALK_MODE	dw	0	; and WALK_CODE's AX (never read)
HIT_BP	dw	0	; CHECK_BP_HIT: the BP_TABLE entry the program stopped at,
HIT_KIND	dw	0	; and its kind
MAP_WORD	dw	0	; the code map word of WALK_IP,
MAP_BIT	dw	0	; its bit,
MAP_BITS_LEFT	dw	0	; and the bits left in the word
INSTR_KIND	dw	0	; INSTR_LENGTH's answer: the instruction's kind (IK_),
INSTR_LEN	dw	0	; its length,
INSTR_TARGET	dd	0	; and where it jumps
TARGET_RANGE	dd	0	; the code range a jump's target is in (request 1)
RET_BP_SET	dw	0	; set once a BK_INT breakpoint is placed in a stretch of code
LEFT_RANGE	dw	0	; set once HIT_CALL_OR_INT has run (a BK_CALL or BK_INT hit, a data access below 50h or to A000h..BFFFh, an indirect call with no code range); cleared by INIT_WALK
WALK_HANDLERS	dw	offset WALK_RETURN, offset WALK_JUMP, offset WALK_BRANCH, offset WALK_CALL	; by IK_ kind, from 1
	dw	offset WALK_INT, offset WALK_DS, offset WALK_ES, offset WALK_STRING
; MAP_BITS: for each bit of a code map word, its mask and the bits from it to the end of the word
MAP_BITS	dw	1, 10h, 2, 0Fh, 4, 0Eh, 8, 0Dh
	dw	10h, 0Ch, 20h, 0Bh, 40h, 0Ah, 80h, 9
	dw	100h, 8, 200h, 7, 400h, 6, 800h, 5
	dw	1000h, 4, 2000h, 3, 4000h, 2, 8000h, 1
BP_HANDLERS	dw	offset HIT_DS_ACCESS, offset HIT_ES_ACCESS, offset HIT_STRING_ACCESS, offset HIT_CALL_OR_INT, offset HIT_CALL_OR_INT	; by breakpoint kind (BK_)
	dw	offset HIT_RETURN, offset HIT_TARGET, offset HIT_INDIRECT_CALL, offset HIT_INDIRECT_JUMP, offset HIT_LOOP_START
; OPCODE_TABLE: INSTR_LENGTH's instructions, OPCODE_ENTRY each
OPCODE_TABLE	OPCODE_ENTRY	<0FCh, 88h, -0Ch, 0>
	OPCODE_ENTRY	<0FDh, 8Ch, -0Ch, 0>
	OPCODE_ENTRY	<0FEh, 86h, -0Ch, 0>
	OPCODE_ENTRY	<0FEh, 0C4h, -0Ch, 0>
	OPCODE_ENTRY	<0FEh, 84h, -0Ch, 0>
	OPCODE_ENTRY	<0FCh, 0D0h, -0Ch, 0>
	OPCODE_ENTRY	<0C4h, 0, -0Ch, 0>
	OPCODE_ENTRY	<0FFh, 62h, -0Ch, 0>
	OPCODE_ENTRY	<0F8h, 0D8h, -0Ch, 0>
	OPCODE_ENTRY	<0FFh, 8Dh, -0Ch, 0>
	OPCODE_ENTRY	<38FFh, 30FFh, -0Ch, 0>
	OPCODE_ENTRY	<38FFh, 8Fh, -0Ch, 0>
	OPCODE_ENTRY	<30FEh, 0FEh, -0Ch, 0>
	OPCODE_ENTRY	<30FEh, 20F6h, -0Ch, 0>
	OPCODE_ENTRY	<30FEh, 30F6h, -0Ch, IK_INT>
	OPCODE_ENTRY	<30FEh, 10F6h, -0Ch, 0>
	OPCODE_ENTRY	<30FFh, 10FFh, -0Ch, IK_INDIRECT+IK_CALL>
	OPCODE_ENTRY	<30FFh, 20FFh, -0Ch, IK_INDIRECT+IK_JUMP>
	OPCODE_ENTRY	<0FCh, 80h, -18h, 0>
	OPCODE_ENTRY	<0C6h, 4, -10h, 0>
	OPCODE_ENTRY	<0FEh, 0A8h, -10h, 0>
	OPCODE_ENTRY	<0F8h, 90h, 1, 0>
	OPCODE_ENTRY	<0E7h, 27h, 1, 0>
	OPCODE_ENTRY	<0FFh, 0D7h, 1, 0>
	OPCODE_ENTRY	<0FFh, 0C8h, 4, 0>
	OPCODE_ENTRY	<0FFh, 0C9h, 1, 0>
	OPCODE_ENTRY	<0FCFFh, 34CDh, -1Ch, IK_INT>
	OPCODE_ENTRY	<0FCFFh, 38CDh, -1Ch, IK_INT>
	OPCODE_ENTRY	<0FFFFh, 3CCDh, -24h, IK_INT>
	OPCODE_ENTRY	<0FFFFh, 3DCDh, 2, IK_INT>
	OPCODE_ENTRY	<0FFh, 0CDh, 2, IK_INT>
	OPCODE_ENTRY	<0FFh, 0CCh, 1, 0>
	OPCODE_ENTRY	<0FFh, 0CEh, 1, 0>
	OPCODE_ENTRY	<0FFh, 9Bh, 1, 0>
	OPCODE_ENTRY	<0FFh, 0EBh, -2, IK_JUMP>
	OPCODE_ENTRY	<0F0h, 70h, -2, IK_BRANCH>
	OPCODE_ENTRY	<0FCh, 0E0h, -2, IK_BRANCH>
	OPCODE_ENTRY	<0FFh, 0E9h, -4, IK_JUMP>
	OPCODE_ENTRY	<0FFh, 0E8h, -4, IK_CALL>
	OPCODE_ENTRY	<0FFh, 0EAh, -6, IK_JUMP>
	OPCODE_ENTRY	<0FFh, 9Ah, -6, IK_CALL>
	OPCODE_ENTRY	<0E7h, 26h, 0, 0>
	OPCODE_ENTRY	<0FEh, 0F2h, 0, 0>
	OPCODE_ENTRY	<0F7h, 0C3h, 1, IK_RETURN>
	OPCODE_ENTRY	<0F7h, 0C2h, 3, IK_RETURN>
	OPCODE_ENTRY	<0FFh, 0CFh, 1, IK_RETURN>
	OPCODE_ENTRY	<0FFFEh, 0AD4h, 2, 0>
	OPCODE_ENTRY	<0FEh, 6Ch, -1Eh, 0>
	OPCODE_ENTRY	<0FEh, 6Eh, -20h, 0>
	OPCODE_ENTRY	<0FEh, 0A6h, -22h, 0>
	OPCODE_ENTRY	<0FEh, 0A4h, -22h, 0>
	OPCODE_ENTRY	<0FEh, 0ACh, -20h, 0>
	OPCODE_ENTRY	<0FEh, 0AEh, -1Eh, 0>
	OPCODE_ENTRY	<0FEh, 0AAh, -1Eh, 0>
	OPCODE_ENTRY	<0FFFFh, 60Fh, 2, 0>
	OPCODE_ENTRY	<0C6FFh, 800Fh, 1, 0>
	OPCODE_ENTRY	<0FEh, 60h, 1, 0>
	OPCODE_ENTRY	<0FEh, 0FCh, 1, 0>
	OPCODE_ENTRY	<0FEh, 0F4h, 1, 0>
	OPCODE_ENTRY	<0FEh, 98h, 1, 0>
	OPCODE_ENTRY	<0FCh, 0ECh, 1, 0>
	OPCODE_ENTRY	<0FCh, 0E4h, 2, 0>
	OPCODE_ENTRY	<0FCh, 0F8h, 1, 0>
	OPCODE_ENTRY	<0FCh, 9Ch, 1, 0>
	OPCODE_ENTRY	<0F0h, 50h, 1, 0>
	OPCODE_ENTRY	<0F0h, 40h, 1, 0>
	OPCODE_ENTRY	<0FCh, 0A0h, -26h, 0>
	OPCODE_ENTRY	<0E6h, 6, 1, 0>
	OPCODE_ENTRY	<0FEh, 0C0h, -0Eh, 0>
	OPCODE_ENTRY	<38FEh, 0C6h, -16h, 0>
	OPCODE_ENTRY	<38FEh, 0F6h, -16h, 0>
	OPCODE_ENTRY	<0FDh, 69h, -1Ah, 0>
	OPCODE_ENTRY	<0FFFFh, 0AF0Fh, -1Ch, 0>
	OPCODE_ENTRY	<0FDh, 68h, -12h, 0>
	OPCODE_ENTRY	<0F0h, 0B0h, -14h, 0>
	OPCODE_ENTRY	<0FFh, 0F0h, 0, 0>
	OPCODE_ENTRY	<0F8h, 0D8h, -0Ch, 0>
	OPCODE_ENTRY	<0, 0, 1, 0>
PREFIX_KIND	dw	0	; INSTR_LENGTH: the segment prefix seen: 7 ES, FFFFh CS, 0 none
ENTRY_SP	dw	0	; ENTER_FROM_PACKET: the SP, SS and BP the trap handlers return with
ENTRY_SS	dw	0
ENTRY_BP	dw	0
; the variables of the server functions in M3
PROG_PSP	dw	0	; the program loaded for debugging: its PSP (0: none)
EXEC_BLOCK	label	byte	; the parameter block of DOS EXEC (AX=4B01h): the environment,
EXEC_ENV	dw	0
EXEC_TAIL	dd	0	; the command tail,
EXEC_FCB1	dd	0	; the two FCBs,
EXEC_FCB2	dd	0
PROG_STACK	dd	0	; and what DOS answers: the program's SS:SP
PROG_START	dd	0	; and CS:IP
LOADER_SP	dw	0	; the loader's SP and SS while the program loads or runs
LOADER_SS	dw	0
PSP_STACK_SAVE	dd	0	; the loader's PSP_STACK, kept over the program's run (SAVE_PSP_STACK)
SERVER_FUNCTIONS	dw	offset SRV_DEBUG_INIT, offset SRV_LOAD, offset SRV_ATTACH, offset SRV_RUN	; server functions 1100h..1106h (SERVER_DISPATCH)
	dw	offset SRV_TERMINATE, offset SRV_BP_HOOK, offset SRV_FAR_CALL
PROG_PATH	db	180h dup (0)	; the program's path (function 1101h); below EXEC_STACK_TOP, the stack of the EXEC
EXEC_STACK_TOP	label	word
REGS_TARGET	dd	0	; where in the task SEND_REG_PACKET writes DBG_REGS (offset, frame)
PROG_STATE	dw	0	; 2 once the program is attached, 3 once it has been ended
PREV_PSP	dw	0	; LOAD_FOR_DEBUG: the PSP current before the load
DEBUG_INFO	dd	0	; 8 bytes function 1100h reads from the task: a far pointer not used here,
DEBUG_INFO_REGS	dd	0	; and the REGS_TARGET it gives
S32C	ends

S5AD	segment para public 'CODE'
	assume	cs:S5AD

; DEBUG_DISPATCH: server functions 1000h..1001h (BX = the function less 1000h), through
; DEBUG_FUNCTIONS.
DEBUG_DISPATCH:	shl	bx, 1	;@05AD0
	call	word ptr ds:DEBUG_FUNCTIONS[bx]	;@05AD2
	retf	;@05AD6

; SEND_REG_PACKET: DBG_REGS written to the task at REGS_TARGET (kernel request 15h).
SEND_REG_PACKET:	mov	ax, S32C	;@05AD7
	push	ax	;@05ADA
	mov	ax, offset DBG_REGS	;@05ADB
	push	ax	;@05ADE
	mov	ax, size DBG_REGISTERS	;@05ADF
	push	ax	;@05AE2
	xor	ax, ax	;@05AE3
	push	ax	;@05AE5
	push	word ptr ds:REGS_TARGET	;@05AE6
	push	word ptr ds:REGS_TARGET+2	;@05AEA
	push	word ptr ds:SRV_TASK	;@05AEE
	call	far ptr _KERNEL_CALL_15	;@05AF2
	add	sp, 0Eh	;@05AF7
	retf	;@05AFA

; DEBUG_GO: function 1000h: the task's breakpoint list (ES:DI, CX of them) copied into
; S6F2_START, and DEBUG_RUN with it, AX its mode; its answer goes back in AX, CX, DX (BX 0),
; and the registers to the task (SEND_REG_PACKET).
DEBUG_GO:	mov	si, offset SRV_PACKET	;@05AFB
	push	ds	;@05AFE
	pop	es	;@05AFF
	mov	di, offset KREQ_PACKET	;@05B00
	mov	cx, (size REQ_PACKET)/2	;@05B03
	rep movsw	;@05B06
	mov	si, offset SRV_PACKET	;@05B08
	mov	ax, seg S6F2_START	;@05B0B
	push	ax	;@05B0E
	mov	ax, offset S6F2_START	;@05B0F
	push	ax	;@05B12
	mov	ax, BRK_SIZE	;@05B13
	mul	word ptr [si].RP_CX	;@05B16
	push	ax	;@05B19
	xor	ax, ax	;@05B1A
	push	ax	;@05B1C
	push	word ptr [si].RP_DI	;@05B1D
	push	word ptr [si].RP_ES	;@05B20
	push	word ptr ds:SRV_TASK	;@05B23
	call	far ptr _KERNEL_CALL_14	;@05B27
	add	sp, 0Eh	;@05B2C
	mov	si, offset SRV_PACKET	;@05B2F
	push	word ptr [si].RP_CX	;@05B32
	mov	ax, seg S6F2_START	;@05B35
	push	ax	;@05B38
	mov	ax, offset S6F2_START	;@05B39
	push	ax	;@05B3C
	push	word ptr [si].RP_AX	;@05B3D
	push	cs	;@05B3F
	call	DEBUG_RUN	;@05B40
	nop	;@05B43
	mov	word ptr ds:SRV_PACKET.RP_AX, ax	;@05B44
	mov	word ptr ds:SRV_PACKET.RP_BX, 0	;@05B47
	mov	word ptr ds:SRV_PACKET.RP_CX, cx	;@05B4D
	mov	word ptr ds:SRV_PACKET.RP_DX, dx	;@05B51
	push	cs	;@05B55
	call	SEND_REG_PACKET	;@05B56
	ret	;@05B59

; SET_SEG_HOOK: function 1001h: SEG_HOOK = DX:AX, SEG_HOOK_ON = CL.
SET_SEG_HOOK:	mov	ax, word ptr ds:SRV_PACKET.RP_AX	;@05B5A
	mov	word ptr ds:SEG_HOOK, ax	;@05B5D
	mov	ax, word ptr ds:SRV_PACKET.RP_DX	;@05B60
	mov	word ptr ds:SEG_HOOK+2, ax	;@05B63
	mov	ax, word ptr ds:SRV_PACKET.RP_CX	;@05B66
	mov	byte ptr ds:SEG_HOOK_ON, al	;@05B69
	ret	;@05B6C

; DEBUG_RUN: the program run or stepped (RUN_MODE; the caller's breakpoints at RUN_BP_ARG,
; RUN_BP_N of them): stepping by the task's code ranges, the code of the range walked
; (WALK_CODE) and run to one of the walk's breakpoints; returns through GET_RESULT.
DEBUG_RUN:	push	bp	;@05B6D
	mov	bp, sp	;@05B6E
	push	si	;@05B70
	push	di	;@05B71
	cld	;@05B72
	mov	ax, word ptr ds:DATA_SEG	;@05B73
	mov	ds, ax	;@05B76
	mov	es, ax	;@05B78
	mov	word ptr ds:DBG_SS, ss	;@05B7A
	mov	word ptr ds:DBG_SP, sp	;@05B7E
	mov	word ptr ds:DBG_BP, bp	;@05B82
	mov	bx, S32C	;@05B86
	mov	es, bx	;@05B89
	xor	ax, ax	;@05B8B
	inc	ax	;@05B8D
	sub	al, byte ptr es:NO_RANGES	;@05B8E
	mov	word ptr ds:RANGE_STEP, ax	;@05B93
	mov	dx, ax	;@05B96
	or	ax, ax	;@05B98
	je	@@2	;@05B9A
	mov	ax, word ptr ds:STOP_SEG	;@05B9C
	cmp	ax, 0FFFFh	;@05B9F
	jne	@@1	;@05BA2
	mov	ax, word ptr ds:DBG_REGS.DR_CS	;@05BA4
@@1:	push	ax	;@05BA7
	push	word ptr ds:DBG_REGS.DR_IP	;@05BA8
	push	ds	;@05BAC
	mov	ax, offset ASKED_RANGE	;@05BAD
	push	ax	;@05BB0
	push	ds	;@05BB1
	mov	ax, offset ASKED_RANGE_LEN	;@05BB2
	push	ax	;@05BB5
	call	REQUEST_RANGE	;@05BB6
@@2:	mov	word ptr ds:RUN_RESULT, ax	;@05BB9
	mov	word ptr ds:RUN_RESULT+2, dx	;@05BBC
	or	ax, dx	;@05BC0
	jne	@@5	;@05BC2
	call	PLANT_LIST_BPS	;@05BC4
	mov	word ptr [bp+RUN_MODE], 2	;@05BC7
	cmp	word ptr ds:RANGE_STEP, 0	;@05BCC
	je	@@4	;@05BD1
@@3:	call	REQUEST_2	;@05BD3
@@4:	jmp	@@8	;@05BD6
@@5:	call	SET_STEP_RANGE	;@05BD9
	call	PLANT_LIST_BPS	;@05BDC
@@6:	mov	ax, ds	;@05BDF
	mov	es, ax	;@05BE1
	mov	di, offset CODE_MAP	;@05BE3
	mov	cx, 100h	;@05BE6
	mov	ax, ds	;@05BE9
	mov	bx, offset BREAKPOINTS	;@05BEB
	mov	dx, 100h	;@05BEE
	call	INIT_WALK	;@05BF1
	cmp	word ptr [bp+RUN_MODE], 2	;@05BF4
	je	@@3	;@05BF8
	mov	ax, word ptr ds:STEP_RANGE	;@05BFA
	add	ax, word ptr ds:STEP_RANGE_LEN	;@05BFD
	mov	word ptr ds:STEP_RANGE_END, ax	;@05C01
	les	bx, dword ptr ds:STEP_RANGE	;@05C04
	mov	dx, word ptr ds:STOP_SEG	;@05C08
	mov	cx, word ptr ds:STEP_RANGE_LEN	;@05C0C
	mov	si, word ptr ds:DBG_REGS.DR_IP	;@05C10
	mov	ax, word ptr [bp+RUN_MODE]	;@05C14
	call	WALK_CODE	;@05C17
	jae	@@7	;@05C1A

; the tables are full (ADD_BREAKPOINT): DX:AX = FFFF0000h
RUN_FAILED	label	near
	call	REMOVE_BREAKPOINTS	;@05C1C
	mov	sp, word ptr ds:DBG_SP	;@05C1F
	mov	bp, word ptr ds:DBG_BP	;@05C23
	xor	ax, ax	;@05C27
	mov	dx, 0FFFFh	;@05C29
	jmp	RETURN_RESULT	;@05C2C
@@7:	mov	di, word ptr ds:STEP_RANGE_END	;@05C2F
	mov	es, word ptr ds:STOP_SEG	;@05C33
	mov	al, BK_TARGET	;@05C37
	nop	;@05C39
	call	ADD_BREAKPOINT	;@05C3A
@@8:	cmp	word ptr ds:SKIP_BP_ON, 0	;@05C3D
	je	@@9	;@05C42
	les	di, dword ptr ds:STEP_RANGE	;@05C44
	cmp	byte ptr es:[di], 0CCh	;@05C48
	je	@@9	;@05C4C
	call	STEP_ONE	;@05C4E
	call	REARM_SKIPPED_BP	;@05C51
@@9:	mov	word ptr ds:BIOS_DEPTH, 0	;@05C54
	mov	byte ptr ds:STOP_FLAGS, 0	;@05C5A
	mov	byte ptr ds:IN_EXEC, 0	;@05C5F
	mov	ax, word ptr ds:DBG_REGS.DR_IP	;@05C64
	mov	word ptr ds:STEP_FROM, ax	;@05C67
	mov	ax, word ptr ds:DBG_REGS.DR_CS	;@05C6A
	mov	word ptr ds:STEP_FROM+2, ax	;@05C6D
@@10:	mov	word ptr ds:RESULT_CX, 0	;@05C70
	call	SWITCH_TO_PROGRAM	;@05C76
	push	cs	;@05C79
	call	ENTER_FROM_PACKET	;@05C7A
	nop	;@05C7D
	call	SWITCH_TO_LOADER	;@05C7E
	mov	ax, word ptr ds:DBG_REGS.DR_IP	;@05C81
	mov	dx, word ptr ds:DBG_REGS.DR_CS	;@05C84
	mov	cx, word ptr [bp+RUN_BP_N]	;@05C88
	jcxz	@@13	;@05C8B
	les	di, dword ptr [bp+RUN_BP_ARG]	;@05C8D
@@11:	cmp	byte ptr es:[di+BRK_FLAGS], 0	;@05C90
	je	@@12	;@05C95
	cmp	ax, word ptr es:[di]	;@05C97
	jne	@@12	;@05C9A
	push	es	;@05C9C
	mov	es, word ptr es:[di+BRK_ADDR+2]	;@05C9D
	mov	word ptr ds:CUR_SEG, es	;@05CA1
	call	FOLLOW_ALIAS	;@05CA5
	mov	bx, es	;@05CA8
	pop	es	;@05CAA
	jb	@@12	;@05CAB
	cmp	dx, bx	;@05CAD
	jne	@@12	;@05CAF
	jmp	@@18	;@05CB1
@@12:	add	di, 6	;@05CB4
	loop	@@11	;@05CB7
@@13:	call	CHECK_BP_HIT	;@05CB9
	jae	@@17	;@05CBC
	mov	cx, 1	;@05CBE
	mov	ax, word ptr ds:DBG_REGS.DR_IP	;@05CC1
	cmp	ax, word ptr ds:STEP_FROM	;@05CC4
	jne	@@14	;@05CC8
	mov	ax, word ptr ds:DBG_REGS.DR_CS	;@05CCA
	cmp	ax, word ptr ds:STEP_FROM+2	;@05CCD
	jne	@@14	;@05CD1
	mov	word ptr ds:STEP_FROM, 0FFFFh	;@05CD3
	inc	word ptr ds:DBG_REGS.DR_IP	;@05CD9
	dec	cx	;@05CDD
	cmp	word ptr [bp+RUN_MODE], 2	;@05CDE
	je	@@16	;@05CE2
@@14:	mov	word ptr ds:STEP_FROM, 0FFFFh	;@05CE4
	cmp	word ptr ds:RANGE_STEP, 0	;@05CEA
	je	@@15	;@05CEF
	push	cx	;@05CF1
	push	word ptr ds:DBG_REGS.DR_CS	;@05CF2
	push	word ptr ds:DBG_REGS.DR_IP	;@05CF6
	push	ds	;@05CFA
	mov	ax, offset ASKED_RANGE	;@05CFB
	push	ax	;@05CFE
	push	ds	;@05CFF
	mov	ax, offset ASKED_RANGE_LEN	;@05D00
	push	ax	;@05D03
	call	REQUEST_RANGE	;@05D04
	pop	cx	;@05D07
	mov	bx, ax	;@05D08
	or	bx, dx	;@05D0A
	je	@@15	;@05D0C
	push	cx	;@05D0E
	mov	word ptr ds:RUN_RESULT, ax	;@05D0F
	mov	word ptr ds:RUN_RESULT+2, dx	;@05D12
	call	SET_STEP_RANGE	;@05D16
	pop	cx	;@05D19
	mov	ax, word ptr ds:STEP_RANGE	;@05D1A
	cmp	ax, word ptr ds:DBG_REGS.DR_IP	;@05D1D
	jne	@@15	;@05D21
	mov	ax, word ptr ds:STEP_RANGE+2	;@05D23
	cmp	ax, word ptr ds:DBG_REGS.DR_CS	;@05D26
	jne	@@15	;@05D2A
	jmp	@@23	;@05D2C
@@15:	add	word ptr ds:DBG_REGS.DR_IP, cx	;@05D2F
@@16:	jmp	@@9	;@05D33
@@17:	je	@@16	;@05D36
	jmp	@@20	;@05D38
@@18:	mov	word ptr ds:HIT_LIST_ENTRY, di	;@05D3B
	xor	ax, ax	;@05D3F
	test	byte ptr es:[di+BRK_FLAGS], 2	;@05D41
	jne	@@19	;@05D46
	mov	ax, word ptr [bp+RUN_BP_N]	;@05D48
	sub	ax, cx	;@05D4B
	inc	ax	;@05D4D
@@19:	mov	word ptr ds:RESULT_CX, ax	;@05D4E
	push	word ptr ds:CUR_SEG	;@05D51
	push	word ptr ds:DBG_REGS.DR_IP	;@05D55
	push	ds	;@05D59
	mov	ax, offset ASKED_RANGE	;@05D5A
	push	ax	;@05D5D
	push	ds	;@05D5E
	mov	ax, offset ASKED_RANGE_LEN	;@05D5F
	push	ax	;@05D62
	call	REQUEST_RANGE	;@05D63
	mov	word ptr ds:RUN_RESULT, ax	;@05D66
	mov	word ptr ds:RUN_RESULT+2, dx	;@05D69
	cmp	word ptr ds:RESULT_CX, 0	;@05D6D
	je	@@21	;@05D72
	mov	dx, word ptr ds:CUR_SEG	;@05D74
	mov	ax, word ptr ds:DBG_REGS.DR_IP	;@05D78
	call	REQUEST_BP_STOP	;@05D7B
	cld	;@05D7E
	and	ax, ax	;@05D7F
	jne	@@21	;@05D81
	mov	di, word ptr ds:HIT_LIST_ENTRY	;@05D83
	mov	es, word ptr [bp+RUN_BP_ARG+2]	;@05D87
	push	word ptr es:[di+BRK_BYTE]	;@05D8A
	les	di, dword ptr es:[di]	;@05D8E
	call	FOLLOW_ALIAS	;@05D91
	pop	ax	;@05D94
	mov	byte ptr es:[di], al	;@05D95
	call	STEP_ONE	;@05D98
	mov	di, word ptr ds:HIT_LIST_ENTRY	;@05D9B
	mov	es, word ptr [bp+RUN_BP_ARG+2]	;@05D9F
	les	di, dword ptr es:[di]	;@05DA2
	call	FOLLOW_ALIAS	;@05DA5
	mov	byte ptr es:[di], 0CCh	;@05DA8
	jmp	@@10	;@05DAC
@@20:	mov	word ptr ds:RUN_RESULT, ax	;@05DAF
	mov	word ptr ds:RUN_RESULT+2, dx	;@05DB2
@@21:	call	SET_STEP_RANGE	;@05DB6
	mov	ax, word ptr ds:STEP_RANGE	;@05DB9
	cmp	ax, word ptr ds:DBG_REGS.DR_IP	;@05DBC
	jne	@@22	;@05DC0
	mov	ax, word ptr ds:STEP_RANGE+2	;@05DC2
	cmp	ax, word ptr ds:DBG_REGS.DR_CS	;@05DC5
	je	@@23	;@05DC9
@@22:	jmp	@@6	;@05DCB
@@23:	call	REMOVE_BREAKPOINTS	;@05DCE
	call	RESTORE_BREAKPOINTS	;@05DD1

; GET_RESULT, RETURN_RESULT: the call's result (DX:AX, CX) returned.
GET_RESULT:	mov	ax, word ptr ds:RUN_RESULT	;@05DD4
	mov	dx, word ptr ds:RUN_RESULT+2	;@05DD7
RETURN_RESULT:	mov	cx, word ptr ds:RESULT_CX	;@05DDB
	pop	di	;@05DDF
	pop	si	;@05DE0
	pop	bp	;@05DE1
	retf	8	;@05DE2

; REARM_SKIPPED_BP: the caller's breakpoint left out for the first step (SKIP_BP_ON) planted
; again at STEP_RANGE's start, the byte it covers into the list entry (SKIP_BP_BYTE).
REARM_SKIPPED_BP:	les	di, dword ptr ds:STEP_RANGE	;@05DE5
	mov	al, byte ptr es:[di]	;@05DE9
	mov	byte ptr es:[di], 0CCh	;@05DEC
	les	di, dword ptr ds:SKIP_BP_BYTE	;@05DF0
	stosb	;@05DF4
	mov	word ptr ds:SKIP_BP_ON, 0	;@05DF5
	ret	;@05DFB

; INIT_WALK: the breakpoint table (AX:BX, DX bytes) emptied and the code map (ES:DI, CX bytes)
; cleared.
INIT_WALK:	mov	word ptr ds:BP_TABLE+2, ax	;@05DFC
	mov	word ptr ds:BP_TABLE, bx	;@05DFF
	mov	word ptr ds:BP_NEXT, bx	;@05E03
	mov	word ptr ds:BP_COUNT, 0	;@05E07
	add	bx, dx	;@05E0D
	mov	word ptr ds:BP_END, bx	;@05E0F
	mov	word ptr ds:CODE_MAP_PTR, di	;@05E13
	mov	word ptr ds:CODE_MAP_PTR+2, es	;@05E17
	mov	ax, cx	;@05E1B
	shl	ax, 1	;@05E1D
	shl	ax, 1	;@05E1F
	shl	ax, 1	;@05E21
	mov	word ptr ds:CODE_MAP_BITS, ax	;@05E23
	shr	cx, 1	;@05E26
	xor	ax, ax	;@05E28
	rep stosw	;@05E2A
	mov	word ptr ds:LEFT_RANGE, ax	;@05E2C
	mov	byte ptr ds:LOOP_PASSES, al	;@05E2F
	ret	;@05E32

; WALK_CODE: the code at ES:BX, CX bytes (DX the segment the program knows it by), walked from
; SI instruction by instruction, each one marked in the code map (CODE_MAP_PTR): the code
; reached is followed, and a breakpoint (BP_TABLE, kind BK_) put on every way out of it.
; Carry when the tables are full.
WALK_CODE:	cmp	cx, word ptr ds:CODE_MAP_BITS	;@05E33
	jbe	@@1	;@05E37
	jmp	WALK_OVERFLOW	;@05E39
@@1:	mov	word ptr ds:WALK_MODE, ax	;@05E3C
	mov	word ptr ds:WALK_START, bx	;@05E3F
	mov	word ptr ds:WALK_SEG, es	;@05E43
	mov	word ptr ds:WALK_CS, dx	;@05E47
	add	cx, bx	;@05E4B
	mov	word ptr ds:WALK_END, cx	;@05E4D
	mov	word ptr ds:RET_BP_SET, 0	;@05E51
	mov	byte ptr ds:SHARED_KIND, 0FFh	;@05E57

; WALK_FROM: the walk carried on from SI (HIT_INDIRECT_JUMP).
WALK_FROM:	mov	ax, word ptr ds:BP_END	;@05E5C
	mov	word ptr ds:WALK_SP, ax	;@05E5F
@@1:	mov	word ptr ds:WALK_IP, si	;@05E62
	call	MAP_POSITION	;@05E66
	mov	word ptr ds:MAP_WORD, bx	;@05E69
	mov	word ptr ds:MAP_BIT, dx	;@05E6D
	mov	word ptr ds:MAP_BITS_LEFT, cx	;@05E71
@@2:	mov	si, word ptr ds:MAP_WORD	;@05E75
	mov	es, word ptr ds:CODE_MAP_PTR+2	;@05E79
	mov	ax, word ptr ds:MAP_BIT	;@05E7D
	test	word ptr es:[si], ax	;@05E80
	jne	@@6	;@05E83
	mov	di, word ptr ds:WALK_IP	;@05E85
	mov	es, word ptr ds:WALK_SEG	;@05E89
	call	INSTR_LENGTH	;@05E8D
	mov	word ptr ds:INSTR_LEN, cx	;@05E90
	mov	word ptr ds:INSTR_TARGET, di	;@05E94
	mov	word ptr ds:INSTR_TARGET+2, es	;@05E98
	mov	word ptr ds:INSTR_KIND, ax	;@05E9C
	mov	si, word ptr ds:MAP_WORD	;@05E9F
	mov	es, word ptr ds:CODE_MAP_PTR+2	;@05EA3
	mov	ax, word ptr ds:MAP_BIT	;@05EA7
	mov	dx, word ptr ds:MAP_BITS_LEFT	;@05EAA
@@3:	or	word ptr es:[si], ax	;@05EAE
	shl	ax, 1	;@05EB1
	dec	dx	;@05EB3
	jne	@@4	;@05EB4
	mov	ax, 1	;@05EB6
	mov	dx, 10h	;@05EB9
	add	si, 2	;@05EBC
	add	word ptr ds:MAP_WORD, 2	;@05EBF
@@4:	loop	@@3	;@05EC4
	mov	word ptr ds:MAP_BIT, ax	;@05EC6
	mov	word ptr ds:MAP_BITS_LEFT, dx	;@05EC9
	mov	ax, word ptr ds:INSTR_KIND	;@05ECD
	cmp	ax, IK_INT	;@05ED0
	je	@@8	;@05ED3
	mov	word ptr ds:RET_BP_SET, 0	;@05ED5
	and	ax, ax	;@05EDB
	jne	@@8	;@05EDD
@@5:	mov	ax, word ptr ds:INSTR_LEN	;@05EDF
	add	word ptr ds:WALK_IP, ax	;@05EE2
	mov	ax, word ptr ds:WALK_IP	;@05EE6
	cmp	ax, word ptr ds:WALK_END	;@05EE9
	jae	@@6	;@05EED
	jmp	short @@2	;@05EEF
@@6:	mov	si, word ptr ds:WALK_SP	;@05EF1
	cmp	si, word ptr ds:BP_END	;@05EF5
	je	@@7	;@05EF9
	mov	es, word ptr ds:CODE_MAP_PTR+2	;@05EFB
	mov	si, word ptr es:[si]	;@05EFF
	add	word ptr ds:WALK_SP, 2	;@05F02
	mov	word ptr ds:RET_BP_SET, 0	;@05F07
	jmp	@@1	;@05F0D
@@7:	clc	;@05F10
	ret	;@05F11
@@8:	mov	bx, ax	;@05F12
	and	bx, 7Fh	;@05F14
	shl	bx, 1	;@05F17
	jmp	word ptr ds:WALK_HANDLERS[bx-2]	;@05F19

; the walk's handlers by instruction kind (WALK_HANDLERS): a return gets a BK_RETURN breakpoint
WALK_RETURN	label	near
	mov	al, BK_RETURN	;@05F1D
	call	ADD_BP_HERE	;@05F1F
	jmp	short @@5	;@05F22

; a jump: an indirect one gets BK_INDIRECT_JUMP
WALK_JUMP	label	near
	test	ax, IK_INDIRECT	;@05F24
	je	WALK_BRANCH	;@05F27
@@9:	mov	al, BK_INDIRECT_JUMP	;@05F29
	call	ADD_BP_HERE	;@05F2B
	jmp	short @@6	;@05F2E
@@10:	cmp	word ptr ds:INSTR_KIND, IK_BRANCH	;@05F30
	je	@@12	;@05F35
@@11:	mov	si, word ptr ds:INSTR_TARGET	;@05F37
	jmp	@@1	;@05F3B
@@12:	mov	si, word ptr ds:INSTR_TARGET	;@05F3E
	call	MAP_POSITION	;@05F42
	mov	es, word ptr ds:CODE_MAP_PTR+2	;@05F45
	test	word ptr es:[bx], dx	;@05F49
	jne	@@13	;@05F4C
	mov	bx, word ptr ds:MAP_WORD	;@05F4E
	mov	ax, word ptr ds:MAP_BIT	;@05F52
	and	ax, word ptr es:[bx]	;@05F55
	jne	@@11	;@05F58
	sub	word ptr ds:WALK_SP, 2	;@05F5A
	mov	di, word ptr ds:WALK_SP	;@05F5F
	cmp	di, word ptr ds:BP_NEXT	;@05F63
	jb	WALK_OVERFLOW	;@05F67
	mov	ax, word ptr ds:INSTR_TARGET	;@05F69
	stosw	;@05F6C
@@13:	jmp	@@5	;@05F6D

; a walk too big for the code map, or the tables full
WALK_OVERFLOW	label	near
	call	RESTORE_BREAKPOINTS	;@05F70
	stc	;@05F73
	ret	;@05F74

; a direct jump or a conditional one: its target followed when in the code walked (BK_LOOP
; when it is the start), otherwise given a BK_TARGET breakpoint when it has a code range
WALK_BRANCH	label	near
	mov	ax, word ptr ds:INSTR_TARGET+2	;@05F75
	cmp	ax, word ptr ds:WALK_SEG	;@05F78
	jne	@@14	;@05F7C
	mov	ax, word ptr ds:WALK_CS	;@05F7E
	mov	word ptr ds:INSTR_TARGET+2, ax	;@05F81
	mov	ax, word ptr ds:INSTR_TARGET	;@05F84
	cmp	ax, word ptr ds:WALK_START	;@05F87
	jb	@@14	;@05F8B
	je	@@16	;@05F8D
	cmp	ax, word ptr ds:WALK_END	;@05F8F
	jb	@@10	;@05F93
@@14:	push	word ptr ds:INSTR_TARGET+2	;@05F95
	push	word ptr ds:INSTR_TARGET	;@05F99
	push	ds	;@05F9D
	mov	ax, offset TARGET_RANGE	;@05F9E
	push	ax	;@05FA1
	push	ds	;@05FA2
	mov	ax, offset ASKED_RANGE_LEN	;@05FA3
	push	ax	;@05FA6
	call	REQUEST_RANGE	;@05FA7
	or	ax, dx	;@05FAA
	jne	@@15	;@05FAC
	jmp	@@9	;@05FAE
@@15:	mov	al, BK_TARGET	;@05FB1
	les	di, dword ptr ds:INSTR_TARGET	;@05FB3
	call	ADD_BREAKPOINT	;@05FB7
	cmp	word ptr ds:INSTR_KIND, IK_BRANCH	;@05FBA
	je	@@19	;@05FBF
	jmp	@@6	;@05FC1
@@16:	mov	al, BK_LOOP	;@05FC4
	les	di, dword ptr ds:INSTR_TARGET	;@05FC6
	call	ADD_BREAKPOINT	;@05FCA
	mov	byte ptr ds:LOOP_PASSES, 1	;@05FCD
	mov	ax, word ptr ds:DBG_REGS.DR_IP	;@05FD2
	cmp	ax, word ptr ds:STEP_RANGE	;@05FD5
	jne	@@17	;@05FD9
	mov	ax, word ptr ds:DBG_REGS.DR_CS	;@05FDB
	cmp	ax, word ptr ds:STEP_RANGE+2	;@05FDE
	jne	@@17	;@05FE2
	dec	byte ptr ds:LOOP_PASSES	;@05FE4
@@17:	jmp	@@10	;@05FE8

; an interrupt: BK_INT, once
WALK_INT	label	near
	cmp	word ptr ds:RET_BP_SET, 0	;@05FEB
	jne	@@18	;@05FF0
	mov	word ptr ds:RET_BP_SET, 1	;@05FF2
	mov	al, BK_INT	;@05FF8
	call	ADD_BP_HERE	;@05FFA
@@18:	jmp	@@5	;@05FFD

; a call: when stepping over calls (RUN_MODE 1) BK_CALL; an indirect one BK_INDIRECT_CALL; else
; BK_TARGET at the start of its target's code range (through an overlay stub), or BK_CALL
WALK_CALL	label	near
	cmp	word ptr [bp+RUN_MODE], 0	;@06000
	jne	@@24	;@06004
	test	ax, IK_INDIRECT	;@06006
	je	@@20	;@06009
	mov	al, BK_INDIRECT_CALL	;@0600B
	call	ADD_BP_HERE	;@0600D
@@19:	jmp	@@5	;@06010
@@20:	les	di, dword ptr ds:INSTR_TARGET	;@06013
	cmp	word ptr es:[OVL_STUB_INT], 3FCDh	;@06017
	jne	@@22	;@0601E
	mov	ax, word ptr es:[di+1]	;@06020
	cmp	byte ptr es:[di], 0EAh	;@06024
	je	@@21	;@06028
	mov	ax, word ptr es:[di+2]	;@0602A
@@21:	mov	word ptr ds:INSTR_TARGET, ax	;@0602E
@@22:	mov	ax, word ptr ds:INSTR_TARGET+2	;@06031
	cmp	ax, word ptr ds:WALK_SEG	;@06034
	jne	@@23	;@06038
	mov	ax, word ptr ds:WALK_CS	;@0603A
	mov	word ptr ds:INSTR_TARGET+2, ax	;@0603D
@@23:	push	word ptr ds:INSTR_TARGET+2	;@06040
	push	word ptr ds:INSTR_TARGET	;@06044
	push	ds	;@06048
	mov	ax, offset TARGET_RANGE	;@06049
	push	ax	;@0604C
	push	ds	;@0604D
	mov	ax, offset ASKED_RANGE_LEN	;@0604E
	push	ax	;@06051
	call	REQUEST_RANGE	;@06052
	or	ax, dx	;@06055
	je	@@24	;@06057
	mov	al, BK_TARGET	;@06059
	les	di, dword ptr ds:TARGET_RANGE	;@0605B
	call	ADD_BREAKPOINT	;@0605F
	jmp	@@5	;@06062
@@24:	mov	al, BK_CALL	;@06065
	call	ADD_BP_HERE	;@06067
	jmp	@@5	;@0606A

; data accesses: BK_DS, BK_ES, BK_STRING
WALK_DS	label	near
	mov	al, BK_DS	;@0606D
	call	ADD_BP_HERE	;@0606F
	jmp	@@5	;@06072
WALK_ES	label	near
	mov	al, BK_ES	;@06075
	call	ADD_BP_HERE	;@06077
	jmp	@@5	;@0607A
WALK_STRING	label	near
	mov	al, BK_STRING	;@0607D
	call	ADD_BP_HERE	;@0607F
	jmp	@@5	;@06082

; MAP_POSITION: for offset SI of the code walked, its code map word (BX), bit (DX) and the
; bits left in the word (CX).
MAP_POSITION:	sub	si, word ptr ds:WALK_START	;@06085
	mov	bx, si	;@06089
	mov	cl, 4	;@0608B
	shr	bx, cl	;@0608D
	shl	bx, 1	;@0608F
	add	bx, word ptr ds:CODE_MAP_PTR	;@06091
	and	si, 0Fh	;@06095
	shl	si, 1	;@06098
	shl	si, 1	;@0609A
	mov	dx, word ptr ds:MAP_BITS[si]	;@0609C
	mov	cx, word ptr ds:MAP_BITS[si+BRK_ADDR+2]	;@060A0
	ret	;@060A4

; FOLLOW_ALIAS: ES moved to the code of an overlay stub segment (one that starts with INT 3Fh,
; OVL_STUB_INT); carry when the overlay is not loaded.
FOLLOW_ALIAS:	cmp	word ptr es:[OVL_STUB_INT], 3FCDh	;@060A5
	jne	@@1	;@060AC
	cmp	word ptr es:[OVL_STUB_BUFSEG], 0	;@060AE
	je	@@2	;@060B4
	mov	es, word ptr es:[OVL_STUB_BUFSEG]	;@060B6
@@1:	clc	;@060BB
	ret	;@060BC
@@2:	stc	;@060BD
	ret	;@060BE

; ADD_BP_HERE, ADD_BREAKPOINT: a breakpoint of kind AL put on WALK_IP, or on ES:DI, unless
; there is one (FIND_BREAKPOINT); a BK_LOOP one takes over the kind of one there (SHARED_KIND).
; When the table is full, DEBUG_RUN fails.
ADD_BP_HERE:	mov	di, word ptr ds:WALK_IP	;@060BF
	mov	es, word ptr ds:WALK_SEG	;@060C3
ADD_BREAKPOINT:	cmp	al, BK_LOOP	;@060C7
	jne	@@1	;@060C9
	cmp	word ptr ds:SKIP_BP_ON, 0	;@060CB
	je	@@1	;@060D0
	cmp	di, word ptr ds:STEP_RANGE	;@060D2
	jne	@@1	;@060D6
	mov	dx, es	;@060D8
	cmp	dx, word ptr ds:STEP_RANGE+2	;@060DA
	je	@@3	;@060DE
@@1:	call	FIND_BREAKPOINT	;@060E0
	je	@@4	;@060E3
	mov	bx, word ptr ds:BP_NEXT	;@060E5
	lea	dx, [bx+BRK_SIZE]	;@060E9
	cmp	dx, word ptr ds:WALK_SP	;@060EC
	ja	@@7	;@060F0
	push	ds	;@060F2
	mov	ds, word ptr ds:BP_TABLE+2	;@060F3
	mov	word ptr [bx], di	;@060F7
	mov	word ptr [bx+BRK_ADDR+2], es	;@060F9
	mov	byte ptr [bx+BRK_FLAGS], al	;@060FC
	call	FOLLOW_ALIAS	;@060FF
	jb	@@2	;@06102
	mov	al, byte ptr es:[di]	;@06104
	mov	byte ptr [bx+BRK_BYTE], al	;@06107
	mov	byte ptr es:[di], 0CCh	;@0610A
@@2:	pop	ds	;@0610E
	add	word ptr ds:BP_NEXT, BRK_SIZE	;@0610F
	inc	word ptr ds:BP_COUNT	;@06114
@@3:	ret	;@06118
@@4:	cmp	al, BK_LOOP	;@06119
	jne	@@3	;@0611B
	mov	cx, word ptr ds:BP_COUNT	;@0611D
	jcxz	@@3	;@06121
	push	ds	;@06123
	lds	si, dword ptr ds:BP_TABLE	;@06124
	mov	dx, es	;@06128
@@5:	cmp	di, word ptr [si]	;@0612A
	jne	@@6	;@0612C
	cmp	dx, word ptr [si+BRK_ADDR+2]	;@0612E
	jne	@@6	;@06131
	mov	al, byte ptr [si+BRK_FLAGS]	;@06133
	mov	byte ptr [si+BRK_FLAGS], BK_LOOP	;@06136
	pop	ds	;@0613A
	cmp	al, BK_LOOP	;@0613B
	je	@@3	;@0613D
	mov	byte ptr ds:SHARED_KIND, al	;@0613F
	ret	;@06142
@@6:	add	si, 6	;@06143
	loop	@@5	;@06146
	pop	ds	;@06148
	ret	;@06149
@@7:	call	RESTORE_BREAKPOINTS	;@0614A
	call	REMOVE_BREAKPOINTS	;@0614D
	jmp	RUN_FAILED	;@06150

; RESTORE_BREAKPOINTS, CLEAR_BREAKPOINTS: the debugger's INT 3 breakpoints (BP_TABLE)
; put back to their original bytes.
RESTORE_BREAKPOINTS:	mov	cx, word ptr ds:BP_COUNT	;@06153
	jcxz	@@3	;@06157
	push	ds	;@06159
	lds	si, dword ptr ds:BP_TABLE	;@0615A
@@1:	les	di, dword ptr [si+BRK_ADDR]	;@0615E
	call	FOLLOW_ALIAS	;@06160
	jb	@@2	;@06163
	cmp	byte ptr es:[di], 0CCh	;@06165
	jne	@@2	;@06169
	mov	al, byte ptr [si+BRK_BYTE]	;@0616B
	mov	byte ptr es:[di], al	;@0616E
@@2:	add	si, BRK_SIZE	;@06171
	loop	@@1	;@06174
	pop	ds	;@06176
	mov	ax, word ptr ds:BP_TABLE	;@06177
	mov	word ptr ds:BP_NEXT, ax	;@0617A
	mov	word ptr ds:BP_COUNT, 0	;@0617D
@@3:	ret	;@06183

; FIND_BREAKPOINT: ZF set when ES:DI has a breakpoint in BP_TABLE or in the caller's list (that
; entry then gets 2 in BRK_FLAGS).
FIND_BREAKPOINT:	push	es	;@06184
	push	ds	;@06185
	mov	dx, es	;@06186
	mov	cx, word ptr ds:BP_COUNT	;@06188
	jcxz	@@3	;@0618C
	lds	si, dword ptr ds:BP_TABLE	;@0618E
@@1:	cmp	di, word ptr [si]	;@06192
	jne	@@2	;@06194
	cmp	dx, word ptr [si+BRK_ADDR+2]	;@06196
	je	@@7	;@06199
@@2:	add	si, 6	;@0619B
	loop	@@1	;@0619E
@@3:	pop	ds	;@061A0
	push	ds	;@061A1
	mov	cx, word ptr [bp+RUN_BP_N]	;@061A2
	jcxz	@@6	;@061A5
	lds	si, dword ptr [bp+RUN_BP_ARG]	;@061A7
@@4:	cmp	byte ptr [si+BRK_FLAGS], 0	;@061AA
	je	@@5	;@061AE
	cmp	di, word ptr [si]	;@061B0
	jne	@@5	;@061B2
	cmp	dx, word ptr [si+BRK_ADDR+2]	;@061B4
	jne	@@5	;@061B7
	or	byte ptr [si+BRK_FLAGS], 2	;@061B9
	jmp	short @@7	;@061BD
@@5:	add	si, 6	;@061BF
	loop	@@4	;@061C2
@@6:	or	cl, 1	;@061C4
@@7:	pop	ds	;@061C7
	pop	es	;@061C8
	ret	;@061C9

; STEP_PAST_HIT: the instruction under the breakpoint hit (HIT_BP) stepped with its own byte,
; then the INT 3 put back.
STEP_PAST_HIT:	mov	si, word ptr ds:HIT_BP	;@061CA
	mov	es, word ptr ds:BP_TABLE+2	;@061CE
	les	di, dword ptr es:[si]	;@061D2
	call	FOLLOW_ALIAS	;@061D5
	jb	@@1	;@061D8
	cmp	byte ptr es:[di], 0CCh	;@061DA
	jne	@@1	;@061DE
	mov	al, byte ptr [si+BRK_BYTE]	;@061E0
	mov	byte ptr es:[di], al	;@061E3
	mov	word ptr ds:TEMP_BP_ON, 1	;@061E6
	call	STEP_ONE	;@061EC
	mov	word ptr ds:TEMP_BP_ON, 0	;@061EF
	mov	si, word ptr ds:HIT_BP	;@061F5
	mov	es, word ptr ds:BP_TABLE+2	;@061F9
	les	di, dword ptr [si]	;@061FD
	mov	al, byte ptr es:[di]	;@061FF
	mov	byte ptr [si+BRK_BYTE], al	;@06202
	mov	byte ptr es:[di], 0CCh	;@06205
@@1:	ret	;@06209

; CHECK_BP_HIT: carry unless CS:IP has a breakpoint of BP_TABLE; then its byte is put back
; (not for BK_LOOP, BK_INDIRECT_CALL, BK_INDIRECT_JUMP) and its kind's handler run.
CHECK_BP_HIT:	mov	cx, word ptr ds:BP_COUNT	;@0620A
	jcxz	@@3	;@0620E
	mov	di, word ptr ds:BP_TABLE	;@06210
	mov	es, word ptr ds:BP_TABLE+2	;@06214
	mov	ax, word ptr ds:DBG_REGS.DR_IP	;@06218
	mov	dx, word ptr ds:DBG_REGS.DR_CS	;@0621B
@@1:	scasw	;@0621F
	je	@@4	;@06220
@@2:	add	di, 4	;@06222
	loop	@@1	;@06225
@@3:	stc	;@06227
	ret	;@06228
@@4:	push	es	;@06229
	mov	es, word ptr es:[di]	;@0622A
	call	FOLLOW_ALIAS	;@0622D
	mov	bx, es	;@06230
	pop	es	;@06232
	jb	@@2	;@06233
	cmp	dx, bx	;@06235
	jne	@@2	;@06237
	mov	ax, word ptr es:[di]	;@06239
	mov	word ptr ds:CUR_SEG, ax	;@0623C
	sub	di, 2	;@0623F
	mov	word ptr ds:HIT_BP, di	;@06242
	mov	al, byte ptr es:[di+BRK_FLAGS]	;@06246
	cbw	;@0624A
	mov	word ptr ds:HIT_KIND, ax	;@0624B
	mov	bx, ax	;@0624E
	cmp	al, BK_LOOP	;@06250
	je	RUN_BP_HANDLER	;@06252
	cmp	al, BK_INDIRECT_CALL	;@06254
	je	RUN_BP_HANDLER	;@06256
	cmp	al, BK_INDIRECT_JUMP	;@06258
	je	RUN_BP_HANDLER	;@0625A
	push	ds	;@0625C
	push	es	;@0625D
	les	si, dword ptr es:[di]	;@0625E
	call	FOLLOW_ALIAS	;@06261
	push	es	;@06264
	pop	ds	;@06265
	pop	es	;@06266
	jb	@@5	;@06267
	cmp	byte ptr [si], 0CCh	;@06269
	jne	@@5	;@0626C
	mov	al, byte ptr es:[di+BRK_BYTE]	;@0626E
	mov	byte ptr [si], al	;@06272
@@5:	pop	ds	;@06274

; RUN_BP_HANDLER: the handler of breakpoint kind BX (BP_HANDLERS). Each answers ZF set to run on
; (AL=0, or DX:AX=0 after REQUEST_2), or ZF clear with DX:AX request 1's nonzero answer for CS:IP
; (its code range in ASKED_RANGE): stopped if CS:IP is the range's start, else walked again.
RUN_BP_HANDLER:	shl	bx, 1	;@06275
	jmp	word ptr ds:BP_HANDLERS[bx]	;@06277

; the handlers by breakpoint kind (BP_HANDLERS): BK_LOOP, the start reached again
HIT_LOOP_START	label	near
	inc	byte ptr ds:LOOP_PASSES	;@0627B
	mov	al, byte ptr ds:SHARED_KIND	;@0627F
	cmp	al, 0FFh	;@06282
	jne	@@2	;@06284
	cmp	byte ptr ds:LOOP_PASSES, 2	;@06286
	je	@@1	;@0628B
	call	STEP_PAST_HIT	;@0628D
	xor	al, al	;@06290
	ret	;@06292
@@1:	jmp	HIT_TARGET	;@06293
@@2:	cbw	;@06296
	mov	bx, ax	;@06297
	push	word ptr ds:DBG_REGS.DR_IP	;@06299
	call	RUN_BP_HANDLER	;@0629D
	pop	bx	;@062A0
	push	ax	;@062A1
	push	dx	;@062A2
	pushf	;@062A3
	cmp	bx, word ptr ds:DBG_REGS.DR_IP	;@062A4
	jne	@@4	;@062A8
	mov	di, word ptr ds:HIT_BP	;@062AA
	mov	es, word ptr ds:BP_TABLE+2	;@062AE
	push	ds	;@062B2
	lds	si, dword ptr es:[di]	;@062B3
	cmp	byte ptr [si], 0CCh	;@062B6
	je	@@3	;@062B9
	mov	al, byte ptr [si]	;@062BB
	mov	byte ptr [si], 0CCh	;@062BD
	mov	byte ptr es:[di+BRK_BYTE], al	;@062C0
@@3:	pop	ds	;@062C4
	call	STEP_PAST_HIT	;@062C5
	mov	byte ptr ds:SHARED_KIND, 0FFh	;@062C8
@@4:	popf	;@062CD
	pop	dx	;@062CE
	pop	ax	;@062CF
	mov	byte ptr ds:LOOP_PASSES, 1	;@062D0
	ret	;@062D5

; BK_INDIRECT_JUMP: the walk carried on from where it went, when that is in the code walked
HIT_INDIRECT_JUMP	label	near
	call	STEP_PAST_HIT	;@062D6
	mov	si, word ptr ds:DBG_REGS.DR_CS	;@062D9
	cmp	si, word ptr ds:WALK_SEG	;@062DD
	jne	HIT_TARGET	;@062E1
	mov	si, word ptr ds:DBG_REGS.DR_IP	;@062E3
	cmp	si, word ptr ds:WALK_START	;@062E7
	jb	HIT_TARGET	;@062EB
	cmp	si, word ptr ds:WALK_END	;@062ED
	jae	HIT_TARGET	;@062F1
	call	MAP_POSITION	;@062F3
	mov	es, word ptr ds:CODE_MAP_PTR+2	;@062F6
	test	word ptr es:[bx], dx	;@062FA
	jne	@@5	;@062FD
	mov	si, word ptr ds:DBG_REGS.DR_IP	;@062FF
	call	WALK_FROM	;@06303
@@5:	xor	al, al	;@06306
	ret	;@06308

; BK_INDIRECT_CALL, BK_RETURN: stepped; then the code range of where it went asked for (HIT_TARGET)
HIT_INDIRECT_CALL	label	near
	call	STEP_PAST_HIT	;@06309
	jmp	short HIT_TARGET	;@0630C
HIT_RETURN	label	near
	mov	word ptr ds:TEMP_BP_ON, 1	;@0630E
	call	STEP_ONE	;@06314
	mov	word ptr ds:TEMP_BP_ON, 0	;@06317
	cmp	word ptr [bp+RUN_MODE], 1	;@0631D
	jne	HIT_TARGET	;@06321
	mov	word ptr [bp+RUN_MODE], 0	;@06323

; BK_TARGET: the code range of CS:IP asked for (request 1): DX:AX, or 0 after REQUEST_2
HIT_TARGET	label	near
	push	word ptr ds:CUR_SEG	;@06328
	push	word ptr ds:DBG_REGS.DR_IP	;@0632C
	push	ds	;@06330
	mov	ax, offset ASKED_RANGE	;@06331
	push	ax	;@06334
	push	ds	;@06335
	mov	ax, offset ASKED_RANGE_LEN	;@06336
	push	ax	;@06339
	call	REQUEST_RANGE	;@0633A
	cmp	word ptr ds:HIT_KIND, BK_INDIRECT_CALL	;@0633D
	jne	@@6	;@06342
	mov	bx, ax	;@06344
	or	bx, dx	;@06346
	je	HIT_CALL_OR_INT	;@06348
@@6:	push	ax	;@0634A
	push	dx	;@0634B
	call	RESTORE_BREAKPOINTS	;@0634C
	pop	dx	;@0634F
	pop	ax	;@06350
	mov	bx, ax	;@06351
	or	bx, dx	;@06353
	jne	@@7	;@06355
	call	REQUEST_2	;@06357
	xor	ax, ax	;@0635A
	xor	dx, dx	;@0635C
@@7:	ret	;@0635E

; BK_DS, BK_STRING, BK_ES: run on unless the access is below 50h or to A000h..BFFFh
HIT_DS_ACCESS	label	near
	mov	ax, word ptr ds:DBG_REGS.DR_DS	;@0635F
@@8:	push	ax	;@06362
	mov	di, word ptr ds:HIT_BP	;@06363
	push	ds	;@06367
	mov	ds, word ptr ds:BP_TABLE+2	;@06368
	les	si, dword ptr [di]	;@0636C
	call	FOLLOW_ALIAS	;@0636E
	cmp	byte ptr es:[si], 0CCh	;@06371
	jne	@@9	;@06375
	mov	al, byte ptr [di+BRK_BYTE]	;@06377
	mov	byte ptr es:[si], al	;@0637A
@@9:	pop	ds	;@0637D
	pop	ax	;@0637E
	cmp	ax, 50h	;@0637F
	jb	HIT_CALL_OR_INT	;@06382
	cmp	ax, 0A000h	;@06384
	jb	@@10	;@06387
	cmp	ax, 0C000h	;@06389
	jb	HIT_CALL_OR_INT	;@0638C
@@10:	xor	al, al	;@0638E
	ret	;@06390
HIT_STRING_ACCESS	label	near
	mov	ax, word ptr ds:DBG_REGS.DR_DS	;@06391
	cmp	ax, 0A000h	;@06394
	jae	@@8	;@06397
	cmp	ax, 50h	;@06399
	jb	@@8	;@0639C
HIT_ES_ACCESS	label	near
	mov	ax, word ptr ds:DBG_REGS.DR_ES	;@0639E
	jmp	short @@8	;@063A1

; BK_CALL, BK_INT (and a data access outside): the first time, REQUEST_2 and the data
; breakpoints and these taken out
HIT_CALL_OR_INT	label	near
	cmp	word ptr ds:LEFT_RANGE, 0	;@063A3
	jne	@@13	;@063A8
	call	REQUEST_2	;@063AA
	mov	word ptr ds:LEFT_RANGE, 1	;@063AD
	mov	cx, word ptr ds:BP_COUNT	;@063B3
	push	ds	;@063B7
	lds	si, dword ptr ds:BP_TABLE	;@063B8
@@11:	cmp	byte ptr [si+BRK_FLAGS], BK_INT	;@063BC
	ja	@@12	;@063C0
	les	di, dword ptr [si]	;@063C2
	cmp	byte ptr es:[di], 0CCh	;@063C4
	jne	@@12	;@063C8
	mov	al, byte ptr [si+BRK_BYTE]	;@063CA
	mov	byte ptr es:[di], al	;@063CD
@@12:	add	si, 6	;@063D0
	loop	@@11	;@063D3
	pop	ds	;@063D5
@@13:	xor	al, al	;@063D6
	ret	;@063D8
CLEAR_BREAKPOINTS:	mov	cx, word ptr ds:BP_COUNT	;@063D9
	jcxz	@@3	;@063DD
	push	ds	;@063DF
	lds	si, dword ptr ds:BP_TABLE	;@063E0
@@1:	les	di, dword ptr [si+BRK_ADDR]	;@063E4
	cmp	byte ptr es:[di], 0CCh	;@063E6
	jne	@@2	;@063EA
	mov	al, byte ptr [si+BRK_BYTE]	;@063EC
	mov	byte ptr es:[di], al	;@063EF
@@2:	add	si, BRK_SIZE	;@063F2
	loop	@@1	;@063F5
	pop	ds	;@063F7
@@3:	ret	;@063F8

; RETURN_TO_DEBUGGER: the debugger's stack and data restored and control given back.
RETURN_TO_DEBUGGER:	push	bp	;@063F9
	mov	bp, sp	;@063FA
	push	si	;@063FC
	push	di	;@063FD
	mov	dx, word ptr [bp+6]	;@063FE
	cli	;@06401
	mov	ss, word ptr ds:DBG_SS	;@06402
	mov	sp, word ptr ds:DBG_SP	;@06406
	sti	;@0640A
	mov	bp, word ptr ds:DBG_BP	;@0640B
	mov	ds, word ptr ds:DATA_SEG	;@0640F
	push	dx	;@06413
	call	CHECK_DEBUG_VECTORS	;@06414
	call	SAVE_VECTOR_TABLE	;@06417
	call	REMOVE_BREAKPOINTS	;@0641A
	call	RESTORE_BREAKPOINTS	;@0641D
	xor	ax, ax	;@06420
	pop	dx	;@06422
	xor	dh, dh	;@06423
	cmp	byte ptr ds:STOP_FLAGS, 0	;@06425
	je	@@1	;@0642A
	mov	dx, ax	;@0642C
	dec	ax	;@0642E
@@1:	jmp	RETURN_RESULT	;@0642F

; SET_STEP_RANGE: STEP_RANGE and STOP_SEG from the range request 1 answered (ASKED_RANGE).
SET_STEP_RANGE:	les	ax, dword ptr ds:ASKED_RANGE	;@06432
	mov	word ptr ds:STEP_RANGE, ax	;@06436
	mov	word ptr ds:STEP_RANGE+2, es	;@06439
	mov	word ptr ds:STOP_SEG, es	;@0643D
	call	FOLLOW_ALIAS	;@06441
	jb	@@1	;@06444
	mov	word ptr ds:STEP_RANGE+2, es	;@06446
@@1:	mov	ax, word ptr ds:ASKED_RANGE_LEN	;@0644A
	mov	word ptr ds:STEP_RANGE_LEN, ax	;@0644D
	ret	;@06450
LIST_BP_ADDR	dd	0	; PLANT_LIST_BPS: the breakpoint being planted	;@06451

; PLANT_LIST_BPS: the caller's breakpoints (DEBUG_RUN's list) planted, BRK_FLAGS 1 for each
; one placed; one at CS:IP is left out: in the caller's RUN_MODE 2 it is put back after the
; first step (SKIP_BP_ON, SKIP_BP_BYTE), otherwise it is not placed at all (BRK_FLAGS 0).
PLANT_LIST_BPS:	mov	word ptr ds:SKIP_BP_ON, 0	;@06455
	mov	cx, word ptr [bp+RUN_BP_N]	;@0645B
	mov	word ptr ds:RUN_BP_COUNT, cx	;@0645E
	jcxz	@@2	;@06462
	les	bx, dword ptr [bp+RUN_BP_ARG]	;@06464
	mov	word ptr ds:RUN_BP_LIST, bx	;@06467
	mov	word ptr ds:RUN_BP_LIST+2, es	;@0646B
@@1:	push	cx	;@0646F
	push	bx	;@06470
	push	es	;@06471
	mov	ax, word ptr es:[bx+BRK_ADDR]	;@06472
	mov	word ptr cs:LIST_BP_ADDR, ax	;@06475
	mov	ax, word ptr es:[bx+BRK_ADDR+2]	;@06479
	mov	word ptr cs:LIST_BP_ADDR+2, ax	;@0647D
	mov	ax, word ptr cs:LIST_BP_ADDR	;@06481
	cmp	ax, word ptr ds:DBG_REGS.DR_IP	;@06485
	jne	@@3	;@06489
	push	es	;@0648B
	mov	es, word ptr cs:LIST_BP_ADDR+2	;@0648C
	call	FOLLOW_ALIAS	;@06491
	mov	ax, es	;@06494
	pop	es	;@06496
	jb	@@3	;@06497
	cmp	ax, word ptr ds:DBG_REGS.DR_CS	;@06499
	jne	@@3	;@0649D
	xor	al, al	;@0649F
	cmp	word ptr [bp+RUN_MODE], 2	;@064A1
	jne	@@6	;@064A5
	cmp	word ptr ds:SKIP_BP_ON, 0	;@064A7
	jne	@@6	;@064AC
	pop	es	;@064AE
	pop	bx	;@064AF
	push	bx	;@064B0
	push	es	;@064B1
	mov	word ptr ds:SKIP_BP_ON, 1	;@064B2
	lea	ax, [bx+BRK_BYTE]	;@064B8
	mov	word ptr ds:SKIP_BP_BYTE, ax	;@064BB
	mov	word ptr ds:SKIP_BP_BYTE+2, es	;@064BE
	les	di, dword ptr cs:LIST_BP_ADDR	;@064C2
	jmp	short @@5	;@064C7
@@2:	jmp	short @@7	;@064C9
@@3:	les	di, dword ptr cs:LIST_BP_ADDR	;@064CB
	push	es	;@064D0
	call	FOLLOW_ALIAS	;@064D1
	jb	@@4	;@064D4
	mov	ah, byte ptr es:[di]	;@064D6
	mov	byte ptr es:[di], 0CCh	;@064D9
@@4:	pop	es	;@064DD
@@5:	mov	al, 1	;@064DE
	mov	dx, es	;@064E0
@@6:	pop	es	;@064E2
	pop	bx	;@064E3
	mov	byte ptr es:[bx+BRK_FLAGS], al	;@064E4
	mov	byte ptr es:[bx+BRK_BYTE], ah	;@064E8
	pop	cx	;@064EC
	add	bx, 6	;@064ED
	dec	cx	;@064F0
	je	@@7	;@064F1
	jmp	@@1	;@064F3
@@7:	ret	;@064F6

; REMOVE_BREAKPOINTS: the breakpoints of the caller's list taken out.
REMOVE_BREAKPOINTS:	mov	cx, word ptr [bp+RUN_BP_N]	;@064F7
	jcxz	@@3	;@064FA
	push	ds	;@064FC
	lds	si, dword ptr [bp+RUN_BP_ARG]	;@064FD
@@1:	cmp	byte ptr [si+BRK_FLAGS], 0	;@06500
	je	@@2	;@06504
	mov	di, word ptr [si+BRK_ADDR]	;@06506
	mov	es, word ptr [si+BRK_ADDR+2]	;@06508
	call	FOLLOW_ALIAS	;@0650B
	cmp	byte ptr es:[di], 0CCh	;@0650E
	jne	@@2	;@06512
	mov	al, byte ptr [si+BRK_BYTE]	;@06514
	mov	byte ptr es:[di], al	;@06517
@@2:	add	si, BRK_SIZE	;@0651A
	loop	@@1	;@0651D
	pop	ds	;@0651F
@@3:	ret	;@06520

; INSTR_LENGTH: the instruction at ES:DI looked up in OPCODE_TABLE: CX its length with its
; prefixes, AX its kind (IK_), ES:DI where a jump or call goes.
INSTR_LENGTH:	xor	dx, dx	;@06521
	mov	word ptr ds:PREFIX_KIND, dx	;@06523
@@1:	mov	bx, word ptr es:[di]	;@06527
	mov	si, offset OPCODE_TABLE	;@0652A
	mov	cx, 78	;@0652D
@@2:	lodsw	;@06530
	and	ax, bx	;@06531
	cmp	ax, word ptr [si]	;@06533
	je	@@3	;@06535
	add	si, size OPCODE_ENTRY-2	;@06537
	loop	@@2	;@0653A
	mov	cx, 1	;@0653C
	xor	ax, ax	;@0653F
	ret	;@06541
@@3:	mov	cl, byte ptr [si+OPC_LEN-OPC_VALUE]	;@06542
	xor	ch, ch	;@06545
	mov	al, byte ptr [si+OPC_KIND-OPC_VALUE]	;@06547
	xor	ah, ah	;@0654A
	and	cl, cl	;@0654C
	jle	@@4	;@0654E
	add	cx, dx	;@06550
LEN_DONE	label	near
	ret	;@06552
@@4:	je	LEN_PREFIX	;@06553
	dec	ch	;@06555
	mov	si, cx	;@06557
	neg	si	;@06559
	add	si, offset LEN_HANDLERS	;@0655B
	jmp	word ptr cs:[si]	;@0655F
LEN_HANDLERS	dw	offset LEN_PREFIX	;@06562
	dw	offset LEN_REL8	;@06564
	dw	offset LEN_REL16	;@06566
	dw	offset LEN_FAR_PTR	;@06568
	dw	offset LEN_DONE	;@0656A
	dw	offset LEN_DONE	;@0656C
	dw	offset LEN_MODRM	;@0656E
	dw	offset LEN_MODRM_IMM8	;@06570
	dw	offset LEN_ACC_IMM	;@06572
	dw	offset LEN_PUSH_IMM	;@06574
	dw	offset LEN_MOV_IMM	;@06576
	dw	offset LEN_MODRM_IMM	;@06578
	dw	offset LEN_GROUP1	;@0657A
	dw	offset LEN_IMUL_IMM	;@0657C
	dw	offset LEN_ESC_INT	;@0657E
	dw	offset LEN_STRING_ES	;@06580
	dw	offset LEN_STRING_DS	;@06582
	dw	offset LEN_STRING_MOVE	;@06584
	dw	offset LEN_ESC_SEG_INT	;@06586
	dw	offset LEN_MOFFS	;@06588

; LEN_HANDLERS' routines (CX = the prefix bytes so far in DX): a prefix (CS: and ES: noted in
; PREFIX_KIND; the third compare tests 26h again, so it never matches)
LEN_PREFIX	label	near
	mov	al, byte ptr es:[di]	;@0658A
	inc	di	;@0658D
	inc	dx	;@0658E
	cmp	al, 26h	;@0658F
	je	@@6	;@06591
	cmp	al, 2Eh	;@06593
	je	@@5	;@06595
	cmp	al, 26h	;@06597
	jne	@@1	;@06599
@@5:	mov	word ptr ds:PREFIX_KIND, 0FFFFh	;@0659B
	jmp	short @@1	;@065A1
@@6:	mov	word ptr ds:PREFIX_KIND, IK_ES	;@065A3
	jmp	@@1	;@065A9
LEN_REL8	label	near
	mov	bx, ax	;@065AC
	mov	al, byte ptr es:[di+1]	;@065AE
	cbw	;@065B2
	xchg	bx, ax	;@065B3
	lea	di, [bx+di+2]	;@065B4
	mov	cx, 2	;@065B7
	add	cx, dx	;@065BA
	ret	;@065BC
LEN_REL16	label	near
	mov	bx, word ptr es:[di+1]	;@065BD
	lea	di, [bx+di+3]	;@065C1
	mov	cx, 3	;@065C4
	add	cx, dx	;@065C7
	ret	;@065C9
LEN_FAR_PTR	label	near
	les	di, dword ptr es:[di+1]	;@065CA
	mov	cx, 5	;@065CE
	add	cx, dx	;@065D1
	ret	;@065D3
LEN_ESC_SEG_INT	label	near
	inc	di	;@065D4
	inc	dx	;@065D5
	mov	bl, byte ptr es:[di+1]	;@065D6
	and	bl, 0F0h	;@065DA
	cmp	bl, 20h	;@065DD
	jne	LEN_ESC_INT	;@065E0
	inc	dx	;@065E2
	add	cx, dx	;@065E3
	ret	;@065E5
LEN_ESC_INT	label	near
	inc	di	;@065E6
	jmp	short LEN_MODRM_IMM8	;@065E7
LEN_IMUL_IMM	label	near
	test	byte ptr es:[di], 2	;@065E9
	jne	LEN_MODRM_IMM8	;@065ED
	inc	dx	;@065EF
	jmp	short LEN_MODRM_IMM8	;@065F0
LEN_GROUP1	label	near
	test	byte ptr es:[di], 2	;@065F2
	jne	LEN_MODRM_IMM8	;@065F6
LEN_MODRM_IMM	label	near
	inc	dx	;@065F8
	test	byte ptr es:[di], 1	;@065F9
	je	LEN_MODRM	;@065FD
LEN_MODRM_IMM8	label	near
	inc	dx	;@065FF

; the instructions with a ModR/M byte: their length, and IK_DS or IK_ES when they reach memory
LEN_MODRM	label	near
	and	ax, ax	;@06600
	jne	@@8	;@06602
	mov	cx, word ptr ds:PREFIX_KIND	;@06604
	and	cx, cx	;@06608
	jl	@@8	;@0660A
	mov	bl, byte ptr es:[di+1]	;@0660C
	cmp	bl, 0C0h	;@06610
	jae	@@8	;@06613
	jcxz	@@7	;@06615
	or	ax, cx	;@06617
	jmp	short @@8	;@06619
@@7:	and	bl, 0C7h	;@0661B
	cmp	bl, 6	;@0661E
	je	@@8	;@06621
	and	bl, 7	;@06623
	cmp	bl, 2	;@06626
	je	@@8	;@06629
	cmp	bl, 3	;@0662B
	je	@@8	;@0662E
	cmp	bl, 6	;@06630
	je	@@8	;@06633
	or	ax, IK_DS	;@06635
@@8:	mov	bl, byte ptr es:[di+1]	;@06638
	and	bl, 0C7h	;@0663C
	mov	cx, 2	;@0663F
	cmp	bl, 0C0h	;@06642
	jae	@@9	;@06645
	mov	cx, 4	;@06647
	cmp	bl, 80h	;@0664A
	jae	@@9	;@0664D
	cmp	bl, 6	;@0664F
	je	@@9	;@06652
	dec	cx	;@06654
	cmp	bl, 40h	;@06655
	jae	@@9	;@06658
	dec	cx	;@0665A
@@9:	add	cx, dx	;@0665B
	ret	;@0665D
LEN_ACC_IMM	label	near
	mov	cx, 2	;@0665E
	test	byte ptr es:[di], 1	;@06661
	je	@@10	;@06665
	inc	cx	;@06667
@@10:	ret	;@06668
LEN_PUSH_IMM	label	near
	mov	cx, 2	;@06669
	test	byte ptr es:[di], 2	;@0666C
	jne	@@11	;@06670
	inc	cx	;@06672
@@11:	ret	;@06673
LEN_MOV_IMM	label	near
	mov	cx, 2	;@06674
	test	byte ptr es:[di], 8	;@06677
	je	@@12	;@0667B
	inc	cx	;@0667D
@@12:	ret	;@0667E

; the string instructions and MOV AL/AX with a direct address
LEN_STRING_ES	label	near
	mov	ax, IK_ES	;@0667F
	mov	cx, dx	;@06682
	inc	cx	;@06684
	ret	;@06685
LEN_STRING_DS	label	near
	mov	cx, 1	;@06686
	jmp	short @@13	;@06689
LEN_MOFFS	label	near
	mov	cx, 3	;@0668B
@@13:	mov	ax, word ptr ds:PREFIX_KIND	;@0668E
	cmp	ax, IK_ES	;@06691
	je	LEN_STRING_ES	;@06694
	inc	ax	;@06696
	je	@@14	;@06697
	mov	ax, IK_DS	;@06699
@@14:	add	cx, dx	;@0669C
	ret	;@0669E
LEN_STRING_MOVE	label	near
	mov	ax, word ptr ds:PREFIX_KIND	;@0669F
	cmp	ax, IK_ES	;@066A2
	je	LEN_STRING_ES	;@066A5
	inc	ax	;@066A7
	je	LEN_STRING_ES	;@066A8
	mov	ax, IK_STRING	;@066AA
	mov	cx, dx	;@066AD
	inc	cx	;@066AF
	ret	;@066B0

; STEP_ONE: one instruction of the program stepped: traced (INT 1), or for INT 34h..3Eh (the
; 8087 emulator's) run to an INT 3 put after it.
STEP_ONE:	les	di, dword ptr ds:DBG_REGS.DR_IP	;@066B1
	cmp	byte ptr es:[di], 0CDh	;@066B5
	je	@@2	;@066B9
@@1:	call	HOOK_INT1	;@066BB
	call	STEP_INSTRUCTION	;@066BE
	call	UNHOOK_INT1	;@066C1
	ret	;@066C4
@@2:	cmp	byte ptr es:[di+1], 34h	;@066C5
	jb	@@1	;@066CA
	cmp	byte ptr es:[di+1], 3Eh	;@066CC
	ja	@@1	;@066D1
	call	INSTR_LENGTH	;@066D3
	les	di, dword ptr ds:DBG_REGS.DR_IP	;@066D6
	add	di, cx	;@066DA
	push	word ptr es:[di]	;@066DC
	push	es	;@066DF
	push	di	;@066E0
	mov	byte ptr es:[di], 0CCh	;@066E1
	call	REQUEST_2	;@066E5
	call	SWITCH_TO_PROGRAM	;@066E8
	push	cs	;@066EB
	call	ENTER_FROM_PACKET	;@066EC
	nop	;@066EF
	call	SWITCH_TO_LOADER	;@066F0
	pop	di	;@066F3
	pop	es	;@066F4
	pop	ax	;@066F5
	mov	byte ptr es:[di], al	;@066F6
	ret	;@066F9

; STEP_INSTRUCTION: one instruction stepped: INT 3 skipped; PUSHF, POPF, IRET and INT nn done here;
; any other traced (TF, TRAP_MODE 1). After a traced instruction, IRET or INT nn: in an overlay
; stub its JMP FAR is followed (CUR_SEG the stub) or its INT 3Fh run, else CUR_SEG = CS through
; CALL_USER_HOOK.
STEP_INSTRUCTION:	les	di, dword ptr ds:DBG_REGS.DR_IP	;@066FA
	mov	al, byte ptr es:[di]	;@066FE
	cmp	al, 0CCh	;@06701
	je	@@2	;@06703
	cmp	al, 0CFh	;@06705
	je	@@3	;@06707
	cmp	al, 9Ch	;@06709
	je	@@4	;@0670B
	cmp	al, 9Dh	;@0670D
	je	@@5	;@0670F
	cmp	al, 0CDh	;@06711
	je	@@1	;@06713
	or	word ptr ds:DBG_REGS.DR_FLAGS, 100h	;@06715
	push	word ptr ds:TRAP_MODE	;@0671B
	mov	word ptr ds:TRAP_MODE, 1	;@0671F
	push	cs	;@06725
	call	ENTER_FROM_PACKET	;@06726
	nop	;@06729
	pop	word ptr ds:TRAP_MODE	;@0672A
	inc	word ptr ds:DBG_REGS.DR_IP	;@0672E
	jmp	@@8	;@06732
@@1:	jmp	short @@6	;@06735
@@2:	inc	word ptr ds:DBG_REGS.DR_IP	;@06737
	ret	;@0673B
@@3:	mov	es, word ptr ds:DBG_REGS.DR_SS	;@0673C
	mov	bx, word ptr ds:DBG_REGS.DR_SP	;@06740
	mov	ax, word ptr es:[bx]	;@06744
	mov	cx, word ptr es:[bx+2]	;@06747
	mov	dx, word ptr es:[bx+4]	;@0674B
	mov	word ptr ds:DBG_REGS.DR_IP, ax	;@0674F
	mov	word ptr ds:DBG_REGS.DR_CS, cx	;@06752
	mov	word ptr ds:DBG_REGS.DR_FLAGS, dx	;@06756
	add	word ptr ds:DBG_REGS.DR_SP, 6	;@0675A
	jmp	short @@8	;@0675F
@@4:	sub	word ptr ds:DBG_REGS.DR_SP, 2	;@06761
	mov	bx, word ptr ds:DBG_REGS.DR_SP	;@06766
	mov	es, word ptr ds:DBG_REGS.DR_SS	;@0676A
	mov	ax, word ptr ds:DBG_REGS.DR_FLAGS	;@0676E
	mov	word ptr es:[bx], ax	;@06771
	inc	word ptr ds:DBG_REGS.DR_IP	;@06774
	ret	;@06778
@@5:	mov	bx, word ptr ds:DBG_REGS.DR_SP	;@06779
	mov	es, word ptr ds:DBG_REGS.DR_SS	;@0677D
	mov	ax, word ptr es:[bx]	;@06781
	and	ax, 0FEFFh	;@06784
	mov	word ptr ds:DBG_REGS.DR_FLAGS, ax	;@06787
	add	word ptr ds:DBG_REGS.DR_SP, 2	;@0678A
	inc	word ptr ds:DBG_REGS.DR_IP	;@0678F
	ret	;@06793
@@6:	mov	bl, byte ptr es:[di+1]	;@06794
	xor	bh, bh	;@06798
	shl	bx, 1	;@0679A
	shl	bx, 1	;@0679C
	add	word ptr ds:DBG_REGS.DR_IP, 2	;@0679E
	sub	word ptr ds:DBG_REGS.DR_SP, 6	;@067A3
	mov	di, word ptr ds:DBG_REGS.DR_SP	;@067A8
	mov	es, word ptr ds:DBG_REGS.DR_SS	;@067AC
	mov	ax, word ptr ds:DBG_REGS.DR_IP	;@067B0
	stosw	;@067B3
	mov	ax, word ptr ds:DBG_REGS.DR_CS	;@067B4
	stosw	;@067B7
	mov	ax, word ptr ds:DBG_REGS.DR_FLAGS	;@067B8
	stosw	;@067BB
	push	ds	;@067BC
	add	bx, offset SAVED_VECTORS	;@067BD
	test	byte ptr ds:STOP_FLAGS, 80h	;@067C1
	je	@@7	;@067C6
	xor	ax, ax	;@067C8
	mov	ds, ax	;@067CA
	sub	bx, offset SAVED_VECTORS	;@067CC
@@7:	mov	ax, word ptr [bx]	;@067D0
	mov	dx, word ptr [bx+2]	;@067D2
	pop	ds	;@067D5
	mov	word ptr ds:DBG_REGS.DR_IP, ax	;@067D6
	mov	word ptr ds:DBG_REGS.DR_CS, dx	;@067D9
@@8:	les	di, dword ptr ds:DBG_REGS.DR_IP	;@067DD
	cmp	word ptr es:[OVL_STUB_INT], 3FCDh	;@067E1
	je	@@9	;@067E8
	mov	ax, es	;@067EA
	call	CALL_USER_HOOK	;@067EC
	mov	word ptr ds:CUR_SEG, ax	;@067EF
	ret	;@067F2
@@9:	test	byte ptr ds:STOP_FLAGS, 80h	;@067F3
	jne	@@11	;@067F8
	cmp	word ptr es:[di], 3FCDh	;@067FA
	je	@@10	;@067FF
	cmp	byte ptr es:[di], 0EAh	;@06801
	jne	@@11	;@06805
	mov	word ptr ds:CUR_SEG, es	;@06807
	les	ax, dword ptr es:[di+1]	;@0680B
	mov	word ptr ds:DBG_REGS.DR_IP, ax	;@0680F
	mov	word ptr ds:DBG_REGS.DR_CS, es	;@06812
	ret	;@06816
@@10:	call	UNHOOK_INT1	;@06817
	call	SWITCH_TO_PROGRAM	;@0681A
	push	cs	;@0681D
	call	ENTER_FROM_PACKET	;@0681E
	nop	;@06821
	call	SWITCH_TO_LOADER	;@06822
	call	HOOK_INT1	;@06825
	cmp	word ptr ds:TEMP_BP_BYTE, -1	;@06828
	je	@@11	;@0682D
	les	di, dword ptr ds:TEMP_BP_ADDR	;@0682F
	cmp	byte ptr es:[di], 0CCh	;@06833
	jne	@@11	;@06837
	mov	al, byte ptr ds:TEMP_BP_BYTE	;@06839
	stosb	;@0683C
@@11:	ret	;@0683D
; SWITCH_TO_PROGRAM, SWITCH_TO_LOADER: the program's PSP made current, its vectors and the
; debugger's swapped in, and back (DEBUG_RUN, STEP_ONE)
SWITCH_TO_PROGRAM	label	near
@@12:	mov	ah, 51h	;@0683E
	int	21h	;@06840
	mov	word ptr ds:OWN_PSP, bx	;@06842
	mov	es, bx	;@06846
	mov	ax, word ptr ds:PARENT_STACK	;@06848
	mov	word ptr es:[PSP_STACK], ax	;@0684B
	mov	ax, word ptr ds:PARENT_STACK+2	;@0684F
	mov	word ptr es:[PSP_STACK+2], ax	;@06852
	mov	bx, word ptr ds:DEBUGGEE_PSP	;@06856
	mov	ah, 50h	;@0685A
	int	21h	;@0685C
	cli	;@0685E
	call	SAVE_VECTOR_TABLE	;@0685F
	call	SAVE_DEBUG_VECTORS	;@06862
	mov	word ptr ds:TRAP_MODE, 3	;@06865
	ret	;@0686B
SWITCH_TO_LOADER	label	near
@@13:	call	CHECK_DEBUG_VECTORS	;@0686C
	call	SAVE_VECTOR_TABLE	;@0686F
	mov	word ptr ds:TRAP_MODE, 0	;@06872
	sti	;@06878
	mov	ah, 51h	;@06879
	int	21h	;@0687B
	mov	word ptr ds:DEBUGGEE_PSP, bx	;@0687D
	mov	bx, word ptr ds:OWN_PSP	;@06881
	mov	ah, 50h	;@06885
	int	21h	;@06887
	ret	;@06889

; SAVE_VECTOR_TABLE: the real-mode interrupt vectors swapped with SAVED_VECTORS.
SAVE_VECTOR_TABLE:	mov	dx, ds	;@0688A
	xor	ax, ax	;@0688C
	mov	bx, sp	;@0688E
	sub	sp, 401h	;@06890
	and	sp, -2	;@06894
	mov	ds, ax	;@06897
	mov	si, ax	;@06899
	push	ss	;@0689B
	pop	es	;@0689C
	mov	di, sp	;@0689D
	mov	cx, 200h	;@0689F
	rep movsw	;@068A2
	nop	;@068A4
	mov	ds, dx	;@068A5
	mov	si, offset SAVED_VECTORS	;@068A7
	mov	es, ax	;@068AA
	mov	di, ax	;@068AC
	mov	cx, 200h	;@068AE
	rep movsw	;@068B1
	mov	si, sp	;@068B3
	push	ss	;@068B5
	pop	ds	;@068B6
	mov	di, offset SAVED_VECTORS	;@068B7
	mov	es, dx	;@068BA
	mov	cx, 200h	;@068BC
	rep movsw	;@068BF
	mov	es, dx	;@068C1
	mov	ds, dx	;@068C3
	mov	sp, bx	;@068C5
	ret	;@068C7

; SAVE_DEBUG_VECTORS, CHECK_DEBUG_VECTORS: the five vectors of VECTOR_HOOKS saved and pointed at
; their S6BE handlers, and put back, except one the program has since pointed at or above its PSP.
SAVE_DEBUG_VECTORS:	push	ds	;@068C8
	mov	ax, S6BE	;@068C9
	mov	ds, ax	;@068CC
	xor	ax, ax	;@068CE
	mov	es, ax	;@068D0
	mov	si, offset VECTOR_HOOKS	;@068D2
	mov	cx, 5	;@068D5
@@1:	lodsw	;@068D8
	mov	di, ax	;@068D9
	mov	ax, word ptr es:[di]	;@068DB
	mov	word ptr [si], ax	;@068DE
	mov	ax, word ptr es:[di+2]	;@068E0
	mov	word ptr [si+2], ax	;@068E4
	add	si, 4	;@068E7
	movsw	;@068EA
	mov	ax, S6BE	;@068EB
	stosw	;@068EE
	loop	@@1	;@068EF
	pop	ds	;@068F1
	ret	;@068F2
CHECK_DEBUG_VECTORS:	mov	bx, word ptr ds:DEBUGGEE_PSP	;@068F3
	push	ds	;@068F7
	db	0BAh	; mov dx, S6BE: TASM pads this forward segment reference with a NOP	;@068F8
	dw	S6BE
	mov	ds, dx	;@068FB
	xor	ax, ax	;@068FD
	mov	es, ax	;@068FF
	mov	si, offset VECTOR_HOOKS	;@06901
	mov	cx, 5	;@06904
@@1:	lodsw	;@06907
	mov	di, ax	;@06908
	cmp	dx, word ptr es:[di+2]	;@0690A
	jne	@@3	;@0690E
	mov	ax, word ptr [si+VH_HANDLER-VH_OLD]	;@06910
	cmp	ax, word ptr es:[di]	;@06913
	jne	@@3	;@06916
@@2:	movsw	;@06918
	movsw	;@06919
	inc	si	;@0691A
	inc	si	;@0691B
	loop	@@1	;@0691C
	pop	ds	;@0691E
	ret	;@0691F
@@3:	cmp	word ptr es:[di+2], bx	;@06920
	jb	@@2	;@06924
	mov	ds, dx	;@06926
	add	si, 6	;@06928
	loop	@@1	;@0692B
	pop	ds	;@0692D
	ret	;@0692E

; ENTER_FROM_PACKET, SAVE_TO_PACKET: the registers loaded from DBG_REGS, and saved
; into it. SAVE_TO_PACKET is Ctrl-Break's stop (BREAK_STOP is its only caller): after the save,
; back on DEBUG_RUN's stack, it returns at once after a further Ctrl-Break (80h), else takes the
; breakpoints out and steps the program on to the start of a code range (requests 3 and 1).
ENTER_FROM_PACKET:	cli	;@0692F
	mov	word ptr ds:ENTRY_SP, sp	;@06930
	mov	word ptr ds:ENTRY_SS, ss	;@06934
	mov	word ptr ds:ENTRY_BP, bp	;@06938
	mov	bx, offset DBG_REGS	;@0693C
	mov	ax, word ptr [bx].DR_AX	;@0693F
	mov	cx, word ptr [bx].DR_CX	;@06941
	mov	dx, word ptr [bx].DR_DX	;@06944
	mov	si, word ptr [bx].DR_SI	;@06947
	mov	di, word ptr [bx].DR_DI	;@0694A
	mov	bp, word ptr [bx].DR_BP	;@0694D
	mov	es, word ptr [bx].DR_ES	;@06950
	mov	ss, word ptr [bx].DR_SS	;@06953
	mov	sp, word ptr [bx].DR_SP	;@06956
	push	word ptr [bx].DR_FLAGS	;@06959
	push	word ptr [bx].DR_CS	;@0695C
	push	word ptr [bx].DR_IP	;@0695F
	mov	bx, word ptr [bx].DR_BX	;@06962
	mov	ds, word ptr ds:DBG_REGS.DR_DS	;@06965
	iret	;@06969
SAVE_TO_PACKET:	mov	bx, offset DBG_REGS	;@0696A
	mov	word ptr [bx].DR_AX, ax	;@0696D
	pop	word ptr [bx].DR_BX	;@0696F
	mov	word ptr [bx].DR_CX, cx	;@06972
	mov	word ptr [bx].DR_DX, dx	;@06975
	mov	word ptr [bx].DR_SI, si	;@06978
	mov	word ptr [bx].DR_DI, di	;@0697B
	mov	word ptr [bx].DR_BP, bp	;@0697E
	pop	word ptr [bx].DR_DS	;@06981
	mov	word ptr [bx].DR_ES, es	;@06984
	pop	word ptr [bx].DR_IP	;@06987
	pop	word ptr [bx].DR_CS	;@0698A
	pop	word ptr [bx].DR_FLAGS	;@0698D
	mov	word ptr [bx].DR_SS, ss	;@06990
	mov	word ptr [bx].DR_SP, sp	;@06993
	cli	;@06996
	mov	ss, word ptr ds:DBG_SS	;@06997
	mov	sp, word ptr ds:DBG_SP	;@0699B
	sti	;@0699F
	mov	bp, word ptr ds:DBG_BP	;@069A0
	test	byte ptr ds:STOP_FLAGS, 80h	;@069A4
	jne	@@5	;@069A9
	mov	byte ptr ds:STOP_FLAGS, 82h	;@069AB
	sti	;@069B0
	call	REMOVE_BREAKPOINTS	;@069B1
	call	CLEAR_BREAKPOINTS	;@069B4
	mov	word ptr ds:RUN_RESULT, 1	;@069B7
	mov	word ptr ds:RUN_RESULT+2, 0	;@069BD
@@1:	mov	ax, word ptr ds:DBG_REGS.DR_CS	;@069C3
	call	CALL_USER_HOOK	;@069C6
	mov	word ptr ds:STOP_SEG, ax	;@069C9
	call	REQUEST_3	;@069CC
	or	ax, ax	;@069CF
	jne	@@3	;@069D1
	mov	ax, word ptr ds:DBG_REGS.DR_CS	;@069D3
@@2:	push	ax	;@069D6
	call	@@8	;@069D7
	pop	ax	;@069DA
	jne	@@5	;@069DB
	cmp	ax, word ptr ds:DBG_REGS.DR_CS	;@069DD
	je	@@2	;@069E1
	jmp	@@1	;@069E3
@@3:	push	word ptr ds:STOP_SEG	;@069E5
	push	word ptr ds:DBG_REGS.DR_IP	;@069E9
	push	ds	;@069ED
	mov	ax, offset ASKED_RANGE	;@069EE
	push	ax	;@069F1
	push	ds	;@069F2
	mov	ax, offset ASKED_RANGE_LEN	;@069F3
	push	ax	;@069F6
	call	REQUEST_RANGE	;@069F7
	mov	bx, ax	;@069FA
	or	bx, dx	;@069FC
	jne	@@6	;@069FE
@@4:	mov	ax, word ptr ds:DBG_REGS.DR_CS	;@06A00
	push	ax	;@06A03
	call	@@8	;@06A04
	pop	ax	;@06A07
	jne	@@5	;@06A08
	cmp	ax, word ptr ds:DBG_REGS.DR_CS	;@06A0A
	je	@@3	;@06A0E
	jmp	@@1	;@06A10
@@5:	neg	word ptr ds:RUN_RESULT+2	;@06A12
	mov	byte ptr ds:STOP_FLAGS, 0	;@06A16
	jmp	short @@7	;@06A1B
@@6:	mov	word ptr ds:RUN_RESULT, ax	;@06A1D
	mov	word ptr ds:RUN_RESULT+2, dx	;@06A20
	mov	ax, word ptr ds:ASKED_RANGE	;@06A24
	cmp	ax, word ptr ds:DBG_REGS.DR_IP	;@06A27
	jne	@@4	;@06A2B
	mov	ax, word ptr ds:ASKED_RANGE+2	;@06A2D
	cmp	ax, word ptr ds:DBG_REGS.DR_CS	;@06A30
	jne	@@4	;@06A34
@@7:	mov	ah, 51h	;@06A36
	int	21h	;@06A38
	mov	word ptr ds:DEBUGGEE_PSP, bx	;@06A3A
	mov	bx, word ptr ds:OWN_PSP	;@06A3E
	mov	ah, 50h	;@06A42
	int	21h	;@06A44
	call	CHECK_DEBUG_VECTORS	;@06A46
	call	SAVE_VECTOR_TABLE	;@06A49
	sti	;@06A4C
	neg	word ptr ds:RUN_RESULT	;@06A4D
	jmp	GET_RESULT	;@06A51
@@8:	mov	di, word ptr ds:DBG_REGS.DR_IP	;@06A54
	mov	es, word ptr ds:DBG_REGS.DR_CS	;@06A58
	cmp	word ptr es:[di], 21CDh	;@06A5C
	je	@@11	;@06A61
	cmp	word ptr es:[di], 13CDh	;@06A63
	je	@@11	;@06A68
	cmp	word ptr es:[di], 10CDh	;@06A6A
	je	@@11	;@06A6F
	push	word ptr ds:TRAP_MODE	;@06A71
	mov	word ptr ds:TRAP_MODE, 1	;@06A75
	call	STEP_INSTRUCTION	;@06A7B
	pop	word ptr ds:TRAP_MODE	;@06A7E
; (stepped into INT9_HOOK? It is in S6BE, but CS is compared with this segment, so this
; cannot match INT9_HOOK)
	cmp	word ptr ds:DBG_REGS.DR_IP, offset INT9_HOOK	;@06A82
	je	@@10	;@06A88
@@9:	test	byte ptr ds:STOP_FLAGS, 1	;@06A8A
	ret	;@06A8F
@@10:	mov	bx, cs	;@06A90
	cmp	bx, word ptr ds:DBG_REGS.DR_CS	;@06A92
	jne	@@9	;@06A96
	push	word ptr ds:TRAP_MODE	;@06A98
	mov	word ptr ds:TRAP_MODE, 1	;@06A9C
	push	cs	;@06AA2
	call	ENTER_FROM_PACKET	;@06AA3
	pop	word ptr ds:TRAP_MODE	;@06AA6
	jmp	@@9	;@06AAA
@@11:	mov	word ptr ds:BIOS_DEPTH, 1	;@06AAC
	inc	di	;@06AB2
	inc	di	;@06AB3
	mov	al, byte ptr es:[di]	;@06AB4
	mov	byte ptr es:[di], 0CCh	;@06AB7
	push	ax	;@06ABB
@@12:	push	es	;@06ABC
	push	di	;@06ABD
	push	word ptr ds:TRAP_MODE	;@06ABE
	mov	word ptr ds:TRAP_MODE, 3	;@06AC2
	push	cs	;@06AC8
	call	ENTER_FROM_PACKET	;@06AC9
	pop	word ptr ds:TRAP_MODE	;@06ACC
	pop	di	;@06AD0
	pop	es	;@06AD1
	mov	dx, es	;@06AD2
	cmp	dx, word ptr ds:DBG_REGS.DR_CS	;@06AD4
	jne	@@12	;@06AD8
	cmp	di, word ptr ds:DBG_REGS.DR_IP	;@06ADA
	jne	@@12	;@06ADE
	pop	ax	;@06AE0
	mov	byte ptr es:[di], al	;@06AE1
	mov	word ptr ds:BIOS_DEPTH, 0	;@06AE4
	test	byte ptr ds:STOP_FLAGS, 1	;@06AEA
	ret	;@06AEF

; HOOK_INT1, UNHOOK_INT1: the single-step vector taken over, and given back.
HOOK_INT1:	mov	si, IVT_INT1	;@06AF0
	mov	di, offset VECTOR_HOOKS+VH_OLD	;@06AF3
	mov	ax, offset INT1_HOOK	;@06AF6
	push	ds	;@06AF9
	xor	bx, bx	;@06AFA
	mov	ds, bx	;@06AFC
	db	0BAh	; mov dx, S6BE: TASM pads this forward segment reference with a NOP	;@06AFE
	dw	S6BE
	mov	es, dx	;@06B01
	movsw	;@06B03
	movsw	;@06B04
	pop	ds	;@06B05
	mov	es, bx	;@06B06
	lea	di, [si-4]	;@06B08
	cli	;@06B0B
	stosw	;@06B0C
	mov	ax, S6BE	;@06B0D
	stosw	;@06B10
	sti	;@06B11
	push	ds	;@06B12
	pop	es	;@06B13
	ret	;@06B14
UNHOOK_INT1:	mov	di, IVT_INT1	;@06B15
	mov	si, offset VECTOR_HOOKS+VH_OLD	;@06B18
	mov	ax, offset INT1_HOOK	;@06B1B
	push	ds	;@06B1E
	xor	bx, bx	;@06B1F
	mov	es, bx	;@06B21
	cmp	ax, word ptr es:[di]	;@06B23
	jne	@@1	;@06B26
	mov	ax, S6BE	;@06B28
	mov	ds, ax	;@06B2B
	cli	;@06B2D
	movsw	;@06B2E
	movsw	;@06B2F
	sti	;@06B30
@@1:	pop	ds	;@06B31
	push	ds	;@06B32
	pop	es	;@06B33
	ret	;@06B34

; REQUEST_RANGE, REQUEST_3: requests 1 and 3 made of the task in KREQ_PACKET (KERNEL_REQUEST);
; request 1 answers with the code range of an address (ASKED_RANGE).
REQUEST_RANGE:	push	bp	;@06B35
	mov	bp, sp	;@06B36
	push	ds	;@06B38
	pop	es	;@06B39
	mov	di, offset KREQ_PACKET	;@06B3A
	mov	ax, word ptr [bp+0Ch]	;@06B3D
	mov	word ptr [di].RP_AX, ax	;@06B40
	mov	ax, word ptr [bp+0Eh]	;@06B42
	call	CALL_USER_HOOK	;@06B45
	mov	word ptr [di].RP_DX, ax	;@06B48
	mov	word ptr [di].RP_BX, 1	;@06B4B
	call	far ptr KERNEL_REQUEST	;@06B50
	les	bx, dword ptr [bp+4]	;@06B55
	mov	ax, word ptr [di].RP_CX	;@06B58
	mov	word ptr es:[bx], ax	;@06B5B
	les	bx, dword ptr [bp+8]	;@06B5E
	mov	ax, word ptr [di].RP_SI	;@06B61
	mov	word ptr es:[bx+2], ax	;@06B64
	mov	ax, word ptr [di].RP_DI	;@06B68
	mov	word ptr es:[bx], ax	;@06B6B
	mov	ax, word ptr [di].RP_AX	;@06B6E
	mov	dx, word ptr [di].RP_DX	;@06B70
	pop	bp	;@06B73
	ret	0Ch	;@06B74

; REQUEST_2: request 2 made of the task in KREQ_PACKET (no arguments, no answer).
REQUEST_2:	push	ds	;@06B77
	pop	es	;@06B78
	mov	di, offset KREQ_PACKET	;@06B79
	mov	word ptr [di].RP_BX, 2	;@06B7C
	call	far ptr KERNEL_REQUEST	;@06B81
	ret	;@06B86
REQUEST_3:	push	ds	;@06B87
	pop	es	;@06B88
	mov	di, offset KREQ_PACKET	;@06B89
	mov	word ptr [di].RP_BX, 3	;@06B8C
	mov	word ptr [di].RP_AX, ax	;@06B91
	call	far ptr KERNEL_REQUEST	;@06B93
	mov	ax, word ptr [di].RP_AX	;@06B98
	ret	;@06B9A

; REQUEST_BP_STOP: request 4 made of the task with AX and DX (where a breakpoint of the caller's
; list is); AX its answer: 0, the byte put back, stepped, the INT 3 re-planted and run on; nonzero,
; not run on (stopped at the start of its code range, else stepped on to one).
REQUEST_BP_STOP:	push	ds	;@06B9B
	pop	es	;@06B9C
	mov	di, offset KREQ_PACKET	;@06B9D
	mov	word ptr [di].RP_BX, 4	;@06BA0
	mov	word ptr [di].RP_AX, ax	;@06BA5
	mov	word ptr [di].RP_DX, dx	;@06BA7
	call	far ptr KERNEL_REQUEST	;@06BAA
	mov	ax, word ptr [di].RP_AX	;@06BAF
	ret	;@06BB1

; CALL_USER_HOOK: the segment hook (SEG_HOOK) called when one is set: AX = a segment, answered
; with the segment to use (0: AX as it was).
CALL_USER_HOOK:	cmp	byte ptr ds:SEG_HOOK_ON, 0	;@06BB2
	je	@@1	;@06BB7
	push	si	;@06BB9
	push	di	;@06BBA
	push	ax	;@06BBB
	call	dword ptr ds:SEG_HOOK	;@06BBC
	pop	bx	;@06BC0
	pop	di	;@06BC1
	pop	si	;@06BC2
	and	ax, ax	;@06BC3
	jne	@@1	;@06BC5
	xchg	ax, bx	;@06BC7
@@1:	ret	;@06BC8

; REQUEST_REGISTERS: the request being served (SRV_PACKET) passed to the task as request 5.
REQUEST_REGISTERS:	mov	si, offset SRV_PACKET	;@06BC9
	push	ds	;@06BCC
	pop	es	;@06BCD
	mov	di, offset KREQ_PACKET	;@06BCE
	mov	cx, (size REQ_PACKET)/2	;@06BD1
	rep movsw	;@06BD4
	push	ds	;@06BD6
	pop	es	;@06BD7
	mov	di, offset KREQ_PACKET	;@06BD8
	mov	word ptr [di].RP_BX, 5	;@06BDB
	call	far ptr KERNEL_REQUEST	;@06BE0
	retf	;@06BE5
S5AD	ends

S6BE	segment byte public 'CODE'
	assume	cs:S6BE
; S6BE's data: the server data's segment for the handlers here (they load DS from it), a
; version stamp, and the vectors the debugger hooks while the program runs.
S6BE_START	dw	S32C	;@06BE6
DEBUG_STAMP	db	'$*$*$*'
_debug_version	db	0, 1, 0, 2	; the version (MAIN.C compares it with the .OVY's in BCX.EXE)
	db	'DEBUG', 0
; where BCX's main reads the version of the .OVY: an offset in the segment the task starts in
; (BCX.OVY starts with a jump over it).  Nothing here reads it, though there are five hooks too.
_task_version_ofs	dw	5
VECTOR_HOOKS	dw	IVT_INT1, 0, 0, offset INT1_HOOK	; VH_VECTOR, VH_OLD, VH_HANDLER
	dw	3*4, 0, 0, offset INT3_HOOK
	dw	9*4, 0, 0, offset INT9_HOOK
	dw	10h*4, 0, 0, offset INT10_HOOK
	dw	13h*4, 0, 0, offset INT13_HOOK
OLD_INT1B	dd	0	; INT 1Bh's vector, which INT1B_HOOK jumps on to (but see DEBUG_ATTACH)
OLD_INT21	dd	0	; INT 21h's vector, which INT21_HOOK calls
BREAK_PENDING	db	0	; set by INT1B_HOOK: INT9_HOOK then takes the key out

; FOLLOW_ALIAS_FAR: FOLLOW_ALIAS as a far routine, for the handlers here.
FOLLOW_ALIAS_FAR:	cmp	word ptr es:[OVL_STUB_INT], 3FCDh
	jne	@@1
	cmp	word ptr es:[OVL_STUB_BUFSEG], 0
	je	@@2
	mov	es, word ptr es:[OVL_STUB_BUFSEG]
@@1:	clc
	retf
@@2:	stc
	retf

; DEBUG_ATTACH: the debugger attached to the loaded program: its PSP (its DS after the load),
; its parent's saved stack, the current vectors copied into SAVED_VECTORS, INT 21h hooked in SAVED_VECTORS. The
; argument loaded into AX is not used. INT 1Bh's vector goes into OLD_INT1B with its words
; swapped, so INT1B_HOOK's jump on to it (when STOP_FLAGS has 80h or 2) would go astray.
DEBUG_ATTACH:	push	bp	;@06C45
	mov	bp, sp	;@06C46
	push	si	;@06C48
	push	di	;@06C49
	push	ds	;@06C4A
	mov	ds, word ptr ds:DATA_SEG	;@06C4B
	mov	ax, word ptr [bp+6]	;@06C4F
	mov	ax, word ptr ds:DBG_REGS.DR_DS	;@06C52
	mov	word ptr ds:DEBUGGEE_PSP, ax	;@06C55
	or	word ptr ds:DBG_REGS.DR_FLAGS, 200h	;@06C58
	mov	es, ax	;@06C5E
	mov	es, word ptr es:[PSP_PARENT]	;@06C60
	les	si, dword ptr es:[PSP_STACK]	;@06C65
	mov	word ptr ds:PARENT_STACK, si	;@06C6A
	mov	word ptr ds:PARENT_STACK+2, es	;@06C6E
	mov	word ptr ds:STOP_SEG, 0FFFFh	;@06C72
	mov	word ptr ds:TEMP_BP_ON, 0	;@06C78
	mov	es, word ptr ds:DATA_SEG	;@06C7E
	xor	ax, ax	;@06C82
	mov	ds, ax	;@06C84
	xor	si, si	;@06C86
	mov	di, offset SAVED_VECTORS	;@06C88
	mov	cx, 200h	;@06C8B
	rep movsw	;@06C8E
	push	word ptr ds:[IVT_INT1B+2]	;@06C90
	push	word ptr ds:[IVT_INT1B]	;@06C94
	mov	ax, S6BE	;@06C98
	mov	ds, ax	;@06C9B
	pop	word ptr ds:OLD_INT1B+2	; the offset: OLD_INT1B gets its words the wrong way round	;@06C9D
	pop	word ptr ds:OLD_INT1B	;@06CA1
	mov	di, offset SAVED_VECTORS+21h*4	;@06CA5
	mov	ax, word ptr es:[di]	;@06CA8
	mov	word ptr ds:OLD_INT21, ax	;@06CAB
	mov	ax, word ptr es:[di+2]	;@06CAE
	mov	word ptr ds:OLD_INT21+2, ax	;@06CB2
	mov	ax, offset INT21_HOOK	;@06CB5
	stosw	;@06CB8
	mov	ax, S6BE	;@06CB9
	stosw	;@06CBC
	pop	ds	;@06CBD
	pop	di	;@06CBE
	pop	si	;@06CBF
	pop	bp	;@06CC0
	retf	2	;@06CC1

; SEGMENT_BREAKPOINTS: a far routine whose address function 1105h gives the task, for the
; code in segment ES: AX=1 the breakpoints in it (the caller's list, BP_TABLE) taken out, any
; other AX but 0 put in (nothing at all when STOP_FLAGS has 80h); then, while TEMP_BP_ON, a
; one-time INT 3 at ES:BX (BX FFFFh: none).
SEGMENT_BREAKPOINTS:	push	ds	;@06CC4
	mov	ds, word ptr cs:S6BE_START	;@06CC5
	and	ax, ax	;@06CCA
	je	@@1	;@06CCC
	cmp	ax, 1	;@06CCE
	je	@@2	;@06CD1
	test	byte ptr ds:STOP_FLAGS, 80h	;@06CD3
	je	@@2	;@06CD8
	pop	ds	;@06CDA
	retf	;@06CDB
@@1:	jmp	short @@11	;@06CDC
@@2:	mov	word ptr ds:CUR_SEG, es	;@06CDE
	push	bx	;@06CE2
	push	ax	;@06CE3
	mov	dx, es	;@06CE4
	push	cs	;@06CE6
	call	FOLLOW_ALIAS_FAR	;@06CE7
	pop	bx	;@06CEA
	mov	cx, word ptr ds:RUN_BP_COUNT	;@06CEB
	jcxz	@@6	;@06CEF
	push	ds	;@06CF1
	lds	si, dword ptr ds:RUN_BP_LIST	;@06CF2
@@3:	cmp	dx, word ptr [si+BRK_ADDR+2]	;@06CF6
	jne	@@5	;@06CF9
	mov	di, word ptr [si]	;@06CFB
	cmp	bx, 1	;@06CFD
	je	@@4	;@06D00
	mov	al, byte ptr es:[di]	;@06D02
	mov	byte ptr [si+BRK_BYTE], al	;@06D05
	mov	byte ptr es:[di], 0CCh	;@06D08
	jmp	short @@5	;@06D0C
@@4:	cmp	byte ptr es:[di], 0CCh	;@06D0E
	jne	@@5	;@06D12
	mov	al, byte ptr [si+BRK_BYTE]	;@06D14
	stosb	;@06D17
@@5:	add	si, 6	;@06D18
	loop	@@3	;@06D1B
	pop	ds	;@06D1D
@@6:	mov	cx, word ptr ds:BP_COUNT	;@06D1E
	jcxz	@@10	;@06D22
	push	ds	;@06D24
	lds	si, dword ptr ds:BP_TABLE	;@06D25
@@7:	cmp	dx, word ptr [si+BRK_ADDR+2]	;@06D29
	jne	@@9	;@06D2C
	mov	di, word ptr [si]	;@06D2E
	cmp	bx, 1	;@06D30
	je	@@8	;@06D33
	mov	al, byte ptr es:[di]	;@06D35
	mov	byte ptr [si+BRK_BYTE], al	;@06D38
	mov	byte ptr es:[di], 0CCh	;@06D3B
	jmp	short @@9	;@06D3F
@@8:	cmp	byte ptr es:[di], 0CCh	;@06D41
	jne	@@9	;@06D45
	mov	al, byte ptr [si+BRK_BYTE]	;@06D47
	stosb	;@06D4A
@@9:	add	si, 6	;@06D4B
	loop	@@7	;@06D4E
	pop	ds	;@06D50
@@10:	pop	bx	;@06D51
@@11:	cmp	word ptr ds:TEMP_BP_ON, 0	;@06D52
	je	@@12	;@06D57
	cmp	bx, -1	;@06D59
	je	@@12	;@06D5C
	mov	di, bx	;@06D5E
	mov	bl, byte ptr es:[di]	;@06D60
	xor	bh, bh	;@06D63
	mov	byte ptr es:[di], 0CCh	;@06D65
	mov	word ptr ds:TEMP_BP_ADDR, di	;@06D69
	mov	word ptr ds:TEMP_BP_ADDR+2, es	;@06D6D
@@12:	mov	word ptr ds:TEMP_BP_BYTE, bx	;@06D71
	pop	ds	;@06D75
	retf	;@06D76

; INT1_HOOK: INT 1, a step ends (TRAP_MODE 1).
INT1_HOOK:	push	ds	;@06D77
	mov	ds, word ptr cs:S6BE_START	;@06D78
	cmp	word ptr ds:TRAP_MODE, 1	;@06D7D
	je	TRAP_ENTRY	;@06D82
	pop	ds	;@06D84
	iret	;@06D85

; INT3_HOOK: INT 3, a breakpoint (TRAP_MODE 3).
INT3_HOOK:	push	ds	;@06D86
	mov	ds, word ptr cs:S6BE_START	;@06D87
	cmp	word ptr ds:TRAP_MODE, 3	;@06D8C
	je	TRAP_ENTRY	;@06D91
	pop	ds	;@06D93
	iret	;@06D94

; TRAP_ENTRY: INT1_HOOK's and INT3_HOOK's common part: the registers into DBG_REGS, then back
; on ENTER_FROM_PACKET's stack to its caller, TF clear and IP back on the INT 3.
TRAP_ENTRY	label	near
	push	bx	;@06D95
	mov	bx, offset DBG_REGS	;@06D96
	mov	word ptr [bx].DR_AX, ax	;@06D99
	pop	word ptr [bx].DR_BX	;@06D9B
	mov	word ptr [bx].DR_CX, cx	;@06D9E
	mov	word ptr [bx].DR_DX, dx	;@06DA1
	mov	word ptr [bx].DR_SI, si	;@06DA4
	mov	word ptr [bx].DR_DI, di	;@06DA7
	mov	word ptr [bx].DR_BP, bp	;@06DAA
	pop	word ptr [bx].DR_DS	;@06DAD
	mov	word ptr [bx].DR_ES, es	;@06DB0
	pop	word ptr [bx].DR_IP	;@06DB3
	pop	word ptr [bx].DR_CS	;@06DB6
	pop	word ptr [bx].DR_FLAGS	;@06DB9
	mov	word ptr [bx].DR_SS, ss	;@06DBC
	mov	word ptr [bx].DR_SP, sp	;@06DBF
	cli	;@06DC2
	mov	ss, word ptr ds:ENTRY_SS	;@06DC3
	mov	sp, word ptr ds:ENTRY_SP	;@06DC7
	sti	;@06DCB
	mov	bp, word ptr ds:ENTRY_BP	;@06DCC
	and	word ptr [bx].DR_FLAGS, 0FEFFh	;@06DD0
	dec	word ptr ds:DBG_REGS.DR_IP	;@06DD5
	cld	;@06DD9
	retf	;@06DDA

; INT9_HOOK: INT 9, the old handler run with INT1B_HOOK in place; a Ctrl-Break it saw is
; taken out of the BIOS (its flag and its key).
INT9_HOOK:	push	ds	;@06DDB
	push	di	;@06DDC
	xor	di, di	;@06DDD
	mov	ds, di	;@06DDF
	mov	di, IVT_INT1B	;@06DE1
	push	word ptr [di]	;@06DE4
	push	word ptr [di+2]	;@06DE6
	cli	;@06DE9
	mov	word ptr [di], offset INT1B_HOOK	;@06DEA
	mov	word ptr [di+2], cs	;@06DEE
	pushf	;@06DF1
	call	dword ptr cs:VECTOR_HOOKS+2*8+VH_OLD	;@06DF2
	cli	;@06DF7
	pop	word ptr [di+2]	;@06DF8
	pop	word ptr [di]	;@06DFB
	cmp	byte ptr cs:BREAK_PENDING, 0	;@06DFD
	je	@@1	;@06E03
	and	byte ptr ds:[BIOS_BREAK_FLAG], 7Fh	;@06E05
	mov	byte ptr cs:BREAK_PENDING, 0	;@06E0A
	push	ax	;@06E10
	push	bx	;@06E11
	push	si	;@06E12
	xor	ah, ah	;@06E13
	int	16h	;@06E15
	pop	si	;@06E17
	pop	bx	;@06E18
	pop	ax	;@06E19
@@1:	pop	di	;@06E1A
	mov	ds, word ptr cs:S6BE_START	;@06E1B
	test	byte ptr ds:STOP_FLAGS, 1	;@06E20
	jne	BREAK_KEY	;@06E25
HOOK_IRET	label	near
	pop	ds	;@06E27
	iret	;@06E28

; INT1B_HOOK: INT 1Bh while INT9_HOOK runs: Ctrl-Break noted.
INT1B_HOOK:	push	ds	;@06E29
	mov	ds, word ptr cs:S6BE_START	;@06E2A
	or	byte ptr ds:STOP_FLAGS, 1	;@06E2F
	test	byte ptr ds:STOP_FLAGS, 82h	;@06E34
	jne	@@1	;@06E39
	mov	byte ptr cs:BREAK_PENDING, 1	;@06E3B
	mov	word ptr ds:RUN_RESULT, 1	;@06E41
	mov	word ptr ds:RUN_RESULT+2, 0	;@06E47
	pop	ds	;@06E4D
	iret	;@06E4E
@@1:	or	byte ptr ds:STOP_FLAGS, 80h	;@06E4F
	pop	ds	;@06E54
	jmp	dword ptr cs:OLD_INT1B	;@06E55

; BREAK_KEY, BREAK_STOP: Ctrl-Break while the program runs, acted on outside DOS and the BIOS
; (BIOS_DEPTH 0): when stepping by code ranges (RANGE_STEP) or after a further
; Ctrl-Break (80h) it stops the program (SAVE_TO_PACKET);
; otherwise only STOP_FLAGS 82h is set and it runs on (RANGE_STEP is always 1 here: NO_RANGES is never set).
BREAK_KEY	label	near
	or	byte ptr ds:STOP_FLAGS, 2	;@06E5A
	cmp	word ptr ds:BIOS_DEPTH, 0	;@06E5F
	jne	HOOK_IRET	;@06E64
BREAK_STOP	label	near
	push	bx	;@06E66
	test	byte ptr ds:STOP_FLAGS, 80h	;@06E67
	jne	@@2	;@06E6C
	cmp	word ptr ds:RANGE_STEP, 0	;@06E6E
	jne	@@2	;@06E73
	mov	byte ptr ds:STOP_FLAGS, 82h	;@06E75
	pop	bx	;@06E7A
	nop	;@06E7B
	jmp	short HOOK_IRET	;@06E7C
@@2:	jmp	far ptr SAVE_TO_PACKET	;@06E7E

; INT13_HOOK, INT10_HOOK: INT 13h and 10h counted in BIOS_DEPTH.
INT13_HOOK:	push	ds	;@06E83
	mov	ds, word ptr cs:S6BE_START	;@06E84
	inc	word ptr ds:BIOS_DEPTH	;@06E89
	pop	ds	;@06E8D
	pushf	;@06E8E
	call	dword ptr cs:VECTOR_HOOKS+4*8+VH_OLD	;@06E8F
	jmp	short BIOS_HOOK_RETURN	;@06E94
INT10_HOOK:	push	ds	;@06E96
	mov	ds, word ptr cs:S6BE_START	;@06E97
	inc	word ptr ds:BIOS_DEPTH	;@06E9C
	pop	ds	;@06EA0
	pushf	;@06EA1
	call	dword ptr cs:VECTOR_HOOKS+3*8+VH_OLD	;@06EA2
	jmp	short BIOS_HOOK_RETURN	;@06EA7

; INT21_HOOK: INT 21h counted in BIOS_DEPTH, an EXEC (AH=4Bh) noted in IN_EXEC.
INT21_HOOK:	push	ds	;@06EA9
	mov	ds, word ptr cs:S6BE_START	;@06EAA
	cmp	byte ptr ds:IN_EXEC, 0	;@06EAF
	jne	@@2	;@06EB4
	inc	word ptr ds:BIOS_DEPTH	;@06EB6
	cmp	ah, 4Bh	;@06EBA
	je	@@3	;@06EBD
	pop	ds	;@06EBF
	push	bp	;@06EC0
	mov	bp, sp	;@06EC1
	push	word ptr [bp+6]	;@06EC3
	popf	;@06EC6
	pop	bp	;@06EC7
	pushf	;@06EC8
	call	dword ptr cs:OLD_INT21	;@06EC9

; BIOS_HOOK_RETURN: the handler's flags given back (but the caller's IF), BIOS_DEPTH counted
; down, and a Ctrl-Break seen meanwhile acted on (BREAK_STOP).
BIOS_HOOK_RETURN	label	near
	push	bp	;@06ECE
	mov	bp, sp	;@06ECF
	push	ax	;@06ED1
	pushf	;@06ED2
	pop	ax	;@06ED3
	and	word ptr [bp+6], 200h	;@06ED4
	or	word ptr [bp+6], ax	;@06ED9
	pop	ax	;@06EDC
	pop	bp	;@06EDD
	push	ds	;@06EDE
	mov	ds, word ptr cs:S6BE_START	;@06EDF
	dec	word ptr ds:BIOS_DEPTH	;@06EE4
	test	byte ptr ds:STOP_FLAGS, 1	;@06EE8
	jne	@@4	;@06EED
@@1:	pop	ds	;@06EEF
	iret	;@06EF0
@@2:	pop	ds	;@06EF1
	jmp	dword ptr cs:OLD_INT21	;@06EF2
@@3:	inc	byte ptr ds:IN_EXEC	;@06EF7
	pop	ds	;@06EFB
	pushf	;@06EFC
	call	dword ptr cs:OLD_INT21	;@06EFD
	push	ds	;@06F02
	mov	ds, word ptr cs:S6BE_START	;@06F03
	pushf	;@06F08
	dec	byte ptr ds:IN_EXEC	;@06F09
	popf	;@06F0D
	pop	ds	;@06F0E
	jmp	short BIOS_HOOK_RETURN	;@06F0F
@@4:	cmp	word ptr ds:BIOS_DEPTH, 0	;@06F11
	jne	@@1	;@06F16
	jmp	BREAK_STOP	;@06F18
	db	0, 0, 0, 0, 0	; (to the next paragraph)	;@06F1B
S6BE	ends

S736	segment para public 'CODE'
	assume	cs:S736
; SERVER_TABLE: the server functions: the first and last function number and the far
; routine for them (SE_FIRST, SE_LAST, SE_ROUTINE in M2); M3 adds the second entry. _FILL_KERNEL_PARAMS searches it.
SERVER_TABLE	dw	1000h, 1001h	; DEBUG_DISPATCH	;@07360
	dw	offset DEBUG_DISPATCH
	dw	S5AD
S736	ends
	end
