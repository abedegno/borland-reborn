; /* target: ovr323 */ /* place: CODE0 ovr323:8776 */ /* bcx place: CODE0 ovr323:85E9 */ /* opts: /ml /m2 /dIDE */ (for BC.EXE: bc20/bc/tools/ideasm.py, for BCX.OVY: bc20/bcx/tools/ovycheck.py)
; TEXTOUT.ASM: text for the map file and the console: characters, numbers and names (C++ names demangled).
	include	LINKER.INC

CODE_BEGIN
; WRITE_OUT_OUTPUT: write the output buffer (OUTPUT_BUFFER up to DI) to the map file (handle at
; [MAP_FILE_HANDLE], unless FFFFh) and, when [CONSOLE_COPY_FLAG] is 1, to the console too; at most
; OUTPUT_BUFFER_SIZE bytes at a time; whatever went past OUTPUT_BUFFER_END is moved back to the start.  DI is left
; at the next free byte, also kept in [OUTPUT_POINTER].
WRITE_OUT_OUTPUT:	push	ax	;@097B0
	push	bx	;@097B1
	push	cx	;@097B2
	push	dx	;@097B3
	push	si	;@097B4
	push	es	;@097B5
	mov	cx, di	;@097B6
	mov	dx, OUTPUT_BUFFER	;@097B8
	sub	cx, dx	;@097BB
	cmp	cx, OUTPUT_BUFFER_SIZE	;@097BD
	jb	@@1	;@097C1
	mov	cx, OUTPUT_BUFFER_SIZE	;@097C3
@@1:	mov	ah, 40h	;@097C6
	mov	bx, word ptr ds:[MAP_FILE_HANDLE]	;@097C8
	cmp	bx, -1	;@097CC
ifdef	IDE
	je	@@3	;+8795
else
	je	@@2	;@097CF
endif
ifdef	IDE
	call	FILE_WRITE	;+8797
else
	call	DOS_CALL	;@097D1
endif
@@2:
ifndef	IDE
	cmp	byte ptr ds:[CONSOLE_COPY_FLAG], 1	;@097D4
	jne	@@3	;@097D9
	mov	ah, 40h	;@097DB
	mov	bx, 1	;@097DD
	call	DOS_CALL	;@097E0
endif
@@3:	mov	si, OUTPUT_BUFFER_END	;@097E3
	mov	cx, di	;@097E6
	mov	di, OUTPUT_BUFFER	;@097E8
	sub	cx, si	;@097EB
	jbe	@@4	;@097ED
	push	ds	;@097EF
	pop	es	;@097F0
	cld	;@097F1
	rep movsb	;@097F2
@@4:	mov	word ptr ds:[OUTPUT_POINTER], di	;@097F4
	pop	es	;@097F8
	pop	si	;@097F9
	pop	dx	;@097FA
	pop	cx	;@097FB
	pop	bx	;@097FC
	pop	ax	;@097FD
	ret	;@097FE
; EMIT_CHAR: AL to the output buffer at DI, flushing when it fills.
EMIT_CHAR:	mov	byte ptr [di], al	;@097FF
	inc	di	;@09801
	cmp	di, OUTPUT_BUFFER_END	;@09802
	jae	@@1	;@09806
	ret	;@09808
@@1:	call	WRITE_OUT_OUTPUT	;@09809
	ret	;@0980C
; HEX_DIGITS: the digits PUT_HEX_DIGIT prints.
HEX_DIGITS	db	'0123456789ABCDEF'	;@0980D
; PUT_HEX_DIGIT: the low hex digit of AL to the output buffer.
PUT_HEX_DIGIT:	push	bx	;@0981D
	mov	bx, offset HEX_DIGITS	;@0981E
	and	al, 0Fh	;@09821
	xlat	byte ptr cs:[bx]	;@09823
	mov	byte ptr [di], al	;@09825
	inc	di	;@09827
	pop	bx	;@09828
	cmp	di, OUTPUT_BUFFER_END	;@09829
	jae	@@1	;@0982D
	ret	;@0982F
@@1:	call	WRITE_OUT_OUTPUT	;@09830
	ret	;@09833
