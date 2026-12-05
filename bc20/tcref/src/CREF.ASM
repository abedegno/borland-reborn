; CREF.ASM: reading TASM's .XRF files into the symbol and module tables and driving the
; reports (cref).


	public	HEAP_INIT, HEAP_FREE_SPACE, HEAP_ALLOC, HEAP_ALLOC_UPTO, CREF_INIT, CREF_FINISH, QUEUE_XRF_FILE, cref
	extrn	NO_REF_FILE:far
	extrn	BEGIN_REPORT:far
	extrn	CLOSE_REF_FILE:far
	extrn	END_REPORT:far
	extrn	GLOBAL_REPORT_HEADING:far
	extrn	NEW_PAGE:far
	extrn	MODULE_REPORT_HEADING:far
	extrn	NEW_PAGE_2:far
	extrn	PUT_SYMBOL_NAME:far
	extrn	PUT_DEFINITION:far
	extrn	PUT_REFERENCES:far
	extrn	END_SYMBOL:far
	extrn	XRF_LIST_INIT:near
	extrn	CLOSE_XRF_FILE:near
	extrn	RECLAIM_NONE:near
	extrn	FOR_EACH_XRF_FILE:near
	extrn	ADD_XRF_FILE:near
	extrn	OPEN_XRF_FILE:near
	extrn	READ_XRF_RECORD:near
	locals
DATA	segment word public 'DATA'
	extrn	s_Copyright_c_1988:byte
	extrn	SAVED_SP:byte
	extrn	REPORT_OPTIONS:byte
	extrn	ERROR_CODE:byte
	extrn	HEAP_FIRST:byte
	extrn	HASH_SEGMENT:byte
	extrn	HASH_SIZE:byte
	extrn	HASH_FREE:byte
	extrn	HASH_MASK:byte
	extrn	RESERVE_SIZE:byte
	extrn	RESERVE_SEGMENT:byte
	extrn	FILE_TABLE:byte
	extrn	FILE_TABLE_SEGMENT:byte
	extrn	FILE_TABLE_SIZE:byte
	extrn	FILE_COUNT:byte
	extrn	SYMBOL_TABLE:byte
	extrn	SYMBOL_TABLE_SEGMENT:byte
	extrn	SYMBOL_TABLE_SIZE:byte
	extrn	SYMBOL_COUNT:byte
	extrn	REFERENCE_TABLE:byte
	extrn	REFERENCE_TABLE_SEGMENT:byte
	extrn	REFERENCE_TABLE_SIZE:byte
	extrn	REFERENCE_COUNT:byte
	extrn	SYMBOL_INDEX:byte
	extrn	SYMBOL_INDEX_SEGMENT:byte
	extrn	SYMBOL_INDEX_SIZE:byte
	extrn	SYMBOL_INDEX_COUNT:byte
	extrn	REFERENCE_INDEX:byte
	extrn	REFERENCE_INDEX_SEGMENT:byte
	extrn	REFERENCE_INDEX_SIZE:byte
	extrn	REFERENCE_INDEX_COUNT:byte
	extrn	MODULE_NAME:byte
DATA	ends

CODE	segment word public 'CODE'
	assume	cs:CODE,ds:DATA
HEAP_INIT:	mov	word ptr HEAP_FIRST, ax
	mov	es, ax
	mov	word ptr es:[0], 0
	mov	word ptr es:[2], cx
	retf
HEAP_FREE_SPACE:	xor	ax, ax
	mov	cx, word ptr HEAP_FIRST
@@1:	jcxz	@@2
	mov	es, cx
	add	ax, word ptr es:[2]
	mov	cx, word ptr es:[0]
	jmp	short @@1
@@2:	retf
HEAP_ALLOC:	push	bx
	push	dx
	push	es
	push	ds
@@3:	mov	bx, 0AE6h
@@1:	mov	dx, word ptr [bx]
	and	dx, dx
	je	@@2
	mov	es, dx
	cmp	word ptr es:[2], ax
	je	@@4
	jae	@@5
	mov	ds, dx
	mov	bx, 0
	jmp	short @@1
@@2:	pop	ds
	push	ds
	call	RECLAIM_MEMORY
	jae	@@3
	mov	byte ptr ERROR_CODE, 1
	mov	sp, word ptr SAVED_SP
	retf
