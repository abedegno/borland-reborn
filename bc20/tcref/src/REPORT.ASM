; REPORT.ASM: writing the REF file: pages, headings, the global and module reports, numbers,
; the date and time.


	public	FAR_CREF_INIT, FAR_QUEUE_XRF_FILE, FAR_CREF, FAR_CREF_FINISH, NO_REF_FILE, BEGIN_REPORT, CLOSE_REF_FILE, END_REPORT, GLOBAL_REPORT_HEADING, NEW_PAGE, MODULE_REPORT_HEADING, NEW_PAGE_2, PUT_SYMBOL_NAME, PUT_DEFINITION, PUT_REFERENCES, END_SYMBOL, XRF_LIST_INIT, CLOSE_XRF_FILE, RECLAIM_NONE, FOR_EACH_XRF_FILE, ADD_XRF_FILE, OPEN_XRF_FILE, READ_XRF_RECORD
	extrn	HEAP_FREE_SPACE:far
	extrn	HEAP_ALLOC:far
	extrn	HEAP_ALLOC_UPTO:far
	extrn	CREF_INIT:near
	extrn	CREF_FINISH:near
	extrn	QUEUE_XRF_FILE:near
	extrn	cref:near
	extrn	dostime:far
	extrn	dosdate:far
	extrn	dosopen:far
	extrn	doscreate:far
	extrn	dosclose:far
	extrn	dosread:far
	extrn	doswrite:far
	locals
DATA	segment word public 'DATA'
	extrn	s_Cref_defined_at:byte
	extrn	s_Global_Symbol_Name:byte
	extrn	s_Module:byte
	extrn	s_Symbol_Name:byte
	extrn	OPTIONS:byte
	extrn	SAVED_SP:byte
	extrn	REPORT_OPTIONS:byte
	extrn	PAGE_LENGTH:byte
	extrn	PAGE_WIDTH:byte
	extrn	ERROR_CODE:byte
	extrn	REF_BUFFER_POINTER:byte
	extrn	REF_BUFFER_SEGMENT:byte
	extrn	REF_BUFFER_END:byte
	extrn	REF_BUFFER_SIZE:byte
	extrn	REF_HANDLE:byte
	extrn	PAGE_NUMBER:byte
	extrn	PAGE_SECTION:byte
	extrn	LINE_NUMBER:byte
	extrn	REF_WRITTEN:byte
	extrn	REF_WRITE_OFFSET:byte
	extrn	LINES_PER_PAGE:byte
	extrn	COLUMNS:byte
	extrn	PAGE_PENDING:byte
	extrn	LINE_WRAPPED:byte
	extrn	DEFINED_MARK:byte
	extrn	REPORT_TITLE:byte
	extrn	TAB_WIDTH:byte
	extrn	XRF_FIRST:byte
	extrn	XRF_LAST:byte
	extrn	XRF_HANDLE:byte
	extrn	XRF_NAME_SEGMENT:byte
	extrn	XRF_RECORD_TYPE:byte
	extrn	XRF_RECORD_LENGTH:byte
DATA	ends

CODE	segment word public 'CODE'
	assume	cs:CODE,ds:DATA
FAR_CREF_INIT:	mov	word ptr SAVED_SP, sp
	mov	ax, word ptr OPTIONS
	mov	word ptr REPORT_OPTIONS, ax
	call	CREF_INIT
	clc
	retf
FAR_QUEUE_XRF_FILE:	mov	word ptr SAVED_SP, sp
	call	QUEUE_XRF_FILE
	clc
	retf
FAR_CREF:	mov	word ptr SAVED_SP, sp
	call	cref
	clc
	retf
FAR_CREF_FINISH:	mov	word ptr SAVED_SP, sp
	call	CREF_FINISH
	clc
	retf
NO_REF_FILE:	mov	word ptr REF_HANDLE, 0
	retf
