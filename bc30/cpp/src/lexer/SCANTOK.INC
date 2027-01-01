; SCANTOK.INC, a part of SCANNER.ASM: the lines of the input, blanks, and the tokens

; the tokens that begin with a class from 0 to -16: three tables, each with a pair of bytes for every second number
operators	label	byte			; the character alone
		db	2 dup (TOK_NOT)		; !
		db	2 dup (TOK_MODULO)	; %
		db	2 dup (TOK_AMPERSAND)	; &
		db	2 dup (TOK_STAR)		; *
		db	2 dup (TOK_PLUS)		; +
		db	2 dup (TOK_DIVIDE)	; /
		db	2 dup (TOK_XOR)		; ^
		db	2 dup (TOK_OR)		; |
		db	2 dup (TOK_ASSIGN)	; =
operators_equal	label	byte			; = after it
		db	2 dup (TOK_NE)		; !=
		db	2 dup (TOK_MOD_ASSIGN)	; %=
		db	2 dup (TOK_AND_ASSIGN)	; &=
		db	2 dup (TOK_MUL_ASSIGN)	; *=
		db	2 dup (TOK_ADD_ASSIGN)	; +=
		db	2 dup (TOK_DIV_ASSIGN)	; /=
		db	2 dup (TOK_XOR_ASSIGN)	; ^=
		db	2 dup (TOK_OR_ASSIGN)	; |=
		db	2 dup (TOK_EQ)		; ==
operators_twice	label	byte			; the same character after it, or 0
		db	2 dup (0)		; !!
		db	2 dup (0)		; %%
		db	2 dup (TOK_ANDAND)	; &&
		db	2 dup (0)		; **
		db	2 dup (TOK_INC)		; ++
		db	2 dup (0)		; //
		db	2 dup (0)		; ^^
		db	2 dup (TOK_OROR)		; ||
		db	2 dup (TOK_EQ)		; ==

; where READ_TOKEN goes on, by class: the lowest class first
class_handlers	label	word
		dw	argument_line_end		; C_ARG_LINE
		dw	token_colon			; C_COLON
		dw	text_blank			; C_TEXT_BLANK
		dw	text_backslash			; C_ARG_BSLASH
		dw	text_literal			; C_TEXT_QUOTE
		dw	text_slash			; C_TEXT_SLASH
		dw	text_hash			; C_TEXT_HASH
		dw	text_body_backslash		; C_TEXT_BSLASH
		dw	text_literal_complete		; C_LINE_QUOTE
		dw	text_other			; C_TEXT
		dw	token_eof			; C_EOF
		dw	one_char_token			; (-48 is not used)
		dw	one_char_token			; (-46 is not used)
		dw	token_backslash			; C_BACKSLASH
		dw	one_char_token			; (-42 is not used)
		dw	token_line_end			; C_LINE_END
		dw	token_greater			; C_GREATER
		dw	token_illegal			; C_ILLEGAL
		dw	token_less			; C_LESS
		dw	token_dot			; C_DOT
		dw	token_minus			; C_MINUS
		dw	token_apostrophe		; C_APOSTROPHE
		dw	one_char_token			; (-26 is not used)
		dw	token_quote			; C_QUOTE
		dw	token_digit			; C_DIGIT
		dw	token_letter			; C_LETTER
ifdef BCC
		dw	next_token_char			; C_BLANK
else
		dw	token_blank			; C_BLANK
endif
		dw	token_operator			; C_ASSIGN
		dw	token_operator			; C_OR
		dw	token_operator			; C_XOR
		dw	token_slash			; C_SLASH
		dw	token_operator			; C_PLUS
		dw	token_operator			; C_STAR
		dw	token_operator			; C_AMPERSAND
		dw	token_operator			; C_PERCENT
class_0		label	word
		dw	token_operator			; C_NOT

; where the token stands goes into TOKEN. DS is DGROUP; all registers are kept.
ifdef IDE					; nothing calls these two there: INPUTS.INC has others, with the column
save_place_name		equ	<save_token_line>
save_place_es_name	equ	<save_token_line_es>
else
save_place_name		equ	<save_token_place>
save_place_es_name	equ	<save_token_place_es>
endif
save_place_name	proc	near
		push	ax
		mov	ax, CURRENT_LINE
		mov	TOKEN.tok_line, ax
		mov	ax, CURRENT_FILE
		mov	TOKEN.tok_file, ax
		pop	ax
		ret
