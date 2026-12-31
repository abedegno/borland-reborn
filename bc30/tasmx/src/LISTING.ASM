; LISTING.ASM: the listing file. LIST_INIT opens it, the LIST_ routines write its pages and headings
; and put the columns of a line in place as the layout records of DATA.ASM describe them
; (LIST_FIELDS_LINE), LIST_CLOSE ends it.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	BUFFER_ADVANCE, BUFFER_CLEAR, BUFFER_NEXT_BLOCK, BUFFER_POINTER, BUFFER_SET_LENGTH
	public	COPY_STRING, EXPAND_TABS, FAR_LIST_SOURCE_LINE, FAR_XREF_NOTE_DEF
	public	FAR_XREF_NOTE_NOCREF, FAR_XREF_NOTE_USE, FATAL_LIST_WRITE, FATAL_XREF_FILE_WRITE
	public	FIELDS_WIDTH, FIELDS_WIDTH_ALL, FIELDS_WIDTH_TEXT, FREE_TEXT_BUFFERS, LIST_BUFFER
	public	LIST_CLOSE, LIST_CLOSE_PAREN, LIST_DEPTH, LIST_DUP_COUNT, LIST_ERROR_LINE
	public	LIST_ERROR_TEXT, LIST_FIELDS_LINE, LIST_FLUSH, LIST_FORM_FEED, LIST_HEX_WITH_SUFFIX
	public	LIST_INIT, LIST_LAYOUT, LIST_LINE_OUT, LIST_LOCATION, LIST_LOCATION_RETF
	public	LIST_NEW_PAGE, LIST_NEXT_SECTION, LIST_NUMBER, LIST_NUMBER_BODY, LIST_PAGE_BREAK
	public	LIST_REP_PREFIX, LIST_RESERVED_BYTES, LIST_ROOM, LIST_ROOM_FLUSH, LIST_SEGMENT_PREFIX
	public	LIST_SET_OUT_POS, LIST_SIZE_PREFIX, LIST_SOURCE_LINE, LIST_TABLES, LIST_TABLE_FIELDS
	public	LIST_TEXT, LIST_TOP_OF_PAGE, LIST_WRITE_LINE, NEW_TEXT_BUFFER, PUT_CODE_CHAR, PUT_DATE
	public	PUT_DECIMAL, PUT_DIGIT, PUT_FIELD, PUT_FIELD_BLANK_FILLED, PUT_FIELD_PADDED
	public	PUT_FIELD_RIGHT, PUT_FIELD_TEXT, PUT_FIELD_TEXT_RIGHT, PUT_FIXUP_MARK, PUT_HEX
	public	PUT_HEX_BACKWARD, PUT_HEX_BYTE, PUT_HEX_NZ, PUT_LOW_HEX_DIGIT, PUT_PAGE_NUMBER
	public	PUT_SOURCE_FIELD, PUT_THREE_NUMBERS, PUT_TIME, PUT_TWO_DIGITS, SET_BIN_WIDTH
	public	SET_BUFFER_WIDTHS, SET_DEPTH_WIDTH, SET_FIELD_WIDTH, SET_LINUM_WIDTH, SET_LIST_TEXT
	public	SET_PAGE_LENGTH, SET_PAGE_WIDTH, SET_PCNT_WIDTH, SET_SUBTITLE, SET_TAB_SIZE
	public	SET_TEXT_WIDTH, SET_TITLE, TEXT_BUFFER_NEXT_BLOCK, TRIM_BLANKS, UNLIST_LINE
	public	UNLIST_LINE_ALWAYS, UNLIST_LINE_ALWAYS_RETF, WRITE_XREF_FILE, LIST_CODE_TEXT
	extrn	LIST_RECORDED_ERRORS:near, LIST_SYMBOLS:near, NEW_XREF_ENTRY:near, XREF_ADD:near
	extrn	XREF_WRITE_RECORDS:near
SEG1	segment byte public 'CODE'
SEG1	ends
SEG2	segment byte public 'CODE'
	extrn	ALLOC_BLOCK:far, DOS_ALLOC_SEGMENT:far, DOS_CLOSE:far, DOS_CREATE:far, DOS_FREE_SEGMENT:far
	extrn	DOS_LARGEST_BLOCK:far, DOS_WRITE:far, FREE_BLOCK:far, GET_DATE:far, GET_TIME:far
	extrn	HANDLE_ADDRESS:far
SEG2	ends
SEG3	segment byte public 'CODE'
	extrn	EXPAND_MESSAGE:far
SEG3	ends
	extrn	BANNER_FIELD:abs, BANNER_FIELD_BUFFER:abs, BANNER_FIELD_WIDTH:abs, DEPTH_FIELD:abs
	extrn	DEPTH_FIELD_GAP:abs, DEPTH_FIELD_WIDTH:abs, ERROR_SUMMARY_WIDTH:abs
	extrn	FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs, FIXUP_MARK_SUFFIXES:abs
	extrn	LAYOUT_ERROR_SUMMARY:abs, LAYOUT_PAGE_HEADINGS:abs, LAYOUT_SOURCE_LINE:abs
	extrn	LAYOUT_SYMBOL_TABLE:abs, LAYOUT_SYMTAB_PLAIN:abs, LAYOUT_SYMTAB_XREF:abs
	extrn	LINUM_FIELD:abs, LISTING_FLAGS:abs, LIST_AT_PAGE_TOP:abs, LIST_BANNER_PTR:abs
	extrn	LIST_BUFFER_BYTES:abs, LIST_BUFFER_PARAS:abs, LIST_CODE_FIELD:abs
	extrn	LIST_ERROR_FIELD:abs, LIST_FILE_HANDLE:abs, LIST_LINE_CONTINUES:abs
	extrn	LIST_LINE_NUMBER:abs, LIST_LINE_START:abs, LIST_LINE_UNLISTED:abs
	extrn	LIST_OFFSET_FIELD_WIDTH:abs, LIST_OUT_POS:abs, LIST_PAGE_LENGTH:abs
	extrn	LIST_PAGE_LINES:abs, LIST_PAGE_NUMBER:abs, LIST_PAGE_WIDTH:abs
	extrn	LIST_SECTION_NUMBER:abs, LIST_SOURCE_FIELD_WIDTH:abs, LIST_SOURCE_NAME_PTR:abs
	extrn	LIST_TAB_SIZE:abs, LIST_TEXT_FIELD:abs, LIST_VALUE:abs, OPTION_FLAGS:abs
	extrn	PAGE_TEXT:abs, PAGE_TITLE:abs, PCNT_FIELD:abs, PCNT_FIELD_GAP:abs
	extrn	PCNT_FIELD_WIDTH:abs, SOURCE_FIELD:abs, SOURCE_FIELD_BUFFER:abs
	extrn	SOURCE_FIELD_WIDTH:abs, SUBTITLE_FIELD:abs, SUBTITLE_FIELD_WIDTH:abs
	extrn	TABLE_HEADING_PENDING:abs, TITLE_FIELD:abs, TITLE_FIELD_WIDTH:abs, TITLE_LENGTH:abs
	extrn	TXT_ERROR_SUMMARY:abs, TXT_SYMBOL_TABLE:abs, USED_386:abs, XREF_FIELD_WIDTH:abs
	extrn	XREF_RECORD_START:abs
SEG2	segment byte public 'CODE'
	assume	cs:SEG2
