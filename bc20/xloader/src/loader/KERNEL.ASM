; KERNEL.ASM: finds the DOS extender TKERNEL.EXE, loads it when it is bound into the program's own file (it is not, in the three
; programs here), starts it, and calls its functions.  TKERNEL.EXE's driver has nearly the same code, in
; ../../../tkernel/src/driver/M2.ASM.
	.286p
	LOCALS
	PUBLIC	_KERNEL_START, _KERNEL_DATA_AREA
	PUBLIC	_KERNEL_EXEC, _KERNEL_RUN_TASK, _KERNEL_GET_LAST_ERROR, _KERNEL_CHECK_HANDLE
	PUBLIC	_KERNEL_READ_LINEAR, _KERNEL_WRITE_LINEAR, _KERNEL_SET_MODE, _KERNEL_GET_MODE
	EXTRN	programPrefix:BYTE		; PROGRAM.ASM

; the kernel's functions, in AX, as SVC_TABLE in TKERNEL.EXE's driver has them.  7, 8 and 18h do nothing there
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

PREFIX_PARAGRAPHS	equ	10h
PSP_ENVIRONMENT	equ	2Ch	; a PSP: the environment's segment
; what _KERNEL_DATA_AREA returns a pointer to (MAIN.C's struct kernel_info); LOAD_KERNEL fills in
; where the kernel overlay is
KI_START_IP	equ	13h	; the overlay's entry
KI_START_CS	equ	15h
KI_LOAD_SEG	equ	17h	; the segment it is loaded at
KI_IMAGE_PARAS	equ	19h	; its size in paragraphs
KI_FILE_HANDLE	equ	1Bh	; the open file and the overlay's place in it, given when
KI_OVERLAY_POS	equ	1Dh	; KI_READS_OVERLAY is set
KI_READS_OVERLAY	equ	35h	; nonzero: the kernel reads the overlay itself (it is given the
			; handle and the loader forgets it); zero: LOAD_KERNEL reads it

KERNEL_TEXT	segment para public 'CODE'
	assume	cs:KERNEL_TEXT

; the kernel routines' state, the kernel's far entry, and the buffers for finding
; and loading the kernel. TKERNEL.EXE's driver has the same block (KERNEL_LINK in
; ../../../tkernel/src/driver/M2.ASM), and the names here are that file's.
KERNEL_STATE	label	byte
KERNEL_UNLOCATED	db	0FFh	; FFh until a kernel is found, resident or bound to the program
KERNEL_NOT_RESIDENT	db	0FFh	; FFh unless a resident kernel answered (then it is not loaded)
KERNEL_SEARCH	dw	0FFFFh	; how FIND_KERNEL looks: bit 0 INT 2Fh and AIA_OS, bit 1 the devices
	db	8 dup (0)
KERNEL_SEG_BOUND	dw	0	; the bound kernel's load segment (never read here)
KERNEL_SEG_LOADED	dw	0	; the loaded overlay's segment (never read here)
	db	4 dup (0)
OWN_EXE_HEADER	db	8 dup (0)	; the program's own EXE header (24h bytes)
OWN_HDR_PARAGRAPHS	dw	0	; its size in paragraphs
	db	1Ah dup (0)
OVERLAY_BYTES_LEFT	dd	0	; the overlay's bytes still to read
OVERLAY_IMAGE_SIZE	dd	0	; the overlay's load image size, from its EXE header
RELOC_BUFFER	dd	0	; a relocation read from the file
KERNEL_RELOC_BASE	dw	0	; the segment the relocations are moved by
KERNEL_BLOCK_SEG	dw	0FFFFh	; the DOS block kept for the overlay,
KERNEL_BLOCK_PARAS	dw	0	; its size in paragraphs,
KERNEL_KEEP_BLOCK	db	0	; and set while it is kept
KERNEL_FAR_ENTRY	dd	0	; the kernel's entry, which the routines below call: FIND_KERNEL takes it from a resident kernel's answer, LOAD_KERNEL_IMAGE sets it to the image's start segment:0
KERNEL_START_IP	dw	0	; the overlay's entry, from its EXE header
KERNEL_START_CS	dw	0	; 51h
KERNEL_FILE_POS	dd	0	; where LOAD_EXE_AT last sought
BIND_RECORD	label	byte	; the bind record after the program's own image (10h bytes):
BIND_SIGNATURE	dw	0, 0	; "AI"
BIND_KERNEL_POS	dd	0	; the kernel overlay's EXE header in the file, FFFFxxxx for none
BIND_IMAGE_POS	dd	0	; the kernel image's EXE header in the file
	db	4 dup (0)
KERNEL_HEADER	label	byte	; the EXE header LOAD_EXE_AT reads (24h bytes)
KHDR_SIGNATURE	dw	0	; "MZ"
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
EMM_DEVICE	db	'EMMXXXX0', 0	; the devices a resident kernel answers on
HB_DEVICE	db	'HUMMINGB', 0	; 0A0h
AIA_DEVICE	db	'AIA_OS  ', 0	; the name of the driver's own device header (TKERNEL's DRIVER_SIGNATURES)
IOCTL_BUFFER	db	8 dup (0)	; the answer to subfunction 82h: 4149h, 4842h ("IABH") and the kernel's far entry (SVC_ENTRY)

