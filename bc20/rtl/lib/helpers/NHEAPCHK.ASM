; opts: /T
; heapcheck, heapchecknode, heapfillfree, heapcheckfree, heapwalk: checks of the near heap that
; NEARHEAP keeps.
IFDEF TC101
PARA_CODE	equ	1
ENDIF
	INCLUDE	CODERULE.ASI

; a block, as in NEARHEAP
BLOCK_SIZE	EQU	0		; with the header; bit 0: in use
BLOCK_PREV	EQU	2
FREE_NEXT	EQU	6
USED		EQU	1
HEADER		EQU	4
SMALLEST	EQU	8

; results, as in alloc.h
HEAPEMPTY	EQU	1
HEAPOK		EQU	2
FREEENTRY	EQU	3
USEDENTRY	EQU	4
HEAPEND		EQU	5
HEAPCORRUPT	EQU	-1
BADNODE		EQU	-2
BADVALUE	EQU	-3

; struct heapinfo
HI_PTR		EQU	0
HI_SIZE		EQU	2
HI_IN_USE	EQU	4

IF LDATA EQ 0		; with far data malloc is farmalloc, and the module is empty

dPtrExt@	_first, __CDECL__
dPtrExt@	_last, __CDECL__
dPtrExt@	_rover, __CDECL__

; si = the block above bx
NextBlock	MACRO
	mov	si, [bx+BLOCK_SIZE]
	and	si, NOT USED
	add	si, bx
	ENDM

Code_Seg@
IFNDEF TC101
	ASSUME	DS:DGROUP
ENDIF

; heapcheck(): walks all blocks, then the ring of free ones, and compares the free bytes
PubProc@	heapcheck, __CDECL__
	push	si
	push	di
	push	bx
	push	cx
	push	dx
	mov	bx, _first@
	or	bx, bx
	jz	@@empty
	NextBlock
	xor	cx, cx			; free bytes by walking the blocks
	mov	dx, cx			; and by walking the ring
@@block:
	test	BYTE PTR [bx+BLOCK_SIZE], USED
	jnz	@@used
	add	cx, [bx+BLOCK_SIZE]
	cmp	bx, _last@
	je	@@ring
	test	BYTE PTR [si+BLOCK_SIZE], USED
	jz	@@corrupt		; two free blocks side by side
@@used:
	cmp	bx, _last@
	je	@@ring
	cmp	si, bx
	jbe	@@corrupt
	cmp	WORD PTR [bx+BLOCK_SIZE], SMALLEST
	jb	@@corrupt
	cmp	si, _first@
	jbe	@@corrupt
	cmp	si, _last@
	ja	@@corrupt
	cmp	[si+BLOCK_PREV], bx
	jne	@@corrupt
	mov	bx, si
	NextBlock
	jmp	SHORT @@block

@@ring:
	mov	bx, _rover@
	or	bx, bx
	jz	@@compare
@@free:
	mov	ax, [bx+BLOCK_SIZE]
	test	al, USED
	jnz	@@corrupt
	add	dx, ax
	cmp	bx, _first@
	jb	@@corrupt
	cmp	bx, _last@
	jae	@@corrupt
	mov	si, [bx+FREE_NEXT]
	cmp	si, _rover@
	je	@@compare
	cmp	si, bx
	je	@@corrupt
	mov	bx, si
	jmp	SHORT @@free

@@empty:
	mov	ax, HEAPEMPTY
	jmp	SHORT @@done
@@compare:
	cmp	dx, cx
	jne	@@corrupt
	mov	ax, HEAPOK
	jmp	SHORT @@done
@@corrupt:
	mov	ax, HEAPCORRUPT
@@done:
	pop	dx
	pop	cx
	pop	bx
	pop	di
	pop	si
	ret
EndProc@	heapcheck, __CDECL__

; heapchecknode(node): walks the blocks up to this one, and tells whether it is free or used
; bug: a heap that was never used gives BADNODE, not HEAPEMPTY.
PubProc@	heapchecknode, __CDECL__
	push	si
	push	di
	push	bp
	mov	bp, sp
	mov	ax, [bp+6+cPtrSize]
	sub	ax, HEADER
	mov	bx, _first@
	or	bx, bx
	jz	@@badNode
	NextBlock
@@nodeBlock:
	cmp	bx, ax
	je	@@found
	test	BYTE PTR [bx+BLOCK_SIZE], USED
	jnz	@@nodeUsed
	cmp	bx, _last@
	je	@@badNode
	test	BYTE PTR [si+BLOCK_SIZE], USED
	jz	@@nodeCorrupt
@@nodeUsed:
	cmp	bx, _last@
	je	@@badNode
	cmp	si, bx
	jbe	@@nodeCorrupt
	cmp	WORD PTR [bx+BLOCK_SIZE], SMALLEST
	jb	@@nodeCorrupt
	cmp	si, _first@
	jbe	@@nodeCorrupt
	cmp	si, _last@
	ja	@@nodeCorrupt
	cmp	si, bx			; match: a second time
	jbe	@@nodeCorrupt
	cmp	[si+BLOCK_PREV], bx
	jne	@@nodeCorrupt
	mov	bx, si
	NextBlock
	jmp	SHORT @@nodeBlock
