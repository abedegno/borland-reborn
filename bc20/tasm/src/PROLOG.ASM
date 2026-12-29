; PROLOG.ASM: what is written for a procedure and at the ends of a module: the entry and exit code
; of PROC and RET by language (EMIT_PROLOG, EMIT_EPILOG, as source lines that are queued), .STARTUP,
; PUBLIC names, and the values that END, ORG, ASSUME and = take.
	.286
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
CODE0	segment byte public 'CODE'
CODE0	ends
DATA	segment byte public 'DATA'
DATA	ends
BSS	segment byte public 'BSS'
BSS	ends
DGROUP	group	DATA,BSS
; what this module gives the others
	public	EMIT_PROLOG, PROLOG_WINDOWS, PROLOG_ODDNEAR, PROLOG_ODDFAR, PROLOG_NORMAL, EMIT_EPILOG
	public	EPILOG_WINDOWS, EPILOG_ODDNEAR, EPILOG_ODDFAR, EPILOG_NORMAL, EMIT_STARTUP, EMIT_STARTUP_END
	public	MAKE_PUBLICDLL, MAKE_PUBLIC, PUBLIC_SYMBOL_ITEM, PUBLICDLL_SYMBOL_ITEM
	public	REFERENCED_SYMBOL_ITEM, FRAME_ITEM_OPERAND, NUMBER_EQUALS_VALUE, EQUALS_VALUE
	public	NUMERIC_EQU_VALUE, ASSUME_ITEM_VALUE, END_START_ADDRESS, NO_START_ADDRESS, ORG_ADDRESS
	public	OPERAND_VALUE, OPERAND_COUNT, TYPE_OPERAND
; routines of the other modules
	extrn	ADD_OBJ_PUBLIC:near, ADD_OBJ_PUBLICDLL:near, ADD_OBJ_PUBLIC_REF:near, CHECK_EQUATE_NAME:near
	extrn	CHECK_NO_REGISTERS:near, CHECK_NUMERIC_EQUATE_NAME:near, CHECK_REGISTER_NAME:near
	extrn	COPY_STRING_NO_END:near, COPY_SYMBOL_NAME:near, DEFINE_EQUALS_VALUE:near
	extrn	DEFINE_NUMERIC_EQUATE:near, DEFINE_SEGREG_ASSUME:near, ERROR_CLEAR_REGISTERS:near
	extrn	ERROR_REPORT:near, ERROR_REPORT_CLEAR:near, LIST_EQUATE_IF:near, MARK_PUBLIC:near
	extrn	MARK_PUBLICDLL:near, NEED_ABSOLUTE:near, NEED_PLAIN_VALUE:near, NEED_POINTER:near
	extrn	NEED_SCALAR:near, NEW_OPERAND:near, NOTE_START_ADDRESS:near, OPERAND_AS_POINTER:near
	extrn	OPERAND_VALUE_FORM:near, PUT_HEX_WORD:near, RESOLVE_OPERAND:near, SEGMENT_AND_GROUP:near
	extrn	SYMBOL_KIND:near, TERM_SYMBOL:near, WARN_NEEDS_BRACKETS:near, XREF_DEF_IF_LISTING:near
	extrn	XREF_NOTE_USE:near
	extrn	PUSH_SOURCE:far, QUEUE_TEXT_LINE:far, START_QUEUED_TEXT:far, UNLIST_LINE_ALWAYS:far
