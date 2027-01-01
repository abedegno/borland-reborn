; in BCC: 19 at 0000
; in the IDE: 146 at 044A
; opts: /ml /m2
; INLINASM.ASM: the built-in assembler, its parser. It turns the text of one instruction into code; before it, BCC needed TASM for asm.
;	ASM_ASSEMBLE_STATEMENT	one statement: a label, prefixes and an instruction, or DB, DW, DD
;	parse_operand ...	the expressions of the operands: a routine for each level of the operators, the weakest first
;	NEXT_TOKEN ...		words, numbers and strings
; The other files:
;	ASMENCOD.ASM		the code of an instruction, from its entry in the table and its operands
;	ASMOPTAB.ASM		the table of the instructions
;	ASMKEYTB.ASM		the table of registers and operators
;	ASMOPND.C		what it asks of the compiler: names, and places for the bytes
;	ASMDEFS.INC		tokens, operands and the variables of a statement
; The version at the end calls it BASM. It can do things that C never asks for (the members of f_name, FAR functions, labels):
; probably Turbo Pascal has the same one.
; SI is the operand that a routine works on, DI the second one; DH is the token that comes next. SS is DS.

		extrn	DECODE_ASM_SYMBOL:far
		extrn	DEFINE_ASM_LABEL:far
		extrn	EMIT_ASM_8087:far
		extrn	EMIT_ASM_BYTE:far
		extrn	EMIT_ASM_FIXUP:far
		extrn	EMIT_ASM_SHORT_JUMP:far

CODE8		segment word public 'LATE_CODE'
		assume	cs:CODE8, ds:nothing, ss:nothing
		include	ASMDEFS.INC

		extrn	ENCODE_INSTRUCTION:near
		extrn	IMMEDIATE_BYTE:near
		extrn	IMMEDIATE_WORD:near
		extrn	PUT_PREFIXES:near
		extrn	QUEUE_RECORD:near
		extrn	INSTRUCTION_TABLE:near
		extrn	KEYWORD_TABLE:near

		public	ASM_ASSEMBLE_STATEMENT
		public	FAIL_AT_TOKEN
		public	FAIL_NOT_MEMBER
		public	FAIL_ZERO_DIVISION
		public	FAIL_DIGIT
		public	FAIL_STRING
		public	FAIL_TWO_SYMBOLS
		public	FAIL_NOT_TYPE
		public	FAIL_NOT_CONSTANT
		public	FAIL_MEMORY
		public	FAIL_STACK
		public	FAIL_COMBINATION
		public	FAIL_NEEDS_186
		public	FAIL_OVERFLOW
		public	FAIL_REGISTER
		public	FAIL_SIZES
		public	FAIL_SYNTAX

; operators of one level, for find_operator. A routine is kept as its distance from the table.
operators	macro	name
name		label	byte
this_table	equ	<name>
		endm
operator	macro	token, routine
		db	token
		dw	routine - this_table
		endm
end_operators	macro
		db	0
		endm

; int ASM_ASSEMBLE_STATEMENT(char far *far *text, unsigned length, int mode)
; 0, a negative ERROR_... with *text at the place of the error, or the positive number of an error that has been reported
ASM_ASSEMBLE_STATEMENT	proc	far
		push	bp
		mov	bp, sp
		sub	sp, size Frame
		call	init_statement
		mov	[frame].f_want_mnemonic, 1
		call	next_token
		mov	ax, [frame].f_text
		mov	[frame].f_token_at, ax
		call	parse_label
		call	parse_prefixes
		dec	[frame].f_want_mnemonic
		call	parse_data
		je	write_statement
		mov	al, T_END
		call	accept_token
		je	parse_instruction
		call	PUT_PREFIXES			; a prefix alone
		jmp	short write_statement
parse_instruction:
		mov	al, T_MNEMONIC
		call	expect_token
		call	parse_operands
		call	ENCODE_INSTRUCTION
write_statement:
		call	write_queue
		xor	ax, ax
end_statement:					; also from fail, whatever is on the stack
		mov	cx, [frame].f_text
		lds	bx, text_parameter
		mov	[bx], cx
		mov	si, [frame].f_saved_si
		mov	di, [frame].f_saved_di
		mov	sp, bp
		pop	bp
		retf	8
ASM_ASSEMBLE_STATEMENT	endp

init_statement	proc	near
		mov	[frame].f_saved_si, si
		mov	[frame].f_saved_di, di
		lea	ax, [bp - size Frame - STACK_FOR_EXPRESSIONS]
		mov	[frame].f_stack_limit, ax
		les	bx, text_parameter
		les	bx, es:[bx]
		mov	[frame].f_text, bx
		mov	[frame].f_text+2, es
		xor	ax, ax
		mov	[frame].f_token_at, ax
		mov	[frame].f_structure, ax
		mov	[frame].f_structure+2, ax
		mov	word ptr [frame].f_prefixes, ax
		mov	[frame].f_queue_size, ax
		mov	[frame].f_opcode_waits, al
		ret
init_statement	endp

; gives everything in the queue to the compiler
write_queue	proc	near
		lea	si, [frame].f_queue
write_record:
		sub	[frame].f_queue_size, size QueueRecord
		jc	queue_written
		cld
		push	si
		xor	ax, ax
		lodsb					; queue_kind
		mov	bx, ax
		lodsb					; queue_detail
		mov	cx, ax
		lodsw					; queue_value to AX and DX
		xchg	ax, dx
		lodsw
		xchg	ax, dx
		dec	bx
		js	write_byte
		je	write_fixup
		dec	bx
		je	write_short_jump
		push	ax
		mov	ax, cx
		and	cl, 0FEh			; the prefix
		push	cx
		and	al, 1				; for the emulator
		push	ax
		call	far ptr EMIT_ASM_8087
		jmp	short record_written
write_byte:
		push	ax
		call	far ptr EMIT_ASM_BYTE
		jmp	short record_written
