	.286p
	locals
; TM_NUMBER, TM_ARG_BYTES: the two words a TRACE_MESSAGE call reserves below its arguments and
; writes through BP: the message number, and the bytes of arguments pushed before (0 or 2).
TM_NUMBER	equ	2
TM_ARG_BYTES	equ	4
; The fields this module names by equ, by where they are (the word after the semicolon):
;   COMM_AREA: the communication area shared with the driver (the kernel's selector 28h, the driver's COMM_SEG)
;   GDT: the GDT through its alias
;   LOW_MEMORY: the interrupt vectors and BIOS data in low memory
;   BIOS_ROM: the BIOS ROM (F000h)
;   DRIVER_DATA: the driver's data (DRV_DATA)
;   DRIVER_VARS: the driver's data (DRV_DATA)
;   DRIVER_HEADER: the driver's code segment, from its header
;   DRIVER_PM_DATA: the communication area (COMM_SEG)
;   MACHINE_DATA: the machine data segment (120h)
COMM_DRIVER_SS	equ	0	; COMM_AREA: The driver's SS while the kernel runs (ENTER_PROTECTED, CALL_PROTECTED save it, MACHINE_INIT's return path reloads it).
COMM_DRIVER_SP	equ	2	; COMM_AREA: The driver's SP, with COMM_DRIVER_SS.
COMM_KERNEL_ENTRY	equ	8	; COMM_AREA: The kernel's re-entry offset (34C6h, kernel 05D06: its stack restored and an iret), from the word at +16 of its start table (SET_COMM_ADDRESSES overwrites MACHINE_INIT's copy of DRIVER_DATA B4h); ENTER_PROTECTED patches it into PROTECTED_RETURN's far jump, and VCPI_REENTER_KERNEL jumps to it.
COMM_DRIVER_PM_ENTRY	equ	0Bh	; COMM_AREA: The offset in selector 118h of the driver's protected-mode return path (47Dh, set by MACHINE_INIT), patched into the kernel's jump at DRIVER_SWITCH_JUMP+1 (SET_DRIVER_JUMP).
COMM_GDT_SEG	equ	0Dh	; COMM_AREA: Segment of the driver's GDT segment (DRV_GDT), base of descriptors 8 and D0h (high word 0).
COMM_SELF_SEG	equ	11h	; COMM_AREA: Segment of the communication area itself (COMM_SEG), base of descriptors 28h and 10h.
COMM_PM_STACK_SEG	equ	15h	; COMM_AREA: Segment of PM_STACK_SEG, base of descriptor 68h, the stack MACHINE_INIT's return path runs on.
COMM_DRIVER_CODE_SEG	equ	19h	; COMM_AREA: Segment of the driver code that holds SHL_32_C and MACHINE_INIT, base of code descriptors 118h and 120h.
COMM_IDT_BASE	equ	21h	; COMM_AREA: Paragraph (linear address / 16) of the kernel's IDT (KIDT), base of descriptors 60h and D8h.
COMM_KDATA_BASE	equ	25h	; COMM_AREA: Paragraph of the kernel's data (KDATA), descriptor 38h; its size is COMM_KSTUB_BASE less this.
COMM_KSTACK_SEG	equ	29h	; COMM_AREA: Segment of KSTACK_SEG, base of descriptor 90h, the kernel's start-up stack.
COMM_KSTUB_BASE	equ	2Dh	; COMM_AREA: Paragraph of KSTUBS (INT_STUBS), descriptors 100h, 108h, 110h and 58h.
COMM_KCODE_BASE	equ	31h	; COMM_AREA: Paragraph of the kernel's code (KCODE), descriptors 20h, 48h, 88h, A0h and 80h.
COMM_KCODE_END	equ	39h	; COMM_AREA: Paragraph of the kernel's code's end (KBSS), the limit of descriptors 48h, 88h and A0h.
COMM_KSTUB_END	equ	3Dh	; COMM_AREA: Paragraph of KSTUBS' end (KCODE), the limit of descriptors 100h to 110h and 58h.
COMM_GDT_LINEAR	equ	41h	; COMM_AREA: Linear address of the driver's GDT segment (COMM_GDT_SEG times 16), used by READ_DESCRIPTOR.
COMM_VCPI_ENTRY	equ	49h	; COMM_AREA: The VCPI server's protected-mode entry offset (DE01h), a dword.
COMM_REAL_MSW	equ	50h	; COMM_AREA: The machine status word saved by CALL_PROTECTED and PROTECTED_START before entering protected mode; MACHINE_INIT puts its MP and EM bits back.
COMM_PM_MSW	equ	52h	; COMM_AREA: The machine status word the kernel had when it called the driver (MACHINE_INIT).
COMM_TSS386	equ	116h	; COMM_AREA: Nonzero for 386 task state segments (the LDT selector at 60h, packets of 182h bytes); this kernel clears it.
COMM_VCPI_CR3	equ	16Bh	; COMM_AREA: The page directory's physical address, the CR3 the VCPI mode switch loads (VCPI_INIT).
COMM_KERNEL_TSS	equ	183h	; COMM_AREA: TSS selector of the kernel's own task, set at start after ltr.
COMM_MAP_LOCK	equ	187h	; COMM_AREA: Nonzero makes READ_DESCRIPTOR take a selector as a real-mode segment (a descriptor of base value*16, limit FFFFh) instead of reading its descriptor from the GDT or the task's LDT; SVC_READ_LINEAR, SVC_WRITE_LINEAR and CHECK_HANDLE clear it while they work, the kernel only clears it, and nothing sets it.
COMM_SAVED_TR	equ	235h	; COMM_AREA: The kernel's task register, saved by MACHINE_INIT's return path and loaded again by SWITCH_TO_DRIVER.
COMM_SAVED_LDTR	equ	237h	; COMM_AREA: The kernel's LDT register, saved and loaded with COMM_SAVED_TR.
GDT_ALIAS_DESC	equ	8h	; GDT: GDT entry 8, the GDT alias, whose first six bytes serve as the LGDT operand.
GDT_SEL30_LIMIT	equ	30h	; GDT: Limit word of GDT entry 30h, set to FFFFh for a flat data segment before the VCPI switch.
GDT_SEL30_BASE_LO	equ	32h	; GDT: Low base word of GDT entry 30h, set to zero.
GDT_SEL30_BASE_ACCESS	equ	34h	; GDT: Base bits 16 to 23 and access byte 92h of GDT entry 30h.
GDT_SEL30_LIMIT_HI	equ	36h	; GDT: Granularity and high limit byte 8Fh plus top base byte of GDT entry 30h, giving a 4 GB segment.
IDT_ALIAS_DESC	equ	60h	; GDT: GDT entry 60h, the IDT alias, whose first six bytes serve as the LIDT operand.
IVT_INT_FF_SEGMENT	equ	3FEh	; LOW_MEMORY: Segment word of the INT FFh vector, saved before the reset and restored after it.
PC98_RESET_SP	equ	404h	; LOW_MEMORY: Stack pointer the PC-98 BIOS resumes with after a CPU reset through port F0h.
PC98_RESET_SS	equ	406h	; LOW_MEMORY: Stack segment the PC-98 BIOS resumes with after a CPU reset.
BIOS_RESET_VECTOR_OFF	equ	467h	; LOW_MEMORY: Offset of the BIOS resume address at 0040:0067 used after a CMOS shutdown reset.
BIOS_RESET_VECTOR_SEG	equ	469h	; LOW_MEMORY: Segment of the BIOS resume address at 0040:0069 used after a CMOS shutdown reset.
CACHE_FLUSH_READ_1	equ	8000h	; BIOS_ROM: F000:8000h, read through selector C0h (base F0000h), twice with CACHE_FLUSH_READ_2 (inferred: to flush a cache before the reset).
CACHE_FLUSH_READ_2	equ	0E000h	; BIOS_ROM: The other such address (F000:E000h).
BIOS_RESET_JMP_OFFSET	equ	0FFF1h	; BIOS_ROM: Offset operand of the far jump at F000:FFF0, used to find and patch the BIOS reset code.
PARAM_KERNEL_IP	equ	PARAM_BLOCK+13h	; DRIVER_DATA: Parameter block entry offset of the loaded kernel. (DRV_DATA:B4h)
KERNEL_IMAGE_SEG	equ	PARAM_BLOCK+17h	; DRIVER_DATA: DOS segment holding the loaded kernel image before it is moved. (DRV_DATA:B8h)
KERNEL_START_OFF	equ	PARAM_BLOCK+13h	; DRIVER_VARS: Offset of the kernel image's entry, used as the protected-mode jump target. (DRV_DATA:B4h)
KERNEL_IMAGE_SIZE	equ	PARAM_BLOCK+19h	; DRIVER_VARS: Size of the kernel image in paragraphs, a dword. (DRV_DATA:BAh)
EXT_KERNEL_SIZE	equ	PARAM_BLOCK+5Bh	; DRIVER_VARS: Size in bytes of the kernel's extended memory area, low word or whole dword. (DRV_DATA:FCh)
SAVED_INT67	equ	0h	; DRIVER_HEADER: Previous INT 67h vector, kept in the device header's link field.
VCPI_ENTRY_SELECTOR	equ	4Dh	; DRIVER_PM_DATA: Selector half of the VCPI far entry at 49h in COMM_SEG, nonzero when the driver runs under VCPI.
SAVED_GDTR	equ	16Fh	; DRIVER_PM_DATA: GDT register saved with sgdt in COMM_SEG before leaving protected mode.
PK_REQUEST	equ	6	; RECORD: a packet's request (M2's PACKET)
PK_FUNCTION	equ	8	; RECORD: its subfunction or argument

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

	public	TRACE_MESSAGE
	public	SELECTOR_TO_LINEAR
	public	READ_DESCRIPTOR
	public	READ_TASK_MEMORY
	public	WRITE_TASK_MEMORY
	public	SEND_TASK_REQUEST
	public	ENTER_PROTECTED
	public	CALL_PROTECTED
	public	A20_INIT
	public	A20_RESTORE
	public	SHL_32_C
	public	MACHINE_INIT
	public	VCPI_INIT
	public	VCPI_COPY_KERNEL
	public	DESCRIPTOR_TEMPLATE, EMM_DEVICE_NAME
; KERNEL_CODE_SEL_SEG: selector 20h, the kernel's code (as the kernel's IDT gates use it), the
; target of the far jumps into protected mode (PROTECTED_RETURN, PROTECTED_JUMP).
KERNEL_CODE_SEL_SEG	segment at 20h
	org	0
PROTECTED_CODE_SELECTOR	label	far
KERNEL_CODE_SEL_SEG	ends
	extrn	DRIVER_HEADER:byte
	extrn	COPY_FROM_LINEAR:near
	extrn	COPY_TO_LINEAR:near
	extrn	SVC_READ_LINEAR:far
	extrn	QUEUE_PACKET:near
	extrn	SELECT_PACKET:near
	extrn	PRINT_DECIMAL:near
	extrn	PRINT_HEX_WORD:near
	extrn	PRINT_STRING:near
	extrn	SHL_32:near
	extrn	SYNC_FRAME_PAGE_TABLE:near
	extrn	DRV_DATA_START:byte
	extrn	COMM_AREA_SEG:word, PARAM_BLOCK:byte, VCPI_PT_HANDLE:word, VCPI_MEM_HANDLE:word, VCPI_CR3:dword
	extrn	VCPI_PT_START:word, VCPI_FRAME_SEG:word, VCPI_PT_FREE:word, VCPI_MEM_PAGES:word, VCPI_MASTER_BASE:word
	extrn	VCPI_SLAVE_BASE:word
	extrn	DRV_STRINGS_START:byte
	extrn	MSG_SYSTEM:byte, MSG_A20_ENABLE_UNKNOWN:byte, MSG_A20_DISABLE_UNKNOWN:byte
	extrn	DRV_GDT_START:byte
	extrn	KSTACK_SEG_START:byte
	extrn	COMM_SEG_START:byte, COMM_SEG_SIZE:abs
	extrn	PM_STACK_SEG_START:byte
	extrn	TMSG_SEG_START:byte
	extrn	TMSG_TEXT_SEG_START:byte
	extrn	VCPI_DATA:byte
	extrn	INT67_HOOK:near

DRV_CODE	segment byte public 'CODE'
	assume	cs:DRV_CODE

