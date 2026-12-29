; TKERNEL's driver, first module: the program's start (DRV_START, real mode). TKERNEL.EXE looks for
; a kernel that is already resident; without one it reads its options, starts the kernel bound to it
; and stays resident, or with REMOVE it takes the resident one out of memory. Also here: the
; driver's place in DOS's device chain, INT 2Fh, and the words of \CONFIG.286 and the command line
; (CONFIG_OPTIONS), which M2's STARTUP_CHECKS reads.
	.286p
	locals
	include	DOS.INC
	include	ANSWER.INC
	include	PARAMS.INC
	include	MESSAGES.INC
	include	TRACE.INC
PSP_ENVIRONMENT	equ	2Ch	; A PSP's environment segment.

; DEVICE_HEADER: a DOS device driver's header, as the device chain links them (from the NUL
; device's).
DEVICE_HEADER	struc
DH_NEXT	dd	?	; the next header (offset, segment), offset FFFFh at the chain's end
DH_ATTRIBUTE	dw	?
DH_STRATEGY	dw	?
DH_INTERRUPT	dw	?
DH_NAME	db	8 dup (?)
DEVICE_HEADER	ends
; 13h: in the driver's AIA_OS header, 'IABHPU' after the name and a 0 byte (AIA_OS_NAME)
DH_AIA_SIGNATURE	equ	DH_NAME+9

	include	SEGMENTS.INC

	public	FIRST_CALL, CFG_DATA_PTR, CMDLINE_SEG, CMDLINE_POS, CMDLINE_LEFT, AIA_ENV_NAME
	public	CFG_TOKEN, CFG_MODE, CFG_IDTR, CFG_QUIET, CFG_CHAR
	extrn	DRIVER_HEADER:byte
	extrn	BIND_KERNEL:far
	extrn	TRACE_MESSAGE:far
	extrn	DRV_DATA_START:byte
	extrn	EXIT_CLEANUP_FLAG:byte
	extrn	STACK_RETURN:byte
	extrn	DRV_BANNER_START:byte
	extrn	STARTUP_CHECKS:near
	extrn	SVC_ENTRY:near, INT2F_HOOK:near, DRIVER_PSP:word, SAVED_INT2F_VECTOR:dword
	extrn	AIA_OS_HEADER:byte, AIA_OS_NAME:byte
	extrn	VERSION_D1:byte, VERSION_D1_HEX:byte, VERSION_DOT_1:byte, VERSION_D2:byte
	extrn	VERSION_D2_HEX:byte, VERSION_DOT_2:byte, VERSION_D3:byte, VERSION_D3_HEX:byte
	extrn	VERSION_D4:byte, VERSION_D4_HEX:byte, BANNER_NEWLINE:byte, BANNER_COPYRIGHT:byte
	extrn	BANNER_TAIL:byte
	public	CFG_LINE, CFG_LINE_2, CONFIG_OPTIONS, CONFIG_OPTIONS_END

DRV_START	segment byte public 'CODE'
	extrn	ENTRY_PTR:dword	; M0's far pointer, DRV_START:5
DRV_START	ends

DRV_START	segment byte public 'CODE'
	assume	cs:DRV_START
; start: the driver program's entry: its own stack set, its memory shrunk (DOS function 4Ah), the
; resident kernel looked for, then STARTUP_CHECKS (the start-up) and the kernel run.
start:	mov	ax, seg STACK_RETURN
	mov	ss, ax
	mov	sp, 205h
	mov	bx, DRV_BSS
	mov	ax, es
	sub	bx, ax
	inc	bx
	mov	ah, DOS_SETBLOCK
	int	21h
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	byte ptr ds:[EXIT_CLEANUP_FLAG], 0
	mov	ax, seg DRIVER_HEADER
	mov	ds, ax
	mov	ax, es
	mov	word ptr ds:[DRIVER_PSP], ax	; (*1)
	call	IS_KERNEL_INSTALLED
	jae	@@1
	mov	ax, 1
	jmp	@@2
@@1:	xor	ax, ax
@@2:	call	STARTUP_CHECKS
	cmp	ax, 0
	jne	@@3
	jmp	@@7