; LIST_INIT: start the listing: its state cleared, the page 62 lines by 132 columns, tabs of 8. It
; allocates the output buffer (LIST_BUFFER), creates the listing file DX (fatal 7 when it cannot),
; and sets the offset and source column widths (wider offsets after P386). It sets up the page
; heading and source line fields, putting the banner BX with the date and time on the first heading
; line and the source file name DI on the second.
LIST_INIT:	mov	word ptr ds:[LIST_SOURCE_NAME_PTR], di
	mov	word ptr ds:[LIST_BANNER_PTR], bx
	xor	ax, ax
	mov	cx, 3Bh
	push	ds
	pop	es
	mov	di, LIST_OUT_POS
	rep stosb
	mov	word ptr ds:[LIST_PAGE_LENGTH], 3Eh
	mov	word ptr ds:[LIST_PAGE_WIDTH], 84h
	mov	byte ptr ds:[LIST_AT_PAGE_TOP], 1
	mov	word ptr ds:[LIST_TAB_SIZE], 8
	call	LIST_BUFFER
	call	far ptr DOS_CREATE
	jae	@@1
	jmp	FATAL_LIST_WRITE
@@1:	mov	word ptr ds:[LIST_FILE_HANDLE], bx
	mov	word ptr ds:[LIST_OUT_POS], 0
	mov	byte ptr ds:[LIST_OFFSET_FIELD_WIDTH], 4
	mov	byte ptr ds:[LIST_SOURCE_FIELD_WIDTH], 60h
	cmp	byte ptr ds:[USED_386], 0
	je	@@2
	add	byte ptr ds:[LIST_OFFSET_FIELD_WIDTH], 4
	sub	byte ptr ds:[LIST_SOURCE_FIELD_WIDTH], 4
@@2:	mov	si, LAYOUT_PAGE_HEADINGS
	call	SET_BUFFER_WIDTHS
	mov	si, LAYOUT_SOURCE_LINE
	call	SET_BUFFER_WIDTHS
	mov	ax, word ptr ds:[BANNER_FIELD_BUFFER]
	call	far ptr HANDLE_ADDRESS
	mov	di, bp
	add	di, 6
	mov	si, word ptr ds:[LIST_BANNER_PTR]
	call	COPY_STRING
	mov	al, ' '
	mov	cx, 8
	rep stosb
	call	PUT_DATE
	mov	al, ' '
	stosb
	call	PUT_TIME
	sub	di, bp
	sub	di, 6
	mov	word ptr es:[bp+TBUF_LENGTH], di
	mov	ax, word ptr ds:[SOURCE_FIELD_BUFFER]
	call	far ptr HANDLE_ADDRESS
	mov	di, bp
	add	di, 6
	mov	si, word ptr ds:[LIST_SOURCE_NAME_PTR]
	call	COPY_STRING
	sub	di, bp
	sub	di, 6
	mov	word ptr es:[bp+TBUF_LENGTH], di
	retf
; LIST_BUFFER: the listing's output buffer: as much memory as there is, between 40h and 800h
; paragraphs.
LIST_BUFFER:	call	far ptr DOS_LARGEST_BLOCK
	cmp	ax, 800h
	jae	@@1
	cmp	ax, 40h
	jae	@@2
	mov	ax, 40h
	jmp	short @@2
@@1:	mov	ax, 800h
@@2:	mov	cx, ax
	call	far ptr DOS_ALLOC_SEGMENT
	mov	word ptr ds:[LIST_OUT_POS+2], ax
	mov	es, ax
	xor	ax, ax
	xor	di, di
	mov	word ptr ds:[LIST_BUFFER_PARAS], cx
	shl	cx, 3
	push	cx
	shl	cx, 1
	mov	word ptr ds:[LIST_BUFFER_BYTES], cx
	pop	cx
	rep stosw
	ret
; SET_BUFFER_WIDTHS, FREE_TEXT_BUFFERS: the listing's fields from the layout table at SI (ended by
; 0FFFFh). SET_BUFFER_WIDTHS sets each field's gap, width and buffer size and gives it a new first
; text buffer block. FREE_TEXT_BUFFERS frees every block of each field's chain (FREE_BLOCK).
SET_BUFFER_WIDTHS:	mov	bx, word ptr [si]
	cmp	bx, -1
	je	@@1
	xor	ah, ah
	mov	al, byte ptr [si+LAY_WIDTH]
	mov	word ptr [bx+LFLD_WIDTH], ax
	mov	al, byte ptr [si+LAY_GAP]
	mov	word ptr [bx+LFLD_GAP], ax
	mov	ax, word ptr [si+LAY_SIZE]
	mov	word ptr [bx+LFLD_SIZE], ax
	push	si
	call	NEW_TEXT_BUFFER
	pop	si
	mov	word ptr [bx], ax
	mov	word ptr [bx+LFLD_CURRENT], ax
	add	si, 6
	jmp	SET_BUFFER_WIDTHS
@@1:	ret
FREE_TEXT_BUFFERS:	mov	bx, word ptr [si]
	cmp	bx, -1
	je	@@3
	mov	cx, word ptr [bx]
@@1:	jcxz	@@2
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	word ptr es:[bp+TBUF_NEXT]
	mov	dx, word ptr [bx+LFLD_SIZE]
	add	dx, 15h
	mov	cl, 4
	shr	dx, cl
	call	far ptr FREE_BLOCK
	pop	cx
	jmp	@@1
@@2:	add	si, 6
	jmp	FREE_TEXT_BUFFERS
@@3:	ret
; NEW_TEXT_BUFFER: a listing text buffer block for the buffer BX's width.
NEW_TEXT_BUFFER:	mov	ax, word ptr [bx+LFLD_SIZE]
	add	ax, 15h
	mov	cl, 4
	shr	ax, cl
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	call	far ptr HANDLE_ADDRESS
	xor	cx, cx
	mov	word ptr es:[bp+TBUF_NEXT], cx
	mov	word ptr es:[bp+TBUF_LENGTH], cx
	mov	cx, bp
	add	cx, 6
	mov	word ptr es:[bp+TBUF_START], cx
	ret
; LIST_CLOSE: free the listing's buffer and close its file.
LIST_CLOSE:	mov	ax, word ptr ds:[LIST_OUT_POS+2]
	and	ax, ax
	je	@@1
	mov	dx, word ptr ds:[LIST_BUFFER_PARAS]
	call	far ptr DOS_FREE_SEGMENT
	mov	word ptr ds:[LIST_OUT_POS+2], 0
@@1:	mov	bx, word ptr ds:[LIST_FILE_HANDLE]
	and	bx, bx
	jne	@@2
	retf
@@2:	call	far ptr DOS_CLOSE
	mov	word ptr ds:[LIST_FILE_HANDLE], 0
	retf
; LIST_TABLES: the tables at the end of the listing. With %SYMS (LISTF_SYMBOLS) it writes the symbol
; table (LIST_SYMBOLS) under the page heading "Symbol Table", with %TRUNC off and, without
; cross-referencing, %CREFREF/%CREFUREF off. Then it writes the error summary (LIST_RECORDED_ERRORS)
; under "Error Summary". Then it frees the fields' buffers and closes the listing (LIST_CLOSE; fatal
; 7 on failure).
LIST_TABLES:	call	LIST_TOP_OF_PAGE
	mov	si, LAYOUT_SOURCE_LINE
	call	FREE_TEXT_BUFFERS
	mov	bx, SUBTITLE_FIELD
	call	BUFFER_CLEAR
	test	word ptr ds:[LISTING_FLAGS], LISTF_SYMBOLS
	je	@@2
	mov	si, LAYOUT_SYMBOL_TABLE
	call	SET_BUFFER_WIDTHS
	call	LIST_TABLE_FIELDS
	mov	si, TXT_SYMBOL_TABLE
	call	PUT_SOURCE_FIELD
	test	word ptr ds:[LISTING_FLAGS], LISTF_CREF
	jne	@@1
	and	word ptr ds:[LISTING_FLAGS], not (LISTF_ONLY_UNREFERENCED+LISTF_ONLY_REFERENCED)