TMF_NUMBER	equ	6	; the message number (the caller's TM_NUMBER word)
TMF_ARG_BYTES	equ	8	; bytes of arguments pushed above it (the caller's TM_ARG_BYTES word)
TMSG_TEXT_OFS	equ	1	; RECORD: in a 3-byte TMSG_SEG entry, the offset of the message's text (after its unread byte); the table is read from TMSG_SEG's offset 0, so TMSG_SEG_START must stay first in it
; TRACE_MESSAGE: message n (TM_NUMBER; its text through the table in TMSG_SEG) printed on standard
; output after "System: " (DOS functions 9 and 2; not the trace file), its %x, %d and %s taking the
; arguments pushed before it (%s a far pointer), then CR LF. Far call; registers kept. A minor bug:
; a '$' inside a %s argument is replaced by 0 for good (04967).
TRACE_MESSAGE:	push	bp	;@048E0
	mov	bp, sp	;@048E1
	push	ax	;@048E3
	push	bx	;@048E4
	push	cx	;@048E5
	push	dx	;@048E6
	push	si	;@048E7
	push	ds	;@048E8
	mov	ax, word ptr [bp+TMF_NUMBER]	;@048E9
	dec	ax	;@048EC
	mov	cx, 3	;@048ED
	mul	cx	;@048F0
	mov	bx, ax	;@048F2
	mov	ax, seg TMSG_SEG_START	;@048F4
	mov	ds, ax	;@048F7
	mov	bx, word ptr [bx+TMSG_TEXT_OFS]	;@048F9
	mov	ax, seg TMSG_TEXT_SEG_START	;@048FC
	mov	ds, ax	;@048FF
	mov	si, word ptr [bp+TMF_ARG_BYTES]	;@04901
	add	si, TMF_ARG_BYTES	; BP+SI: the first argument pushed (the highest)	;@04904
	push	cx	;@04907
	push	dx	;@04908
	mov	dx, offset MSG_SYSTEM	;@04909
	call	PRINT_STRING	;@0490C
	pop	dx	;@0490F
	pop	cx	;@04910
@@1:	mov	dl, byte ptr [bx]	;@04911
	or	dl, dl	;@04913
	je	@@8	;@04915
	cmp	dl, 25h	;@04917
	jne	@@7	;@0491A
	inc	bx	;@0491C
	mov	dl, byte ptr [bx]	;@0491D
	cmp	dl, 78h	;@0491F
	jne	@@2	;@04922
	mov	ax, word ptr [bp+si]	;@04924
	sub	si, 2	;@04926
	push	cx	;@04929
	mov	cx, ax	;@0492A
	call	PRINT_HEX_WORD	;@0492C
	pop	cx	;@0492F
	jmp	@@6	;@04930
@@2:	cmp	dl, 64h	;@04933
	jne	@@3	;@04936
	mov	ax, word ptr [bp+si]	;@04938
	sub	si, 2	;@0493A
	push	cx	;@0493D
	mov	cx, ax	;@0493E
	call	PRINT_DECIMAL	;@04940
	pop	cx	;@04943
	jmp	@@6	;@04944
@@3:	cmp	dl, 73h	;@04947
	jne	@@6	;@0494A
	push	ds	;@0494C
	lds	dx, dword ptr [bp+si-2]	;@0494D
	push	si	;@04950
	mov	si, dx	;@04951
@@4:	mov	al, byte ptr [si]	;@04953
	or	al, al	;@04955
	je	@@5	;@04957
	cmp	al, 24h	;@04959
	je	@@5	;@0495B
	inc	si	;@0495D
	jmp	@@4	;@0495E
@@5:	mov	byte ptr [si], 24h	;@04960
	mov	ah, 9	;@04963
	int	21h	;@04965
	mov	byte ptr [si], 0	;@04967
	pop	si	;@0496A
	sub	si, 4	;@0496B
	pop	ds	;@0496E
@@6:	inc	bx	;@0496F
	jmp	@@1	;@04970
@@7:	mov	ah, 2	;@04972
	int	21h	;@04974
	inc	bx	;@04976
	jmp	@@1	;@04977
@@8:	mov	ah, 2	;@04979
	mov	dl, 0Dh	;@0497B
	int	21h	;@0497D
	mov	ah, 2	;@0497F
	mov	dl, 0Ah	;@04981
	int	21h	;@04983
	pop	ds	;@04985
	pop	si	;@04986
	pop	dx	;@04987
	pop	cx	;@04988
	pop	bx	;@04989
	pop	ax	;@0498A
	pop	bp	;@0498B
	retf	;@0498C
	db	0	;@0498D
	dd	DRV_STRINGS_START

LTB_DESC	equ	-8	; the descriptor READ_DESCRIPTOR fills in (a DESCRIPTOR)
; SELECTOR_TO_LINEAR: AX:BX = the linear address of offset AX:BX in selector SI of task CX (the base
; from READ_DESCRIPTOR, no limit check); carry clear. ES is the communication area meanwhile. (It
; was named LINEAR_TO_BUFFER.)
SELECTOR_TO_LINEAR:	push	es	;@04992
	push	si	;@04993
	push	cx	;@04994
	push	dx	;@04995
	push	di	;@04996
	push	bp	;@04997
	mov	bp, sp	;@04998
	sub	sp, 8	;@0499A
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@0499D
	push	ax	;@049A1
	push	bx	;@049A2
	push	ds	;@049A3
	push	ax	;@049A4
	mov	ax, ss	;@049A5
	mov	ds, ax	;@049A7
	lea	bx, [bp+LTB_DESC]	;@049A9
	mov	ax, cx	;@049AC
	call	READ_DESCRIPTOR	;@049AE
	pop	ax	;@049B1
	pop	ds	;@049B2
	jb	@@1	;@049B3
	lea	si, [bp+LTB_DESC]	;@049B5
	mov	bx, word ptr ss:[si+D_BASE_LO]	;@049B8
	mov	al, byte ptr ss:[si+D_BASE_MID]	;@049BC
	mov	ah, byte ptr ss:[si+D_BASE_HI]	;@049C0
	pop	dx	;@049C4
	pop	cx	;@049C5
	add	bx, dx	;@049C6
	adc	ax, cx	;@049C8
	clc	;@049CA
	jmp	@@2	;@049CB
@@1:	pop	bx	;@049CE
	pop	bx	;@049CF
	stc	;@049D0
@@2:	mov	sp, bp	;@049D1
	pop	bp	;@049D3
	pop	di	;@049D4
	pop	dx	;@049D5
	pop	cx	;@049D6
	pop	si	;@049D7
	pop	es	;@049D8
	ret	;@049D9

MAPL_TASK	equ	-2	; AX at entry: the task (TSS selector) whose LDT an LDT selector is read from (inferred)
MAPL_LDT	equ	-4	; that task's LDT selector, read from its TSS (offset 2Ah, or 60h for a 386 TSS)
; READ_DESCRIPTOR: the descriptor of selector SI copied to DS:BX: a GDT selector's from the GDT
; (COMM_GDT_LINEAR), an LDT selector's from the LDT of task AX (the LDT selector read from its TSS
; at 2Ah, or 60h when COMM_TSS386). While COMM_MAP_LOCK is nonzero SI is a real-mode segment
; instead, and a descriptor is made for it (base SI*16, limit FFFFh, access F2h). Registers kept.
; (It was named MAP_LINEAR.)
READ_DESCRIPTOR:	push	ax	;@049DA
	push	cx	;@049DB
	push	dx	;@049DC
	push	bx	;@049DD
	push	si	;@049DE
	push	di	;@049DF
	push	ds	;@049E0
	push	bp	;@049E1
	mov	bp, sp	;@049E2
	sub	sp, 4	;@049E4
	mov	word ptr [bp+MAPL_TASK], ax	;@049E7
	mov	di, bx	;@049EA
	cmp	word ptr es:[COMM_MAP_LOCK], 0	;@049EC
	je	@@1	;@049F2
	xor	ax, ax	;@049F4
	mov	bx, si	;@049F6
	mov	al, 4	;@049F8
	call	SHL_32	;@049FA
	mov	si, di	;@049FD
	mov	word ptr [si+D_BASE_LO], bx	;@049FF
	mov	byte ptr [si+D_BASE_MID], al	;@04A02
	mov	byte ptr [si+D_BASE_HI], ah	;@04A05
	mov	ax, 1	;@04A08
	xor	bx, bx	;@04A0B
	push	cx	;@04A0D
	push	ax	;@04A0E
	push	bx	;@04A0F
	sub	bx, 1	;@04A10
	sbb	ax, 0	;@04A13
	mov	word ptr [si], bx	;@04A16
	mov	cl, byte ptr [si+D_LIMIT_HI]	;@04A18
	and	cl, 0F0h	;@04A1B
	and	al, 0Fh	;@04A1E
	or	cl, al	;@04A20
	mov	byte ptr [si+D_LIMIT_HI], cl	;@04A22
	pop	bx	;@04A25
	pop	ax	;@04A26
	pop	cx	;@04A27
	push	cx	;@04A28
	mov	cl, 0	;@04A29
	and	cl, 1	;@04A2B
	shl	cl, 1	;@04A2E
	shl	cl, 1	;@04A30
	shl	cl, 1	;@04A32
	shl	cl, 1	;@04A34
	shl	cl, 1	;@04A36
	shl	cl, 1	;@04A38
	and	byte ptr [si+D_LIMIT_HI], 0BFh	;@04A3A
	or	byte ptr [si+D_LIMIT_HI], cl	;@04A3E
	pop	cx	;@04A41
	push	cx	;@04A42
	mov	cl, 0	;@04A43
	shl	cl, 1	;@04A45
	shl	cl, 1	;@04A47
	shl	cl, 1	;@04A49
	shl	cl, 1	;@04A4B
	shl	cl, 1	;@04A4D
	shl	cl, 1	;@04A4F
	shl	cl, 1	;@04A51
	and	byte ptr [si+D_LIMIT_HI], 7Fh	;@04A53
	or	byte ptr [si+D_LIMIT_HI], cl	;@04A57
	pop	cx	;@04A5A
	mov	byte ptr [si+D_ACCESS], 0F2h	;@04A5B
	mov	ax, 0	;@04A5F
	clc	;@04A62
	jmp	@@6	;@04A63
@@1:	mov	cx, si	;@04A66
	shr	cx, 1	;@04A68
	shr	cx, 1	;@04A6A
	and	cx, 1	;@04A6C
	cmp	cx, 0	;@04A6F
	jne	@@2	;@04A72
	mov	bx, word ptr es:[COMM_GDT_LINEAR]	;@04A74
	mov	ax, word ptr es:[COMM_GDT_LINEAR+2]	;@04A79
	and	si, -8	;@04A7D
	add	bx, si	;@04A80
	adc	ax, 0	;@04A82
	jmp	@@5	;@04A85
@@2:	push	ss	;@04A88
	lea	ax, [bp+MAPL_LDT]	;@04A89
	push	ax	;@04A8C
	mov	ax, 2	;@04A8D
	push	ax	;@04A90
	xor	ax, ax	;@04A91
	push	ax	;@04A93
	cmp	byte ptr es:[COMM_TSS386], 0	;@04A94
	je	@@3	;@04A9A
	mov	ax, 60h	;@04A9C
	jmp	@@4	;@04A9F
@@3:	mov	ax, 2Ah	;@04AA2
@@4:	push	ax	;@04AA5
	push	word ptr [bp+MAPL_TASK]	;@04AA6
	push	word ptr [bp+MAPL_TASK]	;@04AA9
	call	far ptr SVC_READ_LINEAR	;@04AAC
	add	sp, 0Eh	;@04AB1
	push	ds	;@04AB4
	push	di	;@04AB5
	mov	ax, 8	;@04AB6
	push	ax	;@04AB9
	xor	ax, ax	;@04ABA
	push	ax	;@04ABC
	mov	ax, si	;@04ABD
	and	ax, 0FFF8h	;@04ABF
	push	ax	;@04AC2
	push	word ptr [bp+MAPL_LDT]	;@04AC3
	push	word ptr [bp+MAPL_TASK]	;@04AC6
	call	far ptr SVC_READ_LINEAR	;@04AC9
	add	sp, 0Eh	;@04ACE
	jmp	@@6	;@04AD1
@@5:	push	es	;@04AD4
	mov	dx, ds	;@04AD5
	mov	es, dx	;@04AD7
	mov	cx, 8	;@04AD9
	call	COPY_FROM_LINEAR	;@04ADC
	pop	es	;@04ADF
	clc	;@04AE0
	mov	ax, 0	;@04AE1
@@6:	mov	sp, bp	;@04AE4
	pop	bp	;@04AE6
	pop	ds	;@04AE7
	pop	di	;@04AE8
	pop	si	;@04AE9
	pop	bx	;@04AEA
	pop	dx	;@04AEB
	pop	cx	;@04AEC
	pop	ax	;@04AED
	ret	;@04AEE

; READ_TASK_MEMORY, WRITE_TASK_MEMORY: CX bytes copied from offset AX:BX of selector SI in task DX
; to ES:DI, or from ES:DI to it (SELECTOR_TO_LINEAR, then COPY_FROM_LINEAR or COPY_TO_LINEAR); AX =
; 0. (They were named READ_LINEAR and WRITE_LINEAR.)
READ_TASK_MEMORY:	push	ds	;@04AEF
	push	bx	;@04AF0
	push	dx	;@04AF1
	push	ax	;@04AF2
	mov	ax, seg DRV_DATA_START	;@04AF3
	mov	ds, ax	;@04AF6
	pop	ax	;@04AF8
	push	cx	;@04AF9
	mov	cx, dx	;@04AFA
	call	SELECTOR_TO_LINEAR	;@04AFC
	pop	cx	;@04AFF
	jae	@@1	;@04B00
	pop	dx	;@04B02
	pop	bx	;@04B03
	pop	ds	;@04B04
	ret	;@04B05
@@1:	call	COPY_FROM_LINEAR	;@04B06
	mov	ax, 0	;@04B09
	pop	dx	;@04B0C
	pop	bx	;@04B0D
	pop	ds	;@04B0E
	ret	;@04B0F
; WRITE_TASK_MEMORY: the writing half: CX bytes from ES:DI to offset AX:BX of selector SI in task
; DX.
WRITE_TASK_MEMORY:	push	ds	;@04B10
	push	bx	;@04B11
	push	cx	;@04B12
	push	dx	;@04B13
	push	ax	;@04B14
	mov	ax, seg DRV_DATA_START	;@04B15
	mov	ds, ax	;@04B18
	pop	ax	;@04B1A
	push	cx	;@04B1B
	mov	cx, dx	;@04B1C
	call	SELECTOR_TO_LINEAR	;@04B1E
	pop	cx	;@04B21
	jae	@@1	;@04B22
	pop	dx	;@04B24
	pop	cx	;@04B25
	pop	bx	;@04B26
	pop	ds	;@04B27
	ret	;@04B28
@@1:	call	COPY_TO_LINEAR	;@04B29
	mov	ax, 0	;@04B2C
	pop	dx	;@04B2F
	pop	cx	;@04B30
	pop	bx	;@04B31
	pop	ds	;@04B32
	ret	;@04B33
	db	0Ch dup (0)	;@04B34

; SEND_TASK_REQUEST: request 1Ah (the kernel's RUN_TASK_REQUEST) with function BX sent (2, 4, 5,
; 6, 9): a packet from SELECT_PACKET (AL 1), queued by QUEUE_PACKET, which switches to the kernel
; (CALL_PROTECTED). It does not wait for the answer. (It was named SEND_SIMPLE_REQUEST.)
SEND_TASK_REQUEST:	push	ax	;@04B40
	push	di	;@04B41
	mov	al, 1	;@04B42
	call	SELECT_PACKET	;@04B44
	mov	word ptr es:[di+PK_REQUEST], 1Ah	;@04B47
	mov	word ptr es:[di+PK_FUNCTION], bx	;@04B4D
	call	QUEUE_PACKET	;@04B51
	pop	di	;@04B54
	pop	ax	;@04B55
	ret	;@04B56

; ENTER_PROTECTED, CALL_PROTECTED, PROTECTED_RETURN: the switches to the kernel. Each saves the
; registers and COMM_DRIVER_SS:SP, enables A20 and pushes an iret frame to the code after
; PROTECTED_RETURN's jump (4BF4h), where MACHINE_INIT's return path comes back. ENTER_PROTECTED,
; used once, starts the kernel at its entry (PROTECTED_START, or VCPI_START_KERNEL under VCPI), after
; patching PROTECTED_RETURN's jump with COMM_KERNEL_ENTRY.
ENTER_PROTECTED:	mov	ax, word ptr es:[COMM_KERNEL_ENTRY]	;@04B57
	mov	word ptr cs:PROTECTED_RETURN+1, ax	;@04B5B
	pusha	;@04B5F
	push	ds	;@04B60
	push	es	;@04B61
	cli	;@04B62
	call	A20_ENABLE	;@04B63
	push	word ptr es:[COMM_DRIVER_SS]	;@04B66
	push	word ptr es:[COMM_DRIVER_SP]	;@04B6B
	pushf	;@04B70
	push	cs	;@04B71
	push	offset PROTECTED_RESUME	;@04B72
	mov	word ptr es:[COMM_DRIVER_SS], ss	;@04B75
	mov	word ptr es:[COMM_DRIVER_SP], sp	;@04B7A
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0	;@04B7F
	je	@@1	;@04B85
	jmp	far ptr VCPI_START_KERNEL	;@04B87
@@1:	jmp	near ptr $+65Ah	; to PROTECTED_START (DRV_PM_CODE): TASM 2.51 refuses a near jump to another segment ("Near jump or call to different CS"); it works because DRV_PM_CODE lies in DRV_CODE's 64K frame, and breaks if DRV_CODE grows or DRV_PM_CODE moves	;@04B8C
; CALL_PROTECTED: a switch back into the running kernel at COMM_KERNEL_ENTRY (its re-entry path):
; A20 enabled unless under VCPI, the real-mode MSW kept in COMM_REAL_MSW; under VCPI through
; VCPI_REENTER_KERNEL, otherwise the GDT and IDT loaded, PE and MP set, and PROTECTED_RETURN's jump.
CALL_PROTECTED:	pusha	;@04B8F
	push	ds	;@04B90
	push	es	;@04B91
	cli	;@04B92
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0	;@04B93
	jne	@@1	;@04B99
	call	A20_ENABLE	;@04B9B
@@1:	push	word ptr es:[COMM_DRIVER_SS]	;@04B9E
	push	word ptr es:[COMM_DRIVER_SP]	;@04BA3
	pushf	;@04BA8
	push	cs	;@04BA9
	push	offset PROTECTED_RESUME	;@04BAA
	mov	word ptr es:[COMM_DRIVER_SS], ss	;@04BAD
	mov	word ptr es:[COMM_DRIVER_SP], sp	;@04BB2
	smsw	ax	;@04BB7
	mov	word ptr es:[COMM_REAL_MSW], ax	;@04BBA
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0	;@04BBE
	je	@@2	;@04BC4
	call	VCPI_REENTER_KERNEL	;@04BC6
@@2:	mov	ds, word ptr es:[COMM_GDT_SEG]	;@04BC9
	test	word ptr cs:A20_STATE+1, 60h	;@04BCE
	je	@@3	;@04BD5
	mov	al, 30h	;@04BD7
	out	20h, al	;@04BD9
@@3:	lgdt	fword ptr ds:[GDT_ALIAS_DESC]	;@04BDB
	lidt	fword ptr ds:[IDT_ALIAS_DESC]	;@04BE0
	smsw	ax	;@04BE5
	or	ax, 3	;@04BE8
	lmsw	ax	;@04BEB
; PROTECTED_RETURN: the far jump to 20h:COMM_KERNEL_ENTRY (patched by ENTER_PROTECTED); after it
; (4BF4h), where the driver comes back from protected mode, the saved COMM_DRIVER_SS:SP and the
; registers are restored.
PROTECTED_RETURN:	jmp	far ptr PROTECTED_CODE_SELECTOR	;@04BEE
	db	90h	;@04BF3
PROTECTED_RESUME	equ	$
	pop	word ptr es:[COMM_DRIVER_SP]	;@04BF4
	pop	word ptr es:[COMM_DRIVER_SS]	;@04BF9
	pop	es	;@04BFE
	pop	ds	;@04BFF
	popa	;@04C00
	ret	;@04C01

VSW_CR3	equ	0	; the VCPI mode switch structure built on the stack: CR3
VSW_GDTR	equ	4	; linear address of the GDTR image (DRV_PM_CODE:40Ah)
VSW_IDTR	equ	8	; linear address of the IDTR image (DRV_PM_CODE:410h)
VSW_LDTR	equ	0Ch	; the LDT selector (0)
VSW_TR	equ	0Eh	; the task register (COMM_KERNEL_TSS, or 140h)
VSW_EIP	equ	10h	; the protected-mode entry, a dword (COMM_KERNEL_ENTRY)
VSW_CS	equ	14h	; and its selector (20h)
; VCPI_REENTER_KERNEL: CALL_PROTECTED's switch under VCPI: the EMS frame's page table entries
; refreshed first if INT67_HOOK saw a mapping call (SYNC_FRAME_PAGE_TABLE), the DE0Ch structure
; built on the stack (VSW_*) and INT 67h DE0Ch, into the kernel at 20h:COMM_KERNEL_ENTRY. It does
; not return. (It was named PROTECTED_ENTRY.)
VCPI_REENTER_KERNEL:	sub	sp, 16h	;@04C02
	mov	bp, sp	;@04C05
	mov	ax, seg DRV_DATA_START	;@04C07
	mov	ds, ax	;@04C0A
	xor	dl, dl	;@04C0C
	xchg	byte ptr cs:DRIVER_HEADER+4, dl	;@04C0E
	cmp	dl, 0	;@04C13
	je	@@1	;@04C16
	call	SYNC_FRAME_PAGE_TABLE	;@04C18
@@1:	.386p	;@04C1B
	mov	eax, dword ptr ds:[VCPI_CR3]
	.286p
	.386p
	mov	dword ptr [bp+VSW_CR3], eax	;@04C1F
	.286p
	.386p
	xor	ebx, ebx	;@04C23
	.286p
	mov	bx, DRV_PM_CODE	;@04C26
	.386p
	shl	ebx, 4	;@04C29
	.286p
	.386p
	xor	eax, eax	;@04C2D
	.286p
	mov	ax, offset MACHINE_DATA	;@04C30
	.386p
	add	ebx, eax	;@04C33
	.286p
	.386p
	mov	dword ptr [bp+VSW_GDTR], ebx	;@04C36
	.286p
	.386p
	xor	ebx, ebx	;@04C3A
	.286p
	mov	bx, DRV_PM_CODE	;@04C3D
	.386p
	shl	ebx, 4	;@04C40
	.286p
	.386p
	xor	eax, eax	;@04C44
	.286p
	mov	ax, offset MACHINE_DATA+6	;@04C47
	.386p
	add	ebx, eax	;@04C4A
	.286p
	.386p
	mov	dword ptr [bp+VSW_IDTR], ebx	;@04C4D
	.286p
	mov	word ptr [bp+VSW_LDTR], 0	;@04C51
	mov	ax, word ptr es:[COMM_KERNEL_TSS]	;@04C56
	cmp	ax, 0	;@04C5A
	jne	@@2	;@04C5D
	push	ds	;@04C5F
	mov	ax, seg DRV_GDT_START	;@04C60
	mov	ds, ax	;@04C63
	mov	ax, 140h	;@04C65
	mov	bx, ax	;@04C68
	and	byte ptr [bx+D_ACCESS], 0FDh	; the TSS's busy bit cleared	;@04C6A
	pop	ds	;@04C6E
@@2:	mov	word ptr [bp+VSW_TR], ax	;@04C6F
	xor	ax, ax	;@04C72
	mov	bx, word ptr es:[COMM_KERNEL_ENTRY]	;@04C74
	mov	word ptr [bp+VSW_EIP], bx	;@04C79
	mov	word ptr [bp+VSW_EIP+2], ax	;@04C7C
	mov	ax, 20h	;@04C7F
	mov	word ptr [bp+VSW_CS], ax	;@04C82
	.386p
	xor	esi, esi	;@04C85
	.286p
	push	bp	;@04C88
	.386p
	xor	ebp, ebp	;@04C89
	.286p
	pop	bp	;@04C8C
	mov	si, ss	;@04C8D
	.386p
	shl	esi, 4	;@04C8F
	.286p
	.386p
	add	esi, ebp	;@04C93
	.286p
	mov	ax, 0DE0Ch	;@04C96
	int	67h	;@04C99

; A20_METHODS, A20_STATE, A20_KBC_STATE, A20_PORT_STATE: the A20 methods for enabling and
; disabling, and the states found.
A20_METHODS	db	0, 0	;@04C9B
	db	0, 0	;@04C9D
A20_STATE	db	0Ch dup (0)	;@04C9F
A20_KBC_STATE	db	0, 0	;@04CAB
A20_PORT_STATE	db	0, 0	;@04CAD

; A20_INIT, A20_TEST, A20_SET_FLAG, A20_RESTORE, A20_ENABLE, A20_DISABLE, KBC_WRITE_OUTPUT_PORT, KBC_WAIT:
; the A20 line, by the methods of the machine record (1, 2 keyboard controller output port; 3 port
; 92h; 4 port F2h; 5 XMS; 6 keyboard controller commands B9h/B1h, A9h, AEh; 7 none), tested by the
; wrap of 0000:0020 onto FFFF:0030.
; A20_INIT: the first 16 bytes of the parameter block's machine record (DS:A3h) copied to
; A20_METHODS and A20_STATE (both methods 7 under VCPI), whether A20 is on noted (A20_SET_FLAG),
; and with MR_FLAGS 10h the XMS driver's entry fetched (INT 2Fh 4310h) into A20_KBC_STATE (a far
; pointer, with A20_PORT_STATE). SI and DI are not kept.
A20_INIT:	push	ax	;@04CAF
	push	es	;@04CB0
	push	bx	;@04CB1
	push	cx	;@04CB2
	mov	cx, 10h	;@04CB3
	mov	si, offset PARAM_BLOCK	;@04CB6
	add	si, 2	;@04CB9
	push	es	;@04CBC
	push	cs	;@04CBD
	pop	es	;@04CBE
	mov	di, offset A20_METHODS	;@04CBF
	cld	;@04CC2
	rep movsb	;@04CC3
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@04CC5
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0	;@04CC9
	je	@@1	;@04CCF
	mov	byte ptr cs:A20_METHODS, 7	;@04CD1
	mov	byte ptr cs:A20_METHODS+1, 7	;@04CD7