@@3:	cmp	ax, 0FFFFh
	jne	@@6
	call	IS_KERNEL_INSTALLED
	jb	@@4
	call	REMOVE_RESIDENT_KERNEL
	jmp	@@5
@@4:	TRACE	TM_NOT_INSTALLED
@@5:	jmp	@@23
	jmp	@@7
@@6:	TRACE	TM_PARAMETER_ERROR
	jmp	@@23
@@7:	cmp	byte ptr cs:CFG_QUIET, 0
	je	@@8
	jmp	@@17
@@8:	push	ds
	push	dx
	push	ax
	mov	ax, seg DRV_BANNER_START
	mov	ds, ax
	mov	dx, 0
	mov	ah, DOS_PRINT
	int	21h
	pop	ax
	pop	dx
	pop	ds
	push	ax
	mov	ax, 2
	cmp	ax, 0Ah
	jae	@@9
	push	ds
	push	dx
	push	ax
	mov	ax, seg DRV_BANNER_START
	mov	ds, ax
	mov	dx, offset VERSION_D1
	mov	ah, DOS_PRINT
	int	21h
	pop	ax
	pop	dx
	pop	ds
	jmp	@@10
@@9:	push	ds
	push	dx
	push	ax
	mov	ax, seg DRV_BANNER_START
	mov	ds, ax
	mov	dx, offset VERSION_D1_HEX
	mov	ah, DOS_PRINT
	int	21h
	pop	ax
	pop	dx
	pop	ds
@@10:	pop	ax
	push	ds
	push	dx
	push	ax
	mov	ax, seg DRV_BANNER_START
	mov	ds, ax
	mov	dx, offset VERSION_DOT_1
	mov	ah, DOS_PRINT
	int	21h
	pop	ax
	pop	dx
	pop	ds
	push	ax
	mov	ax, 0
	cmp	ax, 0Ah
	jae	@@11
	push	ds
	push	dx
	push	ax
	mov	ax, seg DRV_BANNER_START
	mov	ds, ax
	mov	dx, offset VERSION_D2
	mov	ah, DOS_PRINT
	int	21h
	pop	ax
	pop	dx
	pop	ds
	jmp	@@12
@@11:	push	ds
	push	dx
	push	ax
	mov	ax, seg DRV_BANNER_START
	mov	ds, ax
	mov	dx, offset VERSION_D2_HEX
	mov	ah, DOS_PRINT
	int	21h
	pop	ax
	pop	dx
	pop	ds
@@12:	pop	ax
	push	ds
	push	dx
	push	ax
	mov	ax, seg DRV_BANNER_START
	mov	ds, ax
	mov	dx, offset VERSION_DOT_2
	mov	ah, DOS_PRINT
	int	21h
	pop	ax
	pop	dx
	pop	ds
	push	ax
	mov	ax, 3
	cmp	ax, 0Ah
	jae	@@13
	push	ds
	push	dx
	push	ax
	mov	ax, seg DRV_BANNER_START
	mov	ds, ax
	mov	dx, offset VERSION_D3
	mov	ah, DOS_PRINT
	int	21h
	pop	ax
	pop	dx
	pop	ds
	jmp	@@14
@@13:	push	ds
	push	dx
	push	ax
	mov	ax, seg DRV_BANNER_START
	mov	ds, ax
	mov	dx, offset VERSION_D3_HEX
	mov	ah, DOS_PRINT
	int	21h
	pop	ax
	pop	dx
	pop	ds
@@14:	pop	ax
	push	ax
	mov	ax, 4
	cmp	ax, 0Ah
	jae	@@15
	push	ds
	push	dx
	push	ax
	mov	ax, seg DRV_BANNER_START
	mov	ds, ax
	mov	dx, offset VERSION_D4
	mov	ah, DOS_PRINT
	int	21h
	pop	ax
	pop	dx
	pop	ds
	jmp	@@16
@@15:	push	ds
	push	dx
	push	ax
	mov	ax, seg DRV_BANNER_START
	mov	ds, ax
	mov	dx, offset VERSION_D4_HEX
	mov	ah, DOS_PRINT
	int	21h
	pop	ax
	pop	dx
	pop	ds
