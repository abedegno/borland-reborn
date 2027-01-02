; /* target: seg108 */
; /* place: SELECTOR_TEXT seg108:0004 */
; /* opts: /mu */
; /* in 3.0: 74 at 12AA */
; SELECTOR.ASM: how the screen library reaches memory at a fixed address. In protected mode, under a DOS extender, it
; needs a selector; otherwise the paragraph is the segment. haveExtended decides: 0 in real mode, and so always in BC.EXE
; of 2.0. In 3.0 the extender keeps one selector for each paragraph, so that it knows no size and nothing is given back.
;
; unsigned selectorOf(unsigned paragraph, unsigned size)
; void freeSelector(unsigned selector)

ifdef	BC30
	include	EXTENDER.INC
endif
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
ifndef	BC30
	mov	ax, paragraph
endif
	cmp	haveExtended, 0
	je	@@real
ifdef	BC30
	mov	ax, EXTENDER_CALLS
	mov	bx, EXT_SELECTOR
	mov	dx, paragraph
	int	EXTENDER_INT
	cmp	cx, 0
	je	@@have
	int	3
@@have:
	mov	ax, dx
else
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
endif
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
ifdef	BC30
	jmp	@@done
endif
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
