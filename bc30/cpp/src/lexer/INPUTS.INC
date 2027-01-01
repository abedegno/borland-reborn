; INPUTS.INC, a part of SCANNER.ASM: the texts of macros and their arguments as input, reading the file, and the rest of a line

; the text DS:SI of a macro becomes the input. In: ES:BX the name record, whose macro is switched off till the text is used up, or
; 0 for an argument; DX:AX the arguments. Out: DS = DGROUP.
enter_new_record:
		mov	ax, size InputRecord
		call	far ptr HEAP_LIST_ALLOC
		mov	es:[di].in_kind, INPUT_MACRO
		jmp	short enter_fill_record
enter_macro	proc	near
		local	name_record:dword, its_arguments:dword, its_text:dword = ENTER_LOCALS
		push	bp
		mov	bp, sp
		sub	sp, ENTER_LOCALS
		mov	word ptr name_record, bx
		mov	word ptr name_record+2, es
		mov	word ptr its_arguments, ax
		mov	word ptr its_arguments+2, dx
		mov	word ptr its_text, si
		mov	word ptr its_text+2, ds
		mov	ax, DGROUP
		mov	ds, ax
		mov	ax, es
		or	ax, bx
		je	enter_get_record
		mov	word ptr es:[bx].nm_macro, MACRO_NONE	; off: no macro expands in itself
		mov	word ptr es:[bx].nm_macro+2, MACRO_NONE
enter_get_record:
		les	di, FREE_MACRO_INPUTS
		mov	ax, es
		or	ax, di
		je	enter_new_record
		mov	ax, word ptr es:[di].in_outer
		mov	word ptr FREE_MACRO_INPUTS, ax
		mov	ax, word ptr es:[di].in_outer+2
		mov	word ptr FREE_MACRO_INPUTS+2, ax
enter_fill_record:
		mov	ax, word ptr name_record
		mov	word ptr es:[di].in_macro, ax
		mov	ax, word ptr name_record+2
		mov	word ptr es:[di].in_macro+2, ax
		mov	es:[di].in_position, 0
		push	ds
		lds	si, its_arguments
		mov	word ptr es:[di].in_arguments, si
		mov	word ptr es:[di].in_arguments+2, ds
		lds	si, its_text
		mov	word ptr es:[di].in_buffer+2, ds
		mov	word ptr es:[di].in_buffer, si
		dec	si				; the number of parameters is before the text
		mov	word ptr es:[di].in_definition, si
		mov	word ptr es:[di].in_definition+2, ds
		inc	si
		mov	bx, si
enter_find_mark:
		mov	al, [si]
		inc	si
		and	al, al
		jg	enter_find_mark			; up to a mark or the 0
		sub	si, bx
		dec	si
		mov	es:[di].in_length, si
		pop	ds
		push	es
		les	bx, INPUT
		mov	ax, word ptr INPUT_POINTER
		sub	ax, word ptr es:[bx].in_buffer
		mov	es:[bx].in_position, ax
		mov	ax, es
		pop	es
		mov	word ptr es:[di].in_outer, bx
		mov	word ptr es:[di].in_outer+2, ax
		mov	word ptr INPUT, di
		mov	word ptr INPUT+2, es
		mov	ax, es:[di].in_position
		mov	bx, es:[di].in_length
		les	di, es:[di].in_buffer
		mov	word ptr INPUT_POINTER+2, es
		add	ax, di
		mov	word ptr INPUT_POINTER, ax
		add	bx, di
		mov	INPUT_LIMIT, bx
		add	sp, ENTER_LOCALS
		pop	bp
		ret
enter_macro	endp

; void PUSH_INPUT(void): ES:DI is the new input
PUSH_INPUT	proc	far
		push	bp
		mov	bp, sp
		mov	ax, word ptr INPUT_POINTER
		mov	cx, ds
		lds	si, INPUT
		mov	bx, ds
		or	bx, si
		je	push_linked
		sub	ax, word ptr [si].in_buffer
		mov	[si].in_position, ax
push_linked:	mov	word ptr es:[di].in_outer, si
		mov	word ptr es:[di].in_outer+2, ds
		mov	ds, cx
		mov	word ptr INPUT, di
		mov	word ptr INPUT+2, es
		mov	ax, es:[di].in_position
		mov	bx, es:[di].in_length
		les	di, es:[di].in_buffer
		mov	word ptr INPUT_POINTER+2, es
		add	ax, di
		mov	word ptr INPUT_POINTER, ax
		add	bx, di
		mov	INPUT_LIMIT, bx
		pop	bp
		ret
