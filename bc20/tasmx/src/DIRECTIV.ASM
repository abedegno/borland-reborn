; DIRECTIV.ASM: one routine for each directive, DIR_ and its name, or NAMED_ when the statement
; begins with a name ("name PROC"): listing controls, processors, .MODEL and the simplified
; segments, conditionals, IF and its kin, include files, LOCAL and ARG, EXTRN and PUBLIC, macros,
; PROC, SEGMENT, STRUC and the rest. STATEMENT_HANDLER_TABLE and NAMED_STATEMENT_TABLE in DATA.ASM
; point at them.
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
; what this module gives the others
	public	DIR_PCT_NEWPAGE, DIR_PAGE, DIR_PCT_PAGESIZE, DIR_TITLE, DIR_PCT_TITLE, DIR_SUBTTL
	public	DIR_PCT_SUBTTL, DIR_PCT_DEPTH, DIR_PCT_LINUM, DIR_PCT_PCNT, DIR_PCT_BIN, DIR_PCT_TEXT
	public	DIR_PCT_TABSIZE, DIR_PCT_TRUNC, DIR_PCT_NOTRUNC, DIR_PCT_SYMS, DIR_PCT_NOSYMS
	public	DIR_PCT_CREFALL, DIR_PCT_CREFREF, DIR_PCT_CREFUREF, DIR_PCT_CREF, DIR_PCT_NOCREF
	public	DIR_PCT_TOC, DIR_PCT_NOTOC, DIR_PCT_PUSHLCTL, DIR_PCT_POPLCTL, DIR_DOT_XALL, DIR_PCT_MACS
	public	DIR_PCT_NOMACS, DIR_PCT_CTLS, DIR_PCT_NOCTLS, DIR_PCT_CONDS, DIR_PCT_NOCONDS, DIR_DOT_TFCOND
	public	DIR_PCT_INCL, DIR_PCT_NOINCL, DIR_PCT_LIST, DIR_PCT_NOLIST, DIR_DOSSEG, DIR_STARTUPCODE
	public	DIR_MODEL, MODEL_FARSTACK, MODEL_NEARSTACK, MODEL_TINY, MODEL_SMALL, MODEL_MEDIUM
	public	MODEL_COMPACT, MODEL_LARGE, MODEL_HUGE, MODEL_TCHUGE, STACKOPT_NEARSTACK, STACKOPT_FARSTACK
	public	MODEL_TPASCAL, DIR_CODESEG, DIR_STACK, DIR_FARDATA, DIR_UFARDATA, DIR_DATASEG, DIR_UDATASEG
	public	DIR_CONST, DIR_P8086, DIR_P186, DIR_P286N, DIR_P286, DIR_P386N, DIR_P386, DIR_P486N
	public	DIR_P486, DIR_PNO87, DIR_P8087, DIR_P287, DIR_P387, DIR_WARN, DIR_NOWARN, DIR_MASM51
	public	DIR_NOMASM51, DIR_MULTERRS, DIR_NOMULTERRS, DIR_EMUL, DIR_NOEMUL, DIR_IDEAL, DIR_MASM
	public	DIR_QUIRKS, DIR_JUMPS, DIR_NOJUMPS, DIR_SMART, DIR_NOSMART, DIR_LOCALS, DIR_NOLOCALS
	public	DIR_PCT_OUT, DIR_DISPLAY, DIR_RADIX, DIR_COMMENT, DIR_ALIGN, ALIGN_CHECK_NONE
	public	ALIGN_CHECK_BYTE, ALIGN_CHECK_WORD, ALIGN_CHECK_DWORD, DIR_EVEN, DIR_EVENDATA, DIR_EXITM
	public	DIR_ENDM, DIR_NAME, DIR_ORG, DIR_ERR, DIR_ERRIF, DIR_ERRIFE, DIR_ERRIF1, DIR_ERRIF2
	public	DIR_ERRIFDEF, DIR_ERRIFNDEF, DIR_ERRIFDIF, DIR_ERRIFIDN, DIR_ERRIFDIFI, DIR_ERRIFIDNI
	public	DIR_ERRIFB, DIR_ERRIFNB, DIR_IF, DIR_IFE, DIR_IF1, DIR_IF2, DIR_IFDEF, DIR_IFNDEF, DIR_IFDIF
	public	DIR_IFIDN, DIR_IFDIFI, DIR_IFIDNI, DIR_IFB, DIR_IFNB, DIR_ELSEIF, DIR_ELSEIFE, DIR_ELSEIF1
	public	DIR_ELSEIF2, DIR_ELSEIFDEF, DIR_ELSEIFNDEF, DIR_ELSEIFDIF, DIR_ELSEIFIDN, DIR_ELSEIFDIFI
	public	DIR_ELSEIFIDNI, DIR_ELSEIFB, DIR_ELSEIFNB, DIR_ELSE, DIR_ENDIF, DIR_INCLUDE, DIR_INCLUDELIB
	public	DIR_DOT_ALPHA, DIR_DOT_SEQ, DIR_QDEBUG, QDEBUG_C, QDEBUG_L, QDEBUG_S, QDEBUG_F, INS_CALL
	public	DIR_LOCAL, DIR_ARG, DIR_USES, DIR_EXTRN, DIR_COMM, DIR_GLOBAL, DIR_PUBLIC, DIR_PUBLICDLL
	public	DIR_ASSUME, DIR_PURGE, DIR_PCT, DIR_REPT, DIR_IRP, DIR_IRPC, NAMED_MACRO, DIR_MACRO, DIR_END
	public	DIR_PROC, NAMED_PROC, DIR_ENDP, NAMED_ENDP, DIR_GROUP, NAMED_GROUP, NAMED_COLON, NAMED_EQU
	public	NAMED_EQUALS, NAMED_SIZESTR, NAMED_CATSTR, NAMED_SUBSTR, NAMED_INSTR, DIR_LABEL, NAMED_LABEL
	public	DIR_SEGMENT, NAMED_SEGMENT, SEGATTR_BYTE, SEGATTR_WORD, SEGATTR_DWORD, SEGATTR_PARA
	public	SEGATTR_PAGE, SEGATTR_MEMPAGE, SEGATTR_PRIVATE, SEGATTR_MEMORY, SEGATTR_PUBLIC
	public	SEGATTR_STACK, SEGATTR_COMMON, SEGATTR_AT, SEGATTR_USE16, SEGATTR_USE32, SEGATTR_VIRTUAL
	public	SEGATTR_READONLY, SEGATTR_EXECONLY, SEGATTR_EXECREAD, SEGATTR_READWRITE, DIR_ENDS
	public	ENDS_STATEMENT, DIR_RECORD, NAMED_RECORD, NAMED_STRUC, NAMED_UNION, DIR_STRUC, DIR_UNION
	public	NAMED_DEBUG_TYPE, NAMED_DEBUG_NEAR_PTR, NAMED_DEBUG_FAR_PTR, NAMED_DEBUG_NEAR32_PTR
	public	NAMED_DEBUG_FAR32_PTR
; routines of the other modules
	extrn	ADDRESS_HANDLE:near, ADD_DIGIT_NAME:near, ADD_MACRO_ARG:near, ADD_MACRO_LOCAL:near
	extrn	ADD_RECORD_FIELD:near, ADD_TO_GROUP:near, APPEND_STRING:near, ASSUME_ITEM_VALUE:near
	extrn	ASSUME_NOTHING_ALL:near, ASSUME_NOTHING_FS_GS:near, BEGIN_SOURCE_FILE:near
	extrn	CHECK_ALIAS_NAME:near, CHECK_EXTERN_NAME:near, CHECK_FIELD_NAME:near
	extrn	CHECK_PLACE_LABEL_NAME:near, CHECK_GROUP_NAME:near, CHECK_LABEL_NAME:near
	extrn	CHECK_MACRO_NAME:near, CHECK_RECORD_NAME:near, CHECK_SEGMENT_NAME:near
	extrn	CHECK_STRUC_NAME:near, CHECK_TEXT_NAME:near, CLOSE_PROCEDURE:near, CLOSE_SEGMENT:near
	extrn	COMMENT_DELIMITER:near, COPY_STRING_NO_END:near, COPY_SYMBOL_NAME:near
	extrn	DEBUG_FAR32_PTR_TYPE:near, DEBUG_FAR_PTR_TYPE:near, DEBUG_NEAR32_PTR_TYPE:near
	extrn	DEBUG_NEAR_PTR_TYPE:near, DEBUG_TYPE:near, DECORATE_PROC_NAME:near
	extrn	DECORATE_PUBLIC_NAME:near, DEFINE_COMM_SYMBOL:near, DEFINE_EQU:near
	extrn	DEFINE_EXTERN_SYMBOL:near, DEFINE_EXTRN_LABEL:near, DEFINE_FIELD_SYMBOL:near
	extrn	DEFINE_GROUP_SYMBOL:near, DEFINE_HERE:near, DEFINE_MACRO_SYMBOL:near
	extrn	DEFINE_MACRO_WITH_BODY:near, DEFINE_SEGMENT:near, DEFINE_WHOLE_RECORD:near
	extrn	DIRECTIVE_START:near, DIRECTIVE_START_COND:near, DIRECTIVE_START_CTL:near
	extrn	DIRECTIVE_START_LIST:near, EMIT_OPCODE:near, EMIT_OPCODE_CL:near, EMIT_PENDING_PROLOG:near
	extrn	EMIT_PROLOG_IF_PENDING:near, EMIT_STARTUP:near, EMIT_STARTUP_END:near, ENC_CALL:near
	extrn	END_LOCAL_SCOPE:near, END_MACRO_SOURCE:near, END_OF_STATEMENT:near, END_START_ADDRESS:near
	extrn	EQUALS_VALUE:near, ERROR_REPORT:near, EXPAND_IRP:near, EXPAND_IRPC:near
	extrn	EXPAND_PCT_LINE:near, EXPAND_REPT:near, FAR_XREF_NOTE_NOCREF:near, FILE_NAME_TEXT:near
	extrn	FIND_INCLUDE:near, FIND_OR_ADD_SYMBOL:near, FIND_SYMBOL_OR_NUMBER:near
	extrn	FINISH_STRUCTURE:near, FRAME_ITEM_OPERAND:near, FREE_PARAGRAPH:near, GLOBAL_WAS_USED:near
	extrn	HANDLE_ADDRESS:near, IS_DEFINED_BODY:near, IS_MACRO_WITH_BODY:near, IS_REGISTER_SYMBOL:near
	extrn	IS_SCOPED_SYMBOL:near, IS_SEGMENT:near, LABEL_LOCATION:near, LINE_END_OR_DIGIT_NAME:near
	extrn	LIST_EQUATE_TEXT:near, LIST_NEXT_SECTION:near, LIST_PAGE_BREAK:near, MACRO_STORE_LINE:near
	extrn	MAKE_GLOBAL:near, MAKE_NUMBERED_NAME:near, MAKE_PUBLIC:near, MAKE_PUBLICDLL:near
	extrn	MARK_PUBLIC:near, MUL_32_RESULT:near, MUL_CHECKED:near, NAME_SYMBOL:near, NEED_OPERAND:near
	extrn	OPEN_NESTED_STRUCTURE:near, NEW_MEMORY_OPERAND:near, NEW_OPERAND:near, DEFINE_PLACE_LABEL:near
	extrn	NEW_REPEAT_BLOCK:near, NEXT_LINE:near, NEXT_TOKEN:near, NEXT_TOKEN_DOTTED:near
	extrn	NEXT_TOKEN_RAW:near, NEXT_TOKEN_RAW_BACKSLASH:near, NOTE_ARRAY_TYPE:near, NOTE_DOSSEG:near
	extrn	NOTE_FRAME_ITEM_DEFINED:near, NOTE_INCLUDELIB:near, NOTE_LABEL_DEFINED:near
	extrn	NOTE_MLABEL_DEFINED:near, NOTE_MODULE:near, NOTE_QDEBUG_LINE:near, NOTE_QDEBUG_SYMBOL:near
	extrn	NOT_A_NAME:near, NO_START_ADDRESS:near, NUMBER_EQUALS_VALUE:near, NUMBER_VALUE:near
	extrn	NUMERIC_EQU_VALUE:near, OPEN_PROCEDURE:near, OPERAND_COUNT:near, OPERAND_VALUE:near
	extrn	ORG_ADDRESS:near, PARSE_IRP:near, PARSE_IRPC:near, PARSE_OPERAND:near
	extrn	PARSE_OPERAND_RAW:near, PUSH_ARGUMENT_SIZE:near, PUSH_SOURCE:near, PUSH_STRUCTURE:near
	extrn	PUT_HEX_WORD:near, NOTE_QDEBUG_COMMENT_END:near, NOTE_QDEBUG_COMMENT:near, QUEUE_TEXT_LINE:near
	extrn	REGISTER_INDEX:near, RESERVE_BYTES:near, RESTART_LINE:near, RESTART_STATEMENT:near
	extrn	REST_OF_LINE:near, SEGMENT_BYTE_ALIGNED:near, SEGMENT_DWORD_ALIGNED:near
	extrn	SEGMENT_FIELDS:near, SEGMENT_PARA_ALIGNED:near, SEGMENT_USE32_FLAG:near, SEGMENT_USED:near
	extrn	SEGMENT_WORD_ALIGNED:near, SELECT_DISPATCHER:near, SET_BIN_WIDTH:near, SET_CPU_EQUATE:near
	extrn	SET_DEPTH_WIDTH:near, SET_LINUM_WIDTH:near, SET_LOCAL_SCOPE_PROC:near, SET_LOCATION:near
	extrn	SET_PAGE_LENGTH:near, SET_PAGE_WIDTH:near, SET_PCNT_WIDTH:near, SET_RECORD_WIDTH:near
	extrn	SET_SUBTITLE:near, SET_SYMBOL_SIZE_LENGTH:near, SET_TAB_SIZE:near, SET_TEXT_EQUATE:near
	extrn	SET_TEXT_WIDTH:near, SKIP_REST_OF_LINE:near, SMALL_ADDRESS_HANDLE:near
	extrn	SMALL_HANDLE_ADDRESS:near, START_QUEUED_TEXT:near, STORE_TEXT_MACRO:near
	extrn	STRUC_TYPE_ITEM:near, SWITCH_SEGMENT:near, SYMBOL_KIND:near, SYMBOL_LENGTH:near
	extrn	SYMBOL_NAME:near, IS_RESERVED_WORD:near, TERM_SYMBOL:near, TEXT_ARGUMENT:near
	extrn	TOKEN_POSITION:near, TRY_EXPRESSION:near, TYPE_OPERAND:near, TYPE_OR_NAME:near
	extrn	TYPE_PREFIX_TOKEN:near, TYPE_PROC:near, TYPE_SIZE:near, WRITE_OUT_LINE_NEAR:near
	extrn	XREF_DEF_IF_LISTING:near, XREF_NOTE_USE:near
; the variables and tables of DATA.ASM this module uses
	extrn	ADD_SP_TEXT:abs, ADD_SP_VALUE:abs, ALIGN_CHECK_HANDLERS:abs, ANON_LABEL_COUNTER:abs
	extrn	ANOTHER_PASS_NEEDED:abs, ARG_FRAME_START:abs, CALLPROC_NAME:abs, CALL_TEXT:abs
	extrn	CODESIZE_TEXT:abs, COMM_DISTANCE:abs, COND_DEPTH:abs, COND_FALSE_LEVEL:abs
	extrn	COND_TRUE_LEVEL:abs, CURRENT_PROC:abs, CURRENT_SEGMENT:abs, CURRENT_STRUCTURE:abs
	extrn	DATASIZE_TEXT:abs, END_SEEN:abs, EQU_START_POS:abs, FRAME_ITEM_HANDLERS:abs
	extrn	FRAME_OFFSET:abs, GENERATED_LINE:abs, ITEM_BRACKET_COUNT:abs, ITEM_COUNT:abs
	extrn	ITEM_COUNT_GIVEN:abs, ITEM_NAME_SYMBOL:abs, ITEM_NAME_TOKEN:abs, ITEM_PTR_KIND:abs
	extrn	ITEM_PTR_TARGET_STRUC:abs, ITEM_PTR_TARGET_TYPE:abs, ITEM_TYPE_CODE:abs, ITEM_TYPE_STRUC:abs
	extrn	ITEM_TYPE_SYMBOL:abs, KW_ABS:abs, KW_COLON:abs, KW_COMMA:abs, KW_DOLLAR:abs, KW_EQUALS:abs
	extrn	KW_FAR:abs, KW_LBRACKET:abs, KW_NEAR:abs, KW_NOTHING:abs, KW_PLUS:abs, KW_PTR:abs
	extrn	KW_RBRACKET:abs, KW_USES:abs, LANGUAGE_CODES:abs, LANGUAGE_SLOTS:abs, LINE_STATUS_FLAGS:abs
	extrn	LISTCTL_DEPTH:abs, LISTING_CONTROL_STACK:abs, LISTING_FLAGS:abs, LIST_ITEM_ROUTINE:abs
	extrn	LOCAL_PREFIX:abs, LOCATION_COUNTER:abs, MACRO_BLOCK:abs, MACRO_LINE_START:abs
	extrn	MACRO_LINE_TOKEN_POS:abs, MACRO_NESTING:abs, MODEL_AND_LANGUAGE:abs, MODEL_PROLOG_TYPE:abs
	extrn	MODEL_SLOTS:abs, MODEL_STACKOPT_HANDLERS:abs, MODEL_TEXT:abs, MODEL_WORD_HANDLERS:abs
	extrn	MODE_FLAGS:abs, OPTION_FLAGS:abs, PAGE_TITLE:abs, PARSED_LANGUAGE:abs
	extrn	PARSED_PROLOG_TYPE:abs, PASSES_LEFT:abs, PASS_FLAGS:abs, PROC_ARG_SIZE:abs
	extrn	PROC_LANGUAGE_FLAGS:abs, PROC_LOCAL_SIZE:abs, PROLOG_SLOTS:abs, PUSH_TEXT:abs
	extrn	QDEBUG_HANDLERS:abs, QDEBUG_MODULE_SET:abs, QDEBUG_SLOTS:abs, RADIX_AND_STACK_FLAGS:abs
	extrn	RECORD_FIELD_BIT_POS:abs, RECORD_FIELD_NAME:abs, RECORD_FIELD_VALUE:abs
	extrn	RECORD_FIELD_WIDTH:abs, RECORD_WIDTH:abs, REG_CS:abs, REG_DS:abs, REG_SS:abs, REPT_COUNT:abs
	extrn	SEGMENT_ATTR_FLAGS:abs, SEGMENT_ATTR_HANDLERS:abs, SEGMENT_ATTR_SLOTS:abs
	extrn	SEGMENT_CLASS_NAME:abs, SEGMENT_FRAME_ACCESS:abs, SEGMENT_USE_GIVEN:abs
	extrn	SIMPLIFIED_SEG_DEPTH:abs, STARTUP_SEEN:abs, STATEMENT_DISPATCHER:abs
	extrn	STATEMENT_NAME_SYMBOL:abs, STRUC_KIND:abs, SYM_AT_AT:abs, SYM_BSS_CLASS:abs
	extrn	SYM_BSS_SEGMENT:abs, SYM_CODE:abs, SYM_CODESIZE:abs, SYM_CODE_CLASS:abs, SYM_CONST:abs
	extrn	SYM_CURSEG:abs, SYM_DATA:abs, SYM_DATASIZE:abs, SYM_DATA_CLASS:abs, SYM_DATA_SEGMENT:abs
	extrn	SYM_DGROUP:abs, SYM_ENDM:abs, SYM_FARDATA:abs, SYM_FARDATA_UNINIT:abs, SYM_FAR_BSS:abs
	extrn	SYM_FAR_DATA:abs, SYM_FILENAME:abs, SYM_IRP:abs, SYM_IRPC:abs, SYM_LOCAL:abs, SYM_MACRO:abs
	extrn	SYM_MODEL:abs, SYM_PERCENT:abs, SYM_REPT:abs, SYM_RETURNS:abs, SYM_STACK:abs
	extrn	SYM_TEXT_SEGMENT:abs, SYM_WORDSIZE:abs, TEXT_STRING_BASE:abs, TEXT_STRING_LENGTH:abs
	extrn	TEXT_STRING_POS:abs, TITLE_LENGTH:abs, STRUC_START_LOCATION:abs, USED_386:abs
	extrn	USES_COUNT:abs, USES_REGISTERS:abs, WARNING_CLASS_BITS:abs, WARNING_FLAGS:abs
	extrn	WARNING_SLOTS:abs, WORDSIZE_TEXT:abs
SEG1	segment byte public 'CODE'
	assume	cs:SEG1
; DIR_PCT_NEWPAGE: the %NEWPAGE directive.
DIR_PCT_NEWPAGE:	call	DIRECTIVE_START_LIST
	jne	DIR_PAGE_SKIP
	push	si
	call	far ptr LIST_PAGE_BREAK
	pop	si
	jmp	END_OF_STATEMENT

; DIR_PAGE: the PAGE directive.
DIR_PAGE:	call	DIRECTIVE_START_LIST
	jne	DIR_PAGE_SKIP
	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_PLUS]
	jne	PAGE_SIZE
	add	si, 2
	call	NEXT_TOKEN
	jne	@@1
	sub	si, 2
	jmp	short PAGE_SIZE
@@1:	push	si
	call	far ptr LIST_NEXT_SECTION
	pop	si
	jmp	END_OF_STATEMENT
@@2:	push	si
	call	far ptr LIST_PAGE_BREAK
	pop	si
	jmp	END_OF_STATEMENT
; DIR_PAGE_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START_LIST stops the directive (or after PAGE's
; operands): a jump island for PAGE and %PAGESIZE.
DIR_PAGE_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_PCT_PAGESIZE: the %PAGESIZE directive.
DIR_PCT_PAGESIZE:	call	DIRECTIVE_START_LIST
	jne	DIR_PAGE_SKIP

; PAGE_SIZE: PAGE's operands: the page length, then (after a comma) its width.
PAGE_SIZE:	call	PARSE_OPERAND
	jne	@@1
	call	OPERAND_VALUE
	push	si
	mov	cx, ax
	call	far ptr SET_PAGE_LENGTH
	pop	si
@@1:	call	NEXT_TOKEN
	jne	DIR_PAGE_SKIP
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@2
	add	si, 2
	call	PARSE_OPERAND
	jne	@@2
	call	OPERAND_VALUE
	push	si
	mov	cx, ax
	call	far ptr SET_PAGE_WIDTH
	pop	si
@@2:	jmp	END_OF_STATEMENT

; DIR_TITLE: the TITLE directive.
DIR_TITLE:	call	DIRECTIVE_START_CTL
	jne	ERROR_NEED_QUOTED_RET
	call	RESTART_STATEMENT
	call	REST_OF_LINE
	je	TITLE_TEXT
	xor	cx, cx
	jmp	short TITLE_TEXT

; DIR_PCT_TITLE: the %TITLE directive.
DIR_PCT_TITLE:	call	DIRECTIVE_START_CTL
	jne	DIR_PAGE_SKIP
	call	NEXT_TOKEN
	jne	ERROR_NEED_QUOTED
	call	LINE_END_OR_DIGIT_NAME
	jne	ERROR_NEED_QUOTED
	add	si, 2
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	xor	ah, ah
	call	NUMBER_VALUE

; TITLE_TEXT, SUBTITLE_TEXT: TITLE's and SUBTTL's text: kept (the title at PAGE_TITLE) and given to
; the listing.
TITLE_TEXT:	push	si
	mov	si, bx
	push	ss
	pop	es
	mov	di, PAGE_TITLE
	mov	word ptr ds:[TITLE_LENGTH], cx
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	si
	jmp	END_OF_STATEMENT

; ERROR_NEED_QUOTED: "Need quoted string".
ERROR_NEED_QUOTED:	mov	cx, E_NEED_QUOTED_STRING
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
; ERROR_NEED_QUOTED_RET: a return placed after ERROR_NEED_QUOTED: TITLE's and SUBTTL's exit when
; DIRECTIVE_START_LIST stops the directive.
ERROR_NEED_QUOTED_RET:	ret

; DIR_SUBTTL: the SUBTTL directive.
DIR_SUBTTL:	call	DIRECTIVE_START_LIST
	jne	ERROR_NEED_QUOTED_RET
	call	RESTART_STATEMENT
	call	REST_OF_LINE
	je	SUBTITLE_TEXT
	xor	cx, cx
	jmp	short SUBTITLE_TEXT

; DIR_PCT_SUBTTL: the %SUBTTL directive.
DIR_PCT_SUBTTL:	call	DIRECTIVE_START_LIST
	je	@@1
	jmp	DIR_PCT_BIN_SKIP
@@1:	call	NEXT_TOKEN
	jne	ERROR_NEED_QUOTED
	call	LINE_END_OR_DIGIT_NAME
	jne	ERROR_NEED_QUOTED
	add	si, 2
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	xor	ah, ah
	call	NUMBER_VALUE
SUBTITLE_TEXT:	mov	di, bx
	push	ss
	pop	es
	call	far ptr SET_SUBTITLE
	jmp	END_OF_STATEMENT

; DIR_PCT_DEPTH: the %DEPTH directive.
DIR_PCT_DEPTH:	call	DIRECTIVE_START_LIST
	jne	DIR_PCT_BIN_SKIP
	call	NEED_OPERAND
	call	OPERAND_VALUE
	push	si
	mov	cx, ax
	call	far ptr SET_DEPTH_WIDTH
	pop	si
	jmp	END_OF_STATEMENT

; DIR_PCT_LINUM: the %LINUM directive.
DIR_PCT_LINUM:	call	DIRECTIVE_START_LIST
	jne	DIR_PCT_BIN_SKIP
	call	NEED_OPERAND
	call	OPERAND_VALUE
	push	si
	mov	cx, ax
	call	far ptr SET_LINUM_WIDTH
	pop	si
	jmp	END_OF_STATEMENT

; DIR_PCT_PCNT: the %PCNT directive.
DIR_PCT_PCNT:	call	DIRECTIVE_START_LIST
	jne	DIR_PCT_BIN_SKIP
	call	NEED_OPERAND
	call	OPERAND_VALUE
	push	si
	mov	cx, ax
	call	far ptr SET_PCNT_WIDTH
	pop	si
	jmp	END_OF_STATEMENT

; DIR_PCT_BIN: the %BIN directive.
DIR_PCT_BIN:	call	DIRECTIVE_START_LIST
	jne	DIR_PCT_BIN_SKIP
	call	NEED_OPERAND
	call	OPERAND_VALUE
	push	si
	mov	cx, ax
	call	far ptr SET_BIN_WIDTH
	pop	si
	jmp	END_OF_STATEMENT
; DIR_PCT_BIN_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START_LIST stops the directive: a jump island
; for the listing-format directives (%SUBTTL, %PCNT, %BIN, %TEXT ...).
DIR_PCT_BIN_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_PCT_TEXT: the %TEXT directive.
DIR_PCT_TEXT:	call	DIRECTIVE_START_LIST
	jne	DIR_PCT_BIN_SKIP
	call	NEED_OPERAND
	call	OPERAND_VALUE
	push	si
	mov	cx, ax
	call	far ptr SET_TEXT_WIDTH
	pop	si
	jmp	END_OF_STATEMENT

; DIR_PCT_TABSIZE: the %TABSIZE directive.
DIR_PCT_TABSIZE:	call	DIRECTIVE_START_LIST
	jne	DIR_PCT_BIN_SKIP
	call	NEED_OPERAND
	call	OPERAND_VALUE
	push	si
	mov	cx, ax
	call	far ptr SET_TAB_SIZE
	pop	si
	jmp	END_OF_STATEMENT

; DIR_PCT_TRUNC: the %TRUNC directive.
DIR_PCT_TRUNC:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_BIN_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_TRUNCATE
	jmp	END_OF_STATEMENT

; DIR_PCT_NOTRUNC: the %NOTRUNC directive.
DIR_PCT_NOTRUNC:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_BIN_SKIP
	and	word ptr ds:[LISTING_FLAGS], not LISTF_TRUNCATE
	jmp	END_OF_STATEMENT

; DIR_PCT_SYMS: the %SYMS directive.
DIR_PCT_SYMS:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_CREFUREF_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_SYMBOLS
	jmp	END_OF_STATEMENT

