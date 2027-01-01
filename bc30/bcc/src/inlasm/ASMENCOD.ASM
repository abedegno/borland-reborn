; in BCC: 19 at 0B58
; in the IDE: 146 at 0FA2
; opts: /ml /m2
; ASMENCOD.ASM: the code of an instruction, for the built-in assembler (INLINASM.ASM).
; ENCODE_INSTRUCTION goes through the forms that the instruction has in ASMOPTAB.ASM. Each form has a routine here that looks at the
; operands: if they are right for it, the routine puts the code into the queue. The handlers are called with
;	SI	the first operand, AH its class (T_...)
;	DI	the second one, AL its class
; and return ZF when the form was right. Then nothing but the last byte of the code may be waiting in f_opcode: it is held back because
; the registers and sizes that are found later are put into its bits.
; A handler that gives up after it has begun leaves its bytes in the queue: the next form empties it.

CODE8		segment word public 'LATE_CODE'
		assume	cs:CODE8, ds:nothing, ss:nothing
		include	ASMDEFS.INC

		extrn	FAIL_COMBINATION:near
		extrn	FAIL_NEEDS_186:near
		extrn	FAIL_OVERFLOW:near
		extrn	FAIL_REGISTER:near
		extrn	FAIL_SIZES:near
		extrn	FAIL_SYNTAX:near

		public	ENCODE_INSTRUCTION
		public	IMMEDIATE_BYTE
		public	IMMEDIATE_WORD
		public	PUT_PREFIXES
		public	QUEUE_RECORD

CONSTANT	equ	T_CONSTANT		; for the classes of two operands: REGISTER*100h + MEMORY
REGISTER	equ	T_REGISTER
MEMORY		equ	T_MEMORY

; f_instruction is the entry of the table, f_first to f_third are the operands
ENCODE_INSTRUCTION	proc	near
		xor	ax, ax
		mov	[frame].f_queue_size, ax
		mov	[frame].f_opcode_waits, al
		mov	[frame].f_direction, al
		mov	[frame].f_prefix, al
		mov	bx, [frame].f_instruction
		mov	bx, cs:[bx]
		mov	cl, 6				; MASK_OPERANDS
		shr	bh, cl
		cmp	bh, [frame].f_operand_count
		jne	next_form
		lea	si, [frame].f_first
		lea	di, [frame].f_second
		mov	ah, [si].op_class
		mov	al, [di].op_class
		and	bx, MASK_NUMBER
		call	form_handlers[bx]
		je	form_found
next_form:
		call	opcode_length
		test	byte ptr cs:[bx], FLAG_MORE
		je	no_form_left
		add	ax, 2
		add	[frame].f_instruction, ax
		jmp	short ENCODE_INSTRUCTION
form_found:
		mov	bx, [frame].f_instruction
		test	byte ptr cs:[bx+1], FLAG_186/100h
		je	instruction_done
		test	byte ptr mode, MODE_186
		jne	instruction_done
		mov	ax, [frame].f_first_at
		mov	[frame].f_token_at, ax
		jmp	FAIL_NEEDS_186
instruction_done:
		call	flush_opcode
		ret
no_form_left:
		mov	ax, [frame].f_first_at
		cmp	[frame].f_operand_count, 1
		jle	error_is_there
		mov	ax, [frame].f_second_at
error_is_there:
		mov	[frame].f_token_at, ax
		jle	wrong_combination
		mov	ax, [frame + f_first].op_size
		cmp	ax, [frame + f_second].op_size
		je	wrong_combination
		jmp	FAIL_SIZES
wrong_combination:
		jmp	FAIL_COMBINATION
ENCODE_INSTRUCTION	endp

;---------------------------------------------------------------- the handlers of the forms. See all_forms in ASMDEFS.INC.

no_operands	proc	near
		call	put_opcode
		xor	ax, ax
		ret
no_operands	endp

; prefixes and DB: INLINASM.ASM has dealt with them, and they cannot stand here
never		proc	near
		jmp	FAIL_SYNTAX
never		endp

near_indirect	proc	near
		call	decode_rm16
		jne	near_indirect_done
		call	put_opcode
		call	put_modrm
near_indirect_done:
		ret
near_indirect	endp

far_indirect	proc	near
		call	decode_rm
		jne	far_indirect_done
		cmp	al, CODE_DWORD
		jne	far_indirect_done
		call	put_opcode
		call	put_modrm
far_indirect_done:
		ret
far_indirect	endp

