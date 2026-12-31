; td286: seg110
; td286 bc30: seg117
; td286l: 01F9
; td286l part: 0000-0D46
; td286l bc30: 020C
; td286l bc30 part: 0000-0D46
; td286l opts: /ml /dTD286L
; AIKERNEL.ASM: the stubs through which a real-mode program asks A.I. Architects' kernel for its services, with the code
; that finds a resident kernel or loads the one that is bound to the program's own file. The module is A.I. Architects',
; not Borland's. The loaders of Borland C++ 2.0's protected-mode compiler and linker have a later version of it, with
; two more requests (../../xloader/src/bccx/M3B.ASM); TKERNEL.EXE's driver has its counterpart
; (../../tkernel/src/driver/M2.ASM). The labels are those of these two sources where the code is the same, and the
; names of the requests are TKERNEL's.
;
; TD286.EXE has the module twice, with the same bytes but for the addresses (proved: this source gives both). TD286L,
; the real-mode program in front of the protected-mode image, is the one that needs it: paragraph 01F9h there, the
; lines `td286l:`. The other copy lies in the protected-mode image, segment 110, and nothing there uses it (measured:
; no far call from another segment enters it, and neither of its selectors is in an instruction or a datum outside
; it). Read, not run: it could not work there, because it is real-mode code. It adds paragraphs to DS
; (READ_EXE_IMAGE), takes segments from the PSP and from an EXE header, and gives the kernel far addresses for real
; mode. Inferred: it came in with the library of the kernel's makers that both programs were linked with.
;
; Inferred as well: every name, since the program has no symbols; the macros FATAL and KERNEL_STUB, from 14 messages and
; 32 stubs that are the same bytes each time; and that the entries with an underscore were meant for C.
;
; The assembler. Turbo Assembler 1.01 gives the segment's bytes from this source (proved). Turbo Assembler 2.51 gives
; them only with NOSMART around the three far calls inside the segment, which it otherwise turns into PUSH CS and a
; near call (proved). A forward JMP without SHORT is a short jump and a NOP, as an assembler with one pass makes it.
; So the bytes say "one pass, far calls left far". Microsoft's assembler of that time is said to work so, too; it was
; not tried, and whose assembler it was is not known.

	locals

; the far entries for C
	public	_KERNEL_SET_SEARCH, _KERNEL_FIND, _KERNEL_START, _KERNEL_DATA_AREA, _KERNEL_VERSION
	public	_KERNEL_PACKET_SIZE, _KERNEL_EXEC, _KERNEL_READ_DESCRIPTOR, _KERNEL_RUN_TASK
	public	_KERNEL_STEP_TASK, _KERNEL_REQUEST_08, _KERNEL_READ_MAPPED, _KERNEL_WRITE_MAPPED
	public	_KERNEL_GET_VALUE_2, _KERNEL_SET_VALUE_2, _KERNEL_GET_VALUE, _KERNEL_SET_VALUE
	public	_KERNEL_GET_GDT_ALIAS, _KERNEL_GET_LAST_ERROR, _KERNEL_CHECK_HANDLE
	public	_KERNEL_SELECTOR_TO_LINEAR, _KERNEL_SELECTOR_TO_LINEAR_JUMP, _KERNEL_READ_LINEAR
	public	_KERNEL_WRITE_LINEAR, _KERNEL_SET_INT16_HOOK, _KERNEL_OPEN_SLOT, _KERNEL_GET_CLIENT_TSS
	public	_KERNEL_CLOSE_SLOT, _KERNEL_QUEUE_PENDING, _KERNEL_SET_CALLBACK, _KERNEL_CALL_PM_CALLBACK
	public	_KERNEL_SET_RETRIES, _KERNEL_NAME_ADD, _KERNEL_NAME_SET_VALUE, _KERNEL_NAME_GET_VALUE
	public	_KERNEL_NAME_ADD_2

; DOS's functions (INT 21h, AH) that the module calls
DOS_PRINT	equ	9
DOS_SET_DATE	equ	2Bh
DOS_OPEN	equ	3Dh
DOS_CLOSE	equ	3Eh
DOS_READ	equ	3Fh
DOS_SEEK	equ	42h
DOS_IOCTL	equ	44h
IOCTL_WRITE	equ	3		; its subfunction: control data written to a device
DOS_ALLOC	equ	48h
DOS_FREE	equ	49h
DOS_EXIT	equ	4Ch
DOS_GET_PSP	equ	62h

NO_HANDLE	equ	-1		; KERNEL_HANDLE when no file is open
PSP_ENVIRONMENT	equ	2Ch		; a PSP: the environment's segment
EXE_SIGNATURE	equ	5A4Dh		; "MZ"
BIND_MARK	equ	4941h		; "AI": the binder's record in the program's own file

