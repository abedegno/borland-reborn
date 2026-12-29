; far entry points the C objects call and the data's far pointers point at, at their BCCX
; selectors and offsets

X0000	segment at 0000h
	org	02C9h
	public	F_LDIV@_0
F_LDIV@_0	label	far
	org	02CDh
	public	F_LUDIV@_0
F_LUDIV@_0	label	far
	org	02D2h
	public	F_LMOD@_0
F_LMOD@_0	label	far
	org	02D7h
	public	F_LUMOD@_0
F_LUMOD@_0	label	far
	org	036Ch
	public	F_LXLSH@_0
F_LXLSH@_0	label	far
	org	038Bh
	public	F_LXRSH@_0
F_LXRSH@_0	label	far
	org	03A9h
	public	F_LXMUL@_0
F_LXMUL@_0	label	far
	org	03C2h
	public	F_SPUSH@
F_SPUSH@	label	far
	org	03E3h
	public	F_LXURSH@_0
F_LXURSH@_0	label	far
	org	0402h
	public	F_SCOPY@
F_SCOPY@	label	far
X0000	ends
X0008	segment at 0008h
	org	009Fh
	public	EXIT_8
EXIT_8	label	far
	org	00BFh
	public	LINE_HOOK
LINE_HOOK	label	far
	org	0388h
	public	RUN_PROGRAM
RUN_PROGRAM	label	far
	org	04D6h
	public	WRITE_STDOUT_STRING_8
WRITE_STDOUT_STRING_8	label	far
	org	050Fh
	public	RTL_STRUPR_8
RTL_STRUPR_8	label	far
X0008	ends
X0010	segment at 0010h
	org	1D7Bh
	public	POOL_INIT
POOL_INIT	label	far
	org	1DEAh
	public	HEAP_ALLOC_HANDLE
HEAP_ALLOC_HANDLE	label	far
	org	1E8Ah
	public	FREE_HANDLE_BLOCK_10
FREE_HANDLE_BLOCK_10	label	far
	org	1EFEh
	public	FREE_TAG_NODES_10
FREE_TAG_NODES_10	label	far
	org	2100h
	public	C31_SET_MEMORY_LIMIT_10
C31_SET_MEMORY_LIMIT_10	label	far
	org	225Dh
	public	C31_MEMORY_LIMIT_10
C31_MEMORY_LIMIT_10	label	far
	org	2A85h
	public	ADOPT_EXTERNAL_REGIONS_10
ADOPT_EXTERNAL_REGIONS_10	label	far
	org	2DEEh
	public	SET_DEFAULT_OWNER_TAG_10
SET_DEFAULT_OWNER_TAG_10	label	far
	org	2E02h
	public	GET_DEFAULT_OWNER_TAG_10
GET_DEFAULT_OWNER_TAG_10	label	far
	org	2E11h
	public	ALLOCATE_OWNER_TAG_10
ALLOCATE_OWNER_TAG_10	label	far
	org	2E59h
	public	FREE_OWNER_TAG_10
FREE_OWNER_TAG_10	label	far
	org	2F99h
	public	SHUTDOWN_HEAP_BANKS_10
SHUTDOWN_HEAP_BANKS_10	label	far
	org	2FDEh
	public	HEAP_SPACE_BELOW_LIMIT
HEAP_SPACE_BELOW_LIMIT	label	far
	org	47D1h
	public	RESIZE_POOL_BLOCK
RESIZE_POOL_BLOCK	label	far
	org	5102h
	public	SET_JUMP
SET_JUMP	label	far
	org	5129h
	public	C45_LONGJUMP_10
C45_LONGJUMP_10	label	far
X0010	ends
X001F	segment at 001Fh
	org	0146h
	public	C0_TERMINATE_1F
C0_TERMINATE_1F	label	far
	org	0146h
	public	_C0_TERMINATE
_C0_TERMINATE	label	far
	org	014Fh
	public	C0_INT_DISPATCH_HANDLER_1F
C0_INT_DISPATCH_HANDLER_1F	label	far
	org	029Bh
	public	_abort_1F
_abort_1F	label	far
	org	02C9h
	public	LDIV@
LDIV@	label	far
	org	02D2h
	public	LMOD@
LMOD@	label	far
	org	03A9h
	public	LXMUL@
LXMUL@	label	far
	org	03E3h
	public	LXURSH@
LXURSH@	label	far
X001F	ends
X0020	segment at 0020h
	org	00C6h
	public	_REPORT_FATAL_20
_REPORT_FATAL_20	label	far
	org	010Dh
	public	_REPORT_ERROR_20
_REPORT_ERROR_20	label	far
	org	016Fh
	public	_REPORT_WARNING
_REPORT_WARNING	label	far
X0020	ends
X0028	segment at 0028h
	org	00F3h
	public	SAVE_MALLOC_POOL_MARK
SAVE_MALLOC_POOL_MARK	label	far
	org	00FEh
	public	RESTORE_MALLOC_POOL_MARK
RESTORE_MALLOC_POOL_MARK	label	far
	org	010Fh
	public	MALLOC_28
MALLOC_28	label	far
X0028	ends
X002F	segment at 002Fh
	org	0068h
	public	CTRL_C_HANDLER_ENTRY_2F
CTRL_C_HANDLER_ENTRY_2F	label	far
	org	009Fh
	public	EXIT_2F
EXIT_2F	label	far
	org	00D0h
	public	CTRL_BREAK_HANDLER_ENTRY
CTRL_BREAK_HANDLER_ENTRY	label	far
	org	013Ch
	public	COMPILER_MAIN_ENTRY
COMPILER_MAIN_ENTRY	label	far
	org	04D6h
	public	WRITE_STDOUT_STRING_2F
WRITE_STDOUT_STRING_2F	label	far
	org	04F8h
	public	PRINT_USAGE_AND_EXIT
PRINT_USAGE_AND_EXIT	label	far
	org	050Fh
	public	RTL_STRUPR_2F
RTL_STRUPR_2F	label	far
X002F	ends
X0030	segment at 0030h
	org	0004h
	public	CREATE_OUTPUT_FILE_30
CREATE_OUTPUT_FILE_30	label	far
	org	0053h
	public	BCC_OUTPUT_STRING_30
BCC_OUTPUT_STRING_30	label	far
	org	0074h
	public	OUTPUT_CHAR_30
OUTPUT_CHAR_30	label	far
	org	00C5h
	public	CLOSE_OUTPUT_FILE_30
CLOSE_OUTPUT_FILE_30	label	far
	org	0129h
	public	DISCARD_OUTPUT_FILE_30
DISCARD_OUTPUT_FILE_30	label	far
X0030	ends
X0038	segment at 0038h
	org	000Bh
	public	GENERATE_OPERATOR_38
GENERATE_OPERATOR_38	label	far
X0038	ends
X003F	segment at 003Fh
	org	1B83h
	public	SHRINK_HEAP_FULLY
SHRINK_HEAP_FULLY	label	far
	org	1B96h
	public	SHRINK_HEAP_TO
SHRINK_HEAP_TO	label	far
	org	1CF1h
	public	GROW_HEAP_TO
GROW_HEAP_TO	label	far
	org	1D7Bh
	public	POOL_INIT_3F
POOL_INIT_3F	label	far
	org	1E8Ah
	public	FREE_HANDLE_BLOCK
FREE_HANDLE_BLOCK	label	far
	org	1EFEh
	public	FREE_TAG_NODES_3F
FREE_TAG_NODES_3F	label	far
	org	2090h
	public	ALLOC_BANK5_NODE_3F
ALLOC_BANK5_NODE_3F	label	far
	org	2100h
	public	C31_SET_MEMORY_LIMIT_3F
C31_SET_MEMORY_LIMIT_3F	label	far
	org	22CBh
	public	LOCK_HEAP_NODE_3F
LOCK_HEAP_NODE_3F	label	far
	org	22FEh
	public	UNLOCK_HEAP_NODE_3F
UNLOCK_HEAP_NODE_3F	label	far
	org	25A2h
	public	CHANGE_HEAP_NODE_MODE_3F
CHANGE_HEAP_NODE_MODE_3F	label	far
	org	2A85h
	public	ADOPT_EXTERNAL_REGIONS_3F
ADOPT_EXTERNAL_REGIONS_3F	label	far
	org	2DEEh
	public	SET_DEFAULT_OWNER_TAG_3F
SET_DEFAULT_OWNER_TAG_3F	label	far
	org	2E02h
	public	GET_DEFAULT_OWNER_TAG_3F
GET_DEFAULT_OWNER_TAG_3F	label	far
	org	2EE9h
	public	INIT_HEAP_3F
INIT_HEAP_3F	label	far
	org	2F99h
	public	SHUTDOWN_HEAP_BANKS
SHUTDOWN_HEAP_BANKS	label	far
	org	2FDEh
	public	HEAP_SPACE_BELOW_LIMIT_3F
HEAP_SPACE_BELOW_LIMIT_3F	label	far
	org	3249h
	public	HANDLE_ITEM_POINTER_3F
HANDLE_ITEM_POINTER_3F	label	far
	org	40CEh
	public	INIT_EMS_BANK_3F
INIT_EMS_BANK_3F	label	far
	org	422Bh
	public	INIT_EXT_BANK
INIT_EXT_BANK	label	far
	org	425Eh
	public	DETECT_EMS
DETECT_EMS	label	far
	org	4314h
	public	ALLOCATE_EMS_PAGES
ALLOCATE_EMS_PAGES	label	far
	org	437Ch
	public	FREE_EMS_HANDLE
FREE_EMS_HANDLE	label	far
	org	47D8h
	public	HEAP_MODE_SET_BIT5
HEAP_MODE_SET_BIT5	label	far
	org	47E6h
	public	HEAP_MODE_SET_BIT13
HEAP_MODE_SET_BIT13	label	far
	org	47EDh
	public	FIX_HEAP_NODE_LOW
FIX_HEAP_NODE_LOW	label	far
	org	48FAh
	public	__OVRINIT
__OVRINIT	label	far
	org	4A3Fh
	public	OVR_TOGGLE_TRAP_3F
OVR_TOGGLE_TRAP_3F	label	far
	org	4A94h
	public	OVR_SHUTDOWN
OVR_SHUTDOWN	label	far
	org	4D9Fh
	public	OVR_LOAD_OVERLAY_FAR
OVR_LOAD_OVERLAY_FAR	label	far
	org	50B3h
	public	OVR_SEGMENT_TO_STUB
OVR_SEGMENT_TO_STUB	label	far
	org	5129h
	public	LONG_JUMP
LONG_JUMP	label	far
X003F	ends
X0040	segment at 0040h
	org	0006h
	public	ASM_ASSEMBLE_STATEMENT_40
ASM_ASSEMBLE_STATEMENT_40	label	far
X0040	ends
X0048	segment at 0048h
	org	0231h
	public	RTL_LDOUBLE_ADD_48
RTL_LDOUBLE_ADD_48	label	far
	org	024Bh
	public	RTL_LDOUBLE_SUB_48
RTL_LDOUBLE_SUB_48	label	far
	org	0265h
	public	RTL_LDOUBLE_MUL_48
RTL_LDOUBLE_MUL_48	label	far
	org	0450h
	public	RTL_LDOUBLE_DIV_48
RTL_LDOUBLE_DIV_48	label	far
X0048	ends
X004F	segment at 004Fh
	org	0006h
	public	OVR_ENSURE_IMAGE_LOADED_4F
OVR_ENSURE_IMAGE_LOADED_4F	label	far
X004F	ends
X0050	segment at 0050h
	org	0006h
	public	RTL_LDOUBLE_COMPARE_50
RTL_LDOUBLE_COMPARE_50	label	far
X0050	ends
X0058	segment at 0058h
	org	0008h
	public	RTL_LDOUBLE_ROUND_TO_FLOAT_58
RTL_LDOUBLE_ROUND_TO_FLOAT_58	label	far
	org	0062h
	public	RTL_LDOUBLE_TO_FLOAT_58
RTL_LDOUBLE_TO_FLOAT_58	label	far
	org	00D7h
	public	RTL_LDOUBLE_ROUND_TO_DOUBLE_58
RTL_LDOUBLE_ROUND_TO_DOUBLE_58	label	far
	org	012Dh
	public	RTL_LDOUBLE_TO_DOUBLE_58
RTL_LDOUBLE_TO_DOUBLE_58	label	far
X0058	ends
X005F	segment at 005Fh
	org	00C6h
	public	_REPORT_FATAL_5F
_REPORT_FATAL_5F	label	far
	org	010Dh
	public	_REPORT_ERROR_5F
_REPORT_ERROR_5F	label	far
X005F	ends
X0060	segment at 0060h
	org	010Fh
	public	RTL_LDOUBLE_TO_LONG_60
RTL_LDOUBLE_TO_LONG_60	label	far
	org	0143h
	public	RTL_LDOUBLE_TO_ULONG_60
RTL_LDOUBLE_TO_ULONG_60	label	far
	org	0171h
	public	RTL_LONG_TO_LDOUBLE_60
RTL_LONG_TO_LDOUBLE_60	label	far
	org	019Fh
	public	RTL_ULONG_TO_LDOUBLE_60
RTL_ULONG_TO_LDOUBLE_60	label	far
X0060	ends
X006F	segment at 006Fh
	org	000Fh
	public	INIT_MEMORY_MANAGER
INIT_MEMORY_MANAGER	label	far
	org	008Bh
	public	INIT_EMS_EXT_BANKS
INIT_EMS_EXT_BANKS	label	far
	org	00C9h
	public	SHRINK_MEMORY_FOR_EXEC
SHRINK_MEMORY_FOR_EXEC	label	far
	org	00D7h
	public	RESTORE_MEMORY_AFTER_EXEC
RESTORE_MEMORY_AFTER_EXEC	label	far
	org	012Eh
	public	_OUT_OF_MEMORY_HANDLER
_OUT_OF_MEMORY_HANDLER	label	far
X006F	ends
X0070	segment at 0070h
	org	000Ah
	public	RTL_SCAN_LDOUBLE_70
RTL_SCAN_LDOUBLE_70	label	far
X0070	ends
X0078	segment at 0078h
	org	000Bh
	public	RTL_ATOL_78
RTL_ATOL_78	label	far
X0078	ends
X007F	segment at 007Fh
	org	0074h
	public	OUTPUT_CHAR_7F
OUTPUT_CHAR_7F	label	far
	org	0129h
	public	DISCARD_OUTPUT_FILE_7F
DISCARD_OUTPUT_FILE_7F	label	far
X007F	ends
X0080	segment at 0080h
	org	0005h
	public	ADD_TRAILING_BACKSLASH_80
ADD_TRAILING_BACKSLASH_80	label	far
X0080	ends
X0088	segment at 0088h
	org	0001h
	public	DOS_CALL_AH_88
DOS_CALL_AH_88	label	far
X0088	ends
X0098	segment at 0098h
	org	003Bh
	public	FNSPLIT_98
FNSPLIT_98	label	far
	org	0204h
	public	FNMERGE_98
FNMERGE_98	label	far
X0098	ends
X00A0	segment at 00A0h
	org	0009h
	public	BCC_BINARY_SEARCH_A0
BCC_BINARY_SEARCH_A0	label	far
X00A0	ends
X00AF	segment at 00AFh
	org	000Dh
	public	RTL_LDOUBLE_UNPACK_AF
RTL_LDOUBLE_UNPACK_AF	label	far
	org	0231h
	public	RTL_LDOUBLE_ADD_AF
RTL_LDOUBLE_ADD_AF	label	far
	org	024Bh
	public	RTL_LDOUBLE_SUB_AF
RTL_LDOUBLE_SUB_AF	label	far
	org	0265h
	public	RTL_LDOUBLE_MUL_AF
RTL_LDOUBLE_MUL_AF	label	far
	org	0450h
	public	RTL_LDOUBLE_DIV_AF
RTL_LDOUBLE_DIV_AF	label	far
X00AF	ends
X00B0	segment at 00B0h
	org	0006h
	public	RTL_CLOSE_B0
RTL_CLOSE_B0	label	far
X00B0	ends
X00B8	segment at 00B8h
	org	0004h
	public	RTL_CREAT_B8
RTL_CREAT_B8	label	far
X00B8	ends
X00D0	segment at 00D0h
	org	0004h
	public	FINDFIRST_D0
FINDFIRST_D0	label	far
	org	0035h
	public	FINDNEXT_D0
FINDNEXT_D0	label	far
X00D0	ends
X00DF	segment at 00DFh
	org	0008h
	public	RTL_INT64_TO_LDOUBLE_DF
RTL_INT64_TO_LDOUBLE_DF	label	far
	org	019Fh
	public	RTL_ULONG_TO_LDOUBLE_DF
RTL_ULONG_TO_LDOUBLE_DF	label	far
X00DF	ends
X00EF	segment at 00EFh
	org	000Eh
	public	RTL_LDOUBLE_SCALE_POW10_EF
RTL_LDOUBLE_SCALE_POW10_EF	label	far
X00EF	ends
X00F0	segment at 00F0h
	org	0000h
	public	RTL_LSEEK_F0
RTL_LSEEK_F0	label	far
X00F0	ends
X00F8	segment at 00F8h
	org	0003h
	public	RTL_OPEN_F8
RTL_OPEN_F8	label	far
X00F8	ends
X0100	segment at 0100h
	org	0002h
	public	RTL_READ_100
RTL_READ_100	label	far
X0100	ends
X0108	segment at 0108h
	org	0031h
	public	STRING_FIND_CHAR_108
STRING_FIND_CHAR_108	label	far
X0108	ends
X010F	segment at 010Fh
	org	000Bh
	public	RTL_ATOL_10F
RTL_ATOL_10F	label	far
X010F	ends
X0110	segment at 0110h
	org	0009h
	public	COMPARE_NAME_110
