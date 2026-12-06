	.286p
	locals
; The fields this module names by equ, by where they are (the word after the semicolon):
;   COMM_AREA: the communication area shared with the driver (the kernel's selector 28h, the driver's S5FD)
;   LOW_MEMORY: the interrupt vectors and BIOS data in low memory
;   DRIVER_DATA: the driver's data (S589)
;   ALLOC_TABLE: the allocation table
VCPI_ENTRY_SELECTOR	equ	4Dh	; COMM_AREA: Selector half of the VCPI far entry at 49h, nonzero when the driver runs under VCPI.
IVT_INT67_SEGMENT	equ	19Eh	; LOW_MEMORY: Segment word of the INT 67h vector.
EMS_PT_HANDLE	equ	140h	; DRIVER_DATA: EMS handle whose page holds the VCPI page tables.
EMS_MEM_HANDLE	equ	142h	; DRIVER_DATA: Second EMS handle, the memory taken from EMS, freed on exit.
VCPI_PAGE_TABLE_SEG	equ	14Ah	; DRIVER_DATA: Segment of the page table buffer passed to VCPI and filled by SWITCH_STACK.
ALLOC_TABLE_COUNT	equ	0Eh	; ALLOC_TABLE: Number of 16 byte entries in the allocation table that starts at 10h.

; DESCRIPTOR: an 80286 descriptor (8 bytes), with the two bytes the 80386 gives to the limit's top
; and granularity and to the base's top.
DESCRIPTOR	struc
D_LIMIT	dw	0	; limit, bits 0 to 15
D_BASE_LO	dw	0	; base, bits 0 to 15
D_BASE_MID	db	0	; base, bits 16 to 23
D_ACCESS	db	0	; access byte
D_LIMIT_HI	db	0	; limit bits 16 to 19, 80h the granularity bit
D_BASE_HI	db	0	; base, bits 24 to 31
DESCRIPTOR	ends

S000	segment byte public 'CODE'
S000	ends
S50A	segment para public 'CODE'
S50A	ends
S589	segment para public 'CODE'
S589	ends
S59F	segment para public 'CODE'
S59F	ends
S5AD	segment para public 'CODE'
S5AD	ends
S5ED	segment para public 'CODE'
S5ED	ends
S5FD	segment para public 'CODE'
S5FD	ends
S8EF	segment para public 'CODE'
S8EF	ends
S8F6	segment para public 'CODE'
S8F6	ends
S908	segment para public 'CODE'
S908	ends
S9CF	segment para public 'CODE'
S9CF	ends
S9D2	segment para stack 'CODE'
S9D2	ends
S9F3	segment para public 'CODE'
S9F3	ends
S9FA	segment byte public 'CODE'
S9FA	ends
SBB9	segment para public 'CODE'
SBB9	ends
SD33	segment para public 'BSS'
SD33	ends

	public	HOOK_INT67
	public	SWITCH_STACK
	public	S589_START
	public	S59F_START
	public	S5AD_START
	public	S5ED_START
	public	S5FD_START
	public	S8EF_START
	public	S8F6_START
	public	S908_START
	public	FIND_ALLOCATION
	public	STACK_RETURN
	public	S9F3_START
	extrn	DRIVER_HEADER:byte

S000	segment byte public 'CODE'
	assume	cs:S000

; PIC_REMAP: the interrupt controllers' bases set (BH, BL).
PIC_REMAP:	pushf	;@04F13
	cli	;@04F14
	mov	al, 11h	;@04F15
	out	20h, al	;@04F17
	jmp	short @@1	;@04F19
@@1:	jmp	short @@2	;@04F1B
@@2:	jmp	short @@3	;@04F1D
@@3:	mov	al, bh	;@04F1F
	out	21h, al	;@04F21
	jmp	short @@4	;@04F23
@@4:	jmp	short @@5	;@04F25
@@5:	jmp	short @@6	;@04F27
@@6:	mov	al, 4	;@04F29
	out	21h, al	;@04F2B
	jmp	short @@7	;@04F2D
@@7:	jmp	short @@8	;@04F2F
@@8:	jmp	short @@9	;@04F31
@@9:	mov	al, 1	;@04F33
	out	21h, al	;@04F35
	jmp	short @@10	;@04F37
@@10:	jmp	short @@11	;@04F39
@@11:	jmp	short @@12	;@04F3B
@@12:	mov	al, 11h	;@04F3D
	out	0A0h, al	;@04F3F
	jmp	short @@13	;@04F41
@@13:	jmp	short @@14	;@04F43
@@14:	jmp	short @@15	;@04F45
@@15:	mov	al, bl	;@04F47
	out	0A1h, al	;@04F49
	jmp	short @@16	;@04F4B
@@16:	jmp	short @@17	;@04F4D
@@17:	jmp	short @@18	;@04F4F
@@18:	mov	al, 2	;@04F51
	out	0A1h, al	;@04F53
	jmp	short @@19	;@04F55
@@19:	jmp	short @@20	;@04F57
@@20:	jmp	short @@21	;@04F59
@@21:	mov	al, 1	;@04F5B
	out	0A1h, al	;@04F5D
	jmp	short @@22	;@04F5F
@@22:	jmp	short @@23	;@04F61
@@23:	jmp	short @@24	;@04F63
@@24:	popf	;@04F65
	ret	;@04F66
	db	9 dup (0)	;@04F67

; HOOK_INT67: INT 67h pointed at the driver's EMS handler (when no other is there).
HOOK_INT67:	push	dx	;@04F70
	push	ds	;@04F71
	push	es	;@04F72
	xor	ax, ax	;@04F73
	mov	ds, ax	;@04F75
	cmp	word ptr ds:[IVT_INT67_SEGMENT], seg DRIVER_HEADER	;@04F77
	je	@@1	;@04F7D
	mov	ax, 1	;@04F7F
	jmp	@@2	;@04F82
@@1:	lds	dx, dword ptr cs:DRIVER_HEADER	;@04F85
	mov	ax, 2567h	;@04F8A
	int	21h	;@04F8D
@@2:	mov	ax, S5FD	;@04F8F
	mov	es, ax	;@04F92
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0	;@04F94
	jne	@@3	;@04F9A
	xor	ax, ax	;@04F9C
	jmp	@@4	;@04F9E
@@3:	mov	ax, S589	;@04FA1
	mov	ds, ax	;@04FA4
	mov	dx, word ptr ds:[EMS_PT_HANDLE]	;@04FA6
	mov	ah, 45h	;@04FAA
	int	67h	;@04FAC
	mov	dx, word ptr ds:[EMS_MEM_HANDLE]	;@04FAE
	mov	ah, 45h	;@04FB2
	int	67h	;@04FB4
	xor	ax, ax	;@04FB6
@@4:	pop	es	;@04FB8
	pop	ds	;@04FB9
	pop	dx	;@04FBA
	ret	;@04FBB

; SWITCH_STACK: a switch between the real-mode and protected-mode stacks.
SWITCH_STACK:	push	ax	;@04FBC
	push	bx	;@04FBD
	push	cx	;@04FBE
	push	dx	;@04FBF
	push	es	;@04FC0
	push	ds	;@04FC1
	push	di	;@04FC2
	push	bp	;@04FC3
	sub	sp, 40h	;@04FC4
	mov	bp, sp	;@04FC7
	mov	ax, S589	;@04FC9
	mov	ds, ax	;@04FCC
	mov	bx, 10h	;@04FCE
	mov	cx, word ptr ds:[VCPI_PAGE_TABLE_SEG]	;@04FD1
	shr	cx, 8	;@04FD5
	xor	di, di	;@04FD8