; how a resident kernel is asked for its far entry
QUERY_CX	equ	4149h		; "AI" and "A?": the date of QUERY_KERNEL_RESIDENT
QUERY_DX	equ	413Fh
MULTIPLEX_DEVICES	equ	0A1FFh	; INT 2Fh's functions, by the bit of KERNEL_SEARCH that allows each
MULTIPLEX_AIA_OS	equ	0A1FEh
ASK_ENTRY	equ	82h		; what a device, or INT 2Fh in BX, is asked for
ANSWER_IA	equ	4149h		; the answer begins "IABH"
ANSWER_BH	equ	4842h

; KERNEL_SEARCH: where FIND_KERNEL looks for a resident kernel
SEARCH_AIA_OS	equ	1		; INT 2Fh's function A1FEh and the device AIA_OS
SEARCH_DEVICES	equ	2		; INT 2Fh's function A1FFh and the devices EMMXXXX0 and HUMMINGB

; the kernel's data area, which the request SF_DATA_AREA gives a pointer to; LOAD_KERNEL fills in where the
; kernel overlay is
KI_START_IP	equ	13h	; the overlay's entry
KI_START_CS	equ	15h
KI_LOAD_SEG	equ	17h	; the segment it is loaded at
KI_IMAGE_PARAS	equ	19h	; its size in paragraphs
KI_FILE_HANDLE	equ	1Bh	; the open file and the overlay's place in it, given when
KI_OVERLAY_POS	equ	1Dh	; KI_READS_OVERLAY is set
KI_READS_OVERLAY	equ	35h	; nonzero: the kernel reads the overlay itself (it is given the
			; handle and this module forgets it); zero: LOAD_KERNEL reads it

ERROR_NO_KERNEL_FOUND	equ	0Bh	; what _KERNEL_START returns when there is no kernel

; the kernel's requests, by their numbers in AX at its far entry. The names are those of TKERNEL.EXE's driver,
; whose table of services has them in this order; it has no service for 7, 8 and 18h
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
SF_SET_DOS_ENTRIES	equ	0FFFFh	; not in the table: the far routines for DOS's memory functions

; DOS_ALLOC_FAR, DOS_FREE_FAR: INT 21h as a far routine: what SET_DOS_ENTRIES gives the kernel for
; DOS's functions to allocate and to free memory. The six bytes are a piece of their own in the segment,
; on a paragraph like the rest: in the protected-mode image the piece lies behind the rest, and in
; TD286L, the real-mode program in front of the image, before it (measured: the same bytes in the
; other order, with the filling up to the paragraph between them). Inferred: they were two modules, or
; two segments of one, and the order is the linker's; here the symbol TD286L chooses it.
DOS_ENTRIES	macro
DOS_ALLOC_FAR:	int	21h
	retf
DOS_FREE_FAR:	int	21h
	retf
	endm
PIECE_FILLING	equ	10		; bytes from the six of DOS_ENTRIES up to the next paragraph

AIKERNEL_TEXT	segment para public 'CODE'
	assume	cs:AIKERNEL_TEXT
ifdef TD286L
	DOS_ENTRIES
	db	PIECE_FILLING dup (0)
endif


; KERNEL_STATE: the kernel stubs' state, the kernel's far entry, and the buffers for finding
; and loading the kernel. TKERNEL.EXE's driver has the same block, and the names are its names
; where it has them.
KERNEL_STATE	label	byte
KERNEL_UNLOCATED	db	0FFh	; FFh until a kernel is found, resident or bound to the program
KERNEL_NOT_RESIDENT	db	0FFh	; FFh unless a resident kernel answered (then it is not loaded)
KERNEL_SEARCH	dw	0FFFFh	; how FIND_KERNEL looks: SEARCH_AIA_OS, SEARCH_DEVICES
	db	8 dup (0)
; TD286L reads this one, to free the kernel's memory when it ends and leaves the program behind (freeKernel() in
; real/TD286L.C): so it has a name for C, too
	public	_KERNEL_SEG_BOUND
_KERNEL_SEG_BOUND	label	word
KERNEL_SEG_BOUND	dw	0	; the bound kernel's load segment (never read here)
KERNEL_SEG_LOADED	dw	0	; the loaded overlay's segment (never read here)
	db	4 dup (0)
OWN_EXE_HEADER	db	8 dup (0)	; the program's own EXE header (24h bytes)
OWN_HDR_PARAGRAPHS	dw	0	; its size in paragraphs
	db	1Ah dup (0)
OVERLAY_BYTES_LEFT	dd	0	; bytes still to read of the EXE that is loaded (the image or the overlay)
OVERLAY_IMAGE_SIZE	dd	0	; its load image size, from its EXE header
RELOC_BUFFER	dd	0	; a relocation read from the file
KERNEL_RELOC_BASE	dw	0	; the segment the relocations are moved by
KERNEL_BLOCK_SEG	dw	0FFFFh	; the DOS block kept for the overlay,
KERNEL_BLOCK_PARAS	dw	0	; its size in paragraphs,
KERNEL_KEEP_BLOCK	db	0	; and set while it is kept
KERNEL_FAR_ENTRY	dd	0	; the kernel's entry, which the stubs call: a resident kernel's
			; answer, or the start of the loaded image