; the variables and tables of DATA.ASM this module uses
	extrn	CURRENT_SEGMENT:abs, END_NAME:abs, EPILOG_HANDLERS:abs, EPILOG_LOCALS_LINES:abs
	extrn	EPILOG_RET_VALUE:abs, EPILOG_WINDOWS_LINES:abs, FIRST_REGISTER_SYMBOL:abs
	extrn	GENERATED_LINE:abs, LEFT_OPERAND:abs, LINES_ODD_EPILOG:abs, LINE_BUFFER:abs
	extrn	LINE_STATUS_FLAGS:abs, LISTING_FLAGS:abs, MODEL_AND_LANGUAGE:abs, MODE_FLAGS:abs
	extrn	PASS_FLAGS:abs, PROCBEGIN_NAME:abs, PROCEND_NAME:abs, PROC_ARG_SIZE:abs
	extrn	PROC_LANGUAGE_FLAGS:abs, PROC_LOCAL_SIZE:abs, PROLOG_ENTERW_VALUE:abs
	extrn	PROLOG_FRAME_LINES:abs, PROLOG_HANDLERS:abs, PROLOG_INC_BP_LINES:abs
	extrn	PROLOG_SUB_SP_VALUE:abs, PROLOG_WINDOWS_LINES:abs, RADIX_AND_STACK_FLAGS:abs
	extrn	STARTUP_DS_LINES:abs, STARTUP_LABEL_LINES:abs, STARTUP_NAME:abs, STARTUP_SS_286_LINES:abs
	extrn	STARTUP_SS_LINES:abs, STARTUP_TINY_LINES:abs, TXT_END_STARTUP:abs, TXT_ENTERW:abs
	extrn	TXT_LEAVEW:abs, TXT_MOV_SP_BP:abs, TXT_POP:abs, TXT_POP_BP:abs, TXT_PUSH:abs, TXT_RET:abs
	extrn	TXT_SUB_SP:abs, USES_COUNT:abs, USES_REGISTERS:abs
CODE0	segment byte public 'CODE'
	assume	cs:CODE0
; EMIT_PROLOG: a procedure's entry code, queued as source lines read from "PROCBEGIN"
; (UNLIST_LINE_ALWAYS first when PASSF_LISTONLY and LISTF_MACROS): for a procedure with a
; language (PROCF_LANGUAGE_GIVEN) by its prolog type (PROLOG_BY_TYPE, PROLOG_HANDLERS); in every
; case the current line (LINE_BUFFER) is queued after it and the queued text started
; (QUEUE_AND_START_LINE).
EMIT_PROLOG:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@1
	test	word ptr ds:[LISTING_FLAGS], LISTF_MACROS
	je	@@1
	call	far ptr UNLIST_LINE_ALWAYS
@@1:	push	ss
	pop	es
	mov	di, PROCBEGIN_NAME
	mov	cx, 9
	call	far ptr PUSH_SOURCE
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_LANGUAGE_GIVEN
	jne	PROLOG_BY_TYPE
; QUEUE_AND_START_LINE: the text line at LINE_BUFFER queued and its assembly started.
QUEUE_AND_START_LINE:	mov	bx, LINE_BUFFER
	call	far ptr QUEUE_TEXT_LINE
	call	far ptr START_QUEUED_TEXT
	ret
; PROLOG_BY_TYPE: the entry code by the procedure's prolog type (PROC_LANGUAGE_FLAGS: NORMAL,
; WINDOWS, ODDNEAR, ODDFAR; PROLOG_HANDLERS).
PROLOG_BY_TYPE:	mov	al, byte ptr ds:[PROC_LANGUAGE_FLAGS]
	and	ax, 7
	shl	ax, 1
	mov	bx, ax
	jmp	word ptr [bx+PROLOG_HANDLERS]
; PROLOG_WINDOWS: a WINDOWS procedure's entry: a far one gets the Windows entry lines, then the
; locals;
; a near one the normal entry.
PROLOG_WINDOWS:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	je	PROLOG_NORMAL
	mov	bx, PROLOG_WINDOWS_LINES
	call	QUEUE_TEXT_LINES
	jmp	short PROLOG_LOCALS
; PROLOG_ODDNEAR: an ODDNEAR procedure's entry: INC BP and the frame for a near one, the plain frame
; for a far one.
PROLOG_ODDNEAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	jne	PROLOG_FRAME
	jmp	short PROLOG_INC_BP
; PROLOG_ODDFAR: an ODDFAR procedure's entry: INC BP and the frame for a far one, the plain frame
; for a near one.
PROLOG_ODDFAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	je	PROLOG_FRAME
; PROLOG_INC_BP: queue INC BP / PUSH BP / MOV BP,SP, then the locals and USES registers.
PROLOG_INC_BP:	mov	bx, PROLOG_INC_BP_LINES
	call	QUEUE_TEXT_LINES
	jmp	short PROLOG_LOCALS