PUSH_INPUT	endp

; copies an argument of a macro to TEXT_POINTER, with its macros expanded. Out: AL what ended it: a comma, ) or CHAR_EOF;
; CX the length, and ES:DI = 0, since nobody needs the text as it was.
collect_argument	proc	near
		mov	si, TEXT_POINTER
		push	si
		mov	byte ptr [si], 0
		push	CLASS_TABLE
		mov	CLASS_TABLE, offset DGROUP:ARGUMENT_CLASSES
		xor	bx, bx
collect_next:	push	bx
		call	READ_TOKEN
		pop	bx
		cmp	ax, TOK_IDENT
		je	collect_name
		cmp	ax, TOK_LPAREN
		je	collect_open
		cmp	ax, TOK_RPAREN
		je	collect_close
		cmp	ax, TOK_COMMA
		je	collect_comma
		and	ax, ax
		jne	collect_next
		mov	al, CHAR_EOF
collect_end:	mov	di, TEXT_POINTER
		cmp	di, offset DGROUP:TEXT_LAST
		jae	collect_too_long
collect_done:	pop	CLASS_TABLE
		pop	si
		mov	cx, TEXT_POINTER
		mov	TEXT_POINTER, si
		sub	cx, si
		xor	di, di
		mov	es, di
		ret
collect_too_long:
		mov	ax, MSG_EXPANSION_TOO_LONG
		push	ax
		call	far ptr _REPORT_ERROR
		pop	ax
		jmp	collect_done
collect_name:	push	ds
		pop	es
		mov	di, TEXT_POINTER
		mov	cx, -1
		xor	al, al
		repne	scasb
		dec	di
		mov	TEXT_POINTER, di
		cmp	NAME_WAS_KEPT, 0
		je	collect_next
		cmp	di, offset DGROUP:TEXT_LAST
		jae	collect_next
		not	cx
		mov	si, di
		inc	di				; moves the name for the mark before it
		std
		rep	movsb
		cld
		mov	byte ptr [di], CHAR_NO_EXPAND
		inc	TEXT_POINTER
		jmp	collect_next
collect_open:	inc	bx
		mov	al, '('
collect_put:	mov	di, TEXT_POINTER
		cmp	di, offset DGROUP:TEXT_LAST
		jae	collect_put_done
		cbw
		mov	[di], ax
		inc	TEXT_POINTER
collect_put_done:
		jmp	collect_next
collect_close:	mov	al, ')'
		dec	bx
		jge	collect_put
		jmp	collect_end
collect_comma:	mov	al, ','
		and	bx, bx
		jne	collect_put
		jmp	collect_end
collect_argument	endp

; the same for a macro with # or ##, which needs the argument also as it was written. It is copied first, and then read again
; and expanded. Out: as in collect_argument, and ES:DI the text as it was, in memory of its own.
raw_line_end:	call	end_line
raw_blank:	mov	di, es:TEXT_POINTER
		cmp	di, text_start
		jbe	raw_blank_put
		cmp	byte ptr es:[di-1], ' '
		je	raw_next
raw_blank_put:	cmp	di, offset DGROUP:TEXT_LAST
		jae	raw_next
		mov	ax, ' '
		stosw
		dec	di
		mov	es:TEXT_POINTER, di
		jmp	raw_next
raw_maybe_blank:
		cmp	al, CR
		je	raw_line_end
		cmp	al, LF
		je	raw_line_end
		cmp	al, ' '
		je	raw_blank
		cmp	al, TAB
		je	raw_blank
		cmp	al, CHAR_EOF
		jne	raw_maybe_kept
		jmp	raw_end
raw_low_char:	cmp	al, '"'
		jb	raw_maybe_blank
		xor	ah, ah
		mov	di, ax
		shl	di, 1
		jmp	es:raw_handlers-2*'"'[di]
raw_refill:	push	bx
		call	refill
		pop	bx
		jmp	short raw_char
raw_put_literal_mark:
		cmp	di, offset DGROUP:TEXT_LAST-1
		jae	raw_next
		mov	byte ptr es:[di], CHAR_LITERAL
		inc	di
		jmp	raw_put_char
