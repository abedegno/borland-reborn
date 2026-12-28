	.286p
	locals
	public	S46C_START
	extrn	S32C_START:byte
	extrn	SERVER_FUNCTIONS:word
	extrn	SRV_TASK:word, SRV_PSP:word, SRV_ENVSEG:word, SRV_PACKET:byte
	extrn	DBG_REGS:byte, DBG_REGS_PTR:dword, REGS_COPY:byte, REGS_TARGET:dword
	extrn	PROG_PSP:word, EXEC_BLOCK:byte, PROG_STACK:dword, PROG_START:dword, LOADER_SP:word
	extrn	LOADER_SS:word, PSP_STACK_SAVE:dword, PROG_PATH:byte, EXEC_STACK_TOP:word
	extrn	PROG_STATE:word, PREV_PSP:word, DEBUG_INFO:dword, DEBUG_INFO_REGS:dword
	extrn	SEGMENT_BREAKPOINTS:far
	public	SRV_DEBUG_INIT, SRV_LOAD, SRV_ATTACH, SRV_RUN, SRV_TERMINATE, SRV_BP_HOOK, SRV_FAR_CALL
	extrn	_KERNEL_CALL_14:far
	extrn	SEND_REG_PACKET:far
	extrn	RETURN_TO_DEBUGGER:far
	extrn	REQUEST_REGISTERS:far
	extrn	S6BE_START:byte
	extrn	DEBUG_ATTACH:far

; REQ_PACKET: the task's registers as a server function sees them (as in M2B)
REQ_PACKET	struc
RP_AX	dw	0, 0
RP_BX	dw	0, 0
RP_CX	dw	0, 0
RP_DX	dw	0, 0
RP_SP	dw	0, 0
RP_BP	dw	0, 0
RP_SI	dw	0, 0
RP_DI	dw	0, 0
RP_20	dw	0
RP_IP	dw	0
RP_24	dw	0
RP_CS	dw	0
RP_DS	dw	0
RP_SS	dw	0
RP_ES	dw	0
RP_2E	dw	0, 0
REQ_PACKET	ends
; a PSP: the terminate address (INT 22h), the SS:SP DOS keeps, the FCBs, the command tail
PSP_TERMINATE	equ	0Ah
PSP_STACK	equ	2Eh
PSP_FCB1	equ	5Ch
PSP_FCB2	equ	6Ch
PSP_TAIL	equ	80h

S46C	segment para public 'CODE'
	assume	cs:S46C