write_fixup:
		push	cx
		push	word ptr [si+2]			; queue_symbol
		push	word ptr [si]
		push	dx
		push	ax
		call	far ptr EMIT_ASM_FIXUP
		jmp	short record_written
write_short_jump:
		push	ax
		push	word ptr [si+2]
		push	word ptr [si]
		call	far ptr EMIT_ASM_SHORT_JUMP
record_written:
		or	ax, ax
		je	write_next
		jmp	FAIL_AT_TOKEN
write_next:
		pop	si
		add	si, size QueueRecord
		jmp	short write_record
queue_written:
		mov	[frame].f_queue_size, 0
		ret
write_queue	endp

; LOCK, REP, SEGES ...: they wait in f_prefixes. There is no test for too many.
parse_prefixes	proc	near
		cmp	dh, T_MNEMONIC
		jne	no_prefix
		mov	bx, [frame].f_instruction
		cmp	byte ptr cs:[bx], FORM_PREFIX + FLAG_MORE
		jne	no_prefix
		mov	al, cs:[bx+2]
		mov	cx, MAX_PREFIXES
		lea	bx, [frame].f_prefixes-1
find_end_of_prefixes:
		inc	bx
		cmp	byte ptr [bx], 0
		loopnz	find_end_of_prefixes
		mov	ah, 0
		mov	[bx], ax			; with a new 0 behind it
		call	next_token
		jmp	short parse_prefixes
no_prefix:
		ret
parse_prefixes	endp

; DB, DW and DD with everything behind them. ZF when it was one.
parse_data	proc	near
		cmp	dh, T_MNEMONIC
		jne	no_data
		mov	bx, [frame].f_instruction
		mov	ax, cs:[bx]
		cmp	al, FORM_DATA + FLAG_MORE
		jne	no_data
		mov	[frame].f_data_size, ah
		cmp	word ptr [frame].f_prefixes, 0
		je	begin_data
		jmp	FAIL_SYNTAX
begin_data:
		call	next_token
next_data:
		lea	si, [frame].f_first
		call	parse_operand
		push	dx
		call	put_data
		call	write_queue
		pop	dx
		mov	al, ','
		call	accept_token
		jne	next_data
		mov	al, T_END
		call	expect_token
		xor	ax, ax
no_data:
		ret
parse_data	endp

; puts the operand SI into the queue as f_data_size says
put_data	proc	near
		mov	di, si
		mov	ax, [si].op_value
		mov	dx, [si].op_value+2
		mov	cx, [si].op_symbol
		or	cx, [si].op_symbol+2
		cmp	[frame].f_data_size, 2
		je	put_dw
		ja	put_dd
		or	cx, cx
		je	put_db
		jmp	FAIL_SIZES
put_db:
		lea	si, [frame].f_string_length
		cmp	byte ptr [si], 0
		jne	put_string
		call	IMMEDIATE_BYTE
		jne	data_overflow
		jmp	short put_data_byte
put_string:
		xor	ax, ax
		cld
		lodsb
		xchg	ax, cx
		jcxz	string_done
string_loop:
		cld
		lodsb
		push	si
		push	cx
		call	put_data_byte
		call	write_queue
		pop	cx
		pop	si
		loop	string_loop
string_done:
		ret

put_dw:
		cmp	[frame].f_string_length, 2
		ja	data_string_too_long
		call	IMMEDIATE_WORD
		jcxz	put_data_word
		mov	bx, FIXUP_OFFSET*100h + QUEUE_FIXUP
		cmp	[si].op_fixup, bh
		jc	put_dw_symbol
		mov	bh, [si].op_fixup
put_dw_symbol:
		xchg	ax, cx
		mov	ax, [frame + f_first].op_symbol
		mov	[frame].f_fixup_symbol, ax
		mov	ax, [frame + f_first].op_symbol+2
		mov	[frame].f_fixup_symbol+2, ax
		jmp	QUEUE_RECORD

put_dd:
		cmp	[frame].f_string_length, 4
		ja	data_string_too_long
		jcxz	put_dd_constant
		xchg	ax, cx
		mov	ax, [frame + f_first].op_symbol
		mov	[frame].f_fixup_symbol, ax
		mov	ax, [frame + f_first].op_symbol+2
		mov	[frame].f_fixup_symbol+2, ax
		mov	bx, FIXUP_FAR*100h + QUEUE_FIXUP
		cmp	[si].op_fixup, 0
		je	put_data_record
		mov	bh, [si].op_fixup		; OFFSET or SEG: one word, and the upper word of the number
		call	QUEUE_RECORD
		jmp	short put_upper_word
put_dd_constant:
		call	put_data_word
put_upper_word:
		xchg	ax, dx
put_data_word:
		call	put_data_byte
		xchg	al, ah
put_data_byte:
		mov	bl, QUEUE_BYTE
		mov	cx, ax
put_data_record:
		call	QUEUE_RECORD
		ret
data_overflow:
		jmp	FAIL_OVERFLOW
data_string_too_long:
		jmp	FAIL_STRING
put_data	endp

; a word and a colon: the word is in f_word
parse_label	proc	near
		call	peek_char_not_blank
		cmp	al, ':'
		jne	no_label
		lea	bx, [frame].f_word_length
		push	ss
		push	bx
		call	far ptr DEFINE_ASM_LABEL
		jne	FAIL_AT_TOKEN
		call	next_token
		mov	al, ':'
		call	expect_token
no_label:
		ret
parse_label	endp

; The operands of an instruction, to the end of the statement. When only one of the first two has a size the other gets it, too.
parse_operands	proc	near
		mov	[frame].f_operand_count, 0
		mov	ax, [frame].f_token_at
		mov	[frame].f_first_at, ax
		mov	al, T_END
		call	accept_token
		jne	operands_done
		lea	si, [frame].f_first
		call	parse_operand
		inc	[frame].f_operand_count
		mov	al, T_END
		call	accept_token
		jne	operands_done
		mov	al, ','
		call	expect_token
		mov	ax, [frame].f_token_at
		mov	[frame].f_second_at, ax
		lea	si, [frame].f_second
		call	parse_operand
		inc	[frame].f_operand_count
		lea	si, [frame].f_first
		lea	di, [frame].f_second
		mov	ax, [si].op_size
		mov	cx, [di].op_size
		mov	[frame].f_second_size, cx
		jcxz	size_for_second
		or	ax, ax
		jne	sizes_done
		xchg	[si].op_size, cx
		jmp	short sizes_done