COMPARE_NAME_110	label	far
X0110	ends
X0118	segment at 0118h
	org	000Ah
	public	STRING_COMPARE_118
STRING_COMPARE_118	label	far
X0118	ends
X0120	segment at 0120h
	org	0004h
	public	STRING_LENGTH_120
STRING_LENGTH_120	label	far
X0120	ends
X0128	segment at 0128h
	org	000Fh
	public	TOLOWER_128
TOLOWER_128	label	far
	org	0033h
	public	RTL_TOUPPER_128
RTL_TOUPPER_128	label	far
X0128	ends
X0130	segment at 0130h
	org	0007h
	public	DELETE_FILE_130
DELETE_FILE_130	label	far
X0130	ends
X0138	segment at 0138h
	org	000Dh
	public	RTL_WRITE_138
RTL_WRITE_138	label	far
X0138	ends
X013F	segment at 013Fh
	org	000Dh
	public	RTL_DOS_CALL_PTR_13F
RTL_DOS_CALL_PTR_13F	label	far
X013F	ends
X0140	segment at 0140h
	org	000Dh
	public	_RTL_DPRINTF_140
_RTL_DPRINTF_140	label	far
X0140	ends
X0148	segment at 0148h
	org	00CEh
	public	RTL_ITOA10_148
RTL_ITOA10_148	label	far
X0148	ends
X0150	segment at 0150h
	org	0005h
	public	RTL_MEMSET_150
RTL_MEMSET_150	label	far
X0150	ends
X0160	segment at 0160h
	org	0004h
	public	STRING_COPY_160
STRING_COPY_160	label	far
	org	002Fh
	public	RTL_STRNCPY_160
RTL_STRNCPY_160	label	far
X0160	ends
X0168	segment at 0168h
	org	0003h
	public	RTL_MEMMOVE_168
RTL_MEMMOVE_168	label	far
X0168	ends
X016F	segment at 016Fh
	org	000Ch
	public	__chmod_16F
__chmod_16F	label	far
X016F	ends
X0170	segment at 0170h
	org	0008h
	public	STRING_APPEND_170
STRING_APPEND_170	label	far
X0170	ends
X017F	segment at 017Fh
	org	0006h
	public	RTL_CLOSE_17F
RTL_CLOSE_17F	label	far
X017F	ends
X018F	segment at 018Fh
	org	0004h
	public	RTL_CREAT_18F
RTL_CREAT_18F	label	far
X018F	ends
X01AF	segment at 01AFh
	org	0003h
	public	RTL_EXEC_1AF
RTL_EXEC_1AF	label	far
X01AF	ends
X01C0	segment at 01C0h
	org	0020h
	public	OV@DECLARE_VARIABLE
OV@DECLARE_VARIABLE	label	far
	org	0025h
	public	OV@DECLARE_FUNCTION
OV@DECLARE_FUNCTION	label	far
	org	002Ah
	public	OV@SET_FUNCTION_SYMBOL_TYPE
OV@SET_FUNCTION_SYMBOL_TYPE	label	far
	org	002Fh
	public	OV@PARSE_EXTERNAL_DECLARATIONS
OV@PARSE_EXTERNAL_DECLARATIONS	label	far
	org	0034h
	public	OV@PARSE_DECL_INITIALIZER
OV@PARSE_DECL_INITIALIZER	label	far
	org	0039h
	public	OV@MERGE_FUNCTION_DECLARATION
OV@MERGE_FUNCTION_DECLARATION	label	far
	org	003Eh
	public	OV@DECLARE_TYPEDEF
OV@DECLARE_TYPEDEF	label	far
X01C0	ends
X01CF	segment at 01CFh
	org	000Eh
	public	RTL_GETDATE_1CF
RTL_GETDATE_1CF	label	far
	org	0023h
	public	OV@RTL_GETTIME
OV@RTL_GETTIME	label	far
X01CF	ends
X01D0	segment at 01D0h
	org	0020h
	public	OV@FINISH_FUNCTION_STATE
OV@FINISH_FUNCTION_STATE	label	far
	org	0025h
	public	OV@SET_STREAM
OV@SET_STREAM	label	far
	org	002Ah
	public	OV@APPEND_EXPRESSION_BLOCK
OV@APPEND_EXPRESSION_BLOCK	label	far
	org	002Fh
	public	OV@MAKE_EXPRESSION_BLOCK
OV@MAKE_EXPRESSION_BLOCK	label	far
	org	0034h
	public	OV@APPEND_SCOPE_EXIT_BLOCK
OV@APPEND_SCOPE_EXIT_BLOCK	label	far
	org	0039h
	public	OV@START_FUNCTION_STATE
OV@START_FUNCTION_STATE	label	far
	org	003Eh
	public	OV@SPLICE_STATEMENT_CHAIN
OV@SPLICE_STATEMENT_CHAIN	label	far
	org	0043h
	public	OV@APPEND_SCOPE_ENTER_BLOCK
OV@APPEND_SCOPE_ENTER_BLOCK	label	far
	org	0048h
	public	OV@REGISTER_SYMBOL_VARIABLE
OV@REGISTER_SYMBOL_VARIABLE	label	far
	org	004Dh
	public	OV@EMIT_ZERO_BYTES
OV@EMIT_ZERO_BYTES	label	far
	org	0052h
	public	OV@APPEND_BLOCK_IF_NONZERO
OV@APPEND_BLOCK_IF_NONZERO	label	far
	org	0057h
	public	OV@NEW_LABEL_IF_ENABLED
OV@NEW_LABEL_IF_ENABLED	label	far
	org	005Ch
	public	OV@SET_SWITCH_INFO_IF_ENABLED
OV@SET_SWITCH_INFO_IF_ENABLED	label	far
	org	0061h
	public	OV@APPEND_SWITCH_BLOCK
OV@APPEND_SWITCH_BLOCK	label	far
	org	0066h
	public	OV@APPEND_JUMP_BLOCK
OV@APPEND_JUMP_BLOCK	label	far
	org	006Bh
	public	OV@EMIT_CONST_INIT_VALUE
OV@EMIT_CONST_INIT_VALUE	label	far
	org	0070h
	public	OV@APPEND_JUMP_IF_FALSE_BLOCK
OV@APPEND_JUMP_IF_FALSE_BLOCK	label	far
	org	0075h
	public	OV@APPEND_JUMP_IF_TRUE_BLOCK
OV@APPEND_JUMP_IF_TRUE_BLOCK	label	far
	org	007Ah
	public	OV@MAKE_JUMP_IF_TRUE_BLOCK
OV@MAKE_JUMP_IF_TRUE_BLOCK	label	far
	org	007Fh
	public	OV@EMIT_BYTE_IF_ENABLED
OV@EMIT_BYTE_IF_ENABLED	label	far
	org	0084h
	public	OV@APPEND_RETURN_JUMP_BLOCK
OV@APPEND_RETURN_JUMP_BLOCK	label	far
	org	0089h
	public	OV@SELECT_SYMBOL_STREAM
OV@SELECT_SYMBOL_STREAM	label	far
	org	008Eh
	public	OV@MAKE_RETURN_JUMP_BLOCK
OV@MAKE_RETURN_JUMP_BLOCK	label	far
	org	0093h
	public	OV@APPEND_ANALYZED_EXPRESSION
OV@APPEND_ANALYZED_EXPRESSION	label	far
	org	0098h
	public	OV@APPEND_BLOCK_AND_MARK
OV@APPEND_BLOCK_AND_MARK	label	far
X01D0	ends
X01D8	segment at 01D8h
	org	0020h
	public	OV@ANALYZE_AND_DECAY
OV@ANALYZE_AND_DECAY	label	far
	org	0025h
	public	OV@RESOLVE_SYMBOL_REFERENCE
OV@RESOLVE_SYMBOL_REFERENCE	label	far
	org	002Ah
	public	OV@ANALYZE_EXPRESSION
OV@ANALYZE_EXPRESSION	label	far
X01D8	ends
X01DF	segment at 01DFh
	org	0008h
	public	RTL_GETENV_1DF
RTL_GETENV_1DF	label	far
X01DF	ends
X01E0	segment at 01E0h
	org	0020h
	public	OV@CHECK_LOGICAL_OP
OV@CHECK_LOGICAL_OP	label	far
	org	0025h
	public	OV@CHECK_RETURN_VALUE
OV@CHECK_RETURN_VALUE	label	far
	org	002Ah
	public	OV@CHECK_COMPARISON
OV@CHECK_COMPARISON	label	far
	org	002Fh
	public	OV@CHECK_ADDITION
OV@CHECK_ADDITION	label	far
	org	0034h
	public	OV@CHECK_ASSIGNMENT
OV@CHECK_ASSIGNMENT	label	far
	org	0039h
	public	OV@CHECK_COMPOUND_ASSIGNMENT
OV@CHECK_COMPOUND_ASSIGNMENT	label	far
	org	003Eh
	public	OV@CHECK_SUBTRACTION
OV@CHECK_SUBTRACTION	label	far
	org	0043h
	public	OV@CHECK_INITIALIZATION
OV@CHECK_INITIALIZATION	label	far
	org	0048h
	public	OV@CHECK_MULTIPLICATIVE_OP
OV@CHECK_MULTIPLICATIVE_OP	label	far
	org	004Dh
	public	OV@CHECK_DOT_MEMBER
OV@CHECK_DOT_MEMBER	label	far
	org	0052h
	public	OV@ELIDE_COPY_ASSIGN
OV@ELIDE_COPY_ASSIGN	label	far
	org	0057h
	public	OV@CHECK_INTEGRAL_OP
OV@CHECK_INTEGRAL_OP	label	far
	org	005Ch
	public	OV@CHECK_SUBSCRIPT
OV@CHECK_SUBSCRIPT	label	far
	org	0061h
	public	OV@ANALYZE_COMMA_EXPR
OV@ANALYZE_COMMA_EXPR	label	far
	org	0066h
	public	OV@CHECK_POINTER_INDIRECTION
OV@CHECK_POINTER_INDIRECTION	label	far
X01E0	ends
X01E8	segment at 01E8h
	org	0020h
	public	OV@CHECK_CALL_ARGUMENTS
OV@CHECK_CALL_ARGUMENTS	label	far
	org	0025h
	public	OV@ANALYZE_CALL
OV@ANALYZE_CALL	label	far
	org	002Ah
	public	OV@REPORT_ARGUMENT_MISMATCH
OV@REPORT_ARGUMENT_MISMATCH	label	far
X01E8	ends
X01EF	segment at 01EFh
	org	000Bh
	public	RTL_GETVECT_1EF
RTL_GETVECT_1EF	label	far
	org	001Dh
	public	RTL_SETVECT_1EF
RTL_SETVECT_1EF	label	far
X01EF	ends
X01F0	segment at 01F0h
	org	0020h
	public	OV@BUILD_UNARY_ARITH
OV@BUILD_UNARY_ARITH	label	far
	org	0025h
	public	OV@BUILD_ADDRESS_OF
OV@BUILD_ADDRESS_OF	label	far
	org	002Ah
	public	OV@BUILD_DEREF
OV@BUILD_DEREF	label	far
	org	002Fh
	public	OV@BUILD_LOGICAL_NOT
OV@BUILD_LOGICAL_NOT	label	far
	org	0034h
	public	OV@BUILD_COMPLEMENT
OV@BUILD_COMPLEMENT	label	far
	org	0039h
	public	OV@BUILD_INCDEC
OV@BUILD_INCDEC	label	far
X01F0	ends
X01F8	segment at 01F8h
	org	0020h
	public	OV@CONVERT_EXPR_TO_TYPE
OV@CONVERT_EXPR_TO_TYPE	label	far
	org	0025h
	public	OV@CHECK_CAST
OV@CHECK_CAST	label	far
	org	002Ah
	public	OV@MAKE_ADDRESS_OF
OV@MAKE_ADDRESS_OF	label	far
	org	002Fh
	public	OV@USUAL_ARITHMETIC_CONVERSIONS
OV@USUAL_ARITHMETIC_CONVERSIONS	label	far
	org	0034h
	public	OV@IS_MODIFIABLE_NODE
OV@IS_MODIFIABLE_NODE	label	far
	org	0039h
	public	OV@IS_BIT_FIELD_NODE
OV@IS_BIT_FIELD_NODE	label	far
	org	003Eh
	public	OV@MAKE_DEREFERENCE
OV@MAKE_DEREFERENCE	label	far
	org	0043h
	public	OV@BALANCE_BINARY_OPERANDS
OV@BALANCE_BINARY_OPERANDS	label	far
	org	0048h
	public	OV@CONVERT_TO_RVALUE
OV@CONVERT_TO_RVALUE	label	far
	org	004Dh
	public	OV@APPLY_BASED_POINTER
OV@APPLY_BASED_POINTER	label	far
	org	0052h
	public	OV@DECAY_TO_POINTER
OV@DECAY_TO_POINTER	label	far
	org	0057h
	public	OV@ENUM_UNDERLYING_TYPE
OV@ENUM_UNDERLYING_TYPE	label	far
	org	005Ch
	public	OV@NODE_ENUM_TO_INT
OV@NODE_ENUM_TO_INT	label	far
	org	0061h
	public	OV@MAKE_DEREF_NODE
OV@MAKE_DEREF_NODE	label	far
X01F8	ends
X0200	segment at 0200h
	org	0020h
	public	OV@RELEASE_SCOPE_OBJECTS
OV@RELEASE_SCOPE_OBJECTS	label	far
	org	0025h
	public	OV@PARSE_STATEMENT_LIST
OV@PARSE_STATEMENT_LIST	label	far
	org	002Ah
	public	OV@CHECK_UNDEFINED_LABELS
OV@CHECK_UNDEFINED_LABELS	label	far
	org	002Fh
	public	OV@PARSE_DECLARATION
OV@PARSE_DECLARATION	label	far
	org	0034h
	public	OV@PARSE_FUNCTION_BODY
OV@PARSE_FUNCTION_BODY	label	far
X0200	ends
X0208	segment at 0208h
	org	0020h
	public	OV@INIT_PARSER
OV@INIT_PARSER	label	far
X0208	ends
X0210	segment at 0210h
	org	0020h
	public	OV@TYPES_COMPATIBLE
OV@TYPES_COMPATIBLE	label	far
	org	0025h
	public	OV@MAKE_POINTER_TYPE
OV@MAKE_POINTER_TYPE	label	far
	org	002Fh
	public	OV@TYPE_SIZE
OV@TYPE_SIZE	label	far
X0210	ends
X0218	segment at 0218h
	org	0020h
	public	OV@PARSE_MEMBER_INITIALIZERS
OV@PARSE_MEMBER_INITIALIZERS	label	far
	org	0025h
	public	OV@COMPILE_CONSTRUCTOR
OV@COMPILE_CONSTRUCTOR	label	far
	org	002Ah
	public	OV@COMPILE_DESTRUCTOR
OV@COMPILE_DESTRUCTOR	label	far
X0218	ends
X0220	segment at 0220h
	org	0020h
	public	OV@DECLARE_IMPLICIT_MEMBERS
OV@DECLARE_IMPLICIT_MEMBERS	label	far
X0220	ends
X0228	segment at 0228h
	org	0020h
	public	OV@FLUSH_PENDING_INITIALIZERS
OV@FLUSH_PENDING_INITIALIZERS	label	far
	org	0025h
	public	OV@PROCESS_DEFERRED_DECLS
OV@PROCESS_DEFERRED_DECLS	label	far
X0228	ends
X0230	segment at 0230h
	org	0020h
	public	OV@MANGLE_MEMBER_NAME
OV@MANGLE_MEMBER_NAME	label	far
	org	0025h
	public	OV@APPEND_DECIMAL
OV@APPEND_DECIMAL	label	far
	org	002Ah
	public	OV@MANGLE_SYMBOL_NAME
OV@MANGLE_SYMBOL_NAME	label	far
X0230	ends
X0238	segment at 0238h
	org	0020h
	public	OV@BCC_MEMBER_LOOKUP
OV@BCC_MEMBER_LOOKUP	label	far
	org	0025h
	public	OV@BUILD_VBASE_ADDRESS
OV@BUILD_VBASE_ADDRESS	label	far
	org	002Ah
	public	OV@COPY_PARAM_QUALIFIERS
OV@COPY_PARAM_QUALIFIERS	label	far
	org	002Fh
	public	OV@BUILD_BASE_INITS
OV@BUILD_BASE_INITS	label	far
	org	0034h
	public	OV@BUILD_DESTRUCTOR_BODY
OV@BUILD_DESTRUCTOR_BODY	label	far
	org	0039h
	public	OV@ALLOC_INIT_ENTRY
OV@ALLOC_INIT_ENTRY	label	far
	org	003Eh
	public	OV@FIND_COPY_CTOR
OV@FIND_COPY_CTOR	label	far
	org	0043h
	public	OV@BUILD_VBASE_INITS
OV@BUILD_VBASE_INITS	label	far
	org	0048h
	public	OV@SAME_SIGNATURE
OV@SAME_SIGNATURE	label	far
	org	004Dh
	public	OV@DESTRUCTOR_CALL_FLAGS
OV@DESTRUCTOR_CALL_FLAGS	label	far
	org	0052h
	public	OV@QUEUE_DEFERRED_SYMBOL
OV@QUEUE_DEFERRED_SYMBOL	label	far
	org	0057h
	public	OV@BUILD_DESTRUCTOR_CALL
OV@BUILD_DESTRUCTOR_CALL	label	far
	org	005Ch
	public	OV@BUILD_CONSTRUCTOR_CALL
OV@BUILD_CONSTRUCTOR_CALL	label	far
	org	0061h
	public	OV@BUILD_TEMP_DESTRUCTORS
OV@BUILD_TEMP_DESTRUCTORS	label	far
	org	0066h
	public	OV@IS_UNIQUE_BASE
OV@IS_UNIQUE_BASE	label	far
	org	0070h
	public	OV@FIND_COPY_ASSIGN