@@1:	mov	ax, 0DE06h	;@04FDA
	int	67h	;@04FDD
	or	dx, 7	;@04FDF
	.386p
	mov	dword ptr [bp+di], edx	;@04FE2
	.286p
	add	di, 4	;@04FE5
	inc	cx	;@04FE8
	dec	bx	;@04FE9
	cmp	bx, 0	;@04FEA
	jne	@@1	;@04FED
	mov	dx, word ptr ds:[EMS_PT_HANDLE]	;@04FEF
	mov	ah, 47h	;@04FF3
	int	67h	;@04FF5
	mov	di, cx	;@04FF7
	sub	di, 10h	;@04FF9
	shl	di, 2	;@04FFC
	add	di, 1000h	;@04FFF
	mov	es, word ptr ds:[VCPI_PAGE_TABLE_SEG]	;@05003
	push	cx	;@05007
	push	bx	;@05008
	mov	dx, word ptr ds:[EMS_PT_HANDLE]	;@05009
	mov	bx, 0	;@0500D
	mov	al, 0	;@05010
	mov	ah, 44h	;@05012
	int	67h	;@05014
	pop	bx	;@05016
	pop	cx	;@05017
	push	ss	;@05018
	pop	ds	;@05019
	mov	si, bp	;@0501A
	cld	;@0501C
	mov	cx, 20h	;@0501D
	rep movsw	;@05020
	mov	ax, S589	;@05022
	mov	ds, ax	;@05025
	mov	dx, word ptr ds:[EMS_PT_HANDLE]	;@05027
	mov	ah, 48h	;@0502B
	int	67h	;@0502D
	mov	byte ptr cs:DRIVER_HEADER+4, 0	;@0502F
	add	sp, 40h	;@05035
	pop	bp	;@05038
	pop	di	;@05039
	pop	ds	;@0503A
	pop	es	;@0503B
	pop	dx	;@0503C
	pop	cx	;@0503D
	pop	bx	;@0503E
	pop	ax	;@0503F
	ret	;@05040
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@05041
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'VDISK', 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 2Eh, 0FFh, 2Eh, 2Fh, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
S000	ends

S9CF	segment para public 'CODE'
	assume	cs:S9CF

; FIND_ALLOCATION: a memory allocation of the owner DX found in the table in SBB9.
FIND_ALLOCATION:	push	ax	;@09CF0
	push	cx	;@09CF1
	push	ds	;@09CF2
	push	si	;@09CF3
	push	es	;@09CF4
	push	di	;@09CF5
	mov	ax, SBB9	;@09CF6
	mov	ds, ax	;@09CF9
	mov	cx, word ptr ds:[ALLOC_TABLE_COUNT]	;@09CFB
	jcxz	@@3	;@09CFF
	mov	si, 10h	;@09D01
@@1:	cmp	word ptr [si+7], dx	;@09D04
	jne	@@2	;@09D07
	cmp	word ptr [si+9], bx	;@09D09
	jne	@@2	;@09D0C
	mov	cx, 10h	;@09D0E
	cld	;@09D11
	rep movsb	;@09D12
	stc	;@09D14
	jmp	short $+0Bh	; to STACK_RETURN	;@09D15
	db	90h	;@09D17
@@2:	add	si, 10h	;@09D18
	loop	@@1	;@09D1B
@@3:	clc	;@09D1D
	jmp	short $+2	; to STACK_RETURN	;@09D1E
S9CF	ends

S589	segment para public 'CODE'
	assume	cs:S589
; S589: the driver's data (DRIVER_DATA; the other modules name its fields by equates). It starts
; with the GDT for INT 15h function 87h block moves (six descriptors), and holds the parameter
; block for the kernel from A1h, after its marker '!!PARAM-BLOCK!!'.
S589_START	DESCRIPTOR	<>	; 00h	;@05890
	DESCRIPTOR	<>	; 08h
	DESCRIPTOR	<0FFFFh, 0, 10h, 93h, 0, 0>	; 10h: the source (MOVE_SRC_BASE at 12h)
	DESCRIPTOR	<0FFFFh, 0, 0, 93h, 0, 0>	; 18h: the destination (MOVE_DST_BASE at 1Ah)
	DESCRIPTOR	<>	; 20h
	DESCRIPTOR	<>	; 28h
	db	'MICROSOFT', 0, 'VDISK', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	'!!PARAM-BLOCK!!'
PARAM_BLOCK	db	4, 2, 2, 2, 2, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	; A1h: copied to the communication area's 58h (COMM_KERNEL_PARAMS), the kernel's KD_PARAMS
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 10h, 0, 0, 1, 0, 0, 0, 1, 0
	db	1, 0, 4, 0, 0, 0, 40h, 0, 0, 50h, 0, 0, 60h, 0, 0, 70h, 0, 0, 0, 0, 0
	db	0D0h, 0, 0, 0, 0, 0, 0, 2, 0, 0, 40h, 0, 1, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0
	db	0, 0, 0, 40h, 0, 0, 0, 0, 3Ch, 0, 0, 0, 0, 0, 0, 10h, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 70h, 0, 0, 0, 0
	db	0, 0, 0, 0, 0
S589	ends

S59F	segment para public 'CODE'
	assume	cs:S59F
S59F_START	db	'Sorry, cannot move kernel high on FMR system', 0Dh, 0Ah, 24h	;@059F0
	db	0, 0, 0FFh, 0FFh, 'Opening trace file..$. file already open', 0Dh
	db	0Ah, '$CREATE error $ ', 0Dh, 0Ah, '$. [ok]', 0Dh, 0Ah, 24h, 0
	db	0, 0, 0, 0, 0, 0, 'System: $', 0, 0, 0, 0, 0, 0, 0, 'Unknown A20 Enable method requested'
	db	0Dh, 0Ah, '$Unknown A20 Disable method requested', 0Dh, 0Ah, 24h
	db	0, 0, 0
S59F	ends

S5AD	segment para public 'CODE'
	assume	cs:S5AD
; S5AD: the GDT (selector 8 is its alias), 80h descriptors; DESCRIPTORS_INIT and the kernel fill in
; the bases and limits.
S5AD_START	DESCRIPTOR	<>	; 00h	;@05AD0
	DESCRIPTOR	<3FFh, 0, 0, 92h, 0, 0>	; 08h: the GDT alias
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; 10h: the communication area (64K)
	DESCRIPTOR	<0, 0, 0, 90h, 0, 0>	; 18h
	DESCRIPTOR	<0FFFFh, 0, 0, 9Ah, 0, 0>	; 20h: the kernel's code
	DESCRIPTOR	<2F1Fh, 0, 0, 92h, 0, 0>	; 28h: the communication area
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; 30h: the movable window
	DESCRIPTOR	<0, 0, 0, 92h, 0, 0>	; 38h: the kernel's data
	DESCRIPTOR	<0FFFEh, 400h, 0, 0F2h, 0, 0>	; 40h
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; 48h: the kernel's code, writable
	DESCRIPTOR	<0, 0, 0, 0F2h, 0, 0>	; 50h
	DESCRIPTOR	<0FFFFh, 0, 0, 0FAh, 0, 0>	; 58h: K226
	DESCRIPTOR	<7FFh, 0, 0, 92h, 0, 0>	; 60h: the IDT alias
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; 68h: the driver's protected-mode stack (S8EF)
	DESCRIPTOR	<4000h, 8000h, 0Bh, 0F2h, 0, 0>	; 70h
	DESCRIPTOR	<4000h, 0, 0Bh, 0F2h, 0, 0>	; 78h
	DESCRIPTOR	<>	; 80h
	DESCRIPTOR	<0FFFFh, 0, 0, 9Ah, 0, 0>	; 88h
	DESCRIPTOR	<0, 0, 0, 92h, 0, 0>	; 90h: the kernel's start-up stack
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; 98h
	DESCRIPTOR	<0FFFFh, 0, 0, 0FAh, 0, 0>	; A0h
	DESCRIPTOR	<0, 20h, 0, 0E4h, 0, 0>	; A8h: a call gate (made at start)
	DESCRIPTOR	<4000h, 0, 0Bh, 0F2h, 0, 0>	; B0h
	DESCRIPTOR	<4000h, 8000h, 0Bh, 0F2h, 0, 0>	; B8h
	DESCRIPTOR	<0FFFFh, 0, 0Fh, 0F2h, 0, 0>	; C0h
	DESCRIPTOR	<0FFFFh, 0, 7, 0F2h, 0, 0>	; C8h
	DESCRIPTOR	<3FFh, 0, 0, 92h, 0, 0>	; D0h: the GDT
	DESCRIPTOR	<7FFh, 0, 0, 92h, 0, 0>	; D8h: the IDT
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; E0h
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; E8h
	DESCRIPTOR	<0, 0, 0, 92h, 0, 0>	; F0h
	DESCRIPTOR	<>	; F8h
	DESCRIPTOR	<0FFFFh, 0, 0, 9Ah, 0, 0>	; 100h: K226 as code (INT_STUBS)
	DESCRIPTOR	<0FFFFh, 0, 0, 9Ah, 0, 0>	; 108h
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; 110h
	DESCRIPTOR	<0FFFFh, 0, 0, 9Ah, 0, 0>	; 118h: the driver's code
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; 120h: the driver's code
	DESCRIPTOR	<0FFFFh, 0, 0, 9Ah, 0, 0>	; 128h
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; 130h
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; 138h
	DESCRIPTOR	<0FFFFh, 0, 0, 89h, 0, 0>	; 140h
	DESCRIPTOR	57h dup (<>)	; 148h to 3F8h
