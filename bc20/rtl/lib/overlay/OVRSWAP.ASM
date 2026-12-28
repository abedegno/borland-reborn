; opts: /T /ML
; library: OVERLAY
; models: s
; OVRSWAP.ASM: keeps the code of overlays that leave the buffer in expanded or extended memory, from which
; it comes back faster than from the disk. The memory is used round and round: writing an overlay takes
; the space of the oldest ones, whose code is then read from the file again.
	INCLUDE	RULES.ASI
	INCLUDE	_OVERLAY.INC
	.186
	LOCALS

OvrSegments@

_OVRTEXT_	SEGMENT
	EXTRN	__DGROUP:WORD, __OVRGROUP:WORD
_OVRTEXT_	ENDS

	EXTRN	__EXITEMS:FAR, __EXITEXT:FAR

	EXTRN	__EmsHandle:WORD, __EmsPageFrame:WORD

_OVRDATA_	SEGMENT
	EXTRN	__CALLEXTEMSSWAP:WORD, __CALLEXTEXIT:WORD, __CALLEMSEXIT:WORD, __OVRHOOK__:DWORD
	EXTRN	__OvrMemorySwap:WORD, __ExtStartAddress:DWORD, __ExtEndAddress:DWORD
	EXTRN	__EmsChecked:BYTE
	EXTRN	__ExtRec:WORD, __EmsRec:WORD
	EXTRN	__OvrCodeList:WORD, __OvrMinHeapSize:WORD
swapFlags	db	0
_OVRDATA_	ENDS

_DATA	SEGMENT
	EXTRN	__OvrSize:DWORD
_DATA	ENDS

	EXTRN	__INITEMS:FAR, __INITEMSPAGE:FAR, __INITEXT:FAR, __INITEXTMEM:FAR
	EXTRN	__OverlayHalt:FAR

; swapFlags
SWAP_EXT	equ	1	; _OvrInitExt has run
SWAP_EMS	equ	2	; _OvrInitEms has run