@@1:	pop	es	;@04CDD
	call	A20_SET_FLAG	;@04CDE
	test	word ptr cs:A20_STATE+1, 10h	;@04CE1
	je	@@2	;@04CE8
	mov	ax, 4310h	;@04CEA
	int	2Fh	;@04CED
	mov	word ptr cs:A20_KBC_STATE, bx	;@04CEF
	mov	word ptr cs:A20_PORT_STATE, es	;@04CF4
@@2:	pop	cx	;@04CF9
	pop	bx	;@04CFA
	pop	es	;@04CFB
	pop	ax	;@04CFC
	ret	;@04CFD
; A20_TEST_LOW, A20_TEST_HIGH: the two far addresses A20_TEST compares, 0000:0020 and FFFF:0030,
; the same byte when the A20 line is off.
A20_TEST_LOW	dw	20h, 0	;@04CFE
A20_TEST_HIGH	dw	30h, 0FFFFh	;@04D02
; A20_TEST: carry when the A20 line is on (A20_TEST_LOW and A20_TEST_HIGH differ); clear when they
; read the same memory (A20 off; also when only their fourth words differ, as jcxz sees CX 0).
A20_TEST:	push	ds	;@04D06
	push	es	;@04D07
	push	cx	;@04D08
	push	si	;@04D09
	push	di	;@04D0A
	lds	si, dword ptr cs:A20_TEST_LOW	;@04D0B
	les	di, dword ptr cs:A20_TEST_HIGH	;@04D10
	mov	cx, 4	;@04D15
	cld	;@04D18
	repe cmpsw	;@04D19
	jcxz	@@1	;@04D1B
	stc	;@04D1D
	jmp	short @@2	;@04D1E
@@1:	clc	;@04D20
@@2:	pop	di	;@04D21
	pop	si	;@04D22
	pop	cx	;@04D23
	pop	es	;@04D24
	pop	ds	;@04D25
	ret	;@04D26

; A20_WAS_ON: 1 when A20 was already enabled.
A20_WAS_ON	db	0	;@04D27
; A20_SET_FLAG: A20_WAS_ON = whether A20 was on at start.
A20_SET_FLAG:	call	A20_TEST	;@04D28
	jae	@@1	;@04D2B
	mov	byte ptr cs:A20_WAS_ON, 1	;@04D2D
	jmp	@@2	;@04D33
@@1:	mov	byte ptr cs:A20_WAS_ON, 0	;@04D36
@@2:	ret	;@04D3C
; A20_RESTORE: A20 set back to what A20_SET_FLAG found.
A20_RESTORE:	cmp	byte ptr cs:A20_WAS_ON, 0	;@04D3D
	jne	@@1	;@04D43
	call	A20_DISABLE	;@04D45
	jmp	@@2	;@04D48
@@1:	call	A20_ENABLE	;@04D4B
@@2:	ret	;@04D4E
; A20_ENABLE: A20 switched on, by the method A20_INIT chose (A20_METHODS), and tested.
A20_ENABLE:	push	ax	;@04D4F
	push	bx	;@04D50
	push	cx	;@04D51
	push	dx	;@04D52
	call	A20_TEST	;@04D53
	jae	@@1	;@04D56
	jmp	@@15	;@04D58
@@1:	mov	al, byte ptr cs:A20_METHODS	;@04D5B
	cmp	al, 2	;@04D5F
	jne	@@2	;@04D61
	mov	al, 0	;@04D63
	mov	ah, 0DFh	;@04D65
	call	KBC_WRITE_OUTPUT_PORT	;@04D67
	jmp	@@12	;@04D6A
@@2:	cmp	al, 1	;@04D6D
	jne	@@3	;@04D6F
	mov	al, 1	;@04D71
	mov	ah, 0DFh	;@04D73
	call	KBC_WRITE_OUTPUT_PORT	;@04D75
	jmp	@@12	;@04D78
@@3:	cmp	al, 3	;@04D7B
	jne	@@7	;@04D7D
	in	al, 92h	;@04D7F
	jmp	short @@4	;@04D81
@@4:	jmp	short @@5	;@04D83
@@5:	jmp	short @@6	;@04D85
@@6:	or	al, 2	;@04D87
	out	92h, al	;@04D89
	jmp	@@12	;@04D8B
@@7:	cmp	al, 4	;@04D8E
	jne	@@8	;@04D90
	mov	al, 0	;@04D92
	out	0F2h, al	;@04D94
	jmp	@@12	;@04D96
@@8:	cmp	al, 5	;@04D99
	jne	@@9	;@04D9B
	mov	ah, 4	;@04D9D
	call	dword ptr cs:A20_KBC_STATE	;@04D9F
	mov	ah, 3	;@04DA4
	call	dword ptr cs:A20_KBC_STATE	;@04DA6
	cmp	ax, 1	;@04DAB
	je	@@15	;@04DAE
	jmp	@@16	;@04DB0
	jmp	@@12	;@04DB3
@@9:	cmp	al, 6	;@04DB6
	jne	@@10	;@04DB8
	call	KBC_WAIT	;@04DBA
	mov	al, 0B9h	;@04DBD
	out	64h, al	;@04DBF
	call	KBC_WAIT	;@04DC1
	mov	al, 0A9h	;@04DC4
	out	64h, al	;@04DC6
	call	KBC_WAIT	;@04DC8
	mov	al, 0AEh	;@04DCB
	out	64h, al	;@04DCD
	call	KBC_WAIT	;@04DCF
	jmp	@@12	;@04DD2
@@10:	cmp	al, 7	;@04DD5
	jne	@@11	;@04DD7
	jmp	@@15	;@04DD9
	jmp	@@12	;@04DDC
@@11:	push	dx	;@04DDF
	mov	dx, offset MSG_A20_ENABLE_UNKNOWN	;@04DE0
	call	PRINT_STRING	;@04DE3
	pop	dx	;@04DE6
	mov	al, 1	;@04DE7
	mov	ah, 4Ch	;@04DE9
	int	21h	;@04DEB
@@12:	xor	bx, bx	;@04DED
@@13:	call	A20_TEST	;@04DEF
	jb	@@15	;@04DF2
	dec	bx	;@04DF4
	cmp	bx, 0	;@04DF5
	jne	@@14	;@04DF8
	jmp	@@16	;@04DFA
	jmp	@@15	;@04DFD
@@14:	jmp	@@13	;@04E00
@@15:	pop	dx	;@04E02
	pop	cx	;@04E03
	pop	bx	;@04E04
	pop	ax	;@04E05
	ret	;@04E06
@@16:	sub	sp, 4	;@04E07
	push	bp	;@04E0A
	mov	bp, sp	;@04E0B
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@04E0D
	mov	word ptr [bp+TM_NUMBER], 2	;@04E12
	pop	bp	;@04E17
	nosmart
	call	far ptr TRACE_MESSAGE	;@04E18
	smart
	add	sp, 4	;@04E1D
	mov	al, 1	;@04E20
	mov	ah, 4Ch	;@04E22
	int	21h	;@04E24
; A20_DISABLE: A20 switched off by the disable method (A20_METHODS+1; 4 and 7 do nothing), then up
; to 65536 tests for it to go off, without an error if it does not.
A20_DISABLE:	push	ax	;@04E26
	push	bx	;@04E27
	push	cx	;@04E28
	push	dx	;@04E29
	mov	al, byte ptr cs:A20_METHODS+1	;@04E2A
	cmp	al, 2	;@04E2E
	jne	@@1	;@04E30
	mov	al, 0	;@04E32
	mov	ah, 0DDh	;@04E34
	call	KBC_WRITE_OUTPUT_PORT	;@04E36
	jmp	@@12	;@04E39
@@1:	cmp	al, 1	;@04E3C
	jne	@@2	;@04E3E
	mov	al, 1	;@04E40
	mov	ah, 0DDh	;@04E42
	call	KBC_WRITE_OUTPUT_PORT	;@04E44
	jmp	@@12	;@04E47
