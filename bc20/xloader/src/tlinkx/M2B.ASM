	.286p
	locals
	public	S2F4_START
	public	SERVER_BP, SERVER_SP, SRV_TASK, SRV_FRAME_SIZE, SRV_PSP, SRV_ENVSEG
	public	SRV_PACKET, SAVED_STACK, SAVED_SP, SAVED_BP, SAVED_WORDS, KREQ_PTR
	public	SERVER_TABLE, SERVER_FUNCTIONS
	public	DBG_REGS, DBG_REGS_PTR, REGS_COPY, REGS_TARGET, PROG_PSP, EXEC_BLOCK, PROG_STACK, PROG_START
	public	LOADER_SP, LOADER_SS, PSP_STACK_SAVE, PROG_PATH, EXEC_STACK_TOP, PROG_STATE, PREV_PSP
	public	DEBUG_INFO, DEBUG_INFO_REGS, SEGMENT_BREAKPOINTS
	public	SEND_REG_PACKET
	public	RETURN_TO_DEBUGGER
	public	REQUEST_REGISTERS
	public	S686_START
	public	DEBUG_ATTACH
	extrn	KERNEL_REQUEST:far
	extrn	_KERNEL_CALL_14:far
	extrn	_KERNEL_CALL_15:far
	extrn	S6BA_START:byte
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
; handler in S686 put there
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

S2F4	segment byte public 'CODE'
	assume	cs:S2F4
; S2F4: the server's data (DS while a server function runs, DATA_SEG). Most of it serves the
; debugger functions (1000h, 1001h, DEBUG_DISPATCH); the rest the server functions in M3.
S2F4_START	label	byte
SERVER_BP	dw	0	; the loader's BP and SP in _FILL_KERNEL_PARAMS, for KERNEL_REQUEST	;@02F46
SERVER_SP	dw	0	; to return to while the task serves a request
SRV_TASK	dw	0	; _FILL_KERNEL_PARAMS: MAIN.C's task,
SRV_FRAME_SIZE	dw	0	; frame_size,
SRV_PSP	dw	0	; C0's _psp
SRV_ENVSEG	dw	0	; and _envseg
SRV_PACKET	REQ_PACKET	<>	; the request being served: the task's registers (REQ_PACKET)
SAVED_STACK	db	3BCh dup (0)	; KERNEL_REQUEST: the server routine's stack, kept while the task works
KREQ_PACKET	REQ_PACKET	<>	; the request REQUEST_RANGE, REQUEST_3, REQUEST_REGISTERS make (at frame offset 400h in all three programs: SAVED_STACK sizes it)
	db	12h dup (0)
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
DATA_SEG	dw	S2F4	; this segment
BIOS_DEPTH	dw	0	; INT 10h, 13h and 21h calls under way (the S686 hooks count them)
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
S2F4	ends

S575	segment para public 'CODE'
	assume	cs:S575

; DEBUG_DISPATCH: server functions 1000h..1001h (BX = the function less 1000h), through
; DEBUG_FUNCTIONS.
DEBUG_DISPATCH:	shl	bx, 1	;@05750
	call	word ptr ds:DEBUG_FUNCTIONS[bx]	;@05752
	retf	;@05756

; SEND_REG_PACKET: DBG_REGS written to the task at REGS_TARGET (kernel request 15h).
SEND_REG_PACKET:	mov	ax, S2F4	;@05757
	push	ax	;@0575A
	mov	ax, offset DBG_REGS	;@0575B
	push	ax	;@0575E
	mov	ax, size DBG_REGISTERS	;@0575F
	push	ax	;@05762
	xor	ax, ax	;@05763
	push	ax	;@05765
	push	word ptr ds:REGS_TARGET	;@05766
	push	word ptr ds:REGS_TARGET+2	;@0576A
	push	word ptr ds:SRV_TASK	;@0576E
	call	far ptr _KERNEL_CALL_15	;@05772
	add	sp, 0Eh	;@05777
	retf	;@0577A

; DEBUG_GO: function 1000h: the task's breakpoint list (ES:DI, CX of them) copied into
; S6BA_START, and DEBUG_RUN with it, AX its mode; its answer goes back in AX, CX, DX (BX 0),
; and the registers to the task (SEND_REG_PACKET).
DEBUG_GO:	mov	si, offset SRV_PACKET	;@0577B
	push	ds	;@0577E
	pop	es	;@0577F
	mov	di, offset KREQ_PACKET	;@05780
	mov	cx, (size REQ_PACKET)/2	;@05783
	rep movsw	;@05786
	mov	si, offset SRV_PACKET	;@05788
	mov	ax, seg S6BA_START	;@0578B
	push	ax	;@0578E
	mov	ax, offset S6BA_START	;@0578F
	push	ax	;@05792
	mov	ax, BRK_SIZE	;@05793
	mul	word ptr [si].RP_CX	;@05796
	push	ax	;@05799
	xor	ax, ax	;@0579A
	push	ax	;@0579C
	push	word ptr [si].RP_DI	;@0579D
	push	word ptr [si].RP_ES	;@057A0
	push	word ptr ds:SRV_TASK	;@057A3
	call	far ptr _KERNEL_CALL_14	;@057A7
	add	sp, 0Eh	;@057AC
	mov	si, offset SRV_PACKET	;@057AF
	push	word ptr [si].RP_CX	;@057B2
	mov	ax, seg S6BA_START	;@057B5
	push	ax	;@057B8
	mov	ax, offset S6BA_START	;@057B9
	push	ax	;@057BC
	push	word ptr [si].RP_AX	;@057BD
	push	cs	;@057BF
	call	DEBUG_RUN	;@057C0
	nop	;@057C3
	mov	word ptr ds:SRV_PACKET.RP_AX, ax	;@057C4
	mov	word ptr ds:SRV_PACKET.RP_BX, 0	;@057C7
	mov	word ptr ds:SRV_PACKET.RP_CX, cx	;@057CD
	mov	word ptr ds:SRV_PACKET.RP_DX, dx	;@057D1
	push	cs	;@057D5
	call	SEND_REG_PACKET	;@057D6
	ret	;@057D9

; SET_SEG_HOOK: function 1001h: SEG_HOOK = DX:AX, SEG_HOOK_ON = CL.
SET_SEG_HOOK:	mov	ax, word ptr ds:SRV_PACKET.RP_AX	;@057DA
	mov	word ptr ds:SEG_HOOK, ax	;@057DD
	mov	ax, word ptr ds:SRV_PACKET.RP_DX	;@057E0
	mov	word ptr ds:SEG_HOOK+2, ax	;@057E3
	mov	ax, word ptr ds:SRV_PACKET.RP_CX	;@057E6
	mov	byte ptr ds:SEG_HOOK_ON, al	;@057E9
	ret	;@057EC

; DEBUG_RUN: the program run or stepped (RUN_MODE; the caller's breakpoints at RUN_BP_ARG,
; RUN_BP_N of them): stepping by the task's code ranges, the code of the range walked
; (WALK_CODE) and run to one of the walk's breakpoints; returns through GET_RESULT.
DEBUG_RUN:	push	bp	;@057ED
	mov	bp, sp	;@057EE
	push	si	;@057F0
	push	di	;@057F1
	cld	;@057F2
	mov	ax, word ptr ds:DATA_SEG	;@057F3
	mov	ds, ax	;@057F6
	mov	es, ax	;@057F8
	mov	word ptr ds:DBG_SS, ss	;@057FA
	mov	word ptr ds:DBG_SP, sp	;@057FE
	mov	word ptr ds:DBG_BP, bp	;@05802
	mov	bx, S2F4	;@05806
	mov	es, bx	;@05809
	xor	ax, ax	;@0580B
	inc	ax	;@0580D
	sub	al, byte ptr es:NO_RANGES	;@0580E
	mov	word ptr ds:RANGE_STEP, ax	;@05813
	mov	dx, ax	;@05816
	or	ax, ax	;@05818
	je	@@2	;@0581A
	mov	ax, word ptr ds:STOP_SEG	;@0581C
	cmp	ax, 0FFFFh	;@0581F
	jne	@@1	;@05822
	mov	ax, word ptr ds:DBG_REGS.DR_CS	;@05824
@@1:	push	ax	;@05827
	push	word ptr ds:DBG_REGS.DR_IP	;@05828
	push	ds	;@0582C
	mov	ax, offset ASKED_RANGE	;@0582D
	push	ax	;@05830
	push	ds	;@05831
	mov	ax, offset ASKED_RANGE_LEN	;@05832
	push	ax	;@05835
	call	REQUEST_RANGE	;@05836
@@2:	mov	word ptr ds:RUN_RESULT, ax	;@05839
	mov	word ptr ds:RUN_RESULT+2, dx	;@0583C
	or	ax, dx	;@05840
	jne	@@5	;@05842
	call	PLANT_LIST_BPS	;@05844
	mov	word ptr [bp+RUN_MODE], 2	;@05847
	cmp	word ptr ds:RANGE_STEP, 0	;@0584C
	je	@@4	;@05851
@@3:	call	REQUEST_2	;@05853
@@4:	jmp	@@8	;@05856
@@5:	call	SET_STEP_RANGE	;@05859
	call	PLANT_LIST_BPS	;@0585C
@@6:	mov	ax, ds	;@0585F
	mov	es, ax	;@05861
	mov	di, offset CODE_MAP	;@05863
	mov	cx, 100h	;@05866
	mov	ax, ds	;@05869
	mov	bx, offset BREAKPOINTS	;@0586B
	mov	dx, 100h	;@0586E
	call	INIT_WALK	;@05871
	cmp	word ptr [bp+RUN_MODE], 2	;@05874
	je	@@3	;@05878
	mov	ax, word ptr ds:STEP_RANGE	;@0587A
	add	ax, word ptr ds:STEP_RANGE_LEN	;@0587D
	mov	word ptr ds:STEP_RANGE_END, ax	;@05881
	les	bx, dword ptr ds:STEP_RANGE	;@05884
	mov	dx, word ptr ds:STOP_SEG	;@05888
	mov	cx, word ptr ds:STEP_RANGE_LEN	;@0588C
	mov	si, word ptr ds:DBG_REGS.DR_IP	;@05890
	mov	ax, word ptr [bp+RUN_MODE]	;@05894
	call	WALK_CODE	;@05897
	jae	@@7	;@0589A

; the tables are full (ADD_BREAKPOINT): DX:AX = FFFF0000h
RUN_FAILED	label	near
	call	REMOVE_BREAKPOINTS	;@0589C
	mov	sp, word ptr ds:DBG_SP	;@0589F
	mov	bp, word ptr ds:DBG_BP	;@058A3
	xor	ax, ax	;@058A7
	mov	dx, 0FFFFh	;@058A9
	jmp	RETURN_RESULT	;@058AC
@@7:	mov	di, word ptr ds:STEP_RANGE_END	;@058AF
	mov	es, word ptr ds:STOP_SEG	;@058B3
	mov	al, BK_TARGET	;@058B7
	nop	;@058B9
	call	ADD_BREAKPOINT	;@058BA
@@8:	cmp	word ptr ds:SKIP_BP_ON, 0	;@058BD
	je	@@9	;@058C2
	les	di, dword ptr ds:STEP_RANGE	;@058C4
	cmp	byte ptr es:[di], 0CCh	;@058C8
	je	@@9	;@058CC
	call	STEP_ONE	;@058CE
	call	REARM_SKIPPED_BP	;@058D1
@@9:	mov	word ptr ds:BIOS_DEPTH, 0	;@058D4
	mov	byte ptr ds:STOP_FLAGS, 0	;@058DA
	mov	byte ptr ds:IN_EXEC, 0	;@058DF
	mov	ax, word ptr ds:DBG_REGS.DR_IP	;@058E4
	mov	word ptr ds:STEP_FROM, ax	;@058E7
	mov	ax, word ptr ds:DBG_REGS.DR_CS	;@058EA
	mov	word ptr ds:STEP_FROM+2, ax	;@058ED
@@10:	mov	word ptr ds:RESULT_CX, 0	;@058F0
	call	SWITCH_TO_PROGRAM	;@058F6
	push	cs	;@058F9
	call	ENTER_FROM_PACKET	;@058FA
	nop	;@058FD
	call	SWITCH_TO_LOADER	;@058FE
	mov	ax, word ptr ds:DBG_REGS.DR_IP	;@05901
	mov	dx, word ptr ds:DBG_REGS.DR_CS	;@05904
	mov	cx, word ptr [bp+RUN_BP_N]	;@05908
	jcxz	@@13	;@0590B
	les	di, dword ptr [bp+RUN_BP_ARG]	;@0590D
@@11:	cmp	byte ptr es:[di+BRK_FLAGS], 0	;@05910
	je	@@12	;@05915
	cmp	ax, word ptr es:[di]	;@05917
	jne	@@12	;@0591A
	push	es	;@0591C
	mov	es, word ptr es:[di+BRK_ADDR+2]	;@0591D
	mov	word ptr ds:CUR_SEG, es	;@05921
	call	FOLLOW_ALIAS	;@05925
	mov	bx, es	;@05928
	pop	es	;@0592A
	jb	@@12	;@0592B
	cmp	dx, bx	;@0592D
	jne	@@12	;@0592F
	jmp	@@18	;@05931
@@12:	add	di, 6	;@05934
	loop	@@11	;@05937
@@13:	call	CHECK_BP_HIT	;@05939
	jae	@@17	;@0593C
	mov	cx, 1	;@0593E
	mov	ax, word ptr ds:DBG_REGS.DR_IP	;@05941
	cmp	ax, word ptr ds:STEP_FROM	;@05944
	jne	@@14	;@05948
	mov	ax, word ptr ds:DBG_REGS.DR_CS	;@0594A
	cmp	ax, word ptr ds:STEP_FROM+2	;@0594D
	jne	@@14	;@05951
	mov	word ptr ds:STEP_FROM, 0FFFFh	;@05953
	inc	word ptr ds:DBG_REGS.DR_IP	;@05959
	dec	cx	;@0595D
	cmp	word ptr [bp+RUN_MODE], 2	;@0595E
	je	@@16	;@05962