; BYTE_IN_HEX: AL as two hex digits at DI (no flush).
BYTE_IN_HEX:	push	ax	;@09834
	push	bx	;@09835
	mov	bx, offset HEX_DIGITS	;@09836
	mov	ah, al	;@09839
	and	al, 0Fh	;@0983B
	xlat	byte ptr cs:[bx]	;@0983D
	xchg	al, ah	;@0983F
	shr	al, 1	;@09841
	shr	al, 1	;@09843
	shr	al, 1	;@09845
	shr	al, 1	;@09847
	xlat	byte ptr cs:[bx]	;@09849
	mov	word ptr [di], ax	;@0984B
	inc	di	;@0984D
	inc	di	;@0984E
	pop	bx	;@0984F
	pop	ax	;@09850
	ret	;@09851
; PUT_HEX_PAIR: AL as two hex digits to the output buffer.
PUT_HEX_PAIR:	call	BYTE_IN_HEX	;@09852
	cmp	di, OUTPUT_BUFFER_END	;@09855
	jae	@@1	;@09859
	ret	;@0985B
@@1:	call	WRITE_OUT_OUTPUT	;@0985C
	ret	;@0985F
ifndef	TC101
; WRITE_HEXWORD: AX as four hex digits to the output buffer.
WRITE_HEXWORD:	push	ax	;@09860
	mov	al, ah	;@09861
	call	PUT_HEX_PAIR	;@09863
	pop	ax	;@09866
	call	PUT_HEX_PAIR	;@09867
	ret	;@0986A
endif
; FOUR_HEX_DIGITS: AX as four hex digits at DI (no flush). 3.01 has WRITE_HEXWORD only.
ifdef	TC101
WRITE_HEXWORD:
else
FOUR_HEX_DIGITS:
endif
	push	ax	;@0986B
	mov	al, ah	;@0986C
ifdef	TC101
	call	PUT_HEX_PAIR	;~08133
else
	call	BYTE_IN_HEX	;@0986E
endif
	pop	ax	;@09871
ifdef	TC101
	call	PUT_HEX_PAIR	;~08137
else
	call	BYTE_IN_HEX	;@09872
endif
	ret	;@09875
; END_LINE: CR LF to the output buffer.
END_LINE:	mov	al, 0Dh	;@09876
	call	EMIT_CHAR	;@09878
	mov	al, 0Ah	;@0987B
	jmp	EMIT_CHAR	;@0987D
; PUT_PSTRING: the counted string at ES:SI to the output buffer at DI; its length
; is kept in [LAST_NAME_LENGTH] (for column alignment).
PUT_PSTRING:	push	ax	;@0987F
	push	cx	;@09880
	mov	cx, 0FFh	;@09881
; PUT_PSTRING_MASKED: as PUT_PSTRING with CX the mask for the length byte.
PUT_PSTRING_MASKED:	push	es	;@09884
	push	ds	;@09885
	pop	es	;@09886
	pop	ds	;@09887
	lodsb	;@09888
	and	cx, ax	;@09889
	push	cx	;@0988B
	je	@@1	;@0988C
	rep movsb	;@0988E
@@1:	push	es	;@09890
	push	ds	;@09891
	pop	es	;@09892
	pop	ds	;@09893
	pop	word ptr ds:[LAST_NAME_LENGTH]	;@09894
	pop	cx	;@09898
	pop	ax	;@09899
	cmp	di, OUTPUT_BUFFER_END	;@0989A
	jae	@@2	;@0989E
	ret	;@098A0
@@2:	call	WRITE_OUT_OUTPUT	;@098A1
	ret	;@098A4
; PRINT_PASCAL_STRING: a name record's counted string (length in the low 6 bits).
PRINT_PASCAL_STRING:	push	ax	;@098A5
	push	cx	;@098A6
	mov	cx, 3Fh	;@098A7
	jmp	PUT_PSTRING_MASKED	;@098AA
; PUT_ZERO_STRING: copy the zero-ended string at SI to the output buffer, flushing it when full.
PUT_ZERO_STRING:	push	ds	;@098AC
	push	es	;@098AD
	mov	es, word ptr TABLES_SEGMENT	;@098AE
	cld	;@098B3
	jmp	short @@2	;@098B4
