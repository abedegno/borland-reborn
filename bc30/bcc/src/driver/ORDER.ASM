; opts: /ml
; ORDER.ASM: linked first; it fixes the order of the program's segments. The linker puts the classes in the order in which it
; meets them: what always stays in memory, DGROUP, the far data, and the code of class LATE_CODE, most of which can move.
; Segments that follow each other become one segment of the program, as long as it has no more than 8 KB or so.
; segment 1
CODE0		segment	byte public 'CODE'
CODE0		ends
; segment 2
CPPMAIN_TEXT	segment	byte public 'CODE'
CPPMAIN_TEXT	ends
FILETIME_TEXT	segment	byte public 'CODE'
FILETIME_TEXT	ends
LOCK_TEXT	segment	word public 'CODE'
LOCK_TEXT	ends
MEMORY_TEXT	segment	byte public 'CODE'
MEMORY_TEXT	ends
CGOPER_TEXT	segment	byte public 'CODE'
CGOPER_TEXT	ends
CODE9		segment	byte public 'CODE'
CODE9		ends
CODE10		segment	byte public 'CODE'
CODE10		ends
CODE11		segment	byte public 'CODE'
CODE11		ends
CODE12		segment	byte public 'CODE'
CODE12		ends
RPOW10_TEXT	segment	byte public 'CODE'
RPOW10_TEXT	ends
RSTRTOD_TEXT	segment	byte public 'CODE'
RSTRTOD_TEXT	ends
RATOL_TEXT	segment	byte public 'CODE'
RATOL_TEXT	ends
RADDSL_TEXT	segment	byte public 'CODE'
RADDSL_TEXT	ends
RDOSAH_TEXT	segment	byte public 'CODE'
RDOSAH_TEXT	ends
RDOSPTR_TEXT	segment	byte public 'CODE'
RDOSPTR_TEXT	ends
RFNSPLIT_TEXT	segment	byte public 'CODE'
RFNSPLIT_TEXT	ends
RBSRCH_TEXT	segment	byte public 'CODE'
RBSRCH_TEXT	ends
RCHMOD_TEXT	segment	byte public 'CODE'
RCHMOD_TEXT	ends
RCLOSE_TEXT	segment	byte public 'CODE'
RCLOSE_TEXT	ends
RCREAT_TEXT	segment	byte public 'CODE'
RCREAT_TEXT	ends
REXEC_TEXT	segment	byte public 'CODE'
REXEC_TEXT	ends
RFFIND_TEXT	segment	byte public 'CODE'
RFFIND_TEXT	ends
RDATE_TEXT	segment	byte public 'CODE'
RDATE_TEXT	ends
RGETENV_TEXT	segment	byte public 'CODE'
RGETENV_TEXT	ends
RVECT_TEXT	segment	byte public 'CODE'
RVECT_TEXT	ends
RLSEEK_TEXT	segment	byte public 'CODE'
RLSEEK_TEXT	ends
ROPEN_TEXT	segment	byte public 'CODE'
ROPEN_TEXT	ends
RREAD_TEXT	segment	byte public 'CODE'
RREAD_TEXT	ends
RSTRCHR_TEXT	segment	byte public 'CODE'
RSTRCHR_TEXT	ends
RSCMP_TEXT	segment	byte public 'CODE'
RSCMP_TEXT	ends
RSTRICMP_TEXT	segment	byte public 'CODE'
RSTRICMP_TEXT	ends
TEXTS_TEXT	segment	byte public 'CODE'
TEXTS_TEXT	ends
RSLEN_TEXT	segment	byte public 'CODE'
RSLEN_TEXT	ends
CODE36		segment	byte public 'CODE'
CODE36		ends
RUNLINK_TEXT	segment	byte public 'CODE'
RUNLINK_TEXT	ends
RWRITE_TEXT	segment	byte public 'CODE'
RWRITE_TEXT	ends
DVPRINTF_TEXT	segment	byte public 'CODE'
DVPRINTF_TEXT	ends
CODE_40		segment	byte public 'CODE'
CODE_40		ends
RMSET_TEXT	segment	byte public 'CODE'
RMSET_TEXT	ends
SEARCHP_TEXT	segment	byte public 'CODE'
SEARCHP_TEXT	ends
RSCPY_TEXT	segment	byte public 'CODE'
RSCPY_TEXT	ends
RMMOVE_TEXT	segment	byte public 'CODE'
RMMOVE_TEXT	ends
RSCAT_TEXT	segment	byte public 'CODE'
RSCAT_TEXT	ends
FLTTOLD_TEXT	segment	byte public 'CODE'
FLTTOLD_TEXT	ends
C45JUMP_TEXT	segment	byte public 'CODE'
C45JUMP_TEXT	ends
FAULT_CODE	segment	word public 'CODE'
FAULT_CODE	ends
; segment 3
MEMBPTR_TEXT	segment	byte public 'CODE'
MEMBPTR_TEXT	ends
TEMPLATE_TEXT	segment	byte public 'CODE'
TEMPLATE_TEXT	ends
; segment 4
CTRLC_CODE	segment	word public 'CODE'
CTRLC_CODE	ends
; segment 5
YOM_CODE	segment	byte public 'CODE'
YOM_CODE	ends
YOM_ERROR_CODE	segment	word public 'CODE'
YOM_ERROR_CODE	ends
; segment 6
MESSAGES_TEXT	segment	para public 'CODE'
MESSAGES_TEXT	ends
; segment 7
CRITERR_CODE	segment	word public 'CODE'
CRITERR_CODE	ends
DGROUP		group	_DATA, _BSS, _BSSEND, _STACK
_DATA		segment	word public 'DATA'
_DATA		ends
_BSS		segment	word public 'BSS'
_BSS		ends
_BSSEND		segment	byte public 'BSSEND'
_BSSEND		ends
_STACK		segment	para stack 'STACK'
		db	4500 dup (0)
