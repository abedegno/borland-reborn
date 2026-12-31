; CMDLINE.ASM: the command line, response files and TLINK.CFG: the options and the names of the files. Not in the IDE,
; which fills in the options itself (GET_OPTIONS in IDEHOST).
	include	LINKER.INC

RC_DEFAULT_LIST	equ	-2	; BX on entry: list whose first name gives a missing field its default name (OBJ_FILE_LIST, OUTPUT_NAME_LIST or 0); cleared once used
RC_DEFAULT_EXT	equ	-4	; SI on entry: CS address of the 4-byte default extension (in EXTENSIONS), copied after a name without one
RC_LIST_TAIL	equ	-6	; DI on entry: DS address of the field's list head (OBJ_FILE_LIST to DEF_FILE_LIST); then the last name record, new ones are linked to it
RC_EXT_ADDED	equ	-8	; byte: 1 once a default extension was appended; returned in BL, kept by the caller as OUTPUT_EXT_DEFAULTED
RC_CFG_PATH	equ	-8Ah	; 82h-byte buffer: TLINK.CFG's path, from LOCATE_FILE or the program directory (FIND_PROGRAM_PATH)

CODE_BEGIN
; GET_CHAR: the next character of the command line or of the open response file /
; TLINK.CFG (RESPONSE_FILE_HANDLE); AH = the character as read, AL = the same with A-Z in
; lower case. A character pushed back in [PUSHED_BACK_CHAR] comes first, unchanged in both
; AL and AH. Gives ',' once END_OF_INPUT is set, ';' at (and after) the end of the command
; tail, and ' ' at the end of a response file, which it closes (CONFIG_FILE_STATE 1 -> 0
; for TLINK.CFG).
GET_CHAR:	cmp	byte ptr ds:[PUSHED_BACK_CHAR], 0FFh
	je	@@1
	mov	al, 0FFh
	xchg	byte ptr ds:[PUSHED_BACK_CHAR], al
	mov	ah, al
	ret
@@1:	push	dx
	push	cx
	push	bx
	mov	al, 2Ch
	cmp	byte ptr ds:[END_OF_INPUT], 1
	je	@@4
	mov	bx, word ptr ds:[RESPONSE_FILE_HANDLE]
	cmp	bx, -1
	jne	@@2
	mov	es, word ptr ds:[PSP_SEGMENT]
	mov	bx, word ptr ds:[CMDLINE_TAIL_OFFSET]
	mov	cl, byte ptr es:[bx]
	sub	ch, ch
	mov	bx, word ptr ds:[CMDLINE_INDEX]
	cmp	bx, cx
	mov	al, 3Bh
	ja	@@4
	mov	al, byte ptr es:[bx+PSP_COMMAND_TAIL]
	inc	word ptr ds:[CMDLINE_INDEX]
	jmp	@@4
@@2:	mov	ah, 3Fh
	mov	cx, 1
	mov	dx, RESPONSE_CHAR_BUFFER
	int	21h
	cld
	and	ax, ax
	mov	al, byte ptr ds:[RESPONSE_CHAR_BUFFER]
	jne	@@4
	mov	word ptr ds:[RESPONSE_FILE_HANDLE], 0FFFFh
	call	CLOSE_FILE
	cmp	byte ptr ds:[CONFIG_FILE_STATE], 1
	jne	@@3
	dec	byte ptr ds:[CONFIG_FILE_STATE]
@@3:	mov	al, 20h
@@4:	pop	bx
	pop	cx
	pop	dx
	mov	ah, al
	cmp	al, 41h
	jb	@@5
	cmp	al, 5Ah
	ja	@@5
	add	al, 20h
@@5:	ret
; GET_HEX_DIGIT: the next character as a digit value (0-9, then letters from 10).
GET_HEX_DIGIT:	call	GET_CHAR
	sub	al, 30h
	cmp	al, 9
	jbe	@@1
	sub	al, 27h
@@1:	ret
; TEN: the word 10, GET_NUMBER's multiplier.
TEN	dw	10
; GET_NUMBER: a decimal number from the command line in BX; carry set when there is
; none or it overflows (but 65536 gives 0, which for /P is no limit).
GET_NUMBER:	xor	bx, bx
	call	GET_CHAR
	cmp	al, 30h
	jb	@@5
	cmp	al, 39h
	ja	@@5