size_for_second:
		xchg	[di].op_size, ax
sizes_done:
		mov	al, T_END
		call	accept_token
		jne	operands_done
		mov	al, ','
		call	expect_token
		lea	si, [frame].f_third
		call	parse_operand
		inc	[frame].f_operand_count
		mov	al, T_END
		call	expect_token
operands_done:
		ret
parse_operands	endp

; Errors: they leave the statement from any depth.
fail		proc	near
		cbw
FAIL_AT_TOKEN:					; AX is the result
		push	[frame].f_token_at
		pop	[frame].f_text
		jmp	end_statement
FAIL_NOT_MEMBER:
		mov	al, ERROR_NOT_MEMBER
		jmp	short fail
FAIL_ZERO_DIVISION:
		mov	al, ERROR_ZERO_DIVISION
		jmp	short fail
FAIL_NEEDS_186:
		mov	al, ERROR_NEEDS_186
		jmp	short fail
FAIL_COMBINATION:
		mov	al, ERROR_COMBINATION
		jmp	short fail
FAIL_DIGIT:
		mov	al, ERROR_DIGIT
		jmp	short fail
FAIL_STRING:
		mov	al, ERROR_STRING
		jmp	short fail
FAIL_OVERFLOW:
		mov	al, ERROR_OVERFLOW
		jmp	short fail
FAIL_REGISTER:
		mov	al, ERROR_REGISTER
		jmp	short fail
FAIL_TWO_SYMBOLS:
		mov	al, ERROR_TWO_SYMBOLS
		jmp	short fail
FAIL_NOT_TYPE:					; nothing comes here
		mov	al, ERROR_NOT_TYPE
		jmp	short fail
FAIL_NOT_CONSTANT:
		mov	al, ERROR_NOT_CONSTANT
		jmp	short fail
FAIL_MEMORY:
		mov	al, ERROR_MEMORY
		jmp	short fail
FAIL_SIZES:
		mov	al, ERROR_SIZES
		jmp	short fail
FAIL_STACK:
		mov	al, ERROR_STACK
		jmp	short fail
FAIL_SYNTAX:
		mov	al, ERROR_SYNTAX
		jmp	short fail

check_stack:
		cmp	sp, [frame].f_stack_limit
		jbe	FAIL_STACK
		ret
fail		endp

;---------------------------------------------------------------- expressions

; Reads an operand into SI. Each routine reads its first part with the routine of the next level; while one of its own operators
; follows, it reads another part into an operand on the stack and puts the two together.
parse_operand	proc	near
		call	check_stack
		call	clear_operand
		call	parse_or
		cmp	[si].op_class, T_MEMORY
		jne	operand_parsed
		test	[si].op_address, ADDRESS_MEMORY
		je	FAIL_MEMORY
operand_parsed:
		ret
parse_operand	endp

; OR, XOR
parse_or	proc	near
		call	parse_and
or_loop:
		mov	bx, offset or_operators
		call	find_operator
		je	or_done
		call	need_constant
		call	push_operand
		call	parse_and
		call	need_constant
		call	pop_operand
		mov	ax, [di].op_value
		mov	cx, [di].op_value+2
		call	bx
		add	sp, size Operand
		jmp	short or_loop
or_done:
		ret
parse_or	endp

do_or		proc	near
		or	[si].op_value, ax
		or	[si].op_value+2, cx
		ret
do_or		endp

do_xor		proc	near
		xor	[si].op_value, ax
		xor	[si].op_value+2, cx
		ret
do_xor		endp

		operators or_operators
		operator T_OR, do_or
		operator T_XOR, do_xor
		end_operators

; AND
parse_and	proc	near
		call	parse_not
and_loop:
		mov	al, T_AND
		call	accept_token
		je	and_done
		call	need_constant
		call	push_operand
		call	parse_not
		call	need_constant
		call	pop_operand
		mov	ax, [di].op_value
		and	[si].op_value, ax
		mov	ax, [di].op_value+2
		and	[si].op_value+2, ax
		add	sp, size Operand
		jmp	short and_loop
and_done:
		ret
parse_and	endp

; NOT before its operand
parse_not	proc	near
		call	check_stack
		mov	bx, offset not_operator
		call	find_operator
		je	parse_sum
		call	parse_not
		call	need_constant
		not	[si].op_value
		not	[si].op_value+2
		mov	[frame].f_string_length, 0	; not a string for DB any more
		ret
parse_not	endp

		operators not_operator
		operator T_NOT, not_operator		; (no routine: there is only one operator)
		end_operators

; + and - between two parts
parse_sum	proc	near
		call	parse_product
sum_loop:
		mov	bx, offset sum_operators
		call	find_operator
		je	sum_done
		call	push_operand
		call	parse_product
		call	pop_operand
		call	bx
		add	sp, size Operand
		jmp	short sum_loop
do_subtract:
		xchg	si, di
		call	need_known_value
		xchg	si, di
		neg	[di].op_value
		adc	[di].op_value+2, 0
		neg	[di].op_value+2
do_add:
		call	add_operands
		mov	[frame].f_string_length, 0
sum_done:
		ret
parse_sum	endp

		operators sum_operators
		operator '+', do_add
		operator '-', do_subtract
		end_operators

; *, /, MOD, SHR, SHL: 32 bits with a sign
parse_product	proc	near
		call	parse_pointer
product_loop:
		mov	bx, offset product_operators
		call	find_operator
		je	product_done
		call	need_constant
		call	push_operand
		call	parse_pointer
		call	need_constant
		call	pop_operand
		push	dx
		mov	ax, [si].op_value
		mov	dx, [si].op_value+2
		mov	cx, [di].op_value
		call	bx
		mov	[si].op_value, ax
		mov	[si].op_value+2, dx
		pop	dx
		add	sp, size Operand
		jmp	short product_loop

