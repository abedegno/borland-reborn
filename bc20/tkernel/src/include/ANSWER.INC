; DRIVER_ANSWER: the record the driver fills at ES:DI for an IOCTL output (DEVICE_IOCTL_OUTPUT, DOS 4403h) or
; INT 2Fh function FBA1h (INT2F_HOOK); BX (the buffer's first byte for the IOCTL) picks what.
DRIVER_ANSWER	struc
DA_SIGNATURE	db	4 dup (?)	; 'IABH' (4149h, 4842h)
; 82h: SVC_ENTRY's offset; 84h: PREPARE_REMOVE's result of giving back the hooks (INT 2Fh's: 1 when
; its vector is not the driver's)
DA_ENTRY_OFF	dw	?
; 82h: its segment; 84h: the resident driver's PSP (M1's
; REMOVE_RESIDENT_KERNEL frees its environment and block)
DA_ENTRY_SEG	dw	?
DA_KERNEL_SEG	dw	?	; 84h: the DOS block of the kernel overlay (freed by M1)
DA_POOL_SEG	dw	?	; 84h: the conventional block kept for the kernel (CONV_POOL_SEG), 0 for none
DRIVER_ANSWER	ends
