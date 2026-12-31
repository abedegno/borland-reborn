; DOSCALLS.ASM: the program's entry (start), and the calls of DOS for files, date and time (DOS_OPEN,
; DOS_READ, FIND_FIRST and the others; an error comes back as carry) and the Ctrl-C interrupt.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
DATA	segment byte public 'DATA'
DATA	ends
DGROUP	group	DATA
	public	CHECK_CTRL_C, CTRL_C_HANDLER, DOS_CLOSE, DOS_CREATE, DOS_DELETE, DOS_EXIT, DOS_OPEN
	public	DOS_READ, DOS_SEEK, DOS_WRITE, FILE_GET_TIME, FIND_COMMON, FIND_FIRST, FIND_NEXT
	public	GET_DATE, GET_TIME, GP_FAULT_HANDLER, HOOK_CTRL_C, INCLUDE_PATHS_INIT, start
SEG1	segment byte public 'CODE'
SEG1	ends
SEG2	segment byte public 'CODE'
SEG2	ends
SEG3	segment byte public 'CODE'
	extrn	START_PROGRAM:far
SEG3	ends
	extrn	COUNTRY_INFO:abs, CTRL_C_PRESSED:abs, EXPR_STACK_LIMIT:abs, INCLUDE_PATH_HEAD:abs
	extrn	STACK_END:abs
	extrn	INCLUDE_PATH_TAIL:abs, MSG_NEED_DOS2:abs, NUL_TEXT:abs, OLD_CTRL_C_HANDLER:abs
	extrn	OLD_DTA:abs, OLD_GP_HANDLER:abs, SPARE_FILE_HANDLES:abs, STACK_LIMIT:abs
	extrn	START_COMMAND_TAIL:abs, START_COMMAND_TAIL_SEGMENT:abs, START_ENVIRONMENT:abs
	extrn	START_PROGRAM_PATH:abs
SEG2	segment byte public 'CODE'
	assume	cs:SEG2
; start: the program's entry (ES the PSP). DS = SS = DGROUP with the stack at STACK_END, and
; STACK_LIMIT kept for the expression parser (EXPR_STACK_LIMIT). Noted: the command tail, zero-ended
; (START_COMMAND_TAIL, START_COMMAND_TAIL_SEGMENT), and with DOS 3 or later the environment's
; segment and the offset of the program's path after it (START_ENVIRONMENT, START_PROGRAM_PATH).
; TASM also keeps the free memory after its stack; here the memory comes from the DOS extender. DOS
; before 2.0 gets MSG_NEED_DOS2 and a return to the PSP's INT 20h. NUL is opened up to 16 times to
; count the file handles that can be had (SPARE_FILE_HANDLES). COUNTRY_INFO is filled by DOS, but
; from DOS 2.11 up its separators are set to "/" and ":".
start:	cld
	mov	ax, DGROUP
	mov	ds, ax
	cli
	mov	ss, ax
	mov	sp, STACK_END
	sti
	mov	ax, STACK_LIMIT
	mov	word ptr ds:[EXPR_STACK_LIMIT], ax
	mov	bx, 81h
	mov	word ptr ds:[START_COMMAND_TAIL], bx
	mov	word ptr ds:[START_COMMAND_TAIL_SEGMENT], es
	add	bl, byte ptr es:[PSP_TAIL_LENGTH]
	mov	byte ptr es:[bx], 0
	mov	word ptr ds:[START_ENVIRONMENT], 0
	mov	ah, FN_VERSION
	int	21h
	xchg	al, ah
	cmp	ax, 200h
	jae	@@1
	push	word ptr ds:[START_COMMAND_TAIL_SEGMENT]
	xor	ax, ax
	push	ax
	mov	dx, MSG_NEED_DOS2
	mov	ah, FN_PRINT
	int	21h
	retf