@@14:	mov	word ptr ds:STEP_FROM, 0FFFFh	;@05964
	cmp	word ptr ds:RANGE_STEP, 0	;@0596A
	je	@@15	;@0596F
	push	cx	;@05971
	push	word ptr ds:DBG_REGS.DR_CS	;@05972
	push	word ptr ds:DBG_REGS.DR_IP	;@05976
	push	ds	;@0597A
	mov	ax, offset ASKED_RANGE	;@0597B
	push	ax	;@0597E
	push	ds	;@0597F
	mov	ax, offset ASKED_RANGE_LEN	;@05980
	push	ax	;@05983
	call	REQUEST_RANGE	;@05984
	pop	cx	;@05987
	mov	bx, ax	;@05988
	or	bx, dx	;@0598A
	je	@@15	;@0598C
	push	cx	;@0598E
	mov	word ptr ds:RUN_RESULT, ax	;@0598F
	mov	word ptr ds:RUN_RESULT+2, dx	;@05992
	call	SET_STEP_RANGE	;@05996
	pop	cx	;@05999
	mov	ax, word ptr ds:STEP_RANGE	;@0599A
	cmp	ax, word ptr ds:DBG_REGS.DR_IP	;@0599D
	jne	@@15	;@059A1
	mov	ax, word ptr ds:STEP_RANGE+2	;@059A3
	cmp	ax, word ptr ds:DBG_REGS.DR_CS	;@059A6
	jne	@@15	;@059AA
	jmp	@@23	;@059AC
@@15:	add	word ptr ds:DBG_REGS.DR_IP, cx	;@059AF
@@16:	jmp	@@9	;@059B3
@@17:	je	@@16	;@059B6
	jmp	@@20	;@059B8
@@18:	mov	word ptr ds:HIT_LIST_ENTRY, di	;@059BB
	xor	ax, ax	;@059BF
	test	byte ptr es:[di+BRK_FLAGS], 2	;@059C1
	jne	@@19	;@059C6
	mov	ax, word ptr [bp+RUN_BP_N]	;@059C8
	sub	ax, cx	;@059CB
	inc	ax	;@059CD
@@19:	mov	word ptr ds:RESULT_CX, ax	;@059CE
	push	word ptr ds:CUR_SEG	;@059D1
	push	word ptr ds:DBG_REGS.DR_IP	;@059D5
	push	ds	;@059D9
	mov	ax, offset ASKED_RANGE	;@059DA
	push	ax	;@059DD
	push	ds	;@059DE
	mov	ax, offset ASKED_RANGE_LEN	;@059DF
	push	ax	;@059E2
	call	REQUEST_RANGE	;@059E3
	mov	word ptr ds:RUN_RESULT, ax	;@059E6
	mov	word ptr ds:RUN_RESULT+2, dx	;@059E9
	cmp	word ptr ds:RESULT_CX, 0	;@059ED
	je	@@21	;@059F2
	mov	dx, word ptr ds:CUR_SEG	;@059F4
	mov	ax, word ptr ds:DBG_REGS.DR_IP	;@059F8
	call	REQUEST_BP_STOP	;@059FB
	cld	;@059FE
	and	ax, ax	;@059FF
	jne	@@21	;@05A01
	mov	di, word ptr ds:HIT_LIST_ENTRY	;@05A03
	mov	es, word ptr [bp+RUN_BP_ARG+2]	;@05A07
	push	word ptr es:[di+BRK_BYTE]	;@05A0A
	les	di, dword ptr es:[di]	;@05A0E
	call	FOLLOW_ALIAS	;@05A11
	pop	ax	;@05A14
	mov	byte ptr es:[di], al	;@05A15
	call	STEP_ONE	;@05A18
	mov	di, word ptr ds:HIT_LIST_ENTRY	;@05A1B
	mov	es, word ptr [bp+RUN_BP_ARG+2]	;@05A1F
	les	di, dword ptr es:[di]	;@05A22
	call	FOLLOW_ALIAS	;@05A25
	mov	byte ptr es:[di], 0CCh	;@05A28
	jmp	@@10	;@05A2C
@@20:	mov	word ptr ds:RUN_RESULT, ax	;@05A2F
	mov	word ptr ds:RUN_RESULT+2, dx	;@05A32
@@21:	call	SET_STEP_RANGE	;@05A36
	mov	ax, word ptr ds:STEP_RANGE	;@05A39
	cmp	ax, word ptr ds:DBG_REGS.DR_IP	;@05A3C
	jne	@@22	;@05A40
	mov	ax, word ptr ds:STEP_RANGE+2	;@05A42
	cmp	ax, word ptr ds:DBG_REGS.DR_CS	;@05A45
	je	@@23	;@05A49
@@22:	jmp	@@6	;@05A4B
@@23:	call	REMOVE_BREAKPOINTS	;@05A4E
	call	RESTORE_BREAKPOINTS	;@05A51

; GET_RESULT, RETURN_RESULT: the call's result (DX:AX, CX) returned.
GET_RESULT:	mov	ax, word ptr ds:RUN_RESULT	;@05A54
	mov	dx, word ptr ds:RUN_RESULT+2	;@05A57
RETURN_RESULT:	mov	cx, word ptr ds:RESULT_CX	;@05A5B
	pop	di	;@05A5F
	pop	si	;@05A60
	pop	bp	;@05A61
	retf	8	;@05A62

; REARM_SKIPPED_BP: the caller's breakpoint left out for the first step (SKIP_BP_ON) planted
; again at STEP_RANGE's start, the byte it covers into the list entry (SKIP_BP_BYTE).
REARM_SKIPPED_BP:	les	di, dword ptr ds:STEP_RANGE	;@05A65
	mov	al, byte ptr es:[di]	;@05A69
	mov	byte ptr es:[di], 0CCh	;@05A6C
	les	di, dword ptr ds:SKIP_BP_BYTE	;@05A70
	stosb	;@05A74
	mov	word ptr ds:SKIP_BP_ON, 0	;@05A75
	ret	;@05A7B

; INIT_WALK: the breakpoint table (AX:BX, DX bytes) emptied and the code map (ES:DI, CX bytes)
; cleared.
INIT_WALK:	mov	word ptr ds:BP_TABLE+2, ax	;@05A7C
	mov	word ptr ds:BP_TABLE, bx	;@05A7F
	mov	word ptr ds:BP_NEXT, bx	;@05A83
	mov	word ptr ds:BP_COUNT, 0	;@05A87
	add	bx, dx	;@05A8D
	mov	word ptr ds:BP_END, bx	;@05A8F
	mov	word ptr ds:CODE_MAP_PTR, di	;@05A93
	mov	word ptr ds:CODE_MAP_PTR+2, es	;@05A97
	mov	ax, cx	;@05A9B
	shl	ax, 1	;@05A9D
	shl	ax, 1	;@05A9F
	shl	ax, 1	;@05AA1
	mov	word ptr ds:CODE_MAP_BITS, ax	;@05AA3
	shr	cx, 1	;@05AA6
	xor	ax, ax	;@05AA8
	rep stosw	;@05AAA
	mov	word ptr ds:LEFT_RANGE, ax	;@05AAC
	mov	byte ptr ds:LOOP_PASSES, al	;@05AAF
	ret	;@05AB2

; WALK_CODE: the code at ES:BX, CX bytes (DX the segment the program knows it by), walked from
; SI instruction by instruction, each one marked in the code map (CODE_MAP_PTR): the code
; reached is followed, and a breakpoint (BP_TABLE, kind BK_) put on every way out of it.
; Carry when the tables are full.
WALK_CODE:	cmp	cx, word ptr ds:CODE_MAP_BITS	;@05AB3
	jbe	@@1	;@05AB7
	jmp	WALK_OVERFLOW	;@05AB9
@@1:	mov	word ptr ds:WALK_MODE, ax	;@05ABC
	mov	word ptr ds:WALK_START, bx	;@05ABF
	mov	word ptr ds:WALK_SEG, es	;@05AC3
	mov	word ptr ds:WALK_CS, dx	;@05AC7
	add	cx, bx	;@05ACB
	mov	word ptr ds:WALK_END, cx	;@05ACD
	mov	word ptr ds:RET_BP_SET, 0	;@05AD1
	mov	byte ptr ds:SHARED_KIND, 0FFh	;@05AD7

; WALK_FROM: the walk carried on from SI (HIT_INDIRECT_JUMP).
WALK_FROM:	mov	ax, word ptr ds:BP_END	;@05ADC
	mov	word ptr ds:WALK_SP, ax	;@05ADF
@@1:	mov	word ptr ds:WALK_IP, si	;@05AE2
	call	MAP_POSITION	;@05AE6
	mov	word ptr ds:MAP_WORD, bx	;@05AE9
	mov	word ptr ds:MAP_BIT, dx	;@05AED
	mov	word ptr ds:MAP_BITS_LEFT, cx	;@05AF1
@@2:	mov	si, word ptr ds:MAP_WORD	;@05AF5
	mov	es, word ptr ds:CODE_MAP_PTR+2	;@05AF9
	mov	ax, word ptr ds:MAP_BIT	;@05AFD
	test	word ptr es:[si], ax	;@05B00
	jne	@@6	;@05B03
	mov	di, word ptr ds:WALK_IP	;@05B05
	mov	es, word ptr ds:WALK_SEG	;@05B09
	call	INSTR_LENGTH	;@05B0D
	mov	word ptr ds:INSTR_LEN, cx	;@05B10
	mov	word ptr ds:INSTR_TARGET, di	;@05B14
	mov	word ptr ds:INSTR_TARGET+2, es	;@05B18
	mov	word ptr ds:INSTR_KIND, ax	;@05B1C
	mov	si, word ptr ds:MAP_WORD	;@05B1F
	mov	es, word ptr ds:CODE_MAP_PTR+2	;@05B23
	mov	ax, word ptr ds:MAP_BIT	;@05B27
	mov	dx, word ptr ds:MAP_BITS_LEFT	;@05B2A
@@3:	or	word ptr es:[si], ax	;@05B2E
	shl	ax, 1	;@05B31
	dec	dx	;@05B33
	jne	@@4	;@05B34
	mov	ax, 1	;@05B36
	mov	dx, 10h	;@05B39
	add	si, 2	;@05B3C
	add	word ptr ds:MAP_WORD, 2	;@05B3F
@@4:	loop	@@3	;@05B44
	mov	word ptr ds:MAP_BIT, ax	;@05B46
	mov	word ptr ds:MAP_BITS_LEFT, dx	;@05B49
	mov	ax, word ptr ds:INSTR_KIND	;@05B4D
	cmp	ax, IK_INT	;@05B50
	je	@@8	;@05B53
	mov	word ptr ds:RET_BP_SET, 0	;@05B55
	and	ax, ax	;@05B5B
	jne	@@8	;@05B5D
@@5:	mov	ax, word ptr ds:INSTR_LEN	;@05B5F
	add	word ptr ds:WALK_IP, ax	;@05B62
	mov	ax, word ptr ds:WALK_IP	;@05B66
	cmp	ax, word ptr ds:WALK_END	;@05B69
	jae	@@6	;@05B6D
	jmp	short @@2	;@05B6F
@@6:	mov	si, word ptr ds:WALK_SP	;@05B71
	cmp	si, word ptr ds:BP_END	;@05B75
	je	@@7	;@05B79
	mov	es, word ptr ds:CODE_MAP_PTR+2	;@05B7B
	mov	si, word ptr es:[si]	;@05B7F
	add	word ptr ds:WALK_SP, 2	;@05B82
	mov	word ptr ds:RET_BP_SET, 0	;@05B87
	jmp	@@1	;@05B8D
@@7:	clc	;@05B90
	ret	;@05B91
@@8:	mov	bx, ax	;@05B92
	and	bx, 7Fh	;@05B94
	shl	bx, 1	;@05B97
	jmp	word ptr ds:WALK_HANDLERS[bx-2]	;@05B99

; the walk's handlers by instruction kind (WALK_HANDLERS): a return gets a BK_RETURN breakpoint
WALK_RETURN	label	near
	mov	al, BK_RETURN	;@05B9D
	call	ADD_BP_HERE	;@05B9F
	jmp	short @@5	;@05BA2

; a jump: an indirect one gets BK_INDIRECT_JUMP
WALK_JUMP	label	near
	test	ax, IK_INDIRECT	;@05BA4
	je	WALK_BRANCH	;@05BA7
@@9:	mov	al, BK_INDIRECT_JUMP	;@05BA9
	call	ADD_BP_HERE	;@05BAB
	jmp	short @@6	;@05BAE
@@10:	cmp	word ptr ds:INSTR_KIND, IK_BRANCH	;@05BB0
	je	@@12	;@05BB5
@@11:	mov	si, word ptr ds:INSTR_TARGET	;@05BB7
	jmp	@@1	;@05BBB
@@12:	mov	si, word ptr ds:INSTR_TARGET	;@05BBE
	call	MAP_POSITION	;@05BC2
	mov	es, word ptr ds:CODE_MAP_PTR+2	;@05BC5
	test	word ptr es:[bx], dx	;@05BC9
	jne	@@13	;@05BCC
	mov	bx, word ptr ds:MAP_WORD	;@05BCE
	mov	ax, word ptr ds:MAP_BIT	;@05BD2
	and	ax, word ptr es:[bx]	;@05BD5
	jne	@@11	;@05BD8
	sub	word ptr ds:WALK_SP, 2	;@05BDA
	mov	di, word ptr ds:WALK_SP	;@05BDF
	cmp	di, word ptr ds:BP_NEXT	;@05BE3
	jb	WALK_OVERFLOW	;@05BE7
	mov	ax, word ptr ds:INSTR_TARGET	;@05BE9
	stosw	;@05BEC
@@13:	jmp	@@5	;@05BED

; a walk too big for the code map, or the tables full
WALK_OVERFLOW	label	near
	call	RESTORE_BREAKPOINTS	;@05BF0
	stc	;@05BF3
	ret	;@05BF4

; a direct jump or a conditional one: its target followed when in the code walked (BK_LOOP
; when it is the start), otherwise given a BK_TARGET breakpoint when it has a code range
WALK_BRANCH	label	near
	mov	ax, word ptr ds:INSTR_TARGET+2	;@05BF5
	cmp	ax, word ptr ds:WALK_SEG	;@05BF8
	jne	@@14	;@05BFC
	mov	ax, word ptr ds:WALK_CS	;@05BFE
	mov	word ptr ds:INSTR_TARGET+2, ax	;@05C01
	mov	ax, word ptr ds:INSTR_TARGET	;@05C04
	cmp	ax, word ptr ds:WALK_START	;@05C07
	jb	@@14	;@05C0B
	je	@@16	;@05C0D
	cmp	ax, word ptr ds:WALK_END	;@05C0F
	jb	@@10	;@05C13
