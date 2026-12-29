; NUMBERS.ASM: numbers: the text of a number in any radix, or a quoted string, as a value of up to
; ten bytes (NUMBER_VALUE_ and PARSE_ routines), real numbers and their three formats (PARSE_REAL,
; REAL_TO_DOUBLE, REAL_TO_FLOAT), and multiplying and dividing of 32 bits with a check for overflow
; (SIGNED_MUL, DIVIDE_CHECKED).
	.286
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
CODE0	segment byte public 'CODE'
CODE0	ends
DATA	segment byte public 'DATA'
DATA	ends
BSS	segment byte public 'BSS'
BSS	ends
DGROUP	group	DATA,BSS
; what this module gives the others
	public	HOOK_DIVIDE, UNHOOK_DIVIDE, NUMBER_VALUE_TBYTE, NUMBER_VALUE_QWORD, NUMBER_VALUE_PWORD
	public	NUMBER_VALUE_DWORD, NUMBER_VALUE_BUFFER, NUMBER_VALUE, APPEND_STRING, SIGNED_DIV, SIGNED_MOD
	public	SIGNED_MUL, MUL_CHECKED, MUL_32_RESULT, PUT_HEX_WORD, COPY_SYMBOL_NAME, COPY_STRING_NO_END
; routines of the other modules
	extrn	ERROR_REPORT:near, SYMBOL_NAME:near
	extrn	DATA_START:byte
; the variables and tables of DATA.ASM this module uses
	extrn	DIVIDE_OVERFLOW_FLAG:abs, ERRORS_HELD_OFF:abs, FLOAT_POWERS:abs, MODE_FLAGS:abs
	extrn	NUMBER_BUFFER:abs, NUMBER_COPY:abs, NUMBER_NEGATIVE:abs, OLD_DIVIDE_VECTOR:abs
	extrn	RADIX_AND_STACK_FLAGS:abs, REAL_POS_POWERS:abs, STRING_VALUE:abs, TRIAL_PARSE_ACTIVE:abs
	extrn	TRIAL_PARSE_SP:abs
CODE0	segment byte public 'CODE'
	assume	cs:CODE0
; HOOK_DIVIDE, UNHOOK_DIVIDE: take over the divide-overflow interrupt (0) while assembling,
; and give it back.
HOOK_DIVIDE:	mov	ax, FN_GET_VECTOR*256
	int	21h
	mov	word ptr ds:[OLD_DIVIDE_VECTOR], bx
	mov	word ptr ds:[OLD_DIVIDE_VECTOR+2], es
	push	ds
	push	cs
	pop	ds
	mov	dx, offset DIVIDE_OVERFLOW
	mov	ax, FN_SET_VECTOR*256
	int	21h
	pop	ds
	ret
UNHOOK_DIVIDE:	push	ds
	mov	dx, word ptr ds:[OLD_DIVIDE_VECTOR]
	mov	ds, word ptr ds:[OLD_DIVIDE_VECTOR+2]
	mov	ax, FN_SET_VECTOR*256
	int	21h
	pop	ds
	ret
; NUMBER_VALUE_TBYTE, NUMBER_VALUE_QWORD, NUMBER_VALUE_PWORD: the number (or quoted characters) at
; ES:DI, CX long, as a 5-, 4- or 3-word value at NUMBER_BUFFER (DT, DQ, DF), AH its sign
; (NUMBER_NEGATIVE), BX = NUMBER_BUFFER: by its suffix B, Q or O, D, H, or for DT and DQ R (a hex
; real of exactly 20 or 16 digits, one more with a leading 0: CHECK_HEX_LENGTH_LONG); without a
; suffix a real when it has a "." (DT, DQ), else decimal whatever the radix (for DT a packed
; decimal, PARSE_PACKED_DECIMAL).
NUMBER_VALUE_TBYTE:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah
	mov	dx, 5
	mov	al, byte ptr es:[di]
	cmp	al, '0'
	jb	@@1
	cmp	al, '9'+1
	jb	@@2
@@1:	call	QUOTED_VALUE_LONG
	jmp	short @@10
@@2:	add	di, cx
	mov	al, byte ptr es:[di-1]
	sub	di, cx
	dec	cx
	cmp	al, 'B'
	jne	@@3
	call	PARSE_BINARY_LONG
	jmp	short @@10
@@3:	cmp	al, 'Q'
	je	@@4
	cmp	al, 'O'
	jne	@@5
@@4:	call	PARSE_OCTAL_LONG
	jmp	short @@10
@@5:	cmp	al, 'D'
	jne	@@6
	call	PARSE_DECIMAL_LONG
	jmp	short @@10
@@6:	cmp	al, 'H'
	jne	@@7
	call	PARSE_HEX_LONG
	jmp	short @@10
@@7:	cmp	al, 'R'
	jne	@@8
	mov	bl, 14h
	call	CHECK_HEX_LENGTH_LONG
	jmp	short @@10
@@8:	inc	cx
	call	FIND_DOT
	jne	@@9
	call	PARSE_REAL
	jmp	short @@10
@@9:	call	PARSE_PACKED_DECIMAL
@@10:	mov	bx, NUMBER_BUFFER
	ret
NUMBER_VALUE_QWORD:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah
	mov	dx, 4
	mov	al, byte ptr es:[di]
	cmp	al, '0'
	jb	@@1
	cmp	al, '9'+1
	jb	@@2
@@1:	call	QUOTED_VALUE_LONG
	jmp	short @@10
@@2:	add	di, cx
	mov	al, byte ptr es:[di-1]
	sub	di, cx
	dec	cx
	cmp	al, 'B'
	jne	@@3
	call	PARSE_BINARY_LONG
	jmp	short @@10
@@3:	cmp	al, 'Q'
	je	@@4
	cmp	al, 'O'
	jne	@@5
@@4:	call	PARSE_OCTAL_LONG
	jmp	short @@10
@@5:	cmp	al, 'D'
	jne	@@7
@@6:	call	PARSE_DECIMAL_LONG
	jmp	short @@10
@@7:	cmp	al, 'H'
	jne	@@8
	call	PARSE_HEX_LONG
	jmp	short @@10
@@8:	cmp	al, 'R'
	jne	@@9
	mov	bl, 10h
	call	CHECK_HEX_LENGTH_LONG
	jmp	short @@10
@@9:	inc	cx
	call	FIND_DOT
	jne	@@6
	call	REAL_TO_DOUBLE
@@10:	mov	bx, NUMBER_BUFFER
	ret
; NUMBER_VALUE_PWORD: the number (or quoted characters) at ES:DI, CX long, as a 3-word value at
; NUMBER_BUFFER by its suffix (B, Q or O, D, H; otherwise decimal); AH its sign; BX = NUMBER_BUFFER.
NUMBER_VALUE_PWORD:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah
	mov	dx, 3
	mov	al, byte ptr es:[di]
	cmp	al, '0'
	jb	@@1
	cmp	al, '9'+1
	jb	@@2
