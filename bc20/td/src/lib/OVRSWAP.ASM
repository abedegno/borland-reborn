; /* target: seg002 */
; /* td bc30: seg002 */
; /* tprof: seg002 */
; /* tprof bc30: seg002 */
; /* opts: /ml */
; OVRSWAP.ASM: keeps the code of overlays that leave the buffer in expanded or extended memory, from which
; it comes back faster than from the disk. The memory is used round and round: writing an overlay takes
; the space of the oldest ones, whose code is then read from the file again.
	LOCALS

	INCLUDE	OVRDEFS.INC

	EXTRN	__INITEMS:FAR, __INITEMSPAGE:FAR, __INITEXT:FAR, __INITEXTMEM:FAR
_DATA	SEGMENT
	EXTRN	__OvrSize:DWORD
_DATA	ENDS
_OVRDATA_	SEGMENT
	EXTRN	__EmsHandle:WORD, __EmsPageFrame:WORD, __EmsStart:DWORD
	EXTRN	__ExtStartAddress:DWORD, __ExtEndAddress:DWORD, __OVRHOOK__:DWORD
_OVRDATA_	ENDS
_STUB_	SEGMENT
	EXTRN	__OvrMemorySwap:WORD
_STUB_	ENDS
_EXTSEG_	SEGMENT
	EXTRN	__ExtRec:WORD
_EXTSEG_	ENDS
_EMSSEG_	SEGMENT
	EXTRN	__EmsRec:WORD
_EMSSEG_	ENDS
_OVRTEXT_	SEGMENT
	EXTRN	__OVRGROUP:WORD, __DGROUP:WORD
	EXTRN	__ReadOvrDisk:NEAR, __EXTCOPY:NEAR, segmentToLinear:NEAR
_OVRTEXT_	ENDS

_OVRDATA_	SEGMENT
swapFlags	db	0
_OVRDATA_	ENDS

_OVRTEXT_	SEGMENT
	ASSUME	CS:_OVRTEXT_, DS:_OVRGROUP_
	PUBLIC	__SwapOverlay
	PUBLIC	_OVRINITEMS, __OvrInitExt

; int far pascal _OvrInitEms(unsigned handle, unsigned first, unsigned pages): keeps overlays in EMS.
; handle 0 allocates `pages` pages, but not more than are free. Else it uses `pages` pages of the handle, from `first` on.
; Never takes more than the program's overlays need. Returns 0 when it worked or when there is no such memory, or the memory
; manager's error. bug (read, not run): ends in ret, not ret 6, though main() of MAIN.C leaves the arguments to it. There it
; only makes main pop wrong values for SI and DI.
emsPages	equ	word ptr [bp+6]
emsFirst	equ	word ptr [bp+8]
emsHandle	equ	word ptr [bp+0Ah]
_OVRINITEMS	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	cmp	emsHandle, 0
	mov	ax, emsPages
	jne	@@have_pages
	call	far ptr __INITEMS
	or	ax, ax
	jz	@@done
	cmp	ax, emsPages
	jb	@@have_pages
	mov	ax, emsPages
@@have_pages:
	mov	bx, PAGE_SIZE
	mul	bx
	mov	es, cs:__DGROUP		; not more than all overlays need
	cmp	dx, word ptr es:__OvrSize+2
	jb	@@enough
	ja	@@as_needed
	cmp	ax, word ptr es:__OvrSize
	jb	@@enough
@@as_needed:
	mov	dx, word ptr es:__OvrSize+2
	mov	ax, word ptr es:__OvrSize
	add	ax, PAGE_SIZE-1
	adc	dx, 0
@@enough:
	div	bx
	push	emsHandle
	push	emsFirst
	push	ax
	call	far ptr __INITEMSPAGE
	or	ax, ax
	jnz	@@done
	push	si
	push	di
	mov	si, offset _OVRGROUP_:__EmsStart
	mov	di, offset _OVRGROUP_:__EmsRec
	push	ds
	pop	es
	cld
	lodsw				; swapStart
	mov	cx, ax
	stosw
	lodsw
	mov	dx, ax
	stosw
	lodsw				; swapEnd
	stosw
	lodsw
	stosw
	mov	ax, cx			; swapFree
	stosw
	mov	ax, dx
	stosw
	mov	__EmsRec.swapLoader, offset readFromEms
	mov	__EmsRec.swapFirst, 0
	mov	__OvrMemorySwap, 1
	or	swapFlags, SWAP_EMS
	xor	ax, ax
	pop	di
	pop	si
@@done:
	pop	ds
	pop	bp
	ret
_OVRINITEMS	ENDP

; writes the code of ES's overlay to EMS.
; bug (read, not run): an error of the memory manager is not noticed. takeSwapSpace has already set the overlay's loader to
; readFromEms, so bad code comes back.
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
	shl	ah, 1			; an error has bit 7 set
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
@@restore_map:
	pushf
	mov	dx, __EmsHandle
	mov	ah, 48h
	int	67h
	popf
@@done:
	ret
swapToEms	ENDP

