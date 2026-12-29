; DPMILOAD.ASM: the DPMI Loader 1.000 of Borland C++ 2.0 (DPMILOAD.EXE). It runs under a
; DPMI host and loads a protected-mode program linked by TLINK /2 (BCCX, TLINKX), loading its
; segments on demand through the segment-not-present exception (exc0bhandler), and hooks
; INT 21h (to catch the program's exit) and INT 2Fh (AX=FB42h, the loader's API for the
; program). DPMILOAD.EXE keeps no symbols: the names are descriptive. Where Borland's own
; error messages name a routine ("DPMIALLOC:AllocateLDT", "DPMILDT:SaveSegmentInfo", ...),
; the routine carries that name; the others are read from what the code does.
;
; Each loaded module gets a block of its own (MODHDR): the 40h-byte NE header, the loader's
; fields from 40h, then from 80h one SEGENT per segment and the module's resident tables.
; The selectors of a segment that is not loaded yet hold, as their base, the far address of
; its SEGENT (SaveSegmentInfo), which is how exc0bhandler finds what to load.
;
; It refers to __SEGTABLE__, so TLINK writes the segment table (FBOV) into the program.
; The two far jumps at int2fhook and int21hook hold the old vectors, saved through a data
; alias of the code segment (INT2F_PREVIOUS, INT21_PREVIOUS).

	.286
	locals
	extrn	__SEGTABLE__:far

; The New Executable header, as in the file (NE_HEADER) and at the start of each module block.
NEHDR	struc
ne_magic	dw	0	; 'NE'
ne_ver	db	0
ne_rev	db	0
ne_enttab	dw	0	; entry table, from the NE header
ne_cbenttab	dw	0	; its length
ne_crc	dd	0
ne_flags	dw	0	; NF_LIBRARY
ne_autodata	dw	0
ne_heap	dw	0
ne_stack	dw	0	; stack size
ne_ip	dw	0	; entry point
ne_cs	dw	0	; its segment number, then its selector
ne_sp	dw	0	; initial stack
ne_ss	dw	0	; its segment number, then its selector
ne_cseg	dw	0	; segment count
ne_cmod	dw	0	; module reference count
ne_cbnrestab	dw	0	; nonresident name table length
ne_segtab	dw	0	; segment table, from the NE header
ne_rsrctab	dw	0	; resource table
ne_restab	dw	0	; resident name table
ne_modtab	dw	0	; module reference table
ne_imptab	dw	0	; imported name table
ne_nrestab	dd	0	; nonresident name table, from the start of the file
ne_cmovent	dw	0
ne_align	dw	0	; alignment shift
ne_cres	dw	0
ne_exetyp	db	0
ne_flagsothers	db	0
ne_pretthunks	dw	0
ne_psegrefbytes	dw	0
ne_swaparea	dw	0
ne_expver	dw	0
NEHDR	ends
NF_LIBRARY	equ	8000h	; ne_flags: a library (DLL)

; A module block: the NE header, the loader's fields, then the segment table (SEGENT) at 80h
; and the resident tables, read from the file in this order.
MODHDR	struc
mh_ne	db	40h dup (0)	; NEHDR
mh_loader_ds	dw	0	; the loader's data selector, for exc0bhandler
mh_init_done	db	0	; nonzero once the library's initialization ran
mh_module_number	dw	0	; MODULE_NUMBER when loaded: base of its module references
mh_loaded_count	db	0	; segments loaded (UNLOAD_SEGMENTS frees this many)
mh_reserved	dw	0	; set to 0, never read
mh_segtab	dw	0	; offset of the segment table (80h)
mh_rsrctab	dw	0	; offsets of the tables in the block
mh_restab	dw	0
mh_modtab	dw	0
mh_imptab	dw	0
mh_enttab	dw	0
mh_nrestab	dw	0
mh_file	dw	0	; DOS handle of the file, 0FFFFh when closed
mh_filename	db	40 dup (0)	; ASCIIZ
MODHDR	ends

; A segment-table entry in the file (8 bytes) ...
NESEG	struc
ns_sector	dw	0	; position, in alignment units
ns_length	dw	0	; bytes in the file
ns_flags	dw	0	; SF_
ns_minalloc	dw	0	; bytes to allocate
NESEG	ends
; ... and in a module block, with what the loader keeps for the segment (1Eh bytes).
SEGENT	struc
se_sector	dw	0
se_length	dw	0
se_flags	dw	0
se_minalloc	dw	0
se_thunk_sel	dw	0	; real-mode code: the selector a call faults through
se_code_sel	dw	0	; the selector a reference gets
se_data_sel	dw	0	; data alias (the same selector for a data segment)
se_linear_hi	dw	0	; DPMI block: linear address
se_linear_lo	dw	0
se_dos_sel	dw	0	; real-mode segment: DOS memory selector
se_rm_seg	dw	0	; and paragraph
se_handle_hi	dw	0	; DPMI block handle
se_handle_lo	dw	0
se_filepos_hi	dw	0	; position of the data in the file
se_filepos_lo	dw	0
SEGENT	ends
SF_DATA	equ	1	; segment flags: data segment
SF_REALMODE	equ	4	; runs in real mode, in DOS memory (inferred: allocated by DPMI 100h, called through PMtoRMCallTHUNK)
SF_PRELOAD	equ	40h	; load at start-up
SF_RELOCS	equ	100h	; relocation records follow the data

; A relocation record (NE format).
RELOC	struc
r_type	db	0	; what is patched: 3 = a far pointer, else a word
r_flags	db	0	; low 2 bits: 0 internal, 1 import by ordinal, 2 import by name, 3 OS fixup; 4 = additive
r_offset	dw	0	; where in the segment (the head of a chain unless additive)
r_index	dw	0	; segment number (0FFh: movable), module reference, or OS fixup number
r_value	dw	0	; offset, ordinal, or offset of the name in the imported name table
RELOC	ends

; The register structure of DPMI function 301h (call a real-mode far procedure).
RMCALL	struc
rm_edi	dd	0
rm_esi	dd	0
rm_ebp	dd	0
rm_reserved	dd	0
rm_ebx	dd	0
rm_edx	dd	0
rm_ecx	dd	0
rm_eax	dd	0
rm_flags	dw	0
rm_es	dw	0
rm_ds	dw	0
rm_fs	dw	0
rm_gs	dw	0
rm_ip	dw	0
rm_cs	dw	0
rm_sp	dw	0
rm_ss	dw	0
RMCALL	ends

; The DPMI exception frame, from exc0bhandler's bp.
EXC_ERRCODE	equ	6	; error code: the selector
EXC_IP	equ	8	; the faulting CS:IP
EXC_CS	equ	0Ah
EXC_FLAGS	equ	0Ch
EXC_SP	equ	0Eh	; the faulting SS:SP
EXC_SS	equ	10h

EXC_NOT_PRESENT	equ	0Bh	; the exception
AR_PRESENT	equ	80h	; a bit of a descriptor's access rights
OP_CALL_FAR	equ	9Ah	; opcode: call far with the address in the instruction
NONE	equ	0FFFFh	; no file, handle or selector

; The kind of a relocation record, r_flags, and r_type
RF_KIND	equ	3
RF_INTERNAL	equ	0
RF_ORDINAL	equ	1
RF_NAME	equ	2
RF_OSFIXUP	equ	3
RF_ADDITIVE	equ	4
RT_FAR_POINTER	equ	3
ENTRY_MOVABLE	equ	0FFh	; in place of a segment number: movable, through the entry table

; The loader's interface for programs: INT 2Fh with AX = LOADER_API and the function in BX
LOADER_API	equ	0FB42h
LA_INFO	equ	1
LA_ALLOC	equ	2	; AllocateMemory
LA_FREE_PARAGRAPHS	equ	3	; how much memory is free, in paragraphs
LA_LOAD_MODULE	equ	4
LA_ENTRY_BY_NAME	equ	5
LA_ENTRY_BY_ORDINAL	equ	6
LA_FREE_MODULE	equ	7
LA_FREE	equ	8	; DeallocateMemory

; INT 2Fh: is there a DPMI host?
DPMI_CHECK	equ	1687h
; DPMI functions (INT 31h)
DPMI_ALLOC_SELECTORS	equ	0	; CX of them
DPMI_FREE_SELECTOR	equ	1
DPMI_SEGMENT_TO_SELECTOR	equ	2	; for a real-mode segment
DPMI_SELECTOR_STEP	equ	3	; from one of ALLOC_SELECTORS to the next
DPMI_GET_BASE	equ	6
DPMI_SET_BASE	equ	7
DPMI_SET_LIMIT	equ	8
DPMI_SET_RIGHTS	equ	9
DPMI_MAKE_ALIAS	equ	0Ah	; a data selector for a code segment
DPMI_GET_DESCRIPTOR	equ	0Bh
DPMI_ALLOC_DOS	equ	100h
DPMI_FREE_DOS	equ	101h
DPMI_SET_EXCEPTION	equ	203h
DPMI_GET_VECTOR	equ	204h
DPMI_SET_VECTOR	equ	205h
DPMI_CALL_REAL_FAR	equ	301h	; a real-mode far procedure
DPMI_FREE_MEMORY_INFO	equ	500h	; how much is free
DPMI_ALLOC_MEMORY	equ	501h
DPMI_FREE_MEMORY	equ	502h
; DOS functions (INT 21h)
DOS_PRINT		equ	9
DOS_OPEN		equ	3Dh
DOS_CLOSE		equ	3Eh
DOS_READ		equ	3Fh
DOS_SEEK		equ	42h
DOS_ALLOC		equ	48h
DOS_SETBLOCK		equ	4Ah		; changes the size of a block of memory
DOS_EXIT		equ	4Ch
DOS_GET_ERROR		equ	59h		; the extended error

; The PSP
PSP_CMDLEN	equ	80h	; PSP: command tail length
PSP_CMDTAIL	equ	81h	; and text
FILE_BUFFER_SIZE	equ	2A8h	; 85 file segment entries
RELOC_BUFFER_SIZE	equ	2A8h	; 85 relocation records
_TEXT	segment byte public 'CODE'
_TEXT	ends
_DATA	segment byte public 'DATA'
_DATA	ends
_STACK	segment byte stack 'STACK'
_STACK	ends

_TEXT	segment byte public 'CODE'
	assume	cs:_TEXT,ds:_DATA
; printed by exc0bhandler (with ds not cs: see there)
msgDemandLoadError	db	13, 10, 'EXCEPTION11HANDLER:Error while loading segment$'
; Entry (ds=es=PSP): shrink the program's memory block to the end of its stack, switch to
; protected mode, install exc0bhandler for exception 0Bh and hook INT 2Fh and 21h, then
; LOADER_MAIN. It starts with a breakpoint left in.
start:	int	3
	mov	ax, ds
	mov	es, ax
	mov	bx, _DATA
	mov	ds, bx
	mov	bx, ss
	mov	cx, sp
	shr	cx, 4
	inc	cx
	add	bx, cx
	sub	bx, ax
	mov	ax, DOS_SETBLOCK*256
	int	21h
	jae	@@1
	jmp	@@8
