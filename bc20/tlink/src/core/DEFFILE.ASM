; /* target: ovr323 */ /* place: CODE0 ovr323:968A */ /* bcx place: CODE0 ovr323:94FD */ /* opts: /ml /m2 /dIDE */ (for BC.EXE: bc20/bc/tools/ideasm.py, for BCX.OVY: bc20/bcx/tools/ovycheck.py)
; DEFFILE.ASM: the module definition file (.DEF), and what comes from it: exports, imports, ordinals, the entry table and
; the tables of names of a new executable.
	include	LINKER.INC

DEF_TOKEN_END	equ	DEF_TOKEN_TEXT+80h	; a word or string of the .DEF file must end before this
DEF_KEYWORD_UPPER	equ	DEF_TOKEN_END	; the copy of a word in upper case
CODE_ATTRIBUTES_GIVEN	equ	CODE_ATTRIBUTES+2	; the groups of attributes that the CODE statement gave
NEW_EXPORT_RECORD	equ	NEW_EXPORT_NAME-2	; the DEF_EXPORT_REC of the line being read
NEW_IMPORT_RECORD	equ	NEW_EXPORT_PARAM_WORDS+1	; the DEF_IMPORT_REC of the line being read
EXPORT_NAME_BUFFER	equ	MODULE_COVERAGE_COUNT+4	; a name for the names tables, with its ordinal
; the tokens of DEF_TOKEN; a keyword is TOKEN_KEYWORD and its number in DEF_KEYWORDS
TOKEN_END	equ	0
TOKEN_NEWLINE	equ	1
TOKEN_WORD	equ	2
TOKEN_STRING	equ	3
TOKEN_NUMBER	equ	4
TOKEN_PUNCT	equ	5	; the character in AH
TOKEN_KEYWORD	equ	6
TOKEN_NODATA	equ	1Ah
TOKEN_RESIDENTNAME	equ	24h

CODE_BEGIN
WORD_10	dw	10
WORD_16	dw	16

; module definition keywords: token number and handler
DEF_SECTIONS	dw	25, DEF_NAME	;@0A4F4
	dw	20, DEF_LIBRARY
	dw	9, DEF_DESCRIPTION
	dw	14, DEF_EXETYPE
	dw	7, DEF_CODE
	dw	8, DEF_DATA
	dw	37, DEF_SEGMENTS
	dw	17, DEF_HEAPSIZE
	dw	40, DEF_STACKSIZE
	dw	15, DEF_EXPORTS
	dw	18, DEF_IMPORTS
	dw	41, DEF_STUB
	dw	32, DEF_PROTMODE
	dw	35, DEF_REALMODE
; HEX_VALUE: AL as a hex digit's value; carry set when it is not one.
HEX_VALUE:	cmp	al, 30h	;@0A52C
	jb	@@4	;@0A52E
	cmp	al, 39h	;@0A530
	ja	@@1	;@0A532
	sub	al, 30h	;@0A534
	jmp	short @@3	;@0A536
@@1:	cmp	al, 41h	;@0A538
	jb	@@4	;@0A53A
	cmp	al, 46h	;@0A53C
	ja	@@2	;@0A53E
	sub	al, 37h	;@0A540
	jmp	short @@3	;@0A542
@@2:	cmp	al, 61h	;@0A544
	jb	@@4	;@0A546
	cmp	al, 66h	;@0A548
	ja	@@4	;@0A54A
	sub	al, 57h	;@0A54C
@@3:	xor	ah, ah	;@0A54E
	clc	;@0A550
	jmp	short @@5	;@0A551
@@4:	stc	;@0A553
@@5:	ret	;@0A554
; DEF_POOL: a far-heap pool (POOL_INIT) of CX bytes for the list at BX, with its first CX bytes
; counted as used (PL_FREE = PL_LIMIT = CX), so that offset 0 is never an entry.
DEF_POOL:	push	ds	;@0A555
	lea	ax, [bx+PL_SEG]	;@0A556
	push	ax	;@0A559
	mov	word ptr [bx+PL_FREE], cx	;@0A55A
	mov	word ptr [bx], cx	;@0A55D
	push	cx	;@0A55F
	OUTCALL	POOL_INIT	;@0A560
	ret	;@0A565
; DEF_INIT: the pools for the .DEF file's names, exports, imports and segments.
DEF_INIT:	push	bx	;@0A566
	push	cx	;@0A567
	push	di	;@0A568
	push	es	;@0A569
	xor	ax, ax	;@0A56A
	mov	word ptr ds:[EXPORT_LIST_TAIL], ax	;@0A56C
	mov	bx, DEF_RECORD_POOL_SEG-4	;@0A56F
	mov	cx, 2	;@0A572
	call	DEF_POOL	;@0A575
	mov	bx, DEF_NAME_POOL_SEG-4	;@0A578
	mov	cx, 2	;@0A57B
	call	DEF_POOL	;@0A57E
	cld	;@0A581
	push	ds	;@0A582
	pop	es	;@0A583
	call	DEF_BUFFER_RESET	;@0A584
	call	CLEAR_DEF_HASH	;@0A587
	mov	ax, 0	;@0A58A
	pop	es	;@0A58D
	pop	di	;@0A58E
	pop	cx	;@0A58F
	pop	bx	;@0A590
	ret	;@0A591
; OUTPUT_FILE_NAME: the output file's name, as a .DEF name entry: the description when a .DEF
; file gives none.
OUTPUT_FILE_NAME:	push	bx	;@0A592
	push	si	;@0A593
	push	di	;@0A594
	push	ds	;@0A595
	mov	di, word ptr ds:[OUTPUT_NAME_LIST]	;@0A596
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0A59A
	mov	es, word ptr es:[bx]	;@0A59E
	add	di, 2	;@0A5A1
	xor	ax, ax	;@0A5A4
	mov	cx, 0FFFFh	;@0A5A6
	cld	;@0A5A9
	repne scasb	;@0A5AA
	neg	cx	;@0A5AC
	sub	cx, 2	;@0A5AE
	sub	di, 2	;@0A5B1
@@1:	cmp	byte ptr es:[di], 5Ch	;@0A5B4
	je	@@2	;@0A5B8
	cmp	byte ptr es:[di], 3Ah	;@0A5BA
	je	@@2	;@0A5BE
	dec	di	;@0A5C0
	loop	@@1	;@0A5C1
@@2:	inc	di	;@0A5C3
	mov	si, di	;@0A5C4
	push	es	;@0A5C6
	pop	ds	;@0A5C7
	mov	es, word ptr TABLES_SEGMENT	;@0A5C8
	mov	di, DEF_TOKEN_TEXT+1	;@0A5CD
@@3:	lodsb	;@0A5D0
	or	al, al	;@0A5D1
	je	@@4	;@0A5D3
	stosb	;@0A5D5
	jmp	@@3	;@0A5D6
@@4:	pop	ds	;@0A5D8
	mov	ax, di	;@0A5D9
	mov	bx, DEF_TOKEN_TEXT+1	;@0A5DB
	sub	ax, bx	;@0A5DE
	dec	bx	;@0A5E0
	mov	byte ptr [bx], al	;@0A5E1
	call	DEF_FIND_OR_ADD_NAME	;@0A5E3
	mov	word ptr ds:[FILE_MODULE_NAME], bx	;@0A5E6
	mov	ax, bx	;@0A5EA
	pop	di	;@0A5EC
	pop	si	;@0A5ED
	pop	bx	;@0A5EE
	ret	;@0A5EF
; DEFAULT_MODULE_NAME: the module name when the .DEF file gives none: the file name (FILE_MODULE_NAME, or
; OUTPUT_FILE_NAME) without its extension, in DEF_TOKEN_TEXT.
DEFAULT_MODULE_NAME:	push	bx	;@0A5F0
	push	cx	;@0A5F1
	push	si	;@0A5F2
	push	di	;@0A5F3
	mov	si, word ptr ds:[FILE_MODULE_NAME]	;@0A5F4
	or	si, si	;@0A5F8
	jne	@@1	;@0A5FA
	call	OUTPUT_FILE_NAME	;@0A5FC
	mov	si, ax	;@0A5FF
@@1:	push	ds	;@0A601
	push	ds	;@0A602
	pop	es	;@0A603
	mov	di, DEF_TOKEN_TEXT+1	;@0A604
	LOADTAB	ds, <DEF_NAME_POOL_SEG>	;@0A607
	xor	ax, ax	;@0A60B
	lodsb	;@0A60D
	mov	cx, ax	;@0A60E
	jcxz	@@3	;@0A610
@@2:	lodsb	;@0A612
	cmp	al, 2Eh	;@0A613
	je	@@3	;@0A615
	stosb	;@0A617
	loop	@@2	;@0A618
@@3:	pop	ds	;@0A61A
	mov	ax, di	;@0A61B
	mov	bx, DEF_TOKEN_TEXT+1	;@0A61D
	sub	ax, bx	;@0A620
	dec	bx	;@0A622
	mov	byte ptr [bx], al	;@0A623
	call	DEF_FIND_OR_ADD_NAME	;@0A625
	mov	ax, bx	;@0A628
	pop	di	;@0A62A
	pop	si	;@0A62B
	pop	cx	;@0A62C
	pop	bx	;@0A62D
	ret	;@0A62E
; DEF_FILL_DEFAULTS: after the .DEF file, fill in what it left out: the description (DESCRIPTION_ENTRY),
; the module name (DEF_NAME_ENTRY), and the program's kind.
DEF_FILL_DEFAULTS:	cmp	word ptr ds:[DESCRIPTION_ENTRY], 0	;@0A62F
	jne	@@1	;@0A634
	call	OUTPUT_FILE_NAME	;@0A636
	mov	word ptr ds:[DESCRIPTION_ENTRY], ax	;@0A639
@@1:	cmp	word ptr ds:[DEF_NAME_ENTRY], 0	;@0A63C
	jne	@@2	;@0A641
	call	DEFAULT_MODULE_NAME	;@0A643
	mov	word ptr ds:[DEF_NAME_ENTRY], ax	;@0A646
@@2:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0A649
	je	@@4	;@0A64E
	mov	al, 2	;@0A650
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2	;@0A652
	je	@@3	;@0A657
	mov	al, 1	;@0A659
@@3:	mov	byte ptr ds:[DEF_TARGET_OS], al	;@0A65B
	jmp	short @@6	;@0A65E
@@4:	cmp	byte ptr ds:[DEF_TARGET_OS], 2	;@0A660
	je	@@5	;@0A665
	mov	byte ptr ds:[OUTPUT_PLATFORM], 3	;@0A667
	jmp	short @@6	;@0A66C
@@5:	mov	byte ptr ds:[OUTPUT_PLATFORM], 2	;@0A66E
@@6:	cmp	byte ptr ds:[DEF_MODULE_KIND], 0	;@0A673
	jne	@@8	;@0A678
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0A67A
	je	@@7	;@0A67F
	mov	byte ptr ds:[DEF_MODULE_KIND], 1	;@0A681
	jmp	short @@8	;@0A686
@@7:	and	word ptr ds:[NE_PROGRAM_FLAGS], -3	;@0A688
	or	word ptr ds:[NE_PROGRAM_FLAGS], 8000h	;@0A68D
	or	word ptr ds:[DATA_ATTRIBUTES], 2	;@0A693
@@8:	ret	;@0A698
; DEF_TOKEN: the next token of the .DEF file (DEF_LEXER). A word is looked up as a keyword
; (FIND_DEF_KEYWORD: AL = 6 + its index, BX = its entry + 2); a word that is not one, or a
; quoted string, is entered in the .DEF names (DEF_FIND_OR_ADD_NAME), BX = its name entry. Line ends
; (token 1) are returned.
DEF_TOKEN:	push	es	;@0A699
	push	di	;@0A69A
	push	ds	;@0A69B
	pop	es	;@0A69C
	call	DEF_LEXER	;@0A69D
	cmp	al, TOKEN_STRING	;@0A6A0
	je	@@1	;@0A6A2
	cmp	al, TOKEN_WORD	;@0A6A4
	jne	@@2	;@0A6A6
	call	FIND_DEF_KEYWORD	;@0A6A8
	jae	@@2	;@0A6AB
@@1:	push	ax	;@0A6AD
	call	DEF_FIND_OR_ADD_NAME	;@0A6AE
	pop	ax	;@0A6B1
@@2:	pop	di	;@0A6B2
	pop	es	;@0A6B3
	ret	;@0A6B4
; COPY_KEYWORD_UPPER: copy the counted string at SI to DEF_KEYWORD_UPPER in upper case; SI
; then points to the copy (just past the count byte when the string is empty). For
; FIND_DEF_KEYWORD.
COPY_KEYWORD_UPPER:	push	ax	;@0A6B5
	push	cx	;@0A6B6
	push	di	;@0A6B7
	push	es	;@0A6B8
	xor	ax, ax	;@0A6B9
	lodsb	;@0A6BB
	mov	cx, ax	;@0A6BC
	jcxz	@@3	;@0A6BE
	push	ds	;@0A6C0
	pop	es	;@0A6C1
	mov	di, DEF_KEYWORD_UPPER	;@0A6C2
	stosb	;@0A6C5
@@1:	lodsb	;@0A6C6
	cmp	al, 61h	;@0A6C7
	jb	@@2	;@0A6C9
	cmp	al, 7Ah	;@0A6CB
	ja	@@2	;@0A6CD
	sub	al, 20h	;@0A6CF
@@2:	stosb	;@0A6D1
	loop	@@1	;@0A6D2
	mov	si, DEF_KEYWORD_UPPER	;@0A6D4
@@3:	pop	es	;@0A6D7
	pop	di	;@0A6D8
	pop	cx	;@0A6D9
	pop	ax	;@0A6DA
	ret	;@0A6DB
; READ_DEF_FILE frame: push bp / mov bp,sp / sub sp,0Ah; [bp-0Ah] unused. The DEF_* statement handlers are reached by jmp and use this frame (DEF_END_OF_FILE, DEF_EXETYPE, DEF_SEGMENT_ATTRIBUTES, DEF_EXPORTS).
RDF_EXPORT_COUNT	equ	-2	; exports read (DEF_EXPORTS); EXPORT_COUNT
RDF_ORDINAL_COUNT	equ	-4	; exports given an ordinal with @; subtracted to give UNNUMBERED_EXPORT_COUNT
RDF_KEYWORD_COUNT	equ	-6	; keywords after the current CODE or DATA statement; none is a syntax error
RDF_EXETYPE	equ	-8	; byte: the EXETYPE keyword's value, 0 = none; DEF_TARGET_OS, 1 by default
; READ_DEF_FILE: read the .DEF file section by section; a syntax error comes back here
; (the stack saved in [DEF_ERROR_SP]).
READ_DEF_FILE:	push	bp	;@0A6DC
	mov	bp, sp	;@0A6DD
	sub	sp, 0Ah	;@0A6DF
	push	ds	;@0A6E2
	push	si	;@0A6E3
	push	di	;@0A6E4
	mov	word ptr [bp+RDF_EXPORT_COUNT], 0	;@0A6E5
	mov	word ptr [bp+RDF_ORDINAL_COUNT], 0	;@0A6EA
	mov	byte ptr [bp+RDF_EXETYPE], 0	;@0A6EF
	mov	word ptr ds:[DEF_ERROR_SP], sp	;@0A6F3
	mov	word ptr ds:[DEF_FILE_HANDLE], bx	;@0A6F7
	xor	ax, ax	;@0A6FB
	mov	word ptr ds:[DEF_SEGMENT_LIST_TAIL], ax	;@0A6FD
	mov	word ptr ds:[IMPORT_LIST_TAIL], ax	;@0A700
; DEF_NEXT_SECTION: read the next token and dispatch it.
DEF_NEXT_SECTION:	call	DEF_TOKEN	;@0A703
; DEF_DISPATCH: the token in AL starts a statement: end of file, an empty line, or a keyword
; looked up in DEF_SECTIONS.
DEF_DISPATCH:	push	ds	;@0A706
	pop	es	;@0A707
	cmp	al, TOKEN_END	;@0A708
	je	DEF_END_OF_FILE	;@0A70A
	cmp	al, TOKEN_NEWLINE	;@0A70C
	je	DEF_NEXT_SECTION	;@0A70E
	cmp	al, TOKEN_KEYWORD	;@0A710
	jb	DEF_SYNTAX_ERROR	;@0A712
	push	es	;@0A714
	push	cs	;@0A715
	pop	es	;@0A716
	mov	di, offset DEF_SECTIONS	;@0A717
	mov	cx, 0Eh	;@0A71A
@@1:	scasw	;@0A71D
	je	@@2	;@0A71E
	inc	di	;@0A720
	inc	di	;@0A721
	loop	@@1	;@0A722
	pop	es	;@0A724
	jmp	short DEF_SYNTAX_ERROR	;@0A725
@@2:	pop	es	;@0A727
	jmp	word ptr cs:[di]	;@0A728
; DEF_SYNTAX_ERROR: leave the .DEF reader (DEF_ERROR_EXIT) with message 13 (M_DEF_SYNTAX,
; "Syntax error"), which TAKE_DEFINITION_FILE makes fatal.
DEF_SYNTAX_ERROR:	mov	ax, M_DEF_SYNTAX	;@0A72B
; DEF_ERROR_EXIT, DEF_RETURN: leave the .DEF reader (stack from DEF_ERROR_SP) with the error in
; AX and the line number in CX (DEF_LINE_NUMBER), or with none.
DEF_ERROR_EXIT:	mov	cx, word ptr ds:[DEF_LINE_NUMBER]	;@0A72E
	mov	sp, word ptr ds:[DEF_ERROR_SP]	;@0A732
	jmp	short DEF_RETURN	;@0A736
; DEF_END_OF_FILE: end of the .DEF file: DEF_MODULE_KIND minus 1 (now 0 library or none, 1
; application), the export counts, the program flags (NE_PROGRAM_FLAGS) from DATA or by default
; from the module kind, and the application type (EXETYPE, 1 by default).
DEF_END_OF_FILE:	mov	bx, DEF_MODULE_KIND	;@0A738
	cmp	byte ptr [bx], 0	;@0A73B
	je	@@1	;@0A73E
	dec	byte ptr [bx]	;@0A740
@@1:	mov	ax, word ptr [bp+RDF_EXPORT_COUNT]	;@0A742
	mov	word ptr ds:[EXPORT_COUNT], ax	;@0A745
	sub	ax, word ptr [bp+RDF_ORDINAL_COUNT]	;@0A748
	mov	word ptr ds:[UNNUMBERED_EXPORT_COUNT], ax	;@0A74B
	xor	ax, ax	;@0A74E
	test	word ptr ds:[DATA_ATTRIBUTES_GIVEN], 10h	;@0A750
	jne	@@3	;@0A756
	mov	si, 2	;@0A758
	cmp	byte ptr ds:[DEF_MODULE_KIND], 1	;@0A75B
	je	@@2	;@0A760
	mov	si, 1	;@0A762
