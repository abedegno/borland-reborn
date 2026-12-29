; /* target: seg046 */
; /* place: CODE2 seg046:0001 */
; /* opts: /mu */
; OVRSIZES.ASM: two sizes of overlays from the headers that TLINK makes, for the limits of the heap
; (CALLLINK.C, MEMORY.C), and an end of the program that nothing calls
OVH_CODE_SIZE	equ	8		; in a header: bytes of code
OVH_NEXT	equ	12h		; the segment of the next header, or 0

_OVRDATA_	segment	para public 'OVRINFO'
	extrn	__OVRFIRST__:word
_OVRDATA_	ends
_OVRGROUP_	group	_OVRDATA_
	extrn	OVR_SHUTDOWN:far
	extrn	STARTLINKER:far

CODE2	segment	byte public 'CODE'
	assume	cs:CODE2
	public	linkerSize, largestOverlay

quit	proc	far
	inc	bp
	push	bp
	mov	bp, sp
	call	far ptr OVR_SHUTDOWN
	mov	ax, 4C01h
	int	21h
quit	endp

; unsigned linkerSize(void): the bytes of the linker's overlay
linkerSize	proc	far
	push	bp
	mov	bp, sp
	mov	ax, seg STARTLINKER
	mov	es, ax
	mov	ax, es:[OVH_CODE_SIZE]
	pop	bp
	ret
linkerSize	endp

; unsigned largestOverlay(void): the bytes of the largest of the others
largestOverlay	proc	far
	push	bp
	mov	bp, sp
	mov	ax, seg __OVRFIRST__
	mov	bx, offset _OVRGROUP_:__OVRFIRST__
	mov	es, ax
	mov	ax, es:[bx]
	add	ax, 1			; behind firstHeader (OVRDATA.ASM)
	mov	dx, seg STARTLINKER
	xor	bx, bx
	xor	cx, cx
@@next:
	mov	es, ax
	cmp	dx, ax
	je	@@skip
	cmp	es:[bx+OVH_CODE_SIZE], cx
	jbe	@@skip
	mov	cx, es:[bx+OVH_CODE_SIZE]
@@skip:
	mov	ax, es:[bx+OVH_NEXT]
	or	ax, ax
	jne	@@next
	mov	ax, cx
	pop	bp
	ret
largestOverlay	endp
CODE2	ends
	end