@@2:	cmp	al, 3	;@04E4A
	jne	@@6	;@04E4C
	in	al, 92h	;@04E4E
	jmp	short @@3	;@04E50
@@3:	jmp	short @@4	;@04E52
@@4:	jmp	short @@5	;@04E54
@@5:	and	al, 0FDh	;@04E56
	out	92h, al	;@04E58
	jmp	@@12	;@04E5A
@@6:	cmp	al, 4	;@04E5D
	jne	@@7	;@04E5F
	jmp	@@12	;@04E61
@@7:	cmp	al, 5	;@04E64
	jne	@@9	;@04E66
	mov	ah, 4	;@04E68
	call	dword ptr cs:A20_KBC_STATE	;@04E6A
	cmp	bl, 80h	;@04E6F
	jb	@@8	;@04E72
	jmp	@@15	;@04E74
@@8:	jmp	@@12	;@04E77
@@9:	cmp	al, 6	;@04E7A
	jne	@@10	;@04E7C
	call	KBC_WAIT	;@04E7E
	mov	al, 0B1h	;@04E81
	out	64h, al	;@04E83
	call	KBC_WAIT	;@04E85
	mov	al, 0A9h	;@04E88
	out	64h, al	;@04E8A
	call	KBC_WAIT	;@04E8C
	mov	al, 0AEh	;@04E8F
	out	64h, al	;@04E91
	call	KBC_WAIT	;@04E93
	jmp	@@12	;@04E96
@@10:	cmp	al, 7	;@04E99
	jne	@@11	;@04E9B
	jmp	@@15	;@04E9D
	jmp	@@12	;@04EA0
@@11:	push	dx	;@04EA3
	mov	dx, offset MSG_A20_DISABLE_UNKNOWN	;@04EA4
	call	PRINT_STRING	;@04EA7
	pop	dx	;@04EAA
	mov	al, 1	;@04EAB
	mov	ah, 4Ch	;@04EAD
	int	21h	;@04EAF
@@12:	xor	bx, bx	;@04EB1
@@13:	call	A20_TEST	;@04EB3
	jae	@@15	;@04EB6
	dec	bx	;@04EB8
	cmp	bx, 0	;@04EB9
	jne	@@14	;@04EBC
	jmp	@@15	;@04EBE
	jmp	@@15	;@04EC1
@@14:	jmp	@@13	;@04EC4
@@15:	pop	dx	;@04EC6
	pop	cx	;@04EC7
	pop	bx	;@04EC8
	pop	ax	;@04EC9
	ret	;@04ECA
; KBC_WRITE_OUTPUT_PORT: AH written to the keyboard controller's output port (command D1h to port
; 64h, the byte to port 60h; DFh gates A20 on, DDh off), then with AL 1 an FFh command (a pulse);
; it stops at the first timeout of KBC_WAIT. (It was named KBC_COMMAND.)
KBC_WRITE_OUTPUT_PORT:	push	ax	;@04ECB
	push	bx	;@04ECC
	mov	bx, ax	;@04ECD
	call	KBC_WAIT	;@04ECF
	jne	@@10	;@04ED2
	jmp	short @@1	;@04ED4
@@1:	jmp	short @@2	;@04ED6
@@2:	jmp	short @@3	;@04ED8
@@3:	jmp	short @@4	;@04EDA
@@4:	jmp	short @@5	;@04EDC
@@5:	jmp	short @@6	;@04EDE
@@6:	mov	al, 0D1h	;@04EE0
	out	64h, al	;@04EE2
	call	KBC_WAIT	;@04EE4
	jne	@@10	;@04EE7
	jmp	short @@7	;@04EE9
@@7:	jmp	short @@8	;@04EEB
@@8:	jmp	short @@9	;@04EED
@@9:	mov	al, ah	;@04EEF
	out	60h, al	;@04EF1
	call	KBC_WAIT	;@04EF3
	jne	@@10	;@04EF6
	cmp	bl, 1	;@04EF8
	jne	@@10	;@04EFB
	mov	al, 0FFh	;@04EFD
	out	64h, al	;@04EFF
	call	KBC_WAIT	;@04F01
@@10:	pop	bx	;@04F04
	pop	ax	;@04F05
	ret	;@04F06
; KBC_WAIT: waits (10000 tries) for the keyboard controller's input buffer to empty; ZF set when it
; did.
KBC_WAIT:	push	cx	;@04F07
	mov	cx, 2710h	;@04F08
@@1:	in	al, 64h	;@04F0B
	test	al, 2	;@04F0D
	loopne	@@1	;@04F0F
	pop	cx	;@04F11
	ret	;@04F12
DRV_CODE	ends

DRV_PM_CODE	segment para public 'CODE'
	assume	cs:DRV_PM_CODE

; SHL_32_C, SHR_32_C: AX:BX shifted by CL.
SHL_32_C:	push	dx	;@050A0
	mov	ch, cl	;@050A1
	shl	ax, cl	;@050A3
	mov	dx, bx	;@050A5
	shl	bx, cl	;@050A7
	mov	cl, 10h	;@050A9
	sub	cl, ch	;@050AB
	shr	dx, cl	;@050AD
	or	ax, dx	;@050AF
	pop	dx	;@050B1
	ret	;@050B2
; SHR_32_C: AX:BX shifted right by CL.
SHR_32_C:	push	dx	;@050B3
	mov	ch, cl	;@050B4
	shr	bx, cl	;@050B6
	mov	dx, ax	;@050B8
	shr	ax, cl	;@050BA
	mov	cl, 10h	;@050BC
	sub	cl, ch	;@050BE
	shl	dx, cl	;@050C0
	or	bx, dx	;@050C2
	pop	dx	;@050C4
	ret	;@050C5

; DESCRIPTOR_TEMPLATE: not a descriptor template: the first 18 bytes of the kernel's code, its
; start table (KERNEL_SELECTORS: the paragraphs of KIDT, KDATA, KSTUBS, KCODE, KCODE, KBSS at +4 to
; +14, the re-entry offset at +16), copied by M2 (01505); its first dword is replaced by the pool
; base (PM_POOL_BASE, 0 unless the kernel is loaded high). SET_COMM_ADDRESSES reads it.
DESCRIPTOR_TEMPLATE	db	12h dup (0)	;@050C6

; SET_COMM_ADDRESSES: the communication area's addresses set: the segments of the communication
; area, KSTACK_SEG, this code, PM_STACK_SEG and DRV_GDT, the GDT's linear address, the paragraphs
; of the kernel's IDT, data, stubs, code and end (its start table's segment words, moved by the
; pool base when the kernel is loaded high), and COMM_KERNEL_ENTRY from the table's word at +16. No
; descriptor is written (DESCRIPTORS_INIT does that). (It was named BUILD_DESCRIPTORS.)
SET_COMM_ADDRESSES:	push	ax	;@050D8
	push	bx	;@050D9
	push	si	;@050DA
	push	di	;@050DB
	push	ds	;@050DC
	xor	ax, ax	;@050DD
	mov	bx, es	;@050DF
	mov	word ptr es:[COMM_SELF_SEG], bx	;@050E1
	mov	word ptr es:[COMM_SELF_SEG+2], ax	;@050E6
	mov	bx, seg KSTACK_SEG_START	;@050EA
	mov	word ptr es:[COMM_KSTACK_SEG], bx	;@050ED
	mov	word ptr es:[COMM_KSTACK_SEG+2], ax	;@050F2
	mov	bx, seg SHL_32_C	;@050F6
	mov	word ptr es:[COMM_DRIVER_CODE_SEG], bx	;@050F9
	mov	word ptr es:[COMM_DRIVER_CODE_SEG+2], ax	;@050FE
	mov	bx, seg PM_STACK_SEG_START	;@05102
	mov	word ptr es:[COMM_PM_STACK_SEG], bx	;@05105
	mov	word ptr es:[COMM_PM_STACK_SEG+2], ax	;@0510A
	mov	bx, seg DRV_GDT_START	;@0510E
	mov	word ptr es:[COMM_GDT_SEG], bx	;@05111
	mov	word ptr es:[COMM_GDT_SEG+2], ax	;@05116
	push	cx	;@0511A
	mov	cl, 4	;@0511B
	call	SHL_32_C	;@0511D
	pop	cx	;@05120
	mov	word ptr es:[COMM_GDT_LINEAR], bx	;@05121
	mov	word ptr es:[COMM_GDT_LINEAR+2], ax	;@05126
	xor	ax, ax	;@0512A
	mov	bx, word ptr ds:[KERNEL_IMAGE_SEG]	;@0512C
	push	cx	;@05130
	mov	cl, 4	;@05131
	call	SHL_32_C	;@05133
	pop	cx	;@05136
	push	ax	;@05137
	push	bx	;@05138
	mov	bx, word ptr cs:DESCRIPTOR_TEMPLATE	;@05139
	mov	ax, word ptr cs:DESCRIPTOR_TEMPLATE+2	;@0513E
	cmp	ax, 0	;@05142
	jne	@@1	;@05145
	cmp	bx, 0	;@05147
	jne	@@1	;@0514A
	add	sp, 4	;@0514C
	jmp	short @@2	;@0514F
@@1:	pop	dx	;@05151
	pop	cx	;@05152
	sub	bx, dx	;@05153
	sbb	ax, cx	;@05155
	push	cx	;@05157
	mov	cl, 4	;@05158
	call	SHR_32_C	;@0515A
	pop	cx	;@0515D
@@2:	push	ax	;@0515E
	push	bx	;@0515F
	add	bx, word ptr cs:DESCRIPTOR_TEMPLATE+4	;@05160
	adc	ax, 0	;@05165
	mov	word ptr es:[COMM_IDT_BASE], bx	;@05168
	mov	word ptr es:[COMM_IDT_BASE+2], ax	;@0516D
	pop	bx	;@05171
	pop	ax	;@05172
	push	ax	;@05173
	push	bx	;@05174
	add	bx, word ptr cs:DESCRIPTOR_TEMPLATE+6	;@05175
	adc	ax, 0	;@0517A
	mov	word ptr es:[COMM_KDATA_BASE], bx	;@0517D
	mov	word ptr es:[COMM_KDATA_BASE+2], ax	;@05182
	pop	bx	;@05186
	pop	ax	;@05187
	push	ax	;@05188
	push	bx	;@05189
	add	bx, word ptr cs:DESCRIPTOR_TEMPLATE+8	;@0518A
	adc	ax, 0	;@0518F
	mov	word ptr es:[COMM_KSTUB_BASE], bx	;@05192
	mov	word ptr es:[COMM_KSTUB_BASE+2], ax	;@05197
	pop	bx	;@0519B
	pop	ax	;@0519C
	push	ax	;@0519D
	push	bx	;@0519E
	add	bx, word ptr cs:DESCRIPTOR_TEMPLATE+12	;@0519F
	adc	ax, 0	;@051A4
	mov	word ptr es:[COMM_KCODE_BASE], bx	;@051A7
	mov	word ptr es:[COMM_KCODE_BASE+2], ax	;@051AC
	pop	bx	;@051B0
	pop	ax	;@051B1
	push	ax	;@051B2
	push	bx	;@051B3
	add	bx, word ptr cs:DESCRIPTOR_TEMPLATE+14	;@051B4
	adc	ax, 0	;@051B9
	mov	word ptr es:[COMM_KCODE_END], bx	;@051BC
	mov	word ptr es:[COMM_KCODE_END+2], ax	;@051C1
	pop	bx	;@051C5
	pop	ax	;@051C6
	add	bx, word ptr cs:DESCRIPTOR_TEMPLATE+10	;@051C7
	adc	ax, 0	;@051CC
	mov	word ptr es:[COMM_KSTUB_END], bx	;@051CF
	mov	word ptr es:[COMM_KSTUB_END+2], ax	;@051D4
	mov	ax, word ptr cs:DESCRIPTOR_TEMPLATE+16	;@051D8
	mov	word ptr es:[COMM_KERNEL_ENTRY], ax	;@051DC
	pop	ds	;@051E0
	pop	di	;@051E1
	pop	si	;@051E2
	pop	bx	;@051E3
	pop	ax	;@051E4
	ret	;@051E5

; PROTECTED_START: ENTER_PROTECTED's switch (not under VCPI), still in real mode: registers cleared,
; 30h to port 20h when MR_FLAGS has 60h (meaning not known), the GDT and IDT loaded, the MSW saved
; in COMM_REAL_MSW, PE set, then PROTECTED_JUMP into the kernel's start.
PROTECTED_START:	xor	ax, ax	;@051E6
	xor	bx, bx	;@051E8
	xor	cx, cx	;@051EA
	xor	dx, dx	;@051EC
	xor	si, si	;@051EE
	xor	di, di	;@051F0
	xor	bp, bp	;@051F2
	mov	ax, seg SHL_32_C	;@051F4
	mov	ds, ax	;@051F7
	test	word ptr ds:[MACHINE_DATA+37], 60h	;@051F9
	je	@@1	;@051FF
	mov	al, 30h	;@05201
	out	20h, al	;@05203
@@1:	mov	ds, word ptr es:[COMM_GDT_SEG]	;@05205
	mov	bx, 8	;@0520A
	lgdt	fword ptr [bx]	;@0520D
	mov	bx, 60h	;@05210
	lidt	fword ptr [bx]	;@05213
	smsw	ax	;@05216
	mov	word ptr es:[COMM_REAL_MSW], ax	;@05219
	or	ax, 1	;@0521D
	lmsw	ax	;@05220

; PROTECTED_JUMP: a far jump patched with the kernel's entry.
PROTECTED_JUMP:	jmp	far ptr PROTECTED_CODE_SELECTOR	;@05223

; DESCRIPTORS_INIT: SET_COMM_ADDRESSES, then the bases and limits written of the driver's
; descriptors (8, 10h, 20h, 28h, 38h, 48h, 58h, 60h, 68h, 80h, 88h, 90h, A0h, D0h, D8h, 100h to
; 120h; granularity cleared), and the GDTR and IDTR images at MACHINE_DATA and MACHINE_DATA+6 that
; the VCPI switches use.
DESCRIPTORS_INIT:	call	SET_COMM_ADDRESSES	;@05228
	call	@@2	;@0522B
	ret	;@0522E
@@1:	push	cx	;@0522F
	mov	cl, 4	;@05230
	call	SHL_32_C	;@05232
	pop	cx	;@05235
	mov	word ptr [si+D_BASE_LO], bx	;@05236
	mov	byte ptr [si+D_BASE_MID], al	;@05239
	mov	byte ptr [si+D_BASE_HI], ah	;@0523C
	mov	ax, cx	;@0523F
	mov	bx, dx	;@05241
	push	cx	;@05243
	push	ax	;@05244
	push	bx	;@05245
	sub	bx, 1	;@05246
	sbb	ax, 0	;@05249
	mov	word ptr [si+D_LIMIT], bx	;@0524C
	mov	cl, byte ptr [si+D_LIMIT_HI]	;@0524E
	and	cl, 0F0h	;@05251
	and	al, 0Fh	;@05254
	or	cl, al	;@05256
	mov	byte ptr [si+D_LIMIT_HI], cl	;@05258
	pop	bx	;@0525B
	pop	ax	;@0525C
	pop	cx	;@0525D
	push	cx	;@0525E
	mov	cl, 0	;@0525F
	shl	cl, 7	;@05261
	and	byte ptr [si+D_LIMIT_HI], 7Fh	;@05264
	or	byte ptr [si+D_LIMIT_HI], cl	;@05268
	pop	cx	;@0526B
	ret	;@0526C
