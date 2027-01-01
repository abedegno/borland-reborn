; EXPAND.INC, a part of SCANNER.ASM: is a word a macro? The table of names, defined(), and the call of a macro

; looks at the word at TEXT_POINTER, which read_name has measured. Out: AX negative: it is no macro, and FOUND_NAME is its record;
; 0: a macro, whose text is the input now; above 0: a macro that begins with this character, the rest is the input.
word_not_to_expand:
		cmp	NAME_IS_PASTED, 0
		jne	word_look
		call	find_record
		mov	word ptr FOUND_NAME, bx
		mov	word ptr FOUND_NAME+2, es
		mov	NAME_WAS_KEPT, 1
		mov	ax, -2
		ret
word_underscores:
		cmp	word ptr [si], '__'		; these may be macros of the memory model and of
		je	word_predefined			; Windows, which are defined with the output
		cmp	word ptr [si], 'W_'
		jne	word_maybe_defined
word_predefined:
		push	ds
		pop	es
		push	si
		push	NAME_SUM
		push	NAME_LENGTH
		call	far ptr BEGIN_OUTPUT_IN_TOKEN
		pop	NAME_LENGTH
		pop	NAME_SUM
		pop	si
		mov	cx, NAME_LENGTH
		call	predefined_number
		je	word_maybe_defined
		push	ax
		call	far ptr EXPAND_PREDEFINED
		ret
word_in_directive:
		cmp	word ptr [si], 'ed'		; defined
		jne	word_maybe_macro
		cmp	word ptr [si+2], 'if'
		jne	word_maybe_macro
		cmp	word ptr [si+4], 'en'
		jne	word_maybe_macro
		cmp	word ptr [si+6], 'd'
		jne	word_maybe_macro
		call	read_defined
		ret
expand_word	proc	near
		mov	si, TEXT_POINTER
		xor	al, al
		mov	NAME_WAS_KEPT, al
		xchg	al, KEEP_NEXT_NAME
		and	al, al
		jne	word_not_to_expand
word_look:	cmp	byte ptr [si], '_'
		je	word_underscores
word_maybe_defined:
		cmp	IN_DIRECTIVE, 0
		jne	word_in_directive
word_maybe_macro:
		call	find_record
		mov	word ptr FOUND_NAME, bx
		mov	word ptr FOUND_NAME+2, es
		mov	ax, word ptr es:[bx].nm_macro+2
		inc	ax
		jne	word_call
		mov	NAME_WAS_KEPT, 1
		mov	ax, -2
		ret
word_call:	call	call_macro
		or	ax, ax
		jne	word_call_done
		dec	ax				; no arguments: it is only a name
		ret
word_call_done:	xor	ax, ax
		ret
expand_word	endp

; int EXPAND_NAME(void)
EXPAND_NAME	proc	far
		push	bp
		mov	bp, sp
		call	expand_word
		pop	bp
		ret
EXPAND_NAME	endp

; defined NAME or defined(NAME) in #if. Out: AL '0' or '1'.
defined_syntax:	mov	ax, MSG_EXPRESSION_SYNTAX
		call	report
		leave_reading
		mov	al, '0'
		ret
read_defined	proc	near
		call	reload_next_nonblank
		cmp	al, CHAR_EOF
		je	defined_syntax
		xor	cl, cl
		cmp	al, '('
		jne	defined_name
		call	next_nonblank
		cmp	al, CHAR_EOF
		je	defined_syntax
		mov	cl, 1
defined_name:	mov	bl, al
		xor	bh, bh
		cmp	ss:CHAR_CLASSES[bx], C_LETTER
		jne	defined_syntax
		push	cx
		call	read_word
		dec	word ptr INPUT_POINTER
		pop	cx
		push	di
		and	cl, cl
		je	defined_test
		call	reload_next_nonblank
		leave_reading
		cmp	al, ')'
		je	defined_test
		mov	ax, MSG_EXPRESSION_SYNTAX
		push	ax
		call	far ptr _REPORT_ERROR
		pop	ax
		dec	word ptr INPUT_POINTER
defined_test:	pop	si
		call	test_defined
		add	al, '0'
		ret
read_defined	endp

; is the name at SI a macro? Out: AX 1 or 0.
test_defined	proc	near
		cmp	word ptr [si], '__'
		je	test_defined_underscores
		cmp	word ptr [si], 'W_'
		je	test_defined_output
test_defined_find:
		call	find_record
		mov	ax, word ptr es:[bx].nm_macro+2
		cmp	ax, -1
		sbb	ax, ax
		neg	ax
		ret