; PROLOG_NORMAL, PROLOG_WINDOWS, PROLOG_ODDNEAR, PROLOG_ODDFAR: a procedure's entry code, as
; source lines queued for assembly: NORMAL PUSH BP / MOV BP,SP (ENTERW n,0 for 186 or later code,
; which also makes the locals' space) when it has arguments or locals; WINDOWS for a far procedure
; PUSH DS / POP AX / XCHG AX,AX / INC BP / PUSH BP / MOV BP,SP / PUSH DS / MOV DS,AX (a near one
; as NORMAL); ODDNEAR and ODDFAR INC BP before the frame for a near or far procedure (the plain
; frame for the other distance); then the locals' space and the USES registers.
PROLOG_NORMAL:	mov	ax, word ptr ds:[PROC_ARG_SIZE]
	or	ax, word ptr ds:[PROC_ARG_SIZE+2]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	je	PROLOG_USES
; PROLOG_FRAME: queue PUSH BP / MOV BP,SP (or ENTERW for 186 or later code, MODEF_P186, set by
; .186 and later), then the locals and USES registers.
PROLOG_FRAME:	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	jne	PROLOG_ENTERW
	mov	bx, PROLOG_FRAME_LINES
	call	QUEUE_TEXT_LINES
; PROLOG_LOCALS, PROLOG_ENTERW, PROLOG_USES: SUB SP for the locals (or ENTERW), then a PUSH for
; each USES register.
PROLOG_LOCALS:	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	je	PROLOG_USES
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]
	push	ss
	pop	es
	mov	di, PROLOG_SUB_SP_VALUE
	call	PUT_HEX_WORD
	mov	bx, TXT_SUB_SP
	call	far ptr QUEUE_TEXT_LINE
	jmp	short PROLOG_USES
PROLOG_ENTERW:	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]
	push	ss
	pop	es
	mov	di, PROLOG_ENTERW_VALUE
	call	PUT_HEX_WORD
	mov	bx, TXT_ENTERW
	call	far ptr QUEUE_TEXT_LINE
PROLOG_USES:	mov	bx, USES_REGISTERS
	mov	cl, byte ptr ds:[USES_COUNT]
	xor	ch, ch
	jcxz	@@2
@@1:	push	cx
	push	ss
	pop	es
	mov	di, GENERATED_LINE
	mov	si, TXT_PUSH
	call	COPY_STRING_NO_END
	mov	ax, word ptr [bx]
	push	bx
	call	COPY_SYMBOL_NAME
	mov	al, CR
	stosb
	mov	bx, GENERATED_LINE
	call	far ptr QUEUE_TEXT_LINE
	pop	bx
	pop	cx
	inc	bx
	inc	bx
	loop	@@1
@@2:	jmp	QUEUE_AND_START_LINE
; EMIT_EPILOG: a RET without an operand in a procedure with a language replaced by its exit code,
; queued as source lines read from "PROCEND": the USES registers popped in reverse order, the
; frame removed by the prolog type (EPILOG_HANDLERS), then RET n (EPILOG_RET: n the arguments'
; size when the procedure pops them, PROCF_CALLEE_POPS, else 0) and the queued text started.
EMIT_EPILOG:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@1
	test	word ptr ds:[LISTING_FLAGS], LISTF_MACROS
	je	@@1
	call	far ptr UNLIST_LINE_ALWAYS
@@1:	push	ss
	pop	es
	mov	di, PROCEND_NAME
	mov	cx, 7
	call	far ptr PUSH_SOURCE
	mov	bx, USES_REGISTERS
	mov	cl, byte ptr ds:[USES_COUNT]
	xor	ch, ch
	jcxz	@@3
	add	bx, cx
	add	bx, cx
@@2:	dec	bx
	dec	bx
	push	cx
	push	ss
	pop	es
	mov	di, GENERATED_LINE
	mov	si, TXT_POP
	call	COPY_STRING_NO_END
	mov	ax, word ptr [bx]
	push	bx
	call	COPY_SYMBOL_NAME
	mov	al, 0Dh
	stosb
	mov	bx, GENERATED_LINE
	call	far ptr QUEUE_TEXT_LINE
	pop	bx
	pop	cx
	loop	@@2
