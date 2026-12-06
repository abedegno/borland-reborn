	.286p
	locals
	public	S434_START
	extrn	S2F4_START:byte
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
	extrn	S686_START:byte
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

S434	segment para public 'CODE'
	assume	cs:S434
; S434_START: 100h bytes (a PSP's size) that DOS_ALLOC_HOOK (M3B) hands out for the first
; allocation of 10h paragraphs; the server functions below make it the current PSP.
S434_START	db	100h dup (0)	;@04340
S434	ends

S444	segment para public 'CODE'
	assume	cs:S444
; 20h bytes whose segment server function 1100h gives the task (in DX)
	db	20h dup (0)	;@04440
S444	ends

S400	segment byte public 'CODE'
	assume	cs:S400
; SERVER_DISPATCH: server functions 1100h..1106h (BX = the function less 1100h), through
; SERVER_FUNCTIONS (M2B).
SERVER_DISPATCH:	shl	bx, 1	;@04008
	call	word ptr ds:SERVER_FUNCTIONS[bx]	;@0400A
	retf	;@0400E

; SRV_DEBUG_INIT: function 1100h: REGS_TARGET from the 8 bytes at the task's ES:DI
; (DEBUG_INFO); answers DX = S444 (a 20h-byte block), CX:BX = DBG_REGS, DI:SI = REGS_COPY.
SRV_DEBUG_INIT:	mov	si, offset SRV_PACKET	;@0400F
	push	ds	;@04012
	mov	ax, offset DEBUG_INFO	;@04013
	push	ax	;@04016
	mov	ax, 8	;@04017
	push	ax	;@0401A
	xor	ax, ax	;@0401B
	push	ax	;@0401D
	push	word ptr [si].RP_DI	;@0401E
	push	word ptr [si].RP_ES	;@04021
	push	word ptr ds:SRV_TASK	;@04024
	call	far ptr _KERNEL_CALL_14	;@04028
	add	sp, 0Eh	;@0402D
	les	ax, dword ptr ds:DEBUG_INFO_REGS	;@04030
	mov	word ptr ds:REGS_TARGET, ax	;@04034
	mov	word ptr ds:REGS_TARGET+2, es	;@04037
	mov	word ptr ds:SRV_PACKET.RP_AX, 0	;@0403B
	mov	word ptr ds:SRV_PACKET.RP_DX, S444	;@04041
	mov	word ptr ds:SRV_PACKET.RP_BX, offset DBG_REGS	;@04047
	mov	word ptr ds:SRV_PACKET.RP_CX, seg S2F4_START	;@0404D
	mov	word ptr ds:SRV_PACKET.RP_SI, offset REGS_COPY	;@04053
	mov	word ptr ds:SRV_PACKET.RP_DI, seg S2F4_START	;@04059
	ret	;@0405F

; SRV_LOAD: function 1101h: the program at the task's ES:DI (CX bytes) loaded for debugging
; with the command tail at SI:0080h (DX bytes) in S434's PSP (LOAD_FOR_DEBUG); AX its answer.
SRV_LOAD:	mov	si, offset SRV_PACKET	;@04060
	push	ds	;@04063
	mov	ax, offset PROG_PATH	;@04064
	push	ax	;@04067
	push	word ptr [si].RP_CX	;@04068
	xor	ax, ax	;@0406B
	push	ax	;@0406D
	push	word ptr [si].RP_DI	;@0406E
	push	word ptr [si].RP_ES	;@04071
	push	word ptr ds:SRV_TASK	;@04074
	call	far ptr _KERNEL_CALL_14	;@04078
	add	sp, 0Eh	;@0407D
	mov	si, offset SRV_PACKET	;@04080
	push	S434	;@04083
	mov	ax, 80h	;@04086
	push	ax	;@04089
	push	word ptr [si].RP_DX	;@0408A
	xor	bx, bx	;@0408D
	push	bx	;@0408F
	push	ax	;@04090
	push	word ptr [si].RP_SI	;@04091
	push	word ptr ds:SRV_TASK	;@04094
	call	far ptr _KERNEL_CALL_14	;@04098
	add	sp, 0Eh	;@0409D
	push	ds	;@040A0
	mov	ax, offset PROG_PATH	;@040A1
	push	ax	;@040A4
	push	cs	;@040A5
	call	LOAD_FOR_DEBUG	;@040A6
	nop	;@040A9
	mov	word ptr ds:SRV_PACKET.RP_AX, ax	;@040AA
	ret	;@040AD

; SRV_ATTACH: function 1102h: the debugger attached to the loaded program (ATTACH_PROGRAM),
; AX its answer, the registers sent to the task (SEND_REG_PACKET).
SRV_ATTACH:	push	cs	;@040AE
	call	ATTACH_PROGRAM	;@040AF
	nop	;@040B2
	mov	word ptr ds:SRV_PACKET.RP_AX, ax	;@040B3
	call	far ptr SEND_REG_PACKET	;@040B6
	ret	;@040BB

; SRV_RUN: function 1103h: the loaded program run to its end (RUN_PROGRAM); AX its exit code.
SRV_RUN:	push	cs	;@040BC
	call	RUN_PROGRAM	;@040BD
	nop	;@040C0
	mov	word ptr ds:SRV_PACKET.RP_AX, ax	;@040C1
	ret	;@040C4

; SRV_TERMINATE: function 1104h: the loaded program ended (TERMINATE_PROGRAM).
SRV_TERMINATE:	push	cs	;@040C5
	call	TERMINATE_PROGRAM	;@040C6
	nop	;@040C9
	ret	;@040CA

; SRV_BP_HOOK: function 1105h: DX:AX = SEGMENT_BREAKPOINTS (M2B), for the task to call.
SRV_BP_HOOK:	mov	word ptr ds:SRV_PACKET.RP_AX, offset SEGMENT_BREAKPOINTS	;@040CB
	mov	word ptr ds:SRV_PACKET.RP_DX, seg SEGMENT_BREAKPOINTS	;@040D1
	ret	;@040D7

; SRV_FAR_CALL: function 1106h: the far routine at DX:CX called with AX; AX its answer.
SRV_FAR_CALL:	mov	ax, word ptr ds:SRV_PACKET.RP_AX	;@040D8
	push	word ptr ds:SRV_PACKET.RP_DX	;@040DB
	push	word ptr ds:SRV_PACKET.RP_CX	;@040DF
	mov	bx, sp	;@040E3
	call	dword ptr ss:[bx]	;@040E5
	add	sp, 4	;@040E8
	mov	word ptr ds:SRV_PACKET.RP_AX, ax	;@040EB
	ret	;@040EE

; SET_COMMAND_TAIL: the string at the far pointer argument made the command tail of the
; loader's PSP (SRV_PSP), at most 7Eh characters, and its two FCBs parsed from it. Not called.
SET_COMMAND_TAIL:	push	bp	;@040EF
	mov	bp, sp	;@040F0
	push	si	;@040F2
	push	di	;@040F3
	push	ds	;@040F4
	mov	es, word ptr ds:SRV_PSP	;@040F5
	mov	di, PSP_TAIL+1	;@040F9
	lds	si, dword ptr [bp+6]	;@040FC
	xor	cx, cx	;@040FF
	cld	;@04101
@@1:	lodsb	;@04102
	or	al, al	;@04103
	je	@@2	;@04105
	stosb	;@04107
	inc	cx	;@04108
	cmp	cx, 7Eh	;@04109
	jl	@@1	;@0410C
@@2:	mov	al, 0Dh	;@0410E
	stosb	;@04110
	mov	byte ptr es:[PSP_TAIL], cl	;@04111
	push	es	;@04116
	pop	ds	;@04117
	mov	si, PSP_TAIL+1	;@04118
	mov	di, PSP_FCB1	;@0411B
	mov	ax, 2901h	;@0411E
	int	21h	;@04121
	mov	di, PSP_FCB2	;@04123
	mov	ax, 2901h	;@04126
	int	21h	;@04129
	pop	ds	;@0412B
	pop	di	;@0412C
	pop	si	;@0412D
	pop	bp	;@0412E
	retf	4	;@0412F

; SAVE_PSP_STACK, RESTORE_PSP_STACK: the loader's PSP_STACK (the SS:SP DOS keeps in its PSP)
; kept in PSP_STACK_SAVE, and put back.
SAVE_PSP_STACK:	mov	es, word ptr ds:SRV_PSP	;@04132
	mov	ax, word ptr es:[PSP_STACK]	;@04136
	mov	word ptr ds:PSP_STACK_SAVE, ax	;@0413A
	mov	ax, word ptr es:[PSP_STACK+2]	;@0413D
	mov	word ptr ds:PSP_STACK_SAVE+2, ax	;@04141
	ret	;@04144
RESTORE_PSP_STACK:	mov	es, word ptr ds:SRV_PSP	;@04145
	mov	ax, word ptr ds:PSP_STACK_SAVE	;@04149
	mov	word ptr es:[PSP_STACK], ax	;@0414C
	mov	ax, word ptr ds:PSP_STACK_SAVE+2	;@04150
	mov	word ptr es:[PSP_STACK+2], ax	;@04153
	ret	;@04157

; LOAD_FOR_DEBUG: the program at the far pointer argument loaded, not run (DOS EXEC AX=4B01h),
; with S434 the current PSP (its command tail and FCBs); before DOS 2.10 S434's PSP_STACK is
; set by hand. AX 0, or -2 (file not found), -4 (no memory), -6 (any other error).
; The words it keeps over the EXEC and copies into S434 are DS:PSP_STACK, as if DS were a PSP:
; DS is the server data here, so they are bytes of SRV_PACKET (RP_DI in TLINKX, RP_20 and RP_IP
; in BCCX), and S434 gets them as its PSP_STACK.
LOAD_FOR_DEBUG:	push	bp	;@04158
	mov	bp, sp	;@04159
	push	si	;@0415B
	push	di	;@0415C
	mov	ah, 51h	;@0415D
	int	21h	;@0415F
	mov	word ptr ds:PREV_PSP, bx	;@04161
	mov	bx, S434	;@04165
	mov	ah, 50h	;@04168
	int	21h	;@0416A
	mov	bx, offset EXEC_BLOCK	;@0416C
	push	ds	;@0416F
	pop	es	;@04170
	mov	di, bx	;@04171
	mov	dx, S434	;@04173
	cld	;@04176
	mov	ax, word ptr ds:SRV_ENVSEG	;@04177
	stosw	;@0417A
	mov	ax, PSP_TAIL	;@0417B
	stosw	;@0417E
	mov	ax, dx	;@0417F
	stosw	;@04181
	mov	ax, PSP_FCB1	;@04182
	stosw	;@04185
	mov	ax, dx	;@04186
	stosw	;@04188
	mov	ax, PSP_FCB2	;@04189
	stosw	;@0418C
	mov	ax, dx	;@0418D
	stosw	;@0418F
	push	word ptr ds:[PSP_STACK]	;@04190
	push	word ptr ds:[PSP_STACK+2]	;@04194
	mov	word ptr ds:LOADER_SP, sp	;@04198
	mov	word ptr ds:LOADER_SS, ss	;@0419C
	mov	sp, offset EXEC_STACK_TOP	;@041A0
	lds	dx, dword ptr [bp+6]	;@041A3
	mov	ax, 4B01h	;@041A6
	int	21h	;@041A9
	mov	dx, seg S2F4_START	;@041AB
	mov	ds, dx	;@041AE
	cli	;@041B0
	mov	ss, word ptr ds:LOADER_SS	;@041B1
	mov	sp, word ptr ds:LOADER_SP	;@041B5
	sti	;@041B9
	pushf	;@041BA
	push	ax	;@041BB
	mov	ah, 30h	;@041BC
	int	21h	;@041BE
	xchg	al, ah	;@041C0
	cmp	ax, 20Ah	;@041C2
	jge	@@1	;@041C5
	mov	ax, S434	;@041C7
	mov	es, ax	;@041CA
	mov	ax, word ptr ds:[PSP_STACK]	;@041CC
	mov	word ptr es:[PSP_STACK], ax	;@041CF
	mov	ax, word ptr ds:[PSP_STACK+2]	;@041D3
	mov	word ptr es:[PSP_STACK+2], ax	;@041D6
@@1:	pop	ax	;@041DA
	popf	;@041DB
	pop	word ptr ds:[PSP_STACK+2]	;@041DC
	pop	word ptr ds:[PSP_STACK]	;@041E0
	jb	@@2	;@041E4
	add	word ptr ds:PROG_STACK, 2	;@041E6
	call	SAVE_PSP_STACK	;@041EB
	mov	ax, 0	;@041EE
	jmp	short @@3	;@041F1
@@2:	xchg	dx, ax	;@041F3
	mov	ax, -2	;@041F4
	cmp	dl, 2	;@041F7
	je	@@3	;@041FA
	mov	al, 0FCh	;@041FC
	cmp	dl, 8	;@041FE
	je	@@3	;@04201
	mov	al, 0FAh	;@04203
@@3:	pop	di	;@04205
	pop	si	;@04206
	pop	bp	;@04207
	retf	4	;@04208

; RUN_PROGRAM: the loaded program started on its own stack, its PSP's terminate address
; PROGRAM_ENDED, which comes back with the exit code (AH=4Dh).
RUN_PROGRAM:	push	bp	;@0420B
	mov	bp, sp	;@0420C
	push	si	;@0420E
	push	di	;@0420F
	mov	ah, 51h	;@04210
	int	21h	;@04212
	call	RESTORE_PSP_STACK	;@04214
	mov	word ptr ds:LOADER_SS, ss	;@04217
	mov	word ptr ds:LOADER_SP, sp	;@0421B
	cli	;@0421F
	mov	ss, word ptr ds:PROG_STACK+2	;@04220
	mov	sp, word ptr ds:PROG_STACK	;@04224
	sti	;@04228
	les	ax, dword ptr ds:PROG_START	;@04229
	push	es	;@0422D
	push	ax	;@0422E
	mov	ds, bx	;@0422F
	mov	es, bx	;@04231
	mov	word ptr ds:[PSP_TERMINATE], offset PROGRAM_ENDED	;@04233
	mov	word ptr ds:[PSP_TERMINATE+2], cs	;@04239
	retf	;@0423D
PROGRAM_ENDED:	mov	ax, seg S2F4_START	;@0423E
	mov	ds, ax	;@04241
	cli	;@04243
	mov	ss, word ptr ds:LOADER_SS	;@04244
	mov	sp, word ptr ds:LOADER_SP	;@04248
	sti	;@0424C
	mov	bx, word ptr ds:SRV_PSP	;@0424D
	mov	ah, 50h	;@04251
	int	21h	;@04253
	mov	ah, 4Dh	;@04255
	int	21h	;@04257
	pop	di	;@04259
	pop	si	;@0425A
	pop	bp	;@0425B
	retf	;@0425C

; ATTACH_PROGRAM: the loaded program's PSP noted (PROG_PSP), DBG_REGS set to its start
; (through DBG_REGS_PTR), its terminate address PROGRAM_EXITED, and the debugger attached
; (DEBUG_ATTACH); AX its PSP plus 10h, the start of its image.
ATTACH_PROGRAM:	push	bp	;@0425D
	mov	bp, sp	;@0425E
	push	si	;@04260
	push	di	;@04261
	mov	ah, 51h	;@04262
	int	21h	;@04264
	mov	word ptr ds:PROG_PSP, bx	;@04266
	les	di, dword ptr ds:DBG_REGS_PTR	;@0426A
	cld	;@0426E
	xor	ax, ax	;@0426F
	mov	cx, 7	;@04271
	rep stosw	;@04274
	mov	ax, bx	;@04276
	stosw	;@04278
	stosw	;@04279
	mov	ax, word ptr ds:PROG_START	;@0427A
	stosw	;@0427D
	mov	ax, word ptr ds:PROG_START+2	;@0427E
	stosw	;@04281
	pushf	;@04282
	pop	ax	;@04283
	stosw	;@04284
	mov	ax, word ptr ds:PROG_STACK	;@04285
	stosw	;@04288
	mov	ax, word ptr ds:PROG_STACK+2	;@04289
	stosw	;@0428C
	mov	es, bx	;@0428D
	mov	word ptr es:[PSP_TERMINATE], offset PROGRAM_EXITED	;@0428F
	mov	word ptr es:[PSP_TERMINATE+2], cs	;@04296
	push	bx	;@0429B
	call	far ptr DEBUG_ATTACH	;@0429C
	mov	bx, word ptr ds:SRV_PSP	;@042A1
	mov	ah, 50h	;@042A5
	int	21h	;@042A7
	mov	word ptr ds:PROG_STATE, 2	;@042A9
	mov	ax, word ptr ds:PROG_PSP	;@042AF
	add	ax, 10h	;@042B2
	pop	di	;@042B5
	pop	si	;@042B6
	pop	bp	;@042B7
	retf	;@042B8

; PROGRAM_EXITED: the debugged program ended by itself: back to the debugger with its exit
; code. SP comes from the word at EXEC_STACK_TOP (REGS_TARGET's offset), not EXEC_STACK_TOP
; itself: Borland's slip, which leaves SP wherever the task's address points.
PROGRAM_EXITED:	mov	ax, seg S2F4_START	;@042B9
	mov	ds, ax	;@042BC
	cli	;@042BE
	mov	ss, ax	;@042BF
	mov	sp, word ptr ds:EXEC_STACK_TOP	;@042C1
	sti	;@042C5
	mov	bx, word ptr ds:SRV_PSP	;@042C6
	mov	ah, 50h	;@042CA
	int	21h	;@042CC
	mov	ah, 4Dh	;@042CE
	int	21h	;@042D0
	push	ax	;@042D2
	xor	ax, ax	;@042D3
	mov	word ptr ds:PROG_PSP, ax	;@042D5
	call	far ptr RETURN_TO_DEBUGGER	;@042D8

; TERMINATE_PROGRAM: the debugged program (PROG_PSP) ended through DOS (AX=4C00h) with
; its terminate address PROGRAM_KILLED, then the registers passed to the task
; (REQUEST_REGISTERS); PROG_STATE 3.
TERMINATE_PROGRAM:	push	bp	;@042DD
	mov	bp, sp	;@042DE
	push	si	;@042E0
	push	di	;@042E1
	mov	bx, word ptr ds:PROG_PSP	;@042E2
	or	bx, bx	;@042E6
	je	TERMINATE_DONE	;@042E8
	call	RESTORE_PSP_STACK	;@042EA
	push	bp	;@042ED
	mov	word ptr ds:LOADER_SS, ss	;@042EE
	mov	word ptr ds:LOADER_SP, sp	;@042F2
	mov	es, bx	;@042F6
	mov	word ptr es:[PSP_TERMINATE], offset PROGRAM_KILLED	;@042F8
	mov	word ptr es:[PSP_TERMINATE+2], cs	;@042FF
	mov	ah, 50h	;@04304
	int	21h	;@04306
	mov	ax, 4C00h	;@04308
	int	21h	;@0430B
PROGRAM_KILLED:	mov	ax, seg S2F4_START	;@0430D
	mov	ds, ax	;@04310
	cli	;@04312
	mov	ss, word ptr ds:LOADER_SS	;@04313
	mov	sp, word ptr ds:LOADER_SP	;@04317
	sti	;@0431B
	mov	bx, word ptr ds:SRV_PSP	;@0431C
	mov	ah, 50h	;@04320
	int	21h	;@04322
	pop	bp	;@04324
	call	far ptr REQUEST_REGISTERS	;@04325
	xor	ax, ax	;@0432A
	mov	word ptr ds:PROG_PSP, ax	;@0432C
TERMINATE_DONE	label	near
	mov	word ptr ds:PROG_STATE, 3	;@0432F
	pop	di	;@04335
	pop	si	;@04336
	pop	bp	;@04337
	retf	;@04338
	db	0, 0, 0, 0, 0, 0, 0	; (to S434's paragraph)	;@04339
S400	ends

S6FE	segment byte public 'CODE'
	assume	cs:S6FE
; the second entry of SERVER_TABLE (M2B)
	dw	1100h, 1106h, offset SERVER_DISPATCH	;@06FE8
	dw	S400
S6FE	ends
	end