@@2:	push	ds	;@0526D
	push	si	;@0526E
	push	ax	;@0526F
	push	bx	;@05270
	push	cx	;@05271
	push	dx	;@05272
	push	di	;@05273
	mov	bx, word ptr es:[COMM_GDT_SEG]	;@05274
	mov	ax, word ptr es:[COMM_GDT_SEG+2]	;@05279
	mov	ds, bx	;@0527D
	mov	si, 8	;@0527F
	mov	bx, word ptr es:[COMM_GDT_SEG]	;@05282
	mov	ax, word ptr es:[COMM_GDT_SEG+2]	;@05287
	mov	dx, 400h	;@0528B
	xor	cx, cx	;@0528E
	call	@@1	;@05290
	mov	si, 60h	;@05293
	mov	bx, word ptr es:[COMM_IDT_BASE]	;@05296
	mov	ax, word ptr es:[COMM_IDT_BASE+2]	;@0529B
	mov	dx, 800h	;@0529F
	xor	cx, cx	;@052A2
	call	@@1	;@052A4
	mov	si, 0D0h	;@052A7
	mov	bx, word ptr es:[COMM_GDT_SEG]	;@052AA
	mov	ax, word ptr es:[COMM_GDT_SEG+2]	;@052AF
	mov	dx, 400h	;@052B3
	xor	cx, cx	;@052B6
	call	@@1	;@052B8
	mov	si, 0D8h	;@052BB
	mov	bx, word ptr es:[COMM_IDT_BASE]	;@052BE
	mov	ax, word ptr es:[COMM_IDT_BASE+2]	;@052C3
	mov	dx, 800h	;@052C7
	xor	cx, cx	;@052CA
	call	@@1	;@052CC
	mov	si, 20h	;@052CF
	mov	bx, word ptr es:[COMM_KCODE_BASE]	;@052D2
	mov	ax, word ptr es:[COMM_KCODE_BASE+2]	;@052D7
	mov	dx, 0	;@052DB
	mov	cx, 1	;@052DE
	call	@@1	;@052E1
	mov	bx, word ptr es:[COMM_KCODE_END]	;@052E4
	mov	ax, word ptr es:[COMM_KCODE_END+2]	;@052E9
	sub	bx, word ptr es:[COMM_KCODE_BASE]	;@052ED
	sbb	ax, word ptr es:[COMM_KCODE_BASE+2]	;@052F2
	push	cx	;@052F7
	mov	cl, 4	;@052F8
	call	SHL_32_C	;@052FA
	pop	cx	;@052FD
	mov	di, bx	;@052FE
	mov	si, 48h	;@05300
	mov	bx, word ptr es:[COMM_KCODE_BASE]	;@05303
	mov	ax, word ptr es:[COMM_KCODE_BASE+2]	;@05308
	mov	dx, di	;@0530C
	xor	cx, cx	;@0530E
	call	@@1	;@05310
	mov	si, 88h	;@05313
	mov	bx, word ptr es:[COMM_KCODE_BASE]	;@05316
	mov	ax, word ptr es:[COMM_KCODE_BASE+2]	;@0531B
	mov	dx, di	;@0531F
	xor	cx, cx	;@05321
	call	@@1	;@05323
	mov	si, 0A0h	;@05326
	mov	bx, word ptr es:[COMM_KCODE_BASE]	;@05329
	mov	ax, word ptr es:[COMM_KCODE_BASE+2]	;@0532E
	mov	dx, di	;@05332
	xor	cx, cx	;@05334
	call	@@1	;@05336
	mov	si, 80h	;@05339
	mov	bx, word ptr es:[COMM_KCODE_BASE]	;@0533C
	mov	ax, word ptr es:[COMM_KCODE_BASE+2]	;@05341
	mov	dx, 0	;@05345
	mov	cx, 1	;@05348
	call	@@1	;@0534B
	mov	si, 90h	;@0534E
	mov	bx, word ptr es:[COMM_KSTACK_SEG]	;@05351
	mov	ax, word ptr es:[COMM_KSTACK_SEG+2]	;@05356
	mov	dx, 0	;@0535A
	mov	cx, 1	;@0535D
	call	@@1	;@05360
	mov	si, 68h	;@05363
	mov	bx, word ptr es:[COMM_PM_STACK_SEG]	;@05366
	mov	ax, word ptr es:[COMM_PM_STACK_SEG+2]	;@0536B
	mov	dx, 0	;@0536F
	mov	cx, 1	;@05372
	call	@@1	;@05375
	mov	bx, word ptr es:[COMM_KSTUB_BASE]	;@05378
	mov	ax, word ptr es:[COMM_KSTUB_BASE+2]	;@0537D
	sub	bx, word ptr es:[COMM_KDATA_BASE]	;@05381
	sbb	ax, word ptr es:[COMM_KDATA_BASE+2]	;@05386
	push	cx	;@0538B
	mov	cl, 4	;@0538C
	call	SHL_32_C	;@0538E
	pop	cx	;@05391
	mov	di, bx	;@05392
	mov	si, 38h	;@05394
	mov	bx, word ptr es:[COMM_KDATA_BASE]	;@05397
	mov	ax, word ptr es:[COMM_KDATA_BASE+2]	;@0539C
	mov	dx, di	;@053A0
	xor	cx, cx	;@053A2
	call	@@1	;@053A4
	mov	si, 28h	;@053A7
	mov	bx, word ptr es:[COMM_SELF_SEG]	;@053AA
	mov	ax, word ptr es:[COMM_SELF_SEG+2]	;@053AF
	mov	dx, COMM_SEG_SIZE	;@053B3
	xor	cx, cx	;@053B6
	call	@@1	;@053B8
	mov	si, 10h	;@053BB
	mov	bx, word ptr es:[COMM_SELF_SEG]	;@053BE
	mov	ax, word ptr es:[COMM_SELF_SEG+2]	;@053C3
	mov	dx, 0	;@053C7
	mov	cx, 1	;@053CA
	call	@@1	;@053CD
	mov	bx, word ptr es:[COMM_KSTUB_END]	;@053D0
	mov	ax, word ptr es:[COMM_KSTUB_END+2]	;@053D5
	sub	bx, word ptr es:[COMM_KSTUB_BASE]	;@053D9
	sbb	ax, word ptr es:[COMM_KSTUB_BASE+2]	;@053DE
	push	cx	;@053E3
	mov	cl, 4	;@053E4
	call	SHL_32_C	;@053E6
	pop	cx	;@053E9
	mov	di, bx	;@053EA
	mov	si, 100h	;@053EC
	mov	bx, word ptr es:[COMM_KSTUB_BASE]	;@053EF
	mov	ax, word ptr es:[COMM_KSTUB_BASE+2]	;@053F4
	mov	dx, di	;@053F8
	xor	cx, cx	;@053FA
	call	@@1	;@053FC
	mov	si, 108h	;@053FF
	mov	bx, word ptr es:[COMM_KSTUB_BASE]	;@05402
	mov	ax, word ptr es:[COMM_KSTUB_BASE+2]	;@05407
	mov	dx, di	;@0540B
	xor	cx, cx	;@0540D
	call	@@1	;@0540F
	mov	si, 110h	;@05412
	mov	bx, word ptr es:[COMM_KSTUB_BASE]	;@05415
	mov	ax, word ptr es:[COMM_KSTUB_BASE+2]	;@0541A
	mov	dx, di	;@0541E
	xor	cx, cx	;@05420
	call	@@1	;@05422
	mov	si, 58h	;@05425
	mov	bx, word ptr es:[COMM_KSTUB_BASE]	;@05428
	mov	ax, word ptr es:[COMM_KSTUB_BASE+2]	;@0542D
	mov	dx, di	;@05431
	xor	cx, cx	;@05433
	call	@@1	;@05435
	mov	si, 118h	;@05438
	mov	bx, word ptr es:[COMM_DRIVER_CODE_SEG]	;@0543B
	mov	ax, word ptr es:[COMM_DRIVER_CODE_SEG+2]	;@05440
	mov	dx, 0	;@05444
	mov	cx, 1	;@05447
	call	@@1	;@0544A
	mov	si, 120h	;@0544D
	mov	bx, word ptr es:[COMM_DRIVER_CODE_SEG]	;@05450
	mov	ax, word ptr es:[COMM_DRIVER_CODE_SEG+2]	;@05455
	mov	dx, 0	;@05459
	mov	cx, 1	;@0545C
	call	@@1	;@0545F
	mov	word ptr cs:MACHINE_DATA, 3FFh	;@05462
	mov	bx, word ptr es:[COMM_GDT_SEG]	;@05469
	mov	ax, word ptr es:[COMM_GDT_SEG+2]	;@0546E
	push	cx	;@05472
	mov	cl, 4	;@05473
	call	SHL_32_C	;@05475
	pop	cx	;@05478
	mov	word ptr cs:MACHINE_DATA+2, bx	;@05479
	mov	word ptr cs:MACHINE_DATA+4, ax	;@0547E
	mov	word ptr cs:MACHINE_DATA+6, 7FFh	;@05482
	mov	bx, word ptr es:[COMM_IDT_BASE]	;@05489
	mov	ax, word ptr es:[COMM_IDT_BASE+2]	;@0548E
	push	cx	;@05492
	mov	cl, 4	;@05493
	call	SHL_32_C	;@05495
	pop	cx	;@05498
	mov	word ptr cs:MACHINE_DATA+8, bx	;@05499
	mov	word ptr cs:MACHINE_DATA+10, ax	;@0549E
	pop	di	;@054A2
	pop	dx	;@054A3
	pop	cx	;@054A4
	pop	bx	;@054A5
	pop	ax	;@054A6
	pop	si	;@054A7
	pop	ds	;@054A8
	ret	;@054A9

