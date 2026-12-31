; TABLES.INC: the linker's variables: the tables segment that DS points at, by offset, and fixed layouts of DOS.
; TLINK's variables, by offset in the segment DS points at (TABLES_START in TABLES.ASM, filled by CLEAR_TABLES);
; code that reaches them through ES uses the same names.
TLBSS_SIZE	equ	0BBC0h	; size of the variables
TABLES_SIZE	equ	0FFD8h	; size of the whole segment; what is behind the variables is given out by ALLOC_NEAR_BYTES
PSP_SEGMENT	equ	0h	; Segment of the PSP, whose command tail GET_CHAR reads.
CMDLINE_TAIL_OFFSET	equ	2h	; Offset of the command tail length byte in the PSP, set to 80h.
MEMORY_TOP_SEGMENT	equ	4h	; Segment just past the memory DOS gave TLINK, from PSP word 2.
HEAP_PARAGRAPHS	equ	6h	; Paragraphs free above the tables for the heap.
EXT_MEMORY_ENABLED	equ	8h	; Use extended memory for swapping, set by /yx (or /yx+), off by default (SET_DEFAULTS); cleared by /yx-.
EMS_ENABLED	equ	9h	; Use expanded memory for swapping, set by /ye and on by default.
MODULE_CACHE_ENABLED	equ	0Eh	; Keep small object modules in the heap; cleared by /b or the heap callback.
; Sizes and places of buffers
FILE_ENTRY_SIZE	equ	0Eh
MESSAGE_NAME_1	equ	2Ch
MESSAGE_NAME_2	equ	9Ah
MESSAGE_NAME_3	equ	108h
DEBUG_RECORD	equ	330h
INPUT_BUFFER	equ	148Ah
INPUT_BUFFER_SIZE	equ	4000h
IMAGE_PAGE_SIZE	equ	8000h
IMAGE_PAGE_SHIFT	equ	0Fh
OUTPUT_BUFFER_SIZE	equ	02000h
OUTPUT_BUFFER	equ	9690h
OUTPUT_BUFFER_END	equ	0B690h
NAME_HASH_BYTES	equ	4000h
DATA_BUFFER_STEP	equ	4000h
DEF_HASH_TABLE	equ	54CAh
DEF_FILE_BUFFER	equ	56CAh
DEF_TOKEN_TEXT	equ	5ECAh
DEMANGLED_NAME	equ	0B6FFh
FP_NAME_ENTRIES	equ	5F8h
MESSAGE_LINE	equ	0B7C0h
TABLE_ALLOC_PTR	equ	10h	; Next free byte in TLINK's tables, advanced by ALLOC_NEAR_BYTES.
TABLE_ALLOC_LIMIT	equ	12h	; Highest offset ALLOC_NEAR_BYTES may use in the tables segment.
EXIT_CODE	equ	14h	; Exit code given to DOS at the end, set to 1 after errors.
MAP_FILE_WANTED	equ	15h	; Write a map file with its segment list; cleared by /x.
MAP_PUBLICS_WANTED	equ	16h	; List the publics in the map file, set by /m and /s.
MAP_DETAILED_SEGMENTS	equ	17h	; Write the detailed segment map, set by /s.
DEBUG_INFO_WANTED	equ	18h	; Debug information is to be written, from /v or a debug request in the file lists.
KEEP_DEBUG_RECORDS	equ	19h	; Process debug COMENT and LINNUM records this pass, copied from /v.
DEBUG_FORMAT_VERSION	equ	1Ah	; First byte of the last COMENT F9h, the version of the module's debug records; only 3 is known.
DEBUG_FORMAT_REVISION	equ	1Bh	; Second byte of the last COMENT F9h; nothing reads it.
HONOR_DOSSEG	equ	1Ch	; Obey the DOSSEG comment class 9Eh; /D- clears it.
NEW_EXE_OUTPUT	equ	1Dh	; Output is a Windows new executable rather than a DOS image.
USE32_OFFSET_EXTRA	equ	1Eh	; 2 under /3 else 0, extra offset bytes.
USE32_DWORD_EXTRA	equ	20h	; 4 under /3 else 0, twice USE32_OFFSET_EXTRA.
HEAP_BANKS_STARTED	equ	22h	; Set to 1 once INIT_MEMORY started the heap, so SHUTDOWN frees EMS and extended memory.
RESPONSE_FILE_HANDLE	equ	24h	; Handle of the open TLINK.CFG or response file, FFFFh when reading the command line.
MAP_FILE_HANDLE	equ	26h	; Handle of the map file.
OUTPUT_FILE_HANDLE	equ	28h	; Handle of the output executable, FFFFh when none is open.
INPUT_FILE_HANDLE	equ	2Ah	; Handle of the object or library file being read, FFFFh when none.
END_OF_INPUT	equ	176h	; A semicolon ended the command, so GET_CHAR only returns commas.
LINE_CONTINUED	equ	177h	; A plus sign continues the field on the next line.
RESPONSE_CHAR_BUFFER	equ	178h	; One byte buffer for reading the response file a character at a time.
NAME_HAS_EXTENSION	equ	179h	; The current file name has a dot after its last backslash.
PUSHED_BACK_CHAR	equ	17Ah	; Character pushed back for GET_CHAR, FFh when empty.
IN_OVERLAY_PARENS	equ	17Bh	; An opening parenthesis followed /o, so names run to the closing one.
OUTPUT_EXT_DEFAULTED	equ	17Ch	; The output name got its default extension, so SET_OUTPUT_EXT may change it.
FIRST_OPTION	equ	17Eh	; Where the option flags begin that GET_OPTIONS clears.
MAP_LINE_NUMBERS	equ	17Fh	; Put source line numbers in the map file, set by /l.
CASE_SENSITIVE	equ	180h	; Lower case is significant in symbols, set by /c.
INIT_ALL_SEGMENTS	equ	181h	; Initialize all segments in the image, set by /i.
WARN_DUPLICATE_SYMBOLS	equ	182h	; Warn about duplicate symbols in libraries, set by /d.
NO_DEFAULT_LIBRARIES	equ	183h	; Ignore default library records, set by /n.
FULL_DEBUG_OPTION	equ	184h	; Full symbolic debug information asked for with /v.
USE32_PROCESSING	equ	185h	; 32 bit processing enabled by /3.
PACK_CODE_SEGMENTS	equ	186h	; Pack code segments, from /P; only kept for Windows output.
CASE_SENSITIVE_EXPORTS	equ	187h	; Exports and imports are case sensitive, set by /C.
OUTPUT_PLATFORM	equ	188h	; Target from /T: 1 DOS, 2 Windows, 3 and 4 the o and p kinds.
OUTPUT_FILE_KIND	equ	189h	; Output kind: 1 COM, 2 EXE, 3 DLL.
NO_STACK_WARNING_OFF	equ	18Ah	; When 1, WRITE_EXE_HEADER skips the no stack warning.
OPTION_Z2	equ	18Dh	; Set by the undocumented /Z2 option: debug information as DH_VERSION 209h (not 300h), an extension written 14h bytes shorter, and COMENT class EEh records skipped.
DATA_SEGMENT_PTR	equ	192h	; Far pointer to the word DATA_SEGMENT in the core, FFFFh until set.
OBJ_FILE_LIST	equ	196h	; List of object file names from the first command field.
OUTPUT_NAME_LIST	equ	198h	; List holding the output file name.
MAP_NAME_LIST	equ	19Ah	; List holding the map file name.
LIBRARY_LIST	equ	19Ch	; List of library file names.
DEF_FILE_LIST	equ	19Eh	; List holding the module definition file name, 0 when none.
LIB_SEARCH_PATHS	equ	1A0h	; Library search paths given with /L.
PACK_CODE_LIMIT	equ	1A2h	; Size limit for packed code segments, /P=size, default 2000h.
NE_SEGMENT_ALIGNMENT	equ	1A4h	; New executable segment alignment from /A, default 200h.
SHARE_DEBUG_TYPES	equ	1A6h	; /Vt: types and member lists that several modules define are written once.
OLD_GP_HANDLER_OFF	equ	1A8h	; The general protection fault handler that HOOK_GP_FAULT replaced: offset.
OLD_GP_HANDLER_SEG	equ	1AAh	; And its segment.
GP_FAULT_SEEN	equ	1ACh	; 1 once GP_FAULT_HANDLER ran, so that a second fault goes straight to DOS.
GP_HOOK_WANTED	equ	1AEh	; 1 to catch general protection faults; nothing sets it, so this TLINK never does.
CMDLINE_INDEX	equ	1B0h	; Index of the next command tail character GET_CHAR reads.
OUTPUT_NAME_KNOWN	equ	1B2h	; The output name field was read, so DELETE_OUTPUT may delete it.
OVERLAY_TOKEN_PENDING	equ	1B5h	; Pending overlay marker from /o that NEXT_CMDLINE_CHAR still has to return.
DEBUG_TOKEN_PENDING	equ	1B7h	; Pending marker from /v+ or /v- that NEXT_CMDLINE_CHAR still has to return.
PREV_AFTER_SEPARATOR	equ	1B9h	; Previous value of AFTER_SEPARATOR, used to tell a dash option.
AFTER_SEPARATOR	equ	1BAh	; Last character was a separator; FFh at the start of a token.
SWITCH_CHAR	equ	1BBh	; DOS switch character from FIND_OPTION_CHAR.
FIELD_ALLOWS_OVERLAYS	equ	1BCh	; The current field takes /o and /v markers, for object and library fields.
CONFIG_FILE_STATE	equ	1BDh	; TLINK.CFG state: FFh not found yet (READ_FIELD looks for it again on each field), 1 being read, 0 done.
GRPDEF_FIRST_SEGMENT	equ	1C0h	; Set by GRPDEF so only its first segment updates LAST_NEEDED_SEGMENT.
INPUT_IS_LIBRARY	equ	1C1h	; The file being read is a library, set by LIBRARY_HEADER.
LAST_LEDATA_COMMUNAL	equ	1C2h	; Communal record (COMMUNAL_LIST_SEG, FIND_EXTERNAL_LINK_ENTRY) of the current module for the external named by the last LEDATA whose segment index is above 4000h, FFFFh none; FIXUPP adds to its CM_RELOC_COUNT when DATA_SEGMENT_ENTRY is FFFFh.
LAST_NEEDED_SEGMENT	equ	1C4h	; Highest segment index of the module that must be kept, used by MODEND to trim the segment table.
SEGDEF_COUNT	equ	1C6h	; Count of SEGDEF records seen in the current module.
DATA_SEGMENT_ENTRY	equ	1C8h	; Segment entry of the current LEDATA or LIDATA record, FFFFh when none.
DISP_EXTRA_BYTES	equ	1CAh	; Extra displacement bytes in a 32 bit fixup (twice the flag DATA_RECORD_32BIT).
PUBDEF_BASE_SEGMENT	equ	1CCh	; Base segment entry of the PUBDEF being read, FFFFh for none.
PUBLIC_OFFSET	equ	1CEh	; Offset of the public name being defined, low word.
PUBLIC_FLAGS	equ	1D2h	; Flags of the public names being defined (local, absolute base).
LAST_EXTERN_NAME	equ	1D4h	; Name entry of the most recent external, which a COMENT E0h gives a type.
LAST_SYMBOL	equ	1D6h	; Most recently made symbol entry, which a COMENT E1h gives a type.
DEBUG_SCOPE_DEPTH	equ	1D8h	; Nesting depth of debug scopes, raised by E5h and lowered by E7h records.
LAST_LINNUM_SEGMENT	equ	1DAh	; Segment index of the last line number record, FFFFh when none.
DEFAULT_LIB_SLOTS_LEFT	equ	1DCh	; How many more default library names a COMENT may add.
DEFAULT_LIB_NAMES_END	equ	1DEh	; End of the 200h byte buffer of default library names.
DEFAULT_LIB_NAMES_FREE	equ	1E0h	; Next free byte in the buffer of default library names.
LAST_TYPE_REF	equ	1E2h	; Highest index used so far in the table of type references (/Vt), FFFFh when none.
CURRENT_DEBUG_SCOPE	equ	1E4h	; Debug scope entry of the open E5h record, FFFFh when not a scope index.
LAST_MODULE_ENTRY	equ	1E6h	; Newest module entry, the end of the module table.
CURRENT_MODULE_NUMBER	equ	1E8h	; Number of the module being read, put in front of module local names.
EXTERN_LIST_TAIL	equ	1EAh	; Last slot of the module's list of externals.
DEBUG_SEGMENT_BITMAP	equ	1ECh	; Bitmap of the current module's segment indexes that have debug information (LINNUM, COMENT E5h/EEh), 80h bytes.
PUBDEF_ALIAS_COUNT	equ	26Ch	; Byte counter used when a public matches the special name WEP_NAME.
DEBUG_VERSION_SEEN	equ	26Dh	; 1 once the module had its COMENT F9h; without it its debug records are of the older format.
DEBUG_VERSION_ASSUMED	equ	26Eh	; Tested with DEBUG_VERSION_SEEN, but nothing sets it.
SHARED_TYPE_NUMBER	equ	270h	; TY_NUMBER of the shared type that P2_E3_SHARED is writing.
HELD_DATA_SEGMENT	equ	272h	; Segment entry of the data record held before the last flush, FFFFh when none.
HELD_DATA_END	equ	274h	; End offset of the held data record.
HELD_DATA_LAST_BYTE	equ	276h	; Last byte of the held data record, for a far call split across records.
FIXUP_FLAGS	equ	277h	; Flag bits of the fixup being decoded.
BASE_FIXUP_SEGMENT	equ	278h	; Target segment of a base fixup in an overlay, FFFFh when none.
FIXUP_TARGET_NAME	equ	27Ah	; Name entry of the fixup's external target, FFFFh when none.
FIXUP_TARGET_SYMBOL	equ	27Ch	; Symbol entry of the fixup's external target, FFFFh when none.
FIXUP_DEFAULT_OFFSET	equ	27Eh	; Default target offset of the fixup, FFFFh when none.
FIXUP_LOCATION	equ	280h	; Address of the fixup location, low word, subtracted for self relative fixups.
FIXUP_LOCATION_HIGH	equ	282h	; High word of FIXUP_LOCATION.
RELOCATION_HANDLER	equ	284h	; Routine that records the fixup, ADD_RELOCATION or OVERLAY_ENTRY_AT.
FIXUP_LOCAT_WORD	equ	286h	; Locat word of the fixup being decoded, with its record offset.
MAP_LINNUM_SEGMENT	equ	288h	; Segment of the last line numbers written to the map.
PASS2_MODULE	equ	28Ah	; Module entry being processed in pass 2.
MODULE_NAME_ENTRY	equ	28Ch	; Name entry of the current module's THEADR name, for its debug scope.
E3_TYPE_2E_VALUE	equ	28Eh	; Value saved by a kind 2Eh type entry.
FRAME_GROUP_ENTRY	equ	290h	; First word of the frame group's name entry, compared with the target segment's.
E5_SCOPE_STATE	equ	292h	; Pass 2 state of the open E5h scope record, 1 or FFFFh.
TARGET_THREAD_METHOD	equ	294h	; Methods of the four target threads, one byte each.
TARGET_THREAD_INDEX	equ	298h	; Indexes of the four target threads, one word each.
FRAME_THREAD_METHOD	equ	2A0h	; Methods of the four frame threads, one byte each.
FRAME_THREAD_INDEX	equ	2A4h	; Indexes of the four frame threads, one word each.
TYPE_KEY_BUFFER	equ	2ACh	; The counted key MAKE_TYPE_KEY builds, and a member's name on its way to the hash table or the debug information.
FP_FIXUP_NAME	equ	2ECh	; Name entry of the fixup target when it is a floating-point fixup name, FIARQQ..FJCRQQ (FIND_FP_FIXUP_NAME); NE_FLOAT_OSFIXUP makes FIARQQ..FIWRQQ NE OS fixups.
LIBRARY_FILE_SIZE	equ	2F0h	; Size of the library file being read, low word.
NO_EXT_DICTIONARY	equ	2F4h	; Set by option /e or when no extended dictionary can be used.
LIBRARY_SAVED_POS	equ	2F5h	; File position to return to when the extended dictionary is not used, low word.
DICTIONARY_POS	equ	2F9h	; File position of the library's dictionary, low word.
DICTIONARY_SIZE	equ	2FDh	; Size in bytes of the library's dictionary blocks.
EXT_DICT_ALLOCATED	equ	2FFh	; 1 when the extended dictionary buffer (EXT_DICT_BUFFER) is allocated.
EXT_DICT_READ_SIZE	equ	300h	; Bytes read for the dictionary and extended dictionary together.
XDICT_EXTERN_TABLE	equ	302h	; Extended dictionary being read: start of its table of external names (READ_EXTENDED_DICTIONARY).
XDICT_LNAME_TABLE	equ	304h	; Extended dictionary being read: start of its table of segment and class names (hashed as LNAMES).
XDICT_MODULE_NAME	equ	306h	; Extended dictionary being read: the current module's counted name in it (copied to build the default segment names).
EXT_DICT_SIZE	equ	308h	; Size in bytes of the extended dictionary.
XDICT_SEGMENT_NAME	equ	312h	; Counted name of a segment made from the module's name and a default ending (XDICT_NAME_OF_INDEX).
EXT_DICT_OFFSET	equ	320h	; Offset of the extended dictionary in its buffer, a far pointer with EXT_DICT_BUFFER.
EXT_DICT_BUFFER	equ	322h	; Segment of the buffer holding the dictionary and extended dictionary.
RANGE_NEXT	equ	340h	; Its number of the symbol's next range, 0 for the last.
RANGE_RECORD	equ	340h	; The 9-byte record E6_RANGES writes for each range of a symbol.
RANGE_VALUE	equ	342h	; Its value: a register, or an offset.
RANGE_CLASS	equ	344h	; Its class byte; class 4 (in the low three bits) has a byte as value, the others a word.
RANGE_START	equ	345h	; Its first offset in the code.
RANGE_END	equ	347h	; Its end.
DEBUG_MOD_SYMBOL_INDEX	equ	34Dh	; First symbol index in the module's debug record at DEBUG_MODULE_REC.
DEBUG_MOD_SYMBOL_COUNT	equ	34Fh	; Symbol count in the module's debug record at DEBUG_MODULE_REC.
DEBUG_MOD_CORR_COUNT	equ	357h	; Last word of the module's debug record, its correlation count.
DEBUG_MODEXT_RECORD	equ	359h	; Module's 8 byte extension debug record, first word its first entry index.
NAME_CHAIN_TABLE	equ	361h	; Far pointer to the chained name lists searched after the hash table.
MODULE_NAME_BUFFER	equ	365h	; Counted module name made from the file name when THEADR gives a placeholder.
DEBUG_SYMBOLS_POS	equ	3AEh	; Image offset of the debug symbol table, low word.
DEBUG_SYMBOL_NEXT_POS	equ	3B2h	; Image offset where the next debug symbol is written, low word.
DEBUG_MODULES_POS	equ	3B6h	; Image offset of the debug module records, 10h bytes each.
DEBUG_SOURCES_POS	equ	3BAh	; Image offset of the source file records, 6 bytes each.
DEBUG_LINES_POS	equ	3BEh	; Image offset of the line numbers, 4 bytes each.
DEBUG_SCOPES_POS	equ	3C2h	; Image offset where the next 12 byte debug scope is written, low word.
DEBUG_LOCALS_POS	equ	3C6h	; Image offset of the table DEBUG_LOCALS_COUNT counts, 8 bytes each; always empty.
DEBUG_TYPES_POS	equ	3CAh	; Image offset where the next debug type entry is written, low word.
DEBUG_TYPES_POS_HIGH	equ	3CCh	; High word of DEBUG_TYPES_POS, the file position where the next debug type entry is written.
DEBUG_MEMBERS_POS	equ	3CEh	; Image offset of the member entries, 5 bytes each.
DEBUG_NAMES_POS	equ	3D2h	; File position (low word) of the debug information's names pool.
DEBUG_SEGMENTS_POS	equ	3D6h	; File position (low word) of the debug segment table.
DEBUG_CORRELATIONS_POS	equ	3DAh	; Image offset of the line correlations, 8 bytes each.
DEBUG_CLASSES_POS	equ	3DEh	; File position (low word) of the debug class table of 11-byte entries counted by DEBUG_CLASSES_COUNT.
DEBUG_PARENTS_POS	equ	3E2h	; Image offset of the class parent words.
DEBUG_OVERLOADS_POS	equ	3E6h	; Image offset of the overload records, 8 bytes each.
DEBUG_SCOPE_CLASSES_POS	equ	3EAh	; File position (low word) of the 4-byte scope class entries, one for each scope.
DEBUG_MODEXT_POS	equ	3EEh	; Image offset of the modules' class and overload counts, 8 bytes each.
NAME_BLOCK_HANDLES	equ	3F2h	; Heap handles of the blocks of debug names (NAME_BLOCK_HANDLE points at the current one).
NAME_ENTRY_BYTES	equ	402h	; Total bytes taken by the name entries added to the chained name lists (dword).
NAME_BLOCK_FILL	equ	406h	; Offset of the next free byte in the current name block.
NAME_BLOCK_HANDLE	equ	408h	; Points at the current name block's handle in the handle list.
NAME_BLOCK_LIMIT	equ	40Ah	; Current size limit of the name block, grown by 800h at a time from 7FDh.
NEW_NAME_COUNT	equ	40Ch	; Count of names added to the chained name lists by DEBUG_NAME_NUMBER.
CORRELATION_COUNT	equ	40Eh	; Count of the module's 8-byte line correlation entries in the buffer at CORRELATION_PTR.
LOCAL_SYMBOL_COUNT	equ	410h	; Count of the module's kept local symbols, sorted and written by WRITE_LOCAL_SYMBOLS.
NAME_CHAIN_HANDLE	equ	412h	; Handle of the block holding the previous link while walking a chained name list.
SCOPE_STACK_PTR	equ	414h	; Far pointer (offset word) to the stack of open 22-byte scope entries.
DEBUG_SEGMENTS_PTR	equ	418h	; Far pointer (offset word) to the debug segment table of 16-byte entries.
CORRELATION_PTR	equ	41Ch	; Far pointer (offset word) to the buffer of 8-byte line correlation entries.
CORRELATION_INDEX_PTR	equ	420h	; Far pointer (offset word) to the list of correlation entry offsets that gets sorted.
LOCAL_SYMBOLS_PTR	equ	424h	; Far pointer (offset word) to the local symbol buffer of 9-byte entries.
LOCAL_LIST_PTR	equ	428h	; Far pointer (offset word) to the list of local symbol offsets that gets sorted.
SCOPE_STACK_TOP	equ	42Ch	; Offset just past the innermost open scope entry, moved by 16h per scope.
CORRELATION_FILL	equ	42Eh	; Offset of the next free 8-byte entry in the correlation buffer.
CORRELATION_INDEX_FILL	equ	430h	; Offset of the next free word in the correlation offset list.
LOCAL_SYMBOLS_FILL	equ	432h	; Offset of the next free byte in the local symbol buffer.
LOCAL_LIST_FILL	equ	434h	; Offset of the next free word in the local symbol offset list.
MODULE_FIRST_SYMBOL	equ	43Ch	; Number of the module's first global debug symbol, or 0 before one is seen.
MODULE_TYPE_BASE	equ	43Ah	; Base added to the module's type indices of 18h and above.
SYMBOL_DEBUG_NAME	equ	43Eh	; Debug name number of the symbol WRITE_DEBUG_SYMBOL writes, from its name's NM_DEBUG_NAME (WRITE_DEBUG_NAME); 0 = DEBUG_SYMBOL_VALUE looks the name up (DEBUG_NAME_LOOKUP).
LINNUM_LAST_SEGMENT	equ	440h	; Segment index of the last LINNUM record, or FFFFh for none.
DEBUG_SEGMENT_RECORD	equ	442h	; Offset of the record found by FIND_DEBUG_SEGMENT in the debug segment table.
DEBUG_SEGMENT_BASE	equ	444h	; Offset in its frame (SG_OFFSET) of the segment FIND_DEBUG_SEGMENT found, added to scope and coverage offsets.
DEBUG_SEGMENTS_END	equ	446h	; Offset just past the last entry of the debug segment table.
CURRENT_SOURCE_FILE	equ	448h	; Number of the current source file entry (the 6-byte entry of WRITE_SOURCE_ENTRY), FFFFh for none.
MEMBER_LIST_INDEX	equ	44Ah	; Index where the current member list starts.
MODULE_SOURCE_BASE	equ	44Ch	; Source file count before this module, added to its source file indices.
MODULE_CLASS_BASE	equ	44Eh	; Base added to the module's class indices.
LAST_CLASS_INDEX	equ	450h	; Rebased class index of the last kind 2Eh type record.
LAST_CLASS_NAME	equ	452h	; Name number (DET_NAME) of the last kind 2Eh type record, which P2_COMENT_ED stores as the name of the next class entry (DEC_NAME).
DEFINITIONS_TOTAL	equ	454h	; Sum of the linked modules' MD_DEFINITION_COUNT, that becomes DEBUG_DEFINITIONS_COUNT.
DEBUG_DEFINITIONS_POS	equ	456h	; Image offset of the places where symbols are defined, 6 bytes each: symbol number, source file, line.
DEBUG_RANGES_POS	equ	45Ah	; Image offset of the ranges of the symbols of class 8, 9 bytes each (RANGE_RECORD).
DEBUG_FA_WORDS_POS	equ	45Eh	; Image offset of the modules' COMENT FAh words, 4 bytes each.
FA_WORD_RECORD	equ	462h	; One of them: MODULE_FA_WORD and a zero word.
LAST_SYMBOL_NUMBER	equ	466h	; Number of the last debug symbol written, for its place of definition.
HAS_SCOPE_CLASSES	equ	468h	; Nonzero when a class record appeared inside a scope, so scope class entries are written.
TYPE_MAP_LOW	equ	46Ah	; Segment of the type renumbering table for the lower range of type indices.
TYPE_MAP_HIGH	equ	46Ch	; Segment of the type renumbering table above 8000h entries, or FFFFh when unused.
TYPE_MAP_BASE	equ	46Eh	; First type index covered by the type renumbering tables.
DEBUG_SYMBOL_NUMBER	equ	470h	; Next debug symbol number given by ASSIGN_SYMBOL_NUMBER.
COVERAGE_BUFFER_PTR	equ	472h	; Far pointer (offset word) to the buffer of the module's EEh coverage records.
COVERAGE_INDEX_PTR	equ	476h	; Far pointer (offset word) to the sorted list of coverage record offsets.
COVERAGE_OFFSETS_POS	equ	47Ah	; File position (low word) where the next coverage offsets are written.
COVERAGE_SEGMENTS_POS	equ	47Eh	; File position (low word) of the per segment coverage table of words.
COVERAGE_OFFSET_INDEX	equ	484h	; Number of the next coverage offset, starting at 1, written for each segment.
MAX_COVERAGE_RECORDS	equ	486h	; Largest count of coverage records in any module, sizing the coverage buffers.
MAX_COVERAGE_OFFSETS	equ	488h	; Largest count of coverage offsets in any module.
COVERAGE_SEGMENT_COUNT	equ	48Ah	; Count of entries in the per segment coverage table, the debug segment count.
COVERAGE_RECORD_TOTAL	equ	4B2h	; SUM_DEBUG_COUNTS adds the modules' MD_COVERAGE_COUNT here; nothing reads it.
PASS_RECORD_TABLE	equ	560h	; The current pass's record handler table, PASS1_RECORDS or PASS2_RECORDS.
MODULE_ORIGIN	equ	562h	; Kind of the module being read: 0 not from a library (READ_MODULE), 1 a library module read outside a library phase, 2 a library module read in a library phase (LIBRARY_HEADER: LINK_PHASE 1 or 4; READ_MODULE pass 2: LINK_PHASE 4); with 2, pass 2 skips a module that is not linked (READ_MODULE, MODEND_NEXT_MODULE).
STACK_SEGMENT_FOUND	equ	563h	; Set to 1 when a stack segment was laid out, its paragraph kept in EXE_INITIAL_SS.
PASS_TWO_FLAG	equ	564h	; 0 during pass 1, 1 from the layout and pass 2 on.
LINK_PHASE	equ	565h	; Link phase: 0 and 1 pass 1 objects and libraries, 2 layout, 3 and 4 pass 2 objects and libraries.
TRIM_MODULE_SEGMENTS	equ	566h	; Set for a pass 1 library module when NO_EXT_DICTIONARY is set, so MODEND drops its extra segments.
DOSSEG_ORDER	equ	567h	; Set to 1 by a DOSSEG comment record (COMENT class 9Eh) to ask for DOS segment order.
NAME_NUMBER_COUNTER	equ	568h	; Last number given to a name the first time it is stored.
MODULE_ORDER_COUNTER	equ	56Ah	; Running link order number PROCESS_MODULE gives each module entry (MD_LINK_ORDER).
IMAGE_SIZE	equ	56Ch	; Low word of the program image size in bytes after the layout.
RECORD_END	equ	570h	; Address of the end of the current object record in the record buffer.
CURRENT_MODULE	equ	572h	; Module entry being read in pass 2.
MODULE_RECORD_POS	equ	574h	; Offset in the module of the record being read, a doubleword, for the messages.
RECORD_LENGTH	equ	578h	; Length of the record being read, with its type and length bytes.
DATA_RECORD_LENGTH	equ	57Ah	; Byte count of the held LEDATA or LIDATA data copied to RECORD_DATA_BUFFER.
RECORD_DATA_SEGMENT	equ	57Ch	; Segment entry of the held data record.
DATA_RECORD_OFFSET	equ	57Eh	; Low word of the held data record's offset in its frame.
DATA_RECORD_32BIT	equ	582h	; Nonzero when the held data record is the 32 bit form, copied from RECORD_IS_32BIT.
DATA_SEGMENT_FRAME	equ	584h	; Frame paragraph of the held data record's segment.
DATA_SEGMENT_OVERLAY	equ	586h	; Overlay number or frame high byte of the held data record's segment.
DATA_RECORD_KIND	equ	587h	; Kind of data record held: 0 LEDATA, 1 LIDATA, FFh none.
RELOC_FILE_POS	equ	588h	; Low word of the file position where the next EXE relocation is written.
START_MODULE	equ	58Ch	; Module entry whose MODEND gives the start address, or FFFFh.
NE_IMPORTED_NAMES_SIZE	equ	58Eh	; Byte size of the NE imported-names table (COLLECT_MODULE_TABLE's names plus the leading zero byte), 0 with no imports.
SEGMENT_ALIGN_MASK	equ	590h	; Segment alignment minus one, from the /A option or 0Fh.
DGROUP_ENTRY	equ	592h	; Entry DGROUP's name refers to, or FFFFh when DGROUP is not defined.
HEADER_PARAGRAPHS	equ	594h	; Size of the EXE header in paragraphs, added to frames to get file positions.
RELOC_ENTRY_SIZE	equ	596h	; Bytes written per relocation, 2 for DOS or 8 for NE.
RELOC_ENTRY_BUFFER	equ	598h	; Address of the buffer holding the relocation entry to write, OVERLAY_ENTRY_LOCATION or NE_RELOC_TYPE.
FIRST_OVERLAY_FRAME	equ	59Ah	; Frame entry (GROUP_TABLE_SEG) of the first overlay, set by ASSIGN_FRAMES; FFFFh with no overlays.
FIRST_OVERLAY_PARAGRAPH	equ	59Ch	; Paragraph of the first overlay (FIRST_OVERLAY_FRAME), from which the stub headers count each overlay's offset.
EXEINFO_SEGMENT	equ	59Eh	; Segment entry of the _EXEINFO_ segment made for the overlay manager tables.
SEGTABLE_PARAGRAPH	equ	5A0h	; Paragraph of the overlay manager's segment table, or FFFFh.
EXE_DATE_MONTH_DAY	equ	5A2h	; Month and day from DOS for __EXEDATE__.
EXE_DATE_YEAR	equ	5A4h	; Year from DOS for __EXEDATE__.
LINK_ERROR_FLAGS	equ	5A6h	; Error bits: 1 bad start address, 2 bad stack, 4 overflow or segment over 64K.
MODULE_COMENT_FLAGS	equ	5A7h	; Per module flags copied from MODULE_NEW_OMF_FLAG, bit 0 set by COMENT class A1h.
WANT_SEGMENT_TABLE	equ	5AAh	; 1 when the overlay manager needs its segment table filled in.
WANT_PROGRAM_NAME	equ	5ACh	; 1 when the overlay manager needs the program's file name written.
FBOV_HEADER_PARAGRAPH	equ	5AEh	; Paragraph where the FBOV overlay header goes, or FFFFh.
OVERLAY_OPTION_ON	equ	5B0h	; 1 while the overlay option is on, so segments of the noted classes are overlaid.
SKIPPED_RECORD_COUNT	equ	5B2h	; Number of records passed through LEAVE_REST_OF_RECORD.
RECORD_IS_32BIT	equ	5B4h	; Nonzero when the current record has 32 bit offsets.
FIXUP_TARGET_HIGH	equ	5B6h	; High word of the fixup target value being computed.
MESSAGE_IN_MODULE	equ	5B8h	; 1 when the next message should name the current module.
DGROUP_NAME	equ	5BAh	; Name entry of DGROUP.
BSS_NAME	equ	5BCh	; Name entry of the BSS class.
FAR_BSS_NAME	equ	5BEh	; Name entry of FAR_BSS.
LIBRARY_NAME	equ	5C0h	; Name entry of the name a library's own module entry gets (S_LIBRARY).
COMDEF_NAME	equ	5C2h	; Name entry of _COMDEF_.
STACK_NAME	equ	5C4h	; Name entry of STACK.
BEGDATA_NAME	equ	5C6h	; Name entry of BEGDATA.
ENDCODE_NAME	equ	5C8h	; Name entry of ENDCODE.
DEBSYM_NAME	equ	5CAh	; Name entry of DEBSYM.
DEBTYP_NAME	equ	5CCh	; Name entry of DEBTYP.
GHOST_NAME	equ	5CEh	; Name entry of __GHOST__.
TEXT_NAME	equ	5D0h	; Name entry of _TEXT.
DOSSEG_TEXT_SEGMENT	equ	5D2h	; Segment entry of _TEXT class CODE made for DOSSEG order.
COMDEF_NAME_COUNTER	equ	5D4h	; Counter that makes the letters of each generated _COMDEF_ segment name.
NEAR_COMDEF_SEGMENT	equ	5D6h	; Segment entry of the _COMDEF_ segment in DGROUP for near communals, or FFFFh.
CODE_NAME	equ	5E4h	; Name entry of CODE.
OVERLAY_CLASS_NAME	equ	5E6h	; Name entry of the overlay class, entered as ???? and renamed by PREDEFINE_NAMES.
OVYDATA_NAME	equ	5E8h	; Name entry of @OVYDATA.
STUBSEG_NAME	equ	5EAh	; Name entry of STUBSEG.
EXEINFO_NAME	equ	5ECh	; Name entry of _EXEINFO_.
OVRINFO_NAME	equ	5EEh	; Name entry of OVRINFO.
SEGTABLE_SYMBOL	equ	5F0h	; Symbol entry of __SEGTABLE__ when it is found (OVERLAY_PUBLICS_FOUND 1).
SEGTABEND_SYMBOL	equ	5F2h	; Symbol entry of __SEGTABEND__ when it is found (OVERLAY_PUBLICS_FOUND 2).
EXENAME_SYMBOL	equ	5F4h	; Symbol entry of __EXENAME__ when it is found (OVERLAY_PUBLICS_FOUND 4).
EXEDATE_SYMBOL	equ	5F6h	; Symbol entry of __EXEDATE__ when it is found (OVERLAY_PUBLICS_FOUND 8).
WEP_NAME	equ	60Ah	; Name entry of WEP.
UNDERSCORE_WEP_NAME	equ	60Ch	; Name entry of __WEP.
RECORD_HANDLER_SLOT	equ	60Eh	; Entry of PASS_RECORD_TABLE for the current record.
PREVIOUS_HANDLER_SLOT	equ	610h	; The same for the record before it.
HANDLER_SLOT_BEFORE	equ	612h	; And for the one before that.
LAST_COMENT_CLASS	equ	614h	; Class of the last COMENT record of a new executable's module in pass 1; MODEND looks for A0h.
OVRTRAP_FRAME	equ	615h	; Frame of __OVRTRAP__, or FFFFh when there is none.
OVRTRAP_OFFSET	equ	617h	; Offset of __OVRTRAP__, or FFFFh.
OVERLAY_PUBLICS_FOUND	equ	619h	; Bits for which of __SEGTABLE__, __SEGTABEND__, __EXENAME__, __EXEDATE__ exist.
OVERLAY_INT_INSTRUCTION	equ	61Bh	; INT instruction word for overlay stubs, CD 3Fh unless an option changes it.
DS_SEGMENT_SLOT	equ	61Dh	; Holds DS so IMAGE_PUT_BUFFER can treat a DS buffer as a one block list.
LINKER_CODE_SEGMENT	equ	61Fh	; TLINK's own code segment, saved by PERFORM_LINK next to DS (DS_SEGMENT_SLOT).
IMAGE_LAST_PAGE	equ	623h	; Highest page made of the output image, as page*2 (the image end is this *1000h plus IMAGE_LAST_PAGE_BYTES); FFFFh before any page is made.
IMAGE_LAST_PAGE_BYTES	equ	625h	; Bytes used in the last 2000h byte page of the output image.
OVERLAYS_PRESENT	equ	627h	; Set to 1 when an overlay segment is found, so overlay classes and __OvrPrepare are checked.
MAX_MODULE_SCOPES	equ	628h	; Largest count of COMENT E5h scope records in any one module, sizes a debug pool.
MAX_MODULE_CORRELATIONS	equ	62Ah	; Largest count of line number correlations in any one module, sizes a debug pool.
MAX_MODULE_LOCALS	equ	62Ch	; Largest count of locals in any one module, kept by E5_END from LOCAL_SYMBOL_COUNT.
SYMBOL_ENTRY_SIZE	equ	62Eh	; Size in bytes of one symbol entry in the symbol pool.
DEBUG_TYPES_TOTAL	equ	630h	; Running total of debug type entries counted from COMENT E3h records in pass 1.
MODULE_NESTING	equ	632h	; Zero between modules; THEADR decrements it and MODEND increments it.
CURRENT_LIBRARY_ENTRY	equ	634h	; Pointer to the 14 byte list entry of the library being processed, 0 when none.
RELOCATION_ITEM	equ	636h	; Offset word of the 4 byte EXE relocation item written to the relocation table.
EXE_HEADER	equ	63Ah	; Start of the EXE header written to the output, its MZ signature word.
EXE_LAST_PAGE_BYTES	equ	63Ch	; EXE header field: bytes in the last 512 byte page.
EXE_PAGE_COUNT	equ	63Eh	; EXE header field: file size in 512 byte pages.
EXE_RELOC_COUNT	equ	640h	; EXE header field: number of relocation items.
EXE_HEADER_PARAS	equ	642h	; EXE header field: header size in paragraphs.
EXE_MIN_ALLOC	equ	644h	; EXE header field: minimum extra paragraphs needed.
EXE_MAX_ALLOC	equ	646h	; EXE header field: maximum extra paragraphs, set to FFFFh.
EXE_INITIAL_SS	equ	648h	; EXE header field: initial stack segment.
EXE_INITIAL_SP	equ	64Ah	; EXE header field: initial stack pointer.
EXE_HEADER_CHECKSUM	equ	64Ch	; EXE header field: checksum, left at zero.
EXE_INITIAL_IP	equ	64Eh	; EXE header field: initial IP, the start address offset from MODEND.
EXE_INITIAL_CS	equ	650h	; EXE header field: initial CS, FFFFh while no start address is known.
EXE_RELOC_TABLE_OFFSET	equ	652h	; EXE header field: file offset of the relocation table, 3Eh.
EXE_OVERLAY_NUMBER	equ	654h	; EXE header field: overlay number, zero.
EXE_TLINK_MARKER	equ	656h	; Word 1 that TLINK puts after the standard EXE header fields.
EXE_TLINK_SIGNATURE	equ	658h	; TLINK signature bytes FBh 30h 'jr' in the EXE header.
DEBUG_NAMES_POOL_SIZE	equ	67Ch	; Debug header field: total size of the names pool, a doubleword.
DEBUG_NAMES_COUNT	equ	680h	; Debug header field: number of names, also the last name number given.
DEBUG_TYPES_COUNT	equ	682h	; Debug header field: number of types.
DEBUG_MEMBERS_COUNT	equ	684h	; Debug header field: number of member entries written.
DEBUG_SYMBOLS_COUNT	equ	686h	; Debug header field: number of symbols.
DEBUG_GLOBALS_COUNT	equ	688h	; Debug header field: number of global symbols.
DEBUG_MODULES_COUNT	equ	68Ah	; Debug header field: number of linked modules (with or without debug information): counted by SUM_DEBUG_COUNTS, cleared there, counted again in pass 2 by P2_NEW_MODULE.
DEBUG_LOCALS_COUNT	equ	68Ch	; Debug header field (DH_LOCALS_COUNT); always 0.
DEBUG_SCOPES_COUNT	equ	68Eh	; Debug header field: number of scopes.
DEBUG_LINES_COUNT	equ	690h	; Debug header field: number of line numbers.
DEBUG_SOURCE_FILES_COUNT	equ	692h	; Debug header field: number of source file entries, numbering the 6 byte entries.
DEBUG_SEGMENTS_COUNT	equ	694h	; Debug header field: number of 16 byte debug segment entries.
DEBUG_CORRELATIONS_COUNT	equ	696h	; Debug header field: number of line correlation entries.
DEBUG_EXTENSION_SIZE	equ	6A6h	; Debug header field: size of the header extension after the 30h byte header.
DEBUG_CLASSES_COUNT	equ	6A8h	; Debug header extension: number of C++ class entries.
DEBUG_PARENTS_COUNT	equ	6AAh	; Debug header extension: number of class parent list words.
DEBUG_OVERLOADS_COUNT	equ	6AEh	; Debug header extension: number of overload entries.
DEBUG_SCOPE_CLASSES_COUNT	equ	6B0h	; Debug header field (DH_SCOPE_CLASSES_COUNT).
DEBUG_MODEXT_COUNT	equ	6B2h	; Debug header extension (DH_MODULE_CLASSES_COUNT): number of the modules' 8 byte class records (DEBUG_MODEXT_RECORD), the module count when there are classes or overloads, else 0 (SUM_DEBUG_COUNTS).
DEBUG_COVERAGE_SIZE	equ	6B4h	; Debug header extension (DH_COVERAGE_SIZE): total of the COMENT EEh (coverage) sizes of all modules.
DEBUG_INFO_SIZE	equ	6B6h	; Size of the debug information after the header, a doubleword.
DEBUG_DEFINITIONS_COUNT	equ	6BAh	; Debug header field: number of places of definition.
DEBUG_RANGES_COUNT	equ	6BCh	; Debug header field: number of ranges of symbols of class 8.
MODULE_NAME	equ	6C8h	; Current module record: its name; the record starts here and is copied to the module entry.
MODULE_SEGMENT_BASE	equ	6CAh	; Current module: base of its 10 byte segment entries for segment indexes.
MODULE_EXTERN_BASE	equ	6CCh	; Current module: base of its 2 byte external index table.
MODULE_GROUP_BASE	equ	6CEh	; Current module: base of its 4 byte group index table.
MODULE_DEBUG_SCOPE_BASE	equ	6D0h	; Current module: first of its 17 byte debug scope entries in DEBUG_SCOPE_TABLE_SEG.
MODULE_LIBRARY_PAGE	equ	6D4h	; Current module: its page number in the library, 0 for an object file.
MODULE_RELOC_COUNT	equ	6D6h	; Current module: segment relocations counted in its non overlay segments.
MODULE_DEBUG_KIND	equ	6D8h	; Current module: debug information kind, 2 for line numbers, 4 for Borland debug records.
MODULE_IMPORT_ENTRY	equ	6D9h	; Import entry made by the last IMPDEF of a COMENT A0h record.
MODULE_SEGMENT_COUNT	equ	6DBh	; Current module: number of its segments, for checking segment indexes.
MODULE_NEW_OMF_FLAG	equ	6DDh	; Current module: bit 0 set by a COMENT A1h, copied to MODULE_COMENT_FLAGS in pass 2.
MODULE_TYPE_COUNT	equ	6E0h	; Current module: number of debug types, added to the types base.
MODULE_MEMBER_COUNT	equ	6E2h	; Current module: number of its debug members.
MODULE_TYPE_START	equ	6E6h	; Current module: MD_TYPE_START, always 0.
MODULE_MEMBER_START	equ	6E8h	; Current module: SHARED_MEMBER_COUNT when it began.
MODULE_LIST_COUNT	equ	6EAh	; Current module: number of its member lists.
MODULE_TYPE_REF_START	equ	6ECh	; Current module: its first type reference.
MODULE_TYPE_REF_COUNT	equ	6EEh	; Current module: number of its type references.
MODULE_LINE_COUNT	equ	6F4h	; Current module: number of line numbers from its LINNUM records.
MODULE_SOURCE_FILES	equ	6F6h	; Current module: number of source file entries opened for its line numbers.
MODULE_DEBUG_SEGMENTS	equ	6F8h	; Current module: count of segment indexes newly marked in DEBUG_SEGMENT_BITMAP.
MODULE_CORRELATIONS	equ	6FAh	; Current module: number of line correlations, counted at each segment change.
MODULE_CLASS_COUNT	equ	6FCh	; Current module: number of C++ classes from COMENT EDh.
MODULE_OVERLOAD_COUNT	equ	6FEh	; Current module: number of overload entries from COMENT EDh.
MODULE_DEFINITION_COUNT	equ	702h	; Current module: symbols with a place of definition.
MODULE_COMPILE_FLAGS	equ	704h	; Current module: flag byte from COMENT EAh, bit 80h set by MODEND.
MODULE_COVERAGE_SIZE	equ	706h	; Current module: sizes summed from its COMENT EEh (coverage) records.
MODULE_COVERAGE_COUNT	equ	708h	; Current module: count of its COMENT EEh coverage records (the entries of COVERAGE_BUFFER_PTR, sorted at module end); the largest is kept in MAX_COVERAGE_RECORDS.
MODULE_DEBUG_FLAGS	equ	70Ah	; Current module: MD_DEBUG_FLAGS. 1: skip its debug records; 2: they are of the format before version 3.
MODULE_SOURCE_FILE_BASE	equ	70Bh	; Current module: source files of the modules before it.
MODULE_FA_WORD	equ	70Dh	; Current module: the word of its COMENT FAh, meaning unknown.
MODULE_RANGE_COUNT	equ	70Fh	; Current module: ranges of its symbols of class 8.
OVERLAY_ENTRY_LOCATION	equ	814h	; Place of the current overlay entry, DI plus DATA_RECORD_OFFSET, kept by OVERLAY_ENTRY_AT.
FBOV_DATA_SIZE	equ	81Ah	; Low word of the overlay data size in the FBOV header.
STUB_HEADER_INT3F	equ	824h	; First word of the 32 byte overlay stub header, the INT 3Fh opcode from OVERLAY_INT_INSTRUCTION.
STUB_OVERLAY_FILE_POS	equ	828h	; Dword in the stub header: the overlay's offset in bytes from the first overlay (FIRST_OVERLAY_PARAGRAPH); then its high word.
STUB_CODE_SIZE	equ	82Ch	; Size of the overlay's code in the stub header.
STUB_FIXUP_BYTES	equ	82Eh	; Bytes of relocations of the overlay, twice the relocation count, in the stub header.
STUB_ENTRY_COUNT	equ	830h	; Number of 5 byte stub entries following the stub header.
STUB_ENTRY_INT3F	equ	844h	; INT 3Fh opcode word of the 5 byte stub entry buffer.
STUB_ENTRY_OFFSET	equ	846h	; Offset of the public within the overlay in the stub entry buffer.
STUB_ENTRY_ZERO	equ	848h	; Last byte of the stub entry buffer, always zero.
SEGTABLE_ENT_FRAME	equ	849h	; Frame of the segment in the segment table entry buffer.
SEGTABLE_ENT_MAX_OFFSET	equ	84Bh	; End offset of the segment, its start nibble plus its size, in the segment table entry buffer.
SEGTABLE_ENT_FLAGS	equ	84Dh	; Flags of the segment table entry: 1 code or stub frame (kind 1, 2), 2 stub frame ending at 20h or later, 4 extra frame (kind FEh).
SEGTABLE_ENT_MIN_OFFSET	equ	84Fh	; Start offset of the segment in the segment table entry buffer.
NE_HEADER	equ	851h	; Start of the 40h byte new executable header, the NE signature.
NE_LINKER_VERSION	equ	853h	; Linker version byte of the NE header, set to 5.
NE_LINKER_REVISION	equ	854h	; Linker revision byte of the NE header, set to 0Ah.
NE_ENTRY_TABLE_OFFSET	equ	855h	; Offset of the entry table in the NE header.
NE_ENTRY_TABLE_LENGTH	equ	857h	; Length of the entry table in the NE header.
NE_FLAGS	equ	85Dh	; Program flags word of the NE header.
NE_AUTODATA_SEGMENT	equ	85Fh	; Number of the automatic data segment in the NE header.
NE_HEAP_SIZE	equ	861h	; Initial local heap size in the NE header.
NE_STACK_SIZE	equ	863h	; Stack size in the NE header.
START_IP	equ	865h	; Program start offset from MODEND, the NE header's initial IP.
START_CS	equ	867h	; Program start segment from MODEND, the NE header's initial CS.
INITIAL_SP	equ	869h	; Initial stack pointer, the NE header's SP word.
INITIAL_SS	equ	86Bh	; Initial stack segment, the NE header's SS word.
NE_SEGMENT_COUNT	equ	86Dh	; Number of output segments, counted as entries are numbered, the NE header's segment count.
NE_MODREF_COUNT	equ	86Fh	; Number of module references in the NE header.
NE_NONRES_NAMES_SIZE	equ	871h	; Size of the nonresident names table in the NE header.
NE_SEGMENT_TABLE_OFFSET	equ	873h	; Offset of the segment table in the NE header.
NE_RESOURCE_TABLE_OFFSET	equ	875h	; Offset of the resource table in the NE header.
NE_RESIDENT_NAMES_OFFSET	equ	877h	; Offset of the resident names table in the NE header.
NE_MODREF_TABLE_OFFSET	equ	879h	; Offset of the module reference table in the NE header.
NE_IMPORT_NAMES_OFFSET	equ	87Bh	; Offset of the imported names table in the NE header.
NE_NONRES_NAMES_OFFSET	equ	87Dh	; Low word of the nonresident names table's file offset in the NE header.
NE_MOVABLE_ENTRY_COUNT	equ	881h	; Number of movable entries in the NE header.
NE_ALIGNMENT_SHIFT	equ	883h	; Segment alignment shift from the A option, stored in the NE header.
NE_RESOURCE_SEG_COUNT	equ	885h	; Number of resource segments in the NE header, zero.
NE_TARGET_OS	equ	887h	; Target operating system byte of the NE header.
NE_WINDOWS_VERSION	equ	88Fh	; Windows version the NE header asks for, set to 3.0.
IMPORT_ENTRY_NAME	equ	891h	; Name of the entry in its module, first word of the 12 byte import record.
IMPORT_MODULE_NAME	equ	893h	; Name entry of the module an import comes from, or the export's name.
IMPORT_ORDINAL	equ	895h	; Ordinal of the import or export, zero when it is by name.
IMPORT_REFERENCED	equ	897h	; Word of the import record that becomes IMP_REFERENCED: cleared before NEW_IMPORT, FFFFh once the import is used.
IMPORT_SYMBOL	equ	899h	; Internal name entry of the import, whose symbol is marked imported.
NE_SEG_FILE_SECTOR	equ	89Dh	; File place in alignment units of the NE segment table entry being built.
NE_SEG_FILE_LENGTH	equ	89Fh	; Length in the file of the NE segment table entry being built.
NE_SEG_FLAGS	equ	8A1h	; Flags of the NE segment table entry being built.
NE_SEG_MIN_ALLOC	equ	8A3h	; Minimum allocation size of the NE segment table entry being built.
NE_RELOC_TYPE	equ	8A5h	; The 8-byte NE relocation record that WRITE_RELOCATION writes (NE_RELOC_TYPE..NE_RELOC_OFFSET). Its source type: 0 low byte, 2 segment, 3 far pointer, 5 offset (an OMF offset fixup, 1, becomes 5).
NE_RELOC_FLAGS	equ	8A6h	; Target kind of the NE relocation record: 0 internal reference, 1 import by ordinal, 2 import by name, 3 OS fixup; 4 added: additive.
NE_RELOC_LOCATION	equ	8A7h	; Offset of the fixup in its segment (DI plus DATA_RECORD_OFFSET) in the NE relocation record.
NE_RELOC_TARGET	equ	8A9h	; First target word of the NE relocation record: segment number (FFh: movable, through the entry table), module reference index of an import, or OS fixup number.
NE_RELOC_OFFSET	equ	8ABh	; Second target word of the NE relocation record: offset in the segment, entry ordinal, import ordinal or offset of the import's name.
NB02_SIGNATURE	equ	8ADh	; 16 bytes built by FINISH_DEBUG_HEADER for a new executable with debug information: 'NB02' and twelve bytes FFh.
NAME_POOLS	equ	8C6h	; Pool records of the name list, eight of eight bytes each.
NAME_POOL_TOP	equ	8C8h	; Next free offset in the first pool of the name list (NAME_POOL_SEGMENTS).
NAME_POOL_SEGMENTS	equ	8CAh	; Segments of the eight name pools, eight bytes apart, picked by the low three bits of a name entry.
NAME_POOL_CURRENT	equ	8CCh	; Pool record the name list currently allocates from.
TYPE_POOL_CURRENT	equ	94Ch	; Pool record the name list currently allocates from.
MODULE_POOLS	equ	906h	; Pool records of the module list, four of eight bytes each.
MODULE_POOL_TOP	equ	908h	; Next free offset in the first module pool, used as the current module handle.
MODULE_POOL_SEGMENTS	equ	90Ah	; Segments of the four module pools, eight bytes apart, picked by the low two bits of a module entry.
MODULE_LIST_CURRENT_POOL	equ	90Ch	; Pool record the module list currently allocates from.
SYMBOL_POOLS	equ	926h	; Pool records of the symbols, four of eight bytes each.
SYMBOL_POOL_SEGS	equ	92Ah	; Segments of the four symbol pools, 8 bytes apart, indexed by a symbol reference's low two bits times 8.
SYMBOL_POOL_CURRENT	equ	92Ch	; The symbol pool record that MAKE_SYMBOL allocates from now, which moves on when a pool fills.
TYPE_POOLS	equ	946h	; Pool records of the shared types (/Vt), four of eight bytes each.
TYPE_POOL_SEGS	equ	94Ah	; Segments of the four pools of shared types (TYPE_ENTRY), eight bytes apart.
MEMBER_LIST_POOLS	equ	966h	; Pool records of the shared member lists (/Vt), four of eight bytes each.
MEMBER_LIST_POOL_SEGS	equ	96Ah	; Segments of the four pools of shared member lists (MEMBER_LIST), eight bytes apart.
MEMBER_LIST_POOL_CURRENT	equ	96Ch	; Pool record the member lists currently allocate from.
SEGDEF_TABLE_END	equ	988h	; End of the used part of the 10-byte segment definition table holding name, class, length and attributes.
SEGDEF_TABLE_SEG	equ	98Ah	; Segment of the segment definition table with name, class, length (+6) and attributes (+9).
SEGMENT_TABLE_END	equ	990h	; End of the used part of the 10-byte segment pool that ALLOCATE_SEGMENT fills, parallel to the definitions.
SEGMENT_TABLE_SEG	equ	992h	; Segment of the segment pool holding frame, address and the mark byte (+9).
EXTERN_TABLE_LIMIT	equ	996h	; Allocated size of the externals table, checked before appending.
EXTERN_TABLE_END	equ	998h	; End of the used part of the externals table of symbol references, one word per external index.
EXTERN_TABLE_SEG	equ	99Ah	; Segment of the externals table indexed from the module's first external.
LNAMES_TABLE_END	equ	9A0h	; End of the current module's LNAMES table, cleared at each THEADR.
LNAMES_TABLE_SEG	equ	9A2h	; Segment of the module's LNAMES table of name entries indexed by name index.
MODULE_GROUPS_END	equ	9A8h	; End of the used part of the GRPDEF table of the modules' groups.
MODULE_GROUPS_SEG	equ	9AAh	; Segment of the GRPDEF table indexed from the module's first group.
GROUP_TABLE_END	equ	9B0h	; End of the used part of the 14h-byte group and frame entry pool.
GROUP_TABLE_SEG	equ	9B2h	; Segment of the 14h-byte group and frame entry pool from ALLOC_GROUP_ENTRY.
COMMUNAL_LIST_LIMIT	equ	9B6h	; Allocated size of the 12-byte communal definition records.
COMMUNAL_LIST_END	equ	9B8h	; End of the used part of the communal definition records, cleared after ALLOCATE_COMMUNALS.
COMMUNAL_LIST_SEG	equ	9BAh	; Segment of the 12-byte per module records linked from a symbol's SY_COMMUNAL_LIST.
DEBUG_SCOPE_TABLE_END	equ	9C0h	; End of the used part of the 17-byte debug scope table.
DEBUG_SCOPE_TABLE_SEG	equ	9C2h	; Segment of the 17-byte debug scope table searched by FIND_DEBUG_SCOPE.
GROUP_END_TABLE_END	equ	9C8h	; End of the used part of the 4-byte name and value pair table.
GROUP_END_TABLE_SEG	equ	9CAh	; Segment of the 4-byte name and value pair table.
SORT_LIST_END	equ	9D0h	; End of the sort list (SORT_LIST_SEG) of 2-byte entries: segment entries during the layout, then the public symbol entries BUILD_PUBLIC_LIST puts there.
SORT_LIST_SEG	equ	9D2h	; Segment of the sort list (SORT_LIST_SEG): segment entries during the layout, then public symbol entries (BUILD_PUBLIC_LIST).
MODREF_POOL	equ	9D6h	; Pool record of the NE module reference table, the first pool that is not made by INIT_ALL_POOLS.
MODREF_TABLE_SIZE	equ	9D8h	; Size in bytes of the NE module reference table.
IMPORT_NAMES_END	equ	9E0h	; End of the used part of the 6-byte imported names table.
IMPORT_NAMES_SEG	equ	9E2h	; Segment of the 6-byte imported names table.
ENTRY_TABLE_SIZE	equ	9E8h	; Size in bytes of the NE entry table being built.
ENTRY_TABLE_SEG	equ	9EAh	; Segment of the NE entry table pool.
RESIDENT_NAMES_SIZE	equ	9F0h	; Size in bytes of the NE resident names table.
NONRESIDENT_NAMES_SIZE	equ	9F8h	; Size in bytes of the NE non resident names table.
TYPE_DATA_POOL	equ	9FEh	; Pool record of the type data (/Vt): the member list being read in pass 1, a module's types in pass 2.
TYPE_DATA_END	equ	0A00h	; End of the used part of the type data pool.
TYPE_DATA_SEG	equ	0A02h	; Its segment.
TYPE_REF_POOLS	equ	0A06h	; Pool records of the type references (/Vt), a word table in two halves: the type entry of each type index of each module.
TYPE_REF_POOL_CURRENT	equ	0A0Ch	; Pool record of the type references that grows now.
LIST_REF_POOLS	equ	0A16h	; Pool records of the list references (/Vt), a word table in two halves: the member list at the number of its first member.
LIST_REF_POOL_CURRENT	equ	0A1Ch	; Pool record of the list references that grows now.
PACK_SIZE_TABLE_END	equ	0A28h	; End of the 6-byte table of segment sizes kept when code packing /P is on.
PACK_SIZE_TABLE_SEG	equ	0A2Ah	; Segment of the 6-byte segment and size table used for code packing.
EXPORT_LIST_END	equ	0A30h	; End of the list of exports sorted by ordinal.
EXPORT_LIST_SEG	equ	0A32h	; Segment of the export list sorted by ordinal, FFFFh until its pool exists.
STUB_FILE_SIZE	equ	0A38h	; Size in bytes of the DOS stub program read from STUB.
STUB_BUFFER_SEG	equ	0A3Ah	; Segment of the buffer that holds the DOS stub program.
IMPORT_TABLE_END	equ	0A40h	; End of the used part of the 12-byte import record pool.
IMPORT_TABLE_SEG	equ	0A42h	; Segment of the 12-byte import record pool.
IMPORT_REF_POOL_SEGS	equ	0A4Ah	; Segments of the four pools of import references from fixups, 8 bytes apart.
IMPORT_REF_POOL_CURRENT	equ	0A4Ch	; The import reference pool record allocated from now.
NAME_WORD_TABLE_END	equ	0A68h	; End of the used part of the word table that ADD_UNIQUE_WORD and NOTE_NAME fill.
NAME_WORD_TABLE_SEG	equ	0A6Ah	; Segment of the word table of noted names.
IMAGE_PAGE_SEGS	equ	0A6Eh	; Heap handles of the pages (IMAGE_PAGE_SIZE) of the output image (any output kind), indexed by page*2: the page's segment when in memory, below 1000h when discarded (inferred), FFFFh never made.
OVERLAYS_ENABLED	equ	0C6Eh	; Bit 0 set by the /o option to turn on overlays.
COM_ENTRY_OFFSET	equ	0C6Fh	; Start offset from MODEND that COM file offsets are reduced by.
EDATA_SEGMENT	equ	0C71h	; Segment entry whose start gives _edata, the first of class BSS, or FFFFh.
END_SEGMENT	equ	0C73h	; Segment entry whose start gives _end, the first of class STACK, or FFFFh.
STACK_SEGMENT	equ	0C75h	; The first stack segment entry found, or FFFFh.
GROUP_OVER_64K_REPORTED	equ	0C77h	; Set to 1 once the group over 64K error has been given.
SEGMENT_OVER_64K_REPORTED	equ	0C79h	; Once flag tested before the segment over 64K error.
COMMON_OVER_64K_REPORTED	equ	0C7Bh	; Set to 1 once the common over 64K error has been given.
DOSSEG_PADDED_SEGMENT	equ	0C7Dh	; Segment entry with the name _TEXT and the class CODE, given 10h bytes in front under DOSSEG.
STACK_END_LOW	equ	0C7Fh	; Low word of the stack segment's end, used as the initial SP.
STACK_END_HIGH	equ	0C81h	; High word of the stack segment's end.
PASS1_RELOCATION_COUNT	equ	0C83h	; Copy of the relocation count EXE_RELOC_COUNT taken after PROCESS_MODULES.
LAST_SEGMENT_ENTRY	equ	0C85h	; The segment entry ALLOCATE_SEGMENT made last.
FAR_CALL_CARRY_BYTES	equ	0C88h	; Byte count carried into the next data record when a far call at the buffer start is rewritten.
DATA_BUFFER_OPCODE	equ	0C89h	; Byte just before the record data buffer, so [di+DATA_BUFFER_OPCODE] is the opcode before a fixup at DI.
RECORD_DATA_BUFFER	equ	0C8Ah	; Buffer holding the data or fixup bytes of the current LEDATA, LIDATA or FIXUPP record.
SHARED_TYPE_START	equ	548Ah	; Always 0: copied to MD_TYPE_START and back, never advanced.
SHARED_MEMBER_COUNT	equ	548Ch	; Members of the lists read so far (/Vt); a list is known by the number of its first member.
LAST_LIST_LENGTH	equ	548Eh	; Length of the last member list, the distance to the next list's place in the list references.
TYPE_KEY_KIND	equ	5492h	; Kind of the type whose key MAKE_TYPE_KEY built.
TYPE_KEY_INDEX	equ	5494h	; Its index in the module.
HASH_NAME_SEGMENT	equ	5496h	; Segment of the counted name that LOOKUP_COUNTED_NAME copies and hashes.
HASH_BUCKET	equ	5498h	; Bucket offset of the last hashed name in the hash table at DEF_HASH_TABLE.
IMAGE_SOURCE_PTR	equ	549Ah	; Far pointer to the word holding the segment of the bytes being copied into the output image.
INPUT_BUFFER_END	equ	549Eh	; End of the valid bytes in the input record buffer.
FILE_CACHING_ENABLED	equ	54A0h	; Nonzero while input files are kept open in the file table; cleared when a handle must be freed.
CURRENT_IMAGE_PAGE	equ	54A2h	; Index * 2 of the output image page LOCATE_IMAGE_BYTE last resolved.
IMAGE_HIGH_PAGE	equ	54A4h	; Highest output image page written so far.
IMAGE_HIGH_OFFSET	equ	54A6h	; Highest offset written in the highest output image page.
LIBRARY_PAGE_SIZE	equ	54A8h	; Page size of the current library from its header record.
LIBRARY_DICT_POS	equ	54AAh	; File position of the current library's dictionary, low word.
BUFFER_FILE_POS	equ	54AEh	; File position of the start of the input buffer, low word.
FILE_READ_POS	equ	54B2h	; File position of the next read from the input file, low word.
FILE_LIST_TAIL	equ	54B6h	; Last entry of the input file lists, where files named in comment records are appended.
FILE_COUNT	equ	54B8h	; Number of object and library files in the file table.
FILE_TABLE	equ	54BAh	; File table with one 0Eh byte entry per object or library file.
HASH_LOOKUP_MODE	equ	54BCh	; LOOKUP_COUNTED_NAME mode; 2 means look up only and never add a missing name.
OVERLAYS_IGNORED_WARNED	equ	54BDh	; 1 once FILE_LIST_OPTION has warned "Overlays ignored in new executable images".
FILE_NO_DEBUG	equ	54BEh	; Flag byte of the current file entry; nonzero skips its debug comments and line numbers.
MEMBER_LIST_BYTES	equ	54C0h	; Bytes of the member list collected so far, when it goes on in the next record.
MEMBER_LIST_LENGTH	equ	54C2h	; Members of the list read so far.
MEMBER_LIST_ENDED	equ	54C4h	; Not 0 once a member with bit 80h, the last of a list, was read.
MEMBER_LIST_IS_ENUM	equ	54C7h	; 1: the members have a value instead of a type (COMENT E4h).
TYPE_HASH_TABLE	equ	94CAh	; 40h buckets of the shared types, a word each.
LIST_HASH_TABLE	equ	954Ah	; 40h buckets of the shared member lists, a word each.
HASH_NAME_BUFFER	equ	95CAh	; Counted name that LOOKUP_COUNTED_NAME copies (upper-cased unless /c) and hashes, 64 bytes.
INPUT_FILE_NAME	equ	960Bh	; Path of the input file being opened, checked for a C0 startup module name.
OUTPUT_POINTER	equ	0B73Fh	; Next free byte in the map and console output buffer.
LAST_NAME_LENGTH	equ	0B741h	; Length of the last string or name written, for column alignment.
CONSOLE_COPY_FLAG	equ	0B743h	; When 1, output is also copied to the console.
NE_PROGRAM_FLAGS	equ	0B750h	; Flags word of the NE header such as single or multiple data and library.
NE_HEADER_OFFSET	equ	0B752h	; File offset of the new executable header after the stub, rounded to 16.
STUB_IMAGE_SIZE	equ	0B754h	; Size of the DOS stub program image before rounding.
DEF_RECORD_POOL_SEG	equ	0B764h	; Segment of the pool for the .DEF file's export, import and segment records.
DEF_NAME_POOL_SEG	equ	0B76Ch	; Segment of the pool for the .DEF file's names.
NEW_EXPORT_NAME	equ	0B772h	; Entry name of the export being parsed.
NEW_EXPORT_INTERNAL	equ	0B774h	; Internal name of the export being parsed, defaulting to its entry name.
NEW_EXPORT_ORDINAL	equ	0B776h	; Ordinal given after @ for the export being parsed.
NEW_EXPORT_FLAGS	equ	0B778h	; Option bits of the export being parsed: resident name, no data, parameter words, ordinal.
NEW_EXPORT_PARAM_WORDS	equ	0B779h	; Parameter word count of the export being parsed.
IMPORT_INTERNAL_NAME	equ	0B77Ch	; Internal name of the import being parsed, defaulting to its entry name.
DEF_IMPORT_MODULE	equ	0B77Eh	; Module name of the import being parsed.
DEF_IMPORT_ENTRY	equ	0B780h	; Entry name of the import being parsed.
DEF_IMPORT_ORDINAL	equ	0B782h	; Entry ordinal of the import being parsed.
DEF_FILE_HANDLE	equ	0B784h	; DOS handle of the open .DEF file.
DEF_BUFFER_POS	equ	0B786h	; Current read position in the .DEF file buffer.
DEF_BUFFER_END	equ	0B788h	; End of the valid bytes in the .DEF file buffer.
DEF_MODULE_KIND	equ	0B78Ah	; Which statement named the module while the .DEF file is read: 0 none, 1 LIBRARY, 2 NAME; DEF_END_OF_FILE then subtracts 1 (0 library or none, 1 application) and DEF_FILL_DEFAULTS makes 0 into 1 unless the output is a DLL.
PROTMODE_FLAG	equ	0B78Bh	; Set to 1 by PROTMODE and 0 by REALMODE.
DEF_NAME_ENTRY	equ	0B78Ch	; Name entry of the module name for the resident names table.
CODE_ATTRIBUTES	equ	0B78Eh	; Default code segment attributes from the CODE statement.
DATA_ATTRIBUTES	equ	0B792h	; Default data segment attributes from the DATA statement.
DATA_ATTRIBUTES_GIVEN	equ	0B794h	; Mask of the attribute groups the DATA statement set explicitly.
DEF_HEAP_SIZE	equ	0B796h	; Heap size from the HEAPSIZE statement.
DEF_STACK_SIZE	equ	0B798h	; Stack size from the STACKSIZE statement.
STUB_FILE_NAME	equ	0B79Ah	; File name of the DOS stub from the STUB statement.
DESCRIPTION_ENTRY	equ	0B79Ch	; Name entry of the DESCRIPTION string for the nonresident names table.
DEF_SEGMENT_LIST	equ	0B79Eh	; Head of the list of SEGMENTS statement entries.
EXPORT_LIST	equ	0B7A0h	; Head of the list of export records.
IMPORT_LIST	equ	0B7A2h	; Head of the list of import records.
EXPORT_COUNT	equ	0B7A4h	; Number of exports.
UNNUMBERED_EXPORT_COUNT	equ	0B7A6h	; Number of exports given no ordinal.
FILE_MODULE_NAME	equ	0B7A8h	; Name entry built from the output file name, cached for the default module name.
DEF_TARGET_OS	equ	0B7AAh	; Target operating system for the NE header: the EXETYPE keyword's value (1 OS/2, 2 Windows, 3 DOS 4), 1 without EXETYPE; without a .DEF file 2 for a Windows link, else 1 (DEF_FILL_DEFAULTS). FIND_EXETYPE_OS returns it.
DEF_SEGMENT_LIST_TAIL	equ	0B7ABh	; Last entry of the SEGMENTS list.
EXPORT_LIST_TAIL	equ	0B7ADh	; Last record of the export list.
IMPORT_LIST_TAIL	equ	0B7AFh	; Last record of the import list.
DEF_ERROR_SP	equ	0B7B1h	; Stack pointer saved by READ_DEF_FILE for leaving on a syntax error.
DEF_LINE_NUMBER	equ	0B7B3h	; Current line number in the .DEF file for error messages.

; Fixed layouts outside TLINK's tables: the PSP, the find-first DTA, the MZ (DOS EXE) header of
; a stub program (WRITE_NE_STUB edits it in its buffer), and the first word of DGROUP.
PSP_MEMORY_TOP	equ	2	; PSP: the segment just past the memory DOS gave the program (STARTUP)
PSP_ENVIRONMENT	equ	2Ch	; PSP: the segment of the environment (STARTUP)
PSP_COMMAND_TAIL	equ	80h	; PSP: the command tail, a count byte then the text (GET_CHAR)
DTA_FILE_SIZE	equ	20h	; find-first DTA: the file's size, a doubleword (FILE_SIZE)
MZ_RELOC_COUNT	equ	6	; MZ header: number of relocation entries
MZ_MIN_ALLOC	equ	0Ah	; MZ header: paragraphs needed beyond the image (WRITE_NE_STUB clears it for a stub file named by STUB; the built-in stub keeps 0Fh)
MZ_RELOC_TABLE	equ	18h	; MZ header: offset of the relocation table (40h in a new executable's stub)
MZ_NEW_HEADER	equ	3Ch	; MZ header: file offset of the new executable header, a doubleword

