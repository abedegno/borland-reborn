; DEFFILE.ASM: the module definition file (.DEF), and what comes from it: exports, imports, ordinals, the entry table and
; the tables of names of a new executable.
	include	LINKER.INC

DEF_TOKEN_END	equ	DEF_TOKEN_TEXT+80h	; a word or string of the .DEF file must end before this
DEF_KEYWORD_UPPER	equ	DEF_TOKEN_END	; the copy of a word in upper case
CODE_ATTRIBUTES_GIVEN	equ	CODE_ATTRIBUTES+2	; the groups of attributes that the CODE statement gave
NEW_EXPORT_RECORD	equ	NEW_EXPORT_NAME-2	; the DEF_EXPORT_REC of the line being read
NEW_IMPORT_RECORD	equ	NEW_EXPORT_PARAM_WORDS+1	; the DEF_IMPORT_REC of the line being read
EXPORT_NAME_BUFFER	equ	714h	; a name for the names tables, with its ordinal (was MODULE_COVERAGE_COUNT+4)
TOKEN_END	equ	0
TOKEN_NEWLINE	equ	1
TOKEN_WORD	equ	2
TOKEN_STRING	equ	3
TOKEN_NUMBER	equ	4
TOKEN_PUNCT	equ	5	; the character in AH
TOKEN_KEYWORD	equ	6
TOKEN_NODATA	equ	1Ah
TOKEN_RESIDENTNAME	equ	25h
RDF_EXPORT_COUNT	equ	-2	; exports read (DEF_EXPORTS); EXPORT_COUNT
RDF_ORDINAL_COUNT	equ	-4	; exports given an ordinal with @; subtracted to give UNNUMBERED_EXPORT_COUNT
RDF_KEYWORD_COUNT	equ	-6	; keywords after the current CODE or DATA statement; none is a syntax error
RDF_EXETYPE	equ	-8	; byte: the EXETYPE keyword's value, 0 = none; DEF_TARGET_OS, 1 by default
BET_BUNDLE_HEAD	equ	-2	; entry-table offset of the current bundle's count byte (NEW_BUNDLE), counted up by ADD_FIXED_ENTRY/ADD_MOVABLE_ENTRY
BET_EXPORT_INDEX	equ	-4	; offset in the sorted export list
BET_BUNDLE_SEGMENT	equ	-6	; segment number of the current fixed bundle (NEW_BUNDLE), compared by SAME_BUNDLE
BET_ENTRY_OFFSET	equ	-8	; offset of the entry point: SY_OFFSET, or 0 for a segment; written by ADD_FIXED_ENTRY/ADD_MOVABLE_ENTRY
BET_ENTRY_SEGMENT	equ	-0Ah	; NE segment number of the entry, GE_NUMBER
BET_SYMBOL_SEGMENT	equ	-0Ch	; segment entry of the public symbol, SY_SEGMENT
BET_ENTRY_FLAGS	equ	-0Eh	; entry flag byte as a word: 1 exported, |2 shared data; AL for the entry
BET_NEXT_ORDINAL	equ	-10h	; the next ordinal to give an entry; SKIP_ORDINALS_BUNDLE skips unused ordinals
BET_ENTRY_MOVABLE	equ	-12h	; byte: 1 when the entry's segment is movable (bit 0 of GE_NE_FLAGS)
BET_BUNDLE_KIND	equ	-14h	; byte: the current bundle's kind: FFh none/skip, 0 fixed, 1 movable (SKIP_ORDINALS_BUNDLE)
AO_ORDINAL_BITMAP	equ	-2	; offset of the used-ordinal bit map in the export list pool (EXPORT_LIST_SEG), for TEST_/SET_ORDINAL_BIT and FIND_FREE_ORDINAL
DO_ORDINAL	equ	4	; argument: the duplicated ordinal, passed on to WARNING as its argument
FE_SEGMENT	equ	-2	; NE segment number of the frame, GE_NUMBER
FE_OFFSET	equ	-4	; CX on entry: the address looked for
FE_BUNDLE	equ	-6	; entry-table offset of the bundle being searched
FE_FIRST_ORDINAL	equ	-8	; ordinal of the current bundle's first entry, from 1; the result is computed from it
FE_MOVABLE	equ	-0Ah	; byte: FFh when the frame is movable (bit 0 of GE_NE_FLAGS), else 0

RES_LATE	equ	4	; argument of RESOLVE_EXPORT_SYMBOLS: 0 in the call before PROCESS_MODULES, 1 in the one after it
SCA_SEGMENT	equ	4	; argument of SEGMENT_CODE_ATTRIBUTES: segment entry
SAM_SEGMENT_1	equ	4	; arguments of SAME_CODE_ATTRIBUTES: two segment entries
SAM_SEGMENT_2	equ	6
SAM_ATTRIBUTES	equ	-2	; the attributes of the first

CODE_BEGIN
WORD_10	dw	10
WORD_16	dw	16
DEF_SECTIONS	dw	25, DEF_NAME
	dw	20, DEF_LIBRARY
	dw	9, DEF_DESCRIPTION
	dw	14, DEF_EXETYPE
	dw	7, DEF_CODE
	dw	8, DEF_DATA
	dw	38, DEF_SEGMENTS
	dw	17, DEF_HEAPSIZE
	dw	41, DEF_STACKSIZE
	dw	15, DEF_EXPORTS
	dw	18, DEF_IMPORTS
	dw	42, DEF_STUB
	dw	32, DEF_PROTMODE
	dw	36, DEF_REALMODE
; HEX_VALUE: AL as a hex digit's value; carry set when it is not one.
HEX_VALUE:	cmp	al, 30h
	jb	@@4
	cmp	al, 39h
	ja	@@1
	sub	al, 30h
	jmp	@@3
@@1:	cmp	al, 41h
	jb	@@4
	cmp	al, 46h
	ja	@@2
	sub	al, 37h
	jmp	@@3
@@2:	cmp	al, 61h
	jb	@@4
	cmp	al, 66h
	ja	@@4
	sub	al, 57h
@@3:	xor	ah, ah
	clc
	jmp	@@5
@@4:	stc
@@5:	ret
; DEF_POOL: a far-heap pool (NEWBLOCK) of CX bytes for the list at BX, with its first CX bytes
; counted as used (PL_FREE = PL_LIMIT = CX), so that offset 0 is never an entry.
DEF_POOL:	push	ds
	lea	ax, [bx+PL_SEG]
	push	ax
	mov	word ptr [bx+PL_FREE], cx
	mov	word ptr [bx], cx
	push	cx
	call	far ptr NEWBLOCK
	ret
; DEF_INIT: the pools for the .DEF file's names, exports, imports and segments.
DEF_INIT:	push	bx
	push	cx
	push	di
	nop
	xor	ax, ax
	mov	word ptr ds:[EXPORT_LIST_TAIL], ax
	mov	bx, DEF_RECORD_POOL_SEG-4
	mov	cx, 2
	call	DEF_POOL
	mov	bx, DEF_NAME_POOL_SEG-4
	mov	cx, 2
	call	DEF_POOL
	cld
	push	ds
	pop	es
	call	DEF_BUFFER_RESET
	call	CLEAR_DEF_HASH
	mov	ax, 0
	nop
	pop	di
	pop	cx
	pop	bx
	ret
; OUTPUT_FILE_NAME: the output file's name, as a .DEF name entry: the description when a .DEF
; file gives none.
OUTPUT_FILE_NAME:	push	bx
	push	si
	push	di
	push	ds
	mov	di, word ptr ds:[OUTPUT_NAME_LIST]
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]
	mov	es, word ptr es:[bx]
	add	di, 2
	xor	ax, ax
	mov	cx, 0FFFFh
	cld
	repne	scasb
	neg	cx
	sub	cx, 2
	sub	di, 2
@@1:	cmp	byte ptr es:[di], 5Ch
	je	@@2
	cmp	byte ptr es:[di], 3Ah
	je	@@2
	dec	di
	loop	@@1
@@2:	inc	di
	mov	si, di
	push	es
	pop	ds
	mov	es, word ptr TABLES_SEGMENT
	mov	di, DEF_TOKEN_TEXT+1
@@3:	lodsb
	or	al, al
	je	@@5
	cmp	al, 61h
	jb	@@4
	cmp	al, 7Ah
	ja	@@4
	sub	al, 20h
@@4:	stosb
	jmp	@@3
@@5:	pop	ds
	mov	ax, di
	mov	bx, DEF_TOKEN_TEXT+1
	sub	ax, bx
	dec	bx
	mov	byte ptr [bx], al
	call	DEF_FIND_OR_ADD_NAME
	mov	word ptr ds:[FILE_MODULE_NAME], bx
	mov	ax, bx
	pop	di
	pop	si
	pop	bx
	ret
; DEFAULT_MODULE_NAME: the module name when the .DEF file gives none: the file name (FILE_MODULE_NAME, or
; OUTPUT_FILE_NAME) without its extension, in DEF_TOKEN_TEXT.
DEFAULT_MODULE_NAME:	push	bx
	push	cx
	push	si
	push	di
	mov	si, word ptr ds:[FILE_MODULE_NAME]
	or	si, si
	jne	@@1
	call	OUTPUT_FILE_NAME
	mov	si, ax
@@1:	push	ds
	push	ds
	pop	es
	mov	di, DEF_TOKEN_TEXT+1
	mov	ds, word ptr ds:[DEF_NAME_POOL_SEG]
	xor	ax, ax
	lodsb
	mov	cx, ax
	jcxz	@@3
@@2:	lodsb
	cmp	al, 2Eh
	je	@@3
	stosb
	loop	@@2
@@3:	pop	ds
	mov	ax, di
	mov	bx, DEF_TOKEN_TEXT+1
	sub	ax, bx
	dec	bx
	mov	byte ptr [bx], al
	call	DEF_FIND_OR_ADD_NAME
	mov	ax, bx
	pop	di
	pop	si
	pop	cx
	pop	bx
	ret
; DEF_FILL_DEFAULTS: after the .DEF file, fill in what it left out: the description (DESCRIPTION_ENTRY),
; the module name (DEF_NAME_ENTRY), and the program's kind.
DEF_FILL_DEFAULTS:	cmp	word ptr ds:[DESCRIPTION_ENTRY], 0
	jne	@@1
	call	OUTPUT_FILE_NAME
	mov	word ptr ds:[DESCRIPTION_ENTRY], ax
@@1:	cmp	word ptr ds:[DEF_NAME_ENTRY], 0
	jne	@@2
	call	DEFAULT_MODULE_NAME
	mov	word ptr ds:[DEF_NAME_ENTRY], ax
@@2:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@5
	mov	al, 2
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2
	je	@@4
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 4
	jne	@@3
	mov	al, 5
	jmp	@@4
@@3:	mov	al, 1
@@4:	mov	byte ptr ds:[DEF_TARGET_OS], al
	jmp	@@7
@@5:	cmp	byte ptr ds:[DEF_TARGET_OS], 2
	je	@@6
	mov	byte ptr ds:[OUTPUT_PLATFORM], 3
	jmp	@@7
@@6:	mov	byte ptr ds:[OUTPUT_PLATFORM], 2
@@7:	cmp	byte ptr ds:[DEF_MODULE_KIND], 0
	jne	@@9
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3
	je	@@8
	mov	byte ptr ds:[DEF_MODULE_KIND], 1
	jmp	@@9
@@8:	and	word ptr ds:[NE_PROGRAM_FLAGS], -3
	or	word ptr ds:[NE_PROGRAM_FLAGS], 8000h
	or	word ptr ds:[DATA_ATTRIBUTES], 2
@@9:	ret
; DEF_TOKEN: the next token of the .DEF file (DEF_LEXER). A word is looked up as a keyword
; (FIND_DEF_KEYWORD: AL = 6 + its index, BX = its entry + 2); a word that is not one, or a
; quoted string, is entered in the .DEF names (DEF_FIND_OR_ADD_NAME), BX = its name entry. Line ends
; (token 1) are returned.
DEF_TOKEN:	push	es
	push	di
	push	ds
	pop	es
	call	DEF_LEXER
	cmp	al, TOKEN_STRING
	je	@@1
	cmp	al, TOKEN_WORD
	jne	@@2
	call	FIND_DEF_KEYWORD
	jae	@@2
@@1:	push	ax
	call	DEF_FIND_OR_ADD_NAME
	pop	ax
@@2:	pop	di
	pop	es
	ret
; COPY_KEYWORD_UPPER: copy the counted string at SI to DEF_KEYWORD_UPPER in upper case; SI
; then points to the copy (just past the count byte when the string is empty). For
; FIND_DEF_KEYWORD.
COPY_KEYWORD_UPPER:	push	ax
	push	cx
	push	di
	push	es
	xor	ax, ax
	lodsb
	mov	cx, ax
	jcxz	@@3
	push	ds
	pop	es
	mov	di, DEF_KEYWORD_UPPER
	stosb
@@1:	lodsb
	cmp	al, 61h
	jb	@@2
	cmp	al, 7Ah
	ja	@@2
	sub	al, 20h
@@2:	stosb
	loop	@@1
	mov	si, DEF_KEYWORD_UPPER
@@3:	pop	es
	pop	di
	pop	cx
	pop	ax
	ret
; READ_DEF_FILE: read the .DEF file section by section; a syntax error comes back here
; (the stack saved in [DEF_ERROR_SP]).
READ_DEF_FILE:	push	bp
	mov	bp, sp
	sub	sp, 0Ah
	push	ds
	push	si
	push	di
	mov	word ptr [bp+RDF_EXPORT_COUNT], 0
	mov	word ptr [bp+RDF_ORDINAL_COUNT], 0
	mov	byte ptr [bp+RDF_EXETYPE], 0
	mov	word ptr ds:[DEF_ERROR_SP], sp
	mov	word ptr ds:[DEF_FILE_HANDLE], bx
	xor	ax, ax
	mov	word ptr ds:[DEF_SEGMENT_LIST_TAIL], ax
	mov	word ptr ds:[IMPORT_LIST_TAIL], ax