; MACHINE_DATA: +0 the GDTR image and +6 the IDTR image (the VCPI switches), +12 the real-mode IDTR
; (LOAD_REAL_IDT), +22 an empty IDTR (the resets), +32 the machine record, +48 the communication
; area's segment, +50 MD_RESET_SP, +52 the INT FFh segment, +54 the saved BIOS reset code, +60 the
; IRQ masks.
MACHINE_DATA	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0FFh, 0FFh, 0, 0, 0, 0, 0	;@054AA
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0
MD_RESET_SP	equ	MACHINE_DATA+50	; Stack pointer kept across the processor reset.
MD_SAVED_INT_FF_SEG	equ	MACHINE_DATA+52	; The INT FFh vector's segment saved across the reset.
MD_RESET_CODE_0	equ	MACHINE_DATA+54	; First word of the BIOS reset code saved before patching.
MD_RESET_CODE_2	equ	MACHINE_DATA+56	; Second word of the saved BIOS reset code.
MD_RESET_CODE_4	equ	MACHINE_DATA+58	; Third word of the saved BIOS reset code.
FJ_OFFSET	equ	1	; RECORD: a far jump instruction (EAh, then the target's offset and segment): the offset
FJ_SEGMENT	equ	3	; RECORD: its segment
MD_SAVED_IRQ_MASKS	equ	MACHINE_DATA+60	; Both interrupt controller masks saved by SAVE_IRQ_MASKS.

; MACHINE_INIT: the machine record (16 bytes from DS:SI+2) copied to MACHINE_DATA+32 and the
; communication area's segment BX kept at MACHINE_DATA+48, COMM_DRIVER_PM_ENTRY set to
; DRIVER_PM_RETURN (47Dh), PROTECTED_JUMP patched with the kernel's entry (PARAM_KERNEL_IP), then
; DESCRIPTORS_INIT. After its retf, DRIVER_PM_RETURN is the return path the kernel jumps to (118h:47Dh): TR, LDTR and MSW saved, the
; real-mode MP and EM bits put back, protected mode left by the record's method (MR_BYTE_2, @@2),
; the IRQ masks put back if MR_BYTE_3 asks, and an iret on the driver's saved stack.
MACHINE_INIT:	push	ax	;@054E8
	push	bx	;@054E9
	push	cx	;@054EA
	push	si	;@054EB
	push	di	;@054EC
	mov	cx, 10h	;@054ED
	add	si, 2	;@054F0
	push	es	;@054F3
	push	cs	;@054F4
	pop	es	;@054F5
	mov	di, offset MACHINE_DATA+32	;@054F6
	cld	;@054F9
	rep movsb	;@054FA
	pop	es	;@054FC
	mov	word ptr cs:MACHINE_DATA+48, bx	;@054FD
	mov	ax, offset DRIVER_PM_RETURN	;@05502
	mov	word ptr es:[COMM_DRIVER_PM_ENTRY], ax	;@05505
	mov	ax, word ptr ds:[PARAM_KERNEL_IP]	;@05509
	mov	word ptr cs:PROTECTED_JUMP+1, ax	;@0550C
	mov	word ptr es:[COMM_KERNEL_ENTRY], ax	;@05510
	call	DESCRIPTORS_INIT	;@05514
	pop	di	;@05517
	pop	si	;@05518
	pop	cx	;@05519
	pop	bx	;@0551A
	pop	ax	;@0551B
	retf	;@0551C
DRIVER_PM_RETURN	equ	$	; 118h:DRIVER_PM_RETURN, the kernel's way back to the driver (COMM_DRIVER_PM_ENTRY)
	mov	ax, 10h	;@0551D
	mov	ds, ax	;@05520
	mov	es, ax	;@05522
	mov	ax, 68h	;@05524
	mov	ss, ax	;@05527
	mov	sp, 64h	;@05529
	str	word ptr es:[COMM_SAVED_TR]	;@0552C
	sldt	word ptr es:[COMM_SAVED_LDTR]	;@05532
	smsw	bx	;@05538
	mov	word ptr es:[COMM_PM_MSW], bx	;@0553B
	mov	ax, word ptr es:[COMM_REAL_MSW]	;@05540
	and	ax, 6	;@05544
	and	bx, -7	;@05547
	or	bx, ax	;@0554A
	lmsw	bx	;@0554C
	call	@@2	;@0554F
	mov	ax, word ptr cs:MACHINE_DATA+48	;@05552
	mov	ds, ax	;@05556
	mov	es, ax	;@05558
	test	word ptr cs:MACHINE_DATA+35, 6	;@0555A
	je	@@1	;@05561
	call	RESTORE_IRQ_MASKS	;@05563
@@1:	mov	ss, word ptr es:[COMM_DRIVER_SS]	;@05566
	mov	sp, word ptr es:[COMM_DRIVER_SP]	;@0556B
	iret	;@05570
@@2:	test	word ptr cs:MACHINE_DATA+35, 2	;@05571
	je	@@3	;@05578
	call	SAVE_IRQ_MASKS	;@0557A
@@3:	test	word ptr cs:MACHINE_DATA+35, 4	;@0557D
	je	@@4	;@05584
	call	MASK_ALL_IRQS	;@05586
@@4:	mov	al, byte ptr cs:MACHINE_DATA+34	;@05589
	cmp	al, 4	;@0558D
	jne	@@5	;@0558F
	jmp	@@11	;@05591
	jmp	@@11	;@05594
@@5:	cmp	al, 1	;@05597
	jne	@@6	;@05599
	jmp	RESET_SHUTDOWN_09	;@0559B
	jmp	@@11	;@0559E
@@6:	cmp	al, 2	;@055A1
	jne	@@7	;@055A3
	jmp	RESET_SHUTDOWN_0A	;@055A5
	jmp	@@11	;@055A8
@@7:	cmp	al, 3	;@055AB
	jne	@@8	;@055AD
	jmp	RESET_SHUTDOWN_09_ALT	;@055AF
	jmp	@@11	;@055B2
@@8:	cmp	al, 5	;@055B5
	jne	@@9	;@055B7
	jmp	RESET_PATCHED_BIOS	;@055B9
	jmp	@@11	;@055BC
@@9:	cmp	al, 7	;@055BF
	jne	@@10	;@055C1
	jmp	RESET_PC98	;@055C3
	jmp	@@11	; (not reached)	;@055C6
@@10:	jmp	RESET_SHUTDOWN_09	;@055C9
@@11:	mov	ax, 10h	;@055CC
	mov	ds, ax	;@055CF
	mov	es, ax	;@055D1
	.386p
	mov	fs, ax	;@055D3
	.286p
	.386p
	mov	gs, ax	;@055D5
	.286p
	mov	bx, 23Dh	;@055D7
	sidt	fword ptr [bx]	;@055DA
	sgdt	fword ptr ds:[SAVED_GDTR]	;@055DD
	cmp	word ptr ds:[VCPI_ENTRY_SELECTOR], 0	;@055E2
	je	@@12	;@055E7
	jmp	VCPI_LEAVE_PROTECTED	;@055E9
@@12:	test	word ptr cs:MACHINE_DATA+37, 60h	;@055EC
	je	@@15	;@055F3
	mov	dx, 31B0h	;@055F5
	mov	al, 1	;@055F8
	out	dx, al	;@055FA
	jmp	short @@13	;@055FB
@@13:	jmp	short @@14	;@055FD
@@14:	jmp	short @@15	;@055FF
@@15:	db	66h, 0Fh, 20h, 0C0h	; .386p  mov eax, cr0  .286p	;@05601
	and	al, 0F6h	;@05605
	db	66h, 0Fh, 22h, 0C0h	; .386p  mov cr0, eax  .286p	;@05607
	nosmart
	jmp	far ptr LOAD_REAL_IDT	;@0560B
	smart

; LOAD_REAL_IDT, VCPI_LEAVE_PROTECTED, RESET_PC98, RESET_SHUTDOWN_0A, RESET_SHUTDOWN_09,
; RESET_SHUTDOWN_09_ALT, RESET_PATCHED_BIOS: the ways back from protected mode that MACHINE_INIT's
; return path chooses by MR_BYTE_2 (4: clearing PE on a 386, or VCPI; 7: PC-98; 2, 1 or default,
; 3: resets with CMOS shutdown codes 0Ah and 09h; 5: the patched BIOS reset).
; LOAD_REAL_IDT: the first code in real mode after the 386 way back: the real-mode interrupt
; vectors loaded as the IDT (MACHINE_DATA+12: base 0, limit FFFFh), SS reloaded as a real-mode
; segment, 0 to port 20h when MR_FLAGS has 60h. (It was named LOAD_GDT.)
LOAD_REAL_IDT:	nop	;@05610
	db	66h, 2Eh, 0Fh, 1, 1Eh	; .386p  lidt fword ptr cs:MACHINE_DATA+12  .286p	;@05611
	dw	offset MACHINE_DATA+12
	mov	ax, seg PM_STACK_SEG_START	;@05618
	mov	ss, ax	;@0561B
	nop	;@0561D
	test	word ptr cs:MACHINE_DATA+37, 60h	;@0561E
	je	@@1	;@05625
	xor	al, al	;@05627
	out	20h, al	;@05629
@@1:	ret	;@0562B

; VCPI_LEAVE_PROTECTED: the way back to real (V86) mode under VCPI: GDT entry 30h made a flat 4 GB
; segment for DS, then INT 67h DE0Ch through the server's protected-mode entry (COMM_VCPI_ENTRY)
; with a V86 frame that resumes after the call, where entry 30h is put back. No reset. (It was
; named SHUTDOWN_RESET.)
VCPI_LEAVE_PROTECTED:	mov	ax, 8	;@0562C
	mov	ds, ax	;@0562F
	.386p
	push	dword ptr ds:[GDT_SEL30_LIMIT]	;@05631
	.286p
	.386p
	push	dword ptr ds:[GDT_SEL30_BASE_ACCESS]	;@05636
	.286p
	mov	word ptr ds:[GDT_SEL30_LIMIT], 0FFFFh	;@0563B
	mov	word ptr ds:[GDT_SEL30_BASE_LO], 0	;@05641
	mov	word ptr ds:[GDT_SEL30_BASE_ACCESS], 9200h	;@05647
	mov	word ptr ds:[GDT_SEL30_LIMIT_HI], 8Fh	;@0564D
	mov	ax, 30h	;@05653
	mov	ds, ax	;@05656
	mov	ax, sp	;@05658
	.386p
	xor	esp, esp	;@0565A
	.286p
	mov	sp, ax	;@0565D
	push	0	;@0565F
	push	0	;@05661
	push	0	;@05663
	push	seg DRV_GDT_START	;@05665
	push	0	;@05668
	push	seg COMM_SEG_START	;@0566A
	push	0	;@0566D
	push	seg PM_STACK_SEG_START	;@0566F
	push	0	;@05672
	push	ax	;@05674
	push	2	;@05675
	push	3002h	;@05677
	push	0	;@0567A
	push	seg SHL_32_C	;@0567C
	push	0	;@0567F
	push	offset VCPI_SWITCH_RESUME	;@05681
	clts	;@05684
	mov	ax, 0DE0Ch	;@05686
	db	66h, 26h, 0FFh, 1Eh, 49h, 0	; .386p  call fword ptr es:[49h]  .286p (a far call through the offset dword at 49h and the selector at 4Dh)	;@05689
	.386p
VCPI_SWITCH_RESUME	equ	$
	pop	dword ptr ds:[GDT_SEL30_BASE_ACCESS]	;@0568F
	.286p
	.386p
	pop	dword ptr ds:[GDT_SEL30_LIMIT]	;@05694
	.286p
	mov	ax, seg COMM_SEG_START	;@05699
	mov	ds, ax	;@0569C
	ret	;@0569E
RESET_PC98_RESUME_OFS	equ	2Bh	; where RESET_PC98_RESUME lies in RESET_PC98 (checked there)
; RESET_PC98: the way back from protected mode by a PC-98 CPU reset (MR_BYTE_2 7): bit 7 of port
; 35h cleared, SS:SP left at 0000:0404 under a far return to 62Ah for the BIOS to resume through,
; port 50h written, the reset through port F0h; after it, port 52h written and a return. (It was
; named SHUTDOWN_RETURN.)
RESET_PC98:	in	al, 35h	;@0569F
	jmp	short @@1	;@056A1
@@1:	jmp	short @@2	;@056A3
@@2:	jmp	short @@3	;@056A5
@@3:	and	al, 7Fh	;@056A7
	out	35h, al	;@056A9
	push	seg SHL_32_C	;@056AB
	push	offset RESET_PC98+RESET_PC98_RESUME_OFS	; = RESET_PC98_RESUME (a forward label here would change TLINK's relocation order)	;@056AE
	mov	ax, 98h	;@056B1
	mov	ds, ax	;@056B4
	mov	ax, seg PM_STACK_SEG_START	;@056B6
	mov	word ptr ds:[PC98_RESET_SS], ax	;@056B9
	mov	word ptr ds:[PC98_RESET_SP], sp	;@056BC
	cli	;@056C0
	out	50h, al	;@056C1
	mov	al, 0	;@056C3
	out	0F0h, al	;@056C5
@@4:	hlt	;@056C7
	jmp	@@4	;@056C8
RESET_PC98_RESUME	equ	$
	.errnz	RESET_PC98_RESUME - (RESET_PC98+RESET_PC98_RESUME_OFS)	; fails when the code before it changes size: correct RESET_PC98_RESUME_OFS
	sti	;@056CA
	out	52h, al	;@056CB
	nop	;@056CD
	ret	;@056CE
RESET_0A_RESUME_OFS	equ	43h	; where RESET_0A_RESUME lies in RESET_SHUTDOWN_0A (checked there)
; RESET_SHUTDOWN_0A: the way back by a processor reset with CMOS shutdown code 0Ah (MR_BYTE_2 2):
; the stack kept in MD_RESET_SP, the resume address 40:67 set to RESET_0A_RESUME, the reset forced by an empty
; IDT and int 3; after it, the stack and the INT FFh vector's segment put back. (It was named
; SHUTDOWN_RESET_2.)
RESET_SHUTDOWN_0A:	pusha	;@056CF
	mov	ax, 120h	;@056D0
	mov	ds, ax	;@056D3
	mov	es, ax	;@056D5
	mov	word ptr ds:[MD_RESET_SP], sp	;@056D7
	mov	ax, 98h	;@056DB
	mov	ds, ax	;@056DE
	mov	ax, word ptr ds:[IVT_INT_FF_SEGMENT]	;@056E0
	mov	word ptr es:[MD_SAVED_INT_FF_SEG], ax	;@056E3
	mov	ax, seg SHL_32_C	;@056E7
	mov	word ptr ds:[BIOS_RESET_VECTOR_SEG], ax	;@056EA
	mov	word ptr ds:[BIOS_RESET_VECTOR_OFF], offset RESET_SHUTDOWN_0A+RESET_0A_RESUME_OFS	; = RESET_0A_RESUME (a forward label here would change TLINK's relocation order)	;@056ED
	mov	al, 8Fh	;@056F3
	out	70h, al	;@056F5
	jmp	short @@1	;@056F7
@@1:	jmp	short @@2	;@056F9
@@2:	jmp	short @@3	;@056FB
@@3:	mov	al, 0Ah	;@056FD
	out	71h, al	;@056FF
	jmp	short @@4	;@05701
@@4:	jmp	short @@5	;@05703
@@5:	jmp	short @@6	;@05705
@@6:	mov	bx, offset MACHINE_DATA+22	;@05707
	lidt	fword ptr cs:[bx]	;@0570A
	int	3	;@0570E
@@7:	hlt	;@0570F
	jmp	@@7	;@05710
RESET_0A_RESUME	equ	$	; the BIOS resumes here after the reset (40:67)
	.errnz	RESET_0A_RESUME - (RESET_SHUTDOWN_0A+RESET_0A_RESUME_OFS)	; fails when the code before it changes size: correct RESET_0A_RESUME_OFS
	cli	;@05712
	cld	;@05713
	mov	ax, seg PM_STACK_SEG_START	;@05714
	mov	ss, ax	;@05717
	mov	sp, word ptr cs:MACHINE_DATA+50	;@05719
	xor	ax, ax	;@0571E
	mov	ds, ax	;@05720
	mov	ax, word ptr cs:MACHINE_DATA+52	;@05722
	mov	word ptr ds:[IVT_INT_FF_SEGMENT], ax	;@05726
	popa	;@05729
	ret	;@0572A
RESET_09_RESUME_OFS	equ	3Ah	; where RESET_09_RESUME lies in RESET_SHUTDOWN_09 (checked there)
; RESET_SHUTDOWN_09: the way back by a reset with CMOS shutdown code 09h (MR_BYTE_2 1, and the
; default): a frame for the BIOS's return (two zero words, the registers, an iret to 6C5h) with
; 40:67 set to SS:SP, the reset forced by an empty IDT and int 3. (It was named SHUTDOWN_RESET_3.)
RESET_SHUTDOWN_09:	pushf	;@0572B
	push	seg SHL_32_C	;@0572C
	push	offset RESET_SHUTDOWN_09+RESET_09_RESUME_OFS	; = RESET_09_RESUME (a forward label here would change TLINK's relocation order)	;@0572F
	pusha	;@05732
	push	0	;@05733
	push	0	;@05735
	mov	ax, 98h	;@05737
	mov	ds, ax	;@0573A
	mov	ax, seg PM_STACK_SEG_START	;@0573C
	mov	word ptr ds:[BIOS_RESET_VECTOR_SEG], ax	;@0573F
	mov	word ptr ds:[BIOS_RESET_VECTOR_OFF], sp	;@05742
	mov	al, 8Fh	;@05746
	out	70h, al	;@05748
	jmp	short @@1	;@0574A
@@1:	jmp	short @@2	;@0574C
@@2:	jmp	short @@3	;@0574E
@@3:	mov	al, 9	;@05750
	out	71h, al	;@05752
	jmp	short @@4	;@05754
@@4:	jmp	short @@5	;@05756
@@5:	jmp	short @@6	;@05758
@@6:	mov	bx, offset MACHINE_DATA+22	;@0575A
	lidt	fword ptr cs:[bx]	;@0575D
	int	3	;@05761
@@7:	hlt	;@05762
	jmp	@@7	;@05763
RESET_09_RESUME	equ	$
	.errnz	RESET_09_RESUME - (RESET_SHUTDOWN_09+RESET_09_RESUME_OFS)	; fails when the code before it changes size: correct RESET_09_RESUME_OFS
	cli	;@05765
	cld	;@05766
	ret	;@05767
RESET_09_ALT_RESUME_OFS	equ	3Bh	; where RESET_09_ALT_RESUME lies in RESET_SHUTDOWN_09_ALT (checked there)
; RESET_SHUTDOWN_09_ALT: as RESET_SHUTDOWN_09 (MR_BYTE_2 3) with another frame layout (an iret to
; 703h, AX and a zero word, the registers, a zero word). (It was named SHUTDOWN_RESET_4.)
RESET_SHUTDOWN_09_ALT:	pushf	;@05768
	push	seg SHL_32_C	;@05769
	push	offset RESET_SHUTDOWN_09_ALT+RESET_09_ALT_RESUME_OFS	; = RESET_09_ALT_RESUME (a forward label here would change TLINK's relocation order)	;@0576C
	push	ax	;@0576F
	push	0	;@05770
	pusha	;@05772
	push	0	;@05773
	mov	ax, 98h	;@05775
	mov	ds, ax	;@05778
	mov	ax, seg PM_STACK_SEG_START	;@0577A
	mov	word ptr ds:[BIOS_RESET_VECTOR_SEG], ax	;@0577D
	mov	word ptr ds:[BIOS_RESET_VECTOR_OFF], sp	;@05780
	mov	al, 8Fh	;@05784
	out	70h, al	;@05786
	jmp	short @@1	;@05788
@@1:	jmp	short @@2	;@0578A
@@2:	jmp	short @@3	;@0578C
@@3:	mov	al, 9	;@0578E
	out	71h, al	;@05790
	jmp	short @@4	;@05792
@@4:	jmp	short @@5	;@05794
@@5:	jmp	short @@6	;@05796
@@6:	mov	bx, offset MACHINE_DATA+22	;@05798
	lidt	fword ptr cs:[bx]	;@0579B
	int	3	;@0579F
@@7:	hlt	;@057A0
	jmp	@@7	;@057A1
RESET_09_ALT_RESUME	equ	$
	.errnz	RESET_09_ALT_RESUME - (RESET_SHUTDOWN_09_ALT+RESET_09_ALT_RESUME_OFS)	; fails when the code before it changes size: correct RESET_09_ALT_RESUME_OFS
	cli	;@057A3
	cld	;@057A4
	ret	;@057A5
RESET_PATCHED_RESUME_OFS	equ	68h	; where RESET_PATCHED_RESUME lies in RESET_PATCHED_BIOS (checked there)
; RESET_PATCHED_BIOS: the way back by a processor reset that the BIOS's own reset code returns from
; (MR_BYTE_2 5): the code at the reset jump's target patched, through its RAM copy at 70000h
; (selector C8h), with a far jump to 76Eh, two reads of the ROM (a cache flush, inferred), the
; reset by an empty IDT and int 3; after it the code put back and CMOS register 0Fh selected with
; NMI on. No shutdown code is written (port 71h is never written). (It was named CMOS_SHUTDOWN.)
RESET_PATCHED_BIOS:	cli	;@057A6
	mov	al, 8Fh	;@057A7
	out	70h, al	;@057A9
	jmp	short @@1	;@057AB
@@1:	jmp	short @@2	;@057AD
@@2:	jmp	short @@3	;@057AF
@@3:	mov	ax, 0C0h	;@057B1
	mov	ds, ax	;@057B4
	mov	ax, 0C8h	;@057B6
	mov	es, ax	;@057B9
	mov	di, word ptr ds:[BIOS_RESET_JMP_OFFSET]	;@057BB
	mov	ax, 120h	;@057BF
	mov	ds, ax	;@057C2
	mov	ax, word ptr es:[di]	;@057C4
	mov	word ptr ds:[MD_RESET_CODE_0], ax	;@057C7
	mov	ax, word ptr es:[di+MD_RESET_CODE_2-MD_RESET_CODE_0]	;@057CA
	mov	word ptr ds:[MD_RESET_CODE_2], ax	;@057CE
	mov	ax, word ptr es:[di+MD_RESET_CODE_4-MD_RESET_CODE_0]	;@057D1
	mov	word ptr ds:[MD_RESET_CODE_4], ax	;@057D5
	mov	ax, 0C0h	;@057D8
	mov	ds, ax	;@057DB
	mov	byte ptr es:[di], 0EAh	;@057DD
	mov	word ptr es:[di+FJ_OFFSET], offset RESET_PATCHED_BIOS+RESET_PATCHED_RESUME_OFS	; = RESET_PATCHED_RESUME (a forward label here would change TLINK's relocation order)	;@057E1
	mov	ax, seg SHL_32_C	;@057E7
	mov	word ptr es:[di+FJ_SEGMENT], ax	;@057EA
	mov	ax, word ptr ds:[CACHE_FLUSH_READ_1]	;@057EE
	mov	ax, word ptr ds:[CACHE_FLUSH_READ_2]	;@057F1
	mov	ax, word ptr ds:[CACHE_FLUSH_READ_1]	;@057F4
	mov	ax, word ptr ds:[CACHE_FLUSH_READ_2]	;@057F7
	mov	ax, 120h	;@057FA
	mov	ds, ax	;@057FD
	mov	word ptr ds:[MD_RESET_SP], sp	;@057FF
	mov	bx, offset MACHINE_DATA+22	;@05803
	lidt	fword ptr cs:[bx]	;@05806
	int	3	;@0580A
@@4:	hlt	;@0580B
	jmp	@@4	;@0580C
RESET_PATCHED_RESUME	equ	$	; the patched BIOS reset code jumps here
	.errnz	RESET_PATCHED_RESUME - (RESET_PATCHED_BIOS+RESET_PATCHED_RESUME_OFS)	; fails when the code before it changes size: correct RESET_PATCHED_RESUME_OFS
	cli	;@0580E
	mov	ax, seg PM_STACK_SEG_START	;@0580F
	mov	ss, ax	;@05812
	mov	sp, word ptr cs:MACHINE_DATA+50	;@05814
	mov	ax, 0F000h	;@05819
	mov	ds, ax	;@0581C
	mov	ax, 7000h	;@0581E
	mov	es, ax	;@05821
	mov	di, word ptr ds:[BIOS_RESET_JMP_OFFSET]	;@05823
	mov	ax, word ptr cs:MACHINE_DATA+58	;@05827
	mov	word ptr es:[di+MD_RESET_CODE_4-MD_RESET_CODE_0], ax	;@0582B
	mov	ax, word ptr cs:MACHINE_DATA+56	;@0582F
	mov	word ptr es:[di+MD_RESET_CODE_2-MD_RESET_CODE_0], ax	;@05833
	mov	ax, word ptr cs:MACHINE_DATA+54	;@05837
	mov	word ptr es:[di], ax	;@0583B
	mov	al, 0Fh	;@0583E
	out	70h, al	;@05840
	jmp	short @@5	;@05842
@@5:	jmp	short @@6	;@05844
@@6:	jmp	short @@7	;@05846
@@7:	ret	;@05848

; SAVE_IRQ_MASKS, RESTORE_IRQ_MASKS, MASK_ALL_IRQS, SET_IRQ_MASKS, GET_IRQ_MASKS: the interrupt
; controllers' masks (ports 21h and A1h) saved, given back, all masked, set from BX, read.
SAVE_IRQ_MASKS:	push	bx	;@05849
	push	ds	;@0584A
	mov	bx, 120h	;@0584B
	mov	ds, bx	;@0584E
	call	GET_IRQ_MASKS	;@05850
	mov	word ptr ds:[MD_SAVED_IRQ_MASKS], bx	;@05853
	pop	ds	;@05857
	pop	bx	;@05858
	ret	;@05859
; RESTORE_IRQ_MASKS: the interrupt masks saved in the machine data (MACHINE_DATA+60) set again.
RESTORE_IRQ_MASKS:	push	bx	;@0585A
	mov	bx, word ptr cs:MACHINE_DATA+60	;@0585B
	call	SET_IRQ_MASKS	;@05860
	pop	bx	;@05863
	ret	;@05864
; MASK_ALL_IRQS: every IRQ masked (both PICs).
MASK_ALL_IRQS:	push	bx	;@05865
	mov	bx, 0FFFFh	;@05866
	call	SET_IRQ_MASKS	;@05869
	pop	bx	;@0586C
	ret	;@0586D
; SET_IRQ_MASKS: the PICs' masks set from BX (BH the master's, BL the slave's).
SET_IRQ_MASKS:	push	ax	;@0586E
	mov	al, bh	;@0586F
	out	21h, al	;@05871
	jmp	short @@1	;@05873
@@1:	jmp	short @@2	;@05875
@@2:	jmp	short @@3	;@05877
@@3:	mov	al, bl	;@05879
	out	0A1h, al	;@0587B
	jmp	short @@4	;@0587D
@@4:	jmp	short @@5	;@0587F
@@5:	jmp	short @@6	;@05881
@@6:	pop	ax	;@05883
	ret	;@05884
; GET_IRQ_MASKS: BX = the PICs' masks (BH the master's, BL the slave's).
GET_IRQ_MASKS:	push	ax	;@05885
	in	al, 21h	;@05886
	mov	bh, al	;@05888
	in	al, 0A1h	;@0588A
	mov	bl, al	;@0588C
	pop	ax	;@0588E
	ret	;@0588F
DRV_PM_CODE	ends

DRV_START	segment byte public 'CODE'
	assume	cs:DRV_START

; VCPI_START_KERNEL: ENTER_PROTECTED's switch under VCPI: the PIC vector bases fetched (INT 67h
; DE0Ah) into VCPI_MASTER_BASE and VCPI_SLAVE_BASE, VCPI_DATA filled as the DE0Ch structure, and
; INT 67h DE0Ch into the kernel's start (20h:KERNEL_START_OFF). It does not return. A latent bug:
; shl ebx, 4 at 0B76C has no xor ebx, ebx before it (the other copies have), so EBX's high word
; from the server goes into the GDTR address. After it, at 0B7D4, the bytes 'EMMXXXX0', 0
; (EMM_DEVICE_NAME), the device name STARTUP_CHECKS opens at 0B6E7. (It was named VCPI_PM_ENTRY.)
VCPI_START_KERNEL:	push	ds	;@0B74F
	mov	ax, seg DRV_DATA_START	;@0B750
	mov	ds, ax	;@0B753
	mov	ax, 0DE0Ah	;@0B755
	int	67h	;@0B758
	mov	word ptr ds:[VCPI_MASTER_BASE], bx	;@0B75A
	mov	word ptr ds:[VCPI_SLAVE_BASE], cx	;@0B75E
	.386p
	mov	eax, dword ptr ds:[VCPI_CR3]	;@0B762
	.286p
	.386p
	mov	dword ptr cs:VCPI_DATA, eax	;@0B766
	.286p
	pop	ds	;@0B76B
	mov	bx, seg SHL_32_C	;@0B76C
	.386p
	shl	ebx, 4	;@0B76F
	.286p
	.386p
	db	66h, 81h, 0C3h	; add ebx, offset MACHINE_DATA (TASM 2.51 cannot give a 32-bit immediate a fixup TLINK 2.0 takes)	;@0B773
	dw	offset MACHINE_DATA, 0
	.286p
	.386p
	mov	dword ptr cs:VCPI_DATA+4, ebx	;@0B77A
	.286p
	.386p
	xor	ebx, ebx	;@0B780
	.286p
	mov	bx, seg SHL_32_C	;@0B783
	.386p
	shl	ebx, 4	;@0B786
	.286p
	.386p
	db	66h, 81h, 0C3h	; add ebx, offset MACHINE_DATA+6	;@0B78A
	dw	offset MACHINE_DATA+6, 0
	.286p
	.386p
	mov	dword ptr cs:VCPI_DATA+8, ebx	;@0B791
	.286p
	mov	word ptr cs:VCPI_DATA+12, 0	;@0B797
	mov	word ptr cs:VCPI_DATA+14, 140h	;@0B79E
	mov	ax, seg DRV_DATA_START	;@0B7A5
	mov	ds, ax	;@0B7A8
	mov	ax, word ptr ds:[KERNEL_START_OFF]	;@0B7AA
	mov	word ptr cs:VCPI_DATA+16, ax	;@0B7AD
	mov	word ptr cs:VCPI_DATA+18, 0	;@0B7B1
	mov	ax, 20h	;@0B7B8
	mov	word ptr cs:VCPI_DATA+20, ax	;@0B7BB
	.386p
	xor	esi, esi	;@0B7BF
	.286p
	mov	si, cs	;@0B7C2
	.386p
	shl	esi, 4	;@0B7C4
	.286p
	.386p
	db	66h, 81h, 0C6h	; add esi, offset VCPI_DATA	;@0B7C8
	dw	offset VCPI_DATA, 0
	.286p
	mov	ax, 0DE0Ch	;@0B7CF
	int	67h	;@0B7D2
EMM_DEVICE_NAME	equ	$	; the device name STARTUP_CHECKS opens
	db	'EMMXXXX0', 0	;@0B7D4

VCI_PD_LEFT	equ	-2	; page directory entries still to fill (2 more than the 4M units below the server's highest page, at most 4)
; VCPI_INIT: the page directory and page tables built in EMS pages (VCPI_PT_HANDLE; their number
; from the highest physical address, DE02h; physical addresses from DE06h, VCPI_CR3), the server's
; protected-mode interface fetched (DE01h: its page table entries from 1000h, its descriptors at
; GDT 128h, its entry in COMM_VCPI_ENTRY), the kernel's memory allocated and entered in the page
; tables (@@7), INT 67h hooked (HOOK_EMM_VECTOR). Returns AX:BX = that memory's linear address,
; CX:DX = its size; exits with message 59h when EMS memory is short.
VCPI_INIT:	push	si	;@0B7DD
	push	di	;@0B7DE
	push	ds	;@0B7DF
	push	es	;@0B7E0
	push	bp	;@0B7E1
	mov	bp, sp	;@0B7E2
	sub	sp, 2	;@0B7E4
	mov	ax, seg DRV_DATA_START	;@0B7E7
	mov	ds, ax	;@0B7EA
	mov	ah, 43h	;@0B7EC
	mov	bx, 1	;@0B7EE
	int	67h	;@0B7F1
	mov	cx, dx	;@0B7F3
	mov	ax, 0DE02h	;@0B7F5
	int	67h	;@0B7F8
	xchg	cx, dx	;@0B7FA
	mov	ah, 45h	;@0B7FC
	int	67h	;@0B7FE
	xchg	dx, cx	;@0B800
	.386p
	add	edx, 1000h	;@0B802
	.286p
	.386p
	shr	edx, 16h	;@0B809
	.286p
	inc	dx	;@0B80D
	inc	dx	;@0B80E
	cmp	dx, 4	;@0B80F
	jbe	@@1	;@0B812
	mov	dx, 4	;@0B814
@@1:	mov	word ptr [bp+VCI_PD_LEFT], dx	;@0B817
	inc	dx	;@0B81A
	shr	dx, 2	;@0B81B
	inc	dx	;@0B81E
	mov	ax, 4300h	;@0B81F
	mov	bx, dx	;@0B822
	push	bx	;@0B824
	int	67h	;@0B825
	pop	cx	;@0B827
	cmp	ah, 0	;@0B828
	je	@@2	;@0B82B
	sub	sp, 4	;@0B82D
	push	bp	;@0B830
	mov	bp, sp	;@0B831
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@0B833
	mov	word ptr [bp+TM_NUMBER], 59h	;@0B838
	pop	bp	;@0B83D
	call	far ptr TRACE_MESSAGE	;@0B83E
	add	sp, 4	;@0B843
	sub	sp, 4	;@0B846
	push	bp	;@0B849
	mov	bp, sp	;@0B84A
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@0B84C
	mov	word ptr [bp+TM_NUMBER], 53h	;@0B851
	pop	bp	;@0B856
	call	far ptr TRACE_MESSAGE	;@0B857
	add	sp, 4	;@0B85C
	mov	al, 1	;@0B85F
	mov	ah, 4Ch	;@0B861
	int	21h	;@0B863
@@2:	mov	word ptr ds:[VCPI_PT_HANDLE], dx	;@0B865
	xor	al, al	;@0B869
	xor	bx, bx	;@0B86B
@@3:	cmp	cx, 0	;@0B86D
	jbe	@@4	;@0B870
	mov	ah, 44h	;@0B872
	int	67h	;@0B874
	inc	al	;@0B876
	inc	bx	;@0B878
	dec	cx	;@0B879
	jmp	@@3	;@0B87A
@@4:	mov	ah, 41h	;@0B87C
	int	67h	;@0B87E
	mov	es, bx	;@0B880
	xor	di, di	;@0B882
	.386p
	xor	eax, eax	;@0B884
	.286p
	mov	cx, 400h	;@0B887
	cld	;@0B88A
	db	66h, 0F3h, 0ABh	; rep stosd dword ptr es:[di], eax	;@0B88B
	mov	cx, es	;@0B88E
	mov	cl, ch	;@0B890
	xor	ch, ch	;@0B892
	mov	ax, 0DE06h	;@0B894
	int	67h	;@0B897
	and	dx, 0F000h	;@0B899
	.386p
	mov	dword ptr ds:[VCPI_CR3], edx	;@0B89D
	.286p
	inc	cx	;@0B8A2
	mov	si, 0	;@0B8A3
@@5:	cmp	word ptr [bp+VCI_PD_LEFT], 0	;@0B8A6
	jbe	@@6	;@0B8AA
	mov	ax, 0DE06h	;@0B8AC
	int	67h	;@0B8AF
	and	dx, 0F000h	;@0B8B1
	or	dx, 7	;@0B8B5
	.386p
	mov	dword ptr es:[si], edx	;@0B8B8
	.286p
	add	si, 4	;@0B8BC
	dec	word ptr [bp+VCI_PD_LEFT]	;@0B8BF
	inc	cx	;@0B8C2
	jmp	@@5	;@0B8C3
@@6:	mov	di, 1000h	;@0B8C5
	mov	word ptr ds:[VCPI_FRAME_SEG], es	;@0B8C8
	mov	word ptr ds:[VCPI_PT_START], di	;@0B8CC
	mov	ax, seg DRV_GDT_START	;@0B8D0
	mov	ds, ax	;@0B8D3
	mov	si, 128h	;@0B8D5
	mov	ax, 0DE01h	;@0B8D8
	int	67h	;@0B8DB
	mov	ax, seg COMM_SEG_START	;@0B8DD
	mov	es, ax	;@0B8E0
	.386p
	mov	dword ptr es:[COMM_VCPI_ENTRY], ebx	;@0B8E2
	.286p
	mov	ax, seg DRV_DATA_START	;@0B8E8
	mov	ds, ax	;@0B8EB
	mov	word ptr ds:[VCPI_PT_FREE], di	;@0B8ED
	.386p
	mov	eax, dword ptr ds:[VCPI_CR3]	;@0B8F1
	.286p
	.386p
	mov	dword ptr es:[COMM_VCPI_CR3], eax	;@0B8F5
	.286p
	call	@@7	;@0B8FA
	push	ax	;@0B8FD
	push	dx	;@0B8FE
	push	cx	;@0B8FF
	push	bx	;@0B900
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]	;@0B901
	mov	bx, 0FFFFh	;@0B905
	mov	al, 0	;@0B908
	mov	ah, 44h	;@0B90A
	int	67h	;@0B90C
	pop	bx	;@0B90E
	pop	cx	;@0B90F
	push	cx	;@0B910
	push	bx	;@0B911
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]	;@0B912
	mov	bx, 0FFFFh	;@0B916
	mov	al, 1	;@0B919
	mov	ah, 44h	;@0B91B
	int	67h	;@0B91D
	pop	bx	;@0B91F
	pop	cx	;@0B920
	push	cx	;@0B921
	push	bx	;@0B922
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]	;@0B923
	mov	bx, 0FFFFh	;@0B927
	mov	al, 2	;@0B92A
	mov	ah, 44h	;@0B92C
	int	67h	;@0B92E
	pop	bx	;@0B930
	pop	cx	;@0B931
	push	cx	;@0B932
	push	bx	;@0B933
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]	;@0B934
	mov	bx, 0FFFFh	;@0B938
	mov	al, 3	;@0B93B
	mov	ah, 44h	;@0B93D
	int	67h	;@0B93F
	pop	bx	;@0B941
	pop	cx	;@0B942
	pop	dx	;@0B943
	pop	ax	;@0B944
	call	HOOK_EMM_VECTOR	;@0B945
	mov	sp, bp	;@0B948
	pop	bp	;@0B94A
	pop	es	;@0B94B
	pop	ds	;@0B94C
	pop	di	;@0B94D
	pop	si	;@0B94E
	retf	;@0B94F
; The frame of @@7, which returns AX:BX = VIM_BASE and CX:DX = VIM_SIZE (AX and CX the high words):
VIM_FRAME_PAGE	equ	-0Ah	; the 4K page number of the EMS frame's page 2 (frame segment plus 800h, over 100h)
VIM_SIZE	equ	-8	; bytes of EMS memory taken (pages times 16K), a dword
VIM_BASE	equ	-4	; the linear address the page tables map it at, a dword
@@7:	push	es	;@0B950
	push	bp	;@0B951
	mov	bp, sp	;@0B952
	sub	sp, 0Ah	;@0B954
	.386p
	xor	eax, eax	;@0B957
	.286p
	.386p
	mov	dword ptr [bp+VIM_SIZE], eax	;@0B95A
	.286p
	mov	ax, seg DRV_DATA_START	;@0B95E
	mov	ds, ax	;@0B961
	.386p
	xor	ebx, ebx	;@0B963
	.286p
	mov	bx, di	;@0B966
	sub	bx, word ptr ds:[VCPI_PT_START]	;@0B968
	.386p
	shl	ebx, 0Ah	;@0B96C
	.286p
	.386p
	mov	dword ptr [bp+VIM_BASE], ebx	;@0B970
	.286p
	.386p
	mov	ebx, dword ptr ds:[EXT_KERNEL_SIZE]	;@0B974
	.286p
	.386p
	shr	ebx, 0Eh	;@0B979
	.286p
	.386p
	mov	ecx, ebx	;@0B97D
	.286p
	mov	ah, 42h	;@0B980
	int	67h	;@0B982
	or	cx, cx	;@0B984
	jne	@@8	;@0B986
	mov	cx, bx	;@0B988
@@8:	cmp	bx, cx	;@0B98A
	jge	@@9	;@0B98C
	mov	cx, bx	;@0B98E
@@9:	or	cx, cx	;@0B990
	jne	@@11	;@0B992
@@10:	sub	sp, 4	;@0B994
	push	bp	;@0B997
	mov	bp, sp	;@0B998
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@0B99A
	mov	word ptr [bp+TM_NUMBER], 59h	;@0B99F
	pop	bp	;@0B9A4
	call	far ptr TRACE_MESSAGE	;@0B9A5
	add	sp, 4	;@0B9AA
	sub	sp, 4	;@0B9AD
	push	bp	;@0B9B0
	mov	bp, sp	;@0B9B1
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@0B9B3
	mov	word ptr [bp+TM_NUMBER], 53h	;@0B9B8
	pop	bp	;@0B9BD
	call	far ptr TRACE_MESSAGE	;@0B9BE
	add	sp, 4	;@0B9C3
	mov	al, 1	;@0B9C6
	mov	ah, 4Ch	;@0B9C8
	int	21h	;@0B9CA
@@11:	mov	bx, cx	;@0B9CC
	mov	ah, 43h	;@0B9CE
	int	67h	;@0B9D0
	cmp	ah, 0	;@0B9D2
	jne	@@10	;@0B9D5
	mov	word ptr ds:[VCPI_MEM_HANDLE], dx	;@0B9D7
	mov	es, word ptr ds:[VCPI_FRAME_SEG]	;@0B9DB
	mov	ax, es	;@0B9DF
	add	ah, 8	;@0B9E1
	mov	byte ptr [bp+VIM_FRAME_PAGE], ah	;@0B9E4
	mov	word ptr ds:[VCPI_MEM_PAGES], cx	;@0B9E7
	.386p
	shl	ecx, 0Eh	;@0B9EB
	.286p
	.386p
	mov	dword ptr [bp+VIM_SIZE], ecx	;@0B9EF
	.286p
	xor	cx, cx	;@0B9F3
	xor	si, si	;@0B9F5
	push	cx	;@0B9F7
	push	bx	;@0B9F8
	mov	dx, word ptr ds:[VCPI_PT_HANDLE]	;@0B9F9
	mov	bx, cx	;@0B9FD
	mov	al, 0	;@0B9FF
	mov	ah, 44h	;@0BA01
	int	67h	;@0BA03
	pop	bx	;@0BA05
	pop	cx	;@0BA06
@@12:	cmp	si, word ptr ds:[VCPI_MEM_PAGES]	;@0BA07
	jae	@@15	;@0BA0B
	push	ax	;@0BA0D
	push	cx	;@0BA0E
	push	bx	;@0BA0F
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]	;@0BA10
	mov	bx, si	;@0BA14
	mov	al, 2	;@0BA16
	mov	ah, 44h	;@0BA18
	int	67h	;@0BA1A
	pop	bx	;@0BA1C
	pop	cx	;@0BA1D
	pop	ax	;@0BA1E
	xor	bx, bx	;@0BA1F