@@3:	mov	al, byte ptr ds:[PROC_LANGUAGE_FLAGS]
	and	ax, 7
	shl	ax, 1
	mov	bx, ax
	jmp	word ptr [bx+EPILOG_HANDLERS]
; EPILOG_WINDOWS: the exit code of a WINDOWS procedure.
EPILOG_WINDOWS:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	je	EPILOG_NORMAL
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	je	@@4
	mov	bx, EPILOG_LOCALS_LINES
	call	QUEUE_TEXT_LINES
@@4:	mov	bx, EPILOG_WINDOWS_LINES
	call	QUEUE_TEXT_LINES
	jmp	short EPILOG_RET
; EPILOG_ODDNEAR: an ODDNEAR procedure's exit: the odd frame removed for a near one, the plain frame
; for a far one.
EPILOG_ODDNEAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	jne	EPILOG_FRAME
	jmp	short EPILOG_ODD
; EPILOG_ODDFAR: an ODDFAR procedure's exit: the odd frame removed for a far one, the plain frame
; for a near one.
EPILOG_ODDFAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	je	EPILOG_FRAME
; EPILOG_ODD: queue MOV SP,BP (when there are locals), POP BP / DEC BP, then EPILOG_RET.
EPILOG_ODD:	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	je	@@1
	mov	bx, TXT_MOV_SP_BP
	call	far ptr QUEUE_TEXT_LINE
@@1:	mov	bx, LINES_ODD_EPILOG
	call	QUEUE_TEXT_LINES
	jmp	short EPILOG_RET
; EPILOG_NORMAL, EPILOG_ODDNEAR, EPILOG_ODDFAR: the exit code for each prolog type (POP BP,
; DEC BP for an odd frame), then EPILOG_RET.
EPILOG_NORMAL:	mov	ax, word ptr ds:[PROC_ARG_SIZE]
	or	ax, word ptr ds:[PROC_ARG_SIZE+2]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	je	EPILOG_RET
; EPILOG_FRAME: queue MOV SP,BP (with locals) and POP BP, or LEAVEW for 186 or later code
; (MODEF_P186, set by .186 and later); EPILOG_RET then queues RET (with the argument size when
; the callee pops) and starts the queued text.
EPILOG_FRAME:	test	byte ptr ds:[MODE_FLAGS], MODEF_P186
	jne	@@2
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	je	@@1
	mov	bx, TXT_MOV_SP_BP
	call	far ptr QUEUE_TEXT_LINE
@@1:	mov	bx, TXT_POP_BP
	call	far ptr QUEUE_TEXT_LINE
	jmp	short EPILOG_RET
@@2:	mov	bx, TXT_LEAVEW
	call	far ptr QUEUE_TEXT_LINE
EPILOG_RET:	xor	ax, ax
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_CALLEE_POPS
	je	@@1
	mov	ax, word ptr ds:[PROC_ARG_SIZE]
@@1:	push	ss
	pop	es
	mov	di, EPILOG_RET_VALUE
	call	PUT_HEX_WORD
	mov	bx, TXT_RET
	call	far ptr QUEUE_TEXT_LINE
	call	far ptr START_QUEUED_TEXT
	ret
; EMIT_STARTUP, EMIT_STARTUP_END: STARTUPCODE's lines, queued from the source "STARTUP" and
; started: in the tiny model ORG 100h and the label @Startup; with MODELF_TCHUGE only
; the label; otherwise the label, DS loaded with @data and, unless the stack is FARSTACK
; (RSF_FARSTACK), SS made DGROUP with SP adjusted (SHL BX,4 for 186 or later code;
; else four SHL BX,1, then MOV SS,DX / ADD SP,BX between CLI and STI); EMIT_STARTUP_END queues END
; @Startup at the end of the source.
EMIT_STARTUP:	push	ss
	pop	es
	mov	di, STARTUP_NAME
	mov	cx, 7
	call	far ptr PUSH_SOURCE
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TINY
	mov	bx, STARTUP_TINY_LINES
	jne	@@1
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TCHUGE
	mov	bx, STARTUP_LABEL_LINES
	jne	@@1
	mov	bx, STARTUP_DS_LINES
	call	QUEUE_TEXT_LINES
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FARSTACK
	jne	@@2
	mov	bx, STARTUP_SS_LINES
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	@@1
	mov	bx, STARTUP_SS_286_LINES