@@16:	pop	ax
	push	ds
	push	dx
	push	ax
	mov	ax, seg DRV_BANNER_START
	mov	ds, ax
	mov	dx, offset BANNER_NEWLINE
	mov	ah, DOS_PRINT
	int	21h
	pop	ax
	pop	dx
	pop	ds
	push	ds
	push	dx
	push	ax
	mov	ax, seg DRV_BANNER_START
	mov	ds, ax
	mov	dx, offset BANNER_COPYRIGHT
	mov	ah, DOS_PRINT
	int	21h
	pop	ax
	pop	dx
	pop	ds
	push	ds
	push	dx
	push	ax
	mov	ax, seg DRV_BANNER_START
	mov	ds, ax
	mov	dx, offset BANNER_TAIL
	mov	ah, DOS_PRINT
	int	21h
	pop	ax
	pop	dx
	pop	ds
@@17:	call	IS_KERNEL_INSTALLED
	push	ax
	jb	@@18
	TRACE	TM_ALREADY_INSTALLED
	jmp	@@23
@@18:	call	far ptr BIND_KERNEL
	jae	@@19	; (*2)
	TRACE	TM_INIT_FAILED
	jmp	@@23
@@19:	mov	ds, word ptr cs:CFG_DATA_PTR+2
	mov	si, word ptr cs:CFG_DATA_PTR
	pop	ax
	cmp	byte ptr [si+PB_DEVICE], 0
	je	@@20
	call	LINK_DRIVER_DEVICE
	jmp	@@21
@@20:	call	HOOK_INT2F
@@21:	cmp	byte ptr cs:CFG_QUIET, 0
	jne	@@22
	TRACE	TM_INSTALLED
@@22:	mov	ds, word ptr cs:CFG_DATA_PTR+2
	mov	si, word ptr cs:CFG_DATA_PTR
	mov	ah, DOS_GET_PSP
	int	21h
	mov	es, bx
	mov	dx, seg STACK_RETURN
	sub	dx, bx
	inc	dx
	mov	al, 0
	mov	ah, DOS_KEEP
	int	21h
@@23:	mov	al, 1
	mov	ah, DOS_EXIT
	int	21h

FRK_AH	equ	-2	; a byte set to 0 and never changed, returned in AH at the end
; FIND_RESIDENT_KERNEL (far): asks for a resident kernel, first through INT 2Fh (AX FBA1h, BX 81h,
; the answer at RESIDENT_REPLY), then by opening its device AIA_OS (the name AIA_OS_NAME,
; DRIVER_HEADER:5Ah) and an IOCTL write (4403h) of subfunction 81h. Carry clear when the answer has
; the 'IABH' signature (4149h, 4842h): BX FFFFh when INT 2Fh answered, else the device's open
; handle. Carry set when neither answers (a handle opened is then left open, (*1)). AH is 0; AL
; means nothing.
FIND_RESIDENT_KERNEL:	push	dx
	push	ds
	push	cx
	push	si
	push	bp
	mov	bp, sp
	sub	sp, 2
	mov	byte ptr [bp+FRK_AH], 0
	mov	ax, 0FBA1h
	mov	bx, 81h
	push	cs
	pop	es
	mov	di, offset RESIDENT_REPLY
	mov	word ptr cs:RESIDENT_REPLY, 0
	mov	word ptr cs:RESIDENT_REPLY+2, 0
	int	2Fh
	jb	@@1
	cmp	word ptr cs:RESIDENT_REPLY, 'AI'
	jne	@@1
	cmp	word ptr cs:RESIDENT_REPLY+2, 'HB'
	jne	@@1
	mov	ah, 1	; dead: AH is loaded from FRK_AH (0) at @@6
	mov	bx, 0FFFFh
	jmp	@@5
@@1:	mov	ax, seg DRIVER_HEADER
	mov	ds, ax
	xor	ax, ax
	mov	dx, offset AIA_OS_NAME
	mov	ah, DOS_OPEN
	int	21h
	jae	@@2
	jb	@@3
