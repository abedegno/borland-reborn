; ASMDEFS.INC: what the four files of the built-in assembler share: tokens, operands, the variables, the forms of instructions

; Tokens, in DH. A character that stands for itself is its own token.
T_END			equ	';'		; the end of the statement
T_MNEMONIC		equ	41h		; f_instruction is its place in ASMOPTAB.ASM
T_NOT			equ	43h		; the operators that are words
T_OFFSET		equ	44h
T_SEG			equ	45h
T_TYPE			equ	46h
T_OR			equ	48h
T_XOR			equ	49h
T_AND			equ	4Ah
T_MOD			equ	4Bh
T_SHR			equ	4Ch
T_SHL			equ	4Dh
T_HIGH			equ	4Eh
T_LOW			equ	4Fh
T_PTR			equ	50h
T_CONSTANT		equ	64h		; f_value
T_REGISTER		equ	65h		; f_register
T_SIZE			equ	66h		; BYTE, NEAR ...: f_value is the size
T_MEMORY		equ	67h		; no token, only the class of an operand
T_SYMBOL		equ	6Bh		; a name of the program: f_name

; the kind of a register. The word of kind and number stands for one register.
KIND_BYTE		equ	0
KIND_WORD		equ	1
KIND_SEGMENT		equ	2
KIND_8087		equ	4
AX_REGISTER		equ	KIND_WORD
DX_REGISTER		equ	KIND_WORD + 2*100h
CL_REGISTER		equ	KIND_BYTE + 1*100h
ST_REGISTER		equ	KIND_8087
NUMBER_CS		equ	1		; of the segment registers

; sizes that are no number of bytes
SIZE_NEAR		equ	-1
SIZE_FAR		equ	-2
SIZE_CODE		equ	-3		; of a jump that can be short; no word gives it in C

PREFIX_ES		equ	26h
PREFIX_CS		equ	2Eh
PREFIX_SS		equ	36h
PREFIX_DS		equ	3Eh
FWAIT_CODE		equ	9Bh

; an operand, and each part of its expression
Operand			struc
op_value		dw	?, ?		; the constant, or what is added to the symbol and the registers
op_structure		dw	?, ?		; for a name after a point (always 0 in C)
op_symbol		dw	?, ?		; 0: none
op_size			dw	?		; 0: not known
op_address		db	?		; ADDRESS_...
op_segment		db	?		; the prefix that it needs, or 0
op_register		db	?		; KIND_...
op_number		db	?		; of the register
op_class		db	?		; T_CONSTANT, T_REGISTER or T_MEMORY
op_fixup		db	?		; FIXUP_..., 0: as the instruction needs it
Operand			ends

ADDRESS_DI		equ	1		; op_address: the registers in the address
ADDRESS_SI		equ	2
ADDRESS_BP		equ	4
ADDRESS_BX		equ	8
ADDRESS_REGISTERS	equ	0Fh
ADDRESS_MEMORY		equ	40h		; not only a number

FIXUP_NEAR		equ	0		; op_fixup and queue_detail; the same numbers are in ASMOPND.C
FIXUP_OFFSET		equ	1
FIXUP_SEGMENT		equ	2
FIXUP_FAR		equ	3

; what DECODE_ASM_SYMBOL tells of a name: struct AsmName in ASMOPND.C
AsmName			struc
name_structure		dw	?, ?
name_symbol		dw	?, ?		; the segment FFFFh: no address, see NAME_NEAR_BP
name_offset		dw	?, ?
name_size		dw	?
name_in_code		dw	?		; not 0: in the code segment
AsmName			ends
NAME_NEAR_BP		equ	-3		; the lower word of name_symbol: a variable at BP + name_offset
NAME_ABSOLUTE		equ	-2		; memory at a fixed address. Higher: a constant. C has neither.

; The bytes of an instruction and the fixups wait in a queue: an error found later leaves no half of an instruction behind.
QueueRecord		struc
queue_kind		db	?		; QUEUE_...
queue_detail		db	?		; FIXUP_...; of QUEUE_8087 the prefix, and 1 when it is for the emulator
queue_value		dw	?, ?
queue_symbol		dw	?, ?
QueueRecord		ends
QUEUE_BYTE		equ	0
QUEUE_FIXUP		equ	1		; a word, or two for FIXUP_FAR, with a fixup
QUEUE_SHORT_JUMP	equ	2		; queue_value is the code, queue_symbol where it goes
QUEUE_8087		equ	3		; the first byte of an instruction of the 8087
QUEUE_LENGTH		equ	11		; records

