; DIRECTIV.INC, a part of SCANNER.ASM: the lines that begin with #, and #define with its parameters

; the name after #. In: AL 1 to do what it says, 0 only to read it. Out: DIRECTIVE the number, 0 when there is no name or an
; unknown one; AX the dir_token when AL was 0.
directive_line_end:
		dec	si
directive_empty:
		leave_reading
		mov	DIRECTIVE, 0
		ret
directive_refill:
		push	bx
		push	cx
		push	di
		call	refill
		pop	di
		pop	cx
		pop	bx
		jmp	short directive_put
read_directive	proc	near
		push	ax
		call	next_nonblank
		pop	cx
		cmp	al, CR
		je	directive_line_end
		cmp	al, LF
		je	directive_line_end
		cmp	al, CHAR_EOF
		je	directive_empty
		mov	di, es:CURRENT_LINE
		mov	es:MESSAGE_LINE, di
		push	cx
		push	bx
		mov	bx, offset DGROUP:CHAR_TYPES
		mov	di, offset DGROUP:NUMBER_TEXT
		jmp	short directive_put
directive_next:	next_char	directive_refill
directive_put:	stosb
		xlat	byte ptr es:[bx]
		test	al, CT_WORD_START
		jne	directive_next
		xor	al, al
		xchg	al, es:[di-1]
		pop	bx
		push	di
		call	skip_blanks_from
		dec	si
		pop	cx
		sub	cx, offset DGROUP:NUMBER_TEXT
		shr	cx, 1
		push	es
		pop	ds
		push	bx
		push	si
		mov	bx, offset DGROUP:directives
		mov	dx, DIRECTIVE_COUNT
directive_find:	cmp	cx, [bx].dir_words
		je	directive_compare
directive_find_next:
		add	bx, size DirectiveEntry
		dec	dx
		jne	directive_find
		pop	word ptr INPUT_POINTER		; this is SI, the place after the name
		pop	bx
		pop	cx
		and	cl, cl
		je	directive_unknown
		push	bx
		push	ds
		mov	ax, offset DGROUP:NUMBER_TEXT
		push	ax
		mov	ax, MSG_UNKNOWN_DIRECTIVE
		push	ax
		call	far ptr _REPORT_ERROR
		add	sp, 6
		pop	bx
directive_unknown:
		reload_input
		mov	al, [si]
		inc	si
		xor	ah, ah
		call	skip_line_rest
		xor	ax, ax
		mov	DIRECTIVE, ax
		ret
directive_compare:
		mov	si, [bx].dir_name
		push	cx
		mov	di, offset DGROUP:NUMBER_TEXT
		repe	cmpsw
		pop	cx
		jne	directive_find_next
		sub	dx, DIRECTIVE_COUNT+1
		neg	dx				; from the count that is left
		mov	DIRECTIVE, dx
		mov	di, bx
		pop	si
		pop	bx
		pop	cx
		and	cl, cl
		jne	directive_do
		mov	word ptr INPUT_POINTER, si
		mov	ax, [di].dir_token
		ret
directive_do:	push	ds
		pop	es
		mov	dx, INPUT_LIMIT
		mov	ds, word ptr INPUT_POINTER+2
		mov	al, [si]
		inc	si
		xor	ah, ah
		jmp	es:[di].dir_handler
read_directive	endp

; void _fastcall READ_DIRECTIVE(char run)
_READ_DIRECTIVE	proc	far
		push	bp
		mov	bp, sp
		reload_input
		call	read_directive
		pop	bp
		ret
_READ_DIRECTIVE	endp

; #undef. All of the do_... functions are called from read_directive: AX is the first character after the blanks, and the input is
; being read, ES is DGROUP.
do_undef	proc	near
		xor	ah, ah
		mov	bx, ax
		cmp	ss:CHAR_CLASSES[bx], C_LETTER
		jne	undef_syntax
		call	read_word
		push	di
		push	cx
		xchg	bx, ax
		reload_input
		call	check_line_rest
		pop	cx
		pop	si
		push	ds
		pop	es
		call	predefined_number
		jne	undef_predefined
		call	find_record
		mov	ax, -1
		mov	word ptr es:[bx].nm_macro, ax
		mov	word ptr es:[bx].nm_macro+2, ax
		ret