KERNEL_START_IP	dw	0	; the overlay's entry, from its EXE header
KERNEL_START_CS	dw	0
KERNEL_FILE_POS	dd	0	; where LOAD_EXE_AT last sought
BIND_RECORD	label	byte	; the binder's record, from the program's own EXE header (10h bytes):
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
KHDR_IP	dw	0
KHDR_CS	dw	0
KHDR_RELOC_OFFSET	dw	0	; where the relocations are
	db	0Ah dup (0)
KERNEL_EXTRA_PARAS	dw	0	; paragraphs added to the image's size
KERNEL_LOAD_SEG	dw	0	; the segment the overlay is loaded at
KERNEL_IMAGE_PARAS	dw	0	; the image's size in paragraphs
OWN_PATH	dd	0	; the program's own path (after its environment)
KERNEL_HANDLE	dw	NO_HANDLE	; the open file's handle
EMM_DEVICE	db	'EMMXXXX0', 0	; the devices a resident kernel answers on
HB_DEVICE	db	'HUMMINGB', 0
AIA_DEVICE	db	'AIA_OS  ', 0	; the name of the driver's own device header
IOCTL_BUFFER	db	8 dup (0)	; the answer to ASK_ENTRY: "IABH" and the kernel's far entry

; FATAL: the program ended with a message, which lies in the code behind a jump over it. Its two places are made
; with EQU, not as labels: a label would end the reach of the @@ labels around the macro
FATAL	macro	text
	local	message, shown
	push	cs
	pop	ds
	jmp	shown
message	equ	$
	db	text, '$'
shown	equ	$
	mov	dx, offset message
	jmp	FATAL_MESSAGE
	endm

; FIND_KERNEL: a resident kernel (the driver of TKERNEL.EXE's kind) looked for, as far as
; KERNEL_SEARCH allows. QUERY_KERNEL_RESIDENT is called first and its answer dropped. Then INT 2Fh
; is asked twice (ASK_MULTIPLEX), and the devices EMMXXXX0, HUMMINGB and AIA_OS are asked in turn
; (ASK_DEVICE). An answer that starts "IABH" is the driver's: its far entry is taken from the
; answer's third and fourth words into KERNEL_FAR_ENTRY, KERNEL_UNLOCATED and KERNEL_NOT_RESIDENT
; are cleared, and carry ends the search. Every device opened here is closed.
FIND_KERNEL:	push	dx
	push	ds
	call	QUERY_KERNEL_RESIDENT
	push	cs
	pop	ds
	test	word ptr cs:KERNEL_SEARCH, SEARCH_DEVICES
	je	@@1
	mov	ax, MULTIPLEX_DEVICES
	call	ASK_MULTIPLEX
	jb	@@5
@@1:	test	word ptr cs:KERNEL_SEARCH, SEARCH_AIA_OS
	je	@@2
	mov	ax, MULTIPLEX_AIA_OS
	call	ASK_MULTIPLEX
	jb	@@5
@@2:	test	word ptr cs:KERNEL_SEARCH, SEARCH_DEVICES
	je	@@3
	mov	dx, offset EMM_DEVICE
	call	ASK_DEVICE
	jb	@@5
@@3:	test	word ptr cs:KERNEL_SEARCH, SEARCH_DEVICES
	je	@@4
	mov	dx, offset HB_DEVICE
	call	ASK_DEVICE
	jb	@@5
@@4:	test	word ptr cs:KERNEL_SEARCH, SEARCH_AIA_OS
	je	@@5
	mov	dx, offset AIA_DEVICE
	call	ASK_DEVICE
	jb	@@5
@@5:	pop	ds
	pop	dx
	ret

; ASK_DEVICE: the device with the name at DS:DX opened and asked for the kernel's entry by an IOCTL
; write of ASK_ENTRY (the result of the call is not checked, and the buffer is not cleared
; first), then closed. Carry when it answered as the kernel's driver.
ASK_DEVICE:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	xor	ax, ax
	mov	ah, DOS_OPEN
	int	21h
	jae	@@1
	jmp	@@4
@@1:	mov	bx, ax
	mov	al, IOCTL_WRITE
	mov	cx, 8
	mov	dx, offset IOCTL_BUFFER
	mov	si, dx
	mov	byte ptr [si], ASK_ENTRY
	mov	ah, DOS_IOCTL
	int	21h
	mov	cx, 0
	mov	ax, word ptr ds:IOCTL_BUFFER
	cmp	ax, ANSWER_IA
	jne	@@2
	mov	ax, word ptr ds:IOCTL_BUFFER+2
	cmp	ax, ANSWER_BH
	jne	@@2
	mov	ax, word ptr ds:IOCTL_BUFFER+4
	mov	word ptr ds:KERNEL_FAR_ENTRY, ax
	mov	ax, word ptr ds:IOCTL_BUFFER+6
	mov	word ptr ds:KERNEL_FAR_ENTRY+2, ax
	mov	byte ptr cs:KERNEL_UNLOCATED, 0
	mov	byte ptr cs:KERNEL_NOT_RESIDENT, 0
	mov	cx, 0FFFFh
@@2:	mov	ah, DOS_CLOSE
	int	21h
	cmp	cx, 0
	jne	@@3
	jmp	short @@4
@@3:	stc
	jmp	short @@5
@@4:	clc
@@5:	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

; ASK_MULTIPLEX: INT 2Fh with the function in AX asked for the kernel's entry, the answer wanted at
; ES:DI. Carry when the kernel's driver answered.
ASK_MULTIPLEX:	push	bx
	push	es
	push	di
	mov	word ptr ds:IOCTL_BUFFER, 0
	mov	word ptr ds:IOCTL_BUFFER+2, 0
	mov	bx, ASK_ENTRY
	push	cs
	pop	es
	mov	di, offset IOCTL_BUFFER
	int	2Fh
	jae	@@2
@@1:	clc
	jmp	short @@3
@@2:	cmp	word ptr ds:IOCTL_BUFFER, ANSWER_IA
	jne	@@1
	cmp	word ptr ds:IOCTL_BUFFER+2, ANSWER_BH
	jne	@@1
	mov	ax, word ptr ds:IOCTL_BUFFER+4
	mov	word ptr ds:KERNEL_FAR_ENTRY, ax
	mov	ax, word ptr ds:IOCTL_BUFFER+6
	mov	word ptr ds:KERNEL_FAR_ENTRY+2, ax
	mov	byte ptr cs:KERNEL_UNLOCATED, 0
	mov	byte ptr cs:KERNEL_NOT_RESIDENT, 0
	stc
@@3:	pop	di
	pop	es
	pop	bx
	ret

; ENSURE_KERNEL_LOADED: the kernel image bound into the program's own file loaded (called by the
; stubs while KERNEL_UNLOCATED is set): carry when the file has no usable bind record
; (FIND_KERNEL_FILE); else LOAD_KERNEL_IMAGE, its load segment kept in KERNEL_SEG_BOUND, carry
; clear.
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
LOAD_EXE_AT:	push	es
	push	ds
	push	si
	mov	word ptr ds:KERNEL_FILE_POS, bx
	mov	word ptr ds:KERNEL_FILE_POS+2, ax
	mov	cx, ax
	mov	dx, bx
	mov	bx, word ptr ds:KERNEL_HANDLE
	xor	al, al
	mov	ah, DOS_SEEK
	int	21h
	jae	@@1
	FATAL	'seek error'