BEGIN_REPORT:	mov	word ptr REPORT_TITLE, bx
	xor	ax, ax
	mov	cx, 1Ch
	push	ds
	pop	es
	mov	di, 698h
	rep stosb
	mov	ax, word ptr PAGE_LENGTH
	mov	word ptr LINES_PER_PAGE, ax
	mov	ax, word ptr PAGE_WIDTH
	mov	word ptr COLUMNS, ax
	mov	byte ptr PAGE_PENDING, 1
	mov	word ptr TAB_WIDTH, 8
	nosmart
	call	far ptr HEAP_FREE_SPACE
	smart
	cmp	ax, 472h
	jae	@@1
	cmp	ax, 0F2h
	jae	@@2
	mov	ax, 0F2h
	jmp	short @@2
@@1:	mov	ax, 472h
@@2:	mov	cx, ax
	nosmart
	call	far ptr HEAP_ALLOC
	smart
	mov	word ptr REF_BUFFER_SEGMENT, ax
	mov	es, ax
	xor	ax, ax
	xor	di, di
	mov	word ptr REF_BUFFER_SIZE, cx
	shl	cx, 1
	shl	cx, 1
	shl	cx, 1
	push	cx
	shl	cx, 1
	mov	word ptr REF_BUFFER_END, cx
	pop	cx
	rep stosw
	call	far ptr doscreate
	jae	@@3
	jmp	short REF_WRITE_FAILED
@@3:	mov	word ptr REF_HANDLE, bx
	mov	word ptr REF_BUFFER_POINTER, 720h
	mov	si, 30Ah
	call	INIT_COLUMNS
	call	SET_COLUMN_WIDTHS
	mov	di, 110h
	mov	si, word ptr REPORT_TITLE
	call	PUT_STRING
	mov	cx, 8
	mov	al, 20h
	rep stosb
	call	PUT_DATE
	mov	al, 20h
	stosb
	call	PUT_TIME
	sub	di, 110h
	mov	word ptr es:[108h], di
	retf
CLOSE_REF_FILE:	mov	bx, word ptr REF_HANDLE
	and	bx, bx
	jne	@@1
	retf
@@1:	call	far ptr dosclose
	mov	word ptr REF_HANDLE, 0
	jb	REF_WRITE_FAILED
	retf
REF_WRITE_FAILED:	mov	byte ptr ERROR_CODE, 2
	stc
	mov	sp, word ptr SAVED_SP
	retf
END_REPORT:	call	FLUSH_REF_BUFFER
	push	cs
	call	CLOSE_REF_FILE
	retf
GLOBAL_REPORT_HEADING:	call	GLOBAL_HEADING
	call	PRINT_HEADING_LINE
	retf
NEW_PAGE:	call	PAGE_BREAK
	retf
MODULE_REPORT_HEADING:	call	MODULE_HEADING
	call	PRINT_HEADING_LINE
	retf
NEW_PAGE_2:	call	PAGE_BREAK
	retf
PUT_SYMBOL_NAME:	mov	si, dx
	mov	bx, 0
	call	COLUMN_START
	call	PUT_STRING
	call	COLUMN_END
	retf
PUT_DEFINITION:	push	ax
	call	FLUSH_PENDING_LINE
	mov	si, dx
	mov	bx, 318h
	call	COLUMN_START
	pop	ax
	or	al, al
	mov	ax, 2020h
	je	@@1
	mov	ax, 2023h
@@1:	stosw
	call	PUT_STRING
	mov	al, 3Ah
	stosb
	call	COLUMN_APPEND
	retf
PUT_REFERENCES:	mov	byte ptr DEFINED_MARK, al
@@3:	mov	bx, 318h
	call	COLUMN_START
	cmp	di, 716h
	ja	@@2
	mov	ax, 2020h
	stosw
	cmp	byte ptr DEFINED_MARK, 0
	je	@@1
	mov	al, 23h
	stosb
@@1:	mov	cx, dx
	call	PUT_NUMBER
	call	COLUMN_APPEND
	retf