; DEF_NEXT_SECTION: read the next token and dispatch it.
DEF_NEXT_SECTION:	call	DEF_TOKEN
; DEF_DISPATCH: the token in AL starts a statement: end of file, an empty line, or a keyword
; looked up in DEF_SECTIONS.
DEF_DISPATCH:	push	ds
	pop	es
	cmp	al, TOKEN_END
	je	DEF_END_OF_FILE
	cmp	al, TOKEN_NEWLINE
	je	DEF_NEXT_SECTION
	cmp	al, TOKEN_KEYWORD
	jb	DEF_SYNTAX_ERROR
	push	es
	push	cs
	pop	es
	mov	di, offset DEF_SECTIONS
	mov	cx, 0Eh
@@1:	scasw
	je	@@2
	inc	di
	inc	di
	loop	@@1
	pop	es
	jmp	DEF_SYNTAX_ERROR
@@2:	pop	es
	jmp	word ptr cs:[di]
; DEF_SYNTAX_ERROR: leave the .DEF reader (DEF_ERROR_EXIT) with message 13 (M_DEF_SYNTAX,
; "Syntax error"), which TAKE_DEFINITION_FILE makes fatal.
DEF_SYNTAX_ERROR:	mov	ax, M_DEF_SYNTAX
; DEF_ERROR_EXIT, DEF_RETURN: leave the .DEF reader (stack from DEF_ERROR_SP) with the error in
; AX and the line number in CX (DEF_LINE_NUMBER), or with none.
DEF_ERROR_EXIT:	mov	cx, word ptr ds:[DEF_LINE_NUMBER]
	mov	sp, word ptr ds:[DEF_ERROR_SP]
	jmp	DEF_RETURN
; DEF_END_OF_FILE: end of the .DEF file: DEF_MODULE_KIND minus 1 (now 0 library or none, 1
; application), the export counts, the program flags (NE_PROGRAM_FLAGS) from DATA or by default
; from the module kind, and the application type (EXETYPE, 1 by default).
DEF_END_OF_FILE:	mov	bx, DEF_MODULE_KIND
	cmp	byte ptr [bx], 0
	je	@@1
	dec	byte ptr [bx]
@@1:	mov	ax, word ptr [bp+RDF_EXPORT_COUNT]
	mov	word ptr ds:[EXPORT_COUNT], ax
	sub	ax, word ptr [bp+RDF_ORDINAL_COUNT]
	mov	word ptr ds:[UNNUMBERED_EXPORT_COUNT], ax
	xor	ax, ax
	test	word ptr ds:[DATA_ATTRIBUTES_GIVEN], 10h
	jne	@@3
	mov	si, 2
	cmp	byte ptr ds:[DEF_MODULE_KIND], 1
	je	@@2
	mov	si, 1
@@2:	or	ax, si
@@3:	test	word ptr ds:[DATA_ATTRIBUTES], 20h
	je	@@4
	or	ax, 2
	jmp	@@5
@@4:	test	word ptr ds:[DATA_ATTRIBUTES], 10h
	je	@@5
	or	ax, 1
@@5:	mov	word ptr ds:[NE_PROGRAM_FLAGS], ax
	mov	al, byte ptr [bp+RDF_EXETYPE]
	cmp	al, 0
	jne	@@6
	mov	al, 1
@@6:	mov	byte ptr ds:[DEF_TARGET_OS], al
	xor	ax, ax
; DEF_RETURN: leave the .DEF reader (AX the error, 0 for none).
DEF_RETURN:	pop	di
	pop	si
	pop	ds
	mov	sp, bp
	pop	bp
	ret
; DEF_READ: the next 800h bytes of the .DEF file into DEF_FILE_BUFFER.
DEF_READ:	mov	dx, DEF_FILE_BUFFER
	mov	cx, 800h
	mov	bx, word ptr ds:[DEF_FILE_HANDLE]
	mov	ah, 3Fh
	call	DOS_CALL
	cmp	ax, 0FFFFh
	je	@@2
	mov	si, DEF_FILE_BUFFER
	or	ax, ax
	jne	@@1
	mov	ax, 1
	mov	byte ptr [si], 1Ah
@@1:	mov	word ptr ds:[DEF_BUFFER_POS], si
	add	ax, si
	mov	word ptr ds:[DEF_BUFFER_END], ax
	ret
@@2:	mov	ax, M_DEF_READ_ERROR
	jmp	DEF_ERROR_EXIT

; the lexer's handler for each character class (below)
DEF_CLASS_HANDLERS	dw	DEF_CLASS_BAD, DEF_CLASS_SPACE, DEF_CLASS_EOF, DEF_CLASS_NEWLINE, DEF_CLASS_NUMBER
	dw	DEF_CLASS_WORD, DEF_CLASS_PUNCT, DEF_CLASS_QUOTED, DEF_CLASS_COMMENT
DEF_CHAR_CLASSES	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 6, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0
	db	2, 0Ch, 0Eh, 0Ch, 0Ah, 0Ch, 0Ch, 0Eh, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch
	db	8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 0Ch, 10h, 0Ch, 0Ch, 0Ch, 0Ah
	db	0Ch, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah
	db	0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ch, 0Ch, 0Ch, 0Ch, 0Ah
	db	0Ch, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah
	db	0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch
; DEF_LEXER: one token of the .DEF file, by the class of its first character
; (DEF_CHAR_CLASSES, DEF_CLASS_HANDLERS).
DEF_LEXER:	mov	si, word ptr ds:[DEF_BUFFER_POS]
; DEF_LEXER_NEXT: the next character, refilling the buffer when it is used up.
DEF_LEXER_NEXT:	cmp	si, word ptr ds:[DEF_BUFFER_END]
	jb	@@1
	call	DEF_READ
@@1:	lodsb
	xor	ah, ah
	mov	bx, ax
	cmp	bx, 80h
	jae	DEF_SYNTAX_ERROR
	mov	bl, byte ptr cs:DEF_CHAR_CLASSES[bx]
	xor	bh, bh
	jmp	word ptr cs:DEF_CLASS_HANDLERS[bx]
; DEF_CLASS_BAD .. DEF_CLASS_QUOTED: the lexer's handlers by character class (DEF_CLASS_HANDLERS):
; a bad character, end of file (token 0), a line end (token 1, counted in [DEF_LINE_NUMBER]), white
; space, punctuation (token 5), a comment to the end of the line, a number, a word, a
; quoted string.
DEF_CLASS_BAD:	jmp	DEF_SYNTAX_ERROR
; DEF_CLASS_EOF: end of file: token 0.
DEF_CLASS_EOF:	mov	ax, 0
	mov	word ptr ds:[DEF_BUFFER_POS], si
	ret
; DEF_CLASS_NEWLINE: end of line: token 1 (counts the line).
DEF_CLASS_NEWLINE:	inc	word ptr ds:[DEF_LINE_NUMBER]
	mov	ax, 1
	mov	word ptr ds:[DEF_BUFFER_POS], si
	ret
; DEF_CLASS_SPACE: white space, skipped.
DEF_CLASS_SPACE:	jmp	DEF_LEXER_NEXT
; DEF_CLASS_PUNCT: a punctuation character: token 5 with the character in AH ('@' followed by a word character starts a word, otherwise it is the '@' token, the ordinal mark).
DEF_CLASS_PUNCT:	cmp	al, 40h
	je	@@2
@@1:	mov	ah, al
	mov	al, 5
	mov	word ptr ds:[DEF_BUFFER_POS], si
	ret
@@2:	push	ax
	cmp	si, word ptr ds:[DEF_BUFFER_END]
	jb	@@3
	call	DEF_READ
@@3:	lodsb
	xor	ah, ah
	mov	di, ax
	dec	si
	pop	ax
	cmp	byte ptr cs:DEF_CHAR_CLASSES[di], 0Ah
	jne	@@1
	jmp	DEF_CLASS_WORD
; DEF_CLASS_COMMENT: ';' to the end of the line, skipped.
DEF_CLASS_COMMENT:	cmp	si, word ptr ds:[DEF_BUFFER_END]
	jb	@@1
	call	DEF_READ
@@1:	lodsb
	cmp	al, 0Ah
	je	DEF_CLASS_NEWLINE
	cmp	al, 1Ah
	je	DEF_CLASS_NEWLINE
	jmp	DEF_CLASS_COMMENT
; DEF_CLASS_NUMBER: a number (decimal, or hex after 0x): token 4, value in BX; over 16 bits is a
; syntax error. bug (seen by running): after a leading 0 the next digit is counted
; twice: HEAPSIZE 012 gives 112.
DEF_CLASS_NUMBER:	xor	bx, bx
	cmp	al, 30h
	jne	@@2
	push	bx
	cmp	si, word ptr ds:[DEF_BUFFER_END]
	jb	@@1
	call	DEF_READ
@@1:	lodsb
	pop	bx
	cmp	al, 78h
	je	@@7
	cmp	al, 58h
	je	@@7
	xor	ah, ah
	mov	di, ax
	cmp	byte ptr cs:DEF_CHAR_CLASSES[di], 8
	jne	@@5
	dec	si
@@2:	xor	bx, bx
@@3:	and	ax, 0Fh
	xchg	ax, bx
	mul	word ptr cs:WORD_10
	jb	@@6
	add	bx, ax
	jb	@@6
	push	bx
	cmp	si, word ptr ds:[DEF_BUFFER_END]
	jb	@@4
	call	DEF_READ
@@4:	lodsb
	pop	bx
	xor	ah, ah
	mov	di, ax
	cmp	byte ptr cs:DEF_CHAR_CLASSES[di], 8
	je	@@3
@@5:	dec	si
	mov	al, 4
	mov	word ptr ds:[DEF_BUFFER_POS], si
	ret
@@6:	jmp	DEF_SYNTAX_ERROR
@@7:	cmp	si, word ptr ds:[DEF_BUFFER_END]
	jb	@@8
	call	DEF_READ
@@8:	lodsb
	call	HEX_VALUE
	jb	GOTO_DEF_SYNTAX_ERROR
	xor	bx, bx
@@9:	xchg	ax, bx
	mul	word ptr cs:WORD_16
	jb	GOTO_DEF_SYNTAX_ERROR
	add	bx, ax
	jb	GOTO_DEF_SYNTAX_ERROR
	push	bx
	cmp	si, word ptr ds:[DEF_BUFFER_END]
	jb	@@10
	call	DEF_READ
@@10:	lodsb
	pop	bx
	call	HEX_VALUE
	jae	@@9
	dec	si
	mov	al, 4
	mov	word ptr ds:[DEF_BUFFER_POS], si
	ret
; GOTO_DEF_SYNTAX_ERROR: DEF_SYNTAX_ERROR, for a jump from further away.
GOTO_DEF_SYNTAX_ERROR:	jmp	DEF_SYNTAX_ERROR
; DEF_CLASS_WORD: a word, gathered in DEF_TOKEN_TEXT: token 2.
DEF_CLASS_WORD:	mov	di, DEF_TOKEN_TEXT+1
@@1:	cmp	di, DEF_TOKEN_END
	jae	GOTO_DEF_SYNTAX_ERROR
	stosb
	cmp	si, word ptr ds:[DEF_BUFFER_END]
	jb	@@2
	call	DEF_READ
@@2:	lodsb
	xor	ah, ah
	mov	bx, ax
	cmp	byte ptr cs:DEF_CHAR_CLASSES[bx], 0Ah
	je	@@1
	cmp	byte ptr cs:DEF_CHAR_CLASSES[bx], 8
	je	@@1
	cmp	al, 40h
	je	@@1
	mov	bx, DEF_TOKEN_TEXT
	sub	di, bx
	dec	di
	mov	ax, di
	mov	byte ptr [bx], al
	dec	si
	mov	word ptr ds:[DEF_BUFFER_POS], si
	mov	al, 2
	ret
; DEF_CLASS_QUOTED: a quoted string, gathered in DEF_TOKEN_TEXT: token 3.
DEF_CLASS_QUOTED:	mov	di, DEF_TOKEN_TEXT+1
	cmp	si, word ptr ds:[DEF_BUFFER_END]
	jb	@@1
	call	DEF_READ
@@1:	lodsb
	jmp	@@4
@@2:	cmp	di, DEF_TOKEN_END
	jae	@@5
	stosb
	cmp	si, word ptr ds:[DEF_BUFFER_END]
	jb	@@3
	call	DEF_READ
@@3:	lodsb
@@4:	cmp	al, 27h
	je	@@6
	cmp	al, 22h
	je	@@6
	xor	ah, ah
	mov	bx, ax
	cmp	byte ptr cs:DEF_CHAR_CLASSES[bx], 4
	je	@@5
	cmp	byte ptr cs:DEF_CHAR_CLASSES[bx], 6
	jne	@@2
@@5:	jmp	DEF_SYNTAX_ERROR
@@6:	inc	si
	mov	bx, DEF_TOKEN_TEXT
	sub	di, bx
	dec	di
	mov	ax, di
	mov	byte ptr [bx], al
	dec	si
	mov	word ptr ds:[DEF_BUFFER_POS], si
	mov	al, 3
	ret
DEF_KEYWORDS	dw	offset DEF_KEYWORD_NAMES, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+6, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0Bh, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+10h, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+1Ch, 7, 100h, 100h
	dw	offset DEF_KEYWORD_NAMES+28h, 8, 1, 3
	dw	offset DEF_KEYWORD_NAMES+2Dh, 5, 4, 0
	dw	offset DEF_KEYWORD_NAMES+39h, 5, 4, 4
	dw	offset DEF_KEYWORD_NAMES+45h, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+4Dh, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+55h, 7, 80h, 0
	dw	offset DEF_KEYWORD_NAMES+5Bh, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+64h, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+6Ch, 4, 8, 8
	dw	offset DEF_KEYWORD_NAMES+71h, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+79h, 7, 1, 0
	dw	offset DEF_KEYWORD_NAMES+84h, 7, 80h, 80h
	dw	offset DEF_KEYWORD_NAMES+8Ch, 7, 80h, 80h
	dw	offset DEF_KEYWORD_NAMES+95h, 2, 30h, 30h
	dw	offset DEF_KEYWORD_NAMES+9Eh, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0A3h, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0AAh, 7, 100h, 0
	dw	offset DEF_KEYWORD_NAMES+0B9h, 2, 30h, 0
	dw	offset DEF_KEYWORD_NAMES+0BEh, 7, 2, 0
	dw	offset DEF_KEYWORD_NAMES+0C8h, 8, 1, 1
	dw	offset DEF_KEYWORD_NAMES+0CCh, 7, 1, 1
	dw	offset DEF_KEYWORD_NAMES+0D4h, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0DDh, 6, 40h, 0
	dw	offset DEF_KEYWORD_NAMES+0F0h, 4, 200h, 200h
	dw	offset DEF_KEYWORD_NAMES+0E6h, 6, 40h, 40h
	dw	offset DEF_KEYWORD_NAMES+0F5h, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0FEh, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+10Bh, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+114h, 7, 2, 2
	dw	offset DEF_KEYWORD_NAMES+11Bh, 2, 30h, 10h
	dw	offset DEF_KEYWORD_NAMES+122h, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+12Ch, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+131h, 8, 1, 2
