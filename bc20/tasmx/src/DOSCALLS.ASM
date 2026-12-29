; DOSCALLS.ASM: the calls of DOS for files, date and time (DOS_OPEN, DOS_READ, FIND_FIRST and the
; others; an error comes back as carry), and before them the memory of the symbol hash table
; (ALLOC_HASH_TABLE).
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
; what this module gives the others
	public	FREE_HASH_TABLE, ALLOC_HASH_TABLE, RECLAIM_SYMBOL_POOLS, DOS_INIT, DOS_EXIT
	public	GET_SPARE_HANDLES, FILE_GET_TIME, GET_TIME, GET_DATE, DOS_OPEN, DOS_CREATE, DOS_CLOSE
	public	DOS_READ, DOS_WRITE, DOS_SEEK, DOS_DELETE, FIND_FIRST, FIND_NEXT
; routines of the other modules
	extrn	DOS_ALLOC_SEGMENT:near, DOS_FREE_SEGMENT:near, FREE_BLOCK:near
; the variables and tables of DATA.ASM this module uses
	extrn	COUNTRY_INFO:abs, HASH_SLOTS_LEFT:abs, HASH_SLOT_MASK:abs, HASH_TABLE_PARAS:abs
	extrn	HASH_TABLE_SEG:abs, HASH_TABLE_SLOTS:abs, NUL_TEXT:abs, SPARE_FILE_HANDLES:abs
	extrn	SYMBOL_DATA_POOL_LEFT:abs, SYMBOL_DATA_POOL_NEXT:abs, SYMBOL_POOL_LEFT:abs
	extrn	SYMBOL_POOL_NEXT:abs
SEG2	segment byte public 'CODE'
	assume	cs:SEG2
; FREE_HASH_TABLE: free the symbol hash table ([HASH_TABLE_SEG], [HASH_TABLE_PARAS] paragraphs).
FREE_HASH_TABLE:	mov	ax, word ptr ds:[HASH_TABLE_SEG]
	and	ax, ax
	je	@@1
	mov	dx, word ptr ds:[HASH_TABLE_PARAS]
	nosmart
	call	far ptr DOS_FREE_SEGMENT
	smart
@@1:	retf

; ALLOC_HASH_TABLE: the symbol hash table made for the size from /kh (AX, kept between 1000 and
; 32767): the slot count is the power of two above AX's top bit (HASH_TABLE_SLOTS,
; HASH_SLOTS_LEFT), its byte-offset mask goes to [HASH_SLOT_MASK], and the table (slots/8
; paragraphs, HASH_TABLE_PARAS) is allocated by DOS_ALLOC_SEGMENT at HASH_TABLE_SEG and cleared.
ALLOC_HASH_TABLE:	cmp	ax, 3E8h
	jae	@@1
	mov	ax, 3E8h
@@1:	cmp	ax, 7FFFh
	jb	@@2
	mov	ax, 7FFFh
@@2:	mov	cl, 0FFh
@@3:	inc	cl
	shl	ax, 1
	jae	@@3
	mov	ax, 0FFFFh
	shr	ax, cl
	mov	word ptr ds:[HASH_SLOT_MASK], ax
	shl	word ptr ds:[HASH_SLOT_MASK], 1
	inc	ax
	mov	word ptr ds:[HASH_TABLE_SLOTS], ax
	mov	word ptr ds:[HASH_SLOTS_LEFT], ax
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	mov	word ptr ds:[HASH_TABLE_PARAS], ax
	nosmart
	call	far ptr DOS_ALLOC_SEGMENT
	smart
	mov	word ptr ds:[HASH_TABLE_SEG], ax
	mov	cx, word ptr ds:[HASH_TABLE_SLOTS]
	mov	es, word ptr ds:[HASH_TABLE_SEG]
	xor	ax, ax
	mov	bx, ax
@@4:	mov	word ptr es:[bx], ax
	inc	bx
	inc	bx
	loop	@@4
	retf

; RECLAIM_SYMBOL_POOLS: RECLAIM_MEMORY's step: the unused rest of the symbol data pool given back,
; or else the symbol block pool's (carry when neither has any left).
RECLAIM_SYMBOL_POOLS:	mov	dx, word ptr ds:[SYMBOL_DATA_POOL_LEFT]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[SYMBOL_DATA_POOL_LEFT], 0
	mov	ax, word ptr ds:[SYMBOL_DATA_POOL_NEXT]
	nosmart
	call	far ptr FREE_BLOCK
	smart
	clc
	retf
@@1:	mov	dx, word ptr ds:[SYMBOL_POOL_LEFT]
	and	dx, dx
	je	@@2
	mov	word ptr ds:[SYMBOL_POOL_LEFT], 0
	mov	ax, word ptr ds:[SYMBOL_POOL_NEXT]
	nosmart
	call	far ptr FREE_BLOCK
	smart
	clc
	retf
@@2:	stc
	retf

; DOS_INIT: carry for DOS before 2.0; else the file handles DOS can still open counted (NUL opened
; up to 16 times, then closed) into [SPARE_FILE_HANDLES], and the country information (date format
; first) read into COUNTRY_INFO; from DOS 2.11 up (DOS 3 and later too) its date and time
; separators are then replaced by "/" and ":".
DOS_INIT:	push	ds
	pop	es
	mov	ah, FN_VERSION
	int	21h
	xchg	al, ah
	cmp	ax, 200h
	jb	@@5
	mov	di, COUNTRY_INFO
	mov	si, di
	xor	cx, cx