@@1:	call	dpmiinit
	jae	@@2
	jmp	@@7
@@2:	mov	word ptr DPMI_PROCESSOR, cx
	mov	word ptr DPMI_VERSION, dx
	mov	ax, DPMI_SELECTOR_STEP
	int	31h
	jae	@@3
	jmp	@@7
@@3:	mov	word ptr SELECTOR_INCREMENT, ax
	push	es
	mov	bl, EXC_NOT_PRESENT
	mov	cx, cs
	mov	dx, offset exc0bhandler
	mov	ax, DPMI_SET_EXCEPTION
	int	31h
	jae	@@4
	jmp	@@6
@@4:	push	ds
	mov	ax, DPMI_MAKE_ALIAS
	mov	bx, cs
	int	31h
	jb	@@5
	mov	ds, ax		; a data alias of the code segment
	assume	ds:_TEXT
	mov	bl, 2Fh
	mov	ax, DPMI_GET_VECTOR
	int	31h
	jb	@@6		; @@6 pops the saved ds as es (it exits anyway)
	mov	word ptr ds:INT2F_PREVIOUS+2, cx
	mov	word ptr ds:INT2F_PREVIOUS, dx
	mov	bl, 2Fh
	mov	cx, cs
	mov	dx, offset int2fhook
	mov	ax, DPMI_SET_VECTOR
	int	31h
	jb	@@5
	mov	ax, DPMI_GET_VECTOR
	mov	bl, 21h
	int	31h
	jb	@@5
	mov	word ptr ds:INT21_PREVIOUS+2, cx
	mov	word ptr ds:INT21_PREVIOUS, dx
	mov	ax, DPMI_FREE_SELECTOR		; free the alias (DPMI 1)
	mov	bx, ds
	pop	ds
	assume	ds:_DATA
	int	31h
	jb	@@5
	jb	@@6		; never taken: the same test again
	mov	bl, 21h
	mov	cx, cs
	mov	dx, offset int21hook
	mov	ax, DPMI_SET_VECTOR
	int	31h
	jb	@@6
	pop	es
	jmp	LOADER_MAIN
@@5:	pop	ds
@@6:	pop	es
@@7:	mov	dx, offset msgInitError
	mov	ax, DOS_PRINT*256
	int	21h
	mov	ax, DOS_EXIT*256
	int	21h
@@8:	mov	dx, offset msgShrinkError
	mov	ax, DOS_PRINT*256
	int	21h
	mov	ax, DOS_EXIT*256
	int	21h
; DPMI exception 0Bh (segment not present): the error code is the selector, whose base holds
; the far address of its SEGENT (SaveSegmentInfo). Load the segment from the file and retry
; the instruction, or for a real-mode segment run the call through PMtoRMCallTHUNK. The file is
; opened for each load and not closed again.
exc0bhandler:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	bx
	push	cx
	push	si
	push	di
	push	dx
	push	ax
	mov	bx, word ptr [bp+EXC_ERRCODE]
	mov	ax, cs
	and	ax, 3
	or	bx, ax
	call	GetSegmentInfo
	jb	@@5
	test	word ptr es:[si+se_flags], SF_REALMODE
	je	@@1
	call	PMtoRMCallTHUNK
	jb	@@2
	add	sp, 4
	jmp	@@4
@@1:	push	ds
	mov	ax, es
	mov	ds, ax
	mov	dx, mh_filename
	mov	ax, DOS_OPEN*256
	int	21h
	pop	ds
	jb	@@5
	mov	word ptr es:[mh_file], ax
	mov	dx, word ptr es:[si+se_sector]
	call	SECTOR_OFFSET
	mov	word ptr es:[si+se_filepos_hi], cx
	mov	word ptr es:[si+se_filepos_lo], dx
	call	LOAD_SEGMENT
	jb	@@5
	call	CALL_LIBRARY_INIT
	jae	@@3
	mov	ax, offset msgDllInitError
@@2:	call	REPORT_ERROR
	add	sp, 12h
	mov	ax, DOS_EXIT*256
	int	21h
@@3:	pop	ax
	pop	dx
@@4:	pop	di
	pop	si
	pop	cx
	pop	bx
	pop	es
	pop	ds
	pop	bp
	retf
@@5:	mov	dx, offset msgDemandLoadError	; in the code segment, but ds is not cs here
	mov	ax, DOS_PRINT*256
	int	21h
	pop	es
	pop	ds
	popa
	pop	bp
	mov	ax, DOS_EXIT*256
	int	21h
; INT 2Fh hook. AX=FB42h is the loader's API for the program, BX the function: 1 loader
; information, 2 AllocateMemory, 3 how much DPMI memory is free, in paragraphs, 4 LOAD_MODULE, 5 an entry
; point by name, 6 by ordinal, 7 free a module (WEP, UNLOAD_SEGMENTS), 8 DeallocateMemory.
; Any other AX goes on to the previous handler.
int2fhook:	cmp	ax, LOADER_API
	je	@@1
	db	0EAh		; jmp far: the previous INT 2Fh handler
INT2F_PREVIOUS	dd	0	; written at start-up through the alias
@@1:	push	ds
	push	ax
	push	bx
	mov	bx, _DATA
	mov	ax, DPMI_SEGMENT_TO_SELECTOR
	int	31h
	pop	bx
	jae	@@2
	jmp	INT2F_RETURN_POP
@@2:	mov	ds, ax
	pop	ax
	cmp	bx, LA_INFO
	jne	@@3
	mov	ax, 1
	mov	cx, word ptr SELECTOR_INCREMENT
	mov	dx, word ptr DPMI_VERSION
	mov	es, word ptr DATA_SELECTOR
	mov	bx, word ptr MODULE_LIST_BASE
	jmp	INT2F_RETURN
@@3:	cmp	bx, LA_ALLOC
	jne	@@5
	push	es
	mov	ax, si
	mov	bx, di
	call	AllocateMemory
	pop	es
	jb	@@4
	jmp	INT2F_RETURN
@@4:	call	REPORT_ERROR
	sub	ax, ax
	jmp	INT2F_RETURN
@@5:	cmp	bx, LA_FREE_PARAGRAPHS
	jne	@@7
	push	di
	push	es
	mov	ax, ds
	mov	es, ax
	mov	ax, DPMI_FREE_MEMORY_INFO
	mov	di, offset DPMI_FREE_INFO
	int	31h
	pop	es
	jb	@@6
	mov	dx, word ptr [di+2]		; largest free block, in bytes
	mov	ax, word ptr [di]
	pop	di
	shr	dx, 1
	rcr	ax, 1
	shr	dx, 1
	rcr	ax, 1
	shr	dx, 1
	rcr	ax, 1
	shr	dx, 1
	rcr	ax, 1
	jmp	INT2F_RETURN
@@6:	mov	dx, offset msgFreeInfoError
	mov	ax, DOS_PRINT*256
	int	21h
	pop	di
	pop	ds
	iret
@@7:	cmp	bx, LA_LOAD_MODULE
	jne	@@9
	pop	ax
	push	ax
	push	es
	pusha
	call	LOAD_MODULE
	jb	@@8
	popa
	mov	cx, es
	pop	es
	mov	ax, LOADER_API
	jmp	INT2F_RETURN
@@8:	call	REPORT_ERROR
	popa
	pop	es
	mov	ax, LOADER_API
	xor	cx, cx
	jmp	INT2F_RETURN
@@9:	cmp	bx, LA_ENTRY_BY_NAME
	jne	@@11
	pop	ax
	push	ax
	push	es
	push	si
	push	ds
	mov	ds, ax
	mov	si, dx
	mov	es, cx
	call	FIND_RESIDENT_NAME
	pop	ds
	jb	@@10
	push	bx
	call	ConvertOrdNumToSelectorOffset
	mov	dx, bx
	pop	bx
	pop	si
	pop	es
	pop	ds
	push	ax
	mov	ax, LOADER_API
	jmp	INT2F_RETURN
@@10:	pop	si
	pop	es
	mov	dx, 0FFFFh
	mov	ax, LOADER_API
	jmp	INT2F_RETURN
@@11:	cmp	bx, LA_ENTRY_BY_ORDINAL
	jne	@@12
	push	es
	push	bx
	mov	ax, dx
	mov	es, cx
	call	ConvertOrdNumToSelectorOffset
	mov	dx, bx
	pop	bx
	pop	es
	pop	ds
	push	ax
	mov	ax, LOADER_API
	jmp	INT2F_RETURN
@@12:	cmp	bx, LA_FREE_MODULE
	jne	@@13
	push	es
	mov	es, cx
	pusha
	call	CALL_WEP
	call	UNLOAD_SEGMENTS
	popa
	pop	es
	jmp	INT2F_RETURN
@@13:	cmp	bx, LA_FREE
	jne	@@15
	push	ax
	push	dx
	mov	ax, dx
	mov	dx, cx
	call	DeallocateMemory
	pop	dx
	pop	ax
	jb	@@14
	jmp	INT2F_RETURN
@@14:	call	REPORT_ERROR
	sub	dx, dx
	jmp	INT2F_RETURN
@@15:	jmp	INT2F_REPORT
; The exits of the INT 2Fh hook.
INT2F_RETURN:	pop	ds
	iret
; The loader's data selector could not be made: drop the saved ax too.
INT2F_RETURN_POP:	pop	ax
	pop	ds
	iret
; An unknown function number: print the error and return.
INT2F_REPORT:	pusha
	mov	dx, offset msgBadRequest
	mov	ax, DOS_PRINT*256
	int	21h
	popa
	jmp	short INT2F_RETURN
; INT 21h hook: on AH=4Ch (terminate) call the WEP of every library and put the INT 2Fh and
; 21h vectors back; every call then goes on to DOS.
int21hook:	cmp	ah, DOS_EXIT
	je	INT21_EXIT
INT21_CHAIN:	db	0EAh		; jmp far: the previous INT 21h handler
INT21_PREVIOUS	dd	0	; written at start-up through the alias
; AH=4Ch: the WEPs, the old vectors, then on to DOS.
INT21_EXIT:	push	ds
	push	es
	pusha
	mov	bx, _DATA
	mov	ax, DPMI_SEGMENT_TO_SELECTOR
	int	31h
	jb	@@1
	mov	ds, ax
	call	CALL_ALL_WEPS
@@1:	mov	bl, 2Fh
	mov	cx, word ptr cs:INT2F_PREVIOUS+2
	mov	dx, word ptr cs:INT2F_PREVIOUS
	mov	ax, DPMI_SET_VECTOR
	int	31h
	mov	bl, 21h
	mov	cx, word ptr cs:INT21_PREVIOUS+2
	mov	dx, word ptr cs:INT21_PREVIOUS
	mov	ax, DPMI_SET_VECTOR
	int	31h
	popa
	pop	es
	pop	ds
	jmp	short INT21_CHAIN