@@4:	mov	ax, word ptr es:[0]
	mov	word ptr [bx], ax
	mov	ax, es
	jmp	short @@6
@@5:	add	dx, ax
	mov	word ptr [bx], dx
	mov	ds, dx
	mov	bx, word ptr es:[0]
	mov	word ptr ds:[0], bx
	mov	bx, word ptr es:[2]
	sub	bx, ax
	mov	word ptr ds:[2], bx
	mov	ax, es
@@6:	pop	ds
	pop	es
	pop	dx
	pop	bx
	retf
HEAP_FREE:	push	ax
	push	bx
	push	cx
	push	dx
	push	es
	add	dx, ax
	mov	bx, 0AE6h
@@4:	mov	cx, word ptr [bx]
@@3:	mov	es, cx
	jcxz	@@5
	cmp	dx, cx
	jb	@@5
	je	@@2
	add	cx, word ptr es:[2]
	cmp	cx, ax
	je	@@1
	mov	cx, es
	mov	ds, cx
	mov	bx, 0
	jmp	short @@4
@@1:	mov	ax, es
	mov	cx, word ptr es:[0]
	mov	word ptr [bx], cx
	jmp	short @@3
@@2:	add	dx, word ptr es:[2]
	mov	cx, word ptr es:[0]
	mov	word ptr [bx], cx
	jmp	short @@3
@@5:	mov	word ptr [bx], ax
	sub	dx, ax
	mov	ds, ax
	mov	word ptr ds:[2], dx
	mov	word ptr ds:[0], es
	push	ss
	pop	ds
	pop	es
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	retf
	add	ax, cx
	sub	dx, cx
	jmp	short HEAP_FREE
HEAP_FULL:	push	bx
	push	dx
	call	RECLAIM_MEMORY
	pop	dx
	pop	bx
	jae	HEAP_RESIZE_SCAN
	mov	byte ptr ERROR_CODE, 1
	mov	sp, word ptr SAVED_SP
	retf
HEAP_RESIZE:	push	es
	push	cx
HEAP_RESIZE_SCAN:	mov	cx, word ptr HEAP_FIRST
HEAP_RESIZE_NEXT:	jcxz	HEAP_FULL
	mov	es, cx
	cmp	cx, bx
	jae	HEAP_RESIZE_BEFORE
	cmp	word ptr es:[2], ax
	jae	HEAP_RESIZE_MOVE
	add	cx, word ptr es:[2]
	cmp	cx, bx
	je	HEAP_RESIZE_JOIN
HEAP_RESIZE_SKIP:	mov	cx, word ptr es:[0]
	jmp	short HEAP_RESIZE_NEXT
HEAP_RESIZE_BEFORE:	sub	cx, dx
	cmp	cx, bx
	je	@@1
	cmp	word ptr es:[2], ax
	jae	HEAP_RESIZE_MOVE
	jmp	short HEAP_RESIZE_SKIP
@@1:	mov	cx, dx
	add	cx, word ptr es:[2]
	cmp	cx, ax
	jb	HEAP_RESIZE_SKIP
	pop	cx
	mov	es, bx
	push	word ptr es:[0]
	push	word ptr es:[2]
	push	ax
	mov	ax, bx
	push	cs
	call	HEAP_FREE
	pop	ax
	push	cs
	call	HEAP_ALLOC_UPTO
	mov	es, ax
	pop	word ptr es:[2]
	pop	word ptr es:[0]
	pop	es
	retf
HEAP_RESIZE_JOIN:	push	ax
	mov	ax, word ptr es:[2]
	add	ax, dx
	push	es
	mov	cx, word ptr es:[0]
	mov	es, cx
	sub	cx, dx
	cmp	cx, bx
	jne	@@1
	add	ax, word ptr es:[2]
@@1:	pop	es
	mov	cx, ax
	pop	ax
	cmp	cx, ax
	jb	HEAP_RESIZE_SKIP