; DIR_PCT_NOSYMS: the %NOSYMS directive.
DIR_PCT_NOSYMS:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_CREFUREF_SKIP
	and	word ptr ds:[LISTING_FLAGS], not LISTF_SYMBOLS
	jmp	END_OF_STATEMENT

; DIR_PCT_CREFALL: the %CREFALL directive.
DIR_PCT_CREFALL:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_CREFUREF_SKIP
	and	word ptr ds:[LISTING_FLAGS], not (LISTF_ONLY_UNREFERENCED+LISTF_ONLY_REFERENCED)
	jmp	END_OF_STATEMENT

; DIR_PCT_CREFREF: the %CREFREF directive.
DIR_PCT_CREFREF:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_CREFUREF_SKIP
	and	word ptr ds:[LISTING_FLAGS], not LISTF_ONLY_UNREFERENCED
	or	word ptr ds:[LISTING_FLAGS], LISTF_ONLY_REFERENCED
	jmp	END_OF_STATEMENT

; DIR_PCT_CREFUREF: the %CREFUREF directive.
DIR_PCT_CREFUREF:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_CREFUREF_SKIP
	and	word ptr ds:[LISTING_FLAGS], not LISTF_ONLY_REFERENCED
	or	word ptr ds:[LISTING_FLAGS], LISTF_ONLY_UNREFERENCED
	jmp	END_OF_STATEMENT
; DIR_PCT_CREFUREF_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START_CTL stops the directive (or %NOCREF
; names outside pass 1): a jump island for the %CREF directives.
DIR_PCT_CREFUREF_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_PCT_CREF: the %CREF and .CREF directives.
DIR_PCT_CREF:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_CREFUREF_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_CREF+LISTF_CREF_COLUMN
	jmp	END_OF_STATEMENT

; DIR_PCT_NOCREF: the %NOCREF and .XCREF directives.
DIR_PCT_NOCREF:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_CREFUREF_SKIP
	call	NEXT_TOKEN_RAW
	jne	NOCREF_ALL
	call	NOT_A_NAME
	je	NOCREF_ALL
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	DIR_PCT_CREFUREF_SKIP
	mov	bx, offset NOCREF_NAME
	call	PARSE_LIST
	jmp	END_OF_STATEMENT

; RETURN_NOT_ZERO_2: return with the zero flag clear.
RETURN_NOT_ZERO_2:	xor	al, al
	dec	al
; DIR_PCT_NOCREF_RET: a return: NOCREF_NAME's exit at the end of the line.
DIR_PCT_NOCREF_RET:	ret
; NOCREF_ALL: %NOCREF without names: cross-referencing stopped ([LISTING_FLAGS] bit 10
; cleared).
NOCREF_ALL:	and	word ptr ds:[LISTING_FLAGS], not LISTF_CREF
	jmp	END_OF_STATEMENT

; NOCREF_NAME: the PARSE_LIST item routine for %NOCREF's names (BX NOCREF_NAME, in the listing pass
; only): each name gets a cross-reference entry of kind 2 (FAR_XREF_NOTE_NOCREF), zero flag set;
; zero flag clear at the end of the line or for a word that is not a name.
NOCREF_NAME:	call	NEXT_TOKEN_RAW
	jne	DIR_PCT_NOCREF_RET
	mov	ax, dx
	call	NOT_A_NAME
	je	RETURN_NOT_ZERO_2
	add	si, 2
	push	si
	call	far ptr FAR_XREF_NOTE_NOCREF
	pop	si
	xor	al, al
	ret

; DIR_PCT_TOC: the %TOC directive.
DIR_PCT_TOC:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_PUSHLCTL_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_TOC
	jmp	END_OF_STATEMENT

; DIR_PCT_NOTOC: the %NOTOC directive.
DIR_PCT_NOTOC:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_PUSHLCTL_SKIP
	and	word ptr ds:[LISTING_FLAGS], not LISTF_TOC
	jmp	END_OF_STATEMENT

; DIR_PCT_PUSHLCTL: the %PUSHLCTL directive.
DIR_PCT_PUSHLCTL:	call	DIRECTIVE_START_LIST
	jne	DIR_PCT_PUSHLCTL_SKIP
	mov	al, byte ptr ds:[LISTCTL_DEPTH]
	cmp	al, 10h
	je	DIR_PCT_PUSHLCTL_DONE
	xor	ah, ah
	shl	ax, 1
	mov	bx, ax
	mov	ax, word ptr ds:[LISTING_FLAGS]
	mov	word ptr [bx+LISTING_CONTROL_STACK], ax
	inc	byte ptr ds:[LISTCTL_DEPTH]
; DIR_PCT_PUSHLCTL_DONE: END_OF_STATEMENT: %PUSHLCTL's and %POPLCTL's exit (also when the stack is
; full or empty).
DIR_PCT_PUSHLCTL_DONE:	jmp	END_OF_STATEMENT
; DIR_PCT_PUSHLCTL_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START_CTL/LIST stops the directive: a jump
; island for the listing-control directives.
DIR_PCT_PUSHLCTL_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_PCT_POPLCTL: the %POPLCTL directive.
DIR_PCT_POPLCTL:	call	DIRECTIVE_START_LIST
	jne	DIR_PCT_PUSHLCTL_SKIP
	mov	al, byte ptr ds:[LISTCTL_DEPTH]
	and	al, al
	je	DIR_PCT_PUSHLCTL_DONE
	dec	al
	xor	ah, ah
	shl	ax, 1
	mov	bx, ax
	mov	ax, word ptr [bx+LISTING_CONTROL_STACK]
	mov	word ptr ds:[LISTING_FLAGS], ax
	dec	byte ptr ds:[LISTCTL_DEPTH]
	jmp	END_OF_STATEMENT

; DIR_DOT_XALL: the .XALL directive.
DIR_DOT_XALL:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_PUSHLCTL_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_MACROS
	and	word ptr ds:[LISTING_FLAGS], not LISTF_ALL_MACRO_LINES
	jmp	END_OF_STATEMENT

; DIR_PCT_MACS: the %MACS and .LALL directives.
DIR_PCT_MACS:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_PUSHLCTL_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_MACROS+LISTF_ALL_MACRO_LINES
	jmp	END_OF_STATEMENT

; DIR_PCT_NOMACS: the %NOMACS and .SALL directives.
DIR_PCT_NOMACS:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_PUSHLCTL_SKIP
	and	word ptr ds:[LISTING_FLAGS], -9
	jmp	END_OF_STATEMENT

; DIR_PCT_CTLS: the %CTLS directive.
DIR_PCT_CTLS:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_PUSHLCTL_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_CONTROLS
	jmp	END_OF_STATEMENT

; DIR_PCT_NOCTLS: the %NOCTLS directive.
DIR_PCT_NOCTLS:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_PUSHLCTL_SKIP
	and	word ptr ds:[LISTING_FLAGS], -3
	jmp	END_OF_STATEMENT

; DIR_PCT_CONDS: the %CONDS and .LFCOND directives.
DIR_PCT_CONDS:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_NOINCL_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_FALSE_CONDS
	jmp	END_OF_STATEMENT

; DIR_PCT_NOCONDS: the %NOCONDS and .SFCOND directives.
DIR_PCT_NOCONDS:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_NOINCL_SKIP
	and	word ptr ds:[LISTING_FLAGS], not LISTF_FALSE_CONDS
	jmp	END_OF_STATEMENT

; DIR_DOT_TFCOND: the .TFCOND directive.
DIR_DOT_TFCOND:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_NOINCL_SKIP
	xor	word ptr ds:[LISTING_FLAGS], LISTF_FALSE_CONDS
	jmp	END_OF_STATEMENT

; DIR_PCT_INCL: the %INCL directive.
DIR_PCT_INCL:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_NOINCL_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_INCLUDES
	jmp	END_OF_STATEMENT

; DIR_PCT_NOINCL: the %NOINCL directive.
DIR_PCT_NOINCL:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_NOINCL_SKIP
	and	word ptr ds:[LISTING_FLAGS], -5
	jmp	END_OF_STATEMENT

; DIR_PCT_NOINCL_SKIP: skip the rest of the line: a jump island placed after DIR_PCT_NOINCL.
DIR_PCT_NOINCL_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_PCT_LIST: the %LIST and .LIST directives.
DIR_PCT_LIST:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_NOINCL_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_LIST
	jmp	END_OF_STATEMENT

; DIR_PCT_NOLIST: the %NOLIST and .XLIST directives.
DIR_PCT_NOLIST:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_NOINCL_SKIP
	and	word ptr ds:[LISTING_FLAGS], -2
	jmp	END_OF_STATEMENT

; DIR_DOSSEG: the DOSSEG directive.
DIR_DOSSEG:	call	DIRECTIVE_START
	jne	DIR_PCT_NOINCL_SKIP
	call	NOTE_DOSSEG
	jmp	END_OF_STATEMENT

; DIR_STARTUPCODE: the STARTUPCODE and .STARTUP directives.
DIR_STARTUPCODE:	call	DIRECTIVE_START
	jne	DIR_PCT_NOINCL_SKIP
	cmp	byte ptr ds:[STARTUP_SEEN], 0
	jne	@@1
	call	EMIT_STARTUP
	mov	byte ptr ds:[STARTUP_SEEN], 0FFh
	jmp	END_OF_STATEMENT
@@1:	mov	cx, E_SECOND_STARTUPCODE
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT

; DIR_MODEL: the MODEL and .MODEL directives.
DIR_MODEL:	call	DIRECTIVE_START
	jne	DIR_PCT_NOINCL_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@1
	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT
@@1:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 0
	mov	byte ptr ds:[MODEL_PROLOG_TYPE], 0
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], not (RSF_FARSTACK+RSF_TPASCAL)

; MODEL_ARGUMENTS: the MODEL directive's words: the next word is looked up among the 10 keywords at
; MODEL_SLOTS (FARSTACK, NEARSTACK, TINY, SMALL, MEDIUM, COMPACT, LARGE, HUGE, TCHUGE, TPASCAL) and
; its handler in MODEL_WORD_HANDLERS is jumped to. FARSTACK and NEARSTACK come back here for the
; next word; the models other than TPASCAL go on at MODEL_DGROUP, which after a comma parses the
; prolog type and language (and after a second comma a stack option); TPASCAL sets up its segments
; itself and ends the statement. A missing or unknown word is "Invalid model type".
MODEL_ARGUMENTS:	call	NEXT_TOKEN
	jne	@@1
	add	si, 2
	push	ss
	pop	es
	mov	di, MODEL_SLOTS
	mov	cx, 0Ah
	repne scasw
	jne	@@1
	mov	bx, 9
	sub	bx, cx
	shl	bx, 1
	jmp	word ptr [bx+MODEL_WORD_HANDLERS]
@@1:	mov	cx, E_INVALID_MODEL_TYPE
	jmp	ERROR_REPORT

; MODEL_FARSTACK: the model or option FARSTACK of the MODEL directive.
MODEL_FARSTACK:	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FARSTACK
	jmp	MODEL_ARGUMENTS

; MODEL_NEARSTACK: the model or option NEARSTACK of the MODEL directive.
MODEL_NEARSTACK:	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], not RSF_FARSTACK
	jmp	MODEL_ARGUMENTS

; MODEL_TINY: the model or option TINY of the MODEL directive.
MODEL_TINY:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN+MODELF_TINY
	mov	byte ptr ds:[CODESIZE_TEXT], '0'
	mov	byte ptr ds:[DATASIZE_TEXT], '0'
	mov	byte ptr ds:[MODEL_TEXT], '1'
	jmp	MODEL_DGROUP

; MODEL_SMALL: the model or option SMALL of the MODEL directive.
MODEL_SMALL:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	mov	byte ptr ds:[CODESIZE_TEXT], '0'
	mov	byte ptr ds:[DATASIZE_TEXT], '0'
	mov	byte ptr ds:[MODEL_TEXT], '2'
	jmp	short MODEL_DGROUP

; MODEL_MEDIUM: the model or option MEDIUM of the MODEL directive.
MODEL_MEDIUM:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN+MODELF_FAR_CODE
	mov	byte ptr ds:[CODESIZE_TEXT], '1'
	mov	byte ptr ds:[DATASIZE_TEXT], '0'
	mov	byte ptr ds:[MODEL_TEXT], '4'
	jmp	short MODEL_DGROUP

; MODEL_COMPACT: the model or option COMPACT of the MODEL directive.
MODEL_COMPACT:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN+MODELF_FAR_DATA
	mov	byte ptr ds:[CODESIZE_TEXT], '0'
	mov	byte ptr ds:[DATASIZE_TEXT], '1'
	mov	byte ptr ds:[MODEL_TEXT], '3'
	jmp	short MODEL_DGROUP

; MODEL_LARGE: the model or option LARGE of the MODEL directive.
MODEL_LARGE:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN+MODELF_FAR_CODE+MODELF_FAR_DATA
	mov	byte ptr ds:[CODESIZE_TEXT], '1'
	mov	byte ptr ds:[DATASIZE_TEXT], '1'
	mov	byte ptr ds:[MODEL_TEXT], '5'
	jmp	short MODEL_DGROUP

; MODEL_HUGE: the model or option HUGE of the MODEL directive.
MODEL_HUGE:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN+MODELF_FAR_CODE+MODELF_FAR_DATA
	mov	byte ptr ds:[CODESIZE_TEXT], '1'
	mov	byte ptr ds:[DATASIZE_TEXT], '2'
	mov	byte ptr ds:[MODEL_TEXT], '6'
	jmp	short MODEL_DGROUP

; MODEL_TCHUGE: the model or option TCHUGE of the MODEL directive.
MODEL_TCHUGE:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN+MODELF_FAR_CODE+MODELF_FAR_DATA+MODELF_TCHUGE
	mov	byte ptr ds:[CODESIZE_TEXT], '1'
	mov	byte ptr ds:[DATASIZE_TEXT], '2'
	mov	byte ptr ds:[MODEL_TEXT], '7'
; MODEL_DGROUP: the common end of the MODEL handlers other than TPASCAL: the model's text equates
; (MODEL_SYMBOLS); unless TCHUGE (MODELF_TCHUGE), the group DGROUP defined
; (CHECK_GROUP_NAME; when the name DGROUP is taken by another kind of symbol all the segment work
; below is skipped) and @data set to it; @code set to DGROUP (kept only in the tiny model, where
; OPEN_CODESEG does not reset it); the code and data segments opened and closed again and the
; @-equates updated. Then the optional ", language" (with its prolog type: MODEL_PROLOG_TYPE, the
; language bits ORed into MODEL_AND_LANGUAGE, PROC_LANGUAGE_FLAGS; else "Missing or illegal language
; ID") and after it ", FARSTACK" or ", NEARSTACK" (through MODEL_STACKOPT_HANDLERS; else "Invalid
; model type"), ending in MODEL_ASSUMES.
MODEL_DGROUP:	call	MODEL_SYMBOLS
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TCHUGE
	jne	@@1
	mov	ax, word ptr ds:[SYM_DGROUP]
	call	far ptr HANDLE_ADDRESS
	call	CHECK_GROUP_NAME
	jne	@@2
	call	XREF_DEF_IF_LISTING
	call	DEFINE_GROUP_SYMBOL
	mov	ax, word ptr ds:[SYM_DATA]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[SYM_DGROUP]
	call	SET_TEXT_EQUATE
@@1:	mov	ax, word ptr ds:[SYM_CODE]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[SYM_DGROUP]
	call	SET_TEXT_EQUATE
	call	OPEN_CODESEG
	call	OPEN_DATASEG
	call	CLOSE_SIMPLIFIED_SEGMENT
	call	UPDATE_SEGMENT_EQUATES
@@2:	call	NEXT_TOKEN
	jne	MODEL_ASSUMES
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	MODEL_ASSUMES
	add	si, 2
	call	PARSE_PROLOG_TYPE_TOKEN
	call	PARSE_LANGUAGE_TOKEN
	jne	@@3
	mov	al, byte ptr ds:[PARSED_PROLOG_TYPE]
	mov	byte ptr ds:[MODEL_PROLOG_TYPE], al
	mov	al, byte ptr ds:[PARSED_LANGUAGE]
	or	byte ptr ds:[MODEL_AND_LANGUAGE], al
	and	al, MODELF_LANGUAGE_GIVEN+MODELF_CALLEE_POPS
	or	al, byte ptr ds:[MODEL_PROLOG_TYPE]
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], al
	call	NEXT_TOKEN
	jne	MODEL_ASSUMES
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	MODEL_ASSUMES
	add	si, 2
	call	NEXT_TOKEN
	jne	@@4
	push	ss
	pop	es
	mov	di, MODEL_SLOTS
	mov	cx, 2
	repne scasw
	jne	@@4
	add	si, 2
	mov	bx, 1
	sub	bx, cx
	shl	bx, 1
	jmp	word ptr [bx+MODEL_STACKOPT_HANDLERS]
@@3:	mov	cx, E_BAD_LANGUAGE
	jmp	ERROR_REPORT
@@4:	mov	cx, E_INVALID_MODEL_TYPE
	jmp	ERROR_REPORT
STACKOPT_NEARSTACK	label	near
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], not RSF_FARSTACK
	jmp	short MODEL_ASSUMES
STACKOPT_FARSTACK	label	near
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FARSTACK
; MODEL_ASSUMES: after MODEL: ASSUME DS and SS to DGROUP (SS to nothing with FARSTACK), and CS too
; in the tiny model (MODELF_TINY); in the TCHUGE model (MODELF_TCHUGE) DS and SS to nothing.
MODEL_ASSUMES	label	near
@@5:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TCHUGE
	jne	@@9
	mov	ax, word ptr ds:[SYM_DGROUP]
	mov	dx, ax
	call	TERM_SYMBOL
	push	es
	push	bp
	mov	cx, word ptr ds:[REG_DS]
	call	ASSUME_ITEM_VALUE
	pop	bp
	pop	es
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FARSTACK
	jne	@@6
	push	es
	push	bp
	mov	cx, word ptr ds:[REG_SS]
	call	ASSUME_ITEM_VALUE
	pop	bp
	pop	es
	jmp	short @@7
@@6:	push	es
	push	bp
	call	NEW_OPERAND
	mov	cx, word ptr ds:[REG_SS]
	call	ASSUME_ITEM_VALUE
	pop	bp
	pop	es
@@7:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TINY
	je	@@8
	mov	cx, word ptr ds:[REG_CS]
	call	ASSUME_ITEM_VALUE
@@8:	jmp	END_OF_STATEMENT
@@9:	call	NEW_OPERAND
	mov	cx, word ptr ds:[REG_DS]
	push	es
	push	bp
	call	ASSUME_ITEM_VALUE
	pop	bp
	pop	es
	mov	cx, word ptr ds:[REG_SS]
	call	ASSUME_ITEM_VALUE
	jmp	END_OF_STATEMENT

; MODEL_TPASCAL: the model or option TPASCAL of the MODEL directive.
MODEL_TPASCAL:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN+MODELF_FAR_CODE+MODELF_LANGUAGE_GIVEN+MODELF_CALLEE_POPS
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_LANGUAGE_GIVEN+PROCF_CALLEE_POPS
	mov	byte ptr ds:[MODEL_PROLOG_TYPE], 0
	mov	byte ptr ds:[CODESIZE_TEXT], '0'
	mov	byte ptr ds:[DATASIZE_TEXT], '1'
	mov	byte ptr ds:[MODEL_TEXT], '0'
	call	MODEL_SYMBOLS
	call	OPEN_CODESEG
	call	OPEN_DATASEG
	call	CLOSE_SIMPLIFIED_SEGMENT
	call	UPDATE_SEGMENT_EQUATES
	mov	ax, word ptr ds:[SYM_DATA]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[SYM_DATA_CLASS]
	call	SET_TEXT_EQUATE
	mov	ax, word ptr ds:[SYM_DATA_CLASS]
	mov	dx, ax
	call	TERM_SYMBOL
	mov	cx, word ptr ds:[REG_DS]
	call	ASSUME_ITEM_VALUE
	jmp	END_OF_STATEMENT

; MODEL_SYMBOLS: after MODEL: the text equates @CodeSize, @DataSize and @Model, each from the
; one-digit text the model handler stored at CODESIZE_TEXT, DATASIZE_TEXT and MODEL_TEXT.
MODEL_SYMBOLS:	mov	bx, CODESIZE_TEXT
	mov	cx, 1
	call	ADD_DIGIT_NAME
	push	ax
	mov	ax, word ptr ds:[SYM_CODESIZE]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	SET_TEXT_EQUATE
	mov	bx, DATASIZE_TEXT
	mov	cx, 1
	call	ADD_DIGIT_NAME
	push	ax
	mov	ax, word ptr ds:[SYM_DATASIZE]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	SET_TEXT_EQUATE
	mov	bx, MODEL_TEXT
	mov	cx, 1
	call	ADD_DIGIT_NAME
	push	ax
	mov	ax, word ptr ds:[SYM_MODEL]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	jmp	SET_TEXT_EQUATE

; DIR_CODESEG: the CODESEG and .CODE directives.
DIR_CODESEG:	call	DIRECTIVE_START
	jne	DIR_FARDATA_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	DIR_FARDATA_ERROR_2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	DIR_FARDATA_ERROR
	call	OPEN_CODESEG
	call	UPDATE_SEGMENT_EQUATES
	jmp	END_OF_STATEMENT

; DIR_STACK: the STACK and .STACK directives.
DIR_STACK:	call	DIRECTIVE_START
	jne	DIR_FARDATA_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	DIR_FARDATA_ERROR_2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	DIR_FARDATA_ERROR
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@1
	call	CLOSE_SIMPLIFIED_SEGMENT
@@1:	call	OPEN_STACKSEG
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
	call	CLOSE_SIMPLIFIED_SEGMENT
@@2:	call	UPDATE_SEGMENT_EQUATES
	jmp	END_OF_STATEMENT

; DIR_FARDATA: the FARDATA and .FARDATA directives.
DIR_FARDATA:	call	DIRECTIVE_START
	jne	DIR_FARDATA_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	DIR_FARDATA_ERROR_2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	DIR_FARDATA_ERROR
	call	OPEN_FARDATA
	call	UPDATE_SEGMENT_EQUATES
	jmp	END_OF_STATEMENT
; DIR_FARDATA_ERROR: "Model must be specified first": the simplified segment directives with no
; MODEL yet.
DIR_FARDATA_ERROR:	mov	cx, E_MODEL_MUST_BE_SPECIFIED
	jmp	ERROR_REPORT
; DIR_FARDATA_ERROR_2: "Directive not allowed inside structure definition": the simplified segment
; directives inside a structure.
DIR_FARDATA_ERROR_2:	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT
; DIR_FARDATA_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START stops the directive: a jump island for
; the simplified segment directives.
DIR_FARDATA_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_UFARDATA: the UFARDATA and .FARDATA? directives.
DIR_UFARDATA:	call	DIRECTIVE_START
	jne	DIR_FARDATA_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	DIR_FARDATA_ERROR_2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	DIR_FARDATA_ERROR
	call	OPEN_UFARDATA
	call	UPDATE_SEGMENT_EQUATES
	jmp	END_OF_STATEMENT

; DIR_DATASEG: the DATASEG and .DATA directives.
DIR_DATASEG:	call	DIRECTIVE_START
	jne	DIR_FARDATA_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	DIR_FARDATA_ERROR_2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	DIR_FARDATA_ERROR
	call	OPEN_DATASEG
	call	UPDATE_SEGMENT_EQUATES
	jmp	END_OF_STATEMENT

; DIR_UDATASEG: the UDATASEG and .DATA? directives.
DIR_UDATASEG:	call	DIRECTIVE_START
	jne	DIR_FARDATA_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	DIR_FARDATA_ERROR_2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	DIR_FARDATA_ERROR
	call	OPEN_UDATASEG
	call	UPDATE_SEGMENT_EQUATES
	jmp	END_OF_STATEMENT

; DIR_CONST: the CONST and .CONST directives.
DIR_CONST:	call	DIRECTIVE_START
	jne	DIR_FARDATA_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	DIR_FARDATA_ERROR_2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	DIR_FARDATA_ERROR
	call	OPEN_CONST
	call	UPDATE_SEGMENT_EQUATES
	jmp	END_OF_STATEMENT

; CLOSE_SIMPLIFIED_SEGMENT: end the segment a simplified directive opened ([SIMPLIFIED_SEG_DEPTH]).
CLOSE_SIMPLIFIED_SEGMENT:	cmp	byte ptr ds:[SIMPLIFIED_SEG_DEPTH], 0
	je	@@1
	dec	byte ptr ds:[SIMPLIFIED_SEG_DEPTH]
	jmp	CLOSE_SEGMENT
@@1:	ret

; OPEN_CODESEG, OPEN_STACKSEG: open the code and the stack segment (for CODESEG/.CODE,
; STACK/.STACK and MODEL); the other simplified segments are opened by OPEN_FARDATA,
; OPEN_UFARDATA, OPEN_DATASEG, OPEN_UDATASEG and OPEN_CONST. OPEN_CODESEG closes the open
; simplified segment, then opens _TEXT of class CODE, word aligned public (dword under .386); with
; far code (MODELF_FAR_CODE) the name given or else name_TEXT from @FileName (a name given
; with near code: "Segment name is superfluous"); in the tiny model (MODELF_TINY) it is added to
; DGROUP, otherwise @code is set to it and CS assumed to it; in the Turbo Pascal model it opens
; CODE, byte aligned, with no class. OPEN_STACKSEG (ignored in the Turbo Pascal model): segment
; STACK of class STACK, paragraph aligned, combine type stack, added to DGROUP unless FARSTACK or
; TCHUGE (warning class WARNF_RES held off meanwhile); the optional size operand (default 400h)
; raises the location counter to that size when it is below it. It does not close any simplified
; segment itself: DIR_STACK closes the open one first in IDEAL mode (MODEF_IDEAL), and otherwise
; closes STACK again right after.
OPEN_CODESEG:	call	CLOSE_SIMPLIFIED_SEGMENT
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	@@5
	call	NEXT_TOKEN
	jne	@@2
	call	NOT_A_NAME
	je	@@2
	add	si, 2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_FAR_CODE
	jne	@@3
	mov	cx, E_SEGMENT_NAME_IS_SUPERFLUOUS+ERRF_WARNING
	call	ERROR_REPORT
@@1:	mov	ax, word ptr ds:[SYM_TEXT_SEGMENT]
	mov	dx, ax
	jmp	short @@3
@@2:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_FAR_CODE
	je	@@1
	mov	ax, word ptr ds:[SYM_TEXT_SEGMENT]
	call	FILE_SEGMENT_NAME
@@3:	mov	cx, word ptr ds:[SYM_CODE_CLASS]
	mov	bl, 48h
	test	byte ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	and	bl, 1Fh
	or	bl, 0A0h
@@4:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TINY
	je	@@6
	mov	ax, dx
	mov	di, 2
	jmp	OPEN_IN_GROUP
@@5:	mov	ax, word ptr ds:[SYM_CODE_CLASS]
	mov	dx, ax
	xor	cx, cx
	mov	bl, 28h
@@6:	push	ax
	push	dx
	mov	ax, dx
	mov	di, 2
	call	OPEN_SIMPLIFIED_SEGMENT
	mov	ax, word ptr ds:[SYM_CODE]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	push	ax
	call	SET_TEXT_EQUATE
	pop	dx
	pop	ax
	call	TERM_SYMBOL
	mov	cx, word ptr ds:[REG_CS]
	jmp	ASSUME_ITEM_VALUE
OPEN_STACKSEG:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	@@5
	push	word ptr ds:[WARNING_FLAGS]
	and	word ptr ds:[WARNING_FLAGS], not WARNF_RES
	mov	ax, word ptr ds:[SYM_STACK]
	mov	cx, ax
	mov	bl, 74h
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FARSTACK
	mov	dx, offset OPEN_SIMPLIFIED_SEGMENT
	jne	@@1
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TCHUGE
	jne	@@1
	mov	dx, offset OPEN_IN_GROUP
@@1:	mov	di, 3
	call	dx
	pop	word ptr ds:[WARNING_FLAGS]
	call	PARSE_OPERAND
	je	@@2
	call	NEW_OPERAND
@@2:	call	OPERAND_VALUE
	mov	dx, cx
	or	cx, ax
	jne	@@3
	mov	ax, 400h
@@3:	sub	ax, word ptr ds:[LOCATION_COUNTER]
	sbb	dx, word ptr ds:[LOCATION_COUNTER+2]
	jb	@@4
	add	word ptr ds:[LOCATION_COUNTER], ax
	adc	word ptr ds:[LOCATION_COUNTER+2], dx
