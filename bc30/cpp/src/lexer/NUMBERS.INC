; NUMBERS.INC, a part of SCANNER.ASM: numbers

; where read_number goes on after a letter from A to L
number_letters	label	word
		dw	number_a_to_d			; A
		dw	number_a_to_d			; B
		dw	number_a_to_d			; C
		dw	number_a_to_d			; D
		dw	number_e			; E
		dw	number_f			; F
		dw	number_end			; G
		dw	number_end			; H
		dw	number_end			; I
		dw	number_end			; J
		dw	number_end			; K
		dw	number_l			; L

; copies a number to TEXT_POINTER. In: AL its first character. Out: AX its base, or 0 for a real number, TOKEN.tok_type, and BX
; the table of classes again. While it reads: CX the base, 0 after a point or exponent, BL a point was there, BH an exponent was there.
number_x_refill:
		push	bx
		push	di
		call	refill
		pop	di
		pop	bx
		jmp	short number_x
number_hex_refill:
		push	bx
		push	di
		call	refill
		pop	di
		pop	bx
ifdef BCC
		jmp	short number_hex_check
number_hex_wrong:
		push	ax
		mov	ax, MSG_BAD_NUMBER
		call	report_with_cx
		pop	ax
endif
		jmp	short number_hex_digit
read_number	proc	near
		mov	di, es:TEXT_POINTER
		xor	ah, ah
		mov	cx, 10
		cmp	al, '0'
		jne	number_begin
		cmp	di, offset DGROUP:TEXT_LAST
		jae	number_after_0
		stosb
number_after_0:	next_char	number_x_refill
number_x:	cmp	al, 'x'
		je	number_hex
		mov	cx, 8
		cmp	al, 'X'
		jne	number_begin
number_hex:	mov	es:KEEP_NEXT_NAME, 0
		cmp	di, offset DGROUP:TEXT_LAST
		jae	number_hex_first
		stosb
number_hex_first:
		next_char	number_hex_refill
ifdef BCC
number_hex_check:				; 0x without a digit is an error
		mov	bx, es:CLASS_TABLE
		cmp	bx, offset DGROUP:CHAR_CLASSES
		jne	number_hex_digit
		add	bx, ax
		mov	bl, ss:[bx]
		cmp	bl, C_DIGIT
		je	number_hex_digit
		cmp	bl, C_LETTER
		jne	number_hex_wrong
		mov	bl, al
		and	bl, not ('a'-'A')
		cmp	bl, 'A'
		jb	number_hex_wrong
		cmp	bl, 'F'
		ja	number_hex_wrong
endif
number_hex_digit:
		mov	cx, 16
number_begin:	xor	bx, bx
number_char:	cmp	al, '0'
		jb	number_not_digit
		cmp	al, '7'
		ja	number_above_7
number_put:	cmp	di, offset DGROUP:TEXT_LAST
		jae	number_next
		stosb
number_next:	next_char	number_refill
		jmp	number_char
number_refill:	push	bx
		push	cx
		push	di
		call	refill
		pop	di
		pop	cx
		pop	bx
		jmp	number_char
number_point:	and	bx, bx
		jne	number_point_wrong
		cmp	cx, 16
		je	number_point_misplaced
		inc	bl
number_real:	mov	cx, 0
		jmp	number_put
number_not_digit:
		cmp	al, '.'
		je	number_point
number_end:	mov	ax, 0
		mov	es:TOKEN.tok_type, TK_DOUBLE
		or	bl, bh
		jne	number_unread
		mov	ax, cx
		mov	es:TOKEN.tok_type, TK_INT
number_unread:	dec	si
number_done:	mov	es:TEXT_POINTER, di
		mov	byte ptr es:[di], 0
		mov	bx, es:CLASS_TABLE
		ret
number_above_7:	cmp	al, '9'
		ja	number_maybe_letter
		cmp	cx, 8
		jne	number_put
		cmp	es:CLASS_TABLE, offset DGROUP:CHAR_CLASSES
		jne	number_put
ifdef IDE
		mov	word ptr es:INPUT_POINTER, si
endif
		mov	ax, MSG_BAD_OCTAL_DIGIT
		call	report_with_cx
		jmp	number_next
number_maybe_letter:
		and	al, not ('a'-'A')
		sub	al, 'A'
		cmp	al, 'U'-'A'
		je	number_u
		cmp	al, 'L'-'A'
		ja	number_end
		shl	al, 1
		xchg	bx, ax
		push	cs:number_letters[bx]		; the ret goes there
		xchg	bx, ax
		mov	al, [si-1]
		ret
number_point_wrong:
		cmp	es:CLASS_TABLE, offset DGROUP:CHAR_CLASSES
		jne	number_real
		and	bl, bl
		je	number_point_after_e
		mov	ax, MSG_TOO_MANY_POINTS
		call	report_with_cx
number_point_after_e:
		and	bh, bh
		je	number_point_done
number_point_misplaced:
		mov	ax, MSG_MISPLACED_POINT
		call	report_with_cx
number_point_done:
		jmp	number_real