@@1:	call	QUEUE_TEXT_LINES
@@2:	call	far ptr START_QUEUED_TEXT
	ret
EMIT_STARTUP_END:	push	ss
	pop	es
	mov	di, END_NAME
	mov	cx, 3
	call	far ptr PUSH_SOURCE
	mov	bx, TXT_END_STARTUP
	call	far ptr QUEUE_TEXT_LINE
	call	far ptr START_QUEUED_TEXT
	ret
; QUEUE_TEXT_LINES: QUEUE_TEXT_LINE for each line of the zero-ended list of strings at BX.
QUEUE_TEXT_LINES:	mov	cx, word ptr [bx]
	jcxz	@@1
	add	bx, 2
	push	bx
	mov	bx, cx
	call	far ptr QUEUE_TEXT_LINE
	pop	bx
	jmp	QUEUE_TEXT_LINES
@@1:	ret
; MAKE_PUBLICDLL: PUBLICDLL for the symbol DX: like MAKE_PUBLIC for an undefined one; a kind without
; bit 20h or
; with bit 10h is "Can't make variable public"; else marked or its object item added.
MAKE_PUBLICDLL:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@1
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	je	@@2
@@1:	mov	bx, dx
	mov	dx, ax
	call	XREF_NOTE_USE
	mov	ax, bx
	call	SYMBOL_KIND
	and	al, KIND_MASK
	cmp	al, KIND_UNDEFINED
	jne	@@3
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	ERROR_PUBLIC_UNDEFINED
@@2:	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	ret
@@3:	test	al, KIND_LABEL
	je	ERROR_CANT_PUBLIC
	test	al, 10h
	jne	ERROR_CANT_PUBLIC
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@4
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@5
	mov	ax, dx
	mov	dx, bx
	jmp	PUBLICDLL_SYMBOL_ITEM
@@4:	mov	es, bx
	call	MARK_PUBLICDLL
	xor	al, al
@@5:	ret
; MAKE_PUBLIC: PUBLIC for the symbol DX: undefined in the first pass the line is marked as a forward
; reference, in a later pass "Undefined symbol"; otherwise MAKE_PUBLIC_BODY.
MAKE_PUBLIC:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@1
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	je	@@2
@@1:	mov	bx, dx
	mov	dx, ax
	call	XREF_NOTE_USE
	mov	ax, bx
	call	SYMBOL_KIND
	and	al, KIND_MASK
	cmp	al, KIND_UNDEFINED
	jne	MAKE_PUBLIC_BODY
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	ERROR_PUBLIC_UNDEFINED
@@2:	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	ret
; ERROR_PUBLIC_UNDEFINED, MAKE_PUBLIC_BODY: ERROR_PUBLIC_UNDEFINED: "Undefined symbol" (the symbol
; BX) for PUBLIC or PUBLICDLL of a name still undefined in a later pass. MAKE_PUBLIC_BODY:
; MAKE_PUBLIC for a defined symbol: a label kind with bit 10h, a text macro or an external is
; "Can't make variable public"; else in Ideal mode its object item is added (PUBLIC_SYMBOL_ITEM)
; except in the listing pass (PASSF_LISTONLY), in MASM mode the symbol is marked public
; (MARK_PUBLIC).
ERROR_PUBLIC_UNDEFINED:	mov	cx, E_UNDEFINED_SYMBOL+ERRF_SYMBOL
	mov	di, bx
	jmp	ERROR_REPORT
; ERROR_CANT_PUBLIC: "Can't make variable public" (the symbol BX).
ERROR_CANT_PUBLIC:	mov	di, bx
	mov	cx, E_CANT_MAKE_VARIABLE_PUBLIC+ERRF_SYMBOL
	jmp	ERROR_REPORT
