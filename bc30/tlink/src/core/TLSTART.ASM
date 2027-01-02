; TLSTART.ASM: the entry point, the memory and the order of the work: RUN calls the options, the memory set-up and the link.
	include	LINKER.INC
ifndef	IDE
	extrn	TABLES_START:byte
endif

BOSS_SERVICE	equ	0FB42h	; INT 2Fh: the services of BOSS, the DOS extender; BX the function
BOSS_GET_FAULT_HANDLER	equ	21h	; the handler of fault CX: AX:BX
BOSS_SET_FAULT_HANDLER	equ	22h	; make SI:DX the handler of fault CX; DX = 0 when done
GENERAL_PROTECTION	equ	0Dh
ENTRY_POINT	equ	<start>

_DATA	segment
DGROUP_ENV_SEGMENT	dw	0, 0	; the environment's segment: STARTUP; the second word is not used
_DATA	ends

CODE_BEGIN
; CORE_START: the first byte of the core: '$*$*$*' and the bytes after it. Only its segment is
; used (GET_OPTIONS stores it in DATA_SEGMENT_PTR+2; STARTUP first sets that to FFFFh).
CORE_START	db	'$*$*$*'
CORE_SIGNATURE	db	0, 13h, 0, 5, 'TLINK', 0
ifndef	IDE
DATA_SEGMENT	dw	TABLES_TEXT
; HOOK_GP_FAULT: when GP_HOOK_WANTED is 1 (it never is), ask BOSS for the handler of general protection faults, keep
; it, and put GP_FAULT_HANDLER there. CF set when BOSS refuses.
HOOK_GP_FAULT:	cmp	word ptr ds:[GP_HOOK_WANTED], 1
	jne	@@5
	mov	ax, BOSS_SERVICE
	mov	bx, BOSS_GET_FAULT_HANDLER
	mov	cx, GENERAL_PROTECTION
	int	2Fh
	cmp	dx, 0
	je	@@1
	jmp	@@2
@@1:	mov	word ptr ds:[OLD_GP_HANDLER_SEG], ax
	mov	word ptr ds:[OLD_GP_HANDLER_OFF], bx
	mov	ax, BOSS_SERVICE
	mov	bx, BOSS_SET_FAULT_HANDLER
	mov	cx, GENERAL_PROTECTION
	mov	si, cs
	mov	dx, offset GP_FAULT_HANDLER
	int	2Fh
	cmp	dx, 0
	jne	@@3
	clc
	ret
@@2:	stc
	ret
@@3:	cmp	dx, 4
	jne	@@4
	stc
	ret
@@4:	stc
@@5:	ret
; GP_FAULT_HANDLER: a general protection fault: the first time report "General error" with the place in the module
; being read; a fault in that ends the program with code 33h.
GP_FAULT_HANDLER:	push	ds
	push	ax
	mov	ds, word ptr cs:DATA_SEGMENT
	cmp	word ptr ds:[GP_FAULT_SEEN], 1
	je	@@2
	mov	word ptr ds:[GP_FAULT_SEEN], 1
	cmp	word ptr ds:[MODULE_NAME], -1
	je	@@2
	mov	ax, seg STACK_AREA
	mov	ss, ax
	mov	sp, 0A00h
	cmp	byte ptr ds:[LINK_PHASE], 2
	je	@@1
	mov	word ptr ds:[MESSAGE_IN_MODULE], 2
@@1:	xor	ax, ax
	push	ax
	mov	ax, M_GENERAL_ERROR
	push	ax
	call	FATAL
@@2:	mov	ax, 2
	push	ax
	call	PRINT_DOS_STRING
	mov	ax, 4C33h
	int	21h
; UNHOOK_GP_FAULT: give the handler that HOOK_GP_FAULT replaced back.
UNHOOK_GP_FAULT:	cmp	word ptr ds:[GP_HOOK_WANTED], 1
	jne	@@3
	mov	ax, BOSS_SERVICE
	mov	bx, BOSS_SET_FAULT_HANDLER
	mov	cx, GENERAL_PROTECTION
	mov	si, word ptr ds:[OLD_GP_HANDLER_SEG]
	mov	dx, word ptr ds:[OLD_GP_HANDLER_OFF]
	int	2Fh
	cmp	dx, 0
	jne	@@1
	clc
	ret
@@1:	cmp	dx, 4
	jne	@@2
	stc
	ret
@@2:	stc
@@3:	ret
endif
; SET_DEFAULTS: the option flags' defaults: exit code 0, map file on, debug off, module
; cache on, overlays and 32-bit off, EMS on, extended memory off, DOSSEG order on; clears
; FILE_COUNT, EXTERN_LIST_TAIL, LAST_SEGMENT_ENTRY and CURRENT_MODULE_NUMBER.
SET_DEFAULTS:	mov	byte ptr ds:[EXIT_CODE], 0
	mov	byte ptr ds:[MAP_FILE_WANTED], 1
	mov	byte ptr ds:[DEBUG_INFO_WANTED], 0
	mov	byte ptr ds:[KEEP_DEBUG_RECORDS], 0