save_place_name	endp

; the same while the input is being read: ES is DGROUP
save_place_es_name	proc	near
		push	ax
		mov	ax, es:CURRENT_LINE
		mov	es:TOKEN.tok_line, ax
		mov	ax, es:CURRENT_FILE
		mov	es:TOKEN.tok_file, ax
		pop	ax
		ret
save_place_es_name	endp

; void INIT_SCANNER(void)
INIT_SCANNER	proc	far
		mov	CLASS_TABLE, offset DGROUP:CHAR_CLASSES
		mov	TEXT_POINTER, offset DGROUP:NUMBER_TEXT
		mov	al, NAME_LIMIT
		xor	ah, ah
		mov	NAME_LIMIT_WORD, ax
		mov	word ptr NEXT_TOKEN+2, seg READ_TOKEN
		mov	word ptr NEXT_TOKEN, offset READ_TOKEN
ifndef IDE
		mov	cl, ASSEMBLY_OUTPUT
		mov	ASSEMBLY_OUTPUT_TOO, cl
endif
		ret
INIT_SCANNER	endp

; reports the error AX while the input is being read: the registers of the reading are kept
report		proc	near
		push	bx
		push	dx
		push	si
		push	ds
		push	es
		pop	ds
		push	ax
		call	far ptr _REPORT_ERROR
		pop	ax
		push	ds
		pop	es
		pop	ds
		pop	si
		pop	dx
		pop	bx
		ret
report		endp

; the same for a message with one number, CX
report_with_cx	proc	near
		push	bx
		push	dx
		push	si
		push	ds
		push	es
		pop	ds
		push	cx
		push	ax
		call	far ptr _REPORT_ERROR
		pop	ax
		pop	cx
		push	ds
		pop	es
		pop	ds
		pop	si
		pop	dx
		pop	bx
		ret
report_with_cx	endp

; the same for a message with two numbers, CX and DI, or with a text at DI:CX
report_with_di_cx	proc	near
		push	bx
		push	dx
		push	si
		push	ds
		push	es
		pop	ds
		push	di
		push	cx
		push	ax
		call	far ptr _REPORT_ERROR
		add	sp, 6
		push	ds
		pop	es
		pop	ds
		pop	si
		pop	dx
		pop	bx
		ret
report_with_di_cx	endp

; the input around the innermost one goes on. DS is DGROUP; changes AX, BX, CX and ES.
leave_input	proc	near
		les	bx, INPUT
		les	bx, es:[bx].in_outer
		mov	word ptr INPUT, bx
		mov	word ptr INPUT+2, es
		mov	ax, es:[bx].in_position
		mov	cx, es:[bx].in_length
		les	bx, es:[bx].in_buffer
		add	ax, bx
		add	cx, bx
		mov	word ptr INPUT_POINTER, ax
		mov	word ptr INPUT_POINTER+2, es
		mov	INPUT_LIMIT, cx
		ret
leave_input	endp

; the next character when the buffer is used up. Out: AL, AH = 0, and SI, DS, DX and ES for reading on.
refill		proc	near
		push	es
		pop	ds
		push	bx
		call	next_input_char
		pop	bx
		reload_input
		ret
refill		endp

; counts a line, after its CR, LF or both. In: AL the CR or LF, or 0 when it is already gone. Out: SI after it.
; This is where Ctrl-C is noticed.
unless_cr:	cmp	al, CR
		je	count_line
		jmp	short end_line_unread
end_line_refill:
		push	cx
		call	refill
		pop	cx
		jmp	short end_line_next
end_line	proc	near
		or	al, al
		je	count_line
		mov	cl, al
		next_char	end_line_refill
end_line_next:	cmp	cl, CR
		jne	unless_cr
		cmp	al, LF
		je	count_line
end_line_unread:
		dec	si
count_line:	inc	es:CURRENT_LINE
		mov	ax, es:CURRENT_LINE
		mov	es:MESSAGE_LINE, ax
ifdef IDE
		inc	es:LINES_DONE		; the window shows them, every 64 lines
		test	es:LINES_DONE, 63
		je	show_progress