number_real_end:
		mov	es:TOKEN.tok_type, TK_DOUBLE
		mov	ax, 0
		jmp	number_unread
number_u_refill:
		push	di
		push	cx
		call	refill
		pop	cx
		pop	di
		jmp	short number_u_next
number_u:	or	bx, bx
		jne	number_real_end
		mov	es:KEEP_NEXT_NAME, 0
		cmp	di, offset DGROUP:TEXT_LAST
		jae	number_unsigned
		mov	al, [si-1]
		stosb
number_unsigned:
		mov	es:TOKEN.tok_type, TK_UINT
		next_char	number_u_refill
number_u_next:	cmp	al, 'l'
		je	number_ul
		cmp	al, 'L'
		je	number_ul
		mov	ax, cx
		jmp	number_unread
number_ul:	cmp	di, offset DGROUP:TEXT_LAST
		jae	number_ul_end
		stosb
number_ul_end:	mov	es:TOKEN.tok_type, TK_ULONG
		mov	ax, cx
		jmp	number_done
number_not_hex:	jmp	number_end
number_a_to_d:	cmp	cx, 16
		jne	number_not_hex
		mov	es:KEEP_NEXT_NAME, 0
number_put_letter:
		jmp	number_put
exponent_refill:
		push	di
		push	cx
		call	refill
		pop	cx
		pop	di
		jmp	short exponent_next
number_e:	mov	es:KEEP_NEXT_NAME, 0
		cmp	cx, 16
		je	number_put_letter
		cmp	es:CLASS_TABLE, offset DGROUP:CHAR_CLASSES
		jne	exponent_begin
		and	bh, bh
		jne	exponent_twice
exponent_begin:	inc	bh
		mov	cx, 0
		cmp	di, offset DGROUP:TEXT_LAST
		jae	exponent_read
		stosb
exponent_read:	next_char	exponent_refill
exponent_next:	cmp	al, '-'
		je	exponent_sign
		cmp	al, '+'
		je	exponent_sign
exponent_first:	xor	ah, ah
		mov	bx, ax
		cmp	ss:CHAR_CLASSES[bx], C_DIGIT
		jne	exponent_missing
		cmp	di, offset DGROUP:TEXT_LAST
		jae	exponent_put
		stosb
exponent_put:	jmp	number_next
exponent_twice:	mov	ax, MSG_TOO_MANY_EXPONENTS
		call	report_with_cx
		jmp	exponent_begin
exponent_sign:	cmp	di, offset DGROUP:TEXT_LAST
		jae	exponent_after_sign
		stosb
exponent_after_sign:
		next_char	exponent_sign_refill
		jmp	exponent_first
exponent_sign_refill:
		push	di
		push	cx
		call	refill
		pop	cx
		pop	di
		jmp	exponent_first
exponent_missing:
		cmp	es:CLASS_TABLE, offset DGROUP:CHAR_CLASSES
		je	exponent_error
exponent_end:	mov	es:TOKEN.tok_type, TK_DOUBLE
		mov	ax, 0
		jmp	number_unread
exponent_error:	mov	ax, MSG_BAD_NUMBER
		call	report_with_cx
		dec	si
		jmp	exponent_end
number_f:	cmp	es:CLASS_TABLE, offset DGROUP:CHAR_CLASSES
		jne	number_f_put
		cmp	cx, 16
		je	number_f_put
		or	bx, bx
		je	number_f_wrong
number_f_put:	mov	es:KEEP_NEXT_NAME, 0
		cmp	di, offset DGROUP:TEXT_LAST
		jae	number_f_kind
		stosb
number_f_kind:	cmp	cx, 16
		jne	number_float
		jmp	number_next
number_float:	mov	es:TOKEN.tok_type, TK_FLOAT
		mov	ax, 0
		jmp	number_done
number_l_refill:
		push	di
		push	cx
		call	refill
		pop	cx
		pop	di
		jmp	short number_l_next
number_l:	mov	es:KEEP_NEXT_NAME, 0
		cmp	di, offset DGROUP:TEXT_LAST
		jae	number_l_kind
		stosb
number_l_kind:	or	bx, bx
		jne	number_long_double
		mov	es:TOKEN.tok_type, TK_LONG
		next_char	number_l_refill
number_l_next:	cmp	al, 'u'
		je	number_lu
		cmp	al, 'U'
		je	number_lu
		dec	si
number_long_end:
		mov	ax, cx
		jmp	number_done
number_long_double:
		mov	es:TOKEN.tok_type, TK_LDOUBLE
		mov	ax, 0
		jmp	number_done
number_lu:	mov	es:TOKEN.tok_type, TK_ULONG
		cmp	di, offset DGROUP:TEXT_LAST
		jae	number_long_end
		stosb
		jmp	number_long_end
number_f_wrong:	mov	ax, MSG_BAD_NUMBER
		call	report_with_cx
		jmp	number_f_put
read_number	endp

; the value of the number that read_number has copied goes to TOKEN. In: AX from read_number. Out: AX the token.
compute_number	proc	near
		leave_reading
		push	ax
		call	far ptr CONVERT_NUMBER
		ret
compute_number	endp