undef_syntax:	push	ax
		mov	ax, MSG_BAD_DIRECTIVE
		mov	di, es
		mov	cx, offset DGROUP:undef_word
		call	report_with_di_cx
		pop	ax
		call	skip_line_rest
		ret
undef_predefined:
		push	ds
		mov	ax, offset DGROUP:undef_word
		push	ax
		mov	ax, MSG_BAD_DIRECTIVE
		push	ax
		call	far ptr _REPORT_ERROR
		add	sp, 6
		ret
do_undef	endp

; #ifdef and #ifndef: CL is what makes the condition false: -1 no macro, 0 a macro
do_ifdef	proc	near
		mov	cl, -1
		jmp	short test_name
do_ifndef:	mov	cl, 0
test_name:	xor	ah, ah
		mov	bx, ax
		cmp	ss:CHAR_CLASSES[bx], C_LETTER
		jne	test_name_syntax
		push	cx
		call	read_word
		push	di
		xchg	bx, ax
		reload_input
		call	check_line_rest
		pop	si
		cmp	word ptr [si], 'W_'
		je	test_name_output
		cmp	word ptr [si], '__'
		jne	test_name_find
		push	ds
		pop	es
		mov	cx, NAME_LENGTH
		call	predefined_after_underscores
		pop	cx
		cmp	ax, 1
		jae	test_name_result
		push	cx
test_name_output:
		push	si
		push	NAME_SUM
		push	NAME_LENGTH
		call	far ptr BEGIN_OUTPUT
		pop	NAME_LENGTH
		pop	NAME_SUM
		pop	si
test_name_find:	call	find_record
		pop	cx
		mov	ax, word ptr es:[bx].nm_macro+2	; MACRO_NONE gives a carry
		add	ax, 1
test_name_result:
		sbb	ax, ax
		cmp	al, cl
		je	condition_false
condition_true:	mov	ax, COND_TAKEN
condition_begin:
		push	ax
		call	far ptr PUSH_CONDITION
condition_done:	ret
test_name_syntax:
		push	ax
		mov	ax, offset DGROUP:ifdef_word
		and	cl, cl
		jne	test_name_report
		mov	ax, offset DGROUP:ifndef_word
test_name_report:
		xchg	cx, ax
		mov	ax, MSG_BAD_DIRECTIVE
		mov	di, es
		call	report_with_di_cx
		pop	ax
		call	skip_line_rest
		jmp	condition_true
condition_false:
		mov	ax, 1
		push	ax
		dec	ax
		push	ax
		call	far ptr SKIP_GROUP
		cmp	DIRECTIVE, DIR_ELIF
		je	condition_true
		cmp	DIRECTIVE, DIR_ELSE
		jne	condition_done
		mov	ax, COND_ELSE
		jmp	condition_begin
do_ifdef	endp

do_if		proc	near
		dec	si
		leave_reading
		call	far ptr READ_CONDITION
		or	ax, ax
		je	condition_false
		jmp	condition_true
do_if		endp

; #else after a group that was used: the next group is not
do_else		proc	near
		push	es
		les	bx, es:CONDITIONS
		mov	cx, es
		or	cx, bx
		je	else_misplaced
		cmp	es:[bx].cond_state, COND_TAKEN
		jne	else_misplaced
		pop	es
		call	check_line_rest
		xor	ax, ax
		push	ax
		push	ax
		call	far ptr SKIP_GROUP
condition_end:	les	di, CONDITIONS
		mov	ax, word ptr es:[di].cond_outer+2
		mov	word ptr CONDITIONS+2, ax
		mov	ax, word ptr es:[di].cond_outer
		mov	word ptr CONDITIONS, ax
		call	far ptr HEAP_LIST_DISPOSE
		ret
else_misplaced:	pop	es
		mov	ax, MSG_MISPLACED_ELSE
		call	report
		call	skip_line_rest
		ret
do_else		endp

do_endif	proc	near
		push	es
		les	bx, es:CONDITIONS
		mov	cx, es
		or	cx, bx
		pop	es
		je	endif_misplaced
		call	check_line_rest
		jmp	condition_end
endif_misplaced:
		mov	ax, MSG_MISPLACED_ENDIF
		call	report
		call	skip_line_rest
		ret
do_endif	endp