check_ctrl_c:
endif
		push	ds
		mov	ds, es:ctrl_c_segment
		assume	ds:CTRLC_DATA
		cmp	byte ptr ds:CTRL_C_PRESSED, 0
		pop	ds
		assume	ds:DGROUP
		jne	end_line_interrupted
new_output_line:
ifdef BCC
ifndef IDE
		cmp	es:ASSEMBLY_OUTPUT_TOO, 0
		jne	note_line_position
		ret
note_line_position:				; the source goes into the assembler text
endif
		push	bx
		push	dx
		push	si
		mov	word ptr es:INPUT_POINTER, si
		call	file_position_es
		mov	word ptr es:LINE_POSITION, ax
		mov	word ptr es:LINE_POSITION+2, dx
		pop	si
		pop	dx
		pop	bx
		ret
else
		push	bx
		push	dx
		push	si
		push	ds
		push	es
		pop	ds
		call	far ptr BEGIN_OUTPUT_LINE
		push	ds
		pop	es
		pop	ds
		pop	si
		pop	dx
		pop	bx
		ret
endif
ifdef IDE
show_progress:	cmp	es:COMPILER_USE, USE_EXPRESSION
		je	check_ctrl_c
		push	bx
		push	dx
		push	si
		push	ds
		push	es
		pop	ds
		xor	ax, ax
		push	ax
		call	far ptr STOP_COMPILING
		push	ds
		pop	es
		pop	ds
		pop	si
		pop	dx
		pop	bx
		jmp	check_ctrl_c
endif
end_line_interrupted:
		push	ds
		push	es
		pop	ds
ifdef IDE
		xor	ax, ax
		push	ax
		call	far ptr STOP_COMPILING
else
		call	far ptr EXIT_INTERRUPTED
endif
		push	ds
		pop	es
		pop	ds
		jmp	new_output_line
end_line	endp

; void _fastcall END_LINE(int c)
_END_LINE	proc	far
		push	bp
		mov	bp, sp
		reload_input
		call	end_line
		leave_reading
		pop	bp
		ret
_END_LINE	endp

; the next character that is not blank; comments and joined lines are blanks, too. With the option -Sc the blanks go to the output.
; Out: AX the character, SI after it. Four entries: two with the first character in AL, two that read it, and of each two
; the first one begins to read the input (DS is DGROUP), the second one is reading it (ES is DGROUP).
reload_skip_blanks	proc	near
		reload_input
skip_blanks_from:
		push	bx
		mov	bx, offset DGROUP:CHAR_CLASSES
		jmp	short blank_check
blank_refill:	call	refill
		jmp	short blank_check
reload_next_nonblank:
		reload_input
next_nonblank:	push	bx
		mov	bx, offset DGROUP:CHAR_CLASSES
blank_next:	next_char	blank_refill
blank_check:	mov	cl, al
		cmp	al, '/'
		je	blank_slash
		cmp	al, '\'
		je	blank_backslash
		xlat	byte ptr ss:[bx]
		cmp	al, C_BLANK
ifdef BCC
		je	blank_next
else
		je	blank_found
endif
		mov	al, cl
		xor	ah, ah
		pop	bx
		ret
ifndef BCC
blank_found:	cmp	es:OPTION_S_C, 0
		je	blank_next
		mov	al, cl
		call	echo_char
		jmp	blank_next
endif
blank_slash_refill:
		push	cx
		call	refill
		pop	cx
		jmp	short blank_slash_next
blank_slash:	next_char	blank_slash_refill
blank_slash_next:
		cmp	al, '*'
		je	blank_comment
		cmp	al, '/'
		je	blank_slash_slash
not_a_comment:	dec	si
		mov	al, cl
		pop	bx
		ret
blank_slash_slash:
		cmp	es:CPLUSPLUS, 0
		jne	blank_line_comment
		cmp	es:LANGUAGE, 0
		jne	not_a_comment
blank_line_comment:
		call	pass_line_comment
		jmp	blank_next
blank_comment:	call	pass_comment
		jmp	blank_next
blank_backslash_refill:
		call	refill
		jmp	short blank_backslash_next
blank_backslash:
		next_char	blank_backslash_refill
blank_backslash_next:
		cmp	al, CR
		je	blank_joined_line
		cmp	al, LF
		jne	not_a_comment
blank_joined_line:
		call	end_line
		jmp	blank_next
reload_skip_blanks	endp

