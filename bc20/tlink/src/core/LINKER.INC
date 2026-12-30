; LINKER.INC: what every module of the linker includes.
;
; The linker is Turbo Link 4.0 (Borland C++ 2.0). Four programs have it, and these files are the source of all four, and of the
; version before it, in three more:
;   TLINK.EXE;
;   TLINKX.OVY, the linker in protected mode: IFDEF TLINKX (../../../xloader/src/ovy/tlinkx);
;   the linker inside the IDE, BC.EXE: IFDEF IDE, a segment of its own with other places for the variables (TLVARS.INC);
;   the same in the protected-mode IDE, BCX.OVY: IFDEF BCX besides IDE;
;   Turbo Link 3.01, the TLINK.EXE of Turbo C++ 1.01: IFDEF TC101; and 3.00 of Turbo C++ 1.00: IFDEF TC100 besides TC101. It has no Windows or OS/2 programs (no NEWEXE, DEFFILE, REPORT and
;   LASTERR), no coverage information and no table of messages: the texts stand behind the calls (PUT_INLINE, FATAL_INLINE).
;   One module table and one segment table do what 4.0 has four pools and two tables for. TL3VARS.INC has its variables;
;   the linker inside the IDE of Turbo C++ 1.01, TC.EXE: IFDEF IDE besides TC101. It is Turbo Link 3.01 whose tables can move: each
;   use of one touches its block first (LOADTAB, LOADSEG). A message goes to the IDE's window by its number (DISPLAY_MESSAGE, STOP),
;   and as text to the map file. TL3IDE.INC has its variables.
; It is hand-written 286 assembler. The C++ name demangler (UNMANGLE.C), the run-time routines and the far-memory heap (heap/) are
; separate.
;
; Each line has its address: ;@nnnnn in the image of TLINK.EXE, ;=nnnnn in TLINKX.OVY, ;+nnnn in the segment of BC.EXE, and
; ;~nnnnn in the image of Turbo Link 3.01 for the lines that only it has.
; The few lines that only BCX.OVY has are without one.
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

; Names for two of these programs alone:
;   TL3: Turbo Link 3.01 (or 3.00) as a program of its own, not the one in Turbo C++ 1.01's IDE;
;   IDE3: Turbo Link 3.01 in the IDE of Turbo C++ 1.01, TC.EXE;
;   IDE4: the linker 4.0 in an IDE, BC.EXE or BCX.OVY.
ifdef	TC101
ifdef	IDE
IDE3	equ	1
else
TL3	equ	1
endif
else
ifdef	IDE
IDE4	equ	1
endif
endif

ifdef	TLINKX
	.286p
else
	.286
endif
	locals

	include	MESSAGES.INC

ifdef	IDE3
; STOP: message NUMBER with SIZE bytes of arguments, which are on the stack, and the end of the link
STOP	macro	number, size
ifb	<size>
	xor	cx, cx
else
	mov	cx, size
endif
	mov	ax, number
	jmp	FATAL_INLINE
endm
endif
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
ifndef	TL3
	extrn	F_LXMUL@:far
	extrn	STRING_LENGTH:far
	extrn	STRING_COPY:far
	extrn	STRING_APPEND:far
endif
	extrn	GATHER_ALL_FREE_SPACE:far
	extrn	POOL_INIT:far
	extrn	FREE_HANDLE_BLOCK:far
	extrn	SET_NODE_INFO:far
	extrn	HANDLE_IS_DISCARDED:far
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
ifdef	IDE3
	extrn	_REPORT_WARNING:far
else
	extrn	_ADD_WARNING_LINE:far
endif
	extrn	RESET_WARNINGS_TO_DEFAULT:far
	extrn	NO_ACTION:far
	extrn	SET_DEFAULT_OWNER_TAG:far
	extrn	GET_DEFAULT_OWNER_TAG:far
	extrn	ALLOCATE_OWNER_TAG:far
	extrn	FREE_OWNER_TAG:far
	extrn	HEAP_MODE_SET_BIT5:far
	extrn	FIX_HEAP_NODE_LOW:far
	extrn	SET_JUMP:far
	extrn	LONG_JUMP:far
	extrn	LOCK_HEAP_NODE:far
	extrn	UNLOCK_HEAP_NODE:far
	global	OVR_ENSURE_IMAGE_LOADED:far
