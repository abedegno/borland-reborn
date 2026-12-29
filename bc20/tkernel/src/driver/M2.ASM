; TKERNEL's driver, second module: the real mode side of the kernel. In order: the DOS device
; EMMXXXX0/AIA_OS, the loading of a kernel (LOAD_KERNEL and below), the far services a client calls
; (SVC_ENTRY, SVC_TABLE), DRIVER_INIT, the running of tasks, loaded modules (MODULE_SLOTS), the
; kernel's requests (WAIT_FOR_KERNEL, REQUEST_TABLE, DOS_CALL_TABLE), the packet queues, the trace
; file, and in DRV_START the options (STARTUP_CHECKS).
	.286p
	locals
	include	DOS.INC
	include	COMMAREA.INC
	include	PARAMS.INC
	include	PARAMBLK.INC
	include	MACHINE.INC
	include	ANSWER.INC
	include	MESSAGES.INC
	include	TRACE.INC
; SF_*: the numbers of the far services, the index into SVC_TABLE (AX for SVC_ENTRY).
SF_INIT	equ	0
SF_VERSION	equ	1
SF_PACKET_SIZE	equ	2
SF_EXEC	equ	3
SF_READ_DESCRIPTOR	equ	4
SF_RUN_TASK	equ	5
SF_STEP_TASK	equ	6
SF_READ_MAPPED	equ	9
SF_WRITE_MAPPED	equ	0Ah
SF_GET_VALUE_2	equ	0Bh
SF_SET_VALUE_2	equ	0Ch
SF_GET_VALUE	equ	0Dh
SF_SET_VALUE	equ	0Eh
SF_GET_GDT_ALIAS	equ	0Fh
SF_GET_LAST_ERROR	equ	10h
SF_CHECK_HANDLE	equ	11h
SF_SELECTOR_TO_LINEAR	equ	12h
SF_SELECTOR_TO_LINEAR_JUMP	equ	13h
SF_READ_LINEAR	equ	14h
SF_WRITE_LINEAR	equ	15h
SF_SET_INT16_HOOK	equ	16h
SF_OPEN_SLOT	equ	17h
SF_DATA_AREA	equ	19h
SF_GET_CLIENT_TSS	equ	1Ah
SF_CLOSE_SLOT	equ	1Bh
SF_QUEUE_PENDING	equ	1Ch
SF_SET_CALLBACK	equ	1Dh
SF_CALL_PM_CALLBACK	equ	1Eh
SF_SET_RETRIES	equ	1Fh
SF_NAME_ADD	equ	20h
SF_NAME_SET_VALUE	equ	21h
SF_NAME_GET_VALUE	equ	22h
SF_NAME_ADD_2	equ	23h
SF_SET_MODE	equ	24h
SF_GET_MODE	equ	25h
; SVC_ARG1 to SVC_ARG10: the word arguments of the far services (SVC_TABLE), which are called
; with a frame: BP pushed after the far return address, the first argument at BP+6.
SVC_ARG1	equ	6
SVC_ARG2	equ	8
SVC_ARG3	equ	0Ah
SVC_ARG4	equ	0Ch
SVC_ARG5	equ	0Eh
SVC_ARG6	equ	10h
SVC_ARG7	equ	12h
SVC_ARG8	equ	14h
SVC_ARG9	equ	16h
SVC_ARG10	equ	18h
; 40h:1 on an FM-R (machine flag 4): the extended memory size in units of 128K, lowered
; by the kernel's size (inferred).
FMR_EXT_MEMORY	equ	1
IVT_INT15_OFFSET	equ	54h	; Offset word of the INT 15h vector.
IVT_INT15_SEGMENT	equ	56h	; Segment word of the INT 15h vector.
IVT_INT19_SEG	equ	66h	; 0:66h, INT 19h's segment, where a VDISK keeps its header.
; Segment word of the INT 2Fh vector, checked against the driver's code segment.
IVT_INT2F_SEGMENT	equ	0BEh
; Segment word of the INT 40h vector, scanned for a conflicting disk cache.
IVT_INT40_SEGMENT	equ	102h
IVT_INT41_OFFSET	equ	104h	; Offset word of the INT 41h vector, pointed into the driver.
IVT_INT41_SEGMENT	equ	106h	; Segment word of the INT 41h vector.
IVT_INT46_OFFSET	equ	118h	; Offset word of the INT 46h vector, pointed into the driver.
IVT_INT46_SEGMENT	equ	11Ah	; Segment word of the INT 46h vector.
; F000:63h: the byte compared with 41h after the HP signature (inferred: the model).
BIOS_ROM_HP_MODEL	equ	63h
BIOS_ROM_HP_ID	equ	0F8h	; F000:F8h: 'HP' (5048h) in a Hewlett-Packard BIOS (inferred).
; An address only read, twice with CACHE_FLUSH_READ_2 (inferred: to flush a cache).
CACHE_FLUSH_READ_1	equ	8000h
CACHE_FLUSH_READ_2	equ	0E000h	; The other such address.
; F000:FFF4h: a word of the BIOS date, read before and after the flush reads to see
; whether it changes (inferred: a shadow RAM test).
BIOS_ROM_TAIL	equ	0FFF4h
; Base of the source descriptor (10h) of the INT 15h block move GDT at the start of
; DRIVER_DATA.
MOVE_SRC_BASE	equ	MOVE_SRC_DESC+2
; Base of the destination descriptor (18h); its third byte is at +2.
MOVE_DST_BASE	equ	MOVE_DST_DESC+2
; MZ signature of the 20h byte EXE header read for a module slot.
SLOT_EXE_SIGNATURE	equ	MODULE_SLOTS+320h
; Bytes in the last page field of the module's EXE header.
SLOT_EXE_LAST_PAGE	equ	MODULE_SLOTS+322h
SLOT_EXE_PAGES	equ	MODULE_SLOTS+324h	; Page count field of the module's EXE header.
; Header size in paragraphs field of the module's EXE header.
SLOT_EXE_HDR_PARAS	equ	MODULE_SLOTS+328h
; Initial IP field of the module's EXE header, kept as the slot handler offset.
SLOT_EXE_IP	equ	MODULE_SLOTS+334h
; Initial CS field of the module's EXE header, relocated to the slot handler segment.
SLOT_EXE_CS	equ	MODULE_SLOTS+336h
; Load segment word of the DOS overlay parameter block used to load a module.
SLOT_OVL_LOAD_SEG	equ	MODULE_SLOTS+340h
; Relocation factor word of the DOS overlay parameter block used to load a module.
SLOT_OVL_RELOC_SEG	equ	MODULE_SLOTS+342h
; In the segment of SHL_32_C: the linear base of the memory pool, a dword (inferred
; from the copy of PARAM_POOL_BASE).
PM_POOL_BASE	equ	DESCRIPTOR_TEMPLATE
MCB_OWNER	equ	1	; A DOS memory control block's owner PSP.
MCB_SIZE	equ	3	; A DOS memory control block's size in paragraphs.
PSP_TERMINATE_OFF	equ	0Ah	; Offset of the terminate address in a PSP.
PSP_TERMINATE_SEG	equ	0Ch	; Segment of the terminate address in a PSP.
PSP_PARENT_PSP	equ	16h	; Parent PSP segment field of a PSP.
; A VDISK boot sector's word at 1Eh, read into the communication area: kilobytes, times 400h
; a linear address (inferred: the end of the VDISK).
BS_VDISK_KB	equ	1Eh
PSP_ENVIRONMENT	equ	2Ch	; A PSP's environment segment.
; The VDISK header's first free extended memory address (24 bits: a word and the byte at
; 2Eh).
VDISK_HDR_FREE	equ	2Ch
PSP_STACK	equ	2Eh	; The SS:SP DOS keeps in a PSP (SP, then SS).
PSP_COMMAND_TAIL	equ	80h	; A PSP's command tail (its length byte).
; DOS country information (function 38h): the case map routine's offset (SERVE_DOS_COUNTRY)
CI_CASEMAP_OFF	equ	12h
CI_CASEMAP_SEG	equ	14h	; and its segment


; DEVICE_REQ: the request header DOS passes to a device driver (DEVICE_STRATEGY keeps it in
; DEVICE_REQUEST), with the fields of the read and IOCTL output commands.
DEVICE_REQ	struc
RH_LENGTH	db	?
RH_UNIT	db	?
RH_COMMAND	db	?	; the command, an index into DEVICE_COMMANDS
RH_STATUS	dw	?	; 100h done, 8000h error (with the error number in the low byte)
	db	9 dup (?)
RH_BUFFER	dd	?	; the transfer buffer
RH_COUNT	dw	?	; the byte count
DEVICE_REQ	ends

; MODULE_SLOT: a slot (19h bytes) of the driver's table of loaded modules
; (SLOT_ADDRESS), opened by OPEN_SLOT or LOAD_SLOT_FILE.
MODULE_SLOT	struc
SL_ENTRY	dd	?	; the far entry CALL_SLOT_FROM_PACKET calls for each packet (offset, segment)
SL_WORD_4	dw	?	; OPS_WORD_4 or the SI of the code at OPEN_SLOT (*1) (meaning not known)
SL_BLOCK_SEG	dw	?	; the DOS block LOAD_SLOT_FILE loaded the module into, freed by CLOSE_SLOT
SL_HANDLER	dd	?	; the handler CALL_SLOT_HANDLER calls (offset, segment; from the module's EXE header)
SL_ES	dw	?	; the ES and DS the entry is called with when SL_FLAGS bit 2 is set
SL_DS	dw	?
SL_NAME	dd	?	; the module's name (offset, segment), compared by FIND_SLOT_BY_NAME
SL_FLAGS	db	?	; bit 0 in use, 1 named (open), 2 SL_ES and SL_DS given, 3 SL_BLOCK_SEG to free
SL_OWNER	dw	?	; the owner CLOSE_OWNER_SLOTS compares
SL_OWNER_HI	dw	?	; with this word 0
MODULE_SLOT	ends

; INT_REGS: a register block in memory: SERVE_DOS_INTERRUPT_REGS loads the registers from it for the
; interrupt it patches into INTERRUPT_REGS_INT and stores them back; SVC_CALL_PM_CALLBACK uses the
; same layout for a protected mode callback's registers (without AX, the flags and the segment
; registers).
INT_REGS	struc
RB_AX	dw	?
RB_BX	dw	?
RB_CX	dw	?
RB_DX	dw	?
RB_FLAGS	dw	?
RB_SI	dw	?
RB_DI	dw	?
RB_DS	dw	?
RB_ES	dw	?
INT_REGS	ends

; FAR_PTR: a far pointer as it is stored (an interrupt vector, SAVED_VECTORS' copies,
; SERVE_CALL_VECTOR's address): offset, then segment.
FAR_PTR	struc
FP_OFF	dw	?
FP_SEG	dw	?
FAR_PTR	ends
; a doubleword's high word (the low word is at +0): a name's value, a CONFIG_OPTIONS number of kind
; 5 or 6
DD_HI	equ	2
DPB_SECTOR_SIZE	equ	2	; a DOS drive parameter block's bytes per sector (DOS function 32h)
; in the 'MICROSOFT' header DRIVER_INIT reads from the communication area (when
; PARAM_SYSTEM_FLAGS has a 64h bit), the first of its 0Ah-byte memory entries, which end at one
; whose MSR_KB is 0 (inferred)
MSR_FIRST	equ	40h
MSR_BASE	equ	4	; such an entry's linear base (a dword)
; its size in kilobytes: the last entry's base plus its size is where free extended memory
; starts
MSR_KB	equ	8
MSR_ENTRY_SIZE	equ	0Ah	; the size of an entry

	include	SEGMENTS.INC

	public	DRIVER_HEADER
	public	BIND_KERNEL
	public	COPY_FROM_LINEAR
	public	COPY_TO_LINEAR
	public	SVC_READ_LINEAR
	public	QUEUE_PACKET
	public	SELECT_PACKET
	public	PRINT_DECIMAL
	public	PRINT_HEX_WORD
	public	PRINT_STRING
	public	SHL_32
	public	STARTUP_CHECKS
	public	VCPI_DATA
	public	INT67_HOOK, SVC_ENTRY, INT2F_HOOK, DRIVER_PSP, SAVED_INT2F_VECTOR
	public	AIA_OS_HEADER, AIA_OS_NAME
; FAR_CALL_TARGET_SEG: a placeholder segment for the far call FAR_CALL_STUB makes; its offset and
; segment are patched at run time from the packet.
FAR_CALL_TARGET_SEG	segment at 0
	org	0
PATCHED_FAR_TARGET	label	far
FAR_CALL_TARGET_SEG	ends
	extrn	TRACE_MESSAGE:far
	extrn	SELECTOR_TO_LINEAR:near
	extrn	READ_DESCRIPTOR:near
	extrn	READ_TASK_MEMORY:near
	extrn	WRITE_TASK_MEMORY:near
	extrn	SEND_TASK_REQUEST:near
	extrn	ENTER_PROTECTED:near
	extrn	CALL_PROTECTED:near
	extrn	A20_INIT:near
	extrn	A20_RESTORE:near
	extrn	UNHOOK_INT67:near
	extrn	SHL_32_C:byte
	extrn	MACHINE_INIT:far
	extrn	DRV_DATA_START:byte
	extrn	MOVE_SRC_DESC:byte, MOVE_DST_DESC:byte, VDISK_TOP:dword, EXT_MEM_BASE:dword, EXT_MEM_SIZE:dword
	extrn	CLIENT_CALLBACK:dword, CLIENT_CALLBACK_ON:byte, COMM_AREA_SEG:word, EXIT_CLEANUP_FLAG:byte, INT15_HOOKED:byte
	extrn	ACTIVE_PSP:word, RETRY_COUNTER:word, TARGET_SET:byte, TRANSFER_TARGET:dword, BASE_LINK_STATE:word
	extrn	SVC_RESULT:word, BASE_REQUEST_CODE:word, WAIT_MODE:word, DESQVIEW_PRESENT:byte, RETRY_COUNT:word
	extrn	MICROSOFT_NAME:byte, VDISK_NAME:byte
	extrn	DRV_STRINGS_START:byte
	extrn	MSG_FMR_NO_HIGH:byte, TRACE_CHAR_BUFFER:byte, TRACE_FILE_HANDLE:word, MSG_TRACE_OPENING:byte
	extrn	MSG_TRACE_ALREADY_OPEN:byte, MSG_TRACE_CREATE_ERROR:byte, MSG_TRACE_NEWLINE:byte, MSG_TRACE_OK:byte
	extrn	COMM_SEG_START:byte
	extrn	FIND_MACHINE:far
	extrn	CFG_DATA_PTR:dword, CMDLINE_SEG:word, CMDLINE_POS:word, CMDLINE_LEFT:word
	extrn	CFG_TOKEN:byte, CFG_MODE:byte, CFG_IDTR:byte, CFG_QUIET:byte, CFG_CHAR:byte
	extrn	VCPI_INIT:far
	extrn	VCPI_COPY_KERNEL:far
	extrn	CFG_LINE_2:byte, CONFIG_OPTIONS:byte, CONFIG_OPTIONS_END:byte, AIA_ENV_NAME:byte
	extrn	PARAM_BLOCK:byte, DESCRIPTOR_TEMPLATE:byte, EMM_DEVICE_NAME:byte

DRV_CODE	segment byte public 'CODE'
	assume	cs:DRV_CODE

; the driver's header: a DOS character device header named "EMMXXXX0" (the name
; programs look for to find an EMS driver), its strategy and interrupt words still 0 here. Its
; first doubleword then serves as INT67_HOOK's saved INT 67h vector, and its byte 4 as the flag
; INT67_HOOK sets (M3 and M4 test and clear it: cs:DRIVER_HEADER+4).
DRIVER_HEADER	dw	0, 0	; the next device; the saved INT 67h vector
	dw	0	; the attributes; byte 4 the EMS call flag
	dw	0, 0	; the strategy and interrupt routines
	db	'EMMXXXX0'	; the device name
; INT67_HOOK: an INT 67h handler: for the EMS functions 44h, 45h, 48h, 4Eh, 4Fh, 50h, 55h and 56h
; (the calls that map pages or restore or change the page map, and 45h, which frees a handle's
; pages) the flag at DRIVER_HEADER+4 is set; every call goes on to the saved vector.
INT67_HOOK:	cmp	ah, 44h
	je	@@1
	cmp	ah, 45h
	je	@@1
	cmp	ah, 48h
	je	@@1
	cmp	ah, 4Eh
	je	@@1
	cmp	ah, 4Fh
	je	@@1
	cmp	ah, 50h
	je	@@1
	cmp	ah, 55h
	je	@@1
	cmp	ah, 56h
	je	@@1
	jmp	dword ptr cs:DRIVER_HEADER
@@1:	mov	byte ptr cs:DRIVER_HEADER+4, 1
	jmp	dword ptr cs:DRIVER_HEADER
; DRIVER_SIGNATURES: from +6 (DRV_CODE:50h) the driver's real DOS device header, AIA_OS: link
; FFFF:FFFF, attributes C800h, strategy 44h and interrupt 53h (DEVICE_STRATEGY and DEVICE_INTERRUPT
; less 50h: it is meant to be addressed as (DRV_CODE+5):0), the name 'AIA_OS  ' at 5Ah, then
; "IABHPUHUMMINGB". M1 opens the name (FIND_RESIDENT_KERNEL), links the header (AIA_OS_HEADER) and
; looks for 'IABHPU' at +13h (UNLINK_DRIVER_DEVICE).
DRIVER_SIGNATURES	db	0, 0, 0, 0, 0, 0
AIA_OS_HEADER	dw	0FFFFh, 0FFFFh, 0C800h	; must stay at DRV_CODE:50h (a paragraph boundary)
	dw	DEVICE_STRATEGY-AIA_OS_HEADER, DEVICE_INTERRUPT-AIA_OS_HEADER
AIA_OS_NAME	db	'AIA_OS  ', 0, 'IABHPUHUMMINGB', 0
; DEVICE_COMMANDS: DEVICE_INTERRUPT's handler for each device driver command 0 to 10h: reading
; (4) gives DEVICE_READ, IOCTL output (0Ch) DEVICE_IOCTL_OUTPUT, output status (0Ah) DEVICE_READY,
; open and close (0Dh, 0Eh) DEVICE_DONE; the others DEVICE_NOTHING.
DEVICE_COMMANDS	dw	offset DEVICE_NOTHING	; 0
	dw	offset DEVICE_NOTHING	; 1
	dw	offset DEVICE_NOTHING	; 2
	dw	offset DEVICE_NOTHING	; 3
	dw	offset DEVICE_READ	; 4
	dw	offset DEVICE_NOTHING	; 5
	dw	offset DEVICE_NOTHING	; 6
	dw	offset DEVICE_NOTHING	; 7
	dw	offset DEVICE_NOTHING	; 8
	dw	offset DEVICE_NOTHING	; 9
	dw	offset DEVICE_READY	; 0Ah
	dw	offset DEVICE_NOTHING	; 0Bh
	dw	offset DEVICE_IOCTL_OUTPUT	; 0Ch
	dw	offset DEVICE_DONE	; 0Dh
	dw	offset DEVICE_DONE	; 0Eh
	dw	offset DEVICE_NOTHING	; 0Fh
	dw	offset DEVICE_NOTHING	; 10h
; DEVICE_STRATEGY: the device driver's strategy routine: the request header ES:BX kept.
DEVICE_STRATEGY:	mov	word ptr cs:DEVICE_REQUEST, bx
	mov	word ptr cs:DEVICE_REQUEST+2, es
	retf
DEVICE_REQUEST	dd	0	; the request header DEVICE_STRATEGY was given
; DEVICE_INTERRUPT: the device driver's interrupt routine: the command (RH_COMMAND) run
; through DEVICE_COMMANDS, its AX or-ed with 100h (done) as the status (RH_STATUS); 8103h (error,
; unknown command) for a command above 10h.
DEVICE_INTERRUPT:	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	ds
	push	es
	push	cs
	pop	ds
	les	di, dword ptr cs:DEVICE_REQUEST
	mov	bl, byte ptr es:[di+RH_COMMAND]
	xor	bh, bh
	cmp	bx, 10h
	jbe	@@1
	mov	word ptr es:[di+RH_STATUS], 8103h
	jmp	@@2
@@1:	shl	bx, 1
	call	word ptr cs:[bx+DEVICE_COMMANDS]
	les	di, dword ptr cs:DEVICE_REQUEST
	or	ax, 100h
	mov	word ptr es:[di+RH_STATUS], ax
@@2:	pop	es
	pop	ds
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	retf
; DEVICE_NOTHING: a device command that does nothing: status 0 (done).
DEVICE_NOTHING:	xor	ax, ax
	ret
; DEVICE_IOCTL_OUTPUT: device command 0Ch, IOCTL output (DOS 4403h, an IOCTL write): the
; subfunction is the buffer's (RH_BUFFER, a DRIVER_ANSWER) first byte, and 'IABH' is written over
; its first four bytes whatever it is: 81h only answers, 82h gives the far service entry SVC_ENTRY
; in DA_ENTRY_OFF, 84h readies the driver for removal (PREPARE_REMOVE); others give AX 0Ch, which
; DEVICE_INTERRUPT makes status 10Ch, without the error bit (a bug: DOS sees success).
DEVICE_IOCTL_OUTPUT:	push	es
	push	di
	push	ds
	push	si
	les	di, dword ptr es:[di+RH_BUFFER]
	mov	ah, byte ptr es:[di]
	mov	word ptr es:[di+DA_SIGNATURE], 'AI'
	mov	word ptr es:[di+DA_SIGNATURE+2], 'HB'
	cmp	ah, 81h
	jne	@@1
	jmp	@@4
@@1:	cmp	ah, 82h
	jne	@@2
	mov	word ptr es:[di+DA_ENTRY_OFF], offset SVC_ENTRY
	mov	word ptr es:[di+DA_ENTRY_SEG], seg DRIVER_HEADER
	jmp	@@4
@@2:	cmp	ah, 84h
	jne	@@3
	call	PREPARE_REMOVE
	jmp	@@4
@@3:	jmp	@@5
@@4:	xor	ax, ax
	pop	si
	pop	ds
	pop	di
	pop	es
	ret
@@5:	mov	ax, 0Ch	; (*1)
	pop	si
	pop	ds
	pop	di
	pop	es
	ret

; PREPARE_REMOVE: the resident driver readied for removal (subfunction 84h, which M1's
; REMOVE_RESIDENT_KERNEL sends), its DRIVER_ANSWER at ES:DI: DA_KERNEL_SEG and DA_POOL_SEG; then
; the driver's hold on extended memory given back (UNHOOK_INT67 under VCPI, else the XMS block
; unlocked and freed, else UNHOOK_INT15), the result in DA_ENTRY_OFF; DA_ENTRY_SEG the driver's
; PSP, which is also made the current PSP while handles 0 to 2 are
; closed (M1's REMOVE_RESIDENT_KERNEL then frees its environment and its block).
PREPARE_REMOVE:	push	ax
	push	ds
	push	es
	push	dx
	push	si
	push	di
	mov	ax, word ptr cs:KERNEL_DOS_BLOCK
	mov	word ptr es:[di+DA_KERNEL_SEG], ax
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	xor	ax, ax
	cmp	word ptr ds:[PARAM_LOW_MEM_TAKEN], 0
	je	@@1
	mov	ax, word ptr ds:[PARAM_LOW_MEM_SEG]
@@1:	mov	word ptr es:[di+DA_POOL_SEG], ax
	xor	ax, ax
	push	es
	mov	ax, seg COMM_SEG_START
	mov	es, ax
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0
	pop	es
	je	@@2
	call	UNHOOK_INT67
	jmp	@@5
@@2:	cmp	word ptr cs:XMS_HANDLE, 0	; (*1)
	je	@@3
	mov	ah, 0Dh
	mov	dx, word ptr cs:XMS_HANDLE
	call	dword ptr cs:XMS_ENTRY
	mov	ah, 0Ah
	mov	dx, word ptr cs:XMS_HANDLE
	call	dword ptr cs:XMS_ENTRY
	xor	ax, ax
	jmp	@@5
@@3:	cmp	byte ptr ds:[INT15_HOOKED], 0
	je	@@4
	call	UNHOOK_INT15
	jmp	@@5
@@4:	xor	ax, ax
@@5:	mov	word ptr es:[di+DA_ENTRY_OFF], ax
	mov	ax, word ptr cs:DRIVER_PSP
	mov	word ptr es:[di+DA_ENTRY_SEG], ax
	mov	ax, DOS_GET_PSP*256
	int	21h
	push	bx
	mov	bx, word ptr cs:DRIVER_PSP
	mov	ax, DOS_SET_PSP*256
	int	21h
	mov	bx, 0
	mov	ax, DOS_CLOSE*256
	int	21h
	mov	bx, 1
	mov	ax, DOS_CLOSE*256
	int	21h
	mov	bx, 2
	mov	ax, DOS_CLOSE*256
	int	21h
	pop	bx
	mov	ax, DOS_SET_PSP*256
	int	21h
	mov	ax, word ptr cs:DRIVER_PSP
	pop	di
	pop	si
	pop	dx
	pop	es
	pop	ds
	pop	ax
	ret

; UNHOOK_INT15: INT 15h's vector given back (SAVED_INT15) if it still points at the driver's
; handler (INT15_HOOK): AX 0; else AX 1 (put in DA_ENTRY_OFF by PREPARE_REMOVE).
; INT15_HOOKED is left set.
UNHOOK_INT15:	push	es
	push	bx
	push	cx
	push	ds
	push	dx
	xor	ax, ax
	mov	ds, ax
	mov	cx, word ptr ds:[IVT_INT15_OFFSET]
	mov	dx, word ptr ds:[IVT_INT15_SEGMENT]
	cmp	dx, seg DRIVER_HEADER
	jne	@@1
	cmp	cx, offset INT15_HOOK
	jne	@@1
	mov	ax, word ptr cs:SAVED_INT15
	mov	word ptr ds:[IVT_INT15_OFFSET], ax
	mov	ax, word ptr cs:SAVED_INT15+2
	mov	word ptr ds:[IVT_INT15_SEGMENT], ax
	mov	ax, 0
	jmp	@@2
@@1:	mov	ax, 1
@@2:	pop	dx
	pop	ds
	pop	cx
	pop	bx
	pop	es
	ret

; What the driver answers when it is to be removed (PREPARE_REMOVE: DA_ENTRY_SEG, DA_KERNEL_SEG).
DRIVER_PSP	dw	0	; the driver program's PSP (M1's start)
KERNEL_DOS_BLOCK	dw	0	; the DOS block the kernel was loaded into (LOAD_EXE_IMAGE), 0 when it has been freed
; DEVICE_READY: device command 0Ah (output status): status 0, ready.
DEVICE_READY:	mov	ax, 0
	ret
; DEVICE_DONE: device commands 0Dh and 0Eh (open, close): status 0.
DEVICE_DONE:	xor	ax, ax
	ret
; BANNER_POS: where DEVICE_READ reads next in BANNER (a far pointer).
BANNER_POS	dw	$+4, seg DRIVER_HEADER	; $+4: BANNER, written so to keep TASM's fixup order
BANNER	db	'A.I.Architects Protected Mode Driver  version 2.0.34', 0Ah, 0Dh, 1Ah
; DEVICE_READ: device command 4, read: RH_COUNT bytes of BANNER copied to the caller's buffer from
; the place the last read reached (back to BANNER's start at its end). A bug: the count is not
; clipped to what is left of BANNER, so a read across its end copies DEVICE_READ's own code bytes.
DEVICE_READ:	push	es
	push	di
	push	ds
	push	si
	push	cx
	cmp	word ptr cs:BANNER_POS, offset DEVICE_READ	; (*1)
	jb	@@1
	mov	word ptr cs:BANNER_POS, offset BANNER
@@1:	mov	cx, word ptr es:[di+RH_COUNT]
	les	di, dword ptr es:[di+RH_BUFFER]
	lds	si, dword ptr cs:BANNER_POS
	add	word ptr cs:BANNER_POS, cx
	cld
	rep	movsb
	xor	ax, ax
	pop	cx
	pop	si
	pop	ds
	pop	di
	pop	es
	ret
SAVED_INT2F_VECTOR	dd	0	; the INT 2Fh vector INT2F_HOOK passes calls on to
I2F_FLAGS	equ	6	; the caller's flags in the interrupt frame (carry cleared on return)
; INT2F_HOOK: the driver's INT 2Fh handler: AX FBA1h is answered, others go on to the saved
; vector. The answer is a DRIVER_ANSWER at ES:DI, 'IABH' written for any BX: BX 82h gives
; SVC_ENTRY in DA_ENTRY_OFF, DA_ENTRY_SEG; BX 84h, when INT 2Fh's vector segment is still the
; driver's, readies it for removal (PREPARE_REMOVE) and gives INT 2Fh back its saved vector
; (SAVED_INT2F_VECTOR), else sets DA_ENTRY_OFF to 1. Returns with
; carry clear.
INT2F_HOOK:	cmp	ax, 0FBA1h
	je	@@1
	jmp	dword ptr cs:SAVED_INT2F_VECTOR
@@1:	push	bp
	mov	bp, sp
	mov	word ptr es:[di+DA_SIGNATURE], 'AI'
	mov	word ptr es:[di+DA_SIGNATURE+2], 'HB'
	cmp	bx, 81h
	jne	@@3
	jmp	@@7
@@3:	cmp	bx, 82h
	jne	@@4
	mov	word ptr es:[di+DA_ENTRY_OFF], offset SVC_ENTRY
	mov	word ptr es:[di+DA_ENTRY_SEG], seg DRIVER_HEADER
	jmp	@@7
@@4:	cmp	bx, 84h
	jne	@@7
	push	ax
	push	dx
	push	ds
	push	es
	push	bx
	xor	ax, ax
	mov	ds, ax
	mov	ax, cs
	cmp	ax, word ptr ds:[IVT_INT2F_SEGMENT]
	je	@@5
	mov	word ptr es:[di+DA_ENTRY_OFF], 1
	jmp	@@6
@@5:	call	PREPARE_REMOVE
	mov	dx, word ptr cs:SAVED_INT2F_VECTOR
	mov	ds, word ptr cs:SAVED_INT2F_VECTOR+FP_SEG
	mov	ax, DOS_SET_VECTOR*256+2Fh
	int	21h
@@6:	pop	bx
	pop	es
	pop	ds
	pop	dx
	pop	ax
@@7:	and	byte ptr [bp+I2F_FLAGS], 0FEh
	pop	bp
	iret

; KERNEL_LINK: two bytes, then KERNEL_STATE: the kernel stubs' state, the kernel's far entry and
; the buffers for finding and loading the kernel, the same block (and names) as the loaders'
; KERNEL_STATE (../../xloader/src/tlinkx/M3B.ASM, 310h lower there).
KERNEL_LINK	db	0, 0
KERNEL_STATE	label	byte
KERNEL_UNLOCATED	db	0FFh	; 00: FFh until a kernel is found, resident or bound to the program
KERNEL_NOT_RESIDENT	db	0FFh	; 01: FFh unless a resident kernel answered (then it is not loaded)
KERNEL_SEARCH	dw	0FFFFh	; 02: how FIND_KERNEL looks: bit 0 INT 2Fh and AIA_OS, bit 1 the devices
	db	8 dup (0)
KERNEL_SEG_BOUND	dw	0	; the bound kernel's load segment
KERNEL_SEG_LOADED	dw	0	; the loaded overlay's segment
	db	4 dup (0)
OWN_EXE_HEADER	db	8 dup (0)	; the program's own EXE header
OWN_HDR_PARAGRAPHS	dw	0	; its size in paragraphs
	db	1Ah dup (0)
OVERLAY_BYTES_LEFT	dd	0	; the overlay's bytes still to read
OVERLAY_IMAGE_SIZE	dd	0	; the overlay's load image size, from its EXE header
RELOC_BUFFER	dd	0	; a relocation read from the file
KERNEL_RELOC_BASE	dw	0	; the segment the relocations are moved by
KERNEL_BLOCK_SEG	dw	0FFFFh	; the DOS block kept for the overlay,
KERNEL_BLOCK_PARAS	dw	0	; its size in paragraphs,
KERNEL_KEEP_BLOCK	db	0	; and set while it is kept
; the kernel's entry, which the stubs call: BIND_KERNEL sets it to SVC_ENTRY, LOAD_KERNEL_IMAGE
; to the image's segment:0
KERNEL_FAR_ENTRY	dd	0
KERNEL_START_IP	dw	0	; the overlay's entry, from its EXE header
KERNEL_START_CS	dw	0	; 51h
KERNEL_FILE_POS	dd	0	; where LOAD_EXE_AT last sought
BIND_SIGNATURE	dw	0, 0	; the bind record after the program's own image (10h bytes): "AI"
BIND_KERNEL_POS	dd	0	; the kernel overlay's EXE header in the file, FFFFxxxx for none
BIND_IMAGE_POS	dd	0	; the kernel image's EXE header in the file
	db	4 dup (0)
KHDR_SIGNATURE	dw	0	; the EXE header LOAD_EXE_AT reads (24h bytes): "MZ"
KHDR_LAST_PAGE	dw	0	; bytes in the last page
KHDR_PAGES	dw	0	; pages
KHDR_RELOC_COUNT	dw	0	; relocations (counted down as they are read)
KHDR_HEADER_PARAS	dw	0	; header paragraphs
KHDR_MIN_ALLOC	dw	0	; minimum allocation
	dw	0, 0, 0, 0
KHDR_IP	dw	0	; 7Bh
KHDR_CS	dw	0	; 7Dh
KHDR_RELOC_OFFSET	dw	0	; where the relocations are
	db	0Ah dup (0)
KERNEL_EXTRA_PARAS	dw	0	; paragraphs added to the image's size
KERNEL_LOAD_SEG	dw	0	; the segment the overlay is loaded at
KERNEL_IMAGE_PARAS	dw	0	; the image's size in paragraphs
OWN_PATH	dd	0	; the program's own path (after its environment)
KERNEL_HANDLE	dw	0FFFFh	; the open file's handle, FFFFh when closed

; BIND_KERNEL: the kernel bound to the driver loaded and the driver initialised (called far by
; M1): KERNEL_FAR_ENTRY pointed at the driver's own SVC_ENTRY, the bind record looked for in the
; program's own file (FIND_KERNEL_FILE; "hb: panic - kernel is not bound to driver" when there is
; none), the kernel loaded (LOAD_KERNEL), then function 0 with the top bit, SVC_INIT, called with
; argument 2. Carry is always clear on return (add sp, 2), so M1's failure test at start (*2) never
; fires.
BIND_KERNEL:	mov	ax, seg DRIVER_HEADER
	mov	bx, offset SVC_ENTRY
	mov	word ptr cs:KERNEL_FAR_ENTRY, bx
	mov	word ptr cs:KERNEL_FAR_ENTRY+2, ax
	mov	byte ptr cs:KERNEL_UNLOCATED, 0
	mov	ds, ax
	call	FIND_KERNEL_FILE
	jae	@@2
	push	cs
	pop	ds
	jmp	@@1
MSG_NOT_BOUND	equ	$
	db	'hb: panic - kernel is not bound to driver$'
@@1:	mov	dx, offset MSG_NOT_BOUND
	jmp	FATAL_MESSAGE
@@2:	call	LOAD_KERNEL
	mov	ax, 2
	push	ax
	mov	ax, 0
	or	ax, 8000h
	call	dword ptr cs:KERNEL_FAR_ENTRY
	add	sp, 2	; (*1)
	retf

; ENSURE_KERNEL_LOADED: the kernel image bound into the program's own file loaded (called by the
; stubs while KERNEL_UNLOCATED is set): carry when the file has no bind record (FIND_KERNEL_FILE);
; else LOAD_KERNEL_IMAGE, its load segment kept in KERNEL_SEG_BOUND, carry clear.
ENSURE_KERNEL_LOADED:	push	ds
	push	es
	push	si
	push	di
	push	cs
	pop	ds
	call	FIND_KERNEL_FILE
	jae	@@1
	pop	di
	pop	si
	pop	es
	pop	ds
	ret
@@1:	call	LOAD_KERNEL_IMAGE
	mov	ax, word ptr ds:[KERNEL_LOAD_SEG]
	mov	word ptr cs:KERNEL_SEG_BOUND, ax
	clc
	pop	di
	pop	si
	pop	es
	pop	ds
	ret