@@2:	push	dx
	call	FLUSH_LINE
	pop	dx
	jmp	short @@3
END_SYMBOL:	call	FLUSH_LINE
	retf
	inc	word ptr PAGE_SECTION
	mov	word ptr PAGE_NUMBER, 0
	cmp	byte ptr PAGE_PENDING, 1
	je	@@1
	call	PAGE_BREAK
@@1:	retf
START_PAGE_IF_NEEDED:	cmp	byte ptr PAGE_PENDING, 0
	je	@@1
	push	si
	mov	byte ptr PAGE_PENDING, 0
	mov	word ptr LINE_NUMBER, 0
	inc	word ptr PAGE_NUMBER
	call	HEADER_WIDTH
	call	REF_BUFFER_ROOM
	mov	bx, 108h
	call	PUT_COLUMN
	mov	si, 328h
	call	PUT_STRING
	call	PUT_PAGE_NUMBER
	call	PUT_NEWLINE
	mov	bx, 210h
	call	PUT_COLUMN_LEFT
	call	PUT_NEWLINE
	add	word ptr LINE_NUMBER, 3
	mov	word ptr REF_BUFFER_POINTER, di
	pop	si
@@1:	ret
PAGE_BREAK:	mov	cx, 2
	call	REF_BUFFER_ROOM
	mov	al, 12
	stosb
	mov	word ptr REF_BUFFER_POINTER, di
	mov	byte ptr PAGE_PENDING, 1
	ret
GLOBAL_HEADING:	mov	bx, 0
	mov	si, offset s_Global_Symbol_Name
	call	PUT_COLUMN_TEXT
DEFINED_AT_HEADING:	mov	bx, 318h
	mov	si, offset s_Cref_defined_at
	call	PUT_COLUMN_TEXT
	ret
MODULE_HEADING:	push	dx
	mov	bx, 0
	call	COLUMN_START
	mov	si, offset s_Module
	call	PUT_STRING
	pop	si
	call	PUT_STRING
	mov	si, offset s_Symbol_Name
	call	PUT_STRING
	call	COLUMN_END
	jmp	short DEFINED_AT_HEADING
FLUSH_PENDING_LINE:	push	dx
	mov	es, word ptr REF_BUFFER_SEGMENT
	cmp	word ptr es:[318h], 0
	je	@@1
	call	FLUSH_LINE
@@1:	pop	dx
	ret
FLUSH_LINE:	mov	es, word ptr REF_BUFFER_SEGMENT
	mov	word ptr es:[31Ah], 320h
	mov	si, 235h
	call	PUT_WRAPPED_LINE
	jmp	RESET_COLUMNS
	call	LINE_WIDTH
	call	REF_BUFFER_ROOM
	mov	bx, 0
	call	PUT_COLUMN
	mov	bx, 318h
	call	PUT_COLUMN_LEFT
	call	PUT_NEWLINE
	mov	word ptr REF_BUFFER_POINTER, di
	ret
PRINT_HEADING_LINE:	mov	es, word ptr REF_BUFFER_SEGMENT
	cmp	byte ptr PAGE_PENDING, 1
	je	@@1
	mov	ax, word ptr LINE_NUMBER
	add	ax, 6
	cmp	ax, word ptr LINES_PER_PAGE
	jbe	@@1
	call	PAGE_BREAK
@@1:	call	START_PAGE_IF_NEEDED
	call	LINE_WIDTH
	call	REF_BUFFER_ROOM
	call	PUT_NEWLINE
	mov	bx, 0
	call	PUT_COLUMN
	mov	bx, 318h
	call	PUT_COLUMN
	call	TRIM_TRAILING_SPACES
	call	PUT_NEWLINE
	call	PUT_NEWLINE
	mov	word ptr REF_BUFFER_POINTER, di
	add	word ptr LINE_NUMBER, 3
	jmp	RESET_COLUMNS
