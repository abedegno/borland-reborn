	.286p
	locals
	public	_FILL_KERNEL_PARAMS
	public	KERNEL_REQUEST
	extrn	S32C_START:byte
	extrn	SERVER_TABLE:byte, SERVER_FUNCTIONS:word
	extrn	SERVER_BP:word, SERVER_SP:word, SRV_TASK:word, SRV_FRAME_SIZE:word, SRV_PSP:word
	extrn	SRV_ENVSEG:word, SRV_PACKET:byte, SAVED_STACK:byte, SAVED_SP:word, SAVED_BP:word
	extrn	SAVED_WORDS:word, KREQ_PTR:dword
	extrn	_our_task_regs:byte, _frame_size:word, _task:word	; MAIN.C
	extrn	__psp:word, __envseg:word	; C0

_DATA	segment byte public 'DATA'
_DATA	ends
_BSS	segment word public 'BSS'
_BSS	ends
DGROUP	group	_DATA, _BSS

; MAIN.C's our_task_regs (struct task_regs) is the task's state as KERNEL_CALL_14 reads it,
; laid out as an 80286 TSS (MAIN.C names 0Eh ip and 24h cs; its "ax" at 18h is BX here).
T_IP	equ	0Eh
T_AX	equ	12h
T_CX	equ	14h
T_DX	equ	16h
T_BX	equ	18h
T_SP	equ	1Ah
T_BP	equ	1Ch
T_SI	equ	1Eh
T_DI	equ	20h
T_ES	equ	22h
T_CS	equ	24h
T_SS	equ	26h
T_DS	equ	28h
; M2B's REQ_PACKET (SRV_PACKET, and the request at ES:DI): eight four-byte register slots, then
; the segment registers
RP_AX	equ	0
RP_BX	equ	4
RP_CX	equ	8
RP_DX	equ	0Ch
RP_SP	equ	10h
RP_BP	equ	14h
RP_SI	equ	18h
RP_DI	equ	1Ch
RP_IP	equ	22h
RP_CS	equ	26h
RP_DS	equ	28h
RP_SS	equ	2Ah
RP_ES	equ	2Ch
; SERVER_TABLE's entries (M2B, M3): the first and last function and the far routine for them
SE_FIRST	equ	0
SE_LAST	equ	2
SE_ROUTINE	equ	4
SE_SIZE	equ	8
SERVER_TABLE_SIZE	equ	2*SE_SIZE	; its two entries

S41D	segment byte public 'CODE'
	assume	cs:S41D

; SAVE_REGS_TO_PACKET, LOAD_REGS_FROM_PACKET: MAIN.C's our_task_regs copied to the REQ_PACKET
; at ES:DI, and back.
SAVE_REGS_TO_PACKET:	mov	si, offset DGROUP:_our_task_regs	;@041DC
	push	ds	;@041DF
	mov	ax, DGROUP	;@041E0
	mov	ds, ax	;@041E3
	mov	ax, word ptr [si+T_AX]	;@041E5
	mov	word ptr es:[di+RP_AX], ax	;@041E8
	mov	ax, word ptr [si+T_BX]	;@041EB
	mov	word ptr es:[di+RP_BX], ax	;@041EE
	mov	ax, word ptr [si+T_CX]	;@041F2
	mov	word ptr es:[di+RP_CX], ax	;@041F5
	mov	ax, word ptr [si+T_DX]	;@041F9
	mov	word ptr es:[di+RP_DX], ax	;@041FC
	mov	ax, word ptr [si+T_SI]	;@04200
	mov	word ptr es:[di+RP_SI], ax	;@04203
	mov	ax, word ptr [si+T_DI]	;@04207
	mov	word ptr es:[di+RP_DI], ax	;@0420A
	mov	ax, word ptr [si+T_SP]	;@0420E
	mov	word ptr es:[di+RP_SP], ax	;@04211
	mov	ax, word ptr [si+T_BP]	;@04215
	mov	word ptr es:[di+RP_BP], ax	;@04218
	mov	ax, word ptr [si+T_IP]	;@0421C
	mov	word ptr es:[di+RP_IP], ax	;@0421F
	mov	ax, word ptr [si+T_CS]	;@04223
	mov	word ptr es:[di+RP_CS], ax	;@04226
	mov	ax, word ptr [si+T_SS]	;@0422A
	mov	word ptr es:[di+RP_SS], ax	;@0422D
	mov	ax, word ptr [si+T_DS]	;@04231
	mov	word ptr es:[di+RP_DS], ax	;@04234
	mov	ax, word ptr [si+T_ES]	;@04238
	mov	word ptr es:[di+RP_ES], ax	;@0423B
	pop	ds	;@0423F
	ret	;@04240