@@1:	and	word ptr ds:[LISTING_FLAGS], not LISTF_TRUNCATE
	call	LIST_SYMBOLS
	call	LIST_TOP_OF_PAGE
	mov	si, LAYOUT_SYMBOL_TABLE
	call	FREE_TEXT_BUFFERS
@@2:	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]
	mov	byte ptr ds:[ERROR_SUMMARY_WIDTH], al
	mov	si, LAYOUT_ERROR_SUMMARY
	call	SET_BUFFER_WIDTHS
	mov	si, TXT_ERROR_SUMMARY
	call	PUT_SOURCE_FIELD
	call	LIST_RECORDED_ERRORS
	cmp	byte ptr ds:[TABLE_HEADING_PENDING], 0
	je	@@3
	call	LIST_TOP_OF_PAGE
@@3:	mov	si, LAYOUT_ERROR_SUMMARY
	call	FREE_TEXT_BUFFERS
	mov	si, LAYOUT_PAGE_HEADINGS
	call	FREE_TEXT_BUFFERS
	call	far ptr LIST_CLOSE
	jb	FATAL_LIST_WRITE
	retf
; PUT_SOURCE_FIELD: the zero-ended string SI into the text buffer of the source name field
; (SOURCE_FIELD).
PUT_SOURCE_FIELD:	mov	bx, SOURCE_FIELD
	call	BUFFER_POINTER
	call	COPY_STRING
	jmp	BUFFER_SET_LENGTH
; FATAL_LIST_WRITE, FATAL_XREF_FILE_WRITE: fatal error 7 (error writing listing file: the listing
; could not be created, written or closed) and fatal error 0Dh (error writing cross reference file:
; the .XRF file could not be created, written or closed), through FATAL_EXIT_SP.
FATAL_LIST_WRITE:	mov	byte ptr ds:[FATAL_ERROR_CODE], 7
	stc
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
; WRITE_XREF_FILE: create the cross-reference file DX, write all of it (XREF_WRITE_RECORDS, with the
; module name SI) through the listing's output buffer, and close it. Fatal 0Dh when it cannot be
; created, written or closed.
WRITE_XREF_FILE:	push	si
	push	dx
	call	LIST_BUFFER
	pop	dx
	call	far ptr DOS_CREATE
	pop	si
	jb	FATAL_XREF_FILE_WRITE
	mov	word ptr ds:[LIST_FILE_HANDLE], bx
	xor	ax, ax
	mov	word ptr ds:[LIST_OUT_POS], ax
	mov	word ptr ds:[XREF_RECORD_START], ax
	call	XREF_WRITE_RECORDS
	call	far ptr LIST_CLOSE
	jb	FATAL_XREF_FILE_WRITE
	retf
FATAL_XREF_FILE_WRITE:	mov	byte ptr ds:[FATAL_ERROR_CODE], 0Dh
	stc
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
; SET_PAGE_WIDTH: %PAGESIZE's columns: [LIST_PAGE_WIDTH] = CL, and the listing's fields laid out
; again (LIST_LAYOUT); far.
SET_PAGE_WIDTH:	mov	byte ptr ds:[LIST_PAGE_WIDTH], cl
	call	LIST_LAYOUT
	retf
; SET_PAGE_LENGTH, SET_PAGE_WIDTH: %PAGESIZE's rows (LIST_PAGE_LENGTH) and columns
; (LIST_PAGE_WIDTH).
SET_PAGE_LENGTH:	mov	byte ptr ds:[LIST_PAGE_LENGTH], cl
	retf
; SET_TITLE: TITLE: the CX characters at ES:DI become the listing's title (text buffer TITLE_FIELD).
SET_TITLE:	mov	bx, TITLE_FIELD
; SET_LIST_TEXT: the CX characters at ES:DI (256 at most) copied into the listing text buffer BX;
; far.
SET_LIST_TEXT:	cmp	cx, 100h
	jb	@@1
	mov	cx, 100h
@@1:	push	si
	mov	si, di
	push	es
	call	BUFFER_POINTER
	pop	ds
	rep movsb
	push	ss
	pop	ds
	call	BUFFER_SET_LENGTH
	pop	si
	retf
; SET_SUBTITLE, SET_TITLE, SET_LIST_TEXT: the listing's subtitle (SUBTITLE_FIELD) or title
; (TITLE_FIELD): the CX characters at ES:DI (256 at most) into that text buffer.
SET_SUBTITLE:	mov	bx, SUBTITLE_FIELD
	jmp	SET_LIST_TEXT
; LIST_NEXT_SECTION: PAGE +: the next section (LIST_SECTION_NUMBER), from page 0. It falls into
; LIST_PAGE_BREAK, so it also starts a new page.
LIST_NEXT_SECTION:	inc	word ptr ds:[LIST_SECTION_NUMBER]
	mov	word ptr ds:[LIST_PAGE_NUMBER], 0
; LIST_PAGE_BREAK, LIST_FORM_FEED, LIST_TOP_OF_PAGE: a form feed into the listing's output buffer,
; which marks the listing as at the top of a page (LIST_AT_PAGE_TOP) so that the next line gets the
; page heading. LIST_PAGE_BREAK (far) and LIST_TOP_OF_PAGE skip it when the listing is at the top of
; a page already, and LIST_FORM_FEED always writes it. LIST_TOP_OF_PAGE then writes the output
; buffer to the file (LIST_FLUSH).
LIST_PAGE_BREAK:	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 1
	je	@@1
	push	si
	call	LIST_FORM_FEED
	pop	si
@@1:	retf
LIST_FORM_FEED:	mov	cx, 2
	call	LIST_ROOM_FLUSH
	mov	al, 0Ch
	stosb
	call	LIST_SET_OUT_POS
	mov	byte ptr ds:[LIST_AT_PAGE_TOP], 1
	ret
LIST_TOP_OF_PAGE:	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 0
	jne	@@1
	call	LIST_FORM_FEED
@@1:	jmp	LIST_FLUSH
; LIST_TEXT: the source text BX into the text field.
LIST_TEXT:	push	si
	mov	si, bx
	mov	bx, LIST_TEXT_FIELD
	mov	cx, word ptr [bx+LFLD_SIZE]
	call	BUFFER_POINTER
	call	EXPAND_TABS
	call	BUFFER_SET_LENGTH
; TEXT_BUFFER_NEXT_BLOCK: after text was put in the field BX's current block ES:BP, make the block
; after it current (LFLD_CURRENT), allocating and linking a new block when there is none. The next
; text then goes on a line of its own. Far return, for LIST_TEXT and LIST_ERROR_TEXT.
TEXT_BUFFER_NEXT_BLOCK:	mov	ax, word ptr es:[bp+TBUF_NEXT]
	and	ax, ax
	jne	@@1
	push	es
	push	bp
	call	NEW_TEXT_BUFFER
	pop	bp
	pop	es
	mov	word ptr es:[bp+TBUF_NEXT], ax
@@1:	mov	word ptr [bx+LFLD_CURRENT], ax
	pop	si
	retf
; LIST_LOCATION: the location DX:AX as CX bytes of hex (2 or 4) into the location counter's field,
; unless that field already has text.
LIST_LOCATION:	push	si
	mov	word ptr ds:[LIST_VALUE], ax
	mov	word ptr ds:[LIST_VALUE+2], dx
	mov	bx, PCNT_FIELD
	call	BUFFER_POINTER
	cmp	word ptr es:[bp+TBUF_LENGTH], 0
	jne	@@1
	mov	si, LIST_VALUE
	call	PUT_HEX
	call	BUFFER_SET_LENGTH
@@1:	pop	si
	retf