; a jump to a symbol; nothing can be added to it
short_symbol	proc	near
		cmp	ah, MEMORY
		jne	short_symbol_done
		cmp	[si].op_size, SIZE_CODE
		jne	short_symbol_done
		cmp	[si].op_address, ADDRESS_MEMORY	; no registers
		jne	short_symbol_done
		mov	ax, [si].op_value
		or	ax, [si].op_value+2
		jne	short_symbol_done
		call	PUT_PREFIXES
		call	opcode_length
		mov	cl, cs:[bx+2]
		mov	bx, QUEUE_SHORT_JUMP
		mov	ax, [si].op_symbol
		mov	[frame].f_fixup_symbol, ax
		mov	ax, [si].op_symbol+2
		mov	[frame].f_fixup_symbol+2, ax
		call	QUEUE_RECORD
short_symbol_done:
		ret
short_symbol	endp

near_symbol	proc	near
		mov	bh, FIXUP_NEAR
		mov	cx, SIZE_CODE
		cmp	[si].op_size, cx
		je	code_symbol
		mov	cl, low SIZE_NEAR
		jmp	short code_symbol
far_symbol:
		mov	bh, FIXUP_FAR
		mov	cx, SIZE_FAR
code_symbol:
		cmp	[si].op_size, cx
		jne	code_symbol_done
		cmp	ah, MEMORY
		jne	code_symbol_done
		cmp	[si].op_address, ADDRESS_MEMORY
		jne	code_symbol_done
		push	bx
		call	PUT_PREFIXES
		call	opcode_length
		mov	cl, cs:[bx+2]
		mov	bl, QUEUE_BYTE
		call	QUEUE_RECORD
		pop	bx
		mov	bl, QUEUE_FIXUP
		mov	cx, [si].op_value
		mov	dx, [si].op_value+2
		mov	ax, [si].op_symbol
		mov	[frame].f_fixup_symbol, ax
		mov	ax, [si].op_symbol+2
		mov	[frame].f_fixup_symbol+2, ax
		call	QUEUE_RECORD
code_symbol_done:
		ret
near_symbol	endp

; SHL and the like. The table has the code for 1; the one for a constant is 10h lower, for CL 2 higher.
rm_count	proc	near
		call	decode_rm8_16
		jne	rm_count_done
		call	put_opcode
		call	IMMEDIATE_BYTE
		jne	count_in_cl
		cmp	al, 1
		je	put_shift
		test	byte ptr mode, MODE_186
		jne	constant_count
		jmp	FAIL_NEEDS_186
constant_count:
		sub	[frame].f_opcode, 10h
		push	ax
		call	put_modrm_sized
		pop	ax
		call	put_byte
		ret
count_in_cl:
		cmp	[di].op_class, REGISTER
		jne	rm_count_done
		cmp	word ptr [di].op_register, CL_REGISTER
		jne	rm_count_done
		add	[frame].f_opcode, 2
put_shift:
		call	put_modrm_sized
rm_count_done:
		ret
rm_count	endp

reg16_ax	proc	near
		xchg	al, ah
		xchg	si, di
ax_reg16:
		cmp	ax, REGISTER*100h + REGISTER
		jne	ax_reg16_done
		cmp	word ptr [si].op_register, AX_REGISTER
		jne	ax_reg16_done
		cmp	[di].op_register, KIND_WORD
		jne	ax_reg16_done
		call	put_opcode
		mov	al, [di].op_number
		or	[frame].f_opcode, al
		xor	ax, ax
ax_reg16_done:
		ret
reg16_ax	endp

; ENTER: a word, then a byte
enter_operands	proc	near
		xchg	si, di
		call	put_opcode
		call	put_immediate_word
		jne	enter_done
		xchg	si, di
		call	put_immediate_byte
enter_done:
		ret
enter_operands	endp

; RET, with a number or without; the code is the one without
return		proc	near
		call	put_opcode
		test	word ptr mode, MODE_FAR_FUNCTION
		je	return_operand
		or	[frame].f_opcode, 8		; C3h to CBh, C2h to CAh
return_operand:
		cmp	[frame].f_operand_count, 0
		jne	return_count
		ret
return_imm:
		call	put_opcode
return_count:
		mov	di, si
		or	[frame].f_opcode, 1		; RET 0 is RET
		call	immediate_zero
		jne	put_return_count
		ret
put_return_count:
		and	[frame].f_opcode, 0FEh
		jmp	put_immediate_word
return		endp

imm16_operand	proc	near
		call	put_opcode
		xchg	si, di
		jmp	put_immediate_word
imm16_operand	endp

imm8_operand	proc	near
		xchg	si, di
		call	put_opcode
		call	immediate_signed_byte
		jne	imm8_operand_done
		call	put_byte
imm8_operand_done:
		ret
imm8_operand	endp

