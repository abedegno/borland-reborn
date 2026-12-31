; opts: /T
; _exec(path, command, environment): runs a program in this one's place, for the exec functions. It
; returns only when that fails, with errno set. The function is near in every model.
;
; The program is loaded over this one, so the last steps are done by a stub that is first copied to
; the top of memory. The stub's data are at offset 0 there; here they are at OFFSET stub.
	INCLUDE	RULES.ASI

DOS_WRITE	EQU	40h
DOS_READ	EQU	3Fh
DOS_OPEN	EQU	3D00h
DOS_CLOSE	EQU	3Eh
DOS_SEEK_END	EQU	4202h
DOS_ALLOC	EQU	48h
DOS_FREE	EQU	49h
DOS_RESIZE	EQU	4Ah
DOS_LOAD	EQU	4B03h		; load a program without a prefix, as an overlay
DOS_EXIT	EQU	4C00h
DOS_PARSE_NAME	EQU	29h

E_NOMEM		EQU	8		; DOS error codes
E_FORMAT	EQU	11

EXE_SIGNATURE	EQU	'ZM'

PSP_TOP		EQU	2		; in the program segment prefix: end of memory
PSP_ENV		EQU	2Ch
PSP_FCB1	EQU	5Ch
PSP_FCB2	EQU	6Ch
PSP_TAIL	EQU	80h
PSP_PARAS	EQU	10h

MCB_SIZE	EQU	3		; in a memory block's control paragraph

Stub	STRUC
stubStack	DB	8Fh DUP (?)
stubPSP		DW	?
stubPath	DB	80 DUP (?)
stubDrives	DB	2 DUP (?)	; AL and AH for the program: are the drives of its arguments
					; valid?
; the start of the .EXE file
exeSignature	DW	?
exeLastPage	DW	?		; bytes in the last page
exePages	DW	?		; of 512 bytes
exeRelocs	DW	?
exeHeader	DW	?		; paragraphs of header
exeMinAlloc	DW	?		; paragraphs needed beyond the image
exeMaxAlloc	DW	?
exeSS		DW	?
exeSP		DW	?
exeChecksum	DW	?
exeIP		DW	?
exeCS		DW	?
; DOS_LOAD's parameter block
loadSeg		DW	?
loadReloc	DW	?
Stub	ENDS

IFDEF BC30
ExtProc@	_cexit, __CDECL__
ENDIF
	EXTRN	__IOERROR:NEAR		; pascal; it sets errno and returns -1
	EXTRN	__envseg:WORD
IFDEF BC30
	EXTRN	DGROUP@:WORD
ENDIF
	EXTRN	__psp:WORD
	EXTRN	__version:BYTE
IFDEF __HUGE__
IFNDEF BC30
	EXTRN	DGROUP@:WORD
ENDIF
ENDIF

Code_Seg@
	ASSUME	DS:NOTHING
stubData	LABEL	Stub
	DB	SIZE Stub DUP (0)	; match: one block of zeros, not a Stub <>

; The stub's code, at offset SIZE Stub in its own segment.
; In: CX = segment of the environment, DX = end of the program's memory.
stubCode:
	xor	di, di
	mov	ax, cs
	mov	ds, ax
	mov	es, ax
	cli
	mov	ss, ax
	lea	sp, [di+stubPSP]	; the end of stubStack
	sti
	push	cx
	push	dx
	mov	ax, DOS_LOAD
	lea	bx, [di+loadSeg]
	lea	dx, [di+stubPath]
	int	21h
	pop	dx
	pop	cx
	jc	@@loadFailed
	xor	di, di
	cli
	mov	ss, [di+exeSS]
	mov	sp, [di+exeSP]
	sti
	mov	bp, sp
	xor	ax, ax
	push	ax			; a near return goes to the prefix, as DOS has it
	mov	ax, [di+stubPSP]
	mov	ds, ax
	mov	es, ax
	mov	es:[PSP_TOP], dx
	mov	es:[PSP_ENV], cx
	mov	ax, WORD PTR cs:[di+stubDrives]
	jmp	DWORD PTR cs:[exeIP]
@@loadFailed:
	mov	ah, DOS_WRITE
	mov	bx, 2
	mov	cx, 15
	xor	dx, dx			; bug: there is no message here, only the stub's stack
	int	21h
	mov	ax, DOS_EXIT+2
	int	21h