; LOAD_EXE_AT: the EXE file KERNEL_HANDLE loaded from file position AX:BX (kept in
; KERNEL_FILE_POS): its header read into KHDR_* and checked ("MZ"), then the image loaded and
; relocated (LOAD_EXE_IMAGE); AX:BX = its start address (KHDR_CS moved by the load segment,
; KHDR_IP). Errors end the program ("seek error", "Failed reading header", "Not an exe file
; signature").
LOAD_EXE_AT:	push	es
	push	ds
	push	si
	mov	word ptr ds:[KERNEL_FILE_POS], bx
	mov	word ptr ds:[KERNEL_FILE_POS+2], ax
	mov	cx, ax
	mov	dx, bx
	mov	bx, word ptr ds:[KERNEL_HANDLE]
	xor	al, al
	mov	ah, DOS_SEEK
	int	21h
	jae	@@2
	push	cs
	pop	ds
	jmp	@@1
MSG_SEEK_ERROR	equ	$
	db	'seek error$'
@@1:	mov	dx, offset MSG_SEEK_ERROR
	jmp	FATAL_MESSAGE
@@2:	mov	cx, 24h
	mov	dx, offset KHDR_SIGNATURE
	mov	ah, DOS_READ
	int	21h
	jae	@@4
	push	cs
	pop	ds
	jmp	@@3
MSG_READ_HEADER	equ	$
	db	'Failed reading header$'
@@3:	mov	dx, offset MSG_READ_HEADER
	jmp	FATAL_MESSAGE
@@4:	mov	ax, word ptr ds:[KHDR_SIGNATURE]
	cmp	ax, 'ZM'
	je	@@6
	push	cs
	pop	ds
	jmp	@@5
MSG_NOT_EXE	equ	$
	db	'Not an exe file signature$'
@@5:	mov	dx, offset MSG_NOT_EXE
	jmp	FATAL_MESSAGE
@@6:	call	LOAD_EXE_IMAGE
	mov	ax, word ptr ds:[KHDR_CS]
	add	ax, word ptr ds:[KERNEL_LOAD_SEG]
	mov	bx, word ptr ds:[KHDR_IP]
	pop	si
	pop	ds
	pop	es
	ret

; FATAL_MESSAGE: the "$"-ended message DX printed, and the program ended.
FATAL_MESSAGE:	mov	ah, DOS_PRINT
	int	21h
	mov	ah, DOS_EXIT
	int	21h
	hlt

; LOAD_EXE_IMAGE: the image of the EXE whose header is in KHDR_* loaded: its size (and
; KHDR_MIN_ALLOC) in KERNEL_IMAGE_PARAS; a DOS block for it (the kept one, KERNEL_BLOCK_SEG, when
; KERNEL_KEEP_BLOCK is set and its size is the same; else allocated, its segment also put in
; KERNEL_DOS_BLOCK), made KERNEL_LOAD_SEG and KERNEL_RELOC_BASE; the image read into it
; in pieces of 2000h bytes; then its relocations applied (the seek to them not checked). Errors
; end the program.
LOAD_EXE_IMAGE:	call	@@4
	call	@@14
	call	@@25
	ret
@@1:	mov	bx, word ptr ds:[KHDR_HEADER_PARAS]
	mov	al, 4
	call	SHIFT_LEFT_32
	push	ax
	push	bx
	mov	bx, word ptr ds:[KHDR_PAGES]
	cmp	word ptr ds:[KHDR_LAST_PAGE], 0
	jne	@@2
	mov	al, 9
	call	SHIFT_LEFT_32
	jmp	@@3
@@2:	dec	bx
	mov	al, 9
	call	SHIFT_LEFT_32
	add	bx, word ptr ds:[KHDR_LAST_PAGE]
	adc	ax, 0
@@3:	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	ret
@@4:	push	es
	call	@@1
	mov	word ptr ds:[OVERLAY_IMAGE_SIZE], bx
	mov	word ptr ds:[OVERLAY_IMAGE_SIZE+2], ax
	push	ax
	push	bx
	mov	bx, word ptr ds:[KHDR_MIN_ALLOC]
	mov	al, 4
	call	SHIFT_LEFT_32
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	add	bx, 0Fh
	adc	ax, 0
	push	cx
	mov	cl, 4
	call	SHIFT_RIGHT_32
	pop	cx
	mov	word ptr ds:[KERNEL_IMAGE_PARAS], bx
	add	bx, word ptr ds:[KERNEL_EXTRA_PARAS]
	mov	cx, bx
	cmp	byte ptr ds:[KERNEL_KEEP_BLOCK], 0
	jne	@@5
	jmp	@@9
@@5:	mov	ax, word ptr ds:[KERNEL_BLOCK_PARAS]
	cmp	ax, 0
	jne	@@6
	jmp	@@9
@@6:	sub	ax, bx
	jne	@@7
	mov	ax, word ptr ds:[KERNEL_BLOCK_SEG]
	jmp	@@12
	jmp	@@9
@@7:	mov	ax, word ptr ds:[KERNEL_BLOCK_SEG]
	mov	es, ax
	mov	ah, 49h
	nosmart
	call	far ptr DOS_FREE_FAR
	smart
	jae	@@9
	push	cs
	pop	ds
	jmp	@@8
MSG_RELEASE_MEMORY	equ	$
	db	'Problem releasing memory$'
@@8:	mov	dx, offset MSG_RELEASE_MEMORY
	jmp	FATAL_MESSAGE
@@9:	mov	ah, 48h
	nosmart
	call	far ptr DOS_ALLOC_FAR
	smart
	jae	@@11
	push	cs
	pop	ds
	jmp	@@10
MSG_OVERLAY_MEMORY	equ	$
	db	'Insufficient memory to load overlay$'
@@10:	mov	dx, offset MSG_OVERLAY_MEMORY
	jmp	FATAL_MESSAGE
@@11:	mov	word ptr cs:KERNEL_DOS_BLOCK, ax	; (*1)
@@12:	cmp	byte ptr ds:[KERNEL_KEEP_BLOCK], 0
	je	@@13
	mov	word ptr ds:[KERNEL_BLOCK_SEG], ax
	mov	word ptr ds:[KERNEL_BLOCK_PARAS], cx
@@13:	mov	word ptr ds:[KERNEL_LOAD_SEG], ax
	mov	word ptr ds:[KERNEL_RELOC_BASE], ax
	pop	es
	ret
@@14:	push	ds
	mov	bx, word ptr ds:[KERNEL_FILE_POS]
	mov	ax, word ptr ds:[KERNEL_FILE_POS+2]
	push	ax
	push	bx
	mov	bx, word ptr ds:[KHDR_HEADER_PARAS]
	xor	ax, ax
	mov	al, 4
	call	SHIFT_LEFT_32
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	mov	cx, ax
	mov	dx, bx
	xor	al, al
	mov	bx, word ptr ds:[KERNEL_HANDLE]
	mov	ah, DOS_SEEK
	int	21h
	jae	@@16
	push	cs
	pop	ds
	jmp	@@15
MSG_LOAD_OVERLAY	equ	$
	db	'Cannot load kernel overlay$'
@@15:	mov	dx, offset MSG_LOAD_OVERLAY
	jmp	FATAL_MESSAGE
@@16:	mov	ax, word ptr ds:[KERNEL_LOAD_SEG]
	mov	ds, ax
	mov	bx, word ptr cs:OVERLAY_IMAGE_SIZE
	mov	ax, word ptr cs:OVERLAY_IMAGE_SIZE+2
	mov	word ptr cs:OVERLAY_BYTES_LEFT, bx
	mov	word ptr cs:OVERLAY_BYTES_LEFT+2, ax
@@17:	mov	bx, word ptr cs:OVERLAY_BYTES_LEFT
	mov	ax, word ptr cs:OVERLAY_BYTES_LEFT+2
	push	ax
	push	bx
	mov	bx, 2000h
	xor	ax, ax
	pop	dx
	pop	cx
	cmp	cx, ax
	jne	@@18
	cmp	dx, bx
	jae	@@19
	mov	bx, dx
	jmp	short @@19
@@18:	ja	@@19
	mov	ax, cx
	mov	bx, dx
@@19:	xor	cx, cx
	mov	cx, bx
	mov	bx, word ptr cs:KERNEL_HANDLE
	xor	dx, dx
	mov	ah, DOS_READ
	int	21h
	jae	@@21
	push	cs
	pop	ds
	jmp	@@20
MSG_READ_OVERLAY	equ	$
	db	'Cannot read kernel overlay$'
@@20:	mov	dx, offset MSG_READ_OVERLAY
	jmp	FATAL_MESSAGE
@@21:	cmp	ax, cx
	je	@@23
	push	cs
	pop	ds
	jmp	@@22
MSG_READ_OVERLAY_2	equ	$
	db	'Error reading kernel overlay$'
@@22:	mov	dx, offset MSG_READ_OVERLAY_2
	jmp	FATAL_MESSAGE
@@23:	mov	bx, cx
	xor	ax, ax
	push	ax
	push	bx
	mov	ax, ds
	add	ax, 200h
	mov	ds, ax
	mov	bx, word ptr cs:OVERLAY_BYTES_LEFT
	mov	ax, word ptr cs:OVERLAY_BYTES_LEFT+2
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	mov	word ptr cs:OVERLAY_BYTES_LEFT, bx
	mov	word ptr cs:OVERLAY_BYTES_LEFT+2, ax
	or	ax, bx
	je	@@24
	jmp	@@17
@@24:	pop	ds
	ret
@@25:	mov	bx, word ptr ds:[KERNEL_FILE_POS]
	mov	ax, word ptr ds:[KERNEL_FILE_POS+2]
	push	ax
	push	bx
	xor	ax, ax
	mov	bx, word ptr ds:[KHDR_RELOC_OFFSET]
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	mov	cx, ax
	mov	dx, bx
	mov	bx, word ptr ds:[KERNEL_HANDLE]
	xor	ax, ax
	mov	ah, DOS_SEEK
	int	21h
@@26:	mov	dx, word ptr ds:[KHDR_RELOC_COUNT]
	cmp	dx, 0
	jne	@@27
	ret
@@27:	xor	cx, cx
	mov	cx, 1
	cmp	dx, cx
	jge	@@28
	mov	cx, dx
@@28:	sub	word ptr ds:[KHDR_RELOC_COUNT], cx
	shl	cx, 1
	shl	cx, 1
	mov	dx, offset RELOC_BUFFER
	mov	bx, word ptr ds:[KERNEL_HANDLE]
	mov	ah, DOS_READ
	int	21h
	jae	@@30
	push	cs
	pop	ds
	jmp	@@29
MSG_READ_RELOC	equ	$
	db	'Error reading relocation data$'
@@29:	mov	dx, offset MSG_READ_RELOC
	jmp	FATAL_MESSAGE
@@30:	cmp	ax, cx
	jge	@@32
	push	cs
	pop	ds
	jmp	@@31
MSG_READ_RELOC_2	equ	$
	db	'Error reading relocation data$'
@@31:	mov	dx, offset MSG_READ_RELOC_2
	jmp	FATAL_MESSAGE
@@32:	shr	cx, 1
	shr	cx, 1
	xor	bx, bx
	mov	dx, word ptr ds:[KERNEL_RELOC_BASE]
@@33:	mov	si, word ptr ds:[bx+RELOC_BUFFER]
	mov	ax, word ptr ds:[bx+RELOC_BUFFER+2]
	add	ax, dx
	mov	es, ax
	add	word ptr es:[si], dx
	add	bx, 4
	sub	cx, 1
	jne	@@33
	jmp	@@26

; LOAD_KERNEL: the kernel overlay bound into the program's own file loaded: the file opened if it is
; not (OPEN_KERNEL); the parameter block got by function 19h (CALL_SVC_DATA_AREA: SVC_DATA_AREA).
; When its byte 35h (PB_KERNEL_LATER) is 0 the overlay at BIND_KERNEL_POS is loaded into a kept DOS
; block (LOAD_EXE_AT) and its start, load segment and paragraphs are put at its 13h to 19h
; (PARAM_KERNEL_IP, _CS, _SEG, _PARAS) and in KERNEL_START_IP/CS, KERNEL_SEG_LOADED, and the file
; closed; else the open handle and BIND_KERNEL_POS are put at its 1Bh and 1Dh for the overlay to be
; read later, and KERNEL_HANDLE forgotten.
LOAD_KERNEL:	push	ds
	push	es
	push	si
	push	cs
	pop	ds
	cmp	word ptr ds:[KERNEL_HANDLE], -1
	jne	@@1
	call	OPEN_KERNEL
@@1:	nosmart
	call	far ptr CALL_SVC_DATA_AREA
	smart
	mov	si, ax
	mov	es, dx
	cmp	byte ptr es:[si+PB_KERNEL_LATER], 0
	jne	@@2
	call	@@4
	call	CLOSE_KERNEL
	jmp	@@3
@@2:	mov	ax, word ptr ds:[KERNEL_HANDLE]
	mov	word ptr es:[si+PB_KERNEL_HANDLE], ax
	mov	bx, word ptr ds:[BIND_KERNEL_POS]
	mov	ax, word ptr ds:[BIND_KERNEL_POS+2]
	mov	word ptr es:[si+PB_KERNEL_POS], bx
	mov	word ptr es:[si+PB_KERNEL_POS+2], ax
	mov	word ptr ds:[KERNEL_HANDLE], 0FFFFh
@@3:	pop	si
	pop	es
	pop	ds
	ret
@@4:	mov	bx, word ptr ds:[BIND_KERNEL_POS]
	mov	ax, word ptr ds:[BIND_KERNEL_POS+2]
	mov	byte ptr cs:KERNEL_KEEP_BLOCK, 1
	call	LOAD_EXE_AT
	mov	byte ptr cs:KERNEL_KEEP_BLOCK, 0
	mov	word ptr ds:[KERNEL_START_IP], bx
	mov	word ptr ds:[KERNEL_START_CS], ax
	mov	word ptr es:[si+PB_KERNEL_IP], bx
	mov	word ptr es:[si+PB_KERNEL_CS], ax
	mov	ax, word ptr cs:KERNEL_LOAD_SEG
	mov	word ptr es:[si+PB_KERNEL_SEG], ax
	mov	word ptr cs:KERNEL_SEG_LOADED, ax
	mov	ax, word ptr cs:KERNEL_IMAGE_PARAS
	mov	word ptr es:[si+PB_KERNEL_PARAS], ax
	ret

; READ_BIND_RECORD: the program's own EXE header read (OWN_EXE_HEADER, "MZ") and the binder's
; record 200h bytes before the header's end read into BIND_SIGNATURE (10h bytes: "AI",
; BIND_KERNEL_POS, BIND_IMAGE_POS); AX 0 when it is there, FFFFh when not (or on a DOS error).
READ_BIND_RECORD:	mov	dx, offset OWN_EXE_HEADER
	mov	cx, 24h
	mov	bx, word ptr ds:[KERNEL_HANDLE]
	mov	ah, DOS_READ
	int	21h
	jae	@@1
	jmp	@@7
@@1:	mov	bx, dx
	mov	ax, word ptr [bx]
	cmp	ax, 'ZM'
	je	@@2
	jmp	@@7
@@2:	mov	bx, word ptr ds:[OWN_HDR_PARAGRAPHS]
	cmp	bx, 20h
	jg	@@3
	jmp	@@7
@@3:	sub	bx, 20h
	mov	al, 4
	call	SHIFT_LEFT_32
	mov	cx, ax
	mov	dx, bx
	xor	al, al
	mov	bx, word ptr ds:[KERNEL_HANDLE]
	mov	ah, DOS_SEEK
	int	21h
	jae	@@4
	jmp	@@7
@@4:	mov	cx, 10h
	mov	dx, offset BIND_SIGNATURE
	mov	ah, DOS_READ
	int	21h
	jae	@@5
	jmp	@@7
@@5:	cmp	word ptr ds:[BIND_SIGNATURE], 'IA'
	je	@@6
	jmp	@@7
@@6:	mov	ax, 0
	jmp	@@8
@@7:	mov	ax, 0FFFFh
@@8:	ret

; LOAD_KERNEL_IMAGE: the kernel image at BIND_IMAGE_POS in the program's own file loaded
; (LOAD_EXE_AT, its block not kept); KERNEL_FAR_ENTRY set to its start segment with offset 0 and
; KERNEL_UNLOCATED cleared.
LOAD_KERNEL_IMAGE:	mov	word ptr ds:[KERNEL_EXTRA_PARAS], 0
	mov	bx, word ptr ds:[BIND_IMAGE_POS]
	mov	ax, word ptr ds:[BIND_IMAGE_POS+2]
	call	LOAD_EXE_AT
	xor	bx, bx
	mov	word ptr ds:[KERNEL_FAR_ENTRY], bx
	mov	word ptr ds:[KERNEL_FAR_ENTRY+2], ax
	mov	byte ptr ds:[KERNEL_UNLOCATED], 0
	ret

; PROGRAM_PATH: AX:BX = the program's own path, after its environment.
PROGRAM_PATH:	push	es
	mov	ah, DOS_GET_PSP
	int	21h
	mov	es, bx
	mov	ax, word ptr es:[PSP_ENVIRONMENT]
	mov	es, ax
	xor	di, di
	xor	al, al
@@1:	mov	cx, 0FFFFh
	repne scasb
	cmp	al, byte ptr es:[di]
	je	@@2
	jmp	@@1
@@2:	add	di, 3
	mov	ax, es
	mov	bx, di
	pop	es
	ret