@@1:	cmp	ah, 3
	jb	@@3
	mov	ax, word ptr es:[PSP_ENV]
	mov	word ptr ds:[START_ENVIRONMENT], ax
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
	mov	word ptr ds:[START_PROGRAM_PATH], si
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
; HOOK_CTRL_C: the end of the entry. The extender's handler for general protection faults (BOSS
; functions 21h and 22h), DOS's data area and INT 23h are kept (OLD_GP_HANDLER, OLD_DTA,
; OLD_CTRL_C_HANDLER), GP_FAULT_HANDLER and CTRL_C_HANDLER put in, and the main program called with
; DX:AX the command tail and DI:CX the program's path. Then the three are put back, and AL is the
; exit code.
HOOK_CTRL_C:	mov	ax, BOSS_SERVICE
	mov	bx, BOSS_GET_FAULT_HANDLER
	mov	cx, GP_FAULT
	int	2Fh
	mov	word ptr ds:[OLD_GP_HANDLER+2], ax
	mov	word ptr ds:[OLD_GP_HANDLER], bx
	mov	ax, BOSS_SERVICE
	mov	bx, BOSS_SET_FAULT_HANDLER
	mov	cx, GP_FAULT
	mov	si, seg CTRL_C_HANDLER
	mov	dx, offset GP_FAULT_HANDLER
	int	2Fh
	mov	ah, FN_GET_DTA
	int	21h
	mov	word ptr ds:[OLD_DTA], bx
	mov	word ptr ds:[OLD_DTA+2], es
	mov	ax, FN_GET_VECTOR*256+23h
	int	21h
	mov	word ptr ds:[OLD_CTRL_C_HANDLER+2], es
	mov	word ptr ds:[OLD_CTRL_C_HANDLER], bx
	push	ds
	mov	ax, seg CTRL_C_HANDLER
	mov	ds, ax
	mov	dx, offset CTRL_C_HANDLER
	mov	ax, FN_SET_VECTOR*256+23h
	int	21h
	pop	ds
	mov	byte ptr ds:[CTRL_C_PRESSED], 0
	cld
	mov	ax, word ptr ds:[START_COMMAND_TAIL]
	mov	dx, word ptr ds:[START_COMMAND_TAIL_SEGMENT]
	mov	cx, word ptr ds:[START_PROGRAM_PATH]
	mov	di, word ptr ds:[START_ENVIRONMENT]
	call	far ptr START_PROGRAM
	push	ax
	push	ds
	lds	dx, dword ptr ds:[OLD_CTRL_C_HANDLER]
	mov	ax, FN_SET_VECTOR*256+23h
	int	21h
	pop	ds
	push	ds
	mov	ah, FN_SET_DTA
	lds	dx, dword ptr ds:[OLD_DTA]
	int	21h
	pop	ds
	mov	ax, BOSS_SERVICE
	mov	bx, BOSS_SET_FAULT_HANDLER
	mov	cx, GP_FAULT
	mov	si, word ptr ds:[OLD_GP_HANDLER+2]
	mov	dx, word ptr ds:[OLD_GP_HANDLER]
	int	2Fh
	pop	ax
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
; country's date format (COUNTRY_INFO: 0 month, day, year; 1 day, month, year; 2 year, month, day),
; the year as two digits; AL the date separator.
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
; CHECK_CTRL_C: carry when Ctrl-C was pressed since the last call (CTRL_C_PRESSED, cleared).
CHECK_CTRL_C:	cmp	byte ptr ds:[CTRL_C_PRESSED], 0
	je	@@1
	mov	byte ptr ds:[CTRL_C_PRESSED], 0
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
; INCLUDE_PATHS_INIT: no include paths yet (INCLUDE_PATH_HEAD, INCLUDE_PATH_TAIL).
INCLUDE_PATHS_INIT:	xor	ax, ax
	mov	word ptr ds:[INCLUDE_PATH_HEAD], ax
	mov	word ptr ds:[INCLUDE_PATH_TAIL], ax
	retf
SEG2	ends
SEG3	segment byte public 'CODE'
	assume	cs:SEG3
; CTRL_C_HANDLER: interrupt 23h: CTRL_C_PRESSED set to FFh.
CTRL_C_HANDLER:	push	ds
	push	ax
	mov	ax, DGROUP
	mov	ds, ax
	mov	byte ptr ds:[CTRL_C_PRESSED], 0FFh
	pop	ax
	pop	ds
	iret
; GP_FAULT_HANDLER: a general protection fault stops the program here for good, with the interrupts
; off. The three instructions after the loop are never reached. Probably left from Borland's own
; debugging.
GP_FAULT_HANDLER:	push	ds
	push	ax
	cli
@@1:	jmp	@@1
	pop	ax
	pop	ds
	retf
SEG3	ends
	end	start
