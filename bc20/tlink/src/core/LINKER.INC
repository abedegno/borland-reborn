; LINKER.INC: what every module of the linker includes.
;
; The linker is Turbo Link 4.0 (Borland C++ 2.0). Three programs have it, and these files are the source of all three:
;   TLINK.EXE;
;   TLINKX.OVY, the linker in protected mode: IFDEF TLINKX (../../../xloader/src/ovy/tlinkx);
;   the linker inside the IDE, BC.EXE: IFDEF IDE, a segment of its own with other places for the variables (TLVARS.INC).
; It is hand-written 286 assembler. The C++ name demangler (UNMANGLE.C), the run-time routines and the far-memory heap (heap/) are
; separate.
;
; Each line has its address: ;@nnnnn in the image of TLINK.EXE, ;=nnnnn in TLINKX.OVY, ;+nnnn in the segment of BC.EXE.
; tools/asmcheck.py compares every line with TLINK.EXE.
;
; The modules, in TLINK.EXE's order: TLSTART, CMDLINE, PASS1, PASS2, EXTDICT, DEBUGINF, POOLS, LINK, SUPPORT, TEXTOUT, NEWEXE, DEFFILE,
; REPORT, LASTERR; in the IDE without CMDLINE and EXTDICT, and with IDEHOST before LASTERR and REPORT. The borders are Borland's as
; far as they can be seen: a module starts at a paragraph in TLINK.EXE, and only public names are used from outside. The names of the
; files are ours.
;
; Data: DS is the linker's tables (7AC0h bytes, cleared by CLEAR_TABLES; the variables are in TABLES.INC). TLDATA.ASM has the
; messages. Names, segments, modules and the like live in the far heap and are reached through handles; RECORDS.INC has their
; records. The arguments and locals of a routine that uses BP are named above it, for [bp+NAME].
;
; The flow: start -> STARTUP, CHECK_MEMORY, CLEAR_TABLES, RUN (banner, GET_OPTIONS, INIT_MEMORY, PERFORM_LINK), CLOSE_FILES, SHUTDOWN, exit
; with the code in [EXIT_CODE]. PERFORM_LINK reads every object module twice: pass 1 (PASS1_RECORDS) collects names, segments and groups,
; the layout is fixed, pass 2 (PASS2_RECORDS) writes the data with its fixups applied (FIXUP_LOCATIONS). COMENT records go on to
; the class tables (PASS1_COMENT_CLASSES, PASS2_COMENT_CLASSES). A Windows or OS/2 link reads a module definition file (DEFFILE).
;
; Output (the map file, and the console for the banner and messages) goes through a buffer: EMIT_CHAR and the rest of TEXTOUT,
; WRITE_OUT_OUTPUT. Messages go through FATAL, ERROR and WARNING with a message number and arguments.

ifdef	TLINKX
	.286p
else
	.286
endif
	locals

	include	MESSAGES.INC
	include	TABLES.INC
	include	RECORDS.INC

ifdef	TLINKX
CGROUP	group	CORE_TEXT
	include	SELECTOR.INC
DGROUP	group	_DATA
_DATA	segment para public 'CODE'
	extrn	ACTIVE_HEAP:word
_DATA	ends
endif
ifndef	TLINKX	; SELECTOR.INC has these for TLINKX
	extrn	UNMANGLE:far
	extrn	F_LXMUL@:far
	extrn	STRING_LENGTH:far
	extrn	STRING_COPY:far
	extrn	STRING_APPEND:far
	extrn	GATHER_ALL_FREE_SPACE:far
	extrn	POOL_INIT:far
	extrn	FREE_HANDLE_BLOCK:far
	extrn	SET_NODE_INFO:far
	extrn	HANDLE_IN_BANK_5:far
	extrn	INIT_HEAP:far
	extrn	SHUTDOWN_HEAP_BANKS:far
	extrn	HEAP_SPACE_BELOW_LIMIT:far
	extrn	INIT_EMS_BANK:far
	extrn	INIT_EXT_BANK:far
	extrn	RESIZE_POOL_BLOCK:far
	extrn	HEAP_MODE_SET_BIT13:far
	extrn	HEAP_MODE_SET_BITS56:far