@@1:	mov	cx, 24h
	mov	dx, offset KERNEL_HEADER
	mov	ah, DOS_READ
	int	21h
	jae	@@2
	FATAL	'Failed reading header'
@@2:	mov	ax, word ptr ds:KHDR_SIGNATURE
	cmp	ax, EXE_SIGNATURE
	je	@@3
	FATAL	'Not an exe file signature'
@@3:	call	LOAD_EXE_IMAGE
	mov	ax, word ptr ds:KHDR_CS
	add	ax, word ptr ds:KERNEL_LOAD_SEG
	mov	bx, word ptr ds:KHDR_IP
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

; LOAD_EXE_IMAGE: the image of the EXE whose header is in KHDR_* loaded: a DOS block taken for
; it (the kept one, KERNEL_BLOCK_SEG, when KERNEL_KEEP_BLOCK is set and its size is the same; else
; allocated through DOS_ALLOC_FAR and DOS_FREE_FAR), the image read into it, then its relocations
; applied. Errors end the program. TKERNEL's LOAD_EXE_IMAGE is the same code, but it calls DOS
; directly.
LOAD_EXE_IMAGE:	call	TAKE_EXE_BLOCK
	call	READ_EXE_IMAGE
	call	RELOCATE_EXE_IMAGE
	ret

; EXE_IMAGE_SIZE: AX:BX = the bytes of the image, from the header's pages, last page and header
; paragraphs.
EXE_IMAGE_SIZE:	mov	bx, word ptr ds:KHDR_HEADER_PARAS
	mov	al, 4
	call	SHIFT_LEFT_32
	push	ax
	push	bx
	mov	bx, word ptr ds:KHDR_PAGES
	cmp	word ptr ds:KHDR_LAST_PAGE, 0
	jne	@@1
	mov	al, 9
	call	SHIFT_LEFT_32
	jmp	@@2
@@1:	dec	bx
	mov	al, 9
	call	SHIFT_LEFT_32
	add	bx, word ptr ds:KHDR_LAST_PAGE
	adc	ax, 0
@@2:	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	ret

; TAKE_EXE_BLOCK: the image's size kept in OVERLAY_IMAGE_SIZE, its paragraphs with the minimum
; allocation in KERNEL_IMAGE_PARAS, and a DOS block for them made KERNEL_LOAD_SEG and
; KERNEL_RELOC_BASE: the kept one when it has the same size, else a new one.
TAKE_EXE_BLOCK:	push	es
	call	EXE_IMAGE_SIZE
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
	jne	@@1
	jmp	@@4