@@1:	stosb	;@098B6
@@2:	lodsb	;@098B7
	cmp	al, 0	;@098B8
	jne	@@1	;@098BA
	pop	es	;@098BC
	pop	ds	;@098BD
	cmp	di, OUTPUT_BUFFER_END	;@098BE
	jae	@@3	;@098C2
	ret	;@098C4
@@3:	push	ds	;@098C5
	mov	ds, word ptr TABLES_SEGMENT	;@098C6
	call	WRITE_OUT_OUTPUT	;@098CB
	pop	ds	;@098CE
	ret	;@098CF
; PUT_INLINE: print the counted string that follows the call, and return after it.
; Most messages are written this way: call PUT_INLINE / db length, 'text'.
PUT_INLINE:	pop	si	;@098D0
	push	cs	;@098D1
	pop	es	;@098D2
	call	PUT_PSTRING	;@098D3
	jmp	si	;@098D6
; UNMANGLE_NAME: copy the name at ES:SI+2 (a counted string) to DEMANGLED_NAME as ASCIZ,
; lower-case it unless names are case sensitive ([CASE_SENSITIVE]), and demangle it with
; UNMANGLE (DGROUP's C code) into the output buffer at DI.
UNMANGLE_NAME:	push	es	;@098D8
	pop	ds	;@098D9
	mov	es, word ptr TABLES_SEGMENT	;@098DA
	inc	si	;@098DF
	inc	si	;@098E0
	push	di	;@098E1
	mov	di, DEMANGLED_NAME	;@098E2
	cld	;@098E5
	lodsb	;@098E6
	and	ax, 3Fh	;@098E7
	stosb	;@098EA
	xchg	ax, cx	;@098EB
	rep movsb	;@098EC
	mov	al, 0	;@098EE
	stosb	;@098F0
	push	es	;@098F1
	pop	ds	;@098F2
	mov	si, DEMANGLED_NAME	;@098F3
	cmp	byte ptr ds:[CASE_SENSITIVE], 0	;@098F6
	jne	@@3	;@098FB
	inc	si	;@098FD
@@1:	lodsb	;@098FE
	cmp	al, 5Ah	;@098FF
	ja	@@1	;@09901
	cmp	al, 41h	;@09903
	jae	@@2	;@09905
	or	al, al	;@09907
	jne	@@1	;@09909
	jmp	short @@3	;@0990B
@@2:	add	byte ptr [si-1], 20h	;@0990D
	jmp	@@1	;@09911
@@3:	pop	di	;@09913
	mov	si, DEMANGLED_NAME+1	;@09914
	push	ds	;@09917
	push	si	;@09918
	push	ds	;@09919
	push	di	;@0991A
	mov	ax, 0FFh	;@0991B
	push	ax	;@0991E
	xor	ax, ax	;@0991F
	push	ax	;@09921
	push	ax	;@09922
	push	ax	;@09923
	push	ax	;@09924
	inc	ax	;@09925
	push	ax	;@09926
ifndef	IDE
ifdef	TLINKX
	mov	ax, 1A7h	;=09637
else
	mov	ax, DGROUP	;@09927
endif
	mov	ds, ax	;@0992A
endif
	OUTCALL	UNMANGLE	;@0992C
	mov	ds, word ptr TABLES_SEGMENT	;@09931
	push	ds	;@09936
	pop	es	;@09937
	ret	;@09938
; PUT_SYMBOL_NAME: a symbol's name (SI = its name handle, FFFFh for none), demangled
; when it is a C++ name (starts with '@').
PUT_SYMBOL_NAME:	push	cx	;@09939
	cmp	si, -1	;@0993A
	je	@@1	;@0993D
	push	si	;@0993F
	and	si, 3	;@09940
	shl	si, 1	;@09943
	shl	si, 1	;@09945
	shl	si, 1	;@09947
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@09949
	pop	si	;@0994D
	cmp	byte ptr es:[si+NM_TEXT], 40h	;@0994E
	je	@@2	;@09953
	push	si	;@09955
	inc	si	;@09956
	inc	si	;@09957
	call	PRINT_PASCAL_STRING	;@09958
	pop	si	;@0995B
	pop	cx	;@0995C
	ret	;@0995D
@@1:	call	PUT_INLINE	;@0995E
	db	6, '(none)'	;@09961
	pop	cx	;@09968
	ret	;@09969
@@2:	push	ax	;@0996A
	push	bx	;@0996B
	push	dx	;@0996C
	push	si	;@0996D
	push	di	;@0996E
	call	UNMANGLE_NAME	;@0996F
	pop	di	;@09972
	mov	bx, di	;@09973
	mov	cx, 0FFh	;@09975
	cld	;@09978
	mov	al, 0	;@09979
	repne scasb	;@0997B
	dec	di	;@0997D
	sub	bx, di	;@0997E
	neg	bx	;@09980
	mov	word ptr ds:[LAST_NAME_LENGTH], bx	;@09982
	pop	si	;@09986
	pop	dx	;@09987
	pop	bx	;@09988
	pop	ax	;@09989
	pop	cx	;@0998A
	cmp	di, OUTPUT_BUFFER_END	;@0998B
	jae	@@3	;@0998F
	ret	;@09991
@@3:	push	ds	;@09992
	mov	ds, word ptr TABLES_SEGMENT	;@09993
	call	WRITE_OUT_OUTPUT	;@09998
	pop	ds	;@0999B
	ret	;@0999C
; WRITE_ENTRYS_NAME: as PUT_SYMBOL_NAME, never demangled.
WRITE_ENTRYS_NAME:	push	cx	;@0999D
	cmp	si, -1	;@0999E
	je	@@1	;@099A1
	push	si	;@099A3
	and	si, 3	;@099A4
	shl	si, 1	;@099A7
	shl	si, 1	;@099A9
	shl	si, 1	;@099AB
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@099AD
	pop	si	;@099B1
	push	si	;@099B2
	inc	si	;@099B3
	inc	si	;@099B4
	call	PRINT_PASCAL_STRING	;@099B5
	pop	si	;@099B8
	pop	cx	;@099B9
	ret	;@099BA
@@1:	call	PUT_INLINE	;@099BB
	db	6, '(none)'	;@099BE
	pop	cx	;@099C5
	ret	;@099C6
; PRINT_DECIMAL: SI as a decimal number (no leading zeros) at DI.
ifdef	TC101
PRINT_DECIMAL:
else
PRINT_DECIMAL:	push	ax	;@099C7
	push	bx	;@099C8
	push	cx	;@099C9
endif
	mov	bx, 0Ah	;@099CA
	mov	cx, 5	;@099CD
	mov	ax, 2710h	;@099D0
	cwd	;@099D3
@@1:	cmp	ax, si	;@099D4
	jbe	@@2	;@099D6
	div	bx	;@099D8
	loop	@@1	;@099DA
	mov	al, 30h	;@099DC
ifdef	TC101
	jmp	EMIT_CHAR	;~082A0
else
	mov	byte ptr [di], al	;@099DE
	inc	di	;@099E0
	jmp	short @@3	;@099E1
endif
@@2:	xchg	ax, si	;@099E3
	div	si	;@099E4
	push	dx	;@099E6
	push	si	;@099E7
	add	al, 30h	;@099E8
	push	bx	;@099EA
	push	cx	;@099EB
ifdef	TC101
	call	EMIT_CHAR	;~082AC
else
	mov	byte ptr [di], al	;@099EC
	inc	di	;@099EE
endif
	pop	cx	;@099EF
	pop	bx	;@099F0
	pop	ax	;@099F1
	cwd	;@099F2
	div	bx	;@099F3
	pop	si	;@099F5
	loop	@@2	;@099F6
ifndef	TC101
@@3:	pop	cx	;@099F8
	pop	bx	;@099F9
	pop	ax	;@099FA
	ret	;@099FB
; PUT_DECIMAL_WORD_FLUSH: PRINT_DECIMAL, flushing the output buffer when full (nothing calls this
; entry).
PUT_DECIMAL_WORD_FLUSH:	call	PRINT_DECIMAL	;@099FC
	cmp	di, OUTPUT_BUFFER_END	;@099FF
	jae	@@1	;@09A03
	ret	;@09A05
@@1:	call	WRITE_OUT_OUTPUT	;@09A06
endif
	ret	;@09A09
; WRITE_PATH_NAME: PUT_ZERO_STRING of the name of the input file (INPUT_FILE_NAME).
WRITE_PATH_NAME:	push	ds	;@09A0A
	push	bx	;@09A0B
ifdef	TC101
	mov	si, word ptr ds:[FILE_CACHING_ENABLED+2]	;~082BB
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;~082BF
	mov	ds, word ptr [bx]	;~082C3
else
	mov	si, INPUT_FILE_NAME	;@09A0C
endif
	call	PUT_ZERO_STRING	;@09A0F
	pop	bx	;@09A12
	pop	ds	;@09A13
	ret	;@09A14
; BEGIN_CONSOLE_COPY: flush, then copy all further output to the console.
BEGIN_CONSOLE_COPY:	mov	ds, word ptr TABLES_SEGMENT	;@09A15
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@09A1A
	call	WRITE_OUT_OUTPUT	;@09A1E
	mov	byte ptr ds:[CONSOLE_COPY_FLAG], 1	;@09A21
	ret	;@09A26
; END_CONSOLE: flush, then stop copying output to the console.
END_CONSOLE:	call	WRITE_OUT_OUTPUT	;@09A27
	mov	byte ptr ds:[CONSOLE_COPY_FLAG], 0FFh	;@09A2A
	ret	;@09A2F
ifdef	TC101
; FATAL_INLINE: print the counted string after the call and end TLINK: close the files, delete the output file, exit code 2.
; In the IDE it first reports message AX, with the CX bytes of its arguments (STOP). Three places still call it with a text only.
; match: after STOP there is no return address, so the text that it prints is whatever the stack points to in this segment.
ifdef	IDE
FATAL_INLINE:	call	DISPLAY_MESSAGE
else
FATAL_INLINE:	mov	ds, word ptr TABLES_SEGMENT	;~082E6
endif
	call	BEGIN_CONSOLE_COPY	;~082EB
	pop	si	;~082EE
	push	cs	;~082EF
	pop	es	;~082F0
	call	PRINT_PASCAL_STRING	;~082F1
	call	END_LINE	;~082F4
	call	WRITE_OUT_OUTPUT	;~082F7
ifdef	IDE
	mov	ax, 0FFFFh
	jmp	FINISH_LINK
else
	mov	bx, word ptr ds:[MAP_FILE_HANDLE]	;~082FA
	call	CLOSE_FILE	;~082FE
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]	;~08301
	call	CLOSE_FILE	;~08305
	mov	dx, word ptr ds:[OUTPUT_NAME_LIST]	;~08308
	cmp	dx, 0	;~0830C
	je	@@1	;~0830F
	push	ds	;~08311
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;~08312
	mov	ds, word ptr [bx]	;~08316
	add	dx, 2	;~08318
	mov	ah, 41h	;~0831B
	int	21h	;~0831D
	pop	ds	;~0831F
