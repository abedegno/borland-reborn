; opts: /T /ML
; library: OVERLAY
; models: s
; OVRUSER.ASM: starts the overlay manager before main, with a buffer from the far heap.
	INCLUDE	RULES.ASI
	INCLUDE	_OVERLAY.INC

	EXTRN	_farmalloc:FAR
	EXTRN	__ovrbuffer:WORD
	EXTRN	_abort:FAR
	EXTRN	__OVRINIT:FAR, __OVREXIT:FAR

OvrSegments@

_INIT_	SEGMENT	WORD PUBLIC 'INITDATA'	; run at start-up: a far call, priority 1
	db	1, 1
	dw	offset __OvrPrepare, seg __OvrPrepare
_INIT_	ENDS

_EXIT_	SEGMENT	WORD PUBLIC 'EXITDATA'	; and at exit
	db	1, 1
	dw	offset __OVREXIT, seg __OVREXIT
_EXIT_	ENDS

_OVRTEXT_	SEGMENT
	ASSUME	CS:_OVRTEXT_
	EXTRN	__InitModules:NEAR
_OVRTEXT_	ENDS

_STUB_	SEGMENT
	EXTRN	__OvrMinHeapSize:WORD
_STUB_	ENDS

_OVRTEXT_	SEGMENT
	PUBLIC	__OvrPrepare

; prepares the overlays' headers, allocates the overlay buffer and starts the manager. The buffer
; has _ovrbuffer paragraphs, or twice the largest overlay when that is too small.
; Aborts the program if there is no memory or no overlay file.
__OvrPrepare	PROC	FAR
	push	ds
	push	si
	push	di
	mov	ax, _OVRGROUP_
	mov	ds, ax
	ASSUME	DS:_OVRGROUP_
	call	__InitModules
	mov	bx, __OvrMinHeapSize	; paragraphs for the largest overlay
	mov	ax, DGROUP
	mov	ds, ax
	ASSUME	DS:NOTHING
	mov	ax, seg __ovrbuffer
	mov	es, ax
	cmp	bx, es:__ovrbuffer
	jae	@@twice
	mov	bx, es:__ovrbuffer
	jmp	short @@allocate
@@twice:
	shl	bx, 1
@@allocate:
	inc	bx			; one more, to round the block's address up
	push	bx
	mov	ax, 16
	mul	bx
	push	dx
	push	ax
	call	_farmalloc
	pop	bx
	pop	bx
	pop	bx
	mov	cx, ax
	or	cx, dx
	jcxz	@@fail
	inc	dx			; the first whole paragraph of the block
	add	bx, dx
	push	dx			; where the buffer starts
	push	bx			; and ends
	xor	ax, ax			; no name: the overlays are in the .EXE
	push	ax
	push	ax
	call	__OVRINIT
	or	ax, ax
	jne	@@fail
	pop	di
	pop	si
	pop	ds
	ret
@@fail:
	jmp	_abort
__OvrPrepare	ENDP
_OVRTEXT_	ENDS
	END