DEF_KEYWORD_NAMES	db	5, 'CLASS'
	db	4, 'CODE'
	db	4, 'DATA'
	db	0Bh, 'DESCRIPTION'
	db	0Bh, 'DISCARDABLE'
	db	4, 'DOS4'
	db	0Bh, 'EXECUTEONLY'
	db	0Bh, 'EXECUTEREAD'
	db	7, 'EXETYPE'
	db	7, 'EXPORTS'
	db	5, 'FIXED'
	db	8, 'HEAPSIZE'
	db	7, 'IMPORTS'
	db	4, 'IOPL'
	db	7, 'LIBRARY'
	db	0Ah, 'LOADONCALL'
	db	7, 'MOVABLE'
	db	8, 'MOVEABLE'
	db	8, 'MULTIPLE'
	db	4, 'NAME'
	db	6, 'NODATA'
	db	0Eh, 'NONDISCARDABLE'
	db	4, 'NONE'
	db	9, 'NONSHARED'
	db	3, 'OS2'
	db	7, 'PRELOAD'
	db	8, 'PROTMODE'
	db	8, 'READONLY'
	db	9, 'READWRITE'
	db	4, 'REAL'
	db	8, 'REALMODE'
	db	0Ch, 'RESIDENTNAME'
	db	8, 'SEGMENTS'
	db	6, 'SHARED'
	db	6, 'SINGLE'
	db	9, 'STACKSIZE'
	db	4, 'STUB'
	db	7, 'WINDOWS'
; FIND_DEF_KEYWORD: look the counted word at BX up in the .DEF keyword table (25h entries of
; 8 bytes at DEF_KEYWORDS), ignoring case. Found: carry clear, AX = 6 + its index (the token),
; BX = the entry + 2 (KW_* fields). Not found: carry set, AX and BX unchanged.
FIND_DEF_KEYWORD:	push	ax
	mov	dx, bx
	mov	al, byte ptr [bx]
	xor	ah, ah
	push	cs
	pop	es
	mov	bx, offset DEF_KEYWORDS
	mov	cx, 26h
@@1:	mov	di, word ptr es:[bx]
	cmp	al, byte ptr es:[di]
	je	@@4
@@2:	add	bx, 8
	loop	@@1
	mov	bx, dx
	pop	ax
	push	ds
	pop	es
	stc
	ret
@@3:	mov	si, dx
	call	COPY_KEYWORD_UPPER
	inc	si
	pop	di
	push	cx
	mov	cx, ax
	repe	cmpsb
	pop	cx
	jne	@@2
	jmp	@@5
@@4:	inc	di
	push	di
	push	cx
	mov	si, dx
	inc	si
	mov	cx, ax
	repe	cmpsb
	pop	cx
	jne	@@3
	add	sp, 2
@@5:	add	sp, 2
	lea	ax, [bx+2]
	sub	bx, offset DEF_KEYWORDS
	shr	bx, 1
	shr	bx, 1
	shr	bx, 1
	add	bx, 6
	xchg	ax, bx
	push	ds
	pop	es
	clc
	ret
; CLEAR_DEF_HASH: clear the .DEF reader's hash table (100h words at DEF_HASH_TABLE).
CLEAR_DEF_HASH:	mov	di, DEF_HASH_TABLE
	mov	cx, 100h
	xor	ax, ax
	rep	stosw
	ret
; DEF_BUFFER_RESET: empty the .DEF file's buffer (DEF_BUFFER_POS and DEF_BUFFER_END at BX) and start at line 1.
DEF_BUFFER_RESET:	mov	word ptr ds:[DEF_BUFFER_POS], bx
	mov	word ptr ds:[DEF_BUFFER_END], bx
	mov	word ptr ds:[DEF_LINE_NUMBER], 1
	ret
; DEF_ADD_NAME: a copy of the name at BX (CX bytes) in the .DEF names' pool (DEF_NAME_POOL_SEG), with a
; zero link word in front; returns it in BX.
DEF_ADD_NAME:	mov	dx, cx
	add	dx, 3
	mov	di, dx
	push	di
	mov	di, DEF_NAME_POOL_SEG-4
	call	ALLOC_FROM_POOL
	jae	@@1
	call	FAIL_TABLE_LIMIT
@@1:	xor	ax, ax
	stosw
	mov	si, bx
	mov	bx, di
	mov	al, cl
	stosb
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	push	ds
	pop	es
	ret
; DEF_FIND_OR_ADD_NAME: look up the counted name at BX in the .DEF name table (hash buckets,
; 100h words at DEF_HASH_TABLE, chained by the link word in front of each name) and add it
; (DEF_ADD_NAME) when it is not there; returns BX = its name entry in DEF_NAME_POOL_SEG.
DEF_FIND_OR_ADD_NAME:	mov	al, byte ptr [bx]
	xor	ah, ah
	inc	bx
	push	ax
	mov	cx, ax
	mov	si, bx
	xor	dx, dx
	jcxz	@@2
@@1:	lodsb
	xor	dl, al
	add	dx, cx
	rol	dx, 1
	rol	dx, 1
	rol	dx, 1
	loop	@@1
@@2:	pop	cx
	and	dx, 1FEh
	mov	si, dx
	add	si, DEF_HASH_TABLE
	mov	dx, word ptr [si]
	and	dx, dx
	jne	@@3
	push	si
	call	DEF_ADD_NAME
	pop	si
	mov	word ptr [si], bx
	ret
@@3:	xchg	bx, dx
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]
@@4:	cmp	cl, byte ptr es:[bx]
	je	@@6
	mov	ax, word ptr es:[bx-2]
@@5:	and	ax, ax
	je	@@7
	mov	bx, ax
	jmp	@@4
@@6:	lea	di, [bx+1]
	mov	si, dx
	mov	ax, cx
	repe	cmpsb
	mov	cx, ax
	mov	ax, word ptr es:[bx-2]
	jne	@@5
	push	ds
	pop	es
	ret
@@7:	push	es
	push	bx
	mov	bx, dx
	call	DEF_ADD_NAME
	pop	si
	pop	es
	mov	word ptr es:[si-2], bx
	push	ds
	pop	es
	ret
; DEF_LIBRARY: the LIBRARY statement (makes a DLL).
DEF_LIBRARY:	cmp	byte ptr ds:[DEF_MODULE_KIND], 0
	jne	GOTO_DEF_SYNTAX_ERROR2
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 2
	je	DEF_MODULE_NAME
	mov	byte ptr ds:[DEF_MODULE_KIND], 1
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 0
	jne	DEF_MODULE_NAME
	mov	byte ptr ds:[OUTPUT_FILE_KIND], 3
	push	ax
	push	bx
	mov	ax, 6C64h
	mov	bl, 6Ch
	call	SET_OUTPUT_EXT
	pop	bx
	pop	ax
	jmp	DEF_MODULE_NAME
; DEF_NAME, DEF_LIBRARY: the NAME and LIBRARY statements (the program's kind, DEF_MODULE_KIND; LIBRARY
; also makes the output a .DLL when no output kind was given), then an optional module name,
; and the line must end. One that disagrees with the output kind already chosen (NAME for a
; DLL, LIBRARY for an EXE) gives only the module name; after one that set the kind, another
; is a syntax error. The handlers of DEF_SECTIONS are keyed by token: a keyword's number plus 6.
DEF_NAME:	cmp	byte ptr ds:[DEF_MODULE_KIND], 0
	jne	GOTO_DEF_SYNTAX_ERROR2
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3
	je	DEF_MODULE_NAME
	mov	byte ptr ds:[DEF_MODULE_KIND], 2
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 0
	je	DEF_MODULE_NAME
	mov	byte ptr ds:[OUTPUT_FILE_KIND], 2
; DEF_MODULE_NAME: the module name after NAME or LIBRARY, if any.
DEF_MODULE_NAME:	call	DEF_TOKEN
	cmp	al, TOKEN_WORD
	jne	DEF_END_STATEMENT_AL
	mov	word ptr ds:[DEF_NAME_ENTRY], bx
; DEF_END_STATEMENT: the token after a statement must end the line (or the file).
DEF_END_STATEMENT:	call	DEF_TOKEN
; DEF_END_STATEMENT_AL: as DEF_END_STATEMENT, with the token already in AL.
DEF_END_STATEMENT_AL:	cmp	al, TOKEN_END
	je	@@1
	cmp	al, TOKEN_NEWLINE
	jne	GOTO_DEF_SYNTAX_ERROR2
	jmp	DEF_NEXT_SECTION
@@1:	jmp	DEF_DISPATCH
; GOTO_DEF_SYNTAX_ERROR2: DEF_SYNTAX_ERROR, for a short jump from nearby.
GOTO_DEF_SYNTAX_ERROR2:	jmp	DEF_SYNTAX_ERROR
; DEF_DESCRIPTION: the DESCRIPTION statement: a quoted string (DESCRIPTION_ENTRY).
DEF_DESCRIPTION:	call	DEF_TOKEN
	cmp	al, TOKEN_STRING
	jne	GOTO_DEF_SYNTAX_ERROR2
	mov	word ptr ds:[DESCRIPTION_ENTRY], bx
	jmp	DEF_END_STATEMENT
; DEF_EXETYPE: the EXETYPE statement: a keyword with the flag 8 (OS2, WINDOWS, DOS4).
DEF_EXETYPE:	call	DEF_TOKEN
	cmp	al, TOKEN_KEYWORD
	jb	GOTO_DEF_SYNTAX_ERROR2
	test	byte ptr cs:[bx], 8
	je	GOTO_DEF_SYNTAX_ERROR2
	mov	ax, word ptr cs:[bx+KW_VALUE]
	mov	byte ptr [bp+RDF_EXETYPE], al
	jmp	DEF_END_STATEMENT
; DEF_STUB: the STUB statement: the stub's file name (STUB_FILE_NAME).
DEF_STUB:	call	DEF_TOKEN
	cmp	al, TOKEN_WORD
	je	@@1
	cmp	al, TOKEN_STRING
	jne	GOTO_DEF_SYNTAX_ERROR2
@@1:	mov	word ptr ds:[STUB_FILE_NAME], bx
	jmp	DEF_END_STATEMENT
; DEF_PROTMODE, DEF_REALMODE: the PROTMODE and REALMODE statements (PROTMODE_FLAG).
DEF_PROTMODE:	mov	byte ptr ds:[PROTMODE_FLAG], 1
	jmp	DEF_END_STATEMENT
; DEF_REALMODE: the REALMODE statement.
DEF_REALMODE:	mov	byte ptr ds:[PROTMODE_FLAG], 0
	jmp	DEF_END_STATEMENT
; DEF_ATTRIBUTE_ERROR: leave the .DEF reader with message 16 ("Incompatible attribute"): an attribute of a group that
; the statement already gave.
DEF_ATTRIBUTE_ERROR:	mov	ax, M_DEF_BAD_ATTRIBUTE
	jmp	DEF_ERROR_EXIT
; DEF_CODE, DEF_DATA: the CODE and DATA statements: the default attributes of code (CODE_ATTRIBUTES)
; or data (DATA_ATTRIBUTES) segments, from the keywords that follow.
DEF_CODE:	mov	cl, 1
	mov	di, CODE_ATTRIBUTES
	mov	si, CODE_ATTRIBUTES_GIVEN
	jmp	DEF_SEGMENT_ATTRIBUTES
; DEF_DATA: the DATA statement.
DEF_DATA:	mov	cl, 2
	mov	di, DATA_ATTRIBUTES
	mov	si, DATA_ATTRIBUTES_GIVEN
; DEF_SEGMENT_ATTRIBUTES: (CODE, DATA) read the attribute keywords into [DI], noting the groups given in [SI].
DEF_SEGMENT_ATTRIBUTES:	xor	dx, dx
	mov	word ptr [bp+RDF_KEYWORD_COUNT], dx
@@1:	push	di
	push	cx
	push	dx
	push	si
	call	DEF_TOKEN
	pop	si
	pop	dx
	pop	cx
	pop	di
	cmp	al, TOKEN_END
	je	@@2
	cmp	al, TOKEN_NEWLINE
	je	@@2
	cmp	al, TOKEN_KEYWORD
	jb	GOTO_DEF_SYNTAX_ERROR2
	test	byte ptr cs:[bx], cl
	je	GOTO_DEF_SYNTAX_ERROR2
	mov	ax, word ptr cs:[bx+KW_GROUP]
	test	word ptr [si], ax
	jne	DEF_ATTRIBUTE_ERROR
	or	word ptr [si], ax
	not	ax
	and	dx, ax
	or	dx, word ptr cs:[bx+KW_VALUE]
	inc	word ptr [bp+RDF_KEYWORD_COUNT]
	jmp	@@1
@@2:	cmp	word ptr [bp+RDF_KEYWORD_COUNT], 0
	jne	@@3
	jmp	GOTO_DEF_SYNTAX_ERROR2
@@3:	mov	word ptr [di], dx
	jmp	DEF_NEXT_SECTION
; DEF_HEAPSIZE, DEF_STACKSIZE: the HEAPSIZE (DEF_HEAP_SIZE) and STACKSIZE (DEF_STACK_SIZE) statements: a
; number.
DEF_HEAPSIZE:	mov	di, DEF_HEAP_SIZE
	jmp	DEF_SIZE_VALUE