; int _fastcall SKIP_BLANKS(int c)
_SKIP_BLANKS	proc	far
		push	bp
		mov	bp, sp
		reload_input
		call	skip_blanks_from
		leave_reading
		pop	bp
		ret
_SKIP_BLANKS	endp

; int READ_TOKEN(void): the next token, TOK_...; NEXT_TOKEN points to it at first. Every character has a class in the table at
; CLASS_TABLE: above 0 the class is the token itself, and the others are an index into class_handlers, which ends with class 0.
; With the other tables a part of the line is copied to TEXT_POINTER instead, and only its names, and its end, are tokens.
; While a token is read: DS:SI the input, DX its end, ES = DGROUP, BX = the table, CL the first character, DI its class.
token_refill:	push	es
		pop	ds
		call	next_input_char
		push	ds
		pop	es
		mov	bx, CLASS_TABLE
		mov	dx, INPUT_LIMIT
		lds	si, INPUT_POINTER
		cld
		jmp	short token_char
READ_TOKEN	proc	far
		push	bp
		mov	bp, sp
		push	si
		push	di
next_token_reload:
		push	ds
		pop	es
		mov	bx, es:CLASS_TABLE
		mov	dx, INPUT_LIMIT
		lds	si, INPUT_POINTER
		cld
next_token_char:
		next_char	token_refill
token_char:	mov	cl, al
		xlat	byte ptr ss:[bx]
		cbw
		and	ax, ax
		jg	one_char_token
		mov	di, ax
		jmp	cs:class_0[di]
one_char_token:	leave_reading
		call	save_token_place
		mov	TOKEN.tok_kind, ax
		pop	di
		pop	si
		pop	bp
		ret
end_token:	leave_reading
return_token:	mov	TOKEN.tok_kind, ax
		pop	di
		pop	si
		pop	bp
		ret
ifndef BCC					; the compiler goes over blanks
token_blank:	cmp	cl, LF
		je	next_token_char
		cmp	cl, CHAR_SEPARATOR
		jae	next_token_char
		push	si
		push	bx
		push	dx
		push	ds
		push	es
		pop	ds
		mov	al, cl
		xor	ah, ah
		push	ax
		call	far ptr OUTPUT_CHAR
		push	ds
		pop	es
		pop	ds
		pop	dx
		pop	bx
		pop	si
		jmp	next_token_char
endif
token_apostrophe:
		call	save_token_place_es
		mov	es:WIDE_CONSTANT, 0
char_constant:	leave_reading
		call	far ptr READ_CHAR_CONSTANT
		jmp	return_token
token_digit:	mov	al, cl
		call	save_token_place_es
		call	read_number
		cmp	bx, offset DGROUP:CHAR_CLASSES
		jne	token_digit_copied
		call	compute_number
		jmp	return_token
token_digit_copied:
		jmp	next_token_char
dot_refill:	push	cx
		call	refill
		pop	cx
		jmp	short dot_next
token_dot:	call	save_token_place_es
		next_char	dot_refill
dot_next:	mov	cl, al
		xlat	byte ptr ss:[bx]
		cmp	al, C_DIGIT
		je	dot_digit
		cmp	cl, '.'
		je	dot_dot
		cmp	cl, '*'
		je	dot_star
dot_alone:	dec	si
		mov	ax, TOK_DOT
		jmp	end_token
dot_star:	mov	ax, TOK_DOT_STAR
		jmp	end_token
dot_dot_refill:	push	cx
		call	refill
		pop	cx
		jmp	short dot_dot_next
dot_dot:	next_char	dot_dot_refill
dot_dot_next:	cmp	al, '.'
		jne	two_dots
		mov	ax, TOK_ELLIPSIS
		jmp	end_token
two_dots:	mov	ax, MSG_TWO_DOTS
		call	report
		jmp	dot_alone
dot_digit:	dec	si
		mov	al, '.'
		call	read_number
		call	compute_number
		jmp	return_token
token_quote:	call	save_token_place_es
		mov	ax, TOK_STRING
		jmp	end_token
backslash_question:
		call	save_token_place_es
		mov	ax, TOK_QUESTION
		jmp	end_token
backslash_line_end:
		call	end_line
		jmp	next_token_char
backslash_refill:
		push	cx
		call	refill
		pop	cx
		jmp	short backslash_next