OV@FIND_COPY_ASSIGN	label	far
	org	0075h
	public	OV@COPY_MEMBER_RECORD
OV@COPY_MEMBER_RECORD	label	far
	org	007Ah
	public	OV@BUILD_THIS_ALLOC_IF_NULL
OV@BUILD_THIS_ALLOC_IF_NULL	label	far
	org	007Fh
	public	OV@LIST_CONTAINS_VALUE
OV@LIST_CONTAINS_VALUE	label	far
	org	0084h
	public	OV@REGISTER_TEMP_DESTRUCTOR
OV@REGISTER_TEMP_DESTRUCTOR	label	far
	org	0089h
	public	OV@BCC_TYPE_PRED
OV@BCC_TYPE_PRED	label	far
	org	008Eh
	public	OV@ADD_THIS_PARAMETER
OV@ADD_THIS_PARAMETER	label	far
	org	0093h
	public	OV@BUILD_THIS_ALLOCATION
OV@BUILD_THIS_ALLOCATION	label	far
	org	0098h
	public	OV@BUILD_SPECIAL_MEMBER_CALL
OV@BUILD_SPECIAL_MEMBER_CALL	label	far
	org	009Dh
	public	OV@FIND_DEFAULT_CTOR
OV@FIND_DEFAULT_CTOR	label	far
	org	00A2h
	public	OV@IS_BASE_CLASS
OV@IS_BASE_CLASS	label	far
	org	00A7h
	public	OV@IS_UNIQUE_NONVIRTUAL_BASE
OV@IS_UNIQUE_NONVIRTUAL_BASE	label	far
	org	00B6h
	public	OV@BUILD_BASE_ADDRESS
OV@BUILD_BASE_ADDRESS	label	far
	org	00BBh
	public	OV@BUILD_THIS_NODE
OV@BUILD_THIS_NODE	label	far
	org	00C0h
	public	OV@BUILD_INIT_CALL
OV@BUILD_INIT_CALL	label	far
	org	00C5h
	public	OV@BUILD_MEMBER_INITS
OV@BUILD_MEMBER_INITS	label	far
	org	00CAh
	public	OV@COLLECT_VBASES
OV@COLLECT_VBASES	label	far
	org	00CFh
	public	OV@CREATE_PARAM_RECORD
OV@CREATE_PARAM_RECORD	label	far
	org	00D4h
	public	OV@ADD_HIDDEN_PARAMETER
OV@ADD_HIDDEN_PARAMETER	label	far
	org	00D9h
	public	OV@ADD_UNIQUE_PARAM
OV@ADD_UNIQUE_PARAM	label	far
	org	00DEh
	public	OV@FREE_PARAM_ITEM
OV@FREE_PARAM_ITEM	label	far
	org	00E3h
	public	OV@CANNOT_CONVERT_TYPES
OV@CANNOT_CONVERT_TYPES	label	far
	org	00E8h
	public	OV@ALLOC_TEMP_ENTRY
OV@ALLOC_TEMP_ENTRY	label	far
	org	00EDh
	public	OV@BUILD_VPTR_INITS
OV@BUILD_VPTR_INITS	label	far
	org	00F2h
	public	OV@FREE_TEMP_ENTRY
OV@FREE_TEMP_ENTRY	label	far
X0238	ends
X0240	segment at 0240h
	org	0020h
	public	OV@PARSE_FUNCTION_DECLARATOR
OV@PARSE_FUNCTION_DECLARATOR	label	far
	org	0025h
	public	OV@PARSE_POINTER_DECLARATOR
OV@PARSE_POINTER_DECLARATOR	label	far
	org	002Ah
	public	OV@STRIP_CV_QUALIFIERS
OV@STRIP_CV_QUALIFIERS	label	far
	org	002Fh
	public	OV@NEW_RECORD_TYPE
OV@NEW_RECORD_TYPE	label	far
	org	0034h
	public	OV@PARSE_DECL_SPECIFIERS
OV@PARSE_DECL_SPECIFIERS	label	far
	org	0039h
	public	OV@ADD_CV_QUALIFIERS
OV@ADD_CV_QUALIFIERS	label	far
	org	003Eh
	public	OV@PARSE_DECLARATOR
OV@PARSE_DECLARATOR	label	far
	org	0043h
	public	OV@PARSE_TYPE_MODIFIERS
OV@PARSE_TYPE_MODIFIERS	label	far
X0240	ends
X0248	segment at 0248h
	org	0020h
	public	OV@DEFINE_HUGE_DATA_SEGMENTS
OV@DEFINE_HUGE_DATA_SEGMENTS	label	far
	org	0025h
	public	OV@EMIT_HUGE_DATA
OV@EMIT_HUGE_DATA	label	far
	org	002Ah
	public	OV@NEXT_DATA_BANK
OV@NEXT_DATA_BANK	label	far
	org	002Fh
	public	OV@EMIT_DATA_SPANS
OV@EMIT_DATA_SPANS	label	far
	org	0034h
	public	OV@BEGIN_ARRAY_DATA
OV@BEGIN_ARRAY_DATA	label	far
X0248	ends
X0250	segment at 0250h
	org	0020h
	public	OV@TRY_BINARY_OPERATOR_CALL
OV@TRY_BINARY_OPERATOR_CALL	label	far
	org	002Ah
	public	OV@CONVERT_ARGUMENT
OV@CONVERT_ARGUMENT	label	far
	org	002Fh
	public	OV@PREPARE_CALL
OV@PREPARE_CALL	label	far
	org	0034h
	public	OV@LOWER_VIRTUAL_CALL
OV@LOWER_VIRTUAL_CALL	label	far
	org	0039h
	public	OV@TRY_UNARY_OPERATOR_CALL
OV@TRY_UNARY_OPERATOR_CALL	label	far
	org	003Eh
	public	OV@DEFAULT_ARGUMENT
OV@DEFAULT_ARGUMENT	label	far
X0250	ends
X0258	segment at 0258h
	org	0020h
	public	OV@PARSE_NEW_EXPRESSION
OV@PARSE_NEW_EXPRESSION	label	far
	org	0025h
	public	OV@PARSE_TYPE_CONSTRUCTOR_CALL
OV@PARSE_TYPE_CONSTRUCTOR_CALL	label	far
	org	002Ah
	public	OV@PARSE_QUALIFIED_NAME
OV@PARSE_QUALIFIED_NAME	label	far
	org	002Fh
	public	OV@PARSE_MEMBER_SELECTOR
OV@PARSE_MEMBER_SELECTOR	label	far
X0258	ends
X025F	segment at 025Fh
	org	0004h
	public	STRING_LENGTH_25F
STRING_LENGTH_25F	label	far
X025F	ends
X0260	segment at 0260h
	org	0020h
	public	OV@ANALYZE_TEMP_OBJECT_NODE
OV@ANALYZE_TEMP_OBJECT_NODE	label	far
	org	0025h
	public	OV@CONVERT_CLASS_TO_INTEGRAL
OV@CONVERT_CLASS_TO_INTEGRAL	label	far
	org	002Ah
	public	OV@CONVERT_CLASS_TO_SCALAR
OV@CONVERT_CLASS_TO_SCALAR	label	far
	org	002Fh
	public	OV@CAST_EXPRESSION
OV@CAST_EXPRESSION	label	far
	org	0034h
	public	OV@RESOLVE_SYMBOL_NODE
OV@RESOLVE_SYMBOL_NODE	label	far
X0260	ends
X0268	segment at 0268h
	org	0020h
	public	OV@CHECK_CPP_ASSIGNMENT
OV@CHECK_CPP_ASSIGNMENT	label	far
	org	0025h
	public	OV@ANALYZE_NEW_EXPRESSION
OV@ANALYZE_NEW_EXPRESSION	label	far
	org	002Ah
	public	OV@ANALYZE_DELETE_EXPRESSION
OV@ANALYZE_DELETE_EXPRESSION	label	far
	org	002Fh
	public	OV@COMPARE_MEMBER_POINTERS
OV@COMPARE_MEMBER_POINTERS	label	far
	org	0034h
	public	OV@CHECK_CPP_INITIALIZATION
OV@CHECK_CPP_INITIALIZATION	label	far
	org	0039h
	public	OV@ANALYZE_MEMBER_SELECT
OV@ANALYZE_MEMBER_SELECT	label	far
	org	003Eh
	public	OV@CHECK_CPP_RETURN_VALUE
OV@CHECK_CPP_RETURN_VALUE	label	far
	org	0043h
	public	OV@ANALYZE_DOT_STAR
OV@ANALYZE_DOT_STAR	label	far
X0268	ends
X026F	segment at 026Fh
	org	000Fh
	public	TOLOWER_26F
TOLOWER_26F	label	far
	org	0033h
	public	OV@RTL_TOUPPER
OV@RTL_TOUPPER	label	far
X026F	ends
X0270	segment at 0270h
	org	0020h
	public	OV@CHECK_FILE_SYMBOLS
OV@CHECK_FILE_SYMBOLS	label	far
X0270	ends
X0278	segment at 0278h
	org	0020h
	public	OV@MAKE_MEMBER_POINTER
OV@MAKE_MEMBER_POINTER	label	far
	org	0025h
	public	OV@MAKE_INITIALIZED_TEMP
OV@MAKE_INITIALIZED_TEMP	label	far
X0278	ends
X027F	segment at 027Fh
	org	0007h
	public	DELETE_FILE_27F
DELETE_FILE_27F	label	far
X027F	ends
X0288	segment at 0288h
	org	0020h
	public	OV@SKIP_TO_SYNC_TOKEN
OV@SKIP_TO_SYNC_TOKEN	label	far
	org	0025h
	public	OV@SKIP_BRACE_GROUP
OV@SKIP_BRACE_GROUP	label	far
	org	002Ah
	public	OV@NAME_TEXT_COPY
OV@NAME_TEXT_COPY	label	far
	org	002Fh
	public	OV@REPORT_NAME_DIAGNOSTIC
OV@REPORT_NAME_DIAGNOSTIC	label	far
	org	0034h
	public	OV@REPORT_TOKEN_DIAGNOSTIC
OV@REPORT_TOKEN_DIAGNOSTIC	label	far
	org	0039h
	public	OV@REPORT_CURRENT_TOKEN
OV@REPORT_CURRENT_TOKEN	label	far
	org	003Eh
	public	OV@REPORT_DIAGNOSTIC
OV@REPORT_DIAGNOSTIC	label	far
	org	0043h
	public	OV@REPORT_DIAGNOSTIC_LINE
OV@REPORT_DIAGNOSTIC_LINE	label	far
	org	0048h
	public	OV@MEMBER_NAME_TEXT
OV@MEMBER_NAME_TEXT	label	far
	org	004Dh
	public	OV@SYMBOL_NAME_TEXT
OV@SYMBOL_NAME_TEXT	label	far
	org	0052h
	public	OV@REPORT_DIAGNOSTIC_AT
OV@REPORT_DIAGNOSTIC_AT	label	far
X0288	ends
X028F	segment at 028Fh
	org	000Dh
	public	RTL_WRITE_28F
RTL_WRITE_28F	label	far
X028F	ends
X0290	segment at 0290h
	org	0020h
	public	OV@COMPILE_INLINE_BODY
OV@COMPILE_INLINE_BODY	label	far
	org	0025h
	public	OV@RECORD_INLINE_BODY
OV@RECORD_INLINE_BODY	label	far
X0290	ends
X0298	segment at 0298h
	org	0020h
	public	OV@BEGIN_FUNCTION_BODY
OV@BEGIN_FUNCTION_BODY	label	far
	org	0025h
	public	OV@END_FUNCTION_BODY
OV@END_FUNCTION_BODY	label	far
	org	002Ah
	public	OV@DECLARE_PARAMETERS
OV@DECLARE_PARAMETERS	label	far
	org	002Fh
	public	OV@DECLARE_HIDDEN_RETURN_PARAM
OV@DECLARE_HIDDEN_RETURN_PARAM	label	far
	org	0034h
	public	OV@COMPILE_FUNCTION_DEFINITION
OV@COMPILE_FUNCTION_DEFINITION	label	far
X0298	ends
X029F	segment at 029Fh
	org	000Dh
	public	_RTL_DPRINTF_29F
_RTL_DPRINTF_29F	label	far
	org	0033h
	public	OV@RTL_DVPRINTF
OV@RTL_DVPRINTF	label	far
X029F	ends
X02A0	segment at 02A0h
	org	0020h
	public	OV@STREAM_GET_TOKEN
OV@STREAM_GET_TOKEN	label	far
	org	0025h
	public	OV@READ_STREAM_CHAR
OV@READ_STREAM_CHAR	label	far
	org	002Ah
	public	OV@BCC_PARSE_PUSH
OV@BCC_PARSE_PUSH	label	far
	org	002Fh
	public	OV@STREAM_COPY_STATE
OV@STREAM_COPY_STATE	label	far
	org	0034h
	public	OV@BCC_PARSE_POP
OV@BCC_PARSE_POP	label	far
	org	0039h
	public	OV@STREAM_PUT_END
OV@STREAM_PUT_END	label	far
	org	003Eh
	public	OV@STREAM_CREATE
OV@STREAM_CREATE	label	far
	org	0043h
	public	OV@BCC_PARSE_BEGIN
OV@BCC_PARSE_BEGIN	label	far
	org	0048h
	public	OV@STREAM_PATCH_LITERAL
OV@STREAM_PATCH_LITERAL	label	far
	org	004Dh
	public	OV@STREAM_PUT_TOKEN
OV@STREAM_PUT_TOKEN	label	far
	org	0052h
	public	OV@STREAM_TELL
OV@STREAM_TELL	label	far
	org	0057h
	public	OV@STREAM_SEEK
OV@STREAM_SEEK	label	far
X02A0	ends
X02A8	segment at 02A8h
	org	0020h
	public	OV@PARSE_CONST_INITIALIZER
OV@PARSE_CONST_INITIALIZER	label	far
	org	0025h
	public	OV@INIT_CLASS_OBJECT
OV@INIT_CLASS_OBJECT	label	far
	org	002Ah
	public	OV@PARSE_OBJECT_INIT
OV@PARSE_OBJECT_INIT	label	far
	org	0034h
	public	OV@QUEUE_INIT_EXPR
OV@QUEUE_INIT_EXPR	label	far
	org	0039h
	public	OV@CONSTRUCT_ARRAY_ELEMENTS
OV@CONSTRUCT_ARRAY_ELEMENTS	label	far
	org	003Eh
	public	OV@INIT_REFERENCE
OV@INIT_REFERENCE	label	far
X02A8	ends
X02B0	segment at 02B0h
	org	0020h
	public	OV@IS_PAREN_TYPE_NAME
OV@IS_PAREN_TYPE_NAME	label	far
	org	0025h
	public	OV@SCAN_TYPE_SPECIFIERS
OV@SCAN_TYPE_SPECIFIERS	label	far
	org	002Fh
	public	OV@SCAN_DECLARATOR
OV@SCAN_DECLARATOR	label	far
	org	0034h
	public	OV@BCC_PARSE_QUERY
OV@BCC_PARSE_QUERY	label	far
X02B0	ends
X02B8	segment at 02B8h
	org	0020h
	public	OV@BEGIN_SESSION
OV@BEGIN_SESSION	label	far
X02B8	ends
X02BF	segment at 02BFh
	org	0005h
	public	RTL_MEMSET_2BF
RTL_MEMSET_2BF	label	far
X02BF	ends
X02C8	segment at 02C8h
	org	0020h
	public	OV@FORMAT_SPECIAL_MEMBER
OV@FORMAT_SPECIAL_MEMBER	label	far
	org	0025h
	public	OV@LINKAGE_NAME
OV@LINKAGE_NAME	label	far
	org	002Fh
	public	OV@FORMAT_MEMBER_NAME
OV@FORMAT_MEMBER_NAME	label	far
	org	0034h
	public	OV@FORMAT_CALL_SIGNATURE
OV@FORMAT_CALL_SIGNATURE	label	far
	org	0039h
	public	OV@FORMAT_SYMBOL
OV@FORMAT_SYMBOL	label	far
	org	003Eh
	public	OV@FORMAT_MEMBER
OV@FORMAT_MEMBER	label	far
	org	0043h
	public	OV@FORMAT_TYPE
OV@FORMAT_TYPE	label	far
	org	0048h
	public	OV@CLASS_NAME_OF_TYPE
OV@CLASS_NAME_OF_TYPE	label	far
	org	004Dh
	public	OV@SPELL_SYMBOL_WITH_TYPE
OV@SPELL_SYMBOL_WITH_TYPE	label	far
X02C8	ends
X02CF	segment at 02CFh
	org	0003h
	public	RTL_SEARCHPATH_2CF
RTL_SEARCHPATH_2CF	label	far
X02CF	ends
X02D0	segment at 02D0h
	org	0020h
	public	OV@PARSE_COMMA_EXPRESSION
OV@PARSE_COMMA_EXPRESSION	label	far
	org	0025h
	public	OV@PARSE_ASSIGNMENT_EXPR
OV@PARSE_ASSIGNMENT_EXPR	label	far
	org	002Ah
	public	OV@PARSE_ARGUMENT_LIST
OV@PARSE_ARGUMENT_LIST	label	far
	org	002Fh
	public	OV@RESET_EXPR_PARSER
OV@RESET_EXPR_PARSER	label	far
	org	0034h
	public	OV@BUILD_IDENTIFIER_NODE
OV@BUILD_IDENTIFIER_NODE	label	far
	org	0039h
	public	OV@PARSE_TYPE_NAME
OV@PARSE_TYPE_NAME	label	far
X02D0	ends
X02D8	segment at 02D8h
	org	0020h
	public	OV@PICK_WIDER_TYPE
OV@PICK_WIDER_TYPE	label	far
	org	0025h
	public	OV@JOIN_COMMA_EXPR
