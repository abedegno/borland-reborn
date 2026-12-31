; opts: /T
; library: CWIN
; WINMEM.ASM: the global blocks for ASMMEM.ASM
	EXTRN	GLOBALALLOC:FAR, GLOBALFREE:FAR, GLOBALLOCK:FAR, GLOBALUNLOCK:FAR
	EXTRN	GLOBALHANDLE:FAR, GLOBALSIZE:FAR
	EXTRN	__WinAllocFlag:WORD

GMEM_MOVEABLE	EQU	2

MEM_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:MEM_TEXT
	PUBLIC	GET_TEMP_BLOCK, RLS_TEMP_BLOCK, SIZ_TEMP_BLOCK

; DX:AX = a new locked block of DX:AX bytes, or 0. BX stays below it on the stack.
GET_TEMP_BLOCK	PROC	FAR
	push	bp
	mov	bp, sp
	sub	sp, 2
	mov	[bp-2], ax
	mov	ax, __WinAllocFlag
	or	ax, GMEM_MOVEABLE
	push	ax
	mov	ax, [bp-2]
	push	dx
	push	ax
	call	GLOBALALLOC
	or	ax, ax
	jz	none
	push	ax
	call	GLOBALLOCK
	or	ax, ax
	jnz	none
return:	mov	sp, bp
	pop	bp
	ret
none:	xor	dx, dx			; bug: a block that cannot be locked is not freed
	jmp	short return
GET_TEMP_BLOCK	ENDP

; frees the block that ES:DI is in
RLS_TEMP_BLOCK	PROC	FAR
	push	es
	call	GLOBALHANDLE
	or	ax, ax
	jz	freed
	push	ax
	push	ax
	call	GLOBALUNLOCK
	call	GLOBALFREE
freed:	ret
RLS_TEMP_BLOCK	ENDP

; DX:AX = the size of the block that ES:DI is in
SIZ_TEMP_BLOCK	PROC	FAR
	push	es
	call	GLOBALHANDLE
	or	ax, ax
	jz	unknown
	push	ax
	call	GLOBALSIZE
	ret
unknown: xor	dx, dx
	ret
SIZ_TEMP_BLOCK	ENDP
MEM_TEXT	ENDS
	END
