; /* target: seg109 */
; /* place: RECORDS_TEXT seg109:0000 */
; /* place: _BSS DS:D5D0 */
; /* opts: /mu */
; /* in 3.0: 74 at 12EE */
; RECORDS.ASM: the records of the pages, in a block of the heap that grows by 16 records and never moves while they are in
; use.  The number of a record fits in a byte for the coverMap of PAGELOW.ASM, so there are at most 256, the screen's among
; them.  The records that are free form a chain: above has the next one, and 0 ends it.
;
; int startRecords(void)		makes the block with the record of the screen, 0; not 0: no memory
; void endRecords(void)
; unsigned takeRecord(void)		0: there is none
; void freeRecord(unsigned oldRecord)
RECORDS_ASM	equ	1
	include	PAGES.INC
	include	HEAPNAME.INC
	extrn	POOL_INIT:far, RESIZE_POOL_BLOCK:far, FREE_HANDLE_BLOCK:far
	extrn	FIX_HEAP_NODE_LOW:far, unfixHeapNode:far

MAX_RECORDS	equ	256
MORE_RECORDS	equ	16

_BSS	segment	word public 'BSS'
	public	pageSeg
pageSeg		dw	?		; the segment of the block
recordCount	dw	?
firstFree	dw	?
_BSS	ends

oldRecord	equ	<word ptr [bp+6]>

RECORDS_TEXT	segment	byte public 'code'
	assume	cs:RECORDS_TEXT, ds:DGROUP
	public	startRecords, endRecords, takeRecord, freeRecord

; adds up to MORE_RECORDS records to the chain.  Carry: there are too many already
makeMore	proc	near
	mov	ax, MAX_RECORDS-1
	sub	ax, recordCount
	jb	@@leave
	inc	ax
	cmp	ax, MORE_RECORDS
	jbe	@@haveNumber
	mov	ax, MORE_RECORDS
@@haveNumber:
	push	ax
	add	ax, recordCount
	mov	dx, size PAGE_RECORD
	mul	dx
	push	ax
	push	ds
	mov	ax, offset DGROUP:pageSeg
	push	ax
	call	unfixHeapNode
	pop	ax
	push	ds
	mov	bx, offset DGROUP:pageSeg
	push	bx
	push	ax
	call	RESIZE_POOL_BLOCK
; The heap's status is not asked: without memory the new records would lie behind the block
	push	ds
	mov	ax, offset DGROUP:pageSeg
	push	ax
	call	FIX_HEAP_NODE_LOW
	mov	ax, recordCount
	mov	dx, size PAGE_RECORD
	mul	dx
	pop	cx			; the number of new records
	add	recordCount, cx
@@next:
	mov	es, pageSeg
	mov	bx, ax
	mov	dx, firstFree
	mov	es:[bx].above, dx
	mov	firstFree, ax
	add	ax, size PAGE_RECORD
	loop	@@next
	clc
@@leave:
	ret
makeMore	endp

startRecords	proc	far
	push	bp
	mov	bp, sp
	push	ds
	mov	ax, offset DGROUP:pageSeg
	push	ax
	mov	ax, size PAGE_RECORD
	push	ax
	call	POOL_INIT
	push	ds
	mov	ax, offset DGROUP:pageSeg
	push	ax
	call	FIX_HEAP_NODE_LOW
	sub	ax, ax
	mov	firstFree, ax
	inc	ax
	mov	recordCount, ax
	call	makeMore
	sbb	ax, ax			; -1 when makeMore has failed
	pop	bp
	ret
startRecords	endp

endRecords	proc	far
	push	bp
	mov	bp, sp
	push	ds
	mov	ax, offset DGROUP:pageSeg
	push	ax
	call	unfixHeapNode
	push	ds
	mov	ax, offset DGROUP:pageSeg
	push	ax
	call	FREE_HANDLE_BLOCK
	pop	bp
	ret
endRecords	endp

takeRecord	proc	far
	push	bp
	mov	bp, sp
@@again:
	mov	ax, firstFree
	or	ax, ax
	jne	@@take
	call	makeMore
	jae	@@again
	sub	ax, ax
	jmp	short @@leave
@@take:
	mov	es, pageSeg
	mov	bx, ax
	mov	bx, es:[bx].above
	mov	firstFree, bx
@@leave:
	pop	bp
	ret
takeRecord	endp

freeRecord	proc	far
	push	bp
	mov	bp, sp
	mov	ax, oldRecord
	or	ax, ax
	je	@@leave
	mov	es, pageSeg
	mov	bx, ax
	xchg	ax, firstFree
	mov	es:[bx].above, ax
@@leave:
	pop	bp
	ret	2
freeRecord	endp

RECORDS_TEXT	ends
	end