OV@JOIN_COMMA_EXPR	label	far
	org	002Ah
	public	OV@IS_ASSIGNABLE_TYPE
OV@IS_ASSIGNABLE_TYPE	label	far
	org	002Fh
	public	OV@MAKE_UNARY_NODE
OV@MAKE_UNARY_NODE	label	far
	org	0034h
	public	OV@CREATE_TEMP_SYMBOL
OV@CREATE_TEMP_SYMBOL	label	far
	org	0039h
	public	OV@MAKE_CONDITIONAL_NODE
OV@MAKE_CONDITIONAL_NODE	label	far
	org	003Eh
	public	OV@REPORT_EXPR_ERROR
OV@REPORT_EXPR_ERROR	label	far
	org	0043h
	public	OV@FREE_EXPR_TREE
OV@FREE_EXPR_TREE	label	far
	org	0048h
	public	OV@SWAP_OPERANDS
OV@SWAP_OPERANDS	label	far
	org	004Dh
	public	OV@IS_LINK_TIME_CONSTANT
OV@IS_LINK_TIME_CONSTANT	label	far
	org	0052h
	public	OV@MAKE_MEMBER_NODE
OV@MAKE_MEMBER_NODE	label	far
	org	0057h
	public	OV@IS_CONSTANT_EXPR
OV@IS_CONSTANT_EXPR	label	far
	org	005Ch
	public	OV@APPEND_TEMP_DESTRUCTORS
OV@APPEND_TEMP_DESTRUCTORS	label	far
	org	0061h
	public	OV@SAVE_EXPR_IN_TEMP
OV@SAVE_EXPR_IN_TEMP	label	far
	org	0066h
	public	OV@COPY_EXPR_TREE
OV@COPY_EXPR_TREE	label	far
	org	006Bh
	public	OV@FREE_EXPR_NODE
OV@FREE_EXPR_NODE	label	far
	org	0070h
	public	OV@RESET_EXPR_POOL_ALT
OV@RESET_EXPR_POOL_ALT	label	far
	org	0075h
	public	OV@CHECK_NULL_CONSTANT
OV@CHECK_NULL_CONSTANT	label	far
	org	007Ah
	public	OV@MAKE_MEMBER_NAME_NODE
OV@MAKE_MEMBER_NAME_NODE	label	far
	org	007Fh
	public	OV@MAKE_FIELD_REF_NODE
OV@MAKE_FIELD_REF_NODE	label	far
	org	0084h
	public	OV@MAKE_CAST_NODE
OV@MAKE_CAST_NODE	label	far
	org	0089h
	public	OV@MAKE_ADDR_OF_CONTEXT_NODE
OV@MAKE_ADDR_OF_CONTEXT_NODE	label	far
	org	008Eh
	public	OV@MAKE_CALL_NODE
OV@MAKE_CALL_NODE	label	far
	org	0093h
	public	OV@MAKE_SYMBOL_NODE
OV@MAKE_SYMBOL_NODE	label	far
	org	0098h
	public	OV@MAKE_REAL_CONSTANT
OV@MAKE_REAL_CONSTANT	label	far
	org	009Dh
	public	OV@BUILD_SYMBOL_EXPR
OV@BUILD_SYMBOL_EXPR	label	far
	org	00A2h
	public	OV@ALLOC_EXPR_NODE
OV@ALLOC_EXPR_NODE	label	far
	org	00A7h
	public	OV@IS_NAMED_OBJECT_EXPR
OV@IS_NAMED_OBJECT_EXPR	label	far
	org	00ACh
	public	OV@IS_SIDE_EFFECT_FREE
OV@IS_SIDE_EFFECT_FREE	label	far
	org	00B1h
	public	OV@EXPRESSIONS_EQUAL
OV@EXPRESSIONS_EQUAL	label	far
	org	00B6h
	public	OV@MAKE_LIST_NODE
OV@MAKE_LIST_NODE	label	far
	org	00BBh
	public	OV@MAKE_BINARY_NODE
OV@MAKE_BINARY_NODE	label	far
	org	00C0h
	public	OV@CREATE_LOCAL_TEMP
OV@CREATE_LOCAL_TEMP	label	far
	org	00C5h
	public	OV@MAKE_INT_CONSTANT
OV@MAKE_INT_CONSTANT	label	far
	org	00CAh
	public	OV@IS_LVALUE
OV@IS_LVALUE	label	far
	org	00CFh
	public	OV@REPORT_EXPR_ERROR_PLAIN
OV@REPORT_EXPR_ERROR_PLAIN	label	far
	org	00D4h
	public	OV@NULL_CONSTANT_TO_POINTER
OV@NULL_CONSTANT_TO_POINTER	label	far
X02D8	ends
X02DF	segment at 02DFh
	org	0004h
	public	STRING_COPY_2DF
STRING_COPY_2DF	label	far
	org	002Fh
	public	OV@RTL_STRNCPY
OV@RTL_STRNCPY	label	far
X02DF	ends
X02E0	segment at 02E0h
	org	0020h
	public	OV@IS_CONSTANT_INITIALIZER
OV@IS_CONSTANT_INITIALIZER	label	far
	org	0025h
	public	OV@PARSE_SCALAR_INITIALIZER
OV@PARSE_SCALAR_INITIALIZER	label	far
	org	002Ah
	public	OV@INIT_SCALAR
OV@INIT_SCALAR	label	far
	org	0034h
	public	OV@INIT_DECLARATOR
OV@INIT_DECLARATOR	label	far
X02E0	ends
X02E8	segment at 02E8h
	org	002Fh
	public	OV@EXPAND_INLINE_CALL
OV@EXPAND_INLINE_CALL	label	far
X02E8	ends
X02EF	segment at 02EFh
	org	0003h
	public	RTL_MEMMOVE_2EF
RTL_MEMMOVE_2EF	label	far
X02EF	ends
X02FF	segment at 02FFh
	org	0008h
	public	STRING_APPEND_2FF
STRING_APPEND_2FF	label	far
X02FF	ends
X0300	segment at 0300h
	org	0020h
	public	OV@PLACE_STRUCT_MEMBER
OV@PLACE_STRUCT_MEMBER	label	far
	org	0025h
	public	OV@PLACE_BITFIELD_MEMBER
OV@PLACE_BITFIELD_MEMBER	label	far
	org	002Ah
	public	OV@MAKE_RETURN_SLOT
OV@MAKE_RETURN_SLOT	label	far
X0300	ends
X0308	segment at 0308h
	org	0020h
	public	OV@APPLY_CONVERSION_FUNCTION
OV@APPLY_CONVERSION_FUNCTION	label	far
	org	0025h
	public	OV@FIND_USER_CONVERSION
OV@FIND_USER_CONVERSION	label	far
	org	002Ah
	public	OV@FIND_MATCHING_OVERLOAD
OV@FIND_MATCHING_OVERLOAD	label	far
	org	002Fh
	public	OV@SELECT_OVERLOAD
OV@SELECT_OVERLOAD	label	far
X0308	ends
X0310	segment at 0310h
	org	0020h
	public	OV@LOWER_EXPRESSION
OV@LOWER_EXPRESSION	label	far
X0310	ends
X0317	segment at 0317h
	org	0020h
	public	OV@OVR_EMS_FRAME_SEG
OV@OVR_EMS_FRAME_SEG	label	far
	org	0022h
	public	OV@OVR_EMS_HANDLE
OV@OVR_EMS_HANDLE	label	far
	org	0026h
	public	OV@OVR_EMS_PAGE_COUNT
OV@OVR_EMS_PAGE_COUNT	label	far
X0317	ends
X0318	segment at 0318h
	org	0061h
	public	OV@SIMPLIFY_EXPRESSION
OV@SIMPLIFY_EXPRESSION	label	far
	org	0075h
	public	OV@CONSTANT_TRUTH_VALUE
OV@CONSTANT_TRUTH_VALUE	label	far
X0318	ends
X0320	segment at 0320h
	org	0020h
	public	OV@EXPR_BANK_MARK
OV@EXPR_BANK_MARK	label	far
	org	0025h
	public	OV@EXPR_BANK_RESET
OV@EXPR_BANK_RESET	label	far
	org	002Ah
	public	OV@UNPACK_EXPR_TREE
OV@UNPACK_EXPR_TREE	label	far
	org	002Fh
	public	OV@PACK_EXPR_TREE
OV@PACK_EXPR_TREE	label	far
X0320	ends
X0328	segment at 0328h
	org	0020h
	public	OV@ALLOC_JUMP_RECORD
OV@ALLOC_JUMP_RECORD	label	far
	org	0025h
	public	OV@ALLOC_LABEL_RECORD
OV@ALLOC_LABEL_RECORD	label	far
	org	002Ah
	public	OV@LIST_CONS_ALT
OV@LIST_CONS_ALT	label	far
	org	002Fh
	public	OV@CREATE_TYPE
OV@CREATE_TYPE	label	far
	org	0039h
	public	OV@BCC_TYPE_PRIMARY
OV@BCC_TYPE_PRIMARY	label	far
	org	003Eh
	public	OV@ALLOC_MEMBER_RECORD
OV@ALLOC_MEMBER_RECORD	label	far
	org	0043h
	public	OV@ALLOC_SCOPE
OV@ALLOC_SCOPE	label	far
	org	0048h
	public	OV@GET_TYPE_DEBUG_ID
OV@GET_TYPE_DEBUG_ID	label	far
	org	004Dh
	public	OV@BCC_TYPE_CREATE
OV@BCC_TYPE_CREATE	label	far
	org	0052h
	public	OV@PUSH_SCOPE
OV@PUSH_SCOPE	label	far
	org	0057h
	public	OV@GET_PREPARED_SYMBOL_FLAGS
OV@GET_PREPARED_SYMBOL_FLAGS	label	far
	org	005Ch
	public	OV@COPY_TYPE_RECORD
OV@COPY_TYPE_RECORD	label	far
	org	0061h
	public	OV@FIND_SYMBOL_IN_NAMESPACE
OV@FIND_SYMBOL_IN_NAMESPACE	label	far
	org	0066h
	public	OV@PREPARE_SYMBOL
OV@PREPARE_SYMBOL	label	far
	org	006Bh
	public	OV@GET_PREPARED_SYMBOL
OV@GET_PREPARED_SYMBOL	label	far
	org	0070h
	public	OV@CLEAR_PREPARED_FLAGS
OV@CLEAR_PREPARED_FLAGS	label	far
	org	0075h
	public	OV@POP_SCOPE
OV@POP_SCOPE	label	far
	org	007Ah
	public	OV@TOKEN_FROM_NAME
OV@TOKEN_FROM_NAME	label	far
	org	007Fh
	public	OV@FIND_NAME_IN_LIST
OV@FIND_NAME_IN_LIST	label	far
	org	0084h
	public	OV@SET_PREPARED_FLAGS
OV@SET_PREPARED_FLAGS	label	far
	org	0089h
	public	OV@GET_PREPARED_FLAGS
OV@GET_PREPARED_FLAGS	label	far
	org	008Eh
	public	OV@DECLARE_MEMBER
OV@DECLARE_MEMBER	label	far
	org	0093h
	public	OV@CLEAR_MEMBER_CACHE
OV@CLEAR_MEMBER_CACHE	label	far
	org	0098h
	public	OV@DECLARE_TAG
OV@DECLARE_TAG	label	far
	org	009Dh
	public	OV@DECLARE_GLOBAL_SYMBOL
OV@DECLARE_GLOBAL_SYMBOL	label	far
	org	00A2h
	public	OV@CACHE_MEMBER_LOOKUP
OV@CACHE_MEMBER_LOOKUP	label	far
	org	00A7h
	public	OV@SET_TYPE_DEBUG_ID
OV@SET_TYPE_DEBUG_ID	label	far
	org	00ACh
	public	OV@DECLARE_MEMBER_ALIAS
OV@DECLARE_MEMBER_ALIAS	label	far
	org	00B1h
	public	OV@FIND_SYMBOL_IN_SCOPES
OV@FIND_SYMBOL_IN_SCOPES	label	far
	org	00B6h
	public	OV@ALLOC_SYMBOL_ENTRY
OV@ALLOC_SYMBOL_ENTRY	label	far
	org	00BBh
	public	OV@FIND_EQUIVALENT_TYPE
OV@FIND_EQUIVALENT_TYPE	label	far
	org	00C0h
	public	OV@INTERN_QUALIFIED_TYPE
OV@INTERN_QUALIFIED_TYPE	label	far
	org	00C5h
	public	OV@FIND_MEMBER_BY_NAME
OV@FIND_MEMBER_BY_NAME	label	far
	org	00CAh
	public	OV@LOOKUP_NAME
OV@LOOKUP_NAME	label	far
	org	00CFh
	public	OV@LIST_CONS
OV@LIST_CONS	label	far
	org	00D4h
	public	OV@KEEP_POOL_RECORDS
OV@KEEP_POOL_RECORDS	label	far
	org	00D9h
	public	OV@LIST_CELL_FREE
OV@LIST_CELL_FREE	label	far
	org	00DEh
	public	OV@ALLOC_FORMAL_RECORD
OV@ALLOC_FORMAL_RECORD	label	far
X0328	ends
X0330	segment at 0330h
	org	0020h
	public	OV@PEEK_TOKEN
OV@PEEK_TOKEN	label	far
	org	0025h
	public	OV@ADVANCE_TOKEN
OV@ADVANCE_TOKEN	label	far
	org	002Ah
	public	OV@NEXT_LITERAL_CHAR
OV@NEXT_LITERAL_CHAR	label	far
X0330	ends
X0338	segment at 0338h
	org	0020h
	public	OV@DEFINE_COMMAND_LINE_MACROS
OV@DEFINE_COMMAND_LINE_MACROS	label	far
	org	002Ah
	public	OV@COMPILE_ONE_FILE
OV@COMPILE_ONE_FILE	label	far
	org	002Fh
	public	OV@MODE_FALLBACK
OV@MODE_FALLBACK	label	far
	org	0039h
	public	OV@SAVE_WARNINGS_AS_DEFAULT
OV@SAVE_WARNINGS_AS_DEFAULT	label	far
	org	003Eh
	public	OV@RESET_WARNINGS_TO_DEFAULT
OV@RESET_WARNINGS_TO_DEFAULT	label	far
	org	0043h
	public	OV@RECORD_SOURCE_NAME
OV@RECORD_SOURCE_NAME	label	far
	org	0048h
	public	OV@OPEN_INCLUDE_FILE
OV@OPEN_INCLUDE_FILE	label	far
	org	004Dh
	public	OV@APPLY_OPTION
OV@APPLY_OPTION	label	far
X0338	ends
X0340	segment at 0340h
	org	0020h
	public	OV@BCC_SYMBOL_CREATE
OV@BCC_SYMBOL_CREATE	label	far
X0340	ends
X0348	segment at 0348h
	org	0020h
	public	OV@COMMENT_LINE
OV@COMMENT_LINE	label	far
	org	0025h
	public	OV@SCAN_NEXT
OV@SCAN_NEXT	label	far
	org	002Ah
	public	OV@SCAN_WRITE
OV@SCAN_WRITE	label	far
	org	002Fh
	public	OV@REPORT_PRAGMA_ERROR
OV@REPORT_PRAGMA_ERROR	label	far
	org	0039h
	public	OV@DIRECTIVE_START
OV@DIRECTIVE_START	label	far
	org	003Eh
	public	OV@BCC_SCAN_FINISH_FAR
OV@BCC_SCAN_FINISH_FAR	label	far
	org	0043h
	public	OV@COMMENT_BLOCK
OV@COMMENT_BLOCK	label	far
	org	0048h
	public	OV@SCAN_TOKEN
OV@SCAN_TOKEN	label	far
	org	004Dh
	public	OV@TOKEN_TRIM
OV@TOKEN_TRIM	label	far
	org	0052h
	public	OV@SCAN_EMIT_FAR
OV@SCAN_EMIT_FAR	label	far
X0348	ends
X0350	segment at 0350h
	org	0020h
	public	OV@INIT_LEXER_STATE
OV@INIT_LEXER_STATE	label	far
	org	0025h
	public	OV@FLUSH_PENDING_POOL
OV@FLUSH_PENDING_POOL	label	far
	org	002Ah
	public	OV@NAME_VALIDATE
OV@NAME_VALIDATE	label	far
	org	002Fh
	public	OV@LEX_IDENTIFIER
OV@LEX_IDENTIFIER	label	far
	org	0039h
	public	OV@INIT_LEXER_POOLS
OV@INIT_LEXER_POOLS	label	far
	org	003Eh
	public	OV@LEX_COMPARE
OV@LEX_COMPARE	label	far
	org	0043h
	public	OV@NEXT_POOL_CHARACTER
OV@NEXT_POOL_CHARACTER	label	far
	org	0048h
	public	OV@LEX_READ
OV@LEX_READ	label	far
	org	004Dh
	public	OV@LEX_NEWLINE
OV@LEX_NEWLINE	label	far
	org	0057h
	public	OV@BCC_LEX_RESTORE
OV@BCC_LEX_RESTORE	label	far
	org	005Ch
	public	OV@CLASSIFY_IDENTIFIER
OV@CLASSIFY_IDENTIFIER	label	far
	org	0061h
	public	OV@LEX_HASH
OV@LEX_HASH	label	far
	org	0066h
	public	OV@LEX_NEXT_TOKEN
OV@LEX_NEXT_TOKEN	label	far
X0350	ends
X0358	segment at 0358h
	org	0020h
	public	OV@BCC_INPUT_BYTE
OV@BCC_INPUT_BYTE	label	far
	org	0025h
	public	OV@INPUT_POSITION
OV@INPUT_POSITION	label	far
	org	002Ah
	public	OV@COPY_STRING_LITERAL
OV@COPY_STRING_LITERAL	label	far
	org	002Fh
	public	OV@SEEK_ECHO_FILE