; DEF_STACKSIZE: the STACKSIZE statement.
DEF_STACKSIZE:	mov	di, DEF_STACK_SIZE
; DEF_SIZE_VALUE: (HEAPSIZE, STACKSIZE) a number into [DI].
DEF_SIZE_VALUE:	push	di
	call	DEF_TOKEN
	pop	di
	cmp	al, TOKEN_NUMBER
	jne	GOTO_DEF_SYNTAX_ERROR3
	mov	word ptr [di], bx
	jmp	DEF_END_STATEMENT
; GOTO_DEF_DISPATCH: DEF_DISPATCH, for a short jump from nearby.
GOTO_DEF_DISPATCH:	jmp	DEF_DISPATCH
; DEF_SEGMENTS: the SEGMENTS statement: one line per segment, a name and its attributes, until
; a keyword starts the next statement.
DEF_SEGMENTS:	call	DEF_TOKEN
	cmp	al, TOKEN_END
	je	GOTO_DEF_DISPATCH
	cmp	al, TOKEN_NEWLINE
	je	DEF_SEGMENTS
	cmp	al, TOKEN_KEYWORD
	jae	GOTO_DEF_DISPATCH
	cmp	al, TOKEN_WORD
	je	@@1
	cmp	al, TOKEN_STRING
	jne	GOTO_DEF_SYNTAX_ERROR3
@@1:	mov	di, 0Eh
	push	di
	mov	di, DEF_RECORD_POOL_SEG-4
	call	ALLOC_FROM_POOL
	jae	@@2
	call	FAIL_TABLE_LIMIT
@@2:	push	di
	mov	cx, 7
	xor	ax, ax
	rep	stosw
	pop	di
	mov	si, word ptr ds:[DEF_SEGMENT_LIST_TAIL]
	and	si, si
	jne	DEF_SEGMENT_LINK
	mov	word ptr ds:[DEF_SEGMENT_LIST], di
	jmp	DEF_SEGMENT_FIRST
; GOTO_DEF_SYNTAX_ERROR3: DEF_SYNTAX_ERROR, for a short jump from nearby.
GOTO_DEF_SYNTAX_ERROR3:	jmp	DEF_SYNTAX_ERROR
; DEF_SEGMENT_LINK: link the new SEGMENTS entry DI in the list, and read its class and attributes.
DEF_SEGMENT_LINK:	mov	word ptr es:[si], di
; DEF_SEGMENT_FIRST: (every SEGMENTS entry: DEF_SEGMENT_LINK falls through here; the first jumps here)
; the entry DI becomes the tail; store its name, the optional CLASS 'name', an optional number, and the
; attribute keywords as DSEG_ATTR_MASK/DSEG_ATTR_VALUE (two keywords of one group are an incompatible attribute; a
; keyword not allowed in SEGMENTS is a syntax error).
DEF_SEGMENT_FIRST:	mov	word ptr ds:[DEF_SEGMENT_LIST_TAIL], di
	mov	word ptr es:[di+DSEG_NAME], bx
	call	DEF_TOKEN
	cmp	al, TOKEN_KEYWORD
	jne	@@1
	call	DEF_TOKEN
	cmp	al, TOKEN_STRING
	jne	GOTO_DEF_SYNTAX_ERROR3
	mov	word ptr es:[di+DSEG_CLASS], bx
	call	DEF_TOKEN
@@1:	cmp	al, TOKEN_NUMBER
	jne	@@2
	mov	word ptr es:[di+DSEG_NUMBER], bx
	call	DEF_TOKEN
@@2:	xor	cx, cx
	xor	dx, dx
@@3:	cmp	al, TOKEN_END
	je	@@5
	cmp	al, TOKEN_NEWLINE
	je	@@5
	cmp	al, TOKEN_KEYWORD
	jb	GOTO_DEF_SYNTAX_ERROR3
	test	byte ptr cs:[bx], 4
	je	GOTO_DEF_SYNTAX_ERROR3
	mov	ax, word ptr cs:[bx+KW_GROUP]
	test	cx, ax
	je	@@4
	jmp	DEF_ATTRIBUTE_ERROR
@@4:	or	cx, ax
	not	ax
	and	dx, ax
	or	dx, word ptr cs:[bx+KW_VALUE]
	push	cx
	push	dx
	call	DEF_TOKEN
	pop	dx
	pop	cx
	jmp	@@3
@@5:	mov	word ptr es:[di+DSEG_ATTR_MASK], cx
	mov	word ptr es:[di+DSEG_ATTR_VALUE], dx
	jmp	DEF_SEGMENTS
; GOTO_DEF_DISPATCH2: DEF_DISPATCH, for a short jump from nearby.
GOTO_DEF_DISPATCH2:	jmp	DEF_DISPATCH
; GOTO_DEF_SYNTAX_ERROR4: DEF_SYNTAX_ERROR, for a short jump from nearby.
GOTO_DEF_SYNTAX_ERROR4:	jmp	DEF_SYNTAX_ERROR
; DEF_EXPORTS: the EXPORTS statement: one line per export, until a keyword starts the next
; statement. bug (read, not run): 256 parameter words are let through, and kept as 0.
DEF_EXPORTS:	call	DEF_TOKEN
@@1:	cmp	al, TOKEN_END
	je	GOTO_DEF_DISPATCH2
	cmp	al, TOKEN_NEWLINE
	je	DEF_EXPORTS
	cmp	al, TOKEN_KEYWORD
	jae	GOTO_DEF_DISPATCH2
	cmp	al, TOKEN_WORD
	jne	GOTO_DEF_SYNTAX_ERROR4
	mov	cx, 0Ah
	xor	ax, ax
	push	ds
	pop	es
	push	di
	mov	di, NEW_EXPORT_RECORD
	rep	stosb
	pop	di
	mov	word ptr ds:[NEW_EXPORT_NAME], bx
	or	byte ptr ds:[NEW_EXPORT_FLAGS], 2
	call	DEF_TOKEN
	cmp	al, TOKEN_PUNCT
	jne	@@2
	cmp	ah, 3Dh
	jne	@@3
	call	DEF_TOKEN
	cmp	al, TOKEN_WORD
	jne	GOTO_DEF_SYNTAX_ERROR4
	mov	word ptr ds:[NEW_EXPORT_INTERNAL], bx
	call	DEF_TOKEN
@@2:	cmp	al, TOKEN_PUNCT
	jne	@@4
@@3:	cmp	ah, 40h
	jne	GOTO_DEF_SYNTAX_ERROR4
	call	DEF_TOKEN
	cmp	al, TOKEN_NUMBER
	jne	GOTO_DEF_SYNTAX_ERROR4
	inc	word ptr [bp+RDF_ORDINAL_COUNT]
	mov	word ptr ds:[NEW_EXPORT_ORDINAL], bx
	or	byte ptr ds:[NEW_EXPORT_FLAGS], 80h
	call	DEF_TOKEN
@@4:	cmp	al, TOKEN_RESIDENTNAME
	jne	@@5
	or	byte ptr ds:[NEW_EXPORT_FLAGS], 40h
	call	DEF_TOKEN
@@5:	cmp	al, TOKEN_NODATA
	jne	@@6
	or	byte ptr ds:[NEW_EXPORT_FLAGS], 20h
	call	DEF_TOKEN
@@6:	cmp	al, TOKEN_NUMBER
	jne	@@7
	cmp	bx, 100h
	ja	@@14
	mov	byte ptr ds:[NEW_EXPORT_PARAM_WORDS], bl
	or	byte ptr ds:[NEW_EXPORT_FLAGS], 10h
	call	DEF_TOKEN
@@7:	push	ax
	cmp	word ptr ds:[NEW_EXPORT_INTERNAL], 0
	jne	@@8
	mov	ax, word ptr ds:[NEW_EXPORT_NAME]
	mov	word ptr ds:[NEW_EXPORT_INTERNAL], ax
@@8:	call	FIND_DUPLICATE_EXPORT
	or	ax, ax
	jne	@@13
	inc	word ptr [bp+RDF_EXPORT_COUNT]
	push	cx
	push	si
	mov	di, 0Ah
	push	di
	mov	di, DEF_RECORD_POOL_SEG-4
	call	ALLOC_FROM_POOL
	jae	@@9
	call	FAIL_TABLE_LIMIT
@@9:	push	di
	mov	cx, 5
	mov	si, NEW_EXPORT_RECORD
	rep	movsw
	pop	di
	mov	si, word ptr ds:[EXPORT_LIST_TAIL]
	and	si, si
	jne	@@10
	mov	word ptr ds:[EXPORT_LIST], di
	jmp	@@11
@@10:	mov	word ptr es:[si], di
@@11:	mov	word ptr ds:[EXPORT_LIST_TAIL], di
	pop	si
	pop	cx
@@12:	pop	ax
	jmp	@@1
@@13:	call	DEF_WARNING
	jmp	@@12
@@14:	jmp	DEF_SYNTAX_ERROR
; GOTO_DEF_DISPATCH3: DEF_DISPATCH, for a short jump from nearby.
GOTO_DEF_DISPATCH3:	jmp	DEF_DISPATCH
; DEF_IMPORTS: the IMPORTS statement: one line per import, until a keyword starts the next
; statement.
DEF_IMPORTS:	call	DEF_TOKEN
	cmp	al, TOKEN_END
	je	GOTO_DEF_DISPATCH3
	cmp	al, TOKEN_NEWLINE
	je	DEF_IMPORTS
	cmp	al, TOKEN_KEYWORD
	jae	GOTO_DEF_DISPATCH3
	cmp	al, TOKEN_WORD
	je	@@1
	jmp	@@7
@@1:	mov	cx, 0Ah
	xor	ax, ax
	push	ds
	pop	es
	push	di
	mov	di, NEW_IMPORT_RECORD
	rep	stosb
	pop	di
	push	bx
	call	DEF_TOKEN
	pop	dx
	cmp	al, TOKEN_PUNCT
	jne	@@2
	cmp	ah, 3Dh
	jne	@@2
	mov	word ptr ds:[IMPORT_INTERNAL_NAME], dx
	call	DEF_TOKEN
	cmp	al, TOKEN_WORD
	jne	@@7
	push	bx
	call	DEF_TOKEN
	pop	dx
@@2:	mov	word ptr ds:[DEF_IMPORT_MODULE], dx
	cmp	al, TOKEN_PUNCT
	jne	@@7
	cmp	ah, 2Eh
	jne	@@7
	call	DEF_TOKEN
	cmp	al, TOKEN_NUMBER
	je	@@3
	cmp	al, TOKEN_WORD
	jne	@@7
	mov	word ptr ds:[DEF_IMPORT_ENTRY], bx
	jmp	@@4
@@3:	cmp	word ptr ds:[IMPORT_INTERNAL_NAME], 0
	je	@@11
	mov	word ptr ds:[DEF_IMPORT_ORDINAL], bx
@@4:	cmp	word ptr ds:[IMPORT_INTERNAL_NAME], 0
	jne	@@5
	mov	ax, word ptr ds:[DEF_IMPORT_ENTRY]
	mov	word ptr ds:[IMPORT_INTERNAL_NAME], ax
@@5:	call	FIND_DUPLICATE_IMPORT
	or	ax, ax
	jne	@@12
	mov	di, 0Ah
	push	di
	mov	di, DEF_RECORD_POOL_SEG-4
	call	ALLOC_FROM_POOL
	jae	@@6
	call	FAIL_TABLE_LIMIT
@@6:	push	di
	mov	si, NEW_IMPORT_RECORD
	mov	cx, 5
	rep	movsw
	pop	di
	mov	si, word ptr ds:[IMPORT_LIST_TAIL]
	and	si, si
	jne	@@8
	mov	word ptr ds:[IMPORT_LIST], di
	jmp	@@9
@@7:	jmp	DEF_SYNTAX_ERROR
@@8:	mov	word ptr es:[si], di
@@9:	mov	word ptr ds:[IMPORT_LIST_TAIL], di
@@10:	call	DEF_TOKEN
	jmp	DEF_IMPORTS
@@11:	mov	ax, M_DEF_NO_INTERNAL_NAME
	jmp	DEF_ERROR_EXIT
@@12:	call	DEF_WARNING
	jmp	@@10
; DEF_WARNING: warning AX about the .DEF file (named in DEF_FILE_LIST).
DEF_WARNING:	push	bx
	push	si
	push	word ptr ds:[DEF_LINE_NUMBER]
	mov	si, word ptr ds:[DEF_FILE_LIST]
	add	si, 2
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]
	mov	ds, word ptr [bx]
	push	ds
	push	si
	mov	ds, word ptr TABLES_SEGMENT
	mov	bx, ax
	mov	ax, 6
	push	ax
	mov	ax, bx
	push	ax
	call	WARNING
	pop	si
	pop	bx
	ret
CREATE_RESIDENT_TABLE:	nop
	push	si
	push	di
	mov	di, RESIDENT_NAMES_SIZE-2
	call	SET_UP_POOL
	mov	si, word ptr ds:[DEF_NAME_ENTRY]
	xor	cx, cx
	push	bx
	push	dx
	xor	dx, dx
	xor	bx, bx
	call	ADD_RESIDENT_NAME
	pop	dx
	pop	bx
	mov	bx, word ptr ds:[EXPORT_LIST]
	jmp	@@4
@@1:	mov	bx, word ptr es:[bx]
	jmp	@@4
@@2:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	mov	si, word ptr es:[bx+EX_NAME]
	mov	cx, word ptr es:[bx+EX_ORDINAL]
	cmp	cx, -1
	je	@@1
	mov	al, byte ptr es:[bx+EX_FLAGS]
	test	al, 40h
	jne	@@3
	test	al, 80h
	jne	@@1
@@3:	mov	bx, word ptr es:[bx]
	push	bx
	push	dx
	xor	dx, dx
	mov	bx, ax
	call	ADD_RESIDENT_NAME
	pop	dx
	pop	bx
@@4:	or	bx, bx
	jne	@@2
	mov	di, 1
	push	di
	mov	di, RESIDENT_NAMES_SIZE-2
	call	ALLOC_FROM_POOL
	jae	@@5
	call	FAIL_TABLE_LIMIT