@@2:	push	dx
	push	cs
	pop	ds
	mov	bx, ax
	mov	al, 3
	mov	cx, 4
	mov	dx, offset RESIDENT_REPLY
	mov	si, dx
	mov	byte ptr [si], 81h
	mov	ah, DOS_IOCTL
	int	21h
	pop	dx
	cmp	word ptr ds:[RESIDENT_REPLY], 'AI'
	jne	@@3
	cmp	word ptr ds:[RESIDENT_REPLY+2], 'HB'
	jne	@@3
	jmp	@@4
@@3:	stc	; (*1)
	jmp	@@6
@@4:	xor	ax, ax
	cmp	dx, offset AIA_OS_NAME
	je	@@5
	mov	ax, 1
@@5:	clc
@@6:	mov	ah, byte ptr [bp+FRK_AH]
	mov	sp, bp
	pop	bp
	pop	si
	pop	cx
	pop	ds
	pop	dx
	retf

; IS_KERNEL_INSTALLED: carry clear when a resident kernel answers FIND_RESIDENT_KERNEL; the device
; handle it opened, if any, is closed. BX is kept.
IS_KERNEL_INSTALLED:	push	bx
	nosmart
	call	far ptr FIND_RESIDENT_KERNEL
	smart
	push	ax
	jb	@@2
	cmp	bx, -1
	je	@@1
	mov	ah, DOS_CLOSE
	int	21h
@@1:	clc
@@2:	pop	ax
	pop	bx
	ret

; RESIDENT_REPLY: the DRIVER_ANSWER buffer (18h bytes) for FIND_RESIDENT_KERNEL's subfunction 81h
; and REMOVE_RESIDENT_KERNEL's 84h.
RESIDENT_REPLY	db	18h dup (0)

; LINK_DRIVER_DEVICE: the driver put in DOS's device chain after the NUL device (FIND_NUL_DEVICE):
; NUL's link saved as the link of the driver's AIA_OS header (AIA_OS_HEADER, DRV_CODE:50h) and NUL
; pointed at DRV_CODE:0000. DS is left 0. start calls it for the DEVICE option instead of
; HOOK_INT2F. A bug: DRV_CODE:0000 is the EMMXXXX0 header (strategy and interrupt 0, its link
; SAVED_INT67), not the AIA_OS header at 50h (which works as (DRV_CODE+5):0), so the rest of the
; chain, AIA_OS included, is cut off.
LINK_DRIVER_DEVICE:	push	es
	call	FIND_NUL_DEVICE
	mov	ax, seg DRIVER_HEADER
	mov	ds, ax
	mov	ax, word ptr es:[bx+DH_NEXT]
	mov	word ptr ds:[AIA_OS_HEADER], ax
	mov	ax, word ptr es:[bx+DH_NEXT+2]
	mov	word ptr ds:[AIA_OS_HEADER+2], ax
	mov	ax, 0	; (*1)
	mov	word ptr es:[bx+DH_NEXT], ax
	mov	ds, ax
	mov	word ptr es:[bx+DH_NEXT+2], seg DRIVER_HEADER
	pop	es
	ret

; UNLINK_DRIVER_DEVICE: the driver's AIA_OS header (the one with 'IABHPU' after its name, at +13h)
; looked for in DOS's device chain from the NUL device and, when found, taken out of it (the
; previous header given its link). Registers are kept.
UNLINK_DRIVER_DEVICE:	push	es
	push	ds
	push	ax
	push	bx
	push	dx
	push	si
	call	FIND_NUL_DEVICE
@@1:	mov	si, es
	mov	ds, si
	mov	si, bx
	mov	ax, word ptr es:[bx+DH_NEXT+2]
	mov	bx, word ptr es:[bx+DH_NEXT]
	mov	es, ax
	cmp	bx, -1
	je	@@2
	db	26h, 81h, 0BFh, DH_AIA_SIGNATURE, 0, 49h, 41h	; cmp word ptr es:[bx+DH_AIA_SIGNATURE], 4149h ('IA')
	jne	@@1
; cmp word ptr es:[bx+DH_AIA_SIGNATURE+2], 4842h ('BH')
	db	26h, 81h, 0BFh, DH_AIA_SIGNATURE+2, 0, 42h, 48h
	jne	@@1