@@1:	call	QUOTED_VALUE_LONG
	jmp	short @@9
@@2:	add	di, cx
	mov	al, byte ptr es:[di-1]
	sub	di, cx
	dec	cx
	cmp	al, 'B'
	jne	@@3
	call	PARSE_BINARY_LONG
	jmp	short @@9
@@3:	cmp	al, 'Q'
	je	@@4
	cmp	al, 'O'
	jne	@@5
@@4:	call	PARSE_OCTAL_LONG
	jmp	short @@9
@@5:	cmp	al, 'D'
	jne	@@7
@@6:	call	PARSE_DECIMAL_LONG
	jmp	short @@9
@@7:	cmp	al, 'H'
	jne	@@8
	call	PARSE_HEX_LONG
	jmp	short @@9
@@8:	inc	cx
	jmp	@@6
@@9:	mov	bx, NUMBER_BUFFER
	ret
; NUMBER_VALUE_DWORD: the same as a two-word value (DD).
NUMBER_VALUE_DWORD:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah
	mov	al, byte ptr es:[di]
	cmp	al, '0'
	jb	@@1
	cmp	al, '9'+1
	jb	@@2
@@1:	call	QUOTED_VALUE
	jmp	short @@10
@@2:	add	di, cx
	mov	al, byte ptr es:[di-1]
	sub	di, cx
	dec	cx
	cmp	al, 'B'
	jne	@@3
	call	PARSE_BINARY
	jmp	short @@10
@@3:	cmp	al, 'Q'
	je	@@4
	cmp	al, 'O'
	jne	@@5
@@4:	call	PARSE_OCTAL
	jmp	short @@10
@@5:	cmp	al, 'D'
	jne	@@7
@@6:	call	PARSE_DECIMAL
	jmp	short @@10
@@7:	cmp	al, 'H'
	jne	@@8
	call	PARSE_HEX
	jmp	short @@10
@@8:	cmp	al, 'R'
	jne	@@9
	call	CHECK_HEX_LENGTH
	jmp	short @@10
@@9:	inc	cx
	call	FIND_DOT
	jne	@@6
	call	REAL_TO_FLOAT
@@10:	mov	bx, NUMBER_BUFFER
	ret
; NUMBER_VALUE_BUFFER: the number at ES:DI parsed into the buffer at NUMBER_BUFFER; BX its address.
NUMBER_VALUE_BUFFER:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah
	mov	al, byte ptr es:[di]
	cmp	al, '0'
	jb	@@1
	cmp	al, '9'+1
	jb	@@2
@@1:	call	QUOTED_VALUE
	jmp	short @@3
@@2:	call	PARSE_RADIX_SUFFIX
@@3:	mov	bx, NUMBER_BUFFER
	ret
; NUMBER_VALUE: the number (or quoted characters) at ES:DI, CX long, as DB bytes at NUMBER_BUFFER
; (BX = NUMBER_BUFFER), AH its sign: a number (PARSE_RADIX_SUFFIX, by its suffix or the radix) must
; fit a byte, else "Value out of range", CX = 1; quoted characters give CX = their count (one is
; range checked like a number).
NUMBER_VALUE:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah
	mov	al, byte ptr es:[di]
	cmp	al, '0'
	jb	@@1
	cmp	al, '9'+1
	jb	@@2
@@1:	call	QUOTED_STRING_VALUE
	cmp	cx, 1
	je	@@3
	jmp	short @@5
@@2:	call	PARSE_RADIX_SUFFIX
	mov	cx, 1
@@3:	mov	al, byte ptr ds:[NUMBER_BUFFER+4]
	cbw
	cmp	ax, word ptr ds:[NUMBER_BUFFER+2]
	jne	@@4
	cmp	al, byte ptr ds:[NUMBER_BUFFER+1]
	je	@@5
@@4:	push	cx
	call	NUMBER_RANGE_ERROR_LONG
	pop	cx
@@5:	mov	bx, NUMBER_BUFFER
	ret
; APPEND_STRING: add the CX characters at ES:DI to the string being built at STRING_VALUE (BX long
; so far); past 256 it is "String too long".
APPEND_STRING:	mov	ax, bx
	add	bx, STRING_VALUE
	add	ax, cx
	cmp	ax, 100h
	jb	@@1
	push	bx
	mov	cx, E_STRING_TOO_LONG
	call	ERROR_REPORT
	pop	bx
	jmp	short @@3
@@1:	jcxz	@@3
@@2:	mov	al, byte ptr es:[di]
	mov	byte ptr [bx], al
	inc	bx
	inc	di
	loop	@@2
@@3:	mov	cx, bx
	mov	bx, STRING_VALUE
	sub	cx, bx
	ret
; SIGNED_DIV: DX:AX divided by DI:CX, signs BH and BL taken off and the quotient negated when they
; differ;
; BX = NUMBER_BUFFER holding it.
SIGNED_DIV:	and	bh, bh
	je	@@1
	not	ax
	not	dx
	add	ax, 1
	adc	dx, 0
	and	bl, bl
	je	@@2
	not	cx
	not	di
	add	cx, 1
	adc	di, 0
	jmp	short @@3
@@1:	and	bl, bl
	je	@@3
	not	cx
	not	di
	add	cx, 1
	adc	di, 0
@@2:	call	@@3
	push	bx
	call	NEGATE_NUMBER
	pop	bx
	ret
@@3:	call	DIVIDE_CHECKED
	mov	word ptr ds:[NUMBER_BUFFER], ax
	xor	dx, dx
	mov	word ptr ds:[NUMBER_BUFFER+2], dx
	mov	byte ptr ds:[NUMBER_BUFFER+4], dl
	mov	bx, NUMBER_BUFFER
	ret
; SIGNED_MOD: DX:AX modulo DI:CX, signs BH and BL taken off and the remainder negated when they
; differ;
; BX = NUMBER_BUFFER holding it.
SIGNED_MOD:	and	bh, bh
	je	@@1
	not	ax
	not	dx
	add	ax, 1
	adc	dx, 0
	and	bl, bl
	je	@@2
	not	cx
	not	di
	add	cx, 1
	adc	di, 0
	jmp	short @@3
@@1:	and	bl, bl
	je	@@3
	not	cx
	not	di
	add	cx, 1
	adc	di, 0
@@2:	call	@@3
	push	bx
	call	NEGATE_NUMBER
	pop	bx
	ret
@@3:	call	DIVIDE_CHECKED
	mov	ax, dx
	mov	word ptr ds:[NUMBER_BUFFER], ax
	xor	dx, dx
	mov	word ptr ds:[NUMBER_BUFFER+2], dx
	mov	byte ptr ds:[NUMBER_BUFFER+4], dl
	mov	bx, NUMBER_BUFFER
	ret