@@13:	push	cx	;@0BA21
	xor	cx, cx	;@0BA22
	mov	cl, byte ptr [bp+VIM_FRAME_PAGE]	;@0BA24
	add	cx, bx	;@0BA27
	push	ax	;@0BA29
	mov	ax, 0DE06h	;@0BA2A
	int	67h	;@0BA2D
	and	dx, 0F000h	;@0BA2F
	pop	ax	;@0BA33
	pop	cx	;@0BA34
	or	dx, 7	;@0BA35
	.386p
	mov	dword ptr es:[di], edx	;@0BA38
	.286p
	add	di, 4	;@0BA3C
	cmp	di, 3FFFh	;@0BA3F
	jbe	@@14	;@0BA43
	inc	cx	;@0BA45
	push	cx	;@0BA46
	push	bx	;@0BA47
	mov	dx, word ptr ds:[VCPI_PT_HANDLE]	;@0BA48
	mov	bx, cx	;@0BA4C
	mov	al, 0	;@0BA4E
	mov	ah, 44h	;@0BA50
	int	67h	;@0BA52
	pop	bx	;@0BA54
	pop	cx	;@0BA55
	xor	di, di	;@0BA56
@@14:	inc	bx	;@0BA58
	cmp	bx, 4	;@0BA59
	jl	@@13	;@0BA5C
	inc	si	;@0BA5E
	jmp	@@12	;@0BA5F