@@4:	ret
@@5:	jmp	short WARN_TPASCAL_IGNORED
OPEN_FARDATA:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	WARN_TPASCAL_IGNORED
	call	CLOSE_SIMPLIFIED_SEGMENT
	mov	ax, word ptr ds:[SYM_FAR_DATA]
	mov	cx, ax
	mov	di, word ptr ds:[SYM_FARDATA]
	jmp	short SIMPLIFIED_SEGMENT_NAME
OPEN_UFARDATA:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	WARN_TPASCAL_IGNORED
	call	CLOSE_SIMPLIFIED_SEGMENT
	mov	ax, word ptr ds:[SYM_FAR_BSS]
	mov	cx, ax
	mov	di, word ptr ds:[SYM_FARDATA_UNINIT]

; SIMPLIFIED_SEGMENT_NAME: the end of FARDATA, UFARDATA and the TCHUGE data segment: AX the
; default segment name, CX its class, DI its @-equate (@fardata, @fardata?, @data); a name given
; on the line replaces AX; the equate DI is set to the name, then the segment is opened paragraph
; aligned, private (BL 60h, access DI 3) by OPEN_SIMPLIFIED_SEGMENT.
SIMPLIFIED_SEGMENT_NAME:	mov	bl, 60h
	push	ax
	push	bx
	push	cx
	push	di
	call	NEXT_TOKEN
	pop	di
	pop	cx
	pop	bx
	pop	ax
	jne	@@1
	push	ax
	mov	ax, dx
	call	NOT_A_NAME
	pop	ax
	je	@@1
	add	si, 2
	mov	ax, dx
@@1:	push	ax
	push	bx
	push	cx
	push	ax
	mov	ax, di
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	SET_TEXT_EQUATE
	pop	cx
	pop	bx
	pop	ax
	mov	di, 3
	jmp	OPEN_SIMPLIFIED_SEGMENT

; WARN_TPASCAL_IGNORED: "Directive ignored in Turbo Pascal model", in that model.
WARN_TPASCAL_IGNORED:	test	word ptr ds:[WARNING_FLAGS], WARNF_TPI
	je	@@1
	mov	cx, E_IGNORED_IN_TPASCAL+ERRF_WARNING
	call	ERROR_REPORT
@@1:	ret

; OPEN_DATASEG: the DATASEG (.DATA) directive: close the open simplified segment, then _DATA of
; class DATA in DGROUP; in the TCHUGE model (MODELF_TCHUGE) the module's own name_DATA outside
; DGROUP instead (OPEN_TCHUGE_DATASEG); in the Turbo Pascal model the segment DATA with no class.
OPEN_DATASEG:	call	CLOSE_SIMPLIFIED_SEGMENT
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	@@1
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TCHUGE
	jne	OPEN_TCHUGE_DATASEG
	mov	ax, word ptr ds:[SYM_DATA_SEGMENT]
	mov	cx, word ptr ds:[SYM_DATA_CLASS]
	jmp	short OPEN_IN_DGROUP
@@1:	mov	bl, 48h
	mov	ax, word ptr ds:[SYM_DATA_CLASS]
	xor	cx, cx
	mov	di, 3
	jmp	short OPEN_SIMPLIFIED_SEGMENT

; OPEN_UDATASEG: see the comment at OPEN_CODESEG, above.
OPEN_UDATASEG:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	WARN_TPASCAL_IGNORED
	call	CLOSE_SIMPLIFIED_SEGMENT
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TCHUGE
	jne	OPEN_TCHUGE_DATASEG
	mov	ax, word ptr ds:[SYM_BSS_SEGMENT]
	mov	cx, word ptr ds:[SYM_BSS_CLASS]
	jmp	short OPEN_IN_DGROUP

; OPEN_CONST: the CONST directive: close the open simplified segment, then segment CONST of class
; DATA in DGROUP (warning class WARNF_RES held off meanwhile); in the TCHUGE model the module's own
; name_DATA instead (OPEN_TCHUGE_DATASEG); ignored in the Turbo Pascal model.
OPEN_CONST:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	WARN_TPASCAL_IGNORED
	call	CLOSE_SIMPLIFIED_SEGMENT
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TCHUGE
	jne	OPEN_TCHUGE_DATASEG
	push	word ptr ds:[WARNING_FLAGS]
	and	word ptr ds:[WARNING_FLAGS], not WARNF_RES
	mov	ax, word ptr ds:[SYM_CONST]
	mov	cx, word ptr ds:[SYM_DATA_CLASS]
	call	OPEN_IN_DGROUP
	pop	word ptr ds:[WARNING_FLAGS]
	ret

; OPEN_TCHUGE_DATASEG, OPEN_IN_DGROUP, OPEN_IN_GROUP: OPEN_TCHUGE_DATASEG: DATASEG, UDATASEG and
; CONST in the TCHUGE model (MODELF_TCHUGE): the module's own segment name_DATA (from
; @FileName), or the name given, of class DATA, paragraph aligned and not in DGROUP, with @data
; set to it (through SIMPLIFIED_SEGMENT_NAME). OPEN_IN_DGROUP: the segment AX of class CX (_DATA,
; _BSS, CONST) word aligned public, dword aligned under .386, access DI 3, into OPEN_IN_GROUP.
; OPEN_IN_GROUP: add the segment AX to DGROUP, then open it with the caller's BL and DI
; (OPEN_SIMPLIFIED_SEGMENT); also used for the tiny model's code segment and the near STACK.
OPEN_TCHUGE_DATASEG:	mov	ax, word ptr ds:[SYM_DATA_SEGMENT]
	call	FILE_SEGMENT_NAME
	mov	ax, dx
	mov	cx, word ptr ds:[SYM_DATA_CLASS]
	mov	di, word ptr ds:[SYM_DATA]
	jmp	SIMPLIFIED_SEGMENT_NAME
OPEN_IN_DGROUP:	mov	bl, 48h
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@1
	and	bl, 1Fh
	or	bl, 0A0h
@@1:	mov	di, 3
; OPEN_IN_GROUP: the simplified segment AX (attributes BL, @-symbol DI, class CX) added to
; DGROUP, then opened (OPEN_SIMPLIFIED_SEGMENT); the tiny model's code segment comes here too.
OPEN_IN_GROUP:	call	far ptr HANDLE_ADDRESS
	push	ax
	push	bx
	push	cx
	push	di
	mov	ax, word ptr ds:[SYM_DGROUP]
	call	ADD_TO_GROUP
	pop	di
	pop	cx
	pop	bx
	pop	ax

; OPEN_SIMPLIFIED_SEGMENT: open the segment AX (STATEMENT_NAME_SYMBOL) of class CX for a
; simplified segment directive: an existing segment keeps its own attributes (SEGMENT_FIELDS); a
; new one gets the attribute byte BL (SEGMENT_ATTR_FLAGS) and the access word DI
; (SEGMENT_FRAME_ACCESS: 2 code, 3 data), with USE32 added (BL bit 0, DI bit 2) under .386 outside
; IDEAL mode (MODEF_IDEAL). Counts SIMPLIFIED_SEG_DEPTH up, then goes on into the SEGMENT
; directive's open at DEFINE_AND_OPEN_SEGMENT. Adding to DGROUP is done before, by OPEN_IN_GROUP.
OPEN_SIMPLIFIED_SEGMENT:	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], ax
	mov	word ptr ds:[SEGMENT_CLASS_NAME], cx
	call	IS_SEGMENT
	jne	@@1
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_FIELDS
	mov	byte ptr ds:[SEGMENT_ATTR_FLAGS], cl
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], ax
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0FFh
	jmp	short @@3
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@2
	or	bl, 1
	or	di, 4
@@2:	mov	word ptr ds:[SEGMENT_CLASS_NAME], cx
	mov	byte ptr ds:[SEGMENT_ATTR_FLAGS], bl
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], di
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0
@@3:	inc	byte ptr ds:[SIMPLIFIED_SEG_DEPTH]
	jmp	DEFINE_AND_OPEN_SEGMENT

; FILE_SEGMENT_NAME: DX = the symbol named by @FileName's text followed by the name of the symbol
; AX: name_TEXT for the far code models (OPEN_CODESEG), name_DATA for the TCHUGE data segment.
FILE_SEGMENT_NAME:	push	ax
	mov	dx, word ptr ds:[SYM_FILENAME]
	call	NAME_SYMBOL
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	call	far ptr SMALL_ADDRESS_HANDLE
	call	far ptr SMALL_HANDLE_ADDRESS
	xor	bx, bx
	call	APPEND_STRING
	mov	bx, cx
	pop	ax
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	call	APPEND_STRING
	jmp	FIND_OR_ADD_SYMBOL

; PROCESSOR_386, PROCESSOR_87, PROCESSOR_86: the P386/P486 (with their 32-bit registers made
; known), P8087/PNO87, and P186/P286 directives' common parts, into SET_PROCESSOR.
PROCESSOR_386:	mov	dx, ax
	call	DIRECTIVE_START
	jne	TOKENIZE_REST_JUMP
	mov	byte ptr ds:[USED_386], 0FFh
	push	dx
	call	ASSUME_NOTHING_FS_GS
	pop	dx
	jmp	short SET_CPU

; SELECT_COPROCESSOR: P287 (BX = MODEF_P286) and P387 (BX = MODEF_P386): when the processor bit BX
; (286, 386) is clear in MODE_FLAGS, warning "Auxiliary processor incompatible with main processor";
; the coprocessor is set either way (SET_COPROCESSOR). P8087 and PNO87 go through PROCESSOR_87,
; below, without the check.
SELECT_COPROCESSOR:	mov	dx, ax
	push	bx
	call	DIRECTIVE_START
	pop	bx
	jne	TOKENIZE_REST_JUMP
	test	word ptr ds:[MODE_FLAGS], bx
	jne	SET_COPROCESSOR
	push	dx
	mov	cx, E_COPROCESSOR_MISMATCH+ERRF_WARNING
	call	ERROR_REPORT
	pop	dx
	jmp	short SET_COPROCESSOR
PROCESSOR_87:	mov	dx, ax
	call	DIRECTIVE_START
	jne	TOKENIZE_REST_JUMP

; SET_COPROCESSOR, SET_CPU: the processor flags at MODE_FLAGS given DX, into
; SET_PROCESSOR: SET_COPROCESSOR replaces the coprocessor bits (MODEF_P8087, MODEF_P287,
; MODEF_P387); SET_CPU replaces the processor bits (MODEF_P186, MODEF_P286, MODEF_P386, MODEF_P486,
; MODEF_PRIVILEGED) together with the coprocessor bits, so P8086/P186 also select the 8087, P286 the
; 287 and P386/P486 the 387.
SET_COPROCESSOR:	mov	ax, word ptr ds:[MODE_FLAGS]
	and	ax, not MODEF_COPROCESSORS
	jmp	short SET_PROCESSOR
PROCESSOR_86:	mov	dx, ax
	call	DIRECTIVE_START
	jne	TOKENIZE_REST_JUMP
SET_CPU:	mov	ax, word ptr ds:[MODE_FLAGS]
	and	ax, not MODEF_PROCESSORS
; SET_PROCESSOR: [MODE_FLAGS] := AX (the kept bits) or DX; @Cpu updated (SET_CPU_EQUATE) and
; @WordSize set to 2, or 4 under .386.
SET_PROCESSOR:	or	ax, dx
	mov	word ptr ds:[MODE_FLAGS], ax
	call	SET_CPU_EQUATE
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	mov	bx, WORDSIZE_TEXT
	mov	byte ptr [bx], '2'
	je	@@1
	mov	byte ptr [bx], '4'
@@1:	mov	cx, 1
	call	ADD_DIGIT_NAME
	push	ax
	mov	ax, word ptr ds:[SYM_WORDSIZE]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	SET_TEXT_EQUATE
	jmp	END_OF_STATEMENT
; TOKENIZE_REST_JUMP: SKIP_REST_OF_LINE when DIRECTIVE_START stops the directive: a jump island for
; the processor, WARN, NOWARN, MASM51 and NOMASM51 directives.
TOKENIZE_REST_JUMP:	jmp	SKIP_REST_OF_LINE

; DIR_P8086: the P8086 and .8086 directives.
DIR_P8086:	mov	ax, MODEF_P8087
	jmp	PROCESSOR_86

; DIR_P186: the P186 and .186 directives.
DIR_P186:	mov	ax, MODEF_P186+MODEF_P8087
	jmp	PROCESSOR_86

; DIR_P286N: the P286N, .286 and .286C directives.
DIR_P286N:	mov	ax, MODEF_P186+MODEF_P286+MODEF_P8087+MODEF_P287
	jmp	PROCESSOR_86

; DIR_P286: the P286 and .286P directives.
DIR_P286:	mov	ax, MODEF_P186+MODEF_P286+MODEF_PRIVILEGED+MODEF_P8087+MODEF_P287
	jmp	PROCESSOR_86

; DIR_P386N: the P386N, .386 and .386C directives.
DIR_P386N:	mov	ax, MODEF_P186+MODEF_P286+MODEF_P386+MODEF_P8087+MODEF_P287+MODEF_P387
	jmp	PROCESSOR_386

; DIR_P386: the P386 and .386P directives.
DIR_P386:	mov	ax, MODEF_P186+MODEF_P286+MODEF_P386+MODEF_PRIVILEGED+MODEF_P8087+MODEF_P287+MODEF_P387
	jmp	PROCESSOR_386

; DIR_P486N: the P486N, .486 and .486C directives.
DIR_P486N:	mov	ax, MODEF_P186+MODEF_P286+MODEF_P386+MODEF_P486+MODEF_P8087+MODEF_P287+MODEF_P387
	jmp	PROCESSOR_386

; DIR_P486: the P486 and .486P directives.
DIR_P486:	mov	ax, MODEF_PROCESSORS
	jmp	PROCESSOR_386

; DIR_PNO87: the PNO87 directive.
DIR_PNO87:	xor	ax, ax
	jmp	PROCESSOR_87

; DIR_P8087: the P8087 and .8087 directives.
DIR_P8087:	mov	ax, MODEF_P8087
	jmp	PROCESSOR_87

; DIR_P287: the P287 and .287 directives.
DIR_P287:	mov	ax, MODEF_P8087+MODEF_P287
	mov	bx, MODEF_P286
	jmp	SELECT_COPROCESSOR

; DIR_P387: the P387 and .387 directives.
DIR_P387:	mov	ax, MODEF_P8087+MODEF_P287+MODEF_P387
	mov	bx, MODEF_P386
	jmp	SELECT_COPROCESSOR

; DIR_WARN: the WARN directive.
DIR_WARN:	call	DIRECTIVE_START
	jne	TOKENIZE_REST_JUMP
	call	WARNING_CLASS
	or	word ptr ds:[WARNING_FLAGS], ax
	jmp	END_OF_STATEMENT

; DIR_NOWARN: the NOWARN directive.
DIR_NOWARN:	call	DIRECTIVE_START
	jne	TOKENIZE_REST_JUMP
	call	WARNING_CLASS
	not	ax
	and	word ptr ds:[WARNING_FLAGS], ax
	jmp	END_OF_STATEMENT

; DIR_MASM51: the MASM51 directive.
DIR_MASM51:	call	DIRECTIVE_START
	jne	TOKENIZE_REST_JUMP
	and	word ptr ds:[MODE_FLAGS], not MODEF_NOMASM51
	call	SELECT_DISPATCHER
	jmp	END_OF_STATEMENT

; DIR_NOMASM51: the NOMASM51 directive.
DIR_NOMASM51:	call	DIRECTIVE_START
	je	@@1
	jmp	TOKENIZE_REST_JUMP
@@1:	or	word ptr ds:[MODE_FLAGS], MODEF_NOMASM51
	call	SELECT_DISPATCHER
	jmp	END_OF_STATEMENT

; DIR_MULTERRS: the MULTERRS directive.
DIR_MULTERRS:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	or	word ptr ds:[MODE_FLAGS], MODEF_MULTERRS
	jmp	END_OF_STATEMENT

; DIR_NOMULTERRS: the NOMULTERRS directive.
DIR_NOMULTERRS:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	and	word ptr ds:[MODE_FLAGS], not MODEF_MULTERRS
	jmp	END_OF_STATEMENT

; DIR_EMUL: the EMUL directive.
DIR_EMUL:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	or	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	jmp	END_OF_STATEMENT

; DIR_NOEMUL: the NOEMUL directive.
DIR_NOEMUL:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	and	word ptr ds:[MODE_FLAGS], not MODEF_EMUL
	jmp	END_OF_STATEMENT

; DIR_IDEAL: the IDEAL directive.
DIR_IDEAL:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	or	word ptr ds:[MODE_FLAGS], MODEF_IDEAL+MODEF_NOQUIRKS+MODEF_LOCALS
	call	SELECT_DISPATCHER
	jmp	END_OF_STATEMENT
	jmp	SKIP_REST_OF_LINE

; DIR_MASM: the MASM directive.
DIR_MASM:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	and	word ptr ds:[MODE_FLAGS], not (MODEF_IDEAL+MODEF_LOCALS)
	or	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	call	SELECT_DISPATCHER
	jmp	END_OF_STATEMENT

; DIR_QUIRKS: the QUIRKS directive.
DIR_QUIRKS:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	and	word ptr ds:[MODE_FLAGS], not (MODEF_IDEAL+MODEF_NOQUIRKS+MODEF_LOCALS)
	call	SELECT_DISPATCHER
	jmp	END_OF_STATEMENT
; DIR_QUIRKS_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START stops the directive: a jump island for
; the mode directives (IDEAL, MASM, QUIRKS, JUMPS ...).
DIR_QUIRKS_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_JUMPS: the JUMPS directive.
DIR_JUMPS:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	or	word ptr ds:[MODE_FLAGS], MODEF_JUMPS
	jmp	END_OF_STATEMENT

; DIR_NOJUMPS: the NOJUMPS directive.
DIR_NOJUMPS:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	and	word ptr ds:[MODE_FLAGS], -2
	jmp	END_OF_STATEMENT

; DIR_SMART: the SMART directive.
DIR_SMART:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	or	word ptr ds:[MODE_FLAGS], MODEF_SMART
	jmp	END_OF_STATEMENT

; DIR_NOSMART: the NOSMART directive.
DIR_NOSMART:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	and	word ptr ds:[MODE_FLAGS], not MODEF_SMART
	jmp	END_OF_STATEMENT

; DIR_LOCALS: the LOCALS directive.
DIR_LOCALS:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	or	word ptr ds:[MODE_FLAGS], MODEF_LOCALS
	call	NEXT_TOKEN
	jne	@@2
	mov	ax, dx
	call	NOT_A_NAME
	je	@@1
	add	si, 2
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	cmp	cl, 2
	jne	@@1
	mov	ax, word ptr es:[di]
	mov	word ptr ds:[LOCAL_PREFIX], ax
	jmp	END_OF_STATEMENT
@@1:	mov	cx, E_ILLEGAL_LOCAL_SYMBOL_PREFIX
	call	ERROR_REPORT
@@2:	jmp	END_OF_STATEMENT

; DIR_NOLOCALS: the NOLOCALS directive.
DIR_NOLOCALS:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	and	word ptr ds:[MODE_FLAGS], not MODEF_LOCALS
	jmp	END_OF_STATEMENT

; DIR_PCT_OUT: the %OUT directive.
DIR_PCT_OUT:	call	DIRECTIVE_START
	jne	@@1
	call	RESTART_STATEMENT
	call	REST_OF_LINE
	jmp	short OUT_TEXT
@@1:	ret

; DIR_DISPLAY: the DISPLAY directive.
DIR_DISPLAY:	call	DIRECTIVE_START
	jne	ERROR_NEED_QUOTED_2_SKIP
	call	NEXT_TOKEN
	jne	ERROR_NEED_QUOTED_2
	call	LINE_END_OR_DIGIT_NAME
	jne	ERROR_NEED_QUOTED_2
	add	si, 2
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	xor	ah, ah
	call	NUMBER_VALUE

; OUT_TEXT: the end of %OUT and DISPLAY: the text at BX (CX bytes), zero-terminated, written to
; the screen (WRITE_OUT_LINE_NEAR); skipped when PASSF_LISTONLY or PASSF_REPLAY is set, so it
; appears in one pass only.
OUT_TEXT:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	ERROR_NEED_QUOTED_2_SKIP
	push	si
	mov	si, bx
	add	si, cx
	mov	byte ptr [si], 0
	mov	di, cx
	inc	di
	call	WRITE_OUT_LINE_NEAR
	pop	si
	jmp	END_OF_STATEMENT

; ERROR_NEED_QUOTED_2: "Need quoted string" (another copy).
ERROR_NEED_QUOTED_2:	mov	cx, E_NEED_QUOTED_STRING
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT

; ERROR_NEED_QUOTED_2_SKIP: skip the rest of the line: a jump island placed after
; ERROR_NEED_QUOTED_2.
ERROR_NEED_QUOTED_2_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_RADIX: the RADIX and .RADIX directives.
DIR_RADIX:	call	DIRECTIVE_START
	jne	ERROR_NEED_QUOTED_2_SKIP
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], not RSF_RADIX
	call	PARSE_VALUE
	and	cx, cx
	jne	@@2
	cmp	ax, 11h
	jae	@@2
	cmp	al, 10h
	je	@@1
	cmp	al, 0Ah
	je	@@1
	cmp	al, 8
	je	@@1
	cmp	al, 2
	jne	@@2
@@1:	dec	al
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], al
	jmp	END_OF_STATEMENT
@@2:	mov	cx, E_ILLEGAL_RADIX
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT

; DIR_COMMENT: the COMMENT directive.
DIR_COMMENT:	call	RESTART_STATEMENT
	call	COMMENT_DELIMITER
	jcxz	@@3
	mov	al, byte ptr [bx]
	inc	bx
	dec	cx
@@1:	and	cx, cx
	jne	@@2
	push	ax
	call	NEXT_LINE
	pop	ax
	push	ax
	call	COMMENT_DELIMITER
	pop	ax
	jmp	@@1
@@2:	cmp	al, byte ptr [bx]
	je	@@3
	inc	bx
	dec	cx
	jmp	@@1
@@3:	ret

; DIR_ALIGN: the ALIGN directive.
DIR_ALIGN:	call	DIRECTIVE_START
	jne	TOKENIZE_REST_JUMP_2
	call	PARSE_OPERAND
	jne	@@1
	call	OPERAND_VALUE
	jcxz	ALIGN_TO
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	mov	ax, 4
	jne	ALIGN_TO
	mov	ax, 2
; ALIGN_TO: ALIGN and EVEN with the alignment AX: inside a structure "Directive not allowed inside
; structure definition", outside a segment "Code or data emission to undeclared segment"; AX 0 or
; not a power of two: warning "Segment alignment not strict enough" and no padding; otherwise CX =
; AX-1, BL = log2 AX, and ALIGN_BY_SEGMENT checks the segment's own alignment and pads the location
; counter to a multiple of AX (NOPs when the segment's SEG_USED flag is set, zero bytes otherwise).
ALIGN_TO:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	ERROR_ALIGN_IN_STRUC
	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	jcxz	ERROR_NO_SEGMENT_ALIGN
	push	ax
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	mov	cx, ax
	dec	cx
	xor	bx, bx
@@1:	shr	ax, 1
	jb	ALIGN_BY_SEGMENT
	inc	bl
	cmp	bl, 10h
	jne	@@1
; WARN_ALIGNMENT: "Segment alignment not strict enough", when that warning is on (WARNF_ALN).
WARN_ALIGNMENT:	test	word ptr ds:[WARNING_FLAGS], WARNF_ALN
	jne	@@1
	ret
@@1:	mov	cx, E_ALIGNMENT_NOT_STRICT_ENOUGH+ERRF_WARNING
	jmp	ERROR_REPORT

; ALIGN_BY_SEGMENT: ALIGN_TO's next step: AX left nonzero (the alignment not a power of two) gives
; the warning; else the mask CX is pushed and the segment check is chosen by BL, log2 of the
; alignment asked for, from ALIGN_CHECK_HANDLERS (ALIGN_CHECK_HANDLERS: ALIGN 1, 2, 4, 8, 16),
; ALIGN_CHECK_PARA for BL 5 and up.
ALIGN_BY_SEGMENT:	and	ax, ax
	jne	WARN_ALIGNMENT
	push	cx
	cmp	bl, 5
	jae	ALIGN_CHECK_PARA
	shl	bx, 1
	jmp	word ptr [bx+ALIGN_CHECK_HANDLERS]
; ERROR_NO_SEGMENT_ALIGN: "Code or data emission to undeclared segment" (ALIGN, EVEN, EVENDATA with
; no segment open).
ERROR_NO_SEGMENT_ALIGN:	mov	cx, E_NO_SEGMENT_OPEN
	jmp	short ERROR_REPORT_END

; ERROR_NO_SEGMENT_ALIGN, ERROR_ALIGN_IN_STRUC, ERROR_REPORT_END: ALIGN and EVEN's errors "Code or
; data emission to undeclared segment" and "Directive not allowed inside structure definition".
ERROR_ALIGN_IN_STRUC:	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
; ERROR_REPORT_END: ERROR_REPORT of CX, then END_OF_STATEMENT.
ERROR_REPORT_END:	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
; TOKENIZE_REST_JUMP_2: SKIP_REST_OF_LINE when DIRECTIVE_START stops the directive: a jump island
; for ALIGN, EVEN and EVENDATA.
TOKENIZE_REST_JUMP_2:	jmp	SKIP_REST_OF_LINE

; ALIGN_CHECK_NONE: ALIGN 1 (table entry 0): nothing to check or pad; the mask is popped and the
; statement ends.
ALIGN_CHECK_NONE:	pop	cx
; END_STATEMENT_JUMP: END_OF_STATEMENT: ALIGN's exit once the location is aligned.
END_STATEMENT_JUMP:	jmp	END_OF_STATEMENT

; ALIGN_CHECK_BYTE, ALIGN_CHECK_WORD, ALIGN_CHECK_DWORD, ALIGN_CHECK_PARA, ALIGN_CHECK: ALIGN's
; warning "Segment alignment not strict enough" when the segment's own alignment is weaker than
; asked for (ALIGN 2 in a byte aligned segment, ALIGN 4 in a byte or word one, ALIGN 8 or 16 in
; one up to dword, ALIGN 32 and more in one up to paragraph); then the mask CX popped and the
; location counter padded until it is a multiple: zero bytes when the segment's SEG_USED flag is
; clear, else 87h DBh (XCHG BX,BX) while two bytes or more remain and 90h (NOP) for the last.
ALIGN_CHECK_BYTE:	call	SEGMENT_BYTE_ALIGNED
	jmp	short ALIGN_CHECK
ALIGN_CHECK_WORD:	call	SEGMENT_WORD_ALIGNED
	jmp	short ALIGN_CHECK
ALIGN_CHECK_DWORD:	call	SEGMENT_DWORD_ALIGNED
	jmp	short ALIGN_CHECK
; ALIGN_CHECK_PARA: an alignment of 16 or more checked against a paragraph aligned segment
; (SEGMENT_PARA_ALIGNED).
ALIGN_CHECK_PARA:	call	SEGMENT_PARA_ALIGNED
; ALIGN_CHECK: WARN_ALIGNMENT unless the segment check passed, then the location padded to the mask
; CX: NOPs (87h DBh, 90h) in a code segment, else zero bytes.
ALIGN_CHECK:	jne	@@1
	call	WARN_ALIGNMENT
@@1:	pop	cx
@@2:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	test	ax, cx
	je	END_STATEMENT_JUMP
	push	ax
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_USED
	pop	ax
	jne	@@4
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	@@3
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
@@3:	push	cx
	xor	cl, cl
	call	EMIT_OPCODE
	pop	cx
	jmp	@@2
@@4:	inc	ax
	test	ax, cx
	je	@@5
	push	cx
	mov	cl, 87h
	call	EMIT_OPCODE_CL
	mov	cl, 0DBh
	call	EMIT_OPCODE_CL
	pop	cx
	jmp	@@2
@@5:	push	cx
	mov	cl, 90h
	call	EMIT_OPCODE_CL
	pop	cx
	jmp	@@2

; DIR_EVEN: the EVEN directive.
DIR_EVEN:	call	DIRECTIVE_START
	jne	TOKENIZE_REST_JUMP_2
	mov	ax, 2
	jmp	ALIGN_TO

; DIR_EVENDATA: the EVENDATA directive.
DIR_EVENDATA:	call	DIRECTIVE_START
	jne	TOKENIZE_REST_JUMP_2
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@1
	jmp	ERROR_ALIGN_IN_STRUC
@@1:	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	jcxz	@@3
	test	byte ptr ds:[LOCATION_COUNTER], 1
	je	@@2
	mov	ax, 1
	call	RESERVE_BYTES
@@2:	jmp	END_OF_STATEMENT
@@3:	jmp	ERROR_NO_SEGMENT_ALIGN

; DIR_EXITM: the EXITM directive.
DIR_EXITM:	call	DIRECTIVE_START
	jne	DIR_NAME_SKIP
	push	si
	call	far ptr END_MACRO_SOURCE
	pop	si
	jmp	END_OF_STATEMENT

; DIR_ENDM: the ENDM directive met outside a macro or repeat block: "Can't use this outside
; macro".
DIR_ENDM:	call	DIRECTIVE_START
	jne	DIR_NAME_SKIP
	mov	cx, E_ONLY_IN_MACRO
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT

; DIR_NAME: the NAME directive: the module name, noted (NOTE_MODULE) only in IDEAL mode
; (MODEF_IDEAL) and ignored in MASM mode; no name: "Missing module name".
DIR_NAME:	call	DIRECTIVE_START
	jne	DIR_NAME_SKIP
	call	NEXT_TOKEN
	jne	@@2
	mov	ax, dx
	call	NOT_A_NAME
	je	@@2
	add	si, 2
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@1
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	call	NOTE_MODULE
@@1:	jmp	END_OF_STATEMENT
@@2:	mov	cx, E_MISSING_MODULE_NAME
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
; DIR_NAME_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START stops the directive: a jump island for
; NAME, ORG and the directives before them.
DIR_NAME_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_ORG: the ORG directive.
DIR_ORG:	call	DIRECTIVE_START
	jne	DIR_NAME_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@1
	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT
@@1:	call	PARSE_OPERAND
	jne	@@2
	call	ORG_ADDRESS
	mov	dx, cx
	call	SET_LOCATION
	jmp	END_OF_STATEMENT
@@2:	mov	cx, E_NEED_EXPRESSION
	jmp	ERROR_REPORT

; DIR_ERR: the .ERR and ERR directives.
DIR_ERR:	call	DIRECTIVE_START
	jne	DIR_NAME_SKIP

; USER_ERROR: "User generated error" (the ERR and .ERR directives).
USER_ERROR:	mov	cx, E_USER_GENERATED_ERROR
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT

; DIR_ERRIF: the .ERRNZ and ERRIF directives.
DIR_ERRIF:	call	DIRECTIVE_START
	jne	DIR_ERRIFDEF_SKIP
	call	IF_VALUE
	jne	USER_ERROR
	jmp	END_OF_STATEMENT

; DIR_ERRIFE: the .ERRE and ERRIFE directives.
DIR_ERRIFE:	call	DIRECTIVE_START
	jne	DIR_ERRIFDEF_SKIP
	call	IF_VALUE
	je	USER_ERROR
	jmp	END_OF_STATEMENT

; DIR_ERRIF1: the .ERR1 and ERRIF1 directives.
DIR_ERRIF1:	call	DIRECTIVE_START
	jne	DIR_ERRIFDEF_SKIP
	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	je	USER_ERROR
	jmp	END_OF_STATEMENT

; DIR_ERRIF2: the .ERR2 and ERRIF2 directives: "User generated error" when PASSF_SECOND is set
; (not the first pass, as in IF1); in the first pass another pass is asked for
; (ANOTHER_PASS_NEEDED) while passes are left, or with none left the warning "Pass-dependent
; construction encountered" (warning class WARNF_PDC).
DIR_ERRIF2:	call	DIRECTIVE_START
	jne	DIR_ERRIFDEF_SKIP
	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	jne	USER_ERROR
	cmp	word ptr ds:[PASSES_LEFT], 0
	je	@@1
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED], 0FFh
	jmp	short @@2