stubEntry	DW	SIZE Stub	; far address of the stub's code at the top of memory
stubSeg		DW	0
STUB_SIZE	EQU	$ - stubData - 4

envSegment	DW	?		; our environment's segment
envFits		DB	1		; 0: the environment needs a block of its own

	ASSUME	DS:DGROUP
	PUBLIC	__exec
__exec	PROC	NEAR
IF LDATA
	ARG	path:DWORD, command:DWORD, envOff:WORD, envSeg:WORD
ELSE
	ARG	path:WORD, command:WORD, envOff:WORD
ENDIF
	LOCAL	handle:WORD, memory:WORD, envParas:WORD, envPtr:DWORD, oldEnv:WORD = LOCALS_SIZE
	push	bp
	mov	bp, sp
	sub	sp, LOCALS_SIZE
	cld
	push	si
	push	ds
	push	di
	push	es
IFDEF __HUGE__
	mov	ds, cs:DGROUP@
ENDIF
	mov	ax, __envseg
	mov	envSegment, ax
	mov	ax, DOS_OPEN
IF LDATA
	push	ds
ENDIF
	LDS_	dx, path
	int	21h
IF LDATA
	pop	ds
ENDIF
	mov	handle, ax
	jnc	@@opened
	jmp	@@error

	; make our prefix the program's
@@opened:
IFDEF __HUGE__
	mov	ax, SEG __psp
	mov	ds, ax
ENDIF
	mov	es, __psp
	mov	stubData.stubPSP, es
	mov	ax, es:[PSP_ENV]
	mov	oldEnv, ax
	mov	di, PSP_TAIL
IF LDATA
	push	ds
ENDIF
	LDS_	si, command
	lodsb				; its length
	mov	dx, si
	stosb
	xor	cx, cx
	mov	cl, al
	inc	cx			; the carriage return
	rep movsb
	mov	ax, DOS_PARSE_NAME*256+1
	mov	si, dx
	mov	di, PSP_FCB1
	int	21h
	mov	stubData.stubDrives, al
IFDEF BC30
@@firstArg:				; DOS stops at a character no file name has: go on to the argument's end
	mov	al, [si]
	cmp	al, ' '
	je	@@secondArg
	cmp	al, 9
	je	@@secondArg
	cmp	al, 13
	je	@@secondArg
	inc	si
	jmp	SHORT @@firstArg
@@secondArg:
ENDIF
	mov	ax, DOS_PARSE_NAME*256+1
	mov	di, PSP_FCB2
	int	21h
	mov	stubData.stubDrives+1, al
IF LDATA
	pop	ds
ENDIF

	; how much memory is there?
	mov	ah, DOS_RESIZE
	mov	bx, 0FFFFh
	int	21h
	cmp	__version, 3
	jae	@@haveMemory
	sub	bx, 280h		; before DOS 3, leave 10K at the top alone
@@haveMemory:
	mov	memory, bx

	; how large is the environment? It ends with an empty string, a word, and the program's name
	mov	ax, envOff
IF LDATA
	mov	dx, envSeg
ELSE
	or	ax, ax
	mov	dx, ds
	jnz	@@haveSegment
	cwd
@@haveSegment:
ENDIF
	mov	bx, ax
	or	bx, dx
	jnz	@@measure
	xor	ax, ax
	mov	di, ax
	jmp	SHORT @@measured
@@measure:
	mov	es, dx
	mov	di, ax
	push	di
	mov	cx, -1
	xor	ax, ax
@@nextString:
	repne scasb
	cmp	es:[di], al
	jne	@@nextString
	dec	cx
	add	di, 3
	repne scasb
	dec	cx
	mov	ax, cx
	neg	ax
	pop	di
@@measured:
	mov	WORD PTR envPtr, di
	mov	WORD PTR envPtr+2, es
	add	ax, 15
	mov	cx, 4
	shr	ax, cl
	mov	envParas, ax
	mov	si, __envseg
	dec	si
	mov	es, si
	cmp	ax, es:[MCB_SIZE]
	jbe	@@envFits
	dec	envFits
	inc	ax
	sub	memory, ax
@@envFits:

	; read the file's header and work out where things go
	LDS_	si, path
	push	cs
	pop	es
	mov	di, OFFSET stubData.stubPath