test_defined_underscores:
		push	ds
		pop	es
		mov	cx, NAME_LENGTH
		call	predefined_after_underscores
		jne	test_defined_yes
test_defined_output:
		push	si
		push	NAME_SUM
		push	NAME_LENGTH
		call	far ptr BEGIN_OUTPUT
		pop	NAME_LENGTH
		pop	NAME_SUM
		pop	si
		jmp	test_defined_find
test_defined_yes:
		mov	ax, 1
		ret
test_defined	endp

; int IS_DEFINED(char near *name). The compiler calls it for a precompiled header; CPP.EXE does not.
IS_DEFINED	proc	far
		arg	name_asked:word = ASKED_ARGUMENTS
		push	bp
		mov	bp, sp
		push	di
		push	si
		mov	si, name_asked
		call	measure_name
		call	test_defined
		pop	si
		pop	di
		pop	bp
		ret	ASKED_ARGUMENTS
IS_DEFINED	endp

; the length and the sum of the name at SI go to NAME_LENGTH and NAME_SUM; SI is kept
measure_name	proc	near
		push	si
		xor	cx, cx
		xor	dx, dx
		xor	ah, ah
measure_next:	mov	al, [si]
		inc	si
		and	al, al
		je	measure_end
		add	dx, ax
		inc	cx
		jmp	measure_next
measure_end:	sub	dx, cx
		mov	NAME_LENGTH, cx
		mov	NAME_SUM, dx
		pop	si
		ret
measure_name	endp

; the record of the name at SI with NAME_LENGTH and NAME_SUM; a new one when there is none. Out: ES:BX.
find_record	proc	near
		mov	cx, NAME_LENGTH
		mov	bx, NAME_SUM
		shl	bx, 1
		shl	bx, 1
		and	bx, (NAME_LISTS-1)*4
		add	bx, offset NAME_TABLE
		mov	dx, seg NAME_TABLE
		mov	es, dx
find_next:	mov	dx, es
		les	di, es:[bx]
		mov	ax, es
		or	ax, di
		je	find_add
		lea	bx, [di]			; the next pointer comes first in a record
		cmp	cl, es:[di].nm_length
		jne	find_next
		push	si
		push	cx
		add	di, nm_text
		inc	cx
		shr	cx, 1
		repe	cmpsw
		pop	cx
		pop	si
		jne	find_next
		sub	bx, 0				; not zero: it was there
		ret
find_new_chunk:	push	bx
		push	dx
		push	cx
		sub	ax, word ptr KEEP_NEXT		; how much is missing
		push	ax
		call	far ptr NEW_KEEP_CHUNK
		pop	cx
		pop	dx
		pop	bx
find_add:	mov	ax, cx
ifdef BCC
		add	ax, size NameRecord + 1
else
		add	ax, size NameRecord
endif
		les	di, KEEP_NEXT
		add	ax, di
		jb	find_new_chunk
		cmp	ax, KEEP_END
		ja	find_new_chunk
		mov	word ptr KEEP_NEXT, ax
ifdef BCC
		mov	al, KEEP_NAME
		stosb
endif
		push	ds
		mov	ds, dx
		mov	[bx], di
		mov	[bx+2], es
		pop	ds
		mov	bx, di
		xor	ax, ax
		stosw
		stosw
		stosw
		stosw
		dec	ax
		stosw
		stosw
		inc	al
		stosb
		mov	al, cl
		stosb
		shr	cx, 1
		inc	cx
		rep	movsw
		ret
find_record	endp

; NAME FIND_NAME(void): SI is the address of the text
FIND_NAME	proc	far
		push	bp
		mov	bp, sp
		push	di
		push	si
		call	measure_name
		call	find_record
		mov	dx, es
		mov	ax, bx
		pop	si
		pop	di
		pop	bp
		ret
FIND_NAME	endp