@@14:	push	word ptr ds:INSTR_TARGET+2	;@05C15
	push	word ptr ds:INSTR_TARGET	;@05C19
	push	ds	;@05C1D
	mov	ax, offset TARGET_RANGE	;@05C1E
	push	ax	;@05C21
	push	ds	;@05C22
	mov	ax, offset ASKED_RANGE_LEN	;@05C23
	push	ax	;@05C26
	call	REQUEST_RANGE	;@05C27
	or	ax, dx	;@05C2A
	jne	@@15	;@05C2C
	jmp	@@9	;@05C2E
@@15:	mov	al, BK_TARGET	;@05C31
	les	di, dword ptr ds:INSTR_TARGET	;@05C33
	call	ADD_BREAKPOINT	;@05C37
	cmp	word ptr ds:INSTR_KIND, IK_BRANCH	;@05C3A
	je	@@19	;@05C3F
	jmp	@@6	;@05C41
@@16:	mov	al, BK_LOOP	;@05C44
	les	di, dword ptr ds:INSTR_TARGET	;@05C46
	call	ADD_BREAKPOINT	;@05C4A
	mov	byte ptr ds:LOOP_PASSES, 1	;@05C4D
	mov	ax, word ptr ds:DBG_REGS.DR_IP	;@05C52
	cmp	ax, word ptr ds:STEP_RANGE	;@05C55
	jne	@@17	;@05C59
	mov	ax, word ptr ds:DBG_REGS.DR_CS	;@05C5B
	cmp	ax, word ptr ds:STEP_RANGE+2	;@05C5E
	jne	@@17	;@05C62
	dec	byte ptr ds:LOOP_PASSES	;@05C64
@@17:	jmp	@@10	;@05C68

; an interrupt: BK_INT, once
WALK_INT	label	near
	cmp	word ptr ds:RET_BP_SET, 0	;@05C6B
	jne	@@18	;@05C70
	mov	word ptr ds:RET_BP_SET, 1	;@05C72
	mov	al, BK_INT	;@05C78
	call	ADD_BP_HERE	;@05C7A
@@18:	jmp	@@5	;@05C7D

; a call: when stepping over calls (RUN_MODE 1) BK_CALL; an indirect one BK_INDIRECT_CALL; else
; BK_TARGET at the start of its target's code range (through an overlay stub), or BK_CALL
WALK_CALL	label	near
	cmp	word ptr [bp+RUN_MODE], 0	;@05C80
	jne	@@24	;@05C84
	test	ax, IK_INDIRECT	;@05C86
	je	@@20	;@05C89
	mov	al, BK_INDIRECT_CALL	;@05C8B
	call	ADD_BP_HERE	;@05C8D
@@19:	jmp	@@5	;@05C90
@@20:	les	di, dword ptr ds:INSTR_TARGET	;@05C93
	cmp	word ptr es:[OVL_STUB_INT], 3FCDh	;@05C97
	jne	@@22	;@05C9E
	mov	ax, word ptr es:[di+1]	;@05CA0
	cmp	byte ptr es:[di], 0EAh	;@05CA4
	je	@@21	;@05CA8
	mov	ax, word ptr es:[di+2]	;@05CAA
@@21:	mov	word ptr ds:INSTR_TARGET, ax	;@05CAE
@@22:	mov	ax, word ptr ds:INSTR_TARGET+2	;@05CB1
	cmp	ax, word ptr ds:WALK_SEG	;@05CB4
	jne	@@23	;@05CB8
	mov	ax, word ptr ds:WALK_CS	;@05CBA
	mov	word ptr ds:INSTR_TARGET+2, ax	;@05CBD
@@23:	push	word ptr ds:INSTR_TARGET+2	;@05CC0
	push	word ptr ds:INSTR_TARGET	;@05CC4
	push	ds	;@05CC8
	mov	ax, offset TARGET_RANGE	;@05CC9
	push	ax	;@05CCC
	push	ds	;@05CCD
	mov	ax, offset ASKED_RANGE_LEN	;@05CCE
	push	ax	;@05CD1
	call	REQUEST_RANGE	;@05CD2
	or	ax, dx	;@05CD5
	je	@@24	;@05CD7
	mov	al, BK_TARGET	;@05CD9
	les	di, dword ptr ds:TARGET_RANGE	;@05CDB
	call	ADD_BREAKPOINT	;@05CDF
	jmp	@@5	;@05CE2
@@24:	mov	al, BK_CALL	;@05CE5
	call	ADD_BP_HERE	;@05CE7
	jmp	@@5	;@05CEA

; data accesses: BK_DS, BK_ES, BK_STRING
WALK_DS	label	near
	mov	al, BK_DS	;@05CED
	call	ADD_BP_HERE	;@05CEF
	jmp	@@5	;@05CF2
WALK_ES	label	near
	mov	al, BK_ES	;@05CF5
	call	ADD_BP_HERE	;@05CF7
	jmp	@@5	;@05CFA
WALK_STRING	label	near
	mov	al, BK_STRING	;@05CFD
	call	ADD_BP_HERE	;@05CFF
	jmp	@@5	;@05D02

; MAP_POSITION: for offset SI of the code walked, its code map word (BX), bit (DX) and the
; bits left in the word (CX).
MAP_POSITION:	sub	si, word ptr ds:WALK_START	;@05D05
	mov	bx, si	;@05D09
	mov	cl, 4	;@05D0B
	shr	bx, cl	;@05D0D
	shl	bx, 1	;@05D0F
	add	bx, word ptr ds:CODE_MAP_PTR	;@05D11
	and	si, 0Fh	;@05D15
	shl	si, 1	;@05D18
	shl	si, 1	;@05D1A
	mov	dx, word ptr ds:MAP_BITS[si]	;@05D1C
	mov	cx, word ptr ds:MAP_BITS[si+BRK_ADDR+2]	;@05D20
	ret	;@05D24

; FOLLOW_ALIAS: ES moved to the code of an overlay stub segment (one that starts with INT 3Fh,
; OVL_STUB_INT); carry when the overlay is not loaded.
FOLLOW_ALIAS:	cmp	word ptr es:[OVL_STUB_INT], 3FCDh	;@05D25
	jne	@@1	;@05D2C
	cmp	word ptr es:[OVL_STUB_BUFSEG], 0	;@05D2E
	je	@@2	;@05D34
	mov	es, word ptr es:[OVL_STUB_BUFSEG]	;@05D36
@@1:	clc	;@05D3B
	ret	;@05D3C
@@2:	stc	;@05D3D
	ret	;@05D3E

; ADD_BP_HERE, ADD_BREAKPOINT: a breakpoint of kind AL put on WALK_IP, or on ES:DI, unless
; there is one (FIND_BREAKPOINT); a BK_LOOP one takes over the kind of one there (SHARED_KIND).
; When the table is full, DEBUG_RUN fails.
ADD_BP_HERE:	mov	di, word ptr ds:WALK_IP	;@05D3F
	mov	es, word ptr ds:WALK_SEG	;@05D43
ADD_BREAKPOINT:	cmp	al, BK_LOOP	;@05D47
	jne	@@1	;@05D49
	cmp	word ptr ds:SKIP_BP_ON, 0	;@05D4B
	je	@@1	;@05D50
	cmp	di, word ptr ds:STEP_RANGE	;@05D52
	jne	@@1	;@05D56
	mov	dx, es	;@05D58
	cmp	dx, word ptr ds:STEP_RANGE+2	;@05D5A
	je	@@3	;@05D5E
@@1:	call	FIND_BREAKPOINT	;@05D60
	je	@@4	;@05D63
	mov	bx, word ptr ds:BP_NEXT	;@05D65
	lea	dx, [bx+BRK_SIZE]	;@05D69
	cmp	dx, word ptr ds:WALK_SP	;@05D6C
	ja	@@7	;@05D70
	push	ds	;@05D72
	mov	ds, word ptr ds:BP_TABLE+2	;@05D73
	mov	word ptr [bx], di	;@05D77
	mov	word ptr [bx+BRK_ADDR+2], es	;@05D79
	mov	byte ptr [bx+BRK_FLAGS], al	;@05D7C
	call	FOLLOW_ALIAS	;@05D7F
	jb	@@2	;@05D82
	mov	al, byte ptr es:[di]	;@05D84
	mov	byte ptr [bx+BRK_BYTE], al	;@05D87
	mov	byte ptr es:[di], 0CCh	;@05D8A
@@2:	pop	ds	;@05D8E
	add	word ptr ds:BP_NEXT, BRK_SIZE	;@05D8F
	inc	word ptr ds:BP_COUNT	;@05D94
@@3:	ret	;@05D98
@@4:	cmp	al, BK_LOOP	;@05D99
	jne	@@3	;@05D9B
	mov	cx, word ptr ds:BP_COUNT	;@05D9D
	jcxz	@@3	;@05DA1
	push	ds	;@05DA3
	lds	si, dword ptr ds:BP_TABLE	;@05DA4
	mov	dx, es	;@05DA8
@@5:	cmp	di, word ptr [si]	;@05DAA
	jne	@@6	;@05DAC
	cmp	dx, word ptr [si+BRK_ADDR+2]	;@05DAE
	jne	@@6	;@05DB1
	mov	al, byte ptr [si+BRK_FLAGS]	;@05DB3
	mov	byte ptr [si+BRK_FLAGS], BK_LOOP	;@05DB6
	pop	ds	;@05DBA
	cmp	al, BK_LOOP	;@05DBB
	je	@@3	;@05DBD
	mov	byte ptr ds:SHARED_KIND, al	;@05DBF
	ret	;@05DC2
@@6:	add	si, 6	;@05DC3
	loop	@@5	;@05DC6
	pop	ds	;@05DC8
	ret	;@05DC9
@@7:	call	RESTORE_BREAKPOINTS	;@05DCA
	call	REMOVE_BREAKPOINTS	;@05DCD
	jmp	RUN_FAILED	;@05DD0

; RESTORE_BREAKPOINTS, CLEAR_BREAKPOINTS: the debugger's INT 3 breakpoints (BP_TABLE)
; put back to their original bytes.
RESTORE_BREAKPOINTS:	mov	cx, word ptr ds:BP_COUNT	;@05DD3
	jcxz	@@3	;@05DD7
	push	ds	;@05DD9
	lds	si, dword ptr ds:BP_TABLE	;@05DDA
@@1:	les	di, dword ptr [si+BRK_ADDR]	;@05DDE
	call	FOLLOW_ALIAS	;@05DE0
	jb	@@2	;@05DE3
	cmp	byte ptr es:[di], 0CCh	;@05DE5
	jne	@@2	;@05DE9
	mov	al, byte ptr [si+BRK_BYTE]	;@05DEB
	mov	byte ptr es:[di], al	;@05DEE
@@2:	add	si, BRK_SIZE	;@05DF1
	loop	@@1	;@05DF4
	pop	ds	;@05DF6
	mov	ax, word ptr ds:BP_TABLE	;@05DF7
	mov	word ptr ds:BP_NEXT, ax	;@05DFA
	mov	word ptr ds:BP_COUNT, 0	;@05DFD
@@3:	ret	;@05E03

; FIND_BREAKPOINT: ZF set when ES:DI has a breakpoint in BP_TABLE or in the caller's list (that
; entry then gets 2 in BRK_FLAGS).
FIND_BREAKPOINT:	push	es	;@05E04
	push	ds	;@05E05
	mov	dx, es	;@05E06
	mov	cx, word ptr ds:BP_COUNT	;@05E08
	jcxz	@@3	;@05E0C
	lds	si, dword ptr ds:BP_TABLE	;@05E0E
@@1:	cmp	di, word ptr [si]	;@05E12
	jne	@@2	;@05E14
	cmp	dx, word ptr [si+BRK_ADDR+2]	;@05E16
	je	@@7	;@05E19
@@2:	add	si, 6	;@05E1B
	loop	@@1	;@05E1E
@@3:	pop	ds	;@05E20
	push	ds	;@05E21
	mov	cx, word ptr [bp+RUN_BP_N]	;@05E22
	jcxz	@@6	;@05E25
	lds	si, dword ptr [bp+RUN_BP_ARG]	;@05E27
@@4:	cmp	byte ptr [si+BRK_FLAGS], 0	;@05E2A
	je	@@5	;@05E2E
	cmp	di, word ptr [si]	;@05E30
	jne	@@5	;@05E32
	cmp	dx, word ptr [si+BRK_ADDR+2]	;@05E34
	jne	@@5	;@05E37
	or	byte ptr [si+BRK_FLAGS], 2	;@05E39
	jmp	short @@7	;@05E3D
@@5:	add	si, 6	;@05E3F
	loop	@@4	;@05E42
@@6:	or	cl, 1	;@05E44
@@7:	pop	ds	;@05E47
	pop	es	;@05E48
	ret	;@05E49

; STEP_PAST_HIT: the instruction under the breakpoint hit (HIT_BP) stepped with its own byte,
; then the INT 3 put back.
STEP_PAST_HIT:	mov	si, word ptr ds:HIT_BP	;@05E4A
	mov	es, word ptr ds:BP_TABLE+2	;@05E4E
	les	di, dword ptr es:[si]	;@05E52
	call	FOLLOW_ALIAS	;@05E55
	jb	@@1	;@05E58
	cmp	byte ptr es:[di], 0CCh	;@05E5A
	jne	@@1	;@05E5E
	mov	al, byte ptr [si+BRK_BYTE]	;@05E60
	mov	byte ptr es:[di], al	;@05E63
	mov	word ptr ds:TEMP_BP_ON, 1	;@05E66
	call	STEP_ONE	;@05E6C
	mov	word ptr ds:TEMP_BP_ON, 0	;@05E6F
	mov	si, word ptr ds:HIT_BP	;@05E75
	mov	es, word ptr ds:BP_TABLE+2	;@05E79
	les	di, dword ptr [si]	;@05E7D
	mov	al, byte ptr es:[di]	;@05E7F
	mov	byte ptr [si+BRK_BYTE], al	;@05E82
	mov	byte ptr es:[di], 0CCh	;@05E85
@@1:	ret	;@05E89

; CHECK_BP_HIT: carry unless CS:IP has a breakpoint of BP_TABLE; then its byte is put back
; (not for BK_LOOP, BK_INDIRECT_CALL, BK_INDIRECT_JUMP) and its kind's handler run.
CHECK_BP_HIT:	mov	cx, word ptr ds:BP_COUNT	;@05E8A
	jcxz	@@3	;@05E8E
	mov	di, word ptr ds:BP_TABLE	;@05E90
	mov	es, word ptr ds:BP_TABLE+2	;@05E94
	mov	ax, word ptr ds:DBG_REGS.DR_IP	;@05E98
	mov	dx, word ptr ds:DBG_REGS.DR_CS	;@05E9B