; SIGNED_MUL, SIGNED_DIV, SIGNED_MOD: DX:AX by DI:CX, the signs (BH, BL) taken off first and put
; back after; a 32-bit product's overflow is reported.
SIGNED_MUL:	and	bh, bh
	je	@@1
	not	ax
	not	dx
	add	ax, 1
	adc	dx, 0
	and	bl, bl
	je	@@2
	not	cx
	not	di
	add	cx, 1
	adc	di, 0
	jmp	short MUL_CHECKED
@@1:	and	bl, bl
	je	MUL_CHECKED
	not	cx
	not	di
	add	cx, 1
	adc	di, 0
@@2:	call	MUL_CHECKED
	push	bx
	call	NEGATE_NUMBER
	pop	bx
	ret
; MUL_CHECKED: DX:AX times DI:CX into the number at NUMBER_BUFFER (MUL_32), BX = NUMBER_BUFFER;
; "Value out of range" (NUMBER_RANGE_ERROR_LONG) past 32 bits.
MUL_CHECKED:	push	si
	mov	si, cx
	mov	bx, ax
	mov	cx, dx
	call	MUL_32
	jae	@@1
	call	NUMBER_RANGE_ERROR_LONG
@@1:	mov	bx, NUMBER_BUFFER
	pop	si
	ret
; MUL_32_RESULT: MUL_32, then CX:BX = the product; when it does not fit 32 bits, CX:BX = 0 and carry
; set.
MUL_32_RESULT:	call	MUL_32
	jb	@@1
	mov	bx, word ptr ds:[NUMBER_BUFFER]
	mov	cx, word ptr ds:[NUMBER_BUFFER+2]
	ret
@@1:	xor	bx, bx
	xor	cx, cx
	stc
	ret
; PUT_HEX_WORD: AX in four hex digits at ES:DI.
PUT_HEX_WORD:	push	ax
	mov	al, ah
	call	@@1
	pop	ax
@@1:	mov	ah, al
	mov	cl, 4
	shr	al, cl
	call	@@2
	mov	al, ah
	and	al, 0Fh
@@2:	cmp	al, 0Ah
	jae	@@3
	add	al, '0'
	stosb
	ret
@@3:	add	al, 'A'-10
	stosb
	ret
; COPY_SYMBOL_NAME: copy the name of the symbol AX to ES:DI.
COPY_SYMBOL_NAME:	push	es
	push	di
	mov	es, ax
	call	SYMBOL_NAME
	push	es
	pop	ds
	mov	si, di
	pop	di
	pop	es
	rep movsb
	push	ss
	pop	ds
	ret
; COPY_STRING_NO_END: copy the zero-ended string at SI to DI, without the zero.
COPY_STRING_NO_END:	lodsb
	and	al, al
	je	@@1
	stosb
	jmp	COPY_STRING_NO_END
@@1:	ret
; MUL_32, MUL_32_RESULT: CX:BX times DI:SI into NUMBER_BUFFER (carry when it does not fit 32 bits).
MUL_32:	mov	ax, bx
	mul	si
	mov	word ptr ds:[NUMBER_BUFFER], ax
	mov	word ptr ds:[NUMBER_BUFFER+2], dx
	mov	byte ptr ds:[NUMBER_BUFFER+4], 0
	jcxz	@@2
	and	di, di
	je	@@3
@@1:	stc
	ret
@@2:	mov	ax, bx
	mul	di
	add	word ptr ds:[NUMBER_BUFFER+2], ax
	adc	dx, 0
	and	dx, dx
	jne	@@1
	ret
@@3:	mov	ax, cx
	mul	si
	add	word ptr ds:[NUMBER_BUFFER+2], ax
	adc	dx, 0
	and	dx, dx
	jne	@@1
	ret
; PARSE_RADIX_SUFFIX: a number by its last character: B binary, Q or O octal, D decimal, H hex;
; otherwise the current radix.
PARSE_RADIX_SUFFIX:	add	di, cx
	mov	al, byte ptr es:[di-1]
	sub	di, cx
	dec	cx
	cmp	al, 'B'
	jne	@@2
@@1:	call	PARSE_BINARY
	jmp	short @@10
@@2:	cmp	al, 'Q'
	je	@@3
	cmp	al, 'O'
	jne	@@4
@@3:	call	PARSE_OCTAL
	jmp	short @@10
@@4:	cmp	al, 'D'
	jne	@@6
@@5:	call	PARSE_DECIMAL
	jmp	short @@10
@@6:	cmp	al, 'H'
	jne	@@8
@@7:	call	PARSE_HEX
	jmp	short @@10
@@8:	cmp	al, 'R'
	jne	@@9
	call	NUMBER_ILLEGAL_LONG
	jmp	short @@10
@@9:	inc	cx
	mov	al, byte ptr ds:[RADIX_AND_STACK_FLAGS]
	and	al, RSF_RADIX
	je	@@5
	inc	al
	cmp	al, 2
	je	@@1
	cmp	al, 8
	je	@@3
	cmp	al, 10h
	je	@@7
	jmp	@@5
@@10:	ret
; CHECK_HEX_LENGTH_LONG, CHECK_HEX_LENGTH: a hex real (R suffix) must have exactly BL digits (one
; more with a leading 0; CHECK_HEX_LENGTH: 8), else "Illegal number"; then parsed as hex
; (PARSE_HEX_LONG, PARSE_HEX).
CHECK_HEX_LENGTH_LONG:	mov	al, byte ptr es:[di]
	cmp	al, '0'
	jne	@@1
	inc	bl
@@1:	cmp	cl, bl
	jne	PARSE_HEX_LONG_TO_NUMBER_ILLEGAL
; PARSE_HEX_LONG: the CX hex digits at ES:DI into the DX-word number at NUMBER_BUFFER, negated for a
; minus; "Illegal number" for a bad digit, "Value out of range" on overflow.
PARSE_HEX_LONG:	mov	bx, NUMBER_BUFFER
	call	CLEAR_MULTIWORD
@@1:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	PARSE_HEX_LONG_TO_NUMBER_ILLEGAL
	cmp	al, 0Ah
	jb	@@2
	add	al, '0'
	sub	al, 'A'
	jb	PARSE_HEX_LONG_TO_NUMBER_ILLEGAL
	add	al, 0Ah
	cmp	al, 10h
	jae	PARSE_HEX_LONG_TO_NUMBER_ILLEGAL
@@2:	mov	bx, NUMBER_BUFFER
	call	SHL_MULTIWORD
	jb	@@3
	call	SHL_MULTIWORD
	jb	@@3
	call	SHL_MULTIWORD
	jb	@@3
	call	SHL_MULTIWORD
	jb	@@3
	add	byte ptr ds:[NUMBER_BUFFER], al
	inc	di
	loop	@@1
	jmp	NEGATE_MULTIWORD
