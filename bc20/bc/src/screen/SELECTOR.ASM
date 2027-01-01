; /* target: seg108 */
; /* place: SELECTOR_TEXT seg108:0004 */
; /* opts: /mu */
; /* in 3.0: 74 at 12D2 */
; SELECTOR.ASM: how the screen library reaches memory at a fixed address. In protected mode, under a DOS extender, it
; needs a selector; otherwise the paragraph is the segment. haveExtended decides: 0 in real mode, and so always in BC.EXE
;
; unsigned selectorOf(unsigned paragraph, unsigned size)
; void freeSelector(unsigned selector)

DOS_SELECTOR	equ	0e803h		; of the extender: a selector for CX:DX bytes at SI:BX
DOS_FREE	equ	4900h

DGROUP	group	_DATA
_DATA	segment	word public 'DATA'
	extrn	haveExtended:byte
_DATA	ends

SELECTOR_TEXT	segment	byte public 'code'
	assume	cs:SELECTOR_TEXT, ds:DGROUP
	public	selectorOf, freeSelector

paragraph	equ	<word ptr [bp+8]>
bytes		equ	<word ptr [bp+6]>
selector	equ	<word ptr [bp+6]>

selectorOf	proc	far
	push	bp
	mov	bp, sp
	mov	ax, paragraph
	cmp	haveExtended, 0
	je	@@real
	push	di
	push	si
	mov	dx, 16
	mul	dx
	mov	si, dx
	mov	bx, ax
	mov	dx, bytes
	xor	cx, cx
	mov	ax, DOS_SELECTOR
	int	21h
	jnc	@@have
	int	3
@@have:
	pop	si
	pop	di
	pop	bp
	ret	4
@@real:
	mov	ax, paragraph
	pop	bp
	ret	4
selectorOf	endp

freeSelector	proc	far
	push	bp
	mov	bp, sp
	cmp	haveExtended, 0
	je	@@done
	mov	es, selector
	mov	ax, DOS_FREE
	int	21h
	jnc	@@done
	int	3
@@done:
	pop	bp
	ret	2
freeSelector	endp

SELECTOR_TEXT	ends
	end