@@1:	test	word ptr ds:[WARNING_FLAGS], WARNF_PDC
	je	@@2
	mov	cx, E_PASS_DEPENDENT+ERRF_WARNING
	call	ERROR_REPORT
@@2:	jmp	END_OF_STATEMENT

; DIR_ERRIFDEF: the .ERRDEF and ERRIFDEF directives.
DIR_ERRIFDEF:	call	DIRECTIVE_START
	jne	DIR_ERRIFDEF_SKIP
	call	IS_DEFINED_NAME
	je	@@1
	jmp	USER_ERROR
@@1:	jmp	END_OF_STATEMENT
; DIR_ERRIFDEF_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START stops the directive: a jump island for
; the .ERR directives.
DIR_ERRIFDEF_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_ERRIFNDEF: the .ERRNDEF and ERRIFNDEF directives.
DIR_ERRIFNDEF:	call	DIRECTIVE_START
	jne	DIR_ERRIFDEF_SKIP
	call	IS_DEFINED_NAME
	jne	@@1
	jmp	USER_ERROR
@@1:	jmp	END_OF_STATEMENT

; DIR_ERRIFDIF: the .ERRDIF and ERRIFDIF directives.
DIR_ERRIFDIF:	call	DIRECTIVE_START
	jne	DIR_ERRIFIDN_RET
	call	COMPARE_TEXT_ARGS
	je	@@1
	jmp	USER_ERROR
@@1:	jmp	END_OF_STATEMENT

; DIR_ERRIFIDN: the .ERRIDN and ERRIFIDN directives.
DIR_ERRIFIDN:	call	DIRECTIVE_START
	jne	DIR_ERRIFIDN_RET
	call	COMPARE_TEXT_ARGS
	jne	@@1
	jmp	USER_ERROR
@@1:	jmp	END_OF_STATEMENT
; DIR_ERRIFIDN_RET: a plain return when DIRECTIVE_START stops the directive (no
; SKIP_REST_OF_LINE): for the text-comparing .ERR directives and those after them (inferred).
DIR_ERRIFIDN_RET:	ret

; DIR_ERRIFDIFI: the .ERRDIFI and ERRIFDIFI directives.
DIR_ERRIFDIFI:	call	DIRECTIVE_START
	jne	DIR_ERRIFIDN_RET
	call	COMPARE_TEXT_ARGS_I
	je	@@1
	jmp	USER_ERROR
@@1:	jmp	END_OF_STATEMENT

; DIR_ERRIFIDNI: the .ERRIDNI and ERRIFIDNI directives.
DIR_ERRIFIDNI:	call	DIRECTIVE_START
	jne	DIR_ERRIFIDN_RET
	call	COMPARE_TEXT_ARGS_I
	jne	@@1
	jmp	USER_ERROR
@@1:	jmp	END_OF_STATEMENT

; DIR_ERRIFB: the .ERRB and ERRIFB directives.
DIR_ERRIFB:	call	DIRECTIVE_START
	jne	DIR_ERRIFIDN_RET
	call	TEXT_ARG_BLANK
	jne	DIR_ERRIFIDN_RET
	mov	cx, E_USER_GENERATED_ERROR
	jmp	ERROR_REPORT

; DIR_ERRIFNB: the .ERRNB and ERRIFNB directives.
DIR_ERRIFNB:	call	DIRECTIVE_START
	jne	DIR_ERRIFIDN_RET
	call	TEXT_ARG_BLANK
	je	DIR_ERRIFIDN_RET
	mov	cx, E_USER_GENERATED_ERROR
	jmp	ERROR_REPORT

; DIR_IF: the IF directive.
DIR_IF:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	IF_VALUE
	jne	IF_TRUE
	jmp	short IF_FALSE

; DIR_IFE: the IFE directive.
DIR_IFE:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	IF_VALUE
	je	IF_TRUE
	jmp	short IF_FALSE

; DIR_IF1: the IF1 directive.
DIR_IF1:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	jne	IF_FALSE
	call	NOTE_PASS_DEPENDENT_IF
	jmp	short IF_TRUE

; DIR_IF2: the IF2 directive.
DIR_IF2:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	jne	IF_TRUE
	call	NOTE_PASS_DEPENDENT_IF
	jmp	short IF_FALSE

; DIR_IFDEF: the IFDEF directive.
DIR_IFDEF:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	IS_DEFINED_NAME
	jne	IF_TRUE

; IF_FALSE, IF_SKIPPED, IF_TRUE: a conditional begins, one level deeper (COND_DEPTH): IF_FALSE turns
; assembly off from this level (COND_FALSE_LEVEL := the depth, COND_TRUE_LEVEL := 0); IF_TRUE notes
; this level's block as true (COND_TRUE_LEVEL := the depth), so a later ELSE or ELSEIF is false;
; IF_SKIPPED (inside a false block already) only counts the level. IF_FALSE and IF_TRUE then check
; the rest of the line (END_OF_STATEMENT) unless QUIRKS is on (MODEF_NOQUIRKS, cleared only by
; QUIRKS).
IF_FALSE:	mov	al, byte ptr ds:[COND_DEPTH]
	inc	al
	mov	byte ptr ds:[COND_DEPTH], al
	mov	byte ptr ds:[COND_FALSE_LEVEL], al
	mov	byte ptr ds:[COND_TRUE_LEVEL], 0
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	je	IF_TRUE_RET
	jmp	END_OF_STATEMENT
; IF_SKIPPED: a conditional inside a false block already (DIRECTIVE_START_COND says skip): only
; [COND_DEPTH] counted up.
IF_SKIPPED:	inc	byte ptr ds:[COND_DEPTH]
	ret
IF_TRUE:	mov	al, byte ptr ds:[COND_DEPTH]
	inc	al
	mov	byte ptr ds:[COND_DEPTH], al
	mov	byte ptr ds:[COND_TRUE_LEVEL], al
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	je	IF_TRUE_RET
	jmp	END_OF_STATEMENT
; IF_TRUE_RET: the return shared by IF_FALSE and IF_TRUE (unless [MODE_FLAGS] bit 13, which checks
; the rest of the line with END_OF_STATEMENT).
IF_TRUE_RET:	ret

; DIR_IFNDEF: the IFNDEF directive.
DIR_IFNDEF:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	IS_DEFINED_NAME
	je	IF_TRUE
	jmp	IF_FALSE

; DIR_IFDIF: the IFDIF directive.
DIR_IFDIF:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	COMPARE_TEXT_ARGS
	jne	IF_TRUE
	jmp	IF_FALSE

; DIR_IFIDN: the IFIDN directive.
DIR_IFIDN:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	COMPARE_TEXT_ARGS
	je	IF_TRUE
	jmp	IF_FALSE

; DIR_IFDIFI: the IFDIFI directive.
DIR_IFDIFI:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	COMPARE_TEXT_ARGS_I
	jne	IF_TRUE
	jmp	IF_FALSE

; DIR_IFIDNI: the IFIDNI directive.
DIR_IFIDNI:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	COMPARE_TEXT_ARGS_I
	je	IF_TRUE
	jmp	IF_FALSE

; DIR_IFB: the IFB directive.
DIR_IFB:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	TEXT_ARG_BLANK
	je	IF_TRUE
	jmp	IF_FALSE

; DIR_IFNB: the IFNB directive.
DIR_IFNB:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	TEXT_ARG_BLANK
	jne	IF_TRUE
	jmp	IF_FALSE

; NOTE_PASS_DEPENDENT, NOTE_PASS_DEPENDENT_IF: a construction whose result can change between
; passes: in a multipass assembly mark another pass as needed ([ANOTHER_PASS_NEEDED]), else warn.
NOTE_PASS_DEPENDENT_IF:	cmp	word ptr ds:[PASSES_LEFT], 0
	je	@@2
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED], 0FFh
@@1:	ret
@@2:	test	word ptr ds:[WARNING_FLAGS], WARNF_PDC
	je	@@1
	mov	cx, E_PASS_DEPENDENT+ERRF_WARNING
	jmp	ERROR_REPORT

; IF_VALUE: the expression of an IF: zero flag when it is 0.
IF_VALUE:	call	PARSE_OPERAND
	jne	@@1
	call	OPERAND_VALUE
	or	ax, cx
	ret
@@1:	xor	ax, ax
	ret

; IS_DEFINED_NAME: IFDEF's and ERRIFDEF's test: zero flag clear when the name is a defined symbol
; or a register.
IS_DEFINED_NAME:	call	NEXT_TOKEN_RAW
	jne	@@3
	add	si, 2
	push	dx
	call	REGISTER_INDEX
	pop	ax
	jae	@@1
	jmp	IS_DEFINED_BODY
@@1:	xor	al, al
	dec	al
@@2:	ret
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@2
	mov	cx, E_TOO_FEW_OPERANDS
	call	ERROR_REPORT
	xor	al, al
	ret

; COMPARE_TEXT_ARGS: see the comment at TWO_TEXT_ARGS, below.
COMPARE_TEXT_ARGS:	call	TWO_TEXT_ARGS
	jne	COMPARE_TEXT_ARGS_RET
	repe cmpsb

; COMPARE_TEXT_ARGS_RET: return: a jump island placed after COMPARE_TEXT_ARGS.
COMPARE_TEXT_ARGS_RET:	ret

; COMPARE_TEXT_ARGS_I: see the comment at TWO_TEXT_ARGS, below.
COMPARE_TEXT_ARGS_I:	call	TWO_TEXT_ARGS
	jne	COMPARE_TEXT_ARGS_RET
	jcxz	COMPARE_TEXT_ARGS_RET
@@1:	lodsb
	cmp	al, 'a'
	jb	@@2
	cmp	al, 'z'+1
	jae	@@2
	sub	al, 'a'-'A'
@@2:	mov	ah, byte ptr es:[di]
	inc	di
	cmp	ah, 'a'
	jb	@@3
	cmp	ah, 'z'+1
	jae	@@3
	sub	ah, 'a'-'A'
@@3:	cmp	al, ah
	jne	COMPARE_TEXT_ARGS_RET
	loop	@@1
	ret

; TWO_TEXT_ARGS: the two <text> arguments of COMPARE_TEXT_ARGS and COMPARE_TEXT_ARGS_I, separated
; by a comma (in MASM mode the statement is tokenized again first, RESTART_STATEMENT): SI the
; first, ES:DI the second (ES = SS), CX their length, zero flag set when both are there and of
; equal length; zero flag clear when the lengths differ, or, after "Missing argument or <" (error
; 83h), when an argument or the comma is missing.
TWO_TEXT_ARGS:	call	RESTART_STATEMENT
	call	TEXT_ARGUMENT
	jne	@@1
	push	bx
	push	cx
	call	NEXT_TOKEN
	pop	cx
	pop	bx
	jne	@@1
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@2
@@1:	mov	cx, E_MISSING_ARGUMENT
	call	ERROR_REPORT
	xor	al, al
	dec	al
	ret
@@2:	add	si, 2
	push	cx
	push	bx
	call	TEXT_ARGUMENT
	pop	si
	pop	ax
	jne	@@1
	xor	ax, cx
	jne	@@3
	mov	di, bx
	push	ss
	pop	es
@@3:	ret

; TEXT_ARG_BLANK: the <text> argument of IFB, IFNB, ERRIFB and ERRIFNB (in MASM mode the statement
; is tokenized again first, RESTART_STATEMENT): zero flag when it is blank (CX 0); with no <text>
; "Missing argument or <" (error E_MISSING_ARGUMENT) and zero flag set, so it counts as blank.
TEXT_ARG_BLANK:	call	RESTART_STATEMENT
	call	TEXT_ARGUMENT
	jne	@@1
	and	cx, cx
	ret
@@1:	mov	cx, E_MISSING_ARGUMENT
	call	ERROR_REPORT
	xor	al, al
	ret

; DIR_ELSEIF: the ELSEIF directive.
DIR_ELSEIF:	mov	bx, offset DIR_IF
	jmp	short ELSEIF_COMMON

; DIR_ELSEIFE: the ELSEIFE directive.
DIR_ELSEIFE:	mov	bx, offset DIR_IFE
	jmp	short ELSEIF_COMMON

; DIR_ELSEIF1: the ELSEIF1 directive.
DIR_ELSEIF1:	mov	bx, offset DIR_IF1
	jmp	short ELSEIF_COMMON

; DIR_ELSEIF2: the ELSEIF2 directive.
DIR_ELSEIF2:	mov	bx, offset DIR_IF2
	jmp	short ELSEIF_COMMON

; DIR_ELSEIFDEF: the ELSEIFDEF directive.
DIR_ELSEIFDEF:	mov	bx, offset DIR_IFDEF
	jmp	short ELSEIF_COMMON

; DIR_ELSEIFNDEF: the ELSEIFNDEF directive.
DIR_ELSEIFNDEF:	mov	bx, offset DIR_IFNDEF
	jmp	short ELSEIF_COMMON

; DIR_ELSEIFDIF: the ELSEIFDIF directive.
DIR_ELSEIFDIF:	mov	bx, offset DIR_IFDIF
	jmp	short ELSEIF_COMMON

; DIR_ELSEIFIDN: the ELSEIFIDN directive.
DIR_ELSEIFIDN:	mov	bx, offset DIR_IFIDN
	jmp	short ELSEIF_COMMON

; DIR_ELSEIFDIFI: the ELSEIFDIFI directive.
DIR_ELSEIFDIFI:	mov	bx, offset DIR_IFDIFI
	jmp	short ELSEIF_COMMON

; DIR_ELSEIFIDNI: the ELSEIFIDNI directive.
DIR_ELSEIFIDNI:	mov	bx, offset DIR_IFIDNI
	jmp	short ELSEIF_COMMON

; DIR_ELSEIFB: the ELSEIFB directive.
DIR_ELSEIFB:	mov	bx, offset DIR_IFB
	jmp	short ELSEIF_COMMON

; DIR_ELSEIFNB: the ELSEIFNB directive.
DIR_ELSEIFNB:	mov	bx, offset DIR_IFNB

; ELSEIF_COMMON: the ELSEIFxx directives, BX the matching IFxx handler (DIR_IF . DIR_IFNB): with
; no open conditional "ELSE or ENDIF without IF" (ERROR_NO_IF); when this level's block was true
; (COND_DEPTH = COND_TRUE_LEVEL) the rest of it is turned off (SET_IF_STATE); when this level is
; the false one (COND_DEPTH = COND_FALSE_LEVEL) assembly is turned back on, the level closed and
; the IF handler BX jumped to, which reopens it with its own test; inside an outer false block
; nothing is done.
ELSEIF_COMMON:	push	bx
	call	DIRECTIVE_START_COND
	pop	bx
	mov	al, byte ptr ds:[COND_DEPTH]
	and	al, al
	je	ERROR_NO_IF
	cmp	al, byte ptr ds:[COND_TRUE_LEVEL]
	je	SET_IF_STATE
	cmp	al, byte ptr ds:[COND_FALSE_LEVEL]
	jne	DIR_ELSE_RET
	mov	byte ptr ds:[COND_FALSE_LEVEL], 0
	dec	byte ptr ds:[COND_DEPTH]
	jmp	bx

; DIR_ELSE: the ELSE directive.
DIR_ELSE:	call	DIRECTIVE_START_COND
	mov	al, byte ptr ds:[COND_DEPTH]
	and	al, al
	je	ERROR_NO_IF
	cmp	al, byte ptr ds:[COND_TRUE_LEVEL]
	je	SET_IF_STATE
	cmp	al, byte ptr ds:[COND_FALSE_LEVEL]
	je	@@1
	ret
@@1:	mov	byte ptr ds:[COND_TRUE_LEVEL], al
	mov	byte ptr ds:[COND_FALSE_LEVEL], 0
	jmp	END_OF_STATEMENT
; SET_IF_STATE: ELSE or ELSEIF after a true block: assembly turned off from this level
; ([COND_FALSE_LEVEL] := AL).
SET_IF_STATE:	mov	byte ptr ds:[COND_FALSE_LEVEL], al
; DIR_ELSE_RET: the return shared by ELSE and ELSEIF_COMMON (inside an outer false block: nothing
; to do).
DIR_ELSE_RET:	ret
; ERROR_NO_IF: "ELSE or ENDIF without IF" (no open conditional).
ERROR_NO_IF:	mov	cx, E_ELSE_WITHOUT_IF
	jmp	ERROR_REPORT

; DIR_ENDIF: the ENDIF directive.
DIR_ENDIF:	call	DIRECTIVE_START_COND
	mov	al, byte ptr ds:[COND_DEPTH]
	and	al, al
	je	ERROR_NO_IF
	dec	byte ptr ds:[COND_DEPTH]
	cmp	al, byte ptr ds:[COND_FALSE_LEVEL]
	jne	@@1
	mov	byte ptr ds:[COND_FALSE_LEVEL], 0
@@1:	cmp	byte ptr ds:[COND_FALSE_LEVEL], 0
	jne	@@2
	mov	al, byte ptr ds:[COND_DEPTH]
	mov	byte ptr ds:[COND_TRUE_LEVEL], al
@@2:	jmp	END_OF_STATEMENT

; DIR_INCLUDE: the INCLUDE directive.
DIR_INCLUDE:	call	DIRECTIVE_START
	jne	INCLUDE_SKIP_LINE
	call	PARSE_FILE_NAME
	jne	ERROR_NEED_FILE_NAME
	push	si
	call	far ptr FIND_INCLUDE
	call	far ptr BEGIN_SOURCE_FILE
	pop	si
	jmp	END_OF_STATEMENT

; INCLUDE_SKIP_LINE: INCLUDE and INCLUDELIB inside a false conditional (DIRECTIVE_START zero flag
; clear): the file name passed over with PARSE_FILE_NAME, then the rest of the line tokenized
; (SKIP_REST_OF_LINE); with no file name it just returns. No error is reported.
INCLUDE_SKIP_LINE:	call	PARSE_FILE_NAME
	jne	ERROR_NEED_FILE_NAME_RET
	jmp	SKIP_REST_OF_LINE

; ERROR_NEED_FILE_NAME: see the comment at PARSE_FILE_NAME, below.
ERROR_NEED_FILE_NAME:	mov	cx, E_NEED_INCLUDE_FILE_NAME
	call	ERROR_REPORT
; ERROR_NEED_FILE_NAME_RET: the return placed after ERROR_NEED_FILE_NAME (INCLUDE_SKIP_LINE's exit
; when no file name was parsed).
ERROR_NEED_FILE_NAME_RET:	ret

; DIR_INCLUDELIB: the INCLUDELIB directive.
DIR_INCLUDELIB:	call	DIRECTIVE_START
	jne	INCLUDE_SKIP_LINE
	call	PARSE_FILE_NAME
	jne	ERROR_NEED_FILE_NAME
	call	NOTE_INCLUDELIB
	jmp	END_OF_STATEMENT

; PARSE_FILE_NAME: the file name of INCLUDE or INCLUDELIB: BX its characters, CX its length, zero
; flag set; zero flag clear when there is none (the callers then report "Need file name after
; INCLUDE", ERROR_NEED_FILE_NAME, or, inside a false conditional, just return). In MASM mode the
; statement is tokenized again from its start (RESTART_STATEMENT) and the name is the characters up
; to a blank, a comma or the end (FILE_NAME_TEXT); in Ideal mode (MODEF_IDEAL) it is the next token,
; which must be a kind KIND_DIGIT_NAME token (LINE_END_OR_DIGIT_NAME), a quoted string, whose
; characters NUMBER_VALUE copies without the quotes into NUMBER_BUFFER (QUOTED_STRING_VALUE: BX =
; NUMBER_BUFFER, CX the count). A number token gives its value there instead (CX 1).
PARSE_FILE_NAME:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	call	RESTART_STATEMENT
	call	FILE_NAME_TEXT
	jne	@@2
	ret
@@1:	call	NEXT_TOKEN
	jne	@@2
	call	LINE_END_OR_DIGIT_NAME
	jne	@@2
	add	si, 2
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	xor	ah, ah
	call	NUMBER_VALUE
	xor	al, al
@@2:	ret

; DIR_DOT_ALPHA: the .ALPHA directive.
DIR_DOT_ALPHA:	call	DIRECTIVE_START
	jne	DIR_QDEBUG_SKIP
	or	word ptr ds:[OPTION_FLAGS], OPTF_ALPHABETIC
	jmp	END_OF_STATEMENT

; DIR_DOT_SEQ: the .SEQ directive.
DIR_DOT_SEQ:	call	DIRECTIVE_START
	jne	DIR_QDEBUG_SKIP
	and	word ptr ds:[OPTION_FLAGS], not OPTF_ALPHABETIC
	jmp	END_OF_STATEMENT

; DIR_QDEBUG: the ?DEBUG directive.
DIR_QDEBUG:	call	DIRECTIVE_START
	jne	DIR_QDEBUG_SKIP
	test	word ptr ds:[OPTION_FLAGS], OPTF_LINE_NUMBERS+OPTF_SYMBOLS
	jne	DIR_QDEBUG_SKIP
	call	NEXT_TOKEN_RAW
	jne	DIR_QDEBUG_SKIP
	push	ss
	pop	es
	mov	di, QDEBUG_SLOTS
	mov	cx, 6
	repne scasw
	jne	DIR_QDEBUG_SKIP
	add	si, 2
	mov	bx, 5
	sub	bx, cx
	shl	bx, 1
	jmp	word ptr [bx+QDEBUG_HANDLERS]
; DIR_QDEBUG_SKIP: SKIP_REST_OF_LINE: ?DEBUG's line ignored (directive stopped, debug options set by
; [OPTION_FLAGS] 4008h, or no known option), and the island for the directives near it.
DIR_QDEBUG_SKIP:	jmp	SKIP_REST_OF_LINE

; QDEBUG_C: the ?DEBUG option C.
QDEBUG_C:	call	NEXT_TOKEN
	jne	DIR_QDEBUG_SKIP
	add	si, 2
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	call	far ptr SMALL_ADDRESS_HANDLE
	call	NOTE_QDEBUG_COMMENT
	call	NEXT_TOKEN
	jne	@@1
	cmp	ax, word ptr ds:[KW_PLUS]
	je	DIR_QDEBUG_SKIP
@@1:	jmp	NOTE_QDEBUG_COMMENT_END

; QDEBUG_L: the ?DEBUG option L.
QDEBUG_L:	call	PARSE_OPERAND
	jne	DIR_QDEBUG_SKIP
	call	OPERAND_VALUE
	dec	ax
	jmp	NOTE_QDEBUG_LINE

; QDEBUG_S: the ?DEBUG option S.
QDEBUG_S:	call	NEXT_TOKEN
	jne	DIR_QDEBUG_SKIP
	add	si, 2
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	xor	ah, ah
	call	NUMBER_VALUE
	call	FIND_SYMBOL_OR_NUMBER
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	mov	byte ptr ds:[QDEBUG_MODULE_SET], 0FFh
	jmp	NOTE_MODULE

; QDEBUG_F: the ?DEBUG option F.
QDEBUG_F:	call	NEXT_TOKEN
	jne	DIR_QDEBUG_SKIP
	mov	ax, dx
	push	dx
	call	SYMBOL_KIND
	test	al, 20h
	je	@@2
	add	si, 2
	call	PARSE_OPERAND
	jne	@@2
	call	OPERAND_VALUE
	push	ax
	call	PARSE_OPERAND
	jne	@@1
	call	OPERAND_VALUE
	mov	ch, al
	pop	bx
	pop	ax
	call	far ptr HANDLE_ADDRESS
	push	bx
	push	cx
	push	si
	call	LABEL_LOCATION
	mov	di, si
	pop	si
	pop	cx
	pop	bx
	jmp	NOTE_QDEBUG_SYMBOL
@@1:	pop	bx
@@2:	pop	dx
	ret

; INS_CALL: the CALL instruction.
INS_CALL:	call	EMIT_PENDING_PROLOG
	jne	@@3
	mov	word ptr ds:[ITEM_NAME_SYMBOL], si
	call	PARSE_OPERAND
	jne	@@2
	mov	word ptr ds:[ITEM_NAME_TOKEN], si
	call	NEXT_TOKEN
	je	@@4
@@1:	call	ENC_CALL
	jmp	END_OF_STATEMENT
@@2:	mov	cx, E_TOO_FEW_OPERANDS
	call	ERROR_REPORT
	call	NEW_OPERAND
	jmp	@@1