; IMUL with three operands
reg16_rm16_imm	proc	near
		cmp	ah, REGISTER
		jne	reg16_rm16_imm_done
		cmp	[si].op_register, KIND_WORD
		jne	reg16_rm16_imm_done
		xchg	si, di
		call	decode_rm16
		jne	reg16_rm16_imm_done
		call	put_opcode
		call	modrm_register_di
		lea	di, [frame].f_third
		call	IMMEDIATE_WORD
		jne	reg16_rm16_imm_done
		call	immediate_signed_byte
		pushf
		jne	put_imul_modrm
		or	[frame].f_opcode, 2
put_imul_modrm:
		push	ax
		call	put_modrm_register
		pop	ax
		popf
		jne	put_imul_word
		jmp	put_byte
put_imul_word:
		call	put_word
reg16_rm16_imm_done:
		ret
reg16_rm16_imm	endp

; LEA
reg16_address	proc	near
		cmp	ax, REGISTER*100h + MEMORY
		jne	reg16_address_done
		cmp	[si].op_register, KIND_WORD
		jne	reg16_address_done
		xchg	si, di
		call	decode_rm
		xchg	si, di
		jne	reg16_address_done
		mov	[frame].f_prefix, 0		; LEA needs none
		call	put_opcode
		call	modrm_register_si
		call	put_modrm_register
reg16_address_done:
		ret
reg16_address	endp

; OUT and IN
imm8_acc	proc	near
		xchg	si, di
		xchg	al, ah
acc_imm8:
		call	acc_register
		jne	acc_imm8_done
		call	put_immediate_byte
acc_imm8_done:
		ret
imm8_acc	endp

dx_acc		proc	near
		xchg	si, di
		xchg	al, ah
acc_dx:
		cmp	al, REGISTER
		jne	acc_dx_done
		cmp	word ptr [di].op_register, DX_REGISTER
		jne	acc_dx_done
		call	acc_register
acc_dx_done:
		ret
dx_acc		endp

; puts the code if SI is AL or AX
acc_register	proc	near
		cmp	ah, REGISTER
		jne	acc_register_done
		cmp	[si].op_number, 0
		jne	acc_register_done
		call	put_opcode
		mov	al, [si].op_register
		cmp	al, KIND_WORD
		ja	acc_register_done
		or	[frame].f_opcode, al
		xor	ax, ax
acc_register_done:
		ret
acc_register	endp

; INT 3 has a code of its own
interrupt	proc	near
		call	put_opcode
		mov	di, si
		call	IMMEDIATE_BYTE
		jne	interrupt_done
		cmp	al, 3
		je	interrupt_done
		inc	[frame].f_opcode
		call	put_byte
interrupt_done:
		ret
interrupt	endp

sreg_rm16	proc	near
		xchg	al, ah
		xchg	si, di
		mov	bl, [di].op_number
		sub	bl, NUMBER_CS
		jne	rm16_sreg
		dec	bx				; MOV CS is no instruction: clears ZF
		ret
rm16_sreg:
		cmp	al, REGISTER
		jne	rm16_sreg_done
		cmp	[di].op_register, KIND_SEGMENT
		jne	rm16_sreg_done
		call	decode_rm
		jne	rm16_sreg_done
		cmp	al, CODE_WORD
		je	put_rm16_sreg
		cmp	[si].op_size, 0
		jne	rm16_sreg_done
put_rm16_sreg:
		call	put_opcode
		call	modrm_register_di
		call	put_modrm_register
rm16_sreg_done:
		ret
sreg_rm16	endp

; MOV: the register is part of the code
reg_imm		proc	near
		cmp	ax, REGISTER*100h + CONSTANT
		jne	reg_imm_done
		cmp	[si].op_register, KIND_WORD
		ja	reg_imm_done
		call	put_opcode
		mov	al, [si].op_number
		or	[frame].f_opcode, al
		cmp	[si].op_register, KIND_BYTE
		je	reg_imm_byte
		or	[frame].f_opcode, 8
		jmp	put_immediate_word
reg_imm_byte:
		call	put_immediate_byte
reg_imm_done:
		ret
reg_imm		endp

rm		proc	near
		call	decode_rm8_16
		jne	rm_done
		call	put_opcode
		call	put_modrm_sized
rm_done:
		ret
rm		endp

; MOV between AL or AX and an address without registers
acc_mem		proc	near
		xchg	al, ah
		xchg	si, di
mem_acc:
		cmp	ax, MEMORY*100h + REGISTER
		jne	mem_acc_done
		cmp	[di].op_number, 0
		jne	mem_acc_done
		call	decode_absolute
		jne	mem_acc_done
		call	put_opcode
		mov	al, [di].op_register
		cmp	al, KIND_WORD
		ja	mem_acc_done
		cmp	al, [frame].f_size_code
		jne	mem_acc_done
		or	[frame].f_opcode, al
		call	put_displacement