; a negative count shifts the other way
shift_right_after_all:
		neg	cx
do_shr:
		and	cx, 803Fh			; the sign, and 0 to 63
		js	shift_left_after_all
		je	product_done
shr_loop:
		shr	dx, 1
		rcr	ax, 1
		loop	shr_loop
		ret
shift_left_after_all:
		neg	cx
		jo	product_done
do_shl:
		and	cx, 803Fh
		js	shift_right_after_all
		je	product_done
shl_loop:
		shl	ax, 1
		rcl	dx, 1
		loop	shl_loop
product_done:
		ret
do_multiply:
		mov	bx, [di].op_value+2
		jmp	multiply
do_divide:
		mov	bx, [di].op_value+2
		jmp	divide
do_mod:
		call	do_divide
		xchg	ax, cx
		xchg	dx, bx
		ret
parse_product	endp

		operators product_operators
		operator '*', do_multiply
		operator '/', do_divide
		operator T_MOD, do_mod
		operator T_SHR, do_shr
		operator T_SHL, do_shl
		end_operators

; OFFSET, SEG and TYPE before the operand, and then PTR and a segment register with a colon
parse_pointer	proc	near
		call	check_stack
		mov	bx, offset address_operators
		call	find_operator
		je	no_address_operator
		push	bx				; it returns to the routine of the operator
		call	clear_operand
		jmp	short parse_pointer
no_address_operator:
		call	parse_sign
		mov	al, T_PTR
		call	accept_token
		jne	size_ptr
		cmp	[si].op_register, KIND_SEGMENT
		jne	pointer_done
		cmp	[si].op_class, T_REGISTER
		jne	pointer_done
		mov	al, ':'
		call	accept_token
		je	pointer_done
		push	word ptr [si].op_number
		call	clear_operand
		call	parse_pointer
		pop	ax
		mov	cl, 3
		shl	al, cl
		or	al, PREFIX_ES			; 26h, 2Eh, 36h, 3Eh: ES, CS, SS, DS
		mov	[si].op_segment, al
		or	[si].op_address, ADDRESS_MEMORY
		call	make_memory
		jmp	short pointer_done
size_ptr:					; the size from the left, everything else from the right
		call	push_operand
		call	parse_pointer
		call	pop_operand
		push	[si].op_size
		push	[si].op_structure
		push	[si].op_structure+2
		call	copy_operand
		pop	[si].op_structure+2
		pop	[si].op_structure
		pop	[si].op_size
		mov	[si].op_class, T_MEMORY
		or	[si].op_address, ADDRESS_MEMORY
		add	sp, size Operand
pointer_done:
		ret
parse_pointer	endp

do_offset	proc	near
		mov	[si].op_fixup, FIXUP_OFFSET
		jmp	short address_to_constant
do_seg:
		mov	[si].op_fixup, FIXUP_SEGMENT
		mov	ax, [si].op_value+2
		mov	[si].op_value, ax
		jmp	short address_to_constant
do_type:
		mov	ax, [si].op_size
		mov	[si].op_value, ax
		xor	ax, ax
		mov	[si].op_symbol, ax
		mov	[si].op_symbol+2, ax
address_to_constant:
		mov	[si].op_class, T_CONSTANT
		xor	bx, bx
		mov	[si].op_address, bl
		mov	[si].op_segment, bl
		mov	[si].op_value+2, bx
		mov	[si].op_size, bx
		mov	ax, [si].op_symbol
		or	ax, [si].op_symbol+2
		jne	pointer_done
		mov	[si].op_fixup, bl
		ret
do_offset	endp

		operators address_operators
		operator T_OFFSET, do_offset
		operator T_SEG, do_seg
		operator T_TYPE, do_type
		end_operators

; + and - before an operand
parse_sign	proc	near
		mov	bx, offset sign_operators
		call	find_operator
		je	parse_half
		call	check_stack
		push	bx				; the routine of the sign comes after the operand
		jmp	short parse_sign
do_minus:
		call	need_known_value
		neg	[si].op_value
		adc	[si].op_value+2, 0
		neg	[si].op_value+2
do_plus:
		mov	[frame].f_string_length, 0
		ret
parse_sign	endp

		operators sign_operators
		operator '+', do_plus
		operator '-', do_minus
		end_operators

; HIGH and LOW
parse_half	proc	near
		mov	bx, offset half_operators
		call	find_operator
		je	parse_indexed
		call	check_stack
		push	bx
		jmp	short parse_half
do_high:
		mov	cl, 8
		ror	[si].op_value, cl
do_low:
		mov	byte ptr [si].op_value+1, 0
		mov	[si].op_value+2, 0
		ret
parse_half	endp

		operators half_operators
		operator T_HIGH, do_high
		operator T_LOW, do_low
		end_operators

; A part with [...], (...) or a point and a member behind it. They are added to it.
parse_indexed	proc	near
		call	check_stack
		call	parse_bracket
index_loop:
		cmp	dh, '.'
		je	add_member
		cmp	dh, '['
		je	add_index
		cmp	dh, '('
		je	add_index
		ret
parse_indexed	endp

add_index	proc	near
		call	push_operand
		call	parse_bracket
		call	pop_operand
		mov	cx, [si].op_size		; the size before the bracket counts
		jcxz	add_the_index
		mov	[di].op_size, 0
add_the_index:
		call	add_operands
		add	sp, size Operand
		jmp short index_loop
add_member:
		mov	ax, [si].op_structure
		mov	[frame].f_structure, ax
		mov	ax, [si].op_structure+2
		mov	[frame].f_structure+2, ax
		xor	ax, ax
		mov	[si].op_structure, ax
		mov	[si].op_structure+2, ax
		call	next_token
		call	push_operand
		call	parse_pointer
		call	pop_operand
		cmp	[di].op_class, T_REGISTER
		jne	member_read
		jmp	FAIL_NOT_MEMBER
