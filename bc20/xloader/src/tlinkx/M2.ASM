	.286p
	locals
	public	_FILL_KERNEL_PARAMS
	public	KERNEL_REQUEST
	extrn	S2F4_START:byte
	extrn	SERVER_TABLE:byte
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

S3E6	segment para public 'CODE'
	assume	cs:S3E6

; SAVE_REGS_TO_PACKET, LOAD_REGS_FROM_PACKET: MAIN.C's our_task_regs copied to the REQ_PACKET
; at ES:DI, and back.
SAVE_REGS_TO_PACKET:	mov	si, offset DGROUP:_our_task_regs	;@03E60
	push	ds	;@03E63
	mov	ax, DGROUP	;@03E64
	mov	ds, ax	;@03E67
	mov	ax, word ptr [si+T_AX]	;@03E69
	mov	word ptr es:[di+RP_AX], ax	;@03E6C
	mov	ax, word ptr [si+T_BX]	;@03E6F
	mov	word ptr es:[di+RP_BX], ax	;@03E72
	mov	ax, word ptr [si+T_CX]	;@03E76
	mov	word ptr es:[di+RP_CX], ax	;@03E79
	mov	ax, word ptr [si+T_DX]	;@03E7D
	mov	word ptr es:[di+RP_DX], ax	;@03E80
	mov	ax, word ptr [si+T_SI]	;@03E84
	mov	word ptr es:[di+RP_SI], ax	;@03E87
	mov	ax, word ptr [si+T_DI]	;@03E8B
	mov	word ptr es:[di+RP_DI], ax	;@03E8E
	mov	ax, word ptr [si+T_SP]	;@03E92
	mov	word ptr es:[di+RP_SP], ax	;@03E95
	mov	ax, word ptr [si+T_BP]	;@03E99
	mov	word ptr es:[di+RP_BP], ax	;@03E9C
	mov	ax, word ptr [si+T_IP]	;@03EA0
	mov	word ptr es:[di+RP_IP], ax	;@03EA3
	mov	ax, word ptr [si+T_CS]	;@03EA7
	mov	word ptr es:[di+RP_CS], ax	;@03EAA
	mov	ax, word ptr [si+T_SS]	;@03EAE
	mov	word ptr es:[di+RP_SS], ax	;@03EB1
	mov	ax, word ptr [si+T_DS]	;@03EB5
	mov	word ptr es:[di+RP_DS], ax	;@03EB8
	mov	ax, word ptr [si+T_ES]	;@03EBC
	mov	word ptr es:[di+RP_ES], ax	;@03EBF
	pop	ds	;@03EC3
	ret	;@03EC4
LOAD_REGS_FROM_PACKET:	mov	si, offset DGROUP:_our_task_regs	;@03EC5
	push	ds	;@03EC8
	mov	ax, DGROUP	;@03EC9
	mov	ds, ax	;@03ECC
	mov	ax, word ptr es:[di+RP_AX]	;@03ECE
	mov	word ptr [si+T_AX], ax	;@03ED1
	mov	ax, word ptr es:[di+RP_BX]	;@03ED4
	mov	word ptr [si+T_BX], ax	;@03ED8
	mov	ax, word ptr es:[di+RP_CX]	;@03EDB
	mov	word ptr [si+T_CX], ax	;@03EDF
	mov	ax, word ptr es:[di+RP_DX]	;@03EE2
	mov	word ptr [si+T_DX], ax	;@03EE6
	mov	ax, word ptr es:[di+RP_SI]	;@03EE9
	mov	word ptr [si+T_SI], ax	;@03EED
	mov	ax, word ptr es:[di+RP_DI]	;@03EF0
	mov	word ptr [si+T_DI], ax	;@03EF4
	mov	ax, word ptr es:[di+RP_SP]	;@03EF7
	mov	word ptr [si+T_SP], ax	;@03EFB
	mov	ax, word ptr es:[di+RP_BP]	;@03EFE
	mov	word ptr [si+T_BP], ax	;@03F02
	mov	ax, word ptr es:[di+RP_IP]	;@03F05
	mov	word ptr [si+T_IP], ax	;@03F09
	mov	ax, word ptr es:[di+RP_CS]	;@03F0C
	mov	word ptr [si+T_CS], ax	;@03F10
	mov	ax, word ptr es:[di+RP_SS]	;@03F13
	mov	word ptr [si+T_SS], ax	;@03F17
	mov	ax, word ptr es:[di+RP_DS]	;@03F1A
	mov	word ptr [si+T_DS], ax	;@03F1E
	mov	ax, word ptr es:[di+RP_ES]	;@03F21
	mov	word ptr [si+T_ES], ax	;@03F25
	pop	ds	;@03F28
	ret	;@03F29