mem_acc_done:
		ret
acc_mem		endp

; TEST and XCHG: if it doesn't go in this order, then in the other
rm_reg_alike	proc	near
		push	ax
		call	rm_reg_in_order
		pop	ax
		je	rm_reg_alike_done
		xchg	si, di
		xchg	al, ah
rm_reg_in_order:
		cmp	al, REGISTER
		jne	rm_reg_alike_done
		cmp	[di].op_register, KIND_WORD
		ja	rm_reg_alike_done
		call	decode_rm8_16
		jne	rm_reg_alike_done
		call	put_opcode
		call	modrm_register_di
		mov	al, [di].op_register
		cmp	al, [frame].f_size_code
		jne	rm_reg_alike_done
		call	put_modrm_bytes
rm_reg_alike_done:
		ret
rm_reg_alike	endp

; LDS, LES. The memory has no size or is a far pointer.
reg16_mem32	proc	near
		cmp	ax, REGISTER*100h + MEMORY
		jne	reg16_mem32_done
		cmp	[si].op_register, KIND_WORD
		jne	reg16_mem32_done
		xchg	si, di
		call	decode_rm
		cmp	[frame].f_second_size, 0
		je	put_reg16_mem32
		cmp	al, CODE_DWORD
		jne	reg16_mem32_done
put_reg16_mem32:
		call	put_opcode
		call	modrm_register_di
		call	put_modrm_register
reg16_mem32_done:
		ret
reg16_mem32	endp

reg16_rm16	proc	near
		xchg	si, di
		xchg	al, ah
rm16_reg16:
		cmp	al, REGISTER
		jne	rm16_reg16_done
		cmp	[di].op_register, KIND_WORD
		jne	rm16_reg16_done
		call	decode_rm16
		jne	rm16_reg16_done
		call	put_opcode
		call	modrm_register_di
		call	put_modrm_register
rm16_reg16_done:
		ret
reg16_rm16	endp

; LGDT ...
descriptor	proc	near
		call	decode_rm
		jne	descriptor_done
		cmp	[si].op_size, 6
		je	put_descriptor
		cmp	[si].op_size, 0
		jne	descriptor_done
put_descriptor:
		call	put_opcode
		call	put_modrm
descriptor_done:
		ret
descriptor	endp

; the most frequent form: RM, REG or REG, RM
rm_reg		proc	near
		cmp	al, REGISTER
		je	register_in_di
		cmp	ah, REGISTER
		jne	rm_reg_done
		mov	[frame].f_direction, 2
		xchg	si, di
register_in_di:
		cmp	[di].op_register, KIND_WORD
		ja	rm_reg_done
		call	decode_rm8_16
		jne	rm_reg_done
		call	put_opcode
		call	modrm_register_di
		mov	al, [di].op_register
		cmp	al, [frame].f_size_code
		jne	rm_reg_done
		call	put_modrm_bytes
rm_reg_done:
		ret
rm_reg		endp

rm16		proc	near
		call	decode_rm16
		jne	rm16_done
		call	put_opcode
		call	put_modrm
rm16_done:
		ret
rm16		endp

; ADD and the like: 80h for bytes, 81h for words, 83h for a word and a constant of one byte with a sign
rm_imm_signed	proc	near
		call	IMMEDIATE_WORD
		jne	rm_imm_signed_done
		call	decode_rm8_16
		jne	rm_imm_signed_done
		call	put_opcode
		cmp	[frame].f_size_code, CODE_BYTE
		je	imm_signed_byte
		call	immediate_signed_byte
		jne	imm_signed_word
		or	[frame].f_opcode, 2
imm_signed_byte:
		call	IMMEDIATE_BYTE
		jne	rm_imm_signed_done
		call	put_modrm_sized
		jne	rm_imm_signed_done
		call	put_immediate_byte
		jmp	short rm_imm_signed_done
imm_signed_word:
		call	put_modrm_sized
		jne	rm_imm_signed_done
		call	put_immediate_word
rm_imm_signed_done:
		ret
rm_imm_signed	endp

rm_imm		proc	near
		cmp	al, CONSTANT
		jne	rm_imm_done
		call	decode_rm8_16
		jne	rm_imm_done
		call	put_opcode
		call	put_modrm_sized
		cmp	[frame].f_size_code, CODE_WORD
		je	rm_imm_word
		jmp	put_immediate_byte
rm_imm_word:
		jmp	put_immediate_word
rm_imm_done:
		ret
rm_imm		endp