member_read:
		mov	cx, [di].op_size		; here the size of the member counts
		jcxz	add_the_member
		mov	[si].op_size, 0
add_the_member:
		call	add_operands
		add	sp, size Operand
		jmp short index_loop

parse_bracket:
		mov	bx, offset brackets
		call	find_operator
		je	parse_term
		push	bx				; the routine that reads the other bracket
		call	parse_or
		ret
add_index	endp

end_bracket	proc	near
		mov	al, ')'
		jmp	short expect_bracket
end_square_bracket:
		call	make_memory
		or	[si].op_address, ADDRESS_MEMORY
		mov	al, ']'
expect_bracket:
		jmp	expect_token
end_bracket	endp

		operators brackets
		operator '(', end_bracket
		operator '[', end_square_bracket
		end_operators

; one token: a register, a number, a name or the word of a size
parse_term	proc	near
		call	term_to_operand
		jmp	next_token
term_to_operand:
		mov	[si].op_class, dh
		cmp	dh, T_REGISTER
		je	register_term
		cmp	dh, T_CONSTANT
		je	constant_term
		cmp	dh, T_SYMBOL
		je	symbol_term
		cmp	dh, T_SIZE
		je	size_term
		jmp	FAIL_SYNTAX
register_term:
		mov	ax, word ptr [frame].f_register
		mov	word ptr [si].op_register, ax
		dec	al
		js	size_of_byte
		jne	size_done			; a segment register or one of the 8087 has none
		inc	[si].op_size
size_of_byte:
		inc	[si].op_size
size_done:
		ret
parse_term	endp

size_term	proc	near
		mov	[si].op_class, T_CONSTANT
		mov	ax, [frame].f_value
		mov	[si].op_size, ax
		ret
size_term	endp

constant_term	proc	near
		mov	ax, [frame].f_value
		mov	[si].op_value, ax
		mov	ax, [frame].f_value+2
		mov	[si].op_value+2, ax
		ret
constant_term	endp

symbol_term	proc	near
		mov	[si].op_class, T_MEMORY
		mov	ax, [frame + f_name].name_size
		mov	[si].op_size, ax
		mov	ax, [frame + f_name].name_offset
		mov	[si].op_value, ax
		mov	ax, [frame + f_name].name_offset+2
		mov	[si].op_value+2, ax
		mov	ax, [frame].f_structure
		mov	[si].op_structure, ax
		mov	ax, [frame].f_structure+2
		mov	[si].op_structure+2, ax
		xor	ax, ax
		mov	[frame].f_structure, ax
		mov	[frame].f_structure+2, ax
		mov	ax, [frame + f_name].name_symbol
		mov	cx, [frame + f_name].name_symbol+2
		inc	cx
		je	term_without_symbol
		dec	cx
		mov	[si].op_symbol, ax
		mov	[si].op_symbol+2, cx
		test	[frame + f_name].name_in_code, 1
		je	symbol_is_memory
		mov	[si].op_segment, PREFIX_CS
symbol_is_memory:
		or	[si].op_address, ADDRESS_MEMORY
		ret
symbol_term	endp

term_without_symbol	proc	near
		cmp	ax, NAME_ABSOLUTE
		jc	term_near_bp
		je	term_at_offset
		mov	[si].op_class, T_CONSTANT
		ret
term_without_symbol	endp

term_near_bp	proc	near
		mov	[si].op_address, ADDRESS_BP
term_at_offset:
		jmp short symbol_is_memory

; SI becomes a copy of DI
copy_operand:
		push	ds
		pop	es
		xchg	si, di
		mov	cx, size Operand / 2
		cld
		rep	movsw
		sub	si, size Operand
		sub	di, size Operand
		xchg	si, di
		ret
term_near_bp	endp

; Adds the operand DI to SI. Only one of them can have a symbol, and each address register can be there once.
add_operands	proc	near
		push	dx
		cmp	[di].op_class, T_CONSTANT
		jne	add_memory
		cmp	[si].op_class, T_CONSTANT
		je	add_values
		cmp	[si].op_class, T_REGISTER
		jne	add_memory
		cmp	[si].op_register, KIND_8087	; ST(1): the number of the register
		jne	add_memory
		mov	ax, [di].op_value
		add	[si].op_number, al
		and	[si].op_number, 7
		jmp	short operands_added
add_memory:
		call	make_memory
		xchg	si, di
		call	make_memory
		xchg	si, di
add_values:
		mov	ax, [di].op_value
		mov	bx, [di].op_value+2
		add	[si].op_value, ax
		adc	[si].op_value+2, bx
		mov	ax, [di].op_structure
		mov	dx, [di].op_structure+2
		or	ax, dx
		je	add_symbols
		mov	ax, [di].op_structure
		mov	[si].op_structure, ax
		mov	ax, [di].op_structure+2
		mov	[si].op_structure+2, ax
add_symbols:
		mov	cl, [di].op_fixup
		mov	bx, [di].op_symbol
		mov	dx, [di].op_symbol+2
		mov	ax, dx
		or	ax, bx
		je	add_sizes
		mov	[si].op_fixup, cl
		xchg	[si].op_symbol, bx
		xchg	[si].op_symbol+2, dx
		or	bx, dx
		je	add_sizes
		jmp	FAIL_TWO_SYMBOLS
add_sizes:
		mov	cx, [di].op_size
		jcxz	add_registers
		xchg	[si].op_size, cx
add_registers:
		mov	al, [di].op_address
		mov	ah, al
		and	ah, [si].op_address
		or	[si].op_address, al
		and	ah, ADDRESS_REGISTERS
		je	add_segments
		jmp	FAIL_REGISTER
add_segments:
		mov	al, [di].op_segment
		or	al, al
		je	operands_added
		cmp	[si].op_segment, 0
		jns	set_segment			; always: a prefix is below 80h. So the second one counts.
		jmp	FAIL_SYNTAX