collect_both_texts	proc	near
		local	text_start:word, raw_text:dword, raw_length:word = RAW_LOCALS
		push	bp
		mov	bp, sp
		sub	sp, RAW_LOCALS
		mov	bx, TEXT_POINTER
		mov	text_start, bx
		mov	byte ptr [bx], 0
		xor	bx, bx
raw_reload:	reload_input
raw_next:	next_char	raw_refill
raw_char:	cmp	al, '0'
		jb	raw_low_char
		cmp	al, '\'
		je	raw_backslash_far
		cmp	al, CHAR_NO_EXPAND
		je	raw_mark
		cmp	al, CHAR_SEPARATOR
		je	raw_mark
		cmp	al, CHAR_LITERAL
		je	raw_literal
raw_maybe_kept:	cmp	es:KEEP_NEXT_NAME, 0
		jne	raw_keep_mark
raw_maybe_name:	xor	ah, ah
		mov	di, ax
		cmp	ss:CHAR_CLASSES[di], C_LETTER
		je	raw_name
raw_put:	mov	di, es:TEXT_POINTER
		cmp	di, offset DGROUP:TEXT_LAST
		jae	raw_next
		and	al, al
		js	raw_put_literal_mark
raw_put_char:	stosb
		mov	es:TEXT_POINTER, di
		xor	al, al
		stosb
		jmp	raw_next
raw_keep_mark:	xchg	dx, ax
		mov	di, es:TEXT_POINTER
		cmp	di, offset DGROUP:TEXT_LAST
		jae	raw_keep_mark_done
		mov	ax, CHAR_NO_EXPAND
		stosw
		dec	di
		mov	es:TEXT_POINTER, di
raw_keep_mark_done:
		mov	es:KEEP_NEXT_NAME, 0
		xchg	dx, ax
		jmp	raw_maybe_name
raw_backslash_far:
		jmp	raw_backslash
raw_literal_refill:
		push	bx
		call	refill
		pop	bx
		jmp	raw_maybe_kept
raw_literal:	next_char	raw_literal_refill
		jmp	raw_maybe_kept
raw_mark:	mov	di, es:TEXT_POINTER
		cmp	di, offset DGROUP:TEXT_LAST
		jae	raw_mark_done
		stosb
		mov	es:TEXT_POINTER, di
		xor	al, al
		stosb
raw_mark_done:	jmp	raw_next
raw_comma:	or	bx, bx
		jne	raw_put
		jmp	raw_end
raw_close:	dec	bx
		jge	raw_put
		jmp	raw_end
raw_open:	inc	bx
		jmp	raw_put
raw_name:	push	bx
		call	read_name
		leave_reading
		mov	si, TEXT_POINTER
		call	find_record
		mov	cx, NAME_LENGTH
		mov	si, TEXT_POINTER
		add	TEXT_POINTER, cx
		cmp	TEXT_POINTER, offset DGROUP:TEXT_LAST
		jae	raw_name_too_long
		mov	ax, word ptr es:[bx].nm_macro+2
		inc	ax
		jne	raw_name_done
		cmp	word ptr [si], '__'
		je	raw_name_done
raw_name_protect:
		cmp	TEXT_POINTER, offset DGROUP:TEXT_LAST
		jae	raw_name_too_long
		push	ds
		pop	es
		add	si, cx
		mov	di, si
		dec	si				; moves the name for the mark before it
		std
		rep	movsb
		cld
		mov	byte ptr [di], CHAR_NO_EXPAND
		inc	TEXT_POINTER
raw_name_done:	pop	bx
		jmp	raw_reload
raw_name_too_long:
		mov	si, offset DGROUP:TEXT_LAST
		mov	TEXT_POINTER, si
		mov	byte ptr [si], 0
		jmp	raw_name_done
		call	predefined_after_underscores	; nothing jumps to here
		mov	si, TEXT_POINTER
		mov	cx, NAME_LENGTH
		je	raw_name_protect
		pop	bx
		jmp	raw_reload
raw_slash_refill:
		push	bx
		call	refill
		pop	bx
		dec	si
raw_slash:	next_char	raw_slash_refill
		cmp	al, '*'
		je	raw_comment
		dec	si
		mov	al, '/'
		jmp	raw_put
raw_comment:	call	pass_comment
		jmp	raw_blank