ifdef	IDE
	extrn	UNFIXHEAPNODE:far
	extrn	POOL_INIT_LOW:far
	extrn	BEGINLINKERMESSAGES:far
	extrn	SHOWLINKMODULE:far
	extrn	IDE_READ:far
	extrn	IDE_OPEN:far
	extrn	IDE_LSEEK:far
	extrn	IDE_CLOSE:far
	extrn	IDE_WRITE:far
	extrn	IDE_CREATE:far
	extrn	_REPORT_ERROR:far
	extrn	_REPORT_FATAL:far
	extrn	_ADD_WARNING_LINE:far
	extrn	RESET_WARNINGS_TO_DEFAULT:far
	extrn	NO_ACTION:far
	extrn	SET_DEFAULT_OWNER_TAG:far
	extrn	GET_DEFAULT_OWNER_TAG:far
	extrn	ALLOCATE_OWNER_TAG:far
	extrn	FREE_OWNER_TAG:far
	extrn	HEAP_MODE_SET_BIT5:far
	extrn	FIX_HEAP_NODE_LOW:far
	extrn	C45_SETJUMP:far
	extrn	C45_LONGJUMP:far
	extrn	LOCK_HEAP_NODE:far
	extrn	UNLOCK_HEAP_NODE:far
	extrn	OVR_ENSURE_IMAGE_LOADED:far
endif

DGROUP	group	_DATA
_DATA	segment para public 'DATA'
	extrn	ACTIVE_HEAP:word
_DATA	ends
endif


; The linker of the IDE (BC.EXE, assembled with /dIDE) keeps its tables' blocks in the heap, where they can move, so a segment
; is asked for before each use. It also has the IDE's DS and BP to put back around a call out of this segment.
ifdef	IDE
; in DGROUP: the tables, and SP of STARTLINKER, which is BP for the functions of the IDE that the linker calls
	extrn	LINKER_TABLES_SEGMENT:word
	extrn	IDE_BP:word
	extrn	LINKER_OWNER_TAG:word
	extrn	TABLES_OWNER_TAG:word
	extrn	IDE_OWNER_TAG:word
	extrn	OUTPUT_STARTED:byte
	extrn	LINK_PARAMETERS:byte
	extrn	LINKMODULE:word
	extrn	CURRENT_FILE_NAME:word
	extrn	LINKLIMITNUMBER:word
	extrn	COMPILER_USE:byte
	extrn	FILEERROR:word
	extrn	ERROR_JUMP_BUFFER:byte
	extrn	CTRL_BREAK_SEEN:word
TABLES_SEGMENT	equ	<ss:LINKER_TABLES_SEGMENT>	; paragraph of the linker's tables
else
TABLES_SEGMENT	equ	<cs:DATA_SEGMENT>
endif
LOADSEG	macro	SREG, WHERE		; SREG = the segment word at [WHERE], an address with a register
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
OUTCALL	macro	PROCEDURE		; a call out of the linker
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
JFAR	macro	JCC, JNCC, WHERE	; a conditional jump that is out of reach in the IDE
ifdef	IDE
	JNCC	$+5
	jmp	near ptr WHERE
else
	JCC	WHERE
endif
	endm
JMPN	macro	WHERE			; a jump that is short in TLINK.EXE only
ifdef	IDE
	jmp	near ptr WHERE
else
	jmp	short WHERE
endif
	endm
JMPS	macro	WHERE			; a jump that is short in the IDE only
ifdef	IDE
	jmp	short WHERE
else
	jmp	near ptr WHERE
endif
	endm


	global	MESSAGE_TABLE:word	; TLDATA.ASM

; The code segment. TLINK's modules start at a paragraph, the IDE's do not. TLDATA.ASM has nothing in it, but this include file opens
; it there too, and so the code of TLINKX.OVY goes on to the next paragraph.
CODE_BEGIN	macro
ifdef	TLINKX
CORE_TEXT	segment para public 'CODE'
	assume	cs:CGROUP
else
ifdef	IDE
CODE0	segment byte public 'CODE'
else
CODE0	segment para public 'CODE'
endif
	assume	cs:CODE0
endif
	endm
CODE_END	macro
ifdef	TLINKX
CORE_TEXT	ends
else
CODE0	ends
endif
	endm

CODE_BEGIN
	include	ROUTINES.INC
CODE_END