PUT_WRAPPED_LINE:	call	START_PAGE_IF_NEEDED
	push	si
	call	si
	pop	si
	inc	word ptr LINE_NUMBER
	mov	ax, word ptr LINE_NUMBER
	cmp	ax, word ptr LINES_PER_PAGE
	jb	@@1
	push	si
	call	PAGE_BREAK
	pop	si
@@1:	cmp	byte ptr LINE_WRAPPED, 0
	je	@@2
	mov	byte ptr LINE_WRAPPED, 0
	jmp	short PUT_WRAPPED_LINE
@@2:	ret
PUT_STRING:	mov	dx, di
@@1:	lodsb
	or	al, al
	je	@@2
	stosb
	jmp	short @@1
@@2:	mov	cx, di
	sub	cx, dx
	ret
	mov	dx, di
@@5:	lodsb
	cmp	al, 9
	je	@@3
	cmp	al, 10
	je	@@5
	cmp	al, 1Ah
	je	@@5
	cmp	al, 13
	je	@@6
	stosb
	jmp	short @@5
@@3:	mov	cx, di
	sub	cx, dx
	mov	ax, word ptr TAB_WIDTH
@@4:	sub	cx, ax
	jae	@@4
	add	cx, ax
	neg	cx
	add	cx, ax
	mov	al, 20h
	rep stosb
	jmp	short @@5
@@6:	mov	cx, di
	sub	cx, dx
	ret
PUT_NEWLINE:	mov	ax, 0A0Dh
	stosw
	ret
PUT_DATE:	push	es
	push	di
	call	far ptr dosdate
	pop	di
	pop	es
PUT_DATE_PARTS:	push	cx
	mov	cl, ch
	call	PUT_TWO_DIGITS
	stosb
	pop	cx
	call	PUT_TWO_DIGITS
	stosb
	mov	cl, dh
	call	PUT_TWO_DIGITS
	ret
PUT_TIME:	push	es
	push	di
	call	far ptr dostime
	pop	di
	pop	es
	jmp	short PUT_DATE_PARTS
PUT_PAGE_NUMBER:	mov	cx, word ptr PAGE_SECTION
	jcxz	@@1
	call	PUT_NUMBER
	mov	al, 2Dh
	stosb
@@1:	mov	cx, word ptr PAGE_NUMBER
	call	PUT_NUMBER
	ret
PUT_COLUMN_LEFT:	mov	bp, 0
	jmp	short PUT_COLUMN_BODY
PUT_COLUMN:	mov	bp, 1
PUT_COLUMN_BODY:	mov	ax, es
	mov	ds, ax
	mov	si, word ptr [bx+2]
	mov	cx, word ptr [bx]
	mov	dx, word ptr [bx+4]
	or	dx, dx
	je	PUT_COLUMN_DONE
	cmp	cx, dx
	ja	PUT_COLUMN_BREAK
	mov	ax, cx
	rep movsb
	cmp	bx, 318h
	je	@@1
	cmp	bx, 108h
	jae	@@2
@@1:	mov	word ptr [bx], cx
@@2:	cmp	bp, 0
	je	PUT_COLUMN_DONE
	mov	cx, word ptr [bx+4]
	sub	cx, ax
	add	cx, word ptr [bx+6]
PUT_COLUMN_PAD:	mov	al, 20h
	rep stosb
PUT_COLUMN_DONE:	mov	ax, ss
	mov	ds, ax
	ret
PUT_COLUMN_BREAK:	mov	cx, dx
	add	si, dx
	inc	cx
	jmp	short PUT_COLUMN_SCAN
PUT_COLUMN_BACK:	dec	si
	cmp	byte ptr [si], 2Ch
	je	PUT_COLUMN_AFTER_COMMA
PUT_COLUMN_SCAN:	cmp	byte ptr [si], 20h
	je	PUT_COLUMN_SPLIT
	cmp	byte ptr [si], 28h
	je	PUT_COLUMN_SPLIT
	cmp	byte ptr [si], 5Bh
	je	PUT_COLUMN_SPLIT
	cmp	byte ptr [si], 2Bh
	loopne	PUT_COLUMN_BACK
	jcxz	PUT_COLUMN_WHOLE