acc_imm		proc	near
		cmp	ax, REGISTER*100h + CONSTANT
		jne	acc_imm_done
		call	IMMEDIATE_WORD
		jne	acc_imm_done
		cmp	[si].op_number, 0
		jne	acc_imm_done
		cmp	[si].op_register, KIND_WORD
		ja	acc_imm_done
		jne	acc_imm_byte
		call	put_opcode
		inc	[frame].f_opcode
		call	put_immediate_word
		jmp	short acc_imm_done
acc_imm_byte:
		call	IMMEDIATE_BYTE
		jne	acc_imm_done
		call	put_opcode
		call	put_immediate_byte
acc_imm_done:
		ret
acc_imm		endp

; the register is part of the code
reg16		proc	near
		cmp	ah, REGISTER
		jne	reg16_done
		cmp	[si].op_register, KIND_WORD
		jne	reg16_done
		call	put_opcode
		mov	al, [si].op_number
		or	[frame].f_opcode, al
		xor	ax, ax
reg16_done:
		ret
reg16		endp

; POP, PUSH
sreg_not_cs	proc	near
		mov	cl, NUMBER_CS
		jmp	short sreg
any_sreg:
		mov	cl, 0FFh
sreg:
		cmp	ah, REGISTER
		jne	sreg_done
		cmp	[si].op_register, KIND_SEGMENT
		jne	sreg_done
		cmp	[si].op_number, cl
		je	wrong_sreg
		call	put_opcode
		mov	al, [si].op_number
		mov	cl, 3
		shl	al, cl
		or	[frame].f_opcode, al
		xor	ax, ax
sreg_done:
		ret
wrong_sreg:
		inc	ax				; clears ZF
		ret
sreg_not_cs	endp

; The 8087. Its instructions have two bytes of code; the first one goes into the queue as a record of its own, for the fixups of the
; emulator, and with an FWAIT before it. The 80287 waits by itself. NO_FWAIT or WITH_FWAIT before the code in the table decides it for
; both. FWAIT alone gets no second one.
fpu_ax		proc	near
		cmp	ah, REGISTER
		jne	fpu_opcode_done
		cmp	word ptr [si].op_register, AX_REGISTER
		jne	fpu_opcode_done
fpu_opcode:
		mov	al, 0
put_fpu_opcode:					; AL is put into the first byte
		xchg	ax, dx
		call	PUT_PREFIXES
		call	opcode_length
		mov	dh, 0				; 1: for the emulator, with FWAIT
		test	byte ptr mode, MODE_186
		jne	fpu_bytes
		mov	dh, 1
fpu_bytes:
		mov	cx, cs:[bx+2]
		cmp	cl, WITH_FWAIT
		ja	fpu_first_byte
		mov	dh, cl				; NO_FWAIT or WITH_FWAIT
		inc	bx
		dec	ax
		jmp	short fpu_bytes
fpu_first_byte:
		cmp	cl, FWAIT_CODE
		jne	queue_fpu
		xor	dh, dh
queue_fpu:
		or	cl, dl
		mov	ah, ch
		mov	bl, QUEUE_8087
		mov	bh, [frame].f_prefix
		mov	[frame].f_prefix, 0
		or	bh, dh
		call	QUEUE_RECORD
		dec	ax				; the number of bytes that are left: 1 or 0
		mov	[frame].f_opcode_waits, al
		mov	[frame].f_opcode, ah
		xor	ax, ax
fpu_opcode_done:
		ret
fpu_ax		endp

; Memory of the 8087: one or two sizes, CH and CL. The second one has a code that is 4 higher.
fpu_mem80	proc	near
		mov	cx, CODE_TBYTE*100h + CODE_TBYTE
		jmp	short fpu_memory
fpu_mem64:
		mov	cx, CODE_QWORD*100h + CODE_QWORD
		jmp	short fpu_memory
fpu_mem16_32:
		mov	cx, CODE_DWORD*100h + CODE_WORD
		jmp	short fpu_memory
fpu_mem16:
		cmp	[si].op_size, 0
		jne	size_is_known
		mov	[si].op_size, 2
size_is_known:
		mov	cx, CODE_WORD*100h + CODE_WORD
		jmp	short fpu_memory
fpu_mem32_64:
		mov	cx, CODE_DWORD*100h + CODE_QWORD
fpu_memory:
		cmp	ah, MEMORY
		jne	fpu_memory_done
		push	cx
		call	decode_rm
		pop	cx
		jne	fpu_memory_done
		mov	al, 0
		cmp	[frame].f_size_code, ch
		je	put_fpu_memory
		cmp	[frame].f_size_code, cl
		jne	fpu_memory_done
		or	al, 4
put_fpu_memory:
		call	put_fpu_opcode
		call	put_modrm
fpu_memory_done:
		ret
fpu_mem80	endp

; FLDENV, FSTENV; FSAVE, FRSTOR
fpu_environment	proc	near
		mov	cx, 14
		jmp	short fpu_block
