; opts: /ml
; ORDER.ASM: linked first; it fixes the order of the program's segments. The linker puts the classes in the order in which it
; meets them: the code, DGROUP, the code of class LATE_CODE, and the far data.
CODE0		segment	byte public 'CODE'
CODE0		ends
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
HEAPLIST_TEXT	segment	word public 'LATE_CODE'
HEAPLIST_TEXT	ends
DRIVER_TEXT	segment	byte public 'LATE_CODE'
DRIVER_TEXT	ends
SCANNER_TEXT	segment	byte public 'LATE_CODE'
SCANNER_TEXT	ends

; The entries. Code that can move is called through a table of entries, and that has an entry for every public name there, in the
; order in which the linker meets the names. Borland's compiler sorted them by a number that it made from the letters, so the order
; depends on Borland's own names, which are not known. This list gives the same order; the program does not need it.
		extrn	REVERSE_DIRECTORY_LISTS:far
		extrn	APPLY_OPTION:far
		extrn	READ_CONFIG_AND_ARGS:far
		extrn	_REPORT_ERROR:far
		extrn	_REPORT_FATAL:far
		extrn	COMPILE_ONE_FILE:far
		extrn	OPEN_INCLUDE_FILE:far
		extrn	_REPORT_WARNING:far
		extrn	TRUNCATE_CONSTANT:far
		extrn	PARSE_CONSTANT_EXPR:far
		extrn	FILE_NUMBER:far
		extrn	END_ECHO:far
		extrn	ECHO_LINES:far
		extrn	BEGIN_ECHO:far
		extrn	BEGIN_OUTPUT_LINE:far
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
		extrn	READ_CHAR_CONSTANT:far
		extrn	NEXT_LITERAL_CHAR:far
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
		extrn	BEGIN_OUTPUT:far
		extrn	BEGIN_OUTPUT_IN_TOKEN:far
		extrn	_REPORT_NAME_ERROR:far
		extrn	NEW_POINTER_TYPE:far
		extrn	NEW_FUNCTION_TYPE:far
		extrn	REPORT_MULTIPLE_DECLARATION:far
		extrn	PARSE_TYPE_MODIFIERS:far
		extrn	PARSE_DECL_SPECIFIERS:far
		extrn	TOKEN_IS_TYPE_START:far
		extrn	MAKE_POINTER_TYPE:far
		extrn	MAKE_FUNCTION_TYPE:far
		extrn	MULTIPLY_CHECKED:far
		extrn	POINTERS_COMPATIBLE:far
		extrn	POINTER_KINDS_COMPATIBLE:far
		extrn	DIFFERENCE_TYPE:far
		extrn	BIND_DECLARATOR:far
		extrn	PARSE_TYPE_NAME_DECLARATOR:far
		extrn	_REPORT_AND_SKIP:far
		extrn	SWAP_COMPARISON:far
		extrn	MAKE_STORAGE_NODE:far
		extrn	MAKE_ERROR_NODE:far
		extrn	REPORT_EXPR_ERROR:far
		extrn	MAKE_REAL_CONSTANT:far
		extrn	MAKE_INT_CONSTANT:far
		extrn	CONVERT_EXPR_TO_TYPE:far
		extrn	MAKE_NODE:far
		extrn	HAS_MEMBER_WITH:far
		extrn	NEW_ARRAY_TYPE:far
		extrn	TYPE_SIZE:far
		extrn	TYPES_COMPATIBLE:far
		extrn	SIMPLIFY_EXPRESSION:far
		extrn	CONVERT_FOR_ASSIGNMENT:far
		extrn	ADDRESS_OF_VALUE:far
		extrn	DECAY_TO_POINTER:far
		extrn	MAKE_CHECKED_NODE:far
		extrn	PARSE_UNARY:far
		extrn	APPLY_BASED_POINTER:far
		extrn	IS_MEMORY_REFERENCE:far
		extrn	IS_LVALUE:far
		extrn	MAKE_CONDITION:far
		extrn	PROMOTE:far
		extrn	MAKE_ADDRESS_NODE:far
		extrn	ADDRESS_OF:far
		extrn	PARSE_TYPE_NAME:far
		extrn	PARSE_EXPRESSION:far
		extrn	IS_NULL_POINTER:far
		extrn	REJECT_CONVERSION:far
		extrn	_REPORT_SYMBOL_ERROR:far
		extrn	FIND_POINTER_TYPE:far
		extrn	NEW_MEMBER_PTR_TYPE:far
		extrn	NEW_STRUCT_TYPE:far
		extrn	NEW_ENUM_TYPE:far
		extrn	MEMBER_PTR_SIZE:far
		extrn	OBJECT_SIZE:far
		extrn	SAME_MEMBER_FUNCTION:far
		extrn	FULLER_TYPE:far
		extrn	FREE_TYPES:far
		extrn	INIT_TYPES:far
		extrn	_REPORT_SYMBOL_WARNING:far
		extrn	MAKE_NAME_NODE:far
		extrn	MAKE_OFFSET_NODE:far
		extrn	MAKE_SYMBOL_NODE:far
		extrn	MAKE_BITFIELD_NODE:far
		extrn	ALLOC_EXPR_NODE:far
		extrn	RESET_EXPR_POOL:far
		extrn	FREE_EXPR_POOL:far
		extrn	INIT_EXPR_POOL:far
		extrn	CHECK_UNUSED_VALUE:far
		extrn	MARK_USES:far
		extrn	MESSAGES:far
		extrn	FREE_DECLARATIONS:far
		extrn	INIT_DECLARATIONS:far
		extrn	INIT_CPP_TYPES:far
		extrn	_REPORT_NAME_AND_SKIP:far
		extrn	_REPORT_TEXT_AND_SKIP:far
		extrn	_REPORT_SYMBOL_AND_SKIP:far
		extrn	_REPORT_NAME_WARNING:far
		extrn	_REPORT_TOKEN_ERROR:far
		extrn	_REPORT_KEYWORD_ERROR:far
		extrn	PREPROCESS_FILE:far
		extrn	BEGIN_FILE:far
		extrn	RESET_MESSAGES:far
		extrn	NEGATE_COMPARISON:far
		extrn	POWER_OF_TWO:far
		extrn	FOLD_CONSTANTS:far
		extrn	MAKE_POINTER_NEAR:far
		extrn	SIMPLIFY_IF_TYPED:far
		extrn	SAVE_WARNINGS_AS_DEFAULT:far
		extrn	RESET_WARNINGS_TO_DEFAULT:far
		extrn	RECORD_SOURCE_NAME:far
		extrn	INIT_PEEK:far
		extrn	TAKE_NEXT_ONE:far
		extrn	UNREAD_TOKEN:far
		extrn	PEEK_TOKEN:far
		extrn	PEEK_KIND:far
		extrn	FINISH_OUTPUT:far
		extrn	INIT_BACKEND:far
		extrn	DEFINE_STANDARD_MACROS:far
		extrn	INIT_PRECOMPILED_HEADER:far
		extrn	END_BACKEND:far
		extrn	CLEAR_FILE_STATE:far
		extrn	INIT_WORDS:far
		extrn	ABANDON_FILE:far
		extrn	PARSE_ABSTRACT_DECLARATOR:far
		extrn	PARSE_DECLARATOR:far
		extrn	END_PRECOMPILED_HEADER:far
		extrn	DO_NOTHING_WITH:far
		extrn	FILE_NAME:far
		extrn	FORGET_NUMBER:far
		extrn	SAME_NUMBER:far
		extrn	SAME_FILE_NUMBER:far
		extrn	DO_NOTHING_WITH_BLOCK:far
		extrn	COPY_TEXT:far
		end