raw_backslash_refill:
		push	bx
		call	refill
		pop	bx
		dec	si
raw_backslash:	next_char	raw_backslash_refill
		cmp	al, CR
		je	raw_joined_line
		cmp	al, LF
		je	raw_joined_line
		dec	si
		mov	al, '\'
		jmp	raw_put
raw_joined_line:
		call	end_line
		jmp	raw_blank
raw_quote:	push	bx
		mov	dl, 1
		mov	bx, offset EMIT_CHAR
		mov	cx, seg EMIT_CHAR
		call	copy_literal_text
		pop	bx
		reload_input
		jmp	raw_next
raw_end:	push	ax
		leave_reading
		mov	si, text_start
		mov	bx, TEXT_POINTER
		mov	TEXT_POINTER, si
raw_trim_left:	mov	al, [si]
		inc	si
		and	al, al
		je	raw_trimmed_left
		cmp	al, ' '
		je	raw_trim_left
raw_trimmed_left:
		dec	si
raw_trim_right:	dec	bx
		cmp	bx, si
		jb	raw_trimmed
		cmp	byte ptr [bx], ' '
		je	raw_trim_right
raw_trimmed:	mov	word ptr [bx+1], CHAR_EOF	; and a 0
		lea	cx, [bx+3]
		sub	cx, si
		mov	raw_length, cx
		mov	ax, cx
		inc	ax				; room for a byte before it, as in a macro
		push	si
		push	cx
		call	far ptr HEAP_LIST_ALLOC
		pop	cx
		pop	si
		xor	al, al
		stosb
		mov	word ptr raw_text, di
		mov	word ptr raw_text+2, es
		shr	cx, 1
		rep	movsw
		adc	cx, cx
		rep	movsb
		xor	ax, ax
		mov	dx, ax
		mov	es, ax
		mov	bx, ax
		push	ds
		lds	si, raw_text
		call	enter_macro
		pop	ds
		mov	si, TEXT_POINTER
		push	si
		mov	byte ptr [si], 0
		push	CLASS_TABLE
		mov	CLASS_TABLE, offset DGROUP:LINE_CLASSES
		xor	bx, bx
expand_next:	push	bx
		call	READ_TOKEN
		pop	bx
		cmp	ax, TOK_COMMA
		je	expand_end
		cmp	ax, TOK_IDENT
		jne	expand_next
		push	ds
		pop	es
		mov	di, TEXT_POINTER
		mov	cx, -1
		xor	al, al
		repne	scasb
		dec	di
		mov	TEXT_POINTER, di
		cmp	NAME_WAS_KEPT, 0
		je	expand_next
		cmp	di, offset DGROUP:TEXT_LAST
		jae	expand_next
		not	cx
		dec	cx
		lea	si, [di-1]
		std
		rep	movsb
		cld
		mov	byte ptr [di], CHAR_NO_EXPAND
		inc	TEXT_POINTER
		jmp	expand_next
expand_end:	mov	KEEP_NEXT_NAME, 0
		mov	di, TEXT_POINTER
		cmp	di, offset DGROUP:TEXT_LAST
		jae	expand_too_long
expand_check_input:
		mov	ax, word ptr INPUT_POINTER
		cmp	ax, INPUT_LIMIT
		je	expand_refill
expand_done:	pop	CLASS_TABLE
		pop	si
		mov	cx, TEXT_POINTER
		mov	TEXT_POINTER, si
		sub	cx, si
		les	di, raw_text
		mov	bx, raw_length
		mov	byte ptr es:[bx+di-2], 0	; without the CHAR_EOF
		pop	ax
		add	sp, RAW_LOCALS
		pop	bp
		ret
expand_refill:	call	next_input_char
		dec	word ptr INPUT_POINTER
		jmp	expand_done
expand_too_long:
		mov	ax, MSG_EXPANSION_TOO_LONG
		push	ax
		call	far ptr _REPORT_ERROR
		pop	ax
		jmp	expand_check_input
collect_both_texts	endp

; the text ES:BX of an argument becomes the input
enter_argument	proc	near
		mov	dx, es
		les	di, FREE_MACRO_INPUTS
		mov	ax, es
		or	ax, di
		je	argument_new_record
		mov	ax, word ptr es:[di].in_outer
		mov	word ptr FREE_MACRO_INPUTS, ax
		mov	ax, word ptr es:[di].in_outer+2
		mov	word ptr FREE_MACRO_INPUTS+2, ax