@@3:	jmp	SKIP_REST_OF_LINE
@@4:	push	es
	call	PARSE_PROLOG_TYPE_TOKEN
	call	PARSE_LANGUAGE_TOKEN
	pop	es
	call	NEXT_TOKEN
	jne	@@1
	test	byte ptr ds:[PARSED_LANGUAGE], MODELF_LANGUAGE_GIVEN
	je	@@1
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@1
	add	si, 2
	push	si
	call	SKIP_REST_OF_LINE
	push	ss
	pop	es
	mov	di, CALLPROC_NAME
	mov	cx, 8
	call	far ptr PUSH_SOURCE
	pop	si
	mov	word ptr ds:[FRAME_OFFSET], 0
	mov	bx, offset CALL_ARGUMENTS
	test	byte ptr ds:[PARSED_LANGUAGE], MODELF_CALLEE_POPS
	jne	@@5
	mov	bx, offset CALL_ARGUMENTS_REVERSE
@@5:	call	bx
	push	ss
	pop	es
	push	si
	mov	di, GENERATED_LINE
	mov	si, CALL_TEXT
	call	COPY_STRING_NO_END
	mov	si, word ptr ds:[ITEM_NAME_SYMBOL]
	mov	bx, word ptr ds:[ITEM_NAME_TOKEN]
	call	CALL_ARG_TEXT
	mov	al, 0Dh
	stosb
	mov	bx, GENERATED_LINE
	call	far ptr QUEUE_TEXT_LINE
	test	byte ptr ds:[PARSED_LANGUAGE], MODELF_CALLEE_POPS
	jne	@@6
	mov	ax, word ptr ds:[FRAME_OFFSET]
	and	ax, ax
	je	@@6
	push	ss
	pop	es
	mov	di, ADD_SP_VALUE
	call	PUT_HEX_WORD
	mov	bx, ADD_SP_TEXT
	call	far ptr QUEUE_TEXT_LINE
@@6:	call	far ptr START_QUEUED_TEXT
	pop	si
	jmp	END_OF_STATEMENT
; CALL_ARGUMENTS, CALL_PUSH_ARGUMENT: the extended CALL's argument list (CALL proc language,
; arg, ...): a "PUSH arg" line queued for each (in the language's order), and ADD SP,n after for
; the C conventions.
CALL_ARGUMENTS	label	near
	mov	bx, offset CALL_PUSH_ARGUMENT
	jmp	PARSE_LIST
CALL_ARGUMENTS_REVERSE	label	near	; the extended CALL's arguments pushed last first (PARSED_LANGUAGE bit 20h clear)
@@7:	push	si
	call	NEXT_TOKEN
	je	@@8
	mov	cx, E_MISSING_TERM_IN_LIST
	call	ERROR_REPORT
	pop	ax
	ret
@@8:	add	si, 2
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@9
	call	NEXT_TOKEN
	je	@@8
	mov	word ptr ds:[ITEM_TYPE_STRUC], si
	jmp	short @@10
@@9:	call	@@7
@@10:	pop	si
	call	CALL_PUSH_ARGUMENT
	mov	si, word ptr ds:[ITEM_TYPE_STRUC]
	ret
CALL_PUSH_ARGUMENT:	push	si
	push	ss
	pop	es
	mov	di, GENERATED_LINE
	mov	si, PUSH_TEXT
	call	COPY_STRING_NO_END
	pop	si
	push	es
	push	di
	push	si
	call	PARSE_OPERAND
	je	@@1
	pop	ax
	pop	ax
	pop	ax
	ret
@@1:	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	call	PUSH_ARGUMENT_SIZE
	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0
	add	word ptr ds:[FRAME_OFFSET], ax
	mov	bx, si
	pop	si
	pop	di
	pop	es
	call	CALL_ARG_TEXT
	push	es
	push	di
	push	si
	call	PARSE_OPERAND
	je	@@1
	pop	ax
	pop	di
	pop	es
	mov	al, CR
	stosb
	push	si
	mov	bx, GENERATED_LINE
	call	far ptr QUEUE_TEXT_LINE
	pop	si
	xor	al, al
	ret

; CALL_ARG_TEXT: the tokens from SI up to BX written as text at ES:DI (DI advanced): each name as
; its symbol's name followed by a blank, any other token as its character; used for the extended
; CALL's queued "CALL target" and "PUSH arg" lines.
CALL_ARG_TEXT:	push	es
	push	di
	push	bx
	call	NEXT_TOKEN
	pop	bx
	mov	ax, dx
	pop	di
	pop	es
	and	ah, ah
	je	@@1
	push	bx
	push	si
	call	COPY_SYMBOL_NAME
	pop	si
	pop	bx
	mov	al, ' '
	stosb
	jmp	short @@2
@@1:	stosb
@@2:	add	si, 2
	cmp	si, bx
	jne	CALL_ARG_TEXT
	ret

; DIR_LOCAL: the LOCAL directive.
DIR_LOCAL:	call	DIRECTIVE_START
	jne	@@2
	call	NOTE_FRAME_NEEDED
	call	LOCAL_START_OFFSET
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_PROLOG_PENDING
	je	@@1
	sub	ax, word ptr ds:[PROC_LOCAL_SIZE]
	sbb	dx, word ptr ds:[PROC_LOCAL_SIZE+2]
@@1:	mov	word ptr ds:[FRAME_OFFSET], ax
	mov	word ptr ds:[FRAME_OFFSET+2], dx
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_CALLEE_POPS
	je	@@3
	push	si
	mov	bx, offset LOCAL_ITEM_SIZE
	call	PARSE_LIST
	pop	si
	push	word ptr ds:[FRAME_OFFSET]
	push	word ptr ds:[FRAME_OFFSET+2]
	mov	bx, offset LOCAL_ITEM_UP
	call	PARSE_LIST
	pop	word ptr ds:[FRAME_OFFSET+2]
	pop	word ptr ds:[FRAME_OFFSET]
	jmp	short @@4
@@2:	jmp	SKIP_REST_OF_LINE
@@3:	mov	bx, offset LOCAL_ITEM_DOWN
	call	PARSE_LIST
@@4:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_PROLOG_PENDING
	je	@@5
	call	LOCAL_START_OFFSET
	sub	ax, word ptr ds:[FRAME_OFFSET]
	sbb	dx, word ptr ds:[FRAME_OFFSET+2]
	mov	word ptr ds:[PROC_LOCAL_SIZE], ax
	mov	word ptr ds:[PROC_LOCAL_SIZE+2], dx
@@5:	call	NEXT_TOKEN
	jne	@@6
	cmp	ax, word ptr ds:[KW_EQUALS]
	jne	@@6
	add	si, 2
	call	NEXT_TOKEN
	jne	@@7
	mov	ax, dx
	call	NOT_A_NAME
	je	@@7
	add	si, 2
	mov	cx, ax
	call	LOCAL_START_OFFSET
	sub	ax, word ptr ds:[FRAME_OFFSET]
	sbb	dx, word ptr ds:[FRAME_OFFSET+2]
	call	NUMBER_EQUALS_VALUE
@@6:	jmp	END_OF_STATEMENT
@@7:	mov	cx, E_MISSING_ARGUMENT_SIZE
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT

; LOCAL_ITEM_SIZE, LOCAL_ITEM_UP, LOCAL_ITEM_DOWN: DIR_LOCAL's routines for each name (through
; PARSE_LIST), chosen by the procedure's language, not by the item: with PROCF_CALLEE_POPS (the
; language that pushes arguments in order and pops them itself, as in INS_CALL) LOCAL_ITEM_SIZE
; first moves the frame offset down by every item's size without defining anything, then
; LOCAL_ITEM_UP defines each name from there counting up (FRAME_ITEM_UP); otherwise LOCAL_ITEM_DOWN
; defines each below the last (FRAME_ITEM_DOWN). An item whose type is a forward reference
; ([ITEM_TYPE_SYMBOL] set) is "Illegal forward reference" (ERROR_ITEM_FORWARD_REF) in
; LOCAL_ITEM_SIZE and LOCAL_ITEM_DOWN, and passed over in LOCAL_ITEM_UP.
LOCAL_ITEM_SIZE:	call	ITEM_SIZE
	jne	DIR_LOCAL_RET
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0
	jne	LOCAL_ITEM_FORWARD_REF
	sub	word ptr ds:[FRAME_OFFSET], bx
	sbb	word ptr ds:[FRAME_OFFSET+2], cx
; RETURN_ZERO: return with AL = 0 (zero flag): the item done (LOCAL_ITEM_SIZE, or LOCAL_ITEM_UP with
; [ITEM_TYPE_SYMBOL] set).
RETURN_ZERO:	xor	al, al
; DIR_LOCAL_RET: the return shared by the LOCAL_ITEM_SIZE routines (ITEM_SIZE's failure kept).
DIR_LOCAL_RET:	ret
; LOCAL_ITEM_FORWARD_REF: ERROR_ITEM_FORWARD_REF for an item whose type is [ITEM_TYPE_SYMBOL]
; (LOCAL_ITEM_SIZE and LOCAL_ITEM_DOWN).
LOCAL_ITEM_FORWARD_REF:	jmp	ERROR_ITEM_FORWARD_REF
LOCAL_ITEM_UP:	call	ITEM_SIZE
	jne	DIR_LOCAL_RET
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0
	jne	RETURN_ZERO
	jmp	FRAME_ITEM_UP
LOCAL_ITEM_DOWN:	call	ITEM_SIZE
	jne	DIR_LOCAL_RET
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0
	jne	LOCAL_ITEM_FORWARD_REF
	jmp	FRAME_ITEM_DOWN

; LOCAL_START_OFFSET: DX:AX = where LOCAL's frame items start below BP: 0, or -2 when the MODEL's
; default prolog type (MODEL_PROLOG_TYPE) is 1, WINDOWS (whose prolog saves DS below BP; inferred).
; It tests the MODEL default, not the procedure's own prolog type.
LOCAL_START_OFFSET:	xor	ax, ax
	mov	dx, ax
	cmp	byte ptr ds:[MODEL_PROLOG_TYPE], 1
	jne	@@1
	mov	ax, 0FFFEh
	cwd
@@1:	ret

; DIR_ARG: the ARG directive.
DIR_ARG:	call	DIRECTIVE_START
	je	ARG_LIST
	db	0E9h	; jmp near ptr DIR_ARG_SKIP: a forward jump TASM would make short (EBh, nop), the displacement an expression
	dw	DIR_ARG_SKIP-($+2)

; ARG_LIST: the arguments of ARG and of a PROC line (from USES_LIST_TO_ARG_LIST): the first
; argument's frame offset (ARG_FRAME_START) is 2 for the saved BP plus the return address (2, or 4
; in a USE32 segment, doubled with RSF_FAR_PROC, a far procedure; inferred); while the procedure's
; prolog is pending (PROCF_PROLOG_PENDING) the items go above the arguments already declared
; (PROC_ARG_SIZE). Then RETURNS (PARSE_RETURNS) or the items: with PROCF_CALLEE_POPS all sizes added
; first (ARG_ITEM_SKIP), then each name defined from the top down (ARG_ITEM_DOWN); otherwise each
; upward (ARG_ITEMS, ARG_ITEM); then ARG_TOTALS.
ARG_LIST:	call	NOTE_FRAME_NEEDED
	mov	dx, 2
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	call	SEGMENT_USE32_FLAG
	mov	ax, 4
	jne	@@2
@@1:	mov	ax, 2
@@2:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	je	@@3
	shl	ax, 1
@@3:	add	ax, dx
	mov	word ptr ds:[ARG_FRAME_START], ax
	mov	word ptr ds:[FRAME_OFFSET], ax
	mov	word ptr ds:[FRAME_OFFSET+2], 0
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_PROLOG_PENDING
	je	@@4
	mov	ax, word ptr ds:[PROC_ARG_SIZE]
	mov	cx, word ptr ds:[PROC_ARG_SIZE+2]
	mov	bx, ax
	or	bx, cx
	je	@@4
	add	word ptr ds:[FRAME_OFFSET], ax
	adc	word ptr ds:[FRAME_OFFSET+2], cx
@@4:	call	NEXT_TOKEN
	jne	@@5
	cmp	ax, word ptr ds:[SYM_RETURNS]
	je	PARSE_RETURNS
@@5:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_CALLEE_POPS
	je	ARG_ITEMS
	push	si
	mov	bx, offset ARG_ITEM_SKIP
	call	PARSE_LIST
	pop	si
	push	word ptr ds:[FRAME_OFFSET]
	push	word ptr ds:[FRAME_OFFSET+2]
	mov	bx, offset ARG_ITEM_DOWN
	call	PARSE_LIST
	pop	word ptr ds:[FRAME_OFFSET+2]
	pop	word ptr ds:[FRAME_OFFSET]
	jmp	short ARG_TOTALS
; DIR_ARG_SKIP: DIR_ARG's exit when DIRECTIVE_START declines the line: on to SKIP_REST_OF_LINE.
DIR_ARG_SKIP:	jmp	SKIP_REST_OF_LINE

; ARG_ITEMS: ARG's list, each item through ARG_ITEM.
ARG_ITEMS:	mov	bx, offset ARG_ITEM
	call	PARSE_LIST

; ARG_TOTALS: after ARG's or PROC's arguments: while the procedure's prolog is pending
; (PROCF_PROLOG_PENDING) PROC_ARG_SIZE := the frame offset minus ARG_FRAME_START, the
; arguments' total size (for RET n); then an optional "= name" defines name as that size
; (NUMBER_EQUALS_VALUE; no name is "Missing argument size variable", ERROR_ARG_SIZE); then RETURNS
; (PARSE_RETURNS).
ARG_TOTALS:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_PROLOG_PENDING
	je	@@1
	mov	ax, word ptr ds:[FRAME_OFFSET]
	mov	dx, word ptr ds:[FRAME_OFFSET+2]
	sub	ax, word ptr ds:[ARG_FRAME_START]
	sbb	dx, 0
	mov	word ptr ds:[PROC_ARG_SIZE], ax
	mov	word ptr ds:[PROC_ARG_SIZE+2], dx
@@1:	call	NEXT_TOKEN
	jne	END_STATEMENT_JUMP_2
	cmp	ax, word ptr ds:[KW_EQUALS]
	jne	PARSE_RETURNS
	add	si, 2
	call	NEXT_TOKEN
	jne	ERROR_ARG_SIZE
	mov	ax, dx
	call	NOT_A_NAME
	je	ERROR_ARG_SIZE
	add	si, 2
	mov	cx, ax
	mov	ax, word ptr ds:[FRAME_OFFSET]
	mov	dx, word ptr ds:[FRAME_OFFSET+2]
	sub	ax, word ptr ds:[ARG_FRAME_START]
	sbb	dx, 0
	call	NUMBER_EQUALS_VALUE

; PARSE_RETURNS: ARG's RETURNS part: the arguments that stay on the stack.
PARSE_RETURNS:	call	NEXT_TOKEN
	jne	END_STATEMENT_JUMP_2
	cmp	ax, word ptr ds:[SYM_RETURNS]
	jne	END_STATEMENT_JUMP_2
	add	si, 2
	mov	bx, offset ARG_ITEM
	call	PARSE_LIST
; END_STATEMENT_JUMP_2: ARG's exit, with or without a RETURNS part: on to END_OF_STATEMENT.
END_STATEMENT_JUMP_2:	jmp	END_OF_STATEMENT

; ERROR_ARG_SIZE: "Missing argument size variable".
ERROR_ARG_SIZE:	mov	cx, E_MISSING_ARGUMENT_SIZE
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT

; ARG_ITEM_SKIP: see the comment at ARG_ITEM, below.
ARG_ITEM_SKIP:	call	ITEM_SIZE
	jne	ERROR_ARG_SIZE_RET
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0
	jne	ARG_ITEM_FORWARD_REF
	add	word ptr ds:[FRAME_OFFSET], bx
	adc	word ptr ds:[FRAME_OFFSET+2], cx
	xor	al, al
	ret

; ARG_ITEM_DOWN: see the comment at ARG_ITEM, below.
ARG_ITEM_DOWN:	call	ITEM_SIZE
	jne	ERROR_ARG_SIZE_RET
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0
	jne	RETURN_ZERO_2

; FRAME_ITEM_DOWN, FRAME_ITEM_UP: a frame item defined below the offset (which moves down first),
; or at it (which then moves up).
FRAME_ITEM_DOWN:	sub	word ptr ds:[FRAME_OFFSET], bx
	sbb	word ptr ds:[FRAME_OFFSET+2], cx
	call	DEFINE_FRAME_ITEM
	xor	al, al
	ret

; ARG_ITEM, ARG_ITEM_DOWN, ARG_ITEM_SKIP: ARG's (and RETURNS') routines for each name: defined at
; the frame offset, which moves up (or down) by its size; or only the offset moved.
ARG_ITEM:	call	ITEM_SIZE
	jne	ERROR_ARG_SIZE_RET
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0
	jne	ARG_ITEM_FORWARD_REF
FRAME_ITEM_UP:	push	bx
	push	cx
	call	DEFINE_FRAME_ITEM
	pop	cx
	pop	bx
	add	word ptr ds:[FRAME_OFFSET], bx
	adc	word ptr ds:[FRAME_OFFSET+2], cx
; RETURN_ZERO_2: a frame item's success return (AL = 0); ARG_ITEM_DOWN comes here to skip an
; item whose type is a forward reference.
RETURN_ZERO_2:	xor	al, al
; ERROR_ARG_SIZE_RET: a frame item routine's plain return (ITEM_SIZE's failure flags kept).
ERROR_ARG_SIZE_RET:	ret
; ARG_ITEM_FORWARD_REF: a frame item whose type is a forward reference: ERROR_ITEM_FORWARD_REF.
ARG_ITEM_FORWARD_REF:	jmp	ERROR_ITEM_FORWARD_REF

; DIR_USES: the USES directive.
DIR_USES:	call	DIRECTIVE_START
	jne	@@3
	call	NOTE_FRAME_NEEDED
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_LANGUAGE_GIVEN
	jne	@@1
	mov	cx, E_USES_WITHOUT_LANGUAGE+ERRF_WARNING
	call	ERROR_REPORT
@@1:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_PROLOG_PENDING
	jne	@@2
	mov	byte ptr ds:[USES_COUNT], 0
@@2:	mov	bx, offset USES_REGISTER
	call	PARSE_LIST
	jmp	END_OF_STATEMENT
@@3:	jmp	SKIP_REST_OF_LINE

; USES_REGISTER: one register of a USES list (eight at most).
USES_REGISTER:	call	NEXT_TOKEN
	jne	@@3
	call	NOT_A_NAME
	je	@@2
	add	si, 2
	mov	ax, dx
	mov	bl, byte ptr ds:[USES_COUNT]
	cmp	bl, 8
	je	@@1
	inc	byte ptr ds:[USES_COUNT]
	xor	bh, bh
	shl	bx, 1
	mov	word ptr [bx+USES_REGISTERS], ax
	xor	al, al
	ret
@@1:	mov	cx, E_TOO_MANY_USES_REGISTERS
	call	ERROR_REPORT
	xor	al, al
	ret
@@2:	xor	al, al
	dec	al
@@3:	ret

; DIR_EXTRN: the EXTRN directive.
DIR_EXTRN:	call	DIRECTIVE_START
	jne	@@1
	call	RESTART_STATEMENT
	mov	bx, offset EXTRN_PARSE_ITEM
	call	PARSE_LIST
	jmp	END_OF_STATEMENT
@@1:	jmp	SKIP_REST_OF_LINE
; EXTRN_PARSE_ITEM: one EXTRN item parsed (language, name, type), then EXTRN_ITEM.
EXTRN_PARSE_ITEM	label	near
	call	NAME_TYPE_LANG
	jne	DIR_EXTRN_RET
; EXTRN_ITEM: one name of an EXTRN list (after EXTRN_PARSE_ITEM), or a GLOBAL name not defined in
; this module (GLOBAL_ITEM's later passes): made an external of its type ([ITEM_TYPE_CODE],
; [ITEM_TYPE_STRUC]): a label type (code bit 20h) at EXTRN_LABEL_ITEM, any other at EXTRN_DEFINE.
; Nothing is done when the type is a forward reference ([ITEM_TYPE_SYMBOL] set). Zero flag set on
; return.
EXTRN_ITEM:	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0
	jne	EXTRN_ITEM_DONE
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]
	mov	di, word ptr ds:[ITEM_TYPE_STRUC]
	test	bl, KIND_LABEL
	jne	EXTRN_LABEL_ITEM
; EXTRN_DEFINE: the symbol ES:BP made an external of a data type (CHECK_EXTERN_NAME, then
; DEFINE_EXTERN_SYMBOL); COMM's items come here too. AL = 0.
EXTRN_DEFINE:	call	CHECK_EXTERN_NAME
	jne	EXTRN_ITEM_DONE
	call	XREF_DEF_IF_LISTING
	call	DEFINE_EXTERN_SYMBOL
; EXTRN_ITEM_DONE: an EXTRN item's success return (AL = 0), also when the item is skipped.
EXTRN_ITEM_DONE:	xor	al, al
	ret
; EXTRN_LABEL_ITEM: the symbol ES:BP made an external label of the type BL (DEFINE_EXTRN_LABEL), its
; type and size from the item's type and count (SET_SYMBOL_SIZE_LENGTH). AL = 0.
EXTRN_LABEL_ITEM:	mov	ax, di
	or	bl, 10h
	call	CHECK_LABEL_NAME
	jne	EXTRN_ITEM_DONE
	call	XREF_DEF_IF_LISTING
	call	DEFINE_EXTRN_LABEL
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]
	mov	cx, word ptr ds:[ITEM_TYPE_STRUC]
	call	TYPE_SIZE
	mov	cx, word ptr ds:[ITEM_COUNT]
	mov	di, word ptr ds:[ITEM_COUNT+2]
	call	SET_SYMBOL_SIZE_LENGTH
	xor	al, al
; DIR_EXTRN_RET: an EXTRN item's return with NAME_TYPE_LANG's failure flags.
DIR_EXTRN_RET:	ret

; DIR_COMM: the COMM directive.
DIR_COMM:	call	DIRECTIVE_START
	jne	@@1
	call	RESTART_STATEMENT
	mov	bx, offset COMM_ITEM
	call	PARSE_LIST
	jmp	END_OF_STATEMENT
@@1:	jmp	SKIP_REST_OF_LINE
COMM_ITEM	label	near	; DIR_COMM's item routine for PARSE_LIST
	push	word ptr ds:[MODE_FLAGS]
	or	word ptr ds:[MODE_FLAGS], MODEF_P386
	call	COMM_ITEM_TYPE
	pop	word ptr ds:[MODE_FLAGS]
	jne	@@4
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0
	jne	@@3
	mov	cx, word ptr ds:[ITEM_NAME_SYMBOL]
	jcxz	@@3
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]
	mov	di, word ptr ds:[ITEM_TYPE_STRUC]
	test	bl, KIND_LABEL
	jne	@@2
	jmp	EXTRN_DEFINE
@@2:	mov	ax, di
	or	bl, 10h
	call	CHECK_LABEL_NAME
	jne	@@3
	call	XREF_DEF_IF_LISTING
	push	si
	push	ax
	push	bx
	mov	cx, ax
	call	TYPE_SIZE
	mov	cx, word ptr ds:[ITEM_BRACKET_COUNT]	; (*1)
	mov	di, word ptr ds:[ITEM_BRACKET_COUNT+2]
	call	MUL_CHECKED
	mov	dx, word ptr [bx]
	mov	si, word ptr [bx+2]
	pop	bx
	pop	ax
	mov	cx, word ptr ds:[ITEM_COUNT]
	mov	di, word ptr ds:[ITEM_COUNT+2]
	mov	bh, byte ptr ds:[COMM_DISTANCE]
	call	DEFINE_COMM_SYMBOL
	pop	si
@@3:	xor	al, al
@@4:	ret

; DIR_GLOBAL: the GLOBAL directive.
DIR_GLOBAL:	call	DIRECTIVE_START
	jne	@@1
	call	RESTART_STATEMENT
	mov	bx, offset GLOBAL_ITEM
	call	PARSE_LIST
	jmp	END_OF_STATEMENT
@@1:	jmp	SKIP_REST_OF_LINE

; GLOBAL_ITEM: one name of a GLOBAL list (only GLOBAL; PUBLIC uses PUBLIC_ITEM), its language and
; type parsed (NAME_TYPE_LANG). A name not yet defined: while
; PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND are clear (the first pass) declared GLOBAL with its type
; (MAKE_GLOBAL, unless the type is a forward reference) and the line marked as having a forward
; reference; in a later pass made an external (EXTRN_ITEM) if it was used in this module
; (GLOBAL_WAS_USED: UNDEF_FLAGS bit 80h, set when its type or length was asked for, GLOBAL_TYPE and
; SYMBOL_LENGTH), else left alone. A defined name is made public (MARK_PUBLIC): an external label
; (KIND_LABEL+KIND_LABEL_EXTERNAL) goes to EXTRN_ITEM instead; a text macro (kind KIND_TEXT_MACRO)
; is "Can't make variable public"; an external (KIND_EXTERNAL) is left alone; a label whose kind
; (type code), structure or count (SYMBOL_LENGTH) differs from the GLOBAL's, or an equate
; (KIND_EQUATE, KIND_NUMERIC_EQU) given a type, gets the warning "Global type doesn't match symbol
; type" (when WARNF_GTP).
GLOBAL_ITEM:	call	NAME_TYPE_LANG
	jne	@@2
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]
	call	SYMBOL_KIND
	mov	bh, al
	and	bh, KIND_MASK
	cmp	bh, KIND_UNDEFINED
	jne	@@5
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	@@3
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0
	jne	@@1
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]
	mov	ax, word ptr ds:[ITEM_TYPE_STRUC]
	call	MAKE_GLOBAL
@@1:	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	xor	al, al
@@2:	ret
@@3:	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]
	call	GLOBAL_WAS_USED
	je	@@10
@@4:	jmp	EXTRN_ITEM
@@5:	test	bh, 20h
	je	@@6
	test	bh, 10h
	jne	@@4
	and	bh, bh
	je	@@9
	cmp	bh, byte ptr ds:[ITEM_TYPE_CODE]
	jne	@@8
	cmp	di, word ptr ds:[ITEM_TYPE_STRUC]
	jne	@@8
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_LENGTH
	cmp	ax, word ptr ds:[ITEM_COUNT]
	jne	@@8
	cmp	dx, word ptr ds:[ITEM_COUNT+2]
	jne	@@8
	jmp	short @@9
@@6:	and	bh, 1Fh
	cmp	bh, 1
	je	@@11
	cmp	bh, 9
	je	@@10
	cmp	bh, 8
	je	@@7
	cmp	bh, 0Ch
	jne	@@9
@@7:	cmp	byte ptr ds:[ITEM_TYPE_CODE], TC_NONE
	je	@@9
@@8:	test	word ptr ds:[WARNING_FLAGS], WARNF_GTP
	je	@@9
	mov	di, word ptr ds:[ITEM_NAME_SYMBOL]
	mov	cx, E_GLOBAL_TYPE_MISMATCH+ERRF_WARNING+ERRF_SYMBOL
	call	ERROR_REPORT
@@9:	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	MARK_PUBLIC
@@10:	xor	al, al
	ret
@@11:	mov	di, word ptr ds:[ITEM_NAME_SYMBOL]
	mov	cx, E_CANT_MAKE_VARIABLE_PUBLIC+ERRF_SYMBOL
	call	ERROR_REPORT
	xor	al, al
	ret

; DIR_PUBLIC: the PUBLIC directive.
DIR_PUBLIC:	call	DIRECTIVE_START
	jne	@@1
	call	RESTART_STATEMENT
	mov	bx, offset PUBLIC_ITEM
	call	PARSE_LIST
	jmp	END_OF_STATEMENT
@@1:	jmp	SKIP_REST_OF_LINE

; PUBLIC_ITEM, PUBLICDLL_ITEM: one name of a PUBLIC or PUBLICDLL list (its language first,
; PARSE_LANG_MODIFIERS), made public through MAKE_PUBLIC or MAKE_PUBLICDLL (AX its token, DX its
; symbol).
PUBLIC_ITEM:	call	PARSE_LANG_MODIFIERS
	jne	@@1
	mov	ax, word ptr ds:[ITEM_NAME_TOKEN]
	mov	dx, word ptr ds:[ITEM_NAME_SYMBOL]
	call	MAKE_PUBLIC
	xor	al, al
@@1:	ret