@@3:	jmp	NUMBER_RANGE_ERROR
; PARSE_HEX_LONG_TO_NUMBER_ILLEGAL: go on at NUMBER_ILLEGAL: a jump island placed after
; PARSE_HEX_LONG.
PARSE_HEX_LONG_TO_NUMBER_ILLEGAL:	jmp	NUMBER_ILLEGAL
; PARSE_DECIMAL_LONG: the CX decimal digits at ES:DI into the DX-word number at NUMBER_BUFFER,
; negated for a minus;
; "Illegal number" for a bad digit, "Value out of range" on overflow.
PARSE_DECIMAL_LONG:	mov	bx, NUMBER_BUFFER
	call	CLEAR_MULTIWORD
@@1:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	PARSE_DECIMAL_LONG_TO_NUMBER_ILLEGAL
	cmp	al, 0Ah
	jae	PARSE_DECIMAL_LONG_TO_NUMBER_ILLEGAL
	push	ax
	mov	bx, NUMBER_BUFFER
	mov	ax, NUMBER_COPY
	call	COPY_MULTIWORD
	call	SHL_MULTIWORD
	jb	PARSE_DECIMAL_RANGE_POP
	call	SHL_MULTIWORD
	jb	PARSE_DECIMAL_RANGE_POP
	mov	ax, bx
	mov	bx, NUMBER_COPY
	call	ADD_MULTIWORD
	jb	PARSE_DECIMAL_RANGE_POP
	mov	bx, NUMBER_BUFFER
	call	SHL_MULTIWORD
	jb	PARSE_DECIMAL_RANGE_POP
	pop	ax
	mov	bx, NUMBER_BUFFER
	call	ADD_BYTE_MULTIWORD
	jb	PARSE_DECIMAL_LONG_TO_NUMBER_RANGE_ERROR
	inc	di
	loop	@@1
; PARSE_DECIMAL_LONG_TO_NEGATE_MULTIWORD: go on at NEGATE_MULTIWORD: a jump island placed after
; PARSE_DECIMAL_LONG.
PARSE_DECIMAL_LONG_TO_NEGATE_MULTIWORD:	jmp	NEGATE_MULTIWORD
; PARSE_DECIMAL_RANGE_POP: a word popped, then "Value out of range".
PARSE_DECIMAL_RANGE_POP:	pop	ax
; PARSE_DECIMAL_LONG_TO_NUMBER_RANGE_ERROR: go on at NUMBER_RANGE_ERROR: a jump island placed after
; PARSE_DECIMAL_LONG_TO_NEGATE_MULTIWORD.
PARSE_DECIMAL_LONG_TO_NUMBER_RANGE_ERROR:	jmp	NUMBER_RANGE_ERROR
; PARSE_DECIMAL_LONG_TO_NUMBER_ILLEGAL: go on at NUMBER_ILLEGAL: a jump island placed after
; PARSE_DECIMAL_LONG_TO_NEGATE_MULTIWORD.
PARSE_DECIMAL_LONG_TO_NUMBER_ILLEGAL:	jmp	NUMBER_ILLEGAL
; PARSE_PACKED_DECIMAL: the CX decimal digits at ES:DI as a packed decimal (one digit per four
; bits) in the DX-word number at NUMBER_BUFFER, for DT without a suffix; a minus sets the top bit
; (SIGN_TOP_BIT); "Illegal number" for a bad digit, "Value out of range" past its size.
PARSE_PACKED_DECIMAL:	mov	bx, NUMBER_BUFFER
	call	CLEAR_MULTIWORD
@@1:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	@@3
	cmp	al, 0Ah
	jae	@@3
	mov	bx, NUMBER_BUFFER
	call	SHL_MULTIWORD
	jb	@@2
	call	SHL_MULTIWORD
	jb	@@2
	call	SHL_MULTIWORD
	jb	@@2
	call	SHL_MULTIWORD
	jb	@@2
	add	byte ptr ds:[NUMBER_BUFFER], al
	inc	di
	loop	@@1
	jmp	SIGN_TOP_BIT
@@2:	jmp	NUMBER_RANGE_ERROR
@@3:	jmp	NUMBER_ILLEGAL
; PARSE_OCTAL_LONG: the CX octal digits at ES:DI into the DX-word number at NUMBER_BUFFER, negated
; for a minus;
; "Illegal number" for a bad digit, "Value out of range" on overflow.
PARSE_OCTAL_LONG:	mov	bx, NUMBER_BUFFER
	call	CLEAR_MULTIWORD
@@1:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	@@3
	cmp	al, 8
	jae	@@3
	mov	bx, NUMBER_BUFFER
	call	SHL_MULTIWORD
	jb	@@2
	call	SHL_MULTIWORD
	jb	@@2
	call	SHL_MULTIWORD
	jb	@@2
	add	byte ptr ds:[NUMBER_BUFFER], al
	inc	di
	loop	@@1
	jmp	NEGATE_MULTIWORD
@@2:	jmp	NUMBER_RANGE_ERROR
@@3:	jmp	NUMBER_ILLEGAL
; PARSE_BINARY_LONG, PARSE_OCTAL_LONG, PARSE_DECIMAL_LONG, PARSE_HEX_LONG: the CX binary, octal,
; decimal or hex digits at ES:DI into the DX-word number at NUMBER_BUFFER, negated for a minus
; (NEGATE_MULTIWORD), for DF, DQ and DT values; "Illegal number" for a bad digit, "Value out of
; range" on overflow.
PARSE_BINARY_LONG:	mov	bx, NUMBER_BUFFER
	call	CLEAR_MULTIWORD
@@1:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	@@3
	cmp	al, 2
	jae	@@3
	mov	bx, NUMBER_BUFFER
	call	SHL_MULTIWORD
	jb	@@2
	add	byte ptr ds:[NUMBER_BUFFER], al
	inc	di
	loop	@@1
	jmp	NEGATE_MULTIWORD
@@2:	jmp	NUMBER_RANGE_ERROR
@@3:	jmp	NUMBER_ILLEGAL
; REAL_TO_DOUBLE, REAL_TO_FLOAT: PARSE_REAL, then the 80-bit real at BX (NUMBER_BUFFER) rounded and
; packed there into an 8-byte IEEE double (REAL_TO_DOUBLE) or a 4-byte float (REAL_TO_FLOAT); "Value
; out of range" when its exponent does not fit.
REAL_TO_DOUBLE:	call	PARSE_REAL
	push	si
	mov	si, bx
	mov	cx, 4
	mov	ax, 200h
	call	REAL_ROUND
	pop	si
	mov	ax, word ptr [bx+1]
	mov	word ptr [bx], ax
	mov	ax, word ptr [bx+3]
	mov	word ptr [bx+2], ax
	mov	ax, word ptr [bx+5]
	mov	word ptr [bx+4], ax
	mov	al, byte ptr [bx+7]
	mov	byte ptr [bx+6], al
	mov	cx, 3
