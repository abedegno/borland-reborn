; /* in 3.0: 46 at 0000 */
; /* opts in 3.0: /ml */
; OVRHEAP.ASM: what 3.0 has in the place of the overlay manager. The DOS extender loads and swaps the segments, so the
; functions here only ask its heap (YOMCLNT.ASM) about the segment of an address. Those that have no use any more are still
; there; nothing calls them (2.0's: bc20/bc/src/overlay).
;
; IMAGE is the far address of an overlay that holds data.
		.286p
		locals
OVH_CODE_SIZE	equ	8		; in the first segment of the linker: bytes of code
IMAGE_FLAGS	equ	1Eh		; a word of an image (meaning inferred from setting bit 1)

_DATA		segment	word public 'DATA'
		extrn	EXTENDER_MODE:byte	; C0.ASM: what to add to a selector of code for one that can be written
_DATA		ends

		extrn	STARTLINKER:far
		extrn	HEAP_BLOCK_OF_SEGMENT:far	; the handle of a segment's block: its far address, or 0
		extrn	HEAPBLOCKSIZE:far, SETBLOCKSIZE:far, LOADBLOCK:far, SWAPBLOCK:far, UNSWAPBLOCK:far
		extrn	BLOCKSIZE:far, HANDLEADDRESS:far	; HANDLES.ASM

OVRHEAP_TEXT	segment	byte public 'CODE'
		assume	cs:OVRHEAP_TEXT, ds:_DATA
		public	LINKERSIZE, OVR_DATA_ADDRESS, IMAGESIZE, OVR_NEW_DATA, OVR_ENSURE_IMAGE_LOADED
		public	OVR_KEEP_IN_MEMORY, OVR_LET_SWAP

quit		proc	far
		inc	bp
		push	bp
		mov	bp, sp
		mov	ax, 4C01h
		int	21h
quit		endp

; unsigned linkerSize(void): the bytes of the linker's code
LINKERSIZE	proc	far
		push	bp
		mov	bp, sp
		mov	ax, seg STARTLINKER
		mov	es, ax
		mov	ax, es:[OVH_CODE_SIZE]
		pop	bp
		ret
LINKERSIZE	endp

; largestOverlay() in 2.0
largestOverlay	proc	far
		push	bp
		mov	bp, sp
		pop	bp
		ret
largestOverlay	endp

; void far *OVR_DATA_ADDRESS(void far *image): where it is now
OVR_DATA_ADDRESS proc	far
		push	bp
		mov	bp, sp
		push	es
		push	bx
		push	word ptr [bp+8]
		call	HEAP_BLOCK_OF_SEGMENT
		mov	es, dx
		mov	bx, ax
		mov	dx, es:[bx]
		mov	ax, [bp+6]
		pop	bx
		pop	es
		pop	bp
		ret	4
OVR_DATA_ADDRESS endp

; long imageSize(void far *image): its bytes, 0 when it is none of the heap's
IMAGESIZE	proc	far
		push	bp
		mov	bp, sp
		push	es
		push	bx
		push	word ptr [bp+8]
		call	HEAP_BLOCK_OF_SEGMENT
		mov	cx, dx
		or	cx, ax
		jz	@@none
		push	dx
		push	ax
		call	HEAPBLOCKSIZE
		xor	dx, dx
		pop	bx
		pop	es
		pop	bp
		ret	4
@@none:		xor	ax, ax
		xor	dx, dx
		pop	bx
		pop	es
		pop	bp
		ret	4
		pop	bx			; never reached
		pop	es
		pop	bp
		ret	4
IMAGESIZE	endp

; void far *OVR_NEW_DATA(void far *image, unsigned size): gives it another size.
; The handle is pushed twice, once to have it back after the call.
; bug (read, not run): when that fails the handle stays on the stack, and the function returns to a wrong address
OVR_NEW_DATA	proc	far
		push	bp
		mov	bp, sp
		push	word ptr [bp+0Ah]
		call	HEAP_BLOCK_OF_SEGMENT
		mov	cx, dx
		or	cx, ax
		jz	@@leave
		push	dx
		push	ax
		push	dx
		push	ax
		push	word ptr [bp+6]
		call	SETBLOCKSIZE
		or	ax, ax
		jnz	@@leave
		pop	bx
		pop	es
		mov	dx, es:[bx]
		mov	ax, [bp+8]
		pop	bp
		ret	6
@@leave:	pop	bp
		ret	6
OVR_NEW_DATA	endp

; unsigned imageFlags(void far *image)
imageFlags	proc	far
		push	bp
		mov	bp, sp
		push	es
		les	bx, [bp+6]
		mov	ax, es:[IMAGE_FLAGS]
		pop	es
		pop	bp
		ret	4
imageFlags	endp

; void setImageFlags(void far *image, unsigned flags)
setImageFlags	proc	far
		push	bp
		mov	bp, sp
		push	bx
		les	bx, [bp+8]
		mov	ax, [bp+6]
		push	bx
		push	es
		mov	bx, es
		add	bl, EXTENDER_MODE
		mov	es, bx
		mov	es:[IMAGE_FLAGS], ax
		pop	es
		pop	bx
		pop	bx
		pop	bp
		ret	6
setImageFlags	endp

; void far *OVR_ENSURE_IMAGE_LOADED(void far *image): loads it if it is swapped out; stops the program when that fails
OVR_ENSURE_IMAGE_LOADED proc	far
		push	bp
		mov	bp, sp
		push	bx
		push	cx
		push	es
		push	word ptr [bp+8]
		call	HEAP_BLOCK_OF_SEGMENT
		mov	cx, dx
		or	cx, ax
		jz	@@none
		push	dx
		push	ax
		push	dx
		push	ax
		call	LOADBLOCK
		or	ax, ax
		jnz	@@failed
		pop	bx
		pop	es
		mov	dx, es:[bx]
		mov	ax, [bp+6]
		pop	es
		pop	cx
		pop	bx
		pop	bp
		ret	4
@@none:		mov	ax, [bp+6]
		mov	dx, [bp+8]
		pop	es
		pop	cx
		pop	bx
		pop	bp
		ret	4
		jmp	@@failed		; never reached
@@failed:	int	3
		int	0
OVR_ENSURE_IMAGE_LOADED endp

; void OVR_KEEP_IN_MEMORY(void far *image)
OVR_KEEP_IN_MEMORY proc	far
		push	bp
		mov	bp, sp
		push	bx
		push	cx
		push	es
		push	word ptr [bp+8]
		call	HEAP_BLOCK_OF_SEGMENT
		mov	cx, dx
		or	cx, ax
		jz	@@leave
		push	dx
		push	ax
		call	UNSWAPBLOCK
@@leave:	pop	es
		pop	cx
		pop	bx
		pop	bp
		ret	4
OVR_KEEP_IN_MEMORY endp

; void OVR_LET_SWAP(void far *image)
OVR_LET_SWAP	proc	far
		push	bp
		mov	bp, sp
		push	bx
		push	cx
		push	es
		push	word ptr [bp+8]
		call	HEAP_BLOCK_OF_SEGMENT
		mov	cx, dx
		or	cx, ax
		jz	@@leave
		push	dx
		push	ax
		call	SWAPBLOCK
@@leave:	pop	es
		pop	cx
		pop	bx
		pop	bp
		ret	4
OVR_LET_SWAP	endp

; fillImage(void far *image, unsigned handle, unsigned): gives the image the size and the bytes of the block HANDLE
IMAGE		=	0Ah
HANDLE		=	8
SIZE_		=	-2
fillImage	proc	far
		push	bp
		mov	bp, sp
		sub	sp, 2
		push	bx
		push	cx
		push	si
		push	di
		push	ds
		mov	bx, [bp+HANDLE]
		push	bx			; for HANDLEADDRESS
		push	bx
		mov	bx, [bp+6]
		call	BLOCKSIZE
		les	bx, [bp+IMAGE]
		mov	[bp+SIZE_], ax
		push	es			; for the four calls
		push	bx
		push	es
		push	bx
		push	es
		push	bx
		push	es
		push	bx
		call	imageFlags
		or	ax, 2
		push	ax
		call	setImageFlags
		push	word ptr [bp+SIZE_]
		call	OVR_NEW_DATA
		call	OVR_ENSURE_IMAGE_LOADED
		mov	[bp+IMAGE], ax
		mov	[bp+IMAGE+2], dx
		call	HANDLEADDRESS
		mov	ds, dx
		mov	si, ax
		les	di, [bp+IMAGE]
		mov	cx, [bp+SIZE_]
		cld
		rep movsb
		pop	ds
		pop	di
		pop	si
		pop	cx
		pop	bx
		mov	sp, bp
		pop	bp
		ret	8
fillImage	endp
OVRHEAP_TEXT	ends
		end