@@1:	mov	ax, word ptr ds:KERNEL_BLOCK_PARAS
	cmp	ax, 0
	jne	@@2
	jmp	@@4
@@2:	sub	ax, bx
	jne	@@3
	mov	ax, word ptr ds:KERNEL_BLOCK_SEG
	jmp	@@5
	jmp	@@4	; (not reached)
@@3:	mov	ax, word ptr ds:KERNEL_BLOCK_SEG
	mov	es, ax
	mov	ah, DOS_FREE
	call	far ptr DOS_FREE_FAR
	jae	@@4
	FATAL	'Problem releasing memory'
@@4:	mov	ah, DOS_ALLOC
	call	far ptr DOS_ALLOC_FAR
	jae	@@5
	FATAL	'Insufficient memory to load overlay'
@@5:	cmp	byte ptr ds:KERNEL_KEEP_BLOCK, 0
	je	@@6
	mov	word ptr ds:KERNEL_BLOCK_SEG, ax
	mov	word ptr ds:KERNEL_BLOCK_PARAS, cx
@@6:	mov	word ptr ds:KERNEL_LOAD_SEG, ax
	mov	word ptr ds:KERNEL_RELOC_BASE, ax
	pop	es
	ret

; READ_EXE_IMAGE: the image read to the block in pieces of 2000h bytes.
READ_EXE_IMAGE:	push	ds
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
	mov	ah, DOS_SEEK
	int	21h
	jae	@@1
	FATAL	'Cannot load kernel overlay'
@@1:	mov	ax, word ptr ds:KERNEL_LOAD_SEG
	mov	ds, ax
	mov	bx, word ptr cs:OVERLAY_IMAGE_SIZE
	mov	ax, word ptr cs:OVERLAY_IMAGE_SIZE+2
	mov	word ptr cs:OVERLAY_BYTES_LEFT, bx
	mov	word ptr cs:OVERLAY_BYTES_LEFT+2, ax
@@2:	mov	bx, word ptr cs:OVERLAY_BYTES_LEFT
	mov	ax, word ptr cs:OVERLAY_BYTES_LEFT+2
	push	ax
	push	bx
	mov	bx, 2000h
	xor	ax, ax
	pop	dx
	pop	cx
	cmp	cx, ax
	jne	@@3
	cmp	dx, bx
	jae	@@4
	mov	bx, dx
	jmp	short @@4
@@3:	ja	@@4
	mov	ax, cx
	mov	bx, dx
@@4:	xor	cx, cx
	mov	cx, bx
	mov	bx, word ptr cs:KERNEL_HANDLE
	xor	dx, dx
	mov	ah, DOS_READ
	int	21h
	jae	@@5
	FATAL	'Cannot read kernel overlay'
@@5:	cmp	ax, cx
	je	@@6
	FATAL	'Error reading kernel overlay'
@@6:	mov	bx, cx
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
	je	@@7
	jmp	@@2
@@7:	pop	ds
	ret

; RELOCATE_EXE_IMAGE: each relocation read from the file (the seek to them is not checked) and the
; word it names moved by KERNEL_RELOC_BASE.
RELOCATE_EXE_IMAGE:	mov	bx, word ptr ds:KERNEL_FILE_POS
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
	mov	ah, DOS_SEEK
	int	21h
@@1:	mov	dx, word ptr ds:KHDR_RELOC_COUNT
	cmp	dx, 0
	jne	@@2
	ret
@@2:	xor	cx, cx
	mov	cx, 1
	cmp	dx, cx
	jge	@@3
	mov	cx, dx
@@3:	sub	word ptr ds:KHDR_RELOC_COUNT, cx
	shl	cx, 1
	shl	cx, 1
	mov	dx, offset RELOC_BUFFER
	mov	bx, word ptr ds:KERNEL_HANDLE
	mov	ah, DOS_READ
	int	21h
	jae	@@4
	FATAL	'Error reading relocation data'
@@4:	cmp	ax, cx
	jge	@@5
	FATAL	'Error reading relocation data'
@@5:	shr	cx, 1
	shr	cx, 1
	xor	bx, bx
	mov	dx, word ptr ds:KERNEL_RELOC_BASE
@@6:	mov	si, word ptr ds:[bx+RELOC_BUFFER]
	mov	ax, word ptr ds:[bx+RELOC_BUFFER+2]
	add	ax, dx
	mov	es, ax
	add	word ptr es:[si], dx
	add	bx, 4
	sub	cx, 1
	jne	@@6
	jmp	@@1