@@1:	and	ax, 0Fh
	xchg	ax, bx
	mul	word ptr cs:TEN
	jb	@@5
	add	bx, ax
	jb	@@3
	call	GET_CHAR
	cmp	al, 30h
	jb	@@2
	cmp	al, 39h
	jbe	@@1
@@2:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah
	clc
	jmp	@@7
@@3:	call	GET_CHAR
	cmp	al, 30h
	jb	@@6
	cmp	al, 39h
	ja	@@6
@@4:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah
@@5:	stc
	jmp	@@7
@@6:	cmp	bx, 0
	jne	@@4
@@7:	ret
; NEXT_CMDLINE_CHAR: the command-line lexer. Returns the next character in AL with its
; class in AH: 1 separator (carry set), 2 file-name character (ZF set), 3 end of field (',',
; ';' which also sets END_OF_INPUT, or a line end outside TLINK.CFG not after '+'). Options
; met on the way ('/', the switch character, or '-' after a separator; /m /s /x /l /i /n /c
; /d /e /3 /t /b /v /Txx /D /C /Z2 /L /P /A /ye /yx /o /o#xx; letters case-sensitive) are
; acted on and skipped. In the object and library fields /o, /o-, /v+, /v- give a marker
; name: FFh then 1, 2, 3 or 4; after /o the text up to a separator, or a '(...)' list, stays
; in it. '.' sets and '\' clears NAME_HAS_EXTENSION. Fatal for a bad character or an unknown
; option; /h /H /? show the usage (SHOW_SYNTAX).
NEXT_CMDLINE_CHAR:	push	bx
@@1:	mov	al, byte ptr ds:[AFTER_SEPARATOR]
	mov	byte ptr ds:[PREV_AFTER_SEPARATOR], al
	mov	byte ptr ds:[AFTER_SEPARATOR], 0FFh
	call	GET_CHAR
	cmp	word ptr ds:[OVERLAY_TOKEN_PENDING], 0
	jne	@@10
	cmp	word ptr ds:[DEBUG_TOKEN_PENDING], 0
	jne	@@8
	cmp	al, byte ptr ds:[SWITCH_CHAR]
	jne	@@2
	mov	ah, 1
	jmp	@@27
@@2:	sub	bh, bh
	mov	bl, al
	mov	ah, byte ptr cs:OPTION_CHAR_CLASS[bx]
	cmp	ah, 0
	jne	@@3
	jmp	@@81
@@3:	cmp	ah, 2
	jae	@@4
	jmp	@@21
@@4:	jbe	@@5
	jmp	@@17
@@5:	mov	byte ptr ds:[LINE_CONTINUED], 0
	cmp	al, 2Eh
	jne	@@6
	jmp	@@19
@@6:	cmp	al, 5Ch
	jne	@@7
	jmp	@@20
@@7:	cmp	ah, 2
	pop	bx
	ret
@@8:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah
	mov	bx, word ptr ds:[DEBUG_TOKEN_PENDING]
	cmp	bh, 0
	jne	@@9
	mov	al, bl
	mov	ah, 2
	mov	bh, 1
	mov	word ptr ds:[DEBUG_TOKEN_PENDING], bx
	jmp	@@7
@@9:	mov	ah, 1
	mov	word ptr ds:[DEBUG_TOKEN_PENDING], 0
	jmp	@@7
@@10:	mov	bx, word ptr ds:[OVERLAY_TOKEN_PENDING]
	cmp	bh, 0
	je	@@12
	mov	byte ptr ds:[IN_OVERLAY_PARENS], 0
	cmp	al, 28h
	jne	@@11
	mov	byte ptr ds:[IN_OVERLAY_PARENS], 1
@@11:	mov	byte ptr ds:[PUSHED_BACK_CHAR], al
	mov	ah, bh
	mov	bh, 0
	mov	word ptr ds:[OVERLAY_TOKEN_PENDING], bx
@@12:	mov	al, ah
	sub	bh, bh
	mov	bl, al
	mov	ah, byte ptr cs:OPTION_CHAR_CLASS[bx]
	cmp	byte ptr ds:[IN_OVERLAY_PARENS], 1
	jne	@@13
	mov	ah, 1
	cmp	al, 29h
	je	@@15
	jmp	@@14
@@13:	cmp	ah, 1
	je	@@15
	cmp	ah, 3
	je	@@15
@@14:	mov	ah, 2
	jmp	@@7
@@15:	cmp	al, 2Bh
	jne	@@16
	mov	byte ptr ds:[PUSHED_BACK_CHAR], al
@@16:	mov	word ptr ds:[OVERLAY_TOKEN_PENDING], 0
	jmp	@@7
@@17:	cmp	al, 3Bh
	je	@@18
	jmp	@@7
@@18:	mov	byte ptr ds:[END_OF_INPUT], 1
	jmp	@@7
@@19:	mov	byte ptr ds:[NAME_HAS_EXTENSION], 1
	jmp	@@7
@@20:	mov	byte ptr ds:[NAME_HAS_EXTENSION], 0
	jmp	@@7
@@21:	cmp	al, 2Fh
	je	@@27
	cmp	al, 2Dh
	jne	@@22
	cmp	byte ptr ds:[PREV_AFTER_SEPARATOR], 1
	je	@@27
	mov	ah, 2
	jmp	@@5
@@22:	mov	byte ptr ds:[AFTER_SEPARATOR], 1
	cmp	al, 2Bh
	je	@@26
	cmp	al, 0Ah
	je	@@23
	jmp	@@7
@@23:	cmp	byte ptr ds:[CONFIG_FILE_STATE], 1
	jne	@@24
	jmp	@@7
@@24:	cmp	byte ptr ds:[LINE_CONTINUED], 1
	jne	@@25
	jmp	@@7
@@25:	mov	al, 2Ch
	mov	ah, 3
	jmp	@@7
@@26:	mov	byte ptr ds:[LINE_CONTINUED], 1
	jmp	@@7
@@27:	call	GET_CHAR
	push	ax
	mov	byte ptr ds:[LINE_CONTINUED], 0
	cmp	ah, 6Fh
	jne	@@28
	jmp	@@92
@@28:	cmp	ah, 76h
	jne	@@29
	jmp	@@82
@@29:	cmp	ah, 79h
	jne	@@30
	jmp	@@78
@@30:	cmp	ah, 54h
	jne	@@31
	jmp	@@65
@@31:	cmp	ah, 44h
	jne	@@32
	jmp	@@75
@@32:	cmp	ah, 43h
	jne	@@33
	jmp	@@87
@@33:	cmp	ah, 5Ah
	jne	@@34
	jmp	@@90
@@34:	cmp	ah, 4Ch
	jne	@@35
	jmp	@@98
@@35:	cmp	ah, 50h
	jne	@@36
	jmp	@@101
@@36:	cmp	ah, 41h
	jne	@@37
	jmp	@@105
@@37:	call	GET_CHAR
	xor	bh, bh
	mov	bl, al
	cmp	byte ptr cs:OPTION_CHAR_CLASS[bx], 2
	je	@@37
	mov	byte ptr ds:[PUSHED_BACK_CHAR], al
	pop	cx
	xor	ax, ax
	mov	bx, 1
	cmp	ch, 6Dh
	jne	@@38
	jmp	@@54
@@38:	cmp	ch, 76h
	je	@@49
	cmp	ch, 63h
	je	@@50
	cmp	ch, 69h
	je	@@51
	cmp	ch, 6Ch
	je	@@52
	cmp	ch, 78h
	je	@@53
	cmp	ch, 73h
	jne	@@39
	jmp	@@55
@@39:	cmp	ch, 64h
	jne	@@40
	jmp	@@56
@@40:	cmp	ch, 62h
	jne	@@41
	jmp	@@57
@@41:	cmp	ch, 33h
	jne	@@42
	jmp	@@58
@@42:	cmp	ch, 65h
	jne	@@43
	jmp	@@59
@@43:	cmp	ch, 6Eh
	je	@@48
	cmp	ch, 74h
	jne	@@44
	jmp	@@71
@@44:	cmp	ch, 56h
	jne	@@45
	jmp	@@72
@@45:	cmp	ch, 68h
	jne	@@46
	jmp	@@108
@@46:	cmp	ch, 48h
	jne	@@47
	jmp	@@108
@@47:	cmp	ch, 3Fh
	je	@@108
	jmp	@@80
@@48:	mov	byte ptr ds:[NO_DEFAULT_LIBRARIES], bl
	jmp	@@1
@@49:	mov	byte ptr ds:[FULL_DEBUG_OPTION], 1
	jmp	@@1
@@50:	mov	byte ptr ds:[CASE_SENSITIVE], bl
	jmp	@@1
@@51:	mov	byte ptr ds:[INIT_ALL_SEGMENTS], bl
	jmp	@@1
@@52:	mov	byte ptr ds:[MAP_LINE_NUMBERS], bl
	jmp	@@1
@@53:	mov	byte ptr ds:[MAP_FILE_WANTED], al
	mov	byte ptr ds:[MAP_LINE_NUMBERS], al
	mov	byte ptr ds:[MAP_PUBLICS_WANTED], al
	mov	byte ptr ds:[MAP_DETAILED_SEGMENTS], al
	jmp	@@1
@@54:	mov	byte ptr ds:[MAP_FILE_WANTED], bl
	mov	byte ptr ds:[MAP_PUBLICS_WANTED], bl
	jmp	@@1
@@55:	mov	byte ptr ds:[MAP_FILE_WANTED], bl
	mov	byte ptr ds:[MAP_PUBLICS_WANTED], bl
	mov	byte ptr ds:[MAP_DETAILED_SEGMENTS], bl
	jmp	@@1
@@56:	mov	byte ptr ds:[WARN_DUPLICATE_SYMBOLS], bl
	jmp	@@1
@@57:	mov	word ptr ds:[MODULE_CACHE_ENABLED], ax
	jmp	@@1
@@58:	mov	byte ptr ds:[USE32_PROCESSING], bl
	jmp	@@1
@@59:	mov	byte ptr ds:[NO_EXT_DICTIONARY], bl
	jmp	@@1
@@60:	call	GET_CHAR
	cmp	al, 2Bh
	je	@@61
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah
	call	GET_NUMBER
	jb	@@61
	mov	word ptr ds:[EXT_MEMORY_ENABLED], bx
	jmp	@@1
@@61:	mov	word ptr ds:[EXT_MEMORY_ENABLED], -1
	jmp	@@1
@@62:	call	GET_CHAR
	cmp	al, 2Bh
	je	@@63
	cmp	al, 2Dh
	je	@@64
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah
@@63:	mov	byte ptr ds:[EMS_ENABLED], 1
	jmp	@@1
@@64:	mov	byte ptr ds:[EMS_ENABLED], 0
	jmp	@@1
@@65:	pop	cx
	mov	bx, 1
	call	GET_CHAR
	cmp	al, 64h
	je	@@66
	cmp	al, 77h
	je	@@67
	cmp	al, 6Fh
	je	@@68
	cmp	al, 62h
	je	@@69
	jmp	@@80
@@66:	mov	byte ptr ds:[OUTPUT_PLATFORM], 1
	jmp	@@70
@@67:	mov	byte ptr ds:[OUTPUT_PLATFORM], 2
	jmp	@@70
@@68:	mov	byte ptr ds:[OUTPUT_PLATFORM], 3
	jmp	@@70
@@69:	mov	byte ptr ds:[OUTPUT_PLATFORM], 4
@@70:	call	GET_CHAR
	cmp	al, 63h
	je	@@71
	cmp	al, 65h
	je	@@73
	cmp	al, 64h
	je	@@74
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah
	jmp	@@1
@@71:	mov	byte ptr ds:[OUTPUT_PLATFORM], 1
	mov	byte ptr ds:[OUTPUT_FILE_KIND], 1
	mov	ax, 6F63h
	mov	bl, 6Dh
	call	SET_OUTPUT_EXT
	jmp	@@1
@@72:	mov	byte ptr ds:[NE_SEGMENT_ALIGNMENT+2], 1
	jmp	@@1
@@73:	mov	byte ptr ds:[OUTPUT_FILE_KIND], 2
	jmp	@@1
@@74:	mov	byte ptr ds:[OUTPUT_FILE_KIND], 3
	mov	ax, 6C64h
	mov	bl, 6Ch
	call	SET_OUTPUT_EXT
	jmp	@@1
@@75:	pop	cx
	mov	bx, 1
	call	GET_CHAR
	cmp	al, 2Bh
	je	@@76
	cmp	al, 2Dh
	je	@@77
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah
@@76:	mov	byte ptr ds:[HONOR_DOSSEG], bl
	jmp	@@1
@@77:	mov	byte ptr ds:[HONOR_DOSSEG], bh
	jmp	@@1
@@78:	pop	cx
	call	GET_CHAR
	cmp	al, 78h
	jne	@@79
	jmp	@@60
@@79:	cmp	al, 65h
	jne	@@80
	jmp	@@62
@@80:	xor	ax, ax
	push	ax
	mov	ax, M_UNKNOWN_OPTION
	push	ax
	call	FATAL
@@81:	xor	ax, ax
	push	ax
	mov	ax, M_BAD_PARAM_CHAR
	push	ax
	call	FATAL
@@82:	call	GET_CHAR
	cmp	al, 2Dh
	je	@@84
	cmp	al, 2Bh
	je	@@83
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah
	jmp	@@37
@@83:	mov	bx, 3
	jmp	@@85
@@84:	mov	bx, 4
@@85:	cmp	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 1
	je	@@86
	pop	cx
	jmp	@@1
@@86:	mov	word ptr ds:[DEBUG_TOKEN_PENDING], bx
	pop	cx
	jmp	@@96
@@87:	pop	cx
	call	GET_CHAR
	cmp	al, 2Dh
	je	@@89
	cmp	al, 2Bh
	je	@@88
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah
@@88:	mov	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 1
	jmp	@@1
@@89:	mov	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0
	jmp	@@1
@@90:	pop	cx
	call	GET_CHAR
	cmp	al, 32h
	je	@@91
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah
	jmp	@@1
@@91:	mov	byte ptr ds:[OPTION_Z2], 1
	jmp	@@1
@@92:	pop	cx
	call	GET_CHAR
	cmp	al, 23h
	je	@@97
	cmp	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 1
	jne	@@93
	cmp	al, 2Dh
	jne	@@94
	mov	bh, 2
	jmp	@@95
@@93:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah
	jmp	@@1
@@94:	or	byte ptr ds:[OVERLAYS_ENABLED], 1
	mov	bh, 1
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah
@@95:	mov	bl, 1
	mov	word ptr ds:[OVERLAY_TOKEN_PENDING], bx
@@96:	mov	al, 0FFh
	mov	ah, 2
	dec	word ptr ds:[OUTPUT_NAME_KNOWN+1]
	mov	byte ptr ds:[NAME_HAS_EXTENSION], 1
	jmp	@@7
@@97:	call	GET_HEX_DIGIT
	mov	cl, 4
	shl	ax, cl
	mov	bl, al
	call	GET_HEX_DIGIT
	add	al, bl
	mov	ah, al
	mov	al, 0CDh
	mov	word ptr ds:[OVERLAY_INT_INSTRUCTION], ax
	jmp	@@1
@@98:	pop	cx
	mov	cx, 80h
	mov	ax, cx
	call	ALLOC_NEAR_BYTES
	mov	word ptr ds:[LIB_SEARCH_PATHS], di
	dec	cx
	push	ds
	pop	es
@@99:	call	GET_CHAR
	push	ds
	pop	es
	xor	bx, bx
	mov	bl, al
	cmp	byte ptr cs:OPTION_CHAR_CLASS[bx], 1
	je	@@100
	stosb
	loop	@@99
@@100:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah
	xor	ax, ax
	stosb
	mov	word ptr ds:[TABLE_ALLOC_PTR], di
	jmp	@@1
@@101:	pop	cx
	call	GET_CHAR
	cmp	al, 2Dh
	je	@@102
	cmp	al, 3Dh
	je	@@103
	cmp	al, 3Ah
	je	@@103
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 1
	jmp	@@1
@@102:	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 0
	jmp	@@1
@@103:	call	GET_NUMBER
	jb	@@104
	mov	word ptr ds:[PACK_CODE_LIMIT], bx
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 1
	jmp	@@1
@@104:	xor	ax, ax
	push	ax
	mov	ax, M_BAD_PACK_SIZE
	push	ax
	call	ERROR
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 0
	jmp	@@1
@@105:	pop	cx
	call	GET_CHAR
	cmp	al, 3Dh
	je	@@106
	cmp	al, 3Ah
	jne	@@107
@@106:	call	GET_NUMBER
	jb	@@107
	mov	word ptr ds:[NE_SEGMENT_ALIGNMENT], bx
	jmp	@@1
@@107:	xor	ax, ax
	push	ax
	mov	ax, M_BAD_ALIGN_SIZE
	push	ax
	call	ERROR
	jmp	@@1
@@108:	jmp	SHOW_SYNTAX
; OPTION_CHAR_CLASS: the class of each character of the command line and TLINK.CFG, as NEXT_CMDLINE_CHAR gives it: 0 not
; allowed, 1 a separator or the mark of an option, 2 part of a file name, 3 the end of a field; then the name 'tlink.cfg'.
OPTION_CHAR_CLASS	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 1, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0
	db	1, 2, 0, 2, 2, 2, 2, 2, 2, 2, 0, 1, 3, 1, 2, 1
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 0, 0, 0, 0
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 2, 0, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 2, 2, 0
	db	'tlink.cfg', 0
; READ_FIELD: one comma-separated command field into a list of name records (DI = the
; list head, OBJ_FILE_LIST to DEF_FILE_LIST; SI = CS address of the default extension; BX = a list whose first
; name, up to its '.', is used when the field is empty, or 0). While CONFIG_FILE_STATE is
; FFh (TLINK.CFG not found yet, so it looks again on each call) it first looks for TLINK.CFG
; (LOCATE_FILE, then the program's directory on DOS 3+) and opens it as the response input.
; Opens '@file' response files (not nested), adds the default extension to names without
; one, counts names in FIELD_NAME_COUNT. Returns BL = 1 when an extension was added. Called
; five times by GET_OPTIONS.
READ_FIELD:	push	bp
	mov	bp, sp
	sub	sp, 8Ah
	mov	word ptr [bp+RC_DEFAULT_LIST], bx
	mov	word ptr [bp+RC_DEFAULT_EXT], si
	mov	byte ptr [bp+RC_EXT_ADDED], 0
	mov	word ptr [bp+RC_LIST_TAIL], di
	mov	word ptr ds:[OUTPUT_NAME_KNOWN+1], 0
	cmp	byte ptr ds:[CONFIG_FILE_STATE], 0FFh
	je	@@1
	jmp	@@4
@@1:	push	cs
	mov	ax, offset OPTION_CHAR_CLASS+80h
	push	ax
	call	LOCATE_FILE
	jb	@@2
	push	ss
	lea	ax, [bp+RC_CFG_PATH]
	push	ax
	push	cs
	mov	ax, offset OPTION_CHAR_CLASS+80h
	push	ax
	call	far ptr STRING_COPY
	jmp	@@3
@@2:	mov	ah, 30h
	int	21h
	cmp	al, 3
	jb	@@4
	call	FIND_PROGRAM_PATH
	jb	@@4
	push	ss
	lea	cx, [bp+RC_CFG_PATH]
	push	cx
	push	ss
	push	cx
	push	dx
	push	ax
	call	far ptr STRING_COPY
	call	far ptr STRING_LENGTH
	push	ss
	pop	es
	lea	di, [bp+RC_CFG_PATH]
	add	di, ax
	mov	cx, ax
	mov	al, 5Ch
	std
	repne	scasb
	cld
	jne	@@4
	add	di, 2
	push	ds
	push	cs
	pop	ds
	mov	si, offset OPTION_CHAR_CLASS+80h
	mov	cx, 0Ah
	rep	movsb
	xor	ax, ax
	stosb
	pop	ds
	push	ss
	lea	ax, [bp+RC_CFG_PATH]
	push	ax
	call	LOCATE_FILE
	jb	@@4
@@3:	mov	byte ptr ds:[CONFIG_FILE_STATE], 1
	push	ds
	push	ss
	pop	ds
	lea	dx, [bp+RC_CFG_PATH]
	mov	ax, 3D00h
	call	OPEN_INPUT
	pop	ds
	mov	word ptr ds:[RESPONSE_FILE_HANDLE], ax
	mov	byte ptr ds:[END_OF_INPUT], 0
	mov	byte ptr ds:[AFTER_SEPARATOR], 1
@@4:	mov	byte ptr ds:[NAME_HAS_EXTENSION], 0
@@5:	call	NEXT_CMDLINE_CHAR
	jb	@@5
	lahf
	je	@@6
	cmp	word ptr [bp+RC_DEFAULT_LIST], 0
	jne	@@6
	jmp	@@16
@@6:	push	ax
	mov	ax, 64h
	call	ALLOC_NEAR_BYTES
	pop	ax
	push	ds
	pop	es
	mov	bx, di
	cmp	al, 40h
	je	@@7
	mov	bx, word ptr [bp+RC_LIST_TAIL]
	mov	word ptr [bx], di
	mov	word ptr [bp+RC_LIST_TAIL], di
	push	ax
	xor	ax, ax
	stosw
	pop	ax
	mov	bx, di
@@7:	sahf
	je	@@11
	mov	si, word ptr [bp+RC_DEFAULT_LIST]
@@8:	cmp	byte ptr [si+2], 0FFh
	jne	@@9
	mov	si, word ptr [si]
	or	si, si
	jne	@@8
@@9:	inc	si
	inc	si
@@10:	lodsb
	stosb
	cmp	al, 2Eh
	jne	@@10
	cmp	byte ptr [si], 2Eh
	je	@@10
	cmp	byte ptr [si], 5Ch
	je	@@10
	mov	word ptr ds:[TABLE_ALLOC_PTR], di
	mov	word ptr [bp+RC_DEFAULT_LIST], 0
	jmp	@@14
@@11:	mov	word ptr [bp+RC_DEFAULT_LIST], 0
@@12:	stosb
	push	es
	call	NEXT_CMDLINE_CHAR
	pop	es
	je	@@12
	xor	al, al
	stosb
	cmp	byte ptr [bx], 40h
	jne	@@13
	cmp	word ptr ds:[RESPONSE_FILE_HANDLE], -1
	jne	@@13
	mov	word ptr ds:[TABLE_ALLOC_PTR], bx
	lea	dx, [bx+1]
	mov	ax, 3D00h
	call	OPEN_INPUT
	mov	word ptr ds:[RESPONSE_FILE_HANDLE], ax
	mov	byte ptr ds:[END_OF_INPUT], 0
	mov	al, 1
	mov	byte ptr ds:[AFTER_SEPARATOR], al
	jmp	@@4
@@13:	cmp	byte ptr ds:[NAME_HAS_EXTENSION], 1
	je	@@15
@@14:	dec	di
	mov	cx, 4
	mov	si, word ptr [bp+RC_DEFAULT_EXT]
	push	ds
	push	cs
	pop	ds
	rep	movsb
	pop	ds
	xor	al, al
	stosb
	mov	byte ptr [bp+RC_EXT_ADDED], 1
@@15:	inc	word ptr ds:[OUTPUT_NAME_KNOWN+1]
	mov	word ptr ds:[TABLE_ALLOC_PTR], di
	cmp	ah, 2
	jae	@@16
	jmp	@@4
@@16:	mov	bl, byte ptr [bp+RC_EXT_ADDED]
	mov	sp, bp
	pop	bp
	ret
; GET_OPTIONS: the option defaults (/P on with 2000h, /A 200h, the switch character), points
; DATA_SEGMENT_PTR at DATA_SEGMENT, then the five command fields with READ_FIELD: object
; files (.obj; no names -> SHOW_SYNTAX), output (.exe, .com or .dll; default name from the
; first object file), map (.map; default from the output name), libraries (.lib) and the .def
; file. TLINK.CFG and '@' response files are read as part of these fields.
GET_OPTIONS:	mov	di, 17Eh
	mov	cx, 29h
	xor	ax, ax
	push	ds
	pop	es
	rep	stosb
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 1
	mov	word ptr ds:[PACK_CODE_LIMIT], 2000h
	mov	word ptr ds:[NE_SEGMENT_ALIGNMENT], 200h
	mov	word ptr ds:[DATA_SEGMENT_PTR], offset DATA_SEGMENT
	mov	word ptr ds:[DATA_SEGMENT_PTR+2], seg DATA_SEGMENT
	mov	al, 2Fh
	mov	byte ptr ds:[SWITCH_CHAR], al
	xor	ax, ax
	mov	word ptr ds:[OVERLAY_TOKEN_PENDING], ax
	mov	word ptr ds:[DEBUG_TOKEN_PENDING], ax
	mov	byte ptr ds:[END_OF_INPUT], al
	dec	ax
	mov	byte ptr ds:[PREV_AFTER_SEPARATOR], al
	mov	byte ptr ds:[AFTER_SEPARATOR], al
	mov	word ptr ds:[CMDLINE_INDEX], 1
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 1
	mov	si, offset EXT_OBJ
	mov	di, OBJ_FILE_LIST
	xor	bx, bx
	call	READ_FIELD
	cmp	word ptr ds:[OUTPUT_NAME_KNOWN+1], 0
	je	SHOW_SYNTAX
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 0
	mov	si, offset EXT_COM
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1
	je	@@1
	mov	si, offset EXT_DLL
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3
	je	@@1
	mov	si, offset EXT_EXE
@@1:	mov	di, OUTPUT_NAME_LIST
	mov	bx, word ptr ds:[OBJ_FILE_LIST]
	call	READ_FIELD
	mov	byte ptr ds:[OUTPUT_EXT_DEFAULTED], bl
	mov	byte ptr ds:[OUTPUT_NAME_KNOWN], 1
	mov	si, offset EXT_MAP
	mov	di, MAP_NAME_LIST
	mov	bx, word ptr ds:[OUTPUT_NAME_LIST]
	call	READ_FIELD
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 1
	mov	si, offset EXT_LIB
	mov	di, LIBRARY_LIST
	xor	bx, bx
	call	READ_FIELD
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 0
	mov	si, offset EXT_DEF
	mov	di, DEF_FILE_LIST
	xor	bx, bx
	call	READ_FIELD
	ret
; SHOW_SYNTAX: print TLINK's usage text and end (END_FAILED); for /h, /H, /? and when the
; command gives no object file.
SHOW_SYNTAX:	call	BEGIN_CONSOLE_COPY
	call	PUT_INLINE
	db	3Bh, 'Syntax: TLINK objfiles, exefile, mapfile, libfiles, deffile'
	call	END_LINE
	call	PUT_INLINE
	db	26h, '@xxxx indicates use response file xxxx'
	call	END_LINE
	call	PUT_INLINE
	db	38h, '/m  Map file with publics         /x  No map file at all'
	call	END_LINE
	call	PUT_INLINE
	db	41h, '/i  Initialize all segments       /l  Include source line numbers'
	call	END_LINE
	call	PUT_INLINE
	db	3Eh, '/L  Specify library search paths  /s  Detailed map of segments'
	call	END_LINE
	call	PUT_INLINE
	db	4Ch, '/n  No default libraries          /d  Warn if duplicate symbols in libraries'
	call	END_LINE
	call	PUT_INLINE
	db	3Eh, '/c  Case significant in symbols   /3  Enable 32-bit processing'
	call	END_LINE
	call	PUT_INLINE
	db	45h, '/o  Overlay switch                /v  Full symbolic debug information'
	call	END_LINE
	call	PUT_INLINE
	db	47h, '/P[=NNNNN]  Pack code segments    /A=NNNN  Set NewExe segment alignment'
	call	END_LINE
	call	PUT_INLINE
	db	3Eh, '/ye Expanded memory swapping      /yx Extended memory swapping'
	call	END_LINE
	call	PUT_INLINE
	db	1Eh, '/e  Ignore Extended Dictionary'
	call	END_LINE
	call	PUT_INLINE
	db	22h, '/t  Create COM file (same as /Tdc)'
	call	END_LINE
	call	PUT_INLINE
	db	26h, '/C  Case sensitive exports and imports'
	call	END_LINE
	call	PUT_INLINE
	db	1Eh, '/Txx  Specify output file type'
	call	END_LINE
	call	PUT_INLINE
	db	'!', 9, '       /Tdx  DOS image (default)'
	call	END_LINE
	call	PUT_INLINE
	db	1Bh, 9, '       /Twx  Windows image'
	call	END_LINE
	call	PUT_INLINE
	db	39h, '                (third letter can be c=COM, e=EXE, d=DLL)'
	call	END_LINE
	mov	word ptr ds:[OUTPUT_POINTER], di
	call	END_CONSOLE
	mov	ax, 0
	push	ax
	call	END_FAILED
EXTENSIONS	label	byte
EXT_OBJ	db	'.obj'
EXT_EXE	db	'.exe'
EXT_DLL	db	'.dll'
EXT_MAP	db	'.map'
EXT_LIB	db	'.lib'
EXT_DEF	db	'.def'
EXT_COM	db	'.com'
CODE_END
	end