; OPEN_OWN_FILE: the program's own file opened (OWN_PATH, from PROGRAM_PATH) and its bind record
; read (READ_BIND_RECORD): AX = the handle (left open in KERNEL_HANDLE) when there is a record
; with a kernel position (BIND_KERNEL_POS's high word not FFFFh); else the file closed and AX
; FFFFh. A harmless bug: the pop es at (*1) has no push and takes the return address of call
; @@1, so the ret returns straight to the caller with ES 090Ah.
OPEN_OWN_FILE:	call	PROGRAM_PATH
	mov	word ptr ds:[OWN_PATH], bx
	mov	word ptr ds:[OWN_PATH+2], ax
	call	@@1
	ret
@@1:	mov	bx, word ptr ds:[OWN_PATH]
	mov	ax, word ptr ds:[OWN_PATH+2]
	push	ds
	mov	ds, ax
	mov	dx, bx
	xor	al, al
	mov	ah, DOS_OPEN
	int	21h
	pop	ds
	jae	@@2
	mov	ax, 0FFFFh
	jmp	@@7
@@2:	mov	word ptr ds:[KERNEL_HANDLE], ax
	mov	bx, ax
	call	READ_BIND_RECORD
	cmp	ax, 0FFFFh
	jne	@@3
	jmp	@@5
@@3:	mov	bx, word ptr ds:[BIND_KERNEL_POS]
	mov	ax, word ptr ds:[BIND_KERNEL_POS+2]
	cmp	ax, 0FFFFh
	jne	@@4
	jmp	@@5
@@4:	jmp	@@6
@@5:	mov	bx, word ptr ds:[KERNEL_HANDLE]
	mov	ah, DOS_CLOSE
	int	21h
	mov	ax, 0FFFFh
	jmp	@@7
@@6:	mov	ax, word ptr ds:[KERNEL_HANDLE]
@@7:	pop	es	; (*1)
	ret

; QUERY_KERNEL_RESIDENT: the resident kernel's INT 21h hook asked (AH=2Bh with CX:DX = "AI?A");
; the answer is not used (every register is restored and both branches go on).
QUERY_KERNEL_RESIDENT:	push	ax
	push	bx
	push	cx
	push	dx
	mov	cx, 'AI'
	mov	dx, 413Fh
	mov	ah, DOS_SET_DATE
	int	21h
	cmp	al, 0FFh
	jne	@@1
	jmp	@@1
@@1:	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

; FIND_KERNEL_FILE: carry unless the kernel is found in the program's own file.
FIND_KERNEL_FILE:	call	QUERY_KERNEL_RESIDENT
	call	OPEN_OWN_FILE
	cmp	ax, 0FFFFh
	je	@@1
	clc
	ret
@@1:	stc
	ret

; OPEN_KERNEL: the kernel file opened ("Cannot open kernel").
OPEN_KERNEL:	mov	bx, word ptr ds:[OWN_PATH]
	mov	ax, word ptr ds:[OWN_PATH+2]
	push	ds
	mov	ds, ax
	mov	dx, bx
	xor	al, al
	mov	ah, DOS_OPEN
	int	21h
	jae	@@2
	push	cs
	pop	ds
	jmp	@@1
MSG_OPEN_KERNEL	equ	$
	db	'Cannot open kernel$'
@@1:	mov	dx, offset MSG_OPEN_KERNEL
	jmp	FATAL_MESSAGE
@@2:	pop	ds
	mov	word ptr ds:[KERNEL_HANDLE], ax
	ret

; CLOSE_KERNEL: the kernel file closed ("Error closing file"). It is followed (*1) by code
; nothing reaches: the loader's UPPER_CASE, the CX bytes at DS:SI made upper case.
CLOSE_KERNEL:	mov	bx, word ptr ds:[KERNEL_HANDLE]
	cmp	bx, -1
	je	@@3
	mov	ah, DOS_CLOSE
	int	21h
	jae	@@2
	push	cs
	pop	ds
	jmp	@@1
MSG_CLOSE_FILE	equ	$
	db	'Error closing file$'
@@1:	mov	dx, offset MSG_CLOSE_FILE
	jmp	FATAL_MESSAGE
@@2:	mov	word ptr ds:[KERNEL_HANDLE], 0FFFFh
@@3:	ret
	push	si	; (*1)
	push	cx
	push	ax
	cld
@@4:	cmp	cx, 0
	jle	@@6
	mov	al, byte ptr [si]
	cmp	al, 61h
	jb	@@5
	cmp	al, 7Ah
	ja	@@5
	sub	al, 20h
@@5:	mov	byte ptr [si], al
	inc	si
	dec	cx
	jmp	@@4
@@6:	pop	ax
	pop	cx
	pop	si
	ret

; ERROR_NO_KERNEL: "OS/x86: Cannot find operating system kernel". It is followed (*1) by code
; nothing reaches: the loader's _KERNEL_START without its FIND_KERNEL call.
ERROR_NO_KERNEL:	push	cs
	pop	ds
	jmp	@@1
MSG_NO_KERNEL	equ	$
	db	'OS/x86: Cannot find operating system kernel$'
@@1:	mov	dx, offset MSG_NO_KERNEL
	jmp	FATAL_MESSAGE
	cmp	byte ptr cs:KERNEL_NOT_RESIDENT, 0	; (*1)
	jne	@@2
	call	@@3
	mov	ax, 0
	retf
@@2:	call	LOAD_KERNEL
	call	@@3
	mov	ax, 0
	jmp	dword ptr cs:KERNEL_FAR_ENTRY
@@3:	mov	bx, seg DRIVER_HEADER
	mov	cx, seg DRIVER_HEADER
	mov	si, offset DOS_ALLOC_FAR
	mov	di, offset DOS_FREE_FAR
	mov	ax, 0FFFFh
	call	dword ptr cs:KERNEL_FAR_ENTRY
	ret

; The entries for a program that has the driver linked in (this one uses only the first): far
; routines that load the kernel if that has not been done (ENSURE_KERNEL_LOADED) and go on, through
; KERNEL_FAR_ENTRY, to the far service in their name (SVC_TABLE; BIND_KERNEL makes KERNEL_FAR_ENTRY
; SVC_ENTRY).
; CALL_SVC_DATA_AREA, which LOAD_KERNEL calls, returns DX:AX 0 when no kernel is found; the others
; then end the program (ERROR_NO_KERNEL).
CALL_SVC_DATA_AREA:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0
	je	@@1
	call	ENSURE_KERNEL_LOADED
	jae	@@1
	xor	dx, dx
	xor	ax, ax
	retf
@@1:	mov	ax, SF_DATA_AREA
	jmp	dword ptr cs:KERNEL_FAR_ENTRY

SVC_STUB	macro	service
	local	loaded
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0
	je	loaded
	call	ENSURE_KERNEL_LOADED
	jae	loaded
	call	ERROR_NO_KERNEL
loaded:	mov	ax, service
	jmp	dword ptr cs:KERNEL_FAR_ENTRY
	endm
CALL_SVC_VERSION:	SVC_STUB	SF_VERSION
CALL_SVC_PACKET_SIZE:	SVC_STUB	SF_PACKET_SIZE
CALL_SVC_EXEC:	SVC_STUB	SF_EXEC
CALL_SVC_READ_DESCRIPTOR:	SVC_STUB	SF_READ_DESCRIPTOR
CALL_SVC_RUN_TASK:	SVC_STUB	SF_RUN_TASK
CALL_SVC_STEP_TASK:	SVC_STUB	SF_STEP_TASK
CALL_SVC_UNUSED:	SVC_STUB	8
CALL_SVC_READ_MAPPED:	SVC_STUB	SF_READ_MAPPED
CALL_SVC_WRITE_MAPPED:	SVC_STUB	SF_WRITE_MAPPED
CALL_SVC_GET_VALUE_2:	SVC_STUB	SF_GET_VALUE_2
CALL_SVC_SET_VALUE_2:	SVC_STUB	SF_SET_VALUE_2
CALL_SVC_GET_VALUE:	SVC_STUB	SF_GET_VALUE
CALL_SVC_SET_VALUE:	SVC_STUB	SF_SET_VALUE
CALL_SVC_GET_GDT_ALIAS:	SVC_STUB	SF_GET_GDT_ALIAS
CALL_SVC_GET_LAST_ERROR:	SVC_STUB	SF_GET_LAST_ERROR
CALL_SVC_CHECK_HANDLE:	SVC_STUB	SF_CHECK_HANDLE
CALL_SVC_SELECTOR_TO_LINEAR:	SVC_STUB	SF_SELECTOR_TO_LINEAR
CALL_SVC_SELECTOR_TO_LINEAR_JUMP:	SVC_STUB	SF_SELECTOR_TO_LINEAR_JUMP
CALL_SVC_READ_LINEAR:	SVC_STUB	SF_READ_LINEAR
CALL_SVC_WRITE_LINEAR:	SVC_STUB	SF_WRITE_LINEAR
CALL_SVC_SET_INT16_HOOK:	SVC_STUB	SF_SET_INT16_HOOK
CALL_SVC_OPEN_SLOT:	SVC_STUB	SF_OPEN_SLOT
CALL_SVC_GET_CLIENT_TSS:	SVC_STUB	SF_GET_CLIENT_TSS
CALL_SVC_CLOSE_SLOT:	SVC_STUB	SF_CLOSE_SLOT
CALL_SVC_QUEUE_PENDING:	SVC_STUB	SF_QUEUE_PENDING
CALL_SVC_SET_CALLBACK:	SVC_STUB	SF_SET_CALLBACK
CALL_SVC_CALL_PM_CALLBACK:	SVC_STUB	SF_CALL_PM_CALLBACK
CALL_SVC_SET_RETRIES:	SVC_STUB	SF_SET_RETRIES
CALL_SVC_NAME_ADD:	SVC_STUB	SF_NAME_ADD
CALL_SVC_NAME_SET_VALUE:	SVC_STUB	SF_NAME_SET_VALUE
CALL_SVC_NAME_GET_VALUE:	SVC_STUB	SF_NAME_GET_VALUE
CALL_SVC_NAME_ADD_2:	SVC_STUB	SF_NAME_ADD_2
CALL_SVC_SET_MODE:	SVC_STUB	SF_SET_MODE
CALL_SVC_GET_MODE:	SVC_STUB	SF_GET_MODE

; SHIFT_RIGHT_32, SHIFT_LEFT_32: 32-bit shifts.
; SHIFT_RIGHT_32: AX:BX shifted right by CL, only the low word kept: BX gets it, AX is cleared (CH
; is changed). SHR_32 is the same code.
SHIFT_RIGHT_32:	mov	ch, cl
	shr	bx, cl
	mov	cl, 10h
	sub	cl, ch
	shl	ax, cl
	or	bx, ax
	xor	ax, ax
	ret
; SHIFT_LEFT_32: BX shifted left by AL into AX:BX (AX's value at entry is not used). SHL_32
; is the same code.
SHIFT_LEFT_32:	push	cx
	mov	cl, al
	mov	ch, al
	mov	ax, bx
	shl	bx, cl
	mov	cl, 10h
	sub	cl, ch
	shr	ax, cl
	pop	cx
	ret
	db	15 dup (0)
; SVC_TABLE: the far routines of SVC_ENTRY, as offset and segment pairs
SVC_TABLE	dw	offset SVC_INIT, seg DRIVER_HEADER
	dw	offset SVC_VERSION, seg DRIVER_HEADER
	dw	offset SVC_PACKET_SIZE, seg DRIVER_HEADER
	dw	offset SVC_EXEC, seg DRIVER_HEADER
	dw	offset SVC_READ_DESCRIPTOR, seg DRIVER_HEADER
	dw	offset SVC_RUN_TASK, seg DRIVER_HEADER
	dw	offset SVC_STEP_TASK, seg DRIVER_HEADER
	dw	offset SVC_UNUSED, seg DRIVER_HEADER
	dw	offset SVC_UNUSED, seg DRIVER_HEADER
	dw	offset SVC_READ_MAPPED, seg DRIVER_HEADER
	dw	offset SVC_WRITE_MAPPED, seg DRIVER_HEADER
	dw	offset SVC_GET_VALUE_2, seg DRIVER_HEADER
	dw	offset SVC_SET_VALUE_2, seg DRIVER_HEADER
	dw	offset SVC_GET_VALUE, seg DRIVER_HEADER
	dw	offset SVC_SET_VALUE, seg DRIVER_HEADER
	dw	offset SVC_GET_GDT_ALIAS, seg DRIVER_HEADER
	dw	offset SVC_GET_LAST_ERROR, seg DRIVER_HEADER
	dw	offset SVC_CHECK_HANDLE, seg DRIVER_HEADER
	dw	offset SVC_SELECTOR_TO_LINEAR, seg DRIVER_HEADER
	dw	offset SVC_SELECTOR_TO_LINEAR_JUMP, seg DRIVER_HEADER
	dw	offset SVC_READ_LINEAR, seg DRIVER_HEADER
	dw	offset SVC_WRITE_LINEAR, seg DRIVER_HEADER
	dw	offset SVC_SET_INT16_HOOK, seg DRIVER_HEADER
	dw	offset SVC_OPEN_SLOT, seg DRIVER_HEADER
	dw	offset SVC_UNUSED, seg DRIVER_HEADER
	dw	offset SVC_DATA_AREA, seg DRIVER_HEADER
	dw	offset SVC_GET_CLIENT_TSS, seg DRIVER_HEADER
	dw	offset SVC_CLOSE_SLOT, seg DRIVER_HEADER
	dw	offset SVC_QUEUE_PENDING, seg DRIVER_HEADER
	dw	offset SVC_SET_CALLBACK, seg DRIVER_HEADER
	dw	offset SVC_CALL_PM_CALLBACK, seg DRIVER_HEADER
	dw	offset SVC_SET_RETRIES, seg DRIVER_HEADER
	dw	offset SVC_NAME_ADD, seg DRIVER_HEADER
	dw	offset SVC_NAME_SET_VALUE, seg DRIVER_HEADER
	dw	offset SVC_NAME_GET_VALUE, seg DRIVER_HEADER
	dw	offset SVC_NAME_ADD_2, seg DRIVER_HEADER
	dw	offset SVC_SET_MODE, seg DRIVER_HEADER
	dw	offset SVC_GET_MODE, seg DRIVER_HEADER
; SVC_ENTRY: the driver's far service entry (the pointer DEVICE_IOCTL_OUTPUT gives out, and the one
; DRV_START's first jump is patched to): AX FFFFh is SVC_SET_DOS_ENTRIES; else AX without its top
; bit picks a far routine in SVC_TABLE (0 to 25h; the check lets 26h through, a bug: the ja at
; (*1) should be jae, and 26h jumps through SVC_ENTRY's own code bytes); others return AX 1.
SVC_ENTRY:	cmp	ax, 0FFFFh
	jne	@@1
	call	SVC_SET_DOS_ENTRIES
	retf
@@1:	mov	bx, ax
	and	bx, 7FFFh
	shl	bx, 1
	shl	bx, 1
	cmp	bx, (SF_GET_MODE+1)*4
	ja	@@2	; (*1)
	jmp	dword ptr cs:[bx+SVC_TABLE]
@@2:	mov	ax, 1
	retf
; SVC_SET_DOS_ENTRIES: DOS_ALLOC_ENTRY and DOS_FREE_ENTRY, through which the driver calls DOS
; functions 48h and 49h, replaced by BX:SI and CX:DI, and the transfer target and packet
; callback switched off (CLEAR_TARGET_AND_CALLBACK).
SVC_SET_DOS_ENTRIES:	mov	word ptr cs:DOS_ALLOC_ENTRY+FP_SEG, bx
	mov	word ptr cs:DOS_FREE_ENTRY+FP_SEG, cx
	mov	word ptr cs:DOS_ALLOC_ENTRY, si
	mov	word ptr cs:DOS_FREE_ENTRY, di
	call	CLEAR_TARGET_AND_CALLBACK
	ret
	ret	; (not reached)
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; DOS_ALLOC_FAR, DOS_FREE_FAR: INT 21h as a far routine: what DOS_ALLOC_ENTRY and DOS_FREE_ENTRY
; point at until SVC_SET_DOS_ENTRIES replaces them.
DOS_ALLOC_FAR:	int	21h
	retf
DOS_FREE_FAR:	int	21h
	retf

	db	0Ah dup (0)
DRIVER_STARTED	db	0	; 1 when DRIVER_INIT has run
XMS_ENTRY	dd	0	; the XMS driver's far entry (INT 2Fh function 4310h)
XMS_HANDLE	dw	0	; the XMS block taken for the kernel's pool, 0 for none

; DRIVER_INIT: the driver's set-up, run by SVC_INIT. COMM_AREA_SEG set; A20_INIT; 18 bytes from the
; kernel's entry copied to DRV_PM_CODE:26h (PM_POOL_BASE then cleared). The kernel's pool found:
; extended memory (VCPI, XMS, PC-98 or INT 15h function 88h, above any VDISK), its size taken from
; the BIOS by the XMS block or the INT 15h hook at (*2); or, with PARAM_CONV_POOL or no extended
; memory (trace TM_NO_EXTENDED_MEMORY), three quarters of the largest DOS block. The kernel image
; moved into the pool when PARAM_LOAD_HIGH is set (AX 0Ah if it does not fit or the move fails). The
; conventional block taken; the parameter block (92h bytes from A1h) copied to the communication
; area's 58h; PACKET_TABLE_INIT, MACHINE_INIT, the coprocessor looked for (COMM_FPU_PRESENT),
; ENTER_PROTECTED, request KRQ_RUN_TASK, RT_RESET sent and waited for (PSP_RESET). AX 0.
DRIVER_INIT:	mov	bx, seg COMM_SEG_START
	mov	es, bx
	mov	word ptr ds:[COMM_AREA_SEG], bx
	call	@@68
	mov	byte ptr cs:DRIVER_STARTED, 1
	ret
@@1:	mov	bx, 0FFFFh
	mov	ah, DOS_ALLOC
	call	dword ptr cs:DOS_ALLOC_ENTRY
	shr	bx, 1
	mov	ax, bx
	shr	ax, 1
	add	bx, ax
	push	bx
	xor	ax, ax
	mov	ah, DOS_ALLOC
	call	dword ptr cs:DOS_ALLOC_ENTRY
	mov	bx, ax
	mov	al, 4
	call	SHL_32
	mov	word ptr ds:[PARAM_POOL_BASE], bx
	mov	word ptr ds:[PARAM_POOL_BASE+2], ax
	mov	word ptr ds:[PARAM_POOL_NEXT], bx
	mov	word ptr ds:[PARAM_POOL_NEXT+2], ax
	pop	bx
	mov	al, 4
	call	SHL_32
	mov	word ptr ds:[PARAM_POOL_SIZE], bx
	mov	word ptr ds:[PARAM_POOL_SIZE+2], ax
	ret
@@2:	cmp	byte ptr ds:[PARAM_CONV_POOL], 0
	je	@@3
	call	@@1
	jmp	@@4
@@3:	call	@@37
	mov	bx, word ptr ds:[PARAM_POOL_SIZE]
	mov	ax, word ptr ds:[PARAM_POOL_SIZE+2]
	or	ax, bx
	jne	@@4
	TRACE	TM_NO_EXTENDED_MEMORY
	call	@@1
	inc	byte ptr ds:[PARAM_CONV_POOL]
@@4:	ret
@@5:	mov	word ptr ds:[PARAM_LOW_MEM_TAKEN], 0
	mov	dx, word ptr ds:[PARAM_LOW_MEM_KB]
	cmp	dx, 0
	je	@@8
	mov	bx, 0FFFFh
	mov	ah, DOS_ALLOC
	call	dword ptr cs:DOS_ALLOC_ENTRY
	mov	cl, 6
	shr	bx, cl
	sub	bx, word ptr ds:[PARAM_LOW_MEM_LEAVE]
	cmp	bx, 0
	jle	@@8
	cmp	bx, dx
	jbe	@@6
	mov	bx, dx
@@6:	mov	word ptr ds:[PARAM_LOW_MEM_TAKEN], bx
	mov	cl, 6
	shl	bx, cl
	mov	ah, DOS_ALLOC
	call	dword ptr cs:DOS_ALLOC_ENTRY
	jb	@@7
	mov	word ptr ds:[PARAM_LOW_MEM_SEG], ax
	jmp	@@8
@@7:	mov	word ptr ds:[PARAM_LOW_MEM_TAKEN], 0
@@8:	ret
@@9:	push	es
	push	si
	push	ax
	push	bx
	push	cx
	mov	bx, word ptr ds:[COMM_AREA_SEG]
	mov	al, 4
	call	SHL_32
	mov	byte ptr ds:[MOVE_DST_BASE+2], al
	mov	word ptr ds:[MOVE_DST_BASE], bx
	mov	cx, 80h
	mov	ax, seg DRV_DATA_START
	mov	es, ax
	mov	si, offset DRV_DATA_START
	call	@@49
	pop	cx
	pop	bx
	pop	ax
	pop	si
	pop	es
	ret
@@10:	push	es
	push	si
	push	di
	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 64h
	je	@@11
	jmp	@@19
@@11:	xor	ax, ax
	xor	bx, bx
	mov	word ptr ds:[VDISK_TOP], bx
	mov	word ptr ds:[VDISK_TOP+2], ax
	call	@@9
	jb	@@15
	mov	di, 3
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	si, offset VDISK_NAME
	mov	cx, 4
	xor	ax, ax
	xor	bx, bx
	repe cmpsb
	jne	@@12
	mov	bx, word ptr es:[BS_VDISK_KB]
	mov	al, 0Ah
	call	SHL_32
@@12:	push	ax
	push	bx
	mov	bx, word ptr ds:[VDISK_TOP]
	mov	ax, word ptr ds:[VDISK_TOP+2]
	pop	dx
	pop	cx
	cmp	cx, ax
	jne	@@13
	cmp	dx, bx
	jbe	@@14
	mov	bx, dx
	jmp	short @@14
@@13:	jl	@@14
	mov	ax, cx
	mov	bx, dx
@@14:	mov	word ptr ds:[VDISK_TOP], bx
	mov	word ptr ds:[VDISK_TOP+2], ax
@@15:	xor	ax, ax
	mov	es, ax
	mov	es, word ptr es:[IVT_INT19_SEG]
	mov	di, 12h
	mov	si, offset VDISK_NAME
	mov	cx, 4
	xor	ax, ax
	xor	bx, bx
	repe cmpsb
	jne	@@16
	mov	al, byte ptr es:[VDISK_HDR_FREE+2]
	mov	bx, word ptr es:[VDISK_HDR_FREE]
@@16:	push	ax
	push	bx
	mov	bx, word ptr ds:[VDISK_TOP]
	mov	ax, word ptr ds:[VDISK_TOP+2]
	pop	dx
	pop	cx
	cmp	cx, ax
	jne	@@17
	cmp	dx, bx
	jbe	@@18
	mov	bx, dx
	jmp	short @@18
@@17:	jl	@@18
	mov	ax, cx
	mov	bx, dx
@@18:	mov	word ptr ds:[VDISK_TOP], bx
	mov	word ptr ds:[VDISK_TOP+2], ax
	or	ax, bx
	cmp	ax, 0
	je	@@19
	mov	bx, word ptr ds:[VDISK_TOP]
	mov	ax, word ptr ds:[VDISK_TOP+2]
	mov	word ptr ds:[EXT_MEM_BASE], bx
	mov	word ptr ds:[EXT_MEM_BASE+2], ax
	sub	al, 10h
	push	ax
	push	bx
	mov	bx, word ptr ds:[EXT_MEM_SIZE]
	mov	ax, word ptr ds:[EXT_MEM_SIZE+2]
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	mov	word ptr ds:[EXT_MEM_SIZE], bx
	mov	word ptr ds:[EXT_MEM_SIZE+2], ax
	jmp	@@21
@@19:	mov	es, word ptr ds:[COMM_AREA_SEG]
	xor	di, di
	call	@@22
	jae	@@20
	mov	ax, 10h
	xor	bx, bx
	mov	word ptr ds:[EXT_MEM_BASE], bx
	mov	word ptr ds:[EXT_MEM_BASE+2], ax
	jmp	@@21
@@20:	mov	word ptr ds:[EXT_MEM_BASE], bx
	mov	word ptr ds:[EXT_MEM_BASE+2], ax
	mov	bx, word ptr ds:[EXT_MEM_SIZE]
	mov	ax, word ptr ds:[EXT_MEM_SIZE+2]
	sub	bx, word ptr ds:[EXT_MEM_BASE]
	sbb	ax, word ptr ds:[EXT_MEM_BASE+2]
	mov	word ptr ds:[EXT_MEM_SIZE], bx
	mov	word ptr ds:[EXT_MEM_SIZE+2], ax
	add	word ptr ds:[EXT_MEM_SIZE+2], 10h
@@21:	xor	di, di
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	cx, 100h
	xor	ax, ax
	rep stosb
	pop	di
	pop	si
	pop	es
	ret
@@22:	push	si
	push	cx
	push	di
	mov	si, offset MICROSOFT_NAME
	mov	cx, 9
	cld
	repe cmpsb
	jne	@@25
	mov	di, MSR_FIRST
@@23:	cmp	word ptr es:[di+MSR_KB], 0
	je	@@24
	add	di, MSR_ENTRY_SIZE
	jmp	@@23
@@24:	sub	di, MSR_ENTRY_SIZE
	mov	bx, word ptr es:[di+MSR_KB]
	mov	al, 0Ah
	call	SHL_32
	add	bx, word ptr es:[di+MSR_BASE]
	adc	ax, word ptr es:[di+MSR_BASE+2]
	clc
	jmp	@@26
@@25:	stc
@@26:	pop	di
	pop	cx
	pop	si
	ret
@@27:	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 10h
	je	@@28
	mov	ah, 8
	call	dword ptr cs:XMS_ENTRY
	mov	bx, ax
	mov	al, 0Ah
	call	SHL_32
	jmp	@@31
@@28:	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 4
	je	@@29
	push	ds
	mov	ax, 40h
	mov	ds, ax
	mov	al, byte ptr ds:[FMR_EXT_MEMORY]
	xor	ah, ah
	shl	ax, 1
	xor	bx, bx
	pop	ds
	jmp	@@31
@@29:	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 60h
	je	@@30
	xor	ax, ax
	xor	bx, bx
	jmp	@@31
@@30:	mov	ah, 88h
	int	15h
	mov	bx, ax
	mov	al, 0Ah
	call	SHL_32
@@31:	mov	word ptr ds:[EXT_MEM_SIZE], bx
	mov	word ptr ds:[EXT_MEM_SIZE+2], ax
	ret
@@32:	mov	ax, seg COMM_SEG_START
	mov	es, ax
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0
	je	@@33
	call	far ptr VCPI_INIT
	push	ax
	push	bx
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	pop	bx
	pop	ax
	mov	word ptr ds:[EXT_MEM_BASE], bx
	mov	word ptr ds:[EXT_MEM_BASE+2], ax
	mov	word ptr ds:[EXT_MEM_SIZE], dx
	mov	word ptr ds:[EXT_MEM_SIZE+2], cx
	jmp	@@36
@@33:	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 10h
	je	@@34
	mov	ax, 4310h
	int	2Fh
	mov	word ptr cs:XMS_ENTRY, bx
	mov	word ptr cs:XMS_ENTRY+FP_SEG, es
@@34:	call	@@27
	cmp	ax, 0
	jne	@@35
	cmp	bx, 0
	jne	@@35
	jmp	@@36
@@35:	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 10h
	jne	@@36
	call	@@10
@@36:	ret
@@37:	call	@@32
	mov	bx, word ptr ds:[PARAM_POOL_BASE]
	mov	ax, word ptr ds:[PARAM_POOL_BASE+2]
	cmp	ax, 0
	jne	@@38
	cmp	bx, 0
	jne	@@38
	mov	bx, word ptr ds:[EXT_MEM_BASE]
	mov	ax, word ptr ds:[EXT_MEM_BASE+2]
@@38:	mov	word ptr ds:[PARAM_POOL_BASE], bx
	mov	word ptr ds:[PARAM_POOL_BASE+2], ax
	mov	word ptr ds:[PARAM_POOL_NEXT], bx
	mov	word ptr ds:[PARAM_POOL_NEXT+2], ax
	mov	bx, word ptr ds:[PARAM_POOL_SIZE]
	mov	ax, word ptr ds:[PARAM_POOL_SIZE+2]
	cmp	ax, 0
	jne	@@39
	cmp	bx, 0
	jne	@@39
	mov	bx, word ptr ds:[EXT_MEM_SIZE]
	mov	ax, word ptr ds:[EXT_MEM_SIZE+2]
@@39:	mov	word ptr ds:[PARAM_POOL_SIZE], bx
	mov	word ptr ds:[PARAM_POOL_SIZE+2], ax
	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 60h
	je	@@40
	ret
@@40:	mov	bx, word ptr ds:[EXT_MEM_BASE]
	mov	ax, word ptr ds:[EXT_MEM_BASE+2]
	add	bx, word ptr ds:[EXT_MEM_SIZE]
	adc	ax, word ptr ds:[EXT_MEM_SIZE+2]
	sub	bx, word ptr ds:[PARAM_POOL_BASE]
	sbb	ax, word ptr ds:[PARAM_POOL_BASE+2]
	cmp	ax, word ptr ds:[PARAM_POOL_SIZE+2]
	jne	@@41
	cmp	bx, word ptr ds:[PARAM_POOL_SIZE]
@@41:	jae	@@42
	mov	word ptr ds:[PARAM_POOL_SIZE], bx
	mov	word ptr ds:[PARAM_POOL_SIZE+2], ax
@@42:	ret

; SAVED_INT15: INT 15h's previous vector, then a word: the K of extended memory the hook below
; returns for function 88h (the BIOS's figure less the kernel's). INT15_HOOK after it is that
; hook, installed by DRIVER_INIT (INT15_HOOKED).
SAVED_INT15	db	6 dup (0)
INT15_HOOK	equ	$
	cmp	ah, 88h	; (*2)
	jne	@@43
	mov	ax, word ptr cs:SAVED_INT15+4
	iret
@@43:	jmp	dword ptr cs:SAVED_INT15
@@44:	push	ax
	push	bx
	push	cx
	push	dx
	push	ds
	push	es
	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 10h
	je	@@45
	mov	bx, word ptr ds:[PARAM_POOL_SIZE]
	mov	ax, word ptr ds:[PARAM_POOL_SIZE+2]
	push	cx
	mov	cl, 0Ah
	call	SHR_32_B
	pop	cx
	sub	bx, 40h
	mov	dx, bx
	push	cx
	mov	cl, 0Ah
	call	SHL_32_B
	pop	cx
	mov	word ptr ds:[PARAM_POOL_SIZE], bx
	mov	word ptr ds:[PARAM_POOL_SIZE+2], ax
	mov	ah, 9
	call	dword ptr cs:XMS_ENTRY
	mov	word ptr cs:XMS_HANDLE, dx
	mov	ah, 0Ch
	call	dword ptr cs:XMS_ENTRY
	mov	ax, dx
	mov	word ptr ds:[EXT_MEM_BASE], bx
	mov	word ptr ds:[EXT_MEM_BASE+2], ax
	mov	word ptr ds:[PARAM_POOL_BASE], bx
	mov	word ptr ds:[PARAM_POOL_BASE+2], ax
	mov	word ptr ds:[PARAM_POOL_NEXT], bx
	mov	word ptr ds:[PARAM_POOL_NEXT+2], ax
	jmp	@@48
@@45:	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 4
	je	@@46
	push	ds
	mov	ax, 40h
	mov	ds, ax
	mov	al, byte ptr ds:[FMR_EXT_MEMORY]
	xor	ah, ah
	shl	ax, 1
	xor	bx, bx
	mov	cx, seg DRV_DATA_START
	mov	ds, cx
	sub	bx, word ptr ds:[PARAM_POOL_SIZE]
	sbb	ax, word ptr ds:[PARAM_POOL_SIZE+2]
	mov	cx, 40h
	mov	ds, cx
	shr	ax, 1
	mov	byte ptr ds:[FMR_EXT_MEMORY], al
	pop	ds
	jmp	@@48
@@46:	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 60h
	je	@@47
	jmp	@@48
@@47:	mov	ax, 8800h
	int	15h
	mov	cx, ax
	mov	bx, word ptr ds:[PARAM_POOL_SIZE]
	mov	ax, word ptr ds:[PARAM_POOL_SIZE+2]
	push	cx
	mov	cl, 0Ah
	call	SHR_32_B
	pop	cx
	sub	cx, bx
	mov	word ptr cs:SAVED_INT15+4, cx
	mov	ax, DOS_GET_VECTOR*256+15h
	int	21h
	mov	word ptr cs:SAVED_INT15, bx
	mov	word ptr cs:SAVED_INT15+2, es
	mov	byte ptr ds:[INT15_HOOKED], 1
	push	cs
	pop	ds
	mov	dx, offset INT15_HOOK
	mov	ax, DOS_SET_VECTOR*256+15h
	int	21h
@@48:	pop	es
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@49:	push	ax
	mov	ah, 87h
	pushf
	cli
	int	15h
	or	ah, ah
	je	@@50
	stc
@@50:	lahf
	popf
	sahf
	pop	ax
	ret
@@51:	push	ds
	push	es
	mov	bx, word ptr ds:[PARAM_KERNEL_PARAS]
	mov	al, 4
	call	SHL_32
	cmp	ax, word ptr ds:[PARAM_POOL_SIZE+2]
	jne	@@52
	cmp	bx, word ptr ds:[PARAM_POOL_SIZE]
@@52:	jle	@@53
	stc
	jmp	@@66
@@53:	mov	es, word ptr ds:[COMM_AREA_SEG]
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0
	je	@@54
	call	far ptr VCPI_COPY_KERNEL
	jmp	@@65
@@54:	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 10h
	je	@@55
; The XMS move structure built here on the stack (BP points at it), for the XMS function 0Bh:
XMV_LENGTH	equ	0	; bytes to move (the kernel image), a dword
XMV_SRC_HANDLE	equ	4	; source handle, 0: conventional memory
XMV_SRC_OFFSET	equ	6	; source address, a real-mode far pointer (offset, then segment PARAM_KERNEL_SEG)
XMV_DST_HANDLE	equ	0Ah	; destination handle, the extended memory block's
XMV_DST_OFFSET	equ	0Ch	; offset in it, a dword (0)
	push	ds
	push	bp
	sub	sp, 10h
	mov	bp, sp
	mov	bx, word ptr ds:[PARAM_KERNEL_PARAS]
	mov	ax, word ptr ds:[PARAM_KERNEL_PARAS+2]
	push	cx
	mov	cl, 4
	call	SHL_32_B
	pop	cx
	mov	word ptr [bp+XMV_LENGTH], bx
	mov	word ptr [bp+XMV_LENGTH+2], ax
	mov	word ptr [bp+XMV_SRC_HANDLE], 0
	mov	word ptr [bp+XMV_SRC_OFFSET], 0
	mov	ax, word ptr ds:[PARAM_KERNEL_SEG]
	mov	word ptr [bp+XMV_SRC_OFFSET+2], ax
	mov	ax, word ptr cs:XMS_HANDLE
	mov	word ptr [bp+XMV_DST_HANDLE], ax
	mov	word ptr [bp+XMV_DST_OFFSET], 0
	mov	word ptr [bp+XMV_DST_OFFSET+2], 0
	push	ss
	pop	ds
	mov	si, bp
	mov	ah, 0Bh
	call	dword ptr cs:XMS_ENTRY
	add	sp, 10h
	pop	bp
	pop	ds
	jmp	@@65
@@55:	push	cx
	mov	cl, 1
	call	SHR_32_B
	pop	cx
	push	ax
	push	bx
	mov	bx, word ptr ds:[PARAM_KERNEL_SEG]
	mov	al, 4
	call	SHL_32
	mov	byte ptr ds:[MOVE_SRC_BASE+2], al
	mov	word ptr ds:[MOVE_SRC_BASE], bx
	mov	bx, word ptr ds:[PARAM_POOL_BASE]
	mov	ax, word ptr ds:[PARAM_POOL_BASE+2]
	mov	byte ptr ds:[MOVE_DST_BASE+2], al
	mov	word ptr ds:[MOVE_DST_BASE], bx
	mov	cx, seg DRV_DATA_START
	mov	es, cx
	mov	si, 0
	pop	bx
	pop	ax
@@56:	cmp	ax, 0
	je	@@57
	mov	cx, 7FFFh
	jmp	@@59
@@57:	cmp	bx, 7FFFh
	jbe	@@58
	mov	cx, 7FFFh
	jmp	@@59
@@58:	mov	cx, bx
@@59:	push	ax
	push	bx
	push	cx
	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 60h
	je	@@60
	push	dx
	mov	dx, offset MSG_FMR_NO_HIGH
	call	PRINT_STRING
	pop	dx
	jmp	@@66
@@60:	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 4
	je	@@61
	mov	bx, 0
	shl	cx, 1
	xor	si, si
	xor	di, di
	cld
	mov	ah, 90h
	cli
	int	1Fh
	sti
	jmp	@@62
@@61:	call	@@49
@@62:	pop	cx
	pop	bx
	pop	ax
	jae	@@63
	jmp	@@66
@@63:	sub	bx, cx
	sbb	ax, 0
	cmp	ax, 0
	jne	@@64
	cmp	bx, 0
	jne	@@64
	jmp	@@65
@@64:	push	ax
	push	bx
	shl	cx, 1
	add	word ptr ds:[MOVE_SRC_BASE], cx
	adc	byte ptr ds:[MOVE_SRC_BASE+2], 0
	add	word ptr ds:[MOVE_DST_BASE], cx
	adc	byte ptr ds:[MOVE_DST_BASE+2], 0
	pop	bx
	pop	ax
	jmp	@@56
@@65:	mov	es, word ptr ds:[PARAM_KERNEL_SEG]
	mov	ah, DOS_FREE
	call	dword ptr cs:DOS_FREE_ENTRY
	xor	ax, ax
	mov	word ptr cs:KERNEL_DOS_BLOCK, ax	; (*1)
	mov	bx, word ptr ds:[PARAM_KERNEL_PARAS]
	mov	al, 4
	call	SHL_32
	add	bx, word ptr ds:[PARAM_POOL_BASE]
	adc	ax, word ptr ds:[PARAM_POOL_BASE+2]
	mov	word ptr ds:[PARAM_POOL_NEXT], bx
	mov	word ptr ds:[PARAM_POOL_NEXT+2], ax
	mov	ax, seg SHL_32_C
	mov	es, ax
	mov	bx, word ptr ds:[PARAM_POOL_BASE]
	mov	ax, word ptr ds:[PARAM_POOL_BASE+2]
	mov	word ptr es:[PM_POOL_BASE], bx
	mov	word ptr es:[PM_POOL_BASE+2], ax
	clc
@@66:	pop	es
	pop	ds
	ret
@@67:	push	es
	push	ds
	push	ax
	push	bx
	push	si
	push	di
	mov	bx, word ptr ds:[PARAM_KERNEL_IP]
	mov	ax, word ptr ds:[PARAM_KERNEL_CS]
	mov	ds, ax
	mov	si, bx
	mov	ax, seg SHL_32_C	; (*4)
	mov	es, ax
	mov	di, offset DESCRIPTOR_TEMPLATE
	mov	cx, 9
	cld
	rep movsw
	xor	ax, ax
	mov	word ptr es:[PM_POOL_BASE], ax
	mov	word ptr es:[PM_POOL_BASE+2], ax
	pop	di
	pop	si
	pop	bx
	pop	ax
	pop	ds
	pop	es
	ret

; CONTEXT_SAVE: the coprocessor environment (FNSTENV, 14 bytes) DRIVER_INIT stores after FNINIT and
; FINCSTP and again after ENTER_PROTECTED; byte +3 (the status word's high byte) is compared with
; 0Ch to see whether the coprocessor kept its state (trace TM_NO_RELIABLE_FPU); 0 when there is no
; coprocessor.
CONTEXT_SAVE	db	0Eh dup (0)
@@68:	pushf
	pop	ax	; (*3)
	and	ax, 0FFFh
	push	ax
	popf
	mov	bx, word ptr ds:[PARAM_KERNEL_IP]
	mov	ax, word ptr ds:[PARAM_KERNEL_CS]
	call	A20_INIT
	call	@@67
	call	@@2
	cmp	byte ptr ds:[PARAM_CONV_POOL], 0
	jne	@@71
	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 10h
	je	@@70
	mov	es, word ptr ds:[COMM_AREA_SEG]
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0
	jne	@@69
	call	@@44
@@69:	jmp	@@71
@@70:	mov	es, word ptr ds:[COMM_AREA_SEG]
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0
	jne	@@71
	call	@@44
	call	@@77
@@71:	cmp	byte ptr ds:[PARAM_CONV_POOL], 0
	jne	@@72
	cmp	byte ptr ds:[PARAM_LOAD_HIGH], 0
	je	@@72
	call	@@51
	jae	@@72
	mov	ax, 0Ah
	jmp	@@76
@@72:	call	@@5
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	cx, 92h
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	si, offset PARAM_BLOCK
	mov	di, 58h
	push	cx
	and	cx, 1
	cld
	rep movsb
	pop	cx
	shr	cx, 1
	rep movsw
	call	PACKET_TABLE_INIT
	mov	si, offset PARAM_BLOCK
	mov	bx, es
	call	far ptr MACHINE_INIT
	push	es
	mov	es, word ptr ds:[COMM_AREA_SEG]
	call	@@80
	jae	@@73
	mov	byte ptr es:[COMM_FPU_PRESENT], 1
	wait
	fninit
	wait
	fincstp
	wait
	fnstenv	cs:CONTEXT_SAVE
	jmp	@@74
@@73:	mov	byte ptr cs:CONTEXT_SAVE+3, 0
	mov	byte ptr es:[COMM_FPU_PRESENT], 0
@@74:	pop	es
	call	ENTER_PROTECTED
	cmp	byte ptr cs:CONTEXT_SAVE+3, 0Ch
	jne	@@75
	wait
	fnstenv	cs:CONTEXT_SAVE
	cmp	byte ptr cs:CONTEXT_SAVE+3, 0Ch
	je	@@75
	TRACE	TM_NO_RELIABLE_FPU
@@75:	mov	bx, RT_RESET
	call	SEND_TASK_REQUEST
	call	PSP_RESET
	mov	ax, 0
@@76:	ret
@@77:	mov	bx, word ptr ds:[EXT_MEM_SIZE]
	mov	ax, word ptr ds:[EXT_MEM_SIZE+2]
	sub	bx, word ptr ds:[PARAM_POOL_SIZE]
	sbb	ax, word ptr ds:[PARAM_POOL_SIZE+2]
	je	@@79
	push	ax
	push	bx
	mov	bx, word ptr ds:[PARAM_POOL_BASE]
	mov	ax, word ptr ds:[PARAM_POOL_BASE+2]
	cmp	ax, word ptr ds:[EXT_MEM_BASE+2]
	jne	@@78
	cmp	bx, word ptr ds:[EXT_MEM_BASE]
@@78:	pop	bx
	pop	ax
	jne	@@79
	add	bx, word ptr ds:[PARAM_POOL_BASE]
	adc	ax, word ptr ds:[PARAM_POOL_BASE+2]
	mov	word ptr ds:[PARAM_POOL_BASE], bx
	mov	word ptr ds:[PARAM_POOL_BASE+2], ax
	mov	word ptr ds:[PARAM_POOL_NEXT], bx
	mov	word ptr ds:[PARAM_POOL_NEXT+2], ax
@@79:	ret
@@80:	push	ax
	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 64h
	je	@@81
	clc
	jmp	@@83
@@81:	int	11h
	test	ax, 2
	je	@@82
	stc
	jmp	@@83
@@82:	clc
@@83:	pop	ax
	ret
	db	8 dup (0)

; COPY_FROM_LINEAR, COPY_TO_LINEAR: CX bytes copied between the linear address AX:BX and ES:DI.
; Below 1M directly; above, through the kernel (COPY_FROM_LINEAR: request KRQ_RUN_TASK, RT_READ with
; the COMM_COPY_* fields; COPY_TO_LINEAR: function 7 with the source in PK_AX:PK_BX, the address in
; PK_CX:PK_DX and the count in PK_SI), waited for by PSP_SYNC. DS must be the driver's data.
COPY_FROM_LINEAR:	push	ds
	push	di
	push	si
	push	cx
	push	cx
	push	ax
	push	bx
	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	cmp	ax, 0
	jne	@@1
	mov	ds, bx
	pop	bx
	pop	ax
	pop	cx
	mov	si, bx
	and	si, 0Fh
	push	cx
	and	cx, 1
	cld
	rep movsb
	pop	cx
	shr	cx, 1
	rep movsw
	jmp	@@2
@@1:	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ds, word ptr ds:[COMM_AREA_SEG]
	pop	bx
	pop	ax
	mov	word ptr ds:[COMM_COPY_LINEAR_LO], bx
	mov	word ptr ds:[COMM_COPY_LINEAR_HI], ax
	mov	word ptr ds:[COMM_COPY_DEST_SEG], es
	mov	word ptr ds:[COMM_COPY_DEST_OFF], di
	pop	word ptr ds:[COMM_COPY_COUNT]
	push	ds
	push	es
	pop	ds
	pop	es
	mov	bx, RT_READ
	call	SEND_TASK_REQUEST
	call	PSP_SYNC
	push	ds
	push	es
	pop	ds
	pop	es
@@2:	pop	cx
	pop	si
	pop	di
	pop	ds
	ret
; COPY_TO_LINEAR: CX bytes from ES:DI copied to the linear address AX:BX.
COPY_TO_LINEAR:	push	es
	push	ds
	push	di
	push	si
	push	ax
	push	bx
	push	cx
	push	dx
	push	cx
	push	ax
	push	bx
	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	cmp	ax, 0
	jne	@@1
	mov	ds, bx
	pop	bx
	pop	ax
	pop	cx
	mov	si, bx
	and	si, 0Fh
	push	ds
	push	es
	pop	ds
	pop	es
	xchg	si, di
	push	cx
	and	cx, 1
	cld
	rep movsb
	pop	cx
	shr	cx, 1
	rep movsw
	push	ds
	push	es
	pop	ds
	pop	es
	jmp	@@2
@@1:	mov	cx, es
	mov	dx, di
	mov	ax, seg DRV_DATA_START
	mov	es, ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	al, PF_REQUEST
	call	SELECT_PACKET
	mov	word ptr es:[di+PK_REQUEST], KRQ_RUN_TASK
	mov	word ptr es:[di+PK_FUNCTION], RT_WRITE
	mov	word ptr es:[di+PK_AX], cx
	mov	word ptr es:[di+PK_BX], dx
	pop	word ptr es:[di+PK_DX]
	pop	word ptr es:[di+PK_CX]
	pop	word ptr es:[di+PK_SI]
	call	QUEUE_PACKET
	call	PSP_SYNC
@@2:	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	si
	pop	di
	pop	ds
	pop	es
	ret
	db	5 dup (0)

; PSP_RESET, PSP_SYNC: the kernel's answer waited for (WAIT_FOR_KERNEL with WAIT_MODE, which serves
; the kernel's requests meanwhile), with the PSP the program last had made current first.
; PSP_RESET (DRIVER_INIT's wait after request 2) first sets ACTIVE_PSP 0 and BASE_LINK_STATE 4.
PSP_RESET:	push	ds
	push	cx
	push	ax
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	word ptr ds:[ACTIVE_PSP], 0
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	word ptr ds:[BASE_LINK_STATE], 4
	call	PSP_SYNC
	pop	ax
	pop	cx
	pop	ds
	ret
; PSP_SYNC: ACTIVE_PSP made DOS's current PSP (50h) if set, then WAIT_FOR_KERNEL (AL = WAIT_MODE). AH
; 0 (the answer came): BASE_LINK_STATE 2 and ACTIVE_PSP 0. AH 1 (only with WAIT_MODE 2: one of the
; kernel's requests served, the answer still to come): DOS's current PSP (51h) kept in ACTIVE_PSP.
; Then A20_RESTORE. RESUME_TASK, STEP_TASK, the linear copies and the others use it as
; their wait.
PSP_SYNC:	push	ds
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	pushf
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	bx, word ptr ds:[ACTIVE_PSP]
	cmp	bx, 0
	je	@@1
	mov	ah, DOS_SET_PSP
	int	21h
@@1:	mov	al, byte ptr ds:[WAIT_MODE]
	call	WAIT_FOR_KERNEL
	cmp	ah, 1
	je	@@2
	mov	word ptr ds:[BASE_LINK_STATE], 2
	mov	word ptr ds:[ACTIVE_PSP], 0
	jmp	@@3
@@2:	mov	ah, DOS_CURRENT_PSP
	int	21h
	mov	word ptr ds:[ACTIVE_PSP], bx
@@3:	call	A20_RESTORE
	popf
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	ds
	ret

; RESUME_TASK, STEP_TASK, END_TASK: the client task run, single-stepped or ended through the kernel
; (request KRQ_RUN_TASK, the kernel's KSERVE_RUN_TASK), waited for (PSP_SYNC).
; RESUME_TASK: the task AX run by the kernel until it answers: COMM_CLIENT_TSS = AX; when
; BASE_LINK_STATE is 2 (the last run was answered), request KRQ_RUN_TASK, RT_RUN (the kernel jumps
; back into the task) is sent first and the state made 0; then the answer is waited for (PSP_SYNC).
; The vectors are hooked meanwhile unless the state was 0 (VECTOR_HOOK_ALL, VECTOR_RESTORE_ALL). AX
; = COMM_EXIT_REASON.
RESUME_TASK:	push	es
	push	bx
	push	ax
	mov	ax, word ptr ds:[COMM_AREA_SEG]
	mov	es, ax
	cmp	word ptr ds:[BASE_LINK_STATE], 0
	je	@@1
	call	VECTOR_HOOK_ALL
@@1:	cmp	word ptr ds:[BASE_LINK_STATE], 2
	jne	@@2
	pop	ax
	push	ax
	mov	word ptr es:[COMM_CLIENT_TSS], ax
	mov	word ptr ds:[BASE_LINK_STATE], 0
	mov	bx, RT_RUN
	call	SEND_TASK_REQUEST
@@2:	pop	ax
	mov	word ptr es:[COMM_CLIENT_TSS], ax
	call	PSP_SYNC
	cmp	word ptr ds:[BASE_LINK_STATE], 0
	je	@@3
	call	VECTOR_RESTORE_ALL
@@3:	mov	ax, word ptr es:[COMM_EXIT_REASON]
	pop	bx
	pop	es
	ret
BRR_TSS	equ	-2	; AX at entry: the client TSS, put in COMM_CLIENT_TSS for each try
; STEP_TASK: the task AX single-stepped up to CX times. Each time: COMM_CLIENT_TSS = AX,
; BASE_LINK_STATE 0, request KRQ_RUN_TASK, RT_STEP (the kernel sets the trap flag and resumes the
; task) and its answer waited for (PSP_SYNC). It goes on while the stop is the debug trap
; (COMM_EXIT_REASON 101h) and COMM_CLIENT_TSS is still AX. The vectors are hooked meanwhile. AX 0
; after a debug trap, else COMM_EXIT_REASON; CX = the steps not done. RETRY_COUNTER is not read.
STEP_TASK:	push	es
	push	bx
	push	bp
	mov	bp, sp
	sub	sp, 2
	mov	word ptr [bp+BRR_TSS], ax
	mov	ax, word ptr ds:[COMM_AREA_SEG]
	mov	es, ax
	push	cx
	call	VECTOR_HOOK_ALL
	pop	cx
@@1:	push	cx
	mov	ax, word ptr [bp+BRR_TSS]
	mov	word ptr es:[COMM_CLIENT_TSS], ax
	mov	word ptr ds:[BASE_LINK_STATE], 0
	mov	bx, RT_STEP
	call	SEND_TASK_REQUEST
	call	PSP_SYNC
	pop	cx
	dec	cx
	mov	ax, word ptr es:[COMM_EXIT_REASON]
	cmp	ax, 101h
	je	@@2
	jmp	@@3
@@2:	mov	ax, word ptr [bp+BRR_TSS]
	cmp	ax, word ptr es:[COMM_CLIENT_TSS]
	jne	@@3
	cmp	cx, 0
	jne	@@1
@@3:	push	cx
	cmp	word ptr ds:[BASE_LINK_STATE], 0
	je	@@4
	call	VECTOR_RESTORE_ALL
@@4:	mov	ax, word ptr es:[COMM_EXIT_REASON]
	cmp	ax, 101h
	jne	@@5
	mov	ax, 0
@@5:	pop	cx
	mov	sp, bp
	pop	bp
	pop	bx
	pop	es
	ret
; END_TASK: the program ended. Nothing when BASE_LINK_STATE is 4. When it is 2 (the task stopped):
; request KRQ_RUN_TASK, RT_DESTROY (the kernel's DESTROY_TASK and PROGRAM_ENDED) with
; COMM_CLIENT_TSS = AX, the vectors hooked meanwhile. When it is 0 (a run still outstanding): a
; request KRQ_END_TASK packet with PK_AX = AX (the kernel's KSERVE_END_TASK: another task destroyed,
; the current one made to return to its PSP:0), its answer waited for. Then BASE_LINK_STATE 4.
END_TASK:	mov	es, word ptr ds:[COMM_AREA_SEG]
	cmp	word ptr ds:[BASE_LINK_STATE], 4
	jne	@@1
	jmp	@@4
@@1:	cmp	word ptr ds:[BASE_LINK_STATE], 2
	jne	@@2
	mov	word ptr es:[COMM_CLIENT_TSS], ax
	mov	word ptr ds:[BASE_LINK_STATE], 0
	call	VECTOR_HOOK_ALL
	mov	bx, RT_DESTROY
	call	SEND_TASK_REQUEST
	call	PSP_SYNC
	call	VECTOR_RESTORE_ALL
	jmp	@@4
@@2:	pushf
	cli
	push	ax
	mov	al, PF_REQUEST+PF_KEEP
	call	SELECT_PACKET
	jae	@@3
	TRACE	TM_NO_FREE_PACKET
@@3:	mov	word ptr es:[di+PK_REQUEST], KRQ_END_TASK	; (*2)
	pop	ax
	mov	word ptr es:[di+PK_AX], ax
	call	SEND_PACKET_WAIT
	call	FREE_PACKET
	popf
@@4:	mov	word ptr ds:[BASE_LINK_STATE], 4
	ret
	mov	ax, 2	; (not reached: no jump comes here) (*1)
	int	10h
	shr	bx, 1
	TRACE	TM_UNSUPPORTED_SERVICE
	mov	word ptr ds:[BASE_REQUEST_CODE], bx
	mov	word ptr ds:[BASE_LINK_STATE], 4
	mov	ax, 23h
	mov	sp, bp
	ret
; 32 MODULE_SLOTs (320h bytes), then LOAD_SLOT_FILE's EXE header and overlay block
; (SLOT_EXE_*, SLOT_OVL_*)
MODULE_SLOTS	db	344h dup (0)

; SLOT_ADDRESS, FIND_SLOT_BY_NAME, CLOSE_SLOT_BY_NAME, CLOSE_OWNER_SLOTS, CLOSE_SLOT, OPEN_SLOT,
; CALL_SLOT_HANDLER, ALLOC_SLOT: the table of 32 loaded-module slots (MODULE_SLOTS). Their loops run
; while the count is not above 20h, so they look at 33 slots, the last of them over LOAD_SLOT_FILE's
; EXE header buffer (a bug: jge was meant).
SLOT_ADDRESS:	push	ax
	mov	bl, size MODULE_SLOT
	mul	bl
	mov	bx, ax
	add	bx, offset MODULE_SLOTS
	pop	ax
	ret
; FIND_SLOT_BY_NAME: AX = the in-use, named slot (SL_FLAGS bits 0 and 1) whose name equals the
; string at AX:BX (letters a-z compared without case), FFFFh for none.
FIND_SLOT_BY_NAME:	push	es
	push	ds
	push	si
	push	di
	push	bx
	push	cx
	push	dx
	mov	ds, ax
	mov	cx, bx
	xor	dx, dx
	mov	bx, offset MODULE_SLOTS
@@1:	cmp	dx, 20h	; (*1)
	jg	@@7
	test	byte ptr cs:[bx+SL_FLAGS], 1
	je	@@6
	test	byte ptr cs:[bx+SL_FLAGS], 2
	je	@@6
	mov	si, cx
	mov	di, word ptr cs:[bx+SL_NAME]
	mov	es, word ptr cs:[bx+SL_NAME+2]
@@2:	mov	al, byte ptr [si]
	mov	ah, byte ptr es:[di]
	cmp	ax, 0
	jne	@@3
	mov	ax, dx
	jmp	@@8
@@3:	cmp	al, 61h
	jb	@@4
	cmp	al, 7Ah
	ja	@@4
	sub	al, 20h
@@4:	cmp	ah, 61h
	jb	@@5
	cmp	ah, 7Ah
	ja	@@5
	sub	ah, 20h
@@5:	cmp	al, ah
	jne	@@6
	inc	si
	inc	di
	jmp	@@2
@@6:	inc	dx
	add	bx, size MODULE_SLOT
	jmp	@@1
@@7:	mov	ax, 0FFFFh
@@8:	pop	dx
	pop	cx
	pop	bx
	pop	di
	pop	si
	pop	ds
	pop	es
	ret
; CLOSE_SLOT_BY_NAME: the slot of that name closed, if there is one.
CLOSE_SLOT_BY_NAME:	push	ax
	push	bx
	call	FIND_SLOT_BY_NAME
	cmp	ax, 0FFFFh
	jne	@@1
	jmp	@@2
@@1:	call	CLOSE_SLOT
@@2:	pop	bx
	pop	ax
	ret
; CLOSE_OWNER_SLOTS: every slot owned by BX closed. A bug: AX, the slot counter, is not cleared
; first: its only caller (SERVE_REAL_PSP function 2) leaves PK_FUNCTION, 2, in it, so a match
; at slot n makes CLOSE_SLOT (which finds its slot from AX) close slot n+2, and slot 31 is never
; looked at.
CLOSE_OWNER_SLOTS:	push	ax
	push	bx
	push	cx
	mov	cx, bx
	mov	bx, offset MODULE_SLOTS
@@1:	cmp	ax, 20h	; AX not cleared before (see above) (*1)
	jg	@@3
	cmp	word ptr cs:[bx+SL_OWNER_HI], 0
	jne	@@2
	cmp	word ptr cs:[bx+SL_OWNER], cx
	jne	@@2
	call	CLOSE_SLOT
@@2:	add	bx, size MODULE_SLOT
	inc	ax
	jmp	@@1
@@3:	pop	cx
	pop	bx
	pop	ax
	ret
; CLOSE_SLOT: the slot AX closed: its DOS block freed when SL_FLAGS bit 3 is set, the slot zeroed. A
; slot not in use, or a failed free, is fatal: traces TM_REMOTE_CALL_ERROR and TM_CANNOT_CONTINUE,
; then DOS function 4Ch with code 1.
CLOSE_SLOT:	push	ax
	push	bx
	push	cx
	push	es
	push	di
	call	SLOT_ADDRESS
	test	byte ptr cs:[bx+SL_FLAGS], 1
	jne	@@1
	TRACE	TM_REMOTE_CALL_ERROR
	TRACE	TM_CANNOT_CONTINUE
	mov	al, 1
	mov	ah, DOS_EXIT
	int	21h
@@1:	test	byte ptr cs:[bx+SL_FLAGS], 8
	je	@@2
	mov	es, word ptr cs:[bx+SL_BLOCK_SEG]
	mov	ah, DOS_FREE
	call	dword ptr cs:DOS_FREE_ENTRY
	jae	@@2
	TRACE	TM_REMOTE_CALL_ERROR
	TRACE	TM_CANNOT_CONTINUE
	mov	al, 1
	mov	ah, DOS_EXIT
	int	21h
@@2:	xor	ax, ax
	push	cs
	pop	es
	mov	cx, size MODULE_SLOT
	mov	di, bx
	cld
	rep stosb
	pop	di
	pop	es
	pop	cx
	pop	bx
	pop	ax
	ret
; SERVE_DOS_LOAD_SLOT: the module whose name is in the buffer found among the open slots or else
; loaded (LOAD_SLOT_FILE), then its handler called; its slot number comes back in PK_AX. PK_BX is 0,
; or 2 when it cannot be loaded.
SERVE_DOS_LOAD_SLOT	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	mov	word ptr es:[di+PK_BX], 0
	mov	ax, es
	mov	bx, si
	call	FIND_SLOT_BY_NAME
	cmp	ax, 0FFFFh
	jne	@@3
	mov	ax, es
	mov	bx, si
	call	LOAD_SLOT_FILE
	cmp	ax, 0FFFFh
	jne	@@3
	mov	word ptr es:[di+PK_BX], 2
	jmp	@@4
@@3:	mov	word ptr es:[di+PK_AX], ax
	push	ax
	call	CALL_SLOT_HANDLER
	pop	ax
	call	SLOT_ADDRESS
	mov	ax, word ptr cs:[bx+SL_ENTRY]
	or	ax, word ptr cs:[bx+SL_ENTRY+2]
	jne	@@4
	mov	word ptr cs:[bx+SL_ENTRY], dx
	mov	word ptr cs:[bx+SL_ENTRY+2], cx
@@4:	ret
OPS_OWNER_HI	equ	4	; put in slot +17h and returned in DX (0 from SVC_OPEN_SLOT)
OPS_OWNER	equ	6	; put in slot +15h, the owner CLOSE_OWNER_SLOTS compares (0 from SVC_OPEN_SLOT)
OPS_CALLER_ES	equ	8	; the ES the slot's entry is called with (slot +0Ch)
OPS_CALLER_DS	equ	0Ah	; the DS it is called with (slot +0Eh)
OPS_ENTRY_SEG	equ	0Ch	; the far entry called for each packet (slot +0): segment
OPS_ENTRY_OFF	equ	0Eh	; and offset
OPS_WORD_4	equ	10h	; put in slot +4 (0 from SVC_OPEN_SLOT; meaning not known)
OPS_HANDLER_SEG	equ	12h	; the handler CALL_SLOT_HANDLER calls (slot +8): segment
OPS_HANDLER_OFF	equ	14h	; and offset
OPS_NAME_SEG	equ	16h	; the module's name (slot +10h): segment
OPS_NAME_OFF	equ	18h	; and offset
; OPEN_SLOT: a free slot filled in from the arguments on the stack (OPS_*: the module's name, its
; far entry and handler, the ES and DS to call it with, the owner) and marked named (bit 1) and
; with ES and DS (bit 2). Nothing is loaded (that is LOAD_SLOT_FILE). AX 0 and DX = OPS_OWNER_HI on
; success, 32h when a slot of that name is open, 33h when none is free.
OPEN_SLOT:	push	bp
	mov	bp, sp
	push	si
	mov	ax, word ptr [bp+OPS_NAME_SEG]
	mov	bx, word ptr [bp+OPS_NAME_OFF]
	call	FIND_SLOT_BY_NAME
	cmp	ax, 0FFFFh
	je	@@1
	mov	ax, 32h
	jmp	@@3
@@1:	call	ALLOC_SLOT
	cmp	ax, 0FFFFh
	jne	@@2
	mov	ax, 33h
	jmp	@@3
@@2:	call	SLOT_ADDRESS
	or	byte ptr cs:[bx+SL_FLAGS], 2
	or	byte ptr cs:[bx+SL_FLAGS], 4
	mov	ax, word ptr [bp+OPS_ENTRY_OFF]
	mov	word ptr cs:[bx+SL_ENTRY], ax
	mov	cx, word ptr [bp+OPS_ENTRY_SEG]
	mov	word ptr cs:[bx+SL_ENTRY+2], cx
	mov	ax, word ptr [bp+OPS_WORD_4]
	mov	word ptr cs:[bx+SL_WORD_4], ax
	mov	ax, word ptr [bp+OPS_HANDLER_OFF]
	mov	word ptr cs:[bx+SL_HANDLER], ax
	mov	ax, word ptr [bp+OPS_HANDLER_SEG]
	mov	word ptr cs:[bx+SL_HANDLER+2], ax
	mov	ax, word ptr [bp+OPS_NAME_OFF]
	mov	word ptr cs:[bx+SL_NAME], ax
	mov	ax, word ptr [bp+OPS_NAME_SEG]
	mov	word ptr cs:[bx+SL_NAME+2], ax
	mov	ax, word ptr [bp+OPS_CALLER_ES]
	mov	word ptr cs:[bx+SL_ES], ax
	mov	ax, word ptr [bp+OPS_CALLER_DS]
	mov	word ptr cs:[bx+SL_DS], ax
	mov	ax, word ptr [bp+OPS_OWNER]
	mov	word ptr cs:[bx+SL_OWNER], ax
	mov	ax, word ptr [bp+OPS_OWNER_HI]
	mov	word ptr cs:[bx+SL_OWNER_HI], ax
	mov	dx, ax
	xor	ax, ax
@@3:	pop	si
	mov	sp, bp
	pop	bp
	ret
	push	bx	; (*1)
	push	ax
	mov	ax, bx
	call	SLOT_ADDRESS
	pop	ax
	mov	word ptr cs:[bx+SL_WORD_4], si
	mov	word ptr cs:[bx+SL_ENTRY], dx
	mov	word ptr cs:[bx+SL_ENTRY+2], ax
	pop	bx
	ret
; SERVE_SLOT: Request handler for module slots, selected by the packet's subfunction PK_FUNCTION.
; Subfunction 1 calls the slot through CALL_SLOT_FROM_PACKET. Subfunction 2 closes the slot given in
; PK_AX. Any other value prints two trace messages and exits to DOS with code 1.
SERVE_SLOT:	mov	ax, word ptr es:[di+PK_FUNCTION]
	cmp	ax, 1
	jne	@@1
	call	CALL_SLOT_FROM_PACKET
	jmp	@@3
@@1:	cmp	ax, 2
	jne	@@2
	mov	ax, word ptr es:[di+PK_AX]
	call	CLOSE_SLOT
	jmp	@@3
@@2:	TRACE	TM_REMOTE_CALL_ERROR
	TRACE	TM_CANNOT_CONTINUE
	mov	al, 1
	mov	ah, DOS_EXIT
	int	21h
@@3:	ret
; CALL_SLOT_FROM_PACKET: Handles a kernel packet asking to call a loaded module slot's far entry.
; Checks that PK_AX's low byte is at most 20h and the slot in use (SL_FLAGS bit 0), then calls it
; with AX = BX and the packet's BX, CX and the far address of its data area pushed, switching to
; the slot's DS and ES if it has them. Puts the result AX in PK_BX and status 0 in PK_AX, or status
; 6 for a bad slot.
CALL_SLOT_FROM_PACKET:	mov	ax, word ptr es:[di+PK_AX]
	xor	ah, ah
	cmp	ax, 20h
	jle	@@1
	mov	word ptr es:[di+PK_AX], 6
	jmp	@@5
@@1:	call	SLOT_ADDRESS
	test	byte ptr cs:[bx+SL_FLAGS], 1
	jne	@@2
	mov	word ptr es:[di+PK_AX], 6
	jmp	@@5
@@2:	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	mov	ax, word ptr es:[di+PK_BX]
	mov	bx, ax
	mov	cx, word ptr es:[di+PK_CX]
	push	di
	push	es
	mov	dx, si
	push	es
	pop	ds
	pushf
	sti
	push	bx
	push	cx
	push	ds
	push	dx
	push	bx
	mov	ax, word ptr es:[di+PK_AX]
	call	SLOT_ADDRESS
	mov	di, bx
	pop	bx
	test	byte ptr cs:[di+SL_FLAGS], 4
	je	@@3
	mov	es, word ptr cs:[di+SL_ES]
	mov	ds, word ptr cs:[di+SL_DS]
@@3:	mov	ax, bx
	cld
@@4:	call	dword ptr cs:[di+SL_ENTRY]
	add	sp, 8
	popf
	pop	es
	pop	di
	mov	word ptr es:[di+PK_BX], ax
	mov	word ptr es:[di+PK_AX], 0
@@5:	ret
; CALL_SLOT_HANDLER: the slot AX's handler (SL_HANDLER, the module's EXE entry) called, if it has
; one, with ES:BX = CALL_PM_CALLBACK's far address. CX = the DS it returns
; with; SERVE_DOS_LOAD_SLOT takes CX:DX as the slot's entry when SL_ENTRY is 0.
CALL_SLOT_HANDLER:	push	ds
	push	es
	push	si
	call	SLOT_ADDRESS
	mov	ax, word ptr cs:[bx+SL_HANDLER]
	or	ax, word ptr cs:[bx+SL_HANDLER+2]
	jne	@@1
	jmp	@@2
@@1:	mov	si, bx
	push	cs
	pop	es
	mov	bx, offset CALL_PM_CALLBACK
	call	dword ptr cs:[si+SL_HANDLER]
	mov	cx, ds
@@2:	pop	si
	pop	es
	pop	ds
	ret
; ALLOC_SLOT: AX = a free slot (SL_FLAGS bit 0 clear), its SL_FLAGS set to 1 (in use); FFFFh for
; none.
ALLOC_SLOT:	push	bx
	xor	ax, ax
	mov	bx, offset MODULE_SLOTS
; a bug: jg lets slot 20h, a 33rd, over SLOT_EXE_SIGNATURE (FIND_SLOT_BY_NAME and
; CLOSE_OWNER_SLOTS likewise)
@@1:	cmp	ax, 20h	; (*1)
	jg	@@3
	test	byte ptr cs:[bx+SL_FLAGS], 1
	jne	@@2
	mov	byte ptr cs:[bx+SL_FLAGS], 1
	jmp	short @@4
@@2:	add	bx, size MODULE_SLOT
	inc	ax
	jmp	@@1
@@3:	mov	ax, 0FFFFh
@@4:	pop	bx
	ret

LSF_SLOT	equ	-2	; the slot taken (ALLOC_SLOT), FFFFh on failure; returned in AX
LSF_IMAGE_SIZE	equ	-6	; the load image's size (the EXE's size less its header), a dword
LSF_FILE_SIZE	equ	-0Ah	; the file's size (from seeking to its end), a dword
; LOAD_SLOT_FILE: the module file named at AX:BX loaded into a free slot: its 20h-byte EXE header
; read to SLOT_EXE_SIGNATURE, a DOS block of the file's size less the header taken, the file loaded
; there by DOS function 4B03h (the name taken again from the packet's data at ES:DI), the block
; shrunk to the image, and the slot given the relocated CS:IP as SL_HANDLER, SL_BLOCK_SEG, owner 0
; and flag 8. The slot is not named, so FIND_SLOT_BY_NAME will not find it. AX = the slot, or FFFFh
; (the DOS error, or 5 for no MZ, in PK_AX).
LOAD_SLOT_FILE:	push	ds
	push	di
	push	es
	push	bp
	mov	bp, sp
	sub	sp, 0Ah
	mov	ds, ax
	mov	dx, bx
	call	ALLOC_SLOT
	mov	word ptr [bp+LSF_SLOT], ax
	cmp	ax, 0FFFFh
	jne	@@1
	jmp	@@9
@@1:	xor	ax, ax
	mov	ah, DOS_OPEN
	int	21h
	jae	@@2
	mov	word ptr es:[di+PK_AX], ax
	jmp	@@8
@@2:	push	cs
	pop	ds
	mov	bx, ax
	mov	dx, offset SLOT_EXE_SIGNATURE
	mov	cx, 20h
	mov	ah, DOS_READ
	int	21h
	jae	@@3
	mov	ah, DOS_CLOSE
	int	21h
	mov	word ptr es:[di+PK_AX], ax
	jmp	@@8
@@3:	mov	al, 2
	xor	cx, cx
	xor	dx, dx
	mov	ah, DOS_SEEK
	int	21h
	jae	@@4
	mov	ah, DOS_CLOSE
	int	21h
	mov	word ptr es:[di+PK_AX], ax
	jmp	@@8
@@4:	push	bx
	mov	bx, ax
	mov	ax, dx
	mov	word ptr [bp+LSF_FILE_SIZE], bx
	mov	word ptr [bp+LSF_FILE_SIZE+2], ax
	pop	bx
	mov	ah, DOS_CLOSE
	int	21h
	mov	ax, word ptr ds:[SLOT_EXE_SIGNATURE]
	cmp	ax, 'ZM'
	je	@@5
	mov	word ptr es:[di+PK_AX], 5
	jmp	@@8
@@5:	mov	bx, word ptr ds:[SLOT_EXE_HDR_PARAS]
	mov	al, 4
	call	SHL_32
	push	ax
	push	bx
	push	ax
	push	bx
	push	di
	mov	di, word ptr ds:[SLOT_EXE_LAST_PAGE]
	mov	bx, word ptr ds:[SLOT_EXE_PAGES]
	cmp	di, 0
	je	@@6
	dec	bx
@@6:	mov	al, 9
	call	SHL_32
	add	bx, di
	adc	ax, 0
	pop	di
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	mov	word ptr [bp+LSF_IMAGE_SIZE], bx
	mov	word ptr [bp+LSF_IMAGE_SIZE+2], ax
	mov	bx, word ptr [bp+LSF_FILE_SIZE]
	mov	ax, word ptr [bp+LSF_FILE_SIZE+2]
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	add	bx, 0Fh
	adc	ax, 0
	push	cx
	mov	cl, 4
	call	SHR_32
	pop	cx
	inc	bx
	mov	ah, DOS_ALLOC
	call	dword ptr cs:DOS_ALLOC_ENTRY
	jae	@@7
	mov	word ptr es:[di+PK_AX], ax
	jmp	@@8
@@7:	mov	word ptr ds:[SLOT_OVL_LOAD_SEG], ax
	mov	word ptr ds:[SLOT_OVL_RELOC_SEG], ax
	add	word ptr ds:[SLOT_EXE_CS], ax
	mov	bx, offset SLOT_OVL_LOAD_SEG
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	push	ds
	push	es
	pop	ds
	pop	es
	mov	dx, si
	mov	al, 3
	mov	ah, DOS_EXEC
	int	21h
	push	ds
	push	es
	pop	ds
	pop	es
	mov	bx, word ptr [bp+LSF_IMAGE_SIZE]
	mov	ax, word ptr [bp+LSF_IMAGE_SIZE+2]
	add	bx, 0Fh
	adc	ax, 0
	push	cx
	mov	cl, 4
	call	SHR_32
	pop	cx
	inc	bx
	mov	es, word ptr ds:[SLOT_OVL_LOAD_SEG]
	mov	ah, DOS_SETBLOCK
	int	21h
	mov	ax, word ptr [bp+LSF_SLOT]
	call	SLOT_ADDRESS
	mov	ax, word ptr ds:[SLOT_EXE_IP]
	mov	word ptr [bx+SL_HANDLER], ax
	mov	ax, word ptr ds:[SLOT_EXE_CS]
	mov	word ptr [bx+SL_HANDLER+2], ax
	mov	word ptr [bx+SL_BLOCK_SEG], es
	mov	word ptr [bx+SL_OWNER], 0
	mov	word ptr [bx+SL_OWNER_HI], 0
	or	byte ptr [bx+SL_FLAGS], 8
	jmp	@@9
@@8:	mov	ax, word ptr [bp+LSF_SLOT]
	call	SLOT_ADDRESS
	and	byte ptr [bx+SL_FLAGS], 0FEh
	mov	word ptr [bp+LSF_SLOT], 0FFFFh
@@9:	mov	ax, word ptr [bp+LSF_SLOT]
	mov	sp, bp
	pop	bp
	pop	es
	pop	di
	pop	ds
	ret

; CALL_PM_CALLBACK: a far routine: the protected mode callback with the handle AL called through the
; kernel: a request KRQ_CALL_HANDLER packet with PK_FUNCTION and PK_AX = AL (AH cleared) and BX, CX,
; DX, SI, DI, its answer waited for (SEND_PACKET_WAIT). The kernel's handler for 22h
; (KSERVE_CALL_HANDLER) calls the routine that INT 21h function E2h registered under that handle
; (the EXCEPTION_HANDLERS index or 3) in its task. AX to DI come back from the answer; DS and ES are
; kept. SVC_CALL_PM_CALLBACK uses it, and CALL_SLOT_HANDLER gives its address to module handlers in
; ES:BX.
CALL_PM_CALLBACK:	push	es
	push	ds
	push	di
	push	ax
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	al, PF_REQUEST+PF_KEEP
	call	SELECT_PACKET
	mov	word ptr es:[di+PK_REQUEST], KRQ_CALL_HANDLER
	pop	ax
	xor	ah, ah
	mov	word ptr es:[di+PK_FUNCTION], ax
	mov	word ptr es:[di+PK_AX], ax
	mov	word ptr es:[di+PK_BX], bx
	mov	word ptr es:[di+PK_CX], cx
	mov	word ptr es:[di+PK_DX], dx
	pop	word ptr es:[di+PK_DI]
	mov	word ptr es:[di+PK_SI], si
	call	SEND_PACKET_WAIT
	mov	ax, word ptr es:[di+PK_AX]
	mov	bx, word ptr es:[di+PK_BX]
	mov	cx, word ptr es:[di+PK_CX]
	mov	dx, word ptr es:[di+PK_DX]
	mov	si, word ptr es:[di+PK_SI]
	push	word ptr es:[di+PK_DI]
	call	FREE_PACKET
	pop	di
	pop	ds
	pop	es
	retf

	db	8 dup (0)
DOS_ALLOC_ENTRY	dd	DOS_ALLOC_FAR	; what the driver calls for DOS function 48h
DOS_FREE_ENTRY	dd	DOS_FREE_FAR	; and for 49h (a client can put in its own: SVC_SET_DOS_ENTRIES)
CTRL_C_PSP	dw	0	; the PSP HOOK_CTRL_C is given (never read)
OLD_INT23	dd	0	; INT 23h's vector while HOOK_CTRL_C has its own there
CHECK_HANDLES	db	1	; 0 makes CHECK_HANDLE accept anything (SVC_RUN_TASK)

; HOOK_CTRL_C, UNHOOK_CTRL_C: INT 23h pointed at the driver's handler while a request runs, and
; given back (with the PSP restored).
HOOK_CTRL_C:	push	ds
	push	es
	mov	word ptr cs:CTRL_C_PSP, bx
	mov	al, 23h
	mov	ah, DOS_GET_VECTOR
	int	21h
	mov	word ptr cs:OLD_INT23+FP_SEG, es
	mov	word ptr cs:OLD_INT23, bx
	mov	dx, offset INT23_HOOK
	mov	ax, cs
	mov	ds, ax
	mov	al, 23h
	mov	ah, DOS_SET_VECTOR
	int	21h
	pop	es
	pop	ds
	ret
; UNHOOK_CTRL_C: the second of the pair: the PSP set back (DOS function 50h) and INT 23h given its
; saved vector.
UNHOOK_CTRL_C:	push	ax
	push	dx
	push	ds
	mov	ah, DOS_SET_PSP
	int	21h
	lds	dx, dword ptr cs:OLD_INT23
	mov	al, 23h
	mov	ah, DOS_SET_VECTOR
	int	21h
	pop	ds
	pop	dx
	pop	ax
	ret

; SVC_UNUSED: the far service that returns 1.
SVC_UNUSED:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ax, 1
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_DATA_AREA: DX:AX = the driver's parameter block for the kernel (DRIVER_DATA:A1h, the PB_*
; offsets), which DRIVER_INIT copies to the communication area's 58h.
SVC_DATA_AREA:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	dx, seg DRV_DATA_START
	mov	ax, offset PARAM_BLOCK
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_QUEUE_PENDING: AX 1 when the kernel's request queue holds requests the driver has not taken
; (COMM_REQUEST_HEAD differs from COMM_REQUEST_TAIL), else 0.
SVC_QUEUE_PENDING:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	al, byte ptr es:[COMM_REQUEST_HEAD]
	cmp	al, byte ptr es:[COMM_REQUEST_TAIL]
	jne	@@1
	xor	ax, ax
	jmp	@@2
@@1:	mov	ax, 1
@@2:	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_CALL_PM_CALLBACK: the protected mode callback with the handle SVC_ARG1 called
; (CALL_PM_CALLBACK) with BX, CX, DX, SI and DI from the INT_REGS block at SVC_ARG3:SVC_ARG2; they
; are stored back there (RB_DI wrongly, see (*1)). AX = the callback's AX.
SVC_CALL_PM_CALLBACK:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ax, word ptr [bp+SVC_ARG1]
	mov	es, word ptr [bp+SVC_ARG3]
	mov	di, word ptr [bp+SVC_ARG2]
	push	es
	push	di
	mov	bx, word ptr es:[di+RB_BX]
	mov	cx, word ptr es:[di+RB_CX]
	mov	dx, word ptr es:[di+RB_DX]
	mov	si, word ptr es:[di+RB_SI]
	mov	di, word ptr es:[di+RB_DI]
	nosmart
	call	far ptr CALL_PM_CALLBACK
	smart
; a bug: this gives DI back the block's offset, so the DI CALL_PM_CALLBACK returned is lost and
; RB_DI below gets the block's own offset
	pop	di	; (*1)
	pop	es
	mov	word ptr es:[di+RB_BX], bx
	mov	word ptr es:[di+RB_CX], cx
	mov	word ptr es:[di+RB_DX], dx
	mov	word ptr es:[di+RB_SI], si
	mov	word ptr es:[di+RB_DI], di
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_SET_CALLBACK: the far pointer given kept as the callback ([80h]), its flag set when non-zero.
SVC_SET_CALLBACK:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ax, word ptr [bp+SVC_ARG2]
	mov	bx, word ptr [bp+SVC_ARG1]
	mov	word ptr ds:[CLIENT_CALLBACK+2], ax
	mov	word ptr ds:[CLIENT_CALLBACK], bx
	or	ax, bx
	jne	@@1
	mov	byte ptr ds:[CLIENT_CALLBACK_ON], 0
	jmp	@@2
@@1:	mov	byte ptr ds:[CLIENT_CALLBACK_ON], 1
@@2:	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; DRIVER_MODE: the driver's mode word, kept for the caller (SVC_GET_MODE, SVC_SET_MODE); nothing in
; the driver reads it.
DRIVER_MODE	db	0, 0

; SVC_GET_MODE, SVC_SET_MODE: the driver's mode word (DRIVER_MODE) read, or set.
SVC_GET_MODE:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ax, word ptr cs:DRIVER_MODE
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf
; SVC_SET_MODE: the setting half: DRIVER_MODE = the first argument.
SVC_SET_MODE:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ax, word ptr [bp+SVC_ARG1]
	mov	word ptr cs:DRIVER_MODE, ax
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_VERSION: AX = 200h, the interface version.
SVC_VERSION:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ax, 200h
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_PACKET_SIZE: the packet size the communication area uses (11Eh, or 182h).
SVC_PACKET_SIZE:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	cmp	byte ptr es:[COMM_TSS386], 0
	jne	@@1
	mov	ax, 11Eh
	jmp	@@2
@@1:	mov	ax, 182h
@@2:	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_INIT: the driver set up (DRIVER_INIT; SVC_ARG1 is loaded into AX but never read, because
; DRIVER_INIT's first act (*3) overwrites AX). Its result (0, or 0Ah) is kept in SVC_RESULT and
; returned; COMM_TSS386 is then copied to PARAM_TSS386_COPY1 and _2.
SVC_INIT:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	ax, word ptr [bp+SVC_ARG1]
	call	DRIVER_INIT
	mov	word ptr ds:[SVC_RESULT], ax
	mov	al, byte ptr es:[COMM_TSS386]
	mov	byte ptr ds:[PARAM_TSS386_COPY1], al
	mov	byte ptr ds:[PARAM_TSS386_COPY2], al
	mov	ax, word ptr ds:[SVC_RESULT]
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_EXEC: a program loaded as a new task by the kernel. AX 14h when the kernel already runs one
; (request KRQ_PROGRAM_COUNT function 1, KSERVE_PROGRAM_COUNT, gives a nonzero count). Otherwise:
; VECTOR_SAVE_CLEAR; the file name at SVC_ARG2:SVC_ARG1 copied to COMM_PROGRAM_NAME, the image's
; place SVC_ARG4:SVC_ARG3 to COMM_PROGRAM_POS, the command tail at SVC_ARG6:SVC_ARG5 (its length
; byte plus 2 bytes) to COMM_COMMAND_TAIL, the video buffer (DESQview's, or 0:0) to
; COMM_VIDEO_BUFFER and COMM_VIDEO_LINEAR. Then request KRQ_RUN_TASK, RT_LOAD (KSERVE_RUN_TASK loads
; it; BX the PSP, CX ENVIRONMENT_SIZE); if that succeeds, BASE_LINK_STATE 2 and function 8 with the
; environment at
; SVC_ARG8:SVC_ARG7 (meant to be at most 1000h bytes, trace TM_ENVIRONMENT_TRUNCATED; see
; COPY_ENVIRONMENT). AX = COMM_EXIT_REASON (BASE_LINK_STATE 4 on a failure); COMM_CLIENT_TSS, the
; new task's handle, is stored at SVC_ARG10:SVC_ARG9. INT 23h is hooked meanwhile. The code at (*1)
; for an empty tail is never reached (cmp cx,0 on the count plus 2).
SVC_EXEC:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ah, DOS_CURRENT_PSP
	int	21h
	push	bx
	call	HOOK_CTRL_C
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	al, PF_REQUEST+PF_KEEP
	call	SELECT_PACKET
	mov	word ptr es:[di+PK_REQUEST], KRQ_PROGRAM_COUNT	; (*4)
	mov	word ptr es:[di+PK_FUNCTION], 1
	mov	word ptr es:[di+PK_BX], bx
	call	SEND_PACKET_WAIT
	mov	ax, word ptr es:[di+PK_AX]
	call	FREE_PACKET
	cmp	ax, 0
	je	@@1
	mov	ax, 14h
	mov	word ptr ds:[SVC_RESULT], ax
	jmp	@@9
@@1:	push	ds
	call	VECTOR_SAVE_CLEAR
	mov	ds, word ptr [bp+SVC_ARG2]
	mov	si, word ptr [bp+SVC_ARG1]
	mov	di, COMM_PROGRAM_NAME
	cld
@@2:	lodsb
	stosb
	cmp	al, 0
	jne	@@2
	mov	ax, word ptr [bp+SVC_ARG4]
	mov	bx, word ptr [bp+SVC_ARG3]
	mov	word ptr es:[COMM_PROGRAM_POS], bx
	mov	word ptr es:[COMM_PROGRAM_POS+2], ax
	mov	ds, word ptr [bp+SVC_ARG6]
	mov	si, word ptr [bp+SVC_ARG5]
	mov	di, COMM_COMMAND_TAIL
	mov	cl, byte ptr [si]
	xor	ch, ch
	add	cx, 2
	push	cx
	rep movsb
	pop	cx
	cmp	cx, 0
	jne	@@3
	mov	al, 20h	; (*1)
	stosb
	mov	al, 0Dh
	stosb
	mov	al, 0
	stosb
@@3:	pop	ds
	call	QUERY_DESQVIEW
	jne	@@4	; (*3)
	push	ax
	push	ax
	push	ax
	jmp	@@5
@@4:	mov	ax, 1
	mov	byte ptr ds:[DESQVIEW_PRESENT], al
	push	ax
	call	VIDEO_BUFFER
	push	es
	push	di
@@5:	mov	es, word ptr ds:[COMM_AREA_SEG]
	pop	word ptr es:[COMM_VIDEO_BUFFER]
	pop	word ptr es:[COMM_VIDEO_BUFFER+2]
	pop	ax
	mov	byte ptr es:[COMM_DESQVIEW], al
	mov	bx, word ptr es:[COMM_VIDEO_BUFFER+2]
	mov	al, 4
	call	SHL_32
	add	bx, word ptr es:[COMM_VIDEO_BUFFER]
	adc	ax, 0
	mov	word ptr es:[COMM_VIDEO_LINEAR], bx
	mov	word ptr es:[COMM_VIDEO_LINEAR+2], ax
	mov	al, PF_REQUEST
	call	SELECT_PACKET
	mov	word ptr es:[di+PK_REQUEST], KRQ_RUN_TASK
	mov	word ptr es:[di+PK_FUNCTION], RT_LOAD
	mov	ah, DOS_CURRENT_PSP
	int	21h
	mov	word ptr es:[di+PK_BX], bx
	call	ENVIRONMENT_SIZE
	mov	word ptr es:[di+PK_CX], cx
	call	QUEUE_PACKET
	call	PSP_SYNC
	mov	ax, word ptr es:[COMM_EXIT_REASON]
	cmp	ax, 0
	je	@@6
	mov	word ptr ds:[BASE_LINK_STATE], 4
	jmp	@@8
@@6:	mov	word ptr ds:[BASE_LINK_STATE], 2
	mov	al, PF_REQUEST
	call	SELECT_PACKET
	mov	word ptr es:[di+PK_REQUEST], KRQ_RUN_TASK
	mov	word ptr es:[di+PK_FUNCTION], RT_ENVIRONMENT
	call	ENVIRONMENT_SIZE
	cmp	cx, 1000h
	jbe	@@7
	TRACE	TM_ENVIRONMENT_TRUNCATED
	mov	cx, 1000h	; (*2)
@@7:	call	PACKET_BUFFER
	mov	word ptr es:[di+PK_CX], cx
	push	di
	push	es
	push	ds
	mov	di, si
	mov	ds, word ptr [bp+SVC_ARG8]
	mov	si, word ptr [bp+SVC_ARG7]
	call	COPY_ENVIRONMENT
	pop	ds
	pop	es
	pop	di
	call	QUEUE_PACKET
	call	PSP_SYNC
	mov	ax, word ptr es:[COMM_EXIT_REASON]
@@8:	mov	word ptr ds:[SVC_RESULT], ax
	mov	bx, word ptr es:[COMM_CLIENT_TSS]
	push	ds
	push	si
	mov	ds, word ptr [bp+SVC_ARG10]
	mov	si, word ptr [bp+SVC_ARG9]
	mov	word ptr [si], bx
	pop	si
	pop	ds
@@9:	pop	bx
	call	UNHOOK_CTRL_C
	mov	ax, word ptr ds:[SVC_RESULT]
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_READ_DESCRIPTOR: the 8-byte descriptor of the selector SVC_ARG2 copied to SVC_ARG4:SVC_ARG3
; (READ_DESCRIPTOR: from the GDT, or for an LDT selector from the LDT of the task SVC_ARG1; while
; COMM_MAP_LOCK is set, a descriptor with SVC_ARG2 taken as a real mode segment is made instead).
; Nothing is done when SVC_ARG1 fails CHECK_HANDLE. AX = SVC_ARG1 either way.
SVC_READ_DESCRIPTOR:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	ax, word ptr [bp+SVC_ARG1]
	call	CHECK_HANDLE
	jb	@@1
	mov	si, word ptr [bp+SVC_ARG2]
	mov	ds, word ptr [bp+SVC_ARG4]
	mov	bx, word ptr [bp+SVC_ARG3]
	call	READ_DESCRIPTOR
@@1:	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_RUN_TASK: the task SVC_ARG1 (a TSS selector, the handle SVC_EXEC gives; CHECK_HANDLE, else AX
; 3) run by the kernel as SVC_ARG2 says. 0: resumed and waited for until the kernel answers
; (RESUME_TASK). 1: the same with WAIT_MODE 1 (RETRY_COUNTER loaded from RETRY_COUNT). 5: resumed
; with WAIT_MODE 2 (the wait also ends after one of the kernel's requests is served). 3: one
; instruction stepped (STEP_TASK, CX 1). 4: ended (END_TASK, AX 0). Handle checking
; (CHECK_HANDLES) is off for 1 and 5, on for the others. INT 23h is hooked meanwhile. With
; WAIT_MODE 0, EXIT_CLEANUP_FLAG set and a result below 100h, the VCPI, XMS and INT 15h hooks are
; then given back: a bug, as that is also so after a single step (mode 3), a bad handle or a mode 0
; stop below 100h, with the program still loaded. AX = the result.
SVC_RUN_TASK:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ah, DOS_CURRENT_PSP
	int	21h
	push	bx
	call	HOOK_CTRL_C
	mov	bx, word ptr [bp+SVC_ARG2]
	cmp	bx, 1
	jne	@@1
	mov	byte ptr cs:CHECK_HANDLES, 0
	jmp	@@3
@@1:	cmp	bx, 5
	jne	@@2
	mov	byte ptr cs:CHECK_HANDLES, 0
	jmp	@@3
@@2:	mov	byte ptr cs:CHECK_HANDLES, 1
@@3:	mov	ax, word ptr [bp+SVC_ARG1]
	call	CHECK_HANDLE
	jae	@@4
	mov	ax, 3
	jmp	@@10
@@4:	mov	bx, word ptr [bp+SVC_ARG2]
	cmp	bx, 0
	jne	@@5
	mov	byte ptr ds:[WAIT_MODE], 0
	call	RESUME_TASK
	jmp	@@9
@@5:	cmp	bx, 3
	jne	@@6
	mov	cx, 1
	mov	byte ptr ds:[WAIT_MODE], 0
	call	STEP_TASK
	jmp	@@9
@@6:	cmp	bx, 1
	jne	@@7
	mov	byte ptr ds:[WAIT_MODE], 1
	mov	bx, word ptr ds:[RETRY_COUNT]
	mov	word ptr ds:[RETRY_COUNTER], bx
	call	RESUME_TASK
	jmp	@@9
@@7:	cmp	bx, 5
	jne	@@8
	mov	byte ptr ds:[WAIT_MODE], 2
	mov	bx, word ptr ds:[RETRY_COUNT]
	mov	word ptr ds:[RETRY_COUNTER], bx
	call	RESUME_TASK
	jmp	@@9
@@8:	cmp	bx, 4
	jne	@@9
	call	END_TASK
	xor	ax, ax
@@9:	mov	word ptr ds:[SVC_RESULT], ax
@@10:	cmp	byte ptr ds:[WAIT_MODE], 0	; (*2)
	jne	@@13
	cmp	byte ptr ds:[EXIT_CLEANUP_FLAG], 0
	je	@@13
	mov	es, word ptr ds:[COMM_AREA_SEG]
	cmp	ax, 100h
	jae	@@13
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0
	je	@@11
	call	UNHOOK_INT67
@@11:	cmp	word ptr cs:XMS_HANDLE, 0	; (*1)
	je	@@12
	mov	ah, 0Dh
	mov	dx, word ptr cs:XMS_HANDLE
	call	dword ptr cs:XMS_ENTRY
	mov	ah, 0Ah
	mov	dx, word ptr cs:XMS_HANDLE
	call	dword ptr cs:XMS_ENTRY
@@12:	cmp	byte ptr ds:[INT15_HOOKED], 0
	je	@@13
	call	UNHOOK_INT15
@@13:	mov	byte ptr ds:[WAIT_MODE], 0
	pop	bx
	call	UNHOOK_CTRL_C
	mov	ax, word ptr ds:[SVC_RESULT]
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_STEP_TASK: the task SVC_ARG1 (CHECK_HANDLE, else AX 3) single-stepped as many times as the
; word at SVC_ARG3:SVC_ARG2 says (STEP_TASK); the steps not done are written back there. INT 23h is
; hooked meanwhile. AX 0 when the last step ended in the debug trap, else COMM_EXIT_REASON.
SVC_STEP_TASK:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ah, DOS_CURRENT_PSP
	int	21h
	push	bx
	call	HOOK_CTRL_C
	mov	ax, word ptr [bp+SVC_ARG1]
	call	CHECK_HANDLE
	jae	@@1
	mov	ax, 3
	jmp	@@2
@@1:	push	ds
	push	si
	mov	ds, word ptr [bp+SVC_ARG3]
	mov	si, word ptr [bp+SVC_ARG2]
	mov	cx, word ptr [si]
	pop	si
	pop	ds
	call	STEP_TASK
	push	ds
	push	si
	mov	ds, word ptr [bp+SVC_ARG3]
	mov	si, word ptr [bp+SVC_ARG2]
	mov	word ptr [si], cx
	pop	si
	pop	ds
@@2:	mov	word ptr ds:[SVC_RESULT], ax
	pop	bx
	call	UNHOOK_CTRL_C
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

SOS_CALLER_DS	equ	-2	; the caller's DS (pushed), passed to OPEN_SLOT
SOS_CALLER_ES	equ	-4	; the caller's ES (pushed), passed to OPEN_SLOT
; SVC_OPEN_SLOT, SVC_CLOSE_SLOT: far services over the module slots.
SVC_OPEN_SLOT:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ax, word ptr [bp+SVC_ARG2]
	mov	bx, word ptr [bp+SVC_ARG1]
	push	bx
	push	ax
	mov	ax, word ptr [bp+SVC_ARG4]
	mov	bx, word ptr [bp+SVC_ARG3]
	push	bx
	push	ax
	mov	ax, word ptr [bp+SVC_ARG6]
	mov	bx, word ptr [bp+SVC_ARG5]
	xor	cx, cx
	push	cx
	push	bx
	push	ax
	mov	ax, word ptr [bp+SOS_CALLER_DS]
	push	ax
	mov	ax, word ptr [bp+SOS_CALLER_ES]
	push	ax
	xor	ax, ax
	push	ax
	push	ax
	call	OPEN_SLOT
	add	sp, 16h
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf
; SVC_CLOSE_SLOT: the slot named by the arguments closed (CLOSE_SLOT).
SVC_CLOSE_SLOT:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ax, word ptr [bp+SVC_ARG2]
	mov	bx, word ptr [bp+SVC_ARG1]
	call	CLOSE_SLOT_BY_NAME
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_SET_INT16_HOOK: the far routine at SVC_ARG3:SVC_ARG2 kept in TRANSFER_TARGET (5Ch) for
; SERVE_KEYBOARD, which then calls it instead of INT 16h for the kernel's keyboard requests (registers
; loaded, AX pushed). TARGET_SET 1, or 0 for a null pointer. SVC_ARG1 is not used. AX 0.
SVC_SET_INT16_HOOK:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	ax, word ptr [bp+SVC_ARG3]
	mov	bx, word ptr [bp+SVC_ARG2]
	mov	word ptr ds:[TRANSFER_TARGET+2], ax
	mov	word ptr ds:[TRANSFER_TARGET], bx
	mov	cx, ax
	or	cx, bx
	jne	@@1
	mov	byte ptr ds:[TARGET_SET], 0
	jmp	@@2
@@1:	mov	byte ptr ds:[TARGET_SET], 1
@@2:	xor	ax, ax
	mov	word ptr ds:[SVC_RESULT], ax
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_READ_MAPPED, SVC_WRITE_MAPPED: as SVC_READ_LINEAR and SVC_WRITE_LINEAR (READ_TASK_MEMORY or
; WRITE_TASK_MEMORY of SVC_ARG5 bytes, the same arguments), but with COMM_MAP_LOCK left as it is, not
; suspended.
SVC_READ_MAPPED:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ax, word ptr [bp+SVC_ARG1]
	call	CHECK_HANDLE
	jae	@@1
	mov	ax, 3
	jmp	@@2
@@1:	mov	ax, word ptr [bp+SVC_ARG4]
	mov	bx, word ptr [bp+SVC_ARG3]
	mov	cx, word ptr [bp+SVC_ARG5]
	mov	dx, word ptr [bp+SVC_ARG1]
	mov	si, word ptr [bp+SVC_ARG2]
	mov	es, word ptr [bp+SVC_ARG7]
	mov	di, word ptr [bp+SVC_ARG6]
	call	READ_TASK_MEMORY
@@2:	mov	word ptr ds:[SVC_RESULT], ax
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf
; SVC_WRITE_MAPPED: the writing half (WRITE_TASK_MEMORY).
SVC_WRITE_MAPPED:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ax, word ptr [bp+SVC_ARG1]
	call	CHECK_HANDLE
	jae	@@1
	mov	ax, 3
	jmp	@@2
@@1:	mov	ax, word ptr [bp+SVC_ARG4]
	mov	bx, word ptr [bp+SVC_ARG3]
	mov	cx, word ptr [bp+SVC_ARG5]
	mov	dx, word ptr [bp+SVC_ARG1]
	mov	si, word ptr [bp+SVC_ARG2]
	mov	es, word ptr [bp+SVC_ARG7]
	mov	di, word ptr [bp+SVC_ARG6]
	call	WRITE_TASK_MEMORY
@@2:	mov	word ptr ds:[SVC_RESULT], ax
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_READ_LINEAR, SVC_WRITE_LINEAR: SVC_ARG5 bytes read from, or written to, offset
; SVC_ARG4:SVC_ARG3 in the selector SVC_ARG2 of the task SVC_ARG1 (READ_TASK_MEMORY or
; WRITE_TASK_MEMORY; SELECTOR_TO_LINEAR makes it linear), to or from SVC_ARG7:SVC_ARG6.
; COMM_MAP_LOCK is cleared meanwhile, so the selector is looked up as a selector. AX 3 when SVC_ARG1
; fails CHECK_HANDLE.
SVC_READ_LINEAR:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	xor	ax, ax
	xchg	word ptr es:[COMM_MAP_LOCK], ax
	push	ax
	mov	ax, word ptr [bp+SVC_ARG1]
	call	CHECK_HANDLE
	jae	@@1
	mov	ax, 3
	jmp	@@2
@@1:	mov	ax, word ptr [bp+SVC_ARG4]
	mov	bx, word ptr [bp+SVC_ARG3]
	mov	cx, word ptr [bp+SVC_ARG5]
	mov	dx, word ptr [bp+SVC_ARG1]
	mov	si, word ptr [bp+SVC_ARG2]
	mov	es, word ptr [bp+SVC_ARG7]
	mov	di, word ptr [bp+SVC_ARG6]
	call	READ_TASK_MEMORY
@@2:	mov	word ptr ds:[SVC_RESULT], ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	pop	word ptr es:[COMM_MAP_LOCK]
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf
; SVC_WRITE_LINEAR: the writing half.
SVC_WRITE_LINEAR:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	xor	ax, ax
	xchg	word ptr es:[COMM_MAP_LOCK], ax
	push	ax
	mov	ax, word ptr [bp+SVC_ARG1]
	call	CHECK_HANDLE
	jae	@@1
	mov	ax, 3
	jmp	@@2
@@1:	mov	ax, word ptr [bp+SVC_ARG4]
	mov	bx, word ptr [bp+SVC_ARG3]
	mov	cx, word ptr [bp+SVC_ARG5]
	mov	dx, word ptr [bp+SVC_ARG1]
	mov	si, word ptr [bp+SVC_ARG2]
	mov	es, word ptr [bp+SVC_ARG7]
	mov	di, word ptr [bp+SVC_ARG6]
	call	WRITE_TASK_MEMORY
@@2:	mov	word ptr ds:[SVC_RESULT], ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	pop	word ptr es:[COMM_MAP_LOCK]
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_GET_VALUE_2, SVC_SET_VALUE_2, SVC_GET_VALUE, SVC_SET_VALUE: dwords kept in the communication
; area by number for the caller (the driver and the kernel do not use them).
; SVC_GET_VALUE_2: DX:AX = COMM_VALUES_2 number SVC_ARG1 (0, 2 or 3; FFFFFFFFh for another number).
SVC_GET_VALUE_2:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	ax, word ptr [bp+SVC_ARG1]
	cmp	ax, 0
	jne	@@1
	mov	ax, word ptr es:[COMM_VALUES_2]
	mov	dx, word ptr es:[COMM_VALUES_2+2]
	jmp	@@4
@@1:	cmp	ax, 2
	jne	@@2
	mov	ax, word ptr es:[COMM_VALUES_2+8]
	mov	dx, word ptr es:[COMM_VALUES_2+10]
	jmp	@@4
@@2:	cmp	ax, 3
	jne	@@3
	mov	ax, word ptr es:[COMM_VALUES_2+12]
	mov	dx, word ptr es:[COMM_VALUES_2+14]
	jmp	@@4
@@3:	mov	ax, 0FFFFh
	mov	dx, ax
@@4:	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf
; SVC_SET_VALUE_2: COMM_VALUES_2 number SVC_ARG1 (0, 2 or 3; others ignored) = SVC_ARG3:SVC_ARG2.
SVC_SET_VALUE_2:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	ax, word ptr [bp+SVC_ARG3]
	mov	bx, word ptr [bp+SVC_ARG2]
	mov	cx, word ptr [bp+SVC_ARG1]
	cmp	cx, 0
	jne	@@1
	mov	word ptr es:[COMM_VALUES_2], bx
	mov	word ptr es:[COMM_VALUES_2+2], ax
	jmp	@@3
@@1:	cmp	cx, 2
	jne	@@2
	mov	word ptr es:[COMM_VALUES_2+8], bx
	mov	word ptr es:[COMM_VALUES_2+10], ax
	jmp	@@3
@@2:	cmp	cx, 3
	jne	@@3
	mov	word ptr es:[COMM_VALUES_2+12], bx
	mov	word ptr es:[COMM_VALUES_2+14], ax
@@3:	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf
; SVC_GET_VALUE: DX:AX = COMM_VALUES number SVC_ARG1 (0 to 7; FFFFFFFFh for another).
SVC_GET_VALUE:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	ax, word ptr [bp+SVC_ARG1]
	cmp	ax, 0
	jne	@@1
	mov	ax, word ptr es:[COMM_VALUES]
	mov	dx, word ptr es:[COMM_VALUES+2]
	jmp	@@9
@@1:	cmp	ax, 1
	jne	@@2
	mov	ax, word ptr es:[COMM_VALUES+4]
	mov	dx, word ptr es:[COMM_VALUES+6]
	jmp	@@9
@@2:	cmp	ax, 2
	jne	@@3
	mov	ax, word ptr es:[COMM_VALUES+8]
	mov	dx, word ptr es:[COMM_VALUES+10]
	jmp	@@9
@@3:	cmp	ax, 3
	jne	@@4
	mov	ax, word ptr es:[COMM_VALUES+12]
	mov	dx, word ptr es:[COMM_VALUES+14]
	jmp	@@9
@@4:	cmp	ax, 4
	jne	@@5
	mov	ax, word ptr es:[COMM_VALUES+16]
	mov	dx, word ptr es:[COMM_VALUES+18]
	jmp	@@9
@@5:	cmp	ax, 5
	jne	@@6
	mov	ax, word ptr es:[COMM_VALUES+20]
	mov	dx, word ptr es:[COMM_VALUES+22]
	jmp	@@9
@@6:	cmp	ax, 6
	jne	@@7
	mov	ax, word ptr es:[COMM_VALUES+24]
	mov	dx, word ptr es:[COMM_VALUES+26]
	jmp	@@9
@@7:	cmp	ax, 7
	jne	@@8
	mov	ax, word ptr es:[COMM_VALUES+28]
	mov	dx, word ptr es:[COMM_VALUES+30]
	jmp	@@9
@@8:	mov	ax, 0FFFFh
	mov	dx, ax
@@9:	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf
; SVC_SET_VALUE: COMM_VALUES number SVC_ARG1 (0 to 7) = SVC_ARG3:SVC_ARG2; AX and DX FFFFh for
; another number.
SVC_SET_VALUE:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	ax, word ptr [bp+SVC_ARG3]
	mov	bx, word ptr [bp+SVC_ARG2]
	mov	cx, word ptr [bp+SVC_ARG1]
	cmp	cx, 0
	jne	@@1
	mov	word ptr es:[COMM_VALUES], bx
	mov	word ptr es:[COMM_VALUES+2], ax
	jmp	@@9
@@1:	cmp	cx, 1
	jne	@@2
	mov	word ptr es:[COMM_VALUES+4], bx
	mov	word ptr es:[COMM_VALUES+6], ax
	jmp	@@9
@@2:	cmp	cx, 2
	jne	@@3
	mov	word ptr es:[COMM_VALUES+8], bx
	mov	word ptr es:[COMM_VALUES+10], ax
	jmp	@@9
@@3:	cmp	cx, 3
	jne	@@4
	mov	word ptr es:[COMM_VALUES+12], bx
	mov	word ptr es:[COMM_VALUES+14], ax
	jmp	@@9
@@4:	cmp	cx, 4
	jne	@@5
	mov	word ptr es:[COMM_VALUES+16], bx
	mov	word ptr es:[COMM_VALUES+18], ax
	jmp	@@9
@@5:	cmp	cx, 5
	jne	@@6
	mov	word ptr es:[COMM_VALUES+20], bx
	mov	word ptr es:[COMM_VALUES+22], ax
	jmp	@@9
@@6:	cmp	cx, 6
	jne	@@7
	mov	word ptr es:[COMM_VALUES+24], bx
	mov	word ptr es:[COMM_VALUES+26], ax
	jmp	@@9
@@7:	cmp	cx, 7
	jne	@@8
	mov	word ptr es:[COMM_VALUES+28], bx
	mov	word ptr es:[COMM_VALUES+30], ax
	jmp	@@9
@@8:	mov	ax, 0FFFFh
	mov	dx, ax
@@9:	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_GET_GDT_ALIAS, SVC_GET_LAST_ERROR, SVC_GET_CLIENT_TSS: fields of the communication area
; returned: COMM_GDT_ALIAS_SEL (8), COMM_LOAD_ERROR, COMM_CLIENT_TSS.
SVC_GET_GDT_ALIAS:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	ax, word ptr es:[COMM_GDT_ALIAS_SEL]
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf
; SVC_GET_LAST_ERROR: COMM_LOAD_ERROR returned.
SVC_GET_LAST_ERROR:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	al, byte ptr es:[COMM_LOAD_ERROR]
	xor	ah, ah
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf
; SVC_GET_CLIENT_TSS: AX = COMM_CLIENT_TSS, the client task's TSS selector (the handle the other
; services take).
SVC_GET_CLIENT_TSS:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	ax, word ptr es:[COMM_CLIENT_TSS]
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_CHECK_HANDLE: AX = SVC_ARG1 when it passes CHECK_HANDLE (a GDT selector whose descriptor is a
; TSS, or anything while handle checking is off), else 0.
SVC_CHECK_HANDLE:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	push	es
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	ax, word ptr [bp+SVC_ARG1]
	call	CHECK_HANDLE
	jb	@@1
	mov	ax, word ptr [bp+SVC_ARG1]
	jmp	@@2
@@1:	xor	ax, ax
@@2:	pop	es
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_SELECTOR_TO_LINEAR: DX:AX = the linear address of offset SVC_ARG4:SVC_ARG3 in the selector
; SVC_ARG2 of the task SVC_ARG1 (SELECTOR_TO_LINEAR), or 0 when ZF is set on return: a bug, the
; jne at (*1) tests ZF where SELECTOR_TO_LINEAR reports with carry, and ZF is left by its adc, so
; every address below 10000h comes back as 0.
SVC_SELECTOR_TO_LINEAR:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	mov	si, word ptr [bp+SVC_ARG2]
	mov	ax, word ptr [bp+SVC_ARG4]
	mov	bx, word ptr [bp+SVC_ARG3]
	mov	cx, word ptr [bp+SVC_ARG1]
	call	SELECTOR_TO_LINEAR
	jne	@@1	; (*1)
	xor	ax, ax
	mov	dx, ax
	jmp	@@2
@@1:	mov	dx, ax
	mov	ax, bx
@@2:	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_SET_RETRIES: the retry count set (at least 1).
SVC_SET_RETRIES:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	cmp	word ptr [bp+SVC_ARG1], 0
	jne	@@1
	mov	word ptr [bp+SVC_ARG1], 1
@@1:	mov	ax, word ptr [bp+SVC_ARG1]
	mov	word ptr ds:[RETRY_COUNT], ax
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; SVC_NAME_ADD, SVC_NAME_SET_VALUE, SVC_NAME_GET_VALUE, SVC_NAME_ADD_2: the kernel's table of named
; values (NAME_TABLE) used through request KRQ_NAMED_VALUE (START_NAME_REQUEST, the name at
; ARG2:ARG1; the kernel's NAME_TABLE_PACKET_SERVICE). Each returns the packet's AX: 0, or 3Ch on
; failure. SVC_NAME_ADD adds the name (function 0).
SVC_NAME_ADD:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ds, word ptr [bp+SVC_ARG2]
	mov	si, word ptr [bp+SVC_ARG1]
	call	START_NAME_REQUEST
	mov	word ptr es:[di+PK_FUNCTION], 0
	call	SEND_PACKET_WAIT
	mov	ax, word ptr es:[di+PK_AX]
	call	FREE_PACKET
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf
; SVC_NAME_SET_VALUE: function 1: the name's value set to ARG4:ARG3 (high word, low word).
SVC_NAME_SET_VALUE:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ds, word ptr [bp+SVC_ARG2]
	mov	si, word ptr [bp+SVC_ARG1]
	call	START_NAME_REQUEST
	mov	word ptr es:[di+PK_FUNCTION], 1
	mov	ax, word ptr [bp+SVC_ARG4]
	mov	word ptr es:[di+PK_CX], ax
	mov	ax, word ptr [bp+SVC_ARG3]
	mov	word ptr es:[di+PK_DX], ax
	call	SEND_PACKET_WAIT
	mov	ax, word ptr es:[di+PK_AX]
	call	FREE_PACKET
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf
; SVC_NAME_GET_VALUE: function 2: the name's value stored at ARG4:ARG3 (low word PK_DX, then
; PK_CX). It is stored even when the call fails.
SVC_NAME_GET_VALUE:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ds, word ptr [bp+SVC_ARG2]
	mov	si, word ptr [bp+SVC_ARG1]
	call	START_NAME_REQUEST
	mov	word ptr es:[di+PK_FUNCTION], 2
	call	SEND_PACKET_WAIT
	mov	ds, word ptr [bp+SVC_ARG4]
	mov	si, word ptr [bp+SVC_ARG3]
	mov	ax, word ptr es:[di+PK_DX]
	mov	word ptr [si], ax
	mov	ax, word ptr es:[di+PK_CX]
	mov	word ptr [si+DD_HI], ax
	mov	ax, word ptr es:[di+PK_AX]
	call	FREE_PACKET
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf
; SVC_NAME_ADD_2: the fourth name service, the same code as SVC_NAME_ADD (function 0). It was
; probably meant to delete the name (the kernel's function 3, DELETE_NAME_ENTRY), which the driver
; never asks for (a bug, at (*1)).
SVC_NAME_ADD_2:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ds, word ptr [bp+SVC_ARG2]
	mov	si, word ptr [bp+SVC_ARG1]
	call	START_NAME_REQUEST
	mov	word ptr es:[di+PK_FUNCTION], 0	; (*1)
	call	SEND_PACKET_WAIT
	mov	ax, word ptr es:[di+PK_AX]
	call	FREE_PACKET
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	retf

; START_NAME_REQUEST: ES:DI = a packet for request KRQ_NAMED_VALUE (SELECT_PACKET flags 5), with 8
; bytes from
; DS:SI (a name) copied into its data area (PACKET_BUFFER, which destroys DX).
START_NAME_REQUEST:	push	ax
	push	bx
	push	cx
	push	si
	push	ds
	mov	bx, si
	push	ds
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	es, word ptr ds:[COMM_AREA_SEG]
	pop	ds
	mov	al, PF_REQUEST+PF_KEEP
	call	SELECT_PACKET
	mov	word ptr es:[di+PK_REQUEST], KRQ_NAMED_VALUE
	mov	cx, 8
	call	PACKET_BUFFER
	xchg	di, bx
	xchg	si, di
	mov	cx, 8
	cld
	rep movsb
	mov	di, bx
	pop	ds
	pop	si
	pop	cx
	pop	bx
	pop	ax
	ret

; SVC_SELECTOR_TO_LINEAR_JUMP: a far jump on to SVC_SELECTOR_TO_LINEAR.
SVC_SELECTOR_TO_LINEAR_JUMP:	nosmart
	jmp	far ptr SVC_SELECTOR_TO_LINEAR
	smart

; ENVIRONMENT_SIZE: CX = (the paragraphs of DOS's current PSP's environment block, from its MCB,
; plus 5) times 16: the block's size in bytes plus 50h. AX, BX and ES are kept.
ENVIRONMENT_SIZE:	push	ax
	push	bx
	push	es
	mov	ah, DOS_GET_PSP
	int	21h
	mov	es, bx
	mov	bx, word ptr es:[PSP_ENVIRONMENT]
	dec	bx
	mov	es, bx
	mov	cx, word ptr es:[MCB_SIZE]
	add	cx, 5
	shl	cx, 1
	shl	cx, 1
	shl	cx, 1
	shl	cx, 1
	pop	es
	pop	bx
	pop	ax
	ret
	db	0

; COPY_ENVIRONMENT: an environment copied from DS:SI to ES:DI, up to and including its double zero.
; It has no length limit and ignores CX, so SVC_EXEC's 1000h-byte truncation (SVC_EXEC (*2)) does
; nothing and a large environment runs past the shared buffer (a bug). BX is loaded with
; PROMPT_PREFIX, which is never read. AH is destroyed.
COPY_ENVIRONMENT:	push	bx
	cld
	mov	ah, 1
	mov	bx, offset PROMPT_PREFIX
@@1:	lodsb
	stosb
	or	ah, al
	jne	@@2
	jmp	@@3
	jmp	@@3
@@2:	mov	ah, al
	jmp	@@1
@@3:	pop	bx
	ret

; PROMPT_PREFIX: 'PROMPT=' (loaded into BX by COPY_ENVIRONMENT but never read), then from +8
; CHECK_HANDLE's descriptor buffer (the access byte at +13).
PROMPT_PREFIX	db	'PROMPT=', 0, 0, 0, 0, 0, 0, 0, 0, 0

; CHECK_HANDLE: carry unless AX is a valid handle: a GDT selector (TI bit clear) whose descriptor,
; read by READ_DESCRIPTOR into PROMPT_PREFIX+8 with COMM_MAP_LOCK cleared meanwhile, has access bit 0
; set and bit 2 clear, as a task state segment's does (types 1, 3, 9, 0Bh). There is no check, and
; no carry, while CHECK_HANDLES is 0 (SVC_RUN_TASK clears it for its functions 1 and 5). DS is
; the driver's data.
CHECK_HANDLE:	cmp	byte ptr cs:CHECK_HANDLES, 0
	jne	@@1
	clc
	ret
@@1:	push	ax
	push	bx
	push	cx
	push	si
	push	ds
	push	es
	mov	es, word ptr ds:[COMM_AREA_SEG]
	xor	bx, bx
	xchg	word ptr es:[COMM_MAP_LOCK], bx
	push	bx
	test	ax, 4
	jne	@@3
	mov	si, ax
	push	cs
	pop	ds
	mov	bx, offset PROMPT_PREFIX+8
	call	READ_DESCRIPTOR
	mov	al, byte ptr cs:PROMPT_PREFIX+13
	and	al, 5
	cmp	al, 1
	jne	@@3
	clc
@@2:	pop	word ptr es:[COMM_MAP_LOCK]
	pop	es
	pop	ds
	pop	si
	pop	cx
	pop	bx
	pop	ax
	ret
@@3:	stc
	jmp	@@2
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
REFLECTORS	equ	$	; (an equate: a label would end CHECK_HANDLE's @@ scope)
	db	90h	; (*2)
; REFLECTORS: a "nop; call @@4" per interrupt (inferred: the driver's real mode interrupt
; reflectors). @@4 makes BX the interrupt's number times 4 from the call's return address (less
; REFLECTORS+4) and, unless the link with the base is down (BASE_LINK_STATE), passes the interrupt
; to the kernel as request KRQ_INTERRUPT (the registers in the packet, BP in PK_BP, the number in
; PK_FUNCTION), then returns by iret. @@4, BP after push ax and push bp: the AX slot, popped before
; the iret (the result goes there)
RFL_AX	equ	2
RFL_BX	equ	4	; the call's return address, exchanged for the caller's BX (popped before the iret)
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
	nop
	call	@@4
@@4:	push	ax
	push	bp
	mov	bp, sp
	xchg	word ptr [bp+RFL_AX], ax
	xchg	word ptr [bp+RFL_BX], bx
	sub	bx, offset REFLECTORS+4
	pop	bp
	push	es
	push	di
	push	ax
	mov	ax, seg DRV_DATA_START
	mov	es, ax
	cmp	word ptr es:[BASE_LINK_STATE], 0
	je	@@5
	pop	ax
	pop	di
	pop	es
	push	bp
	mov	bp, sp
	xchg	word ptr [bp+RFL_AX], ax
	pop	bp
	pop	ax
	pop	bx
	iret
@@5:	mov	es, word ptr es:[COMM_AREA_SEG]
	mov	al, PF_REQUEST+PF_KEEP
	call	SELECT_PACKET
	mov	word ptr es:[di+PK_REQUEST], KRQ_INTERRUPT
	mov	word ptr es:[di+PK_FUNCTION], bx
	mov	word ptr es:[di+PK_BP], bp	; (*1)
	pop	word ptr es:[di+PK_AX]
	pop	word ptr es:[di+PK_DI]
	pop	ax
	pop	bx
	pop	word ptr es:[di+PK_BX]
	push	bx
	push	ax
	mov	word ptr es:[di+PK_CX], cx
	mov	word ptr es:[di+PK_DX], dx
	mov	word ptr es:[di+PK_SI], si
	inc	byte ptr cs:REFLECT_DEPTH
	call	SEND_PACKET_WAIT
	dec	byte ptr cs:REFLECT_DEPTH
	push	word ptr es:[di+PK_AX]
	push	word ptr es:[di+PK_BX]
	push	word ptr es:[di+PK_CX]
	push	word ptr es:[di+PK_DX]
	push	word ptr es:[di+PK_SI]
	push	word ptr es:[di+PK_DI]
	clc
	cmp	word ptr es:[di+PK_FUNCTION], 0
	je	@@6
	stc
@@6:	pushf
	call	FREE_PACKET
	popf
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	es
	pushf
	push	bp
	mov	bp, sp
	xchg	word ptr [bp+RFL_AX+2], ax	; pushf added a word: the RFL_AX slot
	pop	bp
	popf
	pop	ax
	jae	@@7
	retf
@@7:	iret

DISK_TABLE_1	db	10h dup (0)	; the driver's copies of the two fixed disk parameter tables (INT 41h
DISK_TABLE_2	db	10h dup (0)	; and 46h; VECTOR_HOOK_ONE, COPY_DISK_TABLE)
IVT_SEG	dw	0	; the segment of the interrupt vector table (never written)
; a far pointer per interrupt vector the driver takes over (0 when not taken)
SAVED_VECTORS	dd	100h dup (0)

; VECTOR_SAVE_CLEAR, VECTOR_SAVE_ONE, VECTOR_RESTORE_ALL, VECTOR_HOOK_ONE, VECTOR_HOOK_ALL: the
; interrupt vectors the driver takes over: their save table (SAVED_VECTORS) cleared, one vector saved,
; all given back, one hooked (41h, 46h: the hard disk tables), all hooked again.
VECTOR_SAVE_CLEAR:	push	es
	push	cx
	push	ax
	push	di
	mov	ax, cs
	mov	es, ax
	mov	di, offset SAVED_VECTORS
	mov	cx, 200h
	cld
	xor	ax, ax
	rep stosw
	pop	di
	pop	ax
	pop	cx
	pop	es
	ret
; VECTOR_SAVE_ONE: the real mode vector AL saved in SAVED_VECTORS, unless a copy is already held
; there.
VECTOR_SAVE_ONE:	push	es
	push	ax
	push	bx
	push	si
	xor	ah, ah
	mov	si, ax
	shl	si, 1
	shl	si, 1
	mov	bx, word ptr cs:[si+SAVED_VECTORS]
	or	bx, word ptr cs:[si+SAVED_VECTORS+2]
	jne	@@1
	mov	es, word ptr cs:IVT_SEG
	mov	ax, word ptr es:[si]
	mov	word ptr cs:[si+SAVED_VECTORS], ax
	mov	ax, word ptr es:[si+FP_SEG]
	mov	word ptr cs:[si+SAVED_VECTORS+2], ax
@@1:	pop	si
	pop	bx
	pop	ax
	pop	es
	ret
; VECTOR_RESTORE_ALL: every saved vector given back. The copies stay in SAVED_VECTORS (unlike
; VECTOR_RESTORE_ONE), so VECTOR_HOOK_ALL can hook the same vectors again.
VECTOR_RESTORE_ALL:	push	ds
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	es
	pushf
	cli
	mov	ax, cs
	mov	ds, ax
	mov	es, word ptr cs:IVT_SEG
	xor	al, al
	xor	bx, bx
@@1:	mov	dx, word ptr cs:[bx+SAVED_VECTORS]
	mov	cx, word ptr cs:[bx+SAVED_VECTORS+2]
	mov	si, cx
	or	si, dx
	je	@@2
	mov	word ptr es:[bx], dx
	mov	word ptr es:[bx+FP_SEG], cx
@@2:	inc	al
	add	bx, 4
	cmp	al, 0
	jne	@@1
	popf
	pop	es
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	ds
	ret
; VECTOR_RESTORE_ONE: the real mode vector AL given back its saved value (SAVED_VECTORS), if one
; was saved, and the saved copy cleared.
VECTOR_RESTORE_ONE	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	ds
	push	ax
	push	bx
	push	dx
	push	si
	mov	bx, cs
	mov	ds, bx
	xor	bx, bx
	mov	bl, al
	shl	bx, 1
	shl	bx, 1
	mov	dx, word ptr cs:[bx+SAVED_VECTORS]
	mov	cx, word ptr cs:[bx+SAVED_VECTORS+2]
	mov	si, dx
	or	si, cx
	je	@@3
	mov	word ptr ds:[bx+SAVED_VECTORS], 0
	mov	word ptr ds:[bx+SAVED_VECTORS+2], 0
	mov	ds, word ptr cs:IVT_SEG
	pushf
	cli
	mov	word ptr [bx], dx
	mov	word ptr [bx+FP_SEG], cx
	popf
@@3:	pop	si
	pop	dx
	pop	bx
	pop	ax
	pop	ds
	ret
; VECTOR_HOOK_ONE: the vector AL pointed at the driver's reflector for it (REFLECTORS+4n). The fixed
; disk table vectors 41h and 46h are pointed instead at the driver's copies of the tables
; (DISK_TABLE_1 and _2, which COPY_DISK_TABLE fills). BX is destroyed.
VECTOR_HOOK_ONE:	push	ds
	push	ax
	push	dx
	push	cs
	pop	ds
	pushf
	cli
	cmp	al, 41h
	jne	@@1
	xor	dx, dx
	mov	ds, dx
	mov	dx, offset DISK_TABLE_1
	mov	word ptr ds:[IVT_INT41_OFFSET], dx
	mov	word ptr ds:[IVT_INT41_SEGMENT], cs
	jmp	@@3
@@1:	cmp	al, 46h
	jne	@@2
	xor	dx, dx
	mov	ds, dx
	mov	dx, offset DISK_TABLE_2
	mov	word ptr ds:[IVT_INT46_OFFSET], dx
	mov	word ptr ds:[IVT_INT46_SEGMENT], cs
	jmp	@@3
@@2:	mov	dl, al
	xor	dh, dh
	shl	dx, 1
	shl	dx, 1
	mov	bx, dx
	add	dx, offset REFLECTORS
	mov	ds, word ptr cs:IVT_SEG
	mov	word ptr [bx], dx
	mov	word ptr [bx+FP_SEG], cs
@@3:	popf
	pop	dx
	pop	ax
	pop	ds
	ret
; VECTOR_HOOK_ALL: every vector that has a copy in SAVED_VECTORS hooked again (VECTOR_SAVE_ONE
; keeps the copy already there; VECTOR_HOOK_ONE).
VECTOR_HOOK_ALL:	push	es
	push	ds
	push	ax
	push	bx
	push	cx
	push	si
	pushf
	cli
	mov	ax, cs
	mov	ds, ax
	xor	al, al
	mov	si, offset SAVED_VECTORS
@@1:	mov	cx, word ptr [si]
	or	cx, word ptr [si+FP_SEG]
	je	@@2
	call	VECTOR_SAVE_ONE
	call	VECTOR_HOOK_ONE
@@2:	inc	al
	add	si, 4
	cmp	al, 0
	jne	@@1
	popf
	pop	si
	pop	cx
	pop	bx
	pop	ax
	pop	ds
	pop	es
	ret
; SERVE_REFLECT_IRQ: the interrupt whose number times 4 is PK_FUNCTION given to its real mode
; handler: the saved vector when the driver has taken the interrupt over (SAVED_VECTORS), else the
; one in the vector table.
SERVE_REFLECT_IRQ	equ	$
	mov	bx, word ptr es:[di+PK_FUNCTION]
	mov	ax, word ptr cs:[bx+SAVED_VECTORS]
	or	ax, word ptr cs:[bx+SAVED_VECTORS+2]
	je	@@3
	pushf
	call	dword ptr cs:[bx+SAVED_VECTORS]
	jmp	@@4
@@3:	xor	ax, ax
	mov	es, ax
	pushf
	call	dword ptr es:[bx]
@@4:	ret
	db	0Bh dup (0)

; QUERY_DESQVIEW: AX = DESQview's version (INT 21h AX=2B01h, CX:DX "DESQ"), 0 without it; ZF set
; with AX 0, clear otherwise (SVC_EXEC (*3) tests the flag).
QUERY_DESQVIEW:	mov	cx, 4445h
	mov	dx, 5351h
	mov	ax, DOS_SET_DATE*256+1
	int	21h
	cmp	al, 0FFh
	je	@@1
	mov	ax, bx
	ret
@@1:	xor	ax, ax
	ret

; VIDEO_BUFFER: ES:DI = the text video buffer (B000h or B800h, or the shadow buffer a
; multitasker gives through INT 10h AH=FEh).
VIDEO_BUFFER:	mov	bl, 1
	mov	ax, 1111h
	int	15h
	int	11h
	mov	bx, 0B000h
	and	al, 30h
	cmp	al, 30h
	je	@@1
	mov	bx, 0B800h
@@1:	mov	es, bx
	xor	di, di
	mov	ah, 0FEh
	int	10h
	ret

	db	0Dh dup (0)
REFLECT_DEPTH	db	0	; the depth of reflected interrupts (counted, never read)
	db	0
EXIT_SS	dw	0	; the stack while SERVE_REAL_PSP ends a PSP (DOS function 4Ch changes it)
EXIT_SP	dw	0
SAVED_DTA_SEG	dw	0	; the disk transfer area SAVE_DTA keeps
SAVED_DTA_OFF	dw	0
SERVED_PACKET_SEG	dw	0	; the packet WAIT_FOR_KERNEL is serving, for INT23_HOOK
SERVED_PACKET_OFF	dw	0
DOS_CALL_ACTIVE	db	0	; 1 during DOS_CALL_TRACKED
DOS_CALL_SS	dw	0	; its stack, to give up the DOS call
DOS_CALL_SP	dw	0
; REQUEST_TABLE: the driver's routine for each request from the kernel (RQ_*), called by
; WAIT_FOR_KERNEL. The routines get the packet in ES:DI and put what goes back into it.
REQUEST_TABLE	dw	offset UNKNOWN_KERNEL_REQUEST	; 00h
	dw	offset SERVE_TEST	; RQ_TEST
	dw	offset UNKNOWN_KERNEL_REQUEST	; 02h
	dw	offset SERVE_NOTHING	; RQ_UNSUPPORTED
	dw	offset SERVE_DOS_CALL	; RQ_DOS_CALL
	dw	offset UNKNOWN_KERNEL_REQUEST	; 05h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 06h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 07h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 08h
	dw	offset SERVE_CALL_VECTOR	; RQ_CALL_VECTOR
	dw	offset UNKNOWN_KERNEL_REQUEST	; 0Ah
	dw	offset SERVE_REFLECT_IRQ	; RQ_REFLECT_IRQ
	dw	offset UNKNOWN_KERNEL_REQUEST	; 0Ch
	dw	offset SERVE_INTERRUPT	; RQ_INTERRUPT
	dw	offset SERVE_INTERRUPT_ONLY	; RQ_INTERRUPT_ONLY
	dw	offset SERVE_PORT_IO	; RQ_PORT_IO
	dw	offset SERVE_READ_MEMORY	; RQ_READ_MEMORY
	dw	offset SERVE_WRITE_MEMORY	; RQ_WRITE_MEMORY
	dw	offset SERVE_KEYBOARD	; RQ_KEYBOARD
	dw	offset SERVE_COPY_MEMORY	; RQ_COPY_MEMORY
	dw	offset UNKNOWN_KERNEL_REQUEST	; 14h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 15h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 16h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 17h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 18h
	dw	offset SERVE_SLOT	; RQ_SLOT
	dw	offset UNKNOWN_KERNEL_REQUEST	; 1Ah
	dw	offset UNKNOWN_KERNEL_REQUEST	; 1Bh
	dw	offset UNKNOWN_KERNEL_REQUEST	; 1Ch
	dw	offset UNKNOWN_KERNEL_REQUEST	; 1Dh
	dw	offset SERVE_WRITE_STRING	; RQ_WRITE_STRING
	dw	offset SERVE_HOOK_VECTORS	; RQ_HOOK_VECTORS
	dw	offset SERVE_REAL_PSP	; RQ_REAL_PSP
	dw	offset SERVE_MOUSE	; RQ_MOUSE
	dw	offset UNKNOWN_KERNEL_REQUEST	; 22h
	dw	offset SERVE_INTERRUPT_BUFFER	; RQ_INTERRUPT_BUFFER
	dw	offset UNKNOWN_KERNEL_REQUEST	; 24h
	dw	offset SERVE_INTERRUPT_ES_BP	; RQ_INTERRUPT_ES_BP
	dw	offset SERVE_DISK	; RQ_DISK
	dw	offset UNKNOWN_KERNEL_REQUEST	; 27h
	dw	offset SERVE_TRACE	; RQ_TRACE
	dw	offset SERVE_SECTOR_SIZE	; RQ_SECTOR_SIZE
	dw	offset SERVE_DOS_EXEC	; RQ_DOS_EXEC
; DOS_CALL_TABLE: the routine for each of RQ_DOS_CALL's functions (DF_*).
DOS_CALL_TABLE	dw	offset MARK_PACKET_UNSUPPORTED	; DF_UNSUPPORTED
	dw	offset SERVE_DOS_PRINT_STRING	; DF_PRINT_STRING
	dw	offset SERVE_DOS_REGS_IN	; DF_REGS_IN
	dw	offset SERVE_DOS_REGS	; DF_REGS
	dw	offset SERVE_DOS_LOCK	; DF_LOCK
	dw	offset SERVE_DOS_EXT_ERROR	; DF_EXT_ERROR
	dw	offset SERVE_DOS_SET_VECTOR	; DF_SET_VECTOR
	dw	offset SERVE_DOS_EXT_COUNTRY	; DF_EXT_COUNTRY
	dw	offset SERVE_DOS_TWO_BUFFERS	; DF_TWO_BUFFERS
	dw	offset SERVE_DOS_BUFFER	; DF_BUFFER
	dw	offset SERVE_DOS_GET_CWD	; DF_GET_CWD
	dw	offset SERVE_DOS_RENAME	; DF_RENAME
	dw	offset SERVE_DOS_COUNTRY	; DF_COUNTRY
	dw	offset SERVE_DOS_CASE_MAP	; DF_CASE_MAP
	dw	offset SERVE_DOS_SET_PRINTER	; DF_SET_PRINTER
	dw	offset SERVE_DOS_GET_PRINTER	; DF_GET_PRINTER
	dw	offset SERVE_DOS_REDIRECTION	; DF_REDIRECTION
	dw	offset SERVE_DOS_FIND_FIRST	; DF_FIND_FIRST
	dw	offset SERVE_DOS_FIND_NEXT	; DF_FIND_NEXT
	dw	offset SERVE_DOS_FCB	; DF_FCB
	dw	offset SERVE_DOS_FCB_DTA	; DF_FCB_DTA
	dw	offset SERVE_DOS_PARSE_NAME	; DF_PARSE_NAME
	dw	offset SERVE_DOS_DRIVE_INFO	; DF_DRIVE_INFO
	dw	offset SERVE_DOS_SEGMENT	; DF_SEGMENT
	dw	offset SERVE_DOS_INTERRUPT_REGS	; DF_INTERRUPT_REGS
	dw	offset SERVE_DOS_LOAD_SLOT	; DF_LOAD_SLOT
	dw	offset MARK_PACKET_UNSUPPORTED	; 1Ah (not used)
	dw	offset MARK_PACKET_UNSUPPORTED	; 1Bh (not used)
	dw	offset SERVE_DOS_BLOCK_IO	; DF_BLOCK_IO

; AL at entry: the kind of wait (every kind ends on an answer; 2 also ends after one request has
; been served)
WFB_KIND	equ	-2
; WAIT_FOR_KERNEL: the kernel's packets taken from COMM_REQUEST_QUEUE (UNQUEUE_PACKET; an empty
; queue is fatal, trace TM_NO_PACKET_SENT) until the answer to one of the driver's own packets comes
; (flag 2: freed unless flag 4 keeps it; AX 1, AH 0). A request (flag 1) is served on the way (the
; CLIENT_CALLBACK first when it is on, which takes the request by returning AX nonzero; else
; REQUEST_TABLE; requests from 2Bh on are fatal, trace TM_INVALID_PACKET), marked answered and
; queued back (QUEUE_PACKET). With AL 2 the wait also ends after one request has been served (AH 1).
; A packet with neither flag is traced (TM_UNEXPECTED_PACKET). SERVED_PACKET_SEG keeps the packet
; being served. A probable bug in the callback call (*1): DX, never set here, is pushed as a far
; pointer's offset where the BX computed at (*2) was surely meant.
WAIT_FOR_KERNEL:	push	ds
	push	bp
	mov	bp, sp
	sub	sp, 2
	mov	byte ptr [bp+WFB_KIND], al
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
@@1:	call	@@8
	jae	@@2
	mov	ah, 0
	jmp	short @@3
@@2:	cmp	ax, 0
	je	@@1
	cmp	byte ptr [bp+WFB_KIND], 2
	jne	@@1
	mov	ah, 1
@@3:	mov	sp, bp
	pop	bp
	pop	ds
	ret
@@4:	push	ax
	push	bx
	push	cx
	push	dx
	push	bp
	push	si
	push	di
	push	es
	push	ds
	push	word ptr cs:SERVED_PACKET_SEG
	push	word ptr cs:SERVED_PACKET_OFF
	mov	word ptr cs:SERVED_PACKET_SEG, es
	mov	word ptr cs:SERVED_PACKET_OFF, di
	mov	bx, word ptr es:[di+PK_REQUEST]
	shl	bx, 1
	cmp	bx, 56h
	jb	@@5
	shr	bx, 1
	push	bx
	TRACE	TM_INVALID_PACKET, 2
	mov	al, 1
	mov	ah, DOS_EXIT
	int	21h
@@5:	xor	ah, ah
	mov	al, byte ptr ds:[CLIENT_CALLBACK_ON]
	cmp	ax, 0
	je	@@6
	push	bx
	mov	al, byte ptr es:[di+PK_BUFFER2]
	call	PACKET_DATA
	mov	bx, si	; (*2)
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	mov	ax, si
	push	es
	push	di
	push	es
	push	ax
	push	es
	push	dx	; (*1)
	call	dword ptr ds:[CLIENT_CALLBACK]
	add	sp, 0Ch
	pop	bx
@@6:	cmp	ax, 0
	jne	@@7
	call	word ptr cs:[bx+REQUEST_TABLE]
@@7:	pop	word ptr cs:SERVED_PACKET_OFF
	pop	word ptr cs:SERVED_PACKET_SEG
	pop	ds
	pop	es
	pop	di
	pop	si
	pop	bp
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@8:	push	di
	call	UNQUEUE_PACKET
	jae	@@9
	TRACE	TM_NO_PACKET_SENT
	mov	al, 1
	mov	ah, DOS_EXIT
	int	21h
@@9:	mov	al, byte ptr es:[di+PK_FLAGS]
	test	al, 2
	je	@@11
	test	al, 4
	jne	@@10
	call	FREE_PACKET
@@10:	mov	ax, 1
	jmp	@@13
@@11:	test	al, 1
	je	@@12
	call	@@4
	or	byte ptr es:[di+PK_FLAGS], PF_ANSWERED
	call	QUEUE_PACKET
	mov	ax, 1
	jmp	@@14
@@12:	TRACE	TM_UNEXPECTED_PACKET
	call	UNEXPECTED_PACKET_HOOK
	jmp	@@14
@@13:	stc
	jmp	short @@15
@@14:	clc
@@15:	pop	di
	ret
; UNKNOWN_KERNEL_REQUEST: the driver's handler for a kernel request the driver does not support:
; traced (TM_INVALID_PACKET) with its number, the program then ended.
UNKNOWN_KERNEL_REQUEST	equ	$
	shr	bx, 1
	push	bx
	TRACE	TM_INVALID_PACKET, 2
	mov	word ptr es:[di+PK_REQUEST], RQ_UNSUPPORTED
	ret
; SERVE_NOTHING: the driver's handler for kernel request RQ_UNSUPPORTED, which needs nothing done.
SERVE_NOTHING	equ	$
	ret
; SERVE_TEST: the driver's handler for kernel request RQ_TEST: the packet answered as request
; RQ_UNSUPPORTED (PK_REQUEST).
SERVE_TEST	equ	$
	mov	word ptr es:[di+PK_REQUEST], RQ_UNSUPPORTED
	ret
; SERVE_REAL_PSP: PK_FUNCTION 1: 100h bytes taken from DOS and made a PSP (DOS function 55h), its
; segment in PK_AX (0 when there is no memory), and the caller's PSP made current again. 2: the PSP
; PK_AX ended: its modules closed (CLOSE_OWNER_SLOTS), then DOS function 4Ch called for it, which
; comes back to PROCESS_ENDED, and its memory freed. Others are traced and end the program.
SERVE_REAL_PSP	equ	$
	mov	ax, word ptr es:[di+PK_FUNCTION]
	cmp	al, 1
	jne	@@16
	call	@@19
	jmp	@@18
@@16:	cmp	al, 2
	jne	@@17
	call	@@22
	jmp	@@18
@@17:	shr	bx, 1
	push	bx
	TRACE	TM_BAD_PACKET_DATA, 2
	mov	al, 1
	mov	ah, DOS_EXIT
	int	21h
@@18:	ret
@@19:	mov	cx, word ptr es:[di+PK_AX]
	mov	bx, 10h
	mov	ah, DOS_ALLOC
	call	dword ptr cs:DOS_ALLOC_ENTRY
	jae	@@20
	mov	word ptr es:[di+PK_AX], 0
	ret
@@20:	mov	word ptr es:[di+PK_AX], ax
	mov	dx, ax
	mov	ah, DOS_MAKE_PSP
	int	21h
	cmp	cx, 0
	je	@@21
	mov	bx, dx
	mov	ah, DOS_SET_PSP
	int	21h
@@21:	ret
@@22:	mov	bx, word ptr es:[di+PK_AX]
	call	CLOSE_OWNER_SLOTS	; (*1)
	mov	ds, bx
	mov	ah, DOS_SET_PSP
	int	21h
	mov	ds, word ptr es:[di+PK_AX]
	mov	word ptr ds:[PSP_TERMINATE_OFF], offset PROCESS_ENDED
	mov	word ptr ds:[PSP_TERMINATE_SEG], cs
	dec	bx
	mov	es, bx
	inc	bx
	cmp	bx, word ptr es:[MCB_OWNER]
	jne	@@23
	xor	bx, bx
@@23:	push	bx
	mov	word ptr cs:EXIT_SS, ss
	mov	word ptr cs:EXIT_SP, sp
	sub	sp, 50h
	mov	es, word ptr ds:[PSP_PARENT_PSP]
	mov	word ptr es:[PSP_STACK+2], ss
	mov	word ptr es:[PSP_STACK], sp
	mov	ah, DOS_EXIT
	call	DOS_CALL_TRACKED
; DOS comes back here from the ended program's AH=4Ch (its PSP's terminate address, set above).
PROCESS_ENDED	label	near
	mov	ss, word ptr cs:EXIT_SS
	mov	sp, word ptr cs:EXIT_SP
	pop	bx
	cmp	bx, 0
	je	@@24
	mov	es, bx
	mov	ah, DOS_FREE
	call	DOS_CALL_TRACKED
@@24:	ret
; SERVE_CALL_VECTOR: the real mode routine called whose address is at 0:PK_FUNCTION (FAR_CALL_STUB).
; The kernel never sends this request.
SERVE_CALL_VECTOR	equ	$
	xor	ax, ax
	mov	ds, ax
	mov	bx, word ptr es:[di+PK_FUNCTION]
	mov	ax, word ptr [bx]
	mov	word ptr cs:FAR_CALL_STUB+1, ax
	mov	ax, word ptr [bx+FP_SEG]
	mov	word ptr cs:FAR_CALL_STUB+3, ax
	jmp	FAR_CALL_STUB

; FAR_CALL_STUB: SERVE_CALL_VECTOR's far call, patched with the real mode vector at 0:PK_FUNCTION.
; Unlike SERVE_REFLECT_IRQ it pushes no flags; the kernel never sends request RQ_CALL_VECTOR. The
; request handlers follow it.
FAR_CALL_STUB:	call	far ptr PATCHED_FAR_TARGET
	ret
; SERVE_READ_MEMORY: PK_CX bytes at the linear address PK_AX:PK_BX, below 1M, copied into the
; packet's buffer.
SERVE_READ_MEMORY	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	push	si
	mov	ax, word ptr es:[di+PK_AX]
	mov	bx, word ptr es:[di+PK_BX]
	call	LINEAR_TO_SEGMENTED
	mov	ds, ax
	mov	si, bx
	mov	cx, word ptr es:[di+PK_CX]
	pop	di
	push	cx
	and	cx, 1
	cld
	rep movsb
	pop	cx
	shr	cx, 1
	rep movsw
	ret
; SERVE_WRITE_MEMORY: PK_CX bytes of the packet's buffer copied to the linear address PK_AX:PK_BX,
; below 1M.
SERVE_WRITE_MEMORY	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	mov	ax, word ptr es:[di+PK_AX]
	mov	bx, word ptr es:[di+PK_BX]
	call	LINEAR_TO_SEGMENTED
	mov	cx, word ptr es:[di+PK_CX]
	push	es
	pop	ds
	mov	es, ax
	mov	di, bx
	push	cx
	and	cx, 1
	cld
	rep movsb
	pop	cx
	shr	cx, 1
	rep movsw
	ret
; SERVE_PORT_IO: Packet service for port and interrupt flag access. Packet word 0Ah BH
; picks the action: 0 reads port DX into word 0Ch, 1 writes word 0Ch to port DX (BL 0 for a
; byte, else a word), 2 returns IF and disables interrupts, 3 enables them.
SERVE_PORT_IO	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	bx, word ptr es:[di+PK_AX]
	cmp	bh, 2
	jne	@@1
	pushf
	pop	ax
	and	ax, 200h
	mov	word ptr es:[di+PK_AX], ax
	cli
	jmp	short @@7
	db	90h, 0EBh, 0Ah, 90h	; nop, then a jump (not reached) to 3A1Ah
@@1:	cmp	bh, 3
	jne	@@2
	sti
	jmp	@@7
@@2:	mov	ax, word ptr es:[di+PK_BX]
	mov	dx, word ptr es:[di+PK_DX]
	cmp	bh, 0
	jne	@@5
	cmp	bl, 0
	jne	@@3
	in	al, dx
	jmp	@@4
@@3:	in	ax, dx
@@4:	mov	word ptr es:[di+PK_BX], ax
	jmp	short @@7
@@5:	cmp	bl, 0
	jne	@@6
	out	dx, al
	jmp	@@7
@@6:	out	dx, ax
@@7:	ret
; PACKET_LINEAR_PTRS: DS:SI = the packet's linear source address (PK_AX:PK_BX) and ES:DI = its
; destination (PK_CX:PK_DX), as real mode pointers (LINEAR_TO_SEGMENTED).
PACKET_LINEAR_PTRS	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	ax
	push	bx
	push	cx
	push	dx
	mov	ax, word ptr es:[di+PK_AX]
	mov	bx, word ptr es:[di+PK_BX]
	call	LINEAR_TO_SEGMENTED
	push	ax
	push	bx
	mov	ax, word ptr es:[di+PK_CX]
	mov	bx, word ptr es:[di+PK_DX]
	call	LINEAR_TO_SEGMENTED
	mov	es, ax
	mov	di, bx
	pop	si
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
; PACKET_LINEAR_PTRS_HIGH: the same pointers with as much of each address as fits (up to FFF0h
; and its low nibble) in the offset, for the copies SERVE_COPY_MEMORY runs downwards.
PACKET_LINEAR_PTRS_HIGH	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	ax
	push	bx
	push	cx
	push	dx
	xor	ax, ax
	mov	bx, 0FFF0h
	push	ax
	push	bx
	mov	ax, word ptr es:[di+PK_AX]
	mov	bx, word ptr es:[di+PK_BX]
	pop	dx
	pop	cx
	cmp	cx, ax
	jne	@@8
	cmp	dx, bx
	jae	@@9
	mov	bx, dx
	jmp	short @@9
@@8:	ja	@@9
	mov	ax, cx
	mov	bx, dx
@@9:	mov	dx, bx
	push	dx
	mov	ax, word ptr es:[di+PK_AX]
	mov	bx, word ptr es:[di+PK_BX]
	sub	bx, dx
	sbb	ax, 0
	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	mov	ax, word ptr es:[di+PK_BX]
	and	ax, 0Fh
	pop	dx
	or	ax, dx
	push	ax
	push	bx
	xor	ax, ax
	mov	bx, 0FFF0h
	push	ax
	push	bx
	mov	ax, word ptr es:[di+PK_CX]
	mov	bx, word ptr es:[di+PK_DX]
	pop	dx
	pop	cx
	cmp	cx, ax
	jne	@@10
	cmp	dx, bx
	jae	@@11
	mov	bx, dx
	jmp	short @@11
@@10:	ja	@@11
	mov	ax, cx
	mov	bx, dx
@@11:	mov	dx, bx
	push	dx
	mov	ax, word ptr es:[di+PK_CX]
	mov	bx, word ptr es:[di+PK_DX]
	sub	bx, dx
	sbb	ax, 0
	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	mov	ax, word ptr es:[di+PK_DX]
	and	ax, 0Fh
	pop	dx
	or	ax, dx
	mov	es, bx
	mov	di, ax
	pop	ds
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
; SERVE_COPY_MEMORY: a copy from the linear address PK_AX:PK_BX to PK_CX:PK_DX, both below 1M; PK_SI
; is the count and PK_FUNCTION (CM_*) says bytes or words and the direction. Others are traced and
; end the program.
SERVE_COPY_MEMORY	equ	$
	mov	ax, word ptr es:[di+PK_FUNCTION]
	cmp	al, 0
	jne	@@14
	mov	ax, word ptr es:[di+PK_CX]
	mov	bx, word ptr es:[di+PK_DX]
	push	ax
	push	bx
	mov	ax, word ptr es:[di+PK_AX]
	mov	bx, word ptr es:[di+PK_BX]
	pop	dx
	pop	cx
	cmp	ax, cx
	jne	@@12
	cmp	bx, dx
@@12:	mov	cx, word ptr es:[di+PK_SI]
	jae	@@13
	call	PACKET_LINEAR_PTRS_HIGH
	add	si, cx
	add	di, cx
	dec	si
	dec	di
	push	cx
	and	cx, 1
	std
	rep	movsb
	pop	cx
	dec	si
	dec	di
	shr	cx, 1
	rep	movsw
	cld
	jmp	@@19
@@13:	call	PACKET_LINEAR_PTRS
	push	cx
	and	cx, 1
	cld
	rep	movsb
	pop	cx
	shr	cx, 1
	rep	movsw
	jmp	@@19
@@14:	cld
	mov	cx, word ptr es:[di+PK_SI]
	cmp	al, 1
	jne	@@15
	call	PACKET_LINEAR_PTRS
	rep	movsb
	jmp	@@19
@@15:	cmp	al, 2
	jne	@@16
	call	PACKET_LINEAR_PTRS_HIGH
	std
	rep	movsb
	cld
	jmp	@@19
@@16:	cmp	al, 3
	jne	@@17
	call	PACKET_LINEAR_PTRS
	rep	movsw
	jmp	@@19
@@17:	cmp	al, 4
	jne	@@18
	call	PACKET_LINEAR_PTRS_HIGH
	std
	rep	movsw
	cld
	jmp	@@19
@@18:	TRACE	TM_COPY_IN_BASE
	mov	al, 1
	mov	ah, DOS_EXIT
	int	21h
@@19:	ret
; SERVE_INTERRUPT: runs a real mode interrupt for the packet. PK_FUNCTION, its number, is patched
; into an INT instruction. AX to DX and the flags are loaded from the packet, and after the call
; they are stored back into it.
SERVE_INTERRUPT	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	es
	push	di
	mov	ax, word ptr es:[di+PK_FUNCTION]
	mov	byte ptr cs:PACKET_INT+1, al
	call	LOAD_PACKET_REGS
PACKET_INT	equ	$	; the INT whose number SERVE_INTERRUPT patches
	int	7Fh
	pop	di
	pop	es
	call	STORE_REGS_TO_PACKET
	ret
; SERVE_INTERRUPT_ONLY: INT PK_FUNCTION with the packet's AX to DX and flags; nothing comes back.
SERVE_INTERRUPT_ONLY	equ	$
	mov	ax, word ptr es:[di+PK_FUNCTION]
	mov	byte ptr cs:INTERRUPT_ONLY_INT+1, al
	call	LOAD_PACKET_REGS
INTERRUPT_ONLY_INT	equ	$	; its number is patched above
	int	7Fh
	ret
; SERVE_INTERRUPT_BUFFER: INT PK_FUNCTION with the packet's registers and ES:DX the packet's buffer;
; the registers do not come back.
SERVE_INTERRUPT_BUFFER	equ	$
	mov	ax, word ptr es:[di+PK_FUNCTION]
	mov	byte ptr cs:INTERRUPT_BUFFER_INT+1, al
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	call	LOAD_PACKET_REGS
	mov	dx, si
INTERRUPT_BUFFER_INT	equ	$	; its number is patched above
	int	7Fh
	ret
; SERVE_WRITE_STRING: INT PK_FUNCTION with the packet's registers and ES:BP the packet's buffer (INT
; 10h function 13h, write a string).
SERVE_WRITE_STRING	equ	$
	push	bp
	mov	ax, word ptr es:[di+PK_FUNCTION]
	mov	byte ptr cs:WRITE_STRING_INT+1, al
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	mov	bp, si
	call	LOAD_PACKET_REGS
WRITE_STRING_INT	equ	$	; its number is patched above
	int	7Fh
	pop	bp
	ret
; SERVE_KEYBOARD: INT 16h with the packet's registers, which come back. When the client has set a
; transfer target (SVC_SET_INT16_HOOK), that is called instead with AX on the stack.
SERVE_KEYBOARD	equ	$
	push	es
	push	ds
	push	di
	cmp	byte ptr ds:[TARGET_SET], 0
	jne	@@20
	call	LOAD_PACKET_REGS
	int	16h
	jmp	@@21
@@20:	call	LOAD_PACKET_REGS
	push	ax
	call	dword ptr ds:[TRANSFER_TARGET]
	add	sp, 2
	or	ax, ax
@@21:	pop	di
	pop	ds
	pop	es
	call	STORE_REGS_TO_PACKET
	ret
; SERVE_INTERRUPT_ES_BP: INT PK_FUNCTION with the packet's registers; besides these the ES and BP it
; returns come back, in PK_SI and PK_DI. The kernel never sends this request.
SERVE_INTERRUPT_ES_BP	equ	$
	mov	ax, word ptr es:[di+PK_FUNCTION]
	mov	byte ptr cs:INTERRUPT_ES_BP_INT+1, al
	call	LOAD_PACKET_REGS
	push	es
INTERRUPT_ES_BP_INT	equ	$	; its number is patched above
	int	7Fh
	mov	si, es
	pop	es
	call	STORE_REGS_TO_PACKET
	mov	word ptr es:[di+PK_SI], si
	mov	word ptr es:[di+PK_DI], bp
	ret
; SERVE_DISK: INT 13h with the packet's registers and ES:BX the packet's buffer; the caller's BX
; comes back.
SERVE_DISK	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	call	LOAD_PACKET_REGS
	push	bx
	mov	bx, si
	int	13h
	pop	bx
	call	STORE_REGS_TO_PACKET
	ret
; SERVE_DOS_CALL: a DOS call: PK_FUNCTION (DF_*) picks the routine in DOS_CALL_TABLE that sets up
; the registers and buffers for it. An unknown function is only traced.
SERVE_DOS_CALL	equ	$
	mov	bx, word ptr es:[di+PK_FUNCTION]
	shl	bx, 1
	cmp	bx, 3Ah
	jb	@@22
	shr	bx, 1
	push	bx
	TRACE	TM_BAD_DOS_PACKET, 2
	jmp	@@23
@@22:	call	word ptr cs:[bx+DOS_CALL_TABLE]
@@23:	ret
; LOAD_PACKET_REGS: Loads the flags and AX, BX, CX, DX from the request packet at ES:DI before an
; interrupt is issued for the kernel.
LOAD_PACKET_REGS	equ	$	; (an equate: a label would end the routine's @@ scope)
@@24:	mov	ah, byte ptr es:[di+PK_REG_FLAGS]
	sahf
	mov	ax, word ptr es:[di+PK_AX]
	mov	bx, word ptr es:[di+PK_BX]
	mov	cx, word ptr es:[di+PK_CX]
	mov	dx, word ptr es:[di+PK_DX]
	ret
; STORE_REGS_TO_PACKET: Stores AX, BX, CX, DX and the flags (from LAHF) in the packet at ES:DI. This
; is the reverse of LOAD_PACKET_REGS.
STORE_REGS_TO_PACKET	equ	$	; (an equate: a label would end the routine's @@ scope)
@@25:	mov	word ptr es:[di+PK_AX], ax
	mov	word ptr es:[di+PK_BX], bx
	mov	word ptr es:[di+PK_CX], cx
	mov	word ptr es:[di+PK_DX], dx
	lahf
	mov	byte ptr es:[di+PK_REG_FLAGS], ah
	ret
; MARK_PACKET_UNSUPPORTED: Sets the request word at packet +6 to 3 and returns. The other
; request handlers use this same step after tracing an unknown subfunction, so it marks the
; packet's request as failed.
MARK_PACKET_UNSUPPORTED	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	word ptr es:[di+PK_REQUEST], RQ_UNSUPPORTED
	ret
; SERVE_DOS_PRINT_STRING: the buffer printed (function 09h).
SERVE_DOS_PRINT_STRING	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	push	es
	pop	ds
	mov	dx, si
	mov	ah, DOS_PRINT
	call	DOS_CALL_TRACKED
	ret
; SERVE_DOS_BUFFER: a DOS call with DS:DX the buffer; AX to DX come back.
SERVE_DOS_BUFFER	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	push	es
	pop	ds
	call	LOAD_PACKET_REGS
	xchg	si, dx
	call	DOS_CALL_TRACKED
	xchg	si, dx
	call	STORE_REGS_TO_PACKET
	ret
; SERVE_DOS_BLOCK_IO: a DOS call with DS from PK_SI: DOS reads or writes the caller's own memory
; (3Fh, 40h).
SERVE_DOS_BLOCK_IO	equ	$
	call	LOAD_PACKET_REGS
	mov	ds, word ptr es:[di+PK_SI]
	call	DOS_CALL_TRACKED
	call	STORE_REGS_TO_PACKET
	ret
; SERVE_DOS_GET_PRINTER: a DOS call with ES:DI the buffer (5E03h, get the printer setup string).
SERVE_DOS_GET_PRINTER	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	call	LOAD_PACKET_REGS
	push	di
	mov	di, si
	call	DOS_CALL_TRACKED
	pop	di
	call	STORE_REGS_TO_PACKET
	ret
; SERVE_DOS_REDIRECTION: a DOS call with DS:SI the first buffer and ES:DI the second (5Fh, network
; redirection).
SERVE_DOS_REDIRECTION	equ	$
	push	di
	push	bp
	mov	al, byte ptr es:[di+PK_BUFFER2]
	call	PACKET_DATA
	push	si
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	push	si
	call	LOAD_PACKET_REGS
	push	es
	pop	ds
	pop	si
	pop	di
	call	DOS_CALL_TRACKED
	pop	bp
	pop	di
	call	STORE_REGS_TO_PACKET
	ret
; SERVE_DOS_SET_PRINTER: a DOS call with DS:SI the buffer (5E02h, set the printer setup string).
SERVE_DOS_SET_PRINTER	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	push	es
	pop	ds
	call	LOAD_PACKET_REGS
	call	DOS_CALL_TRACKED
	call	STORE_REGS_TO_PACKET
	ret
; SERVE_DOS_REGS: a DOS call that needs only AX to DX, which come back.
SERVE_DOS_REGS	equ	$
	call	LOAD_PACKET_REGS
	call	DOS_CALL_TRACKED
	call	STORE_REGS_TO_PACKET
	ret
; SERVE_DOS_GET_CWD: a DOS call with DS:SI the buffer (47h, get the current directory).
SERVE_DOS_GET_CWD	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	call	LOAD_PACKET_REGS
	push	es
	pop	ds
	call	DOS_CALL_TRACKED
	call	STORE_REGS_TO_PACKET
	ret
; SERVE_DOS_RENAME: a DOS call with DS:DX the first buffer and ES:DI the second (56h, rename); only
; AX and the flags come back.
SERVE_DOS_RENAME	equ	$
	push	di
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	mov	dx, es
	mov	ds, dx
	mov	dx, si
	push	si
	mov	al, byte ptr es:[di+PK_BUFFER2]
	call	PACKET_DATA
	mov	ax, word ptr es:[di+PK_AX]
	mov	di, si
	pop	si
	call	DOS_CALL_TRACKED
	pop	di
	push	ax
	mov	ax, es
	lahf
	mov	byte ptr es:[di+PK_REG_FLAGS], ah
	pop	ax
	mov	word ptr es:[di+PK_AX], ax
	ret
; SERVE_DOS_COUNTRY: as SERVE_DOS_BUFFER, for the country information (38h): the address of DOS's
; case map routine is kept from the buffer, for SERVE_DOS_CASE_MAP.
SERVE_DOS_COUNTRY	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	push	es
	pop	ds
	call	LOAD_PACKET_REGS
	xchg	si, dx
	call	DOS_CALL_TRACKED
	xchg	si, dx
	call	STORE_REGS_TO_PACKET
	mov	ax, word ptr [si+CI_CASEMAP_SEG]
	mov	word ptr cs:CASE_MAP_ROUTINE+2, ax
	mov	ax, word ptr [si+CI_CASEMAP_OFF]
	mov	word ptr cs:CASE_MAP_ROUTINE, ax
	ret
CASE_MAP_ROUTINE	dd	0	; the country information's case map routine (+12h), kept by SERVE_DOS_COUNTRY
; SERVE_DOS_CASE_MAP: DOS's case map routine called with the packet's registers (AL the character),
; which come back.
SERVE_DOS_CASE_MAP	equ	$
	call	LOAD_PACKET_REGS
	call	dword ptr cs:CASE_MAP_ROUTINE
	call	STORE_REGS_TO_PACKET
	ret
; SERVE_DOS_FIND_FIRST: a DOS call with DS:DX the first buffer and the disk transfer area in the
; second (4Eh, find the first file).
SERVE_DOS_FIND_FIRST	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	call	LOAD_PACKET_REGS
	mov	dx, si
	push	es
	pop	ds
	mov	al, byte ptr es:[di+PK_BUFFER2]
	call	PACKET_DATA
	call	SAVE_DTA
	call	SET_DTA_SI
	call	DOS_CALL_TRACKED
	call	STORE_REGS_TO_PACKET
	call	RESTORE_DTA
	ret
; SERVE_DOS_FIND_NEXT: a DOS call with the disk transfer area in the second buffer (4Fh, find the
; next file).
SERVE_DOS_FIND_NEXT	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER2]
	call	PACKET_DATA
	call	LOAD_PACKET_REGS
	push	es
	pop	ds
	call	SAVE_DTA
	call	SET_DTA_SI
	call	DOS_CALL_TRACKED
	call	STORE_REGS_TO_PACKET
	call	RESTORE_DTA
	ret
; SERVE_DOS_FCB: a DOS call with DS:DX the buffer, an FCB; the caller's DX comes back.
SERVE_DOS_FCB	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	mov	ax, es
	mov	ds, ax
	call	LOAD_PACKET_REGS
	push	dx
	mov	dx, si
	call	DOS_CALL_TRACKED
	pop	dx
	call	STORE_REGS_TO_PACKET
	ret
; SERVE_DOS_FCB_DTA: as SERVE_DOS_FCB, with the disk transfer area in the second buffer.
SERVE_DOS_FCB_DTA	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER2]
	call	PACKET_DATA
	mov	ax, es
	mov	ds, ax
	call	SAVE_DTA
	call	SET_DTA_SI
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	call	LOAD_PACKET_REGS
	push	dx
	mov	dx, si
	call	DOS_CALL_TRACKED
	pop	dx
	call	STORE_REGS_TO_PACKET
	call	RESTORE_DTA
	ret
; SERVE_DOS_PARSE_NAME: DOS function 29h: the name in the second buffer parsed into the FCB in the
; first; PK_SI is how far it read.
SERVE_DOS_PARSE_NAME	equ	$
	push	di
	mov	al, byte ptr es:[di+PK_BUFFER2]
	call	PACKET_DATA
	push	si
	mov	ax, es
	mov	ds, ax
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	mov	di, si
	pop	si
	push	si
	mov	ah, DOS_PARSE_NAME
	int	21h
	pop	bx
	sub	si, bx
	pop	di
	mov	word ptr es:[di+PK_AX], ax
	mov	word ptr es:[di+PK_SI], si
	ret
; SERVE_DOS_DRIVE_INFO: a DOS call whose answer is a pointer DS:BX (1Bh, 1Ch, drive information):
; the word there, whose low byte is the media byte, goes back in PK_SI.
SERVE_DOS_DRIVE_INFO	equ	$
	call	LOAD_PACKET_REGS
	call	DOS_CALL_TRACKED
	call	STORE_REGS_TO_PACKET
	mov	ax, word ptr [bx]
	mov	word ptr es:[di+PK_SI], ax
	ret
; SERVE_DOS_SEGMENT: a DOS call with ES from PK_CX (49h, 4Ah: a memory block freed or resized).
SERVE_DOS_SEGMENT	equ	$
	push	es
	call	LOAD_PACKET_REGS
	mov	es, cx
	call	DOS_CALL_TRACKED
	pop	es
	call	STORE_REGS_TO_PACKET
	ret
; SET_DTA_SI: DS:SI made the DOS disk transfer address (function 1Ah).
SET_DTA_SI	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	ax
	push	dx
	mov	dx, si
	mov	ah, DOS_SET_DTA
	call	DOS_CALL_TRACKED
	pop	dx
	pop	ax
	ret
; SAVE_DTA: the DOS disk transfer address (function 2Fh) kept in SAVED_DTA_SEG.
SAVE_DTA	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	es
	push	bx
	push	ax
	mov	ax, DOS_GET_DTA*256
	call	DOS_CALL_TRACKED
	mov	word ptr cs:SAVED_DTA_SEG, es
	mov	word ptr cs:SAVED_DTA_OFF, bx
	pop	ax
	pop	bx
	pop	es
	ret
; RESTORE_DTA: the disk transfer address SAVE_DTA kept made current again.
RESTORE_DTA	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	ax
	push	bx
	push	es
	mov	es, word ptr cs:SAVED_DTA_SEG
	mov	bx, word ptr cs:SAVED_DTA_OFF
	mov	ax, DOS_SET_DTA*256
	call	DOS_CALL_TRACKED
	pop	es
	pop	bx
	pop	ax
	ret
; SERVE_DOS_EXT_ERROR: a DOS call that may change every register (59h, extended error): DS, SI and
; BP are kept on the stack; AX to DX come back.
SERVE_DOS_EXT_ERROR	equ	$
SDE_PACKET	equ	0	; the packet (DI, then ES), kept over the DOS call
	push	ds
	push	si
	push	bp
	sub	sp, 4
	mov	bp, sp
	mov	word ptr [bp+SDE_PACKET], di
	mov	word ptr [bp+SDE_PACKET+2], es
	call	LOAD_PACKET_REGS
	call	DOS_CALL_TRACKED
	mov	di, word ptr [bp+SDE_PACKET]
	mov	es, word ptr [bp+SDE_PACKET+2]
	call	STORE_REGS_TO_PACKET
	add	sp, 4
	pop	bp
	pop	si
	pop	ds
	ret
; SERVE_DOS_SET_VECTOR: with the IGNOREINTS option off, PK_AH 0: the vector PK_AL is hooked by the
; driver (VECTOR_HOOK_ONE; its old value is saved first). For the fixed disk parameter tables,
; vectors 41h and 46h, the new table in the buffer is copied first. PK_AH not 0: the vector gets its
; saved value back.
SERVE_DOS_SET_VECTOR	equ	$
	cmp	byte ptr ds:[PARAM_IGNOREINTS], 0
	je	@@26
	ret
@@26:	mov	ax, word ptr es:[di+PK_AX]
	cmp	ah, 0
	je	@@27
	call	VECTOR_RESTORE_ONE
	ret
@@27:	cmp	al, 41h
	jne	@@28
	mov	bx, offset DISK_TABLE_1
	call	COPY_DISK_TABLE
	jmp	@@29
@@28:	cmp	al, 46h
	jne	@@29
	mov	bx, offset DISK_TABLE_2
	call	COPY_DISK_TABLE
@@29:	call	VECTOR_SAVE_ONE
	call	VECTOR_HOOK_ONE
	ret
; COPY_DISK_TABLE: the 16 bytes of the packet's data copied to CS:BX (the copies of the fixed
; disk parameter tables of INT 41h and 46h).
COPY_DISK_TABLE	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	ax
	push	si
	push	di
	push	ds
	push	es
	push	cx
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	push	es
	pop	ds
	push	cs
	pop	es
	mov	di, bx
	mov	cx, 10h
	push	cx
	and	cx, 1
	cld
	rep	movsb
	pop	cx
	shr	cx, 1
	rep	movsw
	pop	cx
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	ax
	ret
; SERVE_DOS_TWO_BUFFERS: a DOS call with DS:SI the first buffer and DS:DI the second. The kernel
; never sends it.
SERVE_DOS_TWO_BUFFERS	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	push	si
	mov	al, byte ptr es:[di+PK_BUFFER2]
	call	PACKET_DATA
	mov	ds, si
	pop	si
	call	LOAD_PACKET_REGS
	push	di
	mov	di, ds
	push	es
	pop	ds
	call	DOS_CALL_TRACKED
	pop	di
	call	STORE_REGS_TO_PACKET
	ret
; SERVE_DOS_EXT_COUNTRY: a DOS call with ES:DI the buffer (65h, extended country information).
SERVE_DOS_EXT_COUNTRY	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	call	LOAD_PACKET_REGS
	xchg	di, si
	call	DOS_CALL_TRACKED
	xchg	di, si
	call	STORE_REGS_TO_PACKET
	ret
; SERVE_DOS_LOCK: a DOS call with AX to DX, SI and DI, all of which come back (5Ch, lock a file
; region).
SERVE_DOS_LOCK	equ	$
SDL_PACKET	equ	-2	; the packet's offset (DI), kept over the DOS call
	push	bp
	mov	bp, sp
	sub	sp, 2
	mov	word ptr [bp+SDL_PACKET], di
	call	@@24
	mov	si, word ptr es:[di+PK_SI]
	mov	di, word ptr es:[di+PK_DI]
	call	DOS_CALL_TRACKED
	push	ax
	mov	ax, di
	mov	di, word ptr [bp+SDL_PACKET]
	mov	word ptr es:[di+PK_SI], si
	mov	word ptr es:[di+PK_DI], ax
	pop	ax
	call	@@25
	mov	sp, bp
	pop	bp
	ret
; SERVE_DOS_REGS_IN: request RQ_DOS_CALL's function 02h (REQUEST_TABLE entry 2Dh, called by
; SERVE_DOS_CALL): a DOS call with the packet's flags and AX to DX (LOAD_PACKET_REGS); nothing comes
; back. Used by the kernel's INT21_PASS_REGISTERS (DOS 02h, 04h, 05h, 0Dh, 2Eh) and SET_DOS_PSP
; (50h).
SERVE_DOS_REGS_IN:	call	LOAD_PACKET_REGS
	call	DOS_CALL_TRACKED
	ret
; SERVE_DOS_INTERRUPT_REGS: INT PK_AX with all registers from the INT_REGS in the buffer, where they
; are put back. The trap flag is cleared first.
SERVE_DOS_INTERRUPT_REGS	equ	$
SDI_REGS	equ	-4	; far pointer to the register block (INT_REGS) in the packet's buffer
SDI_PACKET	equ	-6	; the packet's offset (DI)
	push	bp
	mov	bp, sp
	sub	sp, 6
	mov	ax, word ptr es:[di+PK_AX]
	mov	byte ptr cs:INTERRUPT_REGS_INT+1, al
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	mov	word ptr [bp+SDI_REGS+2], es
	mov	word ptr [bp+SDI_REGS], si
	mov	word ptr [bp+SDI_PACKET], di
	mov	ax, word ptr es:[si+RB_AX]
	mov	bx, word ptr es:[si+RB_BX]
	mov	cx, word ptr es:[si+RB_CX]
	mov	dx, word ptr es:[si+RB_DX]
	and	word ptr es:[si+RB_FLAGS], 0FEFFh
	push	word ptr es:[si+RB_FLAGS]
	popf
	push	word ptr es:[si+RB_SI]
	mov	di, word ptr es:[si+RB_DI]
	mov	ds, word ptr es:[si+RB_DS]
	mov	es, word ptr es:[si+RB_ES]
	pop	si
	push	bp

; INTERRUPT_REGS_INT: SERVE_DOS_INTERRUPT_REGS's INT instruction, whose number (7Fh here)
; SERVE_DOS_INTERRUPT_REGS patches from PK_AX. After it, the registers and flags go back into the
; packet's register block (INT_REGS, SDI_REGS), and DI is the packet again.
INTERRUPT_REGS_INT:	int	7Fh
	pop	bp
	pushf
	push	es
	push	si
	les	si, dword ptr [bp+SDI_REGS]
	mov	word ptr es:[si+RB_AX], ax
	mov	word ptr es:[si+RB_BX], bx
	mov	word ptr es:[si+RB_CX], cx
	mov	word ptr es:[si+RB_DX], dx
	pop	word ptr es:[si+RB_SI]
	mov	word ptr es:[si+RB_DI], di
	mov	word ptr es:[si+RB_DS], ds
	pop	word ptr es:[si+RB_ES]
	pop	word ptr es:[si+RB_FLAGS]
	mov	di, word ptr [bp+SDI_PACKET]
	mov	sp, bp
	pop	bp
	ret
; SERVE_HOOK_VECTORS: Kernel request handler in the driver. Hooks all the driver's
; interrupt vectors when PK_FUNCTION is zero, and restores them otherwise.
SERVE_HOOK_VECTORS:	mov	ax, word ptr es:[di+PK_FUNCTION]
	cmp	ax, 0
	jne	@@1
	call	VECTOR_HOOK_ALL
	jmp	@@2
@@1:	call	VECTOR_RESTORE_ALL
@@2:	ret
; SERVE_TRACE: a trace message from the kernel (its SEND_TRACE): the PK_AX bytes of argument words
; in the packet's data pushed (the last word first), then their count and the message number
; PK_FUNCTION, and TRACE_MESSAGE called.
SERVE_TRACE:	mov	cx, word ptr es:[di+PK_AX]
	mov	dx, cx
	cmp	cx, 0
	je	@@2
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	add	si, cx
	sub	si, 2
	shr	cx, 1
@@1:	push	word ptr es:[si]
	sub	si, 2
	loop	@@1
@@2:	push	dx
	push	word ptr es:[di+PK_FUNCTION]
	db	9Ah
	dd	TRACE_MESSAGE
	add	sp, 4
	add	sp, dx
	ret
MOUSE_BUFFER	db	90h dup (0)	; the data MOUSE_CALL_BUFFER_IN passes to INT 33h at ES:DX
MOUSE_CALLBACK	dw	0	; the kernel's number for its mouse event handler (packet DX of MOUSE_SET_HANDLER)
MOUSE_OLD_HANDLER	dd	0	; the mouse event handler INT 33h function 14h gave back the first time
MOUSE_FUNCTIONS	dw	offset MOUSE_SET_HANDLER	; SERVE_MOUSE's functions 0 to 4
	dw	offset MOUSE_CALL_BUFFER_IN
	dw	offset MOUSE_REMOVE_HANDLER
	dw	offset MOUSE_CALL
	dw	offset MOUSE_CALL_PACKET_BUFFER
; SERVE_MOUSE: the driver's handler for kernel request RQ_MOUSE (from REQUEST_TABLE): the mouse, its
; function in PK_FUNCTION (0 to 4) through MOUSE_FUNCTIONS; others are ignored.
SERVE_MOUSE:	mov	bx, word ptr es:[di+PK_FUNCTION]
	shl	bx, 1
	cmp	bx, 0Ah
	jae	@@1
	call	word ptr cs:[bx+MOUSE_FUNCTIONS]
@@1:	ret
; MOUSE_CALL: SERVE_MOUSE function 3: INT 33h with the packet's flags and AX to DX
; (LOAD_PACKET_REGS) and its SI and DI; nothing comes back.
MOUSE_CALL:	push	di
	call	LOAD_PACKET_REGS
	mov	si, word ptr es:[di+PK_SI]
	mov	di, word ptr es:[di+PK_DI]
	int	33h
	pop	di
	ret
; MOUSE_CALL_BUFFER_IN: SERVE_MOUSE function 1: PK_CX bytes of the packet's data copied to
; MOUSE_BUFFER, then INT 33h with the packet's registers and ES:DX = MOUSE_BUFFER (a cursor
; shape or a saved state given to the mouse driver); AX goes back in the packet.
MOUSE_CALL_BUFFER_IN:	push	ds
	push	es
	push	di
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	mov	cx, word ptr es:[di+PK_CX]
	push	es
	pop	ds
	push	cs
	pop	es
	nosmart
	lea	di, ds:MOUSE_BUFFER
	smart
	push	cx
	and	cx, 1
	cld
	rep	movsb
	pop	cx
	shr	cx, 1
	rep	movsw
	pop	di
	pop	es
	pop	ds
	push	es
	call	LOAD_PACKET_REGS
	push	cs
	pop	es
	nosmart
	lea	dx, ds:MOUSE_BUFFER
	smart
	int	33h
	pop	es
	mov	word ptr es:[di+PK_AX], ax
	ret
; MOUSE_CALL_PACKET_BUFFER: SERVE_MOUSE function 4: INT 33h with the packet's registers and ES:DX
; its data area: the state buffer of functions 16h and 17h, which the kernel's
; MOUSE_SAVE_RESTORE_STATE copies in and out; AX goes back.
MOUSE_CALL_PACKET_BUFFER:	call	LOAD_PACKET_REGS
	push	ax
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	pop	ax
	mov	dx, si
	push	es
	push	di
	int	33h
	pop	di
	pop	es
	mov	word ptr es:[di+PK_AX], ax
	ret
; MOUSE_REMOVE_HANDLER: SERVE_MOUSE function 2: INT 33h function 0Ch with an empty event mask
; and the far return at the end of MOUSE_EVENT_HANDLER as the handler.
MOUSE_REMOVE_HANDLER:	push	es
	mov	ax, 0Ch
	xor	cx, cx
	push	cs
	pop	es
	nosmart
	lea	dx, ds:MOUSE_EVENT_RETF
	smart
	int	33h
	pop	es
	ret
; MOUSE_SET_HANDLER: SERVE_MOUSE function 0: INT 33h with the packet's registers (function 14h,
; inferred: it swaps handlers), the handler ES:DX being MOUSE_EVENT_HANDLER when BX is nonzero
; (the packet's DX kept as MOUSE_CALLBACK) or else MOUSE_OLD_HANDLER; the handler the first call
; gives back is kept as MOUSE_OLD_HANDLER. The registers go back in the packet.
MOUSE_SET_HANDLER:	push	es
	push	di
	call	LOAD_PACKET_REGS
	or	bx, bx
	je	@@1
	mov	word ptr cs:MOUSE_CALLBACK, dx
	push	cs
	pop	es
	nosmart
	lea	dx, ds:MOUSE_EVENT_HANDLER
	smart
	jmp	@@2
@@1:	les	dx, dword ptr cs:MOUSE_OLD_HANDLER
@@2:	int	33h
	cmp	word ptr cs:MOUSE_OLD_HANDLER+2, 0
	jne	@@3
	mov	word ptr cs:MOUSE_OLD_HANDLER, dx
	mov	word ptr cs:MOUSE_OLD_HANDLER+2, es
@@3:	pop	di
	pop	es
	call	STORE_REGS_TO_PACKET
	ret
; MOUSE_EVENT_HANDLER: the far routine the mouse driver calls on an event: a packet (request
; KRQ_CALL_HANDLER, function MOUSE_CALLBACK) with the event's AX, BX, CX, DX, SI and DI sent to the
; kernel.
MOUSE_EVENT_HANDLER:	push	es
	push	di
	push	di
	push	ax
	mov	ax, seg DRV_DATA_START
	mov	es, ax
	mov	es, word ptr es:[COMM_AREA_SEG]
	mov	al, PF_REQUEST+PF_KEEP
	call	SELECT_PACKET
	mov	word ptr es:[di+PK_REQUEST], KRQ_CALL_HANDLER
	mov	ax, word ptr cs:MOUSE_CALLBACK
	mov	word ptr es:[di+PK_FUNCTION], ax
	pop	ax
	mov	word ptr es:[di+PK_AX], ax
	mov	word ptr es:[di+PK_BX], bx
	mov	word ptr es:[di+PK_CX], cx
	mov	word ptr es:[di+PK_DX], dx
	mov	word ptr es:[di+PK_SI], si
	pop	word ptr es:[di+PK_DI]
	call	SEND_PACKET_WAIT
	call	FREE_PACKET
	pop	di
	pop	es
; MOUSE_EVENT_RETF: the far return MOUSE_REMOVE_HANDLER gives the mouse driver as an empty handler.
MOUSE_EVENT_RETF	equ	$
	retf
; SERVE_SECTOR_SIZE: the drive parameter block of drive PK_AX (0 = A:) read (DOS function 32h, DL one
; more). AL goes back in PK_AX and, unless it is FFh, the DPB's bytes per sector (the word at +2)
; in PK_BX (the kernel's QUERY_DRIVE_SECTOR_SIZE).
SERVE_SECTOR_SIZE:	mov	ah, DOS_GET_DPB
	mov	dx, word ptr es:[di+PK_AX]
	inc	dl
	call	DOS_CALL_TRACKED
	mov	word ptr es:[di+PK_AX], ax
	cmp	al, -1
	je	@@1
	mov	ax, word ptr [bx+DPB_SECTOR_SIZE]
	mov	word ptr es:[di+PK_BX], ax
@@1:	ret

; DOS_CALL_TRACKED: an INT 21h call with its stack saved; 48h and 49h go through the far pointers
; at DOS_ALLOC_ENTRY and +12 (SVC_SET_DOS_ENTRIES). The code at INT23_HOOK is the driver's INT 23h
; handler (HOOK_CTRL_C). Outside a tracked call it ignores Ctrl-C (iret). During one it sets
; COMM_DOS_CALL_PENDING. If the packet being served (SERVED_PACKET_SEG) is critical (flag 8), it
; sets flag 10h and abandons the DOS call: the saved SS:SP is restored and DOS_CALL_TRACKED
; returns. Otherwise it irets.
DOS_CALL_TRACKED:	mov	byte ptr cs:DOS_CALL_ACTIVE, 1
	mov	word ptr cs:DOS_CALL_SS, ss
	mov	word ptr cs:DOS_CALL_SP, sp
	cmp	ah, 48h
	je	@@2
	cmp	ah, 49h
	je	@@3
	clc
	int	21h
@@1:	mov	ss, word ptr cs:DOS_CALL_SS
	mov	sp, word ptr cs:DOS_CALL_SP
	mov	byte ptr cs:DOS_CALL_ACTIVE, 0
	ret
@@2:	call	dword ptr cs:DOS_ALLOC_ENTRY
	jmp	@@1
@@3:	call	dword ptr cs:DOS_FREE_ENTRY
	jmp	@@1
INT23_HOOK	equ	$	; the INT 23h handler installed during a tracked DOS call
	cmp	byte ptr cs:DOS_CALL_ACTIVE, 0	; (*1)
	je	@@5
	push	es
	push	di
	mov	es, word ptr cs:SERVED_PACKET_SEG
	mov	di, word ptr cs:SERVED_PACKET_OFF
	mov	byte ptr es:[COMM_DOS_CALL_PENDING], 1
	test	byte ptr es:[di+PK_FLAGS], PF_CRITICAL	; (*2)
	je	@@4
	or	byte ptr es:[di+PK_FLAGS], PF_ABANDONED
	pop	di
	pop	es
	jmp	@@1
	db	0EBh, 3, 90h	; jmp 428Eh with a nop (not reached; no label there)
@@4:	pop	di
	pop	es
	jmp	@@6
@@5:	nop
@@6:	iret
; SERVE_DOS_EXEC: DOS function 4B00h: the buffer holds the PK_AX bytes of the environment, the
; program's name and its command tail, one after the other. They are copied to a block taken from
; DOS, the program is run, and its exit code (4Dh) or DOS's error comes back in PK_AX, with carry in
; PK_REG_FLAGS.
SERVE_DOS_EXEC	equ	$
; the DOS EXEC parameter block built here: environment segment (the block allocated here)
SDX_ENVIRONMENT	equ	2
SDX_TAIL	equ	4	; command tail far pointer (offset, segment)
SDX_FCB1	equ	8	; first FCB far pointer (PSP:5Ch)
SDX_FCB2	equ	0Ch	; second FCB far pointer (PSP:6Ch)
	sub	sp, 10h
	push	bp
	mov	bp, sp
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA
	mov	bx, word ptr es:[di+PK_AX]
	mov	cl, 4
	shr	bx, cl
	inc	bx
	mov	ah, DOS_ALLOC
	call	DOS_CALL_TRACKED
	jae	@@7
	mov	word ptr es:[di+PK_AX], 8
	or	word ptr es:[di+PK_REG_FLAGS], 1
	jmp	@@13
@@7:	push	bp
	push	di
	push	es
	mov	cx, word ptr es:[di+PK_AX]
	push	es
	mov	es, ax
	pop	ds
	mov	di, 0
	cld
	rep movsb
	xor	si, si
	mov	ah, 1
@@8:	mov	al, byte ptr es:[si]
	inc	si
	or	ah, al
	je	@@9
	mov	ah, al
	jmp	@@8
@@9:	mov	dx, si
@@10:	mov	al, byte ptr es:[si]
	inc	si
	cmp	al, 0
	jne	@@10
	inc	si
	mov	word ptr [bp+SDX_TAIL], si
	mov	bx, bp
	add	bx, SDX_ENVIRONMENT
	mov	word ptr [bp+SDX_ENVIRONMENT], es
	mov	word ptr [bp+SDX_TAIL+2], es
	mov	word ptr [bp+SDX_FCB1+2], es
	mov	word ptr [bp+SDX_FCB2+2], es
	push	es
	pop	ds
	push	ss
	pop	es
	push	bx
	mov	ah, DOS_GET_PSP
	call	DOS_CALL_TRACKED
	mov	word ptr [bp+SDX_FCB1], 5Ch
	mov	word ptr [bp+SDX_FCB1+2], bx
	mov	word ptr [bp+SDX_FCB2], 6Ch
	mov	word ptr [bp+SDX_FCB2+2], bx
	pop	bx
	mov	ax, DOS_EXEC*256
	call	DOS_CALL_TRACKED
	pop	es
	pop	di
	jb	@@11
	mov	ah, DOS_EXIT_CODE
	call	DOS_CALL_TRACKED
	and	word ptr es:[di+PK_REG_FLAGS], -2
	jmp	@@12
@@11:	or	word ptr es:[di+PK_REG_FLAGS], 1
@@12:	mov	word ptr es:[di+PK_AX], ax
	pop	bp
	push	es
	mov	es, word ptr [bp+SDX_ENVIRONMENT]
	mov	ah, DOS_FREE
	call	DOS_CALL_TRACKED
	pop	es
@@13:	pop	bp
	add	sp, 10h
	ret
; CLEAR_TARGET_AND_CALLBACK: TARGET_SET and CLIENT_CALLBACK_ON cleared (SVC_SET_DOS_ENTRIES).
CLEAR_TARGET_AND_CALLBACK:	push	ds
	push	ax
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	byte ptr ds:[TARGET_SET], 0
	mov	byte ptr ds:[CLIENT_CALLBACK_ON], 0
	pop	ax
	pop	ds
	ret
	db	3 dup (0)
; the shared buffers' offsets in the communication area (PACKET_DATA)
BUFFER_ADDRESSES	dw	2 dup (0)
PACKET_ADDRESSES	dw	0Fh dup (0)	; the packets' offsets in it

; SEND_PACKET_WAIT: a packet sent (its flags noted) and its answer waited for.
SEND_PACKET_WAIT:	pushf
	pop	word ptr es:[di+PK_REG_FLAGS]
	call	@@1
	ret
@@1:	call	QUEUE_PACKET
	xor	al, al
	call	WAIT_FOR_KERNEL
	ret

; QUEUE_PACKET, UNQUEUE_PACKET: a packet's number put in COMM_ANSWER_QUEUE (16 entries at 256h), the
; queue the kernel reads (its TAKE_ANSWER; answers and the driver's own requests alike), then the
; kernel run (CALL_PROTECTED; interrupts off) until it comes back; if the kernel is stopping
; (COMM_STOPPING 2), TM_EXCEPTION_FATAL and TM_CANNOT_CONTINUE are traced and the program ends. Or
; the next request taken from the request queue (268h).
QUEUE_PACKET:	push	ax
	push	bx
	cli
	xor	bx, bx
	mov	bl, byte ptr es:[COMM_ANSWER_TAIL]
	mov	al, byte ptr es:[di+PK_NUMBER]
	mov	byte ptr es:[bx+COMM_ANSWER_QUEUE], al
	inc	bl
	cmp	bx, 10h
	jb	@@1
	xor	bx, bx
@@1:	mov	byte ptr es:[COMM_ANSWER_TAIL], bl
	call	CALL_PROTECTED
	cmp	byte ptr es:[COMM_STOPPING], 2
	jne	@@2
	TRACE	TM_EXCEPTION_FATAL
	TRACE	TM_CANNOT_CONTINUE
	mov	al, 1
	mov	ah, DOS_EXIT
	int	21h
@@2:	pop	bx
	pop	ax
	ret
; UNQUEUE_PACKET: the taking half: DI = the next request's packet (PACKET_ADDRESSES) with carry
; clear, carry when the queue is empty (AX is kept), with interrupts off.
UNQUEUE_PACKET:	push	ax
	push	bx
	mov	al, 0FFh
	pushf
	cli
	xor	bx, bx
	mov	bl, byte ptr es:[COMM_REQUEST_HEAD]
	cmp	bl, byte ptr es:[COMM_REQUEST_TAIL]
	je	@@3
	xchg	byte ptr es:[bx+COMM_REQUEST_QUEUE], al
	inc	bl
	cmp	bl, 10h
	jae	@@4
@@1:	mov	byte ptr es:[COMM_REQUEST_HEAD], bl
	popf
	xor	bh, bh
	mov	bl, al
	shl	bx, 1
	mov	di, word ptr cs:[bx+PACKET_ADDRESSES]
	clc
@@2:	pop	bx
	pop	ax
	ret
@@3:	popf
	stc
	jmp	@@2
@@4:	xor	bl, bl
	jmp	@@1

; SELECT_PACKET: ES:DI = a free packet, marked busy (COMM_PACKET_BUSY), with AL as its PK_FLAGS (1
; an answer is wanted; 5 also kept after the answer, for the caller to free). The search starts at
; COMM_BASE_PACKET_SLOT (0 or 1, advanced for an odd AL, reset to 0 for an even one) and goes
; upwards, meant to wrap after packet 4; a bug: the wrap test cmp bl, cl (*1) compares with the
; falling time-out count in CX, so the search runs on past the busy table and can take a byte and a
; PACKET_ADDRESSES entry beyond it. Traces TM_NO_FREE_PACKET and TM_CANNOT_CONTINUE and ends the
; program after 65535 tries.
SELECT_PACKET:	push	bx
	push	cx
	mov	cl, 4
	mov	bl, byte ptr es:[COMM_BASE_PACKET_SLOT]
	test	al, 1
	jne	@@1
	mov	byte ptr es:[COMM_BASE_PACKET_SLOT], 0
	jmp	@@3
@@1:	mov	bh, bl
	inc	bh
	cmp	bh, 1
	nop
	jbe	@@2
	mov	bh, 0
@@2:	mov	byte ptr es:[COMM_BASE_PACKET_SLOT], bh
@@3:	xor	bh, bh
	push	cx
	xor	cx, cx
@@4:	dec	cx
	cmp	cx, 0
	jne	@@5
	pop	cx
	TRACE	TM_NO_FREE_PACKET
	TRACE	TM_CANNOT_CONTINUE
	mov	al, 1
	mov	ah, DOS_EXIT
	int	21h
@@5:	cmp	byte ptr es:[bx+COMM_PACKET_BUSY], 0
	je	@@6
	inc	bl
	cmp	bl, cl	; (*1)
	jbe	@@4
	mov	bl, 0
	jmp	@@4
@@6:	pop	cx
	mov	byte ptr es:[bx+COMM_PACKET_BUSY], 1
	shl	bx, 1
	mov	di, word ptr cs:[bx+PACKET_ADDRESSES]
	mov	byte ptr es:[di+PK_FLAGS], al
	pop	cx
	pop	bx
	ret

; FREE_PACKET: a packet given back.
FREE_PACKET:	push	bx
	xor	bx, bx
	mov	bl, byte ptr es:[di]
	call	@@1
	mov	byte ptr es:[bx+COMM_PACKET_BUSY], 0
	pop	bx
	ret
@@1:	push	bx
	mov	bx, 0FFh
	xchg	byte ptr es:[di+PK_BUFFER], bl
	test	bl, 80h
	jne	@@2
	mov	byte ptr es:[bx+COMM_BUFFER_BUSY], 0
@@2:	mov	bx, 0FFh
	xchg	byte ptr es:[di+PK_BUFFER2], bl
	test	bl, 80h
	jne	@@3
	mov	byte ptr es:[bx+COMM_BUFFER_BUSY], 0
@@3:	pop	bx
	ret

; PACKET_DATA: SI = a packet's data area (its own, or a shared buffer from BUFFER_ADDRESSES).
PACKET_DATA:	push	bx
	test	al, 80h
	je	@@1
	lea	si, [di+PK_DATA]
	jmp	@@2
@@1:	xor	bx, bx
	mov	bl, al
	shl	bx, 1
	mov	si, word ptr cs:[bx+BUFFER_ADDRESSES]
@@2:	pop	bx
	ret

; PACKET_BUFFER: a data area for CX bytes attached as PK_BUFFER; SI = its address, AL its number. It
; is the packet's own area (80h) when CX is up to C0h and neither buffer field already uses it;
; otherwise a free 1000h-byte shared buffer (1, then 0). More than 1000h bytes, or no free buffer,
; is fatal (traces TM_BUFFER_TOO_LARGE or TM_NO_FREE_PACKET, then TM_CANNOT_CONTINUE). DX is
; destroyed. The code from (*1), unlabeled and not called, attaches as PK_BUFFER2.
PACKET_BUFFER:	push	ax
	call	@@1
	mov	byte ptr es:[di+PK_BUFFER], al
	pop	ax
	ret
	push	ax	; (*1)
	call	@@1
	mov	byte ptr es:[di+PK_BUFFER2], al
	pop	ax
	ret
@@1:	push	bx
	mov	bl, byte ptr es:[di+PK_BUFFER]
	test	bl, 80h
	je	@@2
	cmp	bl, 0FFh
	jne	@@4
@@2:	mov	bl, byte ptr es:[di+PK_BUFFER2]
	test	bl, 80h
	je	@@3
	cmp	bl, 0FFh
	jne	@@4
@@3:	mov	dx, 0C0h
	cmp	cx, dx
	ja	@@4
	xor	si, si
	lea	si, [di+PK_DATA]
	mov	al, 80h
	jmp	short @@6
@@4:	mov	dx, 1000h
	cmp	cx, dx
	jbe	@@5
	push	cx
	TRACE	TM_BUFFER_TOO_LARGE, 2
	call	VECTOR_RESTORE_ALL
	TRACE	TM_CANNOT_CONTINUE
	mov	al, 1
	mov	ah, DOS_EXIT
	int	21h
@@5:	call	@@7
@@6:	pop	bx
	ret
@@7:	push	bx
	push	di
	mov	bx, 1
@@8:	mov	al, 1
	xchg	byte ptr es:[bx+COMM_BUFFER_BUSY], al
	cmp	al, 1
	jne	@@9
	sub	bx, 1
	jge	@@8
	TRACE	TM_NO_FREE_PACKET
	call	VECTOR_RESTORE_ALL
	TRACE	TM_CANNOT_CONTINUE
	mov	al, 1
	mov	ah, DOS_EXIT
	int	21h
@@9:	mov	al, bl
	shl	bx, 1
	xor	si, si
	mov	si, word ptr cs:[bx+BUFFER_ADDRESSES]
	pop	di
	pop	bx
	ret

; PACKET_TABLE_INIT: PACKET_ADDRESSES and BUFFER_ADDRESSES filled: 15 packets of D8h bytes from
; 278h in the communication area, then the two shared buffers of 1000h bytes at 0F20h and 1F20h.
PACKET_TABLE_INIT:	push	di
	push	ax
	push	bx
	push	cx
	mov	cx, 0Fh
	xor	bx, bx
	mov	di, 278h
@@1:	mov	word ptr cs:[bx+PACKET_ADDRESSES], di
	add	di, 0D8h
	add	bx, 2
	loop	@@1
	mov	cx, 2
	xor	bx, bx
	mov	di, 0F20h
@@2:	mov	word ptr cs:[bx+BUFFER_ADDRESSES], di
	add	di, 1000h
	add	bx, 2
	loop	@@2
	pop	cx
	pop	bx
	pop	ax
	pop	di
	ret

; UNEXPECTED_PACKET_HOOK: an empty routine, called by WAIT_FOR_KERNEL after it traces a packet that
; is neither a request nor an answer (TM_UNEXPECTED_PACKET). Padding follows, up to PRINT_DECIMAL.
UNEXPECTED_PACKET_HOOK:	ret
	db	0Ah dup (0)

; PRINT_DECIMAL, PRINT_HEX_WORD, PRINT_CHAR, PRINT_STRING: console output through DOS (used by
; TRACE_MESSAGE and the start-up and A20 messages): CX in decimal or in hex (with a space after),
; the character AL (function 2), the $-ended string at DRV_STRINGS:DX (function 9).
PRINT_DECIMAL:	push	ax
	push	bx
	push	cx
	push	dx
	push	ds
	mov	ax, cx
	mov	cx, 0FFFFh
	push	cx
	mov	cx, 0Ah
@@1:	cmp	ax, cx
	jae	@@2
	add	ax, 30h
	push	ax
	jmp	@@3
@@2:	xor	dx, dx
	div	cx
	add	dx, 30h
	push	dx
	jmp	@@1
@@3:	pop	ax
	cmp	ax, 0FFFFh
	jne	@@4
	jmp	@@5
@@4:	call	PRINT_CHAR
	jmp	@@3
@@5:	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
; PRINT_HEX_WORD: CX printed as four hex digits and a space (PRINT_CHAR).
PRINT_HEX_WORD:	push	ax
	push	bx
	push	cx
	push	dx
	push	ds
	mov	al, ch
	shr	al, 1
	shr	al, 1
	shr	al, 1
	shr	al, 1
	call	@@1
	mov	al, ch
	call	@@1
	mov	al, cl
	shr	al, 1
	shr	al, 1
	shr	al, 1
	shr	al, 1
	call	@@1
	mov	al, cl
	call	@@1
	mov	al, 20h
	call	PRINT_CHAR
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@1:	push	cx
	push	ax
	and	al, 0Fh
	cmp	al, 9
	jg	@@2
	add	al, 30h
	jmp	@@3
@@2:	sub	al, 0Ah
	add	al, 41h
@@3:	call	PRINT_CHAR
	pop	ax
	pop	cx
	ret
; PRINT_CHAR: the character AL printed (DOS function 2).
PRINT_CHAR:	push	ax
	push	bx
	push	cx
	push	dx
	push	ds
	mov	dl, al
	mov	ah, DOS_PUTCHAR
	int	21h
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
; PRINT_STRING: the $-ended string at DRV_STRINGS:DX printed (DOS function 9). After it, from
; (*1), unlabeled and not called: the trace file opened. Unless TRACE_FILE_HANDLE is already set,
; the file at DRV_STRINGS:DX is created (function 3Ch, CX as the caller left it); on failure the
; error number is printed, and then stored as the handle.
PRINT_STRING:	push	ds
	push	ax
	mov	ax, seg DRV_STRINGS_START
	mov	ds, ax
	mov	ah, DOS_PRINT
	int	21h
	pop	ax
	pop	ds
	ret
	push	ax	; (*1)
	push	bx
	push	ds
	push	dx
	mov	dx, offset MSG_TRACE_OPENING
	call	PRINT_STRING
	pop	dx
	mov	ax, seg DRV_STRINGS_START
	mov	ds, ax
	mov	ax, word ptr ds:[TRACE_FILE_HANDLE]
	cmp	ax, 0FFFFh
	je	@@1
	push	dx
	mov	dx, offset MSG_TRACE_ALREADY_OPEN
	call	PRINT_STRING
	pop	dx
	jmp	@@3
@@1:	mov	ax, DOS_CREATE*256
	int	21h
	jae	@@2
	push	cx
	push	dx
	mov	dx, offset MSG_TRACE_CREATE_ERROR
	call	PRINT_STRING
	pop	dx
	mov	cx, ax
	call	PRINT_HEX_WORD
	push	dx
	mov	dx, offset MSG_TRACE_NEWLINE
	call	PRINT_STRING
	pop	dx
	pop	cx
	xor	bx, bx
@@2:	mov	word ptr ds:[TRACE_FILE_HANDLE], ax
	push	dx
	mov	dx, offset MSG_TRACE_OK
	call	PRINT_STRING
	pop	dx
@@3:	pop	ds
	pop	bx
	pop	ax
	ret
; TRACE_HEX_WORD: CX written to the trace file as four hex digits and a space (TRACE_FILE_CHAR);
; all registers kept. Not called.
TRACE_HEX_WORD:	push	ax
	push	bx
	push	cx
	push	dx
	push	ds
	mov	al, ch
	shr	al, 1
	shr	al, 1
	shr	al, 1
	shr	al, 1
	call	TRACE_HEX_DIGIT
	mov	al, ch
	call	TRACE_HEX_DIGIT
	mov	al, cl
	shr	al, 1
	shr	al, 1
	shr	al, 1
	shr	al, 1
	call	TRACE_HEX_DIGIT
	mov	al, cl
	call	TRACE_HEX_DIGIT
	mov	al, 20h
	call	TRACE_FILE_CHAR
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
; TRACE_HEX_DIGIT: the low nibble of AL written to the trace file as a hex digit
; (TRACE_FILE_CHAR), for TRACE_HEX_WORD.
TRACE_HEX_DIGIT:	push	cx
	push	ax
	and	al, 0Fh
	cmp	al, 9
	jg	@@1
	add	al, 30h
	jmp	@@2
@@1:	sub	al, 0Ah
	add	al, 41h
@@2:	call	TRACE_FILE_CHAR
	pop	ax
	pop	cx
	ret
; TRACE_WRITE: CX bytes at DRV_STRINGS:DX written to the trace file (TRACE_FILE_HANDLE).
TRACE_WRITE:	push	ds
	push	ax
	push	bx
	push	cx
	mov	ax, seg DRV_STRINGS_START
	mov	ds, ax
	mov	bx, word ptr ds:[TRACE_FILE_HANDLE]
	mov	ah, DOS_WRITE
	int	21h
	pop	cx
	pop	bx
	pop	ax
	pop	ds
	ret
; TRACE_FILE_CHAR: the character AL written to the trace file (through TRACE_CHAR_BUFFER).
TRACE_FILE_CHAR:	push	ax
	push	cx
	push	dx
	push	ds
	mov	dx, seg DRV_STRINGS_START
	mov	ds, dx
	mov	byte ptr ds:[TRACE_CHAR_BUFFER], al
	mov	dx, offset TRACE_CHAR_BUFFER
	mov	cx, 1
	call	TRACE_WRITE
	pop	ds
	pop	dx
	pop	cx
	pop	ax
	ret
; TRACE_FLUSH: the trace file's handle duplicated and the duplicate closed, which makes DOS write
; the file out.
TRACE_FLUSH:	push	ax
	push	bx
	push	ds
	mov	ax, seg DRV_STRINGS_START
	mov	ds, ax
	mov	bx, word ptr ds:[TRACE_FILE_HANDLE]
	mov	ah, DOS_DUP
	int	21h
	mov	bx, ax
	mov	ah, DOS_CLOSE
	int	21h
	pop	ds
	pop	bx
	pop	ax
	ret
; the module's stamp, the same as at the kernel's end ('$*$*$*', 4, '4', 0, 2, 'PROT KERNEL')
	db	0, 0, 0, 0, 0, 0, 0, 0, '$*$*$*', 4, 34h, 0, 2, 'PROT KERNEL', 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; SHL_32: AX:BX = BX shifted left by AL (AX's input is lost; CX kept). SHL_32_B, SHR_32_B: AX:BX
; shifted left or right by CL. SHR_32: BX shifted right by CL with AX's low bits shifted in, AX
; cleared. The last three destroy CX (CH the count, CL 16 less it).
SHL_32:	push	cx
	mov	cl, al
	mov	ch, al
	mov	ax, bx
	shl	bx, cl
	mov	cl, 10h
	sub	cl, ch
	shr	ax, cl
	pop	cx
	ret
; SHL_32_B: AX:BX shifted left by CL (both words).
SHL_32_B:	push	dx
	mov	ch, cl
	shl	ax, cl
	mov	dx, bx
	shl	bx, cl
	mov	cl, 10h
	sub	cl, ch
	shr	dx, cl
	or	ax, dx
	pop	dx
	ret
; SHR_32: BX shifted right by CL with AX's low bits shifted in; AX cleared.
SHR_32:	mov	ch, cl
	shr	bx, cl
	mov	cl, 10h
	sub	cl, ch
	shl	ax, cl
	or	bx, ax
	xor	ax, ax
	ret
; SHR_32_B: AX:BX shifted right by CL (both words).
SHR_32_B:	push	dx
	mov	ch, cl
	shr	bx, cl
	mov	dx, ax
	shr	ax, cl
	mov	cl, 10h
	sub	cl, ch
	shl	dx, cl
	or	bx, dx
	pop	dx
	ret

; LINEAR_TO_SEGMENTED: the linear address AX:BX (below 1 MB) as segment AX and offset BX (0 to
; 0Fh). Two stray rets follow, then, unlabeled and not called ((*1) to (*2)): CX written in hex
; to the trace screen (the parameter block's PARAM_TRACE_SCREEN_SEG, at COMM_TRACE_POS, wrapping at
; PARAM_TRACE_SCREEN_END), a character at a time, with a block cursor after the last one.
LINEAR_TO_SEGMENTED:	push	cx
	mov	cl, 4
	ror	ax, cl
	and	ax, 0F000h
	push	bx
	shr	bx, cl
	or	ax, bx
	pop	bx
	and	bx, 0Fh
	pop	cx
	ret
	ret	; (*1)
	ret
@@1:	push	ax
	push	cx
	xor	ah, ah
	mov	al, ch
	shr	al, 1
	shr	al, 1
	shr	al, 1
	shr	al, 1
	call	@@2
	call	@@5
	mov	al, ch
	call	@@2
	call	@@5
	mov	al, cl
	shr	al, 1
	shr	al, 1
	shr	al, 1
	shr	al, 1
	call	@@2
	call	@@5
	mov	al, cl
	call	@@2
	call	@@5
	mov	al, 20h
	call	@@5
	pop	cx
	pop	ax
	ret
@@2:	and	al, 0Fh
	cmp	al, 9
	jg	@@3
	add	al, 30h
	jmp	@@4
@@3:	add	al, 37h
@@4:	ret
@@5:	pushf
	push	ds
	push	es
	push	di
	push	bx
	mov	bx, seg DRV_DATA_START
	mov	es, bx
	mov	ds, word ptr es:[PARAM_TRACE_SCREEN_SEG]
	mov	bx, word ptr es:[PARAM_TRACE_SCREEN_END]
	mov	es, word ptr es:[COMM_AREA_SEG]
	mov	di, word ptr es:[COMM_TRACE_POS]
	push	ax
	mov	ah, 7
	mov	word ptr [di], ax
	add	di, 2
	cmp	di, bx
	jbe	@@6
	xor	di, di
@@6:	mov	word ptr es:[COMM_TRACE_POS], di
	pop	ax
	cmp	ah, 1
	jne	@@7
	call	@@1
	mov	di, word ptr es:[COMM_TRACE_POS]
@@7:	mov	word ptr [di], 7DBh
	pop	bx
	pop	di
	pop	es
	pop	ds
	popf
	ret	; (*2)
	db	0, 0
DRV_CODE	ends

DRV_START	segment byte public 'CODE'
	assume	cs:DRV_START

; STARTUP_CHECKS: the driver's start-up (FIRST_CALL calls it with AL 2; M1's start with AL 1 when a
; kernel is resident, else 0; AL is kept in CFG_MODE). With AL 0 only the command line is read.
; Otherwise, in order: the machine looked up in MACHINE_DB by its BIOS ROM checksum (or filled in
; from tests), the video adapter and trace screen found, the conflicting disk cache Vcache looked
; for (INT 40h's segment; 'Incompatible program loaded - Vcache'), \CONFIG.286 read, the command
; line read (not for AL 2), both with CONFIG_KEYWORDS into the parameter block, then the CPU (386,
; VCPI, not already in protected mode), XMS and the shadow ROM checked and the settings limited.
; AX is 0 on success, 0Ah on a failed check, or the command line's 1, 2 or FFFFh. ZF is set from
; AX.
STARTUP_CHECKS:	push	es
	push	ds
	push	si
	push	ax
	call	far ptr SVC_DATA_AREA
	mov	word ptr cs:CFG_DATA_PTR+2, dx
	mov	word ptr cs:CFG_DATA_PTR, ax
	pop	ax
	mov	byte ptr cs:CFG_MODE, al
	cmp	al, 0
	jne	@@1
	jmp	@@8
@@1:	les	si, dword ptr cs:CFG_DATA_PTR
	call	@@25
	jae	@@2
	mov	ax, 0Ah
	jmp	@@12
@@2:	lds	si, dword ptr cs:CFG_DATA_PTR
	test	word ptr [si+PB_SYSTEM_FLAGS], 64h
	jne	@@3
	call	@@66
@@3:	call	@@233
	jb	@@5
	jmp	@@4
MSG_VCACHE_CONFLICT	equ	$
	db	'Incompatible program loaded - Vcache', 0Dh, 0Ah, 24h
@@4:	push	ds
	push	dx
	push	ax
	mov	dx, offset MSG_VCACHE_CONFLICT
	push	cs
	pop	ds
	mov	ah, DOS_PRINT
	int	21h
	pop	ax
	pop	dx
	pop	ds
	mov	ax, 0Ah
	jmp	@@12
@@5:	call	@@81
	jae	@@6
	mov	ax, 0Ah
	jmp	@@12
@@6:	cmp	byte ptr cs:CFG_MODE, 2
	jne	@@7
	jmp	@@10
@@7:	mov	ax, 1
@@8:	call	@@100
	cmp	ax, 0
	je	@@9
	jmp	short @@12
	jmp	@@10
@@9:	cmp	byte ptr cs:CFG_MODE, 0
	jne	@@10
	jmp	short @@12
@@10:	call	@@13
	jae	@@11
	mov	ax, 0Ah
	jmp	@@12
@@11:	xor	ax, ax
	call	@@116
@@12:	push	ax
	lds	si, dword ptr cs:CFG_DATA_PTR
	mov	al, byte ptr [si+PB_QUIET]
	mov	byte ptr cs:CFG_QUIET, al
	pop	ax
	or	ax, ax
	pop	si
	pop	ds
	pop	es
	ret
@@13:	push	ax
	push	es
	push	si
	les	si, dword ptr cs:CFG_DATA_PTR
	call	@@18
	jb	@@16
	push	es
	mov	ax, seg COMM_SEG_START
	mov	es, ax
	mov	ax, word ptr es:[VCPI_ENTRY_SELECTOR]
	pop	es
	cmp	ax, 0
	jne	@@14
	call	@@61
	jb	@@16
	call	@@59
	call	@@17
	test	word ptr es:[si+PB_SYSTEM_FLAGS], 64h
	jne	@@14
	call	@@64
@@14:	clc
@@15:	pop	si
	pop	es
	pop	ax
	ret
@@16:	stc
	jmp	@@15
@@17:	ret
@@18:	push	ds
	push	cs
	pop	ds
	push	sp
	pop	ax
	cmp	ax, sp
	je	@@19
	jmp	@@23
@@19:	call	@@272
	cmp	ah, 0
	jne	@@20
	mov	byte ptr es:[si+PB_CPU_386], 1
	push	es
	mov	ax, seg COMM_SEG_START
	mov	es, ax
	mov	word ptr es:[VCPI_ENTRY_SELECTOR], 128h
	pop	es
	jmp	@@22
@@20:	push	es
	mov	ax, seg COMM_SEG_START
	mov	es, ax
	mov	word ptr es:[VCPI_ENTRY_SELECTOR], 0
	pop	es
	sidt	fword ptr cs:CFG_IDTR
	mov	al, byte ptr cs:CFG_IDTR+5
	cbw
	cmp	ax, 0
	jne	@@21
	mov	byte ptr es:[si+PB_CPU_386], 1
	jmp	@@22
@@21:	mov	byte ptr es:[si+PB_CPU_386], 0
@@22:	clc
	jmp	short @@24
@@23:	stc
@@24:	pop	ds
	ret
@@25:	push	bx
	push	dx
	push	si
	push	di
	call	@@57
	lea	si, [si+PB_MACHINE]
	cmp	dx, word ptr es:[si+MR_KEY]
	je	@@26
	jmp	@@28
@@26:	cmp	bx, word ptr es:[si+MR_KEY+2]
	je	@@27
	jmp	@@28
@@27:	clc
	jmp	short @@30
@@28:	mov	di, si
	call	far ptr FIND_MACHINE
	cmc
	jae	@@30
	call	@@272
	cmp	ah, 0
	jne	@@29
	mov	byte ptr es:[si+MR_A20_ON], 7
	mov	byte ptr es:[si+MR_A20_OFF], 7
	mov	byte ptr es:[si+MR_WAY_BACK], 4
	mov	word ptr es:[si+MR_IRQ_MASKS], 0
	mov	word ptr es:[si+MR_FLAGS], 0
	clc
	jmp	@@30
@@29:	call	@@31
	cmc
	jae	@@30
	TRACE	TM_UNKNOWN_MACHINE
	stc
@@30:	pop	di
	pop	si
	pop	dx
	pop	bx
	ret
@@31:	push	dx
	push	bx
	call	@@48
	jae	@@34
	mov	byte ptr es:[si+MR_A20_ON], 3
	mov	byte ptr es:[si+MR_A20_OFF], 3
	call	@@41
	jae	@@32
	mov	byte ptr es:[si+MR_WAY_BACK], 4
	jmp	@@33
@@32:	mov	byte ptr es:[si+MR_WAY_BACK], 2
@@33:	jmp	@@37
@@34:	call	@@53
	jae	@@35
	mov	byte ptr es:[si+MR_A20_ON], 2
	mov	byte ptr es:[si+MR_A20_OFF], 2
	mov	byte ptr es:[si+MR_WAY_BACK], 3
	or	word ptr es:[si+MR_FLAGS], 8
	jmp	@@39
@@35:	call	@@49
	jae	@@36
	mov	byte ptr es:[si+MR_A20_ON], 1
	mov	byte ptr es:[si+MR_A20_OFF], 1
	mov	byte ptr es:[si+MR_WAY_BACK], 3
	jmp	@@39
@@36:	call	@@41
	jae	@@38
	mov	byte ptr es:[si+MR_A20_ON], 2
	mov	byte ptr es:[si+MR_A20_OFF], 2
	mov	byte ptr es:[si+MR_WAY_BACK], 4
	mov	word ptr es:[si+MR_IRQ_MASKS], 0
	mov	word ptr es:[si+MR_FLAGS], 0
@@37:	pop	bx
	pop	dx
	mov	word ptr es:[si+MR_KEY], dx
	mov	word ptr es:[si+MR_KEY+2], bx
	stc
	ret
@@38:	pop	dx
	pop	bx
	clc
	ret
@@39:	call	@@41
	jae	@@40
	mov	byte ptr es:[si+MR_WAY_BACK], 4
@@40:	stc
	jmp	@@37
@@41:	push	ax
	sidt	fword ptr cs:CFG_IDTR
	mov	al, byte ptr cs:CFG_IDTR+5
	cbw
	cmp	ax, 0
	jne	@@42
	jmp	short @@43
	jmp	@@43
@@42:	jmp	short @@44
@@43:	stc
	jmp	short @@45
@@44:	clc
@@45:	pop	ax
	ret
	push	sp
	pop	ax
	cmp	ax, sp
	je	@@46
	stc
	jmp	@@47
@@46:	clc
@@47:	ret
@@48:	push	ax
	mov	ax, 0C300h
	stc
	int	15h
	cmc
	pop	ax
	ret
@@49:	push	es
	push	ax
	mov	ax, 0F000h
	mov	es, ax
	mov	ax, word ptr es:[BIOS_ROM_HP_ID]
	cmp	ax, 5048h
	je	@@50
	clc
	jmp	@@52
@@50:	mov	al, byte ptr es:[BIOS_ROM_HP_MODEL]
	cmp	al, 41h
	jbe	@@51
	stc
	jmp	@@52
@@51:	clc
@@52:	pop	ax
	pop	es
	ret
@@53:	push	es
	push	ax
	mov	ax, 0F000h
	mov	es, ax
	mov	ax, word ptr es:[BIOS_ROM_HP_ID]
	cmp	ax, 5048h
	je	@@54
	clc
	jmp	@@56
@@54:	mov	al, byte ptr es:[BIOS_ROM_HP_MODEL]
	cmp	al, 41h
	jne	@@55
	stc
	jmp	@@56
@@55:	clc
@@56:	pop	ax
	pop	es
	ret
@@57:	push	ax
	push	cx
	push	ds
	push	si
	mov	cx, 4000h
	mov	ax, 0F000h
	mov	ds, ax
	mov	si, 8000h
	xor	bx, bx
	xor	dx, dx
	cld
@@58:	lodsw
	rol	dx, 1
	rcl	bx, 1
	add	dx, ax
	adc	bx, 0
	loop	@@58
	pop	si
	pop	ds
	pop	cx
	pop	ax
	ret
@@59:	push	ax
	mov	ax, 4300h
	int	2Fh
	cmp	al, 80h
	jne	@@60
	mov	byte ptr es:[si+PB_MACHINE+MR_A20_ON], 5
	mov	byte ptr es:[si+PB_MACHINE+MR_A20_OFF], 5
	or	word ptr es:[si+PB_SYSTEM_FLAGS], 10h
@@60:	pop	ax
	ret
@@61:	smsw	ax
	test	ax, 1
	je	@@62
	TRACE	TM_BAD_MEMORY_MANAGER
	stc
	jmp	@@63
@@62:	clc
@@63:	ret
@@64:	push	es
	push	ax
	push	bx
	push	cx
	push	si
	pushf
	cli
	mov	ax, 0F000h
	mov	es, ax
	mov	bx, word ptr es:[BIOS_ROM_TAIL]
	mov	ax, word ptr es:[CACHE_FLUSH_READ_1]
	mov	ax, word ptr es:[CACHE_FLUSH_READ_2]
	mov	ax, word ptr es:[CACHE_FLUSH_READ_1]
	mov	ax, word ptr es:[CACHE_FLUSH_READ_2]
	mov	ax, word ptr es:[BIOS_ROM_TAIL]
	cmp	ax, bx
	je	@@65
	les	si, dword ptr cs:CFG_DATA_PTR
	mov	byte ptr es:[si+PB_MACHINE+MR_WAY_BACK], 5
@@65:	popf
	pop	si
	pop	cx
	pop	bx
	pop	ax
	pop	es
	ret
@@66:	push	ax
	push	bx
	push	ds
	push	si
	int	11h
	and	al, 30h
	lds	si, dword ptr cs:CFG_DATA_PTR
	cmp	al, 30h
	jne	@@67
	mov	word ptr [si+PB_VIDEO_KIND], 1
	mov	word ptr [si+PB_TRACE_SCREEN_SEG], 0B000h
	mov	word ptr [si+PB_TRACE_SCREEN_HI], 0B0h
	mov	word ptr [si+PB_TRACE_SCREEN_END], 3FFh
	jmp	@@68
@@67:	mov	word ptr [si+PB_VIDEO_KIND], 2
	mov	word ptr [si+PB_TRACE_SCREEN_SEG], 0B800h
	mov	word ptr [si+PB_TRACE_SCREEN_HI], 0B8h
	mov	word ptr [si+PB_TRACE_SCREEN_END], 0FFFh
@@68:	mov	ah, 12h
	mov	bl, 10h
	int	10h
	cmp	bl, 10h
	je	@@69
	or	word ptr [si+PB_VIDEO_KIND], 4
@@69:	call	@@71
	cmp	ax, 0
	je	@@70
	or	word ptr [si+PB_VIDEO_KIND], 8
@@70:	pop	si
	pop	ds
	pop	bx
	pop	ax
	ret
@@71:	push	si
	push	di
	mov	ah, 0Fh
	int	10h
	cmp	al, 7
	je	@@72
	jmp	@@79
@@72:	mov	dx, 3BAh
	mov	cx, 64h
@@73:	in	al, dx
	and	al, 70h
	cmp	al, 50h
	jne	@@74
	loop	@@73
	mov	ax, 0DEh
	jmp	@@80
@@74:	mov	cx, 64h
@@75:	in	al, dx
	and	al, 70h
	cmp	al, 10h
	jne	@@76
	loop	@@75
	mov	ax, 70h
	jmp	@@80
@@76:	xor	bl, bl
	in	al, dx
	and	al, 80h
	mov	ah, al
	mov	cx, 8000h
@@77:	in	al, dx
	and	al, 80h
	cmp	ah, al
	je	@@78
	inc	bl
	cmp	bl, 14h
	jbe	@@78
	mov	ax, 66h
	jmp	@@80
@@78:	loop	@@77
@@79:	xor	ax, ax
@@80:	pop	di
	pop	si
	ret
@@81:	push	ax
	push	bx
	call	@@84
	jae	@@82
	clc
	jmp	@@83
@@82:	call	@@89
	pushf
	mov	bx, ax
	mov	ah, DOS_CLOSE
	int	21h
	popf
@@83:	pop	bx
	pop	ax
	ret
@@84:	push	ds
	push	es
	push	di
	push	si
	push	bx
	push	cx
	push	dx
	mov	ah, DOS_GET_PSP
	int	21h
	mov	es, bx
	mov	ax, word ptr es:[PSP_ENVIRONMENT]
	mov	es, ax
	xor	di, di
	push	cs
	pop	ds
@@85:	push	di
	mov	cx, 4
	mov	si, offset AIA_ENV_NAME	; 'AIA=' (M1, DRV_START:510h) (*1)
	repe cmpsb
	pop	ax
	cmp	cx, 0
	jne	@@86
	push	es
	pop	ds
	mov	dx, di
	mov	al, 0
	mov	ah, DOS_OPEN
	int	21h
	jmp	@@88
@@86:	mov	di, ax
	xor	al, al
	mov	cx, 0FFFFh
	repne scasb
	mov	al, byte ptr es:[di]
	cmp	al, 0
	je	@@87
	jmp	@@85
@@87:	push	cs
	pop	ds
	mov	dx, offset CONFIG_FILE_NAME
	mov	ah, DOS_OPEN
	int	21h
	jmp	@@88
	db	0F8h	; clc
@@88:	pop	dx
	pop	cx
	pop	bx
	pop	si
	pop	di
	pop	es
	pop	ds
	ret
CONFIG_FILE_NAME	equ	$
	db	'\CONFIG.286', 0
; CONFIG_READ_CHAR: called through DI by @@89: one byte read from the file BX (DOS function 3Fh) to
; CFG_TOKEN; CFG_TOKEN is then FEh on a DOS error, FFh at the end of the file.
CONFIG_READ_CHAR	equ	$
	push	ax
	push	bx
	push	cx
	push	dx
	mov	dx, offset CFG_TOKEN
	mov	cx, 1
	mov	ah, DOS_READ
	int	21h
	jae	@@rc1
	mov	byte ptr ds:CFG_TOKEN, 0FEh
	jmp	@@rc2
@@rc1:	cmp	ax, 0
	jne	@@rc2
	mov	byte ptr ds:CFG_TOKEN, 0FFh
@@rc2:	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@89:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	es
	push	ds
	mov	di, offset CONFIG_READ_CHAR
	mov	bx, ax
	push	cs
	pop	ds
	mov	byte ptr cs:CFG_TOKEN, 0
@@90:	call	di
	cmp	byte ptr cs:CFG_TOKEN, 0FEh
	jb	@@91
	jmp	@@98
@@91:	mov	si, offset CFG_CHAR
	call	@@122
	cmp	byte ptr cs:CFG_TOKEN, 0FEh
	jb	@@92
	jmp	@@98
@@92:	cmp	byte ptr cs:CFG_CHAR, 23h
	je	@@95
	cmp	byte ptr cs:CFG_TOKEN, 0FFh
	jne	@@93
	push	ax
	mov	ax, offset CFG_CHAR
	push	ds
	push	ax
	TRACE	TM_VALUE_NEEDED, 4
	pop	ax
	mov	byte ptr cs:CFG_TOKEN, 0FEh
	jmp	@@98
@@93:	mov	si, offset CFG_LINE_2
	call	@@122
	cmp	byte ptr cs:CFG_TOKEN, 0FEh
	jne	@@94
	jmp	@@98
@@94:	call	@@190
	jae	@@95
	mov	byte ptr cs:CFG_TOKEN, 0FEh
	jmp	@@98
@@95:	cmp	byte ptr cs:CFG_TOKEN, 0Ah
	je	@@97
	call	di
	cmp	byte ptr cs:CFG_TOKEN, 0FEh
	jb	@@96
	jmp	@@98
@@96:	jmp	@@95
@@97:	jmp	@@90
@@98:	clc
	cmp	byte ptr cs:CFG_TOKEN, 0FEh
	jne	@@99
	stc
@@99:	pop	ds
	pop	es
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@100:	push	ds
	push	si
	push	di
	push	cs
	pop	ds
	call	@@115
	mov	di, offset CFG_NEXT_TOKEN
@@101:	call	di
	cmp	byte ptr cs:CFG_TOKEN, 0FEh
	jne	@@102
	mov	ax, 1
	jmp	@@114
@@102:	cmp	byte ptr cs:CFG_TOKEN, 0FFh
	jne	@@103
	xor	ax, ax
	jmp	@@114
@@103:	mov	si, offset CFG_CHAR
	call	@@122
	cmp	byte ptr cs:CFG_CHAR, 0
	jne	@@104
	xor	ax, ax
	jmp	@@114
@@104:	cmp	byte ptr cs:CFG_TOKEN, 0FEh
	jne	@@105
	mov	ax, 1
	jmp	@@114
@@105:	mov	si, offset CONFIG_OPTIONS
	call	@@212
	cmp	bx, 1
	jne	@@108
	cmp	byte ptr [si+CO_KIND], OPT_REMOVE
	jne	@@106
	mov	ax, 0FFFFh
	jmp	@@114
	jmp	@@108
@@106:	cmp	byte ptr [si+CO_KIND], OPT_HELP
	jne	@@107
	call	@@252
	mov	ax, 2
	jmp	@@114
	jmp	@@108
@@107:	nop
@@108:	cmp	bx, -1
	jne	@@109
	mov	ax, 1
	jmp	@@114
@@109:	cmp	byte ptr cs:CFG_TOKEN, 0FFh
	jne	@@111
	mov	al, byte ptr cs:CFG_CHAR
	cmp	al, 0
	jne	@@110
	xor	ax, ax
	jmp	@@114
@@110:	push	ax
	mov	ax, offset CFG_CHAR
	push	ds
	push	ax
	TRACE	TM_VALUE_NEEDED, 4
	pop	ax
	mov	ax, 1
	jmp	@@114
@@111:	mov	si, offset CFG_LINE_2
	call	@@122
	cmp	byte ptr cs:CFG_TOKEN, 0FEh
	jne	@@112
	mov	ax, 1
	jmp	@@114
@@112:	call	@@190
	jae	@@113
	mov	ax, 1
	jmp	@@114
@@113:	jmp	@@101
@@114:	pop	di
	pop	si
	pop	ds
	ret
@@115:	push	ds
	push	es
	push	ax
	push	bx
	push	cx
	mov	ah, DOS_GET_PSP
	int	21h
	mov	es, bx
	mov	word ptr cs:CMDLINE_SEG, bx
	mov	word ptr cs:CMDLINE_POS, 81h
	xor	ch, ch
	mov	cl, byte ptr es:[PSP_COMMAND_TAIL]
	mov	word ptr cs:CMDLINE_LEFT, cx
	pop	cx
	pop	bx
	pop	ax
	pop	es
	pop	ds
	ret
@@116:	push	es
	push	si
	les	si, dword ptr cs:CFG_DATA_PTR
	cmp	word ptr es:[si+PB_LDT_SIZE], 1FFFh
	jbe	@@117
	mov	word ptr es:[si+PB_LDT_SIZE], 1FFFh
@@117:	cmp	word ptr es:[si+PB_LOW_MEM_KB], 0
	jbe	@@118
	mov	byte ptr es:[si+PB_LOAD_HIGH], 1
@@118:	cmp	byte ptr es:[si+PB_CPU_386], 1
	jne	@@119
	mov	byte ptr es:[si+PB_MACHINE+MR_WAY_BACK], 4
@@119:	pop	si
	pop	es
	ret
CFG_NEXT_TOKEN	equ	$
	push	es
	push	ax
	push	bx
	cmp	word ptr cs:CMDLINE_LEFT, 0
	jne	@@120
	mov	byte ptr cs:CFG_TOKEN, 0FFh
	jmp	@@121
@@120:	dec	word ptr cs:CMDLINE_LEFT
	mov	es, word ptr cs:CMDLINE_SEG
	mov	bx, word ptr cs:CMDLINE_POS
	mov	al, byte ptr es:[bx]
	mov	byte ptr cs:CFG_TOKEN, al
	inc	word ptr cs:CMDLINE_POS
@@121:	pop	bx
	pop	ax
	pop	es
	ret
@@122:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	mov	cx, 0C8h
@@123:	cmp	byte ptr cs:CFG_TOKEN, 20h
	ja	@@124
	call	di
	jmp	@@123
@@124:	cmp	byte ptr cs:CFG_TOKEN, 3Dh
	jne	@@125
	call	di
	jmp	@@123
@@125:	cmp	byte ptr cs:CFG_TOKEN, 2Dh
	jne	@@126
	call	di
	jmp	@@123
@@126:	cmp	byte ptr cs:CFG_TOKEN, 2Fh
	jne	@@127
	call	di
	jmp	@@123
@@127:	mov	al, byte ptr cs:CFG_TOKEN
	cmp	al, 0FEh
	jae	@@132
	cmp	al, 3Dh
	jne	@@128
	jmp	@@132
@@128:	cmp	al, 20h
	ja	@@129
	jmp	@@132
@@129:	cmp	al, 61h
	jb	@@130
	cmp	al, 7Ah
	ja	@@130
	sub	al, 20h
@@130:	mov	byte ptr [si], al
	inc	si
	dec	cx
	cmp	cx, 0
	jne	@@131
	mov	byte ptr cs:CFG_TOKEN, 0FEh
	jmp	@@132
@@131:	call	di
	jmp	@@127
@@132:	mov	byte ptr [si], 0
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@133:	push	si
	push	ax
@@134:	mov	al, byte ptr [si]
	inc	si
	mov	ah, al
	mov	al, byte ptr [di]
	inc	di
	cmp	ah, al
	jne	@@135
	cmp	al, 0
	jne	@@134
@@135:	pop	ax
	pop	si
	ret
@@136:	push	si
	push	ax
	push	dx
	push	cx
	mov	si, offset CFG_LINE_2
	xor	bx, bx
	xor	dx, dx
	mov	cx, 0Ah
	cld
@@137:	lodsb
	cmp	al, 0
	jne	@@139
	clc
	cmp	dx, 0
	je	@@138
	push	ax
	mov	ax, offset CFG_CHAR
	push	ds
	push	ax
	TRACE	TM_DECIMAL_TOO_BIG, 4
	pop	ax
	stc
@@138:	jmp	@@141
@@139:	sub	al, 30h
	xor	ah, ah
	cmp	al, 9
	jbe	@@140
	push	ax
	mov	ax, offset CFG_CHAR
	push	ds
	push	ax
	TRACE	TM_BAD_DIGIT, 4
	pop	ax
	stc
	jmp	@@141
@@140:	xchg	ax, bx
	mul	cx
	add	ax, bx
	adc	dx, 0
	xchg	ax, bx
	jmp	@@137
@@141:	pop	cx
	pop	dx
	pop	ax
	pop	si
	ret
@@142:	push	si
	push	ax
	push	dx
	push	cx
	mov	si, offset CFG_LINE_2
	mov	cx, 10h
	xor	bx, bx
	xor	dx, dx
	cld
@@143:	lodsb
	cmp	al, 0
	jne	@@145
	clc
	cmp	dx, 0
	je	@@144
	push	ax
	mov	ax, offset CFG_CHAR
	push	ds
	push	ax
	TRACE	TM_HEX_TOO_BIG, 4
	pop	ax
	stc
@@144:	jmp	@@149
@@145:	cmp	al, 41h
	jb	@@146
	sub	al, 37h
	jmp	@@147
@@146:	cmp	al, 39h
	ja	@@147
	sub	al, 30h
@@147:	xor	ah, ah
	cmp	al, 0Fh
	jbe	@@148
	push	ax
	mov	ax, offset CFG_CHAR
	push	ds
	push	ax
	TRACE	TM_BAD_DIGIT, 4
	pop	ax
	stc
	jmp	@@149
@@148:	xchg	ax, bx
	mul	cx
	add	ax, bx
	adc	dx, 0
	xchg	ax, bx
	jmp	@@143
@@149:	pop	cx
	pop	dx
	pop	ax
	pop	si
	ret
@@150:	push	si
	push	di
	push	cx
	push	ax
	push	bx
	mov	si, offset CFG_LINE_2
	mov	cx, 10h
	shl	cx, 1
	add	di, 2
	cld
@@151:	lodsb
	cmp	al, 0
	jne	@@152
	jcxz	@@157
	jmp	@@158
@@152:	cmp	al, 41h
	jb	@@153
	sub	al, 37h
	jmp	@@154
@@153:	cmp	al, 39h
	ja	@@154
	sub	al, 30h
@@154:	xor	ah, ah
	cmp	al, 0Fh
	jbe	@@155
	mov	ax, offset CFG_CHAR
	push	ds
	push	ax
	TRACE	TM_BAD_DIGIT, 4
	jmp	@@158
@@155:	shl	bx, 4
	add	bl, al
	test	cx, 1
	je	@@156
	mov	al, bl
	cld
	stosb
@@156:	dec	cx
	jmp	@@151
@@157:	clc
	jmp	short @@159
@@158:	stc
@@159:	pop	bx
	pop	ax
	pop	cx
	pop	di
	pop	si
	ret
@@160:	push	si
	push	di
	mov	si, offset CFG_LINE_2
	mov	bx, 1
	push	di
	mov	di, offset KW_VAL_YES
	jmp	short	@@161
KW_VAL_YES	equ	$
	db	'YES', 0
@@161:	call	@@133
	pop	di
	jne	@@162
	jmp	@@181
@@162:	push	di
	mov	di, offset KW_VAL_TRUE
	jmp	short	@@163
KW_VAL_TRUE	equ	$
	db	'TRUE', 0
@@163:	call	@@133
	pop	di
	jne	@@164
	jmp	@@181
@@164:	push	di
	mov	di, offset KW_VAL_ON
	jmp	short	@@165
KW_VAL_ON	equ	$
	db	'ON', 0
@@165:	call	@@133
	pop	di
	jne	@@166
	jmp	@@181
@@166:	push	di
	mov	di, offset KW_VAL_ONE
	jmp	short	@@167
KW_VAL_ONE	equ	$
	db	'1', 0
@@167:	call	@@133
	pop	di
	jne	@@168
	jmp	@@181
@@168:	push	di
	mov	di, offset KW_VAL_Y
	jmp	short	@@169
KW_VAL_Y	equ	$
	db	'Y', 0
@@169:	call	@@133
	pop	di
	jne	@@170
	jmp	@@181
@@170:	mov	bx, 0
	push	di
	mov	di, offset KW_VAL_NO
	jmp	short	@@171
KW_VAL_NO	equ	$
	db	'NO', 0
@@171:	call	@@133
	pop	di
	jne	@@172
	jmp	@@181
@@172:	push	di
	mov	di, offset KW_VAL_FALSE
	jmp	short	@@173
KW_VAL_FALSE	equ	$
	db	'FALSE', 0
@@173:	call	@@133
	pop	di
	jne	@@174
	jmp	@@181
@@174:	push	di
	mov	di, offset KW_VAL_OFF
	jmp	short	@@175
KW_VAL_OFF	equ	$
	db	'OFF', 0
@@175:	call	@@133
	pop	di
	jne	@@176
	jmp	@@181
@@176:	push	di
	mov	di, offset KW_VAL_ZERO
	jmp	short	@@177
KW_VAL_ZERO	equ	$
	db	'0', 0
@@177:	call	@@133
	pop	di
	jne	@@178
	jmp	@@181
@@178:	push	di
	mov	di, offset KW_VAL_N
	jmp	short	@@179
KW_VAL_N	equ	$
	db	'N', 0
@@179:	call	@@133
	pop	di
	jne	@@180
	jmp	@@181
@@180:	push	ax
	mov	ax, offset CFG_CHAR
	push	ds
	push	ax
	TRACE	TM_INVALID_VALUE, 4
	pop	ax
	stc
	jmp	@@182
@@181:	clc
@@182:	pop	di
	pop	si
	ret
@@183:	push	si
	push	es
	push	di
	mov	si, word ptr [si]
	mov	ax, cs
	mov	es, ax
	mov	di, offset CFG_CHAR
	cmpsb
	je	@@184
	mov	bx, 0
	jmp	@@189
@@184:	cmp	byte ptr es:[di], 0
	je	@@186
	cmp	byte ptr [si], 0
	je	@@186
	cmpsb
	je	@@185
	mov	bx, 0
	jmp	@@189
@@185:	jmp	@@184
@@186:	mov	bx, 0
	mov	bl, byte ptr es:[di]
	or	bl, byte ptr [si]
	jne	@@187
	mov	bx, 1
	jmp	@@189
@@187:	mov	bl, byte ptr es:[di]
	cmp	bl, 0
	jne	@@188
	mov	bx, 2
	jmp	@@189
@@188:	mov	bx, 0
@@189:	pop	di
	pop	es
	pop	si
	ret
@@190:	push	ax
	push	bx
	push	cx
	push	dx
	push	es
	push	ds
	push	si
	push	di
	push	cs
	pop	ds
	mov	si, offset CONFIG_OPTIONS
	call	@@212
	cmp	bx, 1
	je	@@191
	jmp	@@208
@@191:	mov	es, word ptr cs:CFG_DATA_PTR+2
	mov	di, word ptr cs:CFG_DATA_PTR
	cmp	byte ptr [si+CO_KIND], OPT_FLAG
	jne	@@193
	add	di, word ptr [si+CO_FIELD]
	call	@@160
	jae	@@192
	jmp	@@209
@@192:	mov	byte ptr es:[di], bl
	jmp	@@210
@@193:	cmp	byte ptr [si+CO_KIND], OPT_HEX
	jne	@@195
	add	di, word ptr [si+CO_FIELD]
	call	@@142
	jae	@@194
	jmp	@@209
@@194:	mov	word ptr es:[di], bx
	jmp	@@210
@@195:	cmp	byte ptr [si+CO_KIND], OPT_HEX16
	jne	@@197
	add	di, word ptr [si+CO_FIELD]
	call	@@142
	jae	@@196
	jmp	@@209
@@196:	push	cx
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	pop	cx
	mov	word ptr es:[di], bx
	jmp	@@210
@@197:	cmp	byte ptr [si+CO_KIND], OPT_MACHINE
	jne	@@199
	call	@@150
	jae	@@198
	jmp	@@209
@@198:	jmp	@@210
@@199:	cmp	byte ptr [si+CO_KIND], OPT_DECIMAL
	jne	@@201
	add	di, word ptr [si+CO_FIELD]
	call	@@136
	jae	@@200
	jmp	@@209
@@200:	mov	word ptr es:[di], bx
	jmp	@@210
@@201:	cmp	byte ptr [si+CO_KIND], OPT_KILOBYTES
	jne	@@203
	add	di, word ptr [si+CO_FIELD]
	call	@@136
	jae	@@202
	jmp	@@209
@@202:	mov	cl, 0Ah
	mov	ax, bx
	shl	bx, cl
	mov	cl, 6
	shr	ax, cl
	mov	word ptr es:[di], bx
	mov	word ptr es:[di+DD_HI], ax
	jmp	@@210
@@203:	cmp	byte ptr [si+CO_KIND], OPT_MEGABYTES
	jne	@@205
	add	di, word ptr [si+CO_FIELD]
	call	@@136
	jae	@@204
	jmp	@@209
@@204:	mov	ax, bx
	xor	bx, bx
	shl	ax, 1
	shl	ax, 1
	shl	ax, 1
	shl	ax, 1
	mov	word ptr es:[di], bx
	mov	word ptr es:[di+DD_HI], ax
	jmp	@@210
@@205:	cmp	byte ptr [si+CO_KIND], OPT_FILE
	jne	@@207
	call	@@224
	jae	@@206
	jmp	@@209
@@206:	jmp	@@210
@@207:	cmp	byte ptr [si+CO_KIND], OPT_OBSOLETE
	jne	@@208
	mov	si, word ptr [si]
	push	ds
	push	si
	TRACE	TM_OBSOLETE_PARAMETER, 4
	jmp	@@210
@@208:	mov	si, offset CFG_CHAR
	push	ds
	push	si
	TRACE	TM_BAD_PARAMETER, 4
	stc
	jmp	short @@211
@@209:	jmp	short @@211
@@210:	clc
@@211:	pop	di
	pop	si
	pop	ds
	pop	es
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
MSG_BLANKS	equ	$
	db	'        $'
MSG_NEWLINE	equ	$
	db	0Dh, 0Ah, 24h, 0Bh, 24h
@@212:	call	@@183
	cmp	bx, 1
	jne	@@213
	jmp	@@218
@@213:	cmp	bx, 2
	jne	@@215
	add	si, size CONFIG_OPTION
	call	@@183
	cmp	bx, 0
	je	@@214
	sub	si, size CONFIG_OPTION
	push	si
	call	@@219
	pop	si
	jmp	@@216
	jmp	@@215	; (not reached)
@@214:	sub	si, size CONFIG_OPTION
	jmp	@@218
@@215:	cmp	si, offset CONFIG_OPTIONS_END
	jge	@@217
	add	si, size CONFIG_OPTION
	jmp	@@212
@@216:	mov	bx, 0FFFFh
	ret
@@217:	mov	bx, 0
	ret
@@218:	mov	bx, 1
	ret
@@219:	push	dx
	push	ax
	TRACE	TM_AMBIGUOUS_KEYWORD
	call	@@183
@@220:	cmp	bx, 0
	je	@@223
	push	ds
	push	cs
	pop	ds
	mov	dx, offset MSG_BLANKS
	mov	ah, DOS_PRINT
	int	21h
	pop	ds
	mov	dx, word ptr [si+CO_NAME]
	mov	di, dx
@@221:	cmp	byte ptr [di], 0
	je	@@222
	add	di, 1
	jmp	@@221
@@222:	mov	byte ptr [di], 24h
	mov	ah, DOS_PRINT
	int	21h
	push	ds
	push	cs
	pop	ds
	mov	dx, offset MSG_NEWLINE
	mov	ah, DOS_PRINT
	int	21h
	pop	ds
	add	si, size CONFIG_OPTION
	call	@@183
	jmp	@@220
@@223:	pop	ax
	pop	dx
	ret
@@224:	push	ax
	push	bx
	push	cx
	push	dx
	xor	al, al
	mov	dx, offset CFG_LINE_2
	mov	ah, DOS_OPEN
	int	21h
	jae	@@225
	push	ds
	push	dx
	TRACE	TM_CANNOT_OPEN_FILE, 4
	jmp	@@226
@@225:	mov	cl, byte ptr cs:CFG_TOKEN
	push	cx
	call	@@89
	pop	cx
	pushf
	mov	bx, ax
	mov	ah, DOS_CLOSE
	int	21h
	mov	byte ptr cs:CFG_TOKEN, cl
	popf
@@226:	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@227:	push	si
	push	ax
	push	cx
	mov	al, byte ptr [si]
	dec	di
@@228:	inc	di
	cmp	al, byte ptr es:[di]
	loopne	@@228
	jcxz	@@232
	push	cx
	push	di
	push	si
@@229:	cmpsb
	jne	@@230
	cmp	byte ptr [si], 0
	jne	@@229
	pop	si
	pop	di
	pop	cx
	clc
	jmp	@@231
@@230:	pop	si
	pop	di
	pop	cx
	jmp	@@228
@@231:	pop	cx
	pop	ax
	pop	si
	ret
@@232:	stc
	jmp	@@231
VCACHE_NAME	equ	$
	db	'Vcache', 0
@@233:	push	ds
	push	es
	push	si
	push	di
	push	ax
	push	cx
	xor	ax, ax
	mov	ds, ax
	mov	es, word ptr ds:[IVT_INT40_SEGMENT]
	xor	di, di
	mov	ax, cs
	mov	ds, ax
	mov	si, offset VCACHE_NAME
	mov	cx, 100h
	call	@@227
	jb	@@235
	mov	ax, 0FFFFh
	clc
@@234:	pop	cx
	pop	ax
	pop	di
	pop	si
	pop	es
	pop	ds
	ret
@@235:	stc
	jmp	@@234
@@236:	push	ax
	push	bx
	push	cx
	push	dx
	push	ds
	mov	al, ch
	shr	al, 1
	shr	al, 1
	shr	al, 1
	shr	al, 1
	call	@@237
	mov	al, ch
	call	@@237
	mov	al, cl
	shr	al, 1
	shr	al, 1
	shr	al, 1
	shr	al, 1
	call	@@237
	mov	al, cl
	call	@@237
	mov	al, 20h
	call	@@240
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@237:	push	cx
	push	ax
	and	al, 0Fh
	cmp	al, 9
	jg	@@238
	add	al, 30h
	jmp	@@239
@@238:	sub	al, 0Ah
	add	al, 41h
@@239:	call	@@240
	pop	ax
	pop	cx
	ret
@@240:	push	ax
	push	bx
	push	cx
	push	dx
	push	ds
	mov	dl, al
	mov	ah, DOS_PUTCHAR
	int	21h
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@241:	push	ax
	push	bx
	push	cx
	push	dx
	push	ds
	mov	ax, cx
	mov	cx, 0FFFFh
	push	cx
	mov	cx, 0Ah
@@242:	cmp	ax, cx
	jae	@@243
	add	ax, 30h
	push	ax
	mov	ah, 2
	jmp	@@244
@@243:	xor	dx, dx
	div	cx
	add	dx, 30h
	push	dx
	jmp	@@242
@@244:	pop	dx
	cmp	dx, -1
	jne	@@245
	jmp	@@246
@@245:	int	21h
	jmp	@@244
@@246:	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
MSG_YES	equ	$
	db	'YES$'
MSG_NO	equ	$
	db	'NO$'
@@247:	cmp	cl, 0
	jne	@@248
	push	ds
	push	cs
	pop	ds
	mov	dx, offset MSG_NO
	mov	ah, DOS_PRINT
	int	21h
	pop	ds
	jmp	@@249
@@248:	push	ds
	push	cs
	pop	ds
	mov	dx, offset MSG_YES
	mov	ah, DOS_PRINT
	int	21h
	pop	ds
@@249:	ret
@@250:	push	di
	push	ax
	push	bx
	push	cx
	add	di, 2
	mov	cx, 10h
@@251:	mov	bx, word ptr es:[di]
	inc	di
	mov	al, bl
	shr	al, 4
	call	@@237
	mov	al, bl
	call	@@237
	loop	@@251
	pop	cx
	pop	bx
	pop	ax
	pop	di
	ret
@@252:	jmp	@@253
MSG_SETTINGS	equ	$
	db	'The current settings are as follows:$'
@@253:	push	ds
	push	dx
	push	ax
	mov	dx, offset MSG_SETTINGS
	push	cs
	pop	ds
	mov	ah, DOS_PRINT
	int	21h
	pop	ax
	pop	dx
	pop	ds
	mov	es, word ptr cs:CFG_DATA_PTR+2
	push	cs
	pop	ds
	mov	si, offset CONFIG_OPTIONS
@@254:	push	ds
	push	cs
	pop	ds
	mov	dx, offset MSG_NEWLINE
	mov	ah, DOS_PRINT
	int	21h
	pop	ds
	mov	dx, offset CONFIG_OPTIONS_END
	cmp	si, dx
	jl	@@255
	jmp	@@271
@@255:	cmp	byte ptr [si+CO_KIND], OPT_MACHINE+1
	jbe	@@258
@@256:	add	si, size CONFIG_OPTION
	cmp	si, offset CONFIG_OPTIONS_END
	jne	@@257
	jmp	@@271
@@257:	jmp	@@255
@@258:	cmp	byte ptr [si+CO_SHOWN], 0
	jne	@@259
	jmp	@@256
@@259:	push	ds
	push	cs
	pop	ds
	mov	dx, offset MSG_BLANKS
	mov	ah, DOS_PRINT
	int	21h
	pop	ds
	mov	di, word ptr [si]
	mov	dx, di
	mov	cx, 14h
@@260:	cmp	byte ptr [di], 0
	je	@@261
	dec	cx
	inc	di
	jmp	@@260
@@261:	mov	byte ptr [di], 24h
	mov	ah, DOS_PRINT
	int	21h
	mov	ah, DOS_PUTCHAR
	mov	dl, 20h
@@262:	int	21h
	loop	@@262
	mov	di, word ptr cs:CFG_DATA_PTR
	add	di, word ptr [si+CO_FIELD]
	mov	cx, word ptr es:[di]
	mov	bl, byte ptr [si+CO_KIND]
	mov	bh, 0
	cmp	bx, OPT_HEX
	jne	@@263
	call	@@236
	jmp	@@270
@@263:	cmp	bx, OPT_DECIMAL
	jne	@@264
	call	@@241
	jmp	@@270
@@264:	cmp	bx, OPT_HEX16
	jne	@@265
	shr	cx, 1
	shr	cx, 1
	shr	cx, 1
	shr	cx, 1
	call	@@236
	jmp	@@270
@@265:	cmp	bx, OPT_MEGABYTES
	jne	@@266
	mov	bx, word ptr es:[di]
	mov	ax, word ptr es:[di+DD_HI]
	mov	cx, ax
	shr	cx, 1
	shr	cx, 1
	shr	cx, 1
	shr	cx, 1
	call	@@241
	jmp	@@270
@@266:	cmp	bx, OPT_KILOBYTES
	jne	@@267
	mov	bx, word ptr es:[di]
	mov	ax, word ptr es:[di+DD_HI]
	mov	cl, 0Ah
	shr	bx, cl
	mov	cl, 6
	shl	ax, cl
	or	bx, ax
	mov	cx, bx
	call	@@241
	jmp	@@270
@@267:	cmp	bx, OPT_MACHINE
	jne	@@268
	call	@@250
	jmp	@@270
@@268:	cmp	bx, 1
	jne	@@269
	call	@@247
	jmp	@@270
@@269:	cmp	bx, 8
	jne	@@270
	call	@@236
@@270:	add	si, size CONFIG_OPTION
	jmp	@@254
@@271:	ret
	db	0, 0
@@272:	push	bx
	push	cx
	push	dx
	push	ds
	push	es
	push	cs
	pop	ds
	mov	dx, offset EMM_DEVICE_NAME	; (*1)
	xor	al, al
	xor	bx, bx
	mov	ah, DOS_OPEN
	int	21h
	jae	@@273
	mov	ah, 0FFh
	jmp	@@274
@@273:	mov	bx, ax
	mov	al, 0
	mov	ah, DOS_IOCTL
	int	21h
	jb	@@275
	test	dx, 80h
	je	@@275
	mov	ah, DOS_CLOSE
	int	21h
	mov	al, 67h
	mov	ah, DOS_GET_VECTOR
	int	21h
	mov	ax, es
	or	ax, bx
	je	@@275
	mov	ah, EMS_ALLOC
	mov	bx, 1
	int	67h
	mov	ax, VCPI_PRESENT
	int	67h
	push	ax
	mov	ah, EMS_FREE
	int	67h
	pop	ax
@@274:	pop	es
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	ret
@@275:	mov	ah, DOS_CLOSE
	int	21h
	mov	ah, 0FFh
	jmp	@@274

; VCPI_DATA: VCPI's interface data.
VCPI_DATA	db	16h dup (0)
DRV_START	ends
	end
