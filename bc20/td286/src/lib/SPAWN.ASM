; td286: seg001
; td286 bc30: seg001
; td286 part: 0783-089F
; td286 bc30 part: 0806-0922
; td286 bc30 data: _DATA=9378
; td286 data: _DATA=858A
; td286l: 0000
; td286l part: 04FE-05B2
; td286l bc30: 0000
; td286l bc30 part: 04E8-059C
; td286l opts: /ml /dTD286L
; SPAWN.ASM: _spawn(path, command, environment) for the spawn functions: runs a program with DOS's function 4Bh
; and gives its exit code, or -1 with errno set. A module of the library's segment. It is Turbo C's module for the
; medium model (the code is that of SPAWN in Turbo C 1.5's CM.LIB but for what follows) changed for a program that
; A.I. Architects' kernel runs in protected mode:
;   - the code segment cannot be written, so the stack pointer is kept in the data over the call;
;   - before the call the far heap gives back what it does not use (ReleaseFarHeap), so that the other program
;     finds memory;
;   - the environment's segment is DS in every case. The library's module makes a segment from DS and the offset of
;     the environment that it was given, which a selector does not allow.
; Read, not run: with that the block for DOS names DGROUP as the new program's environment whether the caller gave
; one or not, where the library's module leaves 0 for "the same as mine"; the test of the argument is still there
; and jumps to the next instruction.
; Inferred: what the kernel's requests do, from TKERNEL's source, a relative of this kernel (function E9h with
; AL = 5 changes the size of the segment BX to CX:DX bytes; function E8h with AL = 0 makes a new segment of CX:DX
; bytes); that the far heap is made of selectors 8 apart with 32 KB each; the names, which are not Borland's.

DOS		EQU	21h
DOS_PARSE_NAME	EQU	2901h			; into a file control block, leading separators skipped
DOS_FREE	EQU	4900h
DOS_EXEC	EQU	4B00h
DOS_EXIT_CODE	EQU	4Dh
KERNEL_NEW	EQU	0E800h
KERNEL_RESIZE	EQU	0E905h

PSPCmd		EQU	80h			; the command tail in the program segment prefix; the path is put there
PATH_ROOM	EQU	7Fh
NEXT_SELECTOR	EQU	8
BLOCK_SHIFT	EQU	15			; a selector of the far heap has 32 KB

; the frame of _spawn
path		EQU	[bp+6]
command		EQU	[bp+8]
environment	EQU	[bp+0Ah]
; DOS's block: the environment's segment, the command tail and two file control blocks
block		EQU	[bp-0Eh]
blockCommand	EQU	[bp-0Ch]
blockFcb1	EQU	[bp-8]
blockFcb2	EQU	[bp-4]
fcb1		EQU	[bp-2Eh]
fcb2		EQU	[bp-1Eh]

DGROUP	GROUP	_DATA
	EXTRN	__IOERROR:FAR

_DATA	SEGMENT	WORD PUBLIC 'DATA'
	EXTRN	__psp:WORD, __heapSelector:WORD
	EXTRN	__heapbase:DWORD, __brklvl:DWORD, __heaptop:DWORD
ifndef TD286L
SavedSP		DW	?
SavedSS		DW	?
endif
_DATA	ENDS

_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT, DS:DGROUP

ifdef TD286L
; TD286L, the real-mode program in front of the protected-mode image, has the library's module as it was: the stack
; pointer is kept here in the code, the environment's segment is made from DS and the offset, and no heap is given back
SavedSP		DW	?
SavedSS		DW	?
else
; gives the far heap's memory above the break back to the kernel. All registers are kept
ReleaseFarHeap	PROC	FAR
	push	ds
	push	es
	push	ax
	push	bx
	push	cx
	push	dx
	mov	bx, DGROUP
	mov	ds, bx

	; the selectors above the break
	mov	bx, WORD PTR __brklvl + 2
NextBlock:
	add	bx, NEXT_SELECTOR
	cmp	bx, WORD PTR __heaptop + 2
	jg	Shrink
	mov	es, bx
	mov	ax, DOS_FREE
	int	DOS
	jmp	NextBlock

	; the heap's segment is made as small as the blocks in use: cx:dx = their bytes
Shrink:
	mov	bx, WORD PTR __brklvl + 2
	mov	cx, WORD PTR __heapbase + 2
	sub	bx, cx
	mov	cl, 3
	shr	bx, cl
	inc	bx
	mov	dx, bx
	xor	cx, cx
	mov	bx, BLOCK_SHIFT
Double:
	shl	cx, 1
	shl	dx, 1
	adc	cx, 0
	dec	bx
	jnz	Double
	mov	bx, __heapSelector
	mov	ax, KERNEL_RESIZE
	int	DOS
	mov	ax, WORD PTR __brklvl + 2
	mov	WORD PTR __heaptop + 2, ax
	mov	WORD PTR __heaptop, 7FFFh

	; a segment of 256 MB is asked for, and what comes of it is not looked at
	mov	cx, 1000h
	xor	dx, dx
	mov	ax, KERNEL_NEW
	int	DOS
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	es
	pop	ds
	ret
ReleaseFarHeap	ENDP
endif

	PUBLIC	__spawn
__spawn	PROC	FAR
	push	bp
	mov	bp, sp
	sub	sp, 2Eh
	push	si
	push	ds
	push	di
	push	es
	push	ss
	pop	es

	; the block for DOS
	mov	ax, environment
	mov	dx, ds
	or	ax, ax
	jz	SameSegment
ifdef TD286L
	mov	cl, 4				; the segment in which the environment's offset is 0
	shr	ax, cl
	add	ax, dx
SameSegment:
	mov	block, ax
else
SameSegment:
	mov	block, dx
endif
	mov	si, command
	mov	blockCommand, si
	mov	blockCommand + 2, ds
	mov	ax, DOS_PARSE_NAME
	lea	di, fcb1
	mov	blockFcb1, di
	mov	blockFcb1 + 2, es
	inc	si				; past the length of the command tail
	int	DOS
	mov	ax, DOS_PARSE_NAME
	lea	di, fcb2
	mov	blockFcb2, di
	mov	blockFcb2 + 2, es
	int	DOS

	; the path goes to the program segment prefix, where DOS can read it
	push	es
	mov	es, __psp
	mov	si, path
	mov	di, PSPCmd
	mov	cx, PATH_ROOM
	cld
CopyPath:
	lodsb
	test	al, al
	jz	EndPath
	stosb
	loop	CopyPath
	mov	al, 0
EndPath:
	stosb
	pop	es

	push	bp
	push	ds
	lea	bx, block
ifdef TD286L
	mov	ds, __psp
	mov	dx, PSPCmd
	mov	ax, DOS_EXEC
	; two words of the stack segment are kept over the call (inferred: DOS spoils them)
	push	WORD PTR ss:[2Eh]
	push	WORD PTR ss:[30h]
	mov	cs:SavedSS, ss
	mov	cs:SavedSP, sp
	int	DOS
	mov	ss, cs:SavedSS
	mov	sp, cs:SavedSP
else
	call	FAR PTR ReleaseFarHeap
	mov	dx, PSPCmd
	; two words of the stack segment are kept over the call, as in the library's module (inferred: DOS spoils them)
	push	WORD PTR ss:[2Eh]
	push	WORD PTR ss:[30h]
	mov	ax, DGROUP
	mov	ds, ax
	mov	ax, DOS_EXEC
	mov	SavedSS, ss
	mov	SavedSP, sp
	mov	ds, __psp
	int	DOS
	mov	dx, DGROUP
	mov	ds, dx
	mov	ss, SavedSS
	mov	sp, SavedSP
endif
	pop	WORD PTR ss:[30h]
	pop	WORD PTR ss:[2Eh]
	pop	ds
	pop	bp
	jnc	Ended
	push	ax
	call	__IOERROR
	jmp	SHORT Done
Ended:
	mov	ah, DOS_EXIT_CODE
	int	DOS
Done:
	pop	es
	pop	di
	pop	ds
	pop	si
	mov	sp, bp
	pop	bp
	ret
__spawn	ENDP
_TEXT	ENDS
	END