@@2:	or	ax, si	;@0A765
@@3:	test	word ptr ds:[DATA_ATTRIBUTES], 20h	;@0A767
	je	@@4	;@0A76D
	or	ax, 2	;@0A76F
	jmp	short @@5	;@0A772
@@4:	test	word ptr ds:[DATA_ATTRIBUTES], 10h	;@0A774
	je	@@5	;@0A77A
	or	ax, 1	;@0A77C
@@5:	mov	word ptr ds:[NE_PROGRAM_FLAGS], ax	;@0A77F
	mov	al, byte ptr [bp+RDF_EXETYPE]	;@0A782
	cmp	al, 0	;@0A785
	jne	@@6	;@0A787
	mov	al, 1	;@0A789
@@6:	mov	byte ptr ds:[DEF_TARGET_OS], al	;@0A78B
	xor	ax, ax	;@0A78E
; DEF_RETURN: leave the .DEF reader (AX the error, 0 for none).
DEF_RETURN:	pop	di	;@0A790
	pop	si	;@0A791
	pop	ds	;@0A792
	mov	sp, bp	;@0A793
	pop	bp	;@0A795
	ret	;@0A796
; DEF_READ: the next 800h bytes of the .DEF file into DEF_FILE_BUFFER.
DEF_READ:	mov	dx, DEF_FILE_BUFFER	;@0A797
	mov	cx, 800h	;@0A79A
	mov	bx, word ptr ds:[DEF_FILE_HANDLE]	;@0A79D
	mov	ah, 3Fh	;@0A7A1
	call	DOS_CALL	;@0A7A3
ifdef	IDE
	push	ds	;+9957
	pop	es	;+9958
endif
	cmp	ax, 0FFFFh	;@0A7A6
	je	@@2	;@0A7A9
	mov	si, DEF_FILE_BUFFER	;@0A7AB
	or	ax, ax	;@0A7AE
	jne	@@1	;@0A7B0
	mov	ax, 1	;@0A7B2
	mov	byte ptr [si], 1Ah	;@0A7B5
@@1:	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A7B8
	add	ax, si	;@0A7BC
	mov	word ptr ds:[DEF_BUFFER_END], ax	;@0A7BE
	ret	;@0A7C1
@@2:	mov	ax, M_DEF_READ_ERROR	;@0A7C2
	jmp	DEF_ERROR_EXIT	;@0A7C5

; the lexer's handler for each character class (below)
DEF_CLASS_HANDLERS	dw	DEF_CLASS_BAD, DEF_CLASS_SPACE, DEF_CLASS_EOF, DEF_CLASS_NEWLINE, DEF_CLASS_NUMBER, DEF_CLASS_WORD, DEF_CLASS_PUNCT, DEF_CLASS_QUOTED, DEF_CLASS_COMMENT	;@0A7C8
; DEF_CHAR_CLASSES: the lexer's class of each character (a word index into DEF_CLASS_HANDLERS).
DEF_CHAR_CLASSES	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 6, 0, 0, 0, 0, 0, 0, 0	;@0A7DA
	db	0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 2, 0Ch, 0Eh, 0Ch, 0Ah, 0Ch, 0Ch
	db	0Eh, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch, 8, 8, 8, 8, 8, 8
	db	8, 8, 8, 8, 0Ch, 10h, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch, 0Ah, 0Ah, 0Ah, 0Ah
	db	0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah
	db	0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ch, 0Ch, 0Ch, 0Ch
	db	0Ah, 0Ch, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah
	db	0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah
	db	0Ah, 0Ah, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch
; DEF_LEXER: one token of the .DEF file, by the class of its first character
; (DEF_CHAR_CLASSES, DEF_CLASS_HANDLERS).
DEF_LEXER:	mov	si, word ptr ds:[DEF_BUFFER_POS]	;@0A85A
; DEF_LEXER_NEXT: the next character, refilling the buffer when it is used up.
DEF_LEXER_NEXT:	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A85E
	jb	@@1	;@0A862
	call	DEF_READ	;@0A864
@@1:	lodsb	;@0A867
	xor	ah, ah	;@0A868
	mov	bx, ax	;@0A86A
	jns	@@2	;@0A86C
	jmp	DEF_SYNTAX_ERROR	;@0A86E
@@2:	mov	bl, byte ptr cs:DEF_CHAR_CLASSES[bx]	;@0A871
	xor	bh, bh	;@0A876
	jmp	word ptr cs:DEF_CLASS_HANDLERS[bx]	;@0A878
; DEF_CLASS_BAD .. DEF_CLASS_QUOTED: the lexer's handlers by character class (DEF_CLASS_HANDLERS):
; a bad character, end of file (token 0), a line end (token 1, counted in [DEF_LINE_NUMBER]), white
; space, punctuation (token 5), a comment to the end of the line, a number, a word, a
; quoted string.
DEF_CLASS_BAD:	jmp	DEF_SYNTAX_ERROR	;@0A87D
; DEF_CLASS_EOF: end of file: token 0.
DEF_CLASS_EOF:	mov	ax, 0	;@0A880
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A883
	ret	;@0A887
; DEF_CLASS_NEWLINE: end of line: token 1 (counts the line).
DEF_CLASS_NEWLINE:	inc	word ptr ds:[DEF_LINE_NUMBER]	;@0A888
	mov	ax, 1	;@0A88C
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A88F
	ret	;@0A893
; DEF_CLASS_SPACE: white space, skipped.
DEF_CLASS_SPACE:	jmp	DEF_LEXER_NEXT	;@0A894
; DEF_CLASS_PUNCT: a punctuation character: token 5 with the character in AH ('@' followed by a word character starts a word, otherwise it is the '@' token, the ordinal mark).
DEF_CLASS_PUNCT:	cmp	al, 40h	;@0A896
	je	@@2	;@0A898
@@1:	mov	ah, al	;@0A89A
	mov	al, 5	;@0A89C
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A89E
	ret	;@0A8A2
@@2:	push	ax	;@0A8A3
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A8A4
	jb	@@3	;@0A8A8
	call	DEF_READ	;@0A8AA
@@3:	lodsb	;@0A8AD
	xor	ah, ah	;@0A8AE
	mov	di, ax	;@0A8B0
	dec	si	;@0A8B2
	pop	ax	;@0A8B3
	cmp	byte ptr cs:DEF_CHAR_CLASSES[di], 0Ah	;@0A8B4
	jne	@@1	;@0A8BA
	jmp	DEF_CLASS_WORD	;@0A8BC
; DEF_CLASS_COMMENT: ';' to the end of the line, skipped.
DEF_CLASS_COMMENT:	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A8BF
	jb	@@1	;@0A8C3
	call	DEF_READ	;@0A8C5
@@1:	lodsb	;@0A8C8
	cmp	al, 0Ah	;@0A8C9
	je	DEF_CLASS_NEWLINE	;@0A8CB
	cmp	al, 1Ah	;@0A8CD
	je	DEF_CLASS_NEWLINE	;@0A8CF
	jmp	DEF_CLASS_COMMENT	;@0A8D1
; DEF_CLASS_NUMBER: a number (decimal, or hex after 0x): token 4, value in BX; over 16 bits is a
; syntax error. bug (seen by running): after a leading 0 the next digit is counted
; twice: HEAPSIZE 012 gives 112.
DEF_CLASS_NUMBER:	xor	bx, bx	;@0A8D3
	cmp	al, 30h	;@0A8D5
	jne	@@2	;@0A8D7
	push	bx	;@0A8D9
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A8DA
	jb	@@1	;@0A8DE
	call	DEF_READ	;@0A8E0
@@1:	lodsb	;@0A8E3
	pop	bx	;@0A8E4
	cmp	al, 78h	;@0A8E5
	je	@@7	;@0A8E7
	cmp	al, 58h	;@0A8E9
	je	@@7	;@0A8EB
	xor	ah, ah	;@0A8ED
	mov	di, ax	;@0A8EF
	cmp	byte ptr cs:DEF_CHAR_CLASSES[di], 8	;@0A8F1
	jne	@@5	;@0A8F7
	dec	si	;@0A8F9
@@2:	xor	bx, bx	;@0A8FA
@@3:	and	ax, 0Fh	;@0A8FC
	xchg	ax, bx	;@0A8FF
	mul	word ptr cs:WORD_10	;@0A900
	jb	@@6	;@0A905
	add	bx, ax	;@0A907
	jb	@@6	;@0A909
	push	bx	;@0A90B
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A90C
	jb	@@4	;@0A910
	call	DEF_READ	;@0A912
@@4:	lodsb	;@0A915
	pop	bx	;@0A916
	xor	ah, ah	;@0A917
	mov	di, ax	;@0A919
	cmp	byte ptr cs:DEF_CHAR_CLASSES[di], 8	;@0A91B
	je	@@3	;@0A921
@@5:	dec	si	;@0A923
	mov	al, 4	;@0A924
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A926
	ret	;@0A92A
@@6:	jmp	DEF_SYNTAX_ERROR	;@0A92B
@@7:	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A92E
	jb	@@8	;@0A932
	call	DEF_READ	;@0A934
@@8:	lodsb	;@0A937
	call	HEX_VALUE	;@0A938
	jb	GOTO_DEF_SYNTAX_ERROR	;@0A93B
	xor	bx, bx	;@0A93D
@@9:	xchg	ax, bx	;@0A93F
	mul	word ptr cs:WORD_16	;@0A940
	jb	GOTO_DEF_SYNTAX_ERROR	;@0A945
	add	bx, ax	;@0A947
	jb	GOTO_DEF_SYNTAX_ERROR	;@0A949
	push	bx	;@0A94B
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A94C
	jb	@@10	;@0A950
	call	DEF_READ	;@0A952
@@10:	lodsb	;@0A955
	pop	bx	;@0A956
	call	HEX_VALUE	;@0A957
	jae	@@9	;@0A95A
	dec	si	;@0A95C
	mov	al, 4	;@0A95D
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A95F
	ret	;@0A963
; GOTO_DEF_SYNTAX_ERROR: DEF_SYNTAX_ERROR, for a jump from further away.
GOTO_DEF_SYNTAX_ERROR:	jmp	DEF_SYNTAX_ERROR	;@0A964
; DEF_CLASS_WORD: a word, gathered in DEF_TOKEN_TEXT: token 2.
DEF_CLASS_WORD:	mov	di, DEF_TOKEN_TEXT+1	;@0A967
@@1:	cmp	di, DEF_TOKEN_END	;@0A96A
	jae	GOTO_DEF_SYNTAX_ERROR	;@0A96E
	stosb	;@0A970
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A971
	jb	@@2	;@0A975
	call	DEF_READ	;@0A977
@@2:	lodsb	;@0A97A
	xor	ah, ah	;@0A97B
	mov	bx, ax	;@0A97D
	cmp	byte ptr cs:DEF_CHAR_CLASSES[bx], 0Ah	;@0A97F
	je	@@1	;@0A985
	cmp	byte ptr cs:DEF_CHAR_CLASSES[bx], 8	;@0A987
	je	@@1	;@0A98D
	cmp	al, 40h	;@0A98F
	je	@@1	;@0A991
	mov	bx, DEF_TOKEN_TEXT	;@0A993
	sub	di, bx	;@0A996
	dec	di	;@0A998
	mov	ax, di	;@0A999
	mov	byte ptr [bx], al	;@0A99B
	dec	si	;@0A99D
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A99E
	mov	al, 2	;@0A9A2
	ret	;@0A9A4
; DEF_CLASS_QUOTED: a quoted string, gathered in DEF_TOKEN_TEXT: token 3.
DEF_CLASS_QUOTED:	mov	di, DEF_TOKEN_TEXT+1	;@0A9A5
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A9A8
	jb	@@1	;@0A9AC
	call	DEF_READ	;@0A9AE
@@1:	lodsb	;@0A9B1
	jmp	short @@4	;@0A9B2
@@2:	cmp	di, DEF_TOKEN_END	;@0A9B4
	jae	@@5	;@0A9B8
	stosb	;@0A9BA
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A9BB
	jb	@@3	;@0A9BF
	call	DEF_READ	;@0A9C1
@@3:	lodsb	;@0A9C4
@@4:	cmp	al, 27h	;@0A9C5
	je	@@6	;@0A9C7
	cmp	al, 22h	;@0A9C9
	je	@@6	;@0A9CB
	xor	ah, ah	;@0A9CD
	mov	bx, ax	;@0A9CF
	cmp	byte ptr cs:DEF_CHAR_CLASSES[bx], 4	;@0A9D1
	je	@@5	;@0A9D7
	cmp	byte ptr cs:DEF_CHAR_CLASSES[bx], 6	;@0A9D9
	jne	@@2	;@0A9DF
@@5:	jmp	DEF_SYNTAX_ERROR	;@0A9E1
@@6:	inc	si	;@0A9E4
	mov	bx, DEF_TOKEN_TEXT	;@0A9E5
	sub	di, bx	;@0A9E8
	dec	di	;@0A9EA
	mov	ax, di	;@0A9EB
	mov	byte ptr [bx], al	;@0A9ED
	dec	si	;@0A9EF
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A9F0
	mov	al, 3	;@0A9F4
	ret	;@0A9F6
DEF_KEYWORDS	label	byte
	dw	offset DEF_KEYWORD_NAMES	;@0A9F7
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+6
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0Bh
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+10h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+1Ch
	db	7, 0, 0, 1, 0, 1
	dw	offset DEF_KEYWORD_NAMES+28h
	db	8, 0, 1, 0, 3, 0
	dw	offset DEF_KEYWORD_NAMES+2Dh
	db	5, 0, 4, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+39h
	db	5, 0, 4, 0, 4, 0
	dw	offset DEF_KEYWORD_NAMES+45h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+4Dh
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+55h
	db	7, 0, 80h, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+5Bh
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+64h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+6Ch
	db	4, 0, 8, 0, 8, 0
	dw	offset DEF_KEYWORD_NAMES+71h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+79h
	db	7, 0, 1, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+84h
	db	7, 0, 80h, 0, 80h, 0
	dw	offset DEF_KEYWORD_NAMES+8Ch
	db	7, 0, 80h, 0, 80h, 0
	dw	offset DEF_KEYWORD_NAMES+95h
	db	2, 0, 30h, 0, 30h, 0
	dw	offset DEF_KEYWORD_NAMES+9Eh
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0A3h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0AAh
	db	7, 0, 0, 1, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0B9h
	db	2, 0, 30h, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0BEh
	db	7, 0, 2, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0C8h
	db	8, 0, 1, 0, 1, 0
	dw	offset DEF_KEYWORD_NAMES+0CCh
	db	7, 0, 1, 0, 1, 0
	dw	offset DEF_KEYWORD_NAMES+0D4h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0DDh
	db	6, 0, 40h, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0E6h
	db	6, 0, 40h, 0, 40h, 0
	dw	offset DEF_KEYWORD_NAMES+0F0h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0F9h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+106h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+10Fh
	db	7, 0, 2, 0, 2, 0
	dw	offset DEF_KEYWORD_NAMES+116h
	db	2, 0, 30h, 0, 10h, 0
	dw	offset DEF_KEYWORD_NAMES+11Dh
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+127h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+12Ch
	db	8, 0, 1, 0, 2, 0
DEF_KEYWORD_NAMES	label	byte	; the counted keyword names the table points at
	db	5, 'CLASS', 4, 'CODE', 4, 'DATA', 0Bh, 'DESCRIPTION'
	db	0Bh, 'DISCARDABLE', 4, 'DOS4', 0Bh, 'EXECUTEONLY', 0Bh, 'EXECUTEREAD'
	db	7, 'EXETYPE', 7, 'EXPORTS', 5, 'FIXED', 8, 'HEAPSIZE', 7, 'IMPORTS'
	db	4, 'IOPL', 7, 'LIBRARY', 0Ah, 'LOADONCALL', 7, 'MOVABLE', 8, 'MOVEABLE'
	db	8, 'MULTIPLE', 4, 'NAME', 6, 'NODATA', 0Eh, 'NONDISCARDABLE', 4
	db	'NONE', 9, 'NONSHARED', 3, 'OS2', 7, 'PRELOAD', 8, 'PROTMODE'
	db	8, 'READONLY', 9, 'READWRITE', 8, 'REALMODE', 0Ch, 'RESIDENTNAME'
	db	8, 'SEGMENTS', 6, 'SHARED', 6, 'SINGLE', 9, 'STACKSIZE', 4, 'STUB'
	db	7, 'WINDOWS'
; FIND_DEF_KEYWORD: look the counted word at BX up in the .DEF keyword table (25h entries of
; 8 bytes at DEF_KEYWORDS), ignoring case. Found: carry clear, AX = 6 + its index (the token),
; BX = the entry + 2 (KW_* fields). Not found: carry set, AX and BX unchanged.
FIND_DEF_KEYWORD:	push	ax	;@0AC53
	mov	dx, bx	;@0AC54
	mov	al, byte ptr [bx]	;@0AC56
	xor	ah, ah	;@0AC58
	push	cs	;@0AC5A
	pop	es	;@0AC5B
	mov	bx, offset DEF_KEYWORDS	;@0AC5C
	mov	cx, 25h	;@0AC5F
@@1:	mov	di, word ptr es:[bx]	;@0AC62
	cmp	al, byte ptr es:[di]	;@0AC65
	je	@@4	;@0AC68
@@2:	add	bx, 8	;@0AC6A
	loop	@@1	;@0AC6D
	mov	bx, dx	;@0AC6F
	pop	ax	;@0AC71
	push	ds	;@0AC72
	pop	es	;@0AC73
	stc	;@0AC74
	ret	;@0AC75
@@3:	mov	si, dx	;@0AC76
	call	COPY_KEYWORD_UPPER	;@0AC78
	inc	si	;@0AC7B
	pop	di	;@0AC7C
	push	cx	;@0AC7D
	mov	cx, ax	;@0AC7E
	repe cmpsb	;@0AC80
	pop	cx	;@0AC82
	jne	@@2	;@0AC83
	jmp	short @@5	;@0AC85
@@4:	inc	di	;@0AC87
	push	di	;@0AC88
	push	cx	;@0AC89
	mov	si, dx	;@0AC8A
	inc	si	;@0AC8C
	mov	cx, ax	;@0AC8D
	repe cmpsb	;@0AC8F
	pop	cx	;@0AC91
	jne	@@3	;@0AC92
	add	sp, 2	;@0AC94
