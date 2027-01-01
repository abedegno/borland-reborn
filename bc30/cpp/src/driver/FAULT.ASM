; segment: 3 at 0000
; in BCC: 7 at 0000
; opts: /ml /o
; FAULT.ASM: CPP ends with a message, not in the DOS extender's own way, after a general protection fault. The fault's
; handler is read and set with functions 21h and 22h of the extender on interrupt 2Fh; they return 0 in dx when they worked.
		.286p
EXTENDER	equ	0FB42h
GET_HANDLER	equ	21h
SET_HANDLER	equ	22h
GP_FAULT	equ	0Dh		; the exception's number

DGROUP		group	FAULT_DATA
FAULT_DATA	segment	para public 'DATA'
old_segment	dw	0		; the extender's own handler
old_offset	dw	0
FAULT_DATA	ends

		extrn	_gpfault:far

FAULT_CODE	segment	word public 'CODE'
		assume	cs:FAULT_CODE, ds:DGROUP
		public	_hook_fault, _restore_fault

; void far hook_fault(void); si is not kept; the carry flag is set when it did not work
_hook_fault	proc	far
		mov	ax, EXTENDER
		mov	bx, GET_HANDLER
		mov	cx, GP_FAULT
		int	2Fh
		cmp	dx, 0
		je	hf_got
		jmp	hf_no_get
hf_got:		mov	old_segment, ax
		mov	old_offset, bx
		mov	ax, EXTENDER
		mov	bx, SET_HANDLER
		mov	cx, GP_FAULT
		mov	si, cs
		mov	dx, offset fault
		int	2Fh
		cmp	dx, 0
		jne	hf_no_set
		clc
		ret
hf_no_get:	stc
		ret
hf_no_set:	cmp	dx, 4
		jne	hf_other
		stc
		ret
hf_other:	stc
		ret
_hook_fault	endp

; the handler: gpfault() of MAIN.C does not come back
fault		proc	far
		push	ds
		push	ax
		mov	ax, seg FAULT_DATA
		mov	ds, ax
		mov	ax, ss
		mov	ax, sp
		call	_gpfault
		mov	ax, 4C33h
		int	21h
fault		endp

; void far restore_fault(void)
_restore_fault	proc	far
		mov	ax, EXTENDER
		mov	bx, SET_HANDLER
		mov	cx, GP_FAULT
		mov	si, old_segment		; sic: si is not kept
		mov	dx, old_offset
		int	2Fh
		cmp	dx, 0
		jne	rf_failed
		clc
		ret
rf_failed:	cmp	dx, 4
		jne	rf_other
		stc
		ret
rf_other:	stc
		ret
_restore_fault	endp
FAULT_CODE	ends
		end
