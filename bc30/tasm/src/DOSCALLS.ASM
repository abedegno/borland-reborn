; DOSCALLS.ASM: the calls of DOS for files, date and time (DOS_OPEN, DOS_READ, FIND_FIRST and the
; others; an error comes back as carry), and before them the memory of the symbol hash table
; (ALLOC_HASH_TABLE).
	.286
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
DATA	segment byte public 'DATA'
DATA	ends
BSS	segment byte public 'BSS'
BSS	ends
DGROUP	group	DATA,BSS
	public	DOS_CLOSE, DOS_CREATE, DOS_DELETE, DOS_EXIT, DOS_OPEN, DOS_READ, DOS_SEEK, DOS_WRITE
	public	FILE_GET_TIME, FIND_COMMON, FIND_FIRST, FIND_NEXT, GET_DATE, GET_TIME, HOOK_CTRL_C
	public	INCLUDE_PATHS_INIT, R_C0F9B_1C95, start, sub_C0F9B_1C13
CODE0	segment byte public 'CODE'
CODE0	ends
C1459	segment byte public 'CODE'
	extrn	sub_C1459_0C8B:far
C1459	ends
	extrn	COUNTRY_INFO:abs, EXPR_STACK_LIMIT:abs, INCLUDE_PATH_HEAD:abs, INCLUDE_PATH_TAIL:abs
	extrn	NUL_TEXT:abs, SPARE_FILE_HANDLES:abs, STACK_END:abs, STACK_LIMIT:abs, V_09DA:abs
	extrn	V_5728:abs, V_572A:abs, V_572C:abs, V_572E:abs, V_5730:abs, V_5732:abs, V_5754:abs
CODE0	segment byte public 'CODE'
	assume	cs:CODE0
CODE0	ends
C0F9B	segment byte public 'CODE'
	assume	cs:C0F9B
; start: the program's entry (ES the PSP). DS = SS = DGROUP with the stack at STACK_END; the memory
; from the end of the stack to the PSP's top of memory noted for the heap (FREE_MEMORY_SEGMENT,
; FREE_MEMORY_PARAS); the command tail zero-ended (COMMAND_TAIL_PTR); with DOS 3 or later the
; environment's segment and the offset of the program's path after it (PROGRAM_PATH_OFFSET).
; DOS_INIT must succeed (else MSG_NEED_DOS2 and a return to the PSP's INT 20h). Then the response
; file stack, the INT 18h and Ctrl-C hooks and the first option set are made ready and the command
; line is parsed (PARSE_COMMAND_LINE): carry is "invalid command line" and exit code 2
; (EXIT_FAILURE), no source file the banner and the help (EXIT_PROGRAM); otherwise the option sets
; are taken off the free memory, the paragraphs of the start-up code (STARTUP_CODE to
; STARTUP_CODE_END) are noted so that each file's heap gets them, and PRINT_TOTALS assembles the
; files and exits.
start:	cld
	mov	ax, seg DGROUP
	mov	ds, ax
	cli
	mov	ss, ax
	mov	sp, STACK_END
	sti
	mov	ax, STACK_LIMIT
	mov	word ptr ds:[EXPR_STACK_LIMIT], ax
	mov	ax, STACK_END+0Fh
	mov	cl, 4
	shr	ax, cl
	mov	cx, ss
	add	ax, cx
	mov	word ptr ds:[V_5728], ax
	mov	ax, word ptr es:[PSP_MEM_TOP]
	mov	word ptr ds:[V_572A], ax
	mov	bx, 81h
	mov	word ptr ds:[V_5730], bx
	mov	word ptr ds:[V_5732], es
	add	bl, byte ptr es:[PSP_TAIL_LENGTH]
	mov	byte ptr es:[bx], 0
	mov	word ptr ds:[V_572E], 0
	mov	ah, FN_VERSION
	int	21h
	cld
	xchg	al, ah
	cmp	ax, 200h
	jae	@@1
	push	word ptr ds:[V_5732]
	xor	ax, ax
	push	ax
	mov	dx, V_09DA
	mov	ah, 9
	int	21h
	retf
@@1:	cmp	ah, 3
	jb	@@3
	mov	ax, word ptr es:[PSP_ENV]
	mov	word ptr ds:[V_572E], ax
	push	ds
	mov	ds, ax
	xor	si, si
@@2:	lodsb
	and	al, al
	jne	@@2
	cmp	byte ptr [si], 0
	jne	@@2
	add	si, 3
	pop	ds
	mov	word ptr ds:[V_572C], si
@@3:	push	ss
	pop	es
	mov	di, COUNTRY_INFO
	mov	si, di
	xor	cx, cx
@@4:	mov	dx, NUL_TEXT
	mov	ax, FN_OPEN*256+1
	int	21h
	cld
	jb	@@5
	stosw
	inc	cx
	cmp	cx, 10h
	jne	@@4
@@5:	mov	word ptr ds:[SPARE_FILE_HANDLES], cx
	mov	dx, si
	jcxz	@@7
@@6:	lodsw
	mov	bx, ax
	mov	ah, FN_CLOSE
	int	21h
	cld
	loop	@@6
@@7:	mov	di, dx
	mov	ax, FN_COUNTRY*256
	int	21h
	mov	ah, FN_VERSION
	int	21h
	xchg	al, ah
	cmp	ax, 20Bh
	cmc
	jae	HOOK_CTRL_C
	mov	byte ptr [di+CTRY_DATE_SEP], '/'
	mov	byte ptr [di+CTRY_TIME_SEP], ':'
HOOK_CTRL_C:	push	ds
	push	cs
	pop	ds
	mov	dx, offset R_C0F9B_1C95
	mov	ax, FN_SET_VECTOR*256+23h
	int	21h
	cld
	pop	ds
	mov	byte ptr ds:[V_5754], 0
	mov	ax, word ptr ds:[V_5730]
	mov	dx, word ptr ds:[V_5732]
	mov	cx, word ptr ds:[V_572C]
	mov	di, word ptr ds:[V_572E]
	mov	bx, word ptr ds:[V_5728]
	mov	si, word ptr ds:[V_572A]
	call	far ptr sub_C1459_0C8B
; DOS_EXIT: end the program with the exit code AL.
DOS_EXIT:	mov	ah, FN_EXIT
	int	21h
; FILE_GET_TIME: the date and time of the file BX (DOS 5700h).
FILE_GET_TIME:	mov	ax, FN_FILE_TIME*256
	int	21h
	retf
; GET_TIME: DOS's time (CH:CL:DH), AL the time separator.
GET_TIME:	mov	ah, FN_GET_TIME
	int	21h
	cld
	mov	al, byte ptr ds:[COUNTRY_INFO+CTRY_TIME_SEP]
	retf
; GET_DATE: DOS's date as the country writes it: CH, CL, DH the three parts in the order of the
; country's date format (COUNTRY_INFO: 0 month, day, year; 1 day, month, year; 2 year, month,
; day), the year as two digits; AL the date separator.
GET_DATE:	mov	ah, FN_GET_DATE
	int	21h
	cld
	sub	cx, 76Ch
	cmp	cx, 64h
	jb	@@1
	sub	cx, 64h