@@5:	mov	byte ptr es:[di], 0
	mov	cx, word ptr ds:[RESIDENT_NAMES_SIZE]
	pop	di
	pop	si
	nop
	ret
; BUILD_ENTRY_TABLE: the NE entry table (ENTRY_TABLE_SEG): the exports sorted by ordinal (ORDINAL_BELOW),
; in bundles of entries of one segment ([bp+BET_BUNDLE_KIND] the current bundle's kind, [bp+BET_BUNDLE_HEAD]
; its head), gaps skipped by SKIP_ORDINALS_BUNDLE, a repeated ordinal warned by DUPLICATE_ORDINAL. In real
; mode (PROTMODE_FLAG not 1) it then adds a movable entry for each public of a linked module in a movable
; segment (not absolute, imported or exported, SY_FLAGS & A2h), and one at offset 0 for each movable frame.
; Ends with a 0 word; AX = ENTRY_TABLE_SIZE. Internal errors 5 (export not resolved) and 7 (symbol
; without segment).
BUILD_ENTRY_TABLE:	push	bp
	mov	bp, sp
	sub	sp, 14h
	push	di
	push	si
	nop
	push	bx
	push	cx
	push	dx
	mov	byte ptr [bp+BET_BUNDLE_KIND], 0FFh
	mov	di, ENTRY_TABLE_SIZE-2
	call	SET_UP_POOL
	cmp	word ptr ds:[EXPORT_LIST_SEG], -1
	jne	@@1
	mov	di, EXPORT_LIST_END-2
	call	SET_UP_POOL
	jmp	@@2
@@1:	mov	word ptr ds:[EXPORT_LIST_END], 0
@@2:	mov	si, word ptr ds:[EXPORT_LIST]
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	jmp	@@6
@@3:	cmp	word ptr es:[si+EX_ORDINAL], -1
	je	@@5
	mov	di, 2
	push	di
	mov	di, EXPORT_LIST_END-2
	call	ALLOC_FROM_POOL
	jae	@@4
	call	FAIL_TABLE_LIMIT
@@4:	mov	word ptr es:[di], si
@@5:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	mov	si, word ptr es:[si]
@@6:	or	si, si
	jne	@@3
	push	bp
	mov	bp, offset ORDINAL_BELOW
	mov	cx, word ptr ds:[EXPORT_LIST_END]
	mov	es, word ptr ds:[EXPORT_LIST_SEG]
	call	SORT
	pop	bp
	xor	di, di
	mov	word ptr [bp+BET_EXPORT_INDEX], di
	mov	word ptr [bp+BET_NEXT_ORDINAL], 1
	jmp	@@19
@@7:	mov	ax, 7
	call	LINKER_FAULT
@@8:	push	word ptr es:[di+EX_ORDINAL]
	call	DUPLICATE_ORDINAL
	jmp	@@18
@@9:	mov	word ptr [bp+BET_ENTRY_FLAGS], 1
	mov	es, word ptr ds:[EXPORT_LIST_SEG]
	mov	di, word ptr es:[di]
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	cmp	word ptr es:[di+EX_ORDINAL], -1
	jne	@@10
	jmp	@@20
@@10:	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3
	jne	@@11
	test	byte ptr es:[di+EX_FLAGS], 20h
	jne	@@11
	or	word ptr [bp+BET_ENTRY_FLAGS], 2
@@11:	mov	bx, word ptr es:[di+EX_SYMBOL]
	mov	cx, word ptr es:[di+EX_ORDINAL]
	mov	dl, byte ptr es:[di+EX_FLAGS]
	sub	cx, word ptr [bp+BET_NEXT_ORDINAL]
	jb	@@8
	je	@@12
	call	SKIP_ORDINALS_BUNDLE
@@12:	test	dl, 1
	je	@@15
	cmp	bx, -1
	je	@@17
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]
	pop	bx
	mov	cx, word ptr es:[bx+SY_OFFSET]
	mov	word ptr [bp+BET_ENTRY_OFFSET], cx
	mov	bx, word ptr es:[bx]
	cmp	bx, -1
	je	@@7
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]
	cmp	byte ptr es:[bx+SD_ACBP], 0FFh
	je	@@18
	mov	dx, word ptr es:[bx]
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]
	mov	di, word ptr es:[bx]
	mov	es, word ptr ds:[GROUP_TABLE_SEG]
	mov	cx, word ptr es:[di+GE_NUMBER]
	mov	word ptr [bp+BET_ENTRY_SEGMENT], cx
	mov	byte ptr [bp+BET_ENTRY_MOVABLE], 0
	test	byte ptr es:[di+GE_NE_FLAGS], 1
	je	@@13
	inc	byte ptr [bp+BET_ENTRY_MOVABLE]
@@13:	call	SAME_BUNDLE
	jae	@@14
	call	NEW_BUNDLE
@@14:	mov	ax, word ptr [bp+BET_ENTRY_FLAGS]
	cmp	byte ptr [bp+BET_ENTRY_MOVABLE], 0
	je	@@16
	call	ADD_MOVABLE_ENTRY
	jmp	@@17
@@15:	jmp	INTERNAL_ERROR_5
@@16:	call	ADD_FIXED_ENTRY
@@17:	inc	word ptr [bp+BET_NEXT_ORDINAL]
@@18:	mov	di, word ptr [bp+BET_EXPORT_INDEX]
	add	di, 2
	mov	word ptr [bp+BET_EXPORT_INDEX], di
@@19:	cmp	di, word ptr ds:[EXPORT_LIST_END]
	jae	@@20
	jmp	@@9
@@20:	mov	word ptr ds:[EXPORT_LIST_END], 0
	cmp	byte ptr ds:[PROTMODE_FLAG], 1
	jne	@@21
	jmp	@@33
@@21:	push	bx
	push	si
	xor	di, di
	push	di
	mov	bx, SYMBOL_POOLS
@@22:	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]
	pop	di
	jmp	@@26
@@23:	push	bx
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]
	pop	di
	test	byte ptr es:[di+SY_FLAGS], SYF_EXPORTED or SYF_IMPORTED or SYF_ABSOLUTE
	jne	@@25
	mov	ax, word ptr es:[di+SY_OFFSET]
	mov	word ptr [bp+BET_ENTRY_OFFSET], ax
	mov	ax, word ptr es:[di]
	mov	word ptr [bp+BET_SYMBOL_SEGMENT], ax
	mov	bx, word ptr es:[di+SY_MODULE]
	cmp	bx, -1
	je	@@25
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]
	pop	bx
	cmp	word ptr es:[bx+MD_LINK_ORDER], 2
	jb	@@25
	mov	bx, word ptr [bp+BET_SYMBOL_SEGMENT]
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]
	mov	si, word ptr es:[bx]
	mov	es, word ptr ds:[GROUP_TABLE_SEG]
	mov	ax, word ptr es:[si+GE_NUMBER]
	mov	word ptr [bp+BET_ENTRY_SEGMENT], ax
	test	byte ptr es:[si+GE_NE_FLAGS], 1
	je	@@25
	cmp	byte ptr es:[si+1], 0
	je	@@25
	mov	byte ptr [bp+BET_ENTRY_MOVABLE], 1
	call	SAME_BUNDLE
	jae	@@24
	call	NEW_BUNDLE
@@24:	xor	ax, ax
	call	ADD_MOVABLE_ENTRY
@@25:	add	di, word ptr ds:[SYMBOL_ENTRY_SIZE]
	pop	bx
@@26:	cmp	di, word ptr [bx+PL_FREE]
	jae	@@27
	jmp	@@23
@@27:	cmp	bx, SYMBOL_POOLS+2*POOL_STEP
	ja	@@28
	add	bx, 8
	pop	di
	inc	di
	push	di
	jmp	@@22
@@28:	pop	si
	pop	bx
	xor	di, di
	jmp	@@32
@@29:	mov	es, word ptr ds:[GROUP_TABLE_SEG]
	test	byte ptr es:[di+GE_NE_FLAGS], 1
	je	@@31
	mov	ax, word ptr es:[di+GE_NUMBER]
	mov	word ptr [bp+BET_ENTRY_SEGMENT], ax
	mov	word ptr [bp+BET_ENTRY_OFFSET], 0
	mov	byte ptr [bp+BET_ENTRY_MOVABLE], 1
	call	SAME_BUNDLE
	jae	@@30
	call	NEW_BUNDLE
@@30:	xor	al, al
	call	ADD_MOVABLE_ENTRY
@@31:	add	di, 14h
@@32:	cmp	di, word ptr ds:[GROUP_TABLE_END]
	jb	@@29
@@33:	mov	di, 2
	push	di
	mov	di, ENTRY_TABLE_SIZE-2
	call	ALLOC_FROM_POOL
	jae	@@34
	call	FAIL_TABLE_LIMIT
@@34:	mov	word ptr es:[di], 0
	mov	ax, word ptr ds:[ENTRY_TABLE_SIZE]
	pop	dx
	pop	cx
	pop	bx
	nop
	pop	si
	pop	di
	mov	sp, bp
	pop	bp
	ret
; MOVABLE_FLAG: AL = 1 when SI has the movable bit (80h).
MOVABLE_FLAG:	xor	al, al
	and	si, 80h
	je	@@1
	inc	al
@@1:	ret
; SAME_BUNDLE: carry clear when the next entry ([bp+BET_ENTRY_MOVABLE], segment [bp+BET_ENTRY_SEGMENT]) fits the current
; bundle.
SAME_BUNDLE:	push	di
	mov	al, byte ptr [bp+BET_BUNDLE_KIND]
	cmp	al, 0FFh
	je	@@1
	mov	di, word ptr [bp+BET_BUNDLE_HEAD]
	mov	es, word ptr ds:[ENTRY_TABLE_SEG]
	cmp	byte ptr es:[di], 0FFh
	je	@@1
	cmp	al, byte ptr [bp+BET_ENTRY_MOVABLE]
	jne	@@1
	or	al, al
	jne	@@2
	mov	ax, word ptr [bp+BET_ENTRY_SEGMENT]
	cmp	ax, word ptr [bp+BET_BUNDLE_SEGMENT]
	je	@@2
@@1:	stc
	jmp	@@3
@@2:	clc
@@3:	pop	di
	ret
; NEW_BUNDLE: start an entry bundle (count 0, then the segment or FFh for movable).
NEW_BUNDLE:	push	di
	push	ax
	mov	al, byte ptr [bp+BET_BUNDLE_KIND]
	cmp	al, 0FFh
	jne	@@1
@@1:	mov	di, 2
	push	di
	mov	di, ENTRY_TABLE_SIZE-2
	call	ALLOC_FROM_POOL
	jae	@@2
	call	FAIL_TABLE_LIMIT
@@2:	mov	byte ptr es:[di], 0
	mov	word ptr [bp+BET_BUNDLE_HEAD], di
	mov	al, byte ptr [bp+BET_ENTRY_MOVABLE]
	mov	byte ptr [bp+BET_BUNDLE_KIND], al
	or	al, al
	mov	al, 0FFh
	jne	@@3
	xor	ax, ax
	mov	al, byte ptr [bp+BET_ENTRY_SEGMENT]
	mov	word ptr [bp+BET_BUNDLE_SEGMENT], ax
@@3:	mov	byte ptr es:[di+ET_SEGMENT], al
	pop	ax
	pop	di
	ret
; ADD_FIXED_ENTRY: a 3-byte entry of a fixed segment, in the current bundle.
ADD_FIXED_ENTRY:	push	di
	mov	es, word ptr ds:[ENTRY_TABLE_SEG]
	mov	di, word ptr [bp+BET_BUNDLE_HEAD]
	inc	byte ptr es:[di]
	mov	di, 3
	push	di
	mov	di, ENTRY_TABLE_SIZE-2
	call	ALLOC_FROM_POOL
	jae	@@1
	call	FAIL_TABLE_LIMIT
@@1:	mov	byte ptr es:[di], al
	mov	ax, word ptr [bp+BET_ENTRY_OFFSET]
	mov	word ptr es:[di+ET_FIXED_OFFSET], ax
	pop	di
	ret
; ADD_MOVABLE_ENTRY: a 6-byte entry of a movable segment, in the current bundle (counted in
; NE_MOVABLE_ENTRY_COUNT).
ADD_MOVABLE_ENTRY:	push	di
	inc	word ptr ds:[NE_MOVABLE_ENTRY_COUNT]
	mov	es, word ptr ds:[ENTRY_TABLE_SEG]
	mov	di, word ptr [bp+BET_BUNDLE_HEAD]
	inc	byte ptr es:[di]
	mov	di, 6
	push	di
	mov	di, ENTRY_TABLE_SIZE-2
	call	ALLOC_FROM_POOL
	jb	@@1
	mov	byte ptr es:[di], al
	mov	ax, word ptr cs:INT_3F_BYTES
	mov	word ptr es:[di+ET_INT_3F], ax
	mov	al, byte ptr [bp+BET_ENTRY_SEGMENT]
	mov	byte ptr es:[di+ET_MOVABLE_SEGMENT], al
	mov	ax, word ptr [bp+BET_ENTRY_OFFSET]
	mov	word ptr es:[di+ET_MOVABLE_OFFSET], ax
	pop	di
	ret
@@1:	call	FAIL_TABLE_LIMIT
; SKIP_ORDINALS_BUNDLE: a bundle that skips CX unused ordinals (count CL, segment byte 0), for a gap
; in the export ordinals; BET_NEXT_ORDINAL moves past the gap and BET_BUNDLE_KIND becomes FFh so the
; next entry starts a new bundle. bug (seen by running): a gap over 255
; is not split, so with the ordinals 1, 2 and 300 the last one's entry is number 44.
SKIP_ORDINALS_BUNDLE:	push	di
	mov	byte ptr [bp+BET_BUNDLE_KIND], 0FFh
	mov	di, 2
	push	di
	mov	di, ENTRY_TABLE_SIZE-2
	call	ALLOC_FROM_POOL
	jae	@@1
	call	FAIL_TABLE_LIMIT
@@1:	mov	byte ptr es:[di], cl
	mov	byte ptr es:[di+ET_SEGMENT], 0
	mov	di, word ptr [bp+BET_NEXT_ORDINAL]
	add	di, cx
	mov	word ptr [bp+BET_NEXT_ORDINAL], di
	pop	di
	ret