; cmp word ptr es:[bx+DH_AIA_SIGNATURE+4], 5550h ('PU')
	db	26h, 81h, 0BFh, DH_AIA_SIGNATURE+4, 0, 50h, 55h
	jne	@@1
	mov	ax, word ptr es:[bx+DH_NEXT]
	mov	word ptr [si+DH_NEXT], ax
	mov	ax, word ptr es:[bx+DH_NEXT+2]
	mov	word ptr [si+DH_NEXT+2], ax
@@2:	pop	si
	pop	dx
	pop	bx
	pop	ax
	pop	ds
	pop	es
	ret

; HOOK_INT2F: INT 2Fh's vector saved and pointed at the driver's multiplex handler.
HOOK_INT2F:	push	es
	push	bx
	push	ds
	push	dx
	push	ax
	pushf
	cli
	mov	ax, DOS_GET_VECTOR*256+2Fh
	int	21h
	mov	ax, seg DRIVER_HEADER
	mov	ds, ax
	mov	word ptr ds:[SAVED_INT2F_VECTOR], bx
	mov	word ptr ds:[SAVED_INT2F_VECTOR+2], es
	mov	dx, offset INT2F_HOOK
	mov	ax, DOS_SET_VECTOR*256+2Fh
	int	21h
	popf
	pop	ax
	pop	dx
	pop	ds
	pop	bx
	pop	es
	ret

; 1 when the resident kernel answered through its device (a handle), 0 through INT 2Fh; 1 also
; unlinks the driver from the device chain
KDI_BY_DEVICE	equ	-2
; REMOVE_RESIDENT_KERNEL: the resident kernel removed (start's path when STARTUP_CHECKS returns
; FFFFh): asked for its DRIVER_ANSWER with subfunction 84h, through its device (an IOCTL write, then
; the handle closed) or through INT 2Fh FBA1h. If it could not give back its hooks (DA_ENTRY_OFF
; nonzero) message TM_CANNOT_REMOVE and a return. Else its DOS blocks freed (DA_KERNEL_SEG,
; DA_POOL_SEG, then the environment and the block of its PSP DA_ENTRY_SEG), its device taken out of
; the chain when it was found that way (UNLINK_DRIVER_DEVICE), message TM_REMOVED unless QUIET, and
; the program ended with code 0.
REMOVE_RESIDENT_KERNEL:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	es
	push	ds
	push	bp
	mov	bp, sp
	sub	sp, 2
	nosmart
	call	far ptr FIND_RESIDENT_KERNEL
	smart
	jae	@@1
	jmp	@@8
@@1:	cmp	bx, -1
	je	@@2
	mov	byte ptr [bp+KDI_BY_DEVICE], 1
	push	cs
	pop	ds
	mov	al, 3
	mov	cx, 0Ch
	mov	dx, offset RESIDENT_REPLY
	mov	si, dx
	mov	byte ptr [si], 84h
	mov	ah, DOS_IOCTL
	int	21h
	mov	ah, DOS_CLOSE
	int	21h
	jmp	@@3
@@2:	mov	byte ptr [bp+KDI_BY_DEVICE], 0
	push	cs
	pop	es
	mov	di, offset RESIDENT_REPLY
	mov	bx, 84h
	mov	ax, 0FBA1h
	int	2Fh
	push	es
	pop	ds
	mov	si, di
@@3:	cmp	word ptr [si+DA_ENTRY_OFF], 0
	jne	@@9
	mov	ax, word ptr [si+DA_KERNEL_SEG]
	cmp	ax, 0
	je	@@4
	mov	es, ax
	mov	ah, DOS_FREE
	int	21h
@@4:	mov	ax, word ptr [si+DA_POOL_SEG]
	cmp	ax, 0
	je	@@5
	mov	es, ax
	mov	ah, DOS_FREE
	int	21h
@@5:	mov	es, word ptr [si+DA_ENTRY_SEG]
	cmp	byte ptr [bp+KDI_BY_DEVICE], 0
	je	@@6
	call	UNLINK_DRIVER_DEVICE