; Print the banner, load the program named on the command line, pass it the rest of the
; command tail, give it its stack and far-return to its entry point with ds=es=PSP.
LOADER_MAIN:	mov	word ptr PSP_SEGMENT, es
	mov	dx, offset msgBanner
	mov	ax, DOS_PRINT*256
	int	21h
	mov	word ptr DATA_SELECTOR, ds
	mov	ax, offset MODULE_LIST
	mov	word ptr MODULE_LIST_BASE, ax
	mov	word ptr MODULE_LIST_NEXT, ax
	call	PARSE_COMMAND_LINE
	jb	@@2
	call	LOAD_MODULE
	jb	@@2
	push	es
	call	SET_COMMAND_TAIL
	pop	es
	mov	ax, word ptr es:[ne_cs]
	call	SEGMENT_HANDLE
	mov	word ptr es:[ne_cs], ax
	call	RESOLVE_ENTRY_SEGMENTS
	jb	@@1
	push	ds
	mov	ds, ax
	pop	ds
	cli
	mov	ss, ax
	mov	sp, bx
	sti
@@1:	mov	ax, word ptr es:[ne_cs]
	push	ax
	mov	ax, word ptr es:[ne_ip]
	push	ax
	mov	ax, word ptr PSP_SEGMENT
	mov	ds, ax
	mov	es, ax
	retf
	sub	ax, ax		; not reached
@@2:	call	REPORT_ERROR
	mov	dx, offset msgAborted
	mov	ax, DOS_PRINT*256
	int	21h
	mov	ax, DOS_EXIT*256
	int	21h
; Append module block es to MODULE_LIST.
ADD_MODULE:	mov	si, word ptr MODULE_LIST_NEXT
	mov	word ptr [si], es
	inc	word ptr MODULE_LIST_NEXT
	inc	word ptr MODULE_LIST_NEXT
	inc	word ptr MODULE_COUNT
	ret
; Copy the first word of the PSP command tail to FILENAME_BUFFER, adding .exe when it has
; no dot, and note where the arguments start. Returns ax:dx = the name.
PARSE_COMMAND_LINE:	mov	es, word ptr PSP_SEGMENT
	mov	si, PSP_CMDTAIL
	mov	di, offset FILENAME_BUFFER
	sub	cx, cx
	mov	cl, byte ptr es:[PSP_CMDLEN]
	cmp	cx, 0
	je	@@7
@@1:	mov	al, byte ptr es:[si]
	cmp	al, ' '
	jne	@@3
	inc	si
	dec	cx
	cmp	cx, 0
	je	@@7
	jmp	short @@1
@@3:	mov	al, byte ptr es:[si]
	cmp	al, ' '
	je	@@4
	cmp	al, '.'
	jne	@@2
	inc	word ptr NAME_HAS_DOT
@@2:	mov	byte ptr [di], al
	inc	di
	inc	si
	loop	@@3
@@4:	cmp	word ptr NAME_HAS_DOT, 0
	jne	@@5
	mov	byte ptr [di], '.'
	inc	di
	mov	byte ptr [di], 'e'
	inc	di
	mov	byte ptr [di], 'x'
	inc	di
	mov	byte ptr [di], 'e'
	inc	di
@@5:	mov	byte ptr [di], 0
	cmp	cx, 0
	je	@@6
	mov	word ptr ARGS_START, si
	mov	word ptr ARGS_LENGTH, cx
@@6:	mov	ax, ds
	mov	dx, offset FILENAME_BUFFER
	clc
	ret
@@7:	mov	ax, offset msgNoFilename
	stc
	ret
; Move the arguments that followed the program name to the start of the PSP command tail.
SET_COMMAND_TAIL:	mov	es, word ptr PSP_SEGMENT
	mov	si, word ptr ARGS_START
	mov	di, PSP_CMDTAIL
	mov	cx, word ptr ARGS_LENGTH
	push	ds
	mov	ax, es
	mov	ds, ax
	mov	byte ptr es:[PSP_CMDLEN], cl
	cmp	cx, 0
	je	@@1
	rep movsb
	mov	byte ptr [di], 13
@@1:	pop	ds
	ret
; Turn module es's SS into a selector and find SP (when the header's is 0: the stack size
; past the end of the SS segment's allocation). Returns ax=SS, bx=SP; carry when no SS.
RESOLVE_ENTRY_SEGMENTS:	mov	ax, word ptr es:[ne_ss]
	test	ax, ax
	je	@@3
	push	ax
	call	SEGMENT_HANDLE
	mov	word ptr es:[ne_ss], ax
	pop	ax
	mov	bx, word ptr es:[ne_sp]
	test	bx, bx
	jne	@@2
	call	SEGMENT_SIZE
	mov	bx, word ptr es:[ne_stack]
	test	bx, bx
	jne	@@1
	mov	bx, 13E8h	; no stack size in the header: 5,096 bytes
@@1:	add	bx, ax
@@2:	mov	ax, word ptr es:[ne_ss]
	clc
	ret
@@3:	stc
	ret
; Load the NE module named at ax:dx: read its header and tables into a new module block,
; load the modules it imports from, set up and load its segments and initialize a library.
; Returns es = the module block; carry and ax = a message (0: the DOS error) on failure.
LOAD_MODULE:	push	ax
	push	dx
	push	ds
	mov	ds, ax
	mov	ax, DOS_OPEN*256
	int	21h
	pop	ds
	jae	@@1
	jmp	@@6
@@1:	mov	bx, ax
	push	bx
	call	@@8
	pop	bx
	jae	@@2
	jmp	@@5
@@2:	push	bx
	call	@@9
	pop	bx
	jb	@@5
	push	bx
	call	@@12
	pop	bx
	jb	@@5
	call	ADD_MODULE
	mov	word ptr es:[mh_file], bx
	mov	ax, word ptr MODULE_NUMBER
	mov	word ptr es:[mh_module_number], ax
	pop	dx
	pop	ax
	mov	byte ptr es:[mh_init_done], 0
	mov	byte ptr es:[mh_loaded_count], 0
	mov	word ptr es:[mh_loader_ds], ds
	call	@@16
	call	@@19
	call	@@20
	jb	@@4
	call	@@24
	jb	@@4
	call	@@30
	jb	@@4
	call	LOAD_REFERENCED_MODULES
	jb	@@4
	call	SETUP_SEGMENTS
	jb	@@4
	call	CALL_LIBRARY_INIT
	jae	@@3
	mov	bx, word ptr es:[mh_file]
	mov	word ptr es:[mh_file], NONE
	mov	ax, DOS_CLOSE*256
	int	21h
	mov	ax, offset msgDllInitError
	stc
	ret
@@3:	mov	bx, word ptr es:[mh_file]
	mov	word ptr es:[mh_file], NONE
	mov	ax, DOS_CLOSE*256
	int	21h
	jb	@@7
@@4:	ret
@@5:	pop	dx
	pop	dx
	ret
@@6:	pop	ax
	pop	ax
@@7:	sub	ax, ax
	stc
	ret
; Read the start of the file (the MZ header) into FILE_BUFFER.
@@8:	mov	cx, FILE_BUFFER_SIZE
	mov	dx, offset FILE_BUFFER
	mov	ax, DOS_READ*256
	int	21h
	ret
; Seek to the NE header, read it into NE_HEADER and check its signature.
@@9:	push	bx
	mov	cx, word ptr MZ_LFANEW+2
	mov	dx, word ptr MZ_LFANEW
	mov	word ptr NE_FILE_OFFSET, dx
	mov	ax, DOS_SEEK*256
	int	21h
	pop	bx
	jb	@@10
	mov	cx, size NEHDR
	mov	dx, offset NE_HEADER
	mov	ax, DOS_READ*256
	int	21h
	jb	@@10
	mov	ax, word ptr NE_HEADER.ne_magic
	cmp	ax, 'EN'		; "NE" in the file
	jne	@@11
	clc
@@10:	ret
@@11:	mov	ax, offset msgNotNE
	stc
	ret
; JLOADER:CheckSegTableSpace: size the module block (header, segment table, resident tables)
; and allocate it through INT 2Fh function 2.
@@12:	mov	bx, word ptr NE_HEADER.ne_cseg
	cmp	bx, 0
	je	@@13
	mov	ax, word ptr NE_HEADER.ne_cseg
	mov	bx, size SEGENT
	mul	bl
	mov	dx, word ptr NE_FILE_OFFSET
	add	dx, word ptr NE_HEADER.ne_rsrctab
	mov	cx, word ptr NE_HEADER.ne_nrestab
	sub	cx, dx
	add	cx, word ptr NE_HEADER.ne_cbnrestab
	add	cx, size MODHDR
	add	cx, ax
	mov	word ptr MODULE_BLOCK_SIZE, cx
	push	cx
	mov	bx, 1
	call	AllocateLDT
	pop	cx
	jb	@@14
	mov	si, ax
	mov	di, bx
	mov	ax, LOADER_API
	mov	bx, LA_ALLOC
	int	2Fh
	cmp	ax, 0
	je	@@15
	call	MARK_PRESENT
	mov	es, ax
	clc
	ret
@@13:	mov	ax, offset msgNoSegments
	stc
	ret
@@14:	mov	ax, offset msgNoSelectors
	stc
	ret
@@15:	mov	ax, offset msgNoMemory
	stc
	ret
; Copy the file name ax:dx to the module block.
@@16:	push	ds
	mov	ds, ax
	mov	si, dx
	mov	di, mh_filename
@@17:	mov	al, byte ptr [si]
	cmp	al, 0
	je	@@18
	mov	byte ptr es:[di], al
	inc	si
	inc	di
	jmp	short @@17
@@18:	mov	byte ptr es:[di], 0
	pop	ds
	ret
; Copy NE_HEADER to the module block; the segment table follows at 80h.
@@19:	mov	si, offset NE_HEADER
	sub	di, di
	mov	cx, size NEHDR
	shr	cx, 1
	rep movsw
	mov	word ptr es:[mh_reserved], 0
	mov	word ptr es:[mh_segtab], size MODHDR
	ret
; Read the file's segment table into FILE_BUFFER (85 entries at most).
@@20:	cmp	word ptr NE_HEADER.ne_cseg, 0
	je	@@22
	mov	bx, word ptr es:[mh_file]
	sub	cx, cx
	mov	dx, word ptr NE_FILE_OFFSET
	add	dx, word ptr es:[ne_segtab]
	adc	cx, cx
	mov	ax, DOS_SEEK*256
	int	21h
	jb	@@21
	mov	ax, word ptr NE_HEADER.ne_cseg
	mov	bx, size NESEG
	mul	bl
	cmp	ax, FILE_BUFFER_SIZE
	jg	@@23
	mov	cx, ax
	mov	bx, word ptr es:[mh_file]
	mov	dx, offset FILE_BUFFER
	mov	ax, DOS_READ*256
	int	21h
	jb	@@21
	ret
@@21:	sub	ax, ax
	stc
	ret
@@22:	mov	ax, offset msgNoSegments
	stc
	ret