S5AD	ends

S5ED	segment para public 'CODE'
	assume	cs:S5ED
S5ED_START	db	100h dup (0)	;@05ED0
S5ED	ends

S5FD	segment para public 'CODE'
	assume	cs:S5FD
S5FD_START	db	2F20h dup (0)	;@05FD0
S5FD	ends

S8EF	segment para public 'CODE'
	assume	cs:S8EF
S8EF_START	db	70h dup (0)	;@08EF0
S8EF	ends

S8F6	segment para public 'CODE'
	assume	cs:S8F6
; S8F6: TRACE_MESSAGE's table: for message n (from 1) at (n-1)*3, a byte TRACE_MESSAGE does not
; read (0, 1 or 2), and the offset of its text in S908.
TMSG	macro	kind, text
	db	kind
	dw	offset text
	endm
S8F6_START	label	byte
	TMSG	2, TM_PAGING_MUST_BE_ENABLED	; 01h: Paging must be enabled	;@08F60
	TMSG	0, TM_CANNOT_ENABLE_A20	; 02h: Cannot enable A20
	TMSG	0, TM_S_PARAMETER_OBSOLETE_IGNO	; 03h: %s parameter obsolete, ignored
	TMSG	1, TM_UNRECOGNIZED_MONITOR_TYPE	; 04h: Unrecognized monitor type
	TMSG	2, TM_NEED_VALUE_FOR_S	; 05h: Need value for %s parameter
	TMSG	2, TM_HEX_VALUE_TOO_BIG	; 06h: Hex value too big for %s parameter
	TMSG	2, TM_DECIMAL_VALUE_TOO_BIG	; 07h: Decimal value too big for %s parameter
	TMSG	1, TM_UNABLE_TO_OPEN_FILE	; 08h: Unable to open file %s
	TMSG	2, TM_INVALID_VALUE_FOR_S	; 09h: Invalid value for %s parameter
	TMSG	2, TM_BAD_PARAMETER_S	; 0Ah: Bad parameter: %s
	TMSG	2, TM_INVALID_CHARACTER_IN_VALU	; 0Bh: Invalid character in value for %s parameter
	TMSG	2, TM_NO_GDT_SELECTORS_AVAILABL	; 0Ch: No GDT selectors available
	TMSG	2, TM_AMBIGUOUS_ABBREVIATION_CH	; 0Dh: Ambiguous abbreviation -- choices are:
	TMSG	0, TM_KERNEL_NOT_INSTALLED	; 0Eh: Kernel not installed
	TMSG	0, TM_FAILED_TO_INITIALIZE_KERN	; 0Fh: Failed to initialize kernel
	TMSG	0, TM_ERROR_PROCESSING_PARAMETE	; 10h: Error processing parameters, no action taken
	TMSG	0, TM_KERNEL_INSTALLED	; 11h: Kernel installed
	TMSG	0, TM_KERNEL_REMOVED	; 12h: Kernel removed
	TMSG	0, TM_KERNEL_ALREADY_INSTALLED_	; 13h: Kernel already installed -- please remove and reinstall
	TMSG	0, TM_TRACE_BUFFER_ALREADY_ALLO	; 14h: Trace buffer already allocated
	TMSG	0, TM_APPLICATION_ACCESSES_VECT	; 15h: Application accesses vector %x
	TMSG	1, TM_ENVIRONMENT_TOO_LARGE_TO	; 16h: Environment too large to copy; truncated
	TMSG	2, TM_FAILED_TO_GET_BASE	; 17h: Failed to get base packet
	TMSG	2, TM_PACKET_CONTAINS_BAD_DATA	; 18h: Packet contains bad data: %x
	TMSG	2, TM_PACKET_IS_INVALID_X	; 19h: Packet is invalid: %x
	TMSG	0, TM_RECEIVED_TEST_PACKET	; 1Ah: Received test packet
	TMSG	2, TM_BASE_RECEIVED_BAD_DOS	; 1Bh: Base received bad DOS packet
	TMSG	2, TM_ERROR_IN_COPY_BASE	; 1Ch: Error in copy (base to packet)
	TMSG	2, TM_ERROR_IN_COPY_BASE_2	; 1Dh: Error in copy (base to base)
	TMSG	2, TM_HUMMINGBOARD_QUEUE_NOT_EM	; 1Eh: Hummingboard queue not empty
	TMSG	2, TM_BASE_QUEUE_NOT_EMPTY	; 1Fh: Base queue not empty
	TMSG	2, TM_ERROR_WHILE_UNLOCKING_COM	; 20h: Error while unlocking communication area
	TMSG	2, TM_COMMUNICATION_RESOURCES_E	; 21h: Communication resources exhausted
	TMSG	2, TM_COMM_DATA_BUFFER_IS	; 22h: Comm data buffer is too large: %x
	TMSG	2, TM_PACKET_NOT_EXPECTED	; 23h: Packet not expected
	TMSG	2, TM_NESTED_INTERRUPT_FAILURE	; 24h: Nested interrupt failure
	TMSG	2, TM_DETECTED_SPURIOUS_DEBUG_E	; 25h: Detected spurious debug exception at %x%x
	TMSG	2, TM_IRET_NOT_INSIDE_INTERRUPT	; 26h: IRET not inside interrupt
	TMSG	2, TM_APPLICATION_REQUESTED_AN_	; 27h: Application requested an unsupported service
	TMSG	2, TM_UNSUPPORTED_DOS_FUNCTION_	; 28h: Unsupported DOS function requested: %x
	TMSG	2, TM_UNSUPPORTED_SERVICE_REQUE	; 29h: Unsupported service requested: %x%xat %x%x
	TMSG	2, TM_FCB_I_O_FUNCTION	; 2Ah: FCB I/O function has record size above 4kb
	TMSG	2, TM_PROTECTED_MODE_SETVEC_NOT	; 2Bh: Protected mode SETVEC not supported
	TMSG	2, TM_CANNOT_ACCESS_VECTOR	; 2Ch: Cannot access vector
	TMSG	2, TM_UNSUPPORTED_DISKETTE_CALL	; 2Dh: Unsupported diskette call: %x
	TMSG	2, TM_FUNCTION_IS_ONLY_SUPPORTE	; 2Eh: Function is only supported for V86 tasks
	TMSG	2, TM_ATTEMPTED_DISKETTE_I_O	; 2Fh: Attempted diskette I/O of more than 8 sectors
	TMSG	2, TM_ERROR_READING_PROGRAM_FIL	; 30h: Error reading program file
	TMSG	2, TM_DATA_LENGTH_ERROR_READING	; 31h: Data length error reading program file
	TMSG	2, TM_NO_LOCAL_DESCRIPTORS_AVAI	; 32h: No local descriptors available
	TMSG	2, TM_NO_MEMORY_AVAILABLE_FOR	; 33h: No memory available for environment block
	TMSG	2, TM_BASE_OF_1ST_SEGMENT	; 34h: Base of 1st segment must be at least 100h
	TMSG	2, TM_INSUFFICIENT_MEMORY_TO_LO	; 35h: Insufficient memory to load program
	TMSG	2, TM_TRUE_SEGMENT_REQUIRED_BEF	; 36h: True segment required before alias
	TMSG	2, TM_ERROR_READING_SEGMENT_TAB	; 37h: Error reading segment table of program
	TMSG	2, TM_PROGRAM_CONTAINS_USE32_SE	; 38h: program contains USE32 segment
	TMSG	2, TM_PROTECTION_VIOLATION_X_X	; 39h: Protection violation: %x%x%x
	TMSG	2, TM_THIS_RELEASE_DOES_NOT	; 3Ah: This release does not support protected mode
	TMSG	2, TM_IOCTL_CALL_WITH_DATA	; 3Bh: IOCTL call with data size above 4kb
	TMSG	2, TM_BAD_FILE_FORMAT	; 3Ch: Bad file format
	TMSG	2, TM_CONTROL_TASK_INITIALIZATI	; 3Dh: Control task initialization failure
	TMSG	2, TM_SIGNAL_TASK_INITIALIZATIO	; 3Eh: Signal task initialization failure
	TMSG	2, TM_V86_MEMORY_BLOCKS_HAVE	; 3Fh: V86 memory blocks have been corrupted
	TMSG	2, TM_UNABLE_TO_CREATE_SYSTEM	; 40h: Unable to create system heap
	TMSG	2, TM_SYSTEM_LINEAR_ADDRESS_SPA	; 41h: System linear address space exhausted
	TMSG	2, TM_BAD_BASE_CALL	; 42h: Bad base call
	TMSG	2, TM_RAN_OUT_OF_MEMORY	; 43h: Ran out of memory
	TMSG	2, TM_UNABLE_TO_RELEASE_MEMORY	; 44h: Unable to release memory blocks
	TMSG	2, TM_LOCAL_DESCRIPTOR_TABLE_TO	; 45h: Local descriptor table too large
	TMSG	2, TM_MAXIMUM_NUMBER_OF_TASKS	; 46h: Maximum number of tasks exceeded
	TMSG	2, TM_CANNOT_ACCESS_BIOS_TABLE	; 47h: Cannot access BIOS table: %x
	TMSG	2, TM_CANNOT_READ_VECTOR_X	; 48h: Cannot read vector %x (from address %x%x)
	TMSG	2, TM_UNABLE_TO_FIND_ALIAS	; 49h: Unable to find alias for selector %x
	TMSG	2, TM_BAD_SEGMENT_IN_RELOCATION	; 4Ah: Bad segment in relocation entry: %x
	TMSG	2, TM_RELOC_ENTRY_X_X	; 4Bh: Reloc entry %x %x points to bad key: %x
	TMSG	2, TM_INVALID_EXTENDED_MEMORY_R	; 4Ch: Invalid extended memory request
	TMSG	2, TM_UNABLE_TO_ALLOCATE_SELECT	; 4Dh: Unable to allocate selector
	TMSG	2, TM_FAILED_TO_START_TASK	; 4Eh: Failed to start task
	TMSG	2, TM_ATTEMPTED_BASE_BASE_COMPA	; 4Fh: Attempted base/base compare
	TMSG	2, TM_BAD_SELECTOR_X	; 50h: Bad selector: %x
	TMSG	2, TM_MOVE_OUT_OF_RANGE	; 51h: Move out of range
	TMSG	2, TM_ERROR_IN_REMOTE_CALL	; 52h: Error in remote call
	TMSG	2, TM_KERNEL_CANNOT_CONTINUE	; 53h: Kernel cannot continue
	TMSG	2, TM_NO_PACKET_WAS_SENT	; 54h: No packet was sent
	TMSG	2, TM_SYSTEM_HEAP_BLOCKS_HAVE	; 55h: System heap blocks have been corrupted
	TMSG	2, TM_FREEING_AN_ALREADY_FREED	; 56h: Freeing an already freed system heap block
	TMSG	2, TM_CANNOT_REMOVE_KERNEL_ANOT	; 57h: Cannot remove kernel. Another program has been installed on 
	TMSG	2, TM_TABLE_IS_NOT_MAPPED	; 58h: Table is not mapped to the base processor
	TMSG	2, TM_NO_MEMORY_AVAILABLE_FROM	; 59h: No memory available from VCPI (QEMM/386max)
	TMSG	2, TM_UNKNOWN_MACHINE_PLEASE_RU	; 5Ah: Unknown machine - Please run TKINST to customize TKERNEL for
	TMSG	0, TM_NO_EXTENDED_MEMORY_AVAILA	; 5Bh: No extended memory available, using real memory
	TMSG	1, TM_NUMERIC_CO_PROCESSOR_UNRE	; 5Ch: Numeric co-processor unreliable because it is reset during r
	TMSG	2, TM_MACHINE_IS_RUNNING_INCOMP	; 5Dh: Machine is running incompatible expanded memory manager
	TMSG	1, TM_CANNOT_DETERMINE_MEMORY_S	; 5Eh: Cannot determine memory size
	TMSG	2, TM_CANNOT_RECOVER_FROM_EXCEP	; 5Fh: Cannot recover from exception
	db	0, 0, 0