ifndef	IDE
	mov	word ptr ds:[MODULE_CACHE_ENABLED], 1
	mov	byte ptr ds:[OVERLAYS_ENABLED], 0
	mov	byte ptr ds:[USE32_PROCESSING], 0
	mov	byte ptr ds:[EXT_MEMORY_ENABLED], 0
	mov	byte ptr ds:[EMS_ENABLED], 1
endif
	xor	ax, ax
	mov	word ptr ds:[FILE_COUNT], ax
	mov	word ptr ds:[EXTERN_LIST_TAIL], ax
	mov	word ptr ds:[LAST_SEGMENT_ENTRY], ax
	mov	word ptr ds:[CURRENT_MODULE_NUMBER], ax
	mov	word ptr ds:[RECORD_LENGTH], 0
	mov	word ptr ds:[MODULE_RECORD_POS], 0
	mov	word ptr ds:[MODULE_RECORD_POS+2], 0
	mov	byte ptr ds:[HONOR_DOSSEG], 1
	ret
; RUN: the banner, the options (GET_OPTIONS), the memory set-up, then the link itself
; (PERFORM_LINK).
RUN:	call	SET_DEFAULTS
	mov	word ptr ds:[OUTPUT_POINTER], OUTPUT_BUFFER
ifdef	IDE
	call	GET_OPTIONS
	or	ax, ax
	je	@@0
	xor	cx, cx
	push	cx
	push	ax
	call	FATAL
@@0:
else
	call	BEGIN_CONSOLE_COPY
	call	PUT_INLINE
	db	14h, 'Turbo Link  Version '
	call	PUT_INLINE
	db	3, '5.0'
	call	PUT_INLINE
	db	29h, ' Copyright (c) 1991 Borland International'
	call	END_LINE
	call	END_CONSOLE
	call	GET_OPTIONS
endif
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1
	jne	@@1
	cmp	byte ptr ds:[FULL_DEBUG_OPTION], 0
	je	@@1
	mov	byte ptr ds:[FULL_DEBUG_OPTION], 0
	xor	ax, ax
	push	ax
	mov	ax, M_COM_DEBUG_IGNORED
	push	ax
	call	WARNING
@@1:	mov	al, byte ptr ds:[FULL_DEBUG_OPTION]
	mov	byte ptr ds:[DEBUG_INFO_WANTED], al
	mov	byte ptr ds:[KEEP_DEBUG_RECORDS], al
ifndef	IDE
	mov	al, byte ptr ds:[USE32_PROCESSING]
	cbw
	shl	ax, 1
	mov	word ptr ds:[USE32_OFFSET_EXTRA], ax
	shl	ax, 1
	mov	word ptr ds:[USE32_DWORD_EXTRA], ax
endif
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 0
	jne	@@2
	mov	byte ptr ds:[OUTPUT_PLATFORM], 1
@@2:	xor	ax, ax
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 1
	je	@@3
	inc	ax
@@3:	mov	byte ptr ds:[NEW_EXE_OUTPUT], al
	call	MAKE_FILE_TABLE
ifdef	IDE
	inc	ss:OUTPUT_STARTED
else
	call	INIT_MEMORY
endif
	call	TAKE_DEFINITION_FILE
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 0
	jne	@@4
	mov	byte ptr ds:[OUTPUT_FILE_KIND], 2
@@4:	xor	ax, ax
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2
	jb	@@5
	inc	ax
@@5:	mov	byte ptr ds:[NEW_EXE_OUTPUT], al
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1
	je	@@6
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 0
@@6:	call	PERFORM_LINK
	ret
ifndef	IDE
; SHUTDOWN: give back the EMS and extended memory the heap took.
SHUTDOWN:	cmp	word ptr ds:[HEAP_BANKS_STARTED], 1
	jne	@@1
	call	far ptr CLOSEHEAP
	call	far ptr YOM_SHUTDOWN
@@1:	ret
; MSG_NO_MEMORY: printed with int 21h/09h when DOS cannot give TLINK its tables.
MSG_NO_MEMORY	db	'Not enough memory', 0Dh, 0Ah, '$'
; INIT_MEMORY: start the heap (YOM_STARTUP, with FAIL_OUT_OF_MEMORY as its hook) on all the memory it can get;
; FAIL_OUT_OF_MEMORY if that fails. Sets HEAP_BANKS_STARTED for SHUTDOWN. EXT_MEMORY_ENABLED and EMS_ENABLED (/yx, /ye)
; no longer matter here.
INIT_MEMORY:	mov	ax, word ptr ds:[TABLE_ALLOC_PTR]
	add	ax, 0Fh
	mov	cl, 4
	shr	ax, cl
	sub	word ptr ds:[HEAP_PARAGRAPHS], ax
	mov	ax, -1
	push	ax
	push	ax
	push	ax
	push	ax
	inc	ax
	push	ax
	mov	ax, 14h
	push	ax
	xor	ax, ax
	push	ax
	mov	ax, 80h
	push	ax
	push	cs
	mov	ax, offset FAIL_OUT_OF_MEMORY
	push	ax
	xor	ax, ax
	push	ax
	push	ax
	call	far ptr YOM_STARTUP
	and	ax, ax
	je	@@1
	call	FAIL_OUT_OF_MEMORY