token_backslash:
ifndef BCC
		cmp	es:OPTION_S_C, 0
		je	backslash_read
		xchg	cx, ax
		call	echo_char
backslash_read:
endif
		next_char	backslash_refill
backslash_next:	cmp	al, '?'
		je	backslash_question
		cmp	al, CR
		je	backslash_line_end
		cmp	al, LF
		je	backslash_line_end
		dec	si
token_illegal:
ifdef IDE
		call	save_token_place_es
endif
		xor	ch, ch
		mov	di, cx
		mov	ax, MSG_ILLEGAL_CHARACTER
		call	report_with_di_cx
		jmp	next_token_char
colon_refill:	push	cx
		call	refill
		pop	cx
		jmp	short colon_next
token_colon:	call	save_token_place_es
		next_char	colon_refill
colon_next:	cmp	al, ':'
		je	colon_colon
		dec	si
		mov	ax, TOK_COLON
		jmp	end_token
colon_colon:	mov	ax, TOK_SCOPE
		jmp	end_token
minus_refill:	push	cx
		call	refill
		pop	cx
		jmp	short minus_next
token_minus:	call	save_token_place_es
		next_char	minus_refill
minus_next:	cmp	al, '-'
		je	minus_minus
		cmp	al, '='
		je	minus_equal
		cmp	al, '>'
		je	minus_greater
		dec	si
		mov	ax, TOK_MINUS
		jmp	end_token
minus_minus:	mov	ax, TOK_DEC
		jmp	end_token
minus_equal:	mov	ax, TOK_SUB_ASSIGN
		jmp	end_token
arrow_refill:	push	cx
		call	refill
		pop	cx
		jmp	short arrow_next
minus_greater:	cmp	es:CPLUSPLUS, 0
		jne	arrow_in_cpp
arrow_alone:	mov	ax, TOK_ARROW
		jmp	end_token
arrow_in_cpp:	next_char	arrow_refill
arrow_next:	cmp	al, '*'
		je	arrow_star
		dec	si
		jmp	arrow_alone
arrow_star:	mov	ax, TOK_ARROW_STAR
		jmp	end_token
greater_refill:	push	cx
		call	refill
		pop	cx
		jmp	short greater_next
token_greater:	call	save_token_place_es
		next_char	greater_refill
greater_next:	cmp	al, '='
		je	greater_equal
		cmp	al, '>'
		je	greater_greater
		dec	si
		mov	ax, TOK_GT
		jmp	end_token
greater_equal:	mov	ax, TOK_GE
		jmp	end_token
greater_greater_refill:
		push	cx
		call	refill
		pop	cx
		jmp	short greater_greater_next
greater_greater:
		next_char	greater_greater_refill
greater_greater_next:
		cmp	al, '='
		je	greater_greater_equal
		dec	si
		mov	ax, TOK_SHR
		jmp	end_token
greater_greater_equal:
		mov	ax, TOK_SHR_ASSIGN
		jmp	end_token
less_refill:	push	cx
		call	refill
		pop	cx
		jmp	short less_next
token_less:	call	save_token_place_es
		next_char	less_refill
less_next:	cmp	al, '='
		je	less_equal
		cmp	al, '<'
		je	less_less
		dec	si
		mov	ax, TOK_LT
		jmp	end_token
less_equal:	mov	ax, TOK_LE
		jmp	end_token
less_less_refill:
		push	cx
		call	refill
		pop	cx
		jmp	short less_less_next
less_less:	next_char	less_less_refill
less_less_next:	cmp	al, '='
		je	less_less_equal
		dec	si
		mov	ax, TOK_SHL
		jmp	end_token
less_less_equal:
		mov	ax, TOK_SHL_ASSIGN
		jmp	end_token
slash_refill:	push	cx
		call	refill
		pop	cx
		jmp	short slash_next
token_slash:	push	ax
		call	save_token_place_es
		next_char	slash_refill
slash_next:	pop	di
		cmp	al, '*'
		jne	slash_no_star
		call	pass_comment
		jmp	next_token_char
slash_no_star:	cmp	al, '/'
		jne	operator_second
		cmp	es:CPLUSPLUS, 0
		jne	slash_slash
		cmp	es:LANGUAGE, 0
		jne	operator_second
slash_slash:	call	pass_line_comment
		jmp	next_token_char