LOAD_REGS_FROM_PACKET:	mov	si, offset DGROUP:_our_task_regs	;@04241
	push	ds	;@04244
	mov	ax, DGROUP	;@04245
	mov	ds, ax	;@04248
	mov	ax, word ptr es:[di+RP_AX]	;@0424A
	mov	word ptr [si+T_AX], ax	;@0424D
	mov	ax, word ptr es:[di+RP_BX]	;@04250
	mov	word ptr [si+T_BX], ax	;@04254
	mov	ax, word ptr es:[di+RP_CX]	;@04257
	mov	word ptr [si+T_CX], ax	;@0425B
	mov	ax, word ptr es:[di+RP_DX]	;@0425E
	mov	word ptr [si+T_DX], ax	;@04262
	mov	ax, word ptr es:[di+RP_SI]	;@04265
	mov	word ptr [si+T_SI], ax	;@04269
	mov	ax, word ptr es:[di+RP_DI]	;@0426C
	mov	word ptr [si+T_DI], ax	;@04270
	mov	ax, word ptr es:[di+RP_SP]	;@04273
	mov	word ptr [si+T_SP], ax	;@04277
	mov	ax, word ptr es:[di+RP_BP]	;@0427A
	mov	word ptr [si+T_BP], ax	;@0427E
	mov	ax, word ptr es:[di+RP_IP]	;@04281
	mov	word ptr [si+T_IP], ax	;@04285
	mov	ax, word ptr es:[di+RP_CS]	;@04288
	mov	word ptr [si+T_CS], ax	;@0428C
	mov	ax, word ptr es:[di+RP_SS]	;@0428F
	mov	word ptr [si+T_SS], ax	;@04293
	mov	ax, word ptr es:[di+RP_DS]	;@04296
	mov	word ptr [si+T_DS], ax	;@0429A
	mov	ax, word ptr es:[di+RP_ES]	;@0429D
	mov	word ptr [si+T_ES], ax	;@042A1
	pop	ds	;@042A4
	ret	;@042A5