_STACK		ends
YOM_DATA	segment	para public 'FAR_DATA'
YOM_DATA	ends
YOM_TEXT	segment	para public 'FAR_DATA'
YOM_TEXT	ends
OPTIONS5_FAR	segment	para public 'FAR_DATA'
OPTIONS5_FAR	ends
CTRLC_DATA	segment	word public 'FAR_DATA'
CTRLC_DATA	ends
CRITERR_DATA	segment	word public 'FAR_DATA'
CRITERR_DATA	ends
; segment 14
ASMSTMT_TEXT	segment	byte public 'LATE_CODE'
ASMSTMT_TEXT	ends
; segment 15
PCH_TEXT	segment	byte public 'LATE_CODE'
PCH_TEXT	ends
; segment 16
STRMFILE_TEXT	segment	byte public 'LATE_CODE'
STRMFILE_TEXT	ends
TOKCONV_TEXT	segment	byte public 'LATE_CODE'
TOKCONV_TEXT	ends
COMPEND_TEXT	segment	byte public 'LATE_CODE'
COMPEND_TEXT	ends
; segment 17
CPPFINAL_TEXT	segment	byte public 'LATE_CODE'
CPPFINAL_TEXT	ends
; segment 18
OUTPUT_TEXT	segment	byte public 'LATE_CODE'
OUTPUT_TEXT	ends
; segment 19
CODE8		segment	word public 'LATE_CODE'
CODE8		ends
; segment 20
LEXER_TEXT	segment	byte public 'LATE_CODE'
LEXER_TEXT	ends
; segment 21
DECLSPEC_TEXT	segment	byte public 'LATE_CODE'
DECLSPEC_TEXT	ends
; segment 22
CTORBODY_TEXT	segment	byte public 'LATE_CODE'
CTORBODY_TEXT	ends
; segment 23
INITLIST_TEXT	segment	byte public 'LATE_CODE'
INITLIST_TEXT	ends
; segment 24
CPPINIT_TEXT	segment	byte public 'LATE_CODE'
CPPINIT_TEXT	ends
LMULCHK_TEXT	segment	byte public 'LATE_CODE'
LMULCHK_TEXT	ends
; segment 25
STMT_TEXT	segment	byte public 'LATE_CODE'
STMT_TEXT	ends
; segment 26
GOTOS_TEXT	segment	byte public 'LATE_CODE'
GOTOS_TEXT	ends
; segment 27
EXPRPARS_TEXT	segment	byte public 'LATE_CODE'
EXPRPARS_TEXT	ends
; segment 28
ASSIGN_TEXT	segment	byte public 'LATE_CODE'
ASSIGN_TEXT	ends
; segment 29
CPPCALL_TEXT	segment	byte public 'LATE_CODE'
CPPCALL_TEXT	ends
; segment 30
TYPES_TEXT	segment	byte public 'LATE_CODE'
TYPES_TEXT	ends
BASES_TEXT	segment	byte public 'LATE_CODE'
BASES_TEXT	ends
FINDTYPE_TEXT	segment	byte public 'LATE_CODE'
FINDTYPE_TEXT	ends
; segment 31
EXPRPOOL_TEXT	segment	byte public 'LATE_CODE'
EXPRPOOL_TEXT	ends
; segment 32
EXPRNOD2_TEXT	segment	byte public 'LATE_CODE'
EXPRNOD2_TEXT	ends
DIAG_TEXT	segment	byte public 'LATE_CODE'
DIAG_TEXT	ends
PREPFILE_TEXT	segment	byte public 'LATE_CODE'
PREPFILE_TEXT	ends
BUILTINS_TEXT	segment	byte public 'LATE_CODE'
BUILTINS_TEXT	ends
; segment 33
SIMPLIFY_TEXT	segment	byte public 'LATE_CODE'
SIMPLIFY_TEXT	ends
; segment 34
CONFIG_TEXT	segment	byte public 'LATE_CODE'
CONFIG_TEXT	ends
SRCNAMES_TEXT	segment	byte public 'LATE_CODE'
SRCNAMES_TEXT	ends
SYMBOLS_TEXT	segment	byte public 'LATE_CODE'
SYMBOLS_TEXT	ends
; segment 35
NEWSYM_TEXT	segment	byte public 'LATE_CODE'
NEWSYM_TEXT	ends
PEEK_TEXT	segment	byte public 'LATE_CODE'
PEEK_TEXT	ends
TOKSTRM_TEXT	segment	byte public 'LATE_CODE'
TOKSTRM_TEXT	ends
; segment 36
OPTIONS_TEXT	segment	byte public 'LATE_CODE'
OPTIONS_TEXT	ends
; segment 37
KEEPCONV_TEXT	segment	byte public 'LATE_CODE'
KEEPCONV_TEXT	ends
; segment 38
CDECLR_TEXT	segment	byte public 'LATE_CODE'
CDECLR_TEXT	ends
; segment 39
CLASSDEF_TEXT	segment	byte public 'LATE_CODE'
CLASSDEF_TEXT	ends
; segment 40
SYMINFO_TEXT	segment	byte public 'LATE_CODE'
SYMINFO_TEXT	ends
ASMSYMS_TEXT	segment	byte public 'LATE_CODE'
ASMSYMS_TEXT	ends
OBJPUBS_TEXT	segment	byte public 'LATE_CODE'
OBJPUBS_TEXT	ends
; segment 41
DEBUGREC_TEXT	segment	byte public 'LATE_CODE'
DEBUGREC_TEXT	ends
; segment 42
INLINEBD_TEXT	segment	byte public 'LATE_CODE'
INLINEBD_TEXT	ends
; segment 43
ACCESS_TEXT	segment	byte public 'LATE_CODE'
ACCESS_TEXT	ends
FUNCDEF_TEXT	segment	byte public 'LATE_CODE'
FUNCDEF_TEXT	ends
; segment 44
SPECMEMB_TEXT	segment	byte public 'LATE_CODE'
SPECMEMB_TEXT	ends
; segment 45
LOOKAHD_TEXT	segment	byte public 'LATE_CODE'
LOOKAHD_TEXT	ends
OVERLOAD_TEXT	segment	byte public 'LATE_CODE'
OVERLOAD_TEXT	ends
; segment 46
TYPESPEL_TEXT	segment	byte public 'LATE_CODE'
TYPESPEL_TEXT	ends
MANGLE_TEXT	segment	byte public 'LATE_CODE'
MANGLE_TEXT	ends
; segment 47
EXPRPACK_TEXT	segment	byte public 'LATE_CODE'
EXPRPACK_TEXT	ends
; segment 48
DRIVER_TEXT	segment	byte public 'LATE_CODE'
DRIVER_TEXT	ends
TABLE_TEXT	segment	byte public 'LATE_CODE'
TABLE_TEXT	ends
HEAPLIST_TEXT	segment	para public 'LATE_CODE'
HEAPLIST_TEXT	ends
SEGNAMES_TEXT	segment	byte public 'LATE_CODE'
SEGNAMES_TEXT	ends
; segment 49
BYTEPOOL_TEXT	segment	byte public 'LATE_CODE'
BYTEPOOL_TEXT	ends
BACKINIT_TEXT	segment	byte public 'LATE_CODE'
BACKINIT_TEXT	ends
FLOWBLK_TEXT	segment	byte public 'LATE_CODE'
FLOWBLK_TEXT	ends
CGDRIVER_TEXT	segment	byte public 'LATE_CODE'
CGDRIVER_TEXT	ends
SWITCHES_TEXT	segment	byte public 'LATE_CODE'
SWITCHES_TEXT	ends
; segment 50
JUMPOPT_TEXT	segment	byte public 'LATE_CODE'
JUMPOPT_TEXT	ends
; segment 51
REGALLOC_TEXT	segment	byte public 'LATE_CODE'
REGALLOC_TEXT	ends
; segment 52
REGVARS_TEXT	segment	byte public 'LATE_CODE'
REGVARS_TEXT	ends
CROSSJMP_TEXT	segment	byte public 'LATE_CODE'
CROSSJMP_TEXT	ends
VARUSES_TEXT	segment	byte public 'LATE_CODE'
VARUSES_TEXT	ends
CODENODE_TEXT	segment	byte public 'LATE_CODE'
CODENODE_TEXT	ends
SRCSEGS_TEXT	segment	byte public 'LATE_CODE'
SRCSEGS_TEXT	ends
; segment 53
PEEPHOLE_TEXT	segment	byte public 'LATE_CODE'
PEEPHOLE_TEXT	ends
OUTINIT_TEXT	segment	byte public 'LATE_CODE'
OUTINIT_TEXT	ends
INITDATA_TEXT	segment	byte public 'LATE_CODE'
INITDATA_TEXT	ends
CODEOP_TEXT	segment	byte public 'LATE_CODE'
CODEOP_TEXT	ends
; segment 54
CGEXPR_TEXT	segment	byte public 'LATE_CODE'
CGEXPR_TEXT	ends
; segment 55
BITFIELD_TEXT	segment	byte public 'LATE_CODE'
BITFIELD_TEXT	ends
CGCALL_TEXT	segment	byte public 'LATE_CODE'
CGCALL_TEXT	ends
SAVEREGS_TEXT	segment	byte public 'LATE_CODE'
SAVEREGS_TEXT	ends
; segment 56
EMITFUNC_TEXT	segment	byte public 'LATE_CODE'
EMITFUNC_TEXT	ends
; segment 57
FRAME_TEXT	segment	byte public 'LATE_CODE'
FRAME_TEXT	ends
; segment 58
CODEPASS_TEXT	segment	byte public 'LATE_CODE'
CODEPASS_TEXT	ends
; segment 59
SWITCH_TEXT	segment	byte public 'LATE_CODE'
SWITCH_TEXT	ends
BLKLAYOT_TEXT	segment	byte public 'LATE_CODE'
BLKLAYOT_TEXT	ends
; segment 60
EMITINSN_TEXT	segment	byte public 'LATE_CODE'
EMITINSN_TEXT	ends
; segment 61
ASMCODE_TEXT	segment	byte public 'LATE_CODE'
ASMCODE_TEXT	ends
; segment 62
OMFWRITE_TEXT	segment	byte public 'LATE_CODE'
OMFWRITE_TEXT	ends
OBJSEGS_TEXT	segment	byte public 'LATE_CODE'
OBJSEGS_TEXT	ends
; segment 63
ASMTEXT_TEXT	segment	byte public 'LATE_CODE'
ASMTEXT_TEXT	ends
ASMDATA_TEXT	segment	byte public 'LATE_CODE'
ASMDATA_TEXT	ends
; segment 64
INTRINS_TEXT	segment	byte public 'LATE_CODE'
INTRINS_TEXT	ends
; segment 65
NEXTBLK_TEXT	segment	byte public 'LATE_CODE'
NEXTBLK_TEXT	ends
; segment 66
SUBEXPR_TEXT	segment	byte public 'LATE_CODE'
SUBEXPR_TEXT	ends
; segment 67
FLOWLOOP_TEXT	segment	byte public 'LATE_CODE'
FLOWLOOP_TEXT	ends
; segment 68
LOOPVARS_TEXT	segment	byte public 'LATE_CODE'
LOOPVARS_TEXT	ends
; segment 69
LIVEVARS_TEXT	segment	byte public 'LATE_CODE'
LIVEVARS_TEXT	ends