; reads the code of ES's overlay from EMS into the buffer: the overlay's OVH_LOADER. Returns the carry set
; on an error.
readFromEms	PROC	NEAR
	mov	dx, __EmsHandle
	mov	ah, 47h			; save the page map
	int	67h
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
	ret
readFromEms	ENDP

; int far cdecl _OvrInitExt(unsigned long size, unsigned long start): keeps overlays in extended memory
; from `start` on (the first free address when it is 0), `size` bytes of it (all when size is 0). Never
; takes more than the overlays need. Returns 0, or something else when there is no such memory or `start`
; is not in it. Turbo Debugger does not call it.
; bug (read, not run): does not see that `start` leaves less than the size.
extSize		equ	word ptr [bp+6]
extSizeHigh	equ	word ptr [bp+8]
extStart	equ	word ptr [bp+0Ah]
extStartHigh	equ	word ptr [bp+0Ch]
__OvrInitExt	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	push	si
	push	di
	call	far ptr __INITEXT
	mov	bx, ax
	or	bx, dx
	jnz	@@found
@@fail:
	jmp	@@done
@@found:
	mov	bx, extStart		; CX:BX = the start
	mov	cx, extStartHigh
	mov	si, bx
	or	si, cx
	jnz	@@check_start
	mov	cx, word ptr __ExtStartAddress+2
	mov	bx, word ptr __ExtStartAddress
@@check_start:
	cmp	cx, word ptr __ExtStartAddress+2
	jb	@@fail
	ja	@@check_end
	cmp	bx, word ptr __ExtStartAddress
	jb	@@fail
@@check_end:
	cmp	cx, word ptr __ExtEndAddress+2
	ja	@@fail
	jb	@@start_ok
	cmp	bx, word ptr __ExtEndAddress
	ja	@@fail
@@start_ok:
	mov	si, extSize		; DX:AX = the size
	or	si, extSizeHigh
	jz	@@size_known
	mov	dx, extSizeHigh
	mov	ax, extSize
@@size_known:
	mov	es, cs:__DGROUP		; not more than the overlays need
	cmp	dx, word ptr es:__OvrSize+2
	jb	@@have_size
	ja	@@as_needed
	cmp	ax, word ptr es:__OvrSize
	jb	@@have_size
@@as_needed:
	mov	dx, word ptr es:__OvrSize+2
	mov	ax, word ptr es:__OvrSize
@@have_size:
	push	extStartHigh		; bug (read, not run): as it was given; __INITEXTMEM takes 0 as "the first free"
	push	extStart
	push	dx
	push	ax
	call	far ptr __INITEXTMEM
	or	ax, ax
	jnz	@@done
	mov	si, offset _OVRGROUP_:__ExtStartAddress
	mov	di, offset _OVRGROUP_:__ExtRec
	push	ds
	pop	es
	cld
	lodsw				; swapStart
	mov	cx, ax
	stosw
	lodsw
	mov	dx, ax
	stosw
	lodsw				; swapEnd
	stosw
	lodsw
	stosw
	mov	ax, cx			; swapFree
	stosw
	mov	ax, dx
	stosw
	mov	__ExtRec.swapLoader, offset readFromExt
	mov	__ExtRec.swapFirst, 0
	mov	__OvrMemorySwap, 1
	or	swapFlags, SWAP_EXT
	xor	ax, ax
@@done:
	pop	di
	pop	si
	pop	ds
	pop	bp
	ret
__OvrInitExt	ENDP

; writes the code of ES's overlay to extended memory.
swapToExt	PROC	NEAR
	mov	ax, _EXTSEG_
	call	takeSwapSpace
	jb	@@done			; never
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
	mov	ax, es:[OVH_LOADED]
	call	segmentToLinear
	pop	cx			; which segmentToLinear changes
	call	__EXTCOPY
@@done:
	ret
swapToExt	ENDP

; reads the code of ES's overlay from extended memory: its OVH_LOADER.
readFromExt	PROC	NEAR
	call	evenCodeSize
	mov	ax, es:[OVH_LOADED]
	call	segmentToLinear
	mov	bx, ax			; to the buffer
	mov	cx, dx
	mov	ax, es:[OVH_SWAP_POS]
	mov	dx, es:[OVH_SWAP_POS+2]
	call	__EXTCOPY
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
; read from the file from now on. Returns CX:BX = the address and DI:SI = the size, and the carry clear.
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
	call	evenCodeSize		; bug (read, not run): ES is not our overlay any more but the last one passed, or 0, so
					; this is another one's size. The released version gets ES back first
	jmp	short @@take
@@fits:
	add	sp, 4
@@take:
	mov	bp, offset __ReadOvrDisk	; the overlays whose space is taken: from the file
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
	test	swapFlags, SWAP_EXT
	jz	@@no_ext
	call	swapToExt
	ret
@@no_ext:
	test	swapFlags, SWAP_EMS
	jz	@@done
	call	swapToEms
@@done:
	ret
__SwapOverlay	ENDP
_OVRTEXT_	ENDS
	END