argument_fill_record:
		mov	word ptr es:[di].in_buffer, bx
		mov	word ptr es:[di].in_buffer+2, dx
		mov	cx, ds
		mov	ds, dx
		mov	si, bx
argument_find_mark:
		mov	al, [si]
		inc	si
		and	al, al
		jg	argument_find_mark
		mov	ds, cx
		dec	si
		sub	si, bx
		mov	es:[di].in_length, si
		xor	ax, ax
		mov	es:[di].in_position, ax
		mov	bx, di
		add	di, in_arguments
		mov	cx, 6
		rep	stosw
		mov	di, bx
		call	PUSH_INPUT
		ret
argument_new_record:
		push	dx
		push	bx
		mov	ax, size InputRecord
		call	far ptr HEAP_LIST_ALLOC
		pop	bx
		pop	dx
		mov	es:[di].in_kind, INPUT_MACRO
		jmp	argument_fill_record
enter_argument	endp

; the next character when the innermost input has none left: it reads on in the file, does what a mark in the text of a macro
; says, or goes back to the input around it. DS is DGROUP. Out: AX; changes all registers except BP.
next_input_char	proc	near
		les	bx, INPUT
		mov	ax, es:[bx].in_kind
		cmp	ax, INPUT_TEXT
		jae	input_no_handle
input_read_file:
		mov	cx, FILE_BUFFER_SIZE
		push	ax
ifdef IDE
		push	es				; the address of the buffer's address
		lea	dx, [bx].in_buffer+2
		push	dx
		push	word ptr es:[bx].in_buffer
		push	cx
		call	far ptr IDE_READ
else
		push	word ptr es:[bx].in_buffer+2
		push	word ptr es:[bx].in_buffer
		push	cx
		call	far ptr RTL_READ
endif
		les	bx, INPUT
		or	ax, ax
		jle	file_ended
		mov	cx, es:[bx].in_length
		add	word ptr es:[bx].in_file_position, cx
		adc	word ptr es:[bx].in_file_position+2, 0
		mov	es:[bx].in_length, ax
		mov	es:[bx].in_position, 1
		les	bx, es:[bx].in_buffer
		add	ax, bx
		mov	INPUT_LIMIT, ax
		mov	al, es:[bx]
		xor	ah, ah
		inc	bx
		mov	word ptr INPUT_POINTER, bx
		mov	word ptr INPUT_POINTER+2, es
		ret
file_ended:	mov	ax, offset file_end_text
		mov	word ptr es:[bx].in_buffer, ax
		mov	word ptr es:[bx].in_buffer+2, ds
		mov	word ptr INPUT_POINTER+2, ds
		inc	ax
		mov	word ptr INPUT_POINTER, ax
		inc	ax
		mov	INPUT_LIMIT, ax
		mov	es:[bx].in_position, 1
		mov	es:[bx].in_length, 2		; the line end was given out already, as AX
ifdef IDE
		dec	LINES_DONE
endif
		mov	ax, LF
		ret
input_no_handle:
		cmp	ax, INPUT_CLOSED
		je	file_was_closed
ifdef IDE
		cmp	ax, INPUT_LAST_TEXT
		ja	input_read_file
endif
		shl	ax, 1
		mov	si, ax
		jmp	input_handlers-2*INPUT_TEXT[si]
file_was_closed:
		call	far ptr REOPEN_INPUT
		jmp	next_input_char
text_ended:	call	leave_input
input_goes_on:	les	bx, INPUT_POINTER
		cmp	bx, INPUT_LIMIT
		jae	input_goes_on_empty
		inc	word ptr INPUT_POINTER
		mov	al, es:[bx]
		xor	ah, ah
		ret
input_goes_on_empty:
		jmp	next_input_char
macro_mark_far:	jmp	macro_mark
macro_stopped:	mov	cx, ds
		mov	si, INPUT_LIMIT
		mov	ds, word ptr INPUT_POINTER+2
		mov	dx, ds
		lodsw					; AL: what stopped the reading, AH: the byte after it
		mov	ds, cx
		or	al, al
		jne	macro_mark_far
		mov	ax, word ptr es:[bx].in_macro
		or	ax, word ptr es:[bx].in_macro+2
		je	macro_ended
		mov	ax, word ptr es:[bx].in_definition
		mov	dx, word ptr es:[bx].in_definition+2
		les	bx, es:[bx+16h]			; the macro is on again
		mov	word ptr es:[bx].nm_macro, ax
		mov	word ptr es:[bx].nm_macro+2, dx
		les	bx, INPUT