; FIND_KERNEL: a resident kernel (TKERNEL.EXE's driver) looked for, as far as KERNEL_SEARCH
; allows. QUERY_KERNEL_RESIDENT is called first and its answer dropped. Then INT 2Fh AX FBA1h, BX 82h (@@11); then the devices EMMXXXX0 and HUMMINGB (bit 1)
; and AIA_OS (bit 0) opened in turn and given an IOCTL write (4403h) of subfunction 82h (@@5;
; its result is not checked, and the buffer is not cleared first). An answer that starts "IABH"
; (4149h, 4842h) is the driver's: its far entry, SVC_ENTRY, is taken from the answer's third and
; fourth words into KERNEL_FAR_ENTRY, KERNEL_UNLOCATED and KERNEL_NOT_RESIDENT are cleared, and
; carry is set (in @@5 and @@11) to end the search. Unlike TKERNEL's FIND_RESIDENT_KERNEL, which
; asks subfunction 81h and may leave its device open, every device opened here is closed.
FIND_KERNEL:
	push	dx
	push	ds
	call	QUERY_KERNEL_RESIDENT
	push	cs
	pop	ds
	test	word ptr cs:KERNEL_SEARCH, 1
	je	@@1
	mov	ax, 0FBA1h
	call	@@11
	jb	@@4
@@1:	test	word ptr cs:KERNEL_SEARCH, 2
	je	@@2
	mov	dx, offset EMM_DEVICE
	call	@@5
	jb	@@4
@@2:	test	word ptr cs:KERNEL_SEARCH, 2
	je	@@3
	mov	dx, offset HB_DEVICE
	call	@@5
	jb	@@4
@@3:	test	word ptr cs:KERNEL_SEARCH, 1
	je	@@4
	mov	dx, offset AIA_DEVICE
	call	@@5
	jb	@@4
@@4:	pop	ds
	pop	dx
	ret
@@5:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	xor	ax, ax
	mov	ah, 3Dh
	int	21h
	jae	@@6
	jmp	@@9
@@6:	mov	bx, ax
	mov	al, 3
	mov	cx, 8
	mov	dx, offset IOCTL_BUFFER
	mov	si, dx
	mov	byte ptr [si], 82h
	mov	ah, 44h
	int	21h
	mov	cx, 0
	mov	ax, word ptr ds:IOCTL_BUFFER
	cmp	ax, 4149h
	jne	@@7
	mov	ax, word ptr ds:IOCTL_BUFFER+2
	cmp	ax, 4842h
	jne	@@7
	mov	ax, word ptr ds:IOCTL_BUFFER+4
	mov	word ptr ds:KERNEL_FAR_ENTRY, ax
	mov	ax, word ptr ds:IOCTL_BUFFER+6
	mov	word ptr ds:KERNEL_FAR_ENTRY+2, ax
	mov	byte ptr cs:KERNEL_UNLOCATED, 0
	mov	byte ptr cs:KERNEL_NOT_RESIDENT, 0
	mov	cx, 0FFFFh
@@7:	mov	ah, 3Eh
	int	21h
	cmp	cx, 0
	jne	@@8
	jmp	short @@9
@@8:	stc
	jmp	short @@10
@@9:	clc
@@10:	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@11:	push	bx
	push	es
	push	di
	mov	word ptr ds:IOCTL_BUFFER, 0
	mov	word ptr ds:IOCTL_BUFFER+2, 0
	mov	bx, 82h
	push	cs
	pop	es
	mov	di, offset IOCTL_BUFFER
	int	2Fh
	jae	@@13
@@12:	clc
	jmp	short @@14
@@13:	cmp	word ptr ds:IOCTL_BUFFER, 4149h
	jne	@@12
	cmp	word ptr ds:IOCTL_BUFFER+2, 4842h
	jne	@@12
	mov	ax, word ptr ds:IOCTL_BUFFER+4
	mov	word ptr ds:KERNEL_FAR_ENTRY, ax
	mov	ax, word ptr ds:IOCTL_BUFFER+6
	mov	word ptr ds:KERNEL_FAR_ENTRY+2, ax
	mov	byte ptr cs:KERNEL_UNLOCATED, 0
	mov	byte ptr cs:KERNEL_NOT_RESIDENT, 0
	stc
@@14:	pop	di
	pop	es
	pop	bx
	ret

; ENSURE_KERNEL_LOADED: the kernel image bound into the program's own file loaded (called by
; the routines below while KERNEL_UNLOCATED is set): carry when the file has no usable bind record
; (FIND_KERNEL_FILE); else LOAD_KERNEL_IMAGE, its load segment kept in KERNEL_SEG_BOUND, carry
; clear.
ENSURE_KERNEL_LOADED:
	push	ds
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
	mov	ax, word ptr ds:KERNEL_LOAD_SEG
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
; signature"). The same code as TKERNEL's LOAD_EXE_AT.
LOAD_EXE_AT:
	push	es
	push	ds
	push	si
	mov	word ptr ds:KERNEL_FILE_POS, bx
	mov	word ptr ds:KERNEL_FILE_POS+2, ax
	mov	cx, ax
	mov	dx, bx
	mov	bx, word ptr ds:KERNEL_HANDLE
	xor	al, al
	mov	ah, 42h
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
	mov	dx, offset KERNEL_HEADER
	mov	ah, 3Fh
	int	21h
	jae	@@4
	push	cs
	pop	ds
	jmp	@@3