MAKE_PUBLIC_BODY:	test	al, 20h
	je	@@1
	test	al, 10h
	jne	ERROR_CANT_PUBLIC
	jmp	short @@2
@@1:	and	al, 1Fh
	cmp	al, 1
	je	ERROR_CANT_PUBLIC
	cmp	al, 9
	je	ERROR_CANT_PUBLIC
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@3
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@4
	mov	ax, dx
	mov	dx, bx
	jmp	short PUBLIC_SYMBOL_ITEM
@@3:	mov	es, bx
	call	MARK_PUBLIC
	xor	al, al
@@4:	ret
; PUBLIC_SYMBOL_ITEM, PUBLICDLL_SYMBOL_ITEM, REFERENCED_SYMBOL_ITEM: the symbol DX's address
; evaluated (SYMBOL_ADDRESS), then its object item added.
PUBLIC_SYMBOL_ITEM:	call	SYMBOL_ADDRESS
	call	ADD_OBJ_PUBLIC
	xor	al, al
	ret
PUBLICDLL_SYMBOL_ITEM:	call	SYMBOL_ADDRESS
	call	ADD_OBJ_PUBLICDLL
	xor	al, al
	ret
REFERENCED_SYMBOL_ITEM:	call	SYMBOL_ADDRESS
	call	ADD_OBJ_PUBLIC_REF
	xor	al, al
	ret
; SYMBOL_ADDRESS: the symbol DX evaluated as an operand: DX:AX its offset, CX the object item of
; its segment and BX that of its group (the segment's when it has none), both 0 for an absolute
; value (which must be a plain number); ES = the symbol on return.
SYMBOL_ADDRESS:	push	dx
	call	TERM_SYMBOL
	pop	cx
	call	EVAL_OPERAND
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	je	@@2
	call	CHECK_NO_REGISTERS
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@3
	mov	ax, word ptr es:[OPND_SEGMENT]
	push	cx
	and	ax, ax
	je	@@1
	mov	es, ax
	call	SEGMENT_AND_GROUP
@@1:	mov	bx, cx
	mov	cx, ax
	mov	es, word ptr ds:[LEFT_OPERAND]
	jmp	short @@4
@@2:	call	NEED_SCALAR
	call	NEED_ABSOLUTE
@@3:	push	cx
	xor	cx, cx
	xor	bx, bx
@@4:	mov	ax, word ptr es:[OPND_VALUE]
	mov	dx, word ptr es:[OPND_VALUE_HIGH]
	pop	di
	mov	es, di
	ret
; FRAME_ITEM_OPERAND: a frame item (LOCAL, ARG) as a BP-relative operand, defined as an equate.
FRAME_ITEM_OPERAND:	push	ax
	push	dx
	push	cx
	push	di
	call	NEW_OPERAND
	pop	di
	pop	cx
	pop	dx
	pop	ax
	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], dx
	mov	al, dh
	cbw
	mov	byte ptr es:[OPND_VALUE_TOP], ah
	mov	ax, 46h
	add	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	mov	word ptr es:[OPND_BASE], ax
	mov	word ptr es:[OPND_FLAGS], OPNDF_REGISTER+OPSTF_BRACKETS*256
	push	bx
	push	di
	push	cx
	call	OPERAND_AS_POINTER
	pop	cx
	pop	di
	pop	bx
	mov	dl, bl
	test	bl, 20h
	je	@@1
	sub	bl, 0A0h
	mov	byte ptr es:[OPND_SIZE], bl
	mov	word ptr es:[OPND_TYPE], di
@@1:	mov	ax, es
	push	ax
	mov	es, cx
	call	CHECK_NUMERIC_EQUATE_NAME
	pop	ax
	jne	@@2
	call	DEFINE_EQUALS_VALUE
@@2:	xor	al, al
	ret
; NUMBER_EQUALS_VALUE: a new operand holding the number DX:AX, then EQUALS_VALUE: the name CX made
; an "=" equate of it and listed.
NUMBER_EQUALS_VALUE:	push	ax
	push	dx
	push	cx
	call	NEW_OPERAND
	pop	cx
	pop	dx
	pop	ax
	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], dx