; the macro of the name record ES:BX becomes the input. When it has parameters the arguments are read first. Out: AX 1, or 0 when
; no ( follows: then it is only a name.
call_macro	proc	near
		local	macro_record:dword, arguments:dword, last_argument:dword, needs_raw:byte:2, maybe_empty:byte:2, arguments_left:byte:2, parameters:byte:2 = CALL_LOCALS
		push	bp
		mov	bp, sp
		sub	sp, CALL_LOCALS
		push	ds
		lds	si, es:[bx].nm_macro
		mov	al, [si]
		inc	si
		inc	al				; MACRO_PLAIN?
		jne	call_with_arguments
		pop	ds
		push	ds
		mov	ds, word ptr es:[bx].nm_macro+2
		xor	ax, ax
		mov	dx, ax
		call	enter_macro
		pop	ds
		mov	ax, 1
		add	sp, CALL_LOCALS
		pop	bp
		ret
call_with_arguments:
		pop	ds
		dec	al
		cbw					; AH is not 0 with MACRO_HAS_MARKS
		mov	needs_raw, ah
		and	al, not MACRO_HAS_MARKS
		mov	arguments_left, al
		mov	parameters, al
		mov	word ptr macro_record, bx
		mov	word ptr macro_record+2, es
		xor	ax, ax
		mov	word ptr arguments, ax
		mov	word ptr arguments+2, ax
		mov	word ptr last_argument, ax
		mov	word ptr last_argument+2, ax
		reload_input
call_find_paren:
		call	next_nonblank
		cmp	es:IN_DIRECTIVE, 0
		jne	call_check_paren
		cmp	al, LF
		je	call_next_line
		cmp	al, CR
		je	call_next_line
call_check_paren:
		leave_reading
		cmp	al, '('
		je	call_begin
		mov	char_text, al
		push	ds
		mov	ax, offset DGROUP:char_text
		push	ax
		call	far ptr READ_TEXT
ifndef BCC
		push	ds				; the last text is read first
		mov	ax, offset DGROUP:blank_text
		push	ax
		call	far ptr READ_TEXT
endif
		xor	ax, ax
		add	sp, CALL_LOCALS
		pop	bp
		ret
call_next_line:	call	end_line
		jmp	call_find_paren
call_begin:	xor	ax, ax
		mov	word ptr arguments, ax
		mov	word ptr arguments+2, ax
		mov	word ptr last_argument, ax
		mov	word ptr last_argument+2, ax
		mov	maybe_empty, 0
		reload_input
		call	next_nonblank
		push	es
		pop	ds
		dec	si
		mov	word ptr INPUT_POINTER, si
		cmp	al, ')'
		je	call_argument
		inc	maybe_empty
		jmp	short call_argument
call_maybe_empty:
		cmp	dl, ')'
		jne	call_keep_argument
		dec	maybe_empty			; () has no argument
		je	call_keep_argument
		mov	al, parameters
		cmp	al, arguments_left
		jne	call_keep_argument
		add	sp, 4				; the pointer to its text
		jmp	call_end
call_argument:	push	TEXT_POINTER
		mov	di, offset collect_argument
		cmp	needs_raw, 0
		je	call_collect
		mov	di, offset collect_both_texts
call_collect:	call	di
		pop	si
		mov	dl, al
		push	es
		push	di
		mov	bx, si
		add	bx, cx
call_trim_left:	mov	al, [si]
		inc	si
		cmp	al, ' '
		je	call_trim_left
		cmp	al, TAB
		je	call_trim_left
		dec	si
call_trim_right:
		dec	bx
		cmp	bx, si
		jb	call_trimmed
		mov	al, [bx]
		cmp	al, ' '
		je	call_trim_right
		cmp	al, TAB
		je	call_trim_right
call_trimmed:	inc	bx
		mov	byte ptr [bx], 0
		sub	bx, si
		je	call_maybe_empty
call_keep_argument:
		lea	cx, [bx+2]
		mov	ax, cx
		add	ax, arg_text
		and	al, not 1
		push	cx
		push	dx
		push	si
		call	far ptr HEAP_LIST_ALLOC
		pop	si
		pop	dx
		pop	cx
		push	ds
		lds	bx, arguments
		mov	ax, ds
		or	ax, bx
		jne	call_link_argument
		mov	word ptr arguments, di
		mov	word ptr arguments+2, es
call_linked:	pop	ds
		mov	word ptr last_argument, di
		mov	word ptr last_argument+2, es
		xor	ax, ax
		stosw
		stosw
		pop	ax				; what collect_both_texts gave
		stosw
		pop	ax
		stosw
		shr	cx, 1
		rep	movsw
		dec	arguments_left
		cmp	dl, ','
		je	call_argument
call_end:	cmp	arguments_left, 0
		jne	call_wrong_number
		push	ds
		les	bx, macro_record
		mov	ax, word ptr arguments
		mov	dx, word ptr arguments+2
		lds	si, es:[bx].nm_macro
		inc	si
		call	enter_macro
		pop	ds
call_done:	mov	ax, 1
		add	sp, CALL_LOCALS
		pop	bp
		ret
call_wrong_number:
		les	bx, macro_record
		add	bx, nm_text
		push	es
		push	bx
		mov	ax, MSG_ARGUMENT_COUNT
		push	ax
		call	far ptr _REPORT_ERROR
		add	sp, 6
		jmp	call_done
call_link_argument:
		lds	bx, last_argument
		mov	[bx], di
		mov	[bx+2], es
		jmp	call_linked
call_macro	endp