; INTERNAL_ERROR_5: internal error 5.
INTERNAL_ERROR_5:	mov	ax, 5
	call	LINKER_FAULT
; INT_3F_BYTES: the two bytes of an INT 3Fh, which ADD_MOVABLE_ENTRY reads to begin a movable
; entry.
INT_3F_BYTES:	int	3Fh
; MAKE_NONRESIDENT_NAMES: the NE non-resident-names table: the description
; (DESCRIPTION_ENTRY) first, then the exports with an ordinal of their own and no RESIDENTNAME.
MAKE_NONRESIDENT_NAMES:	push	bx
	push	si
	push	di
	nop
	mov	di, NONRESIDENT_NAMES_SIZE-2
	call	SET_UP_POOL
	mov	si, word ptr ds:[DESCRIPTION_ENTRY]
	xor	cx, cx
	push	bx
	push	dx
	xor	dx, dx
	xor	bx, bx
	call	ADD_NONRESIDENT_NAME
	pop	dx
	pop	bx
	mov	bx, word ptr ds:[EXPORT_LIST]
	jmp	@@3
@@1:	mov	bx, word ptr es:[bx]
	jmp	@@3
@@2:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	mov	si, word ptr es:[bx+EX_NAME]
	mov	cx, word ptr es:[bx+EX_ORDINAL]
	cmp	cx, -1
	je	@@1
	mov	al, byte ptr es:[bx+EX_FLAGS]
	test	al, 80h
	je	@@1
	test	al, 40h
	jne	@@1
	mov	bx, word ptr es:[bx]
	push	bx
	push	dx
	xor	dx, dx
	mov	bx, ax
	call	ADD_NONRESIDENT_NAME
	pop	dx
	pop	bx
@@3:	or	bx, bx
	jne	@@2
	mov	di, 1
	push	di
	mov	di, NONRESIDENT_NAMES_SIZE-2
	call	ALLOC_FROM_POOL
	jae	@@4
	call	FAIL_TABLE_LIMIT
@@4:	mov	byte ptr es:[di], 0
	mov	cx, word ptr ds:[NONRESIDENT_NAMES_SIZE]
	nop
	pop	di
	pop	si
	pop	bx
	ret
; ADD_RESIDENT_NAME, ADD_NONRESIDENT_NAME: a name (SI), its ordinal (CX) after it, at the end
; of the resident or non-resident names table.
ADD_RESIDENT_NAME:	push	cx
	push	si
	push	di
	push	cx
	call	COPY_EXPORT_NAME
	push	cx
	add	cx, 2
	mov	di, cx
	push	di
	mov	di, RESIDENT_NAMES_SIZE-2
	call	ALLOC_FROM_POOL
	jae	@@1
	call	FAIL_TABLE_LIMIT
@@1:	mov	si, EXPORT_NAME_BUFFER
	pop	cx
	rep	movsb
	pop	cx
	mov	word ptr es:[di], cx
	pop	di
	pop	si
	pop	cx
	ret
; ADD_NONRESIDENT_NAME: append the counted name at SI and the ordinal CX to the NE non-resident names table.
ADD_NONRESIDENT_NAME:	push	si
	push	di
	push	cx
	push	cx
	call	COPY_EXPORT_NAME
	push	cx
	add	cx, 2
	mov	di, cx
	push	di
	mov	di, NONRESIDENT_NAMES_SIZE-2
	call	ALLOC_FROM_POOL
	jae	@@1
	call	FAIL_TABLE_LIMIT
@@1:	mov	si, EXPORT_NAME_BUFFER
	pop	cx
	rep	movsb
	pop	cx
	mov	word ptr es:[di], cx
	pop	cx
	pop	di
	pop	si
	ret
; COPY_EXPORT_NAME: copy the counted name SI to EXPORT_NAME_BUFFER; SI is in the .DEF name pool, or is a
; global name-entry handle when BL has 80h (a resolved export, EX_NAME_ENTRY). Upper case when DX is not
; zero (every call of ADD_RESIDENT_NAME/ADD_NONRESIDENT_NAME passes 0). CX = its length with the count byte.
COPY_EXPORT_NAME:	test	bl, 1
	jne	@@5
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]
@@1:	xor	cx, cx
	mov	cl, byte ptr es:[si]
	inc	cl
	push	cx
	mov	di, EXPORT_NAME_BUFFER
	push	ds
	push	ds
	push	es
	pop	ds
	pop	es
	lodsb
	stosb
@@2:	dec	cx
	jcxz	@@4
	lodsb
	or	dx, dx
	je	@@3
	cmp	al, 61h
	jb	@@3
	cmp	al, 7Ah
	ja	@@3
	sub	al, 20h
@@3:	stosb
	jmp	@@2
@@4:	pop	ds
	pop	cx
	ret
@@5:	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]
	pop	si
	inc	si
	inc	si
	jmp	@@1
; WRITE_RESIDENT_NAMES, WRITE_NONRESIDENT_NAMES, PUT_ENTRY_TABLE: write each table
; at its offset (NE_RESIDENT_NAMES_OFFSET, NE_NONRES_NAMES_OFFSET from the file's start, NE_ENTRY_TABLE_OFFSET).
WRITE_RESIDENT_NAMES:	push	si
	push	bx
	push	cx
	push	dx
	xor	si, si
	mov	cx, word ptr ds:[RESIDENT_NAMES_SIZE]
	mov	ax, word ptr ds:[NE_HEADER_OFFSET]
	add	ax, word ptr ds:[NE_RESIDENT_NAMES_OFFSET]
	xor	dx, dx
	mov	bx, RESIDENT_NAMES_SIZE+2
	call	IMAGE_WRITE_FAR
	pop	dx
	pop	cx
	pop	bx
	pop	si
	ret
; WRITE_NONRESIDENT_NAMES: write the non-resident names table at its place in the file.
WRITE_NONRESIDENT_NAMES:	push	si
	push	bx
	push	cx
	push	dx
	xor	si, si
	mov	cx, word ptr ds:[NONRESIDENT_NAMES_SIZE]
	mov	ax, word ptr ds:[NE_NONRES_NAMES_OFFSET]
	xor	dx, dx
	mov	bx, NONRESIDENT_NAMES_SIZE+2
	call	IMAGE_WRITE_FAR
	pop	dx
	pop	cx
	pop	bx
	pop	si
	ret
; PUT_ENTRY_TABLE: write the entry table at its place in the NE header.
PUT_ENTRY_TABLE:	push	si
	push	bx
	push	cx
	push	dx
	xor	si, si
	mov	cx, word ptr ds:[ENTRY_TABLE_SIZE]
	mov	ax, word ptr ds:[NE_HEADER_OFFSET]
	add	ax, word ptr ds:[NE_ENTRY_TABLE_OFFSET]
	xor	dx, dx
	mov	bx, ENTRY_TABLE_SEG
	call	IMAGE_WRITE_FAR
	pop	dx
	pop	cx
	pop	bx
	pop	si
	ret
; READ_HEAP_STACK: the .DEF file's HEAPSIZE (AX) and STACKSIZE (BX).
READ_HEAP_STACK:	mov	ax, word ptr ds:[DEF_HEAP_SIZE]
	mov	bx, word ptr ds:[DEF_STACK_SIZE]
	ret
; FIND_SEGMENT_BY_NAMES: find the segment entry whose name and class entries are BX and CX;
; carry when there is none.
FIND_SEGMENT_BY_NAMES:	xor	si, si
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]
	jmp	@@3
@@1:	cmp	bx, word ptr es:[si]
	jne	@@2
	cmp	cx, word ptr es:[si+SD_CLASS]
	je	@@4
@@2:	add	si, 0Ah
@@3:	cmp	si, word ptr ds:[SEGDEF_TABLE_END]
	jb	@@1
	mov	si, -1
@@4:	ret
; SET_FLAG_IF: when the attribute AX is given (CX), set (DX has it) or clear the flag SI in BX.
SET_FLAG_IF:	test	cx, ax
	je	@@2
	test	dx, ax
	jne	@@1
	not	si
	and	bx, si
	jmp	@@2
@@1:	or	bx, si
@@2:	ret
; ATTRIBUTES_TO_FLAGS: apply the SEGMENTS attributes given in CX (groups, DSEG_ATTR_MASK) with values DX
; (DSEG_ATTR_VALUE) to the NE flag byte AL, set or clear, and return it in AL: 80h MOVABLE/FIXED (1),
; 2 SHARED/NONSHARED (2), 1 PRELOAD/LOADONCALL (4), 100h DISCARDABLE/NONDISCARDABLE (10h and 1, applied
; last, so NONDISCARDABLE also clears movable). Groups 4 (EXECUTEONLY/EXECUTEREAD), 8 (IOPL) and 40h
; (READONLY/READWRITE) are not applied.
ATTRIBUTES_TO_FLAGS:	push	bx
	push	si
	xor	bx, bx
	mov	bl, al
	mov	ax, 80h
	mov	si, 1
	call	SET_FLAG_IF
	mov	ax, 2
	mov	si, 2
	call	SET_FLAG_IF
	mov	ax, 1
	mov	si, 4
	call	SET_FLAG_IF
	mov	ax, 100h
	mov	si, 10h
	call	SET_FLAG_IF
	mov	ax, 100h
	mov	si, 1
	call	SET_FLAG_IF
	mov	ax, 200h
	mov	si, 20h
	call	SET_FLAG_IF
	mov	al, bl
	pop	si
	pop	bx
	ret
; SET_ATTRIBUTES: OR into every frame's NE flags (GE_NE_FLAGS) the attributes of the .DEF file's
; CODE (code frames) or DATA (the others) statement; then, for each SEGMENTS entry, find
; its segment by name and class (CODE when none, FIND_SEGMENT_BY_NAMES) and set or clear its frame's
; flags through ATTRIBUTES_TO_FLAGS.
SET_ATTRIBUTES:	push	di
	push	si
	push	bx
	push	cx
	push	dx
	mov	ax, word ptr ds:[CODE_ATTRIBUTES]
	or	ax, word ptr ds:[DATA_ATTRIBUTES]
	je	@@11
	xor	di, di
	mov	es, word ptr ds:[GROUP_TABLE_SEG]
	jmp	@@10
@@1:	mov	si, word ptr ds:[CODE_ATTRIBUTES]
	cmp	byte ptr es:[di+GE_KIND], 1
	je	@@2
	mov	si, word ptr ds:[DATA_ATTRIBUTES]
@@2:	test	si, 80h
	je	@@3
	or	byte ptr es:[di+GE_NE_FLAGS], 1
@@3:	test	si, 2
	je	@@4
	or	byte ptr es:[di+GE_NE_FLAGS], 2
@@4:	test	si, 20h
	jne	@@5
	test	si, 10h
	je	@@5
	or	byte ptr es:[di+GE_NE_FLAGS], 2
@@5:	test	si, 1
	je	@@6
	or	byte ptr es:[di+GE_NE_FLAGS], 4
@@6:	test	si, 4
	je	@@7
	or	byte ptr es:[di+GE_NE_FLAGS], 8
@@7:	test	si, 100h
	je	@@8
	or	byte ptr es:[di+GE_NE_FLAGS], 10h
	or	byte ptr es:[di+GE_NE_FLAGS], 1
@@8:	test	si, 200h
	je	@@9
	or	byte ptr es:[di+GE_NE_FLAGS], 20h
@@9:	add	di, 14h
@@10:	cmp	di, word ptr ds:[GROUP_TABLE_END]
	jb	@@1
@@11:	mov	di, word ptr ds:[DEF_SEGMENT_LIST]
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	jmp	@@15
@@12:	mov	si, word ptr es:[di+DSEG_ENTRY]
	cmp	si, -1
	je	@@14
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]
	mov	si, word ptr es:[si]
	cmp	si, -1
	je	@@13
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	mov	cx, word ptr es:[di+DSEG_ATTR_MASK]
	mov	dx, word ptr es:[di+DSEG_ATTR_VALUE]
	mov	es, word ptr ds:[GROUP_TABLE_SEG]
	mov	al, byte ptr es:[si+GE_NE_FLAGS]
	call	ATTRIBUTES_TO_FLAGS
	mov	byte ptr es:[si+GE_NE_FLAGS], al
@@13:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
@@14:	mov	di, word ptr es:[di]
@@15:	or	di, di
	jne	@@12
	pop	dx
	pop	cx
	pop	bx
	pop	si
	pop	di
	ret
; ASSIGN_ENTRY_ORDINALS: number the exports the .DEF file gave no ordinal (UNNUMBERED_EXPORT_COUNT
; of the EXPORT_COUNT exports): all in order when none has one, else in the free ordinals.
ASSIGN_ENTRY_ORDINALS:	push	bp
	mov	bp, sp
	lea	sp, [bp-2]
	push	ax
	push	si
	push	cx
	cmp	word ptr ds:[UNNUMBERED_EXPORT_COUNT], 0
	jne	@@2
@@1:	pop	cx
	pop	si
	pop	ax
	mov	sp, bp
	pop	bp
	ret
@@2:	mov	ax, word ptr ds:[EXPORT_COUNT]
	sub	ax, word ptr ds:[UNNUMBERED_EXPORT_COUNT]
	jne	@@6
	mov	si, word ptr ds:[EXPORT_LIST]
	mov	cx, 1
	jmp	@@5
@@3:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	cmp	word ptr es:[si+EX_ORDINAL], -1
	je	@@4
	mov	word ptr es:[si+EX_ORDINAL], cx
	inc	cx
@@4:	mov	si, word ptr es:[si]
@@5:	or	si, si
	jne	@@3
	jmp	@@1
@@6:	mov	di, EXPORT_LIST_END-2
	call	SET_UP_POOL
	mov	cx, 1
	mov	si, word ptr ds:[EXPORT_LIST]
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	jmp	@@9
@@7:	test	byte ptr es:[si+EX_FLAGS], 80h
	je	@@8
	mov	ax, word ptr es:[si+EX_ORDINAL]
	cmp	ax, 0FFFFh
	je	@@8
	cmp	ax, cx
	jb	@@8
	mov	cx, ax