@@1:	call	SHUTDOWN	;~08320
	mov	ax, 4C02h	;~08323
	int	21h	;~08326
	add	byte ptr [bx+si], al	;~08328
	add	byte ptr [bx+si], al	;~0832A
	add	byte ptr [bx+si], al	;~0832C
	add	byte ptr [bx+si], al	;~0832E
endif
endif
ifdef	IDE
; DISPLAY_MESSAGE: REPORT's text for the IDE: AX = the message, CX = the bytes of its arguments, which are on the stack already.
; LINKMODULE is the module's name when MESSAGE_IN_MODULE asks for it.
DISPLAY_MESSAGE:	mov	ds, TABLES_SEGMENT	;+8A01
	pop	word ptr ds:[MESSAGE_RETURN]	;+8A06
	add	cx, 2	;+8A0A
	mov	word ptr ds:[MESSAGE_ARGUMENT_BYTES], cx	;+8A0D
	xor	bx, bx	;+8A11
	mov	cx, bx	;+8A13
	cmp	word ptr ds:[MESSAGE_IN_MODULE], 0FFFFh	;+8A15
	je	@@1	;+8A1A
	cmp	word ptr ds:[MESSAGE_IN_MODULE], 2	;+8A1C
	mov	word ptr ds:[MESSAGE_IN_MODULE], 0FFFFh	;+8A21
	je	@@2	;+8A27
	mov	si, word ptr ds:[MODULE_NAME]	;+8A29
	mov	di, MODULE_NAME_TEXT	;+8A2D
	push	di	;+8A30
	push	ax	;+8A31
	call	TAKE_NAME	;+8A32
	pop	ax	;+8A35
	pop	bx	;+8A36
	mov	cx, ds	;+8A37