@@5:	add	sp, 2	;@0AC97
	lea	ax, [bx+2]	;@0AC9A
	sub	bx, offset DEF_KEYWORDS	;@0AC9D
	shr	bx, 1	;@0ACA1
	shr	bx, 1	;@0ACA3
	shr	bx, 1	;@0ACA5
	add	bx, 6	;@0ACA7
	xchg	ax, bx	;@0ACAA
	push	ds	;@0ACAB
	pop	es	;@0ACAC
	clc	;@0ACAD
	ret	;@0ACAE
; CLEAR_DEF_HASH: clear the .DEF reader's hash table (100h words at DEF_HASH_TABLE).
CLEAR_DEF_HASH:	mov	di, DEF_HASH_TABLE	;@0ACAF
	mov	cx, 100h	;@0ACB2
	xor	ax, ax	;@0ACB5
	rep stosw	;@0ACB7
	ret	;@0ACB9
; DEF_BUFFER_RESET: empty the .DEF file's buffer (DEF_BUFFER_POS and DEF_BUFFER_END at BX) and start at line 1.
DEF_BUFFER_RESET:	mov	word ptr ds:[DEF_BUFFER_POS], bx	;@0ACBA
	mov	word ptr ds:[DEF_BUFFER_END], bx	;@0ACBE
	mov	word ptr ds:[DEF_LINE_NUMBER], 1	;@0ACC2
	ret	;@0ACC8
; DEF_ADD_NAME: a copy of the name at BX (CX bytes) in the .DEF names' pool (DEF_NAME_POOL_SEG), with a
; zero link word in front; returns it in BX.
DEF_ADD_NAME:	mov	dx, cx	;@0ACC9
	add	dx, 3	;@0ACCB
	mov	di, dx	;@0ACCE
	push	di	;@0ACD0
	mov	di, DEF_NAME_POOL_SEG-4	;@0ACD1
	call	ALLOC_FROM_POOL	;@0ACD4
	jae	@@1	;@0ACD7
	call	FAIL_POOL_FULL	;@0ACD9
@@1:	xor	ax, ax	;@0ACDC
	stosw	;@0ACDE
	mov	si, bx	;@0ACDF
	mov	bx, di	;@0ACE1
	mov	al, cl	;@0ACE3
	stosb	;@0ACE5
	shr	cx, 1	;@0ACE6
	rep movsw	;@0ACE8
	rcl	cx, 1	;@0ACEA
	rep movsb	;@0ACEC
	push	ds	;@0ACEE
	pop	es	;@0ACEF
	ret	;@0ACF0
; DEF_FIND_OR_ADD_NAME: look up the counted name at BX in the .DEF name table (hash buckets,
; 100h words at DEF_HASH_TABLE, chained by the link word in front of each name) and add it
; (DEF_ADD_NAME) when it is not there; returns BX = its name entry in DEF_NAME_POOL_SEG.
DEF_FIND_OR_ADD_NAME:	mov	al, byte ptr [bx]	;@0ACF1
	xor	ah, ah	;@0ACF3
	inc	bx	;@0ACF5
	push	ax	;@0ACF6
	mov	cx, ax	;@0ACF7
	mov	si, bx	;@0ACF9
	xor	dx, dx	;@0ACFB
	jcxz	@@2	;@0ACFD
@@1:	lodsb	;@0ACFF
	xor	dl, al	;@0AD00
	add	dx, cx	;@0AD02
	rol	dx, 1	;@0AD04
	rol	dx, 1	;@0AD06
	rol	dx, 1	;@0AD08
	loop	@@1	;@0AD0A
@@2:	pop	cx	;@0AD0C
	and	dx, 1FEh	;@0AD0D
	mov	si, dx	;@0AD11
	add	si, DEF_HASH_TABLE	;@0AD13
	mov	dx, word ptr [si]	;@0AD17
	and	dx, dx	;@0AD19
	jne	@@3	;@0AD1B
	push	si	;@0AD1D
	call	DEF_ADD_NAME	;@0AD1E
	pop	si	;@0AD21
	mov	word ptr [si], bx	;@0AD22
	ret	;@0AD24
@@3:	xchg	bx, dx	;@0AD25
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0AD27
@@4:	cmp	cl, byte ptr es:[bx]	;@0AD2B
	je	@@6	;@0AD2E
	mov	ax, word ptr es:[bx-2]	;@0AD30
@@5:	and	ax, ax	;@0AD34
	je	@@7	;@0AD36
	mov	bx, ax	;@0AD38
	jmp	@@4	;@0AD3A
@@6:	lea	di, [bx+1]	;@0AD3C
	mov	si, dx	;@0AD3F
	mov	ax, cx	;@0AD41
	repe cmpsb	;@0AD43
	mov	cx, ax	;@0AD45
	mov	ax, word ptr es:[bx-2]	;@0AD47
	jne	@@5	;@0AD4B
	push	ds	;@0AD4D
	pop	es	;@0AD4E
	ret	;@0AD4F
@@7:	push	es	;@0AD50
	push	bx	;@0AD51
	mov	bx, dx	;@0AD52
	call	DEF_ADD_NAME	;@0AD54
	pop	si	;@0AD57
	pop	es	;@0AD58
	mov	word ptr es:[si-2], bx	;@0AD59
	push	ds	;@0AD5D
	pop	es	;@0AD5E
	ret	;@0AD5F
; DEF_LIBRARY: the LIBRARY statement (makes a DLL).
DEF_LIBRARY:	cmp	byte ptr ds:[DEF_MODULE_KIND], 0	;@0AD60
	jne	GOTO_DEF_SYNTAX_ERROR2	;@0AD65
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 2	;@0AD67
	je	DEF_MODULE_NAME	;@0AD6C
	mov	byte ptr ds:[DEF_MODULE_KIND], 1	;@0AD6E
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 0	;@0AD73
	jne	DEF_MODULE_NAME	;@0AD78
	mov	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0AD7A
	push	ax	;@0AD7F
	push	bx	;@0AD80
	mov	ax, 6C64h	;@0AD81
	mov	bl, 6Ch	;@0AD84
	call	SET_OUTPUT_EXT	;@0AD86
	pop	bx	;@0AD89
	pop	ax	;@0AD8A
	jmp	short DEF_MODULE_NAME	;@0AD8B
; DEF_NAME, DEF_LIBRARY: the NAME and LIBRARY statements (the program's kind, DEF_MODULE_KIND; LIBRARY
; also makes the output a .DLL when no output kind was given), then an optional module name,
; and the line must end. One that disagrees with the output kind already chosen (NAME for a
; DLL, LIBRARY for an EXE) gives only the module name; after one that set the kind, another
; is a syntax error. The handlers of DEF_SECTIONS are keyed by token: a keyword's number plus 6.
DEF_NAME:	cmp	byte ptr ds:[DEF_MODULE_KIND], 0	;@0AD8D
	jne	GOTO_DEF_SYNTAX_ERROR2	;@0AD92
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0AD94
	je	DEF_MODULE_NAME	;@0AD99
	mov	byte ptr ds:[DEF_MODULE_KIND], 2	;@0AD9B
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 0	;@0ADA0
	je	DEF_MODULE_NAME	;@0ADA5
	mov	byte ptr ds:[OUTPUT_FILE_KIND], 2	;@0ADA7
; DEF_MODULE_NAME: the module name after NAME or LIBRARY, if any.
DEF_MODULE_NAME:	call	DEF_TOKEN	;@0ADAC
	cmp	al, TOKEN_WORD	;@0ADAF
	jne	DEF_END_STATEMENT_AL	;@0ADB1
	mov	word ptr ds:[DEF_NAME_ENTRY], bx	;@0ADB3
; DEF_END_STATEMENT: the token after a statement must end the line (or the file).
DEF_END_STATEMENT:	call	DEF_TOKEN	;@0ADB7
; DEF_END_STATEMENT_AL: as DEF_END_STATEMENT, with the token already in AL.
DEF_END_STATEMENT_AL:	cmp	al, TOKEN_END	;@0ADBA
	je	@@1	;@0ADBC
	cmp	al, TOKEN_NEWLINE	;@0ADBE
	jne	GOTO_DEF_SYNTAX_ERROR2	;@0ADC0
	jmp	DEF_NEXT_SECTION	;@0ADC2
@@1:	jmp	DEF_DISPATCH	;@0ADC5
; GOTO_DEF_SYNTAX_ERROR2: DEF_SYNTAX_ERROR, for a short jump from nearby.
GOTO_DEF_SYNTAX_ERROR2:	jmp	DEF_SYNTAX_ERROR	;@0ADC8
; DEF_DESCRIPTION: the DESCRIPTION statement: a quoted string (DESCRIPTION_ENTRY).
DEF_DESCRIPTION:	call	DEF_TOKEN	;@0ADCB
	cmp	al, TOKEN_STRING	;@0ADCE
	jne	GOTO_DEF_SYNTAX_ERROR2	;@0ADD0
	mov	word ptr ds:[DESCRIPTION_ENTRY], bx	;@0ADD2
	jmp	DEF_END_STATEMENT	;@0ADD6
; DEF_EXETYPE: the EXETYPE statement: a keyword with the flag 8 (OS2, WINDOWS, DOS4).
DEF_EXETYPE:	call	DEF_TOKEN	;@0ADD8
	cmp	al, TOKEN_KEYWORD	;@0ADDB
	jb	GOTO_DEF_SYNTAX_ERROR2	;@0ADDD
	test	byte ptr cs:[bx], 8	;@0ADDF
	je	GOTO_DEF_SYNTAX_ERROR2	;@0ADE3
	mov	ax, word ptr cs:[bx+KW_VALUE]	;@0ADE5
	mov	byte ptr [bp+RDF_EXETYPE], al	;@0ADE9
	jmp	DEF_END_STATEMENT	;@0ADEC
; DEF_STUB: the STUB statement: the stub's file name (STUB_FILE_NAME).
DEF_STUB:	call	DEF_TOKEN	;@0ADEE
	cmp	al, TOKEN_WORD	;@0ADF1
	je	@@1	;@0ADF3
	cmp	al, TOKEN_STRING	;@0ADF5
	jne	GOTO_DEF_SYNTAX_ERROR2	;@0ADF7
@@1:	mov	word ptr ds:[STUB_FILE_NAME], bx	;@0ADF9
	jmp	DEF_END_STATEMENT	;@0ADFD
; DEF_PROTMODE, DEF_REALMODE: the PROTMODE and REALMODE statements (PROTMODE_FLAG).
DEF_PROTMODE:	mov	byte ptr ds:[PROTMODE_FLAG], 1	;@0ADFF
	jmp	DEF_END_STATEMENT	;@0AE04
; DEF_REALMODE: the REALMODE statement.
DEF_REALMODE:	mov	byte ptr ds:[PROTMODE_FLAG], 0	;@0AE06
	jmp	DEF_END_STATEMENT	;@0AE0B
; DEF_ATTRIBUTE_ERROR: leave the .DEF reader with message 16 ("Incompatible attribute"): an attribute of a group that
; the statement already gave.
DEF_ATTRIBUTE_ERROR:	mov	ax, M_DEF_BAD_ATTRIBUTE	;@0AE0D
	jmp	DEF_ERROR_EXIT	;@0AE10
; DEF_CODE, DEF_DATA: the CODE and DATA statements: the default attributes of code (CODE_ATTRIBUTES)
; or data (DATA_ATTRIBUTES) segments, from the keywords that follow.
DEF_CODE:	mov	cl, 1	;@0AE13
	mov	di, CODE_ATTRIBUTES	;@0AE15
	mov	si, CODE_ATTRIBUTES_GIVEN	;@0AE18
	jmp	short DEF_SEGMENT_ATTRIBUTES	;@0AE1B
; DEF_DATA: the DATA statement.
DEF_DATA:	mov	cl, 2	;@0AE1D
	mov	di, DATA_ATTRIBUTES	;@0AE1F
	mov	si, DATA_ATTRIBUTES_GIVEN	;@0AE22
; DEF_SEGMENT_ATTRIBUTES: (CODE, DATA) read the attribute keywords into [DI], noting the groups given in [SI].
DEF_SEGMENT_ATTRIBUTES:	xor	dx, dx	;@0AE25
	mov	word ptr [bp+RDF_KEYWORD_COUNT], dx	;@0AE27
@@1:	push	di	;@0AE2A
	push	cx	;@0AE2B
	push	dx	;@0AE2C
	push	si	;@0AE2D
	call	DEF_TOKEN	;@0AE2E
	pop	si	;@0AE31
	pop	dx	;@0AE32
	pop	cx	;@0AE33
	pop	di	;@0AE34
	cmp	al, TOKEN_END	;@0AE35
	je	@@2	;@0AE37
	cmp	al, TOKEN_NEWLINE	;@0AE39
	je	@@2	;@0AE3B
	cmp	al, TOKEN_KEYWORD	;@0AE3D
	jb	GOTO_DEF_SYNTAX_ERROR2	;@0AE3F
	test	byte ptr cs:[bx], cl	;@0AE41
	je	GOTO_DEF_SYNTAX_ERROR2	;@0AE44
	mov	ax, word ptr cs:[bx+KW_GROUP]	;@0AE46
	test	word ptr [si], ax	;@0AE4A
	jne	DEF_ATTRIBUTE_ERROR	;@0AE4C
	or	word ptr [si], ax	;@0AE4E
	not	ax	;@0AE50
	and	dx, ax	;@0AE52
	or	dx, word ptr cs:[bx+KW_VALUE]	;@0AE54
	inc	word ptr [bp+RDF_KEYWORD_COUNT]	;@0AE58
	jmp	@@1	;@0AE5B
@@2:	cmp	word ptr [bp+RDF_KEYWORD_COUNT], 0	;@0AE5D
	jne	@@3	;@0AE61
	jmp	GOTO_DEF_SYNTAX_ERROR2	;@0AE63
@@3:	mov	word ptr [di], dx	;@0AE66
	jmp	DEF_NEXT_SECTION	;@0AE68
; DEF_HEAPSIZE, DEF_STACKSIZE: the HEAPSIZE (DEF_HEAP_SIZE) and STACKSIZE (DEF_STACK_SIZE) statements: a
; number.
DEF_HEAPSIZE:	mov	di, DEF_HEAP_SIZE	;@0AE6B
	jmp	short DEF_SIZE_VALUE	;@0AE6E
; DEF_STACKSIZE: the STACKSIZE statement.
DEF_STACKSIZE:	mov	di, DEF_STACK_SIZE	;@0AE70
; DEF_SIZE_VALUE: (HEAPSIZE, STACKSIZE) a number into [DI].
DEF_SIZE_VALUE:	push	di	;@0AE73
	call	DEF_TOKEN	;@0AE74
	pop	di	;@0AE77
	cmp	al, TOKEN_NUMBER	;@0AE78
	jne	GOTO_DEF_SYNTAX_ERROR3	;@0AE7A
	mov	word ptr [di], bx	;@0AE7C
	jmp	DEF_END_STATEMENT	;@0AE7E
; GOTO_DEF_DISPATCH: DEF_DISPATCH, for a short jump from nearby.
GOTO_DEF_DISPATCH:	jmp	DEF_DISPATCH	;@0AE81
; DEF_SEGMENTS: the SEGMENTS statement: one line per segment, a name and its attributes, until
; a keyword starts the next statement.
DEF_SEGMENTS:	call	DEF_TOKEN	;@0AE84
	cmp	al, TOKEN_END	;@0AE87
	je	GOTO_DEF_DISPATCH	;@0AE89
	cmp	al, TOKEN_NEWLINE	;@0AE8B
	je	DEF_SEGMENTS	;@0AE8D
	cmp	al, TOKEN_KEYWORD	;@0AE8F
	jae	GOTO_DEF_DISPATCH	;@0AE91
	cmp	al, TOKEN_WORD	;@0AE93
	je	@@1	;@0AE95
	cmp	al, TOKEN_STRING	;@0AE97
	jne	GOTO_DEF_SYNTAX_ERROR3	;@0AE99
@@1:	mov	di, 0Ch	;@0AE9B
	push	di	;@0AE9E
	mov	di, DEF_RECORD_POOL_SEG-4	;@0AE9F
	call	ALLOC_FROM_POOL	;@0AEA2
	jae	@@2	;@0AEA5
	call	FAIL_POOL_FULL	;@0AEA7
@@2:	push	di	;@0AEAA
	mov	cx, 6	;@0AEAB
	xor	ax, ax	;@0AEAE
	rep stosw	;@0AEB0
	pop	di	;@0AEB2
	mov	si, word ptr ds:[DEF_SEGMENT_LIST_TAIL]	;@0AEB3
	and	si, si	;@0AEB7
	jne	DEF_SEGMENT_LINK	;@0AEB9
	mov	word ptr ds:[DEF_SEGMENT_LIST], di	;@0AEBB
	jmp	short DEF_SEGMENT_FIRST	;@0AEBF
; GOTO_DEF_SYNTAX_ERROR3: DEF_SYNTAX_ERROR, for a short jump from nearby.
GOTO_DEF_SYNTAX_ERROR3:	jmp	DEF_SYNTAX_ERROR	;@0AEC1
; DEF_SEGMENT_LINK: link the new SEGMENTS entry DI in the list, and read its class and attributes.
DEF_SEGMENT_LINK:	mov	word ptr es:[si], di	;@0AEC4
; DEF_SEGMENT_FIRST: (every SEGMENTS entry: DEF_SEGMENT_LINK falls through here; the first jumps here)
; the entry DI becomes the tail; store its name, the optional CLASS 'name', an optional number, and the
; attribute keywords as DSEG_ATTR_MASK/DSEG_ATTR_VALUE (two keywords of one group are an incompatible attribute; a
; keyword not allowed in SEGMENTS is a syntax error).
DEF_SEGMENT_FIRST:	mov	word ptr ds:[DEF_SEGMENT_LIST_TAIL], di	;@0AEC7
	mov	word ptr es:[di+DSEG_NAME], bx	;@0AECB
	call	DEF_TOKEN	;@0AECF
	cmp	al, TOKEN_KEYWORD	;@0AED2
	jne	@@1	;@0AED4
	call	DEF_TOKEN	;@0AED6
	cmp	al, TOKEN_STRING	;@0AED9
	jne	GOTO_DEF_SYNTAX_ERROR3	;@0AEDB
	mov	word ptr es:[di+DSEG_CLASS], bx	;@0AEDD
	call	DEF_TOKEN	;@0AEE1
@@1:	cmp	al, TOKEN_NUMBER	;@0AEE4
	jne	@@2	;@0AEE6
	mov	word ptr es:[di+DSEG_NUMBER], bx	;@0AEE8
	call	DEF_TOKEN	;@0AEEC