fpu_state:
		mov	cx, 94
fpu_block:
		cmp	[si].op_size, cx
		je	fpu_block_size_ok
		cmp	[si].op_size, 0
		jne	fpu_block_done
fpu_block_size_ok:
		cmp	ah, MEMORY
		jne	fpu_block_done
		call	decode_rm
		jne	fpu_block_done
		call	fpu_opcode
		call	put_modrm
fpu_block_done:
		ret
fpu_environment	endp

; registers of the 8087
fpu_sti		proc	near
		mov	al, REGISTER
		jmp	short fpu_register
fpu_st_sti:
		xchg	si, di
		xchg	al, ah
fpu_sti_st:
		cmp	word ptr [di].op_register, ST_REGISTER
		jne	fpu_register_done
fpu_register:
		cmp	ax, REGISTER*100h + REGISTER
		jne	fpu_register_done
		cmp	[si].op_register, KIND_8087
		jne	fpu_register_done
		call	fpu_opcode
		mov	al, [si].op_number
		or	[frame].f_opcode, al
		xor	ax, ax
fpu_register_done:
		ret
fpu_sti		endp

;---------------------------------------------------------------- the operand that is a register or memory

; decode_rm with a test of the size. ZF: it is right.
decode_absolute	proc	near
		call	decode_rm
		jne	absolute_done
		cmp	[frame].f_mod, 1
absolute_done:
		ret
decode_absolute	endp

decode_rm8_16	proc	near
		call	decode_rm
		jne	rm8_16_done
		test	al, not CODE_WORD
rm8_16_done:
		ret
decode_rm8_16	endp

decode_rm16	proc	near
		call	decode_rm
		jne	rm16_decoded
		cmp	al, CODE_WORD
rm16_decoded:
		ret
decode_rm16	endp

; Works out f_modrm, f_disp..., f_prefix and f_size_code, which is also AL, from the operand SI. ZF: it can be one.
decode_rm	proc	near
		mov	ax, [si].op_symbol
		mov	[frame].f_disp_symbol, ax
		mov	ax, [si].op_symbol+2
		mov	[frame].f_disp_symbol+2, ax
		mov	[frame].f_disp, 0
		mov	[frame].f_prefix, 0
		cmp	[si].op_class, T_REGISTER
		je	rm_is_register
		cmp	[si].op_class, T_MEMORY
		jne	rm_decoded
		mov	al, [si].op_fixup
		or	al, al
		jne	disp_fixup_known
		inc	ax				; FIXUP_OFFSET
disp_fixup_known:
		mov	[frame].f_disp_fixup, al
		mov	ax, 6*100h + 1			; an address without registers: its modrm, and f_mod
		mov	bl, [si].op_address
		and	bx, ADDRESS_REGISTERS
		je	store_mod
		mov	ah, cs:rm_codes[bx-1]
		or	ah, ah
		jns	with_registers
		jmp	FAIL_REGISTER
with_registers:
		dec	ax
store_mod:
		mov	[frame].f_mod, al
		mov	cx, [si].op_value
		mov	[frame].f_disp, cx
		mov	cl, CODE_OTHER
		mov	bx, [si].op_size
		cmp	bx, 10
		ja	store_size_code
		mov	cl, cs:size_codes[bx]
store_size_code:
		mov	[frame].f_size_code, cl
		mov	[frame].f_modrm, ah
		mov	ah, [si].op_segment
		or	ah, ah
		je	rm_ok
		mov	al, PREFIX_DS			; the prefix that the address has without one
		cmp	[frame].f_mod, 1
		je	compare_prefix
		test	[si].op_address, ADDRESS_BP
		je	compare_prefix
		mov	al, PREFIX_SS
compare_prefix:
		cmp	al, ah
		je	rm_ok
		mov	[frame].f_prefix, ah
		jmp	short rm_ok
rm_is_register:
		mov	[frame].f_mod, 0
		mov	ax, word ptr [si].op_register
		or	ah, 0C0h
		mov	[frame].f_modrm, ah
		cmp	al, KIND_WORD
		ja	rm_decoded
		mov	[frame].f_size_code, al		; KIND_BYTE and KIND_WORD are CODE_BYTE and CODE_WORD
rm_ok:
		xor	ax, ax
rm_decoded:
		mov	al, [frame].f_size_code
		ret
decode_rm	endp

; the lowest bits of modrm, by ADDRESS_...; 0FFh: there is no such address
rm_codes	label	byte
		db	5				; DI
		db	4				; SI
		db	0FFh
		db	6				; BP
		db	3				; BP+DI
		db	2				; BP+SI
		db	0FFh
		db	7				; BX
		db	1				; BX+DI
		db	0				; BX+SI
		db	5 dup (0FFh)
