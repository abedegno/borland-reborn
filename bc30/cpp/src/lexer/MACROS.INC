; MACROS.INC, a part of SCANNER.ASM: reading the text of a macro and storing it

; the text in NUMBER_TEXT without the blanks around it. Out: SI its address, CX its length.
trim_line	proc	near
		push	ds
		pop	es
		xor	cx, cx
		mov	si, offset DGROUP:NUMBER_TEXT
		mov	al, [si]
		inc	si
		and	al, al
		je	trim_nothing
trim_left:	cmp	al, TAB
		je	trim_left_next
		cmp	al, ' '
		jne	trim_measure
trim_left_next:	mov	al, [si]
		inc	si
		jmp	trim_left
trim_measure:	dec	si
		mov	di, si
		mov	cx, -1
		mov	al, 0
		repne	scasb
		not	cx
		dec	di
		dec	cx
		je	trim_end
trim_right:	dec	di
		mov	al, [di]
		cmp	al, TAB
		je	trim_right_next
		cmp	al, CHAR_SEPARATOR
		je	trim_right_next
		cmp	al, ' '
		jne	trim_end
trim_right_next:
		dec	cx
		jne	trim_right
trim_end:	mov	byte ptr [di+1], 0
		ret
trim_nothing:	dec	si
		ret
trim_line	endp

; char near *TRIM_TEXT(void)
TRIM_TEXT	proc	far
		push	bp
		mov	bp, sp
		call	trim_line
		mov	ax, si
		pop	bp
		ret
TRIM_TEXT	endp

; copies the word that begins with AL to NAME_BUFFER. Out: DI = NAME_BUFFER, CX and NAME_LENGTH its length, AX and NAME_SUM its
; sum, BX the character after it; DS is DGROUP and INPUT_POINTER is after that character. BP is the sum here.
word_refill:	push	cx
		push	di
		xchg	bp, es:NAME_SUM
		call	refill
		xchg	bp, es:NAME_SUM
		pop	di
		pop	cx
		jmp	short word_char
read_word	proc	near
		mov	di, offset DGROUP:NAME_BUFFER
		xor	cx, cx
		mov	es:NAME_SUM, bp
		xor	bp, bp
		xor	ah, ah
		jmp	short word_char
word_next:	next_char	word_refill
word_char:	cmp	al, '_'
		je	word_put
		mov	bx, ax
		test	es:CHAR_TYPES[bx], CT_WORD
		je	word_end
word_put:	cmp	cx, es:NAME_LIMIT_WORD
		jae	word_next
		stosb
		inc	cx
		add	bp, ax
		jmp	word_next
word_end:	xchg	bx, ax
		leave_reading
		mov	byte ptr [di], 0
		sub	bp, cx
		mov	ax, bp
		xchg	bp, NAME_SUM
		mov	NAME_LENGTH, cx
		mov	di, offset DGROUP:NAME_BUFFER
		ret
read_word	endp

; the same for C, from the character before INPUT_POINTER on. Nothing calls it.
READ_WORD_AGAIN	proc	far
		push	bp
		mov	bp, sp
		reload_input
		mov	al, [si-1]
		call	read_word
		xchg	bx, ax
		pop	bp
		ret
READ_WORD_AGAIN	endp

