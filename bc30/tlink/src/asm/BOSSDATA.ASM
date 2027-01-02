; /* in 3.0: 64 at 0C91, with tables in the code */
; /* opts in 3.0: /ml */
; BOSSDATA.ASM: only the IDE has it. The DOS extender, BOSS, keeps some segments of a program in blocks of its own: this
; finds the block of a segment and gives it to the heap library, so that the program can change its size or lock it as it
; does with other blocks. It stands behind YOMCLNT.ASM in the same segment, and CODE_ALIAS there is its way to write here.
		.286p
		locals

BOSS_SERVICE	equ	0FB42h
BOSS_LOAD	equ	19h		; brings segment CX into memory, DX = 0: done
BOSS_FIND_BLOCK	equ	1Eh		; ES:BX = the block of segment CX, DX = 0: found
BOSS_NEW_BLOCK	equ	2		; what it asks others for: memory for a block

; a block of BOSS
BK_FLAGS	equ	0		; 1: in use, 2: in memory that is not BOSS's, 10h: may be the heap library's
BK_SIZE		equ	2
BK_OWNER	equ	6		; 594Fh: the heap library's
BK_HANDLE	equ	8		; the library's block
BK_WHERE	equ	0Eh
BK_ADDRESS	equ	10h
OWNER_YOM	equ	594Fh		; 'OY'

		extrn	GETCURJOB:far, SETCURJOB:far, YOMDISPATCH:far

DATA_OF_BOSSDATA segment byte public 'FAR_DATA'	; empty
DATA_OF_BOSSDATA ends

YOM_CODE	segment byte public 'CODE'
		assume	cs:YOM_CODE, ds:nothing, es:nothing
		extrn	CODE_ALIAS:word

; Gives the block ES:SI, of segment AX, to the heap library. Carry: it can't be.
GIVE_TO_HEAP	proc	near
		push	word ptr es:[si+BK_ADDRESS]
		push	word ptr es:[si+BK_ADDRESS+2]
		push	es
		push	si
		push	ax
		push	es
		push	cs
		call	near ptr GETCURJOB
		pop	es
		push	ax
		push	es
		push	ax
		push	bp
		mov	bp,sp
		mov	word ptr [bp+2],0	; the job that owns no block
		pop	bp
		push	cs
		call	near ptr SETCURJOB
		pop	es
		push	es
		mov	ax,820h			; the block's attributes
		push	ax
		push	ax
		push	es
		mov	ax,si
		add	ax,BK_HANDLE
		push	ax
		push	word ptr es:[si+BK_SIZE]
		push	cs
		call	near ptr YOMDISPATCH
		pop	es
		cmp	ax,0
		je	@@given
		mov	word ptr es:[si+BK_OWNER],0
		pop	ax
		push	es
		push	ax
		push	cs
		call	near ptr SETCURJOB
		pop	es
		stc
		pop	ax
		jmp	@@done

@@given:
		mov	word ptr es:[si+BK_OWNER],OWNER_YOM
		pop	ax
		push	es
		push	ax
		push	cs
		call	near ptr SETCURJOB
		pop	es

		push	es			; while BOSS loads the segment, the block that it asks for is this one
		mov	ax,352Fh
		int	21h
		mov	cx,es
		mov	es,cs:CODE_ALIAS
		mov	word ptr es:OLD_INT_2F,bx
		mov	word ptr es:OLD_INT_2F+2,cx
		mov	ax,cs
		mov	ds,ax
		mov	dx,offset OUR_INT_2F
		mov	ax,252Fh
		int	21h
		pop	es
		mov	ax,DATA_OF_BOSSDATA
		mov	ds,ax
		pop	cx
		mov	ax,BOSS_SERVICE
		mov	bx,BOSS_LOAD
		int	2Fh
		cmp	dx,0
		jne	@@unhook
SWITCH		label	word			; this instruction is the handler's switch, too: SWITCH_OFF after its one answer
		mov	es,cx
		mov	es,cs:CODE_ALIAS
		mov	word ptr es:SWITCH,SWITCH_ON
@@unhook:
		push	dx
		push	ds
		mov	ds,word ptr cs:OLD_INT_2F+2
		mov	dx,word ptr cs:OLD_INT_2F
		mov	ax,252Fh
		int	21h
		pop	ds
		pop	dx
		cmp	dx,0
		je	@@good
		stc
		jmp	@@done
@@good:
		clc
@@done:
		pop	si
		pop	es
		pop	word ptr es:[si+BK_ADDRESS+2]
		pop	word ptr es:[si+BK_ADDRESS]
		and	word ptr es:[si+BK_FLAGS],not 2
		ret
GIVE_TO_HEAP	endp

SWITCH_ON	equ	0C18Eh			; mov es,cx
SWITCH_OFF	equ	0C98Bh			; mov cx,cx

; The INT 2Fh handler in the meantime.
OUR_INT_2F:
		cmp	ax,BOSS_SERVICE
		jne	@@old
		cmp	bx,BOSS_NEW_BLOCK
		jne	@@old
		jmp	@@ours
@@old:
		db	0EAh			; jmp far ptr: the old handler
OLD_INT_2F	dd	0
@@ours:
		cmp	word ptr cs:SWITCH,SWITCH_OFF
		je	@@old
		push	bp
		mov	bp,sp
		push	es
		push	ds
		push	ax
		push	bx
		push	cx
		push	dx
		push	di
		push	si
		mov	ax,es:[si+BK_HANDLE]
		mov	es:[si+BK_ADDRESS],ax
		mov	es:[si+BK_ADDRESS+2],ax
		mov	word ptr es:[si+BK_WHERE],0
		mov	es,cs:CODE_ALIAS
		mov	word ptr es:SWITCH,SWITCH_OFF
		pop	si
		pop	di
		pop	dx
		pop	cx
		pop	bx
		pop	ax
		pop	ds
		pop	es
		pop	bp
		iret

; void far *far pascal HEAP_BLOCK_OF_SEGMENT(unsigned segment): the address of the heap library's block, 0: it has none.
		public	HEAP_BLOCK_OF_SEGMENT
HEAP_BLOCK_OF_SEGMENT proc far
		push	bp
		mov	bp,sp
		push	ds
		push	si
		push	di
		mov	ax,DATA_OF_BOSSDATA
		mov	ds,ax
		mov	ax,BOSS_SERVICE
		mov	bx,BOSS_FIND_BLOCK
		mov	cx,[bp+6]
		int	2Fh
		cmp	dx,0
		je	@@found
@@none:
		xor	ax,ax
		xor	dx,dx
		jmp	@@done
@@found:
		mov	es,cx
		mov	si,bx
		test	word ptr es:[si+BK_FLAGS],1
		je	@@none
		test	word ptr es:[si+BK_FLAGS],10h
		je	@@none
		cmp	word ptr es:[si+BK_OWNER],OWNER_YOM
		jne	@@give
		je	@@ready
@@give:
		mov	ax,[bp+6]
		call	GIVE_TO_HEAP
		jc	@@none
@@ready:
		mov	dx,es
		mov	ax,si
		add	ax,BK_HANDLE
@@done:
		pop	di
		pop	si
		pop	ds
		pop	bp
		ret	2
HEAP_BLOCK_OF_SEGMENT endp
YOM_CODE	ends
		end