@@1:	shr	byte ptr [bx+6], 1
	rcr	word ptr [bx+4], 1
	rcr	word ptr [bx+2], 1
	rcr	word ptr [bx], 1
	loop	@@1
	and	word ptr [bx+6], 0Fh
	mov	ax, word ptr [bx+RW_EXP]
	and	ax, 7FFFh
	je	@@2
	sub	ax, 3FFFh
	add	ax, 3FFh
	test	ah, 0F8h
	je	@@2
	mov	dx, 8
	jmp	NUMBER_RANGE_ERROR
@@2:	shl	ax, 1
	shl	ax, 1
	shl	ax, 1
	shl	ax, 1
	or	word ptr [bx+6], ax
	mov	al, byte ptr [bx+RW_SIGN]
	and	al, 80h
	or	byte ptr [bx+7], al
	ret
; PARSE_REAL: a real number (digits, ".", "E" and exponent) into the 80-bit form at NUMBER_BUFFER.
PARSE_REAL:	mov	dx, 4
	mov	bx, NUMBER_BUFFER
	call	CLEAR_MULTIWORD
	mov	word ptr ds:[NUMBER_BUFFER+RW_EXP], 403Eh
	xor	dx, dx
@@1:	mov	al, byte ptr es:[di]
	cmp	al, 'E'
	je	@@8
	cmp	al, '.'
	jne	@@2
	mov	dl, 0FFh
	jmp	short @@4
@@2:	sub	al, '0'
	jb	@@7
	cmp	al, 0Ah
	jae	@@7
	and	dl, dl
	je	@@3
	dec	word ptr ds:[NUMBER_BUFFER+RW_EXP]
@@3:	and	dh, dh
	jne	@@6
	push	dx
	push	ax
	mov	bx, NUMBER_BUFFER
	mov	ax, NUMBER_COPY
	mov	dx, 4
	call	COPY_MULTIWORD
	mov	bx, NUMBER_COPY
	call	SHL_MULTIWORD
	jb	@@5
	call	SHL_MULTIWORD
	jb	@@5
	mov	ax, bx
	mov	bx, NUMBER_BUFFER
	call	ADD_MULTIWORD
	jb	@@5
	mov	bx, NUMBER_COPY
	call	SHL_MULTIWORD
	jb	@@5
	pop	ax
	push	ax
	call	ADD_BYTE_MULTIWORD
	jb	@@5
	mov	ax, NUMBER_BUFFER
	mov	bx, NUMBER_COPY
	call	COPY_MULTIWORD
	pop	ax
	pop	dx
@@4:	inc	di
	loop	@@1
	jmp	short @@13
@@5:	pop	ax
	pop	dx
	mov	dh, 0FFh
@@6:	inc	word ptr ds:[NUMBER_BUFFER+RW_EXP]
	jmp	@@4
@@7:	jmp	@@16
@@8:	inc	di
	dec	cx
	je	@@13
	mov	al, byte ptr es:[di]
	cmp	al, '-'
	mov	dl, 0FFh
	je	@@9
	xor	dl, dl
	cmp	al, '+'
	jne	@@10
@@9:	inc	di
	dec	cx
	je	@@13
@@10:	xor	bx, bx
@@11:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	@@16
	cmp	al, 0Ah
	jae	@@16
	mov	bp, bx
	shl	bx, 1
	jb	@@15
	shl	bx, 1
	jb	@@15
	add	bx, bp
	jb	@@15
	shl	bx, 1
	jb	@@15
	xor	ah, ah
	add	bx, ax
	jb	@@15
	inc	di
	loop	@@11
	and	dl, dl
	je	@@12
	neg	bx
@@12:	add	word ptr ds:[NUMBER_BUFFER+RW_EXP], bx
	test	byte ptr ds:[NUMBER_BUFFER+RW_SIGN], 80h
	jne	@@15
@@13:	mov	dx, word ptr ds:[NUMBER_BUFFER+RW_EXP]
	sub	dx, 403Eh
	push	dx
	mov	bx, NUMBER_BUFFER
	call	REAL_NORMALIZE
	pop	dx
	jb	@@15
	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0
	je	@@14
	or	byte ptr ds:[NUMBER_BUFFER+RW_SIGN], 80h
@@14:	push	si
	mov	bx, NUMBER_BUFFER
	call	REAL_SCALE_POWER10
	pop	si
	jb	@@15
	mov	bx, NUMBER_BUFFER
	ret
@@15:	mov	dx, 5
	jmp	NUMBER_RANGE_ERROR
@@16:	mov	dx, 5
	jmp	NUMBER_ILLEGAL
; QUOTED_VALUE_LONG: a quoted string's characters as a DX-word number at NUMBER_BUFFER. bug (seen by
; running): a minus sign only flips the top bit (SIGN_TOP_BIT) instead of negating the number: 'dq
; -"ab"' gives 8000000000006162h.
QUOTED_VALUE_LONG:	mov	bx, NUMBER_BUFFER
	call	CLEAR_MULTIWORD
	mov	ah, byte ptr es:[di]
	inc	di
	dec	cx
@@1:	jcxz	@@3
	mov	al, byte ptr es:[di]
	inc	di
	dec	cx
	cmp	al, ah
	jne	@@2
	jcxz	@@4
	inc	di
	dec	cx
@@2:	mov	bx, NUMBER_BUFFER
	call	SHL_BYTE_MULTIWORD
	and	al, al
	je	@@1
	jmp	NUMBER_RANGE_ERROR
@@3:	mov	cx, E_MISSING_END_QUOTE+ERRF_WARNING
	push	dx
	call	ERROR_REPORT
	pop	dx
@@4:	jmp	SIGN_TOP_BIT
; CHECK_HEX_LENGTH: a DD hex real (R suffix) must have 8 digits (9 with a leading 0), else "Illegal
; number"; then PARSE_HEX.
CHECK_HEX_LENGTH:	mov	bl, 8
	mov	al, byte ptr es:[di]
	cmp	al, '0'
	jne	@@1
	inc	bl
@@1:	cmp	cl, bl
; PARSE_HEX_LENGTH_FAIL: CHECK_HEX_LENGTH's failure: "Illegal number".
PARSE_HEX_LENGTH_FAIL:	jne	PARSE_HEX_TO_NUMBER_ILLEGAL
; PARSE_HEX: the CX hex digits at ES:DI as a 32-bit number in DX:BX (SET_NUMBER); "Illegal number"
; for a bad digit, "Value out of range" on overflow.
PARSE_HEX:	xor	dx, dx
	xor	bx, bx
@@1:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	PARSE_HEX_TO_NUMBER_ILLEGAL
	cmp	al, 0Ah
	jb	@@2
	add	al, '0'
	sub	al, 'A'
	jb	PARSE_HEX_TO_NUMBER_ILLEGAL
	add	al, 0Ah
	cmp	al, 10h
	jae	PARSE_HEX_TO_NUMBER_ILLEGAL