; _FILL_KERNEL_PARAMS: a server function (the task's BX) run: the server's parameters (SRV_TASK..
; SRV_ENVSEG) set from the loader's, the task's registers put in SRV_PACKET, the function found
; in SERVER_TABLE and called with DS = S2F4, SI = SRV_PACKET; 1 when there is none. Function
; FFFFh is the task's answer to a KERNEL_REQUEST: the server routine's stack is put back and it
; goes on.
	assume	ds:DGROUP
_FILL_KERNEL_PARAMS:	push	ds	;@042A6
	mov	bx, seg S32C_START	;@042A7
	mov	es, bx	;@042AA
	mov	ax, word ptr DGROUP:_frame_size	;@042AC
	mov	word ptr es:SRV_FRAME_SIZE, ax	;@042AF
	mov	ax, word ptr DGROUP:_task	;@042B3
	mov	word ptr es:SRV_TASK, ax	;@042B6
	mov	ax, word ptr DGROUP:__psp	;@042BA
	mov	word ptr es:SRV_PSP, ax	;@042BD
	mov	ax, word ptr DGROUP:__envseg	;@042C1
	mov	word ptr es:SRV_ENVSEG, ax	;@042C4
	mov	ds, bx	;@042C8
	assume	ds:nothing
	mov	si, offset DGROUP:_our_task_regs	;@042CA
	mov	ax, DGROUP	;@042CD
	mov	es, ax	;@042D0
	mov	bx, word ptr es:[si+T_BX]	;@042D2
	cmp	bx, -1	;@042D6
	je	@@5	;@042D9
	mov	word ptr ds:SERVER_BP, bp	;@042DB
	mov	word ptr ds:SERVER_SP, sp	;@042DF
	mov	di, offset SRV_PACKET	;@042E3
	push	ds	;@042E6
	pop	es	;@042E7
	call	SAVE_REGS_TO_PACKET	;@042E8
	mov	dx, SERVER_TABLE_SIZE	;@042EB
	and	dx, dx	;@042EE
	je	@@3	;@042F0
	mov	ax, seg SERVER_TABLE	;@042F2
	mov	es, ax	;@042F5
	xor	di, di	;@042F7
@@1:	cmp	bx, word ptr es:[di+SE_FIRST]	;@042F9
	jb	@@2	;@042FC
	cmp	bx, word ptr es:[di+SE_LAST]	;@042FE
	jbe	@@4	;@04302
@@2:	add	di, SE_SIZE	;@04304
	cmp	di, dx	;@04307
	jb	@@1	;@04309
@@3:	mov	ax, 1	;@0430B
	pop	ds	;@0430E
	retf	;@0430F
@@4:	mov	si, offset SRV_PACKET	;@04310
	sub	bx, word ptr es:[di+SE_FIRST]	;@04313
	call	dword ptr es:[di+SE_ROUTINE]	;@04316
	mov	di, offset SRV_PACKET	;@0431A
	push	ds	;@0431D
	pop	es	;@0431E
	call	LOAD_REGS_FROM_PACKET	;@0431F
	xor	ax, ax	;@04322
	pop	ds	;@04324
	retf	;@04325
@@5:	mov	di, word ptr ds:SAVED_SP	;@04326
	mov	sp, di	;@0432A
	mov	ax, ss	;@0432C
	mov	es, ax	;@0432E
	mov	cx, word ptr ds:SAVED_WORDS	;@04330
	mov	si, offset SAVED_STACK	;@04334
	rep movsw	;@04337
	les	di, dword ptr ds:KREQ_PTR	;@04339
	call	SAVE_REGS_TO_PACKET	;@0433D
	mov	bp, word ptr ds:SAVED_BP	;@04340
	mov	di, word ptr ds:KREQ_PTR	;@04344
	retf	;@04348

; KERNEL_REQUEST: a request (the REQ_PACKET at ES:DI) made of the protected-mode program: the
; packet becomes the task's registers, the server routine's stack is kept in SAVED_STACK, and
; _FILL_KERNEL_PARAMS returns (0) to main, which lets the task run.
KERNEL_REQUEST:	mov	word ptr ds:KREQ_PTR, di	;@04349
	mov	word ptr ds:KREQ_PTR+2, es	;@0434D
	call	LOAD_REGS_FROM_PACKET	;@04351
	mov	word ptr ds:SAVED_SP, sp	;@04354
	mov	word ptr ds:SAVED_BP, bp	;@04358
	mov	si, sp	;@0435C
	mov	cx, word ptr ds:SERVER_BP	;@0435E
	add	cx, 6	;@04362
	sub	cx, si	;@04365
	shr	cx, 1	;@04367
	mov	word ptr ds:SAVED_WORDS, cx	;@04369
	mov	di, offset SAVED_STACK	;@0436D
	push	ds	;@04370
	push	ss	;@04371
	pop	ds	;@04372
	pop	es	;@04373
	rep movsw	;@04374
	push	es	;@04376
	pop	ds	;@04377
	mov	sp, word ptr ds:SERVER_SP	;@04378
	mov	bp, word ptr ds:SERVER_BP	;@0437C
	xor	ax, ax	;@04380
	pop	ds	;@04382
	retf	;@04383

; SERVER_DISPATCH: server functions 1100h..1106h (BX = the function less 1100h), through
; SERVER_FUNCTIONS; the functions are still bytes, in M3. SERVER_TABLE reaches this as
; S438:0004 (M3).
SERVER_DISPATCH:	shl	bx, 1	;@04384
	call	word ptr ds:SERVER_FUNCTIONS[bx]	;@04386
	retf	;@0438A
	db	0BEh	;@0438B
S41D	ends
	end