; LOAD_KERNEL: the kernel overlay bound into the program's own file loaded: the file opened if it
; is not (OPEN_KERNEL), and the kernel's data area asked for (_KERNEL_DATA_AREA). When its
; KI_READS_OVERLAY byte is 0 the overlay at BIND_KERNEL_POS is loaded (LOAD_KERNEL_OVERLAY) and its
; start, load segment and paragraphs are put in KI_START_IP/CS, KI_LOAD_SEG and KI_IMAGE_PARAS and
; in KERNEL_START_IP/CS and KERNEL_SEG_LOADED, and the file is closed; else the open handle and
; BIND_KERNEL_POS are put in KI_FILE_HANDLE and KI_OVERLAY_POS for the overlay to be read later,
; and KERNEL_HANDLE is forgotten. As TKERNEL's LOAD_KERNEL.
LOAD_KERNEL:	push	ds
	push	es
	push	si
	push	cs
	pop	ds
	cmp	word ptr ds:KERNEL_HANDLE, NO_HANDLE
	jne	@@1
	call	OPEN_KERNEL
@@1:
	call	far ptr _KERNEL_DATA_AREA
	mov	si, ax
	mov	es, dx
	cmp	byte ptr es:[si+KI_READS_OVERLAY], 0
	jne	@@2
	call	LOAD_KERNEL_OVERLAY
	call	CLOSE_KERNEL
	jmp	@@3
@@2:	mov	ax, word ptr ds:KERNEL_HANDLE
	mov	word ptr es:[si+KI_FILE_HANDLE], ax
	mov	bx, word ptr ds:BIND_KERNEL_POS
	mov	ax, word ptr ds:BIND_KERNEL_POS+2
	mov	word ptr es:[si+KI_OVERLAY_POS], bx
	mov	word ptr es:[si+KI_OVERLAY_POS+2], ax
	mov	word ptr ds:KERNEL_HANDLE, NO_HANDLE
@@3:	pop	si
	pop	es
	pop	ds
	ret

; LOAD_KERNEL_OVERLAY: the overlay loaded into a block that is kept, and the data area ES:SI told
; where it is.
LOAD_KERNEL_OVERLAY:	mov	bx, word ptr ds:BIND_KERNEL_POS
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
READ_BIND_RECORD:	mov	dx, offset OWN_EXE_HEADER
	mov	cx, 24h
	mov	bx, word ptr ds:KERNEL_HANDLE
	mov	ah, DOS_READ
	int	21h
	jae	@@1
	jmp	@@7
@@1:	mov	bx, dx
	mov	ax, word ptr [bx]
	cmp	ax, EXE_SIGNATURE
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
	mov	ah, DOS_SEEK
	int	21h
	jae	@@4
	jmp	@@7
@@4:	mov	cx, 10h
	mov	dx, offset BIND_RECORD
	mov	ah, DOS_READ
	int	21h
	jae	@@5
	jmp	@@7
@@5:	cmp	word ptr ds:BIND_SIGNATURE, BIND_MARK
	je	@@6
	jmp	@@7
@@6:	mov	ax, 0
	jmp	@@8
@@7:	mov	ax, 0FFFFh
@@8:	ret

; LOAD_KERNEL_IMAGE: the kernel image at BIND_IMAGE_POS in the program's own file loaded
; (LOAD_EXE_AT, its block not kept); KERNEL_FAR_ENTRY set to its start segment (KHDR_CS moved by
; the load segment) with offset 0, and KERNEL_UNLOCATED cleared.
LOAD_KERNEL_IMAGE:	mov	word ptr ds:KERNEL_EXTRA_PARAS, 0
	mov	bx, word ptr ds:BIND_IMAGE_POS
	mov	ax, word ptr ds:BIND_IMAGE_POS+2
	call	LOAD_EXE_AT
	xor	bx, bx
	mov	word ptr ds:KERNEL_FAR_ENTRY, bx
	mov	word ptr ds:KERNEL_FAR_ENTRY+2, ax
	mov	byte ptr ds:KERNEL_UNLOCATED, 0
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
; with both a kernel position and an image position (the high words not FFFFh); else the file
; closed and AX FFFFh.
; bug (read, not run): the pop es at the end of OPEN_BOUND_FILE has no push and takes the return
; address of the call to it, so its ret returns straight to OPEN_OWN_FILE's caller with a code
; offset in ES. Harmless: OPEN_OWN_FILE would only have returned. TKERNEL's driver has the same.
OPEN_OWN_FILE:	call	PROGRAM_PATH
	mov	word ptr ds:OWN_PATH, bx
	mov	word ptr ds:OWN_PATH+2, ax
	call	OPEN_BOUND_FILE
	ret
OPEN_BOUND_FILE:	mov	bx, word ptr ds:OWN_PATH
	mov	ax, word ptr ds:OWN_PATH+2
	push	ds
	mov	ds, ax
	mov	dx, bx
	xor	al, al
	mov	ah, DOS_OPEN
	int	21h
	pop	ds
	jae	@@1
	mov	ax, 0FFFFh
	jmp	@@7
@@1:	mov	word ptr ds:KERNEL_HANDLE, ax
	mov	bx, ax
	call	READ_BIND_RECORD
	cmp	ax, 0FFFFh
	jne	@@2
	jmp	@@5