OV@SEEK_ECHO_FILE	label	far
	org	0034h
	public	OV@POP_INPUT_CONTEXT
OV@POP_INPUT_CONTEXT	label	far
	org	0039h
	public	OV@DUMP_SOURCE_LINES
OV@DUMP_SOURCE_LINES	label	far
	org	003Eh
	public	OV@INPUT_REFILL
OV@INPUT_REFILL	label	far
	org	0043h
	public	OV@OPEN_SOURCE_FILE
OV@OPEN_SOURCE_FILE	label	far
	org	0048h
	public	OV@PUSH_MACRO_EXPANSION
OV@PUSH_MACRO_EXPANSION	label	far
	org	004Dh
	public	OV@BCC_INPUT_STRING_PTR
OV@BCC_INPUT_STRING_PTR	label	far
	org	0052h
	public	OV@RESTORE_ECHO_POSITION
OV@RESTORE_ECHO_POSITION	label	far
	org	0057h
	public	OV@BCC_INPUT_STRING
OV@BCC_INPUT_STRING	label	far
X0358	ends
X0360	segment at 0360h
	org	0020h
	public	OV@MACRO_DEFINED
OV@MACRO_DEFINED	label	far
	org	0025h
	public	OV@MACRO_REMOVE
OV@MACRO_REMOVE	label	far
	org	002Ah
	public	OV@MACRO_DEFINE
OV@MACRO_DEFINE	label	far
	org	002Fh
	public	OV@BCC_SYMBOL_CURRENT_TEST
OV@BCC_SYMBOL_CURRENT_TEST	label	far
	org	0034h
	public	OV@MACRO_LOOKUP
OV@MACRO_LOOKUP	label	far
X0360	ends
X0368	segment at 0368h
	org	0020h
	public	OV@NESTING_CHECK
OV@NESTING_CHECK	label	far
	org	0025h
	public	OV@PATH_PROCESS
OV@PATH_PROCESS	label	far
X0368	ends
X0370	segment at 0370h
	org	0020h
	public	OV@ADD_STARTUP_ENTRY
OV@ADD_STARTUP_ENTRY	label	far
	org	0025h
	public	OV@REGISTER_NAME
OV@REGISTER_NAME	label	far
	org	002Ah
	public	OV@DEFINE_FAR_SEGMENT
OV@DEFINE_FAR_SEGMENT	label	far
	org	002Fh
	public	OV@PTR_SCALE_TYPE
OV@PTR_SCALE_TYPE	label	far
	org	0034h
	public	OV@BCC_TOKEN_FLAG
OV@BCC_TOKEN_FLAG	label	far
	org	0039h
	public	OV@INIT_SEGMENT_NAMES
OV@INIT_SEGMENT_NAMES	label	far
	org	003Eh
	public	OV@ADD_EXIT_ENTRY
OV@ADD_EXIT_ENTRY	label	far
	org	0043h
	public	OV@BCC_INTERN_STRING
OV@BCC_INTERN_STRING	label	far
X0370	ends
X0380	segment at 0380h
	org	0020h
	public	OV@FILE_TIME
OV@FILE_TIME	label	far
X0380	ends
X0398	segment at 0398h
	org	0025h
	public	OV@OBJ_PUT_SYMBOL_NAME
OV@OBJ_PUT_SYMBOL_NAME	label	far
X0398	ends
X03A8	segment at 03A8h
	org	0025h
	public	OV@SCAN_ASM_TOKEN
OV@SCAN_ASM_TOKEN	label	far
	org	002Ah
	public	OV@BCC_LEX_SKIP
OV@BCC_LEX_SKIP	label	far
	org	002Fh
	public	OV@PARSE_ASM_STATEMENT
OV@PARSE_ASM_STATEMENT	label	far
	org	0034h
	public	OV@BCC_LEX_SPECIAL
OV@BCC_LEX_SPECIAL	label	far
X03A8	ends
X03AF	segment at 03AFh
	org	0020h
	public	OV@IS_BASED_NEAR_PTR
OV@IS_BASED_NEAR_PTR	label	far
	org	0025h
	public	OV@STRING_LITERAL_STORAGE
OV@STRING_LITERAL_STORAGE	label	far
	org	002Ah
	public	OV@STORAGE_INTRINSIC_NUMBER
OV@STORAGE_INTRINSIC_NUMBER	label	far
	org	002Fh
	public	OV@SET_STORAGE_SEGMENT_FLAG_8
OV@SET_STORAGE_SEGMENT_FLAG_8	label	far
	org	0034h
	public	OV@STORAGE_SEGMENT
OV@STORAGE_SEGMENT	label	far
	org	0039h
	public	OV@STORAGE_TYPE_CLASS
OV@STORAGE_TYPE_CLASS	label	far
	org	003Eh
	public	OV@DECLARE_RUNTIME_SYMBOL
OV@DECLARE_RUNTIME_SYMBOL	label	far
	org	0043h
	public	OV@BASIC_TYPE_FOR_KIND
OV@BASIC_TYPE_FOR_KIND	label	far
	org	0048h
	public	OV@TEMP_STORAGE_FOR_TYPE
OV@TEMP_STORAGE_FOR_TYPE	label	far
	org	0052h
	public	OV@SET_STORAGE_FLAG_20
OV@SET_STORAGE_FLAG_20	label	far
	org	0057h
	public	OV@TYPE_CLASS_BYTE
OV@TYPE_CLASS_BYTE	label	far
	org	005Ch
	public	OV@STORAGE_FIRST_WORD
OV@STORAGE_FIRST_WORD	label	far
	org	0061h
	public	OV@TYPE_ATTR_BYTE_0B
OV@TYPE_ATTR_BYTE_0B	label	far
	org	0066h
	public	OV@SET_STORAGE_ARG_COUNT
OV@SET_STORAGE_ARG_COUNT	label	far
	org	006Bh
	public	OV@NEAR_PTR_SUBKIND
OV@NEAR_PTR_SUBKIND	label	far
	org	0070h
	public	OV@TYPE_ATTR_BYTE_0C
OV@TYPE_ATTR_BYTE_0C	label	far
	org	0075h
	public	OV@PARAMETER_COUNT
OV@PARAMETER_COUNT	label	far
	org	007Ah
	public	OV@IS_STRING_LITERAL_STORAGE
OV@IS_STRING_LITERAL_STORAGE	label	far
	org	007Fh
	public	OV@SET_STORAGE_SEGMENT
OV@SET_STORAGE_SEGMENT	label	far
	org	0084h
	public	OV@SET_STORAGE_FIRST_WORD
OV@SET_STORAGE_FIRST_WORD	label	far
	org	0089h
	public	OV@SYMBOL_CATEGORY
OV@SYMBOL_CATEGORY	label	far
	org	008Eh
	public	OV@SYMBOL_TYPE_OF_STORAGE
OV@SYMBOL_TYPE_OF_STORAGE	label	far
	org	0093h
	public	OV@STORAGE_TYPE_SIZE
OV@STORAGE_TYPE_SIZE	label	far
	org	0098h
	public	OV@MAKE_ADDRESS_OF_TYPED
OV@MAKE_ADDRESS_OF_TYPED	label	far
X03AF	ends
X03B0	segment at 03B0h
	org	0020h
	public	OV@ACCEPT_LIST_SEPARATOR
OV@ACCEPT_LIST_SEPARATOR	label	far
	org	0025h
	public	OV@TOKEN_IS_TYPE_START
OV@TOKEN_IS_TYPE_START	label	far
	org	002Ah
	public	OV@TYPE_LOOKUP_FAR
OV@TYPE_LOOKUP_FAR	label	far
	org	002Fh
	public	OV@PARSE_CONSTANT_EXPR_VALUE
OV@PARSE_CONSTANT_EXPR_VALUE	label	far
	org	0034h
	public	OV@EXPECT_TOKEN_ELSE_REPORT
OV@EXPECT_TOKEN_ELSE_REPORT	label	far
	org	0039h
	public	OV@COLLECT_STRING_LITERAL
OV@COLLECT_STRING_LITERAL	label	far
	org	003Eh
	public	OV@REQUIRE_TOKEN_ELSE_ERROR
OV@REQUIRE_TOKEN_ELSE_ERROR	label	far
X03B0	ends
X03B8	segment at 03B8h
	org	0020h
	public	OV@BCC_TYPE_NORMALIZE
OV@BCC_TYPE_NORMALIZE	label	far
	org	002Fh
	public	OV@DEFINE_STATIC_DATA_MEMBER
OV@DEFINE_STATIC_DATA_MEMBER	label	far
	org	0034h
	public	OV@BCC_TYPE_MATCH
OV@BCC_TYPE_MATCH	label	far
	org	0039h
	public	OV@TYPE_BUILD
OV@TYPE_BUILD	label	far
	org	003Eh
	public	OV@BCC_TYPE_RELATION
OV@BCC_TYPE_RELATION	label	far
	org	0043h
	public	OV@BCC_TYPE_VALIDATE
OV@BCC_TYPE_VALIDATE	label	far
X03B8	ends
X03C0	segment at 03C0h
	org	0020h
	public	OV@BCC_DECL_CASE0
OV@BCC_DECL_CASE0	label	far
	org	0025h
	public	OV@TYPE_ATTACH_FAR
OV@TYPE_ATTACH_FAR	label	far
	org	002Ah
	public	OV@TYPE_ENUM_FAR
OV@TYPE_ENUM_FAR	label	far
	org	002Fh
	public	OV@TYPE_FINALIZE_FAR
OV@TYPE_FINALIZE_FAR	label	far
	org	0034h
	public	OV@TYPE_RELINK_FAR
OV@TYPE_RELINK_FAR	label	far
	org	0039h
	public	OV@BCC_DECL_CASE3
OV@BCC_DECL_CASE3	label	far
	org	003Eh
	public	OV@TYPE_SCOPE_FAR
OV@TYPE_SCOPE_FAR	label	far
	org	0043h
	public	OV@BCC_DECL_CASE2
OV@BCC_DECL_CASE2	label	far
	org	0048h
	public	OV@TYPE_PATH_FAR
OV@TYPE_PATH_FAR	label	far
	org	004Dh
	public	OV@PARSE_STATE_CHECK
OV@PARSE_STATE_CHECK	label	far
	org	0052h
	public	OV@BCC_TYPE_FINISH_FAR
OV@BCC_TYPE_FINISH_FAR	label	far
	org	0057h
	public	OV@TYPE_OPERATOR_FAR
OV@TYPE_OPERATOR_FAR	label	far
	org	005Ch
	public	OV@BCC_DECL_CASE4
OV@BCC_DECL_CASE4	label	far
	org	0061h
	public	OV@BCC_TYPE_RESOLVE_NAME
OV@BCC_TYPE_RESOLVE_NAME	label	far
	org	0066h
	public	OV@TYPE_OFFSET_FAR
OV@TYPE_OFFSET_FAR	label	far
	org	006Bh
	public	OV@TYPE_DEFER_FAR
OV@TYPE_DEFER_FAR	label	far
	org	0070h
	public	OV@TYPE_DECLARE_FAR
OV@TYPE_DECLARE_FAR	label	far
	org	0075h
	public	OV@TYPE_BASE_FAR
OV@TYPE_BASE_FAR	label	far
	org	007Ah
	public	OV@TYPE_CLASSIFY_FAR
OV@TYPE_CLASSIFY_FAR	label	far
X03C0	ends
X03C8	segment at 03C8h
	org	0020h
	public	OV@TYPE_CLOSE
OV@TYPE_CLOSE	label	far
	org	0025h
	public	OV@ENUM_BUILD
OV@ENUM_BUILD	label	far
	org	002Ah
	public	OV@ADD_DATA_MEMBER
OV@ADD_DATA_MEMBER	label	far
X03C8	ends
X03D0	segment at 03D0h
	org	0034h
	public	OV@EMIT_DEBUG_TYPE
OV@EMIT_DEBUG_TYPE	label	far
	org	0039h
	public	OV@EMIT_DEBUG_METHOD_TYPE
OV@EMIT_DEBUG_METHOD_TYPE	label	far
	org	0043h
	public	OV@BCC_SYMBOL_SWEEP
OV@BCC_SYMBOL_SWEEP	label	far
X03D0	ends
X03E0	segment at 03E0h
	org	0025h
	public	OV@POOL_ALLOC_REUSE
OV@POOL_ALLOC_REUSE	label	far
	org	002Ah
	public	OV@POOL_TRIM
OV@POOL_TRIM	label	far
	org	002Fh
	public	OV@POOL_ALLOC
OV@POOL_ALLOC	label	far
	org	0034h
	public	OV@POOL_FREE_ITEM
OV@POOL_FREE_ITEM	label	far
X03E0	ends
X03E8	segment at 03E8h
	org	0000h
	public	INIT_END_C_START_MARK_3E8
INIT_END_C_START_MARK_3E8	label	far
X03E8	ends
X03F0	segment at 03F0h
	org	0020h
	public	OV@COMPILE_C_SOURCE
OV@COMPILE_C_SOURCE	label	far
X03F0	ends
X03F8	segment at 03F8h
	org	0020h
	public	OV@TOKEN_STARTS_TYPE
OV@TOKEN_STARTS_TYPE	label	far
	org	0025h
	public	OV@BCC_STMT_FUNCTION_NEAR
OV@BCC_STMT_FUNCTION_NEAR	label	far
	org	002Ah
	public	OV@BCC_STMT_DECL_PARSE
OV@BCC_STMT_DECL_PARSE	label	far
	org	0034h
	public	OV@BCC_STMT_BUILD
OV@BCC_STMT_BUILD	label	far
	org	0043h
	public	OV@BCC_STATEMENT_MAIN
OV@BCC_STATEMENT_MAIN	label	far
	org	0048h
	public	OV@_REPORT_AND_SKIP
OV@_REPORT_AND_SKIP	label	far
	org	004Dh
	public	OV@BCC_STMT_ADD_FIELD
OV@BCC_STMT_ADD_FIELD	label	far
X03F8	ends
X0400	segment at 0400h
	org	0025h
	public	OV@PARSE_CONSTANT_EXPR
OV@PARSE_CONSTANT_EXPR	label	far
	org	002Ah
	public	OV@PARSE_EXPRESSION
OV@PARSE_EXPRESSION	label	far
	org	002Fh
	public	OV@STBIN9
OV@STBIN9	label	far
	org	0039h
	public	OV@PARSE_TYPE_NAME_PAREN
OV@PARSE_TYPE_NAME_PAREN	label	far
	org	004Dh
	public	OV@APPLY_BASED_POINTER_C
OV@APPLY_BASED_POINTER_C	label	far
	org	0052h
	public	OV@STASSIGN
OV@STASSIGN	label	far
	org	0057h
	public	OV@STCVT8
OV@STCVT8	label	far
	org	005Ch
	public	OV@STBIN3
OV@STBIN3	label	far
X0400	ends
X0410	segment at 0410h
	org	0020h
	public	OV@LOG2_POWER_OF_TWO
OV@LOG2_POWER_OF_TWO	label	far
	org	0025h
	public	OV@NARROW_FAR_POINTER
OV@NARROW_FAR_POINTER	label	far
	org	002Fh
	public	OV@FOLD_EXPRESSION
OV@FOLD_EXPRESSION	label	far
	org	0034h
	public	OV@FOLD_STATEMENT_EXPR
OV@FOLD_STATEMENT_EXPR	label	far
X0410	ends
X0418	segment at 0418h
	org	0025h
	public	OV@BUILD_SYMBOL_OPERAND
OV@BUILD_SYMBOL_OPERAND	label	far
	org	002Ah
	public	OV@LOOKUP_SYMBOL
OV@LOOKUP_SYMBOL	label	far
	org	0034h
	public	OV@LOOKUP_MEMBER
OV@LOOKUP_MEMBER	label	far
	org	003Eh
	public	OV@WARN_UNUSED_SYMBOLS
OV@WARN_UNUSED_SYMBOLS	label	far
	org	0066h
	public	OV@BCC_STMT_FIND2
OV@BCC_STMT_FIND2	label	far
	org	007Ah
	public	OV@DECLARE_SYMBOL
OV@DECLARE_SYMBOL	label	far
	org	007Fh
	public	OV@ADD_STRUCT_MEMBER
OV@ADD_STRUCT_MEMBER	label	far
	org	0084h
	public	OV@CREATE_SCOPE
OV@CREATE_SCOPE	label	far
	org	0089h
	public	OV@WARN_USE_BEFORE_ASSIGN
OV@WARN_USE_BEFORE_ASSIGN	label	far
X0418	ends
X0420	segment at 0420h
	org	0020h
	public	OV@PARSE_BLOCK_BODY
OV@PARSE_BLOCK_BODY	label	far
	org	002Ah
	public	OV@MARK_SYMBOLS_REFERENCED
OV@MARK_SYMBOLS_REFERENCED	label	far
X0420	ends
X0428	segment at 0428h
	org	0020h
	public	OV@NEW_REAL_CONSTANT_NODE
OV@NEW_REAL_CONSTANT_NODE	label	far
	org	0025h
	public	OV@NEW_EXPR_LEAF
OV@NEW_EXPR_LEAF	label	far
	org	0034h
	public	OV@NARROW_INTEGER_EXPR
OV@NARROW_INTEGER_EXPR	label	far
	org	003Eh
	public	OV@IS_ADDRESSABLE_NODE
OV@IS_ADDRESSABLE_NODE	label	far
	org	0043h
	public	OV@EXPR_POOL_IS_RESET
OV@EXPR_POOL_IS_RESET	label	far
	org	0061h
	public	OV@CONVERT_EXPRESSION_TYPE
OV@CONVERT_EXPRESSION_TYPE	label	far
X0428	ends
X0430	segment at 0430h
	org	0020h
	public	OV@BCC_STMT_BEGIN
OV@BCC_STMT_BEGIN	label	far
	org	0025h
	public	OV@BCC_STMT_BIND_TYPE