HEAP_RESIZE_MOVE:	pop	cx
	push	si
	push	di
	mov	di, es
	mov	es, bx
	push	word ptr es:[0]
	push	word ptr es:[2]
	push	ax
	mov	ax, bx
	push	cs
	call	HEAP_FREE
	pop	ax
	push	cx
	push	ds
	mov	es, di
	mov	ds, bx
	mov	cx, dx
	shl	cx, 1
	shl	cx, 1
	shl	cx, 1
	sub	cx, 2
	mov	si, 4
	mov	di, si
	cld
	rep movsw
	pop	ds
	pop	cx
	push	cs
	call	HEAP_ALLOC_UPTO
	mov	es, ax
	pop	word ptr es:[2]
	pop	word ptr es:[0]
	pop	di
	pop	si
	pop	es
	retf
	xor	ax, ax
	mov	cx, word ptr HEAP_FIRST
@@2:	jcxz	@@3
	mov	es, cx
	cmp	ax, word ptr es:[2]
	jae	@@1
	mov	ax, word ptr es:[2]
@@1:	mov	cx, word ptr es:[0]
	jmp	short @@2
@@3:	retf
	nop
HEAP_ALLOC_UPTO:	push	bx
	push	dx
	push	es
	push	ds
@@3:	mov	bx, 0AE6h
@@1:	mov	dx, word ptr [bx]
	and	dx, dx
	je	@@2
	mov	es, dx
	cmp	word ptr es:[2], ax
	je	@@4
	jae	HEAP_ALLOC_SPLIT
	mov	ds, dx
	mov	bx, 0
	jmp	short @@1
@@2:	pop	ds
	push	ds
	call	RECLAIM_MEMORY
	jae	@@3
	mov	byte ptr ERROR_CODE, 1
	mov	sp, word ptr SAVED_SP
	retf
@@4:	mov	cx, ax
HEAP_ALLOC_WHOLE:	mov	ax, word ptr es:[0]
	mov	word ptr [bx], ax
	mov	ax, es
	jmp	short HEAP_ALLOC_DONE
HEAP_ALLOC_SPLIT:	cmp	word ptr es:[2], cx
	je	HEAP_ALLOC_WHOLE
	jae	@@1
	mov	cx, ax
@@1:	add	dx, cx
	mov	word ptr [bx], dx
	mov	ds, dx
	mov	bx, word ptr es:[0]
	mov	word ptr ds:[0], bx
	mov	bx, word ptr es:[2]
	sub	bx, cx
	mov	word ptr ds:[2], bx
	mov	ax, es
HEAP_ALLOC_DONE:	pop	ds
	pop	es
	pop	dx
	pop	bx
	retf
HASH_TABLE_INIT:	mov	word ptr RESERVE_SIZE, 0
	mov	ax, bx
	mov	cl, 0FFh
@@1:	inc	cl
	shl	ax, 1
	jae	@@1
	mov	ax, 0FFFFh
	shr	ax, cl
	mov	word ptr HASH_MASK, ax
	shl	word ptr HASH_MASK, 1
	inc	ax
	mov	word ptr HASH_SIZE, ax
	mov	word ptr HASH_FREE, ax
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	nosmart
	call	far ptr HEAP_ALLOC
	smart
	mov	word ptr HASH_SEGMENT, ax
	mov	cx, word ptr HASH_SIZE
	mov	es, ax
	xor	bx, bx
	xor	ax, ax
@@2:	mov	word ptr es:[bx], ax
	add	bx, 2
	loop	@@2
	ret
FREE_RESERVE:	mov	dx, word ptr RESERVE_SIZE
	and	dx, dx
	je	@@1
	mov	ax, word ptr RESERVE_SEGMENT
	nosmart
	call	far ptr HEAP_FREE
	smart
	mov	word ptr RESERVE_SIZE, 0
	clc
	ret
@@1:	stc
	ret
HASH_NAME:	mov	bx, si
	lodsb
	mov	ch, al
	xor	bp, bp
	and	al, al
	je	@@4
	mov	cl, 5
	test	byte ptr REPORT_OPTIONS, 1
	jne	@@3
	mov	ax, ss
	mov	es, ax
	mov	di, si
@@2:	lodsb
	cmp	al, 61h
	jb	@@1
	cmp	al, 7Bh
	jae	@@1
	sub	al, 20h
@@1:	stosb
	cbw
	rol	bp, cl
	xor	bp, ax
	dec	ch
	jne	@@2
	jmp	short @@4
@@3:	lodsb
	cbw
	rol	bp, cl
	xor	bp, ax
	dec	ch
	jne	@@3
@@4:	mov	si, bx
	shl	bp, 1
