; STUB.ASM: what DOS runs when TASMX is started. It looks for DPMI services; with them it runs
; DPMILOAD.EXE, which loads the protected-mode program from this same file, and without them it
; runs TASM.EXE, the real-mode assembler, with the same arguments.
	.286
	locals

STUB	segment para public 'CODE'
	assume	cs:STUB
	assume	ds:STUB
PATH_BUFFER	db	40h dup (0)	; a program's path being built (DPMILOAD.EXE, TASM.EXE)

; COMMAND_TAIL: the command tail for EXEC (a length, then the text): this program's own path, then
; the arguments it was given.
COMMAND_TAIL	db	50h dup (0)

; EXEC_ENVIRONMENT .. EXEC_FCB2_SEGMENT: the EXEC parameter block (environment, command tail,
; the two FCBs).
EXEC_ENVIRONMENT	db	0, 0
EXEC_TAIL_OFFSET	db	0, 0
EXEC_TAIL_SEGMENT	db	0, 0, 5Ch, 0
EXEC_FCB1_SEGMENT	db	0, 0, 0, 0
EXEC_FCB2_SEGMENT	db	0, 0, 6Ch, 0, 0, 0, 0, 0, 0, 0
PATH_PREFIX	db	'PATH='	; the start of the environment string the stub searches
PATH_VALUE	db	0, 0
PATH_CURSOR	db	0, 0, 0
PROGRAM_NAME	db	0, 0
PSP_SEGMENT	db	0, 0
TAIL_END	db	0, 0

; The names of the two programs the stub can start, and its messages.
DPMILOAD_NAME	db	'dpmiload.exe', 0
TASM_NAME	db	'tasm.exe', 0
SHRINK_ERROR_TEXT	db	0Dh, 0Ah, '     Shrink Error$'
EXEC_ERROR_TEXT	db	0Dh, 0Ah, '     Load & Execute Error$'	; (not used)
NO_TASM_TEXT	db	0Dh, 0Ah, '     Failed to locate real mode assembler (TASM.EXE)$'
NO_DPMILOAD_TEXT	db	0Dh, 0Ah, '     Failed to locate protected mode loader (DPMILOAD.EXE)$'
NO_DPMI_TEXT	db	0Dh, 0Ah, '     DPMI services not available: real mode assembler will be used', 0Dh, 0Ah, '$'
LOAD_ERROR_TEXT	db	0Dh, 0Ah, '     Fatal load error:  program loading aborted$'
DPMI_RESIDENT_TEXT	db	0Dh, 0Ah, '     DPMI services resident$'
EXEC_PROGRAM:	mov	ax, ds
	mov	es, ax
	mov	bx, offset EXEC_ENVIRONMENT
	mov	dx, offset PATH_BUFFER
	mov	ax, 4B00h
	int	21h
	jb	EXEC_FAILED
EXIT_PROGRAM:	mov	ax, 4C00h
	int	21h
SHRINK_FAILED:	mov	dx, offset SHRINK_ERROR_TEXT
	mov	ax, 900h
	int	21h
	jmp	EXIT_PROGRAM
EXEC_FAILED:	mov	dx, offset NO_TASM_TEXT
	mov	ax, 900h
	int	21h
	mov	dx, offset LOAD_ERROR_TEXT
	mov	ax, 900h
	int	21h
	jmp	EXIT_PROGRAM

; start: find the program to run (DPMILOAD.EXE with TASMX.EXE when DPMI services are
; present, else the real-mode TASM.EXE, each along PATH), make its command tail and run it.
start:	int	3
	mov	ax, ds
	mov	es, ax
	push	cs
	pop	ds
	mov	word ptr PSP_SEGMENT, ax
	mov	bx, ss
	mov	cx, sp
	shr	cx, 4
	inc	cx
	add	bx, cx
	mov	ax, es
	sub	bx, ax
	mov	ax, 4A00h
	int	21h
	jb	SHRINK_FAILED
	call	GET_OWN_PATH
	mov	dx, word ptr es:[2Ch]
	mov	es, dx
	call	FIND_PATH_VARIABLE
	mov	word ptr PATH_VALUE, di
	call	CHOOSE_PROGRAM
	jb	EXIT_PROGRAM
	mov	es, word ptr PSP_SEGMENT
	mov	cl, byte ptr COMMAND_TAIL
	mov	di, word ptr TAIL_END
	mov	bl, byte ptr es:[80h]
	cmp	bl, 0
	je	@@2
	add	cl, bl
	mov	byte ptr COMMAND_TAIL, cl
	dec	byte ptr COMMAND_TAIL
	mov	cl, bl
	mov	si, 81h
@@1:	mov	al, byte ptr es:[si]
	mov	byte ptr [di], al
	inc	di
	inc	si
	loop	@@1
	mov	byte ptr [di], 0Dh
@@2:	call	FILL_EXEC_PARAMS
	jmp	EXEC_PROGRAM
GET_OWN_PATH:	push	es
	mov	dx, word ptr es:[2Ch]
	mov	es, dx
	sub	si, si