@@23:	mov	ax, offset msgTooManySegments
	stc
	ret
; Build the module block's segment table: for each file entry allocate the selectors (and the
; memory of a real-mode segment) and copy the entry.
@@24:	mov	di, word ptr es:[mh_segtab]
	mov	si, offset FILE_BUFFER
	mov	bx, word ptr es:[ne_cseg]
@@27:	push	bx
	mov	bx, word ptr [si+ns_flags]
	call	AllocateLDT
	jae	@@25
	jmp	@@29
@@25:	mov	dx, word ptr [si+ns_sector]
	mov	word ptr es:[di+se_sector], dx
	mov	dx, word ptr [si+ns_length]
	mov	word ptr es:[di+se_length], dx
	mov	dx, word ptr [si+ns_flags]
	mov	word ptr es:[di+se_flags], dx
	mov	dx, word ptr [si+ns_minalloc]
	mov	word ptr es:[di+se_minalloc], dx
	mov	word ptr es:[di+se_code_sel], ax
	mov	word ptr es:[di+se_data_sel], bx
	mov	word ptr es:[di+se_thunk_sel], cx
	test	byte ptr es:[di+se_flags], SF_REALMODE
	je	@@26
	push	si
	push	di
	pop	si
	call	ALLOC_SEGMENT_2F
	pop	si
	jb	@@29
@@26:	add	si, size NESEG
	add	di, size SEGENT
	pop	bx
	dec	bx
	je	@@28
	jmp	short @@27
@@28:	mov	ax, word ptr es:[ne_cseg]
	mov	bx, size SEGENT
	mul	bl
	sub	di, word ptr es:[mh_segtab]
	cmp	ax, di
	jne	@@29
	add	di, word ptr es:[mh_segtab]
	mov	word ptr es:[mh_rsrctab], di
	clc
	ret
@@29:	stc
	ret
; Read the module's resident tables into the block and check the size against @@12's.
@@30:	mov	di, word ptr es:[mh_rsrctab]
	call	READ_RESOURCE_TABLE
	jb	@@31
	mov	word ptr es:[mh_restab], di
	call	READ_RESIDENT_NAMES
	jb	@@31
	mov	word ptr es:[mh_modtab], di
	call	READ_MODULE_REFS
	jb	@@31
	mov	word ptr es:[mh_imptab], di
	call	READ_IMPORTED_NAMES
	jb	@@31
	mov	word ptr es:[mh_enttab], di
	call	READ_ENTRY_TABLE
	jb	@@31
	mov	word ptr es:[mh_nrestab], di
	call	READ_NONRESIDENT_NAMES
	jb	@@31
	cmp	di, word ptr MODULE_BLOCK_SIZE
	jne	@@32
	clc
@@31:	ret
@@32:	mov	ax, offset msgTableSizeError
	stc
	ret
; Print the $-message at ax or, when ax is 0, the DOS extended error (INT 21h 5900h) with
; its code, class, action and locus as one digit each.
REPORT_ERROR:	cmp	ax, 0
	je	@@1
	mov	dx, ax
	jmp	@@2
@@1:	mov	ax, DOS_GET_ERROR*256
	mov	bx, 0
	int	21h
	mov	di, offset DOSERR_CODE
	call	@@3
	mov	di, offset DOSERR_CLASS
	sub	ax, ax
	mov	al, bh
	call	@@3
	mov	di, offset DOSERR_ACTION
	sub	ax, ax
	mov	al, bl
	call	@@3
	mov	di, offset DOSERR_LOCUS
	sub	ax, ax
	mov	al, ch
	call	@@3
	mov	dx, offset msgDosError
@@2:	mov	ax, DOS_PRINT*256
	int	21h
	ret
; Store ax at [di] as one digit, or '99'.
@@3:	cmp	ax, 10
	jge	@@4
	add	ax, '0'
	mov	word ptr [di], ax
	ret
@@4:	mov	word ptr [di], '99'
	ret
; DPMIALLOC:AllocateLDT: allocate the selectors of a segment with flags bx, all not present:
; one data selector for a data segment, else code + data alias, and a thunk selector before
; them for a real-mode segment. Returns ax=code, bx=data, cx=thunk (else 0FFFFh).
AllocateLDT:	test	bx, SF_DATA
	jne	@@4
	test	bx, SF_REALMODE
	je	@@1
	mov	cx, 3
	jmp	@@2
@@1:	mov	cx, 2
@@2:	mov	ax, DPMI_ALLOC_SELECTORS
	int	31h
	jb	@@5
	mov	cx, 0FFFFh
	test	bx, SF_REALMODE
	je	@@3
	push	ax
	call	@@7
	jb	@@6
	pop	cx
	add	ax, word ptr SELECTOR_INCREMENT
@@3:	push	ax
	call	@@7
	jb	@@6
	add	ax, word ptr SELECTOR_INCREMENT
	call	@@8
	jb	@@6
	mov	bx, ax
	pop	ax
	clc
	ret
@@4:	mov	cx, 1
	mov	ax, DPMI_ALLOC_SELECTORS
	int	31h
	jb	@@5
	push	ax
	call	@@8
	jb	@@6
	pop	bx
	clc
	ret
@@5:	mov	ax, offset msgSelectorError
	stc
	ret
@@6:	add	sp, 2
	mov	ax, offset msgRightsError
	stc
	ret
; Code access rights, not present, at the loader's privilege level, for selector ax.
@@7:	push	cx
	push	ax
	mov	bx, ax
	mov	cx, word ptr CODE_RIGHTS
	mov	ax, cs
	and	ax, 3
	shl	ax, 5
	or	cx, ax
	mov	ax, DPMI_SET_RIGHTS
	int	31h
	pop	ax
	pop	cx
	ret
; Data access rights, not present, for selector ax.
@@8:	push	cx
	push	ax
	mov	bx, ax
	mov	cx, word ptr DATA_RIGHTS
	mov	ax, cs
	and	ax, 3
	shl	ax, 5
	or	cx, ax
	mov	ax, DPMI_SET_RIGHTS
	int	31h
	pop	ax
	pop	cx
	ret
; xxxALLOC:AllocateMemory (INT 2Fh function 2): allocate cx bytes for the segment with
; selectors ax, bx and flags dx: a DPMI block (501h), or DOS memory (100h) for a real-mode
; segment; point the selectors at it. Returns cx:dx = the linear address (DOS: the segment
; and its selector) and si:di = the DPMI handle (DOS: 0FFFFh). For DOS memory the base is
; the segment times 4, not 16 (inferred: mov bx, 4; mul bx).
AllocateMemory:	push	ax
	push	bx
	sub	bx, bx
	mov	word ptr BLOCK_SIZE_HIGH, bx
	mov	word ptr BLOCK_SIZE, cx
	test	dx, SF_REALMODE
	jne	@@1
	mov	ax, DPMI_ALLOC_MEMORY
	int	31h
	jb	@@3
	mov	word ptr BLOCK_LINEAR_HIGH, bx
	mov	word ptr BLOCK_LINEAR, cx
	pop	bx
	pop	ax
	push	si
	push	di
	call	SetupLDT
	pop	di
	pop	si
	jb	@@2
	mov	cx, word ptr BLOCK_LINEAR_HIGH
	mov	dx, word ptr BLOCK_LINEAR
	clc
	ret
@@1:	mov	ax, DPMI_ALLOC_DOS
	mov	bx, cx
	shr	bx, 4
	inc	bx
	int	31h
	jb	@@3
	mov	cx, ax
	mov	di, dx
	mov	bx, 4
	mul	bx
	mov	word ptr BLOCK_LINEAR_HIGH, dx
	mov	word ptr BLOCK_LINEAR, ax
	pop	bx
	pop	ax
	push	cx
	push	di
	call	SetupLDT
	pop	dx
	pop	cx
	jb	@@2
	mov	si, 0FFFFh
	mov	di, si
	clc
@@2:	ret
@@3:	add	sp, 4
	mov	ax, offset msgAllocError
	stc
	ret
; xxxALLOC:DeallocateMemory (INT 2Fh function 8): free DPMI block si:di or, for a real-mode
; segment (flags dx), the DOS block of selector ax.
DeallocateMemory:	test	dx, SF_REALMODE
	jne	@@1
	mov	ax, DPMI_FREE_MEMORY
	int	31h
	jb	@@2
	ret
@@1:	mov	dx, ax
	mov	ax, DPMI_FREE_DOS
	int	31h
	jb	@@2
	ret
@@2:	mov	ax, offset msgFreeError
	stc
	ret
; DPMIALLOC:SetupLDT: give selectors ax and bx the base BLOCK_LINEAR and the limit BLOCK_SIZE.
SetupLDT:	push	bx
	push	ax
	mov	cx, word ptr BLOCK_LINEAR_HIGH
	mov	dx, word ptr BLOCK_LINEAR
	mov	bx, ax
	mov	ax, DPMI_SET_BASE
	int	31h
	pop	bx
	jb	@@3
	mov	cx, word ptr BLOCK_SIZE_HIGH
	mov	dx, word ptr BLOCK_SIZE
	mov	ax, DPMI_SET_LIMIT
	push	bx
	int	31h
	pop	bx
	jb	@@2
	mov	ax, bx
	pop	bx
	cmp	ax, bx
	je	@@1
	mov	cx, word ptr BLOCK_LINEAR_HIGH
	mov	dx, word ptr BLOCK_LINEAR
	push	ax
	push	bx
	mov	ax, DPMI_SET_BASE
	int	31h
	pop	bx
	jb	@@3
	mov	cx, word ptr BLOCK_SIZE_HIGH
	mov	dx, word ptr BLOCK_SIZE
	mov	ax, DPMI_SET_LIMIT
	push	bx
	int	31h
	pop	bx
	jb	@@2
	pop	ax
@@1:	clc
	ret
@@2:	mov	ax, offset msgLimitError
	jmp	@@4
@@3:	mov	ax, offset msgBaseError
@@4:	add	sp, 2
	stc
	ret
; Find the DPMI host (INT 2Fh 1687h), give it the real-mode memory it asks for and switch to
; 16-bit protected mode. Returns cx = processor type, dx = DPMI version; carry on failure.
dpmiinit:	mov	ax, DPMI_CHECK
	int	2Fh
	cmp	ax, 0
	jne	@@2
	mov	word ptr DPMI_ENTRY_SEGMENT, es
	mov	word ptr DPMI_ENTRY, di
	test	si, si
	je	@@1
	push	bx
	push	cx
	push	dx
	mov	bx, si
	mov	ax, DOS_ALLOC*256
	int	21h
	pop	dx
	pop	cx
	pop	bx
	jb	@@3
	mov	es, ax
@@1:	xor	ax, ax
	call	dword ptr DPMI_ENTRY
	jb	@@4
	ret
@@2:	mov	dx, offset msgNoDpmi
	mov	ax, DOS_PRINT*256
	int	21h
	stc
	ret