; the start of _EXTSEG_ and _EMSSEG_: memory that overlays are swapped to
swapArea	STRUC
swapStart	dd	?	; its first address (for EMS: counted from the handle's page 0)
swapEnd		dd	?	; the address after it
swapFree	dd	?	; where the next overlay goes
swapLoader	dw	?	; near procedure that reads an overlay back
swapFirst	dw	?	; the header of the oldest overlay in it (OVH_SWAP_NEXT)
swapArea	ENDS

PAGE_SIZE	equ	4000h	; an EMS page
MAP_4_PAGES	equ	4	; as many pages as the page frame holds

_OVRTEXT_	SEGMENT
	EXTRN	__ReadOvrDisk:NEAR, __EXTCOPY:NEAR
	ASSUME	CS:_OVRTEXT_, DS:_OVRGROUP_
	PUBLIC	__OvrInitEms, __OvrInitExt, __SwapOverlay

; int far cdecl _OvrInitEms(unsigned handle, unsigned first, unsigned pages): keeps overlays in EMS.
; handle 0 allocates `pages` pages, or when that is 0 as many as are free but for `first`. Else it uses
; `pages` pages of the handle, from `first` on. Never takes more than the program's overlays need.
; Returns 0, or -1 when there is no such memory or it is too small, or the memory manager's error.
emsHandle	equ	word ptr [bp+6]
firstPage	equ	word ptr [bp+8]
pages	equ	word ptr [bp+0Ah]
__OvrInitEms	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	test	byte ptr swapFlags, SWAP_EXT ; the overlays go to extended memory already
	jz	@@not_yet
@@fail:
	mov	ax, 0FFFFh
	jmp	@@done
@@not_yet:
	cmp	emsHandle, 0
	je	@@no_handle
	mov	cx, pages
	jcxz	@@fail
	cmp	cx, firstPage		; bug: as if `pages` were the page after the last, not a count
	jbe	@@fail
	or	__EmsChecked, 1		; EMS_PRESENT: trust that the handle's manager is there
	jmp	short @@have_pages
@@no_handle:
	call	__INITEMS
	or	ax, ax
	jz	@@fail
	mov	bx, firstPage
	cmp	bx, ax
	jae	@@fail
	sub	ax, bx			; what is left after `first` pages
	mov	cx, pages
	jcxz	@@use_all
	cmp	cx, ax
	jb	@@have_pages
@@use_all:
	mov	cx, ax
@@have_pages:
	mov	es, cs:__DGROUP
	mov	bx, PAGE_SIZE
	mov	ax, word ptr es:__OvrSize ; the pages all overlays need
	mov	dx, word ptr es:__OvrSize+2
	add	ax, PAGE_SIZE-1
	adc	dx, 0
	div	bx
	cmp	cx, ax
	jbe	@@enough
	mov	cx, ax
@@enough:
	cmp	cx, 4			; 4 pages, or all of the largest overlay, must fit
	jae	@@claim
	mov	ax, 400h		; paragraphs in a page
	mul	cx
	cmp	ax, __OvrMinHeapSize
	jae	@@claim
	jmp	@@fail
@@claim:
	push	emsHandle
	push	firstPage
	mov	pages, cx
	push	cx
	call	__INITEMSPAGE
	or	ax, ax
	jnz	@@done
	push	di
	mov	di, offset _OVRGROUP_:__EmsRec
	push	ds
	pop	es
	cld
	mov	ax, PAGE_SIZE		; swapStart. bug: a new handle has only `pages` pages, so a `first` above 0 runs past them
	mul	firstPage
	mov	bx, ax
	stosw
	mov	cx, dx
	mov	ax, dx
	stosw
	mov	ax, PAGE_SIZE		; swapEnd
	mul	pages
	add	ax, bx
	adc	dx, cx
	stosw
	mov	ax, dx
	stosw
	mov	ax, bx			; swapFree
	stosw
	mov	ax, cx
	stosw
	mov	__EmsRec.swapLoader, offset readFromEms
	mov	__EmsRec.swapFirst, 0
	mov	__OvrMemorySwap, 1
	or	byte ptr swapFlags, SWAP_EMS
	mov	__CALLEMSEXIT, offset __EXITEMS
	mov	__CALLEXTEMSSWAP, offset __SwapOverlay
	xor	ax, ax
	pop	di
@@done:
	pop	ds
	pop	bp
	ret
__OvrInitEms	ENDP

; writes the code of ES's overlay to EMS. Aborts the program if the memory manager fails.
swapToEms	PROC	NEAR
	mov	ax, _EMSSEG_
	call	takeSwapSpace
	jb	@@done			; never
	push	es
	push	ax
	push	bx
	push	cx
	push	dx
	mov	ax, 1			; tell the hook: an overlay is swapped out
	call	__OVRHOOK__
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	es
	mov	ax, bx			; BX = the page, DI = the offset in it
	mov	dx, cx
	mov	bx, PAGE_SIZE
	div	bx
	mov	bx, ax
	mov	di, dx
	mov	dx, __EmsHandle
	mov	ah, 47h			; save the page map
	int	67h
	shl	ah, 1			; an error has bit 7 set
	jb	@@fail
	mov	dx, es:[OVH_CODE_SIZE]
	xor	si, si
@@next_page:
	mov	cx, PAGE_SIZE
	sub	cx, di			; what fits in the page
	cmp	cx, dx
	jb	@@size
	mov	cx, dx
@@size:
	sub	dx, cx
	push	dx
	mov	dx, __EmsHandle
	mov	ax, 4400h		; map page BX at the start of the page frame
	int	67h
	pop	dx
	shl	ah, 1
	jb	@@restore_map
	push	ds
	push	es
	mov	ax, __EmsPageFrame
	mov	ds, es:[OVH_LOADED]
	mov	es, ax
	cld
	rep	movsb
	pop	es
	pop	ds
	inc	bx
	xor	di, di			; the next page from its start
	or	dx, dx
	jnz	@@next_page
	clc
@@restore_map:
	pushf
	mov	dx, __EmsHandle
	mov	ah, 48h
	int	67h
	popf
	jae	@@done
@@fail:
	jmp	__OverlayHalt
@@done:
	ret
swapToEms	ENDP

; reads the code of ES's overlay from EMS into the buffer: the overlay's OVH_LOADER.
readFromEms	PROC	NEAR
	mov	dx, __EmsHandle
	mov	ah, 47h			; save the page map
	int	67h
	shl	ah, 1
	jb	@@fail
	mov	ax, es:[OVH_SWAP_POS]
	mov	dx, es:[OVH_SWAP_POS+2]
	mov	bx, PAGE_SIZE
	div	bx			; BX = the page, SI = the offset in it
	mov	bx, ax
	mov	si, dx
	mov	dx, es:[OVH_CODE_SIZE]
	xor	di, di
@@next_page:
	mov	cx, PAGE_SIZE
	sub	cx, si
	cmp	cx, dx
	jb	@@size
	mov	cx, dx
@@size:
	sub	dx, cx
	push	dx
	mov	dx, __EmsHandle
	mov	ax, 4400h		; map the page
	int	67h
	pop	dx
	shl	ah, 1
	jb	@@restore_map
	push	ds
	push	es
	mov	ds, __EmsPageFrame
	mov	es, es:[OVH_LOADED]
	cld
	rep	movsb
	pop	es
	pop	ds
	inc	bx
	xor	si, si
	or	dx, dx
	jnz	@@next_page
@@restore_map:
	pushf
	mov	dx, __EmsHandle
	mov	ah, 48h
	int	67h
	popf
	jae	@@done
@@fail:
	jmp	__OverlayHalt
@@done:
	ret
readFromEms	ENDP

; int far cdecl _OvrInitExt(unsigned long start, unsigned long size): keeps overlays in extended
; memory from `start` on (or the first free address, when that is higher), `size` bytes of it (or all,
; when size is 0). Never takes more than the overlays need. Returns 0, or -1.
start	equ	word ptr [bp+6]
startHigh	equ	word ptr [bp+8]
areaSize	equ	word ptr [bp+0Ah]
areaSizeHigh	equ	word ptr [bp+0Ch]
claimed	equ	byte ptr [bp-2]		; 1 after the first claim
__OvrInitExt	PROC	FAR
	push	bp
	mov	bp, sp
	sub	sp, 2
	push	ds
	mov	ds, cs:__OVRGROUP
	push	si
	push	di
	test	byte ptr swapFlags, SWAP_EMS ; the overlays go to EMS already: do nothing
	jz	@@not_yet
	xor	ax, ax
	jmp	@@done
@@not_yet:
	mov	claimed, 0
	call	__INITEXT
	or	ax, dx
	jnz	@@limit
@@fail:
	mov	ax, 0FFFFh
	jmp	@@done
@@limit:
	mov	bx, start		; CX:BX = the start: not before the first free address
	mov	cx, startHigh
	cmp	cx, word ptr __ExtStartAddress+2
	jb	@@first_free
	ja	@@check_end
	cmp	bx, word ptr __ExtStartAddress
	jae	@@check_end
@@first_free:
	mov	cx, word ptr __ExtStartAddress+2
	mov	bx, word ptr __ExtStartAddress
@@check_end:
	cmp	cx, word ptr __ExtEndAddress+2
	ja	@@fail
	jb	@@start_ok
	cmp	bx, word ptr __ExtEndAddress
	ja	@@fail
@@start_ok:
	mov	start, bx
	mov	startHigh, cx
	mov	ax, word ptr __ExtEndAddress ; DX:AX = the size: all there is after the start
	mov	dx, word ptr __ExtEndAddress+2
	sub	ax, bx
	sbb	dx, cx
	mov	si, areaSize
	or	si, areaSizeHigh
	jz	@@size_known
	cmp	dx, areaSizeHigh
	jb	@@size_known
	ja	@@as_asked
	cmp	ax, word ptr __ExtEndAddress ; bug: compares with the end address, not with the size asked for
	jbe	@@size_known
@@as_asked:
	mov	ax, areaSize
	mov	dx, areaSizeHigh
@@size_known:
	mov	es, cs:__DGROUP		; not more than the overlays need
	cmp	dx, word ptr es:__OvrSize+2
	jb	@@have_size
	ja	@@as_needed
	cmp	ax, word ptr es:__OvrSize
	jbe	@@have_size
@@as_needed:
	mov	dx, word ptr es:__OvrSize+2
	mov	ax, word ptr es:__OvrSize
@@have_size:
	mov	areaSize, ax
	mov	areaSizeHigh, dx
	or	dx, dx
	jnz	@@claim
	push	ax
	shr	ax, 4			; the largest overlay must fit
	cmp	ax, __OvrMinHeapSize
	pop	ax
	jae	@@claim
	jmp	@@fail
@@claim:
	push	cx			; __INITEXTMEM's arguments
	push	bx
	push	dx
	push	ax
	mov	di, offset _OVRGROUP_:__ExtRec
	push	ds
	pop	es
	cld
	push	ax
	mov	ax, bx
	stosw				; swapStart
	mov	ax, cx
	stosw
	pop	ax
	add	ax, bx			; swapEnd
	adc	dx, cx
	stosw
	mov	ax, dx
	stosw
	mov	ax, bx
	stosw				; swapFree
	mov	ax, cx
	stosw
	call	__INITEXTMEM
	or	ax, ax
	jnz	@@done
	cmp	claimed, 0		; the claim may have moved the start: once more with that
	jne	@@claimed
	inc	claimed
	jmp	@@limit
@@claimed:
	mov	__ExtRec.swapLoader, offset readFromExt
	mov	__ExtRec.swapFirst, 0
	mov	__OvrMemorySwap, 1
	or	byte ptr swapFlags, SWAP_EXT
	mov	__CALLEXTEXIT, offset __EXITEXT
	mov	__CALLEXTEMSSWAP, offset __SwapOverlay
	xor	ax, ax
@@done:
	pop	di
	pop	si
	pop	ds
	mov	sp, bp
	pop	bp
	ret
__OvrInitExt	ENDP

; writes the code of ES's overlay to extended memory. Aborts the program if the copy fails.
swapToExt	PROC	NEAR
	mov	ax, _EXTSEG_
	call	takeSwapSpace
	jb	@@done
	push	es
	push	ax			; tell the hook: an overlay is swapped out
	push	bx
	push	cx
	push	dx
	mov	ax, 1
	call	__OVRHOOK__
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	es
	push	cx
	mov	ax, es:[OVH_LOADED]	; DX:AX = the code's linear address
	mov	dx, 10h
	mul	dx
	pop	cx
	call	__EXTCOPY
	jae	@@done
	jmp	__OverlayHalt
@@done:
	ret
swapToExt	ENDP

; reads the code of ES's overlay from extended memory: its OVH_LOADER.
readFromExt	PROC	NEAR
	call	evenCodeSize
	mov	ax, es:[OVH_LOADED]
	mov	dx, 10h
	mul	dx
	mov	bx, ax			; to the buffer
	mov	cx, dx
	mov	ax, es:[OVH_SWAP_POS]
	mov	dx, es:[OVH_SWAP_POS+2]
	call	__EXTCOPY
	jae	@@done
	jmp	__OverlayHalt
@@done:
	ret
readFromExt	ENDP

; DI:SI = the bytes of ES's code, rounded up to an even number.
evenCodeSize	PROC	NEAR
	mov	si, es:[OVH_CODE_SIZE]
	inc	si
	and	si, 0FFFEh
	xor	di, di
	ret
evenCodeSize	ENDP

; finds room for ES's overlay in the area whose segment is AX. An overlay whose place is overwritten is
; read from the file from now on. Returns CX:BX = the address and DI:SI = the size, or the carry set
; when there is nothing to do, which does not happen here.
takeSwapSpace	PROC	NEAR
	push	ds
	mov	ds, ax
	push	bp
	push	es
	mov	ax, word ptr ds:[swapEnd] ; is there room up to the end?
	mov	bx, word ptr ds:[swapFree]
	sub	ax, bx
	push	ax
	mov	dx, word ptr ds:[swapEnd+2]
	mov	cx, word ptr ds:[swapFree+2]
	sbb	dx, cx
	push	dx
	call	evenCodeSize
	sub	ax, si
	sbb	dx, di
	jae	@@fits
	pop	di			; no: BX:CX, DI:SI = the space up to the end
	pop	si
	mov	bp, ds:[swapLoader]	; the overlays there stay readable from this memory
	call	setLoaders
	or	ax, ax
	jz	@@from_start
	mov	es, ax			; and move from the front of the list to its end
	mov	dx, ds:[swapFirst]
	mov	ax, es:[OVH_SWAP_NEXT]
	mov	ds:[swapFirst], ax
	mov	word ptr es:[OVH_SWAP_NEXT], 0
	call	lastOfList
	mov	es:[OVH_SWAP_NEXT], dx
@@from_start:
	mov	bx, word ptr ds:[swapStart]
	mov	word ptr ds:[swapFree], bx
	mov	cx, word ptr ds:[swapStart+2]
	mov	word ptr ds:[swapFree+2], cx
	pop	es
	push	es
	call	evenCodeSize
	jmp	short @@take
@@fits:
	add	sp, 4
@@take:
	mov	bp, offset __ReadOvrDisk ; the overlays whose space is taken: from the file
	call	setLoaders
	or	ax, ax
	jz	@@place
	mov	es, ax			; they leave the list
	mov	ax, es:[OVH_SWAP_NEXT]
	mov	ds:[swapFirst], ax
@@place:
	pop	es
	pop	bp
	add	word ptr ds:[swapFree], si
	adc	word ptr ds:[swapFree+2], di
	mov	es:[OVH_SWAP_POS], bx	; where the code goes
	mov	es:[OVH_SWAP_POS+2], cx
	mov	ax, ds:[swapLoader]
	mov	es:[OVH_LOADER], ax
	mov	dx, es			; at the end of the list
	call	lastOfList
	mov	es:[OVH_SWAP_NEXT], dx
	mov	es, dx
	mov	es:[OVH_SWAP_NEXT], ax
	clc
	pop	ds
	ret
takeSwapSpace	ENDP

; sets the loader to BP for the overlays at the front of the swap area DS's list that have their code
; within DI:SI bytes of CX:BX. Returns AX = the last such overlay, or 0.
setLoaders	PROC	NEAR
	push	ds
	xor	ax, ax
	mov	es, ax
	jmp	short @@next
@@overlay:
	mov	ds, ax
	mov	ax, ds:[OVH_SWAP_POS]
	sub	ax, bx
	mov	dx, ds:[OVH_SWAP_POS+2]
	sbb	dx, cx
	jb	@@done
	sub	ax, si
	sbb	dx, di
	jae	@@done
	mov	ds:[OVH_LOADER], bp
	mov	ax, ds
	mov	es, ax
@@next:
	mov	ax, ds:[OVH_SWAP_NEXT]
	or	ax, ax
	jnz	@@overlay
@@done:
	mov	ax, es
	pop	ds
	ret
setLoaders	ENDP

; ES = the last overlay on the list that starts at DS (the swap area itself when it is empty); AX = 0.
lastOfList	PROC	NEAR
	mov	ax, ds
@@next:
	mov	es, ax
	mov	ax, es:[OVH_SWAP_NEXT]
	or	ax, ax
	jnz	@@next
	ret
lastOfList	ENDP

; writes ES's overlay, which is leaving the buffer, to extended memory or else to EMS.
__SwapOverlay	PROC	NEAR
	test	byte ptr swapFlags, SWAP_EXT
	jz	@@no_ext
	call	swapToExt
	ret
@@no_ext:
	test	byte ptr swapFlags, SWAP_EMS
	jz	@@done
	call	swapToEms
@@done:
	ret
__SwapOverlay	ENDP
_OVRTEXT_	ENDS
	END