set_segment:
		mov	[si].op_segment, al
operands_added:
		pop	dx
		ret
add_operands	endp

; A constant becomes an address, and so does a register that can be part of one.
make_memory	proc	near
		cmp	[si].op_class, T_CONSTANT
		je	set_memory
		cmp	[si].op_class, T_REGISTER
		jne	need_memory
		cmp	[si].op_register, KIND_WORD
		jne	not_for_address
		xor	bx, bx
		add	bl, [si].op_number
		add	bh, cs:address_registers[bx]
		js	not_for_address
		mov	[si].op_address, bh
		mov	[si].op_size, 0
		jmp	short set_memory
need_memory:
		cmp	[si].op_class, T_MEMORY
		je	set_memory
		jmp	FAIL_MEMORY
set_memory:
		mov	[si].op_class, T_MEMORY
		ret
make_memory	endp

address_registers	label	byte
		db	0FFh, 0FFh, 0FFh, ADDRESS_BX		; AX, CX, DX, BX
		db	0FFh, ADDRESS_BP, ADDRESS_SI, ADDRESS_DI	; SP, BP, SI, DI

not_for_address	proc	near
		jmp	FAIL_REGISTER
not_for_address	endp

; If the token is one of the operators at BX, reads the next token, and BX is the routine of the operator. ZF: it is none.
find_operator	proc	near
		mov	cx, bx
operator_loop:
		mov	al, cs:[bx]
		add	bx, 3
		or	al, al
		je	no_operator
		cmp	al, dh
		jne	operator_loop
		mov	bx, cs:[bx-2]
		add	bx, cx
		call	next_token
		or	bx, bx
no_operator:
		ret
find_operator	endp

; makes a new operand on the stack and SI its address; the old SI and BX are below it until pop_operand
push_operand	proc	near
		pop	cx
		sub	sp, size Operand
		mov	ax, sp
		push	si
		push	bx
		xchg	ax, si
		push	cx
clear_operand:
		push	ds
		pop	es
		xor	ax, ax
		mov	cx, size Operand / 2
		push	di
		lea	di, [si]
		cld
		rep	stosw
		pop	di
		ret
push_operand	endp

; SI and BX as before push_operand; DI is the operand that it made. The caller takes it from the stack.
pop_operand	proc	near
		pop	ax
		pop	bx
		pop	si
		mov	di, sp
		push	ax
		ret
pop_operand	endp

; Errors, if the operand is no number that is known now. Of an address need_known_value looks only at the symbol:
; mov ax, [bx]-[si] becomes mov ax, [bx+si].
need_known_value	proc	near
		cmp	[si].op_class, T_MEMORY
		je	need_no_symbol
need_constant:
		cmp	[si].op_class, T_CONSTANT
		jne	no_constant
need_no_symbol:
		mov	ax, [si].op_symbol
		or	ax, [si].op_symbol+2
		jne	no_constant
		ret
need_known_value	endp

no_constant	proc	near
		jmp	FAIL_NOT_CONSTANT
no_constant	endp

;---------------------------------------------------------------- tokens

; reads the next token if this one is AL. expect_token: an error if it is not; accept_token: ZF.
expect_token	proc	near
		cmp	al, dh
		je	next_token
		jmp	FAIL_SYNTAX
accept_token:
		cmp	al, dh
		je	next_token
		xor	ax, ax
		ret
expect_token	endp

; reads a token: DH, with ZF clear
next_token	proc	near
		mov	dh, T_END
		cmp	length_left, 0
		jbe	token_read
		push	si
		push	di
		push	bx
		call	read_word
		cmp	[frame].f_want_mnemonic, 1
		jne	try_punctuation
		call	find_mnemonic
		jne	token_found
try_punctuation:
		call	punctuation_token
		jne	token_found
		call	find_keyword
		jne	token_found
		call	constant_token
		jne	token_found
		cmp	[frame].f_want_mnemonic, 1
		je	token_found			; DH is 0: not known
		call	find_name
token_found:
		pop	bx
		pop	di
		pop	si
token_read:
		sub	dh, 1				; clears ZF (unless DH is 0)
		adc	dh, 1
		ret
next_token	endp

; goes on by one character of the text. AL is the next one, or 0 with ZF at the end.
next_char	proc	near
		inc	[frame].f_text
		dec	length_left
peek_char:
		xor	ax, ax
		cmp	length_left, ax
		jbe	set_text_end
		les	bx, dword ptr [frame].f_text
		add	al, es:[bx]
		je	set_text_end
		ret
next_char	endp

set_text_end	proc	near
		mov	length_left, ax
		ret
set_text_end	endp

skip_blanks	proc	near
		inc	[frame].f_text
		dec	length_left
peek_char_not_blank:
		call	peek_char
		je	blanks_skipped
		cmp	al, ' '
		jbe	skip_blanks
		cmp	al, 7Fh
		jnc	skip_blanks
blanks_skipped:
		ret
skip_blanks	endp

; Reads a word into f_word and f_upper, a string into f_string, or one character into f_word. At the end, and at END, ;, { and *),
; f_word becomes ; and nothing is left of the text. (The last three end a statement of Pascal.)
read_word	proc	near
		xor	ax, ax
		mov	word ptr [frame].f_word_length, ax
		mov	word ptr [frame].f_upper_length, ax
		mov	[frame].f_hash, al
		call	peek_char_not_blank
		mov	[frame].f_token_at, bx
		je	word_ends_statement
		call	is_word_char
		jnc	not_a_word
word_loop:
		mov	si, word ptr [frame].f_word_length
		and	si, 0FFh
		cmp	si, MAX_NAME
		je	word_is_full
		inc	[frame].f_word_length
		inc	[frame].f_upper_length
		mov	word ptr [frame+si].f_word, ax	; AH is 0
		cmp	al, 'a'
		jc	is_upper
		and	al, 5Fh
is_upper:
		mov	word ptr [frame+si].f_upper, ax
		dec	ax
		add	[frame].f_hash, al