@@2:	mov	bx, word ptr ds:BIND_KERNEL_POS
	mov	ax, word ptr ds:BIND_KERNEL_POS+2
	cmp	ax, 0FFFFh
	jne	@@3
	jmp	@@5
@@3:	mov	bx, word ptr ds:BIND_IMAGE_POS
	mov	ax, word ptr ds:BIND_IMAGE_POS+2
	cmp	ax, 0FFFFh
	jne	@@4
	jmp	@@5
@@4:	jmp	@@6
@@5:	mov	bx, word ptr ds:KERNEL_HANDLE
	mov	ah, DOS_CLOSE
	int	21h
	mov	ax, 0FFFFh
	jmp	@@7
@@6:	mov	ax, word ptr ds:KERNEL_HANDLE
@@7:	pop	es
	ret

; QUERY_KERNEL_RESIDENT: the resident kernel's INT 21h hook asked: DOS's function to set the date
; with a date that cannot be, CX = "AI" and DX = "A?". The answer is not used: every register is restored
; and both branches go on.
QUERY_KERNEL_RESIDENT:	push	ax
	push	bx
	push	cx
	push	dx
	mov	cx, QUERY_CX
	mov	dx, QUERY_DX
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
OPEN_KERNEL:	mov	bx, word ptr ds:OWN_PATH
	mov	ax, word ptr ds:OWN_PATH+2
	push	ds
	mov	ds, ax
	mov	dx, bx
	xor	al, al
	mov	ah, DOS_OPEN
	int	21h
	jae	@@1
	FATAL	'Cannot open kernel'
@@1:	pop	ds
	mov	word ptr ds:KERNEL_HANDLE, ax
	ret

; CLOSE_KERNEL: the kernel file closed ("Error closing file").
CLOSE_KERNEL:	mov	bx, word ptr ds:KERNEL_HANDLE
	cmp	bx, NO_HANDLE
	je	@@2
	mov	ah, DOS_CLOSE
	int	21h
	jae	@@1
	FATAL	'Error closing file'
@@1:	mov	word ptr ds:KERNEL_HANDLE, NO_HANDLE
@@2:	ret

; UPPER_CASE: the CX bytes at DS:SI made upper case. Nothing here calls it.
UPPER_CASE:	push	si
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

; ERROR_NO_KERNEL: the program ended, because a stub found no kernel.
ERROR_NO_KERNEL:	FATAL	'OS/x86: Cannot find operating system kernel'

; _KERNEL_SET_SEARCH: KERNEL_SEARCH set from the argument (a far C routine).
_KERNEL_SET_SEARCH:	push	bp
	mov	bp, sp
	mov	ax, word ptr [bp+6]
	mov	word ptr cs:KERNEL_SEARCH, ax
	pop	bp
	retf

; _KERNEL_FIND: KERNEL_SEARCH set from the argument and the kernel looked for again (FIND_KERNEL);
; AX 1 when one was found (a far C routine).
_KERNEL_FIND:	push	bp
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

; _KERNEL_START: the kernel found and loaded if need be (FIND_KERNEL, then the bound image,
; ENSURE_KERNEL_LOADED; AX is ERROR_NO_KERNEL_FOUND when there is none), then started. A resident
; kernel needs only SET_DOS_ENTRIES, and AX is 0; else LOAD_KERNEL loads the overlay, and the
; kernel's far entry is jumped to with the request SF_INIT, so the kernel returns to the caller.
; A far C routine, as the stubs are.
_KERNEL_START:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0
	je	@@1
	call	FIND_KERNEL
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0
	je	@@1
	call	ENSURE_KERNEL_LOADED
	jae	@@1
	mov	ax, ERROR_NO_KERNEL_FOUND
	retf
@@1:	cmp	byte ptr cs:KERNEL_NOT_RESIDENT, 0
	jne	@@2
	call	SET_DOS_ENTRIES
	mov	ax, 0
	retf
@@2:	call	LOAD_KERNEL
	call	SET_DOS_ENTRIES
	mov	ax, SF_INIT
	jmp	dword ptr cs:KERNEL_FAR_ENTRY

; SET_DOS_ENTRIES: the kernel told the far routines through which it shall call DOS for memory:
; DOS_ALLOC_FAR (BX:SI) and DOS_FREE_FAR (CX:DI).
SET_DOS_ENTRIES:	mov	bx, AIKERNEL_TEXT
	mov	cx, AIKERNEL_TEXT
	mov	si, offset DOS_ALLOC_FAR
	mov	di, offset DOS_FREE_FAR
	mov	ax, SF_SET_DOS_ENTRIES
	call	dword ptr cs:KERNEL_FAR_ENTRY
	ret