macro_ended:	mov	ax, word ptr es:[bx].in_arguments
		or	ax, word ptr es:[bx].in_arguments+2
		jne	macro_free_arguments
macro_leave:	push	es
		push	bx
		call	leave_input
		pop	bx
		pop	es
		mov	ax, word ptr FREE_MACRO_INPUTS
		mov	word ptr es:[bx].in_outer, ax
		mov	ax, word ptr FREE_MACRO_INPUTS+2
		mov	word ptr es:[bx].in_outer+2, ax
		mov	word ptr FREE_MACRO_INPUTS, bx
		mov	word ptr FREE_MACRO_INPUTS+2, es
		jmp	input_goes_on
macro_free_arguments:
		les	di, es:[bx].in_arguments
macro_free_argument:
		push	word ptr es:[di].arg_next+2
		push	word ptr es:[di].arg_next
		mov	ax, word ptr es:[di].arg_raw
		or	ax, word ptr es:[di].arg_raw+2
		jne	macro_free_raw
macro_free_rest:
		call	far ptr HEAP_LIST_DISPOSE
		pop	di
		pop	es
		mov	ax, es
		or	ax, di
		jne	macro_free_argument
		les	bx, INPUT
		jmp	macro_leave
macro_free_raw:	push	es
		push	di
		les	di, es:[di].arg_raw
		dec	di				; its memory begins one byte before the text
		call	far ptr HEAP_LIST_DISPOSE
		pop	di
		pop	es
		jmp	macro_free_rest
macro_mark:	mov	word ptr MARK_INPUT, bx
		mov	word ptr MARK_INPUT+2, es
		dec	si
		mov	word ptr MARK_POINTER, si
		mov	word ptr MARK_POINTER+2, dx
		cmp	al, CHAR_SEPARATOR
		jae	mark_special
		cmp	al, CHAR_EOF
		je	mark_eof
mark_argument:	les	bx, es:[bx].in_arguments
		and	al, not FIRST_PARAMETER
		je	mark_argument_found
mark_argument_next:
		les	bx, es:[bx].arg_next
		dec	al
		jne	mark_argument_next
mark_argument_found:
		cmp	ah, CHAR_PASTE			; no expansion next to ##
		je	mark_raw_argument
		add	bx, arg_text
mark_enter_argument:
		call	enter_argument
mark_no_char:	xor	dl, dl
		jmp	mark_done
mark_raw_argument:
		les	bx, es:[bx].arg_raw
		jmp	mark_enter_argument
mark_eof:	mov	cx, word ptr es:[bx].in_definition	; in a macro it is a character, in an argument the end
		or	cx, word ptr es:[bx].in_definition+2
		je	mark_no_char
		mov	dl, al
		jmp	mark_done
mark_special:	mov	dl, al
		not	al
		mov	si, ax
		and	si, 0FFh
		shl	si, 1
		jmp	word ptr mark_handlers[si]
mark_literal:	mov	dl, ah
		inc	word ptr MARK_POINTER
		jmp	mark_done
mark_paste:	mov	NAME_IS_PASTED, 1
		and	ah, ah
		jns	mark_no_char
		cmp	ah, CHAR_SEPARATOR
		jae	mark_no_char
		inc	word ptr MARK_POINTER
		mov	al, ah
		mov	ah, CHAR_PASTE
		jmp	mark_argument
mark_string:	inc	word ptr MARK_POINTER
		les	bx, es:[bx].in_arguments
		and	ah, not FIRST_PARAMETER
		je	mark_string_found
mark_string_next:
		les	bx, es:[bx].arg_next
		dec	ah
		jne	mark_string_next
mark_string_found:
		les	bx, es:[bx].arg_raw
		mov	word ptr LITERAL_SOURCE, bx
		mov	word ptr LITERAL_SOURCE+2, es
		push	ds
		mov	ax, offset DGROUP:quote_text
		push	ax
		call	far ptr READ_TEXT
		xor	dl, dl
		jmp	mark_done