; LIST_LOCATION_RETF: return (far): a jump island placed after LIST_LOCATION.
LIST_LOCATION_RETF:	retf
; LIST_ERROR_TEXT: an error message expanded into the listing's error buffer (LIST_ERROR_FIELD).
LIST_ERROR_TEXT:	push	si
	mov	bx, LIST_ERROR_FIELD
	call	BUFFER_POINTER
	push	es
	push	bp
	call	far ptr EXPAND_MESSAGE
	pop	bp
	pop	es
	call	BUFFER_SET_LENGTH
	jmp	TEXT_BUFFER_NEXT_BLOCK
; LIST_DEPTH: the nesting depth AX into its field (a blank for 0).
LIST_DEPTH:	push	si
	mov	bx, DEPTH_FIELD
	push	ax
	call	BUFFER_POINTER
	pop	ax
	or	ax, ax
	je	@@2
	mov	cx, ax
	call	PUT_DECIMAL
@@1:	call	BUFFER_SET_LENGTH
	pop	si
	retf
@@2:	mov	al, ' '
	stosb
	jmp	@@1
; UNLIST_LINE, UNLIST_LINE_ALWAYS: keep the current line out of the listing (LIST_LINE_UNLISTED),
; unless /la asked for everything.
UNLIST_LINE:	testflag	word ptr ds:[OPTION_FLAGS], OPTF_EXPANDED_LISTING
	jne	UNLIST_LINE_ALWAYS_RETF
UNLIST_LINE_ALWAYS:	mov	byte ptr ds:[LIST_LINE_UNLISTED], 1
; UNLIST_LINE_ALWAYS_RETF: return (far): a jump island placed after UNLIST_LINE_ALWAYS.
UNLIST_LINE_ALWAYS_RETF:	retf
; LIST_HEX_WITH_SUFFIX: the CX bytes at BX as hex in the code field, then the DL-th fixup mark
; (FIXUP_MARK_SUFFIXES: "r", "s", "e", ...) and a blank.
LIST_HEX_WITH_SUFFIX:	push	si
	mov	si, bx
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	call	PUT_HEX
	call	PUT_FIXUP_MARK
	call	BUFFER_ADVANCE
	pop	si
	retf
; PUT_FIXUP_MARK: the DL-th text of FIXUP_MARK_SUFFIXES (each its length, then its letters) and a
; blank at ES:DI.
PUT_FIXUP_MARK:	mov	si, FIXUP_MARK_SUFFIXES
@@1:	cmp	dl, 0
	je	@@2
	mov	al, byte ptr [si]
	mov	ah, 0
	inc	ax
	add	si, ax
	dec	dl
	jmp	@@1
@@2:	lodsb
	mov	cl, al
	mov	ch, 0
	rep movsb
	mov	al, ' '
	stosb
	ret
; LIST_RESERVED_BYTES: CX "??" pairs and a blank in the code field: bytes reserved with no value
; ("?"), for RESERVE_BYTES.
LIST_RESERVED_BYTES:	push	si
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	mov	ax, '??'
	rep stosw
	mov	al, ' '
	stosb
	call	BUFFER_ADVANCE
	pop	si
	retf
; LIST_SEGMENT_PREFIX, LIST_SIZE_PREFIX, LIST_REP_PREFIX: the prefix byte AL as two hex digits in
; the code field, followed by ": " for a segment override (EMIT_OVERRIDE_BYTE), "| " for an operand-
; or address-size prefix 66h/67h (EMIT_SIZE_PREFIX_BYTE), or "> " for LOCK, REP or REPNE
; (EMIT_PREFIX_BYTE).
LIST_SEGMENT_PREFIX:	push	si
	mov	word ptr ds:[LIST_VALUE], ax
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	mov	si, LIST_VALUE
	mov	cx, 1
	call	PUT_HEX
	mov	ax, ' '*256+':'
	stosw
	call	BUFFER_ADVANCE
	pop	si
	retf
LIST_SIZE_PREFIX:	push	si
	mov	word ptr ds:[LIST_VALUE], ax
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	mov	si, LIST_VALUE
	mov	cx, 1
	call	PUT_HEX
	mov	ax, ' '*256+'|'
	stosw
	call	BUFFER_ADVANCE
	pop	si
	retf
LIST_REP_PREFIX:	push	si
	mov	word ptr ds:[LIST_VALUE], ax
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	mov	si, LIST_VALUE
	mov	cx, 1
	call	PUT_HEX
	mov	ax, ' '*256+'>'
	stosw
	call	BUFFER_ADVANCE
	pop	si
	retf
; PUT_CODE_CHAR: AL to the text buffer at LIST_CODE_FIELD.
PUT_CODE_CHAR:	push	si
	mov	bx, LIST_CODE_FIELD
	push	ax
	call	BUFFER_POINTER
	pop	ax
	stosb
	call	BUFFER_ADVANCE
	pop	si
	retf
; LIST_CODE_TEXT: the CX characters at ES:DI into the code field.
LIST_CODE_TEXT:	push	si
	push	ds
	mov	si, di
	push	es
	push	cx
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	pop	cx
	pop	ds
	rep movsb
	pop	ds
	call	BUFFER_ADVANCE
	pop	si
	retf
; LIST_NUMBER: the number DX:AX in hex into the code field: two bytes of it, or four when DX is not
; 0; when CL is FFh, negated and after a "-". LIST_NUMBER_BODY is the part after SI is saved.
LIST_NUMBER:	push	si
LIST_NUMBER_BODY:	mov	bx, LIST_CODE_FIELD
	push	ax
	call	BUFFER_POINTER
	pop	ax
	cmp	cl, 0FFh
	jne	@@1
	not	ax
	not	dx
	add	ax, 1
	adc	dx, 0
	push	ax
	mov	al, '-'
	stosb
	pop	ax
@@1:	mov	word ptr ds:[LIST_VALUE], ax
	mov	cx, 2
	or	dx, dx
	je	@@2
	mov	word ptr ds:[LIST_VALUE+2], dx
	add	cx, cx
@@2:	mov	si, LIST_VALUE
	call	PUT_HEX
	call	BUFFER_ADVANCE
	pop	si
	retf
; LIST_DUP_COUNT: a DUP's repeat count DX:AX in hex (leading zero bytes left out) and "*(" in the
; listing's code field, for NOTE_DUP_START. LIST_CLOSE_PAREN writes the ")" at the DUP's end.
LIST_DUP_COUNT:	push	si
	mov	word ptr ds:[LIST_VALUE], ax
	mov	word ptr ds:[LIST_VALUE+2], dx
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	mov	si, LIST_VALUE
	mov	cx, 4
	call	PUT_HEX_NZ
	mov	ax, '('*256+'*'
	stosw
	call	BUFFER_ADVANCE
	pop	si
	retf
; LIST_CLOSE_PAREN: end the code field's group with ")".
LIST_CLOSE_PAREN:	push	si
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	dec	di
	mov	ax, ' '*256+')'
	stosw
	call	BUFFER_ADVANCE
	pop	si
	retf
; FAR_LIST_SOURCE_LINE: a far entry (call and RETF) to LIST_SOURCE_LINE.
FAR_LIST_SOURCE_LINE:	call	LIST_SOURCE_LINE
	retf
; FAR_XREF_NOTE_DEF, FAR_XREF_NOTE_USE, FAR_XREF_NOTE_NOCREF: a cross-reference entry
; (NEW_XREF_ENTRY, XREF_ADD) for a symbol. FAR_XREF_NOTE_DEF records the definition (kind 1) of the
; symbol AX, and FAR_XREF_NOTE_USE a use of the symbol BX; both only with cross-referencing on
; (LISTF_CREF). FAR_XREF_NOTE_NOCREF always records a %NOCREF name AX (kind 2), after which the
; symbol's uses are no longer recorded.
FAR_XREF_NOTE_DEF:	testflag	word ptr ds:[LISTING_FLAGS], LISTF_CREF
	je	@@1
	push	si
	mov	bx, ax
	call	NEW_XREF_ENTRY
	mov	byte ptr es:[bp+XENT_FLAGS], 1
	call	XREF_ADD
	pop	si