OV@BCC_STMT_BIND_TYPE	label	far
	org	0034h
	public	OV@PARSE_ABSTRACT_DECLARATOR
OV@PARSE_ABSTRACT_DECLARATOR	label	far
	org	0039h
	public	OV@PTR_TYPE_FOR_MODIFIER
OV@PTR_TYPE_FOR_MODIFIER	label	far
	org	003Eh
	public	OV@BUILD_FUNCTION_TYPE
OV@BUILD_FUNCTION_TYPE	label	far
	org	0043h
	public	OV@IS_BARE_DECLARATOR
OV@IS_BARE_DECLARATOR	label	far
	org	0048h
	public	OV@BCC_STMT_DECL_NEW
OV@BCC_STMT_DECL_NEW	label	far
X0430	ends
X0438	segment at 0438h
	org	0020h
	public	OV@LMUL_WITH_OVERFLOW
OV@LMUL_WITH_OVERFLOW	label	far
X0438	ends
X043F	segment at 043Fh
	org	002Ah
	public	OV@TYPE_ALIGNMENT
OV@TYPE_ALIGNMENT	label	far
X043F	ends
X0440	segment at 0440h
	org	0020h
	public	OV@NEW_ARRAY_TYPE
OV@NEW_ARRAY_TYPE	label	far
	org	0025h
	public	OV@NEW_STRUCT_TYPE
OV@NEW_STRUCT_TYPE	label	far
	org	002Ah
	public	OV@NEW_POINTER_TYPE
OV@NEW_POINTER_TYPE	label	far
	org	002Fh
	public	OV@RESERVE_ARRAY_STORAGE
OV@RESERVE_ARRAY_STORAGE	label	far
	org	0039h
	public	OV@ALLOC_ARRAY_SEGMENTS
OV@ALLOC_ARRAY_SEGMENTS	label	far
	org	003Eh
	public	OV@NEW_FUNCTION_TYPE
OV@NEW_FUNCTION_TYPE	label	far
	org	0066h
	public	OV@TYPE_RECORDS_COMPATIBLE
OV@TYPE_RECORDS_COMPATIBLE	label	far
	org	0070h
	public	OV@RESERVE_ARRAY_REMAINDER
OV@RESERVE_ARRAY_REMAINDER	label	far
	org	0075h
	public	OV@ADVANCE_IF_SEGMENT_FULL
OV@ADVANCE_IF_SEGMENT_FULL	label	far
	org	007Fh
	public	OV@MAKE_ENUM_TYPE
OV@MAKE_ENUM_TYPE	label	far
X0440	ends
X0450	segment at 0450h
	org	0000h
	public	CPP_REGION_START_MARK
CPP_REGION_START_MARK	label	far
X0450	ends
X0458	segment at 0458h
	org	0020h
	public	OV@CLEAR_BACKEND_STATE
OV@CLEAR_BACKEND_STATE	label	far
	org	0025h
	public	OV@SHUT_DOWN_BACKEND
OV@SHUT_DOWN_BACKEND	label	far
	org	002Ah
	public	OV@INIT_BACKEND
OV@INIT_BACKEND	label	far
X0458	ends
X0460	segment at 0460h
	org	0020h
	public	OV@INIT_CODEGEN_POOLS
OV@INIT_CODEGEN_POOLS	label	far
X0460	ends
X0470	segment at 0470h
	org	0020h
	public	OV@EMIT_CODE_BYTE
OV@EMIT_CODE_BYTE	label	far
	org	0025h
	public	OV@OPEN_OUTPUT_FILE
OV@OPEN_OUTPUT_FILE	label	far
	org	0048h
	public	OV@ADD_NAMED_FIXUP
OV@ADD_NAMED_FIXUP	label	far
	org	005Ch
	public	OV@EMIT_CODE_WORD
OV@EMIT_CODE_WORD	label	far
X0470	ends
X0480	segment at 0480h
	org	0025h
	public	OV@OBJ_PUT_NAME
OV@OBJ_PUT_NAME	label	far
	org	002Ah
	public	OV@OBJ_QUEUE_WORD
OV@OBJ_QUEUE_WORD	label	far
	org	002Fh
	public	OV@OBJ_RESET_RECORD
OV@OBJ_RESET_RECORD	label	far
	org	0034h
	public	OV@OBJ_PUT_BYTE
OV@OBJ_PUT_BYTE	label	far
	org	0039h
	public	OV@OBJ_RECORD_LENGTH
OV@OBJ_RECORD_LENGTH	label	far
	org	003Eh
	public	OV@OBJ_WRITE_RECORD
OV@OBJ_WRITE_RECORD	label	far
	org	0048h
	public	OV@OBJ_FLUSH_QUEUED_WORDS
OV@OBJ_FLUSH_QUEUED_WORDS	label	far
	org	004Dh
	public	OV@OBJ_PUT_INDEX
OV@OBJ_PUT_INDEX	label	far
	org	0052h
	public	OV@OBJ_RECORD_BUFFER
OV@OBJ_RECORD_BUFFER	label	far
	org	005Ch
	public	OV@OBJ_WRITE_MODULE_HEADER
OV@OBJ_WRITE_MODULE_HEADER	label	far
	org	0061h
	public	OV@OBJ_WRITE_FILE_ENTRY
OV@OBJ_WRITE_FILE_ENTRY	label	far
	org	0066h
	public	OV@OBJ_PUT_WORD
OV@OBJ_PUT_WORD	label	far
X0480	ends
X0488	segment at 0488h
	org	0020h
	public	OV@ADD_RELOCATION
OV@ADD_RELOCATION	label	far
	org	0025h
	public	OV@DEFINE_SEGMENT_FIXED_ID
OV@DEFINE_SEGMENT_FIXED_ID	label	far
	org	002Fh
	public	OV@EMIT_DATA_BYTE
OV@EMIT_DATA_BYTE	label	far
	org	0034h
	public	OV@SET_SYMBOL_AT_CURRENT_POS
OV@SET_SYMBOL_AT_CURRENT_POS	label	far
	org	0039h
	public	OV@SELECT_SEGMENT
OV@SELECT_SEGMENT	label	far
	org	0043h
	public	OV@EMIT_WORD_RELOC
OV@EMIT_WORD_RELOC	label	far
	org	004Dh
	public	OV@EMIT_DWORD_RELOC
OV@EMIT_DWORD_RELOC	label	far
	org	0057h
	public	OV@ANY_SEGMENT_HAS_DATA
OV@ANY_SEGMENT_HAS_DATA	label	far
	org	005Ch
	public	OV@CURRENT_SEGMENT_SIZE
OV@CURRENT_SEGMENT_SIZE	label	far
	org	0061h
	public	OV@FIND_SEGMENT
OV@FIND_SEGMENT	label	far
	org	0066h
	public	OV@DEFINE_SEGMENT
OV@DEFINE_SEGMENT	label	far
X0488	ends
X0490	segment at 0490h
	org	0020h
	public	OV@INIT_FUNCTION_STATE
OV@INIT_FUNCTION_STATE	label	far
	org	0025h
	public	OV@INVERT_COMPARE_OP
OV@INVERT_COMPARE_OP	label	far
	org	002Ah
	public	OV@MIRROR_COMPARE_OP
OV@MIRROR_COMPARE_OP	label	far
	org	002Fh
	public	OV@NEW_ASM_STATEMENT_BLOCK
OV@NEW_ASM_STATEMENT_BLOCK	label	far
	org	0034h
	public	OV@NEW_JUMP_BLOCK
OV@NEW_JUMP_BLOCK	label	far
	org	0039h
	public	OV@NEW_LABEL
OV@NEW_LABEL	label	far
	org	003Eh
	public	OV@LABEL_REGISTER_NEED
OV@LABEL_REGISTER_NEED	label	far
	org	0043h
	public	OV@APPEND_BLOCK_CHAIN
OV@APPEND_BLOCK_CHAIN	label	far
	org	0048h
	public	OV@NEW_BRANCH_BLOCK
OV@NEW_BRANCH_BLOCK	label	far
	org	004Dh
	public	OV@JOIN_BLOCK_CHAINS
OV@JOIN_BLOCK_CHAINS	label	far
	org	0052h
	public	OV@SET_BLOCK_1C_FLAG_1
OV@SET_BLOCK_1C_FLAG_1	label	far
	org	0057h
	public	OV@SPLICE_BLOCK_CHAIN
OV@SPLICE_BLOCK_CHAIN	label	far
	org	005Ch
	public	OV@NEW_RETURN_JUMP_BLOCK
OV@NEW_RETURN_JUMP_BLOCK	label	far
	org	0061h
	public	OV@NEW_BLOCK
OV@NEW_BLOCK	label	far
	org	0066h
	public	OV@SET_SWITCH_BLOCK_INFO
OV@SET_SWITCH_BLOCK_INFO	label	far
	org	006Bh
	public	OV@NEW_SCOPE_EXIT_BLOCK
OV@NEW_SCOPE_EXIT_BLOCK	label	far
	org	0070h
	public	OV@NEW_SWITCH_BLOCK
OV@NEW_SWITCH_BLOCK	label	far
	org	0075h
	public	OV@NEW_EXPRESSION_BLOCK
OV@NEW_EXPRESSION_BLOCK	label	far
	org	007Ah
	public	OV@NEW_SCOPE_ENTER_BLOCK
OV@NEW_SCOPE_ENTER_BLOCK	label	far
	org	007Fh
	public	OV@FINISH_FUNCTION_BLOCKS
OV@FINISH_FUNCTION_BLOCKS	label	far
X0490	ends
X0498	segment at 0498h
	org	0020h
	public	OV@NEW_CONSTANT_NODE
OV@NEW_CONSTANT_NODE	label	far
	org	0025h
	public	OV@NEW_PLAIN_CODE_NODE
OV@NEW_PLAIN_CODE_NODE	label	far
	org	002Ah
	public	OV@NEW_CODE_NODE
OV@NEW_CODE_NODE	label	far
	org	002Fh
	public	OV@MARK_VARIABLE_ACCESS
OV@MARK_VARIABLE_ACCESS	label	far
	org	0034h
	public	OV@NEW_VARIABLE_NODE
OV@NEW_VARIABLE_NODE	label	far
X0498	ends
X04A0	segment at 04A0h
	org	0020h
	public	OV@EMIT_TEST_ZERO
OV@EMIT_TEST_ZERO	label	far
	org	0025h
	public	OV@EMIT_RETURN_VALUE
OV@EMIT_RETURN_VALUE	label	far
	org	002Ah
	public	OV@EMIT_COMPARE
OV@EMIT_COMPARE	label	far
	org	0034h
	public	OV@GENERATE_EXPRESSION
OV@GENERATE_EXPRESSION	label	far
	org	003Eh
	public	OV@SEGMENT_REGISTER_CODE_4A0
OV@SEGMENT_REGISTER_CODE_4A0	label	far
	org	0048h
	public	OV@EMIT_STACK_CHECK
OV@EMIT_STACK_CHECK	label	far
	org	004Dh
	public	OV@PUSH_STRUCT_VALUE
OV@PUSH_STRUCT_VALUE	label	far
X04A0	ends
X04A8	segment at 04A8h
	org	0020h
	public	OV@MERGE_DUPLICATE_BYTES
OV@MERGE_DUPLICATE_BYTES	label	far
	org	0025h
	public	OV@BYTE_POOL_LENGTH
OV@BYTE_POOL_LENGTH	label	far
	org	002Ah
	public	OV@EMIT_VALUE
OV@EMIT_VALUE	label	far
X04A8	ends
X04B8	segment at 04B8h
	org	002Ah
	public	OV@GENERATE_FUNCTION_CODE
OV@GENERATE_FUNCTION_CODE	label	far
X04B8	ends
X04C0	segment at 04C0h
	org	0020h
	public	OV@EMIT_SWITCH_TABLES
OV@EMIT_SWITCH_TABLES	label	far
	org	0025h
	public	OV@LOWER_SWITCH
OV@LOWER_SWITCH	label	far
X04C0	ends
X04C8	segment at 04C8h
	org	0020h
	public	OV@START_NEXT_FRAGMENT
OV@START_NEXT_FRAGMENT	label	far
	org	0025h
	public	OV@BEGIN_CODE_STREAM
OV@BEGIN_CODE_STREAM	label	far
	org	002Ah
	public	OV@ADD_JUMP
OV@ADD_JUMP	label	far
	org	002Fh
	public	OV@ADD_FIXUP
OV@ADD_FIXUP	label	far
	org	0034h
	public	OV@INSERT_NODE_MARK_FRAGMENT
OV@INSERT_NODE_MARK_FRAGMENT	label	far
	org	003Eh
	public	OV@EMIT_ASM_STATEMENT
OV@EMIT_ASM_STATEMENT	label	far
	org	0043h
	public	OV@PUT_CODE_CHAR
OV@PUT_CODE_CHAR	label	far
	org	004Dh
	public	OV@DEFINE_LABEL
OV@DEFINE_LABEL	label	far
	org	0052h
	public	OV@PUT_CODE_STRING
OV@PUT_CODE_STRING	label	far
	org	0057h
	public	OV@SHRINK_JUMPS_AND_EMIT
OV@SHRINK_JUMPS_AND_EMIT	label	far
	org	0066h
	public	OV@PUT_FAR_STRING
OV@PUT_FAR_STRING	label	far
X04C8	ends
X04D0	segment at 04D0h
	org	0020h
	public	OV@TALLY_WEIGHTED_USES
OV@TALLY_WEIGHTED_USES	label	far
X04D0	ends
X04D8	segment at 04D8h
	org	0020h
	public	OV@BYTE_REGISTERS_MASK
OV@BYTE_REGISTERS_MASK	label	far
	org	0025h
	public	OV@IS_MARKED_MEM_OPERAND
OV@IS_MARKED_MEM_OPERAND	label	far
	org	002Ah
	public	OV@SIMPLIFY_ZERO_CONST_INSNS
OV@SIMPLIFY_ZERO_CONST_INSNS	label	far
	org	002Fh
	public	OV@RESERVE_ALL_REGISTERS
OV@RESERVE_ALL_REGISTERS	label	far
	org	0034h
	public	OV@RESTORE_RESERVED_REGISTERS
OV@RESTORE_RESERVED_REGISTERS	label	far
	org	0039h
	public	OV@BLOCK_FREE_REGISTERS
OV@BLOCK_FREE_REGISTERS	label	far
	org	003Eh
	public	OV@IS_LONG_MEM_PAIR
OV@IS_LONG_MEM_PAIR	label	far
	org	0043h
	public	OV@REGISTER_HINT_CODE
OV@REGISTER_HINT_CODE	label	far
	org	0048h
	public	OV@MAP_SEGMENTS_MARK_OPERANDS
OV@MAP_SEGMENTS_MARK_OPERANDS	label	far
	org	004Dh
	public	OV@FREE_REGISTER_MASK
OV@FREE_REGISTER_MASK	label	far
	org	0052h
	public	OV@REGISTER_CLASS_FOR_SIZE
OV@REGISTER_CLASS_FOR_SIZE	label	far
	org	0057h
	public	OV@IS_OP_97_98_OR_LONG_PAIR
OV@IS_OP_97_98_OR_LONG_PAIR	label	far
	org	005Ch
	public	OV@ALL_REGISTERS_MASK
OV@ALL_REGISTERS_MASK	label	far
X04D8	ends
X04E0	segment at 04E0h
	org	0020h
	public	OV@ASSIGN_REGISTER_VARIABLES
OV@ASSIGN_REGISTER_VARIABLES	label	far
	org	0025h
	public	OV@RELEASE_VARIABLE_TABLE
OV@RELEASE_VARIABLE_TABLE	label	far
	org	002Ah
	public	OV@FIND_OR_ADD_VARIABLE
OV@FIND_OR_ADD_VARIABLE	label	far
X04E0	ends
X04E8	segment at 04E8h
	org	0025h
	public	OV@GET_ASSIGNED_REGISTER
OV@GET_ASSIGNED_REGISTER	label	far
	org	002Fh
	public	OV@ALLOCATE_REGISTERS
OV@ALLOCATE_REGISTERS	label	far
X04E8	ends
X04F0	segment at 04F0h
	org	0020h
	public	OV@EMIT_SAVED_REG_PUSHES
OV@EMIT_SAVED_REG_PUSHES	label	far
	org	002Ah
	public	OV@POP_EVAL_STACK_OPERANDS
OV@POP_EVAL_STACK_OPERANDS	label	far
	org	002Fh
	public	OV@RESOLVE_STACK_BALANCE
OV@RESOLVE_STACK_BALANCE	label	far
	org	0034h
	public	OV@SPILL_EVAL_STACK_TO_TEMPS
OV@SPILL_EVAL_STACK_TO_TEMPS	label	far
	org	0039h
	public	OV@EMIT_SAVED_REG_POPS
OV@EMIT_SAVED_REG_POPS	label	far
	org	003Eh
	public	OV@REMAP_JUMP_KIND
OV@REMAP_JUMP_KIND	label	far
	org	0043h
	public	OV@PUSH_EVAL_STACK
OV@PUSH_EVAL_STACK	label	far
	org	0048h
	public	OV@GEN_FLOAT_POSTINC_DEC
OV@GEN_FLOAT_POSTINC_DEC	label	far
	org	004Dh
	public	OV@PUSH_FLOAT_ARGUMENT
OV@PUSH_FLOAT_ARGUMENT	label	far
	org	0057h
	public	OV@EMIT_FPU_OP_ON_OPERAND
OV@EMIT_FPU_OP_ON_OPERAND	label	far
	org	005Ch
	public	OV@SWAP_OPERAND_OPCODE
OV@SWAP_OPERAND_OPCODE	label	far
	org	0061h
	public	OV@RESET_TEMP_POOL
OV@RESET_TEMP_POOL	label	far
	org	0070h
	public	OV@FPU_STACK_OPERAND_OR_ZERO