; DIR_PUBLICDLL: the PUBLICDLL directive.
DIR_PUBLICDLL:	call	DIRECTIVE_START
	jne	@@1
	call	RESTART_STATEMENT
	mov	bx, offset PUBLICDLL_ITEM
	call	PARSE_LIST
	jmp	END_OF_STATEMENT
@@1:	jmp	SKIP_REST_OF_LINE
PUBLICDLL_ITEM:	call	PARSE_LANG_MODIFIERS
	jne	@@1
	mov	ax, word ptr ds:[ITEM_NAME_TOKEN]
	mov	dx, word ptr ds:[ITEM_NAME_SYMBOL]
	call	MAKE_PUBLICDLL
	xor	al, al
@@1:	ret

; DIR_ASSUME: the ASSUME directive.
DIR_ASSUME:	call	DIRECTIVE_START
	jne	@@1
	mov	bx, offset ASSUME_ITEM
	call	PARSE_LIST
	jmp	END_OF_STATEMENT
@@1:	jmp	SKIP_REST_OF_LINE

; ASSUME_ITEM: one item of an ASSUME: a segment register, a colon, and a segment, group or
; NOTHING.
ASSUME_ITEM:	call	NEXT_TOKEN
	jne	@@7
	cmp	ax, word ptr ds:[KW_NOTHING]
	je	@@1
	call	NOT_A_NAME
	jne	@@2
	xor	al, al
	dec	al
	ret
@@1:	call	ASSUME_NOTHING_ALL
	add	si, 2
	xor	al, al
	ret
@@2:	add	si, 2
	push	ax
	call	NEXT_TOKEN
	pop	bx
	jne	@@7
	cmp	ax, word ptr ds:[KW_COLON]
	mov	ax, bx
	je	@@3
	mov	cx, E_NEED_COLON
	call	ERROR_REPORT
	jmp	short @@4
@@3:	add	si, 2
@@4:	push	ax
	call	PARSE_OPERAND
	pop	ax
	je	@@5
	mov	cx, E_NEED_EXPRESSION
	call	ERROR_REPORT
	push	ax
	call	NEW_OPERAND
	pop	ax
@@5:	call	IS_REGISTER_SYMBOL
	je	@@6
	mov	cx, E_ASSUME_NEEDS_SEGREG
	call	ERROR_REPORT
	xor	al, al
	ret
@@6:	mov	cx, ax
	jmp	ASSUME_ITEM_VALUE
@@7:	ret

; DIR_PURGE: the PURGE directive.
DIR_PURGE:	call	DIRECTIVE_START
	jne	@@4
@@1:	call	@@5
	je	@@2
	mov	cx, E_MISSING_TERM_IN_LIST
	call	ERROR_REPORT
@@2:	call	NEXT_TOKEN
	jne	@@3
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@3
	add	si, 2
	jmp	@@1
@@3:	jmp	END_OF_STATEMENT
@@4:	jmp	SKIP_REST_OF_LINE
@@5:	call	NEXT_TOKEN_RAW
	jne	@@8
	call	NOT_A_NAME
	je	@@7
	add	si, 2
	call	far ptr HANDLE_ADDRESS
	push	es
	push	bp
	call	IS_MACRO_WITH_BODY
	pop	bp
	pop	es
	jne	@@6
	call	CHECK_MACRO_NAME
	jne	@@6
	call	DEFINE_MACRO_SYMBOL
@@6:	xor	al, al
	ret
@@7:	xor	al, al
	dec	al
@@8:	ret

; DIR_PCT: the % directive.
DIR_PCT:	call	RESTART_STATEMENT
	call	NEW_REPEAT_BLOCK
	call	TOKEN_POSITION
	push	cx
	call	NEXT_TOKEN_RAW_BACKSLASH
	pop	si
	push	es
	push	bp
	call	MACRO_STORE_LINE
	pop	bp
	pop	es
	mov	ax, word ptr ds:[SYM_MACRO]
	push	es
	push	bp
	call	EXPAND_PCT_LINE
	pop	bp
	pop	es
	jmp	FREE_PARAGRAPH

; DIR_REPT: the REPT directive.
DIR_REPT:	call	DIRECTIVE_START
	jne	@@3
	call	PARSE_OPERAND
	je	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	jne	@@1
	mov	cx, E_NEED_EXPRESSION
	call	ERROR_REPORT
@@1:	call	NEW_OPERAND
@@2:	call	OPERAND_VALUE
	mov	word ptr ds:[REPT_COUNT], ax
	mov	word ptr ds:[REPT_COUNT+2], cx
	call	END_OF_STATEMENT
	call	NEW_REPEAT_BLOCK
	mov	word ptr ds:[MACRO_BLOCK], bp
	mov	word ptr ds:[MACRO_BLOCK+2], es
	call	MACRO_BODY_START
	mov	bx, word ptr ds:[REPT_COUNT]
	mov	dx, word ptr ds:[REPT_COUNT+2]
	mov	ax, word ptr ds:[SYM_REPT]
	les	bp, dword ptr ds:[MACRO_BLOCK]
	call	EXPAND_REPT
	les	bp, dword ptr ds:[MACRO_BLOCK]
	jmp	FREE_PARAGRAPH
@@3:	jmp	SKIP_MACRO_BODY

; DIR_IRP: the IRP directive.
DIR_IRP:	call	DIRECTIVE_START
	jne	@@4
	call	NEW_REPEAT_BLOCK
	mov	word ptr ds:[MACRO_BLOCK], bp
	mov	word ptr ds:[MACRO_BLOCK+2], es
	call	NEXT_TOKEN_RAW
	jne	@@3
	mov	ax, dx
	call	NOT_A_NAME
	je	@@3
	les	bp, dword ptr ds:[MACRO_BLOCK]
	call	ADD_MACRO_ARG
	add	si, 2
	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@2
	add	si, 2
	call	PARSE_IRP
	call	MACRO_BODY_START
	les	bp, dword ptr ds:[MACRO_BLOCK]
	mov	ax, word ptr ds:[SYM_IRP]
	call	EXPAND_IRP
@@1:	les	bp, dword ptr ds:[MACRO_BLOCK]
	jmp	FREE_PARAGRAPH
@@2:	mov	cx, E_MISSING_ARGUMENT_LIST
	call	ERROR_REPORT
	jmp	@@1
@@3:	mov	cx, E_MISSING_DUMMY_ARGUMENT
	call	ERROR_REPORT
	jmp	@@1
@@4:	jmp	SKIP_MACRO_BODY

; DIR_IRPC: the IRPC directive.
DIR_IRPC:	call	DIRECTIVE_START
	jne	@@4
	call	NEW_REPEAT_BLOCK
	mov	word ptr ds:[MACRO_BLOCK], bp
	mov	word ptr ds:[MACRO_BLOCK+2], es
	call	NEXT_TOKEN_RAW
	jne	@@3
	mov	ax, dx
	call	NOT_A_NAME
	je	@@3
	les	bp, dword ptr ds:[MACRO_BLOCK]
	call	ADD_MACRO_ARG
	add	si, 2
	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@2
	add	si, 2
	call	PARSE_IRPC
	call	MACRO_BODY_START
	les	bp, dword ptr ds:[MACRO_BLOCK]
	mov	ax, word ptr ds:[SYM_IRPC]
	call	EXPAND_IRPC
@@1:	les	bp, dword ptr ds:[MACRO_BLOCK]
	jmp	FREE_PARAGRAPH
@@2:	mov	cx, E_MISSING_ARGUMENT_LIST
	call	ERROR_REPORT
	jmp	@@1
@@3:	mov	cx, E_MISSING_DUMMY_ARGUMENT
	call	ERROR_REPORT
	jmp	@@1
@@4:	jmp	SKIP_MACRO_BODY

; NAMED_MACRO: name MACRO (MASM's order), into DEFINE_MACRO.
NAMED_MACRO:	call	DIRECTIVE_START
	jne	ERROR_MACRO_ID_TO_SKIP_MACRO_BODY
	call	NAME_SYMBOL
	sub	si, 2
	mov	ax, dx
	jmp	short DEFINE_MACRO

; DIR_MACRO: the MACRO directive.
DIR_MACRO:	call	DIRECTIVE_START
	jne	ERROR_MACRO_ID_TO_SKIP_MACRO_BODY
	call	NEXT_TOKEN_RAW
	jne	ERROR_MACRO_ID
	call	NOT_A_NAME
	je	ERROR_MACRO_ID
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	DEFINE_MACRO
	mov	cx, E_NAME_MUST_COME_FIRST
	jmp	ERROR_REPORT
; DEFINE_MACRO: the macro's name symbol AX checked and made a macro (DEFINE_MACRO_WITH_BODY), its
; block kept at [MACRO_BLOCK]; then its parameters.
DEFINE_MACRO:	call	far ptr HANDLE_ADDRESS
	call	CHECK_MACRO_NAME
	jne	ERROR_MACRO_ID_TO_SKIP_MACRO_BODY
	call	XREF_DEF_IF_LISTING
	call	DEFINE_MACRO_WITH_BODY
	mov	word ptr ds:[MACRO_BLOCK], bp
	mov	word ptr ds:[MACRO_BLOCK+2], es
@@1:	add	si, 2
	call	NEXT_TOKEN_RAW
	jne	MACRO_BODY_START
	mov	ax, dx
	call	NOT_A_NAME
	je	@@2
	add	si, 2
	les	bp, dword ptr ds:[MACRO_BLOCK]
	call	ADD_MACRO_ARG
	call	NEXT_TOKEN_RAW
	jne	MACRO_BODY_START
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@1
@@2:	mov	cx, E_ILLEGAL_MACRO_ARGUMENT
	call	ERROR_REPORT
	jmp	short MACRO_BODY_START

; ERROR_MACRO_ID: "Missing macro ID".
ERROR_MACRO_ID:	mov	cx, E_MISSING_MACRO_ID
	call	ERROR_REPORT
; ERROR_MACRO_ID_TO_SKIP_MACRO_BODY: go on at SKIP_MACRO_BODY, the macro's body passed over: a jump
; island placed after ERROR_MACRO_ID, which falls into it; NAMED_MACRO and DIR_MACRO jump here in a
; false conditional, DEFINE_MACRO when the name is refused.
ERROR_MACRO_ID_TO_SKIP_MACRO_BODY:	jmp	SKIP_MACRO_BODY

; MACRO_BODY_START: a macro's body begins (nesting 1), then its lines are read.
MACRO_BODY_START:	mov	word ptr ds:[MACRO_NESTING], 1

; MACRO_BODY_LINE, MACRO_KEEP_LINE: read a macro's body: its LOCAL lines first (each name added),
; then each line kept until the ENDM that closes it (a nested MACRO counted).
MACRO_BODY_LINE:	call	NEXT_LINE
	mov	word ptr ds:[MACRO_LINE_START], si
	xor	si, si
	call	TOKEN_POSITION
	push	cx
	call	NEXT_TOKEN_RAW_BACKSLASH
	pop	cx
	jne	MACRO_KEEP_LINE
	cmp	ax, word ptr ds:[SYM_LOCAL]
	jne	MACRO_LINE_KIND
; MACRO_LOCAL_NEXT, MACRO_LOCAL_NAME: a macro body's LOCAL line: each name added as a local.
MACRO_LOCAL_NEXT	label	near
@@1:	add	si, 2
	call	NEXT_TOKEN_RAW
	jne	MACRO_BODY_LINE
	mov	ax, dx
MACRO_LOCAL_NAME	label	near
	call	NOT_A_NAME
	je	@@2
	add	si, 2
	les	bp, dword ptr ds:[MACRO_BLOCK]
	call	ADD_MACRO_LOCAL
	call	NEXT_TOKEN_RAW
	jne	MACRO_BODY_LINE
	cmp	ax, word ptr ds:[KW_COMMA]
	je	MACRO_LOCAL_NEXT
@@2:	mov	cx, E_ILLEGAL_LOCAL_ARGUMENT
	call	ERROR_REPORT
	jmp	MACRO_BODY_LINE
; MACRO_BODY_END: return from the body reader (MACRO_BODY_START, MACRO_BODY_LINE) once the closing
; ENDM is found (MACRO_LINE_KIND; any text before the ENDM kept as a last line); a jump island
; placed after MACRO_LOCAL_NAME.
MACRO_BODY_END:	ret
; MACRO_KEEP_LINE: keep the body line at [MACRO_LINE_START] (MACRO_STORE_LINE), then read the next
; one.
MACRO_KEEP_LINE:	les	bp, dword ptr ds:[MACRO_BLOCK]
	mov	si, word ptr ds:[MACRO_LINE_START]
	call	MACRO_STORE_LINE
	call	NEXT_LINE
	mov	word ptr ds:[MACRO_LINE_START], si
	xor	si, si

; MACRO_KEEP_TOKEN, MACRO_LINE_KIND: a macro body line kept; its first word checked for nested
; MACRO/REPT/IRP/ENDM.
MACRO_KEEP_TOKEN:	call	TOKEN_POSITION
	push	cx
	call	NEXT_TOKEN_RAW_BACKSLASH
	pop	cx
	jne	MACRO_KEEP_LINE
MACRO_LINE_KIND:	mov	word ptr ds:[MACRO_LINE_TOKEN_POS], cx
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	push	ax
	add	si, 2
	call	NEXT_TOKEN_RAW_BACKSLASH
	mov	dx, ax
	pop	ax
	jne	@@1
	cmp	dx, word ptr ds:[SYM_MACRO]
	je	@@3
	cmp	dx, word ptr ds:[KW_COLON]
	jne	@@1
	add	si, 2
	jmp	MACRO_KEEP_TOKEN
@@1:	cmp	ax, word ptr ds:[SYM_PERCENT]
	jne	@@2
	mov	ax, dx
@@2:	cmp	ax, word ptr ds:[SYM_MACRO]
	je	@@3
	cmp	ax, word ptr ds:[SYM_REPT]
	je	@@3
	cmp	ax, word ptr ds:[SYM_IRP]
	je	@@3
	cmp	ax, word ptr ds:[SYM_IRPC]
	je	@@3
	cmp	ax, word ptr ds:[SYM_ENDM]
	jne	MACRO_KEEP_LINE
	dec	word ptr ds:[MACRO_NESTING]
	jne	MACRO_KEEP_LINE
	mov	si, word ptr ds:[MACRO_LINE_START]
	mov	bx, word ptr ds:[MACRO_LINE_TOKEN_POS]
	cmp	si, bx
	je	MACRO_BODY_END
	mov	al, byte ptr [bx]
	push	ax
	push	bx
	mov	byte ptr [bx], CR
	les	bp, dword ptr ds:[MACRO_BLOCK]
	call	MACRO_STORE_LINE
	pop	bx
	pop	ax
	mov	byte ptr [bx], al
	jmp	MACRO_BODY_END
@@3:	inc	word ptr ds:[MACRO_NESTING]
	jmp	MACRO_KEEP_LINE

; SKIP_MACRO_BODY: pass over a macro's or repeat block's body without storing it: lines are read
; (NEXT_LINE, each through DIRECTIVE_START for the listing) up to the ENDM that closes it, nested
; MACRO, REPT, IRP and IRPC blocks counted (MACRO_NESTING; in MASM mode "name MACRO" and a leading
; "label:" are recognized, a leading % passed over). Used for REPT, IRP, IRPC and MACRO in a false
; conditional, and for a MACRO whose name is missing or refused.
SKIP_MACRO_BODY:	mov	word ptr ds:[MACRO_NESTING], 1
@@1:	call	NEXT_LINE
	call	DIRECTIVE_START
	xor	si, si
@@2:	call	NEXT_TOKEN_RAW_BACKSLASH
	jne	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@3
	push	ax
	add	si, 2
	call	NEXT_TOKEN_RAW_BACKSLASH
	mov	dx, ax
	pop	ax
	jne	@@3
	cmp	dx, word ptr ds:[SYM_MACRO]
	je	@@5
	cmp	dx, word ptr ds:[KW_COLON]
	jne	@@3
	add	si, 2
	jmp	@@2
@@3:	cmp	ax, word ptr ds:[SYM_PERCENT]
	jne	@@4
	mov	ax, dx
@@4:	cmp	ax, word ptr ds:[SYM_MACRO]
	je	@@5
	cmp	ax, word ptr ds:[SYM_REPT]
	je	@@5
	cmp	ax, word ptr ds:[SYM_IRP]
	je	@@5
	cmp	ax, word ptr ds:[SYM_IRPC]
	jne	@@6
@@5:	inc	word ptr ds:[MACRO_NESTING]
	jmp	@@1
@@6:	cmp	ax, word ptr ds:[SYM_ENDM]
	jne	@@1
	dec	word ptr ds:[MACRO_NESTING]
	jne	@@1
	ret

; DIR_END: the END directive.
DIR_END:	call	DIRECTIVE_START
	jne	@@5
	call	PARSE_OPERAND
	je	@@1
	cmp	byte ptr ds:[STARTUP_SEEN], 0
	je	@@2
	call	EMIT_STARTUP_END
	jmp	short @@4
@@1:	call	END_START_ADDRESS
	jmp	short @@3
@@2:	call	NO_START_ADDRESS
@@3:	mov	byte ptr ds:[END_SEEN], 0FFh
@@4:	jmp	END_OF_STATEMENT
@@5:	jmp	SKIP_REST_OF_LINE

; DIR_PROC: the PROC directive.
DIR_PROC:	call	DIRECTIVE_START
	jne	@@3
	call	RESTART_STATEMENT
	call	PARSE_LANG_MODIFIERS
	jne	@@2
	call	TYPE_PREFIX_TOKEN
	je	@@1
	call	TYPE_PROC
@@1:	jmp	PROC_DEFINE_LABEL
@@2:	mov	cx, E_DECLARATION_NEEDS_NAME
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
@@3:	jmp	SKIP_REST_OF_LINE

; NAMED_PROC: name PROC (MASM's order): its language, distance and prolog type, then PROC_BODY.
NAMED_PROC:	call	DIRECTIVE_START
	jne	@@4
	push	dx
	call	PARSE_PROLOG_TYPE_TOKEN
	call	PARSE_LANGUAGE_TOKEN
	call	TYPE_PREFIX_TOKEN
	jne	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS+MODEF_NOMASM51
	jne	@@2
	push	es
	push	bp
	mov	al, byte ptr ds:[PARSED_LANGUAGE]
	push	ax
	call	PARSE_LANGUAGE_TOKEN
	pop	ax
	pop	bp
	pop	es
	xchg	byte ptr ds:[PARSED_LANGUAGE], al
	jne	@@2
	xchg	byte ptr ds:[PARSED_LANGUAGE], al
	jmp	short @@2
@@1:	call	TYPE_PROC
@@2:	pop	dx
	push	es
	push	bp
	test	byte ptr ds:[PARSED_LANGUAGE], MODELF_LANGUAGE_GIVEN
	je	@@3
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS+MODEF_NOMASM51
	jne	@@3
	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]
	push	ax
	and	byte ptr ds:[MODEL_AND_LANGUAGE], not MODELF_LANGUAGE
	mov	al, byte ptr ds:[PARSED_LANGUAGE]
	or	byte ptr ds:[MODEL_AND_LANGUAGE], al
	call	DECORATE_PROC_NAME
	pop	ax
	mov	byte ptr ds:[MODEL_AND_LANGUAGE], al
@@3:	call	NAME_SYMBOL
	pop	bp
	pop	es
	mov	word ptr ds:[ITEM_NAME_SYMBOL], dx
	mov	word ptr ds:[ITEM_NAME_TOKEN], ax
	jmp	short PROC_DEFINE_LABEL
@@4:	jmp	SKIP_REST_OF_LINE

; ERROR_NEED_POINTER_TYPE: "Expecting pointer type" for PROC's distance.
ERROR_NEED_POINTER_TYPE:	mov	cx, E_NEED_POINTER_TYPE
	call	ERROR_REPORT
	jmp	short PROC_BODY
; PROC_DEFINE_LABEL: PROC's name taken: "Directive not allowed inside structure definition"
; in a structure; else the distance (TYPE_OPERAND, which must be a label type) and the name defined
; here as a label.
PROC_DEFINE_LABEL:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	PROC_BODY_ERROR
	call	TYPE_OPERAND
	and	ax, ax
	jne	PROC_BODY
	test	bl, 20h
	je	ERROR_NEED_POINTER_TYPE
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	mov	ax, di
	call	CHECK_LABEL_NAME
	jne	PROC_BODY
	call	DEFINE_HERE
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	PROC_BODY
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	NOTE_LABEL_DEFINED

; PROC_BODY: a PROC's attributes taken: the procedure opened (OPEN_PROCEDURE), its prolog type and
; language set in PROC_LANGUAGE_FLAGS; with a language under MASM51 and QUIRKS together
; (MODEF_NOQUIRKS+MODEF_NOMASM51 clear) the name is made public (MAKE_PUBLIC). Then the rest of the
; line: nothing (PROC_FRAME_CHECK), USES (USES_LIST), or the arguments (ARG_LIST, past a comma if
; there is one).
PROC_BODY:	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]
	call	OPEN_PROCEDURE
	and	byte ptr ds:[PROC_LANGUAGE_FLAGS], not (PROCF_LANGUAGE_GIVEN+PROCF_CALLEE_POPS+PROCF_PROLOG_TYPE)
	mov	al, byte ptr ds:[PARSED_PROLOG_TYPE]
	or	byte ptr ds:[PROC_LANGUAGE_FLAGS], al
	mov	al, byte ptr ds:[PARSED_LANGUAGE]
	and	al, MODELF_LANGUAGE_GIVEN+MODELF_CALLEE_POPS
	or	byte ptr ds:[PROC_LANGUAGE_FLAGS], al
	test	al, MODELF_LANGUAGE_GIVEN
	je	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS+MODEF_NOMASM51
	jne	@@1
	mov	ax, word ptr ds:[ITEM_NAME_TOKEN]
	mov	dx, word ptr ds:[ITEM_NAME_SYMBOL]
	call	MAKE_PUBLIC
@@1:	call	NEXT_TOKEN
	jne	PROC_FRAME_CHECK
	cmp	ax, word ptr ds:[KW_USES]
	je	USES_LIST
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	USES_LIST_TO_ARG_LIST
	jmp	short PROC_ARG_AFTER_COMMA
; PROC_BODY_ERROR: "Directive not allowed inside structure definition" (PROC or ENDP inside a
; structure).
PROC_BODY_ERROR:	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT

; USES_LIST: the registers of a USES list (which need a language to take effect).
USES_LIST:	call	NOTE_FRAME_NEEDED
	add	si, 2
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_LANGUAGE_GIVEN
	jne	@@1
	mov	cx, E_USES_WITHOUT_LANGUAGE+ERRF_WARNING
	call	ERROR_REPORT
@@1:	call	USES_REGISTER
	je	@@1
	call	NEXT_TOKEN
	jne	USES_LIST_DONE
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	USES_LIST_DONE
; PROC_ARG_AFTER_COMMA: step past the comma, then PROC's arguments through ARG_LIST (after PROC's
; attributes or its USES list).
PROC_ARG_AFTER_COMMA:	add	si, 2
; USES_LIST_TO_ARG_LIST: PROC's arguments through ARG_LIST (no comma to step past).
USES_LIST_TO_ARG_LIST:	jmp	ARG_LIST

; PROC_FRAME_CHECK: the end of PROC's line: the frame noted as needed (NOTE_FRAME_NEEDED) when the
; prolog type ([PROC_LANGUAGE_FLAGS] low 3 bits) is not NORMAL (WINDOWS, ODDNEAR, ODDFAR), then
; END_OF_STATEMENT.
PROC_FRAME_CHECK:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_PROLOG_TYPE
	je	USES_LIST_DONE
	call	NOTE_FRAME_NEEDED
; USES_LIST_DONE: PROC's line done: on to END_OF_STATEMENT.
USES_LIST_DONE:	jmp	END_OF_STATEMENT

; DIR_ENDP: the ENDP directive.
DIR_ENDP:	call	DIRECTIVE_START
	jne	CHECK_ENDP_MATCH_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	PROC_BODY_ERROR
	call	NEXT_TOKEN
	jne	ENDP_CLOSE
	add	si, 2
	jmp	short CHECK_ENDP_MATCH

; NAMED_ENDP, NAMED_GROUP, NAMED_LABEL, NAMED_SEGMENT: name ENDP, name GROUP, name LABEL and name
; SEGMENT (MASM's order): the name resolved, then the statement.
NAMED_ENDP:	call	DIRECTIVE_START
	jne	CHECK_ENDP_MATCH_SKIP
	call	NAME_SYMBOL
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	CHECK_ENDP_MATCH_ERROR

; CHECK_ENDP_MATCH: ENDP's name must be the open procedure's: else "Unmatched ENDP".
CHECK_ENDP_MATCH:	cmp	dx, word ptr ds:[CURRENT_PROC]
	je	ENDP_CLOSE
	mov	cx, E_UNMATCHED_ENDP+ERRF_SYMBOL
	mov	di, dx
	call	ERROR_REPORT
; ENDP_CLOSE: close the open procedure (CLOSE_PROCEDURE) and end the statement.
ENDP_CLOSE:	call	CLOSE_PROCEDURE
	jmp	END_OF_STATEMENT
; CHECK_ENDP_MATCH_ERROR: "Directive not allowed inside structure definition" for name ENDP.
CHECK_ENDP_MATCH_ERROR:	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT
; CHECK_ENDP_MATCH_SKIP: ENDP's exit when DIRECTIVE_START declines the line: on to
; SKIP_REST_OF_LINE.
CHECK_ENDP_MATCH_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_GROUP: the GROUP directive.
DIR_GROUP:	call	DIRECTIVE_START
	jne	GROUP_STATEMENT_SKIP
	call	NEXT_TOKEN
	jne	@@1
	call	NOT_A_NAME
	je	@@1
	add	si, 2
	jmp	short GROUP_STATEMENT
@@1:	mov	cx, E_DECLARATION_NEEDS_NAME
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
NAMED_GROUP	label	near
	call	DIRECTIVE_START
	jne	GROUP_STATEMENT_SKIP
	call	NAME_SYMBOL
; GROUP_STATEMENT, GROUP_MEMBER: name GROUP seg, ...: the group, and each segment added to it.
GROUP_STATEMENT	label	near
@@2:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	@@4
@@3:	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	CHECK_GROUP_NAME
	jne	GROUP_STATEMENT_SKIP
	call	XREF_DEF_IF_LISTING
	call	DEFINE_GROUP_SYMBOL
	mov	bx, offset GROUP_MEMBER
	call	PARSE_LIST
	jmp	END_OF_STATEMENT
@@4:	test	word ptr ds:[WARNING_FLAGS], WARNF_TPI
	je	@@3
	mov	cx, E_IGNORED_IN_TPASCAL+ERRF_WARNING
	push	dx
	call	ERROR_REPORT
	pop	dx
	jmp	@@3
; GROUP_STATEMENT_SKIP: skip the rest of the line: a jump island placed after GROUP_STATEMENT.
GROUP_STATEMENT_SKIP	label	near
@@5:	jmp	SKIP_REST_OF_LINE
GROUP_MEMBER	label	near
	call	NEXT_TOKEN
	jne	@@6
	call	NOT_A_NAME
	je	RETURN_NOT_ZERO
	add	si, 2
	mov	bx, dx
	call	XREF_NOTE_USE
	push	es
	push	bp
	push	dx
	call	far ptr ADDRESS_HANDLE
	push	ax
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	ADD_TO_GROUP
	pop	dx
	pop	bp
	pop	es
	je	NOTE_UNDEFINED_NAME
	xor	al, al
@@6:	ret

; RETURN_NOT_ZERO: return with the zero flag clear.
RETURN_NOT_ZERO:	xor	al, al
	dec	al
	ret

; NOTE_UNDEFINED, NOTE_UNDEFINED_NAME: an undefined symbol: in the first pass a forward reference
; (marked, [LINE_STATUS_FLAGS] bit 0), in the last "Undefined symbol".
NOTE_UNDEFINED_NAME:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	@@1
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	xor	al, al
	ret
@@1:	mov	di, dx
	mov	cx, E_UNDEFINED_SYMBOL+ERRF_SYMBOL
	call	ERROR_REPORT
	xor	al, al
; NOTE_UNDEFINED_NAME_RET: a return; NAMED_COLON comes here when EMIT_PROLOG_IF_PENDING fails (zero
; flag clear).
NOTE_UNDEFINED_NAME_RET:	ret
; NOTE_UNDEFINED_NAME_ERROR: "Directive not allowed inside structure definition" for a "name:" label
; in a structure.
NOTE_UNDEFINED_NAME_ERROR:	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT

; NAMED_COLON_SKIP: NAMED_COLON inside a false conditional: no label defined; the second colon of
; a "name::" skipped (MASM51 and QUIRKS together, MODEF_NOQUIRKS+MODEF_NOMASM51 clear), then the
; rest of the line through the dispatcher ([STATEMENT_DISPATCHER]).
NAMED_COLON_SKIP:	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS+MODEF_NOMASM51
	jne	@@1
	call	NEXT_TOKEN_RAW
	jne	@@1
	cmp	ax, word ptr ds:[KW_COLON]
	jne	@@1
	add	si, 2
@@1:	jmp	word ptr ds:[STATEMENT_DISPATCHER]

; NAMED_COLON, NAMED_EQU: the "name:" and "name EQU ..." statements (NAMED_STATEMENT_TABLE).
NAMED_COLON:	call	DIRECTIVE_START
	jne	NAMED_COLON_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	NOTE_UNDEFINED_NAME_ERROR
	call	EMIT_PROLOG_IF_PENDING
	jne	NOTE_UNDEFINED_NAME_RET
	call	NAME_SYMBOL
	cmp	ax, word ptr ds:[SYM_AT_AT]
	je	@@5
@@2:	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS+MODEF_NOMASM51
	jne	@@7
	call	TOKEN_POSITION
	push	cx
	call	NEXT_TOKEN_RAW
	pop	cx
	jne	@@4
	cmp	ax, word ptr ds:[KW_COLON]
	jne	@@3
	add	si, 2
	jmp	short @@8
@@3:	mov	ax, cx
	call	RESTART_LINE
@@4:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_LANGUAGE_GIVEN
	je	@@7
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_IN_PROC
	je	@@7
	call	CHECK_PLACE_LABEL_NAME
	jne	@@9
	push	es
	push	bp
	call	DEFINE_PLACE_LABEL
	pop	bp
	pop	es
	xor	ax, ax
	mov	bl, KIND_LABEL+TC_NEAR
	call	DEBUG_TYPE
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	NOTE_MLABEL_DEFINED
	jmp	word ptr ds:[STATEMENT_DISPATCHER]
@@5:	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS+MODEF_NOMASM51
	jne	@@6
	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]
	push	si
	call	MAKE_NUMBERED_NAME
	pop	si
	inc	word ptr ds:[ANON_LABEL_COUNTER]