@@3:	mov	dx, offset msgNoHostMemory
	mov	ax, DOS_PRINT*256
	int	21h
	stc
	ret
@@4:	mov	dx, offset msgSwitchError
	mov	ax, DOS_PRINT*256
	int	21h
	stc
	ret
; printed by GetSegmentInfo (with ds not cs: see there)
msgGetAddressError	db	13, 10, 'DPMILDT:GetSegmentInfo:DPMIGetAddress Failed$'
; DPMISETP: set the present bit in the access rights of selectors ax and bx.
MARK_PRESENT:	mov	word ptr SELECTOR_1, ax
	mov	word ptr SELECTOR_2, bx
	push	es
	push	si
	mov	bx, ax
	mov	ax, ds
	mov	es, ax
	mov	di, offset DESCRIPTOR_BUFFER
	mov	ax, DPMI_GET_DESCRIPTOR
	int	31h
	jb	GET_DESCRIPTOR_FAILED
	mov	cx, word ptr DESCRIPTOR_ACCESS
	or	cx, AR_PRESENT
	mov	bx, word ptr SELECTOR_1
	mov	ax, DPMI_SET_RIGHTS
	int	31h
	jb	SET_DESCRIPTOR_FAILED
	mov	bx, word ptr SELECTOR_2
	cmp	bx, word ptr SELECTOR_1
	je	@@1
	mov	ax, ds
	mov	es, ax
	mov	di, offset DESCRIPTOR_BUFFER
	mov	ax, DPMI_GET_DESCRIPTOR
	int	31h
	jb	GET_DESCRIPTOR_FAILED
	mov	cx, word ptr DESCRIPTOR_ACCESS
	or	cx, AR_PRESENT
	mov	ax, DPMI_SET_RIGHTS
	mov	bx, word ptr SELECTOR_2
	int	31h
	jb	SET_DESCRIPTOR_FAILED
@@1:	pop	si
	pop	es
	mov	ax, word ptr SELECTOR_1
	mov	bx, word ptr SELECTOR_2
	clc
	ret
; The error exits of MARK_PRESENT and TOGGLE_PRESENT.
GET_DESCRIPTOR_FAILED:	mov	ax, offset msgGetDescriptorError
	jmp	DESCRIPTOR_FAILED
SET_DESCRIPTOR_FAILED:	mov	ax, offset msgSetDescriptorError
DESCRIPTOR_FAILED:	pop	si
	pop	es
	stc
	ret
; Flip the present bit of selectors ax and bx: UNLOAD_SEGMENTS marks them not present.
TOGGLE_PRESENT:	mov	word ptr SELECTOR_1, ax
	mov	word ptr SELECTOR_2, bx
	push	es
	push	si
	mov	bx, ax
	mov	ax, ds
	mov	es, ax
	mov	di, offset DESCRIPTOR_BUFFER
	mov	ax, DPMI_GET_DESCRIPTOR
	int	31h
	jb	GET_DESCRIPTOR_FAILED
	mov	cx, word ptr DESCRIPTOR_ACCESS
	xor	cx, AR_PRESENT
	mov	bx, word ptr SELECTOR_1
	mov	ax, DPMI_SET_RIGHTS
	int	31h
	jb	SET_DESCRIPTOR_FAILED
	mov	bx, word ptr SELECTOR_2
	cmp	bx, word ptr SELECTOR_1
	je	@@1
	mov	ax, ds
	mov	es, ax
	mov	di, offset DESCRIPTOR_BUFFER
	mov	ax, DPMI_GET_DESCRIPTOR
	int	31h
	jb	GET_DESCRIPTOR_FAILED
	mov	cx, word ptr DESCRIPTOR_ACCESS
	xor	cx, AR_PRESENT
	mov	ax, DPMI_SET_RIGHTS
	mov	bx, word ptr SELECTOR_2
	int	31h
	jb	SET_DESCRIPTOR_FAILED
@@1:	pop	si
	pop	es
	mov	ax, word ptr SELECTOR_1
	mov	bx, word ptr SELECTOR_2
	clc
	ret
; DPMILDT:SaveSegmentInfo: set the base of selector bx to es:si, the far address of the
; segment's SEGENT, for exc0bhandler to find when the selector faults.
SaveSegmentInfo:	push	bx
	mov	cx, es
	mov	dx, si
	mov	ax, DPMI_SET_BASE
	int	31h
	pop	bx
	jb	@@1
	ret
@@1:	mov	ax, offset msgSaveBaseError
	stc
	ret
; DPMILDT:GetSegmentInfo: the reverse: es:si = the SEGENT kept as selector bx's base, and
; ds = the loader's data selector kept in that module block.
GetSegmentInfo:	mov	ax, DPMI_GET_BASE
	push	bx
	int	31h
	pop	bx
	jae	@@1
	jmp	@@2
@@1:	mov	es, cx
	mov	si, dx
	mov	ds, word ptr es:[mh_loader_ds]
	clc
	ret
@@2:	mov	dx, offset msgGetAddressError	; in the code segment, but ds is not cs here
	mov	ax, DOS_PRINT*256
	int	21h
	mov	ax, offset msgGetBaseError
	stc
	ret
; Load the segment of SEGENT es:si: allocate it if it is not, read its bytes from the file,
; clear the rest and apply its relocations.
LOAD_SEGMENT:	test	byte ptr es:[si+se_flags], SF_REALMODE
	jne	@@1
	call	ALLOC_SEGMENT_2F
	jae	@@1
	jmp	@@5
@@1:	cmp	word ptr es:[si+se_length], 0
	je	@@3
	mov	bx, word ptr es:[mh_file]
	mov	cx, word ptr es:[si+se_filepos_hi]
	mov	dx, word ptr es:[si+se_filepos_lo]
	mov	ax, DOS_SEEK*256
	int	21h
	jb	@@4
	mov	cx, word ptr es:[si+se_length]
	mov	bx, word ptr es:[mh_file]
	mov	dx, word ptr es:[si+se_data_sel]
	test	byte ptr es:[si+se_flags], SF_REALMODE
	je	@@2
	mov	dx, word ptr es:[si+se_dos_sel]
@@2:	push	ds
	mov	ds, dx
	sub	dx, dx
	mov	ax, DOS_READ*256
	int	21h
	pop	ds
	jb	@@4
	call	CLEAR_SEGMENT_TAIL
	mov	ax, word ptr es:[si+se_flags]
	and	ax, SF_RELOCS
	je	@@3
	push	si
	mov	bx, word ptr es:[mh_file]
	call	APPLY_RELOCATIONS
	pop	si
	jb	@@5
@@3:	inc	byte ptr es:[mh_loaded_count]
	clc
	ret
@@4:	sub	ax, ax
	stc
	ret
@@5:	pop	si
	pop	di
	ret
; Allocate the memory of SEGENT es:si through INT 2Fh function 2, keep the result in the
; entry and mark its selectors present.
ALLOC_SEGMENT_2F:	push	di
	push	si
	push	es
	mov	dx, word ptr es:[si+se_flags]
	mov	cx, word ptr es:[si+se_minalloc]
	mov	di, word ptr es:[si+se_data_sel]
	mov	si, word ptr es:[si+se_code_sel]
	mov	ax, LOADER_API
	mov	bx, LA_ALLOC
	int	2Fh
	pop	es
	cmp	ax, 0
	je	@@3
	push	si
	push	bp
	mov	bp, sp
	mov	si, word ptr [bp+4]	; the SEGENT (the si pushed on entry)
	test	word ptr es:[si+se_flags], SF_REALMODE
	je	@@1
	mov	word ptr es:[si+se_rm_seg], cx
	mov	word ptr es:[si+se_dos_sel], dx
	mov	word ptr es:[si+se_linear_hi], NONE
	mov	word ptr es:[si+se_linear_lo], NONE
	mov	word ptr es:[si+se_handle_hi], NONE
	mov	word ptr es:[si+se_handle_lo], NONE
	jmp	@@2
@@1:	mov	word ptr es:[si+se_linear_hi], cx
	mov	word ptr es:[si+se_linear_lo], dx
	mov	cx, word ptr [bp+2]	; AllocateMemory's si: the DPMI handle's high word
	mov	word ptr es:[si+se_handle_hi], cx
	mov	word ptr es:[si+se_handle_lo], di
	mov	word ptr es:[si+se_rm_seg], NONE
	mov	word ptr es:[si+se_dos_sel], NONE
@@2:	pop	bp
	add	sp, 4
	call	MARK_PRESENT
	pop	di
	ret
@@3:	pop	si
	pop	di
	ret
; Unreferenced: a copy of SECTOR_OFFSET without its label.
	sub	ax, ax
	mov	cx, word ptr es:[ne_align]
@@4:	shl	dx, 1
	rcl	ax, 1
	loop	@@4
	mov	cx, ax
	ret
; Zero SEGENT es:si's segment from its file length to its allocation.
CLEAR_SEGMENT_TAIL:	mov	cx, word ptr es:[si+se_minalloc]
	sub	cx, word ptr es:[si+se_length]
	je	@@3
	push	es
	push	si
	mov	di, word ptr es:[si+se_length]
	mov	es, word ptr es:[si+se_data_sel]
	sub	ax, ax
	clc
	shr	cx, 1
	je	@@1
	rep stosw
	jae	@@2
@@1:	stosb
@@2:	pop	si
	pop	es