; by op_size, from 0 to 10 bytes
size_codes	label	byte
		db	CODE_OTHER, CODE_BYTE, CODE_WORD, CODE_OTHER, CODE_DWORD
		db	CODE_OTHER, CODE_OTHER, CODE_OTHER, CODE_QWORD, CODE_OTHER, CODE_TBYTE

;---------------------------------------------------------------- constants: the operand DI

; ZF, and AX: a constant from -128 to 127
immediate_signed_byte	proc	near
		cmp	[di].op_class, T_CONSTANT
		jne	signed_byte_done
		cmp	[di].op_fixup, 0
		jne	signed_byte_done
		mov	al, byte ptr [di].op_value
		cbw
		cwd
		cmp	ah, byte ptr [di].op_value+1
		jne	signed_byte_done
		cmp	dx, [di].op_value+2
signed_byte_done:
		ret
immediate_signed_byte	endp

; ZF, and AL: a constant from -128 to 255
IMMEDIATE_BYTE	proc	near
		call	IMMEDIATE_WORD
		jne	byte_done
		cmp	[di].op_fixup, 0
		jne	byte_done
		or	dx, dx
		js	negative_byte
		or	ah, ah
		ret
negative_byte:
		mov	dx, ax
		cbw
		cmp	ax, dx
byte_done:
		ret
IMMEDIATE_BYTE	endp

; ZF, and AX: a constant. One that is longer than a word, with or without sign, is an error. DX is the upper word.
IMMEDIATE_WORD	proc	near
		cmp	[di].op_class, T_CONSTANT
		jne	word_done
		mov	ax, [di].op_value
		cwd
		cmp	[di].op_value+2, dx
		je	word_done
		xor	dx, dx
		cmp	[di].op_value+2, dx
		je	word_done
		jmp	FAIL_OVERFLOW
word_done:
		ret
IMMEDIATE_WORD	endp

;---------------------------------------------------------------- the bytes

; the register of SI or DI into the middle bits of modrm
modrm_register_si	proc	near
		mov	al, [si].op_number
		jmp	short modrm_register
modrm_register_di:
		mov	al, [di].op_number
modrm_register:
		shl	al, 1
		shl	al, 1
		shl	al, 1
		or	[frame].f_modrm, al
		ret
modrm_register_si	endp

; the prefixes and the code of the form; its last byte waits
put_opcode	proc	near
		call	PUT_PREFIXES
		mov	al, [frame].f_prefix
		or	al, al
		je	put_opcode_bytes
		call	put_byte
put_opcode_bytes:
		call	all_but_last
		inc	[frame].f_opcode_waits
		mov	[frame].f_opcode, al
		ret
put_opcode	endp

; AL is the last one
all_but_last	proc	near
		call	opcode_length
		xchg	ax, cx
		dec	cx
		je	fetch_byte
		js	fetch_byte
opcode_byte_loop:
		call	fetch_byte
		call	put_byte
		loop	opcode_byte_loop
fetch_byte:
		mov	al, cs:[bx+2]
		inc	bx
		ret
all_but_last	endp

; LOCK, REP and so on
PUT_PREFIXES	proc	near
		lea	bx, [frame].f_prefixes
prefix_loop:
		xor	ax, ax
		add	al, ss:[bx]
		je	prefixes_done
		call	put_byte
		inc	bx
		jmp	short prefix_loop
prefixes_done:
		ret
PUT_PREFIXES	endp

; the byte that waits goes into the queue
flush_opcode	proc	near
		push	ax
		xor	ax, ax
		xchg	[frame].f_opcode_waits, al
		or	al, al
		je	opcode_flushed
		mov	al, [frame].f_opcode
		call	put_byte
opcode_flushed:
		pop	ax
		ret
flush_opcode	endp

; ZF: the constant DI is 0
immediate_zero	proc	near
		cmp	[di].op_fixup, 0
		jne	zero_done
		call	IMMEDIATE_WORD
		jne	zero_done
		or	ax, ax
zero_done:
		ret
immediate_zero	endp

; the constant DI as a word; it can be an address. ZF: it is one.
put_immediate_word	proc	near
		mov	bh, [di].op_fixup
		or	bh, bh
		jne	put_address_word
		call	IMMEDIATE_WORD
		je	put_word
		ret
put_address_word:
		mov	bl, QUEUE_FIXUP
		mov	cx, [di].op_value
		mov	dx, [di].op_value+2
		mov	ax, [di].op_symbol
		mov	[frame].f_fixup_symbol, ax
		mov	ax, [di].op_symbol+2
		mov	[frame].f_fixup_symbol+2, ax
		call	QUEUE_RECORD
		ret