MSG_FAILED_READING_HEADER	equ	$
	db	'Failed reading header$'
@@3:	mov	dx, offset MSG_FAILED_READING_HEADER
	jmp	FATAL_MESSAGE
@@4:	mov	ax, word ptr ds:KHDR_SIGNATURE
	cmp	ax, 5A4Dh
	je	@@6
	push	cs
	pop	ds
	jmp	@@5
MSG_NOT_AN_EXE_FILE_SIGNATURE	equ	$
	db	'Not an exe file signature$'
@@5:	mov	dx, offset MSG_NOT_AN_EXE_FILE_SIGNATURE
	jmp	FATAL_MESSAGE
@@6:	call	LOAD_EXE_IMAGE
	mov	ax, word ptr ds:KHDR_CS
	add	ax, word ptr ds:KERNEL_LOAD_SEG
	mov	bx, word ptr ds:KHDR_IP
	pop	si
	pop	ds
	pop	es
	ret

; FATAL_MESSAGE: the "$"-ended message DX printed, and the program ended.
FATAL_MESSAGE:
	mov	ah, 9
	int	21h
	mov	ah, 4Ch
	int	21h
	hlt

; LOAD_EXE_IMAGE: the image of the EXE whose header is in KHDR_* loaded: its size (and
; KHDR_MIN_ALLOC) in KERNEL_IMAGE_PARAS; a DOS block for it (the kept one, KERNEL_BLOCK_SEG, when
; KERNEL_KEEP_BLOCK is set and its size is the same; else allocated through DOS_ALLOC_HOOK and
; DOS_FREE_HOOK), made KERNEL_LOAD_SEG and KERNEL_RELOC_BASE; the image read into it in pieces
; of 2000h bytes; then its relocations applied, one read each (the seek to them not checked).
; Errors end the program. TKERNEL's LOAD_EXE_IMAGE is the same code, but it calls DOS directly
; and also stores a new block's segment in its KERNEL_ENTRY.
LOAD_EXE_IMAGE:
	call	@@4
	call	@@13
	call	@@24
	ret
@@1:	mov	bx, word ptr ds:KHDR_HEADER_PARAS
	mov	al, 4
	call	SHIFT_LEFT_32
	push	ax
	push	bx
	mov	bx, word ptr ds:KHDR_PAGES
	cmp	word ptr ds:KHDR_LAST_PAGE, 0
	jne	@@2
	mov	al, 9
	call	SHIFT_LEFT_32
	jmp	@@3
@@2:	dec	bx
	mov	al, 9
	call	SHIFT_LEFT_32
	add	bx, word ptr ds:KHDR_LAST_PAGE
	adc	ax, 0
@@3:	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	ret
@@4:	push	es
	call	@@1
	mov	word ptr ds:OVERLAY_IMAGE_SIZE, bx
	mov	word ptr ds:OVERLAY_IMAGE_SIZE+2, ax
	push	ax
	push	bx
	mov	bx, word ptr ds:KHDR_MIN_ALLOC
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
	mov	word ptr ds:KERNEL_IMAGE_PARAS, bx
	add	bx, word ptr ds:KERNEL_EXTRA_PARAS
	mov	cx, bx
	cmp	byte ptr ds:KERNEL_KEEP_BLOCK, 0
	jne	@@5
	jmp	@@9
@@5:	mov	ax, word ptr ds:KERNEL_BLOCK_PARAS
	cmp	ax, 0
	jne	@@6
	jmp	@@9
@@6:	sub	ax, bx
	jne	@@7
	mov	ax, word ptr ds:KERNEL_BLOCK_SEG
	jmp	@@11
	jmp	@@9	; (not reached)
@@7:	mov	ax, word ptr ds:KERNEL_BLOCK_SEG
	mov	es, ax
	mov	ah, 49h
	nosmart
	call	far ptr DOS_FREE_HOOK
	smart
	jae	@@9
	push	cs
	pop	ds
	jmp	@@8
MSG_PROBLEM_RELEASING_MEMORY	equ	$
	db	'Problem releasing memory$'
@@8:	mov	dx, offset MSG_PROBLEM_RELEASING_MEMORY
	jmp	FATAL_MESSAGE
@@9:	mov	ah, 48h
	nosmart
	call	far ptr DOS_ALLOC_HOOK
	smart
	jae	@@11
	push	cs
	pop	ds
	jmp	@@10
MSG_NO_OVERLAY_MEMORY	equ	$
	db	'Insufficient memory to load overlay$'
@@10:	mov	dx, offset MSG_NO_OVERLAY_MEMORY
	jmp	FATAL_MESSAGE