@@9:	mov	es, word ptr HASH_SEGMENT
	and	bp, word ptr HASH_MASK
	mov	cx, word ptr es:[bp]
	jcxz	@@10
	push	bp
	mov	es, cx
	mov	cl, byte ptr [si]
	cmp	cl, byte ptr es:[0]
	jne	@@8
	mov	ax, si
	inc	si
	xor	ch, ch
	mov	di, 1
	shr	cx, 1
	jb	@@5
	repe cmpsw
	jne	@@7
	jmp	short @@6
@@5:	repe cmpsw
	jne	@@7
	cmpsb
	jne	@@7
@@6:	pop	bp
	mov	es, word ptr HASH_SEGMENT
	mov	es, word ptr es:[bp]
	ret
@@7:	mov	si, ax
@@8:	pop	bp
	add	bp, 6
	jmp	short @@9
@@10:	mov	al, byte ptr [si]
	xor	ah, ah
	add	ax, 10h
	mov	cl, 4
	shr	ax, cl
	mov	dx, ax
	cmp	word ptr RESERVE_SIZE, ax
	jae	@@11
	mov	cx, 800h
	nosmart
	call	far ptr HEAP_ALLOC_UPTO
	smart
	mov	word ptr RESERVE_SEGMENT, ax
	mov	word ptr RESERVE_SIZE, cx
@@11:	mov	ax, word ptr RESERVE_SEGMENT
	add	word ptr RESERVE_SEGMENT, dx
	sub	word ptr RESERVE_SIZE, dx
	mov	word ptr es:[bp], ax
	mov	es, ax
	mov	di, 0
	mov	cl, byte ptr [si]
	xor	ch, ch
	inc	cx
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	dec	word ptr HASH_FREE
	je	@@12
	ret
@@12:	mov	byte ptr ERROR_CODE, 4
	mov	sp, word ptr SAVED_SP
	stc
	retf
INPUT_START:	mov	si, 0
	ret
CREF_INIT:	push	bx
	nosmart
	call	far ptr NO_REF_FILE
	smart
	call	XRF_LIST_INIT
	pop	bx
	jmp	HASH_TABLE_INIT
CREF_FINISH:	nosmart
	call	far ptr CLOSE_REF_FILE
	smart
	jmp	CLOSE_XRF_FILE
RECLAIM_MEMORY:	push	ax
	push	cx
	push	si
	push	di
	push	bp
	call	FREE_RESERVE
	jae	@@1
	call	RECLAIM_NONE
@@1:	pop	bp
	pop	di
	pop	si
	pop	cx
	pop	ax
	ret
QUEUE_XRF_FILE:	jmp	ADD_XRF_FILE
cref:	nosmart
	call	far ptr BEGIN_REPORT
	smart
	mov	bx, 0AF4h
	mov	ax, 100h
	call	TABLE_INIT
	mov	bx, 0AFEh
	mov	ax, 100h
	call	TABLE_INIT
	mov	bx, 0B08h
	mov	ax, 200h
	call	TABLE_INIT
	mov	bx, 0B12h
	mov	ax, 80h
	call	TABLE_INIT
	mov	bx, 0B1Ch
	mov	ax, offset s_Copyright_c_1988
	call	TABLE_INIT
	call	@@2
	test	byte ptr REPORT_OPTIONS, 2
	je	@@1
	call	@@21
@@1:	nosmart
	call	far ptr END_REPORT
	smart
	ret
@@2:	mov	si, 0B6Bh
	call	FOR_EACH_XRF_FILE
	nosmart
	call	far ptr GLOBAL_REPORT_HEADING
	smart
	call	@@26
	nosmart
	call	far ptr NEW_PAGE
	smart
	ret
	push	ax
	push	es
	mov	es, word ptr SYMBOL_TABLE_SEGMENT
	mov	ax, word ptr es:[si]
	cmp	ax, word ptr es:[di]
	je	@@5
	push	si
	push	di
	push	cx
	push	ds
	mov	es, word ptr es:[di]
	call	INPUT_START
	mov	ds, ax
	push	si
	call	INPUT_START
	pop	di
	mov	ah, byte ptr es:[di]
	mov	cl, ah
	inc	di
	lodsb
	xor	ch, ch
	cmp	cl, al
	jb	@@3
	mov	cl, al