@@6:	jmp	@@2
@@7:	call	far ptr ADDRESS_HANDLE
	call	IS_SCOPED_SYMBOL
	jne	@@8
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_IN_PROC
	jne	@@8
	push	ax
	call	END_LOCAL_SCOPE
	pop	ax
	call	SET_LOCAL_SCOPE_PROC
@@8:	mov	bl, 28h
	xor	ax, ax
	call	CHECK_LABEL_NAME
	jne	@@9
	call	DEFINE_HERE
	mov	bl, KIND_LABEL+TC_NEAR
	xor	ax, ax
	call	DEBUG_TYPE
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	NOTE_LABEL_DEFINED
@@9:	jmp	word ptr ds:[STATEMENT_DISPATCHER]
NAMED_EQU:	call	DIRECTIVE_START
	jne	@@2
	push	dx
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@4
	call	TOKEN_POSITION
	mov	word ptr ds:[EQU_START_POS], cx
	call	NEXT_TOKEN
	jne	@@4
	call	NOT_A_NAME
	je	@@3
	cmp	ax, word ptr ds:[KW_DOLLAR]
	je	@@3
	push	si
	push	dx
	add	si, 2
	call	NEXT_TOKEN
	pop	ax
	pop	si
	je	@@3
	test	word ptr ds:[MODE_FLAGS], MODEF_NOMASM51
	jne	@@1
	call	IS_RESERVED_WORD
	jne	@@4
@@1:	add	si, 2
	pop	dx
	push	ax
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	CHECK_ALIAS_NAME
	jne	@@2
	call	XREF_DEF_IF_LISTING
	jmp	DEFINE_EQU
@@2:	ret
@@3:	call	TRY_EXPRESSION
	jne	@@4
	pop	cx
	jmp	NUMERIC_EQU_VALUE
@@4:	pop	dx
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	CHECK_TEXT_NAME
	jne	@@2
	call	XREF_DEF_IF_LISTING
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@5
	mov	ax, word ptr ds:[EQU_START_POS]
	call	RESTART_LINE
@@5:	call	TEXT_ARGUMENT
	jne	@@6
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@7
	push	bx
	push	cx
	call	NEXT_TOKEN_RAW
	pop	cx
	pop	bx
	jne	@@7
	mov	ax, word ptr ds:[EQU_START_POS]
	call	RESTART_LINE
@@6:	call	REST_OF_LINE
@@7:	call	LIST_EQUATE_TEXT
	jmp	STORE_TEXT_MACRO

; NAMED_EQUALS: see the comment at NAMED_SIZESTR, below.
NAMED_EQUALS:	call	DIRECTIVE_START
	jne	@@9
	push	dx
	call	PARSE_OPERAND_RAW
	pop	ax
	je	@@8
	mov	cx, E_NEED_EXPRESSION
	call	ERROR_REPORT
	push	ax
	call	NEW_OPERAND
	pop	ax
@@8:	mov	cx, ax
	call	EQUALS_VALUE
	jmp	END_OF_STATEMENT
@@9:	jmp	SKIP_REST_OF_LINE

; NAMED_SIZESTR, NAMED_CATSTR, NAMED_SUBSTR, NAMED_INSTR, NAMED_EQUALS: the statements whose
; name comes first (name SIZESTR ..., name = ...), picked from NAMED_STATEMENT_TABLE by the
; keyword's place in NAMED_SLOTS or KW_COLON.
NAMED_SIZESTR:	call	DIRECTIVE_START
	jne	SIZESTR_TEXT
	call	NAME_SYMBOL
	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx
	call	TEXT_ARGUMENT
	jne	ERROR_TEXT_MACRO
	mov	ax, cx
	xor	dx, dx
	mov	cx, word ptr ds:[STATEMENT_NAME_SYMBOL]
	call	NUMBER_EQUALS_VALUE
	jmp	END_OF_STATEMENT
; ERROR_TEXT_MACRO: "Missing text macro" for SIZESTR (and INSTR's text arguments).
ERROR_TEXT_MACRO:	mov	cx, E_MISSING_TEXT_MACRO
	jmp	ERROR_REPORT
; SIZESTR_TEXT: SIZESTR when DIRECTIVE_START declines the line: its text argument passed over
; (TEXT_ARGUMENT), then SKIP_REST_OF_LINE.
SIZESTR_TEXT:	call	TEXT_ARGUMENT
	jmp	SKIP_REST_OF_LINE
NAMED_CATSTR:	call	DIRECTIVE_START
	jne	NAMED_CATSTR_RET
	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	DEFINE_TEXT_MACRO
	mov	word ptr ds:[TEXT_STRING_LENGTH], 0
@@1:	call	TEXT_ARGUMENT
	jne	ERROR_NEED_TEXT_MACRO
	mov	di, bx
	push	ss
	pop	es
	mov	bx, word ptr ds:[TEXT_STRING_LENGTH]
	call	APPEND_STRING
	mov	word ptr ds:[TEXT_STRING_POS], bx
	mov	word ptr ds:[TEXT_STRING_LENGTH], cx
	call	NEXT_TOKEN
	jne	DEFINE_TEXT_MACRO
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	DEFINE_TEXT_MACRO
	add	si, 2
	jmp	@@1
; NAMED_CATSTR_RET: a return: CATSTR (or SUBSTR) not taken by DIRECTIVE_START, or its name not a
; text macro, or a pass that only checks the name.
NAMED_CATSTR_RET:	ret
; ERROR_NEED_TEXT_MACRO: "Missing text macro" for a CATSTR argument: the text emptied, then
; DEFINE_TEXT_MACRO.
ERROR_NEED_TEXT_MACRO:	mov	cx, E_MISSING_TEXT_MACRO
	call	ERROR_REPORT
	mov	word ptr ds:[TEXT_STRING_LENGTH], 0
; DEFINE_TEXT_MACRO: CATSTR's end: make the name ([STATEMENT_NAME_SYMBOL], CHECK_TEXT_NAME) a text
; macro of the text built (TEXT_STRING_POS, TEXT_STRING_LENGTH), cross-referenced
; (XREF_DEF_IF_LISTING), listed (LIST_EQUATE_TEXT) and stored (STORE_TEXT_MACRO); in the end-of-pass
; replay (PASSF_REPLAY) the name is only checked and cross-referenced. (SUBSTR and EQU store
; their text themselves.)
DEFINE_TEXT_MACRO:	mov	ax, word ptr ds:[STATEMENT_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	CHECK_TEXT_NAME
	jne	NAMED_CATSTR_RET
	call	XREF_DEF_IF_LISTING
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	NAMED_CATSTR_RET
	mov	bx, word ptr ds:[TEXT_STRING_POS]
	mov	cx, word ptr ds:[TEXT_STRING_LENGTH]
	call	LIST_EQUATE_TEXT
	jmp	STORE_TEXT_MACRO
NAMED_SUBSTR:	call	DIRECTIVE_START
	jne	NAMED_CATSTR_RET
	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@4
	call	TEXT_ARGUMENT
	jne	@@3
	mov	word ptr ds:[TEXT_STRING_BASE], bx
	mov	word ptr ds:[TEXT_STRING_POS], 0
	mov	word ptr ds:[TEXT_STRING_LENGTH], cx
	call	NEXT_TOKEN
	jne	@@4
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@4
	add	si, 2
	call	PARSE_COUNT
	and	cx, cx
	jne	@@1
	dec	ax
	cmp	ax, word ptr ds:[TEXT_STRING_LENGTH]
	jb	@@2
@@1:	mov	ax, word ptr ds:[TEXT_STRING_LENGTH]
@@2:	mov	word ptr ds:[TEXT_STRING_POS], ax
	sub	word ptr ds:[TEXT_STRING_LENGTH], ax
	call	NEXT_TOKEN
	jne	@@4
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@4
	add	si, 2
	call	PARSE_VALUE
	and	cx, cx
	jne	@@4
	cmp	ax, word ptr ds:[TEXT_STRING_LENGTH]
	jae	@@4
	mov	word ptr ds:[TEXT_STRING_LENGTH], ax
	jmp	short @@4
@@3:	mov	cx, E_MISSING_TEXT_MACRO
	call	ERROR_REPORT
	mov	word ptr ds:[TEXT_STRING_LENGTH], 0
@@4:	mov	ax, word ptr ds:[STATEMENT_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	CHECK_TEXT_NAME
	jne	NAMED_SUBSTR_RET
	call	XREF_DEF_IF_LISTING
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	NAMED_SUBSTR_RET
	mov	bx, word ptr ds:[TEXT_STRING_BASE]
	add	bx, word ptr ds:[TEXT_STRING_POS]
	mov	cx, word ptr ds:[TEXT_STRING_LENGTH]
	call	LIST_EQUATE_TEXT
	jmp	STORE_TEXT_MACRO
; NAMED_SUBSTR_RET: a return: SUBSTR (or INSTR) not taken by DIRECTIVE_START, or its name not a text
; macro, or a pass that only checks the name.
NAMED_SUBSTR_RET:	ret
NAMED_INSTR:	call	DIRECTIVE_START
	jne	NAMED_SUBSTR_RET
	call	NAME_SYMBOL
	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx
	mov	word ptr ds:[TEXT_STRING_POS], 0
	call	TEXT_ARGUMENT
	je	@@2
	call	PARSE_COUNT
	dec	ax
	mov	word ptr ds:[TEXT_STRING_POS], ax
	call	NEXT_TOKEN
	jne	@@1
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@1
	add	si, 2
	call	TEXT_ARGUMENT
	je	@@2
@@1:	jmp	ERROR_TEXT_MACRO
@@2:	mov	ax, ss
	mov	es, ax
	mov	di, bx
	xor	bx, bx
	call	APPEND_STRING
	mov	word ptr ds:[TEXT_STRING_BASE], bx
	cmp	word ptr ds:[TEXT_STRING_POS], cx
	jb	@@3
	mov	word ptr ds:[TEXT_STRING_POS], cx
@@3:	sub	cx, word ptr ds:[TEXT_STRING_POS]
	inc	cx
	mov	word ptr ds:[TEXT_STRING_LENGTH], cx
	add	word ptr ds:[TEXT_STRING_POS], bx
	call	NEXT_TOKEN
	jne	@@1
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@1
	add	si, 2
	call	TEXT_ARGUMENT
	jne	@@1
	push	si
	jcxz	@@5
	sub	word ptr ds:[TEXT_STRING_LENGTH], cx
	jb	@@5
@@4:	push	cx
	mov	si, bx
	mov	cx, word ptr ds:[TEXT_STRING_LENGTH]
	lodsb
	mov	di, word ptr ds:[TEXT_STRING_POS]
	repne scasb
	mov	word ptr ds:[TEXT_STRING_LENGTH], cx
	mov	word ptr ds:[TEXT_STRING_POS], di
	pop	cx
	jne	@@5
	push	cx
	dec	cx
	repe cmpsb
	pop	cx
	jne	@@4
	mov	ax, word ptr ds:[TEXT_STRING_POS]
	sub	ax, word ptr ds:[TEXT_STRING_BASE]
	jmp	short @@6
@@5:	xor	ax, ax
@@6:	pop	si
	xor	dx, dx
	mov	cx, word ptr ds:[STATEMENT_NAME_SYMBOL]
	call	NUMBER_EQUALS_VALUE
	jmp	END_OF_STATEMENT

; DIR_LABEL: the LABEL directive.
DIR_LABEL:	call	DIRECTIVE_START
	jne	DIR_LABEL_SKIP
	call	NEXT_TOKEN
	jne	@@1
	call	NOT_A_NAME
	je	@@1
	add	si, 2
	jmp	short LABEL_STATEMENT
@@1:	mov	cx, E_DECLARATION_NEEDS_NAME
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
; DIR_LABEL_SKIP: LABEL's exit when DIRECTIVE_START declines the line: on to SKIP_REST_OF_LINE.
DIR_LABEL_SKIP:	jmp	SKIP_REST_OF_LINE

; NAMED_LABEL: see the comment at NAMED_ENDP, above.
NAMED_LABEL:	call	DIRECTIVE_START
	jne	DIR_LABEL_SKIP
	call	NAME_SYMBOL

; LABEL_STATEMENT: name LABEL type: the name (DX) defined as a label of that type at the location
; counter (CHECK_LABEL_NAME, DEFINE_HERE, DEBUG_TYPE, NOTE_LABEL_DEFINED). "Missing or illegal
; type specifier" without a type, "Expecting pointer type" for a type that is not a distance or
; pointer (KIND_LABEL clear in TYPE_OPERAND's BL), error E_NOT_ALLOWED_IN_STRUCTURE inside a
; structure definition.
LABEL_STATEMENT:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	@@4
	push	dx
	call	TYPE_OR_NAME
	pop	ax
	je	@@1
	mov	cx, E_BAD_TYPE
	call	ERROR_REPORT
	push	ax
	call	NEW_MEMORY_OPERAND
	pop	ax
@@1:	push	ax
	call	TYPE_OPERAND
	pop	dx
	push	ax
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	and	ax, ax
	jne	@@2
	test	bl, 20h
	je	@@3
	mov	ax, di
	call	CHECK_LABEL_NAME
	jne	@@2
	push	ax
	push	bx
	call	DEFINE_HERE
	pop	bx
	pop	ax
	call	DEBUG_TYPE
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	NOTE_LABEL_DEFINED
@@2:	jmp	END_OF_STATEMENT
@@3:	mov	cx, E_NEED_POINTER_TYPE
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
@@4:	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT

; DIR_SEGMENT: the SEGMENT directive.
DIR_SEGMENT:	call	DIRECTIVE_START
	jne	DIR_SEGMENT_SKIP
	call	NEXT_TOKEN
	jne	@@1
	call	NOT_A_NAME
	je	@@1
	add	si, 2
	jmp	short SEGMENT_STATEMENT
@@1:	mov	cx, E_DECLARATION_NEEDS_NAME
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
; DIR_SEGMENT_SKIP: SEGMENT's exit when DIRECTIVE_START declines the line: on to SKIP_REST_OF_LINE.
DIR_SEGMENT_SKIP:	jmp	SKIP_REST_OF_LINE

; SEGMENT_IN_TPASCAL: SEGMENT under the TPASCAL model (RSF_TPASCAL): the warning
; "Directive ignored in Turbo Pascal model" (E_IGNORED_IN_TPASCAL, when WARNF_TPI enables it), then
; its attributes as usual (SEGMENT_ATTRIBUTES).
SEGMENT_IN_TPASCAL:	test	word ptr ds:[WARNING_FLAGS], WARNF_TPI
	je	SEGMENT_ATTRIBUTES
	mov	cx, E_IGNORED_IN_TPASCAL+ERRF_WARNING
	push	dx
	call	ERROR_REPORT
	pop	dx
	jmp	short SEGMENT_ATTRIBUTES

; NAMED_SEGMENT: see the comment at NAMED_ENDP, above.
NAMED_SEGMENT:	call	DIRECTIVE_START
	jne	DIR_SEGMENT_SKIP
	call	NAME_SYMBOL

; SEGMENT_STATEMENT, ENDS_STATEMENT: name SEGMENT attributes, and name ENDS.
SEGMENT_STATEMENT:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	SEGMENT_IN_TPASCAL
; SEGMENT_ATTRIBUTES: the segment's name DX: "Directive not allowed inside structure definition" in
; a structure; else the attributes start from the segment's own (an existing segment) or the
; defaults.
SEGMENT_ATTRIBUTES:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@1
	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT
@@1:	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx
	mov	ax, dx
	call	IS_SEGMENT
	jne	@@2
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_FIELDS
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0FFh
	mov	word ptr ds:[SEGMENT_CLASS_NAME], di
	mov	byte ptr ds:[SEGMENT_ATTR_FLAGS], cl
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], ax
	jmp	short @@3
@@2:	xor	ax, ax
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], al
	mov	word ptr ds:[SEGMENT_CLASS_NAME], ax
	mov	byte ptr ds:[SEGMENT_ATTR_FLAGS], 60h
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], 0
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@3
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@3
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 1
@@3:	call	NEXT_TOKEN_RAW
	jne	@@10
	call	LINE_END_OR_DIGIT_NAME
	jne	@@8
	add	si, 2
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	xor	ah, ah
	call	NUMBER_VALUE
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@6
	add	bx, cx
	jcxz	@@7
@@4:	cmp	byte ptr [bx-1], 20h
	ja	@@5
	dec	bx
	loop	@@4
@@5:	sub	bx, cx
@@6:	jcxz	@@7
	call	FIND_SYMBOL_OR_NUMBER
	call	NAME_SYMBOL
	mov	word ptr ds:[SEGMENT_CLASS_NAME], dx
	jmp	@@3
@@7:	mov	word ptr ds:[SEGMENT_CLASS_NAME], cx
	jmp	@@3
@@8:	push	ss
	pop	es
	mov	di, SEGMENT_ATTR_SLOTS
	mov	cx, 13h
	repne scasw
	jne	@@9
	inc	cx
	mov	bx, 13h
	sub	bx, cx
	add	si, 2
	shl	bx, 1
	call	word ptr [bx+SEGMENT_ATTR_HANDLERS]
	jmp	@@3
@@9:	mov	cx, E_BAD_SEGMENT_KEYWORD+ERRF_SYMBOL
	mov	di, ax
	call	ERROR_REPORT
	add	si, 2
	jmp	@@3
@@10:	call	DEFINE_AND_OPEN_SEGMENT
	jmp	UPDATE_SEGMENT_EQUATES

; SEGATTR_BYTE: the SEGMENT attribute BYTE.
SEGATTR_BYTE:	mov	al, SEGA_BYTE
	jmp	short SET_SEGMENT_ALIGN_BITS

; SEGATTR_WORD: the SEGMENT attribute WORD.
SEGATTR_WORD:	mov	al, SEGA_WORD
	jmp	short SET_SEGMENT_ALIGN_BITS

; SEGATTR_DWORD: the SEGMENT attribute DWORD.
SEGATTR_DWORD:	mov	al, SEGA_DWORD
	jmp	short SET_SEGMENT_ALIGN_BITS

; SEGATTR_PARA: the SEGMENT attribute PARA.
SEGATTR_PARA:	mov	al, SEGA_PARA
	jmp	short SET_SEGMENT_ALIGN_BITS

; SEGATTR_PAGE: the SEGMENT attribute PAGE.
SEGATTR_PAGE:	mov	al, SEGA_PAGE
	jmp	short SET_SEGMENT_ALIGN_BITS

; SEGATTR_MEMPAGE: the SEGMENT attribute MEMPAGE.
SEGATTR_MEMPAGE:	mov	al, 0C0h

; SET_SEGMENT_ALIGN_BITS: a segment attribute that sets the alignment, bits 5-7 of
; SEGMENT_ATTR_FLAGS (AL: BYTE 20h, WORD 40h, PARA 60h, PAGE 80h, DWORD 0A0h, MEMPAGE 0C0h),
; clearing SEGMENT_FRAME_ACCESS if no alignment was set yet.
SET_SEGMENT_ALIGN_BITS:	test	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E0h
	jne	@@1
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], 0
@@1:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 1Fh
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], al
	ret

; SEGATTR_PRIVATE: the SEGMENT attribute PRIVATE.
SEGATTR_PRIVATE:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h
	ret

; SEGATTR_MEMORY: the SEGMENT attribute MEMORY.
SEGATTR_MEMORY:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 4
	ret

; SEGATTR_PUBLIC: the SEGMENT attribute PUBLIC.
SEGATTR_PUBLIC:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 8
	ret

; SEGATTR_STACK: the SEGMENT attribute STACK.
SEGATTR_STACK:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 14h
	ret

; SEGATTR_COMMON: the SEGMENT attribute COMMON.
SEGATTR_COMMON:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 18h
	ret

; SEGATTR_AT: the SEGMENT attribute AT.
SEGATTR_AT:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 3
	call	PARSE_VALUE
	and	cx, cx
	jne	@@2
	test	byte ptr ds:[SEGMENT_ATTR_FLAGS], 2
	jne	@@1
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], ax
@@1:	xor	al, al
	ret
@@2:	mov	cx, E_ILLEGAL_SEGMENT_ADDRESS
	call	ERROR_REPORT
	jmp	@@1

; SEGATTR_USE16: the SEGMENT attribute USE16.
SEGATTR_USE16:	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0FFh
	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0FEh
	ret

; SEGATTR_USE32: the SEGMENT attribute USE32.
SEGATTR_USE32:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@2
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0FFh
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 1
	test	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E0h
	jne	@@1
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 60h
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], 0
@@1:	or	word ptr ds:[SEGMENT_FRAME_ACCESS], 4
	ret
@@2:	mov	cx, E_USE32_NEEDS_386
	jmp	ERROR_REPORT

; SEGATTR_VIRTUAL: the SEGMENT attribute VIRTUAL.
SEGATTR_VIRTUAL:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], ax
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 2
	ret

; SEGATTR_READONLY: the SEGMENT attribute READONLY.
SEGATTR_READONLY:	mov	al, 0
	jmp	short SET_SEGMENT_ACCESS_BITS

; SEGATTR_EXECONLY: the SEGMENT attribute EXECONLY.
SEGATTR_EXECONLY:	mov	al, 1
	jmp	short SET_SEGMENT_ACCESS_BITS

; SEGATTR_EXECREAD: the SEGMENT attribute EXECREAD.
SEGATTR_EXECREAD:	mov	al, 2
	jmp	short SET_SEGMENT_ACCESS_BITS

; SEGATTR_READWRITE: the SEGMENT attribute READWRITE.
SEGATTR_READWRITE:	mov	al, 3

; SET_SEGMENT_ACCESS_BITS: a segment attribute that sets the access type (AL: READONLY 0, EXECONLY
; 1, EXECREAD 2, READWRITE 3) in the low bits of SEGMENT_FRAME_ACCESS, with bit 2; PARA alignment
; first if none was given.
SET_SEGMENT_ACCESS_BITS:	test	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E0h
	jne	@@1
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 60h
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], 0
@@1:	xor	ah, ah
	and	word ptr ds:[SEGMENT_FRAME_ACCESS], -4
	or	ax, 4
	or	word ptr ds:[SEGMENT_FRAME_ACCESS], ax
	ret

; DEFINE_AND_OPEN_SEGMENT: the end of SEGMENT (and of the simplified segment directives):
; "Assuming segment is 32-bit" (E_SEGMENT_ASSUMED_32_BIT) for a new segment under .386 in MASM mode
; without USE16 or USE32 (SEGMENT_USE_GIVEN 0), when that warning is on (WARNF_ASS); then, if
; CHECK_SEGMENT_NAME accepts [STATEMENT_NAME_SYMBOL], the segment defined with the collected class
; (SEGMENT_CLASS_NAME), attributes (SEGMENT_ATTR_FLAGS, SEGMENT_USE_GIVEN) and frame/access
; (SEGMENT_FRAME_ACCESS) (DEFINE_SEGMENT) and made current (SWITCH_SEGMENT).
DEFINE_AND_OPEN_SEGMENT:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	cmp	byte ptr ds:[SEGMENT_USE_GIVEN], 0
	jne	@@1
	test	word ptr ds:[WARNING_FLAGS], WARNF_ASS
	je	@@1
	mov	cx, E_SEGMENT_ASSUMED_32_BIT+ERRF_WARNING
	call	ERROR_REPORT
