	.286p
	locals
; The driver's segments (named from what they hold): DRV_CODE, the device header, the far
; services and the kernel requests; DRV_PM_CODE, the code MACHINE_INIT runs in; DRV_DATA, the
; driver's data and the kernel's parameter block; DRV_STRINGS, messages and the trace file
; handle; DRV_GDT; KSTACK_SEG, the kernel's start-up stack (descriptor 90h); COMM_SEG, the
; communication area; PM_STACK_SEG, the stack of MACHINE_INIT's return path (descriptor 68h);
; TMSG_SEG and TMSG_TEXT_SEG, the trace message table and texts; MACHINE_DB_CODE, FIND_MACHINE;
; DRV_STACK; DRV_BANNER; DRV_START, the start-up code (the program's entry
; and the far entry DRV_START:0); MACHINE_DB_SEG, the machine database; DRV_BSS.
DRV_CODE	segment byte public 'CODE'
DRV_CODE	ends
DRV_PM_CODE	segment para public 'CODE'
DRV_PM_CODE	ends
DRV_DATA	segment para public 'CODE'
DRV_DATA	ends
DRV_STRINGS	segment para public 'CODE'
DRV_STRINGS	ends
DRV_GDT	segment para public 'CODE'
DRV_GDT	ends
KSTACK_SEG	segment para public 'CODE'
KSTACK_SEG	ends
COMM_SEG	segment para public 'CODE'
COMM_SEG	ends
PM_STACK_SEG	segment para public 'CODE'
PM_STACK_SEG	ends
TMSG_SEG	segment para public 'CODE'
TMSG_SEG	ends
TMSG_TEXT_SEG	segment para public 'CODE'
TMSG_TEXT_SEG	ends
MACHINE_DB_CODE	segment para public 'CODE'
MACHINE_DB_CODE	ends
DRV_STACK	segment para stack 'CODE'
DRV_STACK	ends
DRV_BANNER	segment para public 'CODE'
DRV_BANNER	ends
DRV_START	segment byte public 'CODE'
DRV_START	ends
MACHINE_DB_SEG	segment para public 'CODE'
MACHINE_DB_SEG	ends
DRV_BSS	segment para public 'BSS'
DRV_BSS	ends

	extrn	FIRST_CALL:byte
	public	ENTRY_PTR

DRV_START	segment byte public 'CODE'
	assume	cs:DRV_START
; DRV_START:0, the driver's far entry (the one a client calls): a jump through the far pointer
; ENTRY_PTR (DRV_START:5), which first leads to FIRST_CALL (M1) and, once the driver has started, is patched to
; DRIVER_HEADER:SVC_ENTRY. This module exists so that the pointer's fixup comes first in TLINK's
; relocation order.
	jmp	dword ptr cs:ENTRY_PTR	;@09FA0
ENTRY_PTR	dd	FIRST_CALL	; the pointer the jump goes through (M1's FIRST_CALL patches it)
DRV_START	ends
	end
