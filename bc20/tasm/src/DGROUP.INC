; DGROUP.INC: the names of TASM's variables and tables, and the fields of its heap blocks.
;
; The DGROUP names are link-time symbols, not equates, so any part of the program can change
; size. M7.ASM defines them all, as labels in DATA, BSS and STK (STK is in DGROUP), and makes them
; public; M1..M6 each declare `extrn NAME:abs` for only the names they use (declaring all of them
; here runs DOS TASM out of memory on M6). With `abs`, `mov si, NAME`, `ds:[NAME]` and `NAME+k`
; keep the encodings an equate gave, but the linker supplies the value. A new use of a name in
; M1..M6 needs the name added to that module's extrn list.
;
; Each line below gives a name, its offset in Borland's build and what it is. The offsets are a
; guide for reading the ;@ addresses (DGROUP:X is image address 15F60h+X); the source never uses
; them. An address that is not a name's start is written NAME+k from the nearest name before it
; in M7 (any M7 label, not only those listed here), so data inserted elsewhere moves it correctly.
; Code that points DS at a block of its own still writes numbers: those are fields of the block.
;
; The initialized data: labels in M7's DATA.
;	EXIT_CODE	1Dh	The worst error level so far, given to DOS when TASM exits.
;	ASSEMBLY_FAILED	1Eh	Set (M1 @147E5) when the assembly of a file stops with a fatal error; unlike ASSEMBLY_FATAL it is never cleared, and nothing reads it. Its offset 1Eh is also a source record link field, so numeric 1Eh references are not this variable.
;	SOURCE_FILE_COUNT	1Fh	The number of source files still to assemble from the command line.
;	LISTING_FILE_COUNT	21h	The number of queued files that asked for a listing file.
;	EXT_ASM	23h	The default extension of a source file.
;	EXT_OBJ	28h	The default extension of an object file.
;	NUL_NAME	32h	"NUL": a listing or cross-reference file of this name is not written.
;	READING_CONFIG_FILE	36h	Set while TASM.CFG is read, so a missing file is not an error.
;	STAR_NAME	37h	"*", the default object file name: like the source's.
;	EMPTY_TEXT	44h	An empty string: the default listing and cross-reference names.
;	EXT_LST	45h	The default extension of a listing file.
;	EXT_XRF	4Ah	The default extension of a cross-reference file.
;	NOWARN_TEXT	4Fh	"NOWARN" and "WARN" (from 51h), padded, for the directive /w-xxx and /w+xxx jam in.
;	WARN_CLASS_ICG	5Bh	The warning class names the options give: ICG (/w, or /w with a nonzero level: OPT_W_LEVEL) and PRO (/p), 3 letters each.
;	WARN_CLASS_PRO	5Eh	The warning class name PRO, 3 letters (/p).
;	DEFAULT_LIST_NAME	61h	"*.LST", the listing name given by /l, or by an empty listing field after a comma.
;	BANNER_TEXT	67h	The banner, also the listing's page heading.
;	EQU_OPEN_TEXT	85h	The text /dSYM=VAL jams in: SYM equ <VAL>.
;	EQU_CLOSE_TEXT	8Ch	The text ">".
;	EQU_EMPTY_TEXT	8Eh	The text /dSYM jams in: SYM equ <>.
;	CONSOLE_FLAGS	96h	Bit 1 when the banner is printed and bit 2 when the file names line is printed.
;	FILES_ASSEMBLED	98h	The count of files assembled for the final totals.
;	TOTAL_ERRORS	9Ah	The errors of all files added up for the final totals.
;	TOTAL_WARNINGS	9Ch	The warnings of all files added up for the final totals.
;	TOTAL_FATAL_ERRORS	9Eh	The count of fatal errors for the final totals.
;	SOURCE_NAME_PTR	0A0h	Points at the name of the file being assembled, or zero between files.
;	COPYRIGHT_TEXT	0A2h	The second line of the banner.
;	MSG_ERROR_OCCURRED	0D5h	"**Fatal** Error occurred in ", printed by ASSEMBLE_FILE_SETS (M1 @14788) when a /d or /i option of the file's set fails; the switch and option letter (OPTION_SWITCH_TEXT), the text at LIST_FILE_NAME, ":  " and the fatal message follow. The console messages and totals texts follow it.
;	CRLF_TEXT	0F2h	A new line (0Dh, 0Ah).
;	TO_TEXT	0F5h	The text "  to  ".
;	ASSEMBLING_FILE_TEXT	0FCh	The text "Assembling file:   ".
;	FILES_ASSEMBLED_TEXT	110h	The text "Files assembled:  ".
;	FATAL_ERRORS_TEXT	123h	The text "   Fatal errors:  ".
;	ERRORS_TEXT	136h	The text "   Errors:  ".
;	WARNINGS_TEXT	143h	The text "   Warnings:  ".
;	ERROR_MESSAGES_TEXT	152h	The text "Error messages:    ".
;	WARNING_MESSAGES_TEXT	166h	A new line, then "Warning messages:  " (before the file's warning count, M1 @14863).
;	PASSES_TEXT	17Ch	A new line, then "Passes:            " (before the passes made, M1 @14870).
;	REMAINING_MEMORY_TEXT	192h	A new line, then "Remaining memory:  " (before the free memory, M1 @14881).
;	BYTES_TEXT	1A8h	The text " bytes".
;	KB_TEXT	1B1h	The text "k".
;	NONE_TEXT	1B5h	The text "None".
;	COLON_TEXT	1BAh	The text ":  ".
;	FATAL_MESSAGE_TABLE	1BEh	The fatal error messages indexed by the fatal error number.
;	MSG_FATAL_OUT_OF_MEMORY	322h	The text "**Fatal** Out of memory".
;	ARG_SEPARATORS	33Ch	The characters that end a command-line argument: blank , ; = + (5), and those that end a name in it (from 341h, 10).
;	NAME_END_CHARS	341h	The text "/+;[]|<>=,".
;	LAYOUT_PAGE_HEADINGS	34Ch	The listing's layouts for SET_BUFFER_WIDTHS and FREE_TEXT_BUFFERS: 6-byte entries of a field record's address, its buffer size (a word, to +8), its column width (to +6) and the blanks after it (to +4), ended by 0FFFFh. This one: the page heading lines (banner, TITLE, SUBTTL, source name).
;	LAYOUT_SOURCE_LINE	366h	The layout of a source line's columns: depth, line number, location, code, text, errors.
;	LAYOUT_SYMBOL_TABLE	38Ch	The symbol table's layout (%SYMS, LISTING_FLAGS 80h): its type-and-value (LIST_CODE_FIELD), name (LIST_TEXT_FIELD) and cross-reference (394Ch) columns.
;	LAYOUT_ERROR_SUMMARY	3A0h	The error summary's layout: one text column of the page width.
;	FIXUP_MARK_SUFFIXES	3A8h	The marks the listing puts after code bytes ("r", "s", "e", ...), indexed by LIST_FIXUP_MARK (LIST_HEX_WITH_SUFFIX).
;	LAYOUT_SYMTAB_XREF	3C8h	The symbol table's columns with cross-references (LIST_TABLE_FIELDS).
;	LAYOUT_SYMTAB_PLAIN	3DAh	The symbol table's columns without them.
;	SYMTAB_SECTIONS	3E6h	The symbol table's sections, 6 bytes each: kind, heading writer, line writer.
;	SYMTAB_SECTIONS_END	3FEh	The end of SYMTAB_SECTIONS (a new label: code compares a pointer with it).
;	SEGMENT_ALIGN_NAMES	3FEh	The segment table's alignment names, then its combine names (from +0Ch).
;	SYMTAB_VALUE_WRITERS	418h	The routine that writes a symbol's type and value columns in the symbol table, by its kind (zero for kinds that have none).
;	SYMTAB_TYPE_NAMES	43Ah	The names of the types in the symbol table, by type code.
;	PAGE_TEXT	450h	The listing's texts.
;	TXT_PAGE	483h	The text "Page   " (the last alignment name).
;	TXT_COMMON	4B7h	The text "Common  " (combine type names follow).
;	TXT_NEAR	5E7h	The text "Near   ".
;	TXT_STRUCT	5F7h	The texts "Struct " and "Number " of the symbol table.
;	TYPE_SIZE_TABLE	608h	The size in bytes of each type code.
;	DEBUG_TYPE_INDEXES	612h	The debug type index of each basic type code.
;	POWERS_OF_TEN	64Eh	10^9 down to 1 as doublewords, for writing a number in decimal.
;	POWERS_OF_16	676h	16^7 down to 1 as doublewords, for writing a number in hex; the octal (8^10.., 696h) and binary (2^31.., 6C2h) tables follow.
;	CHAR_CLASSES	742h	The class bits of each character, for XLAT (2: a blank).
;	LEX_CHAR_HANDLERS	842h	The lexer's handler for each character, one word per character.
;	NUL_TEXT	0A42h	The text "NUL".
;	COMMAND_LINE_TEXT	0A46h	The "file name" of errors in the command line.
;	MESSAGE_FRAGMENTS	0A54h	The shared fragments that messages put in by number.
;	ERROR_MESSAGES	0A72h	The message of each error number (CX and 7FFh); the prefixes of error lines are at 1A56h-1A5Fh.
;	WARNING_PREFIX	1A56h	Fragment 4, "*Warning* ", as a message (02h, 4): the prefixes of error lines.
;	ERROR_PREFIX	1A59h	Fragment 3, "**Error** ", as a message (02h, 3).
;	FATAL_PREFIX	1A5Ch	Fragment 7, "**Fatal** ", as a message (02h, 7).
;	COLON_SPACE_TEXT	1A5Fh	The text ": ".
;	BY_TEXT	1A62h	The text " by ".
;	H_BYTES_TEXT	1A67h	The text "h bytes".
;	DEBUG_STREAM_HANDLERS	1A70h	the writer of each kind of debug stream entry (object items of kind 5), by the entry's first byte (WRITE_DEBUG_STREAMS, M4 @131A8): ?DEBUG C comment bytes and their end, line numbers, scope begin and end (PROC/ENDP, ?DEBUG B/E), and three kinds of local symbol records. After it (DGROUP:1A82h, @179E2) are 14 unlabeled bytes, the table OBJ_WRITE_FIXUP and OBJ_WRITE_MODEND read with XLAT by an object item's kind.
;	COMPILE_PARAM_TEXTS	1A90h	Address and length pairs of the compile parameter texts.
;	FIXUP_LOCATION_TYPES	1AD6h	The fixup location type and frame codes by kind of fixup (CL): three tables of 20h words, the first when DH is 2, the second otherwise, the third otherwise with /op (OPTION_FLAGS 100h) (NOTE_FIXUP_ITEMS, M6 @03899).
;	FLOAT_POWERS	1B96h	Powers of five as 10-byte reals by repeated squaring: 5^-1, 5^-2, 5^-4 .. 5^-4096 (13), then 5^1 .. 5^8192 (14, at 1C18h); with the decimal exponent also added to the binary one they scale by 10^n.
;	DOT_TYPE_NAME	1CA4h	".TYPE", length first.
;	SIZE_CODES_BY_TYPE	1CABh	The size code for a type given as its size in bytes (0 to 10: BYTE 1, WORD 2, DWORD 4, PWORD 6, QWORD 8, TBYTE 10; 0 for other sizes), read by SIZE_FROM_TYPE (M6 @0A5D0); NEAR and FAR (-1, -2) use SIZE_CODES_SPECIAL.
;	SIZE_CODES_SPECIAL	1CB6h	The size code for the special negative type values.
;	TYPE_NAME_VALUES	1CB8h	The value of each type name symbol as a term (TYPE_NAMES, indexed from FIRST_TYPE_SYMBOL by TERM_REGISTER_KIND and TERM_UNDEFINED): BYTE 1, WORD 2, DWORD 4, QWORD 8, PWORD 6, FWORD 6, TBYTE 10, NEAR 0FFFFh, FAR 0FFFEh, ? 0 (formerly REGISTER_VALUES).
;	MOV_SPECIAL_OPCODES	1CCCh	The 0F opcodes MOV uses for control, debug and test registers.
;	SEGMENT_PREFIXES	1CE8h	The segment override prefix of each segment register: ES CS SS DS FS GS.
;	FPU_SEG_FIXUPS_1	1CEEh	The first emulator fixup for each segment override of an FPU instruction.
;	FPU_SEG_FIXUPS_2	1CFAh	The second emulator fixup for each segment override of an FPU instruction.
;	ADDR_REG_CODES	1D06h	By register number AX..DI: SI 0, DI 1, BP 2, BX 3 (80h: not allowed), for XLAT; one register's r/m is its code XOR 4.
;	ADDR_RM_CODES	1D0Eh	By index code*4 + base code: the pair's r/m XOR 4 (80h: not allowed), for XLAT.
;	OPERAND_TEXT_HANDLERS	1D1Eh	The writer of an operand's listing text by its kind.
;	TERM_KIND_HANDLERS	1D2Ch	The term handler for each kind of symbol.
;	PROCBEGIN_NAME	1D4Eh	The names of the source records the generated lines are read from: PROCBEGIN (entry code), PROCEND (exit code), STARTUP (STARTUPCODE), END (END @Startup).
;	PROCEND_NAME	1D57h	"PROCEND", 7 letters: the exit code's source name.
;	STARTUP_NAME	1D5Eh	"STARTUP", 7 letters: STARTUPCODE's.
;	END_NAME	1D65h	"END", 3 letters: END @Startup's.
;	TXT_DEC_BP	1DBEh	The text "DEC BP", a line of the prolog and epilog texts.
;	PROLOG_SUB_SP_VALUE	1DCEh	The hex digits of "SUB SP,0000h" in the entry code, filled in by PUT_HEX_WORD.
;	PROLOG_ENTERW_VALUE	1DDCh	The hex digits of "ENTERW 0000h,0", filled in by PUT_HEX_WORD.
;	TXT_MOV_SP_BP	1DF1h	The text " MOV SP,BP".
;	TXT_POP_BP	1DFCh	The line "POP BP" (tab separated, ended by 0Dh) of the exit code; the same bytes go on with the line LEAVEW (DGROUP:1E04h, EPILOG_FRAME for 186 or later code, MODE_FLAGS 2) and "RET" plus a tab (1E0Ch, EPILOG_RET), whose operand is EPILOG_RET_VALUE.
;	EPILOG_RET_VALUE	1E11h	The hex digits of "RET 0000h", filled in by PUT_HEX_WORD.
;	TXT_ORG_100H	1E17h	The text "ORG 100h", the first of the startup code texts.
;	PROLOG_FRAME_LINES	1E9Ch	The line lists QUEUE_TEXT_LINES takes, each ended by 0: PUSH BP, MOV BP,SP (PROLOG_FRAME).
;	PROLOG_WINDOWS_LINES	1EA2h	The Windows entry code (PROLOG_WINDOWS).
;	PROLOG_INC_BP_LINES	1EB4h	INC BP, then the frame (PROLOG_INC_BP: the odd far entry codes).
;	EPILOG_LOCALS_LINES	1EBCh	SUB BP,2 and MOV SP,BP: the start of a far WINDOWS procedure's exit when it has locals (EPILOG_WINDOWS).
;	EPILOG_WINDOWS_LINES	1EC2h	The Windows exit code.
;	STARTUP_TINY_LINES	1ECAh	STARTUPCODE in the tiny model: ORG 100h first (MODEL_AND_LANGUAGE 4).
;	STARTUP_LABEL_LINES	1ECCh	STARTUPCODE with only the label (MODEL_AND_LANGUAGE 80h).
;	STARTUP_DS_LINES	1ED0h	STARTUPCODE: the label, DS loaded with @data.
;	STARTUP_SS_LINES	1ED8h	STARTUPCODE: SS made DGROUP (8086: four SHL BX,1).
;	STARTUP_SS_286_LINES	1EEEh	The same with SHL BX,4 (MODE_FLAGS 2: 186 or later instructions).
;	PROLOG_HANDLERS	1EFAh	The entry code handler for each prolog type.
;	EPILOG_HANDLERS	1F02h	The exit code handler for each prolog type.
;	MEMBER_CHAIN_HANDLERS	1F0Ah	The handlers of the words EXPR_MEMBER_CHAIN takes at the start of a term (the 6 keywords from KW_LBRACKET): "[" and "(" (also the index parts after a term), LENGTH, SIZE, MASK and WIDTH; any other token goes to EXPR_TERM. "." members do not go through it.
;	UNARY_OP_HANDLERS	1F16h	The handler of each unary operator.
;	TERM_OP_HANDLERS	1F22h	The handler of each keyword operator in a term.
;	MUL_OP_HANDLERS	1F34h	The handler of each multiplying operator.
;	RELATIONAL_OP_HANDLERS	1F3Eh	The handler of each relational operator.
;	TYPE_PREFIX_HANDLERS	1F4Ah	The handler of each type keyword before an operand.
;	DATA_ITEM_HANDLERS	1F66h	The routine that assembles one value of each data size, DB to DT, by the type code less 21h.
;	DATA_RESERVE_HANDLERS	1F72h	The routine that reserves one uninitialized item of each data size, DB to DT, by the type code less 21h.
;	INIT_VALUE_HANDLERS	1F7Eh	The data value routine for a structure member of each size 0 to 10, ERROR_STRUCT_OVERRIDE for sizes no data item has.
;	DATA_VALUE_HANDLERS	1F94h	Tables of handlers, five words each: at 1F94h the debug type routine of each pointer kind of data (DATA_VALUE_KIND; DATA_ITEM_DEBUG_TYPE); then FOR_EACH_MEMBER's routine tables by entry kind (DUP block, data bytes, reserved room, fixup, nested data list): 1F9Eh initialize from a "<...>" list, 1FA8h a DUP block given a value, 1FB2h sizes, 1FBCh and 1FC6h defaults, 1FD0h and 1FDAh pass an initializer over, 1FE4h holds data; and at 1FEEh the word 20h (a blank, INIT_DATA_DEFAULT).
;	ALIGN_CHECK_HANDLERS	1FF0h	The alignment check for each segment alignment.
;	FRAME_ITEM_HANDLERS	1FFAh	The debug type of an ARG or LOCAL item (DEFINE_FRAME_ITEM, M6 @0ED5C) by its pointer kind (ITEM_PTR_KIND): the plain type, or a near, far, near 32-bit or far 48-bit pointer to ITEM_PTR_TARGET_TYPE; each handler returns the type index in BX.
;	WARNING_CLASS_BITS	2004h	The bit of each warning class name.
;	SEGMENT_ATTR_HANDLERS	2024h	The handler of each SEGMENT attribute.
;	QDEBUG_HANDLERS	204Ah	The handler of each ?DEBUG directive word.
;	MODEL_WORD_HANDLERS	2056h	The handler of each MODEL model and stack option.
;	MODEL_STACKOPT_HANDLERS	206Ah	The handlers of the stack option (FARSTACK, NEARSTACK) that MODEL takes after its language field (MODEL_DGROUP, M6 @0CA9A): STACKOPT_FARSTACK and STACKOPT_NEARSTACK set or clear RADIX_AND_STACK_FLAGS 40h, then MODEL_ASSUMES (formerly MODEL_DGROUP_HANDLERS).
;	LANGUAGE_CODES	206Eh	The language code bits for each language name.
;	CALLPROC_NAME	2074h	"CALLPROC", and the lines of the extended CALL TASM queues as source text.
;	CALL_TEXT	207Ch	The text " CALL ".
;	PUSH_TEXT	2083h	The text " PUSH ".
;	ADD_SP_TEXT	208Ah	The text " ADD SP,0000h".
;	ADD_SP_VALUE	2092h	The hex digits of "ADD SP,0000h" after an extended CALL, filled in by PUT_HEX_WORD.
;	INIT_DATA_AREAS	2098h	Pairs of far pointers to areas ASSEMBLE_INIT gives to the heap (MEMORY_PARAGRAPHS): with INIT_MEMORY_FLAGS bit 0 (no listing for this or any later file) the listing's tables and texts and the listing code (LIST_INIT..SYMBOLS_INIT); with bit 1 (the last source file) the keyword lists (2568h..36A2h) once loaded.
;	DATE_EQU_TEXT	20B0h	The predefined equates, as source lines.
;	DATE_TEXT	20BCh	The first two-digit field of ??date in the country's date order (month for the USA order).
;	DATE_EQU_SEPARATOR1	20BEh	First date separator character in the ??date equate text, from the country settings.
;	DATE_EQU_FIELD2	20BFh	Second two digit field of the ??date equate text, in the country's date order.
;	DATE_EQU_SEPARATOR2	20C1h	Second date separator character in the ??date equate text.
;	DATE_EQU_FIELD3	20C2h	Third two digit field of the ??date equate text, in the country's date order.
;	TIME_EQU_TEXT	20C6h	The text "??time equ "hh:mm:ss"".
;	TIME_EQU_HOURS	20D2h	Hours digits of the ??time equate text.
;	TIME_EQU_SEPARATOR1	20D4h	First time separator character in the ??time equate text.
;	TIME_EQU_MINUTES	20D5h	Minutes digits of the ??time equate text.
;	TIME_EQU_SEPARATOR2	20D7h	Second time separator character in the ??time equate text.
;	TIME_EQU_SECONDS	20D8h	Seconds digits of the ??time equate text.
;	FILENAME_EQU_TEXT	20DCh	The text "??filename equ "nnnnnnnn"".
;	FILENAME_EQU_NAME	20ECh	The 8 characters of the ??filename equate's value, filled in with the module name.
;	VERSION_EQU_TEXT	20F6h	The text "??version equ xx*256+yy".
;	VERSION_EQU_MAJOR	2104h	Major version digits (the xx of xx*256+yy) in the ??version equate text.
;	VERSION_EQU_MINOR	210Bh	Minor version digits (the yy of xx*256+yy) in the ??version equate text.
;	CPU_EQU_VALUE_TEXT	210Eh	The text of @Cpu's value ("0101H" at first), written by SET_CPU_EQUATE with PUT_HEX_WORD_2.
;	NAMED_STATEMENT_TABLE	2114h	Jump table of handlers for statements whose name comes first, such as name EQU and name SIZESTR.
;	STATEMENT_HANDLER_TABLE	2144h	Jump table of directive and instruction handlers indexed by keyword number.
;	STATEMENT_KEYWORDS	2568h	The keywords, each its length (or 80h and one character) then its letters, as LOAD_KEYWORDS reads them: first the 212h statement words, in the order of STATEMENT_HANDLER_TABLE.
;	MACRO_KEYWORDS	3198h	61h words for the slots at SYM_LT on (FIND_KEYWORDS): macro, segment, model, language and other words.
;	NAMED_KEYWORDS	33C9h	53h words for the slots at 5800h on: words after a name, operators and types.
;	REGISTER_NAMES	3546h	2Ch register names, for the slots at REGISTER_SYMBOLS on.
;	TYPE_NAMES	35E0h	0Ah type names.
;	SEGREG_AND_FPU_NAMES	3613h	1Bh words: segment registers, the emulator fixup names, and instructions.
;	COMMAND_TAIL_PTR	36A2h	Offset of the DOS command tail in the PSP, where argument reading starts.
;	PSP_SEGMENT	36A4h	Segment of the program segment prefix, also the command tail's segment.
;	PROGRAM_PATH_OFFSET	36A6h	Offset of TASM's own path in the environment block, used to find TASM.CFG.
;	ENVIRONMENT_SEGMENT	36A8h	Segment of the DOS environment block, zero before DOS 3.
;	SAVED_INT18_VECTOR	36AAh	Original INT 18h vector saved by HOOK_INT18 and restored at exit (4 bytes). The 43 bytes after it (DGROUP:36AEh) are the DTA of the wildcard search for source names (FIND_FIRST, FIND_NEXT, M1 @158E8), the found name at 36C5h.
;	SWITCH_CHAR	36D9h	The switch character last seen on the command line, a slash or a hyphen.
;	ASSEMBLY_FATAL	36DAh	Set when the assembly of the current file ended in a fatal error.
;	ASSEMBLY_ACTIVE	36DBh	Set while a file is being assembled, so Ctrl C can finish the assembly.
;	DELETE_OBJECT_FILE	36DCh	Set when an error other than 24h ("Can't locate file") is reported, so the object file is deleted after the file's assembly; cleared for each file.
;	OPTION_BLOCK_LIMIT	36DEh	Size in bytes of the memory block holding the option sets.
;	FIRST_OPTION_SET	36E0h	Far pointer to the first option set of the command line.
;	CURRENT_OPTION_SET	36E4h	Far pointer to the option set the options now being parsed go into.
;	OPTION_BLOCK_END	36E8h	Offset of the first free byte in the option sets block.
;	FREE_MEMORY_SEGMENT	36EAh	First free paragraph above DGROUP and the stack, given to the heap.
;	FREE_MEMORY_PARAS	36ECh	Number of free paragraphs from the free memory segment to the top of memory.
;	STARTUP_CODE_SEGMENT	36EEh	Segment of the startup code area given back to the heap once assembly starts.
;	STARTUP_CODE_PARAS	36F0h	Size in paragraphs of the startup code area given back to the heap.
;	ARG_POINTER	36F2h	Far pointer to the next character of the arguments, in the command tail or a response file buffer.
;	RESPONSE_HANDLE	36F6h	DOS handle of the response file being read, zero for the command line.
;	RESPONSE_STACK_TOP	36F8h	Top of the stack of suspended argument sources for nested response files.
;	RESPONSE_BUFFER_END	36FAh	End of the data read into the response file buffer.
;	PEEKED_ARG_CHAR	36FCh	Argument character read ahead by PEEK_ARG_CHAR, zero when none.
;	ARG_DELIMITER	36FDh	The character that ended the last file name argument, such as a comma or semicolon.
;	ARG_TEXT_DEST	36FEh	Where COPY_ARG_TEXT puts the text of the current argument.
;	FILE_ERROR_COUNT	3700h	Errors reported for the file being assembled, shown as Error messages.
;	FILE_WARNING_COUNT	3702h	Warnings reported for the file being assembled, shown as Warning messages.
;	MAX_PASSES	3704h	Number of passes allowed by the /m option, used to show the passes made.
;	ARG_DEFAULT_NAME	3706h	Default file name used when a listing or cross reference field is left empty after a comma.
;	OPTION_SWITCH_TEXT	3708h	Text of the option being handled, switch character first, for error messages.
;	SOURCE_FILE_NAME	370Dh	Name of the source file, also used for response file names.
;	OBJECT_FILE_NAME	375Dh	Name of the object file, with .OBJ by default.
;	LIST_FILE_NAME	37ADh	Name of the listing file, also used as a scratch text buffer.
;	XREF_FILE_NAME	37FDh	Name of the cross reference file, with .XRF by default.
;
; Bytes inside M7's listing layout records: equates in M7 (NAME equ LAYOUT_...+k).
;	LIST_OFFSET_FIELD_WIDTH	376h	Width of the listing's offset column, 4 or 8 digits for 32 bit code.
;	LIST_SOURCE_FIELD_WIDTH	382h	Width of the listing's source text column, made smaller with wide offsets.
;	ERROR_SUMMARY_WIDTH	3A4h	Width of the error summary's text column, set to the page width (byte +4 of LAYOUT_ERROR_SUMMARY).
;
; The BSS: labelled items in M7's BSS, each reaching to the next name.
;	FATAL_EXIT_SP	38BAh	Stack pointer saved at each far entry, restored to unwind after a fatal error.
;	TRIAL_PARSE_SP	38BCh	Stack pointer saved for a trial expression parse, restored to give it up.
;	RECORDED_ERROR_COUNT	38BEh	Errors recorded so far, not warnings, capped at the most allowed.
;	RECORDED_MESSAGE_COUNT	38C0h	Errors and warnings recorded so far, capped at the most allowed.
;	SOURCE_STATE	38C2h	Source reader word cleared by SOURCE_INIT (once per assembly, not per pass).
;	OPTION_FLAGS	38C4h	Command line option bits of the current option set, such as /t, /x and /z.
;	PASSES_LEFT	38C6h	Passes still allowed, counted down at each pass.
;	SIGNIFICANT_LENGTH	38C8h	Number of significant characters in symbol names, from /mv.
;	START_PROCESSOR_FLAGS	38CAh	Processor flags at the start of assembly, restored at each pass.
;	START_WARNING_FLAGS	38CCh	Warning flags at the start of assembly, restored at each pass.
;	START_LIST_FLAGS	38CEh	Listing control flags at the start of assembly, restored at each pass.
;	MAX_RECORDED_MESSAGES	38D0h	Most errors and warnings to record, set to FFFFh.
;	MAX_RECORDED_ERRORS	38D2h	Most errors to record, set to 100.
;	EXPR_STACK_LIMIT	38D4h	Lowest stack pointer allowed for nested expression parsing.
;	FATAL_ERROR_CODE	38D6h	Number of the fatal error whose message FATAL_EXIT_MESSAGE prints.
;	PASS_FLAGS	38D7h	Bits telling which pass is running, such as the listing pass and the last pass.
;	LINE_STATUS_FLAGS	38D8h	Bits for the current line, bit 0 marking a forward reference or undefined symbol.
;	TRIAL_PARSE_ACTIVE	38D9h	Set while an expression is parsed on trial, so an error gives the parse up.
;	ERRORS_HELD_OFF	38DAh	Set while errors are held off and not reported.
;	USED_386	38DBh	Set once a P386 or P486 directive is seen, which widens the listing address columns.
;	QDEBUG_MODULE_SET	38DCh	Set by the ?DEBUG S option (QDEBUG_S, which names the module), which changes the object records written.
;	LOCATION_CHANGED	38DDh	Set when a location differs from the last pass, so another pass is run.
;	ANOTHER_PASS_NEEDED	38DEh	Set when a pass dependent construct asks for another pass in a multipass assembly.
;	FREE_LIST	38E0h	Head of the free list of heap blocks set up by HEAP_INIT.
;	HANDLE_FREE_LIST	38E2h	Head of the free lists of small blocks in the handle tables.
;	FIRST_HANDLE_TABLE	38E4h	Segment of the first handle table in the chain of handle tables.
;	LAST_HANDLE_TABLE	38E6h	Segment of the last handle table, the one new handles come from.
;	XREF_POOL_NEXT	38E8h	Next free paragraph in the cross-reference entry pool.
;	XREF_POOL_LEFT	38EAh	Paragraphs left in the cross-reference entry pool.
;	LIST_BANNER_PTR	38ECh	Pointer to the banner text LIST_INIT puts on the first page heading line.
;	LIST_SOURCE_NAME_PTR	38EEh	Pointer to the source file name LIST_INIT puts on the second page heading line.
;	SYMTAB_SECTION_PTR	38F0h	Current entry in the table at 3E6h of symbol table sections (kind, heading, writer).
;	DEPTH_FIELD	38F2h	Nesting depth field descriptor (%DEPTH), the first of LAYOUT_SOURCE_LINE.
;	DEPTH_FIELD_GAP	38F6h	Blanks after the nesting depth field (field descriptor at 38F2h, offset 4).
;	DEPTH_FIELD_WIDTH	38F8h	Width of the nesting depth field set by %DEPTH (field descriptor at 38F2h, offset 6).
;	LINUM_FIELD	38FCh	Line number field descriptor, its first word the first text buffer segment.
;	PCNT_FIELD	3906h	Location counter field descriptor (%PCNT).
;	PCNT_FIELD_GAP	390Ah	Blanks after the location counter field (field descriptor at 3906h, offset 4).
;	PCNT_FIELD_WIDTH	390Ch	Width of the location counter field set by %PCNT (field descriptor at 3906h, offset 6).
;	LIST_CODE_FIELD	3910h	Code bytes field descriptor (%BIN), also the type and value column of the symbol table.
;	LIST_TEXT_FIELD	391Ah	Source text field descriptor (%TEXT), also the name column of the symbol table.
;	BANNER_FIELD	3924h	Field descriptor of the first page heading line, with banner, date and time.
;	BANNER_FIELD_BUFFER	3926h	Text buffer segment of the first page heading line with banner, date and time (descriptor at 3924h).
;	BANNER_FIELD_WIDTH	392Ah	Width of the first page heading line field (descriptor at 3924h).
;	SOURCE_FIELD	392Eh	Field descriptor of the page heading line with the source file name.
;	SOURCE_FIELD_BUFFER	3930h	Text buffer segment of the page heading line with the source file name (descriptor at 392Eh).
;	SOURCE_FIELD_WIDTH	3934h	Width of the source file name heading field (descriptor at 392Eh).
;	TITLE_FIELD	3938h	Field descriptor of the TITLE heading line.
;	TITLE_FIELD_WIDTH	393Eh	Width of the TITLE heading field, the page width (descriptor at 3938h).
;	SUBTITLE_FIELD	3942h	Field descriptor of the SUBTTL heading line.
;	SUBTITLE_FIELD_WIDTH	3948h	Width of the SUBTTL heading field, the page width (descriptor at 3942h).
;	XREF_FIELD	394Ch	Field descriptor of the symbol table's cross reference column.
;	XREF_FIELD_WIDTH	3952h	Width of the symbol table's cross reference column (descriptor at 394Ch).
;	LIST_ERROR_FIELD	3956h	Error message field descriptor: the listing's error buffer, a block per message, each listed on a line of the page width below its source line (LIST_ERROR_LINE; only the first under %TRUNC).
;	LIST_OUT_POS	3960h	Offset of the end of the text in the listing output buffer, a far pointer with the buffer segment.
;	LIST_BUFFER_BYTES	3964h	Size in bytes of the listing output buffer.
;	LIST_LINE_START	3966h	Offset in the output buffer where the listing line being built starts.
;	LIST_BUFFER_PARAS	3968h	Size in paragraphs of the listing output buffer, for freeing it.
;	XREF_RECORD_START	396Ah	Offset in the output buffer of the cross reference record being built.
;	LIST_FILE_HANDLE	396Ch	DOS handle of the listing or cross reference file, 0 when closed.
;	LIST_PAGE_NUMBER	396Eh	Page number within the current listing section.
;	LIST_SECTION_NUMBER	3970h	Listing section number advanced by PAGE +.
;	LIST_PAGE_LINES	3972h	Lines written on the current listing page.
;	LIST_LINE_NUMBER	3974h	Listing line number shown in the line number field and kept in cross reference entries.
;	LIST_VALUE	3976h	Doubleword value or location to be written as hex in a listing field.
;	LIST_PAGE_LENGTH	397Ah	Lines per listing page set by %PAGESIZE, 62 by default.
;	LIST_PAGE_WIDTH	397Ch	Columns per listing page set by %PAGESIZE, 132 by default.
;	XREF_SOURCE_NUMBER	3980h	Number of the next source file record in the cross reference file.
;	SYMTAB_SYMBOL	3982h	Symbol whose symbol table line is being written.
;	SYMTAB_GROUP	3984h	Group whose member segments are being listed in the segment table.
;	SYMTAB_SYMBOL_INFO	3986h	Word at +1Ch of the listed symbol (SYMBOL_KIND's DI), or a structure member's type symbol (SMNODE_TYPE); read only for a label or member, as its type symbol, whose name is written after a Struct type (SYMTAB_STRUC_NAME).
;	SYMTAB_SYMBOL_SEGMENT	3988h	Segment of the listed label, shown before its value or as ----.
;	SYMTAB_SEGMENT_ATTRS	398Ah	Attribute bits of the listed segment: size, alignment and combine type.
;	SYMTAB_ENTRY	398Ch	Sorted symbol list entry being listed or written to the cross reference file.
;	XREF_TREE_PARENT	398Eh	Parent node where taking symbols in name order from the cross reference tree goes on.
;	SORTED_SYMBOLS_TAIL	3990h	Last entry of the sorted symbol list while it is being built.
;	SORTED_SYMBOLS	3992h	First entry of the list of symbols sorted by name.
;	XREF_TREE_ROOT	3994h	Root of the name ordered tree of symbols with cross reference entries.
;	SYMTAB_SYMBOL_KIND	3996h	Kind byte of the listed symbol from FAR_SYMBOL_KIND.
;	LIST_AT_PAGE_TOP	3997h	Set when the listing is at the top of a page and needs a heading.
;	LIST_LINE_UNLISTED	3998h	Nonzero when the current line is not listed; also holds a symbol class flag for cross reference records.
;	LIST_LINE_CONTINUES	3999h	Set when a field did not fit and a continuation line follows.
;	TABLE_HEADING_PENDING	399Ah	Set when the next table section or message line still needs its heading.
;	LIST_TAB_SIZE	399Bh	Tab width set by %TABSIZE, 8 by default.
;	HASH_TABLE_SEG	399Eh	Segment of the symbol hash table.
;	HASH_TABLE_PARAS	39A0h	Size in paragraphs of the symbol hash table.
;	HASH_TABLE_SLOTS	39A2h	Number of slots in the symbol hash table set by /kh.
;	HASH_SLOTS_LEFT	39A4h	Count of symbol hash table slots still free.
;	HASH_SLOT_MASK	39A6h	Mask turning a hash into a byte offset of a hash table slot.
;	SYMBOL_POOL_NEXT	39A8h	Next free symbol block in the pool of 200h paragraphs.
;	SYMBOL_POOL_LEFT	39AAh	Paragraphs left in the symbol block pool.
;	SYMBOL_DATA_POOL_NEXT	39ACh	Next free paragraph in the symbol data pool.
;	SYMBOL_DATA_POOL_LEFT	39AEh	Paragraphs left in the symbol data pool.
;	FOR_EACH_SYMBOL_ROUTINE	39B4h	Routine FOR_EACH_SYMBOL calls for every symbol.
;	SIGNIFICANT_NAME_END	39B6h	End of the significant part of the name at 3E0Ch, by the /mv length.
;	LEXER_FLAGS	39B8h	Lexer flag bits set for one token, such as no text macro expansion.
;	NEAR_PTR_TYPE_CACHE	39B9h	Ten word table of debug type indexes for near pointers to each basic type, cleared each pass.
;	FAR_PTR_TYPE_CACHE	39CDh	Ten word table of debug type indexes for far pointers to each basic type.
;	NEAR32_PTR_TYPE_CACHE	39E1h	Ten word table of debug type indexes for 32 bit near pointers to each basic type.
;	FAR32_PTR_TYPE_CACHE	39F5h	Ten word table of debug type indexes for 32 bit far pointers to each basic type.
;	LINE_BUFFER	3A0Ah	Buffer holding the current source line, also used for the source file name on the command line.
;	LINE_SCAN_POS	3E0Ah	Pointer to where tokenizing of the current line continues.
;	NAME_BUFFER	3E0Ch	Buffer for the current name, string or number text, also the object file name on the command line.
;	MACRO_ARGS_LENGTH	460Ch	Length of the macro or IRP argument text gathered at 420Ch.
;	TOKEN_TABLE	460Eh	Array of the current line's tokens indexed by SI.
;	TOKENS_END	4E0Eh	Offset just past the last stored token of the line.
;	CURRENT_MACRO_BLOCK	4E10h	Segment of the macro, REPT or IRP block being expanded, with its parameter and LOCAL lists.
;	SUBST_FIND_ROUTINE	4E12h	Near routine SUBSTITUTE_LINE calls to look up a dummy argument name.
;	SUBST_TEXT_ROUTINE	4E14h	Near routine SUBSTITUTE_LINE calls to get a dummy argument's replacement text.
;	LINE_FULLY_TOKENIZED	4E16h	Set when the whole line has been tokenized so SKIP_REST_OF_LINE does nothing.
;	SPARE_FILE_HANDLES	4E18h	Count of file handles DOS_INIT could open, up to 16, used to limit open source files.
;	COUNTRY_INFO	4E1Ah	DOS country information buffer whose first word is the date format.
;	INCLUDE_PATH_HEAD	4E3Ah	First block of the list of include directories.
;	INCLUDE_PATH_TAIL	4E3Ch	Last block of the list of include directories where new ones are added.
;	READ_SOURCE_SEGMENT	4EB6h	Segment of the source context being read now.
;	NEXT_SOURCE	4EB8h	Source context pushed for an INCLUDE or queued text that becomes current when it starts.
;	SOURCE_LIST_HEAD	4EBAh	First of all source records, linked through offset 0Ah.
;	SOURCE_LIST_TAIL	4EBCh	Last source record where new ones are linked.
;	BUFFERED_SOURCE_HEAD	4EBEh	Oldest source in the list of sources holding a buffer, reclaimed first.
;	BUFFERED_SOURCE_TAIL	4EC0h	Newest source in the list of sources holding a buffer.
;	OPEN_FILE_HEAD	4EC2h	Least recently used open source file, closed first when too many are open.
;	OPEN_FILE_TAIL	4EC4h	Most recently used open source file.
;	SOURCE_PARAS_LEFT	4EC6h	Paragraphs of memory still allowed for source buffers.
;	OPEN_FILES_LEFT	4EC8h	How many more source files may be open at once.
;	SOURCE_READ_SIZE	4ECAh	Bytes read into a source buffer at a time.
;	TEXT_QUEUE_SEG	4ECCh	Block of the queue of generated text lines.
;	TEXT_QUEUE_PTR	4ECEh	Far pointer to the link where the next text block of the chain being built is stored (first a source's SRC_BLOCKS, then the last block's +0).
;	SOURCE_POOL_SEG	4ED2h	Next free paragraph of the source record pool (ALLOC_SOURCE_RECORD).
;	SOURCE_POOL_LEFT	4ED4h	Paragraphs left in the source record pool.
;	SOURCE_FILE_CALLBACK	4ED6h	Far routine FOR_EACH_SOURCE_FILE calls for every source file.
;	ERROR_LIST_HEAD	4EDAh	First recorded error in the list of error records.
;	ERROR_LIST_TAIL	4EDCh	Last recorded error in the list.
;	ERROR_MERGE_POS	4EDEh	Place in the error list where errors of a later pass are merged by line.
;	NEXT_LISTED_ERROR	4EE0h	Next recorded error to put in the listing before its line.
;	ERROR_PRINT_ROUTINE	4EE2h	Routine REPORT_ERRORS uses to print each error.
;	MESSAGES_TO_REPORT	4EE4h	Countdown of messages still to report, errors and warnings both.
;	ERRORS_TO_REPORT	4EE6h	Countdown of errors still to report, warnings not counted.
;	OBJ_ITEM_HEAD	4FE8h	First item of the object module's item list.
;	OBJ_ITEM_TAIL	4FEAh	Last item of the object module's item list.
;	SORTED_SEGMENT_HEAD	4FECh	First of the segment items sorted by name for the /a option.
;	SORTED_SEGMENT_TAIL	4FEEh	Last of the segment items sorted by name for the /a option.
;	NEXT_TYPE_INDEX	4FF0h	Next debug type index to give out.
;	OBJ_POOL_SEG	4FF2h	Next free paragraph of the object item pool.
;	OBJ_POOL_LEFT	4FF4h	Paragraphs left in the object item pool.
;	OBJ_DATA_BLOCK	4FF6h	Open block (object item kind 5) of the debug entry stream: ?DEBUG records, scope begin/end, local symbols and ?DEBUG L lines (OBJ_DATA_ROOM; WRITE_DEBUG_STREAMS).
;	DEBUG_STREAM_BLOCK	4FF8h	Open debug stream block where line entries are noted.
;	LINE_SOURCE_FILE	4FFAh	Source file item of the last line number noted or written.
;	LINE_SEGMENT	4FFCh	Segment of the current line number record.
;	LINE_GROUP	4FFEh	Group of the current line number record.
;	LINE_OFFSET	5000h	Code offset of the current line number, low word.
;	LINE_NUMBER	5004h	Current source line number for line number records.
;	LINES_RECORD_OPEN	5006h	Set while a line number record is being built.
;	THEADR_TEXT_PTR	5007h	Module title text given to WRITE_OBJECT_MODULE for the THEADR record.
;	KIND_ITEM_WRITTEN	5009h	Set when an item of the kind being walked wrote its record, such as the module header.
;	LIDATA_RECORD_OPEN	500Ah	Set when a DUP block began a repeat record that must be ended.
;	DATA_SEGMENT_INDEX	500Ch	Index of the segment whose data records are being written.
;	DATA_OFFSET	500Eh	Offset of the data record being written, low word.
;	DATA_RUN_START	5012h	First stream entry of the run written as one LEDATA record.
;	DATA_RUN_END	5014h	Stream entry where the current data run stops.
;	LIDATA_BLOCK_HEADER	5016h	Size of a repeat block header, 4 or 6 bytes with 32 bit counts.
;	LIDATA_LEAF_HEADER	5018h	Size of a leaf repeat block header, 5 or 7 bytes with 32 bit counts.
;	OBJ_BUFFER_SIZE	501Ah	Size in bytes of the object record buffer.
;	COMDEF_LENGTH	501Ch	Length or count WRITE_COMDEF puts in the record, low word.
;	COMDEF_DATA_TYPE	5020h	Kind passed in CH to WRITE_COMDEF choosing near 62h, far 61h or another data type byte.
;	PENDING_RECORD_TYPE	5021h	Type of the object record being built, zero when none is pending.
;	PENDING_RECORD_KEY	5022h	Base segment index of the pending LINNUM record, or the offset of the pending COMENT record's flag byte for member records.
;	LINNUM_GROUP_INDEX	5024h	Base group index of the pending LINNUM record, compared to decide whether a line entry can join it.
;	PENDING_RECORD_END	5026h	Far pointer to the end of the object record being built in the record buffer.
;	OBJ_BUFFER_USED	502Ah	Bytes used in the record buffer, where the current object record starts.
;	TRANSLATOR_TEXT	502Ch	Pointer to the translator text written in the COMENT after THEADR.
;	LNAMES_INDEX_COUNT	502Eh	Count of names written in LNAMES records, the last name index.
;	GROUP_INDEX_COUNT	5030h	Count of GRPDEF records written, the last group index.
;	SEGMENT_INDEX_COUNT	5032h	Count of SEGDEF records written, the last segment index.
;	EXTERNAL_INDEX_COUNT	5034h	Count of externals written in EXTDEF records, the last external index.
;	SOURCE_FILE_INDEX_COUNT	5036h	Count of source file debug records written, the last source file index.
;	SEGDEF_NAME_INDEX	5038h	Name index of the segment's name for the SEGDEF record being written.
;	SEGDEF_CLASS_INDEX	503Ah	Name index of the segment's class for the SEGDEF record being written.
;	DATA_RECORD_SEGMENT	503Ch	Segment index of the LEDATA or LIDATA record being written.
;	DATA_RECORD_START	503Eh	Offset in the record buffer where the data bytes of the LEDATA or LIDATA record start.
;	OBJ_FILE_HANDLE	5040h	DOS handle of the object file, zero when closed.
;	SEGDEF_SIZE_LOW	5042h	Low word of the segment size for the SEGDEF record, used to set the big flag.
;	OMF_RECORD_32BIT	5044h	Set when the LIDATA or MODEND record being written uses 32 bit fields.
;	SEGMENT_STACK	5046h	Chain of blocks saving the enclosing segments of nested segment definitions.
;	DUP_STACK	5048h	Chain of blocks for the open DUP blocks, each saving the outer data list and location.
;	PROC_STACK	504Ah	Chain of blocks saving the enclosing procedures' state for nested procedures.
;	STRUCTURE_STACK	504Ch	Chain of blocks saving the state of enclosing structures being defined.
;	EMITTED_COUNT	504Eh	Number of code bytes emitted for the current line.
;	EMITTED_BYTES	5050h	Buffer of the code bytes emitted for the current line.
;	LIST_FIXUP_MARK	5150h	Kind of fixup on the emitted bytes, used for the listing's fixup letter.
;	SOURCE_LINE_NUMBER	5152h	Line number of the current line in its source.
;	LOCATION_COUNTER	5154h	Low word of the location counter in the current segment or structure.
;	LINE_START_LOCATION	5158h	Location counter at the start of the current line, kept for the multipass list.
;	LOCAL_SCOPE_PROC	515Ch	Symbol (a procedure, or outside one a label) that scopes local @@ names; with /zi its debug scope begins when it is set (SET_LOCAL_SCOPE_PROC) and ends when it is cleared (END_LOCAL_SCOPE).
;	LINE_SOURCE	515Eh	Source block the current line was read from.
;	MODE_FLAGS	5160h	Assembly mode flags set by IDEAL, MASM, QUIRKS, LOCALS, JUMPS, SMART, EMUL, MULTERRS and the processor directives.
;	CURRENT_SEGMENT	5162h	Segment symbol of the currently open segment.
;	LOCAL_PREFIX	5164h	Two character prefix marking local symbols, @@ by default or set by LOCALS.
;	WARNING_FLAGS	5166h	Enabled warning classes set by WARN and NOWARN.
;	LINE_START_ANON_LABEL	5168h	Anonymous label counter at the start of the line, restored on multipass replay.
;	RADIX_AND_STACK_FLAGS	516Ah	Radix code in the low bits plus far procedure, in procedure, FARSTACK and TPASCAL flags.
;	MODEL_AND_LANGUAGE	516Bh	Memory model code with the default language in bits 4 to 6.
;	SCOPE_START_SOURCE	516Ch	Source block where the current procedure scope began.
;	SCOPE_START_LINE	516Eh	Line number where the current procedure scope began.
;	USES_REGISTERS	5170h	Table of the registers named in the procedure's USES list.
;	PROC_ARG_SIZE	5180h	Size of the current procedure's arguments, low word.
;	PROC_LOCAL_SIZE	5184h	Size of the current procedure's local variables, low word.
;	CURRENT_DATA_LIST	5188h	Data list of the current segment, structure or DUP block that emitted data goes to.
;	UNION_START_LOCATION	518Ah	Location where the current structure or union member block started.
;	STRUC_MAX_MEMBER_SIZE	518Eh	Largest member size seen in the structure or union being defined.
;	LOCAL_NAME_COUNTER	5192h	Counter for the generated ?? names of macro LOCAL symbols.
;	CURRENT_STRUCTURE	5194h	Symbol of the structure being defined, zero outside a structure.
;	CURRENT_PROC	5196h	Symbol of the open procedure.
;	LISTING_FLAGS	5198h	Listing control flags set by the percent listing directives such as TRUNC, SYMS, CREF, TOC and MACS.
;	ANON_LABEL_COUNTER	519Ah	Number of the next anonymous @@ label, used for @B and @F references.
;	TITLE_LENGTH	519Ch	Length of the listing title text kept at 51ABh.
;	USES_COUNT	519Eh	Number of registers in the procedure's USES list.
;	LOCATION_LISTED	519Fh	Set when the line's location has already been put in the listing line.
;	END_SEEN	51A0h	Set when the END directive has been assembled, stopping the pass.
;	STRUC_IS_UNION	51A1h	Kind of the structure being defined, nonzero for a union.
;	LISTCTL_DEPTH	51A2h	Number of listing control words saved by PUSHLCTL.
;	PROC_LANGUAGE_FLAGS	51A3h	Current procedure's language and prolog type, with a flag for a pending prolog.
;	MODEL_PROLOG_TYPE	51A4h	Default prolog type given by the MODEL directive's language modifier.
;	STARTUP_SEEN	51A5h	Set once STARTUPCODE has emitted the startup code.
;	COND_DEPTH	51A6h	Nesting depth of open conditional blocks.
;	COND_FALSE_LEVEL	51A7h	Conditional level from which assembly is turned off, zero when assembling.
;	COND_TRUE_LEVEL	51A8h	Conditional level whose block was true, so a following ELSE is false.
;	PREFIX_EMITTED	51A9h	Set when a prefix or segment override was emitted alone on the line.
;	SIMPLIFIED_SEG_DEPTH	51AAh	Count of segments opened by simplified segment directives.
;	PASS_LIST_HEAD	52ACh	Head of the multipass list of source places with their location counters and states.
;	PASS_BLOCK_NEXT	52AEh	Next free paragraph in the block holding multipass list entries.
;	PASS_BLOCK_PARAS_LEFT	52B0h	Paragraphs left in the block holding multipass list entries.
;	PASS_LINE_ROUTINE	52B2h	Routine PASS_RUN calls to assemble each line.
;	PASS_STOP_ROUTINE	52B4h	Routine PASS_RUN calls after each line to test whether the pass stops.
;	PASS_TAIL_LINK	52B6h	Far pointer to the link word where the next multi pass entry is chained, also the current entry in PASS_RUN_2.
;	PASS_LAST_STATE_ENTRY	52BAh	Segment of the last pass list entry that holds a full copy of the assembly state.
;	PASS_STATE_LINE	52BCh	Source line word taken from the last state entry, compared with the current line when replaying.
;	PASS_EXPECTED_LOCATION	52BEh	Location counter the last pass reached after this line, checked by PASS_COMPARE_LOCATION.
;	NUMBER_BUFFER	53C2h	Buffer of up to ten bytes holding a parsed number, quoted value or 80 bit real.
;	OLD_DIVIDE_VECTOR	55C2h	Saved offset of the divide overflow interrupt vector while assembling.
;	DIVIDE_OVERFLOW_FLAG	55D0h	Set by the divide overflow interrupt handler when a DIV overflowed.
;	NUMBER_NEGATIVE	55D1h	Nonzero when the number being converted carries a minus sign.
;	LEFT_OPERAND	55D2h	Segment of the first or left operand record of the instruction or expression.
;	MIDDLE_OPERAND	55D4h	Segment of the middle operand of a three operand instruction, also a member name temporary.
;	RIGHT_OPERAND	55D6h	Segment of the last or right operand record of the instruction or expression.
;	DEST_WRITTEN_FLAG	55D8h	Nonzero when the encoder writes its destination operand, as in INC, shifts or arithmetic other than CMP.
;	DEFAULT_SEGMENT_REG	55DAh	Register symbol of the default segment register for the memory operand, DS or ES.
;	FIRST_REGISTER_SYMBOL	55DCh	First register keyword symbol, the base for register numbers.
;	FIRST_TYPE_SYMBOL	55DEh	First type keyword symbol such as BYTE or WORD, the base for the type size table.
;	KEPT_OPERAND_NEXT	55E0h	Next free paragraph of the pool for operands kept in symbol values.
;	KEPT_OPERAND_LEFT	55E2h	Paragraphs left in the kept operand pool.
;	OPERAND_BLOCK_LIST	55E4h	Segment of the newest operand pool block, the head of the block chain.
;	OPERAND_POOL_NEXT	55E6h	Next free paragraph in the current operand pool block.
;	OPERAND_POOL_LEFT	55E8h	Paragraphs left in the current operand pool block.
;	REGISTER_SYMBOLS	55EAh	Table of register symbols in keyword order, starting with AL.
;	SYMBOL_ADD	5668h	Instruction symbol ADD in the keyword symbol table at 5642h.
;	SYMBOL_SUB	566Ah	Instruction symbol SUB in the keyword symbol table at 5642h.
;	SYMBOL_CMP	566Ch	Instruction symbol CMP in the keyword symbol table at 5642h.
;	SYMBOL_MOV	566Eh	Instruction symbol MOV in the keyword symbol table at 5642h.
;	SYMBOL_JMP	5670h	Instruction symbol JMP in the keyword symbol table at 5642h.
;	SYMBOL_CALL	5672h	Instruction symbol CALL in the keyword symbol table at 5642h.
;	SYMBOL_PUSH	5674h	Instruction symbol PUSH in the keyword symbol table at 5642h.
;	SYMBOL_POP	5676h	Instruction symbol POP in the keyword symbol table at 5642h.
;	DATA_NAME_SYMBOL	5692h	Symbol of the name being defined by DB to DT, or 0 when there is none.
;	INIT_STRUC_TYPE	5694h	Structure or record type whose instance is being initialized.
;	DATA_ITEM_COUNT	5696h	Element count or size of the data item just defined, used for its debug type.
;	DUP_REPEAT_COUNT	569Ah	Repeat count before DUP, reused as the start location of a structure instance.
;	INIT_TOKEN_POS	569Eh	Token position inside the angle bracket initializer of a structure or record.
;	INIT_MEMBER_COUNT	56A0h	Number of members given a value in the current structure initializer.
;	INIT_VALUE_LEFT	56A2h	Bytes of an initializer value not yet used by members, an error when nonzero.
;	INIT_MEMBER_SIZE	56A4h	Size accumulated over a member's fields while initializing a structure.
;	DATA_TYPE_SYMBOL	56A8h	Type symbol of the data being defined, 0 for plain DB to DT.
;	DATA_VALUE_HANDLER	56AAh	Routine that parses one ordinary value of a data definition.
;	DATA_FIRST_TOKEN_HANDLER	56ACh	Routine that fetches the first token of each data item.
;	DATA_UNINIT_HANDLER	56AEh	Routine that handles an uninitialized question mark data item.
;	DATA_PTR_TARGET	56B0h	Target type of a pointer data value, used for its debug pointer type.
;	DATA_PTR_TARGET_CODE	56B2h	Type code of what a pointer data item points to, passed in BL to the debug pointer type routines.
;	DATA_VALUE_KIND	56B3h	Pointer kind of the current data value, the index into DATA_ITEM_DEBUG_TYPE's table at 1F94h.
;	DATA_DEBUG_TYPE_INDEX	56B4h	Debug type index already known for structure data, zero when DATA_DEBUG_TYPE must compute it.
;	DATA_TYPE_CODE	56B6h	Type code of the data being defined, the DB to DT size code with bit 20h set.
;	ENCODER_CODE	56B8h	Code word the instruction keyword passes in AX, saved by the encoder for its body routine.
;	STATEMENT_NAME_SYMBOL	56BAh	Symbol of the name a statement defines, such as a text macro or a simplified segment.
;	MACRO_BLOCK	56BCh	Segment of the macro, repeat block or record being defined.
;	EQU_START_POS	56BEh	Token position after EQU, where the line is tokenized again in MASM mode.
;	LIST_ITEM_ROUTINE	56C0h	Routine PARSE_LIST calls for each item of a comma separated list.
;	CODESIZE_TEXT	56C2h	Text digit of @CodeSize set by the MODEL directive.
;	DATASIZE_TEXT	56C3h	Text digit of @DataSize set by the MODEL directive.
;	WORDSIZE_TEXT	56C4h	Text digit of @WordSize, 2 or 4 in a USE32 segment.
;	MODEL_TEXT	56C5h	Text digit of @Model set by the MODEL directive.
;	ITEM_NAME_SYMBOL	56C6h	Symbol of the name of the current EXTRN, GLOBAL, ARG, LOCAL or PROC item.
;	ITEM_NAME_TOKEN	56C8h	Token of the current item's name, also used to spot NEAR or FAR in COMM.
;	ITEM_TYPE_SYMBOL	56CAh	Symbol of the type given to the current item, checked for an illegal forward reference.
;	ITEM_TYPE_STRUC	56CCh	Structure of the type given to the current item.
;	ITEM_PTR_TARGET_TYPE	56CEh	Type code that a pointer type of the current item points to.
;	ITEM_PTR_KIND	56CFh	Pointer kind of the current item's type, the index into the table at 1FFAh.
;	ITEM_PTR_TARGET_STRUC	56D0h	Structure that a pointer type of the current item points to.
;	ITEM_COUNT	56D2h	Element count of the current item as a dword, the counts multiplied.
;	ITEM_BRACKET_COUNT	56D6h	Count in brackets after the item's name as a dword, 1 by default.
;	ITEM_COUNT_GIVEN	56DAh	Set when the item had an explicit count, so a byte argument is not widened to a word.
;	COMM_DISTANCE	56DBh	Distance of a COMM item, 0 for NEAR and 8 for FAR.
;	ITEM_TYPE_CODE	56DCh	Type code of the type given to the current item.
;	PARSED_LANGUAGE	56DDh	Language bits parsed before a name or procedure, in the model byte's form.
;	PARSED_PROLOG_TYPE	56DEh	Prolog type parsed before a name, NORMAL, WINDOWS, ODDNEAR or ODDFAR.
;	ARG_FRAME_START	56E0h	Frame offset of the first argument, subtracted to get the arguments' total size.
;	FRAME_OFFSET	56E2h	Running BP frame offset of the next ARG or LOCAL item as a dword.
;	STRUC_KIND	56E6h	Kind of the structure being opened, 1 for a union.
;	SEGMENT_CLASS_NAME	56E8h	Class name of the segment being opened.
;	SEGMENT_FRAME_ACCESS	56EAh	The frame of a SEGMENT AT, the enclosing segment for VIRTUAL, or else the access type (low 2 bits, READONLY .. READWRITE) with bit 2 (set by those attributes, by USE32 and by a 32-bit simplified segment), of the segment being opened.
;	SEGMENT_USE_GIVEN	56ECh	Set when USE16 or USE32 was given or the segment already exists.
;	SEGMENT_ATTR_FLAGS	56EDh	Alignment (bits 5-7), combine type (bits 2-4), VIRTUAL (bit 1) and USE32 (bit 0) of the segment being opened.
;	MACRO_NESTING	56EEh	Nesting depth of MACRO, REPT and IRP blocks while a body is read up to its ENDM.
;	REPT_COUNT	56F0h	Repeat count of a REPT block as a dword.
;	MACRO_LINE_START	56F4h	Start of the macro body line being read, kept for storing the line.
;	MACRO_LINE_TOKEN_POS	56F6h	Token position of the first word of a macro body line.
;	RECORD_WIDTH	56F8h	Total width in bits of the RECORD fields so far.
;	RECORD_FIELD_NAME	56FAh	Name symbol of the RECORD field being defined.
;	RECORD_FIELD_BIT_POS	56FCh	Bit position of the RECORD field, the width of the fields before it.
;	RECORD_FIELD_WIDTH	56FEh	Width in bits of the RECORD field being defined.
;	RECORD_FIELD_VALUE	5700h	Default value of the RECORD field as a dword.
;	TEXT_STRING_BASE	5704h	Start of the text string being worked on by SUBSTR or INSTR.
;	TEXT_STRING_POS	5706h	Current position in the text string for SUBSTR, INSTR and CATSTR.
;	TEXT_STRING_LENGTH	5708h	Length of the text left for SUBSTR, INSTR and CATSTR.
;	LISTING_CONTROL_STACK	570Ah	Stack of 16 saved listing control words for %PUSHLCTL and %POPLCTL.
;	BANNER_STRING_PTR	572Ah	Pointer to the Turbo Assembler version string for the listing header and object file.
;	IDEAL_FIRST_KEYWORD	572Ch	Symbol of the first keyword usable in Ideal mode, past the MASM only ones.
;	FIRST_KEYWORD_SYMBOL	572Eh	Symbol of the first keyword loaded, the base for the statement dispatch tables.
;	STATEMENT_NAME_POS	5730h	Token position of the statement's first name, used to decorate a procedure name.
;	STATEMENT_RESTART_POS	5732h	Saved token position from which a MASM statement is tokenized again.
;	STATEMENT_DISPATCHER	5734h	Statement dispatcher for the mode, STATEMENT_MASM or STATEMENT_IDEAL.
;	NAMED_KEYWORD_TABLE	5736h	Table of keyword symbols that may follow a name, 5800h or 5808h by mode.
;	NAMED_KEYWORD_COUNT	5738h	Number of entries searched in the named statement keyword table.
;	NAMED_HANDLER_BASE	573Ah	Index base used to pick a named statement's handler from the table at 2114h.
;	MASM_KEYWORD_LIMIT	573Ch	Twice the number of keywords that may start a MASM statement before a name.
;	SYM_LT	573Eh	Symbol of the less than sign, first entry of the keyword symbols ASSEMBLE_INIT loads.
;	SYM_GT	5740h	Symbol of the greater than sign.
;	SYM_QUESTION	5742h	Symbol of the question mark for uninitialized data.
;	SYM_MACRO	5744h	Symbol of the MACRO keyword.
;	SYM_REPT	5746h	Symbol of the REPT keyword.
;	SYM_IRP	5748h	Symbol of the IRP keyword.
;	SYM_IRPC	574Ah	Symbol of the IRPC keyword.
;	SYM_PERCENT	574Ch	Symbol of the percent sign.
;	SYM_ENDM	574Eh	Symbol of the ENDM keyword.
;	SYM_LOCAL	5750h	Symbol of the LOCAL keyword.
;	SYM_RETURNS	5752h	Symbol of the RETURNS keyword of ARG.
;	SYM_AT_AT	5754h	Symbol of the anonymous label name @@.
;	SYM_AT_B	5756h	Symbol of @B, the previous anonymous label.
;	SYM_AT_F	5758h	Symbol of @F, the next anonymous label.
;	SYM_CODESIZE	575Ah	Symbol handle of the model equate @CodeSize.
;	SYM_DATASIZE	575Ch	Symbol handle of the model equate @DataSize.
;	SYM_FILENAME	575Eh	Symbol handle of the text equate @FileName.
;	SYM_CPU	5760h	Symbol handle of the equate @Cpu.
;	SYM_WORDSIZE	5762h	Symbol handle of the equate @WordSize.
;	SYM_MODEL	5764h	Symbol handle of the model equate @Model.
;	SYM_CURSEG	5766h	Symbol handle of the equate @curseg.
;	SYM_CODE	5768h	Symbol handle of the equate @code.
;	SYM_DATA	576Ah	Symbol handle of the equate @data.
;	SYM_FARDATA	576Ch	Symbol handle of the equate @fardata.
;	SYM_FARDATA_UNINIT	576Eh	Symbol handle of the equate @fardata?.
;	SYM_CODE_CLASS	5770h	Name handle of the class CODE used by the simplified code segment.
;	SYM_DATA_CLASS	5772h	Name handle of DATA, the data segments' class and also a keyword token.
;	SYM_CONST	5774h	Name handle of CONST for the simplified CONST segment.
;	SYM_BSS_CLASS	5776h	Name handle of the class BSS for the uninitialized data segment.
;	SYM_STACK	5778h	Name handle of STACK for the simplified stack segment.
;	SYM_FAR_DATA	577Ah	Name handle of the segment name FAR_DATA.
;	SYM_FAR_BSS	577Ch	Name handle of the segment name FAR_BSS.
;	SYM_TEXT_SEGMENT	577Eh	Name handle of the code segment name _TEXT.
;	SYM_DATA_SEGMENT	5780h	Name handle of the data segment name _DATA.
;	SYM_BSS_SEGMENT	5782h	Name handle of the segment name _BSS.
;	SYM_DGROUP	5784h	Name handle of the group DGROUP.
;	KW_COLON	5808h	Keyword token value of the colon.
;	KW_EQUALS	580Ah	Keyword token value of the equals sign.
;	KW_DB	580Ch	Keyword token value of DB.
;	KW_DW	580Eh	Keyword token value of DW.
;	KW_DD	5810h	Keyword token value of DD.
;	KW_RBRACKET	5830h	Keyword token value of the closing bracket.
;	KW_DUP	5832h	Keyword token value of DUP.
;	KW_DOT	5834h	Keyword token value of the period member operator.
;	KW_RPAREN	5836h	Keyword token value of the closing parenthesis.
;	KW_COMMA	5838h	Keyword token value of the comma.
;	KW_DOLLAR	583Ah	Keyword token value of the location counter symbol $.
;	KW_ABS	583Ch	Keyword token value of ABS.
;	KW_USES	583Eh	Keyword token value of USES.
;	KW_ST	5840h	Keyword token value of the coprocessor stack ST.
;	KW_NOTHING	5842h	Keyword token value of NOTHING.
;	KW_PTR	5844h	Keyword token value of PTR.
;	KW_NEAR	5858h	Keyword token value of NEAR.
;	KW_FAR	585Ah	Keyword token value of FAR.
;	KW_PROC	585Ch	Keyword token value of PROC.
;	KW_DATAPTR	585Eh	Keyword token value of DATAPTR.
;	KW_CODEPTR	5860h	Keyword token value of CODEPTR.
;	KW_DOT_TYPE	5862h	Keyword token value of the .TYPE operator.
;	KW_SHORT	5864h	Keyword token value of SHORT.
;	KW_SMALL	5866h	Keyword token value of SMALL.
;	KW_LARGE	5868h	Keyword token value of LARGE.
;	KW_SYMTYPE	586Ah	Keyword token value of SYMTYPE.
;	KW_OR	586Ch	Keyword token value of OR.
;	KW_XOR	586Eh	Keyword token value of XOR.
;	KW_AND	5870h	Keyword token value of AND.
;	KW_NOT	5872h	Keyword token value of NOT.
;	KW_PLUS	5880h	Keyword token value of the plus sign.
;	KW_MINUS	5882h	Keyword token value of the minus sign.
;	KW_TYPE	588Eh	Keyword token value of TYPE.
;	KW_HIGH	5890h	Keyword token value of HIGH.
;	KW_LOW	5892h	Keyword token value of LOW.
;	KW_OFFSET	5894h	Keyword token value of OFFSET, written to the listing as operand text.
;	KW_LBRACKET	589Ah	Keyword token value of the opening bracket.
;	KW_LPAREN	589Ch	Keyword token value of the opening parenthesis.
;	HASH_TABLE_SIZE	58A6h	Symbol hash table size passed to ASSEMBLE_INIT and given to ALLOC_HASH_TABLE.
;	MAIN_SOURCE_HANDLE	58A8h	Value returned by BEGIN_SOURCE_FILE and passed to each pass run.
;	TASM_VERSION	58AAh	Version word 0205h passed to ASSEMBLE_INIT, low byte the minor number for ??version.
;	MODULE_NAME_PTR	58ACh	Pointer to the module's base file name used for ??filename and @FileName.
;	SOURCE_FILE_NAME_PTR	58AEh	Pointer to the source file name opened for each pass.
;
; The bottom of the stack segment: labels at the start of M7's STK, then STACK_END, the top.
;	OBJ_FILE_NAME_PTR	58B0h	Pointer to the object file name, empty when no object file is wanted.
;	LIST_FILE_NAME_PTR	58B2h	Pointer to the listing file name, empty when no listing is wanted.
;	XREF_FILE_NAME_PTR	58B4h	Pointer to the cross reference file name written by WRITE_XREF_FILE.
;	INIT_MEMORY_FLAGS	58B6h	Start-up flags for ASSEMBLE_INIT: bit 0 no listing for this or any later file, bit 1 this is the last source file; each frees areas of INIT_DATA_AREAS.
;	LISTING_FILE_OPEN	58B7h	Set while a listing or cross reference file is open so a fatal error closes it.
;	OBJ_FILE_OPEN	58B8h	Set while the object file is being written so a fatal error finishes it.
;	OBJ_FILE_WRITTEN	58B9h	Set once the object file is written so a later fatal error deletes it.
;	STACK_END	5CBAh	The top of the stack: the end of STK and of DGROUP.

; Fields of TASM's heap blocks (ES, or DS, = the block's selector), by kind of block. Code
; that addresses a block of a kind tools could not tell from its ES still writes the field
; offset as a number. These are equates, not STRUCs: the symbol kinds overlay one offset.
; A symbol entry (2 paragraphs; NEW_SYMBOL builds it in M3): the header every symbol kind shares.
SYM_NAME	equ	0	; Far pointer to the name: offset (NEW_SYMBOL: DX after the copy).
SYM_NAME_SEG	equ	2	; The name's segment.
SYM_NAME_HANDLE	equ	4	; The handle of the small block holding the name (ALLOC_HANDLE).
SYM_NAME_LENGTH	equ	6	; The name's length, a byte.
SYM_KIND	equ	7	; Kind in the low 6 bits (below), 40h reserved word or redefinable (=), 80h public. Kinds: 0 undefined, 1 text macro, 2 macro, 3 structure, 4 structure member, 5 segment, 6 group, 7 register, 8 = equate, 9 external, 0Ah record field, 0Bh a name beginning with a digit, 0Ch numeric EQU, 0Dh record, 0Eh alias, 0Fh a label kept per source place, 10h a segment named only in a GROUP so far, 20h..3Fh labels and variables (the low 4 bits their type code).
SYM_NUMBER	equ	8	; The symbol's index in the object module, in the low 13 bits (SET_SYMBOL_NUMBER). Bit 15 (+1 bit 7): one more character of the name is stored (SYMBOL_NAME_TEXT); bit 13 referenced by a fixup, bit 14 PUBLICDLL.
SYM_SCOPE	equ	0Ah	; The procedure whose local scope (@@ names) the symbol belongs to, 0 for a global name (NEW_SYMBOL: DX, compared by HASH_LOOKUP).
SYM_TOKEN	equ	0Ch	; The token the lexer gives for the name (TOKEN_SYMBOL_DONE reads it): the symbol itself, set when it is made (NEW_SYMBOL, LEX_LOOKUP); when case matters (OPTION_FLAGS bit 1), the symbol of the name's upper-case spelling if there is one.
; The rest of a symbol entry by its kind (SYM_KIND); the offsets of one kind overlay another's.
SYM_DATA_BLOCK	equ	0Eh	; The symbol data block (one paragraph, DATA_*) of a text macro, macro, structure, register, = equate, record or alias; SYMBOL_DATA follows its chain in later passes.
UNDEF_SEGMENT	equ	0Eh	; Kind 0, undefined: the segment a GLOBAL declared it in (MAKE_GLOBAL).
UNDEF_FLAGS	equ	10h	; How the undefined name was used (NOTE_UNDEFINED_REF: 1, 6, 0Ah); 40h declared GLOBAL, 80h a GLOBAL whose type was asked for (GLOBAL_TYPE).
UNDEF_KIND	equ	11h	; The kind a GLOBAL gave it (MAKE_GLOBAL; 20h from NEW_SYMBOL).
UNDEF_TYPE	equ	1Ch	; The type a GLOBAL gave it (MAKE_GLOBAL).
LABEL_SEGMENT	equ	0Eh	; Kinds 20h..3Fh, labels and variables (low 4 bits the type code, 10h an external or communal one): the segment it is in (SET_SYMBOL_LOCATION: CX; an external: itself).
LABEL_OFFSET	equ	10h	; Its offset, low word (an external: its EXTDEF item, SYMBOL_OBJ_ITEM).
LABEL_OFFSET_HIGH	equ	12h	; Its offset, high word.
LABEL_SIZE	equ	14h	; A data label (types below 7, 0Ah): its size, low word (SET_SYMBOL_SIZE_LENGTH: AX, SYMBOL_SIZE); a code label (types 7 to 9): LABEL_CS_SEGMENT.
LABEL_SIZE_HIGH	equ	16h	; Its size, high word; a code label: LABEL_CS_FRAME.
LABEL_LENGTH	equ	18h	; Its element count, low word (LENGTH: SYMBOL_LENGTH; SET_SYMBOL_SIZE_LENGTH: CX; a COMM: its count), 1 by default.
LABEL_LENGTH_HIGH	equ	1Ah	; Its element count, high word.
LABEL_TYPE	equ	1Ch	; Its type: the structure or type symbol of a variable (CHECK_LABEL_NAME, DEFINE_HERE: AX).
LABEL_CS_SEGMENT	equ	14h	; A code label (types 7 to 9): the segment CS was assumed to at its definition (CS_ASSUMED_SEGMENT: AX; LABEL_LOCATION: CX).
LABEL_CS_FRAME	equ	16h	; A code label: the frame of that assumption (CS_ASSUMED_SEGMENT: BX; LABEL_LOCATION: BP).
SEG_ITEM	equ	0Eh	; Kind 5, segment (and 10h, a segment so far only named in a GROUP): its SEGDEF object item (NEW_OBJ_SEGMENT, SYMBOL_OBJ_ITEM).
SEG_GROUP	equ	10h	; The group it belongs to, 0 for none (ADD_TO_GROUP, SEGMENT_FRAME).
SEG_LOCATION	equ	12h	; Its location counter, low word, kept while another segment is open (SEGMENT_SAVE_LOCATION).
SEG_LOCATION_HIGH	equ	14h	; Its location counter, high word.
SEG_FRAME	equ	16h	; The frame of a SEGMENT AT, or the segment it lies in when SEG_ATTR bit 1 is set (OUTERMOST_SEGMENT) (inferred).
SEG_ATTR	equ	18h	; Attributes as in SEGDEF: alignment (E0h: 0 absolute, 20h byte, 40h word, 60h para, 80h page, A0h dword), combine (1Ch), bit 1 placed by SEG_FRAME, bit 0 USE32.
SEG_USED	equ	19h	; Set when code or data went into it (MARK_SEGMENT_USED).
SEG_CLASS	equ	1Ah	; Its class name symbol, 0 for none (DEFINE_SEGMENT: CX).
SEG_DEF_SOURCE	equ	1Ch	; The source record of the line that defined it (DEFINE_SEGMENT: LINE_SOURCE).
SEG_DEF_LINE	equ	1Eh	; The number of that line (SOURCE_LINE_NUMBER).
GRP_ITEM	equ	0Eh	; Kind 6, group: its GRPDEF object item (NEW_OBJ_GROUP, SYMBOL_OBJ_ITEM).
EXT_ITEM	equ	0Eh	; Kind 9, external (EXTRN without a type): its EXTDEF object item (NEW_OBJ_EXTERN).
MEMBER_KIND	equ	0Eh	; Kind 4, structure member: its type code with 20h (DEFINE_STRUC_MEMBER: BL).
MEMBER_OFFSET	equ	10h	; Its offset in the structure, low word (the location counter inside the STRUC).
MEMBER_OFFSET_HIGH	equ	12h	; Its offset, high word.
MEMBER_TYPE	equ	1Ch	; Its type symbol (DEFINE_STRUC_MEMBER: CX).
FIELD_WIDTH	equ	0Eh	; Kind 0Ah, record field: its width in bits (DEFINE_RECORD_FIELD_2: DH).
FIELD_START	equ	0Fh	; The bits of the record above it: its shift is the record width less this and FIELD_WIDTH (RECORD_FIELD_SHIFT; DEFINE_RECORD_FIELD_2: DL).
FIELD_RECORD	equ	10h	; Its record's data block (REC_*; DEFINE_RECORD_FIELD_2: AX), not the record symbol.
EQU_VALUE	equ	0Eh	; Kind 0Ch, numeric EQU: its value, kept as a VALUE_* record in the symbol itself (STORE_EQUATE_VALUE, LOAD_EQUATE_VALUE: DI = 0Eh).
STRUC_NEAR32_PTR_TYPE	equ	0Ah	; A structure's object data list (its STRUCD_ITEM: a kind 1 item from NEW_DATA_ENTRY with AX 0, which STRUC_DATA_ITEM returns; not the kind 3 structure symbol): the debug type index of a near 32-bit pointer to it (NEAR32_PTR_TYPE), made once.
STRUC_SIZE	equ	10h	; Its size in bytes, low word (STRUCTURE_SIZE).
STRUC_SIZE_HIGH	equ	12h	; Its size, high word.
STRUC_TYPE	equ	14h	; Its debug type index (STRUCTURE_TYPE).
STRUC_NEAR_PTR_TYPE	equ	16h	; The debug type index of a near pointer to it (NEAR_PTR_TYPE), made once.
STRUC_FAR_PTR_TYPE	equ	18h	; The debug type index of a far pointer to it (FAR_PTR_TYPE).
STRUC_FAR32_PTR_TYPE	equ	1Ah	; The debug type index of a far 48-bit pointer to it (FAR32_PTR_TYPE).
MLABEL_FIRST	equ	0Eh	; Kind 0Fh, a label kept per source place (a ":" label in some language modes; NEW_RECORD_FIELD, LABEL_DEFINED_HERE): its first instance block (INST_*) (inferred).
MLABEL_CURRENT	equ	10h	; The instance block of the current place (inferred).
; An instance block of a kind 0Fh label.
INST_SOURCE	equ	0	; An instance of a kind 0Fh label (2 paragraphs, SYMBOL_POOL_ALLOC): the source record of the line that defined it (SCOPE_START_SOURCE) (inferred).
INST_LINE	equ	2	; That line (SCOPE_START_LINE).
INST_NEXT	equ	4	; The next instance, later in the source.
INST_SEGMENT	equ	0Eh	; Its segment (CURRENT_SEGMENT), as LABEL_SEGMENT.
INST_OFFSET	equ	10h	; Its offset, low word, as LABEL_OFFSET.
INST_OFFSET_HIGH	equ	12h	; Its offset, high word.
INST_CS_SEGMENT	equ	14h	; The CS assumption at its definition (CS_ASSUMED_SEGMENT: AX), as LABEL_CS_SEGMENT.
INST_CS_FRAME	equ	16h	; That assumption's frame (BX).
; A symbol data block (SYM_DATA_BLOCK): the header, then the part of the symbol's kind.
DATA_SOURCE	equ	0	; A symbol data block (one paragraph, ALLOC_SYMBOL_DATA; also a REPT or IRP block): the source record of the line whose definition it holds (VALUE_BLOCK_INIT: LINE_SOURCE).
DATA_LINE	equ	2	; That line (SOURCE_LINE_NUMBER).
DATA_NEXT	equ	4	; The block of the next definition in the source, for a symbol defined again (an = equate, ASSUME) (VALUE_BLOCK_LINK).
DATA_FLAGS	equ	6	; Bit 0: defined (the _2 entries of DEFINE_*_SYMBOL, IS_MACRO_WITH_BODY).
DATA_VALUE_REC	equ	8	; A register (its ASSUME) or = equate: the value, a VALUE_* record (DEFINE_SEGREG_ASSUME, DEFINE_EQUALS_VALUE: DI = 8).
TEXT_TOKENS	equ	8	; A text macro's data: the handle of its text as tokens (STORE_TEXT_MACRO; DEFINE_TEXT_SYMBOL: one symbol token).
TEXT_TOKENS_SIZE	equ	0Ah	; The size of those tokens in bytes, 0 when not tokenized (NAME_SYMBOL).
TEXT_HANDLE	equ	0Ch	; The handle of its text (TEXT_MACRO_VALUE: AX).
TEXT_LENGTH	equ	0Eh	; The text's length (TEXT_MACRO_VALUE: CX).
MAC_BODY	equ	8	; A macro's (or REPT or IRP block's) data: its first body block (MBODY_*; MACRO_STORE_LINE).
MAC_PARAMS	equ	0Ah	; Its list of dummy arguments and LOCAL names (MPARAM_*; ADD_MACRO_NAME).
STRUCD_ITEM	equ	8	; A structure's data: the object data entry of its default value (made by NEW_DATA_ENTRY; read by STRUC_DATA_ITEM).
STRUCD_MEMBERS	equ	0Ah	; Its list of members (SMNODE_*; ADD_STRUC_MEMBER).
REC_WIDTH	equ	8	; A record's data: its width in bits (SET_RECORD_WIDTH, SYMBOL_WIDTH).
REC_FIELDS	equ	0Ah	; Its list of fields (RFNODE_*; ADD_RECORD_FIELD).
REC_TYPE	equ	0Ch	; Its type code by the width: 21h byte, 22h word, 23h doubleword (SET_RECORD_WIDTH).
REC_DEBUG_TYPE	equ	0Eh	; Its debug type index (SET_RECORD_WIDTH: NEW_TYPE_INDEXES).
ALIAS_SYMBOL	equ	8	; An alias's (EQU of a symbol's name) data: the symbol it stands for (DEFINE_EQU, ALIAS_TARGET).
; Lists hung off symbol data blocks (one paragraph each, ALLOC_SYMBOL_DATA).
MPARAM_NEXT	equ	0	; A macro's dummy argument or LOCAL name (one paragraph, ADD_MACRO_NAME): the next one.
MPARAM_SYMBOL	equ	2	; Its name symbol.
MPARAM_TEXT	equ	4	; During an expansion, the handle of the text it stands for (inferred).
MPARAM_TEXT_LENGTH	equ	6	; The length of that text, cleared when made (inferred).
MPARAM_LOCAL	equ	8	; 1 for a LOCAL name, 0 for a dummy argument.
MBODY_NEXT	equ	0	; A block of a macro body (one paragraph, MACRO_STORE_LINE): the next block.
MBODY_COUNT	equ	2	; The lines it holds, up to 4.
MBODY_LINES	equ	4	; The lines: three bytes each, the text's handle and its length.
RFNODE_NEXT	equ	0	; An entry of a record's field list (one paragraph, ADD_RECORD_FIELD): the next entry.
RFNODE_FIELD	equ	2	; The field symbol.
RFNODE_WIDTH	equ	4	; Its width in bits.
RFNODE_DEFAULT	equ	6	; Its default value, a doubleword (RECORD_DEFAULT_VALUE).
SMNODE_NEXT	equ	0	; An entry of a structure's member list (one paragraph, ADD_STRUC_MEMBER): the next entry.
SMNODE_MEMBER	equ	2	; The member symbol.
SMNODE_OFFSET	equ	4	; Its offset, a doubleword (the location counter).
SMNODE_TYPE	equ	8	; Its type symbol.
SMNODE_KIND	equ	0Ah	; Its type code with 20h.
; A value record: 8 bytes in a symbol (EQU_VALUE) or its data block (DATA_VALUE_REC), at ES:DI.
VALUE_FORM	equ	0	; A value record (8 bytes at ES:DI in a symbol or its data; STORE_VALUE, LOAD_VALUE): nonzero for a short value; 0 when VALUE_LOW holds a whole kept operand.
VALUE_TOP	equ	1	; The byte above the 32-bit value (OPND_VALUE_TOP).
VALUE_LOW	equ	2	; The value, low word (OPND_VALUE), or the kept operand.
VALUE_HIGH	equ	4	; The value, high word (OPND_VALUE_HIGH).
VALUE_UNDEF	equ	6	; The undefined symbol of the value (OPND_SYMBOL).
; An operand record (NEW_OPERAND in M6: 28h bytes from the operand pool, cleared, +10h set to 1).
OPND_SIZE	equ	0	; Size code (1 byte, 2 word, 3 doubleword, 4 quadword, 5 six bytes, 6 ten bytes); with 80h set the operand is typed: an address or pointer whose low bits give its size or distance (80h none, 88h near, 89h far; labels and variables, $ outside a structure, THIS, OPERAND_TO_TYPE, OPERAND_TO_POINTER), or 8Ah a structure type (TERM_STRUCTURE); NEED_SCALAR strips the bit ("Expecting scalar type").
OPND_RELOC	equ	1	; The kind of address: low 3 bits (3 relative to a segment, 4 ...); 10h for a far label (size 89h, FAR), the label in OPND_STRUC (TERM_KIND_AGAIN_2; not a structure, despite the name).
OPND_TYPE	equ	2	; The type symbol: a structure for size 8Ah (OPERAND_DOT_MEMBER), a label's type (inferred).
OPND_FLAGS	equ	4	; Flags; 0C0h the register bits tested after RESOLVE_OPERAND.
OPND_STATE	equ	5	; Bits 0-1: the address size, 1 for 16-bit (SMALL) and 2 for 32-bit (LARGE), moved to bits 2-3 for a memory operand (MAKE_MEMORY_OPERAND); bit 4: OFFSET pending (OFFSET_OPERAND; OPERAND_RESOLVE applies it); bit 5: a pending segment part in OPND_ASSUME_REG, OPND_ASSUME_FRAME and OPND_ASSUME_SEGMENT (INHERIT_OVERRIDE, OPERAND_TO_TYPE); bit 6: a PTR type in OPND_PTR_SIZE and OPND_PTR_TYPE; bit 7: written in square brackets (OPERAND_MARK_BRACKETED).
OPND_SYMBOL	equ	6	; The undefined symbol the operand refers to, zero when none (CHECK_UNDEFINED_OPERAND).
OPND_NUMBER_NAME	equ	8	; With OPND_FLAGS bit 0 (TERM_DIGIT_NAME): the kind 0Bh symbol whose name is the number's text, read back by the NUMBER_VALUE routines (DATA_ITEM_DB, DD, DQ, DF, DT) or listed as text.
OPND_VALUE	equ	0Ah	; The value, low word (NEW_OPERAND_AX_DX: AX).
OPND_VALUE_HIGH	equ	0Ch	; The value, high word (DX).
OPND_BASE	equ	0Eh	; The base register's symbol (a register number from FIRST_REGISTER_SYMBOL) (inferred).
OPND_SCALE	equ	10h	; The index register's multiplier, 1 when cleared (inferred).
OPND_INDEX	equ	12h	; The index register's symbol (inferred).
OPND_OVERRIDE	equ	14h	; The segment register symbol of a "segment:" override (TRIAL_FAIL_OR_COLON) (inferred).
OPND_FIELD_16	equ	16h	; The segment part of a seg:offset pointer as a number (OPERAND_TO_POINTER; a segment or group there goes to OPND_FRAME): the segment word of a far address (EMIT_FAR_16, EMIT_FAR_32), SEG's value (EVAL_SEG), listed as +n after the frame name (WRITE_FRAME_NAME); carried by additions, folded into the offset *16 by subtraction.
OPND_FRAME	equ	18h	; The frame of an address: its group, or its segment (SEGMENT_FRAME; LABEL_LOCATION: DI).
OPND_SEGMENT	equ	1Ah	; The segment of an address (LABEL_LOCATION: SI).
OPND_PTR_TYPE	equ	1Ch	; The type symbol given by PTR or SHORT, 0 for a plain size (INHERIT_TYPE) (inferred).
OPND_ASSUME_REG	equ	1Eh	; With OPND_STATE bit 5: the segment register the address goes through (an override's) (INHERIT_OVERRIDE) (inferred).
OPND_ASSUME_FRAME	equ	20h	; The frame that register is assumed to (a code label's LABEL_CS_FRAME) (inferred).
OPND_ASSUME_SEGMENT	equ	22h	; The segment it is assumed to (a code label's LABEL_CS_SEGMENT) (inferred).
OPND_VALUE_TOP	equ	24h	; A byte above the 32-bit value, which additions carry into (ADC) (inferred).
OPND_PTR_SIZE	equ	25h	; The size code given by PTR or SHORT, with 80h (OPERAND_PTR_MASM; INHERIT_TYPE) (inferred).
OPND_STRUC	equ	26h	; With OPND_RELOC bit 4: the far label (size 89h) the operand was made from (TERM_KIND_AGAIN_2); not a structure, despite the name.
; A source record (INIT_SOURCE_RECORD in M3; 28h bytes).
SRC_NAME	equ	0	; A source record (INIT_SOURCE_RECORD; a file, a macro expansion or queued text): its name (DI) (inferred: a handle).
SRC_NAME_LENGTH	equ	2	; The length of its name with the 0 that ends it, a byte (INIT_SOURCE_RECORD: DL; SOURCE_CONTEXT_NAME: CX).
SRC_KIND	equ	3	; Its kind (BL); bit 0: text in memory (a macro expansion or queued lines), clear for a file.
SRC_PARENT_LINE	equ	4	; The line of the including source when it began (its SRC_LINE).
SRC_PARENT_PLACE	equ	6	; The place in the including source to go back to: the buffer offset and file position, or the text block (PARENT_SOURCE_PLACE).
SRC_NEXT	equ	0Ah	; The next source record in the list of all of them (SOURCE_LIST_HEAD).
SRC_PARENT	equ	0Ch	; The source it is included in or expanded from, 0 for the main file (READ_SOURCE_SEGMENT when made).
SRC_LINE	equ	0Eh	; The number of the line read last (SOURCE_SEEK_LINE: AX).
SRC_BLOCKS	equ	10h	; Its chain of text blocks, 0 when none is buffered (FREE_SOURCE_BLOCKS).
SRC_BUFFER_POS	equ	12h	; The read offset in its buffer (READ_LINE).
SRC_BUFFER	equ	14h	; The segment of its buffer, or of its text in memory (READ_LINE).
SRC_FILE_INDEX	equ	16h	; The file number (SET_SOURCE_INDEX).
SRC_FILE_INDEX_HIGH	equ	17h	; The high byte of the file number word; in a text source (kind bit 0) +16h and +17h instead keep COND_DEPTH and COND_TRUE_LEVEL from when it was pushed (PUSH_SOURCE, restored by END_MACRO_SOURCE).
SRC_START_LINE	equ	18h	; The parent's line where it began, plus 1 (INIT_SOURCE_RECORD).
SRC_FILE_POS	equ	1Ah	; The file position of the buffer, a doubleword (SOURCE_NEXT_BLOCK).
SRC_BUFFERED_NEXT	equ	1Eh	; The link in the list of sources holding a buffer (UNLINK_SOURCE_BLOCK).
SRC_BUFFERED_PREV	equ	20h	; The other link of that list.
SRC_OPEN_NEXT	equ	22h	; The link in the list of sources whose file is open, most recent first (OPEN_SOURCE_FILE, UNLINK_OPEN_FILE).
SRC_OPEN_PREV	equ	24h	; The other link of that list.
SRC_HANDLE	equ	26h	; The DOS file handle (OPEN_SOURCE_FILE: BX).
; An object item or stream entry (M4): the header both share.
OBJ_PREV	equ	0	; An object item (NEW_OBJ_ITEM: 2 paragraphs from OBJ_ALLOC, in the list at OBJ_ITEM_HEAD) or an entry of a segment's data stream: the previous one in its list.
OBJ_NEXT	equ	2	; The next one.
OBJ_KIND	equ	4	; Its kind: an item's (0 segment, 8 dependency, 9 module, 0Ah group, 0Bh public, 0Ch external, 0Dh communal, 0Eh MODEND, 10h DOSSEG, 11h INCLUDELIB, 12h PUBLICDLL, 13h public for a fixup, 14h..16h local symbols, 1Ch..1Fh types), or a stream entry's (1 data, 2 DUP, 3 data, 6 fixups, 7 room).
; An object item (NEW_OBJ_ITEM), then the part of its kind (OBJ_KIND).
OBJ_NAME_LENGTH	equ	5	; An item: the length of its name (NEW_OBJ_ITEM: CL).
OBJ_NAME	equ	6	; The handle of its name (NEW_OBJ_ITEM: AX).
OBJ_INDEX	equ	8	; The index its record got in the object file (SEGDEF, GRPDEF, EXTDEF: OBJ_WRITE_SEGMENT, OBJ_WRITE_GROUP).
OSEG_GROUP_NEXT	equ	0Ah	; A segment item (kind 0, NEW_OBJ_SEGMENT): the next segment item of its group (GROUP_ADD_SEGMENT).
OSEG_FIRST	equ	0Ch	; The first entry of its data stream (SEGMENT_NEW_ENTRY).
OSEG_LAST	equ	0Eh	; The last entry of its data stream.
OSEG_SIZE	equ	10h	; Its size, low word (for SEGDEF: OBJ_WRITE_SEGMENT).
OSEG_SIZE_HIGH	equ	12h	; Its size, high word.
OSEG_FRAME	equ	14h	; Its frame: an AT paragraph, or the item of the segment it lies in (NEW_OBJ_SEGMENT: BX; OBJ_WRITE_SEGMENT_2).
OSEG_CLASS	equ	16h	; The handle of its class name (NEW_OBJ_SEGMENT: SI).
OSEG_CLASS_LENGTH	equ	18h	; The length of its class name (CH).
OSEG_ATTR	equ	19h	; Its attributes, as SEG_ATTR (NEW_OBJ_SEGMENT: DL).
OSEG_SEARCH	equ	1Ah	; The entry FIXUP_IN_PLACE's search goes on from (FIXUP_LINK_NEXT).
OSEG_PENDING	equ	1Ch	; Entries not yet in the stream (RESERVE_ENTRY; SEGMENT_FLUSH_PENDING).
OSEG_FIXUPS	equ	1Eh	; The fixup block not yet in the stream (NEW_FIXUP_ENTRY; SEGMENT_FLUSH_FIXUPS).
OGRP_SEGMENTS	equ	0Ah	; A group item (kind 0Ah): its first segment item, the rest linked through OSEG_GROUP_NEXT (GROUP_ADD_SEGMENT, OBJ_WRITE_GROUP).
OEXT_TYPE	equ	0Ah	; An external item (kind 0Ch): its debug type index (NEW_OBJ_EXTERN: BP).
OCOMM_TYPE	equ	0Ah	; A communal item (kind 0Dh): its debug type index (NEW_OBJ_COMM: BP).
OCOMM_COUNT	equ	0Ch	; Its element count, low word (BX).
OCOMM_COUNT_HIGH	equ	0Eh	; Its element count, high word (DX).
OCOMM_SIZE	equ	10h	; Its element size, low word (SI).
OCOMM_SIZE_HIGH	equ	12h	; Its element size, high word (DI).
OCOMM_FAR	equ	14h	; Nonzero for a FAR communal (CH; OBJ_WRITE_COMM).
OPUB_SEGMENT	equ	0Ah	; A public item (kinds 0Bh, 12h, 13h; NEW_OBJ_PUBLIC_FIELDS): its segment item (BX), 0 for an absolute address.
OPUB_OFFSET	equ	0Ch	; Its offset, low word (SI).
OPUB_OFFSET_HIGH	equ	0Eh	; Its offset, high word (DI).
OPUB_GROUP	equ	10h	; Its group item (DX), the segment item itself when it has no group.
OPUB_NUMBER	equ	12h	; The symbol's number (BP: SYM_NUMBER).
ODEP_TIME	equ	0Ah	; A dependency item (kind 8): the file's time (NEW_OBJ_DEPENDENCY: BX).
ODEP_DATE	equ	0Ch	; The file's date (DX).
; An entry of a segment's data stream (OBJ_ALLOC; linked from OSEG_FIRST).
SENT_PARAS	equ	5	; A stream entry (OBJ_ALLOC): its size in paragraphs (OBJ_SHRINK).
SENT_USED	equ	6	; The bytes of it in use (OBJ_SHRINK).
; An error record (M3).
ERR_NEXT	equ	0	; An error record (one paragraph, ERROR_REPORT_FAR; the list at ERROR_LIST_HEAD, in source order): the next one.
ERR_PREV	equ	2	; The previous one.
ERR_CODE	equ	4	; The error: its number in the low byte, 4000h and 8000h its kind (ERROR_REPORT_FAR: CX).
ERR_SOURCE	equ	6	; The source record of its line (LINE_SOURCE).
ERR_LINE	equ	8	; Its line (SOURCE_LINE_NUMBER).
ERR_ARG	equ	0Ah	; Its first operand, a symbol or number for the message (DI).
ERR_ARG2	equ	0Ch	; Its second operand (DX).
