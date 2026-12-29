	.286p
	locals
	include	SEGMENTS.INC

	extrn	FIRST_CALL:byte
	public	ENTRY_PTR

DRV_START	segment byte public 'CODE'
	assume	cs:DRV_START
; DRV_START:0, the driver's far entry (the one a client calls): a jump through the far pointer
; ENTRY_PTR (DRV_START:5), which first leads to FIRST_CALL (M1) and, once the driver has started, is patched to
; DRIVER_HEADER:SVC_ENTRY. This module exists so that the pointer's fixup comes first in TLINK's
; relocation order.
	jmp	dword ptr cs:ENTRY_PTR
ENTRY_PTR	dd	FIRST_CALL	; the pointer the jump goes through (M1's FIRST_CALL patches it)
DRV_START	ends
	end