; EQUALS_VALUE: "=": the expression evaluated and the name made a numeric equate of it.
EQUALS_VALUE:	call	EVAL_OPERAND
	mov	ax, es
	push	ax
	call	@@2
	mov	es, cx
	call	CHECK_NUMERIC_EQUATE_NAME
	pop	ax
	jne	@@1
	call	XREF_DEF_IF_LISTING
	call	DEFINE_EQUALS_VALUE
@@1:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	LIST_EQUATE_IF
	xor	al, al
	ret
; NUMERIC_EQU_VALUE: "name EQU expression" once the expression has been evaluated (TRY_EXPRESSION
; in NAMED_EQU; the operand in ES, the name CX): the name made a numeric EQU equate
; (CHECK_EQUATE_NAME, DEFINE_NUMERIC_EQUATE; "=" uses CHECK_NUMERIC_EQUATE_NAME and
; DEFINE_EQUALS_VALUE), then listed.
NUMERIC_EQU_VALUE	label	near
	mov	word ptr ds:[LEFT_OPERAND], es
	mov	ax, es
	push	ax
	call	@@2
	mov	es, cx
	call	CHECK_EQUATE_NAME
	pop	ax
	jne	@@4
	call	XREF_DEF_IF_LISTING
	call	DEFINE_NUMERIC_EQUATE
@@4:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	LIST_EQUATE_IF
	xor	al, al
	ret
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	je	@@3
	ret
@@3:	xor	ax, ax
	and	byte ptr es:[OPND_STATE], not (OPSTF_OFFSET+OPSTF_SEGMENT_PART+OPSTF_PTR_TYPE)
	mov	word ptr es:[OPND_ASSUME_SEGMENT], ax
	mov	word ptr es:[OPND_ASSUME_REG], ax
	mov	word ptr es:[OPND_ASSUME_FRAME], ax
	mov	byte ptr es:[OPND_PTR_SIZE], al
	mov	word ptr es:[OPND_PTR_TYPE], ax
	ret