@@2:	xor	cx, cx	;@0AEEF
	xor	dx, dx	;@0AEF1
@@3:	cmp	al, TOKEN_END	;@0AEF3
	je	@@5	;@0AEF5
	cmp	al, TOKEN_NEWLINE	;@0AEF7
	je	@@5	;@0AEF9
	cmp	al, TOKEN_KEYWORD	;@0AEFB
	jb	GOTO_DEF_SYNTAX_ERROR3	;@0AEFD
	test	byte ptr cs:[bx], 4	;@0AEFF
	je	GOTO_DEF_SYNTAX_ERROR3	;@0AF03
	mov	ax, word ptr cs:[bx+KW_GROUP]	;@0AF05
	test	cx, ax	;@0AF09
	je	@@4	;@0AF0B
	jmp	DEF_ATTRIBUTE_ERROR	;@0AF0D
@@4:	or	cx, ax	;@0AF10
	not	ax	;@0AF12
	and	dx, ax	;@0AF14
	or	dx, word ptr cs:[bx+KW_VALUE]	;@0AF16
	push	cx	;@0AF1A
	push	dx	;@0AF1B
	call	DEF_TOKEN	;@0AF1C
	pop	dx	;@0AF1F
	pop	cx	;@0AF20
	jmp	@@3	;@0AF21
@@5:	mov	word ptr es:[di+DSEG_ATTR_MASK], cx	;@0AF23
	mov	word ptr es:[di+DSEG_ATTR_VALUE], dx	;@0AF27
	jmp	DEF_SEGMENTS	;@0AF2B
; GOTO_DEF_DISPATCH2: DEF_DISPATCH, for a short jump from nearby.
GOTO_DEF_DISPATCH2:	jmp	DEF_DISPATCH	;@0AF2E
; GOTO_DEF_SYNTAX_ERROR4: DEF_SYNTAX_ERROR, for a short jump from nearby.
GOTO_DEF_SYNTAX_ERROR4:	jmp	DEF_SYNTAX_ERROR	;@0AF31
; DEF_EXPORTS: the EXPORTS statement: one line per export, until a keyword starts the next
; statement. bug (read, not run): 256 parameter words are let through, and kept as 0.
DEF_EXPORTS:	call	DEF_TOKEN	;@0AF34
@@1:	cmp	al, TOKEN_END	;@0AF37
	je	GOTO_DEF_DISPATCH2	;@0AF39
	cmp	al, TOKEN_NEWLINE	;@0AF3B
	je	DEF_EXPORTS	;@0AF3D
	cmp	al, TOKEN_KEYWORD	;@0AF3F
	jae	GOTO_DEF_DISPATCH2	;@0AF41
	cmp	al, TOKEN_WORD	;@0AF43
	jne	GOTO_DEF_SYNTAX_ERROR4	;@0AF45
	mov	cx, 0Ah	;@0AF47
	xor	ax, ax	;@0AF4A
	push	ds	;@0AF4C
	pop	es	;@0AF4D
	push	di	;@0AF4E
	mov	di, NEW_EXPORT_RECORD	;@0AF4F
	rep stosb	;@0AF52
	pop	di	;@0AF54
	mov	word ptr ds:[NEW_EXPORT_NAME], bx	;@0AF55
	call	DEF_TOKEN	;@0AF59
	cmp	al, TOKEN_PUNCT	;@0AF5C
	jne	@@2	;@0AF5E
	cmp	ah, 3Dh	;@0AF60
	jne	@@3	;@0AF63
	call	DEF_TOKEN	;@0AF65
	cmp	al, TOKEN_WORD	;@0AF68
	jne	GOTO_DEF_SYNTAX_ERROR4	;@0AF6A
	mov	word ptr ds:[NEW_EXPORT_INTERNAL], bx	;@0AF6C
	call	DEF_TOKEN	;@0AF70
@@2:	cmp	al, TOKEN_PUNCT	;@0AF73
	jne	@@4	;@0AF75
@@3:	cmp	ah, 40h	;@0AF77
	jne	GOTO_DEF_SYNTAX_ERROR4	;@0AF7A
	call	DEF_TOKEN	;@0AF7C
	cmp	al, TOKEN_NUMBER	;@0AF7F
	jne	GOTO_DEF_SYNTAX_ERROR4	;@0AF81
	inc	word ptr [bp+RDF_ORDINAL_COUNT]	;@0AF83
	mov	word ptr ds:[NEW_EXPORT_ORDINAL], bx	;@0AF86
	or	byte ptr ds:[NEW_EXPORT_FLAGS], 8	;@0AF8A
	call	DEF_TOKEN	;@0AF8F
@@4:	cmp	al, TOKEN_RESIDENTNAME	;@0AF92
	jne	@@5	;@0AF94
	or	byte ptr ds:[NEW_EXPORT_FLAGS], 1	;@0AF96
	call	DEF_TOKEN	;@0AF9B
@@5:	cmp	al, TOKEN_NODATA	;@0AF9E
	jne	@@6	;@0AFA0
	or	byte ptr ds:[NEW_EXPORT_FLAGS], 2	;@0AFA2
	call	DEF_TOKEN	;@0AFA7
@@6:	cmp	al, TOKEN_NUMBER	;@0AFAA
	jne	@@7	;@0AFAC
	cmp	bx, 100h	;@0AFAE
	ja	@@14	;@0AFB2
	mov	byte ptr ds:[NEW_EXPORT_PARAM_WORDS], bl	;@0AFB4
	or	byte ptr ds:[NEW_EXPORT_FLAGS], 4	;@0AFB8
	call	DEF_TOKEN	;@0AFBD
@@7:	push	ax	;@0AFC0
	cmp	word ptr ds:[NEW_EXPORT_INTERNAL], 0	;@0AFC1
	jne	@@8	;@0AFC6
	mov	ax, word ptr ds:[NEW_EXPORT_NAME]	;@0AFC8
	mov	word ptr ds:[NEW_EXPORT_INTERNAL], ax	;@0AFCB
@@8:	call	FIND_DUPLICATE_EXPORT	;@0AFCE
	or	ax, ax	;@0AFD1
	jne	@@13	;@0AFD3
	inc	word ptr [bp+RDF_EXPORT_COUNT]	;@0AFD5
	push	cx	;@0AFD8
	push	si	;@0AFD9
	mov	di, 0Ah	;@0AFDA
	push	di	;@0AFDD
	mov	di, DEF_RECORD_POOL_SEG-4	;@0AFDE
	call	ALLOC_FROM_POOL	;@0AFE1
	jae	@@9	;@0AFE4
	call	FAIL_POOL_FULL	;@0AFE6
@@9:	push	di	;@0AFE9
	mov	cx, 5	;@0AFEA
	mov	si, NEW_EXPORT_RECORD	;@0AFED
	rep movsw	;@0AFF0
	pop	di	;@0AFF2
	mov	si, word ptr ds:[EXPORT_LIST_TAIL]	;@0AFF3
	and	si, si	;@0AFF7
	jne	@@10	;@0AFF9
	mov	word ptr ds:[EXPORT_LIST], di	;@0AFFB
	jmp	short @@11	;@0AFFF
@@10:	mov	word ptr es:[si], di	;@0B001
@@11:	mov	word ptr ds:[EXPORT_LIST_TAIL], di	;@0B004
	pop	si	;@0B008
	pop	cx	;@0B009
@@12:	pop	ax	;@0B00A
	jmp	@@1	;@0B00B
@@13:	call	DEF_WARNING	;@0B00E
	jmp	@@12	;@0B011
@@14:	jmp	DEF_SYNTAX_ERROR	;@0B013
; GOTO_DEF_DISPATCH3: DEF_DISPATCH, for a short jump from nearby.
GOTO_DEF_DISPATCH3:	jmp	DEF_DISPATCH	;@0B016
; DEF_IMPORTS: the IMPORTS statement: one line per import, until a keyword starts the next
; statement.
DEF_IMPORTS:	call	DEF_TOKEN	;@0B019
	cmp	al, TOKEN_END	;@0B01C
	je	GOTO_DEF_DISPATCH3	;@0B01E
	cmp	al, TOKEN_NEWLINE	;@0B020
	je	DEF_IMPORTS	;@0B022
	cmp	al, TOKEN_KEYWORD	;@0B024
	jae	GOTO_DEF_DISPATCH3	;@0B026
	cmp	al, TOKEN_WORD	;@0B028
	je	@@1	;@0B02A
	jmp	@@7	;@0B02C
@@1:	mov	cx, 0Ah	;@0B02F
	xor	ax, ax	;@0B032
	push	ds	;@0B034
	pop	es	;@0B035
	push	di	;@0B036
	mov	di, NEW_IMPORT_RECORD	;@0B037
	rep stosb	;@0B03A
	pop	di	;@0B03C
	push	bx	;@0B03D
	call	DEF_TOKEN	;@0B03E
	pop	dx	;@0B041
	cmp	al, TOKEN_PUNCT	;@0B042
	jne	@@2	;@0B044
	cmp	ah, 3Dh	;@0B046
	jne	@@2	;@0B049
	mov	word ptr ds:[IMPORT_INTERNAL_NAME], dx	;@0B04B
	call	DEF_TOKEN	;@0B04F
	cmp	al, TOKEN_WORD	;@0B052
	jne	@@7	;@0B054
	push	bx	;@0B056
	call	DEF_TOKEN	;@0B057
	pop	dx	;@0B05A
@@2:	mov	word ptr ds:[DEF_IMPORT_MODULE], dx	;@0B05B
	cmp	al, TOKEN_PUNCT	;@0B05F
	jne	@@7	;@0B061
	cmp	ah, 2Eh	;@0B063
	jne	@@7	;@0B066
	call	DEF_TOKEN	;@0B068
	cmp	al, TOKEN_NUMBER	;@0B06B
	je	@@3	;@0B06D
	cmp	al, TOKEN_WORD	;@0B06F
	jne	@@7	;@0B071
	mov	word ptr ds:[DEF_IMPORT_ENTRY], bx	;@0B073
	jmp	short @@4	;@0B077
@@3:	cmp	word ptr ds:[IMPORT_INTERNAL_NAME], 0	;@0B079
	je	@@11	;@0B07E
	mov	word ptr ds:[DEF_IMPORT_ORDINAL], bx	;@0B080
@@4:	cmp	word ptr ds:[IMPORT_INTERNAL_NAME], 0	;@0B084
	jne	@@5	;@0B089
	mov	ax, word ptr ds:[DEF_IMPORT_ENTRY]	;@0B08B
	mov	word ptr ds:[IMPORT_INTERNAL_NAME], ax	;@0B08E
@@5:	call	FIND_DUPLICATE_IMPORT	;@0B091
	or	ax, ax	;@0B094
	jne	@@12	;@0B096
	mov	di, 0Ah	;@0B098
	push	di	;@0B09B
	mov	di, DEF_RECORD_POOL_SEG-4	;@0B09C
	call	ALLOC_FROM_POOL	;@0B09F
	jae	@@6	;@0B0A2
	call	FAIL_POOL_FULL	;@0B0A4
@@6:	push	di	;@0B0A7
	mov	si, NEW_IMPORT_RECORD	;@0B0A8
	mov	cx, 5	;@0B0AB
	rep movsw	;@0B0AE
	pop	di	;@0B0B0
	mov	si, word ptr ds:[IMPORT_LIST_TAIL]	;@0B0B1
	and	si, si	;@0B0B5
	jne	@@8	;@0B0B7
	mov	word ptr ds:[IMPORT_LIST], di	;@0B0B9
	jmp	short @@9	;@0B0BD
@@7:	jmp	DEF_SYNTAX_ERROR	;@0B0BF
@@8:	mov	word ptr es:[si], di	;@0B0C2
@@9:	mov	word ptr ds:[IMPORT_LIST_TAIL], di	;@0B0C5
@@10:	call	DEF_TOKEN	;@0B0C9
	jmp	DEF_IMPORTS	;@0B0CC
@@11:	mov	ax, M_DEF_NO_INTERNAL_NAME	;@0B0CF
	jmp	DEF_ERROR_EXIT	;@0B0D2
@@12:	call	DEF_WARNING	;@0B0D5
	jmp	@@10	;@0B0D8
; DEF_WARNING: warning AX about the .DEF file (named in DEF_FILE_LIST).
DEF_WARNING:	push	bx	;@0B0DA
	push	si	;@0B0DB
	push	word ptr ds:[DEF_LINE_NUMBER]	;@0B0DC
	mov	si, word ptr ds:[DEF_FILE_LIST]	;@0B0E0
	add	si, 2	;@0B0E4
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0B0E7
	mov	ds, word ptr [bx]	;@0B0EB
	push	ds	;@0B0ED
	push	si	;@0B0EE
	mov	ds, word ptr TABLES_SEGMENT	;@0B0EF
	mov	bx, ax	;@0B0F4
	mov	ax, 6	;@0B0F6
	push	ax	;@0B0F9
	mov	ax, bx	;@0B0FA
	push	ax	;@0B0FC
	call	WARNING	;@0B0FD
	pop	si	;@0B100
	pop	bx	;@0B101
	ret	;@0B102
; CREATE_RESIDENT_TABLE: the NE resident-names table (RESIDENT_NAMES_SIZE): the module name (DEF_NAME_ENTRY) with
; ordinal 0 first, then each export that has RESIDENTNAME or no ordinal given (dropped exports, ordinal
; FFFFh, are left out), then a 0 byte; CX = its size.
CREATE_RESIDENT_TABLE:	push	es	;@0B103
	push	si	;@0B104
	push	di	;@0B105
	mov	di, RESIDENT_NAMES_SIZE-2	;@0B106
	call	SET_UP_POOL	;@0B109
	mov	si, word ptr ds:[DEF_NAME_ENTRY]	;@0B10C
	xor	cx, cx	;@0B110
	push	bx	;@0B112
	push	dx	;@0B113
	xor	dx, dx	;@0B114
	xor	bx, bx	;@0B116
	call	ADD_RESIDENT_NAME	;@0B118
	pop	dx	;@0B11B
	pop	bx	;@0B11C
	mov	bx, word ptr ds:[EXPORT_LIST]	;@0B11D
	jmp	short @@4	;@0B121
@@1:	mov	bx, word ptr es:[bx]	;@0B123
	jmp	short @@4	;@0B126
@@2:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B128
	mov	si, word ptr es:[bx+EX_NAME]	;@0B12C
	mov	cx, word ptr es:[bx+EX_ORDINAL]	;@0B130
	cmp	cx, -1	;@0B134
	je	@@1	;@0B137
	mov	al, byte ptr es:[bx+EX_FLAGS]	;@0B139
	test	al, 1	;@0B13D
	jne	@@3	;@0B13F
	test	al, 8	;@0B141
	jne	@@1	;@0B143
@@3:	mov	bx, word ptr es:[bx]	;@0B145
	push	bx	;@0B148
	push	dx	;@0B149
	xor	dx, dx	;@0B14A
	mov	bx, ax	;@0B14C
	call	ADD_RESIDENT_NAME	;@0B14E
	pop	dx	;@0B151
	pop	bx	;@0B152
@@4:	or	bx, bx	;@0B153
	jne	@@2	;@0B155
	mov	di, 1	;@0B157
	push	di	;@0B15A
	mov	di, RESIDENT_NAMES_SIZE-2	;@0B15B
	call	ALLOC_FROM_POOL	;@0B15E
	jae	@@5	;@0B161
	call	FAIL_POOL_FULL	;@0B163
@@5:	mov	byte ptr es:[di], 0	;@0B166
	mov	cx, word ptr ds:[RESIDENT_NAMES_SIZE]	;@0B16A
	pop	di	;@0B16E
	pop	si	;@0B16F
	pop	es	;@0B170
	ret	;@0B171
; BUILD_ENTRY_TABLE frame: push bp / mov bp,sp / sub sp,14h; no arguments. Its near helpers SAME_BUNDLE, NEW_BUNDLE, ADD_FIXED_ENTRY, ADD_MOVABLE_ENTRY and SKIP_ORDINALS_BUNDLE use this frame through BP; BP is also loaded with offset ORDINAL_BELOW for SORT.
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
; BUILD_ENTRY_TABLE: the NE entry table (ENTRY_TABLE_SEG): the exports sorted by ordinal (ORDINAL_BELOW),
; in bundles of entries of one segment ([bp+BET_BUNDLE_KIND] the current bundle's kind, [bp+BET_BUNDLE_HEAD]
; its head), gaps skipped by SKIP_ORDINALS_BUNDLE, a repeated ordinal warned by DUPLICATE_ORDINAL. In real
; mode (PROTMODE_FLAG not 1) it then adds a movable entry for each public of a linked module in a movable
; segment (not absolute, imported or exported, SY_FLAGS & A2h), and one at offset 0 for each movable frame.
; Ends with a 0 word; AX = ENTRY_TABLE_SIZE. Internal errors 5 (export not resolved) and 7 (symbol
; without segment).
BUILD_ENTRY_TABLE:	push	bp	;@0B172
	mov	bp, sp	;@0B173
	sub	sp, 14h	;@0B175
	push	di	;@0B178
	push	si	;@0B179
	push	es	;@0B17A
	push	bx	;@0B17B
	push	cx	;@0B17C
	push	dx	;@0B17D
	mov	byte ptr [bp+BET_BUNDLE_KIND], 0FFh	;@0B17E
	mov	di, ENTRY_TABLE_SIZE-2	;@0B182
	call	SET_UP_POOL	;@0B185
	cmp	word ptr ds:[EXPORT_LIST_SEG], -1	;@0B188
	jne	@@1	;@0B18D
	mov	di, EXPORT_LIST_END-2	;@0B18F
	call	SET_UP_POOL	;@0B192
	jmp	short @@2	;@0B195
@@1:	mov	word ptr ds:[EXPORT_LIST_END], 0	;@0B197
@@2:	mov	si, word ptr ds:[EXPORT_LIST]	;@0B19D
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B1A1
	jmp	short @@6	;@0B1A5
@@3:	cmp	word ptr es:[si+EX_ORDINAL], -1	;@0B1A7
	je	@@5	;@0B1AC
	mov	di, 2	;@0B1AE
	push	di	;@0B1B1
	mov	di, EXPORT_LIST_END-2	;@0B1B2
	call	ALLOC_FROM_POOL	;@0B1B5
	jae	@@4	;@0B1B8
	call	FAIL_POOL_FULL	;@0B1BA
@@4:	mov	word ptr es:[di], si	;@0B1BD
@@5:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B1C0
	mov	si, word ptr es:[si]	;@0B1C4