; _FILL_KERNEL_PARAMS: a server function (the task's BX) run: the server's parameters (SRV_TASK..
; SRV_ENVSEG) set from the loader's, the task's registers put in SRV_PACKET, the function found
; in SERVER_TABLE and called with DS = S2F4, SI = SRV_PACKET; 1 when there is none. Function
; FFFFh is the task's answer to a KERNEL_REQUEST: the server routine's stack is put back and it
; goes on.
	assume	ds:DGROUP
_FILL_KERNEL_PARAMS:	push	ds	;@03F2A
	mov	bx, seg S2F4_START	;@03F2B
	mov	es, bx	;@03F2E
	mov	ax, word ptr DGROUP:_frame_size	;@03F30
	mov	word ptr es:SRV_FRAME_SIZE, ax	;@03F33
	mov	ax, word ptr DGROUP:_task	;@03F37
	mov	word ptr es:SRV_TASK, ax	;@03F3A
	mov	ax, word ptr DGROUP:__psp	;@03F3E
	mov	word ptr es:SRV_PSP, ax	;@03F41
	mov	ax, word ptr DGROUP:__envseg	;@03F45
	mov	word ptr es:SRV_ENVSEG, ax	;@03F48
	mov	ds, bx	;@03F4C
	assume	ds:nothing
	mov	si, offset DGROUP:_our_task_regs	;@03F4E
	mov	ax, DGROUP	;@03F51
	mov	es, ax	;@03F54
	mov	bx, word ptr es:[si+T_BX]	;@03F56
	cmp	bx, -1	;@03F5A
	je	@@5	;@03F5D
	mov	word ptr ds:SERVER_BP, bp	;@03F5F
	mov	word ptr ds:SERVER_SP, sp	;@03F63
	mov	di, offset SRV_PACKET	;@03F67
	push	ds	;@03F6A
	pop	es	;@03F6B
	call	SAVE_REGS_TO_PACKET	;@03F6C
	mov	dx, SERVER_TABLE_SIZE	;@03F6F
	and	dx, dx	;@03F72
	je	@@3	;@03F74
	mov	ax, seg SERVER_TABLE	;@03F76
	mov	es, ax	;@03F79
	xor	di, di	;@03F7B
@@1:	cmp	bx, word ptr es:[di+SE_FIRST]	;@03F7D
	jb	@@2	;@03F80
	cmp	bx, word ptr es:[di+SE_LAST]	;@03F82
	jbe	@@4	;@03F86
@@2:	add	di, SE_SIZE	;@03F88
	cmp	di, dx	;@03F8B
	jb	@@1	;@03F8D
@@3:	mov	ax, 1	;@03F8F
	pop	ds	;@03F92
	retf	;@03F93
@@4:	mov	si, offset SRV_PACKET	;@03F94
	sub	bx, word ptr es:[di+SE_FIRST]	;@03F97
	call	dword ptr es:[di+SE_ROUTINE]	;@03F9A
	mov	di, offset SRV_PACKET	;@03F9E
	push	ds	;@03FA1
	pop	es	;@03FA2
	call	LOAD_REGS_FROM_PACKET	;@03FA3
	xor	ax, ax	;@03FA6
	pop	ds	;@03FA8
	retf	;@03FA9
@@5:	mov	di, word ptr ds:SAVED_SP	;@03FAA
	mov	sp, di	;@03FAE
	mov	ax, ss	;@03FB0
	mov	es, ax	;@03FB2
	mov	cx, word ptr ds:SAVED_WORDS	;@03FB4
	mov	si, offset SAVED_STACK	;@03FB8
	rep movsw	;@03FBB
	les	di, dword ptr ds:KREQ_PTR	;@03FBD
	call	SAVE_REGS_TO_PACKET	;@03FC1
	mov	bp, word ptr ds:SAVED_BP	;@03FC4
	mov	di, word ptr ds:KREQ_PTR	;@03FC8
	retf	;@03FCC

; KERNEL_REQUEST: a request (the REQ_PACKET at ES:DI) made of the protected-mode program: the
; packet becomes the task's registers, the server routine's stack is kept in SAVED_STACK, and
; _FILL_KERNEL_PARAMS returns (0) to main, which lets the task run.
KERNEL_REQUEST:	mov	word ptr ds:KREQ_PTR, di	;@03FCD
	mov	word ptr ds:KREQ_PTR+2, es	;@03FD1
	call	LOAD_REGS_FROM_PACKET	;@03FD5
	mov	word ptr ds:SAVED_SP, sp	;@03FD8
	mov	word ptr ds:SAVED_BP, bp	;@03FDC
	mov	si, sp	;@03FE0
	mov	cx, word ptr ds:SERVER_BP	;@03FE2
	add	cx, 6	;@03FE6
	sub	cx, si	;@03FE9
	shr	cx, 1	;@03FEB
	mov	word ptr ds:SAVED_WORDS, cx	;@03FED
	mov	di, offset SAVED_STACK	;@03FF1
	push	ds	;@03FF4
	push	ss	;@03FF5
	pop	ds	;@03FF6
	pop	es	;@03FF7
	rep movsw	;@03FF8
	push	es	;@03FFA
	pop	ds	;@03FFB
	mov	sp, word ptr ds:SERVER_SP	;@03FFC
	mov	bp, word ptr ds:SERVER_BP	;@04000
	xor	ax, ax	;@04004
	pop	ds	;@04006
	retf	;@04007
S3E6	ends
	end