@@11:	cmp	byte ptr ds:KERNEL_KEEP_BLOCK, 0
	je	@@12
	mov	word ptr ds:KERNEL_BLOCK_SEG, ax
	mov	word ptr ds:KERNEL_BLOCK_PARAS, cx
@@12:	mov	word ptr ds:KERNEL_LOAD_SEG, ax
	mov	word ptr ds:KERNEL_RELOC_BASE, ax
	pop	es
	ret
@@13:	push	ds
	mov	bx, word ptr ds:KERNEL_FILE_POS
	mov	ax, word ptr ds:KERNEL_FILE_POS+2
	push	ax
	push	bx
	mov	bx, word ptr ds:KHDR_HEADER_PARAS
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
	mov	bx, word ptr ds:KERNEL_HANDLE
	mov	ah, 42h
	int	21h
	jae	@@15
	push	cs
	pop	ds
	jmp	@@14
MSG_CANNOT_LOAD_OVERLAY	equ	$
	db	'Cannot load kernel overlay$'
@@14:	mov	dx, offset MSG_CANNOT_LOAD_OVERLAY
	jmp	FATAL_MESSAGE
@@15:	mov	ax, word ptr ds:KERNEL_LOAD_SEG
	mov	ds, ax
	mov	bx, word ptr cs:OVERLAY_IMAGE_SIZE
	mov	ax, word ptr cs:OVERLAY_IMAGE_SIZE+2
	mov	word ptr cs:OVERLAY_BYTES_LEFT, bx
	mov	word ptr cs:OVERLAY_BYTES_LEFT+2, ax
@@16:	mov	bx, word ptr cs:OVERLAY_BYTES_LEFT
	mov	ax, word ptr cs:OVERLAY_BYTES_LEFT+2
	push	ax
	push	bx
	mov	bx, 2000h
	xor	ax, ax
	pop	dx
	pop	cx
	cmp	cx, ax
	jne	@@17
	cmp	dx, bx
	jae	@@18
	mov	bx, dx
	jmp	short @@18
@@17:	ja	@@18
	mov	ax, cx
	mov	bx, dx
@@18:	xor	cx, cx
	mov	cx, bx
	mov	bx, word ptr cs:KERNEL_HANDLE
	xor	dx, dx
	mov	ah, 3Fh
	int	21h
	jae	@@20
	push	cs
	pop	ds
	jmp	@@19
MSG_CANNOT_READ_OVERLAY	equ	$
	db	'Cannot read kernel overlay$'
@@19:	mov	dx, offset MSG_CANNOT_READ_OVERLAY
	jmp	FATAL_MESSAGE
@@20:	cmp	ax, cx
	je	@@22
	push	cs
	pop	ds
	jmp	@@21
MSG_OVERLAY_READ_ERROR	equ	$
	db	'Error reading kernel overlay$'
@@21:	mov	dx, offset MSG_OVERLAY_READ_ERROR
	jmp	FATAL_MESSAGE
@@22:	mov	bx, cx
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
	je	@@23
	jmp	@@16
@@23:	pop	ds
	ret
@@24:	mov	bx, word ptr ds:KERNEL_FILE_POS
	mov	ax, word ptr ds:KERNEL_FILE_POS+2
	push	ax
	push	bx
	xor	ax, ax
	mov	bx, word ptr ds:KHDR_RELOC_OFFSET
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	mov	cx, ax
	mov	dx, bx
	mov	bx, word ptr ds:KERNEL_HANDLE
	xor	ax, ax
	mov	ah, 42h
	int	21h
@@25:	mov	dx, word ptr ds:KHDR_RELOC_COUNT
	cmp	dx, 0
	jne	@@26
	ret
@@26:	xor	cx, cx
	mov	cx, 1
	cmp	dx, cx
	jge	@@27
	mov	cx, dx
@@27:	sub	word ptr ds:KHDR_RELOC_COUNT, cx
	shl	cx, 1
	shl	cx, 1
	mov	dx, offset RELOC_BUFFER
	mov	bx, word ptr ds:KERNEL_HANDLE
	mov	ah, 3Fh
	int	21h
	jae	@@29
	push	cs
	pop	ds
	jmp	@@28
MSG_RELOC_READ_ERROR	equ	$
	db	'Error reading relocation data$'
@@28:	mov	dx, offset MSG_RELOC_READ_ERROR
	jmp	FATAL_MESSAGE
@@29:	cmp	ax, cx
	jge	@@31
	push	cs
	pop	ds
	jmp	@@30
MSG_RELOC_READ_ERROR_2	equ	$
	db	'Error reading relocation data$'
@@30:	mov	dx, offset MSG_RELOC_READ_ERROR_2
	jmp	FATAL_MESSAGE
@@31:	shr	cx, 1
	shr	cx, 1
	xor	bx, bx
	mov	dx, word ptr ds:KERNEL_RELOC_BASE
@@32:	mov	si, word ptr ds:[bx+RELOC_BUFFER]
	mov	ax, word ptr ds:[bx+RELOC_BUFFER+2]
	add	ax, dx
	mov	es, ax
	add	word ptr es:[si], dx
	add	bx, 4
	sub	cx, 1
	jne	@@32
	jmp	@@25