@@1:	mov	word ptr ss:LINKMODULE, bx	;+8A39
	mov	word ptr ss:LINKMODULE+2, cx	;+8A3E
@@2:	mov	word ptr ss:CURRENT_FILE_NAME, 0	;+8A43
	push	ax	;+8A4A
	cmp	word ptr ds:[MESSAGE_KIND], 1	;+8A4B
	push	ss	;+8A50
	pop	ds	;+8A51
	je	@@3	;+8A52
	OUTCALL	_REPORT_ERROR	;+8A54
@@4:	mov	ds, TABLES_SEGMENT	;+8A6A
	mov	word ptr ds:[MESSAGE_KIND], 0FFFFh	;+8A6F
	add	sp, word ptr ds:[MESSAGE_ARGUMENT_BYTES]	;+8A75
	jmp	word ptr ds:[MESSAGE_RETURN]	;+8A79
ifdef	IDE3
@@3:	call	far ptr _REPORT_WARNING
else
@@3:	OUTCALL	_ADD_WARNING_LINE	;+8A7D
endif
	jmp	short @@4	;+8A93
endif
ifndef	TL3
; TAKE_NAME: the name of name entry SI to DI in TLINK's tables (ES is set here) as an ASCIZ string.
TAKE_NAME:	push	ds	;@09A30
	mov	es, word ptr TABLES_SEGMENT	;@09A31
	push	si	;@09A36
	and	si, 3	;@09A37
	shl	si, 1	;@09A3A
	shl	si, 1	;@09A3C
	shl	si, 1	;@09A3E
	LOADSEG	ds, <si+NAME_POOL_SEGMENTS>	;@09A40
	pop	si	;@09A44
	lodsw	;@09A45
	lodsb	;@09A46
	and	ax, 3Fh	;@09A47
	mov	cx, ax	;@09A4A
	rep movsb	;@09A4C
	xor	al, al	;@09A4E
	stosb	;@09A50
	pop	ds	;@09A51
	ret	;@09A52