@@1:	mov	dx, NUL_TEXT
	mov	ax, FN_OPEN*256+1
	int	21h
	cld
	jb	@@2
	stosw
	inc	cx
	cmp	cx, 10h
	jne	@@1
@@2:	mov	word ptr ds:[SPARE_FILE_HANDLES], cx
	mov	dx, si
	jcxz	@@4
@@3:	lodsw
	mov	bx, ax
	mov	ah, FN_CLOSE
	int	21h
	cld
	loop	@@3
@@4:	mov	di, dx
	mov	ax, FN_COUNTRY*256
	int	21h
	mov	ah, FN_VERSION
	int	21h
	xchg	al, ah
	cld
	cmp	ax, 20Bh
	cmc
	jae	@@5
	mov	byte ptr [di+CTRY_DATE_SEP], '/'
	mov	byte ptr [di+CTRY_TIME_SEP], ':'
	clc
@@5:	retf

; DOS_EXIT: end the program with the exit code AL.
DOS_EXIT:	mov	ah, FN_EXIT
	int	21h

; GET_SPARE_HANDLES: AX = [SPARE_FILE_HANDLES], the file handles DOS_INIT found DOS could still
; open: SOURCE_INIT's limit on open source files (less 2).
GET_SPARE_HANDLES:	mov	ax, word ptr ds:[SPARE_FILE_HANDLES]
	retf

; FILE_GET_TIME: the date and time of the file BX (DOS 5700h).
FILE_GET_TIME:	mov	ax, FN_FILE_TIME*256
	int	21h
	cld
	retf

; GET_TIME: DOS's time (CH:CL:DH), AL the time separator.
GET_TIME:	mov	ah, FN_GET_TIME
	int	21h
	cld
	mov	al, byte ptr ds:[COUNTRY_INFO+CTRY_TIME_SEP]
	retf

; GET_DATE: DOS's date as the country writes it: CH, CL, DH the three parts in the order of the
; country's date format (COUNTRY_INFO: 0 month, day, year; 1 day, month, year; 2 year, month,
; day), the year as two digits; AL the date separator.
GET_DATE:	mov	ah, FN_GET_DATE
	int	21h
	cld
	sub	cx, 76Ch
	cmp	cx, 64h
	jb	@@1
	sub	cx, 64h
@@1:	mov	ch, cl
	mov	cl, dh
	mov	dh, dl
	mov	ax, word ptr ds:[COUNTRY_INFO]
	cmp	ax, 2
	je	@@3
	cmp	ax, 1
	je	@@2
	mov	dl, ch
	mov	ch, cl
	mov	cl, dh
	mov	dh, dl
	jmp	short @@3
@@2:	xchg	ch, dh
@@3:	mov	al, byte ptr ds:[COUNTRY_INFO+CTRY_DATE_SEP]
	retf

; DOS_OPEN, DOS_CREATE, DOS_CLOSE, DOS_READ, DOS_WRITE, DOS_SEEK, DOS_DELETE: the DOS file calls
; (handle in BX; DOS_OPEN and DOS_CREATE return the new handle in BX, DOS_CREATE with a normal
; attribute; DOS_READ and DOS_WRITE take the buffer at AX:DX, CX bytes; DOS_WRITE sets carry for a
; short write too).
DOS_OPEN:	mov	ah, FN_OPEN
	int	21h
	cld
	jb	@@1
	mov	bx, ax
@@1:	retf
DOS_CREATE:	xor	cx, cx
	mov	ah, FN_CREATE
	int	21h
	cld
	jb	@@1
	mov	bx, ax
@@1:	retf
DOS_CLOSE:	mov	ah, FN_CLOSE
	int	21h
	cld
	retf
DOS_READ:	push	ds
	mov	ds, ax
	mov	ah, FN_READ
	int	21h
	cld
	pop	ds
	retf
DOS_WRITE:	push	ds
	mov	ds, ax
	mov	ah, FN_WRITE
	int	21h
	cld
	pop	ds
	jb	@@1
	cmp	ax, cx
@@1:	retf
DOS_SEEK:	mov	ah, FN_SEEK
	int	21h
	cld
	retf
DOS_DELETE:	mov	ah, FN_DELETE
	int	21h
	cld
	retf

; FIND_FIRST, FIND_NEXT: DOS's file search (the DTA at DI), the found name (DTA+1Eh, 14 bytes)
; copied down to the DTA's +17h (FIND_COMMON); carry when none.
FIND_FIRST:	push	di
	push	dx
	push	ds
	push	ss
	pop	ds
	mov	dx, di
	mov	ah, FN_SET_DTA
	int	21h
	pop	ds
	pop	dx
	mov	ah, FN_FIND_FIRST
	jmp	short FIND_COMMON
FIND_NEXT:	push	di
	mov	dx, di
	push	ss
	pop	ds
	mov	ah, FN_SET_DTA
	int	21h
	mov	ah, FN_FIND_NEXT
; FIND_COMMON: FIND_FIRST's and FIND_NEXT's end: INT 21h function AH (4Eh or 4Fh), then the found
; name (the DTA's +1Eh, 14 bytes) copied to the DTA's +17h; carry from DOS, DS = ES = SS.
FIND_COMMON:	int	21h
	cld
	pop	si
	mov	di, si
	push	ss
	pop	ds
	push	ds
	pop	es
	pushf
	add	di, 17h
	add	si, 1Eh
	mov	cx, 7
	rep movsw
	popf
	retf
SEG2	ends

	end