@@1:	mov	ch, cl
	mov	cl, dh
	mov	dh, dl
	mov	ax, word ptr ds:[COUNTRY_INFO]
	cmp	ax, 2
	je	@@3
	cmp	ax, 1
	je	@@2
	mov	dl, ch
	mov	ch, cl
	mov	cl, dh
	mov	dh, dl
	jmp	short @@3
@@2:	xchg	ch, dh
@@3:	mov	al, byte ptr ds:[COUNTRY_INFO+CTRY_DATE_SEP]
	retf
sub_C0F9B_1C13:	cmp	byte ptr ds:[V_5754], 0
	je	@@1
	mov	byte ptr ds:[V_5754], 0
	stc
@@1:	retf
; DOS_OPEN, DOS_CREATE, DOS_CLOSE, DOS_READ, DOS_WRITE, DOS_SEEK, DOS_DELETE: the DOS file calls
; (handle in BX; DOS_OPEN and DOS_CREATE return the new handle in BX, DOS_CREATE with a normal
; attribute; DOS_READ and DOS_WRITE take the buffer at AX:DX, CX bytes; DOS_WRITE sets carry for a
; short write too).
DOS_OPEN:	mov	ah, FN_OPEN
	int	21h
	cld
	jb	@@1
	mov	bx, ax
@@1:	retf
DOS_CREATE:	xor	cx, cx
	mov	ah, FN_CREATE
	int	21h
	cld
	jb	@@1
	mov	bx, ax
@@1:	retf
DOS_CLOSE:	mov	ah, FN_CLOSE
	int	21h
	cld
	retf
DOS_READ:	push	ds
	mov	ds, ax
	mov	ah, FN_READ
	int	21h
	cld
	pop	ds
	retf
DOS_WRITE:	push	ds
	mov	ds, ax
	mov	ah, FN_WRITE
	int	21h
	cld
	pop	ds
	jb	@@1
	cmp	ax, cx
@@1:	retf
DOS_SEEK:	mov	ah, FN_SEEK
	int	21h
	cld
	retf
DOS_DELETE:	mov	ah, FN_DELETE
	int	21h
	cld
	retf
; FIND_FIRST, FIND_NEXT: DOS's file search (the DTA at DI), the found name (DTA+1Eh, 14 bytes)
; copied down to the DTA's +17h (FIND_COMMON); carry when none.
FIND_FIRST:	push	di
	push	dx
	push	ds
	push	ss
	pop	ds
	mov	dx, di
	mov	ah, FN_SET_DTA
	int	21h
	pop	ds
	pop	dx
	mov	ah, FN_FIND_FIRST
	jmp	short FIND_COMMON
FIND_NEXT:	push	di
	mov	dx, di
	push	ss
	pop	ds
	mov	ah, FN_SET_DTA
	int	21h
	mov	ah, FN_FIND_NEXT
; FIND_COMMON: FIND_FIRST's and FIND_NEXT's tail: DOS search AH, then the found name (DTA+1Eh)
; copied to DTA+17h; carry kept.
FIND_COMMON:	int	21h
	cld
	pop	si
	mov	di, si
	push	ss
	pop	ds
	push	ds
	pop	es
	pushf
	add	di, 17h
	add	si, 1Eh
	mov	cx, 7
	rep movsw
	popf
	retf
R_C0F9B_1C95:	push	ds
	push	ax
	mov	ax, seg DGROUP
	mov	ds, ax
	mov	byte ptr ds:[V_5754], 0FFh
	pop	ax
	pop	ds
	iret
; INCLUDE_PATHS_INIT: no include paths yet (INCLUDE_PATH_HEAD, INCLUDE_PATH_TAIL).
INCLUDE_PATHS_INIT:	xor	ax, ax
	mov	word ptr ds:[INCLUDE_PATH_HEAD], ax
	mov	word ptr ds:[INCLUDE_PATH_TAIL], ax
	retf
C0F9B	ends
	end	start