@@3:	ret
; For each segment of module es: find it in the file; load the preload and real-mode ones
; now and give the selectors of the others (and real-mode code's thunk selector) the
; address of their SEGENT, so that they load on first use.
SETUP_SEGMENTS:	mov	bx, word ptr es:[ne_cseg]
	cmp	bx, 0
	jne	@@1
	jmp	@@9
@@1:	mov	si, size MODHDR
@@6:	push	bx
	mov	dx, word ptr es:[si+se_sector]
	call	SECTOR_OFFSET
	mov	word ptr es:[si+se_filepos_hi], cx
	mov	word ptr es:[si+se_filepos_lo], dx
	test	word ptr es:[si+se_flags], SF_REALMODE
	je	@@5
	test	word ptr es:[si+se_flags], SF_DATA
	jne	@@2
	mov	bx, word ptr es:[si+se_thunk_sel]
	call	SaveSegmentInfo
	jmp	@@2
@@5:	test	word ptr es:[si+se_flags], SF_PRELOAD
	je	@@3
@@2:	call	LOAD_SEGMENT
	jb	@@10
	jmp	@@4
@@3:	mov	bx, word ptr es:[si+se_code_sel]
	call	SaveSegmentInfo
	jb	@@8
@@4:	add	si, size SEGENT
	pop	bx
	dec	bx
	je	@@7
	jmp	short @@6
@@7:	clc
@@8:	ret
@@9:	mov	ax, offset msgNoSegments
	stc
	ret
@@10:	mov	ax, offset msgSegmentLoadError
	stc
	ret
; Sector dx to the byte offset cx:dx in the file (shifted by the alignment shift).
SECTOR_OFFSET:	sub	ax, ax
	mov	cx, word ptr es:[ne_align]
@@1:	shl	dx, 1
	rcl	ax, 1
	loop	@@1
	mov	cx, ax
	ret
; INT 2Fh function 7: for the first mh_loaded_count segments of module es, mark the
; selectors not present and free the memory.
UNLOAD_SEGMENTS:	xor	cx, cx
	mov	cl, byte ptr es:[mh_loaded_count]
	cmp	cx, 0
	je	@@2
	mov	si, word ptr es:[mh_segtab]
@@1:	push	cx
	call	@@3
	pop	cx
	add	si, size SEGENT
	loop	@@1
@@2:	clc
	ret
; Unload the segment of SEGENT es:si.
@@3:	mov	ax, word ptr es:[si+se_code_sel]
	mov	bx, word ptr es:[si+se_data_sel]
	call	TOGGLE_PRESENT
	jb	@@4
	push	dx
	push	cx
	push	di
	push	ax
	push	bx
	push	si
	mov	dx, word ptr es:[si+se_dos_sel]
	mov	cx, word ptr es:[si+se_flags]
	mov	di, word ptr es:[si+se_handle_lo]
	mov	ax, word ptr es:[si+se_handle_hi]
	mov	word ptr es:[si+se_handle_lo], NONE
	mov	word ptr es:[si+se_handle_hi], NONE
	mov	word ptr es:[si+se_linear_hi], NONE
	mov	word ptr es:[si+se_linear_lo], 0FFFh	; 0FFFFh everywhere else
	mov	word ptr es:[si+se_dos_sel], NONE
	mov	word ptr es:[si+se_rm_seg], NONE
	mov	si, ax
	mov	ax, LOADER_API
	mov	bx, LA_FREE
	int	2Fh
	pop	si
	pop	bx
	pop	ax
	pop	di
	pop	cx
	cmp	dx, 0
	je	@@5
	pop	dx
@@4:	ret
@@5:	pop	dx
	mov	ax, offset msgFreeError
	stc
	ret
; Segment number ax to what a reference from SEGENT es:si gets: the code selector; for a
; real-mode segment its thunk selector, or its data's DOS selector, or (from real-mode
; code) its paragraph.
SEGMENT_HANDLE:	dec	ax
	push	bx
	mov	bx, size SEGENT
	imul	bl
	mov	bl, byte ptr es:[si+se_flags]
	push	si
	mov	si, ax
	add	si, size MODHDR
	mov	ax, word ptr es:[si+se_code_sel]
	test	byte ptr es:[si+se_flags], SF_REALMODE
	je	@@2
	test	byte ptr es:[si+se_flags], SF_DATA
	jne	@@1
	mov	ax, word ptr es:[si+se_thunk_sel]
	jmp	@@2
@@1:	mov	ax, word ptr es:[si+se_dos_sel]
	test	bl, SF_REALMODE
	je	@@2
	mov	ax, word ptr es:[si+se_rm_seg]
@@2:	pop	si
	pop	bx
	ret
; Unreferenced: segment number ax to its data selector.
	dec	ax
	push	bx
	mov	bx, size SEGENT
	imul	bl
	pop	bx
	push	si
	mov	si, ax
	add	si, size MODHDR
	mov	ax, word ptr es:[si+se_data_sel]
	test	byte ptr es:[si+se_flags], SF_REALMODE
	je	@@3
	mov	ax, word ptr es:[si+se_dos_sel]
@@3:	pop	si
	ret
; Segment number ax to its allocation size.
SEGMENT_SIZE:	dec	ax
	push	bx
	mov	bx, size SEGENT
	imul	bl
	pop	bx
	push	si
	mov	si, ax
	add	si, size MODHDR
	mov	ax, word ptr es:[si+se_minalloc]
	pop	si
	ret
; Read the relocation records that follow SEGENT es:si's data in file bx, a buffer-load at
; a time, and apply each.
APPLY_RELOCATIONS:	mov	word ptr RELOCATION_FILE, bx
	mov	cx, 2
	mov	dx, offset RELOCATION_COUNT
	mov	ax, DOS_READ*256
	int	21h
	jb	@@4
	mov	cx, word ptr RELOCATION_COUNT
	cmp	cx, 0
	je	@@3
	mov	ax, offset RELOC_BUFFER
	add	ax, RELOC_BUFFER_SIZE
	mov	word ptr RELOCATION_POINTER, ax
@@1:	push	cx
	call	@@5
	jb	@@4
	call	@@8
	pop	cx
	jb	@@2
	loop	@@1
	clc
@@2:	ret
@@3:	stc
	ret
@@4:	pop	cx
	ret
; Advance to the next record, reading the next buffer-load when the buffer is used up.
@@5:	mov	di, word ptr RELOCATION_POINTER
	add	di, size RELOC
	mov	dx, offset RELOC_BUFFER
	add	dx, RELOC_BUFFER_SIZE
	cmp	di, dx
	jl	@@6
	mov	bx, word ptr RELOCATION_FILE
	mov	cx, RELOC_BUFFER_SIZE
	mov	dx, offset RELOC_BUFFER
	mov	ax, DOS_READ*256
	int	21h
	jb	@@7
	mov	di, offset RELOC_BUFFER
@@6:	mov	word ptr RELOCATION_POINTER, di
	clc
@@7:	ret
; RELOCATE:FixIt: find the target of record [di] (internal, import by ordinal, import by
; name, or a floating-point OS fixup) and write it to the chain of places it heads, or
; add it to one place.
@@8:	mov	cl, byte ptr [di+r_flags]
	and	cl, RF_KIND
	cmp	cl, RF_INTERNAL
	jne	@@9
	jmp	@@17
@@9:	cmp	cl, RF_ORDINAL
	jne	@@10
	jmp	@@13
@@10:	cmp	cl, RF_NAME
	jne	@@11
	jmp	@@15
@@11:	cmp	cl, RF_OSFIXUP
	je	@@12
	mov	ax, offset msgBadRelocation
	stc
	ret
@@12:	mov	bx, word ptr [di+r_index]
	dec	bx
	shl	bx, 1
	add	bx, offset OSFIXUP_VALUES
	mov	dx, word ptr [bx]
	jmp	@@19
@@13:	push	es
	push	si
	mov	ax, word ptr [di+r_index]
	add	ax, word ptr es:[mh_module_number]
	shl	ax, 1
	mov	si, word ptr MODULE_LIST_PTR
	add	si, ax
	mov	es, word ptr [si]
	mov	ax, word ptr [di+r_value]
	call	ConvertOrdNumToSelectorOffset
	jb	@@14
	mov	dx, ax
	mov	cx, bx
	pop	si
	pop	es
	jmp	@@19
@@14:	pop	si
	pop	es
	ret
@@15:	push	es
	push	si
	mov	si, word ptr es:[mh_imptab]
	add	si, word ptr [di+r_value]
	inc	si
	mov	ax, word ptr [di+r_index]
	add	ax, word ptr es:[mh_module_number]
	shl	ax, 1
	push	di
	mov	di, word ptr MODULE_LIST_PTR
	add	di, ax
	push	ds
	mov	ax, es
	mov	es, word ptr [di]
	mov	ds, ax
	call	FIND_RESIDENT_NAME
	pop	ds
	pop	di
	jb	@@16
	call	ConvertOrdNumToSelectorOffset
	mov	dx, ax
	mov	cx, bx
	pop	si
	pop	es
	jmp	@@19
@@16:	pop	si
	pop	es
	mov	ax, offset msgNameNotFound
	stc
	ret
@@17:	mov	ax, word ptr [di+r_index]
	cmp	ax, ENTRY_MOVABLE		; a movable segment: [di+r_value] is an ordinal
	jne	@@18
	mov	ax, word ptr [di+r_value]
	call	ConvertOrdNumToSelectorOffset
	mov	dx, ax
	mov	cx, bx
	jmp	@@19
@@18:	call	SEGMENT_HANDLE
	mov	dx, ax
	mov	cx, word ptr [di+r_value]
@@19:	mov	ax, word ptr es:[si+se_data_sel]
	test	byte ptr es:[si+se_flags], SF_REALMODE
	je	@@20
	mov	ax, word ptr es:[si+se_dos_sel]
@@20:	mov	bx, word ptr [di+r_offset]
	push	di
	push	ds
	test	byte ptr [di+r_flags], RF_ADDITIVE
	je	@@22
	cmp	byte ptr [di+r_type], RT_FAR_POINTER
	je	@@21
	mov	ds, ax
	add	word ptr [bx], dx
	jmp	@@26
@@21:	mov	ds, ax
	add	word ptr [bx+2], dx
	add	word ptr [bx], cx
	jmp	@@26
@@22:	cmp	byte ptr [di+r_type], RT_FAR_POINTER
	je	@@24
	mov	ds, ax
@@23:	mov	di, word ptr [bx]
	mov	word ptr [bx], dx
	cmp	di, -1
	je	@@26
	mov	bx, di
	jmp	short @@23
@@24:	mov	ds, ax
@@25:	mov	di, word ptr [bx]
	mov	word ptr [bx+2], dx
	mov	word ptr [bx], cx
	cmp	di, -1
	je	@@26
	mov	bx, di
	jmp	short @@25
@@26:	pop	ds
	pop	di
	clc
	ret
; Read module es's resource table from the file to es:di; di moves past it. The five
; routines that follow do the same for the other tables.
READ_RESOURCE_TABLE:	mov	cx, word ptr es:[ne_restab]
	cmp	cx, word ptr es:[ne_rsrctab]
	je	@@1
	mov	bx, word ptr es:[mh_file]
	sub	cx, cx
	mov	dx, word ptr NE_FILE_OFFSET
	add	dx, word ptr es:[ne_rsrctab]
	adc	cx, cx
	mov	ax, DOS_SEEK*256
	int	21h
	jb	@@2
	mov	bx, word ptr es:[mh_file]
	mov	cx, word ptr es:[ne_restab]
	sub	cx, word ptr es:[ne_rsrctab]
	mov	dx, di
	push	ds
	mov	ax, es
	mov	ds, ax
	mov	ax, DOS_READ*256
	int	21h
	pop	ds
	jb	@@2
	add	di, cx
@@1:	clc
	ret
@@2:	ret
; Read the resident name table to es:di.
READ_RESIDENT_NAMES:	mov	cx, word ptr es:[ne_modtab]
	cmp	cx, word ptr es:[ne_restab]
	je	@@1
	mov	bx, word ptr es:[mh_file]
	sub	cx, cx
	mov	dx, word ptr NE_FILE_OFFSET
	add	dx, word ptr es:[ne_restab]
	adc	cx, cx
	mov	ax, DOS_SEEK*256
	int	21h
	jb	@@2
	mov	bx, word ptr es:[mh_file]
	mov	cx, word ptr es:[ne_modtab]
	sub	cx, word ptr es:[ne_restab]
	mov	dx, di
	push	ds
	mov	ax, es
	mov	ds, ax
	mov	ax, DOS_READ*256
	int	21h
	pop	ds
	jb	@@2
	add	di, cx