@@3:	repe cmpsb
	pop	ds
	pop	cx
	pop	di
	pop	si
	pop	es
	je	@@4
	pop	ax
	ret
@@4:	cmp	al, ah
	pop	ax
	ret
@@5:	cmp	si, di
	pop	es
	pop	ax
	ret
	call	OPEN_XRF_FILE
	jb	@@7
	mov	bx, word ptr FILE_COUNT
	mov	word ptr ds:[0C26h], bx
@@6:	call	READ_XRF_RECORD
	jb	@@7
	cmp	al, 4
	jae	@@7
	xor	ah, ah
	shl	ax, 1
	mov	bx, ax
	call	word ptr [bx+370h]
	jmp	short @@6
@@7:	ret
	call	HASH_NAME
	mov	ax, es
@@8:	les	di, dword ptr FILE_TABLE
	mov	bx, di
	add	bx, 2
	jb	@@9
	cmp	bx, -10h
	jae	@@9
	cmp	word ptr FILE_TABLE_SIZE, bx
	jae	@@10
	mov	bx, 0AF4h
	push	ax
	push	cx
	mov	cx, 40h
	mov	ax, 2
	call	TABLE_GROW
	pop	cx
	pop	ax
	jmp	short @@8
@@9:	mov	byte ptr ERROR_CODE, 5
	stc
	mov	sp, word ptr SAVED_SP
	retf
@@10:	mov	word ptr FILE_TABLE, bx
	mov	bx, word ptr FILE_COUNT
	inc	word ptr FILE_COUNT
	mov	word ptr es:[di], ax
	ret
	add	cx, si
	lodsb
	jmp	short @@11
	add	cx, si
	lodsb
	and	al, al
	jne	@@11
	ret
@@11:	push	cx
	push	ax
	call	HASH_NAME
	pop	dx
	pop	cx
	mov	ax, es
@@12:	les	di, dword ptr SYMBOL_TABLE
	mov	bx, di
	add	bx, 7
	jb	@@13
	cmp	bx, -10h
	jae	@@13
	cmp	word ptr SYMBOL_TABLE_SIZE, bx
	jae	@@14
	mov	bx, 0AFEh
	push	ax
	push	cx
	mov	cx, 200h
	mov	ax, 7
	call	TABLE_GROW
	pop	cx
	pop	ax
	jmp	short @@12
@@13:	mov	byte ptr ERROR_CODE, 5
	stc
	mov	sp, word ptr SAVED_SP
	retf
@@14:	mov	word ptr SYMBOL_TABLE, bx
	mov	bx, word ptr SYMBOL_COUNT
	inc	word ptr SYMBOL_COUNT
	mov	byte ptr es:[di+2], dl
	mov	word ptr es:[di], ax
	mov	bx, word ptr REFERENCE_COUNT
	mov	word ptr es:[di+3], bx
	push	di
	push	es
@@19:	cmp	si, cx
	jae	@@20
@@15:	les	di, dword ptr REFERENCE_TABLE
	mov	bx, di
	add	bx, 5
	jb	@@16
	cmp	bx, -10h
	jae	@@16
	cmp	word ptr REFERENCE_TABLE_SIZE, bx
	jae	@@17
	mov	bx, 0B08h
	push	ax
	push	cx
	mov	cx, 200h
	mov	ax, 5
	call	TABLE_GROW
	pop	cx
	pop	ax
	jmp	short @@15
@@16:	mov	byte ptr ERROR_CODE, 5
	stc
	mov	sp, word ptr SAVED_SP
	retf
@@17:	mov	word ptr REFERENCE_TABLE, bx
	mov	bx, word ptr REFERENCE_COUNT
	inc	word ptr REFERENCE_COUNT
	lodsb
	mov	byte ptr es:[di+4], al
	lodsb
	xor	ah, ah
	and	al, al
	jns	@@18
	and	al, 7Fh
	mov	ah, al
	lodsb
@@18:	add	ax, word ptr ds:[0C26h]
	dec	ax
	mov	word ptr es:[di], ax
	lodsw
	mov	word ptr es:[di+2], ax
	lodsw
	jmp	short @@19
@@20:	pop	es
	pop	di
	mov	bx, word ptr REFERENCE_COUNT
	sub	bx, word ptr es:[di+3]
	mov	word ptr es:[di+5], bx
	ret
	call	HASH_NAME
	mov	word ptr ds:[0C28h], es
	ret