@@15:	mov	bx, word ptr [bp+VIM_BASE]	;@0BA61
	mov	ax, word ptr [bp+VIM_BASE+2]	;@0BA64
	mov	cx, word ptr [bp+VIM_SIZE+2]	;@0BA67
	mov	dx, word ptr [bp+VIM_SIZE]	;@0BA6A
	mov	sp, bp	;@0BA6D
	pop	bp	;@0BA6F
	pop	es	;@0BA70
	ret	;@0BA71

VPT_SRC_SEG	equ	-2	; the segment the kernel image is copied from, 64K at a time
; VCPI_COPY_KERNEL: the kernel image (KERNEL_IMAGE_SIZE paragraphs at KERNEL_IMAGE_SEG) copied into
; the start of the EMS memory taken under VCPI (VCPI_MEM_HANDLE), 64K at a time through the page
; frame, which is then unmapped. No page tables are built. (It was named VCPI_PAGE_TABLES.)
VCPI_COPY_KERNEL:	push	ax	;@0BA72
	push	bx	;@0BA73
	push	cx	;@0BA74
	push	dx	;@0BA75
	push	si	;@0BA76
	push	di	;@0BA77
	push	ds	;@0BA78
	push	es	;@0BA79
	push	bp	;@0BA7A
	mov	bp, sp	;@0BA7B
	sub	sp, 2	;@0BA7D
	mov	ax, seg DRV_DATA_START	;@0BA80
	mov	ds, ax	;@0BA83
	mov	es, word ptr ds:[VCPI_FRAME_SEG]	;@0BA85
	.386p
	mov	eax, dword ptr ds:[KERNEL_IMAGE_SIZE]	;@0BA89
	.286p
	.386p
	shl	eax, 3	;@0BA8D
	.286p
	mov	bx, word ptr ds:[KERNEL_IMAGE_SEG]	;@0BA91
	mov	word ptr [bp+VPT_SRC_SEG], bx	;@0BA95
	.386p
	xor	ecx, ecx	;@0BA98
	.286p
	.386p
	xor	edx, edx	;@0BA9B
	.286p
@@1:	.386p	;@0BA9E
	or	eax, eax
	.286p
	je	@@4	;@0BAA1
	push	ax	;@0BAA3
	push	cx	;@0BAA4
	push	bx	;@0BAA5
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]	;@0BAA6
	mov	bx, cx	;@0BAAA
	mov	al, 0	;@0BAAC
	mov	ah, 44h	;@0BAAE
	int	67h	;@0BAB0
	pop	bx	;@0BAB2
	pop	cx	;@0BAB3
	inc	cx	;@0BAB4
	push	cx	;@0BAB5
	push	bx	;@0BAB6
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]	;@0BAB7
	mov	bx, cx	;@0BABB
	mov	al, 1	;@0BABD
	mov	ah, 44h	;@0BABF
	int	67h	;@0BAC1
	pop	bx	;@0BAC3
	pop	cx	;@0BAC4
	inc	cx	;@0BAC5
	push	cx	;@0BAC6
	push	bx	;@0BAC7
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]	;@0BAC8
	mov	bx, cx	;@0BACC
	mov	al, 2	;@0BACE
	mov	ah, 44h	;@0BAD0
	int	67h	;@0BAD2
	pop	bx	;@0BAD4
	pop	cx	;@0BAD5
	inc	cx	;@0BAD6
	push	cx	;@0BAD7
	push	bx	;@0BAD8
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]	;@0BAD9
	mov	bx, cx	;@0BADD
	mov	al, 3	;@0BADF
	mov	ah, 44h	;@0BAE1
	int	67h	;@0BAE3
	pop	bx	;@0BAE5
	pop	cx	;@0BAE6
	inc	cx	;@0BAE7
	pop	ax	;@0BAE8
	push	cx	;@0BAE9
	mov	dx, 8000h	;@0BAEA
	.386p
	cmp	eax, edx	;@0BAED
	.286p
	jbe	@@2	;@0BAF0
	mov	cx, dx	;@0BAF2
	jmp	@@3	;@0BAF4
@@2:	mov	cx, ax	;@0BAF7
@@3:	.386p	;@0BAF9
	sub	eax, ecx
	.286p
	push	ds	;@0BAFC
	mov	ds, word ptr [bp+VPT_SRC_SEG]	;@0BAFD
	xor	si, si	;@0BB00
	xor	di, di	;@0BB02
	cld	;@0BB04
	rep movsw	;@0BB05
	add	word ptr [bp+VPT_SRC_SEG], 1000h	;@0BB07
	pop	ds	;@0BB0C
	pop	cx	;@0BB0D
	jmp	@@1	;@0BB0E
@@4:	push	cx	;@0BB10
	push	bx	;@0BB11
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]	;@0BB12
	mov	bx, 0FFFFh	;@0BB16
	mov	al, 0	;@0BB19
	mov	ah, 44h	;@0BB1B
	int	67h	;@0BB1D
	pop	bx	;@0BB1F
	pop	cx	;@0BB20
	push	cx	;@0BB21
	push	bx	;@0BB22
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]	;@0BB23
	mov	bx, 0FFFFh	;@0BB27
	mov	al, 1	;@0BB2A
	mov	ah, 44h	;@0BB2C
	int	67h	;@0BB2E
	pop	bx	;@0BB30
	pop	cx	;@0BB31
	push	cx	;@0BB32
	push	bx	;@0BB33
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]	;@0BB34
	mov	bx, 0FFFFh	;@0BB38
	mov	al, 2	;@0BB3B
	mov	ah, 44h	;@0BB3D
	int	67h	;@0BB3F
	pop	bx	;@0BB41
	pop	cx	;@0BB42
	push	cx	;@0BB43
	push	bx	;@0BB44
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]	;@0BB45
	mov	bx, 0FFFFh	;@0BB49
	mov	al, 3	;@0BB4C
	mov	ah, 44h	;@0BB4E
	int	67h	;@0BB50
	pop	bx	;@0BB52
	pop	cx	;@0BB53
	mov	sp, bp	;@0BB54
	pop	bp	;@0BB56
	pop	es	;@0BB57
	pop	ds	;@0BB58
	pop	di	;@0BB59
	pop	si	;@0BB5A
	pop	dx	;@0BB5B
	pop	cx	;@0BB5C
	pop	bx	;@0BB5D
	pop	ax	;@0BB5E
	retf	;@0BB5F

; HOOK_EMM_VECTOR: INT 67h's vector saved and taken over.
HOOK_EMM_VECTOR:	push	ax	;@0BB60
	push	ds	;@0BB61
	push	es	;@0BB62
	push	bx	;@0BB63
	push	dx	;@0BB64
	pushf	;@0BB65
	cli	;@0BB66
	mov	ax, 3567h	;@0BB67
	int	21h	;@0BB6A
	mov	ax, seg DRIVER_HEADER	;@0BB6C
	mov	ds, ax	;@0BB6F
	mov	word ptr ds:[SAVED_INT67], bx	;@0BB71
	mov	word ptr ds:[SAVED_INT67+2], es	;@0BB75
	mov	ax, seg DRIVER_HEADER	;@0BB79
	mov	ds, ax	;@0BB7C
	mov	dx, offset INT67_HOOK	;@0BB7E
	mov	ax, 2567h	;@0BB81
	int	21h	;@0BB84
	popf	;@0BB86
	pop	dx	;@0BB87
	pop	bx	;@0BB88
	pop	es	;@0BB89
	pop	ds	;@0BB8A
	pop	ax	;@0BB8B
	ret	;@0BB8C
	db	0, 0, 0	;@0BB8D
DRV_START	ends
	end