@@1:	mov	ax, word ptr es:[si]
	cmp	ax, 0
	je	@@2
	inc	si
	jmp	@@1
@@2:	inc	si
	inc	si
	inc	si
	inc	si
	sub	cx, cx
	mov	di, offset COMMAND_TAIL+1
@@3:	mov	al, byte ptr es:[si]
	cmp	al, 0
	je	@@4
	mov	byte ptr [di], al
	inc	si
	inc	di
	inc	cx
	jmp	@@3
@@4:	inc	cl
	mov	byte ptr COMMAND_TAIL, cl
	mov	word ptr TAIL_END, di
	mov	byte ptr [di], 0
	pop	es
	ret
FIND_PATH_VARIABLE:	sub	di, di
@@1:	mov	si, offset PATH_PREFIX
	mov	cx, 5
	repe cmpsb
	je	@@4
@@2:	cmp	byte ptr es:[di], 0
	je	@@3
	inc	di
	jmp	@@2
@@3:	inc	di
	cmp	byte ptr es:[di], 0
	jne	@@1
	stc
	ret
@@4:	clc
	ret
CHOOSE_PROGRAM:	pusha
	push	es
	mov	ax, 1687h
	int	2Fh
	cmp	ax, 0
	pop	es
	popa
	jne	@@2
	mov	dx, offset DPMI_RESIDENT_TEXT
	mov	ax, 900h
	int	21h
	mov	ax, word ptr PATH_VALUE
	mov	si, offset DPMILOAD_NAME
	call	SEARCH_PATH
	jae	@@1
	mov	dx, offset NO_DPMILOAD_TEXT
	mov	ax, 900h
	int	21h
	mov	dx, offset LOAD_ERROR_TEXT
	mov	ax, 900h
	int	21h
	stc
@@1:	ret
@@2:	mov	dx, offset NO_DPMI_TEXT
	mov	ax, 900h
	int	21h
	mov	word ptr TAIL_END, offset COMMAND_TAIL+1
	mov	byte ptr COMMAND_TAIL, 0
	mov	es, word ptr PSP_SEGMENT
	inc	byte ptr es:[80h]
	mov	si, 81h
	mov	di, offset PATH_BUFFER
	mov	ax, word ptr es:[2Ch]
	mov	es, ax
	sub	si, si
@@3:	mov	ax, word ptr es:[si]
	cmp	ax, 0
	je	@@4
	inc	si
	jmp	@@3
@@4:	inc	si
	inc	si
	inc	si
	inc	si
	mov	di, offset PATH_BUFFER
@@5:	mov	al, byte ptr es:[si]
	cmp	al, 0
	je	@@6
	mov	byte ptr [di], al
	inc	si
	inc	di
	jmp	@@5
@@6:	dec	di
	mov	al, byte ptr [di]
	cmp	al, 5Ch
	je	@@7
	jmp	@@6
@@7:	inc	di
	mov	si, offset TASM_NAME
@@8:	mov	al, byte ptr [si]
	cmp	al, 0
	je	@@9
	mov	byte ptr [di], al
	inc	si
	inc	di
	jmp	@@8
@@9:	mov	byte ptr [di], 0
	clc
	ret
SEARCH_PATH:	mov	word ptr PATH_CURSOR, ax
	mov	word ptr PROGRAM_NAME, si
	mov	di, offset PATH_BUFFER
@@1:	mov	si, word ptr PROGRAM_NAME
@@2:	mov	al, byte ptr [si]
	cmp	al, 0
	je	@@3
	mov	byte ptr [di], al
	inc	si
	inc	di
	jmp	@@2
@@3:	mov	byte ptr [di], 0
	mov	ax, 3D00h
	mov	dx, offset PATH_BUFFER
	int	21h
	jae	@@7
	mov	si, word ptr PATH_CURSOR
	mov	di, offset PATH_BUFFER
@@4:	mov	al, byte ptr es:[si]
	cmp	al, 3Bh
	je	@@5
	cmp	al, 0
	je	@@8
	mov	byte ptr [di], al
	inc	si
	inc	di
	jmp	@@4
@@5:	cmp	byte ptr [di-1], 5Ch
	je	@@6
	mov	byte ptr [di], 5Ch
	inc	di
@@6:	inc	si
	mov	word ptr PATH_CURSOR, si
	jmp	@@1
@@7:	mov	ax, 3E00h
	int	21h
	clc
	ret
@@8:	mov	si, word ptr PROGRAM_NAME
	stc
	ret
FILL_EXEC_PARAMS:	mov	dx, word ptr es:[2Ch]
	mov	word ptr EXEC_ENVIRONMENT, dx
	mov	word ptr EXEC_TAIL_SEGMENT, ds
	mov	ax, offset COMMAND_TAIL
	mov	word ptr EXEC_TAIL_OFFSET, ax
	mov	word ptr EXEC_FCB1_SEGMENT, es
	mov	word ptr EXEC_FCB2_SEGMENT, es
	ret
STUB	ends

STK	segment byte stack 'STACK'
	db	0C8h dup (0)
STK	ends
	end	start