@@copyPath:
	lodsb
	stosb
	or	al, al
	jnz	@@copyPath
	mov	bx, handle
	mov	ax, [si-5]		; the extension's dot and first letter
	or	ah, 20h
	push	cs
	pop	ds
	ASSUME	DS:_TEXT
	mov	di, OFFSET stubData
	cmp	ax, 'c.'
	jne	@@exeFile
	jmp	SHORT @@comFile

@@fail:					; error ax, with the file open
	push	ax
	mov	ah, DOS_CLOSE
	mov	bx, handle
	int	21h
	pop	ax
	jmp	@@error

@@exeFile:
	mov	ah, DOS_READ
	mov	cx, loadSeg-exeSignature
	lea	dx, [di+exeSignature]
	int	21h
	jc	@@fail
	cmp	[di+exeSignature], EXE_SIGNATURE
	mov	ax, E_FORMAT
	jne	@@fail
	mov	ax, [di+exePages]	; dx:ax = pages * 512 + exeLastPage
	xor	dx, dx
	mov	dl, ah
	mov	ah, al
	xor	al, al
	shl	ax, 1
	rcl	dx, 1
	add	ax, [di+exeLastPage]
	adc	dx, 0
	mov	cx, 4
@@exeParas:
	shr	dx, 1
	rcr	ax, 1
	loop	@@exeParas
	inc	ax
	sub	ax, [di+exeHeader]
	add	ax, [di+exeMinAlloc]
	xchg	ax, bx			; bx = paragraphs the program needs
	mov	ax, [di+stubPSP]
	add	ax, PSP_PARAS
	add	[di+exeCS], ax
	add	[di+exeSS], ax
	xchg	ax, bx
	jmp	SHORT @@checkMemory

@@comFile:
	mov	ax, DOS_SEEK_END
	xor	cx, cx
	xor	dx, dx
	int	21h
	mov	cx, 4
@@comParas:
	shr	dx, 1
	rcr	ax, 1
	loop	@@comParas
	inc	ax
	xchg	ax, bx
	mov	ax, [di+stubPSP]
	mov	[di+exeCS], ax
	mov	[di+exeIP], 100h
	mov	[di+exeSS], ax		; exeSP stays 0: the stack is at the segment's end
	add	ax, PSP_PARAS
	xchg	ax, bx

@@checkMemory:				; ax = paragraphs needed, bx = where the image goes
	mov	[di+loadSeg], bx
	mov	[di+loadReloc], bx
	add	ax, STUB_SIZE/16
	cmp	ax, memory
	mov	ax, E_NOMEM
	jbe	@@enough
	jmp	@@fail
@@enough:
	mov	ah, DOS_CLOSE
	mov	bx, handle
	int	21h
	mov	es, [di+stubPSP]
	mov	ah, DOS_RESIZE
	mov	bx, memory
	int	21h
	jnc	@@resized
	jmp	@@fail			; closes the file a second time, which does no harm

	; from here on there is no way back
@@resized:
	add	bx, [di+stubPSP]
	mov	dx, bx
	sub	bx, STUB_SIZE/16+1
	mov	cs:stubSeg, bx
	mov	es, bx
	mov	cx, STUB_SIZE/2
	mov	si, OFFSET stubData
	xor	di, di
	rep movsw
	mov	es, oldEnv		; match: es is loaded again before it is used
	mov	cx, envParas
	cmp	cs:envFits, 0
	jne	@@sameBlock
	mov	ah, DOS_ALLOC
	mov	bx, cx
	int	21h
	jc	@@error
	jmp	SHORT @@copyEnv
@@sameBlock:
	mov	ax, cs:envSegment
@@copyEnv:
	mov	es, ax
	xor	di, di
	lds	si, envPtr
	add	cx, cx			; words
	add	cx, cx
	add	cx, cx
	rep movsw
	push	es
IFDEF BC30
	push	ds
	mov	ds, cs:DGROUP@
	call	_cexit@			; what exit would do, the program itself never gets there
	pop	ds
ENDIF
	cmp	cs:envFits, 0
	jne	@@start
	mov	es, cs:envSegment
	mov	ah, DOS_FREE
	int	21h
@@start:
	pop	cx
	jmp	DWORD PTR cs:stubEntry

@@error:
	pop	es
	pop	di
	pop	ds
	pop	si
	push	ax
	call	__IOERROR
	mov	sp, bp
	pop	bp
	ret
__exec	ENDP
Code_EndS@
	END