@@6:	or	si, si	;@0B1C7
	jne	@@3	;@0B1C9
	push	bp	;@0B1CB
	mov	bp, offset ORDINAL_BELOW	;@0B1CC
	mov	cx, word ptr ds:[EXPORT_LIST_END]	;@0B1CF
	LOADTAB	es, <EXPORT_LIST_SEG>	;@0B1D3
	call	SORT	;@0B1D7
	pop	bp	;@0B1DA
	xor	di, di	;@0B1DB
	mov	word ptr [bp+BET_EXPORT_INDEX], di	;@0B1DD
	mov	word ptr [bp+BET_NEXT_ORDINAL], 1	;@0B1E0
	jmp	@@19	;@0B1E5
@@7:	mov	ax, 7	;@0B1E8
	call	LINKER_FAULT	;@0B1EB
@@8:	push	word ptr es:[di+EX_ORDINAL]	;@0B1EE
	call	DUPLICATE_ORDINAL	;@0B1F2
	jmp	@@18	;@0B1F5
@@9:	mov	word ptr [bp+BET_ENTRY_FLAGS], 1	;@0B1F8
	LOADTAB	es, <EXPORT_LIST_SEG>	;@0B1FD
	mov	di, word ptr es:[di]	;@0B201
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B204
	cmp	word ptr es:[di+EX_ORDINAL], -1	;@0B208
	jne	@@10	;@0B20D
	jmp	@@20	;@0B20F
@@10:	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0B212
	jne	@@11	;@0B217
	test	byte ptr es:[di+EX_FLAGS], 2	;@0B219
	jne	@@11	;@0B21E
	or	word ptr [bp+BET_ENTRY_FLAGS], 2	;@0B220
@@11:	mov	bx, word ptr es:[di+EX_SYMBOL]	;@0B224
	mov	cx, word ptr es:[di+EX_ORDINAL]	;@0B228
	mov	dl, byte ptr es:[di+EX_FLAGS]	;@0B22C
	sub	cx, word ptr [bp+BET_NEXT_ORDINAL]	;@0B230
	jb	@@8	;@0B233
	je	@@12	;@0B235
	call	SKIP_ORDINALS_BUNDLE	;@0B237
@@12:	test	dl, 80h	;@0B23A
ifdef	IDE
	jne	@@35	;+A41A
	jmp	near ptr @@15	;+A41C
@@35:	cmp	bx, 0FFFFh	;+A41F
	jne	@@36	;+A422
	jmp	near ptr @@17	;+A424
else
	je	@@15	;@0B23D
	cmp	bx, -1	;@0B23F
	je	@@17	;@0B242
endif
@@36:	push	bx	;@0B244
	and	bx, 3	;@0B245
	shl	bx, 1	;@0B248
	shl	bx, 1	;@0B24A
	shl	bx, 1	;@0B24C
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@0B24E
	pop	bx	;@0B252
	mov	cx, word ptr es:[bx+SY_OFFSET]	;@0B253
	mov	word ptr [bp+BET_ENTRY_OFFSET], cx	;@0B257
	mov	bx, word ptr es:[bx]	;@0B25A
	cmp	bx, -1	;@0B25D
	JFAR	je, jne, @@7	;@0B260
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0B262
	cmp	byte ptr es:[bx+SD_ACBP], 0FFh	;@0B266
	je	@@18	;@0B26B
	mov	dx, word ptr es:[bx]	;@0B26D
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0B270
	mov	di, word ptr es:[bx]	;@0B274
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0B277
	mov	cx, word ptr es:[di+GE_NUMBER]	;@0B27B
	mov	word ptr [bp+BET_ENTRY_SEGMENT], cx	;@0B27F
	mov	byte ptr [bp+BET_ENTRY_MOVABLE], 0	;@0B282
	test	byte ptr es:[di+GE_NE_FLAGS], 1	;@0B286
	je	@@13	;@0B28B
	inc	byte ptr [bp+BET_ENTRY_MOVABLE]	;@0B28D
@@13:	call	SAME_BUNDLE	;@0B290
	jae	@@14	;@0B293
	call	NEW_BUNDLE	;@0B295
@@14:	mov	ax, word ptr [bp+BET_ENTRY_FLAGS]	;@0B298
	cmp	byte ptr [bp+BET_ENTRY_MOVABLE], 0	;@0B29B
	je	@@16	;@0B29F
	call	ADD_MOVABLE_ENTRY	;@0B2A1
	jmp	short @@17	;@0B2A4
@@15:	jmp	INTERNAL_ERROR_5	;@0B2A6
@@16:	call	ADD_FIXED_ENTRY	;@0B2A9
@@17:	inc	word ptr [bp+BET_NEXT_ORDINAL]	;@0B2AC
@@18:	mov	di, word ptr [bp+BET_EXPORT_INDEX]	;@0B2AF
	add	di, 2	;@0B2B2
	mov	word ptr [bp+BET_EXPORT_INDEX], di	;@0B2B5
@@19:	cmp	di, word ptr ds:[EXPORT_LIST_END]	;@0B2B8
	jae	@@20	;@0B2BC
	jmp	@@9	;@0B2BE
@@20:	mov	word ptr ds:[EXPORT_LIST_END], 0	;@0B2C1
	cmp	byte ptr ds:[PROTMODE_FLAG], 1	;@0B2C7
	jne	@@21	;@0B2CC
	jmp	@@33	;@0B2CE
@@21:	push	bx	;@0B2D1
	push	si	;@0B2D2
	xor	di, di	;@0B2D3
	push	di	;@0B2D5
	mov	bx, SYMBOL_POOL0_FREE-2	;@0B2D6
@@22:	push	di	;@0B2D9
	and	di, 3	;@0B2DA
	shl	di, 1	;@0B2DD
	shl	di, 1	;@0B2DF
	shl	di, 1	;@0B2E1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@0B2E3
	pop	di	;@0B2E7
	JMPN	@@26	;@0B2E8
@@23:	push	bx	;@0B2EA
	push	di	;@0B2EB
	and	di, 3	;@0B2EC
	shl	di, 1	;@0B2EF
	shl	di, 1	;@0B2F1
	shl	di, 1	;@0B2F3
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@0B2F5
	pop	di	;@0B2F9
	test	byte ptr es:[di+SY_FLAGS], SYF_EXPORTED or SYF_IMPORTED or SYF_ABSOLUTE	;@0B2FA
	jne	@@25	;@0B2FF
	mov	ax, word ptr es:[di+SY_OFFSET]	;@0B301
	mov	word ptr [bp+BET_ENTRY_OFFSET], ax	;@0B305
	mov	ax, word ptr es:[di]	;@0B308
	mov	word ptr [bp+BET_SYMBOL_SEGMENT], ax	;@0B30B
	mov	bx, word ptr es:[di+SY_MODULE]	;@0B30E
	cmp	bx, -1	;@0B312
	je	@@25	;@0B315
	push	bx	;@0B317
	and	bx, 3	;@0B318
	shl	bx, 1	;@0B31B
	shl	bx, 1	;@0B31D
	shl	bx, 1	;@0B31F
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@0B321
	pop	bx	;@0B325
	cmp	word ptr es:[bx+MD_LINK_ORDER], 2	;@0B326
	jb	@@25	;@0B32B
	mov	bx, word ptr [bp+BET_SYMBOL_SEGMENT]	;@0B32D
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0B330
	mov	si, word ptr es:[bx]	;@0B334
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0B337
	mov	ax, word ptr es:[si+GE_NUMBER]	;@0B33B
	mov	word ptr [bp+BET_ENTRY_SEGMENT], ax	;@0B33F
	test	byte ptr es:[si+GE_NE_FLAGS], 1	;@0B342
	je	@@25	;@0B347
	mov	byte ptr [bp+BET_ENTRY_MOVABLE], 1	;@0B349
	call	SAME_BUNDLE	;@0B34D
	jae	@@24	;@0B350
	call	NEW_BUNDLE	;@0B352
@@24:	xor	ax, ax	;@0B355
	call	ADD_MOVABLE_ENTRY	;@0B357
@@25:	add	di, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@0B35A
	pop	bx	;@0B35E
@@26:	cmp	di, word ptr [bx+PL_FREE]	;@0B35F
	jae	@@27	;@0B362
ifdef	TLINKX
	jmp	@@23	;=0B074
else
	JMPN	@@23	;@0B364
endif
@@27:	cmp	bx, SYMBOL_POOL2_FREE-2	;@0B366
	ja	@@28	;@0B36A
	add	bx, 8	;@0B36C
	pop	di	;@0B36F
	inc	di	;@0B370
	push	di	;@0B371
	jmp	@@22	;@0B372
@@28:	pop	si	;@0B375
	pop	bx	;@0B376
	xor	di, di	;@0B377
	jmp	short @@32	;@0B379
@@29:	LOADTAB	es, <GROUP_TABLE_SEG>	;@0B37B
	test	byte ptr es:[di+GE_NE_FLAGS], 1	;@0B37F
	je	@@31	;@0B384
	mov	ax, word ptr es:[di+GE_NUMBER]	;@0B386
	mov	word ptr [bp+BET_ENTRY_SEGMENT], ax	;@0B38A
	mov	word ptr [bp+BET_ENTRY_OFFSET], 0	;@0B38D
	mov	byte ptr [bp+BET_ENTRY_MOVABLE], 1	;@0B392
	call	SAME_BUNDLE	;@0B396
	jae	@@30	;@0B399
	call	NEW_BUNDLE	;@0B39B
@@30:	xor	al, al	;@0B39E
	call	ADD_MOVABLE_ENTRY	;@0B3A0
@@31:	add	di, 14h	;@0B3A3
@@32:	cmp	di, word ptr ds:[GROUP_TABLE_END]	;@0B3A6
	jb	@@29	;@0B3AA
@@33:	mov	di, 2	;@0B3AC
	push	di	;@0B3AF
	mov	di, ENTRY_TABLE_SIZE-2	;@0B3B0
	call	ALLOC_FROM_POOL	;@0B3B3
	jae	@@34	;@0B3B6
	call	FAIL_POOL_FULL	;@0B3B8
@@34:	mov	word ptr es:[di], 0	;@0B3BB
	mov	ax, word ptr ds:[ENTRY_TABLE_SIZE]	;@0B3C0
	pop	dx	;@0B3C3
	pop	cx	;@0B3C4
	pop	bx	;@0B3C5
	pop	es	;@0B3C6
	pop	si	;@0B3C7
	pop	di	;@0B3C8
	mov	sp, bp	;@0B3C9
	pop	bp	;@0B3CB
	ret	;@0B3CC
; MOVABLE_FLAG: AL = 1 when SI has the movable bit (80h).
MOVABLE_FLAG:	xor	al, al	;@0B3CD
	and	si, 80h	;@0B3CF
	je	@@1	;@0B3D3
	inc	al	;@0B3D5
@@1:	ret	;@0B3D7
; SAME_BUNDLE: carry clear when the next entry ([bp+BET_ENTRY_MOVABLE], segment [bp+BET_ENTRY_SEGMENT]) fits the current
; bundle.
SAME_BUNDLE:	push	di	;@0B3D8
	mov	al, byte ptr [bp+BET_BUNDLE_KIND]	;@0B3D9
	cmp	al, 0FFh	;@0B3DC
	je	@@1	;@0B3DE
	mov	di, word ptr [bp+BET_BUNDLE_HEAD]	;@0B3E0
	LOADTAB	es, <ENTRY_TABLE_SEG>	;@0B3E3
	cmp	byte ptr es:[di], 0FFh	;@0B3E7
	je	@@1	;@0B3EB
	cmp	al, byte ptr [bp+BET_ENTRY_MOVABLE]	;@0B3ED
	jne	@@1	;@0B3F0
	or	al, al	;@0B3F2
	jne	@@2	;@0B3F4
	mov	ax, word ptr [bp+BET_ENTRY_SEGMENT]	;@0B3F6
	cmp	ax, word ptr [bp+BET_BUNDLE_SEGMENT]	;@0B3F9
	je	@@2	;@0B3FC
@@1:	stc	;@0B3FE
	jmp	short @@3	;@0B3FF
@@2:	clc	;@0B401
@@3:	pop	di	;@0B402
	ret	;@0B403
; NEW_BUNDLE: start an entry bundle (count 0, then the segment or FFh for movable).
NEW_BUNDLE:	push	di	;@0B404
	push	ax	;@0B405
	mov	al, byte ptr [bp+BET_BUNDLE_KIND]	;@0B406
	cmp	al, 0FFh	;@0B409
	jne	@@1	;@0B40B
@@1:	mov	di, 2	;@0B40D
	push	di	;@0B410
	mov	di, ENTRY_TABLE_SIZE-2	;@0B411
	call	ALLOC_FROM_POOL	;@0B414
	jae	@@2	;@0B417
	call	FAIL_POOL_FULL	;@0B419
@@2:	mov	byte ptr es:[di], 0	;@0B41C
	mov	word ptr [bp+BET_BUNDLE_HEAD], di	;@0B420
	mov	al, byte ptr [bp+BET_ENTRY_MOVABLE]	;@0B423
	mov	byte ptr [bp+BET_BUNDLE_KIND], al	;@0B426
	or	al, al	;@0B429
	mov	al, 0FFh	;@0B42B
	jne	@@3	;@0B42D
	xor	ax, ax	;@0B42F
	mov	al, byte ptr [bp+BET_ENTRY_SEGMENT]	;@0B431
	mov	word ptr [bp+BET_BUNDLE_SEGMENT], ax	;@0B434
@@3:	mov	byte ptr es:[di+ET_SEGMENT], al	;@0B437
	pop	ax	;@0B43B
	pop	di	;@0B43C
	ret	;@0B43D
; ADD_FIXED_ENTRY: a 3-byte entry of a fixed segment, in the current bundle.
ADD_FIXED_ENTRY:	push	di	;@0B43E
	LOADTAB	es, <ENTRY_TABLE_SEG>	;@0B43F
	mov	di, word ptr [bp+BET_BUNDLE_HEAD]	;@0B443
	inc	byte ptr es:[di]	;@0B446
	mov	di, 3	;@0B449
	push	di	;@0B44C
	mov	di, ENTRY_TABLE_SIZE-2	;@0B44D
	call	ALLOC_FROM_POOL	;@0B450
	jae	@@1	;@0B453
	call	FAIL_POOL_FULL	;@0B455
@@1:	mov	byte ptr es:[di], al	;@0B458
	mov	ax, word ptr [bp+BET_ENTRY_OFFSET]	;@0B45B
	mov	word ptr es:[di+ET_FIXED_OFFSET], ax	;@0B45E
	pop	di	;@0B462
	ret	;@0B463
; ADD_MOVABLE_ENTRY: a 6-byte entry of a movable segment, in the current bundle (counted in
; NE_MOVABLE_ENTRY_COUNT).
ADD_MOVABLE_ENTRY:	push	di	;@0B464
	inc	word ptr ds:[NE_MOVABLE_ENTRY_COUNT]	;@0B465
	LOADTAB	es, <ENTRY_TABLE_SEG>	;@0B469
	mov	di, word ptr [bp+BET_BUNDLE_HEAD]	;@0B46D
	inc	byte ptr es:[di]	;@0B470
	mov	di, 6	;@0B473
	push	di	;@0B476
	mov	di, ENTRY_TABLE_SIZE-2	;@0B477
	call	ALLOC_FROM_POOL	;@0B47A
	jb	@@1	;@0B47D
	mov	byte ptr es:[di], al	;@0B47F
	mov	ax, word ptr cs:INT_3F_BYTES	;@0B482
	mov	word ptr es:[di+ET_INT_3F], ax	;@0B486
	mov	al, byte ptr [bp+BET_ENTRY_SEGMENT]	;@0B48A
	mov	byte ptr es:[di+ET_MOVABLE_SEGMENT], al	;@0B48D
	mov	ax, word ptr [bp+BET_ENTRY_OFFSET]	;@0B491
	mov	word ptr es:[di+ET_MOVABLE_OFFSET], ax	;@0B494
	pop	di	;@0B498
	ret	;@0B499
@@1:	call	FAIL_POOL_FULL	;@0B49A
; SKIP_ORDINALS_BUNDLE: a bundle that skips CX unused ordinals (count CL, segment byte 0), for a gap
; in the export ordinals; BET_NEXT_ORDINAL moves past the gap and BET_BUNDLE_KIND becomes FFh so the
; next entry starts a new bundle. bug (seen by running): a gap over 255
; is not split, so with the ordinals 1, 2 and 300 the last one's entry is number 44.
SKIP_ORDINALS_BUNDLE:	push	di	;@0B49D
	mov	byte ptr [bp+BET_BUNDLE_KIND], 0FFh	;@0B49E
	mov	di, 2	;@0B4A2
	push	di	;@0B4A5
	mov	di, ENTRY_TABLE_SIZE-2	;@0B4A6
	call	ALLOC_FROM_POOL	;@0B4A9
	jae	@@1	;@0B4AC
	call	FAIL_POOL_FULL	;@0B4AE
@@1:	mov	byte ptr es:[di], cl	;@0B4B1
	mov	byte ptr es:[di+ET_SEGMENT], 0	;@0B4B4
	mov	di, word ptr [bp+BET_NEXT_ORDINAL]	;@0B4B9
	add	di, cx	;@0B4BC
	mov	word ptr [bp+BET_NEXT_ORDINAL], di	;@0B4BE
	pop	di	;@0B4C1
	ret	;@0B4C2
; INTERNAL_ERROR_5: internal error 5.
INTERNAL_ERROR_5:	mov	ax, 5	;@0B4C3
	call	LINKER_FAULT	;@0B4C6
; INT_3F_BYTES: the two bytes of an INT 3Fh, which ADD_MOVABLE_ENTRY reads to begin a movable
; entry.
INT_3F_BYTES:	int	3Fh	;@0B4C9
; MAKE_NONRESIDENT_NAMES: the NE non-resident-names table: the description
; (DESCRIPTION_ENTRY) first, then the exports with an ordinal of their own and no RESIDENTNAME.
MAKE_NONRESIDENT_NAMES:	push	bx	;@0B4CB
	push	si	;@0B4CC
	push	di	;@0B4CD
	push	es	;@0B4CE
	mov	di, NONRESIDENT_NAMES_SIZE-2	;@0B4CF
	call	SET_UP_POOL	;@0B4D2
	mov	si, word ptr ds:[DESCRIPTION_ENTRY]	;@0B4D5
	xor	cx, cx	;@0B4D9
	push	bx	;@0B4DB
	push	dx	;@0B4DC
	xor	dx, dx	;@0B4DD
	xor	bx, bx	;@0B4DF
	call	ADD_NONRESIDENT_NAME	;@0B4E1
	pop	dx	;@0B4E4
	pop	bx	;@0B4E5
	mov	bx, word ptr ds:[EXPORT_LIST]	;@0B4E6
	jmp	short @@3	;@0B4EA
