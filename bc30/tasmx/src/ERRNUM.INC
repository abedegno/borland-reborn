; ERRNUM.INC: the numbers of the errors and warnings (CX for ERROR_REPORT, AX for the routines
; ending in _AX), in the order of ERROR_MESSAGES, and the bits that go with a number.

ERRF_NUMBER			equ	7FFh		; the number itself
ERRF_BYTES			equ	800h		; "by nnn bytes" follows the message
ERRF_SYMBOL			equ	1000h		; a symbol's name follows
ERRF_SOURCE			equ	2000h		; a source's name follows
ERRF_FATAL			equ	4000h		; stops the assembly
ERRF_WARNING			equ	8000h		; a warning

E_NEED_RIGHT_PARENTHESIS	equ	0		; Need right parenthesis
E_NEED_RIGHT_SQUARE_BRACKET	equ	1		; Need right square bracket
E_NEED_EXPRESSION		equ	2		; Need expression
E_NEED_POINTER_EXPRESSION	equ	3		; Need pointer expression
E_ILLEGAL_NUMBER		equ	4		; Illegal number
E_NEED_LEFT_PARENTHESIS		equ	5		; Need left parenthesis
E_EXTRA_CHARACTERS_ON_LINE	equ	6		; Extra characters on line
E_BAD_TYPE			equ	7		; Missing or illegal type specifier
E_ILLEGAL_INSTRUCTION		equ	8		; Illegal instruction
E_NEED_RIGHT_ANGLE_BRACKET	equ	9		; Need right angle bracket
E_NEED_ADDRESS_OR_REGISTER	equ	0Ah		; Need address or register
E_NEED_COLON			equ	0Bh		; Need colon
E_NEED_STRUCTURE_MEMBER_NAME	equ	0Ch		; Need structure member name
E_TOO_FEW_OPERANDS		equ	0Dh		; Too few operands to instruction
E_MISSING_COMM_ID		equ	0Eh		; Missing COMM ID
E_POSITIVE_COUNT_NEEDED		equ	0Fh		; Positive count needed
E_MISSING_TERM_IN_LIST		equ	10h		; Missing term in list
E_NEED_INCLUDE_FILE_NAME	equ	11h		; Need file name after INCLUDE
E_NEED_STACK_ARGUMENT		equ	12h		; Need stack argument
E_CANT_MAKE_VARIABLE_PUBLIC	equ	13h		; Can't make variable public
E_VALUE_OUT_OF_RANGE		equ	14h		; Value out of range
E_NEED_SCALAR_TYPE		equ	15h		; Expecting scalar type
E_ILLEGAL_ARGUMENT_SIZE		equ	16h		; Argument to operation or instruction has illegal size
E_SYMBOL_ALREADY_DEFINED	equ	17h		; Symbol already defined elsewhere
E_ILLEGAL_IMMEDIATE		equ	18h		; Illegal immediate
E_ILLEGAL_USE_OF_REGISTER	equ	19h		; Illegal use of register
E_CANT_CONVERT_TO_POINTER	equ	1Ah		; Can't convert to pointer
E_TOO_MANY_MULTIPLIERS		equ	1Bh		; Too many register multipliers in expression
E_TOO_MANY_REGISTERS		equ	1Ch		; Too many registers in expression
E_ILLEGAL_REGISTER_MULTIPLIER	equ	1Dh		; Illegal register multiplier
E_ILLEGAL_MEMORY_REFERENCE	equ	1Eh		; Illegal memory reference
E_ILLEGAL_OVERRIDE_REGISTER	equ	1Fh		; Illegal override register
E_NEED_TYPE_OVERRIDE		equ	20h		; Argument needs type override
E_ILLEGAL_INDEXING_MODE		equ	21h		; Illegal indexing mode
E_INVALID_OPERANDS		equ	22h		; Invalid operand(s) to instruction
E_ILLEGAL_USE_OF_CONSTANT	equ	23h		; Illegal use of constant
E_CANT_LOCATE_FILE		equ	24h		; Can't locate file
E_LINE_TOO_LONG			equ	25h		; Line too long
E_UNEXPECTED_END_OF_FILE	equ	26h		; Unexpected end of file encountered
E_NOT_A_SEGMENT_OR_IN_GROUP	equ	27h		; Symbol is not a segment or already part of group
E_ONLY_IN_MACRO			equ	28h		; Can't use this outside macro
E_ILLEGAL_LOCAL_SYMBOL_PREFIX	equ	29h		; Illegal local symbol prefix
E_SYMBOL_OTHER_KIND		equ	2Ah		; Symbol already different kind
E_UNDEFINED_SYMBOL		equ	2Bh		; Undefined symbol
E_ARITHMETIC_OVERFLOW		equ	2Ch		; Arithmetic overflow
E_ILLEGAL_FORWARD_REFERENCE	equ	2Dh		; Illegal forward reference
E_UNMATCHED_ENDS		equ	2Eh		; Unmatched ENDS
E_BAD_SEGMENT_KEYWORD		equ	2Fh		; Bad keyword in SEGMENT statement
E_NO_SEGMENT_OPEN		equ	30h		; Code or data emission to undeclared segment
E_NOT_REACHED_BY_ASSUME		equ	31h		; Can't address with currently ASSUMEd segment registers
E_FORWARD_REF_NEEDS_OVERRIDE	equ	32h		; Forward reference needs override
E_JUMP_OUT_OF_RANGE		equ	33h		; Relative jump out of range
E_RECURSIVE_EQU			equ	34h		; Recursive definition not allowed for EQU
E_OPEN_SEGMENT			equ	35h		; Open segment
E_OPEN_PROCEDURE		equ	36h		; Open procedure
E_ELSE_WITHOUT_IF		equ	37h		; ELSE or ENDIF without IF
E_OPEN_CONDITIONAL		equ	38h		; Open conditional
E_UNMATCHED_ENDP		equ	39h		; Unmatched ENDP
E_ILLEGAL_RADIX			equ	3Ah		; Illegal radix
E_USER_GENERATED_ERROR		equ	3Bh		; User error
E_CANT_OVERRIDE_ES		equ	3Ch		; Can't override ES segment
E_NEED_REGISTER			equ	3Dh		; Need register in expression
E_ILLEGAL_USE_OF_SEGREG		equ	3Eh		; Illegal use of segment register
E_CONSTANT_TOO_LARGE		equ	3Fh		; Constant too large
E_POINTER_NEEDS_BRACKETS	equ	40h		; Pointer expression needs brackets
E_OPERAND_TYPES_DIFFER		equ	41h		; Operand types do not match
E_NEED_POINTER_TYPE		equ	42h		; Expecting pointer type
E_ILLEGAL_MACRO_ARGUMENT	equ	43h		; Illegal macro argument
E_ILLEGAL_LOCAL_ARGUMENT	equ	44h		; Illegal local argument
E_MISSING_MACRO_ID		equ	45h		; Missing macro ID
E_DUPLICATE_DUMMY_ARGUMENT	equ	46h		; Duplicate dummy argument
E_MISSING_DUMMY_ARGUMENT	equ	47h		; Missing dummy argument
E_MISSING_ARGUMENT_LIST		equ	48h		; Missing argument list
E_NOT_ALLOWED_IN_STRUCTURE	equ	49h		; Directive not allowed inside structure definition
E_DECLARATION_NEEDS_NAME	equ	4Ah		; Declaration needs name
E_OPEN_STRUCTURE_DEFINITION	equ	4Bh		; Open structure definition
E_NOT_A_MEMBER			equ	4Ch		; ID not member of structure
E_NEED_ANGLE_BRACKETS		equ	4Dh		; Need angle brackets for structure fill
E_CANT_USE_MACRO_NAME		equ	4Eh		; Can't use macro name in expression
E_ONE_FIELD_PER_UNION		equ	4Fh		; One non-null field allowed per union expansion
E_ILLEGAL_STRUCTURE_OVERRIDE	equ	50h		; Illegal override in structure
E_SEGMENT_REDEFINED		equ	51h		; Segment attributes illegally redefined
E_TOO_MANY_INITIAL_VALUES	equ	52h		; Too many initial values
E_ILLEGAL_ORIGIN_ADDRESS	equ	53h		; Illegal origin address
E_CS_WRONGLY_ASSUMED		equ	54h		; CS not correctly assumed
E_CANT_EMULATE_8087		equ	55h		; Can't emulate 8087 instruction
E_TOO_MANY_ERRORS		equ	56h		; Too many errors or warnings
E_RECORD_FIELD_TOO_LARGE	equ	57h		; Record field too large
E_SYMBOL_HAS_NO_WIDTH		equ	58h		; Symbol has no width or mask
E_ALIGNMENT_NOT_STRICT_ENOUGH	equ	59h		; Segment alignment not strict enough
E_MISSING_ARGUMENT_SIZE		equ	5Ah		; Missing argument size variable
E_INVALID_MODEL_TYPE		equ	5Bh		; Invalid model type
E_PASS_DEPENDENT		equ	5Ch		; Pass-dependent construction encountered
E_CS_UNREACHABLE		equ	5Dh		; CS unreachable from current segment
E_LOCATION_COUNTER_OVERFLOW	equ	5Eh		; Location counter overflow
E_CAN_BE_COMPACTED		equ	5Fh		; Instruction can be compacted with override
E_CS_OVERRIDE_PROTECTED_MODE	equ	60h		; CS override in protected mode
E_UNKNOWN_CHARACTER		equ	61h		; Unknown character
E_MISSING_END_QUOTE		equ	62h		; Missing end quote
E_ASSUME_NEEDS_SEGREG		equ	63h		; ASSUME must be segment register
E_REGISTER_MUST_BE_AL_OR_AX	equ	64h		; Register must be AL or AX
E_REGISTER_MUST_BE_DX		equ	65h		; Register must be DX
E_SHIFT_COUNT_OUT_OF_RANGE	equ	66h		; Rotate count out of range
E_SHIFT_COUNT_NOT_CL		equ	67h		; Rotate count must be constant or CL
E_WRONG_PROCESSOR		equ	68h		; Illegal instruction for currently selected processor(s)
E_NEED_SEGMENT_OR_GROUP		equ	69h		; Expecting segment or group quantity
E_CANT_ADD_RELATIVE		equ	6Ah		; Can't add relative quantities
E_CANT_SUBTRACT_RELATIVE	equ	6Bh		; Can't subtract dissimilar relative quantities
E_NEED_OFFSET			equ	6Ch		; Expecting offset quantity
E_NEED_OFFSET_OR_POINTER	equ	6Dh		; Expecting offset or pointer quantity
E_RELATIVE_ILLEGAL		equ	6Eh		; Relative quantity illegal
E_NAME_MUST_COME_FIRST		equ	6Fh		; Name must come first
E_MODEL_MUST_BE_SPECIFIED	equ	70h		; Model must be specified first
E_GROUP_OR_SEGMENT_ILLEGAL	equ	71h		; Not expecting group or segment quantity
E_ILLEGAL_WARNING_ID		equ	72h		; Illegal warning ID
E_NEED_RECORD_FIELD_NAME	equ	73h		; Expecting record field name
E_MISSING_MODULE_NAME		equ	74h		; Missing module name
E_EXPRESSION_TOO_COMPLEX	equ	75h		; Expression too complex
E_DIVIDE_BY_0			equ	76h		; Divide by 0
E_BAD_LANGUAGE			equ	77h		; Missing or illegal language ID
E_MACRO_EXPANSION_TOO_LONG	equ	78h		; Maximum macro expansion size exceeded
E_RESERVED_WORD_AS_SYMBOL	equ	79h		; Reserved word used as symbol
E_MISSING_TEXT_MACRO		equ	7Ah		; Missing text macro
E_STRING_TOO_LONG		equ	7Bh		; String too long
E_NEED_QUOTED_STRING		equ	7Ch		; Need quoted string
E_LABEL_STARTS_WITH_DIGIT	equ	7Dh		; Labels can't start with numeric characters
E_USE32_NEEDS_386		equ	7Eh		; 32-bit segments not allowed without .386
E_IGNORED_IN_TPASCAL		equ	7Fh		; Directive ignored in Turbo Pascal model
E_BRACKETS_IGNORED		equ	80h		; [Constant] assumed to mean immediate constant
E_SEGMENT_NAME_IS_SUPERFLUOUS	equ	81h		; Segment name is superfluous
E_TOO_MANY_USES_REGISTERS	equ	82h		; Too many USES registers
E_MISSING_ARGUMENT		equ	83h		; Missing argument or <
E_MISSING_OPERAND		equ	84h		; Missing operand - trailing ? assumed
E_USES_WITHOUT_LANGUAGE		equ	85h		; USES has no effect without language
E_SECOND_STARTUPCODE		equ	86h		; Only one startup sequence allowed
E_ILLEGAL_SEGMENT_ADDRESS	equ	87h		; Illegal segment address
E_NEAR_JUMP_OTHER_CS		equ	88h		; Near jump or call to different CS
E_TEXT_MACRO_TOO_LONG		equ	89h		; Text macro expansion exceeds maximum line length
E_GLOBAL_TYPE_MISMATCH		equ	8Ah		; Global type doesn't match symbol type
E_MODULE_PASS_DEPENDENT		equ	8Bh		; Module is pass dependent - compatibility pass was done
E_RECURSIVE_TEXT_MACRO		equ	8Ch		; Recursive text macro expansion
E_COPROCESSOR_MISMATCH		equ	8Dh		; Auxiliary processor incompatible with main processor
E_SYMBOL_MOVED_BETWEEN_PASSES	equ	8Eh		; Symbol redefined or moved between passes
E_32_BIT_VALUE_TRUNCATED	equ	8Fh		; 32-bit value truncated to 16 bits
E_NEED_RIGHT_CURLY_BRACKET	equ	90h		; Need right curly bracket
E_RECORD_MEMBER_NOT_FOUND	equ	91h		; Record member not found
E_MISSING_TABLE_MEMBER_ID	equ	92h		; Missing table member ID
E_ILLEGAL_WITH_STATIC_MEMBER	equ	93h		; Operation illegal with static table member
E_NEED_METHOD_NAME		equ	94h		; Need method name
E_METHOD_CALL_NEEDS_OBJECT	equ	95h		; Method CALL requires object name
E_NEED_METHOD_KEYWORD		equ	96h		; Expecting METHOD keyword
E_NEED_REGISTER_ID		equ	97h		; Expecting register ID
E_TBLPTR_ONLY_IN_OBJECT		equ	98h		; TBLPTR only allowed in object definition
E_ILLEGAL_REGISTER		equ	99h		; Illegal register for instruction
E_ILLEGAL_VERSION_ID		equ	9Ah		; Illegal version ID
E_ILLEGAL_MACRO_ARGUMENT_TYPE	equ	9Bh		; Illegal macro argument type
E_MACRO_ARGUMENT_REQUIRED	equ	9Ch		; Macro argument is required
E_MACRO_TAG_NOT_FOUND		equ	9Dh		; Can't find macro tag
E_MISSING_MACRO_TAG		equ	9Eh		; Missing macro tag
E_NO_CURRENT_OBJECT		equ	9Fh		; No current object