PUT_COLUMN_SPLIT:	mov	cx, si
	mov	si, word ptr [bx+2]
	sub	cx, si
	sub	dx, cx
	mov	ax, cx
	rep movsb
	mov	cx, word ptr [bx]
	sub	cx, ax
@@1:	cmp	byte ptr [si], 20h
	jne	@@2
	inc	si
	loop	@@1
@@2:	mov	cx, dx
	mov	al, 20h
	rep stosb
PUT_COLUMN_CONTINUE:	sub	si, word ptr [bx+2]
	add	word ptr [bx+2], si
	sub	word ptr [bx], si
	mov	cx, word ptr [bx+6]
	je	PUT_COLUMN_PAD
	jcxz	@@1
	mov	al, 2Bh
	stosb
	dec	cx
	mov	al, 20h
	rep stosb
@@1:	mov	ax, 4
	sub	word ptr [bx+2], ax
	add	word ptr [bx], ax
	mov	si, word ptr [bx+2]
	mov	ax, 2020h
	mov	word ptr [si], ax
	mov	word ptr [si+2], ax
	stc
	mov	ax, ss
	mov	ds, ax
	mov	byte ptr LINE_WRAPPED, 1
	ret
PUT_COLUMN_AFTER_COMMA:	inc	si
	jmp	short PUT_COLUMN_SPLIT
PUT_COLUMN_WHOLE:	mov	cx, dx
	rep movsb
	jmp	short PUT_COLUMN_CONTINUE
	mov	ax, es
	mov	ds, ax
	mov	si, word ptr [bx+2]
	mov	cx, word ptr [bx]
	mov	dx, word ptr [bx+4]
	or	dx, dx
	je	PUT_FIELD_DONE
	cmp	cx, dx
	ja	PUT_FIELD_TRUNCATE
	sub	dx, cx
	xchg	dx, cx
	mov	al, 20h
	rep stosb
	mov	cx, dx
	rep movsb
	clc
PUT_FIELD_PAD:	mov	al, 20h
	mov	cx, word ptr [bx+6]
	rep stosb
PUT_FIELD_DONE:	mov	word ptr [bx], 0
	mov	ax, ss
	mov	ds, ax
	ret
PUT_FIELD_TRUNCATE:	sub	cx, dx
	add	si, cx
	mov	cx, dx
	rep movsb
	stc
	jmp	short PUT_FIELD_PAD
TRIM_TRAILING_SPACES:	mov	cx, di
	jcxz	@@1
	dec	di
	std
	mov	al, 20h
	repe scasb
	cld
	inc	di
	inc	di
@@1:	ret
INIT_COLUMNS:	mov	es, word ptr REF_BUFFER_SEGMENT
@@1:	xor	ax, ax
	mov	bx, word ptr [si]
	cmp	bx, -1
	je	@@2
	mov	word ptr es:[bx], ax
	mov	cx, bx
	add	cx, 8
	mov	word ptr es:[bx+2], cx
	mov	al, byte ptr [si+2]
	mov	word ptr es:[bx+4], ax
	mov	al, byte ptr [si+3]
	mov	word ptr es:[bx+6], ax
	add	si, 4
	jmp	short @@1
@@2:	ret
LINE_WIDTH:	call	NAME_COLUMN_WIDTH
	add	cx, word ptr es:[31Ch]
	add	cx, 4
	ret
NAME_COLUMN_WIDTH:	mov	es, word ptr REF_BUFFER_SEGMENT
	add	cx, word ptr es:[4]
	add	cx, 2
	ret
HEADER_WIDTH:	mov	es, word ptr REF_BUFFER_SEGMENT
	mov	cx, word ptr es:[10Ch]
	add	cx, word ptr es:[210h]
	add	cx, 20h
	ret
SET_COLUMN_WIDTHS:	mov	si, 31Ch
	mov	es, word ptr REF_BUFFER_SEGMENT
	xor	di, di