operator_refill:
		push	cx
		call	refill
		pop	cx
		jmp	short operator_next
token_operator:	push	ax
		call	save_token_place_es
		next_char	operator_refill
operator_next:	pop	di
operator_second:
		neg	di
		cmp	al, cl
		je	operator_twice
		cmp	al, '='
		je	operator_equal
operator_alone:	dec	si
		mov	al, cs:operators[di]
		cbw
		jmp	end_token
operator_twice:	mov	al, cs:operators_twice[di]
		and	al, al
		je	operator_alone
		cbw
		jmp	end_token
operator_equal:	mov	al, cs:operators_equal[di]
		cbw
		jmp	end_token
text_literal_complete:
		mov	dl, 1
		jmp	short copy_text_literal
text_literal:	xor	dl, dl
copy_text_literal:
		mov	al, cl
		mov	bx, offset EMIT_CHAR
		mov	cx, seg EMIT_CHAR
		call	copy_literal_text
		or	ax, ax
		je	text_literal_open
		jmp	next_token_reload
text_literal_open:
		call	save_token_place
		inc	word ptr INPUT_POINTER
		mov	ax, TOK_END_OF_LINE
		jmp	return_token
text_backslash_refill:
		call	refill
		dec	si
text_backslash:	next_char	text_backslash_refill
		cmp	al, CR
		je	text_joined_line
		cmp	al, LF
		je	text_joined_line
		mov	di, es:TEXT_POINTER
		cmp	di, offset DGROUP:TEXT_LAST
		jae	text_backslash_done
		mov	word ptr es:[di], '\'
		inc	di
		mov	es:TEXT_POINTER, di
text_backslash_done:
		jmp	token_char
text_joined_line:
		call	end_line
		jmp	next_token_char
text_hash_refill:
		call	refill
		dec	si
text_hash:	next_char	text_hash_refill
		mov	di, es:TEXT_POINTER
		cmp	al, '#'
		je	text_paste
		cmp	di, offset DGROUP:TEXT_LAST
		jae	text_string_mark_done
		mov	cl, al
		mov	al, CHAR_STRING
		stosb
		mov	es:TEXT_POINTER, di
		mov	al, 0
		stosb
		mov	al, cl
text_string_mark_done:
		call	skip_blanks_from
		jmp	token_char
text_paste:	cmp	di, offset DGROUP:NUMBER_TEXT
		jbe	text_paste_mark
		dec	di
		cmp	byte ptr es:[di], ' '
		je	text_paste
		inc	di
text_paste_mark:
		cmp	di, offset DGROUP:TEXT_LAST
		jae	text_paste_mark_done
		mov	al, CHAR_PASTE
		stosb
		mov	es:TEXT_POINTER, di
		mov	al, 0
		stosb
text_paste_mark_done:
		call	next_nonblank
		jmp	token_char
text_slash_refill:
		call	refill
		dec	si
text_slash:	next_char	text_slash_refill
		cmp	al, '*'
		je	text_comment
		cmp	al, '/'
		je	text_slash_slash
text_slash_alone:
		mov	al, '/'
text_unread:	dec	si
		mov	di, es:TEXT_POINTER
text_put:	cmp	di, offset DGROUP:TEXT_LAST
		jae	text_put_done
		stosb
		mov	es:TEXT_POINTER, di
		mov	al, 0
		stosb
text_put_done:	jmp	next_token_char
text_comment:	call	pass_comment
text_put_blank:	mov	al, ' '
		mov	di, es:TEXT_POINTER
		cmp	di, offset DGROUP:NUMBER_TEXT
		jbe	text_put
		cmp	byte ptr es:[di-1], ' '
		jne	text_put
		jmp	next_token_char
text_slash_slash:
		cmp	es:CPLUSPLUS, 0
		jne	text_line_comment
		cmp	es:LANGUAGE, 0
		jne	text_slash_alone
text_line_comment:
		call	pass_line_comment
		jmp	text_put_blank
text_body_backslash_refill:
		call	refill
		dec	si
text_body_backslash:
		next_char	text_body_backslash_refill
		mov	ah, al
		mov	al, '\'
		cmp	ah, LF
		je	text_body_joined_line
		cmp	ah, CR
		jne	text_unread
text_body_joined_line:
		mov	al, ah
		call	end_line
		jmp	next_token_char