; larger ones: a group is always one segment
RESIDENT	group	CPPMAIN_TEXT, FILETIME_TEXT, LOCK_TEXT, MEMORY_TEXT, CGOPER_TEXT, CODE9
RESIDENT	group	CODE10, CODE11, CODE12, RPOW10_TEXT, RSTRTOD_TEXT, RATOL_TEXT
RESIDENT	group	RADDSL_TEXT, RDOSAH_TEXT, RDOSPTR_TEXT, RFNSPLIT_TEXT, RBSRCH_TEXT, RCHMOD_TEXT
RESIDENT	group	RCLOSE_TEXT, RCREAT_TEXT, REXEC_TEXT, RFFIND_TEXT, RDATE_TEXT, RGETENV_TEXT
RESIDENT	group	RVECT_TEXT, RLSEEK_TEXT, ROPEN_TEXT, RREAD_TEXT, RSTRCHR_TEXT, RSCMP_TEXT
RESIDENT	group	RSTRICMP_TEXT, TEXTS_TEXT, RSLEN_TEXT, CODE36, RUNLINK_TEXT, RWRITE_TEXT
RESIDENT	group	DVPRINTF_TEXT, CODE_40, RMSET_TEXT, SEARCHP_TEXT, RSCPY_TEXT, RMMOVE_TEXT
RESIDENT	group	RSCAT_TEXT, FLTTOLD_TEXT, C45JUMP_TEXT, FAULT_CODE
TEMPLATES	group	MEMBPTR_TEXT, TEMPLATE_TEXT