@@1:	mov	bx, word ptr es:[bx]	;@0B4EC
	jmp	short @@3	;@0B4EF
@@2:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B4F1
	mov	si, word ptr es:[bx+EX_NAME]	;@0B4F5
	mov	cx, word ptr es:[bx+EX_ORDINAL]	;@0B4F9
	cmp	cx, -1	;@0B4FD
	je	@@1	;@0B500
	mov	al, byte ptr es:[bx+EX_FLAGS]	;@0B502
	test	al, 8	;@0B506
	je	@@1	;@0B508
	test	al, 1	;@0B50A
	jne	@@1	;@0B50C
	mov	bx, word ptr es:[bx]	;@0B50E
	push	bx	;@0B511
	push	dx	;@0B512
	xor	dx, dx	;@0B513
	mov	bx, ax	;@0B515
	call	ADD_NONRESIDENT_NAME	;@0B517
	pop	dx	;@0B51A
	pop	bx	;@0B51B
@@3:	or	bx, bx	;@0B51C
	jne	@@2	;@0B51E
	mov	di, 1	;@0B520
	push	di	;@0B523
	mov	di, NONRESIDENT_NAMES_SIZE-2	;@0B524
	call	ALLOC_FROM_POOL	;@0B527
	jae	@@4	;@0B52A
	call	FAIL_POOL_FULL	;@0B52C
@@4:	mov	byte ptr es:[di], 0	;@0B52F
	mov	cx, word ptr ds:[NONRESIDENT_NAMES_SIZE]	;@0B533
	pop	es	;@0B537
	pop	di	;@0B538
	pop	si	;@0B539
	pop	bx	;@0B53A
	ret	;@0B53B
; ADD_RESIDENT_NAME, ADD_NONRESIDENT_NAME: a name (SI), its ordinal (CX) after it, at the end
; of the resident or non-resident names table.
ADD_RESIDENT_NAME:	push	cx	;@0B53C
	push	si	;@0B53D
	push	di	;@0B53E
	push	cx	;@0B53F
	call	COPY_EXPORT_NAME	;@0B540
	push	cx	;@0B543
	add	cx, 2	;@0B544
	mov	di, cx	;@0B547
	push	di	;@0B549
	mov	di, RESIDENT_NAMES_SIZE-2	;@0B54A
	call	ALLOC_FROM_POOL	;@0B54D
	jae	@@1	;@0B550
	call	FAIL_POOL_FULL	;@0B552
@@1:	mov	si, EXPORT_NAME_BUFFER	;@0B555
	pop	cx	;@0B558
	rep movsb	;@0B559
	pop	cx	;@0B55B
	mov	word ptr es:[di], cx	;@0B55C
	pop	di	;@0B55F
	pop	si	;@0B560
	pop	cx	;@0B561
	ret	;@0B562
; ADD_NONRESIDENT_NAME: append the counted name at SI and the ordinal CX to the NE non-resident names table.
ADD_NONRESIDENT_NAME:	push	si	;@0B563
	push	di	;@0B564
	push	cx	;@0B565
	push	cx	;@0B566
	call	COPY_EXPORT_NAME	;@0B567
	push	cx	;@0B56A
	add	cx, 2	;@0B56B
	mov	di, cx	;@0B56E
	push	di	;@0B570
	mov	di, NONRESIDENT_NAMES_SIZE-2	;@0B571
	call	ALLOC_FROM_POOL	;@0B574
	jae	@@1	;@0B577
	call	FAIL_POOL_FULL	;@0B579
@@1:	mov	si, EXPORT_NAME_BUFFER	;@0B57C
	pop	cx	;@0B57F
	rep movsb	;@0B580
	pop	cx	;@0B582
	mov	word ptr es:[di], cx	;@0B583
	pop	cx	;@0B586
	pop	di	;@0B587
	pop	si	;@0B588
	ret	;@0B589
; COPY_EXPORT_NAME: copy the counted name SI to EXPORT_NAME_BUFFER; SI is in the .DEF name pool, or is a
; global name-entry handle when BL has 80h (a resolved export, EX_NAME_ENTRY). Upper case when DX is not
; zero (every call of ADD_RESIDENT_NAME/ADD_NONRESIDENT_NAME passes 0). CX = its length with the count byte.
COPY_EXPORT_NAME:	test	bl, 80h	;@0B58A
	jne	@@5	;@0B58D
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0B58F
@@1:	xor	cx, cx	;@0B593
	mov	cl, byte ptr es:[si]	;@0B595
	inc	cl	;@0B598
	push	cx	;@0B59A
	mov	di, EXPORT_NAME_BUFFER	;@0B59B
	push	ds	;@0B59E
	push	ds	;@0B59F
	push	es	;@0B5A0
	pop	ds	;@0B5A1
	pop	es	;@0B5A2
	lodsb	;@0B5A3
	stosb	;@0B5A4
@@2:	dec	cx	;@0B5A5
	jcxz	@@4	;@0B5A6
	lodsb	;@0B5A8
	or	dx, dx	;@0B5A9
	je	@@3	;@0B5AB
	cmp	al, 61h	;@0B5AD
	jb	@@3	;@0B5AF
	cmp	al, 7Ah	;@0B5B1
	ja	@@3	;@0B5B3
	sub	al, 20h	;@0B5B5
@@3:	stosb	;@0B5B7
	jmp	@@2	;@0B5B8
@@4:	pop	ds	;@0B5BA
	pop	cx	;@0B5BB
	ret	;@0B5BC
@@5:	push	si	;@0B5BD
	and	si, 3	;@0B5BE
	shl	si, 1	;@0B5C1
	shl	si, 1	;@0B5C3
	shl	si, 1	;@0B5C5
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@0B5C7
	pop	si	;@0B5CB
	inc	si	;@0B5CC
	inc	si	;@0B5CD
	jmp	@@1	;@0B5CE