@@8:	mov	si, word ptr es:[si]
@@9:	or	si, si
	jne	@@7
	add	cx, word ptr ds:[UNNUMBERED_EXPORT_COUNT]
	add	cx, 8
	shr	cx, 1
	shr	cx, 1
	shr	cx, 1
	mov	di, cx
	push	di
	mov	di, EXPORT_LIST_END-2
	call	ALLOC_FROM_POOL
	jae	@@10
	call	FAIL_TABLE_LIMIT
@@10:	mov	word ptr [bp+AO_ORDINAL_BITMAP], di
	xor	al, al
	cld
	rep	stosb
	mov	di, word ptr [bp+AO_ORDINAL_BITMAP]
	mov	si, word ptr ds:[EXPORT_LIST]
	jmp	@@14
@@11:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	test	byte ptr es:[si+EX_FLAGS], 80h
	je	@@13
	mov	ax, word ptr es:[si+EX_ORDINAL]
	cmp	ax, 0FFFFh
	je	@@13
	dec	ax
	mov	es, word ptr ds:[EXPORT_LIST_SEG]
	mov	di, word ptr [bp+AO_ORDINAL_BITMAP]
	mov	cx, word ptr ds:[EXPORT_LIST_END]
	call	TEST_ORDINAL_BIT
	jne	@@18
	call	SET_ORDINAL_BIT
@@12:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
@@13:	mov	si, word ptr es:[si]
@@14:	or	si, si
	jne	@@11
	mov	si, word ptr ds:[EXPORT_LIST]
	jmp	@@17
@@15:	test	byte ptr es:[si+EX_FLAGS], 80h
	jne	@@16
	cmp	word ptr es:[si+EX_ORDINAL], -1
	je	@@16
	mov	es, word ptr ds:[EXPORT_LIST_SEG]
	mov	di, word ptr [bp+AO_ORDINAL_BITMAP]
	mov	cx, word ptr ds:[EXPORT_LIST_END]
	call	FIND_FREE_ORDINAL
	cmp	ax, 0FFFFh
	je	@@19
	call	SET_ORDINAL_BIT
	inc	ax
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	mov	word ptr es:[si+EX_ORDINAL], ax
@@16:	mov	si, word ptr es:[si]
@@17:	or	si, si
	jne	@@15
	jmp	@@1
@@18:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	push	word ptr es:[si+EX_ORDINAL]
	call	DUPLICATE_ORDINAL
	jmp	@@12
@@19:	mov	ax, 8
	call	LINKER_FAULT
; DUPLICATE_ORDINAL: two exports with one ordinal.
DUPLICATE_ORDINAL:	push	bp
	mov	bp, sp
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	word ptr [bp+DO_ORDINAL]
	mov	ax, 2
	push	ax
	mov	ax, M_DUPLICATE_ORDINAL
	push	ax
	call	WARNING
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	mov	sp, bp
	pop	bp
	ret	2
; ORDINAL_BELOW: carry when export SI's ordinal is not above export DI's.
; bug (seen by running): they are compared as signed numbers, so 40000 sorts before 1: "Duplicate ordinal (1)", and the
; exports 1 and 2 are not in the entry table.
ORDINAL_BELOW:	push	bx
	push	ax
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	mov	bx, word ptr es:[si+EX_ORDINAL]
	cmp	bx, word ptr es:[di+EX_ORDINAL]
	jg	@@1
	stc
	jmp	@@2
@@1:	clc
@@2:	lahf
	mov	es, word ptr ds:[EXPORT_LIST_SEG]
	sahf
	pop	ax
	pop	bx
	ret
; BIT_ADDRESS, SET_ORDINAL_BIT, TEST_ORDINAL_BIT, FIND_FREE_ORDINAL: the bitmap of used ordinals at ES:DI,
; bit AX (high bit first) for ordinal AX+1. BIT_ADDRESS: DI += AX/8, CX = AX mod 8 (AX changed).
BIT_ADDRESS:	push	dx
	mov	cx, ax
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	mov	dx, ax
	shl	ax, 1
	shl	ax, 1
	shl	ax, 1
	sub	cx, ax
	add	di, dx
	pop	dx
	ret
; SET_ORDINAL_BIT: set bit AX of the bitmap (ordinal AX+1 used).
SET_ORDINAL_BIT:	push	ax
	push	cx
	push	di
	call	BIT_ADDRESS
	mov	al, 80h
	shr	al, cl
	or	byte ptr es:[di], al
	pop	di
	pop	cx
	pop	ax
	ret
; TEST_ORDINAL_BIT: zero flag clear when bit AX (ordinal AX+1) is set.
TEST_ORDINAL_BIT:	push	ax
	push	cx
	push	di
	call	BIT_ADDRESS
	mov	al, 80h
	shr	al, cl
	test	byte ptr es:[di], al
	pop	di
	pop	cx
	pop	ax
	ret
FIND_FREE_ORDINAL:	nop
	push	di
	push	bx
	push	cx
	push	cx
	mov	al, 0FFh
	cld
	repe	scasb
	je	@@2
	pop	bx
	sub	bx, cx
	dec	bx
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	mov	al, byte ptr es:[di-1]
	xor	cx, cx
@@1:	shl	al, 1
	jae	@@3
	inc	cx
	jmp	@@1
@@2:	add	sp, 2
	mov	ax, 0FFFFh
	jmp	@@4
@@3:	add	bx, cx
	mov	ax, bx
@@4:	pop	cx
	pop	bx
	pop	di
	nop
	ret
; LOOK_UP_ENTRY_NUMBER: the entry-table ordinal of the address CX in the segment ES:BX, or FFFFh.
LOOK_UP_ENTRY_NUMBER:	push	bp
	mov	bp, sp
	lea	sp, [bp-0Ah]
	push	bx
	push	cx
	push	dx
	push	si
	mov	ax, word ptr es:[bx+GE_NUMBER]
	mov	word ptr [bp+FE_SEGMENT], ax
	mov	word ptr [bp+FE_OFFSET], cx
	xor	ax, ax
	mov	byte ptr [bp+FE_MOVABLE], al
	inc	ax
	mov	word ptr [bp+FE_FIRST_ORDINAL], ax
	test	byte ptr es:[bx+GE_NE_FLAGS], 1
	je	@@1
	dec	byte ptr [bp+FE_MOVABLE]
@@1:	mov	es, word ptr ds:[ENTRY_TABLE_SEG]
	xor	si, si
	mov	word ptr [bp+FE_BUNDLE], si
	cmp	byte ptr es:[si], 0
	je	@@4
@@2:	call	CHECK_BUNDLE_SEGMENT
	jb	@@3
	call	FIND_IN_BUNDLE
	jae	@@5
@@3:	call	NEXT_ENTRY_BUNDLE
	jb	@@4
	jmp	@@2
@@4:	mov	ax, 0FFFFh
@@5:	pop	si
	pop	dx
	pop	cx
	pop	bx
	mov	sp, bp
	pop	bp
	ret
; CHECK_BUNDLE_SEGMENT: CF clear when the entry table bundle at [bp+FE_BUNDLE] can hold the wanted entry: movable, or
; of its fixed segment.
CHECK_BUNDLE_SEGMENT:	cmp	byte ptr [bp+FE_MOVABLE], 0
	jne	@@2
	mov	si, word ptr [bp+FE_BUNDLE]
	xor	ax, ax
	mov	al, byte ptr es:[si+ET_SEGMENT]
	cmp	al, 0FFh
	je	@@3
	cmp	ax, word ptr [bp+FE_SEGMENT]
	jne	@@3
@@1:	clc
	jmp	@@4
@@2:	cmp	byte ptr es:[si+ET_SEGMENT], 0FFh
	je	@@1
@@3:	stc
@@4:	ret
; FIND_IN_BUNDLE: look in the bundle for the wanted offset (and segment): AX its ordinal, or CF set.
FIND_IN_BUNDLE:	mov	si, word ptr [bp+FE_BUNDLE]
	xor	cx, cx
	mov	cl, byte ptr es:[si]
	mov	dx, word ptr [bp+FE_OFFSET]
	cmp	byte ptr es:[si+ET_SEGMENT], 0FFh
	je	@@2
	add	si, 2
@@1:	cmp	word ptr es:[si+ET_FIXED_OFFSET], dx
	je	@@6
	add	si, 3
	dec	cx
	jne	@@1
	jmp	@@5
@@2:	add	si, 2
	mov	ax, word ptr [bp+FE_SEGMENT]
@@3:	cmp	byte ptr es:[si+ET_MOVABLE_SEGMENT], al
	jne	@@4
	cmp	word ptr es:[si+ET_MOVABLE_OFFSET], dx
	je	@@6
@@4:	add	si, 6
	dec	cx
	jne	@@3
@@5:	mov	ax, 0FFFFh
	stc
	jmp	@@7
@@6:	mov	ax, word ptr [bp+FE_FIRST_ORDINAL]
	mov	si, word ptr [bp+FE_BUNDLE]
	xor	bx, bx
	mov	bl, byte ptr es:[si]
	add	ax, bx
	sub	ax, cx
	clc
@@7:	ret
; NEXT_ENTRY_BUNDLE: go to the next bundle, counting the ordinals of this one; CF set at the end of the table.
NEXT_ENTRY_BUNDLE:	mov	si, word ptr [bp+FE_BUNDLE]
	xor	cx, cx
	mov	cl, byte ptr es:[si]
	add	word ptr [bp+FE_FIRST_ORDINAL], cx
	mov	ax, 6
	cmp	byte ptr es:[si+ET_SEGMENT], 0FFh
	je	@@1
	xor	ax, ax
	cmp	byte ptr es:[si+ET_SEGMENT], 0
	je	@@1
	mov	ax, 3
@@1:	mul	cx
	add	si, 2
	add	si, ax
	mov	word ptr [bp+FE_BUNDLE], si
	cmp	byte ptr es:[si], 0
	je	@@2
	clc
	jmp	@@3
@@2:	stc
@@3:	ret
; PROCESS_DEF_IMPORTS: (a phase of PERFORM_LINK) for each import the .DEF file named (IMPORT_LIST):
; hash its names (IMPORT_MODULE_NAME, IMPORT_ENTRY_NAME) and enter it, with its ordinal (IMPORT_ORDINAL),
; through NEW_IMPORT.
PROCESS_DEF_IMPORTS:	push	bp
	mov	bp, sp
	push	di
	push	bx
	push	dx
	mov	di, word ptr ds:[IMPORT_LIST]
	jmp	@@4
@@1:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	mov	si, word ptr es:[di+IM_MODULE]
	mov	dx, word ptr es:[di+IM_ORDINAL]
	mov	word ptr ds:[IMPORT_ORDINAL], dx
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]
	xor	ah, ah
	mov	word ptr ds:[HASH_NAME_SEGMENT], es
	call	LOOKUP_COUNTED_NAME
	mov	word ptr ds:[IMPORT_MODULE_NAME], bx
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	mov	si, word ptr es:[di+IM_ENTRY]
	or	si, si
	je	@@2
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]
	xor	ah, ah
	push	di
	mov	word ptr ds:[HASH_NAME_SEGMENT], es
	call	LOOKUP_COUNTED_NAME
	pop	di
	mov	word ptr ds:[IMPORT_ENTRY_NAME], bx
@@2:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	mov	si, word ptr es:[di+IM_INTERNAL]
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]
	xor	ax, ax
	cmp	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0
	je	@@3
	inc	ax
@@3:	push	word ptr ds:[CASE_SENSITIVE]
	mov	byte ptr ds:[CASE_SENSITIVE], al
	push	di
	xor	ah, ah
	mov	word ptr ds:[HASH_NAME_SEGMENT], es
	call	LOOKUP_COUNTED_NAME
	pop	di
	pop	ax
	mov	byte ptr ds:[CASE_SENSITIVE], al
	mov	word ptr ds:[IMPORT_SYMBOL], bx
	mov	word ptr ds:[IMPORT_REFERENCED], 0
	push	di
	call	NEW_IMPORT
	pop	di
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	mov	di, word ptr es:[di]
@@4:	or	di, di
	je	@@5
	jmp	@@1
@@5:	pop	dx
	pop	bx
	pop	di
	mov	sp, bp
	pop	bp
	ret
; NEW_IMPORT: add the 12-byte import record at IMPORT_ENTRY_NAME to the import table (IMPORT_TABLE_SEG). The internal name IMPORT_SYMBOL
; gets a new imported symbol (SYF_IMPORTED, SY_IMPORT = the record) when it has none; an undefined external
; becomes imported (SYF_EXTERNAL cleared); a symbol already defined or imported is left as it is.
NEW_IMPORT:	push	bx
	mov	di, 0Ch
	push	di
	mov	di, IMPORT_TABLE_END-2
	call	ALLOC_FROM_POOL
	jae	@@1
	call	FAIL_TABLE_LIMIT
@@1:	push	di
	mov	si, IMPORT_ENTRY_NAME
	mov	cx, 0Ch
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	mov	bx, word ptr ds:[IMPORT_SYMBOL]
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]
	pop	bx
	cmp	word ptr es:[bx], -1
	jne	@@2
	call	MAKE_SYMBOL
	mov	word ptr es:[di], 0
	pop	word ptr es:[di+SY_IMPORT]
	mov	word ptr es:[di+SY_NAME], bx
	mov	byte ptr es:[di+SY_FLAGS], SYF_IMPORTED
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]
	pop	bx
	mov	word ptr es:[bx], di
	jmp	@@3
@@2:	mov	di, word ptr es:[bx]
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]
	pop	di
	test	byte ptr es:[di+SY_FLAGS], SYF_EXTERNAL
	je	@@4
	pop	word ptr es:[di+SY_IMPORT]
	or	byte ptr es:[di+SY_FLAGS], SYF_IMPORTED
	and	byte ptr es:[di+SY_FLAGS], 0FFh-SYF_EXTERNAL
@@3:	pop	bx
	ret
@@4:	add	sp, 2
	jmp	@@3