; The request stubs: far entries with the caller's arguments on the stack as C pushes them. Each
; finds and loads the kernel if that has not been done, then jumps to the kernel's far entry with
; the number of its request in AX; the kernel returns to the caller.
; _KERNEL_DATA_AREA gives DX:AX 0 when no kernel is found, because LOAD_KERNEL calls it; the others
; then end the program.
_KERNEL_DATA_AREA:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0
	je	@@1
	call	FIND_KERNEL
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0
	je	@@1
	call	ENSURE_KERNEL_LOADED
	jae	@@1
	xor	dx, dx
	xor	ax, ax
	retf
@@1:	mov	ax, SF_DATA_AREA
	jmp	dword ptr cs:KERNEL_FAR_ENTRY

; KERNEL_STUB: a stub for the request SERVICE
KERNEL_STUB	macro	service
	local	located
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0
	je	located
	call	FIND_KERNEL
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0
	je	located
	call	ENSURE_KERNEL_LOADED
	jae	located
	call	ERROR_NO_KERNEL
located:	mov	ax, service
	jmp	dword ptr cs:KERNEL_FAR_ENTRY
	endm

_KERNEL_VERSION:	KERNEL_STUB	SF_VERSION
_KERNEL_PACKET_SIZE:	KERNEL_STUB	SF_PACKET_SIZE
_KERNEL_EXEC:	KERNEL_STUB	SF_EXEC
_KERNEL_READ_DESCRIPTOR:	KERNEL_STUB	SF_READ_DESCRIPTOR
_KERNEL_RUN_TASK:	KERNEL_STUB	SF_RUN_TASK
_KERNEL_STEP_TASK:	KERNEL_STUB	SF_STEP_TASK
_KERNEL_REQUEST_08:	KERNEL_STUB	8		; TKERNEL's driver has no such service
_KERNEL_READ_MAPPED:	KERNEL_STUB	SF_READ_MAPPED
_KERNEL_WRITE_MAPPED:	KERNEL_STUB	SF_WRITE_MAPPED
_KERNEL_GET_VALUE_2:	KERNEL_STUB	SF_GET_VALUE_2
_KERNEL_SET_VALUE_2:	KERNEL_STUB	SF_SET_VALUE_2
_KERNEL_GET_VALUE:	KERNEL_STUB	SF_GET_VALUE
_KERNEL_SET_VALUE:	KERNEL_STUB	SF_SET_VALUE
_KERNEL_GET_GDT_ALIAS:	KERNEL_STUB	SF_GET_GDT_ALIAS
_KERNEL_GET_LAST_ERROR:	KERNEL_STUB	SF_GET_LAST_ERROR
_KERNEL_CHECK_HANDLE:	KERNEL_STUB	SF_CHECK_HANDLE
_KERNEL_SELECTOR_TO_LINEAR:	KERNEL_STUB	SF_SELECTOR_TO_LINEAR
_KERNEL_SELECTOR_TO_LINEAR_JUMP:	KERNEL_STUB	SF_SELECTOR_TO_LINEAR_JUMP
_KERNEL_READ_LINEAR:	KERNEL_STUB	SF_READ_LINEAR
_KERNEL_WRITE_LINEAR:	KERNEL_STUB	SF_WRITE_LINEAR
_KERNEL_SET_INT16_HOOK:	KERNEL_STUB	SF_SET_INT16_HOOK
_KERNEL_OPEN_SLOT:	KERNEL_STUB	SF_OPEN_SLOT
_KERNEL_GET_CLIENT_TSS:	KERNEL_STUB	SF_GET_CLIENT_TSS
_KERNEL_CLOSE_SLOT:	KERNEL_STUB	SF_CLOSE_SLOT
_KERNEL_QUEUE_PENDING:	KERNEL_STUB	SF_QUEUE_PENDING
_KERNEL_SET_CALLBACK:	KERNEL_STUB	SF_SET_CALLBACK
_KERNEL_CALL_PM_CALLBACK:	KERNEL_STUB	SF_CALL_PM_CALLBACK
_KERNEL_SET_RETRIES:	KERNEL_STUB	SF_SET_RETRIES
_KERNEL_NAME_ADD:	KERNEL_STUB	SF_NAME_ADD
_KERNEL_NAME_SET_VALUE:	KERNEL_STUB	SF_NAME_SET_VALUE
_KERNEL_NAME_GET_VALUE:	KERNEL_STUB	SF_NAME_GET_VALUE
_KERNEL_NAME_ADD_2:	KERNEL_STUB	SF_NAME_ADD_2

; SHIFT_RIGHT_32: AX:BX shifted right by CL, only the low word kept: BX gets it, AX is cleared (CX
; is changed).
SHIFT_RIGHT_32:	mov	ch, cl
	shr	bx, cl
	mov	cl, 10h
	sub	cl, ch
	shl	ax, cl
	or	bx, ax
	xor	ax, ax
	ret

; SHIFT_LEFT_32: BX shifted left by AL into AX:BX (AX's value at entry is not used).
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

ifndef TD286L
	db	PIECE_FILLING dup (0)	; up to the paragraph of the next piece
	DOS_ENTRIES
endif
AIKERNEL_TEXT	ends
	end