text_other:	mov	di, es:TEXT_POINTER
		and	cl, cl
		js	text_literal_mark
		mov	al, cl
		cmp	di, offset DGROUP:TEXT_LAST
		jae	text_other_done
		stosb
text_other_end:	mov	es:TEXT_POINTER, di
		mov	al, 0
		stosb
text_other_done:
		jmp	next_token_char
text_literal_mark:
		cmp	di, offset DGROUP:TEXT_LAST-1
		jae	text_other_done
		mov	ah, cl
		mov	al, CHAR_LITERAL
		stosw
		jmp	text_other_end
text_blank:	mov	di, es:TEXT_POINTER
		cmp	di, offset DGROUP:NUMBER_TEXT
		jbe	text_blank_put
		cmp	byte ptr es:[di-1], ' '
		je	text_blank_done
		cmp	di, offset DGROUP:TEXT_LAST
		jae	text_blank_done
text_blank_put:	mov	ax, ' '
		stosw
		dec	di
		mov	es:TEXT_POINTER, di
text_blank_done:
		jmp	next_token_char
token_eof:	push	es
		pop	ds
		xor	ax, ax
		push	ax
		call	far ptr POP_INPUT
		and	ax, ax
		jne	token_eof_outer
		mov	ax, TOK_EOF
		jmp	return_token
token_eof_outer:
		jmp	next_token_reload
token_line_end_in_line:
		call	save_token_place_es
		mov	ax, TOK_END_OF_LINE
		jmp	end_token
token_directive:
		mov	al, 1
		call	read_directive
		jmp	next_token_reload
argument_line_end:
		mov	di, es:TEXT_POINTER
		cmp	di, offset DGROUP:TEXT_LAST
		jae	token_line_end
		mov	word ptr es:[di], ' '
		inc	di
		mov	es:TEXT_POINTER, di
token_line_end:	cmp	es:IN_DIRECTIVE, 0
		jne	token_line_end_in_line
		mov	al, cl
		call	end_line
		call	next_nonblank
		cmp	al, '#'
		je	token_directive
		jmp	token_char
READ_TOKEN	endp

; the same as token_line_end, for the CR or LF in AL, and only up to the end of a directive. The compiler calls it for assembler
; statements; CPP.EXE does not.
BEGIN_LINE	proc	far
		push	bp
		mov	bp, sp
		push	si
		push	di
		reload_input
		call	end_line
		call	next_nonblank
		cmp	al, '#'
		je	begin_line_directive
		dec	si
		leave_reading
		jmp	short begin_line_done
begin_line_directive:
		mov	al, 1
		call	read_directive
begin_line_done:
		pop	di
		pop	si
		pop	bp
		ret
BEGIN_LINE	endp

; the part of READ_TOKEN for names, and for L before a character or string
wide_literal:	cmp	bx, offset DGROUP:CHAR_CLASSES
		je	wide_in_code
		mov	byte ptr es:LITERAL_IN_LINE, 1
		mov	di, es:TEXT_POINTER
		cmp	di, offset DGROUP:TEXT_LAST
		jae	wide_literal_goes_on
		stosb
		mov	es:TEXT_POINTER, di
		mov	byte ptr es:[di], 0
wide_literal_goes_on:
		jmp	token_char
wide_in_code:	cmp	al, "'"
		jne	wide_literal_goes_on
		mov	es:WIDE_CONSTANT, 1
		jmp	char_constant
letter_l_refill:
		call	refill
		dec	si
letter_l:	next_char	letter_l_refill
		cmp	al, "'"
		je	wide_literal
		cmp	al, '"'
		je	wide_literal
		dec	si
		mov	cl, 'L'
		jmp	short token_name
token_letter	proc	near
		cmp	cl, 'L'
		je	letter_l
token_name:	call	save_token_place_es
		mov	es:NAME_IS_PASTED, 0
		mov	al, cl
		mov	ah, 0
		call	read_name
		leave_reading
		cmp	bx, offset DGROUP:DEFINE_CLASSES
		je	return_ident
		push	si
		push	bx
		push	dx
		call	expand_word
		pop	dx
		pop	bx
		pop	si
		and	al, al
		jns	name_expanded
		cmp	bx, offset DGROUP:LINE_CLASSES
		je	return_ident
		cmp	bx, offset DGROUP:ARGUMENT_CLASSES
		je	return_ident
		les	bx, FOUND_NAME
		mov	word ptr TOKEN.tok_name, bx
		mov	word ptr TOKEN.tok_name+2, es
		mov	al, es:[bx].nm_token
		and	al, al
		jne	name_is_keyword