@@1:	scasw	;@05E9F
	je	@@4	;@05EA0
@@2:	add	di, 4	;@05EA2
	loop	@@1	;@05EA5
@@3:	stc	;@05EA7
	ret	;@05EA8
@@4:	push	es	;@05EA9
	mov	es, word ptr es:[di]	;@05EAA
	call	FOLLOW_ALIAS	;@05EAD
	mov	bx, es	;@05EB0
	pop	es	;@05EB2
	jb	@@2	;@05EB3
	cmp	dx, bx	;@05EB5
	jne	@@2	;@05EB7
	mov	ax, word ptr es:[di]	;@05EB9
	mov	word ptr ds:CUR_SEG, ax	;@05EBC
	sub	di, 2	;@05EBF
	mov	word ptr ds:HIT_BP, di	;@05EC2
	mov	al, byte ptr es:[di+BRK_FLAGS]	;@05EC6
	cbw	;@05ECA
	mov	word ptr ds:HIT_KIND, ax	;@05ECB
	mov	bx, ax	;@05ECE
	cmp	al, BK_LOOP	;@05ED0
	je	RUN_BP_HANDLER	;@05ED2
	cmp	al, BK_INDIRECT_CALL	;@05ED4
	je	RUN_BP_HANDLER	;@05ED6
	cmp	al, BK_INDIRECT_JUMP	;@05ED8
	je	RUN_BP_HANDLER	;@05EDA
	push	ds	;@05EDC
	push	es	;@05EDD
	les	si, dword ptr es:[di]	;@05EDE
	call	FOLLOW_ALIAS	;@05EE1
	push	es	;@05EE4
	pop	ds	;@05EE5
	pop	es	;@05EE6
	jb	@@5	;@05EE7
	cmp	byte ptr [si], 0CCh	;@05EE9
	jne	@@5	;@05EEC
	mov	al, byte ptr es:[di+BRK_BYTE]	;@05EEE
	mov	byte ptr [si], al	;@05EF2
@@5:	pop	ds	;@05EF4

; RUN_BP_HANDLER: the handler of breakpoint kind BX (BP_HANDLERS). Each answers ZF set to run on
; (AL=0, or DX:AX=0 after REQUEST_2), or ZF clear with DX:AX request 1's nonzero answer for CS:IP
; (its code range in ASKED_RANGE): stopped if CS:IP is the range's start, else walked again.
RUN_BP_HANDLER:	shl	bx, 1	;@05EF5
	jmp	word ptr ds:BP_HANDLERS[bx]	;@05EF7

; the handlers by breakpoint kind (BP_HANDLERS): BK_LOOP, the start reached again
HIT_LOOP_START	label	near
	inc	byte ptr ds:LOOP_PASSES	;@05EFB
	mov	al, byte ptr ds:SHARED_KIND	;@05EFF
	cmp	al, 0FFh	;@05F02
	jne	@@2	;@05F04
	cmp	byte ptr ds:LOOP_PASSES, 2	;@05F06
	je	@@1	;@05F0B
	call	STEP_PAST_HIT	;@05F0D
	xor	al, al	;@05F10
	ret	;@05F12
@@1:	jmp	HIT_TARGET	;@05F13
@@2:	cbw	;@05F16
	mov	bx, ax	;@05F17
	push	word ptr ds:DBG_REGS.DR_IP	;@05F19
	call	RUN_BP_HANDLER	;@05F1D
	pop	bx	;@05F20
	push	ax	;@05F21
	push	dx	;@05F22
	pushf	;@05F23
	cmp	bx, word ptr ds:DBG_REGS.DR_IP	;@05F24
	jne	@@4	;@05F28
	mov	di, word ptr ds:HIT_BP	;@05F2A
	mov	es, word ptr ds:BP_TABLE+2	;@05F2E
	push	ds	;@05F32
	lds	si, dword ptr es:[di]	;@05F33
	cmp	byte ptr [si], 0CCh	;@05F36
	je	@@3	;@05F39
	mov	al, byte ptr [si]	;@05F3B
	mov	byte ptr [si], 0CCh	;@05F3D
	mov	byte ptr es:[di+BRK_BYTE], al	;@05F40
@@3:	pop	ds	;@05F44
	call	STEP_PAST_HIT	;@05F45
	mov	byte ptr ds:SHARED_KIND, 0FFh	;@05F48
@@4:	popf	;@05F4D
	pop	dx	;@05F4E
	pop	ax	;@05F4F
	mov	byte ptr ds:LOOP_PASSES, 1	;@05F50
	ret	;@05F55

; BK_INDIRECT_JUMP: the walk carried on from where it went, when that is in the code walked
HIT_INDIRECT_JUMP	label	near
	call	STEP_PAST_HIT	;@05F56
	mov	si, word ptr ds:DBG_REGS.DR_CS	;@05F59
	cmp	si, word ptr ds:WALK_SEG	;@05F5D
	jne	HIT_TARGET	;@05F61
	mov	si, word ptr ds:DBG_REGS.DR_IP	;@05F63
	cmp	si, word ptr ds:WALK_START	;@05F67
	jb	HIT_TARGET	;@05F6B
	cmp	si, word ptr ds:WALK_END	;@05F6D
	jae	HIT_TARGET	;@05F71
	call	MAP_POSITION	;@05F73
	mov	es, word ptr ds:CODE_MAP_PTR+2	;@05F76
	test	word ptr es:[bx], dx	;@05F7A
	jne	@@5	;@05F7D
	mov	si, word ptr ds:DBG_REGS.DR_IP	;@05F7F
	call	WALK_FROM	;@05F83
@@5:	xor	al, al	;@05F86
	ret	;@05F88

; BK_INDIRECT_CALL, BK_RETURN: stepped; then the code range of where it went asked for (HIT_TARGET)
HIT_INDIRECT_CALL	label	near
	call	STEP_PAST_HIT	;@05F89
	jmp	short HIT_TARGET	;@05F8C
HIT_RETURN	label	near
	mov	word ptr ds:TEMP_BP_ON, 1	;@05F8E
	call	STEP_ONE	;@05F94
	mov	word ptr ds:TEMP_BP_ON, 0	;@05F97
	cmp	word ptr [bp+RUN_MODE], 1	;@05F9D
	jne	HIT_TARGET	;@05FA1
	mov	word ptr [bp+RUN_MODE], 0	;@05FA3

; BK_TARGET: the code range of CS:IP asked for (request 1): DX:AX, or 0 after REQUEST_2
HIT_TARGET	label	near
	push	word ptr ds:CUR_SEG	;@05FA8
	push	word ptr ds:DBG_REGS.DR_IP	;@05FAC
	push	ds	;@05FB0
	mov	ax, offset ASKED_RANGE	;@05FB1
	push	ax	;@05FB4
	push	ds	;@05FB5
	mov	ax, offset ASKED_RANGE_LEN	;@05FB6
	push	ax	;@05FB9
	call	REQUEST_RANGE	;@05FBA
	cmp	word ptr ds:HIT_KIND, BK_INDIRECT_CALL	;@05FBD
	jne	@@6	;@05FC2
	mov	bx, ax	;@05FC4
	or	bx, dx	;@05FC6
	je	HIT_CALL_OR_INT	;@05FC8
@@6:	push	ax	;@05FCA
	push	dx	;@05FCB
	call	RESTORE_BREAKPOINTS	;@05FCC
	pop	dx	;@05FCF
	pop	ax	;@05FD0
	mov	bx, ax	;@05FD1
	or	bx, dx	;@05FD3
	jne	@@7	;@05FD5
	call	REQUEST_2	;@05FD7
	xor	ax, ax	;@05FDA
	xor	dx, dx	;@05FDC
@@7:	ret	;@05FDE

; BK_DS, BK_STRING, BK_ES: run on unless the access is below 50h or to A000h..BFFFh
HIT_DS_ACCESS	label	near
	mov	ax, word ptr ds:DBG_REGS.DR_DS	;@05FDF
@@8:	push	ax	;@05FE2
	mov	di, word ptr ds:HIT_BP	;@05FE3
	push	ds	;@05FE7
	mov	ds, word ptr ds:BP_TABLE+2	;@05FE8
	les	si, dword ptr [di]	;@05FEC
	call	FOLLOW_ALIAS	;@05FEE
	cmp	byte ptr es:[si], 0CCh	;@05FF1
	jne	@@9	;@05FF5
	mov	al, byte ptr [di+BRK_BYTE]	;@05FF7
	mov	byte ptr es:[si], al	;@05FFA
@@9:	pop	ds	;@05FFD
	pop	ax	;@05FFE
	cmp	ax, 50h	;@05FFF
	jb	HIT_CALL_OR_INT	;@06002
	cmp	ax, 0A000h	;@06004
	jb	@@10	;@06007
	cmp	ax, 0C000h	;@06009
	jb	HIT_CALL_OR_INT	;@0600C
@@10:	xor	al, al	;@0600E
	ret	;@06010
HIT_STRING_ACCESS	label	near
	mov	ax, word ptr ds:DBG_REGS.DR_DS	;@06011
	cmp	ax, 0A000h	;@06014
	jae	@@8	;@06017
	cmp	ax, 50h	;@06019
	jb	@@8	;@0601C
HIT_ES_ACCESS	label	near
	mov	ax, word ptr ds:DBG_REGS.DR_ES	;@0601E
	jmp	short @@8	;@06021

; BK_CALL, BK_INT (and a data access outside): the first time, REQUEST_2 and the data
; breakpoints and these taken out
HIT_CALL_OR_INT	label	near
	cmp	word ptr ds:LEFT_RANGE, 0	;@06023
	jne	@@13	;@06028
	call	REQUEST_2	;@0602A
	mov	word ptr ds:LEFT_RANGE, 1	;@0602D
	mov	cx, word ptr ds:BP_COUNT	;@06033
	push	ds	;@06037
	lds	si, dword ptr ds:BP_TABLE	;@06038
@@11:	cmp	byte ptr [si+BRK_FLAGS], BK_INT	;@0603C
	ja	@@12	;@06040
	les	di, dword ptr [si]	;@06042
	cmp	byte ptr es:[di], 0CCh	;@06044
	jne	@@12	;@06048
	mov	al, byte ptr [si+BRK_BYTE]	;@0604A
	mov	byte ptr es:[di], al	;@0604D
@@12:	add	si, 6	;@06050
	loop	@@11	;@06053
	pop	ds	;@06055
@@13:	xor	al, al	;@06056
	ret	;@06058
CLEAR_BREAKPOINTS:	mov	cx, word ptr ds:BP_COUNT	;@06059
	jcxz	@@3	;@0605D
	push	ds	;@0605F
	lds	si, dword ptr ds:BP_TABLE	;@06060
@@1:	les	di, dword ptr [si+BRK_ADDR]	;@06064
	cmp	byte ptr es:[di], 0CCh	;@06066
	jne	@@2	;@0606A
	mov	al, byte ptr [si+BRK_BYTE]	;@0606C
	mov	byte ptr es:[di], al	;@0606F
@@2:	add	si, BRK_SIZE	;@06072
	loop	@@1	;@06075
	pop	ds	;@06077
@@3:	ret	;@06078

; RETURN_TO_DEBUGGER: the debugger's stack and data restored and control given back.
RETURN_TO_DEBUGGER:	push	bp	;@06079
	mov	bp, sp	;@0607A
	push	si	;@0607C
	push	di	;@0607D
	mov	dx, word ptr [bp+6]	;@0607E
	cli	;@06081
	mov	ss, word ptr ds:DBG_SS	;@06082
	mov	sp, word ptr ds:DBG_SP	;@06086
	sti	;@0608A
	mov	bp, word ptr ds:DBG_BP	;@0608B
	mov	ds, word ptr ds:DATA_SEG	;@0608F
	push	dx	;@06093
	call	CHECK_DEBUG_VECTORS	;@06094
	call	SAVE_VECTOR_TABLE	;@06097
	call	REMOVE_BREAKPOINTS	;@0609A
	call	RESTORE_BREAKPOINTS	;@0609D
	xor	ax, ax	;@060A0
	pop	dx	;@060A2
	xor	dh, dh	;@060A3
	cmp	byte ptr ds:STOP_FLAGS, 0	;@060A5
	je	@@1	;@060AA
	mov	dx, ax	;@060AC
	dec	ax	;@060AE
@@1:	jmp	RETURN_RESULT	;@060AF

; SET_STEP_RANGE: STEP_RANGE and STOP_SEG from the range request 1 answered (ASKED_RANGE).
SET_STEP_RANGE:	les	ax, dword ptr ds:ASKED_RANGE	;@060B2
	mov	word ptr ds:STEP_RANGE, ax	;@060B6
	mov	word ptr ds:STEP_RANGE+2, es	;@060B9
	mov	word ptr ds:STOP_SEG, es	;@060BD
	call	FOLLOW_ALIAS	;@060C1
	jb	@@1	;@060C4
	mov	word ptr ds:STEP_RANGE+2, es	;@060C6
@@1:	mov	ax, word ptr ds:ASKED_RANGE_LEN	;@060CA
	mov	word ptr ds:STEP_RANGE_LEN, ax	;@060CD
	ret	;@060D0
LIST_BP_ADDR	dd	0	; PLANT_LIST_BPS: the breakpoint being planted	;@060D1

; PLANT_LIST_BPS: the caller's breakpoints (DEBUG_RUN's list) planted, BRK_FLAGS 1 for each
; one placed; one at CS:IP is left out: in the caller's RUN_MODE 2 it is put back after the
; first step (SKIP_BP_ON, SKIP_BP_BYTE), otherwise it is not placed at all (BRK_FLAGS 0).
PLANT_LIST_BPS:	mov	word ptr ds:SKIP_BP_ON, 0	;@060D5
	mov	cx, word ptr [bp+RUN_BP_N]	;@060DB
	mov	word ptr ds:RUN_BP_COUNT, cx	;@060DE
	jcxz	@@2	;@060E2
	les	bx, dword ptr [bp+RUN_BP_ARG]	;@060E4
	mov	word ptr ds:RUN_BP_LIST, bx	;@060E7
	mov	word ptr ds:RUN_BP_LIST+2, es	;@060EB