; LOAD_KERNEL: the kernel overlay bound into the program's own file loaded: the file opened if it
; is not (OPEN_KERNEL); the kernel_info block got by _KERNEL_DATA_AREA (function SF_DATA_AREA). When its
; KI_READS_OVERLAY byte is 0 the overlay at BIND_KERNEL_POS is loaded into a kept DOS block
; (LOAD_EXE_AT) and its start, load segment and paragraphs are put in KI_START_IP/CS,
; KI_LOAD_SEG and KI_IMAGE_PARAS and in KERNEL_START_IP/CS and KERNEL_SEG_LOADED, and the file is
; closed; else the open handle and BIND_KERNEL_POS are put in KI_FILE_HANDLE and KI_OVERLAY_POS
; for the overlay to be read later, and KERNEL_HANDLE is forgotten. As TKERNEL's LOAD_KERNEL.
LOAD_KERNEL:
	push	ds
	push	es
	push	si
	push	cs
	pop	ds
	cmp	word ptr ds:KERNEL_HANDLE, -1
	jne	@@1
	call	OPEN_KERNEL
@@1:	nosmart
	call	far ptr _KERNEL_DATA_AREA
	smart
	mov	si, ax
	mov	es, dx
	cmp	byte ptr es:[si+KI_READS_OVERLAY], 0
	jne	@@2
	call	@@4
	call	CLOSE_KERNEL
	jmp	@@3
@@2:	mov	ax, word ptr ds:KERNEL_HANDLE
	mov	word ptr es:[si+KI_FILE_HANDLE], ax
	mov	bx, word ptr ds:BIND_KERNEL_POS
	mov	ax, word ptr ds:BIND_KERNEL_POS+2
	mov	word ptr es:[si+KI_OVERLAY_POS], bx
	mov	word ptr es:[si+KI_OVERLAY_POS+2], ax
	mov	word ptr ds:KERNEL_HANDLE, 0FFFFh
@@3:	pop	si
	pop	es
	pop	ds
	ret
@@4:	mov	bx, word ptr ds:BIND_KERNEL_POS
	mov	ax, word ptr ds:BIND_KERNEL_POS+2
	mov	byte ptr cs:KERNEL_KEEP_BLOCK, 1
	call	LOAD_EXE_AT
	mov	byte ptr cs:KERNEL_KEEP_BLOCK, 0
	mov	word ptr ds:KERNEL_START_IP, bx
	mov	word ptr ds:KERNEL_START_CS, ax
	mov	word ptr es:[si+KI_START_IP], bx
	mov	word ptr es:[si+KI_START_CS], ax
	mov	ax, word ptr cs:KERNEL_LOAD_SEG
	mov	word ptr es:[si+KI_LOAD_SEG], ax
	mov	word ptr cs:KERNEL_SEG_LOADED, ax
	mov	ax, word ptr cs:KERNEL_IMAGE_PARAS
	mov	word ptr es:[si+KI_IMAGE_PARAS], ax
	ret

; READ_BIND_RECORD: the program's own EXE header read (OWN_EXE_HEADER, "MZ") and the binder's
; record 200h bytes before the header's end read into BIND_RECORD (10h bytes: "AI",
; BIND_KERNEL_POS, BIND_IMAGE_POS); AX 0 when it is there, FFFFh when not (or on a DOS error).
READ_BIND_RECORD:
	mov	dx, offset OWN_EXE_HEADER
	mov	cx, 24h
	mov	bx, word ptr ds:KERNEL_HANDLE
	mov	ah, 3Fh
	int	21h
	jae	@@1
	jmp	@@7
@@1:	mov	bx, dx
	mov	ax, word ptr [bx]
	cmp	ax, 5A4Dh
	je	@@2
	jmp	@@7
@@2:	mov	bx, word ptr ds:OWN_HDR_PARAGRAPHS
	cmp	bx, 20h
	jg	@@3
	jmp	@@7
@@3:	sub	bx, 20h
	mov	al, 4
	call	SHIFT_LEFT_32
	mov	cx, ax
	mov	dx, bx
	xor	al, al
	mov	bx, word ptr ds:KERNEL_HANDLE
	mov	ah, 42h
	int	21h
	jae	@@4
	jmp	@@7
@@4:	mov	cx, 10h
	mov	dx, offset BIND_RECORD
	mov	ah, 3Fh
	int	21h
	jae	@@5
	jmp	@@7
@@5:	cmp	word ptr ds:BIND_SIGNATURE, 4941h
	je	@@6
	jmp	@@7
@@6:	mov	ax, 0
	jmp	@@8
@@7:	mov	ax, 0FFFFh
@@8:	ret