OV@FPU_STACK_OPERAND_OR_ZERO	label	far
	org	007Ah
	public	OV@GEN_FPU_COMPARE
OV@GEN_FPU_COMPARE	label	far
X04F0	ends
X04F8	segment at 04F8h
	org	0020h
	public	OV@EMIT_PROLOGUE
OV@EMIT_PROLOGUE	label	far
	org	0025h
	public	OV@EMIT_EPILOGUE
OV@EMIT_EPILOGUE	label	far
	org	002Ah
	public	OV@ASSIGN_PARAM_OFFSETS
OV@ASSIGN_PARAM_OFFSETS	label	far
	org	002Fh
	public	OV@ASSIGN_LOCAL_OFFSETS
OV@ASSIGN_LOCAL_OFFSETS	label	far
	org	0034h
	public	OV@CLEAR_VARIABLE_TABLE
OV@CLEAR_VARIABLE_TABLE	label	far
	org	0039h
	public	OV@COMPUTE_PARAMS_SIZE
OV@COMPUTE_PARAMS_SIZE	label	far
X04F8	ends
X0500	segment at 0500h
	org	0020h
	public	OV@FIND_NODE_BY_SERIAL
OV@FIND_NODE_BY_SERIAL	label	far
	org	0025h
	public	OV@CLONE_NODE_KEEP_SERIAL
OV@CLONE_NODE_KEEP_SERIAL	label	far
	org	002Ah
	public	OV@CLONE_NODE_NEW_SERIAL
OV@CLONE_NODE_NEW_SERIAL	label	far
	org	002Fh
	public	OV@NEW_SERIAL_NODE
OV@NEW_SERIAL_NODE	label	far
X0500	ends
X0508	segment at 0508h
	org	0020h
	public	OV@EMIT_INSN_STACK_REG
OV@EMIT_INSN_STACK_REG	label	far
	org	0025h
	public	OV@EMIT_INSN_NO_OPERANDS
OV@EMIT_INSN_NO_OPERANDS	label	far
	org	002Ah
	public	OV@EMIT_INSN_NODE
OV@EMIT_INSN_NODE	label	far
	org	002Fh
	public	OV@EMIT_INSN_REG
OV@EMIT_INSN_REG	label	far
	org	0034h
	public	OV@EMIT_INSN_LOCAL
OV@EMIT_INSN_LOCAL	label	far
	org	0039h
	public	OV@EMIT_INSN_REG_STACK
OV@EMIT_INSN_REG_STACK	label	far
	org	003Eh
	public	OV@EMIT_INSN_NODE_IMM
OV@EMIT_INSN_NODE_IMM	label	far
	org	0043h
	public	OV@EMIT_INSN_NODE_NODE
OV@EMIT_INSN_NODE_NODE	label	far
	org	0048h
	public	OV@EMIT_INSN_NODE_REG
OV@EMIT_INSN_NODE_REG	label	far
	org	004Dh
	public	OV@EMIT_INSN_REG_IMM
OV@EMIT_INSN_REG_IMM	label	far
	org	0052h
	public	OV@EMIT_INSN_REG_NODE
OV@EMIT_INSN_REG_NODE	label	far
	org	0057h
	public	OV@EMIT_INSN_REG_REG
OV@EMIT_INSN_REG_REG	label	far
	org	005Ch
	public	OV@INVERT_JUMP_KIND
OV@INVERT_JUMP_KIND	label	far
X0508	ends
X0510	segment at 0510h
	org	0020h
	public	OV@EMIT_FUNCTION_BODY
OV@EMIT_FUNCTION_BODY	label	far
X0510	ends
X0518	segment at 0518h
	org	0000h
	public	C_REGION_END_MARK
C_REGION_END_MARK	label	far
X0518	ends
X051F	segment at 051Fh
	org	0020h
	public	OV@FIND_NAMED_FUNCTION_PREPARED
OV@FIND_NAMED_FUNCTION_PREPARED	label	far
	org	0025h
	public	OV@EVAL_CONSTANT_CONDITION
OV@EVAL_CONSTANT_CONDITION	label	far
X051F	ends
X0520	segment at 0520h
	org	0000h
	public	CPP_REGION_END_MARK
CPP_REGION_END_MARK	label	far
X0520	ends
X0528	segment at 0528h
	org	0020h
	public	OV@TRY_PCH_LOAD
OV@TRY_PCH_LOAD	label	far
	org	0025h
	public	OV@SAVE_WARNING_SWITCH
OV@SAVE_WARNING_SWITCH	label	far
	org	002Ah
	public	OV@ADD_PCH_DEPENDENCY
OV@ADD_PCH_DEPENDENCY	label	far
	org	002Fh
	public	OV@CONTEXT_DIAGNOSTIC
OV@CONTEXT_DIAGNOSTIC	label	far
	org	0034h
	public	OV@SAVE_OPTION_STRING
OV@SAVE_OPTION_STRING	label	far
	org	0039h
	public	OV@REPLAY_PREAMBLE
OV@REPLAY_PREAMBLE	label	far
	org	003Eh
	public	OV@INIT_PCH_STATE
OV@INIT_PCH_STATE	label	far
X0528	ends
X0530	segment at 0530h
	org	0020h
	public	OV@REWRITE_FOR_REFERENCE_BIND
OV@REWRITE_FOR_REFERENCE_BIND	label	far
	org	0025h
	public	OV@CONVERT_DERIVED_TO_BASE
OV@CONVERT_DERIVED_TO_BASE	label	far
	org	002Ah
	public	OV@GET_BASE_OFFSET
OV@GET_BASE_OFFSET	label	far
	org	002Fh
	public	OV@CONVERT_BASE_TO_DERIVED
OV@CONVERT_BASE_TO_DERIVED	label	far
	org	0034h
	public	OV@CONSTRUCT_TEMP_OBJECT
OV@CONSTRUCT_TEMP_OBJECT	label	far
	org	0039h
	public	OV@MAKE_REFERENCE
OV@MAKE_REFERENCE	label	far
	org	003Eh
	public	OV@ADJUST_MEMBER_FUNC_PTR_BASE
OV@ADJUST_MEMBER_FUNC_PTR_BASE	label	far
	org	0043h
	public	OV@ADJUST_NODE_BASE_OFFSET
OV@ADJUST_NODE_BASE_OFFSET	label	far
	org	0048h
	public	OV@DEREF_REFERENCE_EXPR
OV@DEREF_REFERENCE_EXPR	label	far
	org	004Dh
	public	OV@IS_OBJECT_RVALUE
OV@IS_OBJECT_RVALUE	label	far
X0530	ends
X0538	segment at 0538h
	org	0020h
	public	OV@INIT_VECTOR_ELEMENTS
OV@INIT_VECTOR_ELEMENTS	label	far
	org	0025h
	public	OV@BUILD_SPECIAL_MEMBER_BODY
OV@BUILD_SPECIAL_MEMBER_BODY	label	far
X0538	ends
X0540	segment at 0540h
	org	0020h
	public	OV@IS_FRIEND
OV@IS_FRIEND	label	far
	org	0025h
	public	OV@FIND_MEMBER_REPORT
OV@FIND_MEMBER_REPORT	label	far
	org	002Ah
	public	OV@FIND_MEMBER_IN_BASES
OV@FIND_MEMBER_IN_BASES	label	far
	org	002Fh
	public	OV@SYMBOL_ACCESSIBLE
OV@SYMBOL_ACCESSIBLE	label	far
	org	0034h
	public	OV@MEMBER_ACCESSIBLE
OV@MEMBER_ACCESSIBLE	label	far
	org	0039h
	public	OV@FIND_MEMBER_QUIET
OV@FIND_MEMBER_QUIET	label	far
	org	003Eh
	public	OV@ACCESS_MODE_VIA_BASES_FAR
OV@ACCESS_MODE_VIA_BASES_FAR	label	far
X0540	ends
X0558	segment at 0558h
	org	002Fh
	public	OV@RESOLVE_JUMP_TARGETS_STUB
OV@RESOLVE_JUMP_TARGETS_STUB	label	far
	org	0034h
	public	OV@OPTIMIZE_JUMPS
OV@OPTIMIZE_JUMPS	label	far
X0558	ends
X0560	segment at 0560h
	org	0020h
	public	OV@CROSS_JUMP_PASS_STUB
OV@CROSS_JUMP_PASS_STUB	label	far
X0560	ends
X0568	segment at 0568h
	org	0020h
	public	OV@ELIMINATE_REDUNDANT_LOADS
OV@ELIMINATE_REDUNDANT_LOADS	label	far
X0568	ends
X0578	segment at 0578h
	org	0020h
	public	OV@EMIT_INITIALIZER_VALUE_FAR
OV@EMIT_INITIALIZER_VALUE_FAR	label	far
X0578	ends
X0580	segment at 0580h
	org	0020h
	public	OV@REFINE_KIND_10_OPERAND_STUB
OV@REFINE_KIND_10_OPERAND_STUB	label	far
	org	0025h
	public	OV@CODE_OP_FOR_NODE
OV@CODE_OP_FOR_NODE	label	far
X0580	ends
X0588	segment at 0588h
	org	0020h
	public	OV@GENERATE_BITFIELD_INC_DEC
OV@GENERATE_BITFIELD_INC_DEC	label	far
	org	0025h
	public	OV@GENERATE_BITFIELD_STORE
OV@GENERATE_BITFIELD_STORE	label	far
	org	002Fh
	public	OV@GENERATE_BITFIELD_OP_ASSIGN
OV@GENERATE_BITFIELD_OP_ASSIGN	label	far
	org	0034h
	public	OV@GENERATE_BITFIELD_LOAD
OV@GENERATE_BITFIELD_LOAD	label	far
X0588	ends
X058F	segment at 058Fh
	org	0025h
	public	OV@BEGIN_BACKEND_PHASE
OV@BEGIN_BACKEND_PHASE	label	far
	org	002Ah
	public	OV@END_SESSION
OV@END_SESSION	label	far
X058F	ends
X0590	segment at 0590h
	org	0020h
	public	OV@GENERATE_CALL
OV@GENERATE_CALL	label	far
X0590	ends
X0598	segment at 0598h
	org	0034h
	public	OV@CREATE_ASM_OUTPUT_FAR
OV@CREATE_ASM_OUTPUT_FAR	label	far
	org	0039h
	public	OV@EMIT_HEX_BYTE
OV@EMIT_HEX_BYTE	label	far
	org	003Eh
	public	OV@EMIT_COMM_DECLARATION
OV@EMIT_COMM_DECLARATION	label	far
	org	0043h
	public	OV@EMIT_GROUP_PREFIX
OV@EMIT_GROUP_PREFIX	label	far
	org	0070h
	public	OV@EMIT_ASM_HEADER_FAR
OV@EMIT_ASM_HEADER_FAR	label	far
X0598	ends
X059F	segment at 059Fh
	org	0020h
	public	OV@PARSE_ASM_MEMBER
OV@PARSE_ASM_MEMBER	label	far
	org	0025h
	public	OV@PARSE_ASM_JUMP_LABEL
OV@PARSE_ASM_JUMP_LABEL	label	far
	org	002Fh
	public	OV@ENCODE_ASM_SYMBOL_ALT
OV@ENCODE_ASM_SYMBOL_ALT	label	far
X059F	ends
X05A0	segment at 05A0h
	org	0025h
	public	OV@EMIT_SIGNED_DECIMAL
OV@EMIT_SIGNED_DECIMAL	label	far
	org	0034h
	public	OV@EMIT_DECIMAL
OV@EMIT_DECIMAL	label	far
	org	003Eh
	public	OV@EMIT_PROC_BEGIN
OV@EMIT_PROC_BEGIN	label	far
X05A0	ends
X05A8	segment at 05A8h
	org	0020h
	public	OV@CHECK_EMIT_ARGUMENTS
OV@CHECK_EMIT_ARGUMENTS	label	far
	org	0025h
	public	OV@GENERATE_INTRINSIC_CALL_STUB
OV@GENERATE_INTRINSIC_CALL_STUB	label	far
X05A8	ends
X060F	segment at 060Fh
	org	0000h
	public	BCC_MESSAGE_IMAGE
BCC_MESSAGE_IMAGE	label	far
X060F	ends
X064F	segment at 064Fh
	org	0020h
	public	OV@FOLD_ADD_UNSIGNED
OV@FOLD_ADD_UNSIGNED	label	far
	org	0025h
	public	OV@FOLD_OR_LONG
OV@FOLD_OR_LONG	label	far
	org	002Ah
	public	OV@FOLD_ADD_SIGNED
OV@FOLD_ADD_SIGNED	label	far
	org	002Fh
	public	OV@FOLD_AND_LONG
OV@FOLD_AND_LONG	label	far
	org	0034h
	public	OV@FOLD_XOR_LONG
OV@FOLD_XOR_LONG	label	far
	org	0039h
	public	OV@FOLD_DIV_UNSIGNED
OV@FOLD_DIV_UNSIGNED	label	far
	org	003Eh
	public	OV@FOLD_SUB_UNSIGNED
OV@FOLD_SUB_UNSIGNED	label	far
	org	0043h
	public	OV@FOLD_MUL_UNSIGNED
OV@FOLD_MUL_UNSIGNED	label	far
	org	0048h
	public	OV@FOLD_MOD_UNSIGNED
OV@FOLD_MOD_UNSIGNED	label	far
	org	004Dh
	public	OV@FOLD_SHIFT_UNSIGNED
OV@FOLD_SHIFT_UNSIGNED	label	far
	org	0052h
	public	OV@NO_REAL_FOLD
OV@NO_REAL_FOLD	label	far
	org	0057h
	public	OV@FOLD_SHIFT_SIGNED
OV@FOLD_SHIFT_SIGNED	label	far
	org	005Ch
	public	OV@FOLD_DIV_SIGNED
OV@FOLD_DIV_SIGNED	label	far
	org	0066h
	public	OV@FOLD_SUB_SIGNED
OV@FOLD_SUB_SIGNED	label	far
	org	006Bh
	public	OV@FOLD_MUL_SIGNED
OV@FOLD_MUL_SIGNED	label	far
	org	0070h
	public	OV@FOLD_MOD_SIGNED
OV@FOLD_MOD_SIGNED	label	far
X064F	ends
X068F	segment at 068Fh
	org	0025h
	public	OV@BCC_REVERSE_PATHS
OV@BCC_REVERSE_PATHS	label	far
	org	004Dh
	public	OV@APPLY_OPTION_68F
OV@APPLY_OPTION_68F	label	far
X068F	ends
X06AF	segment at 06AFh
	org	0034h
	public	OV@SCAN_EMPTY
OV@SCAN_EMPTY	label	far
	org	0052h
	public	OV@SCAN_EMIT
OV@SCAN_EMIT	label	far
X06AF	ends
X06EF	segment at 06EFh
	org	002Ah
	public	OV@RUN_LINKER
OV@RUN_LINKER	label	far
	org	002Fh
	public	OV@EXPAND_RESPONSE_FILES
OV@EXPAND_RESPONSE_FILES	label	far
	org	0034h
	public	OV@ADD_DEFAULT_EXTENSION
OV@ADD_DEFAULT_EXTENSION	label	far
	org	0039h
	public	OV@PROCESS_FILE_ARGUMENT
OV@PROCESS_FILE_ARGUMENT	label	far
	org	0043h
	public	OV@FATAL_EXIT
OV@FATAL_EXIT	label	far
X06EF	ends
X070F	segment at 070Fh
	org	0020h
	public	OV@READ_CONFIG_AND_ARGS
OV@READ_CONFIG_AND_ARGS	label	far
X070F	ends
X072F	segment at 072Fh
	org	0020h
	public	OV@CODE_MASK
OV@CODE_MASK	label	far
X072F	ends
X073F	segment at 073Fh
	org	0020h
	public	OV@DEBUG_NUMBERS
OV@DEBUG_NUMBERS	label	far
	org	0025h
	public	OV@EMIT_SYMBOL_SPELLING
OV@EMIT_SYMBOL_SPELLING	label	far
	org	002Ah
	public	OV@DUMP_ALL
OV@DUMP_ALL	label	far
X073F	ends
X074F	segment at 074Fh
	org	0020h
	public	OV@EMIT_EXTDEF_PUBDEF_RECORDS
OV@EMIT_EXTDEF_PUBDEF_RECORDS	label	far
X074F	ends
X075F	segment at 075Fh
	org	0020h
	public	OV@NEW_BITFIELD_NODE_ALT
OV@NEW_BITFIELD_NODE_ALT	label	far
	org	0025h
	public	OV@BCC_NODE_MODE
OV@BCC_NODE_MODE	label	far
	org	002Ah
	public	OV@TREE_HAS_SIDE_EFFECTS_ALT
OV@TREE_HAS_SIDE_EFFECTS_ALT	label	far
	org	002Fh
	public	OV@BCC_NODE_CONVERT
OV@BCC_NODE_CONVERT	label	far
	org	0034h
	public	OV@BCC_NODE_BINARY
OV@BCC_NODE_BINARY	label	far
	org	0039h
	public	OV@EXPAND_COMPOUND_ASSIGN_ALT
OV@EXPAND_COMPOUND_ASSIGN_ALT	label	far
	org	003Eh
	public	OV@BCC_NODE_RESET
OV@BCC_NODE_RESET	label	far
	org	0043h
	public	OV@BCC_NODE_INTEGER
OV@BCC_NODE_INTEGER	label	far
X075F	ends
X076F	segment at 076Fh
	org	0020h
	public	OV@BCC_NAME_COMPARE
OV@BCC_NAME_COMPARE	label	far
X076F	ends
X07BF	segment at 07BFh
	org	0020h
	public	OV@EMIT_DEBUG_SCOPE_SYMBOLS
OV@EMIT_DEBUG_SCOPE_SYMBOLS	label	far
	org	0025h
	public	OV@DEBUG_FLUSH
