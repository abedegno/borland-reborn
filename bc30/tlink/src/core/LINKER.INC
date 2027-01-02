; LINKER.INC: what every module of the linker includes.
	.286p
	locals
	jumps
	include	MESSAGES.INC
	include	TABLES.INC
	include	RECORDS.INC
	extrn	CLOSEHEAP:far
	extrn	COMPACTHEAP:far
	extrn	DISPOSEBLOCK:far
	extrn	F_LXMUL@:far
	extrn	HEAPAVAIL:far
	extrn	HOOK_CTRL_BREAK:far
	extrn	ISPURGEDBLOCK:far
	extrn	LOADBLOCK:far
	extrn	NEWBLOCK:far
	extrn	PURGESWAPBLOCK:far
	extrn	RESTORE_CTRL_BREAK:far
	extrn	SETBLOCKSIZE:far
	extrn	SETPURGEPROC:far
	extrn	STRING_APPEND:far
	extrn	STRING_COPY:far
	extrn	STRING_LENGTH:far
	extrn	UNMANGLE:far
	extrn	YOMINITEXTHEAP:far
	extrn	YOM_SHUTDOWN:far
	extrn	YOM_STARTUP:far
ifdef	IDE
	extrn	BEGINLINKERMESSAGES:far
	extrn	SHOWLINKMODULE:far
	extrn	IDE_READ:far
	extrn	IDE_OPEN:far
	extrn	RTL_LSEEK:far
	extrn	IDE_CLOSE:far
	extrn	IDE_WRITE:far
	extrn	IDE_CREAT:far
	extrn	_REPORT_ERROR:far
	extrn	_REPORT_FATAL:far
	extrn	_REPORT_WARNING:far
	extrn	RESET_WARNINGS_TO_DEFAULT:far
	extrn	NO_ACTION:far
	extrn	SETCURJOB:far
	extrn	GETCURJOB:far
	extrn	YOMNEWJOB:far
	extrn	YOMFORGETJOB:far
	extrn	SWAPBLOCK:far
	extrn	UNSWAPBLOCK:far
	extrn	UNFIXHEAPNODE:far
	extrn	LOCKBLOCK:far
	extrn	SET_JUMP:far
	extrn	LONG_JUMP:far
	extrn	YOMSTUNBLOCK:far
	extrn	YOMUNSTUNBLOCK:far
	extrn	OVR_ENSURE_IMAGE_LOADED:far
	extrn	ALLOCLOCKEDLOW:far
endif
MESSAGES	segment para public 'MESSAGES'
	global	MESSAGE_TABLE:word
MESSAGES	ends
BUILTIN_TEXT	segment para public 'BUILTIN'
	global	BUILTIN_SYMBOLS:byte, PREDEFINED_NAMES:byte, S_BEGDATA:byte, S_BSS:byte, S_CODE:byte
	global	S_COMDEF:byte, S_DEBSYM:byte, S_DEBTYP:byte, S_DGROUP:byte, S_EDATA:byte
	global	S_END:byte, S_ENDCODE:byte, S_EXEDATE:byte, S_EXEINFO:byte, S_EXENAME:byte
	global	S_FAR_BSS:byte, S_FIARQQ:byte, S_FICRQQ:byte, S_FIDRQQ:byte, S_FIERQQ:byte
	global	S_FISRQQ:byte, S_FIWRQQ:byte, S_FJARQQ:byte, S_FJCRQQ:byte, S_FJSRQQ:byte
	global	S_GHOST:byte, S_LIBRARY:byte, S_OVERLAY_CLASS:byte, S_OVRINFO:byte, S_OVRPREPARE:byte
	global	S_OVRTRAP:byte, S_OVYDATA:byte, S_SEGTABEND:byte, S_SEGTABLE:byte, S_STACK:byte
	global	S_STUBSEG:byte, S_TEXT:byte, S_UNDERSCORE_WEP:byte, S_WEP:byte
BUILTIN_TEXT	ends
DGROUP	group	_DATA
_DATA	segment word public 'DATA'
	global	DGROUP_ENV_SEGMENT:word