@@6:	push	es
	mov	es, word ptr es:[PSP_ENVIRONMENT]
	mov	ah, DOS_FREE
	int	21h
	pop	es
	mov	ah, DOS_FREE
	int	21h
	cmp	byte ptr cs:CFG_QUIET, 0
	jne	@@7
	TRACE	TM_REMOVED
@@7:	mov	al, 0
	mov	ah, DOS_EXIT
	int	21h
@@8:	mov	sp, bp
	pop	bp
	pop	ds
	pop	es
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@9:	TRACE	TM_CANNOT_REMOVE
	jmp	@@8

; FIND_NUL_DEVICE: BX = the NUL device header, found in DOS's list of lists.
FIND_NUL_DEVICE:	push	cx
	push	di
	mov	ah, DOS_GET_LISTS
	int	21h
	mov	di, bx
	mov	cx, 1000h
	mov	al, 4Eh
@@1:	repne scasb
	cmp	byte ptr es:[di], 55h
	jne	@@1
	cmp	byte ptr es:[di+1], 4Ch
	jne	@@1
	mov	bx, di
	sub	bx, 0Bh
	pop	di
	pop	cx
	ret

; FIRST_CALL: where the driver's far entry (DRV_START:0, M0) first leads: EXIT_CLEANUP_FLAG set and
; STARTUP_CHECKS run with AX 2 (it is the driver's start-up: the Vcache check, \CONFIG.286 and the
; command line, read with CONFIG_KEYWORDS). On success (AX 0) the entry's pointer (ENTRY_PTR) is
; made DRIVER_HEADER:SVC_ENTRY and the call goes on there; else AX is returned.
FIRST_CALL:	push	ax
	push	ds
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	byte ptr ds:[EXIT_CLEANUP_FLAG], 1
	mov	ax, 2
	call	STARTUP_CHECKS
	cmp	ax, 0
	jne	@@1
	jmp	@@3
@@1:	cmp	ax, 0FFFFh
	jne	@@2
	jmp	short @@2
	jmp	@@3	; (not reached)
@@2:	pop	ds
	add	sp, 2
	retf
@@3:	mov	word ptr cs:ENTRY_PTR, offset SVC_ENTRY
	mov	word ptr cs:ENTRY_PTR+2, seg DRIVER_HEADER
	pop	ds
	pop	ax
	jmp	dword ptr cs:ENTRY_PTR
	db	0
