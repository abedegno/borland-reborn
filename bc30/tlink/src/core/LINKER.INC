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
STACK_AREA	segment para stack 'STACK'
	global	STACK_LIMIT:byte
STACK_AREA	ends
TABLES_TEXT	segment para public 'TABLES'
	global	TABLES_START:byte
TABLES_TEXT	ends
TABLES_SEGMENT	equ	<cs:DATA_SEGMENT>
PUSH_CONSTANT	macro	value		; pushes a number (the 8086 has no instruction for it); every register stays
	push	ax
	push	bp
	mov	bp, sp
	mov	word ptr [bp+2], value
	pop	bp
	endm

CODE_BEGIN	macro
CODE0	segment para public 'CODE'
	assume	cs:CODE0, ds:nothing, es:nothing
	endm
CODE_END	macro
CODE0	ends
	endm
CODE_BEGIN
	include	ROUTINES.INC
CODE_END