@@1:	push	cx	;@060EF
	push	bx	;@060F0
	push	es	;@060F1
	mov	ax, word ptr es:[bx+BRK_ADDR]	;@060F2
	mov	word ptr cs:LIST_BP_ADDR, ax	;@060F5
	mov	ax, word ptr es:[bx+BRK_ADDR+2]	;@060F9
	mov	word ptr cs:LIST_BP_ADDR+2, ax	;@060FD
	mov	ax, word ptr cs:LIST_BP_ADDR	;@06101
	cmp	ax, word ptr ds:DBG_REGS.DR_IP	;@06105
	jne	@@3	;@06109
	push	es	;@0610B
	mov	es, word ptr cs:LIST_BP_ADDR+2	;@0610C
	call	FOLLOW_ALIAS	;@06111
	mov	ax, es	;@06114
	pop	es	;@06116
	jb	@@3	;@06117
	cmp	ax, word ptr ds:DBG_REGS.DR_CS	;@06119
	jne	@@3	;@0611D
	xor	al, al	;@0611F
	cmp	word ptr [bp+RUN_MODE], 2	;@06121
	jne	@@6	;@06125
	cmp	word ptr ds:SKIP_BP_ON, 0	;@06127
	jne	@@6	;@0612C
	pop	es	;@0612E
	pop	bx	;@0612F
	push	bx	;@06130
	push	es	;@06131
	mov	word ptr ds:SKIP_BP_ON, 1	;@06132
	lea	ax, [bx+BRK_BYTE]	;@06138
	mov	word ptr ds:SKIP_BP_BYTE, ax	;@0613B
	mov	word ptr ds:SKIP_BP_BYTE+2, es	;@0613E
	les	di, dword ptr cs:LIST_BP_ADDR	;@06142
	jmp	short @@5	;@06147
@@2:	jmp	short @@7	;@06149
@@3:	les	di, dword ptr cs:LIST_BP_ADDR	;@0614B
	push	es	;@06150
	call	FOLLOW_ALIAS	;@06151
	jb	@@4	;@06154
	mov	ah, byte ptr es:[di]	;@06156
	mov	byte ptr es:[di], 0CCh	;@06159
@@4:	pop	es	;@0615D
@@5:	mov	al, 1	;@0615E
	mov	dx, es	;@06160
@@6:	pop	es	;@06162
	pop	bx	;@06163
	mov	byte ptr es:[bx+BRK_FLAGS], al	;@06164
	mov	byte ptr es:[bx+BRK_BYTE], ah	;@06168
	pop	cx	;@0616C
	add	bx, 6	;@0616D
	dec	cx	;@06170
	je	@@7	;@06171
	jmp	@@1	;@06173
@@7:	ret	;@06176

; REMOVE_BREAKPOINTS: the breakpoints of the caller's list taken out.
REMOVE_BREAKPOINTS:	mov	cx, word ptr [bp+RUN_BP_N]	;@06177
	jcxz	@@3	;@0617A
	push	ds	;@0617C
	lds	si, dword ptr [bp+RUN_BP_ARG]	;@0617D
@@1:	cmp	byte ptr [si+BRK_FLAGS], 0	;@06180
	je	@@2	;@06184
	mov	di, word ptr [si+BRK_ADDR]	;@06186
	mov	es, word ptr [si+BRK_ADDR+2]	;@06188
	call	FOLLOW_ALIAS	;@0618B
	cmp	byte ptr es:[di], 0CCh	;@0618E
	jne	@@2	;@06192
	mov	al, byte ptr [si+BRK_BYTE]	;@06194
	mov	byte ptr es:[di], al	;@06197
@@2:	add	si, BRK_SIZE	;@0619A
	loop	@@1	;@0619D
	pop	ds	;@0619F
@@3:	ret	;@061A0

; INSTR_LENGTH: the instruction at ES:DI looked up in OPCODE_TABLE: CX its length with its
; prefixes, AX its kind (IK_), ES:DI where a jump or call goes.
INSTR_LENGTH:	xor	dx, dx	;@061A1
	mov	word ptr ds:PREFIX_KIND, dx	;@061A3
@@1:	mov	bx, word ptr es:[di]	;@061A7
	mov	si, offset OPCODE_TABLE	;@061AA
	mov	cx, 78	;@061AD
@@2:	lodsw	;@061B0
	and	ax, bx	;@061B1
	cmp	ax, word ptr [si]	;@061B3
	je	@@3	;@061B5
	add	si, size OPCODE_ENTRY-2	;@061B7
	loop	@@2	;@061BA
	mov	cx, 1	;@061BC
	xor	ax, ax	;@061BF
	ret	;@061C1
@@3:	mov	cl, byte ptr [si+OPC_LEN-OPC_VALUE]	;@061C2
	xor	ch, ch	;@061C5
	mov	al, byte ptr [si+OPC_KIND-OPC_VALUE]	;@061C7
	xor	ah, ah	;@061CA
	and	cl, cl	;@061CC
	jle	@@4	;@061CE
	add	cx, dx	;@061D0
LEN_DONE	label	near
	ret	;@061D2
@@4:	je	LEN_PREFIX	;@061D3
	dec	ch	;@061D5
	mov	si, cx	;@061D7
	neg	si	;@061D9
	add	si, offset LEN_HANDLERS	;@061DB
	jmp	word ptr cs:[si]	;@061DF
LEN_HANDLERS	dw	offset LEN_PREFIX	;@061E2
	dw	offset LEN_REL8	;@061E4
	dw	offset LEN_REL16	;@061E6
	dw	offset LEN_FAR_PTR	;@061E8
	dw	offset LEN_DONE	;@061EA
	dw	offset LEN_DONE	;@061EC
	dw	offset LEN_MODRM	;@061EE
	dw	offset LEN_MODRM_IMM8	;@061F0
	dw	offset LEN_ACC_IMM	;@061F2
	dw	offset LEN_PUSH_IMM	;@061F4
	dw	offset LEN_MOV_IMM	;@061F6
	dw	offset LEN_MODRM_IMM	;@061F8
	dw	offset LEN_GROUP1	;@061FA
	dw	offset LEN_IMUL_IMM	;@061FC
	dw	offset LEN_ESC_INT	;@061FE
	dw	offset LEN_STRING_ES	;@06200
	dw	offset LEN_STRING_DS	;@06202
	dw	offset LEN_STRING_MOVE	;@06204
	dw	offset LEN_ESC_SEG_INT	;@06206
	dw	offset LEN_MOFFS	;@06208

; LEN_HANDLERS' routines (CX = the prefix bytes so far in DX): a prefix (CS: and ES: noted in
; PREFIX_KIND; the third compare tests 26h again, so it never matches)
LEN_PREFIX	label	near
	mov	al, byte ptr es:[di]	;@0620A
	inc	di	;@0620D
	inc	dx	;@0620E
	cmp	al, 26h	;@0620F
	je	@@6	;@06211
	cmp	al, 2Eh	;@06213
	je	@@5	;@06215
	cmp	al, 26h	;@06217
	jne	@@1	;@06219
@@5:	mov	word ptr ds:PREFIX_KIND, 0FFFFh	;@0621B
	jmp	short @@1	;@06221
@@6:	mov	word ptr ds:PREFIX_KIND, IK_ES	;@06223
	jmp	@@1	;@06229
LEN_REL8	label	near
	mov	bx, ax	;@0622C
	mov	al, byte ptr es:[di+1]	;@0622E
	cbw	;@06232
	xchg	bx, ax	;@06233
	lea	di, [bx+di+2]	;@06234
	mov	cx, 2	;@06237
	add	cx, dx	;@0623A
	ret	;@0623C
LEN_REL16	label	near
	mov	bx, word ptr es:[di+1]	;@0623D
	lea	di, [bx+di+3]	;@06241
	mov	cx, 3	;@06244
	add	cx, dx	;@06247
	ret	;@06249
LEN_FAR_PTR	label	near
	les	di, dword ptr es:[di+1]	;@0624A
	mov	cx, 5	;@0624E
	add	cx, dx	;@06251
	ret	;@06253
LEN_ESC_SEG_INT	label	near
	inc	di	;@06254
	inc	dx	;@06255
	mov	bl, byte ptr es:[di+1]	;@06256
	and	bl, 0F0h	;@0625A
	cmp	bl, 20h	;@0625D
	jne	LEN_ESC_INT	;@06260
	inc	dx	;@06262
	add	cx, dx	;@06263
	ret	;@06265
LEN_ESC_INT	label	near
	inc	di	;@06266
	jmp	short LEN_MODRM_IMM8	;@06267
LEN_IMUL_IMM	label	near
	test	byte ptr es:[di], 2	;@06269
	jne	LEN_MODRM_IMM8	;@0626D
	inc	dx	;@0626F
	jmp	short LEN_MODRM_IMM8	;@06270
LEN_GROUP1	label	near
	test	byte ptr es:[di], 2	;@06272
	jne	LEN_MODRM_IMM8	;@06276
LEN_MODRM_IMM	label	near
	inc	dx	;@06278
	test	byte ptr es:[di], 1	;@06279
	je	LEN_MODRM	;@0627D
LEN_MODRM_IMM8	label	near
	inc	dx	;@0627F

; the instructions with a ModR/M byte: their length, and IK_DS or IK_ES when they reach memory
LEN_MODRM	label	near
	and	ax, ax	;@06280
	jne	@@8	;@06282
	mov	cx, word ptr ds:PREFIX_KIND	;@06284
	and	cx, cx	;@06288
	jl	@@8	;@0628A
	mov	bl, byte ptr es:[di+1]	;@0628C
	cmp	bl, 0C0h	;@06290
	jae	@@8	;@06293
	jcxz	@@7	;@06295
	or	ax, cx	;@06297
	jmp	short @@8	;@06299
@@7:	and	bl, 0C7h	;@0629B
	cmp	bl, 6	;@0629E
	je	@@8	;@062A1
	and	bl, 7	;@062A3
	cmp	bl, 2	;@062A6
	je	@@8	;@062A9
	cmp	bl, 3	;@062AB
	je	@@8	;@062AE
	cmp	bl, 6	;@062B0
	je	@@8	;@062B3
	or	ax, IK_DS	;@062B5
@@8:	mov	bl, byte ptr es:[di+1]	;@062B8
	and	bl, 0C7h	;@062BC
	mov	cx, 2	;@062BF
	cmp	bl, 0C0h	;@062C2
	jae	@@9	;@062C5
	mov	cx, 4	;@062C7
	cmp	bl, 80h	;@062CA
	jae	@@9	;@062CD
	cmp	bl, 6	;@062CF
	je	@@9	;@062D2
	dec	cx	;@062D4
	cmp	bl, 40h	;@062D5
	jae	@@9	;@062D8
	dec	cx	;@062DA
@@9:	add	cx, dx	;@062DB
	ret	;@062DD
LEN_ACC_IMM	label	near
	mov	cx, 2	;@062DE
	test	byte ptr es:[di], 1	;@062E1
	je	@@10	;@062E5
	inc	cx	;@062E7
@@10:	ret	;@062E8
LEN_PUSH_IMM	label	near
	mov	cx, 2	;@062E9
	test	byte ptr es:[di], 2	;@062EC
	jne	@@11	;@062F0
	inc	cx	;@062F2
@@11:	ret	;@062F3
LEN_MOV_IMM	label	near
	mov	cx, 2	;@062F4
	test	byte ptr es:[di], 8	;@062F7
	je	@@12	;@062FB
	inc	cx	;@062FD
@@12:	ret	;@062FE

; the string instructions and MOV AL/AX with a direct address
LEN_STRING_ES	label	near
	mov	ax, IK_ES	;@062FF
	mov	cx, dx	;@06302
	inc	cx	;@06304
	ret	;@06305
LEN_STRING_DS	label	near
	mov	cx, 1	;@06306
	jmp	short @@13	;@06309
LEN_MOFFS	label	near
	mov	cx, 3	;@0630B
@@13:	mov	ax, word ptr ds:PREFIX_KIND	;@0630E
	cmp	ax, IK_ES	;@06311
	je	LEN_STRING_ES	;@06314
	inc	ax	;@06316
	je	@@14	;@06317
	mov	ax, IK_DS	;@06319
@@14:	add	cx, dx	;@0631C
	ret	;@0631E
LEN_STRING_MOVE	label	near
	mov	ax, word ptr ds:PREFIX_KIND	;@0631F
	cmp	ax, IK_ES	;@06322
	je	LEN_STRING_ES	;@06325
	inc	ax	;@06327
	je	LEN_STRING_ES	;@06328
	mov	ax, IK_STRING	;@0632A
	mov	cx, dx	;@0632D
	inc	cx	;@0632F
	ret	;@06330