; #elif after a group that was used: all the groups up to #endif are not
do_elif		proc	near
		push	es
		les	bx, es:CONDITIONS
		mov	cx, es
		or	cx, bx
		je	elif_misplaced
		cmp	es:[bx].cond_state, COND_TAKEN
		jne	elif_misplaced
		pop	es
		call	skip_line_rest
elif_skip:	mov	ax, 1
		push	ax
		push	ax
		call	far ptr SKIP_GROUP
		cmp	DIRECTIVE, DIR_ENDIF
		jne	elif_skip
		jmp	condition_end
elif_misplaced:	pop	es
		mov	ax, MSG_MISPLACED_ELIF
		call	report
		call	skip_line_rest
		ret
do_elif		endp

do_include	proc	near
		leave_reading
		xor	ah, ah
		push	ax
		call	far ptr DIRECTIVE_INCLUDE
		ret
do_include	endp

do_line		proc	near
		dec	si
		leave_reading
		call	far ptr DIRECTIVE_LINE
		ret
do_line		endp

do_error	proc	near
		leave_reading
		mov	ah, 0
		push	ax
		call	far ptr DIRECTIVE_ERROR
		ret
do_error	endp

do_pragma	proc	near
		leave_reading
		mov	ah, 0
		push	ax
		call	far ptr DIRECTIVE_PRAGMA
		ret
do_pragma	endp

; #define
define_underscores:
		push	bx
		push	cx
		push	si
		push	di
		mov	si, di
		call	predefined_after_underscores
		pop	di
		pop	si
		pop	cx
		pop	bx
		je	define_keep_name
		push	cx
		push	di
		mov	ax, MSG_DEFINE_NEEDS_NAME
		push	ax
		call	report
		pop	ax
		pop	di
		pop	cx
		jmp	short define_keep_name
define_no_name:	push	ax
		mov	ax, MSG_DEFINE_NEEDS_NAME
		call	report
		pop	ax
		call	skip_line_rest
		jmp	define_done
do_define	proc	near
; the variables are above BP
new_sum		equ	word ptr [bp+2]
new_length	equ	word ptr [bp+4]
new_kind	equ	word ptr [bp+6]		; MACRO_PLAIN, or the number of parameters
new_parameters	equ	dword ptr [bp+8]
DEFINE_LOCALS	equ	10
		sub	sp, DEFINE_LOCALS
		inc	bp				; odd: marks a frame that is not a far one
		push	bp
		mov	bp, sp
		xor	ah, ah
		mov	bx, ax
		cmp	ss:CHAR_CLASSES[bx], C_LETTER
		jne	define_no_name
		call	read_word
		mov	new_sum, ax
		mov	new_length, cx
		cmp	word ptr [di], '__'
		je	define_underscores
define_keep_name:
		push	si
		mov	si, di
		push	es
		mov	di, offset DGROUP:macro_name
		push	ds
		pop	es
		shr	cx, 1
		inc	cx
		rep	movsw
		pop	es
		pop	si
		mov	new_kind, MACRO_PLAIN
		xchg	bx, ax
		cmp	al, '('
		je	define_parameters
		dec	word ptr INPUT_POINTER
define_read_body:
		call	read_body
define_have_body:
		call	trim_line
		mov	di, si
		add	di, cx
		cmp	cx, 1
		jbe	define_one_char
		cmp	byte ptr [di-1], CHAR_PASTE
		je	define_paste_at_end
define_store:	mov	ax, CHAR_SEPARATOR
		stosw
		mov	TEXT_POINTER, di
		inc	cx
		mov	BODY_LENGTH, cx
		mov	ax, new_length
		mov	NAME_LENGTH, ax
		mov	di, si
		mov	ax, new_kind
		mov	dx, new_sum
		mov	si, offset DGROUP:macro_name
		mov	bx, word ptr new_parameters
		mov	cx, word ptr new_parameters+2
		call	store_macro
define_done:	mov	TEXT_POINTER, offset DGROUP:NUMBER_TEXT
		pop	bp
		dec	bp
		add	sp, DEFINE_LOCALS
		ret
define_one_char:
		cmp	byte ptr [si], CHAR_PASTE
		jne	define_store
define_paste_at_end:
		push	cx
		push	si
		push	di
		push	ds
		mov	ax, offset DGROUP:define_word
		push	ax
		mov	ax, MSG_BAD_DIRECTIVE
		push	ax
		call	far ptr _REPORT_ERROR
		add	sp, 6
		pop	di
		pop	si
		pop	cx
		jmp	define_store