mark_no_expand:	mov	KEEP_NEXT_NAME, 1
		xor	dl, dl
mark_done:	mov	si, word ptr MARK_POINTER
		mov	ax, word ptr MARK_POINTER+2
		les	bx, MARK_INPUT
		mov	word ptr es:[bx].in_buffer, si
		mov	word ptr es:[bx].in_buffer+2, ax
		cmp	bx, word ptr INPUT
		jne	mark_next
		mov	cx, es
		cmp	cx, word ptr INPUT+2
		jne	mark_next
		mov	word ptr INPUT_POINTER, si
		mov	word ptr INPUT_POINTER+2, ax
mark_next:	mov	di, ds
		mov	ds, ax
mark_next_char:	mov	al, [si]
		inc	si
		cmp	al, CHAR_EOF
		je	mark_next_found
		and	al, al
		jg	mark_next_char
mark_next_found:
		dec	si
		mov	ds, di
		mov	es:[bx].in_position, 0
		cmp	bx, word ptr INPUT
		jne	mark_length
		mov	cx, es
		cmp	cx, word ptr INPUT+2
		jne	mark_length
		mov	INPUT_LIMIT, si
mark_length:	sub	si, word ptr es:[bx].in_buffer
		mov	es:[bx].in_length, si
		and	dl, dl
		je	mark_goes_on
		mov	al, dl
		xor	ah, ah
		ret
mark_goes_on:	jmp	input_goes_on
next_input_char	endp

; int REFILL_INPUT(void)
REFILL_INPUT	proc	far
		push	bp
		mov	bp, sp
		push	si
		push	di
		call	next_input_char
		pop	di
		pop	si
		pop	bp
		ret
REFILL_INPUT	endp

; COPY_LITERAL for the quote AL. In: DL 1 when it has to report a missing end; CX:BX what gets the characters. Out: AX 0 when
; the end is missing. DS is DGROUP then, and the input is in INPUT_POINTER.
copy_literal_text	proc	near
		leave_reading
		mov	ah, 0
		push	ax
		push	cx
		push	bx
		mov	dh, 0
		push	dx
		call	far ptr COPY_LITERAL
		ret
copy_literal_text	endp

; void ignore_char(int c), for copy_literal_text
ignore_char	proc	far
		ret	2
ignore_char	endp

; goes to the end of the line, over comments, strings and joined lines. In: AL the next character. Out: INPUT_POINTER at the CR or
; LF, or after CHAR_EOF, and DS = DGROUP. check_line_rest reports something that is not blank in ANSI mode.
check_line_rest	proc	near
		mov	cl, 0
		jmp	short rest_char
rest_refill:	push	cx
		call	refill
		pop	cx
		jmp	rest_char
check_line_rest	endp

skip_line_rest	proc	near
		mov	cl, 1
rest_char:	cmp	al, CR
		je	rest_end
		cmp	al, LF
		je	rest_end
		cmp	al, CHAR_EOF
		je	rest_eof
		cmp	al, '/'
		je	rest_slash
		cmp	al, '\'
		je	rest_backslash
		cmp	al, ' '
		je	rest_next
		cmp	al, TAB
		je	rest_next
		and	cl, cl
		je	rest_not_blank
		cmp	al, "'"
		je	rest_literal
		cmp	al, '"'
		je	rest_literal
rest_next:	next_char	rest_refill
		jmp	rest_char
rest_not_blank:	cmp	es:LANGUAGE, LANG_ANSI
		jne	rest_reported
		xor	ah, ah
		mov	cx, ax
		mov	di, ax
		mov	ax, MSG_ILLEGAL_CHARACTER
		call	report_with_di_cx
rest_reported:	mov	cl, 1
		jmp	rest_next
rest_end:	dec	si
rest_eof:	leave_reading
		ret
rest_backslash:	next_char	rest_backslash_refill
rest_backslash_next:
		cmp	al, CR
		je	rest_joined_line
		cmp	al, LF
		jne	rest_char
rest_joined_line:
		push	cx
		call	end_line
		pop	cx
		jmp	rest_next
rest_slash:	next_char	rest_slash_refill
rest_slash_next:
		cmp	al, '*'
		je	rest_comment
		cmp	al, '/'
		jne	rest_char
		cmp	es:CPLUSPLUS, 0
		jne	rest_line_comment
		cmp	es:LANGUAGE, 0
		je	rest_line_comment
		jmp	rest_char