@@3:	cmp	word ptr [si+2], -1
	je	@@4
	mov	bx, 64h
	mov	ax, word ptr COLUMNS
	mul	bx
	div	word ptr [si+2]
	xor	bx, bx
	mov	bl, byte ptr [si+4]
	cmp	ax, bx
	ja	@@1
	mov	bl, byte ptr [si+5]
	cmp	ax, bx
	ja	@@2
@@1:	mov	ax, bx
@@2:	mov	bx, word ptr [si]
	mov	word ptr es:[bx+4], ax
	add	di, ax
	add	si, 6
	jmp	short @@3
@@4:	mov	cl, byte ptr [si+4]
	xor	ch, ch
	add	di, cx
	mov	ax, word ptr COLUMNS
	sub	ax, di
	jb	@@5
	mov	cl, byte ptr [si+5]
	cmp	ax, cx
	ja	@@6
@@5:	mov	ax, cx
@@6:	mov	bx, word ptr [si]
	mov	word ptr es:[bx+4], ax
	ret
COLUMN_START:	mov	es, word ptr REF_BUFFER_SEGMENT
	mov	di, word ptr es:[bx+2]
	ret
COLUMN_END:	sub	di, word ptr es:[bx+2]
	mov	word ptr es:[bx], di
	ret
COLUMN_APPEND:	sub	di, word ptr es:[bx+2]
	add	word ptr es:[bx], di
	add	word ptr es:[bx+2], di
	ret
RESET_COLUMNS:	mov	es, word ptr REF_BUFFER_SEGMENT
	xor	ax, ax
	mov	byte ptr LINE_WRAPPED, al
	mov	word ptr es:[0], ax
	mov	word ptr es:[2], 8
	mov	word ptr es:[318h], ax
	mov	word ptr es:[31Ah], 320h
	ret
FLUSH_REF_BUFFER:	mov	cx, word ptr REF_BUFFER_END
	sub	cx, 720h
REF_BUFFER_ROOM:	les	di, dword ptr REF_BUFFER_POINTER
	add	cx, di
	cmp	cx, word ptr REF_BUFFER_END
	jbe	@@2
	mov	cx, word ptr REF_BUFFER_POINTER
	sub	cx, 720h
	mov	ax, word ptr REF_BUFFER_SEGMENT
	mov	dx, 720h
	mov	bx, word ptr REF_HANDLE
	call	far ptr doswrite
	jae	@@1
	jmp	REF_WRITE_FAILED
@@1:	mov	es, word ptr REF_BUFFER_SEGMENT
	mov	di, 720h
	mov	word ptr REF_BUFFER_POINTER, di
@@2:	ret
	call	COLUMN_START
	cmp	cl, 0FFh
	jne	@@3
	not	ax
	not	dx
	add	ax, 1
	adc	dx, 0
	push	ax
	mov	al, 2Dh
	stosb
	pop	ax
@@3:	mov	word ptr REF_WRITTEN, ax
	mov	cx, 2
	or	dx, dx
	je	@@4
	mov	word ptr REF_WRITE_OFFSET, dx
	add	cx, cx
@@4:	mov	si, 6A8h
	call	PUT_HEX_BYTES
	call	COLUMN_APPEND
	ret
PUT_NUMBER:	push	ax
	push	si
	mov	ah, 30h
	mov	si, 2710h
	call	PUT_DIGIT
	mov	si, 3E8h
	call	PUT_DIGIT
	mov	si, 64h
	call	PUT_DIGIT
	mov	si, 10
	call	PUT_DIGIT
	mov	si, 1
	mov	ah, 0FFh
	call	PUT_DIGIT
	pop	si
	pop	ax
	ret
PUT_DIGIT:	mov	al, 2Fh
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
	mov	ah, 30h
	cmp	cl, 63h
	ja	@@1
	mov	ch, 0
	mov	ah, 0FFh
	mov	si, 10
	call	PUT_DIGIT
	mov	si, 1
	call	PUT_DIGIT