put_immediate_word	endp

put_immediate_byte	proc	near
		call	IMMEDIATE_BYTE
		je	put_byte
		ret
put_word:					; AX
		call	put_byte
		xchg	al, ah
put_byte:					; AL
		call	flush_opcode
		push	bx
		push	cx
		mov	bl, QUEUE_BYTE
		mov	cx, ax
		call	QUEUE_RECORD
		pop	cx
		pop	bx
		ret
put_immediate_byte	endp

; A record for the queue: BL its kind, BH queue_detail, CX and DX the value, f_fixup_symbol. Returns ZF.
QUEUE_RECORD	proc	near
		call	flush_opcode
		push	si
		mov	si, [frame].f_queue_size
		cmp	si, QUEUE_LENGTH * size QueueRecord
		jne	store_record
		jmp	FAIL_SYNTAX
store_record:
		mov	word ptr [frame+si+f_queue].queue_kind, bx
		mov	[frame+si+f_queue].queue_value, cx
		mov	[frame+si+f_queue].queue_value+2, dx
		push	[frame].f_fixup_symbol
		pop	[frame+si+f_queue].queue_symbol
		push	[frame].f_fixup_symbol+2
		pop	[frame+si+f_queue].queue_symbol+2
		add	[frame].f_queue_size, size QueueRecord
		pop	si
		cmp	ax, ax
		ret
QUEUE_RECORD	endp

; a displacement of two bytes
put_displacement	proc	near
		mov	ax, [frame].f_disp
		mov	cx, [frame].f_disp_symbol
		or	cx, [frame].f_disp_symbol+2
		je	put_word
		xchg	ax, cx
		xor	dx, dx
		mov	bl, QUEUE_FIXUP
		mov	bh, [frame].f_disp_fixup
		mov	ax, [frame].f_disp_symbol
		mov	[frame].f_fixup_symbol, ax
		mov	ax, [frame].f_disp_symbol+2
		mov	[frame].f_fixup_symbol+2, ax
		jmp short QUEUE_RECORD
put_displacement	endp

; The byte modrm and the displacement. The ways in:
;	put_modrm		the middle bits are in the table (MASK_REG), and the code doesn't depend on the size
;	put_modrm_sized		the same, and the lowest bit of the code is 1 for a word
;	put_modrm_register	modrm_register_... has set the middle bits; no size
;	put_modrm_bytes		the same with the size
put_modrm	proc	near
		mov	[frame].f_size_code, 0
put_modrm_sized:
		call	form_flags
		and	al, MASK_REG/100h
		or	[frame].f_modrm, al
		cmp	[frame].f_direction, 0
		je	put_modrm_bytes
		ret
put_modrm_register:
		mov	[frame].f_size_code, 0
put_modrm_bytes:
		mov	al, [frame].f_size_code
		or	al, [frame].f_direction
		or	[frame].f_opcode, al
		mov	al, [frame].f_modrm
		mov	ah, al
		and	ax, 0C7C0h			; AL: no displacement yet, or a register; AH: also the lowest bits
		cmp	al, 0C0h
		je	queue_modrm			; a register
		cmp	[frame].f_mod, 1
		je	put_disp_word
		mov	cx, [frame].f_disp_symbol
		or	cx, [frame].f_disp_symbol+2
		jne	disp_word
		mov	cx, [frame].f_disp
		cmp	ah, 6				; [bp] always has a displacement
		je	disp_byte_or_word
		jcxz	queue_modrm
disp_byte_or_word:
		mov	ax, cx
		cbw
		cmp	ax, cx
		je	disp_byte
disp_word:
		or	[frame].f_modrm, 80h
put_disp_word:
		call	queue_modrm
		call	put_displacement
		jmp	short modrm_done
disp_byte:
		or	[frame].f_modrm, 40h
		call	queue_modrm
		mov	ax, [frame].f_disp
		jmp	short queue_al
queue_modrm:
		mov	al, [frame].f_modrm
queue_al:
		call	put_byte
modrm_done:
		cmp	[frame].f_size_code, CODE_TBYTE
		ja	modrm_returns
		xor	ax, ax
modrm_returns:
		ret
put_modrm	endp

; AX: how many bytes of code the form has; BX: its place. fetch_byte reads them from there.
opcode_length	proc	near
		call	form_flags
		and	ax, MASK_BYTES/100h
		inc	ax
		ret
opcode_length	endp

; AL: the upper byte of the form
form_flags	proc	near
		mov	bx, [frame].f_instruction
		mov	al, cs:[bx+1]
		ret
form_flags	endp

		even
form_handlers	label	word
a_form		macro	name, operands, routine
		dw	routine
		endm
		all_forms

CODE8		ends
		end