rest_line_comment:
		push	cx
		call	pass_line_comment
		pop	cx
		jmp	rest_next
rest_comment:	push	cx
		call	pass_comment
		pop	cx
		jmp	rest_next
rest_literal:	xor	dl, dl
		mov	bx, offset ignore_char
		mov	cx, seg READ_TOKEN
		call	copy_literal_text
		reload_input
		or	ax, ax
		je	rest_eof
		mov	cl, 1
		jmp	rest_next
rest_slash_refill:
		push	bx
		call	refill
		pop	bx
		jmp	rest_slash_next
rest_backslash_refill:
		push	bx
		call	refill
		pop	bx
		jmp	rest_backslash_next
skip_line_rest	endp

; void _fastcall SKIP_LINE(int c)
_SKIP_LINE	proc	far
		push	bp
		mov	bp, sp
		reload_input
		call	skip_line_rest
		pop	bp
		ret
_SKIP_LINE	endp

; void _fastcall CHECK_LINE_END(int c)
_CHECK_LINE_END	proc	far
		push	bp
		mov	bp, sp
		reload_input
		call	check_line_rest
		pop	bp
		ret
_CHECK_LINE_END	endp

ifdef IDE
; where the token stands goes into TOKEN, and its column into MESSAGE_COLUMN, too. DS is DGROUP; all registers are kept.
save_token_place	proc	near
		push	ax
		push	dx
		mov	ax, CURRENT_LINE
		mov	TOKEN.tok_line, ax
		mov	ax, CURRENT_FILE
		mov	TOKEN.tok_file, ax
		call	file_position
		sub	ax, word ptr LINE_POSITION
		inc	ax
		mov	TOKEN.tok_column, ax
		mov	MESSAGE_COLUMN, ax
		pop	dx
		pop	ax
		ret
		ret
save_token_place	endp

; the same while the input is being read: ES is DGROUP
save_token_place_es	proc	near
		push	ax
		push	dx
		mov	ax, es:CURRENT_LINE
		mov	es:TOKEN.tok_line, ax
		mov	ax, es:CURRENT_FILE
		mov	es:TOKEN.tok_file, ax
		call	file_position_es
		sub	ax, word ptr es:LINE_POSITION
		inc	ax
		mov	es:TOKEN.tok_column, ax
		mov	es:MESSAGE_COLUMN, ax
		pop	dx
		pop	ax
		ret
save_token_place_es	endp

; void SET_MESSAGE_COLUMN(void): a message is about the character that comes next
SET_MESSAGE_COLUMN	proc	far
		call	save_token_place
		ret
SET_MESSAGE_COLUMN	endp
endif

; where the next character of the innermost file is in the file. DS is DGROUP. Out: DX:AX.
file_position	proc	near
		push	es
		push	bx
		push	cx
		les	bx, FILE_INPUT
		mov	ax, es:[bx].in_position
		cmp	bx, word ptr INPUT
		jne	position_add
		mov	cx, es
		cmp	cx, word ptr INPUT+2
		jne	position_add
		mov	ax, word ptr INPUT_POINTER
		sub	ax, word ptr es:[bx].in_buffer
position_add:	xor	dx, dx
		add	ax, word ptr es:[bx].in_file_position
		adc	dx, word ptr es:[bx].in_file_position+2
		pop	cx
		pop	bx
		pop	es
		ret
file_position	endp

; the same while the input is being read. Nothing in CPP.EXE calls it.
file_position_es	proc	near
		push	ds
		push	bx
		push	cx
		lds	bx, es:FILE_INPUT
		mov	ax, [bx].in_position
		cmp	bx, word ptr es:INPUT
		jne	position_es_add
		mov	cx, ds
		cmp	cx, word ptr es:INPUT+2
		jne	position_es_add
		mov	ax, word ptr es:INPUT_POINTER
		sub	ax, word ptr [bx].in_buffer
position_es_add:
		xor	dx, dx
		add	ax, word ptr [bx].in_file_position
		adc	dx, word ptr [bx].in_file_position+2
		pop	cx
		pop	bx
		pop	ds
		ret
file_position_es	endp

; long INPUT_POSITION(void). Only the IDE calls it.
INPUT_POSITION	proc	far
		call	file_position
		ret
INPUT_POSITION	endp