@@2:	shl	bx, 1
	rcl	dx, 1
	jb	@@3
	shl	bx, 1
	rcl	dx, 1
	jb	@@3
	shl	bx, 1
	rcl	dx, 1
	jb	@@3
	shl	bx, 1
	rcl	dx, 1
	jb	@@3
	add	bl, al
	inc	di
	loop	@@1
	jmp	SET_NUMBER
@@3:	jmp	NUMBER_RANGE_ERROR_LONG
; PARSE_HEX_TO_NUMBER_ILLEGAL: go on at NUMBER_ILLEGAL_LONG: a jump island placed after PARSE_HEX.
PARSE_HEX_TO_NUMBER_ILLEGAL:	jmp	NUMBER_ILLEGAL_LONG
; PARSE_DECIMAL: the CX decimal digits at ES:DI as a 32-bit number in DX:BX (SET_NUMBER); "Illegal
; number" for a bad digit, "Value out of range" on overflow.
PARSE_DECIMAL:	xor	bx, bx
	xor	dx, dx
@@1:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	@@3
	cmp	al, 0Ah
	jae	@@3
	shl	bx, 1
	rcl	dx, 1
	jb	@@2
	mov	word ptr ds:[NUMBER_BUFFER], bx
	mov	word ptr ds:[NUMBER_BUFFER+2], dx
	shl	bx, 1
	rcl	dx, 1
	jb	@@2
	shl	bx, 1
	rcl	dx, 1
	jb	@@2
	add	bx, word ptr ds:[NUMBER_BUFFER]
	adc	dx, word ptr ds:[NUMBER_BUFFER+2]
	jb	@@2
	cbw
	add	bx, ax
	adc	dx, 0
	jb	@@2
	inc	di
	loop	@@1
	jmp	SET_NUMBER
@@2:	jmp	NUMBER_RANGE_ERROR_LONG
@@3:	jmp	NUMBER_ILLEGAL_LONG
; REAL_TO_FLOAT: PARSE_REAL, then the 80-bit real at BX rounded and packed into a 4-byte float
; there;
; "Value out of range" when its exponent does not fit.
REAL_TO_FLOAT:	call	PARSE_REAL
	push	si
	mov	si, bx
	add	si, 4
	mov	cx, 2
	mov	ax, 80h
	call	REAL_ROUND
	pop	si
	mov	ax, word ptr [bx+6]
	mov	word ptr [bx+1], ax
	mov	al, byte ptr [bx+5]
	mov	byte ptr [bx], al
	and	word ptr [bx+2], 7Fh
	mov	ax, word ptr [bx+RW_EXP]
	and	ax, 7FFFh
	je	@@1
	sub	ax, 3FFFh
	add	ax, 7Fh
	and	ah, ah
	je	@@1
	jmp	NUMBER_RANGE_ERROR_LONG
@@1:	mov	cl, 7
	shl	ax, cl
	or	word ptr [bx+2], ax
	mov	al, byte ptr [bx+RW_SIGN]
	and	al, 80h
	or	byte ptr [bx+3], al
	ret
; PARSE_OCTAL: the CX octal digits at ES:DI as a 32-bit number in DX:BX (SET_NUMBER); "Illegal
; number" for a bad digit, "Value out of range" on overflow.
PARSE_OCTAL:	xor	bx, bx
	xor	dx, dx
@@1:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	@@3
	cmp	al, 8
	jae	@@3
	shl	bx, 1
	rcl	dx, 1
	jb	@@2
	shl	bx, 1
	rcl	dx, 1
	jb	@@2
	shl	bx, 1
	rcl	dx, 1
	jb	@@2
	add	bl, al
	inc	di
	loop	@@1
	jmp	SET_NUMBER
@@2:	jmp	NUMBER_RANGE_ERROR_LONG
@@3:	jmp	NUMBER_ILLEGAL_LONG
; PARSE_BINARY, PARSE_OCTAL, PARSE_DECIMAL, PARSE_HEX: the CX digits at ES:DI as a 32-bit number
; in DX:BX (NUMBER_BUFFER); too many digits overflow.
PARSE_BINARY:	xor	bx, bx
	xor	dx, dx
@@1:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	@@3
	cmp	al, 2
	jae	@@3
	shl	bx, 1
	rcl	dx, 1
	jb	@@2
	add	bl, al
	inc	di
	loop	@@1
	jmp	SET_NUMBER
@@2:	jmp	NUMBER_RANGE_ERROR_LONG
@@3:	jmp	NUMBER_ILLEGAL_LONG
; QUOTED_VALUE, QUOTED_STRING_VALUE: the quoted string at ES:DI (CX long, a doubled quote standing
; for one); without its closing quote it is "Missing end quote". QUOTED_VALUE: its characters as a
; number at NUMBER_BUFFER, the last one in the low byte, at most two characters (four in Ideal mode
; or under .386, MODEF_P386+MODEF_IDEAL), more being "Value out of range"; then NEGATE_IF_MINUS.
; QUOTED_STRING_VALUE: the characters stored in order at NUMBER_BUFFER (no limit here) and CX =
; their count, then SMALL_NUMBER_SIGN.
QUOTED_VALUE:	xor	dx, dx
	mov	word ptr ds:[NUMBER_BUFFER], dx
	mov	word ptr ds:[NUMBER_BUFFER+2], dx
	mov	byte ptr ds:[NUMBER_BUFFER+4], dl
	mov	ah, byte ptr es:[di]
	inc	di
	dec	cx
@@1:	jcxz	@@4
	mov	al, byte ptr es:[di]
	inc	di
	dec	cx
	cmp	al, ah
	jne	@@2
	jcxz	@@5
	inc	di
	dec	cx
@@2:	cmp	byte ptr ds:[NUMBER_BUFFER+1], 0
	jne	@@6
@@3:	mov	bx, word ptr ds:[NUMBER_BUFFER+1]
	mov	word ptr ds:[NUMBER_BUFFER+2], bx
	mov	bl, al
	mov	bh, byte ptr ds:[NUMBER_BUFFER]
	mov	word ptr ds:[NUMBER_BUFFER], bx
	jmp	@@1
@@4:	push	dx
	mov	cx, E_MISSING_END_QUOTE+ERRF_WARNING
	call	ERROR_REPORT
	pop	dx
@@5:	jmp	NEGATE_IF_MINUS
@@6:	test	word ptr ds:[MODE_FLAGS], MODEF_P386+MODEF_IDEAL
	je	NUMBER_RANGE_ERROR_LONG
	cmp	byte ptr ds:[NUMBER_BUFFER+3], 0
	je	@@3
	jmp	short NUMBER_RANGE_ERROR_LONG
QUOTED_STRING_VALUE:	xor	dx, dx
	mov	word ptr ds:[NUMBER_BUFFER], dx
	mov	word ptr ds:[NUMBER_BUFFER+2], dx
	mov	byte ptr ds:[NUMBER_BUFFER+4], dl
	mov	ah, byte ptr es:[di]
	xor	bx, bx
	dec	cx
	inc	di
