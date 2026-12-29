; /* target: seg000 */
; /* place: CODE1 seg000:03E9 */
; /* opts: /ml */
; OVRHALT.ASM: what the overlay manager does when it cannot go on.  In OVERLAY.LIB this is the modules OVRHP, the return, and OVRHALT, whose
; message, handle and exit code are the same.  bcc/src/driver/C0.ASM has these lines behind its own.
DGROUP	group	_DATA, _BSS
_DATA	segment	word public 'DATA'
	extrn	HEAP_HOOK_CALLSITE:dword
	extrn	HEAP_STATUS:word
_DATA	ends
_BSS	segment	word public 'BSS'
_BSS	ends
	extrn	C0_TERMINATE:far

CODE1	segment	byte public 'CODE'
	assume	cs:CODE1
	public	__FAR_RETURN, _abort
__FAR_RETURN	label	far
	retf				; the overlay manager's hook when nobody has set one
	int	40h			; (nothing comes here)
	retf
message	db	'Runtime overlay error', 13, 10
MESSAGE_SIZE	equ	$ - message

; _abort: AX is the error, for HEAP_STATUS and the heap's hook
_abort	label	far
	mov	bx, DGROUP
	mov	ds, bx
	assume	ds:DGROUP
	mov	ds:HEAP_STATUS, ax
	mov	bx, 2
	push	bx
	push	ax
	call	dword ptr ds:HEAP_HOOK_CALLSITE
	mov	cx, MESSAGE_SIZE
	mov	dx, offset message
	push	cs
	pop	ds
	mov	ah, 40h			; write
	mov	bx, 2			; to stderr
	int	21h
	mov	ax, 4
	push	ax
	mov	ax, DGROUP
	mov	ds, ax
	nosmart
	call	far ptr C0_TERMINATE
	smart
CODE1	ends
	end