; WRITE_RESIDENT_NAMES, WRITE_NONRESIDENT_NAMES, PUT_ENTRY_TABLE: write each table
; at its offset (NE_RESIDENT_NAMES_OFFSET, NE_NONRES_NAMES_OFFSET from the file's start, NE_ENTRY_TABLE_OFFSET).
WRITE_RESIDENT_NAMES:	push	si	;@0B5D0
	push	bx	;@0B5D1
	push	cx	;@0B5D2
	push	dx	;@0B5D3
	xor	si, si	;@0B5D4
	mov	cx, word ptr ds:[RESIDENT_NAMES_SIZE]	;@0B5D6
	mov	ax, word ptr ds:[NE_HEADER_OFFSET]	;@0B5DA
	add	ax, word ptr ds:[NE_RESIDENT_NAMES_OFFSET]	;@0B5DD
	xor	dx, dx	;@0B5E1
	mov	bx, RESIDENT_NAMES_SIZE+2	;@0B5E3
	call	IMAGE_WRITE_FAR	;@0B5E6
	pop	dx	;@0B5E9
	pop	cx	;@0B5EA
	pop	bx	;@0B5EB
	pop	si	;@0B5EC
	ret	;@0B5ED
; WRITE_NONRESIDENT_NAMES: write the non-resident names table at its place in the file.
WRITE_NONRESIDENT_NAMES:	push	si	;@0B5EE
	push	bx	;@0B5EF
	push	cx	;@0B5F0
	push	dx	;@0B5F1
	xor	si, si	;@0B5F2
	mov	cx, word ptr ds:[NONRESIDENT_NAMES_SIZE]	;@0B5F4
	mov	ax, word ptr ds:[NE_NONRES_NAMES_OFFSET]	;@0B5F8
	xor	dx, dx	;@0B5FB
	mov	bx, NONRESIDENT_NAMES_SIZE+2	;@0B5FD
	call	IMAGE_WRITE_FAR	;@0B600
	pop	dx	;@0B603
	pop	cx	;@0B604
	pop	bx	;@0B605
	pop	si	;@0B606
	ret	;@0B607
; PUT_ENTRY_TABLE: write the entry table at its place in the NE header.
PUT_ENTRY_TABLE:	push	si	;@0B608
	push	bx	;@0B609
	push	cx	;@0B60A
	push	dx	;@0B60B
	xor	si, si	;@0B60C
	mov	cx, word ptr ds:[ENTRY_TABLE_SIZE]	;@0B60E
	mov	ax, word ptr ds:[NE_HEADER_OFFSET]	;@0B612
	add	ax, word ptr ds:[NE_ENTRY_TABLE_OFFSET]	;@0B615
	xor	dx, dx	;@0B619
	mov	bx, ENTRY_TABLE_SEG	;@0B61B
	call	IMAGE_WRITE_FAR	;@0B61E
	pop	dx	;@0B621
	pop	cx	;@0B622
	pop	bx	;@0B623
	pop	si	;@0B624
	ret	;@0B625
; READ_HEAP_STACK: the .DEF file's HEAPSIZE (AX) and STACKSIZE (BX).
READ_HEAP_STACK:	mov	ax, word ptr ds:[DEF_HEAP_SIZE]	;@0B626
	mov	bx, word ptr ds:[DEF_STACK_SIZE]	;@0B629
	ret	;@0B62D
; FIND_SEGMENT_BY_NAMES: find the segment entry whose name and class entries are BX and CX;
; carry when there is none.
FIND_SEGMENT_BY_NAMES:	xor	si, si	;@0B62E
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0B630
	jmp	short @@3	;@0B634
@@1:	cmp	bx, word ptr es:[si]	;@0B636
	jne	@@2	;@0B639
	cmp	cx, word ptr es:[si+SD_CLASS]	;@0B63B
	je	@@4	;@0B63F
@@2:	add	si, 0Ah	;@0B641
@@3:	cmp	si, word ptr ds:[SEGDEF_TABLE_END]	;@0B644
	jb	@@1	;@0B648
	stc	;@0B64A
	jmp	short @@5	;@0B64B
@@4:	clc	;@0B64D
@@5:	ret	;@0B64E
; SET_FLAG_IF: when the attribute AX is given (CX), set (DX has it) or clear the flag SI in BX.
SET_FLAG_IF:	test cx, ax	;@0B64F
	je	@@2	;@0B651
	test dx, ax	;@0B653
	jne	@@1	;@0B655
	not	si	;@0B657
	and	bx, si	;@0B659
	jmp	short @@2	;@0B65B
@@1:	or	bx, si	;@0B65D
@@2:	ret	;@0B65F
; ATTRIBUTES_TO_FLAGS: apply the SEGMENTS attributes given in CX (groups, DSEG_ATTR_MASK) with values DX
; (DSEG_ATTR_VALUE) to the NE flag byte AL, set or clear, and return it in AL: 80h MOVABLE/FIXED (1),
; 2 SHARED/NONSHARED (2), 1 PRELOAD/LOADONCALL (4), 100h DISCARDABLE/NONDISCARDABLE (10h and 1, applied
; last, so NONDISCARDABLE also clears movable). Groups 4 (EXECUTEONLY/EXECUTEREAD), 8 (IOPL) and 40h
; (READONLY/READWRITE) are not applied.
ATTRIBUTES_TO_FLAGS:	push	bx	;@0B660
	push	si	;@0B661
	xor	bx, bx	;@0B662
	mov	bl, al	;@0B664
	mov	ax, 80h	;@0B666
	mov	si, 1	;@0B669
	call	SET_FLAG_IF	;@0B66C
	mov	ax, 2	;@0B66F
	mov	si, 2	;@0B672
	call	SET_FLAG_IF	;@0B675
	mov	ax, 1	;@0B678
	mov	si, 4	;@0B67B
	call	SET_FLAG_IF	;@0B67E
	mov	ax, 100h	;@0B681
	mov	si, 10h	;@0B684
	call	SET_FLAG_IF	;@0B687
	mov	ax, 100h	;@0B68A
	mov	si, 1	;@0B68D
	call	SET_FLAG_IF	;@0B690
	mov	al, bl	;@0B693
	pop	si	;@0B695
	pop	bx	;@0B696
	ret	;@0B697
; SET_ATTRIBUTES: OR into every frame's NE flags (GE_NE_FLAGS) the attributes of the .DEF file's
; CODE (code frames) or DATA (the others) statement; then, for each SEGMENTS entry, find
; its segment by name and class (CODE when none, FIND_SEGMENT_BY_NAMES) and set or clear its frame's
; flags through ATTRIBUTES_TO_FLAGS.
SET_ATTRIBUTES:	push	di	;@0B698
	push	si	;@0B699
	push	bx	;@0B69A
	push	cx	;@0B69B
	push	dx	;@0B69C
	mov	ax, word ptr ds:[CODE_ATTRIBUTES]	;@0B69D
	or	ax, word ptr ds:[DATA_ATTRIBUTES]	;@0B6A0
	je	@@10	;@0B6A4
	xor	di, di	;@0B6A6
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0B6A8
	jmp	short @@9	;@0B6AC
@@1:	mov	si, word ptr ds:[CODE_ATTRIBUTES]	;@0B6AE
	cmp	byte ptr es:[di+GE_KIND], 1	;@0B6B2
	je	@@2	;@0B6B7
	mov	si, word ptr ds:[DATA_ATTRIBUTES]	;@0B6B9
@@2:	test	si, 80h	;@0B6BD
	je	@@3	;@0B6C1
	or	byte ptr es:[di+GE_NE_FLAGS], 1	;@0B6C3
@@3:	test	si, 2	;@0B6C8
	je	@@4	;@0B6CC
	or	byte ptr es:[di+GE_NE_FLAGS], 2	;@0B6CE
@@4:	test	si, 20h	;@0B6D3
	jne	@@5	;@0B6D7
	test	si, 10h	;@0B6D9
	je	@@5	;@0B6DD
	or	byte ptr es:[di+GE_NE_FLAGS], 2	;@0B6DF
@@5:	test	si, 1	;@0B6E4
	je	@@6	;@0B6E8
	or	byte ptr es:[di+GE_NE_FLAGS], 4	;@0B6EA
@@6:	test	si, 4	;@0B6EF
	je	@@7	;@0B6F3
	or	byte ptr es:[di+GE_NE_FLAGS], 8	;@0B6F5
@@7:	test	si, 100h	;@0B6FA
	je	@@8	;@0B6FE
	or	byte ptr es:[di+GE_NE_FLAGS], 10h	;@0B700
	or	byte ptr es:[di+GE_NE_FLAGS], 1	;@0B705
@@8:	add	di, 14h	;@0B70A
@@9:	cmp	di, word ptr ds:[GROUP_TABLE_END]	;@0B70D
	jb	@@1	;@0B711
@@10:	mov	al, byte ptr ds:[HASH_LOOKUP_MODE]	;@0B713
	push	ax	;@0B716
	mov	byte ptr ds:[HASH_LOOKUP_MODE], 2	;@0B717
	mov	di, word ptr ds:[DEF_SEGMENT_LIST]	;@0B71C
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B720
	jmp	short @@14	;@0B724
@@11:	mov	si, word ptr es:[di+DSEG_NAME]	;@0B726
	push	word ptr es:[di+DSEG_ATTR_MASK]	;@0B72A
	push	word ptr es:[di+DSEG_ATTR_VALUE]	;@0B72E
	push	word ptr es:[di+DSEG_CLASS]	;@0B732
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0B736
	mov	ah, 80h	;@0B73A
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0B73C
	call	LOOKUP_COUNTED_NAME	;@0B740
	pop	si	;@0B743
	push	bx	;@0B744
	mov	bx, word ptr ds:[CODE_NAME]	;@0B745
	cmp	si, 0	;@0B749
	je	@@12	;@0B74C
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0B74E
	mov	ah, 80h	;@0B752
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0B754
	call	LOOKUP_COUNTED_NAME	;@0B758
@@12:	mov	cx, bx	;@0B75B
	pop	bx	;@0B75D
	call	FIND_SEGMENT_BY_NAMES	;@0B75E
	pop	dx	;@0B761
	pop	cx	;@0B762
	jb	@@13	;@0B763
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0B765
	mov	si, word ptr es:[si]	;@0B769
	cmp	si, -1	;@0B76C
	je	@@13	;@0B76F
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0B771
	mov	al, byte ptr es:[si+GE_NE_FLAGS]	;@0B775
	call	ATTRIBUTES_TO_FLAGS	;@0B779
	mov	byte ptr es:[si+GE_NE_FLAGS], al	;@0B77C
@@13:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B780
	mov	di, word ptr es:[di]	;@0B784
@@14:	or	di, di	;@0B787
	JFAR	jne, je, @@11	;@0B789
	pop	ax	;@0B78B
	mov	byte ptr ds:[HASH_LOOKUP_MODE], al	;@0B78C
	pop	dx	;@0B78F
	pop	cx	;@0B790
	pop	bx	;@0B791
	pop	si	;@0B792
	pop	di	;@0B793
	ret	;@0B794
; ASSIGN_ENTRY_ORDINALS frame: push bp / mov bp,sp / lea sp,[bp-2] (lea instead of sub); no arguments.
AO_ORDINAL_BITMAP	equ	-2	; offset of the used-ordinal bit map in the export list pool (EXPORT_LIST_SEG), for TEST_/SET_ORDINAL_BIT and FIND_FREE_ORDINAL
; ASSIGN_ENTRY_ORDINALS: number the exports the .DEF file gave no ordinal (UNNUMBERED_EXPORT_COUNT
; of the EXPORT_COUNT exports): all in order when none has one, else in the free ordinals.
ASSIGN_ENTRY_ORDINALS:	push	bp	;@0B795
	mov	bp, sp	;@0B796
	lea	sp, [bp-2]	;@0B798
	push	ax	;@0B79B
	push	si	;@0B79C
	push	cx	;@0B79D
	cmp	word ptr ds:[UNNUMBERED_EXPORT_COUNT], 0	;@0B79E
	jne	@@2	;@0B7A3
@@1:	pop	cx	;@0B7A5
	pop	si	;@0B7A6
	pop	ax	;@0B7A7
	mov	sp, bp	;@0B7A8
	pop	bp	;@0B7AA
	ret	;@0B7AB
@@2:	mov	ax, word ptr ds:[EXPORT_COUNT]	;@0B7AC
	sub	ax, word ptr ds:[UNNUMBERED_EXPORT_COUNT]	;@0B7AF
	jne	@@6	;@0B7B3
	mov	si, word ptr ds:[EXPORT_LIST]	;@0B7B5
	mov	cx, 1	;@0B7B9
	jmp	short @@5	;@0B7BC
@@3:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B7BE
	cmp	word ptr es:[si+EX_ORDINAL], -1	;@0B7C2
	je	@@4	;@0B7C7
	mov	word ptr es:[si+EX_ORDINAL], cx	;@0B7C9
	inc	cx	;@0B7CD
@@4:	mov	si, word ptr es:[si]	;@0B7CE
@@5:	or	si, si	;@0B7D1
	jne	@@3	;@0B7D3
	jmp	@@1	;@0B7D5
@@6:	mov	di, EXPORT_LIST_END-2	;@0B7D7
	call	SET_UP_POOL	;@0B7DA
	mov	cx, 1	;@0B7DD
	mov	si, word ptr ds:[EXPORT_LIST]	;@0B7E0
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B7E4
	jmp	short @@9	;@0B7E8
@@7:	test	byte ptr es:[si+EX_FLAGS], 8	;@0B7EA
	je	@@8	;@0B7EF
	mov	ax, word ptr es:[si+EX_ORDINAL]	;@0B7F1
	cmp	ax, 0FFFFh	;@0B7F5
	je	@@8	;@0B7F8
	cmp	ax, cx	;@0B7FA
	jb	@@8	;@0B7FC
	mov	cx, ax	;@0B7FE
@@8:	mov	si, word ptr es:[si]	;@0B800
@@9:	or	si, si	;@0B803
	jne	@@7	;@0B805
	add	cx, word ptr ds:[UNNUMBERED_EXPORT_COUNT]	;@0B807
	add	cx, 8	;@0B80B
	shr	cx, 1	;@0B80E
	shr	cx, 1	;@0B810
	shr	cx, 1	;@0B812
	mov	di, cx	;@0B814
	push	di	;@0B816
	mov	di, EXPORT_LIST_END-2	;@0B817
	call	ALLOC_FROM_POOL	;@0B81A
	jae	@@10	;@0B81D
	call	FAIL_POOL_FULL	;@0B81F
@@10:	mov	word ptr [bp+AO_ORDINAL_BITMAP], di	;@0B822
	xor	al, al	;@0B825
	cld	;@0B827
	rep stosb	;@0B828
	mov	di, word ptr [bp+AO_ORDINAL_BITMAP]	;@0B82A
	mov	si, word ptr ds:[EXPORT_LIST]	;@0B82D
	jmp	short @@14	;@0B831
@@11:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B833
	test	byte ptr es:[si+EX_FLAGS], 8	;@0B837
	je	@@13	;@0B83C
	mov	ax, word ptr es:[si+EX_ORDINAL]	;@0B83E
	cmp	ax, 0FFFFh	;@0B842
	je	@@13	;@0B845
	dec	ax	;@0B847
	LOADTAB	es, <EXPORT_LIST_SEG>	;@0B848
	mov	di, word ptr [bp+AO_ORDINAL_BITMAP]	;@0B84C
	mov	cx, word ptr ds:[EXPORT_LIST_END]	;@0B84F
	call	TEST_ORDINAL_BIT	;@0B853
	jne	@@18	;@0B856
	call	SET_ORDINAL_BIT	;@0B858
@@12:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B85B
@@13:	mov	si, word ptr es:[si]	;@0B85F
@@14:	or	si, si	;@0B862
	jne	@@11	;@0B864
	mov	si, word ptr ds:[EXPORT_LIST]	;@0B866
	jmp	short @@17	;@0B86A
@@15:	test	byte ptr es:[si+EX_FLAGS], 8	;@0B86C
	jne	@@16	;@0B871
	cmp	word ptr es:[si+EX_ORDINAL], -1	;@0B873
	je	@@16	;@0B878
	LOADTAB	es, <EXPORT_LIST_SEG>	;@0B87A
	mov	di, word ptr [bp+AO_ORDINAL_BITMAP]	;@0B87E
	mov	cx, word ptr ds:[EXPORT_LIST_END]	;@0B881
	call	FIND_FREE_ORDINAL	;@0B885
	cmp	ax, 0FFFFh	;@0B888
	je	@@19	;@0B88B
	call	SET_ORDINAL_BIT	;@0B88D
	inc	ax	;@0B890
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B891
	mov	word ptr es:[si+EX_ORDINAL], ax	;@0B895
@@16:	mov	si, word ptr es:[si]	;@0B899
@@17:	or	si, si	;@0B89C
	jne	@@15	;@0B89E
	jmp	@@1	;@0B8A0
@@18:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B8A3
	push	word ptr es:[si+EX_ORDINAL]	;@0B8A7
	call	DUPLICATE_ORDINAL	;@0B8AB
	jmp	@@12	;@0B8AE
@@19:	mov	ax, 8	;@0B8B0
	call	LINKER_FAULT	;@0B8B3
; DUPLICATE_ORDINAL frame: push bp / mov bp,sp, no locals; ret 2. Callers push the export's ordinal.
DO_ORDINAL	equ	4	; argument: the duplicated ordinal, passed on to WARNING as its argument
; DUPLICATE_ORDINAL: two exports with one ordinal.
DUPLICATE_ORDINAL:	push	bp	;@0B8B6
	mov	bp, sp	;@0B8B7
	push	ax	;@0B8B9
	push	bx	;@0B8BA
	push	cx	;@0B8BB
	push	dx	;@0B8BC
	push	si	;@0B8BD
	push	di	;@0B8BE
	push	word ptr [bp+DO_ORDINAL]	;@0B8BF
	mov	ax, 2	;@0B8C2
	push	ax	;@0B8C5
	mov	ax, M_DUPLICATE_ORDINAL	;@0B8C6
	push	ax	;@0B8C9
	call	WARNING	;@0B8CA
	pop	di	;@0B8CD
	pop	si	;@0B8CE
	pop	dx	;@0B8CF
	pop	cx	;@0B8D0
	pop	bx	;@0B8D1
	pop	ax	;@0B8D2
	mov	sp, bp	;@0B8D3
	pop	bp	;@0B8D5
	ret	2	;@0B8D6
; ORDINAL_BELOW: carry when export SI's ordinal is not above export DI's.
; bug (seen by running): they are compared as signed numbers, so 40000 sorts before 1: "Duplicate ordinal (1)", and the
; exports 1 and 2 are not in the entry table.
ORDINAL_BELOW:	push	bx	;@0B8D9
	push	ax	;@0B8DA
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B8DB
	mov	bx, word ptr es:[si+EX_ORDINAL]	;@0B8DF
	cmp	bx, word ptr es:[di+EX_ORDINAL]	;@0B8E3
	jg	@@1	;@0B8E7
	stc	;@0B8E9
	jmp	short @@2	;@0B8EA
@@1:	clc	;@0B8EC
@@2:	lahf	;@0B8ED
	LOADTAB	es, <EXPORT_LIST_SEG>	;@0B8EE
	sahf	;@0B8F2
	pop	ax	;@0B8F3
	pop	bx	;@0B8F4
	ret	;@0B8F5
; BIT_ADDRESS, SET_ORDINAL_BIT, TEST_ORDINAL_BIT, FIND_FREE_ORDINAL: the bitmap of used ordinals at ES:DI,
; bit AX (high bit first) for ordinal AX+1. BIT_ADDRESS: DI += AX/8, CX = AX mod 8 (AX changed).
BIT_ADDRESS:	push	dx	;@0B8F6
	mov	cx, ax	;@0B8F7
	shr	ax, 1	;@0B8F9
	shr	ax, 1	;@0B8FB
	shr	ax, 1	;@0B8FD
	mov	dx, ax	;@0B8FF
	shl	ax, 1	;@0B901
	shl	ax, 1	;@0B903
	shl	ax, 1	;@0B905
	sub	cx, ax	;@0B907
	add	di, dx	;@0B909
	pop	dx	;@0B90B
	ret	;@0B90C
; SET_ORDINAL_BIT: set bit AX of the bitmap (ordinal AX+1 used).
SET_ORDINAL_BIT:	push	ax	;@0B90D
	push	cx	;@0B90E
	push	di	;@0B90F
	call	BIT_ADDRESS	;@0B910
	mov	al, 80h	;@0B913
	shr	al, cl	;@0B915
	or	byte ptr es:[di], al	;@0B917
	pop	di	;@0B91A
	pop	cx	;@0B91B
	pop	ax	;@0B91C
	ret	;@0B91D
; TEST_ORDINAL_BIT: zero flag clear when bit AX (ordinal AX+1) is set.
TEST_ORDINAL_BIT:	push	ax	;@0B91E
	push	cx	;@0B91F
	push	di	;@0B920
	call	BIT_ADDRESS	;@0B921
	mov	al, 80h	;@0B924
	shr	al, cl	;@0B926
	test	byte ptr es:[di], al	;@0B928
	pop	di	;@0B92B
	pop	cx	;@0B92C
	pop	ax	;@0B92D
	ret	;@0B92E
; FIND_FREE_ORDINAL: AX = the first clear bit in the bitmap at ES:DI (CX bytes), that is the first unused
; ordinal minus 1, or FFFFh when all are set.
FIND_FREE_ORDINAL:	push	es	;@0B92F
	push	di	;@0B930
	push	bx	;@0B931
	push	cx	;@0B932
	push	cx	;@0B933
	mov	al, 0FFh	;@0B934
	cld	;@0B936
	repe scasb	;@0B937
	je	@@2	;@0B939
	pop	bx	;@0B93B
	sub	bx, cx	;@0B93C
	dec	bx	;@0B93E
	shl	bx, 1	;@0B93F
	shl	bx, 1	;@0B941
	shl	bx, 1	;@0B943
	mov	al, byte ptr es:[di-1]	;@0B945
	xor	cx, cx	;@0B949
@@1:	shl	al, 1	;@0B94B
	jae	@@3	;@0B94D
	inc	cx	;@0B94F
	jmp	@@1	;@0B950
@@2:	add	sp, 2	;@0B952
	mov	ax, 0FFFFh	;@0B955
	jmp	short @@4	;@0B958
@@3:	add	bx, cx	;@0B95A
	mov	ax, bx	;@0B95C
@@4:	pop	cx	;@0B95E
	pop	bx	;@0B95F
	pop	di	;@0B960
	pop	es	;@0B961
	ret	;@0B962
; LOOK_UP_ENTRY_NUMBER frame: push bp / mov bp,sp / lea sp,[bp-0Ah] (lea instead of sub); ES:BX = frame, CX = offset (registers). Local subroutines @@6, @@11, @@19 share the frame.
FE_SEGMENT	equ	-2	; NE segment number of the frame, GE_NUMBER
FE_OFFSET	equ	-4	; CX on entry: the address looked for
FE_BUNDLE	equ	-6	; entry-table offset of the bundle being searched
FE_FIRST_ORDINAL	equ	-8	; ordinal of the current bundle's first entry, from 1; the result is computed from it
FE_MOVABLE	equ	-0Ah	; byte: FFh when the frame is movable (bit 0 of GE_NE_FLAGS), else 0
; LOOK_UP_ENTRY_NUMBER: the entry-table ordinal of the address CX in the segment ES:BX, or FFFFh.
LOOK_UP_ENTRY_NUMBER:	push	bp	;@0B963
	mov	bp, sp	;@0B964
	lea	sp, [bp-0Ah]	;@0B966
	push	bx	;@0B969
	push	cx	;@0B96A
	push	dx	;@0B96B
	push	si	;@0B96C
	mov	ax, word ptr es:[bx+GE_NUMBER]	;@0B96D
	mov	word ptr [bp+FE_SEGMENT], ax	;@0B971
	mov	word ptr [bp+FE_OFFSET], cx	;@0B974
	xor	ax, ax	;@0B977
	mov	byte ptr [bp+FE_MOVABLE], al	;@0B979
	inc	ax	;@0B97C
	mov	word ptr [bp+FE_FIRST_ORDINAL], ax	;@0B97D
	test	byte ptr es:[bx+GE_NE_FLAGS], 1	;@0B980
	je	@@1	;@0B985
	dec	byte ptr [bp+FE_MOVABLE]	;@0B987
@@1:	LOADTAB	es, <ENTRY_TABLE_SEG>	;@0B98A
	xor	si, si	;@0B98E
	mov	word ptr [bp+FE_BUNDLE], si	;@0B990
	cmp	byte ptr es:[si], 0	;@0B993
	je	@@4	;@0B997
@@2:	call	@@6	;@0B999
	jb	@@3	;@0B99C
	call	@@11	;@0B99E
	jae	@@5	;@0B9A1
@@3:	call	@@19	;@0B9A3
	jb	@@4	;@0B9A6
	jmp	@@2	;@0B9A8
@@4:	mov	ax, 0FFFFh	;@0B9AA
@@5:	pop	si	;@0B9AD
	pop	dx	;@0B9AE
	pop	cx	;@0B9AF
	pop	bx	;@0B9B0
	mov	sp, bp	;@0B9B1
	pop	bp	;@0B9B3
	ret	;@0B9B4
@@6:	cmp	byte ptr [bp+FE_MOVABLE], 0	;@0B9B5
	jne	@@8	;@0B9B9
	mov	si, word ptr [bp+FE_BUNDLE]	;@0B9BB
	xor	ax, ax	;@0B9BE
	mov	al, byte ptr es:[si+ET_SEGMENT]	;@0B9C0
	cmp	al, 0FFh	;@0B9C4
	je	@@9	;@0B9C6
	cmp	ax, word ptr [bp+FE_SEGMENT]	;@0B9C8
	jne	@@9	;@0B9CB
@@7:	clc	;@0B9CD
	jmp	short @@10	;@0B9CE
@@8:	cmp	byte ptr es:[si+ET_SEGMENT], 0FFh	;@0B9D0
	je	@@7	;@0B9D5
@@9:	stc	;@0B9D7
@@10:	ret	;@0B9D8
@@11:	mov	si, word ptr [bp+FE_BUNDLE]	;@0B9D9
	xor	cx, cx	;@0B9DC
	mov	cl, byte ptr es:[si]	;@0B9DE
	mov	dx, word ptr [bp+FE_OFFSET]	;@0B9E1
	cmp	byte ptr es:[si+ET_SEGMENT], 0FFh	;@0B9E4
	je	@@13	;@0B9E9
	add	si, 2	;@0B9EB
@@12:	cmp	word ptr es:[si+ET_FIXED_OFFSET], dx	;@0B9EE
	je	@@17	;@0B9F2
	add	si, 3	;@0B9F4
	dec	cx	;@0B9F7
	jne	@@12	;@0B9F8
	jmp	short @@16	;@0B9FA
@@13:	add	si, 2	;@0B9FC
	mov	ax, word ptr [bp+FE_SEGMENT]	;@0B9FF
@@14:	cmp	byte ptr es:[si+ET_MOVABLE_SEGMENT], al	;@0BA02
	jne	@@15	;@0BA06
	cmp	word ptr es:[si+ET_MOVABLE_OFFSET], dx	;@0BA08
	je	@@17	;@0BA0C
@@15:	add	si, 6	;@0BA0E
	dec	cx	;@0BA11
	jne	@@14	;@0BA12
@@16:	mov	ax, 0FFFFh	;@0BA14
	stc	;@0BA17
	jmp	short @@18	;@0BA18
@@17:	mov	ax, word ptr [bp+FE_FIRST_ORDINAL]	;@0BA1A
	mov	si, word ptr [bp+FE_BUNDLE]	;@0BA1D
	xor	bx, bx	;@0BA20
	mov	bl, byte ptr es:[si]	;@0BA22
	add	ax, bx	;@0BA25
	sub	ax, cx	;@0BA27
	clc	;@0BA29
@@18:	ret	;@0BA2A
@@19:	mov	si, word ptr [bp+FE_BUNDLE]	;@0BA2B
	xor	cx, cx	;@0BA2E
	mov	cl, byte ptr es:[si]	;@0BA30
	add	word ptr [bp+FE_FIRST_ORDINAL], cx	;@0BA33
	mov	ax, 6	;@0BA36
	cmp	byte ptr es:[si+ET_SEGMENT], 0FFh	;@0BA39
	je	@@20	;@0BA3E
	xor	ax, ax	;@0BA40
	cmp	byte ptr es:[si+ET_SEGMENT], 0	;@0BA42
	je	@@20	;@0BA47
	mov	ax, 3	;@0BA49
@@20:	mul	cx	;@0BA4C
	add	si, 2	;@0BA4E
	add	si, ax	;@0BA51
	mov	word ptr [bp+FE_BUNDLE], si	;@0BA53
	cmp	byte ptr es:[si], 0	;@0BA56
	je	@@21	;@0BA5A
	clc	;@0BA5C
	jmp	short @@22	;@0BA5D
@@21:	stc	;@0BA5F
@@22:	ret	;@0BA60
; PROCESS_DEF_IMPORTS: (a phase of PERFORM_LINK) for each import the .DEF file named (IMPORT_LIST):
; hash its names (IMPORT_MODULE_NAME, IMPORT_ENTRY_NAME) and enter it, with its ordinal (IMPORT_ORDINAL),
; through NEW_IMPORT.
PROCESS_DEF_IMPORTS:	push	bp	;@0BA61
	mov	bp, sp	;@0BA62
	push	di	;@0BA64
	push	bx	;@0BA65
	push	dx	;@0BA66
	mov	di, word ptr ds:[IMPORT_LIST]	;@0BA67
	jmp	@@4	;@0BA6B
@@1:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BA6E
	mov	si, word ptr es:[di+IM_MODULE]	;@0BA72
	mov	dx, word ptr es:[di+IM_ORDINAL]	;@0BA76
	mov	word ptr ds:[IMPORT_ORDINAL], dx	;@0BA7A
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0BA7E
	xor	ah, ah	;@0BA82
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0BA84
	call	LOOKUP_COUNTED_NAME	;@0BA88
	mov	word ptr ds:[IMPORT_MODULE_NAME], bx	;@0BA8B
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BA8F
	mov	si, word ptr es:[di+IM_ENTRY]	;@0BA93
	or	si, si	;@0BA97
	je	@@2	;@0BA99
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0BA9B
	xor	ah, ah	;@0BA9F
	push	di	;@0BAA1
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0BAA2
	call	LOOKUP_COUNTED_NAME	;@0BAA6
	pop	di	;@0BAA9
	mov	word ptr ds:[IMPORT_ENTRY_NAME], bx	;@0BAAA
@@2:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BAAE
	mov	si, word ptr es:[di+IM_INTERNAL]	;@0BAB2
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0BAB6
	xor	ax, ax	;@0BABA
	cmp	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0	;@0BABC
	je	@@3	;@0BAC1
	inc	ax	;@0BAC3
@@3:	push	word ptr ds:[CASE_SENSITIVE]	;@0BAC4
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@0BAC8
	push	di	;@0BACB
	xor	ah, ah	;@0BACC
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0BACE
	call	LOOKUP_COUNTED_NAME	;@0BAD2
	pop	di	;@0BAD5
	pop	ax	;@0BAD6
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@0BAD7
	mov	word ptr ds:[IMPORT_SYMBOL], bx	;@0BADA
	mov	word ptr ds:[IMPORT_REFERENCED], 0	;@0BADE
	push	di	;@0BAE4
	call	NEW_IMPORT	;@0BAE5
	pop	di	;@0BAE8
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BAE9
	mov	di, word ptr es:[di]	;@0BAED
@@4:	or	di, di	;@0BAF0
	je	@@5	;@0BAF2
	jmp	@@1	;@0BAF4
@@5:	pop	dx	;@0BAF7
	pop	bx	;@0BAF8
	pop	di	;@0BAF9
	mov	sp, bp	;@0BAFA
	pop	bp	;@0BAFC
	ret	;@0BAFD
; NEW_IMPORT: add the 12-byte import record at IMPORT_ENTRY_NAME to the import table (IMPORT_TABLE_SEG). The internal name IMPORT_SYMBOL
; gets a new imported symbol (SYF_IMPORTED, SY_IMPORT = the record) when it has none; an undefined external
; becomes imported (SYF_EXTERNAL cleared); a symbol already defined or imported is left as it is.
NEW_IMPORT:	push	bx	;@0BAFE
	mov	di, 0Ch	;@0BAFF
	push	di	;@0BB02
	mov	di, IMPORT_TABLE_END-2	;@0BB03
	call	ALLOC_FROM_POOL	;@0BB06
	jae	@@1	;@0BB09
	call	FAIL_POOL_FULL	;@0BB0B
@@1:	push	di	;@0BB0E
	mov	si, IMPORT_ENTRY_NAME	;@0BB0F
	mov	cx, 0Ch	;@0BB12
	shr	cx, 1	;@0BB15
	rep movsw	;@0BB17
	rcl	cx, 1	;@0BB19
	rep movsb	;@0BB1B
	mov	bx, word ptr ds:[IMPORT_SYMBOL]	;@0BB1D
	push	bx	;@0BB21
	and	bx, 3	;@0BB22
	shl	bx, 1	;@0BB25
	shl	bx, 1	;@0BB27
	shl	bx, 1	;@0BB29
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@0BB2B
	pop	bx	;@0BB2F
	cmp	word ptr es:[bx], -1	;@0BB30
	jne	@@2	;@0BB34
	call	MAKE_SYMBOL	;@0BB36
	mov	word ptr es:[di], 0	;@0BB39
	pop	word ptr es:[di+SY_IMPORT]	;@0BB3E
	mov	word ptr es:[di+SY_NAME], bx	;@0BB42
	mov	byte ptr es:[di+SY_FLAGS], SYF_IMPORTED	;@0BB46
	push	bx	;@0BB4B
	and	bx, 3	;@0BB4C
	shl	bx, 1	;@0BB4F
	shl	bx, 1	;@0BB51
	shl	bx, 1	;@0BB53
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@0BB55
	pop	bx	;@0BB59
	mov	word ptr es:[bx], di	;@0BB5A
	jmp	short @@3	;@0BB5D
@@2:	mov	di, word ptr es:[bx]	;@0BB5F
	push	di	;@0BB62
	and	di, 3	;@0BB63
	shl	di, 1	;@0BB66
	shl	di, 1	;@0BB68
	shl	di, 1	;@0BB6A
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@0BB6C
	pop	di	;@0BB70
	test	byte ptr es:[di+SY_FLAGS], SYF_EXTERNAL	;@0BB71
	je	@@4	;@0BB76
	pop	word ptr es:[di+SY_IMPORT]	;@0BB78
	or	byte ptr es:[di+SY_FLAGS], SYF_IMPORTED	;@0BB7C
	and	byte ptr es:[di+SY_FLAGS], 0FFh-SYF_EXTERNAL	;@0BB81
@@3:	pop	bx	;@0BB86
	ret	;@0BB87
@@4:	add	sp, 2	;@0BB88
	jmp	@@3	;@0BB8B
; FIND_EXETYPE_OS: AL = the target operating system (DEF_TARGET_OS: 1 OS/2, 2 Windows, 3 DOS 4), which
; BUILD_NE_HEADER puts in the NE header (NE_TARGET_OS).
FIND_EXETYPE_OS:	mov	al, byte ptr ds:[DEF_TARGET_OS]	;@0BB8D
	ret	;@0BB90
	db	3Bh, 0F7h, 0C3h	;@0BB91
; NEW_EXPORT: a cleared 10-byte export record (DEF_RECORD_POOL_SEG), added to the end of the
; export list (EXPORT_LIST, EXPORT_LIST_TAIL).
NEW_EXPORT:	push	ax	;@0BB94
	push	cx	;@0BB95
	push	si	;@0BB96
	mov	di, 0Ah	;@0BB97
	push	di	;@0BB9A
	mov	di, DEF_RECORD_POOL_SEG-4	;@0BB9B
	call	ALLOC_FROM_POOL	;@0BB9E
	jae	@@1	;@0BBA1
	call	FAIL_POOL_FULL	;@0BBA3
@@1:	push	di	;@0BBA6
	mov	cx, 5	;@0BBA7
	xor	ax, ax	;@0BBAA
	rep stosw	;@0BBAC
	pop	di	;@0BBAE
	mov	si, word ptr ds:[EXPORT_LIST_TAIL]	;@0BBAF
	and	si, si	;@0BBB3
	jne	@@2	;@0BBB5
	mov	word ptr ds:[EXPORT_LIST], di	;@0BBB7
	jmp	short @@3	;@0BBBB
@@2:	mov	word ptr es:[si], di	;@0BBBD
@@3:	mov	word ptr ds:[EXPORT_LIST_TAIL], di	;@0BBC0
	pop	si	;@0BBC4
	pop	cx	;@0BBC5
	pop	ax	;@0BBC6
	ret	;@0BBC7
; FIND_DUPLICATE_EXPORT, FIND_DUPLICATE_IMPORT: look the new export's names (NEW_EXPORT_NAME,
; NEW_EXPORT_INTERNAL) or import's name (IMPORT_INTERNAL_NAME) up in their lists; AX = the message when found, else 0.
FIND_DUPLICATE_EXPORT:	push	bx	;@0BBC8
	push	si	;@0BBC9
	mov	si, word ptr ds:[EXPORT_LIST]	;@0BBCA
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BBCE
	jmp	short @@2	;@0BBD2