S8F6	ends

S908	segment para public 'CODE'
	assume	cs:S908
; S908: the texts of TRACE_MESSAGE's messages (%x a hex word, %d a decimal one, %s a string).
S908_START	label	byte
TM_PAGING_MUST_BE_ENABLED	db	'Paging must be enabled', 0	;@09080
TM_CANNOT_ENABLE_A20	db	'Cannot enable A20', 0
TM_S_PARAMETER_OBSOLETE_IGNO	db	'%s parameter obsolete, ignored', 0
TM_UNRECOGNIZED_MONITOR_TYPE	db	'Unrecognized monitor type', 0
TM_NEED_VALUE_FOR_S	db	'Need value for %s parameter', 0
TM_HEX_VALUE_TOO_BIG	db	'Hex value too big for %s parameter', 0
TM_DECIMAL_VALUE_TOO_BIG	db	'Decimal value too big for %s parameter', 0
TM_UNABLE_TO_OPEN_FILE	db	'Unable to open file %s', 0
TM_INVALID_VALUE_FOR_S	db	'Invalid value for %s parameter', 0
TM_BAD_PARAMETER_S	db	'Bad parameter: %s', 0
TM_INVALID_CHARACTER_IN_VALU	db	'Invalid character in value for %s parameter', 0
TM_NO_GDT_SELECTORS_AVAILABL	db	'No GDT selectors available', 0
TM_AMBIGUOUS_ABBREVIATION_CH	db	'Ambiguous abbreviation -- choices are:', 0
TM_KERNEL_NOT_INSTALLED	db	'Kernel not installed', 0
TM_FAILED_TO_INITIALIZE_KERN	db	'Failed to initialize kernel', 0
TM_ERROR_PROCESSING_PARAMETE	db	'Error processing parameters, no action taken', 0
TM_KERNEL_INSTALLED	db	'Kernel installed', 0
TM_KERNEL_REMOVED	db	'Kernel removed', 0
TM_KERNEL_ALREADY_INSTALLED_	db	'Kernel already installed -- please remove and reinstall', 0
TM_TRACE_BUFFER_ALREADY_ALLO	db	'Trace buffer already allocated', 0
TM_APPLICATION_ACCESSES_VECT	db	'Application accesses vector %x', 0
TM_ENVIRONMENT_TOO_LARGE_TO	db	'Environment too large to copy; truncated', 0
TM_FAILED_TO_GET_BASE	db	'Failed to get base packet', 0
TM_PACKET_CONTAINS_BAD_DATA	db	'Packet contains bad data: %x', 0
TM_PACKET_IS_INVALID_X	db	'Packet is invalid: %x', 0
TM_RECEIVED_TEST_PACKET	db	'Received test packet', 0
TM_BASE_RECEIVED_BAD_DOS	db	'Base received bad DOS packet', 0
TM_ERROR_IN_COPY_BASE	db	'Error in copy (base to packet)', 0
TM_ERROR_IN_COPY_BASE_2	db	'Error in copy (base to base)', 0
TM_HUMMINGBOARD_QUEUE_NOT_EM	db	'Hummingboard queue not empty', 0
TM_BASE_QUEUE_NOT_EMPTY	db	'Base queue not empty', 0
TM_ERROR_WHILE_UNLOCKING_COM	db	'Error while unlocking communication area', 0
TM_COMMUNICATION_RESOURCES_E	db	'Communication resources exhausted', 0
TM_COMM_DATA_BUFFER_IS	db	'Comm data buffer is too large: %x', 0
TM_PACKET_NOT_EXPECTED	db	'Packet not expected', 0
TM_NESTED_INTERRUPT_FAILURE	db	'Nested interrupt failure', 0
TM_DETECTED_SPURIOUS_DEBUG_E	db	'Detected spurious debug exception at %x%x', 0
TM_IRET_NOT_INSIDE_INTERRUPT	db	'IRET not inside interrupt', 0
TM_APPLICATION_REQUESTED_AN_	db	'Application requested an unsupported service', 0
TM_UNSUPPORTED_DOS_FUNCTION_	db	'Unsupported DOS function requested: %x', 0
TM_UNSUPPORTED_SERVICE_REQUE	db	'Unsupported service requested: %x%xat %x%x', 0
TM_FCB_I_O_FUNCTION	db	'FCB I/O function has record size above 4kb', 0
TM_PROTECTED_MODE_SETVEC_NOT	db	'Protected mode SETVEC not supported', 0
TM_CANNOT_ACCESS_VECTOR	db	'Cannot access vector', 0
TM_UNSUPPORTED_DISKETTE_CALL	db	'Unsupported diskette call: %x', 0
TM_FUNCTION_IS_ONLY_SUPPORTE	db	'Function is only supported for V86 tasks', 0
TM_ATTEMPTED_DISKETTE_I_O	db	'Attempted diskette I/O of more than 8 sectors', 0
TM_ERROR_READING_PROGRAM_FIL	db	'Error reading program file', 0
TM_DATA_LENGTH_ERROR_READING	db	'Data length error reading program file', 0
TM_NO_LOCAL_DESCRIPTORS_AVAI	db	'No local descriptors available', 0
TM_NO_MEMORY_AVAILABLE_FOR	db	'No memory available for environment block', 0
TM_BASE_OF_1ST_SEGMENT	db	'Base of 1st segment must be at least 100h', 0
TM_INSUFFICIENT_MEMORY_TO_LO	db	'Insufficient memory to load program', 0
TM_TRUE_SEGMENT_REQUIRED_BEF	db	'True segment required before alias', 0
TM_ERROR_READING_SEGMENT_TAB	db	'Error reading segment table of program', 0
TM_PROGRAM_CONTAINS_USE32_SE	db	'program contains USE32 segment', 0
TM_PROTECTION_VIOLATION_X_X	db	'Protection violation: %x%x%x', 0
TM_THIS_RELEASE_DOES_NOT	db	'This release does not support protected mode', 0
TM_IOCTL_CALL_WITH_DATA	db	'IOCTL call with data size above 4kb', 0
TM_BAD_FILE_FORMAT	db	'Bad file format', 0
TM_CONTROL_TASK_INITIALIZATI	db	'Control task initialization failure', 0
TM_SIGNAL_TASK_INITIALIZATIO	db	'Signal task initialization failure', 0
TM_V86_MEMORY_BLOCKS_HAVE	db	'V86 memory blocks have been corrupted', 0
TM_UNABLE_TO_CREATE_SYSTEM	db	'Unable to create system heap', 0
TM_SYSTEM_LINEAR_ADDRESS_SPA	db	'System linear address space exhausted', 0
TM_BAD_BASE_CALL	db	'Bad base call', 0
TM_RAN_OUT_OF_MEMORY	db	'Ran out of memory', 0
TM_UNABLE_TO_RELEASE_MEMORY	db	'Unable to release memory blocks', 0
TM_LOCAL_DESCRIPTOR_TABLE_TO	db	'Local descriptor table too large', 0
TM_MAXIMUM_NUMBER_OF_TASKS	db	'Maximum number of tasks exceeded', 0
TM_CANNOT_ACCESS_BIOS_TABLE	db	'Cannot access BIOS table: %x', 0
TM_CANNOT_READ_VECTOR_X	db	'Cannot read vector %x (from address %x%x)', 0
TM_UNABLE_TO_FIND_ALIAS	db	'Unable to find alias for selector %x', 0
TM_BAD_SEGMENT_IN_RELOCATION	db	'Bad segment in relocation entry: %x', 0
TM_RELOC_ENTRY_X_X	db	'Reloc entry %x %x points to bad key: %x', 0
TM_INVALID_EXTENDED_MEMORY_R	db	'Invalid extended memory request', 0
TM_UNABLE_TO_ALLOCATE_SELECT	db	'Unable to allocate selector', 0
TM_FAILED_TO_START_TASK	db	'Failed to start task', 0
TM_ATTEMPTED_BASE_BASE_COMPA	db	'Attempted base/base compare', 0
TM_BAD_SELECTOR_X	db	'Bad selector: %x', 0
TM_MOVE_OUT_OF_RANGE	db	'Move out of range', 0
TM_ERROR_IN_REMOTE_CALL	db	'Error in remote call', 0
TM_KERNEL_CANNOT_CONTINUE	db	'Kernel cannot continue', 0
TM_NO_PACKET_WAS_SENT	db	'No packet was sent', 0
TM_SYSTEM_HEAP_BLOCKS_HAVE	db	'System heap blocks have been corrupted', 0
TM_FREEING_AN_ALREADY_FREED	db	'Freeing an already freed system heap block', 0
TM_CANNOT_REMOVE_KERNEL_ANOT	db	'Cannot remove kernel. Another program has been installed on vector chain.', 0
TM_TABLE_IS_NOT_MAPPED	db	'Table is not mapped to the base processor', 0
TM_NO_MEMORY_AVAILABLE_FROM	db	'No memory available from VCPI (QEMM/386max)', 0
TM_UNKNOWN_MACHINE_PLEASE_RU	db	'Unknown machine - Please run TKINST to customize TKERNEL for your system.', 0
TM_NO_EXTENDED_MEMORY_AVAILA	db	'No extended memory available, using real memory', 0
TM_NUMERIC_CO_PROCESSOR_UNRE	db	'Numeric co-processor unreliable because it is reset during real mode switch', 0
TM_MACHINE_IS_RUNNING_INCOMP	db	'Machine is running incompatible expanded memory manager', 0
TM_CANNOT_DETERMINE_MEMORY_S	db	'Cannot determine memory size', 0
TM_CANNOT_RECOVER_FROM_EXCEP	db	'Cannot recover from exception', 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
S908	ends