@@1:	retf
FAR_XREF_NOTE_USE:	testflag	word ptr ds:[LISTING_FLAGS], LISTF_CREF
	je	@@1
	push	si
	call	NEW_XREF_ENTRY
	call	XREF_ADD
	pop	si
@@1:	retf
FAR_XREF_NOTE_NOCREF:	push	si
	mov	bx, ax
	call	NEW_XREF_ENTRY
	mov	byte ptr es:[bp+XENT_FLAGS], 2
	call	XREF_ADD
	pop	si
	retf
; SET_DEPTH_WIDTH: %DEPTH: the nesting depth field's width (DEPTH_FIELD) set to CL, through
; SET_FIELD_WIDTH.
SET_DEPTH_WIDTH:	mov	bx, DEPTH_FIELD
; SET_FIELD_WIDTH, SET_DEPTH_WIDTH, SET_LINUM_WIDTH, SET_PCNT_WIDTH: the width CL of a listing
; line's field: the nesting depth (DEPTH_FIELD, %DEPTH), the line number (LINUM_FIELD, %LINUM), the
; location counter (PCNT_FIELD, %PCNT). The code bytes are at LIST_CODE_FIELD (%BIN), the source
; text at LIST_TEXT_FIELD (%TEXT).
SET_FIELD_WIDTH:	xor	ch, ch
	mov	word ptr [bx+LFLD_WIDTH], cx
	retf
SET_LINUM_WIDTH:	mov	bx, LINUM_FIELD
	jmp	SET_FIELD_WIDTH
SET_PCNT_WIDTH:	mov	bx, PCNT_FIELD
	jmp	SET_FIELD_WIDTH
; SET_BIN_WIDTH, SET_TEXT_WIDTH: %BIN's and %TEXT's field widths.
SET_BIN_WIDTH:	mov	bx, LIST_CODE_FIELD
	jmp	SET_FIELD_WIDTH
SET_TEXT_WIDTH:	mov	bx, LIST_TEXT_FIELD
	jmp	SET_FIELD_WIDTH
; SET_TAB_SIZE: %TABSIZE: the tab width CX (LIST_TAB_SIZE; 8 for 0 or above 15).
SET_TAB_SIZE:	jcxz	@@1
	cmp	cx, 10h
	jb	@@2
@@1:	mov	cx, 8
@@2:	mov	word ptr ds:[LIST_TAB_SIZE], cx
	retf
; LIST_NEW_PAGE: when the listing is at the top of a page (LIST_AT_PAGE_TOP, set by a form feed),
; the page heading. It writes the banner line with date, time and "Page" with the page number
; (advanced here), the source name line, the TITLE line (copied again from the TITLE text), the
; SUBTTL line and a blank line, counted as 5 lines of the page. Does nothing elsewhere.
LIST_NEW_PAGE:	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 0
	je	@@1
	push	si
	mov	byte ptr ds:[LIST_AT_PAGE_TOP], 0
	mov	word ptr ds:[LIST_PAGE_LINES], 0
	inc	word ptr ds:[LIST_PAGE_NUMBER]
	mov	cx, word ptr ds:[BANNER_FIELD_WIDTH]
	add	cx, 14h
	call	LIST_ROOM
	mov	bx, BANNER_FIELD
	call	PUT_FIELD_BLANK_FILLED
	mov	si, PAGE_TEXT
	call	COPY_STRING
	call	PUT_PAGE_NUMBER
	call	LIST_WRITE_LINE
	mov	cx, word ptr ds:[SOURCE_FIELD_WIDTH]
	call	LIST_ROOM
	mov	bx, SOURCE_FIELD
	call	PUT_FIELD_TEXT
	call	LIST_WRITE_LINE
	push	ss
	pop	es
	mov	di, PAGE_TITLE
	mov	cx, word ptr ds:[TITLE_LENGTH]
	call	far ptr SET_TITLE
	mov	cx, word ptr ds:[TITLE_FIELD_WIDTH]
	call	LIST_ROOM
	mov	bx, TITLE_FIELD
	call	PUT_FIELD_TEXT
	call	LIST_WRITE_LINE
	mov	cx, word ptr ds:[SUBTITLE_FIELD_WIDTH]
	call	LIST_ROOM
	mov	bx, SUBTITLE_FIELD
	call	PUT_FIELD_TEXT
	call	LIST_WRITE_LINE
	xor	cx, cx
	call	LIST_ROOM
	call	LIST_WRITE_LINE
	add	word ptr ds:[LIST_PAGE_LINES], 5
	pop	si
@@1:	ret
; PUT_FIELD_BLANK_FILLED: PUT_FIELD_TEXT, then blanks to the end of the field's width.
PUT_FIELD_BLANK_FILLED:	call	PUT_FIELD_TEXT
	mov	cx, dx
	mov	al, ' '
	rep stosb
	ret
; PUT_FIELD_TEXT: the text buffer of the field BX into the listing line (ES:DI), as much of it as
; the field's width takes (LFLD_WIDTH); DX = the columns left.
PUT_FIELD_TEXT:	push	ds
	mov	dx, word ptr [bx+LFLD_WIDTH]
	mov	ax, word ptr [bx]
	push	es
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	pop	es
	mov	cx, word ptr ds:[bp+TBUF_LENGTH]
	jcxz	@@2
	mov	si, word ptr ds:[bp+TBUF_START]
	cmp	cx, dx
	jb	@@1
	mov	cx, word ptr ss:[bx+LFLD_WIDTH]
@@1:	sub	dx, cx
	rep movsb
@@2:	pop	ds
	ret
; COPY_STRING: copy the zero-ended string at SI to DI, without the zero.
COPY_STRING:	lodsb
	or	al, al
	je	@@1
	stosb
	jmp	COPY_STRING
@@1:	ret
; EXPAND_TABS: copy a source line (SI) to DI up to its CR, at most CX columns, with its tabs
; expanded to the tab size (LIST_TAB_SIZE) and its line feeds and end-of-file marks dropped.
EXPAND_TABS:	push	bx
	mov	dx, di
	mov	bx, cx
@@1:	lodsb
	cmp	al, TAB
	je	@@2
	cmp	al, LF
	je	@@1
	cmp	al, EOF_CHAR
	je	@@1
	cmp	al, CR
	je	@@4
	mov	cx, di
	sub	cx, dx
	cmp	cx, bx
	jae	@@4
	stosb
	jmp	@@1
@@2:	mov	cx, di
	sub	cx, dx
	mov	ax, word ptr ds:[LIST_TAB_SIZE]
@@3:	sub	cx, ax
	jae	@@3
	add	cx, ax
	neg	cx
	add	cx, ax
	mov	ax, di
	sub	ax, dx
	add	ax, cx
	cmp	ax, bx
	ja	@@4
	mov	al, ' '
	rep stosb
	jmp	@@1
@@4:	pop	bx
	ret
; PUT_DATE: the date for the listing's page heading.
PUT_DATE:	push	es
	push	di
	call	far ptr GET_DATE
	pop	di
	pop	es
; PUT_THREE_NUMBERS, PUT_TIME: three two-digit numbers (CH, CL, DH) with separators AL between;
; PUT_TIME puts DOS's time so.
PUT_THREE_NUMBERS:	push	cx
	mov	cl, ch
	call	PUT_TWO_DIGITS
	stosb
	pop	cx
	call	PUT_TWO_DIGITS
	stosb
	mov	cl, dh
	jmp	PUT_TWO_DIGITS
PUT_TIME:	push	es
	push	di
	call	far ptr GET_TIME
	pop	di
	pop	es
	jmp	PUT_THREE_NUMBERS