@@1:	push	ax
	push	ax
	push	ax
	push	ax
	call	far ptr YOMINITEXTHEAP
	mov	word ptr ds:[HEAP_BANKS_STARTED], 1
	ret
; FAIL_NOT_ENOUGH_MEMORY: "Not enough memory"; nothing calls this.
FAIL_NOT_ENOUGH_MEMORY:	xor	ax, ax
	push	ax
	mov	ax, M_NOT_ENOUGH_MEMORY
	push	ax
	call	FATAL
; STARTUP: keep the environment segment (DGROUP:0) and the PSP, set DS to TLINK's
; tables, hook Ctrl-Break (HOOK_CTRL_BREAK).
STARTUP:	mov	ax, _DATA
	mov	ds, ax
	mov	ax, word ptr es:[PSP_ENVIRONMENT]
	mov	word ptr ds:[DGROUP_ENV_SEGMENT], ax
	mov	ax, TABLES_TEXT
	mov	ds, ax
	mov	word ptr ds:[PSP_SEGMENT], es
	mov	word ptr ds:[CMDLINE_TAIL_OFFSET], 80h
	xor	ax, ax
	mov	word ptr ds:[HEAP_BANKS_STARTED], ax
	dec	ax
	mov	word ptr ds:[DATA_SEGMENT_PTR], ax
	mov	word ptr ds:[DATA_SEGMENT_PTR+2], ax
	PUSH_CONSTANT	<0>
	PUSH_CONSTANT	<0>
	call	far ptr HOOK_CTRL_BREAK
	add	sp, 4
	call	HOOK_GP_FAULT
	mov	es, word ptr ds:[PSP_SEGMENT]
	mov	bx, word ptr es:[PSP_MEMORY_TOP]
	ret
; CHECK_MEMORY: the variables take the first TLBSS_SIZE bytes of the tables segment; ALLOC_NEAR_BYTES gives out the rest.
CHECK_MEMORY:	mov	word ptr ds:[TABLE_ALLOC_PTR], TLBSS_SIZE
	mov	ax, word ptr ds:[TABLE_ALLOC_PTR]
	add	ax, TABLES_SIZE-TLBSS_SIZE
	mov	word ptr ds:[TABLE_ALLOC_LIMIT], ax
	ret
; CLEAR_TABLES: fill the tables with FFFFh ("none") and a few with 0.
CLEAR_TABLES:	push	ds
	pop	es
	mov	ax, 0FFFFh
	mov	di, HEAP_BANKS_STARTED
	mov	cx, OLD_GP_HANDLER_OFF
	sub	cx, di
	shr	cx, 1
	rep	stosw
	mov	di, CMDLINE_INDEX
	mov	cx, FAR_CALL_CARRY_BYTES
	sub	cx, di
	shr	cx, 1
	rep	stosw
	mov	di, LAST_LIST_LENGTH+2
	mov	cx, TLBSS_SIZE
	sub	cx, di
	shr	cx, 1
	rep	stosw
	xor	ax, ax
	mov	di, DEBUG_RECORD
	mov	cx, HAS_SCOPE_CLASSES
	sub	cx, di
	shr	cx, 1
	rep	stosw
	ret
; CLOSE_FILES: close the map file and the output file.
CLOSE_FILES:	mov	bx, word ptr ds:[MAP_FILE_HANDLE]
	call	CLOSE_FILE
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]
	call	CLOSE_FILE
	ret
; start: the entry point (LINKER.INC has the flow).
start:	cld
	call	STARTUP
	call	CHECK_MEMORY
	call	CLEAR_TABLES
	call	RUN
	call	CLOSE_FILES
	call	SHUTDOWN
	PUSH_CONSTANT	<0>
	PUSH_CONSTANT	<0>
	call	far ptr RESTORE_CTRL_BREAK
	add	sp, 4
	call	UNHOOK_GP_FAULT
	mov	al, byte ptr ds:[EXIT_CODE]
	mov	ah, 4Ch
	int	21h
endif
; LIB_EXTENSION: the default extension of a library.
LIB_EXTENSION	db	'.lib'
ifndef	IDE
; FAIL_OUT_OF_MEMORY: the heap's hook: report what TLINK holds (DATA_REPORT) and stop with
; "Out of memory".
FAIL_OUT_OF_MEMORY:	mov	ds, word ptr cs:DATA_SEGMENT
	call	DATA_REPORT
	xor	ax, ax
	push	ax
	mov	ax, M_OUT_OF_MEMORY
	push	ax
	call	FATAL
endif
CODE_END
ifdef	IDE
	end
else
	end	start
endif