; ASSUME_ITEM_VALUE: the segment or group a register is assumed to ("Expecting segment or group
; quantity").
ASSUME_ITEM_VALUE:	call	EVAL_OPERAND
	mov	es, cx
	call	CHECK_REGISTER_NAME
	jne	@@1
	push	es
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	CHECK_SEGMENT_QUANTITY
	mov	ax, es
	pop	es
	call	DEFINE_SEGREG_ASSUME
@@1:	xor	al, al
	ret
; END_START_ADDRESS: END's operand, the program's start address.
END_START_ADDRESS:	call	EVAL_OPERAND
	call	NEED_POINTER
	call	CHECK_NO_REGISTERS
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	NO_START_ADDRESS
	mov	bx, word ptr es:[OPND_FRAME]
	mov	di, word ptr es:[OPND_SEGMENT]
	mov	ax, word ptr es:[OPND_VALUE]
	mov	dx, word ptr es:[OPND_VALUE_HIGH]
	mov	cl, 0FFh
	jmp	NOTE_START_ADDRESS
; NO_START_ADDRESS: END without a start address.
NO_START_ADDRESS:	xor	cl, cl
	jmp	NOTE_START_ADDRESS
; ORG_ADDRESS: ORG's operand: the new location ("Illegal origin address").
ORG_ADDRESS:	call	OPERAND_VALUE_FORM
	call	EVAL_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_PLAIN_VALUE
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	ERROR_FORWARD_REF
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	CHECK_TRUNCATION
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	cmp	word ptr es:[OPND_SEGMENT], ax
	je	CHECK_TRUNCATION
	mov	cx, E_ILLEGAL_ORIGIN_ADDRESS
	call	ERROR_REPORT
	jmp	short CHECK_TRUNCATION
; OPERAND_VALUE: the operand ES made final, which must be an absolute plain number: AX its low
; word, CX its high word under Ideal or .386 (MODEF_P386+MODEF_IDEAL), else 0 after the truncation
; check (CHECK_TRUNCATION); a forward reference is "Illegal forward reference".
OPERAND_VALUE:	call	EVAL_OPERAND
	call	NEED_SCALAR
	call	NEED_ABSOLUTE
	cmp	word ptr es:[OPND_SYMBOL], 0
	je	CHECK_TRUNCATION
; ERROR_FORWARD_REF: "Illegal forward reference".
ERROR_FORWARD_REF:	and	byte ptr ds:[LINE_STATUS_FLAGS], not LINEF_FORWARD_REF
	mov	di, word ptr es:[OPND_SYMBOL]
	mov	cx, E_ILLEGAL_FORWARD_REFERENCE+ERRF_SYMBOL
	call	ERROR_REPORT
; CHECK_TRUNCATION: the operand's value in AX (low word) and CX: under Ideal or .386
; (MODEF_P386+MODEF_IDEAL) CX is the high word, unchecked; otherwise CX = 0 and the warning "32-bit
; value truncated to 16 bits" when the high word is not the sign of the byte above it
; (OPND_VALUE_TOP).
CHECK_TRUNCATION:	mov	ax, word ptr es:[OPND_VALUE]
	mov	cx, word ptr es:[OPND_VALUE_HIGH]
	test	word ptr ds:[MODE_FLAGS], MODEF_P386+MODEF_IDEAL
	jne	@@2
	push	ax
	mov	al, byte ptr es:[OPND_VALUE_TOP]
	cbw
	cmp	ax, cx
	je	@@1
	mov	cx, E_32_BIT_VALUE_TRUNCATED+ERRF_WARNING
	call	ERROR_REPORT
@@1:	xor	cx, cx
	pop	ax
	ret
@@2:	xor	bl, bl
	ret
; OPERAND_COUNT: OPERAND_VALUE, which must be a positive count (1 for anything else).
OPERAND_COUNT:	call	OPERAND_VALUE
	cmp	byte ptr es:[OPND_VALUE_TOP], 0
	jne	@@1
	mov	bx, ax
	or	bx, cx
	je	@@1
	ret
@@1:	mov	cx, E_POSITIVE_COUNT_NEEDED
	call	ERROR_REPORT
	mov	ax, 1
	xor	cx, cx
	ret
; TYPE_OPERAND: a type operand (LABEL, PROC): BL its kind, DI the type.
TYPE_OPERAND:	call	EVAL_OPERAND
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	ERROR_TYPE_SPECIFIER
	mov	di, word ptr es:[OPND_TYPE]
	mov	bl, byte ptr es:[OPND_SIZE]
	test	bl, TC_TYPED
	je	@@1
	sub	bl, 60h
@@1:	xor	ax, ax
	ret
; ERROR_TYPE_SPECIFIER: "Missing or illegal type specifier" (forward reference).
ERROR_TYPE_SPECIFIER:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	mov	ax, word ptr es:[OPND_SYMBOL]
	je	@@1
	mov	di, ax
	mov	cx, E_BAD_TYPE+ERRF_SYMBOL
	call	ERROR_REPORT
@@1:	xor	bl, bl
	xor	di, di
	ret
; EVAL_OPERAND: the operand ES, kept at LEFT_OPERAND, made final (its value and kind).
EVAL_OPERAND:	mov	word ptr ds:[LEFT_OPERAND], es
	push	cx
	call	RESOLVE_OPERAND
	pop	cx
	ret
; CHECK_SEGMENT_QUANTITY: ASSUME's value checked: a register is "Illegal use of register", a
; defined relocatable value that is no segment or group (OPND_RELOC kind 4) is "Expecting segment
; or group quantity", each with its part dropped; a plain number or an undefined symbol passes.
CHECK_SEGMENT_QUANTITY:	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE+OPNDF_REGISTER
	jne	@@1
	ret
@@1:	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	je	@@2
	mov	cx, E_ILLEGAL_USE_OF_REGISTER
	call	ERROR_CLEAR_REGISTERS
@@2:	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@3
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@3
	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	cmp	al, 4
	je	@@3
	mov	cx, E_NEED_SEGMENT_OR_GROUP
	jmp	ERROR_REPORT_CLEAR
@@3:	ret
CODE0	ends

	end