; PUT_PAGE_NUMBER: "section-page" (LIST_SECTION_NUMBER, LIST_PAGE_NUMBER; the section only when not
; 0).
PUT_PAGE_NUMBER:	mov	cx, word ptr ds:[LIST_SECTION_NUMBER]
	jcxz	@@1
	call	PUT_DECIMAL
	mov	al, '-'
	stosb
@@1:	mov	cx, word ptr ds:[LIST_PAGE_NUMBER]
	jmp	PUT_DECIMAL
; LIST_LINE_OUT: write a listing line made by the routine SI, with the page heading first when a
; page starts, and a form feed when the page is full (LIST_PAGE_LINES lines of LIST_PAGE_LENGTH).
LIST_LINE_OUT:	cmp	byte ptr ds:[LIST_LINE_UNLISTED], 0
	jne	@@2
	call	LIST_NEW_PAGE
	push	si
	call	si
	pop	si
	inc	word ptr ds:[LIST_PAGE_LINES]
	mov	ax, word ptr ds:[LIST_PAGE_LINES]
	cmp	ax, word ptr ds:[LIST_PAGE_LENGTH]
	jb	@@1
	push	si
	call	LIST_FORM_FEED
	pop	si
@@1:	test	word ptr ds:[LISTING_FLAGS], LISTF_TRUNCATE
	jne	@@2
	cmp	byte ptr ds:[LIST_LINE_CONTINUES], 0
	je	@@2
	mov	byte ptr ds:[LIST_LINE_CONTINUES], 0
	jmp	LIST_LINE_OUT
@@2:	ret
; LIST_SOURCE_LINE: write the current line's listing line (LIST_FIELDS_LINE through LIST_LINE_OUT,
; with continuation lines, unless %TRUNC, for fields that do not fit), then its error messages, each
; on its own line (LIST_ERROR_LINE; under %TRUNC only the first). Then clear the fields and
; LIST_LINE_UNLISTED for the next line.
LIST_SOURCE_LINE:	mov	ax, word ptr ds:[LIST_TEXT_FIELD]
	mov	word ptr ds:[LIST_TEXT_FIELD+2], ax
	mov	ax, word ptr ds:[LIST_ERROR_FIELD]
	mov	word ptr ds:[LIST_ERROR_FIELD+2], ax
	mov	ax, word ptr ds:[LIST_CODE_FIELD]
	call	far ptr HANDLE_ADDRESS
	mov	ax, bp
	add	ax, 6
	mov	word ptr es:[bp+TBUF_START], ax
	mov	si, offset LIST_FIELDS_LINE
	call	LIST_LINE_OUT
	mov	ax, word ptr ds:[LIST_ERROR_FIELD]
	call	far ptr HANDLE_ADDRESS
	cmp	word ptr es:[bp+TBUF_LENGTH], 0
	je	@@1
	mov	si, offset LIST_ERROR_LINE
	call	LIST_LINE_OUT
	mov	bx, LIST_ERROR_FIELD
	call	BUFFER_CLEAR
@@1:	mov	byte ptr ds:[LIST_LINE_UNLISTED], 0
	mov	bx, DEPTH_FIELD
	call	BUFFER_CLEAR
	mov	bx, LINUM_FIELD
	call	BUFFER_CLEAR
	mov	bx, PCNT_FIELD
	call	BUFFER_CLEAR
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_CLEAR
	mov	bx, LIST_TEXT_FIELD
	call	BUFFER_CLEAR
	ret
; LIST_ERROR_LINE, LIST_FIELDS_LINE: the line routines LIST_SOURCE_LINE gives LIST_LINE_OUT.
; LIST_ERROR_LINE writes a line of the error message field, made as wide as the page.
; LIST_FIELDS_LINE writes a source line's listing line: the next listing line number
; (LIST_LINE_NUMBER), then the depth, line number and location fields right-aligned, the code bytes
; and the source text.
LIST_ERROR_LINE:	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]
	mov	word ptr ds:[LIST_ERROR_FIELD+LFLD_WIDTH], ax
	mov	cx, ax
	add	cx, 3
	call	LIST_ROOM
	mov	bx, LIST_ERROR_FIELD
	call	PUT_FIELD
	jmp	LIST_WRITE_LINE
LIST_FIELDS_LINE:	mov	ax, word ptr ds:[LINUM_FIELD]
	mov	word ptr ds:[LINUM_FIELD+2], ax
	mov	bx, LINUM_FIELD
	call	BUFFER_POINTER
	inc	word ptr ds:[LIST_LINE_NUMBER]
	mov	cx, word ptr ds:[LIST_LINE_NUMBER]
	call	PUT_DECIMAL
	call	BUFFER_SET_LENGTH
	call	FIELDS_WIDTH_TEXT
	call	LIST_ROOM
	mov	bx, DEPTH_FIELD
	call	PUT_FIELD_RIGHT
	mov	bx, LINUM_FIELD
	call	PUT_FIELD_RIGHT
	mov	bx, PCNT_FIELD
	call	PUT_FIELD_RIGHT
	mov	bx, LIST_CODE_FIELD
	call	PUT_FIELD_PADDED
	mov	bx, LIST_TEXT_FIELD
	call	PUT_FIELD
	call	TRIM_BLANKS
	jmp	LIST_WRITE_LINE
; PUT_FIELD_PADDED, PUT_FIELD: the field BX's current text block into the listing line at ES:DI, at
; most the field's width, leaving DX = the columns left. A longer text is broken before a blank,
; "(", "[" or "+" or after a ",", and the line gets "+" in the field's last column; with no such
; place it is cut at the width, without the "+". Either way the rest is kept for a continuation line
; (LIST_LINE_CONTINUES). Text that fits moves the field on to its next non-empty block
; (BUFFER_NEXT_BLOCK). PUT_FIELD_PADDED then pads with blanks to the field's width plus its gap,
; unless the width is 0.
PUT_FIELD_PADDED:	call	PUT_FIELD
	cmp	word ptr [bx+LFLD_WIDTH], 0
	je	@@1
	mov	cx, dx
	add	cx, word ptr [bx+LFLD_GAP]
	mov	al, ' '
	rep stosb
@@1:	ret
PUT_FIELD:	mov	ax, word ptr [bx+LFLD_CURRENT]
	mov	dx, word ptr [bx+LFLD_WIDTH]
	and	ax, ax
	je	@@2
	push	es
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	pop	es
	and	dx, dx
	je	@@2
	mov	si, word ptr ds:[bp+TBUF_START]
	mov	cx, word ptr ds:[bp+TBUF_LENGTH]
	cmp	cx, dx
	ja	@@3
	sub	dx, cx
	rep movsb
@@1:	call	BUFFER_NEXT_BLOCK
@@2:	push	ss
	pop	ds
	ret
@@3:	mov	cx, dx
	add	si, dx
	dec	si
	mov	al, byte ptr [si]
	jmp	short @@5
@@4:	dec	si
	mov	al, byte ptr [si]
	cmp	al, ','
	je	@@10
@@5:	cmp	al, ' '
	je	@@6
	cmp	al, '('
	je	@@6
	cmp	al, '['
	je	@@6
	cmp	al, '+'
	loopne	@@4
	jcxz	@@11
@@6:	mov	cx, si
	mov	si, word ptr ds:[bp+TBUF_START]
	sub	cx, si
	je	@@11
	sub	dx, cx
	mov	ax, cx
	rep movsb
	mov	cx, word ptr ds:[bp+TBUF_LENGTH]
	sub	cx, ax
@@7:	cmp	byte ptr [si], ' '
	jne	@@8
	inc	si
	loop	@@7