@@21:	or	byte ptr REPORT_OPTIONS, 1
	mov	word ptr ds:[0C26h], 0
	mov	si, 0CC8h
	jmp	FOR_EACH_XRF_FILE
	call	OPEN_XRF_FILE
	jb	@@25
	xor	ax, ax
	mov	word ptr FILE_TABLE, ax
	mov	word ptr FILE_COUNT, ax
	xor	ax, ax
	mov	word ptr SYMBOL_TABLE, ax
	mov	word ptr SYMBOL_COUNT, ax
	xor	ax, ax
	mov	word ptr REFERENCE_TABLE, ax
	mov	word ptr REFERENCE_COUNT, ax
	xor	ax, ax
	mov	word ptr SYMBOL_INDEX, ax
	mov	word ptr SYMBOL_INDEX_COUNT, ax
	xor	ax, ax
	mov	word ptr REFERENCE_INDEX, ax
	mov	word ptr REFERENCE_INDEX_COUNT, ax
	mov	word ptr ds:[0C28h], 0
@@22:	call	READ_XRF_RECORD
	jb	@@23
	cmp	al, 4
	jae	@@22
	xor	ah, ah
	shl	ax, 1
	mov	bx, ax
	call	word ptr [bx+378h]
	jmp	short @@22
@@23:	mov	dx, 0B26h
	mov	byte ptr MODULE_NAME, 0
	mov	ax, word ptr ds:[0C28h]
	and	ax, ax
	je	@@24
	call	@@46
@@24:	nosmart
	call	far ptr MODULE_REPORT_HEADING
	smart
	call	@@26
	nosmart
	call	far ptr NEW_PAGE_2
	smart
@@25:	ret
@@26:	xor	ax, ax
	mov	word ptr SYMBOL_INDEX, ax
	mov	word ptr SYMBOL_INDEX_COUNT, ax
	mov	bx, word ptr SYMBOL_COUNT
	mov	cx, bx
	mov	es, word ptr SYMBOL_TABLE_SEGMENT
	xor	di, di
	mov	ax, di
	and	cx, cx
	jne	@@29
	ret
@@29:	les	di, dword ptr SYMBOL_INDEX
	mov	bx, di
	add	bx, 2
	jb	@@27
	cmp	bx, -10h
	jae	@@27
	cmp	word ptr SYMBOL_INDEX_SIZE, bx
	jae	@@28
	mov	bx, 0B12h
	push	ax
	push	cx
	mov	cx, 40h
	mov	ax, 2
	call	TABLE_GROW
	pop	cx
	pop	ax
	jmp	short @@29
@@27:	mov	byte ptr ERROR_CODE, 5
	stc
	mov	sp, word ptr SAVED_SP
	retf
@@28:	mov	word ptr SYMBOL_INDEX, bx
	mov	bx, word ptr SYMBOL_INDEX_COUNT
	inc	word ptr SYMBOL_INDEX_COUNT
	mov	word ptr es:[di], ax
	add	ax, 7
	loop	@@29
	mov	es, word ptr SYMBOL_INDEX_SEGMENT
	mov	di, word ptr SYMBOL_INDEX
	mov	bp, 0B29h
	call	@@47
	mov	bx, word ptr SYMBOL_INDEX_COUNT
	mov	cx, bx
	mov	es, word ptr SYMBOL_INDEX_SEGMENT
	xor	di, di
@@36:	push	cx
	push	di
	mov	di, word ptr es:[di]
	mov	si, di
	mov	es, word ptr SYMBOL_TABLE_SEGMENT
	xor	ax, ax
	mov	word ptr REFERENCE_INDEX, ax
	mov	word ptr REFERENCE_INDEX_COUNT, ax
@@34:	mov	cx, word ptr es:[di+5]
	mov	bx, word ptr es:[di+3]
	mov	es, word ptr REFERENCE_TABLE_SEGMENT
	xor	di, di
	add	di, bx
	shl	bx, 1
	shl	bx, 1
	add	di, bx
	jcxz	@@33
	mov	ax, di
