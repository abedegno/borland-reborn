; segment: 17 at 0000
; in BCC: 2 at 051A
; opts: /ml
; LOCKSEG.ASM: void far *far pascal LOCK_SEGMENT(void far *address): the DOS extender brings the segment into memory and
; keeps it there. Returns the address.
		.286p
BOSS_SERVICE	equ	0FB42h		; INT 2Fh, the DOS extender
LOCK_IT		equ	19h
NOT_MOVABLE	equ	-9		; it always stays where it is

LOCK_TEXT	segment	word public 'CODE'
		assume	cs:LOCK_TEXT
		public	LOCK_SEGMENT
LOCK_SEGMENT	proc	far
		push	bp
		mov	bp, sp
		push	bx
		push	cx
		push	es
		mov	cx, [bp+8]
		mov	ax, BOSS_SERVICE
		mov	bx, LOCK_IT
		int	2Fh
		cmp	dx, NOT_MOVABLE
		je	not_needed
		cmp	dx, 0
		jne	failed
		mov	dx, cx
		mov	ax, [bp+6]
		pop	es
		pop	cx
		pop	bx
		pop	bp
		ret	4
not_needed:	mov	dx, [bp+8]
		mov	ax, [bp+6]
		pop	es
		pop	cx
		pop	bx
		pop	bp
		ret	4
failed:		int	3			; for a debugger
		int	0
LOCK_SEGMENT	endp
LOCK_TEXT	ends
		end