@@1:	mov	ax, word ptr ds:[STATEMENT_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	CHECK_SEGMENT_NAME
	jne	@@2
	mov	ax, word ptr ds:[SEGMENT_CLASS_NAME]
	call	XREF_DEF_IF_LISTING
	mov	bl, byte ptr ds:[SEGMENT_ATTR_FLAGS]
	mov	bh, byte ptr ds:[SEGMENT_USE_GIVEN]
	mov	di, word ptr ds:[SEGMENT_FRAME_ACCESS]
	call	DEFINE_SEGMENT
	mov	ax, word ptr ds:[STATEMENT_NAME_SYMBOL]
	jmp	SWITCH_SEGMENT
@@2:	ret

; DIR_ENDS: the ENDS directive.
DIR_ENDS:	call	DIRECTIVE_START
	jne	CHECK_ENDS_STRUCTURE_SKIP
	call	NEXT_TOKEN
	jne	@@1
	add	si, 2
	jmp	short CHECK_ENDS_MATCH
@@1:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	ENDS_CLOSE_SEGMENT
	jmp	short ENDS_CLOSE_STRUCTURE

; ENDS_STATEMENT: see the comment at SEGMENT_STATEMENT, above.
ENDS_STATEMENT:	call	DIRECTIVE_START
	jne	CHECK_ENDS_STRUCTURE_SKIP
	call	NAME_SYMBOL

; CHECK_ENDS_MATCH, CHECK_ENDS_STRUCTURE: ENDS's name must be the open segment's (or
; structure's): else "Unmatched ENDS".
CHECK_ENDS_MATCH:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	CHECK_ENDS_STRUCTURE
	cmp	dx, word ptr ds:[CURRENT_SEGMENT]
	je	ENDS_CLOSE_SEGMENT
	mov	cx, E_UNMATCHED_ENDS+ERRF_WARNING+ERRF_SYMBOL
	mov	di, dx
	call	ERROR_REPORT

; ENDS_CLOSE_SEGMENT, ENDS_CLOSE_STRUCTURE: ENDS's end: the segment closed, or the structure's
; definition finished.
ENDS_CLOSE_SEGMENT:	call	CLOSE_SEGMENT
	call	UPDATE_SEGMENT_EQUATES
	jmp	END_OF_STATEMENT
CHECK_ENDS_STRUCTURE:	cmp	dx, word ptr ds:[CURRENT_STRUCTURE]
	je	ENDS_CLOSE_STRUCTURE
	mov	cx, E_UNMATCHED_ENDS+ERRF_WARNING+ERRF_SYMBOL
	mov	di, dx
	call	ERROR_REPORT
; ENDS_CLOSE_STRUCTURE: ENDS for the open structure: its definition finished (FINISH_STRUCTURE),
; then END_OF_STATEMENT.
ENDS_CLOSE_STRUCTURE:	call	FINISH_STRUCTURE
	jmp	END_OF_STATEMENT
; CHECK_ENDS_STRUCTURE_SKIP: name ENDS when DIRECTIVE_START declines the line: on to
; SKIP_REST_OF_LINE.
CHECK_ENDS_STRUCTURE_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_RECORD: the RECORD directive.
DIR_RECORD:	call	DIRECTIVE_START
	jne	@@1
	call	NEXT_TOKEN
	jne	@@4
	call	NOT_A_NAME
	je	@@4
	mov	dx, ax
	add	si, 2
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
	mov	cx, E_NAME_MUST_COME_FIRST
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
@@1:	jmp	SKIP_REST_OF_LINE
NAMED_RECORD	label	near
	call	DIRECTIVE_START
	jne	@@1
@@2:	call	NAME_SYMBOL
	push	dx
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	CHECK_RECORD_NAME
	jne	@@3
	call	XREF_DEF_IF_LISTING
	call	DEFINE_WHOLE_RECORD
	mov	word ptr ds:[MACRO_BLOCK], bp
	mov	word ptr ds:[MACRO_BLOCK+2], es
	mov	word ptr ds:[RECORD_WIDTH], 0
	push	es
	push	bp
	mov	bx, offset RECORD_FIELD
	call	PARSE_LIST
	pop	bp
	pop	es
	mov	ax, word ptr ds:[RECORD_WIDTH]
	pop	dx
	call	SET_RECORD_WIDTH
	jmp	END_OF_STATEMENT
@@3:	pop	dx
	ret
@@4:	mov	cx, E_DECLARATION_NEEDS_NAME
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT

; RECORD_FIELD: one field of a RECORD (PARSE_LIST's item routine, BX RECORD_FIELD):
; name:width[=value]; "Need colon" without the colon; "Record field too large" (width 0) when the
; fields' total passes 32 bits or the width's upper word (PARSE_VALUE's CX, nonzero only under .386
; or Ideal) is not zero; the field defined and added to the record ([MACRO_BLOCK]) at bit
; RECORD_WIDTH. Zero flag clear when there is no name.
RECORD_FIELD:	call	NEXT_TOKEN
	jne	@@2
	mov	ax, dx
	call	NOT_A_NAME
	je	@@1
	add	si, 2
	mov	word ptr ds:[RECORD_FIELD_NAME], ax
	mov	ax, word ptr ds:[RECORD_WIDTH]
	mov	word ptr ds:[RECORD_FIELD_BIT_POS], ax
	call	NEXT_TOKEN
	jne	@@3
	cmp	ax, word ptr ds:[KW_COLON]
	jne	@@3
	add	si, 2
	jmp	short @@4
@@1:	xor	al, al
	dec	al
@@2:	ret
@@3:	mov	cx, E_NEED_COLON
	call	ERROR_REPORT
@@4:	call	PARSE_VALUE
	and	cx, cx
	jne	@@5
	mov	cx, word ptr ds:[RECORD_WIDTH]
	add	cx, ax
	jb	@@5
	cmp	cx, 21h
	jae	@@5
	mov	word ptr ds:[RECORD_WIDTH], cx
	mov	word ptr ds:[RECORD_FIELD_WIDTH], ax
	jmp	short @@6
@@5:	mov	word ptr ds:[RECORD_FIELD_WIDTH], 0
	mov	di, word ptr ds:[RECORD_FIELD_NAME]
	mov	cx, E_RECORD_FIELD_TOO_LARGE+ERRF_SYMBOL
	call	ERROR_REPORT
@@6:	xor	ax, ax
	mov	word ptr ds:[RECORD_FIELD_VALUE], ax
	mov	word ptr ds:[RECORD_FIELD_VALUE+2], ax
	call	NEXT_TOKEN
	jne	@@7
	cmp	ax, word ptr ds:[KW_EQUALS]
	jne	@@7
	add	si, 2
	call	PARSE_VALUE
	mov	word ptr ds:[RECORD_FIELD_VALUE], ax
	mov	word ptr ds:[RECORD_FIELD_VALUE+2], cx
@@7:	mov	ax, word ptr ds:[RECORD_FIELD_NAME]
	call	far ptr HANDLE_ADDRESS
	call	CHECK_FIELD_NAME
	jne	@@8
	call	XREF_DEF_IF_LISTING
	mov	dl, byte ptr ds:[RECORD_FIELD_BIT_POS]
	mov	dh, byte ptr ds:[RECORD_FIELD_WIDTH]
	mov	di, word ptr ds:[MACRO_BLOCK]
	mov	ax, word ptr ds:[MACRO_BLOCK+2]
	push	es
	push	bp
	mov	bp, di
	mov	es, ax
	call	far ptr ADDRESS_HANDLE
	pop	bp
	pop	es
	call	DEFINE_FIELD_SYMBOL
	les	bp, dword ptr ds:[MACRO_BLOCK]
	mov	cx, word ptr ds:[RECORD_FIELD_VALUE]
	mov	di, word ptr ds:[RECORD_FIELD_VALUE+2]
	mov	ax, word ptr ds:[RECORD_FIELD_NAME]
	mov	bl, byte ptr ds:[RECORD_FIELD_WIDTH]
	call	ADD_RECORD_FIELD
@@8:	xor	al, al
	ret

; NAMED_STRUC, NAMED_UNION: name STRUC and name UNION (MASM's order; AL 1 for UNION), into
; OPEN_STRUCTURE.
NAMED_STRUC:	xor	al, al
	jmp	short @@9
NAMED_UNION	label	near
	mov	al, 1
@@9:	mov	byte ptr ds:[STRUC_KIND], al
	call	DIRECTIVE_START
	jne	DIR_STRUC_SKIP
	call	NAME_SYMBOL
	jmp	short OPEN_STRUCTURE

; DIR_STRUC, DIR_UNION: the STRUC and UNION directives (AL 1 for UNION).
DIR_STRUC:	xor	al, al
	jmp	short @@1
DIR_UNION	label	near
	mov	al, 1
@@1:	mov	byte ptr ds:[STRUC_KIND], al
	call	DIRECTIVE_START
	jne	DIR_STRUC_SKIP
	call	NEXT_TOKEN
	jne	ERROR_NEEDS_NAME
	call	NOT_A_NAME
	je	ERROR_NEEDS_NAME
	add	si, 2
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	OPEN_STRUCTURE
	mov	cx, E_NAME_MUST_COME_FIRST
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
; OPEN_STRUCTURE: the structure's name DX: "Directive not allowed inside structure definition" in a
; structure; else the name made the open structure ([CURRENT_STRUCTURE]) at offset 0.
OPEN_STRUCTURE:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@1
	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	call	ERROR_REPORT
	jmp	short STRUC_START_DATA
@@1:	push	dx
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	CHECK_STRUC_NAME
	pop	ax
	jne	DIR_STRUC_SKIP
	mov	word ptr ds:[CURRENT_STRUCTURE], ax
	call	XREF_DEF_IF_LISTING
	call	STRUC_TYPE_ITEM
	mov	bl, byte ptr ds:[STRUC_KIND]
	call	PUSH_STRUCTURE
	xor	ax, ax
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	word ptr ds:[LOCATION_COUNTER+2], ax
	mov	word ptr ds:[STRUC_START_LOCATION], ax
	mov	word ptr ds:[STRUC_START_LOCATION+2], ax
	jmp	END_OF_STATEMENT
; DIR_STRUC_SKIP: STRUC's exit when DIRECTIVE_START declines the line (or the name is no
; structure's): on to SKIP_REST_OF_LINE.
DIR_STRUC_SKIP:	jmp	SKIP_REST_OF_LINE

; ERROR_NEEDS_NAME: "Declaration needs name", outside a structure definition.
ERROR_NEEDS_NAME:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	STRUC_START_DATA
	mov	cx, E_DECLARATION_NEEDS_NAME
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT

; STRUC_START_DATA: STRUC or UNION met inside a structure's definition (unnamed, or named after
; error E_NOT_ALLOWED_IN_STRUCTURE): a data entry of its kind (BL = STRUC_KIND: 0 STRUC, 1 UNION) in
; the structure at the location counter (OPEN_NESTED_STRUCTURE), opening the nested block.
STRUC_START_DATA:	mov	bl, byte ptr ds:[STRUC_KIND]
	call	OPEN_NESTED_STRUCTURE
	jmp	END_OF_STATEMENT

; PARSE_VALUE, PARSE_COUNT: an operand that must be a number (or a positive count): "Need
; expression" when missing.
PARSE_VALUE:	call	PARSE_OPERAND
	je	@@1
	mov	cx, E_NEED_EXPRESSION
	call	ERROR_REPORT
	call	NEW_OPERAND
@@1:	jmp	OPERAND_VALUE
PARSE_COUNT:	call	PARSE_OPERAND
	je	@@1
	mov	cx, E_NEED_EXPRESSION
	call	ERROR_REPORT
	call	NEW_OPERAND
@@1:	jmp	OPERAND_COUNT

; WARNING_CLASS: the warning class name after WARN or NOWARN (BRK, PRO, ICG, ...): AX its bit
; (WARNING_CLASS_BITS); AX 0FFFFh (every class) when no name follows; "Illegal warning ID" and AX
; 0 for an unknown name.
WARNING_CLASS:	call	NEXT_TOKEN
	jne	@@1
	add	si, 2
	mov	cx, ss
	mov	es, cx
	mov	di, WARNING_SLOTS
	mov	cx, 10h
	repne scasw
	jne	@@2
	mov	bx, 0Fh
	sub	bx, cx
	shl	bx, 1
	mov	ax, word ptr [bx+WARNING_CLASS_BITS]
	ret
@@1:	mov	ax, 0FFFFh
	ret
@@2:	mov	cx, E_ILLEGAL_WARNING_ID
	call	ERROR_REPORT
	xor	ax, ax
	ret

; UPDATE_SEGMENT_EQUATES: after a segment change: @curseg, and @WordSize ("2", or "4" in a USE32
; segment).
UPDATE_SEGMENT_EQUATES:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@2
	mov	byte ptr ds:[WORDSIZE_TEXT], '2'
	call	SEGMENT_USE32_FLAG
	je	@@1
	mov	byte ptr ds:[WORDSIZE_TEXT], '4'
@@1:	push	ax
	mov	ax, word ptr ds:[SYM_CURSEG]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	SET_TEXT_EQUATE
	mov	bx, WORDSIZE_TEXT
	mov	cx, 1
	call	ADD_DIGIT_NAME
	push	ax
	mov	ax, word ptr ds:[SYM_WORDSIZE]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	jmp	SET_TEXT_EQUATE
@@2:	ret

; PARSE_LIST: call the routine BX for each item of a comma-separated list; a missing item is
; "Missing term in list" in Ideal mode.
PARSE_LIST:	mov	word ptr ds:[LIST_ITEM_ROUTINE], bx
@@1:	call	word ptr ds:[LIST_ITEM_ROUTINE]
	je	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@3
	mov	cx, E_MISSING_TERM_IN_LIST
	jmp	ERROR_REPORT
@@2:	call	NEXT_TOKEN
	jne	@@3
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@3
	add	si, 2
	jmp	@@1
@@3:	ret

; PARSE_PROLOG_TYPE_TOKEN, PARSE_LANGUAGE_TOKEN: PARSE_PROLOG_TYPE and PARSE_LANGUAGE on the next
; token.
PARSE_PROLOG_TYPE_TOKEN:	mov	di, offset NEXT_TOKEN

; PARSE_PROLOG_TYPE, PARSE_LANGUAGE, PARSE_LANG_MODIFIERS: an optional prolog type (NORMAL, WINDOWS,
; ODDNEAR, ODDFAR: PARSED_PROLOG_TYPE, default the model's) and an optional language (C,
; BASIC, FORTRAN, PASCAL, NOLANGUAGE, PROLOG: PARSED_LANGUAGE, default the model's),
; each token read by the routine DI (NEXT_TOKEN for the _TOKEN entries, NEXT_TOKEN_RAW's second
; half, NEXT_TOKEN_DOTTED, for PARSE_LANG_MODIFIERS); zero flag when the keyword was there.
; PARSE_LANG_MODIFIERS then takes the name that follows: ITEM_NAME_TOKEN and ITEM_NAME_SYMBOL set,
; the name decorated for the language (DECORATE_PUBLIC_NAME), zero flag; without a name it goes back
; to its first token, which is taken as the name if it can be one, else zero flag clear.
PARSE_PROLOG_TYPE:	mov	al, byte ptr ds:[MODEL_PROLOG_TYPE]
	mov	byte ptr ds:[PARSED_PROLOG_TYPE], al
	call	di
	jne	@@1
	push	ds
	pop	es
	mov	cx, 4
	mov	di, PROLOG_SLOTS
	repne scasw
	jne	@@1
	neg	cx
	db	81h, 0C1h, 4, 0	; add cx, 4 (the word-immediate form, which TASM would shorten)
	dec	cx
	mov	byte ptr ds:[PARSED_PROLOG_TYPE], cl
	add	si, 2
	xor	al, al
@@1:	ret
PARSE_LANGUAGE_TOKEN:	mov	di, offset NEXT_TOKEN
PARSE_LANGUAGE:	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]
	and	al, MODELF_LANGUAGE
	mov	byte ptr ds:[PARSED_LANGUAGE], al
	call	di
	jne	@@1
	push	ds
	pop	es
	mov	cx, 6
	mov	di, LANGUAGE_SLOTS
	repne scasw
	jne	@@1
	neg	cx
	db	81h, 0C1h, 6, 0	; add cx, 6 (the word-immediate form, which TASM would shorten)
	dec	cx
	mov	bx, cx
	mov	al, byte ptr [bx+LANGUAGE_CODES]
	and	byte ptr ds:[PARSED_LANGUAGE], not MODELF_LANGUAGE
	or	byte ptr ds:[PARSED_LANGUAGE], al
	add	si, 2
	xor	al, al
@@1:	ret
PARSE_LANG_MODIFIERS:	push	si
	mov	di, offset NEXT_TOKEN_DOTTED
	call	TOKEN_POSITION
	push	cx
	push	di
	call	PARSE_PROLOG_TYPE
	pop	di
	pop	cx
	jne	@@1
	call	TOKEN_POSITION
@@1:	push	cx
	push	di
	call	PARSE_LANGUAGE
	pop	di
	pop	cx
	jne	@@2
	call	TOKEN_POSITION
@@2:	push	cx
	call	di
	pop	cx
	pop	di
	jne	@@4
	call	NOT_A_NAME
	je	@@4
	mov	bl, byte ptr ds:[MODEL_AND_LANGUAGE]
	push	bx
	mov	bl, byte ptr ds:[PARSED_LANGUAGE]
	and	byte ptr ds:[MODEL_AND_LANGUAGE], not MODELF_LANGUAGE
	or	byte ptr ds:[MODEL_AND_LANGUAGE], bl
	call	DECORATE_PUBLIC_NAME
	pop	bx
	mov	byte ptr ds:[MODEL_AND_LANGUAGE], bl
@@3:	add	si, 2
	mov	word ptr ds:[ITEM_NAME_TOKEN], ax
	mov	word ptr ds:[ITEM_NAME_SYMBOL], dx
	xor	al, al
	ret
@@4:	mov	si, di
	call	NEXT_TOKEN_RAW
	call	NOT_A_NAME
	jne	@@3
	xor	al, al
	dec	al
	ret

; ERROR_ITEM_FORWARD_REF: "Illegal forward reference" (the symbol at [ITEM_TYPE_SYMBOL]).
ERROR_ITEM_FORWARD_REF:	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0
	mov	di, word ptr ds:[ITEM_TYPE_SYMBOL]
	mov	cx, E_ILLEGAL_FORWARD_REFERENCE+ERRF_SYMBOL
	call	ERROR_REPORT
	xor	al, al
	ret

; ITEM_SIZE: an ARG or LOCAL item's size: its count times its type's size (a byte argument takes a
; word).
ITEM_SIZE:	call	PARSE_NAME_TYPE
	jne	@@2
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]
	mov	cx, word ptr ds:[ITEM_TYPE_STRUC]
	and	bl, TC_MASK
	cmp	byte ptr ds:[ITEM_COUNT_GIVEN], 0
	jne	@@1
	cmp	bl, TC_BYTE
	jne	@@1
	inc	byte ptr ds:[ITEM_COUNT]
@@1:	call	TYPE_SIZE
	mov	cx, dx
	mov	bx, ax
	mov	ax, word ptr ds:[ITEM_COUNT]
	mov	di, word ptr ds:[ITEM_COUNT+2]
	push	si
	mov	si, ax
	call	MUL_32_RESULT
	pop	si
	xor	al, al
@@2:	ret

; DEFINE_FRAME_ITEM: define an ARG or LOCAL name at its frame offset ([FRAME_OFFSET]) from BP.
DEFINE_FRAME_ITEM:	call	@@1
	mov	cx, word ptr ds:[FRAME_OFFSET]
	mov	dx, word ptr ds:[FRAME_OFFSET+2]
	push	cx
	push	dx
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]
	push	ax
	call	far ptr HANDLE_ADDRESS
	mov	ax, cx
	call	NOTE_FRAME_ITEM_DEFINED
	pop	cx
	pop	dx
	pop	ax
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]
	mov	di, word ptr ds:[ITEM_TYPE_STRUC]
	jmp	FRAME_ITEM_OPERAND
@@1:	mov	bl, byte ptr ds:[ITEM_PTR_KIND]
	xor	bh, bh
	shl	bx, 1
	call	word ptr [bx+FRAME_ITEM_HANDLERS]
	mov	ax, word ptr ds:[ITEM_COUNT]
	mov	dx, word ptr ds:[ITEM_COUNT+2]
	cmp	ax, 1
	jne	@@2
	and	dx, dx
	jne	@@2
	ret
@@2:	push	ax
	push	bx
	push	dx
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]
	mov	cx, word ptr ds:[ITEM_TYPE_STRUC]
	and	bl, TC_MASK
	call	TYPE_SIZE
	pop	cx
	pop	bx
	pop	bp
	jmp	NOTE_ARRAY_TYPE

; NAMED_DEBUG_TYPE, NAMED_DEBUG_NEAR_PTR, NAMED_DEBUG_FAR_PTR, NAMED_DEBUG_NEAR32_PTR,
; NAMED_DEBUG_FAR32_PTR: the debug type index (BX) of an ARG or LOCAL item's type, picked by
; ITEM_PTR_KIND from FRAME_ITEM_HANDLERS by DEFINE_FRAME_ITEM: the type itself
; (DEBUG_TYPE: ITEM_TYPE_CODE, ITEM_TYPE_STRUC), or a near, far, near 32-bit or far 48-bit pointer
; to ITEM_PTR_TARGET_TYPE (ITEM_PTR_TARGET_STRUC).
NAMED_DEBUG_TYPE:	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]
	mov	ax, word ptr ds:[ITEM_TYPE_STRUC]
	jmp	DEBUG_TYPE
NAMED_DEBUG_NEAR_PTR:	mov	bl, byte ptr ds:[ITEM_PTR_TARGET_TYPE]
	mov	ax, word ptr ds:[ITEM_PTR_TARGET_STRUC]
	jmp	DEBUG_NEAR_PTR_TYPE
NAMED_DEBUG_FAR_PTR:	mov	bl, byte ptr ds:[ITEM_PTR_TARGET_TYPE]
	mov	ax, word ptr ds:[ITEM_PTR_TARGET_STRUC]
	jmp	DEBUG_FAR_PTR_TYPE
NAMED_DEBUG_NEAR32_PTR:	mov	bl, byte ptr ds:[ITEM_PTR_TARGET_TYPE]
	mov	ax, word ptr ds:[ITEM_PTR_TARGET_STRUC]
	jmp	DEBUG_NEAR32_PTR_TYPE
NAMED_DEBUG_FAR32_PTR:	mov	bl, byte ptr ds:[ITEM_PTR_TARGET_TYPE]
	mov	ax, word ptr ds:[ITEM_PTR_TARGET_STRUC]
	jmp	DEBUG_FAR32_PTR_TYPE

; PARSE_NAME_TYPE, PARSE_COUNT_TYPE: an ARG, LOCAL, EXTRN or COMM item: its name, then [count]
; and :type (count 1 by default; the counts multiplied). bug (seen by running): a missing "]" ("ARG
; b[2") is reported as "Need right angle bracket".
PARSE_NAME_TYPE:	call	NEXT_TOKEN_RAW
	jne	NAME_TYPE_DONE
	call	NOT_A_NAME
	je	@@1
	add	si, 2
	mov	word ptr ds:[ITEM_NAME_TOKEN], ax
	mov	word ptr ds:[ITEM_NAME_SYMBOL], dx
	jmp	short NAME_TYPE_COUNT
@@1:	xor	al, al
	dec	al
	ret

; NAME_TYPE_LANG, NAME_TYPE_COUNT, NAME_TYPE_DONE: PARSE_NAME_TYPE's parts: the language, the
; count and type, the end.
NAME_TYPE_LANG:	call	PARSE_LANG_MODIFIERS
	jne	NAME_TYPE_DONE
NAME_TYPE_COUNT:	call	PARSE_COUNT_TYPE
	jne	NAME_TYPE_DONE
	mov	cx, word ptr ds:[ITEM_BRACKET_COUNT]
	mov	di, word ptr ds:[ITEM_BRACKET_COUNT+2]
	mov	ax, word ptr ds:[ITEM_COUNT]
	mov	dx, word ptr ds:[ITEM_COUNT+2]
	call	MUL_CHECKED
	mov	ax, word ptr [bx]
	mov	word ptr ds:[ITEM_COUNT], ax
	mov	ax, word ptr [bx+2]
	mov	word ptr ds:[ITEM_COUNT+2], ax
	xor	al, al
NAME_TYPE_DONE:	ret

; COMM_ITEM_TYPE: a COMM item's language, NEAR or FAR, size and count.
COMM_ITEM_TYPE:	xor	al, al
	mov	byte ptr ds:[COMM_DISTANCE], al
	call	PARSE_LANG_MODIFIERS
	jne	NAME_TYPE_DONE
	mov	ax, word ptr ds:[ITEM_NAME_TOKEN]
	cmp	ax, word ptr ds:[KW_NEAR]
	je	@@1
	mov	byte ptr ds:[COMM_DISTANCE], 8
	cmp	ax, word ptr ds:[KW_FAR]
	je	@@1
	mov	bl, byte ptr ds:[MODEL_AND_LANGUAGE]
	and	bl, MODELF_FAR_DATA
	mov	byte ptr ds:[COMM_DISTANCE], bl
	jmp	short PARSE_COUNT_TYPE
@@1:	call	PARSE_LANG_MODIFIERS
	je	PARSE_COUNT_TYPE
	mov	cx, E_MISSING_COMM_ID
	call	ERROR_REPORT
	mov	word ptr ds:[ITEM_NAME_SYMBOL], 0
PARSE_COUNT_TYPE:	mov	ax, 1
	mov	word ptr ds:[ITEM_COUNT], ax
	mov	word ptr ds:[ITEM_BRACKET_COUNT], ax
	xor	ax, ax
	mov	word ptr ds:[ITEM_COUNT+2], ax
	mov	word ptr ds:[ITEM_BRACKET_COUNT+2], ax
	mov	byte ptr ds:[ITEM_PTR_KIND], al
	mov	byte ptr ds:[ITEM_COUNT_GIVEN], al
	call	NEXT_TOKEN
	jne	@@5
	cmp	ax, word ptr ds:[KW_LBRACKET]
	jne	@@4
	add	si, 2
	call	PARSE_OPERAND
	je	@@1
	mov	cx, E_NEED_EXPRESSION
	call	ERROR_REPORT
	call	NEW_OPERAND
@@1:	call	OPERAND_VALUE
	mov	byte ptr ds:[ITEM_COUNT_GIVEN], 0FFh
	mov	word ptr ds:[ITEM_BRACKET_COUNT], ax
	mov	word ptr ds:[ITEM_BRACKET_COUNT+2], cx
	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_RBRACKET]
	je	@@3
@@2:	mov	cx, E_NEED_RIGHT_ANGLE_BRACKET
	call	ERROR_REPORT
	jmp	short @@4
@@3:	add	si, 2
	call	NEXT_TOKEN
	jne	@@5
@@4:	cmp	ax, word ptr ds:[KW_COLON]
	jne	@@5
	add	si, 2
	jmp	short @@7
@@5:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@6
	call	@@23
	xor	ax, ax
	jmp	short @@9
@@6:	mov	cx, E_NEED_COLON
	call	ERROR_REPORT
@@7:	call	@@10
	call	NEXT_TOKEN
	jne	@@9
	cmp	ax, word ptr ds:[KW_COLON]
	jne	@@9
	add	si, 2
	call	PARSE_OPERAND
	je	@@8
	mov	cx, E_NEED_EXPRESSION
	call	ERROR_REPORT
	call	NEW_OPERAND
@@8:	call	OPERAND_VALUE
	mov	word ptr ds:[ITEM_COUNT], ax
	mov	word ptr ds:[ITEM_COUNT+2], cx
	mov	byte ptr ds:[ITEM_COUNT_GIVEN], 0FFh
@@9:	xor	al, al
	ret
@@10:	call	NEXT_TOKEN
	jne	@@18
	cmp	ax, word ptr ds:[KW_NEAR]
	je	@@12
	cmp	ax, word ptr ds:[KW_FAR]
	je	@@13
	cmp	ax, word ptr ds:[KW_ABS]
	je	@@16
	cmp	ax, word ptr ds:[KW_PTR]
	je	@@19
@@11:	call	TYPE_OR_NAME
	jne	@@18
	call	TYPE_OPERAND
	mov	byte ptr ds:[ITEM_TYPE_CODE], bl
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax
	mov	word ptr ds:[ITEM_TYPE_STRUC], di
	ret
@@12:	xor	al, al
	jmp	short @@14
@@13:	mov	al, 8
@@14:	push	ax
	add	si, 2
	call	NEXT_TOKEN
	jne	@@15
	cmp	ax, word ptr ds:[KW_PTR]
	jne	@@15
	pop	ax
	jmp	short @@20
@@15:	pop	ax
	sub	si, 2
	jmp	@@11
@@16:	add	si, 2
	xor	ax, ax
	mov	byte ptr ds:[ITEM_TYPE_CODE], al
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax
	mov	word ptr ds:[ITEM_TYPE_STRUC], ax
@@17:	ret
@@18:	mov	cx, E_BAD_TYPE
	call	ERROR_REPORT
	jmp	short @@23
@@19:	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]
	and	al, MODELF_FAR_DATA
@@20:	add	si, 2
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@21
	mov	bx, 122h
	and	al, al
	je	@@22
	mov	bx, 223h
	jmp	short @@22
@@21:	mov	bx, 323h
	and	al, al
	je	@@22
	mov	bx, 429h
@@22:	mov	byte ptr ds:[ITEM_TYPE_CODE], bl
	mov	byte ptr ds:[ITEM_PTR_KIND], bh
	xor	ax, ax
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax
	mov	word ptr ds:[ITEM_TYPE_STRUC], ax
	call	TYPE_OR_NAME
	jne	@@17
	call	TYPE_OPERAND
	mov	byte ptr ds:[ITEM_PTR_TARGET_TYPE], bl
	mov	word ptr ds:[ITEM_PTR_TARGET_STRUC], di
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax
	ret
@@23:	mov	al, 22h
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@24
	mov	al, 23h
@@24:	mov	byte ptr ds:[ITEM_TYPE_CODE], al
	xor	ax, ax
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax
	mov	word ptr ds:[ITEM_TYPE_STRUC], ax
	ret

; NOTE_FRAME_NEEDED: inside a procedure (RSF_IN_PROC) with a language
; (PROCF_LANGUAGE_GIVEN), mark its entry code pending ([PROC_LANGUAGE_FLAGS] bit 7, emitted
; later by EMIT_PENDING_PROLOG) only while nothing is recorded yet: argument size, local size and
; USES count all zero, so on the first ARG, LOCAL or USES, or at the end of a PROC line with a
; non-NORMAL prolog.
NOTE_FRAME_NEEDED:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_LANGUAGE_GIVEN
	je	@@1
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_IN_PROC
	je	@@1
	mov	ax, word ptr ds:[PROC_ARG_SIZE]
	or	ax, word ptr ds:[PROC_ARG_SIZE+2]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	jne	@@1
	cmp	byte ptr ds:[USES_COUNT], 0
	jne	@@1
	or	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_PROLOG_PENDING
@@1:	ret
SEG1	ends

	end