; LOAD_KERNEL_IMAGE: the kernel image at BIND_IMAGE_POS in the program's own file loaded
; (LOAD_EXE_AT, its block not kept); KERNEL_FAR_ENTRY set to its start segment (KHDR_CS moved by
; the load segment) with offset 0, and KERNEL_UNLOCATED cleared.
LOAD_KERNEL_IMAGE:
	mov	word ptr ds:KERNEL_EXTRA_PARAS, 0
	mov	bx, word ptr ds:BIND_IMAGE_POS
	mov	ax, word ptr ds:BIND_IMAGE_POS+2
	call	LOAD_EXE_AT
	xor	bx, bx
	mov	word ptr ds:KERNEL_FAR_ENTRY, bx
	mov	word ptr ds:KERNEL_FAR_ENTRY+2, ax
	mov	byte ptr ds:KERNEL_UNLOCATED, 0
	ret

; PROGRAM_PATH: AX:BX = the program's own path, after its environment.
PROGRAM_PATH:
	push	es
	mov	ah, 62h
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
; with both a kernel position and an image position (the high words not FFFFh); else the file
; closed and AX FFFFh (TKERNEL's version does not test BIND_IMAGE_POS). A harmless bug, as in
; TKERNEL: the pop es at its end has no push and takes the return address of call @@1, so the
; ret returns straight to the caller with ES a code offset.
OPEN_OWN_FILE:
	call	PROGRAM_PATH
	mov	word ptr ds:OWN_PATH, bx
	mov	word ptr ds:OWN_PATH+2, ax
	call	@@1
	ret
@@1:	mov	bx, word ptr ds:OWN_PATH
	mov	ax, word ptr ds:OWN_PATH+2
	push	ds
	mov	ds, ax
	mov	dx, bx
	xor	al, al
	mov	ah, 3Dh
	int	21h
	pop	ds
	jae	@@2
	mov	ax, 0FFFFh
	jmp	@@8
@@2:	mov	word ptr ds:KERNEL_HANDLE, ax
	mov	bx, ax
	call	READ_BIND_RECORD
	cmp	ax, 0FFFFh
	jne	@@3
	jmp	@@6
@@3:	mov	bx, word ptr ds:BIND_KERNEL_POS
	mov	ax, word ptr ds:BIND_KERNEL_POS+2
	cmp	ax, 0FFFFh
	jne	@@4
	jmp	@@6
@@4:	mov	bx, word ptr ds:BIND_IMAGE_POS
	mov	ax, word ptr ds:BIND_IMAGE_POS+2
	cmp	ax, 0FFFFh
	jne	@@5
	jmp	@@6
@@5:	jmp	@@7
@@6:	mov	bx, word ptr ds:KERNEL_HANDLE
	mov	ah, 3Eh
	int	21h
	mov	ax, 0FFFFh
	jmp	@@8
@@7:	mov	ax, word ptr ds:KERNEL_HANDLE
@@8:	pop	es
	ret

; QUERY_KERNEL_RESIDENT: the resident kernel's INT 21h hook asked (AH=2Bh with CX:DX = "AI?A");
; the answer is not used (every register is restored and both branches go on).
QUERY_KERNEL_RESIDENT:
	push	ax
	push	bx
	push	cx
	push	dx
	mov	cx, 4149h
	mov	dx, 413Fh
	mov	ah, 2Bh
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
FIND_KERNEL_FILE:
	call	QUERY_KERNEL_RESIDENT
	call	OPEN_OWN_FILE
	cmp	ax, 0FFFFh
	je	@@1
	clc
	ret
@@1:	stc
	ret

; OPEN_KERNEL: the kernel file opened ("Cannot open kernel").
OPEN_KERNEL:
	mov	bx, word ptr ds:OWN_PATH
	mov	ax, word ptr ds:OWN_PATH+2
	push	ds
	mov	ds, ax
	mov	dx, bx
	xor	al, al
	mov	ah, 3Dh
	int	21h
	jae	@@2
	push	cs
	pop	ds
	jmp	@@1
MSG_CANNOT_OPEN_KERNEL	equ	$
	db	'Cannot open kernel$'
@@1:	mov	dx, offset MSG_CANNOT_OPEN_KERNEL
	jmp	FATAL_MESSAGE
@@2:	pop	ds
	mov	word ptr ds:KERNEL_HANDLE, ax
	ret

; CLOSE_KERNEL: the kernel file closed ("Error closing file").
CLOSE_KERNEL:
	mov	bx, word ptr ds:KERNEL_HANDLE
	cmp	bx, -1
	je	@@3
	mov	ah, 3Eh
	int	21h
	jae	@@2
	push	cs
	pop	ds
	jmp	@@1
MSG_ERROR_CLOSING_FILE	equ	$
	db	'Error closing file$'
@@1:	mov	dx, offset MSG_ERROR_CLOSING_FILE
	jmp	FATAL_MESSAGE
@@2:	mov	word ptr ds:KERNEL_HANDLE, 0FFFFh
@@3:	ret

; UPPER_CASE: the CX bytes at DS:SI made upper case. Not called.
UPPER_CASE:
	push	si
	push	cx
	push	ax
	cld
@@1:	cmp	cx, 0
	jle	@@3
	mov	al, byte ptr [si]
	cmp	al, 61h
	jb	@@2
	cmp	al, 7Ah
	ja	@@2
	sub	al, 20h
@@2:	mov	byte ptr [si], al
	inc	si
	dec	cx
	jmp	short @@1
@@3:	pop	ax
	pop	cx
	pop	si
	ret

; ERROR_NO_KERNEL: "OS/x86: Cannot find operating system kernel".
ERROR_NO_KERNEL:
	push	cs
	pop	ds
	jmp	@@1
MSG_NO_OS_KERNEL	equ	$
	db	'OS/x86: Cannot find operating system kernel$'
@@1:	mov	dx, offset MSG_NO_OS_KERNEL
	jmp	FATAL_MESSAGE

; KERNEL_SET_SEARCH: KERNEL_SEARCH set from the argument (a far C routine). Not called.
KERNEL_SET_SEARCH:
	push	bp
	mov	bp, sp
	mov	ax, word ptr [bp+6]
	mov	word ptr cs:KERNEL_SEARCH, ax
	pop	bp
	retf

; KERNEL_FIND: KERNEL_SEARCH set from the argument and the kernel looked for again (FIND_KERNEL);
; AX 1 when one was found (a far C routine). Not called.
KERNEL_FIND:
	push	bp
	mov	bp, sp
	mov	ax, word ptr [bp+6]
	mov	word ptr cs:KERNEL_SEARCH, ax
	mov	byte ptr cs:KERNEL_UNLOCATED, 0FFh
	mov	byte ptr cs:KERNEL_NOT_RESIDENT, 0FFh
	call	FIND_KERNEL
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0
	jne	@@1
	mov	ax, 1
	jmp	short @@2
@@1:	mov	ax, 0
@@2:	pop	bp
	retf

; _KERNEL_START (C: KERNEL_START(int)): the kernel found and loaded if need be (FIND_KERNEL, then
; the bound image, ENSURE_KERNEL_LOADED; AX 0Bh is returned when none is found), then started.
; Its @@3 gives the kernel function FFFFh (SVC_SET_DOS_ENTRIES): the loader's DOS_ALLOC_HOOK (BX:SI)
; and DOS_FREE_HOOK (CX:DI) become the far routines the driver calls DOS through. A resident kernel
; (KERNEL_NOT_RESIDENT 0) needs only that, and AX is 0; else LOAD_KERNEL loads the overlay, and
; the kernel's far entry is jumped to with AX 0 (SVC_INIT; the C argument, 1 in MAIN.C, is where
; it expects its own, though it never uses it; TKERNEL's BIND_KERNEL calls it with 8000h and 2).
_KERNEL_START:
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0
	je	@@1
	call	FIND_KERNEL
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0
	je	@@1
	call	ENSURE_KERNEL_LOADED
	jae	@@1
	mov	ax, 0Bh
	retf
@@1:	cmp	byte ptr cs:KERNEL_NOT_RESIDENT, 0
	jne	@@2
	call	@@3
	mov	ax, 0
	retf
@@2:	call	LOAD_KERNEL
	call	@@3
	mov	ax, 0
	jmp	dword ptr cs:KERNEL_FAR_ENTRY
@@3:	mov	bx, KERNEL_TEXT
	mov	cx, KERNEL_TEXT
	mov	si, offset DOS_ALLOC_HOOK
	mov	di, offset DOS_FREE_HOOK
	mov	ax, 0FFFFh
	call	dword ptr cs:KERNEL_FAR_ENTRY
	ret

; The kernel's functions, for the loader: far routines that find or load the kernel if that has not been done, and go on, through
; KERNEL_FAR_ENTRY, to the function in their name (SVC_TABLE in ../../../tkernel/src/driver/M2.ASM, which has the same routines).
; KERNEL_DATA_AREA gives DX:AX 0 when there is no kernel; the others then end the program (ERROR_NO_KERNEL).  The ones with an
; underscore are called from C or from the other modules, the others from nowhere.
_KERNEL_DATA_AREA:
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0
	je	callDataArea
	call	FIND_KERNEL
; the kernel module's own routine begins here; it does not look for a resident kernel
KERNEL_DATA_AREA:
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0
	je	callDataArea
	call	ENSURE_KERNEL_LOADED
	jae	callDataArea
	xor	dx, dx
	xor	ax, ax
	retf
callDataArea:
	mov	ax, SF_DATA_AREA
	jmp	dword ptr cs:KERNEL_FAR_ENTRY

KERNEL_FUNCTION	macro	number
	local	located
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0
	je	located
	call	FIND_KERNEL
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0
	je	located
	call	ENSURE_KERNEL_LOADED
	jae	located
	call	ERROR_NO_KERNEL
located:
	mov	ax, number
	jmp	dword ptr cs:KERNEL_FAR_ENTRY
	endm

KERNEL_VERSION:	KERNEL_FUNCTION	SF_VERSION
KERNEL_PACKET_SIZE:	KERNEL_FUNCTION	SF_PACKET_SIZE
_KERNEL_EXEC:	KERNEL_FUNCTION	SF_EXEC
KERNEL_READ_DESCRIPTOR:	KERNEL_FUNCTION	SF_READ_DESCRIPTOR
_KERNEL_RUN_TASK:	KERNEL_FUNCTION	SF_RUN_TASK
KERNEL_STEP_TASK:	KERNEL_FUNCTION	SF_STEP_TASK
KERNEL_UNUSED:	KERNEL_FUNCTION	8
KERNEL_READ_MAPPED:	KERNEL_FUNCTION	SF_READ_MAPPED
KERNEL_WRITE_MAPPED:	KERNEL_FUNCTION	SF_WRITE_MAPPED
KERNEL_GET_VALUE_2:	KERNEL_FUNCTION	SF_GET_VALUE_2
KERNEL_SET_VALUE_2:	KERNEL_FUNCTION	SF_SET_VALUE_2
KERNEL_GET_VALUE:	KERNEL_FUNCTION	SF_GET_VALUE
KERNEL_SET_VALUE:	KERNEL_FUNCTION	SF_SET_VALUE
KERNEL_GET_GDT_ALIAS:	KERNEL_FUNCTION	SF_GET_GDT_ALIAS
_KERNEL_GET_LAST_ERROR:	KERNEL_FUNCTION	SF_GET_LAST_ERROR
_KERNEL_CHECK_HANDLE:	KERNEL_FUNCTION	SF_CHECK_HANDLE
KERNEL_SELECTOR_TO_LINEAR:	KERNEL_FUNCTION	SF_SELECTOR_TO_LINEAR
KERNEL_SELECTOR_TO_LINEAR_JUMP:	KERNEL_FUNCTION	SF_SELECTOR_TO_LINEAR_JUMP
_KERNEL_READ_LINEAR:	KERNEL_FUNCTION	SF_READ_LINEAR
_KERNEL_WRITE_LINEAR:	KERNEL_FUNCTION	SF_WRITE_LINEAR
KERNEL_SET_INT16_HOOK:	KERNEL_FUNCTION	SF_SET_INT16_HOOK
KERNEL_OPEN_SLOT:	KERNEL_FUNCTION	SF_OPEN_SLOT
KERNEL_GET_CLIENT_TSS:	KERNEL_FUNCTION	SF_GET_CLIENT_TSS
KERNEL_CLOSE_SLOT:	KERNEL_FUNCTION	SF_CLOSE_SLOT
KERNEL_QUEUE_PENDING:	KERNEL_FUNCTION	SF_QUEUE_PENDING
KERNEL_SET_CALLBACK:	KERNEL_FUNCTION	SF_SET_CALLBACK
KERNEL_CALL_PM_CALLBACK:	KERNEL_FUNCTION	SF_CALL_PM_CALLBACK
KERNEL_SET_RETRIES:	KERNEL_FUNCTION	SF_SET_RETRIES
KERNEL_NAME_ADD:	KERNEL_FUNCTION	SF_NAME_ADD
KERNEL_NAME_SET_VALUE:	KERNEL_FUNCTION	SF_NAME_SET_VALUE
KERNEL_NAME_GET_VALUE:	KERNEL_FUNCTION	SF_NAME_GET_VALUE
KERNEL_NAME_ADD_2:	KERNEL_FUNCTION	SF_NAME_ADD_2
_KERNEL_SET_MODE:	KERNEL_FUNCTION	SF_SET_MODE
_KERNEL_GET_MODE:	KERNEL_FUNCTION	SF_GET_MODE

; SHIFT_RIGHT_32, SHIFT_LEFT_32: 32-bit shifts.
; SHIFT_RIGHT_32: AX:BX shifted right by CL, only the low word kept: BX gets it, AX is cleared (CH
; is changed).
SHIFT_RIGHT_32:
	mov	ch, cl
	shr	bx, cl
	mov	cl, 10h
	sub	cl, ch
	shl	ax, cl
	or	bx, ax
	xor	ax, ax
	ret

; SHIFT_LEFT_32: BX shifted left by AL into AX:BX (AX's value at entry is not used).
SHIFT_LEFT_32:
	push	cx
	mov	cl, al
	mov	ch, al
	mov	ax, bx
	shl	bx, cl
	mov	cl, 10h
	sub	cl, ch
	shr	ax, cl
	pop	cx
	ret

	db	5 dup (0)	; nothing reads them
PREFIX_GIVEN	dw	0	; DOS_ALLOC_HOOK: PROGRAM_PREFIX has been given out

; DOS_ALLOC_HOOK, DOS_FREE_HOOK: the kernel allocates and frees DOS's memory through these. The first block of 10h paragraphs is for
; the task's prefix (SERVE_REAL_PSP in TKERNEL.EXE's driver). It does not come from DOS: it is PROGRAM_PREFIX in PROGRAM.ASM.
DOS_ALLOC_HOOK:
	cmp	word ptr cs:PREFIX_GIVEN, 0
	jne	@@1
	cmp	bx, PREFIX_PARAGRAPHS
	jne	@@1
	inc	word ptr cs:PREFIX_GIVEN
	mov	ax, seg programPrefix
	clc
	retf
@@1:	int	21h
	retf
DOS_FREE_HOOK:
	mov	ax, es
	cmp	ax, seg programPrefix
	mov	ah, 49h
	jne	@@1
	retf
@@1:	int	21h
	retf
KERNEL_TEXT	ends
	end