; the environment variable M2's STARTUP_CHECKS looks for: the file it names is read in place of
; \CONFIG.286
AIA_ENV_NAME	db	'AIA=', 0
; the far pointer SVC_DATA_AREA returns (the parameter block the keywords' fields are in)
CFG_DATA_PTR	dd	0
CMDLINE_SEG	dw	0	; the PSP whose command tail is read (DOS function 62h)
CMDLINE_POS	dw	0	; the offset of the next character of the tail (from 81h)
CMDLINE_LEFT	dw	0	; the characters of the tail still to read
CFG_TOKEN	db	0	; the reader's state: 0, 0Ah, FEh, FFh (inferred: the kind of the last token)
CFG_MODE	db	0	; the AL STARTUP_CHECKS was called with (2 from FIRST_CALL)
CFG_IDTR	db	6 dup (0)	; SIDT's limit and base; its last byte the base's top (CFG_IDTR+5)
	db	0, 0
; the QUIET setting (the parameter block's 91h); the start-up banner is not shown when set
CFG_QUIET	db	0
CFG_CHAR	db	0	; the character just read ('#' starts a comment)
CFG_LINE	db	0C7h dup (0), '$'	; a line buffer printed by DOS function 9 (inferred)
CFG_LINE_2	db	0C8h dup (0), '$'	; another
; The words of \CONFIG.286 and of the command line, then CONFIG_OPTIONS, a CONFIG_OPTION for each in
; the same order; the reader is in STARTUP_CHECKS (M2). A word can be shortened as long as it stays
; the only one that fits.
KW_CHARACTERISTICS	db	'CHARACTERISTICS', 0
KW_CONFIG	db	'CONFIG', 0
KW_DEBUG	db	'DEBUG', 0
KW_DEVICE	db	'DEVICE', 0
KW_ENVSIZE	db	'ENVSIZE', 0
KW_EXPWINDOWS	db	'EXPWINDOWS', 0
KW_HELP	db	'HELP', 0
KW_HIGHKERNEL	db	'HIGHKERNEL', 0
KW_IGNOREINTS	db	'IGNOREINTS', 0
KW_KERNEL	db	'KERNEL', 0
KW_KILOS	db	'KILOS', 0
KW_LDTSIZE	db	'LDTSIZE', 0
KW_LOADLOW	db	'LOADLOW', 0
KW_LOWALLOCATE	db	'LOWALLOCATE', 0
KW_LOWRESERVE	db	'LOWRESERVE', 0
KW_MEGS	db	'MEGS', 0
KW_PRGALLOWSINT68	db	'PRGALLOWSINT68', 0
KW_PS2	db	'PS2', 0
KW_PSPSWITCH	db	'PSPSWITCH', 0
KW_REENABLEA20	db	'REENABLEA20', 0
KW_REMOVE	db	'REMOVE', 0
KW_RKERNEL	db	'RKERNEL', 0
KW_STARTKILO	db	'STARTKILO', 0
KW_STARTMEG	db	'STARTMEG', 0
KW_TRACE	db	'TRACE', 0
KW_X87	db	'X87', 0
KW_QUIET	db	'QUIET', 0
OPTION	macro	word, kind, field, shown
	dw	offset word
	db	kind
	dw	field
	db	shown
	endm
CONFIG_OPTIONS	label	byte
	OPTION	KW_CHARACTERISTICS, OPT_MACHINE, 0, 0
	OPTION	KW_CONFIG, OPT_FILE, 0, 0
	OPTION	KW_DEBUG, OPT_HEX, PB_DEBUG, 0
	OPTION	KW_DEVICE, OPT_FLAG, PB_DEVICE, 0
	OPTION	KW_ENVSIZE, OPT_OBSOLETE, 0, 0
	OPTION	KW_EXPWINDOWS, OPT_FLAG, PB_EXPWINDOWS, 0
	OPTION	KW_HELP, OPT_HELP, 0, 0
	OPTION	KW_HIGHKERNEL, OPT_FLAG, PB_LOAD_HIGH, SHOWN
	OPTION	KW_IGNOREINTS, OPT_FLAG, PB_IGNOREINTS, 0
	OPTION	KW_KERNEL, OPT_OBSOLETE, 0, 0
	OPTION	KW_KILOS, OPT_KILOBYTES, PB_POOL_SIZE, SHOWN
	OPTION	KW_LDTSIZE, OPT_DECIMAL, PB_LDT_SIZE, 0
	OPTION	KW_LOADLOW, OPT_FLAG, PB_CONV_POOL, 0
	OPTION	KW_LOWALLOCATE, OPT_DECIMAL, PB_LOW_MEM_KB, 0
	OPTION	KW_LOWRESERVE, OPT_DECIMAL, PB_LOW_MEM_LEAVE, 0
	OPTION	KW_MEGS, OPT_MEGABYTES, PB_POOL_SIZE, 0
	OPTION	KW_PRGALLOWSINT68, OPT_FLAG, PB_ALLOW_INT68, 0
	OPTION	KW_PS2, OPT_OBSOLETE, 0, 0
	OPTION	KW_PSPSWITCH, OPT_FLAG, PB_PSPSWITCH, 0
	OPTION	KW_REENABLEA20, OPT_OBSOLETE, 0, 0
	OPTION	KW_REMOVE, OPT_REMOVE, 0, 0
	OPTION	KW_RKERNEL, OPT_OBSOLETE, 0, 0
	OPTION	KW_STARTKILO, OPT_KILOBYTES, PB_POOL_BASE, SHOWN
	OPTION	KW_STARTMEG, OPT_MEGABYTES, PB_POOL_BASE, 0
	OPTION	KW_TRACE, OPT_HEX, PB_TRACE, 0
	OPTION	KW_X87, OPT_OBSOLETE, 0, 0
	OPTION	KW_QUIET, OPT_FLAG, PB_QUIET, 0
CONFIG_OPTIONS_END	label	byte	; M2's STARTUP_CHECKS compares against it
DRV_START	ends
	end	start