@@1:	mov	ax, M_DEF_DUP_EXPORT_INTERNAL	;@0BBD4
	mov	bx, word ptr es:[si+EX_INTERNAL]	;@0BBD7
	cmp	bx, word ptr ds:[NEW_EXPORT_INTERNAL]	;@0BBDB
	je	@@3	;@0BBDF
	mov	ax, M_DEF_DUP_EXPORT_EXTERNAL	;@0BBE1
	mov	bx, word ptr es:[si+EX_NAME]	;@0BBE4
	cmp	bx, word ptr ds:[NEW_EXPORT_NAME]	;@0BBE8
	je	@@3	;@0BBEC
	mov	si, word ptr es:[si]	;@0BBEE
@@2:	or	si, si	;@0BBF1
	jne	@@1	;@0BBF3
	xor	ax, ax	;@0BBF5
@@3:	pop	si	;@0BBF7
	pop	bx	;@0BBF8
	ret	;@0BBF9
; FIND_DUPLICATE_IMPORT: AX = the message when an import with the internal name [IMPORT_INTERNAL_NAME] is already listed, else 0.
FIND_DUPLICATE_IMPORT:	push	bx	;@0BBFA
	push	si	;@0BBFB
	mov	si, word ptr ds:[IMPORT_LIST]	;@0BBFC
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BC00
	jmp	short @@2	;@0BC04
@@1:	mov	ax, M_DEF_DUP_IMPORT_INTERNAL	;@0BC06
	mov	bx, word ptr es:[si+IM_INTERNAL]	;@0BC09
	cmp	bx, word ptr ds:[IMPORT_INTERNAL_NAME]	;@0BC0D
	je	@@3	;@0BC11
	mov	si, word ptr es:[si]	;@0BC13
@@2:	or	si, si	;@0BC16
	jne	@@1	;@0BC18
	xor	ax, ax	;@0BC1A
@@3:	pop	si	;@0BC1C
	pop	bx	;@0BC1D
	ret	;@0BC1E
; TAKE_DEFINITION_FILE: (start-up) the .DEF file step. Clear the .DEF state (21h bytes from DEF_MODULE_KIND) and set
; PROTMODE_FLAG. Windows output without a .DEF file takes defaults (CODE_ATTRIBUTES 181h; DATA_ATTRIBUTES
; 81h and NE_PROGRAM_FLAGS 2, or for a DLL 3 and 8001h; heap 1000h, stack 1400h) with the warning
; M_NO_DEF_FILE. DOS output returns at once without a .DEF file, and sets NE_PROGRAM_FLAGS 2 with one.
; Then DEF_INIT, read the .DEF file named by DEF_FILE_LIST, if any, with READ_DEF_FILE (an error is
; FATAL, with the file name and line), DEF_FILL_DEFAULTS, and fill the hash table DEF_HASH_TABLE, which the
; linker's own names use from here on, with FFFFh.
TAKE_DEFINITION_FILE:	push	ds	;@0BC1F
	pop	es	;@0BC20
	mov	di, DEF_MODULE_KIND	;@0BC21
	mov	cx, 21h	;@0BC24
	xor	ax, ax	;@0BC27
	rep stosb	;@0BC29
	mov	byte ptr ds:[PROTMODE_FLAG], 1	;@0BC2B
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0BC30
	jne	@@3	;@0BC35
	cmp	word ptr ds:[DEF_FILE_LIST], 0	;@0BC37
	jne	@@4	;@0BC3C
	mov	word ptr ds:[CODE_ATTRIBUTES], 181h	;@0BC3E
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0BC44
	je	@@1	;@0BC49
	mov	word ptr ds:[DATA_ATTRIBUTES], 81h	;@0BC4B
	mov	word ptr ds:[NE_PROGRAM_FLAGS], 2	;@0BC51
	jmp	short @@2	;@0BC57
@@1:	mov	word ptr ds:[DATA_ATTRIBUTES], 3	;@0BC59
	mov	word ptr ds:[NE_PROGRAM_FLAGS], 8001h	;@0BC5F
@@2:	mov	word ptr ds:[DEF_HEAP_SIZE], 1000h	;@0BC65
	mov	word ptr ds:[DEF_STACK_SIZE], 1400h	;@0BC6B
	xor	ax, ax	;@0BC71
	push	ax	;@0BC73
	mov	ax, M_NO_DEF_FILE	;@0BC74
	push	ax	;@0BC77
	call	WARNING	;@0BC78
	jmp	short @@4	;@0BC7B
@@3:	cmp	word ptr ds:[DEF_FILE_LIST], 0	;@0BC7D
	je	@@6	;@0BC82
	mov	word ptr ds:[NE_PROGRAM_FLAGS], 2	;@0BC84
@@4:	call	DEF_INIT	;@0BC8A
	mov	dx, word ptr ds:[DEF_FILE_LIST]	;@0BC8D
	and	dx, dx	;@0BC91
	je	@@5	;@0BC93
	push	ds	;@0BC95
	add	dx, 2	;@0BC96
	mov	ax, 3D00h	;@0BC99
ifdef	IDE
	les	bx, ds:[DATA_SEGMENT_PTR]	;+AFA9
else
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0BC9C
	mov	ds, word ptr [bx]	;@0BCA0
endif
	call	OPEN_INPUT	;@0BCA2
	pop	ds	;@0BCA5
	mov	bx, ax	;@0BCA6
	push	bx	;@0BCA8
	call	READ_DEF_FILE	;@0BCA9
	pop	dx	;@0BCAC
	push	ax	;@0BCAD
	push	bx	;@0BCAE
	mov	bx, dx	;@0BCAF
ifdef	IDE
	push	cx	;+AFBC
	push	bx	;+AFBD
	OUTCALL	IDE_CLOSE	;+AFBE
	pop	cx	;+AFD4
else
	call	CLOSE_FILE	;@0BCB1
endif
	pop	bx	;@0BCB4
	pop	ax	;@0BCB5
	and	ax, ax	;@0BCB6
	jne	@@7	;@0BCB8
@@5:	call	DEF_FILL_DEFAULTS	;@0BCBA
	push	ds	;@0BCBD
	pop	es	;@0BCBE
	mov	di, DEF_HASH_TABLE	;@0BCBF
	mov	cx, NAME_HASH_BYTES	;@0BCC2
	shr	cx, 1	;@0BCC5
	mov	ax, 0FFFFh	;@0BCC7
	rep stosw	;@0BCCA
@@6:	ret	;@0BCCC
@@7:	push	cx	;@0BCCD
	mov	si, word ptr ds:[DEF_FILE_LIST]	;@0BCCE
	add	si, 2	;@0BCD2
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0BCD5
	mov	ds, word ptr [bx]	;@0BCD9
	push	ds	;@0BCDB
	push	si	;@0BCDC
	mov	ds, word ptr TABLES_SEGMENT	;@0BCDD
	mov	bx, 6	;@0BCE2
	push	bx	;@0BCE5
	push	ax	;@0BCE6
	call	FATAL	;@0BCE7
; RESOLVE_EXPORT_SYMBOLS: (a phase of PERFORM_LINK, NE output) find each export's symbol: unless EX_FLAGS already
; has 80h (EXPDEF), hash its entry name and look up its internal name (case per CASE_SENSITIVE_EXPORTS);
; store EX_SYMBOL and EX_NAME_ENTRY, set EX_FLAGS 80h, mark the symbol exported and referenced (81h), and
; make a not yet needed library module (MD_LINK_ORDER 1) linked (0). An internal name with no symbol
; gets the warning M_EXPORT_NOT_PUBLIC; it, and a second export of one symbol, are dropped (EX_ORDINAL
; FFFFh).
RESOLVE_EXPORT_SYMBOLS:	mov	di, word ptr ds:[EXPORT_LIST]	;@0BCEA
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BCEE
	jmp	@@6	;@0BCF2
@@1:	mov	dl, byte ptr es:[di+EX_FLAGS]	;@0BCF5
	mov	bx, word ptr es:[di+EX_INTERNAL]	;@0BCF9
	mov	cx, word ptr es:[di+EX_NAME]	;@0BCFD
	test	dl, 80h	;@0BD01
	jne	@@3	;@0BD04
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0BD06
	mov	si, cx	;@0BD0A
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0BD0C
	xor	ax, ax	;@0BD10
	cmp	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0	;@0BD12
	je	@@2	;@0BD17
	inc	ax	;@0BD19
@@2:	push	word ptr ds:[CASE_SENSITIVE]	;@0BD1A
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@0BD1E
	push	bx	;@0BD21
	xor	ah, ah	;@0BD22
	call	LOOKUP_COUNTED_NAME	;@0BD24
	pop	si	;@0BD27
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0BD28
	push	bx	;@0BD2C
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0BD2D
	xor	ah, ah	;@0BD31
	mov	byte ptr ds:[HASH_LOOKUP_MODE], 2	;@0BD33
	push	si	;@0BD38
	call	LOOKUP_COUNTED_NAME	;@0BD39
	pop	si	;@0BD3C
	pop	cx	;@0BD3D
	pop	ax	;@0BD3E
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@0BD3F
	mov	byte ptr ds:[HASH_LOOKUP_MODE], 0FFh	;@0BD42
	jb	@@8	;@0BD47
	mov	bx, word ptr es:[bx]	;@0BD49
@@3:	cmp	bx, -1	;@0BD4C
	je	@@8	;@0BD4F
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BD51
	mov	word ptr es:[di+EX_SYMBOL], bx	;@0BD55
	mov	word ptr es:[di+EX_NAME_ENTRY], cx	;@0BD59
	or	byte ptr es:[di+EX_FLAGS], 80h	;@0BD5D
	push	bx	;@0BD62
	and	bx, 3	;@0BD63
	shl	bx, 1	;@0BD66
	shl	bx, 1	;@0BD68
	shl	bx, 1	;@0BD6A
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@0BD6C
	pop	bx	;@0BD70
	test	byte ptr es:[bx+SY_FLAGS], SYF_EXPORTED	;@0BD71
	jne	@@9	;@0BD76
	or	byte ptr es:[bx+SY_FLAGS], SYF_EXPORTED or SYF_REFERENCED	;@0BD78
	mov	bx, word ptr es:[bx+SY_MODULE]	;@0BD7D
	push	bx	;@0BD81
	and	bx, 3	;@0BD82
	shl	bx, 1	;@0BD85
	shl	bx, 1	;@0BD87
	shl	bx, 1	;@0BD89
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@0BD8B
	pop	bx	;@0BD8F
	cmp	word ptr es:[bx+MD_LINK_ORDER], 1	;@0BD90
	jne	@@4	;@0BD95
	dec	word ptr es:[bx+MD_LINK_ORDER]	;@0BD97
@@4:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BD9B
@@5:	mov	di, word ptr es:[di]	;@0BD9F
@@6:	or	di, di	;@0BDA2
	je	@@7	;@0BDA4
	jmp	@@1	;@0BDA6
@@7:	ret	;@0BDA9
@@8:	push	ax	;@0BDAA
	push	bx	;@0BDAB
	push	cx	;@0BDAC
	push	dx	;@0BDAD
	push	si	;@0BDAE
	push	di	;@0BDAF
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0BDB0
	push	ds	;@0BDB4
	mov	di, MESSAGE_NAME_1	;@0BDB5
	push	di	;@0BDB8
	push	es	;@0BDB9
	push	si	;@0BDBA
	call	PASCAL_TO_ASCIZ	;@0BDBB
	push	ds	;@0BDBE
	mov	si, MESSAGE_NAME_1	;@0BDBF
	push	si	;@0BDC2
	mov	ax, 4	;@0BDC3
	push	ax	;@0BDC6
	mov	ax, M_EXPORT_NOT_PUBLIC	;@0BDC7
	push	ax	;@0BDCA
	call	WARNING	;@0BDCB
	pop	di	;@0BDCE
	pop	si	;@0BDCF
	pop	dx	;@0BDD0
	pop	cx	;@0BDD1
	pop	bx	;@0BDD2
	pop	ax	;@0BDD3
@@9:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BDD4
	mov	word ptr es:[di+EX_ORDINAL], 0FFFFh	;@0BDD8
	jmp	@@5	;@0BDDE
CODE_END
	end