S9D2	segment para stack 'CODE'
	assume	cs:S9D2

; STACK_RETURN: the registers popped and a far return; then the driver's stack (200h bytes).
STACK_RETURN:	pop	di	;@09D20
	pop	es	;@09D21
	pop	si	;@09D22
	pop	ds	;@09D23
	pop	cx	;@09D24
	pop	ax	;@09D25
	retf	;@09D26
	db	200h dup (0)	;@09D27
S9D2	ends

S9F3	segment para public 'CODE'
	assume	cs:S9F3
S9F3_START	db	'Protected Mode Driver  version $2$9$.$0$7$.$3$:$4$', ';$ ', 0Ah	;@09F30
	db	0Dh, '$Copyright (c) 1991 Borland International', 0Ah, 0Dh, 24h
	db	20h, 0Ah, 0Dh, 24h, 0, 0, 0, 0, 0, 0, 0, 0, 0
S9F3	ends

SBB9	segment para public 'CODE'
	assume	cs:SBB9
	db	'!!MACHINE_DB!!y', 1, 2, 2, 4, 0, 0, 0, 0, 41h, 0B0h, 7Dh, 1, 0	;@0BB90
	db	0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0FCh, 2, 0EBh, 1, 0, 0, 0, 0
	db	0, 2, 2, 4, 0, 0, 0, 0, 63h, 0A3h, 0Fh, 2, 0, 0, 0, 0, 0, 2, 2
	db	2, 0, 0, 0, 0, '3rR', 3, 0, 0, 0, 0, 0, 3, 3, 2, 0, 0, 0, 0, 18h
	db	56h, 67h, 3, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 40h, 0A6h, 2Ah
	db	4, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 37h, 0D8h, 7Eh, 4, 0, 0
	db	0, 0, 0, 2, 2, 2, 6, 0, 0, 0, 0BAh, 0B2h, 0DEh, 6, 0, 0, 0, 0
	db	0, 3, 3, 4, 0, 0, 0, 0, 0D7h, 0DDh, 0A2h, 8, 0, 0, 0, 0, 0, 2
	db	2, 2, 0, 0, 0, 0, 0C1h, 57h, 3Eh, 0Ah, 0, 0, 0, 0, 0, 2, 2, 4
	db	0, 0, 0, 0, 0F1h, 97h, 0EDh, 0Bh, 0, 0, 0, 0, 0, 2, 2, 2, 4, 0
	db	0, 0, 0ABh, 0C4h, 0CFh, 0Eh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0
	db	0E5h, 39h, 7Ch, 0Fh, 0, 0, 0, 0, 0, 2, 2, 1, 4, 0, 0, 0, 59h, 0F0h
	db	1Dh, 10h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 14h, 9Dh, 5Ah, 10h
	db	0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 26h, 5Bh, 0B8h, 12h, 0, 0
	db	0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 'XNX', 13h, 0, 0, 0, 0, 0, 2, 2
	db	4, 0, 0, 0, 0, 0B8h, 0AEh, 0BEh, 13h, 0, 0, 0, 0, 0, 2, 2, 2, 0
	db	0, 0, 0, 84h, 98h, 0EAh, 13h, 0, 0, 0, 0, 0, 2, 2, 1, 6, 0, 0
	db	0, 1, 1Dh, 9Ch, 16h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 9Bh, 45h
	db	52h, 18h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 0D4h, 0C7h, 0FEh
	db	18h, 0, 0, 0, 0, 0, 2, 2, 2, 6, 0, 0, 0, 0C8h, 0CEh, 0FFh, 19h
	db	0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 0E2h, 11h, 17h, 1Ah, 0, 0
	db	0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0A5h, 50h, 49h, 1Bh, 0, 0, 0, 0
	db	0, 3, 3, 4, 0, 0, 0, 0, 9Fh, 67h, 2, 1Dh, 0, 0, 0, 0, 0, 2, 2
	db	2, 0, 0, 0, 0, 77h, 0FBh, 0A6h, 1Dh, 0, 0, 0, 0, 0, 2, 2, 2, 6
	db	0, 0, 0, 4Fh, 0FBh, 4Bh, 1Fh, 0, 0, 0, 0, 0, 2, 2, 1, 0, 0, 0
	db	0, 1Eh, 87h, 5Ch, 1Fh, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 17h
	db	0C3h, 5Dh, 1Fh, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 4Ch, 0E7h
	db	0B8h, 1Fh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0CAh, 2, 11h, 20h
	db	0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, '+oc ', 0, 0, 0, 0, 0, 2, 2
	db	2, 0, 0, 0, 0, 2Eh, 5, 67h, 20h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0
	db	0, 0, 60h, 6Dh, 0A1h, 20h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0
	db	5Ch, 0D1h, 0C6h, 20h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 19h
	db	35h, 0F0h, 20h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0D9h, 69h
	db	90h, 22h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 1Ah, 2, 19h, 25h
	db	0, 0, 0, 0, 0, 2, 2, 2, 2, 0, 0, 0, 52h, 3Ah, 0B3h, 25h, 0, 0
	db	0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 'Q2#&', 0, 0, 0, 0, 0, 2, 2, 4, 0
	db	0, 0, 0, 7, 0CDh, 69h, 26h, 0, 0, 0, 0, 0, 6, 6, 1, 0, 0, 0, 0
	db	9, 0D5h, 94h, 27h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 48h, 0B6h
	db	66h, 29h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 0AAh, 0DFh, 83h
	db	2Ah, 0, 0, 0, 0, 0, 1, 1, 4, 0, 0, 0, 0, 29h, 9Fh, 99h, 2Bh, 0
	db	0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 9Ah, 0EFh, 0DCh, 2Ch, 0, 0, 0
	db	0, 0, 2, 2, 2, 0, 0, 0, 0, 0F9h, 12h, 0FAh, 2Ch, 0, 0, 0, 0, 0
	db	2, 2, 2, 0, 0, 0, 0, 0Ch, 0D6h, 92h, 2Dh, 0, 0, 0, 0, 0, 2, 2
	db	1, 0, 0, 0, 0, 0B9h, 7Fh, 0A7h, 2Dh, 0, 0, 0, 0, 0, 2, 2, 2, 6
	db	0, 0, 0, 64h, 2Ch, 0C9h, 2Dh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0
	db	0, 0A1h, 0ECh, 0D9h, 2Dh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 'TS*.'
	db	0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 'ENR/', 0, 0, 0, 0, 0, 2, 2
	db	4, 0, 0, 0, 0, 48h, 84h, 56h, 2Fh, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0
	db	0, 0, 8, 0D8h, 94h, 2Fh, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 0E4h
	db	5Fh, 0E6h, 32h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 46h, 0AAh
	db	0D4h, 34h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 46h, 0B0h, 0D4h
	db	34h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 44h, 7Dh, 83h, 37h, 0
	db	0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 12h, 37h, 0ADh, 39h, 0, 0, 0
	db	0, 0, 2, 2, 2, 0, 0, 0, 0, 1Ch, 0D3h, 86h, 3Ah, 0, 0, 0, 0, 0
	db	2, 2, 2, 2, 0, 0, 0, 24h, 8, 21h, 3Bh, 0, 0, 0, 0, 0, 2, 2, 4
	db	0, 0, 0, 0, 0EDh, 55h, 0BCh, 3Ch, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0
	db	0, 0, 95h, 8Eh, 0EBh, 3Ch, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0
	db	1Bh, '@C=', 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 30h, 0A4h, 86h
	db	3Fh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 6Eh, 10h, 0BFh, 3Fh, 0
	db	0, 0, 0, 0, 2, 2, 1, 0, 0, 0, 0, 56h, 46h, 1Ch, 40h, 0, 0, 0, 0
	db	0, 2, 2, 1, 6, 0, 0, 0, 0C1h, '7:@', 0, 0, 0, 0, 0, 2, 2, 1, 6
	db	0, 0, 0, 0CCh, 0F4h, 94h, 43h, 0, 0, 0, 0, 0, 2, 2, 1, 0, 0, 0
	db	0, 0D7h, 0D2h, 0A3h, 43h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 74h
	db	0F4h, 0DEh, 43h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 6Eh, 0CBh
	db	0Fh, 44h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 27h, 0D6h, 0DFh
	db	44h, 0, 0, 0, 0, 0, 2, 2, 2, 6, 0, 0, 0, 'pVfE', 0, 0, 0, 0, 0
	db	2, 2, 2, 0, 0, 0, 0, 33h, 2Dh, 85h, 45h, 0, 0, 0, 0, 0, 2, 2, 4
	db	0, 0, 0, 0, 7, 0EAh, 0BDh, 49h, 0, 0, 0, 0, 0, 2, 2, 2, 6, 0, 0
	db	0, 0, 2, 0B4h, 4Ch, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 51h, 2Ah
	db	0A4h, 4Fh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 63h, 0DFh, 11h
	db	51h, 0, 0, 0, 0, 0, 3, 3, 4, 0, 0, 0, 0, 9, 'SSQ', 0, 0, 0, 0
	db	0, 2, 2, 4, 0, 0, 0, 0, 0FAh, 6Ch, 94h, 51h, 0, 0, 0, 0, 0, 2
	db	2, 4, 0, 0, 0, 0, 25h, 0DEh, 87h, 53h, 0, 0, 0, 0, 0, 2, 2, 4
	db	0, 0, 0, 0, 0B6h, 0FFh, 8, 55h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0
	db	0, 0BDh, 0Eh, 0E8h, 55h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, '@UEV'
	db	0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0A3h, 36h, 86h, 57h, 0, 0
	db	0, 0, 0, 3, 3, 4, 0, 0, 0, 0, 3Ch, 66h, 87h, 57h, 0, 0, 0, 0, 0
	db	2, 2, 4, 0, 0, 0, 0, 75h, 0D2h, 0E3h, 59h, 0, 0, 0, 0, 0, 2, 2
	db	2, 0, 0, 0, 0, 0A1h, 98h, 0Bh, 5Ah, 0, 0, 0, 0, 0, 2, 2, 2, 0
	db	0, 0, 0, 79h, 8Eh, 0D3h, 5Bh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0
	db	0, 8Fh, 9Ah, 0D1h, 5Eh, 0, 0, 0, 0, 0, 2, 2, 2, 6, 0, 0, 0, 90h
	db	19h, 38h, 5Fh, 0, 0, 0, 0, 0, 2, 2, 1, 0, 0, 0, 0, 0B2h, 3Dh, 0F2h
	db	5Fh, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 3Ah, 0B7h, 59h, 60h, 0
	db	0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0A7h, 0B3h, 0C8h, 60h, 0, 0, 0
	db	0, 0, 2, 2, 2, 4, 0, 0, 0, 0F4h, 12h, 38h, 61h, 0, 0, 0, 0, 0
	db	2, 2, 2, 0, 0, 0, 0, 80h, 0D7h, 20h, 64h, 0, 0, 0, 0, 0, 2, 2
	db	4, 0, 0, 0, 0, 0CCh, 16h, 92h, 66h, 0, 0, 0, 0, 0, 2, 2, 2, 0
	db	0, 0, 0, 97h, 0C9h, 9Fh, 66h, 0, 0, 0, 0, 0, 2, 2, 1, 0, 0, 0
	db	0, 0B4h, 0BEh, 0F8h, 66h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 8Ch
	db	'Y6g', 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 74h, 80h, 0C7h, 68h
	db	0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0Ah, 77h, 1Bh, 6Ah, 0, 0, 0
	db	0, 0, 2, 2, 4, 0, 0, 0, 0, 'wD9j', 0, 0, 0, 0, 0, 2, 2, 4, 0, 0
	db	0, 0, 71h, 0D6h, 47h, 6Ah, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0
	db	84h, 36h, 0EAh, 6Bh, 0, 0, 0, 0, 0, 2, 2, 1, 0, 0, 0, 0, 9Ah, '52l'
	db	0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0F6h, 0FDh, 0C6h, 6Fh, 0, 0
	db	0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 99h, 0E3h, 0DBh, 6Fh, 0, 0, 0, 0
	db	0, 2, 2, 4, 0, 0, 0, 0, 0F8h, 28h, 0FDh, 6Fh, 0, 0, 0, 0, 0, 2
	db	2, 4, 0, 0, 0, 0, 0F8h, 2Bh, 0FDh, 6Fh, 0, 0, 0, 0, 0, 2, 2, 4
	db	0, 0, 0, 0, 0F8h, 2Dh, 0FDh, 6Fh, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0
	db	0, 0, 0F1h, 0E2h, 10h, 70h, 0, 0, 0, 0, 0, 2, 2, 2, 6, 0, 0, 0
	db	0FEh, 81h, 4Ah, 70h, 0, 0, 0, 0, 0, 1, 1, 4, 0, 0, 0, 0, 0E0h
	db	7Eh, 0F6h, 72h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 'g~!u', 0
	db	0, 0, 0, 0, 2, 2, 1, 0, 0, 0, 0, 74h, 4Ah, 80h, 75h, 0, 0, 0, 0
	db	0, 2, 2, 2, 0, 0, 0, 0, 0C9h, 0C0h, 0E8h, 76h, 0, 0, 0, 0, 0, 2
	db	2, 4, 0, 0, 0, 0, 7Dh, 0E9h, 0BFh, 78h, 0, 0, 0, 0, 0, 2, 2, 2
	db	0, 0, 0, 0, 6, '%Pz', 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 'ILPz'
	db	0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 4Eh, 93h, 61h, 7Ah, 0, 0, 0
	db	0, 0, 3, 3, 2, 0, 0, 0, 0, 98h, 0EEh, 0D2h, 7Ah, 0, 0, 0, 0, 0
	db	2, 2, 4, 0, 0, 0, 0, 0Ch, 'AH{', 0, 0, 0, 0, 0, 2, 2, 4, 0, 0
	db	0, 0, 1Ch, 1Ch, 6Ah, 7Dh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 40h
	db	0BFh, 2, 7Fh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0FBh, 64h, 3Dh
	db	80h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 57h, 31h, 0C9h, 80h, 0
	db	0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0ADh, 0F7h, 2Bh, 81h, 0, 0, 0
	db	0, 0, 2, 2, 4, 0, 0, 0, 0, 1Eh, 9Bh, 60h, 81h, 0, 0, 0, 0, 0, 2
	db	2, 4, 0, 0, 0, 0, 0Ah, 0AAh, 0DDh, 82h, 0, 0, 0, 0, 0, 2, 2, 4
	db	0, 0, 0, 0, 0A8h, 0Bh, 0ECh, 82h, 0, 0, 0, 0, 0, 3, 3, 2, 0, 0
	db	0, 0, 0A1h, 2Eh, 72h, 83h, 0, 0, 0, 0, 0, 3, 3, 4, 0, 0, 0, 0
	db	84h, 70h, 22h, 84h, 0, 0, 0, 0, 0, 1, 1, 4, 0, 0, 0, 0, 69h, 4Ch
	db	0C9h, 84h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0C0h, 0, 0D7h, 84h
	db	0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 5Ah, 0A7h, 99h, 85h, 0, 0
	db	0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 'PZ&', 88h, 0, 0, 0, 0, 0, 2, 2
	db	2, 0, 0, 0, 0, 0DEh, 38h, 0CEh, 88h, 0, 0, 0, 0, 0, 2, 2, 4, 0
	db	0, 0, 0, 5Bh, 35h, 1Dh, 89h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0
	db	1Dh, 71h, 5Fh, 89h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0CEh, 34h
	db	0FEh, 89h, 0, 0, 0, 0, 0, 1, 1, 3, 0, 0, 0, 0, 73h, 7Fh, 5Bh, 8Bh
	db	0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 73h, 7Fh, 5Ch, 8Bh, 0, 0, 0
	db	0, 0, 2, 2, 4, 0, 0, 0, 0, 0B0h, 6Ch, 0B1h, 8Dh, 0, 0, 0, 0, 0
	db	2, 2, 4, 0, 0, 0, 0, 4Ch, 8, 52h, 8Eh, 0, 0, 0, 0, 0, 2, 2, 4
	db	0, 0, 0, 0, 5Fh, 32h, 97h, 8Fh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0
	db	0, 86h, 0F6h, 0E8h, 8Fh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 2Fh
	db	66h, 0C1h, 90h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 61h, 4Ch, 19h
	db	92h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0F7h, 5, 0FFh, 92h, 0
	db	0, 0, 0, 0, 2, 2, 2, 6, 0, 0, 0, 4Ah, 0BBh, 6Eh, 93h, 0, 0, 0
	db	0, 0, 2, 2, 4, 0, 0, 0, 0, 0C3h, 0DDh, 8Dh, 93h, 0, 0, 0, 0, 0
	db	2, 2, 2, 0, 0, 0, 0, 17h, 0A1h, 0E3h, 94h, 0, 0, 0, 0, 0, 2, 2
	db	2, 0, 0, 0, 0, 0Eh, 1Ch, 0FEh, 95h, 0, 0, 0, 0, 0, 2, 2, 4, 0
	db	0, 0, 0, '>n/', 97h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 1Ch, 3Ah
	db	86h, 97h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 82h, 0E9h, 60h, 98h
	db	0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 76h, 12h, 38h, 9Ah, 0, 0, 0
	db	0, 0, 2, 2, 4, 0, 0, 0, 0, 0F0h, 0FDh, 0, 9Bh, 0, 0, 0, 0, 0, 2
	db	2, 2, 0, 0, 0, 0, 0E7h, 7Bh, 49h, 9Bh, 0, 0, 0, 0, 0, 2, 2, 2
	db	0, 0, 0, 0, 0E1h, 0CAh, 6, 9Ch, 0, 0, 0, 0, 0, 1, 1, 4, 0, 0, 0
	db	0, 0B0h, 39h, 0ECh, 9Dh, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 7Bh
	db	90h, 0EAh, 9Fh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 31h, 0D1h
	db	0BEh, 0A0h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0AEh, 61h, 0DEh
	db	0A0h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 95h, 0Ah, 0E7h, 0A2h
	db	0, 0, 0, 0, 0, 3, 3, 4, 0, 0, 0, 0, 0EAh, 0EAh, 0B6h, 0A3h, 0
	db	0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0Fh, 0Ch, 8Dh, 0A5h, 0, 0, 0
	db	0, 0, 2, 2, 1, 0, 0, 0, 0, 0BCh, 25h, 8Eh, 0A6h, 0, 0, 0, 0, 0
	db	2, 2, 4, 0, 0, 0, 0, 81h, 67h, 0C7h, 0A6h, 0, 0, 0, 0, 0, 2, 2
	db	2, 0, 0, 0, 0, 5Ch, 15h, 0F3h, 0A6h, 0, 0, 0, 0, 0, 2, 2, 4, 0
	db	0, 0, 0, '(iN', 0A7h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 2Bh
	db	0DEh, 6Dh, 0A8h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 79h, 0C8h
	db	1, 0AAh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 1Bh, 94h, 0A6h, 0AAh
	db	0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0E4h, 0D8h, 0C7h, 0AAh, 0
	db	0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 93h, 6Dh, 59h, 0ABh, 0, 0, 0
	db	0, 0, 2, 2, 4, 0, 0, 0, 0, 0D2h, 2Eh, 55h, 0ACh, 0, 0, 0, 0, 0
	db	2, 2, 1, 0, 0, 0, 0, 6Eh, 0F3h, 0BAh, 0ADh, 0, 0, 0, 0, 0, 2, 2
	db	4, 0, 0, 0, 0, 97h, 50h, 5Fh, 0AEh, 0, 0, 0, 0, 0, 2, 2, 2, 0
	db	0, 0, 0, 88h, 60h, 0CBh, 0AEh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0
	db	0, 0B9h, 41h, 0DFh, 0B0h, 0, 0, 0, 0, 0, 3, 3, 4, 0, 0, 0, 0, 3Bh
	db	91h, 4Fh, 0B3h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 0E7h, 4Bh
	db	1Fh, 0B4h, 0, 0, 0, 0, 0, 3, 3, 4, 0, 0, 0, 0, 96h, 7Ch, 0D0h
	db	0B4h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 0EFh, 18h, 3Bh, 0B5h
	db	0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0ADh, 29h, 0EFh, 0B5h, 0, 0
	db	0, 0, 0, 2, 2, 1, 6, 0, 0, 0, 0BCh, 9Ah, 2, 0B7h, 0, 0, 0, 0, 0
	db	2, 2, 2, 0, 0, 0, 0, 55h, 0CCh, 7Ch, 0B7h, 0, 0, 0, 0, 0, 2, 2
	db	2, 0, 0, 0, 0, 17h, 6, 0A2h, 0B8h, 0, 0, 0, 0, 0, 2, 2, 2, 4, 0
	db	0, 0, 2, 63h, 47h, 0B9h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 0AAh
	db	0F2h, 9Ah, 0B9h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 22h, 75h
	db	8Ch, 0BAh, 0, 0, 0, 0, 0, 2, 2, 1, 6, 0, 0, 0, 0CFh, 0B2h, 0DBh
	db	0BDh, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 7Eh, 0F8h, 8Bh, 0BEh
	db	0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 0A6h, 0A9h, 0A5h, 0BFh, 0
	db	0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0FFh, 61h, 0B5h, 0BFh, 0, 0, 0
	db	0, 0, 2, 2, 4, 0, 0, 0, 0, 4Dh, 0E8h, 0Fh, 0C0h, 0, 0, 0, 0, 0
	db	2, 2, 4, 0, 0, 0, 0, 0E4h, 80h, 98h, 0C0h, 0, 0, 0, 0, 0, 2, 2
	db	4, 0, 0, 0, 0, 6, 97h, 0E8h, 0C0h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0
	db	0, 0, 47h, 80h, 77h, 0C1h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0
	db	0F1h, 4Bh, 15h, 0C2h, 0, 0, 0, 0, 0, 3, 3, 4, 0, 0, 0, 0, 0B2h
	db	0E4h, 0A4h, 0C2h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 6Bh, 6Bh
	db	0C5h, 0C2h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0A6h, 7Bh, 0D6h
	db	0C2h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 0BBh, 0CCh, 1Ah, 0C3h
	db	0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 0F7h, 0A2h, 0B9h, 0C3h, 0
	db	0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 0F9h, 0E9h, 1, 0C4h, 0, 0, 0
	db	0, 0, 2, 2, 2, 0, 0, 0, 0, 8Ch, 3Ah, 8Ah, 0C5h, 0, 0, 0, 0, 0
	db	2, 2, 2, 0, 0, 0, 0, 0E7h, 0A6h, 0AEh, 0C6h, 0, 0, 0, 0, 0, 2
	db	2, 2, 0, 0, 0, 0, 0E7h, 0A3h, 7, 0C7h, 0, 0, 0, 0, 0, 2, 2, 4
	db	0, 0, 0, 0, 55h, 5, 3Eh, 0C8h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0
	db	0, 51h, 0B0h, 87h, 0C8h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, '(iK'
	db	0C9h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 9, 64h, 63h, 0CAh, 0
	db	0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 0B0h, 53h, 6Ch, 0CAh, 0, 0, 0
	db	0, 0, 2, 2, 4, 0, 0, 0, 0, 'Dsx', 0CAh, 0, 0, 0, 0, 0, 2, 2, 4
	db	0, 0, 0, 0, 5, 0EFh, 0D3h, 0CBh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0
	db	0, 0, 77h, 0F8h, 39h, 0CDh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0
	db	19h, 74h, 6Dh, 0CDh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, ',6j'
	db	0CEh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0ABh, 49h, 0C1h, 0D0h
	db	0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 49h, 3, 42h, 0D2h, 0, 0, 0
	db	0, 0, 2, 2, 2, 0, 0, 0, 0, 0B2h, 40h, 7Eh, 0D2h, 0, 0, 0, 0, 0
	db	2, 2, 4, 0, 0, 0, 0, 88h, 8Bh, 0BCh, 0D2h, 0, 0, 0, 0, 0, 2, 2
	db	2, 0, 0, 0, 0, 55h, 0BDh, 0CBh, 0D2h, 0, 0, 0, 0, 0, 2, 2, 2, 0
	db	0, 0, 0, 0Dh, 0C2h, 18h, 0D3h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0
	db	0, 'e(H', 0D4h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 99h, 30h, 97h
	db	0D4h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0CEh, 0E8h, 90h, 0D5h
	db	0, 0, 0, 0, 0, 2, 2, 1, 6, 0, 0, 0, 4, 24h, 44h, 0D6h, 0, 0, 0
	db	0, 0, 2, 2, 4, 0, 0, 0, 0, 0C8h, 6Bh, 8Eh, 0D7h, 0, 0, 0, 0, 0
	db	2, 2, 2, 0, 0, 0, 0, 2, 32h, 4Dh, 0DCh, 0, 0, 0, 0, 0, 2, 2, 2
	db	0, 0, 0, 0, 0F0h, 34h, 13h, 0DEh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0
	db	0, 0, 0C4h, 0C1h, 0A6h, 0DFh, 0, 0, 0, 0, 0, 2, 2, 1, 0, 0, 0
	db	0, 0B2h, 9Ah, 0C2h, 0DFh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 9Fh
	db	0F9h, 0E5h, 0DFh, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 0B9h, 80h
	db	0, 0E0h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0E3h, 23h, 0EEh, 0E1h
	db	0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0B3h, 8Ah, 2Fh, 0E2h, 0, 0
	db	0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0B0h, 81h, 50h, 0E4h, 0, 0, 0, 0
	db	0, 2, 2, 2, 6, 0, 0, 0, 49h, 95h, 0B5h, 0E4h, 0, 0, 0, 0, 0, 1
	db	1, 3, 0, 0, 0, 0, 1Fh, 1Dh, 5, 0E5h, 0, 0, 0, 0, 0, 2, 2, 4, 0
	db	0, 0, 0, 'vZ*', 0E5h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, '#$B'
	db	0E5h, 0, 0, 0, 0, 0, 2, 2, 1, 0, 0, 0, 0, 0E7h, 0D7h, 0F3h, 0E5h
	db	0, 0, 0, 0, 0, 2, 2, 2, 4, 0, 0, 0, 3Dh, 8Ah, 8Ah, 0E6h, 0, 0
	db	0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 2Bh, 5Ch, 8Dh, 0E8h, 0, 0, 0, 0
	db	0, 2, 2, 4, 0, 0, 0, 0, 26h, 0CEh, 0D6h, 0E8h, 0, 0, 0, 0, 0, 2
	db	2, 1, 6, 0, 0, 0, '97*', 0E9h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0
	db	0, 0A4h, 2Ah, 0Ah, 0EAh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 44h
	db	1Bh, 0A7h, 0EAh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0C4h, 2Ah
	db	0A7h, 0EAh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0F7h, 0ABh, 0B9h
	db	0EAh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0EEh, 22h, 0C6h, 0EAh
	db	0, 0, 0, 0, 0, 2, 2, 2, 6, 0, 0, 0, 0D8h, 59h, 36h, 0EBh, 0, 0
	db	0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 9Fh, 0AAh, 0E1h, 0EBh, 0, 0, 0, 0
	db	0, 2, 2, 4, 0, 0, 0, 0, 'Tw ', 0EFh, 0, 0, 0, 0, 0, 2, 2, 4, 0
	db	0, 0, 0, 0C7h, 40h, 7Eh, 0F0h, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0
	db	0, 0C8h, 4, 0ECh, 0F1h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 'hd/'
	db	0F2h, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 74h, 17h, 0F4h, 0F4h
	db	0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0BFh, 79h, 0FFh, 0F6h, 0, 0
	db	0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 0C0h, 54h, 0EDh, 0F9h, 0, 0, 0, 0
	db	0, 2, 2, 2, 0, 0, 0, 0, 0BAh, 5Bh, 1Ah, 0FAh, 0, 0, 0, 0, 0, 2
	db	2, 4, 0, 0, 0, 0, 4Bh, 46h, 83h, 0FBh, 0, 0, 0, 0, 0, 2, 2, 4
	db	0, 0, 0, 0, 40h, 76h, 86h, 0FBh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0
	db	0, 0, 87h, 0ECh, 67h, 0FCh, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0
	db	0FDh, 5Dh, 3Fh, 0FDh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 2Ch
	db	0F5h, 6Eh, 0FDh, 0, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 6Eh, 0E1h
	db	84h, 0FDh, 0, 0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 0AEh, 63h, 96h
	db	0FDh, 0, 0, 0, 0, 0, 2, 2, 1, 6, 0, 0, 0, 7Fh, 0D5h, 3, 0FFh, 0
	db	0, 0, 0, 0, 2, 2, 4, 0, 0, 0, 0, 62h, 0F7h, 5Eh, 0FFh, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0
SBB9	ends
	end