@@1:	jcxz	@@3
	mov	al, byte ptr es:[di]
	inc	di
	dec	cx
	cmp	al, ah
	jne	@@2
	jcxz	@@4
	inc	di
	dec	cx
@@2:	mov	byte ptr [bx+NUMBER_BUFFER], al
	inc	bx
	jmp	@@1
@@3:	push	bx
	mov	cx, E_MISSING_END_QUOTE+ERRF_WARNING
	call	ERROR_REPORT
	pop	bx
@@4:	mov	cx, bx
; SMALL_NUMBER_SIGN: a quoted value's sign applied (at most four characters for a negative one).
SMALL_NUMBER_SIGN:	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0
	je	@@2
	cmp	cx, 5
	jb	@@1
	call	NUMBER_RANGE_ERROR_LONG
	mov	cx, 1
	ret
@@1:	call	NEGATE_IF_MINUS
	mov	cx, 1
@@2:	ret
; FIND_DOT: zero flag when the CX characters at ES:DI hold a ".".
FIND_DOT:	push	di
	push	cx
	mov	al, '.'
	repne scasb
	pop	cx
	pop	di
	ret
; NUMBER_RANGE_ERROR_LONG, NUMBER_RANGE_ERROR, NUMBER_ILLEGAL_LONG, NUMBER_ILLEGAL: the number
; parser's errors "Value out of range" and "Illegal number" (the _LONG entries for a two-word
; number).
NUMBER_RANGE_ERROR_LONG:	mov	dx, 2
NUMBER_RANGE_ERROR:	mov	cx, E_VALUE_OUT_OF_RANGE
	jmp	short NUMBER_ERROR
NUMBER_ILLEGAL_LONG:	mov	dx, 2
NUMBER_ILLEGAL:	mov	cx, E_ILLEGAL_NUMBER
; NUMBER_ERROR: the number parser's error CX: the DX words at NUMBER_BUFFER (and the byte after)
; cleared; then inside a trial parse the trial is given up (carry, SP from TRIAL_PARSE_SP), with
; ERRORS_HELD_OFF set it just returns, else ERROR_REPORT.
NUMBER_ERROR:	mov	bx, NUMBER_BUFFER
	call	CLEAR_MULTIWORD
	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0
	jne	@@1
	cmp	byte ptr ds:[ERRORS_HELD_OFF], 0
	jne	@@2
	jmp	ERROR_REPORT
@@1:	stc
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]
@@2:	ret
; SIGN_TOP_BIT: a negative number's top bit flipped (a packed decimal's sign).
SIGN_TOP_BIT:	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0
	je	@@1
	mov	bx, NUMBER_BUFFER
	add	bx, dx
	add	bx, dx
	xor	byte ptr [bx-1], 80h
@@1:	ret
; NEGATE_MULTIWORD: the DX-word number at NUMBER_BUFFER negated when the number had a minus
; (NUMBER_NEGATIVE).
NEGATE_MULTIWORD:	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0
	je	@@2
	mov	bx, NUMBER_BUFFER
	push	cx
	mov	cx, dx
	stc
@@1:	mov	ax, word ptr [bx]
	not	ax
	adc	ax, 0
	mov	word ptr [bx], ax
	add	bx, 2
	loop	@@1
	pop	cx
@@2:	ret
; CLEAR_MULTIWORD, COPY_MULTIWORD, ADD_MULTIWORD, ADD_BYTE_MULTIWORD, NEGATE_MULTIWORD: the
; DX-word numbers of the number parser (at BX): cleared, copied to AX, added to AX, AL added,
; negated when the number had a minus (NUMBER_NEGATIVE).
CLEAR_MULTIWORD:	push	cx
	mov	cx, dx
	xor	ax, ax
@@1:	mov	word ptr [bx], ax
	add	bx, 2
	loop	@@1
	mov	byte ptr [bx], al
	pop	cx
	ret
; SHL_BYTE_MULTIWORD: the DX-word number at BX shifted up one byte, AL shifted in at the bottom;
; AL = the top byte shifted out (nonzero is overflow for QUOTED_VALUE_LONG).
SHL_BYTE_MULTIWORD:	push	cx
	mov	cx, dx
@@1:	xchg	byte ptr [bx], al
	inc	bx
	xchg	byte ptr [bx], al
	inc	bx
	loop	@@1
	pop	cx
	ret
COPY_MULTIWORD:	push	es
	push	si
	push	di
	push	cx
	mov	si, bx
	mov	di, ax
	mov	cx, dx
	mov	ax, ss
	mov	es, ax
	rep movsw
	pop	cx
	pop	di
	pop	si
	pop	es
	ret
; SHL_MULTIWORD: shift the DX-word number at BX left by one bit (through carry).
SHL_MULTIWORD:	push	cx
	push	bx
	mov	cx, dx
	clc
@@1:	rcl	word ptr [bx], 1
	inc	bx
	inc	bx
	loop	@@1
	pop	bx
	pop	cx
	ret
ADD_MULTIWORD:	push	cx
	push	di
	mov	cx, dx
	mov	di, ax
	clc
@@1:	mov	ax, word ptr [bx]
	adc	word ptr [di], ax
	inc	bx
	inc	bx
	inc	di
	inc	di
	loop	@@1
	pop	di
	pop	cx
	ret
; ADD_BYTE_MULTIWORD: add AL (sign-extended) to the DX-word number at BX; carry out of the top word
; means overflow.
ADD_BYTE_MULTIWORD:	push	cx
	mov	cx, dx
	cbw
	clc
@@1:	adc	word ptr [bx], ax
	jae	@@2
	inc	bx
	inc	bx
	mov	ax, 0
	loop	@@1
@@2:	pop	cx
	ret
; SET_NUMBER, NEGATE_NUMBER: the parsed number at NUMBER_BUFFER (5 bytes): SET_NUMBER sets it to
; DX:BX (top byte 0) and goes on to NEGATE_IF_MINUS; NEGATE_NUMBER negates it.
SET_NUMBER:	mov	word ptr ds:[NUMBER_BUFFER], bx
	mov	word ptr ds:[NUMBER_BUFFER+2], dx
	mov	byte ptr ds:[NUMBER_BUFFER+4], 0
; NEGATE_IF_MINUS: NEGATE_NUMBER when the number was written with a minus (NUMBER_NEGATIVE).
NEGATE_IF_MINUS:	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0
	je	NEGATE_NUMBER_RET
NEGATE_NUMBER:	not	word ptr ds:[NUMBER_BUFFER]
	not	word ptr ds:[NUMBER_BUFFER+2]
	not	byte ptr ds:[NUMBER_BUFFER+4]
	add	word ptr ds:[NUMBER_BUFFER], 1
	adc	word ptr ds:[NUMBER_BUFFER+2], 0
	adc	byte ptr ds:[NUMBER_BUFFER+4], 0