@@1:	pop	si
	pop	ax
	ret
	add	si, cx
	dec	si
	std
@@2:	lodsb
	or	al, al
	loope	@@2
	inc	cx
	inc	si
	jmp	short PUT_HEX_BYTE
PUT_HEX_BYTES:	add	si, cx
	dec	si
PUT_HEX_LOOP:	std
PUT_HEX_BYTE:	lodsb
	cld
	push	ax
	shr	al, 1
	shr	al, 1
	shr	al, 1
	shr	al, 1
	call	@@1
	pop	ax
	call	@@1
	loop	PUT_HEX_LOOP
	ret
@@1:	and	al, 15
	cmp	al, 10
	jae	@@2
	add	al, 30h
	stosb
	ret
@@2:	add	al, 37h
	stosb
	ret
PUT_COLUMN_TEXT:	call	COLUMN_START
	call	PUT_STRING
	jmp	COLUMN_END
XRF_LIST_INIT:	xor	ax, ax
	mov	word ptr XRF_FIRST, ax
	mov	word ptr XRF_LAST, ax
	mov	word ptr XRF_HANDLE, 0FFFFh
	ret
CLOSE_XRF_FILE:	mov	bx, word ptr XRF_HANDLE
	cmp	bx, -1
	je	@@1
	mov	word ptr XRF_HANDLE, 0FFFFh
	call	far ptr dosclose
@@1:	ret
RECLAIM_NONE:	stc
	ret
FOR_EACH_XRF_FILE:	mov	cx, word ptr XRF_FIRST
@@1:	jcxz	@@2
	mov	es, cx
	push	es
	push	si
	call	si
	pop	si
	pop	es
	mov	cx, word ptr es:[2]
	jmp	short @@1
@@2:	ret
ADD_XRF_FILE:	mov	di, dx
	push	ss
	pop	es
	mov	cx, 0FFFFh
	xor	al, al
	repne scasb
	neg	cx
	dec	cx
	mov	ax, cx
	add	ax, 13h
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	push	cx
	mov	cx, ax
	nosmart
	call	far ptr HEAP_ALLOC_UPTO
	smart
	pop	cx
	mov	es, ax
	mov	di, 4
	mov	si, dx
	rep movsb
	mov	cx, word ptr XRF_LAST
	mov	dx, es
	mov	word ptr XRF_LAST, dx
	mov	word ptr es:[0], cx
	mov	word ptr es:[2], 0
	jcxz	@@1
	push	ds
	mov	ds, cx
	mov	word ptr ds:[2], dx
	pop	ds
	jmp	short @@2
@@1:	mov	word ptr XRF_FIRST, dx
@@2:	ret
OPEN_XRF_FILE:	call	CLOSE_XRF_FILE
	mov	word ptr XRF_NAME_SEGMENT, es
	push	es
	pop	ds
	mov	dx, 4
	xor	al, al
	call	far ptr dosopen
	mov	ax, ss
	mov	ds, ax
	jb	@@1
	mov	word ptr XRF_HANDLE, bx
	clc
@@1:	ret
READ_XRF_RECORD:	mov	dx, 6E2h
	mov	cx, 3
	mov	bx, word ptr XRF_HANDLE
	mov	ax, ds
	call	far ptr dosread
	jb	READ_XRF_RETURN
	cmp	ax, cx
	jb	READ_XRF_RETURN
	mov	cx, word ptr XRF_RECORD_LENGTH
	cmp	cx, 401h
	cmc
	jb	READ_XRF_RETURN
	mov	dx, 6E5h
	mov	ax, ds
	call	far ptr dosread
	jb	READ_XRF_RETURN
	cmp	ax, cx
	jb	READ_XRF_RETURN
	mov	si, 6E5h
	mov	al, byte ptr XRF_RECORD_TYPE
READ_XRF_RETURN:	ret
CODE	ends
	end