@@32:	les	di, dword ptr REFERENCE_INDEX
	mov	bx, di
	add	bx, 2
	jb	@@30
	cmp	bx, -10h
	jae	@@30
	cmp	word ptr REFERENCE_INDEX_SIZE, bx
	jae	@@31
	mov	bx, 0B1Ch
	push	ax
	push	cx
	mov	cx, 40h
	mov	ax, 2
	call	TABLE_GROW
	pop	cx
	pop	ax
	jmp	short @@32
@@30:	mov	byte ptr ERROR_CODE, 5
	stc
	mov	sp, word ptr SAVED_SP
	retf
@@31:	mov	word ptr REFERENCE_INDEX, bx
	mov	bx, word ptr REFERENCE_INDEX_COUNT
	inc	word ptr REFERENCE_INDEX_COUNT
	mov	word ptr es:[di], ax
	add	ax, 5
	loop	@@32
@@33:	pop	di
	pop	cx
	add	di, 2
	dec	cx
	push	cx
	push	di
	je	@@35
	mov	es, word ptr SYMBOL_INDEX_SEGMENT
	mov	di, word ptr es:[di]
	mov	es, word ptr SYMBOL_TABLE_SEGMENT
	mov	dx, word ptr es:[si]
	cmp	dx, word ptr es:[di]
	je	@@34
@@35:	mov	es, word ptr SYMBOL_TABLE_SEGMENT
	mov	di, si
	call	@@38
	pop	di
	pop	cx
	mov	es, word ptr SYMBOL_INDEX_SEGMENT
	and	cx, cx
	je	@@37
	jmp	@@36
@@37:	ret
@@38:	mov	ax, word ptr es:[di]
	call	@@46
	nosmart
	call	far ptr PUT_SYMBOL_NAME
	smart
	mov	es, word ptr REFERENCE_INDEX_SEGMENT
	mov	di, word ptr REFERENCE_INDEX
	mov	bp, 0F09h
	call	@@47
	mov	bx, word ptr REFERENCE_INDEX_COUNT
	mov	cx, bx
	mov	es, word ptr REFERENCE_INDEX_SEGMENT
	xor	di, di
@@43:	mov	si, di
	xor	dl, dl
@@39:	push	di
	mov	di, word ptr es:[di]
	mov	es, word ptr REFERENCE_TABLE_SEGMENT
	or	dl, byte ptr es:[di+4]
	pop	di
	mov	es, word ptr REFERENCE_INDEX_SEGMENT
	add	di, 2
	dec	cx
	je	@@40
	push	di
	push	si
	mov	di, word ptr es:[di]
	mov	si, word ptr es:[si]
	mov	es, word ptr REFERENCE_TABLE_SEGMENT
	mov	ax, word ptr es:[si]
	cmp	ax, word ptr es:[di]
	mov	es, word ptr REFERENCE_INDEX_SEGMENT
	pop	si
	pop	di
	je	@@39
@@40:	push	cx
	push	si
	push	di
	mov	di, word ptr es:[si]
	mov	es, word ptr REFERENCE_TABLE_SEGMENT
	mov	bx, word ptr es:[di]
	mov	es, word ptr FILE_TABLE_SEGMENT
	xor	di, di
	shl	bx, 1
	add	di, bx
	mov	ax, word ptr es:[di]
	push	dx
	call	@@46
	pop	ax
	nosmart
	call	far ptr PUT_DEFINITION
	smart
	pop	di
	pop	si
	mov	es, word ptr REFERENCE_INDEX_SEGMENT
@@41:	cmp	si, di
	je	@@42
	push	si
	push	di
	mov	di, word ptr es:[si]
	mov	es, word ptr REFERENCE_TABLE_SEGMENT
	mov	dx, word ptr es:[di+2]
	mov	al, byte ptr es:[di+4]
	nosmart
	call	far ptr PUT_REFERENCES
	smart
	pop	di
	pop	si
	add	si, 2
	mov	es, word ptr REFERENCE_INDEX_SEGMENT
	jmp	short @@41
@@42:	pop	cx
	jcxz	@@44
	jmp	@@43
@@44:	nosmart
	call	far ptr END_SYMBOL
	smart
	ret
	push	ax
	push	es
	mov	es, word ptr REFERENCE_TABLE_SEGMENT
	mov	ax, word ptr es:[si]
	cmp	ax, word ptr es:[di]
	jne	@@45
	mov	ax, word ptr es:[si+2]
	cmp	ax, word ptr es:[di+2]