return_ident:	mov	ax, TOK_IDENT
		jmp	return_token
name_expanded:	reload_input
		jne	name_gave_char
		jmp	next_token_char
name_gave_char:	jmp	token_char
name_is_keyword:
		cbw
		cmp	IN_DIRECTIVE, 0
		je	return_keyword
		cmp	LANGUAGE, LANG_ANSI
		jne	return_keyword
		mov	ax, TOK_IDENT
return_keyword:	mov	word ptr INPUT_POINTER, si
		jmp	return_token
token_letter	endp

; copies the name that begins with AL to TEXT_POINTER, as many characters as count. Out: NAME_LENGTH, NAME_SUM, SI after it.
; BP is the sum of the characters here, so calls have to put the frame back.
read_name	proc	near
		push	bx
		mov	es:NAME_SUM, bp
		xor	bp, bp
		mov	di, es:TEXT_POINTER
		push	di
		mov	dx, offset DGROUP:TEXT_LAST
		sub	dx, di
		je	name_copied
		cmp	dx, es:NAME_LIMIT_WORD
		jbe	name_put
		mov	dx, es:NAME_LIMIT_WORD
name_put:	mov	bl, al
		xor	bh, bh
		dec	dx
		jl	name_get_room
		stosb
		add	bp, bx
name_get_room:	mov	cx, es:INPUT_LIMIT
		sub	cx, si
		jcxz	name_refill
		cmp	cx, dx
		jbe	name_count_ready
		mov	cx, dx
name_count_ready:
		sub	dx, cx
name_copy:	mov	bl, [si]
		inc	si
		cmp	ss:CHAR_CLASSES[bx], C_LETTER
		jne	name_maybe_digit
name_copy_char:	mov	es:[di], bl
		inc	di
		add	bp, bx
		dec	cx
		jne	name_copy
name_copied:	cmp	si, es:INPUT_LIMIT
		jb	name_next
name_refill:	push	dx
		push	di
		xchg	bp, es:NAME_SUM
		call	refill
		xchg	bp, es:NAME_SUM
		pop	di
		pop	dx
		dec	si
name_next:	mov	al, [si]
		inc	si
		mov	bl, al
		mov	bh, 0
		cmp	ss:CHAR_CLASSES[bx], C_LETTER
		je	name_goes_on
		cmp	ss:CHAR_CLASSES[bx], C_DIGIT
		jne	name_maybe_backslash
name_goes_on:	or	dx, dx
		jg	name_put
		jmp	name_copied
name_maybe_digit:
		cmp	ss:CHAR_CLASSES[bx], C_DIGIT
		je	name_copy_char
name_maybe_backslash:
		cmp	bl, '\'
		je	name_backslash
name_ends:	dec	si
		mov	byte ptr es:[di], 0
		pop	dx
		mov	es:TEXT_POINTER, dx
		sub	di, dx
		mov	es:NAME_LENGTH, di
		sub	bp, di
		xchg	bp, es:NAME_SUM
		mov	dx, es:INPUT_LIMIT
		pop	bx
		ret
name_never_here:
		push	es				; nothing jumps to here
		pop	ds
		mov	ax, MSG_NO_ERROR
		push	ax
		call	far ptr _REPORT_FATAL
		jmp	name_never_here
name_backslash_refill:
		push	di
		push	dx
		xchg	bp, es:NAME_SUM
		call	refill
		xchg	bp, es:NAME_SUM
		pop	dx
		pop	di
		dec	si
name_backslash:	cmp	si, es:INPUT_LIMIT
		jae	name_backslash_refill
		mov	al, [si]
		inc	si
		cmp	al, CR
		je	name_joined_line
		cmp	al, LF
		je	name_joined_line
		dec	si
		jmp	name_ends
name_joined_line:
		push	di
		push	dx
		xchg	bp, es:NAME_SUM
		mov	dx, es:INPUT_LIMIT
		call	end_line
		xchg	bp, es:NAME_SUM
		pop	dx
		pop	di
		jmp	name_copied
read_name	endp