; STEP_ONE: one instruction of the program stepped: traced (INT 1), or for INT 34h..3Eh (the
; 8087 emulator's) run to an INT 3 put after it.
STEP_ONE:	les	di, dword ptr ds:DBG_REGS.DR_IP	;@06331
	cmp	byte ptr es:[di], 0CDh	;@06335
	je	@@2	;@06339
@@1:	call	HOOK_INT1	;@0633B
	call	STEP_INSTRUCTION	;@0633E
	call	UNHOOK_INT1	;@06341
	ret	;@06344
@@2:	cmp	byte ptr es:[di+1], 34h	;@06345
	jb	@@1	;@0634A
	cmp	byte ptr es:[di+1], 3Eh	;@0634C
	ja	@@1	;@06351
	call	INSTR_LENGTH	;@06353
	les	di, dword ptr ds:DBG_REGS.DR_IP	;@06356
	add	di, cx	;@0635A
	push	word ptr es:[di]	;@0635C
	push	es	;@0635F
	push	di	;@06360
	mov	byte ptr es:[di], 0CCh	;@06361
	call	REQUEST_2	;@06365
	call	SWITCH_TO_PROGRAM	;@06368
	push	cs	;@0636B
	call	ENTER_FROM_PACKET	;@0636C
	nop	;@0636F
	call	SWITCH_TO_LOADER	;@06370
	pop	di	;@06373
	pop	es	;@06374
	pop	ax	;@06375
	mov	byte ptr es:[di], al	;@06376
	ret	;@06379

; STEP_INSTRUCTION: one instruction stepped: INT 3 skipped; PUSHF, POPF, IRET and INT nn done here;
; any other traced (TF, TRAP_MODE 1). After a traced instruction, IRET or INT nn: in an overlay
; stub its JMP FAR is followed (CUR_SEG the stub) or its INT 3Fh run, else CUR_SEG = CS through
; CALL_USER_HOOK.
STEP_INSTRUCTION:	les	di, dword ptr ds:DBG_REGS.DR_IP	;@0637A
	mov	al, byte ptr es:[di]	;@0637E
	cmp	al, 0CCh	;@06381
	je	@@2	;@06383
	cmp	al, 0CFh	;@06385
	je	@@3	;@06387
	cmp	al, 9Ch	;@06389
	je	@@4	;@0638B
	cmp	al, 9Dh	;@0638D
	je	@@5	;@0638F
	cmp	al, 0CDh	;@06391
	je	@@1	;@06393
	or	word ptr ds:DBG_REGS.DR_FLAGS, 100h	;@06395
	push	word ptr ds:TRAP_MODE	;@0639B
	mov	word ptr ds:TRAP_MODE, 1	;@0639F
	push	cs	;@063A5
	call	ENTER_FROM_PACKET	;@063A6
	nop	;@063A9
	pop	word ptr ds:TRAP_MODE	;@063AA
	inc	word ptr ds:DBG_REGS.DR_IP	;@063AE
	jmp	@@8	;@063B2
@@1:	jmp	short @@6	;@063B5
@@2:	inc	word ptr ds:DBG_REGS.DR_IP	;@063B7
	ret	;@063BB
@@3:	mov	es, word ptr ds:DBG_REGS.DR_SS	;@063BC
	mov	bx, word ptr ds:DBG_REGS.DR_SP	;@063C0
	mov	ax, word ptr es:[bx]	;@063C4
	mov	cx, word ptr es:[bx+2]	;@063C7
	mov	dx, word ptr es:[bx+4]	;@063CB
	mov	word ptr ds:DBG_REGS.DR_IP, ax	;@063CF
	mov	word ptr ds:DBG_REGS.DR_CS, cx	;@063D2
	mov	word ptr ds:DBG_REGS.DR_FLAGS, dx	;@063D6
	add	word ptr ds:DBG_REGS.DR_SP, 6	;@063DA
	jmp	short @@8	;@063DF
@@4:	sub	word ptr ds:DBG_REGS.DR_SP, 2	;@063E1
	mov	bx, word ptr ds:DBG_REGS.DR_SP	;@063E6
	mov	es, word ptr ds:DBG_REGS.DR_SS	;@063EA
	mov	ax, word ptr ds:DBG_REGS.DR_FLAGS	;@063EE
	mov	word ptr es:[bx], ax	;@063F1
	inc	word ptr ds:DBG_REGS.DR_IP	;@063F4
	ret	;@063F8
@@5:	mov	bx, word ptr ds:DBG_REGS.DR_SP	;@063F9
	mov	es, word ptr ds:DBG_REGS.DR_SS	;@063FD
	mov	ax, word ptr es:[bx]	;@06401
	and	ax, 0FEFFh	;@06404
	mov	word ptr ds:DBG_REGS.DR_FLAGS, ax	;@06407
	add	word ptr ds:DBG_REGS.DR_SP, 2	;@0640A
	inc	word ptr ds:DBG_REGS.DR_IP	;@0640F
	ret	;@06413
@@6:	mov	bl, byte ptr es:[di+1]	;@06414
	xor	bh, bh	;@06418
	shl	bx, 1	;@0641A
	shl	bx, 1	;@0641C
	add	word ptr ds:DBG_REGS.DR_IP, 2	;@0641E
	sub	word ptr ds:DBG_REGS.DR_SP, 6	;@06423
	mov	di, word ptr ds:DBG_REGS.DR_SP	;@06428
	mov	es, word ptr ds:DBG_REGS.DR_SS	;@0642C
	mov	ax, word ptr ds:DBG_REGS.DR_IP	;@06430
	stosw	;@06433
	mov	ax, word ptr ds:DBG_REGS.DR_CS	;@06434
	stosw	;@06437
	mov	ax, word ptr ds:DBG_REGS.DR_FLAGS	;@06438
	stosw	;@0643B
	push	ds	;@0643C
	add	bx, offset SAVED_VECTORS	;@0643D
	test	byte ptr ds:STOP_FLAGS, 80h	;@06441
	je	@@7	;@06446
	xor	ax, ax	;@06448
	mov	ds, ax	;@0644A
	sub	bx, offset SAVED_VECTORS	;@0644C
@@7:	mov	ax, word ptr [bx]	;@06450
	mov	dx, word ptr [bx+2]	;@06452
	pop	ds	;@06455
	mov	word ptr ds:DBG_REGS.DR_IP, ax	;@06456
	mov	word ptr ds:DBG_REGS.DR_CS, dx	;@06459
@@8:	les	di, dword ptr ds:DBG_REGS.DR_IP	;@0645D
	cmp	word ptr es:[OVL_STUB_INT], 3FCDh	;@06461
	je	@@9	;@06468
	mov	ax, es	;@0646A
	call	CALL_USER_HOOK	;@0646C
	mov	word ptr ds:CUR_SEG, ax	;@0646F
	ret	;@06472
@@9:	test	byte ptr ds:STOP_FLAGS, 80h	;@06473
	jne	@@11	;@06478
	cmp	word ptr es:[di], 3FCDh	;@0647A
	je	@@10	;@0647F
	cmp	byte ptr es:[di], 0EAh	;@06481
	jne	@@11	;@06485
	mov	word ptr ds:CUR_SEG, es	;@06487
	les	ax, dword ptr es:[di+1]	;@0648B
	mov	word ptr ds:DBG_REGS.DR_IP, ax	;@0648F
	mov	word ptr ds:DBG_REGS.DR_CS, es	;@06492
	ret	;@06496
@@10:	call	UNHOOK_INT1	;@06497
	call	SWITCH_TO_PROGRAM	;@0649A
	push	cs	;@0649D
	call	ENTER_FROM_PACKET	;@0649E
	nop	;@064A1
	call	SWITCH_TO_LOADER	;@064A2
	call	HOOK_INT1	;@064A5
	cmp	word ptr ds:TEMP_BP_BYTE, -1	;@064A8
	je	@@11	;@064AD
	les	di, dword ptr ds:TEMP_BP_ADDR	;@064AF
	cmp	byte ptr es:[di], 0CCh	;@064B3
	jne	@@11	;@064B7
	mov	al, byte ptr ds:TEMP_BP_BYTE	;@064B9
	stosb	;@064BC
@@11:	ret	;@064BD
; SWITCH_TO_PROGRAM, SWITCH_TO_LOADER: the program's PSP made current, its vectors and the
; debugger's swapped in, and back (DEBUG_RUN, STEP_ONE)
SWITCH_TO_PROGRAM	label	near
@@12:	mov	ah, 51h	;@064BE
	int	21h	;@064C0
	mov	word ptr ds:OWN_PSP, bx	;@064C2
	mov	es, bx	;@064C6
	mov	ax, word ptr ds:PARENT_STACK	;@064C8
	mov	word ptr es:[PSP_STACK], ax	;@064CB
	mov	ax, word ptr ds:PARENT_STACK+2	;@064CF
	mov	word ptr es:[PSP_STACK+2], ax	;@064D2
	mov	bx, word ptr ds:DEBUGGEE_PSP	;@064D6
	mov	ah, 50h	;@064DA
	int	21h	;@064DC
	cli	;@064DE
	call	SAVE_VECTOR_TABLE	;@064DF
	call	SAVE_DEBUG_VECTORS	;@064E2
	mov	word ptr ds:TRAP_MODE, 3	;@064E5
	ret	;@064EB
SWITCH_TO_LOADER	label	near
@@13:	call	CHECK_DEBUG_VECTORS	;@064EC
	call	SAVE_VECTOR_TABLE	;@064EF
	mov	word ptr ds:TRAP_MODE, 0	;@064F2
	sti	;@064F8
	mov	ah, 51h	;@064F9
	int	21h	;@064FB
	mov	word ptr ds:DEBUGGEE_PSP, bx	;@064FD
	mov	bx, word ptr ds:OWN_PSP	;@06501
	mov	ah, 50h	;@06505
	int	21h	;@06507
	ret	;@06509

; SAVE_VECTOR_TABLE: the real-mode interrupt vectors swapped with SAVED_VECTORS.
SAVE_VECTOR_TABLE:	mov	dx, ds	;@0650A
	xor	ax, ax	;@0650C
	mov	bx, sp	;@0650E
	sub	sp, 401h	;@06510
	and	sp, -2	;@06514
	mov	ds, ax	;@06517
	mov	si, ax	;@06519
	push	ss	;@0651B
	pop	es	;@0651C
	mov	di, sp	;@0651D
	mov	cx, 200h	;@0651F
	rep movsw	;@06522
	nop	;@06524
	mov	ds, dx	;@06525
	mov	si, offset SAVED_VECTORS	;@06527
	mov	es, ax	;@0652A
	mov	di, ax	;@0652C
	mov	cx, 200h	;@0652E
	rep movsw	;@06531
	mov	si, sp	;@06533
	push	ss	;@06535
	pop	ds	;@06536
	mov	di, offset SAVED_VECTORS	;@06537
	mov	es, dx	;@0653A
	mov	cx, 200h	;@0653C
	rep movsw	;@0653F
	mov	es, dx	;@06541
	mov	ds, dx	;@06543
	mov	sp, bx	;@06545
	ret	;@06547

; SAVE_DEBUG_VECTORS, CHECK_DEBUG_VECTORS: the five vectors of VECTOR_HOOKS saved and pointed at
; their S686 handlers, and put back, except one the program has since pointed at or above its PSP.
SAVE_DEBUG_VECTORS:	push	ds	;@06548
	mov	ax, S686	;@06549
	mov	ds, ax	;@0654C
	xor	ax, ax	;@0654E
	mov	es, ax	;@06550
	mov	si, offset VECTOR_HOOKS	;@06552
	mov	cx, 5	;@06555
@@1:	lodsw	;@06558
	mov	di, ax	;@06559
	mov	ax, word ptr es:[di]	;@0655B
	mov	word ptr [si], ax	;@0655E
	mov	ax, word ptr es:[di+2]	;@06560
	mov	word ptr [si+2], ax	;@06564
	add	si, 4	;@06567
	movsw	;@0656A
	mov	ax, S686	;@0656B
	stosw	;@0656E
	loop	@@1	;@0656F
	pop	ds	;@06571
	ret	;@06572
CHECK_DEBUG_VECTORS:	mov	bx, word ptr ds:DEBUGGEE_PSP	;@06573
	push	ds	;@06577
	db	0BAh	; mov dx, S686: TASM pads this forward segment reference with a NOP	;@06578
	dw	S686
	mov	ds, dx	;@0657B
	xor	ax, ax	;@0657D
	mov	es, ax	;@0657F
	mov	si, offset VECTOR_HOOKS	;@06581
	mov	cx, 5	;@06584
@@1:	lodsw	;@06587
	mov	di, ax	;@06588
	cmp	dx, word ptr es:[di+2]	;@0658A
	jne	@@3	;@0658E
	mov	ax, word ptr [si+VH_HANDLER-VH_OLD]	;@06590
	cmp	ax, word ptr es:[di]	;@06593
	jne	@@3	;@06596
@@2:	movsw	;@06598
	movsw	;@06599
	inc	si	;@0659A
	inc	si	;@0659B
	loop	@@1	;@0659C
	pop	ds	;@0659E
	ret	;@0659F
@@3:	cmp	word ptr es:[di+2], bx	;@065A0
	jb	@@2	;@065A4
	mov	ds, dx	;@065A6
	add	si, 6	;@065A8
	loop	@@1	;@065AB
	pop	ds	;@065AD
	ret	;@065AE

; ENTER_FROM_PACKET, SAVE_TO_PACKET: the registers loaded from DBG_REGS, and saved
; into it. SAVE_TO_PACKET is Ctrl-Break's stop (BREAK_STOP is its only caller): after the save,
; back on DEBUG_RUN's stack, it returns at once after a further Ctrl-Break (80h), else takes the
; breakpoints out and steps the program on to the start of a code range (requests 3 and 1).
ENTER_FROM_PACKET:	cli	;@065AF
	mov	word ptr ds:ENTRY_SP, sp	;@065B0
	mov	word ptr ds:ENTRY_SS, ss	;@065B4
	mov	word ptr ds:ENTRY_BP, bp	;@065B8
	mov	bx, offset DBG_REGS	;@065BC
	mov	ax, word ptr [bx].DR_AX	;@065BF
	mov	cx, word ptr [bx].DR_CX	;@065C1
	mov	dx, word ptr [bx].DR_DX	;@065C4
	mov	si, word ptr [bx].DR_SI	;@065C7
	mov	di, word ptr [bx].DR_DI	;@065CA
	mov	bp, word ptr [bx].DR_BP	;@065CD
	mov	es, word ptr [bx].DR_ES	;@065D0
	mov	ss, word ptr [bx].DR_SS	;@065D3
	mov	sp, word ptr [bx].DR_SP	;@065D6
	push	word ptr [bx].DR_FLAGS	;@065D9
	push	word ptr [bx].DR_CS	;@065DC
	push	word ptr [bx].DR_IP	;@065DF
	mov	bx, word ptr [bx].DR_BX	;@065E2
	mov	ds, word ptr ds:DBG_REGS.DR_DS	;@065E5
	iret	;@065E9
SAVE_TO_PACKET:	mov	bx, offset DBG_REGS	;@065EA
	mov	word ptr [bx].DR_AX, ax	;@065ED
	pop	word ptr [bx].DR_BX	;@065EF
	mov	word ptr [bx].DR_CX, cx	;@065F2
	mov	word ptr [bx].DR_DX, dx	;@065F5
	mov	word ptr [bx].DR_SI, si	;@065F8
	mov	word ptr [bx].DR_DI, di	;@065FB
	mov	word ptr [bx].DR_BP, bp	;@065FE
	pop	word ptr [bx].DR_DS	;@06601
	mov	word ptr [bx].DR_ES, es	;@06604
	pop	word ptr [bx].DR_IP	;@06607
	pop	word ptr [bx].DR_CS	;@0660A
	pop	word ptr [bx].DR_FLAGS	;@0660D
	mov	word ptr [bx].DR_SS, ss	;@06610
	mov	word ptr [bx].DR_SP, sp	;@06613
	cli	;@06616
	mov	ss, word ptr ds:DBG_SS	;@06617
	mov	sp, word ptr ds:DBG_SP	;@0661B
	sti	;@0661F
	mov	bp, word ptr ds:DBG_BP	;@06620
	test	byte ptr ds:STOP_FLAGS, 80h	;@06624
	jne	@@5	;@06629
	mov	byte ptr ds:STOP_FLAGS, 82h	;@0662B
	sti	;@06630
	call	REMOVE_BREAKPOINTS	;@06631
	call	CLEAR_BREAKPOINTS	;@06634
	mov	word ptr ds:RUN_RESULT, 1	;@06637
	mov	word ptr ds:RUN_RESULT+2, 0	;@0663D
@@1:	mov	ax, word ptr ds:DBG_REGS.DR_CS	;@06643
	call	CALL_USER_HOOK	;@06646
	mov	word ptr ds:STOP_SEG, ax	;@06649
	call	REQUEST_3	;@0664C
	or	ax, ax	;@0664F
	jne	@@3	;@06651
	mov	ax, word ptr ds:DBG_REGS.DR_CS	;@06653
@@2:	push	ax	;@06656
	call	@@8	;@06657
	pop	ax	;@0665A
	jne	@@5	;@0665B
	cmp	ax, word ptr ds:DBG_REGS.DR_CS	;@0665D
	je	@@2	;@06661
	jmp	@@1	;@06663
@@3:	push	word ptr ds:STOP_SEG	;@06665
	push	word ptr ds:DBG_REGS.DR_IP	;@06669
	push	ds	;@0666D
	mov	ax, offset ASKED_RANGE	;@0666E
	push	ax	;@06671
	push	ds	;@06672
	mov	ax, offset ASKED_RANGE_LEN	;@06673
	push	ax	;@06676
	call	REQUEST_RANGE	;@06677
	mov	bx, ax	;@0667A
	or	bx, dx	;@0667C
	jne	@@6	;@0667E
@@4:	mov	ax, word ptr ds:DBG_REGS.DR_CS	;@06680
	push	ax	;@06683
	call	@@8	;@06684
	pop	ax	;@06687
	jne	@@5	;@06688
	cmp	ax, word ptr ds:DBG_REGS.DR_CS	;@0668A
	je	@@3	;@0668E
	jmp	@@1	;@06690
@@5:	neg	word ptr ds:RUN_RESULT+2	;@06692
	mov	byte ptr ds:STOP_FLAGS, 0	;@06696
	jmp	short @@7	;@0669B
@@6:	mov	word ptr ds:RUN_RESULT, ax	;@0669D
	mov	word ptr ds:RUN_RESULT+2, dx	;@066A0
	mov	ax, word ptr ds:ASKED_RANGE	;@066A4
	cmp	ax, word ptr ds:DBG_REGS.DR_IP	;@066A7
	jne	@@4	;@066AB
	mov	ax, word ptr ds:ASKED_RANGE+2	;@066AD
	cmp	ax, word ptr ds:DBG_REGS.DR_CS	;@066B0
	jne	@@4	;@066B4
@@7:	mov	ah, 51h	;@066B6
	int	21h	;@066B8
	mov	word ptr ds:DEBUGGEE_PSP, bx	;@066BA
	mov	bx, word ptr ds:OWN_PSP	;@066BE
	mov	ah, 50h	;@066C2
	int	21h	;@066C4
	call	CHECK_DEBUG_VECTORS	;@066C6
	call	SAVE_VECTOR_TABLE	;@066C9
	sti	;@066CC
	neg	word ptr ds:RUN_RESULT	;@066CD
	jmp	GET_RESULT	;@066D1
@@8:	mov	di, word ptr ds:DBG_REGS.DR_IP	;@066D4
	mov	es, word ptr ds:DBG_REGS.DR_CS	;@066D8
	cmp	word ptr es:[di], 21CDh	;@066DC
	je	@@11	;@066E1
	cmp	word ptr es:[di], 13CDh	;@066E3
	je	@@11	;@066E8
	cmp	word ptr es:[di], 10CDh	;@066EA
	je	@@11	;@066EF
	push	word ptr ds:TRAP_MODE	;@066F1
	mov	word ptr ds:TRAP_MODE, 1	;@066F5
	call	STEP_INSTRUCTION	;@066FB
	pop	word ptr ds:TRAP_MODE	;@066FE
; (stepped into INT9_HOOK? It is in S686, but CS is compared with this segment, so this
; cannot match INT9_HOOK)
	cmp	word ptr ds:DBG_REGS.DR_IP, offset INT9_HOOK	;@06702
	je	@@10	;@06708
@@9:	test	byte ptr ds:STOP_FLAGS, 1	;@0670A
	ret	;@0670F
@@10:	mov	bx, cs	;@06710
	cmp	bx, word ptr ds:DBG_REGS.DR_CS	;@06712
	jne	@@9	;@06716
	push	word ptr ds:TRAP_MODE	;@06718
	mov	word ptr ds:TRAP_MODE, 1	;@0671C
	push	cs	;@06722
	call	ENTER_FROM_PACKET	;@06723
	pop	word ptr ds:TRAP_MODE	;@06726
	jmp	@@9	;@0672A
@@11:	mov	word ptr ds:BIOS_DEPTH, 1	;@0672C
	inc	di	;@06732
	inc	di	;@06733
	mov	al, byte ptr es:[di]	;@06734
	mov	byte ptr es:[di], 0CCh	;@06737
	push	ax	;@0673B
@@12:	push	es	;@0673C
	push	di	;@0673D
	push	word ptr ds:TRAP_MODE	;@0673E
	mov	word ptr ds:TRAP_MODE, 3	;@06742
	push	cs	;@06748
	call	ENTER_FROM_PACKET	;@06749
	pop	word ptr ds:TRAP_MODE	;@0674C
	pop	di	;@06750
	pop	es	;@06751
	mov	dx, es	;@06752
	cmp	dx, word ptr ds:DBG_REGS.DR_CS	;@06754
	jne	@@12	;@06758
	cmp	di, word ptr ds:DBG_REGS.DR_IP	;@0675A
	jne	@@12	;@0675E
	pop	ax	;@06760
	mov	byte ptr es:[di], al	;@06761
	mov	word ptr ds:BIOS_DEPTH, 0	;@06764
	test	byte ptr ds:STOP_FLAGS, 1	;@0676A
	ret	;@0676F

; HOOK_INT1, UNHOOK_INT1: the single-step vector taken over, and given back.
HOOK_INT1:	mov	si, IVT_INT1	;@06770
	mov	di, offset VECTOR_HOOKS+VH_OLD	;@06773
	mov	ax, offset INT1_HOOK	;@06776
	push	ds	;@06779
	xor	bx, bx	;@0677A
	mov	ds, bx	;@0677C
	db	0BAh	; mov dx, S686: TASM pads this forward segment reference with a NOP	;@0677E
	dw	S686
	mov	es, dx	;@06781
	movsw	;@06783
	movsw	;@06784
	pop	ds	;@06785
	mov	es, bx	;@06786
	lea	di, [si-4]	;@06788
	cli	;@0678B
	stosw	;@0678C
	mov	ax, S686	;@0678D
	stosw	;@06790
	sti	;@06791
	push	ds	;@06792
	pop	es	;@06793
	ret	;@06794
UNHOOK_INT1:	mov	di, IVT_INT1	;@06795
	mov	si, offset VECTOR_HOOKS+VH_OLD	;@06798
	mov	ax, offset INT1_HOOK	;@0679B
	push	ds	;@0679E
	xor	bx, bx	;@0679F
	mov	es, bx	;@067A1
	cmp	ax, word ptr es:[di]	;@067A3
	jne	@@1	;@067A6
	mov	ax, S686	;@067A8
	mov	ds, ax	;@067AB
	cli	;@067AD
	movsw	;@067AE
	movsw	;@067AF
	sti	;@067B0
@@1:	pop	ds	;@067B1
	push	ds	;@067B2
	pop	es	;@067B3
	ret	;@067B4

; REQUEST_RANGE, REQUEST_3: requests 1 and 3 made of the task in KREQ_PACKET (KERNEL_REQUEST);
; request 1 answers with the code range of an address (ASKED_RANGE).
REQUEST_RANGE:	push	bp	;@067B5
	mov	bp, sp	;@067B6
	push	ds	;@067B8
	pop	es	;@067B9
	mov	di, offset KREQ_PACKET	;@067BA
	mov	ax, word ptr [bp+0Ch]	;@067BD
	mov	word ptr [di].RP_AX, ax	;@067C0
	mov	ax, word ptr [bp+0Eh]	;@067C2
	call	CALL_USER_HOOK	;@067C5
	mov	word ptr [di].RP_DX, ax	;@067C8
	mov	word ptr [di].RP_BX, 1	;@067CB
	call	far ptr KERNEL_REQUEST	;@067D0
	les	bx, dword ptr [bp+4]	;@067D5
	mov	ax, word ptr [di].RP_CX	;@067D8
	mov	word ptr es:[bx], ax	;@067DB
	les	bx, dword ptr [bp+8]	;@067DE
	mov	ax, word ptr [di].RP_SI	;@067E1
	mov	word ptr es:[bx+2], ax	;@067E4
	mov	ax, word ptr [di].RP_DI	;@067E8
	mov	word ptr es:[bx], ax	;@067EB
	mov	ax, word ptr [di].RP_AX	;@067EE
	mov	dx, word ptr [di].RP_DX	;@067F0
	pop	bp	;@067F3
	ret	0Ch	;@067F4

; REQUEST_2: request 2 made of the task in KREQ_PACKET (no arguments, no answer).
REQUEST_2:	push	ds	;@067F7
	pop	es	;@067F8
	mov	di, offset KREQ_PACKET	;@067F9
	mov	word ptr [di].RP_BX, 2	;@067FC
	call	far ptr KERNEL_REQUEST	;@06801
	ret	;@06806
REQUEST_3:	push	ds	;@06807
	pop	es	;@06808
	mov	di, offset KREQ_PACKET	;@06809
	mov	word ptr [di].RP_BX, 3	;@0680C
	mov	word ptr [di].RP_AX, ax	;@06811
	call	far ptr KERNEL_REQUEST	;@06813
	mov	ax, word ptr [di].RP_AX	;@06818
	ret	;@0681A

; REQUEST_BP_STOP: request 4 made of the task with AX and DX (where a breakpoint of the caller's
; list is); AX its answer: 0, the byte put back, stepped, the INT 3 re-planted and run on; nonzero,
; not run on (stopped at the start of its code range, else stepped on to one).
REQUEST_BP_STOP:	push	ds	;@0681B
	pop	es	;@0681C
	mov	di, offset KREQ_PACKET	;@0681D
	mov	word ptr [di].RP_BX, 4	;@06820
	mov	word ptr [di].RP_AX, ax	;@06825
	mov	word ptr [di].RP_DX, dx	;@06827
	call	far ptr KERNEL_REQUEST	;@0682A
	mov	ax, word ptr [di].RP_AX	;@0682F
	ret	;@06831

; CALL_USER_HOOK: the segment hook (SEG_HOOK) called when one is set: AX = a segment, answered
; with the segment to use (0: AX as it was).
CALL_USER_HOOK:	cmp	byte ptr ds:SEG_HOOK_ON, 0	;@06832
	je	@@1	;@06837
	push	si	;@06839
	push	di	;@0683A
	push	ax	;@0683B
	call	dword ptr ds:SEG_HOOK	;@0683C
	pop	bx	;@06840
	pop	di	;@06841
	pop	si	;@06842
	and	ax, ax	;@06843
	jne	@@1	;@06845
	xchg	ax, bx	;@06847
@@1:	ret	;@06848

; REQUEST_REGISTERS: the request being served (SRV_PACKET) passed to the task as request 5.
REQUEST_REGISTERS:	mov	si, offset SRV_PACKET	;@06849
	push	ds	;@0684C
	pop	es	;@0684D
	mov	di, offset KREQ_PACKET	;@0684E
	mov	cx, (size REQ_PACKET)/2	;@06851
	rep movsw	;@06854
	push	ds	;@06856
	pop	es	;@06857
	mov	di, offset KREQ_PACKET	;@06858
	mov	word ptr [di].RP_BX, 5	;@0685B
	call	far ptr KERNEL_REQUEST	;@06860
	retf	;@06865
S575	ends

S686	segment byte public 'CODE'
	assume	cs:S686
; S686's data: the server data's segment for the handlers here (they load DS from it), a
; version stamp, and the vectors the debugger hooks while the program runs.
S686_START	dw	S2F4	;@06866
DEBUG_STAMP	db	'$*$*$*', 0, 1, 0, 2, 'DEBUG', 0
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
DEBUG_ATTACH:	push	bp	;@068C5
	mov	bp, sp	;@068C6
	push	si	;@068C8
	push	di	;@068C9
	push	ds	;@068CA
	mov	ds, word ptr ds:DATA_SEG	;@068CB
	mov	ax, word ptr [bp+6]	;@068CF
	mov	ax, word ptr ds:DBG_REGS.DR_DS	;@068D2
	mov	word ptr ds:DEBUGGEE_PSP, ax	;@068D5
	or	word ptr ds:DBG_REGS.DR_FLAGS, 200h	;@068D8
	mov	es, ax	;@068DE
	mov	es, word ptr es:[PSP_PARENT]	;@068E0
	les	si, dword ptr es:[PSP_STACK]	;@068E5
	mov	word ptr ds:PARENT_STACK, si	;@068EA
	mov	word ptr ds:PARENT_STACK+2, es	;@068EE
	mov	word ptr ds:STOP_SEG, 0FFFFh	;@068F2
	mov	word ptr ds:TEMP_BP_ON, 0	;@068F8
	mov	es, word ptr ds:DATA_SEG	;@068FE
	xor	ax, ax	;@06902
	mov	ds, ax	;@06904
	xor	si, si	;@06906
	mov	di, offset SAVED_VECTORS	;@06908
	mov	cx, 200h	;@0690B
	rep movsw	;@0690E
	push	word ptr ds:[IVT_INT1B+2]	;@06910
	push	word ptr ds:[IVT_INT1B]	;@06914
	mov	ax, S686	;@06918
	mov	ds, ax	;@0691B
	pop	word ptr ds:OLD_INT1B+2	; the offset: OLD_INT1B gets its words the wrong way round	;@0691D
	pop	word ptr ds:OLD_INT1B	;@06921
	mov	di, offset SAVED_VECTORS+21h*4	;@06925
	mov	ax, word ptr es:[di]	;@06928
	mov	word ptr ds:OLD_INT21, ax	;@0692B
	mov	ax, word ptr es:[di+2]	;@0692E
	mov	word ptr ds:OLD_INT21+2, ax	;@06932
	mov	ax, offset INT21_HOOK	;@06935
	stosw	;@06938
	mov	ax, S686	;@06939
	stosw	;@0693C
	pop	ds	;@0693D
	pop	di	;@0693E
	pop	si	;@0693F
	pop	bp	;@06940
	retf	2	;@06941

; SEGMENT_BREAKPOINTS: a far routine whose address function 1105h gives the task, for the
; code in segment ES: AX=1 the breakpoints in it (the caller's list, BP_TABLE) taken out, any
; other AX but 0 put in (nothing at all when STOP_FLAGS has 80h); then, while TEMP_BP_ON, a
; one-time INT 3 at ES:BX (BX FFFFh: none).
SEGMENT_BREAKPOINTS:	push	ds	;@06944
	mov	ds, word ptr cs:S686_START	;@06945
	and	ax, ax	;@0694A
	je	@@1	;@0694C
	cmp	ax, 1	;@0694E
	je	@@2	;@06951
	test	byte ptr ds:STOP_FLAGS, 80h	;@06953
	je	@@2	;@06958
	pop	ds	;@0695A
	retf	;@0695B
@@1:	jmp	short @@11	;@0695C
@@2:	mov	word ptr ds:CUR_SEG, es	;@0695E
	push	bx	;@06962
	push	ax	;@06963
	mov	dx, es	;@06964
	push	cs	;@06966
	call	FOLLOW_ALIAS_FAR	;@06967
	pop	bx	;@0696A
	mov	cx, word ptr ds:RUN_BP_COUNT	;@0696B
	jcxz	@@6	;@0696F
	push	ds	;@06971
	lds	si, dword ptr ds:RUN_BP_LIST	;@06972
@@3:	cmp	dx, word ptr [si+BRK_ADDR+2]	;@06976
	jne	@@5	;@06979
	mov	di, word ptr [si]	;@0697B
	cmp	bx, 1	;@0697D
	je	@@4	;@06980
	mov	al, byte ptr es:[di]	;@06982
	mov	byte ptr [si+BRK_BYTE], al	;@06985
	mov	byte ptr es:[di], 0CCh	;@06988
	jmp	short @@5	;@0698C
@@4:	cmp	byte ptr es:[di], 0CCh	;@0698E
	jne	@@5	;@06992
	mov	al, byte ptr [si+BRK_BYTE]	;@06994
	stosb	;@06997
@@5:	add	si, 6	;@06998
	loop	@@3	;@0699B
	pop	ds	;@0699D
@@6:	mov	cx, word ptr ds:BP_COUNT	;@0699E
	jcxz	@@10	;@069A2
	push	ds	;@069A4
	lds	si, dword ptr ds:BP_TABLE	;@069A5
@@7:	cmp	dx, word ptr [si+BRK_ADDR+2]	;@069A9
	jne	@@9	;@069AC
	mov	di, word ptr [si]	;@069AE
	cmp	bx, 1	;@069B0
	je	@@8	;@069B3
	mov	al, byte ptr es:[di]	;@069B5
	mov	byte ptr [si+BRK_BYTE], al	;@069B8
	mov	byte ptr es:[di], 0CCh	;@069BB
	jmp	short @@9	;@069BF
@@8:	cmp	byte ptr es:[di], 0CCh	;@069C1
	jne	@@9	;@069C5
	mov	al, byte ptr [si+BRK_BYTE]	;@069C7
	stosb	;@069CA
@@9:	add	si, 6	;@069CB
	loop	@@7	;@069CE
	pop	ds	;@069D0
@@10:	pop	bx	;@069D1
@@11:	cmp	word ptr ds:TEMP_BP_ON, 0	;@069D2
	je	@@12	;@069D7
	cmp	bx, -1	;@069D9
	je	@@12	;@069DC
	mov	di, bx	;@069DE
	mov	bl, byte ptr es:[di]	;@069E0
	xor	bh, bh	;@069E3
	mov	byte ptr es:[di], 0CCh	;@069E5
	mov	word ptr ds:TEMP_BP_ADDR, di	;@069E9
	mov	word ptr ds:TEMP_BP_ADDR+2, es	;@069ED
@@12:	mov	word ptr ds:TEMP_BP_BYTE, bx	;@069F1
	pop	ds	;@069F5
	retf	;@069F6

; INT1_HOOK: INT 1, a step ends (TRAP_MODE 1).
INT1_HOOK:	push	ds	;@069F7
	mov	ds, word ptr cs:S686_START	;@069F8
	cmp	word ptr ds:TRAP_MODE, 1	;@069FD
	je	TRAP_ENTRY	;@06A02
	pop	ds	;@06A04
	iret	;@06A05

; INT3_HOOK: INT 3, a breakpoint (TRAP_MODE 3).
INT3_HOOK:	push	ds	;@06A06
	mov	ds, word ptr cs:S686_START	;@06A07
	cmp	word ptr ds:TRAP_MODE, 3	;@06A0C
	je	TRAP_ENTRY	;@06A11
	pop	ds	;@06A13
	iret	;@06A14

; TRAP_ENTRY: INT1_HOOK's and INT3_HOOK's common part: the registers into DBG_REGS, then back
; on ENTER_FROM_PACKET's stack to its caller, TF clear and IP back on the INT 3.
TRAP_ENTRY	label	near
	push	bx	;@06A15
	mov	bx, offset DBG_REGS	;@06A16
	mov	word ptr [bx].DR_AX, ax	;@06A19
	pop	word ptr [bx].DR_BX	;@06A1B
	mov	word ptr [bx].DR_CX, cx	;@06A1E
	mov	word ptr [bx].DR_DX, dx	;@06A21
	mov	word ptr [bx].DR_SI, si	;@06A24
	mov	word ptr [bx].DR_DI, di	;@06A27
	mov	word ptr [bx].DR_BP, bp	;@06A2A
	pop	word ptr [bx].DR_DS	;@06A2D
	mov	word ptr [bx].DR_ES, es	;@06A30
	pop	word ptr [bx].DR_IP	;@06A33
	pop	word ptr [bx].DR_CS	;@06A36
	pop	word ptr [bx].DR_FLAGS	;@06A39
	mov	word ptr [bx].DR_SS, ss	;@06A3C
	mov	word ptr [bx].DR_SP, sp	;@06A3F
	cli	;@06A42
	mov	ss, word ptr ds:ENTRY_SS	;@06A43
	mov	sp, word ptr ds:ENTRY_SP	;@06A47
	sti	;@06A4B
	mov	bp, word ptr ds:ENTRY_BP	;@06A4C
	and	word ptr [bx].DR_FLAGS, 0FEFFh	;@06A50
	dec	word ptr ds:DBG_REGS.DR_IP	;@06A55
	cld	;@06A59
	retf	;@06A5A

; INT9_HOOK: INT 9, the old handler run with INT1B_HOOK in place; a Ctrl-Break it saw is
; taken out of the BIOS (its flag and its key).
INT9_HOOK:	push	ds	;@06A5B
	push	di	;@06A5C
	xor	di, di	;@06A5D
	mov	ds, di	;@06A5F
	mov	di, IVT_INT1B	;@06A61
	push	word ptr [di]	;@06A64
	push	word ptr [di+2]	;@06A66
	cli	;@06A69
	mov	word ptr [di], offset INT1B_HOOK	;@06A6A
	mov	word ptr [di+2], cs	;@06A6E
	pushf	;@06A71
	call	dword ptr cs:VECTOR_HOOKS+2*8+VH_OLD	;@06A72
	cli	;@06A77
	pop	word ptr [di+2]	;@06A78
	pop	word ptr [di]	;@06A7B
	cmp	byte ptr cs:BREAK_PENDING, 0	;@06A7D
	je	@@1	;@06A83
	and	byte ptr ds:[BIOS_BREAK_FLAG], 7Fh	;@06A85
	mov	byte ptr cs:BREAK_PENDING, 0	;@06A8A
	push	ax	;@06A90
	push	bx	;@06A91
	push	si	;@06A92
	xor	ah, ah	;@06A93
	int	16h	;@06A95
	pop	si	;@06A97
	pop	bx	;@06A98
	pop	ax	;@06A99
@@1:	pop	di	;@06A9A
	mov	ds, word ptr cs:S686_START	;@06A9B
	test	byte ptr ds:STOP_FLAGS, 1	;@06AA0
	jne	BREAK_KEY	;@06AA5
HOOK_IRET	label	near
	pop	ds	;@06AA7
	iret	;@06AA8

; INT1B_HOOK: INT 1Bh while INT9_HOOK runs: Ctrl-Break noted.
INT1B_HOOK:	push	ds	;@06AA9
	mov	ds, word ptr cs:S686_START	;@06AAA
	or	byte ptr ds:STOP_FLAGS, 1	;@06AAF
	test	byte ptr ds:STOP_FLAGS, 82h	;@06AB4
	jne	@@1	;@06AB9
	mov	byte ptr cs:BREAK_PENDING, 1	;@06ABB
	mov	word ptr ds:RUN_RESULT, 1	;@06AC1
	mov	word ptr ds:RUN_RESULT+2, 0	;@06AC7
	pop	ds	;@06ACD
	iret	;@06ACE
@@1:	or	byte ptr ds:STOP_FLAGS, 80h	;@06ACF
	pop	ds	;@06AD4
	jmp	dword ptr cs:OLD_INT1B	;@06AD5

; BREAK_KEY, BREAK_STOP: Ctrl-Break while the program runs, acted on outside DOS and the BIOS
; (BIOS_DEPTH 0): when stepping by code ranges (RANGE_STEP) or after a further
; Ctrl-Break (80h) it stops the program (SAVE_TO_PACKET);
; otherwise only STOP_FLAGS 82h is set and it runs on (RANGE_STEP is always 1 here: NO_RANGES is never set).
BREAK_KEY	label	near
	or	byte ptr ds:STOP_FLAGS, 2	;@06ADA
	cmp	word ptr ds:BIOS_DEPTH, 0	;@06ADF
	jne	HOOK_IRET	;@06AE4
BREAK_STOP	label	near
	push	bx	;@06AE6
	test	byte ptr ds:STOP_FLAGS, 80h	;@06AE7
	jne	@@2	;@06AEC
	cmp	word ptr ds:RANGE_STEP, 0	;@06AEE
	jne	@@2	;@06AF3
	mov	byte ptr ds:STOP_FLAGS, 82h	;@06AF5
	pop	bx	;@06AFA
	nop	;@06AFB
	jmp	short HOOK_IRET	;@06AFC
@@2:	jmp	far ptr SAVE_TO_PACKET	;@06AFE

; INT13_HOOK, INT10_HOOK: INT 13h and 10h counted in BIOS_DEPTH.
INT13_HOOK:	push	ds	;@06B03
	mov	ds, word ptr cs:S686_START	;@06B04
	inc	word ptr ds:BIOS_DEPTH	;@06B09
	pop	ds	;@06B0D
	pushf	;@06B0E
	call	dword ptr cs:VECTOR_HOOKS+4*8+VH_OLD	;@06B0F
	jmp	short BIOS_HOOK_RETURN	;@06B14
INT10_HOOK:	push	ds	;@06B16
	mov	ds, word ptr cs:S686_START	;@06B17
	inc	word ptr ds:BIOS_DEPTH	;@06B1C
	pop	ds	;@06B20
	pushf	;@06B21
	call	dword ptr cs:VECTOR_HOOKS+3*8+VH_OLD	;@06B22
	jmp	short BIOS_HOOK_RETURN	;@06B27

; INT21_HOOK: INT 21h counted in BIOS_DEPTH, an EXEC (AH=4Bh) noted in IN_EXEC.
INT21_HOOK:	push	ds	;@06B29
	mov	ds, word ptr cs:S686_START	;@06B2A
	cmp	byte ptr ds:IN_EXEC, 0	;@06B2F
	jne	@@2	;@06B34
	inc	word ptr ds:BIOS_DEPTH	;@06B36
	cmp	ah, 4Bh	;@06B3A
	je	@@3	;@06B3D
	pop	ds	;@06B3F
	push	bp	;@06B40
	mov	bp, sp	;@06B41
	push	word ptr [bp+6]	;@06B43
	popf	;@06B46
	pop	bp	;@06B47
	pushf	;@06B48
	call	dword ptr cs:OLD_INT21	;@06B49

; BIOS_HOOK_RETURN: the handler's flags given back (but the caller's IF), BIOS_DEPTH counted
; down, and a Ctrl-Break seen meanwhile acted on (BREAK_STOP).
BIOS_HOOK_RETURN	label	near
	push	bp	;@06B4E
	mov	bp, sp	;@06B4F
	push	ax	;@06B51
	pushf	;@06B52
	pop	ax	;@06B53
	and	word ptr [bp+6], 200h	;@06B54
	or	word ptr [bp+6], ax	;@06B59
	pop	ax	;@06B5C
	pop	bp	;@06B5D
	push	ds	;@06B5E
	mov	ds, word ptr cs:S686_START	;@06B5F
	dec	word ptr ds:BIOS_DEPTH	;@06B64
	test	byte ptr ds:STOP_FLAGS, 1	;@06B68
	jne	@@4	;@06B6D
@@1:	pop	ds	;@06B6F
	iret	;@06B70
@@2:	pop	ds	;@06B71
	jmp	dword ptr cs:OLD_INT21	;@06B72
@@3:	inc	byte ptr ds:IN_EXEC	;@06B77
	pop	ds	;@06B7B
	pushf	;@06B7C
	call	dword ptr cs:OLD_INT21	;@06B7D
	push	ds	;@06B82
	mov	ds, word ptr cs:S686_START	;@06B83
	pushf	;@06B88
	dec	byte ptr ds:IN_EXEC	;@06B89
	popf	;@06B8D
	pop	ds	;@06B8E
	jmp	short BIOS_HOOK_RETURN	;@06B8F
@@4:	cmp	word ptr ds:BIOS_DEPTH, 0	;@06B91
	jne	@@1	;@06B96
	jmp	BREAK_STOP	;@06B98
	db	0, 0, 0, 0, 0	; (to the next paragraph)	;@06B9B
S686	ends

S6FE	segment para public 'CODE'
	assume	cs:S6FE
; SERVER_TABLE: the server functions: the first and last function number and the far
; routine for them (SE_FIRST, SE_LAST, SE_ROUTINE in M2); M3 adds the second entry. _FILL_KERNEL_PARAMS searches it.
SERVER_TABLE	dw	1000h, 1001h	; DEBUG_DISPATCH	;@06FE0
	dw	offset DEBUG_DISPATCH
	dw	S575
S6FE	ends
	end
