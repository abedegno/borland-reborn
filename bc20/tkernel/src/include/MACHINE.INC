; MACHINE_RECORD: a record of MACHINE_DB (16 bytes, the MDB macro in M4), which FIND_MACHINE copies
; to PB_MACHINE in the parameter block; STARTUP_CHECKS fills it itself for machines not found.
MACHINE_RECORD	struc
MR_A20_ON	db	?	; the A20 enable method (A20_METHODS in M3; 5 XMS)
MR_A20_OFF	db	?	; the disable method
; the way back from protected mode (MACHINE_INIT's return path): 4 clearing PE (386, VCPI), 1 or
; other a reset with CMOS code 09h, 2 with code 0Ah, 3 code 09h with another frame, 5 the patched
; BIOS reset (set after the shadow RAM test), 7 the PC-98 reset
MR_WAY_BACK	db	?
MR_IRQ_MASKS	db	?	; bit 1: the IRQ masks saved and put back across the way back; bit 2: all IRQs masked
	db	?
; the machine flags: in the parameter block PB_SYSTEM_FLAGS (bit 3 set by STARTUP_CHECKS, 10h XMS)
MR_FLAGS	dw	?
MR_KEY	dd	?	; the BIOS ROM checksum it is found by
	db	5 dup (?)
MACHINE_RECORD	ends