MAX_NAME		equ	32		; longer words are cut
MAX_STRING		equ	127
MAX_PREFIXES		equ	5
STACK_FOR_EXPRESSIONS	equ	1000		; the parser calls itself for each bracket

; The variables of a statement. They are in the stack frame of ASM_ASSEMBLE_STATEMENT, and every routine finds them with the same BP:
; [frame].f_...
Frame			struc
			dw	?		; (not used)
f_third			db	size Operand dup (?)	; the operands
f_second		db	size Operand dup (?)
f_first			db	size Operand dup (?)
f_fixup_symbol		dw	?, ?		; for the next record of the queue
f_queue			db	QUEUE_LENGTH * size QueueRecord dup (?)
f_queue_size		dw	?		; in bytes
f_string_length		db	?		; the string that was read last
f_string		db	MAX_STRING dup (?)
f_upper_length		db	?		; the word that was read last, in capital letters
f_upper			db	MAX_NAME + 1 dup (?)
f_word_length		db	?		; and as it stands in the text
f_word			db	MAX_NAME + 1 dup (?)
f_name			db	size AsmName dup (?)
f_structure		dw	?, ?		; the structure whose member comes next (always 0 in C)
f_value			dw	?, ?		; of the token
			db	?		; (not used)
f_disp_fixup		db	?		; the displacement: op_fixup
f_disp			dw	?
f_prefix		db	?		; a segment prefix, or 0
f_direction		db	?		; 2: the register is where the result goes
f_size_code		db	?		; of the operand in memory: CODE_...
f_mod			db	?		; 1: an address without registers
f_disp_symbol		dw	?, ?
f_modrm			db	?
f_opcode_waits		db	?		; not 0: f_opcode is not in the queue yet and can still change
f_opcode		db	?
f_hash			db	?		; of the word: the sum of its letters, each less 1
f_second_size		dw	?		; the size that the second operand has itself
f_register		db	?, ?		; of the token: kind and number
f_instruction		dw	?		; in ASMOPTAB.ASM: what follows the mnemonic; goes from form to form
f_operand_count		db	?
f_want_mnemonic		db	?		; 1: a word is a mnemonic
f_data_size		db	?		; of DB, DW and DD: 1, 2, 4
f_word_class		db	?		; WORD_...
f_second_at		dw	?		; where the operands are in the text
f_first_at		dw	?
f_token_at		dw	?		; where the token is in the text; after an error, where that is
f_text			dw	?, ?		; the character that is read next
f_prefixes		db	MAX_PREFIXES + 1 dup (?)	; LOCK, REP ... before the instruction, a 0 at the end
f_stack_limit		dw	?
f_saved_di		dw	?
f_saved_si		dw	?
			dw	?		; (not used)
Frame			ends
frame			equ	<bp - size Frame>

; f_word_class
WORD_PUNCTUATION	equ	0		; one character
WORD_NAME		equ	1		; letters and digits
WORD_STRING		equ	2

; the parameters of ASM_ASSEMBLE_STATEMENT
text_parameter		equ	dword ptr [bp+10]	; where the pointer to the text is; afterwards it points behind what was read
length_left		equ	word ptr [bp+8]
mode			equ	[bp+6]
MODE_186		equ	3		; either bit: instructions that the 8086 doesn't have
MODE_FAR_FUNCTION	equ	100h		; RET is RETF. C never asks for it.

; f_size_code, the size of an operand for the forms of instructions
CODE_BYTE		equ	0
CODE_WORD		equ	1
CODE_DWORD		equ	0FFh
CODE_QWORD		equ	0FEh
CODE_TBYTE		equ	0FDh
CODE_OTHER		equ	0FCh		; not known, or of no use to any instruction

; what ASM_ASSEMBLE_STATEMENT returns: EMIT_ASM_STATEMENT (BLKLAYOT.C) has the messages
ERROR_SYNTAX		equ	-1
ERROR_STACK		equ	-2
ERROR_SIZES		equ	-3
ERROR_MEMORY		equ	-4
ERROR_NOT_CONSTANT	equ	-5
ERROR_NOT_TYPE		equ	-6
ERROR_TWO_SYMBOLS	equ	-7
ERROR_REGISTER		equ	-8
ERROR_OVERFLOW		equ	-9
ERROR_STRING		equ	-10
ERROR_DIGIT		equ	-11
ERROR_COMBINATION	equ	-12
ERROR_NEEDS_186		equ	-13
ERROR_ZERO_DIVISION	equ	-14
ERROR_NOT_MEMBER	equ	-15