@@45:	pop	es
	pop	ax
	ret
@@46:	mov	ds, ax
	call	INPUT_START
	mov	ax, ss
	mov	es, ax
	mov	di, 0B26h
	lodsb
	mov	cl, al
	xor	ch, ch
	rep movsb
	xor	al, al
	stosb
	mov	ax, ss
	mov	ds, ax
	mov	dx, 0B26h
	ret
@@47:	mov	cx, di
	cmp	cx, 2
	jbe	SORT_RETURN
	mov	dx, cx
	shr	dx, 1
	and	dx, -2
@@51:	mov	ax, dx
	mov	bx, ax
@@49:	shl	bx, 1
	cmp	bx, cx
	ja	@@50
	mov	si, word ptr es:[bx-2]
	je	@@48
	mov	di, word ptr es:[bx]
	call	bp
	jae	@@48
	add	bx, 2
	mov	si, di
@@48:	mov	di, si
	mov	si, ax
	mov	si, word ptr es:[si-2]
	call	bp
	jae	@@50
	mov	word ptr es:[bx-2], si
	mov	si, ax
	mov	word ptr es:[si-2], di
	mov	ax, bx
	jmp	short @@49
@@50:	sub	dx, 2
	jne	@@51
	mov	dx, cx
	sub	dx, 2
SORT_TABLE:	xor	bx, bx
	mov	ax, word ptr es:[bx]
	mov	di, dx
	push	word ptr es:[di]
	mov	word ptr es:[di], ax
	sub	dx, 2
@@2:	mov	ax, bx
	inc	bx
	shl	bx, 1
	cmp	bx, dx
	ja	SORT_SIFT
	mov	si, word ptr es:[bx]
	je	@@1
	mov	di, word ptr es:[bx+2]
	call	bp
	jae	@@1
	mov	si, di
	add	bx, 2
@@1:	mov	di, ax
	mov	word ptr es:[di], si
	jmp	short @@2
SORT_RETURN:	ret
SORT_SIFT:	pop	di
@@1:	and	ax, ax
	je	@@2
	mov	bx, ax
	shr	bx, 1
	dec	bx
	and	bx, -2
	mov	si, word ptr es:[bx]
	call	bp
	jae	@@2
	xchg	ax, bx
	mov	word ptr es:[bx], si
	jmp	short @@1
@@2:	mov	bx, ax
	mov	word ptr es:[bx], di
	and	dx, dx
	jne	SORT_TABLE
	ret
TABLE_INIT:	push	dx
	mov	dx, ax
	xor	ax, ax
	mov	word ptr [bx], ax
	mov	word ptr [bx+8], ax
	mov	ax, dx
	shl	dx, 1
	shl	dx, 1
	shl	dx, 1
	shl	dx, 1
	mov	word ptr [bx+4], dx
	mov	word ptr [bx+6], ax
	mov	cx, ax
	nosmart
	call	far ptr HEAP_ALLOC
	smart
	mov	word ptr [bx+2], ax
	pop	dx
	ret
TABLE_GROW:	push	dx
	add	ax, word ptr [bx]
	add	ax, 15
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	mov	dx, word ptr [bx+6]
	add	cx, dx
	cmp	cx, 1000h
	jb	@@1
	mov	cx, 0FFFh
@@1:	push	bx
	mov	bx, word ptr [bx+2]
	nosmart
	call	far ptr HEAP_RESIZE
	smart
	pop	bx
	mov	word ptr [bx+2], ax
	mov	word ptr [bx+6], cx
	mov	ax, cx
	mov	cl, 4
	shl	ax, cl
	mov	word ptr [bx+4], ax
	pop	dx
	ret
	mov	ax, word ptr [bx]
	add	ax, 15
	mov	cl, 4
	shr	ax, cl
	mov	dx, word ptr [bx+6]
	sub	dx, ax
	je	TABLE_GROW_RETURN
	mov	word ptr [bx+6], ax
	mov	word ptr [bx+4], ax
	mov	cl, 4
	shl	word ptr [bx+4], cl
	add	ax, word ptr [bx+2]
	nosmart
	jmp	far ptr HEAP_FREE
	smart
TABLE_GROW_RETURN:	ret
CODE	ends
	end
