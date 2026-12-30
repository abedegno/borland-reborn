; TABLES.INC: the linker's variables: the tables segment that DS points at, by offset, and fixed layouts of DOS.
; TLINK's tables: the variables of the segment DS points at (TLBSS, 7AC0h bytes, cleared by
; CLEAR_TABLES), by offset; code that reaches them through ES uses the same names.
ifdef	TLINKX
TLBSS_SIZE	equ	0B8C0h
else
ifdef	TC101
ifdef	TC100
TLBSS_SIZE	equ	7460h
else
TLBSS_SIZE	equ	7470h
endif
else
TLBSS_SIZE	equ	7AC0h	; size of TLINK's tables; core/TLDATA.ASM reserves the same 7AC0h bytes (TABLES_START)
endif
endif
PSP_SEGMENT	equ	0h	; Segment of the PSP, whose command tail GET_CHAR reads.
CMDLINE_TAIL_OFFSET	equ	2h	; Offset of the command tail length byte in the PSP, set to 80h.
MEMORY_TOP_SEGMENT	equ	4h	; Segment just past the memory DOS gave TLINK, from PSP word 2.
HEAP_PARAGRAPHS	equ	6h	; Paragraphs free above the tables for the heap.
EXT_MEMORY_ENABLED	equ	8h	; Use extended memory for swapping, set by /yx (or /yx+), off by default (SET_DEFAULTS); cleared by /yx-.
EMS_ENABLED	equ	9h	; Use expanded memory for swapping, set by /ye and on by default.
MODULE_CACHE_ENABLED	equ	0Ah	; Keep small object modules in the heap; cleared by /b or the heap callback.
; The numbers that are not the same in the IDE and in TLINKX
ifdef	IDE
ifdef	TC101
LOW_SHIFT	equ	0
FILE_ENTRY_SIZE	equ	0Ah
MESSAGE_NAME_1	equ	3C80h	; text for a message: 50h bytes
MESSAGE_NAME_2	equ	3CD0h	; text for a message: 50h bytes
MESSAGE_NAME_3	equ	027Ah
DEBUG_RECORD	equ	0150h
INPUT_BUFFER	equ	01226h	; the buffer of the file being read
INPUT_BUFFER_SIZE	equ	01000h
IMAGE_PAGE_SIZE	equ	01000h
IMAGE_PAGE_SHIFT	equ	0Ch
OUTPUT_BUFFER_SIZE	equ	0800h
OUTPUT_BUFFER	equ	03374h
OUTPUT_BUFFER_END	equ	03B74h
NAME_HASH_BYTES	equ	01000h
DATA_BUFFER_STEP	equ	0800h
DEF_HASH_TABLE	equ	0225Ah
DEMANGLED_NAME	equ	03C35h
MESSAGE_LINE	equ	03D30h	; TODO
else
FILE_ENTRY_SIZE	equ	0Ah	; size of an entry of the table of open files (MAKE_FILE_TABLE has 20h)
MESSAGE_NAME_1	equ	028h+LOW_SHIFT	; text for a message: 50h bytes
MESSAGE_NAME_2	equ	078h+LOW_SHIFT	; text for a message: 50h bytes
MESSAGE_NAME_3	equ	0C8h+LOW_SHIFT	; text for a message
DEBUG_RECORD	equ	0240h	; the debug record being built, one of several kinds
INPUT_BUFFER	equ	013FAh+HIGH_SHIFT	; the buffer of the file being read
INPUT_BUFFER_SIZE	equ	01000h	; the bytes READ_MORE_INPUT reads at a time
IMAGE_PAGE_SIZE	equ	01000h	; a page of the image that is kept in memory
IMAGE_PAGE_SHIFT	equ	0Ch	; its logarithm
OUTPUT_BUFFER_SIZE	equ	0800h	; the bytes WRITE_OUT_OUTPUT writes at a time
OUTPUT_BUFFER	equ	03544h	; the text of the map file
OUTPUT_BUFFER_END	equ	03D44h
NAME_HASH_BYTES	equ	01000h	; the hash table of the names, a word for each value
DATA_BUFFER_STEP	equ	0800h	; GROW_POOL makes the buffer larger by this
DEF_HASH_TABLE	equ	02428h	; the hash table of the .DEF file reader: 200h bytes
DEF_FILE_BUFFER	equ	02628h	; the text of the .DEF file: 800h bytes
DEF_TOKEN_TEXT	equ	02E28h	; the word or number read last: its length and 7Fh bytes
DEMANGLED_NAME	equ	03E05h	; UNMANGLE_NAME puts the name here
FP_NAME_ENTRIES	equ	040Eh	; the entries of FIARQQ, FISRQQ, FICRQQ, FIERQQ, FIDRQQ, FIWRQQ, FJARQQ, FJSRQQ and FJCRQQ, a word each
MESSAGE_LINE	equ	03ED0h	; REPORT makes the message here
endif
else
ifdef	TLINKX
FILE_ENTRY_SIZE	equ	0Ah
MESSAGE_NAME_1	equ	028h
MESSAGE_NAME_2	equ	078h
MESSAGE_NAME_3	equ	0C8h
DEBUG_RECORD	equ	0290h
INPUT_BUFFER	equ	01250h
INPUT_BUFFER_SIZE	equ	04000h
IMAGE_PAGE_SIZE	equ	08000h
IMAGE_PAGE_SHIFT	equ	0Fh
OUTPUT_BUFFER_SIZE	equ	02000h
OUTPUT_BUFFER	equ	09340h
OUTPUT_BUFFER_END	equ	0B340h
NAME_HASH_BYTES	equ	04000h
DATA_BUFFER_STEP	equ	04000h
DEF_HASH_TABLE	equ	0527Ah
DEF_FILE_BUFFER	equ	0547Ah
DEF_TOKEN_TEXT	equ	05C7Ah
DEMANGLED_NAME	equ	0B401h
FP_NAME_ENTRIES	equ	0460h
MESSAGE_LINE	equ	0B4C0h
else
ifdef	TC101	; LATER2 and LATER3 are in TL3VARS.INC
FILE_ENTRY_SIZE	equ	0Eh
DEBUG_RECORD	equ	190h
INPUT_BUFFER	equ	1262h-LATER2
INPUT_BUFFER_SIZE	equ	2000h
IMAGE_PAGE_SIZE	equ	2000h
IMAGE_PAGE_SHIFT	equ	0Dh
OUTPUT_BUFFER_SIZE	equ	2000h
OUTPUT_BUFFER	equ	5360h-LATER3
OUTPUT_BUFFER_END	equ	7360h-LATER3
NAME_HASH_BYTES	equ	2000h
DATA_BUFFER_STEP	equ	1000h
DEF_HASH_TABLE	equ	329Ah-LATER3
DEMANGLED_NAME	equ	7421h-LATER3
else
FILE_ENTRY_SIZE	equ	0Eh
MESSAGE_NAME_1	equ	026h
MESSAGE_NAME_2	equ	076h
MESSAGE_NAME_3	equ	0C6h
DEBUG_RECORD	equ	0290h
INPUT_BUFFER	equ	0144Eh
INPUT_BUFFER_SIZE	equ	02000h
IMAGE_PAGE_SIZE	equ	02000h
IMAGE_PAGE_SHIFT	equ	0Dh
OUTPUT_BUFFER_SIZE	equ	02000h
OUTPUT_BUFFER	equ	05540h
OUTPUT_BUFFER_END	equ	07540h
NAME_HASH_BYTES	equ	02000h
DATA_BUFFER_STEP	equ	01000h
DEF_HASH_TABLE	equ	0347Ah
DEF_FILE_BUFFER	equ	0367Ah
DEF_TOKEN_TEXT	equ	03E7Ah
DEMANGLED_NAME	equ	07601h
FP_NAME_ENTRIES	equ	0460h
MESSAGE_LINE	equ	076C0h
endif
endif
endif
ifdef	IDE
ifdef	TC101
	include	TL3IDE.INC
else
	include	TLVARS.INC	; the same variables where the linker of the IDE has them
endif
else
ifdef	TLINKX
	include	TLXVARS.INC
else
ifdef	TC101
	include	TL3VARS.INC