; The entries: see ORDER.ASM of CPP.EXE (../../../cpp/src/driver).
		extrn	REVERSE_DIRECTORY_LISTS:far
		extrn	APPLY_OPTION:far
		extrn	READ_CONFIG_AND_ARGS:far
		extrn	_REPORT_ERROR:far
		extrn	CONVERT_KEEP_RECORDS:far
		extrn	_REPORT_FATAL:far
		extrn	CLASS_TO_VALUE:far
		extrn	KEEP_VALUE:far
		extrn	LOWER_CPP_EXPR:far
		extrn	KEEP_EXPRESSION:far
		extrn	INSTRUCTION_TABLE:far
		extrn	KEYWORD_TABLE:far
		extrn	DECODE_ASM_SYMBOL:far
		extrn	DEFINE_ASM_LABEL:far
		extrn	EMIT_ASM_BYTE:far
		extrn	EMIT_ASM_FIXUP:far
		extrn	EMIT_ASM_SHORT_JUMP:far
		extrn	EMIT_ASM_8087:far
		extrn	IMMEDIATE_BYTE:far
		extrn	IMMEDIATE_WORD:far
		extrn	ENCODE_INSTRUCTION:far
		extrn	QUEUE_RECORD:far
		extrn	PUT_PREFIXES:far
		extrn	ASM_ASSEMBLE_STATEMENT:far
		extrn	FAIL_NOT_MEMBER:far
		extrn	FAIL_DIGIT:far
		extrn	FAIL_TWO_SYMBOLS:far
		extrn	FAIL_REGISTER:far
		extrn	FAIL_NOT_CONSTANT:far
		extrn	FAIL_AT_TOKEN:far
		extrn	FAIL_NOT_TYPE:far
		extrn	FAIL_OVERFLOW:far
		extrn	FAIL_NEEDS_186:far
		extrn	FAIL_COMBINATION:far
		extrn	FAIL_STACK:far
		extrn	FAIL_MEMORY:far
		extrn	FAIL_SIZES:far
		extrn	FAIL_ZERO_DIVISION:far
		extrn	FAIL_STRING:far
		extrn	FAIL_SYNTAX:far
		extrn	PUSH_INPUT:far
		extrn	INIT_SCANNER:far
		extrn	EXPAND_NAME:far
		extrn	READ_STREAM_CHAR:far
		extrn	REFILL_INPUT:far
		extrn	RECORD_SOURCE_NAME:far
		extrn	TRIM_TEXT:far
		extrn	READ_WORD_AGAIN:far
		extrn	READ_LINE_TEXT:far
		extrn	_READ_DIRECTIVE:far
		extrn	_SKIP_BLANKS:far
		extrn	_CHECK_LINE_END:far
		extrn	_SKIP_LINE:far
		extrn	_END_LINE:far
		extrn	ABANDON_FILE:far
		extrn	OPEN_INCLUDE_FILE:far
		extrn	_REPORT_WARNING:far
		extrn	TRUNCATE_CONSTANT:far
		extrn	PARSE_CONSTANT_EXPR:far
		extrn	SWITCH_INTRINSIC:far
		extrn	FIND_SYMBOL:far
		extrn	FIND_IN_SCOPE:far
		extrn	NEW_TOKEN_STREAM:far
		extrn	INIT_TOKEN_STREAMS:far
		extrn	FILE_NUMBER:far
		extrn	REUSE_FILE_NUMBER:far
		extrn	COPY_FILE_NUMBER:far
		extrn	KEEP_STRING_BYTE:far
		extrn	DEFINE_SEGMENT:far
		extrn	BEGIN_OUTPUT:far
		extrn	FIND_NAME:far
		extrn	END_ECHO:far
		extrn	ECHO_LINES:far
		extrn	BEGIN_ECHO:far
		extrn	DIRECTIVE_PRAGMA:far
		extrn	DIRECTIVE_ERROR:far
		extrn	DIRECTIVE_LINE:far
		extrn	DIRECTIVE_INCLUDE:far
		extrn	SKIP_GROUP:far
		extrn	PUSH_CONDITION:far
		extrn	CONVERT_NUMBER:far
		extrn	READ_LITERAL_CHAR:far
		extrn	REOPEN_INPUT:far
		extrn	EXPAND_PREDEFINED:far
		extrn	COPY_LITERAL:far
		extrn	READ_BASE_NAME:far
		extrn	WRITE_STRING:far
		extrn	READ_CHAR_CONSTANT:far
		extrn	READ_STRING_CHAR:far
		extrn	INIT_INPUT:far
		extrn	POP_INPUT:far
		extrn	OPEN_INPUT_FILE:far
		extrn	READ_CONDITION:far
		extrn	READ_TEXT:far
		extrn	CLOSE_OUTER_FILE:far
		extrn	READ_ASM_NAME:far
		extrn	EMIT_CHAR:far
		extrn	IS_INFINITE:far
		extrn	BEGIN_OUTPUT_IN_TOKEN:far
		extrn	READ_TOKEN:far
		extrn	BEGIN_LINE:far
		extrn	SKIP_COMMENT:far
		extrn	REMOVE_MACRO:far
		extrn	DEFINE_MACRO:far
		extrn	IS_DEFINED:far
		extrn	FILE_POSITION_NOW:far
		extrn	SKIP_LINE_COMMENT:far
		extrn	ignore_char:far
		extrn	LINKER_NAME:far
		extrn	DESTROY_MEMBERS_AND_BASES:far
		extrn	CONSTRUCT_BASES_AND_MEMBERS:far
		extrn	CALL_OPERATOR_NEW:far
		extrn	SET_VTABLE_POINTERS:far
		extrn	LEAVE_FUNCTION:far
		extrn	ENTER_FUNCTION:far
		extrn	READ_INLINE_BODY:far
		extrn	KEEP_INLINE_BODY:far
		extrn	DECLARE_MEMBER:far
		extrn	DECLARE_CPP_FUNCTION:far
		extrn	PARSE_QUALIFIED_NAME:far
		extrn	PARSE_CLASS_BODY:far
		extrn	PEEK_TOKEN:far
		extrn	UNREAD_TOKEN:far
		extrn	BIND_DECLARATOR:far
		extrn	PARSE_DECLARATOR:far
		extrn	SPELL_MEMBER:far
		extrn	SPELL_STRUCT:far
		extrn	SPELL_SYMBOL:far
		extrn	_REPORT_SYMBOL_AND_SKIP:far
		extrn	_REPORT_AND_SKIP:far
		extrn	_REPORT_NAME_WARNING:far
		extrn	_REPORT_SYMBOL_WARNING:far
		extrn	_REPORT_NAME_ERROR:far
		extrn	_REPORT_SYMBOL_ERROR:far
		extrn	RESERVE_VARIABLE:far
		extrn	EMIT_OBJECT_AS_DATA:far
		extrn	CONSTRUCT_VARIABLE:far
		extrn	INITIALIZE_AUTO:far
		extrn	INITIALIZE_STATIC:far
		extrn	KEEP_TEXT:far
		extrn	MAKE_SYMBOL_NODE:far
		extrn	MAKE_NODE:far
		extrn	RETURNED_IN_MEMORY:far
		extrn	DEFINE_ARRAY_SEGMENTS:far
		extrn	NEW_POINTER_TYPE:far
		extrn	NEW_FUNCTION_TYPE:far
		extrn	NEW_STRUCT_TYPE:far
		extrn	NEW_ENUM_TYPE:far
		extrn	TYPE_SIZE:far
		extrn	TYPE_ALIGNMENT:far
		extrn	FULLER_TYPE:far
		extrn	TYPES_COMPATIBLE:far
		extrn	PARSE_BLOCK_BODY:far
		extrn	RESET_EXPR_POOL:far
		extrn	SIMPLIFY_EXPRESSION:far
		extrn	MARK_USES:far
		extrn	FIND_NESTED_TYPE:far
		extrn	NEW_SCOPE_NUMBER:far
		extrn	LEAVE_SCOPE:far
		extrn	ENTER_SCOPE:far
		extrn	DECLARE_NAMED_GLOBAL:far
		extrn	ADD_STRUCT_MEMBER:far
		extrn	DECLARE_SYMBOL:far
		extrn	FIND_MEMBER:far
		extrn	LOOKUP_NAME:far
		extrn	SOURCE_FILE_NUMBER:far
		extrn	NEW_BRANCH_BLOCK:far
		extrn	NEW_RETURN_BLOCK:far
		extrn	APPEND_BLOCK_CHAIN:far
		extrn	NEW_LABEL:far
		extrn	NEW_EXPRESSION_BLOCK:far
		extrn	NEW_SCOPE_EXIT_BLOCK:far
		extrn	FINISH_FUNCTION_BLOCKS:far
		extrn	NEW_SCOPE_ENTER_BLOCK:far
		extrn	INIT_FUNCTION_STATE:far
		extrn	FIND_OR_ADD_VARIABLE:far
		extrn	DEFINE_COMMON_SEGMENT:far
		extrn	REPORT_UNDEFINED_LABELS:far
		extrn	CHECK_OLD_PARAMETERS:far
		extrn	PARSE_OLD_PARAMETERS:far
		extrn	DEFAULT_PARAMETER_TYPES:far
		extrn	DECLARE_ANONYMOUS_UNION:far
		extrn	REPORT_MULTIPLE_DECLARATION:far
		extrn	PARSE_TYPE_MODIFIERS:far
		extrn	ENTER_FUNCTION_SCOPE:far
		extrn	FIND_STATIC_MEMBER:far
		extrn	DEFINE_CPP_FUNCTION:far
		extrn	PARSE_DECLARATORS:far
		extrn	PARSE_EXTERNAL_DECLARATION:far
		extrn	PARSE_BLOCK_DECLARATION:far
		extrn	DECLARE_PARAMETERS:far
		extrn	READ_FUNCTION_BODY:far
		extrn	PARSE_DECL_SPECIFIERS:far
		extrn	TOKEN_IS_TYPE_START:far
		extrn	MAKE_POINTER_TYPE:far
		extrn	MAKE_FUNCTION_TYPE:far
		extrn	DECLARE_VTABLE:far
		extrn	DECAY_TO_POINTER:far
		extrn	MAKE_CHECKED_NODE:far
		extrn	DROP_UNUSED_VALUE:far
		extrn	CONSTRUCT_ARRAY:far
		extrn	MAKE_CONSTRUCTOR_CALL:far
		extrn	FIND_VTABLE_POINTER:far
		extrn	MAKE_NAME_NODE:far
		extrn	MAKE_STORAGE_NODE:far
		extrn	REPORT_EXPR_ERROR:far
		extrn	MAKE_BITFIELD_NODE:far
		extrn	MAKE_INT_CONSTANT:far
		extrn	CONVERT_EXPR_TO_TYPE:far
		extrn	ARRAY_SIZE:far
		extrn	NEW_ARRAY_TYPE:far
		extrn	MEMBER_PTR_SIZE:far
		extrn	OBJECT_SIZE:far
		extrn	VTABLE_SIZE:far
		extrn	CONVERT_FOR_INITIALIZATION:far
		extrn	MAKE_ADDRESS_NODE:far
		extrn	CONVERT_FOR_ASSIGNMENT:far
		extrn	PARSE_EXPRESSION_FOR:far
		extrn	PARSE_EXPRESSION:far
		extrn	CURRENT_SEGMENT_SIZE:far
		extrn	EMIT_INITIALIZER_VALUE:far
		extrn	MERGE_DUPLICATE_STRING:far
		extrn	STRING_POOL_LENGTH:far
		extrn	INITIALIZE_BY:far
		extrn	PLACE_INIT_OBJECT:far
		extrn	MAKE_NAMED_CONSTANT:far
		extrn	INITIALIZE_OBJECT:far
		extrn	DEFINE_ONCE_FLAG:far
		extrn	DO_ONCE:far
		extrn	EMIT_MEMBER_PTR:far
		extrn	RESERVE_ARRAY_REMAINDER:far
		extrn	MULTIPLY_CHECKED:far
		extrn	FIND_USER_CONVERSION:far
		extrn	DESTROY_TEMPORARIES:far
		extrn	CALL_CONVERSION:far
		extrn	SCAN_DECLARATOR:far
		extrn	SCAN_TYPE_SPECIFIERS:far
		extrn	PEEK_KIND:far
		extrn	_REPORT_TEXT_AND_SKIP:far
		extrn	MAKE_ERROR_NODE:far
		extrn	MAKE_CONDITION:far
		extrn	SIMPLIFY_IF_TYPED:far
		extrn	CHECK_UNUSED_VALUE:far
		extrn	NEW_TEMPORARY:far
		extrn	READ_TOKENS_AGAIN:far
		extrn	START_RECORDING:far
		extrn	KEEP_BLOCK_APART:far
		extrn	MARK_BLOCK_1:far
		extrn	NEW_JUMP_BLOCK:far
		extrn	INSERT_BLOCK_BEFORE:far
		extrn	SET_SWITCH_CASES:far
		extrn	NEW_SWITCH_BLOCK:far
		extrn	DESTROY_DOWN_TO:far
		extrn	ADD_GOTO_FORWARD:far
		extrn	DESTROY_BEFORE_GOTO:far
		extrn	CHECK_GOTOS_TO_LABEL:far
		extrn	START_CASE:far
		extrn	PARSE_RETURN:far
		extrn	ARE_TOKENS_A_DECLARATION:far
		extrn	REPORT_OVERLOADED_USE:far
		extrn	POINTERS_COMPATIBLE:far
		extrn	POINTER_KINDS_COMPATIBLE:far
		extrn	BUILD_CPP_CALL:far
		extrn	MAKE_CALL:far
		extrn	FOLLOW_REFERENCE:far
		extrn	MAKE_CPP_LVALUE:far
		extrn	IS_CPP_LVALUE:far
		extrn	FORGET_TEMPORARY:far
		extrn	CONVERT_ASSIGNED_OBJECT:far
		extrn	CONVERT_TO_BASE:far
		extrn	MAKE_VARIABLE_OF_CONSTANT:far
		extrn	RESOLVE_OVERLOADED:far
		extrn	TRY_BINARY_OPERATOR:far
		extrn	TRY_UNARY_OPERATOR:far
		extrn	MEMBER_ADDRESS:far
		extrn	BUILD_MEMBER_PTR_ACCESS:far
		extrn	BUILD_MEMBER_ACCESS:far
		extrn	PARSE_CPP_PRIMARY:far
		extrn	RESOLVE_MEMBER_NAME:far
		extrn	IS_TYPE_IN_PARENTHESES:far
		extrn	READ_OPERATOR_NAME:far
		extrn	PARSE_TYPE_NAME_DECLARATOR:far
		extrn	SPELL_TYPE:far
		extrn	SPELL_EXPR_TYPE:far
		extrn	_REPORT_TOKEN_ERROR:far
		extrn	SWAP_COMPARISON:far
		extrn	EXPAND_COMPOUND_ASSIGN:far
		extrn	HAS_SIDE_EFFECTS:far
		extrn	DUPLICATE_EXPR:far
		extrn	MAKE_BOUND_MEMBER:far
		extrn	MAKE_OFFSET_NODE:far
		extrn	MAKE_REAL_CONSTANT:far
		extrn	IS_ACCESSIBLE_BASE:far
		extrn	IS_DERIVED_FROM:far
		extrn	HAS_MEMBER_WITH:far
		extrn	ADDRESS_OF_VALUE:far
		extrn	DECLARE_UNKNOWN_FUNCTION:far
		extrn	PARSE_UNARY:far
		extrn	APPLY_BASED_POINTER:far
		extrn	IS_MEMORY_REFERENCE:far
		extrn	IS_LVALUE:far
		extrn	REMOVE_COPY:far
		extrn	PROMOTE:far
		extrn	ADDRESS_OF:far
		extrn	PARSE_TYPE_NAME:far
		extrn	CHOOSE_FUNCTION:far
		extrn	REPORT_IMPOSSIBLE:far
		extrn	ADD_DEFAULT_ARGUMENTS:far
		extrn	CONVERT_TO_DERIVED:far
		extrn	MAKE_FUNCTION_NAME:far
		extrn	SPELL_QUALIFIED:far
		extrn	SPELL_CALL:far
		extrn	IS_NULL_POINTER:far
		extrn	MAKE_MEMBER_PTR_CONVERSION:far
		extrn	MAKE_MEMBER_PTR_CONSTANT:far
		extrn	MAKE_VIRTUAL_CALL:far
		extrn	BASE_OFFSET:far
		extrn	IS_ONE_BASE:far
		extrn	NEW_MEMBER_PTR_TYPE:far
		extrn	HAS_SEVERAL_BASES:far
		extrn	SAME_MEMBER_FUNCTION:far
		extrn	MAKE_POINTER_NEAR:far
		extrn	CHECK_ACCESS:far
		extrn	FIND_CLASS_MEMBER:far
		extrn	NEW_RESULT_VARIABLE:far
		extrn	CHECK_EMIT_ARGUMENTS:far
		extrn	ADD_RESULT_ARGUMENT:far
		extrn	CONVERT_ARGUMENTS:far
		extrn	PROMOTE_ARGUMENTS:far
		extrn	NAME_OF_CALLED:far
		extrn	REJECT_CONVERSION:far
		extrn	ADJUST_MEMBER_PTR:far
		extrn	WARN_TEMPORARY:far
		extrn	CAN_BE_ASSIGNED:far
		extrn	CHOOSE_SIMPLIFY:far
		extrn	IS_FRIEND_OF:far
		extrn	FIND_POINTER_TYPE:far
		extrn	POWER_OF_TWO:far
		extrn	NEEDS_DESTRUCTOR:far
		extrn	SIZE_OF_VALUE:far
		extrn	MAKE_TEMPLATE_PARAM_TYPE:far
		extrn	FREE_TYPES:far
		extrn	INIT_TYPES:far
		extrn	COPY_EXPR:far
		extrn	INIT_CPP_EXPR:far
		extrn	EXPAND_INLINE_CALL:far
		extrn	EXPAND_POSTINC:far
		extrn	NARROW_INTEGER:far
		extrn	IS_NEVER_NULL:far
		extrn	MAKE_MEMBER_NAME:far
		extrn	MAKE_IF:far
		extrn	MAKE_ARGUMENT_OBJECT:far
		extrn	ALLOC_EXPR_NODE:far
		extrn	FREE_EXPR_POOL:far
		extrn	INIT_EXPR_POOL:far
		extrn	RETURN_ERROR_NODE:far
		extrn	BEGIN_DEBUG_INFO:far
		extrn	FREE_DECLARATIONS:far
		extrn	INIT_DECLARATIONS:far
		extrn	NEW_SYMBOL:far
		extrn	INIT_CPP_TYPES:far
		extrn	NEW_HIDDEN_NAME:far
		extrn	_MAKE_BUILTIN_TYPE:far
		extrn	_REPORT_NAME_AND_SKIP:far
		extrn	_REPORT_KEYWORD_ERROR:far
		extrn	PROCESS_FILE:far
		extrn	BEGIN_FILE:far
		extrn	RESET_MESSAGES:far
		extrn	NEGATE_COMPARISON:far
		extrn	COUNT_VARIABLE_USE:far
		extrn	FOLD_CONSTANTS:far
		extrn	SAVE_WARNINGS_AS_DEFAULT:far
		extrn	RESET_WARNINGS_TO_DEFAULT:far
		extrn	ENCODE_ASM_ADDRESS:far
		extrn	FIND_ASM_MEMBER:far
		extrn	MARK_USED_REGISTERS:far
		extrn	FIX_BLOCK_JUMP:far
		extrn	NEW_ASM_BLOCK:far
		extrn	EMIT_ASM_STATEMENT:far
		extrn	KEEP_NUMBER_TO_ADDRESS:far
		extrn	FOR_EACH_SOURCE_FILE:far
		extrn	RENAME_SOURCE_FILES:far
		extrn	ANY_SEGMENT_HAS_DATA:far
		extrn	DECLARE_OVERLOADED:far
		extrn	IF_INSIDE_CLASS:far
		extrn	SWITCH_ALL_INTRINSICS:far
		extrn	INIT_SYMBOLS:far
		extrn	FIND_OWN_MEMBER:far
		extrn	FIND_LOCAL_SYMBOL:far
		extrn	NAME_OF_FILE:far
		extrn	INIT_PEEK:far
		extrn	TAKE_NEXT_ONE:far
		extrn	REPLAY_TOKENS:far
		extrn	STOP_RECORDING:far
		extrn	READ_KEPT_TOKEN:far
		extrn	READ_KEPT_CHAR:far
		extrn	RECORD_TOKEN:far
		extrn	START_BACKEND:far
		extrn	FINISH_OUTPUT:far
		extrn	INIT_BACKEND:far
		extrn	CLEAR_BACKEND_COUNTERS:far
		extrn	END_BACKEND:far
		extrn	CLEAR_FILE_STATE:far
		extrn	INIT_WORDS:far
		extrn	COMPILE_ONE_FILE:far
		extrn	PARSE_DEFAULT_ARGUMENT:far
		extrn	ADD_FIRST_PARAMETER:far
		extrn	IS_PARAMETER_LIST:far
		extrn	SPELL_CONVERSION:far
		extrn	FIND_CONVERSION:far
		extrn	PARSE_CONVERSION_PARAMETERS:far
		extrn	PARSE_ABSTRACT_DECLARATOR:far
		extrn	READ_DESTRUCTOR_NAME:far
		extrn	PARSE_ACCESS_DECLARATION:far
		extrn	PARSE_TEMPLATE_PARAMETER:far
		extrn	PARSE_OPERATOR_NAME:far
		extrn	PARSE_DECLARATOR_TREE:far
		extrn	PARSE_DESTRUCTOR_NAME:far
		extrn	IS_STATIC_MEMBER:far
		extrn	TARGET_TYPE:far
		extrn	IS_MEMBER:far
		extrn	THIS_SYMBOL:far
		extrn	IS_OPERATOR_DELETE:far
		extrn	IS_THIS:far
		extrn	GET_STRING_SYMBOL:far
		extrn	SET_SYMBOL_REGISTER:far
		extrn	SYMBOL_TYPE:far
		extrn	SYMBOL_CLASS:far
		extrn	GET_SYMBOL_VARIABLE:far
		extrn	SET_SYMBOL_VARIABLE:far
		extrn	SYMBOL_SEGMENT:far
		extrn	SET_SYMBOL_SEGMENT:far
		extrn	SYMBOL_OFFSET:far
		extrn	SET_SYMBOL_OFFSET:far
		extrn	MARK_ASSIGNED:far
		extrn	ELEMENT_KIND:far
		extrn	KIND_OF_TYPE:far
		extrn	COUNT_PARAMETERS:far
		extrn	POINTER_SEGMENT:far
		extrn	CALL_KIND:far
		extrn	IS_BASED_POINTER:far
		extrn	TYPE_ATTRIBUTES:far
		extrn	TYPE_OF_KIND:far
		extrn	FREE_EXPRESSIONS:far
		extrn	EMIT_PENDING_MEMBERS:far
		extrn	EMIT_DEBUG_TYPE:far
		extrn	EMIT_GLOBALS_DEBUG:far
		extrn	HAS_MANGLED_NAME:far
		extrn	EMIT_HEX_BYTE:far
		extrn	OBJ_RECORD_BUFFER:far
		extrn	EMIT_COMM_DECLARATION:far
		extrn	PUT_CODE_STRING:far
		extrn	EMIT_DECIMAL:far
		extrn	EMIT_SIGNED_DECIMAL:far
		extrn	PUT_CODE_CHAR:far
		extrn	WRITE_DEBUG_BYTES:far
		extrn	WRITE_ASM_EXTERNALS:far
		extrn	PUT_SYMBOL_NAME:far
		extrn	OBJ_PUT_DEFINITION_PLACE:far
		extrn	EMIT_METHOD_TYPE:far
		extrn	EMIT_MODULE_DEBUG:far
		extrn	OBJ_WRITE_RECORD:far
		extrn	OBJ_PUT_WORD:far
		extrn	OBJ_PUT_NAME:far
		extrn	OBJ_RECORD_LENGTH:far
		extrn	OBJ_PUT_INDEX:far
		extrn	OBJ_PUT_BYTE:far
		extrn	OBJ_RESET_RECORD:far
		extrn	FLOATING_POINT_USED:far
		extrn	SEGMENT_AND_GROUP_NUMBER:far
		extrn	OBJ_PUT_SYMBOL_NAME:far
		extrn	WRITE_OBJ_SYMBOLS:far
		extrn	GET_REGISTER_RANGE:far
		extrn	EMIT_PARAMETERS_DEBUG:far
		extrn	EMIT_SCOPE_SYMBOLS:far
		extrn	EMIT_SCOPE_START:far
		extrn	UNPACK_EXPR:far
		extrn	PACK_EXPR:far
		extrn	CALL_DESTRUCTOR:far
		extrn	DESTROY_ARRAY:far
		extrn	ACCESS_MEMBER:far
		extrn	MAKE_BODY:far
		extrn	FIND_SAME_FUNCTION:far
		extrn	VIRTUAL_BASE_OFFSET:far
		extrn	MAKE_COPY_CONSTRUCTOR_BODY:far
		extrn	MAKE_ASSIGNMENT_BODY:far
		extrn	READ_INLINE_BODIES:far
		extrn	READ_WAITING_CLASSES:far
		extrn	FREE_BASE_LIST:far
		extrn	ADD_FRIEND_CLASS:far
		extrn	ADD_FRIEND_FUNCTION:far
		extrn	HAS_HIDDEN_MEMBERS:far
		extrn	LIST_VIRTUAL_BASES:far
		extrn	VIRTUAL_BASE_PLACE_TYPE:far
		extrn	FIND_PLAIN_CONSTRUCTOR:far
		extrn	FIND_OVERLOADED:far
		extrn	FIND_COPY_FUNCTION:far
		extrn	CHECK_OPERATOR_FUNCTION:far
		extrn	PARSE_CLASS_NAME:far
		extrn	CHOOSE_CONVERSION:far
		extrn	CALL_OPERATOR:far
		extrn	TRY_CHOOSE_FUNCTION:far
		extrn	SPELL_MEMBER_NAME:far
		extrn	SPELL_SYMBOL_NAME:far
		extrn	APPEND_ARGUMENT:far
		extrn	CALL_OPERATOR_DELETE:far
		extrn	EVALUATE_ONCE:far
		extrn	VECTOR_FLAGS:far
		extrn	_CALL_LIBRARY:far
		extrn	INSERT_ARGUMENT:far
		extrn	FIND_DEFAULT_CONSTRUCTOR:far
		extrn	FOLLOW_VIRTUAL_BASE:far
		extrn	MATCH_OVERLOADED:far
		extrn	CALL_OPERATOR_FUNCTION:far
		extrn	IS_CLASS_DECLARATION:far
		extrn	IS_TYPE_PARAMETER:far
		extrn	LINKER_NAME_OF_MEMBER:far
		extrn	PACK_SIMPLE_EXPR:far
		extrn	SEGMENT_SIZE:far
		extrn	RESET_TEMP_POOL:far
		extrn	INIT_CODEGEN_POOLS:far
		extrn	EMIT_TEST_ZERO:far
		extrn	GENERATE_RETURN_VALUE:far
		extrn	EMIT_COMPARE:far
		extrn	NEW_OPERATION:far
		extrn	GENERATE_STACK_CHECK:far
		extrn	GENERATE_EXPRESSION:far
		extrn	MARK_VARIABLE_ACCESS:far
		extrn	GENERATE_FUNCTION:far
		extrn	COUNT_NEEDED_REGISTERS:far
		extrn	NEW_BLOCK:far
		extrn	JOIN_BLOCK_CHAINS:far
		extrn	INSERT_BLOCK_CHAIN:far
		extrn	FORGET_LIVE_VARIABLES:far
		extrn	TEST_LOOPS_AT_THEIR_END:far
		extrn	IMPROVE_SWITCH_CASES:far
		extrn	EMIT_SWITCH_TABLES:far
		extrn	RESOLVE_STACK_BALANCE:far
		extrn	ELIMINATE_REDUNDANT_LOADS:far
		extrn	CROSS_JUMP_PASS:far
		extrn	BEGIN_CODE_STREAM:far
		extrn	COMPUTE_PARAMS_SIZE:far
		extrn	MARK_OPERANDS_AGAIN:far
		extrn	LOWER_SWITCHES:far
		extrn	INIT_SWITCH_TABLES:far
		extrn	IMPROVE_JUMPS:far
		extrn	SIMPLIFY_CONSTANT_OPERATIONS:far
		extrn	MAP_SEGMENTS_MARK_OPERANDS:far
		extrn	ASSIGN_LOCAL_OFFSETS:far
		extrn	SHRINK_JUMPS_AND_EMIT:far
		extrn	EMIT_FUNCTION_BODY:far
		extrn	EMIT_EPILOGUE:far
		extrn	EMIT_PROLOGUE:far
		extrn	FIND_LOOPS:far
		extrn	TALLY_WEIGHTED_USES:far
		extrn	ELIMINATE_SUBEXPRESSIONS:far
		extrn	REPLACE_INDUCTION_VARIABLES:far
		extrn	RESOLVE_JUMP_TARGETS:far
		extrn	CLEAR_VARIABLE_TABLE:far
		extrn	RELEASE_VARIABLE_TABLE:far
		extrn	ALLOCATE_REGISTERS:far
		extrn	ASSIGN_REGISTER_VARIABLES:far
		extrn	FIND_LIVE_VARIABLES:far
		extrn	CHOOSE_FASTCALL_REGISTERS:far
		extrn	DROP_UNUSED_OPERATION:far
		extrn	UNLINK_BLOCK:far
		extrn	IS_BLOCK_EMPTY:far
		extrn	INVERT_JUMP_CONDITION:far
		extrn	USES_REGISTERS:far
		extrn	SET_FPU_DEPTH:far
		extrn	PUSH_EVAL_STACK:far
		extrn	POP_EVAL_STACK_OPERANDS:far
		extrn	SPILL_EVAL_STACK_TO_TEMPS:far
		extrn	IS_LONG_MEM_PAIR:far
		extrn	IS_COPY_OR_LONG_MEM_PAIR:far
		extrn	REGISTER_HINT_CODE:far
		extrn	REGISTER_CLASS_FOR_SIZE:far
		extrn	REFINE_ADDRESS_CLASS:far
		extrn	FIND_LIVE_SET_OF_BLOCK:far
		extrn	ALLOCATABLE_REGISTERS_MASK:far
		extrn	BLOCK_FREE_REGISTERS:far
		extrn	USES_REGISTER_VARIABLE:far
		extrn	ADD_TO_SET:far
		extrn	PICK_FREE_REGISTER:far
		extrn	HIGH_BIT_INDEX:far
		extrn	GET_ASSIGNED_REGISTER:far
		extrn	FREE_FPU_REGISTERS:far
		extrn	FREE_REGISTER_MASK:far
		extrn	BYTE_REGISTERS_MASK:far
		extrn	ASSIGN_FPU_REGISTERS:far
		extrn	ASSIGN_BY_LIFE:far
		extrn	ASSIGN_BY_SCOPE:far
		extrn	NEW_KNOWN_VARIABLE_OPERATION:far
		extrn	NEW_VARIABLE_OPERATION:far
		extrn	NEW_CONSTANT_OPERATION:far
		extrn	NUMBER_SOURCE_FILE:far
		extrn	FIND_SOURCE_FILE:far
		extrn	DROP_OPERATION:far
		extrn	OBJ_OPEN_OUTPUT:far
		extrn	ASM_OPEN_OUTPUT:far
		extrn	CODE_OP_FOR_NODE:far
		extrn	EMIT_HELPER_CALL:far
		extrn	SEGMENT_REGISTER_CODE:far
		extrn	EMIT_OPERATOR_HELPER:far
		extrn	EMIT_FLOAT_CONSTANT:far
		extrn	FLOAT_TEMP_NODE:far
		extrn	GEN_FPU_STORE:far
		extrn	GEN_FPU_BINARY_OP:far
		extrn	IS_STRING_CONSTANT:far
		extrn	LOAD_COUNT:far
		extrn	LOAD_SOURCE:far
		extrn	LOAD_DESTINATION:far
		extrn	EMIT_STRING_MOVE:far
		extrn	FIND_SEGMENT:far
		extrn	GEN_FLOAT_POSTINC_DEC:far
		extrn	GEN_FPU_COMPARE:far
		extrn	GENERATE_CALL:far
		extrn	GENERATE_BITFIELD_LOAD:far
		extrn	GENERATE_BITFIELD_INC_DEC:far
		extrn	GENERATE_BITFIELD_OP_ASSIGN:far
		extrn	GENERATE_BITFIELD_STORE:far
		extrn	NEEDS_OTHER_SEGMENT:far
		extrn	IS_SIMPLE_ADDRESS:far
		extrn	GENERATE_STRUCT_ASSIGN:far
		extrn	PUSH_STRUCT_VALUE:far
		extrn	DEFAULT_SEGMENT:far
		extrn	GENERATE_SHIFT:far
		extrn	GENERATE_INTRINSIC_CALL:far
		extrn	PUSH_FLOAT_ARGUMENT:far
		extrn	EMIT_INSN_REG:far
		extrn	EMIT_INSN_NODE_REG:far
		extrn	EMIT_INSN_NODE:far
		extrn	EMIT_INSN_NO_OPERANDS:far
		extrn	RELEASE_SPILL_TEMP:far
		extrn	ACQUIRE_SPILL_TEMP:far
		extrn	REMAP_JUMP_KIND:far
		extrn	SWAP_OPERAND_OPCODE:far
		extrn	EMIT_FPU_SLOT_DROPS:far
		extrn	EMIT_FPU_OP_ON_OPERAND:far
		extrn	FPU_STACK_OPERAND_OR_ZERO:far
		extrn	EMIT_FPU_SLOT_FILLS:far
		extrn	EMIT_INSN_REG_STACK:far
		extrn	EMIT_INSN_LOCAL:far
		extrn	EMIT_INSN_REG_REG:far
		extrn	EMIT_INSN_REG_NODE:far
		extrn	EMIT_INSN_REG_IMM:far
		extrn	EMIT_INSN_NODE_NODE:far
		extrn	EMIT_INSN_REG_NODE_IMM:far
		extrn	EMIT_INSN_NODE_IMM:far
		extrn	EMIT_INSN_VARIABLE_REG:far
		extrn	EMIT_INSN_STACK_REG:far
		extrn	ASSIGN_PARAM_OFFSETS:far
		extrn	LOWER_SWITCH:far
		extrn	OBJ_FLUSH_QUEUED_WORDS:far
		extrn	OBJ_QUEUE_WORD:far
		extrn	ADD_DATA_BLOCK:far
		extrn	INVERTED_JUMP:far
		extrn	OBJ_PUT_DATA_BYTE:far
		extrn	ADD_RELOCATION:far
		extrn	DEFINE_LABEL:far
		extrn	START_NEXT_FRAGMENT:far
		extrn	ADD_JUMP:far
		extrn	ADD_FIXUP:far
		extrn	CLOSE_CODE_FRAGMENT:far
		extrn	NEW_CODE_FRAGMENT:far
		extrn	OBJ_LEAVE_SCOPE:far
		extrn	OBJ_ENTER_SCOPE:far
		extrn	OBJ_DEFINE_LOCAL_LABEL:far
		extrn	OBJ_END_PROC:far
		extrn	OBJ_FINISH_OUTPUT:far
		extrn	OBJ_WRITE_DEPENDENCY:far
		extrn	OBJ_PUT_NEAR_ADDRESS:far
		extrn	OBJ_ADD_LINE_NUMBER:far
		extrn	OBJ_PUT_FAR_ADDRESS:far
		extrn	OBJ_DEFINE_SYMBOL:far
		extrn	OBJ_SELECT_SEGMENT:far
		extrn	OBJ_RESERVE_BYTES:far
		extrn	OBJ_JUMP_TO_BLOCK:far
		extrn	OBJ_ALIGN_SEGMENT:far
		extrn	OBJ_WRITE_MODULE_HEADER:far
		extrn	OBJ_LOAD_SWITCH_TABLE:far
		extrn	OBJ_THIS_ADJUST_THUNK:far
		extrn	OBJ_PUSH_RETURN_ADDRESS:far
		extrn	OBJ_JUMP_CS_BX:far
		extrn	OBJ_ADD_JUMP:far
		extrn	OBJ_DEFINE_LABEL:far
		extrn	OBJ_LOAD_DATA_SEGMENT:far
		extrn	OBJ_PUT_INSTRUCTION:far
		extrn	OBJ_PUT_CODE_WORD:far
		extrn	OBJ_PUT_CODE_BYTE:far
		extrn	ADD_NAMED_FIXUP:far
		extrn	OBJ_VIRTUAL_BASE_THUNK:far
		extrn	OBJ_VIRTUAL_CALL_THUNK:far
		extrn	OBJ_SWITCH_JUMP:far
		extrn	OBJ_WRITE_FILE_ENTRY:far
		extrn	SELECTED_SEGMENT_SIZE:far
		extrn	ASM_END_PROC:far
		extrn	ASM_ADD_LINE_NUMBER:far
		extrn	ASM_PUT_NEAR_ADDRESS:far
		extrn	ASM_PUT_FAR_ADDRESS:far
		extrn	ASM_DEFINE_SYMBOL:far
		extrn	ASM_SELECT_SEGMENT:far
		extrn	ASM_RESERVE_BYTES:far
		extrn	ASM_JUMP_TO_BLOCK:far
		extrn	ASM_DEFINE_LOCAL_LABEL:far
		extrn	ASM_PUT_DATA_BYTE:far
		extrn	ASM_ALIGN_SEGMENT:far
		extrn	ASM_PUT_CODE_BYTE:far
		extrn	ASM_VIRTUAL_BASE_THUNK:far
		extrn	ASM_VIRTUAL_CALL_THUNK:far
		extrn	ASM_THIS_ADJUST_THUNK:far
		extrn	ASM_PUSH_RETURN_ADDRESS:far
		extrn	ASM_LOAD_SWITCH_TABLE:far
		extrn	ASM_JUMP_CS_BX:far
		extrn	INSTRUCTION_SIZE:far
		extrn	ASM_LEAVE_SCOPE:far
		extrn	ASM_ENTER_SCOPE:far
		extrn	ASM_FINISH_OUTPUT:far
		extrn	ASM_DEFINE_LABEL:far
		extrn	ASM_ADD_JUMP:far
		extrn	ASM_PUT_INSTRUCTION:far
		extrn	ASM_WRITE_DEPENDENCY:far
		extrn	ASM_LOAD_DATA_SEGMENT:far
		extrn	ASM_SWITCH_JUMP:far
		extrn	EMIT_GROUP_PREFIX:far
		extrn	EMIT_ASM_HEADER:far
		extrn	GENERATE_ARGUMENTS_BY_WEIGHT:far
		extrn	LOAD_SOURCE_KEEPING_DS:far
		extrn	LOAD_REGISTER:far
		extrn	CODE_BLOCK_AFTER:far
		extrn	ELIMINATE_IN_FUNCTION:far
		extrn	MOVE_OUT_OF_LOOPS:far
		extrn	ELIMINATE_IN_BLOCKS:far
		extrn	COPY_OPERATION:far
		extrn	IS_UNCHANGED_IN_LOOP:far
		extrn	IS_INVARIANT:far
		extrn	INSERT_BLOCK_AFTER:far
		end