@@1:	clc
	ret
@@2:	stc
	ret
; Read the module reference table to es:di.
READ_MODULE_REFS:	mov	cx, word ptr es:[ne_imptab]
	cmp	cx, word ptr es:[ne_modtab]
	je	@@1
	mov	bx, word ptr es:[mh_file]
	sub	cx, cx
	mov	dx, word ptr NE_FILE_OFFSET
	add	dx, word ptr es:[ne_modtab]
	adc	cx, cx
	mov	ax, DOS_SEEK*256
	int	21h
	jb	@@2
	mov	bx, word ptr es:[mh_file]
	mov	cx, word ptr es:[ne_imptab]
	sub	cx, word ptr es:[ne_modtab]
	mov	dx, di
	push	ds
	mov	ax, es
	mov	ds, ax
	mov	ax, DOS_READ*256
	int	21h
	pop	ds
	jb	@@2
	add	di, cx
@@1:	clc
	ret
@@2:	stc
	ret
; Read the imported name table (up to the entry table) to es:di.
READ_IMPORTED_NAMES:	mov	bx, word ptr es:[mh_file]
	sub	cx, cx
	mov	dx, word ptr NE_FILE_OFFSET
	add	dx, word ptr es:[ne_imptab]
	adc	cx, cx
	cmp	dx, word ptr es:[ne_nrestab]
	jne	@@1
	cmp	cx, word ptr es:[ne_nrestab+2]
	je	@@2
@@1:	mov	ax, DOS_SEEK*256
	int	21h
	jb	@@3
	mov	bx, word ptr es:[mh_file]
	mov	cx, word ptr es:[ne_enttab]
	sub	cx, word ptr es:[ne_imptab]
	mov	dx, di
	push	ds
	mov	ax, es
	mov	ds, ax
	mov	ax, DOS_READ*256
	int	21h
	pop	ds
	jb	@@3
	add	di, cx
@@2:	clc
	ret
@@3:	stc
	ret
; Read the nonresident name table to es:di.
READ_NONRESIDENT_NAMES:	mov	cx, word ptr es:[ne_cbnrestab]
	cmp	cx, 0
	je	@@1
	mov	bx, word ptr es:[mh_file]
	mov	cx, word ptr es:[ne_nrestab+2]
	mov	dx, word ptr es:[ne_nrestab]
	mov	ax, DOS_SEEK*256
	int	21h
	jb	@@2
	mov	bx, word ptr es:[mh_file]
	mov	cx, word ptr es:[ne_cbnrestab]
	mov	dx, di
	push	ds
	mov	ax, es
	mov	ds, ax
	mov	ax, DOS_READ*256
	int	21h
	pop	ds
	jb	@@2
	add	di, cx
@@1:	clc
	ret
@@2:	stc
	ret
; Read the entry table to es:di.
READ_ENTRY_TABLE:	mov	cx, word ptr es:[ne_cbenttab]
	cmp	cx, 0
	je	@@1
	mov	bx, word ptr es:[mh_file]
	sub	cx, cx
	mov	dx, word ptr NE_FILE_OFFSET
	add	dx, word ptr es:[ne_enttab]
	adc	cx, cx
	mov	ax, DOS_SEEK*256
	int	21h
	jb	@@2
	mov	bx, word ptr es:[mh_file]
	mov	cx, word ptr es:[ne_cbenttab]
	mov	dx, di
	push	ds
	mov	ax, es
	mov	ds, ax
	mov	ax, DOS_READ*256
	int	21h
	pop	ds
	jb	@@2
	add	di, cx
@@1:	clc
	ret
@@2:	stc
	ret
; For a library with segments loaded, far-call its entry point once. When it does not
; return 1, print the result in hex with the module name.
CALL_LIBRARY_INIT:	test	word ptr es:[ne_flags], NF_LIBRARY
	je	@@1
	cmp	byte ptr es:[mh_init_done], 0
	jne	@@1
	cmp	byte ptr es:[mh_loaded_count], 0
	je	@@1
	mov	ax, word ptr es:[ne_cs]
	cmp	ax, 0
	je	@@1
	push	ds
	push	es
	push	si
	call	SEGMENT_HANDLE
	inc	byte ptr es:[mh_init_done]
	push	ax
	push	word ptr es:[ne_ip]
	mov	bp, sp
	call	dword ptr [bp]
	add	sp, 4
	pop	si
	pop	es
	pop	ds
	cmp	ax, 1
	jne	@@2
@@1:	clc
	ret
@@2:	pusha
	mov	byte ptr es:[mh_init_done], 0
	call	@@5
	mov	di, offset ERROR_MODULE_NAME
	mov	si, mh_filename
@@3:	mov	al, byte ptr es:[si]
	cmp	al, 0
	je	@@4
	mov	byte ptr [di], al
	inc	si
	inc	di
	jmp	short @@3
@@4:	mov	byte ptr [di], '$'
	mov	ax, offset msgErrorCode
	call	REPORT_ERROR
	popa
	mov	ax, offset msgDllInitError
	stc
	ret
; Write ax as four hex digits to ERROR_CODE_HEX.
@@5:	pusha
	mov	word ptr LIBRARY_INIT_RESULT, ax
	mov	di, offset ERROR_CODE_HEX
	mov	cx, 4
@@7:	mov	ax, word ptr LIBRARY_INIT_RESULT
	and	ax, 15
	add	ax, '0'
	cmp	ax, '9'
	jle	@@6
	add	ax, 'A'-'9'-1
@@6:	mov	dx, ax
	mov	byte ptr [di+3], dl
	shr	word ptr LIBRARY_INIT_RESULT, 4
	dec	di
	loop	@@7
	popa
	ret
; Load each module named in module es's module reference table, as name.DLL.
LOAD_REFERENCED_MODULES:	mov	cx, word ptr es:[ne_imptab]
	sub	cx, word ptr es:[ne_modtab]
	cmp	cx, 0
	je	@@3
	shr	cx, 1
	mov	si, word ptr es:[mh_modtab]
	inc	word ptr MODULE_NUMBER
@@2:	push	cx
	push	si
	mov	ax, word ptr es:[si]
	mov	si, word ptr es:[mh_imptab]
	add	si, ax
	sub	cx, cx
	mov	cl, byte ptr es:[si]
	inc	si
	mov	di, offset FILENAME_BUFFER
@@1:	mov	al, byte ptr es:[si]
	mov	byte ptr [di], al
	inc	di
	inc	si
	loop	@@1
	mov	si, offset dllExtension
	mov	cx, 5
	push	es
	mov	ax, ds
	mov	es, ax
	rep movsb
	pop	es
	push	es
	mov	ax, ds
	mov	dx, offset FILENAME_BUFFER
	call	LOAD_MODULE
	pop	es
	jb	@@4
	pop	si
	inc	si
	inc	si
	pop	cx
	loop	@@2
	dec	word ptr MODULE_NUMBER
@@3:	clc
	ret
@@4:	pop	si
	pop	cx
	stc
	ret
; Call the WEP of every library in MODULE_LIST (at exit).
CALL_ALL_WEPS:	mov	cx, word ptr MODULE_COUNT
	cmp	cx, 0
	je	@@3
	mov	si, word ptr MODULE_LIST_PTR_2
@@2:	mov	es, word ptr [si]
	test	word ptr es:[ne_flags], NF_LIBRARY
	je	@@1
	call	CALL_WEP
@@1:	inc	si
	inc	si
	loop	@@2
@@3:	clc
	ret
; Far-call module es's exported WEP, when its initialization ran.
CALL_WEP:	cmp	byte ptr es:[mh_init_done], 0
	je	@@2
	push	si
	push	cx
	mov	si, offset wepName
	call	FIND_RESIDENT_NAME
	jb	@@1
	call	ConvertOrdNumToSelectorOffset
	push	es
	push	ds
	push	ax
	push	bx
	mov	bp, sp
	call	dword ptr [bp]
	add	sp, 4
	pop	ds
	pop	es
	mov	byte ptr es:[mh_init_done], 0
@@1:	pop	cx
	pop	si
@@2:	ret
; Find the counted name at ds:si in module es's resident name table. Returns ax = its
; ordinal; carry when it is not there.
FIND_RESIDENT_NAME:	push	di
	push	cx
	mov	di, word ptr es:[mh_restab]
@@1:	push	si
	sub	cx, cx
	mov	cl, byte ptr es:[di]
	cmp	cx, 0
	je	@@3
	inc	di
	repe cmpsb
	je	@@2
	add	di, cx
	add	di, 2
	pop	si
	jmp	short @@1
@@2:	mov	ax, word ptr es:[di]
	pop	si
	pop	cx
	pop	di
	clc
	ret
@@3:	pop	si
	pop	cx
	pop	di
	stc
	ret
; EXETABLES:ConvertOrdNumToSelectorOffset: walk module es's entry table to ordinal ax.
; Returns ax = selector (SEGMENT_HANDLE), bx = offset.
ConvertOrdNumToSelectorOffset:	push	cx
	push	dx
	push	si
	push	di
	and	ax, 0FFh
	cmp	ax, 0
	je	@@5
	mov	si, word ptr es:[mh_enttab]
	mov	dx, 1
	xor	cx, cx
@@2:	mov	cl, byte ptr es:[si]	; a bundle: its entry count
	cmp	cx, 0
	je	@@5
	inc	si
	mov	di, si
	inc	si
	mov	bx, 3
	cmp	byte ptr es:[di], ENTRY_MOVABLE	; type: 0FFh movable (6-byte entries), else the segment (3-byte entries)
	jne	@@1
	add	bx, 3
@@1:	cmp	ax, dx
	je	@@3
	add	si, bx
	inc	dx
	loop	@@1
	jmp	short @@2
@@3:	xor	ax, ax
	mov	al, byte ptr es:[di]
	mov	bx, word ptr es:[si+1]	; fixed entry: flags, offset
	cmp	al, ENTRY_MOVABLE
	jne	@@4
	mov	al, byte ptr es:[si+3]	; movable entry: flags, int 3Fh, segment, offset
	mov	bx, word ptr es:[si+4]	; its offset
@@4:	call	SEGMENT_HANDLE
	pop	di
	pop	si
	pop	dx
	pop	cx
	clc
	ret
@@5:	pop	di
	pop	si
	pop	dx
	pop	cx
	mov	bx, 0FFFFh
	mov	ax, offset msgBadOrdinal
	stc
	ret