; NEGATE_NUMBER_RET: return: a jump island placed after NEGATE_NUMBER.
NEGATE_NUMBER_RET:	ret
; REAL_SCALE_POWER10, REAL_NORMALIZE, REAL_ROUND: a real number's decimal exponent DX applied (times
; 5^n from FLOAT_POWERS and REAL_POS_POWERS, the 2^n already in the exponent), its mantissa shifted
; until the top bit is set, and rounded.
REAL_SCALE_POWER10:	test	dh, 80h
	je	@@1
	neg	dx
	mov	si, FLOAT_POWERS
	mov	cx, 0Dh
	cmp	dx, 4000h
	jb	@@2
	stc
	ret
@@1:	mov	si, REAL_POS_POWERS
	mov	cx, 0Eh
	cmp	dx, 8000h
	jb	@@2
	stc
	ret
@@2:	shr	dx, 1
	jae	@@3
	mov	ax, NUMBER_COPY
	push	dx
	push	bx
	mov	dx, 5
	call	COPY_MULTIWORD
	pop	di
	mov	bx, NUMBER_COPY
	push	cx
	call	REAL_MULTIPLY
	pop	cx
	pop	dx
	mov	bx, di
	jb	@@4
@@3:	add	si, 0Ah
	loop	@@2
	clc
@@4:	ret
REAL_NORMALIZE:	mov	dx, 4
	mov	cx, 40h
@@1:	test	byte ptr [bx+RW_TOP], 80h
	jne	@@2
	call	SHL_MULTIWORD
	dec	word ptr [bx+RW_EXP]
	loop	@@1
	mov	word ptr [bx+RW_EXP], 0
	clc
	ret
@@2:	test	byte ptr [bx+RW_SIGN], 80h
	je	@@3
	stc
@@3:	ret
; REAL_MULTIPLY: multiply the extended reals at BX and SI into DI (16 bytes there: the 8-word
; mantissa product is made at DI, then its top 4 words kept); the exponents added, less the bias
; 3FFEh, the signs combined; carry when the result is out of range (REAL_NORMALIZE). For a real
; number's power of ten (REAL_SCALE_POWER10: BX a copy at NUMBER_COPY, SI a FLOAT_POWERS entry).
REAL_MULTIPLY:	push	bx
	push	si
	push	di
	mov	cx, 4
	call	MULTIPLY_MULTIWORD
	pop	di
	pop	si
	pop	bx
	mov	ax, word ptr [bx+RW_EXP]
	and	ax, 7FFFh
	mov	dx, word ptr [si+RW_EXP]
	and	dx, 7FFFh
	add	ax, dx
	sub	ax, 3FFEh
	push	bx
	push	si
	push	di
	push	ax
	mov	si, di
	test	byte ptr [si+0Fh], 80h
	jne	@@1
	mov	bx, si
	add	bx, 6
	mov	dx, 5
	call	SHL_MULTIWORD
	pop	ax
	dec	ax
	push	ax
@@1:	mov	ax, si
	mov	bx, si
	add	bx, 8
	mov	dx, 4
	call	COPY_MULTIWORD
	pop	ax
	pop	di
	pop	si
	pop	bx
	mov	word ptr [di+RW_EXP], ax
	push	bx
	push	si
	push	di
	mov	bx, di
	call	REAL_NORMALIZE
	pop	di
	pop	si
	pop	bx
	jb	@@2
	mov	al, byte ptr [bx+RW_SIGN]
	xor	al, byte ptr [si+RW_SIGN]
	and	al, 80h
	or	byte ptr [di+RW_SIGN], al
@@2:	ret
; REAL_ROUND: add AX to the word at SI, the carry rippled through CX words; a carry out of the top
; shifts the mantissa at BX right (top bit set) and raises the exponent.
REAL_ROUND:	add	word ptr [si], ax
@@1:	jae	@@3
	dec	cx
	jcxz	@@2
	add	si, 2
	add	word ptr [si], 1
	jmp	@@1
@@2:	shr	word ptr [bx+6], 1
	rcr	word ptr [bx+4], 1
	rcr	word ptr [bx+2], 1
	rcr	word ptr [bx], 1
	or	byte ptr [bx+RW_TOP], 80h
	inc	word ptr [bx+RW_EXP]
@@3:	ret
; MULTIPLY_MULTIWORD: the 2*CX-word product at DI of the CX-word numbers at SI and BX (DI's 2*CX
; words cleared first).
MULTIPLY_MULTIWORD:	mov	dx, cx
	push	di
	xor	ax, ax
@@1:	mov	word ptr [di], ax
	add	di, 2
	mov	word ptr [di], ax
	add	di, 2
	loop	@@1
	pop	di
	mov	cx, dx
@@2:	push	dx
	push	cx
	push	bx
	push	di
	mov	cx, dx
@@3:	mov	ax, word ptr [si]
	mov	dx, word ptr [bx]
	and	ax, ax
	je	@@6
	and	dx, dx
	je	@@6
	mul	dx
	push	di
	add	di, 2
	add	word ptr [di-2], ax
	adc	word ptr [di], dx
	jae	@@5
@@4:	add	di, 2
	add	word ptr [di], 1
	jb	@@4
@@5:	pop	di
@@6:	add	bx, 2
	add	di, 2
	loop	@@3
	pop	di
	pop	bx
	pop	cx
	pop	dx
	add	si, 2
	add	di, 2
	loop	@@2
	ret
; DIVIDE_CHECKED: DX:AX divided by CX: AX = quotient, DX = remainder (DI := CX). A nonzero DI (a
; divisor over 16 bits), a zero divisor or a quotient over 16 bits (the DIV faults and
; DIVIDE_OVERFLOW sets DIVIDE_OVERFLOW_FLAG) is "Divide by 0", with AX = DX = 0.
DIVIDE_CHECKED:	and	di, di
	jne	@@1
	xor	di, cx
	mov	byte ptr ds:[DIVIDE_OVERFLOW_FLAG], 0
	div	cx
	nop
	nop
	shl	byte ptr ds:[DIVIDE_OVERFLOW_FLAG], 1
	jb	@@1
	ret
@@1:	xor	ax, ax
	mov	cx, E_DIVIDE_BY_0
	call	ERROR_REPORT
	mov	dx, ax
	ret
; DIVIDE_OVERFLOW: the divide-overflow interrupt while assembling: note it (DIVIDE_OVERFLOW_FLAG)
; and step over the two-byte DIV.
DIVIDE_OVERFLOW:	push	ds
	mov	ax, seg DATA_START
	mov	ds, ax
	mov	byte ptr ds:[DIVIDE_OVERFLOW_FLAG], 0FFh
	pop	ds
	sti
	pop	ax
	add	ax, 2
	push	ax
	iret
; a 0 to an even address: TLINK's fill before a word-aligned segment piece, so likely a boundary of
; Borland's modules (inferred)
	db	0
CODE0	ends

	end