OV@DEBUG_FLUSH	label	far
	org	002Ah
	public	OV@EMIT_DEBUG_GLOBALS
OV@EMIT_DEBUG_GLOBALS	label	far
	org	003Eh
	public	OV@TYPE_EMIT_FINISH
OV@TYPE_EMIT_FINISH	label	far
X07BF	ends
X07CF	segment at 07CFh
	org	0000h
	public	INIT_REGION_START_MARK
INIT_REGION_START_MARK	label	far
X07CF	ends
X07DF	segment at 07DFh
	org	002Fh
	public	OV@POOL_ALLOC_7DF
OV@POOL_ALLOC_7DF	label	far
X07DF	ends
X07EF	segment at 07EFh
	org	0000h
	public	INIT_END_C_START_MARK
INIT_END_C_START_MARK	label	far
X07EF	ends
X07FF	segment at 07FFh
	org	0025h
	public	OV@FINISH_COMPILATION
OV@FINISH_COMPILATION	label	far
	org	002Ah
	public	OV@BEGIN_BACKEND_OUTPUT
OV@BEGIN_BACKEND_OUTPUT	label	far
X07FF	ends
X081F	segment at 081Fh
	org	0034h
	public	OV@STBIN10
OV@STBIN10	label	far
	org	0043h
	public	OV@STCVTD
OV@STCVTD	label	far
X081F	ends
X082F	segment at 082Fh
	org	0020h
	public	OV@PARSE_PP_IF_EXPRESSION
OV@PARSE_PP_IF_EXPRESSION	label	far
	org	0025h
	public	OV@FIND_NAMED_FUNCTION
OV@FIND_NAMED_FUNCTION	label	far
X082F	ends
X084F	segment at 084Fh
	org	0020h
	public	OV@SET_SYMBOL_FLAG_20
OV@SET_SYMBOL_FLAG_20	label	far
	org	002Fh
	public	OV@GET_SYMBOL_WORD_10
OV@GET_SYMBOL_WORD_10	label	far
	org	0039h
	public	OV@SET_SYMBOL_OFFSET
OV@SET_SYMBOL_OFFSET	label	far
	org	0043h
	public	OV@SET_SYMBOL_SEGMENT
OV@SET_SYMBOL_SEGMENT	label	far
	org	0048h
	public	OV@SET_SYMBOL_WORD_10
OV@SET_SYMBOL_WORD_10	label	far
	org	004Dh
	public	OV@GET_SYMBOL_KIND
OV@GET_SYMBOL_KIND	label	far
	org	0052h
	public	OV@GET_SYMBOL_TYPE
OV@GET_SYMBOL_TYPE	label	far
	org	0057h
	public	OV@GET_STRING_LITERAL_SYMBOL
OV@GET_STRING_LITERAL_SYMBOL	label	far
	org	005Ch
	public	OV@GET_SYMBOL_OFFSET
OV@GET_SYMBOL_OFFSET	label	far
	org	0061h
	public	OV@SET_SYMBOL_SEGMENT_FLAGGED
OV@SET_SYMBOL_SEGMENT_FLAGGED	label	far
	org	006Bh
	public	OV@DECLARE_NAMED_GLOBAL
OV@DECLARE_NAMED_GLOBAL	label	far
	org	0070h
	public	OV@SYMBOL_ELEMENT_KIND
OV@SYMBOL_ELEMENT_KIND	label	far
	org	0075h
	public	OV@GET_SYMBOL_SEGMENT
OV@GET_SYMBOL_SEGMENT	label	far
	org	008Eh
	public	OV@DECLARE_UNNAMED_SYMBOL
OV@DECLARE_UNNAMED_SYMBOL	label	far
X084F	ends
X086F	segment at 086Fh
	org	002Ah
	public	OV@NEW_EXPR_NODE
OV@NEW_EXPR_NODE	label	far
	org	002Fh
	public	OV@EXPAND_COMPOUND_ASSIGN
OV@EXPAND_COMPOUND_ASSIGN	label	far
	org	0048h
	public	OV@RESET_EXPR_POOL
OV@RESET_EXPR_POOL	label	far
	org	004Dh
	public	OV@NEW_CONSTANT_EXPR
OV@NEW_CONSTANT_EXPR	label	far
	org	0052h
	public	OV@NEW_BITFIELD_NODE
OV@NEW_BITFIELD_NODE	label	far
	org	0057h
	public	OV@NEW_EXPR_NODE_MODE
OV@NEW_EXPR_NODE_MODE	label	far
	org	005Ch
	public	OV@TREE_HAS_SIDE_EFFECTS
OV@TREE_HAS_SIDE_EFFECTS	label	far
	org	0066h
	public	OV@EXPAND_POST_INC_DEC
OV@EXPAND_POST_INC_DEC	label	far
X086F	ends
X089F	segment at 089Fh
	org	0034h
	public	OV@GET_TYPE_KIND
OV@GET_TYPE_KIND	label	far
	org	0043h
	public	OV@GET_TYPE_QUALIFIERS
OV@GET_TYPE_QUALIFIERS	label	far
	org	0048h
	public	OV@TYPE_ALIGNMENT_OR_HUGE_PAD
OV@TYPE_ALIGNMENT_OR_HUGE_PAD	label	far
	org	004Dh
	public	OV@GET_TYPE_FLAGS
OV@GET_TYPE_FLAGS	label	far
	org	0052h
	public	OV@GET_TYPE_FLAGS_ALT
OV@GET_TYPE_FLAGS_ALT	label	far
	org	0057h
	public	OV@COUNT_PARAMETERS
OV@COUNT_PARAMETERS	label	far
	org	005Ch
	public	OV@SIZE_OF_TYPE_CHECKED
OV@SIZE_OF_TYPE_CHECKED	label	far
	org	0061h
	public	OV@IS_BASED_POINTER
OV@IS_BASED_POINTER	label	far
	org	006Bh
	public	OV@BCC_INTEGER_COERCE
OV@BCC_INTEGER_COERCE	label	far
	org	007Ah
	public	OV@KIND_TIMES_10
OV@KIND_TIMES_10	label	far
X089F	ends
X08AF	segment at 08AFh
	org	0020h
	public	OV@EMIT_OBJ_SYMBOLS
OV@EMIT_OBJ_SYMBOLS	label	far
	org	0025h
	public	OV@EMIT_LOCALS_DEBUG_INFO
OV@EMIT_LOCALS_DEBUG_INFO	label	far
	org	002Fh
	public	OV@EMIT_SCOPE_DEBUG_INFO
OV@EMIT_SCOPE_DEBUG_INFO	label	far
	org	0034h
	public	OV@BCC_DEBUG_VALUE_MARK
OV@BCC_DEBUG_VALUE_MARK	label	far
	org	0039h
	public	OV@EMIT_GLOBALS_DEBUG_INFO
OV@EMIT_GLOBALS_DEBUG_INFO	label	far
X08AF	ends
X08FF	segment at 08FFh
	org	002Ah
	public	OV@EMIT_SWITCH_JUMP
OV@EMIT_SWITCH_JUMP	label	far
	org	002Fh
	public	OV@DEFINE_ASM_LABEL
OV@DEFINE_ASM_LABEL	label	far
	org	0034h
	public	OV@ADD_ASM_JUMP
OV@ADD_ASM_JUMP	label	far
	org	0039h
	public	OV@EMIT_SWITCH_TABLE_LOAD
OV@EMIT_SWITCH_TABLE_LOAD	label	far
	org	003Eh
	public	OV@EMIT_PUSH_RETURN_ADDRESS
OV@EMIT_PUSH_RETURN_ADDRESS	label	far
	org	0043h
	public	OV@EMIT_THIS_ADJUST_THUNK
OV@EMIT_THIS_ADJUST_THUNK	label	far
	org	004Dh
	public	OV@EMIT_CS_JMP_BX_DISP
OV@EMIT_CS_JMP_BX_DISP	label	far
	org	0052h
	public	OV@EMIT_LOAD_DATA_SEGMENT
OV@EMIT_LOAD_DATA_SEGMENT	label	far
	org	0057h
	public	OV@ENCODE_ASM_INSTRUCTION
OV@ENCODE_ASM_INSTRUCTION	label	far
X08FF	ends
X091F	segment at 091Fh
	org	0020h
	public	OV@OBJ_WRITE_MODULE
OV@OBJ_WRITE_MODULE	label	far
	org	0043h
	public	OV@OBJ_WRITE_FILE_STAMP
OV@OBJ_WRITE_FILE_STAMP	label	far
	org	0057h
	public	OV@OBJ_NOP
OV@OBJ_NOP	label	far
X091F	ends
X092F	segment at 092Fh
	org	002Ah
	public	OV@ALIGN_SEGMENT_EVEN
OV@ALIGN_SEGMENT_EVEN	label	far
	org	002Fh
	public	OV@EMIT_DATA_BYTE_92F
OV@EMIT_DATA_BYTE_92F	label	far
	org	0034h
	public	OV@SET_SYMBOL_AT_CURRENT_POS_92F
OV@SET_SYMBOL_AT_CURRENT_POS_92F	label	far
	org	0039h
	public	OV@SELECT_SEGMENT_92F
OV@SELECT_SEGMENT_92F	label	far
	org	003Eh
	public	OV@ADD_JUMP_18_NEXT_FRAGMENT_ALT
OV@ADD_JUMP_18_NEXT_FRAGMENT_ALT	label	far
	org	0043h
	public	OV@EMIT_WORD_RELOC_92F
OV@EMIT_WORD_RELOC_92F	label	far
	org	0048h
	public	OV@RESERVE_BYTES
OV@RESERVE_BYTES	label	far
	org	004Dh
	public	OV@EMIT_DWORD_RELOC_92F
OV@EMIT_DWORD_RELOC_92F	label	far
	org	0052h
	public	OV@ADD_LINENUM_ENTRY
OV@ADD_LINENUM_ENTRY	label	far
X092F	ends
X094F	segment at 094Fh
	org	0020h
	public	OV@NEW_CONSTANT_NODE_94F
OV@NEW_CONSTANT_NODE_94F	label	far
	org	0025h
	public	OV@NEW_PLAIN_CODE_NODE_94F
OV@NEW_PLAIN_CODE_NODE_94F	label	far
	org	002Ah
	public	OV@NEW_CODE_NODE_94F
OV@NEW_CODE_NODE_94F	label	far
	org	0034h
	public	OV@NEW_VARIABLE_NODE_94F
OV@NEW_VARIABLE_NODE_94F	label	far
X094F	ends
X095F	segment at 095Fh
	org	002Fh
	public	OV@EMIT_OPERATOR_HELPER
OV@EMIT_OPERATOR_HELPER	label	far
	org	0034h
	public	OV@GENERATE_EXPRESSION_95F
OV@GENERATE_EXPRESSION_95F	label	far
	org	0039h
	public	OV@EMIT_HELPER_CALL
OV@EMIT_HELPER_CALL	label	far
	org	003Eh
	public	OV@SEGMENT_REGISTER_CODE
OV@SEGMENT_REGISTER_CODE	label	far
X095F	ends
X09AF	segment at 09AFh
	org	0034h
	public	OV@INSERT_NODE_MARK_FRAGMENT_9AF
OV@INSERT_NODE_MARK_FRAGMENT_9AF	label	far
	org	0039h
	public	OV@INSERT_OFFSET_MARK_FRAGMENT
OV@INSERT_OFFSET_MARK_FRAGMENT	label	far
	org	0048h
	public	OV@DEFINE_LABEL_ENTRY
OV@DEFINE_LABEL_ENTRY	label	far
X09AF	ends
X09FF	segment at 09FFh
	org	0052h
	public	OV@FPU_STORE_NODE_6C
OV@FPU_STORE_NODE_6C	label	far
	org	0066h
	public	OV@EMIT_FLOAT_CONSTANT
OV@EMIT_FLOAT_CONSTANT	label	far
	org	006Bh
	public	OV@GEN_FPU_BINARY_OP
OV@GEN_FPU_BINARY_OP	label	far
	org	007Fh
	public	OV@FLOAT_TEMP_NODE
OV@FLOAT_TEMP_NODE	label	far
X09FF	ends
X0AAF	segment at 0AAFh
	org	0020h
	public	OV@EMIT_ASM_EXTERNALS
OV@EMIT_ASM_EXTERNALS	label	far
	org	0025h
	public	OV@EMIT_HEX_BYTE_LIST
OV@EMIT_HEX_BYTE_LIST	label	far
	org	002Ah
	public	OV@EMIT_ASM_SYMBOL_NAME
OV@EMIT_ASM_SYMBOL_NAME	label	far
X0AAF	ends
X0ABF	segment at 0ABFh
	org	0020h
	public	OV@ENCODE_ASM_SYMBOL
OV@ENCODE_ASM_SYMBOL	label	far
	org	0025h
	public	OV@PARSE_ASM_MEMBER_ALT
OV@PARSE_ASM_MEMBER_ALT	label	far
	org	002Ah
	public	OV@PARSE_ASM_JUMP_LABEL_ALT
OV@PARSE_ASM_JUMP_LABEL_ALT	label	far
X0ABF	ends
X0B1F	segment at 0B1Fh
	org	0025h
	public	OV@CODE_OP_FOR_NODE_B1F
OV@CODE_OP_FOR_NODE_B1F	label	far
X0B1F	ends
X0B4F	segment at 0B4Fh
	org	0020h
	public	OV@EMIT_CS_JMP_BX_DISP_ASM
OV@EMIT_CS_JMP_BX_DISP_ASM	label	far
	org	0025h
	public	OV@EMIT_LOAD_DATA_SEGMENT_ASM
OV@EMIT_LOAD_DATA_SEGMENT_ASM	label	far
	org	002Ah
	public	OV@EMIT_ASM_INSTRUCTION
OV@EMIT_ASM_INSTRUCTION	label	far
	org	0048h
	public	OV@EMIT_ASM_TRAILER
OV@EMIT_ASM_TRAILER	label	far
	org	0052h
	public	OV@EMIT_DEBUG_E_DIRECTIVE
OV@EMIT_DEBUG_E_DIRECTIVE	label	far
	org	0057h
	public	OV@EMIT_DEBUG_B_DIRECTIVE
OV@EMIT_DEBUG_B_DIRECTIVE	label	far
	org	005Ch
	public	OV@EMIT_SWITCH_JUMP_ASM
OV@EMIT_SWITCH_JUMP_ASM	label	far
	org	0061h
	public	OV@ADD_JUMP_ASM
OV@ADD_JUMP_ASM	label	far
	org	0066h
	public	OV@DEFINE_LABEL_ASM
OV@DEFINE_LABEL_ASM	label	far
	org	006Bh
	public	OV@EMIT_SWITCH_TABLE_LOAD_ASM
OV@EMIT_SWITCH_TABLE_LOAD_ASM	label	far
	org	0075h
	public	OV@EMIT_PUSH_RETURN_ADDRESS_ASM
OV@EMIT_PUSH_RETURN_ADDRESS_ASM	label	far
	org	007Ah
	public	OV@EMIT_THIS_ADJUST_THUNK_ASM
OV@EMIT_THIS_ADJUST_THUNK_ASM	label	far
	org	007Fh
	public	OV@EMIT_DEPENDENCY_RECORD
OV@EMIT_DEPENDENCY_RECORD	label	far
X0B4F	ends
X0B5F	segment at 0B5Fh
	org	0020h
	public	OV@EMIT_PROC_ENDP
OV@EMIT_PROC_ENDP	label	far
	org	002Ah
	public	OV@ALIGN_ASM_DATA_EVEN
OV@ALIGN_ASM_DATA_EVEN	label	far
	org	002Fh
	public	OV@EMIT_DB_DATA
OV@EMIT_DB_DATA	label	far
	org	0039h
	public	OV@EMIT_PROC_OR_LABEL
OV@EMIT_PROC_OR_LABEL	label	far
	org	003Eh
	public	OV@EMIT_PROC_BEGIN_B5F
OV@EMIT_PROC_BEGIN_B5F	label	far
	org	0043h
	public	OV@EMIT_LOCAL_LABEL
OV@EMIT_LOCAL_LABEL	label	far
	org	0048h
	public	OV@ADD_JUMP_18_NEXT_FRAGMENT
OV@ADD_JUMP_18_NEXT_FRAGMENT	label	far
	org	004Dh
	public	OV@EMIT_DW_ADDRESS
OV@EMIT_DW_ADDRESS	label	far
	org	0052h
	public	OV@RESERVE_DATA_BYTES
OV@RESERVE_DATA_BYTES	label	far
	org	0057h
	public	OV@EMIT_DD_ADDRESS
OV@EMIT_DD_ADDRESS	label	far
	org	005Ch
	public	OV@EMIT_ASM_LINE_MARK
OV@EMIT_ASM_LINE_MARK	label	far
X0B5F	ends
X0B7F	segment at 0B7Fh
	org	0020h
	public	OV@EMIT_SEGMENT_PREFIX
OV@EMIT_SEGMENT_PREFIX	label	far
	org	0025h
	public	OV@ASM_COLON_LABEL_STUB
OV@ASM_COLON_LABEL_STUB	label	far
	org	002Ah
	public	OV@ASM_FLUSH_KIND2_STUB
OV@ASM_FLUSH_KIND2_STUB	label	far
	org	002Fh
	public	OV@EMIT_ASM_BYTE
OV@EMIT_ASM_BYTE	label	far
	org	0034h
	public	OV@EMIT_ASM_FIXUP_OPERAND
OV@EMIT_ASM_FIXUP_OPERAND	label	far
	org	0039h
	public	OV@DECODE_ASM_SYMBOL
OV@DECODE_ASM_SYMBOL	label	far
X0B7F	ends
X0B87	segment at 0B87h
	org	0000h
	public	DGROUP_SELECTOR
DGROUP_SELECTOR	label	far
X0B87	ends
	end