else
TABLE_ALLOC_PTR	equ	0Ch	; Next free byte in TLINK's tables, advanced by ALLOC_NEAR_BYTES.
TABLE_ALLOC_LIMIT	equ	0Eh	; Highest offset ALLOC_NEAR_BYTES may use in the tables segment.
EXIT_CODE	equ	10h	; Exit code given to DOS at the end, set to 1 after errors.
MAP_FILE_WANTED	equ	11h	; Write a map file with its segment list; cleared by /x.
MAP_PUBLICS_WANTED	equ	12h	; List the publics in the map file, set by /m and /s.
MAP_DETAILED_SEGMENTS	equ	13h	; Write the detailed segment map, set by /s.
DEBUG_INFO_WANTED	equ	14h	; Debug information is to be written, from /v or a debug request in the file lists.
KEEP_DEBUG_RECORDS	equ	15h	; Process debug COMENT and LINNUM records this pass, copied from /v.
HONOR_DOSSEG	equ	16h	; Obey the DOSSEG comment class 9Eh; /D- clears it.
NEW_EXE_OUTPUT	equ	17h	; Output is a Windows new executable rather than a DOS image.
USE32_OFFSET_EXTRA	equ	18h	; 2 under /3 else 0, extra offset bytes.
USE32_DWORD_EXTRA	equ	1Ah	; 4 under /3 else 0, twice USE32_OFFSET_EXTRA.
HEAP_BANKS_STARTED	equ	1Ch	; Set to 1 once INIT_MEMORY started the heap, so SHUTDOWN frees EMS and extended memory.
RESPONSE_FILE_HANDLE	equ	1Eh	; Handle of the open TLINK.CFG or response file, FFFFh when reading the command line.
MAP_FILE_HANDLE	equ	20h	; Handle of the map file.
OUTPUT_FILE_HANDLE	equ	22h	; Handle of the output executable, FFFFh when none is open.
INPUT_FILE_HANDLE	equ	24h	; Handle of the object or library file being read, FFFFh when none.
END_OF_INPUT	equ	116h	; A semicolon ended the command, so GET_CHAR only returns commas.
LINE_CONTINUED	equ	117h	; A plus sign continues the field on the next line.
RESPONSE_CHAR_BUFFER	equ	118h	; One byte buffer for reading the response file a character at a time.
NAME_HAS_EXTENSION	equ	119h	; The current file name has a dot after its last backslash.
PUSHED_BACK_CHAR	equ	11Ah	; Character pushed back for GET_CHAR, FFh when empty.
IN_OVERLAY_PARENS	equ	11Bh	; An opening parenthesis followed /o, so names run to the closing one.
OUTPUT_IN_PROGRESS	equ	11Ch	; FFh while the output is being written, so CTRL_BREAK_HANDLER deletes it.
OUTPUT_EXT_DEFAULTED	equ	11Dh	; The output name got its default extension, so SET_OUTPUT_EXT may change it.
MAP_LINE_NUMBERS	equ	11Fh	; Put source line numbers in the map file, set by /l.
CASE_SENSITIVE	equ	120h	; Lower case is significant in symbols, set by /c.
INIT_ALL_SEGMENTS	equ	121h	; Initialize all segments in the image, set by /i.
WARN_DUPLICATE_SYMBOLS	equ	122h	; Warn about duplicate symbols in libraries, set by /d.
NO_DEFAULT_LIBRARIES	equ	123h	; Ignore default library records, set by /n.
FULL_DEBUG_OPTION	equ	124h	; Full symbolic debug information asked for with /v.
USE32_PROCESSING	equ	125h	; 32 bit processing enabled by /3.
PACK_CODE_SEGMENTS	equ	126h	; Pack code segments, from /P; only kept for Windows output.
CASE_SENSITIVE_EXPORTS	equ	127h	; Exports and imports are case sensitive, set by /C.
OUTPUT_PLATFORM	equ	128h	; Target from /T: 1 DOS, 2 Windows, 3 and 4 the o and p kinds.
OUTPUT_FILE_KIND	equ	129h	; Output kind: 1 COM, 2 EXE, 3 DLL.
NO_STACK_WARNING_OFF	equ	12Ah	; When 1, WRITE_EXE_HEADER skips the no stack warning.
OPTION_Z2	equ	12Dh	; Set by the undocumented /Z2 option: debug information as DH_VERSION 209h (not 300h), an extension written 14h bytes shorter, and COMENT class EEh records skipped.
DATA_SEGMENT_PTR	equ	132h	; Far pointer to the word DATA_SEGMENT in the core, FFFFh until set.
OBJ_FILE_LIST	equ	136h	; List of object file names from the first command field.
OUTPUT_NAME_LIST	equ	138h	; List holding the output file name.
MAP_NAME_LIST	equ	13Ah	; List holding the map file name.
LIBRARY_LIST	equ	13Ch	; List of library file names.
DEF_FILE_LIST	equ	13Eh	; List holding the module definition file name, 0 when none.
LIB_SEARCH_PATHS	equ	140h	; Library search paths given with /L.
PACK_CODE_LIMIT	equ	142h	; Size limit for packed code segments, /P=size, default 2000h.
NE_SEGMENT_ALIGNMENT	equ	144h	; New executable segment alignment from /A, default 200h.
CMDLINE_INDEX	equ	150h	; Index of the next command tail character GET_CHAR reads.
OUTPUT_NAME_KNOWN	equ	152h	; The output name field was read, so DELETE_OUTPUT may delete it.
FIELD_NAME_COUNT	equ	153h	; Number of names read in the current command field.
OVERLAY_TOKEN_PENDING	equ	154h	; Pending overlay marker from /o that NEXT_CMDLINE_CHAR still has to return.
DEBUG_TOKEN_PENDING	equ	156h	; Pending marker from /v+ or /v- that NEXT_CMDLINE_CHAR still has to return.
PREV_AFTER_SEPARATOR	equ	158h	; Previous value of AFTER_SEPARATOR, used to tell a dash option.
AFTER_SEPARATOR	equ	159h	; Last character was a separator; FFh at the start of a token.
SWITCH_CHAR	equ	15Ah	; DOS switch character from FIND_OPTION_CHAR.
FIELD_ALLOWS_OVERLAYS	equ	15Bh	; The current field takes /o and /v markers, for object and library fields.
CONFIG_FILE_STATE	equ	15Ch	; TLINK.CFG state: FFh not found yet (READ_FIELD looks for it again on each field), 1 being read, 0 done.
GRPDEF_FIRST_SEGMENT	equ	160h	; Set by GRPDEF so only its first segment updates LAST_NEEDED_SEGMENT.
INPUT_IS_LIBRARY	equ	161h	; The file being read is a library, set by LIBRARY_HEADER.
LAST_LEDATA_COMMUNAL	equ	162h	; Communal record (COMMUNAL_LIST_SEG, FIND_EXTERNAL_LINK_ENTRY) of the current module for the external named by the last LEDATA whose segment index is above 4000h, FFFFh none; FIXUPP adds to its CM_RELOC_COUNT when DATA_SEGMENT_ENTRY is FFFFh.
LAST_NEEDED_SEGMENT	equ	164h	; Highest segment index of the module that must be kept, used by MODEND to trim the segment table.
SEGDEF_COUNT	equ	166h	; Count of SEGDEF records seen in the current module.
DATA_SEGMENT_ENTRY	equ	168h	; Segment entry of the current LEDATA or LIDATA record, FFFFh when none.
DISP_EXTRA_BYTES	equ	16Ah	; Extra displacement bytes in a 32 bit fixup (twice the flag DATA_RECORD_32BIT).
PUBDEF_BASE_SEGMENT	equ	16Ch	; Base segment entry of the PUBDEF being read, FFFFh for none.
PUBLIC_OFFSET	equ	16Eh	; Offset of the public name being defined, low word.
PUBLIC_FLAGS	equ	172h	; Flags of the public names being defined (local, absolute base).
LAST_EXTERN_NAME	equ	174h	; Name entry of the most recent external, which a COMENT E0h gives a type.
LAST_SYMBOL	equ	176h	; Most recently made symbol entry, which a COMENT E1h gives a type.
DEBUG_SCOPE_DEPTH	equ	178h	; Nesting depth of debug scopes, raised by E5h and lowered by E7h records.
LAST_LINNUM_SEGMENT	equ	17Ah	; Segment index of the last line number record, FFFFh when none.
DEFAULT_LIB_SLOTS_LEFT	equ	17Ch	; How many more default library names a COMENT may add.
DEFAULT_LIB_NAMES_END	equ	17Eh	; End of the 200h byte buffer of default library names.
DEFAULT_LIB_NAMES_FREE	equ	180h	; Next free byte in the buffer of default library names.
CURRENT_DEBUG_SCOPE	equ	182h	; Debug scope entry of the open E5h record, FFFFh when not a scope index.
LAST_MODULE_ENTRY	equ	184h	; Newest module entry, the end of the module table.
CURRENT_MODULE_NUMBER	equ	186h	; Number of the module being read, put in front of module local names.
EXTERN_LIST_TAIL	equ	188h	; Last slot of the module's list of externals.
DEBUG_SEGMENT_BITMAP	equ	18Ah	; Bitmap of the current module's segment indexes that have debug information (LINNUM, COMENT E5h/EEh), 80h bytes.
PUBDEF_ALIAS_COUNT	equ	20Ah	; Byte counter used when a public matches the special name WEP_NAME.
HELD_DATA_SEGMENT	equ	210h	; Segment entry of the data record held before the last flush, FFFFh when none.
HELD_DATA_END	equ	212h	; End offset of the held data record.
HELD_DATA_LAST_BYTE	equ	214h	; Last byte of the held data record, for a far call split across records.
FIXUP_FLAGS	equ	215h	; Flag bits of the fixup being decoded.
BASE_FIXUP_SEGMENT	equ	216h	; Target segment of a base fixup in an overlay, FFFFh when none.
FIXUP_TARGET_NAME	equ	218h	; Name entry of the fixup's external target, FFFFh when none.
FIXUP_TARGET_SYMBOL	equ	21Ah	; Symbol entry of the fixup's external target, FFFFh when none.
FIXUP_DEFAULT_OFFSET	equ	21Ch	; Default target offset of the fixup, FFFFh when none.
FIXUP_LOCATION	equ	21Eh	; Address of the fixup location, low word, subtracted for self relative fixups.
RELOCATION_HANDLER	equ	222h	; Routine that records the fixup, ADD_RELOCATION or OVERLAY_ENTRY_AT.
FIXUP_LOCAT_WORD	equ	224h	; Locat word of the fixup being decoded, with its record offset.
MAP_LINNUM_SEGMENT	equ	226h	; Segment of the last line numbers written to the map.
PASS2_MODULE	equ	228h	; Module entry being processed in pass 2.
MODULE_NAME_ENTRY	equ	22Ah	; Name entry of the current module's THEADR name, for its debug scope.
E3_TYPE_2E_VALUE	equ	22Ch	; Value saved by a kind 2Eh type entry.
FRAME_GROUP_ENTRY	equ	22Eh	; First word of the frame group's name entry, compared with the target segment's.
E5_SCOPE_STATE	equ	230h	; Pass 2 state of the open E5h scope record, 1 or FFFFh.
TARGET_THREAD_METHOD	equ	232h	; Methods of the four target threads, one byte each.
TARGET_THREAD_INDEX	equ	236h	; Indexes of the four target threads, one word each.
FRAME_THREAD_METHOD	equ	23Eh	; Methods of the four frame threads, one byte each.
FRAME_THREAD_INDEX	equ	242h	; Indexes of the four frame threads, one word each.
FP_FIXUP_NAME	equ	24Ah	; Name entry of the fixup target when it is a floating-point fixup name, FIARQQ..FJCRQQ (FIND_FP_FIXUP_NAME); NE_FLOAT_OSFIXUP makes FIARQQ..FIWRQQ NE OS fixups.
LIBRARY_FILE_SIZE	equ	250h	; Size of the library file being read, low word.
NO_EXT_DICTIONARY	equ	254h	; Set by option /e or when no extended dictionary can be used.
LIBRARY_SAVED_POS	equ	255h	; File position to return to when the extended dictionary is not used, low word.
DICTIONARY_POS	equ	259h	; File position of the library's dictionary, low word.
DICTIONARY_SIZE	equ	25Dh	; Size in bytes of the library's dictionary blocks.
EXT_DICT_ALLOCATED	equ	25Fh	; 1 when the extended dictionary buffer (EXT_DICT_BUFFER) is allocated.
EXT_DICT_READ_SIZE	equ	260h	; Bytes read for the dictionary and extended dictionary together.
XDICT_EXTERN_TABLE	equ	262h	; Extended dictionary being read: start of its table of external names (READ_EXTENDED_DICTIONARY).
XDICT_LNAME_TABLE	equ	264h	; Extended dictionary being read: start of its table of segment and class names (hashed as LNAMES).
XDICT_MODULE_NAME	equ	266h	; Extended dictionary being read: the current module's counted name in it (copied to build the default segment names).
EXT_DICT_SIZE	equ	268h	; Size in bytes of the extended dictionary.
EXT_DICT_OFFSET	equ	280h	; Offset of the extended dictionary in its buffer, a far pointer with EXT_DICT_BUFFER.
EXT_DICT_BUFFER	equ	282h	; Segment of the buffer holding the dictionary and extended dictionary.
DEBUG_MOD_SYMBOL_INDEX	equ	2A4h	; First symbol index in the module's debug record at DEBUG_MODULE_REC.
DEBUG_MOD_SYMBOL_COUNT	equ	2A6h	; Symbol count in the module's debug record at DEBUG_MODULE_REC.
DEBUG_MOD_CORR_COUNT	equ	2AEh	; Last word of the module's debug record, its correlation count.
DEBUG_MODEXT_RECORD	equ	2B0h	; Module's 8 byte extension debug record, first word its first entry index.
NAME_CHAIN_TABLE	equ	2B8h	; Far pointer to the chained name lists searched after the hash table.
MODULE_NAME_BUFFER	equ	2BCh	; Counted module name made from the file name when THEADR gives a placeholder.
DEBUG_SYMBOLS_POS	equ	305h	; Image offset of the debug symbol table, low word.
DEBUG_SYMBOL_NEXT_POS	equ	309h	; Image offset where the next debug symbol is written, low word.
DEBUG_SCOPES_POS	equ	319h	; Image offset where the next 12 byte debug scope is written, low word.
DEBUG_TYPES_POS	equ	321h	; Image offset where the next debug type entry is written, low word.
DEBUG_TYPES_POS_HIGH	equ	323h	; High word of DEBUG_TYPES_POS, the file position where the next debug type entry is written.
DEBUG_NAMES_POS	equ	329h	; File position (low word) of the debug information's names pool.
DEBUG_SEGMENTS_POS	equ	32Dh	; File position (low word) of the debug segment table.
DEBUG_CLASSES_POS	equ	335h	; File position (low word) of the debug class table of 11-byte entries counted by DEBUG_CLASSES_COUNT.
DEBUG_SCOPE_CLASSES_POS	equ	341h	; File position (low word) of the 4-byte scope class entries, one for each scope.
NAME_ENTRY_BYTES	equ	359h	; Total bytes taken by the name entries added to the chained name lists (dword).
NAME_BLOCK_FILL	equ	35Dh	; Offset of the next free byte in the current name block.
NAME_BLOCK_HANDLE	equ	35Fh	; Points at the current name block's handle in the handle list.
NAME_BLOCK_LIMIT	equ	361h	; Current size limit of the name block, grown by 800h at a time from 7FDh.
NEW_NAME_COUNT	equ	363h	; Count of names added to the chained name lists by DEBUG_NAME_NUMBER.
CORRELATION_COUNT	equ	365h	; Count of the module's 8-byte line correlation entries in the buffer at CORRELATION_PTR.
LOCAL_SYMBOL_COUNT	equ	367h	; Count of the module's kept local symbols, sorted and written by WRITE_LOCAL_SYMBOLS.
NAME_CHAIN_HANDLE	equ	369h	; Handle of the block holding the previous link while walking a chained name list.
SCOPE_STACK_PTR	equ	36Bh	; Far pointer (offset word) to the stack of open 22-byte scope entries.
DEBUG_SEGMENTS_PTR	equ	36Fh	; Far pointer (offset word) to the debug segment table of 16-byte entries.
CORRELATION_PTR	equ	373h	; Far pointer (offset word) to the buffer of 8-byte line correlation entries.
CORRELATION_INDEX_PTR	equ	377h	; Far pointer (offset word) to the list of correlation entry offsets that gets sorted.
LOCAL_SYMBOLS_PTR	equ	37Bh	; Far pointer (offset word) to the local symbol buffer of 9-byte entries.
LOCAL_LIST_PTR	equ	37Fh	; Far pointer (offset word) to the list of local symbol offsets that gets sorted.
SCOPE_STACK_TOP	equ	383h	; Offset just past the innermost open scope entry, moved by 16h per scope.
CORRELATION_FILL	equ	385h	; Offset of the next free 8-byte entry in the correlation buffer.
CORRELATION_INDEX_FILL	equ	387h	; Offset of the next free word in the correlation offset list.
LOCAL_SYMBOLS_FILL	equ	389h	; Offset of the next free byte in the local symbol buffer.
LOCAL_LIST_FILL	equ	38Bh	; Offset of the next free word in the local symbol offset list.
MODULE_FIRST_SYMBOL	equ	38Dh	; Number of the module's first global debug symbol, or 0 before one is seen.
MODULE_TYPE_BASE	equ	38Fh	; Base added to the module's type indices of 18h and above.
SYMBOL_DEBUG_NAME	equ	391h	; Debug name number of the symbol WRITE_DEBUG_SYMBOL writes, from its name's NM_DEBUG_NAME (WRITE_DEBUG_NAME); 0 = DEBUG_SYMBOL_VALUE looks the name up (DEBUG_NAME_LOOKUP).
LINNUM_LAST_SEGMENT	equ	393h	; Segment index of the last LINNUM record, or FFFFh for none.
DEBUG_SEGMENT_RECORD	equ	395h	; Offset of the record found by FIND_DEBUG_SEGMENT in the debug segment table.
DEBUG_SEGMENT_BASE	equ	397h	; Offset in its frame (SG_OFFSET) of the segment FIND_DEBUG_SEGMENT found, added to scope and coverage offsets.
DEBUG_SEGMENTS_END	equ	399h	; Offset just past the last entry of the debug segment table.
CURRENT_SOURCE_FILE	equ	39Bh	; Number of the current source file entry (the 6-byte entry of WRITE_SOURCE_ENTRY), FFFFh for none.
MEMBER_LIST_INDEX	equ	39Dh	; Index where the current member list starts.
MODULE_SOURCE_BASE	equ	39Fh	; Source file count before this module, added to its source file indices.
MODULE_CLASS_BASE	equ	3A1h	; Base added to the module's class indices.
LAST_CLASS_INDEX	equ	3A3h	; Rebased class index of the last kind 2Eh type record.
LAST_CLASS_NAME	equ	3A5h	; Name number (DET_NAME) of the last kind 2Eh type record, which P2_COMENT_ED stores as the name of the next class entry (DEC_NAME).
HAS_SCOPE_CLASSES	equ	3A8h	; Nonzero when a class record appeared inside a scope, so scope class entries are written.
TYPE_MAP_LOW	equ	3AAh	; Segment of the type renumbering table for the lower range of type indices.
TYPE_MAP_HIGH	equ	3ACh	; Segment of the type renumbering table above 8000h entries, or FFFFh when unused.
TYPE_MAP_BASE	equ	3AEh	; First type index covered by the type renumbering tables.
DEBUG_SYMBOL_NUMBER	equ	3B0h	; Next debug symbol number given by ASSIGN_SYMBOL_NUMBER.
COVERAGE_BUFFER_PTR	equ	3B2h	; Far pointer (offset word) to the buffer of the module's EEh coverage records.
COVERAGE_INDEX_PTR	equ	3B6h	; Far pointer (offset word) to the sorted list of coverage record offsets.
COVERAGE_OFFSETS_POS	equ	3BAh	; File position (low word) where the next coverage offsets are written.
COVERAGE_SEGMENTS_POS	equ	3BEh	; File position (low word) of the per segment coverage table of words.
COVERAGE_OFFSET_INDEX	equ	3C4h	; Number of the next coverage offset, starting at 1, written for each segment.
MAX_COVERAGE_RECORDS	equ	3C6h	; Largest count of coverage records in any module, sizing the coverage buffers.
MAX_COVERAGE_OFFSETS	equ	3C8h	; Largest count of coverage offsets in any module.
COVERAGE_SEGMENT_COUNT	equ	3CAh	; Count of entries in the per segment coverage table, the debug segment count.
PASS_RECORD_TABLE	equ	3D0h	; The current pass's record handler table, PASS1_RECORDS or PASS2_RECORDS.
MODULE_ORIGIN	equ	3D2h	; Kind of the module being read: 0 not from a library (READ_MODULE), 1 a library module read outside a library phase, 2 a library module read in a library phase (LIBRARY_HEADER: LINK_PHASE 1 or 4; READ_MODULE pass 2: LINK_PHASE 4); with 2, pass 2 skips a module that is not linked (READ_MODULE, MODEND_NEXT_MODULE).
STACK_SEGMENT_FOUND	equ	3D3h	; Set to 1 when a stack segment was laid out, its paragraph kept in EXE_INITIAL_SS.
PASS_TWO_FLAG	equ	3D4h	; 0 during pass 1, 1 from the layout and pass 2 on.
LINK_PHASE	equ	3D5h	; Link phase: 0 and 1 pass 1 objects and libraries, 2 layout, 3 and 4 pass 2 objects and libraries.
TRIM_MODULE_SEGMENTS	equ	3D6h	; Set for a pass 1 library module when NO_EXT_DICTIONARY is set, so MODEND drops its extra segments.
DOSSEG_ORDER	equ	3D7h	; Set to 1 by a DOSSEG comment record (COMENT class 9Eh) to ask for DOS segment order.
NAME_NUMBER_COUNTER	equ	3D8h	; Last number given to a name the first time it is stored.
MODULE_ORDER_COUNTER	equ	3DAh	; Running link order number PROCESS_MODULE gives each module entry (MD_LINK_ORDER).
IMAGE_SIZE	equ	3DCh	; Low word of the program image size in bytes after the layout.
RECORD_END	equ	3E0h	; Address of the end of the current object record in the record buffer.
CURRENT_MODULE	equ	3E2h	; Module entry being read in pass 2.
DATA_RECORD_LENGTH	equ	3E4h	; Byte count of the held LEDATA or LIDATA data copied to RECORD_DATA_BUFFER.
RECORD_DATA_SEGMENT	equ	3E6h	; Segment entry of the held data record.
DATA_RECORD_OFFSET	equ	3E8h	; Low word of the held data record's offset in its frame.
DATA_RECORD_32BIT	equ	3ECh	; Nonzero when the held data record is the 32 bit form, copied from RECORD_IS_32BIT.
DATA_SEGMENT_FRAME	equ	3EEh	; Frame paragraph of the held data record's segment.
DATA_SEGMENT_OVERLAY	equ	3F0h	; Overlay number or frame high byte of the held data record's segment.
DATA_RECORD_KIND	equ	3F1h	; Kind of data record held: 0 LEDATA, 1 LIDATA, FFh none.
RELOC_FILE_POS	equ	3F2h	; Low word of the file position where the next EXE relocation is written.
START_MODULE	equ	3F6h	; Module entry whose MODEND gives the start address, or FFFFh.
NE_IMPORTED_NAMES_SIZE	equ	3F8h	; Byte size of the NE imported-names table (COLLECT_MODULE_TABLE's names plus the leading zero byte), 0 with no imports.
SEGMENT_ALIGN_MASK	equ	3FAh	; Segment alignment minus one, from the /A option or 0Fh.
DGROUP_ENTRY	equ	3FCh	; Entry DGROUP's name refers to, or FFFFh when DGROUP is not defined.
HEADER_PARAGRAPHS	equ	3FEh	; Size of the EXE header in paragraphs, added to frames to get file positions.
RELOC_ENTRY_SIZE	equ	400h	; Bytes written per relocation, 2 for DOS or 8 for NE.
RELOC_ENTRY_BUFFER	equ	402h	; Address of the buffer holding the relocation entry to write, OVERLAY_ENTRY_LOCATION or NE_RELOC_TYPE.
FIRST_OVERLAY_FRAME	equ	404h	; Frame entry (GROUP_TABLE_SEG) of the first overlay, set by ASSIGN_FRAMES; FFFFh with no overlays.
FIRST_OVERLAY_PARAGRAPH	equ	406h	; Paragraph of the first overlay (FIRST_OVERLAY_FRAME), from which the stub headers count each overlay's offset.
EXEINFO_SEGMENT	equ	408h	; Segment entry of the _EXEINFO_ segment made for the overlay manager tables.
SEGTABLE_PARAGRAPH	equ	40Ah	; Paragraph of the overlay manager's segment table, or FFFFh.
EXE_DATE_MONTH_DAY	equ	40Ch	; Month and day from DOS for __EXEDATE__.
EXE_DATE_YEAR	equ	40Eh	; Year from DOS for __EXEDATE__.
LINK_ERROR_FLAGS	equ	410h	; Error bits: 1 bad start address, 2 bad stack, 4 overflow or segment over 64K.
MODULE_COMENT_FLAGS	equ	411h	; Per module flags copied from MODULE_NEW_OMF_FLAG, bit 0 set by COMENT class A1h.
WANT_SEGMENT_TABLE	equ	414h	; 1 when the overlay manager needs its segment table filled in.
WANT_PROGRAM_NAME	equ	416h	; 1 when the overlay manager needs the program's file name written.
FBOV_HEADER_PARAGRAPH	equ	418h	; Paragraph where the FBOV overlay header goes, or FFFFh.
OVERLAY_OPTION_ON	equ	41Ah	; 1 while the overlay option is on, so segments of the noted classes are overlaid.
SKIPPED_RECORD_COUNT	equ	41Ch	; Number of records passed through LEAVE_REST_OF_RECORD.
RECORD_IS_32BIT	equ	41Eh	; Nonzero when the current record has 32 bit offsets.
FIXUP_TARGET_HIGH	equ	420h	; High word of the fixup target value being computed.
MESSAGE_IN_MODULE	equ	422h	; 1 when the next message should name the current module.
DGROUP_NAME	equ	424h	; Name entry of DGROUP.
BSS_NAME	equ	426h	; Name entry of the BSS class.
FAR_BSS_NAME	equ	428h	; Name entry of FAR_BSS.
COMDEF_NAME	equ	42Ah	; Name entry of _COMDEF_.
STACK_NAME	equ	42Ch	; Name entry of STACK.
BEGDATA_NAME	equ	42Eh	; Name entry of BEGDATA.
ENDCODE_NAME	equ	430h	; Name entry of ENDCODE.
DEBSYM_NAME	equ	432h	; Name entry of DEBSYM.
DEBTYP_NAME	equ	434h	; Name entry of DEBTYP.
GHOST_NAME	equ	436h	; Name entry of __GHOST__.
TEXT_NAME	equ	438h	; Name entry of _TEXT.
DOSSEG_TEXT_SEGMENT	equ	43Ah	; Segment entry of _TEXT class CODE made for DOSSEG order.
COMDEF_NAME_COUNTER	equ	43Ch	; Counter that makes the letters of each generated _COMDEF_ segment name.
NEAR_COMDEF_SEGMENT	equ	43Eh	; Segment entry of the _COMDEF_ segment in DGROUP for near communals, or FFFFh.
CODE_NAME	equ	44Ch	; Name entry of CODE.
OVERLAY_CLASS_NAME	equ	44Eh	; Name entry of the overlay class, entered as ???? and renamed by PREDEFINE_NAMES.
OVYDATA_NAME	equ	450h	; Name entry of @OVYDATA.
STUBSEG_NAME	equ	452h	; Name entry of STUBSEG.
EXEINFO_NAME	equ	454h	; Name entry of _EXEINFO_.
OVRINFO_NAME	equ	456h	; Name entry of OVRINFO.
SEGTABLE_SYMBOL	equ	458h	; Symbol entry of __SEGTABLE__ when it is found (OVERLAY_PUBLICS_FOUND 1).
SEGTABEND_SYMBOL	equ	45Ah	; Symbol entry of __SEGTABEND__ when it is found (OVERLAY_PUBLICS_FOUND 2).
EXENAME_SYMBOL	equ	45Ch	; Symbol entry of __EXENAME__ when it is found (OVERLAY_PUBLICS_FOUND 4).
EXEDATE_SYMBOL	equ	45Eh	; Symbol entry of __EXEDATE__ when it is found (OVERLAY_PUBLICS_FOUND 8).
WEP_NAME	equ	472h	; Name entry of WEP.
UNDERSCORE_WEP_NAME	equ	474h	; Name entry of __WEP.
OVRTRAP_FRAME	equ	476h	; Frame of __OVRTRAP__, or FFFFh when there is none.
OVRTRAP_OFFSET	equ	478h	; Offset of __OVRTRAP__, or FFFFh.
OVERLAY_PUBLICS_FOUND	equ	47Ah	; Bits for which of __SEGTABLE__, __SEGTABEND__, __EXENAME__, __EXEDATE__ exist.
OVERLAY_INT_INSTRUCTION	equ	47Ch	; INT instruction word for overlay stubs, CD 3Fh unless an option changes it.
DS_SEGMENT_SLOT	equ	47Eh	; Holds DS so IMAGE_PUT_BUFFER can treat a DS buffer as a one block list.
LINKER_CODE_SEGMENT	equ	480h	; TLINK's own code segment, saved by PERFORM_LINK next to DS (DS_SEGMENT_SLOT).
IMAGE_LAST_PAGE	equ	482h	; Highest page made of the output image, as page*2 (the image end is this *1000h plus IMAGE_LAST_PAGE_BYTES); FFFFh before any page is made.
IMAGE_LAST_PAGE_BYTES	equ	484h	; Bytes used in the last 2000h byte page of the output image.
OVERLAYS_PRESENT	equ	486h	; Set to 1 when an overlay segment is found, so overlay classes and __OvrPrepare are checked.
MAX_MODULE_SCOPES	equ	488h	; Largest count of COMENT E5h scope records in any one module, sizes a debug pool.
MAX_MODULE_CORRELATIONS	equ	48Ah	; Largest count of line number correlations in any one module, sizes a debug pool.
MAX_MODULE_LOCALS	equ	48Ch	; Largest count of locals in any one module, kept by E5_END from LOCAL_SYMBOL_COUNT.
SYMBOL_ENTRY_SIZE	equ	48Eh	; Size in bytes of one symbol entry in the symbol pool.
DEBUG_TYPES_TOTAL	equ	490h	; Running total of debug type entries counted from COMENT E3h records in pass 1.
MODULE_NESTING	equ	492h	; Zero between modules; THEADR decrements it and MODEND increments it.
CURRENT_LIBRARY_ENTRY	equ	494h	; Pointer to the 14 byte list entry of the library being processed, 0 when none.
RELOCATION_ITEM	equ	496h	; Offset word of the 4 byte EXE relocation item written to the relocation table.
EXE_HEADER	equ	49Ah	; Start of the EXE header written to the output, its MZ signature word.
EXE_LAST_PAGE_BYTES	equ	49Ch	; EXE header field: bytes in the last 512 byte page.
EXE_PAGE_COUNT	equ	49Eh	; EXE header field: file size in 512 byte pages.
EXE_RELOC_COUNT	equ	4A0h	; EXE header field: number of relocation items.
EXE_HEADER_PARAS	equ	4A2h	; EXE header field: header size in paragraphs.
EXE_MIN_ALLOC	equ	4A4h	; EXE header field: minimum extra paragraphs needed.
EXE_MAX_ALLOC	equ	4A6h	; EXE header field: maximum extra paragraphs, set to FFFFh.
EXE_INITIAL_SS	equ	4A8h	; EXE header field: initial stack segment.
EXE_INITIAL_SP	equ	4AAh	; EXE header field: initial stack pointer.
EXE_HEADER_CHECKSUM	equ	4ACh	; EXE header field: checksum, left at zero.
EXE_INITIAL_IP	equ	4AEh	; EXE header field: initial IP, the start address offset from MODEND.
EXE_INITIAL_CS	equ	4B0h	; EXE header field: initial CS, FFFFh while no start address is known.
EXE_RELOC_TABLE_OFFSET	equ	4B2h	; EXE header field: file offset of the relocation table, 3Eh.
EXE_OVERLAY_NUMBER	equ	4B4h	; EXE header field: overlay number, zero.
EXE_TLINK_MARKER	equ	4B6h	; Word 1 that TLINK puts after the standard EXE header fields.
EXE_TLINK_SIGNATURE	equ	4B8h	; TLINK signature bytes FBh 30h 'jr' in the EXE header.
DEBUG_NAMES_POOL_SIZE	equ	4DCh	; Debug header field: total size of the names pool, a doubleword.
DEBUG_NAMES_COUNT	equ	4E0h	; Debug header field: number of names, also the last name number given.
DEBUG_TYPES_COUNT	equ	4E2h	; Debug header field: number of types.
DEBUG_MEMBERS_COUNT	equ	4E4h	; Debug header field: number of member entries written.
DEBUG_SYMBOLS_COUNT	equ	4E6h	; Debug header field: number of symbols.
DEBUG_GLOBALS_COUNT	equ	4E8h	; Debug header field: number of global symbols.
DEBUG_MODULES_COUNT	equ	4EAh	; Debug header field: number of linked modules (with or without debug information): counted by SUM_DEBUG_COUNTS, cleared there, counted again in pass 2 by P2_NEW_MODULE.
DEBUG_SCOPES_COUNT	equ	4EEh	; Debug header field: number of scopes.
DEBUG_LINES_COUNT	equ	4F0h	; Debug header field: number of line numbers.
DEBUG_SOURCE_FILES_COUNT	equ	4F2h	; Debug header field: number of source file entries, numbering the 6 byte entries.
DEBUG_SEGMENTS_COUNT	equ	4F4h	; Debug header field: number of 16 byte debug segment entries.
DEBUG_CORRELATIONS_COUNT	equ	4F6h	; Debug header field: number of line correlation entries.
DEBUG_EXTENSION_SIZE	equ	506h	; Debug header field: size of the header extension after the 30h byte header.
DEBUG_CLASSES_COUNT	equ	508h	; Debug header extension: number of C++ class entries.
DEBUG_PARENTS_COUNT	equ	50Ah	; Debug header extension: number of class parent list words.
DEBUG_OVERLOADS_COUNT	equ	50Eh	; Debug header extension: number of overload entries.
DEBUG_MODEXT_COUNT	equ	512h	; Debug header extension (DH_MODULE_CLASSES_COUNT): number of the modules' 8 byte class records (DEBUG_MODEXT_RECORD), the module count when there are classes or overloads, else 0 (SUM_DEBUG_COUNTS).
DEBUG_COVERAGE_SIZE	equ	514h	; Debug header extension (DH_COVERAGE_SIZE): total of the COMENT EEh (coverage) sizes of all modules.
DEBUG_INFO_SIZE	equ	516h	; Size of the debug information after the header, a doubleword.
MODULE_NAME	equ	528h	; Current module record: its name; the record starts here and is copied to the module entry.
MODULE_SEGMENT_BASE	equ	52Ah	; Current module: base of its 10 byte segment entries for segment indexes.
MODULE_EXTERN_BASE	equ	52Ch	; Current module: base of its 2 byte external index table.
MODULE_GROUP_BASE	equ	52Eh	; Current module: base of its 4 byte group index table.
MODULE_DEBUG_SCOPE_BASE	equ	530h	; Current module: first of its 17 byte debug scope entries in DEBUG_SCOPE_TABLE_SEG.
MODULE_LIBRARY_PAGE	equ	534h	; Current module: its page number in the library, 0 for an object file.
MODULE_RELOC_COUNT	equ	536h	; Current module: segment relocations counted in its non overlay segments.
MODULE_DEBUG_KIND	equ	538h	; Current module: debug information kind, 2 for line numbers, 4 for Borland debug records.
MODULE_IMPORT_ENTRY	equ	539h	; Import entry made by the last IMPDEF of a COMENT A0h record.
MODULE_SEGMENT_COUNT	equ	53Bh	; Current module: number of its segments, for checking segment indexes.
MODULE_NEW_OMF_FLAG	equ	53Dh	; Current module: bit 0 set by a COMENT A1h, copied to MODULE_COMENT_FLAGS in pass 2.
MODULE_TYPE_COUNT	equ	540h	; Current module: number of debug types, added to the types base.
MODULE_LINE_COUNT	equ	54Ah	; Current module: number of line numbers from its LINNUM records.
MODULE_SOURCE_FILES	equ	54Ch	; Current module: number of source file entries opened for its line numbers.
MODULE_DEBUG_SEGMENTS	equ	54Eh	; Current module: count of segment indexes newly marked in DEBUG_SEGMENT_BITMAP.
MODULE_CORRELATIONS	equ	550h	; Current module: number of line correlations, counted at each segment change.
MODULE_CLASS_COUNT	equ	552h	; Current module: number of C++ classes from COMENT EDh.
MODULE_OVERLOAD_COUNT	equ	554h	; Current module: number of overload entries from COMENT EDh.
MODULE_COMPILE_FLAGS	equ	558h	; Current module: flag byte from COMENT EAh, bit 80h set by MODEND.
MODULE_COVERAGE_SIZE	equ	55Ah	; Current module: sizes summed from its COMENT EEh (coverage) records.
MODULE_COVERAGE_COUNT	equ	55Ch	; Current module: count of its COMENT EEh coverage records (the entries of COVERAGE_BUFFER_PTR, sorted at module end); the largest is kept in MAX_COVERAGE_RECORDS.
OVERLAY_ENTRY_LOCATION	equ	660h	; Place of the current overlay entry, DI plus DATA_RECORD_OFFSET, kept by OVERLAY_ENTRY_AT.
FBOV_DATA_SIZE	equ	666h	; Low word of the overlay data size in the FBOV header.
STUB_HEADER_INT3F	equ	670h	; First word of the 32 byte overlay stub header, the INT 3Fh opcode from OVERLAY_INT_INSTRUCTION.
STUB_OVERLAY_FILE_POS	equ	674h	; Dword in the stub header: the overlay's offset in bytes from the first overlay (FIRST_OVERLAY_PARAGRAPH); then its high word.
STUB_CODE_SIZE	equ	678h	; Size of the overlay's code in the stub header.
STUB_FIXUP_BYTES	equ	67Ah	; Bytes of relocations of the overlay, twice the relocation count, in the stub header.
STUB_ENTRY_COUNT	equ	67Ch	; Number of 5 byte stub entries following the stub header.
STUB_ENTRY_INT3F	equ	690h	; INT 3Fh opcode word of the 5 byte stub entry buffer.
STUB_ENTRY_OFFSET	equ	692h	; Offset of the public within the overlay in the stub entry buffer.
STUB_ENTRY_ZERO	equ	694h	; Last byte of the stub entry buffer, always zero.
SEGTABLE_ENT_FRAME	equ	695h	; Frame of the segment in the segment table entry buffer.
SEGTABLE_ENT_MAX_OFFSET	equ	697h	; End offset of the segment, its start nibble plus its size, in the segment table entry buffer.
SEGTABLE_ENT_FLAGS	equ	699h	; Flags of the segment table entry: 1 code or stub frame (kind 1, 2), 2 stub frame ending at 20h or later, 4 extra frame (kind FEh).
SEGTABLE_ENT_MIN_OFFSET	equ	69Bh	; Start offset of the segment in the segment table entry buffer.
NE_HEADER	equ	69Dh	; Start of the 40h byte new executable header, the NE signature.
NE_LINKER_VERSION	equ	69Fh	; Linker version byte of the NE header, set to 5.
NE_LINKER_REVISION	equ	6A0h	; Linker revision byte of the NE header, set to 0Ah.
NE_ENTRY_TABLE_OFFSET	equ	6A1h	; Offset of the entry table in the NE header.
NE_ENTRY_TABLE_LENGTH	equ	6A3h	; Length of the entry table in the NE header.
NE_FLAGS	equ	6A9h	; Program flags word of the NE header.
NE_AUTODATA_SEGMENT	equ	6ABh	; Number of the automatic data segment in the NE header.
NE_HEAP_SIZE	equ	6ADh	; Initial local heap size in the NE header.
NE_STACK_SIZE	equ	6AFh	; Stack size in the NE header.
START_IP	equ	6B1h	; Program start offset from MODEND, the NE header's initial IP.
START_CS	equ	6B3h	; Program start segment from MODEND, the NE header's initial CS.
INITIAL_SP	equ	6B5h	; Initial stack pointer, the NE header's SP word.
INITIAL_SS	equ	6B7h	; Initial stack segment, the NE header's SS word.
NE_SEGMENT_COUNT	equ	6B9h	; Number of output segments, counted as entries are numbered, the NE header's segment count.
NE_MODREF_COUNT	equ	6BBh	; Number of module references in the NE header.
NE_NONRES_NAMES_SIZE	equ	6BDh	; Size of the nonresident names table in the NE header.
NE_SEGMENT_TABLE_OFFSET	equ	6BFh	; Offset of the segment table in the NE header.
NE_RESOURCE_TABLE_OFFSET	equ	6C1h	; Offset of the resource table in the NE header.
NE_RESIDENT_NAMES_OFFSET	equ	6C3h	; Offset of the resident names table in the NE header.
NE_MODREF_TABLE_OFFSET	equ	6C5h	; Offset of the module reference table in the NE header.
NE_IMPORT_NAMES_OFFSET	equ	6C7h	; Offset of the imported names table in the NE header.
NE_NONRES_NAMES_OFFSET	equ	6C9h	; Low word of the nonresident names table's file offset in the NE header.
NE_MOVABLE_ENTRY_COUNT	equ	6CDh	; Number of movable entries in the NE header.
NE_ALIGNMENT_SHIFT	equ	6CFh	; Segment alignment shift from the A option, stored in the NE header.
NE_RESOURCE_SEG_COUNT	equ	6D1h	; Number of resource segments in the NE header, zero.
NE_TARGET_OS	equ	6D3h	; Target operating system byte of the NE header.
IMPORT_ENTRY_NAME	equ	6DDh	; Name of the entry in its module, first word of the 12 byte import record.
IMPORT_MODULE_NAME	equ	6DFh	; Name entry of the module an import comes from, or the export's name.
IMPORT_ORDINAL	equ	6E1h	; Ordinal of the import or export, zero when it is by name.
IMPORT_REFERENCED	equ	6E3h	; Word of the import record that becomes IMP_REFERENCED: cleared before NEW_IMPORT, FFFFh once the import is used.
IMPORT_SYMBOL	equ	6E5h	; Internal name entry of the import, whose symbol is marked imported.
NE_SEG_FILE_SECTOR	equ	6E9h	; File place in alignment units of the NE segment table entry being built.
NE_SEG_FILE_LENGTH	equ	6EBh	; Length in the file of the NE segment table entry being built.
NE_SEG_FLAGS	equ	6EDh	; Flags of the NE segment table entry being built.
NE_SEG_MIN_ALLOC	equ	6EFh	; Minimum allocation size of the NE segment table entry being built.
NE_RELOC_TYPE	equ	6F1h	; The 8-byte NE relocation record that WRITE_RELOCATION writes (NE_RELOC_TYPE..NE_RELOC_OFFSET). Its source type: 0 low byte, 2 segment, 3 far pointer, 5 offset (an OMF offset fixup, 1, becomes 5).
NE_RELOC_FLAGS	equ	6F2h	; Target kind of the NE relocation record: 0 internal reference, 1 import by ordinal, 2 import by name, 3 OS fixup; 4 added: additive.
NE_RELOC_LOCATION	equ	6F3h	; Offset of the fixup in its segment (DI plus DATA_RECORD_OFFSET) in the NE relocation record.
NE_RELOC_TARGET	equ	6F5h	; First target word of the NE relocation record: segment number (FFh: movable, through the entry table), module reference index of an import, or OS fixup number.
NE_RELOC_OFFSET	equ	6F7h	; Second target word of the NE relocation record: offset in the segment, entry ordinal, import ordinal or offset of the import's name.
NB02_SIGNATURE	equ	6F9h	; 16 bytes built by FINISH_DEBUG_HEADER for a new executable with debug information: 'NB02' and twelve bytes FFh.
NAME_POOL_TOP	equ	714h	; Next free offset in the first pool of the name list (NAME_POOL_SEGMENTS).
NAME_POOL_SEGMENTS	equ	716h	; Segments of the four name pools, eight bytes apart, picked by the low two bits of a name entry.
NAME_LIST_CURRENT_POOL	equ	718h	; Pool record the name list currently allocates from.
MODULE_POOLS	equ	732h	; Pool records of the module list, four of eight bytes each.
MODULE_POOL_TOP	equ	734h	; Next free offset in the first module pool, used as the current module handle.
MODULE_POOL_SEGMENTS	equ	736h	; Segments of the four module pools, eight bytes apart, picked by the low two bits of a module entry.
MODULE_LIST_CURRENT_POOL	equ	738h	; Pool record the module list currently allocates from.
MODULE_POOL1_FREE	equ	73Ch	; Free offset of the module table's second pool, starting at 1 so the low bits of a reference name the pool.
MODULE_POOL1_BASE	equ	740h	; Second module pool's link back to the module table's first pool record.
MODULE_POOL2_FREE	equ	744h	; Free offset of the module table's third pool, starting at 2.
MODULE_POOL2_BASE	equ	748h	; Third module pool's link back to the first pool record.
MODULE_POOL3_FREE	equ	74Ch	; Free offset of the module table's fourth pool, starting at 3.
MODULE_POOL3_BASE	equ	750h	; Fourth module pool's link back to the first pool record.
SYMBOL_POOL0_FREE	equ	754h	; Free offset of the symbol table's first pool, starting at 0.
SYMBOL_POOL_SEGS	equ	756h	; Segments of the four symbol pools, 8 bytes apart, indexed by a symbol reference's low two bits times 8.
SYMBOL_POOL_CURRENT	equ	758h	; The symbol pool record that MAKE_SYMBOL allocates from now, which moves on when a pool fills.
SYMBOL_POOL1_FREE	equ	75Ch	; Free offset of the symbol table's second pool, starting at 1.
SYMBOL_POOL1_BASE	equ	760h	; Second symbol pool's link back to the first pool record.
SYMBOL_POOL2_FREE	equ	764h	; Free offset of the symbol table's third pool, starting at 2.
SYMBOL_POOL2_BASE	equ	768h	; Third symbol pool's link back to the first pool record.
SYMBOL_POOL3_FREE	equ	76Ch	; Free offset of the symbol table's fourth pool, starting at 3.
SYMBOL_POOL3_BASE	equ	770h	; Fourth symbol pool's link back to the first pool record.
SEGDEF_TABLE_END	equ	774h	; End of the used part of the 10-byte segment definition table holding name, class, length and attributes.
SEGDEF_TABLE_SEG	equ	776h	; Segment of the segment definition table with name, class, length (+6) and attributes (+9).
SEGMENT_TABLE_END	equ	77Ch	; End of the used part of the 10-byte segment pool that ALLOCATE_SEGMENT fills, parallel to the definitions.
SEGMENT_TABLE_SEG	equ	77Eh	; Segment of the segment pool holding frame, address and the mark byte (+9).
EXTERN_TABLE_LIMIT	equ	782h	; Allocated size of the externals table, checked before appending.
EXTERN_TABLE_END	equ	784h	; End of the used part of the externals table of symbol references, one word per external index.
EXTERN_TABLE_SEG	equ	786h	; Segment of the externals table indexed from the module's first external.
LNAMES_TABLE_END	equ	78Ch	; End of the current module's LNAMES table, cleared at each THEADR.
LNAMES_TABLE_SEG	equ	78Eh	; Segment of the module's LNAMES table of name entries indexed by name index.
MODULE_GROUPS_END	equ	794h	; End of the used part of the GRPDEF table of the modules' groups.
MODULE_GROUPS_SEG	equ	796h	; Segment of the GRPDEF table indexed from the module's first group.
GROUP_TABLE_END	equ	79Ch	; End of the used part of the 14h-byte group and frame entry pool.
GROUP_TABLE_SEG	equ	79Eh	; Segment of the 14h-byte group and frame entry pool from ALLOC_GROUP_ENTRY.
COMMUNAL_LIST_LIMIT	equ	7A2h	; Allocated size of the 12-byte communal definition records.
COMMUNAL_LIST_END	equ	7A4h	; End of the used part of the communal definition records, cleared after ALLOCATE_COMMUNALS.
COMMUNAL_LIST_SEG	equ	7A6h	; Segment of the 12-byte per module records linked from a symbol's SY_COMMUNAL_LIST.
DEBUG_SCOPE_TABLE_END	equ	7ACh	; End of the used part of the 17-byte debug scope table.
DEBUG_SCOPE_TABLE_SEG	equ	7AEh	; Segment of the 17-byte debug scope table searched by FIND_DEBUG_SCOPE.
GROUP_END_TABLE_END	equ	7B4h	; End of the used part of the 4-byte name and value pair table.
GROUP_END_TABLE_SEG	equ	7B6h	; Segment of the 4-byte name and value pair table.
SORT_LIST_END	equ	7BCh	; End of the sort list (SORT_LIST_SEG) of 2-byte entries: segment entries during the layout, then the public symbol entries BUILD_PUBLIC_LIST puts there.
SORT_LIST_SEG	equ	7BEh	; Segment of the sort list (SORT_LIST_SEG): segment entries during the layout, then public symbol entries (BUILD_PUBLIC_LIST).
MODREF_TABLE_SIZE	equ	7C4h	; Size in bytes of the NE module reference table.
IMPORT_NAMES_END	equ	7CCh	; End of the used part of the 6-byte imported names table.
IMPORT_NAMES_SEG	equ	7CEh	; Segment of the 6-byte imported names table.
ENTRY_TABLE_SIZE	equ	7D4h	; Size in bytes of the NE entry table being built.
ENTRY_TABLE_SEG	equ	7D6h	; Segment of the NE entry table pool.
RESIDENT_NAMES_SIZE	equ	7DCh	; Size in bytes of the NE resident names table.
NONRESIDENT_NAMES_SIZE	equ	7E4h	; Size in bytes of the NE non resident names table.
PACK_SIZE_TABLE_END	equ	7ECh	; End of the 6-byte table of segment sizes kept when code packing /P is on.
PACK_SIZE_TABLE_SEG	equ	7EEh	; Segment of the 6-byte segment and size table used for code packing.
EXPORT_LIST_END	equ	7F4h	; End of the list of exports sorted by ordinal.
EXPORT_LIST_SEG	equ	7F6h	; Segment of the export list sorted by ordinal, FFFFh until its pool exists.
STUB_FILE_SIZE	equ	7FCh	; Size in bytes of the DOS stub program read from STUB.
STUB_BUFFER_SEG	equ	7FEh	; Segment of the buffer that holds the DOS stub program.
IMPORT_TABLE_END	equ	804h	; End of the used part of the 12-byte import record pool.
IMPORT_TABLE_SEG	equ	806h	; Segment of the 12-byte import record pool.
IMPORT_REF_POOL_SEGS	equ	80Eh	; Segments of the four pools of import references from fixups, 8 bytes apart.
IMPORT_REF_POOL_CURRENT	equ	810h	; The import reference pool record allocated from now.
NAME_WORD_TABLE_END	equ	82Ch	; End of the used part of the word table that ADD_UNIQUE_WORD and NOTE_NAME fill.
NAME_WORD_TABLE_SEG	equ	82Eh	; Segment of the word table of noted names.
IMAGE_PAGE_SEGS	equ	832h	; Heap handles of the 8 KB pages of the output image (any output kind), indexed by page*2: the page's segment when in memory, below 1000h when discarded (inferred), FFFFh never made.
OVERLAYS_ENABLED	equ	0C32h	; Bit 0 set by the /o option to turn on overlays.
COM_ENTRY_OFFSET	equ	0C33h	; Start offset from MODEND that COM file offsets are reduced by.
EDATA_SEGMENT	equ	0C35h	; Segment entry whose start gives _edata, the first of class BSS, or FFFFh.
END_SEGMENT	equ	0C37h	; Segment entry whose start gives _end, the first of class STACK, or FFFFh.
STACK_SEGMENT	equ	0C39h	; The first stack segment entry found, or FFFFh.
GROUP_OVER_64K_REPORTED	equ	0C3Bh	; Set to 1 once the group over 64K error has been given.
SEGMENT_OVER_64K_REPORTED	equ	0C3Dh	; Once flag tested before the segment over 64K error.
COMMON_OVER_64K_REPORTED	equ	0C3Fh	; Set to 1 once the common over 64K error has been given.
DOSSEG_PADDED_SEGMENT	equ	0C41h	; Segment entry with the name _TEXT and the class CODE, given 10h bytes in front under DOSSEG.
STACK_END_LOW	equ	0C43h	; Low word of the stack segment's end, used as the initial SP.
STACK_END_HIGH	equ	0C45h	; High word of the stack segment's end.
PASS1_RELOCATION_COUNT	equ	0C47h	; Copy of the relocation count EXE_RELOC_COUNT taken after PROCESS_MODULES.
LAST_SEGMENT_ENTRY	equ	0C49h	; The segment entry ALLOCATE_SEGMENT made last.
FAR_CALL_CARRY_BYTES	equ	0C4Ch	; Byte count carried into the next data record when a far call at the buffer start is rewritten.
DATA_BUFFER_OPCODE	equ	0C4Dh	; Byte just before the record data buffer, so [di+DATA_BUFFER_OPCODE] is the opcode before a fixup at DI.
RECORD_DATA_BUFFER	equ	0C4Eh	; Buffer holding the data or fixup bytes of the current LEDATA, LIDATA or FIXUPP record.
HASH_NAME_SEGMENT	equ	3450h	; Segment of the counted name that LOOKUP_COUNTED_NAME copies and hashes.
HASH_BUCKET	equ	3452h	; Bucket offset of the last hashed name in the hash table at DEF_HASH_TABLE.
IMAGE_SOURCE_PTR	equ	3454h	; Far pointer to the word holding the segment of the bytes being copied into the output image.
INPUT_BUFFER_END	equ	3458h	; End of the valid bytes in the input record buffer.
FILE_CACHING_ENABLED	equ	345Ah	; Nonzero while input files are kept open in the file table; cleared when a handle must be freed.
CURRENT_IMAGE_PAGE	equ	345Ch	; Index * 2 of the output image page LOCATE_IMAGE_BYTE last resolved.
IMAGE_HIGH_PAGE	equ	345Eh	; Highest output image page written so far.
IMAGE_HIGH_OFFSET	equ	3460h	; Highest offset written in the highest output image page.
LIBRARY_PAGE_SIZE	equ	3462h	; Page size of the current library from its header record.
LIBRARY_DICT_POS	equ	3464h	; File position of the current library's dictionary, low word.
BUFFER_FILE_POS	equ	3468h	; File position of the start of the input buffer, low word.
FILE_READ_POS	equ	346Ch	; File position of the next read from the input file, low word.
FILE_LIST_TAIL	equ	3470h	; Last entry of the input file lists, where files named in comment records are appended.
FILE_COUNT	equ	3472h	; Number of object and library files in the file table.
FILE_TABLE	equ	3474h	; File table with one 0Eh byte entry per object or library file.
HASH_LOOKUP_MODE	equ	3476h	; LOOKUP_COUNTED_NAME mode; 2 means look up only and never add a missing name.
OVERLAYS_IGNORED_WARNED	equ	3477h	; 1 once FILE_LIST_OPTION has warned "Overlays ignored in new executable images".
FILE_NO_DEBUG	equ	3478h	; Flag byte of the current file entry; nonzero skips its debug comments and line numbers.
HASH_NAME_BUFFER	equ	547Ah	; Counted name that LOOKUP_COUNTED_NAME copies (upper-cased unless /c) and hashes, 64 bytes.
INPUT_FILE_NAME	equ	54BBh	; Path of the input file being opened, checked for a C0 startup module name.
OUTPUT_POINTER	equ	7641h	; Next free byte in the map and console output buffer.
LAST_NAME_LENGTH	equ	7643h	; Length of the last string or name written, for column alignment.
CONSOLE_COPY_FLAG	equ	7645h	; When 1, output is also copied to the console.
NE_PROGRAM_FLAGS	equ	7650h	; Flags word of the NE header such as single or multiple data and library.
NE_HEADER_OFFSET	equ	7652h	; File offset of the new executable header after the stub, rounded to 16.
STUB_IMAGE_SIZE	equ	7654h	; Size of the DOS stub program image before rounding.
DEF_RECORD_POOL_SEG	equ	7664h	; Segment of the pool for the .DEF file's export, import and segment records.
DEF_NAME_POOL_SEG	equ	766Ch	; Segment of the pool for the .DEF file's names.
NEW_EXPORT_NAME	equ	7672h	; Entry name of the export being parsed.
NEW_EXPORT_INTERNAL	equ	7674h	; Internal name of the export being parsed, defaulting to its entry name.
NEW_EXPORT_ORDINAL	equ	7676h	; Ordinal given after @ for the export being parsed.
NEW_EXPORT_FLAGS	equ	7678h	; Option bits of the export being parsed: resident name, no data, parameter words, ordinal.
NEW_EXPORT_PARAM_WORDS	equ	7679h	; Parameter word count of the export being parsed.
IMPORT_INTERNAL_NAME	equ	767Ch	; Internal name of the import being parsed, defaulting to its entry name.
DEF_IMPORT_MODULE	equ	767Eh	; Module name of the import being parsed.
DEF_IMPORT_ENTRY	equ	7680h	; Entry name of the import being parsed.
DEF_IMPORT_ORDINAL	equ	7682h	; Entry ordinal of the import being parsed.
DEF_FILE_HANDLE	equ	7684h	; DOS handle of the open .DEF file.
DEF_BUFFER_POS	equ	7686h	; Current read position in the .DEF file buffer.
DEF_BUFFER_END	equ	7688h	; End of the valid bytes in the .DEF file buffer.
DEF_MODULE_KIND	equ	768Ah	; Which statement named the module while the .DEF file is read: 0 none, 1 LIBRARY, 2 NAME; DEF_END_OF_FILE then subtracts 1 (0 library or none, 1 application) and DEF_FILL_DEFAULTS makes 0 into 1 unless the output is a DLL.
PROTMODE_FLAG	equ	768Bh	; Set to 1 by PROTMODE and 0 by REALMODE.
DEF_NAME_ENTRY	equ	768Ch	; Name entry of the module name for the resident names table.
CODE_ATTRIBUTES	equ	768Eh	; Default code segment attributes from the CODE statement.
DATA_ATTRIBUTES	equ	7692h	; Default data segment attributes from the DATA statement.
DATA_ATTRIBUTES_GIVEN	equ	7694h	; Mask of the attribute groups the DATA statement set explicitly.
DEF_HEAP_SIZE	equ	7696h	; Heap size from the HEAPSIZE statement.
DEF_STACK_SIZE	equ	7698h	; Stack size from the STACKSIZE statement.
STUB_FILE_NAME	equ	769Ah	; File name of the DOS stub from the STUB statement.
DESCRIPTION_ENTRY	equ	769Ch	; Name entry of the DESCRIPTION string for the nonresident names table.
DEF_SEGMENT_LIST	equ	769Eh	; Head of the list of SEGMENTS statement entries.
EXPORT_LIST	equ	76A0h	; Head of the list of export records.
IMPORT_LIST	equ	76A2h	; Head of the list of import records.
EXPORT_COUNT	equ	76A4h	; Number of exports.
UNNUMBERED_EXPORT_COUNT	equ	76A6h	; Number of exports given no ordinal.
FILE_MODULE_NAME	equ	76A8h	; Name entry built from the output file name, cached for the default module name.
DEF_TARGET_OS	equ	76AAh	; Target operating system for the NE header: the EXETYPE keyword's value (1 OS/2, 2 Windows, 3 DOS 4), 1 without EXETYPE; without a .DEF file 2 for a Windows link, else 1 (DEF_FILL_DEFAULTS). FIND_EXETYPE_OS returns it.
DEF_SEGMENT_LIST_TAIL	equ	76ABh	; Last entry of the SEGMENTS list.
EXPORT_LIST_TAIL	equ	76ADh	; Last record of the export list.
IMPORT_LIST_TAIL	equ	76AFh	; Last record of the import list.
DEF_ERROR_SP	equ	76B1h	; Stack pointer saved by READ_DEF_FILE for leaving on a syntax error.
DEF_LINE_NUMBER	equ	76B3h	; Current line number in the .DEF file for error messages.

; Fixed layouts outside TLINK's tables: the PSP, the find-first DTA, the MZ (DOS EXE) header of
; a stub program (WRITE_NE_STUB edits it in its buffer), and the first word of DGROUP.
PSP_MEMORY_TOP	equ	2	; PSP: the segment just past the memory DOS gave the program (STARTUP)
PSP_ENVIRONMENT	equ	2Ch	; PSP: the segment of the environment (STARTUP)
PSP_COMMAND_TAIL	equ	80h	; PSP: the command tail, a count byte then the text (GET_CHAR)
DTA_FILE_SIZE	equ	1Ah	; find-first DTA: the file's size, a doubleword (FILE_SIZE)
MZ_RELOC_COUNT	equ	6	; MZ header: number of relocation entries
MZ_MIN_ALLOC	equ	0Ah	; MZ header: paragraphs needed beyond the image (WRITE_NE_STUB clears it for a stub file named by STUB; the built-in stub keeps 0Fh)
endif
endif
endif
MZ_RELOC_TABLE	equ	18h	; MZ header: offset of the relocation table (40h in a new executable's stub)
MZ_NEW_HEADER	equ	3Ch	; MZ header: file offset of the new executable header, a doubleword
ifdef	IDE
DGROUP_ENV_SEGMENT	equ	14h	; DGROUP:14h, the segment of the environment
else
DGROUP_ENV_SEGMENT	equ	DGROUP:ACTIVE_HEAP	; DGROUP:0, the first word of ACTIVE_HEAP (data/HEAPHEAD.ASM): STARTUP keeps the environment segment there, FIND_PROGRAM_PATH and FETCH_STUB_EXE's PATH= search read it
endif