; An instruction in ASMOPTAB.ASM has one or more forms, for the different operands that it can have. A form is a word and up to four
; bytes of code:
FLAG_MORE		equ	0080h		; another form follows
MASK_NUMBER		equ	007Eh		; what operands: its place in the table of handlers (ASMENCOD.ASM)
MASK_BYTES		equ	0300h		; how many bytes of code, less 1
FLAG_186		equ	0400h		; the 8086 doesn't have it
MASK_REG		equ	3800h		; the middle bits of the byte after the code, where there is no register
MASK_OPERANDS		equ	0C000h		; how many operands

; the first of the bytes of an instruction of the 8087
NO_FWAIT		equ	0		; for FNINIT and the like: never an FWAIT
WITH_FWAIT		equ	1		; always one; without this byte only when it is for the 8086

; Calls the macro a_form for each form in the order of the numbers: its name, how many operands, the routine that deals with it.
; A name tells the operands in their order: RM is a register or memory, MEM only memory, ACC is AL or AX, IMM a constant.
all_forms		macro
	a_form	NONE, 0, no_operands
	a_form	IMM16, 1, imm16_operand
	a_form	IMM8, 1, imm8_operand
	a_form	LEA, 2, reg16_address
	a_form	DX_ACC, 2, dx_acc			; out dx, al
	a_form	IMM8_ACC, 2, imm8_acc
	a_form	ACC_DX, 2, acc_dx
	a_form	ACC_IMM8, 2, acc_imm8
	a_form	REG16_AX, 2, reg16_ax
	a_form	AX_REG16, 2, ax_reg16
	a_form	INT, 1, interrupt
	a_form	ENTER, 2, enter_operands
	a_form	ACC_IMM, 2, acc_imm
	a_form	REG_IMM, 2, reg_imm
	a_form	NEAR_RM, 1, near_indirect		; call word ptr [bx]
	a_form	FAR_SYMBOL, 1, far_symbol
	a_form	FAR_MEM, 1, far_indirect
	a_form	SHORT_SYMBOL, 1, short_symbol
	a_form	NEAR_SYMBOL, 1, near_symbol
	a_form	MEM_ACC, 2, mem_acc			; an address without registers
	a_form	ACC_MEM, 2, acc_mem
	a_form	RET, 0, return				; also with an operand
	a_form	RET_IMM, 1, return_imm
	a_form	PREFIX, 0, never
	a_form	SREG, 1, any_sreg
	a_form	SREG_NOT_CS, 1, sreg_not_cs
	a_form	REG16, 1, reg16
	a_form	DESCRIPTOR, 1, descriptor		; six bytes of memory
	a_form	REG16_RM16, 2, reg16_rm16
	a_form	RM16_REG16, 2, rm16_reg16
	a_form	REG16_RM16_IMM, 3, reg16_rm16_imm
	a_form	SREG_RM16, 2, sreg_rm16
	a_form	RM16_SREG, 2, rm16_sreg
	a_form	RM_REG, 2, rm_reg			; or REG, RM
	a_form	RM_REG_ALIKE, 2, rm_reg_alike		; the same, and the order doesn't matter to the code
	a_form	RM16, 1, rm16
	a_form	RM_IMM_SIGNED, 2, rm_imm_signed		; a word can have a constant of one byte
	a_form	RM_IMM, 2, rm_imm
	a_form	RM, 1, rm
	a_form	REG16_MEM32, 2, reg16_mem32
	a_form	RM_COUNT, 2, rm_count			; 1, CL or, from the 80186 on, a constant
	a_form	FPU, 0, fpu_opcode
	a_form	FPU_AX, 1, fpu_ax
	a_form	FPU_STI, 1, fpu_sti			; st(1)
	a_form	FPU_STI_ST, 2, fpu_sti_st
	a_form	FPU_ST_STI, 2, fpu_st_sti
	a_form	FPU_MEM32_64, 1, fpu_mem32_64
	a_form	FPU_MEM80, 1, fpu_mem80
	a_form	FPU_MEM16, 1, fpu_mem16
	a_form	FPU_MEM16_32, 1, fpu_mem16_32
	a_form	FPU_MEM64, 1, fpu_mem64
	a_form	FPU_MEM_ENV, 1, fpu_environment		; 14 bytes
	a_form	FPU_MEM_STATE, 1, fpu_state		; 94 bytes
	a_form	DATA, 0, never
			endm

; FORM_...: the number of each form in its place in the word, with the number of operands
form_count		=	0
a_form			macro	name, operands, routine
FORM_&name		equ	form_count*2 + operands*4000h
form_count		=	form_count + 1
			endm
	all_forms