@@8:	sub	si, word ptr ds:[bp+TBUF_START]
	add	word ptr ds:[bp+TBUF_START], si
	sub	word ptr ds:[bp+TBUF_LENGTH], si
	je	@@1
	mov	cx, dx
	jcxz	@@9
	dec	cx
	mov	al, ' '
	rep stosb
	mov	al, '+'
	stosb
	xor	dx, dx
@@9:	push	ss
	pop	ds
	mov	byte ptr ds:[LIST_LINE_CONTINUES], 1
	ret
@@10:	inc	si
	jmp	@@6
@@11:	mov	cx, dx
	rep movsb
	xor	dx, dx
	jmp	@@8
; PUT_FIELD_RIGHT: the text buffer of the field BX into the listing line (ES:DI), right-aligned
; (blanks first); a text longer than the field keeps its end, its first character shown replaced by
; "*"; then the field's gap (LFLD_GAP) of blanks. A field with no buffer gives only blanks (width
; and gap); a field of width 0 gives nothing, not even its gap. For the depth, line number and
; location fields.
PUT_FIELD_RIGHT:	call	PUT_FIELD_TEXT_RIGHT
	cmp	word ptr [bx+LFLD_WIDTH], 0
	je	@@1
	mov	cx, dx
	add	cx, word ptr [bx+LFLD_GAP]
	mov	al, ' '
	rep stosb
@@1:	ret
; PUT_FIELD_TEXT_RIGHT: PUT_FIELD_RIGHT's part before the gap: the text right-aligned, the field's
; next text block made current (BUFFER_NEXT_BLOCK); DX = the columns not written yet (all of them
; when the field has no buffer).
PUT_FIELD_TEXT_RIGHT:	mov	ax, word ptr [bx+LFLD_CURRENT]
	mov	dx, word ptr [bx+LFLD_WIDTH]
	and	ax, ax
	je	@@2
	push	es
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	pop	es
	and	dx, dx
	je	@@2
	mov	si, word ptr ds:[bp+TBUF_START]
	mov	cx, word ptr ds:[bp+TBUF_LENGTH]
	cmp	cx, dx
	ja	@@3
	sub	dx, cx
	xchg	dx, cx
	mov	al, ' '
	rep stosb
	mov	cx, dx
	rep movsb
@@1:	xor	dx, dx
	call	BUFFER_NEXT_BLOCK
@@2:	push	ss
	pop	ds
	ret
@@3:	sub	cx, dx
	add	si, cx
	mov	byte ptr [si], '*'
	mov	cx, dx
	rep movsb
	jmp	@@1
; BUFFER_NEXT_BLOCK: after the text block DS of the field BX was listed, make the field's next
; non-empty block current (LFLD_CURRENT, 0 when there is none). When there is one, set
; LIST_LINE_CONTINUES so it is listed on a continuation line.
BUFFER_NEXT_BLOCK:	mov	ax, word ptr ds:[bp+TBUF_NEXT]
	and	ax, ax
	je	@@1
	push	es
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	pop	es
	cmp	word ptr ds:[bp+TBUF_LENGTH], 0
	je	BUFFER_NEXT_BLOCK
	mov	byte ptr ss:[LIST_LINE_CONTINUES], 1
@@1:	mov	word ptr ss:[bx+LFLD_CURRENT], ax
	ret
; TRIM_BLANKS: back DI over the trailing blanks of the text before it.
TRIM_BLANKS:	mov	cx, di
	jcxz	@@1
	dec	di
	std
	mov	al, ' '
	repe scasb
	cld
	inc	di
	inc	di
@@1:	ret
; FIELDS_WIDTH_ALL: CX = the width of all of a listing line's fields, the cross-reference column
; included.
FIELDS_WIDTH_ALL:	call	FIELDS_WIDTH_TEXT
	add	cx, word ptr ds:[XREF_FIELD_WIDTH]
	ret
; FIELDS_WIDTH_TEXT: CX = the width of a listing line's fields with the text field, and 3 more.
FIELDS_WIDTH_TEXT:	call	FIELDS_WIDTH
	add	cx, word ptr ds:[LIST_TEXT_FIELD+LFLD_WIDTH]
	add	cx, 3
	ret
; FIELDS_WIDTH, FIELDS_WIDTH_TEXT, FIELDS_WIDTH_ALL: CX = the width of a listing line's fields:
; FIELDS_WIDTH the depth, line number, location and code fields with all the gaps (the text field's
; included) but not the text field's width; FIELDS_WIDTH_TEXT that plus the text field and 3;
; FIELDS_WIDTH_ALL that plus the cross-reference column.
FIELDS_WIDTH:	mov	cx, word ptr ds:[DEPTH_FIELD_WIDTH]
	add	cx, word ptr ds:[LINUM_FIELD+LFLD_WIDTH]
	add	cx, word ptr ds:[PCNT_FIELD_WIDTH]
	add	cx, word ptr ds:[LIST_CODE_FIELD+LFLD_WIDTH]
	add	cx, word ptr ds:[DEPTH_FIELD_GAP]
	add	cx, word ptr ds:[LINUM_FIELD+4]
	add	cx, word ptr ds:[PCNT_FIELD_GAP]
	add	cx, word ptr ds:[LIST_CODE_FIELD+4]
	add	cx, word ptr ds:[LIST_TEXT_FIELD+4]
	ret
; LIST_LAYOUT: the title and subtitle fields get the page width (79 below 60 columns), the text
; field what the other fields and the gaps (FIELDS_WIDTH, the text field's gap included) leave of
; it, 23 at least (an unsigned compare: a negative remainder wraps and is kept).
LIST_LAYOUT:	call	FIELDS_WIDTH
	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]
	cmp	ax, 3Ch
	jae	@@1
	mov	ax, 4Fh
@@1:	mov	word ptr ds:[TITLE_FIELD_WIDTH], ax
	mov	word ptr ds:[SUBTITLE_FIELD_WIDTH], ax
	sub	ax, cx
	cmp	ax, 17h
	ja	@@2
	mov	ax, 17h
@@2:	mov	word ptr ds:[LIST_TEXT_FIELD+LFLD_WIDTH], ax
	ret
; LIST_TABLE_FIELDS: the symbol table's column layout (LAYOUT_SYMTAB_XREF with cross-references,
; else LAYOUT_SYMTAB_PLAIN).
LIST_TABLE_FIELDS:	test	word ptr ds:[LISTING_FLAGS], LISTF_CREF_COLUMN
	je	@@1
	mov	si, LAYOUT_SYMTAB_XREF
	jmp	short @@2
@@1:	mov	si, LAYOUT_SYMTAB_PLAIN
@@2:	xor	di, di
@@3:	cmp	word ptr [si+SCOL_SHARE], -1
	je	@@6
	mov	bx, 64h
	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]
	mul	bx
	div	word ptr [si+SCOL_SHARE]
	xor	bx, bx
	mov	bl, byte ptr [si+SCOL_MAX]
	cmp	ax, bx
	ja	@@4
	mov	bl, byte ptr [si+SCOL_MIN]
	cmp	ax, bx
	ja	@@5
@@4:	mov	ax, bx
@@5:	mov	bx, word ptr [si]
	mov	word ptr [bx+LFLD_WIDTH], ax
	add	di, ax
	add	si, 6
	jmp	@@3
@@6:	mov	cl, byte ptr [si+SCOL_MAX]
	xor	ch, ch
	add	di, cx
	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]
	sub	ax, di
	jb	@@7
	mov	cl, byte ptr [si+SCOL_MIN]
	cmp	ax, cx
	ja	@@8
@@7:	mov	ax, cx
@@8:	mov	bx, word ptr [si]
	mov	word ptr [bx+LFLD_WIDTH], ax
	ret