; S46C_START: 100h bytes (a PSP's size) that DOS_ALLOC_HOOK (M3B) hands out for the first
; allocation of 10h paragraphs; the server functions below make it the current PSP.
S46C_START	db	100h dup (0)	;@046C0
S46C	ends

S47C	segment para public 'CODE'
	assume	cs:S47C
; 20h bytes whose segment server function 1100h gives the task (in DX)
	db	20h dup (0)	;@047C0
S47C	ends

S438	segment byte public 'CODE'
	assume	cs:S438
; SERVER_DISPATCH: server functions 1100h..1106h (BX = the function less 1100h), through
; SERVER_FUNCTIONS (M2B).
SERVER_DISPATCH:	shl	bx, 1	;@04384
	call	word ptr ds:SERVER_FUNCTIONS[bx]	;@04386
	retf	;@0438A

; SRV_DEBUG_INIT: function 1100h: REGS_TARGET from the 8 bytes at the task's ES:DI
; (DEBUG_INFO); answers DX = S47C (a 20h-byte block), CX:BX = DBG_REGS, DI:SI = REGS_COPY.
SRV_DEBUG_INIT:	mov	si, offset SRV_PACKET	;@0438B
	push	ds	;@0438E
	mov	ax, offset DEBUG_INFO	;@0438F
	push	ax	;@04392
	mov	ax, 8	;@04393
	push	ax	;@04396
	xor	ax, ax	;@04397
	push	ax	;@04399
	push	word ptr [si].RP_DI	;@0439A
	push	word ptr [si].RP_ES	;@0439D
	push	word ptr ds:SRV_TASK	;@043A0
	call	far ptr _KERNEL_CALL_14	;@043A4
	add	sp, 0Eh	;@043A9
	les	ax, dword ptr ds:DEBUG_INFO_REGS	;@043AC
	mov	word ptr ds:REGS_TARGET, ax	;@043B0
	mov	word ptr ds:REGS_TARGET+2, es	;@043B3
	mov	word ptr ds:SRV_PACKET.RP_AX, 0	;@043B7
	mov	word ptr ds:SRV_PACKET.RP_DX, S47C	;@043BD
	mov	word ptr ds:SRV_PACKET.RP_BX, offset DBG_REGS	;@043C3
	mov	word ptr ds:SRV_PACKET.RP_CX, seg S32C_START	;@043C9
	mov	word ptr ds:SRV_PACKET.RP_SI, offset REGS_COPY	;@043CF
	mov	word ptr ds:SRV_PACKET.RP_DI, seg S32C_START	;@043D5
	ret	;@043DB

; SRV_LOAD: function 1101h: the program at the task's ES:DI (CX bytes) loaded for debugging
; with the command tail at SI:0080h (DX bytes) in S46C's PSP (LOAD_FOR_DEBUG); AX its answer.
SRV_LOAD:	mov	si, offset SRV_PACKET	;@043DC
	push	ds	;@043DF
	mov	ax, offset PROG_PATH	;@043E0
	push	ax	;@043E3
	push	word ptr [si].RP_CX	;@043E4
	xor	ax, ax	;@043E7
	push	ax	;@043E9
	push	word ptr [si].RP_DI	;@043EA
	push	word ptr [si].RP_ES	;@043ED
	push	word ptr ds:SRV_TASK	;@043F0
	call	far ptr _KERNEL_CALL_14	;@043F4
	add	sp, 0Eh	;@043F9
	mov	si, offset SRV_PACKET	;@043FC
	push	S46C	;@043FF
	mov	ax, 80h	;@04402
	push	ax	;@04405
	push	word ptr [si].RP_DX	;@04406
	xor	bx, bx	;@04409
	push	bx	;@0440B
	push	ax	;@0440C
	push	word ptr [si].RP_SI	;@0440D
	push	word ptr ds:SRV_TASK	;@04410
	call	far ptr _KERNEL_CALL_14	;@04414
	add	sp, 0Eh	;@04419
	push	ds	;@0441C
	mov	ax, offset PROG_PATH	;@0441D
	push	ax	;@04420
	push	cs	;@04421
	call	LOAD_FOR_DEBUG	;@04422
	nop	;@04425
	mov	word ptr ds:SRV_PACKET.RP_AX, ax	;@04426
	ret	;@04429

; SRV_ATTACH: function 1102h: the debugger attached to the loaded program (ATTACH_PROGRAM),
; AX its answer, the registers sent to the task (SEND_REG_PACKET).
SRV_ATTACH:	push	cs	;@0442A
	call	ATTACH_PROGRAM	;@0442B
	nop	;@0442E
	mov	word ptr ds:SRV_PACKET.RP_AX, ax	;@0442F
	call	far ptr SEND_REG_PACKET	;@04432
	ret	;@04437

; SRV_RUN: function 1103h: the loaded program run to its end (RUN_PROGRAM); AX its exit code.
SRV_RUN:	push	cs	;@04438
	call	RUN_PROGRAM	;@04439
	nop	;@0443C
	mov	word ptr ds:SRV_PACKET.RP_AX, ax	;@0443D
	ret	;@04440

; SRV_TERMINATE: function 1104h: the loaded program ended (TERMINATE_PROGRAM).
SRV_TERMINATE:	push	cs	;@04441
	call	TERMINATE_PROGRAM	;@04442
	nop	;@04445
	ret	;@04446

; SRV_BP_HOOK: function 1105h: DX:AX = SEGMENT_BREAKPOINTS (M2B), for the task to call.
SRV_BP_HOOK:	mov	word ptr ds:SRV_PACKET.RP_AX, offset SEGMENT_BREAKPOINTS	;@04447
	mov	word ptr ds:SRV_PACKET.RP_DX, seg SEGMENT_BREAKPOINTS	;@0444D
	ret	;@04453

; SRV_FAR_CALL: function 1106h: the far routine at DX:CX called with AX; AX its answer.
SRV_FAR_CALL:	mov	ax, word ptr ds:SRV_PACKET.RP_AX	;@04454
	push	word ptr ds:SRV_PACKET.RP_DX	;@04457
	push	word ptr ds:SRV_PACKET.RP_CX	;@0445B
	mov	bx, sp	;@0445F
	call	dword ptr ss:[bx]	;@04461
	add	sp, 4	;@04464
	mov	word ptr ds:SRV_PACKET.RP_AX, ax	;@04467
	ret	;@0446A

; SET_COMMAND_TAIL: the string at the far pointer argument made the command tail of the
; loader's PSP (SRV_PSP), at most 7Eh characters, and its two FCBs parsed from it. Not called.
SET_COMMAND_TAIL:	push	bp	;@0446B
	mov	bp, sp	;@0446C
	push	si	;@0446E
	push	di	;@0446F
	push	ds	;@04470
	mov	es, word ptr ds:SRV_PSP	;@04471
	mov	di, PSP_TAIL+1	;@04475
	lds	si, dword ptr [bp+6]	;@04478
	xor	cx, cx	;@0447B
	cld	;@0447D
@@1:	lodsb	;@0447E
	or	al, al	;@0447F
	je	@@2	;@04481
	stosb	;@04483
	inc	cx	;@04484
	cmp	cx, 7Eh	;@04485
	jl	@@1	;@04488
@@2:	mov	al, 0Dh	;@0448A
	stosb	;@0448C
	mov	byte ptr es:[PSP_TAIL], cl	;@0448D
	push	es	;@04492
	pop	ds	;@04493
	mov	si, PSP_TAIL+1	;@04494
	mov	di, PSP_FCB1	;@04497
	mov	ax, 2901h	;@0449A
	int	21h	;@0449D
	mov	di, PSP_FCB2	;@0449F
	mov	ax, 2901h	;@044A2
	int	21h	;@044A5
	pop	ds	;@044A7
	pop	di	;@044A8
	pop	si	;@044A9
	pop	bp	;@044AA
	retf	4	;@044AB

; SAVE_PSP_STACK, RESTORE_PSP_STACK: the loader's PSP_STACK (the SS:SP DOS keeps in its PSP)
; kept in PSP_STACK_SAVE, and put back.
SAVE_PSP_STACK:	mov	es, word ptr ds:SRV_PSP	;@044AE
	mov	ax, word ptr es:[PSP_STACK]	;@044B2
	mov	word ptr ds:PSP_STACK_SAVE, ax	;@044B6
	mov	ax, word ptr es:[PSP_STACK+2]	;@044B9
	mov	word ptr ds:PSP_STACK_SAVE+2, ax	;@044BD
	ret	;@044C0
RESTORE_PSP_STACK:	mov	es, word ptr ds:SRV_PSP	;@044C1
	mov	ax, word ptr ds:PSP_STACK_SAVE	;@044C5
	mov	word ptr es:[PSP_STACK], ax	;@044C8
	mov	ax, word ptr ds:PSP_STACK_SAVE+2	;@044CC
	mov	word ptr es:[PSP_STACK+2], ax	;@044CF
	ret	;@044D3

; LOAD_FOR_DEBUG: the program at the far pointer argument loaded, not run (DOS EXEC AX=4B01h),
; with S46C the current PSP (its command tail and FCBs); before DOS 2.10 S46C's PSP_STACK is
; set by hand. AX 0, or -2 (file not found), -4 (no memory), -6 (any other error).
; The words it keeps over the EXEC and copies into S46C are DS:PSP_STACK, as if DS were a PSP:
; DS is the server data here, so they are bytes of SRV_PACKET (RP_DI in TLINKX, RP_20 and RP_IP
; in BCCX), and S46C gets them as its PSP_STACK.
LOAD_FOR_DEBUG:	push	bp	;@044D4
	mov	bp, sp	;@044D5
	push	si	;@044D7
	push	di	;@044D8
	mov	ah, 51h	;@044D9
	int	21h	;@044DB
	mov	word ptr ds:PREV_PSP, bx	;@044DD
	mov	bx, S46C	;@044E1
	mov	ah, 50h	;@044E4
	int	21h	;@044E6
	mov	bx, offset EXEC_BLOCK	;@044E8
	push	ds	;@044EB
	pop	es	;@044EC
	mov	di, bx	;@044ED
	mov	dx, S46C	;@044EF
	cld	;@044F2
	mov	ax, word ptr ds:SRV_ENVSEG	;@044F3
	stosw	;@044F6
	mov	ax, PSP_TAIL	;@044F7
	stosw	;@044FA
	mov	ax, dx	;@044FB
	stosw	;@044FD
	mov	ax, PSP_FCB1	;@044FE
	stosw	;@04501
	mov	ax, dx	;@04502
	stosw	;@04504
	mov	ax, PSP_FCB2	;@04505
	stosw	;@04508
	mov	ax, dx	;@04509
	stosw	;@0450B
	push	word ptr ds:[PSP_STACK]	;@0450C
	push	word ptr ds:[PSP_STACK+2]	;@04510
	mov	word ptr ds:LOADER_SP, sp	;@04514
	mov	word ptr ds:LOADER_SS, ss	;@04518
	mov	sp, offset EXEC_STACK_TOP	;@0451C
	lds	dx, dword ptr [bp+6]	;@0451F
	mov	ax, 4B01h	;@04522
	int	21h	;@04525
	mov	dx, seg S32C_START	;@04527
	mov	ds, dx	;@0452A
	cli	;@0452C
	mov	ss, word ptr ds:LOADER_SS	;@0452D
	mov	sp, word ptr ds:LOADER_SP	;@04531
	sti	;@04535
	pushf	;@04536
	push	ax	;@04537
	mov	ah, 30h	;@04538
	int	21h	;@0453A
	xchg	al, ah	;@0453C
	cmp	ax, 20Ah	;@0453E
	jge	@@1	;@04541
	mov	ax, S46C	;@04543
	mov	es, ax	;@04546
	mov	ax, word ptr ds:[PSP_STACK]	;@04548
	mov	word ptr es:[PSP_STACK], ax	;@0454B
	mov	ax, word ptr ds:[PSP_STACK+2]	;@0454F
	mov	word ptr es:[PSP_STACK+2], ax	;@04552
@@1:	pop	ax	;@04556
	popf	;@04557
	pop	word ptr ds:[PSP_STACK+2]	;@04558
	pop	word ptr ds:[PSP_STACK]	;@0455C
	jb	@@2	;@04560
	add	word ptr ds:PROG_STACK, 2	;@04562
	call	SAVE_PSP_STACK	;@04567
	mov	ax, 0	;@0456A
	jmp	short @@3	;@0456D
@@2:	xchg	dx, ax	;@0456F
	mov	ax, -2	;@04570
	cmp	dl, 2	;@04573
	je	@@3	;@04576
	mov	al, 0FCh	;@04578
	cmp	dl, 8	;@0457A
	je	@@3	;@0457D
	mov	al, 0FAh	;@0457F
@@3:	pop	di	;@04581
	pop	si	;@04582
	pop	bp	;@04583
	retf	4	;@04584

; RUN_PROGRAM: the loaded program started on its own stack, its PSP's terminate address
; PROGRAM_ENDED, which comes back with the exit code (AH=4Dh).
RUN_PROGRAM:	push	bp	;@04587
	mov	bp, sp	;@04588
	push	si	;@0458A
	push	di	;@0458B
	mov	ah, 51h	;@0458C
	int	21h	;@0458E
	call	RESTORE_PSP_STACK	;@04590
	mov	word ptr ds:LOADER_SS, ss	;@04593
	mov	word ptr ds:LOADER_SP, sp	;@04597
	cli	;@0459B
	mov	ss, word ptr ds:PROG_STACK+2	;@0459C
	mov	sp, word ptr ds:PROG_STACK	;@045A0
	sti	;@045A4
	les	ax, dword ptr ds:PROG_START	;@045A5
	push	es	;@045A9
	push	ax	;@045AA
	mov	ds, bx	;@045AB
	mov	es, bx	;@045AD
	mov	word ptr ds:[PSP_TERMINATE], offset PROGRAM_ENDED	;@045AF
	mov	word ptr ds:[PSP_TERMINATE+2], cs	;@045B5
	retf	;@045B9
PROGRAM_ENDED:	mov	ax, seg S32C_START	;@045BA
	mov	ds, ax	;@045BD
	cli	;@045BF
	mov	ss, word ptr ds:LOADER_SS	;@045C0
	mov	sp, word ptr ds:LOADER_SP	;@045C4
	sti	;@045C8
	mov	bx, word ptr ds:SRV_PSP	;@045C9
	mov	ah, 50h	;@045CD
	int	21h	;@045CF
	mov	ah, 4Dh	;@045D1
	int	21h	;@045D3
	pop	di	;@045D5
	pop	si	;@045D6
	pop	bp	;@045D7
	retf	;@045D8

; ATTACH_PROGRAM: the loaded program's PSP noted (PROG_PSP), DBG_REGS set to its start
; (through DBG_REGS_PTR), its terminate address PROGRAM_EXITED, and the debugger attached
; (DEBUG_ATTACH); AX its PSP plus 10h, the start of its image.
ATTACH_PROGRAM:	push	bp	;@045D9
	mov	bp, sp	;@045DA
	push	si	;@045DC
	push	di	;@045DD
	mov	ah, 51h	;@045DE
	int	21h	;@045E0
	mov	word ptr ds:PROG_PSP, bx	;@045E2
	les	di, dword ptr ds:DBG_REGS_PTR	;@045E6
	cld	;@045EA
	xor	ax, ax	;@045EB
	mov	cx, 7	;@045ED
	rep stosw	;@045F0
	mov	ax, bx	;@045F2
	stosw	;@045F4
	stosw	;@045F5
	mov	ax, word ptr ds:PROG_START	;@045F6
	stosw	;@045F9
	mov	ax, word ptr ds:PROG_START+2	;@045FA
	stosw	;@045FD
	pushf	;@045FE
	pop	ax	;@045FF
	stosw	;@04600
	mov	ax, word ptr ds:PROG_STACK	;@04601
	stosw	;@04604
	mov	ax, word ptr ds:PROG_STACK+2	;@04605
	stosw	;@04608
	mov	es, bx	;@04609
	mov	word ptr es:[PSP_TERMINATE], offset PROGRAM_EXITED	;@0460B
	mov	word ptr es:[PSP_TERMINATE+2], cs	;@04612
	push	bx	;@04617
	call	far ptr DEBUG_ATTACH	;@04618
	mov	bx, word ptr ds:SRV_PSP	;@0461D
	mov	ah, 50h	;@04621
	int	21h	;@04623
	mov	word ptr ds:PROG_STATE, 2	;@04625
	mov	ax, word ptr ds:PROG_PSP	;@0462B
	add	ax, 10h	;@0462E
	pop	di	;@04631
	pop	si	;@04632
	pop	bp	;@04633
	retf	;@04634

; PROGRAM_EXITED: the debugged program ended by itself: back to the debugger with its exit
; code. SP comes from the word at EXEC_STACK_TOP (REGS_TARGET's offset), not EXEC_STACK_TOP
; itself: Borland's slip, which leaves SP wherever the task's address points.
PROGRAM_EXITED:	mov	ax, seg S32C_START	;@04635
	mov	ds, ax	;@04638
	cli	;@0463A
	mov	ss, ax	;@0463B
	mov	sp, word ptr ds:EXEC_STACK_TOP	;@0463D
	sti	;@04641
	mov	bx, word ptr ds:SRV_PSP	;@04642
	mov	ah, 50h	;@04646
	int	21h	;@04648
	mov	ah, 4Dh	;@0464A
	int	21h	;@0464C
	push	ax	;@0464E
	xor	ax, ax	;@0464F
	mov	word ptr ds:PROG_PSP, ax	;@04651
	call	far ptr RETURN_TO_DEBUGGER	;@04654

; TERMINATE_PROGRAM: the debugged program (PROG_PSP) ended through DOS (AX=4C00h) with
; its terminate address PROGRAM_KILLED, then the registers passed to the task
; (REQUEST_REGISTERS); PROG_STATE 3.
TERMINATE_PROGRAM:	push	bp	;@04659
	mov	bp, sp	;@0465A
	push	si	;@0465C
	push	di	;@0465D
	mov	bx, word ptr ds:PROG_PSP	;@0465E
	or	bx, bx	;@04662
	je	TERMINATE_DONE	;@04664
	call	RESTORE_PSP_STACK	;@04666
	push	bp	;@04669
	mov	word ptr ds:LOADER_SS, ss	;@0466A
	mov	word ptr ds:LOADER_SP, sp	;@0466E
	mov	es, bx	;@04672
	mov	word ptr es:[PSP_TERMINATE], offset PROGRAM_KILLED	;@04674
	mov	word ptr es:[PSP_TERMINATE+2], cs	;@0467B
	mov	ah, 50h	;@04680
	int	21h	;@04682
	mov	ax, 4C00h	;@04684
	int	21h	;@04687
PROGRAM_KILLED:	mov	ax, seg S32C_START	;@04689
	mov	ds, ax	;@0468C
	cli	;@0468E
	mov	ss, word ptr ds:LOADER_SS	;@0468F
	mov	sp, word ptr ds:LOADER_SP	;@04693
	sti	;@04697
	mov	bx, word ptr ds:SRV_PSP	;@04698
	mov	ah, 50h	;@0469C
	int	21h	;@0469E
	pop	bp	;@046A0
	call	far ptr REQUEST_REGISTERS	;@046A1
	xor	ax, ax	;@046A6
	mov	word ptr ds:PROG_PSP, ax	;@046A8
TERMINATE_DONE	label	near
	mov	word ptr ds:PROG_STATE, 3	;@046AB
	pop	di	;@046B1
	pop	si	;@046B2
	pop	bp	;@046B3
	retf	;@046B4
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	; (to S46C's paragraph)	;@046B5
ifdef BCX
	db	0, 0	; (BCX.EXE's S438 starts two bytes lower)
endif
S438	ends

S736	segment byte public 'CODE'
	assume	cs:S736
; the second entry of SERVER_TABLE (M2B)
	dw	1100h, 1106h, offset SERVER_DISPATCH	;@07368
	dw	S438
S736	ends
	end