; what a character is for read_body: an index into body_handlers
body_classes	label	byte
		db	9 dup (B_TEXT)					; 00h to 08h
		db	B_BLANK, B_LINE_END, B_BLANK, B_BLANK		; tab  LF  0Bh  0Ch
		db	B_LINE_END					; CR
		db	12 dup (B_TEXT)					; 0Eh to 19h
		db	B_EOF						; end of file
		db	5 dup (B_TEXT)					; 1Bh to 1Fh
		db	B_BLANK, B_TEXT, B_QUOTE, B_HASH		; blank  !  "  #
		db	3 dup (B_TEXT)					; $ to &
		db	B_QUOTE						; '
		db	7 dup (B_TEXT)					; ( to .
		db	B_SLASH						; /
		db	44 dup (B_TEXT)					; 0 to [
		db	B_BACKSLASH					; \
		db	35 dup (B_TEXT)					; ] to 7Fh
		db	128 dup (B_MARK)				; 80h to FFh
body_handlers	label	word
		dw	body_put			; B_TEXT
		dw	body_mark			; B_MARK
		dw	body_blank			; B_BLANK
		dw	body_line_end			; B_LINE_END
		dw	body_eof			; B_EOF
		dw	body_quote			; B_QUOTE
		dw	body_hash			; B_HASH
		dw	body_slash			; B_SLASH
		dw	body_backslash			; B_BACKSLASH

; copies the text of a macro without parameters to NUMBER_TEXT, up to the end of the line. DS is DGROUP. CX is the room that
; is left.
body_refill:	push	di
		push	cx
		call	refill
		pop	cx
		pop	di
		xor	ah, ah
		jmp	short body_char
read_body	proc	near
		mov	IN_DIRECTIVE, 1
		mov	di, offset DGROUP:NUMBER_TEXT
		mov	cx, TEXT_SIZE-1
body_reload:	reload_input
body_next_ah:	xor	ah, ah
body_next:	next_char	body_refill
body_char:	mov	bx, ax
		mov	bl, cs:body_classes[bx]
		xor	bh, bh
		jmp	cs:body_handlers[bx]
body_eof:	leave_reading
		push	di
		push	cx
		xor	ax, ax
		push	ax
		call	far ptr POP_INPUT
		pop	cx
		pop	di
		and	ax, ax
		jne	body_reload
		jmp	body_end
body_put:	jcxz	body_next
		stosb
		dec	cx
		jmp	body_next
body_mark:	cmp	cx, 2
		jb	body_next
		mov	ah, al
		mov	al, CHAR_LITERAL
		stosw
		dec	cx
		dec	cx
		xor	ah, ah
		jmp	body_next
body_slash_refill:
		push	di
		push	cx
		call	refill
		pop	cx
		pop	di
		dec	si
body_slash:	next_char	body_slash_refill
		cmp	al, '*'
		je	body_comment
		cmp	al, '/'
		je	body_slash_slash
		dec	si
		mov	al, '/'
		jmp	body_put
body_comment:	push	cx
		push	di
		call	pass_comment
		pop	di
		pop	cx
body_blank:	mov	ax, ' '
		cmp	di, offset DGROUP:NUMBER_TEXT
		jbe	body_put
		cmp	byte ptr es:[di-1], ' '
		jne	body_put
		jmp	body_next
body_slash_slash:
		cmp	es:CPLUSPLUS, 0
		jne	body_line_comment
		cmp	es:LANGUAGE, 0
		jne	body_put			; bug: one of two slashes is lost
body_line_comment:
		call	pass_line_comment
		jmp	body_blank
body_backslash_refill:
		push	di
		push	cx
		call	refill
		pop	cx
		pop	di
		dec	si
body_backslash:	next_char	body_backslash_refill
		cmp	al, LF
		je	body_joined_line
		cmp	al, CR
		jne	body_put			; bug: the backslash is lost
body_joined_line:
		push	di
		push	cx
		call	end_line
		pop	cx
		pop	di
		jmp	body_next_ah
body_hash_refill:
		push	di
		push	cx
		call	refill
		pop	cx
		pop	di
		dec	si
body_hash:	cmp	si, dx
		jae	body_hash_refill
		cmp	byte ptr [si], '#'
		jne	body_hash_put
		inc	si
body_hash_trim:	cmp	di, offset DGROUP:NUMBER_TEXT
		je	body_hash_first
		cmp	byte ptr es:[di-1], ' '
		jne	body_hash_skip
		dec	di
		inc	cx
		jmp	body_hash_trim
body_hash_skip_refill:
		push	di
		push	cx
		call	refill
		pop	cx
		pop	di
		dec	si
body_hash_skip:	next_char	body_hash_skip_refill
		mov	bx, ax
		cmp	cs:body_classes[bx], B_BLANK
		mov	bh, 0
		je	body_hash_skip
		dec	si
		mov	al, CHAR_PASTE
body_hash_put:	jcxz	body_hash_done
		stosb
		dec	cx
body_hash_done:	jmp	body_next
body_hash_first:
		dec	si
		push	di
		push	cx
		mov	ax, MSG_BAD_DIRECTIVE
		mov	di, es
		mov	cx, offset DGROUP:define_word
		call	report_with_di_cx
		pop	cx
		pop	di
		jmp	body_next_ah
body_quote:	leave_reading
		mov	TEXT_POINTER, di
		mov	dl, 0
		mov	bx, offset EMIT_CHAR
		mov	cx, seg EMIT_CHAR
		call	copy_literal_text
		or	ax, ax
		je	body_end
		mov	di, TEXT_POINTER
		mov	cx, offset DGROUP:TEXT_LAST
		sub	cx, di
		jmp	body_reload
body_line_end:	dec	si
		leave_reading
body_end:	mov	byte ptr [di], 0
		mov	IN_DIRECTIVE, 0
		mov	TEXT_POINTER, offset DGROUP:NUMBER_TEXT
		jcxz	body_too_long
		ret
body_too_long:	mov	ax, MSG_EXPANSION_TOO_LONG
		push	ax
		call	far ptr _REPORT_ERROR
		pop	ax
		ret
read_body	endp

; copies the rest of the line to TEXT_POINTER and NUMBER_TEXT. In: BL 1 to expand the macros, 0 not to; ES:CX the parameters of a
; macro that is being defined, or 0: their names become numbers from 80h on.
read_marked_line	proc	near
parameters_wanted equ	dword ptr [bp+2]
MARKED_LOCALS	equ	4
		sub	sp, MARKED_LOCALS
		inc	bp
		push	bp
		mov	bp, sp
		mov	word ptr parameters_wanted, cx
		mov	word ptr parameters_wanted+2, es
		and	bl, bl
		mov	bx, offset DGROUP:DEFINE_CLASSES
		je	marked_begin
		mov	bx, offset DGROUP:LINE_CLASSES
marked_begin:	mov	CLASS_TABLE, bx
		mov	IN_DIRECTIVE, 1
		mov	di, TEXT_POINTER
		mov	byte ptr [di], 0
marked_next:	call	READ_TOKEN
		cmp	ax, TOK_IDENT
		je	marked_name
		and	ax, ax
		je	marked_end
		cmp	ax, TOK_END_OF_LINE
		jne	marked_next
		dec	word ptr INPUT_POINTER
marked_end:	mov	bx, offset DGROUP:CHAR_CLASSES
		mov	CLASS_TABLE, bx
		mov	IN_DIRECTIVE, 0
		mov	ax, TEXT_POINTER
		cmp	ax, offset DGROUP:TEXT_LAST
		jae	marked_too_long
marked_done:	mov	di, offset DGROUP:NUMBER_TEXT
		mov	TEXT_POINTER, di
		pop	bp
		dec	bp
		add	sp, MARKED_LOCALS
		ret
marked_too_long:
		mov	ax, MSG_EXPANSION_TOO_LONG
		push	ax
		call	far ptr _REPORT_ERROR
		pop	ax
		jmp	marked_done
marked_name:	les	di, parameters_wanted
		mov	ax, es
		or	ax, di
		jne	marked_find
		mov	ax, NAME_LENGTH
		add	TEXT_POINTER, ax
		jmp	marked_next
marked_find:	mov	cx, NAME_LENGTH
		inc	cx
		shr	cx, 1
		mov	dx, NAME_SUM
		mov	si, TEXT_POINTER
		xor	bx, bx
marked_compare:	cmp	dx, es:[di].par_sum
		jne	marked_compare_next
		cmp	cx, es:[di].par_words
		jne	marked_compare_next
		push	cx
		push	si
		push	di
		add	di, par_name
		repe	cmpsw
		pop	di
		pop	si
		pop	cx
		je	marked_is_parameter
marked_compare_next:
		inc	bx
		les	di, es:[di].par_next
		mov	ax, es
		or	ax, di
		jne	marked_compare
		mov	ax, NAME_LENGTH
		add	TEXT_POINTER, ax
		jmp	marked_next
marked_is_parameter:
		mov	di, TEXT_POINTER
		cmp	di, offset DGROUP:TEXT_LAST
		jae	marked_is_parameter_done
		add	bl, FIRST_PARAMETER
		mov	[di], bx
		inc	TEXT_POINTER
marked_is_parameter_done:
		jmp	marked_next
read_marked_line	endp

; void READ_LINE_TEXT(void): BL is 1 to expand the macros
READ_LINE_TEXT	proc	far
		push	bp
		mov	bp, sp
		xor	cx, cx
		mov	es, cx
		call	read_marked_line
		pop	bp
		ret
READ_LINE_TEXT	endp

; void DEFINE_MACRO(char far *name, char far *text)
DEFINE_MACRO	proc	far
		arg	text_given:dword, name_given:dword = DEFINE_ARGUMENTS
		push	bp
		mov	bp, sp
		push	si
		push	di
		cld
		push	ds
		pop	es
		lds	si, name_given
		mov	di, es:TEXT_POINTER
define_copy_name:
		mov	al, [si]
		inc	si
		stosb
		and	al, al
		jne	define_copy_name
		push	es
		pop	ds
		mov	si, TEXT_POINTER
		call	FIND_NAME
		les	di, text_given
		mov	cx, -1
		mov	al, 0
		repne	scasb
		not	cx
		dec	cx
		mov	BODY_LENGTH, cx
		xor	ax, ax
		mov	bx, ax
		mov	cx, ax
		dec	al
		mov	si, TEXT_POINTER
		mov	dx, NAME_SUM
		les	di, text_given
		call	store_macro
		mov	ax, di
		mov	dx, es
		pop	di
		pop	si
		pop	bp
		ret	DEFINE_ARGUMENTS
DEFINE_MACRO	endp

; void REMOVE_MACRO(char far *name). Nothing calls it.
REMOVE_MACRO	proc	far
		arg	name_removed:dword = REMOVE_ARGUMENTS
		push	bp
		mov	bp, sp
		push	si
		push	di
		cld
		push	ds
		pop	es
		lds	si, name_removed
		mov	di, es:TEXT_POINTER
remove_copy_name:
		mov	al, [si]
		inc	si
		stosb
		and	al, al
		jne	remove_copy_name
		push	es
		pop	ds
		mov	si, TEXT_POINTER
		call	FIND_NAME
		mov	word ptr es:[bx].nm_macro, MACRO_NONE
		mov	word ptr es:[bx].nm_macro+2, MACRO_NONE
		pop	di
		pop	si
		pop	bp
		ret	REMOVE_ARGUMENTS
REMOVE_MACRO	endp

; the room for the names of the parameters ES:BX with a 0 after each. Out: AX.
parameters_size	proc	near
		xor	ax, ax
parameters_size_next:
		add	ax, es:[bx].par_words
		inc	ax
		les	bx, es:[bx].par_next
		mov	cx, es
		or	cx, bx
		jne	parameters_size_next
		ret
parameters_size	endp

; copies the names of the parameters DS:BX to ES:DI.
; bug: par_words counts words, but here it is the number of bytes, so that only the first half of each name is kept
copy_parameters	proc	near
		lea	si, [bx].par_name
		mov	cx, [bx].par_words
		inc	cx
		rep	movsb
		lds	bx, [bx].par_next
		mov	cx, ds
		or	cx, bx
		jne	copy_parameters
		ret
copy_parameters	endp

; are the names of the parameters ES:BX the ones at DS:SI? Out: ZF.
compare_parameters	proc	near
		lea	di, [bx].par_name
		mov	cx, es:[bx].par_words
		inc	cx
		repe	cmpsb
		jne	compare_parameters_done
		les	bx, es:[bx].par_next
		mov	cx, es
		or	cx, bx
		jne	compare_parameters
compare_parameters_done:
		ret
compare_parameters	endp

; puts a macro into the record of its name. In: SI the name, NAME_LENGTH, DX its sum, ES:DI the text, BODY_LENGTH, AL MACRO_PLAIN
; or the number of parameters, and CX:BX the parameters. Out: ES:DI the record. Another definition is a warning.
store_macro	proc	near
its_parameters	equ	dword ptr [bp+2]
its_name	equ	word ptr [bp+6]
its_body	equ	dword ptr [bp+8]
its_kind	equ	byte ptr [bp+12]
its_record	equ	dword ptr [bp+14]
its_names_size	equ	word ptr [bp+18]
STORE_LOCALS	equ	18
		sub	sp, STORE_LOCALS
		inc	bp
		push	bp
		mov	bp, sp
		mov	NAME_SUM, dx
		mov	its_kind, al
		mov	word ptr its_parameters, bx
		mov	word ptr its_parameters+2, cx
		mov	its_name, si
		mov	word ptr its_body, di
		mov	word ptr its_body+2, es
		call	find_record
		mov	word ptr its_record, bx
		mov	word ptr its_record+2, es
		xor	ax, ax
		cmp	LANGUAGE, LANG_ANSI
		jne	store_measured
		cmp	its_kind, 0
		je	store_measured
		cmp	its_kind, MACRO_PLAIN
		je	store_measured
		les	bx, its_parameters
		call	parameters_size
store_measured:	mov	its_names_size, ax
		les	bx, its_record
		mov	ax, word ptr es:[bx].nm_macro+2
		inc	ax
		jne	store_compare
store_new:	mov	ax, BODY_LENGTH
ifdef BCC
		add	ax, 3
else
		add	ax, 2
endif
		add	ax, its_names_size
		les	di, KEEP_NEXT
		add	ax, di
		jb	store_new_chunk
		cmp	ax, KEEP_END
		ja	store_new_chunk
		mov	word ptr KEEP_NEXT, ax
ifdef BCC
		mov	al, KEEP_MACRO
		stosb
endif
		mov	cx, BODY_LENGTH
		push	ds
		push	di
		lds	si, its_record
		mov	word ptr [si].nm_macro, di
		mov	word ptr [si].nm_macro+2, es
		mov	al, its_kind
		stosb
		lds	si, its_body
		inc	cx
		shr	cx, 1
		rep	movsw
		adc	cx, cx				; the odd byte
		rep	movsb
		cmp	its_names_size, 0
		je	store_copied
		lds	bx, its_parameters
		call	copy_parameters
store_copied:	pop	di
		pop	ds
store_done:	pop	bp
		dec	bp
		add	sp, STORE_LOCALS
		ret
store_new_chunk:
		sub	ax, word ptr KEEP_NEXT
		push	ax
		call	far ptr NEW_KEEP_CHUNK
		jmp	store_new
store_compare:	mov	cx, BODY_LENGTH
		push	ds
		lds	si, es:[bx].nm_macro
		mov	al, [si]
		inc	si
		cmp	al, its_kind
		jne	store_different
		les	di, its_body
		inc	cx
		repe	cmpsb
		jne	store_different
		cmp	its_names_size, 0
		je	store_same
		les	bx, its_parameters
		call	compare_parameters
		jne	store_different
store_same:	pop	ds
		les	di, its_record
		jmp	store_done
store_different:
		pop	ds
		push	ds
		push	its_name
		mov	ax, MSG_REDEFINED
		push	ax
		call	far ptr _REPORT_WARNING
		add	sp, 6
		jmp	store_new
store_macro	endp

; which macro of the compiler is the name ES:SI with CX characters? Out: AX its number for EXPAND_PREDEFINED, or 0, and ZF.
predefined_number	proc	near
		cmp	word ptr es:[si], '__'
		jne	predefined_none
predefined_after_underscores:
		cmp	cx, 8
		je	predefined_four_letters
		cmp	cx, 11
		je	predefined_cplusplus
predefined_none:
		xor	ax, ax
		ret
predefined_cplusplus:
		push	si
		lea	di, [si+2]
		mov	si, offset DGROUP:cplusplus_word
		mov	cx, 4
		repe	cmpsw
		pop	si
		jne	predefined_none
		xor	ax, ax
		cmp	CPLUSPLUS, 0
		je	predefined_done
		mov	ax, 5
		inc	ax
predefined_done:
		ret
predefined_four_letters:
		cmp	word ptr es:[si+6], '__'
		jne	predefined_none
		mov	ax, es:[si+2]
		cmp	al, 'D'
		jb	predefined_none
		cmp	al, 'T'
		ja	predefined_none
		push	bx
		push	dx
		mov	dx, es:[si+4]
		mov	bx, offset DGROUP:predefined_names
		mov	cx, PREDEFINED
predefined_find:
		cmp	ax, [bx]
		je	predefined_compare
predefined_find_next:
		add	bx, 4
		loop	predefined_find
predefined_not_found:
		xor	ax, ax
		pop	bx				; bug: BX and DX are exchanged
		pop	dx
		ret
predefined_compare:
		cmp	dx, [bx+2]
		jne	predefined_find_next
		mov	ax, PREDEFINED
		sub	ax, cx
		jne	predefined_found
		cmp	LANGUAGE, LANG_ANSI		; __STDC__ only in ANSI mode
		jne	predefined_not_found
predefined_found:
		inc	ax
		pop	bx				; bug: the same
		pop	dx
		ret
predefined_number	endp