endif

DGROUP	group	_DATA
ifdef	IDE	; as the C modules around it: a paragraph would move the data behind it
_DATA	segment word public 'DATA'
else
_DATA	segment para public 'DATA'
endif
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
	extrn	DEBUGLINKMODULESAVED:word
	extrn	CURRENT_FILE_NAME:word
	extrn	IDELINKLIMITNUMBER:word
	extrn	COMPILER_USE:byte
	extrn	FILEERROR:word
	extrn	ERROR_JUMP_BUFFER:byte
	extrn	CTRL_BREAK_SEEN:word
ifdef	IDE3
	extrn	FUNCTION_NAME_TEXT:dword
endif
; linkModule and linkLimitNumber of bc/src/include/MESSAGE.H, which has the reason for the longer names
LINKMODULE	equ	<DEBUGLINKMODULESAVED>
LINKLIMITNUMBER	equ	<IDELINKLIMITNUMBER>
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
; A pool's free pointer is loaded with LES. The block can be out of memory then. In real mode the segment that LES loads is only wrong,
; and it is loaded again after the block is there (RELOADSEG, RELOADTAB). In protected mode the selector of such a block is no longer
; valid, and LES would be stopped by the processor; so BCX.OVY fetches the block first (TOUCHSEG, TOUCHTAB). (The reason is inferred.)
TOUCHSEG	macro	WHERE
ifdef	BCX
	push	si
	lea	si, [WHERE]
	call	TOUCH_HEAP_BLOCK
	pop	si
endif
	endm
TOUCHTAB	macro	WHERE
ifdef	BCX
	push	si
	mov	si, WHERE
	call	TOUCH_HEAP_BLOCK
	pop	si
endif
	endm
RELOADSEG	macro	SREG, WHERE
ifdef	IDE
ifndef	BCX
	LOADSEG	SREG, <WHERE>
endif
endif
	endm
RELOADTAB	macro	SREG, WHERE
ifdef	IDE
ifndef	BCX
	LOADTAB	SREG, <WHERE>
endif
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
ifdef	IDE3
	jumps				; TASM's own form: a jump over a near one, also where a short one would just do
	JCC	WHERE
	nojumps
else
ifdef	IDE
	JNCC	$+5
	jmp	near ptr WHERE
else
	JCC	WHERE
endif
endif
	endm
JFAR4	macro	JCC, JNCC, WHERE	; the same where only Borland C++ 2.0's IDE has it out of reach
ifdef	IDE4
	JFAR	JCC, JNCC, WHERE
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


; The linker's own names (BUILTIN_SYMBOLS in LINK.ASM) are among the code in real mode. In both protected-mode programs they are a segment
; of their own. Why is not known: code can be read there too.
; NAMES_BEGIN, NAMES_END: around the names, in the code segment. NAMES_SEGMENT: their segment. NAMES_TO_ES: ES = their segment.
ifdef	TLINKX
NAMES_APART	equ	1
NAMES_SEGMENT	equ	197h	; its selector in TLINKX.OVY
BUILTIN_NAME_TEXT	segment para public 'CODE'
BUILTIN_NAME_TEXT	ends
endif
ifdef	BCX
NAMES_APART	equ	1
NAMES_SEGMENT	equ	<seg BUILTIN_SYMBOLS>
BUILTIN_NAME_TEXT	segment para public 'FAR_DATA'
BUILTIN_NAME_TEXT	ends
endif
ifndef	NAMES_APART
NAMES_SEGMENT	equ	<cs>
endif
NAMES_BEGIN	macro
ifdef	NAMES_APART
	CODE_END
BUILTIN_NAME_TEXT	segment
endif
	endm
NAMES_END	macro
ifdef	NAMES_APART
BUILTIN_NAME_TEXT	ends
	CODE_BEGIN
endif
	endm
NAMES_TO_ES	macro
ifdef	NAMES_APART
	mov	ax, NAMES_SEGMENT
	mov	es, ax
else
	push	cs
	pop	es
endif
	endm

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