; BUFFER_POINTER, BUFFER_ADVANCE: ES:DI = the write position of the text buffer BX; after writing,
; move it on to DI.
BUFFER_POINTER:	mov	ax, word ptr [bx+LFLD_CURRENT]
	call	far ptr HANDLE_ADDRESS
	mov	di, word ptr es:[bp+TBUF_START]
	ret
; BUFFER_SET_LENGTH: the text buffer ES:BP now ends at DI.
BUFFER_SET_LENGTH:	sub	di, word ptr es:[bp+TBUF_START]
	mov	word ptr es:[bp+TBUF_LENGTH], di
	ret
BUFFER_ADVANCE:	sub	di, word ptr es:[bp+TBUF_START]
	add	word ptr es:[bp+TBUF_LENGTH], di
	add	word ptr es:[bp+TBUF_START], di
	ret
; BUFFER_CLEAR: empty the chain of text buffers BX.
BUFFER_CLEAR:	mov	ax, word ptr [bx]
	mov	word ptr [bx+LFLD_CURRENT], ax
@@1:	call	far ptr HANDLE_ADDRESS
	mov	word ptr es:[bp+TBUF_LENGTH], 0
	mov	ax, bp
	add	ax, 6
	mov	word ptr es:[bp+TBUF_START], ax
	mov	ax, word ptr es:[bp+TBUF_NEXT]
	and	ax, ax
	jne	@@1
	ret
; LIST_WRITE_LINE: end the listing line built at LIST_LINE_START (trailing blanks off, tabs for
; blanks when they line up) and keep it in the output buffer.
LIST_WRITE_LINE:	push	si
	mov	si, word ptr ds:[LIST_LINE_START]
	push	es
	pop	ds
	mov	cx, di
	mov	di, si
	sub	cx, si
	xor	dx, dx
	xor	bx, bx
	jcxz	@@4
@@1:	test	bl, 7
	jne	@@2
	and	dx, dx
	je	@@2
	mov	al, TAB
	stosb
	xor	dx, dx
@@2:	inc	bx
	lodsb
	cmp	al, ' '
	je	@@3
	push	cx
	push	ax
	mov	cx, dx
	mov	al, ' '
	rep stosb
	pop	ax
	pop	cx
	xor	dx, dx
	stosb
	loop	@@1
	jmp	short @@4
@@3:	inc	dx
	loop	@@1
@@4:	pop	si
	push	ss
	pop	ds
	mov	ax, 0A0Dh
	stosw
; LIST_SET_OUT_POS: LIST_OUT_POS := DI, the new end of the text in the listing's output buffer (the
; end of LIST_WRITE_LINE; also after LIST_FORM_FEED's form feed).
LIST_SET_OUT_POS:	mov	word ptr ds:[LIST_OUT_POS], di
	ret
; LIST_ROOM, LIST_ROOM_FLUSH, LIST_FLUSH: ES:DI = where the next CX bytes go in the listing's output
; buffer (LIST_OUT_POS). When they do not fit, the buffered text is written to the file first, in
; whole 4 KB pieces when there is that much. LIST_ROOM counts 2 more for the CR LF and marks DI as
; the start of a new line (LIST_LINE_START). LIST_FLUSH writes the whole buffer. Fatal 7 on a write
; error.
LIST_ROOM:	add	cx, 2
	call	LIST_ROOM_FLUSH
	mov	word ptr ds:[LIST_LINE_START], di
	ret
LIST_ROOM_FLUSH:	les	di, dword ptr ds:[LIST_OUT_POS]
	add	cx, di
	cmp	cx, word ptr ds:[LIST_BUFFER_BYTES]
	ja	@@1
	ret
@@1:	mov	ax, word ptr ds:[LIST_OUT_POS]
	and	ax, 0F000h
	je	LIST_FLUSH
	mov	cx, ax
	mov	ax, word ptr ds:[LIST_OUT_POS+2]
	xor	dx, dx
	mov	bx, word ptr ds:[LIST_FILE_HANDLE]
	push	cx
	call	far ptr DOS_WRITE
	pop	si
	jb	@@2
	xor	di, di
	mov	cx, word ptr ds:[LIST_OUT_POS]
	sub	cx, si
	mov	ds, word ptr ds:[LIST_OUT_POS+2]
	push	ds
	pop	es
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	push	ss
	pop	ds
	mov	word ptr ds:[LIST_OUT_POS], di
	ret
@@2:	jmp	FATAL_LIST_WRITE
LIST_FLUSH:	mov	cx, word ptr ds:[LIST_OUT_POS]
	mov	ax, word ptr ds:[LIST_OUT_POS+2]
	xor	dx, dx
	mov	bx, word ptr ds:[LIST_FILE_HANDLE]
	call	far ptr DOS_WRITE
	jb	@@1
	mov	es, word ptr ds:[LIST_OUT_POS+2]
	xor	di, di
	mov	word ptr ds:[LIST_OUT_POS], di
	ret
@@1:	jmp	FATAL_LIST_WRITE
; PUT_DECIMAL, PUT_DIGIT, PUT_TWO_DIGITS: CX in decimal at ES:DI, without leading zeros (or the two
; digits of a number to 99).
PUT_DECIMAL:	push	ax
	push	si
	mov	ah, '0'
	mov	si, 2710h
	call	PUT_DIGIT
	mov	si, 3E8h
	call	PUT_DIGIT
	mov	si, 64h
	call	PUT_DIGIT
	mov	si, 0Ah
	call	PUT_DIGIT
	mov	si, 1
	mov	ah, 0FFh
	call	PUT_DIGIT
	pop	si
	pop	ax
	ret
PUT_DIGIT:	mov	al, '0'-1
@@1:	inc	al
	sub	cx, si
	jae	@@1
	add	cx, si
	cmp	al, ah
	je	@@2
	mov	ah, 0FFh
	stosb
@@2:	ret
PUT_TWO_DIGITS:	push	ax
	push	si
	mov	ah, '0'
	cmp	cl, 63h
	ja	@@1
	mov	ch, 0
	mov	ah, 0FFh
	mov	si, 0Ah
	call	PUT_DIGIT
	mov	si, 1
	call	PUT_DIGIT
@@1:	pop	si
	pop	ax
	ret
; PUT_HEX_NZ: the CX bytes at SI in hex, most significant first, the leading zero bytes left out.
PUT_HEX_NZ:	add	si, cx
	dec	si
	std
@@1:	lodsb
	or	al, al
	loope	@@1
	inc	cx
	inc	si
	jmp	short PUT_HEX_BYTE
; PUT_HEX, PUT_HEX_NZ: the CX bytes at SI in hex, most significant first (PUT_HEX_NZ: without
; leading zero bytes).
PUT_HEX:	add	si, cx
	dec	si
; PUT_HEX_BACKWARD, PUT_HEX_BYTE: CX bytes as hex digits at ES:DI, from the byte at SI downward (the
; bytes of a number, most significant first). PUT_HEX_BACKWARD sets the direction flag, and
; PUT_HEX_BYTE is entered with it set already (PUT_HEX_NZ). The direction flag is clear on return.
PUT_HEX_BACKWARD:	std
PUT_HEX_BYTE:	lodsb
	cld
	push	ax
	shr	al, 1
	shr	al, 1
	shr	al, 1
	shr	al, 1
	call	PUT_LOW_HEX_DIGIT
	pop	ax
	call	PUT_LOW_HEX_DIGIT
	loop	PUT_HEX_BACKWARD
	ret
; PUT_LOW_HEX_DIGIT: the low 4 bits of AL as a hex digit at ES:DI.
PUT_LOW_HEX_DIGIT:	and	al, 0Fh
	cmp	al, 0Ah
	jae	@@1
	add	al, '0'
	stosb
	ret
@@1:	add	al, 'A'-10
	stosb
	ret
SEG2	ends
	end