define_parameters:
		xor	ax, ax
		mov	word ptr new_parameters, ax
		mov	word ptr new_parameters+2, ax
		mov	new_kind, ax
		call	reload_next_nonblank
		cmp	al, ')'
		jne	define_parameter
		leave_reading
		jmp	define_read_body
define_twice:	push	cx
		push	dx
		push	si
		push	ds
		push	si
		mov	ax, MSG_MULTIPLE_DECLARATION
		push	ax
		call	far ptr _REPORT_ERROR
		add	sp, 6
		pop	si
		pop	dx
		pop	cx
		jmp	short define_new
define_maybe_underscore:
		cmp	al, '_'
		je	define_add
		push	ax
		mov	ax, MSG_ARGUMENT_SYNTAX
		call	report
		pop	ax
		call	skip_line_rest
		jmp	define_done
define_parameter:
		push	bx
		xor	ah, ah
		mov	bx, ax
		test	es:CHAR_TYPES[bx], CT_WORD_START
		pop	bx
		je	define_maybe_underscore
define_add:	call	read_word
		push	bx
		inc	cx
		shr	cx, 1
		mov	dx, NAME_SUM
		mov	si, di
		les	bx, new_parameters
		jmp	short define_compare_more
define_compare:	cmp	dx, es:[bx].par_sum
		jne	define_compare_next
		cmp	cx, es:[bx].par_words
		jne	define_compare_next
		push	cx
		push	si
		lea	di, [bx].par_name
		repe	cmpsw
		pop	si
		pop	cx
		je	define_twice
define_compare_next:
		les	bx, es:[bx].par_next
define_compare_more:
		mov	ax, es
		or	ax, bx
		jne	define_compare
define_new:	mov	ax, NAME_LENGTH
		add	ax, par_name+1
		and	al, not 1
		push	cx
		push	dx
		push	si
		call	far ptr HEAP_LIST_ALLOC
		pop	si
		pop	dx
		pop	cx
		mov	ax, di
		xchg	ax, word ptr new_parameters
		stosw
		mov	ax, es
		xchg	ax, word ptr new_parameters+2
		stosw
		mov	ax, dx
		stosw
		mov	ax, cx
		stosw
		rep	movsw
		inc	new_kind
		pop	ax
		call	reload_skip_blanks
		cmp	al, ')'
		je	define_last_parameter
		cmp	al, ','
		jne	define_bad_separator
		call	next_nonblank
		jmp	define_parameter
define_bad_separator:
		push	ax
		mov	ax, MSG_ARGUMENT_SEPARATOR
		call	report
		pop	ax
		call	skip_line_rest
		jmp	define_done
define_last_parameter:
		call	next_nonblank
		push	es
		pop	ds
		dec	si
		mov	word ptr INPUT_POINTER, si
		xor	bl, bl
		les	cx, new_parameters
		call	read_marked_line
		mov	si, offset DGROUP:NUMBER_TEXT
		mov	ah, byte ptr new_kind
define_mark:	mov	al, [si]
		inc	si
		and	al, al
		je	define_marks_done
		jns	define_mark
		cmp	al, CHAR_STRING
		je	define_string
		cmp	al, CHAR_PASTE
		je	define_paste
		cmp	al, CHAR_LITERAL
		je	define_skip_literal
		cmp	al, CHAR_SEPARATOR
		jae	define_mark
		sub	al, ah				; the list has the last parameter first
		not	al
		mov	[si-1], al
		jmp	define_mark
define_skip_literal:
		inc	si
		jmp	define_mark
define_paste:	or	new_kind, MACRO_HAS_MARKS
		jmp	define_mark
define_string:	or	new_kind, MACRO_HAS_MARKS
		mov	al, [si]			; # needs a parameter after it
		and	al, al
		jns	define_string_wrong
		cmp	al, CHAR_SEPARATOR
		jb	define_mark
define_string_wrong:
		push	ds
		mov	ax, offset DGROUP:define_word
		push	ax
		mov	ax, MSG_BAD_DIRECTIVE
		push	ax
		call	far ptr _REPORT_ERROR
		add	sp, 6
		jmp	define_done
define_marks_done:
		jmp	define_have_body
do_define	endp