endif
; WRITE_FAR_STRING: an ASCIZ far string ([bp+PFS_STRING]) to the output buffer.
; WRITE_FAR_STRING frame: push bp / mov bp,sp, no locals; ret 4.
PFS_STRING	equ	4	; argument: far pointer to the ASCIZ string, e.g. the formatted message at MESSAGE_LINE
ifndef	TC101
WRITE_FAR_STRING:	push	bp	;@09A53
	mov	bp, sp	;@09A54
	push	ds	;@09A56
	push	es	;@09A57
	push	si	;@09A58
	push	di	;@09A59
	lds	si, dword ptr [bp+PFS_STRING]	;@09A5A
	mov	es, word ptr TABLES_SEGMENT	;@09A5D
; DS is still the string's segment here: OUTPUT_POINTER is read through it, which works only
; because the one caller (REPORT) passes a string in TLINK's tables.
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@09A62
	cld	;@09A66
	jmp	short @@2	;@09A67
@@1:	stosb	;@09A69
@@2:	lodsb	;@09A6A
	cmp	al, 0	;@09A6B
	jne	@@1	;@09A6D
	mov	ds, word ptr TABLES_SEGMENT	;@09A6F
	cmp	di, OUTPUT_BUFFER_END	;@09A74
	jb	@@3	;@09A78
	call	WRITE_OUT_OUTPUT	;@09A7A
@@3:	mov	word ptr ds:[OUTPUT_POINTER], di	;@09A7D
	pop	di	;@09A81
	pop	si	;@09A82
	pop	es	;@09A83
	pop	ds	;@09A84
	pop	bp	;@09A85
	ret	4	;@09A86
endif
CODE_END
	end