; FIND_EXETYPE_OS: AL = the target operating system (DEF_TARGET_OS: 1 OS/2, 2 Windows, 3 DOS 4), which
; BUILD_NE_HEADER puts in the NE header (NE_TARGET_OS).
FIND_EXETYPE_OS:	mov	al, byte ptr ds:[DEF_TARGET_OS]
	ret
	cmp	si, di
	ret
; NEW_EXPORT: a cleared 10-byte export record (DEF_RECORD_POOL_SEG), added to the end of the
; export list (EXPORT_LIST, EXPORT_LIST_TAIL).
NEW_EXPORT:	push	ax
	push	cx
	push	si
	mov	di, 0Ah
	push	di
	mov	di, DEF_RECORD_POOL_SEG-4
	call	ALLOC_FROM_POOL
	jae	@@1
	call	FAIL_TABLE_LIMIT
@@1:	push	di
	mov	cx, 5
	xor	ax, ax
	rep	stosw
	pop	di
	mov	si, word ptr ds:[EXPORT_LIST_TAIL]
	and	si, si
	jne	@@2
	mov	word ptr ds:[EXPORT_LIST], di
	jmp	@@3
@@2:	mov	word ptr es:[si], di
@@3:	mov	word ptr ds:[EXPORT_LIST_TAIL], di
	pop	si
	pop	cx
	pop	ax
	ret
; FIND_DUPLICATE_EXPORT, FIND_DUPLICATE_IMPORT: look the new export's names (NEW_EXPORT_NAME,
; NEW_EXPORT_INTERNAL) or import's name (IMPORT_INTERNAL_NAME) up in their lists; AX = the message when found, else 0.
FIND_DUPLICATE_EXPORT:	push	bx
	push	si
	mov	si, word ptr ds:[EXPORT_LIST]
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	jmp	@@2
@@1:	mov	ax, M_DEF_DUP_EXPORT_INTERNAL
	mov	bx, word ptr es:[si+EX_INTERNAL]
	cmp	bx, word ptr ds:[NEW_EXPORT_INTERNAL]
	je	@@3
	mov	ax, M_DEF_DUP_EXPORT_EXTERNAL
	mov	bx, word ptr es:[si+EX_NAME]
	cmp	bx, word ptr ds:[NEW_EXPORT_NAME]
	je	@@3
	mov	si, word ptr es:[si]
@@2:	or	si, si
	jne	@@1
	xor	ax, ax
@@3:	pop	si
	pop	bx
	ret
; FIND_DUPLICATE_IMPORT: AX = the message when an import with the internal name [IMPORT_INTERNAL_NAME] is already listed, else 0.
FIND_DUPLICATE_IMPORT:	push	bx
	push	si
	mov	si, word ptr ds:[IMPORT_LIST]
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	jmp	@@2
@@1:	mov	ax, M_DEF_DUP_IMPORT_INTERNAL
	mov	bx, word ptr es:[si+IM_INTERNAL]
	cmp	bx, word ptr ds:[IMPORT_INTERNAL_NAME]
	je	@@3
	mov	si, word ptr es:[si]
@@2:	or	si, si
	jne	@@1
	xor	ax, ax
@@3:	pop	si
	pop	bx
	ret
; TAKE_DEFINITION_FILE: (start-up) the .DEF file step. Clear the .DEF state (21h bytes from DEF_MODULE_KIND) and set
; PROTMODE_FLAG. Windows output without a .DEF file takes defaults (CODE_ATTRIBUTES 181h; DATA_ATTRIBUTES
; 81h and NE_PROGRAM_FLAGS 2, or for a DLL 3 and 8001h; heap 1000h, stack 1400h) with the warning
; M_NO_DEF_FILE. DOS output returns at once without a .DEF file, and sets NE_PROGRAM_FLAGS 2 with one.
; Then DEF_INIT, read the .DEF file named by DEF_FILE_LIST, if any, with READ_DEF_FILE (an error is
; FATAL, with the file name and line), DEF_FILL_DEFAULTS, and fill the hash table DEF_HASH_TABLE, which the
; linker's own names use from here on, with FFFFh.
TAKE_DEFINITION_FILE:	push	ds
	pop	es
	mov	di, DEF_MODULE_KIND
	mov	cx, 21h
	xor	ax, ax
	rep	stosb
	mov	byte ptr ds:[PROTMODE_FLAG], 1
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1
	jne	@@3
	cmp	word ptr ds:[DEF_FILE_LIST], 0
	jne	@@4
	mov	word ptr ds:[CODE_ATTRIBUTES], 181h
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3
	je	@@1
	mov	word ptr ds:[DATA_ATTRIBUTES], 81h
	mov	word ptr ds:[NE_PROGRAM_FLAGS], 2
	jmp	@@2
@@1:	mov	word ptr ds:[DATA_ATTRIBUTES], 3
	mov	word ptr ds:[NE_PROGRAM_FLAGS], 8001h
@@2:	mov	word ptr ds:[DEF_HEAP_SIZE], 1000h
	mov	word ptr ds:[DEF_STACK_SIZE], 1400h
	xor	ax, ax
	push	ax
	mov	ax, M_NO_DEF_FILE
	push	ax
	call	WARNING
	jmp	@@4
@@3:	cmp	word ptr ds:[DEF_FILE_LIST], 0
	je	@@6
	mov	word ptr ds:[NE_PROGRAM_FLAGS], 2
@@4:	call	DEF_INIT
	mov	dx, word ptr ds:[DEF_FILE_LIST]
	and	dx, dx
	je	@@5
	push	ds
	add	dx, 2
	mov	ax, 3D00h
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]
	mov	ds, word ptr [bx]
	call	OPEN_INPUT
	pop	ds
	mov	bx, ax
	push	bx
	call	READ_DEF_FILE
	pop	dx
	push	ax
	push	bx
	mov	bx, dx
	call	CLOSE_FILE
	pop	bx
	pop	ax
	and	ax, ax
	jne	@@7
@@5:	call	DEF_FILL_DEFAULTS
	push	ds
	pop	es
	mov	di, DEF_HASH_TABLE
	mov	cx, NAME_HASH_BYTES
	shr	cx, 1
	mov	ax, 0FFFFh
	rep	stosw
@@6:	ret
@@7:	push	cx
	mov	si, word ptr ds:[DEF_FILE_LIST]
	add	si, 2
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]
	mov	ds, word ptr [bx]
	push	ds
	push	si
	mov	ds, word ptr TABLES_SEGMENT
	mov	bx, 6
	push	bx
	push	ax
	call	FATAL
; RESOLVE_EXPORT_SYMBOLS: (a phase of PERFORM_LINK, NE output) find each export's symbol: unless EX_FLAGS already
; has 80h (EXPDEF), hash its entry name and look up its internal name (case per CASE_SENSITIVE_EXPORTS);
; store EX_SYMBOL and EX_NAME_ENTRY, set EX_FLAGS 80h, mark the symbol exported and referenced (81h), and
; make a not yet needed library module (MD_LINK_ORDER 1) linked (0). An internal name with no symbol
; gets the warning M_EXPORT_NOT_PUBLIC; it, and a second export of one symbol, are dropped (EX_ORDINAL
; FFFFh).
RESOLVE_EXPORT_SYMBOLS:	push	bp
	mov	bp, sp
	mov	di, word ptr ds:[EXPORT_LIST]
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	jmp	@@10
@@1:	mov	dl, byte ptr es:[di+EX_FLAGS]
	mov	bx, word ptr es:[di+EX_INTERNAL]
	mov	cx, word ptr es:[di+EX_NAME]
	test	dl, 1
	jne	@@3
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]
	mov	si, cx
	mov	word ptr ds:[HASH_NAME_SEGMENT], es
	xor	ax, ax
	cmp	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0
	je	@@2
	inc	ax
@@2:	push	word ptr ds:[CASE_SENSITIVE]
	mov	byte ptr ds:[CASE_SENSITIVE], al
	push	bx
	xor	ah, ah
	call	LOOKUP_COUNTED_NAME
	pop	si
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]
	push	bx
	mov	word ptr ds:[HASH_NAME_SEGMENT], es
	xor	ah, ah
	mov	byte ptr ds:[HASH_LOOKUP_MODE], 2
	push	si
	call	LOOKUP_COUNTED_NAME
	pop	si
	pop	cx
	pop	ax
	mov	byte ptr ds:[CASE_SENSITIVE], al
	mov	byte ptr ds:[HASH_LOOKUP_MODE], 0FFh
	jb	@@12
	mov	bx, word ptr es:[bx]
@@3:	cmp	bx, -1
	je	@@12
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	mov	word ptr es:[di+EX_SYMBOL], bx
	mov	word ptr es:[di+EX_NAME_ENTRY], cx
	or	byte ptr es:[di+EX_FLAGS], 1
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]
	pop	bx
	test	byte ptr es:[bx+SY_FLAGS], SYF_IMPORTED
	jne	@@12
	test	byte ptr es:[bx+SY_FLAGS], SYF_EXPORTED
	je	@@5
	cmp	word ptr [bp+RES_LATE], 0
	jne	@@4
	jmp	@@13
@@4:	jmp	@@9
@@5:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	test	byte ptr es:[di+EX_FLAGS], 2
	jne	@@6
	push	di
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]
	pop	bx
	mov	di, word ptr es:[bx+SY_MODULE]
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	mov	es, word ptr [di+MODULE_POOL_SEGMENTS]
	pop	di
	cmp	word ptr es:[di+MD_LINK_ORDER], 1
	pop	di
	jne	@@8
	cmp	word ptr [bp+RES_LATE], 0
	jne	@@13
	jmp	@@9
@@6:	push	bx
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]
	pop	bx
	mov	bx, word ptr es:[bx+SY_MODULE]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]
	pop	bx
	cmp	word ptr es:[bx+MD_LINK_ORDER], 1
	jne	@@7
	dec	word ptr es:[bx+MD_LINK_ORDER]
@@7:	pop	bx
@@8:	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]
	pop	bx
	or	byte ptr es:[bx+SY_FLAGS], SYF_EXPORTED+SYF_REFERENCED
@@9:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	mov	di, word ptr es:[di]
@@10:	or	di, di
	je	@@11
	jmp	@@1
@@11:	mov	sp, bp
	pop	bp
	ret	2
@@12:	cmp	word ptr [bp+RES_LATE], 0
	jne	@@13
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]
	push	ds
	mov	di, MESSAGE_NAME_1
	push	di
	push	es
	push	si
	call	PASCAL_TO_ASCIZ
	push	ds
	mov	si, MESSAGE_NAME_1
	push	si
	mov	ax, 4
	push	ax
	mov	ax, M_EXPORT_NOT_PUBLIC
	push	ax
	call	WARNING
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
@@13:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	mov	word ptr es:[di+EX_ORDINAL], 0FFFFh
	jmp	@@9
; MATCH_DEF_SEGMENTS: find the segment entry of each segment that the .DEF file names (class CODE when it gives none).
MATCH_DEF_SEGMENTS:	mov	al, byte ptr ds:[HASH_LOOKUP_MODE]
	push	ax
	mov	byte ptr ds:[HASH_LOOKUP_MODE], 2
	mov	di, word ptr ds:[DEF_SEGMENT_LIST]
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	jmp	@@3
@@1:	mov	si, word ptr es:[di+DSEG_NAME]
	push	word ptr es:[di+DSEG_CLASS]
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]
	mov	ah, 80h
	mov	word ptr ds:[HASH_NAME_SEGMENT], es
	call	LOOKUP_COUNTED_NAME
	pop	si
	push	bx
	mov	bx, word ptr ds:[CODE_NAME]
	cmp	si, 0
	je	@@2
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]
	mov	ah, 80h
	mov	word ptr ds:[HASH_NAME_SEGMENT], es
	call	LOOKUP_COUNTED_NAME
@@2:	mov	cx, bx
	pop	bx
	call	FIND_SEGMENT_BY_NAMES
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	mov	word ptr es:[di+DSEG_ENTRY], si
	mov	di, word ptr es:[di]
@@3:	or	di, di
	jne	@@1
	pop	ax
	mov	byte ptr ds:[HASH_LOOKUP_MODE], al
	ret
; FIND_DEF_SEGMENT: the .DEF file's record (SI) of the segment entry SI; CF set and SI 0 when it has none.
FIND_DEF_SEGMENT:	push	di
	mov	di, word ptr ds:[DEF_SEGMENT_LIST]
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]
	jmp	@@2
@@1:	cmp	si, word ptr es:[di+DSEG_ENTRY]
	je	@@3
	mov	di, word ptr es:[di]
@@2:	or	di, di
	jne	@@1
	stc
@@3:	mov	si, di
	pop	di
	ret
; SEGMENT_CODE_ATTRIBUTES: AX: the attributes of a code segment, from CODE and changed by its own line in SEGMENTS.
SEGMENT_CODE_ATTRIBUTES:	push	bp
	mov	bp, sp
	push	bx
	push	cx
	push	dx
	push	si
	mov	si, word ptr [bp+SCA_SEGMENT]
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]
	mov	si, word ptr es:[si+SG_LEADER]
	call	FIND_DEF_SEGMENT
	mov	ax, word ptr ds:[CODE_ATTRIBUTES]
	jb	@@1
	mov	bx, word ptr es:[si+DSEG_ATTR_MASK]
	mov	cx, word ptr es:[si+DSEG_ATTR_VALUE]
	mov	dx, cx
	and	dx, bx
	or	ax, dx
	not	bx
	or	bx, dx
	and	ax, bx
@@1:	pop	si
	pop	dx
	pop	cx
	pop	bx
	mov	sp, bp
	pop	bp
	ret	2
; SAME_CODE_ATTRIBUTES: ZF set when two segments have the same attributes, so that they may be packed together.
SAME_CODE_ATTRIBUTES:	push	bp
	mov	bp, sp
	sub	sp, 2
	push	word ptr [bp+SAM_SEGMENT_1]
	call	SEGMENT_CODE_ATTRIBUTES
	mov	word ptr [bp+SAM_ATTRIBUTES], ax
	push	word ptr [bp+SAM_SEGMENT_2]
	call	SEGMENT_CODE_ATTRIBUTES
	cmp	ax, word ptr [bp+SAM_ATTRIBUTES]
	mov	sp, bp
	pop	bp
	ret	4
CODE_END
	end