@@nodeCorrupt:
	mov	ax, HEAPCORRUPT
	jmp	SHORT @@nodeDone
@@badNode:
	mov	ax, BADNODE
	jmp	SHORT @@nodeDone
@@found:
	test	BYTE PTR [bx+BLOCK_SIZE], USED
	jnz	@@foundUsed
	mov	ax, FREEENTRY
	jmp	SHORT @@nodeDone
@@foundUsed:
	mov	ax, USEDENTRY
@@nodeDone:
	pop	bp
	pop	di
	pop	si
	ret
EndProc@	heapchecknode, __CDECL__

; heapfillfree(value): fills the free blocks behind their headers
PubProc@	heapfillfree, __CDECL__
	push	bp
	mov	bp, sp
	mov	ax, [bp+2+cPtrSize]
	push	si
	push	di
	cmp	_first@, 0
	je	@@fillEmpty
	mov	bx, _rover@
	or	bx, bx
	jz	@@fillOk
	cld
@@fill:
	mov	cx, [bx+BLOCK_SIZE]
	sub	cx, SMALLEST
	shr	cx, 1
	lea	di, [bx+SMALLEST]
	rep stosw			; bug: trusts ES to be DS
	mov	cx, [bx+FREE_NEXT]
	cmp	cx, _rover@
	je	@@fillOk
	cmp	bx, cx
	je	@@fillCorrupt
	or	cx, cx
	jz	@@fillCorrupt
	mov	bx, cx
	jmp	SHORT @@fill
@@fillOk:
	mov	ax, HEAPOK
	jmp	SHORT @@fillDone
@@fillEmpty:
	mov	ax, HEAPEMPTY
	jmp	SHORT @@fillDone
@@fillCorrupt:
	mov	ax, HEAPCORRUPT
@@fillDone:
	pop	di
	pop	si
	pop	bp
	ret
EndProc@	heapfillfree, __CDECL__

; heapcheckfree(value): are the free blocks still filled with the value?
PubProc@	heapcheckfree, __CDECL__
	push	bp
	mov	bp, sp
	mov	ax, [bp+2+cPtrSize]
	push	si
	push	di
	cmp	_first@, 0
	je	@@checkEmpty
	mov	bx, _rover@
	or	bx, bx
	jz	@@checkOk
	cld
@@check:
	mov	cx, [bx+BLOCK_SIZE]
	sub	cx, SMALLEST
	shr	cx, 1
	lea	di, [bx+SMALLEST]
	repe scasw			; bug: trusts ES to be DS
	jne	@@badValue
	mov	cx, [bx+FREE_NEXT]
	cmp	cx, _rover@
	je	@@checkOk
	cmp	bx, cx
	je	@@checkCorrupt
	or	cx, cx
	jz	@@checkCorrupt
	mov	bx, cx
	jmp	SHORT @@check
@@checkOk:
	mov	ax, HEAPOK
	jmp	SHORT @@checkDone
@@checkEmpty:
	mov	ax, HEAPEMPTY
	jmp	SHORT @@checkDone
@@badValue:
	mov	ax, BADVALUE		; bug: a jump is missing, so the caller gets HEAPCORRUPT
@@checkCorrupt:
	mov	ax, HEAPCORRUPT
@@checkDone:
	pop	di
	pop	si
	pop	bp
	ret
EndProc@	heapcheckfree, __CDECL__

; heapwalk(info): fills in info for the block after the one it holds, or the first
PubProc@	heapwalk, __CDECL__
	push	bp
	push	si
	mov	bp, sp
	mov	bx, [bp+4+cPtrSize]
	mov	si, [bx+HI_PTR]
	or	si, si
	jz	@@walkFirst
	sub	si, HEADER
	cmp	si, _last@
	je	@@walkEnd
	add	si, [si+BLOCK_SIZE]
	and	si, NOT USED
	jmp	SHORT @@walkBlock
@@walkFirst:
	mov	si, _first@
	or	si, si
	jz	@@walkEmpty
@@walkBlock:
	mov	[bx+HI_PTR], si
	add	WORD PTR [bx+HI_PTR], HEADER
	mov	ax, [si+BLOCK_SIZE]
	and	ax, NOT USED
	mov	[bx+HI_SIZE], ax
	mov	ax, [si+BLOCK_SIZE]
	and	ax, USED
	mov	[bx+HI_IN_USE], ax
	mov	ax, HEAPOK
	jmp	SHORT @@walkDone
@@walkEmpty:
	mov	ax, HEAPEMPTY
	jmp	SHORT @@walkDone
@@walkEnd:
	mov	ax, HEAPEND
@@walkDone:
	pop	si
	pop	bp
	ret
EndProc@	heapwalk, __CDECL__
Code_EndS@

ELSE
IFNDEF TC101

Code_Seg@
Code_EndS@
Data_Seg@
Data_EndS@

ENDIF
ENDIF
	END
