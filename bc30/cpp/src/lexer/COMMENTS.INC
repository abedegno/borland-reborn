; COMMENTS.INC, a part of SCANNER.ASM: comments of both kinds

ifndef BCC
; the character AL goes to the output. ES is DGROUP; all registers are kept.
echo_char	proc	near
		push	ax
		push	bx
		push	cx
		push	dx
		push	ds
		push	es
		pop	ds
		xor	ah, ah
		push	ax
		call	far ptr OUTPUT_CHAR
		push	ds
		pop	es
		pop	ds
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		ret
echo_char	endp
endif

; goes over a comment, from after its first star. In and out: the registers of the reading. The option -C makes comments nest;
; -Sc of CPP.EXE keeps them in the output.
comment_eof:	pop	cx
		mov	ax, MSG_EOF_IN_COMMENT
		call	report_with_cx
		pop	bx
		ret
comment_refill:	push	bx
		call	refill
		pop	bx
		jmp	short comment_echo
pass_comment	proc	near
		push	bx
		push	es:CURRENT_LINE
		mov	bx, 1
ifndef BCC
		cmp	es:OPTION_S_C, 0
		je	comment_next
		mov	al, '/'
		call	echo_char
		mov	al, '*'
		call	echo_char
endif
comment_next:	next_char	comment_refill
comment_echo:
ifndef BCC
		cmp	es:OPTION_S_C, 0
		je	comment_char
		cmp	al, CR
		je	comment_char
		cmp	al, LF
		je	comment_char
		call	echo_char
endif
comment_char:	cmp	al, '/'
		ja	comment_next
		je	comment_slash
		cmp	al, ' '
		je	comment_next
		cmp	al, CHAR_EOF
		je	comment_eof
		cmp	al, CR
		je	comment_line_end
		cmp	al, LF
		je	comment_line_end
		cmp	al, '*'
		jne	comment_next
		next_char	comment_star_refill
comment_star:
ifndef BCC
		cmp	es:OPTION_S_C, 0
		je	comment_after_star
		call	echo_char
endif
comment_after_star:
		cmp	al, '/'
		jne	comment_echo
		dec	bx
		jne	comment_next
		pop	ax				; the line where it began
		pop	bx
		ret
comment_line_end:
		call	end_line
		jmp	comment_next
comment_star_refill:
		push	bx
		call	refill
		pop	bx
		jmp	comment_star
comment_slash_refill:
		push	bx
		call	refill
		pop	bx
		jmp	short comment_slash_next
comment_slash:	cmp	es:NESTED_COMMENTS, 0
		je	comment_next
		next_char	comment_slash_refill
comment_slash_next:
ifndef BCC
		cmp	es:OPTION_S_C, 0
		je	comment_after_slash
		call	echo_char
endif
comment_after_slash:
		cmp	al, '*'
		jne	comment_echo
		inc	bx
		jmp	comment_next
pass_comment	endp

; goes over a // comment; SI is at its CR, LF or CHAR_EOF then. With CHAR_EOF there is a message, that a comment is not closed.
; A // comment in the last line of a file does not get there, also without a line end (run).
line_comment_refill:
		call	refill
		jmp	short line_comment_char
line_comment_eof:
		pop	cx
		mov	ax, MSG_EOF_IN_COMMENT
		call	report_with_cx
		ret
pass_line_comment	proc	near
		push	es:CURRENT_LINE
line_comment_next:
		next_char	line_comment_refill
line_comment_char:
		cmp	al, CHAR_EOF
		je	line_comment_eof
		cmp	al, CR
		je	line_comment_end
		cmp	al, LF
		jne	line_comment_next
line_comment_end:
		dec	si
		inc	sp
		inc	sp
		ret
pass_line_comment	endp

; the two for C. The compiler calls them for assembler statements; CPP.EXE does not.
SKIP_COMMENT	proc	far
		push	bp
		mov	bp, sp
		reload_input
		call	pass_comment
		leave_reading
		pop	bp
		ret
SKIP_COMMENT	endp

SKIP_LINE_COMMENT	proc	far
		push	bp
		mov	bp, sp
		reload_input
		call	pass_line_comment
		leave_reading
		pop	bp
		ret
SKIP_LINE_COMMENT	endp