word_is_full:
		call	next_char
		je	end_of_word
		call	is_word_char
		jc	word_loop
end_of_word:
		mov	[frame].f_word_class, WORD_NAME
		cmp	word ptr [frame].f_upper_length, 'E'*100h + 3	; END
		jne	word_read
		cmp	word ptr [frame].f_upper+1, 'DN'
		je	word_ends_statement
		jmp	short word_read
not_a_word:
		mov	[frame].f_word_class, WORD_STRING
		call	read_string
		je	word_read
		mov	[frame].f_word_class, WORD_PUNCTUATION
		inc	[frame].f_word_length
		mov	word ptr [frame].f_word, ax
		cmp	al, ';'
		je	word_ends_statement
		cmp	al, '{'
		je	word_ends_statement
		xchg	ax, dx
		call	next_char
		mov	ah, dl
		cmp	ax, '(*'
		jne	word_read
word_ends_statement:
		mov	[frame].f_word_class, WORD_PUNCTUATION
		mov	word ptr [frame].f_word_length, T_END*100h + 1
		mov	length_left, 0
		mov	ax, [frame].f_token_at
		mov	[frame].f_text, ax
word_read:
		ret
read_word	endp

; a string in ' or ", if AL is one of them. ZF: it was one.
read_string	proc	near
		mov	cl, al
		cmp	al, "'"
		je	begin_string
		cmp	al, '"'
		je	begin_string
		ret
read_string	endp

begin_string	proc	near
		mov	[frame].f_string_length, 0
		jmp	short next_string_char
add_string_char:
		mov	si, word ptr [frame].f_string_length
		and	si, 0FFh
		cmp	si, MAX_STRING
		jne	store_string_char
		jmp	FAIL_STRING
store_string_char:
		inc	[frame].f_string_length
		mov	[frame+si].f_string, al
next_string_char:
		call	next_char
		jne	in_string
		jmp	FAIL_STRING
in_string:
		cmp	al, cl
		jne	add_string_char
		call	next_char			; two quotes are one of the string
		cmp	al, cl
		je	add_string_char
		xor	ax, ax
		ret
begin_string	endp

; Characters: CF if AL is one. AX is kept.
is_word_char	proc	near
		call	is_name_char
		jnc	is_digit
		ret
is_word_char	endp

is_digit	proc	near
		push	ax
		sub	al, '9'+1
		add	al, 10
		pop	ax
		ret
is_digit	endp

is_name_char	proc	near
		call	is_letter
		jc	yes_name_char
		cmp	al, '_'
		je	yes_name_char
		cmp	al, '$'
		je	yes_name_char
		cmp	al, '@'
		je	yes_name_char
		cmp	al, '&'
		je	yes_name_char
		cmp	al, '?'
		je	yes_name_char
		clc
		ret
yes_name_char:
		stc
		ret
is_name_char	endp

is_letter	proc	near
		push	ax
		sub	al, 'Z'+1
		add	al, 26
		jc	letter_done
		sub	al, 'z'+1 - 'A'
		add	al, 26
letter_done:
		pop	ax
		ret
is_letter	endp

; Any other word is a name of the program. & before it only says that it is no word of the assembler.
find_name	proc	near
		lea	bx, [frame].f_word_length
		mov	ax, [bx]
		cmp	ah, '&'
		jne	ask_for_name
		inc	bx
		dec	al
		jne	skip_ampersand
		jmp	FAIL_SYNTAX
skip_ampersand:
		mov	[bx], al			; the length takes its place
ask_for_name:
		push	ss
		push	bx
		lea	bx, [frame].f_name
		push	ss
		push	bx
		mov	ax, [frame].f_structure
		mov	[frame + f_name].name_structure, ax
		mov	ax, [frame].f_structure+2
		mov	[frame + f_name].name_structure+2, ax
		call	far ptr DECODE_ASM_SYMBOL
		or	ax, ax
		je	name_found
		jmp	FAIL_AT_TOKEN
name_found:
		mov	ax, [frame + f_name].name_structure
		mov	[frame].f_structure, ax
		mov	ax, [frame + f_name].name_structure+2
		mov	[frame].f_structure+2, ax
		mov	dh, T_SYMBOL
		ret
find_name	endp

; The routines for the kinds of tokens: ZF if it is none of theirs.

punctuation_token	proc	near
		cmp	[frame].f_word_class, WORD_PUNCTUATION
		jne	no_punctuation
		mov	dx, word ptr [frame].f_word_length
		cmp	dl, 1
		je	punctuation_done
no_punctuation:
		xor	dx, dx
punctuation_done:
		or	dh, dh
		ret
punctuation_token	endp

; A number, or a string as a number: the last character is the lowest byte.
constant_token	proc	near
		cmp	[frame].f_word_class, WORD_NAME
		je	read_number
		ja	string_to_number
no_number:
		xor	ax, ax
		ret
constant_token	endp

; the number is in DI:DX
string_to_number	proc	near
		lea	si, [frame].f_string_length
		xor	ax, ax
		xor	di, di
		cwd
		cld
		lodsb
		xchg	ax, cx
		jcxz	number_read
string_number_loop:
		and	di, 0FFh			; only the last four characters count
		call	shift_4
		call	shift_4
		lodsb
		mov	dl, al
		loop	string_number_loop
		jmp	short number_read

; The radix is $ before the number, or H, O, B or D after it. It has to begin with a digit or $.
read_number:
		mov	[frame].f_string_length, 0
		xor	cx, cx
		mov	cl, [frame].f_upper_length
		mov	ax, word ptr [frame].f_upper
		mov	si, 1
		cmp	al, '$'
		je	hexadecimal
		dec	si
		call	is_digit
		jnc	no_number
		mov	di, cx
		mov	al, [frame+di].f_upper_length	; the last character
		call	is_digit
		mov	bx, offset add_decimal_digit
		jc	read_digits
		dec	cx
		cmp	al, 'D'
		je	read_digits
		mov	bx, offset add_binary_digit
		cmp	al, 'B'
		je	read_digits
		mov	bx, offset add_octal_digit
		cmp	al, 'O'
		je	read_digits
		cmp	al, 'H'
		jne	bad_digit