; EXCEPTION_11_HANDLER:PMtoRMCallTHUNK: a far call through a real-mode segment's thunk
; selector faulted. Call the real-mode segment through DPMI 301h, copying the two words on
; the caller's stack (the second turned from a selector into a paragraph), return its ax
; and dx and step the caller past the 5-byte call. rm_ip is never set: the call goes to
; offset 0 of the segment (inferred).
PMtoRMCallTHUNK:	mov	ax, word ptr es:[si+se_rm_seg]
	push	es
	push	di
	push	si
	push	ds
	push	ds
	pop	es
	mov	di, offset RMCALL_REGS
	mov	word ptr es:[di+rm_cs], ax
	lds	si, dword ptr [bp+EXC_IP]
	cmp	byte ptr [si], OP_CALL_FAR
	jne	EXC0B_NOT_CALL
	pop	ds
	pop	si
	push	bp
	mov	ax, ss
	mov	bx, word ptr [bp+EXC_SS]
	mov	bp, word ptr [bp+EXC_SP]
	mov	ss, bx
	mov	cx, word ptr [bp]	; the two words the caller pushed
	mov	bx, word ptr [bp+2]
	mov	ss, ax
	pop	bp
	push	cx
	call	SELECTOR_PARAGRAPH
	pop	cx
	jb	EXC0B_NO_SEGMENT
	push	bx
	push	cx
	mov	cx, 2
	xor	bx, bx
	mov	ax, DPMI_CALL_REAL_FAR
	int	31h
	jb	EXC0B_BAD_SEGMENT
	add	sp, 4
	mov	ax, word ptr es:[di+rm_eax]
	mov	dx, word ptr es:[di+rm_edx]
	add	word ptr [bp+EXC_IP], 5	; past the instruction
	clc
; The exits of PMtoRMCallTHUNK.
EXC0B_RETURN:	pop	di
	pop	es
	ret
EXC0B_NO_SEGMENT:	mov	ax, offset msgThunkSelector
	stc
	jmp	short EXC0B_RETURN
EXC0B_BAD_SEGMENT:	mov	ax, offset msgThunkCall
	add	sp, 4
	stc
	jmp	short EXC0B_RETURN
EXC0B_NOT_CALL:	mov	ax, offset msgThunkNotCall
	stc
	jmp	short EXC0B_RETURN
; Selector bx to the paragraph of its base, in bx; carry when the base is not on a paragraph.
SELECTOR_PARAGRAPH:	mov	ax, DPMI_GET_BASE
	int	31h
	jb	@@1
	mov	ax, dx
	mov	dx, cx
	mov	bx, 10h
	div	bx
	cmp	dx, 0
	jne	@@1
	mov	bx, ax
	clc
@@1:	ret
_TEXT	ends

_DATA	segment byte public 'DATA'
	assume	cs:_DATA,ds:_DATA
SELECTOR_INCREMENT	dw	0	; DPMI function 3
DPMI_PROCESSOR	dw	0	; from INT 2Fh 1687h
DPMI_VERSION	dw	0
DPMI_FREE_INFO	db	48 dup (0)	; DPMI function 500h
msgInitError	db	13, 10, 'INITIAL: Error in loader initialization -- loading process terminated$'
msgBadRequest	db	13, 10, 'INTERRUPT_2F_HOOK: Invalid request code$'
msgFreeInfoError	db	13, 10, 'INTERRUPT_2F_HOOK: Get Available Memory Error$'
msgShrinkError	db	13, 10, 'INITIAL: Shrink Error$'
NE_HEADER	NEHDR	<>	; the NE header of the file being loaded
	db	40h dup (0)
FILE_BUFFER	db	3Ch dup (0)	; the MZ header, then the file's segment table
MZ_LFANEW	dd	0	; MZ: offset of the NE header
	db	FILE_BUFFER_SIZE - 40h dup (0)
FILENAME_BUFFER	db	40 dup (0)	; the name of the module to load
NE_FILE_OFFSET	dw	0
PSP_SEGMENT	dw	0
DATA_SELECTOR	dw	0
MODULE_LIST_BASE	dw	0	; = MODULE_LIST
MODULE_BLOCK_SIZE	dw	0
ARGS_START	dw	0	; the arguments after the program name
ARGS_LENGTH	dw	0
NAME_HAS_DOT	dw	0
msgAborted	db	13, 10, 'Error: loading process aborted', 13, 10, '$'
MODULE_COUNT	dw	0
MODULE_LIST_NEXT	dw	0
MODULE_LIST	dw	40 dup (0)	; the module block selectors, in load order
msgBanner	db	13, 10, 'DPMI Loader Version 1.000 Copyright (c) 1991 Borland International', 13, 10, '$'
	db	' $*$*$*', 5, 2, 0, 0	; unreferenced
loaderName	db	'DPMI LOADER', 0, 0
msgThunkSelector	db	13, 10, 'EXCEPTION_11_HANDLER:PMtoRMCallTHUNK:ConvertDOSSelectorToDOSSegmentAddressError$'
msgThunkCall	db	13, 10, 'EXCEPTION_11_HANDLER:PMtoRMCallTHUNK:DPMICallRealModeProcedureError$'
msgThunkNotCall	db	13, 10, 'EXCEPTION_11_HANDER:PMtoRMCallTHUNK:InvalidTHUNKInstruction$'
msgBadOrdinal	db	13, 10, 'EXETABLES:ConvertOrdNumToSelectorOffset:InvalidOrdinalNumber$'
msgAllocError	db	13, 10, 'xxxALLOC:AllocateMemory:MemoryAllocationError$'
msgFreeError	db	13, 10, 'xxxALLOC:DeallocateMemory:MemoryDeallocationError$'
msgSelectorError	db	13, 10, 'DPMIALLOC:AllocateLDT:GetLDTError$'
msgRightsError	db	13, 10, 'DPMIALLOC:AllocateLDT:SetLDTAccessError$'
msgLimitError	db	13, 10, 'DPMIALLOC:SetupLDT:SetLDTLimitError$'
msgBaseError	db	13, 10, 'DPMIALLOC:SetupLDT:SetLDTAddressError$'
msgDllInitError	db	' -- DLL Initialization Error$'
msgNoRelocations	db	13, 10, 'RELOCATE:FixIt:Relocatable code has zero relocations$'
msgNameNotFound	db	13, 10, 'RELOCATE:FixIt:Unable to find imported name in resident name table$'
msgBadRelocation	db	13, 10, 'RELOCATE:FixIt:Invalid Fix Up Type in relocation table$'
msgSaveBaseError	db	13, 10, 'DPMILDT:SaveSegmentInfo:Failed to set segment base address$'
msgSaveLimitError	db	13, 10, 'DPMILDT:SaveSegmentInfo:Failed to set segment limit$'
msgGetBaseError	db	13, 10, 'DPMILDT:GetSegmentInfo:Failed to get segment base address$'
msgNotNE	db	13, 10, 'Invalid format -- tlink with /2 option', 13, 10, '$'
msgTooManySegments	db	13, 10, 'Cannot load EXE file with more than 85 segments', 13, 10, '$'
msgNoSegments	db	13, 10, 'JLOADER:CheckSegTableSpace: 0 segments in EXE file', 13, 10, '$'
msgNoMemory	db	13, 10, 'Cannot allocate required memory', 13, 10, '$'
msgNoSelectors	db	13, 10, 'Cannot allocate LDT', 13, 10, '$'
msgNoFilename	db	13, 10, 'Missing filename', 13, 10, '$'
msgGetDescriptorError	db	13, 10, 'DPMISETP: Cannot get descriptor', 13, 10, '$'
msgSetDescriptorError	db	13, 10, 'DPMISETP: Cannot set descriptor access rights', 13, 10, '$'
msgSegmentLoadError	db	13, 10, 'JLOADER: Error while loading segment', 13, 10, '$'
msgTableSizeError	db	13, 10, 'JLOADER: Inconsistent Module Table size', 13, 10, '$'
; One message, printed whole by REPORT_ERROR with a digit in each of the four slots.
msgDosError	db	13, 10, 'DOS V3.30 Error (pp 6-42 thru 6-46/Technical Ref Manual', 13, 10, '  Extended Error Code '
DOSERR_CODE	db	0, 0
msgDosClass	db	13, 10, '  Error Class '
DOSERR_CLASS	db	0, 0
msgDosAction	db	13, 10, '  Suggested Action '
DOSERR_ACTION	db	0, 0
msgDosLocus	db	13, 10, '  Locus '
DOSERR_LOCUS	db	0, 0
	db	13, 10, '$', 0, 0, 0, 0, 0, 0, 0
BLOCK_SIZE_HIGH	dw	0	; AllocateMemory: size, also the limit SetupLDT sets
BLOCK_SIZE	dw	0
BLOCK_LINEAR_HIGH	dw	0	; and the linear address
BLOCK_LINEAR	dw	0
DATA_RIGHTS	dw	12h	; data, read/write, not present
CODE_RIGHTS	dw	1Ah	; code, readable, not present
DPMI_ENTRY	dw	0	; the DPMI host's mode switch
DPMI_ENTRY_SEGMENT	dw	0
msgNoDpmi	db	13, 10, 'Error getting protected mode entry point$'
msgNoHostMemory	db	13, 10, 'Error allocating memory for DOS extender$'
msgSwitchError	db	13, 10, 'Error switching to protected mode$'
	db	6 dup (0)
DESCRIPTOR_BUFFER	db	5 dup (0)	; DPMI function 11
DESCRIPTOR_ACCESS	dw	0	; its access rights bytes
	db	0
SELECTOR_1	dw	0	; MARK_PRESENT, TOGGLE_PRESENT
SELECTOR_2	dw	0
	db	820 dup (0)
msgDemandLoad	db	13, 10, 'LOADMODULE:DemandLoad Segment$'	; unreferenced, like the next two
msgBeginLoad	db	13, 10, 'LOADMODULE:Begin Loading$'
msgSegment	db	13, 10, 'LOADMODULE:Segment ', 0
	db	0, '$'
	db	141 dup (0)
RELOC_BUFFER	db	RELOC_BUFFER_SIZE dup (0)	; relocation records, a buffer-load at a time
RELOCATION_COUNT	dw	0
RELOCATION_POINTER	dw	0
RELOCATION_FILE	dw	0
MODULE_LIST_PTR	dw	MODULE_LIST
; The values of the floating-point OS fixups (r_index 1-9): FIARQQ, FISRQQ, FICRQQ, FIERQQ,
; FIDRQQ, FIWRQQ, FJARQQ, FJSRQQ, FJCRQQ (inferred from the values, which are the emulator's).
OSFIXUP_VALUES	dw	0FE32h, 0632h, 0E32h, 1632h, 5C32h, 0A23Dh, 4000h, 8000h, 0C000h
	db	14 dup (0)
wepName	db	'WEP'
dllExtension	db	'.DLL', 0
MODULE_LIST_PTR_2	dw	MODULE_LIST
MODULE_NUMBER	dw	0	; module references are counted from here
; One message: 'Error code:', four hex digits, a space and the module name.
msgErrorCode	db	13, 10, 'Error code:'
ERROR_CODE_HEX	db	4 dup (0)
	db	' '
ERROR_MODULE_NAME	db	40 dup (0)
LIBRARY_INIT_RESULT	dw	0
	db	8 dup (0)
RMCALL_REGS	RMCALL	<>
_DATA	ends

_STACK	segment byte stack 'STACK'
	assume	cs:_STACK,ds:_DATA
	db	320h dup (?)
_STACK	ends
	end	start