_DATA	ends
_BSS	segment word public 'BSS'
	extrn	BREAK_PRESSED:word
_BSS	ends
ifdef	IDE
	extrn	LINKER_TABLES_SEGMENT:word, IDE_BP:word, LINKER_OWNER_TAG:word, TABLES_OWNER_TAG:word, IDE_OWNER_TAG:word
	extrn	OUTPUT_STARTED:byte, LINK_PARAMETERS:byte, LINKMODULE:word, MESSAGE_FILE:word, LINKLIMITNUMBER:word
	extrn	COMPILER_USE:byte, RTL_ERRNO:word, COMPILE_JMPBUF:byte, CTRL_C_PRESSED:word
endif
STACK_AREA	segment para stack 'STACK'
	global	STACK_LIMIT:byte
STACK_AREA	ends
TABLES_TEXT	segment para public 'TABLES'
	global	TABLES_START:byte
TABLES_TEXT	ends
ifdef	IDE
TABLES_SEGMENT	equ	<ss:LINKER_TABLES_SEGMENT>	; the selector of the linker's tables
else
TABLES_SEGMENT	equ	<cs:DATA_SEGMENT>
endif
; In the IDE a block of the tables can be swapped out. Loading its selector would be stopped by the processor, so the block is fetched first.
HOLDTAB	macro	ACTION, WHERE		; ACTION is LOCK_BUFFER or UNLOCK_BUFFER: keep the block at [WHERE] in memory, or let it go
	mov	ax, TABLES_SEGMENT
	mov	es, ax
	mov	ds, ax
	mov	di, WHERE
	call	ACTION
endm
LOADAT	macro	REGISTER			; REGISTER = the block whose selector is at [SI]
ifdef	IDE
	call	TOUCH_HEAP_BLOCK
endif
	mov	REGISTER, word ptr [si]
endm
TOUCHSEG	macro	WHERE			; the block whose selector is at [WHERE], an address with a register
ifdef	IDE
	push	si
	lea	si, [WHERE]
	call	TOUCH_HEAP_BLOCK
	pop	si
endif
	endm
TOUCHTAB	macro	WHERE			; the same for a variable
ifdef	IDE
	push	si
	mov	si, WHERE
	call	TOUCH_HEAP_BLOCK
	pop	si
endif
	endm
LOADSEG	macro	SREG, WHERE		; fetches the block and loads its selector
ifdef	IDE
	push	si
	lea	si, [WHERE]
	call	TOUCH_HEAP_BLOCK
	mov	SREG, word ptr [si]
	pop	si
else
	mov	SREG, word ptr [WHERE]
endif
	endm
LOADTAB	macro	SREG, WHERE		; the same for a variable
ifdef	IDE
	push	si
	mov	si, WHERE
	call	TOUCH_HEAP_BLOCK
	mov	SREG, word ptr [si]
	pop	si
else
	mov	SREG, word ptr ds:[WHERE]
endif
	endm
OUTCALL	macro	PROCEDURE		; a call out of the linker, with the IDE's DS and BP
ifdef	IDE
	push	ss
	pop	ds
	xchg	bp, ss:IDE_BP
	call	far ptr PROCEDURE
	xchg	bp, ss:IDE_BP
	mov	ds, ss:LINKER_TABLES_SEGMENT
else
	call	far ptr PROCEDURE
endif
	endm
PUSH_CONSTANT	macro	value		; pushes a number (the 8086 has no instruction for it); every register stays
	push	ax
	push	bp
	mov	bp, sp
	mov	word ptr [bp+2], value
	pop	bp
	endm

CODE_BEGIN	macro
ifdef	IDE
CODE0	segment byte public 'CODE'
else
CODE0	segment para public 'CODE'
endif
	assume	cs:CODE0, ds:nothing, es:nothing
	endm
CODE_END	macro
CODE0	ends
	endm
CODE_BEGIN
	include	ROUTINES.INC
CODE_END