hexadecimal:
		sub	cx, si
		mov	bx, offset add_hex_digit
read_digits:
		xor	di, di
		xor	dx, dx
digit_loop:
		jcxz	number_read
		dec	cx
		inc	si
		xor	ax, ax
		mov	al, [frame+si].f_upper_length
		call	bx
		jmp	short digit_loop
number_read:
		mov	[frame].f_value, dx
		mov	[frame].f_value+2, di
		mov	dh, T_CONSTANT
		or	dh, dh
		ret
string_to_number	endp

; DI:DX = DI:DX * radix + the digit AL
add_digit	proc	near
add_binary_digit:
		call	shift_1
		sub	al, '1'+1
		add	al, 2
		jmp	short add_to_number
add_octal_digit:
		call	shift_3
		sub	al, '7'+1
		add	al, 8
		jmp	short add_to_number
add_decimal_digit:
		call	times_10
		sub	al, '9'+1
		add	al, 10
		jmp	short add_to_number
add_hex_digit:
		call	shift_4
		cmp	al, '9'+1
		jc	hex_digit
		sub	al, 'A' - '9' - 1
hex_digit:
		sub	al, '0'+16
		add	al, 16
add_to_number:
		jnc	bad_digit
		add	dx, ax
		adc	di, 0
		jc	number_overflow
		ret
add_digit	endp

times_10	proc	near
		push	ax
		call	shift_1
		push	di
		push	dx
		call	shift_2
		pop	ax
		add	dx, ax				; its carry is forgotten: dd 70000 gives 4464
		pop	ax
		add	di, ax
		jc	number_overflow
		pop	ax
		ret
times_10	endp

shift_4		proc	near
		call	shift_1
shift_3:
		call	shift_1
shift_2:
		call	shift_1
shift_1:
		add	dx, dx
		adc	di, di
		jc	number_overflow
		ret
shift_4		endp

bad_digit	proc	near
		jmp	FAIL_DIGIT
number_overflow:
		jmp	FAIL_OVERFLOW

find_mnemonic:
		call	INSTRUCTION_TABLE
		call	find_in_table
		je	no_mnemonic
		mov	[frame].f_instruction, di
		mov	dh, T_MNEMONIC
no_mnemonic:
		ret
bad_digit	endp

; registers, sizes and operators: the table has the token and a word for it
find_keyword	proc	near
		call	KEYWORD_TABLE
		call	find_in_table
		je	no_keyword
		mov	dh, cs:[di]
		inc	di
		mov	ax, cs:[di]
		mov	word ptr [frame].f_register, ax
		mov	[frame].f_value, ax
		add	ax, ax				; with its sign, for NEAR and FAR
		sbb	ax, ax
		mov	[frame].f_value+2, ax
		dec	ax				; 0 or -1 less 1: clears ZF
no_keyword:
		ret
find_keyword	endp

; Looks f_upper up in the table DI (see HASH.INC). DI is what follows the name; ZF: it is not there.
find_in_table	proc	near
		cmp	[frame].f_word_class, WORD_NAME
		jne	not_in_table
		cld
		push	cs
		pop	es
		mov	bl, [frame].f_hash
		add	bl, bl
		and	bx, es:[di]
		mov	bx, es:[bx+di+2]
		or	bx, bx
		je	not_in_table
		lea	ax, [frame].f_upper_length
		mov	dl, [frame].f_upper_length
		mov	dh, 0
		inc	dx				; the length is compared, too
entry_loop:
		lea	di, [bx+2]
		mov	si, ax
		mov	cx, dx
		repe	cmpsb
		je	table_searched
		mov	bx, es:[bx]
		or	bx, bx
		jne	entry_loop
not_in_table:
		xor	di, di
table_searched:
		or	di, di
		ret
find_in_table	endp

;---------------------------------------------------------------- numbers of 32 bits

; DX:AX *= BX:CX
multiply	proc	near
		push	si
		push	di
		mov	si, ax
		mov	di, dx
		mul	cx
		push	ax
		push	dx
		mov	ax, si
		mul	bx
		xchg	ax, bx
		xchg	ax, di
		mul	cx
		pop	dx
		add	dx, bx
		add	dx, ax
		pop	ax
		pop	di
		pop	si
		ret
multiply	endp

; DX:AX /= BX:CX, and the remainder in BX:CX
divide		proc	near
		push	si
		push	di
		push	bp
		mov	si, cx
		or	si, bx
		jne	divisor_not_0
		jmp	FAIL_ZERO_DIVISION
divisor_not_0:
		or	bx, bx
		pushf
		jns	divisor_positive
		neg	cx
		adc	bx, 0
		neg	bx
divisor_positive:
		or	dx, dx
		pushf
		jns	dividend_positive
		neg	ax
		adc	dx, 0
		neg	dx
dividend_positive:
		mov	si, cx
		mov	di, bx
		xor	cx, cx
		xor	bx, bx
		mov	bp, 33
divide_loop:
		rcl	cx, 1
		rcl	bx, 1
		sub	cx, si
		sbb	bx, di
		jnc	divide_bit
		add	cx, si
		adc	bx, di
divide_bit:
		cmc
		rcl	ax, 1
		rcl	dx, 1
		dec	bp
		jne	divide_loop
		popf
		jns	dividend_was_positive
		neg	cx
		adc	bx, 0
		neg	bx
		popf
		jns	negate_quotient
		jmp	short division_done
dividend_was_positive:
		popf
		jns	division_done
negate_quotient:
		neg	ax
		adc	dx, 0
		neg	dx
division_done:
		pop	bp
		pop	di
		pop	si
		ret
divide		endp

; The mark that Borland's programs and libraries have: version 1.1
		db	'$*$*$*', 1, 0, 1, 1, 'BASM', 0, 0

CODE8		ends
		end
