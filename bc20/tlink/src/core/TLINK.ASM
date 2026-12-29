; /* target: ovr323 */ /* place: CODE0 ovr323:0000 */ /* opts: /ml /m2 /dIDE */ (for BC.EXE: bc20/bc/tools/ideasm.py)
; TLINK.ASM: the core of Turbo Link 4.0 (Borland C++ 2.0's TLINK.EXE), 0000h..BF90h of
; the image: everything but the C++ name demangler (UNMANGLE.C), the run-time routines and
; the far-memory heap (heap/).  Hand-written 286 assembler.
;
; Two other programs have the same core, and this file is the source of all three:
;   TLINKX.OVY, the linker in protected mode: IFDEF TLINKX (../../../xloader/src/ovy/tlinkx/TLINKX.ASM includes this file);
;   the linker inside the IDE, BC.EXE: IFDEF IDE (/dIDE; a segment of its own, with IDELINK.INC and other places for the variables).
; Lines that only they have give their address there: ;=nnnnn in TLINKX.OVY, ;+nnnn in the segment of BC.EXE.
;
; Recovered from TLINK.EXE: TASM 2.51 assembles this file to the original bytes (tools/
; asmcheck.py checks it line by line, tools/build.py links the whole program).  It began as
; a generated draft; labels still named Lnnnnn are the address of the line, and ;@nnnnn
; gives each line's address in the image.  Named routines have a comment above them.
;
; Data: DS is TLINK's tables (TLBSS, 7AC0h bytes, see DATA_SEGMENT; their variables are the
; equates below), set up by STARTUP and cleared by CLEAR_TABLES; TLDATA holds the messages (MESSAGE_TEXT) and constant tables.
; Names, segments, modules and the like live in the far heap (POOL_INIT and friends) and are
; reached through handles; their records are the STRUCs after the equates, and the stack
; frames of the routines that use BP are named there too ([bp+NAME]).
;
; The flow: start -> STARTUP, CHECK_MEMORY, CLEAR_TABLES, RUN (banner, GET_OPTIONS,
; INIT_MEMORY, LINK), CLOSE_FILES, SHUTDOWN, exit with the code in [EXIT_CODE].  LINK reads every
; object module twice: pass 1 (PASS1_RECORDS) collects names, segments and groups, the
; layout is fixed, pass 2 (PASS2_RECORDS) writes the data with its fixups applied
; (FIXUP_LOCATIONS).  Records are read in the dispatcher at 059CAh; COMENT records go on
; to the class tables (PASS1_COMENT_CLASSES, PASS2_COMENT_CLASSES).  A Windows or OS/2
; link reads a module definition file (.DEF) with the lexer at 0A85Ah (DEF_CHAR_CLASSES,
; DEF_CLASS_HANDLERS) and the section table DEF_SECTIONS.
;
; Output (the map file, and the console for the banner and messages) goes through a 2000h
; byte buffer at 5540h: PUT_CHAR, PUT_INLINE (the counted string after the call), PUT_HEX_*,
; PUT_DECIMAL, PUT_SYMBOL_NAME (C++ names demangled), FLUSH_OUTPUT.  Messages go through
; FATAL, ERROR and WARNING with a message number and arguments.

ifdef	TLINKX
	.286p
else
	.286
endif
	locals
; Message numbers: FATAL, ERROR and WARNING take one of these (their texts are in TLDATA).
M_INTERNAL_UNDEFINED	equ	0	; Internal undefined error
M_CANT_OPEN_FILE	equ	1	; Unable to open file '%s'
M_WRITE_FAILED	equ	2	; Write failed, disk full?
M_OUT_OF_MEMORY	equ	3	; Out of memory
M_DOS_ERROR	equ	4	; DOS error, ax = %d
M_BAD_OBJECT_FILE	equ	5	; Bad object file %s
M_BAD_SEGMENT_DEF	equ	6	; Invalid segment definition
M_BAD_GROUP_DEF	equ	7	; Illegal group definition: %s
M_TABLE_LIMIT	equ	8	; Table limit exceeded
M_GROUP_OVER_64K	equ	9	; Group %s exceeds 64K
M_SEGMENT_OVER_64K	equ	10	; Segment %s exceeds 64K
M_BAD_STACK_OFFSET	equ	11	; Invalid initial stack offset
M_BAD_PARAM_VERSION	equ	12	; Bad version number in parameter block
M_DEF_SYNTAX	equ	13	; %s (%d) : Syntax error
M_DEF_READ_ERROR	equ	14	; %s (%d) : File read error
M_DEF_NO_INTERNAL_NAME	equ	15	; %s (%d) : Missing internal name
M_DEF_BAD_ATTRIBUTE	equ	16	; %s (%d) : Incompatible attribute
M_ALIGNMENT_TOO_SMALL	equ	17	; Segment alignment factor too small
M_SEGMENT_TABLE_SIZE	equ	18	; Segment too large for segment table
M_COM_STACK_SEGMENT	equ	19	; Cannot generate COM file : stack segment present
M_COM_OVER_64K	equ	20	; Cannot generate COM file : program exceeds 64K
M_COM_BAD_ENTRY	equ	21	; Cannot generate COM file : invalid initial entry point address
M_COM_RELOCATIONS	equ	22	; Cannot generate COM file : segment-relocatable items present
M_COM_DATA_BELOW_IP	equ	23	; Cannot generate COM file : data below initial CS:IP defined
M_RELOC_OFFSET_OVERFLOW	equ	24	; Relocation offset overflow
M_NOT_ENOUGH_MEMORY	equ	25	; Not enough memory
M_UNKNOWN_OPTION	equ	26	; Unknown option
M_BAD_PARAM_CHAR	equ	27	; Bad character in parameters
M_RELOC_TABLE_OVERFLOW	equ	28	; Relocation table overflow
M_RECORD_32BIT	equ	29	; 32-bit record encountered
M_INTERNAL_ERROR	equ	30	; Internal linker error %d
M_DEBUG_OVERFLOW	equ	31	; Debugging information overflow; try fewer modules with debug info
M_NE_SEGMENT_LIMIT	equ	32	; Limit of 254 segments for new executable file exceeded
M_STUB_OVER_64K	equ	33	; Stub program exceeds 64K
M_RELOC_OVER_1MEG	equ	34	; Relocation item exceeds 1Meg DOS limit
M_FIXUP_OVERFLOW	equ	35	; Fixup overflow at %s, target = %s
M_DUPLICATE	equ	36	; %s is duplicated
M_DUPLICATE_IN_MODULE	equ	37	; %s defined in module %s is duplicated
M_UNDEFINED_SYMBOL	equ	38	; Undefined symbol %s
M_ENTRY_IN_OVERLAY	equ	39	; Program entry point may not reside in an overlay
M_TOO_MANY_MESSAGES	equ	40	; Too many error or warning messages
M_BAD_ENTRY_OFFSET	equ	41	; Invalid entry point offset
M_COMMON_OVER_64K	equ	42	; Common segment exceeds 64K
M_BAD_PACK_SIZE	equ	43	; Invalid size specified for segment packing
M_AUTO_DATA_OVER_64K	equ	44	; Automatic data segment exceeds 64K
M_BAD_ALIGN_SIZE	equ	45	; Invalid size specified for segment alignment
M_VIRDEF_IMPORT	equ	46	; Imported references from VIRDEFs not supported
M_USER_BREAK	equ	47	; User Break
M_W_DUPLICATE	equ	48	; %s is duplicated
M_W_DUPLICATE_IN_MODULE	equ	49	; %s defined in module %s is duplicated
M_NO_STACK	equ	50	; No stack
M_CONFLICTS_WITH_MODULE	equ	51	; %s conflicts with module %s
M_NO_STUB_FOR_FIXUP	equ	52	; No stub for fixup at %s:%s
M_SEGMENT_IN_TWO_GROUPS	equ	53	; Segment %s is in two groups: %s
M_GROUPS_OVERLAP	equ	54	; Group %s overlaps group %s
M_NO_OVERLAY_MANAGER	equ	55	; Overlays generated and no overlay manager included
M_NO_AUTO_DATA	equ	56	; No automatic data segment
M_REAL_MODE_ENTRY	equ	57	; Invalid entry at %x:%x; application may not work in real mode
M_EXPORT_NOT_PUBLIC	equ	58	; Attempt to export non-public symbol %s
M_NO_START_ADDRESS	equ	59	; No program starting address defined
M_OVERLAYS_IGNORED	equ	60	; Overlays ignored in new executable images
M_DUPLICATE_ORDINAL	equ	61	; Duplicate ordinal (%d) in exports
M_DEF_DUP_EXPORT_EXTERNAL	equ	62	; %s (%d) : Duplicate external name in exports
M_DEF_DUP_EXPORT_INTERNAL	equ	63	; %s (%d) : Duplicate internal name in exports
M_DEF_DUP_IMPORT_INTERNAL	equ	64	; %s (%d) : Duplicate internal name in imports
M_COM_DEBUG_IGNORED	equ	65	; Debug info switch ignored for COM files
M_NO_DEF_FILE	equ	66	; No module definition file specified: using defaults

; TLINK's tables: the variables of the segment DS points at (TLBSS, 7AC0h bytes, cleared by
; CLEAR_TABLES), by offset; code that reaches them through ES uses the same names.
ifdef	TLINKX
TLBSS_SIZE	equ	0B8C0h
else
TLBSS_SIZE	equ	7AC0h	; size of TLINK's tables; core/TLDATA.ASM reserves the same 7AC0h bytes (B117E_START)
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
FILE_ENTRY_SIZE	equ	0Ah	; size of an entry of the table of open files (ALLOC_FILE_TABLE has 20h)
MESSAGE_NAME_1	equ	028h	; text for a message: 50h bytes
MESSAGE_NAME_2	equ	078h	; text for a message: 50h bytes
MESSAGE_NAME_3	equ	0C8h	; text for a message
DEBUG_RECORD	equ	0240h	; the debug record being built, one of several kinds
INPUT_BUFFER	equ	013FAh	; the buffer of the file being read
INPUT_BUFFER_SIZE	equ	01000h	; the bytes REFILL_INPUT reads at a time
IMAGE_PAGE_SIZE	equ	01000h	; a page of the image that is kept in memory
IMAGE_PAGE_SHIFT	equ	0Ch	; its logarithm
OUTPUT_BUFFER_SIZE	equ	0800h	; the bytes FLUSH_OUTPUT writes at a time
OUTPUT_BUFFER	equ	03544h	; the text of the map file
OUTPUT_BUFFER_END	equ	03D44h
NAME_HASH_BYTES	equ	01000h	; the hash table of the names, a word for each value
DATA_BUFFER_STEP	equ	0800h	; GROW_DATA_BUFFER makes the buffer larger by this
DEF_HASH_TABLE	equ	02428h	; the hash table of the .DEF file reader: 200h bytes
DEF_FILE_BUFFER	equ	02628h	; the text of the .DEF file: 800h bytes
DEF_TOKEN_TEXT	equ	02E28h	; the word or number read last: its length and 7Fh bytes
DEMANGLED_NAME	equ	03E05h	; DEMANGLE_NAME puts the name here
FP_NAME_ENTRIES	equ	040Eh	; the entries of FIARQQ, FISRQQ, FICRQQ, FIERQQ, FIDRQQ, FIWRQQ, FJARQQ, FJSRQQ and FJCRQQ, a word each
MESSAGE_LINE	equ	03ED0h	; REPORT makes the message here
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
ifdef	IDE
	include	TLVARS.INC	; the same variables where the linker of the IDE has them
else
ifdef	TLINKX
	include	TLXVARS.INC
else
TABLE_ALLOC_PTR	equ	0Ch	; Next free byte in TLINK's tables, advanced by TABLE_ALLOC.
TABLE_ALLOC_LIMIT	equ	0Eh	; Highest offset TABLE_ALLOC may use in the tables segment.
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
OUTPUT_EXT_DEFAULTED	equ	11Dh	; The output name got its default extension, so SET_OUTPUT_EXTENSION may change it.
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
SWITCH_CHAR	equ	15Ah	; DOS switch character from GET_SWITCH_CHAR.
FIELD_ALLOWS_OVERLAYS	equ	15Bh	; The current field takes /o and /v markers, for object and library fields.
CONFIG_FILE_STATE	equ	15Ch	; TLINK.CFG state: FFh not found yet (READ_FIELD looks for it again on each field), 1 being read, 0 done.
GRPDEF_FIRST_SEGMENT	equ	160h	; Set by P1_GRPDEF so only its first segment updates 164h.
INPUT_IS_LIBRARY	equ	161h	; The file being read is a library, set by LIBRARY_HEADER.
LAST_LEDATA_SEGMENT	equ	162h	; Communal record (COMMUNAL_LIST_SEG, FIND_EXTERNAL_LINK) of the current module for the external named by the last LEDATA whose segment index is above 4000h, FFFFh none; FIXUPP adds to its CM_RELOC_COUNT when DATA_SEGMENT_ENTRY is FFFFh.
LAST_NEEDED_SEGMENT	equ	164h	; Highest segment index of the module that must be kept, used by MODEND to trim the segment table.
SEGDEF_COUNT	equ	166h	; Count of SEGDEF records seen in the current module.
DATA_SEGMENT_ENTRY	equ	168h	; Segment entry of the current LEDATA or LIDATA record, FFFFh when none.
DISP_EXTRA_BYTES	equ	16Ah	; Extra displacement bytes in a 32 bit fixup (twice the flag at 3ECh).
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
PUBDEF_ALIAS_COUNT	equ	20Ah	; Byte counter used when a public matches the special name at 472h.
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
OVERLAY_FIXUP_TARGET	equ	24Ah	; Name entry of the fixup target when it is a floating-point fixup name, FIARQQ..FJCRQQ (FIND_FP_FIXUP_NAME); NE_FLOAT_OSFIXUP makes FIARQQ..FIWRQQ NE OS fixups.
LIBRARY_FILE_SIZE	equ	250h	; Size of the library file being read, low word.
NO_EXT_DICTIONARY	equ	254h	; Set by option /e or when no extended dictionary can be used.
LIBRARY_SAVED_POS	equ	255h	; File position to return to when the extended dictionary is not used, low word.
DICTIONARY_POS	equ	259h	; File position of the library's dictionary, low word.
DICTIONARY_SIZE	equ	25Dh	; Size in bytes of the library's dictionary blocks.
EXT_DICT_ALLOCATED	equ	25Fh	; 1 when the extended dictionary buffer at 282h is allocated.
EXT_DICT_READ_SIZE	equ	260h	; Bytes read for the dictionary and extended dictionary together.
XDICT_EXTERN_TABLE	equ	262h	; Extended dictionary being read: start of its table of external names (READ_EXTENDED_DICTIONARY).
XDICT_LNAME_TABLE	equ	264h	; Extended dictionary being read: start of its table of segment and class names (hashed as LNAMES).
XDICT_MODULE_NAME	equ	266h	; Extended dictionary being read: the current module's counted name in it (@045CA; copied to 273h to build default segment names, @046F7).
EXT_DICT_SIZE	equ	268h	; Size in bytes of the extended dictionary.
EXT_DICT_OFFSET	equ	280h	; Offset of the extended dictionary in its buffer, a far pointer with 282h.
EXT_DICT_BUFFER	equ	282h	; Segment of the buffer holding the dictionary and extended dictionary.
DEBUG_MOD_SYMBOL_INDEX	equ	2A4h	; First symbol index in the module's debug record at 2A0h.
DEBUG_MOD_SYMBOL_COUNT	equ	2A6h	; Symbol count in the module's debug record at 2A0h.
DEBUG_MOD_CORR_COUNT	equ	2AEh	; Last word of the module's debug record, its correlation count.
DEBUG_MODEXT_RECORD	equ	2B0h	; Module's 8 byte extension debug record, first word its first entry index.
NAME_CHAIN_TABLE	equ	2B8h	; Far pointer to the chained name lists searched after the hash table.
MODULE_NAME_BUFFER	equ	2BCh	; Counted module name made from the file name when THEADR gives a placeholder.
DEBUG_SYMBOLS_POS	equ	305h	; Image offset of the debug symbol table, low word.
DEBUG_SYMBOL_NEXT_POS	equ	309h	; Image offset where the next debug symbol is written, low word.
DEBUG_SCOPES_POS	equ	319h	; Image offset where the next 12 byte debug scope is written, low word.
DEBUG_TYPES_POS	equ	321h	; Image offset where the next debug type entry is written, low word.
DEBUG_TYPES_POS_HIGH	equ	323h	; High word of the dword at 321h, the file position where the next debug type entry is written.
DEBUG_NAMES_POS	equ	329h	; File position (low word) of the debug information's names pool.
DEBUG_SEGMENTS_POS	equ	32Dh	; File position (low word) of the debug segment table.
DEBUG_CLASSES_POS	equ	335h	; File position (low word) of the debug class table of 11-byte entries counted by 508h.
DEBUG_SCOPE_CLASSES_POS	equ	341h	; File position (low word) of the 4-byte scope class entries counted by 510h.
NAME_ENTRY_BYTES	equ	359h	; Total bytes taken by the name entries added to the chained name lists (dword).
NAME_BLOCK_FILL	equ	35Dh	; Offset of the next free byte in the current name block.
NAME_BLOCK_HANDLE	equ	35Fh	; Points at the current name block's handle in the handle list that starts at 349h.
NAME_BLOCK_LIMIT	equ	361h	; Current size limit of the name block, grown by 800h at a time from 7FDh.
NEW_NAME_COUNT	equ	363h	; Count of names added to the chained name lists by DEBUG_NAME_NUMBER.
CORRELATION_COUNT	equ	365h	; Count of the module's 8-byte line correlation entries in the buffer at 375h.
LOCAL_SYMBOL_COUNT	equ	367h	; Count of the module's kept local symbols, sorted and written by SORT_DEBUG_ENTRIES.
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
DEBUG_NAME_OFFSET	equ	391h	; Debug name number of the symbol WRITE_DEBUG_SYMBOL writes, from its name's NM_DEBUG_NAME (WRITE_DEBUG_NAME); 0 = DEBUG_SYMBOL_VALUE looks the name up (NAME_LOOKUP_COPY).
LINNUM_LAST_SEGMENT	equ	393h	; Segment index of the last LINNUM record, or FFFFh for none.
DEBUG_SEGMENT_RECORD	equ	395h	; Offset of the record found by FIND_DEBUG_SEGMENT in the debug segment table.
DEBUG_SEGMENT_BASE	equ	397h	; Offset in its frame (SG_OFFSET) of the segment FIND_DEBUG_SEGMENT found, added to scope and coverage offsets.
DEBUG_SEGMENTS_END	equ	399h	; Offset just past the last entry of the debug segment table.
CURRENT_SOURCE_FILE	equ	39Bh	; Number of the current source file entry (the 6-byte entry of WRITE_SOURCE_ENTRY), FFFFh for none.
MEMBER_LIST_INDEX	equ	39Dh	; Index where the current member list starts.
MODULE_SOURCE_BASE	equ	39Fh	; Source file count before this module, added to its source file indices.
MODULE_CLASS_BASE	equ	3A1h	; Base added to the module's class indices.
LAST_CLASS_INDEX	equ	3A3h	; Rebased class index of the last kind 2Eh type record.
LAST_CLASS_TYPE	equ	3A5h	; Word taken from the last kind 2Eh type record, stored into the next class entry.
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
STACK_SEGMENT_FOUND	equ	3D3h	; Set to 1 when a stack segment was laid out, its size kept in 4A8h.
PASS_TWO_FLAG	equ	3D4h	; 0 during pass 1, 1 from the layout and pass 2 on.
LINK_PHASE	equ	3D5h	; Link phase: 0 and 1 pass 1 objects and libraries, 2 layout, 3 and 4 pass 2 objects and libraries.
TRIM_MODULE_SEGMENTS	equ	3D6h	; Set for a pass 1 library module when 254h is set, so MODEND drops its extra segments.
DOSSEG_ORDER	equ	3D7h	; Set to 1 by a DOSSEG comment record (COMENT class 9Eh) to ask for DOS segment order.
NAME_NUMBER_COUNTER	equ	3D8h	; Last number given to a name the first time it is stored.
MODULE_ORDER_COUNTER	equ	3DAh	; Running link order number PROCESS_MODULE gives each module entry at +0Ah.
IMAGE_SIZE	equ	3DCh	; Low word of the program image size in bytes after the layout.
RECORD_END	equ	3E0h	; Address of the end of the current object record in the record buffer.
CURRENT_MODULE	equ	3E2h	; Module entry being read in pass 2.
DATA_RECORD_LENGTH	equ	3E4h	; Byte count of the held LEDATA or LIDATA data copied to 0C4Eh.
RECORD_DATA_SEGMENT	equ	3E6h	; Segment entry of the held data record.
DATA_RECORD_OFFSET	equ	3E8h	; Low word of the held data record's offset in its frame.
DATA_RECORD_32BIT	equ	3ECh	; Nonzero when the held data record is the 32 bit form, copied from 41Eh.
DATA_SEGMENT_FRAME	equ	3EEh	; Frame paragraph of the held data record's segment.
DATA_SEGMENT_OVERLAY	equ	3F0h	; Overlay number or frame high byte of the held data record's segment.
DATA_RECORD_KIND	equ	3F1h	; Kind of data record held: 0 LEDATA, 1 LIDATA, FFh none.
RELOC_FILE_POS	equ	3F2h	; Low word of the file position where the next EXE relocation is written.
START_MODULE	equ	3F6h	; Module entry whose MODEND gives the start address, or FFFFh.
NE_MODULE_REF_COUNT	equ	3F8h	; Byte size of the NE imported-names table (BUILD_MODULE_REFS's names plus the leading zero byte), 0 with no imports; not a count (that is NE_MODREF_COUNT).
SEGMENT_ALIGN_MASK	equ	3FAh	; Segment alignment minus one, from the /A option or 0Fh.
DGROUP_ENTRY	equ	3FCh	; Entry DGROUP's name refers to, or FFFFh when DGROUP is not defined.
HEADER_PARAGRAPHS	equ	3FEh	; Size of the EXE header in paragraphs, added to frames to get file positions.
RELOC_ENTRY_SIZE	equ	400h	; Bytes written per relocation, 2 for DOS or 8 for NE.
RELOC_ENTRY_BUFFER	equ	402h	; Address of the buffer holding the relocation entry to write, 660h or 6F1h.
FIRST_OVERLAY_SEGMENT	equ	404h	; Frame entry (pool 79Ah) of the first overlay, set by ASSIGN_FRAMES; FFFFh with no overlays.
OVERLAY_STUB_FRAME	equ	406h	; Paragraph of the first overlay (FIRST_OVERLAY_SEGMENT), from which the stub headers count each overlay's offset.
EXEINFO_SEGMENT	equ	408h	; Segment entry of the _EXEINFO_ segment made for the overlay manager tables.
SEGTABLE_PARAGRAPH	equ	40Ah	; Paragraph of the overlay manager's segment table, or FFFFh.
EXE_DATE_MONTH_DAY	equ	40Ch	; Month and day from DOS for __EXEDATE__.
EXE_DATE_YEAR	equ	40Eh	; Year from DOS for __EXEDATE__.
LINK_ERROR_FLAGS	equ	410h	; Error bits: 1 bad start address, 2 bad stack, 4 overflow or segment over 64K.
MODULE_COMENT_FLAGS	equ	411h	; Per module flags copied from 53Dh, bit 0 set by COMENT class A1h.
WANT_SEGMENT_TABLE	equ	414h	; 1 when the overlay manager needs its segment table filled in.
WANT_PROGRAM_NAME	equ	416h	; 1 when the overlay manager needs the program's file name written.
FBOV_HEADER_PARAGRAPH	equ	418h	; Paragraph where the FBOV overlay header goes, or FFFFh.
OVERLAY_OPTION_ON	equ	41Ah	; 1 while the overlay option is on, so segments of the noted classes are overlaid.
SKIPPED_RECORD_COUNT	equ	41Ch	; Number of records passed through SKIP_RECORD.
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
SEGTABLE_NAME	equ	458h	; Symbol entry of __SEGTABLE__ when it is found (OVERLAY_PUBLICS_FOUND 1).
SEGTABEND_NAME	equ	45Ah	; Symbol entry of __SEGTABEND__ when it is found (OVERLAY_PUBLICS_FOUND 2).
EXENAME_NAME	equ	45Ch	; Symbol entry of __EXENAME__ when it is found (OVERLAY_PUBLICS_FOUND 4).
EXEDATE_NAME	equ	45Eh	; Symbol entry of __EXEDATE__ when it is found (OVERLAY_PUBLICS_FOUND 8).
WEP_NAME	equ	472h	; Name entry of WEP.
UNDERSCORE_WEP_NAME	equ	474h	; Name entry of __WEP.
OVRTRAP_FRAME	equ	476h	; Frame of __OVRTRAP__, or FFFFh when there is none.
OVRTRAP_OFFSET	equ	478h	; Offset of __OVRTRAP__, or FFFFh.
OVERLAY_PUBLICS_FOUND	equ	47Ah	; Bits for which of __SEGTABLE__, __SEGTABEND__, __EXENAME__, __EXEDATE__ exist.
OVERLAY_INT_INSTRUCTION	equ	47Ch	; INT instruction word for overlay stubs, CD 3Fh unless an option changes it.
DS_SEGMENT_SLOT	equ	47Eh	; Holds DS so IMAGE_PUT_BUFFER can treat a DS buffer as a one block list.
LINKER_CODE_SEGMENT	equ	480h	; TLINK's own code segment, saved by LINK next to DS at 47Eh.
IMAGE_LAST_PAGE	equ	482h	; Highest page made of the output image, as page*2 (the image end is this *1000h plus IMAGE_LAST_PAGE_BYTES); FFFFh before any page is made.
IMAGE_LAST_PAGE_BYTES	equ	484h	; Bytes used in the last 2000h byte page of the output image.
OVERLAYS_PRESENT	equ	486h	; Set to 1 when an overlay segment is found, so overlay classes and __OvrPrepare are checked.
MAX_MODULE_SCOPES	equ	488h	; Largest count of COMENT E5h scope records in any one module, sizes a debug pool.
MAX_MODULE_CORRELATIONS	equ	48Ah	; Largest count of line number correlations in any one module, sizes a debug pool.
MAX_MODULE_LOCALS	equ	48Ch	; Largest count of locals in any one module, kept by E5_END from 367h.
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
DEBUG_CLASSES_COPY	equ	512h	; Debug header extension: copy of the class count, nonzero when class data is present.
DEBUG_EE_TOTAL_SIZE	equ	514h	; Debug header extension: total of the COMENT EEh sizes of all modules.
DEBUG_INFO_SIZE	equ	516h	; Size of the debug information after the header, a doubleword.
MODULE_NAME	equ	528h	; Current module record: its name; the record starts here and is copied to the module entry.
MODULE_SEGMENT_BASE	equ	52Ah	; Current module: base of its 10 byte segment entries for segment indexes.
MODULE_EXTERN_BASE	equ	52Ch	; Current module: base of its 2 byte external index table.
MODULE_GROUP_BASE	equ	52Eh	; Current module: base of its 4 byte group index table.
MODULE_DEBUG_SCOPE_BASE	equ	530h	; Current module: first of its 17 byte debug scope entries in the table at 7AAh.
MODULE_LIBRARY_PAGE	equ	534h	; Current module: its page number in the library, 0 for an object file.
MODULE_RELOC_COUNT	equ	536h	; Current module: segment relocations counted in its non overlay segments.
MODULE_DEBUG_KIND	equ	538h	; Current module: debug information kind, 2 for line numbers, 4 for Borland debug records.
MODULE_IMPORT_ENTRY	equ	539h	; Import entry made by the last IMPDEF of a COMENT A0h record.
MODULE_SEGMENT_COUNT	equ	53Bh	; Current module: number of its segments, for checking segment indexes.
MODULE_NEW_OMF_FLAG	equ	53Dh	; Current module: bit 0 set by a COMENT A1h, copied to 411h in pass 2.
MODULE_TYPE_COUNT	equ	540h	; Current module: number of debug types, added to the types base.
MODULE_LINE_COUNT	equ	54Ah	; Current module: number of line numbers from its LINNUM records.
MODULE_SOURCE_FILES	equ	54Ch	; Current module: number of source file entries opened for its line numbers.
MODULE_DEBUG_SEGMENTS	equ	54Eh	; Current module: count of segment indexes newly marked in the bitmap at 18Ah.
MODULE_CORRELATIONS	equ	550h	; Current module: number of line correlations, counted at each segment change.
MODULE_CLASS_COUNT	equ	552h	; Current module: number of C++ classes from COMENT EDh.
MODULE_OVERLOAD_COUNT	equ	554h	; Current module: number of overload entries from COMENT EDh.
MODULE_COMPILER_FLAGS	equ	558h	; Current module: flag byte from COMENT EAh, bit 80h set by MODEND.
MODULE_EE_SIZE	equ	55Ah	; Current module: sizes summed from its COMENT EEh records.
MODULE_DEBUG_BLOCK_COUNT	equ	55Ch	; Count of the current module's entries in the debug table at segment 3B4h, sorted at module end and kept as a maximum in 3C6h.
OVERLAY_ENTRY_LOCATION	equ	660h	; Place of the current overlay entry, DI plus 3E8h, kept by OVERLAY_ENTRY_AT.
FBOV_DATA_SIZE	equ	666h	; Low word of the overlay data size in the FBOV header at 662h.
STUB_HEADER_INT3F	equ	670h	; First word of the 32 byte overlay stub header, the INT 3Fh opcode from 47Ch.
STUB_OVERLAY_FILE_POS	equ	674h	; Dword in the stub header: the overlay's offset in bytes from the first overlay (OVERLAY_STUB_FRAME); high word at 676h.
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
IMPORT_FLAGS	equ	6E3h	; Word of the import record always cleared before NEW_IMPORT.
IMPORT_SYMBOL	equ	6E5h	; Internal name entry of the import, whose symbol is marked imported.
NE_SEG_FILE_SECTOR	equ	6E9h	; File place in alignment units of the NE segment table entry being built.
NE_SEG_FILE_LENGTH	equ	6EBh	; Length in the file of the NE segment table entry being built.
NE_SEG_FLAGS	equ	6EDh	; Flags of the NE segment table entry being built.
NE_SEG_MIN_ALLOC	equ	6EFh	; Minimum allocation size of the NE segment table entry being built.
OVL_ENTRY_TYPE	equ	6F1h	; Type byte of the entry record passed to OVERLAY_ENTRY, from the fixup location or 5.
OVL_ENTRY_FLAGS	equ	6F2h	; Flags byte of the entry record passed to OVERLAY_ENTRY.
OVL_ENTRY_LOCATION	equ	6F3h	; Place of the fixup, DI plus 3E8h, in the entry record.
OVL_ENTRY_TARGET	equ	6F5h	; Target segment or overlay name index of the entry record.
OVL_ENTRY_OFFSET	equ	6F7h	; Target offset of the entry record.
NAME_POOL_TOP	equ	714h	; Next free offset in the first pool of the name list whose records start at 712h.
NAME_POOL_SEGMENTS	equ	716h	; Segments of the four name pools, eight bytes apart, picked by the low two bits of a name entry.
NAME_LIST_CURRENT_POOL	equ	718h	; Pool record the name list currently allocates from.
MODULE_POOLS	equ	732h	; Pool records of the module list, four of eight bytes each.
MODULE_POOL_TOP	equ	734h	; Next free offset in the first module pool, used as the current module handle.
MODULE_POOL_SEGMENTS	equ	736h	; Segments of the four module pools, eight bytes apart, picked by the low two bits of a module entry.
MODULE_LIST_CURRENT_POOL	equ	738h	; Pool record the module list currently allocates from.
MODULE_POOL1_FREE	equ	73Ch	; Free offset of the module table's second pool, starting at 1 so the low bits of a reference name the pool.
MODULE_POOL1_BASE	equ	740h	; Second module pool's link back to the module table's first pool record 732h.
MODULE_POOL2_FREE	equ	744h	; Free offset of the module table's third pool, starting at 2.
MODULE_POOL2_BASE	equ	748h	; Third module pool's link back to the first pool record 732h.
MODULE_POOL3_FREE	equ	74Ch	; Free offset of the module table's fourth pool, starting at 3.
MODULE_POOL3_BASE	equ	750h	; Fourth module pool's link back to the first pool record 732h.
SYMBOL_POOL0_FREE	equ	754h	; Free offset of the symbol table's first pool, starting at 0.
SYMBOL_POOL_SEGS	equ	756h	; Segments of the four symbol pools, 8 bytes apart, indexed by a symbol reference's low two bits times 8.
SYMBOL_POOL_CURRENT	equ	758h	; The symbol pool record that ALLOC_SYMBOL allocates from now, which moves on when a pool fills.
SYMBOL_POOL1_FREE	equ	75Ch	; Free offset of the symbol table's second pool, starting at 1.
SYMBOL_POOL1_BASE	equ	760h	; Second symbol pool's link back to the first pool record 752h.
SYMBOL_POOL2_FREE	equ	764h	; Free offset of the symbol table's third pool, starting at 2.
SYMBOL_POOL2_BASE	equ	768h	; Third symbol pool's link back to the first pool record 752h.
SYMBOL_POOL3_FREE	equ	76Ch	; Free offset of the symbol table's fourth pool, starting at 3.
SYMBOL_POOL3_BASE	equ	770h	; Fourth symbol pool's link back to the first pool record 752h.
SEGDEF_TABLE_END	equ	774h	; End of the used part of the 10-byte segment definition table holding name, class, length and attributes.
SEGDEF_TABLE_SEG	equ	776h	; Segment of the segment definition table with name, class, length (+6) and attributes (+9).
SEGMENT_TABLE_END	equ	77Ch	; End of the used part of the 10-byte segment pool that ALLOC_SEGMENT_ENTRY fills, parallel to the definitions.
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
COMMUNAL_LIST_SEG	equ	7A6h	; Segment of the 12-byte per module records linked from a symbol's +0Ah.
DEBUG_SCOPE_TABLE_END	equ	7ACh	; End of the used part of the 17-byte debug scope table.
DEBUG_SCOPE_TABLE_SEG	equ	7AEh	; Segment of the 17-byte debug scope table searched by FIND_DEBUG_SCOPE.
PAIR_TABLE_END	equ	7B4h	; End of the used part of the 4-byte name and value pair table.
PAIR_TABLE_SEG	equ	7B6h	; Segment of the 4-byte name and value pair table.
SORT_LIST_END	equ	7BCh	; End of the sort list (pool 7BAh) of 2-byte entries: segment entries during the layout, then the public symbol entries BUILD_PUBLIC_LIST puts there.
SORT_LIST_SEG	equ	7BEh	; Segment of the sort list (pool 7BAh): segment entries during the layout, then public symbol entries (BUILD_PUBLIC_LIST).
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
DOSSEG_PADDED_SEGMENT	equ	0C41h	; Segment entry whose name pair matches 438h and 44Ch, given 10h bytes in front under DOSSEG.
STACK_END_LOW	equ	0C43h	; Low word of the stack segment's end, used as the initial SP.
STACK_END_HIGH	equ	0C45h	; High word of the stack segment's end.
PASS1_RELOCATION_COUNT	equ	0C47h	; Copy of the relocation count 4A0h taken after PROCESS_MODULES.
LAST_SEGMENT_ENTRY	equ	0C49h	; The segment entry ALLOC_SEGMENT_ENTRY made last.
FAR_CALL_CARRY_BYTES	equ	0C4Ch	; Byte count carried into the next data record when a far call at the buffer start is rewritten.
DATA_BUFFER_OPCODE	equ	0C4Dh	; Byte just before the record data buffer, so [di+0C4Dh] is the opcode before a fixup at DI.
RECORD_DATA_BUFFER	equ	0C4Eh	; Buffer holding the data or fixup bytes of the current LEDATA, LIDATA or FIXUPP record.
HASH_NAME_SEGMENT	equ	3450h	; Segment of the counted name that HASH_NAME copies and hashes.
HASH_BUCKET	equ	3452h	; Bucket offset of the last hashed name in the hash table at 347Ah.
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
HASH_LOOKUP_MODE	equ	3476h	; HASH_NAME mode; 2 means look up only and never add a missing name.
OVERLAYS_IGNORED_WARNED	equ	3477h	; 1 once FILE_LIST_OPTION has warned "Overlays ignored in new executable images".
FILE_NO_DEBUG	equ	3478h	; Flag byte of the current file entry; nonzero skips its debug comments and line numbers.
HASH_NAME_BUFFER	equ	547Ah	; Counted name that HASH_NAME copies (upper-cased unless /c) and hashes, 64 bytes.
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
DEF_APP_TYPE	equ	76AAh	; Kind of program the .DEF file makes, returned by GET_PROGRAM_KIND.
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
MZ_RELOC_TABLE	equ	18h	; MZ header: offset of the relocation table (40h in a new executable's stub)
MZ_NEW_HEADER	equ	3Ch	; MZ header: file offset of the new executable header, a doubleword
ifdef	IDE
DGROUP_ENV_SEGMENT	equ	14h	; DGROUP:14h, the segment of the environment
else
DGROUP_ENV_SEGMENT	equ	DGROUP:ACTIVE_HEAP	; DGROUP:0, the first word of ACTIVE_HEAP (data/HEAPHEAD.ASM): STARTUP keeps the environment segment there, FIND_PROGRAM_PATH and READ_STUB's PATH= search read it
endif

; TLINK's records.  Most live in far-heap pools: a pool record in the tables (POOL_REC, 712h..)
; gives the segment of its table, and an entry is reached as ES:[reg+field] with ES loaded from
; the table's *_SEG variable (four pools picked by the low two bits of the handle for names,
; modules, symbols and import references).  A segment is one offset in two parallel tables
; (SEGDEF_ENTRY and SEGMENT_ENTRY).  The others are buffers in the tables (the module entry is
; built at 528h, a debug record at 290h, the Turbo Debugger header at 4D8h) or tables in the code.
; Field names come from the code that fills and reads them (the routines in brackets);
; "(inferred)" marks a guess.
; SYMBOL_ENTRY: one public, external or communal symbol. Four pools at 752h (SYMBOL_POOL_SEGS, picked by
; the low two bits of the handle), allocated cleared by ALLOC_SYMBOL with +8 and +0Ah set to FFFFh.
; [SYMBOL_ENTRY_SIZE] bytes: 10h, or 14h when debug information is wanted (the two debug words exist only then).
SYMBOL_ENTRY	struc
SY_SEGMENT	dw	?	; segment entry (10-byte SEGMENT/SEGDEF entry) of the definition; 0 for an absolute public (flag 2): the PUBDEF frame word is discarded (READ_PUBDEF_BASE, READ_EXTENDED_DICTIONARY), though DECODE_FIXUP uses this as the frame; FFFEh far / FFFFh near communal before allocation (DEFINE_PUBLIC, P1_COMDEF_NAMES, ALLOCATE_COMMUNAL)
SY_MODULE	dw	?	; module entry that defines it, FFFFh none (DEFINE_PUBLIC, ADD_EXTERN, RESOLVE_COMMUNALS, SYMBOL_IS_LINKED)
SY_OFFSET	dd	?	; value: offset in the segment, made absolute by RELOCATE_PUBLICS (DEFINE_PUBLIC, DECODE_FIXUP, COMPARE_VALUES_3)
SY_STUB_OFFSET	dw	?	; offset of its 5-byte overlay stub entry, FFFFh none (ASSIGN_STUB_OFFSETS, OVERLAY_STUB_ENTRIES, TARGET_OFFSET)
SY_NEXT_IN_SEGMENT	dw	?	; next public of the same segment, the chain headed by SEGMENT_ENTRY+4, FFFFh ends (DEFINE_PUBLIC, RESOLVE_COMMUNALS, TARGET_OFFSET)
SY_NAME	dw	?	; name entry of the symbol (ADD_EXTERN, DEFINE_PUBLIC, MAP_PUBLICS, COMPARE_PUBLIC_NAMES)
SY_FLAGS	db	?	; SYF_* bits below (DEFINE_PUBLIC, ADD_EXTERN, P1_COMDEF_NAMES, NEW_IMPORT, RESOLVE_EXPORTS)
SY_DEBUG_FLAGS	db	?	; debug flag byte ORed in from COMENT E1h/ECh; 5 for an absolute public (P1_COMENT_E1, P1_COMENT_EC, DEFINE_PUBLIC) (meaning of the values inferred)
SY_DEBUG_TYPE	dw	?	; debug type index, module base added; 0 means take the name's type; remapped through the type map (P1_COMENT_E1, ASSIGN_SYMBOL_NUMBER, SUM_DEBUG_COUNTS). Debug only.
SY_DEBUG_NUMBER	dw	?	; debug symbol number (ASSIGN_SYMBOL_NUMBER, LOOKUP_NAME). Debug only.
SYMBOL_ENTRY	ends
SY_IMPORT	equ	SY_MODULE	; imported symbol (SYF_IMPORTED): its 12-byte import record (NEW_IMPORT, PROCESS_MODULE, SYMBOL_IS_LINKED)
SY_COMMUNAL_SIZE	equ	SY_OFFSET	; communal (SYF_COMMUNAL) before allocation: its size, the largest COMMUNAL_REC (RESOLVE_COMMUNALS, ALLOCATE_COMMUNAL)
SY_COMMUNAL_LIST	equ	SY_NEXT_IN_SEGMENT	; communal in pass 1: head of its COMMUNAL_REC list, one per defining module (P1_COMDEF_NAMES, RESOLVE_COMMUNALS, FIND_EXTERNAL_LINK)
SYF_REFERENCED	equ	1	; an external of a linked module refers to it (PROCESS_MODULE, FIND_NAME)
SYF_ABSOLUTE	equ	2	; absolute public; DECODE_FIXUP takes SY_SEGMENT as its frame, but that is always 0 (the PUBDEF frame is discarded) (DEFINE_PUBLIC via PUBLIC_FLAGS, DECODE_FIXUP)
SYF_LOCAL	equ	4	; module-local (LEXTDEF/LPUBDEF/LCOMDEF) (P1_LEXTDEF)
SYF_COMMUNAL	equ	8	; communal (COMDEF) (P1_COMDEF_NAMES, ALLOCATE_COMMUNAL clears it)
SYF_EXTERNAL	equ	10h	; external not (yet) defined (P1_EXTDEF_NAMES, NEW_IMPORT clears it)
SYF_IMPORTED	equ	20h	; imported from a DLL (NEW_IMPORT, NE_COUNT_IMPORT_RELOCS)
SYF_UNDEF_REPORTED	equ	40h	; Undefined symbol already reported (UNDEFINED_SYMBOL)
SYF_EXPORTED	equ	80h	; exported (RESOLVE_EXPORTS, BUILD_ENTRY_TABLE)

; NAME_ENTRY: one hashed name. Four pools at 712h (NAME_POOL_SEGMENTS, low two bits of the handle),
; made by HASH_NAME (hash table at 347Ah, bucket HASH_BUCKET); length (count+3) rounded up to 4, plus 4 with debug.
; The handle points at NM_SYMBOL; the words in front of it are given as negative equates below.
NAME_ENTRY	struc
NM_SYMBOL	dw	?	; symbol entry of the name, FFFFh none (HASH_NAME, ADD_EXTERN, DEFINE_PUBLIC, FIND_NAME)
NM_LENGTH	db	?	; counted-name length in bits 0-5; bits 6-7 flags from AH of HASH_NAME (40h for THEADR names) (HASH_NAME, P1_SEGDEF, ASSIGN_SYMBOL_NUMBER)
NM_TEXT	db	?	; first of NM_LENGTH characters, upper-cased unless /c; '@' (40h) marks a mangled C++ name (DEFINE_PUBLIC, PUT_SYMBOL_NAME, PREDEFINE_NAMES)
NAME_ENTRY	ends
NM_HASH_NEXT	equ	-2	; next name of the same hash bucket, FFFFh ends (HASH_NAME)
NM_DEBUG_NAME	equ	-4	; debug name number, 0 until given (ASSIGN_SYMBOL_NUMBER, DEBUG_NAME_NUMBER). Debug only.
NM_DEBUG_TYPE	equ	-6	; debug type of an external from COMENT E0h (P1_COMENT_E0, ASSIGN_SYMBOL_NUMBER). Debug only.

; MODULE_ENTRY: one object module. Four pools at 732h (MODULE_POOL_SEGMENTS). Built in DS at 528h by
; P1_THEADR (equates MODULE_NAME..MODULE_DEBUG_BLOCK_COUNT are 528h+field) and copied by P1_MODEND;
; length BUILTIN_NAMES[MD_DEBUG_KIND]: 18h without debug information, 38h with (kind 2 or 4).
MODULE_ENTRY	struc
MD_NAME	dw	?	; name entry of the THEADR name (P1_THEADR, PUT_MODULE_NAME, DEFINE_PUBLIC)
MD_SEGMENT_BASE	dw	?	; first of its 10-byte segment entries; the next module's is the end (P1_THEADR, PROCESS_MODULE)
MD_EXTERN_BASE	dw	?	; first of its slots in the externals table; the next module's is the end (P1_THEADR, PROCESS_MODULE)
MD_GROUP_BASE	dw	?	; first of its entries in the GRPDEF table (P1_THEADR)
MD_DEBUG_SCOPE_BASE	dw	?	; first of its 17-byte debug scope entries (P1_THEADR, FIND_SYMBOL_DEBUG_SCOPE)
MD_LINK_ORDER	dw	?	; 0 to be linked, 1 library module not (yet) needed, 2 and up linked: link order number (P1_THEADR, PROCESS_MODULE, PROCESS_MODULES, SYMBOL_IS_LINKED)
MD_LIBRARY_PAGE	dw	?	; page of the module in its library, 0 for an object file (P1_THEADR, READ_MODULE, SEEK_NEXT_LINKED_MODULE)
MD_RELOC_COUNT	dw	?	; segment relocations of its non-overlay segments (P1_FIXUPP, RESOLVE_COMMUNALS, PROCESS_MODULE, PREPARE_OVERLAY_TABLES)
MD_DEBUG_KIND	db	?	; debug kind: 0 none, 2 line numbers, 4 Borland debug records; selects the entry length (P1_COMENT, P1_MODEND, P2_THEADR)
MD_IMPORT_ENTRY	dw	?	; import entry of the last IMPDEF of a COMENT A0h (COMENT_OMF_EXTENSION via MODULE_IMPORT_ENTRY)
MD_SEGMENT_COUNT	dw	?	; number of its segments, for checking segment indexes (P1_MODEND)
MD_NEW_OMF_FLAG	db	?	; bit 0 set by COMENT A1h, copied to MODULE_COMENT_FLAGS in pass 2 (P1_COMENT, P2_THEADR)
MD_DEBUG_NUMBER	dw	?	; number of the linked module in the debug information (SUM_DEBUG_COUNTS, FIND_DEBUG_SEGMENT, BUILD_DEBUG_SEGMENTS)
MD_TYPE_COUNT	dw	?	; debug types (P1_COMENT_E3, SUM_DEBUG_COUNTS -> 4E2h). Fields from here exist only with debug information.
MD_MEMBER_COUNT	dw	?	; debug member entries (P1_COMENT_E2/E4, SUM_DEBUG_COUNTS -> 4E4h)
MD_SYMBOL_COUNT	dw	?	; debug symbols (P1_COMENT_E6, RESOLVE_COMMUNALS, SUM_DEBUG_COUNTS -> 4E6h)
MD_LOCAL_COUNT	dw	?	; summed into debug header word 4ECh by SUM_DEBUG_COUNTS; nothing else writes it (always 0) (inferred: locals count)
MD_SCOPE_COUNT	dw	?	; debug scopes (P1_COMENT_E5, RESOLVE_COMMUNALS, SUM_DEBUG_COUNTS -> 4EEh)
MD_LINE_COUNT	dw	?	; line numbers from LINNUM (RESOLVE_COMMUNALS, SUM_DEBUG_COUNTS -> 4F0h)
MD_SOURCE_FILES	dw	?	; source file entries (P1_COMENT_E8, RESOLVE_COMMUNALS, P2_NEW_MODULE, SUM_DEBUG_COUNTS -> 4F2h)
MD_DEBUG_SEGMENTS	dw	?	; debug segment entries (MODULE_DEBUG_SEGMENTS, SUM_DEBUG_COUNTS -> 4F4h)
MD_CORRELATIONS	dw	?	; line correlations (RESOLVE_COMMUNALS, P2_NEW_MODULE, SUM_DEBUG_COUNTS -> 4F6h)
MD_CLASS_COUNT	dw	?	; C++ classes from COMENT EDh (P1_COMENT_ED, SUM_DEBUG_COUNTS -> 508h)
MD_OVERLOAD_COUNT	dw	?	; overload entries from COMENT EDh (P1_COMENT_ED, SUM_DEBUG_COUNTS -> 50Eh)
MD_PARENT_COUNT	dw	?	; class parent list words from COMENT EDh (P1_COMENT_ED, SUM_DEBUG_COUNTS -> 50Ah)
MD_COMPILER_FLAGS	db	?	; first byte of COMENT EAh, bit 80h set by P1_MODEND when scope classes exist (P1_COMENT_EA, SUM_DEBUG_COUNTS -> 3A8h)
MD_COMPILER_INFO	db	?	; second byte of COMENT EAh, written with MD_COMPILER_FLAGS as a word to the debug module record (P1_COMENT_EA, P2_NEW_MODULE) (meaning inferred)
MD_EE_SIZE	dw	?	; sizes summed from COMENT EEh (coverage offsets) (P1_COMENT_EE, RESOLVE_COMMUNALS, SUM_DEBUG_COUNTS -> 514h)
MD_DEBUG_BLOCK_COUNT	dw	?	; COMENT EEh records (coverage blocks) (P1_COMENT_EE, RESOLVE_COMMUNALS, SUM_DEBUG_COUNTS -> 3E6h)
MD_UNUSED_36	dw	?	; cleared by P1_THEADR, never read (meaning unknown)
MODULE_ENTRY	ends

; COMMUNAL_REC: one module's definition of a communal (COMDEF) symbol, linked from SY_COMMUNAL_LIST.
; Table COMMUNAL_LIST_SEG (pool 7A2h), 12 bytes, allocated cleared by P1_COMDEF_NAMES (P1 COMDEF).
COMMUNAL_REC	struc
CM_NEXT	dw	?	; previous head of the symbol's list, FFFFh ends (P1_COMDEF_NAMES, RESOLVE_COMMUNALS, FIND_EXTERNAL_LINK)
CM_MODULE	dw	?	; module that gave this definition (P1_COMDEF_NAMES, FIND_EXTERNAL_LINK)
CM_SEGMENT	dw	?	; segment entry for a typed COMDEF, FFFEh far (61h), FFFFh near (62h) (P1_COMDEF_NAMES, RESOLVE_COMMUNALS)
CM_SIZE	dd	?	; size in bytes (element count times size for far) (P1_COMDEF_NAMES, RESOLVE_COMMUNALS picks the largest)
CM_RELOC_COUNT	dw	?	; relocations counted in data records for it (LAST_LEDATA_SEGMENT), added to the winner's segment and module (P1_FIXUPP, P1_FIXUPP_NE, RESOLVE_COMMUNALS)
COMMUNAL_REC	ends

; IMPORT_REF_ENTRY: one fixup to an external, kept for NE imports. Four pools at 80Ah
; (IMPORT_REF_POOL_SEGS, POOL_ALLOC_CHAIN from IMPORT_REF_POOL_CURRENT), 4 bytes, filled by READ_FIXDAT.
IMPORT_REF_ENTRY	struc
IR_SEGMENT	dw	?	; segment entry of the data holding the fixup, or the communal record of LAST_LEDATA_SEGMENT with bit 0 set (READ_FIXDAT, NE_COUNT_IMPORT_RELOCS)
IR_SYMBOL	dw	?	; symbol entry of the target external (READ_FIXDAT, NE_COUNT_IMPORT_RELOCS)
IMPORT_REF_ENTRY	ends

; FILE_ENTRY: one object or library file. DS table at [FILE_TABLE], 0Eh bytes each, [FILE_COUNT] of them,
; cleared by ALLOC_FILE_TABLE; [CURRENT_LIBRARY_ENTRY] steps through it (PROCESS_FILES).
FILE_ENTRY	struc
FL_HANDLE	dw	?	; DOS handle while kept open (FILE_CACHING_ENABLED), 0 when closed (PROCESS_FILES, CLOSE_CACHED_FILE)
FL_DICT_POS	dd	?	; file position of the library's dictionary (LIBRARY_HEADER, PROCESS_FILES -> LIBRARY_DICT_POS)
FL_PAGE_SIZE	dw	?	; library page size, 0 for an object file (LIBRARY_HEADER, PROCESS_FILES -> LIBRARY_PAGE_SIZE, INPUT_IS_LIBRARY)
FL_FLAGS	db	?	; 1 = library read through its extended dictionary (READ_EXTENDED_DICTIONARY caller at 4539h); copied to FILE_NO_DEBUG when the file is opened (PROCESS_FILES), so pass 2 skips its debug records
FL_CACHED	db	?	; 1 while the file's bytes are cached in a heap block; HEAP_CALLBACK clears it when the heap discards the block (PROCESS_FILES, HEAP_CALLBACK)
FL_CACHE_SIZE	dw	?	; byte count of the cached copy (PROCESS_FILES)
FL_CACHE_HANDLE	dw	?	; heap handle word of the cached copy, holding its segment; its address goes to POOL_INIT/FREE_HANDLE_BLOCK (PROCESS_FILES, HEAP_CALLBACK)
FILE_ENTRY	ends

; POOL_REC: a far-heap pool record in DS (712h.., 8 bytes; INIT_POOLS, POOL_ALLOC, POOL_ALLOC_CHAIN).
; Shared by every table; defined here because several agents' operands need it.
POOL_REC	struc
PL_LIMIT	dw	?	; end of the allocated part (POOL_ALLOC)
PL_FREE	dw	?	; next free offset = end of the used part; with PL_SEG a far pointer for les (POOL_ALLOC, ALLOC_SYMBOL)
PL_SEG	dw	?	; segment of the pool (the *_SEG variables)
PL_CURRENT	dw	?	; first record: the record allocated from now; later records of a 4-pool table: link back to the first (POOL_ALLOC_CHAIN)
POOL_REC	ends

; PREDEFINED_NAME_REC: CS table at 58B6h, 1Ch entries of 5 bytes, read by PREDEFINE_NAMES.
PREDEFINED_NAME_REC	struc
PN_NAME	dw	?	; CS offset of the counted name (PREDEFINE_NAMES)
PN_VARIABLE	dw	?	; DS word that receives the name entry, e.g. DGROUP_NAME (PREDEFINE_NAMES)
PN_FLAGS	db	?	; passed in AH to HASH_NAME, ORed into NM_LENGTH bits 6-7 (PREDEFINE_NAMES)
PREDEFINED_NAME_REC	ends

; SEGDEF_ENTRY: one logical segment's definition (pool 772h, SEGDEF_TABLE_SEG), 0Ah bytes, parallel to
; SEGMENT_ENTRY (same offset in both tables). Allocated cleared by ALLOC_SEGMENT_ENTRY (second POOL_ALLOC);
; filled by P1_SEGDEF / READ_EXTENDED_DICTIONARY, and for made-up segments by ALLOCATE_COMMUNAL, MAKE_STUB_SEGMENTS,
; DEFINE_EXEINFO_SYMBOLS and LINK.
SEGDEF_ENTRY	struc
SD_NAME	dw	?	; name entry of the segment name (STORE_NAME_PAIR bx; FIND_SEGMENT_BY_NAMES, COMPARE_SEGMENT_ORDER)
SD_CLASS	dw	?	; name entry of the class name (STORE_NAME_PAIR dx; SEGMENT_KIND passes it to CLASS_KIND)
SD_MODULE	dw	?	; module entry that defined it (P1_SEGDEF CURRENT_MODULE_NUMBER, READ_EXTENDED_DICTIONARY MODULE_POOL_TOP; LINK_COMBINED_SEGMENTS indexes MODULE_POOL_SEGMENTS with it); for _EXEINFO_ the 18h-byte module record DEFINE_EXEINFO_SYMBOLS makes
SD_LENGTH	dw	?	; segment length, low word (P1_SEGDEF; summed in CHECK_SEGMENT_SIZE, SEGMENT_EXTENT)
SD_LENGTH_HI	db	?	; segment length bits 16-23: the B bit, or the high word of a 32-bit SEGDEF (P1_SEGDEF)
SD_ACBP	db	?	; OMF ACBP byte: E0h align (0 = absolute), 1Ch combine, 2 big (P1_SEGDEF); 0FFh = segment dropped (PROCESS_MODULE, LINK_COMBINED_SEGMENTS, BUILD_DEBUG_SEGMENTS skip it)
SEGDEF_ENTRY	ends

; SEGMENT_ENTRY: where a logical segment goes (pool 77Ah, SEGMENT_TABLE_SEG), 0Ah bytes, parallel to
; SEGDEF_ENTRY. Allocated cleared by ALLOC_SEGMENT_ENTRY, which sets +0, +2 and +4 to FFFFh.
SEGMENT_ENTRY	struc
SG_FRAME	dw	?	; FRAME_ENTRY the segment is placed in, set by ASSIGN_FRAMES (ADD_FRAME_BASE, FRAME_OF_SEGMENT, PUBLIC_ADDRESS)
SG_LEADER	dw	?	; first segment of the combined (public/common) segment it belongs to, itself if it leads (CHECK_SEGMENT_SIZE; DECODE_FIXUP, SEGMENT_EXTENT, MAP_SEGMENTS)
SG_PUBLICS	dw	?	; overlay segment: head of its public symbol list, linked through symbol +0Ah (DEFINE_PUBLIC, RESOLVE_COMMUNALS); FFFFh otherwise
SG_OFFSET	dw	?	; offset of the segment in its frame, low word (ASSIGN_FRAMES); after ADD_FRAME_BASES relative to the frame paragraph (RELOCATE_PUBLICS)
SG_OFFSET_HI	db	?	; offset bits 16-23 (ASSIGN_FRAMES, FIXUP_OVERFLOW, SEGMENT_EXTENT); ASSIGN_FRAMES once reads +6/+8 as two words
SG_MARK	db	?	; 1 = segment marked as used (MARK_BITMAP_SEGMENTS, RESOLVE_COMMUNALS); BUILD_DEBUG_SEGMENTS collects the marked ones
SEGMENT_ENTRY	ends
SG_GROUP_NAME	equ	SG_FRAME	; pass 1: name entry of the group (GROUP_ADD_SEGMENT, propagated by MAKE_STUB_SEGMENTS, looked up with FIND_PAIR_VALUE in ASSIGN_FRAMES); FFFFh = no group
SG_ABS_FRAME	equ	SG_FRAME	; absolute segment (align 0): its frame number from the SEGDEF (P1_SEGDEF, READ_EXTENDED_DICTIONARY; DECODE_FIXUP, MAP_SEGMENT_LINE)
SG_NEXT_COMBINED	equ	SG_LEADER	; before CHECK_SEGMENT_SIZE: next segment of the same name and class or the same group, list ends in FFFEh (LINK_COMBINED_SEGMENTS builds it, MAKE_STUB_SEGMENTS walks and clears it to FFFFh)
SG_STUB_SEGMENT	equ	SG_PUBLICS	; overlay segment after MAKE_STUB_SEGMENTS: its stub segment entry, whose own SG_PUBLICS heads the stub entries (ASSIGN_STUB_OFFSETS; TARGET_OFFSET, FIX_LOBYTE_SEGMENT, OVERLAY_STUB_HEADER)
SG_FIXUP_COUNT	equ	SG_OFFSET	; pass 1: number of relocations (segment fixups) counted in the segment (P1_FIXUPP, P1_FIXUPP_NE, RESOLVE_COMMUNALS); ASSIGN_FRAMES moves it to GE_RELOC_COUNT
SG_DEBUG_NUMBER	equ	SG_MARK	; after BUILD_DEBUG_SEGMENTS: the segment's place in the debug segment table modulo 255, from 1 (255 wraps to 1; FIND_DEBUG_SEGMENT searches the FF0h-byte chunks), 0 = none

; FRAME_ENTRY: one physical output segment: a group or a stand-alone combined segment, an overlay, or an
; NE segment (pool 79Ah, GROUP_TABLE_SEG), 14h bytes. Allocated cleared by ALLOC_GROUP_ENTRY, which also sets
; +4 and numbers +6; filled by ASSIGN_FRAMES, placed in memory by LAYOUT_FRAMES.
FRAME_ENTRY	struc
GE_ALIGN	db	?	; strictest alignment of its segments, ACBP AND E0h (ASSIGN_FRAMES; LAYOUT_FRAMES rounds up by it); 20h for kind FEh
GE_KIND	db	?	; SEGMENT_KIND of the frame: 0 data, 1 code, 2 stub, 3 overlay, 4 overlay data, FDh ghost, FFh stack, FEh = extra frame of a segment that is not the first of its frame (ASSIGN_FRAMES)
GE_GROUP_NAME	dw	?	; name entry of the group, FFFFh for a frame without a group (ASSIGN_FRAMES; MAP_SEGMENT_LINE prints it)
GE_FIRST_SEGMENT	dw	?	; segment entry of the frame's first segment (ALLOC_GROUP_ENTRY si; DECODE_FIXUP, CHECK_FAR_CALL, WRITE_OVERLAY_STUBS)
GE_NUMBER	dw	?	; 1-based output segment number, the NE segment number (ALLOC_GROUP_ENTRY from NE_SEGMENT_COUNT; P2_MODEND, BUILD_ENTRY_TABLE)
GE_PARAGRAPH	dw	?	; paragraph of the frame base, low word (LAYOUT_FRAMES; START_DATA_RECORD, PUBLIC_ADDRESS)
GE_PARAGRAPH_HI	db	?	; paragraph bits 16-23, nonzero past 1 MB (LAYOUT_FRAMES; P2_FIXUPP "relocation over 1 MB")
GE_FRAME_OFFSET	dw	?	; base address AND 0Fh, added to its segments by ADD_FRAME_BASES (LAYOUT_FRAMES); kind FEh: first the segment offset, split by SPLIT_FRAME_BASES (ASSIGN_FRAMES)
GE_SIZE	dw	?	; frame size, low word (ASSIGN_FRAMES); FFFFh for kind FEh (SPLIT_FRAME_BASES)
GE_SIZE_HI	dw	?	; frame size, high word (ASSIGN_FRAMES; WRITE_NE_SEGMENT_TABLE tests GE_SIZE OR GE_SIZE_HI)
GE_RELOC_COUNT	dw	?	; relocations in the frame, summed from SG_FIXUP_COUNT (ASSIGN_FRAMES; OVERLAY_ENTRY, NE_COUNT_IMPORT_RELOCS count more; WRITE_NE_RELOC_COUNTS writes it)
GE_NE_FLAGS	db	?	; NE segment attributes: 1 movable, 2 shared, 4 preload, 8 read-only, 10h discardable (APPLY_DEF_ATTRIBUTES; BUILD_NE_SEGMENT_ENTRY turns them into flag word bits)
FRAME_ENTRY	ends

; GRPDEF_ENTRY: one GRPDEF of a module (pool 792h, MODULE_GROUPS_SEG), 4 bytes, indexed from MODULE_GROUP_BASE
; by group index. Allocated by P1_GRPDEF and READ_EXTENDED_DICTIONARY.
GRPDEF_ENTRY	struc
GD_NAME	dw	?	; name entry of the group name from LNAMES (P1_GRPDEF; DECODE_FIXUP reads the name's FRAME_ENTRY through it)
GD_FIRST_SEGMENT	dw	?	; segment entry of the first member that GROUP_ADD_SEGMENT put in the group, FFFFh if none (P1_GRPDEF; DECODE_FIXUP)
GRPDEF_ENTRY	ends

; PAIR_ENTRY: a group name and where the group ends in the sorted segment list (pool 7B2h, PAIR_TABLE_SEG),
; 4 bytes. Added by ADD_PAIR_IF_NEW from ADD_ALL_PAIRS; read by FIND_PAIR_VALUE for ASSIGN_FRAMES.
PAIR_ENTRY	struc
PR_NAME	dw	?	; group name entry, a segment's SG_GROUP_NAME (ADD_PAIR_IF_NEW, FIND_PAIR_VALUE)
PR_VALUE	dw	?	; offset in the sort list (SORT_LIST_SEG) of the group's last segment, as ADD_ALL_PAIRS walks from the end (ASSIGN_FRAMES compares it with [bp-6] to end the group)
PAIR_ENTRY	ends

; PACK_SIZE_ENTRY: a code segment and its size for /P code packing (pool 7EAh, PACK_SIZE_TABLE_SEG), 6 bytes.
; Allocated by CHECK_SEGMENT_SIZE; searched by FITS_PACKED_FRAME.
PACK_SIZE_ENTRY	struc
PK_SEGMENT	dw	?	; segment entry of a combined segment's leader, any kind (CHECK_SEGMENT_SIZE makes one per leader; FITS_PACKED_FRAME compares si, only for code segments)
PK_SIZE	dw	?	; size of the combined segment, low word (CHECK_SEGMENT_SIZE; FITS_PACKED_FRAME adds it)
PK_SIZE_HI	dw	?	; size, high word; nonzero means it cannot be packed (CHECK_SEGMENT_SIZE; FITS_PACKED_FRAME)
PACK_SIZE_ENTRY	ends

; (DS pool records, POOL_REC, are defined in B_strucs.asm; my operands on them are given as POOL_REC.02h.)

; The sort list (pool 7BAh, SORT_LIST_SEG) has 2-byte entries: segment entry offsets during the layout, public symbol entries after BUILD_PUBLIC_LIST; no struc needed.

; ---------------------------------------------------------------------------------------------
; C_strucs.asm: TLINK's Turbo Debugger (TDINFO) symbol table records.
; Layouts follow the code that fills and reads them; names follow the TDINFO 3.0 format
; (header, symbols, modules, source files, line numbers, scopes, segments, correlations, types,
; members, classes, overloads, coverage) where TLINK's use agrees with it.
; ---------------------------------------------------------------------------------------------

; SCOPE_STACK_ENTRY: one open scope (COMENT E5h .. E7h) in pass 2; a stack in the far buffer at
; SCOPE_STACK_PTR (pool 36Dh, 16h * MAX_MODULE_SCOPES bytes, SUM_DEBUG_COUNTS), top in SCOPE_STACK_TOP.
; P2_COMENT_E5 pushes and clears it; P2_COMENT_E7 writes its first 0Ch bytes as a TDINFO scope.
SCOPE_STACK_ENTRY	struc
SC_SYMBOL_INDEX	dw	?	; number of the scope's first symbol, set by the first symbol of P2_COMENT_E6
SC_SYMBOL_COUNT	dw	?	; count of the scope's symbols, raised by E6_NEXT_SYMBOL
SC_PARENT	dw	?	; number of the enclosing scope (its SC_NUMBER), 0 at depth 0 (P2_COMENT_E5)
SC_FUNCTION_SYMBOL	dw	?	; symbol number of the function named by COMENT F8h, FFFFh when unknown (P2_COMENT_F8 writes es:[6] of the outer scope)
SC_OFFSET	dw	?	; start offset from the E5h record, plus the segment's base at E7h (P2_COMENT_E5, P2_COMENT_E7)
SC_LENGTH	dw	?	; end offset from the E7h record minus the start (P2_COMENT_E7)
SC_FILE_POS	dd	?	; file position where the 12-byte scope is written, from DEBUG_SCOPES_POS (P2_COMENT_E5, P2_COMENT_E7)
SC_NUMBER	dw	?	; number of this scope, DEBUG_SCOPES_COUNT after the increment (P2_COMENT_E5)
SC_FIRST_CLASS	dw	?	; first C++ class number of the scope, DEBUG_CLASSES_COUNT+1; with SC_CLASS_COUNT the 4-byte scope class entry (P2_COMENT_E7)
SC_CLASS_COUNT	dw	?	; count of classes in the scope, FFFFh until SORT_DEBUG_ENTRIES fills it
SCOPE_STACK_ENTRY	ends

; DEBUG_SEGMENT_ENTRY: one TDINFO segment record (16 bytes) in the far table at DEBUG_SEGMENTS_PTR
; (end in DEBUG_SEGMENTS_END), built by BUILD_DEBUG_SEGMENTS, found by FIND_DEBUG_SEGMENT, written as is.
DEBUG_SEGMENT_ENTRY	struc
DSG_MODULE	dw	?	; debug module number (MODULE_ENTRY +16h) of the segment's module; FIND_DEBUG_SEGMENT compares it (BUILD_DEBUG_SEGMENTS)
DSG_FRAME	dw	?	; frame paragraph of the segment from FRAME_OF_SEGMENT (BUILD_DEBUG_SEGMENTS)
DSG_OFFSET	dw	?	; start offset of the segment in its frame, SEGMENT_TABLE +6 (BUILD_DEBUG_SEGMENTS)
DSG_LENGTH	dw	?	; length of the segment, SEGDEF_TABLE +6 (BUILD_DEBUG_SEGMENTS)
DSG_SCOPE_INDEX	dw	?	; number of the segment's first scope, set when DSG_SCOPE_COUNT is 0 (P2_COMENT_E5)
DSG_SCOPE_COUNT	dw	?	; count of scopes in the segment (P2_COMENT_E5)
DSG_CORREL_INDEX	dw	?	; number of the segment's first line correlation (FINISH_MODULE_DEBUG)
DSG_CORREL_COUNT	dw	?	; count of the segment's line correlations (FINISH_MODULE_DEBUG)
DEBUG_SEGMENT_ENTRY	ends

; DEBUG_SCOPE_ENTRY: pass 1 debug counts of debug information attached to an external (COMENT
; E5h/EEh/LINNUM with an index above 4000h), 17 bytes, pool 7AAh, segment DEBUG_SCOPE_TABLE_SEG;
; FIND_DEBUG_SCOPE finds or adds it. RESOLVE_COMMUNALS later adds the counts into the MODULE_ENTRY of
; the module that defines the external, field by field (+2 to +24h, +4 to +22h, +6 to +1Ch, ...).
DEBUG_SCOPE_ENTRY	struc
DSC_EXTERN_SLOT	dw	?	; key: address of the external's slot in the externals table, MODULE_EXTERN_BASE + 2*(index-4001h) (FIND_DEBUG_SCOPE)
DSC_SOURCE_COUNT	dw	?	; source files opened for its line numbers (P1_LINNUM), cf. MODULE_ENTRY +24h
DSC_LINE_COUNT	dw	?	; line numbers in its LINNUM records (P1_LINNUM), cf. MODULE_ENTRY +22h
DSC_SYMBOL_COUNT	dw	?	; symbols counted in its scopes (COUNT_DEBUG_SYMBOLS), cf. MODULE_ENTRY +1Ch
DSC_SCOPE_COUNT	dw	?	; E5h scope records naming it (E5_SCOPE_INDEX), cf. MODULE_ENTRY +20h
DSC_CORREL_COUNT	dw	?	; LINNUM records for it, one correlation each (P1_LINNUM), cf. MODULE_ENTRY +28h
DSC_COVERAGE_SIZE	dw	?	; words of COMENT EEh coverage offsets (P1_COMENT_EE), cf. MODULE_ENTRY +32h
DSC_COVERAGE_COUNT	dw	?	; count of COMENT EEh records (P1_COMENT_EE), cf. MODULE_ENTRY +34h
DSC_DEBUG_KIND	db	?	; debug kind, set to 2 (line numbers) by P1_LINNUM when 0, cf. MODULE_ENTRY +10h
DEBUG_SCOPE_ENTRY	ends

; LOCAL_SYMBOL_ENTRY: a kept local symbol (class 0 or 1 in a COMENT E6h record), a copy of the
; 9-byte DEBUG_SYMBOL_REC at 290h, in the far buffer at LOCAL_SYMBOLS_PTR (E6_KEEP_LOCAL); sorted
; by COMPARE_DEBUG_ENTRIES and written by SORT_DEBUG_ENTRIES.
LOCAL_SYMBOL_ENTRY	struc
LS_NAME	dw	?	; name number (E6_NEXT_SYMBOL via DE_NAME)
LS_TYPE	dw	?	; type index, rebased (E6_NEXT_SYMBOL via DE_TYPE)
LS_OFFSET	dw	?	; offset, third sort key (COMPARE_DEBUG_ENTRIES)
LS_SEGMENT	dw	?	; segment frame, second sort key (COMPARE_DEBUG_ENTRIES)
LS_CLASS	db	?	; class byte, low two bits the first sort key (COMPARE_DEBUG_ENTRIES)
LOCAL_SYMBOL_ENTRY	ends

; CORRELATION_ENTRY: a TDINFO line correlation (8 bytes) in the far buffer at CORRELATION_PTR
; (pool 375h, 8 * MAX_MODULE_CORRELATIONS bytes), made per segment change by WRITE_LINE_NUMBERS;
; sorted through CORRELATION_INDEX_PTR (COMPARE_DEBUG_KEYS) and written by FINISH_MODULE_DEBUG.
CORRELATION_ENTRY	struc
CR_SEGMENT	dw	?	; debug segment number from FIND_DEBUG_SEGMENT, the sort key (WRITE_LINE_NUMBERS, COMPARE_DEBUG_KEYS)
CR_SOURCE	dw	?	; source file number, CURRENT_SOURCE_FILE (WRITE_LINE_NUMBERS)
CR_LINE_INDEX	dw	?	; number of its first line number, DEBUG_LINES_COUNT+1 (WRITE_LINE_NUMBERS)
CR_LINE_COUNT	dw	?	; count of its line numbers, added per LINNUM record (WRITE_LINE_NUMBERS)
CORRELATION_ENTRY	ends

; COVERAGE_REC: head of one COMENT EEh coverage record copied into the far buffer at
; COVERAGE_BUFFER_PTR by P2_COMENT_EE; CV_COUNT offset words follow. Sorted (COMPARE_KEYS) and
; written by FINISH_MODULE_DEBUG.
COVERAGE_REC	struc
CV_SEGMENT	dw	?	; segment entry (MODULE_SEGMENT_BASE + 10*(index-1)), the sort key (P2_COMENT_EE, COMPARE_KEYS)
CV_COUNT	dw	?	; count of the offset words that follow, each moved by the segment's start offset (P2_COMENT_EE)
COVERAGE_REC	ends

; ---- The scratch entry at DS:290h: the debug record being built, one of several kinds -------

; DEBUG_SYMBOL_REC: TDINFO symbol (9 bytes) at 290h, built by E6_NEXT_SYMBOL (COMENT E6h) and
; WRITE_DEBUG_SYMBOL (globals), written at DEBUG_SYMBOL_NEXT_POS or kept by E6_KEEP_LOCAL.
DEBUG_SYMBOL_REC	struc
DE_NAME	dw	?	; name number (E6_NEXT_SYMBOL, WRITE_DEBUG_SYMBOL)
DE_TYPE	dw	?	; type index, moved by MODULE_TYPE_BASE from 18h up (E6_NEXT_SYMBOL); symbol +10h (WRITE_DEBUG_SYMBOL)
DE_OFFSET	dw	?	; offset or low word of the value (E6_STORE_ADDRESS, E6_STORE_WORD, E6_DWORD, DEBUG_SYMBOL_VALUE)
DE_SEGMENT	dw	?	; frame or high word of the value, 0 for a word (E6_STORE_ADDRESS, E6_STORE_WORD, E6_DWORD)
DE_CLASS	db	?	; class byte: low 3 bits the value kind (E6_CLASS_HANDLERS), 1 or'ed in for an absolute segment address (E6_SEGMENT_ADDRESS, WRITE_DEBUG_SYMBOL)
DEBUG_SYMBOL_REC	ends

; DEBUG_MEMBER_REC: TDINFO member entry (5 bytes) at 290h, P2_E2_NEXT for COMENT E2h/E4h.
DEBUG_MEMBER_REC	struc
DEM_INFO	db	?	; info byte from the record, 40h/C0h for a list start/end (P2_E2_NEXT)
DEM_NAME	dw	?	; name number of the member, or the first word of a 40h/C0h entry (P2_E2_NEXT)
DEM_TYPE	dw	?	; type index (E2h) or word value (E4h) of the member (P2_E2_NEXT)
DEBUG_MEMBER_REC	ends

; DEBUG_TYPE_REC: TDINFO type entry at 290h, 8 or 16 bytes (CX), built by P2_COMENT_E3 and the
; E3_TYPE_xx handlers (which run with DI at DET_DATA), written by E3_WRITE_ENTRY.
DEBUG_TYPE_REC	struc
DET_ID	db	?	; kind of type from the record (P2_COMENT_E3)
DET_NAME	dw	?	; name number (P2_COMENT_E3); E3_TYPE_2E keeps it in LAST_CLASS_TYPE
DET_SIZE	dw	?	; size word from the record (P2_COMENT_E3; meaning from TDINFO, inferred)
DET_DATA	db	?	; first kind-specific byte: a copied byte (E3_TYPE_INDEXED, E3_TYPE_24), 0 (E3_TYPE_30)
DET_INDEX	dw	?	; type index (E3_TYPE_1A, E3_STORE_INDEX) or class index (E3_TYPE_2E)
DET_EXTRA_NAME	dw	?	; name number of kind 30h (E3_TYPE_30); other kinds' third word (inferred)
DET_UNUSED_A	db	6 dup (?)	; rest of a 16-byte entry, kind specific (E3_TYPE_2D, E3_TYPE_22; meaning unknown)
DEBUG_TYPE_REC	ends

; DEBUG_CLASS_REC: TDINFO C++ class entry (11 bytes) at 290h, P2_COMENT_ED (class record),
; written at DEBUG_CLASSES_POS + 11 * class number.
DEBUG_CLASS_REC	struc
DEC_PARENT_INDEX	dw	?	; number of its first parent list word, DEBUG_PARENTS_COUNT+1 (P2_COMENT_ED)
DEC_PARENT_COUNT	dw	?	; count of parents from the record, added to DEBUG_PARENTS_COUNT (P2_COMENT_ED)
DEC_MEMBER_LIST	dw	?	; first member list index, MEMBER_LIST_INDEX (P2_COMENT_ED)
DEC_NAME	dw	?	; name of the class, LAST_CLASS_TYPE from the kind 2Eh type (P2_COMENT_ED)
DEC_WORD_8	dw	?	; word copied from the record (P2_COMENT_ED; meaning unknown)
DEC_FLAGS	db	?	; byte copied from the record (P2_COMENT_ED; flags, inferred)
DEBUG_CLASS_REC	ends

; DEBUG_OVERLOAD_REC: TDINFO overload entry (8 bytes) at 290h, P2_COMENT_ED (overload list),
; written at 33Dh's position.
DEBUG_OVERLOAD_REC	struc
DEO_INDEX	dw	?	; source file number: index from the record plus MODULE_SOURCE_BASE (P2_COMENT_ED)
DEO_WORD_2	dw	?	; word copied from the record (P2_COMENT_ED; meaning unknown)
DEO_BYTE_4	dw	?	; byte from the record widened to a word (P2_COMENT_ED; meaning unknown)
DEO_NAME	dw	?	; name number (P2_COMENT_ED, LOOKUP_NAME_SKIP)
DEBUG_OVERLOAD_REC	ends

; DEBUG_SOURCE_REC: TDINFO source file entry (6 bytes) at 290h, WRITE_SOURCE_ENTRY (no numbered
; operands; for completeness).
DEBUG_SOURCE_REC	struc
DSF_NAME	dw	?	; name number of the file (WRITE_SOURCE_ENTRY's AX)
DSF_TIME	dd	?	; two words from the record, the file's date and time (inferred)
DEBUG_SOURCE_REC	ends

; ---- DS records of the debug header and the current module ----------------------------------

; DEBUG_MODULE_REC: TDINFO module record (16 bytes) of the current module at DS:2A0h, set up by
; P2_NEW_MODULE, completed and written by FINISH_MODULE_DEBUG. (Existing equates: 2A4h
; DEBUG_MOD_SYMBOL_INDEX, 2A6h DEBUG_MOD_SYMBOL_COUNT, 2AEh DEBUG_MOD_CORR_COUNT.)
DEBUG_MODULE_REC	struc
DM_NAME	dw	?	; name number of the module (P2_NEW_MODULE)
DM_FLAGS	dw	?	; MODULE_ENTRY +30h/+31h (COMENT EAh bytes, language and model in TDINFO), bit 7 cleared (P2_NEW_MODULE)
DM_SYMBOL_INDEX	dw	?	; number of its first symbol (FINISH_MODULE_DEBUG)
DM_SYMBOL_COUNT	dw	?	; count of its symbols (FINISH_MODULE_DEBUG)
DM_SOURCE_INDEX	dw	?	; number of its first source file, DEBUG_SOURCE_FILES_COUNT+1, or 0 (P2_NEW_MODULE)
DM_SOURCE_COUNT	dw	?	; count of source files, MODULE_ENTRY +24h (P2_NEW_MODULE)
DM_CORREL_INDEX	dw	?	; number of its first correlation, DEBUG_CORRELATIONS_COUNT+1, or 0 (P2_NEW_MODULE)
DM_CORREL_COUNT	dw	?	; count of correlations: MODULE_ENTRY +28h, then CORRELATION_COUNT (P2_NEW_MODULE, FINISH_MODULE_DEBUG)
DEBUG_MODULE_REC	ends

; DEBUG_MODEXT_REC: the module's 8-byte class extension record at DS:2B0h (DEBUG_MODEXT_RECORD),
; written by FINISH_MODULE_DEBUG when the header has class data.
DEBUG_MODEXT_REC	struc
DMX_OVERLOAD_INDEX	dw	?	; first overload number, DEBUG_OVERLOADS_COUNT+1 (P2_NEW_MODULE)
DMX_OVERLOAD_COUNT	dw	?	; count of overloads, MODULE_OVERLOAD_COUNT (FINISH_MODULE_DEBUG)
DMX_CLASS_INDEX	dw	?	; first class number, DEBUG_CLASSES_COUNT+1 (P2_NEW_MODULE)
DMX_CLASS_COUNT	dw	?	; count of classes, MODULE_CLASS_COUNT (FINISH_MODULE_DEBUG)
DEBUG_MODEXT_REC	ends

; DEBUG_HEADER_REC: the TDINFO header at DS:4D8h, 30h bytes plus a 20h-byte extension, cleared
; (28h words) at link start, filled by SUM_DEBUG_COUNTS and the header writer (magic at @0751C).
; Each field already has a DS equate where noted; SUM_DEBUG_COUNTS reaches them as [di+N].
; Pass 2 reuses the counts as running numbers (SUM_DEBUG_COUNTS clears them, types restart at 17h).
DEBUG_HEADER_REC	struc
DH_MAGIC	dw	?	; 52FBh (header writer @0751C)
DH_VERSION	dw	?	; 300h, or 209h with /z2 (header writer)
DH_NAMES_SIZE	dd	?	; size of the names pool (DEBUG_NAMES_POOL_SIZE 4DCh)
DH_NAMES_COUNT	dw	?	; number of names (DEBUG_NAMES_COUNT 4E0h)
DH_TYPES_COUNT	dw	?	; number of types (DEBUG_TYPES_COUNT 4E2h); +17h predefined (SUM_DEBUG_COUNTS)
DH_MEMBERS_COUNT	dw	?	; number of members (DEBUG_MEMBERS_COUNT 4E4h)
DH_SYMBOLS_COUNT	dw	?	; number of symbols (DEBUG_SYMBOLS_COUNT 4E6h); globals added (SUM_DEBUG_COUNTS)
DH_GLOBALS_COUNT	dw	?	; number of globals (DEBUG_GLOBALS_COUNT 4E8h)
DH_MODULES_COUNT	dw	?	; number of modules (DEBUG_MODULES_COUNT 4EAh)
DH_LOCALS_COUNT	dw	?	; number of locals, sum of MODULE_ENTRY +1Eh (4ECh, no equate; TDINFO name, inferred)
DH_SCOPES_COUNT	dw	?	; number of scopes (DEBUG_SCOPES_COUNT 4EEh)
DH_LINES_COUNT	dw	?	; number of line numbers (DEBUG_LINES_COUNT 4F0h)
DH_SOURCES_COUNT	dw	?	; number of source files (DEBUG_SOURCE_FILES_COUNT 4F2h)
DH_SEGMENTS_COUNT	dw	?	; number of segments (DEBUG_SEGMENTS_COUNT 4F4h)
DH_CORRELATIONS_COUNT	dw	?	; number of correlations (DEBUG_CORRELATIONS_COUNT 4F6h)
DH_IMAGE_SIZE	dd	?	; size of the program image in the file, with the FBOV overlay data (header writer @07558)
DH_UNUSED_24	db	4 dup (?)	; (meaning unknown; TDINFO debugger hook, inferred) left zero
DH_CASE_SENSITIVE	db	?	; CASE_SENSITIVE (header writer @07533)
DH_UNUSED_29	db	5 dup (?)	; (meaning unknown) left zero
DH_EXTENSION_SIZE	dw	?	; size of the extension after 30h, 0 / 20h / 0Ch (DEBUG_EXTENSION_SIZE 506h)
DH_CLASSES_COUNT	dw	?	; number of C++ classes (DEBUG_CLASSES_COUNT 508h)
DH_PARENTS_COUNT	dw	?	; number of class parent words (DEBUG_PARENTS_COUNT 50Ah)
DH_UNUSED_34	dw	?	; (meaning unknown) 50Ch, left zero
DH_OVERLOADS_COUNT	dw	?	; number of overloads (DEBUG_OVERLOADS_COUNT 50Eh)
DH_SCOPE_CLASSES_COUNT	dw	?	; number of 4-byte scope class entries: DH_SCOPES_COUNT when HAS_SCOPE_CLASSES, else 0 (510h, SUM_DEBUG_COUNTS)
DH_MODULE_CLASSES_COUNT	dw	?	; number of 8-byte DEBUG_MODEXT_RECs: DH_MODULES_COUNT when classes or overloads exist (DEBUG_CLASSES_COPY 512h, SUM_DEBUG_COUNTS)
DH_COVERAGE_SIZE	dw	?	; total COMENT EEh size of all modules (DEBUG_EE_TOTAL_SIZE 514h)
DH_INFO_SIZE	dd	?	; size of the debug information after the header (DEBUG_INFO_SIZE 516h)
DH_UNUSED_42	db	0Eh dup (?)	; (meaning unknown) rest of the 20h-byte extension, left zero
DEBUG_HEADER_REC	ends

; ---------------------------------------------------------------------------------------------
; Group D: .DEF file records, NE import/export tables, NE entry table, .DEF keyword table,
; code-packing size table.
; ---------------------------------------------------------------------------------------------

; DEF_EXPORT_REC: one export, from an EXPORTS line of the .DEF file (DEF_EXPORTS copies the
; parse buffer 7670h..7679h into it) or from an EXPDEF comment (NEW_EXPORT, then filled at 9B63h).
; Pool 7660h (DEF_RECORD_POOL_SEG), 10 bytes, linked from EXPORT_LIST / EXPORT_LIST_TAIL.
DEF_EXPORT_REC	struc
EX_NEXT	dw	?	; next export record, 0 ends the list (DEF_EXPORTS @@10, NEW_EXPORT, BUILD_RESIDENT_NAMES)
EX_NAME	dw	?	; entry (exported) name: .DEF name-pool entry; global name entry once EX_FLAGS has 80h (RESOLVE_EXPORTS)
EX_INTERNAL	dw	?	; internal name: .DEF name-pool entry; symbol entry once EX_FLAGS has 80h (RESOLVE_EXPORTS, BUILD_ENTRY_TABLE)
EX_ORDINAL	dw	?	; ordinal after @, 0 = none yet, FFFFh = export dropped (RESOLVE_EXPORTS @@9; ASSIGN_ORDINALS, ORDINAL_BELOW)
EX_FLAGS	db	?	; 1 RESIDENTNAME, 2 NODATA, 4 parameter words given, 8 ordinal given, 80h resolved to a symbol (DEF_EXPORTS, RESOLVE_EXPORTS)
EX_PARAM_WORDS	db	?	; parameter word count from the EXPORTS line (DEF_EXPORTS via NEW_EXPORT_PARAM_WORDS; never read in the core)
DEF_EXPORT_REC	ends
EX_NAME_ENTRY	equ	EX_NAME	; after RESOLVE_EXPORTS (flag 80h): global name entry of the exported name
EX_SYMBOL	equ	EX_INTERNAL	; after RESOLVE_EXPORTS (flag 80h): symbol entry of the internal name

; DEF_IMPORT_REC: one import from an IMPORTS line of the .DEF file (DEF_IMPORTS copies the
; parse buffer 767Ah..7683h into it). Pool 7660h (DEF_RECORD_POOL_SEG), 10 bytes, linked from
; IMPORT_LIST / IMPORT_LIST_TAIL; turned into IMPORT_RECs by PROCESS_DEF_IMPORTS.
DEF_IMPORT_REC	struc
IM_NEXT	dw	?	; next import record, 0 ends the list (DEF_IMPORTS @@8, PROCESS_DEF_IMPORTS)
IM_INTERNAL	dw	?	; internal name (.DEF name pool), defaults to the entry name (DEF_IMPORTS, FIND_DUPLICATE_IMPORT)
IM_MODULE	dw	?	; module name (.DEF name pool) (DEF_IMPORTS via DEF_IMPORT_MODULE; PROCESS_DEF_IMPORTS)
IM_ENTRY	dw	?	; entry name (.DEF name pool), 0 when imported by ordinal (DEF_IMPORTS, PROCESS_DEF_IMPORTS)
IM_ORDINAL	dw	?	; entry ordinal, 0 when imported by name (DEF_IMPORTS via DEF_IMPORT_ORDINAL; PROCESS_DEF_IMPORTS)
DEF_IMPORT_REC	ends

; DEF_SEGMENT_REC: one line of the SEGMENTS statement. Pool 7660h (DEF_RECORD_POOL_SEG),
; 12 bytes cleared by DEF_SEGMENTS, linked from DEF_SEGMENT_LIST / DEF_SEGMENT_LIST_TAIL;
; applied to the segments by APPLY_DEF_ATTRIBUTES.
DEF_SEGMENT_REC	struc
DSEG_NEXT	dw	?	; next SEGMENTS record, 0 ends the list (DEF_SEGMENT_LINK, APPLY_DEF_ATTRIBUTES)
DSEG_NAME	dw	?	; segment name (.DEF name pool) (DEF_SEGMENT_FIRST, APPLY_DEF_ATTRIBUTES)
DSEG_CLASS	dw	?	; class name after CLASS (.DEF name pool), 0 = CODE class assumed (DEF_SEGMENT_FIRST, APPLY_DEF_ATTRIBUTES)
DSEG_NUMBER	dw	?	; a number given after the class; stored but never read (DEF_SEGMENT_FIRST) (meaning unknown; inferred min. allocation)
DSEG_ATTR_MASK	dw	?	; OR of the keywords' KW_GROUP bits: which attribute groups the line set (DEF_SEGMENT_FIRST @@5, APPLY_DEF_ATTRIBUTES)
DSEG_ATTR_VALUE	dw	?	; attribute bits from the keywords' KW_VALUE, for ATTRIBUTES_TO_FLAGS (DEF_SEGMENT_FIRST @@5, APPLY_DEF_ATTRIBUTES)
DEF_SEGMENT_REC	ends

; IMPORT_REC: one imported symbol (from an IMPDEF comment or a .DEF IMPORTS line), the copy of
; the DS buffer IMPORT_ENTRY_NAME..IMPORT_SYMBOL+2 (6DDh..6E8h) made by NEW_IMPORT.
; Pool 802h (IMPORT_TABLE_SEG), 12 bytes; an imported symbol's SYMBOL +2 holds its offset (NEW_IMPORT).
IMPORT_REC	struc
IMP_ENTRY_NAME	dw	?	; name entry of the entry in its module (used only when IMP_ORDINAL = 0) (NEW_IMPORT, BUILD_MODULE_REFS @@7)
IMP_MODULE	dw	?	; pass 1: name entry of the module (NEW_IMPORT; BUILD_MODULE_REFS @@4)
IMP_ORDINAL	dw	?	; ordinal of the entry, 0 when imported by name (bit 15 masked off by NE_ADD_RELOCATION; DEBUG_SYMBOL_FLAG20)
IMP_REFERENCED	dw	?	; pass 1: 0 from NEW_IMPORT, FFFFh once a fixup/extern uses it (PROCESS_MODULE; BUILD_MODULE_REFS, SYMBOL_IS_LINKED)
IMP_SYMBOL_NAME	dw	?	; name entry of the internal name, whose symbol is marked imported (NEW_IMPORT via IMPORT_SYMBOL)
IMP_MODULE_IMPNAME	dw	?	; IMPORT_NAME_ENTRY of the module name (BUILD_MODULE_REFS; DEBUG_SYMBOL_FLAG20 reads its name)
IMPORT_REC	ends
IMP_MODREF_INDEX	equ	IMP_MODULE	; after BUILD_MODULE_REFS: 1-based index of the module in the NE module reference table (NE_ADD_RELOCATION)
IMP_NAME_OFFSET	equ	IMP_REFERENCED	; after BUILD_MODULE_REFS: offset of the entry name in the NE imported names table, for by-name imports (NE_ADD_RELOCATION)

; IMPORT_NAME_ENTRY: one name in the NE imported names table being laid out (a module name or
; an entry name, each once). Pool 7CAh (IMPORT_NAMES_SEG, end IMPORT_NAMES_END), 6 bytes,
; added by FIND_OR_ADD_NAME_COUNT for BUILD_MODULE_REFS.
IMPORT_NAME_ENTRY	struc
IN_NAME	dw	?	; global name entry of the name (FIND_OR_ADD_NAME_COUNT compares it; DEBUG_SYMBOL_FLAG20)
IN_MODREF	dw	?	; for a module name: its 1-based module reference index; not set for entry names (BUILD_MODULE_REFS)
IN_NAME_OFFSET	dw	?	; offset of the name in the NE imported names table (running size + 1, past the leading 0 byte) (FIND_OR_ADD_NAME_COUNT)
IMPORT_NAME_ENTRY	ends

; ENTRY_BUNDLE_REC, FIXED_ENTRY_REC, MOVABLE_ENTRY_REC: the NE entry table exactly as written to
; the file (Microsoft NE format): bundles of a 2-byte header then entries of 3 bytes (fixed
; segment) or 6 bytes (movable). Pool 7D2h (ENTRY_TABLE_SEG), built by BUILD_ENTRY_TABLE through
; NEW_BUNDLE, SKIP_ORDINALS_BUNDLE, ADD_FIXED_ENTRY, ADD_MOVABLE_ENTRY; searched by FIND_ENTRY.
ENTRY_BUNDLE_REC	struc
ET_COUNT	db	?	; number of entries in the bundle, 0 ends the table (NEW_BUNDLE, ADD_*_ENTRY inc, FIND_ENTRY)
ET_SEGMENT	db	?	; 0 = unused ordinals (SKIP_ORDINALS_BUNDLE), FFh = movable entries, else the fixed segment number (NEW_BUNDLE, FIND_ENTRY)
ENTRY_BUNDLE_REC	ends

FIXED_ENTRY_REC	struc
ET_FIXED_FLAGS	db	?	; 1 exported, 2 uses the shared data segment (ADD_FIXED_ENTRY from [bp-0Eh] of BUILD_ENTRY_TABLE)
ET_FIXED_OFFSET	dw	?	; offset of the entry point in its segment (ADD_FIXED_ENTRY, FIND_ENTRY)
FIXED_ENTRY_REC	ends

MOVABLE_ENTRY_REC	struc
ET_MOVABLE_FLAGS	db	?	; 1 exported, 2 uses the shared data segment (ADD_MOVABLE_ENTRY)
ET_INT_3F	dw	?	; the bytes CDh 3Fh of INT 3Fh (ADD_MOVABLE_ENTRY copies INT_3F_BYTES)
ET_MOVABLE_SEGMENT	db	?	; NE segment number of the entry point (ADD_MOVABLE_ENTRY, FIND_ENTRY)
ET_MOVABLE_OFFSET	dw	?	; offset of the entry point in its segment (ADD_MOVABLE_ENTRY, FIND_ENTRY)
MOVABLE_ENTRY_REC	ends

; DEF_KEYWORD_REC: the attribute part of a .DEF keyword table entry. The table at 0A9F7h in CS
; has 25h entries of 8 bytes: a word pointing to the counted keyword, then these 6 bytes;
; FIND_DEF_KEYWORD (via DEF_TOKEN) returns BX pointing here (entry + 2) and AL = 6 + index.
DEF_KEYWORD_REC	struc
KW_ALLOWED	dw	?	; where the keyword may appear: 1 CODE, 2 DATA, 4 SEGMENTS, 8 EXETYPE (tested as a byte: DEF_SEGMENT_ATTRIBUTES, DEF_EXETYPE)
KW_GROUP	dw	?	; attribute group bits the keyword sets; a group given twice is .DEF error 10h (DEF_SEGMENT_ATTRIBUTES, DEF_SEGMENT_FIRST)
KW_VALUE	dw	?	; attribute bits within the group, or for EXETYPE the NE target OS: 1 OS2, 2 WINDOWS, 3 DOS4 (DEF_EXETYPE)
DEF_KEYWORD_REC	ends

; Stack frames: the arguments (positive) and locals (negative) of the routines that set up BP,
; used as [bp+NAME].
; READ_FIELD frame: push bp / mov bp,sp / sub sp,8Ah; register inputs BX, SI, DI saved to locals; 5 calls (@00B69-@00BCC). It reads one command-line field (TLINK.CFG first while CONFIG_FILE_STATE is FFh).
RC_DEFAULT_LIST	equ	-2	; BX on entry: list whose first name gives a missing field its default name (OBJ_FILE_LIST, OUTPUT_NAME_LIST or 0, call sites @00B92/@00BA8); cleared once used (@00AA3, @00AAA)
RC_DEFAULT_EXT	equ	-4	; SI on entry: CS address of the 4-byte default extension (10A1h etc., @00B61-@00BC4), copied after a name without one (@00AEE)
RC_LIST_TAIL	equ	-6	; DI on entry: DS address of the field's list head (136h-13Eh); then the last name record, new ones are linked to it (@00A6C-@00A71)
RC_EXT_ADDED	equ	-8	; byte: 1 once a default extension was appended (@00AFA); returned in BL (@00B0E), kept by the caller as OUTPUT_EXT_DEFAULTED (@00B99)
RC_CFG_PATH	equ	-8Ah	; 82h-byte buffer: TLINK.CFG's path, from SEARCH_FILE or the program directory (FIND_PROGRAM_PATH), opened at @00A2E
; READ_FIXDAT frame: push bp / mov bp,sp / sub sp,4; register arguments only.
RF_DISP_LOW	equ	-2	; low word of the target displacement read from the FIXUPP subrecord (@01FE8, @02006); written only, never read back
RF_DISP_HIGH	equ	-4	; high word of the displacement of a 32-bit record (RECORD_IS_32BIT, @01FF7, @02015); written only, never read back
; P1_COMDEF_NAMES frame: push bp / mov bp,sp / sub sp,0Ah; entered by jmp from P1_COMDEF (AX=0) and P1_LCOMDEF (AX=4), left by jmp SKIP_RECORD. It is the COMDEF/LCOMDEF reader; the name is misleading.
CC1_FLAGS	equ	-2	; byte: symbol flags, AX|8 (8 = communal, 4 = local LCOMDEF, @022CA); stored at the symbol's +0Eh (@02384)
CC1_KIND	equ	-6	; the communal's data type: segment entry of a type index <= 60h, else type-63h: FFFEh far, FFFFh near (@022F9-@02309); to symbol +0 and communal record +4
CC1_SIZE_LOW	equ	-8	; low word of the communal size (count * element size for far, F_LXMUL@ @02354); to communal record +6 (@023C4)
CC1_SIZE_HIGH	equ	-0Ah	; high word of the communal size (@0235C); to communal record +8 (@023CB)
; P2_NEW_MODULE frame: push bp / mov bp,sp / sub sp,82h; no arguments.
PNM_MODULE_FLAGS	equ	-2	; word at MODULE_NAME+30h of the current module record with bit 7 cleared (@025A4-@025AB), stored as the debug module record's +2 (@025BF) (meaning inferred: flags)
PNM_FILE_NAME	equ	-82h	; 80h-byte counted string: the input file's base name from INPUT_FILE_NAME, upper-cased (@0254F-@02566), looked up with NAME_LOOKUP_COPY
; P2_COMENT_E5 frame: push bp / mov bp,sp / sub sp,8; register arguments only.
P2E5_SEGMENT	equ	-2	; the scope's segment: OMF segment index, or the segment entry of the extern symbol it names (@02AD4, @02BC8)
P2E5_OFFSET	equ	-4	; 0, or the extern symbol's offset (+4, @02BC4); when not 0 it becomes DEBUG_SEGMENT_BASE (@02B5E-@02B65)
P2E5_SCOPE	equ	-6	; offset of the new 16h-byte scope record on the scope stack (SCOPE_STACK_TOP, @02AFF); its +8 gets the record's word (@02B88)
P2E5_FROM_SYMBOL	equ	-8	; byte: FFh when the segment came from an extern symbol (@02BCB), so it is already an entry and LINNUM_LAST_SEGMENT is reset (@02B38-@02B3E)
; START_DATA_RECORD frame: push bp / mov bp,sp / lea sp,[bp-4] (lea instead of sub).
SDR_BASE_LOW	equ	-2	; AX on entry: low word of the offset added to the record's offset (@042FE, @04334); callers pass the symbol's +4 or the segment's +6
SDR_BASE_HIGH	equ	-4	; high word of that offset: the segment entry's byte +8 (@04301-@04307, @04337)
; SUM_DEBUG_COUNTS frame: push bp / mov bp,sp / sub sp,0Ah; no arguments. BP is also reloaded inside: offset ASSIGN_SYMBOL_NUMBER as a callback (@04B2A-@04B37) and 49C8h as a CS table pointer (@04DFD-@04E20), both pushed/popped around.
SDC_MODULE	equ	-6	; current module entry (SI) while its counts are added (@04A87, @04A96, @04AA5)
SDC_MODULE_POOL	equ	-8	; current module pool record, MODULE_POOLS (732h) stepping by 8 up to 74Ah (@04A51, @04B17, @04C36)
SDC_TYPE_MAP_SEG	equ	-0Ah	; segment of the type renumbering table being filled: TYPE_MAP_LOW, then TYPE_MAP_HIGH past 64K (@04C3E, @04CAA, @04CC5)
SDC_START_POS_LOW	equ	-4	; low word of the file position where the debug tables start (@04DF7), subtracted to give DEBUG_INFO_SIZE (@04E29)
SDC_START_POS_HIGH	equ	-2	; high word of that position (@04DFA, @04E2C)
; DEBUG_NAME_NUMBER frame: no frame: BP is a plain register, the current node of a chained name list (@0521E, @0524E); the caller NAME_LOOKUP_COPY pushes BP around it. Node fields: +0/+2 next node handle/offset, +4 number, +6 name.
FNE_NODE_NUMBER	equ	4	; (BP = chain node) +4: the debug name number stored with the name (@052B2-@052B5), returned in AX (@0523E)
FNE_NODE_NAME	equ	6	; (BP = chain node) +6: the counted name (@0522C; written at @052B9-@052C9)
; POOL_ALLOC frame: push bp / mov bp,sp, no locals; ret 2. Each caller pushes the byte count (e.g. @011F5-@011FC: mov di,11h / push di / mov di,7AAh).
PA_SIZE	equ	4	; argument: bytes to allocate (@054F6, @05501)
; FIND_SYMBOL_DEBUG_SCOPE frame: push bp / mov bp,sp, no locals; ret 4. Caller @05F69-@05F6B: push di (symbol), push bx (module).
FMS_MODULE	equ	4	; argument: the module entry whose 11h-byte DEBUG_SCOPE_ENTRYs are searched (@05DAD; pushed last, BX at @05F6A)
FMS_SYMBOL	equ	6	; argument: the symbol entry to match, compared to each entry's extern (@05E1D; pushed first, DI at @05F69)
; RESOLVE_COMMUNALS frame: push bp / mov bp,sp / sub sp,90h; ES:DI = symbol (register). It walks a communal symbol's per-module definitions and keeps the largest far/near one (typed: the first module's); @@19 is the conflict warning.
CC_SIZE_LOW	equ	-90h	; low word of the largest communal size so far (@05E43, @05EAF); to symbol +4 (@05EF8). Its high word is at -0Eh, not next to it
CC_NAME_BUFFER	equ	-8Eh	; 80h-byte buffer: the other module's name as ASCIZ (PSTRING_TO_ASCIZ @060AE-@060D9), appended to the warning text
CC_SIZE_HIGH	equ	-0Eh	; high word of the largest size (@05E47, @05EB6); to symbol +6 (@05EFF)
CC_ENTRY_WORD_A	equ	-0Ch	; CM_RELOC_COUNT of the communal record being looked at (@05E64-@05E68), kept as the best one's (@05EB9)
CC_BEST_WORD_A	equ	-0Ah	; CM_RELOC_COUNT of the chosen communal record (@05EBC); added to the segment's SG_FIXUP_COUNT, EXE_RELOC_COUNT and the module's MD_RELOC_COUNT (@05F48-@05F65)
CC_KIND	equ	-8	; communal kind: the symbol's +0 at first (@05E51), then the chosen record's +4: a segment entry, FFFEh far or FFFFh near (@05E94, @05EBF)
CC_MODULE	equ	-6	; module entry of the chosen definition, FFFFh none yet (@05E4E, @05EB3); named in the warning (@0607C)
; ALLOCATE_COMMUNAL frame: push bp / mov bp,sp / sub sp,0Ah; DI = symbol (register). Places a communal symbol in a segment (near: c_COMDEF in DGROUP; far: FAR_BSS segments named by @@14).
CTB_MODULE	equ	-2	; the symbol's +2, its module, FFFFh = none (@0612F-@06133); stored as the new segments' +4 (@061F2, @06306)
CTB_SIZE_LOW	equ	-4	; low word of the communal size, symbol +4 (@06142)
CTB_SIZE_HIGH	equ	-6	; high word of the communal size, symbol +6 (@06149)
CTB_KIND	equ	-8	; the symbol's +0: segment entry, FFFEh far or FFFFh near (@0614F); FFFFh is the only case reported as over 64K (@06262)
CTB_FIRST_SEGMENT	equ	-0Ah	; first far segment entry made for this symbol, FFFFh until one is made (@06110, @06331-@06337); becomes the symbol's +0 (@061AD-@061B0)
; PROCESS_MODULE frame: frame opened in the middle, after the done check: @@1: push bp / mov bp,sp / sub sp,2; recursive (@06488 call PROCESS_MODULE); SI = module (register).
PM_NEXT_MODULE	equ	-2	; the module entry after this one, whose start offsets end this one's extern and segment ranges; FFFFh when this is the current (last) module (@06410, @06425, @0649C, @064D8)
; MAKE_STUB_SEGMENTS frame: push bp / mov bp,sp / lea sp,[bp-6]; no arguments; [bp-6] unused.
MSS_TABLE_END	equ	-2	; SEGDEF_TABLE_END at the start (@068A7), so that the stub entries added during the loop are not visited (@068B6)
MSS_KIND	equ	-4	; byte: SEGMENT_KIND of the segment (@068CC); 3 or more = overlay (@068D1, @06929)
; CHECK_SEGMENT_SIZE frame: push bp / mov bp,sp / sub sp,0Ch; no arguments; [bp-0Ch] unused. Lays out the segments that combine, in sort-list order, and checks 64K.
CSS_END_LOW	equ	-2	; low word of the segment's length, then of its combined end, aligned start + length (@06B34, @06BE0); STACK_END_LOW for the stack (@06C12-@06C15)
CSS_END_HIGH	equ	-4	; high word of the same (@06B3D, @06BE3, @06C18)
CSS_SORT_INDEX	equ	-6	; offset in the sort list (SORT_LIST_SEG) of the current segment (@06AF0, @06C1E)
CSS_PACK_RECORD	equ	-8	; 6-byte pack-size record (pool 7EAh, PACK_SIZE_TABLE_SEG) of the current leader (@06B6F), updated with the end (@06BFD-@06C08)
CSS_KIND	equ	-0Ah	; byte: SEGMENT_KIND of the segment (@06B01); FFh = stack (@06B04, @06C0C)
; FIND_PAIR_VALUE frame: push bp / mov bp,sp, no locals; ret 2. Caller @06E7A-@06E7C pushes the group name.
FPV_NAME	equ	4	; argument: the name (group name) looked up in the pair table (@06CFF)
; ASSIGN_FRAMES frame: push bp / mov bp,sp / sub sp,1Ah; no arguments. Builds the 14h-byte frame entries (ALLOC_GROUP_ENTRY) from the sorted segments; checks group overlap and 64K.
CG_GROUP_NAME	equ	-2	; the segment's group name taken from its segment-table +0 (replaced by FFFFh, @06E60-@06E63); FFFFh = no group
CG_RELOC_COUNT	equ	-4	; SG_FIXUP_COUNT taken from the segment (cleared, @06E52-@06E56), stored in the frame's GE_RELOC_COUNT for its first segment (@06FB9) and added for the others (@0704D)
CG_SORT_INDEX	equ	-6	; offset of the current segment in the sort list (@06DD6, @06DCA)
CG_PACK_SEGMENT	equ	-8	; with /P: the last code segment (kind 1) seen, FFFFh after any other (@07111-@0711C); FITS_PACKED_FRAME packs into its frame (@06F70-@06F7E)
CG_PACK_SIZE	equ	-0Ah	; that segment's frame size (frame +0Dh, @07123-@07127), passed to FITS_PACKED_FRAME (@06F76)
CG_LENGTH_HIGH	equ	-0Ch	; high byte (as a word) of the segment length, segdef +8 (@06E43-@06E49)
CG_LENGTH_LOW	equ	-0Eh	; low word of the segment length, segdef +6 (@06E3C-@06E40)
CG_FRAME_FIRST	equ	-10h	; the frame's +4, its first segment (@0700D-@07011), compared at @070DF
CG_GROUP_LAST	equ	-12h	; sort-list offset of the current group's last segment (FIND_PAIR_VALUE, @06E80); FFFFh outside a group or at its end (@06E8E, @06F05)
CG_CURRENT_GROUP	equ	-14h	; name of the group being built (@06E83); FFFFh at the start
CG_KIND	equ	-16h	; byte: SEGMENT_KIND of the segment (@06E2D): 1 code, FFh stack, 3+ overlay
CG_ACBP	equ	-18h	; byte: the segment's attributes, segdef +9 (@06E30-@06E34); written only, the code uses DL
CG_LAST_FRAME	equ	-1Ah	; the frame entry last allocated, FFFFh none (@06DC0, @06FB0); a new-exe segment may reuse it while empty (@06F83-@06F9D)
; LAYOUT_FRAMES frame: push bp / mov bp,sp / sub sp,6; no arguments; [bp-6] unused. It also gives every frame its address.
CST_FRAME_SIZE	equ	-2	; the frame's +0Dh, its size (@0721F-@07223, @0727F-@07283); becomes INITIAL_SP for the stack frame (@072C8-@072CB)
CST_HAVE_STACK	equ	-4	; byte: 1 when STACK_SEGMENT is set in an old-style EXE (@072E5), tested at @07309
; WRITE_DEBUG_HEADER frame: push bp / mov bp,sp / sub sp,4; AX on entry (register). It actually works out the file position after the image and writes the debug header there.
EPA_END_LOW	equ	-4	; low word of the file position after the image (@07513), where the debug information starts (@07536, @075AB)
EPA_END_HIGH	equ	-2	; high word of that position (@07516, @07539, @075AE)
; MAP_SEGMENT_LINE frame: push bp / mov bp,sp / sub sp,1Ah; ret 2: one argument pushed by MAP_SEGMENTS (@07B70); [bp-12h] unused.
MSL_DETAILED	equ	4	; argument: 1 for the detailed map line with /s (@07940), as MAP_SEGMENTS got it
MSL_NAME	equ	-2	; segment name, segdef +0 (@078CC-@078CF)
MSL_CLASS	equ	-4	; class name, segdef +2 (@078D2-@078D6)
MSL_MODULE	equ	-6	; module, segdef +4, FFFFh none (@078D9-@078DD, @07A41)
MSL_FRAME	equ	-8	; the frame's paragraph (frame +8, or +6 its number in a new exe), or the segment-table word when it has no frame (@07915, @07934)
MSL_OFFSET_LOW	equ	-0Ah	; low word of the segment's address, segment-table +6 (@078F2-@078F6)
MSL_OFFSET_HIGH	equ	-0Ch	; high byte (as a word) of that address, segment-table +8 (@078F9-@078FF)
MSL_END_LOW	equ	-0Eh	; low word of SEGMENT_EXTENT's end address (@07949)
MSL_END_HIGH	equ	-10h	; high word of the end address (@0794C)
MSL_GROUP_NAME	equ	-14h	; group name (frame +2), FFFFh none (@07910, @07922)
MSL_LENGTH_LOW	equ	-16h	; low word of the length, segdef +6 (@078E0-@078E4)
MSL_ACBP	equ	-18h	; byte: attributes, segdef +9 (@078C5-@078C9), printed as ACBP= (@07A7A)
MSL_LENGTH_HIGH	equ	-1Ah	; byte: high byte of the length, segdef +8 (@078E7-@078EB)
; MAP_SEGMENTS frame: push bp / mov bp,sp / sub sp,2; AX on entry (register), 0 from the caller at @0861A.
MSG_DETAILED	equ	-2	; AX on entry: 0 the plain segment list, 1 the detailed map (@07A98, @07AA4, @07B5B); passed on to MAP_SEGMENT_LINE (@07B70)
; IMAGE_PAGE_CALLBACK frame: far heap callback: push bp / mov bp,sp; retf 8. Called from RH_DISPATCH_NODE (heap OVREXMEM.ASM) as pascal (option, metadata far, operation); +6 option and +0Ah metadata segment not used.
IPC_REQUEST	equ	0Ch	; argument: the heap's operation: 1 discard (write the page out), 2 reload (read it back) (@08953-@0895A)
IPC_HANDLE	equ	8	; argument: offset of the registered handle word; minus 832h gives the image page index (@08962-@08965)
; PROCESS_FILES frame: push bp / mov bp,sp / sub sp,80h; no arguments.
PF_PATH_BUFFER	equ	-80h	; 80h-byte buffer: the file found along the LIB search paths (TRY_PATHS, @08D7C), copied to INPUT_FILE_NAME (@08D91-@08D97)
; HEAP_CALLBACK frame: far heap callback: push bp / mov bp,sp; retf 8 (same arguments as IMAGE_PAGE_CALLBACK).
HC_REQUEST	equ	0Ch	; argument: the heap's operation; 1 = block discarded (@08FE6)
HC_HANDLE	equ	8	; argument: offset of the handle word, the FL_CACHE_HANDLE field (+0Ch) of a file table entry (FILE_ENTRY); minus 0Ch gives the entry, whose FL_CACHED is cleared (@08FF1-@08FF7)
; HASH_NAME frame: no frame: push bp only to save it; BP is the name entry being compared (@0917C, @0920E), returned in BX.
HN_CHAIN_LINK	equ	-2	; (BP = name entry) -2: the next entry in the same hash bucket, FFFFh at the end (@091A5-@091AB; written FFFFh at @091E7-@091E8)
; PSTRING_TO_ASCIZ frame: push bp / mov bp,sp, no locals; ret 8, pascal. Callers push the destination then the source (@060AE-@060D9, @09E61-@09E65).
P2A_SOURCE	equ	4	; argument: far pointer to the counted string (@095AF)
P2A_DEST	equ	8	; argument: far pointer to the ASCIZ buffer (@095AC)
; TERMINATE frame: no frame in TERMINATE; its local subroutines @@2 and @@3 each have push bp / mov bp,sp and one argument.
TRM_DELETE_NAME	equ	4	; @@2 argument: far pointer to the file name to delete (int 21h 41h, @09600); pushed at @095ED-@095EE
TRM_EXIT_CODE	equ	4	; @@3 argument: exit code for int 21h 4Ch (@09613); pushed at @095F2-@095F5
; FIND_ENV_STRING frame: push bp / mov bp,sp, no locals; ret 0Ah. Caller READ_STUB @09E8C-@09EA2 pushes 5, cs:9DCAh ('PATH='), then the environment segment and 0.
FES_ENVIRONMENT	equ	4	; argument: far pointer to the environment strings (@09659)
FES_NAME	equ	8	; argument: far pointer to the name looked for, e.g. 'PATH=' (@09662)
FES_NAME_LENGTH	equ	0Ch	; argument: its length (@09665)
; TRY_PATHS frame: push bp / mov bp,sp / sub sp,4; ret 0Eh. Callers @08D6C-@08D85 and @09EA5-@09EB6 push: path list (far), file name (far), buffer (far), buffer size. [bp-4] unused.
TP_END_OF_LIST	equ	-2	; byte: 1 when the path list's terminating 0 was reached (@096C0, @096D7); written only, never tested
TP_BUFFER_SIZE	equ	4	; argument: size of the buffer (80h) (@096C4)
TP_BUFFER	equ	6	; argument: far pointer to the buffer the full path is built in (@096C8), pushed for SEARCH_FILE (@096FF), returned in DX:AX (@09710)
TP_BUFFER_SEG	equ	8	; argument: segment half of TP_BUFFER, pushed for SEARCH_FILE (@096FC) and returned in DX (@0970D)
TP_FILE_NAME	equ	0Ah	; argument: far pointer to the file name appended to each directory (@096EC)
TP_PATH_LIST	equ	0Eh	; argument: far pointer to the ';'-separated directory list; its offset is advanced past each directory tried (@096BD, @096E6, @09707)
; SEARCH_FILE frame: push bp / mov bp,sp / sub sp,2Fh; ret 4. Callers push the file name's far pointer (@009BA-@009BF, @09E7B-@09E80).
SF_OLD_DTA_SEG	equ	-2	; segment of the DTA before the call (int 21h 2Fh, @09726), restored (@0973F)
SF_OLD_DTA_OFF	equ	-4	; offset of the old DTA (@09729, @09742)
SF_DTA	equ	-2Fh	; 2Bh-byte DTA for find-first, on the stack (@09730)
SF_FILE_NAME	equ	4	; argument: far pointer to the ASCIZ file name (@09739)
; PUT_FAR_STRING frame: push bp / mov bp,sp, no locals; ret 4.
PFS_STRING	equ	4	; argument: far pointer to the ASCIZ string (@09A5A), e.g. the formatted message at 76C0h (REPORT @0BF20-@0BF24)
; COMENT_OMF_EXTENSION frame: push bp / mov bp,sp / sub sp,8; locals used only by the EXPDEF branch (@@7).
COE_EXP_FLAGS	equ	-2	; EXPDEF flag byte (as a word, @09B0A); bit 80h = an ordinal follows (@09B3D); stored |80h at export +8 (@09B75-@09B7A)
COE_EXPORT_NAME	equ	-4	; name entry of the exported name (@09B12); export +2 (@09B67-@09B6A)
COE_INTERNAL_NAME	equ	-6	; name entry of the internal name, or the exported one when none (@09B34); its symbol must exist (@09B46-@09B5E)
COE_ORDINAL	equ	-8	; the ordinal, 0 when none (@09B43); export +6 (@09B6E-@09B71)
; READ_STUB frame: push bp / mov bp,sp / sub sp,88h; no arguments.
RS_HANDLE	equ	-2	; the stub file's handle (OPEN_FILE, @09ED2), closed by @@14 (@09F4E)
RS_SIZE	equ	-4	; the stub file's size (seek to end, @09EE6); POOL_ALLOC size and read count (@09F0E), STUB_IMAGE_SIZE (@09F1B-@09F1E)
RS_PATH_SEG	equ	-6	; segment of the path of the stub file to open (@09EBB, @09EC4)
RS_PATH_OFF	equ	-8	; offset of that path (@09EBE, @09EC7)
RS_PATH_BUFFER	equ	-88h	; 80h-byte buffer: the stub file found along PATH= (TRY_PATHS, @09EAD)
; BUILD_NE_SEGMENT_ENTRY frame: push bp / mov bp,sp / sub sp,0Ah; BX = frame entry (register). It fills one NE segment-table entry.
NA_FILE_POS_LOW	equ	-2	; low word of the frame's file position, (HEADER_PARAGRAPHS + frame paragraph) * 16 (@0A1BB)
NA_FILE_POS_HIGH	equ	-4	; high word of that position (@0A1B8)
NA_IMAGE_END_LOW	equ	-6	; low word of the image end, IMAGE_LAST_PAGE*1000h + IMAGE_LAST_PAGE_BYTES (@0A192)
NA_IMAGE_END_HIGH	equ	-8	; high word of the image end (@0A18F)
NA_FRAME_SIZE	equ	-0Ah	; the frame's size, +0Dh (@0A199-@0A19D); NE_SEG_MIN_ALLOC (@0A1DF)
; READ_DEF_FILE frame: push bp / mov bp,sp / sub sp,0Ah; [bp-0Ah] unused. The DEF_* statement handlers are reached by jmp and use this frame (DEF_END_OF_FILE, DEF_EXETYPE, DEF_SEGMENT_ATTRIBUTES, DEF_EXPORTS).
RDF_EXPORT_COUNT	equ	-2	; exports read (@0A6E5, DEF_EXPORTS @0AFD5); EXPORT_COUNT (@0A742-@0A745)
RDF_ORDINAL_COUNT	equ	-4	; exports given an ordinal with @ (@0A6EA, @0AF83); subtracted to give UNNUMBERED_EXPORT_COUNT (@0A748)
RDF_KEYWORD_COUNT	equ	-6	; keywords after the current CODE or DATA statement (@0AE27, @0AE58); none is a syntax error (@0AE5D)
RDF_EXETYPE	equ	-8	; byte: the EXETYPE keyword's value (@0ADE9), 0 = none; DEF_APP_TYPE, 1 by default (@0A782-@0A78B)
; BUILD_ENTRY_TABLE frame: push bp / mov bp,sp / sub sp,14h; no arguments. Its near helpers SAME_BUNDLE, NEW_BUNDLE, ADD_FIXED_ENTRY, ADD_MOVABLE_ENTRY and SKIP_ORDINALS_BUNDLE use this frame through BP; BP is also loaded with offset ORDINAL_BELOW for SORT (@0B1CC-@0B1DA).
BET_BUNDLE_HEAD	equ	-2	; entry-table offset of the current bundle's count byte (NEW_BUNDLE @0B420), counted up by ADD_FIXED_ENTRY/ADD_MOVABLE_ENTRY (@0B443, @0B46D)
BET_EXPORT_INDEX	equ	-4	; offset in the sorted export list (@0B1DD, @0B2AF-@0B2B5)
BET_BUNDLE_SEGMENT	equ	-6	; segment number of the current fixed bundle (NEW_BUNDLE @0B42F-@0B434), compared by SAME_BUNDLE (@0B3F6-@0B3F9)
BET_ENTRY_OFFSET	equ	-8	; offset of the entry point: symbol +4, or 0 for a segment (@0B257, @0B305, @0B38D); written by ADD_FIXED_ENTRY/ADD_MOVABLE_ENTRY (@0B45B, @0B491)
BET_ENTRY_SEGMENT	equ	-0Ah	; NE segment number of the entry, frame +6 (@0B27F, @0B33F, @0B38A)
BET_SYMBOL_SEGMENT	equ	-0Ch	; segment entry of the public symbol, symbol +0 (@0B30B, @0B32D)
BET_ENTRY_FLAGS	equ	-0Eh	; entry flag byte as a word: 1 exported, |2 shared data (@0B1F8, @0B220); AL for the entry (@0B298)
BET_NEXT_ORDINAL	equ	-10h	; the next ordinal to give an entry (@0B1E0, @0B230, @0B2AC); SKIP_ORDINALS_BUNDLE skips unused ordinals (@0B4B9-@0B4BE)
BET_ENTRY_MOVABLE	equ	-12h	; byte: 1 when the entry's segment is movable (frame +13h bit 0, @0B282-@0B28D, @0B349, @0B392)
BET_BUNDLE_KIND	equ	-14h	; byte: the current bundle's kind: FFh none/skip, 0 fixed, 1 movable (@0B17E, @0B426, SKIP_ORDINALS_BUNDLE @0B49E)
; ASSIGN_ORDINALS frame: push bp / mov bp,sp / lea sp,[bp-2] (lea instead of sub); no arguments.
AO_ORDINAL_BITMAP	equ	-2	; offset of the used-ordinal bit map in the export list pool (POOL_ALLOC 7F2h, @0B822), for TEST_/SET_ORDINAL_BIT and FIND_FREE_ORDINAL
; DUPLICATE_ORDINAL frame: push bp / mov bp,sp, no locals; ret 2. Callers push the export's ordinal (@0B1EE-@0B1F2, @0B8A7-@0B8AB).
DO_ORDINAL	equ	4	; argument: the duplicated ordinal, passed on to WARNING as its argument (@0B8BF)
; FIND_ENTRY frame: push bp / mov bp,sp / lea sp,[bp-0Ah] (lea instead of sub); ES:BX = frame, CX = offset (registers). Local subroutines @@6, @@11, @@19 share the frame.
FE_SEGMENT	equ	-2	; NE segment number of the frame, +6 (@0B96D-@0B971)
FE_OFFSET	equ	-4	; CX on entry: the address looked for (@0B974, @0B9E1)
FE_BUNDLE	equ	-6	; entry-table offset of the bundle being searched (@0B990, @0BA53)
FE_FIRST_ORDINAL	equ	-8	; ordinal of the current bundle's first entry, from 1 (@0B97D, @0BA33); the result is computed from it (@0BA1A)
FE_MOVABLE	equ	-0Ah	; byte: FFh when the frame is movable (frame +13h bit 0, @0B980-@0B987), else 0
; FORMAT frame: pops its far return address into AX:DX before push bp / mov bp,sp / sub sp,6, so the arguments start at [bp+2]; called as far (push cs / call) from REPORT @0BF15-@0BF20; frees its variable arguments itself (mov sp,ax at @0BE6F).
FMT_RETURN_IP	equ	-6	; return offset popped on entry (@0BDE9), pushed back for the retf (@0BE60)
FMT_RETURN_CS	equ	-4	; return segment popped on entry (@0BDEC, @0BE63)
FMT_ARG_OFFSET	equ	-2	; BP-relative offset of the next argument, from 0Ah; +4 after %s, +2 after %d/%x (@0BDEF, @0BE2B); gives the new SP at the end (@0BE66)
FMT_DEST	equ	2	; argument: far pointer to the output buffer (76C0h, @0BDF4)
FMT_FORMAT	equ	6	; argument: far pointer to the format string (MESSAGE_TEXT's result, @0BDF7)
; MESSAGE_TEXT frame: push bp / mov bp,sp, no locals; ret 2. REPORT pushes the number (@0BEF0-@0BEF4).
MT_NUMBER	equ	4	; argument: the message number (@0BE81)
; REPORT frame: pops its near return address into DX before push bp / mov bp,sp / sub sp,0Ch, so [bp+2] is the first argument; frees the caller's arguments itself (@0BF67-@0BF74); [bp-2], [bp-4] unused.
RPT_SEVERITY	equ	-6	; AX on entry: 4 fatal, 1 error, 0 warning (@0BEAB, @0BEB4, @0BF5A)
RPT_RETURN	equ	-8	; the return address popped on entry (@0BEAE), pushed back at the end (@0BF67)
RPT_TEXT_SEG	equ	-0Ah	; segment of the message text (MESSAGE_TEXT, @0BEFA)
RPT_TEXT_OFF	equ	-0Ch	; offset of the message text (@0BEF7)
RPT_MESSAGE	equ	2	; argument: message number (pushed last by the caller, e.g. @008D7-@008DE) (@0BEF0)
RPT_ARG_BYTES	equ	4	; argument: byte count of the arguments that follow (@0BEFD, @0BF0B, @0BF6A)
RPT_ARGS	equ	6	; arguments for the message's format, copied to the stack for FORMAT (@0BF00)

ifndef	TLINKX	; TLINKX.ASM has these
	extrn	UNMANGLE:far
	extrn	F_LXMUL@:far
	extrn	STRING_LENGTH:far
	extrn	STRING_COPY:far
	extrn	STRING_APPEND:far
	extrn	GATHER_ALL_FREE_SPACE:far
	extrn	POOL_INIT:far
	extrn	FREE_HANDLE_BLOCK:far
	extrn	SET_NODE_INFO:far
	extrn	HANDLE_IN_BANK_5:far
	extrn	INIT_HEAP:far
	extrn	SHUTDOWN_HEAP_BANKS:far
	extrn	HEAP_SPACE_BELOW_LIMIT:far
	extrn	INIT_EMS_BANK:far
	extrn	INIT_EXT_BANK:far
	extrn	RESIZE_POOL_BLOCK:far
	extrn	HEAP_MODE_SET_BIT13:far
	extrn	HEAP_MODE_SET_BITS56:far
	extrn	MESSAGE_TABLE:word
	extrn	B117E_START:byte

ifdef	IDE
	extrn	UNFIXHEAPNODE:far
	extrn	POOL_INIT_LOW:far
	extrn	BEGINLINKERMESSAGES:far
	extrn	SHOWLINKMODULE:far
	extrn	IDE_READ:far
	extrn	IDE_OPEN:far
	extrn	IDE_LSEEK:far
	extrn	IDE_CLOSE:far
	extrn	IDE_WRITE:far
	extrn	IDE_CREATE:far
	extrn	_REPORT_ERROR:far
	extrn	_REPORT_FATAL:far
	extrn	_ADD_WARNING_LINE:far
	extrn	RESET_WARNINGS_TO_DEFAULT:far
	extrn	NO_ACTION:far
	extrn	SET_DEFAULT_OWNER_TAG:far
	extrn	GET_DEFAULT_OWNER_TAG:far
	extrn	ALLOCATE_OWNER_TAG:far
	extrn	FREE_OWNER_TAG:far
	extrn	HEAP_MODE_SET_BIT5:far
	extrn	FIX_HEAP_NODE_LOW:far
	extrn	C45_SETJUMP:far
	extrn	C45_LONGJUMP:far
	extrn	LOCK_HEAP_NODE:far
	extrn	UNLOCK_HEAP_NODE:far
	extrn	OVR_ENSURE_IMAGE_LOADED:far
endif

DGROUP	group	_DATA
_DATA	segment para public 'DATA'
	extrn	ACTIVE_HEAP:word
_DATA	ends
endif


; The linker of the IDE (BC.EXE, assembled with /dIDE) keeps its tables' blocks in the heap, where they can move, so a segment
; is asked for before each use. It also has the IDE's DS and BP to put back around a call out of this segment.
ifdef	IDE
; in DGROUP: the tables, and SP of RUNLINKER, which is BP for the functions of the IDE that the linker calls
	extrn	LINKER_TABLES_SEGMENT:word
	extrn	IDE_BP:word
	extrn	LINKER_OWNER_TAG:word
	extrn	TABLES_OWNER_TAG:word
	extrn	IDE_OWNER_TAG:word
	extrn	OUTPUT_STARTED:byte
	extrn	LINK_PARAMETERS:byte
	extrn	LINKMODULE:word
	extrn	CURRENT_FILE_NAME:word
	extrn	LINKLIMITNUMBER:word
	extrn	COMPILER_USE:byte
	extrn	FILEERROR:word
	extrn	ERROR_JUMP_BUFFER:byte
	extrn	CTRL_BREAK_SEEN:word
TABLES_SEGMENT	equ	<ss:LINKER_TABLES_SEGMENT>	; paragraph of the linker's tables
else
TABLES_SEGMENT	equ	<cs:DATA_SEGMENT>
endif
LOADSEG	macro	SREG, WHERE		; SREG = the segment word at [WHERE], an address with a register
ifdef	IDE
	push	si
	lea	si, [WHERE]
	call	TOUCH_BLOCK
	mov	SREG, word ptr [si]
	pop	si
else
	mov	SREG, word ptr [WHERE]
endif
	endm
LOADTAB	macro	SREG, WHERE		; the same for a variable
ifdef	IDE
	push	si
	mov	si, WHERE
	call	TOUCH_BLOCK
	mov	SREG, word ptr [si]
	pop	si
else
	mov	SREG, word ptr ds:[WHERE]
endif
	endm
OUTCALL	macro	PROCEDURE		; a call out of the linker
ifdef	IDE
	push	ss
	pop	ds
	xchg	bp, ss:IDE_BP
	call	far ptr PROCEDURE
	xchg	bp, ss:IDE_BP
	mov	ds, ss:LINKER_TABLES_SEGMENT
else
	call	far ptr PROCEDURE
endif
	endm
JFAR	macro	JCC, JNCC, WHERE	; a conditional jump that is out of reach in the IDE
ifdef	IDE
	JNCC	$+5
	jmp	near ptr WHERE
else
	JCC	WHERE
endif
	endm
JMPN	macro	WHERE			; a jump that is short in TLINK.EXE only
ifdef	IDE
	jmp	near ptr WHERE
else
	jmp	short WHERE
endif
	endm
JMPS	macro	WHERE			; a jump that is short in the IDE only
ifdef	IDE
	jmp	short WHERE
else
	jmp	near ptr WHERE
endif
	endm

; what the other modules of the linker and the IDE use: the entries of the overlay's stub, in the order of their addresses
ifdef	IDE
	public	CORE_SIGNATURE, RUN, STR_LIB, P1_THEADR, P1_COMENT
	public	P1_MODEND, ALLOC_SYMBOL, ADD_EXTERN, P1_EXTDEF, P1_LEXTDEF
	public	DEFINE_PUBLIC, P1_PUBDEF, P1_LPUBDEF, P1_LINNUM, P1_LNAMES
	public	STORE_NAME_PAIR, P1_SEGDEF, GROUP_ADD_SEGMENT, P1_GRPDEF, P1_FIXUPP
	public	P1_LEDATA, P1_LIDATA, LIBRARY_HEADER, P1_COMDEF, P1_LCOMDEF
	public	P2_THEADR, P2_COMENT, P2_MODEND, P2_LINNUM, OVERLAY_ENTRY
	public	P2_FIXUPP, P2_LEDATA, P2_LIDATA, SUM_DEBUG_COUNTS, BUILD_DEBUG_SEGMENTS
	public	WRITE_AT, NAME_LOOKUP_COPY, WRITE_DEBUG_TABLES, TABLE_OVERFLOW, LINKER_POOL_ALLOC
	public	POOL_ALLOC_CHAIN, DATA_OVERFLOW, NEW_POOL, INIT_POOLS, INIT_LIST_POOLS
	public	CLEAR_LIST_POOLS, FREE_LIST_POOLS, TRIM_TABLE, TRIM_ALL_TABLES, BUILTIN_NAMES
	public	READ_MODULE, SKIP_RECORD, NEXT_RECORD, ALLOC_SEGMENT_ENTRY, ADD_SCALED
	public	FIND_PAIR_VALUE, WRITE_DEBUG_HEADER, WARN_NO_STACK, PUBLIC_ADDRESS, LINK
	public	FAIL_EXIT, REFILL_INPUT, BAD_OBJECT, FLUSH_IMAGE_PAGES, IMAGE_PAGE_CALLBACK
	public	IMAGE_PUT, IMAGE_PUT_BUFFER, IMAGE_WRITE_FAR, IMAGE_WRITE, OVERLAY_OPTION_OFF
	public	CHECK_DEBUG_REQUEST, PROCESS_FILES, TOUCH_BLOCK, SEEK_NEXT_LINKED_MODULE, PUT_MODULE_NAME
	public	UNUSED_PUT_MODULE_NAME, END_MESSAGE, HASH_NAME_DS, HASH_NAME, GOTO_TABLE_OVERFLOW
	public	FIND_NAME, SORT, SHOW_PROGRESS, PUT_DECIMAL_PADDED, PUT_LINEAR_ADDRESS
	public	PUT_NAME_PADDED, DELETE_OUTPUT, FIND_EXTERNAL_LINK, FRAME_OF_SEGMENT, SYMBOL_IS_LINKED
	public	CLOSE_CACHED_FILE, ALLOC_FILE_TABLE, TABLE_ALLOC, GET_SWITCH_CHAR, SEGMENT_KIND
	public	PSTRING_TO_ASCIZ, INTERNAL_ERROR, SET_OUTPUT_EXTENSION, FIND_ENV_STRING, TRY_PATHS
	public	SEARCH_FILE, SET_ALIGNMENT, SET_EXE_SIZE, FLUSH_OUTPUT, PUT_CHAR
	public	PUT_HEX_DIGIT, HEX_BYTE, PUT_HEX_BYTE, PUT_HEX_WORD, HEX_WORD
	public	PUT_NEWLINE, PUT_NAME_STRING, PUT_ASCIIZ, PUT_INLINE, DEMANGLE_NAME
	public	PUT_SYMBOL_NAME, PUT_PLAIN_NAME, PUT_DECIMAL, PUT_DECIMAL_FLUSH, PUT_STRING_54BB
	public	CONSOLE_ON, CONSOLE_OFF, SHOW_MESSAGE, COPY_NAME, LINKER_PUT_FAR_STRING
	public	COMENT_OMF_EXTENSION, NE_FLOAT_OSFIXUP, NE_ADD_RELOCATION, BUILD_MODULE_REFS, READ_STUB
	public	BUILD_NE_HEADER, WRITE_NE_TABLES, NE_COUNT_IMPORT_RELOCS, BUILD_RESIDENT_NAMES, BUILD_ENTRY_TABLE
	public	BUILD_NONRESIDENT_NAMES, WRITE_NE_RESIDENT_NAMES, WRITE_NE_NONRESIDENT_NAMES, WRITE_NE_ENTRY_TABLE, GET_HEAP_STACK_SIZE
	public	APPLY_DEF_ATTRIBUTES, ASSIGN_ORDINALS, FIND_ENTRY, PROCESS_DEF_IMPORTS, NEW_IMPORT
	public	GET_PROGRAM_KIND, NEW_EXPORT, READ_DEF_OR_DEFAULTS, RESOLVE_EXPORTS, OUT_OF_MEMORY
	public	INT_21, CREATE_FILE, LINKER_OPEN_FILE, SEEK_FILE, READ_FILE
	public	WRITE_FILE, FINISH_LINK, GET_OPTIONS, STOPLINKER, OUTOFMEMORYINLINKER
	public	RUNLINKER, LASTLINKERERROR, FORMAT, FATAL, ERROR
	public	WARNING
endif

ifdef	TLINKX
CORE_TEXT	segment para public 'CODE'
	assume	cs:CGROUP
else
CODE0	segment byte public 'CODE'
	assume	cs:CODE0
endif
; CORE_START: the first byte of the core: '$*$*$*' and the bytes after it. Only its segment is
; used (GET_OPTIONS stores it in 134h, DATA_SEGMENT_PTR+2; STARTUP first sets that to FFFFh).
ifdef	TLINKX
; CORE_START: the first byte of the core: '$*$*$*' and the bytes after it. Only its segment is
; used by nothing here: GET_OPTIONS stores the selector 1Fh in DATA_SEGMENT_PTR+2 (136h) instead,
; after STARTUP first sets it to FFFFh.
CORE_START	db	'$*$*$*', 0, 2Eh, 5, 3, 'TLINK', 0	;=00000
; DATA_SEGMENT: the paragraph of TLINK's tables (TLBSS), loaded into DS by STARTUP and the handlers.
DATA_SEGMENT	dw	1D7h	; the selector of TLINK's tables, loaded into DS	;=00010
else
CORE_START	db	'$*$*$*'	;@00000
; CORE_SIGNATURE: public in the IDE
CORE_SIGNATURE	db	0, 2Eh, 5, 3, 'TLINK', 0
endif
ifndef	IDE
ifndef	TLINKX
; DATA_SEGMENT: the paragraph of TLINK's tables (TLBSS), loaded into DS by STARTUP and the handlers.
DATA_SEGMENT	dw	seg B117E_START	; TLINK's tables (TLBSS), loaded into DS
endif
endif
; SET_DEFAULTS: the option flags' defaults: exit code 0, map file on, debug off, module
; cache on, overlays and 32-bit off, EMS on, extended memory off, DOSSEG order on; clears
; FILE_COUNT, EXTERN_LIST_TAIL, LAST_SEGMENT_ENTRY and CURRENT_MODULE_NUMBER.
SET_DEFAULTS:	mov	byte ptr ds:[EXIT_CODE], 0	;@00012
	mov	byte ptr ds:[MAP_FILE_WANTED], 1	;@00017
	mov	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@0001C
	mov	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;@00021
ifndef	IDE
ifndef	TLINKX
	mov	word ptr ds:[MODULE_CACHE_ENABLED], 1	;@00026
endif
	mov	byte ptr ds:[OVERLAYS_ENABLED], 0	;@0002C
	mov	byte ptr ds:[USE32_PROCESSING], 0	;@00031
	mov	byte ptr ds:[EXT_MEMORY_ENABLED], 0	;@00036
	mov	byte ptr ds:[EMS_ENABLED], 1	;@0003B
endif
	xor	ax, ax	;@00040
	mov	word ptr ds:[FILE_COUNT], ax	;@00042
	mov	word ptr ds:[EXTERN_LIST_TAIL], ax	;@00045
	mov	word ptr ds:[LAST_SEGMENT_ENTRY], ax	;@00048
	mov	word ptr ds:[CURRENT_MODULE_NUMBER], ax	;@0004B
	mov	byte ptr ds:[HONOR_DOSSEG], 1	;@0004E
	ret	;@00053
; RUN: the banner, the options (GET_OPTIONS), the memory set-up, then the link itself
; (LINK).
RUN:	call	SET_DEFAULTS	;@00054
	mov	word ptr ds:[OUTPUT_POINTER], OUTPUT_BUFFER	;@00057
ifdef	IDE
	call	GET_OPTIONS	;+0041
else
	call CONSOLE_ON	;@0005D
endif
ifdef	IDE
	or	ax, ax	;+0044
	je	@@7	;+0046
	xor	cx, cx	;+0048
	push	cx	;+004A
	push	ax	;+004B
else
	call PUT_INLINE	;@00060
	db	14h, 'Turbo Link  Version '	;@00063
	call PUT_INLINE	;@00078
	db	3, '4.0'	;@0007B
	call PUT_INLINE	;@0007F
	db	') Copyright (c) 1991 Borland International'	;@00082
	call PUT_NEWLINE	;@000AC
	call CONSOLE_OFF	;@000AF
endif
ifdef	IDE
	call	FATAL	;+004C
else
	call GET_OPTIONS	;@000B2
endif
@@7:	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@000B5
	jne	@@1	;@000BA
	cmp	byte ptr ds:[FULL_DEBUG_OPTION], 0	;@000BC
	je	@@1	;@000C1
	mov	byte ptr ds:[FULL_DEBUG_OPTION], 0	;@000C3
	xor	ax, ax	;@000C8
	push	ax	;@000CA
	mov	ax, M_COM_DEBUG_IGNORED	;@000CB
	push	ax	;@000CE
	call WARNING	;@000CF
@@1:	mov	al, byte ptr ds:[FULL_DEBUG_OPTION]	;@000D2
	mov	byte ptr ds:[DEBUG_INFO_WANTED], al	;@000D5
	mov	byte ptr ds:[KEEP_DEBUG_RECORDS], al	;@000D8
ifndef	IDE
	mov	al, byte ptr ds:[USE32_PROCESSING]	;@000DB
	cbw	;@000DE
	shl	ax, 1	;@000DF
	mov	word ptr ds:[USE32_OFFSET_EXTRA], ax	;@000E1
	shl	ax, 1	;@000E4
	mov	word ptr ds:[USE32_DWORD_EXTRA], ax	;@000E6
endif
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 0	;@000E9
	jne	@@2	;@000EE
	mov	byte ptr ds:[OUTPUT_PLATFORM], 1	;@000F0
@@2:	xor	ax, ax	;@000F5
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 1	;@000F7
	je	@@3	;@000FC
	inc	ax	;@000FE
@@3:	mov	byte ptr ds:[NEW_EXE_OUTPUT], al	;@000FF
	call ALLOC_FILE_TABLE	;@00102
ifdef	IDE
	inc	ss:OUTPUT_STARTED	;+0091
else
	call	INIT_MEMORY	;@00105
endif
	call READ_DEF_OR_DEFAULTS	;@00108
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 0	;@0010B
	jne	@@4	;@00110
	mov	byte ptr ds:[OUTPUT_FILE_KIND], 2	;@00112
@@4:	xor	ax, ax	;@00117
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2	;@00119
	jb	@@5	;@0011E
	inc	ax	;@00120
@@5:	mov	byte ptr ds:[NEW_EXE_OUTPUT], al	;@00121
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@00124
	je	@@6	;@00129
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 0	;@0012B
@@6:	call LINK	;@00130
	ret	;@00133
; SHUTDOWN: give back the EMS and extended memory the heap took.
ifdef	IDE
STR_LIB	db	'.lib'	;+00C2
else
SHUTDOWN:	cmp	word ptr ds:[HEAP_BANKS_STARTED], 1	;@00134
	jne	@@1	;@00139
	call	far ptr SHUTDOWN_HEAP_BANKS	;@0013B
@@1:	ret	;@00140
; MSG_NO_MEMORY: printed with int 21h/09h when DOS cannot give TLINK its 31K of tables.
MSG_NO_MEMORY	db	'Not enough memory', 0Dh, 0Ah, 24h	;@00141
; CTRL_BREAK_HANDLER (int 23h): only when the output file is being written
; (OUTPUT_IN_PROGRESS = FFh): close and delete it and give back EMS and extended memory
; (SHUTDOWN). In every case it returns with carry set, so DOS ends the program.
CTRL_BREAK_HANDLER:	push	ax	;@00155
	push	bx	;@00156
	push	dx	;@00157
	push	ds	;@00158
	mov	ds, word ptr cs:DATA_SEGMENT	;@00159
	cmp	byte ptr ds:[OUTPUT_IN_PROGRESS], 0FFh	;@0015E
	jne	@@1	;@00163
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]	;@00165
	call	CLOSE_FILE	;@00169
	mov	word ptr ds:[OUTPUT_FILE_HANDLE], 0FFFFh	;@0016C
	call	DELETE_OUTPUT	;@00172
	call	SHUTDOWN	;@00175
@@1:	pop	ds	;@00178
	pop	dx	;@00179
	pop	bx	;@0017A
	pop	ax	;@0017B
	stc	;@0017C
	retf	;@0017D
; INIT_MEMORY: start the far-memory heap (INIT_HEAP, with OUT_OF_MEMORY as its hook) on
; all memory above TLINK's tables (OUT_OF_MEMORY if that fails), then extended memory
; (INIT_EXT_BANK) when EXT_MEMORY_ENABLED (/yx) and EMS (INIT_EMS_BANK) when EMS_ENABLED (/ye,
; on by default); sets HEAP_BANKS_STARTED for SHUTDOWN.
; In TLINKX the heap gets a block of all memory that the extender gives (DOS_ALLOC_FAR with FFFFFFFFh).
INIT_MEMORY:	mov	ax, word ptr ds:[TABLE_ALLOC_PTR]	;@0017E
	add	ax, 0Fh	;@00181
	mov	cl, 4	;@00184
	shr	ax, cl	;@00186
	sub	word ptr ds:[HEAP_PARAGRAPHS], ax	;@00188
ifdef	TLINKX
	push	ss	;=00186
	pop	ds	;=00187
	mov	ax, 0FFFFh	;=00188
	push	ax	;=0018B
	mov	ax, 0FFFFh	;=0018C
	push	ax	;=0018F
	call	far ptr DOS_ALLOC_FAR	;=00190
	mov	ds, word ptr cs:DATA_SEGMENT	;=00195
	mov	ax, dx	;=0019A
	or	ax, ax	;=0019C
	je	UNUSED_FATAL_19	;=0019E
else
	mov	bx, ds	;@0018C
	add	ax, bx	;@0018E
endif
	push	ax	;@00190
	mov	ax, word ptr ds:[MEMORY_TOP_SEGMENT]	;@00191
	dec	ax	;@00194
	push	ax	;@00195
	mov	ax, 80h	;@00196
	push	ax	;@00199
	push	cs	;@0019A
	mov	ax, offset OUT_OF_MEMORY	;@0019B
	push	ax	;@0019E
	xor	ax, ax	;@0019F
	push	ax	;@001A1
	push	ax	;@001A2
	call	far ptr INIT_HEAP	;@001A3
	and	ax, ax	;@001A8
	je	@@1	;@001AA
	jmp OUT_OF_MEMORY	;@001AC
@@1:	cmp	byte ptr ds:[EXT_MEMORY_ENABLED], 1	;@001AF
	jne	@@2	;@001B4
	push	ax	;@001B6
	push	ax	;@001B7
	push	ax	;@001B8
	push	ax	;@001B9
	call	far ptr INIT_EXT_BANK	;@001BA
@@2:	cmp	byte ptr ds:[EMS_ENABLED], 1	;@001BF
	jne	@@3	;@001C4
	push	ax	;@001C6
	push	ax	;@001C7
	push	ax	;@001C8
	call	far ptr INIT_EMS_BANK	;@001C9
@@3:	mov	word ptr ds:[HEAP_BANKS_STARTED], 1	;@001CE
	ret	;@001D4
; UNUSED_FATAL_19: nothing calls this (fatal message 19h).
; In TLINKX, INIT_MEMORY jumps to it when the extender gives no memory.
UNUSED_FATAL_19:	xor	ax, ax	;@001D5
	push	ax	;@001D7
	mov	ax, M_NOT_ENOUGH_MEMORY	;@001D8
	push	ax	;@001DB
	call	FATAL	;@001DC
; STARTUP: keep the environment segment (DGROUP:0) and the PSP, set DS to TLINK's
; tables, install CTRL_BREAK_HANDLER.
ifdef	TLINKX
STARTUP:	mov	ax, 1A7h	;=001EF
else
STARTUP:	mov	ax, DGROUP	;@001DF
endif
	mov	ds, ax	;@001E2
	mov	ax, word ptr es:[PSP_ENVIRONMENT]	;@001E4
	mov	word ptr ds:[DGROUP_ENV_SEGMENT], ax	;@001E8
ifdef	TLINKX
	mov	ax, 1D7h	;=001FB
else
	mov	ax, seg B117E_START	;@001EB
endif
	mov	ds, ax	;@001EE
	xor	ax, ax	;@001F0
	mov	byte ptr ds:[OUTPUT_IN_PROGRESS], al	;@001F2
	mov	word ptr ds:[HEAP_BANKS_STARTED], ax	;@001F5
	dec	ax	;@001F8
	mov	word ptr ds:[DATA_SEGMENT_PTR], ax	;@001F9
	mov	word ptr ds:[DATA_SEGMENT_PTR+2], ax	;@001FC
	push	ds	;@001FF
	push	cs	;@00200
	pop	ds	;@00201
	mov	dx, offset CTRL_BREAK_HANDLER	;@00202
	mov	ax, 2523h	;@00205
	int	21h	;@00208
	pop	ds	;@0020A
	mov	word ptr ds:[PSP_SEGMENT], es	;@0020B
	mov	word ptr ds:[CMDLINE_TAIL_OFFSET], 80h	;@0020F
	mov	bx, word ptr es:[PSP_MEMORY_TOP]	;@00215
	ret	;@0021A
; CHECK_MEMORY: room for the 7AC0h bytes of tables above DS, else MSG_NO_MEMORY and exit 2;
; the rest of DOS's block is the heap's.
; TLINKX's tables are a fixed segment: the allocator starts after the 0B8C0h bytes of variables and may use 4418h more.
CHECK_MEMORY:	mov	word ptr ds:[TABLE_ALLOC_PTR], TLBSS_SIZE	;@0021B
ifdef	TLINKX
	mov	ax, word ptr ds:[TABLE_ALLOC_PTR]	;=00231
	add	ax, TABLES_SIZE-TLBSS_SIZE	;=00234
	mov	word ptr ds:[TABLE_ALLOC_LIMIT], ax	;=00237
else
	mov	ax, ds	;@00221
	mov	dx, TLBSS_SIZE	;@00223
	add	dx, 0Fh	;@00226
	mov	cl, 4	;@00229
	shr	dx, cl	;@0022B
	add	ax, dx	;@0022D
	cmp	bx, ax	;@0022F
	ja	@@1	;@00231
	push	cs	;@00233
	pop	ds	;@00234
	mov	dx, offset MSG_NO_MEMORY	;@00235
	mov	ah, 9	;@00238
	int	21h	;@0023A
	mov	ax, 4C02h	;@0023C
	int	21h	;@0023F
@@1:	mov	word ptr ds:[MEMORY_TOP_SEGMENT], bx	;@00241
	sub	bx, ax	;@00245
	mov	word ptr ds:[HEAP_PARAGRAPHS], bx	;@00247
	cmp	bx, 1000h	;@0024B
	jb	@@2	;@0024F
	mov	bx, 0FFF0h	;@00251
@@2:	shl	bx, cl	;@00254
	mov	word ptr ds:[TABLE_ALLOC_LIMIT], bx	;@00256
endif
	ret	;@0025A
; CLEAR_TABLES: fill the tables with FFFFh ("none") and a few with 0.
CLEAR_TABLES:	push	ds	;@0025B
	pop	es	;@0025C
	mov	ax, 0FFFFh	;@0025D
ifdef	TLINKX
	mov	di, 1Eh	;=00240
	mov	cx, 148h	;=00243
else
	mov	di, 1Ch	;@00260
	mov	cx, 146h	;@00263
endif
	sub	cx, di	;@00266
	shr	cx, 1	;@00268
	rep stosw	;@0026A
ifdef	TLINKX
	mov	di, 148h	;=0024C
	mov	cx, 0A4Eh	;=0024F
else
	mov	di, 146h	;@0026C
	mov	cx, 0C4Ch	;@0026F
endif
	sub	cx, di	;@00272
	shr	cx, 1	;@00274
	rep stosw	;@00276
ifdef	TLINKX
	mov	di, 5250h	;=00258
else
	mov	di, 344Eh	;@00278
endif
	mov	cx, TLBSS_SIZE	;@0027B
	sub	cx, di	;@0027E
	shr	cx, 1	;@00280
	rep stosw	;@00282
	xor	ax, ax	;@00284
	mov	di, 290h	;@00286
	mov	cx, 3A8h	;@00289
	sub	cx, di	;@0028C
	shr	cx, 1	;@0028E
	rep stosw	;@00290
	ret	;@00292
; CLOSE_FILES: close the map file and the output file.
CLOSE_FILES:	mov	bx, word ptr ds:[MAP_FILE_HANDLE]	;@00293
	call CLOSE_FILE	;@00297
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]	;@0029A
	call CLOSE_FILE	;@0029E
	ret	;@002A1
; start: the entry point (see the flow at the top of the file).
start:	cld	;@002A2
	call	STARTUP	;@002A3
	call	CHECK_MEMORY	;@002A6
	call	CLEAR_TABLES	;@002A9
	call	RUN	;@002AC
	call	CLOSE_FILES	;@002AF
	call	SHUTDOWN	;@002B2
	mov	al, byte ptr ds:[EXIT_CODE]	;@002B5
	mov	ah, 4Ch	;@002B8
	int	21h	;@002BA
; STR_LIB: the default extension of a library.
STR_LIB	db	'.lib'	;@002BC
; OUT_OF_MEMORY: the heap's hook: report what TLINK holds (DATA_OVERFLOW) and stop with
; fatal message 3.
OUT_OF_MEMORY:	mov	ds, word ptr cs:DATA_SEGMENT	;@002C0
	call DATA_OVERFLOW	;@002C5
	xor	ax, ax	;@002C8
	push	ax	;@002CA
	mov	ax, M_OUT_OF_MEMORY	;@002CB
	push	ax	;@002CE
	call FATAL	;@002CF
; DOS_CALL: int 21h; on an error, fatal message 4 (DOS error) with the code.
DOS_CALL:	push	bx	;@002D2
	int	21h	;@002D3
	pop	bx	;@002D5
	cld	;@002D6
	jb	@@1	;@002D7
	ret	;@002D9
@@1:	push	ax	;@002DA
	mov	cx, 2	;@002DB
	push	cx	;@002DE
	mov	ax, M_DOS_ERROR	;@002DF
	push	ax	;@002E2
	call FATAL	;@002E3
; CLOSE_FILE: close handle BX unless it is 0 or FFFFh.
CLOSE_FILE:	or	bx, bx	;@002E6
	je	@@1	;@002E8
	cmp	bx, -1	;@002EA
	je	@@1	;@002ED
	mov	ah, 3Eh	;@002EF
	call	DOS_CALL	;@002F1
@@1:	ret	;@002F4
; DOS_CALL_FULL: as DOS_CALL; a write (AH=40h) must write all CX bytes (else fatal 2,
; disk full).
DOS_CALL_FULL:	cmp	ah, 40h	;@002F5
	jne	DOS_CALL	;@002F8
	call	DOS_CALL	;@002FA
	cmp	ax, cx	;@002FD
	je	@@1	;@002FF
	xor	cx, cx	;@00301
	push	cx	;@00303
	mov	ax, M_WRITE_FAILED	;@00304
	push	ax	;@00307
	call FATAL	;@00308
@@1:	ret	;@0030B
; OPEN_FILE: int 21h open/create; when DOS is out of handles (error 4), close a cached
; input file (CLOSE_CACHED_FILE) and try again; other errors are fatal 1 (can't open).
OPEN_FILE:	push	ax	;@0030C
	push	cx	;@0030D
	push	dx	;@0030E
	int	21h	;@0030F
	pop	dx	;@00311
	pop	cx	;@00312
	pop	bx	;@00313
	cld	;@00314
	jb	@@1	;@00315
	ret	;@00317
@@1:	cmp	ax, 4	;@00318
	jne	@@2	;@0031B
	push	bx	;@0031D
	push	cx	;@0031E
	push	ds	;@0031F
	mov	ds, word ptr cs:DATA_SEGMENT	;@00320
	call CLOSE_CACHED_FILE	;@00325
	pop	ds	;@00328
	pop	cx	;@00329
	pop	ax	;@0032A
	jae	OPEN_FILE	;@0032B
@@2:	push	ds	;@0032D
	push	dx	;@0032E
	mov	ax, 4	;@0032F
	push	ax	;@00332
	mov	ax, M_CANT_OPEN_FILE	;@00333
	push	ax	;@00336
	call FATAL	;@00337
; FILE_SIZE: the size of file DS:DX (find first) in DX:AX.
FILE_SIZE:	push	bx	;@0033A
	push	cx	;@0033B
	mov	ah, 4Eh	;@0033C
	xor	cx, cx	;@0033E
	int	21h	;@00340
	jb	@@2	;@00342
	mov	ah, 2Fh	;@00344
	int	21h	;@00346
	mov	ax, word ptr es:[bx+DTA_FILE_SIZE]	;@00348
	mov	dx, word ptr es:[bx+DTA_FILE_SIZE+2]	;@0034C
@@1:	pop	cx	;@00350
	pop	bx	;@00351
	ret	;@00352
@@2:	xor	ax, ax	;@00353
	cwd	;@00355
	jmp	@@1	;@00356
	db	8 dup (0)	;@00358
; GET_CHAR: the next character of the command line or of the open response file /
; TLINK.CFG (RESPONSE_FILE_HANDLE); AH = the character as read, AL = the same with A-Z in
; lower case. A character pushed back in [PUSHED_BACK_CHAR] comes first, unchanged in both
; AL and AH. Gives ',' once END_OF_INPUT is set, ';' at (and after) the end of the command
; tail, and ' ' at the end of a response file, which it closes (CONFIG_FILE_STATE 1 -> 0
; for TLINK.CFG).
GET_CHAR:	cmp	byte ptr ds:[PUSHED_BACK_CHAR], 0FFh	;@00360
	je	@@1	;@00365
	mov	al, 0FFh	;@00367
	xchg	byte ptr ds:[PUSHED_BACK_CHAR], al	;@00369
	mov	ah, al	;@0036D
	ret	;@0036F
@@1:	push	dx	;@00370
	push	cx	;@00371
	push	bx	;@00372
	mov	al, 2Ch	;@00373
	cmp	byte ptr ds:[END_OF_INPUT], 1	;@00375
	je	@@4	;@0037A
	mov	bx, word ptr ds:[RESPONSE_FILE_HANDLE]	;@0037C
	cmp	bx, -1	;@00380
	jne	@@2	;@00383
	mov	es, word ptr ds:[PSP_SEGMENT]	;@00385
	mov	bx, word ptr ds:[CMDLINE_TAIL_OFFSET]	;@00389
	mov	cl, byte ptr es:[bx]	;@0038D
	sub	ch, ch	;@00390
	mov	bx, word ptr ds:[CMDLINE_INDEX]	;@00392
	cmp	bx, cx	;@00396
	mov	al, 3Bh	;@00398
	ja	@@4	;@0039A
	mov	al, byte ptr es:[bx+PSP_COMMAND_TAIL]	;@0039C
	inc	word ptr ds:[CMDLINE_INDEX]	;@003A1
	jmp	short @@4	;@003A5
@@2:	mov	ah, 3Fh	;@003A7
	mov	cx, 1	;@003A9
	mov	dx, RESPONSE_CHAR_BUFFER	;@003AC
	int	21h	;@003AF
	cld	;@003B1
	and	ax, ax	;@003B2
	mov	al, byte ptr ds:[RESPONSE_CHAR_BUFFER]	;@003B4
	jne	@@4	;@003B7
	mov	word ptr ds:[RESPONSE_FILE_HANDLE], 0FFFFh	;@003B9
	call	CLOSE_FILE	;@003BF
	cmp	byte ptr ds:[CONFIG_FILE_STATE], 1	;@003C2
	jne	@@3	;@003C7
	dec	byte ptr ds:[CONFIG_FILE_STATE]	;@003C9
@@3:	mov	al, 20h	;@003CD
@@4:	pop	bx	;@003CF
	pop	cx	;@003D0
	pop	dx	;@003D1
	mov	ah, al	;@003D2
	cmp	al, 41h	;@003D4
	jb	@@5	;@003D6
	cmp	al, 5Ah	;@003D8
	ja	@@5	;@003DA
	add	al, 20h	;@003DC
@@5:	ret	;@003DE
; GET_HEX_DIGIT: the next character as a digit value (0-9, then letters from 10).
GET_HEX_DIGIT:	call	GET_CHAR	;@003DF
	sub	al, 30h	;@003E2
	cmp	al, 9	;@003E4
	jbe	@@1	;@003E6
	sub	al, 27h	;@003E8
@@1:	ret	;@003EA
; TEN: the word 10, GET_NUMBER's multiplier.
TEN	db	0Ah, 0	;@003EB
; GET_NUMBER: a decimal number from the command line in BX; carry set when there is
; none or it overflows.
GET_NUMBER:	xor	bx, bx	;@003ED
	call	GET_CHAR	;@003EF
	cmp	al, 30h	;@003F2
	jb	@@5	;@003F4
	cmp	al, 39h	;@003F6
	ja	@@5	;@003F8
@@1:	and	ax, 0Fh	;@003FA
	xchg	ax, bx	;@003FD
	mul	word ptr cs:TEN	;@003FE
	jb	@@5	;@00403
	add	bx, ax	;@00405
	jb	@@3	;@00407
	call	GET_CHAR	;@00409
	cmp	al, 30h	;@0040C
	jb	@@2	;@0040E
	cmp	al, 39h	;@00410
	jbe	@@1	;@00412
@@2:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00414
	clc	;@00418
	jmp	short @@7	;@00419
@@3:	call	GET_CHAR	;@0041B
	cmp	al, 30h	;@0041E
	jb	@@6	;@00420
	cmp	al, 39h	;@00422
	ja	@@6	;@00424
@@4:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00426
@@5:	stc	;@0042A
	jmp	short @@7	;@0042B
@@6:	cmp	bx, 0	;@0042D
	jne	@@4	;@00430
@@7:	ret	;@00432
; NEXT_CMDLINE_CHAR: the command-line lexer. Returns the next character in AL with its
; class in AH: 1 separator (carry set), 2 file-name character (ZF set), 3 end of field (',',
; ';' which also sets END_OF_INPUT, or a line end outside TLINK.CFG not after '+'). Options
; met on the way ('/', the switch character, or '-' after a separator; /m /s /x /l /i /n /c
; /d /e /3 /t /b /v /Txx /D /C /Z2 /L /P /A /ye /yx /o /o#xx; letters case-sensitive) are
; acted on and skipped. In the object and library fields /o, /o-, /v+, /v- give a marker
; name: FFh then 1, 2, 3 or 4; after /o the text up to a separator, or a '(...)' list, stays
; in it. '.' sets and '\' clears NAME_HAS_EXTENSION. Fatal for a bad character or an unknown
; option; /h /H /? show the usage (SHOW_SYNTAX) (formerly PARSE_OPTION).
NEXT_CMDLINE_CHAR:	push	bx	;@00433
@@1:	mov	al, byte ptr ds:[AFTER_SEPARATOR]	;@00434
	mov	byte ptr ds:[PREV_AFTER_SEPARATOR], al	;@00437
	mov	byte ptr ds:[AFTER_SEPARATOR], 0FFh	;@0043A
	call	GET_CHAR	;@0043F
	cmp	word ptr ds:[OVERLAY_TOKEN_PENDING], 0	;@00442
	jne	@@10	;@00447
	cmp	word ptr ds:[DEBUG_TOKEN_PENDING], 0	;@00449
	jne	@@8	;@0044E
	cmp	al, byte ptr ds:[SWITCH_CHAR]	;@00450
	jne	@@2	;@00454
	mov	ah, 1	;@00456
	jmp	@@27	;@00458
@@2:	sub	bh, bh	;@0045B
	mov	bl, al	;@0045D
	mov	ah, byte ptr cs:OPTION_CHAR_CLASS[bx]	;@0045F
	cmp	ah, 0	;@00464
	jne	@@3	;@00467
	jmp	@@81	;@00469
@@3:	cmp	ah, 2	;@0046C
	jae	@@4	;@0046F
	jmp	@@21	;@00471
@@4:	jbe	@@5	;@00474
	jmp	@@17	;@00476
@@5:	mov	byte ptr ds:[LINE_CONTINUED], 0	;@00479
	cmp	al, 2Eh	;@0047E
	jne	@@6	;@00480
	jmp	@@19	;@00482
@@6:	cmp	al, 5Ch	;@00485
	jne	@@7	;@00487
	jmp	@@20	;@00489
@@7:	cmp	ah, 2	;@0048C
	pop	bx	;@0048F
	ret	;@00490
@@8:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00491
	mov	bx, word ptr ds:[DEBUG_TOKEN_PENDING]	;@00495
	cmp	bh, 0	;@00499
	jne	@@9	;@0049C
	mov	al, bl	;@0049E
	mov	ah, 2	;@004A0
	mov	bh, 1	;@004A2
	mov	word ptr ds:[DEBUG_TOKEN_PENDING], bx	;@004A4
	jmp	@@7	;@004A8
@@9:	mov	ah, 1	;@004AA
	mov	word ptr ds:[DEBUG_TOKEN_PENDING], 0	;@004AC
	jmp	@@7	;@004B2
@@10:	mov	bx, word ptr ds:[OVERLAY_TOKEN_PENDING]	;@004B4
	cmp	bh, 0	;@004B8
	je	@@12	;@004BB
	mov	byte ptr ds:[IN_OVERLAY_PARENS], 0	;@004BD
	cmp	al, 28h	;@004C2
	jne	@@11	;@004C4
	mov	byte ptr ds:[IN_OVERLAY_PARENS], 1	;@004C6
@@11:	mov	byte ptr ds:[PUSHED_BACK_CHAR], al	;@004CB
	mov	ah, bh	;@004CE
	mov	bh, 0	;@004D0
	mov	word ptr ds:[OVERLAY_TOKEN_PENDING], bx	;@004D2
@@12:	mov	al, ah	;@004D6
	sub	bh, bh	;@004D8
	mov	bl, al	;@004DA
	mov	ah, byte ptr cs:OPTION_CHAR_CLASS[bx]	;@004DC
	cmp	byte ptr ds:[IN_OVERLAY_PARENS], 1	;@004E1
	jne	@@13	;@004E6
	mov	ah, 1	;@004E8
	cmp	al, 29h	;@004EA
	je	@@15	;@004EC
	jmp	short @@14	;@004EE
@@13:	cmp	ah, 1	;@004F0
	je	@@15	;@004F3
	cmp	ah, 3	;@004F5
	je	@@15	;@004F8
@@14:	mov	ah, 2	;@004FA
	jmp	@@7	;@004FC
@@15:	cmp	al, 2Bh	;@004FE
	jne	@@16	;@00500
	mov	byte ptr ds:[PUSHED_BACK_CHAR], al	;@00502
@@16:	mov	word ptr ds:[OVERLAY_TOKEN_PENDING], 0	;@00505
	jmp	@@7	;@0050B
@@17:	cmp	al, 3Bh	;@0050E
	je	@@18	;@00510
	jmp	@@7	;@00512
@@18:	mov	byte ptr ds:[END_OF_INPUT], 1	;@00515
	jmp	@@7	;@0051A
@@19:	mov	byte ptr ds:[NAME_HAS_EXTENSION], 1	;@0051D
	jmp	@@7	;@00522
@@20:	mov	byte ptr ds:[NAME_HAS_EXTENSION], 0	;@00525
	jmp	@@7	;@0052A
@@21:	cmp	al, 2Fh	;@0052D
	je	@@27	;@0052F
	cmp	al, 2Dh	;@00531
	jne	@@22	;@00533
	cmp	byte ptr ds:[PREV_AFTER_SEPARATOR], 1	;@00535
	je	@@27	;@0053A
	mov	ah, 2	;@0053C
	jmp	@@5	;@0053E
@@22:	mov	byte ptr ds:[AFTER_SEPARATOR], 1	;@00541
	cmp	al, 2Bh	;@00546
	je	@@26	;@00548
	cmp	al, 0Ah	;@0054A
	je	@@23	;@0054C
	jmp	@@7	;@0054E
@@23:	cmp	byte ptr ds:[CONFIG_FILE_STATE], 1	;@00551
	jne	@@24	;@00556
	jmp	@@7	;@00558
@@24:	cmp	byte ptr ds:[LINE_CONTINUED], 1	;@0055B
	jne	@@25	;@00560
	jmp	@@7	;@00562
@@25:	mov	al, 2Ch	;@00565
	mov	ah, 3	;@00567
	jmp	@@7	;@00569
@@26:	mov	byte ptr ds:[LINE_CONTINUED], 1	;@0056C
	jmp	@@7	;@00571
@@27:	call	GET_CHAR	;@00574
	push	ax	;@00577
	mov	byte ptr ds:[LINE_CONTINUED], 0	;@00578
	cmp	ah, 6Fh	;@0057D
	jne	@@28	;@00580
	jmp	@@92	;@00582
@@28:	cmp	ah, 76h	;@00585
	jne	@@29	;@00588
	jmp	@@82	;@0058A
@@29:	cmp	ah, 79h	;@0058D
	jne	@@30	;@00590
	jmp	@@78	;@00592
@@30:	cmp	ah, 54h	;@00595
	jne	@@31	;@00598
	jmp	@@66	;@0059A
@@31:	cmp	ah, 44h	;@0059D
	jne	@@32	;@005A0
	jmp	@@75	;@005A2
@@32:	cmp	ah, 43h	;@005A5
	jne	@@33	;@005A8
	jmp	@@87	;@005AA
@@33:	cmp	ah, 5Ah	;@005AD
	jne	@@34	;@005B0
	jmp	@@90	;@005B2
@@34:	cmp	ah, 4Ch	;@005B5
	jne	@@35	;@005B8
	jmp	@@98	;@005BA
@@35:	cmp	ah, 50h	;@005BD
	jne	@@36	;@005C0
	jmp	@@101	;@005C2
@@36:	cmp	ah, 41h	;@005C5
	jne	@@37	;@005C8
	jmp	@@105	;@005CA
@@37:	call	GET_CHAR	;@005CD
	xor	bh, bh	;@005D0
	mov	bl, al	;@005D2
	cmp	byte ptr cs:OPTION_CHAR_CLASS[bx], 2	;@005D4
	je	@@37	;@005DA
	mov	byte ptr ds:[PUSHED_BACK_CHAR], al	;@005DC
	pop	cx	;@005DF
	xor	ax, ax	;@005E0
	mov	bx, 1	;@005E2
	cmp	ch, 6Dh	;@005E5
	jne	@@38	;@005E8
	jmp	@@54	;@005EA
@@38:	cmp	ch, 76h	;@005ED
	je	@@49	;@005F0
	cmp	ch, 63h	;@005F2
	je	@@50	;@005F5
	cmp	ch, 69h	;@005F7
	je	@@51	;@005FA
	cmp	ch, 6Ch	;@005FC
	je	@@52	;@005FF
	cmp	ch, 78h	;@00601
	je	@@53	;@00604
	cmp	ch, 73h	;@00606
	jne	@@39	;@00609
ifdef	TLINKX
	db	0E9h	;=005EB
	dw	@@55-$-2	; jmp near ptr @@54: a near jump TASM's one pass would make short + nop
else
	jmp	@@55	;@0060B
endif
@@39:	cmp	ch, 64h	;@0060E
	jne	@@40	;@00611
	jmp	@@56	;@00613
ifdef	TLINKX
@@40:	cmp	ch, 33h	;=005F6
else
@@40:
	cmp	ch, 62h	;@00616
	jne	@@41	;@00619
	jmp	@@57	;@0061B
@@41:	cmp	ch, 33h	;@0061E
endif
	jne	@@42	;@00621
	jmp	@@58	;@00623
@@42:	cmp	ch, 65h	;@00626
	jne	@@43	;@00629
	jmp	@@59	;@0062B
@@43:	cmp	ch, 6Eh	;@0062E
	je	@@48	;@00631
	cmp	ch, 74h	;@00633
	jne	@@44	;@00636
	jmp	@@72	;@00638
@@44:	cmp	ch, 68h	;@0063B
	jne	@@45	;@0063E
	jmp	@@107	;@00640
@@45:	cmp	ch, 48h	;@00643
	jne	@@46	;@00646
	jmp	@@107	;@00648
@@46:	cmp	ch, 3Fh	;@0064B
	jne	@@47	;@0064E
	jmp	@@107	;@00650
@@47:	jmp	@@80	;@00653
@@48:	mov	byte ptr ds:[NO_DEFAULT_LIBRARIES], bl	;@00656
	jmp	@@1	;@0065A
@@49:	mov	byte ptr ds:[FULL_DEBUG_OPTION], 1	;@0065D
	jmp	@@1	;@00662
@@50:	mov	byte ptr ds:[CASE_SENSITIVE], bl	;@00665
	jmp	@@1	;@00669
@@51:	mov	byte ptr ds:[INIT_ALL_SEGMENTS], bl	;@0066C
	jmp	@@1	;@00670
@@52:	mov	byte ptr ds:[MAP_LINE_NUMBERS], bl	;@00673
	jmp	@@1	;@00677
@@53:	mov	byte ptr ds:[MAP_FILE_WANTED], al	;@0067A
	mov	byte ptr ds:[MAP_LINE_NUMBERS], al	;@0067D
	mov	byte ptr ds:[MAP_PUBLICS_WANTED], al	;@00680
	mov	byte ptr ds:[MAP_DETAILED_SEGMENTS], al	;@00683
	jmp	@@1	;@00686
@@54:	mov	byte ptr ds:[MAP_FILE_WANTED], bl	;@00689
	mov	byte ptr ds:[MAP_PUBLICS_WANTED], bl	;@0068D
	jmp	@@1	;@00691
@@55:	mov	byte ptr ds:[MAP_FILE_WANTED], bl	;@00694
	mov	byte ptr ds:[MAP_PUBLICS_WANTED], bl	;@00698
	mov	byte ptr ds:[MAP_DETAILED_SEGMENTS], bl	;@0069C
	jmp	@@1	;@006A0
@@56:	mov	byte ptr ds:[WARN_DUPLICATE_SYMBOLS], bl	;@006A3
ifndef	TLINKX
	jmp	@@1	;@006A7
@@57:	mov	word ptr ds:[MODULE_CACHE_ENABLED], ax	;@006AA
endif
	jmp	@@1	;@006AD
@@58:	mov	byte ptr ds:[USE32_PROCESSING], bl	;@006B0
	jmp	@@1	;@006B4
@@59:	mov	byte ptr ds:[NO_EXT_DICTIONARY], bl	;@006B7
	jmp	@@1	;@006BB
@@60:	call	GET_CHAR	;@006BE
	cmp	al, 2Bh	;@006C1
	je	@@61	;@006C3
	cmp	al, 2Dh	;@006C5
	je	@@62	;@006C7
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@006C9
@@61:	mov	byte ptr ds:[EXT_MEMORY_ENABLED], 1	;@006CD
	jmp	@@1	;@006D2
@@62:	mov	byte ptr ds:[EXT_MEMORY_ENABLED], 0	;@006D5
	jmp	@@1	;@006DA
@@63:	call	GET_CHAR	;@006DD
	cmp	al, 2Bh	;@006E0
	je	@@64	;@006E2
	cmp	al, 2Dh	;@006E4
	je	@@65	;@006E6
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@006E8
@@64:	mov	byte ptr ds:[EMS_ENABLED], 1	;@006EC
	jmp	@@1	;@006F1
@@65:	mov	byte ptr ds:[EMS_ENABLED], 0	;@006F4
	jmp	@@1	;@006F9
@@66:	pop	cx	;@006FC
	mov	bx, 1	;@006FD
	call	GET_CHAR	;@00700
	cmp	al, 64h	;@00703
	je	@@67	;@00705
	cmp	al, 77h	;@00707
	je	@@68	;@00709
	cmp	al, 6Fh	;@0070B
	je	@@69	;@0070D
	cmp	al, 70h	;@0070F
	je	@@70	;@00711
	jmp	@@80	;@00713
@@67:	mov	byte ptr ds:[OUTPUT_PLATFORM], 1	;@00716
	jmp	short @@71	;@0071B
@@68:	mov	byte ptr ds:[OUTPUT_PLATFORM], 2	;@0071D
	jmp	short @@71	;@00722
@@69:	mov	byte ptr ds:[OUTPUT_PLATFORM], 3	;@00724
	jmp	short @@71	;@00729
@@70:	mov	byte ptr ds:[OUTPUT_PLATFORM], 4	;@0072B
@@71:	call	GET_CHAR	;@00730
	cmp	al, 63h	;@00733
	je	@@72	;@00735
	cmp	al, 65h	;@00737
	je	@@73	;@00739
	cmp	al, 64h	;@0073B
	je	@@74	;@0073D
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@0073F
	jmp	@@1	;@00743
@@72:	mov	byte ptr ds:[OUTPUT_PLATFORM], 1	;@00746
	mov	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@0074B
	mov	ax, 6F63h	;@00750
	mov	bl, 6Dh	;@00753
	call SET_OUTPUT_EXTENSION	;@00755
	jmp	@@1	;@00758
@@73:	mov	byte ptr ds:[OUTPUT_FILE_KIND], 2	;@0075B
	jmp	@@1	;@00760
@@74:	mov	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@00763
	mov	ax, 6C64h	;@00768
	mov	bl, 6Ch	;@0076B
	call SET_OUTPUT_EXTENSION	;@0076D
	jmp	@@1	;@00770
@@75:	pop	cx	;@00773
	mov	bx, 1	;@00774
	call	GET_CHAR	;@00777
	cmp	al, 2Bh	;@0077A
	je	@@76	;@0077C
	cmp	al, 2Dh	;@0077E
	je	@@77	;@00780
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00782
@@76:	mov	byte ptr ds:[HONOR_DOSSEG], bl	;@00786
	jmp	@@1	;@0078A
@@77:	mov	byte ptr ds:[HONOR_DOSSEG], bh	;@0078D
	jmp	@@1	;@00791
@@78:	pop	cx	;@00794
	call	GET_CHAR	;@00795
	cmp	al, 78h	;@00798
	jne	@@79	;@0079A
	jmp	@@60	;@0079C
@@79:	cmp	al, 65h	;@0079F
	jne	@@80	;@007A1
	jmp	@@63	;@007A3
@@80:	xor	ax, ax	;@007A6
	push	ax	;@007A8
	mov	ax, M_UNKNOWN_OPTION	;@007A9
	push	ax	;@007AC
	call FATAL	;@007AD
@@81:	xor	ax, ax	;@007B0
	push	ax	;@007B2
	mov	ax, M_BAD_PARAM_CHAR	;@007B3
	push	ax	;@007B6
	call FATAL	;@007B7
@@82:	call	GET_CHAR	;@007BA
	cmp	al, 2Dh	;@007BD
	je	@@84	;@007BF
	cmp	al, 2Bh	;@007C1
	je	@@83	;@007C3
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@007C5
	jmp	@@37	;@007C9
@@83:	mov	bx, 3	;@007CC
	jmp	short @@85	;@007CF
@@84:	mov	bx, 4	;@007D1
@@85:	cmp	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 1	;@007D4
	je	@@86	;@007D9
	pop	cx	;@007DB
	jmp	@@1	;@007DC
@@86:	mov	word ptr ds:[DEBUG_TOKEN_PENDING], bx	;@007DF
	pop	cx	;@007E3
	jmp	short @@96	;@007E4
@@87:	pop	cx	;@007E6
	call	GET_CHAR	;@007E7
	cmp	al, 2Dh	;@007EA
	je	@@89	;@007EC
	cmp	al, 2Bh	;@007EE
	je	@@88	;@007F0
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@007F2
@@88:	mov	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 1	;@007F6
	jmp	@@1	;@007FB
@@89:	mov	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0	;@007FE
	jmp	@@1	;@00803
@@90:	pop	cx	;@00806
	call	GET_CHAR	;@00807
	cmp	al, 32h	;@0080A
	je	@@91	;@0080C
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@0080E
	jmp	@@1	;@00812
@@91:	mov	byte ptr ds:[OPTION_Z2], 1	;@00815
	jmp	@@1	;@0081A
@@92:	pop	cx	;@0081D
	call	GET_CHAR	;@0081E
	cmp	al, 23h	;@00821
	je	@@97	;@00823
	cmp	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 1	;@00825
	jne	@@93	;@0082A
	cmp	al, 2Dh	;@0082C
	jne	@@94	;@0082E
	mov	bh, 2	;@00830
	jmp	short @@95	;@00832
@@93:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00834
	jmp	@@1	;@00838
@@94:	or	byte ptr ds:[OVERLAYS_ENABLED], 1	;@0083B
	mov	bh, 1	;@00840
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00842
@@95:	mov	bl, 1	;@00846
	mov	word ptr ds:[OVERLAY_TOKEN_PENDING], bx	;@00848
@@96:	mov	al, 0FFh	;@0084C
	mov	ah, 2	;@0084E
	dec	byte ptr ds:[FIELD_NAME_COUNT]	;@00850
	mov	byte ptr ds:[NAME_HAS_EXTENSION], 1	;@00854
	jmp	@@7	;@00859
@@97:	call	GET_HEX_DIGIT	;@0085C
	mov	cl, 4	;@0085F
	shl	ax, cl	;@00861
	mov	bl, al	;@00863
	call	GET_HEX_DIGIT	;@00865
	add	al, bl	;@00868
	mov	ah, al	;@0086A
	mov	al, 0CDh	;@0086C
	mov	word ptr ds:[OVERLAY_INT_INSTRUCTION], ax	;@0086E
	jmp	@@1	;@00871
@@98:	pop	cx	;@00874
	mov	cx, 80h	;@00875
	mov	ax, cx	;@00878
	call TABLE_ALLOC	;@0087A
	mov	word ptr ds:[LIB_SEARCH_PATHS], di	;@0087D
	dec	cx	;@00881
	push	ds	;@00882
	pop	es	;@00883
@@99:	call	GET_CHAR	;@00884
	push	ds	;@00887
	pop	es	;@00888
	xor	bx, bx	;@00889
	mov	bl, al	;@0088B
	cmp	byte ptr cs:OPTION_CHAR_CLASS[bx], 1	;@0088D
	je	@@100	;@00893
	stosb	;@00895
	loop	@@99	;@00896
@@100:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00898
	xor	ax, ax	;@0089C
	stosb	;@0089E
	mov	word ptr ds:[TABLE_ALLOC_PTR], di	;@0089F
	jmp	@@1	;@008A3
@@101:	pop	cx	;@008A6
	call	GET_CHAR	;@008A7
	cmp	al, 2Dh	;@008AA
	je	@@102	;@008AC
	cmp	al, 3Dh	;@008AE
	je	@@103	;@008B0
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@008B2
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@008B6
	jmp	@@1	;@008BB
@@102:	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 0	;@008BE
	jmp	@@1	;@008C3
@@103:	call	GET_NUMBER	;@008C6
	jb	@@104	;@008C9
	mov	word ptr ds:[PACK_CODE_LIMIT], bx	;@008CB
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@008CF
	jmp	@@1	;@008D4
@@104:	xor	ax, ax	;@008D7
	push	ax	;@008D9
	mov	ax, M_BAD_PACK_SIZE	;@008DA
	push	ax	;@008DD
	call ERROR	;@008DE
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 0	;@008E1
	jmp	@@1	;@008E6
@@105:	pop	cx	;@008E9
	call	GET_CHAR	;@008EA
	cmp	al, 3Dh	;@008ED
	jne	@@106	;@008EF
	call	GET_NUMBER	;@008F1
	jb	@@106	;@008F4
	mov	word ptr ds:[NE_SEGMENT_ALIGNMENT], bx	;@008F6
	jmp	@@1	;@008FA
@@106:	xor	ax, ax	;@008FD
	push	ax	;@008FF
	mov	ax, M_BAD_ALIGN_SIZE	;@00900
	push	ax	;@00903
	call ERROR	;@00904
	jmp	@@1	;@00907
@@107:	jmp	SHOW_SYNTAX	;@0090A
; OPTION_CHAR_CLASS: a class for each character of the command line and TLINK.CFG (0: ends a
; word, 1, 2: part of one, 3), then the configuration file's name, 'tlink.cfg'.
OPTION_CHAR_CLASS	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0	;@0090D
	db	0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 2, 0, 2, 2, 2, 2, 2, 2, 2
	db	0, 1, 3, 1, 2, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 0, 0, 0
	db	0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 0, 2, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 2
	db	2, 0, 'tlink.cfg', 0
; READ_FIELD: one comma-separated command field into a list of name records (DI = the
; list head, 136h-13Eh; SI = CS address of the default extension; BX = a list whose first
; name, up to its '.', is used when the field is empty, or 0). While CONFIG_FILE_STATE is
; FFh (TLINK.CFG not found yet, so it looks again on each call) it first looks for TLINK.CFG
; (SEARCH_FILE, then the program's directory on DOS 3+) and opens it as the response input.
; Opens '@file' response files (not nested), adds the default extension to names without
; one, counts names in FIELD_NAME_COUNT. Returns BL = 1 when an extension was added. Called
; five times by GET_OPTIONS (formerly READ_CONFIG).
READ_FIELD:	push	bp	;@00997
	mov	bp, sp	;@00998
	sub	sp, 8Ah	;@0099A
	mov	word ptr [bp+RC_DEFAULT_LIST], bx	;@0099E
	mov	word ptr [bp+RC_DEFAULT_EXT], si	;@009A1
	mov	byte ptr [bp+RC_EXT_ADDED], 0	;@009A4
	mov	word ptr [bp+RC_LIST_TAIL], di	;@009A8
	mov	byte ptr ds:[FIELD_NAME_COUNT], 0	;@009AB
	cmp	byte ptr ds:[CONFIG_FILE_STATE], 0FFh	;@009B0
	je	@@1	;@009B5
	jmp	@@4	;@009B7
@@1:	push	cs	;@009BA
	mov	ax, offset OPTION_CHAR_CLASS+80h	;@009BB
	push	ax	;@009BE
	call SEARCH_FILE	;@009BF
	jb	@@2	;@009C2
	push	ss	;@009C4
	lea	ax, [bp+RC_CFG_PATH]	;@009C5
	push	ax	;@009C9
	push	cs	;@009CA
	mov	ax, offset OPTION_CHAR_CLASS+80h	;@009CB
	push	ax	;@009CE
	call	far ptr STRING_COPY	;@009CF
	jmp	short @@3	;@009D4
@@2:	mov	ah, 30h	;@009D6
	int	21h	;@009D8
	cmp	al, 3	;@009DA
	jb	@@4	;@009DC
	call FIND_PROGRAM_PATH	;@009DE
	jb	@@4	;@009E1
	push	ss	;@009E3
	lea	cx, [bp+RC_CFG_PATH]	;@009E4
	push	cx	;@009E8
	push	ss	;@009E9
	push	cx	;@009EA
	push	dx	;@009EB
	push	ax	;@009EC
	call	far ptr STRING_COPY	;@009ED
	call	far ptr STRING_LENGTH	;@009F2
	push	ss	;@009F7
	pop	es	;@009F8
	lea	di, [bp+RC_CFG_PATH]	;@009F9
	add	di, ax	;@009FD
	mov	cx, ax	;@009FF
	mov	al, 5Ch	;@00A01
	std	;@00A03
	repne scasb	;@00A04
	cld	;@00A06
	jne	@@4	;@00A07
	add	di, 2	;@00A09
	push	ds	;@00A0C
	push	cs	;@00A0D
	pop	ds	;@00A0E
	mov	si, offset OPTION_CHAR_CLASS+80h	;@00A0F
	mov	cx, 0Ah	;@00A12
	rep movsb	;@00A15
	xor	ax, ax	;@00A17
	stosb	;@00A19
	pop	ds	;@00A1A
	push	ss	;@00A1B
	lea	ax, [bp+RC_CFG_PATH]	;@00A1C
	push	ax	;@00A20
	call SEARCH_FILE	;@00A21
	jb	@@4	;@00A24
@@3:	mov	byte ptr ds:[CONFIG_FILE_STATE], 1	;@00A26
	push	ds	;@00A2B
	push	ss	;@00A2C
	pop	ds	;@00A2D
	lea	dx, [bp+RC_CFG_PATH]	;@00A2E
	mov	ax, 3D00h	;@00A32
	call	OPEN_FILE	;@00A35
	pop	ds	;@00A38
	mov	word ptr ds:[RESPONSE_FILE_HANDLE], ax	;@00A39
	mov	byte ptr ds:[END_OF_INPUT], 0	;@00A3C
	mov	byte ptr ds:[AFTER_SEPARATOR], 1	;@00A41
@@4:	mov	byte ptr ds:[NAME_HAS_EXTENSION], 0	;@00A46
@@5:	call	NEXT_CMDLINE_CHAR	;@00A4B
	jb	@@5	;@00A4E
	lahf	;@00A50
	je	@@6	;@00A51
	cmp	word ptr [bp+RC_DEFAULT_LIST], 0	;@00A53
	jne	@@6	;@00A57
	jmp	@@16	;@00A59
@@6:	push	ax	;@00A5C
	mov	ax, 64h	;@00A5D
	call TABLE_ALLOC	;@00A60
	pop	ax	;@00A63
	push	ds	;@00A64
	pop	es	;@00A65
	mov	bx, di	;@00A66
	cmp	al, 40h	;@00A68
	je	@@7	;@00A6A
	mov	bx, word ptr [bp+RC_LIST_TAIL]	;@00A6C
	mov	word ptr [bx], di	;@00A6F
	mov	word ptr [bp+RC_LIST_TAIL], di	;@00A71
	push	ax	;@00A74
	xor	ax, ax	;@00A75
	stosw	;@00A77
	pop	ax	;@00A78
	mov	bx, di	;@00A79
@@7:	sahf	;@00A7B
	je	@@11	;@00A7C
	mov	si, word ptr [bp+RC_DEFAULT_LIST]	;@00A7E
@@8:	cmp	byte ptr [si+2], 0FFh	;@00A81
	jne	@@9	;@00A85
	mov	si, word ptr [si]	;@00A87
	or	si, si	;@00A89
	jne	@@8	;@00A8B
@@9:	inc	si	;@00A8D
	inc	si	;@00A8E
@@10:	lodsb	;@00A8F
	stosb	;@00A90
	cmp	al, 2Eh	;@00A91
	jne	@@10	;@00A93
	cmp	byte ptr [si], 2Eh	;@00A95
	je	@@10	;@00A98
	cmp	byte ptr [si], 5Ch	;@00A9A
	je	@@10	;@00A9D
	mov	word ptr ds:[TABLE_ALLOC_PTR], di	;@00A9F
	mov	word ptr [bp+RC_DEFAULT_LIST], 0	;@00AA3
	jmp	short @@14	;@00AA8
@@11:	mov	word ptr [bp+RC_DEFAULT_LIST], 0	;@00AAA
@@12:	stosb	;@00AAF
	push	es	;@00AB0
	call	NEXT_CMDLINE_CHAR	;@00AB1
	pop	es	;@00AB4
	je	@@12	;@00AB5
	xor	al, al	;@00AB7
	stosb	;@00AB9
	cmp	byte ptr [bx], 40h	;@00ABA
	jne	@@13	;@00ABD
	cmp	word ptr ds:[RESPONSE_FILE_HANDLE], -1	;@00ABF
	jne	@@13	;@00AC4
	mov	word ptr ds:[TABLE_ALLOC_PTR], bx	;@00AC6
	lea	dx, [bx+1]	;@00ACA
	mov	ax, 3D00h	;@00ACD
	call	OPEN_FILE	;@00AD0
	mov	word ptr ds:[RESPONSE_FILE_HANDLE], ax	;@00AD3
	mov	byte ptr ds:[END_OF_INPUT], 0	;@00AD6
	mov	al, 1	;@00ADB
	mov	byte ptr ds:[AFTER_SEPARATOR], al	;@00ADD
	jmp	@@4	;@00AE0
@@13:	cmp	byte ptr ds:[NAME_HAS_EXTENSION], 1	;@00AE3
	je	@@15	;@00AE8
@@14:	dec	di	;@00AEA
	mov	cx, 4	;@00AEB
	mov	si, word ptr [bp+RC_DEFAULT_EXT]	;@00AEE
	push	ds	;@00AF1
	push	cs	;@00AF2
	pop	ds	;@00AF3
	rep movsb	;@00AF4
	pop	ds	;@00AF6
	xor	al, al	;@00AF7
	stosb	;@00AF9
	mov	byte ptr [bp+RC_EXT_ADDED], 1	;@00AFA
@@15:	inc	byte ptr ds:[FIELD_NAME_COUNT]	;@00AFE
	mov	word ptr ds:[TABLE_ALLOC_PTR], di	;@00B02
	cmp	ah, 2	;@00B06
	jae	@@16	;@00B09
	jmp	@@4	;@00B0B
@@16:	mov	bl, byte ptr [bp+RC_EXT_ADDED]	;@00B0E
	mov	sp, bp	;@00B11
	pop	bp	;@00B13
	ret	;@00B14
; GET_OPTIONS: the option defaults (/P on with 2000h, /A 200h, the switch character), points
; DATA_SEGMENT_PTR at DATA_SEGMENT, then the five command fields with READ_FIELD: object
; files (.obj; no names -> SHOW_SYNTAX), output (.exe, .com or .dll; default name from the
; first object file), map (.map; default from the output name), libraries (.lib) and the .def
; file. TLINK.CFG and '@' response files are read as part of these fields.
ifdef	TLINKX
GET_OPTIONS:	mov	di, 120h	;=00AE7
else
GET_OPTIONS:	mov	di, 11Eh	;@00B15
endif
	mov	cx, 28h	;@00B18
	xor	ax, ax	;@00B1B
	push	ds	;@00B1D
	pop	es	;@00B1E
	rep stosb	;@00B1F
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@00B21
	mov	word ptr ds:[PACK_CODE_LIMIT], 2000h	;@00B26
	mov	word ptr ds:[NE_SEGMENT_ALIGNMENT], 200h	;@00B2C
	mov	word ptr ds:[DATA_SEGMENT_PTR], offset DATA_SEGMENT	;@00B32
ifdef	TLINKX
	mov	word ptr ds:[DATA_SEGMENT_PTR+2], 1Fh	;=00B0A
else
	mov	word ptr ds:[DATA_SEGMENT_PTR+2], seg CORE_START	;@00B38
endif
	call GET_SWITCH_CHAR	;@00B3E
	mov	byte ptr ds:[SWITCH_CHAR], al	;@00B41
	xor	ax, ax	;@00B44
	mov	word ptr ds:[OVERLAY_TOKEN_PENDING], ax	;@00B46
	mov	word ptr ds:[DEBUG_TOKEN_PENDING], ax	;@00B49
	mov	byte ptr ds:[END_OF_INPUT], al	;@00B4C
	dec	ax	;@00B4F
	mov	byte ptr ds:[PREV_AFTER_SEPARATOR], al	;@00B50
	mov	byte ptr ds:[AFTER_SEPARATOR], al	;@00B53
	mov	word ptr ds:[CMDLINE_INDEX], 1	;@00B56
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 1	;@00B5C
	mov	si, offset EXTENSIONS	;@00B61
	mov	di, OBJ_FILE_LIST	;@00B64
	xor	bx, bx	;@00B67
	call	READ_FIELD	;@00B69
	cmp	byte ptr ds:[FIELD_NAME_COUNT], 0	;@00B6C
	je	SHOW_SYNTAX	;@00B71
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 0	;@00B73
	mov	si, offset EXTENSIONS+18h	;@00B78
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@00B7B
	je	@@1	;@00B80
	mov	si, offset EXTENSIONS+8	;@00B82
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@00B85
	je	@@1	;@00B8A
	mov	si, offset EXTENSIONS+4	;@00B8C
@@1:	mov	di, OUTPUT_NAME_LIST	;@00B8F
	mov	bx, word ptr ds:[OBJ_FILE_LIST]	;@00B92
	call	READ_FIELD	;@00B96
	mov	byte ptr ds:[OUTPUT_EXT_DEFAULTED], bl	;@00B99
	mov	byte ptr ds:[OUTPUT_NAME_KNOWN], 1	;@00B9D
	mov	si, offset EXTENSIONS+0Ch	;@00BA2
	mov	di, MAP_NAME_LIST	;@00BA5
	mov	bx, word ptr ds:[OUTPUT_NAME_LIST]	;@00BA8
	call	READ_FIELD	;@00BAC
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 1	;@00BAF
	mov	si, offset EXTENSIONS+10h	;@00BB4
	mov	di, LIBRARY_LIST	;@00BB7
	xor	bx, bx	;@00BBA
	call	READ_FIELD	;@00BBC
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 0	;@00BBF
	mov	si, offset EXTENSIONS+14h	;@00BC4
	mov	di, DEF_FILE_LIST	;@00BC7
	xor	bx, bx	;@00BCA
	call	READ_FIELD	;@00BCC
	ret	;@00BCF
; SHOW_SYNTAX: print TLINK's usage text and end (FAIL_EXIT); for /h, /H, /? and when the
; command gives no object file.
SHOW_SYNTAX:	call CONSOLE_ON	;@00BD0
	call PUT_INLINE	;@00BD3
	db	';Syntax: TLINK objfiles, exefile, mapfile, libfile', 's, deffile'	;@00BD6
	call PUT_NEWLINE	;@00C12
	call PUT_INLINE	;@00C15
	db	'&@xxxx indicates use response file xxxx'	;@00C18
	call PUT_NEWLINE	;@00C3F
	call PUT_INLINE	;@00C42
	db	'#Options: /m = map file with publics'	;@00C45
	call PUT_NEWLINE	;@00C69
	call PUT_INLINE	;@00C6C
	db	'          /x = no map file at all'	;@00C6F
	call PUT_NEWLINE	;@00C90
	call PUT_INLINE	;@00C93
	db	'%         /i = initialize all segments'	;@00C96
	call PUT_NEWLINE	;@00CBC
	call PUT_INLINE	;@00CBF
	db	')         /l = include source line numbers'	;@00CC2
	call PUT_NEWLINE	;@00CEC
	call PUT_INLINE	;@00CEF
	db	'*         /L = specify library search paths'	;@00CF2
	call PUT_NEWLINE	;@00D1D
	call PUT_INLINE	;@00D20
	db	'&         /s = detailed map of segments'	;@00D23
	call PUT_NEWLINE	;@00D4A
	call PUT_INLINE	;@00D4D
	db	'"         /n = no default libraries'	;@00D50
	call PUT_NEWLINE	;@00D73
	call PUT_INLINE	;@00D76
	db	'4         /d = warn if duplicate symbols in librar', 'ies'	;@00D79
	call PUT_NEWLINE	;@00DAE
	call PUT_INLINE	;@00DB1
	db	'/         /c = lower case significant in symbols'	;@00DB4
	call PUT_NEWLINE	;@00DE4
	call PUT_INLINE	;@00DE7
	db	'&         /3 = enable 32-bit processing'	;@00DEA
	call PUT_NEWLINE	;@00E11
	call PUT_INLINE	;@00E14
	db	'5         /v = include full symbolic debug informa', 'tion'	;@00E17
	call PUT_NEWLINE	;@00E4D
	call PUT_INLINE	;@00E50
	db	'(         /e = ignore Extended Dictionary'	;@00E53
	call PUT_NEWLINE	;@00E7C
	call PUT_INLINE	;@00E7F
	db	'+         /t = create COM file (same as /Tc)'	;@00E82
	call PUT_NEWLINE	;@00EAE
	call PUT_INLINE	;@00EB1
	db	1Ch, '         /o = overlay switch'	;@00EB4
	call PUT_NEWLINE	;@00ED1
	call PUT_INLINE	;@00ED4
	db	'(         /P[=NNNNN] = pack code segments'	;@00ED7
	call PUT_NEWLINE	;@00F00
	call PUT_INLINE	;@00F03
	db	'6         /A=NNNN = set NewExe segment alignment f', 'actor'	;@00F06
	call PUT_NEWLINE	;@00F3D
	call PUT_INLINE	;@00F40
	db	27h, '         /ye = expanded memory swapping'	;@00F43
	call PUT_NEWLINE	;@00F6B
	call PUT_INLINE	;@00F6E
	db	27h, '         /yx = extended memory swapping'	;@00F71
	call PUT_NEWLINE	;@00F99
	call PUT_INLINE	;@00F9C
	db	'1         /C  = case sensitive exports and imports'	;@00F9F
	call PUT_NEWLINE	;@00FD1
	call PUT_INLINE	;@00FD4
	db	'(         /Txx = specify output file type'	;@00FD7
	call PUT_NEWLINE	;@01000
	call PUT_INLINE	;@01003
	db	22h, 9, '       /Tdx = DOS image (default)'	;@01006
	call PUT_NEWLINE	;@01029
	call PUT_INLINE	;@0102C
	db	1Ch, 9, '       /Twx = Windows image'	;@0102F
	call PUT_NEWLINE	;@0104C
	call PUT_INLINE	;@0104F
	db	'9                (third letter can be c=COM, e=EXE', ', d=DLL)'	;@01052
	call PUT_NEWLINE	;@0108C
	mov	word ptr ds:[OUTPUT_POINTER], di	;@0108F
	call CONSOLE_OFF	;@01093
	call FAIL_EXIT	;@01096
; EXTENSIONS: the extensions TLINK knows, 4 bytes each.
ifdef	TLINKX
EXTENSIONS	db	'.obj.exe.dll.map.lib.def.com', 0, 0, 0, 0, 0, 0, 0, 0, 0	;=0106B
else
EXTENSIONS	db	'.obj.exe.dll.map.lib.def.com', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@01099
endif
endif
; P1_COMENT_E0: pass 1, Borland COMENT class E0h (debug information).
P1_COMENT_E0:	cmp	byte ptr ds:[MODULE_ORIGIN], 2	;@010C0
	je	@@3	;@010C5
	sub	bx, bx	;@010C7
	add	bl, byte ptr [si]	;@010C9
	jge	@@1	;@010CB
	inc	si	;@010CD
	sub	bl, 80h	;@010CE
	mov	bh, bl	;@010D1
	mov	bl, byte ptr [si]	;@010D3
@@1:	inc	si	;@010D5
	cmp	bx, 18h	;@010D6
	jb	@@2	;@010D9
	add	bx, word ptr ds:[MODULE_TYPE_BASE]	;@010DB
@@2:	mov	di, word ptr ds:[LAST_EXTERN_NAME]	;@010DF
	push	di	;@010E3
	and	di, 3	;@010E4
	shl	di, 1	;@010E7
	shl	di, 1	;@010E9
	shl	di, 1	;@010EB
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>	;@010ED
	pop	di	;@010F1
	mov	word ptr es:[di-6], bx	;@010F2
@@3:	ret	;@010F6
; P1_COMENT_E1: pass 1, Borland COMENT class E1h (debug information).
P1_COMENT_E1:	sub	bx, bx	;@010F7
	add	bl, byte ptr [si]	;@010F9
	jge	@@1	;@010FB
	inc	si	;@010FD
	sub	bl, 80h	;@010FE
	mov	bh, bl	;@01101
	mov	bl, byte ptr [si]	;@01103
@@1:	inc	si	;@01105
	cmp	bx, 18h	;@01106
	jb	@@2	;@01109
	add	bx, word ptr ds:[MODULE_TYPE_BASE]	;@0110B
@@2:	mov	di, word ptr ds:[LAST_SYMBOL]	;@0110F
	push	di	;@01113
	and	di, 3	;@01114
	shl	di, 1	;@01117
	shl	di, 1	;@01119
	shl	di, 1	;@0111B
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@0111D
	pop	di	;@01121
	mov	word ptr es:[di+SY_DEBUG_TYPE], bx	;@01122
	lodsb	;@01126
	or	byte ptr es:[di+SY_DEBUG_FLAGS], al	;@01127
	ret	;@0112B
; BAD_COMENT_E2, BAD_COMENT_E4: the exits of P1_COMENT_E2 and P1_COMENT_E4 for a record
; that overruns its end; two NOPs that fall into BAD_COMENT.
BAD_COMENT_E2:	nop	;@0112C
; BAD_COMENT_E4: entry for a bad class E4h record (second NOP).
BAD_COMENT_E4:	nop	;@0112D
; BAD_COMENT: a malformed Borland COMENT record ("Bad object file").
BAD_COMENT:	call	BAD_OBJECT	;@0112E
; P1_COMENT_E2: pass 1, Borland COMENT class E2h (debug information).
P1_COMENT_E2:	cmp	si, word ptr ds:[RECORD_END]	;@01131
	jb	@@2	;@01135
	jne	BAD_COMENT_E2	;@01137
	ret	;@01139
@@1:	add	si, 4	;@0113A
	jmp	P1_COMENT_E2	;@0113D
@@2:	inc	word ptr [di+MD_MEMBER_COUNT]	;@0113F
	lodsb	;@01142
	cmp	al, 40h	;@01143
	je	@@1	;@01145
	cmp	al, 0C0h	;@01147
	je	@@1	;@01149
	lodsb	;@0114B
	cbw	;@0114C
	add	si, ax	;@0114D
	cmp	byte ptr [si], 80h	;@0114F
	sbb	si, -2	;@01152
	jmp	P1_COMENT_E2	;@01155
TYPE_COUNT_BYTES	label	byte
	db	1, 1, 1, 1, 2, 2, 2, 1, 2, 2, 2, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1	;@01157
	db	1, 1, 1, 1, 1, 1, 2, 2, 1, 1, 1, 2, 2, 2, 1, 1, 1, 1, 1, 1, 2
	db	1, 1, 0, 2, 1, 0, 2, 0, 0, 2, 1, 1
; P1_COMENT_E3: pass 1, Borland COMENT class E3h (a debug type definition): adds the
; number of type entries for its kind (0-2, byte table at 1157h) to MD_TYPE_COUNT and
; DEBUG_TYPES_TOTAL; on overflow of the total, error M_DEBUG_OVERFLOW and LINK_ERROR_FLAGS
; value 4 (overflow).
P1_COMENT_E3:	cmp	byte ptr [si], 80h	;@0118D
	sbb	si, -2	;@01190
	lodsb	;@01193
	cbw	;@01194
	add	si, ax	;@01195
	lodsw	;@01197
	lodsb	;@01198
	mov	bx, offset TYPE_COUNT_BYTES	;@01199
	xlat	byte ptr cs:[bx]	;@0119C
	cbw	;@0119E
	add	word ptr [di+MD_TYPE_COUNT], ax	;@0119F
	add	word ptr ds:[DEBUG_TYPES_TOTAL], ax	;@011A2
	jb	@@2	;@011A6
@@1:	ret	;@011A8
@@2:	xor	ax, ax	;@011A9
	push	ax	;@011AB
	mov	ax, M_DEBUG_OVERFLOW	;@011AC
	push	ax	;@011AF
	call	ERROR	;@011B0
	or	byte ptr ds:[LINK_ERROR_FLAGS], 4	;@011B3
	jmp	@@1	;@011B8
; P1_COMENT_E4: pass 1, Borland COMENT class E4h (debug information).
P1_COMENT_E4:	cmp	si, word ptr ds:[RECORD_END]	;@011BA
	jb	@@2	;@011BE
	je	@@1	;@011C0
	jmp	BAD_COMENT_E4	;@011C2
@@1:	ret	;@011C5
@@2:	inc	word ptr [di+MD_MEMBER_COUNT]	;@011C6
	lodsb	;@011C9
	lodsb	;@011CA
	cbw	;@011CB
	add	si, ax	;@011CC
	lodsw	;@011CE
	jmp	P1_COMENT_E4	;@011CF
; FIND_DEBUG_SCOPE: find, or add, the 17-byte entry for debug index BX (above 4000h) in the
; table at 7AAh/7AEh; returns it at ES:DI.
FIND_DEBUG_SCOPE:	push	ax	;@011D1
	push	bx	;@011D2
	sub	bx, 4001h	;@011D3
	shl	bx, 1	;@011D7
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@011D9
	mov	di, word ptr ds:[MODULE_DEBUG_SCOPE_BASE]	;@011DD
@@1:	cmp	di, word ptr ds:[DEBUG_SCOPE_TABLE_END]	;@011E1
	jae	@@2	;@011E5
	LOADTAB	es, <DEBUG_SCOPE_TABLE_SEG>	;@011E7
	cmp	word ptr es:[di], bx	;@011EB
	je	@@4	;@011EE
	add	di, 11h	;@011F0
	jmp	@@1	;@011F3
@@2:	mov	di, 11h	;@011F5
	push	di	;@011F8
	mov	di, DEBUG_SCOPE_TABLE_END-2	;@011F9
	call	POOL_ALLOC	;@011FC
	jae	@@3	;@011FF
	call	TABLE_OVERFLOW	;@01201
@@3:	push	di	;@01204
	mov	cx, 11h	;@01205
	xor	ax, ax	;@01208
	rep stosb	;@0120A
	pop	di	;@0120C
	mov	word ptr es:[di], bx	;@0120D
@@4:	pop	bx	;@01210
	pop	ax	;@01211
	ret	;@01212
; P1_COMENT_E5: pass 1, Borland COMENT class E5h (debug information).
P1_COMENT_E5:	inc	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@01213
	mov	ax, word ptr ds:[DEBUG_SCOPE_DEPTH]	;@01217
	cmp	ax, word ptr ds:[MAX_MODULE_SCOPES]	;@0121A
	jbe	@@1	;@0121E
	mov	word ptr ds:[MAX_MODULE_SCOPES], ax	;@01220
@@1:	sub	bx, bx	;@01223
	add	bl, byte ptr [si]	;@01225
	jge	@@2	;@01227
	inc	si	;@01229
	sub	bl, 80h	;@0122A
	mov	bh, bl	;@0122D
	mov	bl, byte ptr [si]	;@0122F
@@2:	inc	si	;@01231
	cmp	bx, 4000h	;@01232
	jg	E5_SCOPE_INDEX	;@01236
	inc	word ptr [di+MD_SCOPE_COUNT]	;@01238
	call	MARK_DEBUG_SEGMENT	;@0123B
	mov	word ptr ds:[CURRENT_DEBUG_SCOPE], 0FFFFh	;@0123E
; E5_END: keep the largest count of locals (367h) in 48Ch, and reset the count.
E5_END:	mov	ax, word ptr ds:[LOCAL_SYMBOL_COUNT]	;@01244
	cmp	ax, word ptr ds:[MAX_MODULE_LOCALS]	;@01247
	jbe	@@1	;@0124B
	mov	word ptr ds:[MAX_MODULE_LOCALS], ax	;@0124D
@@1:	mov	word ptr ds:[LOCAL_SYMBOL_COUNT], 0	;@01250
	ret	;@01256
; E5_SCOPE_INDEX: an E5h record whose index is above 4000h: count it in its scope entry.
E5_SCOPE_INDEX:	call	FIND_DEBUG_SCOPE	;@01257
	mov	word ptr ds:[CURRENT_DEBUG_SCOPE], bx	;@0125A
	inc	word ptr es:[di+DSC_SCOPE_COUNT]	;@0125E
	jmp	E5_END	;@01262
; COUNT_DEBUG_SYMBOLS: walk a debug record's symbol entries to its end, counting them; BX
; points at a table of extra lengths by entry kind (12BEh for E6h records).
COUNT_DEBUG_SYMBOLS:	cmp	si, word ptr ds:[RECORD_END]	;@01264
	jb	@@2	;@01268
	je	@@1	;@0126A
	jmp	BAD_COMENT	;@0126C
@@1:	ret	;@0126F
@@2:	lodsb	;@01270
	cbw	;@01271
	add	si, ax	;@01272
	cmp	byte ptr [si], 80h	;@01274
	sbb	si, -2	;@01277
	lodsb	;@0127A
	and	al, 7	;@0127B
	xlat	byte ptr cs:[bx]	;@0127D
	test	al, 80h	;@0127F
	je	@@3	;@01281
	inc	word ptr ds:[LOCAL_SYMBOL_COUNT]	;@01283
	cmp	byte ptr [si], 80h	;@01287
	sbb	si, -2	;@0128A
	cmp	al, 90h	;@0128D
	jb	@@3	;@0128F
	cmp	byte ptr [si], 80h	;@01291
	sbb	si, -2	;@01294
@@3:	push	bx	;@01297
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0	;@01298
	je	@@4	;@0129D
	mov	bx, word ptr ds:[CURRENT_DEBUG_SCOPE]	;@0129F
	cmp	bx, -1	;@012A3
	je	@@4	;@012A6
	push	di	;@012A8
	call	FIND_DEBUG_SCOPE	;@012A9
	inc	word ptr es:[di+DSC_SYMBOL_COUNT]	;@012AC
	pop	di	;@012B0
	jmp	short @@5	;@012B1
@@4:	inc	word ptr [di+MD_SYMBOL_COUNT]	;@012B3
@@5:	pop	bx	;@012B6
	and	ax, 7	;@012B7
	add	si, ax	;@012BA
	jmp	COUNT_DEBUG_SYMBOLS	;@012BC
E6_EXTRA_LENGTHS	label	byte
	db	92h, 82h, 2, 2, 1, 4, 0, 0	;@012BE
; P1_COMENT_E6: pass 1, Borland COMENT class E6h (debug information).
P1_COMENT_E6:	mov	bx, offset E6_EXTRA_LENGTHS	;@012C6
	call	COUNT_DEBUG_SYMBOLS	;@012C9
	ret	;@012CC
; P1_COMENT_E7: pass 1, Borland COMENT class E7h (debug information).
P1_COMENT_E7:	dec	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@012CD
	jmp	E5_END	;@012D1
; P1_COMENT_E8: pass 1, Borland COMENT class E8h (debug information).
P1_COMENT_E8:	sub	bx, bx	;@012D4
	add	bl, byte ptr [si]	;@012D6
	jge	@@1	;@012D8
	inc	si	;@012DA
	sub	bl, 80h	;@012DB
	mov	bh, bl	;@012DE
	mov	bl, byte ptr [si]	;@012E0
@@1:	inc	si	;@012E2
	and	bx, bx	;@012E3
	jne	@@2	;@012E5
	inc	word ptr [di+MD_SOURCE_FILES]	;@012E7
@@2:	mov	word ptr ds:[CURRENT_SOURCE_FILE], 1	;@012EA
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh	;@012F0
	ret	;@012F6
; P1_COMENT_SKIP: pass 1, a Borland COMENT class TLINK has nothing to do with.
P1_COMENT_SKIP:	ret	;@012F7
; P1_COMENT_EA: pass 1, Borland COMENT class EAh (debug information).
P1_COMENT_EA:	lodsw	;@012F8
	mov	byte ptr [di+MD_COMPILER_FLAGS], al	;@012F9
	mov	byte ptr [di+MD_COMPILER_INFO], ah	;@012FC
	ret	;@012FF
; P1_COMENT_EB: pass 1, Borland COMENT class EBh (debug information).
P1_COMENT_EB:	cmp	byte ptr ds:[MODULE_ORIGIN], 2	;@01300
	je	@@3	;@01305
	mov	ah, 0	;@01307
	call	HASH_NAME_DS	;@01309
	mov	di, bx	;@0130C
	sub	bx, bx	;@0130E
	add	bl, byte ptr [si]	;@01310
	jge	@@1	;@01312
	inc	si	;@01314
	sub	bl, 80h	;@01315
	mov	bh, bl	;@01318
	mov	bl, byte ptr [si]	;@0131A
@@1:	inc	si	;@0131C
	cmp	bx, 18h	;@0131D
	jb	@@2	;@01320
	add	bx, word ptr ds:[MODULE_TYPE_BASE]	;@01322
@@2:	mov	word ptr es:[di-6], bx	;@01326
@@3:	ret	;@0132A
; P1_COMENT_EC: pass 1, Borland COMENT class ECh (debug information).
P1_COMENT_EC:	mov	ah, 0	;@0132B
	call	HASH_NAME_DS	;@0132D
	mov	di, word ptr es:[bx]	;@01330
	cmp	di, -1	;@01333
	je	@@3	;@01336
	push	di	;@01338
	and	di, 3	;@01339
	shl	di, 1	;@0133C
	shl	di, 1	;@0133E
	shl	di, 1	;@01340
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@01342
	pop	di	;@01346
	sub	bx, bx	;@01347
	add	bl, byte ptr [si]	;@01349
	jge	@@1	;@0134B
	inc	si	;@0134D
	sub	bl, 80h	;@0134E
	mov	bh, bl	;@01351
	mov	bl, byte ptr [si]	;@01353
@@1:	inc	si	;@01355
	cmp	bx, 18h	;@01356
	jb	@@2	;@01359
	add	bx, word ptr ds:[MODULE_TYPE_BASE]	;@0135B
@@2:	mov	word ptr es:[di+SY_DEBUG_TYPE], bx	;@0135F
	lodsb	;@01363
	or	byte ptr es:[di+SY_DEBUG_FLAGS], al	;@01364
@@3:	ret	;@01368
; P1_COMENT_ED: pass 1, Borland COMENT class EDh (debug information).
P1_COMENT_ED:	lodsb	;@01369
	and	al, al	;@0136A
	je	@@2	;@0136C
	lodsb	;@0136E
	cbw	;@0136F
	and	al, al	;@01370
	jns	@@1	;@01372
	sub	al, 80h	;@01374
	mov	ah, al	;@01376
	lodsb	;@01378
@@1:	add	word ptr [di+MD_OVERLOAD_COUNT], ax	;@01379
	ret	;@0137C
@@2:	mov	ax, word ptr ds:[DEBUG_SCOPE_DEPTH]	;@0137D
	or	word ptr ds:[HAS_SCOPE_CLASSES], ax	;@01380
	cmp	byte ptr [si], 80h	;@01384
	sbb	si, -2	;@01387
	add	si, 3	;@0138A
	lodsb	;@0138D
	cbw	;@0138E
	and	al, al	;@0138F
	jns	@@3	;@01391
	sub	al, 80h	;@01393
	mov	ah, al	;@01395
	lodsb	;@01397
@@3:	add	word ptr [di+MD_PARENT_COUNT], ax	;@01398
	inc	word ptr [di+MD_CLASS_COUNT]	;@0139B
	ret	;@0139E
; P1_COMENT_F8: pass 1, Borland COMENT class F8h (debug information).
P1_COMENT_F8:	mov	ah, 0	;@0139F
	call	HASH_NAME_DS	;@013A1
	ret	;@013A4
; P1_COMENT_EE: pass 1, Borland COMENT class EEh (debug information).
P1_COMENT_EE:	cmp	byte ptr ds:[OPTION_Z2], 1	;@013A5
	je	@@2	;@013AA
	push	di	;@013AC
	sub	bx, bx	;@013AD
	add	bl, byte ptr [si]	;@013AF
	jge	@@1	;@013B1
	inc	si	;@013B3
	sub	bl, 80h	;@013B4
	mov	bh, bl	;@013B7
	mov	bl, byte ptr [si]	;@013B9
@@1:	inc	si	;@013BB
	cmp	bx, 4000h	;@013BC
	jg	@@3	;@013C0
	call	MARK_DEBUG_SEGMENT	;@013C2
	mov	ax, word ptr ds:[RECORD_END]	;@013C5
	sub	ax, si	;@013C8
	shr	ax, 1	;@013CA
	pop	di	;@013CC
	add	word ptr [di+MD_EE_SIZE], ax	;@013CD
	inc	word ptr [di+MD_DEBUG_BLOCK_COUNT]	;@013D0
@@2:	mov	si, word ptr ds:[RECORD_END]	;@013D3
	ret	;@013D7
@@3:	add	sp, 2	;@013D8
	call	FIND_DEBUG_SCOPE	;@013DB
	mov	ax, word ptr ds:[RECORD_END]	;@013DE
	sub	ax, si	;@013E1
	shr	ax, 1	;@013E3
	add	word ptr es:[di+DSC_COVERAGE_SIZE], ax	;@013E5
	inc	word ptr es:[di+DSC_COVERAGE_COUNT]	;@013E9
	jmp	@@2	;@013ED

; pass 1: the handlers of the COMENT classes E0h..F8h
PASS1_COMENT_CLASSES	dw	P1_COMENT_E0, P1_COMENT_E1, P1_COMENT_E2, P1_COMENT_E3, P1_COMENT_E4, P1_COMENT_E5, P1_COMENT_E6, P1_COMENT_E7	;@013EF
	dw	P1_COMENT_E8, P1_COMENT_SKIP, P1_COMENT_EA, P1_COMENT_EB, P1_COMENT_EC, P1_COMENT_ED, P1_COMENT_EE, P1_COMENT_SKIP
	dw	P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP
	dw	P1_COMENT_F8
; MARK_BITMAP_SEGMENTS: at the end of a module, set SG_MARK in each of the module's segment
; entries whose bit is set in the bitmap at 18Ah (DEBUG_SEGMENT_BITMAP).
MARK_BITMAP_SEGMENTS:	mov	si, DEBUG_SEGMENT_BITMAP	;@01421
	mov	cx, word ptr ds:[MODULE_DEBUG_SEGMENTS]	;@01424
	mov	di, word ptr ds:[MODULE_SEGMENT_BASE]	;@01428
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0142C
	mov	dx, word ptr ds:[SEGDEF_TABLE_END]	;@01430
	mov	ax, 1	;@01434
@@1:	test	word ptr [si], ax	;@01437
	je	@@2	;@01439
	mov	byte ptr es:[di+SG_MARK], 1	;@0143B
@@2:	shl	ax, 1	;@01440
	jb	@@4	;@01442
@@3:	add	di, 0Ah	;@01444
	cmp	di, dx	;@01447
	jb	@@1	;@01449
	ret	;@0144B
@@4:	rcl	ax, 1	;@0144C
	inc	si	;@0144E
	inc	si	;@0144F
	jmp	@@3	;@01450
; QUALIFY_LOCAL_NAME: make the counted name at SI module-local: two bytes longer, the
; module number ([CURRENT_MODULE_NUMBER]) in front.
QUALIFY_LOCAL_NAME:	mov	al, byte ptr [si]	;@01452
	add	al, 2	;@01454
	sub	si, 2	;@01456
	mov	byte ptr [si], al	;@01459
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@0145B
	mov	word ptr [si+1], ax	;@0145E
	ret	;@01461
; P1_THEADR: pass 1, THEADR (80h): a new module.
P1_THEADR:
ifdef	IDE
	OUTCALL	NO_ACTION	;+0489
endif
	cmp	byte ptr ds:[MODULE_NESTING], 0	;@01462
	je	@@1	;@01467
	mov	si, word ptr ds:[RECORD_END]	;@01469
	jmp	SKIP_RECORD	;@0146D
@@1:	dec	byte ptr ds:[MODULE_NESTING]	;@01470
	mov	word ptr ds:[LAST_NEEDED_SEGMENT], 0	;@01474
	mov	word ptr ds:[SEGDEF_COUNT], 0	;@0147A
	mov	word ptr ds:[LNAMES_TABLE_END], 0	;@01480
	mov	ah, 40h	;@01486
	cmp	byte ptr ds:[MODULE_ORIGIN], 1	;@01488
	jae	@@9	;@0148D
	mov	word ptr ds:[MODULE_LIBRARY_PAGE], 0	;@0148F
	cmp	word ptr [si], 4101h	;@01495
	jne	@@10	;@01499
	push	ax	;@0149B
	push	cx	;@0149C
	push	si	;@0149D
	push	di	;@0149E
	mov	word ptr ds:[MODULE_NAME_BUFFER], 4101h	;@0149F
	push	ds	;@014A5
	pop	es	;@014A6
	mov	bx, INPUT_FILE_NAME	;@014A7
	mov	si, bx	;@014AA
@@2:	cmp	byte ptr [bx], 3Ah	;@014AC
	je	@@3	;@014AF
	cmp	byte ptr [bx], 5Ch	;@014B1
	je	@@3	;@014B4
	cmp	byte ptr [bx], 2Fh	;@014B6
	jne	@@4	;@014B9
@@3:	lea	si, [bx+1]	;@014BB
@@4:	cmp	byte ptr [bx], 0	;@014BE
	je	@@5	;@014C1
	inc	bx	;@014C3
	jmp	@@2	;@014C4
@@5:	mov	cx, bx	;@014C6
	sub	cx, si	;@014C8
	je	@@8	;@014CA
@@6:	dec	bx	;@014CC
	cmp	bx, si	;@014CD
	jb	@@7	;@014CF
	cmp	byte ptr [bx], 2Eh	;@014D1
	jne	@@6	;@014D4
	mov	cx, bx	;@014D6
	sub	cx, si	;@014D8
@@7:	mov	di, MODULE_NAME_BUFFER	;@014DA
	cld	;@014DD
	mov	al, cl	;@014DE
	stosb	;@014E0
	rep movsb	;@014E1
@@8:	push	es	;@014E3
	pop	ds	;@014E4
	mov	si, MODULE_NAME_BUFFER	;@014E5
	call	HASH_NAME_DS	;@014E8
	pop	di	;@014EB
	pop	si	;@014EC
	pop	cx	;@014ED
	pop	ax	;@014EE
	add	si, 2	;@014EF
	jmp	short @@11	;@014F2
@@9:	mov	ax, si	;@014F4
	sub	ax, INPUT_BUFFER+3	;@014F6
	sbb	dx, dx	;@014F9
	add	ax, word ptr ds:[BUFFER_FILE_POS]	;@014FB
	adc	dx, word ptr ds:[BUFFER_FILE_POS+2]	;@014FF
	div	word ptr ds:[LIBRARY_PAGE_SIZE]	;@01503
	mov	word ptr ds:[MODULE_LIBRARY_PAGE], ax	;@01507
	mov	ah, 40h	;@0150A
@@10:	call	HASH_NAME_DS	;@0150C
@@11:	push	ds	;@0150F
	pop	es	;@01510
	mov	di, MODULE_NAME	;@01511
	mov	ax, bx	;@01514
	stosw	;@01516
	mov	ax, word ptr ds:[SEGDEF_TABLE_END]	;@01517
	stosw	;@0151A
	mov	ax, word ptr ds:[EXTERN_TABLE_END]	;@0151B
	stosw	;@0151E
	mov	ax, word ptr ds:[MODULE_GROUPS_END]	;@0151F
	stosw	;@01522
	mov	ax, word ptr ds:[DEBUG_SCOPE_TABLE_END]	;@01523
	stosw	;@01526
	xor	ax, ax	;@01527
	cmp	byte ptr ds:[MODULE_ORIGIN], 2	;@01529
	jne	@@12	;@0152E
	inc	ax	;@01530
@@12:	stosw	;@01531
	inc	di	;@01532
	inc	di	;@01533
	xor	ax, ax	;@01534
	mov	cx, 2Ah	;@01536
	rep stosb	;@01539
	mov	word ptr ds:[DEBUG_SCOPE_DEPTH], ax	;@0153B
	mov	di, DEBUG_SEGMENT_BITMAP	;@0153E
	mov	cx, 40h	;@01541
	rep stosw	;@01544
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh	;@01546
	mov	word ptr ds:[CURRENT_SOURCE_FILE], 0FFFFh	;@0154C
	mov	word ptr ds:[LOCAL_SYMBOL_COUNT], 0	;@01552
	mov	word ptr ds:[HAS_SCOPE_CLASSES], 0	;@01558
	jmp	SKIP_RECORD	;@0155E
; P1_COMENT: pass 1, COMENT (88h): Microsoft and Borland comment classes.
P1_COMENT:	lodsw	;@01561
	cmp	byte ptr ds:[PASS_TWO_FLAG], 0	;@01562
	jne	@@1	;@01567
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@01569
	je	@@1	;@0156E
	cmp	ah, 0A0h	;@01570
	jne	@@1	;@01573
	call	COMENT_OMF_EXTENSION	;@01575
	jmp	@@13	;@01578
@@1:	mov	dx, offset STR_LIB	;@0157B
	or	ah, ah	;@0157E
	je	@@5	;@01580
	cmp	ah, 0A1h	;@01582
	je	@@6	;@01585
	cmp	ah, 9Fh	;@01587
	je	@@7	;@0158A
	xor	dx, dx	;@0158C
	cmp	ah, 0B4h	;@0158E
	je	@@7	;@01591
ifdef	IDE
	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;+05D0
else
	cmp	byte ptr ds:[HONOR_DOSSEG], 1	;@01593
endif
ifndef	IDE
	jne	@@2	;@01598
	cmp	ah, 9Eh	;@0159A
	je	@@4	;@0159D
@@2:	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;@0159F
endif
	je	@@3	;@015A4
	mov	bl, ah	;@015A6
	xor	bh, bh	;@015A8
	sub	bx, 0E0h	;@015AA
	jl	@@3	;@015AE
	cmp	bx, 19h	;@015B0
	jae	@@3	;@015B3
	mov	di, MODULE_NAME	;@015B5
	shl	bx, 1	;@015B8
	call	word ptr cs:PASS1_COMENT_CLASSES[bx]	;@015BA
	mov	byte ptr ds:[MODULE_DEBUG_KIND], 4	;@015BF
@@3:	jmp	@@13	;@015C4
ifndef	IDE
@@4:	mov	byte ptr ds:[DOSSEG_ORDER], 1	;@015C7
	jmp	@@13	;@015CC
endif
@@5:	jmp	@@13	;@015CF
@@6:	or	byte ptr ds:[MODULE_NEW_OMF_FLAG], 1	;@015D2
	jmp	@@13	;@015D7
@@7:	cmp	byte ptr ds:[NO_DEFAULT_LIBRARIES], 1	;@015DA
	je	@@3	;@015DF
	cmp	word ptr ds:[DEFAULT_LIB_SLOTS_LEFT], 0	;@015E1
	je	@@3	;@015E6
	mov	di, word ptr ds:[DEFAULT_LIB_NAMES_FREE]	;@015E8
	push	ds	;@015EC
	pop	es	;@015ED
	inc	di	;@015EE
	inc	di	;@015EF
	mov	cx, word ptr ds:[RECORD_END]	;@015F0
	sub	cx, si	;@015F4
	xor	bl, bl	;@015F6
@@8:	lodsb	;@015F8
ifdef	IDE
	cmp	al, 61h	;+0622
else
	cmp	al, 41h	;@015F9
endif
	jb	@@9	;@015FB
ifdef	IDE
	cmp	al, 7Ah	;+0626
else
	cmp	al, 5Ah	;@015FD
endif
	ja	@@9	;@015FF
ifdef	IDE
	sub	al, 20h	;+062A
else
	add	al, 20h	;@01601
endif
@@9:	cmp	di, word ptr ds:[DEFAULT_LIB_NAMES_END]	;@01603
	jae	@@13	;@01607
	stosb	;@01609
	cmp	al, 5Ch	;@0160A
	je	@@10	;@0160C
	cmp	al, 3Ah	;@0160E
	je	@@10	;@01610
	cmp	al, 2Fh	;@01612
	je	@@10	;@01614
	cmp	al, 2Eh	;@01616
	jne	@@11	;@01618
	mov	bl, 1	;@0161A
	jmp	short @@11	;@0161C
@@10:	xor	bl, bl	;@0161E
@@11:	loop	@@8	;@01620
	and	dx, dx	;@01622
	je	@@12	;@01624
	and	bl, bl	;@01626
	jne	@@12	;@01628
	lea	ax, [di+4]	;@0162A
	cmp	ax, word ptr ds:[DEFAULT_LIB_NAMES_END]	;@0162D
	jae	@@13	;@01631
	mov	si, dx	;@01633
	push	ds	;@01635
	push	cs	;@01636
	pop	ds	;@01637
	movsw	;@01638
	movsw	;@01639
	pop	ds	;@0163A
@@12:	cmp	di, word ptr ds:[DEFAULT_LIB_NAMES_END]	;@0163B
	jae	@@13	;@0163F
	sub	al, al	;@01641
	stosb	;@01643
	mov	cx, di	;@01644
	mov	di, word ptr ds:[DEFAULT_LIB_NAMES_FREE]	;@01646
	inc	di	;@0164A
	inc	di	;@0164B
	sub	cx, di	;@0164C
	push	ds	;@0164E
	mov	si, OBJ_FILE_LIST	;@0164F
	call	@@14	;@01652
	pop	ds	;@01655
	jb	@@13	;@01656
	push	ds	;@01658
	mov	si, LIBRARY_LIST	;@01659
	call	@@14	;@0165C
	pop	ds	;@0165F
	jb	@@13	;@01660
	add	di, cx	;@01662
	xchg	word ptr ds:[DEFAULT_LIB_NAMES_FREE], di	;@01664
ifndef	IDE
	push	si	;@01668
	mov	si, word ptr ds:[FILE_LIST_TAIL]	;@01669
	mov	word ptr [si], di	;@0166D
	mov	word ptr ds:[FILE_LIST_TAIL], di	;@0166F
	mov	word ptr [di], 0	;@01673
	pop	si	;@01677
endif
	dec	word ptr ds:[DEFAULT_LIB_SLOTS_LEFT]	;@01678
@@13:	jmp	SKIP_RECORD	;@0167C
@@14:	mov	si, word ptr [si]	;@0167F
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@01681
	mov	ds, word ptr [bx]	;@01685
@@15:	cmp	si, 0	;@01687
	je	@@16	;@0168A
	push	word ptr [si]	;@0168C
	push	di	;@0168E
	push	cx	;@0168F
	inc	si	;@01690
	inc	si	;@01691
	repe cmpsb	;@01692
	pop	cx	;@01694
	pop	di	;@01695
	pop	si	;@01696
	jne	@@15	;@01697
	stc	;@01699
	ret	;@0169A
@@16:	clc	;@0169B
	ret	;@0169C
; P1_MODEND: pass 1, MODEND (8Ah): the end of a module, and its start address.
P1_MODEND:	inc	byte ptr ds:[MODULE_NESTING]	;@0169D
	mov	al, byte ptr [si]	;@016A1
	cmp	al, 0C1h	;@016A3
	jne	@@1	;@016A5
	cmp	word ptr ds:[START_MODULE], -1	;@016A7
	jne	@@1	;@016AC
	mov	di, word ptr ds:[CURRENT_MODULE_NUMBER]	;@016AE
	mov	word ptr ds:[START_MODULE], di	;@016B2
ifndef	IDE
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@016B6
	jne	@@1	;@016BB
	inc	si	;@016BD
	call	DECODE_START	;@016BE
	mov	word ptr ds:[COM_ENTRY_OFFSET], cx	;@016C1
endif
@@1:	mov	ax, word ptr ds:[SEGDEF_COUNT]	;@016C5
	cmp	byte ptr ds:[TRIM_MODULE_SEGMENTS], 1	;@016C8
	jne	@@2	;@016CD
	cmp	ax, word ptr ds:[LAST_NEEDED_SEGMENT]	;@016CF
	jbe	@@2	;@016D3
	sub	ax, word ptr ds:[LAST_NEEDED_SEGMENT]	;@016D5
	nop	;@016D9
	mov	ah, 0Ah	;@016DA
	mul	ah	;@016DC
	nop	;@016DE
	sub	word ptr ds:[SEGDEF_TABLE_END], ax	;@016DF
	sub	word ptr ds:[SEGMENT_TABLE_END], ax	;@016E3
	mov	ax, word ptr ds:[LAST_NEEDED_SEGMENT]	;@016E7
@@2:	mov	word ptr ds:[MODULE_SEGMENT_COUNT], ax	;@016EA
	mov	bl, byte ptr ds:[MODULE_DEBUG_KIND]	;@016ED
	and	bx, 0FFh	;@016F1
	je	@@4	;@016F5
	cmp	word ptr ds:[HAS_SCOPE_CLASSES], 0	;@016F7
	je	@@3	;@016FC
	or	byte ptr ds:[MODULE_COMPILER_FLAGS], 80h	;@016FE
@@3:	mov	ax, word ptr ds:[MODULE_DEBUG_SEGMENTS]	;@01703
	and	ax, ax	;@01706
	je	@@4	;@01708
	push	bx	;@0170A
	call	MARK_BITMAP_SEGMENTS	;@0170B
	pop	bx	;@0170E
@@4:	mov	ax, word ptr ds:[LOCAL_SYMBOL_COUNT]	;@0170F
	cmp	ax, word ptr ds:[MAX_MODULE_LOCALS]	;@01712
	jbe	@@5	;@01716
	mov	word ptr ds:[MAX_MODULE_LOCALS], ax	;@01718
@@5:	mov	ax, word ptr ds:[MODULE_EE_SIZE]	;@0171B
	cmp	ax, word ptr ds:[MAX_COVERAGE_OFFSETS]	;@0171E
	jbe	@@6	;@01722
	mov	word ptr ds:[MAX_COVERAGE_OFFSETS], ax	;@01724
@@6:	mov	ax, word ptr ds:[MODULE_DEBUG_BLOCK_COUNT]	;@01727
	cmp	ax, word ptr ds:[MAX_COVERAGE_RECORDS]	;@0172A
	jbe	@@7	;@0172E
	mov	word ptr ds:[MAX_COVERAGE_RECORDS], ax	;@01730
@@7:	mov	ax, word ptr ds:[MODULE_TYPE_COUNT]	;@01733
	add	word ptr ds:[MODULE_TYPE_BASE], ax	;@01736
	mov	cx, word ptr cs:BUILTIN_NAMES[bx]	;@0173A
	push	bx	;@0173F
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]	;@01740
	les	di, dword ptr [bx+PL_FREE]	;@01744
	add	di, cx	;@01747
	cmp	di, word ptr [bx]	;@01749
	jbe	@@8	;@0174B
	call	POOL_ALLOC_CHAIN	;@0174D
	pop	bx	;@01750
	jae	@@9	;@01751
	call	TABLE_OVERFLOW	;@01753
@@8:	xchg	word ptr [bx+PL_FREE], di	;@01756
ifdef	IDE
	LOADSEG	es, <bx+4>	;+0763
endif
	pop	bx	;@01759
@@9:	mov	word ptr ds:[LAST_MODULE_ENTRY], di	;@0175A
	mov	si, di	;@0175E
	and	si, 3	;@01760
	shl	si, 1	;@01763
	shl	si, 1	;@01765
	shl	si, 1	;@01767
	lea	si, [si+MODULE_POOLS]	;@01769
	mov	si, word ptr [si+PL_FREE]	;@0176D
	mov	word ptr ds:[CURRENT_MODULE_NUMBER], si	;@01770
	add	si, 38h	;@01774
	cmp	si, -80h	;@01777
	jbe	@@10	;@0177A
	and	si, 3	;@0177C
	inc	si	;@0177F
	mov	word ptr ds:[CURRENT_MODULE_NUMBER], si	;@01780
	mov	si, di	;@01784
	and	si, 3	;@01786
	shl	si, 1	;@01789
	shl	si, 1	;@0178B
	shl	si, 1	;@0178D
	lea	si, [si+MODULE_POOLS]	;@0178F
	mov	word ptr [si+PL_FREE], 0FF80h	;@01793
@@10:	mov	si, MODULE_NAME	;@01798
	shr	cx, 1	;@0179B
	rep movsw	;@0179D
	rcl	cx, 1	;@0179F
	rep movsb	;@017A1
	cmp	byte ptr ds:[MODULE_ORIGIN], 0	;@017A3
	je	@@13	;@017A8
	mov	si, word ptr ds:[RECORD_END]	;@017AA
	inc	si	;@017AE
	push	ds	;@017AF
	pop	es	;@017B0
@@11:	mov	cx, word ptr ds:[INPUT_BUFFER_END]	;@017B1
	sub	cx, si	;@017B5
	cmp	cx, 2	;@017B7
	jae	@@12	;@017BA
	call	REFILL_INPUT	;@017BC
	jmp	@@11	;@017BF
@@12:	sub	ax, ax	;@017C1
	mov	di, si	;@017C3
	shr	cx, 1	;@017C5
	repe scasw	;@017C7
	mov	si, di	;@017C9
	je	@@11	;@017CB
	dec	si	;@017CD
	dec	si	;@017CE
	cmp	byte ptr [si], 1	;@017CF
	adc	si, ax	;@017D2
	jmp	NEXT_RECORD	;@017D4
@@13:	ret	;@017D7
; ALLOC_SYMBOL: a new symbol entry ([SYMBOL_ENTRY_SIZE] bytes) at ES:DI from the symbol pool
; ([SYMBOL_POOL_CURRENT], chained on when full; else GOTO_TABLE_OVERFLOW), cleared but for
; SY_STUB_OFFSET and SY_NEXT_IN_SEGMENT (FFFFh), and kept in LAST_SYMBOL.
ALLOC_SYMBOL:	push	ax	;@017D8
	push	cx	;@017D9
	mov	cx, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@017DA
	push	bx	;@017DE
	mov	bx, word ptr ds:[SYMBOL_POOL_CURRENT]	;@017DF
	les	di, dword ptr [bx+PL_FREE]	;@017E3
	add	di, cx	;@017E6
	cmp	di, word ptr [bx]	;@017E8
	ja	@@2	;@017EA
	xchg	word ptr [bx+PL_FREE], di	;@017EC
ifdef	IDE
	LOADSEG	es, <bx+4>	;+0803
endif
	pop	bx	;@017EF
@@1:	mov	word ptr ds:[LAST_SYMBOL], di	;@017F0
	push	di	;@017F4
	mov	al, 0	;@017F5
	cld	;@017F7
	rep stosb	;@017F8
	pop	di	;@017FA
	dec	word ptr es:[di+SY_STUB_OFFSET]	;@017FB
	dec	word ptr es:[di+SY_NEXT_IN_SEGMENT]	;@017FF
	pop	cx	;@01803
	pop	ax	;@01804
	ret	;@01805
@@2:	call	POOL_ALLOC_CHAIN	;@01806
	pop	bx	;@01809
	jae	@@1	;@0180A
	jmp GOTO_TABLE_OVERFLOW	;@0180C
; ADD_EXTERN: give the name at ES:BX a symbol if it has none (flags DL), and append the
; symbol to the module's list of externals (782h/784h).
ADD_EXTERN:	mov	ax, word ptr es:[bx]	;@0180F
	cmp	ax, 0FFFFh	;@01812
	jne	@@1	;@01815
	call	ALLOC_SYMBOL	;@01817
	or	byte ptr es:[di+SY_FLAGS], dl	;@0181A
	mov	word ptr es:[di+SY_NAME], bx	;@0181E
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@01822
	mov	word ptr es:[di+SY_MODULE], ax	;@01825
	xchg	ax, di	;@01829
	push	bx	;@0182A
	and	bx, 3	;@0182B
	shl	bx, 1	;@0182E
	shl	bx, 1	;@01830
	shl	bx, 1	;@01832
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@01834
	pop	bx	;@01838
	mov	word ptr es:[bx], ax	;@01839
@@1:	les	di, dword ptr ds:[EXTERN_TABLE_END]	;@0183C
	add	di, 2	;@01840
	cmp	di, word ptr ds:[EXTERN_TABLE_LIMIT]	;@01843
	jbe	@@2	;@01847
	mov	di, 2	;@01849
	push	di	;@0184C
	mov	di, EXTERN_TABLE_LIMIT	;@0184D
	call	POOL_ALLOC	;@01850
	jae	@@3	;@01853
	call	TABLE_OVERFLOW	;@01855
@@2:	xchg	word ptr ds:[EXTERN_TABLE_END], di	;@01858
ifdef	IDE
	LOADTAB	es, <EXTERN_TABLE_SEG>	;+0881
endif
@@3:	mov	word ptr ds:[EXTERN_LIST_TAIL], di	;@0185C
	mov	word ptr es:[di], ax	;@01860
	ret	;@01863
; P1_EXTDEF_NAMES: the names of an EXTDEF or LEXTDEF record (DL: their flags).
P1_EXTDEF_NAMES:	mov	bx, word ptr ds:[LAST_EXTERN_NAME]	;@01864
	or	dl, 10h	;@01868
	jmp	short @@3	;@0186B
@@1:	test	dl, 4	;@0186D
	je	@@2	;@01870
	call	QUALIFY_LOCAL_NAME	;@01872
@@2:	mov	ah, 0	;@01875
	call	HASH_NAME_DS	;@01877
	call	ADD_EXTERN	;@0187A
	cmp	byte ptr [si], 80h	;@0187D
	sbb	si, -2	;@01880
@@3:	cmp	si, word ptr ds:[RECORD_END]	;@01883
	jb	@@1	;@01887
	mov	word ptr ds:[LAST_EXTERN_NAME], bx	;@01889
	jmp	SKIP_RECORD	;@0188D
; P1_EXTDEF: pass 1, EXTDEF (8Ch): external names.
P1_EXTDEF:	mov	dl, 0	;@01890
	jmp	P1_EXTDEF_NAMES	;@01892
; P1_LEXTDEF: pass 1, LEXTDEF (B4h): module-local external names.
P1_LEXTDEF:	mov	dl, 4	;@01894
	jmp	P1_EXTDEF_NAMES	;@01896
; READ_PUBDEF_BASE: skip a PUBDEF's group index and read its segment index. Returns in AX
; the segment's 10-byte entry (MODULE_SEGMENT_BASE + 10*(index-1), an 8-bit multiply) with DL 0,
; raising LAST_NEEDED_SEGMENT to the index; for index 0 (absolute base) DL 2 and AX 0 (the frame
; word is read and discarded); FFFFh for an index above 4000h.
READ_PUBDEF_BASE:	cmp	byte ptr [si], 80h	;@01898
	sbb	si, -2	;@0189B
	sub	bx, bx	;@0189E
	add	bl, byte ptr [si]	;@018A0
	jge	@@1	;@018A2
	inc	si	;@018A4
	sub	bl, 80h	;@018A5
	mov	bh, bl	;@018A8
	mov	bl, byte ptr [si]	;@018AA
@@1:	inc	si	;@018AC
	or	bx, bx	;@018AD
	jne	@@2	;@018AF
	mov	dl, 2	;@018B1
	lodsw	;@018B3
	sub	ax, ax	;@018B4
	jmp	short @@4	;@018B6
@@2:	mov	dl, 0	;@018B8
	cmp	bx, 4000h	;@018BA
	jg	@@5	;@018BE
	cmp	bx, word ptr ds:[LAST_NEEDED_SEGMENT]	;@018C0
	jbe	@@3	;@018C4
	mov	word ptr ds:[LAST_NEEDED_SEGMENT], bx	;@018C6
@@3:	dec	bx	;@018CA
	xchg	ax, bx	;@018CB
	mov	ah, 0Ah	;@018CC
	mul	ah	;@018CE
	xchg	ax, bx	;@018D0
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@018D1
	xchg	ax, bx	;@018D5
@@4:	ret	;@018D6
@@5:	mov	ax, 0FFFFh	;@018D7
	jmp	@@4	;@018DA
; NAME_SYMBOL_WORD: for the name entry BX, the module that defines its symbol (SY_MODULE), in SI
; (DEFINE_PUBLIC, for the duplicate message).
NAME_SYMBOL_WORD:	push	bx	;@018DC
	and	bx, 3	;@018DD
	shl	bx, 1	;@018E0
	shl	bx, 1	;@018E2
	shl	bx, 1	;@018E4
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@018E6
	pop	bx	;@018EA
	mov	si, word ptr es:[bx]	;@018EB
	push	si	;@018EE
	and	si, 3	;@018EF
	shl	si, 1	;@018F2
	shl	si, 1	;@018F4
	shl	si, 1	;@018F6
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@018F8
	pop	si	;@018FC
	mov	si, word ptr es:[si+SY_MODULE]	;@018FD
	ret	;@01901
; DEFINE_PUBLIC: define the public name at ES:BX from PUBDEF_BASE_SEGMENT, PUBLIC_OFFSET and
; PUBLIC_FLAGS, in a new symbol or over an external or a not yet allocated communal; a public of an
; overlay-class segment is chained on its SG_PUBLICS. A second definition is an error ("%s defined
; in module %s is duplicated"); in a library module (MODULE_ORIGIN 2) it is ignored, or a warning
; with /d.
DEFINE_PUBLIC:	cmp	word ptr es:[bx], -1	;@01902
	je	@@1	;@01906
	jmp	@@6	;@01908
@@1:	call	ALLOC_SYMBOL	;@0190B
@@2:	mov	word ptr ds:[LAST_SYMBOL], di	;@0190E
	mov	ax, word ptr ds:[PUBDEF_BASE_SEGMENT]	;@01912
	mov	word ptr es:[di], ax	;@01915
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@01918
	mov	word ptr es:[di+SY_MODULE], ax	;@0191B
	mov	ax, word ptr ds:[PUBLIC_OFFSET]	;@0191F
	mov	word ptr es:[di+SY_OFFSET], ax	;@01922
ifndef	IDE
	mov	ax, word ptr ds:[PUBLIC_OFFSET+2]	;@01926
	mov	word ptr es:[di+SY_OFFSET+2], ax	;@01929
endif
	mov	word ptr es:[di+SY_NAME], bx	;@0192D
	mov	al, byte ptr ds:[PUBLIC_FLAGS]	;@01931
	mov	byte ptr es:[di+SY_FLAGS], al	;@01934
	test	al, 2	;@01938
	je	@@3	;@0193A
	mov	byte ptr es:[di+SY_DEBUG_FLAGS], 5	;@0193C
@@3:	mov	dx, 0FFFFh	;@01941
	push	bx	;@01944
	test	al, 2	;@01945
	jne	@@4	;@01947
	mov	bx, word ptr ds:[PUBDEF_BASE_SEGMENT]	;@01949
	mov	cx, word ptr ds:[OVERLAY_CLASS_NAME]	;@0194D
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@01951
	cmp	cx, word ptr es:[bx+SD_CLASS]	;@01955
	jne	@@4	;@01959
	mov	dx, di	;@0195B
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0195D
	xchg	word ptr es:[bx+SG_PUBLICS], dx	;@01961
	push	di	;@01965
	and	di, 3	;@01966
	shl	di, 1	;@01969
	shl	di, 1	;@0196B
	shl	di, 1	;@0196D
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@0196F
	pop	di	;@01973
	mov	word ptr es:[di+SY_NEXT_IN_SEGMENT], dx	;@01974
@@4:	pop	bx	;@01978
	push	bx	;@01979
	and	bx, 3	;@0197A
	shl	bx, 1	;@0197D
	shl	bx, 1	;@0197F
	shl	bx, 1	;@01981
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@01983
	pop	bx	;@01987
	mov	word ptr es:[bx], di	;@01988
@@5:	ret	;@0198B
@@6:	mov	di, word ptr es:[bx]	;@0198C
	push	di	;@0198F
	and	di, 3	;@01990
	shl	di, 1	;@01993
	shl	di, 1	;@01995
	shl	di, 1	;@01997
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@01999
	pop	di	;@0199D
	test	byte ptr es:[di+SY_FLAGS], 18h	;@0199E
	je	@@8	;@019A3
	test	byte ptr es:[di+SY_FLAGS], 10h	;@019A5
	je	@@7	;@019AA
	jmp	@@2	;@019AC
@@7:	cmp	word ptr es:[di], -2	;@019AF
	jb	@@8	;@019B3
	jmp	@@2	;@019B5
@@8:	cmp	byte ptr ds:[MODULE_ORIGIN], 1	;@019B8
	jbe	@@9	;@019BD
	cmp	byte ptr ds:[WARN_DUPLICATE_SYMBOLS], 1	;@019BF
	jne	@@5	;@019C4
@@9:	push	si	;@019C6
	push	di	;@019C7
	push	bx	;@019C8
	push	di	;@019C9
	push	ax	;@019CA
	push	dx	;@019CB
	push	bx	;@019CC
	call	NAME_SYMBOL_WORD	;@019CD
	mov	bx, si	;@019D0
	pop	si	;@019D2
	push	bx	;@019D3
	mov	di, MESSAGE_NAME_1	;@019D4
	push	si	;@019D7
	and	si, 3	;@019D8
	shl	si, 1	;@019DB
	shl	si, 1	;@019DD
	shl	si, 1	;@019DF
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@019E1
	pop	si	;@019E5
	cmp	byte ptr es:[si+NM_TEXT], 40h	;@019E6
	je	@@10	;@019EB
	call	COPY_NAME	;@019ED
	jmp	short @@11	;@019F0
@@10:	call	DEMANGLE_NAME	;@019F2
@@11:	pop	si	;@019F5
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@019F6
	and	si, -2	;@019FC
	cmp	si, word ptr ds:[CURRENT_MODULE_NUMBER]	;@019FF
	je	@@13	;@01A03
	push	si	;@01A05
	and	si, 3	;@01A06
	shl	si, 1	;@01A09
	shl	si, 1	;@01A0B
	shl	si, 1	;@01A0D
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@01A0F
	pop	si	;@01A13
	mov	si, word ptr es:[si]	;@01A14
	mov	di, MESSAGE_NAME_2	;@01A17
	call	COPY_NAME	;@01A1A
	push	ds	;@01A1D
	mov	ax, MESSAGE_NAME_2	;@01A1E
	push	ax	;@01A21
	push	ds	;@01A22
	mov	ax, MESSAGE_NAME_1	;@01A23
	push	ax	;@01A26
	mov	cx, 8	;@01A27
	push	cx	;@01A2A
	cmp	byte ptr ds:[MODULE_ORIGIN], 2	;@01A2B
	je	@@12	;@01A30
	mov	ax, M_DUPLICATE_IN_MODULE	;@01A32
	push	ax	;@01A35
	call	ERROR	;@01A36
	jmp	short @@15	;@01A39
@@12:	mov	ax, M_W_DUPLICATE_IN_MODULE	;@01A3B
	push	ax	;@01A3E
	call	WARNING	;@01A3F
	jmp	short @@15	;@01A42
@@13:	push	ds	;@01A44
	mov	ax, MESSAGE_NAME_1	;@01A45
	push	ax	;@01A48
	mov	cx, 4	;@01A49
	push	cx	;@01A4C
	cmp	byte ptr ds:[MODULE_ORIGIN], 2	;@01A4D
	je	@@14	;@01A52
	mov	ax, M_DUPLICATE	;@01A54
	push	ax	;@01A57
	call	ERROR	;@01A58
	jmp	short @@15	;@01A5B
@@14:	mov	ax, M_W_DUPLICATE	;@01A5D
	push	ax	;@01A60
	call	WARNING	;@01A61
@@15:	pop	dx	;@01A64
	pop	ax	;@01A65
	pop	di	;@01A66
	pop	bx	;@01A67
	pop	di	;@01A68
	pop	si	;@01A69
	jmp	@@5	;@01A6A
; P1_PUBDEF_NAMES: the names of a PUBDEF or LPUBDEF record (AL: flags, 4 local): the base
; (READ_PUBDEF_BASE), then DEFINE_PUBLIC for each name and offset, unless the base index was above
; 4000h. For a DLL a public WEP is defined as __WEP unless PUBDEF_ALIAS_COUNT is FFh.
P1_PUBDEF_NAMES:	mov	byte ptr ds:[PUBLIC_FLAGS], al	;@01A6D
	call	READ_PUBDEF_BASE	;@01A70
	or	byte ptr ds:[PUBLIC_FLAGS], dl	;@01A73
	mov	word ptr ds:[PUBDEF_BASE_SEGMENT], ax	;@01A77
	jmp	short @@6	;@01A7A
@@1:	test	byte ptr ds:[PUBLIC_FLAGS], 4	;@01A7C
	je	@@2	;@01A81
	call	QUALIFY_LOCAL_NAME	;@01A83
@@2:	mov	ah, 0	;@01A86
	call	HASH_NAME_DS	;@01A88
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@01A8B
	jne	@@4	;@01A90
	cmp	bx, word ptr ds:[WEP_NAME]	;@01A92
	jne	@@4	;@01A96
	cmp	byte ptr ds:[PUBDEF_ALIAS_COUNT], 0FFh	;@01A98
	je	@@3	;@01A9D
	mov	bx, word ptr ds:[UNDERSCORE_WEP_NAME]	;@01A9F
	jmp	short @@4	;@01AA3
@@3:	inc	byte ptr ds:[PUBDEF_ALIAS_COUNT]	;@01AA5
@@4:	push	bx	;@01AA9
	lodsw	;@01AAA
	mov	word ptr ds:[PUBLIC_OFFSET], ax	;@01AAB
ifndef	IDE
	xor	ax, ax	;@01AAE
	cmp	ax, word ptr ds:[RECORD_IS_32BIT]	;@01AB0
	je	@@5	;@01AB4
	lodsw	;@01AB6
@@5:	mov	word ptr ds:[PUBLIC_OFFSET+2], ax	;@01AB7
endif
	cmp	byte ptr [si], 80h	;@01ABA
	sbb	si, -2	;@01ABD
	pop	bx	;@01AC0
	cmp	word ptr ds:[PUBDEF_BASE_SEGMENT], -1	;@01AC1
	je	@@6	;@01AC6
	call	DEFINE_PUBLIC	;@01AC8
@@6:	cmp	si, word ptr ds:[RECORD_END]	;@01ACB
	jb	@@1	;@01ACF
	jmp	SKIP_RECORD	;@01AD1
; P1_PUBDEF: pass 1, PUBDEF (90h): public names.
P1_PUBDEF:	sub	ax, ax	;@01AD4
	jmp	P1_PUBDEF_NAMES	;@01AD6
; P1_LPUBDEF: pass 1, LPUBDEF (B6h, and 92h): module-local public names.
P1_LPUBDEF:	mov	ax, 4	;@01AD8
	jmp	P1_PUBDEF_NAMES	;@01ADB
; MARK_DEBUG_SEGMENT: set the bit of segment index BX (from 1) in the bitmap at 18Ah, the
; module's segments that have debug information (counting new ones in [MODULE_DEBUG_SEGMENTS]).
MARK_DEBUG_SEGMENT:	push	si	;@01ADD
	dec	bx	;@01ADE
	cmp	bx, 400h	;@01ADF
	jae	@@2	;@01AE3
	mov	si, bx	;@01AE5
	and	si, 7	;@01AE7
	shr	bx, 1	;@01AEA
	shr	bx, 1	;@01AEC
	shr	bx, 1	;@01AEE
	mov	al, byte ptr cs:BIT_MASKS[si]	;@01AF0
	test	byte ptr [bx+DEBUG_SEGMENT_BITMAP], al	;@01AF5
	jne	@@1	;@01AF9
	inc	word ptr ds:[MODULE_DEBUG_SEGMENTS]	;@01AFB
	or	byte ptr [bx+DEBUG_SEGMENT_BITMAP], al	;@01AFF
@@1:	pop	si	;@01B03
	ret	;@01B04
@@2:	call	BAD_OBJECT	;@01B05
; BIT_MASKS: the eight single-bit masks, 1 to 80h.
BIT_MASKS	db	1, 2, 4, 8, 10h, 20h, 40h, 80h	;@01B08
; P1_LINNUM: pass 1, LINNUM (94h).
P1_LINNUM:	cmp	byte ptr [si], 80h	;@01B10
	sbb	si, -2	;@01B13
	sub	bx, bx	;@01B16
	add	bl, byte ptr [si]	;@01B18
	jge	@@1	;@01B1A
	inc	si	;@01B1C
	sub	bl, 80h	;@01B1D
	mov	bh, bl	;@01B20
	mov	bl, byte ptr [si]	;@01B22
@@1:	inc	si	;@01B24
	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;@01B25
	je	@@5	;@01B2A
	cmp	bx, 4000h	;@01B2C
	jg	@@6	;@01B30
	cmp	bx, word ptr ds:[LAST_LINNUM_SEGMENT]	;@01B32
	je	@@3	;@01B36
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], bx	;@01B38
	inc	word ptr ds:[MODULE_CORRELATIONS]	;@01B3C
	mov	ax, word ptr ds:[MODULE_CORRELATIONS]	;@01B40
	cmp	ax, word ptr ds:[MAX_MODULE_CORRELATIONS]	;@01B43
	jbe	@@2	;@01B47
	mov	word ptr ds:[MAX_MODULE_CORRELATIONS], ax	;@01B49
@@2:	call	MARK_DEBUG_SEGMENT	;@01B4C
@@3:	cmp	word ptr ds:[CURRENT_SOURCE_FILE], -1	;@01B4F
	jne	@@4	;@01B54
	inc	word ptr ds:[MODULE_SOURCE_FILES]	;@01B56
	mov	word ptr ds:[CURRENT_SOURCE_FILE], 0	;@01B5A
@@4:	mov	ax, word ptr ds:[RECORD_END]	;@01B60
	sub	ax, si	;@01B63
	shr	ax, 1	;@01B65
	shr	ax, 1	;@01B67
	add	word ptr ds:[MODULE_LINE_COUNT], ax	;@01B69
	cmp	byte ptr ds:[MODULE_DEBUG_KIND], 0	;@01B6D
	jne	@@5	;@01B72
	mov	byte ptr ds:[MODULE_DEBUG_KIND], 2	;@01B74
@@5:	jmp	SKIP_RECORD	;@01B79
@@6:	call	FIND_DEBUG_SCOPE	;@01B7C
	cmp	word ptr ds:[CURRENT_SOURCE_FILE], -1	;@01B7F
	jne	@@7	;@01B84
	inc	word ptr es:[di+DSC_SOURCE_COUNT]	;@01B86
	mov	word ptr ds:[CURRENT_SOURCE_FILE], 0	;@01B8A
@@7:	mov	ax, word ptr ds:[RECORD_END]	;@01B90
	sub	ax, si	;@01B93
	shr	ax, 1	;@01B95
	shr	ax, 1	;@01B97
	add	word ptr es:[di+DSC_LINE_COUNT], ax	;@01B99
	cmp	byte ptr es:[di+DSC_DEBUG_KIND], 0	;@01B9D
	jne	@@8	;@01BA2
	mov	byte ptr es:[di+DSC_DEBUG_KIND], 2	;@01BA4
@@8:	inc	word ptr es:[di+DSC_CORREL_COUNT]	;@01BA9
	jmp	SKIP_RECORD	;@01BAD
; P1_LNAMES: pass 1, LNAMES (96h): segment, class and group names.
P1_LNAMES:	jmp	short @@3	;@01BB0
@@1:	mov	ah, 80h	;@01BB2
	call	HASH_NAME_DS	;@01BB4
	mov	di, 2	;@01BB7
	push	di	;@01BBA
	mov	di, LNAMES_TABLE_END-2	;@01BBB
	call	POOL_ALLOC	;@01BBE
	jae	@@2	;@01BC1
	call	TABLE_OVERFLOW	;@01BC3
@@2:	mov	word ptr es:[di], bx	;@01BC6
@@3:	cmp	si, word ptr ds:[RECORD_END]	;@01BC9
	jb	@@1	;@01BCD
	jmp	SKIP_RECORD	;@01BCF
; STORE_NAME_PAIR: store the name entries BX and DX at ES:DI, giving each name the next
; number (3D8h) the first time it is stored; the entry of the pair at 438h/44Ch is kept
; in C41h.
STORE_NAME_PAIR:	mov	word ptr es:[di], bx	;@01BD2
	mov	word ptr es:[di+SD_CLASS], dx	;@01BD5
ifndef	IDE
	cmp	word ptr ds:[DOSSEG_PADDED_SEGMENT], -1	;@01BD9
	jne	@@1	;@01BDE
	cmp	bx, word ptr ds:[TEXT_NAME]	;@01BE0
	jne	@@1	;@01BE4
	cmp	dx, word ptr ds:[CODE_NAME]	;@01BE6
	jne	@@1	;@01BEA
	mov	word ptr ds:[DOSSEG_PADDED_SEGMENT], di	;@01BEC
endif
@@1:	mov	ax, word ptr ds:[NAME_NUMBER_COUNTER]	;@01BF0
	push	bx	;@01BF3
	and	bx, 3	;@01BF4
	shl	bx, 1	;@01BF7
	shl	bx, 1	;@01BF9
	shl	bx, 1	;@01BFB
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@01BFD
	pop	bx	;@01C01
	cmp	word ptr es:[bx], -1	;@01C02
	jne	@@2	;@01C06
	inc	ax	;@01C08
	mov	word ptr es:[bx], ax	;@01C09
@@2:	xchg	bx, dx	;@01C0C
	push	bx	;@01C0E
	and	bx, 3	;@01C0F
	shl	bx, 1	;@01C12
	shl	bx, 1	;@01C14
	shl	bx, 1	;@01C16
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@01C18
	pop	bx	;@01C1C
	cmp	word ptr es:[bx], -1	;@01C1D
	jne	@@3	;@01C21
	inc	ax	;@01C23
	mov	word ptr es:[bx], ax	;@01C24
@@3:	mov	word ptr ds:[NAME_NUMBER_COUNTER], ax	;@01C27
	ret	;@01C2A
; P1_SEGDEF: pass 1, SEGDEF (98h): a new segment entry with module, ACBP, the frame of an absolute
; segment, length and names (STORE_NAME_PAIR). Under the overlay option a noted class, or a class
; ending in CODE for an FFFEh entry, becomes OVERLAY_CLASS_NAME. A segment that is not empty BSS/STACK
; sets LAST_NEEDED_SEGMENT. Alignment 6 or 7 is fatal (M_BAD_SEGMENT_DEF).
P1_SEGDEF:	call	ALLOC_SEGMENT_ENTRY	;@01C2B
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@01C2E
	mov	word ptr es:[di+SD_MODULE], ax	;@01C31
	lodsb	;@01C35
	mov	byte ptr es:[di+SD_ACBP], al	;@01C36
	cmp	al, 0C0h	;@01C3A
	jb	@@1	;@01C3C
	jmp	@@13	;@01C3E
@@1:	test	al, 0E0h	;@01C41
	jne	@@2	;@01C43
	lodsw	;@01C45
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@01C46
	mov	word ptr es:[di], ax	;@01C4A
	inc	si	;@01C4D
@@2:	lodsw	;@01C4E
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@01C4F
	mov	word ptr es:[di+SD_LENGTH], ax	;@01C53
	xchg	ax, cx	;@01C57
	mov	ax, 2	;@01C58
	and	al, byte ptr es:[di+SD_ACBP]	;@01C5B
	shr	ax, 1	;@01C5F
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@01C61
	je	@@3	;@01C66
	lodsw	;@01C68
@@3:	or	cl, al	;@01C69
	mov	byte ptr es:[di+SD_LENGTH_HI], al	;@01C6B
	sub	bx, bx	;@01C6F
	add	bl, byte ptr [si]	;@01C71
	jge	@@4	;@01C73
	inc	si	;@01C75
	sub	bl, 80h	;@01C76
	mov	bh, bl	;@01C79
	mov	bl, byte ptr [si]	;@01C7B
@@4:	inc	si	;@01C7D
	dec	bx	;@01C7E
	shl	bx, 1	;@01C7F
	mov	dx, bx	;@01C81
	sub	bx, bx	;@01C83
	add	bl, byte ptr [si]	;@01C85
	jge	@@5	;@01C87
	inc	si	;@01C89
	sub	bl, 80h	;@01C8A
	mov	bh, bl	;@01C8D
	mov	bl, byte ptr [si]	;@01C8F
@@5:	inc	si	;@01C91
	dec	bx	;@01C92
	shl	bx, 1	;@01C93
	LOADTAB	es, <LNAMES_TABLE_SEG>	;@01C95
	mov	bx, word ptr es:[bx]	;@01C99
	xchg	dx, bx	;@01C9C
	mov	bx, word ptr es:[bx]	;@01C9E
	mov	ax, word ptr ds:[SEGDEF_COUNT]	;@01CA1
	inc	ax	;@01CA4
	mov	word ptr ds:[SEGDEF_COUNT], ax	;@01CA5
	or	cx, cx	;@01CA8
	jne	@@6	;@01CAA
	cmp	dx, word ptr ds:[BSS_NAME]	;@01CAC
	je	@@7	;@01CB0
	cmp	dx, word ptr ds:[STACK_NAME]	;@01CB2
	je	@@7	;@01CB6
@@6:	mov	word ptr ds:[LAST_NEEDED_SEGMENT], ax	;@01CB8
@@7:	push	si	;@01CBB
	push	di	;@01CBC
	cmp	word ptr ds:[OVERLAY_OPTION_ON], 1	;@01CBD
	jne	@@12	;@01CC2
	xor	di, di	;@01CC4
@@8:	cmp	di, word ptr ds:[NAME_WORD_TABLE_END]	;@01CC6
	jae	@@12	;@01CCA
	LOADTAB	es, <NAME_WORD_TABLE_SEG>	;@01CCC
	cmp	word ptr es:[di], -2	;@01CD0
	je	@@10	;@01CD4
	cmp	dx, word ptr es:[di]	;@01CD6
	je	@@11	;@01CD9
@@9:	inc	di	;@01CDB
	inc	di	;@01CDC
	jmp	@@8	;@01CDD
@@10:	mov	si, dx	;@01CDF
	push	si	;@01CE1
	and	si, 3	;@01CE2
	shl	si, 1	;@01CE5
	shl	si, 1	;@01CE7
	shl	si, 1	;@01CE9
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@01CEB
	pop	si	;@01CEF
	mov	al, byte ptr es:[si+NM_LENGTH]	;@01CF0
	and	ax, 3Fh	;@01CF4
	cmp	ax, 4	;@01CF7
	jb	@@9	;@01CFA
	add	si, ax	;@01CFC
	cmp	word ptr es:[si-1], 4F43h	;@01CFE
	jne	@@9	;@01D04
	cmp	word ptr es:[si+1], 4544h	;@01D06
	jne	@@9	;@01D0C
@@11:	mov	dx, word ptr ds:[OVERLAY_CLASS_NAME]	;@01D0E
@@12:	pop	di	;@01D12
	pop	si	;@01D13
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@01D14
	call	STORE_NAME_PAIR	;@01D18
	jmp	SKIP_RECORD	;@01D1B
@@13:	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@01D1E
	xor	ax, ax	;@01D24
	push	ax	;@01D26
	mov	ax, M_BAD_SEGMENT_DEF	;@01D27
	push	ax	;@01D2A
	call	FATAL	;@01D2B
; GROUP_ADD_SEGMENT: a GRPDEF member; a bad one is fatal ("Illegal group definition").
GROUP_ADD_SEGMENT:	or	bx, bx	;@01D2E
	je	@@2	;@01D30
	dec	bx	;@01D32
	xchg	ax, bx	;@01D33
	mov	ah, 0Ah	;@01D34
	mul	ah	;@01D36
	xchg	ax, bx	;@01D38
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@01D39
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@01D3D
	cmp	word ptr es:[bx], -1	;@01D41
	jne	@@2	;@01D45
	mov	word ptr es:[bx], dx	;@01D47
	cmp	cx, -1	;@01D4A
	jne	@@1	;@01D4D
	mov	cx, bx	;@01D4F
@@1:	ret	;@01D51
@@2:	mov	si, dx	;@01D52
	mov	di, MESSAGE_NAME_1	;@01D54
	call	COPY_NAME	;@01D57
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@01D5A
	push	ds	;@01D60
	mov	ax, MESSAGE_NAME_1	;@01D61
	push	ax	;@01D64
	mov	cx, 4	;@01D65
	push	cx	;@01D68
	mov	ax, M_BAD_GROUP_DEF	;@01D69
	push	ax	;@01D6C
	call	FATAL	;@01D6D
; P1_GRPDEF: pass 1, GRPDEF (9Ah).
P1_GRPDEF:	mov	byte ptr ds:[GRPDEF_FIRST_SEGMENT], 1	;@01D70
	sub	bx, bx	;@01D75
	add	bl, byte ptr [si]	;@01D77
	jge	@@1	;@01D79
	inc	si	;@01D7B
	sub	bl, 80h	;@01D7C
	mov	bh, bl	;@01D7F
	mov	bl, byte ptr [si]	;@01D81
@@1:	inc	si	;@01D83
	dec	bx	;@01D84
	shl	bx, 1	;@01D85
	LOADTAB	es, <LNAMES_TABLE_SEG>	;@01D87
	mov	dx, word ptr es:[bx]	;@01D8B
	mov	di, 4	;@01D8E
	push	di	;@01D91
	mov	di, MODULE_GROUPS_END-2	;@01D92
	call	POOL_ALLOC	;@01D95
	jae	@@2	;@01D98
	call	TABLE_OVERFLOW	;@01D9A
@@2:	mov	word ptr es:[di], dx	;@01D9D
	mov	cx, 0FFFFh	;@01DA0
	jmp	short @@6	;@01DA3
@@3:	lodsb	;@01DA5
	cmp	al, 0FFh	;@01DA6
	jne	@@7	;@01DA8
	sub	bx, bx	;@01DAA
	add	bl, byte ptr [si]	;@01DAC
	jge	@@4	;@01DAE
	inc	si	;@01DB0
	sub	bl, 80h	;@01DB1
	mov	bh, bl	;@01DB4
	mov	bl, byte ptr [si]	;@01DB6
@@4:	inc	si	;@01DB8
	dec	byte ptr ds:[GRPDEF_FIRST_SEGMENT]	;@01DB9
	jne	@@5	;@01DBD
	cmp	bx, word ptr ds:[LAST_NEEDED_SEGMENT]	;@01DBF
	jbe	@@5	;@01DC3
	mov	word ptr ds:[LAST_NEEDED_SEGMENT], bx	;@01DC5
@@5:	call	GROUP_ADD_SEGMENT	;@01DC9
@@6:	cmp	si, word ptr ds:[RECORD_END]	;@01DCC
	jb	@@3	;@01DD0
	LOADTAB	es, <MODULE_GROUPS_SEG>	;@01DD2
	mov	word ptr es:[di+GD_FIRST_SEGMENT], cx	;@01DD6
	jmp	SKIP_RECORD	;@01DDA
@@7:	xor	bx, bx	;@01DDD
	jmp	@@5	;@01DDF
; LIDATA_REPEAT_COUNT: for a fixup at offset DI of the held LIDATA data (RECORD_DATA_BUFFER,
; copied by P1_LIDATA), walk the nested iterated blocks to the one holding that offset and
; return AX = the product of the repeat counts around it, the number of copies the expansion
; makes (callers count AX-1 more relocations). It loops until it finds the block (no end check)
; and returns CF set. A product over 16 bits, or a 32-bit repeat count over 16 bits, is fatal
; (RELOC_TABLE_OVERFLOW). (P1_FIXUPP, P1_FIXUPP_NE; both pass only the low 6 bits of the offset.) (formerly P1_SCAN_FIXUPS).
LIDATA_REPEAT_COUNT:	push	cx	;@01DE1
	push	dx	;@01DE2
	push	si	;@01DE3
	push	di	;@01DE4
	mov	si, RECORD_DATA_BUFFER	;@01DE5
	add	di, si	;@01DE8
@@1:	call	@@2	;@01DEA
	jae	@@1	;@01DED
	pop	di	;@01DEF
	pop	si	;@01DF0
	pop	dx	;@01DF1
	pop	cx	;@01DF2
	ret	;@01DF3
@@2:	lodsw	;@01DF4
	push	ax	;@01DF5
ifndef	IDE
	xor	ax, ax	;@01DF6
	cmp	word ptr ds:[DATA_RECORD_32BIT], 0	;@01DF8
	je	@@3	;@01DFD
	lodsw	;@01DFF
@@3:	push	ax	;@01E00
endif
	lodsw	;@01E01
	mov	cx, ax	;@01E02
	jcxz	@@5	;@01E04
@@4:	push	cx	;@01E06
	call	@@2	;@01E07
	pop	cx	;@01E0A
	jb	@@6	;@01E0B
	loop	@@4	;@01E0D
	jmp	short @@7	;@01E0F
@@5:	lodsb	;@01E11
	sub	ah, ah	;@01E12
	add	si, ax	;@01E14
	cmp	si, di	;@01E16
	jb	@@7	;@01E18
	mov	ax, 1	;@01E1A
@@6:	pop	dx	;@01E1D
ifndef	IDE
	and	dx, dx	;@01E1E
	jne	RELOC_TABLE_OVERFLOW	;@01E20
	pop	dx	;@01E22
endif
	mul	dx	;@01E23
ifndef	IDE
	and	dx, dx	;@01E25
	jne	RELOC_TABLE_OVERFLOW	;@01E27
endif
	stc	;@01E29
	ret	;@01E2A
@@7:	pop	dx	;@01E2B
ifndef	IDE
	pop	dx	;@01E2C
endif
	clc	;@01E2D
	ret	;@01E2E
; RELOC_TABLE_OVERFLOW: fatal "Relocation table overflow": a FIXUPP record's relocation count
; passes 16 bits when its LIDATA repeats are added (P1_FIXUPP, P1_FIXUPP_NE), or the product of
; the repeat counts does, or a 32-bit repeat count has a nonzero high word (LIDATA_REPEAT_COUNT) (formerly COUNT_RELOCATION).
ifndef	IDE
RELOC_TABLE_OVERFLOW:	xor	ax, ax	;@01E2F
	push	ax	;@01E31
	mov	ax, M_RELOC_TABLE_OVERFLOW	;@01E32
	push	ax	;@01E35
	call	FATAL	;@01E36
endif
; P1_FIXUPP: pass 1, FIXUPP (9Ch): count the module's segment relocations (FIXUP subrecords whose
; location's low 3 bits are 2, 3 or 7, times the LIDATA repeats) into SG_FIXUP_COUNT of
; DATA_SEGMENT_ENTRY and MODULE_RELOC_COUNT (not for the overlay class or @OVYDATA), or CM_RELOC_COUNT
; of LAST_LEDATA_SEGMENT; threads are skipped. Passing 16 bits with the LIDATA repeats is fatal
; (RELOC_TABLE_OVERFLOW). NE output goes to P1_FIXUPP_NE.
P1_FIXUPP:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@01E39
ifdef	IDE
	je	@@18	;+0EA6
else
	je	@@1	;@01E3E
endif
	jmp	P1_FIXUPP_NE	;@01E40
@@1:
ifndef	IDE
	mov	ax, word ptr ds:[DATA_RECORD_32BIT]	;@01E43
	shl	ax, 1	;@01E46
	mov	word ptr ds:[DISP_EXTRA_BYTES], ax	;@01E48
endif
@@18:	xor	cx, cx	;@01E4B
	jmp	short @@11	;@01E4D
@@2:	and	al, 7	;@01E4F
	jmp	short @@4	;@01E51
@@3:	lodsb	;@01E53
	test	al, 80h	;@01E54
	jne	@@6	;@01E56
	shr	al, 1	;@01E58
	shr	al, 1	;@01E5A
	test	al, 10h	;@01E5C
	jne	@@2	;@01E5E
	and	al, 3	;@01E60
@@4:	cmp	al, 3	;@01E62
	je	@@5	;@01E64
	ja	@@11	;@01E66
	cmp	byte ptr [si], 80h	;@01E68
	sbb	si, -2	;@01E6B
	jmp	short @@11	;@01E6E
@@5:	add	si, 2	;@01E70
	jmp	short @@11	;@01E73
@@6:	mov	ah, al	;@01E75
	lodsb	;@01E77
	mov	di, ax	;@01E78
ifdef	IDE
	and	ah, 18h	;+0EDA
else
	and	ah, 1Ch	;@01E7A
endif
ifdef	IDE
	cmp	ah, 8	;+0EDD
else
	cmp	ah, 18h	;@01E7D
endif
ifndef	IDE
	ja	@@7	;@01E80
	and	ah, 18h	;@01E82
	cmp	ah, 8	;@01E85
endif
	jne	@@8	;@01E88
@@7:	inc	cx	;@01E8A
	cmp	byte ptr ds:[DATA_RECORD_KIND], 1	;@01E8B
	jne	@@8	;@01E90
	and	di, 3Fh	;@01E92
	call	LIDATA_REPEAT_COUNT	;@01E95
	dec	ax	;@01E98
	add	cx, ax	;@01E99
ifndef	IDE
	jae	@@8	;@01E9B
	jmp	RELOC_TABLE_OVERFLOW	;@01E9D
endif
@@8:	lodsb	;@01E9F
	test	al, 80h	;@01EA0
	jne	@@9	;@01EA2
	cmp	al, 30h	;@01EA4
	jae	@@17	;@01EA6
	cmp	byte ptr [si], 80h	;@01EA8
	sbb	si, -2	;@01EAB
@@9:	not	al	;@01EAE
	test	al, 8	;@01EB0
	je	@@10	;@01EB2
	test	al, 3	;@01EB4
	je	@@16	;@01EB6
	cmp	byte ptr [si], 80h	;@01EB8
	sbb	si, -2	;@01EBB
@@10:	test	al, 4	;@01EBE
	je	@@11	;@01EC0
	add	si, 2	;@01EC2
ifndef	IDE
	add	si, word ptr ds:[DISP_EXTRA_BYTES]	;@01EC5
endif
@@11:	cmp	si, word ptr ds:[RECORD_END]	;@01EC9
	jae	@@12	;@01ECD
	jmp	@@3	;@01ECF
@@12:	mov	bx, word ptr ds:[DATA_SEGMENT_ENTRY]	;@01ED1
	cmp	bx, -1	;@01ED5
	je	@@14	;@01ED8
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@01EDA
	add	word ptr es:[bx+SG_FIXUP_COUNT], cx	;@01EDE
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@01EE2
	mov	ax, word ptr es:[bx+SD_CLASS]	;@01EE6
	cmp	ax, word ptr ds:[OVERLAY_CLASS_NAME]	;@01EEA
	je	@@13	;@01EEE
	cmp	ax, word ptr ds:[OVYDATA_NAME]	;@01EF0
	je	@@13	;@01EF4
	add	word ptr ds:[MODULE_RELOC_COUNT], cx	;@01EF6
@@13:	jmp	SKIP_RECORD	;@01EFA
@@14:	mov	bx, word ptr ds:[LAST_LEDATA_SEGMENT]	;@01EFD
	cmp	bx, -1	;@01F01
	je	@@15	;@01F04
	LOADTAB	es, <COMMUNAL_LIST_SEG>	;@01F06
	add	word ptr es:[bx+CM_RELOC_COUNT], cx	;@01F0A
@@15:	jmp	SKIP_RECORD	;@01F0E
@@16:	add	si, 2	;@01F11
ifndef	IDE
	add	si, word ptr ds:[DISP_EXTRA_BYTES]	;@01F14
endif
	jmp	@@10	;@01F18
@@17:	cmp	al, 40h	;@01F1A
	jae	@@9	;@01F1C
	add	si, 2	;@01F1E
ifndef	IDE
	add	si, word ptr ds:[DISP_EXTRA_BYTES]	;@01F21
endif
	jmp	@@9	;@01F25
; DECODE_START: skip the frame and target of the start address in a MODEND record and return its
; displacement (low word) in CX, unchanged when there is none (P1_MODEND, for COM_ENTRY_OFFSET).
ifndef	IDE
DECODE_START:	push	ax	;@01F27
	lodsb	;@01F28
	mov	ah, al	;@01F29
	and	al, 0F0h	;@01F2B
	js	@@2	;@01F2D
	cmp	al, 30h	;@01F2F
	jae	@@1	;@01F31
	cmp	byte ptr [si], 80h	;@01F33
	sbb	si, -2	;@01F36
	jmp	short @@2	;@01F39
@@1:	ja	@@2	;@01F3B
	add	si, 2	;@01F3D
@@2:	test	ah, 8	;@01F40
	jne	@@3	;@01F43
	test	ah, 4	;@01F45
	jne	@@7	;@01F48
	and	ah, 3	;@01F4A
	cmp	ah, 3	;@01F4D
	je	@@5	;@01F50
	cmp	byte ptr [si], 80h	;@01F52
	sbb	si, -2	;@01F55
	mov	cx, word ptr [si]	;@01F58
	add	si, 2	;@01F5A
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@01F5D
	je	@@8	;@01F62
	add	si, 2	;@01F64
	jmp	short @@8	;@01F67
@@3:	test	ah, 4	;@01F69
	jne	@@4	;@01F6C
	mov	cx, word ptr [si]	;@01F6E
	add	si, 2	;@01F70
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@01F73
	je	@@4	;@01F78
	add	si, 2	;@01F7A
@@4:	jmp	short @@8	;@01F7D
@@5:	add	si, 2	;@01F7F
	mov	cx, word ptr [si]	;@01F82
	add	si, 2	;@01F84
	jmp	short @@8	;@01F87
@@6:	add	si, 2	;@01F89
	jmp	short @@8	;@01F8C
@@7:	and	ah, 3	;@01F8E
	cmp	ah, 3	;@01F91
	je	@@6	;@01F94
	cmp	byte ptr [si], 80h	;@01F96
	sbb	si, -2	;@01F99
@@8:	pop	ax	;@01F9C
	ret	;@01F9D
endif
; READ_FIXDAT: (pass 1, NE output, from P1_FIXUPP_NE) the fix data of the FIXUP subrecord at SI,
; locat word in DX: skip the frame, read the target (explicit, or from the threads at 232h/236h)
; and its displacement (a doubleword in a 32-bit record; not kept). Base, pointer and location-5
; fixups add 1 to CX. An offset fixup to an external adds 1 to CX if the external is one of the
; nine names at 460h; otherwise it is recorded in the import reference pool (IR_SEGMENT =
; DATA_SEGMENT_ENTRY or LAST_LEDATA_SEGMENT OR 1, IR_SYMBOL); TABLE_OVERFLOW when the pool is full.
READ_FIXDAT:	push	bp	;@01F9E
	mov	bp, sp	;@01F9F
	sub	sp, 4	;@01FA1
	push	dx	;@01FA4
	xor	ax, ax	;@01FA5
	mov	word ptr [bp+RF_DISP_LOW], ax	;@01FA7
	mov	word ptr [bp+RF_DISP_HIGH], ax	;@01FAA
	lodsb	;@01FAD
	mov	ah, al	;@01FAE
	and	al, 0F0h	;@01FB0
	js	@@2	;@01FB2
	cmp	al, 30h	;@01FB4
	jae	@@1	;@01FB6
	cmp	byte ptr [si], 80h	;@01FB8
	sbb	si, -2	;@01FBB
	jmp	short @@2	;@01FBE
@@1:	ja	@@2	;@01FC0
	add	si, 2	;@01FC2
@@2:	test	ah, 8	;@01FC5
	jne	@@4	;@01FC8
	test	ah, 4	;@01FCA
	jne	@@8	;@01FCD
	and	ah, 3	;@01FCF
	cmp	ah, 3	;@01FD2
	je	@@6	;@01FD5
	sub	bx, bx	;@01FD7
	add	bl, byte ptr [si]	;@01FD9
	jge	@@3	;@01FDB
	inc	si	;@01FDD
	sub	bl, 80h	;@01FDE
	mov	bh, bl	;@01FE1
	mov	bl, byte ptr [si]	;@01FE3
@@3:	inc	si	;@01FE5
	mov	dx, word ptr [si]	;@01FE6
	mov	word ptr [bp+RF_DISP_LOW], dx	;@01FE8
	add	si, 2	;@01FEB
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@01FEE
	je	@@10	;@01FF3
	mov	dx, word ptr [si]	;@01FF5
	mov	word ptr [bp+RF_DISP_HIGH], dx	;@01FF7
	add	si, 2	;@01FFA
endif
	jmp	short @@10	;@01FFD
@@4:	test	ah, 4	;@01FFF
	jne	@@5	;@02002
	mov	dx, word ptr [si]	;@02004
	mov	word ptr [bp+RF_DISP_LOW], dx	;@02006
	add	si, 2	;@02009
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@0200C
	je	@@5	;@02011
	mov	dx, word ptr [si]	;@02013
	mov	word ptr [bp+RF_DISP_HIGH], dx	;@02015
	add	si, 2	;@02018
endif
@@5:	mov	bl, ah	;@0201B
	and	bx, 3	;@0201D
	mov	ah, byte ptr [bx+TARGET_THREAD_METHOD]	;@02020
	shl	bx, 1	;@02024
	mov	bx, word ptr [bx+TARGET_THREAD_INDEX]	;@02026
	jmp	short @@10	;@0202A
@@6:	mov	bx, word ptr [si]	;@0202C
	add	si, 4	;@0202E
	jmp	short @@10	;@02031
@@7:	mov	bx, word ptr [si]	;@02033
	add	si, 2	;@02035
	jmp	short @@10	;@02038
@@8:	and	ah, 3	;@0203A
	cmp	ah, 3	;@0203D
	je	@@7	;@02040
	sub	bx, bx	;@02042
	add	bl, byte ptr [si]	;@02044
	jge	@@9	;@02046
	inc	si	;@02048
	sub	bl, 80h	;@02049
	mov	bh, bl	;@0204C
	mov	bl, byte ptr [si]	;@0204E
@@9:	inc	si	;@02050
@@10:	pop	dx	;@02051
	push	dx	;@02052
	and	dh, 1Ch	;@02053
	cmp	dh, 4	;@02056
	je	@@12	;@02059
	cmp	dh, 8	;@0205B
	jne	@@11	;@0205E
	db	0E9h	;@02060
	dw	@@19-$-2		; jmp near ptr @@19: a near jump TASM's one pass would make short + nop
@@11:	cmp	dh, 0Ch	;@02063
	JFAR	je, jne, @@19	;@02066
	cmp	dh, 14h	;@02068
ifdef	IDE
	jne	@@21	;+1033
else
	je	@@19	;@0206B
endif
ifdef	IDE
	jmp	near ptr @@19	;+1035
else
	jmp	short @@20	;@0206D
endif
ifdef	IDE
@@21:	jmp	near ptr @@20	;+1038
endif
@@12:	cmp	ah, 2	;@0206F
	JFAR	jne, je, @@20	;@02072
	dec	bx	;@02074
	shl	bx, 1	;@02075
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@02077
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@0207B
	mov	bx, word ptr es:[bx]	;@0207F
	push	bx	;@02082
	and	bx, 3	;@02083
	shl	bx, 1	;@02086
	shl	bx, 1	;@02088
	shl	bx, 1	;@0208A
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@0208C
	pop	bx	;@02090
	push	ax	;@02091
	push	bx	;@02092
	push	si	;@02093
	mov	ax, word ptr es:[bx+SY_NAME]	;@02094
	mov	si, FP_NAME_ENTRIES	;@02098
	mov	bx, 9	;@0209B
@@13:	cmp	ax, word ptr [si]	;@0209E
	je	@@18	;@020A0
	add	si, 2	;@020A2
	dec	bx	;@020A5
	jne	@@13	;@020A6
@@14:	pop	si	;@020A8
	pop	bx	;@020A9
	pop	ax	;@020AA
	mov	ax, word ptr ds:[DATA_SEGMENT_ENTRY]	;@020AB
	cmp	ax, 0FFFFh	;@020AE
	jne	@@15	;@020B1
	mov	ax, word ptr ds:[LAST_LEDATA_SEGMENT]	;@020B3
	or	ax, 1	;@020B6
@@15:	push	bx	;@020B9
	mov	bx, word ptr ds:[IMPORT_REF_POOL_CURRENT]	;@020BA
	les	di, dword ptr [bx+PL_FREE]	;@020BE
	add	di, 4	;@020C1
	cmp	di, word ptr [bx]	;@020C4
	jbe	@@16	;@020C6
	call	POOL_ALLOC_CHAIN	;@020C8
	pop	bx	;@020CB
	jae	@@17	;@020CC
	call	TABLE_OVERFLOW	;@020CE
@@16:	xchg	word ptr [bx+PL_FREE], di	;@020D1
ifdef	IDE
	LOADSEG	es, <bx+4>	;+10B0
endif
	pop	bx	;@020D4
@@17:	mov	word ptr es:[di], ax	;@020D5
	mov	word ptr es:[di+IR_SYMBOL], bx	;@020D8
	jmp	short @@20	;@020DC
@@18:	inc	cx	;@020DE
	jmp	@@14	;@020DF
@@19:	inc	cx	;@020E1
@@20:	pop	dx	;@020E2
	mov	sp, bp	;@020E3
	pop	bp	;@020E5
	ret	;@020E6
; P1_FIXUPP_NE: pass 1, FIXUPP for new-EXE output (from P1_FIXUPP): THREAD subrecords go to
; the thread tables (TARGET_/FRAME_THREAD_METHOD/INDEX); each FIXUP subrecord goes to READ_FIXDAT,
; which counts its relocations in CX (times the LIDATA repeats, LIDATA_REPEAT_COUNT) and records
; offset fixups to externals in the import reference pool. The count is added to SG_FIXUP_COUNT of
; DATA_SEGMENT_ENTRY and to MODULE_RELOC_COUNT (not for the overlay class or @OVYDATA), or to
; CM_RELOC_COUNT of LAST_LEDATA_SEGMENT. The frame-thread method is decoded with shl, not shr
; (apparent bug, also in P2_FIXUPP): it is stored as 0 or 4 and an index is always read (formerly FIXUPP_THREADS).
ifdef	IDE
P1_FIXUPP_NE:
else
P1_FIXUPP_NE:	mov	ax, word ptr ds:[DATA_RECORD_32BIT]	;@020E7
	shl	ax, 1	;@020EA
	mov	word ptr ds:[DISP_EXTRA_BYTES], ax	;@020EC
endif
	xor	cx, cx	;@020EF
	jmp	@@8	;@020F1
@@1:	cbw	;@020F4
	mov	di, ax	;@020F5
	and	di, 3	;@020F7
	test	al, 40h	;@020FA
	jne	@@4	;@020FC
	shr	al, 1	;@020FE
	shr	al, 1	;@02100
	and	al, 3	;@02102
	mov	byte ptr [di+TARGET_THREAD_METHOD], al	;@02104
	shl	di, 1	;@02108
	cmp	al, 3	;@0210A
	je	@@3	;@0210C
	sub	bx, bx	;@0210E
	add	bl, byte ptr [si]	;@02110
	jge	@@2	;@02112
	inc	si	;@02114
	sub	bl, 80h	;@02115
	mov	bh, bl	;@02118
	mov	bl, byte ptr [si]	;@0211A
@@2:	inc	si	;@0211C
	mov	word ptr [di+TARGET_THREAD_INDEX], bx	;@0211D
	jmp	short @@8	;@02121
@@3:	mov	bx, word ptr [si]	;@02123
	add	si, 2	;@02125
	mov	word ptr [di+TARGET_THREAD_INDEX], bx	;@02128
	jmp	short @@8	;@0212C
@@4:	shl	al, 1	;@0212E
	shl	al, 1	;@02130
	and	al, 7	;@02132
	mov	byte ptr [di+FRAME_THREAD_METHOD], al	;@02134
	shl	di, 1	;@02138
	cmp	al, 3	;@0213A
	je	@@6	;@0213C
	sub	bx, bx	;@0213E
	add	bl, byte ptr [si]	;@02140
	jge	@@5	;@02142
	inc	si	;@02144
	sub	bl, 80h	;@02145
	mov	bh, bl	;@02148
	mov	bl, byte ptr [si]	;@0214A
@@5:	inc	si	;@0214C
	mov	word ptr [di+FRAME_THREAD_INDEX], bx	;@0214D
	jmp	short @@8	;@02151
@@6:	mov	bx, word ptr [si]	;@02153
	add	si, 2	;@02155
	mov	word ptr [di+FRAME_THREAD_INDEX], bx	;@02158
	jmp	short @@8	;@0215C
@@7:	lodsb	;@0215E
	test	al, 80h	;@0215F
	je	@@1	;@02161
	mov	ah, al	;@02163
	lodsb	;@02165
	mov	dx, ax	;@02166
	call	READ_FIXDAT	;@02168
	cmp	byte ptr ds:[DATA_RECORD_KIND], 1	;@0216B
	jne	@@8	;@02170
	mov	di, dx	;@02172
	and	di, 3Fh	;@02174
	call	LIDATA_REPEAT_COUNT	;@02177
	dec	ax	;@0217A
	add	cx, ax	;@0217B
ifndef	IDE
	jae	@@8	;@0217D
	jmp	RELOC_TABLE_OVERFLOW	;@0217F
endif
@@8:	cmp	si, word ptr ds:[RECORD_END]	;@02182
	jae	@@9	;@02186
	jmp	@@7	;@02188
@@9:	mov	bx, word ptr ds:[DATA_SEGMENT_ENTRY]	;@0218A
	cmp	bx, -1	;@0218E
	je	@@11	;@02191
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@02193
	add	word ptr es:[bx+SG_FIXUP_COUNT], cx	;@02197
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0219B
	mov	ax, word ptr es:[bx+SD_CLASS]	;@0219F
	cmp	ax, word ptr ds:[OVERLAY_CLASS_NAME]	;@021A3
	je	@@10	;@021A7
	cmp	ax, word ptr ds:[OVYDATA_NAME]	;@021A9
	je	@@10	;@021AD
	add	word ptr ds:[MODULE_RELOC_COUNT], cx	;@021AF
@@10:	jmp	SKIP_RECORD	;@021B3
@@11:	mov	bx, word ptr ds:[LAST_LEDATA_SEGMENT]	;@021B6
	cmp	bx, -1	;@021BA
	je	@@12	;@021BD
	LOADTAB	es, <COMMUNAL_LIST_SEG>	;@021BF
	add	word ptr es:[bx+CM_RELOC_COUNT], cx	;@021C3
@@12:	jmp	SKIP_RECORD	;@021C7
; P1_LEDATA: pass 1, LEDATA (A0h).
P1_LEDATA:	sub	bx, bx	;@021CA
	add	bl, byte ptr [si]	;@021CC
	jge	@@1	;@021CE
	inc	si	;@021D0
	sub	bl, 80h	;@021D1
	mov	bh, bl	;@021D4
	mov	bl, byte ptr [si]	;@021D6
@@1:	inc	si	;@021D8
	cmp	bx, 4000h	;@021D9
	jg	@@2	;@021DD
	dec	bx	;@021DF
	xchg	ax, bx	;@021E0
	mov	ah, 0Ah	;@021E1
	mul	ah	;@021E3
	xchg	ax, bx	;@021E5
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@021E6
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], bx	;@021EA
	mov	byte ptr ds:[DATA_RECORD_KIND], 0	;@021EE
	jmp	SKIP_RECORD	;@021F3
@@2:	call	FIND_EXTERNAL_LINK	;@021F6
	jb	@@4	;@021F9
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], 0FFFFh	;@021FB
@@3:	mov	word ptr ds:[LAST_LEDATA_SEGMENT], bx	;@02201
	mov	byte ptr ds:[DATA_RECORD_KIND], 0	;@02205
	jmp	SKIP_RECORD	;@0220A
@@4:	cmp	bx, -1	;@0220D
	je	@@5	;@02210
	mov	bx, 0FFFFh	;@02212
	jmp	@@3	;@02215
@@5:	call	BAD_OBJECT	;@02217
; P1_LIDATA: pass 1, LIDATA (A2h).
P1_LIDATA:	mov	byte ptr ds:[DATA_RECORD_KIND], 1	;@0221A
	sub	bx, bx	;@0221F
	add	bl, byte ptr [si]	;@02221
	jge	@@1	;@02223
	inc	si	;@02225
	sub	bl, 80h	;@02226
	mov	bh, bl	;@02229
	mov	bl, byte ptr [si]	;@0222B
@@1:	inc	si	;@0222D
	dec	bx	;@0222E
	xchg	ax, bx	;@0222F
	mov	ah, 0Ah	;@02230
	mul	ah	;@02232
	xchg	ax, bx	;@02234
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@02235
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], bx	;@02239
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0223D
	test	byte ptr es:[bx+SD_ACBP], 0E0h	;@02241
	je	@@4	;@02246
	mov	word ptr ds:[RECORD_DATA_SEGMENT], bx	;@02248
	lodsw	;@0224C
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@0224D
	je	@@2	;@02252
	lodsw	;@02254
endif
@@2:	mov	cx, word ptr ds:[RECORD_END]	;@02255
	sub	cx, si	;@02259
	mov	word ptr ds:[DATA_RECORD_LENGTH], cx	;@0225B
	push	ds	;@0225F
	pop	es	;@02260
	mov	di, RECORD_DATA_BUFFER	;@02261
	shr	cx, 1	;@02264
	rep movsw	;@02266
	rcl	cx, 1	;@02268
	rep movsb	;@0226A
@@3:	jmp	SKIP_RECORD	;@0226C
@@4:	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@0226F
	jmp	@@3	;@02274
; LIBRARY_HEADER: a library's header record (F0h, also A4h), both passes: keep the page size
; (record length + 3) and dictionary position in the FILE_ENTRY and LIBRARY_PAGE_SIZE/LIBRARY_DICT_POS,
; set INPUT_IS_LIBRARY and MODULE_ORIGIN (2 in LINK_PHASE 1 or 4, else 1), and unless NO_EXT_DICTIONARY
; (/e, or none usable) look for the extended dictionary (FIND_EXTENDED_DICTIONARY; returns without
; SKIP_RECORD when it succeeds, CF clear).
LIBRARY_HEADER:	mov	ax, word ptr ds:[RECORD_END]	;@02276
	sub	ax, si	;@02279
	add	ax, 4	;@0227B
	mov	di, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@0227E
	mov	word ptr [di+FL_PAGE_SIZE], ax	;@02282
	mov	word ptr ds:[LIBRARY_PAGE_SIZE], ax	;@02285
	lodsw	;@02288
	mov	word ptr ds:[LIBRARY_DICT_POS], ax	;@02289
	mov	word ptr [di+FL_DICT_POS], ax	;@0228C
	xchg	ax, dx	;@0228F
	lodsw	;@02290
	mov	word ptr ds:[LIBRARY_DICT_POS+2], ax	;@02291
	mov	word ptr [di+FL_DICT_POS+2], ax	;@02294
	xchg	ax, cx	;@02297
	mov	byte ptr ds:[INPUT_IS_LIBRARY], 1	;@02298
	mov	byte ptr ds:[MODULE_ORIGIN], 2	;@0229D
	cmp	byte ptr ds:[LINK_PHASE], 1	;@022A2
ifdef	IDE
	je	@@2	;+1290
else
	je	@@1	;@022A7
endif
	cmp	byte ptr ds:[LINK_PHASE], 4	;@022A9
ifdef	IDE
	je	@@2	;+1297
else
	je	@@1	;@022AE
endif
	dec	byte ptr ds:[MODULE_ORIGIN]	;@022B0
@@1:
ifndef	IDE
	cmp	byte ptr ds:[NO_EXT_DICTIONARY], 0	;@022B4
	jne	@@2	;@022B9
	call	FIND_EXTENDED_DICTIONARY	;@022BB
	jb	@@2	;@022BE
	ret	;@022C0
endif
@@2:	jmp	SKIP_RECORD	;@022C1
; P1_COMDEF_NAMES: (P1_COMDEF, AX 0; P1_LCOMDEF, AX 4) the communal names of a COMDEF or
; LCOMDEF record: a symbol for each (flag 8) and a COMMUNAL_REC per defining module; a name
; already communal with a typed (segment) kind given now as far/near, or the reverse, gives
; "%s conflicts with module %s" (WARNING) and that definition is dropped without an
; externals-table slot, so the module's later external indexes (FIXUPP, LINNUM, VIRDEF data)
; are off by one (a TLINK bug).
P1_COMDEF_NAMES:	push	bp	;@022C4
	mov	bp, sp	;@022C5
	sub	sp, 0Ah	;@022C7
	or	al, 8	;@022CA
	mov	byte ptr [bp+CC1_FLAGS], al	;@022CC
	jmp	short @@2	;@022CF
@@1:	mov	sp, bp	;@022D1
	pop	bp	;@022D3
	jmp SKIP_RECORD	;@022D4
@@2:	cmp	si, word ptr ds:[RECORD_END]	;@022D7
	jae	@@1	;@022DB
	test	byte ptr [bp+CC1_FLAGS], 4	;@022DD
	je	@@3	;@022E1
	call	QUALIFY_LOCAL_NAME	;@022E3
@@3:	mov	ah, 0	;@022E6
	call HASH_NAME_DS	;@022E8
	push	bx	;@022EB
	cmp	byte ptr [si], 80h	;@022EC
	sbb	si, -2	;@022EF
	lodsb	;@022F2
	mov	ah, 0	;@022F3
	cmp	al, 60h	;@022F5
	ja	@@4	;@022F7
	dec	ax	;@022F9
	nop	;@022FA
	mov	ah, 0Ah	;@022FB
	mul	ah	;@022FD
	nop	;@022FF
	add	ax, word ptr ds:[MODULE_SEGMENT_BASE]	;@02300
	jmp	short @@5	;@02304
@@4:	sub	ax, 63h	;@02306
@@5:	mov	word ptr [bp+CC1_KIND], ax	;@02309
	push	bx	;@0230C
	xor	ax, ax	;@0230D
	mov	dx, ax	;@0230F
	lodsb	;@02311
	mov	bx, ax	;@02312
	cmp	bl, 81h	;@02314
	jb	@@8	;@02317
	lodsw	;@02319
	cmp	bl, 81h	;@0231A
	je	@@8	;@0231D
	xchg	ax, dx	;@0231F
	cmp	bl, 84h	;@02320
	jne	@@6	;@02323
	lodsb	;@02325
	jmp	short @@7	;@02326
@@6:	lodsw	;@02328
@@7:	xchg	ax, dx	;@02329
@@8:	pop	bx	;@0232A
	cmp	word ptr [bp+CC1_KIND], -2	;@0232B
	jne	@@12	;@0232F
	push	dx	;@02331
	push	ax	;@02332
	push	bx	;@02333
	xor	ax, ax	;@02334
	mov	dx, ax	;@02336
	lodsb	;@02338
	mov	bx, ax	;@02339
	cmp	bl, 81h	;@0233B
	jb	@@11	;@0233E
	lodsw	;@02340
	cmp	bl, 81h	;@02341
	je	@@11	;@02344
	xchg	ax, dx	;@02346
	cmp	bl, 84h	;@02347
	jne	@@9	;@0234A
	lodsb	;@0234C
	jmp	short @@10	;@0234D
@@9:	lodsw	;@0234F
@@10:	xchg	ax, dx	;@02350
@@11:	pop	bx	;@02351
	pop	bx	;@02352
	pop	cx	;@02353
	call	far ptr F_LXMUL@	;@02354
@@12:	mov	word ptr [bp+CC1_SIZE_LOW], ax	;@02359
	mov	word ptr [bp+CC1_SIZE_HIGH], dx	;@0235C
	pop	bx	;@0235F
	cmp	word ptr es:[bx], -1	;@02360
	je	@@13	;@02364
	jmp	@@21	;@02366
@@13:	call	ALLOC_SYMBOL	;@02369
	mov	word ptr es:[di+SY_NAME], bx	;@0236C
@@14:	mov	word ptr ds:[LAST_SYMBOL], di	;@02370
	mov	ax, word ptr [bp+CC1_KIND]	;@02374
	mov	word ptr es:[di], ax	;@02377
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@0237A
	mov	word ptr es:[di+SY_MODULE], ax	;@0237D
	mov	al, byte ptr [bp+CC1_FLAGS]	;@02381
	mov	byte ptr es:[di+SY_FLAGS], al	;@02384
@@15:	push	di	;@02388
	push	word ptr es:[di+SY_COMMUNAL_LIST]	;@02389
	les	di, dword ptr ds:[COMMUNAL_LIST_END]	;@0238D
	add	di, 0Ch	;@02391
	cmp	di, word ptr ds:[COMMUNAL_LIST_LIMIT]	;@02394
	jbe	@@16	;@02398
	mov	di, 0Ch	;@0239A
	push	di	;@0239D
	mov	di, COMMUNAL_LIST_LIMIT	;@0239E
	call	POOL_ALLOC	;@023A1
	jae	@@17	;@023A4
	call	TABLE_OVERFLOW	;@023A6
@@16:	xchg	word ptr ds:[COMMUNAL_LIST_END], di	;@023A9
ifdef	IDE
	LOADTAB	es, <COMMUNAL_LIST_SEG>	;+1389
endif
@@17:	push	di	;@023AD
	xor	ax, ax	;@023AE
	mov	cx, 0Ch	;@023B0
	cld	;@023B3
	rep stosb	;@023B4
	pop	di	;@023B6
	pop	word ptr es:[di]	;@023B7
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@023BA
	mov	word ptr es:[di+CM_MODULE], ax	;@023BD
	mov	ax, word ptr [bp+CC1_SIZE_LOW]	;@023C1
	mov	word ptr es:[di+CM_SIZE], ax	;@023C4
	mov	ax, word ptr [bp+CC1_SIZE_HIGH]	;@023C8
	mov	word ptr es:[di+CM_SIZE+2], ax	;@023CB
	mov	ax, word ptr [bp+CC1_KIND]	;@023CF
	mov	word ptr es:[di+CM_SEGMENT], ax	;@023D2
	mov	ax, di	;@023D6
	pop	di	;@023D8
	push	di	;@023D9
	and	di, 3	;@023DA
	shl	di, 1	;@023DD
	shl	di, 1	;@023DF
	shl	di, 1	;@023E1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@023E3
	pop	di	;@023E7
	xchg	word ptr es:[di+SY_COMMUNAL_LIST], ax	;@023E8
	cmp	ax, 0FFFFh	;@023EC
	jne	@@18	;@023EF
	push	bx	;@023F1
	and	bx, 3	;@023F2
	shl	bx, 1	;@023F5
	shl	bx, 1	;@023F7
	shl	bx, 1	;@023F9
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@023FB
	pop	bx	;@023FF
	mov	word ptr es:[bx], di	;@02400
@@18:	mov	ax, di	;@02403
	les	di, dword ptr ds:[EXTERN_TABLE_END]	;@02405
	add	di, 2	;@02409
	cmp	di, word ptr ds:[EXTERN_TABLE_LIMIT]	;@0240C
	jbe	@@19	;@02410
	mov	di, 2	;@02412
	push	di	;@02415
	mov	di, EXTERN_TABLE_LIMIT	;@02416
	call	POOL_ALLOC	;@02419
	jae	@@20	;@0241C
	call	TABLE_OVERFLOW	;@0241E
@@19:	xchg	word ptr ds:[EXTERN_TABLE_END], di	;@02421
ifdef	IDE
	LOADTAB	es, <EXTERN_TABLE_SEG>	;+1419
endif
@@20:	mov	word ptr ds:[EXTERN_LIST_TAIL], di	;@02425
	mov	word ptr es:[di], ax	;@02429
	mov	word ptr ds:[LAST_EXTERN_NAME], bx	;@0242C
	jmp	@@2	;@02430
@@21:	mov	di, word ptr es:[bx]	;@02433
	push	di	;@02436
	and	di, 3	;@02437
	shl	di, 1	;@0243A
	shl	di, 1	;@0243C
	shl	di, 1	;@0243E
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@02440
	pop	di	;@02444
	test	byte ptr es:[di+SY_FLAGS], 18h	;@02445
	je	@@18	;@0244A
	test	byte ptr es:[di+SY_FLAGS], 8	;@0244C
	jne	@@22	;@02451
	jmp	@@14	;@02453
@@22:	cmp	word ptr [bp+CC1_KIND], -2	;@02456
	jb	@@23	;@0245A
	cmp	word ptr es:[di], -2	;@0245C
	jb	@@24	;@02460
	jmp	@@15	;@02462
@@23:	cmp	word ptr es:[di], -2	;@02465
	jae	@@24	;@02469
	jmp	@@15	;@0246B
@@24:	push	si	;@0246E
	push	di	;@0246F
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@02470
	mov	di, word ptr es:[di+SY_COMMUNAL_LIST]	;@02476
	LOADTAB	es, <COMMUNAL_LIST_SEG>	;@0247A
	push	word ptr es:[di+CM_MODULE]	;@0247E
	mov	si, bx	;@02482
	mov	di, MESSAGE_NAME_1	;@02484
	call COPY_NAME	;@02487
	pop	si	;@0248A
	push	si	;@0248B
	and	si, 3	;@0248C
	shl	si, 1	;@0248F
	shl	si, 1	;@02491
	shl	si, 1	;@02493
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@02495
	pop	si	;@02499
	mov	si, word ptr es:[si]	;@0249A
	mov	di, MESSAGE_NAME_2	;@0249D
	call COPY_NAME	;@024A0
	mov	ds, word ptr TABLES_SEGMENT	;@024A3
	push	ds	;@024A8
	mov	ax, MESSAGE_NAME_2	;@024A9
	push	ax	;@024AC
	push	ds	;@024AD
	mov	ax, MESSAGE_NAME_1	;@024AE
	push	ax	;@024B1
	mov	cx, 8	;@024B2
	push	cx	;@024B5
	mov	ax, M_CONFLICTS_WITH_MODULE	;@024B6
	push	ax	;@024B9
	call WARNING	;@024BA
	pop	di	;@024BD
	pop	si	;@024BE
	jmp	@@2	;@024BF
; P1_COMDEF: pass 1, COMDEF (B0h): communal names.
P1_COMDEF:	sub	ax, ax	;@024C2
	jmp	P1_COMDEF_NAMES	;@024C4
; P1_LCOMDEF: pass 1, LCOMDEF (B8h).
P1_LCOMDEF:	mov	ax, 4	;@024C7
	jmp	P1_COMDEF_NAMES	;@024CA
ifndef	IDE
	db	0, 0, 0
endif
FORMAT_16	db	'%s:%x', 0
FORMAT_32	db	'%s:%x%x', 0
; P2_NEW_MODULE: (P2_THEADR, debug information only) count the module (DEBUG_MODULES_COUNT) and
; start its debug record at 2A0h: its name number (the THEADR name, also kept in MODULE_NAME_ENTRY;
; for an object-file module the object file's name without path and its last 4 characters, the
; extension, upper-cased), source file and correlation counts and indexes, flags; then reset the
; per-module debug counters.
P2_NEW_MODULE:	push	bp	;@024DE
	mov	bp, sp	;@024DF
	sub	sp, 82h	;@024E1
	inc	word ptr ds:[DEBUG_MODULES_COUNT]	;@024E5
	push	ds	;@024E9
	pop	es	;@024EA
	mov	di, DEBUG_MOD_SYMBOL_INDEX-4	;@024EB
	mov	cx, 10h	;@024EE
	xor	ax, ax	;@024F1
	rep stosb	;@024F3
	mov	si, word ptr ds:[MODULE_NAME]	;@024F5
	push	si	;@024F9
	and	si, 3	;@024FA
	shl	si, 1	;@024FD
	shl	si, 1	;@024FF
	shl	si, 1	;@02501
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@02503
	pop	si	;@02507
	add	si, 2	;@02508
	xor	ax, ax	;@0250B
	call	NAME_LOOKUP_COPY	;@0250D
	mov	word ptr ds:[MODULE_NAME_ENTRY], ax	;@02510
	cmp	byte ptr ds:[MODULE_ORIGIN], 1	;@02513
	jae	@@5	;@02518
	push	ds	;@0251A
	pop	es	;@0251B
	mov	di, INPUT_FILE_NAME	;@0251C
	mov	si, di	;@0251F
	xor	al, al	;@02521
	mov	cx, 0FFFFh	;@02523
	repne scasb	;@02526
	sub	di, 5	;@02528
	xor	cx, cx	;@0252B
@@1:	cmp	si, di	;@0252D
	je	@@2	;@0252F
	mov	al, byte ptr es:[di-1]	;@02531
	cmp	al, 5Ch	;@02535
	je	@@2	;@02537
	cmp	al, 3Ah	;@02539
	je	@@2	;@0253B
	cmp	al, 2Fh	;@0253D
	je	@@2	;@0253F
	dec	di	;@02541
	inc	cx	;@02542
	jmp	@@1	;@02543
@@2:	mov	si, di	;@02545
	mov	ax, es	;@02547
	mov	ds, ax	;@02549
	mov	ax, ss	;@0254B
	mov	es, ax	;@0254D
	lea	di, [bp+PNM_FILE_NAME]	;@0254F
	push	es	;@02553
	push	di	;@02554
	mov	al, cl	;@02555
	stosb	;@02557
@@3:	lodsb	;@02558
	cmp	al, 61h	;@02559
	jb	@@4	;@0255B
	cmp	al, 7Ah	;@0255D
	ja	@@4	;@0255F
	sub	al, 20h	;@02561
@@4:	stosb	;@02563
	dec	cl	;@02564
	jne	@@3	;@02566
	pop	si	;@02568
	pop	es	;@02569
	mov	ds, word ptr TABLES_SEGMENT	;@0256A
	xor	ax, ax	;@0256F
	call	NAME_LOOKUP_COPY	;@02571
@@5:	mov	di, DEBUG_MOD_SYMBOL_INDEX-4	;@02574
	mov	word ptr [di], ax	;@02577
	mov	si, MODULE_NAME	;@02579
	xor	ax, ax	;@0257C
	mov	bx, ax	;@0257E
	mov	cx, ax	;@02580
	mov	dx, ax	;@02582
	mov	word ptr [bp+PNM_MODULE_FLAGS], ax	;@02584
	cmp	byte ptr [si+MD_DEBUG_KIND], 0	;@02587
	je	@@8	;@0258B
	mov	ax, word ptr [si+MD_SOURCE_FILES]	;@0258D
	and	ax, ax	;@02590
	je	@@6	;@02592
	mov	bx, word ptr ds:[DEBUG_SOURCE_FILES_COUNT]	;@02594
	inc	bx	;@02598
@@6:	mov	cx, word ptr [si+MD_CORRELATIONS]	;@02599
	jcxz	@@7	;@0259C
	mov	dx, word ptr ds:[DEBUG_CORRELATIONS_COUNT]	;@0259E
	inc	dx	;@025A2
@@7:	push	ax	;@025A3
	mov	ax, word ptr [si+MD_COMPILER_FLAGS]	;@025A4
	mov	word ptr [bp+PNM_MODULE_FLAGS], ax	;@025A7
	pop	ax	;@025AA
	and	word ptr [bp+PNM_MODULE_FLAGS], 0FF7Fh	;@025AB
@@8:	mov	word ptr [di+DM_SOURCE_COUNT], ax	;@025B0
	mov	word ptr [di+DM_SOURCE_INDEX], bx	;@025B3
	mov	word ptr [di+DM_CORREL_COUNT], cx	;@025B6
	mov	word ptr [di+DM_CORREL_INDEX], dx	;@025B9
	mov	ax, word ptr [bp+PNM_MODULE_FLAGS]	;@025BC
	mov	word ptr [di+DM_FLAGS], ax	;@025BF
	mov	ax, word ptr ds:[DEBUG_CLASSES_COUNT]	;@025C2
	inc	ax	;@025C5
	mov	word ptr ds:[DEBUG_MODEXT_RECORD+4], ax	;@025C6
	mov	ax, word ptr ds:[DEBUG_OVERLOADS_COUNT]	;@025C9
	inc	ax	;@025CC
	mov	word ptr ds:[DEBUG_MODEXT_RECORD], ax	;@025CD
	mov	ax, word ptr ds:[DEBUG_MEMBERS_COUNT]	;@025D0
	inc	ax	;@025D3
	mov	word ptr ds:[MEMBER_LIST_INDEX], ax	;@025D4
	mov	ax, word ptr ds:[DEBUG_SOURCE_FILES_COUNT]	;@025D7
	mov	word ptr ds:[MODULE_SOURCE_BASE], ax	;@025DA
	xor	ax, ax	;@025DD
	mov	word ptr ds:[CORRELATION_FILL], ax	;@025DF
	mov	word ptr ds:[CORRELATION_COUNT], ax	;@025E2
	mov	word ptr ds:[CORRELATION_INDEX_FILL], ax	;@025E5
	mov	word ptr ds:[LOCAL_SYMBOLS_FILL], ax	;@025E8
	mov	word ptr ds:[LOCAL_SYMBOL_COUNT], ax	;@025EB
	mov	word ptr ds:[LOCAL_LIST_FILL], ax	;@025EE
	mov	word ptr ds:[SCOPE_STACK_TOP], ax	;@025F1
	mov	word ptr ds:[DEBUG_SCOPE_DEPTH], ax	;@025F4
	mov	word ptr ds:[MODULE_FIRST_SYMBOL], ax	;@025F7
	dec	ax	;@025FA
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], ax	;@025FB
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], ax	;@025FE
	mov	word ptr ds:[CURRENT_SOURCE_FILE], ax	;@02601
	mov	sp, bp	;@02604
	pop	bp	;@02606
	ret	;@02607
; P2_THEADR: pass 2, THEADR (80h): take the next module entry (CURRENT_MODULE, kept in PASS2_MODULE;
; CURRENT_MODULE steps past it). A module not linked (MD_LINK_ORDER < 2) is skipped up to its MODEND
; (8Ah, MODEND_NEXT_MODULE); a linked one is copied to the record at 528h and, with debug information,
; P2_NEW_MODULE. Ignored inside a module (MODULE_NESTING nonzero).
P2_THEADR:
ifdef	IDE
	OUTCALL	NO_ACTION	;+161E
endif
	cmp	byte ptr ds:[MODULE_NESTING], 0	;@02608
	je	@@1	;@0260D
	mov	si, word ptr ds:[RECORD_END]	;@0260F
	jmp	SKIP_RECORD	;@02613
@@1:	dec	byte ptr ds:[MODULE_NESTING]	;@02616
	mov	si, word ptr ds:[CURRENT_MODULE]	;@0261A
	mov	word ptr ds:[PASS2_MODULE], si	;@0261E
	push	si	;@02622
	and	si, 3	;@02623
	shl	si, 1	;@02626
	shl	si, 1	;@02628
	shl	si, 1	;@0262A
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@0262C
	pop	si	;@02630
	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;@02631
	mov	bh, 0	;@02635
	mov	cx, word ptr cs:BUILTIN_NAMES[bx]	;@02637
	mov	ax, 38h	;@0263C
	sub	ax, cx	;@0263F
	add	word ptr ds:[CURRENT_MODULE], cx	;@02641
	cmp	word ptr es:[si+MD_LINK_ORDER], 2	;@02645
	jb	@@3	;@0264A
	mov	di, MODULE_NAME	;@0264C
	push	es	;@0264F
	push	ds	;@02650
	pop	es	;@02651
	pop	ds	;@02652
	shr	cx, 1	;@02653
	rep movsw	;@02655
	rcl	cx, 1	;@02657
	rep movsb	;@02659
	xchg	ax, cx	;@0265B
	rep stosb	;@0265C
	push	es	;@0265E
	push	ds	;@0265F
	pop	es	;@02660
	pop	ds	;@02661
	mov	al, byte ptr ds:[MODULE_NEW_OMF_FLAG]	;@02662
	mov	byte ptr ds:[MODULE_COMENT_FLAGS], al	;@02665
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@02668
	je	@@2	;@0266D
	push	word ptr ds:[CASE_SENSITIVE]	;@0266F
	mov	byte ptr ds:[CASE_SENSITIVE], 0	;@02673
	call	P2_NEW_MODULE	;@02678
	pop	ax	;@0267B
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@0267C
@@2:	jmp	SKIP_RECORD	;@0267F
@@3:	mov	si, word ptr ds:[RECORD_END]	;@02682
	inc	si	;@02686
@@4:	mov	cx, word ptr ds:[INPUT_BUFFER_END]	;@02687
	sub	cx, si	;@0268B
	cmp	cx, 3	;@0268D
	jae	@@5	;@02690
	call	REFILL_INPUT	;@02692
	jmp	@@4	;@02695
@@5:	mov	bl, byte ptr [si]	;@02697
	inc	si	;@02699
	lodsw	;@0269A
@@6:	mov	cx, word ptr ds:[INPUT_BUFFER_END]	;@0269B
	sub	cx, si	;@0269F
	cmp	cx, ax	;@026A1
	jae	@@7	;@026A3
	call	REFILL_INPUT	;@026A5
	jmp	@@6	;@026A8
@@7:	mov	di, si	;@026AA
	add	di, ax	;@026AC
	dec	di	;@026AE
	mov	word ptr ds:[RECORD_END], di	;@026AF
	cmp	bl, 8Ah	;@026B3
	jne	@@3	;@026B6
	jmp	MODEND_NEXT_MODULE	;@026B8
; LOOKUP_NAME_SKIP: look up the counted name at DS:SI (NAME_LOOKUP_COPY, AL: upper-case flag)
; and step SI past it; returns its debug name number in AX (and BX), a new name being added to the
; debug name table with the next number.
LOOKUP_NAME_SKIP:	push	di	;@026BB
	push	ds	;@026BC
	pop	es	;@026BD
	push	si	;@026BE
	call	NAME_LOOKUP_COPY	;@026BF
	pop	si	;@026C2
	mov	bx, ax	;@026C3
	lodsb	;@026C5
	cbw	;@026C6
	add	si, ax	;@026C7
	mov	ax, bx	;@026C9
	pop	di	;@026CB
	ret	;@026CC
; LOOKUP_NAME: hash the name at SI (HASH_NAME_DS) and return in AX the debug symbol number
; (SY_DEBUG_NUMBER) of its symbol, 0 when the name has no symbol.
LOOKUP_NAME:	mov	ah, 0	;@026CD
	call	HASH_NAME_DS	;@026CF
	cmp	word ptr es:[bx], -1	;@026D2
	je	@@1	;@026D6
	push	bx	;@026D8
	and	bx, 3	;@026D9
	shl	bx, 1	;@026DC
	shl	bx, 1	;@026DE
	shl	bx, 1	;@026E0
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@026E2
	pop	bx	;@026E6
	mov	bx, word ptr es:[bx]	;@026E7
	push	bx	;@026EA
	and	bx, 3	;@026EB
	shl	bx, 1	;@026EE
	shl	bx, 1	;@026F0
	shl	bx, 1	;@026F2
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@026F4
	pop	bx	;@026F8
	mov	ax, word ptr es:[bx+SY_DEBUG_NUMBER]	;@026F9
	ret	;@026FD
@@1:	xor	ax, ax	;@026FE
	ret	;@02700
; P2_COMENT_E2: pass 2, Borland COMENT class E2h (debug information).
P2_COMENT_E2:	xor	dx, dx	;@02701
; P2_E2_NEXT: the loop over the member entries of an E2h (DX 0) or E4h (DX 1) record: each
; becomes a 5-byte entry at 290h (info, name number, type) written with WRITE_AT and counted in
; DEBUG_MEMBERS_COUNT. Info 40h/C0h (list start/end) carries two raw words. Otherwise the type is a
; type index (E2h; for info 60h the debug symbol number of the named symbol, LOOKUP_NAME) or a word
; (E4h); a type of 18h or more gets MODULE_TYPE_BASE added.
P2_E2_NEXT:	jmp	short @@6	;@02703
@@1:	inc	word ptr ds:[DEBUG_MEMBERS_COUNT]	;@02705
	mov	di, DEBUG_RECORD	;@02709
	lodsb	;@0270C
	mov	byte ptr [di], al	;@0270D
	cmp	al, 40h	;@0270F
	je	@@7	;@02711
	cmp	al, 0C0h	;@02713
	je	@@7	;@02715
	push	si	;@02717
	lodsb	;@02718
	cbw	;@02719
	and	ax, ax	;@0271A
	je	@@2	;@0271C
	dec	si	;@0271E
	push	dx	;@0271F
	xor	ax, ax	;@02720
	call	LOOKUP_NAME_SKIP	;@02722
	pop	dx	;@02725
@@2:	pop	bx	;@02726
	mov	word ptr [di+DEM_NAME], ax	;@02727
	and	dx, dx	;@0272A
	jne	@@8	;@0272C
	cmp	byte ptr [di], 60h	;@0272E
	je	@@9	;@02731
	sub	bx, bx	;@02733
	add	bl, byte ptr [si]	;@02735
	jge	@@3	;@02737
	inc	si	;@02739
	sub	bl, 80h	;@0273A
	mov	bh, bl	;@0273D
	mov	bl, byte ptr [si]	;@0273F
@@3:	inc	si	;@02741
	cmp	bx, 18h	;@02742
	jb	@@4	;@02745
	add	bx, word ptr ds:[MODULE_TYPE_BASE]	;@02747
@@4:	mov	word ptr [di+DEM_TYPE], bx	;@0274B
@@5:	push	dx	;@0274E
	push	si	;@0274F
	mov	si, di	;@02750
	mov	cx, 5	;@02752
	mov	bp, OVERLAY_INT_INSTRUCTION+2	;@02755
	mov	bx, DEBUG_TYPES_POS_HIGH+2	;@02758
	call	WRITE_AT	;@0275B
	pop	si	;@0275E
	pop	dx	;@0275F
@@6:	cmp	si, word ptr ds:[RECORD_END]	;@02760
	jb	@@1	;@02764
	ret	;@02766
@@7:	lodsw	;@02767
	mov	word ptr [di+DEM_NAME], ax	;@02768
	lodsw	;@0276B
	mov	word ptr [di+DEM_TYPE], ax	;@0276C
	jmp	@@5	;@0276F
@@8:	lodsw	;@02771
	mov	bx, ax	;@02772
	jmp	@@4	;@02774
@@9:	push	si	;@02776
	push	di	;@02777
	push	dx	;@02778
	mov	si, bx	;@02779
	call	LOOKUP_NAME	;@0277B
	mov	bx, ax	;@0277E
	pop	dx	;@02780
	pop	di	;@02781
	pop	si	;@02782
	cmp	byte ptr [si], 80h	;@02783
	sbb	si, -2	;@02786
	jmp	@@4	;@02789
; P2_COMENT_E4: pass 2, Borland COMENT class E4h (debug information).
P2_COMENT_E4:	mov	dx, 1	;@0278B
	jmp	P2_E2_NEXT	;@0278E

; the kinds of type in a COMENT E3h record: (kind, handler) for 20 kinds, then the handler for any other
P2_TYPE_HANDLERS	db	23h	;@02791
	dw	E3_TYPE_23
	db	1Eh
	dw	E3_TYPE_1E_1F
	db	1Fh
	dw	E3_TYPE_1E_1F
	db	15h
	dw	E3_TYPE_INDEXED
	db	16h
	dw	E3_TYPE_INDEXED
	db	1Ah
	dw	E3_TYPE_1A
	db	22h
	dw	E3_TYPE_22
	db	24h
	dw	E3_TYPE_24
	db	2Eh
	dw	E3_TYPE_2E
	db	34h
	dw	E3_TYPE_INDEXED
	db	35h
	dw	E3_TYPE_INDEXED
	db	2Dh
	dw	E3_TYPE_2D
	db	33h
	dw	E3_TYPE_33
	db	20h
	dw	E3_TYPE_20_21
	db	21h
	dw	E3_TYPE_20_21
	db	17h
	dw	E3_TYPE_INDEXED
	db	30h
	dw	E3_TYPE_30
	db	18h
	dw	E3_TYPE_INDEXED
	db	19h
	dw	E3_TYPE_INDEXED
	db	1Bh
	dw	E3_TYPE_1B
	dw	E3_WRITE_ENTRY
; P2_COMENT_E3: pass 2, Borland COMENT class E3h (debug information).
P2_COMENT_E3:	mov	di, DEBUG_RECORD	;@027CF
	xor	ax, ax	;@027D2
	push	ds	;@027D4
	pop	es	;@027D5
	mov	cx, 4	;@027D6
	rep stosw	;@027D9
	sub	bx, bx	;@027DB
	add	bl, byte ptr [si]	;@027DD
	jge	@@1	;@027DF
	inc	si	;@027E1
	sub	bl, 80h	;@027E2
	mov	bh, bl	;@027E5
	mov	bl, byte ptr [si]	;@027E7
@@1:	inc	si	;@027E9
	push	bx	;@027EA
	lodsb	;@027EB
	cbw	;@027EC
	and	ax, ax	;@027ED
	je	@@2	;@027EF
	dec	si	;@027F1
	xor	ax, ax	;@027F2
	call	LOOKUP_NAME_SKIP	;@027F4
@@2:	mov	bx, DEBUG_RECORD	;@027F7
	mov	word ptr [bx+DET_NAME], ax	;@027FA
	lodsw	;@027FD
	mov	word ptr [bx+DET_SIZE], ax	;@027FE
	lodsb	;@02801
	mov	byte ptr [bx], al	;@02802
	mov	di, offset P2_TYPE_HANDLERS	;@02804
	push	cs	;@02807
	pop	es	;@02808
	mov	cx, 14h	;@02809
@@3:	scasb	;@0280C
	je	@@4	;@0280D
	scasw	;@0280F
	loop	@@3	;@02810
@@4:	push	word ptr es:[di]	;@02812
	push	ds	;@02815
	pop	es	;@02816
	lea	di, [bx+DET_DATA]	;@02817
	mov	cx, 8	;@0281A
	mov	dx, word ptr ds:[MODULE_TYPE_BASE]	;@0281D
	ret	;@02821
; E3_TYPE_xx: the handlers of P2_TYPE_HANDLERS, one per kind of type in a COMENT E3h record.
; Each turns the record into the linker's 16-byte (CX = 10h) or 8-byte type entry at 290h;
; type indices below 18h are predefined, larger ones are moved by the module's base (DX).
; E3_TYPE_20_21: kinds 20h and 21h.
E3_TYPE_20_21:	movsw	;@02822
	mov	cx, 10h	;@02823
	jmp	short E3_TYPE_LIST	;@02826
; E3_TYPE_1B: kind 1Bh, a word and one type index.
E3_TYPE_1B:	movsw	;@02828
	mov	cx, 10h	;@02829
	sub	bx, bx	;@0282C
	add	bl, byte ptr [si]	;@0282E
	jge	@@1	;@02830
	inc	si	;@02832
	sub	bl, 80h	;@02833
	mov	bh, bl	;@02836
	mov	bl, byte ptr [si]	;@02838
@@1:	inc	si	;@0283A
	mov	word ptr [di], bx	;@0283B
	cmp	bx, 18h	;@0283D
	jb	E3_WRITE_ENTRY	;@02840
	add	word ptr [di], dx	;@02842
	jmp	short E3_WRITE_ENTRY	;@02844
; E3_TYPE_1E_1F: kinds 1Eh and 1Fh.
E3_TYPE_1E_1F:	inc	di	;@02846
; E3_TYPE_LIST: store the current member list (39Dh) and start a new one.
E3_TYPE_LIST:	mov	ax, word ptr ds:[MEMBER_LIST_INDEX]	;@02847
	stosw	;@0284A
	jmp	short E3_NEW_LIST	;@0284B
; E3_TYPE_1A: kind 1Ah, one type index.
E3_TYPE_1A:	sub	bx, bx	;@0284D
	add	bl, byte ptr [si]	;@0284F
	jge	@@1	;@02851
	inc	si	;@02853
	sub	bl, 80h	;@02854
	mov	bh, bl	;@02857
	mov	bl, byte ptr [si]	;@02859
@@1:	inc	si	;@0285B
	mov	word ptr [di+DET_INDEX-DET_DATA], bx	;@0285C
	cmp	bx, 18h	;@0285F
	jb	E3_WRITE_ENTRY	;@02862
	add	word ptr [di+DET_INDEX-DET_DATA], dx	;@02864
	jmp	short E3_WRITE_ENTRY	;@02867
; E3_TYPE_23: kind 23h.
E3_TYPE_23:	sub	bx, bx	;@02869
	add	bl, byte ptr [si]	;@0286B
	jge	@@1	;@0286D
	inc	si	;@0286F
	sub	bl, 80h	;@02870
	mov	bh, bl	;@02873
	mov	bl, byte ptr [si]	;@02875
@@1:	inc	si	;@02877
	push	bx	;@02878
	lodsw	;@02879
	ror	ah, 1	;@0287A
	and	ah, 80h	;@0287C
	or	al, ah	;@0287F
	stosb	;@02881
	jmp	short E3_STORE_INDEX	;@02882
; E3_TYPE_INDEXED: kinds 15h-19h, 34h and 35h: a type index and one byte.
E3_TYPE_INDEXED:	sub	bx, bx	;@02884
	add	bl, byte ptr [si]	;@02886
	jge	@@1	;@02888
	inc	si	;@0288A
	sub	bl, 80h	;@0288B
	mov	bh, bl	;@0288E
	mov	bl, byte ptr [si]	;@02890
@@1:	inc	si	;@02892
	push	bx	;@02893
	movsb	;@02894
; E3_STORE_INDEX: store the type index on the stack, moved by the module's base if not
; predefined, and write the entry.
E3_STORE_INDEX:	pop	ax	;@02895
	stosw	;@02896
	cmp	ax, 18h	;@02897
	jb	E3_WRITE_ENTRY	;@0289A
	add	word ptr [di-2], dx	;@0289C
	jmp	short E3_WRITE_ENTRY	;@0289F
; E3_TYPE_24: kind 24h, one byte.
E3_TYPE_24:	movsb	;@028A1
	jmp	short E3_WRITE_ENTRY	;@028A2
; E3_TYPE_22: kind 22h.
E3_TYPE_22:	cmp	byte ptr [si], 80h	;@028A4
	sbb	si, -2	;@028A7
	mov	cx, 10h	;@028AA
	add	di, 3	;@028AD
	movsw	;@028B0
	movsw	;@028B1
	mov	ax, word ptr ds:[MEMBER_LIST_INDEX]	;@028B2
	stosw	;@028B5
; E3_NEW_LIST: the next member list starts after the last one written (4E4h).
E3_NEW_LIST:	mov	ax, word ptr ds:[DEBUG_MEMBERS_COUNT]	;@028B6
	inc	ax	;@028B9
	mov	word ptr ds:[MEMBER_LIST_INDEX], ax	;@028BA
; E3_WRITE_ENTRY: write the entry at 290h (CX bytes) as type number AX (popped) of the
; output's type table, and count its size in units of 8 bytes (4E2h).
E3_WRITE_ENTRY:	pop	ax	;@028BD
; E3_WRITE_AX: as E3_WRITE_ENTRY, with the type number already in AX.
E3_WRITE_AX:	sub	ax, 18h	;@028BE
	mov	di, cx	;@028C1
	push	cx	;@028C3
	mov	cl, 3	;@028C4
	shl	ax, cl	;@028C6
	shr	di, cl	;@028C8
	add	word ptr ds:[DEBUG_TYPES_COUNT], di	;@028CA
	pop	cx	;@028CE
	push	si	;@028CF
	mov	si, DEBUG_RECORD	;@028D0
	mov	dx, word ptr ds:[DEBUG_TYPES_POS_HIGH]	;@028D3
	add	ax, word ptr ds:[DEBUG_TYPES_POS]	;@028D7
	adc	dx, 0	;@028DB
	mov	bx, OVERLAY_INT_INSTRUCTION+2	;@028DE
	call	IMAGE_WRITE_FAR	;@028E1
	pop	si	;@028E4
	ret	;@028E5
; E3_TYPE_30: kind 30h, a type index and a name.
E3_TYPE_30:	sub	bx, bx	;@028E6
	add	bl, byte ptr [si]	;@028E8
	jge	@@1	;@028EA
	inc	si	;@028EC
	sub	bl, 80h	;@028ED
	mov	bh, bl	;@028F0
	mov	bl, byte ptr [si]	;@028F2
@@1:	inc	si	;@028F4
	push	bx	;@028F5
	xor	al, al	;@028F6
	stosb	;@028F8
	push	di	;@028F9
	push	dx	;@028FA
	push	es	;@028FB
	xor	ax, ax	;@028FC
	call	LOOKUP_NAME_SKIP	;@028FE
	pop	es	;@02901
	pop	dx	;@02902
	pop	di	;@02903
	mov	word ptr [di+DET_EXTRA_NAME-DET_INDEX], ax	;@02904
	mov	cx, 10h	;@02907
	jmp	E3_STORE_INDEX	;@0290A
; E3_TYPE_2E: kind 2Eh, the type of a C++ class (inferred): a class index moved by
; MODULE_CLASS_BASE (also kept in LAST_CLASS_INDEX); the entry's name is kept in LAST_CLASS_TYPE
; for the class record of P2_COMENT_ED and its type number in E3_TYPE_2E_VALUE; an 8-byte entry.
E3_TYPE_2E:	mov	ax, word ptr [bx+DET_NAME]	;@0290C
	mov	word ptr ds:[LAST_CLASS_TYPE], ax	;@0290F
	sub	bx, bx	;@02912
	add	bl, byte ptr [si]	;@02914
	jge	@@1	;@02916
	inc	si	;@02918
	sub	bl, 80h	;@02919
	mov	bh, bl	;@0291C
	mov	bl, byte ptr [si]	;@0291E
@@1:	inc	si	;@02920
	add	bx, word ptr ds:[MODULE_CLASS_BASE]	;@02921
	mov	word ptr ds:[LAST_CLASS_INDEX], bx	;@02925
	mov	word ptr [di+DET_INDEX-DET_DATA], bx	;@02929
	pop	ax	;@0292C
	mov	word ptr ds:[E3_TYPE_2E_VALUE], ax	;@0292D
	jmp	E3_WRITE_AX	;@02930
; E3_TYPE_2D: kind 2Dh: a type index, one byte (stored before it) and a flags byte; when flag
; bit 0 is set, a type index (always moved by DX), an index stored doubled and, unless flag bit
; 3, a name (else 0); then a word with the flags' low nibble in bits 12-15. A 16-byte entry.
; Field meanings unknown.
E3_TYPE_2D:	lodsb	;@02932
	cbw	;@02933
	and	al, al	;@02934
	jns	@@1	;@02936
	sub	al, 80h	;@02938
	mov	ah, al	;@0293A
	lodsb	;@0293C
@@1:	movsb	;@0293D
	cmp	ax, 18h	;@0293E
	jb	@@2	;@02941
	add	ax, dx	;@02943
@@2:	stosw	;@02945
	lodsb	;@02946
	mov	cl, al	;@02947
	test	al, 1	;@02949
	je	@@7	;@0294B
	lodsb	;@0294D
	cbw	;@0294E
	and	al, al	;@0294F
	jns	@@3	;@02951
	sub	al, 80h	;@02953
	mov	ah, al	;@02955
	lodsb	;@02957
@@3:	add	ax, dx	;@02958
	stosw	;@0295A
	lodsb	;@0295B
	cbw	;@0295C
	and	al, al	;@0295D
	jns	@@4	;@0295F
	sub	al, 80h	;@02961
	mov	ah, al	;@02963
	lodsb	;@02965
@@4:	shl	ax, 1	;@02966
	stosw	;@02968
	xor	ax, ax	;@02969
	test	cl, 8	;@0296B
	jne	@@5	;@0296E
	push	di	;@02970
	push	cx	;@02971
	call	LOOKUP_NAME	;@02972
	pop	cx	;@02975
	pop	di	;@02976
	push	ds	;@02977
	pop	es	;@02978
@@5:	stosw	;@02979
@@6:	xor	ax, ax	;@0297A
	mov	ah, cl	;@0297C
	mov	cl, 4	;@0297E
	shl	ah, cl	;@02980
	stosw	;@02982
	mov	cx, 10h	;@02983
	jmp	E3_WRITE_ENTRY	;@02986
@@7:	add	di, 6	;@02989
	jmp	@@6	;@0298C
; E3_TYPE_33: kind 33h.
E3_TYPE_33:	inc	di	;@0298E
	lodsb	;@0298F
	cbw	;@02990
	and	al, al	;@02991
	jns	@@1	;@02993
	sub	al, 80h	;@02995
	mov	ah, al	;@02997
	lodsb	;@02999
@@1:	cmp	ax, 18h	;@0299A
	jb	@@2	;@0299D
	add	ax, dx	;@0299F
@@2:	stosw	;@029A1
	lodsb	;@029A2
	cbw	;@029A3
	and	al, al	;@029A4
	jns	@@3	;@029A6
	sub	al, 80h	;@029A8
	mov	ah, al	;@029AA
	lodsb	;@029AC
@@3:	add	ax, word ptr ds:[MODULE_CLASS_BASE]	;@029AD
	stosw	;@029B1
	mov	cx, 10h	;@029B2
	jmp	E3_WRITE_ENTRY	;@029B5
; COMPARE_DEBUG_ENTRIES: the SORT callback for the debug-information entries.
COMPARE_DEBUG_ENTRIES:	push	ax	;@029B8
	push	es	;@029B9
	mov	es, word ptr ds:[LOCAL_SYMBOLS_PTR+2]	;@029BA
	mov	al, byte ptr es:[si+LS_CLASS]	;@029BE
	mov	ah, byte ptr es:[di+LS_CLASS]	;@029C2
	and	ax, 303h	;@029C6
	cmp	ah, al	;@029C9
	jne	@@1	;@029CB
	mov	ax, word ptr es:[si+LS_SEGMENT]	;@029CD
	cmp	ax, word ptr es:[di+LS_SEGMENT]	;@029D1
	jne	@@1	;@029D5
	mov	ax, word ptr es:[si+LS_OFFSET]	;@029D7
	cmp	ax, word ptr es:[di+LS_OFFSET]	;@029DB
@@1:	pop	es	;@029DF
	pop	ax	;@029E0
	ret	;@029E1
; SORT_DEBUG_ENTRIES: flush the kept local symbols (LOCAL_SYMBOL_COUNT, class 0 and 1 from
; E6_KEEP_LOCAL): sort them by class, frame and offset (COMPARE_DEBUG_ENTRIES), write each
; 9-byte entry at DEBUG_SYMBOL_NEXT_POS and empty the buffers; then, inside a scope with
; HAS_SCOPE_CLASSES, fill the innermost scope's SC_CLASS_COUNT if still FFFFh. Called by
; P2_COMENT_E5, P2_COMENT_E7 and FINISH_MODULE_DEBUG.
SORT_DEBUG_ENTRIES:	push	bp	;@029E2
	mov	cx, word ptr ds:[LOCAL_SYMBOL_COUNT]	;@029E3
	jcxz	@@3	;@029E7
	cmp	cx, 1	;@029E9
	je	@@1	;@029EC
	shl	cx, 1	;@029EE
	mov	bp, offset COMPARE_DEBUG_ENTRIES	;@029F0
	mov	es, word ptr ds:[LOCAL_LIST_PTR+2]	;@029F3
	call SORT	;@029F7
@@1:	mov	cx, word ptr ds:[LOCAL_SYMBOL_COUNT]	;@029FA
	xor	bx, bx	;@029FE
@@2:	mov	es, word ptr ds:[LOCAL_LIST_PTR+2]	;@02A00
	mov	si, word ptr es:[bx]	;@02A04
	push	bx	;@02A07
	push	cx	;@02A08
	mov	bp, LOCAL_LIST_PTR-2	;@02A09
	mov	cx, 9	;@02A0C
	mov	bx, DEBUG_SYMBOL_NEXT_POS	;@02A0F
	call	WRITE_AT	;@02A12
	pop	cx	;@02A15
	pop	bx	;@02A16
	inc	bx	;@02A17
	inc	bx	;@02A18
	loop	@@2	;@02A19
	xor	ax, ax	;@02A1B
	mov	word ptr ds:[LOCAL_SYMBOLS_FILL], ax	;@02A1D
	mov	word ptr ds:[LOCAL_SYMBOL_COUNT], ax	;@02A20
	mov	word ptr ds:[LOCAL_LIST_FILL], ax	;@02A23
@@3:	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0	;@02A26
	je	@@4	;@02A2B
	cmp	word ptr ds:[HAS_SCOPE_CLASSES], 0	;@02A2D
	je	@@4	;@02A32
	mov	di, word ptr ds:[SCOPE_STACK_TOP]	;@02A34
	sub	di, 16h	;@02A38
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02A3B
	cmp	word ptr es:[di+SC_CLASS_COUNT], -1	;@02A3F
	jne	@@4	;@02A44
	mov	ax, word ptr ds:[DEBUG_CLASSES_COUNT]	;@02A46
	inc	ax	;@02A49
	sub	ax, word ptr es:[di+SC_FIRST_CLASS]	;@02A4A
	mov	word ptr es:[di+SC_CLASS_COUNT], ax	;@02A4E
@@4:	pop	bp	;@02A52
	ret	;@02A53
; FIND_DEBUG_SEGMENT: for segment entry BX, find its record in the debug segment table (16-byte
; entries at 371h, in chunks of FF0h bytes); keeps the record's offset in 395h and the
; segment's offset in its frame (SG_OFFSET) in 397h, and returns its number (from 1) in AX.
FIND_DEBUG_SEGMENT:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@02A54
	mov	cx, word ptr es:[bx+SG_OFFSET]	;@02A58
	mov	al, byte ptr es:[bx+SG_DEBUG_NUMBER]	;@02A5C
	and	ax, 0FFh	;@02A60
	je	@@2	;@02A63
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@02A65
	mov	bx, word ptr es:[bx+SD_MODULE]	;@02A69
	push	bx	;@02A6D
	and	bx, 3	;@02A6E
	shl	bx, 1	;@02A71
	shl	bx, 1	;@02A73
	shl	bx, 1	;@02A75
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@02A77
	pop	bx	;@02A7B
	mov	bx, word ptr es:[bx+MD_DEBUG_NUMBER]	;@02A7C
	dec	ax	;@02A80
	push	ax	;@02A81
	mov	ah, 10h	;@02A82
	mul	ah	;@02A84
	xchg	ax, si	;@02A86
	pop	ax	;@02A87
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@02A88
@@1:	cmp	bx, word ptr es:[si]	;@02A8C
	je	@@3	;@02A8F
	add	ax, 0FFh	;@02A91
	add	si, 0FF0h	;@02A94
	cmp	si, word ptr ds:[DEBUG_SEGMENTS_END]	;@02A98
	jb	@@1	;@02A9C
@@2:	call BAD_OBJECT	;@02A9E
@@3:	mov	word ptr ds:[DEBUG_SEGMENT_BASE], cx	;@02AA1
	inc	ax	;@02AA5
	mov	word ptr ds:[DEBUG_SEGMENT_RECORD], si	;@02AA6
	ret	;@02AAA
; P2_COMENT_E5: pass 2, Borland COMENT class E5h (debug information).
P2_COMENT_E5:	push	bp	;@02AAB
	mov	bp, sp	;@02AAC
	sub	sp, 8	;@02AAE
	push	si	;@02AB1
	call	SORT_DEBUG_ENTRIES	;@02AB2
	pop	si	;@02AB5
	sub	bx, bx	;@02AB6
	add	bl, byte ptr [si]	;@02AB8
	jge	@@1	;@02ABA
	inc	si	;@02ABC
	sub	bl, 80h	;@02ABD
	mov	bh, bl	;@02AC0
	mov	bl, byte ptr [si]	;@02AC2
@@1:	inc	si	;@02AC4
	cmp	bx, 4000h	;@02AC5
	jle	@@2	;@02AC9
	jmp	@@10	;@02ACB
@@2:	mov	byte ptr [bp+P2E5_FROM_SYMBOL], 0	;@02ACE
	xor	ax, ax	;@02AD2
@@3:	mov	word ptr [bp+P2E5_SEGMENT], bx	;@02AD4
	mov	word ptr [bp+P2E5_OFFSET], ax	;@02AD7
	mov	di, word ptr ds:[SCOPE_STACK_TOP]	;@02ADA
	add	word ptr ds:[SCOPE_STACK_TOP], 16h	;@02ADE
	mov	bx, di	;@02AE3
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02AE5
	mov	cx, 0Bh	;@02AE9
	xor	ax, ax	;@02AEC
	rep stosw	;@02AEE
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0	;@02AF0
	je	@@4	;@02AF5
	mov	ax, word ptr es:[bx-6]	;@02AF7
	mov	word ptr es:[bx+SC_PARENT], ax	;@02AFB
@@4:	mov	word ptr [bp+P2E5_SCOPE], bx	;@02AFF
	inc	word ptr ds:[DEBUG_SCOPES_COUNT]	;@02B02
	mov	ax, word ptr ds:[DEBUG_SCOPES_COUNT]	;@02B06
	mov	word ptr es:[bx+SC_NUMBER], ax	;@02B09
	mov	ax, word ptr ds:[DEBUG_SCOPES_POS]	;@02B0D
	mov	word ptr es:[bx+SC_FILE_POS], ax	;@02B10
	mov	ax, word ptr ds:[DEBUG_SCOPES_POS+2]	;@02B14
	mov	word ptr es:[bx+SC_FILE_POS+2], ax	;@02B17
	mov	ax, word ptr ds:[DEBUG_CLASSES_COUNT]	;@02B1B
	inc	ax	;@02B1E
	mov	word ptr es:[bx+SC_FIRST_CLASS], ax	;@02B1F
	mov	word ptr es:[bx+SC_CLASS_COUNT], 0FFFFh	;@02B23
	add	word ptr ds:[DEBUG_SCOPES_POS], 0Ch	;@02B29
	adc	word ptr ds:[DEBUG_SCOPES_POS+2], 0	;@02B2E
	mov	bx, word ptr [bp+P2E5_SEGMENT]	;@02B33
	push	si	;@02B36
	push	es	;@02B37
	cmp	byte ptr [bp+P2E5_FROM_SYMBOL], 0	;@02B38
	je	@@5	;@02B3C
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], 0FFFFh	;@02B3E
	jmp	short @@6	;@02B44
@@5:	cmp	bx, word ptr ds:[LINNUM_LAST_SEGMENT]	;@02B46
	je	@@7	;@02B4A
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], bx	;@02B4C
	dec	bx	;@02B50
	xchg	ax, bx	;@02B51
	mov	ah, 0Ah	;@02B52
	mul	ah	;@02B54
	xchg	ax, bx	;@02B56
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@02B57
@@6:	call	FIND_DEBUG_SEGMENT	;@02B5B
	mov	ax, word ptr [bp+P2E5_OFFSET]	;@02B5E
	and	ax, ax	;@02B61
	je	@@7	;@02B63
	mov	word ptr ds:[DEBUG_SEGMENT_BASE], ax	;@02B65
@@7:	mov	si, word ptr ds:[DEBUG_SEGMENT_RECORD]	;@02B68
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@02B6C
	cmp	word ptr es:[si+DSG_SCOPE_COUNT], 0	;@02B70
	jne	@@8	;@02B75
	mov	ax, word ptr ds:[DEBUG_SCOPES_COUNT]	;@02B77
	mov	word ptr es:[si+DSG_SCOPE_INDEX], ax	;@02B7A
@@8:	inc	word ptr es:[si+DSG_SCOPE_COUNT]	;@02B7E
	pop	es	;@02B82
	pop	si	;@02B83
	lodsw	;@02B84
	mov	bx, word ptr [bp+P2E5_SCOPE]	;@02B85
	mov	word ptr es:[bx+SC_OFFSET], ax	;@02B88
	inc	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@02B8C
	mov	word ptr ds:[E5_SCOPE_STATE], 0FFFFh	;@02B90
@@9:	mov	sp, bp	;@02B96
	pop	bp	;@02B98
	ret	;@02B99
@@10:	sub	bx, 4001h	;@02B9A
	shl	bx, 1	;@02B9E
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@02BA0
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@02BA4
	mov	bx, word ptr es:[bx]	;@02BA8
	push	bx	;@02BAB
	and	bx, 3	;@02BAC
	shl	bx, 1	;@02BAF
	shl	bx, 1	;@02BB1
	shl	bx, 1	;@02BB3
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@02BB5
	pop	bx	;@02BB9
	mov	ax, word ptr es:[bx+SY_MODULE]	;@02BBA
	cmp	ax, word ptr ds:[PASS2_MODULE]	;@02BBE
	jne	@@11	;@02BC2
	mov	ax, word ptr es:[bx+SY_OFFSET]	;@02BC4
	mov	bx, word ptr es:[bx]	;@02BC8
	mov	byte ptr [bp+P2E5_FROM_SYMBOL], 0FFh	;@02BCB
	jmp	@@3	;@02BCF
@@11:	inc	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@02BD2
	mov	word ptr ds:[E5_SCOPE_STATE], 1	;@02BD6
	mov	si, word ptr ds:[RECORD_END]	;@02BDC
	jmp	@@9	;@02BE0
; SEGMENT_INDEX_BASE: for segment index BX of the module: CX = the segment's offset in its
; frame (SG_OFFSET); for a relocatable segment AX = the frame value (FRAME_OF_SEGMENT of SG_FRAME)
; and BX = 0; for an absolute segment (align 0) AX = its frame number (SG_ABS_FRAME) and BX = 1.
; Only caller E6_SEGMENT_ADDRESS.
SEGMENT_INDEX_BASE:	dec	bx	;@02BE2
	xchg	ax, bx	;@02BE3
	mov	ah, 0Ah	;@02BE4
	mul	ah	;@02BE6
	xchg	ax, bx	;@02BE8
	mov	si, bx	;@02BE9
	add	si, word ptr ds:[MODULE_SEGMENT_BASE]	;@02BEB
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@02BEF
	mov	al, byte ptr es:[si+SD_ACBP]	;@02BF3
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@02BF7
	mov	cx, word ptr es:[si+SG_OFFSET]	;@02BFB
	mov	si, word ptr es:[si]	;@02BFF
	test	al, 0E0h	;@02C02
	je	@@2	;@02C04
	call	FRAME_OF_SEGMENT	;@02C06
	xor	bx, bx	;@02C09
@@1:	ret	;@02C0B
@@2:	mov	ax, si	;@02C0C
	mov	bx, 1	;@02C0E
	jmp	@@1	;@02C11
; P2_COMENT_E6: pass 2, Borland COMENT class E6h (debug information).
P2_COMENT_E6:	cmp	word ptr ds:[E5_SCOPE_STATE], 1	;@02C13
	jne	@@1	;@02C18
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0	;@02C1A
	je	@@1	;@02C1F
	jmp	E6_SKIP	;@02C21
@@1:	mov	ax, word ptr ds:[DEBUG_SYMBOLS_COUNT]	;@02C24
	inc	ax	;@02C27
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0	;@02C28
	jne	@@3	;@02C2D
	cmp	word ptr ds:[MODULE_FIRST_SYMBOL], 0	;@02C2F
	jne	@@2	;@02C34
	mov	word ptr ds:[MODULE_FIRST_SYMBOL], ax	;@02C36
@@2:	jmp	short E6_LOOP	;@02C39
@@3:	mov	di, word ptr ds:[SCOPE_STACK_TOP]	;@02C3B
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02C3F
	cmp	word ptr es:[di-16h], 0	;@02C43
	jne	E6_LOOP	;@02C48
	mov	word ptr es:[di-16h], ax	;@02C4A
	jmp	short E6_LOOP	;@02C4E
; E6_NEXT_SYMBOL: one symbol of a COMENT E6h record: name, type index (moved by the module's
; base) and a class byte whose low three bits choose how its value is read (E6_CLASS_HANDLERS).
; Class 0 and 1 symbols go to the module's local list (E6_KEEP_LOCAL), others are written.
E6_NEXT_SYMBOL:	inc	word ptr ds:[DEBUG_SYMBOLS_COUNT]	;@02C50
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0	;@02C54
	je	@@1	;@02C59
	mov	di, word ptr ds:[SCOPE_STACK_TOP]	;@02C5B
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02C5F
	inc	word ptr es:[di-14h]	;@02C63
@@1:	xor	ax, ax	;@02C67
	call	LOOKUP_NAME_SKIP	;@02C69
	mov	di, DEBUG_RECORD	;@02C6C
	mov	word ptr [di], ax	;@02C6F
	sub	bx, bx	;@02C71
	add	bl, byte ptr [si]	;@02C73
	jge	@@2	;@02C75
	inc	si	;@02C77
	sub	bl, 80h	;@02C78
	mov	bh, bl	;@02C7B
	mov	bl, byte ptr [si]	;@02C7D
@@2:	inc	si	;@02C7F
	cmp	bx, 18h	;@02C80
	jb	@@3	;@02C83
	add	bx, word ptr ds:[MODULE_TYPE_BASE]	;@02C85
@@3:	mov	word ptr [di+DE_TYPE], bx	;@02C89
	lodsb	;@02C8C
	mov	byte ptr [di+DE_CLASS], al	;@02C8D
	and	ax, 7	;@02C90
	mov	bx, ax	;@02C93
	shl	bx, 1	;@02C95
	call	word ptr cs:E6_CLASS_HANDLERS[bx]	;@02C97
	push	si	;@02C9C
	mov	si, DEBUG_RECORD	;@02C9D
	mov	cx, 9	;@02CA0
	mov	al, byte ptr [si+DE_CLASS]	;@02CA3
	and	al, 7	;@02CA6
	cmp	al, 1	;@02CA8
	jbe	E6_KEEP_LOCAL	;@02CAA
	mov	bp, OVERLAY_INT_INSTRUCTION+2	;@02CAC
	mov	bx, DEBUG_SYMBOL_NEXT_POS	;@02CAF
	call	WRITE_AT	;@02CB2
; E6_SYMBOL_DONE: one symbol written; restore the record pointer.
E6_SYMBOL_DONE:	pop	si	;@02CB5
; E6_LOOP: the next symbol of the record, while any is left.
E6_LOOP:	cmp	si, word ptr ds:[RECORD_END]	;@02CB6
	jb	E6_NEXT_SYMBOL	;@02CBA
; E6_DONE: the record is done.
E6_DONE:	ret	;@02CBC
; E6_KEEP_LOCAL: keep the 9-byte entry at 290h in the local symbol buffer (37Dh), with its
; offset in the list at 381h.
E6_KEEP_LOCAL:	mov	es, word ptr ds:[LOCAL_LIST_PTR+2]	;@02CBD
	mov	di, word ptr ds:[LOCAL_LIST_FILL]	;@02CC1
	mov	ax, word ptr ds:[LOCAL_SYMBOLS_FILL]	;@02CC5
	stosw	;@02CC8
	mov	word ptr ds:[LOCAL_LIST_FILL], di	;@02CC9
	mov	di, ax	;@02CCD
	mov	es, word ptr ds:[LOCAL_SYMBOLS_PTR+2]	;@02CCF
	shr	cx, 1	;@02CD3
	rep movsw	;@02CD5
	rcl	cx, 1	;@02CD7
	rep movsb	;@02CD9
	inc	word ptr ds:[LOCAL_SYMBOL_COUNT]	;@02CDB
	mov	word ptr ds:[LOCAL_SYMBOLS_FILL], di	;@02CDF
	jmp	E6_SYMBOL_DONE	;@02CE3
; E6_CLASS_HANDLERS: how a symbol's value is read, by the low three bits of its class byte.
E6_CLASS_HANDLERS	dw	E6_GROUP_ADDRESS, E6_SEGMENT_ADDRESS, E6_WORD, E6_WORD, E6_BYTE, E6_DWORD, E6_NOTHING, E6_NOTHING	;@02CE5
; E6_DWORD: class 5, two words.
E6_DWORD:	lodsw	;@02CF5
	mov	word ptr [di+DE_OFFSET], ax	;@02CF6
	lodsw	;@02CF9
	mov	word ptr [di+DE_SEGMENT], ax	;@02CFA
	ret	;@02CFD
; E6_GROUP_ADDRESS: class 0, a group index, then a segment index and offset.
E6_GROUP_ADDRESS:	sub	bx, bx	;@02CFE
	add	bl, byte ptr [si]	;@02D00
	jge	@@1	;@02D02
	inc	si	;@02D04
	sub	bl, 80h	;@02D05
	mov	bh, bl	;@02D08
	mov	bl, byte ptr [si]	;@02D0A
@@1:	inc	si	;@02D0C
	and	bx, bx	;@02D0D
	je	E6_SEGMENT_ADDRESS	;@02D0F
	dec	bx	;@02D11
	shl	bx, 1	;@02D12
	shl	bx, 1	;@02D14
	add	bx, word ptr ds:[MODULE_GROUP_BASE]	;@02D16
	LOADTAB	es, <MODULE_GROUPS_SEG>	;@02D1A
	mov	bx, word ptr es:[bx]	;@02D1E
	push	bx	;@02D21
	and	bx, 3	;@02D22
	shl	bx, 1	;@02D25
	shl	bx, 1	;@02D27
	shl	bx, 1	;@02D29
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@02D2B
	pop	bx	;@02D2F
	mov	ax, word ptr es:[bx]	;@02D30
	xor	cx, cx	;@02D33
	cmp	byte ptr [si], 0	;@02D35
	jne	E6_SEGMENT_ADDRESS	;@02D38
	cmp	byte ptr [si], 80h	;@02D3A
	sbb	si, -2	;@02D3D
	jmp	short E6_STORE_ADDRESS	;@02D40
; E6_SEGMENT_ADDRESS: class 1 (and class 0 with a segment index), a segment index and an
; offset: the frame value from SEGMENT_INDEX_BASE and the offset plus the segment's offset in
; its frame; for an absolute segment, bit 0 is set in DE_CLASS.
E6_SEGMENT_ADDRESS:	sub	bx, bx	;@02D42
	add	bl, byte ptr [si]	;@02D44
	jge	@@1	;@02D46
	inc	si	;@02D48
	sub	bl, 80h	;@02D49
	mov	bh, bl	;@02D4C
	mov	bl, byte ptr [si]	;@02D4E
@@1:	inc	si	;@02D50
	push	si	;@02D51
	call	SEGMENT_INDEX_BASE	;@02D52
	pop	si	;@02D55
	cmp	bx, 1	;@02D56
	jne	E6_STORE_ADDRESS	;@02D59
	mov	bl, byte ptr [di+DE_CLASS]	;@02D5B
	and	bl, 0F8h	;@02D5E
	or	bl, 1	;@02D61
	or	byte ptr [di+DE_CLASS], bl	;@02D64
; E6_STORE_ADDRESS: store segment AX and the offset after it (plus CX, the segment's base).
E6_STORE_ADDRESS:	mov	word ptr [di+DE_SEGMENT], ax	;@02D67
	lodsw	;@02D6A
	add	ax, cx	;@02D6B
	mov	word ptr [di+DE_OFFSET], ax	;@02D6D
; E6_NOTHING: classes 6 and 7, no value.
E6_NOTHING:	ret	;@02D70
; E6_WORD: classes 2 and 3, one word.
E6_WORD:	lodsw	;@02D71
; E6_STORE_WORD: store AX as the value, high word 0.
E6_STORE_WORD:	mov	word ptr [di+DE_SEGMENT], 0	;@02D72
	mov	word ptr [di+DE_OFFSET], ax	;@02D77
	ret	;@02D7A
; E6_BYTE: class 4, one signed byte.
E6_BYTE:	lodsb	;@02D7B
	cbw	;@02D7C
	jmp	E6_STORE_WORD	;@02D7D
; E6_SKIP: skip the rest of the record.
E6_SKIP:	mov	si, word ptr ds:[RECORD_END]	;@02D7F
	jmp	E6_DONE	;@02D83
; P2_COMENT_E7: pass 2, Borland COMENT class E7h (debug information).
P2_COMENT_E7:	push	si	;@02D86
	call	SORT_DEBUG_ENTRIES	;@02D87
	pop	si	;@02D8A
	cmp	word ptr ds:[E5_SCOPE_STATE], 1	;@02D8B
	je	@@4	;@02D90
	sub	word ptr ds:[SCOPE_STACK_TOP], 16h	;@02D92
	jl	@@3	;@02D97
	mov	bx, word ptr ds:[SCOPE_STACK_TOP]	;@02D99
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02D9D
	lodsw	;@02DA1
	sub	ax, word ptr es:[bx+SC_OFFSET]	;@02DA2
	mov	word ptr es:[bx+SC_LENGTH], ax	;@02DA6
	mov	ax, word ptr ds:[DEBUG_SEGMENT_BASE]	;@02DAA
	add	word ptr es:[bx+SC_OFFSET], ax	;@02DAD
	push	si	;@02DB1
	mov	ax, word ptr es:[bx+SC_FILE_POS]	;@02DB2
	mov	dx, word ptr es:[bx+SC_FILE_POS+2]	;@02DB6
	mov	si, bx	;@02DBA
	mov	cx, 0Ch	;@02DBC
	mov	bx, DEBUG_SEGMENTS_PTR-2	;@02DBF
	call	IMAGE_WRITE_FAR	;@02DC2
	dec	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@02DC5
	cmp	word ptr ds:[HAS_SCOPE_CLASSES], 0	;@02DC9
	je	@@1	;@02DCE
	mov	si, word ptr ds:[SCOPE_STACK_TOP]	;@02DD0
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02DD4
	mov	cx, 4	;@02DD8
	mov	ax, word ptr es:[si+SC_NUMBER]	;@02DDB
	dec	ax	;@02DDF
	mul	cx	;@02DE0
	add	ax, word ptr ds:[DEBUG_SCOPE_CLASSES_POS]	;@02DE2
	adc	dx, word ptr ds:[DEBUG_SCOPE_CLASSES_POS+2]	;@02DE6
	add	si, 12h	;@02DEA
	mov	bx, DEBUG_SEGMENTS_PTR-2	;@02DED
	call	IMAGE_WRITE_FAR	;@02DF0
@@1:	pop	si	;@02DF3
@@2:	ret	;@02DF4
@@3:	call	BAD_OBJECT	;@02DF5
@@4:	dec	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@02DF8
	mov	si, word ptr ds:[RECORD_END]	;@02DFC
	jmp	@@2	;@02E00
; WRITE_SOURCE_ENTRY: write a 6-byte source file entry, numbered by 4F2h (also kept in 39Bh): AX and
; the two words at SI.
WRITE_SOURCE_ENTRY:	inc	word ptr ds:[DEBUG_SOURCE_FILES_COUNT]	;@02E02
	mov	bx, word ptr ds:[DEBUG_SOURCE_FILES_COUNT]	;@02E06
	mov	word ptr ds:[CURRENT_SOURCE_FILE], bx	;@02E0A
	mov	di, DEBUG_RECORD	;@02E0E
	mov	bx, di	;@02E11
	push	ds	;@02E13
	pop	es	;@02E14
	stosw	;@02E15
	movsw	;@02E16
	movsw	;@02E17
	push	si	;@02E18
	mov	si, bx	;@02E19
	mov	cx, 6	;@02E1B
	mov	bp, OVERLAY_INT_INSTRUCTION+2	;@02E1E
	mov	bx, DEBUG_SCOPES_POS-8	;@02E21
	call	WRITE_AT	;@02E24
	pop	si	;@02E27
	ret	;@02E28
; P2_COMENT_E8: pass 2, Borland COMENT class E8h (debug information).
P2_COMENT_E8:	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh	;@02E29
	sub	bx, bx	;@02E2F
	add	bl, byte ptr [si]	;@02E31
	jge	@@1	;@02E33
	inc	si	;@02E35
	sub	bl, 80h	;@02E36
	mov	bh, bl	;@02E39
	mov	bl, byte ptr [si]	;@02E3B
@@1:	inc	si	;@02E3D
	and	bx, bx	;@02E3E
	jne	@@2	;@02E40
	mov	ax, 1	;@02E42
	call	LOOKUP_NAME_SKIP	;@02E45
	call	WRITE_SOURCE_ENTRY	;@02E48
	jmp	short @@3	;@02E4B
@@2:	add	bx, word ptr ds:[MODULE_SOURCE_BASE]	;@02E4D
	mov	word ptr ds:[CURRENT_SOURCE_FILE], bx	;@02E51
	mov	si, word ptr ds:[RECORD_END]	;@02E55
@@3:	ret	;@02E59
; P2_COMENT_SKIP: pass 2, a Borland COMENT class TLINK has nothing to do with.
P2_COMENT_SKIP:	mov	si, word ptr ds:[RECORD_END]	;@02E5A
	ret	;@02E5E
; P2_COMENT_ED: pass 2, Borland COMENT class EDh (debug information).
P2_COMENT_ED:	lodsb	;@02E5F
	and	al, al	;@02E60
	je	@@4	;@02E62
	lodsb	;@02E64
	cbw	;@02E65
	and	al, al	;@02E66
	jns	@@1	;@02E68
	sub	al, 80h	;@02E6A
	mov	ah, al	;@02E6C
	lodsb	;@02E6E
@@1:	add	word ptr ds:[DEBUG_OVERLOADS_COUNT], ax	;@02E6F
	mov	cx, ax	;@02E73
@@2:	push	ds	;@02E75
	pop	es	;@02E76
	mov	di, DEBUG_RECORD	;@02E77
	lodsb	;@02E7A
	cbw	;@02E7B
	and	al, al	;@02E7C
	jns	@@3	;@02E7E
	sub	al, 80h	;@02E80
	mov	ah, al	;@02E82
	lodsb	;@02E84
@@3:	add	ax, word ptr ds:[MODULE_SOURCE_BASE]	;@02E85
	stosw	;@02E89
	movsw	;@02E8A
	lodsb	;@02E8B
	mov	ah, 0	;@02E8C
	stosw	;@02E8E
	push	cx	;@02E8F
	xor	ax, ax	;@02E90
	call	LOOKUP_NAME_SKIP	;@02E92
	push	si	;@02E95
	mov	si, DEBUG_RECORD	;@02E96
	mov	word ptr [si+DEO_NAME], ax	;@02E99
	mov	cx, 8	;@02E9C
	mov	bx, DEBUG_SCOPE_CLASSES_POS-4	;@02E9F
	mov	bp, OVERLAY_INT_INSTRUCTION+2	;@02EA2
	call	WRITE_AT	;@02EA5
	pop	si	;@02EA8
	pop	cx	;@02EA9
	loop	@@2	;@02EAA
	ret	;@02EAC
@@4:	sub	bx, bx	;@02EAD
	add	bl, byte ptr [si]	;@02EAF
	jge	@@5	;@02EB1
	inc	si	;@02EB3
	sub	bl, 80h	;@02EB4
	mov	bh, bl	;@02EB7
	mov	bl, byte ptr [si]	;@02EB9
@@5:	inc	si	;@02EBB
	push	bx	;@02EBC
	mov	di, DEBUG_RECORD	;@02EBD
	mov	ax, word ptr ds:[LAST_CLASS_TYPE]	;@02EC0
	mov	word ptr [di+DEC_NAME], ax	;@02EC3
	mov	ax, word ptr ds:[MEMBER_LIST_INDEX]	;@02EC6
	mov	word ptr [di+DEC_MEMBER_LIST], ax	;@02EC9
	mov	ax, word ptr ds:[DEBUG_MEMBERS_COUNT]	;@02ECC
	inc	ax	;@02ECF
	mov	word ptr ds:[MEMBER_LIST_INDEX], ax	;@02ED0
	lodsw	;@02ED3
	mov	word ptr [di+DEC_WORD_8], ax	;@02ED4
	lodsb	;@02ED7
	mov	byte ptr [di+DEC_FLAGS], al	;@02ED8
	mov	ax, word ptr ds:[DEBUG_PARENTS_COUNT]	;@02EDB
	inc	ax	;@02EDE
	mov	word ptr [di], ax	;@02EDF
	lodsb	;@02EE1
	cbw	;@02EE2
	and	al, al	;@02EE3
	jns	@@6	;@02EE5
	sub	al, 80h	;@02EE7
	mov	ah, al	;@02EE9
	lodsb	;@02EEB
@@6:	mov	word ptr [di+DEC_PARENT_COUNT], ax	;@02EEC
	add	word ptr ds:[DEBUG_PARENTS_COUNT], ax	;@02EEF
	mov	cx, ax	;@02EF3
	pop	ax	;@02EF5
	push	si	;@02EF6
	push	cx	;@02EF7
	add	ax, word ptr ds:[MODULE_CLASS_BASE]	;@02EF8
	dec	ax	;@02EFC
	mov	cx, 0Bh	;@02EFD
	mul	cx	;@02F00
	add	ax, word ptr ds:[DEBUG_CLASSES_POS]	;@02F02
	adc	dx, word ptr ds:[DEBUG_CLASSES_POS+2]	;@02F06
	mov	si, DEBUG_RECORD	;@02F0A
	mov	bx, OVERLAY_INT_INSTRUCTION+2	;@02F0D
	call	IMAGE_WRITE_FAR	;@02F10
	pop	cx	;@02F13
	pop	si	;@02F14
	jcxz	@@8	;@02F15
	mov	bx, si	;@02F17
	mov	dx, cx	;@02F19
	mov	ax, word ptr ds:[MODULE_CLASS_BASE]	;@02F1B
@@7:	add	word ptr [bx], ax	;@02F1E
	inc	bx	;@02F20
	inc	bx	;@02F21
	loop	@@7	;@02F22
	push	bx	;@02F24
	mov	cx, dx	;@02F25
	shl	cx, 1	;@02F27
	mov	bx, DEBUG_CLASSES_POS+4	;@02F29
	mov	bp, OVERLAY_INT_INSTRUCTION+2	;@02F2C
	call	WRITE_AT	;@02F2F
	pop	si	;@02F32
@@8:	inc	word ptr ds:[DEBUG_CLASSES_COUNT]	;@02F33
	ret	;@02F37
; P2_COMENT_F8: pass 2, Borland COMENT class F8h (debug information).
P2_COMENT_F8:	call	LOOKUP_NAME	;@02F38
	and	ax, ax	;@02F3B
	jne	@@1	;@02F3D
	mov	ax, 0FFFFh	;@02F3F
@@1:	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02F42
	mov	word ptr es:[SC_FUNCTION_SYMBOL], ax	;@02F46
	ret	;@02F4A
; P2_COMENT_EE: pass 2, Borland COMENT class EEh (debug information).
P2_COMENT_EE:	cmp	byte ptr ds:[OPTION_Z2], 1	;@02F4B
	je	@@5	;@02F50
	sub	bx, bx	;@02F52
	add	bl, byte ptr [si]	;@02F54
	jge	@@1	;@02F56
	inc	si	;@02F58
	sub	bl, 80h	;@02F59
	mov	bh, bl	;@02F5C
	mov	bl, byte ptr [si]	;@02F5E
@@1:	inc	si	;@02F60
	cmp	bx, 4000h	;@02F61
	jg	@@6	;@02F65
	dec	bx	;@02F67
	xchg	ax, bx	;@02F68
	mov	ah, 0Ah	;@02F69
	mul	ah	;@02F6B
	xchg	ax, bx	;@02F6D
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@02F6E
@@2:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@02F72
	mov	dx, word ptr es:[bx+SG_OFFSET]	;@02F76
	les	di, dword ptr ds:[COVERAGE_BUFFER_PTR]	;@02F7A
	mov	word ptr es:[di], bx	;@02F7E
	inc	di	;@02F81
	inc	di	;@02F82
	mov	cx, word ptr ds:[RECORD_END]	;@02F83
	sub	cx, si	;@02F87
	shr	cx, 1	;@02F89
	mov	word ptr es:[di], cx	;@02F8B
	inc	di	;@02F8E
	inc	di	;@02F8F
	jcxz	@@4	;@02F90
@@3:	lodsw	;@02F92
	add	ax, dx	;@02F93
	stosw	;@02F95
	mov	word ptr ds:[COVERAGE_BUFFER_PTR], di	;@02F96
	loop	@@3	;@02F9A
@@4:	ret	;@02F9C
@@5:	mov	si, word ptr ds:[RECORD_END]	;@02F9D
	jmp	@@4	;@02FA1
@@6:	sub	bx, 4001h	;@02FA3
	shl	bx, 1	;@02FA7
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@02FA9
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@02FAD
	mov	bx, word ptr es:[bx]	;@02FB1
	push	bx	;@02FB4
	and	bx, 3	;@02FB5
	shl	bx, 1	;@02FB8
	shl	bx, 1	;@02FBA
	shl	bx, 1	;@02FBC
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@02FBE
	pop	bx	;@02FC2
	mov	ax, word ptr es:[bx+SY_MODULE]	;@02FC3
	cmp	ax, word ptr ds:[PASS2_MODULE]	;@02FC7
	jne	@@7	;@02FCB
	mov	bx, word ptr es:[bx]	;@02FCD
	jmp	@@2	;@02FD0
@@7:	mov	si, word ptr ds:[RECORD_END]	;@02FD2
	jmp	@@4	;@02FD6

; pass 2: the handlers of the COMENT classes E2h..F8h
PASS2_COMENT_CLASSES	dw	P2_COMENT_E2, P2_COMENT_E3, P2_COMENT_E4, P2_COMENT_E5, P2_COMENT_E6, P2_COMENT_E7, P2_COMENT_E8, P2_COMENT_SKIP	;@02FD8
	dw	P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_ED, P2_COMENT_EE, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP
	dw	P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_F8
; P2_COMENT: pass 2, COMENT (88h).
P2_COMENT:	lodsw	;@03006
	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;@03007
	je	@@1	;@0300C
ifndef	IDE
	cmp	byte ptr ds:[FILE_NO_DEBUG], 0	;@0300E
	jne	@@1	;@03013
endif
	mov	bl, ah	;@03015
	xor	bh, bh	;@03017
	sub	bx, 0E2h	;@03019
	jl	@@1	;@0301D
	cmp	bx, 17h	;@0301F
	jae	@@1	;@03022
	shl	bx, 1	;@03024
	call	word ptr cs:PASS2_COMENT_CLASSES[bx]	;@03026
	cmp	si, word ptr ds:[RECORD_END]	;@0302B
	je	@@1	;@0302F
	call	BAD_OBJECT	;@03031
@@1:	jmp	SKIP_RECORD	;@03034
; EXPAND_LIDATA_BLOCK: expand one iterated data block of a LIDATA record (a repeat count, then
; nested blocks or the data), recursively.
EXPAND_LIDATA_BLOCK:	push	ax	;@03037
	lodsw	;@03038
	xchg	ax, bx	;@03039
ifndef	IDE
	mov	di, word ptr ds:[DATA_RECORD_32BIT]	;@0303A
	and	di, di	;@0303E
	je	@@2	;@03040
	lodsw	;@03042
	xchg	ax, di	;@03043
endif
	jmp	short @@2	;@03044
@@1:	pop	si	;@03046
@@2:	push	si	;@03047
	lodsw	;@03048
	or	ax, ax	;@03049
	je	@@5	;@0304B
ifndef	IDE
	push	di	;@0304D
endif
	push	bx	;@0304E
@@3:	call	EXPAND_LIDATA_BLOCK	;@0304F
	dec	ax	;@03052
	jne	@@3	;@03053
	pop	bx	;@03055
ifdef	IDE
	dec	bx	;+20D1
else
	pop	di	;@03056
	sub	bx, 1	;@03057
	sbb	di, 0	;@0305A
	jne	@@1	;@0305D
	or	bx, bx	;@0305F
endif
	jne	@@1	;@03061
	jmp	short @@6	;@03063
@@4:	pop	si	;@03065
@@5:	push	si	;@03066
ifndef	IDE
	push	di	;@03067
endif
	push	bx	;@03068
	lodsb	;@03069
	mov	ah, 0	;@0306A
	xchg	ax, cx	;@0306C
	call	IMAGE_WRITE	;@0306D
	xchg	ax, cx	;@03070
	pop	bx	;@03071
ifdef	IDE
	dec	bx	;+20E2
else
	pop	di	;@03072
	sub	bx, 1	;@03073
	sbb	di, 0	;@03076
	jne	@@4	;@03079
	or	bx, bx	;@0307B
endif
	jne	@@4	;@0307D
	pop	ax	;@0307F
@@6:	pop	ax	;@03080
	pop	ax	;@03081
	ret	;@03082
; P2_FLUSH_DATA: write the data record held from the last LEDATA (DATA_RECORD_KIND 0) or LIDATA
; (1, expanded by EXPAND_LIDATA_BLOCK), its fixups already applied, to the image at
; (DATA_SEGMENT_OVERLAY:(DATA_SEGMENT_FRAME + HEADER_PARAGRAPHS)) * 16 + DATA_RECORD_OFFSET (32
; bits), with one byte more in front when FAR_CALL_CARRY_BYTES is set (CHECK_FAR_CALL rewrote the
; opcode before the record); then no record is held (DATA_RECORD_KIND FFh). Keeps
; HELD_DATA_LAST_BYTE, HELD_DATA_END and HELD_DATA_SEGMENT for CHECK_FAR_CALL (FFFFh when no
; record was held). Called by P2_LEDATA, P2_LIDATA and P2_MODEND.
P2_FLUSH_DATA:	push	si	;@03083
	cmp	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@03084
	je	@@5	;@03089
	mov	cx, word ptr ds:[DATA_RECORD_LENGTH]	;@0308B
	mov	si, RECORD_DATA_BUFFER	;@0308F
	mov	bx, cx	;@03092
	mov	al, byte ptr [bx+si-1]	;@03094
	mov	byte ptr ds:[HELD_DATA_LAST_BYTE], al	;@03097
	mov	bx, word ptr ds:[DATA_RECORD_OFFSET]	;@0309A
	mov	dx, cx	;@0309E
	add	dx, bx	;@030A0
	mov	word ptr ds:[HELD_DATA_END], dx	;@030A2
	mov	dx, word ptr ds:[RECORD_DATA_SEGMENT]	;@030A6
	mov	word ptr ds:[HELD_DATA_SEGMENT], dx	;@030AA
	sub	ax, ax	;@030AE
	xchg	byte ptr ds:[FAR_CALL_CARRY_BYTES], al	;@030B0
	add	cx, ax	;@030B4
	sub	si, ax	;@030B6
	sub	bx, ax	;@030B8
	mov	ax, word ptr ds:[DATA_SEGMENT_FRAME]	;@030BA
	add	ax, word ptr ds:[HEADER_PARAGRAPHS]	;@030BD
	mov	dl, byte ptr ds:[DATA_SEGMENT_OVERLAY]	;@030C1
	mov	dh, 0	;@030C5
	adc	dl, dh	;@030C7
	shl	ax, 1	;@030C9
	rcl	dx, 1	;@030CB
	shl	ax, 1	;@030CD
	rcl	dx, 1	;@030CF
	shl	ax, 1	;@030D1
	rcl	dx, 1	;@030D3
	shl	ax, 1	;@030D5
	rcl	dx, 1	;@030D7
	add	ax, bx	;@030D9
ifdef	IDE
	adc	dl, dh	;+2141
else
	adc	dx, word ptr ds:[DATA_RECORD_OFFSET+2]	;@030DB
endif
	cmp	byte ptr ds:[DATA_RECORD_KIND], 1	;@030DF
	je	@@2	;@030E4
	call	IMAGE_WRITE	;@030E6
@@1:	pop	si	;@030E9
	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@030EA
	ret	;@030EF
@@2:	xchg	ax, cx	;@030F0
	add	ax, RECORD_DATA_BUFFER	;@030F1
	jmp	short @@4	;@030F4
@@3:	call	EXPAND_LIDATA_BLOCK	;@030F6
@@4:	cmp	si, ax	;@030F9
	jb	@@3	;@030FB
	jmp	@@1	;@030FD
@@5:	mov	word ptr ds:[HELD_DATA_SEGMENT], 0FFFFh	;@030FF
	jmp	@@1	;@03105
; CHECK_FAR_CALL: a pointer fixup whose target segment BX is the first segment of the frame
; holding the fixup (RECORD_DATA_SEGMENT), that frame being code or overlay (GE_KIND 1 or 3):
; if the opcode before the fixup at DX (DATA_BUFFER_OPCODE, or HELD_DATA_LAST_BYTE when the
; fixup starts a record continuing the held one) is a far call 9Ah, it becomes NOP, PUSH CS,
; CALL near (90h 0Eh E8h); a far jump EAh becomes NOP, NOP, JMP near (90h 90h E9h). The fixup
; then becomes a near offset 2 bytes on (DX += F802h: offset +2, pointer -> offset location),
; CX = the displacement from the next instruction, FIXUP_DEFAULT_OFFSET = FFFFh, and
; FAR_CALL_CARRY_BYTES = 1 when the opcode was in the previous record; returns carry set.
; Otherwise carry clear and nothing changed. Callers FIX_POINTER, DECODE_FIXUP (NE output).
CHECK_FAR_CALL:	push	di	;@03107
	push	si	;@03108
	push	ax	;@03109
	mov	di, word ptr ds:[RECORD_DATA_SEGMENT]	;@0310A
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0310E
	mov	di, word ptr es:[di]	;@03112
	LOADTAB	es, <GROUP_TABLE_SEG>	;@03115
	cmp	byte ptr es:[di+GE_KIND], 1	;@03119
	je	@@1	;@0311E
	cmp	byte ptr es:[di+GE_KIND], 3	;@03120
	jne	@@7	;@03125
@@1:	cmp	bx, word ptr es:[di+GE_FIRST_SEGMENT]	;@03127
	jne	@@7	;@0312B
	mov	di, 3FFh	;@0312D
	and	di, dx	;@03130
	je	@@6	;@03132
	mov	al, byte ptr [di+DATA_BUFFER_OPCODE]	;@03134
@@2:	mov	si, word ptr [di+RECORD_DATA_BUFFER]	;@03138
	cmp	al, 9Ah	;@0313C
	je	@@3	;@0313E
	cmp	al, 0EAh	;@03140
	jne	@@7	;@03142
	mov	word ptr [di+DATA_BUFFER_OPCODE], 9090h	;@03144
	mov	byte ptr [di+RECORD_DATA_BUFFER+1], 0E9h	;@0314A
	jmp	short @@4	;@0314F
@@3:	mov	word ptr [di+DATA_BUFFER_OPCODE], 0E90h	;@03151
	mov	byte ptr [di+RECORD_DATA_BUFFER+1], 0E8h	;@03157
@@4:	or	di, di	;@0315C
	jne	@@5	;@0315E
	mov	byte ptr ds:[FAR_CALL_CARRY_BYTES], 1	;@03160
@@5:	add	dx, 0F802h	;@03165
	mov	word ptr [di+RECORD_DATA_BUFFER+2], si	;@03169
	sub	cx, di	;@0316D
	sub	cx, 4	;@0316F
	sub	cx, word ptr ds:[DATA_RECORD_OFFSET]	;@03172
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh	;@03176
	stc	;@0317C
	jmp	short @@8	;@0317D
@@6:	mov	si, word ptr ds:[HELD_DATA_SEGMENT]	;@0317F
	cmp	si, word ptr ds:[RECORD_DATA_SEGMENT]	;@03183
	jne	@@7	;@03187
	mov	si, word ptr ds:[HELD_DATA_END]	;@03189
	cmp	si, word ptr ds:[DATA_RECORD_OFFSET]	;@0318D
	jne	@@7	;@03191
	mov	al, byte ptr ds:[HELD_DATA_LAST_BYTE]	;@03193
	jmp	@@2	;@03196
@@7:	clc	;@03198
@@8:	pop	ax	;@03199
	pop	si	;@0319A
	pop	di	;@0319B
	ret	;@0319C
; TARGET_OFFSET: the target offset of the fixup at DX in the record buffer: CX plus the word
; already there (or the default in 21Ch), with the target's segment entry BX.
TARGET_OFFSET:	mov	di, 3FFh	;@0319D
	and	di, dx	;@031A0
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@031A2
	mov	bx, word ptr es:[bx+SG_STUB_SEGMENT]	;@031A6
	cmp	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0	;@031AA
	je	@@1	;@031AF
	cmp	word ptr [di+RECORD_DATA_BUFFER], 0	;@031B1
	jne	@@1	;@031B6
	mov	cx, word ptr ds:[FIXUP_DEFAULT_OFFSET]	;@031B8
	ret	;@031BC
@@1:	add	cx, word ptr [di+RECORD_DATA_BUFFER]	;@031BD
	mov	si, word ptr es:[bx+SG_PUBLICS]	;@031C1
	jmp	short @@3	;@031C5
@@2:	mov	si, word ptr es:[si+SY_NEXT_IN_SEGMENT]	;@031C7
@@3:	cmp	si, -1	;@031CB
	je	@@4	;@031CE
	push	si	;@031D0
	and	si, 3	;@031D1
	shl	si, 1	;@031D4
	shl	si, 1	;@031D6
	shl	si, 1	;@031D8
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@031DA
	pop	si	;@031DE
	cmp	cx, word ptr es:[si+SY_OFFSET]	;@031DF
	jne	@@2	;@031E3
	mov	word ptr [di+RECORD_DATA_BUFFER], 0	;@031E5
	mov	cx, word ptr es:[si+SY_STUB_OFFSET]	;@031EB
	ret	;@031EF
@@4:	sub	cx, word ptr [di+RECORD_DATA_BUFFER]	;@031F0
	ret	;@031F4

; the fixup handlers, by location type (bits 2-4 of the locat byte: lobyte, offset, base, pointer, hibyte, loader-resolved offset)
FIXUP_LOCATIONS	dw	FIX_LOBYTE, FIX_OFFSET, FIX_BASE, FIX_POINTER, FIX_LOBYTE, FIX_LOADER_OFFSET, FIX_LOBYTE, FIX_LOBYTE	;@031F5
; FIXUP_BY_LOCATION: (DECODE_IN_FRAME) segment BX is in the overlay class or @OVYDATA: go to
; the handler of the fixup's location type (FIXUP_LOCATIONS, bits 2-4 of DH), which may point
; the target at its overlay stub (stub segment in BX, stub offset in CX) or make a far call or
; jump near (CHECK_FAR_CALL). Saves DI, SI and AX; every handler returns through FIX_LOBYTE.
FIXUP_BY_LOCATION:	push	di	;@03205
	push	si	;@03206
	push	ax	;@03207
	mov	ax, 1Ch	;@03208
	and	al, dh	;@0320B
	shr	ax, 1	;@0320D
	xchg	ax, di	;@0320F
	jmp	word ptr cs:FIXUP_LOCATIONS[di]	;@03210
; FIX_OFFSET: offset location: nothing for a target in @OVYDATA, for a fixup in a frame that
; is not code or overlay (GE_KIND 1 or 3), or for a target segment BX that is that frame's first
; segment; otherwise use the target's overlay stub (FIX_LOADER_OFFSET).
FIX_OFFSET:	mov	ax, word ptr ds:[OVYDATA_NAME]	;@03215
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@03218
	cmp	ax, word ptr es:[bx+SD_CLASS]	;@0321C
	je	FIX_LOBYTE	;@03220
	mov	di, word ptr ds:[RECORD_DATA_SEGMENT]	;@03222
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03226
	mov	di, word ptr es:[di]	;@0322A
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0322D
	cmp	byte ptr es:[di+GE_KIND], 1	;@03231
	je	@@1	;@03236
	cmp	byte ptr es:[di+GE_KIND], 3	;@03238
	jne	FIX_LOBYTE	;@0323D
@@1:	cmp	bx, word ptr es:[di+GE_FIRST_SEGMENT]	;@0323F
	jne	FIX_LOADER_OFFSET	;@03243
	jmp	short FIX_LOBYTE	;@03245
; FIX_POINTER: far pointer location: a target in @OVYDATA gets its stub segment
; (FIX_LOBYTE_SEGMENT); a far call or jump into the same code frame is made near (CHECK_FAR_CALL,
; done when it was); otherwise the target becomes its overlay stub (FIX_LOADER_OFFSET).
FIX_POINTER:	mov	ax, word ptr ds:[OVYDATA_NAME]	;@03247
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0324A
	cmp	ax, word ptr es:[bx+SD_CLASS]	;@0324E
	je	FIX_LOBYTE_SEGMENT	;@03252
	call	CHECK_FAR_CALL	;@03254
	jb	FIX_LOBYTE	;@03257
; FIX_LOADER_OFFSET: loader-resolved offset location, also the tail of FIX_OFFSET and
; FIX_POINTER: point the target at its overlay stub (TARGET_OFFSET): BX = the stub segment, CX =
; the external's stub offset (FIXUP_DEFAULT_OFFSET) when the word at the fixup is 0, else the
; SY_STUB_OFFSET of the overlay segment's public at the target offset (the word cleared); when
; no public is at that offset (SI = FFFFh), warn (FIXUP_OVERLAY_STUB).
FIX_LOADER_OFFSET:	call	TARGET_OFFSET	;@03259
	cmp	si, -1	;@0325C
	je	FIXUP_OVERLAY_STUB	;@0325F
; FIX_LOBYTE: low byte, high byte and unknown locations: no overlay redirection; also the
; common exit of every FIXUP_LOCATIONS handler (restores AX, SI and DI).
FIX_LOBYTE:	pop	ax	;@03261
	pop	si	;@03262
	pop	di	;@03263
	ret	;@03264
; FIX_BASE: segment (base) location: the target segment becomes its overlay stub segment
; (FIX_LOBYTE_SEGMENT); for a target in @OVYDATA BASE_FIXUP_SEGMENT is also set to FFFFh.
FIX_BASE:	mov	ax, word ptr ds:[OVYDATA_NAME]	;@03265
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@03268
	cmp	ax, word ptr es:[bx+SD_CLASS]	;@0326C
	jne	FIX_LOBYTE_SEGMENT	;@03270
	mov	word ptr ds:[BASE_FIXUP_SEGMENT], 0FFFFh	;@03272
; FIX_LOBYTE_SEGMENT: replace the target segment BX with its overlay stub segment (SG_STUB_SEGMENT) and return through FIX_LOBYTE.
FIX_LOBYTE_SEGMENT:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03278
	mov	bx, word ptr es:[bx+SG_STUB_SEGMENT]	;@0327C
	jmp	FIX_LOBYTE	;@03280
; FIXUP_OVERLAY_STUB: (FIX_LOADER_OFFSET) no public of the overlay segment is at the target
; offset: warn "No stub for fixup at <segment>:<offset>" with the fixup's own segment
; (RECORD_DATA_SEGMENT) and offset, and return through FIX_LOBYTE with the offset unchanged (BX
; is already the stub segment).
FIXUP_OVERLAY_STUB:	push	si	;@03282
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]	;@03283
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@03287
	mov	si, word ptr es:[si]	;@0328B
	mov	di, MESSAGE_NAME_1	;@0328E
	call	COPY_NAME	;@03291
	mov	ax, word ptr ds:[FIXUP_LOCAT_WORD]	;@03294
	and	ax, 3FFh	;@03297
	add	ax, word ptr ds:[DATA_RECORD_OFFSET]	;@0329A
	mov	di, MESSAGE_NAME_2	;@0329E
	push	ax	;@032A1
	mov	al, ah	;@032A2
	call	HEX_BYTE	;@032A4
	pop	ax	;@032A7
	call	HEX_BYTE	;@032A8
	mov	byte ptr [di], 0	;@032AB
	mov	ds, word ptr TABLES_SEGMENT	;@032AE
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@032B3
	push	ds	;@032B9
	mov	ax, MESSAGE_NAME_2	;@032BA
	push	ax	;@032BD
	push	ds	;@032BE
	mov	ax, MESSAGE_NAME_1	;@032BF
	push	ax	;@032C2
	mov	cx, 8	;@032C3
	push	cx	;@032C6
	mov	ax, M_NO_STUB_FOR_FIXUP	;@032C7
	push	ax	;@032CA
	call	WARNING	;@032CB
	pop	si	;@032CE
ifdef	TLINKX
	jmp	FIX_LOBYTE	;=0329F
else
	JMPN	FIX_LOBYTE	;@032CF
endif
; FIND_FP_FIXUP_NAME: (DECODE_FIXUP, NE output) for an absolute external ES:BX, look its name
; up among the nine floating-point fixup names at 460h-470h (FIARQQ .. FJCRQQ, entered by
; PREDEFINE_NAMES); when found, the target value is 0 (CX, FIXUP_TARGET_HIGH), FIXUP_FLAGS gets
; 40h and the name is kept in OVERLAY_FIXUP_TARGET, from which NE_FLOAT_OSFIXUP (called by
; P2_FIXUPP) makes an NE OS fixup for the first six names. Keeps AX, BX, SI (formerly FIND_LOCATION_KIND).
FIND_FP_FIXUP_NAME:	push	ax	;@032D1
	push	bx	;@032D2
	push	si	;@032D3
	mov	ax, word ptr es:[bx+SY_NAME]	;@032D4
	mov	si, FP_NAME_ENTRIES	;@032D8
	mov	bx, 9	;@032DB
@@1:	cmp	ax, word ptr [si]	;@032DE
	je	@@3	;@032E0
	add	si, 2	;@032E2
	dec	bx	;@032E5
	jne	@@1	;@032E6
@@2:	pop	si	;@032E8
	pop	bx	;@032E9
	pop	ax	;@032EA
	ret	;@032EB
@@3:	xor	cx, cx	;@032EC
	mov	word ptr ds:[FIXUP_TARGET_HIGH], cx	;@032EE
	or	byte ptr ds:[FIXUP_FLAGS], 40h	;@032F2
	mov	word ptr ds:[OVERLAY_FIXUP_TARGET], ax	;@032F7
	jmp	@@2	;@032FA
; DECODE_FIXUP: decode one fixup (P2_FIXUPP) or the start address (P2_MODEND): DX = the locat
; word (location in DH bits 2-4, M bit 40h, offset in the low 10 bits), SI at the fix data byte.
; Reads the frame and target (explicit or from the threads) and returns CX (high word in
; FIXUP_TARGET_HIGH) = the target value relative to the frame, BX = the frame's segment entry
; (a frame number for an absolute frame; FFFDh, with CX = SY_MODULE, for an imported target),
; DI = the fixup's offset in the record buffer, carry clear. Self-relative fixups have their
; location subtracted; DOS overlay targets are redirected to stubs (DECODE_IN_FRAME,
; FIXUP_BY_LOCATION); far calls into the same code frame are made near (CHECK_FAR_CALL) for NE
; output and in overlays; NE floating-point fixup names are marked (FIND_FP_FIXUP_NAME). Carry
; set after "Fixup overflow" or "Undefined symbol".
DECODE_FIXUP:	mov	word ptr ds:[FIXUP_LOCAT_WORD], dx	;@032FC
	xor	ax, ax	;@03300
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], ax	;@03302
	mov	word ptr ds:[FIXUP_LOCATION], ax	;@03305
ifndef	IDE
	mov	word ptr ds:[FIXUP_LOCATION+2], ax	;@03308
endif
	mov	byte ptr ds:[FIXUP_FLAGS], al	;@0330B
	mov	word ptr ds:[FIXUP_TARGET_HIGH], ax	;@0330E
	dec	ax	;@03311
	mov	word ptr ds:[FIXUP_TARGET_NAME], ax	;@03312
	mov	word ptr ds:[FIXUP_TARGET_SYMBOL], ax	;@03315
	lodsb	;@03318
	mov	ah, al	;@03319
	and	al, 0F0h	;@0331B
	js	@@2	;@0331D
	cmp	al, 30h	;@0331F
	jae	@@3	;@03321
	sub	bx, bx	;@03323
	add	bl, byte ptr [si]	;@03325
	jge	@@1	;@03327
	inc	si	;@03329
	sub	bl, 80h	;@0332A
	mov	bh, bl	;@0332D
	mov	bl, byte ptr [si]	;@0332F
@@1:	inc	si	;@03331
	mov	bp, bx	;@03332
	jmp	short @@4	;@03334
@@2:	shr	al, 1	;@03336
	shr	al, 1	;@03338
	shr	al, 1	;@0333A
	mov	bx, ax	;@0333C
	and	bx, 6	;@0333E
	mov	bp, word ptr [bx+FRAME_THREAD_INDEX]	;@03341
	shr	bx, 1	;@03345
	mov	al, byte ptr [bx+FRAME_THREAD_METHOD]	;@03347
	jmp	short @@4	;@0334B
@@3:	ja	@@4	;@0334D
	xchg	ax, bp	;@0334F
	lodsw	;@03350
	xchg	ax, bp	;@03351
@@4:	test	ah, 8	;@03352
	jne	@@6	;@03355
	test	ah, 4	;@03357
	jne	@@10	;@0335A
	and	ah, 3	;@0335C
	cmp	ah, 3	;@0335F
	je	@@8	;@03362
	sub	bx, bx	;@03364
	add	bl, byte ptr [si]	;@03366
	jge	@@5	;@03368
	inc	si	;@0336A
	sub	bl, 80h	;@0336B
	mov	bh, bl	;@0336E
	mov	bl, byte ptr [si]	;@03370
@@5:	inc	si	;@03372
	xchg	ax, cx	;@03373
	lodsw	;@03374
	xchg	ax, cx	;@03375
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@03376
	je	@@12	;@0337B
	push	word ptr [si]	;@0337D
	inc	si	;@0337F
	inc	si	;@03380
	pop	word ptr ds:[FIXUP_TARGET_HIGH]	;@03381
endif
	jmp	short @@12	;@03385
@@6:	sub	cx, cx	;@03387
	test	ah, 4	;@03389
	jne	@@7	;@0338C
	xchg	ax, cx	;@0338E
	lodsw	;@0338F
	xchg	ax, cx	;@03390
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@03391
	je	@@7	;@03396
	xchg	ax, bx	;@03398
	lodsw	;@03399
	xchg	ax, bx	;@0339A
	mov	word ptr ds:[FIXUP_TARGET_HIGH], bx	;@0339B
endif
@@7:	mov	bl, ah	;@0339F
	and	bx, 3	;@033A1
	mov	ah, byte ptr [bx+TARGET_THREAD_METHOD]	;@033A4
	shl	bx, 1	;@033A8
	mov	bx, word ptr [bx+TARGET_THREAD_INDEX]	;@033AA
	jmp	short @@12	;@033AE
@@8:	mov	bx, word ptr [si]	;@033B0
	mov	cx, word ptr [si+2]	;@033B2
	add	si, 4	;@033B5
	jmp	short @@12	;@033B8
@@9:	mov	bx, word ptr [si]	;@033BA
	add	si, 2	;@033BC
	jmp	short @@12	;@033BF
@@10:	sub	cx, cx	;@033C1
	and	ah, 3	;@033C3
	cmp	ah, 3	;@033C6
	je	@@9	;@033C9
	sub	bx, bx	;@033CB
	add	bl, byte ptr [si]	;@033CD
	jge	@@11	;@033CF
	inc	si	;@033D1
	sub	bl, 80h	;@033D2
	mov	bh, bl	;@033D5
	mov	bl, byte ptr [si]	;@033D7
@@11:	inc	si	;@033D9
@@12:	cmp	ah, 2	;@033DA
	je	@@13	;@033DD
	ja	@@14	;@033DF
	or	ah, ah	;@033E1
	je	@@16	;@033E3
	jmp	@@20	;@033E5
@@13:	jmp	@@27	;@033E8
@@14:	jmp	@@35	;@033EB
@@15:	jmp	FIXUP_OVERFLOW	;@033EE
@@16:	cmp	bx, 4000h	;@033F1
	jle	@@17	;@033F5
	jmp	@@26	;@033F7
@@17:	or	byte ptr ds:[FIXUP_FLAGS], 4	;@033FA
	cmp	bx, word ptr ds:[MODULE_SEGMENT_COUNT]	;@033FF
	ja	@@15	;@03403
	dec	bx	;@03405
	xchg	ax, bx	;@03406
	mov	ah, 0Ah	;@03407
	mul	ah	;@03409
	xchg	ax, bx	;@0340B
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@0340C
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03410
	add	cx, word ptr es:[bx+SG_OFFSET]	;@03414
ifndef	IDE
	xchg	ax, di	;@03418
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]	;@03419
	mov	ah, 0	;@0341D
	adc	word ptr ds:[FIXUP_TARGET_HIGH], ax	;@0341F
	xchg	ax, di	;@03423
endif
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@03424
	test	byte ptr es:[bx+SD_ACBP], 0E0h	;@03428
	je	@@18	;@0342D
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0342F
	mov	di, word ptr es:[bx+SG_LEADER]	;@03433
	or	byte ptr ds:[FIXUP_FLAGS], 10h	;@03437
	JMPN	@@21	;@0343C
@@18:	or	byte ptr ds:[FIXUP_FLAGS], 1	;@0343E
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh	;@03443
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03449
	mov	di, word ptr es:[bx]	;@0344D
	jmp	@@36	;@03450
@@19:	mov	bx, word ptr es:[bx]	;@03453
	push	bx	;@03456
	and	bx, 3	;@03457
	shl	bx, 1	;@0345A
	shl	bx, 1	;@0345C
	shl	bx, 1	;@0345E
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@03460
	pop	bx	;@03464
	mov	bx, word ptr es:[bx]	;@03465
	LOADTAB	es, <GROUP_TABLE_SEG>	;@03468
	mov	di, word ptr es:[bx+GE_FIRST_SEGMENT]	;@0346C
	jmp	short @@21	;@03470
@@20:	dec	bx	;@03472
	shl	bx, 1	;@03473
	shl	bx, 1	;@03475
	add	bx, word ptr ds:[MODULE_GROUP_BASE]	;@03477
	LOADTAB	es, <MODULE_GROUPS_SEG>	;@0347B
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0347F
	je	@@19	;@03484
	mov	di, word ptr es:[bx]	;@03486
	mov	bx, word ptr es:[bx+GD_FIRST_SEGMENT]	;@03489
	push	di	;@0348D
	and	di, 3	;@0348E
	shl	di, 1	;@03491
	shl	di, 1	;@03493
	shl	di, 1	;@03495
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>	;@03497
	pop	di	;@0349B
	mov	di, word ptr es:[di]	;@0349C
	mov	word ptr ds:[FRAME_GROUP_ENTRY], di	;@0349F
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@034A3
	mov	di, word ptr es:[bx]	;@034A7
	cmp	di, word ptr ds:[FRAME_GROUP_ENTRY]	;@034AA
	jne	@@24	;@034AE
	LOADTAB	es, <GROUP_TABLE_SEG>	;@034B0
	mov	di, word ptr es:[di+GE_FIRST_SEGMENT]	;@034B4
@@21:	test	dh, 40h	;@034B8
	je	@@22	;@034BB
	jmp	@@36	;@034BD
@@22:	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh	;@034C0
	push	ax	;@034C6
	mov	ax, 3FFh	;@034C7
	and	ax, dx	;@034CA
ifndef	IDE
	push	dx	;@034CC
	mov	dx, word ptr ds:[DATA_RECORD_OFFSET+2]	;@034CD
endif
	add	ax, word ptr ds:[DATA_RECORD_OFFSET]	;@034D1
ifndef	IDE
	adc	dx, 0	;@034D5
endif
	add	ax, 2	;@034D8
ifndef	IDE
	adc	dx, 0	;@034DB
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@034DE
	je	@@23	;@034E3
	add	ax, 2	;@034E5
	adc	dx, 0	;@034E8
endif
@@23:	mov	word ptr ds:[FIXUP_LOCATION], ax	;@034EB
ifndef	IDE
	mov	word ptr ds:[FIXUP_LOCATION+2], dx	;@034EE
	pop	dx	;@034F2
endif
	pop	ax	;@034F3
	jmp	@@36	;@034F4
@@24:	mov	di, word ptr es:[bx+SG_LEADER]	;@034F7
	jmp	@@21	;@034FB
@@25:	jmp	UNDEFINED_SYMBOL	;@034FD
@@26:	sub	bx, 4000h	;@03500
@@27:	dec	bx	;@03504
	shl	bx, 1	;@03505
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@03507
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@0350B
	mov	bx, word ptr es:[bx]	;@0350F
	mov	word ptr ds:[FIXUP_TARGET_SYMBOL], bx	;@03512
	push	bx	;@03516
	and	bx, 3	;@03517
	shl	bx, 1	;@0351A
	shl	bx, 1	;@0351C
	shl	bx, 1	;@0351E
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@03520
	pop	bx	;@03524
	push	word ptr es:[bx+SY_NAME]	;@03525
	pop	word ptr ds:[FIXUP_TARGET_NAME]	;@03529
	test	byte ptr es:[bx+SY_FLAGS], 10h	;@0352D
	jne	@@25	;@03532
	cmp	word ptr es:[bx], -1	;@03534
	je	@@25	;@03538
	add	cx, word ptr es:[bx+SY_OFFSET]	;@0353A
ifndef	IDE
	mov	di, word ptr es:[bx+SY_OFFSET+2]	;@0353E
	adc	word ptr ds:[FIXUP_TARGET_HIGH], di	;@03542
endif
	test	dh, 40h	;@03546
	je	@@28	;@03549
	mov	di, word ptr es:[bx+SY_STUB_OFFSET]	;@0354B
	cmp	di, -1	;@0354F
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], di	;@03552
	je	@@30	;@03556
	jmp	short @@31	;@03558
@@28:	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh	;@0355A
	push	ax	;@03560
	mov	ax, 3FFh	;@03561
	and	ax, dx	;@03564
ifndef	IDE
	push	dx	;@03566
	mov	dx, word ptr ds:[DATA_RECORD_OFFSET+2]	;@03567
endif
	add	ax, word ptr ds:[DATA_RECORD_OFFSET]	;@0356B
ifndef	IDE
	adc	dx, 0	;@0356F
endif
	add	ax, 2	;@03572
ifndef	IDE
	adc	dx, 0	;@03575
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@03578
	je	@@29	;@0357D
	add	ax, 2	;@0357F
	adc	dx, 0	;@03582
endif
@@29:	mov	word ptr ds:[FIXUP_LOCATION], ax	;@03585
ifndef	IDE
	mov	word ptr ds:[FIXUP_LOCATION+2], dx	;@03588
	pop	dx	;@0358C
endif
	pop	ax	;@0358D
@@30:	test	byte ptr es:[bx+SY_FLAGS], 20h	;@0358E
	jne	@@32	;@03593
	test	byte ptr es:[bx+SY_FLAGS], 2	;@03595
	jne	@@33	;@0359A
@@31:	mov	di, word ptr es:[bx]	;@0359C
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0359F
	mov	bx, word ptr es:[di]	;@035A3
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@035A6
	test	byte ptr es:[di+SD_ACBP], 0E0h	;@035AA
	je	@@35	;@035AF
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@035B1
	mov	di, word ptr es:[di+SG_LEADER]	;@035B5
	jmp	short @@36	;@035B9
@@32:	mov	cx, word ptr es:[bx+SY_MODULE]	;@035BB
	mov	bx, 0FFFDh	;@035BF
	jmp	DECODE_DONE	;@035C2
@@33:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@035C5
	je	@@34	;@035CA
	call	FIND_FP_FIXUP_NAME	;@035CC
@@34:	mov	bx, word ptr es:[bx]	;@035CF
@@35:	or	byte ptr ds:[FIXUP_FLAGS], 1	;@035D2
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh	;@035D7
	mov	di, bx	;@035DD
@@36:	mov	bx, bp	;@035DF
	cmp	al, 20h	;@035E1
	jbe	@@37	;@035E3
	jmp	@@50	;@035E5
@@37:	jne	@@38	;@035E8
	jmp	@@52	;@035EA
@@38:	or	al, al	;@035ED
	jne	@@44	;@035EF
	cmp	bx, 4000h	;@035F1
	jle	@@39	;@035F5
	jmp	@@51	;@035F7
@@39:	cmp	bx, word ptr ds:[MODULE_SEGMENT_COUNT]	;@035FA
	ja	@@42	;@035FE
	dec	bx	;@03600
	xchg	ax, bx	;@03601
	mov	ah, 0Ah	;@03602
	mul	ah	;@03604
	xchg	ax, bx	;@03606
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@03607
@@40:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0360B
	test	byte ptr es:[bx+SD_ACBP], 0E0h	;@0360F
	je	@@43	;@03614
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03616
	mov	bx, word ptr es:[bx+SG_LEADER]	;@0361A
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0361E
	jne	@@41	;@03623
	jmp	@@59	;@03625
@@41:	or	byte ptr ds:[FIXUP_FLAGS], 4	;@03628
	mov	ax, word ptr es:[bx+SG_OFFSET]	;@0362D
	and	al, 0F0h	;@03631
	sub	cx, ax	;@03633
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]	;@03635
	mov	ah, 0	;@03639
	sbb	word ptr ds:[FIXUP_TARGET_HIGH], ax	;@0363B
	or	byte ptr ds:[FIXUP_FLAGS], 10h	;@0363F
	jmp	@@59	;@03644
@@42:	jmp	FIXUP_OVERFLOW	;@03647
@@43:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0364A
	mov	bx, word ptr es:[bx]	;@0364E
	jmp	@@53	;@03651
@@44:	dec	bx	;@03654
	jge	@@45	;@03655
	jmp	@@49	;@03657
@@45:	shl	bx, 1	;@0365A
	shl	bx, 1	;@0365C
	add	bx, word ptr ds:[MODULE_GROUP_BASE]	;@0365E
	LOADTAB	es, <MODULE_GROUPS_SEG>	;@03662
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@03666
	je	@@48	;@0366B
	push	di	;@0366D
	mov	di, word ptr es:[bx]	;@0366E
	mov	bx, word ptr es:[bx+GD_FIRST_SEGMENT]	;@03671
	push	di	;@03675
	and	di, 3	;@03676
	shl	di, 1	;@03679
	shl	di, 1	;@0367B
	shl	di, 1	;@0367D
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>	;@0367F
	pop	di	;@03683
	mov	di, word ptr es:[di]	;@03684
	mov	word ptr ds:[FRAME_GROUP_ENTRY], di	;@03687
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0368B
	mov	di, word ptr es:[bx]	;@0368F
	cmp	di, word ptr ds:[FRAME_GROUP_ENTRY]	;@03692
	jne	@@46	;@03696
	mov	bx, di	;@03698
	pop	di	;@0369A
	jmp	@@58	;@0369B
@@46:	pop	di	;@0369E
	test	byte ptr ds:[FIXUP_FLAGS], 1	;@0369F
	je	@@47	;@036A4
	jmp	DECODE_OVERFLOW	;@036A6
@@47:	mov	bx, word ptr es:[bx]	;@036A9
	LOADTAB	es, <GROUP_TABLE_SEG>	;@036AC
	mov	bx, word ptr es:[bx+GE_FIRST_SEGMENT]	;@036B0
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@036B4
	mov	di, word ptr es:[di+SG_LEADER]	;@036B8
	or	byte ptr ds:[FIXUP_FLAGS], 4	;@036BC
	jmp	@@59	;@036C1
@@48:	mov	bx, word ptr es:[bx]	;@036C4
	push	bx	;@036C7
	and	bx, 3	;@036C8
	shl	bx, 1	;@036CB
	shl	bx, 1	;@036CD
	shl	bx, 1	;@036CF
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@036D1
	pop	bx	;@036D5
	mov	bx, word ptr es:[bx]	;@036D6
	or	byte ptr ds:[FIXUP_FLAGS], 10h	;@036D9
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@036DE
	jmp	@@58	;@036E2
@@49:	inc	bx	;@036E5
	jmp	@@45	;@036E6
@@50:	cmp	al, 40h	;@036E9
	je	@@56	;@036EB
	jb	@@53	;@036ED
	jmp	short @@55	;@036EF
@@51:	sub	bx, 4000h	;@036F1
@@52:	dec	bx	;@036F5
	shl	bx, 1	;@036F6
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@036F8
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@036FC
	mov	bx, word ptr es:[bx]	;@03700
	mov	word ptr ds:[FIXUP_TARGET_SYMBOL], bx	;@03703
	push	bx	;@03707
	and	bx, 3	;@03708
	shl	bx, 1	;@0370B
	shl	bx, 1	;@0370D
	shl	bx, 1	;@0370F
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@03711
	pop	bx	;@03715
	push	word ptr es:[bx+SY_NAME]	;@03716
	pop	word ptr ds:[FIXUP_TARGET_NAME]	;@0371A
	test	byte ptr es:[bx+SY_FLAGS], 10h	;@0371E
	jne	@@54	;@03723
	test	byte ptr es:[bx+SY_FLAGS], 2	;@03725
	mov	bx, word ptr es:[bx]	;@0372A
	jne	@@53	;@0372D
	jmp	short @@57	;@0372F
@@53:	or	byte ptr ds:[FIXUP_FLAGS], 2	;@03731
	jmp	short @@59	;@03736
@@54:	jmp	UNDEFINED_SYMBOL	;@03738
@@55:	mov	bx, di	;@0373B
	mov	al, byte ptr ds:[FIXUP_FLAGS]	;@0373D
	test	al, 1	;@03740
	jne	@@53	;@03742
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@03744
	je	@@59	;@03749
	test	al, 4	;@0374B
	je	@@59	;@0374D
	jmp	@@40	;@0374F
@@56:	test	byte ptr ds:[FIXUP_FLAGS], 1	;@03752
	jne	@@55	;@03757
	mov	bx, word ptr ds:[RECORD_DATA_SEGMENT]	;@03759
@@57:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0375D
	test	byte ptr es:[bx+SD_ACBP], 0E0h	;@03761
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03766
	mov	bx, word ptr es:[bx]	;@0376A
	je	@@53	;@0376D
@@58:	mov	di, word ptr es:[di]	;@0376F
	LOADTAB	es, <GROUP_TABLE_SEG>	;@03772
	mov	bx, word ptr es:[bx+GE_FIRST_SEGMENT]	;@03776
	test	byte ptr ds:[FIXUP_FLAGS], 1	;@0377A
	jne	@@59	;@0377F
	mov	di, word ptr es:[di+GE_FIRST_SEGMENT]	;@03781
@@59:	mov	al, byte ptr ds:[FIXUP_FLAGS]	;@03785
	test	al, 3	;@03788
	je	@@60	;@0378A
	jmp	DECODE_NO_FRAME	;@0378C
@@60:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0378F
	cmp	bx, di	;@03793
	je	@@61	;@03795
	jmp	DECODE_OTHER_FRAME	;@03797
@@61:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0379A
	je	DECODE_IN_FRAME	;@0379F
	sub	cx, word ptr ds:[FIXUP_LOCATION]	;@037A1
ifndef	IDE
	push	dx	;@037A5
	mov	dx, word ptr ds:[FIXUP_TARGET_HIGH]	;@037A6
	sbb	dx, word ptr ds:[FIXUP_LOCATION+2]	;@037AA
	mov	word ptr ds:[FIXUP_TARGET_HIGH], dx	;@037AE
	pop	dx	;@037B2
endif
	mov	al, 1Ch	;@037B3
	and	al, dh	;@037B5
	cmp	al, 0Ch	;@037B7
	je	@@62	;@037B9
	jmp	DECODE_DONE	;@037BB
@@62:	call	CHECK_FAR_CALL	;@037BE
ifdef	TLINKX
	jmp	DECODE_DONE	;=03791
else
	JMPS	DECODE_DONE	;@037C1
endif
; DECODE_IN_FRAME: (part of DECODE_FIXUP, DOS output) the target lies in the frame of the
; frame segment BX (BX is the target segment, or DECODE_OTHER_FRAME accepted the distance):
; subtract the location (FIXUP_LOCATION, 0 unless the fixup is self-relative); a self-relative
; fixup whose own frame (RECORD_DATA_SEGMENT) is not within 64K above BX's frame overflows.
; With /3 FIXUP_DEFAULT_OFFSET becomes FFFFh. When segment BX is in @OVYDATA, or is in the
; overlay class and FIXUP_DEFAULT_OFFSET is not FFFFh (0 for a segment or group target, the
; stub offset of an external), go through FIXUP_BY_LOCATION, first ADD_FRAME_BASE when AL bit 2
; is set (FIXUP_FLAGS bit 2 on the entry from DECODE_FIXUP) and SG_OFFSET & FFF0h is nonzero.
; Ends at DECODE_DONE. Entered from DECODE_OTHER_FRAME's other-frame path ES is still
; GROUP_TABLE_SEG, so the 64K check then reads the wrong table (original bug) (formerly DECODE_SELF_RELATIVE).
DECODE_IN_FRAME:	sub	cx, word ptr ds:[FIXUP_LOCATION]	;@037C4
ifdef	IDE
	cmp	word ptr ds:[FIXUP_LOCATION], 0	;+28B4
else
	push	dx	;@037C8
	mov	dx, word ptr ds:[FIXUP_TARGET_HIGH]	;@037C9
	sbb	dx, word ptr ds:[FIXUP_LOCATION+2]	;@037CD
	mov	word ptr ds:[FIXUP_TARGET_HIGH], dx	;@037D1
	pop	dx	;@037D5
	push	dx	;@037D6
	mov	dx, word ptr ds:[FIXUP_LOCATION]	;@037D7
	or	dx, word ptr ds:[FIXUP_LOCATION+2]	;@037DB
	pop	dx	;@037DF
endif
ifdef	IDE
	je	@@2	;+28B9
else
	je	@@1	;@037E0
endif
	push	di	;@037E2
	push	bx	;@037E3
	mov	di, word ptr es:[bx]	;@037E4
	mov	bx, word ptr ds:[RECORD_DATA_SEGMENT]	;@037E7
	mov	bx, word ptr es:[bx]	;@037EB
	LOADTAB	es, <GROUP_TABLE_SEG>	;@037EE
	mov	bx, word ptr es:[bx+GE_PARAGRAPH]	;@037F2
	mov	di, word ptr es:[di+GE_PARAGRAPH]	;@037F6
	sub	bx, di	;@037FA
	cmp	bx, 1000h	;@037FC
	pop	bx	;@03800
	pop	di	;@03801
ifdef	IDE
	jb	@@2	;+28E1
else
	jb	@@1	;@03802
endif
	jmp	DECODE_OVERFLOW	;@03804
@@1:
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@03807
	je	@@2	;@0380C
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh	;@0380E
endif
@@2:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@03814
	mov	di, word ptr es:[bx+SD_CLASS]	;@03818
	cmp	di, word ptr ds:[OVYDATA_NAME]	;@0381C
	je	@@3	;@03820
	cmp	word ptr ds:[FIXUP_DEFAULT_OFFSET], -1	;@03822
	je	DECODE_DONE	;@03827
	mov	di, word ptr es:[bx+SD_CLASS]	;@03829
	cmp	di, word ptr ds:[OVERLAY_CLASS_NAME]	;@0382D
	je	@@3	;@03831
	cmp	di, word ptr ds:[OVYDATA_NAME]	;@03833
	jne	DECODE_DONE	;@03837
@@3:	test	al, 4	;@03839
	je	@@4	;@0383B
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0383D
	test	word ptr es:[bx+SG_OFFSET], 0FFF0h	;@03841
	je	@@4	;@03847
	call	ADD_FRAME_BASE	;@03849
@@4:	call	FIXUP_BY_LOCATION	;@0384C
; DECODE_DONE: DI = the fixup's offset in the record buffer, carry clear.
DECODE_DONE:	mov	di, 3FFh	;@0384F
	and	di, dx	;@03852
	clc	;@03854
	ret	;@03855
; ADD_FRAME_BASE: (DECODE_IN_FRAME, overlay segment BX) segment BX starts past the first
; paragraph of its frame: when the frame (SG_FRAME) is not a data frame (GE_KIND 1 or more),
; add the paragraph part of the segment's offset (SG_OFFSET & FFF0h, SG_OFFSET_HI into
; FIXUP_TARGET_HIGH) to CX, clear FIXUP_FLAGS bit 2 and continue with the frame's first segment
; in BX; in a data frame (GE_KIND 0) drop the return address and report a fixup overflow
; (DECODE_OVERFLOW).
ADD_FRAME_BASE:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03856
	mov	di, word ptr es:[bx]	;@0385A
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0385D
	cmp	byte ptr es:[di+GE_KIND], 1	;@03861
	jb	@@1	;@03866
	and	byte ptr ds:[FIXUP_FLAGS], 0FBh	;@03868
	mov	di, word ptr es:[di+GE_FIRST_SEGMENT]	;@0386D
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03871
	mov	ax, word ptr es:[bx+SG_OFFSET]	;@03875
	and	al, 0F0h	;@03879
	add	cx, ax	;@0387B
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]	;@0387D
	mov	ah, 0	;@03881
	adc	word ptr ds:[FIXUP_TARGET_HIGH], ax	;@03883
	mov	bx, di	;@03887
	ret	;@03889
@@1:	pop	di	;@0388A
; DECODE_OVERFLOW: the fixup does not fit (FIXUP_OVERFLOW).
DECODE_OVERFLOW:	jmp	FIXUP_OVERFLOW	;@0388B
; DECODE_NO_FRAME: the target or the frame is absolute (FIXUP_FLAGS bit 0 target, bit 1
; frame): an absolute frame with a relocatable target is a fixup overflow (DECODE_OVERFLOW);
; otherwise the value in CX stands (DECODE_DONE). Clears BP.
DECODE_NO_FRAME:	sub	bp, bp	;@0388E
	and	al, 3	;@03890
	cmp	al, 2	;@03892
	je	DECODE_OVERFLOW	;@03894
	jmp	DECODE_DONE	;@03896
; DECODE_SAME_FRAME: target and frame are one segment: subtract the location (nothing refers
; to this entry).
DECODE_SAME_FRAME:	cmp	bx, di	;@03898
	jne	DECODE_OTHER_FRAME	;@0389A
	sub	cx, word ptr ds:[FIXUP_LOCATION]	;@0389C
ifndef	IDE
	push	dx	;@038A0
	mov	dx, word ptr ds:[FIXUP_TARGET_HIGH]	;@038A1
	sbb	dx, word ptr ds:[FIXUP_LOCATION+2]	;@038A5
	mov	word ptr ds:[FIXUP_TARGET_HIGH], dx	;@038A9
	pop	dx	;@038AD
endif
	jmp	DECODE_DONE	;@038AE
; DECODE_OTHER_FRAME: the target segment DI is not the frame segment BX: a fixup overflow for NE
; output or when the target is an overlay segment (SG_STUB_SEGMENT not FFFFh); in the same frame
; allowed when the target starts at or above the frame segment; in another frame the paragraph
; distance is added to CX, allowed when the frame starts at or below the target within 64K
; (ES is left at GROUP_TABLE_SEG). Allowed fixups go on at DECODE_IN_FRAME.
DECODE_OTHER_FRAME:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@038B0
	jne	DECODE_OVERFLOW	;@038B5
	cmp	word ptr es:[di+SG_STUB_SEGMENT], -1	;@038B7
	jne	DECODE_OVERFLOW	;@038BC
	mov	ax, word ptr es:[bx]	;@038BE
	cmp	ax, word ptr es:[di]	;@038C1
	jne	@@2	;@038C4
	mov	ax, word ptr es:[di+SG_OFFSET]	;@038C6
	sub	ax, word ptr es:[bx+SG_OFFSET]	;@038CA
	mov	al, byte ptr es:[di+SG_OFFSET_HI]	;@038CE
	sbb	al, byte ptr es:[bx+SG_OFFSET_HI]	;@038D2
	jb	@@1	;@038D6
	jmp	DECODE_IN_FRAME	;@038D8
@@1:	add	cx, word ptr es:[bx+SG_OFFSET]	;@038DB
	sub	cx, word ptr es:[di+SG_OFFSET]	;@038DF
	adc	cl, byte ptr es:[bx+SG_OFFSET_HI]	;@038E3
	sbb	cl, byte ptr es:[di+SG_OFFSET_HI]	;@038E7
	jmp	DECODE_OVERFLOW	;@038EB
@@2:	push	bx	;@038ED
	push	di	;@038EE
	mov	di, word ptr es:[di]	;@038EF
	mov	bx, word ptr es:[bx]	;@038F2
	LOADTAB	es, <GROUP_TABLE_SEG>	;@038F5
	mov	ax, word ptr es:[di+GE_PARAGRAPH]	;@038F9
	sub	ax, word ptr es:[bx+GE_PARAGRAPH]	;@038FD
	pop	di	;@03901
	pop	bx	;@03902
	test	ah, 0F0h	;@03903
	jne	DECODE_OVERFLOW	;@03906
	shl	ax, 1	;@03908
	shl	ax, 1	;@0390A
	shl	ax, 1	;@0390C
	shl	ax, 1	;@0390E
	add	cx, ax	;@03910
	jb	@@3	;@03912
	jmp	DECODE_IN_FRAME	;@03914
@@3:	jmp	DECODE_OVERFLOW	;@03917
; FIXUP_OVERFLOW: report a fixup whose value does not fit ("Fixup overflow at ...").
FIXUP_OVERFLOW:	push	dx	;@0391A
	push	si	;@0391B
	push	di	;@0391C
	push	cx	;@0391D
	xor	dx, dx	;@0391E
	mov	ax, word ptr ds:[FIXUP_LOCAT_WORD]	;@03920
	and	ax, 3FFh	;@03923
	add	ax, word ptr ds:[DATA_RECORD_OFFSET]	;@03926
	adc	dx, word ptr ds:[DATA_RECORD_OFFSET+2]	;@0392A
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]	;@0392E
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03932
	sub	ax, word ptr es:[si+SG_OFFSET]	;@03936
	sbb	dl, byte ptr es:[si+SG_OFFSET_HI]	;@0393A
	push	ax	;@0393E
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@0393F
	je	@@1	;@03944
	push	dx	;@03946
endif
@@1:	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]	;@03947
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0394B
	mov	si, word ptr es:[si]	;@0394F
	mov	di, MESSAGE_NAME_3	;@03952
	call	COPY_NAME	;@03955
	mov	ax, MESSAGE_NAME_3	;@03958
	push	ds	;@0395B
	push	ax	;@0395C
	mov	ax, offset FORMAT_16	;@0395D
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@03960
	je	@@2	;@03965
	mov	ax, offset FORMAT_32	;@03967
endif
@@2:	push	cs	;@0396A
	push	ax	;@0396B
	mov	ax, MESSAGE_NAME_1	;@0396C
	push	ds	;@0396F
	push	ax	;@03970
	push	cs	;@03971
	call	FORMAT	;@03972
	mov	si, word ptr ds:[FIXUP_TARGET_NAME]	;@03975
	inc	si	;@03979
	je	@@3	;@0397A
	dec	si	;@0397C
	mov	di, MESSAGE_NAME_2	;@0397D
	call	COPY_NAME	;@03980
	add	sp, 4	;@03983
	jmp	short @@6	;@03986
@@3:	pop	ax	;@03988
	mov	dx, word ptr ds:[FIXUP_TARGET_HIGH]	;@03989
	add	ax, word ptr ds:[FIXUP_LOCATION]	;@0398D
ifndef	IDE
	adc	dx, word ptr ds:[FIXUP_LOCATION+2]	;@03991
endif
	pop	si	;@03995
	push	ax	;@03996
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@03997
	je	@@4	;@0399C
	push	dx	;@0399E
endif
@@4:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0399F
	mov	si, word ptr es:[si]	;@039A3
	mov	di, MESSAGE_NAME_3	;@039A6
	call	COPY_NAME	;@039A9
	mov	ax, MESSAGE_NAME_3	;@039AC
	push	ds	;@039AF
	push	ax	;@039B0
	mov	ax, offset FORMAT_16	;@039B1
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@039B4
	je	@@5	;@039B9
	mov	ax, offset FORMAT_32	;@039BB
endif
@@5:	push	cs	;@039BE
	push	ax	;@039BF
	push	ds	;@039C0
	mov	ax, MESSAGE_NAME_2	;@039C1
	push	ax	;@039C4
	push	cs	;@039C5
	call	FORMAT	;@039C6
@@6:	mov	ax, MESSAGE_NAME_2	;@039C9
	push	ds	;@039CC
	push	ax	;@039CD
	mov	ax, MESSAGE_NAME_1	;@039CE
	push	ds	;@039D1
	push	ax	;@039D2
	mov	ax, 8	;@039D3
	push	ax	;@039D6
	mov	ax, M_FIXUP_OVERFLOW	;@039D7
	push	ax	;@039DA
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@039DB
	call	ERROR	;@039E1
	pop	si	;@039E4
	pop	dx	;@039E5
	jmp	short RETURN_CARRY	;@039E6
; UNDEFINED_SYMBOL: (DECODE_FIXUP) the fixup's target or frame external ES:BX is not defined:
; report "Undefined symbol" (demangled for a name starting with @) the first time only
; (SYF_UNDEF_REPORTED), and return with carry set.
UNDEFINED_SYMBOL:	test	byte ptr es:[bx+SY_FLAGS], 40h	;@039E8
	jne	RETURN_CARRY	;@039ED
	or	byte ptr es:[bx+SY_FLAGS], 40h	;@039EF
	mov	bx, word ptr ds:[FIXUP_TARGET_NAME]	;@039F4
	push	bx	;@039F8
	push	si	;@039F9
	mov	si, bx	;@039FA
	mov	di, MESSAGE_NAME_1	;@039FC
	push	ds	;@039FF
	push	di	;@03A00
	push	si	;@03A01
	and	si, 3	;@03A02
	shl	si, 1	;@03A05
	shl	si, 1	;@03A07
	shl	si, 1	;@03A09
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@03A0B
	pop	si	;@03A0F
	cmp	byte ptr es:[si+NM_TEXT], 40h	;@03A10
	je	@@1	;@03A15
	call	COPY_NAME	;@03A17
	jmp	short @@2	;@03A1A
@@1:	call	DEMANGLE_NAME	;@03A1C
@@2:	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@03A1F
	mov	cx, 4	;@03A25
	push	cx	;@03A28
	mov	ax, M_UNDEFINED_SYMBOL	;@03A29
	push	ax	;@03A2C
	call	ERROR	;@03A2D
	pop	si	;@03A30
	pop	bx	;@03A31
; RETURN_CARRY: return with carry set: the error exit of FIXUP_OVERFLOW and UNDEFINED_SYMBOL
; (P2_FIXUPP then skips the fixup; P2_MODEND does not test it).
RETURN_CARRY:	stc	;@03A32
	ret	;@03A33
; COMPARE_DEBUG_KEYS: the sort comparison for debug entries: the words at ES:SI and ES:DI
; (segment 375h), equal keys ordered by address.
COMPARE_DEBUG_KEYS:	push	ax	;@03A34
	push	es	;@03A35
	mov	es, word ptr ds:[CORRELATION_PTR+2]	;@03A36
	mov	ax, word ptr es:[si]	;@03A3A
	cmp	ax, word ptr es:[di]	;@03A3D
	jne	@@1	;@03A40
	cmp	si, di	;@03A42
@@1:	pop	es	;@03A44
	pop	ax	;@03A45
	ret	;@03A46
; FINISH_MODULE_DEBUG: (MODEND_DEBUG, when DEBUG_INFO_WANTED) finish the module's debug
; information: flush the kept local symbols (SORT_DEBUG_ENTRIES); fill the module record at
; 2A0h with its first symbol and symbol count (from MODULE_FIRST_SYMBOL) and its correlation
; count, and write it; with class data write the 8-byte record at 2B0h (overload and class
; counts) and move MODULE_CLASS_BASE on; move MODULE_TYPE_BASE and DEBUG_TYPES_POS past the
; module's types; sort the line correlations by debug segment (COMPARE_DEBUG_KEYS), set each
; segment's DSG_CORREL_INDEX and DSG_CORREL_COUNT and write them; sort the COMENT EEh coverage
; records by segment (COMPARE_KEYS) and write their offsets (COVERAGE_OFFSETS_POS), with each
; segment's first offset number in the coverage segment table (COVERAGE_SEGMENTS_POS).
FINISH_MODULE_DEBUG:	push	bp	;@03A47
	call	SORT_DEBUG_ENTRIES	;@03A48
	mov	bx, DEBUG_MOD_SYMBOL_INDEX-4	;@03A4B
	mov	di, DEBUG_NAMES_POOL_SIZE-4	;@03A4E
	mov	cx, word ptr ds:[MODULE_FIRST_SYMBOL]	;@03A51
	mov	ax, word ptr [di+DH_SYMBOLS_COUNT]	;@03A55
	inc	ax	;@03A58
	jcxz	@@1	;@03A59
	sub	ax, cx	;@03A5B
	xchg	ax, cx	;@03A5D
	jmp	short @@2	;@03A5E
@@1:	xor	cx, cx	;@03A60
@@2:	mov	word ptr [bx+DM_SYMBOL_INDEX], ax	;@03A62
	mov	word ptr [bx+DM_SYMBOL_COUNT], cx	;@03A65
	mov	ax, word ptr ds:[DEBUG_MOD_SYMBOL_COUNT]	;@03A68
	and	ax, ax	;@03A6B
	jne	@@3	;@03A6D
	mov	word ptr ds:[DEBUG_MOD_SYMBOL_INDEX], ax	;@03A6F
@@3:	mov	si, word ptr ds:[CORRELATION_COUNT]	;@03A72
	mov	word ptr ds:[DEBUG_MOD_CORR_COUNT], si	;@03A76
	mov	si, DEBUG_MOD_SYMBOL_INDEX-4	;@03A7A
	mov	cx, 10h	;@03A7D
	mov	bp, OVERLAY_INT_INSTRUCTION+2	;@03A80
	mov	bx, DEBUG_SYMBOL_NEXT_POS+4	;@03A83
	call	WRITE_AT	;@03A86
	cmp	word ptr ds:[DEBUG_CLASSES_COPY], 0	;@03A89
	je	@@4	;@03A8E
	mov	si, DEBUG_MODEXT_RECORD	;@03A90
	mov	ax, word ptr ds:[MODULE_OVERLOAD_COUNT]	;@03A93
	mov	word ptr [si+DMX_OVERLOAD_COUNT], ax	;@03A96
	mov	ax, word ptr ds:[MODULE_CLASS_COUNT]	;@03A99
	mov	word ptr [si+DMX_CLASS_COUNT], ax	;@03A9C
	add	word ptr ds:[MODULE_CLASS_BASE], ax	;@03A9F
	mov	cx, 8	;@03AA3
	mov	bp, OVERLAY_INT_INSTRUCTION+2	;@03AA6
	mov	bx, DEBUG_SCOPE_CLASSES_POS+4	;@03AA9
	call	WRITE_AT	;@03AAC
@@4:	mov	ax, word ptr ds:[DEBUG_TYPES_COUNT]	;@03AAF
	sub	ax, 17h	;@03AB2
	mov	bx, word ptr ds:[MODULE_TYPE_BASE]	;@03AB5
	mov	word ptr ds:[MODULE_TYPE_BASE], ax	;@03AB9
	sub	ax, bx	;@03ABC
	xor	dx, dx	;@03ABE
	shl	ax, 1	;@03AC0
	rcl	dx, 1	;@03AC2
	shl	ax, 1	;@03AC4
	rcl	dx, 1	;@03AC6
	shl	ax, 1	;@03AC8
	rcl	dx, 1	;@03ACA
	add	word ptr ds:[DEBUG_TYPES_POS], ax	;@03ACC
	adc	word ptr ds:[DEBUG_TYPES_POS_HIGH], dx	;@03AD0
	cmp	word ptr ds:[MODULE_DEBUG_SEGMENTS], 0	;@03AD4
	jne	@@5	;@03AD9
	jmp	@@12	;@03ADB
@@5:	cmp	word ptr ds:[CORRELATION_COUNT], 0	;@03ADE
	jne	@@6	;@03AE3
	jmp	@@12	;@03AE5
@@6:	mov	cx, word ptr ds:[CORRELATION_COUNT]	;@03AE8
	cmp	cx, 1	;@03AEC
	jbe	@@7	;@03AEF
	shl	cx, 1	;@03AF1
	mov	bp, offset COMPARE_DEBUG_KEYS	;@03AF3
	mov	es, word ptr ds:[CORRELATION_INDEX_PTR+2]	;@03AF6
	call SORT	;@03AFA
@@7:	mov	ax, word ptr ds:[DEBUG_CORRELATIONS_COUNT]	;@03AFD
	inc	ax	;@03B00
	mov	cx, word ptr ds:[CORRELATION_COUNT]	;@03B01
	add	word ptr ds:[DEBUG_CORRELATIONS_COUNT], cx	;@03B05
	xor	si, si	;@03B09
@@8:	mov	es, word ptr ds:[CORRELATION_INDEX_PTR+2]	;@03B0B
	mov	di, word ptr es:[si]	;@03B0F
	mov	es, word ptr ds:[CORRELATION_PTR+2]	;@03B12
	mov	bx, word ptr es:[di]	;@03B16
	mov	bp, bx	;@03B19
	dec	bx	;@03B1B
	shl	bx, 1	;@03B1C
	shl	bx, 1	;@03B1E
	shl	bx, 1	;@03B20
	shl	bx, 1	;@03B22
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@03B24
	mov	word ptr es:[bx+DSG_CORREL_INDEX], ax	;@03B28
	mov	es, word ptr ds:[CORRELATION_PTR+2]	;@03B2C
	push	ds	;@03B30
	mov	ds, word ptr ds:[CORRELATION_INDEX_PTR+2]	;@03B31
	mov	dx, 1	;@03B35
	dec	cx	;@03B38
	je	@@10	;@03B39
@@9:	inc	si	;@03B3B
	inc	si	;@03B3C
	mov	di, word ptr [si]	;@03B3D
	cmp	bp, word ptr es:[di]	;@03B3F
	jne	@@10	;@03B42
	inc	dx	;@03B44
	loop	@@9	;@03B45
@@10:	pop	ds	;@03B47
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@03B48
	mov	word ptr es:[bx+DSG_CORREL_COUNT], dx	;@03B4C
	add	ax, dx	;@03B50
	inc	cx	;@03B52
	loop	@@8	;@03B53
	mov	cx, word ptr ds:[CORRELATION_COUNT]	;@03B55
	xor	bx, bx	;@03B59
@@11:	push	bx	;@03B5B
	push	cx	;@03B5C
	mov	es, word ptr ds:[CORRELATION_INDEX_PTR+2]	;@03B5D
	mov	si, word ptr es:[bx]	;@03B61
	mov	cx, 8	;@03B64
	mov	bx, DEBUG_CLASSES_POS-4	;@03B67
	mov	bp, CORRELATION_INDEX_PTR-2	;@03B6A
	call	WRITE_AT	;@03B6D
	pop	cx	;@03B70
	pop	bx	;@03B71
	add	bx, 2	;@03B72
	loop	@@11	;@03B75
@@12:	mov	cx, word ptr ds:[MODULE_DEBUG_BLOCK_COUNT]	;@03B77
	jcxz	@@13	;@03B7B
	jmp	short @@14	;@03B7D
@@13:	jmp	@@18	;@03B7F
@@14:	xor	si, si	;@03B82
	xor	di, di	;@03B84
	push	cx	;@03B86
@@15:	mov	es, word ptr ds:[COVERAGE_INDEX_PTR+2]	;@03B87
	mov	word ptr es:[di], si	;@03B8B
	mov	es, word ptr ds:[COVERAGE_BUFFER_PTR+2]	;@03B8E
	mov	dx, word ptr es:[si+CV_COUNT]	;@03B92
	shl	dx, 1	;@03B96
	add	si, 4	;@03B98
	add	si, dx	;@03B9B
	inc	di	;@03B9D
	inc	di	;@03B9E
	loop	@@15	;@03B9F
	pop	cx	;@03BA1
	push	cx	;@03BA2
	mov	bp, offset COMPARE_KEYS	;@03BA3
	shl	cx, 1	;@03BA6
	mov	es, word ptr ds:[COVERAGE_INDEX_PTR+2]	;@03BA8
	call SORT	;@03BAC
	pop	cx	;@03BAF
	xor	di, di	;@03BB0
	mov	dx, 0FFFFh	;@03BB2
@@16:	push	cx	;@03BB5
	mov	es, word ptr ds:[COVERAGE_INDEX_PTR+2]	;@03BB6
	mov	si, word ptr es:[di]	;@03BBA
	mov	es, word ptr ds:[COVERAGE_BUFFER_PTR+2]	;@03BBD
	mov	bx, word ptr es:[si]	;@03BC1
	cmp	bx, dx	;@03BC4
	je	@@17	;@03BC6
	push	si	;@03BC8
	mov	dx, bx	;@03BC9
	push	dx	;@03BCB
	call	FIND_DEBUG_SEGMENT	;@03BCC
	xor	dx, dx	;@03BCF
	mov	ax, si	;@03BD1
	mov	bx, 10h	;@03BD3
	div	bx	;@03BD6
	shl	ax, 1	;@03BD8
	mov	bx, OVERLAY_INT_INSTRUCTION+2	;@03BDA
	mov	si, COVERAGE_OFFSET_INDEX	;@03BDD
	mov	dx, word ptr ds:[COVERAGE_SEGMENTS_POS+2]	;@03BE0
	add	ax, word ptr ds:[COVERAGE_SEGMENTS_POS]	;@03BE4
	mov	cx, 2	;@03BE8
	push	di	;@03BEB
	call IMAGE_WRITE_FAR	;@03BEC
	pop	di	;@03BEF
	pop	dx	;@03BF0
	pop	si	;@03BF1
@@17:	push	dx	;@03BF2
	inc	si	;@03BF3
	inc	si	;@03BF4
	mov	es, word ptr ds:[COVERAGE_BUFFER_PTR+2]	;@03BF5
	mov	cx, word ptr es:[si]	;@03BF9
	add	word ptr ds:[COVERAGE_OFFSET_INDEX], cx	;@03BFC
	shl	cx, 1	;@03C00
	inc	si	;@03C02
	inc	si	;@03C03
	mov	bx, COVERAGE_INDEX_PTR-2	;@03C04
	mov	dx, word ptr ds:[COVERAGE_OFFSETS_POS+2]	;@03C07
	mov	ax, word ptr ds:[COVERAGE_OFFSETS_POS]	;@03C0B
	add	word ptr ds:[COVERAGE_OFFSETS_POS], cx	;@03C0E
	adc	word ptr ds:[COVERAGE_OFFSETS_POS+2], 0	;@03C12
	push	di	;@03C17
	call IMAGE_WRITE_FAR	;@03C18
	pop	di	;@03C1B
	pop	dx	;@03C1C
	pop	cx	;@03C1D
	inc	di	;@03C1E
	inc	di	;@03C1F
	loop	@@16	;@03C20
	mov	word ptr ds:[COVERAGE_BUFFER_PTR], 0	;@03C22
@@18:	pop	bp	;@03C28
	ret	;@03C29
; P2_MODEND: pass 2, MODEND (8Ah): flush the held data; take the program start address from the
; first module whose MODEND gives one (type byte C1h while EXE_INITIAL_CS is FFFFh): error if it lies
; in an overlay, set EXE_INITIAL_IP/CS and START_IP/CS (NE: segment number; else frame paragraph);
; for COM output a nonzero segment, or an IP other than 100h with a .COM name, is fatal (COM_BAD_ENTRY).
; Then BAD_ENTRY_OFFSET, MODEND_DEBUG and MODEND_NEXT_MODULE follow.
P2_MODEND:	inc	byte ptr ds:[MODULE_NESTING]	;@03C2A
	call	P2_FLUSH_DATA	;@03C2E
	mov	al, byte ptr [si]	;@03C31
	cmp	al, 0C1h	;@03C33
ifdef	IDE
	jne	@@6	;+2D0E
	cmp	word ptr ds:[EXE_INITIAL_CS], 0FFFFh	;+2D10
	jne	@@6	;+2D15
else
	je	@@1	;@03C35
	jmp	MODEND_DEBUG	;@03C37
@@1:	cmp	word ptr ds:[EXE_INITIAL_CS], -1	;@03C3A
	je	@@2	;@03C3F
	jmp	MODEND_DEBUG	;@03C41
endif
@@2:	inc	si	;@03C44
	mov	dx, 0CC00h	;@03C45
	call	DECODE_FIXUP	;@03C48
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@03C4B
	push	si	;@03C4F
	mov	si, bx	;@03C50
	call	SEGMENT_KIND	;@03C52
	pop	si	;@03C55
	cmp	al, 2	;@03C56
	jl	@@3	;@03C58
	xor	cx, cx	;@03C5A
	push	cx	;@03C5C
	mov	ax, M_ENTRY_IN_OVERLAY	;@03C5D
	push	ax	;@03C60
	call	ERROR	;@03C61
@@3:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03C64
	mov	ax, word ptr es:[bx+SG_OFFSET]	;@03C68
	mov	bx, word ptr es:[bx]	;@03C6C
	LOADTAB	es, <GROUP_TABLE_SEG>	;@03C6F
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@03C73
	je	@@4	;@03C78
	mov	bx, word ptr es:[bx+GE_NUMBER]	;@03C7A
	jmp	short @@5	;@03C7E
@@4:	mov	bx, word ptr es:[bx+GE_PARAGRAPH]	;@03C80
	test	byte ptr ds:[FIXUP_FLAGS], 4	;@03C84
	je	@@5	;@03C89
	push	cx	;@03C8B
	mov	cl, 4	;@03C8C
	shr	ax, cl	;@03C8E
	add	bx, ax	;@03C90
	pop	cx	;@03C92
@@5:	mov	word ptr ds:[EXE_INITIAL_IP], cx	;@03C93
	mov	word ptr ds:[EXE_INITIAL_CS], bx	;@03C97
	mov	word ptr ds:[START_IP], cx	;@03C9B
	mov	word ptr ds:[START_CS], bx	;@03C9F
@@6:
ifdef	IDE
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;+2D88
else
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@03CA3
endif
ifdef	IDE
MODEND_DEBUG:
else
	jne	BAD_ENTRY_OFFSET	;@03CA8
	and	bx, bx	;@03CAA
	jne	COM_BAD_ENTRY	;@03CAC
	cmp	cx, 100h	;@03CAE
	je	BAD_ENTRY_OFFSET	;@03CB2
	call	IS_COM_OUTPUT	;@03CB4
	jne	BAD_ENTRY_OFFSET	;@03CB7
; COM_BAD_ENTRY: a COM file's entry point must be 100h in the first segment.
COM_BAD_ENTRY:	xor	ax, ax	;@03CB9
	push	ax	;@03CBB
	mov	ax, M_COM_BAD_ENTRY	;@03CBC
	push	ax	;@03CBF
	call FATAL	;@03CC0
; BAD_ENTRY_OFFSET: (P2_MODEND, after a start address is taken) error "Invalid entry point offset"
; when the start address's offset in its frame does not fit 16 bits (FIXUP_TARGET_HIGH nonzero);
; sets LINK_ERROR_FLAGS value 1 (bad start address) and goes on.
BAD_ENTRY_OFFSET:	cmp	word ptr ds:[FIXUP_TARGET_HIGH], 0	;@03CC3
	je	MODEND_DEBUG	;@03CC8
	xor	ax, ax	;@03CCA
	push	ax	;@03CCC
	mov	ax, M_BAD_ENTRY_OFFSET	;@03CCD
	push	ax	;@03CD0
	call ERROR	;@03CD1
	or	byte ptr ds:[LINK_ERROR_FLAGS], 1	;@03CD4
; MODEND_DEBUG: (pass 2, MODEND) finish the module's debug information when it has any (14h).
MODEND_DEBUG:	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@03CD9
endif
	je	MODEND_NEXT_MODULE	;@03CDE
	call	FINISH_MODULE_DEBUG	;@03CE0
; MODEND_NEXT_MODULE: (pass 2, end of a module: after MODEND, or from P2_THEADR's skip of an
; unlinked module) where reading goes next: returns for a module not from a library
; (MODULE_ORIGIN 0); for a library module skips the zero padding after the MODEND and reads on
; (NEXT_RECORD), or, with MODULE_ORIGIN 2 and the module not linked (MD_LINK_ORDER below 2),
; seeks to the next linked module (SEEK_NEXT_LINKED_MODULE) (formerly MODEND_START).
MODEND_NEXT_MODULE:	cmp	byte ptr ds:[MODULE_ORIGIN], 1	;@03CE3
	jb	@@4	;@03CE8
	je	@@1	;@03CEA
	mov	di, word ptr ds:[CURRENT_MODULE]	;@03CEC
	push	di	;@03CF0
	and	di, 3	;@03CF1
	shl	di, 1	;@03CF4
	shl	di, 1	;@03CF6
	shl	di, 1	;@03CF8
	LOADSEG	es, <di+MODULE_POOL_SEGMENTS>	;@03CFA
	pop	di	;@03CFE
	cmp	word ptr es:[di+MD_LINK_ORDER], 2	;@03CFF
	jae	@@1	;@03D04
	mov	di, word ptr ds:[PASS2_MODULE]	;@03D06
	jmp SEEK_NEXT_LINKED_MODULE	;@03D0A
@@1:	mov	si, word ptr ds:[RECORD_END]	;@03D0D
	inc	si	;@03D11
	push	ds	;@03D12
	pop	es	;@03D13
@@2:	mov	cx, word ptr ds:[INPUT_BUFFER_END]	;@03D14
	sub	cx, si	;@03D18
	cmp	cx, 2	;@03D1A
	jae	@@3	;@03D1D
	call REFILL_INPUT	;@03D1F
	jmp	@@2	;@03D22
@@3:	sub	ax, ax	;@03D24
	mov	di, si	;@03D26
	shr	cx, 1	;@03D28
	repe scasw	;@03D2A
	mov	si, di	;@03D2C
	je	@@2	;@03D2E
	dec	si	;@03D30
	dec	si	;@03D31
	cmp	byte ptr [si], 1	;@03D32
	adc	si, ax	;@03D35
	jmp NEXT_RECORD	;@03D37
@@4:	ret	;@03D3A
; WRITE_LINE_NUMBERS: the line numbers of a LINNUM record (4 bytes each), written to the debug
; information; writes a source file entry first (named after the module) when
; CURRENT_SOURCE_FILE (39Bh) is FFFFh.
WRITE_LINE_NUMBERS:	push	si	;@03D3B
	cmp	word ptr ds:[CURRENT_SOURCE_FILE], -1	;@03D3C
	jne	@@1	;@03D41
	push	ax	;@03D43
	push	cx	;@03D44
	push	dx	;@03D45
	push	si	;@03D46
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh	;@03D47
	mov	ax, word ptr ds:[MODULE_NAME_ENTRY]	;@03D4D
	call	WRITE_SOURCE_ENTRY	;@03D50
	pop	si	;@03D53
	pop	dx	;@03D54
	pop	cx	;@03D55
	pop	ax	;@03D56
@@1:	push	bx	;@03D57
	mov	bx, word ptr ds:[RECORD_END]	;@03D58
	sub	bx, si	;@03D5C
	shr	bx, 1	;@03D5E
	shr	bx, 1	;@03D60
	or	dx, dx	;@03D62
	je	@@2	;@03D64
	add	sp, 2	;@03D66
	cmp	dx, word ptr ds:[LAST_LINNUM_SEGMENT]	;@03D69
	jne	@@3	;@03D6D
	mov	si, word ptr ds:[CORRELATION_FILL]	;@03D6F
	sub	si, 8	;@03D73
	mov	es, word ptr ds:[CORRELATION_PTR+2]	;@03D76
	jmp	short @@5	;@03D7A
@@2:	pop	dx	;@03D7C
	push	ax	;@03D7D
	push	bx	;@03D7E
	push	cx	;@03D7F
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], 0FFFFh	;@03D80
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh	;@03D86
	mov	bx, dx	;@03D8C
	jmp	short @@4	;@03D8E
@@3:	mov	word ptr ds:[LAST_LINNUM_SEGMENT], dx	;@03D90
	push	ax	;@03D94
	push	bx	;@03D95
	push	cx	;@03D96
	mov	bx, dx	;@03D97
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], bx	;@03D99
	dec	bx	;@03D9D
	xchg	ax, bx	;@03D9E
	mov	ah, 0Ah	;@03D9F
	mul	ah	;@03DA1
	xchg	ax, bx	;@03DA3
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@03DA4
@@4:	call	FIND_DEBUG_SEGMENT	;@03DA8
	mov	si, word ptr ds:[CORRELATION_FILL]	;@03DAB
	add	word ptr ds:[CORRELATION_FILL], 8	;@03DAF
	mov	es, word ptr ds:[CORRELATION_PTR+2]	;@03DB4
	mov	word ptr es:[si], ax	;@03DB8
	mov	ax, word ptr ds:[CURRENT_SOURCE_FILE]	;@03DBB
	mov	word ptr es:[si+CR_SOURCE], ax	;@03DBE
	mov	ax, word ptr ds:[DEBUG_LINES_COUNT]	;@03DC2
	inc	ax	;@03DC5
	mov	word ptr es:[si+CR_LINE_INDEX], ax	;@03DC6
	mov	word ptr es:[si+CR_LINE_COUNT], 0	;@03DCA
	push	es	;@03DD0
	mov	es, word ptr ds:[CORRELATION_INDEX_PTR+2]	;@03DD1
	mov	di, word ptr ds:[CORRELATION_INDEX_FILL]	;@03DD5
	mov	ax, si	;@03DD9
	stosw	;@03DDB
	mov	word ptr ds:[CORRELATION_INDEX_FILL], di	;@03DDC
	pop	es	;@03DE0
	pop	cx	;@03DE1
	pop	bx	;@03DE2
	pop	ax	;@03DE3
	inc	word ptr ds:[CORRELATION_COUNT]	;@03DE4
@@5:	add	word ptr es:[si+CR_LINE_COUNT], bx	;@03DE8
	add	word ptr ds:[DEBUG_LINES_COUNT], bx	;@03DEC
	xchg	cx, bx	;@03DF0
	pop	si	;@03DF2
	mov	dx, si	;@03DF3
	inc	si	;@03DF5
	inc	si	;@03DF6
	push	cx	;@03DF7
@@6:	add	word ptr [si], bx	;@03DF8
	add	si, 4	;@03DFA
	loop	@@6	;@03DFD
	mov	si, dx	;@03DFF
	pop	cx	;@03E01
	shl	cx, 1	;@03E02
	shl	cx, 1	;@03E04
	mov	bp, OVERLAY_INT_INSTRUCTION+2	;@03E06
	mov	bx, DEBUG_SCOPES_POS-4	;@03E09
	call	WRITE_AT	;@03E0C
	mov	si, word ptr ds:[RECORD_END]	;@03E0F
	ret	;@03E13
; P2_LINNUM: pass 2, LINNUM (94h): the line numbers go to the debug information (WRITE_LINE_NUMBERS,
; when KEEP_DEBUG_RECORDS and the file's FILE_NO_DEBUG is 0) and to the map (/l, MAP_LINE_NUMBERS).
; A segment index above 4000h names a virtual segment external; its lines are used only when that
; symbol was defined from this module.
P2_LINNUM:	cmp	byte ptr ds:[FILE_NO_DEBUG], 0	;@03E14
ifdef	IDE
	jne	@@2	;+2ECF
else
	jne	@@1	;@03E19
endif
ifdef	IDE
	cmp	byte ptr ds:[MAP_LINE_NUMBERS], 1	;+2ED1
else
	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;@03E1B
endif
ifdef	IDE
@@1:
else
	jne	@@2	;@03E20
@@1:	cmp	byte ptr ds:[MAP_LINE_NUMBERS], 1	;@03E22
endif
	je	@@2	;@03E27
	jmp	SKIP_RECORD	;@03E29
@@2:	cmp	byte ptr [si], 80h	;@03E2C
	sbb	si, -2	;@03E2F
	sub	bx, bx	;@03E32
	add	bl, byte ptr [si]	;@03E34
	jge	@@3	;@03E36
	inc	si	;@03E38
	sub	bl, 80h	;@03E39
	mov	bh, bl	;@03E3C
	mov	bl, byte ptr [si]	;@03E3E
@@3:	inc	si	;@03E40
	cmp	bx, 4000h	;@03E41
	jle	@@4	;@03E45
	jmp	@@17	;@03E47
@@4:	mov	dx, bx	;@03E4A
	dec	bx	;@03E4C
	xchg	ax, bx	;@03E4D
	mov	ah, 0Ah	;@03E4E
	mul	ah	;@03E50
	xchg	ax, bx	;@03E52
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@03E53
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03E57
	mov	cx, word ptr es:[bx+SG_OFFSET]	;@03E5B
	mov	di, word ptr es:[bx]	;@03E5F
@@5:
ifndef	IDE
	xor	bp, bp	;@03E62
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@03E64
	je	@@6	;@03E69
	xchg	ax, bp	;@03E6B
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]	;@03E6C
	mov	ah, 0	;@03E70
	xchg	ax, bp	;@03E72
endif
@@6:	LOADTAB	es, <GROUP_TABLE_SEG>	;@03E73
	mov	ax, word ptr es:[di+GE_PARAGRAPH]	;@03E77
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@03E7B
	je	@@7	;@03E80
	mov	ax, word ptr es:[di+GE_NUMBER]	;@03E82
@@7:	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;@03E86
	je	@@9	;@03E8B
ifndef	IDE
	cmp	byte ptr ds:[FILE_NO_DEBUG], 0	;@03E8D
	jne	@@8	;@03E92
endif
	push	ax	;@03E94
	push	bx	;@03E95
	push	si	;@03E96
	push	bp	;@03E97
	call	WRITE_LINE_NUMBERS	;@03E98
	pop	bp	;@03E9B
	pop	si	;@03E9C
	pop	bx	;@03E9D
	pop	ax	;@03E9E
	xor	cx, cx	;@03E9F
@@8:	cmp	byte ptr ds:[MAP_LINE_NUMBERS], 1	;@03EA1
	je	@@9	;@03EA6
	jmp	SKIP_RECORD	;@03EA8
@@9:	mov	dx, ax	;@03EAB
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@03EAD
	cmp	bx, word ptr ds:[MAP_LINNUM_SEGMENT]	;@03EB1
	mov	word ptr ds:[MAP_LINNUM_SEGMENT], bx	;@03EB5
	je	@@10	;@03EB9
	push	si	;@03EBB
	call	PUT_INLINE	;@03EBC
	db	11h, 'Line numbers for '	;@03EBF
	call	PUT_STRING_54BB	;@03ED1
	mov	al, 28h	;@03ED4
	call	PUT_CHAR	;@03ED6
	call	PUT_MODULE_NAME	;@03ED9
	call	PUT_INLINE	;@03EDC
	db	0Ah, ') segment '	;@03EDF
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@03EEA
	mov	si, word ptr es:[bx]	;@03EEE
	call	PUT_PLAIN_NAME	;@03EF1
	call	PUT_NEWLINE	;@03EF4
	call	PUT_NEWLINE	;@03EF7
	pop	si	;@03EFA
@@10:	xor	bx, bx	;@03EFB
	jmp	short @@14	;@03EFD
@@11:	cmp	bx, 4	;@03EFF
	jb	@@12	;@03F02
	call	PUT_NEWLINE	;@03F04
	xor	bx, bx	;@03F07
@@12:	inc	bx	;@03F09
	lodsw	;@03F0A
	push	cx	;@03F0B
	mov	cx, 5	;@03F0C
	call	PUT_DECIMAL_PADDED	;@03F0F
	pop	cx	;@03F12
	mov	al, 20h	;@03F13
	call	PUT_CHAR	;@03F15
	mov	ax, dx	;@03F18
	call	PUT_HEX_WORD	;@03F1A
	mov	al, 3Ah	;@03F1D
	call	PUT_CHAR	;@03F1F
	lodsw	;@03F22
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@03F23
	jne	@@15	;@03F28
endif
	add	ax, cx	;@03F2A
@@13:	call	PUT_HEX_WORD	;@03F2C
@@14:	cmp	si, word ptr ds:[RECORD_END]	;@03F2F
	jb	@@11	;@03F33
	call	PUT_NEWLINE	;@03F35
	mov	word ptr ds:[OUTPUT_POINTER], di	;@03F38
	jmp	SKIP_RECORD	;@03F3C
ifndef	IDE
@@15:	push	dx	;@03F3F
	xor	dx, dx	;@03F40
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@03F42
	je	@@16	;@03F47
	mov	dx, word ptr [si]	;@03F49
	inc	si	;@03F4B
	inc	si	;@03F4C
@@16:	add	ax, cx	;@03F4D
	adc	dx, bp	;@03F4F
	push	ax	;@03F51
	mov	ax, dx	;@03F52
	call	PUT_HEX_WORD	;@03F54
	pop	ax	;@03F57
	pop	dx	;@03F58
	jmp	@@13	;@03F59
endif
@@17:	sub	bx, 4001h	;@03F5B
	shl	bx, 1	;@03F5F
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@03F61
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@03F65
	mov	bx, word ptr es:[bx]	;@03F69
	push	bx	;@03F6C
	and	bx, 3	;@03F6D
	shl	bx, 1	;@03F70
	shl	bx, 1	;@03F72
	shl	bx, 1	;@03F74
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@03F76
	pop	bx	;@03F7A
	mov	ax, word ptr es:[bx+SY_MODULE]	;@03F7B
	cmp	ax, word ptr ds:[PASS2_MODULE]	;@03F7F
	jne	@@18	;@03F83
	mov	cx, word ptr es:[bx+SY_OFFSET]	;@03F85
	mov	bx, word ptr es:[bx]	;@03F89
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03F8C
	mov	di, word ptr es:[bx]	;@03F90
	xor	dx, dx	;@03F93
ifdef	IDE
	jmp	near ptr @@6	;+302E
else
	jmp	@@5	;@03F95
endif
@@18:	jmp	SKIP_RECORD	;@03F98
; LIDATA_RELOCATIONS: (P2_FIXUPP, relocation in a held LIDATA) record the relocation of the fixup
; at DI (offset in the LIDATA data) once for every repeated copy: walks the iterated blocks in
; RECORD_DATA_BUFFER, BX counting the offset in the expanded data, and for each copy of the leaf
; block that holds DI calls [RELOCATION_HANDLER] with DI = the fixup's offset in the expanded data
; for that copy. The data itself was already patched by P2_FIXUPP. (Slip: for a 32-bit LIDATA the
; block count is reread from the repeat count's high word, @03FB9-@03FC5.) (formerly APPLY_FIXUPS).
LIDATA_RELOCATIONS:	push	si	;@03F9B
	mov	si, RECORD_DATA_BUFFER	;@03F9C
	add	di, si	;@03F9F
	sub	bx, bx	;@03FA1
	mov	ax, word ptr ds:[DATA_RECORD_LENGTH]	;@03FA3
	add	ax, RECORD_DATA_BUFFER	;@03FA6
@@1:	push	ax	;@03FA9
	call	@@2	;@03FAA
	pop	ax	;@03FAD
	cmp	si, ax	;@03FAE
	jb	@@1	;@03FB0
	pop	si	;@03FB2
	ret	;@03FB3
@@2:	push	bp	;@03FB4
	push	cx	;@03FB5
	lodsw	;@03FB6
	mov	cx, ax	;@03FB7
	mov	bp, si	;@03FB9
ifndef	IDE
	cmp	word ptr ds:[DATA_RECORD_32BIT], 0	;@03FBB
	je	@@3	;@03FC0
	lodsw	;@03FC2
endif
@@3:	mov	si, bp	;@03FC3
	lodsw	;@03FC5
	push	cx	;@03FC6
	mov	cx, ax	;@03FC7
	jcxz	@@5	;@03FC9
@@4:	call	@@2	;@03FCB
	loop	@@4	;@03FCE
	jmp	short @@7	;@03FD0
@@5:	lodsb	;@03FD2
	sub	ah, ah	;@03FD3
	cmp	di, si	;@03FD5
	jb	@@6	;@03FD7
	mov	dx, si	;@03FD9
	add	dx, ax	;@03FDB
	cmp	di, dx	;@03FDD
	jae	@@6	;@03FDF
	push	di	;@03FE1
	sub	di, si	;@03FE2
	add	di, bx	;@03FE4
	call	word ptr ds:[RELOCATION_HANDLER]	;@03FE6
	pop	di	;@03FEA
@@6:	add	si, ax	;@03FEB
	add	bx, ax	;@03FED
@@7:	pop	cx	;@03FEF
	loop	@@3	;@03FF0
	pop	cx	;@03FF2
	pop	bp	;@03FF3
	ret	;@03FF4
; OVERLAY_ENTRY_AT, OVERLAY_ENTRY: write a relocation entry (RELOC_ENTRY_SIZE bytes from
; [RELOC_ENTRY_BUFFER]: the 2-byte location at 660h for DOS overlays, the 8-byte NE record at
; 6F1h) into the current frame's relocation table after its data, at GE_SIZE + GE_RELOC_COUNT
; entries (+2 for the NE count word), counting it at +11h; OVERLAY_ENTRY_AT first keeps the
; place (DI plus 3E8h) in 660h.
OVERLAY_ENTRY_AT:	add	di, word ptr ds:[DATA_RECORD_OFFSET]	;@03FF5
	mov	word ptr ds:[OVERLAY_ENTRY_LOCATION], di	;@03FF9
	sub	di, word ptr ds:[DATA_RECORD_OFFSET]	;@03FFD
; OVERLAY_ENTRY: (see OVERLAY_ENTRY_AT above; also called by NE_FLOAT_OSFIXUP and NE_ADD_RELOCATION)
; write the entry already built in [RELOC_ENTRY_BUFFER] into the relocation table of
; RECORD_DATA_SEGMENT's frame and count it (GE_RELOC_COUNT); DI is kept, not used.
OVERLAY_ENTRY:	push	es	;@04001
	push	si	;@04002
	push	di	;@04003
	push	ax	;@04004
	push	bx	;@04005
	push	cx	;@04006
	push	dx	;@04007
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]	;@04008
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0400C
	mov	si, word ptr es:[si]	;@04010
	LOADTAB	es, <GROUP_TABLE_SEG>	;@04013
	mov	ax, word ptr es:[si+GE_SIZE]	;@04017
	mov	dx, word ptr es:[si+GE_RELOC_COUNT]	;@0401B
	inc	word ptr es:[si+GE_RELOC_COUNT]	;@0401F
	call	ADD_SCALED	;@04023
	mov	bx, word ptr es:[si+GE_PARAGRAPH]	;@04026
	mov	cl, byte ptr es:[si+GE_PARAGRAPH_HI]	;@0402A
	mov	ch, 0	;@0402E
	add	bx, word ptr ds:[HEADER_PARAGRAPHS]	;@04030
	adc	cl, ch	;@04034
	shl	bx, 1	;@04036
	rcl	cx, 1	;@04038
	shl	bx, 1	;@0403A
	rcl	cx, 1	;@0403C
	shl	bx, 1	;@0403E
	rcl	cx, 1	;@04040
	shl	bx, 1	;@04042
	rcl	cx, 1	;@04044
	add	ax, bx	;@04046
	adc	dx, cx	;@04048
	mov	cx, word ptr ds:[RELOC_ENTRY_SIZE]	;@0404A
	mov	si, word ptr ds:[RELOC_ENTRY_BUFFER]	;@0404E
	call	IMAGE_WRITE	;@04052
	pop	dx	;@04055
	pop	cx	;@04056
	pop	bx	;@04057
	pop	ax	;@04058
	pop	di	;@04059
	pop	si	;@0405A
	pop	es	;@0405B
	ret	;@0405C
; ADD_RELOCATION: a segment fixup: an EXE relocation (impossible in a COM file).
ADD_RELOCATION:	test	byte ptr ds:[FIXUP_FLAGS], 1	;@0405D
ifdef	IDE
	je	@@5	;+30FF
else
	je	@@2	;@04062
endif
	ret	;@04064
ifdef	IDE
@@2:
else
@@1:	xor	ax, ax	;@04065
	push	ax	;@04067
	mov	ax, M_COM_RELOCATIONS	;@04068
	push	ax	;@0406B
	call	FATAL	;@0406C
@@2:	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@0406F
	je	@@1	;@04074
endif
@@5:	inc	word ptr ds:[EXE_RELOC_COUNT]	;@04076
	push	ax	;@0407A
	push	bx	;@0407B
	push	cx	;@0407C
	push	dx	;@0407D
	push	si	;@0407E
	push	di	;@0407F
	push	bp	;@04080
ifndef	IDE
	cmp	word ptr ds:[DATA_RECORD_32BIT], 0	;@04081
	je	@@3	;@04086
	xor	bx, bx	;@04088
	add	di, word ptr ds:[DATA_RECORD_OFFSET]	;@0408A
	adc	bx, word ptr ds:[DATA_RECORD_OFFSET+2]	;@0408E
	je	@@4	;@04092
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@04094
	xor	ax, ax	;@0409A
	push	ax	;@0409C
	mov	ax, M_RELOC_OFFSET_OVERFLOW	;@0409D
	push	ax	;@040A0
	call	FATAL	;@040A1
endif
@@3:	add	di, word ptr ds:[DATA_RECORD_OFFSET]	;@040A4
@@4:	mov	word ptr ds:[RELOCATION_ITEM], di	;@040A8
	mov	di, word ptr ds:[DATA_SEGMENT_FRAME]	;@040AC
	mov	word ptr ds:[RELOCATION_ITEM+2], di	;@040B0
	mov	ax, word ptr ds:[RELOC_FILE_POS]	;@040B4
	mov	dx, word ptr ds:[RELOC_FILE_POS+2]	;@040B7
	mov	cx, 4	;@040BB
	add	word ptr ds:[RELOC_FILE_POS], cx	;@040BE
	adc	word ptr ds:[RELOC_FILE_POS+2], 0	;@040C2
	mov	si, RELOCATION_ITEM	;@040C7
	call	IMAGE_WRITE	;@040CA
	pop	bp	;@040CD
	pop	di	;@040CE
	pop	si	;@040CF
	pop	dx	;@040D0
	pop	cx	;@040D1
	pop	bx	;@040D2
	pop	ax	;@040D3
	ret	;@040D4
; P2_FIXUPP: pass 2, FIXUPP (9Ch): apply the fixups to the data just read.
P2_FIXUPP:	jmp	@@16	;@040D5
@@1:	jmp	SKIP_RECORD	;@040D8
@@2:	cbw	;@040DB
	mov	di, ax	;@040DC
	and	di, 3	;@040DE
	test	al, 40h	;@040E1
	jne	@@5	;@040E3
	shr	al, 1	;@040E5
	shr	al, 1	;@040E7
	and	al, 3	;@040E9
	mov	byte ptr [di+TARGET_THREAD_METHOD], al	;@040EB
	shl	di, 1	;@040EF
	cmp	al, 3	;@040F1
	je	@@4	;@040F3
	sub	bx, bx	;@040F5
	add	bl, byte ptr [si]	;@040F7
	jge	@@3	;@040F9
	inc	si	;@040FB
	sub	bl, 80h	;@040FC
	mov	bh, bl	;@040FF
	mov	bl, byte ptr [si]	;@04101
@@3:	inc	si	;@04103
	mov	word ptr [di+TARGET_THREAD_INDEX], bx	;@04104
ifdef	TLINKX
	jmp	@@16	;=040D8
else
	JMPS	@@16	;@04108
endif
@@4:	mov	bx, word ptr [si]	;@0410B
	add	si, 2	;@0410D
	mov	word ptr [di+TARGET_THREAD_INDEX], bx	;@04110
ifdef	TLINKX
	jmp	@@16	;=040E4
else
	JMPS	@@16	;@04114
endif
@@5:	shl	al, 1	;@04117
	shl	al, 1	;@04119
	and	al, 7	;@0411B
	mov	byte ptr [di+FRAME_THREAD_METHOD], al	;@0411D
	shl	di, 1	;@04121
	cmp	al, 3	;@04123
	je	@@7	;@04125
	sub	bx, bx	;@04127
	add	bl, byte ptr [si]	;@04129
	jge	@@6	;@0412B
	inc	si	;@0412D
	sub	bl, 80h	;@0412E
	mov	bh, bl	;@04131
	mov	bl, byte ptr [si]	;@04133
@@6:	inc	si	;@04135
	mov	word ptr [di+FRAME_THREAD_INDEX], bx	;@04136
	jmp	short @@16	;@0413A
@@7:	mov	bx, word ptr [si]	;@0413C
	add	si, 2	;@0413E
	mov	word ptr [di+FRAME_THREAD_INDEX], bx	;@04141
	jmp	short @@16	;@04145
@@8:	cmp	bx, -3	;@04147
	je	@@10	;@0414A
	cmp	dh, 4	;@0414C
	je	@@14	;@0414F
	jb	@@13	;@04151
	cmp	dh, 10h	;@04153
	ja	@@9	;@04156
	je	@@12	;@04158
@@9:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0415A
	mov	bx, word ptr es:[bx]	;@0415E
@@10:	call	NE_ADD_RELOCATION	;@04161
	jmp	short @@16	;@04164
ifndef	IDE
@@11:	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@04166
	mov	ax, word ptr ds:[FIXUP_TARGET_HIGH]	;@0416A
	adc	word ptr [di+RECORD_DATA_BUFFER+2], ax	;@0416D
	jmp	short @@16	;@04171
endif
@@12:	mov	cl, ch	;@04173
@@13:	add	byte ptr [di+RECORD_DATA_BUFFER], cl	;@04175
	jmp	short @@16	;@04179
@@14:	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@0417B
	test	byte ptr ds:[FIXUP_FLAGS], 40h	;@0417F
	je	@@16	;@04184
	call	NE_FLOAT_OSFIXUP	;@04186
	jmp	short @@16	;@04189
@@15:
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 1	;@0418B
	je	@@11	;@04190
endif
@@37:	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@04192
@@16:	cmp	si, word ptr ds:[RECORD_END]	;@04196
	jb	@@17	;@0419A
	jmp	@@1	;@0419C
@@17:	lodsb	;@0419F
	test	al, 80h	;@041A0
	jne	@@18	;@041A2
	jmp	@@2	;@041A4
@@18:	cmp	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@041A7
	jne	@@19	;@041AC
	jmp	@@1	;@041AE
@@19:	mov	dh, al	;@041B1
	mov	dl, byte ptr [si]	;@041B3
	inc	si	;@041B5
	call	DECODE_FIXUP	;@041B6
	jb	@@16	;@041B9
	and	dh, 1Ch	;@041BB
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@041BE
	jne	@@8	;@041C3
	cmp	dh, 4	;@041C5
ifdef	IDE
	je	@@37	;+3221
else
	je	@@15	;@041C8
endif
	jb	@@13	;@041CA
	cmp	dh, 10h	;@041CC
ifdef	IDE
	ja	@@38	;+3228
else
	ja	@@22	;@041CF
endif
	je	@@12	;@041D1
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@041D3
	cmp	dh, 8	;@041D7
	je	@@26	;@041DA
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 1	;@041DC
	je	@@21	;@041E1
endif
	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@041E3
	inc	di	;@041E7
	inc	di	;@041E8
@@20:	mov	word ptr ds:[BASE_FIXUP_SEGMENT], 0FFFFh	;@041E9
	or	byte ptr ds:[FIXUP_FLAGS], 8	;@041EF
	jmp	short @@27	;@041F4
ifdef	IDE
@@22:
else
@@21:	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@041F6
	push	ax	;@041FA
	mov	ax, word ptr ds:[FIXUP_TARGET_HIGH]	;@041FB
	add	word ptr [di+RECORD_DATA_BUFFER+2], ax	;@041FE
	pop	ax	;@04202
	add	di, 4	;@04203
	jmp	@@20	;@04206
@@22:	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@04208
	jne	@@24	;@0420D
endif
@@38:	cmp	dh, 14h	;@0420F
ifdef	IDE
	je	@@37	;+3251
else
	jne	@@23	;@04212
endif
ifdef	IDE
	jmp	short @@16	;+3253
else
	jmp	@@15	;@04214
endif
ifndef	IDE
@@23:	jmp	@@16	;@04217
endif
@@24:	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@0421A
ifndef	IDE
	push	ax	;@0421E
	mov	ax, word ptr ds:[FIXUP_TARGET_HIGH]	;@0421F
	add	word ptr [di+RECORD_DATA_BUFFER+2], ax	;@04222
	pop	ax	;@04226
	add	di, 4	;@04227
	cmp	dh, 14h	;@0422A
	jne	@@25	;@0422D
	jmp	@@16	;@0422F
@@25:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@04232
	mov	word ptr ds:[BASE_FIXUP_SEGMENT], 0FFFFh	;@04236
	jmp	short @@27	;@0423C
endif
@@26:	test	word ptr ds:[MODULE_COMENT_FLAGS], 1	;@0423E
	jne	@@27	;@04244
	mov	word ptr ds:[BASE_FIXUP_SEGMENT], bx	;@04246
@@27:	push	si	;@0424A
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]	;@0424B
	mov	dx, word ptr es:[si+SG_STUB_SEGMENT]	;@0424F
	test	byte ptr ds:[FIXUP_FLAGS], 1	;@04253
	jne	@@28	;@04258
	mov	cx, word ptr es:[bx+SG_OFFSET]	;@0425A
	mov	si, word ptr es:[bx]	;@0425E
	LOADTAB	es, <GROUP_TABLE_SEG>	;@04261
@@28:	cmp	dx, -1	;@04265
	je	@@32	;@04268
	mov	word ptr ds:[RELOCATION_HANDLER], offset OVERLAY_ENTRY_AT	;@0426A
	test	byte ptr ds:[FIXUP_FLAGS], 4	;@04270
	je	@@30	;@04275
@@29:	cmp	bx, word ptr es:[si+GE_FIRST_SEGMENT]	;@04277
	je	@@30	;@0427B
	add	si, 14h	;@0427D
	cmp	si, word ptr ds:[GROUP_TABLE_END]	;@04280
	jb	@@29	;@04284
	mov	ax, 1	;@04286
	call	INTERNAL_ERROR	;@04289
@@30:	mov	bx, word ptr es:[si+GE_NUMBER]	;@0428C
	dec	bx	;@04290
	shl	bx, 1	;@04291
	shl	bx, 1	;@04293
	shl	bx, 1	;@04295
	pop	si	;@04297
	cmp	dx, word ptr ds:[BASE_FIXUP_SEGMENT]	;@04298
	jne	@@31	;@0429C
	or	bl, 1	;@0429E
	jmp	short @@33	;@042A1
@@31:	test	byte ptr ds:[FIXUP_FLAGS], 8	;@042A3
	je	@@33	;@042A8
	jmp	short @@33	;@042AA
@@32:	mov	word ptr ds:[RELOCATION_HANDLER], offset ADD_RELOCATION	;@042AC
	test	byte ptr ds:[FIXUP_FLAGS], 1	;@042B2
	jne	@@35	;@042B7
	cmp	byte ptr es:[si+GE_PARAGRAPH_HI], 0	;@042B9
	jne	@@34	;@042BE
	mov	bx, word ptr es:[si+GE_PARAGRAPH]	;@042C0
	pop	si	;@042C4
	test	byte ptr ds:[FIXUP_FLAGS], 4	;@042C5
	je	@@33	;@042CA
	xchg	ax, cx	;@042CC
	mov	cl, 4	;@042CD
	shr	ax, cl	;@042CF
	add	bx, ax	;@042D1
@@33:	add	word ptr [di+RECORD_DATA_BUFFER], bx	;@042D3
	cmp	byte ptr ds:[DATA_RECORD_KIND], 1	;@042D7
	je	@@36	;@042DC
	call	word ptr ds:[RELOCATION_HANDLER]	;@042DE
	jmp	@@16	;@042E2
@@34:	xor	ax, ax	;@042E5
	push	ax	;@042E7
	mov	ax, M_RELOC_OVER_1MEG	;@042E8
	push	ax	;@042EB
	call	FATAL	;@042EC
@@35:	pop	si	;@042EF
	jmp	@@33	;@042F0
@@36:	call	LIDATA_RELOCATIONS	;@042F2
	jmp	@@16	;@042F5
; START_DATA_RECORD: hold the LEDATA/LIDATA data for segment entry BX (in RECORD_DATA_SEGMENT): AX is
; the base offset (SG_OFFSET, or SY_OFFSET for a virtual segment); keeps the frame (DATA_SEGMENT_FRAME)
; and its high byte (DATA_SEGMENT_OVERLAY), reads the record's offset at SI (32 bit when RECORD_IS_32BIT)
; plus the base into DATA_RECORD_OFFSET, and copies the rest of the record to RECORD_DATA_BUFFER
; (DATA_RECORD_LENGTH bytes).
START_DATA_RECORD:	push	bp	;@042F8
	mov	bp, sp	;@042F9
	lea	sp, [bp-4]	;@042FB
	mov	word ptr [bp+SDR_BASE_LOW], ax	;@042FE
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]	;@04301
	mov	ah, 0	;@04305
	mov	word ptr [bp+SDR_BASE_HIGH], ax	;@04307
	mov	word ptr ds:[RECORD_DATA_SEGMENT], bx	;@0430A
	mov	bx, word ptr es:[bx]	;@0430E
	LOADTAB	es, <GROUP_TABLE_SEG>	;@04311
	mov	ax, word ptr es:[bx+GE_PARAGRAPH]	;@04315
	mov	word ptr ds:[DATA_SEGMENT_FRAME], ax	;@04319
	mov	dl, byte ptr es:[bx+GE_PARAGRAPH_HI]	;@0431C
	mov	byte ptr ds:[DATA_SEGMENT_OVERLAY], dl	;@04320
	lodsw	;@04324
	xor	dx, dx	;@04325
ifndef	IDE
	mov	cx, word ptr ds:[RECORD_IS_32BIT]	;@04327
	mov	word ptr ds:[DATA_RECORD_32BIT], cx	;@0432B
	jcxz	@@1	;@0432F
	xchg	ax, dx	;@04331
	lodsw	;@04332
	xchg	ax, dx	;@04333
endif
@@1:	add	ax, word ptr [bp+SDR_BASE_LOW]	;@04334
	adc	dx, word ptr [bp+SDR_BASE_HIGH]	;@04337
ifndef	IDE
	mov	word ptr ds:[DATA_RECORD_OFFSET+2], dx	;@0433A
endif
	mov	word ptr ds:[DATA_RECORD_OFFSET], ax	;@0433E
	mov	cx, word ptr ds:[RECORD_END]	;@04341
	sub	cx, si	;@04345
	mov	word ptr ds:[DATA_RECORD_LENGTH], cx	;@04347
	push	ds	;@0434B
	pop	es	;@0434C
	mov	di, RECORD_DATA_BUFFER	;@0434D
	shr	cx, 1	;@04350
	rep movsw	;@04352
	rcl	cx, 1	;@04354
	rep movsb	;@04356
	mov	sp, bp	;@04358
	pop	bp	;@0435A
	ret	;@0435B
; P2_LEDATA: pass 2, LEDATA (A0h): data for the output.
P2_LEDATA:	call	P2_FLUSH_DATA	;@0435C
	mov	byte ptr ds:[DATA_RECORD_KIND], 0	;@0435F
	sub	bx, bx	;@04364
	add	bl, byte ptr [si]	;@04366
	jge	@@1	;@04368
	inc	si	;@0436A
	sub	bl, 80h	;@0436B
	mov	bh, bl	;@0436E
	mov	bl, byte ptr [si]	;@04370
@@1:	inc	si	;@04372
	cmp	bx, 4000h	;@04373
	jle	DATA_SEGMENT_INDEX	;@04377
; DATA_VIRDEF_SEGMENT: (P2_LEDATA, P2_LIDATA) segment index BX above 4000h: the data belongs to
; the external (index - 4000h) of the module's externals table, a virtual segment (VIRDEF); it is
; kept only when that symbol was defined from this module (SY_MODULE = PASS2_MODULE) and goes to
; the symbol's segment at its offset (START_DATA_RECORD); otherwise DATA_RECORD_KIND is set to FFh
; and the record dropped. Indexes up to 4000h go to DATA_SEGMENT_INDEX (formerly DATA_SCOPE_SEGMENT).
DATA_VIRDEF_SEGMENT:	sub	bx, 4001h	;@04379
	shl	bx, 1	;@0437D
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@0437F
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@04383
	mov	bx, word ptr es:[bx]	;@04387
	push	bx	;@0438A
	and	bx, 3	;@0438B
	shl	bx, 1	;@0438E
	shl	bx, 1	;@04390
	shl	bx, 1	;@04392
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@04394
	pop	bx	;@04398
	mov	ax, word ptr es:[bx+SY_MODULE]	;@04399
	cmp	ax, word ptr ds:[PASS2_MODULE]	;@0439D
	jne	@@2	;@043A1
	mov	ax, word ptr es:[bx+SY_OFFSET]	;@043A3
	mov	bx, word ptr es:[bx]	;@043A7
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], bx	;@043AA
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@043AE
	call	START_DATA_RECORD	;@043B2
@@1:	jmp	SKIP_RECORD	;@043B5
@@2:	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@043B8
	jmp	@@1	;@043BD
; P2_LIDATA: pass 2, LIDATA (A2h): iterated data for the output.
P2_LIDATA:	call	P2_FLUSH_DATA	;@043BF
	mov	byte ptr ds:[DATA_RECORD_KIND], 1	;@043C2
	sub	bx, bx	;@043C7
	add	bl, byte ptr [si]	;@043C9
	jge	@@1	;@043CB
	inc	si	;@043CD
	sub	bl, 80h	;@043CE
	mov	bh, bl	;@043D1
	mov	bl, byte ptr [si]	;@043D3
@@1:	inc	si	;@043D5
	cmp	bx, 4000h	;@043D6
	jle	DATA_SEGMENT_INDEX	;@043DA
	jmp	DATA_VIRDEF_SEGMENT	;@043DC
; DATA_SEGMENT_INDEX: (P2_LEDATA, P2_LIDATA) segment index BX: the data goes to its segment entry unless that is absolute, dropped or __GHOST__.
DATA_SEGMENT_INDEX:	dec	bx	;@043DE
	xchg	ax, bx	;@043DF
	mov	ah, 0Ah	;@043E0
	mul	ah	;@043E2
	xchg	ax, bx	;@043E4
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@043E5
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], bx	;@043E9
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@043ED
	test	byte ptr es:[bx+SD_ACBP], 0E0h	;@043F1
	je	@@2	;@043F6
	cmp	byte ptr es:[bx+SD_ACBP], 0FFh	;@043F8
	je	@@2	;@043FD
	mov	ax, word ptr es:[bx+SD_CLASS]	;@043FF
	cmp	ax, word ptr ds:[GHOST_NAME]	;@04403
	je	@@2	;@04407
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@04409
	mov	ax, word ptr es:[bx+SG_OFFSET]	;@0440D
	call	START_DATA_RECORD	;@04411
@@1:	jmp	SKIP_RECORD	;@04414
@@2:	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@04417
	jmp	@@1	;@0441C
; COMPARE_KEYS: the sort comparison for the table at segment 3B4h: carry when the word at SI is
; below the word at DI, equal keys ordered by address.
COMPARE_KEYS:	push	ax	;@0441E
	mov	es, word ptr ds:[COVERAGE_BUFFER_PTR+2]	;@0441F
	mov	ax, word ptr es:[si]	;@04423
	cmp	ax, word ptr es:[di]	;@04426
	je	@@3	;@04429
	jb	@@2	;@0442B
	clc	;@0442D
@@1:	mov	es, word ptr ds:[COVERAGE_INDEX_PTR+2]	;@0442E
	pop	ax	;@04432
	ret	;@04433
@@2:	stc	;@04434
	jmp	@@1	;@04435
@@3:	cmp	si, di	;@04437
	jmp	@@1	;@04439
	ret	;@0443B
ifndef	IDE
	db	0, 0, 0, 0
COVERAGE_KIND_TABLE	label	byte
	db	1, 5, 28h, 2, 6, 48h, 3, 7, 48h, 0, 0, 0, 0E0h
	db	5, 28h, 0E1h, 6, 48h, 0, 0, 0, 0, 0, 0
endif
; DEFAULT_SEGMENT_NAMES: the names `_TEXT` and `_DATA`.
ifndef	IDE
DEFAULT_SEGMENT_NAMES	dw	NAME_TEXT, NAME_DATA	;@04458
; NAME_TEXT: the name `_TEXT` (5 characters, no count).
NAME_TEXT	db	'_TEXT'	;@0445C
; NAME_DATA: the name `_DATA`.
NAME_DATA	db	'_DATA'	;@04461
; FIND_EXTENDED_DICTIONARY: (LIBRARY_HEADER, unless NO_EXT_DICTIONARY) find, read and take in the
; library's extended dictionary: it lies from the end of the dictionary (at CX:DX, block count at SI)
; to the end of the file; the dictionary and it are read together into buffer 282h, the 2BADh
; signature checked, READ_EXTENDED_DICTIONARY called and FL_FLAGS set to 1 (carry clear). Carry when
; there is none worth reading; after a failed seek or allocation it also seeks back to
; LIBRARY_SAVED_POS and sets NO_EXT_DICTIONARY, and after a failed read or a bad signature it first
; frees the buffer (RELEASE_BUFFER).
FIND_EXTENDED_DICTIONARY:	mov	word ptr ds:[DICTIONARY_POS], dx	;@04466
	mov	word ptr ds:[DICTIONARY_POS+2], cx	;@0446A
	lodsw	;@0446E
	cmp	ax, 80h	;@0446F
	jae	@@2	;@04472
	shl	ax, 1	;@04474
	xchg	al, ah	;@04476
	mov	word ptr ds:[DICTIONARY_SIZE], ax	;@04478
	mov	word ptr ds:[EXT_DICT_OFFSET], ax	;@0447B
	add	dx, ax	;@0447E
	adc	cx, 0	;@04480
	mov	ax, word ptr ds:[LIBRARY_FILE_SIZE]	;@04483
	mov	bx, word ptr ds:[LIBRARY_FILE_SIZE+2]	;@04486
	or	bx, bx	;@0448A
	jne	@@1	;@0448C
ifdef	TLINKX
	cmp	ax, 4000h	;=0445E
else
	cmp	ax, 2000h	;@0448E
endif
	jb	@@2	;@04491
@@1:	sub	ax, dx	;@04493
	sbb	bx, cx	;@04495
	jne	@@2	;@04497
	and	ax, ax	;@04499
	je	@@2	;@0449B
	mov	word ptr ds:[EXT_DICT_SIZE], ax	;@0449D
	add	ax, word ptr ds:[DICTIONARY_SIZE]	;@044A0
	mov	word ptr ds:[EXT_DICT_READ_SIZE], ax	;@044A4
	jae	@@4	;@044A7
@@2:	stc	;@044A9
	ret	;@044AA
@@3:	mov	dx, word ptr ds:[LIBRARY_SAVED_POS]	;@044AB
	mov	cx, word ptr ds:[LIBRARY_SAVED_POS+2]	;@044AF
	mov	ax, 4200h	;@044B3
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@044B6
	call	DOS_CALL	;@044BA
	mov	byte ptr ds:[NO_EXT_DICTIONARY], 1	;@044BD
	jmp	@@2	;@044C2
@@4:	mov	ax, word ptr ds:[INPUT_BUFFER_END]	;@044C4
ifdef	TLINKX
	sub	ax, 1250h	;=04497
else
	sub	ax, 144Eh	;@044C7
endif
	sub	dx, dx	;@044CA
	mov	word ptr ds:[LIBRARY_SAVED_POS], ax	;@044CC
	mov	word ptr ds:[LIBRARY_SAVED_POS+2], dx	;@044CF
	mov	ax, 4200h	;@044D3
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@044D6
	mov	dx, word ptr ds:[DICTIONARY_POS]	;@044DA
	mov	cx, word ptr ds:[DICTIONARY_POS+2]	;@044DE
	call	DOS_CALL	;@044E2
	jb	@@3	;@044E5
	push	ds	;@044E7
	mov	ax, 282h	;@044E8
	push	ax	;@044EB
	push	word ptr ds:[EXT_DICT_READ_SIZE]	;@044EC
	cmp	byte ptr ds:[EXT_DICT_ALLOCATED], 1	;@044F0
	je	@@5	;@044F5
	call	far ptr POOL_INIT	;@044F7
	jmp	short @@6	;@044FC
@@5:	call	far ptr RESIZE_POOL_BLOCK	;@044FE
@@6:	and	ax, ax	;@04503
	jne	@@3	;@04505
	mov	byte ptr ds:[EXT_DICT_ALLOCATED], 1	;@04507
	push	ds	;@0450C
	mov	ah, 3Fh	;@0450D
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@0450F
	mov	cx, word ptr ds:[EXT_DICT_READ_SIZE]	;@04513
	xor	dx, dx	;@04517
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@04519
	call	DOS_CALL	;@0451D
	pop	ds	;@04520
	jb	@@7	;@04521
	cmp	ax, word ptr ds:[EXT_DICT_READ_SIZE]	;@04523
	jne	@@7	;@04527
	les	bx, dword ptr ds:[EXT_DICT_OFFSET]	;@04529
	cmp	word ptr es:[bx], 2BADh	;@0452D
	jne	@@7	;@04532
	call	READ_EXTENDED_DICTIONARY	;@04534
	jb	@@7	;@04537
	mov	di, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@04539
	mov	byte ptr [di+FL_FLAGS], 1	;@0453D
	ret	;@04541
@@7:	call	RELEASE_BUFFER	;@04542
	jmp	@@3	;@04545
; RELEASE_BUFFER: give back the buffer at 282h when this module allocated it (25Fh = 1).
RELEASE_BUFFER:	cmp	byte ptr ds:[EXT_DICT_ALLOCATED], 1	;@04548
	jne	@@1	;@0454D
	push	ds	;@0454F
	mov	ax, 282h	;@04550
	push	ax	;@04553
	xor	ax, ax	;@04554
	push	ax	;@04556
	call	far ptr RESIZE_POOL_BLOCK	;@04557
@@1:	ret	;@0455C
; READ_PACKED_NUMBER: read a number of one to three bytes at SI (a set top bit means more
; bytes follow).
READ_PACKED_NUMBER:	lodsb	;@0455D
	cbw	;@0455E
	and	al, al	;@0455F
	js	@@1	;@04561
	ret	;@04563
@@1:	push	bx	;@04564
	mov	bl, al	;@04565
	lodsb	;@04567
	mov	bh, al	;@04568
	shl	bl, 1	;@0456A
	shr	bx, 1	;@0456C
	and	al, al	;@0456E
	jns	@@2	;@04570
	lodsb	;@04572
	and	bh, 3Fh	;@04573
	ror	al, 1	;@04576
	ror	al, 1	;@04578
	or	bh, al	;@0457A
@@2:	mov	ax, bx	;@0457C
	pop	bx	;@0457E
	ret	;@0457F
; READ_EXTENDED_DICTIONARY: take in the extended dictionary just read (signed 2BADh): for each library
; module it lists, make the MODULE_ENTRY and declare the module's segments, groups, publics and
; externals (its pass 1 information), so that the library can be resolved without reading the
; modules. Always returns carry clear.
READ_EXTENDED_DICTIONARY:	push	ds	;@04580
	pop	es	;@04581
	mov	di, MODULE_NAME	;@04582
	mov	cx, 38h	;@04585
	mov	al, 0	;@04588
	rep stosb	;@0458A
	lds	si, dword ptr ds:[EXT_DICT_OFFSET]	;@0458C
	push	word ptr [si+2]	;@04590
	add	si, 8	;@04593
	lodsw	;@04596
	mov	cx, ax	;@04597
	lodsw	;@04599
	mov	word ptr es:[XDICT_LNAME_TABLE], si	;@0459A
	mov	bx, si	;@0459F
	add	bx, ax	;@045A1
	push	bx	;@045A3
	jcxz	@@1	;@045A4
	mov	ah, 80h	;@045A6
	call	@@12	;@045A8
@@1:	pop	si	;@045AB
	lodsw	;@045AC
	mov	cx, ax	;@045AD
	lodsw	;@045AF
	mov	word ptr es:[XDICT_EXTERN_TABLE], si	;@045B0
	mov	bx, si	;@045B5
	add	bx, ax	;@045B7
	push	bx	;@045B9
	jcxz	@@2	;@045BA
	mov	ah, 0	;@045BC
	call	@@12	;@045BE
@@2:	pop	si	;@045C1
	pop	bp	;@045C2
@@3:	push	bp	;@045C3
	lodsw	;@045C4
	mov	cl, 40h	;@045C5
	call	@@14	;@045C7
	mov	word ptr es:[XDICT_MODULE_NAME], ax	;@045CA
	mov	di, MODULE_NAME	;@045CE
	mov	ax, bx	;@045D1
	stosw	;@045D3
	mov	ax, word ptr es:[SEGMENT_TABLE_END]	;@045D4
	stosw	;@045D8
	mov	ax, word ptr es:[EXTERN_TABLE_END]	;@045D9
	stosw	;@045DD
	mov	ax, word ptr es:[MODULE_GROUPS_END]	;@045DE
	stosw	;@045E2
	mov	ax, word ptr es:[DEBUG_SCOPE_TABLE_END]	;@045E3
	stosw	;@045E7
	mov	ax, 1	;@045E8
	stosw	;@045EB
	mov	ax, dx	;@045EC
	stosw	;@045EE
	lodsb	;@045EF
	cbw	;@045F0
	and	al, al	;@045F1
	jns	@@4	;@045F3
	sub	al, 80h	;@045F5
	mov	ah, al	;@045F7
	lodsb	;@045F9
@@4:	stosw	;@045FA
	xor	ax, ax	;@045FB
	stosb	;@045FD
	stosw	;@045FE
	dec	ax	;@045FF
	stosw	;@04600
	inc	ax	;@04601
	stosb	;@04602
	stosw	;@04603
	lodsw	;@04604
	push	ax	;@04605
	and	ax, 7	;@04606
	je	@@5	;@04609
	call	@@19	;@0460B
@@5:	pop	ax	;@0460E
	shr	al, 1	;@0460F
	shr	al, 1	;@04611
	shr	al, 1	;@04613
	push	ax	;@04615
	and	ax, 3	;@04616
	je	@@6	;@04619
	call	@@26	;@0461B
@@6:	pop	ax	;@0461E
	mov	al, ah	;@0461F
	push	ax	;@04621
	and	ax, 0Fh	;@04622
	je	@@7	;@04625
	call	@@40	;@04627
@@7:	pop	ax	;@0462A
	shr	ax, 1	;@0462B
	shr	ax, 1	;@0462D
	shr	ax, 1	;@0462F
	shr	ax, 1	;@04631
	and	ax, 7	;@04633
	je	@@8	;@04636
	call	@@33	;@04638
@@8:	push	si	;@0463B
	push	es	;@0463C
	pop	ds	;@0463D
	push	bx	;@0463E
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]	;@0463F
	les	di, dword ptr [bx+PL_FREE]	;@04643
	add	di, 18h	;@04646
	cmp	di, word ptr [bx]	;@04649
	jbe	@@9	;@0464B
	call	POOL_ALLOC_CHAIN	;@0464D
	pop	bx	;@04650
	jae	@@10	;@04651
	call	TABLE_OVERFLOW	;@04653
@@9:	xchg	word ptr [bx+PL_FREE], di	;@04656
	pop	bx	;@04659
@@10:	mov	si, MODULE_NAME	;@0465A
	mov	cx, 18h	;@0465D
	shr	cx, 1	;@04660
	rep movsw	;@04662
	rcl	cx, 1	;@04664
	rep movsb	;@04666
	push	ds	;@04668
	pop	es	;@04669
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@0466A
	pop	si	;@0466E
	pop	bp	;@0466F
	dec	bp	;@04670
	je	@@11	;@04671
	jmp	@@3	;@04673
@@11:	push	es	;@04676
	pop	ds	;@04677
	clc	;@04678
	ret	;@04679
@@12:	push	ds	;@0467A
	push	es	;@0467B
	pop	ds	;@0467C
	pop	es	;@0467D
	mov	di, si	;@0467E
	add	si, cx	;@04680
	add	si, cx	;@04682
@@13:	push	ax	;@04684
	push	cx	;@04685
	push	di	;@04686
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@04687
	call	HASH_NAME	;@0468B
	mov	es, word ptr ds:[EXT_DICT_BUFFER]	;@0468E
	pop	di	;@04692
	mov	ax, bx	;@04693
	stosw	;@04695
	pop	cx	;@04696
	pop	ax	;@04697
	loop	@@13	;@04698
	push	ds	;@0469A
	push	es	;@0469B
	pop	ds	;@0469C
	pop	es	;@0469D
	ret	;@0469E
@@14:	push	si	;@0469F
	push	ds	;@046A0
	push	es	;@046A1
	pop	ds	;@046A2
	pop	es	;@046A3
	mov	si, ax	;@046A4
	push	si	;@046A6
	mov	bl, byte ptr es:[si]	;@046A7
	and	bx, 3Fh	;@046AA
	push	word ptr es:[bx+si+1]	;@046AD
	cmp	byte ptr es:[bx+si], 21h	;@046B1
	jne	@@15	;@046B5
	dec	byte ptr es:[si]	;@046B7
@@15:	mov	ah, cl	;@046BA
	and	byte ptr es:[si], 3Fh	;@046BC
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@046C0
	call	HASH_NAME	;@046C4
	push	ds	;@046C7
	pop	es	;@046C8
	pop	dx	;@046C9
	pop	ax	;@046CA
	pop	si	;@046CB
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@046CC
	ret	;@046D0
@@16:	lodsb	;@046D1
	cbw	;@046D2
	cmp	al, 0E0h	;@046D3
	jae	@@17	;@046D5
	dec	si	;@046D7
	lodsb	;@046D8
	cbw	;@046D9
	and	al, al	;@046DA
	jns	@@17	;@046DC
	sub	al, 80h	;@046DE
	mov	ah, al	;@046E0
	lodsb	;@046E2
@@17:	and	ax, ax	;@046E3
	js	@@18	;@046E5
	mov	bx, ax	;@046E7
	shl	bx, 1	;@046E9
	add	bx, word ptr es:[XDICT_LNAME_TABLE]	;@046EB
	mov	bx, word ptr [bx]	;@046F0
	ret	;@046F2
@@18:	push	si	;@046F3
	push	di	;@046F4
	mov	bl, al	;@046F5
	mov	si, word ptr es:[XDICT_MODULE_NAME]	;@046F7
	lodsb	;@046FC
	and	ax, 3Fh	;@046FD
	mov	cx, ax	;@04700
	mov	di, 273h	;@04702
	rep movsb	;@04705
	and	bx, 7	;@04707
	shl	bx, 1	;@0470A
	mov	si, word ptr cs:DEFAULT_SEGMENT_NAMES[bx]	;@0470C
	push	cs	;@04711
	pop	ds	;@04712
	mov	cx, 5	;@04713
	rep movsb	;@04716
	push	es	;@04718
	pop	ds	;@04719
	mov	si, 272h	;@0471A
	mov	ax, di	;@0471D
	sub	ax, si	;@0471F
	dec	ax	;@04721
	mov	byte ptr [si], al	;@04722
	mov	ah, 80h	;@04724
	call	HASH_NAME_DS	;@04726
	push	ds	;@04729
	pop	es	;@0472A
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@0472B
	pop	di	;@0472F
	pop	si	;@04730
	ret	;@04731
@@19:	cmp	ax, 7	;@04732
	jb	@@20	;@04735
	lodsb	;@04737
	cbw	;@04738
	and	al, al	;@04739
	jns	@@20	;@0473B
	sub	al, 80h	;@0473D
	mov	ah, al	;@0473F
	lodsb	;@04741
@@20:	push	ax	;@04742
	mov	al, byte ptr [si]	;@04743
	and	al, 0E0h	;@04745
	cmp	al, 0C0h	;@04747
	jne	@@21	;@04749
	lodsb	;@0474B
	and	ax, 7	;@0474C
	mov	di, ax	;@0474F
	shl	ax, 1	;@04751
	add	di, ax	;@04753
	add	di, offset COVERAGE_KIND_TABLE	;@04755
	mov	al, byte ptr cs:[di+1]	;@04759
	cbw	;@0475D
	call	@@17	;@0475E
	push	bx	;@04761
	mov	al, byte ptr cs:[di]	;@04762
	cbw	;@04765
	call	@@17	;@04766
	push	bx	;@04769
	mov	al, byte ptr cs:[di+2]	;@0476A
	jmp	short @@22	;@0476E
@@21:	call	@@16	;@04770
	push	bx	;@04773
	call	@@16	;@04774
	push	bx	;@04777
	lodsb	;@04778
@@22:	push	ax	;@04779
	and	al, 0E0h	;@0477A
	jne	@@23	;@0477C
	lodsw	;@0477E
	push	ax	;@0477F
@@23:	call	READ_PACKED_NUMBER	;@04780
	push	ax	;@04783
	push	es	;@04784
	pop	ds	;@04785
	call	ALLOC_SEGMENT_ENTRY	;@04786
	mov	ax, word ptr ds:[MODULE_POOL_TOP]	;@04789
	mov	word ptr es:[di+SD_MODULE], ax	;@0478C
	pop	word ptr es:[di+SD_LENGTH]	;@04790
	pop	ax	;@04794
	mov	byte ptr es:[di+SD_ACBP], al	;@04795
	test	al, 0E0h	;@04799
	jne	@@24	;@0479B
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0479D
	pop	word ptr es:[di]	;@047A1
@@24:	pop	bx	;@047A4
	pop	dx	;@047A5
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@047A6
	call	STORE_NAME_PAIR	;@047AA
	push	ds	;@047AD
	pop	es	;@047AE
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@047AF
	pop	ax	;@047B3
	dec	ax	;@047B4
	je	@@25	;@047B5
	jmp	@@20	;@047B7
@@25:	ret	;@047B9
@@26:	cmp	ax, 3	;@047BA
	jb	@@27	;@047BD
	lodsb	;@047BF
	cbw	;@047C0
	and	al, al	;@047C1
	jns	@@27	;@047C3
	sub	al, 80h	;@047C5
	mov	ah, al	;@047C7
	lodsb	;@047C9
@@27:	xchg	ax, cx	;@047CA
@@28:	push	cx	;@047CB
	lodsw	;@047CC
	mov	cx, ax	;@047CD
	and	ax, 0Fh	;@047CF
	mov	bx, cx	;@047D2
	mov	cl, 4	;@047D4
	shr	bx, cl	;@047D6
	shl	bx, 1	;@047D8
	add	bx, word ptr es:[XDICT_LNAME_TABLE]	;@047DA
	mov	dx, word ptr [bx]	;@047DF
	push	es	;@047E1
	pop	ds	;@047E2
	mov	di, 4	;@047E3
	push	di	;@047E6
ifdef	TLINKX
	mov	di, 794h	;=047B7
else
	mov	di, 792h	;@047E7
endif
	call	POOL_ALLOC	;@047EA
	jae	@@29	;@047ED
	call	TABLE_OVERFLOW	;@047EF
@@29:	mov	word ptr es:[di], dx	;@047F2
	mov	cx, 0FFFFh	;@047F5
	jmp	short @@32	;@047F8
@@30:	mov	es, word ptr ds:[EXT_DICT_BUFFER]	;@047FA
	sub	bx, bx	;@047FE
	add	bl, byte ptr es:[si]	;@04800
	jge	@@31	;@04803
	inc	si	;@04805
	sub	bl, 80h	;@04806
	mov	bh, bl	;@04809
	mov	bl, byte ptr es:[si]	;@0480B
@@31:	inc	si	;@0480E
	call	GROUP_ADD_SEGMENT	;@0480F
@@32:	dec	ax	;@04812
	jge	@@30	;@04813
	mov	es, word ptr ds:[MODULE_GROUPS_SEG]	;@04815
	mov	word ptr es:[di+GD_FIRST_SEGMENT], cx	;@04819
	push	ds	;@0481D
	pop	es	;@0481E
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@0481F
	pop	cx	;@04823
	loop	@@28	;@04824
	ret	;@04826
@@33:	cmp	ax, 7	;@04827
	jb	@@34	;@0482A
	lodsb	;@0482C
	cbw	;@0482D
	and	al, al	;@0482E
	jns	@@34	;@04830
	sub	al, 80h	;@04832
	mov	ah, al	;@04834
	lodsb	;@04836
@@34:	mov	cx, ax	;@04837
@@35:	push	cx	;@04839
	sub	bx, bx	;@0483A
	add	bl, byte ptr [si]	;@0483C
	jge	@@36	;@0483E
	inc	si	;@04840
	sub	bl, 80h	;@04841
	mov	bh, bl	;@04844
	mov	bl, byte ptr [si]	;@04846
@@36:	inc	si	;@04848
	and	bx, bx	;@04849
	je	@@37	;@0484B
	dec	bx	;@0484D
	shl	bx, 1	;@0484E
	add	bx, word ptr es:[XDICT_EXTERN_TABLE]	;@04850
	mov	bx, word ptr [bx]	;@04855
	jmp	short @@39	;@04857
@@37:	lodsb	;@04859
	cbw	;@0485A
	and	al, al	;@0485B
	jns	@@38	;@0485D
	sub	al, 80h	;@0485F
	mov	ah, al	;@04861
	lodsb	;@04863
@@38:	mov	cl, 0	;@04864
	call	@@14	;@04866
@@39:	push	es	;@04869
	pop	ds	;@0486A
	push	bx	;@0486B
	and	bx, 3	;@0486C
	shl	bx, 1	;@0486F
	shl	bx, 1	;@04871
	shl	bx, 1	;@04873
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@04875
	pop	bx	;@04879
	mov	dl, 10h	;@0487A
	call	ADD_EXTERN	;@0487C
	push	ds	;@0487F
	pop	es	;@04880
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@04881
	pop	cx	;@04885
	loop	@@35	;@04886
	ret	;@04888
@@40:	cmp	ax, 0Fh	;@04889
	jb	@@41	;@0488C
	lodsb	;@0488E
	cbw	;@0488F
	and	al, al	;@04890
	jns	@@41	;@04892
	sub	al, 80h	;@04894
	mov	ah, al	;@04896
	lodsb	;@04898
@@41:	push	ax	;@04899
	lodsw	;@0489A
	mov	cl, 0	;@0489B
	call	@@14	;@0489D
	push	bx	;@048A0
	cmp	byte ptr [si], 80h	;@048A1
	sbb	si, -2	;@048A4
	sub	bx, bx	;@048A7
	add	bl, byte ptr [si]	;@048A9
	jge	@@42	;@048AB
	inc	si	;@048AD
	sub	bl, 80h	;@048AE
	mov	bh, bl	;@048B1
	mov	bl, byte ptr [si]	;@048B3
@@42:	inc	si	;@048B5
	mov	dl, 0	;@048B6
	or	bx, bx	;@048B8
	jne	@@43	;@048BA
	mov	dl, 2	;@048BC
	lodsw	;@048BE
@@43:	lodsw	;@048BF
	push	es	;@048C0
	pop	ds	;@048C1
	mov	byte ptr ds:[PUBLIC_FLAGS], dl	;@048C2
	mov	word ptr ds:[PUBLIC_OFFSET], ax	;@048C6
	mov	word ptr ds:[PUBLIC_OFFSET+2], 0	;@048C9
	test	dl, 2	;@048CF
	jne	@@44	;@048D2
	dec	bx	;@048D4
	xchg	ax, bx	;@048D5
	mov	ah, 0Ah	;@048D6
	mul	ah	;@048D8
	xchg	ax, bx	;@048DA
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@048DB
@@44:	mov	word ptr ds:[PUBDEF_BASE_SEGMENT], bx	;@048DF
	pop	bx	;@048E3
	push	bx	;@048E4
	and	bx, 3	;@048E5
	shl	bx, 1	;@048E8
	shl	bx, 1	;@048EA
	shl	bx, 1	;@048EC
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@048EE
	pop	bx	;@048F2
	call	DEFINE_PUBLIC	;@048F3
	push	ds	;@048F6
	pop	es	;@048F7
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@048F8
	pop	ax	;@048FC
	dec	ax	;@048FD
	jne	@@41	;@048FE
	ret	;@04900
	db	0Fh dup (0)	;@04901
endif
DEBUG_TYPE_TABLE	label	byte
	db	0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 1, 0, 0, 2, 0
	db	80h, 0FFh, 0FFh, 0FFh, 7Fh, 0, 0, 0, 5, 0, 0, 2, 0, 0, 4, 0
	db	0, 80h, 0FFh, 0FFh, 0FFh, 7Fh, 0, 0, 6, 0, 0, 4, 0, 0, 6, 0
	db	0, 0, 0, 80h, 0FFh, 0FFh, 0FFh, 7Fh, 8, 0, 0, 1, 0, 0, 8, 0
	db	0, 0, 0, 0, 0FFh, 0, 0, 0, 9, 0, 0, 2, 0, 0, 0Ah, 0
	db	0, 0, 0, 0, 0FFh, 0FFh, 0, 0, 0Ah, 0, 0, 4, 0, 0, 0Ch, 0
	db	0, 0, 0, 0, 0FFh, 0FFh, 0FFh, 0FFh, 0Dh, 0, 0, 4, 0, 0, 0, 0
	db	0Fh, 0, 0, 8, 0, 0, 0, 0, 10h, 0, 0, 0Ah, 0, 0, 0, 0
	db	0Eh, 0, 0, 6, 0, 0, 0, 0, 28h, 0, 0, 1, 0, 0, 0, 0
	db	0Ch, 0, 0, 1, 0, 0, 13h, 0, 0, 0, 0, 0, 0FFh, 0, 0, 0
	db	7, 0, 0, 8, 0, 0, 0, 0, 0Bh, 0, 0, 8, 0, 0, 0, 0
	db	2Bh, 0, 0, 0Ah, 0, 0, 0, 0
; DEBUG_OUTPUT_TABLES: a pointer to the buffer, the size of an entry and the count of the entries
DEBUG_OUTPUT_TABLES	label	word
	dw	DEBUG_SYMBOLS_POS, 9, DEBUG_SYMBOLS_COUNT
	dw	DEBUG_SYMBOL_NEXT_POS+4, 10h, DEBUG_MODULES_COUNT
	dw	DEBUG_SYMBOL_NEXT_POS+8, 6, DEBUG_SOURCE_FILES_COUNT
	dw	DEBUG_SCOPES_POS-4, 4, DEBUG_LINES_COUNT
	dw	DEBUG_SCOPES_POS, 0Ch, DEBUG_SCOPES_COUNT
	dw	DEBUG_SEGMENTS_POS, 10h, DEBUG_SEGMENTS_COUNT
	dw	DEBUG_SEGMENTS_POS+4, 8, DEBUG_CORRELATIONS_COUNT
	dw	DEBUG_SCOPES_POS+4, 8, DEBUG_MODULES_COUNT+2
	dw	DEBUG_TYPES_POS, 8, DEBUG_TYPES_COUNT
	dw	DEBUG_TYPES_POS_HIGH+2, 5, DEBUG_MEMBERS_COUNT
	dw	DEBUG_CLASSES_POS, 0Bh, DEBUG_CLASSES_COUNT
	dw	DEBUG_CLASSES_POS+4, 2, DEBUG_PARENTS_COUNT
	dw	DEBUG_SCOPE_CLASSES_POS-4, 8, DEBUG_OVERLOADS_COUNT
	dw	DEBUG_SCOPE_CLASSES_POS, 4, DEBUG_OVERLOADS_COUNT+2
	dw	DEBUG_SCOPE_CLASSES_POS+4, 8, DEBUG_CLASSES_COPY
	dw	COVERAGE_SEGMENTS_POS, 2, COVERAGE_SEGMENT_COUNT
	dw	COVERAGE_OFFSETS_POS, 2, DEBUG_EE_TOTAL_SIZE
; POOL_INIT_OR_DIE: POOL_INIT, or OUT_OF_MEMORY.
POOL_INIT_OR_DIE:	push	ds	;@04A2E
	push	bx	;@04A2F
	push	ax	;@04A30
	OUTCALL	POOL_INIT	;@04A31
	and	ax, ax	;@04A36
	jne	@@1	;@04A38
	ret	;@04A3A
@@1:	jmp	OUT_OF_MEMORY	;@04A3B
; DEBUG_OVERFLOW: too much debug information ("try fewer modules with debug info").
DEBUG_OVERFLOW:	xor	ax, ax	;@04A3E
	push	ax	;@04A40
	mov	ax, M_DEBUG_OVERFLOW	;@04A41
	push	ax	;@04A44
	call FATAL	;@04A45
; SUM_DEBUG_COUNTS: (between the passes, debug information wanted) give every linked module its
; MD_DEBUG_NUMBER (DEBUG_MODULES_COUNT), add the pass 1 counts of each linked module with debug
; information to the debug header totals (4D8h on), number the global debug symbols
; (WALK_DEBUG_SYMBOLS); when a module that is not linked has debug types, build the type remap
; table (linked modules' types renumbered in order, unlinked ones' to 0) and rewrite through it
; each symbol's SY_DEBUG_TYPE at or above TYPE_MAP_BASE; work out the file position of each debug
; table after the image (table at 49C8h), DEBUG_NAMES_POS, DEBUG_INFO_SIZE and DEBUG_SYMBOL_NEXT_POS;
; then clear the header counts for pass 2 (types restart at 17h), allocate the pass 2 debug work
; buffers and write the 0B8h bytes at 4910h (inferred: the 17h predefined types) at DEBUG_TYPES_POS.
SUM_DEBUG_COUNTS:	push	bp	;@04A48
	mov	bp, sp	;@04A49
	sub	sp, 0Ah	;@04A4B
	mov	si, MODULE_POOLS	;@04A4E
	mov	word ptr [bp+SDC_MODULE_POOL], si	;@04A51
	xor	si, si	;@04A54
	mov	word ptr ds:[HAS_SCOPE_CLASSES], si	;@04A56
	push	ds	;@04A5A
	pop	es	;@04A5B
@@1:	push	si	;@04A5C
	and	si, 3	;@04A5D
	shl	si, 1	;@04A60
	shl	si, 1	;@04A62
	shl	si, 1	;@04A64
ifdef	IDE
	LOADSEG	ds, <si+6E4h>	;+35D8
else
	mov	ds, word ptr es:[si+MODULE_POOL_SEGMENTS]	;@04A66
endif
	pop	si	;@04A6B
	mov	bl, byte ptr [si+MD_DEBUG_KIND]	;@04A6C
	mov	bh, 0	;@04A6F
	cmp	word ptr [si+MD_LINK_ORDER], 2	;@04A71
	jb	@@2	;@04A75
	inc	word ptr es:[DEBUG_MODULES_COUNT]	;@04A77
	mov	ax, word ptr es:[DEBUG_MODULES_COUNT]	;@04A7C
	mov	word ptr [si+MD_DEBUG_NUMBER], ax	;@04A80
	and	bx, bx	;@04A83
	je	@@2	;@04A85
	mov	word ptr [bp+SDC_MODULE], si	;@04A87
	lea	si, [si+MD_TYPE_COUNT]	;@04A8A
	mov	di, DEBUG_TYPES_COUNT	;@04A8D
	mov	cx, 3	;@04A90
	call	ADD_WORDS_CHECKED	;@04A93
	mov	si, word ptr [bp+SDC_MODULE]	;@04A96
	lea	si, [si+MD_LOCAL_COUNT]	;@04A99
	mov	di, DEBUG_SCOPES_COUNT-2	;@04A9C
	mov	cx, 5	;@04A9F
	call	ADD_WORDS_CHECKED	;@04AA2
	mov	si, word ptr [bp+SDC_MODULE]	;@04AA5
	mov	di, DEBUG_NAMES_POOL_SIZE-4	;@04AA8
	mov	ax, word ptr [si+MD_CORRELATIONS]	;@04AAB
	add	word ptr es:[di+DH_CORRELATIONS_COUNT], ax	;@04AAE
	mov	ax, word ptr [si+MD_CLASS_COUNT]	;@04AB2
	add	word ptr es:[di+DH_CLASSES_COUNT], ax	;@04AB5
	mov	ax, word ptr [si+MD_PARENT_COUNT]	;@04AB9
	add	word ptr es:[di+DH_PARENTS_COUNT], ax	;@04ABC
	mov	ax, word ptr [si+MD_OVERLOAD_COUNT]	;@04AC0
	add	word ptr es:[di+DH_OVERLOADS_COUNT], ax	;@04AC3
	mov	ax, word ptr [si+MD_EE_SIZE]	;@04AC7
	add	word ptr es:[di+DH_COVERAGE_SIZE], ax	;@04ACA
	mov	ax, word ptr [si+MD_DEBUG_BLOCK_COUNT]	;@04ACE
; Not a debug header field: RECORD_DATA_SEGMENT, which START_DATA_RECORD overwrites in pass 2
; before anything reads it, so the total of the modules' coverage records is lost (the other
; sums go to the header at 4D8h).  It looks like a slip in Borland's code.
	add	word ptr es:[RECORD_DATA_SEGMENT], ax	;@04AD1
	mov	al, byte ptr [si+MD_COMPILER_FLAGS]	;@04AD6
	or	byte ptr es:[HAS_SCOPE_CLASSES], al	;@04AD9
	and	byte ptr [si+MD_COMPILER_FLAGS], 7Fh	;@04ADE
@@2:	cmp	si, word ptr es:[LAST_MODULE_ENTRY]	;@04AE2
	je	@@5	;@04AE7
	add	si, word ptr cs:BUILTIN_NAMES[bx]	;@04AE9
	push	es	;@04AEE
	pop	ds	;@04AEF
	push	di	;@04AF0
	mov	di, word ptr [bp+SDC_MODULE_POOL]	;@04AF1
	cmp	si, word ptr [di+PL_FREE]	;@04AF4
	pop	di	;@04AF7
	jae	@@3	;@04AF8
	push	si	;@04AFA
	add	si, 38h	;@04AFB
	cmp	si, -80h	;@04AFE
	pop	si	;@04B01
	jae	@@3	;@04B02
	jmp	@@1	;@04B04
@@3:	push	di	;@04B07
	mov	di, word ptr [bp+SDC_MODULE_POOL]	;@04B08
	cmp	di, MODULE_POOL2_FREE-2	;@04B0B
	jbe	@@4	;@04B0F
	pop	di	;@04B11
	jmp	short @@5	;@04B12
@@4:	add	di, 8	;@04B14
	mov	word ptr [bp+SDC_MODULE_POOL], di	;@04B17
	and	si, 3	;@04B1A
	inc	si	;@04B1D
	pop	di	;@04B1E
	jmp	@@1	;@04B1F
@@5:	push	es	;@04B22
	pop	ds	;@04B23
	and	word ptr ds:[HAS_SCOPE_CLASSES], 80h	;@04B24
	push	bp	;@04B2A
	mov	word ptr ds:[DEBUG_SYMBOL_NUMBER], 1	;@04B2B
	mov	bp, offset ASSIGN_SYMBOL_NUMBER	;@04B31
	call	WALK_DEBUG_SYMBOLS	;@04B34
	pop	bp	;@04B37
	mov	di, DEBUG_NAMES_POOL_SIZE-4	;@04B38
	mov	ax, word ptr [di+DH_GLOBALS_COUNT]	;@04B3B
	add	word ptr [di+DH_SYMBOLS_COUNT], ax	;@04B3E
	add	word ptr [di+DH_TYPES_COUNT], 17h	;@04B41
	mov	word ptr [di+DH_SCOPE_CLASSES_COUNT], 0	;@04B45
	mov	ax, word ptr [di+DH_CLASSES_COUNT]	;@04B4A
	mov	word ptr [di+DH_MODULE_CLASSES_COUNT], ax	;@04B4D
	or	ax, word ptr [di+DH_OVERLOADS_COUNT]	;@04B50
	je	@@6	;@04B53
	mov	word ptr ds:[MODULE_CLASS_BASE], 0	;@04B55
	mov	ax, word ptr [di+DH_MODULES_COUNT]	;@04B5B
	mov	word ptr [di+DH_MODULE_CLASSES_COUNT], ax	;@04B5E
	cmp	word ptr ds:[HAS_SCOPE_CLASSES], 0	;@04B61
	je	@@6	;@04B66
	mov	ax, word ptr [di+DH_SCOPES_COUNT]	;@04B68
	mov	word ptr [di+DH_SCOPE_CLASSES_COUNT], ax	;@04B6B
@@6:	mov	cx, 18h	;@04B6E
	mov	si, MODULE_POOLS	;@04B71
	mov	word ptr [bp+SDC_MODULE_POOL], si	;@04B74
	xor	si, si	;@04B77
	push	si	;@04B79
	and	si, 3	;@04B7A
	shl	si, 1	;@04B7D
	shl	si, 1	;@04B7F
	shl	si, 1	;@04B81
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@04B83
	pop	si	;@04B87
@@7:	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;@04B88
	and	bx, 0FFh	;@04B8C
	je	@@8	;@04B90
	cmp	word ptr es:[si+MD_TYPE_COUNT], 0	;@04B92
	je	@@8	;@04B97
	cmp	word ptr es:[si+MD_LINK_ORDER], 2	;@04B99
	jb	@@12	;@04B9E
	add	cx, word ptr es:[si+MD_TYPE_COUNT]	;@04BA0
@@8:	cmp	si, word ptr ds:[LAST_MODULE_ENTRY]	;@04BA4
	jne	@@9	;@04BA8
	jmp	@@34	;@04BAA
@@9:	add	si, word ptr cs:BUILTIN_NAMES[bx]	;@04BAD
	push	di	;@04BB2
	mov	di, word ptr [bp+SDC_MODULE_POOL]	;@04BB3
	cmp	si, word ptr [di+PL_FREE]	;@04BB6
	pop	di	;@04BB9
	jae	@@10	;@04BBA
	push	si	;@04BBC
	add	si, 38h	;@04BBD
	cmp	si, -80h	;@04BC0
	pop	si	;@04BC3
	jb	@@7	;@04BC4
@@10:	push	di	;@04BC6
	mov	di, word ptr [bp+SDC_MODULE_POOL]	;@04BC7
	cmp	di, MODULE_POOL2_FREE-2	;@04BCA
	jbe	@@11	;@04BCE
	pop	di	;@04BD0
	jmp	@@34	;@04BD1
@@11:	add	di, 8	;@04BD4
	mov	word ptr [bp+SDC_MODULE_POOL], di	;@04BD7
	and	si, 3	;@04BDA
	inc	si	;@04BDD
	pop	di	;@04BDE
	push	si	;@04BDF
	and	si, 3	;@04BE0
	shl	si, 1	;@04BE3
	shl	si, 1	;@04BE5
	shl	si, 1	;@04BE7
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@04BE9
	pop	si	;@04BED
	jmp	@@7	;@04BEE
ifdef	TLINKX
	jmp	DEBUG_OVERFLOW	;=04BC0
else
	db	0E9h	;@04BF0
	dw	DEBUG_OVERFLOW-$-2	; jmp near ptr DEBUG_OVERFLOW
endif
@@12:	mov	ax, word ptr ds:[DEBUG_TYPES_TOTAL]	;@04BF3
	add	ax, 17h	;@04BF6
	sub	ax, cx	;@04BF9
	inc	ax	;@04BFB
	mov	word ptr ds:[TYPE_MAP_BASE], cx	;@04BFC
	push	si	;@04C00
	or	ax, ax	;@04C01
	jns	@@13	;@04C03
	push	ax	;@04C05
	mov	ax, 0FFFFh	;@04C06
	mov	bx, TYPE_MAP_LOW	;@04C09
	call	POOL_INIT_OR_DIE	;@04C0C
	pop	ax	;@04C0F
	sub	ax, 8000h	;@04C10
	shl	ax, 1	;@04C13
	mov	bx, TYPE_MAP_HIGH	;@04C15
	call	POOL_INIT_OR_DIE	;@04C18
	pop	si	;@04C1B
	jmp	short @@14	;@04C1C
@@13:	shl	ax, 1	;@04C1E
	mov	bx, TYPE_MAP_LOW	;@04C20
	call	POOL_INIT_OR_DIE	;@04C23
	pop	si	;@04C26
@@14:	mov	di, si	;@04C27
	and	di, 3	;@04C29
	shl	di, 1	;@04C2C
	shl	di, 1	;@04C2E
	shl	di, 1	;@04C30
	lea	di, [di+MODULE_POOLS]	;@04C32
	mov	word ptr [bp+SDC_MODULE_POOL], di	;@04C36
	xor	di, di	;@04C39
	mov	ax, word ptr ds:[TYPE_MAP_LOW]	;@04C3B
	mov	word ptr [bp+SDC_TYPE_MAP_SEG], ax	;@04C3E
	mov	ax, word ptr ds:[TYPE_MAP_BASE]	;@04C41
@@15:	push	si	;@04C44
	and	si, 3	;@04C45
	shl	si, 1	;@04C48
	shl	si, 1	;@04C4A
	shl	si, 1	;@04C4C
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@04C4E
	pop	si	;@04C52
	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;@04C53
	and	bx, 0FFh	;@04C57
	je	@@23	;@04C5B
	mov	cx, word ptr es:[si+MD_TYPE_COUNT]	;@04C5D
	jcxz	@@23	;@04C61
	mov	dx, word ptr [bp+SDC_TYPE_MAP_SEG]	;@04C63
	cmp	dx, word ptr ds:[TYPE_MAP_HIGH]	;@04C66
	je	@@16	;@04C6A
	push	di	;@04C6C
	push	cx	;@04C6D
	shl	cx, 1	;@04C6E
	add	di, cx	;@04C70
	pop	cx	;@04C72
	pop	di	;@04C73
	jb	@@19	;@04C74
@@16:	cmp	word ptr es:[si+MD_LINK_ORDER], 2	;@04C76
	mov	es, dx	;@04C7B
	jb	@@18	;@04C7D
@@17:	stosw	;@04C7F
	inc	ax	;@04C80
	loop	@@17	;@04C81
	jmp	short @@23	;@04C83
@@18:	push	ax	;@04C85
	xor	ax, ax	;@04C86
	rep stosw	;@04C88
	pop	ax	;@04C8A
	jmp	short @@23	;@04C8B
@@19:	push	cx	;@04C8D
	mov	cx, di	;@04C8E
	neg	cx	;@04C90
	shr	cx, 1	;@04C92
	push	cx	;@04C94
	cmp	word ptr es:[si+MD_LINK_ORDER], 2	;@04C95
	mov	es, dx	;@04C9A
	jb	@@22	;@04C9C
@@20:	stosw	;@04C9E
	inc	ax	;@04C9F
	loop	@@20	;@04CA0
	pop	dx	;@04CA2
	pop	cx	;@04CA3
	sub	cx, dx	;@04CA4
	mov	dx, word ptr ds:[TYPE_MAP_HIGH]	;@04CA6
	mov	word ptr [bp+SDC_TYPE_MAP_SEG], dx	;@04CAA
	mov	es, dx	;@04CAD
	xor	di, di	;@04CAF
@@21:	stosw	;@04CB1
	inc	ax	;@04CB2
	loop	@@21	;@04CB3
	jmp	short @@23	;@04CB5
@@22:	push	ax	;@04CB7
	xor	ax, ax	;@04CB8
	rep stosw	;@04CBA
	pop	ax	;@04CBC
	pop	dx	;@04CBD
	pop	cx	;@04CBE
	sub	cx, dx	;@04CBF
	mov	dx, word ptr ds:[TYPE_MAP_HIGH]	;@04CC1
	mov	word ptr [bp+SDC_TYPE_MAP_SEG], dx	;@04CC5
	mov	es, dx	;@04CC8
	xor	di, di	;@04CCA
	push	ax	;@04CCC
	xor	ax, ax	;@04CCD
	rep stosw	;@04CCF
	pop	ax	;@04CD1
@@23:	cmp	si, word ptr ds:[LAST_MODULE_ENTRY]	;@04CD2
	je	@@26	;@04CD6
	add	si, word ptr cs:BUILTIN_NAMES[bx]	;@04CD8
	push	di	;@04CDD
	mov	di, word ptr [bp+SDC_MODULE_POOL]	;@04CDE
	cmp	si, word ptr [di+PL_FREE]	;@04CE1
	pop	di	;@04CE4
	jae	@@24	;@04CE5
	push	si	;@04CE7
	add	si, 38h	;@04CE8
	cmp	si, -80h	;@04CEB
	pop	si	;@04CEE
	jae	@@24	;@04CEF
	jmp	@@15	;@04CF1
@@24:	push	di	;@04CF4
	mov	di, word ptr [bp+SDC_MODULE_POOL]	;@04CF5
	cmp	di, MODULE_POOL2_FREE-2	;@04CF8
	jbe	@@25	;@04CFC
	pop	di	;@04CFE
	jmp	short @@26	;@04CFF
@@25:	add	di, 8	;@04D01
	mov	word ptr [bp+SDC_MODULE_POOL], di	;@04D04
	and	si, 3	;@04D07
	inc	si	;@04D0A
	pop	di	;@04D0B
	push	si	;@04D0C
	and	si, 3	;@04D0D
	shl	si, 1	;@04D10
	shl	si, 1	;@04D12
	shl	si, 1	;@04D14
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@04D16
	pop	si	;@04D1A
	jmp	@@15	;@04D1B
@@26:	sub	si, si	;@04D1E
	push	si	;@04D20
	mov	bx, SYMBOL_POOL0_FREE-2	;@04D21
	mov	dx, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@04D24
@@27:	push	si	;@04D28
	and	si, 3	;@04D29
	shl	si, 1	;@04D2C
	shl	si, 1	;@04D2E
	shl	si, 1	;@04D30
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@04D32
	pop	si	;@04D36
	mov	ax, word ptr [bx+PL_FREE]	;@04D37
	push	ds	;@04D3A
	jmp	short @@32	;@04D3B
@@28:	pop	ds	;@04D3D
	push	ds	;@04D3E
	mov	di, word ptr es:[si+SY_DEBUG_TYPE]	;@04D3F
	sub	di, word ptr ds:[TYPE_MAP_BASE]	;@04D43
	jb	@@31	;@04D47
	js	@@29	;@04D49
	shl	di, 1	;@04D4B
	push	ax	;@04D4D
	mov	ax, word ptr ds:[TYPE_MAP_LOW]	;@04D4E
	mov	ds, ax	;@04D51
	pop	ax	;@04D53
	jmp	short @@30	;@04D54
@@29:	sub	di, 8000h	;@04D56
	shl	di, 1	;@04D5A
	pop	ds	;@04D5C
	push	ds	;@04D5D
	push	ax	;@04D5E
	mov	ax, word ptr ds:[TYPE_MAP_HIGH]	;@04D5F
	mov	ds, ax	;@04D62
	pop	ax	;@04D64
@@30:	mov	di, word ptr [di]	;@04D65
	mov	word ptr es:[si+SY_DEBUG_TYPE], di	;@04D67
@@31:	add	si, dx	;@04D6B
@@32:	cmp	si, ax	;@04D6D
	jb	@@28	;@04D6F
	pop	ds	;@04D71
	cmp	bx, SYMBOL_POOL2_FREE-2	;@04D72
	ja	@@33	;@04D76
	add	bx, 8	;@04D78
	pop	si	;@04D7B
	inc	si	;@04D7C
	push	si	;@04D7D
	jmp	@@27	;@04D7E
@@33:	pop	ax	;@04D80
	push	ds	;@04D81
	mov	ax, TYPE_MAP_LOW	;@04D82
	push	ax	;@04D85
	OUTCALL	FREE_HANDLE_BLOCK	;@04D86
	cmp	word ptr ds:[TYPE_MAP_HIGH], -1	;@04D8B
	je	@@34	;@04D90
	push	ds	;@04D92
	mov	ax, TYPE_MAP_HIGH	;@04D93
	push	ax	;@04D96
	OUTCALL	FREE_HANDLE_BLOCK	;@04D97
@@34:	xor	di, di	;@04D9C
	mov	ax, 10h	;@04D9E
	mul	word ptr ds:[HEADER_PARAGRAPHS]	;@04DA1
	xchg	ax, si	;@04DA5
	mov	di, dx	;@04DA6
	add	si, word ptr ds:[IMAGE_SIZE]	;@04DA8
	adc	di, word ptr ds:[IMAGE_SIZE+2]	;@04DAC
	add	si, 0Fh	;@04DB0
	adc	di, 0	;@04DB3
	and	si, -10h	;@04DB6
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@04DB9
	je	@@35	;@04DBE
	add	si, 10h	;@04DC0
	adc	di, 0	;@04DC3
@@35:	add	si, 30h	;@04DC6
	adc	di, 0	;@04DC9
	xor	ax, ax	;@04DCC
	cmp	word ptr ds:[DEBUG_CLASSES_COPY], 0	;@04DCE
	jne	@@36	;@04DD3
	cmp	word ptr ds:[DEBUG_EE_TOTAL_SIZE], 0	;@04DD5
	je	@@38	;@04DDA
	mov	ax, word ptr ds:[DEBUG_SEGMENTS_COUNT]	;@04DDC
	mov	word ptr ds:[COVERAGE_SEGMENT_COUNT], ax	;@04DDF
@@36:	mov	ax, 20h	;@04DE2
	cmp	byte ptr ds:[OPTION_Z2], 1	;@04DE5
	jne	@@37	;@04DEA
	sub	ax, 14h	;@04DEC
@@37:	add	si, ax	;@04DEF
	adc	di, 0	;@04DF1
@@38:	mov	word ptr ds:[DEBUG_EXTENSION_SIZE], ax	;@04DF4
	mov	word ptr [bp+SDC_START_POS_LOW], si	;@04DF7
	mov	word ptr [bp+SDC_START_POS_HIGH], di	;@04DFA
	push	bp	;@04DFD
	mov	bp, offset DEBUG_OUTPUT_TABLES	;@04DFE
	mov	cx, 11h	;@04E01
@@39:	mov	bx, word ptr cs:[bp]	;@04E04
	mov	word ptr [bx], si	;@04E08
	mov	word ptr [bx+2], di	;@04E0A
	mov	ax, word ptr cs:[bp+2]	;@04E0D
	mov	bx, word ptr cs:[bp+4]	;@04E11
	mul	word ptr [bx]	;@04E15
	add	si, ax	;@04E17
	adc	di, dx	;@04E19
	add	bp, 6	;@04E1B
	loop	@@39	;@04E1E
	pop	bp	;@04E20
	mov	word ptr ds:[DEBUG_NAMES_POS], si	;@04E21
	mov	word ptr ds:[DEBUG_NAMES_POS+2], di	;@04E25
	sub	si, word ptr [bp+SDC_START_POS_LOW]	;@04E29
	sbb	di, word ptr [bp+SDC_START_POS_HIGH]	;@04E2C
	mov	word ptr ds:[DEBUG_INFO_SIZE], si	;@04E2F
	mov	word ptr ds:[DEBUG_INFO_SIZE+2], di	;@04E33
	mov	di, DEBUG_NAMES_POOL_SIZE-4	;@04E37
	mov	ax, 9	;@04E3A
	mul	word ptr [di+DH_GLOBALS_COUNT]	;@04E3D
	add	ax, word ptr ds:[DEBUG_SYMBOLS_POS]	;@04E40
	adc	dx, word ptr ds:[DEBUG_SYMBOLS_POS+2]	;@04E44
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS], ax	;@04E48
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS+2], dx	;@04E4B
	mov	ax, word ptr [di+DH_GLOBALS_COUNT]	;@04E4F
	mov	word ptr [di+DH_SYMBOLS_COUNT], ax	;@04E52
	xor	ax, ax	;@04E55
	mov	word ptr [di+DH_LINES_COUNT], ax	;@04E57
	mov	word ptr [di+DH_SCOPES_COUNT], ax	;@04E5A
	mov	word ptr [di+DH_LOCALS_COUNT], ax	;@04E5D
	mov	word ptr [di+DH_TYPES_COUNT], 17h	;@04E60
	mov	word ptr [di+DH_MEMBERS_COUNT], ax	;@04E65
	mov	word ptr [di+DH_SOURCES_COUNT], ax	;@04E68
	mov	word ptr [di+DH_MODULES_COUNT], ax	;@04E6B
	mov	word ptr [di+DH_SEGMENTS_COUNT], ax	;@04E6E
	mov	word ptr [di+DH_CORRELATIONS_COUNT], ax	;@04E71
	mov	word ptr [di+DH_PARENTS_COUNT], ax	;@04E74
	mov	word ptr [di+DH_OVERLOADS_COUNT], ax	;@04E77
	mov	word ptr [di+DH_CLASSES_COUNT], ax	;@04E7A
	mov	ax, 2*INPUT_BUFFER_SIZE	;@04E7D
	mov	bx, MODULE_NAME_BUFFER-2	;@04E80
	call	POOL_INIT_OR_DIE	;@04E83
	mov	word ptr ds:[NAME_CHAIN_TABLE], 0	;@04E86
	mov	ax, 16h	;@04E8C
	mul	word ptr ds:[MAX_MODULE_SCOPES]	;@04E8F
	mov	bx, DEBUG_SEGMENTS_PTR-2	;@04E93
	call	POOL_INIT_OR_DIE	;@04E96
	mov	ax, 8	;@04E99
	mul	word ptr ds:[MAX_MODULE_CORRELATIONS]	;@04E9C
	mov	bx, CORRELATION_INDEX_PTR-2	;@04EA0
	call	POOL_INIT_OR_DIE	;@04EA3
	mov	ax, word ptr ds:[MAX_MODULE_CORRELATIONS]	;@04EA6
	shl	ax, 1	;@04EA9
	mov	bx, LOCAL_SYMBOLS_PTR-2	;@04EAB
	call	POOL_INIT_OR_DIE	;@04EAE
	mov	ax, 9	;@04EB1
	mul	word ptr ds:[MAX_MODULE_LOCALS]	;@04EB4
	mov	bx, LOCAL_LIST_PTR-2	;@04EB8
	call	POOL_INIT_OR_DIE	;@04EBB
	mov	ax, word ptr ds:[MAX_MODULE_LOCALS]	;@04EBE
	shl	ax, 1	;@04EC1
	mov	bx, SCOPE_STACK_TOP-2	;@04EC3
	call	POOL_INIT_OR_DIE	;@04EC6
	mov	ax, 7FDh	;@04EC9
	mov	bx, DEBUG_SCOPE_CLASSES_POS+8	;@04ECC
	call	POOL_INIT_OR_DIE	;@04ECF
	mov	ax, word ptr ds:[MAX_COVERAGE_OFFSETS]	;@04ED2
	shl	ax, 1	;@04ED5
	mov	bx, word ptr ds:[MAX_COVERAGE_RECORDS]	;@04ED7
	shl	bx, 1	;@04EDB
	shl	bx, 1	;@04EDD
	add	ax, bx	;@04EDF
	mov	bx, COVERAGE_INDEX_PTR-2	;@04EE1
	call	POOL_INIT_OR_DIE	;@04EE4
	mov	ax, word ptr ds:[MAX_COVERAGE_RECORDS]	;@04EE7
	shl	ax, 1	;@04EEA
	mov	bx, COVERAGE_OFFSETS_POS-2	;@04EEC
	call	POOL_INIT_OR_DIE	;@04EEF
	xor	ax, ax	;@04EF2
	mov	word ptr ds:[SCOPE_STACK_PTR], ax	;@04EF4
	mov	word ptr ds:[CORRELATION_PTR], ax	;@04EF7
	mov	word ptr ds:[CORRELATION_INDEX_PTR], ax	;@04EFA
	mov	word ptr ds:[LOCAL_SYMBOLS_PTR], ax	;@04EFD
	mov	word ptr ds:[LOCAL_LIST_PTR], ax	;@04F00
	mov	word ptr ds:[DEBUG_SEGMENTS_PTR], ax	;@04F03
	mov	word ptr ds:[COVERAGE_BUFFER_PTR], ax	;@04F06
	mov	word ptr ds:[COVERAGE_INDEX_PTR], ax	;@04F09
	xor	ax, ax	;@04F0C
	mov	word ptr ds:[NEW_NAME_COUNT], ax	;@04F0E
	mov	word ptr ds:[NAME_BLOCK_FILL], ax	;@04F11
	mov	word ptr ds:[NAME_BLOCK_LIMIT], 7FDh	;@04F14
	mov	word ptr ds:[NAME_BLOCK_HANDLE], DEBUG_SCOPE_CLASSES_POS+8	;@04F1A
	mov	word ptr ds:[NAME_ENTRY_BYTES], ax	;@04F20
	mov	word ptr ds:[NAME_ENTRY_BYTES+2], ax	;@04F23
	mov	word ptr ds:[DEBUG_NAME_OFFSET], ax	;@04F26
	mov	word ptr ds:[MODULE_TYPE_BASE], ax	;@04F29
	mov	byte ptr ds:[HASH_LOOKUP_MODE], 2	;@04F2C
	les	di, dword ptr ds:[NAME_CHAIN_TABLE]	;@04F31
	mov	cx, INPUT_BUFFER_SIZE	;@04F35
	rep stosw	;@04F38
	mov	ax, word ptr ds:[DEBUG_TYPES_POS]	;@04F3A
	mov	dx, word ptr ds:[DEBUG_TYPES_POS_HIGH]	;@04F3D
	mov	si, offset DEBUG_TYPE_TABLE	;@04F41
	mov	cx, 0B8h	;@04F44
	add	word ptr ds:[DEBUG_TYPES_POS], cx	;@04F47
	adc	word ptr ds:[DEBUG_TYPES_POS_HIGH], 0	;@04F4B
ifdef	IDE
	mov	word ptr ds:[CODE_SEGMENT_WORD], cs	;+3B0D
endif
ifdef	TLINKX
	mov	bx, 480h	;=04F20
else
	mov	bx, IMAGE_LAST_PAGE-2	;@04F50
endif
	call IMAGE_WRITE_FAR	;@04F53
	mov	sp, bp	;@04F56
	pop	bp	;@04F58
	ret	;@04F59
; WALK_DEBUG_SYMBOLS: call the routine in BP (ES:SI = the symbol) for each symbol in the
; sort list (SORT_LIST_SEG, up to SORT_LIST_END; the publics from BUILD_PUBLIC_LIST) that has a
; name (SY_NAME not FFFFh) and is linked (SYMBOL_IS_LINKED). SUM_DEBUG_COUNTS passes
; ASSIGN_SYMBOL_NUMBER, WRITE_DEBUG_TABLES passes WRITE_DEBUG_NAME (formerly NUMBER_DEBUG_SYMBOLS).
WALK_DEBUG_SYMBOLS:	xor	bx, bx	;@04F5A
	jmp	short @@3	;@04F5C
@@1:	LOADTAB	es, <SORT_LIST_SEG>	;@04F5E
	mov	si, word ptr es:[bx]	;@04F62
	push	si	;@04F65
	and	si, 3	;@04F66
	shl	si, 1	;@04F69
	shl	si, 1	;@04F6B
	shl	si, 1	;@04F6D
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@04F6F
	pop	si	;@04F73
	cmp	word ptr es:[si+SY_NAME], -1	;@04F74
	je	@@2	;@04F79
	push	di	;@04F7B
	mov	di, si	;@04F7C
	call SYMBOL_IS_LINKED	;@04F7E
	pop	di	;@04F81
	jae	@@2	;@04F82
	push	bx	;@04F84
	push	bp	;@04F85
	call	bp	;@04F86
	pop	bp	;@04F88
	pop	bx	;@04F89
@@2:	inc	bx	;@04F8A
	inc	bx	;@04F8B
@@3:	cmp	bx, word ptr ds:[SORT_LIST_END]	;@04F8C
	jb	@@1	;@04F90
	ret	;@04F92
; ASSIGN_SYMBOL_NUMBER: (WALK_DEBUG_SYMBOLS callback from SUM_DEBUG_COUNTS) give the
; symbol at ES:SI the next debug symbol number (DEBUG_SYMBOL_NUMBER), take its type from the
; name's NM_DEBUG_TYPE when SY_DEBUG_TYPE is 0, give its name the next debug name number
; (DEBUG_NAMES_COUNT, kept in NM_DEBUG_NAME), add the name's length+1 to DEBUG_NAMES_POOL_SIZE,
; and count it in DEBUG_GLOBALS_COUNT.
ASSIGN_SYMBOL_NUMBER:	mov	ax, word ptr ds:[DEBUG_SYMBOL_NUMBER]	;@04F93
	mov	word ptr es:[si+SY_DEBUG_NUMBER], ax	;@04F96
	inc	word ptr ds:[DEBUG_SYMBOL_NUMBER]	;@04F9A
	mov	bx, word ptr es:[si+SY_NAME]	;@04F9E
	cmp	word ptr es:[si+SY_DEBUG_TYPE], 0	;@04FA2
	jne	@@1	;@04FA7
	mov	bx, word ptr es:[si+SY_NAME]	;@04FA9
	push	bx	;@04FAD
	and	bx, 3	;@04FAE
	shl	bx, 1	;@04FB1
	shl	bx, 1	;@04FB3
	shl	bx, 1	;@04FB5
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@04FB7
	pop	bx	;@04FBB
	mov	ax, word ptr es:[bx-6]	;@04FBC
	push	si	;@04FC0
	and	si, 3	;@04FC1
	shl	si, 1	;@04FC4
	shl	si, 1	;@04FC6
	shl	si, 1	;@04FC8
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@04FCA
	pop	si	;@04FCE
	mov	word ptr es:[si+SY_DEBUG_TYPE], ax	;@04FCF
@@1:	push	bx	;@04FD3
	and	bx, 3	;@04FD4
	shl	bx, 1	;@04FD7
	shl	bx, 1	;@04FD9
	shl	bx, 1	;@04FDB
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@04FDD
	pop	bx	;@04FE1
	mov	al, byte ptr es:[bx+NM_LENGTH]	;@04FE2
	and	ax, 3Fh	;@04FE6
	inc	ax	;@04FE9
	add	word ptr ds:[DEBUG_NAMES_POOL_SIZE], ax	;@04FEA
	adc	word ptr ds:[DEBUG_NAMES_POOL_SIZE+2], 0	;@04FEE
	inc	word ptr ds:[DEBUG_NAMES_COUNT]	;@04FF3
	mov	ax, word ptr ds:[DEBUG_NAMES_COUNT]	;@04FF7
	mov	word ptr es:[bx-4], ax	;@04FFA
	inc	word ptr ds:[DEBUG_GLOBALS_COUNT]	;@04FFE
	ret	;@05002
; WRITE_DEBUG_NAME: (WALK_DEBUG_SYMBOLS callback from WRITE_DEBUG_TABLES) write the
; name of the symbol at ES:SI, zero-terminated and without its length byte, at DEBUG_NAMES_POS
; (advancing it), set DEBUG_NAME_OFFSET to the name's debug name number (NM_DEBUG_NAME), then
; WRITE_DEBUG_SYMBOL. Clears bits 6-7 of the name's NM_LENGTH in passing.
WRITE_DEBUG_NAME:	push	si	;@05003
	push	ds	;@05004
	mov	si, word ptr es:[si+SY_NAME]	;@05005
	push	ds	;@05009
	pop	es	;@0500A
	push	si	;@0500B
	and	si, 3	;@0500C
	shl	si, 1	;@0500F
	shl	si, 1	;@05011
	shl	si, 1	;@05013
	LOADSEG	ds, <si+NAME_POOL_SEGMENTS>	;@05015
	pop	si	;@05019
	mov	ax, word ptr [si-4]	;@0501A
	mov	word ptr es:[DEBUG_NAME_OFFSET], ax	;@0501D
	inc	si	;@05021
	inc	si	;@05022
	mov	cx, 3Fh	;@05023
	and	cl, byte ptr [si]	;@05026
	mov	byte ptr [si], cl	;@05028
	inc	cx	;@0502A
	mov	bx, cx	;@0502B
	add	bx, si	;@0502D
	mov	al, 0	;@0502F
	xchg	byte ptr [bx], al	;@05031
	pop	ds	;@05033
	push	ax	;@05034
	push	bx	;@05035
	mov	ax, word ptr ds:[DEBUG_NAMES_POS]	;@05036
	mov	dx, word ptr ds:[DEBUG_NAMES_POS+2]	;@05039
	add	word ptr ds:[DEBUG_NAMES_POS], cx	;@0503D
	adc	word ptr ds:[DEBUG_NAMES_POS+2], 0	;@05041
	dec	si	;@05046
	dec	si	;@05047
	mov	bx, si	;@05048
	and	bx, 3	;@0504A
	shl	bx, 1	;@0504D
	shl	bx, 1	;@0504F
	shl	bx, 1	;@05051
	lea	bx, [bx+NAME_POOL_SEGMENTS]	;@05053
	push	si	;@05057
	add	si, 3	;@05058
	call	IMAGE_WRITE_FAR	;@0505B
	pop	si	;@0505E
	push	si	;@0505F
	and	si, 3	;@05060
	shl	si, 1	;@05063
	shl	si, 1	;@05065
	shl	si, 1	;@05067
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@05069
	pop	si	;@0506D
	pop	bx	;@0506E
	pop	ax	;@0506F
	mov	byte ptr es:[bx], al	;@05070
	pop	si	;@05073
	push	si	;@05074
	and	si, 3	;@05075
	shl	si, 1	;@05078
	shl	si, 1	;@0507A
	shl	si, 1	;@0507C
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@0507E
	pop	si	;@05082
	call	WRITE_DEBUG_SYMBOL	;@05083
	ret	;@05086
; COMPARE_BY_GROUP: the sort comparison for segments: when their classes differ, the overlay
; class (44Eh) and @OVYDATA (450h) sort specially; otherwise by frame (SG_FRAME), then offset
; in it (SG_OFFSET), then entry address.
COMPARE_BY_GROUP:	push	ax	;@05087
	push	bx	;@05088
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@05089
	mov	ax, word ptr es:[si+SD_CLASS]	;@0508D
	mov	bx, word ptr es:[di+SD_CLASS]	;@05091
	cmp	ax, bx	;@05095
	je	@@3	;@05097
	cmp	ax, word ptr ds:[OVERLAY_CLASS_NAME]	;@05099
	je	@@2	;@0509D
	cmp	bx, word ptr ds:[OVERLAY_CLASS_NAME]	;@0509F
	je	@@1	;@050A3
	cmp	ax, word ptr ds:[OVYDATA_NAME]	;@050A5
	je	@@2	;@050A9
	cmp	bx, word ptr ds:[OVYDATA_NAME]	;@050AB
	jne	@@3	;@050AF
@@1:	stc	;@050B1
	jmp	short @@4	;@050B2
@@2:	clc	;@050B4
	jmp	short @@4	;@050B5
@@3:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@050B7
	mov	ax, word ptr es:[si]	;@050BB
	cmp	ax, word ptr es:[di]	;@050BE
	jne	@@4	;@050C1
	mov	ax, word ptr es:[si+SG_OFFSET]	;@050C3
	cmp	ax, word ptr es:[di+SG_OFFSET]	;@050C7
	je	@@5	;@050CB
@@4:	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@050CD
	pop	bx	;@050D1
	pop	ax	;@050D2
	ret	;@050D3
@@5:	cmp	si, di	;@050D4
	jmp	@@4	;@050D6
; BUILD_DEBUG_SEGMENTS: (LINK, with debug information, after SUM_DEBUG_COUNTS) build the
; debug segment table: clear every segment's SG_MARK, gathering the marked (bit 0) segments that
; are not dropped (SD_ACBP not FFh) into RECORD_DATA_BUFFER; allocate DEBUG_SEGMENTS_COUNT 16-byte
; entries at handle 371h (DEBUG_SEGMENTS_PTR), sort them with COMPARE_BY_GROUP, give each segment
; its SG_DEBUG_NUMBER (1..255, wrapping to 1; same byte as SG_MARK), and fill each entry with the
; MD_DEBUG_NUMBER of its module, its frame (FRAME_OF_SEGMENT), SG_OFFSET and SD_LENGTH (scope and
; correlation fields 0); set DEBUG_SEGMENTS_END. With no marked segment DEBUG_SEGMENTS_END gets
; the caller's BX (never set here) (formerly RESET_SEGMENT_MARKS).
BUILD_DEBUG_SEGMENTS:	push	si	;@050D8
	push	di	;@050D9
	xor	si, si	;@050DA
	mov	di, RECORD_DATA_BUFFER	;@050DC
	mov	dx, word ptr ds:[SEGDEF_TABLE_END]	;@050DF
	jmp	short @@3	;@050E3
@@1:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@050E5
	mov	al, 0	;@050E9
	xchg	byte ptr es:[si+SG_MARK], al	;@050EB
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@050EF
	cmp	byte ptr es:[si+SD_ACBP], 0FFh	;@050F3
	je	@@2	;@050F8
	test	al, 1	;@050FA
	je	@@2	;@050FC
	mov	word ptr [di], si	;@050FE
	inc	di	;@05100
	inc	di	;@05101
@@2:	add	si, 0Ah	;@05102
@@3:	cmp	si, dx	;@05105
	jb	@@1	;@05107
	sub	di, RECORD_DATA_BUFFER	;@05109
	jne	@@4	;@0510D
	jmp	@@6	;@0510F
@@4:	mov	ax, di	;@05112
	shr	ax, 1	;@05114
	mov	word ptr ds:[DEBUG_SEGMENTS_COUNT], ax	;@05116
	mov	dx, 10h	;@05119
	mul	dx	;@0511C
	push	ax	;@0511E
	push	di	;@0511F
	mov	bx, CORRELATION_PTR-2	;@05120
	call	POOL_INIT_OR_DIE	;@05123
	les	di, dword ptr ds:[DEBUG_SEGMENTS_PTR]	;@05126
	mov	si, RECORD_DATA_BUFFER	;@0512A
	mov	cx, word ptr ds:[DEBUG_SEGMENTS_COUNT]	;@0512D
	rep movsw	;@05131
	mov	bp, offset COMPARE_BY_GROUP	;@05133
	pop	cx	;@05136
	push	cx	;@05137
	call SORT	;@05138
	pop	cx	;@0513B
	pop	di	;@0513C
	mov	si, cx	;@0513D
	sub	di, 2	;@0513F
	sub	si, 2	;@05142
	push	ds	;@05145
	push	es	;@05146
	pop	ds	;@05147
	std	;@05148
	shr	cx, 1	;@05149
	rep movsw	;@0514B
	pop	ds	;@0514D
	cld	;@0514E
	add	di, 2	;@0514F
	mov	dl, 0	;@05152
	sub	bx, bx	;@05154
@@5:	add	dl, 1	;@05156
	adc	dl, 0	;@05159
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@0515C
	mov	si, word ptr es:[di]	;@05160
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@05163
	mov	byte ptr es:[si+SG_DEBUG_NUMBER], dl	;@05167
	push	word ptr es:[si+SG_OFFSET]	;@0516B
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0516F
	push	word ptr es:[si+SD_LENGTH]	;@05173
	push	word ptr es:[si+SD_MODULE]	;@05177
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0517B
	mov	si, word ptr es:[si]	;@0517F
	call FRAME_OF_SEGMENT	;@05182
	pop	si	;@05185
	push	si	;@05186
	and	si, 3	;@05187
	shl	si, 1	;@0518A
	shl	si, 1	;@0518C
	shl	si, 1	;@0518E
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@05190
	pop	si	;@05194
	mov	si, word ptr es:[si+MD_DEBUG_NUMBER]	;@05195
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@05199
	mov	word ptr es:[bx], si	;@0519D
	mov	word ptr es:[bx+DSG_FRAME], ax	;@051A0
	pop	word ptr es:[bx+DSG_LENGTH]	;@051A4
	pop	word ptr es:[bx+DSG_OFFSET]	;@051A8
	sub	ax, ax	;@051AC
	mov	word ptr es:[bx+DSG_SCOPE_INDEX], ax	;@051AE
	mov	word ptr es:[bx+DSG_SCOPE_COUNT], ax	;@051B2
	mov	word ptr es:[bx+DSG_CORREL_INDEX], ax	;@051B6
	mov	word ptr es:[bx+DSG_CORREL_COUNT], ax	;@051BA
	add	bx, 10h	;@051BE
	add	di, 2	;@051C1
	cmp	di, bx	;@051C4
	JFAR	ja, jbe, @@5	;@051C6
@@6:	mov	word ptr ds:[DEBUG_SEGMENTS_END], bx	;@051C8
	pop	di	;@051CC
	pop	si	;@051CD
	ret	;@051CE
; ADD_WORDS_CHECKED: add CX words at SI to the words at ES:DI; a carry is a debug information
; overflow.
ADD_WORDS_CHECKED:	lodsw	;@051CF
	add	ax, word ptr es:[di]	;@051D0
	jb	@@1	;@051D3
	stosw	;@051D5
	loop	ADD_WORDS_CHECKED	;@051D6
	ret	;@051D8
@@1:	jmp	DEBUG_OVERFLOW	;@051D9
; WRITE_AT: write CX bytes from [BP]:SI (BP points at the segment word, usually
; DS_SEGMENT_SLOT) at the image offset in the doubleword [BX], advancing it.
WRITE_AT:	mov	ax, word ptr [bx]	;@051DC
	mov	dx, word ptr [bx+2]	;@051DE
	add	word ptr [bx], cx	;@051E1
	adc	word ptr [bx+2], 0	;@051E3
	mov	bx, bp	;@051E7
	call IMAGE_WRITE_FAR	;@051E9
	ret	;@051EC
; DEBUG_NAME_NUMBER: the debug name number of the counted name at ES:SI (AH: HASH_NAME
; flags), in AX: the hash-table name's NM_DEBUG_NAME when it has one, else the number of its
; node in the debug chain lists (NAME_CHAIN_TABLE, by HASH_BUCKET); a name in neither gets a
; new node in the current name block (grown by 800h, or a new block; OUT_OF_MEMORY if that
; fails) with the next DEBUG_NAMES_COUNT, its length+1 added to DEBUG_NAMES_POOL_SIZE, its node
; size to NAME_ENTRY_BYTES, and NEW_NAME_COUNT counted; WRITE_DEBUG_TABLES writes those names
; out at the end (formerly FIND_NAME_ENTRY).
DEBUG_NAME_NUMBER:	push	si	;@051ED
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@051EE
	call HASH_NAME	;@051F2
	pop	dx	;@051F5
	jb	@@1	;@051F6
	mov	ax, word ptr es:[bx-4]	;@051F8
	and	ax, ax	;@051FC
	je	@@1	;@051FE
	ret	;@05200
@@1:	mov	es, word ptr ds:[HASH_NAME_SEGMENT]	;@05201
	mov	ax, word ptr ds:[HASH_BUCKET]	;@05205
	shl	ax, 1	;@05208
	mov	word ptr ds:[NAME_CHAIN_HANDLE], MODULE_NAME_BUFFER-2	;@0520A
	lds	bx, dword ptr ds:[NAME_CHAIN_TABLE]	;@05210
	add	bx, ax	;@05214
@@2:	mov	si, word ptr [bx]	;@05216
	and	si, si	;@05218
	je	@@4	;@0521A
	push	ds	;@0521C
	push	bx	;@0521D
	mov	bp, word ptr [bx+2]	;@0521E
	mov	ds, word ptr TABLES_SEGMENT	;@05221
	mov	word ptr ds:[NAME_CHAIN_HANDLE], si	;@05226
	mov	ds, word ptr [si]	;@0522A
	lea	si, [bp+FNE_NODE_NAME]	;@0522C
	mov	di, dx	;@0522F
	lodsb	;@05231
	scasb	;@05232
	jne	@@3	;@05233
	and	ax, 3Fh	;@05235
	mov	cx, ax	;@05238
	repe cmpsb	;@0523A
	jne	@@3	;@0523C
	mov	ax, word ptr ds:[bp+FNE_NODE_NUMBER]	;@0523E
	add	sp, 4	;@05242
	mov	ds, word ptr TABLES_SEGMENT	;@05245
	ret	;@0524A
@@3:	add	sp, 4	;@0524B
	mov	bx, bp	;@0524E
	jmp	@@2	;@05250
@@4:	mov	si, dx	;@05252
	mov	al, byte ptr es:[si]	;@05254
	and	ax, 3Fh	;@05257
	inc	ax	;@0525A
	mov	cx, ax	;@0525B
	add	ax, 7	;@0525D
	push	es	;@05260
	mov	ds, word ptr TABLES_SEGMENT	;@05261
@@5:	mov	di, word ptr ds:[NAME_BLOCK_FILL]	;@05266
	add	di, ax	;@0526A
	jb	@@6	;@0526C
	add	di, 2	;@0526E
	jb	@@6	;@05271
	cmp	di, word ptr ds:[NAME_BLOCK_LIMIT]	;@05273
	ja	@@6	;@05277
	add	word ptr ds:[NAME_ENTRY_BYTES], ax	;@05279
	adc	word ptr ds:[NAME_ENTRY_BYTES+2], 0	;@0527D
	add	word ptr ds:[DEBUG_NAMES_POOL_SIZE], cx	;@05282
	adc	word ptr ds:[DEBUG_NAMES_POOL_SIZE+2], 0	;@05286
	dec	di	;@0528B
	dec	di	;@0528C
	xchg	word ptr ds:[NAME_BLOCK_FILL], di	;@0528D
	mov	si, word ptr ds:[NAME_BLOCK_HANDLE]	;@05291
	mov	ax, ds	;@05295
	push	bx	;@05297
	mov	bx, word ptr ds:[NAME_CHAIN_HANDLE]	;@05298
	mov	ds, word ptr [bx]	;@0529C
	pop	bx	;@0529E
	mov	word ptr [bx+2], di	;@0529F
	mov	word ptr [bx], si	;@052A2
	mov	ds, ax	;@052A4
	mov	es, word ptr [si]	;@052A6
	mov	si, dx	;@052A8
	xor	ax, ax	;@052AA
	stosw	;@052AC
	stosw	;@052AD
	inc	word ptr ds:[DEBUG_NAMES_COUNT]	;@052AE
	mov	ax, word ptr ds:[DEBUG_NAMES_COUNT]	;@052B2
	stosw	;@052B5
	mov	dx, ds	;@052B6
	pop	ds	;@052B8
	lodsb	;@052B9
	and	al, 3Fh	;@052BA
	stosb	;@052BC
	dec	cx	;@052BD
	shr	cx, 1	;@052BE
	rep movsw	;@052C0
	rcl	cx, 1	;@052C2
	rep movsb	;@052C4
	xor	al, al	;@052C6
	stosb	;@052C8
	mov	ds, dx	;@052C9
	mov	ax, word ptr ds:[DEBUG_NAMES_COUNT]	;@052CB
	inc	word ptr ds:[NEW_NAME_COUNT]	;@052CE
	ret	;@052D2
@@6:	push	ax	;@052D3
	push	bx	;@052D4
	push	cx	;@052D5
	push	dx	;@052D6
	add	word ptr ds:[NAME_BLOCK_LIMIT], 800h	;@052D7
	jb	@@9	;@052DD
	push	ds	;@052DF
	push	word ptr ds:[NAME_BLOCK_HANDLE]	;@052E0
	push	word ptr ds:[NAME_BLOCK_LIMIT]	;@052E4
	OUTCALL	RESIZE_POOL_BLOCK	;@052E8
@@7:	and	ax, ax	;@052ED
	jne	@@8	;@052EF
	pop	dx	;@052F1
	pop	cx	;@052F2
	pop	bx	;@052F3
	pop	ax	;@052F4
	jmp	@@5	;@052F5
@@8:	jmp	OUT_OF_MEMORY	;@052F8
@@9:	mov	di, word ptr ds:[NAME_BLOCK_HANDLE]	;@052FB
	mov	es, word ptr [di]	;@052FF
	mov	di, word ptr ds:[NAME_BLOCK_FILL]	;@05301
	mov	ax, 0FFFFh	;@05305
	stosw	;@05308
	add	word ptr ds:[NAME_BLOCK_HANDLE], 2	;@05309
	mov	ax, 7FDh	;@0530E
	mov	word ptr ds:[NAME_BLOCK_LIMIT], ax	;@05311
	mov	word ptr ds:[NAME_BLOCK_FILL], 0	;@05314
	push	ds	;@0531A
	push	word ptr ds:[NAME_BLOCK_HANDLE]	;@0531B
	push	ax	;@0531F
	OUTCALL	POOL_INIT	;@05320
	jmp	@@7	;@05325
; NAME_LOOKUP_COPY: copy the counted name at ES:SI to the buffer at 2C5h, upper-cased when
; AL is not 0, and return in AX its debug name number (DEBUG_NAME_NUMBER, AH = name flags; a
; missing name is added). For a C++ name (`@...$...`, `$` not after `@`) the part before the
; `$` is first given a debug name number as well (result discarded).
NAME_LOOKUP_COPY:	push	bp	;@05327
	push	ax	;@05328
	push	ds	;@05329
	push	es	;@0532A
	pop	ds	;@0532B
	pop	es	;@0532C
	mov	di, MODULE_NAME_BUFFER+9	;@0532D
	cmp	al, 0	;@05330
	jne	@@1	;@05332
	lodsb	;@05334
	and	ax, 3Fh	;@05335
	stosb	;@05338
	mov	cx, ax	;@05339
	shr	cx, 1	;@0533B
	rep movsw	;@0533D
	rcl	cx, 1	;@0533F
	rep movsb	;@05341
	jmp	short @@4	;@05343
@@1:	lodsb	;@05345
	and	ax, 3Fh	;@05346
	stosb	;@05349
	mov	cx, ax	;@0534A
	jcxz	@@4	;@0534C
@@2:	lodsb	;@0534E
	cmp	al, 61h	;@0534F
	jb	@@3	;@05351
	cmp	al, 7Ah	;@05353
ifdef	IDE
	db	077h	;+3FA3
	db	2, 2Ch, 20h	;+3FA4
else
	ja	@@3	;@05355
	sub	al, 20h	;@05357
endif
@@3:	stosb	;@05359
	loop	@@2	;@0535A
@@4:	push	es	;@0535C
	pop	ds	;@0535D
	mov	si, MODULE_NAME_BUFFER+9	;@0535E
	cmp	byte ptr es:[si+1], 40h	;@05361
	jne	@@6	;@05366
	mov	al, byte ptr es:[si]	;@05368
	and	ax, 3Fh	;@0536B
	mov	cx, ax	;@0536E
	jcxz	@@6	;@05370
	xor	bx, bx	;@05372
@@5:	inc	bx	;@05374
	cmp	byte ptr es:[bx+si], 24h	;@05375
	loopne	@@5	;@05379
	jne	@@6	;@0537B
	cmp	byte ptr es:[bx+si-1], 40h	;@0537D
	je	@@6	;@05382
	push	si	;@05384
	push	es	;@05385
	mov	al, byte ptr es:[si]	;@05386
	push	ax	;@05389
	dec	bl	;@0538A
	mov	byte ptr es:[si], bl	;@0538C
	xor	ah, ah	;@0538F
	call	DEBUG_NAME_NUMBER	;@05391
	pop	ax	;@05394
	pop	es	;@05395
	pop	si	;@05396
	mov	byte ptr es:[si], al	;@05397
@@6:	pop	ax	;@0539A
	call	DEBUG_NAME_NUMBER	;@0539B
	pop	bp	;@0539E
	ret	;@0539F
; WRITE_DEBUG_SYMBOL: build the debug entry at 290h for the symbol at ES:SI (class, type,
; value) and write it.
WRITE_DEBUG_SYMBOL:	push	bx	;@053A0
	push	cx	;@053A1
	push	dx	;@053A2
	push	si	;@053A3
	push	es	;@053A4
	mov	di, DEBUG_RECORD	;@053A5
	mov	al, byte ptr es:[si+SY_DEBUG_FLAGS]	;@053A8
	mov	byte ptr [di+DE_CLASS], al	;@053AC
	mov	ax, word ptr es:[si+SY_DEBUG_TYPE]	;@053AF
	mov	word ptr [di+DE_TYPE], ax	;@053B3
	push	word ptr es:[si+SY_NAME]	;@053B6
	test	byte ptr es:[si+SY_FLAGS], 20h	;@053BA
	jne	DEBUG_SYMBOL_FLAG20	;@053BF
	call	PUBLIC_ADDRESS	;@053C1
	cmp	dh, 1	;@053C4
	jne	DEBUG_SYMBOL_VALUE	;@053C7
	mov	dh, byte ptr [di+DE_CLASS]	;@053C9
	and	dh, 0F8h	;@053CC
	or	dh, 1	;@053CF
	or	byte ptr [di+DE_CLASS], dh	;@053D2
; DEBUG_SYMBOL_VALUE: store AX (segment word) and CX (offset word) in the entry at 290h,
; and as its name the number in DEBUG_NAME_OFFSET, or when that is 0 the number NAME_LOOKUP_COPY
; gives for the name entry popped from the stack; write the 9 bytes at DEBUG_SYMBOL_NEXT_POS.
DEBUG_SYMBOL_VALUE:	mov	word ptr [di+DE_SEGMENT], ax	;@053D5
	mov	word ptr [di+DE_OFFSET], cx	;@053D8
	pop	si	;@053DB
	mov	ax, word ptr ds:[DEBUG_NAME_OFFSET]	;@053DC
	and	ax, ax	;@053DF
	jne	@@1	;@053E1
	push	si	;@053E3
	and	si, 3	;@053E4
	shl	si, 1	;@053E7
	shl	si, 1	;@053E9
	shl	si, 1	;@053EB
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@053ED
	pop	si	;@053F1
	add	si, 2	;@053F2
	xor	ax, ax	;@053F5
	call	NAME_LOOKUP_COPY	;@053F7
@@1:	mov	si, DEBUG_RECORD	;@053FA
	mov	word ptr [si], ax	;@053FD
	mov	cx, 9	;@053FF
	mov	bx, DEBUG_SYMBOL_NEXT_POS	;@05402
	mov	bp, OVERLAY_INT_INSTRUCTION+2	;@05405
	call	WRITE_AT	;@05408
; DEBUG_SYMBOL_DONE: restore the registers and return.
DEBUG_SYMBOL_DONE:	pop	es	;@0540B
	pop	si	;@0540C
	pop	dx	;@0540D
	pop	cx	;@0540E
	pop	bx	;@0540F
	ret	;@05410
; DEBUG_SYMBOL_FLAG20: an imported symbol (SYF_IMPORTED): its value is segment word 8000h
; (C000h ORed with IMP_ORDINAL for an import by ordinal) and offset word the debug name number
; of its import record's module name (IMP_MODULE_IMPNAME; NAME_LOOKUP_COPY, AH = C0h, not
; upper-cased).
DEBUG_SYMBOL_FLAG20:	push	di	;@05411
	mov	si, word ptr es:[si+SY_MODULE]	;@05412
	LOADTAB	es, <IMPORT_TABLE_SEG>	;@05416
	mov	ax, word ptr es:[si+IMP_ORDINAL]	;@0541A
	or	ax, ax	;@0541E
	je	@@1	;@05420
	or	ax, 4000h	;@05422
@@1:	mov	si, word ptr es:[si+IMP_MODULE_IMPNAME]	;@05425
	or	ax, 8000h	;@05429
	push	ax	;@0542C
	LOADTAB	es, <IMPORT_NAMES_SEG>	;@0542D
	mov	si, word ptr es:[si]	;@05431
	push	si	;@05434
	and	si, 3	;@05435
	shl	si, 1	;@05438
	shl	si, 1	;@0543A
	shl	si, 1	;@0543C
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@0543E
	pop	si	;@05442
	add	si, 2	;@05443
	mov	ax, 0C000h	;@05446
	call	NAME_LOOKUP_COPY	;@05449
	mov	cx, ax	;@0544C
	pop	ax	;@0544E
	pop	di	;@0544F
ifdef	TLINKX
	jmp	DEBUG_SYMBOL_VALUE	;=05420
else
	JMPN	DEBUG_SYMBOL_VALUE	;@05450
endif
; DEBUG_SYMBOL_DROP: drop the pushed name word and leave through DEBUG_SYMBOL_DONE without
; writing an entry. Nothing jumps here (unreachable).
DEBUG_SYMBOL_DROP:	add	sp, 2	;@05452
	jmp	DEBUG_SYMBOL_DONE	;@05455
; WRITE_DEBUG_TABLES: (end of LINK, with debug information) write the debug segment table
; (DEBUG_SEGMENTS_COUNT 16-byte entries, at DEBUG_SEGMENTS_POS) and free it; then write each
; linked public's name and debug symbol entry (WALK_DEBUG_SYMBOLS with WRITE_DEBUG_NAME, from
; DEBUG_SYMBOLS_POS); then append the NEW_NAME_COUNT names DEBUG_NAME_NUMBER added to the chain
; blocks (handle list at 349h), zero-terminated, to the names (the loop assumes the count is
; not 0) (formerly WRITE_DEBUG_SEGMENTS).
WRITE_DEBUG_TABLES:	mov	ax, 10h	;@05457
	mul	word ptr ds:[DEBUG_SEGMENTS_COUNT]	;@0545A
	xchg	ax, cx	;@0545E
	jcxz	@@1	;@0545F
	mov	bx, CORRELATION_PTR-2	;@05461
	mov	si, word ptr ds:[DEBUG_SEGMENTS_PTR]	;@05464
	mov	dx, word ptr ds:[DEBUG_SEGMENTS_POS+2]	;@05468
	mov	ax, word ptr ds:[DEBUG_SEGMENTS_POS]	;@0546C
	call IMAGE_WRITE_FAR	;@0546F
	push	ds	;@05472
	mov	ax, CORRELATION_PTR-2	;@05473
	push	ax	;@05476
	OUTCALL	FREE_HANDLE_BLOCK	;@05477
@@1:	add	word ptr ds:[DEBUG_TYPES_COUNT], 0	;@0547C
	mov	ax, word ptr ds:[DEBUG_SYMBOLS_POS]	;@05481
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS], ax	;@05484
	mov	ax, word ptr ds:[DEBUG_SYMBOLS_POS+2]	;@05487
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS+2], ax	;@0548A
	mov	bp, offset WRITE_DEBUG_NAME	;@0548D
	call	WALK_DEBUG_SYMBOLS	;@05490
	mov	word ptr ds:[DEBUG_NAME_OFFSET], 0	;@05493
	mov	ax, word ptr ds:[DEBUG_NAMES_POS]	;@05499
	mov	dx, word ptr ds:[DEBUG_NAMES_POS+2]	;@0549C
	mov	bx, DEBUG_SCOPE_CLASSES_POS+8	;@054A0
	xor	si, si	;@054A3
@@2:	push	ds	;@054A5
	mov	ds, word ptr [bx]	;@054A6
	cmp	word ptr [si], -1	;@054A8
	je	@@3	;@054AB
	add	si, 6	;@054AD
	mov	cl, byte ptr [si]	;@054B0
	and	cx, 3Fh	;@054B2
	pop	ds	;@054B5
	inc	si	;@054B6
	inc	cx	;@054B7
	push	si	;@054B8
	call IMAGE_WRITE_FAR	;@054B9
	pop	si	;@054BC
	add	ax, cx	;@054BD
	adc	dx, 0	;@054BF
	add	si, cx	;@054C2
	dec	word ptr ds:[NEW_NAME_COUNT]	;@054C4
	jne	@@2	;@054C8
	ret	;@054CA
@@3:	pop	ds	;@054CB
	add	bx, 2	;@054CC
	xor	si, si	;@054CF
	jmp	@@2	;@054D1
ifndef	IDE
	db	0Dh dup (0)	;@054D3
endif
; TABLE_OVERFLOW: DATA_OVERFLOW, then fatal message 8.
TABLE_OVERFLOW:	call	DATA_OVERFLOW	;@054E0
	xor	ax, ax	;@054E3
	push	ax	;@054E5
	mov	ax, M_TABLE_LIMIT	;@054E6
	push	ax	;@054E9
	call FATAL	;@054EA
; POOL_ALLOC: [bp+PA_SIZE] (a stacked word) bytes from the pool whose POOL_REC is DI:
; ES:DI = PL_SEG:PL_FREE, PL_FREE advanced; the pool's block is grown (GROW_DATA_BUFFER) when
; the space passes PL_LIMIT. Carry set, nothing taken, when the pool would reach FF80h bytes.
ifdef	IDE
LINKER_POOL_ALLOC:	; public under this name: another module of BC.EXE has a POOL_ALLOC
endif
POOL_ALLOC:	push	bp	;@054ED
	mov	bp, sp	;@054EE
	push	si	;@054F0
	mov	si, di	;@054F1
	mov	di, 0FF80h	;@054F3
	sub	di, word ptr [bp+PA_SIZE]	;@054F6
	cmp	di, word ptr [si+PL_FREE]	;@054F9
	jbe	@@2	;@054FC
ifdef	IDE
	push	si	;+416B
	lea	si, [si+4]	;+416C
	call	TOUCH_BLOCK	;+416F
	pop	si	;+4172
endif
@@1:	les	di, dword ptr [si+PL_FREE]	;@054FE
	add	di, word ptr [bp+PA_SIZE]	;@05501
	cmp	di, word ptr [si]	;@05504
	jbe	@@3	;@05506
	call	GROW_DATA_BUFFER	;@05508
	jmp	@@1	;@0550B
@@2:	stc	;@0550D
	jmp	short @@4	;@0550E
@@3:	xchg	word ptr [si+PL_FREE], di	;@05510
	clc	;@05513
@@4:	pop	si	;@05514
	pop	bp	;@05515
	ret	2	;@05516
; POOL_ALLOC_CHAIN: the slow path of a 4-pool table's allocation: DI is the end the caller
; computed (PL_FREE+size, past PL_LIMIT) for the current record BX, so the size is
; DI-[BX+PL_FREE]. POOL_ALLOC from BX, or when it is full from the next record (8 bytes on, up
; to the fourth), which becomes the first record's PL_CURRENT. ES:DI the space; carry when the
; fourth pool is full too.
POOL_ALLOC_CHAIN:	push	si	;@05519
	mov	si, bx	;@0551A
	mov	bx, word ptr [si+PL_FREE]	;@0551C
	sub	di, bx	;@0551F
	push	di	;@05521
	jmp	short @@2	;@05522
@@1:	mov	bx, word ptr [si+PL_CURRENT]	;@05524
	push	bx	;@05527
	add	bx, 18h	;@05528
	cmp	bx, si	;@0552B
	pop	bx	;@0552D
	je	@@5	;@0552E
	add	si, 8	;@05530
	mov	word ptr [bx+PL_CURRENT], si	;@05533
@@2:	push	di	;@05536
	mov	di, si	;@05537
	call	POOL_ALLOC	;@05539
	jae	@@3	;@0553C
	pop	di	;@0553E
	push	di	;@0553F
	jmp	@@1	;@05540
@@3:	clc	;@05542
@@4:	pop	si	;@05543
	pop	si	;@05544
	ret	;@05545
@@5:	stc	;@05546
	jmp	@@4	;@05547
; PRINT_HEX_PAIR: print two hex words separated by ", " and end the line (nothing calls this
; entry).
PRINT_HEX_PAIR:	call	PUT_HEX_WORD	;@05549
	call	PUT_INLINE	;@0554C
ifdef	IDE
	add	ch, byte ptr [si]	;+41C4
	and	byte ptr [bp+si+58h], bl	;+41C6
else
	db	2, 2Ch, 20h	;@0554F
	pop	dx	;@05552
	pop	ax	;@05553
endif
	push	dx	;@05554
	call	PUT_HEX_WORD	;@05555
	call	PUT_NEWLINE	;@05558
	ret	;@0555B
; DATA_OVERFLOW: put "Internal linker data" and then a line for each pool record 712h..82Ah
; (PL_LIMIT, PL_FREE, PL_SEG, PL_CURRENT in hex) in the output buffer.
DATA_OVERFLOW:	push	ax	;@0555C
	push	bx	;@0555D
	push	cx	;@0555E
	push	dx	;@0555F
	push	si	;@05560
	push	di	;@05561
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@05562
	call PUT_NEWLINE	;@05566
	call PUT_INLINE	;@05569
	db	14h, 'Internal linker data'	;@0556C
	call PUT_NEWLINE	;@05581
	mov	bx, NAME_POOL_TOP-2	;@05584
@@1:	mov	ax, word ptr [bx]	;@05587
	call PUT_HEX_WORD	;@05589
	call PUT_INLINE	;@0558C
	db	1, 20h	;@0558F
	mov	ax, word ptr [bx+PL_FREE]	;@05591
	call PUT_HEX_WORD	;@05594
	call PUT_INLINE	;@05597
	db	1, 20h	;@0559A
	mov	ax, word ptr [bx+PL_SEG]	;@0559C
	call PUT_HEX_WORD	;@0559F
	call PUT_INLINE	;@055A2
	db	1, 20h	;@055A5
	mov	ax, word ptr [bx+PL_CURRENT]	;@055A7
	call PUT_HEX_WORD	;@055AA
	call PUT_NEWLINE	;@055AD
	add	bx, 8	;@055B0
	cmp	bx, IMAGE_PAGE_SEGS	;@055B3
	jb	@@1	;@055B7
	mov	word ptr ds:[OUTPUT_POINTER], di	;@055B9
	pop	di	;@055BD
	pop	si	;@055BE
	pop	dx	;@055BF
	pop	cx	;@055C0
	pop	bx	;@055C1
	pop	ax	;@055C2
	ret	;@055C3
; GROW_DATA_BUFFER: (POOL_ALLOC) enlarge the pool whose POOL_REC is SI: PL_LIMIT becomes
; 2*limit+80h, or limit+1000h from F80h on, and the block at PL_SEG is resized
; (RESIZE_POOL_BLOCK). OUT_OF_MEMORY when the limit is already FF80h or the resize fails.
GROW_DATA_BUFFER:	push	ax	;@055C4
	push	bx	;@055C5
	push	cx	;@055C6
	push	dx	;@055C7
	push	di	;@055C8
	push	si	;@055C9
	push	bp	;@055CA
	mov	ax, word ptr [si]	;@055CB
	cmp	ax, 0FF80h	;@055CD
	jae	@@3	;@055D0
	cmp	ax, DATA_BUFFER_STEP-80h	;@055D2
	jae	@@1	;@055D5
	add	ax, ax	;@055D7
	add	ax, 80h	;@055D9
	jmp	short @@2	;@055DC
@@1:	add	ax, DATA_BUFFER_STEP	;@055DE
@@2:	mov	di, ax	;@055E1
	xchg	word ptr [si], di	;@055E3
	push	ds	;@055E5
	lea	si, [si+PL_SEG]	;@055E6
	push	si	;@055E9
	push	ax	;@055EA
	push	ds	;@055EB
	push	si	;@055EC
	OUTCALL	HEAP_MODE_SET_BIT13	;@055ED
	OUTCALL	RESIZE_POOL_BLOCK	;@055F2
	and	ax, ax	;@055F7
	jne	@@3	;@055F9
	pop	bp	;@055FB
	pop	si	;@055FC
	pop	di	;@055FD
	pop	dx	;@055FE
	pop	cx	;@055FF
	pop	bx	;@05600
	pop	ax	;@05601
	ret	;@05602
@@3:	jmp	OUT_OF_MEMORY	;@05603
; NEW_POOL: a new 80h-byte pool in the far heap (POOL_INIT) for the list at DI.
NEW_POOL:	push	cx	;@05606
	push	di	;@05607
	mov	word ptr [di+PL_FREE], 0	;@05608
	mov	ax, 80h	;@0560D
	mov	word ptr [di], ax	;@05610
	add	di, 4	;@05612
	push	ds	;@05615
	push	di	;@05616
ifdef	IDE
	push	ds	;+42AE
	push	di	;+42AF
endif
	push	ax	;@05617
	OUTCALL	POOL_INIT	;@05618
ifdef	IDE
	OUTCALL	HEAP_MODE_SET_BIT5	;+42C7
endif
	pop	di	;@0561D
	pop	cx	;@0561E
	ret	;@0561F
; INIT_POOLS: a far-heap pool (NEW_POOL) for each pool record 712h..7BAh; then for the
; 4-pool name (712h), module (732h) and symbol (752h) tables start the pools' PL_FREE so a
; handle's low two bits pick its pool (0..3; names 2..5), and point each PL_CURRENT at the
; table's first record. POOLS_OUT_OF_MEMORY when a pool cannot be made.
INIT_POOLS:	mov	di, NAME_POOL_TOP-2	;@05620
@@1:	call	NEW_POOL	;@05623
	and	ax, ax	;@05626
	je	@@2	;@05628
	jmp	POOLS_OUT_OF_MEMORY	;@0562A
@@2:	add	di, 8	;@0562D
	cmp	di, MODREF_TABLE_SIZE-10	;@05630
	jbe	@@1	;@05634
	mov	word ptr ds:[SYMBOL_POOL0_FREE], 0	;@05636
	mov	word ptr ds:[SYMBOL_POOL1_FREE], 1	;@0563C
	mov	word ptr ds:[SYMBOL_POOL2_FREE], 2	;@05642
	mov	word ptr ds:[SYMBOL_POOL3_FREE], 3	;@05648
	mov	word ptr ds:[SYMBOL_POOL_CURRENT], SYMBOL_POOL0_FREE-2	;@0564E
	mov	word ptr ds:[SYMBOL_POOL1_BASE], SYMBOL_POOL0_FREE-2	;@05654
	mov	word ptr ds:[SYMBOL_POOL2_BASE], SYMBOL_POOL0_FREE-2	;@0565A
	mov	word ptr ds:[SYMBOL_POOL3_BASE], SYMBOL_POOL0_FREE-2	;@05660
	mov	word ptr ds:[NAME_POOL_TOP], 2	;@05666
	mov	word ptr ds:[NAME_POOL_TOP+8], 3	;@0566C
	mov	word ptr ds:[NAME_POOL_TOP+16], 4	;@05672
	mov	word ptr ds:[NAME_POOL_TOP+24], 5	;@05678
	mov	word ptr ds:[NAME_LIST_CURRENT_POOL], NAME_POOL_TOP-2	;@0567E
	mov	word ptr ds:[NAME_LIST_CURRENT_POOL+8], NAME_POOL_TOP-2	;@05684
	mov	word ptr ds:[NAME_LIST_CURRENT_POOL+16], NAME_POOL_TOP-2	;@0568A
	mov	word ptr ds:[NAME_LIST_CURRENT_POOL+24], NAME_POOL_TOP-2	;@05690
	mov	word ptr ds:[MODULE_POOL_TOP], 0	;@05696
	mov	word ptr ds:[MODULE_POOL1_FREE], 1	;@0569C
	mov	word ptr ds:[MODULE_POOL2_FREE], 2	;@056A2
	mov	word ptr ds:[MODULE_POOL3_FREE], 3	;@056A8
	mov	word ptr ds:[MODULE_LIST_CURRENT_POOL], MODULE_POOLS	;@056AE
	mov	word ptr ds:[MODULE_POOL1_BASE], MODULE_POOLS	;@056B4
	mov	word ptr ds:[MODULE_POOL2_BASE], MODULE_POOLS	;@056BA
	mov	word ptr ds:[MODULE_POOL3_BASE], MODULE_POOLS	;@056C0
	ret	;@056C6
; POOLS_OUT_OF_MEMORY: a pool could not be made: OUT_OF_MEMORY.
POOLS_OUT_OF_MEMORY:	jmp	OUT_OF_MEMORY	;@056C7
; INIT_LIST_POOLS: four pools for the list at DI (numbered 0..3).
INIT_LIST_POOLS:	push	cx	;@056CA
	push	di	;@056CB
	mov	cx, 4	;@056CC
@@1:	call	NEW_POOL	;@056CF
	and	ax, ax	;@056D2
	jne	POOLS_OUT_OF_MEMORY	;@056D4
	add	di, 8	;@056D6
	loop	@@1	;@056D9
	pop	di	;@056DB
	mov	word ptr [di+PL_FREE], 0	;@056DC
	mov	word ptr [di+8+PL_FREE], 1	;@056E1
	mov	word ptr [di+10h+PL_FREE], 2	;@056E6
	mov	word ptr [di+18h+PL_FREE], 3	;@056EB
	mov	word ptr [di+PL_CURRENT], di	;@056F0
	mov	word ptr [di+8+PL_CURRENT], di	;@056F3
	mov	word ptr [di+10h+PL_CURRENT], di	;@056F6
	mov	word ptr [di+18h+PL_CURRENT], di	;@056F9
	pop	cx	;@056FC
	ret	;@056FD
; CLEAR_LIST_POOLS: empty the four pools of the list at DI.
CLEAR_LIST_POOLS:	mov	word ptr [di+PL_FREE], 0	;@056FE
	mov	word ptr [di+8+PL_FREE], 0	;@05703
	mov	word ptr [di+10h+PL_FREE], 0	;@05708
	mov	word ptr [di+18h+PL_FREE], 0	;@0570D
	ret	;@05712
; FREE_LIST_POOLS: give back the four pools of the list at DI.
FREE_LIST_POOLS:	push	cx	;@05713
	push	di	;@05714
	mov	cx, 4	;@05715
@@1:	push	cx	;@05718
	call	TRIM_TABLE	;@05719
	pop	cx	;@0571C
	add	di, 8	;@0571D
	loop	@@1	;@05720
	pop	di	;@05722
	pop	cx	;@05723
	ret	;@05724
; TRIM_TABLE: give back the unused tail of the table whose 8-byte record is at DI.
TRIM_TABLE:	push	si	;@05725
	push	di	;@05726
	cmp	word ptr [di], 0	;@05727
	je	@@3	;@0572A
	mov	ax, word ptr [di+PL_FREE]	;@0572C
	mov	word ptr [di], ax	;@0572F
	lea	di, [di+PL_SEG]	;@05731
	push	ds	;@05734
	push	di	;@05735
	and	ax, ax	;@05736
	je	@@1	;@05738
	push	ax	;@0573A
	OUTCALL	RESIZE_POOL_BLOCK	;@0573B
	jmp	short @@2	;@05740
@@1:	OUTCALL	FREE_HANDLE_BLOCK	;@05742
@@2:	and	ax, ax	;@05747
	jne	@@4	;@05749
@@3:	pop	di	;@0574B
	pop	si	;@0574C
	ret	;@0574D
@@4:	jmp	OUT_OF_MEMORY	;@0574E
; TRIM_ALL_TABLES: trim every table (records 712h..7BAh; four of them first keep 4 more bytes)
; and gather the free space.
TRIM_ALL_TABLES:	add	word ptr ds:[NAME_POOL_TOP], 4	;@05751
	add	word ptr ds:[NAME_POOL_TOP+8], 4	;@05756
	add	word ptr ds:[NAME_POOL_TOP+16], 4	;@0575B
	add	word ptr ds:[NAME_POOL_TOP+24], 4	;@05760
	mov	di, NAME_POOL_TOP-2	;@05765
@@1:	call	TRIM_TABLE	;@05768
	add	di, 8	;@0576B
	cmp	di, MODREF_TABLE_SIZE-10	;@0576E
	jbe	@@1	;@05772
	OUTCALL	GATHER_ALL_FREE_SPACE	;@05774
	ret	;@05779
ifndef	IDE
	db	6 dup (0)	;@0577A
endif
; BUILTIN_NAMES: the linker's built-in names: message pieces, segment and class names, and the
; symbols it defines itself (`__SEGTABLE__`, `__EXEDATE__`, `_edata`, the floating-point
; fixup names).
ifdef	TLINKX
BUILTIN_NAMES	db	18h, 0, 38h, 0, 38h, 0, ' in module ', 0, ' and ', 0	;=05750
else
BUILTIN_NAMES	db	18h, 0, 38h, 0, 38h, 0, ' in module ', 0, ' and ', 0, 6, 'DGROUP'	;@05780
	db	7, 'BEGDATA', 7, 'ENDCODE', 3, 'BSS', 7, 'FAR_BSS', 9, '__GHOST__'
	db	6, 'DEBSYM', 6, 'DEBTYP', 8, '_COMDEF_', 5, 'STACK', 4, 'CODE'
	db	4, '????', 8, '@OVYDATA', 7, 'STUBSEG', 9, '_EXEINFO_', 7, 'OVRINFO'
	db	0Ch, '__SEGTABLE__', 0Dh, '__SEGTABEND__', 0Bh, '__OVRTRAP__'
	db	0Bh, '__EXENAME__', 0Bh, '__EXEDATE__', 0Ch, '__OvrPrepare'
endif
ifndef	IDE
ifndef	TLINKX
	db	5, '_TEXT', 6, '_edata', 4, '_end'
endif
endif
ifndef	TLINKX
FP_NAMES	db	6, 'FIARQQ', 6, 'FISRQQ', 6, 'FICRQQ'
	db	6, 'FIERQQ', 6, 'FIDRQQ', 6, 'FIWRQQ', 6, 'FJARQQ', 6, 'FJSRQQ'
	db	6, 'FJCRQQ', 5, '__WEP', 3, 'WEP'
PREDEFINED_NAMES	label	byte
	dw	offset BUILTIN_NAMES+62h, CODE_NAME	; CODE
	db	80h
	dw	offset BUILTIN_NAMES+7Dh, EXEINFO_NAME	; _EXEINFO_
	db	80h
	dw	offset BUILTIN_NAMES+87h, OVRINFO_NAME	; OVRINFO
	db	80h
	dw	offset BUILTIN_NAMES+75h, STUBSEG_NAME	; STUBSEG
	db	80h
	dw	offset BUILTIN_NAMES+18h, DGROUP_NAME	; DGROUP
	db	80h
	dw	offset BUILTIN_NAMES+1Fh, BEGDATA_NAME	; BEGDATA
	db	80h
	dw	offset BUILTIN_NAMES+27h, ENDCODE_NAME	; ENDCODE
	db	80h
	dw	offset BUILTIN_NAMES+2Fh, BSS_NAME	; BSS
	db	80h
	dw	offset BUILTIN_NAMES+33h, FAR_BSS_NAME	; FAR_BSS
	db	80h
	dw	offset BUILTIN_NAMES+53h, COMDEF_NAME	; _COMDEF_
	db	80h
	dw	offset BUILTIN_NAMES+5Ch, STACK_NAME	; STACK
	db	80h
	dw	offset BUILTIN_NAMES+3Bh, GHOST_NAME	; __GHOST__
	db	80h
endif
ifndef	IDE
ifndef	TLINKX
	dw	offset BUILTIN_NAMES+0DBh, TEXT_NAME	; _TEXT
	db	80h
endif
endif
ifndef	TLINKX
	dw	offset BUILTIN_NAMES+45h, DEBSYM_NAME	; DEBSYM
	db	80h
	dw	offset BUILTIN_NAMES+4Ch, DEBTYP_NAME	; DEBTYP
	db	80h
	dw	offset BUILTIN_NAMES+67h, OVERLAY_CLASS_NAME	; ????
	db	80h
	dw	offset BUILTIN_NAMES+6Ch, OVYDATA_NAME	; @OVYDATA
	db	80h
	dw	offset FP_NAMES, FP_NAME_ENTRIES	; FIARQQ
	db	0
	dw	offset FP_NAMES+7, FP_NAME_ENTRIES+2	; FISRQQ
	db	0
	dw	offset FP_NAMES+0Eh, FP_NAME_ENTRIES+4	; FICRQQ
	db	0
	dw	offset FP_NAMES+15h, FP_NAME_ENTRIES+6	; FIERQQ
	db	0
	dw	offset FP_NAMES+1Ch, FP_NAME_ENTRIES+8	; FIDRQQ
	db	0
	dw	offset FP_NAMES+23h, FP_NAME_ENTRIES+10	; FIWRQQ
	db	0
	dw	offset FP_NAMES+2Ah, FP_NAME_ENTRIES+12	; FJARQQ
	db	0
	dw	offset FP_NAMES+31h, FP_NAME_ENTRIES+14	; FJSRQQ
	db	0
	dw	offset FP_NAMES+38h, FP_NAME_ENTRIES+16	; FJCRQQ
	db	0
	dw	offset FP_NAMES+45h, WEP_NAME	; WEP
	db	0
	dw	offset FP_NAMES+3Fh, UNDERSCORE_WEP_NAME	; __WEP
	db	0
endif
; READ_MODULE: read the records of the open file from the buffer at 144Eh (NEXT_RECORD
; loop) until a handler returns, after which PROCESS_FILES closes the file: MODEND of an object
; file's module (MODULE_ORIGIN 0), STOP_RECORDS (F1h library end, A6h..AAh), LIBRARY_HEADER
; when an extended dictionary is found, or SEEK_NEXT_LINKED_MODULE when no linked module is
; left. Sets TRIM_MODULE_SEGMENTS (LINK_PHASE 1 with NO_EXT_DICTIONARY) and MODULE_ORIGIN (0;
; in pass 2 for a library module, MD_LIBRARY_PAGE not 0: 2 in phase 4, else 1). In phase 4 a
; library module that was not linked (MD_LINK_ORDER below 2) is not read: SEEK_NEXT_LINKED_MODULE
; goes on to the next linked one.
READ_MODULE:	mov	byte ptr ds:[TRIM_MODULE_SEGMENTS], 0	;@05942
	cmp	byte ptr ds:[LINK_PHASE], 1	;@05947
	jne	@@1	;@0594C
ifndef	IDE
	cmp	byte ptr ds:[NO_EXT_DICTIONARY], 0	;@0594E
	je	@@1	;@05953
endif
	mov	byte ptr ds:[TRIM_MODULE_SEGMENTS], 1	;@05955
@@1:	mov	byte ptr ds:[MODULE_ORIGIN], 0	;@0595A
	mov	si, INPUT_BUFFER	;@0595F
	cmp	byte ptr ds:[PASS_TWO_FLAG], 1	;@05962
	jne NEXT_RECORD	;@05967
	mov	di, word ptr ds:[CURRENT_MODULE]	;@05969
	push	di	;@0596D
	and	di, 3	;@0596E
	shl	di, 1	;@05971
	shl	di, 1	;@05973
	shl	di, 1	;@05975
	LOADSEG	es, <di+MODULE_POOL_SEGMENTS>	;@05977
	pop	di	;@0597B
	cmp	word ptr es:[di+MD_LIBRARY_PAGE], 0	;@0597C
	je NEXT_RECORD	;@05981
	mov	byte ptr ds:[MODULE_ORIGIN], 2	;@05983
	cmp	byte ptr ds:[LINK_PHASE], 4	;@05988
	je	@@2	;@0598D
	dec	byte ptr ds:[MODULE_ORIGIN]	;@0598F
	jmp short NEXT_RECORD	;@05993
@@2:	cmp	word ptr es:[di+MD_LINK_ORDER], 2	;@05995
	jae NEXT_RECORD	;@0599A
	jmp SEEK_NEXT_LINKED_MODULE	;@0599C
; REFILL_NEXT, REFILL_DISPATCH: refill the record buffer (REFILL_INPUT), then go on to the next
; record, or dispatch the current one.
ifdef	IDE
; BREAK_SEEN: Ctrl-Break in the IDE. SHOWLINKMODULE does not come back then (inferred), so the internal error is never shown.
BREAK_SEEN:	call	SHOW_PROGRESS	;+4675
	mov	ax, 2	;+4678
	call	INTERNAL_ERROR	;+467B
endif
REFILL_NEXT:	call REFILL_INPUT	;@0599F
	jmp short NEXT_RECORD	;@059A2
; REFILL_DISPATCH: refill the input buffer and dispatch the record at its start.
REFILL_DISPATCH:	call REFILL_INPUT	;@059A4
	jmp short DISPATCH_RECORD	;@059A7
; BAD_RECORD, SKIP_TYPDEF, SKIP_RECORD: entries of the record tables for record types TLINK
; does not handle.  All three skip the record: BAD_RECORD (an unknown type) and SKIP_TYPDEF are
; NOPs that fall into SKIP_RECORD, which counts it in SKIPPED_RECORD_COUNT, a count that is
; cleared once, before pass 1, but never read.  So an unknown record type is not reported.
BAD_RECORD:	nop	;@059A9
; SKIP_TYPDEF: entry for TYPDEF (8Eh): falls into SKIP_RECORD, as BAD_RECORD does.
SKIP_TYPDEF:	nop	;@059AA
; SKIP_RECORD: skip to the next record, counting it in SKIPPED_RECORD_COUNT (which nothing reads).
SKIP_RECORD:	inc word ptr ds:[SKIPPED_RECORD_COUNT]	;@059AB
	mov	si, word ptr ds:[RECORD_END]	;@059AF
	inc	si	;@059B3
ifdef	IDE
	cmp	word ptr ss:CTRL_BREAK_SEEN, 1	;+4693
	je	BREAK_SEEN	;+4699
endif
; NEXT_RECORD: the next record of the module: check its length, then go to its handler
; in the current pass's table.
NEXT_RECORD:	mov	cx, word ptr ds:[INPUT_BUFFER_END]	;@059B4
	sub	cx, si	;@059B8
	cmp	cx, 3	;@059BA
	jb	REFILL_NEXT	;@059BD
	mov	bl, byte ptr [si]	;@059BF
	inc	si	;@059C1
	sub	bh, bh	;@059C2
	lodsw	;@059C4
	cmp	ax, INPUT_BUFFER_SIZE+300h	;@059C5
	ja	BAD_RECORD_LENGTH	;@059C8
; DISPATCH_RECORD: the record at SI: refill the buffer if the record is not all in it, mark
; its end (3E0h), and jump to its handler in the current pass's table (3D0h).
DISPATCH_RECORD:	mov	cx, word ptr ds:[INPUT_BUFFER_END]	;@059CA
	sub	cx, si	;@059CE
	cmp	cx, ax	;@059D0
	jb	REFILL_DISPATCH	;@059D2
	mov	di, si	;@059D4
	add	di, ax	;@059D6
	dec	di	;@059D8
	mov	word ptr ds:[RECORD_END], di	;@059D9
	shr	bx, 1	;@059DD
ifdef	IDE
	jb	STOP_RECORDS	;+46C6
else
	jb	RECORD_32BIT	;@059DF
endif
ifndef	IDE
	mov	word ptr ds:[RECORD_IS_32BIT], 0	;@059E1
endif
; DISPATCH_HANDLER: jump to the handler of record type BX (a word index) in the current pass's table.
DISPATCH_HANDLER:	shl	bx, 1	;@059E7
	add	bx, word ptr ds:[PASS_RECORD_TABLE]	;@059E9
	jmp	word ptr cs:[bx]	;@059ED
; BAD_RECORD_LENGTH: a record whose length is above 2300h ("Bad object file").
BAD_RECORD_LENGTH:	call	BAD_OBJECT	;@059F0
; RECORD_32BIT: an odd record type (the 32-bit form of a record; RECORD_IS_32BIT set): F1h
; (library end) goes to STOP_RECORDS, which ends the reading of the file; under USE32_PROCESSING
; the record goes to its handler, otherwise "32-bit record encountered" is fatal.
ifndef	IDE
RECORD_32BIT:	mov	word ptr ds:[RECORD_IS_32BIT], 1	;@059F3
	cmp	bx, 78h	;@059F9
	je	STOP_RECORDS	;@059FC
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@059FE
	jne	DISPATCH_HANDLER	;@05A03
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@05A05
	xor	cx, cx	;@05A0B
	push	cx	;@05A0D
	mov	ax, M_RECORD_32BIT	;@05A0E
	push	ax	;@05A11
	call FATAL	;@05A12
endif
; STOP_RECORDS: handler for A6h, A8h, AAh (old Intel library records) and F1h (library end,
; from RECORD_32BIT): return from READ_MODULE, which ends the reading of the file (PROCESS_FILES
; then closes it) (formerly IGNORE_RECORD).
STOP_RECORDS:	ret	;@05A15

; the pass-1 handlers of the object records, by record type / 2 (80h THEADR at 40h ...)
PASS1_RECORDS	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD	;@05A16
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, SKIP_RECORD
	dw	SKIP_RECORD, SKIP_RECORD, SKIP_RECORD, SKIP_RECORD, SKIP_RECORD, SKIP_RECORD, SKIP_RECORD, SKIP_RECORD
	dw	P1_THEADR, SKIP_RECORD, SKIP_RECORD, SKIP_RECORD, P1_COMENT, P1_MODEND, P1_EXTDEF, SKIP_TYPDEF
	dw	P1_PUBDEF, P1_LPUBDEF, P1_LINNUM, P1_LNAMES, P1_SEGDEF, P1_GRPDEF, P1_FIXUPP, SKIP_RECORD
	dw	P1_LEDATA, P1_LIDATA, LIBRARY_HEADER, STOP_RECORDS, STOP_RECORDS, STOP_RECORDS, BAD_RECORD, BAD_RECORD
	dw	P1_COMDEF, BAD_RECORD, P1_LEXTDEF, P1_LPUBDEF, P1_LCOMDEF, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	LIBRARY_HEADER, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD

; the pass-2 handlers of the object records
PASS2_RECORDS	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD	;@05B16
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, SKIP_RECORD
	dw	SKIP_RECORD, SKIP_RECORD, SKIP_RECORD, SKIP_RECORD, SKIP_RECORD, SKIP_RECORD, SKIP_RECORD, SKIP_RECORD
	dw	P2_THEADR, SKIP_RECORD, SKIP_RECORD, SKIP_RECORD, P2_COMENT, P2_MODEND, SKIP_RECORD, SKIP_RECORD
	dw	SKIP_RECORD, SKIP_RECORD, P2_LINNUM, SKIP_RECORD, SKIP_RECORD, SKIP_RECORD, P2_FIXUPP, SKIP_RECORD
	dw	P2_LEDATA, P2_LIDATA, LIBRARY_HEADER, STOP_RECORDS, STOP_RECORDS, STOP_RECORDS, BAD_RECORD, BAD_RECORD
	dw	SKIP_RECORD, SKIP_RECORD, SKIP_RECORD, SKIP_RECORD, SKIP_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	LIBRARY_HEADER, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
; ALLOC_SEGMENT_ENTRY: a new segment: a cleared SEGMENT_ENTRY (pool 77Ah) with SG_FRAME
; (SG_GROUP_NAME: no group), SG_PUBLICS and SG_NEXT_COMBINED FFFFh, kept in LAST_SEGMENT_ENTRY,
; and the parallel cleared SEGDEF_ENTRY (pool 772h). Returns DI, ES = the SEGDEF pool.
; TABLE_OVERFLOW when a pool is full.
ALLOC_SEGMENT_ENTRY:	push	cx	;@05C16
	mov	cx, 0Ah	;@05C17
	mov	di, cx	;@05C1A
	push	di	;@05C1C
	mov	di, SEGMENT_TABLE_END-2	;@05C1D
	call	POOL_ALLOC	;@05C20
	jae	@@1	;@05C23
	call	TABLE_OVERFLOW	;@05C25
@@1:	mov	word ptr ds:[LAST_SEGMENT_ENTRY], di	;@05C28
	push	di	;@05C2C
	xor	ax, ax	;@05C2D
	cld	;@05C2F
	rep stosb	;@05C30
	pop	di	;@05C32
	dec	word ptr es:[di]	;@05C33
	dec	word ptr es:[di+SG_PUBLICS]	;@05C36
	dec	word ptr es:[di+SG_NEXT_COMBINED]	;@05C3A
	mov	cx, 0Ah	;@05C3E
	mov	di, cx	;@05C41
	push	di	;@05C43
	mov	di, SEGDEF_TABLE_END-2	;@05C44
	call	POOL_ALLOC	;@05C47
	jae	@@2	;@05C4A
	call	TABLE_OVERFLOW	;@05C4C
@@2:	push	di	;@05C4F
	xor	ax, ax	;@05C50
	cld	;@05C52
	rep stosb	;@05C53
	pop	di	;@05C55
	pop	cx	;@05C56
	ret	;@05C57
; ADD_SCALED: AX plus DX times 2 (times 8 plus 2 for a new executable, [NEW_EXE_OUTPUT]); carry in DX.
ADD_SCALED:	shl	dx, 1	;@05C58
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@05C5A
	je	@@1	;@05C5F
	shl	dx, 1	;@05C61
	shl	dx, 1	;@05C63
	add	dx, 2	;@05C65
@@1:	add	ax, dx	;@05C68
	mov	dx, 0	;@05C6A
	adc	dx, dx	;@05C6D
	ret	;@05C6F
; DEFINE_EXEINFO_SYMBOLS: (a phase of LINK) look up __SEGTABLE__, __SEGTABEND__,
; __EXENAME__ and __EXEDATE__ (FIND_NAME; their symbol entries in SEGTABLE_NAME..EXEDATE_NAME,
; values 1/2/4/8 in OVERLAY_PUBLICS_FOUND). If any is found, make an 18h-byte module record named
; OVRINFO and a segment _EXEINFO_ of class OVRINFO (ACBP 68h) in it, kept in EXEINFO_SEGMENT, and
; define each found symbol in that segment and module (SYF_EXTERNAL cleared) (formerly FIND_SEGTABLE_NAMES).
DEFINE_EXEINFO_SYMBOLS:	mov	word ptr ds:[OVERLAY_PUBLICS_FOUND], 0	;@05C70
ifdef	TLINKX
	mov	si, 77h	;=05A9C
else
	mov	si, offset BUILTIN_NAMES+8Fh	;@05C76
endif
	mov	ah, 0	;@05C79
ifdef	TLINKX
	mov	word ptr ds:[HASH_NAME_SEGMENT], 197h	;=05AA1
else
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;@05C7B
endif
	call	FIND_NAME	;@05C7F
	mov	word ptr ds:[SEGTABLE_NAME], bx	;@05C82
	jb	@@1	;@05C86
	or	word ptr ds:[OVERLAY_PUBLICS_FOUND], 1	;@05C88
ifdef	TLINKX
@@1:	mov	si, 84h	;=05AB5
else
@@1:	mov	si, offset BUILTIN_NAMES+9Ch	;@05C8D
endif
	mov	ah, 0	;@05C90
ifdef	TLINKX
	mov	word ptr ds:[HASH_NAME_SEGMENT], 197h	;=05ABA
else
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;@05C92
endif
	call	FIND_NAME	;@05C96
	mov	word ptr ds:[SEGTABEND_NAME], bx	;@05C99
	jb	@@2	;@05C9D
	or	word ptr ds:[OVERLAY_PUBLICS_FOUND], 2	;@05C9F
ifdef	TLINKX
@@2:	mov	si, 9Eh	;=05ACE
else
@@2:	mov	si, offset BUILTIN_NAMES+0B6h	;@05CA4
endif
	mov	ah, 0	;@05CA7
ifdef	TLINKX
	mov	word ptr ds:[HASH_NAME_SEGMENT], 197h	;=05AD3
else
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;@05CA9
endif
	call	FIND_NAME	;@05CAD
	mov	word ptr ds:[EXENAME_NAME], bx	;@05CB0
	jb	@@3	;@05CB4
	or	word ptr ds:[OVERLAY_PUBLICS_FOUND], 4	;@05CB6
ifdef	TLINKX
@@3:	mov	si, 0AAh	;=05AE7
else
@@3:	mov	si, offset BUILTIN_NAMES+0C2h	;@05CBB
endif
	mov	ah, 0	;@05CBE
ifdef	TLINKX
	mov	word ptr ds:[HASH_NAME_SEGMENT], 197h	;=05AEC
else
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;@05CC0
endif
	call	FIND_NAME	;@05CC4
	mov	word ptr ds:[EXEDATE_NAME], bx	;@05CC7
	jb	@@4	;@05CCB
	or	word ptr ds:[OVERLAY_PUBLICS_FOUND], 8	;@05CCD
@@4:	cmp	word ptr ds:[OVERLAY_PUBLICS_FOUND], 0	;@05CD2
	jne	@@5	;@05CD7
	jmp	@@11	;@05CD9
@@5:	push	bx	;@05CDC
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]	;@05CDD
	les	di, dword ptr [bx+PL_FREE]	;@05CE1
	add	di, 18h	;@05CE4
	cmp	di, word ptr [bx]	;@05CE7
	jbe	@@6	;@05CE9
	call	POOL_ALLOC_CHAIN	;@05CEB
	pop	bx	;@05CEE
	jae	@@7	;@05CEF
	call	TABLE_OVERFLOW	;@05CF1
@@6:	xchg	word ptr [bx+PL_FREE], di	;@05CF4
ifdef	IDE
	LOADSEG	es, <bx+4>	;+49B6
endif
	pop	bx	;@05CF7
@@7:	mov	dx, di	;@05CF8
	mov	ax, word ptr ds:[OVRINFO_NAME]	;@05CFA
	stosw	;@05CFD
	mov	ax, word ptr ds:[SEGDEF_TABLE_END]	;@05CFE
	stosw	;@05D01
	mov	ax, word ptr ds:[EXTERN_TABLE_END]	;@05D02
	stosw	;@05D05
	mov	ax, word ptr ds:[MODULE_GROUPS_END]	;@05D06
	stosw	;@05D09
	mov	ax, word ptr ds:[DEBUG_SCOPE_TABLE_END]	;@05D0A
	stosw	;@05D0D
	mov	ax, 1	;@05D0E
	stosw	;@05D11
	mov	al, 0	;@05D12
	stosw	;@05D14
	stosw	;@05D15
	stosb	;@05D16
	mov	bx, word ptr ds:[EXEINFO_NAME]	;@05D17
	mov	ax, word ptr ds:[NAME_NUMBER_COUNTER]	;@05D1B
	inc	ax	;@05D1E
	mov	word ptr ds:[NAME_NUMBER_COUNTER], ax	;@05D1F
	push	bx	;@05D22
	and	bx, 3	;@05D23
	shl	bx, 1	;@05D26
	shl	bx, 1	;@05D28
	shl	bx, 1	;@05D2A
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@05D2C
	pop	bx	;@05D30
	mov	word ptr es:[bx], ax	;@05D31
	call	ALLOC_SEGMENT_ENTRY	;@05D34
	mov	word ptr es:[di], bx	;@05D37
	mov	ax, word ptr ds:[OVRINFO_NAME]	;@05D3A
	mov	word ptr es:[di+SD_CLASS], ax	;@05D3D
	mov	byte ptr es:[di+SD_ACBP], 68h	;@05D41
	mov	word ptr es:[di+SD_MODULE], dx	;@05D46
	mov	word ptr ds:[EXEINFO_SEGMENT], di	;@05D4A
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 1	;@05D4E
	je	@@8	;@05D54
	mov	bx, word ptr ds:[SEGTABLE_NAME]	;@05D56
	call	@@12	;@05D5A
@@8:	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 2	;@05D5D
	je	@@9	;@05D63
	mov	bx, word ptr ds:[SEGTABEND_NAME]	;@05D65
	call	@@12	;@05D69
@@9:	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 4	;@05D6C
	je	@@10	;@05D72
	mov	bx, word ptr ds:[EXENAME_NAME]	;@05D74
	call	@@12	;@05D78
@@10:	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 8	;@05D7B
	je	@@11	;@05D81
	mov	bx, word ptr ds:[EXEDATE_NAME]	;@05D83
	call	@@12	;@05D87
@@11:	ret	;@05D8A
@@12:	push	bx	;@05D8B
	and	bx, 3	;@05D8C
	shl	bx, 1	;@05D8F
	shl	bx, 1	;@05D91
	shl	bx, 1	;@05D93
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@05D95
	pop	bx	;@05D99
	mov	word ptr es:[bx], di	;@05D9A
	and	byte ptr es:[bx+SY_FLAGS], 0EFh	;@05D9D
	mov	word ptr es:[bx+SY_MODULE], dx	;@05DA2
	ret	;@05DA6
; FIND_SYMBOL_DEBUG_SCOPE: carry clear and ES:SI at the DEBUG_SCOPE_ENTRY (11h bytes, segment at
; 7AEh) of module [bp+FMS_MODULE] whose external slot holds symbol [bp+FMS_SYMBOL]; carry set when there is none.
FIND_SYMBOL_DEBUG_SCOPE:	push	bp	;@05DA7
	mov	bp, sp	;@05DA8
	push	bx	;@05DAA
	push	cx	;@05DAB
	push	di	;@05DAC
	mov	si, word ptr [bp+FMS_MODULE]	;@05DAD
	push	si	;@05DB0
	and	si, 3	;@05DB1
	shl	si, 1	;@05DB4
	shl	si, 1	;@05DB6
	shl	si, 1	;@05DB8
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@05DBA
	pop	si	;@05DBE
	mov	di, si	;@05DBF
	and	di, 3	;@05DC1
	shl	di, 1	;@05DC4
	shl	di, 1	;@05DC6
	shl	di, 1	;@05DC8
	lea	di, [di+MODULE_POOLS]	;@05DCA
	xor	bx, bx	;@05DCE
	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;@05DD0
	mov	bx, word ptr cs:BUILTIN_NAMES[bx]	;@05DD4
	add	bx, si	;@05DD9
	mov	si, word ptr es:[si+MD_DEBUG_SCOPE_BASE]	;@05DDB
	cmp	bx, word ptr [di+PL_FREE]	;@05DDF
	je	@@2	;@05DE2
@@1:	mov	bx, word ptr es:[bx+MD_DEBUG_SCOPE_BASE]	;@05DE4
	jmp	short @@4	;@05DE8
@@2:	cmp	di, SYMBOL_POOL2_FREE-2	;@05DEA
	ja	@@3	;@05DEE
	mov	bx, si	;@05DF0
	and	bx, 3	;@05DF2
	inc	bx	;@05DF5
	push	bx	;@05DF6
	and	bx, 3	;@05DF7
	shl	bx, 1	;@05DFA
	shl	bx, 1	;@05DFC
	shl	bx, 1	;@05DFE
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@05E00
	pop	bx	;@05E04
	jmp	@@1	;@05E05
@@3:	mov	bx, word ptr ds:[DEBUG_SCOPE_TABLE_END]	;@05E07
@@4:	cmp	si, bx	;@05E0B
	jae	@@5	;@05E0D
	LOADTAB	es, <DEBUG_SCOPE_TABLE_SEG>	;@05E0F
	mov	di, word ptr es:[si]	;@05E13
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@05E16
	mov	di, word ptr es:[di]	;@05E1A
	cmp	di, word ptr [bp+FMS_SYMBOL]	;@05E1D
	je	@@6	;@05E20
	add	si, 11h	;@05E22
	jmp	@@4	;@05E25
@@5:	stc	;@05E27
	jmp	short @@7	;@05E28
@@6:	LOADTAB	es, <DEBUG_SCOPE_TABLE_SEG>	;@05E2A
	clc	;@05E2E
@@7:	pop	di	;@05E2F
	pop	cx	;@05E30
	pop	bx	;@05E31
	mov	sp, bp	;@05E32
	pop	bp	;@05E34
	ret	4	;@05E35
; RESOLVE_COMMUNALS: resolve a communal symbol from its COMMUNAL_RECs of linked modules: far/near,
; the largest (a tie goes to the one later in the list); typed, the last in the list, the first
; module to define it (the list is pushed at its head); keep its size and module in the symbol and link the symbol into its segment's
; publics; fold the debug counts of an external's DEBUG_SCOPE_ENTRY into its module.  Warns
; "%s conflicts with module %s" when two linked modules' definitions disagree: a far/near kind
; that differs from the one chosen so far (it then returns without resolving the symbol), or
; typed communals of different sizes (it warns and goes on).
RESOLVE_COMMUNALS:	push	bp	;@05E38
	mov	bp, sp	;@05E39
	sub	sp, 90h	;@05E3B
	push	si	;@05E3F
	push	di	;@05E40
	xor	ax, ax	;@05E41
	mov	word ptr [bp+CC_SIZE_LOW], ax	;@05E43
	mov	word ptr [bp+CC_SIZE_HIGH], ax	;@05E47
	mov	word ptr [bp+CC_BEST_WORD_A], ax	;@05E4A
	dec	ax	;@05E4D
	mov	word ptr [bp+CC_MODULE], ax	;@05E4E
	mov	ax, word ptr es:[di]	;@05E51
	mov	word ptr [bp+CC_KIND], ax	;@05E54
	mov	si, word ptr es:[di+SY_COMMUNAL_LIST]	;@05E57
@@1:	cmp	si, -1	;@05E5B
	JFAR	jae, jb, @@6	;@05E5E
	LOADTAB	es, <COMMUNAL_LIST_SEG>	;@05E60
	mov	ax, word ptr es:[si+CM_RELOC_COUNT]	;@05E64
	mov	word ptr [bp+CC_ENTRY_WORD_A], ax	;@05E68
	mov	ax, word ptr es:[si+CM_SIZE]	;@05E6B
	mov	bx, word ptr es:[si+CM_MODULE]	;@05E6F
	mov	cx, word ptr es:[si+CM_SIZE+2]	;@05E73
	mov	dx, word ptr es:[si+CM_SEGMENT]	;@05E77
	mov	si, word ptr es:[si]	;@05E7B
	push	bx	;@05E7E
	and	bx, 3	;@05E7F
	shl	bx, 1	;@05E82
	shl	bx, 1	;@05E84
	shl	bx, 1	;@05E86
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@05E88
	pop	bx	;@05E8C
	cmp	word ptr es:[bx+MD_LINK_ORDER], 2	;@05E8D
	jb	@@1	;@05E92
	cmp	word ptr [bp+CC_KIND], -2	;@05E94
	jb	@@4	;@05E98
	cmp	dx, word ptr [bp+CC_KIND]	;@05E9A
	je	@@2	;@05E9D
	jmp	@@17	;@05E9F
@@2:	cmp	cx, word ptr [bp+CC_SIZE_HIGH]	;@05EA2
	jb	@@1	;@05EA5
	jne	@@3	;@05EA7
	cmp	ax, word ptr [bp+CC_SIZE_LOW]	;@05EA9
	jb	@@1	;@05EAD
@@3:	mov	word ptr [bp+CC_SIZE_LOW], ax	;@05EAF
	mov	word ptr [bp+CC_MODULE], bx	;@05EB3
	mov	word ptr [bp+CC_SIZE_HIGH], cx	;@05EB6
	mov	ax, word ptr [bp+CC_ENTRY_WORD_A]	;@05EB9
	mov	word ptr [bp+CC_BEST_WORD_A], ax	;@05EBC
	mov	word ptr [bp+CC_KIND], dx	;@05EBF
	jmp	@@1	;@05EC2
@@4:	cmp	word ptr [bp+CC_MODULE], -1	;@05EC4
	je	@@3	;@05EC8
	cmp	ax, word ptr [bp+CC_SIZE_LOW]	;@05ECA
	jne	@@5	;@05ECE
	cmp	cx, word ptr [bp+CC_SIZE_HIGH]	;@05ED0
	jne	@@5	;@05ED3
	jmp	@@3	;@05ED5
@@5:	call	@@19	;@05ED7
	jmp	@@3	;@05EDA
@@6:	cmp	word ptr [bp+CC_MODULE], -1	;@05EDC
	jne	@@7	;@05EE0
	jmp	@@16	;@05EE2
@@7:	push	di	;@05EE5
	and	di, 3	;@05EE6
	shl	di, 1	;@05EE9
	shl	di, 1	;@05EEB
	shl	di, 1	;@05EED
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@05EEF
	pop	di	;@05EF3
	mov	ax, word ptr [bp+CC_SIZE_LOW]	;@05EF4
	mov	word ptr es:[di+SY_COMMUNAL_SIZE], ax	;@05EF8
	mov	ax, word ptr [bp+CC_SIZE_HIGH]	;@05EFC
	mov	word ptr es:[di+SY_COMMUNAL_SIZE+2], ax	;@05EFF
	mov	bx, word ptr [bp+CC_MODULE]	;@05F03
	mov	word ptr es:[di+SY_MODULE], bx	;@05F06
	mov	si, word ptr [bp+CC_KIND]	;@05F0A
	mov	word ptr es:[di], si	;@05F0D
	mov	word ptr es:[di+SY_NEXT_IN_SEGMENT], 0FFFFh	;@05F10
	cmp	si, -2	;@05F16
	jb	@@8	;@05F19
	jmp	@@16	;@05F1B
@@8:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@05F1E
	mov	cx, word ptr es:[si+SG_PUBLICS]	;@05F22
	cmp	cx, -1	;@05F26
	je	@@9	;@05F29
	mov	cx, di	;@05F2B
	xchg	word ptr es:[si+SG_PUBLICS], cx	;@05F2D
	push	di	;@05F31
	and	di, 3	;@05F32
	shl	di, 1	;@05F35
	shl	di, 1	;@05F37
	shl	di, 1	;@05F39
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@05F3B
	pop	di	;@05F3F
	mov	word ptr es:[di+SY_NEXT_IN_SEGMENT], cx	;@05F40
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@05F44
@@9:	mov	cx, word ptr [bp+CC_BEST_WORD_A]	;@05F48
	add	word ptr es:[si+SG_FIXUP_COUNT], cx	;@05F4B
	add	word ptr ds:[EXE_RELOC_COUNT], cx	;@05F4F
	mov	bx, word ptr [bp+CC_MODULE]	;@05F53
	push	bx	;@05F56
	and	bx, 3	;@05F57
	shl	bx, 1	;@05F5A
	shl	bx, 1	;@05F5C
	shl	bx, 1	;@05F5E
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@05F60
	pop	bx	;@05F64
	add	word ptr es:[bx+MD_RELOC_COUNT], cx	;@05F65
	push	di	;@05F69
	push	bx	;@05F6A
	call	FIND_SYMBOL_DEBUG_SCOPE	;@05F6B
	jae	@@10	;@05F6E
	jmp	@@16	;@05F70
@@10:	mov	di, bx	;@05F73
	mov	al, byte ptr es:[si+DSC_DEBUG_KIND]	;@05F75
	mov	bx, word ptr es:[si+DSC_SOURCE_COUNT]	;@05F79
	mov	cx, word ptr es:[si+DSC_LINE_COUNT]	;@05F7D
	mov	dx, word ptr es:[si+DSC_SYMBOL_COUNT]	;@05F81
	push	word ptr es:[si+DSC_COVERAGE_SIZE]	;@05F85
	push	word ptr es:[si+DSC_COVERAGE_COUNT]	;@05F89
	push	word ptr es:[si+DSC_CORREL_COUNT]	;@05F8D
	push	word ptr es:[si+DSC_SCOPE_COUNT]	;@05F91
	push	di	;@05F95
	and	di, 3	;@05F96
	shl	di, 1	;@05F99
	shl	di, 1	;@05F9B
	shl	di, 1	;@05F9D
	LOADSEG	es, <di+MODULE_POOL_SEGMENTS>	;@05F9F
	pop	di	;@05FA3
	cmp	byte ptr es:[di+MD_DEBUG_KIND], 0	;@05FA4
	jne	@@11	;@05FA9
	mov	byte ptr es:[di+MD_DEBUG_KIND], al	;@05FAB
@@11:	add	word ptr es:[di+MD_SOURCE_FILES], bx	;@05FAF
	pop	bx	;@05FB3
	add	word ptr es:[di+MD_SCOPE_COUNT], bx	;@05FB4
	pop	bx	;@05FB8
	add	word ptr es:[di+MD_CORRELATIONS], bx	;@05FB9
	add	word ptr es:[di+MD_LINE_COUNT], cx	;@05FBD
	mov	ax, word ptr es:[di+MD_CORRELATIONS]	;@05FC1
	cmp	ax, word ptr ds:[MAX_MODULE_CORRELATIONS]	;@05FC5
	jbe	@@12	;@05FC9
	mov	word ptr ds:[MAX_MODULE_CORRELATIONS], ax	;@05FCB
@@12:	cmp	dx, word ptr ds:[MAX_MODULE_LOCALS]	;@05FCE
	jbe	@@13	;@05FD2
	mov	word ptr ds:[MAX_MODULE_LOCALS], dx	;@05FD4
@@13:	add	word ptr es:[di+MD_SYMBOL_COUNT], dx	;@05FD8
	pop	dx	;@05FDC
	add	word ptr es:[di+MD_DEBUG_BLOCK_COUNT], dx	;@05FDD
	mov	dx, word ptr es:[di+MD_DEBUG_BLOCK_COUNT]	;@05FE1
	cmp	dx, word ptr ds:[MAX_COVERAGE_RECORDS]	;@05FE5
	jbe	@@14	;@05FE9
	mov	word ptr ds:[MAX_COVERAGE_RECORDS], dx	;@05FEB
@@14:	pop	dx	;@05FEF
	add	word ptr es:[di+MD_EE_SIZE], dx	;@05FF0
	mov	dx, word ptr es:[di+MD_EE_SIZE]	;@05FF4
	cmp	dx, word ptr ds:[MAX_COVERAGE_OFFSETS]	;@05FF8
	jbe	@@15	;@05FFC
	mov	word ptr ds:[MAX_COVERAGE_OFFSETS], dx	;@05FFE
@@15:	LOADTAB	es, <DEBUG_SCOPE_TABLE_SEG>	;@06002
	mov	si, word ptr es:[si]	;@06006
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@06009
	mov	si, word ptr es:[si]	;@0600D
	push	si	;@06010
	and	si, 3	;@06011
	shl	si, 1	;@06014
	shl	si, 1	;@06016
	shl	si, 1	;@06018
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@0601A
	pop	si	;@0601E
	mov	si, word ptr es:[si]	;@0601F
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06022
	or	byte ptr es:[si+SG_MARK], 1	;@06026
@@16:	pop	di	;@0602B
	pop	si	;@0602C
	mov	sp, bp	;@0602D
	pop	bp	;@0602F
	ret	;@06030
@@17:	cmp	word ptr [bp+CC_MODULE], -1	;@06031
	jne	@@18	;@06035
	jmp	@@2	;@06037
@@18:	call	@@19	;@0603A
	jmp	@@16	;@0603D
@@19:	push	ax	;@0603F
	push	bx	;@06040
	push	cx	;@06041
	push	dx	;@06042
	push	si	;@06043
	push	di	;@06044
	push	di	;@06045
	push	di	;@06046
	and	di, 3	;@06047
	shl	di, 1	;@0604A
	shl	di, 1	;@0604C
	shl	di, 1	;@0604E
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@06050
	pop	di	;@06054
	mov	si, word ptr es:[di+SY_NAME]	;@06055
	push	si	;@06059
	and	si, 3	;@0605A
	shl	si, 1	;@0605D
	shl	si, 1	;@0605F
	shl	si, 1	;@06061
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@06063
	pop	si	;@06067
	cmp	byte ptr es:[si+NM_TEXT], 40h	;@06068
	mov	di, MESSAGE_NAME_1	;@0606D
	je	@@20	;@06070
	call COPY_NAME	;@06072
	jmp	short @@21	;@06075
@@20:	push	bx	;@06077
	call DEMANGLE_NAME	;@06078
	pop	bx	;@0607B
@@21:	mov	si, word ptr [bp+CC_MODULE]	;@0607C
	push	si	;@0607F
	and	si, 3	;@06080
	shl	si, 1	;@06083
	shl	si, 1	;@06085
	shl	si, 1	;@06087
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@06089
	pop	si	;@0608D
	mov	si, word ptr es:[si]	;@0608E
	mov	di, MESSAGE_NAME_2	;@06091
	call COPY_NAME	;@06094
	push	bx	;@06097
	mov	ds, word ptr TABLES_SEGMENT	;@06098
	push	ds	;@0609D
	mov	ax, MESSAGE_NAME_2	;@0609E
	push	ax	;@060A1
	push	cs	;@060A2
	mov	ax, offset BUILTIN_NAMES+6	;@060A3
	push	ax	;@060A6
	OUTCALL	STRING_APPEND	;@060A7
	pop	bx	;@060AC
	push	bx	;@060AD
	push	ss	;@060AE
	lea	ax, [bp+CC_NAME_BUFFER]	;@060AF
	push	ax	;@060B3
	push	bx	;@060B4
	and	bx, 3	;@060B5
	shl	bx, 1	;@060B8
	shl	bx, 1	;@060BA
	shl	bx, 1	;@060BC
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@060BE
	pop	bx	;@060C2
	mov	si, word ptr es:[bx]	;@060C3
	push	si	;@060C6
	and	si, 3	;@060C7
	shl	si, 1	;@060CA
	shl	si, 1	;@060CC
	shl	si, 1	;@060CE
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@060D0
	pop	si	;@060D4
	inc	si	;@060D5
	inc	si	;@060D6
	push	es	;@060D7
	push	si	;@060D8
	call	PSTRING_TO_ASCIZ	;@060D9
	push	ds	;@060DC
	mov	ax, MESSAGE_NAME_2	;@060DD
	push	ax	;@060E0
	push	ss	;@060E1
	lea	ax, [bp+CC_NAME_BUFFER]	;@060E2
	push	ax	;@060E6
	OUTCALL	STRING_APPEND	;@060E7
	push	ds	;@060EC
	mov	ax, MESSAGE_NAME_2	;@060ED
	push	ax	;@060F0
	push	ds	;@060F1
	mov	ax, MESSAGE_NAME_1	;@060F2
	push	ax	;@060F5
	mov	cx, 8	;@060F6
	push	cx	;@060F9
	mov	ax, M_CONFLICTS_WITH_MODULE	;@060FA
	push	ax	;@060FD
	call WARNING	;@060FE
	pop	bx	;@06101
	pop	di	;@06102
	pop	di	;@06103
	pop	si	;@06104
	pop	dx	;@06105
	pop	cx	;@06106
	pop	bx	;@06107
	pop	ax	;@06108
	ret	;@06109
; ALLOCATE_COMMUNAL: give the communal symbol DI its place (after RESOLVE_COMMUNALS; nothing,
; SYF_COMMUNAL kept, when SY_MODULE is then FFFFh). Far (SY_SEGMENT FFFEh): new FAR_BSS
; segments _COMDEF_xx_ (letters from COMDEF_NAME_COUNTER, no group) of up to 64K each (ACBP 60h,
; then 20h), added to the sort list; the symbol at offset 0 of the first. Near (FFFFh): the end
; of the _COMDEF_ segment in DGROUP (class BSS, ACBP 48h, made once, NEAR_COMDEF_SEGMENT, added to
; the sort list); any other SY_SEGMENT: the end of that segment; the segment grows by the size,
; and the near one reaching 64K (not USE32_PROCESSING) gives "Common segment exceeds 64K" once.
; Clears SYF_COMMUNAL when placed (formerly COMMON_TOO_BIG).
ALLOCATE_COMMUNAL:	push	bp	;@0610A
	mov	bp, sp	;@0610B
	sub	sp, 0Ah	;@0610D
	mov	word ptr [bp+CTB_FIRST_SEGMENT], 0FFFFh	;@06110
	push	ax	;@06115
	push	bx	;@06116
	push	cx	;@06117
	push	dx	;@06118
	push	si	;@06119
	push	di	;@0611A
	call	RESOLVE_COMMUNALS	;@0611B
	mov	si, di	;@0611E
	push	si	;@06120
	and	si, 3	;@06121
	shl	si, 1	;@06124
	shl	si, 1	;@06126
	shl	si, 1	;@06128
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@0612A
	pop	si	;@0612E
	mov	ax, word ptr es:[si+SY_MODULE]	;@0612F
	mov	word ptr [bp+CTB_MODULE], ax	;@06133
	cmp	ax, 0FFFFh	;@06136
	jne	@@1	;@06139
	jmp	@@12	;@0613B
@@1:	mov	ax, word ptr es:[si+SY_COMMUNAL_SIZE]	;@0613E
	mov	word ptr [bp+CTB_SIZE_LOW], ax	;@06142
ifdef	IDE
	mov	word ptr [bp-6], 0	;+4ED9
else
	mov	ax, word ptr es:[si+SY_COMMUNAL_SIZE+2]	;@06145
	mov	word ptr [bp+CTB_SIZE_HIGH], ax	;@06149
endif
	mov	di, word ptr es:[si]	;@0614C
	mov	word ptr [bp+CTB_KIND], di	;@0614F
	cmp	di, -2	;@06152
	jae	@@2	;@06155
	jmp	@@10	;@06157
@@2:	jne	@@8	;@0615A
	mov	dx, word ptr [bp+CTB_SIZE_HIGH]	;@0615C
	mov	ax, word ptr [bp+CTB_SIZE_LOW]	;@0615F
	mov	cx, 60h	;@06162
	jmp	short @@5	;@06165
@@3:	cmp	dx, 1	;@06167
	jb	@@7	;@0616A
	ja	@@4	;@0616C
	cmp	ax, 0	;@0616E
	je	@@7	;@06171
@@4:	push	dx	;@06173
	push	ax	;@06174
	mov	dx, 1	;@06175
	xor	ax, ax	;@06178
	call	@@14	;@0617A
	mov	cx, 20h	;@0617D
	pop	ax	;@06180
	pop	dx	;@06181
	sub	ax, 0	;@06182
	sbb	dx, 1	;@06185
	jmp	short @@5	;@06188
@@5:	cmp	dx, 0	;@0618A
	ja	@@3	;@0618D
	cmp	ax, 0	;@0618F
	jne	@@3	;@06192
@@6:	xor	ax, ax	;@06194
	push	si	;@06196
	and	si, 3	;@06197
	shl	si, 1	;@0619A
	shl	si, 1	;@0619C
	shl	si, 1	;@0619E
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@061A0
	pop	si	;@061A4
	mov	word ptr es:[si+SY_COMMUNAL_SIZE+2], ax	;@061A5
	mov	word ptr es:[si+SY_COMMUNAL_SIZE], ax	;@061A9
	mov	ax, word ptr [bp+CTB_FIRST_SEGMENT]	;@061AD
	mov	word ptr es:[si], ax	;@061B0
	and	byte ptr es:[si+SY_FLAGS], 0F7h	;@061B3
	jmp	@@12	;@061B8
@@7:	call	@@14	;@061BB
	jmp	@@6	;@061BE
@@8:	mov	di, word ptr ds:[NEAR_COMDEF_SEGMENT]	;@061C0
	cmp	di, -1	;@061C4
	jne	@@10	;@061C7
	call	ALLOC_SEGMENT_ENTRY	;@061C9
	mov	word ptr ds:[NEAR_COMDEF_SEGMENT], di	;@061CC
	mov	ax, word ptr ds:[COMDEF_NAME]	;@061D0
	mov	word ptr es:[di], ax	;@061D3
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@061D6
	mov	ax, word ptr ds:[DGROUP_NAME]	;@061DA
	mov	word ptr es:[di], ax	;@061DD
	mov	dx, word ptr ds:[BSS_NAME]	;@061E0
	mov	al, 48h	;@061E4
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@061E6
	mov	byte ptr es:[di+SD_ACBP], al	;@061EA
	mov	word ptr es:[di+SD_CLASS], dx	;@061EE
	mov	ax, word ptr [bp+CTB_MODULE]	;@061F2
	mov	word ptr es:[di+SD_MODULE], ax	;@061F5
	xchg	ax, di	;@061F9
	push	ax	;@061FA
	mov	di, 2	;@061FB
	push	di	;@061FE
	mov	di, SORT_LIST_END-2	;@061FF
	call	POOL_ALLOC	;@06202
	jae	@@9	;@06205
	call	TABLE_OVERFLOW	;@06207
@@9:	pop	ax	;@0620A
	mov	word ptr es:[di], ax	;@0620B
	xchg	ax, di	;@0620E
@@10:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0620F
	mov	ax, word ptr es:[di+SD_LENGTH]	;@06213
	push	ax	;@06217
	add	ax, word ptr [bp+CTB_SIZE_LOW]	;@06218
	mov	word ptr es:[di+SD_LENGTH], ax	;@0621B
ifdef	IDE
	jb	@@13	;+4FCA
else
	mov	al, byte ptr es:[di+SD_LENGTH_HI]	;@0621F
	mov	ah, 0	;@06223
	push	ax	;@06225
	adc	ax, word ptr [bp+CTB_SIZE_HIGH]	;@06226
	mov	byte ptr es:[di+SD_LENGTH_HI], al	;@06229
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@0622D
	jne	@@11	;@06232
	cmp	ax, 0	;@06234
	jne	@@13	;@06237
endif
@@11:	push	si	;@06239
	and	si, 3	;@0623A
	shl	si, 1	;@0623D
	shl	si, 1	;@0623F
	shl	si, 1	;@06241
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@06243
	pop	si	;@06247
ifdef	IDE
	pop	word ptr es:[si+4]	;+4FE2
else
	pop	word ptr es:[si+SY_COMMUNAL_SIZE+2]	;@06248
endif
ifndef	IDE
	pop	word ptr es:[si+SY_COMMUNAL_SIZE]	;@0624C
endif
	mov	word ptr es:[si], di	;@06250
	and	byte ptr es:[si+SY_FLAGS], 0F7h	;@06253
@@12:	pop	di	;@06258
	pop	si	;@06259
	pop	dx	;@0625A
	pop	cx	;@0625B
	pop	bx	;@0625C
	pop	ax	;@0625D
	mov	sp, bp	;@0625E
	pop	bp	;@06260
	ret	;@06261
@@13:	cmp	word ptr [bp+CTB_KIND], -1	;@06262
	jne	@@11	;@06266
	cmp	word ptr ds:[COMMON_OVER_64K_REPORTED], -1	;@06268
	jne	@@11	;@0626D
	mov	word ptr ds:[COMMON_OVER_64K_REPORTED], 1	;@0626F
	push	ax	;@06275
	push	bx	;@06276
	push	cx	;@06277
	push	dx	;@06278
	push	si	;@06279
	push	di	;@0627A
	xor	ax, ax	;@0627B
	push	ax	;@0627D
	mov	ax, M_COMMON_OVER_64K	;@0627E
	push	ax	;@06281
	call ERROR	;@06282
	pop	di	;@06285
	pop	si	;@06286
	pop	dx	;@06287
	pop	cx	;@06288
	pop	bx	;@06289
	pop	ax	;@0628A
	jmp	@@11	;@0628B
@@14:	push	cx	;@0628D
	push	dx	;@0628E
	push	ax	;@0628F
	push	cx	;@06290
	mov	ax, word ptr ds:[COMDEF_NAME_COUNTER]	;@06291
	inc	ax	;@06294
	mov	word ptr ds:[COMDEF_NAME_COUNTER], ax	;@06295
	mov	dl, 1Ah	;@06298
	div	dl	;@0629A
	add	ax, 4141h	;@0629C
	push	si	;@0629F
	mov	si, NEAR_COMDEF_SEGMENT+2	;@062A0
	mov	byte ptr [si], 0Bh	;@062A3
	mov	word ptr [si+1], 435Fh	;@062A6
	mov	word ptr [si+3], 4D4Fh	;@062AB
	mov	word ptr [si+5], 4544h	;@062B0
	mov	word ptr [si+7], 5F46h	;@062B5
	mov	word ptr [si+9], ax	;@062BA
	mov	byte ptr [si+0Bh], 5Fh	;@062BD
	mov	ah, 80h	;@062C1
	mov	word ptr ds:[HASH_NAME_SEGMENT], ds	;@062C3
	call	HASH_NAME	;@062C7
	push	bx	;@062CA
	call	ALLOC_SEGMENT_ENTRY	;@062CB
	pop	bx	;@062CE
	mov	word ptr es:[di], bx	;@062CF
	mov	ax, word ptr ds:[NAME_NUMBER_COUNTER]	;@062D2
	inc	ax	;@062D5
	mov	word ptr ds:[NAME_NUMBER_COUNTER], ax	;@062D6
	push	bx	;@062D9
	and	bx, 3	;@062DA
	shl	bx, 1	;@062DD
	shl	bx, 1	;@062DF
	shl	bx, 1	;@062E1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@062E3
	pop	bx	;@062E7
	mov	word ptr es:[bx], ax	;@062E8
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@062EB
	mov	word ptr es:[di], 0FFFFh	;@062EF
	pop	si	;@062F4
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@062F5
	pop	cx	;@062F9
	mov	byte ptr es:[di+SD_ACBP], cl	;@062FA
	mov	dx, word ptr ds:[FAR_BSS_NAME]	;@062FE
	mov	word ptr es:[di+SD_CLASS], dx	;@06302
	mov	ax, word ptr [bp+CTB_MODULE]	;@06306
	mov	word ptr es:[di+SD_MODULE], ax	;@06309
	xchg	ax, di	;@0630D
	push	ax	;@0630E
	mov	di, 2	;@0630F
	push	di	;@06312
	mov	di, SORT_LIST_END-2	;@06313
	call	POOL_ALLOC	;@06316
	jae	@@15	;@06319
	call	TABLE_OVERFLOW	;@0631B
@@15:	pop	ax	;@0631E
	mov	word ptr es:[di], ax	;@0631F
	xchg	ax, di	;@06322
	pop	ax	;@06323
	pop	dx	;@06324
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06325
	mov	word ptr es:[di+SD_LENGTH], ax	;@06329
	mov	byte ptr es:[di+SD_LENGTH_HI], dl	;@0632D
	cmp	word ptr [bp+CTB_FIRST_SEGMENT], -1	;@06331
	jne	@@16	;@06335
	mov	word ptr [bp+CTB_FIRST_SEGMENT], di	;@06337
@@16:	pop	cx	;@0633A
	ret	;@0633B
; ALLOCATE_COMMUNALS: ALLOCATE_COMMUNAL for every communal symbol that is not local or
; external, in all four symbol pools (the link-order test is dead: SY_FLAGS is never just 1
; here); then empty and trim the communal record table (COMMUNAL_LIST_END, pool 7A2h) (formerly CHECK_COMMON_SIZES).
ALLOCATE_COMMUNALS:	push	ax	;@0633C
	push	bx	;@0633D
	push	cx	;@0633E
	push	dx	;@0633F
	push	si	;@06340
	push	di	;@06341
	xor	di, di	;@06342
	push	di	;@06344
	mov	bx, SYMBOL_POOL0_FREE-2	;@06345
@@1:	push	di	;@06348
	and	di, 3	;@06349
	shl	di, 1	;@0634C
	shl	di, 1	;@0634E
	shl	di, 1	;@06350
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@06352
	pop	di	;@06356
	jmp	short @@5	;@06357
@@2:	test	byte ptr es:[di+SY_FLAGS], 14h	;@06359
	jne	@@4	;@0635E
	test	byte ptr es:[di+SY_FLAGS], 8	;@06360
	je	@@4	;@06365
	push	bx	;@06367
	mov	bx, word ptr es:[di+SY_MODULE]	;@06368
	push	bx	;@0636C
	and	bx, 3	;@0636D
	shl	bx, 1	;@06370
	shl	bx, 1	;@06372
	shl	bx, 1	;@06374
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@06376
	pop	bx	;@0637A
	mov	ax, word ptr es:[bx+MD_LINK_ORDER]	;@0637B
	pop	bx	;@0637F
	push	di	;@06380
	and	di, 3	;@06381
	shl	di, 1	;@06384
	shl	di, 1	;@06386
	shl	di, 1	;@06388
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@0638A
	pop	di	;@0638E
	cmp	ax, 2	;@0638F
	jae	@@3	;@06392
	cmp	byte ptr es:[di+SY_FLAGS], 1	;@06394
	je	@@4	;@06399
@@3:	call	ALLOCATE_COMMUNAL	;@0639B
@@4:	add	di, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@0639E
@@5:	cmp	di, word ptr [bx+PL_FREE]	;@063A2
	jb	@@2	;@063A5
	cmp	bx, SYMBOL_POOL2_FREE-2	;@063A7
	ja	@@6	;@063AB
	add	bx, 8	;@063AD
	pop	di	;@063B0
	inc	di	;@063B1
	push	di	;@063B2
ifdef	TLINKX
	jmp	@@1	;=061E1
else
	JMPN	@@1	;@063B3
endif
@@6:	pop	ax	;@063B5
	mov	word ptr ds:[COMMUNAL_LIST_END], 0	;@063B6
	mov	di, COMMUNAL_LIST_LIMIT	;@063BC
	call	TRIM_TABLE	;@063BF
	pop	di	;@063C2
	pop	si	;@063C3
	pop	dx	;@063C4
	pop	cx	;@063C5
	pop	bx	;@063C6
	pop	ax	;@063C7
	ret	;@063C8
; PROCESS_MODULE: link module entry SI and, first, every module it needs, unless it is
; already done (MD_LINK_ORDER 2 or more). AX = running relocation total (adds MD_RELOC_COUNT),
; DX = running link order number. Marks it in progress (2), then for each of its extern slots
; sets SYF_REFERENCED in the symbol; a defined public's module (SY_MODULE) is processed in
; turn; in NE output an imported symbol gets IMP_REFERENCED = FFFFh. Then gives the module the
; next order number (DX+1 into MD_LINK_ORDER) and appends its segment entries to the sort list
; (pool 7BAh, SORT_LIST_SEG); DEBSYM/DEBTYP class segments are dropped instead (SD_ACBP FFh).
PROCESS_MODULE:	push	si	;@063C9
	and	si, 3	;@063CA
	shl	si, 1	;@063CD
	shl	si, 1	;@063CF
	shl	si, 1	;@063D1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@063D3
	pop	si	;@063D7
	cmp	word ptr es:[si+MD_LINK_ORDER], 2	;@063D8
	jb	@@1	;@063DD
	ret	;@063DF
@@1:	push	bp	;@063E0
	mov	bp, sp	;@063E1
	sub	sp, 2	;@063E3
	push	bx	;@063E6
	push	cx	;@063E7
	push	di	;@063E8
	mov	di, si	;@063E9
	and	di, 3	;@063EB
	shl	di, 1	;@063EE
	shl	di, 1	;@063F0
	shl	di, 1	;@063F2
	lea	di, [di+MODULE_POOLS]	;@063F4
	mov	word ptr es:[si+MD_LINK_ORDER], 2	;@063F8
	push	si	;@063FE
	add	ax, word ptr es:[si+MD_RELOC_COUNT]	;@063FF
	cmp	si, word ptr ds:[CURRENT_MODULE_NUMBER]	;@06403
	jne	@@2	;@06407
	mov	cx, word ptr ds:[EXTERN_LIST_TAIL]	;@06409
	add	cx, 2	;@0640D
	mov	word ptr [bp+PM_NEXT_MODULE], 0FFFFh	;@06410
	jmp	short @@3	;@06415
@@2:	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;@06417
	mov	bh, 0	;@0641B
	mov	bx, word ptr cs:BUILTIN_NAMES[bx]	;@0641D
	push	si	;@06422
	add	si, bx	;@06423
	mov	word ptr [bp+PM_NEXT_MODULE], si	;@06425
	cmp	si, word ptr [di+PL_FREE]	;@06428
	pop	si	;@0642B
	jae	@@6	;@0642C
	mov	cx, word ptr es:[bx+si+4]	;@0642E
@@3:	mov	bx, word ptr es:[si+MD_EXTERN_BASE]	;@06432
@@4:	cmp	bx, cx	;@06436
	jb	@@5	;@06438
	jmp	@@9	;@0643A
@@5:	LOADTAB	es, <EXTERN_TABLE_SEG>	;@0643D
	mov	si, word ptr es:[bx]	;@06441
	push	si	;@06444
	and	si, 3	;@06445
	shl	si, 1	;@06448
	shl	si, 1	;@0644A
	shl	si, 1	;@0644C
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@0644E
	pop	si	;@06452
	or	byte ptr es:[si+SY_FLAGS], 1	;@06453
	test	byte ptr es:[si+SY_FLAGS], 18h	;@06458
	jne	@@8	;@0645D
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0645F
	je	@@7	;@06464
	test	byte ptr es:[si+SY_FLAGS], 20h	;@06466
	je	@@7	;@0646B
	mov	si, word ptr es:[si+SY_IMPORT]	;@0646D
	LOADTAB	es, <IMPORT_TABLE_SEG>	;@06471
	mov	word ptr es:[si+IMP_REFERENCED], 0FFFFh	;@06475
	jmp	short @@8	;@0647B
@@6:	mov	bx, word ptr es:[si+MD_EXTERN_BASE]	;@0647D
	add	di, 8	;@06481
	push	si	;@06484
	and	si, 3	;@06485
	inc	si	;@06488
	push	si	;@06489
	and	si, 3	;@0648A
	shl	si, 1	;@0648D
	shl	si, 1	;@0648F
	shl	si, 1	;@06491
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@06493
	pop	si	;@06497
	mov	cx, word ptr es:[si+MD_EXTERN_BASE]	;@06498
	mov	word ptr [bp+PM_NEXT_MODULE], si	;@0649C
	pop	si	;@0649F
	push	si	;@064A0
	and	si, 3	;@064A1
	shl	si, 1	;@064A4
	shl	si, 1	;@064A6
	shl	si, 1	;@064A8
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@064AA
	pop	si	;@064AE
ifdef	TLINKX
	jmp	@@4	;=062DD
else
	JMPN	@@4	;@064AF
endif
@@7:	mov	si, word ptr es:[si+SY_MODULE]	;@064B1
	call	PROCESS_MODULE	;@064B5
@@8:	add	bx, 2	;@064B8
	jmp	@@4	;@064BB
@@9:	pop	si	;@064BE
	push	si	;@064BF
	and	si, 3	;@064C0
	shl	si, 1	;@064C3
	shl	si, 1	;@064C5
	shl	si, 1	;@064C7
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@064C9
	pop	si	;@064CD
	inc	dx	;@064CE
	mov	word ptr es:[si+MD_LINK_ORDER], dx	;@064CF
	mov	bx, word ptr es:[si+MD_SEGMENT_BASE]	;@064D3
	push	si	;@064D7
	mov	si, word ptr [bp+PM_NEXT_MODULE]	;@064D8
	cmp	si, -1	;@064DB
	jne	@@10	;@064DE
	mov	cx, word ptr ds:[LAST_SEGMENT_ENTRY]	;@064E0
	add	cx, 0Ah	;@064E4
	jmp	short @@11	;@064E7
@@10:	push	si	;@064E9
	and	si, 3	;@064EA
	shl	si, 1	;@064ED
	shl	si, 1	;@064EF
	shl	si, 1	;@064F1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@064F3
	pop	si	;@064F7
	mov	cx, word ptr es:[si+MD_SEGMENT_BASE]	;@064F8
@@11:	pop	si	;@064FC
@@12:	cmp	bx, cx	;@064FD
	jae	@@16	;@064FF
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06501
	push	ax	;@06505
	mov	ax, word ptr es:[bx+SD_CLASS]	;@06506
	cmp	ax, word ptr ds:[DEBSYM_NAME]	;@0650A
	je	@@15	;@0650E
	cmp	ax, word ptr ds:[DEBTYP_NAME]	;@06510
	je	@@15	;@06514
	pop	ax	;@06516
	mov	di, 2	;@06517
	push	di	;@0651A
	mov	di, SORT_LIST_END-2	;@0651B
	call	POOL_ALLOC	;@0651E
	jae	@@13	;@06521
	call	TABLE_OVERFLOW	;@06523
@@13:	mov	word ptr es:[di], bx	;@06526
@@14:	add	bx, 0Ah	;@06529
	jmp	@@12	;@0652C
@@15:	pop	ax	;@0652E
	mov	byte ptr es:[bx+SD_ACBP], 0FFh	;@0652F
	jmp	@@14	;@06534
@@16:	pop	di	;@06536
	pop	cx	;@06537
	pop	bx	;@06538
	mov	sp, bp	;@06539
	pop	bp	;@0653B
	ret	;@0653C
; PROCESS_MODULES: (a phase of LINK) PROCESS_MODULE the start module (START_MODULE; in NE
; output not when it is an unneeded library module, MD_LINK_ORDER 1), then every module entry
; still at MD_LINK_ORDER 0, up to LAST_MODULE_ENTRY. Stores the last order number in
; MODULE_ORDER_COUNTER and the relocation total in EXE_RELOC_COUNT, then calls ALLOCATE_COMMUNALS.
PROCESS_MODULES:	xor	ax, ax	;@0653D
	mov	dx, 2	;@0653F
	mov	si, word ptr ds:[START_MODULE]	;@06542
	cmp	si, -1	;@06546
	je	@@2	;@06549
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0654B
	jne	@@1	;@06550
	push	si	;@06552
	and	si, 3	;@06553
	shl	si, 1	;@06556
	shl	si, 1	;@06558
	shl	si, 1	;@0655A
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@0655C
	pop	si	;@06560
	cmp	word ptr es:[si+MD_LINK_ORDER], 1	;@06561
	je	@@2	;@06566
@@1:	call	PROCESS_MODULE	;@06568
@@2:	push	di	;@0656B
	xor	si, si	;@0656C
	push	si	;@0656E
	mov	di, MODULE_POOLS	;@0656F
	push	si	;@06572
	and	si, 3	;@06573
	shl	si, 1	;@06576
	shl	si, 1	;@06578
	shl	si, 1	;@0657A
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@0657C
	pop	si	;@06580
@@3:	cmp	word ptr es:[si+MD_LINK_ORDER], 0	;@06581
	jne	@@4	;@06586
	call	PROCESS_MODULE	;@06588
@@4:	cmp	si, word ptr ds:[LAST_MODULE_ENTRY]	;@0658B
	je	@@7	;@0658F
	push	si	;@06591
	and	si, 3	;@06592
	shl	si, 1	;@06595
	shl	si, 1	;@06597
	shl	si, 1	;@06599
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@0659B
	pop	si	;@0659F
	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;@065A0
	mov	bh, 0	;@065A4
	add	si, word ptr cs:BUILTIN_NAMES[bx]	;@065A6
	cmp	si, word ptr [di+PL_FREE]	;@065AB
	jae	@@5	;@065AE
	push	si	;@065B0
	add	si, 38h	;@065B1
	cmp	si, -80h	;@065B4
	pop	si	;@065B7
	jb	@@3	;@065B8
@@5:	cmp	di, MODULE_POOL2_FREE-2	;@065BA
	jbe	@@6	;@065BE
	jmp	short @@7	;@065C0
@@6:	add	di, 8	;@065C2
	and	si, 3	;@065C5
	inc	si	;@065C8
	push	si	;@065C9
	and	si, 3	;@065CA
	shl	si, 1	;@065CD
	shl	si, 1	;@065CF
	shl	si, 1	;@065D1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@065D3
	pop	si	;@065D7
	jmp	@@3	;@065D8
@@7:	add	sp, 2	;@065DA
	pop	di	;@065DD
	mov	word ptr ds:[MODULE_ORDER_COUNTER], dx	;@065DE
	mov	word ptr ds:[EXE_RELOC_COUNT], ax	;@065E2
	call	ALLOCATE_COMMUNALS	;@065E5
	ret	;@065E8
; CHECK_OVR_PREPARE: (a phase of LINK, with overlays) look up `__OvrPrepare`; when it is a
; defined public whose module is not linked yet (MD_LINK_ORDER below 2), link that module
; (PROCESS_MODULE), updating MODULE_ORDER_COUNTER and adding to EXE_RELOC_COUNT.
ifdef	TLINKX
CHECK_OVR_PREPARE:	mov	si, 0B6h	;=06417
else
CHECK_OVR_PREPARE:	mov	si, offset BUILTIN_NAMES+0CEh	;@065E9
endif
	mov	ah, 0	;@065EC
ifdef	TLINKX
	mov	word ptr ds:[HASH_NAME_SEGMENT], 197h	;=0641C
else
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;@065EE
endif
	call	FIND_NAME	;@065F2
	jb	@@1	;@065F5
	push	bx	;@065F7
	and	bx, 3	;@065F8
	shl	bx, 1	;@065FB
	shl	bx, 1	;@065FD
	shl	bx, 1	;@065FF
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@06601
	pop	bx	;@06605
	test	byte ptr es:[bx+SY_FLAGS], 18h	;@06606
	jne	@@1	;@0660B
	mov	bx, word ptr es:[bx+SY_MODULE]	;@0660D
	push	bx	;@06611
	and	bx, 3	;@06612
	shl	bx, 1	;@06615
	shl	bx, 1	;@06617
	shl	bx, 1	;@06619
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@0661B
	pop	bx	;@0661F
	cmp	word ptr es:[bx+MD_LINK_ORDER], 2	;@06620
	jae	@@1	;@06625
	mov	dx, word ptr ds:[MODULE_ORDER_COUNTER]	;@06627
	mov	si, bx	;@0662B
	xor	ax, ax	;@0662D
	call	PROCESS_MODULE	;@0662F
	mov	word ptr ds:[MODULE_ORDER_COUNTER], dx	;@06632
	add	word ptr ds:[EXE_RELOC_COUNT], ax	;@06636
@@1:	ret	;@0663A
; COMPARE_SEGMENT_ORDER: the SORT comparison LINK uses on the segment list (SORT_LIST_SEG)
; after LINK_COMBINED_SEGMENTS: carry set when segment SI sorts before DI (SORT reads only
; carry); ES left at SORT_LIST_SEG. Absolute segments (SD_ACBP align bits 0) come first, then
; by class (SD_CLASS): class FFFFh first; with overlays the OVYDATA_NAME and then
; OVERLAY_CLASS_NAME classes last; with DOSSEG (DOSSEG_ORDER) classes ending in CODE first
; (ENDCODE last of them), STACK last, other DGROUP segments after non-DGROUP ones, BEGDATA
; first and BSS last (two classes of one such kind are not ordered); otherwise by the number
; STORE_NAME_PAIR gave the class name. In one class: by the segment name's number, then the
; DOSSEG _TEXT segment (DOSSEG_TEXT_SEGMENT) first, then entry order (formerly COMPARE_BY_FRAME).
COMPARE_SEGMENT_ORDER:	push	bx	;@0663B
	push	ax	;@0663C
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0663D
	test	byte ptr es:[si+SD_ACBP], 0E0h	;@06641
	je	@@1	;@06646
	test	byte ptr es:[di+SD_ACBP], 0E0h	;@06648
	je	@@2	;@0664D
	mov	bx, word ptr es:[di+SD_CLASS]	;@0664F
	mov	ax, word ptr es:[si+SD_CLASS]	;@06653
	cmp	ax, bx	;@06657
	je	@@3	;@06659
	cmp	ax, 0FFFFh	;@0665B
	je	@@1	;@0665E
	cmp	bx, -1	;@06660
	je	@@2	;@06663
	cmp	byte ptr ds:[OVERLAYS_PRESENT], 0	;@06665
ifdef	IDE
	je	@@8	;+549C
else
	je	@@7	;@0666A
endif
	cmp	ax, word ptr ds:[OVERLAY_CLASS_NAME]	;@0666C
	je	@@2	;@06670
	cmp	bx, word ptr ds:[OVERLAY_CLASS_NAME]	;@06672
	je	@@1	;@06676
	cmp	ax, word ptr ds:[OVYDATA_NAME]	;@06678
	je	@@2	;@0667C
	cmp	bx, word ptr ds:[OVYDATA_NAME]	;@0667E
ifdef	IDE
	jne	@@8	;+54B4
else
	jne	@@7	;@06682
endif
@@1:	stc	;@06684
	jmp	short @@6	;@06685
@@2:	clc	;@06687
	jmp	short @@6	;@06688
@@3:	mov	ax, word ptr es:[si]	;@0668A
	cmp	ax, word ptr es:[di]	;@0668D
ifdef	IDE
	je	@@5	;+54C2
else
	je	@@4	;@06690
endif
	push	ax	;@06692
	mov	bx, word ptr es:[di]	;@06693
	push	bx	;@06696
	and	bx, 3	;@06697
	shl	bx, 1	;@0669A
	shl	bx, 1	;@0669C
	shl	bx, 1	;@0669E
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@066A0
	pop	bx	;@066A4
	mov	ax, word ptr es:[bx]	;@066A5
	pop	bx	;@066A8
	push	bx	;@066A9
	and	bx, 3	;@066AA
	shl	bx, 1	;@066AD
	shl	bx, 1	;@066AF
	shl	bx, 1	;@066B1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@066B3
	pop	bx	;@066B7
	cmp	word ptr es:[bx], ax	;@066B8
	jmp	short @@6	;@066BB
@@4:
ifndef	IDE
	cmp	byte ptr ds:[DOSSEG_ORDER], 1	;@066BD
	jne	@@5	;@066C2
	mov	ax, word ptr ds:[DOSSEG_TEXT_SEGMENT]	;@066C4
	cmp	si, ax	;@066C7
	je	@@1	;@066C9
	cmp	di, ax	;@066CB
	je	@@2	;@066CD
endif
@@5:	cmp	si, di	;@066CF
@@6:	lahf	;@066D1
	LOADTAB	es, <SORT_LIST_SEG>	;@066D2
	sahf	;@066D6
	pop	ax	;@066D7
	pop	bx	;@066D8
	ret	;@066D9
@@7:
ifndef	IDE
	cmp	byte ptr ds:[DOSSEG_ORDER], 1	;@066DA
	je	@@9	;@066DF
endif
@@8:	push	word ptr es:[si+SD_CLASS]	;@066E1
	mov	bx, word ptr es:[di+SD_CLASS]	;@066E5
	push	bx	;@066E9
	and	bx, 3	;@066EA
	shl	bx, 1	;@066ED
	shl	bx, 1	;@066EF
	shl	bx, 1	;@066F1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@066F3
	pop	bx	;@066F7
	mov	ax, word ptr es:[bx]	;@066F8
	pop	bx	;@066FB
	push	bx	;@066FC
	and	bx, 3	;@066FD
	shl	bx, 1	;@06700
	shl	bx, 1	;@06702
	shl	bx, 1	;@06704
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@06706
	pop	bx	;@0670A
	cmp	word ptr es:[bx], ax	;@0670B
	jmp	@@6	;@0670E
ifndef	IDE
@@9:	push	si	;@06710
	push	di	;@06711
	push	cx	;@06712
	push	si	;@06713
	push	di	;@06714
	mov	si, word ptr es:[si+SD_CLASS]	;@06715
	mov	di, word ptr es:[di+SD_CLASS]	;@06719
	push	si	;@0671D
	and	si, 3	;@0671E
	shl	si, 1	;@06721
	shl	si, 1	;@06723
	shl	si, 1	;@06725
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]	;@06727
	pop	si	;@0672B
	xor	cx, cx	;@0672C
	mov	al, byte ptr es:[si+NM_LENGTH]	;@0672E
	and	ax, 3Fh	;@06732
	cmp	ax, 4	;@06735
	jb	@@10	;@06738
	add	si, ax	;@0673A
	cmp	word ptr es:[si-1], 4F43h	;@0673C
	jne	@@10	;@06742
	cmp	word ptr es:[si+1], 4544h	;@06744
	jne	@@10	;@0674A
	inc	cl	;@0674C
@@10:	push	di	;@0674E
	and	di, 3	;@0674F
	shl	di, 1	;@06752
	shl	di, 1	;@06754
	shl	di, 1	;@06756
	mov	es, word ptr [di+NAME_POOL_SEGMENTS]	;@06758
	pop	di	;@0675C
	mov	al, byte ptr es:[di+NM_LENGTH]	;@0675D
	and	ax, 3Fh	;@06761
	cmp	ax, 4	;@06764
	jb	@@11	;@06767
	add	di, ax	;@06769
	cmp	word ptr es:[di-1], 4F43h	;@0676B
	jne	@@11	;@06771
	cmp	word ptr es:[di+1], 4544h	;@06773
	jne	@@11	;@06779
	inc	ch	;@0677B
@@11:	pop	di	;@0677D
	pop	si	;@0677E
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0677F
	cmp	ch, cl	;@06783
	je	@@12	;@06785
	jmp	@@27	;@06787
@@12:	and	cx, cx	;@0678A
	jne	@@19	;@0678C
	mov	ax, word ptr ds:[STACK_NAME]	;@0678E
	cmp	ax, word ptr es:[si+SD_CLASS]	;@06791
	jne	@@13	;@06795
	inc	cl	;@06797
@@13:	cmp	ax, word ptr es:[di+SD_CLASS]	;@06799
	jne	@@14	;@0679D
	inc	ch	;@0679F
@@14:	cmp	cl, ch	;@067A1
	je	@@15	;@067A3
	jmp	@@27	;@067A5
@@15:	and	cx, cx	;@067A8
	je	@@16	;@067AA
	jmp	@@28	;@067AC
@@16:	xor	cx, cx	;@067AF
	mov	ax, word ptr ds:[DGROUP_NAME]	;@067B1
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@067B4
	cmp	ax, word ptr es:[si]	;@067B8
	jne	@@17	;@067BB
	inc	cl	;@067BD
@@17:	cmp	ax, word ptr es:[di]	;@067BF
	jne	@@18	;@067C2
	inc	ch	;@067C4
@@18:	cmp	cl, ch	;@067C6
	jne	@@27	;@067C8
	and	cx, cx	;@067CA
	jne	@@22	;@067CC
	pop	cx	;@067CE
	pop	di	;@067CF
	pop	si	;@067D0
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@067D1
	jmp	@@8	;@067D5
@@19:	xor	cx, cx	;@067D8
	mov	ax, word ptr ds:[ENDCODE_NAME]	;@067DA
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@067DD
	cmp	ax, word ptr es:[si+SD_CLASS]	;@067E1
	jne	@@20	;@067E5
	inc	cl	;@067E7
@@20:	cmp	ax, word ptr es:[di+SD_CLASS]	;@067E9
	jne	@@21	;@067ED
	inc	ch	;@067EF
@@21:	cmp	cl, ch	;@067F1
	jne	@@27	;@067F3
	jmp	short @@28	;@067F5
@@22:	xor	cx, cx	;@067F7
	mov	ax, word ptr ds:[BEGDATA_NAME]	;@067F9
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@067FC
	cmp	ax, word ptr es:[si+SD_CLASS]	;@06800
	jne	@@23	;@06804
	inc	cl	;@06806
@@23:	cmp	ax, word ptr es:[di+SD_CLASS]	;@06808
	jne	@@24	;@0680C
	inc	ch	;@0680E
@@24:	cmp	ch, cl	;@06810
	jne	@@27	;@06812
	and	cx, cx	;@06814
	jne	@@28	;@06816
	xor	cx, cx	;@06818
	mov	ax, word ptr ds:[BSS_NAME]	;@0681A
	cmp	ax, word ptr es:[si+SD_CLASS]	;@0681D
	jne	@@25	;@06821
	inc	cl	;@06823
@@25:	cmp	ax, word ptr es:[di+SD_CLASS]	;@06825
	jne	@@26	;@06829
	inc	ch	;@0682B
@@26:	cmp	cl, ch	;@0682D
	jne	@@27	;@0682F
	and	cx, cx	;@06831
	jne	@@28	;@06833
	pop	cx	;@06835
	pop	di	;@06836
	pop	si	;@06837
	jmp	@@8	;@06838
	db	3Ah, 0CDh	;@0683B
@@27:	pop	cx	;@0683D
	pop	di	;@0683E
	pop	si	;@0683F
	jmp	@@6	;@06840
@@28:	xor	al, al	;@06843
	jmp	@@27	;@06845
endif
; ASSIGN_STUB_OFFSETS: BX = stub segment entry, DI = overlay segment entry (ES =
; SEGMENT_TABLE_SEG). Points the overlay segment at its stub (SG_STUB_SEGMENT), gives each of
; its publics a 5-byte stub entry (SY_STUB_OFFSET) from the stub's current length (SD_LENGTH,
; 20h for a new stub), moves them onto the stub's SG_PUBLICS chain, and stores the new length.
ASSIGN_STUB_OFFSETS:	push	ax	;@06847
	push	cx	;@06848
	push	si	;@06849
	mov	ax, word ptr es:[bx+SG_PUBLICS]	;@0684A
	mov	si, word ptr es:[di+SG_PUBLICS]	;@0684E
	mov	word ptr es:[di+SG_STUB_SEGMENT], bx	;@06852
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06856
	mov	cx, word ptr es:[bx+SD_LENGTH]	;@0685A
@@1:	cmp	si, -1	;@0685E
	je	@@2	;@06861
	push	si	;@06863
	and	si, 3	;@06864
	shl	si, 1	;@06867
	shl	si, 1	;@06869
	shl	si, 1	;@0686B
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@0686D
	pop	si	;@06871
	push	word ptr es:[si+SY_NEXT_IN_SEGMENT]	;@06872
	mov	word ptr es:[si+SY_STUB_OFFSET], cx	;@06876
	mov	word ptr es:[si+SY_NEXT_IN_SEGMENT], ax	;@0687A
	mov	ax, si	;@0687E
	add	cx, 5	;@06880
	pop	si	;@06883
	jmp	@@1	;@06884
@@2:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06886
	mov	word ptr es:[bx+SG_PUBLICS], ax	;@0688A
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0688E
	mov	word ptr es:[bx+SD_LENGTH], cx	;@06892
	pop	si	;@06896
	pop	cx	;@06897
	pop	ax	;@06898
	ret	;@06899
; MAKE_STUB_SEGMENTS: walk each combined-segment list (SG_NEXT_COMBINED, from
; LINK_COMBINED_SEGMENTS), giving every member the head's SG_GROUP_NAME and clearing the links to
; FFFFh. When the head is of overlay kind (SEGMENT_KIND 3 or 4) first make one stub segment
; entry for the list (ALLOC_SEGMENT_ENTRY: the head's name and module, class STUBSEG, ACBP 60h,
; length 20h), append it to the sort list (pool 7BAh), and give publics stub entries in it
; (ASSIGN_STUB_OFFSETS): the head's, and for kind 3 every member's too. Stub entries made here
; are not visited (MSS_TABLE_END).
MAKE_STUB_SEGMENTS:	push	bp	;@0689A
	mov	bp, sp	;@0689B
	lea	sp, [bp-6]	;@0689D
	push	si	;@068A0
	push	di	;@068A1
	xor	si, si	;@068A2
	mov	ax, word ptr ds:[SEGDEF_TABLE_END]	;@068A4
	mov	word ptr [bp+MSS_TABLE_END], ax	;@068A7
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@068AA
	jmp	short @@3	;@068AE
@@1:	jmp	@@7	;@068B0
@@2:	add	si, 0Ah	;@068B3
@@3:	cmp	si, word ptr [bp+MSS_TABLE_END]	;@068B6
	jae	@@1	;@068B9
	cmp	word ptr es:[si+SG_NEXT_COMBINED], -1	;@068BB
	je	@@2	;@068C0
	mov	dx, word ptr es:[si]	;@068C2
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@068C5
	call	SEGMENT_KIND	;@068C9
	mov	byte ptr [bp+MSS_KIND], al	;@068CC
	mov	di, si	;@068CF
	cmp	al, 3	;@068D1
	jl	@@5	;@068D3
	call	ALLOC_SEGMENT_ENTRY	;@068D5
	mov	byte ptr es:[di+SD_ACBP], 60h	;@068D8
	mov	cx, word ptr es:[si]	;@068DD
	mov	word ptr es:[di], cx	;@068E0
	mov	cx, word ptr es:[si+SD_MODULE]	;@068E3
	mov	word ptr es:[di+SD_MODULE], cx	;@068E7
	mov	cx, word ptr ds:[STUBSEG_NAME]	;@068EB
	mov	word ptr es:[di+SD_CLASS], cx	;@068EF
	mov	word ptr es:[di+SD_LENGTH], 20h	;@068F3
	mov	bx, di	;@068F9
	mov	di, 2	;@068FB
	push	di	;@068FE
	mov	di, SORT_LIST_END-2	;@068FF
	call	POOL_ALLOC	;@06902
	jae	@@4	;@06905
	call	TABLE_OVERFLOW	;@06907
@@4:	mov	word ptr es:[di], bx	;@0690A
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0690D
	mov	di, si	;@06911
	jmp	short @@6	;@06913
@@5:	mov	ax, 0FFFFh	;@06915
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06918
	xchg	word ptr es:[di+SG_NEXT_COMBINED], ax	;@0691C
	cmp	ax, 0FFFEh	;@06920
	JFAR	je, jne, @@2	;@06923
	xchg	ax, di	;@06925
	mov	word ptr es:[di], dx	;@06926
	cmp	byte ptr [bp+MSS_KIND], 3	;@06929
	jne	@@5	;@0692D
@@6:	call	ASSIGN_STUB_OFFSETS	;@0692F
	jmp	@@5	;@06932
@@7:	pop	di	;@06934
	pop	si	;@06935
	mov	sp, bp	;@06936
	pop	bp	;@06938
	ret	;@06939
; FIND_EARLIER_SEGMENT: BX = the first entry from BX up to SI that is a live, combinable
; segment (ACBP not FFh, combine bits not 0, not big) in the same group as SI (SG_GROUP_NAME,
; not FFFFh) or of the same name (AX = SI's SD_NAME) and class; BX >= SI when there is none.
; In that case, if SI has no group, a later combinable segment of the same name and class
; that has a group gives SI its group name.
FIND_EARLIER_SEGMENT:	push	cx	;@0693A
	push	dx	;@0693B
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0693C
	mov	cx, word ptr es:[si]	;@06940
	jmp	short @@2	;@06943
@@1:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06945
	add	bx, 0Ah	;@06949
@@2:	cmp	bx, si	;@0694C
	jae	@@6	;@0694E
	cmp	cx, word ptr es:[bx]	;@06950
	jne	@@3	;@06953
	cmp	cx, -1	;@06955
	jne	@@4	;@06958
@@3:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0695A
	cmp	ax, word ptr es:[bx]	;@0695E
	jne	@@1	;@06961
	mov	dx, word ptr es:[si+SD_CLASS]	;@06963
	cmp	dx, word ptr es:[bx+SD_CLASS]	;@06967
	jne	@@1	;@0696B
@@4:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0696D
	mov	dh, byte ptr es:[bx+SD_ACBP]	;@06971
	cmp	dh, 0FFh	;@06975
	je	@@1	;@06978
	test	dh, 1Ch	;@0697A
	je	@@1	;@0697D
	test	dh, 2	;@0697F
	jne	@@1	;@06982
@@5:	pop	dx	;@06984
	pop	cx	;@06985
	ret	;@06986
@@6:	cmp	cx, -1	;@06987
	jne	@@5	;@0698A
@@7:	add	bx, 0Ah	;@0698C
	cmp	bx, word ptr ds:[SEGDEF_TABLE_END]	;@0698F
	jae	@@5	;@06993
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06995
	cmp	cx, word ptr es:[bx]	;@06999
	je	@@7	;@0699C
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0699E
	cmp	ax, word ptr es:[bx]	;@069A2
	jne	@@7	;@069A5
	mov	dx, word ptr es:[si+SD_CLASS]	;@069A7
	cmp	dx, word ptr es:[bx+SD_CLASS]	;@069AB
	jne	@@7	;@069AF
	mov	dh, byte ptr es:[bx+SD_ACBP]	;@069B1
	cmp	dh, 0FFh	;@069B5
	je	@@7	;@069B8
	test	dh, 1Ch	;@069BA
	je	@@7	;@069BD
	test	dh, 2	;@069BF
	jne	@@7	;@069C2
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@069C4
	mov	cx, word ptr es:[bx]	;@069C8
	mov	word ptr es:[si], cx	;@069CB
	jmp	@@5	;@069CE
; LINK_COMBINED_SEGMENTS: (a phase of LINK) drop the segments of library modules not linked
; (MD_LINK_ORDER 1: SD_ACBP = FFh; dropped segments are skipped); start every other segment's
; SG_NEXT_COMBINED list (FFFEh ends it) and link each combinable segment (combine bits not 0,
; not big) after the earlier segment FIND_EARLIER_SEGMENT finds (same name and class, or same
; group); an earlier segment without a group takes this one's. When both have groups and
; they differ, warning M_SEGMENT_IN_TWO_GROUPS (still linked). Ends with MAKE_STUB_SEGMENTS (formerly SEGMENT_IN_TWO_GROUPS).
LINK_COMBINED_SEGMENTS:	push	bp	;@069D0
	mov	bp, sp	;@069D1
	push	si	;@069D3
	push	di	;@069D4
	xor	si, si	;@069D5
	jmp	short @@3	;@069D7
@@1:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@069D9
	mov	byte ptr es:[si+SD_ACBP], 0FFh	;@069DD
@@2:	add	si, 0Ah	;@069E2
@@3:	cmp	si, word ptr ds:[SEGDEF_TABLE_END]	;@069E5
	JFAR	jae, jb, @@5	;@069E9
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@069EB
	mov	dl, byte ptr es:[si+SD_ACBP]	;@069EF
	cmp	dl, 0FFh	;@069F3
	je	@@2	;@069F6
	mov	bx, word ptr es:[si+SD_MODULE]	;@069F8
	push	bx	;@069FC
	and	bx, 3	;@069FD
	shl	bx, 1	;@06A00
	shl	bx, 1	;@06A02
	shl	bx, 1	;@06A04
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@06A06
	pop	bx	;@06A0A
	mov	ax, word ptr es:[bx+MD_LINK_ORDER]	;@06A0B
	cmp	ax, 1	;@06A0F
	je	@@1	;@06A12
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06A14
	mov	word ptr es:[si+SG_NEXT_COMBINED], 0FFFEh	;@06A18
	test	dl, 1Ch	;@06A1E
	je	@@2	;@06A21
	test	dl, 2	;@06A23
	jne	@@2	;@06A26
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06A28
	mov	ax, word ptr es:[si]	;@06A2C
	xor	bx, bx	;@06A2F
	call	FIND_EARLIER_SEGMENT	;@06A31
	cmp	bx, si	;@06A34
	jae	@@2	;@06A36
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06A38
	mov	ax, word ptr es:[si]	;@06A3C
	cmp	ax, 0FFFFh	;@06A3F
	je	@@4	;@06A42
	cmp	word ptr es:[bx], ax	;@06A44
	je	@@4	;@06A47
	cmp	word ptr es:[bx], -1	;@06A49
	jne	@@6	;@06A4D
	mov	word ptr es:[bx], ax	;@06A4F
@@4:	mov	ax, si	;@06A52
	xchg	word ptr es:[bx+SG_NEXT_COMBINED], ax	;@06A54
	mov	word ptr es:[si+SG_NEXT_COMBINED], ax	;@06A58
ifdef	TLINKX
	jmp	@@2	;=0688C
else
	JMPN	@@2	;@06A5C
endif
@@5:	call	MAKE_STUB_SEGMENTS	;@06A5E
	pop	di	;@06A61
	pop	si	;@06A62
	mov	sp, bp	;@06A63
	pop	bp	;@06A65
	ret	;@06A66
@@6:	push	bx	;@06A67
	push	si	;@06A68
	push	di	;@06A69
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06A6A
	push	word ptr es:[si]	;@06A6E
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06A71
	push	word ptr es:[bx]	;@06A75
	mov	di, MESSAGE_NAME_2	;@06A78
	mov	si, ax	;@06A7B
	call COPY_NAME	;@06A7D
	push	ds	;@06A80
	mov	ax, MESSAGE_NAME_2	;@06A81
	push	ax	;@06A84
	push	cs	;@06A85
	mov	ax, offset BUILTIN_NAMES+12h	;@06A86
	push	ax	;@06A89
	OUTCALL	STRING_APPEND	;@06A8A
	mov	di, MESSAGE_NAME_1	;@06A8F
	pop	si	;@06A92
	call COPY_NAME	;@06A93
	push	ds	;@06A96
	mov	ax, MESSAGE_NAME_2	;@06A97
	push	ax	;@06A9A
	push	ds	;@06A9B
	mov	ax, MESSAGE_NAME_1	;@06A9C
	push	ax	;@06A9F
	OUTCALL	STRING_APPEND	;@06AA0
	pop	si	;@06AA5
	mov	di, MESSAGE_NAME_1	;@06AA6
	call COPY_NAME	;@06AA9
	push	ds	;@06AAC
	mov	ax, MESSAGE_NAME_2	;@06AAD
	push	ax	;@06AB0
	push	ds	;@06AB1
	mov	ax, MESSAGE_NAME_1	;@06AB2
	push	ax	;@06AB5
	mov	cx, 8	;@06AB6
	push	cx	;@06AB9
	mov	ax, M_SEGMENT_IN_TWO_GROUPS	;@06ABA
	push	ax	;@06ABD
	call WARNING	;@06ABE
	pop	di	;@06AC1
	pop	si	;@06AC2
	pop	bx	;@06AC3
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06AC4
ifdef	TLINKX
	jmp	@@4	;=068F8
else
	JMPN	@@4	;@06AC8
endif
; CHECK_SEGMENT_SIZE: (a phase of LINK) walk the sorted segment list and form the combined
; segments: each segment's SG_LEADER is itself, or the first of a run of non-absolute, non-
; private segments with the same name; public parts are aligned and added to the run's end,
; a common part (combine 18h or 1Ch) leaves the largest SD_LENGTH in the leader. Records the
; first stack-kind segment (STACK_SEGMENT) and the run's end at the last one (STACK_END_LOW/
; HIGH); with /P keeps each leader's combined size in the pack size table (pool 7EAh). A run
; that grows past 64K (not with USE32_PROCESSING) is error M_SEGMENT_OVER_64K, LINK_ERROR_FLAGS 4.
CHECK_SEGMENT_SIZE:	push	bp	;@06ACA
	mov	bp, sp	;@06ACB
	sub	sp, 0Ch	;@06ACD
	push	dx	;@06AD0
	push	si	;@06AD1
	push	di	;@06AD2
	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@06AD3
	jne	@@1	;@06AD8
	mov	di, PACK_SIZE_TABLE_END-2	;@06ADA
	call	NEW_POOL	;@06ADD
@@1:	xor	di, di	;@06AE0
	mov	cx, di	;@06AE2
	mov	bx, 0FFFFh	;@06AE4
@@2:	cmp	di, word ptr ds:[SORT_LIST_END]	;@06AE7
	jb	@@3	;@06AEB
	jmp	@@20	;@06AED
@@3:	mov	word ptr [bp+CSS_SORT_INDEX], di	;@06AF0
	LOADTAB	es, <SORT_LIST_SEG>	;@06AF3
	mov	si, word ptr es:[di]	;@06AF7
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06AFA
	call	SEGMENT_KIND	;@06AFE
	mov	byte ptr [bp+CSS_KIND], al	;@06B01
	cmp	al, 0FFh	;@06B04
	jne	@@4	;@06B06
	cmp	word ptr ds:[STACK_SEGMENT], -1	;@06B08
	jne	@@4	;@06B0D
	mov	word ptr ds:[STACK_SEGMENT], si	;@06B0F
@@4:	mov	al, byte ptr es:[si+SD_ACBP]	;@06B13
	cmp	al, 0FFh	;@06B17
	jne	@@5	;@06B19
	jmp	@@18	;@06B1B
@@5:	test	al, 0E0h	;@06B1E
	je	@@6	;@06B20
	and	al, 1Ch	;@06B22
	je	@@6	;@06B24
	cmp	bx, word ptr es:[si]	;@06B26
	je	@@9	;@06B29
	mov	bx, word ptr es:[si]	;@06B2B
	mov	cx, si	;@06B2E
@@6:	mov	ax, word ptr es:[si+SD_LENGTH]	;@06B30
	mov	word ptr [bp+CSS_END_LOW], ax	;@06B34
	mov	al, byte ptr es:[si+SD_LENGTH_HI]	;@06B37
	mov	ah, 0	;@06B3B
	mov	word ptr [bp+CSS_END_HIGH], ax	;@06B3D
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06B40
	mov	word ptr es:[si+SG_LEADER], si	;@06B44
	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@06B48
	jne	@@8	;@06B4D
	mov	di, 6	;@06B4F
	push	di	;@06B52
	mov	di, PACK_SIZE_TABLE_END-2	;@06B53
	call	POOL_ALLOC	;@06B56
	jae	@@7	;@06B59
	call	TABLE_OVERFLOW	;@06B5B
@@7:	mov	word ptr es:[di], si	;@06B5E
	mov	ax, word ptr [bp+CSS_END_HIGH]	;@06B61
	mov	word ptr es:[di+PK_SIZE_HI], ax	;@06B64
	mov	ax, word ptr [bp+CSS_END_LOW]	;@06B68
	mov	word ptr es:[di+PK_SIZE], ax	;@06B6B
	mov	word ptr [bp+CSS_PACK_RECORD], di	;@06B6F
@@8:	jmp	@@18	;@06B72
@@9:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06B75
	mov	word ptr es:[si+SG_LEADER], cx	;@06B79
	cmp	al, 18h	;@06B7D
	jb	@@11	;@06B7F
	mov	di, cx	;@06B81
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06B83
	mov	ax, word ptr es:[si+SD_LENGTH]	;@06B87
	cmp	ax, word ptr es:[di+SD_LENGTH]	;@06B8B
	jbe	@@10	;@06B8F
	xchg	word ptr es:[di+SD_LENGTH], ax	;@06B91
	xchg	word ptr es:[si+SD_LENGTH], ax	;@06B95
@@10:	jmp	short @@18	;@06B99
@@11:	mov	dx, word ptr [bp+CSS_END_HIGH]	;@06B9B
	mov	ax, word ptr [bp+CSS_END_LOW]	;@06B9E
	push	cx	;@06BA1
	push	bx	;@06BA2
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06BA3
	mov	cl, byte ptr es:[si+SD_ACBP]	;@06BA7
	and	cl, 0E0h	;@06BAB
	cmp	cl, 40h	;@06BAE
	jb	@@16	;@06BB1
	je	@@14	;@06BB3
	cmp	cl, 80h	;@06BB5
	je	@@12	;@06BB8
	ja	@@13	;@06BBA
	mov	bx, 0Fh	;@06BBC
	jmp	short @@15	;@06BBF
@@12:	mov	bx, 0FFh	;@06BC1
	jmp	short @@15	;@06BC4
@@13:	mov	bx, 3	;@06BC6
	jmp	short @@15	;@06BC9
@@14:	mov	bx, 1	;@06BCB
@@15:	add	ax, bx	;@06BCE
	adc	dx, 0	;@06BD0
	and	bx, ax	;@06BD3
	xor	ax, bx	;@06BD5
@@16:	pop	bx	;@06BD7
	add	ax, word ptr es:[si+SD_LENGTH]	;@06BD8
	adc	dl, byte ptr es:[si+SD_LENGTH_HI]	;@06BDC
	mov	word ptr [bp+CSS_END_LOW], ax	;@06BE0
	mov	word ptr [bp+CSS_END_HIGH], dx	;@06BE3
	pop	cx	;@06BE6
	or	dx, dx	;@06BE7
	je	@@17	;@06BE9
	or	ax, ax	;@06BEB
	je	@@17	;@06BED
ifdef	IDE
	jmp	short @@21	;+59D3
else
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@06BEF
	je	@@21	;@06BF4
endif
@@17:	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@06BF6
	jne	@@18	;@06BFB
	mov	di, word ptr [bp+CSS_PACK_RECORD]	;@06BFD
	LOADTAB	es, <PACK_SIZE_TABLE_SEG>	;@06C00
	mov	word ptr es:[di+PK_SIZE_HI], dx	;@06C04
	mov	word ptr es:[di+PK_SIZE], ax	;@06C08
@@18:	cmp	byte ptr [bp+CSS_KIND], 0FFh	;@06C0C
	jne	@@19	;@06C10
	mov	ax, word ptr [bp+CSS_END_LOW]	;@06C12
	mov	word ptr ds:[STACK_END_LOW], ax	;@06C15
	mov	ax, word ptr [bp+CSS_END_HIGH]	;@06C18
	mov	word ptr ds:[STACK_END_HIGH], ax	;@06C1B
@@19:	mov	di, word ptr [bp+CSS_SORT_INDEX]	;@06C1E
	add	di, 2	;@06C21
	jmp	@@2	;@06C24
@@20:	pop	di	;@06C27
	pop	si	;@06C28
	pop	dx	;@06C29
	mov	sp, bp	;@06C2A
	pop	bp	;@06C2C
	ret	;@06C2D
@@21:	cmp	word ptr ds:[SEGMENT_OVER_64K_REPORTED], -1	;@06C2E
	jne	@@18	;@06C33
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06C35
	push	ax	;@06C39
	push	bx	;@06C3A
	push	cx	;@06C3B
	push	dx	;@06C3C
	push	si	;@06C3D
	push	di	;@06C3E
	mov	si, word ptr es:[si]	;@06C3F
	mov	di, MESSAGE_NAME_1	;@06C42
	call COPY_NAME	;@06C45
	push	ds	;@06C48
	mov	bx, MESSAGE_NAME_1	;@06C49
	push	bx	;@06C4C
	mov	cx, 4	;@06C4D
	push	cx	;@06C50
	mov	ax, M_SEGMENT_OVER_64K	;@06C51
	push	ax	;@06C54
	call ERROR	;@06C55
	or	byte ptr ds:[LINK_ERROR_FLAGS], 4	;@06C58
	pop	di	;@06C5D
	pop	si	;@06C5E
	pop	dx	;@06C5F
	pop	cx	;@06C60
	pop	bx	;@06C61
	pop	ax	;@06C62
	jmp	@@18	;@06C63
; APPLY_DEF_STACKSIZE: give the program's stack segment the .DEF file's STACKSIZE: walking the
; segment table from its end, the last segment of stack kind gets it, and the stack segments
; just before it get length 0 (the walk stops at the next other segment; entry 0 is never examined).
APPLY_DEF_STACKSIZE:	push	ax	;@06C65
	push	bx	;@06C66
	push	cx	;@06C67
	push	si	;@06C68
	call GET_HEAP_STACK_SIZE	;@06C69
	cmp	bx, 0	;@06C6C
	je	@@5	;@06C6F
	mov	si, word ptr ds:[SEGDEF_TABLE_END]	;@06C71
	or	si, si	;@06C75
	je	@@5	;@06C77
	mov	cx, 0FFFFh	;@06C79
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06C7C
	jmp	short @@4	;@06C80
@@1:	call	SEGMENT_KIND	;@06C82
	cmp	al, 0FFh	;@06C85
	je	@@2	;@06C87
	cmp	cx, -1	;@06C89
	jne	@@5	;@06C8C
	jmp	short @@4	;@06C8E
@@2:	cmp	cx, -1	;@06C90
	jne	@@3	;@06C93
	mov	cx, si	;@06C95
	mov	byte ptr es:[si+SD_LENGTH_HI], 0	;@06C97
	mov	word ptr es:[si+SD_LENGTH], bx	;@06C9C
	jmp	short @@4	;@06CA0
@@3:	mov	byte ptr es:[si+SD_LENGTH_HI], 0	;@06CA2
	mov	word ptr es:[si+SD_LENGTH], 0	;@06CA7
@@4:	sub	si, 0Ah	;@06CAD
	jne	@@1	;@06CB0
@@5:	pop	si	;@06CB2
	pop	cx	;@06CB3
	pop	bx	;@06CB4
	pop	ax	;@06CB5
	ret	;@06CB6
; ADD_PAIR_IF_NEW: add the pair (group name at ES:DI, SI) to the pair table (PAIR_TABLE_SEG,
; pool 7B2h) unless the name is FFFFh or already there. ES:DI is a segment entry (its
; SG_GROUP_NAME), SI its offset in the sort list.
ADD_PAIR_IF_NEW:	push	cx	;@06CB7
	push	bx	;@06CB8
	mov	cx, word ptr es:[di]	;@06CB9
	cmp	cx, -1	;@06CBC
	je	@@4	;@06CBF
	xor	bx, bx	;@06CC1
@@1:	cmp	bx, word ptr ds:[PAIR_TABLE_END]	;@06CC3
	jae	@@2	;@06CC7
	LOADTAB	es, <PAIR_TABLE_SEG>	;@06CC9
	cmp	word ptr es:[bx], cx	;@06CCD
	je	@@4	;@06CD0
	add	bx, 4	;@06CD2
	jmp	@@1	;@06CD5
@@2:	mov	di, 4	;@06CD7
	push	di	;@06CDA
	mov	di, PAIR_TABLE_END-2	;@06CDB
	call	POOL_ALLOC	;@06CDE
	jae	@@3	;@06CE1
	call	TABLE_OVERFLOW	;@06CE3
@@3:	mov	word ptr es:[bx], cx	;@06CE6
	mov	word ptr es:[bx+PR_VALUE], si	;@06CE9
@@4:	pop	bx	;@06CED
	pop	cx	;@06CEE
	ret	;@06CEF
; FIND_PAIR_VALUE: the word stored with name [bp+FPV_NAME] in the table at 7B6h; a name that is not
; there is internal error 3.
FIND_PAIR_VALUE:	push	bp	;@06CF0
	mov	bp, sp	;@06CF1
	xor	di, di	;@06CF3
@@1:	cmp	di, word ptr ds:[PAIR_TABLE_END]	;@06CF5
	jae	@@2	;@06CF9
	LOADTAB	es, <PAIR_TABLE_SEG>	;@06CFB
	mov	ax, word ptr [bp+FPV_NAME]	;@06CFF
	cmp	word ptr es:[di], ax	;@06D02
	je	@@3	;@06D05
	add	di, 4	;@06D07
	jmp	@@1	;@06D0A
@@2:	mov	ax, 3	;@06D0C
	call	INTERNAL_ERROR	;@06D0F
@@3:	mov	ax, word ptr es:[di+PR_VALUE]	;@06D12
	mov	sp, bp	;@06D16
	pop	bp	;@06D18
	ret	2	;@06D19
; ADD_ALL_PAIRS: ADD_PAIR_IF_NEW for every entry of the segment list (7BEh), from the end.
ADD_ALL_PAIRS:	mov	si, word ptr ds:[SORT_LIST_END]	;@06D1C
	jmp	short @@2	;@06D20
@@1:	LOADTAB	es, <SORT_LIST_SEG>	;@06D22
	mov	di, word ptr es:[si]	;@06D26
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06D29
	call	ADD_PAIR_IF_NEW	;@06D2D
@@2:	sub	si, 2	;@06D30
	jae	@@1	;@06D33
	ret	;@06D35
; ALLOC_GROUP_ENTRY: ES:DI = a new cleared 14h-byte frame entry (pool 79Ah, GROUP_TABLE_SEG)
; with GE_FIRST_SEGMENT = SI and GE_NUMBER = the next output segment number (NE_SEGMENT_COUNT
; is counted up).
ALLOC_GROUP_ENTRY:	push	ax	;@06D36
	push	cx	;@06D37
	mov	cx, 14h	;@06D38
	mov	di, cx	;@06D3B
	push	di	;@06D3D
	mov	di, GROUP_TABLE_END-2	;@06D3E
	call	POOL_ALLOC	;@06D41
	jae	@@1	;@06D44
	call	TABLE_OVERFLOW	;@06D46
@@1:	push	di	;@06D49
	mov	al, 0	;@06D4A
	cld	;@06D4C
	rep stosb	;@06D4D
	pop	di	;@06D4F
	mov	word ptr es:[di+GE_FIRST_SEGMENT], si	;@06D50
	mov	ax, word ptr ds:[NE_SEGMENT_COUNT]	;@06D54
	inc	ax	;@06D57
	mov	word ptr ds:[NE_SEGMENT_COUNT], ax	;@06D58
	mov	word ptr es:[di+GE_NUMBER], ax	;@06D5B
	pop	cx	;@06D5F
	pop	ax	;@06D60
	ret	;@06D61
; FITS_PACKED_FRAME: for /P: can code segment SI join a packed frame of size AX? Finds SI's
; record in the pack size table (PACK_SIZE_TABLE_SEG; missing is internal error 4). Carry
; set when it cannot: its size is 64K or more (PK_SIZE_HI), or AX + PK_SIZE overflows or is
; above PACK_CODE_LIMIT (when nonzero); otherwise carry clear, AX = the new frame size (formerly FIND_ENTRY_7EE).
FITS_PACKED_FRAME:	push	di	;@06D62
	xor	di, di	;@06D63
	LOADTAB	es, <PACK_SIZE_TABLE_SEG>	;@06D65
	jmp	short @@2	;@06D69
@@1:	cmp	si, word ptr es:[di]	;@06D6B
	je	@@4	;@06D6E
	add	di, 6	;@06D70
@@2:	cmp	di, word ptr ds:[PACK_SIZE_TABLE_END]	;@06D73
	jb	@@1	;@06D77
	mov	ax, 4	;@06D79
	call	INTERNAL_ERROR	;@06D7C
@@3:	jmp	short @@5	;@06D7F
@@4:	cmp	word ptr es:[di+PK_SIZE_HI], 0	;@06D81
	jne	@@3	;@06D86
	cmp	word ptr ds:[PACK_CODE_LIMIT], 0	;@06D88
	je	@@7	;@06D8D
	add	ax, word ptr es:[di+PK_SIZE]	;@06D8F
	jb	@@5	;@06D93
	cmp	ax, word ptr ds:[PACK_CODE_LIMIT]	;@06D95
	jbe	@@6	;@06D99
@@5:	stc	;@06D9B
	jmp	short @@8	;@06D9C
@@6:	clc	;@06D9E
	jmp	short @@8	;@06D9F
@@7:	add	ax, word ptr es:[di+PK_SIZE]	;@06DA1
	jb	@@8	;@06DA5
@@8:	pop	di	;@06DA7
	ret	;@06DA8
; ASSIGN_FRAMES: (a phase of LINK) walk the sorted segment list and put each non-absolute
; segment in a frame entry (ALLOC_GROUP_ENTRY, GROUP_TABLE_SEG) at an offset in it (SG_FRAME,
; SG_OFFSET), keeping each frame's strictest alignment, size, kind and relocation count (from
; SG_FIXUP_COUNT). The segments from a group's first to its last in the list (pair table,
; ADD_ALL_PAIRS) share its frame, whose entry the group name's word +0 then holds; a segment
; of another group inside that range is put there too (warning M_GROUPS_OVERLAP, new exe or
; overlays only). Another segment joins the previous segment's frame when that one has the
; same name and class and is combinable, or with /P, when both are ungrouped code and
; FITS_PACKED_FRAME allows; otherwise a new frame (a new-exe output reuses an empty last
; frame). Parts of a common segment share the leader's offset. In an old exe a data, stack
; or ghost segment that leads its combined segment but is not first in its frame also gets a
; kind FEh frame holding its offset (see SPLIT_FRAME_BASES). Records EDATA_SEGMENT and
; END_SEGMENT (DOSSEG), FIRST_OVERLAY_SEGMENT (the first overlay frame) and, if still unset,
; STACK_SEGMENT. A frame over 64K once a group has been seen is error M_GROUP_OVER_64K, given
; once (LINK_ERROR_FLAGS 4) (formerly CHECK_GROUPS).
ASSIGN_FRAMES:	push	bp	;@06DA9
	mov	bp, sp	;@06DAA
	sub	sp, 1Ah	;@06DAC
	push	si	;@06DAF
	push	di	;@06DB0
	call	ADD_ALL_PAIRS	;@06DB1
	mov	ax, 0FFFFh	;@06DB4
	mov	word ptr [bp+CG_PACK_SEGMENT], ax	;@06DB7
	mov	word ptr [bp+CG_GROUP_LAST], ax	;@06DBA
	mov	word ptr [bp+CG_CURRENT_GROUP], ax	;@06DBD
	mov	word ptr [bp+CG_LAST_FRAME], ax	;@06DC0
	xor	si, si	;@06DC3
	jmp	short @@3	;@06DC5
@@1:	jmp	@@39	;@06DC7
@@2:	mov	si, word ptr [bp+CG_SORT_INDEX]	;@06DCA
	add	si, 2	;@06DCD
@@3:	cmp	si, word ptr ds:[SORT_LIST_END]	;@06DD0
	jae	@@1	;@06DD4
	mov	word ptr [bp+CG_SORT_INDEX], si	;@06DD6
	LOADTAB	es, <SORT_LIST_SEG>	;@06DD9
	mov	si, word ptr es:[si]	;@06DDD
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06DE0
ifndef	IDE
	cmp	byte ptr ds:[DOSSEG_ORDER], 1	;@06DE4
	jne	@@5	;@06DE9
	mov	cx, word ptr es:[si]	;@06DEB
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06DEE
	mov	dx, word ptr es:[si+SD_CLASS]	;@06DF2
	cmp	word ptr ds:[EDATA_SEGMENT], -1	;@06DF6
	jne	@@4	;@06DFB
	cmp	cx, word ptr ds:[DGROUP_NAME]	;@06DFD
	jne	@@4	;@06E01
	cmp	dx, word ptr ds:[BSS_NAME]	;@06E03
	jne	@@4	;@06E07
	mov	word ptr ds:[EDATA_SEGMENT], si	;@06E09
	jmp	short @@5	;@06E0D
@@4:	cmp	word ptr ds:[END_SEGMENT], -1	;@06E0F
	jne	@@5	;@06E14
	cmp	cx, word ptr ds:[DGROUP_NAME]	;@06E16
	jne	@@5	;@06E1A
	cmp	dx, word ptr ds:[STACK_NAME]	;@06E1C
	jne	@@5	;@06E20
	mov	word ptr ds:[END_SEGMENT], si	;@06E22
endif
@@5:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06E26
	call	SEGMENT_KIND	;@06E2A
	mov	byte ptr [bp+CG_KIND], al	;@06E2D
	mov	dl, byte ptr es:[si+SD_ACBP]	;@06E30
	mov	byte ptr [bp+CG_ACBP], dl	;@06E34
	test	dl, 0E0h	;@06E37
	je	@@2	;@06E3A
	mov	ax, word ptr es:[si+SD_LENGTH]	;@06E3C
	mov	word ptr [bp+CG_LENGTH_LOW], ax	;@06E40
	mov	al, byte ptr es:[si+SD_LENGTH_HI]	;@06E43
	mov	ah, 0	;@06E47
	mov	word ptr [bp+CG_LENGTH_HIGH], ax	;@06E49
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06E4C
	xor	ax, ax	;@06E50
	xchg	word ptr es:[si+SG_FIXUP_COUNT], ax	;@06E52
	mov	word ptr [bp+CG_RELOC_COUNT], ax	;@06E56
	mov	bx, word ptr es:[si+SG_LEADER]	;@06E59
	mov	di, 0FFFFh	;@06E5D
	xchg	word ptr es:[si], di	;@06E60
	mov	word ptr [bp+CG_GROUP_NAME], di	;@06E63
	cmp	di, -1	;@06E66
	jne	@@6	;@06E69
	cmp	word ptr [bp+CG_GROUP_LAST], -1	;@06E6B
	jne	@@8	;@06E6F
	jmp	@@12	;@06E71
@@6:	cmp	word ptr [bp+CG_GROUP_LAST], -1	;@06E74
	jne	@@8	;@06E78
	push	di	;@06E7A
	push	di	;@06E7B
	call	FIND_PAIR_VALUE	;@06E7C
	pop	di	;@06E7F
	mov	word ptr [bp+CG_GROUP_LAST], ax	;@06E80
	mov	word ptr [bp+CG_CURRENT_GROUP], di	;@06E83
	cmp	word ptr [bp+CG_SORT_INDEX], ax	;@06E86
	je	@@7	;@06E89
	jmp	@@16	;@06E8B
@@7:	mov	word ptr [bp+CG_GROUP_LAST], 0FFFFh	;@06E8E
	jmp	@@16	;@06E93
@@8:	mov	ax, word ptr [bp+CG_SORT_INDEX]	;@06E96
	cmp	ax, word ptr [bp+CG_GROUP_LAST]	;@06E99
	je	@@11	;@06E9C
	mov	cx, word ptr [bp+CG_GROUP_NAME]	;@06E9E
	cmp	cx, -1	;@06EA1
	je	@@9	;@06EA4
	cmp	cx, word ptr [bp+CG_CURRENT_GROUP]	;@06EA6
	je	@@9	;@06EA9
	mov	al, byte ptr ds:[NEW_EXE_OUTPUT]	;@06EAB
	or	al, byte ptr ds:[OVERLAYS_PRESENT]	;@06EAE
	je	@@9	;@06EB2
	push	si	;@06EB4
	mov	si, word ptr [bp+CG_CURRENT_GROUP]	;@06EB5
	mov	di, MESSAGE_NAME_1	;@06EB8
	call COPY_NAME	;@06EBB
	mov	si, word ptr [bp+CG_GROUP_NAME]	;@06EBE
	mov	di, MESSAGE_NAME_2	;@06EC1
	call COPY_NAME	;@06EC4
	push	ds	;@06EC7
	mov	ax, MESSAGE_NAME_2	;@06EC8
	push	ax	;@06ECB
	push	ds	;@06ECC
	mov	ax, MESSAGE_NAME_1	;@06ECD
	push	ax	;@06ED0
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@06ED1
	mov	cx, 8	;@06ED7
	push	cx	;@06EDA
	mov	ax, M_GROUPS_OVERLAP	;@06EDB
	push	ax	;@06EDE
	call WARNING	;@06EDF
	pop	si	;@06EE2
@@9:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06EE3
	mov	ax, word ptr [bp+CG_CURRENT_GROUP]	;@06EE7
	mov	word ptr es:[si], ax	;@06EEA
@@10:	mov	di, word ptr [bp+CG_CURRENT_GROUP]	;@06EED
	push	di	;@06EF0
	and	di, 3	;@06EF1
	shl	di, 1	;@06EF4
	shl	di, 1	;@06EF6
	shl	di, 1	;@06EF8
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>	;@06EFA
	pop	di	;@06EFE
	mov	di, word ptr es:[di]	;@06EFF
	jmp	@@23	;@06F02
@@11:	mov	word ptr [bp+CG_GROUP_LAST], 0FFFFh	;@06F05
	jmp	@@10	;@06F0A
@@12:	test	dl, 1Ch	;@06F0C
	jne	@@13	;@06F0F
	jmp	@@18	;@06F11
@@13:	test	dl, 2	;@06F14
	je	@@14	;@06F17
	jmp	@@18	;@06F19
@@14:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06F1C
	mov	ax, word ptr es:[si]	;@06F20
	mov	bx, word ptr [bp+CG_SORT_INDEX]	;@06F23
	sub	bx, 2	;@06F26
	jl	@@16	;@06F29
	LOADTAB	es, <SORT_LIST_SEG>	;@06F2B
	mov	bx, word ptr es:[bx]	;@06F2F
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06F32
	cmp	ax, word ptr es:[bx]	;@06F36
	jne	@@16	;@06F39
	mov	ax, word ptr es:[bx+SD_CLASS]	;@06F3B
	cmp	ax, word ptr es:[si+SD_CLASS]	;@06F3F
	jne	@@16	;@06F43
	mov	dh, byte ptr es:[bx+SD_ACBP]	;@06F45
	test	dh, 1Ch	;@06F49
	je	@@16	;@06F4C
	test	dh, 2	;@06F4E
	jne	@@16	;@06F51
@@15:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06F53
	mov	di, word ptr es:[bx]	;@06F57
	jmp	@@23	;@06F5A
@@16:	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@06F5D
	jne	@@18	;@06F62
	cmp	byte ptr [bp+CG_KIND], 1	;@06F64
	jne	@@18	;@06F68
	cmp	word ptr [bp+CG_GROUP_NAME], -1	;@06F6A
	jne	@@18	;@06F6E
	cmp	word ptr [bp+CG_PACK_SEGMENT], -1	;@06F70
	je	@@18	;@06F74
	mov	ax, word ptr [bp+CG_PACK_SIZE]	;@06F76
	call	FITS_PACKED_FRAME	;@06F79
	jb	@@18	;@06F7C
	mov	bx, word ptr [bp+CG_PACK_SEGMENT]	;@06F7E
	jmp	@@15	;@06F81
@@17:	mov	di, word ptr [bp+CG_LAST_FRAME]	;@06F83
	cmp	di, -1	;@06F86
	je	@@19	;@06F89
	LOADTAB	es, <GROUP_TABLE_SEG>	;@06F8B
	cmp	word ptr es:[di+GE_SIZE], 0	;@06F8F
	jne	@@19	;@06F94
	cmp	word ptr es:[di+GE_SIZE_HI], 0	;@06F96
	jne	@@19	;@06F9B
	mov	word ptr es:[di+GE_FIRST_SEGMENT], si	;@06F9D
	jmp	short @@20	;@06FA1
@@18:	and	dl, 0E0h	;@06FA3
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@06FA6
	jne	@@17	;@06FAB
@@19:	call	ALLOC_GROUP_ENTRY	;@06FAD
	mov	word ptr [bp+CG_LAST_FRAME], di	;@06FB0
@@20:	mov	byte ptr es:[di], dl	;@06FB3
	mov	ax, word ptr [bp+CG_RELOC_COUNT]	;@06FB6
	mov	word ptr es:[di+GE_RELOC_COUNT], ax	;@06FB9
	mov	ax, word ptr [bp+CG_LENGTH_LOW]	;@06FBD
	mov	cx, word ptr [bp+CG_LENGTH_HIGH]	;@06FC0
	mov	word ptr es:[di+GE_SIZE], ax	;@06FC3
	mov	word ptr es:[di+GE_SIZE_HI], cx	;@06FC7
	mov	al, byte ptr [bp+CG_KIND]	;@06FCB
	mov	byte ptr es:[di+GE_KIND], al	;@06FCE
	cmp	al, 3	;@06FD2
	jl	@@21	;@06FD4
	cmp	word ptr ds:[FIRST_OVERLAY_SEGMENT], -1	;@06FD6
	jne	@@21	;@06FDB
	mov	word ptr ds:[FIRST_OVERLAY_SEGMENT], di	;@06FDD
@@21:	mov	bx, word ptr [bp+CG_GROUP_NAME]	;@06FE1
	mov	word ptr es:[di+GE_GROUP_NAME], bx	;@06FE4
	cmp	bx, -1	;@06FE8
	je	@@22	;@06FEB
	push	bx	;@06FED
	and	bx, 3	;@06FEE
	shl	bx, 1	;@06FF1
	shl	bx, 1	;@06FF3
	shl	bx, 1	;@06FF5
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@06FF7
	pop	bx	;@06FFB
	mov	word ptr es:[bx], di	;@06FFC
@@22:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06FFF
	mov	word ptr es:[si], di	;@07003
	jmp	@@37	;@07006
@@23:	LOADTAB	es, <GROUP_TABLE_SEG>	;@07009
	mov	ax, word ptr es:[di+GE_FIRST_SEGMENT]	;@0700D
	mov	word ptr [bp+CG_FRAME_FIRST], ax	;@07011
	mov	dh, dl	;@07014
	and	dx, 1CE0h	;@07016
	cmp	dl, byte ptr es:[di]	;@0701A
	jbe	@@24	;@0701D
	mov	byte ptr es:[di], dl	;@0701F
@@24:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@07022
	jne	@@25	;@07027
	cmp	byte ptr [bp+CG_KIND], 1	;@07029
	jne	@@25	;@0702D
	mov	byte ptr es:[di+GE_KIND], 1	;@0702F
@@25:	cmp	byte ptr [bp+CG_KIND], 0FFh	;@07034
	jne	@@27	;@07038
	cmp	word ptr ds:[STACK_SEGMENT], -1	;@0703A
	jne	@@26	;@0703F
	mov	word ptr ds:[STACK_SEGMENT], bx	;@07041
@@26:	mov	byte ptr es:[di+GE_KIND], 0FFh	;@07045
@@27:	mov	ax, word ptr [bp+CG_RELOC_COUNT]	;@0704A
	add	word ptr es:[di+GE_RELOC_COUNT], ax	;@0704D
	mov	ax, word ptr es:[di+GE_SIZE]	;@07051
	mov	cx, word ptr es:[di+GE_SIZE_HI]	;@07055
	cmp	bx, si	;@07059
	je	@@28	;@0705B
	cmp	dh, 14h	;@0705D
	je	@@28	;@07060
	cmp	dh, 8	;@07062
	jne	@@29	;@07065
@@28:	push	bx	;@07067
	cmp	dl, 40h	;@07068
	jb	@@34	;@0706B
	je	@@32	;@0706D
	cmp	dl, 80h	;@0706F
	je	@@30	;@07072
	ja	@@31	;@07074
	mov	bx, 0Fh	;@07076
	jmp	short @@33	;@07079
@@29:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0707B
	push	word ptr es:[bx+SG_OFFSET]	;@0707F
	push	word ptr es:[bx+SG_OFFSET_HI]	;@07083
	cmp	dh, 18h	;@07087
	jb	@@35	;@0708A
	jmp	short @@36	;@0708C
@@30:	mov	bx, 0FFh	;@0708E
	jmp	short @@33	;@07091
@@31:	mov	bx, 3	;@07093
	jmp	short @@33	;@07096
@@32:	mov	bx, 1	;@07098
@@33:	add	ax, bx	;@0709B
	adc	cx, 0	;@0709D
	and	bx, ax	;@070A0
	xor	ax, bx	;@070A2
@@34:	pop	bx	;@070A4
	push	ax	;@070A5
	push	cx	;@070A6
@@35:	add	ax, word ptr [bp+CG_LENGTH_LOW]	;@070A7
	adc	cx, word ptr [bp+CG_LENGTH_HIGH]	;@070AA
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@070AD
	jne	@@36	;@070B2
endif
	or	cx, cx	;@070B4
	je	@@36	;@070B6
	or	ax, ax	;@070B8
	JFAR	jne, je, @@40	;@070BA
@@36:	LOADTAB	es, <GROUP_TABLE_SEG>	;@070BC
	mov	word ptr es:[di+GE_SIZE], ax	;@070C0
	mov	word ptr es:[di+GE_SIZE_HI], cx	;@070C4
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@070C8
	pop	cx	;@070CC
	mov	byte ptr es:[si+SG_OFFSET_HI], cl	;@070CD
	pop	word ptr es:[si+SG_OFFSET]	;@070D1
	mov	word ptr es:[si], di	;@070D5
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@070D8
	jne	@@37	;@070DD
	cmp	si, word ptr [bp+CG_FRAME_FIRST]	;@070DF
	je	@@37	;@070E2
	cmp	si, word ptr es:[si+SG_LEADER]	;@070E4
	jne	@@37	;@070E8
	cmp	byte ptr [bp+CG_KIND], 1	;@070EA
	jge	@@37	;@070EE
	mov	ax, word ptr es:[si+SG_OFFSET]	;@070F0
	call	ALLOC_GROUP_ENTRY	;@070F4
	mov	byte ptr es:[di], 20h	;@070F7
	mov	word ptr es:[di+GE_RELOC_COUNT], 0	;@070FB
	mov	word ptr es:[di+GE_FRAME_OFFSET], ax	;@07101
	mov	byte ptr es:[di+GE_KIND], 0FEh	;@07105
@@37:	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@0710A
	jne	@@38	;@0710F
	mov	word ptr [bp+CG_PACK_SEGMENT], 0FFFFh	;@07111
	cmp	byte ptr [bp+CG_KIND], 1	;@07116
	jne	@@38	;@0711A
	mov	word ptr [bp+CG_PACK_SEGMENT], si	;@0711C
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0711F
	mov	ax, word ptr es:[di+GE_SIZE]	;@07123
	mov	word ptr [bp+CG_PACK_SIZE], ax	;@07127
@@38:	jmp	@@2	;@0712A
@@39:	pop	di	;@0712D
	pop	si	;@0712E
	mov	sp, bp	;@0712F
	pop	bp	;@07131
	ret	;@07132
@@40:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@07133
	cmp	word ptr [bp+CG_CURRENT_GROUP], -1	;@07137
	jne	@@41	;@0713B
	cmp	word ptr es:[si], -1	;@0713D
	jne	@@41	;@07141
	jmp	@@36	;@07143
@@41:	cmp	word ptr ds:[GROUP_OVER_64K_REPORTED], -1	;@07146
	je	@@42	;@0714B
	jmp	@@36	;@0714D
@@42:	mov	word ptr ds:[GROUP_OVER_64K_REPORTED], 1	;@07150
	push	ax	;@07156
	push	bx	;@07157
	push	cx	;@07158
	push	dx	;@07159
	push	si	;@0715A
	push	di	;@0715B
	mov	si, word ptr [bp+CG_CURRENT_GROUP]	;@0715C
	cmp	si, -1	;@0715F
	jne	@@43	;@07162
	mov	si, word ptr es:[si]	;@07164
@@43:	mov	di, MESSAGE_NAME_1	;@07167
	call COPY_NAME	;@0716A
	push	ds	;@0716D
	mov	bx, MESSAGE_NAME_1	;@0716E
	push	bx	;@07171
	mov	cx, 4	;@07172
	push	cx	;@07175
	mov	ax, M_GROUP_OVER_64K	;@07176
	push	ax	;@07179
	call ERROR	;@0717A
	or	byte ptr ds:[LINK_ERROR_FLAGS], 4	;@0717D
	pop	di	;@07182
	pop	si	;@07183
	pop	dx	;@07184
	pop	cx	;@07185
	pop	bx	;@07186
	pop	ax	;@07187
	jmp	@@36	;@07188
; LAYOUT_FRAMES: (a phase of LINK) give each frame in the group table its address: a running
; address rounded up to the frame's GE_ALIGN (to SEGMENT_ALIGN_MASK for new-exe and overlay
; frames) goes into GE_PARAGRAPH/_HI and GE_FRAME_OFFSET (low four bits), then the frame's
; size is added; new-exe and overlay frames also count room for their relocations
; (ADD_SCALED; old-exe overlays at least 3; GE_RELOC_COUNT cleared); in an old exe kind
; FEh/FDh frames are skipped (no address, no space). Places the FBOV header
; (FBOV_HEADER_PARAGRAPH) before the first overlay frame, or at the end when
; WANT_SEGMENT_TABLE asks. For the stack frame: STACK_SEGMENT_FOUND; EXE_INITIAL_SS/SP = its
; paragraph and size, or in an old exe with STACK_SEGMENT that segment's paragraph and
; STACK_END_LOW; and, but for a DLL, INITIAL_SS/SP (GE_NUMBER, size). A stack in a COM file
; is fatal M_COM_STACK_SEGMENT; a stack over 64K is error M_BAD_STACK_OFFSET. Ends with
; IMAGE_SIZE and the header size (EXE_HEADER_PARAS, HEADER_PARAGRAPHS; 0 for COM) from
; EXE_RELOC_COUNT, which is cleared; a .com-named COM image over 64K is fatal M_COM_OVER_64K (formerly CHECK_STACK).
LAYOUT_FRAMES:	push	bp	;@0718B
	mov	bp, sp	;@0718C
	sub	sp, 6	;@0718E
	sub	cx, cx	;@07191
	mov	byte ptr [bp+CST_HAVE_STACK], cl	;@07193
	mov	word ptr ds:[INITIAL_SP], cx	;@07196
	mov	word ptr ds:[INITIAL_SS], cx	;@0719A
	mov	word ptr ds:[EXE_INITIAL_SS], cx	;@0719E
	mov	word ptr ds:[EXE_INITIAL_SP], cx	;@071A2
	sub	cx, cx	;@071A6
	sub	dx, dx	;@071A8
	sub	si, si	;@071AA
	mov	di, si	;@071AC
	jmp	short @@5	;@071AE
@@1:	mov	ax, 0Fh	;@071B0
	add	cx, ax	;@071B3
	adc	dl, dh	;@071B5
	and	cl, 0F0h	;@071B7
	and	ax, dx	;@071BA
	or	ax, cx	;@071BC
	ror	ax, 1	;@071BE
	ror	ax, 1	;@071C0
	ror	ax, 1	;@071C2
	ror	ax, 1	;@071C4
	mov	word ptr ds:[FBOV_HEADER_PARAGRAPH], ax	;@071C6
	add	cx, 10h	;@071C9
	adc	dl, dh	;@071CC
	ret	;@071CE
@@2:	cmp	word ptr ds:[WANT_SEGMENT_TABLE], 1	;@071CF
	jne	@@3	;@071D4
	cmp	word ptr ds:[FBOV_HEADER_PARAGRAPH], -1	;@071D6
	jne	@@3	;@071DB
	call	@@1	;@071DD
@@3:	jmp	@@23	;@071E0
@@4:	add	si, 14h	;@071E3
@@5:	cmp	si, word ptr ds:[GROUP_TABLE_END]	;@071E6
	jae	@@2	;@071EA
	cmp	si, word ptr ds:[FIRST_OVERLAY_SEGMENT]	;@071EC
	jne	@@6	;@071F0
	call	@@1	;@071F2
@@6:	LOADTAB	es, <GROUP_TABLE_SEG>	;@071F5
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@071F9
	jne	@@7	;@071FE
	mov	al, byte ptr es:[si+GE_KIND]	;@07200
	cmp	al, 0FEh	;@07204
	je	@@4	;@07206
	cmp	al, 0FDh	;@07208
	je	@@4	;@0720A
	cmp	al, 3	;@0720C
	jge	@@7	;@0720E
	jmp	short @@10	;@07210
@@7:	mov	bx, word ptr ds:[SEGMENT_ALIGN_MASK]	;@07212
	add	cx, bx	;@07216
	adc	dx, 0	;@07218
	and	bx, cx	;@0721B
	xor	cx, bx	;@0721D
	mov	ax, word ptr es:[si+GE_SIZE]	;@0721F
	mov	word ptr [bp+CST_FRAME_SIZE], ax	;@07223
	mov	bx, word ptr es:[si+GE_RELOC_COUNT]	;@07226
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0722A
	jne	@@8	;@0722F
	cmp	bx, 3	;@07231
	jae	@@8	;@07234
	mov	bx, 3	;@07236
@@8:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@07239
	je	@@9	;@0723E
	cmp	bx, 0	;@07240
	je	@@16	;@07243
@@9:	xchg	dx, bx	;@07245
	call	ADD_SCALED	;@07247
	xchg	bx, dx	;@0724A
	mov	word ptr es:[si+GE_RELOC_COUNT], 0	;@0724C
	jmp	short @@16	;@07252
@@10:	cmp	byte ptr es:[si], 40h	;@07254
	jb	@@15	;@07258
	je	@@13	;@0725A
	cmp	byte ptr es:[si], 80h	;@0725C
	je	@@11	;@07260
	ja	@@12	;@07262
	mov	bx, 0Fh	;@07264
	jmp	short @@14	;@07267
@@11:	mov	bx, 0FFh	;@07269
	jmp	short @@14	;@0726C
@@12:	mov	bx, 3	;@0726E
	jmp	short @@14	;@07271
@@13:	mov	bx, 1	;@07273
@@14:	add	cx, bx	;@07276
	adc	dx, 0	;@07278
	and	bx, cx	;@0727B
	xor	cx, bx	;@0727D
@@15:	mov	ax, word ptr es:[si+GE_SIZE]	;@0727F
	mov	word ptr [bp+CST_FRAME_SIZE], ax	;@07283
	mov	bx, word ptr es:[si+GE_SIZE_HI]	;@07286
@@16:	push	dx	;@0728A
	push	cx	;@0728B
	push	bx	;@0728C
	push	ax	;@0728D
	mov	ax, 0Fh	;@0728E
	and	ax, cx	;@07291
	mov	word ptr es:[si+GE_FRAME_OFFSET], ax	;@07293
	xor	ax, cx	;@07297
	mov	cx, 4	;@07299
@@17:	shr	dx, 1	;@0729C
	rcr	ax, 1	;@0729E
	loop	@@17	;@072A0
	mov	word ptr es:[si+GE_PARAGRAPH], ax	;@072A2
	mov	byte ptr es:[si+GE_PARAGRAPH_HI], dl	;@072A6
	cmp	byte ptr es:[si+GE_KIND], 0FFh	;@072AA
	jne	@@21	;@072AF
	mov	byte ptr ds:[STACK_SEGMENT_FOUND], 1	;@072B1
	mov	word ptr ds:[EXE_INITIAL_SS], ax	;@072B6
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@072B9
	je	@@18	;@072BE
	mov	bx, word ptr es:[si+GE_NUMBER]	;@072C0
	mov	word ptr ds:[INITIAL_SS], bx	;@072C4
	mov	ax, word ptr [bp+CST_FRAME_SIZE]	;@072C8
	mov	word ptr ds:[INITIAL_SP], ax	;@072CB
@@18:	pop	ax	;@072CE
	pop	bx	;@072CF
	pop	cx	;@072D0
	pop	dx	;@072D1
	push	ax	;@072D2
	push	bx	;@072D3
	push	cx	;@072D4
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@072D5
	je	@@19	;@072DA
	mov	bx, word ptr ds:[STACK_SEGMENT]	;@072DC
	cmp	bx, -1	;@072E0
	je	@@19	;@072E3
	mov	byte ptr [bp+CST_HAVE_STACK], 1	;@072E5
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@072E9
	mov	ax, word ptr es:[bx+SG_OFFSET]	;@072ED
	mov	cl, 4	;@072F1
	shr	ax, cl	;@072F3
	add	word ptr ds:[EXE_INITIAL_SS], ax	;@072F5
	mov	ax, word ptr ds:[STACK_END_LOW]	;@072F9
@@19:	pop	cx	;@072FC
	pop	bx	;@072FD
	mov	word ptr ds:[EXE_INITIAL_SP], ax	;@072FE
	pop	ax	;@07301
ifndef	IDE
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@07302
	je	@@25	;@07307
endif
	cmp	byte ptr [bp+CST_HAVE_STACK], 1	;@07309
	je	@@20	;@0730D
	or	bx, bx	;@0730F
	je	@@22	;@07311
	jmp	short @@26	;@07313
@@20:	cmp	word ptr ds:[STACK_END_HIGH], 0	;@07315
	jne	@@26	;@0731A
	jmp	short @@22	;@0731C
@@21:	pop	ax	;@0731E
	pop	bx	;@0731F
	pop	cx	;@07320
	pop	dx	;@07321
@@22:	add	cx, ax	;@07322
	adc	dx, bx	;@07324
	jmp	@@4	;@07326
@@23:	mov	word ptr ds:[IMAGE_SIZE+2], dx	;@07329
	mov	word ptr ds:[IMAGE_SIZE], cx	;@0732D
ifndef	IDE
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@07331
	je	@@27	;@07336
endif
	mov	word ptr ds:[RELOC_FILE_POS], 3Eh	;@07338
	mov	word ptr ds:[RELOC_FILE_POS+2], 0	;@0733E
	mov	ax, word ptr ds:[EXE_RELOC_COUNT]	;@07344
	add	ax, 8Fh	;@07347
	and	al, 80h	;@0734A
	shr	ax, 1	;@0734C
	shr	ax, 1	;@0734E
@@24:	mov	word ptr ds:[EXE_HEADER_PARAS], ax	;@07350
	mov	word ptr ds:[HEADER_PARAGRAPHS], ax	;@07353
	mov	word ptr ds:[EXE_RELOC_TABLE_OFFSET], 3Eh	;@07356
	mov	word ptr ds:[EXE_HEADER_CHECKSUM], 0	;@0735C
	mov	word ptr ds:[EXE_RELOC_COUNT], 0	;@07362
	mov	sp, bp	;@07368
	pop	bp	;@0736A
	ret	;@0736B
ifndef	IDE
@@25:	xor	ax, ax	;@0736C
	push	ax	;@0736E
	mov	ax, M_COM_STACK_SEGMENT	;@0736F
	push	ax	;@07372
	call FATAL	;@07373
endif
@@26:	push	ax	;@07376
	push	bx	;@07377
	push	cx	;@07378
	push	dx	;@07379
	push	si	;@0737A
	push	di	;@0737B
	xor	cx, cx	;@0737C
	push	cx	;@0737E
	mov	ax, M_BAD_STACK_OFFSET	;@0737F
	push	ax	;@07382
	call ERROR	;@07383
	or	byte ptr ds:[LINK_ERROR_FLAGS], 2	;@07386
	pop	di	;@0738B
	pop	si	;@0738C
	pop	dx	;@0738D
	pop	cx	;@0738E
	pop	bx	;@0738F
	pop	ax	;@07390
	jmp	@@22	;@07391
ifndef	IDE
@@27:	push	cx	;@07393
	call	IS_COM_OUTPUT	;@07394
	pop	cx	;@07397
	mov	ax, 0	;@07398
	jne	@@28	;@0739B
	or	dx, dx	;@0739D
	jne	@@29	;@0739F
@@28:	jmp	@@24	;@073A1
@@29:	xor	ax, ax	;@073A3
	push	ax	;@073A5
	mov	ax, M_COM_OVER_64K	;@073A6
	push	ax	;@073A9
	call FATAL	;@073AA
endif
; ADD_FRAME_BASES: (a phase of LINK) for each live, non-absolute segment (SD_ACBP not FFh,
; align bits E0h not 0), add its frame's GE_FRAME_OFFSET (the base address AND 0Fh) to its
; SG_OFFSET (carry into SG_OFFSET_HI), so the offset counts from the frame's GE_PARAGRAPH.
ADD_FRAME_BASES:	push	ax	;@073AD
	push	bx	;@073AE
	push	dx	;@073AF
	push	si	;@073B0
	push	di	;@073B1
	sub	si, si	;@073B2
	jmp	short @@3	;@073B4
@@1:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@073B6
	cmp	byte ptr es:[si+SD_ACBP], 0FFh	;@073BA
	je	@@2	;@073BF
	test	byte ptr es:[si+SD_ACBP], 0E0h	;@073C1
	je	@@2	;@073C6
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@073C8
	mov	di, word ptr es:[si]	;@073CC
	LOADTAB	es, <GROUP_TABLE_SEG>	;@073CF
	mov	ax, word ptr es:[di+GE_FRAME_OFFSET]	;@073D3
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@073D7
	add	word ptr es:[si+SG_OFFSET], ax	;@073DB
ifndef	IDE
	adc	byte ptr es:[si+SG_OFFSET_HI], 0	;@073DF
endif
@@2:	add	si, 0Ah	;@073E4
@@3:	cmp	si, word ptr ds:[SEGDEF_TABLE_END]	;@073E7
	jb	@@1	;@073EB
	pop	di	;@073ED
	pop	si	;@073EE
	pop	dx	;@073EF
	pop	bx	;@073F0
	pop	ax	;@073F1
	ret	;@073F2
; RELOCATE_PUBLICS: (a phase of LINK) add each public's segment offset to its value, except
; communals and undefined externals (flags 18h) and absolute publics (flag 2, SYF_ABSOLUTE).
RELOCATE_PUBLICS:	push	ax	;@073F3
	push	bx	;@073F4
	push	dx	;@073F5
	push	si	;@073F6
	push	di	;@073F7
	sub	si, si	;@073F8
	push	si	;@073FA
	mov	bx, SYMBOL_POOL0_FREE-2	;@073FB
@@1:	push	si	;@073FE
	and	si, 3	;@073FF
	shl	si, 1	;@07402
	shl	si, 1	;@07404
	shl	si, 1	;@07406
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@07408
	pop	si	;@0740C
	jmp	short @@4	;@0740D
@@2:	mov	al, byte ptr es:[si+SY_FLAGS]	;@0740F
	test	al, 18h	;@07413
	jne	@@3	;@07415
	test	al, 2	;@07417
	jne	@@3	;@07419
	mov	di, word ptr es:[si]	;@0741B
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0741E
	mov	ax, word ptr es:[di+SG_OFFSET]	;@07422
ifndef	IDE
	mov	dl, byte ptr es:[di+SG_OFFSET_HI]	;@07426
	mov	dh, 0	;@0742A
endif
	push	si	;@0742C
	and	si, 3	;@0742D
	shl	si, 1	;@07430
	shl	si, 1	;@07432
	shl	si, 1	;@07434
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@07436
	pop	si	;@0743A
	add	word ptr es:[si+SY_OFFSET], ax	;@0743B
ifndef	IDE
	adc	word ptr es:[si+SY_OFFSET+2], dx	;@0743F
endif
@@3:	add	si, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@07443
@@4:	cmp	si, word ptr [bx+PL_FREE]	;@07447
	jb	@@2	;@0744A
	cmp	bx, SYMBOL_POOL2_FREE-2	;@0744C
	ja	@@5	;@07450
	add	bx, 8	;@07452
	pop	si	;@07455
	inc	si	;@07456
	push	si	;@07457
	jmp	@@1	;@07458
@@5:	pop	si	;@0745A
	pop	di	;@0745B
	pop	si	;@0745C
	pop	dx	;@0745D
	pop	bx	;@0745E
	pop	ax	;@0745F
	ret	;@07460
; SPLIT_FRAME_BASES: (a phase of LINK, old exe only) for each frame entry of kind FEh, split
; the segment offset held in GE_FRAME_OFFSET: the low four bits stay there, and the
; paragraph part plus the GE_PARAGRAPH of the last frame before it that is not FEh (the
; segment's real frame) becomes its GE_PARAGRAPH; GE_SIZE = FFFFh.
SPLIT_FRAME_BASES:	push	bp	;@07461
	mov	bp, sp	;@07462
	sub	si, si	;@07464
	jmp	short @@3	;@07466
@@1:	mov	dx, word ptr es:[si+GE_PARAGRAPH]	;@07468
@@2:	add	si, 14h	;@0746C
@@3:	cmp	si, word ptr ds:[GROUP_TABLE_END]	;@0746F
	jae	@@4	;@07473
	LOADTAB	es, <GROUP_TABLE_SEG>	;@07475
	cmp	byte ptr es:[si+GE_KIND], 0FEh	;@07479
	jne	@@1	;@0747E
	mov	ax, word ptr es:[si+GE_FRAME_OFFSET]	;@07480
	mov	cx, 0Fh	;@07484
	and	cx, ax	;@07487
	xor	ax, cx	;@07489
	mov	word ptr es:[si+GE_FRAME_OFFSET], cx	;@0748B
	mov	cl, 4	;@0748F
	ror	ax, cl	;@07491
	add	ax, dx	;@07493
	mov	word ptr es:[si+GE_PARAGRAPH], ax	;@07495
	mov	word ptr es:[si+GE_SIZE], 0FFFFh	;@07499
	jmp	@@2	;@0749F
@@4:	mov	sp, bp	;@074A1
	pop	bp	;@074A3
	ret	;@074A4
; WRITE_DEBUG_HEADER: AX = header paragraphs. Finds the end of the image in the file (AX*16 +
; IMAGE_SIZE, rounded up to a paragraph; for a new exe without debug information the end of
; the paged image, IMAGE_LAST_PAGE/IMAGE_LAST_PAGE_BYTES) and sets the EXE size from it
; (SET_EXE_SIZE). Fills the debug header at 4D8h (52FBh, DH_VERSION 300h or 209h with /z2,
; CASE_SENSITIVE, DH_IMAGE_SIZE = that end plus the FBOV overlay data and its 10h header) and,
; when debug information is wanted, writes it (30h bytes + DEBUG_EXTENSION_SIZE) at file
; position DH_IMAGE_SIZE (an old exe without it gets an empty write there); a new exe with
; debug information also gets 'NB02' signature records before it and at the paged end.
; Returns DX = 0 (EXE_MIN_ALLOC for WRITE_EXE_HEADER). Callers: WRITE_EXE_HEADER, WRITE_NE_HEADER (formerly ENTRY_POINT_ADDRESS).
WRITE_DEBUG_HEADER:	push	bp	;@074A5
	mov	bp, sp	;@074A6
	sub	sp, 4	;@074A8
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@074AB
	je	@@1	;@074B0
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@074B2
	jne	@@1	;@074B7
	mov	ax, IMAGE_PAGE_SIZE/2	;@074B9
	mul	word ptr ds:[IMAGE_LAST_PAGE]	;@074BC
	add	ax, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@074C0
	adc	dx, 0	;@074C4
	jmp	short @@2	;@074C7
@@1:	mov	dx, 10h	;@074C9
	mul	dx	;@074CC
	add	ax, word ptr ds:[IMAGE_SIZE]	;@074CE
	adc	dx, word ptr ds:[IMAGE_SIZE+2]	;@074D2
	add	ax, 0Fh	;@074D6
	adc	dx, 0	;@074D9
	and	ax, 0FFF0h	;@074DC
@@2:	call SET_EXE_SIZE	;@074DF
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@074E2
	je	@@3	;@074E7
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@074E9
	je	@@3	;@074EE
	push	dx	;@074F0
	push	ax	;@074F1
	mov	di, OVL_ENTRY_OFFSET+2	;@074F2
	push	di	;@074F5
	push	ds	;@074F6
	pop	es	;@074F7
	mov	ax, 424Eh	;@074F8
	stosw	;@074FB
	mov	ax, 3230h	;@074FC
	stosw	;@074FF
	mov	cx, 0Ch	;@07500
	shr	cx, 1	;@07503
	mov	ax, 0FFFFh	;@07505
	rep stosw	;@07508
	pop	si	;@0750A
	pop	ax	;@0750B
	pop	dx	;@0750C
	mov	cx, 10h	;@0750D
	call	IMAGE_WRITE	;@07510
@@3:	mov	word ptr [bp+EPA_END_LOW], ax	;@07513
	mov	word ptr [bp+EPA_END_HIGH], dx	;@07516
	mov	si, DEBUG_NAMES_POOL_SIZE-4	;@07519
	mov	word ptr [si], 52FBh	;@0751C
	mov	ax, 300h	;@07520
	cmp	byte ptr ds:[OPTION_Z2], 1	;@07523
	jne	@@4	;@07528
	mov	ax, 209h	;@0752A
@@4:	mov	word ptr [si+DH_VERSION], ax	;@0752D
	mov	al, byte ptr ds:[CASE_SENSITIVE]	;@07530
	mov	byte ptr [si+DH_CASE_SENSITIVE], al	;@07533
	mov	ax, word ptr [bp+EPA_END_LOW]	;@07536
	mov	dx, word ptr [bp+EPA_END_HIGH]	;@07539
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0753C
	je	@@5	;@07541
	cmp	word ptr ds:[FBOV_HEADER_PARAGRAPH], -1	;@07543
	je	@@5	;@07548
	add	ax, word ptr ds:[FBOV_DATA_SIZE]	;@0754A
	adc	dx, word ptr ds:[FBOV_DATA_SIZE+2]	;@0754E
	add	ax, 10h	;@07552
	adc	dx, 0	;@07555
@@5:	mov	word ptr [si+DH_IMAGE_SIZE], ax	;@07558
	mov	word ptr [si+DH_IMAGE_SIZE+2], dx	;@0755B
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@0755E
	jne	@@6	;@07563
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@07565
	jne	@@8	;@0756A
	xor	cx, cx	;@0756C
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@0756E
	je	@@7	;@07573
@@6:	mov	cx, 30h	;@07575
	add	cx, word ptr ds:[DEBUG_EXTENSION_SIZE]	;@07578
@@7:	call	IMAGE_WRITE	;@0757C
@@8:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0757F
	je	@@9	;@07584
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@07586
	je	@@9	;@0758B
	mov	di, NAME_POOL_TOP-11	;@0758D
	push	di	;@07590
	push	ds	;@07591
	pop	es	;@07592
	mov	ax, 424Eh	;@07593
	stosw	;@07596
	mov	ax, 3230h	;@07597
	stosw	;@0759A
	mov	ax, IMAGE_PAGE_SIZE/2	;@0759B
	mul	word ptr ds:[IMAGE_LAST_PAGE]	;@0759E
	add	ax, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@075A2
	adc	dx, 0	;@075A6
	push	dx	;@075A9
	push	ax	;@075AA
	sub	ax, word ptr [bp+EPA_END_LOW]	;@075AB
	sbb	dx, word ptr [bp+EPA_END_HIGH]	;@075AE
	add	ax, 10h	;@075B1
	adc	dx, 0	;@075B4
	add	ax, 8	;@075B7
	adc	dx, 0	;@075BA
	stosw	;@075BD
	mov	ax, dx	;@075BE
	stosw	;@075C0
	pop	ax	;@075C1
	pop	dx	;@075C2
	pop	si	;@075C3
	mov	cx, 8	;@075C4
	call	IMAGE_WRITE	;@075C7
@@9:	xor	dx, dx	;@075CA
	mov	sp, bp	;@075CC
	pop	bp	;@075CE
	ret	;@075CF
; WARN_NO_STACK: an EXE without a stack segment.
WARN_NO_STACK:	xor	ax, ax	;@075D0
	push	ax	;@075D2
	mov	ax, M_NO_STACK	;@075D3
	push	ax	;@075D6
	call WARNING	;@075D7
	ret	;@075DA
; WRITE_EXE_HEADER: (old-exe output, from LINK) finish and write the EXE header: the last page
; from EXE_HEADER_PARAS when the image is not paged; with overlays IMAGE_SIZE from
; FBOV_HEADER_PARAGRAPH; with overlays or debug information the file end and debug header
; come from WRITE_DEBUG_HEADER (EXE_MIN_ALLOC 0), otherwise EXE_MIN_ALLOC = the paragraphs of
; IMAGE_SIZE past the written image. Sets EXE_MAX_ALLOC FFFFh, overlay number 0, the TLINK
; marker and signature, 'MZ', CS:IP 0:0 when no start was given (EXE_INITIAL_CS FFFFh), and
; writes the 3Eh-byte header at file offset 0. Then puts "Program entry point at CS:IP" in the
; output buffer and WARN_NO_STACK unless STACK_SEGMENT_FOUND or NO_STACK_WARNING_OFF (formerly MAP_ENTRY_POINT).
WRITE_EXE_HEADER:	mov	ax, word ptr ds:[IMAGE_LAST_PAGE]	;@075DB
	inc	ax	;@075DE
	jne	@@1	;@075DF
	mov	ax, 10h	;@075E1
	mul	word ptr ds:[EXE_HEADER_PARAS]	;@075E4
	push	ax	;@075E8
	and	ax, IMAGE_PAGE_SIZE-1	;@075E9
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], ax	;@075EC
	pop	ax	;@075EF
	mov	cl, IMAGE_PAGE_SHIFT	;@075F0
	shr	ax, cl	;@075F2
	shl	ax, 1	;@075F4
	mov	word ptr ds:[IMAGE_LAST_PAGE], ax	;@075F6
@@1:	mov	ax, word ptr ds:[FBOV_HEADER_PARAGRAPH]	;@075F9
	cmp	ax, 0FFFFh	;@075FC
	je	@@2	;@075FF
	mov	dx, 10h	;@07601
	mul	dx	;@07604
	mov	word ptr ds:[IMAGE_SIZE], ax	;@07606
	mov	word ptr ds:[IMAGE_SIZE+2], dx	;@07609
	jmp	short @@3	;@0760D
@@2:	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@0760F
	je	@@4	;@07614
@@3:	mov	ax, word ptr ds:[EXE_HEADER_PARAS]	;@07616
	call	WRITE_DEBUG_HEADER	;@07619
	jmp	short @@5	;@0761C
@@4:	mov	ax, IMAGE_PAGE_SIZE/2	;@0761E
	mul	word ptr ds:[IMAGE_LAST_PAGE]	;@07621
	add	ax, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@07625
	adc	dx, 0	;@07629
	call SET_EXE_SIZE	;@0762C
	mov	bx, word ptr ds:[EXE_HEADER_PARAS]	;@0762F
	mov	cl, 4	;@07633
	shl	bx, cl	;@07635
	sub	ax, bx	;@07637
	sbb	dx, 0	;@07639
	mov	cx, word ptr ds:[IMAGE_SIZE+2]	;@0763C
	mov	bx, word ptr ds:[IMAGE_SIZE]	;@07640
	add	bx, 0Fh	;@07644
	adc	cx, 0	;@07647
	sub	bx, ax	;@0764A
	sbb	cx, dx	;@0764C
	shr	cx, 1	;@0764E
	rcr	bx, 1	;@07650
	shr	cx, 1	;@07652
	rcr	bx, 1	;@07654
	shr	cx, 1	;@07656
	rcr	bx, 1	;@07658
	shr	cx, 1	;@0765A
	rcr	bx, 1	;@0765C
	mov	dx, bx	;@0765E
@@5:	mov	word ptr ds:[EXE_MIN_ALLOC], dx	;@07660
	mov	word ptr ds:[EXE_MAX_ALLOC], 0FFFFh	;@07664
	mov	word ptr ds:[EXE_OVERLAY_NUMBER], 0	;@0766A
	mov	word ptr ds:[EXE_TLINK_MARKER], 1	;@07670
	cmp	word ptr ds:[EXE_INITIAL_CS], -1	;@07676
	jne	@@6	;@0767B
	mov	word ptr ds:[EXE_INITIAL_CS], 0	;@0767D
	mov	word ptr ds:[EXE_INITIAL_IP], 0	;@07683
@@6:	mov	word ptr ds:[EXE_HEADER], 5A4Dh	;@07689
	mov	word ptr ds:[EXE_TLINK_SIGNATURE], 30FBh	;@0768F
	mov	word ptr ds:[EXE_TLINK_SIGNATURE+2], 726Ah	;@07695
	sub	ax, ax	;@0769B
	cwd	;@0769D
	mov	cx, 3Eh	;@0769E
	mov	si, EXE_HEADER	;@076A1
	call	IMAGE_WRITE	;@076A4
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@076A7
	call PUT_INLINE	;@076AB
	db	17h, 'Program entry point at '	;@076AE
	mov	ax, word ptr ds:[EXE_INITIAL_CS]	;@076C6
	call PUT_HEX_WORD	;@076C9
	mov	al, 3Ah	;@076CC
	call PUT_CHAR	;@076CE
	mov	ax, word ptr ds:[EXE_INITIAL_IP]	;@076D1
	call PUT_HEX_WORD	;@076D4
	call PUT_NEWLINE	;@076D7
	mov	word ptr ds:[OUTPUT_POINTER], di	;@076DA
	cmp	byte ptr ds:[STACK_SEGMENT_FOUND], 1	;@076DE
	je	@@7	;@076E3
	cmp	byte ptr ds:[NO_STACK_WARNING_OFF], 1	;@076E5
	je	@@7	;@076EA
	call	WARN_NO_STACK	;@076EC
@@7:	ret	;@076EF
; PREPARE_OVERLAY_TABLES: before LAYOUT_FRAMES places the frames, size the _EXEINFO_ segment
; (EXEINFO_SEGMENT; nothing if it is absent or its SD_ACBP is FFh) for the overlay manager's publics
; (OVERLAY_PUBLICS_FOUND), counting on from its own SD_LENGTH. With __SEGTABLE__/__SEGTABEND__:
; WANT_SEGMENT_TABLE, 8 bytes and one EXE relocation (GE_RELOC_COUNT, MD_RELOC_COUNT, EXE_RELOC_COUNT)
; for each resident frame (NE_SEGMENT_COUNT, or GE_NUMBER-1 of FIRST_OVERLAY_SEGMENT); __SEGTABEND__
; gets the offset after them. Then 12 bytes for the file name (__EXENAME__, WANT_PROGRAM_NAME) and 4
; for the date (__EXEDATE__), always reserved. Sets SD_LENGTH and raises the frame's GE_SIZE to match.
PREPARE_OVERLAY_TABLES:	mov	word ptr ds:[WANT_SEGMENT_TABLE], 0	;@076F0
	mov	word ptr ds:[WANT_PROGRAM_NAME], 0	;@076F6
	mov	bx, word ptr ds:[EXEINFO_SEGMENT]	;@076FC
	cmp	bx, -1	;@07700
	jne	@@1	;@07703
	jmp	@@7	;@07705
@@1:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@07708
	cmp	byte ptr es:[bx+SD_ACBP], 0FFh	;@0770C
	jne	@@2	;@07711
	jmp	@@7	;@07713
@@2:	mov	si, word ptr es:[bx+SD_MODULE]	;@07716
	mov	dx, word ptr es:[bx+SD_LENGTH]	;@0771A
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0771E
	mov	bx, word ptr es:[bx]	;@07722
	push	dx	;@07725
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 3	;@07726
	je	@@4	;@0772C
	mov	word ptr ds:[WANT_SEGMENT_TABLE], 1	;@0772E
	mov	ax, word ptr ds:[NE_SEGMENT_COUNT]	;@07734
	push	bx	;@07737
	LOADTAB	es, <GROUP_TABLE_SEG>	;@07738
	mov	bx, word ptr ds:[FIRST_OVERLAY_SEGMENT]	;@0773C
	cmp	bx, -1	;@07740
	je	@@3	;@07743
	mov	ax, word ptr es:[bx+GE_NUMBER]	;@07745
	dec	ax	;@07749
@@3:	pop	bx	;@0774A
	add	word ptr es:[bx+GE_RELOC_COUNT], ax	;@0774B
	push	si	;@0774F
	and	si, 3	;@07750
	shl	si, 1	;@07753
	shl	si, 1	;@07755
	shl	si, 1	;@07757
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@07759
	pop	si	;@0775D
	add	word ptr es:[si+MD_RELOC_COUNT], ax	;@0775E
	add	word ptr ds:[EXE_RELOC_COUNT], ax	;@07762
	shl	ax, 1	;@07766
	shl	ax, 1	;@07768
	shl	ax, 1	;@0776A
	add	dx, ax	;@0776C
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 2	;@0776E
	je	@@4	;@07774
	mov	di, word ptr ds:[SEGTABEND_NAME]	;@07776
	call	@@8	;@0777A
@@4:	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 4	;@0777D
	je	@@5	;@07783
	mov	word ptr ds:[WANT_PROGRAM_NAME], 1	;@07785
	mov	di, word ptr ds:[EXENAME_NAME]	;@0778B
	call	@@8	;@0778F
@@5:	add	dx, 0Ch	;@07792
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 8	;@07795
	je	@@6	;@0779B
	mov	di, word ptr ds:[EXEDATE_NAME]	;@0779D
	call	@@8	;@077A1
@@6:	add	dx, 4	;@077A4
	LOADTAB	es, <GROUP_TABLE_SEG>	;@077A7
	pop	ax	;@077AB
	sub	ax, dx	;@077AC
	sub	word ptr es:[bx+GE_SIZE], ax	;@077AE
	mov	bx, word ptr ds:[EXEINFO_SEGMENT]	;@077B2
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@077B6
	mov	word ptr es:[bx+SD_LENGTH], dx	;@077BA
@@7:	ret	;@077BE
@@8:	push	di	;@077BF
	and	di, 3	;@077C0
	shl	di, 1	;@077C3
	shl	di, 1	;@077C5
	shl	di, 1	;@077C7
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@077C9
	pop	di	;@077CD
	mov	word ptr es:[di+SY_OFFSET], dx	;@077CE
	ret	;@077D2
; CHECK_OVERLAY_MANAGER: find __OVRTRAP__ and keep its address in OVRTRAP_FRAME:OVRTRAP_OFFSET
; (for WRITE_OVERLAY_WORD), CF clear. When it is missing or undefined (SYF_EXTERNAL): both FFFFh,
; CF set, and "Overlays generated and no overlay manager included" if there are overlays.
ifdef	TLINKX
CHECK_OVERLAY_MANAGER:	mov	si, 92h	;=07603
else
CHECK_OVERLAY_MANAGER:	mov	si, offset BUILTIN_NAMES+0AAh	;@077D3
endif
	mov	ah, 0	;@077D6
ifdef	TLINKX
	mov	word ptr ds:[HASH_NAME_SEGMENT], 197h	;=07608
else
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;@077D8
endif
	call	FIND_NAME	;@077DC
	mov	ds, word ptr TABLES_SEGMENT	;@077DF
	jb	@@1	;@077E4
	push	bx	;@077E6
	and	bx, 3	;@077E7
	shl	bx, 1	;@077EA
	shl	bx, 1	;@077EC
	shl	bx, 1	;@077EE
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@077F0
	pop	bx	;@077F4
	test	byte ptr es:[bx+SY_FLAGS], 10h	;@077F5
	je	@@3	;@077FA
@@1:	mov	word ptr ds:[OVRTRAP_FRAME], 0FFFFh	;@077FC
	mov	word ptr ds:[OVRTRAP_OFFSET], 0FFFFh	;@07802
	cmp	word ptr ds:[FIRST_OVERLAY_SEGMENT], -1	;@07808
	je	@@2	;@0780D
	xor	cx, cx	;@0780F
	push	cx	;@07811
	mov	ax, M_NO_OVERLAY_MANAGER	;@07812
	push	ax	;@07815
	call WARNING	;@07816
@@2:	stc	;@07819
	ret	;@0781A
@@3:	mov	ax, word ptr es:[bx+SY_OFFSET]	;@0781B
	mov	word ptr ds:[OVRTRAP_OFFSET], ax	;@0781F
	mov	bx, word ptr es:[bx]	;@07822
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@07825
	mov	bx, word ptr es:[bx]	;@07829
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0782C
	mov	ax, word ptr es:[bx+GE_PARAGRAPH]	;@07830
	mov	word ptr ds:[OVRTRAP_FRAME], ax	;@07834
	clc	;@07837
	ret	;@07838
; SEGMENT_EXTENT: for the plain map line, the end address in DL:AX (DH 0) of the combined segment
; led by SI: SI's SG_OFFSET+SD_LENGTH, then each later sort list entry (BX = SI's place in the
; list) with SI as SG_LEADER: combine 2 sets the end to its own end, combine 3-5 add their
; length, others make DL:AX their length when it is larger. BX is left past the last such entry.
SEGMENT_EXTENT:	push	cx	;@07839
	push	di	;@0783A
	mov	di, si	;@0783B
	sub	ax, ax	;@0783D
	cwd	;@0783F
	jmp	short @@4	;@07840
@@1:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@07842
	mov	cl, byte ptr es:[di+SD_ACBP]	;@07846
	and	cl, 1Ch	;@0784A
	cmp	cl, 8	;@0784D
	je	@@4	;@07850
	jb	@@2	;@07852
	cmp	cl, 18h	;@07854
	jae	@@2	;@07857
	add	ax, word ptr es:[di+SD_LENGTH]	;@07859
	adc	dl, byte ptr es:[di+SD_LENGTH_HI]	;@0785D
	jmp	short @@5	;@07861
@@2:	cmp	dl, byte ptr es:[di+SD_LENGTH_HI]	;@07863
	ja	@@5	;@07867
	jb	@@3	;@07869
	cmp	ax, word ptr es:[di+SD_LENGTH]	;@0786B
	jae	@@5	;@0786F
@@3:	mov	dl, byte ptr es:[di+SD_LENGTH_HI]	;@07871
	mov	ax, word ptr es:[di+SD_LENGTH]	;@07875
	jmp	short @@5	;@07879
@@4:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0787B
	mov	ax, word ptr es:[di+SG_OFFSET]	;@0787F
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@07883
	add	ax, word ptr es:[di+SD_LENGTH]	;@07887
	mov	dl, byte ptr es:[di+SD_LENGTH_HI]	;@0788B
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0788F
	adc	dl, byte ptr es:[di+SG_OFFSET_HI]	;@07893
@@5:	add	bx, 2	;@07897
	cmp	bx, word ptr ds:[SORT_LIST_END]	;@0789A
	jae	@@6	;@0789E
	LOADTAB	es, <SORT_LIST_SEG>	;@078A0
	mov	di, word ptr es:[bx]	;@078A4
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@078A7
	cmp	si, word ptr es:[di+SG_LEADER]	;@078AB
	JFAR	je, jne, @@1	;@078AF
@@6:	pop	di	;@078B1
	pop	cx	;@078B2
	ret	;@078B3
; MAP_SEGMENT_LINE: one line of the map's segment list for the segment SI (DI its place in the
; sort list): with the argument 0 the plain line (start, stop, length as linear addresses through
; SEGMENT_EXTENT, or frame:offset and length for a new exe, then name and class); with 1 the
; detailed /s line (frame:offset, length, C=, S=, G=, M=, ACBP=).
MAP_SEGMENT_LINE:	push	bp	;@078B4
	mov	bp, sp	;@078B5
	sub	sp, 1Ah	;@078B7
	push	ax	;@078BA
	push	bx	;@078BB
	push	cx	;@078BC
	push	di	;@078BD
	push	si	;@078BE
	mov	bx, di	;@078BF
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@078C1
	mov	al, byte ptr es:[si+SD_ACBP]	;@078C5
	mov	byte ptr [bp+MSL_ACBP], al	;@078C9
	mov	ax, word ptr es:[si]	;@078CC
	mov	word ptr [bp+MSL_NAME], ax	;@078CF
	mov	ax, word ptr es:[si+SD_CLASS]	;@078D2
	mov	word ptr [bp+MSL_CLASS], ax	;@078D6
	mov	ax, word ptr es:[si+SD_MODULE]	;@078D9
	mov	word ptr [bp+MSL_MODULE], ax	;@078DD
	mov	ax, word ptr es:[si+SD_LENGTH]	;@078E0
	mov	word ptr [bp+MSL_LENGTH_LOW], ax	;@078E4
	mov	al, byte ptr es:[si+SD_LENGTH_HI]	;@078E7
	mov	byte ptr [bp+MSL_LENGTH_HIGH], al	;@078EB
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@078EE
	mov	ax, word ptr es:[si+SG_OFFSET]	;@078F2
	mov	word ptr [bp+MSL_OFFSET_LOW], ax	;@078F6
	mov	al, byte ptr es:[si+SG_OFFSET_HI]	;@078F9
	mov	ah, 0	;@078FD
	mov	word ptr [bp+MSL_OFFSET_HIGH], ax	;@078FF
	mov	di, word ptr es:[si]	;@07902
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@07905
	test	byte ptr es:[si+SD_ACBP], 0E0h	;@07909
	jne	@@1	;@0790E
	mov	word ptr [bp+MSL_GROUP_NAME], 0FFFFh	;@07910
	mov	word ptr [bp+MSL_FRAME], di	;@07915
	jmp	short @@3	;@07918
@@1:	LOADTAB	es, <GROUP_TABLE_SEG>	;@0791A
	mov	ax, word ptr es:[di+GE_GROUP_NAME]	;@0791E
	mov	word ptr [bp+MSL_GROUP_NAME], ax	;@07922
	mov	ax, word ptr es:[di+GE_PARAGRAPH]	;@07925
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@07929
	jne	@@2	;@0792E
	mov	ax, word ptr es:[di+GE_NUMBER]	;@07930
@@2:	mov	word ptr [bp+MSL_FRAME], ax	;@07934
@@3:	mov	di, word ptr ds:[OUTPUT_POINTER]	;@07937
	mov	al, 20h	;@0793B
	call PUT_CHAR	;@0793D
	cmp	word ptr [bp+MSL_DETAILED], 1	;@07940
	je	@@6	;@07944
	call	SEGMENT_EXTENT	;@07946
	mov	word ptr [bp+MSL_END_LOW], ax	;@07949
	mov	word ptr [bp+MSL_END_HIGH], dx	;@0794C
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0794F
	je	@@7	;@07954
	mov	bx, word ptr [bp+MSL_FRAME]	;@07956
	mov	cl, 4	;@07959
	mov	ax, word ptr [bp+MSL_OFFSET_LOW]	;@0795B
	mov	dx, word ptr [bp+MSL_OFFSET_HIGH]	;@0795E
	call	PUT_LINEAR_ADDRESS	;@07961
	mov	ax, word ptr [bp+MSL_END_LOW]	;@07964
	mov	dx, word ptr [bp+MSL_END_HIGH]	;@07967
	cmp	dx, word ptr [bp+MSL_OFFSET_HIGH]	;@0796A
	ja	@@4	;@0796D
	cmp	ax, word ptr [bp+MSL_OFFSET_LOW]	;@0796F
	jbe	@@5	;@07972
@@4:	sub	ax, 1	;@07974
	sbb	dx, 0	;@07977
@@5:	call	PUT_LINEAR_ADDRESS	;@0797A
	mov	ax, word ptr [bp+MSL_END_LOW]	;@0797D
	mov	dx, word ptr [bp+MSL_END_HIGH]	;@07980
	sub	ax, word ptr [bp+MSL_OFFSET_LOW]	;@07983
	sbb	dx, word ptr [bp+MSL_OFFSET_HIGH]	;@07986
	sub	bx, bx	;@07989
	call	PUT_LINEAR_ADDRESS	;@0798B
	jmp	short @@8	;@0798E
@@6:	jmp	short @@9	;@07990
@@7:	mov	al, 20h	;@07992
	call PUT_CHAR	;@07994
	mov	ax, word ptr [bp+MSL_FRAME]	;@07997
	call PUT_HEX_WORD	;@0799A
	call PUT_INLINE	;@0799D
	db	1, 3Ah	;@079A0
	mov	ax, word ptr [bp+MSL_OFFSET_LOW]	;@079A2
	call PUT_HEX_WORD	;@079A5
	call PUT_INLINE	;@079A8
	db	4, '    '	;@079AB
	mov	ax, word ptr [bp+MSL_END_LOW]	;@079B0
	sub	ax, word ptr [bp+MSL_OFFSET_LOW]	;@079B3
	call PUT_HEX_WORD	;@079B6
	call PUT_INLINE	;@079B9
	db	3, 'H  '	;@079BC
@@8:	mov	si, word ptr [bp+MSL_NAME]	;@079C0
	mov	cx, 12h	;@079C3
	call	PUT_NAME_PADDED	;@079C6
	mov	si, word ptr [bp+MSL_CLASS]	;@079C9
	call PUT_PLAIN_NAME	;@079CC
	jmp	@@15	;@079CF
@@9:	mov	ax, word ptr [bp+MSL_FRAME]	;@079D2
	call PUT_HEX_WORD	;@079D5
	mov	al, 3Ah	;@079D8
	call PUT_CHAR	;@079DA
	mov	ax, word ptr [bp+MSL_OFFSET_LOW]	;@079DD
	call PUT_HEX_WORD	;@079E0
	mov	al, 20h	;@079E3
	call PUT_CHAR	;@079E5
	xor	ax, ax	;@079E8
	mov	al, byte ptr [bp+MSL_LENGTH_HIGH]	;@079EA
	cmp	al, 0	;@079ED
	je	@@10	;@079EF
	call PUT_HEX_WORD	;@079F1
@@10:	mov	ax, word ptr [bp+MSL_LENGTH_LOW]	;@079F4
	call PUT_HEX_WORD	;@079F7
	call PUT_INLINE	;@079FA
	db	3, ' C='	;@079FD
	mov	si, word ptr [bp+MSL_CLASS]	;@07A01
	mov	cx, 6	;@07A04
	call	PUT_NAME_PADDED	;@07A07
	call PUT_INLINE	;@07A0A
	db	2, 53h, 3Dh	;@07A0D
	mov	si, word ptr [bp+MSL_NAME]	;@07A10
	mov	cx, 0Eh	;@07A13
	call	PUT_NAME_PADDED	;@07A16
	call PUT_INLINE	;@07A19
	db	2, 47h, 3Dh	;@07A1C
	test	byte ptr [bp+MSL_ACBP], 0E0h	;@07A1F
	je	@@11	;@07A23
	mov	si, word ptr [bp+MSL_GROUP_NAME]	;@07A25
	mov	cx, 7	;@07A28
	call	PUT_NAME_PADDED	;@07A2B
	jmp	short @@12	;@07A2E
@@11:	call PUT_INLINE	;@07A30
	db	7, '<none> '	;@07A33
@@12:	call PUT_INLINE	;@07A3B
	db	2, 4Dh, 3Dh	;@07A3E
	mov	si, word ptr [bp+MSL_MODULE]	;@07A41
	cmp	si, -1	;@07A44
	jne	@@13	;@07A47
	call PUT_INLINE	;@07A49
	db	0Ah, '<none>    '	;@07A4C
	jmp	short @@14	;@07A57
@@13:	push	si	;@07A59
	and	si, 3	;@07A5A
	shl	si, 1	;@07A5D
	shl	si, 1	;@07A5F
	shl	si, 1	;@07A61
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@07A63
	pop	si	;@07A67
	mov	si, word ptr es:[si]	;@07A68
	mov	cx, 0Ah	;@07A6B
	call	PUT_NAME_PADDED	;@07A6E
@@14:	call PUT_INLINE	;@07A71
	db	5, 'ACBP='	;@07A74
	mov	al, byte ptr [bp+MSL_ACBP]	;@07A7A
	call PUT_HEX_BYTE	;@07A7D
@@15:	call PUT_NEWLINE	;@07A80
	mov	word ptr ds:[OUTPUT_POINTER], di	;@07A83
	pop	si	;@07A87
	pop	di	;@07A88
	pop	cx	;@07A89
	pop	bx	;@07A8A
	pop	ax	;@07A8B
	mov	sp, bp	;@07A8C
	pop	bp	;@07A8E
	ret	2	;@07A8F
; MAP_SEGMENTS: the segment list of the map ("Start Stop Length Name Class", and the
; detailed map with /s).
MAP_SEGMENTS:	push	bp	;@07A92
	mov	bp, sp	;@07A93
	sub	sp, 2	;@07A95
	mov	word ptr [bp+MSG_DETAILED], ax	;@07A98
	push	si	;@07A9B
	push	di	;@07A9C
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@07A9D
	call PUT_NEWLINE	;@07AA1
	cmp	word ptr [bp+MSG_DETAILED], 0	;@07AA4
	je	@@1	;@07AA8
	call PUT_INLINE	;@07AAA
	db	18h, 'Detailed map of segments'	;@07AAD
	jmp	short @@3	;@07AC6
@@1:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@07AC8
	je	@@2	;@07ACD
	call PUT_INLINE	;@07ACF
	db	'. Start         Length Name               Class'	;@07AD2
	jmp	short @@3	;@07B01
@@2:	call PUT_INLINE	;@07B03
	db	'. Start  Stop   Length Name               Class'	;@07B06
@@3:	call PUT_NEWLINE	;@07B35
	call PUT_NEWLINE	;@07B38
	mov	word ptr ds:[OUTPUT_POINTER], di	;@07B3B
	sub	di, di	;@07B3F
@@4:	cmp	di, word ptr ds:[SORT_LIST_END]	;@07B41
	jae	@@7	;@07B45
	LOADTAB	es, <SORT_LIST_SEG>	;@07B47
	mov	si, word ptr es:[di]	;@07B4B
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@07B4E
	mov	ax, word ptr es:[si+SG_LEADER]	;@07B52
	cmp	ax, 0FFFFh	;@07B56
	je	@@6	;@07B59
	cmp	word ptr [bp+MSG_DETAILED], 1	;@07B5B
	je	@@5	;@07B5F
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@07B61
	test	byte ptr es:[si+SD_ACBP], 0E0h	;@07B65
	je	@@6	;@07B6A
	cmp	ax, si	;@07B6C
	jne	@@6	;@07B6E
@@5:	push	word ptr [bp+MSG_DETAILED]	;@07B70
	call	MAP_SEGMENT_LINE	;@07B73
@@6:	add	di, 2	;@07B76
	jmp	@@4	;@07B79
@@7:	pop	di	;@07B7B
	pop	si	;@07B7C
	mov	sp, bp	;@07B7D
	pop	bp	;@07B7F
	ret	;@07B80
; PUBLIC_SORT_KEYS: for the public symbols SI and DI: AX/BX = their offsets (SY_OFFSET), DL/DH =
; their flags; unless either is absolute (202h), SI/DI = the frame entries of their segments
; (through SG_STUB_SEGMENT for an overlay segment, which sets bit 0 of DL/DH), ES = GROUP_TABLE_SEG.
PUBLIC_SORT_KEYS:	push	si	;@07B81
	and	si, 3	;@07B82
	shl	si, 1	;@07B85
	shl	si, 1	;@07B87
	shl	si, 1	;@07B89
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@07B8B
	pop	si	;@07B8F
	mov	ax, word ptr es:[si+SY_OFFSET]	;@07B90
	mov	dl, byte ptr es:[si+SY_FLAGS]	;@07B94
	mov	si, word ptr es:[si]	;@07B98
	push	di	;@07B9B
	and	di, 3	;@07B9C
	shl	di, 1	;@07B9F
	shl	di, 1	;@07BA1
	shl	di, 1	;@07BA3
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@07BA5
	pop	di	;@07BA9
	mov	bx, word ptr es:[di+SY_OFFSET]	;@07BAA
	mov	dh, byte ptr es:[di+SY_FLAGS]	;@07BAE
	mov	di, word ptr es:[di]	;@07BB2
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@07BB5
	and	dx, 202h	;@07BB9
	jne	@@3	;@07BBD
	cmp	word ptr es:[si+SG_STUB_SEGMENT], -1	;@07BBF
	je	@@1	;@07BC4
	or	dl, 1	;@07BC6
	mov	si, word ptr es:[si+SG_STUB_SEGMENT]	;@07BC9
@@1:	mov	si, word ptr es:[si]	;@07BCD
	cmp	word ptr es:[di+SG_STUB_SEGMENT], -1	;@07BD0
	je	@@2	;@07BD5
	or	dh, 1	;@07BD7
	mov	di, word ptr es:[di+SG_STUB_SEGMENT]	;@07BDA
@@2:	mov	di, word ptr es:[di]	;@07BDE
	LOADTAB	es, <GROUP_TABLE_SEG>	;@07BE1
@@3:	ret	;@07BE5
; COMPARE_PUBLIC_ADDRESSES: the SORT comparison of the public list (7BEh) for the debug
; information: absolute publics by flags (202h); others by linear address (frame paragraph * 16
; + offset), or paragraph then offset when either is in an overlay (101h).
COMPARE_PUBLIC_ADDRESSES:	push	ax	;@07BE6
	push	bx	;@07BE7
	push	cx	;@07BE8
	push	dx	;@07BE9
	push	di	;@07BEA
	push	si	;@07BEB
	call	PUBLIC_SORT_KEYS	;@07BEC
	test	dx, 202h	;@07BEF
	jne	@@4	;@07BF3
	mov	si, word ptr es:[si+GE_PARAGRAPH]	;@07BF5
	mov	di, word ptr es:[di+GE_PARAGRAPH]	;@07BF9
	test	dx, 101h	;@07BFD
	je	@@1	;@07C01
	cmp	si, di	;@07C03
	jne	@@3	;@07C05
	jmp	short @@2	;@07C07
@@1:	cmp	si, di	;@07C09
	je	@@2	;@07C0B
	mov	cl, 4	;@07C0D
	rol	si, cl	;@07C0F
	rol	di, cl	;@07C11
	mov	cx, 0Fh	;@07C13
	and	cx, si	;@07C16
	xor	si, cx	;@07C18
	add	ax, si	;@07C1A
	adc	cl, ch	;@07C1C
	mov	dx, 0Fh	;@07C1E
	and	dx, di	;@07C21
	xor	di, dx	;@07C23
	add	bx, di	;@07C25
	adc	dl, dh	;@07C27
	cmp	cx, dx	;@07C29
	jne	@@3	;@07C2B
@@2:	cmp	ax, bx	;@07C2D
	je	@@5	;@07C2F
@@3:	lahf	;@07C31
	LOADTAB	es, <SORT_LIST_SEG>	;@07C32
	sahf	;@07C36
	pop	si	;@07C37
	pop	di	;@07C38
	pop	dx	;@07C39
	pop	cx	;@07C3A
	pop	bx	;@07C3B
	pop	ax	;@07C3C
	ret	;@07C3D
@@4:	and	dx, 202h	;@07C3E
	cmp	dl, dh	;@07C42
	jne	@@3	;@07C44
	jmp	@@2	;@07C46
@@5:	pop	si	;@07C48
	pop	di	;@07C49
	push	di	;@07C4A
	push	si	;@07C4B
	cmp	si, di	;@07C4C
	jmp	@@3	;@07C4E
; COMPARE_PUBLIC_VALUES: the SORT comparison of "Publics by Value" (MAP_PUBLICS): absolute
; publics by their flags (202h), others by frame number (GE_NUMBER), then offset, then entry address.
COMPARE_PUBLIC_VALUES:	push	ax	;@07C50
	push	bx	;@07C51
	push	cx	;@07C52
	push	dx	;@07C53
	push	di	;@07C54
	push	si	;@07C55
	call	PUBLIC_SORT_KEYS	;@07C56
	and	dx, 202h	;@07C59
	jne	@@3	;@07C5D
	mov	cx, word ptr es:[si+GE_NUMBER]	;@07C5F
	cmp	cx, word ptr es:[di+GE_NUMBER]	;@07C63
	jne	@@2	;@07C67
@@1:	cmp	ax, bx	;@07C69
	je	@@4	;@07C6B
@@2:	lahf	;@07C6D
	LOADTAB	es, <SORT_LIST_SEG>	;@07C6E
	sahf	;@07C72
	pop	si	;@07C73
	pop	di	;@07C74
	pop	dx	;@07C75
	pop	cx	;@07C76
	pop	bx	;@07C77
	pop	ax	;@07C78
	ret	;@07C79
@@3:	cmp	dh, dl	;@07C7A
	jne	@@2	;@07C7C
	jmp	@@1	;@07C7E
@@4:	pop	si	;@07C80
	pop	di	;@07C81
	push	di	;@07C82
	push	si	;@07C83
	cmp	si, di	;@07C84
	jmp	@@2	;@07C86
; COMPARE_VALUES_3: the SORT comparison of "Publics by Value" under /3 (in place of
; COMPARE_PUBLIC_VALUES): the publics' segment frames (absolute ones as they are), then offsets.
COMPARE_VALUES_3:	push	ax	;@07C88
	push	bx	;@07C89
	push	cx	;@07C8A
ifdef	IDE
COMPARE_PUBLIC_NAMES:
else
	push	dx	;@07C8B
	push	di	;@07C8C
	push	si	;@07C8D
	push	si	;@07C8E
	and	si, 3	;@07C8F
	shl	si, 1	;@07C92
	shl	si, 1	;@07C94
	shl	si, 1	;@07C96
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@07C98
	pop	si	;@07C9C
	push	word ptr es:[si+SY_OFFSET+2]	;@07C9D
	push	word ptr es:[si+SY_OFFSET]	;@07CA1
	mov	dl, byte ptr es:[si+SY_FLAGS]	;@07CA5
	mov	si, word ptr es:[si]	;@07CA9
	push	di	;@07CAC
	and	di, 3	;@07CAD
	shl	di, 1	;@07CB0
	shl	di, 1	;@07CB2
	shl	di, 1	;@07CB4
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@07CB6
	pop	di	;@07CBA
	mov	ax, word ptr es:[di+SY_OFFSET]	;@07CBB
	mov	bx, word ptr es:[di+SY_OFFSET+2]	;@07CBF
	mov	dh, byte ptr es:[di+SY_FLAGS]	;@07CC3
	mov	di, word ptr es:[di]	;@07CC7
	and	dx, 202h	;@07CCA
	cmp	dx, 202h	;@07CCE
	je	@@5	;@07CD2
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07CD4
	or	dl, dl	;@07CD8
	jne	@@1	;@07CDA
	mov	si, word ptr es:[si]	;@07CDC
@@1:	or	dh, dh	;@07CDF
	jne	@@2	;@07CE1
	mov	di, word ptr es:[di]	;@07CE3
@@2:	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07CE6
	sub	cx, cx	;@07CEA
	or	dl, dl	;@07CEC
	jne	@@3	;@07CEE
	mov	cx, word ptr es:[si+GE_NUMBER]	;@07CF0
@@3:	or	dh, dh	;@07CF4
	mov	dx, 0	;@07CF6
	jne	@@4	;@07CF9
	mov	dx, word ptr es:[di+GE_NUMBER]	;@07CFB
@@4:	cmp	cx, dx	;@07CFF
@@5:	pop	cx	;@07D01
	pop	dx	;@07D02
	jne	@@6	;@07D03
	cmp	bx, dx	;@07D05
	jne	@@6	;@07D07
	cmp	ax, cx	;@07D09
	je	@@7	;@07D0B
@@6:	lahf	;@07D0D
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@07D0E
	sahf	;@07D12
	pop	si	;@07D13
	pop	di	;@07D14
	pop	dx	;@07D15
	pop	cx	;@07D16
	pop	bx	;@07D17
	pop	ax	;@07D18
	ret	;@07D19
@@7:	pop	si	;@07D1A
	pop	di	;@07D1B
	push	di	;@07D1C
	push	si	;@07D1D
	cmp	si, di	;@07D1E
	jmp	@@6	;@07D20
; COMPARE_PUBLIC_NAMES: the SORT comparison of the map's "Publics by Name": the two publics'
; names.
COMPARE_PUBLIC_NAMES:	push	ax	;@07D22
	push	bx	;@07D23
	push	cx	;@07D24
endif
	push	di	;@07D25
	push	si	;@07D26
	push	ds	;@07D27
	push	di	;@07D28
	and	di, 3	;@07D29
	shl	di, 1	;@07D2C
	shl	di, 1	;@07D2E
	shl	di, 1	;@07D30
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@07D32
	pop	di	;@07D36
	mov	di, word ptr es:[di+SY_NAME]	;@07D37
	push	si	;@07D3B
	and	si, 3	;@07D3C
	shl	si, 1	;@07D3F
	shl	si, 1	;@07D41
	shl	si, 1	;@07D43
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@07D45
	pop	si	;@07D49
	mov	si, word ptr es:[si+SY_NAME]	;@07D4A
	push	di	;@07D4E
	and	di, 3	;@07D4F
	shl	di, 1	;@07D52
	shl	di, 1	;@07D54
	shl	di, 1	;@07D56
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>	;@07D58
	pop	di	;@07D5C
	inc	di	;@07D5D
	inc	di	;@07D5E
	push	si	;@07D5F
	and	si, 3	;@07D60
	shl	si, 1	;@07D63
	shl	si, 1	;@07D65
	shl	si, 1	;@07D67
	LOADSEG	ds, <si+NAME_POOL_SEGMENTS>	;@07D69
	pop	si	;@07D6D
	inc	si	;@07D6E
	inc	si	;@07D6F
	lodsb	;@07D70
	cmp	al, byte ptr es:[di]	;@07D71
	lahf	;@07D74
	jbe	@@1	;@07D75
	mov	al, byte ptr es:[di]	;@07D77
@@1:	inc	di	;@07D7A
	mov	cl, al	;@07D7B
	xor	ch, ch	;@07D7D
@@2:	lodsb	;@07D7F
	mov	bl, byte ptr es:[di]	;@07D80
	inc	di	;@07D83
	or	al, 20h	;@07D84
	or	bl, 20h	;@07D86
	cmp	al, bl	;@07D89
	jne	@@3	;@07D8B
	loop	@@2	;@07D8D
	sahf	;@07D8F
@@3:	pop	ds	;@07D90
	lahf	;@07D91
	LOADTAB	es, <SORT_LIST_SEG>	;@07D92
	sahf	;@07D96
	pop	si	;@07D97
	pop	di	;@07D98
	pop	cx	;@07D99
	pop	bx	;@07D9A
	pop	ax	;@07D9B
	ret	;@07D9C
; BUILD_PUBLIC_LIST: refill the sort list (7BCh/7BEh) with the public symbols of linked modules
; (and, for NE output, referenced imports), for the sorts that follow.
BUILD_PUBLIC_LIST:	push	si	;@07D9D
	push	di	;@07D9E
	mov	word ptr ds:[SORT_LIST_END], 0	;@07D9F
	sub	si, si	;@07DA5
	push	si	;@07DA7
	mov	bx, SYMBOL_POOL0_FREE-2	;@07DA8
	JMPN	@@7	;@07DAB
@@1:	mov	bx, word ptr es:[si+SY_IMPORT]	;@07DAD
	LOADTAB	es, <IMPORT_TABLE_SEG>	;@07DB1
	cmp	word ptr es:[bx+IMP_REFERENCED], 0	;@07DB5
	jne	@@4	;@07DBA
	jmp	short @@6	;@07DBC
@@2:	push	bx	;@07DBE
	push	si	;@07DBF
	and	si, 3	;@07DC0
	shl	si, 1	;@07DC3
	shl	si, 1	;@07DC5
	shl	si, 1	;@07DC7
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@07DC9
	pop	si	;@07DCD
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@07DCE
	je	@@3	;@07DD3
	test	byte ptr es:[si+SY_FLAGS], 20h	;@07DD5
	jne	@@1	;@07DDA
@@3:	test	byte ptr es:[si+SY_FLAGS], 14h	;@07DDC
	jne	@@6	;@07DE1
	mov	bx, word ptr es:[si+SY_IMPORT]	;@07DE3
	cmp	bx, -1	;@07DE7
	je	@@6	;@07DEA
	push	bx	;@07DEC
	and	bx, 3	;@07DED
	shl	bx, 1	;@07DF0
	shl	bx, 1	;@07DF2
	shl	bx, 1	;@07DF4
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@07DF6
	pop	bx	;@07DFA
	cmp	word ptr es:[bx+MD_LINK_ORDER], 2	;@07DFB
	jb	@@6	;@07E00
@@4:	mov	di, 2	;@07E02
	push	di	;@07E05
	mov	di, SORT_LIST_END-2	;@07E06
	call	POOL_ALLOC	;@07E09
	jae	@@5	;@07E0C
	call	TABLE_OVERFLOW	;@07E0E
@@5:	mov	word ptr es:[di], si	;@07E11
@@6:	pop	bx	;@07E14
	add	si, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@07E15
@@7:	cmp	si, word ptr [bx+PL_FREE]	;@07E19
	jb	@@2	;@07E1C
	cmp	bx, SYMBOL_POOL2_FREE-2	;@07E1E
	ja	@@8	;@07E22
	add	bx, 8	;@07E24
	pop	si	;@07E27
	inc	si	;@07E28
	push	si	;@07E29
	jmp	@@7	;@07E2A
@@8:	pop	si	;@07E2C
	pop	di	;@07E2D
	pop	si	;@07E2E
	ret	;@07E2F
; PUBLIC_ADDRESS: the address of the public at ES:SI: AX its frame, CX the offset's low word, BX its
; high word, DL its SY_FLAGS, DH 0. The frame is the GE_PARAGRAPH (GE_NUMBER for a new exe) of its
; segment's frame, through SG_STUB_SEGMENT for an overlay public; for an absolute public
; (SYF_ABSOLUTE) its SY_SEGMENT frame; for a segment of alignment 0 its SG_ABS_FRAME, with DH = 1.
; All of AX, BX, CX, DX zero for an imported public (SYF_IMPORTED).
PUBLIC_ADDRESS:	xor	ax, ax	;@07E30
	cwd	;@07E32
	test	byte ptr es:[si+SY_FLAGS], 20h	;@07E33
	je	@@1	;@07E38
	mov	cx, ax	;@07E3A
	mov	bx, ax	;@07E3C
	ret	;@07E3E
@@1:	push	si	;@07E3F
	mov	cx, word ptr es:[si+SY_OFFSET]	;@07E40
ifdef	IDE
	sub	bx, bx	;+6CD8
else
	mov	bx, word ptr es:[si+SY_OFFSET+2]	;@07E44
endif
	mov	dl, byte ptr es:[si+SY_FLAGS]	;@07E48
	mov	si, word ptr es:[si]	;@07E4C
	test	dl, 2	;@07E4F
	jne	@@5	;@07E52
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@07E54
	cmp	word ptr es:[si+SG_STUB_SEGMENT], -1	;@07E58
	je	@@2	;@07E5D
	mov	si, word ptr es:[si+SG_STUB_SEGMENT]	;@07E5F
@@2:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@07E63
	mov	al, byte ptr es:[si+SD_ACBP]	;@07E67
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@07E6B
	mov	si, word ptr es:[si]	;@07E6F
	test	al, 0E0h	;@07E72
	je	@@4	;@07E74
	LOADTAB	es, <GROUP_TABLE_SEG>	;@07E76
	mov	ax, word ptr es:[si+GE_PARAGRAPH]	;@07E7A
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@07E7E
	je	@@3	;@07E83
	mov	ax, word ptr es:[si+GE_NUMBER]	;@07E85
@@3:	pop	si	;@07E89
	ret	;@07E8A
@@4:	mov	dh, 1	;@07E8B
@@5:	mov	ax, si	;@07E8D
	jmp	@@3	;@07E8F
; MAP_PUBLICS: the publics of the map, by name and by value ("idle" for unused ones).
MAP_PUBLICS:	call	BUILD_PUBLIC_LIST	;@07E91
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@07E94
	call PUT_INLINE	;@07E98
	db	'!  Address         Publics by Name'	;@07E9B
ifdef	IDE
	mov	bp, 6B7Fh	;+6D67
else
	mov	bp, offset COMPARE_PUBLIC_NAMES	;@07EBD
endif
	call	@@1	;@07EC0
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@07EC3
	call PUT_INLINE	;@07EC7
	db	'"  Address         Publics by Value'	;@07ECA
	mov	bp, offset COMPARE_PUBLIC_VALUES	;@07EED
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@07EF0
	je	@@1	;@07EF5
	mov	bp, offset COMPARE_VALUES_3	;@07EF7
endif
	call	@@1	;@07EFA
	ret	;@07EFD
@@1:	push	di	;@07EFE
	mov	cx, word ptr ds:[SORT_LIST_END]	;@07EFF
	LOADTAB	es, <SORT_LIST_SEG>	;@07F03
	call	SORT	;@07F07
	pop	di	;@07F0A
	call PUT_NEWLINE	;@07F0B
	call PUT_NEWLINE	;@07F0E
	sub	bx, bx	;@07F11
	jmp	short @@7	;@07F13
@@2:	mov	al, 20h	;@07F15
	call PUT_CHAR	;@07F17
	LOADTAB	es, <SORT_LIST_SEG>	;@07F1A
	mov	si, word ptr es:[bx]	;@07F1E
	push	bx	;@07F21
	push	si	;@07F22
	and	si, 3	;@07F23
	shl	si, 1	;@07F26
	shl	si, 1	;@07F28
	shl	si, 1	;@07F2A
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@07F2C
	pop	si	;@07F30
	push	word ptr es:[si+SY_NAME]	;@07F31
	call	PUBLIC_ADDRESS	;@07F35
	call PUT_HEX_WORD	;@07F38
	mov	al, 3Ah	;@07F3B
	call PUT_CHAR	;@07F3D
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@07F40
	je	@@3	;@07F45
	xchg	ax, bx	;@07F47
	call PUT_HEX_DIGIT	;@07F48
endif
@@3:	xchg	ax, cx	;@07F4B
	call PUT_HEX_WORD	;@07F4C
	cmp	byte ptr ds:[MAP_DETAILED_SEGMENTS], 1	;@07F4F
	jne	@@4	;@07F54
	test	dl, 1	;@07F56
	jne	@@4	;@07F59
	call PUT_INLINE	;@07F5B
	db	7, ' idle  '	;@07F5E
	jmp	short @@6	;@07F66
@@4:	test	dl, 2	;@07F68
	jne	@@5	;@07F6B
	call PUT_INLINE	;@07F6D
	db	7, '       '	;@07F70
	jmp	short @@6	;@07F78
@@5:	call PUT_INLINE	;@07F7A
	db	7, '  Abs  '	;@07F7D
@@6:	pop	si	;@07F85
	call PUT_SYMBOL_NAME	;@07F86
	call PUT_NEWLINE	;@07F89
	pop	bx	;@07F8C
	add	bx, 2	;@07F8D
@@7:	cmp	bx, word ptr ds:[SORT_LIST_END]	;@07F90
	jae	@@8	;@07F94
	jmp	@@2	;@07F96
@@8:	call PUT_NEWLINE	;@07F99
	mov	word ptr ds:[OUTPUT_POINTER], di	;@07F9C
	ret	;@07FA0
; PUT_SEGTABLE_ENTRY: put the 8-byte entry at 695h in the segment table, and its address in the
; relocation table.
PUT_SEGTABLE_ENTRY:	push	si	;@07FA1
	push	di	;@07FA2
	push	ax	;@07FA3
	push	bx	;@07FA4
	push	cx	;@07FA5
	push	dx	;@07FA6
	mov	cl, 3	;@07FA7
	dec	ax	;@07FA9
	shl	ax, cl	;@07FAA
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@07FAC
	mov	bx, word ptr ds:[EXEINFO_SEGMENT]	;@07FB0
	mov	dx, word ptr es:[bx+SG_OFFSET]	;@07FB4
	mov	cl, 4	;@07FB8
	shr	dx, cl	;@07FBA
	mov	bx, word ptr es:[bx]	;@07FBC
	LOADTAB	es, <GROUP_TABLE_SEG>	;@07FBF
	add	dx, word ptr es:[bx+GE_PARAGRAPH]	;@07FC3
	mov	word ptr ds:[RELOCATION_ITEM], ax	;@07FC7
	mov	word ptr ds:[RELOCATION_ITEM+2], dx	;@07FCA
	xchg	ax, cx	;@07FCE
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@07FCF
	mov	ax, 8	;@07FD3
	mov	si, SEGTABLE_ENT_FRAME	;@07FD6
	call	IMAGE_PUT_BUFFER	;@07FD9
	inc	word ptr ds:[EXE_RELOC_COUNT]	;@07FDC
	mov	ax, word ptr ds:[RELOC_FILE_POS]	;@07FE0
	mov	dx, word ptr ds:[RELOC_FILE_POS+2]	;@07FE3
	mov	cx, 4	;@07FE7
	add	word ptr ds:[RELOC_FILE_POS], cx	;@07FEA
	adc	word ptr ds:[RELOC_FILE_POS+2], 0	;@07FEE
	mov	si, RELOCATION_ITEM	;@07FF3
	call	IMAGE_WRITE	;@07FF6
	pop	dx	;@07FF9
	pop	cx	;@07FFA
	pop	bx	;@07FFB
	pop	ax	;@07FFC
	pop	di	;@07FFD
	pop	si	;@07FFE
	ret	;@07FFF
; SEGTABLE_ENTRY: the overlay manager's segment table entry of the frame entry DI (ES =
; GROUP_TABLE_SEG): its paragraph, start offset (GE_FRAME_OFFSET), end offset (start nibble +
; GE_SIZE) and flags (1 kind 1 or 2, code or stub; 2 a stub frame ending at 20h or later; 4 kind
; FEh, an extra frame), written as entry GE_NUMBER by PUT_SEGTABLE_ENTRY.
SEGTABLE_ENTRY:	push	si	;@08000
	push	di	;@08001
	mov	ax, word ptr es:[di+GE_PARAGRAPH]	;@08002
	mov	word ptr ds:[SEGTABLE_ENT_FRAME], ax	;@08006
	mov	ax, word ptr es:[di+GE_FRAME_OFFSET]	;@08009
	mov	word ptr ds:[SEGTABLE_ENT_MIN_OFFSET], ax	;@0800D
	mov	si, 0Fh	;@08010
	and	si, ax	;@08013
	add	si, word ptr es:[di+GE_SIZE]	;@08015
	mov	word ptr ds:[SEGTABLE_ENT_MAX_OFFSET], si	;@08019
	sub	dx, dx	;@0801D
	mov	cl, byte ptr es:[di+GE_KIND]	;@0801F
	cmp	cl, 0FEh	;@08023
	jne	@@1	;@08026
	or	dx, 4	;@08028
@@1:	cmp	cl, 0	;@0802B
	jle	@@2	;@0802E
	or	dx, 1	;@08030
	cmp	cl, 2	;@08033
	jl	@@2	;@08036
	cmp	si, 20h	;@08038
	jb	@@2	;@0803B
	or	dx, 2	;@0803D
@@2:	mov	word ptr ds:[SEGTABLE_ENT_FLAGS], dx	;@08040
	mov	ax, word ptr es:[di+GE_NUMBER]	;@08044
	call	PUT_SEGTABLE_ENTRY	;@08048
	pop	di	;@0804B
	pop	si	;@0804C
	ret	;@0804D
; WRITE_PROGRAM_NAME: write 12 bytes of the output file's name from after its last backslash at
; __EXENAME__ in _EXEINFO_; with __EXEDATE__ also today's date from DOS (EXE_DATE_MONTH_DAY,
; EXE_DATE_YEAR, 4 bytes) at __EXEDATE__.
WRITE_PROGRAM_NAME:	mov	bx, word ptr ds:[EXENAME_NAME]	;@0804E
	push	bx	;@08052
	and	bx, 3	;@08053
	shl	bx, 1	;@08056
	shl	bx, 1	;@08058
	shl	bx, 1	;@0805A
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@0805C
	pop	bx	;@08060
	mov	cx, word ptr es:[bx+SY_OFFSET]	;@08061
	mov	si, word ptr ds:[EXEINFO_SEGMENT]	;@08065
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@08069
	mov	si, word ptr es:[si]	;@0806D
	LOADTAB	es, <GROUP_TABLE_SEG>	;@08070
	mov	dx, word ptr es:[si+GE_PARAGRAPH]	;@08074
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@08078
	push	dx	;@0807C
	push	ds	;@0807D
	mov	si, word ptr ds:[OUTPUT_NAME_LIST]	;@0807E
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@08082
	mov	di, ds	;@08086
	mov	ds, word ptr [bx]	;@08088
	push	bx	;@0808A
	lea	si, [si+2]	;@0808B
	cld	;@0808E
@@1:	mov	bx, si	;@0808F
@@2:	lodsb	;@08091
	cmp	al, 5Ch	;@08092
	je	@@1	;@08094
	or	al, al	;@08096
	jne	@@2	;@08098
	mov	si, bx	;@0809A
	mov	ax, 0Ch	;@0809C
	pop	bx	;@0809F
	pop	ds	;@080A0
	call	IMAGE_PUT	;@080A1
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 8	;@080A4
	je	@@4	;@080AA
	mov	ah, 2Ah	;@080AC
	int	21h	;@080AE
	mov	word ptr ds:[EXE_DATE_MONTH_DAY], dx	;@080B0
	mov	word ptr ds:[EXE_DATE_YEAR], cx	;@080B4
	mov	bx, word ptr ds:[EXEDATE_NAME]	;@080B8
	push	bx	;@080BC
	and	bx, 3	;@080BD
	shl	bx, 1	;@080C0
	shl	bx, 1	;@080C2
	shl	bx, 1	;@080C4
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@080C6
	pop	bx	;@080CA
	mov	cx, word ptr es:[bx+SY_OFFSET]	;@080CB
	pop	dx	;@080CF
	mov	ax, 4	;@080D0
	mov	si, EXE_DATE_MONTH_DAY	;@080D3
	call	IMAGE_PUT_BUFFER	;@080D6
@@3:	ret	;@080D9
@@4:	add	sp, 2	;@080DA
	jmp	@@3	;@080DD
; WRITE_OVERLAY_TABLES: fill in the overlay manager's segment table (an entry for each
; resident segment) and the program's file name, as PREPARE_OVERLAY_TABLES asked.
WRITE_OVERLAY_TABLES:	cmp	word ptr ds:[WANT_SEGMENT_TABLE], 1	;@080DF
	je	@@1	;@080E4
	cmp	word ptr ds:[WANT_PROGRAM_NAME], 1	;@080E6
	je	@@4	;@080EB
	ret	;@080ED
@@1:	mov	bx, word ptr ds:[EXEINFO_SEGMENT]	;@080EE
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@080F2
	mov	ax, word ptr es:[bx+SG_OFFSET]	;@080F6
	mov	bx, word ptr es:[bx]	;@080FA
	LOADTAB	es, <GROUP_TABLE_SEG>	;@080FD
	mov	dx, word ptr es:[bx+GE_PARAGRAPH]	;@08101
	mov	cl, 4	;@08105
	shr	ax, cl	;@08107
	add	dx, ax	;@08109
	mov	word ptr ds:[SEGTABLE_PARAGRAPH], dx	;@0810B
	sub	si, si	;@0810F
	jmp	short @@3	;@08111
@@2:	LOADTAB	es, <GROUP_TABLE_SEG>	;@08113
	cmp	byte ptr es:[si+GE_KIND], 3	;@08117
	jge	@@4	;@0811C
	mov	di, si	;@0811E
	call	SEGTABLE_ENTRY	;@08120
	add	si, 14h	;@08123
@@3:	cmp	si, word ptr ds:[GROUP_TABLE_END]	;@08126
	jb	@@2	;@0812A
@@4:	cmp	word ptr ds:[WANT_PROGRAM_NAME], 1	;@0812C
	jne	@@5	;@08131
	call	WRITE_PROGRAM_NAME	;@08133
@@5:	ret	;@08136
; WRITE_OVERLAY_WORD: the word at 47Ch at the address 476h:478h, when there is one.
WRITE_OVERLAY_WORD:	mov	dx, word ptr ds:[OVRTRAP_FRAME]	;@08137
	cmp	dx, -1	;@0813B
	je	@@1	;@0813E
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@08140
	mov	cx, word ptr ds:[OVRTRAP_OFFSET]	;@08144
	mov	ax, 2	;@08148
	mov	si, OVERLAY_INT_INSTRUCTION	;@0814B
	call	IMAGE_PUT_BUFFER	;@0814E
@@1:	ret	;@08151
; OVERLAY_STUB_HEADER: write the 32-byte header (670h-68Fh) at the start of the stub segment of the
; overlay frame BX (DI its first segment): INT 3Fh, the overlay's offset from the first overlay
; (OVERLAY_STUB_FRAME), its size, its relocation bytes, and how many 5-byte stub entries follow.
OVERLAY_STUB_HEADER:	push	ax	;@08152
	push	bx	;@08153
	push	cx	;@08154
	push	dx	;@08155
	push	di	;@08156
	push	si	;@08157
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@08158
	mov	si, word ptr es:[di+SG_STUB_SEGMENT]	;@0815C
	mov	si, word ptr es:[si]	;@08160
	LOADTAB	es, <GROUP_TABLE_SEG>	;@08163
	mov	ax, word ptr es:[bx+GE_PARAGRAPH]	;@08167
	mov	cl, byte ptr es:[bx+GE_PARAGRAPH_HI]	;@0816B
	mov	ch, 0	;@0816F
	sub	ax, word ptr ds:[OVERLAY_STUB_FRAME]	;@08171
	sbb	cl, ch	;@08175
	mov	ch, 4	;@08177
@@1:	shl	ax, 1	;@08179
	rcl	cl, 1	;@0817B
	dec	ch	;@0817D
	jne	@@1	;@0817F
	mov	word ptr ds:[STUB_OVERLAY_FILE_POS], ax	;@08181
	mov	word ptr ds:[STUB_OVERLAY_FILE_POS+2], cx	;@08184
	mov	ax, word ptr es:[bx+GE_SIZE]	;@08188
	mov	word ptr ds:[STUB_CODE_SIZE], ax	;@0818C
	mov	ax, word ptr es:[bx+GE_RELOC_COUNT]	;@0818F
	shl	ax, 1	;@08193
	mov	word ptr ds:[STUB_FIXUP_BYTES], ax	;@08195
	mov	ax, word ptr es:[si+GE_SIZE]	;@08198
	sub	ax, 20h	;@0819C
	mov	cx, 5	;@0819F
	sub	dx, dx	;@081A2
	div	cx	;@081A4
	mov	word ptr ds:[STUB_ENTRY_COUNT], ax	;@081A6
	mov	dx, word ptr es:[si+GE_PARAGRAPH]	;@081A9
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@081AD
	sub	cx, cx	;@081B1
	mov	ax, 20h	;@081B3
	mov	si, STUB_HEADER_INT3F	;@081B6
	call	IMAGE_PUT_BUFFER	;@081B9
	pop	si	;@081BC
	pop	di	;@081BD
	pop	dx	;@081BE
	pop	cx	;@081BF
	pop	bx	;@081C0
	pop	ax	;@081C1
	ret	;@081C2
; OVERLAY_STUB_ENTRIES: a 5-byte stub entry (an INT 3Fh and the offset) for each public of the
; overlay.
OVERLAY_STUB_ENTRIES:	push	ax	;@081C3
	push	bx	;@081C4
	push	cx	;@081C5
	push	dx	;@081C6
	push	di	;@081C7
	push	si	;@081C8
	mov	byte ptr ds:[STUB_ENTRY_ZERO], 0	;@081C9
	mov	bx, word ptr ds:[OVERLAY_INT_INSTRUCTION]	;@081CE
	mov	word ptr ds:[STUB_ENTRY_INT3F], bx	;@081D2
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@081D6
	mov	si, word ptr es:[di+SG_STUB_SEGMENT]	;@081DA
	mov	di, word ptr es:[si]	;@081DE
	mov	si, word ptr es:[si+SG_PUBLICS]	;@081E1
	LOADTAB	es, <GROUP_TABLE_SEG>	;@081E5
	mov	dx, word ptr es:[di+GE_PARAGRAPH]	;@081E9
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@081ED
@@1:	cmp	si, -1	;@081F1
	je	@@2	;@081F4
	push	si	;@081F6
	and	si, 3	;@081F7
	shl	si, 1	;@081FA
	shl	si, 1	;@081FC
	shl	si, 1	;@081FE
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@08200
	pop	si	;@08204
	push	word ptr es:[si+SY_NEXT_IN_SEGMENT]	;@08205
	mov	ax, word ptr es:[si+SY_OFFSET]	;@08209
	mov	word ptr ds:[STUB_ENTRY_OFFSET], ax	;@0820D
	mov	cx, word ptr es:[si+SY_STUB_OFFSET]	;@08210
	mov	ax, 5	;@08214
	mov	si, STUB_ENTRY_INT3F	;@08217
	call	IMAGE_PUT_BUFFER	;@0821A
	pop	si	;@0821D
	jmp	@@1	;@0821E
@@2:	pop	si	;@08220
	pop	di	;@08221
	pop	dx	;@08222
	pop	cx	;@08223
	pop	bx	;@08224
	pop	ax	;@08225
	ret	;@08226
; OVERLAY_DATA_SIZE: DX:AX = the bytes from the first overlay (FIRST_OVERLAY_SEGMENT, 16 *
; GE_PARAGRAPH) to the end of the image (IMAGE_SIZE), rounded up to a paragraph; 0 with no overlays.
OVERLAY_DATA_SIZE:	push	bx	;@08227
	push	cx	;@08228
	mov	bx, word ptr ds:[FIRST_OVERLAY_SEGMENT]	;@08229
	cmp	bx, -1	;@0822D
	jne	@@1	;@08230
	sub	ax, ax	;@08232
	cwd	;@08234
	jmp	short @@2	;@08235
@@1:	LOADTAB	es, <GROUP_TABLE_SEG>	;@08237
	mov	ax, 10h	;@0823B
	mul	word ptr es:[bx+GE_PARAGRAPH]	;@0823E
	xchg	ax, bx	;@08242
	mov	cx, dx	;@08243
	mov	dx, word ptr ds:[IMAGE_SIZE+2]	;@08245
	mov	ax, word ptr ds:[IMAGE_SIZE]	;@08249
	sub	ax, bx	;@0824C
	sbb	dx, cx	;@0824E
	add	ax, 0Fh	;@08250
	adc	dx, 0	;@08253
	and	al, 0F0h	;@08256
@@2:	pop	cx	;@08258
	pop	bx	;@08259
	ret	;@0825A
; WRITE_FBOV_HEADER: build the 14-byte header at 662h ('FBOV', the overlay data's size
; (OVERLAY_DATA_SIZE), the segment table's file offset and its entry count, 0 and 0 with no table)
; and write it at FBOV_HEADER_PARAGRAPH.
WRITE_FBOV_HEADER:	push	si	;@0825B
	push	di	;@0825C
	mov	di, OVERLAY_ENTRY_LOCATION+2	;@0825D
	mov	word ptr [di], 4246h	;@08260
	mov	word ptr [di+2], 564Fh	;@08264
	call	OVERLAY_DATA_SIZE	;@08269
	mov	word ptr [di+4], ax	;@0826C
	mov	word ptr [di+6], dx	;@0826F
	mov	dx, word ptr ds:[SEGTABLE_PARAGRAPH]	;@08272
	cmp	dx, -1	;@08276
	jne	@@1	;@08279
	sub	ax, ax	;@0827B
	cwd	;@0827D
	sub	cx, cx	;@0827E
	jmp	short @@3	;@08280
@@1:	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@08282
	mov	ax, 10h	;@08286
	mul	dx	;@08289
	mov	bx, word ptr ds:[FIRST_OVERLAY_SEGMENT]	;@0828B
	cmp	bx, -1	;@0828F
	je	@@2	;@08292
	LOADTAB	es, <GROUP_TABLE_SEG>	;@08294
	mov	cx, word ptr es:[bx+GE_NUMBER]	;@08298
	dec	cx	;@0829C
	jmp	short @@3	;@0829D
@@2:	mov	cx, word ptr ds:[NE_SEGMENT_COUNT]	;@0829F
@@3:	mov	word ptr [di+8], ax	;@082A3
	mov	word ptr [di+0Ah], dx	;@082A6
	mov	word ptr [di+0Ch], cx	;@082A9
	mov	ax, 0Eh	;@082AC
	xor	cx, cx	;@082AF
	mov	dx, word ptr ds:[FBOV_HEADER_PARAGRAPH]	;@082B1
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@082B5
	mov	si, OVERLAY_ENTRY_LOCATION+2	;@082B9
	call	IMAGE_PUT_BUFFER	;@082BC
	pop	di	;@082BF
	pop	si	;@082C0
	ret	;@082C1
; WRITE_OVERLAY_STUBS: for each overlay frame from FIRST_OVERLAY_SEGMENT on, its stub header and
; stub entries; then the FBOV header, which is also written with no overlays when the overlay
; manager's segment table is wanted (WANT_SEGMENT_TABLE).
WRITE_OVERLAY_STUBS:	push	si	;@082C2
	push	di	;@082C3
	mov	bx, word ptr ds:[FIRST_OVERLAY_SEGMENT]	;@082C4
	cmp	bx, -1	;@082C8
	jne	@@1	;@082CB
	cmp	word ptr ds:[WANT_SEGMENT_TABLE], 1	;@082CD
	je	@@3	;@082D2
	jmp	short @@4	;@082D4
@@1:	push	ds	;@082D6
	pop	es	;@082D7
	xor	ax, ax	;@082D8
	mov	cx, 20h	;@082DA
	mov	di, STUB_HEADER_INT3F	;@082DD
	rep stosb	;@082E0
	mov	ax, word ptr ds:[OVERLAY_INT_INSTRUCTION]	;@082E2
	mov	word ptr ds:[STUB_HEADER_INT3F], ax	;@082E5
	LOADTAB	es, <GROUP_TABLE_SEG>	;@082E8
	mov	ax, word ptr es:[bx+GE_PARAGRAPH]	;@082EC
	mov	word ptr ds:[OVERLAY_STUB_FRAME], ax	;@082F0
@@2:	mov	di, word ptr es:[bx+GE_FIRST_SEGMENT]	;@082F3
	call	OVERLAY_STUB_HEADER	;@082F7
	call	OVERLAY_STUB_ENTRIES	;@082FA
	add	bx, 14h	;@082FD
	cmp	bx, word ptr ds:[GROUP_TABLE_END]	;@08300
	jae	@@3	;@08304
	LOADTAB	es, <GROUP_TABLE_SEG>	;@08306
	jmp	@@2	;@0830A
@@3:	call	WRITE_FBOV_HEADER	;@0830C
@@4:	pop	di	;@0830F
	pop	si	;@08310
	ret	;@08311
; OPEN_MAP_FILE: create the map file (unless /x), its handle in [MAP_FILE_HANDLE].
OPEN_MAP_FILE:	cmp	byte ptr ds:[MAP_FILE_WANTED], 1	;@08312
	jne	@@1	;@08317
	push	ds	;@08319
	mov	dx, word ptr ds:[MAP_NAME_LIST]	;@0831A
ifndef	IDE
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0831E
	mov	ds, word ptr [bx]	;@08322
endif
	add	dx, 2	;@08324
ifndef	IDE
	mov	ah, 3Ch	;@08327
	xor	cx, cx	;@08329
endif
ifdef	IDE
	call	CREATE_FILE	;+7238
else
	call	OPEN_FILE	;@0832B
endif
	pop	ds	;@0832E
	mov	word ptr ds:[MAP_FILE_HANDLE], ax	;@0832F
@@1:	ret	;@08332
; PREDEFINE_NAMES: hash the linker's own names from the table at cs:58B6h (1Ch PN entries), each
; name entry into its PN_VARIABLE: the segment, class and group names (CODE, DGROUP, BSS, STACK,
; _TEXT, ...; flag 80h), the floating-point fixup names FIARQQ...FJCRQQ, WEP and __WEP. Then
; rewrite the text of the '????' entry (OVERLAY_CLASS_NAME) as ':OVY' (inferred: so that no
; object's class name can match it).
ifdef	TLINKX
; PREDEFINE_NAMES: hash the linker's own names from the table at 197h:11Eh (1Ch PN entries), each
; name entry into its PN_VARIABLE: the segment, class and group names (CODE, DGROUP, BSS, STACK,
; _TEXT, ...; flag 80h), the floating-point fixup names FIARQQ...FJCRQQ, WEP and __WEP. Then
; rewrite the text of the '????' entry (OVERLAY_CLASS_NAME) as ':OVY' (inferred: so that no
; object's class name can match it).
PREDEFINE_NAMES:	mov	di, 11Eh	;=08165
else
PREDEFINE_NAMES:	mov	di, offset PREDEFINED_NAMES	;@08333
endif
ifdef	IDE
	mov	cx, 1Bh	;+7243
else
	mov	cx, 1Ch	;@08336
endif
ifdef	TLINKX
	mov	ax, 197h	;=0816B
	mov	es, ax	;=0816E
else
	push	cs	;@08339
	pop	es	;@0833A
endif
@@1:	mov	si, word ptr es:[di]	;@0833B
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0833E
	push	cx	;@08342
	push	di	;@08343
	mov	ah, byte ptr es:[di+PN_FLAGS]	;@08344
	call	HASH_NAME	;@08348
	pop	di	;@0834B
	pop	cx	;@0834C
ifdef	TLINKX
	mov	ax, 197h	;=08182
	mov	es, ax	;=08185
else
	push	cs	;@0834D
	pop	es	;@0834E
endif
	mov	si, word ptr es:[di+PN_VARIABLE]	;@0834F
	mov	word ptr [si], bx	;@08353
	dec	cx	;@08355
	je	@@2	;@08356
	add	di, 5	;@08358
	jmp	@@1	;@0835B
@@2:	mov	bx, word ptr ds:[OVERLAY_CLASS_NAME]	;@0835D
	push	bx	;@08361
	and	bx, 3	;@08362
	shl	bx, 1	;@08365
	shl	bx, 1	;@08367
	shl	bx, 1	;@08369
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@0836B
	pop	bx	;@0836F
	mov	word ptr es:[bx+NM_TEXT], 4F3Ah	;@08370
	mov	word ptr es:[bx+NM_TEXT+2], 5956h	;@08376
	ret	;@0837C
; DEFINE_EDATA_END: under DOSSEG order with DGROUP defined, give `_edata` and `_end`, when they are
; referenced but undefined (SYF_EXTERNAL), offset 0 in EDATA_SEGMENT and END_SEGMENT, clearing
; SYF_EXTERNAL.
ifdef	IDE
; CHECK_IMAGE_SIZE: (at the place of DEFINE_EDATA_END) an image above LP_IMAGE_LIMIT is message 3, "Out of memory".
DEFINE_EDATA_END:	push	ax	;+7291
	push	cx	;+7292
	push	dx	;+7293
	mov	dx, word ptr ds:[LP_IMAGE_LIMIT+2]	;+7294
	mov	ax, word ptr ds:[LP_IMAGE_LIMIT]	;+7298
	mov	cx, dx	;+729B
	or	cx, ax	;+729D
	je	@@1	;+729F
	cmp	word ptr ds:[IMAGE_SIZE+2], dx	;+72A1
	ja	@@2	;+72A5
	jb	@@1	;+72A7
	cmp	word ptr ds:[IMAGE_SIZE], ax	;+72A9
	ja	@@2	;+72AD
@@1:	pop	dx	;+72AF
	pop	cx	;+72B0
	pop	ax	;+72B1
	ret	;+72B2
@@2:	mov	ax, M_OUT_OF_MEMORY	;+72B3
	push	ax	;+72B6
	xor	cx, cx	;+72B7
	push	cx	;+72B9
	call	FATAL	;+72BA
LINK:	mov	word ptr ds:[TABLES_SEGMENT_WORD], ds	;+72BD
	mov	word ptr ds:[CODE_SEGMENT_WORD], cs	;+72C1
else
DEFINE_EDATA_END:	push	bp	;@0837D
	mov	bp, sp	;@0837E
	cmp	byte ptr ds:[DOSSEG_ORDER], 1	;@08380
	jne	@@2	;@08385
	cmp	word ptr ds:[DGROUP_ENTRY], -1	;@08387
	je	@@2	;@0838C
ifdef	TLINKX
	mov	si, 0C9h	;=081C6
else
	mov	si, offset BUILTIN_NAMES+0E1h	;@0838E
endif
	mov	ah, 0	;@08391
ifdef	TLINKX
	mov	bx, 197h	;=081CB
	mov	word ptr ds:[HASH_NAME_SEGMENT], bx	;=081CE
else
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;@08393
endif
	call	FIND_NAME	;@08397
	jb	@@1	;@0839A
	push	bx	;@0839C
	and	bx, 3	;@0839D
	shl	bx, 1	;@083A0
	shl	bx, 1	;@083A2
	shl	bx, 1	;@083A4
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@083A6
	pop	bx	;@083AA
	test	byte ptr es:[bx+SY_FLAGS], 10h	;@083AB
	je	@@1	;@083B0
	mov	si, word ptr ds:[EDATA_SEGMENT]	;@083B2
	cmp	si, -1	;@083B6
	je	@@1	;@083B9
	call	@@3	;@083BB
ifdef	TLINKX
@@1:	mov	si, 0D0h	;=081F9
else
@@1:	mov	si, offset BUILTIN_NAMES+0E8h	;@083BE
endif
	mov	ah, 0	;@083C1
ifdef	TLINKX
	mov	bx, 197h	;=081FE
	mov	word ptr ds:[HASH_NAME_SEGMENT], bx	;=08201
else
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;@083C3
endif
	call	FIND_NAME	;@083C7
	jb	@@2	;@083CA
	push	bx	;@083CC
	and	bx, 3	;@083CD
	shl	bx, 1	;@083D0
	shl	bx, 1	;@083D2
	shl	bx, 1	;@083D4
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@083D6
	pop	bx	;@083DA
	test	byte ptr es:[bx+SY_FLAGS], 10h	;@083DB
	je	@@2	;@083E0
	mov	si, word ptr ds:[END_SEGMENT]	;@083E2
	cmp	si, -1	;@083E6
	je	@@2	;@083E9
	call	@@3	;@083EB
@@2:	mov	sp, bp	;@083EE
	pop	bp	;@083F0
	ret	;@083F1
@@3:	mov	word ptr es:[bx], si	;@083F2
	mov	word ptr es:[bx+SY_OFFSET], 0	;@083F5
	mov	word ptr es:[bx+SY_OFFSET+2], 0	;@083FB
	mov	al, 0EFh	;@08401
	and	byte ptr es:[bx+SY_FLAGS], al	;@08403
	ret	;@08407
; LINK: the link itself: pass 1 over the objects and libraries, the layout, pass 2,
; the map and the output file.
LINK:	mov	word ptr ds:[DS_SEGMENT_SLOT], ds	;@08408
	mov	word ptr ds:[LINKER_CODE_SEGMENT], cs	;@0840C
ifdef	TLINKX
	mov	word ptr ds:[BUILTIN_NAMES_SLOT], 197h	;=0824E
endif
	mov	al, byte ptr ds:[OVERLAYS_ENABLED]	;@08410
	or	al, byte ptr ds:[DEBUG_INFO_WANTED]	;@08413
	or	al, byte ptr ds:[NEW_EXE_OUTPUT]	;@08417
	or	byte ptr ds:[NO_EXT_DICTIONARY], al	;@0841B
	mov	word ptr ds:[COM_ENTRY_OFFSET], 0	;@0841F
endif
	mov	byte ptr ds:[LINK_ERROR_FLAGS], 0	;@08425
	cmp	word ptr ds:[OVERLAY_INT_INSTRUCTION], -1	;@0842A
	jne	@@1	;@0842F
	mov	word ptr ds:[OVERLAY_INT_INSTRUCTION], 3FCDh	;@08431
@@1:	push	ds	;@08437
	pop	es	;@08438
	xor	ax, ax	;@08439
	mov	di, EXE_HEADER	;@0843B
	mov	cx, 1Fh	;@0843E
	rep stosw	;@08441
	mov	word ptr ds:[EXE_INITIAL_CS], 0FFFFh	;@08443
	mov	di, NE_HEADER	;@08449
	mov	cx, 40h	;@0844C
	shr	cx, 1	;@0844F
	rep stosw	;@08451
	call	CHECK_DEBUG_REQUEST	;@08453
	mov	word ptr ds:[MODULE_TYPE_BASE], 0	;@08456
	mov	ax, 10h	;@0845C
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], ah	;@0845F
	je	@@2	;@08463
	push	ds	;@08465
	pop	es	;@08466
	mov	di, DEBUG_NAMES_POOL_SIZE-4	;@08467
	mov	cx, 28h	;@0846A
	xor	ax, ax	;@0846D
	rep stosw	;@0846F
	mov	word ptr ds:[MAX_MODULE_SCOPES], ax	;@08471
	mov	word ptr ds:[MAX_MODULE_CORRELATIONS], ax	;@08474
	mov	word ptr ds:[MAX_MODULE_LOCALS], ax	;@08477
	mov	word ptr ds:[DEBUG_TYPES_TOTAL], ax	;@0847A
	mov	di, COVERAGE_BUFFER_PTR	;@0847D
	mov	cx, 1Ah	;@08480
	rep stosb	;@08483
	mov	word ptr ds:[COVERAGE_OFFSET_INDEX], 1	;@08485
	mov	ax, 14h	;@0848B
@@2:	mov	word ptr ds:[SYMBOL_ENTRY_SIZE], ax	;@0848E
	sub	ax, ax	;@08491
	mov	word ptr ds:[DATA_RECORD_OFFSET+2], ax	;@08493
	mov	word ptr ds:[DATA_RECORD_32BIT], ax	;@08496
	mov	word ptr ds:[RECORD_IS_32BIT], ax	;@08499
	mov	word ptr ds:[FIXUP_TARGET_HIGH], ax	;@0849C
	call	INIT_POOLS	;@0849F
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@084A2
	jne	@@3	;@084A7
	mov	di, IMPORT_TABLE_END-2	;@084A9
	call	NEW_POOL	;@084AC
	mov	di, IMPORT_REF_POOL_SEGS-4	;@084AF
	call	INIT_LIST_POOLS	;@084B2
@@3:	mov	byte ptr ds:[PASS_TWO_FLAG], 0	;@084B5
	mov	byte ptr ds:[MODULE_NESTING], 0	;@084BA
	mov	byte ptr ds:[OVERLAYS_PRESENT], 0	;@084BF
	call	OPEN_MAP_FILE	;@084C4
	call SET_ALIGNMENT	;@084C7
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@084CA
	je	@@4	;@084CF
	mov	word ptr ds:[RELOC_ENTRY_SIZE], 8	;@084D1
	mov	word ptr ds:[RELOC_ENTRY_BUFFER], OVL_ENTRY_TYPE	;@084D7
	call READ_STUB	;@084DD
	jmp	short @@5	;@084E0
@@4:	mov	word ptr ds:[RELOC_ENTRY_SIZE], 2	;@084E2
	mov	word ptr ds:[RELOC_ENTRY_BUFFER], OVERLAY_ENTRY_LOCATION	;@084E8
@@5:	mov	word ptr ds:[MODULE_COMENT_FLAGS], 0	;@084EE
	call	PREDEFINE_NAMES	;@084F4
	mov	word ptr ds:[SKIPPED_RECORD_COUNT], 0	;@084F7
	mov	word ptr ds:[PASS_RECORD_TABLE], offset PASS1_RECORDS	;@084FD
	mov	byte ptr ds:[LINK_PHASE], 0	;@08503
	call	OVERLAY_OPTION_OFF	;@08508
	mov	ax, word ptr ds:[FILE_TABLE]	;@0850B
	mov	word ptr ds:[CURRENT_LIBRARY_ENTRY], ax	;@0850E
	mov	si, word ptr ds:[OBJ_FILE_LIST]	;@08511
	call	PROCESS_FILES	;@08515
	mov	byte ptr ds:[LINK_PHASE], 1	;@08518
	mov	si, word ptr ds:[LIBRARY_LIST]	;@0851D
	call	OVERLAY_OPTION_OFF	;@08521
	call	PROCESS_FILES	;@08524
	mov	word ptr ds:[CURRENT_LIBRARY_ENTRY], 0	;@08527
ifndef	IDE
	call	RELEASE_BUFFER	;@0852D
endif
ifdef	IDE
	mov	byte ptr ds:[NO_EXT_DICTIONARY], 2	;+73CD
else
	mov	byte ptr ds:[NO_EXT_DICTIONARY], 1	;@08530
endif
ifndef	IDE
	mov	byte ptr ds:[LINK_PHASE], 2	;@08535
	call	@@30	;@0853A
endif
	call	DEFINE_EXEINFO_SYMBOLS	;@0853D
	push	bx	;@08540
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]	;@08541
	les	di, dword ptr [bx+PL_FREE]	;@08545
	add	di, 18h	;@08548
	cmp	di, word ptr [bx]	;@0854B
	jbe	@@6	;@0854D
	call	POOL_ALLOC_CHAIN	;@0854F
	pop	bx	;@08552
	jae	@@7	;@08553
	call	TABLE_OVERFLOW	;@08555
@@6:	xchg	word ptr [bx+PL_FREE], di	;@08558
ifdef	IDE
	LOADSEG	es, <bx+4>	;+73F0
endif
	pop	bx	;@0855B
@@7:	stosw	;@0855C
	mov	ax, word ptr ds:[SEGDEF_TABLE_END]	;@0855D
	stosw	;@08560
	mov	ax, word ptr ds:[EXTERN_TABLE_END]	;@08561
	stosw	;@08564
	mov	ax, word ptr ds:[MODULE_GROUPS_END]	;@08565
	stosw	;@08568
	mov	ax, word ptr ds:[DEBUG_SCOPE_TABLE_END]	;@08569
	stosw	;@0856C
	mov	ax, 3	;@0856D
	stosw	;@08570
	mov	al, 0	;@08571
	stosw	;@08573
	stosw	;@08574
	stosb	;@08575
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@08576
	je	@@8	;@0857B
	call PROCESS_DEF_IMPORTS	;@0857D
	call RESOLVE_EXPORTS	;@08580
@@8:	call	PROCESS_MODULES	;@08583
	mov	ax, word ptr ds:[EXE_RELOC_COUNT]	;@08586
	mov	word ptr ds:[PASS1_RELOCATION_COUNT], ax	;@08589
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0858C
	jne	@@10	;@08591
	call BUILD_MODULE_REFS	;@08593
	and	ax, ax	;@08596
	je	@@9	;@08598
	inc	ax	;@0859A
@@9:	mov	word ptr ds:[NE_MODULE_REF_COUNT], ax	;@0859B
@@10:	cmp	byte ptr ds:[OVERLAYS_PRESENT], 1	;@0859E
	jne	@@11	;@085A3
	call	CHECK_OVR_PREPARE	;@085A5
@@11:	call	LINK_COMBINED_SEGMENTS	;@085A8
	LOADTAB	es, <SORT_LIST_SEG>	;@085AB
	mov	cx, word ptr ds:[SORT_LIST_END]	;@085AF
	mov	bp, offset COMPARE_SEGMENT_ORDER	;@085B3
	call	SORT	;@085B6
	call	CHECK_SEGMENT_SIZE	;@085B9
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@085BC
	jne	@@12	;@085C1
	call	APPLY_DEF_STACKSIZE	;@085C3
@@12:	mov	word ptr ds:[NE_SEGMENT_COUNT], 0	;@085C6
	call	ASSIGN_FRAMES	;@085CC
	mov	bx, word ptr ds:[DGROUP_NAME]	;@085CF
	push	bx	;@085D3
	and	bx, 3	;@085D4
	shl	bx, 1	;@085D7
	shl	bx, 1	;@085D9
	shl	bx, 1	;@085DB
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@085DD
	pop	bx	;@085E1
	mov	ax, word ptr es:[bx]	;@085E2
	cmp	ax, 0FFFFh	;@085E5
	je	@@13	;@085E8
	mov	word ptr ds:[DGROUP_ENTRY], ax	;@085EA
@@13:	call	PREPARE_OVERLAY_TABLES	;@085ED
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@085F0
	jne	@@14	;@085F5
	call NE_COUNT_IMPORT_RELOCS	;@085F7
@@14:	call	LAYOUT_FRAMES	;@085FA
	call	DEFINE_EDATA_END	;@085FD
	call	ADD_FRAME_BASES	;@08600
	call	RELOCATE_PUBLICS	;@08603
	call	CHECK_OVERLAY_MANAGER	;@08606
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@08609
	jne	@@15	;@0860E
	call	SPLIT_FRAME_BASES	;@08610
@@15:	cmp	byte ptr ds:[MAP_FILE_WANTED], 1	;@08613
	jne	@@17	;@08618
	xor	ax, ax	;@0861A
	call	MAP_SEGMENTS	;@0861C
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@0861F
	call PUT_NEWLINE	;@08623
	mov	word ptr ds:[OUTPUT_POINTER], di	;@08626
	cmp	byte ptr ds:[MAP_DETAILED_SEGMENTS], 1	;@0862A
	jne	@@16	;@0862F
	mov	ax, 1	;@08631
	call	MAP_SEGMENTS	;@08634
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@08637
	call PUT_NEWLINE	;@0863B
	mov	word ptr ds:[OUTPUT_POINTER], di	;@0863E
@@16:	cmp	byte ptr ds:[MAP_PUBLICS_WANTED], 1	;@08642
	jne	@@17	;@08647
	call	MAP_PUBLICS	;@08649
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@0864C
	mov	word ptr ds:[OUTPUT_POINTER], di	;@08650
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@08654
	jne	@@18	;@08659
@@17:	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@0865B
	je	@@19	;@08660
	call	BUILD_PUBLIC_LIST	;@08662
@@18:	mov	bp, offset COMPARE_PUBLIC_ADDRESSES	;@08665
	mov	cx, word ptr ds:[SORT_LIST_END]	;@08668
	LOADTAB	es, <SORT_LIST_SEG>	;@0866C
	call	SORT	;@08670
	jmp	short @@20	;@08673
@@19:	mov	word ptr ds:[SORT_LIST_END], 0	;@08675
@@20:	mov	word ptr ds:[LNAMES_TABLE_END], 0	;@0867B
	cmp	byte ptr ds:[LINK_ERROR_FLAGS], 0	;@08681
	je	@@21	;@08686
	call	FAIL_EXIT	;@08688
@@21:	mov	byte ptr ds:[FAR_CALL_CARRY_BYTES], 0	;@0868B
	call	@@29	;@08690
	mov	byte ptr ds:[PASS_TWO_FLAG], 1	;@08693
	call	TRIM_ALL_TABLES	;@08698
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0869B
	je	@@22	;@086A0
	call APPLY_DEF_ATTRIBUTES	;@086A2
	call ASSIGN_ORDINALS	;@086A5
	call BUILD_NE_HEADER	;@086A8
@@22:	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@086AB
	je	@@23	;@086B0
	call	SUM_DEBUG_COUNTS	;@086B2
	call	BUILD_DEBUG_SEGMENTS	;@086B5
@@23:	mov	word ptr ds:[DATA_RECORD_OFFSET+2], 0	;@086B8
	xor	dx, dx	;@086BE
	cmp	byte ptr ds:[INIT_ALL_SEGMENTS], 1	;@086C0
	jne	@@24	;@086C5
	mov	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@086C7
	mov	ax, 10h	;@086CB
	mul	dx	;@086CE
	add	ax, word ptr ds:[IMAGE_SIZE]	;@086D0
	adc	dx, word ptr ds:[IMAGE_SIZE+2]	;@086D4
	mov	cx, 0	;@086D8
	call	IMAGE_WRITE	;@086DB
@@24:	mov	word ptr ds:[PASS_RECORD_TABLE], offset PASS2_RECORDS	;@086DE
	mov	word ptr ds:[CURRENT_MODULE], 0	;@086E4
	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@086EA
	mov	byte ptr ds:[MODULE_NESTING], 0	;@086EF
	call	OVERLAY_OPTION_OFF	;@086F4
	mov	al, byte ptr ds:[FULL_DEBUG_OPTION]	;@086F7
	mov	byte ptr ds:[KEEP_DEBUG_RECORDS], al	;@086FA
	mov	byte ptr ds:[LINK_PHASE], 3	;@086FD
	mov	ax, word ptr ds:[FILE_TABLE]	;@08702
	mov	word ptr ds:[CURRENT_LIBRARY_ENTRY], ax	;@08705
	mov	si, word ptr ds:[OBJ_FILE_LIST]	;@08708
	call	PROCESS_FILES	;@0870C
	mov	byte ptr ds:[LINK_PHASE], 4	;@0870F
	call	OVERLAY_OPTION_OFF	;@08714
	mov	si, word ptr ds:[LIBRARY_LIST]	;@08717
	call	PROCESS_FILES	;@0871B
	call	WRITE_OVERLAY_TABLES	;@0871E
	call	WRITE_OVERLAY_WORD	;@08721
	call	WRITE_OVERLAY_STUBS	;@08724
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@08727
	je	@@25	;@0872C
	call	WRITE_DEBUG_TABLES	;@0872E
@@25:
ifdef	IDE
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;+75E3
else
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@08731
endif
ifndef	IDE
	jne	@@26	;@08736
	cmp	word ptr ds:[EXE_INITIAL_IP], 100h	;@08738
	je	@@28	;@0873E
	call	IS_COM_OUTPUT	;@08740
	jne	@@28	;@08743
	jmp	COM_BAD_ENTRY	;@08745
@@26:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@08748
endif
	je	@@27	;@0874D
	call WRITE_NE_TABLES	;@0874F
	jmp	short @@28	;@08752
@@27:	call	WRITE_EXE_HEADER	;@08754
@@28:	mov	di, word ptr ds:[OUTPUT_POINTER]	;@08757
	call PUT_NEWLINE	;@0875B
	call FLUSH_OUTPUT	;@0875E
	call	FLUSH_IMAGE_PAGES	;@08761
	sub	ax, ax	;@08764
	ret	;@08766
@@29:	push	ds	;@08767
	mov	dx, word ptr ds:[OUTPUT_NAME_LIST]	;@08768
ifndef	IDE
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0876C
	mov	ds, word ptr [bx]	;@08770
endif
	add	dx, 2	;@08772
ifndef	IDE
	mov	ax, 3C00h	;@08775
	xor	cx, cx	;@08778
endif
ifdef	IDE
	call	CREATE_FILE	;+760A
else
	call	OPEN_FILE	;@0877A
endif
	pop	ds	;@0877D
	mov	word ptr ds:[OUTPUT_FILE_HANDLE], ax	;@0877E
	ret	;@08781
ifndef	IDE
@@30:	cmp	byte ptr ds:[DOSSEG_ORDER], 1	;@08782
	jne	@@31	;@08787
	mov	bx, word ptr ds:[DOSSEG_PADDED_SEGMENT]	;@08789
	cmp	bx, -1	;@0878D
	je	@@31	;@08790
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@08792
	mov	al, byte ptr es:[bx+SD_ACBP]	;@08796
	mov	cx, word ptr es:[bx]	;@0879A
	push	ax	;@0879D
	call	ALLOC_SEGMENT_ENTRY	;@0879E
	pop	ax	;@087A1
	mov	byte ptr es:[di+SD_ACBP], al	;@087A2
	mov	word ptr es:[di], cx	;@087A6
	mov	word ptr es:[di+SD_LENGTH], 10h	;@087A9
	mov	bx, word ptr ds:[TEXT_NAME]	;@087AF
	mov	word ptr es:[di], bx	;@087B3
	mov	bx, word ptr ds:[CODE_NAME]	;@087B6
	mov	word ptr es:[di+SD_CLASS], bx	;@087BA
	mov	word ptr ds:[DOSSEG_TEXT_SEGMENT], di	;@087BE
@@31:	ret	;@087C2
ifndef	IDE
ifdef	TLINKX
	db	9 dup (0)	;=08607
else
	db	0Dh dup (0)	;@087C3
endif
endif
endif
; FAIL_EXIT: the error exit: end the console output (a last line, FLUSH_OUTPUT), close the map and
; output files (CLOSE_OUTPUT), delete the output file if one is named, and end TLINK with errorlevel 2
; (TERMINATE). Used after the usage screen (so /? also exits with 2), fatal messages (severity 4),
; link errors (LINK_ERROR_FLAGS) and a bad option kind in FILE_LIST_OPTION (formerly FINISH).
FAIL_EXIT:	mov	di, word ptr ds:[OUTPUT_POINTER]	;@087D0
	call PUT_NEWLINE	;@087D4
	call FLUSH_OUTPUT	;@087D7
ifdef	IDE
	mov	ax, 0FFFFh	;+761C
	jmp	near ptr FINISH_LINK	;+761F
else
	call	CLOSE_OUTPUT	;@087DA
	call	TERMINATE	;@087DD
endif
	ret	;@087E0
; REFILL_INPUT: move the CX bytes left at SI so that their whole kilobytes start at 144Eh (the
; rest just before it), then read the file after them up to 2000h bytes past 144Eh (in a library
; not past its dictionary, LIBRARY_DICT_POS). Returns SI = the moved bytes, INPUT_BUFFER_END set;
; nothing read is "Bad object file" (BAD_OBJECT), fatal.
REFILL_INPUT:	push	ax	;@087E1
	push	bx	;@087E2
	push	dx	;@087E3
	push	di	;@087E4
	push	es	;@087E5
	mov	bx, cx	;@087E6
	and	cx, 3FFh	;@087E8
	xor	bx, cx	;@087EC
	mov	di, INPUT_BUFFER	;@087EE
	sub	di, cx	;@087F1
	push	di	;@087F3
	or	cx, bx	;@087F4
	je	@@1	;@087F6
	push	ds	;@087F8
	pop	es	;@087F9
	shr	cx, 1	;@087FA
	rep movsw	;@087FC
	rcl	cx, 1	;@087FE
	rep movsb	;@08800
@@1:	mov	ax, word ptr ds:[FILE_READ_POS]	;@08802
	mov	dx, word ptr ds:[FILE_READ_POS+2]	;@08805
	sub	ax, bx	;@08809
	sbb	dl, dh	;@0880B
	mov	word ptr ds:[BUFFER_FILE_POS], ax	;@0880D
	mov	word ptr ds:[BUFFER_FILE_POS+2], dx	;@08810
	mov	cx, INPUT_BUFFER_SIZE	;@08814
	sub	cx, bx	;@08817
	cmp	byte ptr ds:[INPUT_IS_LIBRARY], 0	;@08819
	je	@@2	;@0881E
	mov	ax, word ptr ds:[LIBRARY_DICT_POS]	;@08820
	mov	dx, word ptr ds:[LIBRARY_DICT_POS+2]	;@08823
	sub	ax, word ptr ds:[FILE_READ_POS]	;@08827
	sbb	dx, word ptr ds:[FILE_READ_POS+2]	;@0882B
	jne	@@2	;@0882F
	cmp	ax, cx	;@08831
	ja	@@2	;@08833
	xchg	ax, cx	;@08835
@@2:	mov	ah, 3Fh	;@08836
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@08838
	mov	dx, di	;@0883C
	call	DOS_CALL	;@0883E
	or	ax, ax	;@08841
	je	@@3	;@08843
	add	word ptr ds:[FILE_READ_POS], ax	;@08845
	adc	word ptr ds:[FILE_READ_POS+2], 0	;@08849
	add	ax, di	;@0884E
	mov	word ptr ds:[INPUT_BUFFER_END], ax	;@08850
	pop	si	;@08853
	pop	es	;@08854
	pop	di	;@08855
	pop	dx	;@08856
	pop	bx	;@08857
	pop	ax	;@08858
	ret	;@08859
@@3:	call	BAD_OBJECT	;@0885A
; BAD_OBJECT: "Bad object file", fatal.
BAD_OBJECT:	push	ds	;@0885D
	mov	ax, INPUT_FILE_NAME	;@0885E
	push	ax	;@08861
	mov	ax, 4	;@08862
	push	ax	;@08865
	mov	ax, M_BAD_OBJECT_FILE	;@08866
	push	ax	;@08869
	call FATAL	;@0886A
; SWAP_IMAGE_PAGE: read or write (AH = 3Fh/40h) the image page BX (index * 2 into IMAGE_PAGE_SEGS) at
; its own place in the output file (OUTPUT_FILE_HANDLE, offset BX * 1000h); the last page only
; IMAGE_LAST_PAGE_BYTES. The output file is built in these 8 KB pages, which the heap may discard.
; A page is 8 KB in TLINK.EXE, 32 KB in TLINKX and 4 KB in the IDE (IMAGE_PAGE_SIZE).
SWAP_IMAGE_PAGE:	xchg	bx, si	;@0886D
	push	bx	;@0886F
	push	cx	;@08870
	push	dx	;@08871
	push	ds	;@08872
	push	ax	;@08873
	mov	dx, si	;@08874
	mov	cl, IMAGE_PAGE_SHIFT-9	;@08876
	shl	dx, cl	;@08878
	xchg	dl, dh	;@0887A
	sub	cx, cx	;@0887C
	xchg	dl, cl	;@0887E
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]	;@08880
	mov	ax, 4200h	;@08884
ifdef	IDE
	call	SEEK_FILE	;+76C9
else
	call	DOS_CALL	;@08887
endif
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]	;@0888A
	mov	cx, IMAGE_PAGE_SIZE	;@0888E
	cmp	si, word ptr ds:[IMAGE_LAST_PAGE]	;@08891
	jne	@@1	;@08895
	mov	cx, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@08897
@@1:	pop	ax	;@0889B
	xor	dx, dx	;@0889C
ifndef	IDE
	mov	ds, word ptr [si+IMAGE_PAGE_SEGS]	;@0889E
endif
	call	DOS_CALL_FULL	;@088A2
	pop	ds	;@088A5
	pop	dx	;@088A6
	pop	cx	;@088A7
	pop	bx	;@088A8
	xchg	bx, si	;@088A9
	ret	;@088AB
ifdef	IDE
DOS_CALL_FULL:	push	cx	;+76EA
	push	bx	;+76EB
	push	ds	;+76EC
	lea	bx, [si+IMAGE_PAGE_SEGS]	;+76ED
	push	bx	;+76F1
	push	dx	;+76F2
	push	cx	;+76F3
	cmp	ah, 40h	;+76F4
	je	@@1	;+76F7
	OUTCALL	IDE_READ	;+76F9
	add	sp, 2	;+770F
	jmp	short @@2	;+7712
@@1:	OUTCALL	IDE_WRITE	;+7714
	pop	cx	;+772A
	cmp	ax, cx	;+772B
	jne	@@3	;+772D
@@2:	ret	;+772F
@@3:	xor	cx, cx	;+7730
	push	cx	;+7732
	mov	ax, M_WRITE_FAILED	;+7733
	push	ax	;+7736
	call	FATAL	;+7737
endif
; FLUSH_IMAGE_PAGES: (the end of LINK) write every page of the output image up to IMAGE_LAST_PAGE
; to the output file and free them: a page never made is written as zeros (in page 0's buffer),
; a discarded page is already in the file, a page in memory is written; page 0 is locked first
; and freed last. "Out of memory" if a page cannot be locked. Nothing when IMAGE_LAST_PAGE is
; still FFFFh (formerly OPEN_IMAGE_PAGES).
FLUSH_IMAGE_PAGES:	cmp	word ptr ds:[IMAGE_LAST_PAGE], -1	;@088AC
	jne	@@1	;@088B1
	ret	;@088B3
@@1:	push	ds	;@088B4
	mov	ax, IMAGE_PAGE_SEGS	;@088B5
	push	ax	;@088B8
	OUTCALL	HEAP_MODE_SET_BIT13	;@088B9
	and	ax, ax	;@088BE
	je	@@2	;@088C0
	jmp	@@7	;@088C2
@@2:	xor	bx, bx	;@088C5
@@3:	cmp	word ptr [bx+IMAGE_PAGE_SEGS], -1	;@088C7
	jne	@@4	;@088CC
	push	bx	;@088CE
	push	ds	;@088CF
	mov	ax, IMAGE_PAGE_SEGS	;@088D0
	push	ax	;@088D3
	OUTCALL	HEAP_MODE_SET_BIT13	;@088D4
	and	ax, ax	;@088D9
	pop	bx	;@088DB
	JFAR	jne, je, @@7	;@088DC
	mov	es, word ptr ds:[IMAGE_PAGE_SEGS]	;@088DE
	sub	di, di	;@088E2
	sub	ax, ax	;@088E4
	mov	cx, IMAGE_PAGE_SIZE/2	;@088E6
	cld	;@088E9
	rep stosw	;@088EA
	mov	word ptr [bx+IMAGE_PAGE_SEGS], es	;@088EC
	mov	ah, 40h	;@088F0
	call	SWAP_IMAGE_PAGE	;@088F2
	JMPN	@@6	;@088F5
@@4:	push	bx	;@088F7
	push	ds	;@088F8
	add	bx, IMAGE_PAGE_SEGS	;@088F9
	push	bx	;@088FD
	OUTCALL	HANDLE_IN_BANK_5	;@088FE
	pop	bx	;@08903
	and	ax, ax	;@08904
	JFAR	jne, je, @@6	;@08906
	push	bx	;@08908
	push	ds	;@08909
	add	bx, IMAGE_PAGE_SEGS	;@0890A
	push	bx	;@0890E
	OUTCALL	HEAP_MODE_SET_BIT13	;@0890F
	pop	bx	;@08914
	and	ax, ax	;@08915
ifdef	IDE
	je	@@8	;+77F0
	jmp	near ptr @@7	;+77F2
@@8:	push	bx	;+77F5
	push	ds	;+77F6
	add	bx, IMAGE_PAGE_SEGS	;+77F7
	push	bx	;+77FB
	OUTCALL	LOCK_HEAP_NODE	;+77FC
	pop	bx	;+7812
else
	jne	@@7	;@08917
endif
	mov	ah, 40h	;@08919
	call	SWAP_IMAGE_PAGE	;@0891B
	and	bx, bx	;@0891E
	jne	@@5	;@08920
ifdef	IDE
	push	bx	;+781C
	push	ds	;+781D
	add	bx, IMAGE_PAGE_SEGS	;+781E
	push	bx	;+7822
	OUTCALL	UNLOCK_HEAP_NODE	;+7823
	pop	bx	;+7839
endif
	jmp	short @@6	;@08922
@@5:	push	bx	;@08924
	push	ds	;@08925
	add	bx, IMAGE_PAGE_SEGS	;@08926
	push	bx	;@0892A
	OUTCALL	FREE_HANDLE_BLOCK	;@0892B
	pop	bx	;@08930
@@6:	add	bx, 2	;@08931
	cmp	bx, word ptr ds:[IMAGE_LAST_PAGE]	;@08934
	JFAR	jbe, ja, @@3	;@08938
	push	ds	;@0893A
	mov	ax, IMAGE_PAGE_SEGS	;@0893B
	push	ax	;@0893E
	OUTCALL	FREE_HANDLE_BLOCK	;@0893F
	ret	;@08944
@@7:	jmp	OUT_OF_MEMORY	;@08945
; IMAGE_PAGE_CALLBACK, IMAGE_PAGE_CALLBACK_PTR: the heap's call back for an image page: request
; 1 writes it to its place in the output file before it is discarded, request 2 reads it back.
IMAGE_PAGE_CALLBACK:	push	bp	;@08948
	mov	bp, sp	;@08949
	push	ds	;@0894B
	push	si	;@0894C
	push	di	;@0894D
ifdef	IDE
	push	word ptr ss:IDE_BP	;+788B
	mov	word ptr ss:IDE_BP, bp	;+7890
endif
	mov	ds, word ptr TABLES_SEGMENT	;@0894E
	mov	ax, word ptr [bp+IPC_REQUEST]	;@08953
	dec	ax	;@08956
	je	@@1	;@08957
	dec	ax	;@08959
	jne	@@3	;@0895A
	mov	ah, 3Fh	;@0895C
	jmp	short @@2	;@0895E
@@1:	mov	ah, 40h	;@08960
@@2:	mov	bx, word ptr [bp+IPC_HANDLE]	;@08962
	sub	bx, IMAGE_PAGE_SEGS	;@08965
	call	SWAP_IMAGE_PAGE	;@08969
@@3:	xor	ax, ax	;@0896C
ifdef	IDE
	pop	word ptr ss:IDE_BP	;+78B5
endif
	pop	di	;@0896E
	pop	si	;@0896F
	pop	ds	;@08970
	pop	bp	;@08971
	retf	8	;@08972
; IMAGE_PAGE_CALLBACK_PTR: far pointer to IMAGE_PAGE_CALLBACK, given to the heap by SET_PAGE_INFO.
ifdef	TLINKX
IMAGE_PAGE_CALLBACK_PTR	dw	IMAGE_PAGE_CALLBACK, 1Fh	; offset, then the core's code selector	;=087B5
else
IMAGE_PAGE_CALLBACK_PTR	dd	IMAGE_PAGE_CALLBACK	;@08975
endif
; SET_PAGE_INFO: register the image page BX with the heap (its call back and its mode bits).
SET_PAGE_INFO:	push	bx	;@08979
	push	ds	;@0897A
	add	bx, IMAGE_PAGE_SEGS	;@0897B
	push	bx	;@0897F
	push	word ptr cs:IMAGE_PAGE_CALLBACK_PTR+2	;@08980
	push	word ptr cs:IMAGE_PAGE_CALLBACK_PTR	;@08985
	OUTCALL	SET_NODE_INFO	;@0898A
	pop	bx	;@0898F
	push	bx	;@08990
	push	ds	;@08991
	add	bx, IMAGE_PAGE_SEGS	;@08992
	push	bx	;@08996
	OUTCALL	HEAP_MODE_SET_BITS56	;@08997
	pop	bx	;@0899C
	ret	;@0899D
; ADDRESS_TO_IMAGE_BYTE: a segment (DX) and offset (CX) made linear, then as LOCATE_IMAGE_BYTE
; (ES:DI = that byte of the output image), keeping AX, CX and DX (formerly ADDRESS_TO_COM_OFFSET).
ADDRESS_TO_IMAGE_BYTE:	push	ax	;@0899E
	push	cx	;@0899F
	push	dx	;@089A0
	xchg	ax, cx	;@089A1
	mov	cl, 4	;@089A2
	rol	dx, cl	;@089A4
	mov	cx, 0FFF0h	;@089A6
	and	cx, dx	;@089A9
	xor	dx, cx	;@089AB
	add	ax, cx	;@089AD
	adc	dl, dh	;@089AF
	jmp	short LOCATE_IMAGE_BYTE	;@089B1
; COM_DATA_BELOW_ENTRY: "Cannot generate COM file : data below initial CS:IP defined", fatal:
; image data below the start offset (COM_ENTRY_OFFSET).
ifndef	IDE
COM_DATA_BELOW_ENTRY:	xor	ax, ax	;@089B3
	push	ax	;@089B5
	mov	ax, M_COM_DATA_BELOW_IP	;@089B6
	push	ax	;@089B9
	call FATAL	;@089BA
endif
; LOCATE_IMAGE_BYTE_KEEP: LOCATE_IMAGE_BYTE, keeping AX, CX and DX (it pops them before returning) (formerly COM_OFFSET_KEEP).
LOCATE_IMAGE_BYTE_KEEP:	push	ax	;@089BD
	push	cx	;@089BE
	push	dx	;@089BF
; LOCATE_IMAGE_BYTE: ES:DI = the byte of the output image at the linear address DX:AX less
; COM_ENTRY_OFFSET (nonzero only for a COM file; below it is COM_DATA_BELOW_ENTRY), through its
; 8 KB page: a discarded page is reloaded, a new one allocated and zeroed (IMAGE_LAST_PAGE raised),
; "Out of memory" if that fails. BX = the page's index * 2, also kept in CURRENT_IMAGE_PAGE. Pops
; DX, CX, AX: enter through LOCATE_IMAGE_BYTE_KEEP or ADDRESS_TO_IMAGE_BYTE (formerly COM_OFFSET).
ifdef	IDE
LOCATE_IMAGE_BYTE:
else
LOCATE_IMAGE_BYTE:	sub	ax, word ptr ds:[COM_ENTRY_OFFSET]	;@089C0
	sbb	dx, 0	;@089C4
	jb	COM_DATA_BELOW_ENTRY	;@089C7
endif
ifdef	TLINKX
	mov	bx, 8000h	;=08809
else
	mov	bx, -IMAGE_PAGE_SIZE	;@089C9
endif
	and	bx, ax	;@089CC
	xor	ax, bx	;@089CE
	xchg	ax, di	;@089D0
	or	bx, dx	;@089D1
ifdef	IDE
	mov	cl, 5	;+792E
else
ifdef	TLINKX
	mov	cl, 2	;=08813
else
	mov	cl, 4	;@089D3
endif
endif
	rol	bx, cl	;@089D5
	mov	ax, word ptr [bx+IMAGE_PAGE_SEGS]	;@089D7
	cmp	ah, 0FFh	;@089DB
	je	@@5	;@089DE
	cmp	ax, 1000h	;@089E0
	jb	@@2	;@089E3
	mov	es, ax	;@089E5
@@1:	mov	word ptr ds:[CURRENT_IMAGE_PAGE], bx	;@089E7
	pop	dx	;@089EB
	pop	cx	;@089EC
	pop	ax	;@089ED
	ret	;@089EE
@@2:	push	di	;@089EF
	push	bx	;@089F0
	push	ds	;@089F1
	add	bx, IMAGE_PAGE_SEGS	;@089F2
	push	bx	;@089F6
	OUTCALL	HEAP_MODE_SET_BIT13	;@089F7
	pop	bx	;@089FC
	pop	di	;@089FD
	and	ax, ax	;@089FE
	jne	@@4	;@08A00
@@3:	call	SET_PAGE_INFO	;@08A02
	mov	es, word ptr [bx+IMAGE_PAGE_SEGS]	;@08A05
	jmp	@@1	;@08A09
@@4:	jmp	OUT_OF_MEMORY	;@08A0B
@@5:	cmp	bx, word ptr ds:[IMAGE_LAST_PAGE]	;@08A0E
	jle	@@6	;@08A12
	mov	word ptr ds:[IMAGE_LAST_PAGE], bx	;@08A14
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], 0	;@08A18
@@6:	push	di	;@08A1E
	push	bx	;@08A1F
	push	ds	;@08A20
	add	bx, IMAGE_PAGE_SEGS	;@08A21
	push	bx	;@08A25
	mov	ax, IMAGE_PAGE_SIZE	;@08A26
	push	ax	;@08A29
	OUTCALL	POOL_INIT	;@08A2A
	and	ax, ax	;@08A2F
	jne	@@4	;@08A31
	pop	bx	;@08A33
	mov	es, word ptr [bx+IMAGE_PAGE_SEGS]	;@08A34
	mov	cx, IMAGE_PAGE_SIZE/2	;@08A38
	xor	di, di	;@08A3B
	mov	ax, di	;@08A3D
	cld	;@08A3F
	rep stosw	;@08A40
	pop	di	;@08A42
	jmp	@@3	;@08A43
ifdef	IDE
; LOCK_BUFFER, UNLOCK_BUFFER: the block whose segment word is at ES:DI must stay where it is while a page of the image is loaded.
; The segments of the tables and of the code are not blocks of the heap.
LOCK_BUFFER:	push	ax	;+79C2
	push	bx	;+79C3
	push	cx	;+79C4
	push	dx	;+79C5
	push	si	;+79C6
	push	di	;+79C7
	mov	ax, word ptr es:[di]	;+79C8
	cmp	ax, word ptr ds:[TABLES_SEGMENT_WORD]	;+79CB
	je	@@1	;+79CF
	cmp	ax, word ptr ds:[CODE_SEGMENT_WORD]	;+79D1
	je	@@1	;+79D5
	cmp	ax, 1000h	;+79D7
	jae	@@2	;+79DA
	push	es	;+79DC
	push	di	;+79DD
	OUTCALL	HEAP_MODE_SET_BIT13	;+79DE
@@2:	push	es	;+79F4
	push	di	;+79F5
	OUTCALL	LOCK_HEAP_NODE	;+79F6
@@1:	pop	di	;+7A0C
	pop	si	;+7A0D
	pop	dx	;+7A0E
	pop	cx	;+7A0F
	pop	bx	;+7A10
	pop	ax	;+7A11
	ret	;+7A12
UNLOCK_BUFFER:	push	ax	;+7A13
	push	bx	;+7A14
	push	cx	;+7A15
	push	dx	;+7A16
	push	si	;+7A17
	push	di	;+7A18
	mov	ax, word ptr es:[di]	;+7A19
	cmp	ax, word ptr ds:[TABLES_SEGMENT_WORD]	;+7A1C
	je	@@1	;+7A20
	cmp	ax, word ptr ds:[CODE_SEGMENT_WORD]	;+7A22
	je	@@1	;+7A26
	push	es	;+7A28
	push	di	;+7A29
	OUTCALL	UNLOCK_HEAP_NODE	;+7A2A
@@1:	pop	di	;+7A40
	pop	si	;+7A41
	pop	dx	;+7A42
	pop	cx	;+7A43
	pop	bx	;+7A44
	pop	ax	;+7A45
	ret	;+7A46
endif
; IMAGE_PUT, IMAGE_PUT_BUFFER: copy AX bytes to the output image at the address DX:CX, from SI
; in the segment held in the word at DI:BX (IMAGE_PUT) or in DS (IMAGE_PUT_BUFFER, through
; DS_SEGMENT_SLOT at 47Eh), through the image's 8 KB pages.
IMAGE_PUT:	mov	word ptr ds:[IMAGE_SOURCE_PTR+2], di	;@08A45
	mov	word ptr ds:[IMAGE_SOURCE_PTR], bx	;@08A49
	jmp	short IMAGE_PUT_COMMON	;@08A4D
; IMAGE_PUT_BUFFER: as IMAGE_PUT, from DS:SI.
IMAGE_PUT_BUFFER:	mov	word ptr ds:[IMAGE_SOURCE_PTR+2], ds	;@08A4F
	mov	word ptr ds:[IMAGE_SOURCE_PTR], OVERLAY_INT_INSTRUCTION+2	;@08A53
; IMAGE_PUT_COMMON: copy the bytes into the paged output image, page by page.
IMAGE_PUT_COMMON:	push	ax	;@08A59
	push	bx	;@08A5A
	push	cx	;@08A5B
ifdef	IDE
	les	di, ds:[IMAGE_SOURCE_PTR]	;+7A5E
endif
@@1:
ifdef	IDE
	call	LOCK_BUFFER	;+7A62
else
	call	ADDRESS_TO_IMAGE_BYTE	;@08A5C
endif
ifdef	IDE
@@8:	call	ADDRESS_TO_IMAGE_BYTE	;+7A65
	mov	word ptr ds:[CODE_SEGMENT_WORD], cs	;+7A68
endif
	push	ds	;@08A5F
	lds	bx, dword ptr ds:[IMAGE_SOURCE_PTR]	;@08A60
	mov	ds, word ptr [bx]	;@08A64
	mov	bx, cx	;@08A66
	mov	cx, IMAGE_PAGE_SIZE	;@08A68
	sub	cx, di	;@08A6B
	cmp	cx, ax	;@08A6D
	jb	@@4	;@08A6F
	mov	cx, ax	;@08A71
	shr	cx, 1	;@08A73
	rep movsw	;@08A75
	rcl	cx, 1	;@08A77
	rep movsb	;@08A79
	pop	ds	;@08A7B
	mov	cx, word ptr ds:[CURRENT_IMAGE_PAGE]	;@08A7C
	cmp	cx, word ptr ds:[IMAGE_LAST_PAGE]	;@08A80
	je	@@5	;@08A84
@@2:	cmp	cx, word ptr ds:[IMAGE_HIGH_PAGE]	;@08A86
	jge	@@6	;@08A8A
ifdef	IDE
@@9:	les	di, ds:[IMAGE_SOURCE_PTR]	;+7A99
	call	UNLOCK_BUFFER	;+7A9D
endif
@@3:	pop	cx	;@08A8C
	pop	bx	;@08A8D
	pop	ax	;@08A8E
	ret	;@08A8F
@@4:	add	bx, cx	;@08A90
	sub	ax, cx	;@08A92
	shr	cx, 1	;@08A94
	rep movsw	;@08A96
	rcl	cx, 1	;@08A98
	rep movsb	;@08A9A
	pop	ds	;@08A9C
	mov	cx, bx	;@08A9D
ifdef	IDE
	jmp	short @@8	;+7AB3
else
	jmp	@@1	;@08A9F
endif
@@5:	cmp	di, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@08AA1
	jb	@@2	;@08AA5
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], di	;@08AA7
	jmp	@@2	;@08AAB
@@6:	jg	@@7	;@08AAD
	cmp	di, word ptr ds:[IMAGE_HIGH_OFFSET]	;@08AAF
ifdef	IDE
	jb	@@9	;+7AC7
else
	jb	@@3	;@08AB3
endif
	mov	word ptr ds:[IMAGE_HIGH_OFFSET], di	;@08AB5
ifdef	IDE
	jmp	short @@9	;+7ACD
else
	jmp	@@3	;@08AB9
endif
@@7:	mov	word ptr ds:[IMAGE_HIGH_PAGE], cx	;@08ABB
	mov	word ptr ds:[IMAGE_HIGH_OFFSET], di	;@08ABF
ifdef	IDE
	jmp	short @@9	;+7AD7
else
	jmp	@@3	;@08AC3
endif
; IMAGE_WRITE_FAR: CX bytes into the output image (2000h-byte pages) at the linear address DX:AX
; (DH 0; made a file offset by LOCATE_IMAGE_BYTE), from offset SI of the segment held in the word at
; DS:BX (a table segment variable). AX, BX, CX and DX are kept; SI is advanced.
IMAGE_WRITE_FAR:	push	ax	;@08AC5
	push	bx	;@08AC6
	push	cx	;@08AC7
	push	dx	;@08AC8
	mov	word ptr ds:[IMAGE_SOURCE_PTR+2], ds	;@08AC9
	mov	word ptr ds:[IMAGE_SOURCE_PTR], bx	;@08ACD
ifdef	IDE
	les	di, ds:[IMAGE_SOURCE_PTR]	;+7AE5
endif
@@1:
ifdef	IDE
	call	LOCK_BUFFER	;+7AE9
else
	call	LOCATE_IMAGE_BYTE_KEEP	;@08AD1
endif
ifdef	IDE
@@5:	call	LOCATE_IMAGE_BYTE_KEEP	;+7AEC
	mov	word ptr ds:[CODE_SEGMENT_WORD], cs	;+7AEF
endif
	push	ds	;@08AD4
	lds	bx, dword ptr ds:[IMAGE_SOURCE_PTR]	;@08AD5
	mov	ds, word ptr [bx]	;@08AD9
	mov	bx, IMAGE_PAGE_SIZE	;@08ADB
	sub	bx, di	;@08ADE
	cmp	cx, bx	;@08AE0
	ja	@@3	;@08AE2
	shr	cx, 1	;@08AE4
	rep movsw	;@08AE6
	rcl	cx, 1	;@08AE8
	rep movsb	;@08AEA
	pop	ds	;@08AEC
	mov	cx, word ptr ds:[CURRENT_IMAGE_PAGE]	;@08AED
	cmp	cx, word ptr ds:[IMAGE_LAST_PAGE]	;@08AF1
	je	@@4	;@08AF5
ifdef	IDE
@@6:	les	di, ds:[IMAGE_SOURCE_PTR]	;+7B16
	call	UNLOCK_BUFFER	;+7B1A
endif
@@2:	pop	dx	;@08AF7
	pop	cx	;@08AF8
	pop	bx	;@08AF9
	pop	ax	;@08AFA
	ret	;@08AFB
@@3:	push	cx	;@08AFC
	mov	cx, bx	;@08AFD
	shr	cx, 1	;@08AFF
	rep movsw	;@08B01
	rcl	cx, 1	;@08B03
	rep movsb	;@08B05
	pop	cx	;@08B07
	pop	ds	;@08B08
	add	ax, bx	;@08B09
	adc	dl, dh	;@08B0B
	sub	cx, bx	;@08B0D
ifdef	IDE
	jmp	short @@5	;+7B35
else
	jmp	@@1	;@08B0F
endif
@@4:	cmp	di, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@08B11
ifdef	IDE
	jb	@@6	;+7B3B
else
	jb	@@2	;@08B15
endif
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], di	;@08B17
ifdef	IDE
	jmp	short @@6	;+7B41
else
	jmp	@@2	;@08B1B
endif
; IMAGE_WRITE: CX bytes from DS:SI into the output image (2000h-byte pages).
IMAGE_WRITE:	push	bx	;@08B1D
	push	cx	;@08B1E
@@1:	call	LOCATE_IMAGE_BYTE_KEEP	;@08B1F
	mov	bx, IMAGE_PAGE_SIZE	;@08B22
	sub	bx, di	;@08B25
	cmp	cx, bx	;@08B27
	ja	@@3	;@08B29
	add	ax, cx	;@08B2B
	adc	dl, dh	;@08B2D
	shr	cx, 1	;@08B2F
	rep movsw	;@08B31
	rcl	cx, 1	;@08B33
	rep movsb	;@08B35
	mov	cx, word ptr ds:[CURRENT_IMAGE_PAGE]	;@08B37
	cmp	cx, word ptr ds:[IMAGE_LAST_PAGE]	;@08B3B
	je	@@4	;@08B3F
@@2:	pop	cx	;@08B41
	pop	bx	;@08B42
	push	cs	;@08B43
	pop	es	;@08B44
	ret	;@08B45
@@3:	push	cx	;@08B46
	mov	cx, bx	;@08B47
	add	ax, cx	;@08B49
	adc	dl, dh	;@08B4B
	shr	cx, 1	;@08B4D
	rep movsw	;@08B4F
	rcl	cx, 1	;@08B51
	rep movsb	;@08B53
	pop	cx	;@08B55
	sub	cx, bx	;@08B56
	jmp	@@1	;@08B58
@@4:	cmp	di, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@08B5A
	jb	@@2	;@08B5E
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], di	;@08B60
	jmp	@@2	;@08B64
; HASH_NAME_547A: hash the name in the buffer at 547Ah; AX = its entry, or FFFFh when empty.
HASH_NAME_547A:	push	di	;@08B66
	push	si	;@08B67
	push	bx	;@08B68
	push	cx	;@08B69
	push	dx	;@08B6A
	mov	word ptr es:[HASH_NAME_SEGMENT], es	;@08B6B
	mov	si, HASH_NAME_BUFFER	;@08B70
	mov	ax, 0FFFFh	;@08B73
	cmp	byte ptr es:[si], 0	;@08B76
	je	@@1	;@08B7A
	mov	ds, word ptr TABLES_SEGMENT	;@08B7C
	mov	ah, 80h	;@08B81
	call	HASH_NAME	;@08B83
	mov	ax, bx	;@08B86
	mov	es, word ptr TABLES_SEGMENT	;@08B88
	lds	bx, dword ptr es:[DATA_SEGMENT_PTR]	;@08B8D
	mov	ds, word ptr [bx]	;@08B92
@@1:	pop	dx	;@08B94
	pop	cx	;@08B95
	pop	bx	;@08B96
	pop	si	;@08B97
	pop	di	;@08B98
	ret	;@08B99
; COPY_NAME_547A: copy the zero-ended name at SI to the counted buffer at 547Ah (64 bytes at
; most).
COPY_NAME_547A:	push	di	;@08B9A
	push	bx	;@08B9B
	mov	di, HASH_NAME_BUFFER+1	;@08B9C
	mov	cx, 40h	;@08B9F
@@1:	lodsb	;@08BA2
	or	al, al	;@08BA3
	je	@@3	;@08BA5
	jcxz	@@2	;@08BA7
	dec	cx	;@08BA9
	stosb	;@08BAA
@@2:	jmp	@@1	;@08BAB
@@3:	sub	cx, 40h	;@08BAD
	neg	cx	;@08BB0
	mov	byte ptr es:[HASH_NAME_BUFFER], cl	;@08BB2
	pop	bx	;@08BB7
	pop	di	;@08BB8
	ret	;@08BB9
; OVERLAY_OPTION_OFF: turn the overlay option off: OVERLAY_OPTION_ON = 0 and the table of noted
; overlay class names emptied (NAME_WORD_TABLE_END = 0). LINK calls it before each PROCESS_FILES;
; the /o- marker in a file list calls it too (FILE_LIST_OPTION kind 2) (formerly RESET_PASS).
OVERLAY_OPTION_OFF:	push	ds	;@08BBA
	mov	ds, word ptr TABLES_SEGMENT	;@08BBB
	mov	word ptr ds:[OVERLAY_OPTION_ON], 0	;@08BC0
	mov	word ptr ds:[NAME_WORD_TABLE_END], 0	;@08BC6
	pop	ds	;@08BCC
	ret	;@08BCD
; ADD_UNIQUE_WORD: append AX to the word table at 82Eh (POOL_ALLOC on its pool record 82Ah, which
; moves NAME_WORD_TABLE_END; TABLE_OVERFLOW when full) unless it is found there. The search runs
; for CX words, CX being whatever the caller left (the name length from NOTE_NAME), not up to
; NAME_WORD_TABLE_END, so it may miss a duplicate or read past the end.
ADD_UNIQUE_WORD:	push	ds	;@08BCE
	mov	ds, word ptr TABLES_SEGMENT	;@08BCF
	xor	di, di	;@08BD4
	LOADTAB	es, <NAME_WORD_TABLE_SEG>	;@08BD6
	cmp	di, word ptr ds:[NAME_WORD_TABLE_END]	;@08BDA
	jae	@@2	;@08BDE
@@1:	scasw	;@08BE0
	je	@@4	;@08BE1
	loop	@@1	;@08BE3
@@2:	mov	di, 2	;@08BE5
	push	di	;@08BE8
	mov	di, NAME_WORD_TABLE_END-2	;@08BE9
	call	POOL_ALLOC	;@08BEC
	jae	@@3	;@08BEF
	call	TABLE_OVERFLOW	;@08BF1
@@3:	mov	word ptr es:[di], ax	;@08BF4
@@4:	pop	ds	;@08BF7
	ret	;@08BF8
; NOTE_NAME: the zero-ended name at SI+2: copied, hashed and kept in the word table at 82Eh
; (FFFEh for an empty name).
NOTE_NAME:	push	si	;@08BF9
	inc	si	;@08BFA
	inc	si	;@08BFB
	mov	ax, 0FFFEh	;@08BFC
	cmp	byte ptr [si], 0	;@08BFF
	je	@@1	;@08C02
	call	COPY_NAME_547A	;@08C04
	call	HASH_NAME_547A	;@08C07
@@1:	call	ADD_UNIQUE_WORD	;@08C0A
	pop	si	;@08C0D
	ret	;@08C0E
; FILE_LIST_OPTION: if the file list entry at SI is an option marker (FFh, a kind byte, then
; text), act on it and return carry set with SI = the next entry; else return carry clear.
; Kind 1 (/o): for NE output only warn once "Overlays ignored"; else set OVERLAY_OPTION_ON and
; OVERLAYS_PRESENT and note the class name that follows (NOTE_NAME). Kind 2 (/o-): OVERLAY_OPTION_OFF.
; Kind 3 (/v+): KEEP_DEBUG_RECORDS = 1 (not for COM output). Kind 4 (/v-): KEEP_DEBUG_RECORDS = 0.
; Any other kind: FAIL_EXIT. Only caller PROCESS_FILES (formerly NE_IGNORE_OVERLAYS).
FILE_LIST_OPTION:	push	bx	;@08C0F
	push	ds	;@08C10
	push	es	;@08C11
	mov	es, word ptr TABLES_SEGMENT	;@08C12
	lds	bx, dword ptr es:[DATA_SEGMENT_PTR]	;@08C17
	mov	ds, word ptr [bx]	;@08C1C
	cmp	byte ptr [si], 0FFh	;@08C1E
	je	@@1	;@08C21
	jmp	@@11	;@08C23
@@1:	mov	al, byte ptr [si+1]	;@08C26
	cmp	al, 1	;@08C29
	je	@@2	;@08C2B
	cmp	al, 2	;@08C2D
	je	@@6	;@08C2F
	cmp	al, 3	;@08C31
	je	@@7	;@08C33
	cmp	al, 4	;@08C35
	je	@@8	;@08C37
	call	FAIL_EXIT	;@08C39
@@2:	cmp	byte ptr es:[NEW_EXE_OUTPUT], 1	;@08C3C
	jne	@@4	;@08C42
	cmp	byte ptr es:[OVERLAYS_IGNORED_WARNED], 1	;@08C44
	je	@@3	;@08C4A
	mov	byte ptr es:[OVERLAYS_IGNORED_WARNED], 1	;@08C4C
	push	si	;@08C52
	xor	ax, ax	;@08C53
	push	ax	;@08C55
	mov	ax, M_OVERLAYS_IGNORED	;@08C56
	push	ax	;@08C59
	call WARNING	;@08C5A
	mov	es, word ptr TABLES_SEGMENT	;@08C5D
	lds	bx, dword ptr es:[DATA_SEGMENT_PTR]	;@08C62
	mov	ds, word ptr [bx]	;@08C67
	pop	si	;@08C69
@@3:	jmp	short @@10	;@08C6A
@@4:	xor	ah, ah	;@08C6C
	mov	word ptr es:[OVERLAY_OPTION_ON], ax	;@08C6E
	mov	byte ptr es:[OVERLAYS_PRESENT], 1	;@08C72
	cmp	word ptr es:[NAME_WORD_TABLE_SEG], -1	;@08C78
	jne	@@5	;@08C7E
	push	es	;@08C80
	pop	ds	;@08C81
	push	si	;@08C82
	mov	di, NAME_WORD_TABLE_END-2	;@08C83
	call	NEW_POOL	;@08C86
	pop	si	;@08C89
	mov	es, word ptr TABLES_SEGMENT	;@08C8A
	lds	bx, dword ptr es:[DATA_SEGMENT_PTR]	;@08C8F
	mov	ds, word ptr [bx]	;@08C94
@@5:	call	NOTE_NAME	;@08C96
	jmp	short @@10	;@08C99
@@6:	call	OVERLAY_OPTION_OFF	;@08C9B
	jmp	short @@10	;@08C9E
@@7:
ifdef	IDE
	mov	al, 1	;+7CCC
else
	mov	al, 0	;@08CA0
endif
ifndef	IDE
	cmp	byte ptr es:[OUTPUT_FILE_KIND], 1	;@08CA2
	je	@@10	;@08CA8
	mov	al, 1	;@08CAA
endif
	jmp	short @@9	;@08CAC
@@8:	xor	ax, ax	;@08CAE
@@9:	mov	byte ptr es:[KEEP_DEBUG_RECORDS], al	;@08CB0
@@10:	dec	si	;@08CB4
	dec	si	;@08CB5
	mov	si, word ptr [si]	;@08CB6
	stc	;@08CB8
	jmp	short @@12	;@08CB9
@@11:	clc	;@08CBB
@@12:	pop	es	;@08CBC
	pop	ds	;@08CBD
	pop	bx	;@08CBE
	ret	;@08CBF
; FIND_DEBUG_ENTRY: walk the list at SI for an entry marked FFh, kind 3; finding one sets 14h
; (debug information wanted).
FIND_DEBUG_ENTRY:	push	bx	;@08CC0
	push	es	;@08CC1
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@08CC2
	mov	es, word ptr es:[bx]	;@08CC6
@@1:	and	si, si	;@08CC9
	je	@@3	;@08CCB
	cmp	byte ptr es:[si+2], 0FFh	;@08CCD
	jne	@@2	;@08CD2
	mov	al, byte ptr es:[si+3]	;@08CD4
	cmp	al, 3	;@08CD8
	jne	@@2	;@08CDA
	mov	byte ptr ds:[DEBUG_INFO_WANTED], 1	;@08CDC
@@2:	mov	si, word ptr es:[si]	;@08CE1
	jmp	@@1	;@08CE4
@@3:	pop	es	;@08CE6
	pop	bx	;@08CE7
	ret	;@08CE8
; CHECK_DEBUG_REQUEST: FIND_DEBUG_ENTRY in the lists at 136h and 13Ch.
CHECK_DEBUG_REQUEST:	push	si	;@08CE9
	mov	si, word ptr ds:[OBJ_FILE_LIST]	;@08CEA
	call	FIND_DEBUG_ENTRY	;@08CEE
	jb	@@1	;@08CF1
	mov	si, word ptr ds:[LIBRARY_LIST]	;@08CF3
	call	FIND_DEBUG_ENTRY	;@08CF7
	jae	@@2	;@08CFA
@@1:	mov	byte ptr ds:[DEBUG_INFO_WANTED], 1	;@08CFC
@@2:	pop	si	;@08D01
	ret	;@08D02
; PROCESS_FILES: run the current pass ([PASS_RECORD_TABLE]: PASS1_RECORDS or PASS2_RECORDS) over the
; files of the list at SI: each object module, and each needed module of a library.  LINK
; calls it for the object files, then for the libraries, in each pass.
PROCESS_FILES:	push	bp	;@08D03
	mov	bp, sp	;@08D04
	sub	sp, 80h	;@08D06
@@1:	and	si, si	;@08D0A
	jne	@@2	;@08D0C
	jmp	@@23	;@08D0E
@@2:	add	si, 2	;@08D11
	call	FILE_LIST_OPTION	;@08D14
	jb	@@1	;@08D17
	push	si	;@08D19
	push	ds	;@08D1A
	mov	bx, INPUT_FILE_NAME	;@08D1B
	push	bx	;@08D1E
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@08D1F
	push	word ptr es:[bx]	;@08D23
	push	si	;@08D26
	OUTCALL	STRING_COPY	;@08D27
	cmp	word ptr ds:[LIB_SEARCH_PATHS], 0	;@08D2C
ifdef	IDE
	je	@@25	;+7D64
else
	je	@@4	;@08D31
endif
	cmp	byte ptr ds:[LINK_PHASE], 1	;@08D33
	je	@@3	;@08D38
	cmp	byte ptr ds:[LINK_PHASE], 4	;@08D3A
	je	@@3	;@08D3F
	mov	ax, word ptr ds:[INPUT_FILE_NAME]	;@08D41
	cmp	ax, 3043h	;@08D44
	je	@@3	;@08D47
	cmp	ax, 3063h	;@08D49
ifdef	IDE
	jne	@@25	;+7D7F
else
	jne	@@4	;@08D4C
endif
@@3:	push	ds	;@08D4E
	pop	es	;@08D4F
	mov	di, INPUT_FILE_NAME	;@08D50
	push	es	;@08D53
	push	di	;@08D54
	OUTCALL	STRING_LENGTH	;@08D55
	mov	cx, ax	;@08D5A
	mov	al, 5Ch	;@08D5C
	repne scasb	;@08D5E
ifdef	IDE
	je	@@25	;+7DA4
else
	je	@@4	;@08D60
endif
	push	ds	;@08D62
	mov	ax, INPUT_FILE_NAME	;@08D63
	push	ax	;@08D66
	call SEARCH_FILE	;@08D67
ifdef	IDE
	jae	@@25	;+7DAE
else
	jae	@@4	;@08D6A
endif
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@08D6C
	push	word ptr es:[bx]	;@08D70
	mov	ax, word ptr ds:[LIB_SEARCH_PATHS]	;@08D73
	push	ax	;@08D76
	mov	di, INPUT_FILE_NAME	;@08D77
	push	ds	;@08D7A
	push	di	;@08D7B
	lea	ax, [bp+PF_PATH_BUFFER]	;@08D7C
	push	ss	;@08D7F
	push	ax	;@08D80
	mov	ax, 80h	;@08D81
	push	ax	;@08D84
	call TRY_PATHS	;@08D85
ifdef	IDE
	jb	@@25	;+7DCC
else
	jb	@@4	;@08D88
endif
	mov	di, INPUT_FILE_NAME	;@08D8A
	push	ds	;@08D8D
	pop	es	;@08D8E
	push	ss	;@08D8F
	pop	ds	;@08D90
	lea	si, [bp+PF_PATH_BUFFER]	;@08D91
	mov	cx, 80h	;@08D94
	rep movsb	;@08D97
	mov	ds, word ptr TABLES_SEGMENT	;@08D99
ifdef	IDE
@@25:	call	SHOW_PROGRESS	;+7DE2
endif
@@4:	xor	dx, dx	;@08D9E
	mov	word ptr ds:[BUFFER_FILE_POS], dx	;@08DA0
	mov	word ptr ds:[BUFFER_FILE_POS+2], dx	;@08DA4
	mov	word ptr ds:[FILE_READ_POS], dx	;@08DA8
	mov	word ptr ds:[FILE_READ_POS+2], dx	;@08DAC
	mov	byte ptr ds:[INPUT_IS_LIBRARY], dl	;@08DB0
	cmp	byte ptr ds:[PASS_TWO_FLAG], 1	;@08DB4
ifdef	IDE
	je	@@13	;+7E00
else
ifdef	TLINKX
	je	@@13	;=08BF9
	push	ds	;=08BFB
else
	jne	@@5	;@08DB9
	jmp	@@13	;@08DBB
endif
endif
ifndef	TLINKX
@@5:	push	ds	;@08DBE
endif
ifndef	IDE
	cmp	byte ptr ds:[LINK_PHASE], 1	;@08DBF
	jne	@@6	;@08DC4
endif
	mov	dx, INPUT_FILE_NAME	;@08DC6
ifdef	IDE
	push	ds	;+7E06
	pop	es	;+7E07
	mov	bx, TABLES_SEGMENT_WORD	;+7E08
	xor	ax, ax	;+7E0B
else
	call	FILE_SIZE	;@08DC9
	mov	word ptr ds:[LIBRARY_FILE_SIZE], ax	;@08DCC
	mov	word ptr ds:[LIBRARY_FILE_SIZE+2], dx	;@08DCF
@@6:	mov	ax, 3D00h	;@08DD3
	mov	dx, INPUT_FILE_NAME	;@08DD6
endif
	call	OPEN_FILE	;@08DD9
	pop	ds	;@08DDC
	cmp	word ptr ds:[FILE_CACHING_ENABLED], 0	;@08DDD
	je	@@7	;@08DE2
	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@08DE4
	mov	word ptr [si], ax	;@08DE8
	mov	word ptr [si+FL_PAGE_SIZE], 0	;@08DEA
@@7:	mov	word ptr ds:[INPUT_FILE_HANDLE], ax	;@08DEF
	xchg	ax, bx	;@08DF2
	mov	ah, 3Fh	;@08DF3
	mov	dx, INPUT_BUFFER	;@08DF5
	mov	cx, INPUT_BUFFER_SIZE	;@08DF8
ifndef	IDE
	cmp	byte ptr ds:[NO_EXT_DICTIONARY], 0	;@08DFB
	jne	@@8	;@08E00
	cmp	byte ptr ds:[LINK_PHASE], 1	;@08E02
	jne	@@8	;@08E07
	mov	cx, 200h	;@08E09
endif
@@8:	call	DOS_CALL	;@08E0C
	or	ax, ax	;@08E0F
ifdef	IDE
	je	@@11	;+7E34
else
	je	@@12	;@08E11
endif
	add	word ptr ds:[FILE_READ_POS], ax	;@08E13
	adc	word ptr ds:[FILE_READ_POS+2], 0	;@08E17
	add	dx, ax	;@08E1C
	mov	word ptr ds:[INPUT_BUFFER_END], dx	;@08E1E
ifndef	IDE
ifdef	TLINKX
	jmp	short @@19	;=08C5F
else
	cmp	byte ptr ds:[LINK_PHASE], 1	;@08E22
	jne	@@9	;@08E27
endif
endif
ifndef	TLINKX
	JMPS	@@19	;@08E29
endif
ifndef	IDE
ifndef	TLINKX
@@9:	cmp	ax, 2000h	;@08E2C
	jb	@@10	;@08E2F
	jmp	@@19	;@08E31
@@10:	cmp	byte ptr ds:[MODULE_CACHE_ENABLED], 0	;@08E34
	jne	@@11	;@08E39
	jmp	@@19	;@08E3B
endif
endif
ifndef	TLINKX
@@11:
endif
ifdef	IDE
	call	BAD_OBJECT	;+7E47
else
ifndef	TLINKX
	call	@@24	;@08E3E
endif
endif
ifdef	IDE
@@12:
else
ifndef	TLINKX
	jmp	@@19	;@08E41
endif
@@12:	call	BAD_OBJECT	;@08E44
endif
@@13:	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@08E47
ifndef	IDE
	mov	al, byte ptr [si+FL_FLAGS]	;@08E4B
	mov	byte ptr ds:[FILE_NO_DEBUG], al	;@08E4E
endif
	mov	ax, word ptr [si+FL_PAGE_SIZE]	;@08E51
	mov	word ptr ds:[LIBRARY_PAGE_SIZE], ax	;@08E54
	or	al, ah	;@08E57
	mov	byte ptr ds:[INPUT_IS_LIBRARY], al	;@08E59
	mov	ax, word ptr [si+FL_DICT_POS]	;@08E5C
	mov	word ptr ds:[LIBRARY_DICT_POS], ax	;@08E5F
	mov	ax, word ptr [si+FL_DICT_POS+2]	;@08E62
	mov	word ptr ds:[LIBRARY_DICT_POS+2], ax	;@08E65
ifndef	IDE
ifdef	TLINKX
	mov	ax, word ptr [si]	;=08C85
else
	cmp	byte ptr [si+FL_CACHED], 1	;@08E68
	jne	@@15	;@08E6C
	cmp	word ptr [si+FL_CACHE_HANDLE], 1000h	;@08E6E
	jae	@@14	;@08E73
	push	si	;@08E75
	lea	bx, [si+FL_CACHE_HANDLE]	;@08E76
	push	ds	;@08E79
	push	bx	;@08E7A
	call	far ptr HEAP_MODE_SET_BIT13	;@08E7B
	pop	si	;@08E80
	and	ax, ax	;@08E81
	je	@@14	;@08E83
	mov	byte ptr [si+FL_CACHED], 0	;@08E85
	jmp	short @@15	;@08E89
@@14:	mov	bx, ds	;@08E8B
	mov	di, 144Eh	;@08E8D
	sub	ax, ax	;@08E90
	mov	cx, word ptr [si+FL_CACHE_SIZE]	;@08E92
	mov	ds, word ptr [si+FL_CACHE_HANDLE]	;@08E95
	mov	es, bx	;@08E98
	xchg	ax, si	;@08E9A
	cld	;@08E9B
	shr	cx, 1	;@08E9C
	rep movsw	;@08E9E
	rcl	cx, 1	;@08EA0
	rep movsb	;@08EA2
	xchg	ax, si	;@08EA4
	mov	ds, bx	;@08EA5
	mov	word ptr ds:[INPUT_BUFFER_END], di	;@08EA7
	mov	byte ptr [si+FL_CACHED], 0	;@08EAB
	push	ds	;@08EAF
	lea	ax, [si+FL_CACHE_HANDLE]	;@08EB0
	push	ax	;@08EB3
	call	far ptr FREE_HANDLE_BLOCK	;@08EB4
	jmp	short @@19	;@08EB9
endif
endif
ifndef	TLINKX
@@15:	mov	ax, word ptr [si]	;@08EBB
endif
	and	ax, ax	;@08EBD
	je	@@16	;@08EBF
	mov	word ptr ds:[INPUT_FILE_HANDLE], ax	;@08EC1
	mov	bx, ax	;@08EC4
	xor	cx, cx	;@08EC6
	mov	dx, cx	;@08EC8
	mov	ax, 4200h	;@08ECA
ifdef	IDE
	call	SEEK_FILE	;+7E77
else
	call	DOS_CALL	;@08ECD
endif
	jmp	short @@17	;@08ED0
@@16:	push	ds	;@08ED2
	mov	dx, INPUT_FILE_NAME	;@08ED3
ifdef	IDE
	push	ds	;+7E80
	pop	es	;+7E81
	mov	bx, TABLES_SEGMENT_WORD	;+7E82
	xor	ax, ax	;+7E85
else
	mov	ax, 3D00h	;@08ED6
endif
	call	OPEN_FILE	;@08ED9
	pop	ds	;@08EDC
	mov	word ptr ds:[INPUT_FILE_HANDLE], ax	;@08EDD
@@17:	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@08EE0
	mov	ah, 3Fh	;@08EE4
	mov	dx, INPUT_BUFFER	;@08EE6
	mov	cx, INPUT_BUFFER_SIZE	;@08EE9
	call	DOS_CALL	;@08EEC
	or	ax, ax	;@08EEF
ifdef	IDE
	je	@@11	;+7E9F
else
ifdef	TLINKX
	je	@@12	;=08CBB
	add	word ptr ds:[FILE_READ_POS], ax	;=08CBD
else
	jne	@@18	;@08EF1
	jmp	@@12	;@08EF3
endif
endif
ifndef	TLINKX
@@18:	add	word ptr ds:[FILE_READ_POS], ax	;@08EF6
endif
	adc	word ptr ds:[FILE_READ_POS+2], 0	;@08EFA
	add	dx, ax	;@08EFF
	mov	word ptr ds:[INPUT_BUFFER_END], dx	;@08F01
@@19:	push	bp	;@08F05
	call	READ_MODULE	;@08F06
	pop	bp	;@08F09
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@08F0A
	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@08F0E
	cmp	byte ptr ds:[PASS_TWO_FLAG], 1	;@08F12
ifdef	IDE
	je	@@26	;+7EC2
else
ifdef	TLINKX
	je	@@21	;=08CDE
else
	je	@@20	;@08F17
endif
endif
	cmp	word ptr ds:[FILE_CACHING_ENABLED], 0	;@08F19
ifdef	IDE
	je	@@26	;+7EC9
else
	je	@@21	;@08F1E
endif
ifndef	IDE
ifndef	TLINKX
	cmp	byte ptr [si+FL_CACHED], 0	;@08F20
	je	@@22	;@08F24
endif
endif
ifdef	IDE
	jmp	short @@22	;+7ECB
else
ifndef	TLINKX
	jmp	short @@21	;@08F26
endif
endif
ifndef	TLINKX
@@20:
endif
ifdef	IDE
@@26:	mov	word ptr [si], 0	;+7ECD
	push	bx	;+7ED1
	OUTCALL	IDE_CLOSE	;+7ED2
else
ifndef	TLINKX
	cmp	byte ptr [si+FL_CACHED], 0	;@08F28
	je	@@21	;@08F2C
	push	bx	;@08F2E
	push	ds	;@08F2F
	add	si, 0Ch	;@08F30
	push	si	;@08F33
	call	far ptr FREE_HANDLE_BLOCK	;@08F34
	pop	bx	;@08F39
endif
	jmp	short @@22	;@08F3A
@@21:	mov	word ptr [si], 0	;@08F3C
	call	CLOSE_FILE	;@08F40
endif
ifdef	IDE
@@21:
endif
@@22:	mov	word ptr ds:[INPUT_FILE_HANDLE], 0FFFFh	;@08F43
	add	word ptr ds:[CURRENT_LIBRARY_ENTRY], FILE_ENTRY_SIZE	;@08F49
	les	si, dword ptr ds:[DATA_SEGMENT_PTR]	;@08F4E
	mov	es, word ptr es:[si]	;@08F52
	pop	si	;@08F55
	mov	si, word ptr es:[si-2]	;@08F56
	jmp	@@1	;@08F5A
@@23:	mov	sp, bp	;@08F5D
	pop	bp	;@08F5F
	ret	;@08F60
; HEAP_CALLBACK_PTR, HEAP_CALLBACK: the far routine the heap calls back (retf 8): for request 1,
; it clears 0Ah and the block's flag byte; it returns 1.
ifdef	IDE
; TOUCH_BLOCK: SI = the address of a word that is a segment, or below 1000h a handle of the heap. HEAP_MODE_SET_BIT13 brings the
; block into memory, and the word becomes its segment. LOADSEG and LOADTAB call this before each use.
TOUCH_BLOCK:	cmp	word ptr [si], 1000h	;+7F06
	jb	@@1	;+7F0A
	ret	;+7F0C
@@1:	push	ax	;+7F0D
	push	bx	;+7F0E
	push	cx	;+7F0F
	push	dx	;+7F10
	push	si	;+7F11
	push	di	;+7F12
	push	es	;+7F13
	push	ds	;+7F14
	push	bp	;+7F15
	mov	ds, TABLES_SEGMENT	;+7F16
	push	ds	;+7F1B
	push	si	;+7F1C
	OUTCALL	HEAP_MODE_SET_BIT13	;+7F1D
	or	ax, ax	;+7F33
	je	@@2	;+7F35
	nop	;+7F37
@@2:	pop	bp	;+7F38
	pop	ds	;+7F39
	pop	es	;+7F3A
	pop	di	;+7F3B
	pop	si	;+7F3C
	pop	dx	;+7F3D
	pop	cx	;+7F3E
	pop	bx	;+7F3F
	pop	ax	;+7F40
	ret	;+7F41
else
ifndef	TLINKX
HEAP_CALLBACK_PTR	dd	HEAP_CALLBACK	;@08F61
@@24:	push	si	;@08F65
	push	di	;@08F66
	push	ax	;@08F67
	call	far ptr HEAP_SPACE_BELOW_LIMIT	;@08F68
	pop	bx	;@08F6D
	shr	dx, 1	;@08F6E
	rcr	ax, 1	;@08F70
	shr	dx, 1	;@08F72
	rcr	ax, 1	;@08F74
	sub	ax, bx	;@08F76
	sbb	dl, dh	;@08F78
	jl	@@25	;@08F7A
	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@08F7C
	mov	word ptr [si+FL_CACHE_SIZE], bx	;@08F80
	push	ds	;@08F83
	add	si, 0Ch	;@08F84
	push	si	;@08F87
	push	bx	;@08F88
	call	far ptr POOL_INIT	;@08F89
	and	ax, ax	;@08F8E
	jne	@@25	;@08F90
	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@08F92
	mov	byte ptr [si+FL_CACHED], 1	;@08F96
	mov	es, word ptr [si+FL_CACHE_HANDLE]	;@08F9A
	sub	di, di	;@08F9D
	mov	cx, word ptr [si+FL_CACHE_SIZE]	;@08F9F
	mov	ax, 144Eh	;@08FA2
	cld	;@08FA5
	xchg	ax, si	;@08FA6
	shr	cx, 1	;@08FA7
	rep movsw	;@08FA9
	rcl	cx, 1	;@08FAB
	rep movsb	;@08FAD
	xchg	ax, si	;@08FAF
	push	ds	;@08FB0
	lea	ax, [si+FL_CACHE_HANDLE]	;@08FB1
	push	ax	;@08FB4
	push	word ptr cs:HEAP_CALLBACK_PTR+2	;@08FB5
	push	word ptr cs:HEAP_CALLBACK_PTR	;@08FBA
	call	far ptr SET_NODE_INFO	;@08FBF
	push	ds	;@08FC4
	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@08FC5
	lea	ax, [si+FL_CACHE_HANDLE]	;@08FC9
	push	ax	;@08FCC
	call	far ptr HEAP_MODE_SET_BITS56	;@08FCD
	pop	di	;@08FD2
	pop	si	;@08FD3
	ret	;@08FD4
@@25:	mov	byte ptr ds:[MODULE_CACHE_ENABLED], 0	;@08FD5
	pop	di	;@08FDA
	pop	si	;@08FDB
	ret	;@08FDC
; HEAP_CALLBACK: (far, called by the heap with four word arguments) a cached module's block is being discarded (reason 1): stop caching modules and clear the module's cached flag.
HEAP_CALLBACK:	push	bp	;@08FDD
	mov	bp, sp	;@08FDE
	push	ds	;@08FE0
	mov	ds, word ptr cs:DATA_SEGMENT	;@08FE1
	cmp	word ptr [bp+HC_REQUEST], 1	;@08FE6
	jne	@@1	;@08FEA
	mov	byte ptr ds:[MODULE_CACHE_ENABLED], 0	;@08FEC
	mov	bx, word ptr [bp+HC_HANDLE]	;@08FF1
	sub	bx, 0Ch	;@08FF4
	mov	byte ptr [bx+FL_CACHED], 0	;@08FF7
@@1:	mov	ax, 1	;@08FFB
	pop	ds	;@08FFE
	pop	bp	;@08FFF
	retf	8	;@09000
endif
endif
; SEEK_NEXT_LINKED_MODULE: (pass 2, in a library; entered by jmp) find the next module entry of
; this library that is linked (MD_LINK_ORDER 2 or more) and go on reading at it (jmp NEXT_RECORD):
; from the record buffer if its page (MD_LIBRARY_PAGE) is there, else seek to it and refill.
; When there is none (the next entry's page is not higher, or the module pools end) it sets
; CURRENT_MODULE and returns, which ends this library.
SEEK_NEXT_LINKED_MODULE:	mov	dx, word ptr es:[di+MD_LIBRARY_PAGE]	;@09003
	push	si	;@09007
	mov	si, MODULE_POOLS	;@09008
	push	si	;@0900B
	mov	si, word ptr [si+PL_FREE]	;@0900C
	sub	si, 18h	;@0900F
@@1:	mov	bl, byte ptr es:[di+MD_DEBUG_KIND]	;@09012
	mov	bh, 0	;@09016
	add	di, word ptr cs:BUILTIN_NAMES[bx]	;@09018
	cmp	di, si	;@0901D
	jae	@@4	;@0901F
@@2:	cmp	dx, word ptr es:[di+MD_LIBRARY_PAGE]	;@09021
	jae	@@5	;@09025
	cmp	word ptr es:[di+MD_LINK_ORDER], 2	;@09027
	jb	@@1	;@0902C
	add	sp, 2	;@0902E
	pop	si	;@09031
	mov	word ptr ds:[CURRENT_MODULE], di	;@09032
	mov	ax, word ptr es:[di+MD_LIBRARY_PAGE]	;@09036
	mul	word ptr ds:[LIBRARY_PAGE_SIZE]	;@0903A
	cmp	dx, word ptr ds:[FILE_READ_POS+2]	;@0903E
	ja	@@7	;@09042
	jb	@@3	;@09044
	cmp	ax, word ptr ds:[FILE_READ_POS]	;@09046
	jae	@@7	;@0904A
@@3:	mov	si, INPUT_BUFFER	;@0904C
	sub	ax, word ptr ds:[BUFFER_FILE_POS]	;@0904F
	add	si, ax	;@09053
	jmp	NEXT_RECORD	;@09055
@@4:	pop	si	;@09058
	cmp	si, MODULE_POOL2_FREE-2	;@09059
	ja	@@6	;@0905D
	and	di, 3	;@0905F
	add	si, 8	;@09062
	push	si	;@09065
	push	di	;@09066
	and	di, 3	;@09067
	shl	di, 1	;@0906A
	shl	di, 1	;@0906C
	shl	di, 1	;@0906E
	LOADSEG	es, <di+MODULE_POOL_SEGMENTS>	;@09070
	pop	di	;@09074
	jmp	@@2	;@09075
@@5:	add	sp, 2	;@09077
@@6:	mov	word ptr ds:[CURRENT_MODULE], di	;@0907A
	pop	si	;@0907E
	ret	;@0907F
@@7:	mov	cx, ax	;@09080
	and	ax, 0FC00h	;@09082
	xor	cx, ax	;@09085
	push	cx	;@09087
	mov	cx, dx	;@09088
	xchg	ax, dx	;@0908A
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@0908B
	mov	ax, 4200h	;@0908F
ifdef	IDE
	call	SEEK_FILE	;+7FD8
else
	call	DOS_CALL	;@09092
endif
	mov	word ptr ds:[BUFFER_FILE_POS], ax	;@09095
	mov	word ptr ds:[BUFFER_FILE_POS+2], dx	;@09098
	mov	word ptr ds:[FILE_READ_POS], ax	;@0909C
	mov	word ptr ds:[FILE_READ_POS+2], dx	;@0909F
	mov	cx, INPUT_BUFFER_SIZE	;@090A3
	cmp	byte ptr ds:[INPUT_IS_LIBRARY], 0	;@090A6
	je	@@8	;@090AB
	sub	ax, word ptr ds:[LIBRARY_DICT_POS]	;@090AD
	sbb	dx, word ptr ds:[LIBRARY_DICT_POS+2]	;@090B1
	not	dx	;@090B5
	neg	ax	;@090B7
	sbb	dx, -1	;@090B9
	jne	@@8	;@090BC
	cmp	ax, cx	;@090BE
	ja	@@8	;@090C0
	xchg	ax, cx	;@090C2
@@8:	mov	ah, 3Fh	;@090C3
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@090C5
	mov	dx, INPUT_BUFFER	;@090C9
	call	DOS_CALL	;@090CC
	add	word ptr ds:[FILE_READ_POS], ax	;@090CF
	adc	word ptr ds:[FILE_READ_POS+2], 0	;@090D3
	add	ax, INPUT_BUFFER	;@090D8
	mov	word ptr ds:[INPUT_BUFFER_END], ax	;@090DB
	pop	si	;@090DE
	add	si, INPUT_BUFFER	;@090DF
	jmp	NEXT_RECORD	;@090E3
; PUT_MODULE_NAME: the current module's name ([MODULE_NAME]).
PUT_MODULE_NAME:	mov	si, word ptr ds:[MODULE_NAME]	;@090E6
	call PUT_PLAIN_NAME	;@090EA
	ret	;@090ED
; UNUSED_PUT_MODULE_NAME: PUT_PLAIN_NAME of the name (MD_NAME) of module entry SI (nothing calls
; this) (formerly UNUSED_PUT_NAME).
UNUSED_PUT_MODULE_NAME:	push	si	;@090EE
	and	si, 3	;@090EF
	shl	si, 1	;@090F2
	shl	si, 1	;@090F4
	shl	si, 1	;@090F6
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@090F8
	pop	si	;@090FC
	mov	si, word ptr es:[si]	;@090FD
	call	PUT_PLAIN_NAME	;@09100
	ret	;@09103
; END_MESSAGE: end a message line and stop copying to the console.
END_MESSAGE:	call PUT_NEWLINE	;@09104
	call CONSOLE_OFF	;@09107
	ret	;@0910A
; HASH_NAME_DS: HASH_NAME of a name in DS.
HASH_NAME_DS:	mov	word ptr ds:[HASH_NAME_SEGMENT], ds	;@0910B
; HASH_NAME: copy the counted name at [HASH_NAME_SEGMENT]:SI to 547Ah (upper-cased unless
; [CASE_SENSITIVE]; AH's bits ORed into the length byte, and compared with it) and look it up
; in the hash table at 347Ah. A missing name gets a new name entry (NM_SYMBOL FFFFh) at the end
; of its bucket chain, unless HASH_LOOKUP_MODE is 2, when carry is returned. ES:BX = the name
; entry, carry clear; SI is left after the source name.
HASH_NAME:	push	bp	;@0910F
	push	dx	;@09110
	push	di	;@09111
	mov	dl, byte ptr ds:[CASE_SENSITIVE]	;@09112
	push	ds	;@09116
	pop	es	;@09117
	mov	di, HASH_NAME_BUFFER	;@09118
	mov	ds, word ptr ds:[HASH_NAME_SEGMENT]	;@0911B
	cld	;@0911F
	lodsb	;@09120
	and	al, 3Fh	;@09121
	mov	bx, ax	;@09123
	or	ah, al	;@09125
	mov	byte ptr es:[di], ah	;@09127
	inc	di	;@0912A
	mov	ah, 0	;@0912B
	mov	cx, ax	;@0912D
	jcxz	@@5	;@0912F
	push	cx	;@09131
	or	dl, dl	;@09132
	jne	@@3	;@09134
@@1:	lodsb	;@09136
	cmp	al, 61h	;@09137
	jb	@@2	;@09139
	cmp	al, 7Ah	;@0913B
	ja	@@2	;@0913D
	sub	al, 20h	;@0913F
@@2:	stosb	;@09141
	xor	bl, al	;@09142
	rol	bx, 1	;@09144
	loop	@@1	;@09146
	jmp	short @@4	;@09148
@@3:	lodsb	;@0914A
	stosb	;@0914B
	xor	bl, al	;@0914C
	rol	bx, 1	;@0914E
	dec	cx	;@09150
	je	@@4	;@09151
	lodsb	;@09153
	stosb	;@09154
	xor	bl, al	;@09155
	rol	bx, 1	;@09157
	loop	@@3	;@09159
@@4:	pop	ax	;@0915B
@@5:	push	si	;@0915C
	inc	ax	;@0915D
	push	es	;@0915E
	pop	ds	;@0915F
	xor	bl, bh	;@09160
	mov	si, HASH_NAME_BUFFER	;@09162
	and	bx, NAME_HASH_BYTES-2	;@09165
	mov	word ptr ds:[HASH_BUCKET], bx	;@09169
	add	bx, DEF_HASH_TABLE	;@0916D
	mov	dx, ds	;@09171
	mov	di, word ptr [bx]	;@09173
	cmp	di, -1	;@09175
	je	@@10	;@09178
	mov	dx, si	;@0917A
@@6:	mov	bp, di	;@0917C
	mov	cx, ax	;@0917E
	push	di	;@09180
	and	di, 3	;@09181
	shl	di, 1	;@09184
	shl	di, 1	;@09186
	shl	di, 1	;@09188
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>	;@0918A
	pop	di	;@0918E
	inc	di	;@0918F
	inc	di	;@09190
	repe cmpsb	;@09191
	jne	@@9	;@09193
@@7:	mov	bx, bp	;@09195
	pop	si	;@09197
	pop	di	;@09198
	pop	dx	;@09199
	pop	bp	;@0919A
	clc	;@0919B
	ret	;@0919C
@@8:	pop	si	;@0919D
	pop	di	;@0919E
	pop	dx	;@0919F
	pop	bp	;@091A0
	stc	;@091A1
	ret	;@091A2
@@9:	mov	si, dx	;@091A3
	lea	bx, [bp+HN_CHAIN_LINK]	;@091A5
	mov	di, word ptr es:[bx]	;@091A8
	cmp	di, -1	;@091AB
	jne	@@6	;@091AE
	xor	dx, dx	;@091B0
@@10:	cmp	byte ptr ds:[HASH_LOOKUP_MODE], 2	;@091B2
	je	@@8	;@091B7
	mov	cx, ax	;@091B9
	add	ax, 7	;@091BB
	and	al, 0FCh	;@091BE
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@091C0
	je	@@11	;@091C5
	add	ax, 4	;@091C7
@@11:	push	bx	;@091CA
	mov	bx, word ptr ds:[NAME_LIST_CURRENT_POOL]	;@091CB
	les	di, dword ptr [bx+PL_FREE]	;@091CF
	add	di, ax	;@091D2
	cmp	di, word ptr [bx]	;@091D4
	ja	@@15	;@091D6
	xchg	word ptr [bx+PL_FREE], di	;@091D8
ifdef	IDE
	LOADSEG	es, <bx+4>	;+812F
endif
	pop	bx	;@091DB
@@12:	xor	ax, ax	;@091DC
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@091DE
	je	@@13	;@091E3
	stosw	;@091E5
	stosw	;@091E6
@@13:	dec	ax	;@091E7
	stosw	;@091E8
	push	di	;@091E9
	stosw	;@091EA
	shr	cx, 1	;@091EB
	rep movsw	;@091ED
	rcl	cx, 1	;@091EF
	rep movsb	;@091F1
	pop	di	;@091F3
	push	ds	;@091F4
	and	dx, dx	;@091F5
	jne	@@14	;@091F7
	inc	bx	;@091F9
	inc	bx	;@091FA
	push	bx	;@091FB
	and	bx, 3	;@091FC
	shl	bx, 1	;@091FF
	shl	bx, 1	;@09201
	shl	bx, 1	;@09203
	LOADSEG	ds, <bx+NAME_POOL_SEGMENTS>	;@09205
	pop	bx	;@09209
	dec	bx	;@0920A
	dec	bx	;@0920B
@@14:	mov	word ptr [bx], di	;@0920C
	mov	bp, di	;@0920E
	pop	ds	;@09210
ifdef	IDE
	push	bp	;+8176
	and	bp, 3	;+8177
	shl	bp, 1	;+817A
	shl	bp, 1	;+817C
	shl	bp, 1	;+817E
	LOADSEG	es, <bp+NAME_POOL_SEGMENTS>	;+8180
	pop	bp	;+818B
endif
ifdef	TLINKX
	jmp	@@7	;=08F1C
else
	JMPN	@@7	;@09211
endif
@@15:	call	POOL_ALLOC_CHAIN	;@09213
	pop	bx	;@09216
	jae	@@12	;@09217
; GOTO_TABLE_OVERFLOW: TABLE_OVERFLOW, for a jump from further away.
GOTO_TABLE_OVERFLOW:	call	TABLE_OVERFLOW	;@09219
; FIND_NAME: BX = the symbol of a name (HASH_NAME, which adds the name if new). Carry set when the
; name has no symbol, or the symbol is not SYF_REFERENCED and its segment was dropped (SD_ACBP
; FFh). ES is the symbol pool only when the symbol is SYF_REFERENCED, else SEGDEF_TABLE_SEG.
FIND_NAME:	call	HASH_NAME	;@0921C
	cmp	word ptr es:[bx], -1	;@0921F
	jne	@@2	;@09223
@@1:	stc	;@09225
	ret	;@09226
@@2:	mov	bx, word ptr es:[bx]	;@09227
	push	bx	;@0922A
	and	bx, 3	;@0922B
	shl	bx, 1	;@0922E
	shl	bx, 1	;@09230
	shl	bx, 1	;@09232
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@09234
	pop	bx	;@09238
	test	byte ptr es:[bx+SY_FLAGS], 1	;@09239
	jne	@@3	;@0923E
	push	bx	;@09240
	mov	bx, word ptr es:[bx]	;@09241
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@09244
	cmp	byte ptr es:[bx+SD_ACBP], 0FFh	;@09248
	pop	bx	;@0924D
	je	@@1	;@0924E
@@3:	clc	;@09250
	ret	;@09251
; SORT: heap sort of the word entries at ES:0, CX bytes long (2 bytes an entry); BP is the
; compare routine, called with SI and DI, carry when SI goes before DI (inferred). Used for the
; debug lists, segment and export lists and the map's publics.
SORT:	cmp	cx, 2	;@09252
	ja	@@1	;@09255
	ret	;@09257
@@1:	mov	dx, cx	;@09258
	shr	dx, 1	;@0925A
	and	dx, -2	;@0925C
@@2:	mov	ax, dx	;@0925F
	mov	bx, ax	;@09261
@@3:	shl	bx, 1	;@09263
	cmp	bx, cx	;@09265
	ja	@@5	;@09267
	mov	si, word ptr es:[bx-2]	;@09269
	je	@@4	;@0926D
	mov	di, word ptr es:[bx]	;@0926F
	call	bp	;@09272
	jae	@@4	;@09274
	add	bx, 2	;@09276
	mov	si, di	;@09279
@@4:	mov	di, si	;@0927B
	mov	si, ax	;@0927D
	mov	si, word ptr es:[si-2]	;@0927F
	call	bp	;@09283
	jae	@@5	;@09285
	mov	word ptr es:[bx-2], si	;@09287
	mov	si, ax	;@0928B
	mov	word ptr es:[si-2], di	;@0928D
	mov	ax, bx	;@09291
	jmp	@@3	;@09293
@@5:	sub	dx, 2	;@09295
	jne	@@2	;@09298
	mov	dx, cx	;@0929A
	sub	dx, 2	;@0929C
@@6:	sub	bx, bx	;@0929F
	mov	ax, word ptr es:[bx]	;@092A1
	mov	di, dx	;@092A4
	push	word ptr es:[di]	;@092A6
	mov	word ptr es:[di], ax	;@092A9
	sub	dx, 2	;@092AC
@@7:	mov	ax, bx	;@092AF
	inc	bx	;@092B1
	shl	bx, 1	;@092B2
	cmp	bx, dx	;@092B4
	ja	@@9	;@092B6
	mov	si, word ptr es:[bx]	;@092B8
	je	@@8	;@092BB
	mov	di, word ptr es:[bx+2]	;@092BD
	call	bp	;@092C1
	jae	@@8	;@092C3
	mov	si, di	;@092C5
	add	bx, 2	;@092C7
@@8:	mov	di, ax	;@092CA
	mov	word ptr es:[di], si	;@092CC
	jmp	@@7	;@092CF
@@9:	pop	di	;@092D1
@@10:	or	ax, ax	;@092D2
	je	@@11	;@092D4
	mov	bx, ax	;@092D6
	shr	bx, 1	;@092D8
	dec	bx	;@092DA
	and	bx, -2	;@092DB
	mov	si, word ptr es:[bx]	;@092DE
	call	bp	;@092E1
	jae	@@11	;@092E3
	xchg	ax, bx	;@092E5
	mov	word ptr es:[bx], si	;@092E6
	jmp	@@10	;@092E9
@@11:	mov	bx, ax	;@092EB
	mov	word ptr es:[bx], di	;@092ED
	or	dx, dx	;@092F0
	jne	@@6	;@092F2
	ret	;@092F4
ifdef	IDE
; SHOW_PROGRESS: tell the IDE's status window the file (name at SI in the text of LINKTEXT) and the pass, 1 or 2.
SHOW_PROGRESS:	push	ax	;+827E
	push	bx	;+827F
	push	cx	;+8280
	push	dx	;+8281
	push	es	;+8282
	push	ds	;+8283
	push	bp	;+8284
	mov	al, byte ptr ds:[PASS_TWO_FLAG]	;+8285
	lds	bx, ds:[DATA_SEGMENT_PTR]	;+8288
	mov	ds, word ptr [bx]	;+828C
	push	ds	;+828E
	push	si	;+828F
	inc	al	;+8290
	cbw	;+8292
	push	ax	;+8293
	push	ss	;+8294
	pop	ds	;+8295
	OUTCALL	SHOWLINKMODULE	;+8296
	pop	bp	;+82AC
	pop	ds	;+82AD
	pop	es	;+82AE
	pop	dx	;+82AF
	pop	cx	;+82B0
	pop	bx	;+82B1
	pop	ax	;+82B2
	ret	;+82B3
endif
; PUT_DECIMAL_PADDED: AX in decimal, right-aligned in CX+1 columns (CX spaces less one per extra
; digit, at least one space; CX must be at least the digit count; recursive, a digit per call).
PUT_DECIMAL_PADDED:	cmp	ax, 0Ah	;@092F5
	jb	@@1	;@092F8
	push	dx	;@092FA
	push	bx	;@092FB
	mov	bx, 0Ah	;@092FC
	sub	dx, dx	;@092FF
	div	bx	;@09301
	pop	bx	;@09303
	dec	cx	;@09304
	call	PUT_DECIMAL_PADDED	;@09305
	mov	ax, dx	;@09308
	pop	dx	;@0930A
	jmp	short @@3	;@0930B
@@1:	push	ax	;@0930D
	mov	al, 20h	;@0930E
@@2:	mov	al, 20h	;@09310
	call	PUT_CHAR	;@09312
	loop	@@2	;@09315
	pop	ax	;@09317
@@3:	add	al, 30h	;@09318
	call	PUT_CHAR	;@0931A
	ret	;@0931D
; PUT_LINEAR_ADDRESS: frame BX plus the 20-bit offset DL:AX as one five-digit hex address,
; then "H ".
PUT_LINEAR_ADDRESS:	mov	dh, 0Fh	;@0931E
	and	dl, dh	;@09320
	and	dh, al	;@09322
	xor	al, dh	;@09324
	or	al, dl	;@09326
	mov	cl, 4	;@09328
	ror	ax, cl	;@0932A
	add	ax, bx	;@0932C
	call PUT_HEX_WORD	;@0932E
	mov	al, dh	;@09331
	call PUT_HEX_DIGIT	;@09333
	call PUT_INLINE	;@09336
	db	2, 48h, 20h	;@09339
	ret	;@0933C
; PUT_NAME_PADDED: a name (PUT_PLAIN_NAME), then spaces up to CX columns, and always one more.
PUT_NAME_PADDED:	push	cx	;@0933D
	call PUT_PLAIN_NAME	;@0933E
	mov	al, 20h	;@09341
	sub	cx, word ptr ds:[LAST_NAME_LENGTH]	;@09343
	jbe	@@2	;@09347
@@1:	call PUT_CHAR	;@09349
	loop	@@1	;@0934C
@@2:	call PUT_CHAR	;@0934E
	pop	cx	;@09351
	ret	;@09352
; DELETE_OUTPUT: (Ctrl-Break, from CTRL_BREAK_HANDLER while the output is being written) delete
; the output file named in the list at 138h (OUTPUT_NAME_LIST), when its name is known
; (OUTPUT_NAME_KNOWN) and DATA_SEGMENT_PTR is set (not FFFFh).
DELETE_OUTPUT:	push	ds	;@09353
ifndef	IDE
	mov	ds, word ptr cs:DATA_SEGMENT	;@09354
	cmp	byte ptr ds:[OUTPUT_NAME_KNOWN], 0	;@09359
	pop	ds	;@0935E
	je	@@2	;@0935F
	push	ds	;@09361
endif
	mov	dx, word ptr ds:[DATA_SEGMENT_PTR]	;@09362
	cmp	dx, -1	;@09366
	je	@@1	;@09369
	mov	dx, word ptr ds:[OUTPUT_NAME_LIST]	;@0936B
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0936F
	mov	ds, word ptr [bx]	;@09373
	add	dx, 2	;@09375
	mov	ah, 41h	;@09378
	int	21h	;@0937A
@@1:	pop	ds	;@0937C
@@2:	ret	;@0937D
; IS_COM_OUTPUT: zero flag set when the output file's extension is .com.
ifndef	IDE
IS_COM_OUTPUT:	mov	di, word ptr ds:[OUTPUT_NAME_LIST]	;@0937E
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@09382
	mov	es, word ptr es:[bx]	;@09386
	add	di, 2	;@09389
	xor	al, al	;@0938C
	mov	cx, 64h	;@0938E
	repne scasb	;@09391
	cmp	word ptr es:[di-4], 6F63h	;@09393
	jne	@@1	;@09399
	cmp	byte ptr es:[di-2], 6Dh	;@0939B
@@1:	ret	;@093A0
endif
; FIND_EXTERNAL_LINK: for the external of index BX (from 4001h), the entry of [CURRENT_MODULE_NUMBER] in its
; symbol's list (+0Ah, at 7A6h); carry when there is none.
FIND_EXTERNAL_LINK:	push	ax	;@093A1
	sub	bx, 4001h	;@093A2
	shl	bx, 1	;@093A6
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@093A8
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@093AC
	mov	bx, word ptr es:[bx]	;@093B0
	push	bx	;@093B3
	and	bx, 3	;@093B4
	shl	bx, 1	;@093B7
	shl	bx, 1	;@093B9
	shl	bx, 1	;@093BB
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@093BD
	pop	bx	;@093C1
	push	bx	;@093C2
	mov	bx, word ptr es:[bx+SY_COMMUNAL_LIST]	;@093C3
	LOADTAB	es, <COMMUNAL_LIST_SEG>	;@093C7
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@093CB
	jmp	short @@2	;@093CE
@@1:	cmp	ax, word ptr es:[bx+CM_MODULE]	;@093D0
	je	@@3	;@093D4
	mov	bx, word ptr es:[bx]	;@093D6
@@2:	cmp	bx, -1	;@093D9
	jne	@@1	;@093DC
	stc	;@093DE
	pop	bx	;@093DF
	jmp	short @@4	;@093E0
@@3:	clc	;@093E2
	add	sp, 2	;@093E3
@@4:	pop	ax	;@093E6
	ret	;@093E7
; FRAME_OF_SEGMENT: AX = the frame value of frame entry SI (GROUP_TABLE_SEG): its number
; (GE_NUMBER) for NE output; else its paragraph, or for an overlay frame (kind 3/4) the
; paragraph of the frame of its first segment's stub segment.
FRAME_OF_SEGMENT:	push	si	;@093E8
	LOADTAB	es, <GROUP_TABLE_SEG>	;@093E9
	mov	ax, word ptr es:[si+GE_NUMBER]	;@093ED
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@093F1
	jne	@@2	;@093F6
	cmp	byte ptr es:[si+GE_KIND], 3	;@093F8
	jl	@@1	;@093FD
	mov	si, word ptr es:[si+GE_FIRST_SEGMENT]	;@093FF
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@09403
	mov	si, word ptr es:[si+SG_STUB_SEGMENT]	;@09407
	mov	si, word ptr es:[si]	;@0940B
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0940E
@@1:	mov	ax, word ptr es:[si+GE_PARAGRAPH]	;@09412
@@2:	pop	si	;@09416
	ret	;@09417
; SYMBOL_IS_LINKED: carry when the symbol DI is defined in a linked module, or (Windows) is an
; import that was used.
SYMBOL_IS_LINKED:	push	di	;@09418
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@09419
	je	@@1	;@0941E
	test	byte ptr es:[di+SY_FLAGS], 20h	;@09420
	jne	@@5	;@09425
@@1:	mov	di, word ptr es:[di+SY_MODULE]	;@09427
	cmp	di, -1	;@0942B
	je	@@3	;@0942E
	push	di	;@09430
	and	di, 3	;@09431
	shl	di, 1	;@09434
	shl	di, 1	;@09436
	shl	di, 1	;@09438
	LOADSEG	es, <di+MODULE_POOL_SEGMENTS>	;@0943A
	pop	di	;@0943E
	cmp	word ptr es:[di+MD_LINK_ORDER], 2	;@0943F
	jb	@@3	;@09444
@@2:	stc	;@09446
	jmp	short @@4	;@09447
@@3:	clc	;@09449
@@4:	pop	di	;@0944A
	lahf	;@0944B
	push	di	;@0944C
	and	di, 3	;@0944D
	shl	di, 1	;@09450
	shl	di, 1	;@09452
	shl	di, 1	;@09454
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@09456
	pop	di	;@0945A
	sahf	;@0945B
	ret	;@0945C
@@5:	mov	di, word ptr es:[di+SY_IMPORT]	;@0945D
	LOADTAB	es, <IMPORT_TABLE_SEG>	;@09461
	cmp	word ptr es:[di+IMP_REFERENCED], 0	;@09465
	jne	@@2	;@0946A
	jmp	@@3	;@0946C
; CLOSE_CACHED_FILE: (OPEN_FILE, too many open files) stop keeping input files open
; (FILE_CACHING_ENABLED = 0) and close the first one in the file table that is open; carry when
; there is none.
CLOSE_CACHED_FILE:	mov	word ptr ds:[FILE_CACHING_ENABLED], 0	;@0946E
	mov	cx, word ptr ds:[FILE_COUNT]	;@09474
	jcxz	@@2	;@09478
	mov	si, word ptr ds:[FILE_TABLE]	;@0947A
@@1:	mov	bx, word ptr [si]	;@0947E
	and	bx, bx	;@09480
	jne	@@3	;@09482
	add	si, FILE_ENTRY_SIZE	;@09484
	loop	@@1	;@09487
@@2:	stc	;@09489
	ret	;@0948A
@@3:	mov	word ptr [si], 0	;@0948B
	push	dx	;@0948F
ifdef	IDE
	push	bx	;+8457
	OUTCALL	IDE_CLOSE	;+8458
else
	call	CLOSE_FILE	;@09490
endif
	pop	dx	;@09493
	clc	;@09494
	ret	;@09495
; ALLOC_FILE_TABLE: count the object and library files (lists at 136h and 13Ch; FILE_COUNT;
; FILE_LIST_TAIL = the last entry of the library list, 13Ch when empty) and allocate a zeroed
; table (FILE_TABLE) of 0Eh-byte entries for them plus 20h spare ones; then the 200h-byte buffer
; of default library names (20h slots).
ALLOC_FILE_TABLE:	xor	dx, dx	;@09496
	xor	ax, ax	;@09498
	mov	cx, FILE_ENTRY_SIZE	;@0949A
	mov	si, OBJ_FILE_LIST	;@0949D
	call	@@1	;@094A0
	mov	si, LIBRARY_LIST	;@094A3
	call	@@1	;@094A6
	mov	word ptr ds:[FILE_LIST_TAIL], si	;@094A9
	mov	word ptr ds:[FILE_COUNT], dx	;@094AD
	add	ax, 20h*FILE_ENTRY_SIZE	;@094B1
	push	ax	;@094B4
	call	TABLE_ALLOC	;@094B5
	pop	cx	;@094B8
	mov	word ptr ds:[FILE_TABLE], di	;@094B9
	xor	ax, ax	;@094BD
	shr	cx, 1	;@094BF
	rep stosw	;@094C1
	mov	ax, 200h	;@094C3
	call	TABLE_ALLOC	;@094C6
	mov	word ptr ds:[DEFAULT_LIB_NAMES_FREE], di	;@094C9
	add	di, 200h	;@094CD
	mov	word ptr ds:[DEFAULT_LIB_NAMES_END], di	;@094D1
	mov	word ptr ds:[DEFAULT_LIB_SLOTS_LEFT], 20h	;@094D5
	ret	;@094DB
@@1:	push	ds	;@094DC
	mov	es, word ptr TABLES_SEGMENT	;@094DD
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@094E2
	mov	ds, word ptr [bx]	;@094E6
@@2:	mov	bx, word ptr es:[si]	;@094E8
	push	ds	;@094EB
	pop	es	;@094EC
	and	bx, bx	;@094ED
	je	@@3	;@094EF
	add	ax, cx	;@094F1
	inc	dx	;@094F3
	mov	si, bx	;@094F4
	jmp	@@2	;@094F6
@@3:	pop	ds	;@094F8
	ret	;@094F9
; TABLE_ALLOC: AX more bytes at the top of TLINK's tables ([TABLE_ALLOC_PTR]), up to their limit
; ([TABLE_ALLOC_LIMIT]).
TABLE_ALLOC:	mov	di, word ptr ds:[TABLE_ALLOC_PTR]	;@094FA
	add	ax, di	;@094FE
	mov	word ptr ds:[TABLE_ALLOC_PTR], ax	;@09500
	cmp	ax, word ptr ds:[TABLE_ALLOC_LIMIT]	;@09503
ifdef	IDE
	jb	@@2	;+84E2
@@3:	add	word ptr ds:[TABLE_ALLOC_LIMIT], 400h	;+84E4
	jb	@@1	;+84EA
	cmp	ax, word ptr ds:[TABLE_ALLOC_LIMIT]	;+84EC
	jae	@@3	;+84F0
	push	di	;+84F2
	push	ss	;+84F3
	mov	ax, offset LINKER_TABLES_SEGMENT	;+84F4
	push	ax	;+84F7
	push	ss	;+84F8
	push	ax	;+84F9
	push	word ptr ds:[TABLE_ALLOC_LIMIT]	;+84FA
	push	ss	;+84FE
	push	ax	;+84FF
	OUTCALL	UNFIXHEAPNODE	;+8500
	OUTCALL	RESIZE_POOL_BLOCK	;+8516
	OUTCALL	FIX_HEAP_NODE_LOW	;+852C
	mov	ds, TABLES_SEGMENT	;+8542
	pop	di	;+8547
	and	ax, ax	;+8548
	jne	@@1	;+854A
else
	jae	@@1	;@09507
endif
@@2:	push	ds	;@09509
	pop	es	;@0950A
	ret	;@0950B
@@1:	jmp	OUT_OF_MEMORY	;@0950C
; GET_SWITCH_CHAR: DOS's switch character (int 21h AX=3700h) in AL.
GET_SWITCH_CHAR:	push	dx	;@0950F
	mov	ax, 3700h	;@09510
	int	21h	;@09513
	mov	al, dl	;@09515
	pop	dx	;@09517
	ret	;@09518
; CLASS_KIND, SEGMENT_KIND: what a segment is, from its class (SI) and ACBP (AL); AX = FFh the
; stack (class STACK with stack combine), 2 STUBSEG, 4 @OVYDATA or 3 the overlay class (only
; when OVERLAYS_PRESENT), FDh __GHOST__, 1 a class ending in CODE, else 0 (also no class).
; SEGMENT_KIND takes them from the SEGDEF entry at ES:SI.
CLASS_KIND:	push	bx	;@09519
	push	ds	;@0951A
	mov	ah, 0	;@0951B
	cmp	si, word ptr ds:[STACK_NAME]	;@0951D
	jne	@@1	;@09521
	inc	ah	;@09523
@@1:	and	al, 1Ch	;@09525
	cmp	al, 14h	;@09527
	jne	@@2	;@09529
	inc	ah	;@0952B
@@2:	mov	al, 0FFh	;@0952D
	dec	ah	;@0952F
	jg	@@5	;@09531
	mov	al, 2	;@09533
	cmp	si, word ptr ds:[STUBSEG_NAME]	;@09535
	je	@@5	;@09539
	mov	al, 0	;@0953B
	cmp	si, -1	;@0953D
	je	@@5	;@09540
	cmp	byte ptr ds:[OVERLAYS_PRESENT], 0	;@09542
	je	@@3	;@09547
	mov	al, 4	;@09549
	cmp	si, word ptr ds:[OVYDATA_NAME]	;@0954B
	je	@@5	;@0954F
	mov	al, 3	;@09551
	cmp	si, word ptr ds:[OVERLAY_CLASS_NAME]	;@09553
	je	@@5	;@09557
@@3:	mov	al, 0FDh	;@09559
	cmp	si, word ptr ds:[GHOST_NAME]	;@0955B
	je	@@5	;@0955F
	mov	al, 1	;@09561
	push	si	;@09563
	and	si, 3	;@09564
	shl	si, 1	;@09567
	shl	si, 1	;@09569
	shl	si, 1	;@0956B
	LOADSEG	ds, <si+NAME_POOL_SEGMENTS>	;@0956D
	pop	si	;@09571
	mov	bl, byte ptr [si+NM_LENGTH]	;@09572
	and	bx, 3Fh	;@09575
	cmp	bl, 4	;@09578
	jb	@@4	;@0957B
	cmp	word ptr [bx+si+1], 4544h	;@0957D
	jne	@@4	;@09582
	cmp	word ptr [bx+si-1], 4F43h	;@09584
	je	@@5	;@09589
@@4:	mov	al, 0	;@0958B
@@5:	cbw	;@0958D
	pop	ds	;@0958E
	pop	bx	;@0958F
	ret	;@09590
; SEGMENT_KIND: AL = the attributes of segment entry SI, AX = the kind of its class (CLASS_KIND).
SEGMENT_KIND:	push	si	;@09591
	mov	al, byte ptr es:[si+SD_ACBP]	;@09592
	mov	si, word ptr es:[si+SD_CLASS]	;@09596
	call	CLASS_KIND	;@0959A
	pop	si	;@0959D
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0959E
	ret	;@095A2
; PSTRING_TO_ASCIZ: copy a counted string ([bp+P2A_SOURCE]) to [bp+P2A_DEST] as an ASCIZ string.
PSTRING_TO_ASCIZ:	push	bp	;@095A3
	mov	bp, sp	;@095A4
	push	ds	;@095A6
	push	es	;@095A7
	push	si	;@095A8
	push	di	;@095A9
	push	ax	;@095AA
	push	cx	;@095AB
	les	di, dword ptr [bp+P2A_DEST]	;@095AC
	lds	si, dword ptr [bp+P2A_SOURCE]	;@095AF
	lodsb	;@095B2
	mov	cl, al	;@095B3
	and	cx, 3Fh	;@095B5
	rep movsb	;@095B8
	xor	ax, ax	;@095BA
	stosb	;@095BC
	pop	cx	;@095BD
	pop	ax	;@095BE
	pop	di	;@095BF
	pop	si	;@095C0
	pop	es	;@095C1
	pop	ds	;@095C2
	mov	sp, bp	;@095C3
	pop	bp	;@095C5
	ret	8	;@095C6
; CLOSE_OUTPUT: close the map file and the output file.
ifndef	IDE
CLOSE_OUTPUT:	push	bx	;@095C9
	mov	bx, word ptr ds:[MAP_FILE_HANDLE]	;@095CA
	call	CLOSE_FILE	;@095CE
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]	;@095D1
	call	CLOSE_FILE	;@095D5
	pop	bx	;@095D8
	ret	;@095D9
; TERMINATE: (from FAIL_EXIT, the error exit) delete the output file if an output name was given,
; give back EMS and extended memory (SHUTDOWN) and end TLINK with exit code 2.
TERMINATE:	push	ds	;@095DA
	mov	dx, word ptr ds:[OUTPUT_NAME_LIST]	;@095DB
	cmp	dx, 0	;@095DF
	je	@@1	;@095E2
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@095E4
	mov	ds, word ptr [bx]	;@095E8
	add	dx, 2	;@095EA
	push	ds	;@095ED
	push	dx	;@095EE
	call	@@2	;@095EF
@@1:	mov	ax, 2	;@095F2
	push	ax	;@095F5
	call	@@3	;@095F6
	pop	ds	;@095F9
	ret	;@095FA
@@2:	push	bp	;@095FB
	mov	bp, sp	;@095FC
	push	ds	;@095FE
	push	dx	;@095FF
	lds	dx, dword ptr [bp+TRM_DELETE_NAME]	;@09600
	mov	ah, 41h	;@09603
	int	21h	;@09605
	pop	dx	;@09607
	pop	ds	;@09608
	pop	bp	;@09609
	ret	4	;@0960A
@@3:	push	bp	;@0960D
	mov	bp, sp	;@0960E
	call	SHUTDOWN	;@09610
	mov	ax, word ptr [bp+TRM_EXIT_CODE]	;@09613
	mov	ah, 4Ch	;@09616
	int	21h	;@09618
	pop	bp	;@0961A
	ret	2	;@0961B
endif
; INTERNAL_ERROR: "Internal linker error" with a number.
INTERNAL_ERROR:	push	ax	;@0961E
	mov	ax, 2	;@0961F
	push	ax	;@09622
	mov	ax, M_INTERNAL_ERROR	;@09623
	push	ax	;@09626
	call FATAL	;@09627
; SET_OUTPUT_EXTENSION: if the output name got the default extension (OUTPUT_EXT_DEFAULTED), put
; the letters AX, BL in place of its last three: com for /t and /T?c, dll for /T?d and the .DEF
; LIBRARY statement.
SET_OUTPUT_EXTENSION:	cmp	byte ptr ds:[OUTPUT_EXT_DEFAULTED], 1	;@0962A
	jne	@@1	;@0962F
	push	di	;@09631
	push	ax	;@09632
	push	bx	;@09633
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@09634
	mov	es, word ptr es:[bx]	;@09638
	mov	di, word ptr ds:[OUTPUT_NAME_LIST]	;@0963B
	add	di, 2	;@0963F
	xor	al, al	;@09642
	mov	cx, 64h	;@09644
	repne scasb	;@09647
	pop	bx	;@09649
	pop	ax	;@0964A
	mov	word ptr es:[di-4], ax	;@0964B
	mov	byte ptr es:[di-2], bl	;@0964F
	pop	di	;@09653
@@1:	ret	;@09654
; FIND_ENV_STRING: find [bp+FES_NAME] (length [bp+FES_NAME_LENGTH]) among the strings at [bp+FES_ENVIRONMENT].
FIND_ENV_STRING:	push	bp	;@09655
	mov	bp, sp	;@09656
	push	ds	;@09658
	les	di, dword ptr [bp+FES_ENVIRONMENT]	;@09659
@@1:	cmp	byte ptr es:[di], 0	;@0965C
	je	@@2	;@09660
	lds	si, dword ptr [bp+FES_NAME]	;@09662
	mov	cx, word ptr [bp+FES_NAME_LENGTH]	;@09665
	repe cmpsb	;@09668
	je	@@3	;@0966A
	xor	ax, ax	;@0966C
	mov	cx, 0FFFFh	;@0966E
	repne scasb	;@09671
	je	@@1	;@09673
@@2:	xor	ax, ax	;@09675
	mov	dx, ax	;@09677
	jmp	short @@4	;@09679
@@3:	mov	dx, es	;@0967B
	mov	ax, di	;@0967D
@@4:	pop	ds	;@0967F
	mov	sp, bp	;@09680
	pop	bp	;@09682
	ret	0Ah	;@09683
; FIND_PROGRAM_PATH: (DOS 3 and later) the path TLINK was run from, after the environment's
; strings, so that TLINK.CFG can be looked for in its directory.
ifndef	IDE
FIND_PROGRAM_PATH:	push	es	;@09686
	push	cx	;@09687
	push	di	;@09688
ifdef	TLINKX
	db	0BFh, 0A7h, 1	;=09394
else
	db	0BFh	;@09689
	dw	DGROUP
endif
	mov es, di	;@0968C
	mov	di, word ptr es:[DGROUP_ENV_SEGMENT]	;@0968E
	mov	es, di	;@09693
	xor	di, di	;@09695
@@1:	xor	ax, ax	;@09697
	mov	cx, 0FFFFh	;@09699
	repne scasb	;@0969C
	je	@@2	;@0969E
	stc	;@096A0
	jmp	short @@3	;@096A1
@@2:	cmp	byte ptr es:[di], 0	;@096A3
	jne	@@1	;@096A7
	add	di, 3	;@096A9
	mov	dx, es	;@096AC
	mov	ax, di	;@096AE
	clc	;@096B0
@@3:	pop	di	;@096B1
	pop	cx	;@096B2
	pop	es	;@096B3
	ret	;@096B4
endif
; TRY_PATHS: try each directory of a ';'-separated list in turn for a file.
TRY_PATHS:	push	bp	;@096B5
	mov	bp, sp	;@096B6
	sub	sp, 4	;@096B8
	push	ds	;@096BB
	push	si	;@096BC
	lds	si, dword ptr [bp+TP_PATH_LIST]	;@096BD
	mov	byte ptr [bp+TP_END_OF_LIST], 0	;@096C0
@@1:	mov	cx, word ptr [bp+TP_BUFFER_SIZE]	;@096C4
	dec	cx	;@096C7
	les	di, dword ptr [bp+TP_BUFFER]	;@096C8
	lodsb	;@096CB
	or	al, al	;@096CC
	jne	@@3	;@096CE
	jmp	short @@7	;@096D0
@@2:	lodsb	;@096D2
	or	al, al	;@096D3
	jne	@@3	;@096D5
	mov	byte ptr [bp+TP_END_OF_LIST], 1	;@096D7
	jmp	short @@4	;@096DB
@@3:	cmp	al, 3Bh	;@096DD
	je	@@4	;@096DF
	stosb	;@096E1
	loop	@@2	;@096E2
	jmp	short @@7	;@096E4
@@4:	mov	word ptr [bp+TP_PATH_LIST], si	;@096E6
	mov	al, 5Ch	;@096E9
	stosb	;@096EB
	lds	si, dword ptr [bp+TP_FILE_NAME]	;@096EC
@@5:	lodsb	;@096EF
	or	al, al	;@096F0
	je	@@6	;@096F2
	stosb	;@096F4
	loop	@@5	;@096F5
	jmp	short @@7	;@096F7
@@6:	xor	al, al	;@096F9
	stosb	;@096FB
	push	word ptr [bp+TP_BUFFER_SEG]	;@096FC
	push	word ptr [bp+TP_BUFFER]	;@096FF
	call	SEARCH_FILE	;@09702
	jae	@@8	;@09705
	lds	si, dword ptr [bp+TP_PATH_LIST]	;@09707
	jmp	@@1	;@0970A
@@7:	stc	;@0970C
@@8:	mov	dx, word ptr [bp+TP_BUFFER_SEG]	;@0970D
	mov	ax, word ptr [bp+TP_BUFFER]	;@09710
	pop	si	;@09713
	pop	ds	;@09714
	mov	sp, bp	;@09715
	pop	bp	;@09717
	ret	0Eh	;@09718
; SEARCH_FILE: find a file (int 21h find first, with a DTA of its own on the stack).
SEARCH_FILE:	push	bp	;@0971B
	mov	bp, sp	;@0971C
	sub	sp, 2Fh	;@0971E
	push	ds	;@09721
	mov	ah, 2Fh	;@09722
	int	21h	;@09724
	mov	word ptr [bp+SF_OLD_DTA_SEG], es	;@09726
	mov	word ptr [bp+SF_OLD_DTA_OFF], bx	;@09729
	mov	ah, 1Ah	;@0972C
	push	ss	;@0972E
	pop	ds	;@0972F
	lea	dx, [bp+SF_DTA]	;@09730
	int	21h	;@09733
	mov	ah, 4Eh	;@09735
	xor	cx, cx	;@09737
	lds	dx, dword ptr [bp+SF_FILE_NAME]	;@09739
	int	21h	;@0973C
	pushf	;@0973E
	mov	ds, word ptr [bp+SF_OLD_DTA_SEG]	;@0973F
	mov	dx, word ptr [bp+SF_OLD_DTA_OFF]	;@09742
	mov	ah, 1Ah	;@09745
	int	21h	;@09747
	popf	;@09749
	pop	ds	;@0974A
	mov	sp, bp	;@0974B
	pop	bp	;@0974D
	ret	4	;@0974E
; SET_ALIGNMENT: the /A segment alignment factor.
SET_ALIGNMENT:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@09751
	jne	@@2	;@09756
	mov	word ptr ds:[NE_ALIGNMENT_SHIFT], 4	;@09758
	mov	word ptr ds:[SEGMENT_ALIGN_MASK], 0Fh	;@0975E
	jmp	short @@5	;@09764
@@1:	xor	ax, ax	;@09766
	push	ax	;@09768
	mov	ax, M_BAD_ALIGN_SIZE	;@09769
	push	ax	;@0976C
	call ERROR	;@0976D
	jmp	short @@5	;@09770
@@2:	mov	cx, word ptr ds:[NE_SEGMENT_ALIGNMENT]	;@09772
	jcxz	@@1	;@09776
	xor	bx, bx	;@09778
@@3:	inc	bx	;@0977A
	shr	cx, 1	;@0977B
	jne	@@3	;@0977D
	dec	bx	;@0977F
	mov	word ptr ds:[NE_ALIGNMENT_SHIFT], bx	;@09780
	mov	cx, bx	;@09784
	mov	ax, 1	;@09786
@@4:	shl	ax, 1	;@09789
	loop	@@4	;@0978B
	dec	ax	;@0978D
	mov	word ptr ds:[SEGMENT_ALIGN_MASK], ax	;@0978E
@@5:	ret	;@09791
; SET_EXE_SIZE: DX:AX bytes as 512-byte pages and the bytes in the last page.
SET_EXE_SIZE:	push	ax	;@09792
	push	bx	;@09793
	push	dx	;@09794
	mov	bx, 200h	;@09795
	div	bx	;@09798
	mov	word ptr ds:[EXE_LAST_PAGE_BYTES], dx	;@0979A
	neg	dx	;@0979E
	adc	ax, 0	;@097A0
	mov	word ptr ds:[EXE_PAGE_COUNT], ax	;@097A3
	pop	dx	;@097A6
	pop	bx	;@097A7
	pop	ax	;@097A8
	ret	;@097A9
ifndef	IDE
ifdef	TLINKX
	db	0Bh dup (0)	;=094B5
else
	db	6 dup (0)	;@097AA
endif
endif
; FLUSH_OUTPUT: write the output buffer (5540h up to DI) to the map file (handle at
; [MAP_FILE_HANDLE], unless FFFFh) and, when [CONSOLE_COPY_FLAG] is 1, to the console too; at most 2000h
; bytes at a time; whatever went past 7540h is moved back to the start.  DI is left
; at the next free byte, also kept in [OUTPUT_POINTER].
FLUSH_OUTPUT:	push	ax	;@097B0
	push	bx	;@097B1
	push	cx	;@097B2
	push	dx	;@097B3
	push	si	;@097B4
	push	es	;@097B5
	mov	cx, di	;@097B6
	mov	dx, OUTPUT_BUFFER	;@097B8
	sub	cx, dx	;@097BB
	cmp	cx, OUTPUT_BUFFER_SIZE	;@097BD
	jb	@@1	;@097C1
	mov	cx, OUTPUT_BUFFER_SIZE	;@097C3
@@1:	mov	ah, 40h	;@097C6
	mov	bx, word ptr ds:[MAP_FILE_HANDLE]	;@097C8
	cmp	bx, -1	;@097CC
ifdef	IDE
	je	@@3	;+8795
else
	je	@@2	;@097CF
endif
ifdef	IDE
	call	WRITE_FILE	;+8797
else
	call	DOS_CALL	;@097D1
endif
@@2:
ifndef	IDE
	cmp	byte ptr ds:[CONSOLE_COPY_FLAG], 1	;@097D4
	jne	@@3	;@097D9
	mov	ah, 40h	;@097DB
	mov	bx, 1	;@097DD
	call	DOS_CALL	;@097E0
endif
@@3:	mov	si, OUTPUT_BUFFER_END	;@097E3
	mov	cx, di	;@097E6
	mov	di, OUTPUT_BUFFER	;@097E8
	sub	cx, si	;@097EB
	jbe	@@4	;@097ED
	push	ds	;@097EF
	pop	es	;@097F0
	cld	;@097F1
	rep movsb	;@097F2
@@4:	mov	word ptr ds:[OUTPUT_POINTER], di	;@097F4
	pop	es	;@097F8
	pop	si	;@097F9
	pop	dx	;@097FA
	pop	cx	;@097FB
	pop	bx	;@097FC
	pop	ax	;@097FD
	ret	;@097FE
; PUT_CHAR: AL to the output buffer at DI, flushing when it fills.
PUT_CHAR:	mov	byte ptr [di], al	;@097FF
	inc	di	;@09801
	cmp	di, OUTPUT_BUFFER_END	;@09802
	jae	@@1	;@09806
	ret	;@09808
@@1:	call	FLUSH_OUTPUT	;@09809
	ret	;@0980C
; HEX_DIGITS: the digits PUT_HEX_DIGIT prints.
HEX_DIGITS	db	'0123456789ABCDEF'	;@0980D
; PUT_HEX_DIGIT: the low hex digit of AL to the output buffer.
PUT_HEX_DIGIT:	push	bx	;@0981D
	mov	bx, offset HEX_DIGITS	;@0981E
	and	al, 0Fh	;@09821
	xlat	byte ptr cs:[bx]	;@09823
	mov	byte ptr [di], al	;@09825
	inc	di	;@09827
	pop	bx	;@09828
	cmp	di, OUTPUT_BUFFER_END	;@09829
	jae	@@1	;@0982D
	ret	;@0982F
@@1:	call	FLUSH_OUTPUT	;@09830
	ret	;@09833
; HEX_BYTE: AL as two hex digits at DI (no flush).
HEX_BYTE:	push	ax	;@09834
	push	bx	;@09835
	mov	bx, offset HEX_DIGITS	;@09836
	mov	ah, al	;@09839
	and	al, 0Fh	;@0983B
	xlat	byte ptr cs:[bx]	;@0983D
	xchg	al, ah	;@0983F
	shr	al, 1	;@09841
	shr	al, 1	;@09843
	shr	al, 1	;@09845
	shr	al, 1	;@09847
	xlat	byte ptr cs:[bx]	;@09849
	mov	word ptr [di], ax	;@0984B
	inc	di	;@0984D
	inc	di	;@0984E
	pop	bx	;@0984F
	pop	ax	;@09850
	ret	;@09851
; PUT_HEX_BYTE: AL as two hex digits to the output buffer.
PUT_HEX_BYTE:	call	HEX_BYTE	;@09852
	cmp	di, OUTPUT_BUFFER_END	;@09855
	jae	@@1	;@09859
	ret	;@0985B
@@1:	call	FLUSH_OUTPUT	;@0985C
	ret	;@0985F
; PUT_HEX_WORD: AX as four hex digits to the output buffer.
PUT_HEX_WORD:	push	ax	;@09860
	mov	al, ah	;@09861
	call	PUT_HEX_BYTE	;@09863
	pop	ax	;@09866
	call	PUT_HEX_BYTE	;@09867
	ret	;@0986A
; HEX_WORD: AX as four hex digits at DI (no flush).
HEX_WORD:	push	ax	;@0986B
	mov	al, ah	;@0986C
	call	HEX_BYTE	;@0986E
	pop	ax	;@09871
	call	HEX_BYTE	;@09872
	ret	;@09875
; PUT_NEWLINE: CR LF to the output buffer.
PUT_NEWLINE:	mov	al, 0Dh	;@09876
	call	PUT_CHAR	;@09878
	mov	al, 0Ah	;@0987B
	jmp	PUT_CHAR	;@0987D
; PUT_PSTRING: the counted string at ES:SI to the output buffer at DI; its length
; is kept in [LAST_NAME_LENGTH] (for column alignment).
PUT_PSTRING:	push	ax	;@0987F
	push	cx	;@09880
	mov	cx, 0FFh	;@09881
; PUT_PSTRING_MASKED: as PUT_PSTRING with CX the mask for the length byte.
PUT_PSTRING_MASKED:	push	es	;@09884
	push	ds	;@09885
	pop	es	;@09886
	pop	ds	;@09887
	lodsb	;@09888
	and	cx, ax	;@09889
	push	cx	;@0988B
	je	@@1	;@0988C
	rep movsb	;@0988E
@@1:	push	es	;@09890
	push	ds	;@09891
	pop	es	;@09892
	pop	ds	;@09893
	pop	word ptr ds:[LAST_NAME_LENGTH]	;@09894
	pop	cx	;@09898
	pop	ax	;@09899
	cmp	di, OUTPUT_BUFFER_END	;@0989A
	jae	@@2	;@0989E
	ret	;@098A0
@@2:	call	FLUSH_OUTPUT	;@098A1
	ret	;@098A4
; PUT_NAME_STRING: a name record's counted string (length in the low 6 bits).
PUT_NAME_STRING:	push	ax	;@098A5
	push	cx	;@098A6
	mov	cx, 3Fh	;@098A7
	jmp	PUT_PSTRING_MASKED	;@098AA
; PUT_ASCIIZ: copy the zero-ended string at SI to the output buffer, flushing it when full
; (7540h).
PUT_ASCIIZ:	push	ds	;@098AC
	push	es	;@098AD
	mov	es, word ptr TABLES_SEGMENT	;@098AE
	cld	;@098B3
	jmp	short @@2	;@098B4
@@1:	stosb	;@098B6
@@2:	lodsb	;@098B7
	cmp	al, 0	;@098B8
	jne	@@1	;@098BA
	pop	es	;@098BC
	pop	ds	;@098BD
	cmp	di, OUTPUT_BUFFER_END	;@098BE
	jae	@@3	;@098C2
	ret	;@098C4
@@3:	push	ds	;@098C5
	mov	ds, word ptr TABLES_SEGMENT	;@098C6
	call	FLUSH_OUTPUT	;@098CB
	pop	ds	;@098CE
	ret	;@098CF
; PUT_INLINE: print the counted string that follows the call, and return after it.
; Most messages are written this way: call PUT_INLINE / db length, 'text'.
PUT_INLINE:	pop	si	;@098D0
	push	cs	;@098D1
	pop	es	;@098D2
	call	PUT_PSTRING	;@098D3
	jmp	si	;@098D6
; DEMANGLE_NAME: copy the name at ES:SI+2 (a counted string) to 7601h as ASCIZ,
; lower-case it unless names are case sensitive ([CASE_SENSITIVE]), and demangle it with
; UNMANGLE (DGROUP's C code) into the output buffer at DI.
DEMANGLE_NAME:	push	es	;@098D8
	pop	ds	;@098D9
	mov	es, word ptr TABLES_SEGMENT	;@098DA
	inc	si	;@098DF
	inc	si	;@098E0
	push	di	;@098E1
	mov	di, DEMANGLED_NAME	;@098E2
	cld	;@098E5
	lodsb	;@098E6
	and	ax, 3Fh	;@098E7
	stosb	;@098EA
	xchg	ax, cx	;@098EB
	rep movsb	;@098EC
	mov	al, 0	;@098EE
	stosb	;@098F0
	push	es	;@098F1
	pop	ds	;@098F2
	mov	si, DEMANGLED_NAME	;@098F3
	cmp	byte ptr ds:[CASE_SENSITIVE], 0	;@098F6
	jne	@@3	;@098FB
	inc	si	;@098FD
@@1:	lodsb	;@098FE
	cmp	al, 5Ah	;@098FF
	ja	@@1	;@09901
	cmp	al, 41h	;@09903
	jae	@@2	;@09905
	or	al, al	;@09907
	jne	@@1	;@09909
	jmp	short @@3	;@0990B
@@2:	add	byte ptr [si-1], 20h	;@0990D
	jmp	@@1	;@09911
@@3:	pop	di	;@09913
	mov	si, DEMANGLED_NAME+1	;@09914
	push	ds	;@09917
	push	si	;@09918
	push	ds	;@09919
	push	di	;@0991A
	mov	ax, 0FFh	;@0991B
	push	ax	;@0991E
	xor	ax, ax	;@0991F
	push	ax	;@09921
	push	ax	;@09922
	push	ax	;@09923
	push	ax	;@09924
	inc	ax	;@09925
	push	ax	;@09926
ifndef	IDE
ifdef	TLINKX
	mov	ax, 1A7h	;=09637
else
	mov	ax, DGROUP	;@09927
endif
	mov	ds, ax	;@0992A
endif
	OUTCALL	UNMANGLE	;@0992C
	mov	ds, word ptr TABLES_SEGMENT	;@09931
	push	ds	;@09936
	pop	es	;@09937
	ret	;@09938
; PUT_SYMBOL_NAME: a symbol's name (SI = its name handle, FFFFh for none), demangled
; when it is a C++ name (starts with '@').
PUT_SYMBOL_NAME:	push	cx	;@09939
	cmp	si, -1	;@0993A
	je	@@1	;@0993D
	push	si	;@0993F
	and	si, 3	;@09940
	shl	si, 1	;@09943
	shl	si, 1	;@09945
	shl	si, 1	;@09947
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@09949
	pop	si	;@0994D
	cmp	byte ptr es:[si+NM_TEXT], 40h	;@0994E
	je	@@2	;@09953
	push	si	;@09955
	inc	si	;@09956
	inc	si	;@09957
	call	PUT_NAME_STRING	;@09958
	pop	si	;@0995B
	pop	cx	;@0995C
	ret	;@0995D
@@1:	call	PUT_INLINE	;@0995E
	db	6, '(none)'	;@09961
	pop	cx	;@09968
	ret	;@09969
@@2:	push	ax	;@0996A
	push	bx	;@0996B
	push	dx	;@0996C
	push	si	;@0996D
	push	di	;@0996E
	call	DEMANGLE_NAME	;@0996F
	pop	di	;@09972
	mov	bx, di	;@09973
	mov	cx, 0FFh	;@09975
	cld	;@09978
	mov	al, 0	;@09979
	repne scasb	;@0997B
	dec	di	;@0997D
	sub	bx, di	;@0997E
	neg	bx	;@09980
	mov	word ptr ds:[LAST_NAME_LENGTH], bx	;@09982
	pop	si	;@09986
	pop	dx	;@09987
	pop	bx	;@09988
	pop	ax	;@09989
	pop	cx	;@0998A
	cmp	di, OUTPUT_BUFFER_END	;@0998B
	jae	@@3	;@0998F
	ret	;@09991
@@3:	push	ds	;@09992
	mov	ds, word ptr TABLES_SEGMENT	;@09993
	call	FLUSH_OUTPUT	;@09998
	pop	ds	;@0999B
	ret	;@0999C
; PUT_PLAIN_NAME: as PUT_SYMBOL_NAME, never demangled.
PUT_PLAIN_NAME:	push	cx	;@0999D
	cmp	si, -1	;@0999E
	je	@@1	;@099A1
	push	si	;@099A3
	and	si, 3	;@099A4
	shl	si, 1	;@099A7
	shl	si, 1	;@099A9
	shl	si, 1	;@099AB
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@099AD
	pop	si	;@099B1
	push	si	;@099B2
	inc	si	;@099B3
	inc	si	;@099B4
	call	PUT_NAME_STRING	;@099B5
	pop	si	;@099B8
	pop	cx	;@099B9
	ret	;@099BA
@@1:	call	PUT_INLINE	;@099BB
	db	6, '(none)'	;@099BE
	pop	cx	;@099C5
	ret	;@099C6
; PUT_DECIMAL: SI as a decimal number (no leading zeros) at DI.
PUT_DECIMAL:	push	ax	;@099C7
	push	bx	;@099C8
	push	cx	;@099C9
	mov	bx, 0Ah	;@099CA
	mov	cx, 5	;@099CD
	mov	ax, 2710h	;@099D0
	cwd	;@099D3
@@1:	cmp	ax, si	;@099D4
	jbe	@@2	;@099D6
	div	bx	;@099D8
	loop	@@1	;@099DA
	mov	al, 30h	;@099DC
	mov	byte ptr [di], al	;@099DE
	inc	di	;@099E0
	jmp	short @@3	;@099E1
@@2:	xchg	ax, si	;@099E3
	div	si	;@099E4
	push	dx	;@099E6
	push	si	;@099E7
	add	al, 30h	;@099E8
	push	bx	;@099EA
	push	cx	;@099EB
	mov	byte ptr [di], al	;@099EC
	inc	di	;@099EE
	pop	cx	;@099EF
	pop	bx	;@099F0
	pop	ax	;@099F1
	cwd	;@099F2
	div	bx	;@099F3
	pop	si	;@099F5
	loop	@@2	;@099F6
@@3:	pop	cx	;@099F8
	pop	bx	;@099F9
	pop	ax	;@099FA
	ret	;@099FB
; PUT_DECIMAL_FLUSH: PUT_DECIMAL, flushing the output buffer when full (nothing calls this
; entry).
PUT_DECIMAL_FLUSH:	call	PUT_DECIMAL	;@099FC
	cmp	di, OUTPUT_BUFFER_END	;@099FF
	jae	@@1	;@09A03
	ret	;@09A05
@@1:	call	FLUSH_OUTPUT	;@09A06
	ret	;@09A09
; PUT_STRING_54BB: PUT_ASCIIZ of the string at 54BBh.
PUT_STRING_54BB:	push	ds	;@09A0A
	push	bx	;@09A0B
	mov	si, INPUT_FILE_NAME	;@09A0C
	call	PUT_ASCIIZ	;@09A0F
	pop	bx	;@09A12
	pop	ds	;@09A13
	ret	;@09A14
; CONSOLE_ON: flush, then copy all further output to the console.
CONSOLE_ON:	mov	ds, word ptr TABLES_SEGMENT	;@09A15
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@09A1A
	call	FLUSH_OUTPUT	;@09A1E
	mov	byte ptr ds:[CONSOLE_COPY_FLAG], 1	;@09A21
	ret	;@09A26
; CONSOLE_OFF: flush, then stop copying output to the console.
CONSOLE_OFF:	call	FLUSH_OUTPUT	;@09A27
	mov	byte ptr ds:[CONSOLE_COPY_FLAG], 0FFh	;@09A2A
	ret	;@09A2F
ifdef	IDE
; SHOW_MESSAGE: REPORT's text for the IDE: AX = the message, CX = the bytes of its arguments, which are on the stack already.
; LINKMODULE is the module's name when MESSAGE_IN_MODULE asks for it.
SHOW_MESSAGE:	mov	ds, TABLES_SEGMENT	;+8A01
	pop	word ptr ds:[MESSAGE_RETURN]	;+8A06
	add	cx, 2	;+8A0A
	mov	word ptr ds:[MESSAGE_ARGUMENT_BYTES], cx	;+8A0D
	xor	bx, bx	;+8A11
	mov	cx, bx	;+8A13
	cmp	word ptr ds:[MESSAGE_IN_MODULE], 0FFFFh	;+8A15
	je	@@1	;+8A1A
	cmp	word ptr ds:[MESSAGE_IN_MODULE], 2	;+8A1C
	mov	word ptr ds:[MESSAGE_IN_MODULE], 0FFFFh	;+8A21
	je	@@2	;+8A27
	mov	si, word ptr ds:[MODULE_NAME]	;+8A29
	mov	di, MODULE_NAME_TEXT	;+8A2D
	push	di	;+8A30
	push	ax	;+8A31
	call	COPY_NAME	;+8A32
	pop	ax	;+8A35
	pop	bx	;+8A36
	mov	cx, ds	;+8A37
@@1:	mov	word ptr ss:LINKMODULE, bx	;+8A39
	mov	word ptr ss:LINKMODULE+2, cx	;+8A3E
@@2:	mov	word ptr ss:CURRENT_FILE_NAME, 0	;+8A43
	push	ax	;+8A4A
	cmp	word ptr ds:[MESSAGE_KIND], 1	;+8A4B
	push	ss	;+8A50
	pop	ds	;+8A51
	je	@@3	;+8A52
	OUTCALL	_REPORT_ERROR	;+8A54
@@4:	mov	ds, TABLES_SEGMENT	;+8A6A
	mov	word ptr ds:[MESSAGE_KIND], 0FFFFh	;+8A6F
	add	sp, word ptr ds:[MESSAGE_ARGUMENT_BYTES]	;+8A75
	jmp	word ptr ds:[MESSAGE_RETURN]	;+8A79
@@3:	OUTCALL	_ADD_WARNING_LINE	;+8A7D
	jmp	short @@4	;+8A93
endif
; COPY_NAME: the name of name entry SI to DATA_SEGMENT:DI (ES is set here) as an ASCIZ string.
COPY_NAME:	push	ds	;@09A30
	mov	es, word ptr TABLES_SEGMENT	;@09A31
	push	si	;@09A36
	and	si, 3	;@09A37
	shl	si, 1	;@09A3A
	shl	si, 1	;@09A3C
	shl	si, 1	;@09A3E
	LOADSEG	ds, <si+NAME_POOL_SEGMENTS>	;@09A40
	pop	si	;@09A44
	lodsw	;@09A45
	lodsb	;@09A46
	and	ax, 3Fh	;@09A47
	mov	cx, ax	;@09A4A
	rep movsb	;@09A4C
	xor	al, al	;@09A4E
	stosb	;@09A50
	pop	ds	;@09A51
	ret	;@09A52
; PUT_FAR_STRING: an ASCIZ far string ([bp+PFS_STRING]) to the output buffer.
ifdef	IDE
LINKER_PUT_FAR_STRING:	; public under this name: another module of BC.EXE has a PUT_FAR_STRING
endif
PUT_FAR_STRING:	push	bp	;@09A53
	mov	bp, sp	;@09A54
	push	ds	;@09A56
	push	es	;@09A57
	push	si	;@09A58
	push	di	;@09A59
	lds	si, dword ptr [bp+PFS_STRING]	;@09A5A
	mov	es, word ptr TABLES_SEGMENT	;@09A5D
; DS is still the string's segment here: OUTPUT_POINTER is read through it, which works only
; because the one caller (REPORT) passes a string in TLINK's tables.
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@09A62
	cld	;@09A66
	jmp	short @@2	;@09A67
@@1:	stosb	;@09A69
@@2:	lodsb	;@09A6A
	cmp	al, 0	;@09A6B
	jne	@@1	;@09A6D
	mov	ds, word ptr TABLES_SEGMENT	;@09A6F
	cmp	di, OUTPUT_BUFFER_END	;@09A74
	jb	@@3	;@09A78
	call	FLUSH_OUTPUT	;@09A7A
@@3:	mov	word ptr ds:[OUTPUT_POINTER], di	;@09A7D
	pop	di	;@09A81
	pop	si	;@09A82
	pop	es	;@09A83
	pop	ds	;@09A84
	pop	bp	;@09A85
	ret	4	;@09A86
ifndef	IDE
	db	7 dup (0)	;@09A89
endif
; COMENT_OMF_EXTENSION: a COMENT of class A0h, Microsoft's OMF extensions: an IMPDEF (1) or
; EXPDEF (2) of a Windows link.
COMENT_OMF_EXTENSION:	push	bp	;@09A90
	mov	bp, sp	;@09A91
	sub	sp, 8	;@09A93
	xor	ax, ax	;@09A96
	lodsb	;@09A98
	cmp	ax, 2	;@09A99
	je	@@7	;@09A9C
	cmp	ax, 1	;@09A9E
	je	@@1	;@09AA1
	call	BAD_OBJECT	;@09AA3
@@1:	xor	ax, ax	;@09AA6
	lodsb	;@09AA8
	push	ax	;@09AA9
	xor	bx, bx	;@09AAA
	cmp	byte ptr [si], 0	;@09AAC
	je	@@3	;@09AAF
	xor	ax, ax	;@09AB1
	cmp	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0	;@09AB3
	je	@@2	;@09AB8
	inc	ax	;@09ABA
@@2:	push	word ptr ds:[CASE_SENSITIVE]	;@09ABB
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@09ABF
	mov	ah, 0	;@09AC2
	call	HASH_NAME_DS	;@09AC4
	pop	ax	;@09AC7
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@09AC8
@@3:	mov	word ptr ds:[IMPORT_SYMBOL], bx	;@09ACB
	mov	word ptr ds:[IMPORT_ENTRY_NAME], bx	;@09ACF
	mov	ah, 0C0h	;@09AD3
	call	HASH_NAME_DS	;@09AD5
	mov	word ptr ds:[IMPORT_MODULE_NAME], bx	;@09AD8
	pop	ax	;@09ADC
	or	ax, ax	;@09ADD
	je	@@4	;@09ADF
	lodsw	;@09AE1
	jmp	short @@6	;@09AE2
@@4:	cmp	byte ptr [si], 0	;@09AE4
	je	@@5	;@09AE7
	mov	ah, 0	;@09AE9
	call	HASH_NAME_DS	;@09AEB
	mov	word ptr ds:[IMPORT_ENTRY_NAME], bx	;@09AEE
@@5:	xor	ax, ax	;@09AF2
@@6:	mov	word ptr ds:[IMPORT_ORDINAL], ax	;@09AF4
	mov	word ptr ds:[IMPORT_FLAGS], 0	;@09AF7
	call	NEW_IMPORT	;@09AFD
	mov	word ptr ds:[MODULE_IMPORT_ENTRY], di	;@09B00
	jmp	@@11	;@09B04
@@7:	xor	ax, ax	;@09B07
	lodsb	;@09B09
	mov	word ptr [bp+COE_EXP_FLAGS], ax	;@09B0A
	mov	ah, 0	;@09B0D
	call	HASH_NAME_DS	;@09B0F
	mov	word ptr [bp+COE_EXPORT_NAME], bx	;@09B12
	cmp	byte ptr [si], 0	;@09B15
	je	@@9	;@09B18
	xor	ax, ax	;@09B1A
	cmp	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0	;@09B1C
	je	@@8	;@09B21
	inc	ax	;@09B23
@@8:	push	word ptr ds:[CASE_SENSITIVE]	;@09B24
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@09B28
	mov	ah, 0	;@09B2B
	call	HASH_NAME_DS	;@09B2D
	pop	ax	;@09B30
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@09B31
@@9:	mov	word ptr [bp+COE_INTERNAL_NAME], bx	;@09B34
	mov	bx, 0	;@09B37
	mov	ax, word ptr [bp+COE_EXP_FLAGS]	;@09B3A
	test	al, 80h	;@09B3D
	je	@@10	;@09B3F
	mov	bx, word ptr [si]	;@09B41
@@10:	mov	word ptr [bp+COE_ORDINAL], bx	;@09B43
	mov	bx, word ptr [bp+COE_INTERNAL_NAME]	;@09B46
	push	bx	;@09B49
	and	bx, 3	;@09B4A
	shl	bx, 1	;@09B4D
	shl	bx, 1	;@09B4F
	shl	bx, 1	;@09B51
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@09B53
	pop	bx	;@09B57
	mov	bx, word ptr es:[bx]	;@09B58
	cmp	bx, -1	;@09B5B
	je	@@11	;@09B5E
	call	NEW_EXPORT	;@09B60
	mov	word ptr es:[di+EX_INTERNAL], bx	;@09B63
	mov	bx, word ptr [bp+COE_EXPORT_NAME]	;@09B67
	mov	word ptr es:[di+EX_NAME], bx	;@09B6A
	mov	bx, word ptr [bp+COE_ORDINAL]	;@09B6E
	mov	word ptr es:[di+EX_ORDINAL], bx	;@09B71
	mov	ax, word ptr [bp+COE_EXP_FLAGS]	;@09B75
	or	al, 80h	;@09B78
	mov	byte ptr es:[di+EX_FLAGS], al	;@09B7A
	inc	word ptr ds:[EXPORT_COUNT]	;@09B7E
	inc	word ptr ds:[UNNUMBERED_EXPORT_COUNT]	;@09B82
@@11:	mov	sp, bp	;@09B86
	pop	bp	;@09B88
	ret	;@09B89
OVERLAY_MANAGER_SLOTS	label	byte
	dw	FP_NAME_ENTRIES, FP_NAME_ENTRIES+2, FP_NAME_ENTRIES+4	;@09B8A
	dw	FP_NAME_ENTRIES+6, FP_NAME_ENTRIES+8, FP_NAME_ENTRIES+10
; NE_FLOAT_OSFIXUP: (NE output) an offset fixup whose target name (OVERLAY_FIXUP_TARGET, set by
; FIND_FP_FIXUP_NAME) is one of the floating-point fixup names FIARQQ, FISRQQ, FICRQQ, FIERQQ,
; FIDRQQ, FIWRQQ (their name words at 460h-46Ah) gets an NE relocation record (OVERLAY_ENTRY) at
; DI + DATA_RECORD_OFFSET: type 5 (offset), flags 7 (OS fixup, additive), target the OS fixup
; number 1..6. FJARQQ, FJSRQQ, FJCRQQ (flagged too) are not in its table and get none (formerly OVERLAY_MANAGER_FIXUP).
NE_FLOAT_OSFIXUP:	push	bx	;@09B96
	push	cx	;@09B97
	push	si	;@09B98
	push	di	;@09B99
	mov	si, offset OVERLAY_MANAGER_SLOTS	;@09B9A
	mov	cx, 6	;@09B9D
@@1:	mov	bx, word ptr cs:[si]	;@09BA0
	mov	bx, word ptr [bx]	;@09BA3
	cmp	bx, word ptr ds:[OVERLAY_FIXUP_TARGET]	;@09BA5
	je	@@2	;@09BA9
	add	si, 2	;@09BAB
	dec	cx	;@09BAE
	jne	@@1	;@09BAF
	jmp	short @@3	;@09BB1
@@2:	not	cx	;@09BB3
	and	cx, 7	;@09BB5
	mov	byte ptr ds:[OVL_ENTRY_TYPE], 5	;@09BB8
	mov	byte ptr ds:[OVL_ENTRY_FLAGS], 7	;@09BBD
	add	di, word ptr ds:[DATA_RECORD_OFFSET]	;@09BC2
	mov	word ptr ds:[OVL_ENTRY_LOCATION], di	;@09BC6
	mov	word ptr ds:[OVL_ENTRY_TARGET], cx	;@09BCA
	mov	word ptr ds:[OVL_ENTRY_OFFSET], 0	;@09BCE
	call	OVERLAY_ENTRY	;@09BD4
@@3:	pop	di	;@09BD7
	pop	si	;@09BD8
	pop	cx	;@09BD9
	pop	bx	;@09BDA
	ret	;@09BDB
; NE_ADD_RELOCATION: (NE output) build the NE relocation record (6F1h) of the fixup at DI
; and write it (OVERLAY_ENTRY): an import by ordinal (flag 1) or name (2), or an internal
; reference by segment number, or, for a movable segment outside PROTMODE, through the entry
; table (FIND_ENTRY; warning "Invalid entry ... real mode" when there is none).
NE_ADD_RELOCATION:	push	si	;@09BDC
	push	di	;@09BDD
	push	es	;@09BDE
	mov	al, dh	;@09BDF
	shr	al, 1	;@09BE1
	shr	al, 1	;@09BE3
	cmp	al, 1	;@09BE5
	jne	@@1	;@09BE7
	mov	al, 5	;@09BE9
@@1:	mov	byte ptr ds:[OVL_ENTRY_TYPE], al	;@09BEB
	cmp	bx, -3	;@09BEE
	jne	@@3	;@09BF1
	mov	byte ptr ds:[OVL_ENTRY_FLAGS], 1	;@09BF3
	LOADTAB	es, <IMPORT_TABLE_SEG>	;@09BF8
	mov	si, cx	;@09BFC
	mov	bx, word ptr es:[si+IMP_MODREF_INDEX]	;@09BFE
	mov	cx, word ptr es:[si+IMP_ORDINAL]	;@09C02
	and	cx, 7FFFh	;@09C06
	or	cx, cx	;@09C0A
	jne	@@2	;@09C0C
	mov	byte ptr ds:[OVL_ENTRY_FLAGS], 2	;@09C0E
	mov	cx, word ptr es:[si+IMP_NAME_OFFSET]	;@09C13
@@2:	jmp	short @@9	;@09C17
@@3:	LOADTAB	es, <GROUP_TABLE_SEG>	;@09C19
	cmp	byte ptr ds:[PROTMODE_FLAG], 1	;@09C1D
	je	@@5	;@09C22
	test	byte ptr es:[bx+GE_NE_FLAGS], 1	;@09C24
	je	@@5	;@09C29
	push	cx	;@09C2B
	add	cx, word ptr ds:[FIXUP_LOCATION]	;@09C2C
	test	byte ptr ds:[FIXUP_FLAGS], 20h	;@09C30
	jne	@@4	;@09C35
	add	cx, word ptr [di+RECORD_DATA_BUFFER]	;@09C37
	cmp	dh, 8	;@09C3B
	jne	@@4	;@09C3E
	xor	cx, cx	;@09C40
@@4:	call	FIND_ENTRY	;@09C42
	cmp	ax, 0FFFFh	;@09C45
	je	@@11	;@09C48
	add	sp, 2	;@09C4A
	mov	cx, ax	;@09C4D
	mov	bx, 0FFFFh	;@09C4F
	jmp	short @@6	;@09C52
@@5:	mov	bx, word ptr es:[bx+GE_NUMBER]	;@09C54
@@6:	xor	bh, bh	;@09C58
	mov	byte ptr ds:[OVL_ENTRY_FLAGS], 0	;@09C5A
	cmp	dh, 8	;@09C5F
	jne	@@7	;@09C62
	test	byte ptr ds:[FIXUP_FLAGS], 10h	;@09C64
	jne	@@7	;@09C69
	or	byte ptr ds:[OVL_ENTRY_FLAGS], 4	;@09C6B
	jmp	short @@8	;@09C70
@@7:	cmp	bl, 0FFh	;@09C72
	je	@@8	;@09C75
	add	cx, word ptr [di+RECORD_DATA_BUFFER]	;@09C77
@@8:	test	byte ptr ds:[OVL_ENTRY_FLAGS], 4	;@09C7B
	jne	@@10	;@09C80
@@9:	mov	word ptr [di+RECORD_DATA_BUFFER], 0FFFFh	;@09C82
@@10:	mov	word ptr ds:[OVL_ENTRY_TARGET], bx	;@09C88
	mov	word ptr ds:[OVL_ENTRY_OFFSET], cx	;@09C8C
	add	di, word ptr ds:[DATA_RECORD_OFFSET]	;@09C90
	mov	word ptr ds:[OVL_ENTRY_LOCATION], di	;@09C94
	call	OVERLAY_ENTRY	;@09C98
	pop	es	;@09C9B
	pop	di	;@09C9C
	pop	si	;@09C9D
	ret	;@09C9E
@@11:	push	ax	;@09C9F
	push	bx	;@09CA0
	push	dx	;@09CA1
	push	si	;@09CA2
	push	di	;@09CA3
	push	cx	;@09CA4
	LOADTAB	es, <GROUP_TABLE_SEG>	;@09CA5
	mov	bx, word ptr es:[bx+GE_NUMBER]	;@09CA9
	push	bx	;@09CAD
	mov	cx, 4	;@09CAE
	push	cx	;@09CB1
	mov	ax, M_REAL_MODE_ENTRY	;@09CB2
	push	ax	;@09CB5
	call	WARNING	;@09CB6
	pop	di	;@09CB9
	pop	si	;@09CBA
	pop	dx	;@09CBB
	pop	bx	;@09CBC
	pop	ax	;@09CBD
	pop	cx	;@09CBE
	LOADTAB	es, <GROUP_TABLE_SEG>	;@09CBF
	jmp	@@5	;@09CC3
; FIND_OR_ADD_NAME_COUNT: find the 6-byte entry for name AX in the table at 7CEh, or add one;
; a new one gets IN_NAME_OFFSET (+4) = CX + 1; returns BX = the entry and AX = the bytes a
; new name takes (length + 1), or 0 when it was already there.
FIND_OR_ADD_NAME_COUNT:	push	es	;@09CC5
	push	si	;@09CC6
	xor	si, si	;@09CC7
	LOADTAB	es, <IMPORT_NAMES_SEG>	;@09CC9
@@1:	cmp	si, word ptr ds:[IMPORT_NAMES_END]	;@09CCD
	jae	@@2	;@09CD1
	cmp	ax, word ptr es:[si]	;@09CD3
	je	@@4	;@09CD6
	add	si, 6	;@09CD8
	jmp	@@1	;@09CDB
@@2:	mov	di, 6	;@09CDD
	push	di	;@09CE0
	mov	di, IMPORT_NAMES_END-2	;@09CE1
	call	POOL_ALLOC	;@09CE4
	jae	@@3	;@09CE7
	call	TABLE_OVERFLOW	;@09CE9
@@3:	mov	word ptr es:[di], ax	;@09CEC
	mov	word ptr es:[di+IN_NAME_OFFSET], cx	;@09CEF
	inc	word ptr es:[di+IN_NAME_OFFSET]	;@09CF3
	mov	bx, ax	;@09CF7
	push	bx	;@09CF9
	and	bx, 3	;@09CFA
	shl	bx, 1	;@09CFD
	shl	bx, 1	;@09CFF
	shl	bx, 1	;@09D01
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@09D03
	pop	bx	;@09D07
	add	bx, 2	;@09D08
	mov	al, byte ptr es:[bx]	;@09D0B
	and	ax, 3Fh	;@09D0E
	inc	ax	;@09D11
	mov	bx, di	;@09D12
	jmp	short @@5	;@09D14
@@4:	mov	bx, si	;@09D16
	xor	ax, ax	;@09D18
@@5:	pop	si	;@09D1A
	pop	es	;@09D1B
	ret	;@09D1C
; BUILD_MODULE_REFS: (NE output) for each referenced import (IMP_REFERENCED FFFFh), add its
; module's name once to the imported names (pool 7CAh, FIND_OR_ADD_NAME_COUNT) with a
; module-reference word (pool 7C2h) holding the name's offset in the imported-names table,
; and for a by-name import (IMP_ORDINAL 0) its entry name too; sets IMP_MODREF_INDEX,
; IMP_MODULE_IMPNAME and IMP_NAME_OFFSET. Returns AX = the bytes the names take (the
; imported-names table less its first byte); LINK keeps AX+1 in NE_MODULE_REF_COUNT.
BUILD_MODULE_REFS:	push	bx	;@09D1D
	push	cx	;@09D1E
	push	dx	;@09D1F
	push	si	;@09D20
	push	di	;@09D21
	push	es	;@09D22
	mov	di, MODREF_TABLE_SIZE-2	;@09D23
	call	NEW_POOL	;@09D26
	mov	di, IMPORT_NAMES_END-2	;@09D29
	call	NEW_POOL	;@09D2C
	xor	si, si	;@09D2F
	xor	cx, cx	;@09D31
	jmp	short @@3	;@09D33
@@1:	LOADTAB	es, <IMPORT_TABLE_SEG>	;@09D35
	cmp	word ptr es:[si+IMP_REFERENCED], -1	;@09D39
	je	@@4	;@09D3E
@@2:	add	si, 0Ch	;@09D40
@@3:	cmp	si, word ptr ds:[IMPORT_TABLE_END]	;@09D43
	jb	@@1	;@09D47
	mov	ax, cx	;@09D49
	pop	es	;@09D4B
	pop	di	;@09D4C
	pop	si	;@09D4D
	pop	dx	;@09D4E
	pop	cx	;@09D4F
	pop	bx	;@09D50
	ret	;@09D51
@@4:	mov	ax, word ptr es:[si+IMP_MODULE]	;@09D52
	call	FIND_OR_ADD_NAME_COUNT	;@09D56
	or	ax, ax	;@09D59
	je	@@6	;@09D5B
	mov	dx, bx	;@09D5D
	mov	di, 2	;@09D5F
	push	di	;@09D62
	mov	di, MODREF_TABLE_SIZE-2	;@09D63
	call	POOL_ALLOC	;@09D66
	jae	@@5	;@09D69
	call	TABLE_OVERFLOW	;@09D6B
@@5:	mov	bx, di	;@09D6E
	mov	word ptr es:[bx], cx	;@09D70
	inc	word ptr es:[bx]	;@09D73
	shr	bx, 1	;@09D76
	inc	bx	;@09D78
	xchg	dx, bx	;@09D79
	LOADTAB	es, <IMPORT_NAMES_SEG>	;@09D7B
	mov	word ptr es:[bx+IN_MODREF], dx	;@09D7F
	LOADTAB	es, <IMPORT_TABLE_SEG>	;@09D83
	mov	word ptr es:[si+IMP_MODREF_INDEX], dx	;@09D87
	mov	word ptr es:[si+IMP_MODULE_IMPNAME], bx	;@09D8B
	add	cx, ax	;@09D8F
	jmp	short @@7	;@09D91
@@6:	LOADTAB	es, <IMPORT_NAMES_SEG>	;@09D93
	mov	ax, word ptr es:[bx+IN_MODREF]	;@09D97
	LOADTAB	es, <IMPORT_TABLE_SEG>	;@09D9B
	mov	word ptr es:[si+IMP_MODREF_INDEX], ax	;@09D9F
	mov	word ptr es:[si+IMP_MODULE_IMPNAME], bx	;@09DA3
@@7:	mov	ax, word ptr es:[si+IMP_ORDINAL]	;@09DA7
	or	ax, ax	;@09DAB
	JFAR	jne, je, @@2	;@09DAD
	mov	ax, word ptr es:[si]	;@09DAF
	call	FIND_OR_ADD_NAME_COUNT	;@09DB2
	add	cx, ax	;@09DB5
	LOADTAB	es, <IMPORT_NAMES_SEG>	;@09DB7
	mov	ax, word ptr es:[bx+IN_NAME_OFFSET]	;@09DBB
	LOADTAB	es, <IMPORT_TABLE_SEG>	;@09DBF
	mov	word ptr es:[si+IMP_NAME_OFFSET], ax	;@09DC3
	jmp	@@2	;@09DC7
PATH_PREFIX	label	byte
	db	'PATH='	;@09DCA
; READ_STUB: the DOS stub program of a new executable into its buffer (pool 7FAh): the file
; named by STUB (searched for, then along PATH=, when it has no path), or else the built-in
; DEFAULT_STUB (Windows or OS/2 message by OUTPUT_PLATFORM). Sets STUB_IMAGE_SIZE,
; STUB_FILE_SIZE and NE_HEADER_OFFSET (the size rounded to 16). Fatal when the file cannot
; be opened or is over 64K.
READ_STUB:	push	bp	;@09DCF
	mov	bp, sp	;@09DD0
	sub	sp, 88h	;@09DD2
	mov	di, STUB_FILE_SIZE-2	;@09DD6
	call	NEW_POOL	;@09DD9
	mov	bx, word ptr ds:[STUB_FILE_NAME]	;@09DDC
	cmp	bx, 0	;@09DE0
	jne	@@5	;@09DE3
	mov	cx, 40h	;@09DE5
	mov	ax, 44h	;@09DE8
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2	;@09DEB
	je	@@1	;@09DF0
	mov	ax, 37h	;@09DF2
@@1:	add	cx, ax	;@09DF5
	add	cx, 0Fh	;@09DF7
	and	cl, 0F0h	;@09DFA
	push	cx	;@09DFD
	mov	di, cx	;@09DFE
	push	di	;@09E00
	mov	di, STUB_FILE_SIZE-2	;@09E01
	call	POOL_ALLOC	;@09E04
	jae	@@2	;@09E07
	call	TABLE_OVERFLOW	;@09E09
@@2:	xor	ax, ax	;@09E0C
	rep stosb	;@09E0E
	pop	cx	;@09E10
	push	cx	;@09E11
	push	cs	;@09E12
	pop	ds	;@09E13
	mov	si, offset DEFAULT_STUB	;@09E14
	mov	cx, 1Ah	;@09E17
	xor	di, di	;@09E1A
	rep movsb	;@09E1C
	mov	di, 3Eh	;@09E1E
	add	di, 0Fh	;@09E21
	and	di, -10h	;@09E24
	mov	ds, word ptr TABLES_SEGMENT	;@09E27
	mov	si, offset DEFAULT_STUB+1Ah	;@09E2C
	mov	cx, 44h	;@09E2F
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2	;@09E32
	je	@@3	;@09E37
	mov	si, offset DEFAULT_STUB+5Eh	;@09E39
	mov	cx, 37h	;@09E3C
@@3:	push	cs	;@09E3F
	pop	ds	;@09E40
	rep movsb	;@09E41
	mov	ds, word ptr TABLES_SEGMENT	;@09E43
	pop	ax	;@09E48
	jmp	@@11	;@09E49
@@4:	mov	ax, MESSAGE_NAME_1	;@09E4C
	mov	dx, ds	;@09E4F
	jmp	short @@9	;@09E51
@@5:	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@09E53
	mov	di, MESSAGE_NAME_1	;@09E57
	push	di	;@09E5A
	xor	cx, cx	;@09E5B
	mov	cl, byte ptr es:[bx]	;@09E5D
	push	cx	;@09E60
	push	ds	;@09E61
	push	di	;@09E62
	push	es	;@09E63
	push	bx	;@09E64
	call	PSTRING_TO_ASCIZ	;@09E65
	pop	cx	;@09E68
	jcxz	@@7	;@09E69
	mov	bx, MESSAGE_NAME_1	;@09E6B
@@6:	cmp	byte ptr [bx], 5Ch	;@09E6E
	je	@@4	;@09E71
	cmp	byte ptr [bx], 3Ah	;@09E73
	je	@@4	;@09E76
	inc	bx	;@09E78
	loop	@@6	;@09E79
	push	ds	;@09E7B
	mov	ax, MESSAGE_NAME_1	;@09E7C
	push	ax	;@09E7F
	call	SEARCH_FILE	;@09E80
	jb	@@8	;@09E83
@@7:	mov	dx, ds	;@09E85
	mov	ax, MESSAGE_NAME_1	;@09E87
	jmp	short @@9	;@09E8A
@@8:	mov	ax, 5	;@09E8C
	push	ax	;@09E8F
	push	cs	;@09E90
	mov	ax, offset PATH_PREFIX	;@09E91
	push	ax	;@09E94
ifdef	IDE
	mov	ax, DGROUP	;+8F59
else
ifdef	TLINKX
	mov	ax, 1A7h	;=09BA5
else
	mov	ax, DGROUP	;@09E95
endif
endif
	mov	es, ax	;@09E98
ifdef	IDE
	mov	ax, word ptr es:[14h]	;+8F5E
else
	mov	ax, word ptr es:[DGROUP_ENV_SEGMENT]	;@09E9A
endif
	push	ax	;@09E9E
	xor	ax, ax	;@09E9F
	push	ax	;@09EA1
	call	FIND_ENV_STRING	;@09EA2
	push	dx	;@09EA5
	push	ax	;@09EA6
	mov	di, MESSAGE_NAME_1	;@09EA7
	push	ds	;@09EAA
	push	di	;@09EAB
	push	ss	;@09EAC
	lea	ax, [bp+RS_PATH_BUFFER]	;@09EAD
	push	ax	;@09EB1
	mov	ax, 80h	;@09EB2
	push	ax	;@09EB5
	call	TRY_PATHS	;@09EB6
	JFAR	jb, jae, @@12	;@09EB9
@@9:	mov	word ptr [bp+RS_PATH_SEG], dx	;@09EBB
	mov	word ptr [bp+RS_PATH_OFF], ax	;@09EBE
	mov	ax, 3D00h	;@09EC1
ifdef	IDE
	push	ax	;+8F8B
	push	ds	;+8F8C
	mov	di, MESSAGE_NAME_1	;+8F8D
	push	di	;+8F90
	mov	ax, word ptr [bp-6]	;+8F91
	push	ax	;+8F94
	mov	ax, word ptr [bp-8]	;+8F95
	push	ax	;+8F98
	OUTCALL	STRING_COPY	;+8F99
	push	ds	;+8FAF
	pop	es	;+8FB0
	mov	bx, TABLES_SEGMENT_WORD	;+8FB1
	mov	dx, 28h	;+8FB4
	pop	ax	;+8FB7
else
	mov	ds, word ptr [bp+RS_PATH_SEG]	;@09EC4
	mov	dx, word ptr [bp+RS_PATH_OFF]	;@09EC7
endif
	call	OPEN_FILE	;@09ECA
	mov	ds, word ptr TABLES_SEGMENT	;@09ECD
	mov	word ptr [bp+RS_HANDLE], ax	;@09ED2
	mov	bx, ax	;@09ED5
	xor	cx, cx	;@09ED7
	mov	dx, cx	;@09ED9
	mov	ax, 4202h	;@09EDB
ifdef	IDE
	push	bx	;+8FCC
	push	cx	;+8FCD
	push	dx	;+8FCE
	xor	ah, ah	;+8FCF
	push	ax	;+8FD1
	OUTCALL	IDE_LSEEK	;+8FD2
	cmp	dx, 0	;+8FE8
	je	@@15	;+8FEB
	jmp	near ptr @@13	;+8FED
else
	call	DOS_CALL	;@09EDE
	cmp	dx, 0	;@09EE1
	jne	@@13	;@09EE4
endif
@@15:	mov	word ptr [bp+RS_SIZE], ax	;@09EE6
	mov	di, ax	;@09EE9
	push	di	;@09EEB
	mov	di, STUB_FILE_SIZE-2	;@09EEC
	call	POOL_ALLOC	;@09EEF
	jae	@@10	;@09EF2
	call	TABLE_OVERFLOW	;@09EF4
@@10:	mov	bx, word ptr [bp+RS_HANDLE]	;@09EF7
	xor	cx, cx	;@09EFA
	mov	dx, cx	;@09EFC
	mov	ax, 4200h	;@09EFE
ifdef	IDE
	push	bx	;+900B
	push	cx	;+900C
	push	dx	;+900D
	xor	ah, ah	;+900E
	push	ax	;+9010
	OUTCALL	IDE_LSEEK	;+9011
else
	call	DOS_CALL	;@09F01
endif
	mov	bx, word ptr [bp+RS_HANDLE]	;@09F04
	push	ds	;@09F07
	LOADTAB	ds, <STUB_BUFFER_SEG>	;@09F08
	xor	dx, dx	;@09F0C
	mov	cx, word ptr [bp+RS_SIZE]	;@09F0E
ifdef	IDE
	push	bx	;+903A
	mov	ax, TABLES_SEGMENT	;+903B
	push	ax	;+903F
	mov	ax, STUB_BUFFER_SEG	;+9040
	push	ax	;+9043
	push	dx	;+9044
	push	cx	;+9045
	OUTCALL	IDE_READ	;+9046
else
	mov	ax, 3F00h	;@09F11
	call	DOS_CALL	;@09F14
endif
	pop	ds	;@09F17
	call	@@14	;@09F18
	mov	ax, word ptr [bp+RS_SIZE]	;@09F1B
@@11:	mov	word ptr ds:[STUB_IMAGE_SIZE], ax	;@09F1E
	mov	word ptr ds:[STUB_FILE_SIZE], ax	;@09F21
	add	ax, 0Fh	;@09F24
	and	ax, 0FFF0h	;@09F27
	mov	word ptr ds:[NE_HEADER_OFFSET], ax	;@09F2A
	mov	sp, bp	;@09F2D
	pop	bp	;@09F2F
	ret	;@09F30
@@12:	mov	ax, MESSAGE_NAME_1	;@09F31
	push	ds	;@09F34
	push	ax	;@09F35
	mov	ax, 4	;@09F36
	push	ax	;@09F39
	mov	ax, M_CANT_OPEN_FILE	;@09F3A
	push	ax	;@09F3D
	call FATAL	;@09F3E
@@13:	call	@@14	;@09F41
	xor	ax, ax	;@09F44
	push	ax	;@09F46
	mov	ax, M_STUB_OVER_64K	;@09F47
	push	ax	;@09F4A
	call FATAL	;@09F4B
@@14:	mov	bx, word ptr [bp+RS_HANDLE]	;@09F4E
ifdef	IDE
	push	bx	;+9096
	OUTCALL	IDE_CLOSE	;+9097
else
	call	CLOSE_FILE	;@09F51
endif
	ret	;@09F54
; WRITE_NE_STUB: (NE output) fix up the DOS stub's MZ header in its buffer (STUB_BUFFER_SEG): its
; relocation table at 40h (the entries, if any, moved there); NE_HEADER_OFFSET to 3Ch
; (MZ_NEW_HEADER, a doubleword); MZ_MIN_ALLOC 0 for a stub file named by STUB; then write the
; stub (STUB_IMAGE_SIZE bytes) at the start of the output image (formerly STUB_HEADER_ROOM).
WRITE_NE_STUB:	push	ds	;@09F55
	push	word ptr ds:[NE_HEADER_OFFSET]	;@09F56
	push	word ptr ds:[STUB_FILE_NAME]	;@09F5A
	LOADTAB	ds, <STUB_BUFFER_SEG>	;@09F5E
	cmp	word ptr ds:[MZ_RELOC_COUNT], 0	;@09F62
	je	@@1	;@09F67
	cmp	word ptr ds:[MZ_RELOC_TABLE], 40h	;@09F69
	je	@@1	;@09F6E
	mov	cx, word ptr ds:[MZ_RELOC_COUNT]	;@09F70
	shl	cx, 1	;@09F74
	push	cx	;@09F76
	shl	cx, 1	;@09F77
	push	ds	;@09F79
	pop	es	;@09F7A
	mov	si, word ptr ds:[MZ_RELOC_TABLE]	;@09F7B
	add	si, cx	;@09F7F
	sub	si, 2	;@09F81
	mov	di, 40h	;@09F84
	add	di, cx	;@09F87
	sub	di, 2	;@09F89
	pop	cx	;@09F8C
	std	;@09F8D
	rep movsw	;@09F8E
	cld	;@09F90
@@1:	pop	bx	;@09F91
	pop	ax	;@09F92
	mov	word ptr ds:[MZ_NEW_HEADER], ax	;@09F93
	mov	word ptr ds:[MZ_NEW_HEADER+2], 0	;@09F96
	mov	word ptr ds:[MZ_RELOC_TABLE], 40h	;@09F9C
	or	bx, bx	;@09FA2
	je	@@2	;@09FA4
	mov	word ptr ds:[MZ_MIN_ALLOC], 0	;@09FA6
@@2:	pop	ds	;@09FAC
	mov	cx, word ptr ds:[STUB_IMAGE_SIZE]	;@09FAD
	sub	ax, ax	;@09FB1
	cwd	;@09FB3
	xor	si, si	;@09FB4
	mov	bx, STUB_BUFFER_SEG	;@09FB6
	call	IMAGE_WRITE_FAR	;@09FB9
	ret	;@09FBC
; BUILD_NE_HEADER: (NE output) fill in the new executable header (NE_HEADER, 40h bytes) and lay
; out its tables: signature, linker version 5.10, flags, heap and stack sizes, the automatic
; data segment (warning when there is none, error when it, the heap and the stack pass 64K),
; initial SS, the "no stack" warning, the module-reference count, the nonresident names
; (BUILD_NONRESIDENT_NAMES), resident names (BUILD_RESIDENT_NAMES) and entry table
; (BUILD_ENTRY_TABLE), the offset of each table (no resources), the target OS and
; HEADER_PARAGRAPHS. Fatal over 254 segments; an empty last segment is not counted (formerly NE_CHECK_DATA).
BUILD_NE_HEADER:	mov	word ptr ds:[NE_HEADER], 454Eh	;@09FBD
	mov	byte ptr ds:[NE_LINKER_VERSION], 5	;@09FC3
	mov	byte ptr ds:[NE_LINKER_REVISION], 0Ah	;@09FC8
	mov	ax, word ptr ds:[NE_PROGRAM_FLAGS]	;@09FCD
	cmp	byte ptr ds:[PROTMODE_FLAG], 1	;@09FD0
	jne	@@1	;@09FD5
	or	ax, 8	;@09FD7
@@1:	mov	word ptr ds:[NE_FLAGS], ax	;@09FDA
	call	GET_HEAP_STACK_SIZE	;@09FDD
	mov	word ptr ds:[NE_HEAP_SIZE], ax	;@09FE0
	cmp	byte ptr ds:[STACK_SEGMENT_FOUND], 1	;@09FE3
	je	@@2	;@09FE8
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@09FEA
	je	@@2	;@09FEF
	mov	word ptr ds:[NE_STACK_SIZE], bx	;@09FF1
@@2:	xor	ax, ax	;@09FF5
	test	word ptr ds:[NE_PROGRAM_FLAGS], 3	;@09FF7
	je	@@6	;@09FFD
	mov	bx, word ptr ds:[DGROUP_ENTRY]	;@09FFF
	cmp	bx, -1	;@0A003
	jne	@@4	;@0A006
	xor	cx, cx	;@0A008
	push	cx	;@0A00A
	mov	ax, M_NO_AUTO_DATA	;@0A00B
	push	ax	;@0A00E
	call WARNING	;@0A00F
	jmp	short @@7	;@0A012
@@3:	xor	cx, cx	;@0A014
	push	cx	;@0A016
	mov	ax, M_AUTO_DATA_OVER_64K	;@0A017
	push	ax	;@0A01A
	call ERROR	;@0A01B
	jmp	short @@5	;@0A01E
@@4:	LOADTAB	es, <GROUP_TABLE_SEG>	;@0A020
	mov	ax, word ptr es:[bx+GE_NUMBER]	;@0A024
	push	ax	;@0A028
	mov	ax, word ptr es:[bx+GE_SIZE]	;@0A029
	add	ax, word ptr ds:[NE_HEAP_SIZE]	;@0A02D
	jb	@@3	;@0A031
	add	ax, word ptr ds:[NE_STACK_SIZE]	;@0A033
	jae	@@5	;@0A037
	cmp	ax, 0	;@0A039
	jne	@@3	;@0A03C
@@5:	pop	ax	;@0A03E
@@6:	mov	word ptr ds:[NE_AUTODATA_SEGMENT], ax	;@0A03F
@@7:	cmp	word ptr ds:[INITIAL_SS], 0	;@0A042
	jne	@@8	;@0A047
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0A049
	je	@@8	;@0A04E
	mov	ax, word ptr ds:[NE_AUTODATA_SEGMENT]	;@0A050
	mov	word ptr ds:[INITIAL_SS], ax	;@0A053
@@8:	cmp	byte ptr ds:[STACK_SEGMENT_FOUND], 1	;@0A056
	je	@@9	;@0A05B
	cmp	word ptr ds:[NE_STACK_SIZE], 0	;@0A05D
	jne	@@9	;@0A062
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0A064
	je	@@9	;@0A069
	call	WARN_NO_STACK	;@0A06B
@@9:	mov	ax, word ptr ds:[MODREF_TABLE_SIZE]	;@0A06E
	shr	ax, 1	;@0A071
	mov	word ptr ds:[NE_MODREF_COUNT], ax	;@0A073
	call	BUILD_NONRESIDENT_NAMES	;@0A076
	mov	word ptr ds:[NE_NONRES_NAMES_SIZE], cx	;@0A079
	mov	ax, 40h	;@0A07D
	mov	word ptr ds:[NE_SEGMENT_TABLE_OFFSET], ax	;@0A080
	mov	cx, word ptr ds:[NE_SEGMENT_COUNT]	;@0A083
	cmp	cx, 0FEh	;@0A087
	jbe	@@10	;@0A08B
	jmp	@@13	;@0A08D
@@10:	mov	bx, word ptr ds:[GROUP_TABLE_END]	;@0A090
	or	bx, bx	;@0A094
	je	@@12	;@0A096
	sub	bx, 14h	;@0A098
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0A09B
	mov	dx, word ptr ds:[FIRST_OVERLAY_SEGMENT]	;@0A09F
	cmp	dx, -1	;@0A0A3
	je	@@11	;@0A0A6
	mov	bx, dx	;@0A0A8
	mov	cx, word ptr es:[bx+GE_NUMBER]	;@0A0AA
@@11:	push	ax	;@0A0AE
	mov	ax, word ptr es:[bx+GE_SIZE]	;@0A0AF
	or	ax, word ptr es:[bx+GE_SIZE_HI]	;@0A0B3
	pop	ax	;@0A0B7
	jne	@@12	;@0A0B8
	dec	cx	;@0A0BA
	mov	word ptr ds:[NE_SEGMENT_COUNT], cx	;@0A0BB
@@12:	shl	cx, 1	;@0A0BF
	shl	cx, 1	;@0A0C1
	shl	cx, 1	;@0A0C3
	add	ax, cx	;@0A0C5
	mov	word ptr ds:[NE_RESOURCE_TABLE_OFFSET], ax	;@0A0C7
	mov	word ptr ds:[NE_RESIDENT_NAMES_OFFSET], ax	;@0A0CA
	push	ax	;@0A0CD
	call	BUILD_RESIDENT_NAMES	;@0A0CE
	pop	ax	;@0A0D1
	add	ax, cx	;@0A0D2
	mov	word ptr ds:[NE_MODREF_TABLE_OFFSET], ax	;@0A0D4
	add	ax, word ptr ds:[MODREF_TABLE_SIZE]	;@0A0D7
	mov	word ptr ds:[NE_IMPORT_NAMES_OFFSET], ax	;@0A0DB
	add	ax, word ptr ds:[NE_MODULE_REF_COUNT]	;@0A0DE
	mov	word ptr ds:[NE_ENTRY_TABLE_OFFSET], ax	;@0A0E2
	push	ax	;@0A0E5
	call	BUILD_ENTRY_TABLE	;@0A0E6
	mov	word ptr ds:[NE_ENTRY_TABLE_LENGTH], ax	;@0A0E9
	pop	ax	;@0A0EC
	add	ax, word ptr ds:[NE_ENTRY_TABLE_LENGTH]	;@0A0ED
	push	ax	;@0A0F1
	push	cx	;@0A0F2
	add	ax, word ptr ds:[NE_HEADER_OFFSET]	;@0A0F3
	mov	word ptr ds:[NE_NONRES_NAMES_OFFSET], ax	;@0A0F7
	mov	word ptr ds:[NE_NONRES_NAMES_OFFSET+2], 0	;@0A0FA
	mov	word ptr ds:[NE_RESOURCE_SEG_COUNT], 0	;@0A100
	call	GET_PROGRAM_KIND	;@0A106
	mov	byte ptr ds:[NE_TARGET_OS], al	;@0A109
	mov	ax, word ptr ds:[NE_NONRES_NAMES_OFFSET]	;@0A10C
	add	ax, word ptr ds:[NE_NONRES_NAMES_SIZE]	;@0A10F
	add	ax, 0Fh	;@0A113
	and	ax, 0FFF0h	;@0A116
	mov	bx, word ptr ds:[SEGMENT_ALIGN_MASK]	;@0A119
	add	ax, bx	;@0A11D
	and	bx, ax	;@0A11F
	xor	ax, bx	;@0A121
	mov	cl, 4	;@0A123
	shr	ax, cl	;@0A125
	mov	word ptr ds:[HEADER_PARAGRAPHS], ax	;@0A127
	pop	cx	;@0A12A
	pop	ax	;@0A12B
	ret	;@0A12C
@@13:	xor	ax, ax	;@0A12D
	push	ax	;@0A12F
	mov	ax, M_NE_SEGMENT_LIMIT	;@0A130
	push	ax	;@0A133
	call FATAL	;@0A134
; WRITE_NE_HEADER: (NE output) warn "No program starting address defined" when there is none (not
; for a DLL), write the stub (WRITE_NE_STUB), set the file size (WRITE_DEBUG_HEADER) and put it
; in the stub's MZ header (EXE_LAST_PAGE_BYTES, EXE_PAGE_COUNT at file offset 2), then write the
; NE header (NE_HEADER, 40h bytes) at NE_HEADER_OFFSET (formerly WARN_NO_START).
WRITE_NE_HEADER:	mov	ax, word ptr ds:[START_IP]	;@0A137
	or	ax, word ptr ds:[START_CS]	;@0A13A
	jne	@@1	;@0A13E
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0A140
	je	@@1	;@0A145
	xor	ax, ax	;@0A147
	push	ax	;@0A149
	mov	ax, M_NO_START_ADDRESS	;@0A14A
	push	ax	;@0A14D
	call WARNING	;@0A14E
@@1:	call	WRITE_NE_STUB	;@0A151
	mov	ax, word ptr ds:[HEADER_PARAGRAPHS]	;@0A154
	call	WRITE_DEBUG_HEADER	;@0A157
	mov	ax, 2	;@0A15A
	cwd	;@0A15D
	mov	cx, 4	;@0A15E
	mov	si, EXE_LAST_PAGE_BYTES	;@0A161
	call	IMAGE_WRITE	;@0A164
	mov	cx, 40h	;@0A167
	mov	si, NE_HEADER	;@0A16A
	mov	ax, word ptr ds:[NE_HEADER_OFFSET]	;@0A16D
	xor	dx, dx	;@0A170
	call	IMAGE_WRITE	;@0A172
	ret	;@0A175
; BUILD_NE_SEGMENT_ENTRY: (NE output) build the NE segment-table entry (8 bytes at
; NE_SEG_FILE_SECTOR) of the frame at BX: its file place shifted by NE_ALIGNMENT_SHIFT, the
; length of its bytes in the image (place and length 0 when it starts past the image end), its
; size as the minimum allocation, and its flag word from GE_KIND, GE_RELOC_COUNT and GE_NE_FLAGS.
; Fatal "Segment alignment factor too small" when the place does not fit 16 bits, "Segment too
; large for segment table" when its bytes in the image pass 64K. Only caller
; WRITE_NE_SEGMENT_TABLE (formerly NE_ALIGNMENT).
BUILD_NE_SEGMENT_ENTRY:	push	bp	;@0A176
	mov	bp, sp	;@0A177
	sub	sp, 0Ah	;@0A179
	push	ax	;@0A17C
	push	bx	;@0A17D
	push	cx	;@0A17E
	push	dx	;@0A17F
	push	di	;@0A180
	mov	ax, IMAGE_PAGE_SIZE/2	;@0A181
	mul	word ptr ds:[IMAGE_LAST_PAGE]	;@0A184
	add	ax, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@0A188
	adc	dx, 0	;@0A18C
	mov	word ptr [bp+NA_IMAGE_END_HIGH], dx	;@0A18F
	mov	word ptr [bp+NA_IMAGE_END_LOW], ax	;@0A192
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0A195
	mov	ax, word ptr es:[bx+GE_SIZE]	;@0A199
	mov	word ptr [bp+NA_FRAME_SIZE], ax	;@0A19D
	mov	di, bx	;@0A1A0
	mov	ax, word ptr ds:[HEADER_PARAGRAPHS]	;@0A1A2
	xor	dx, dx	;@0A1A5
	add	ax, word ptr es:[di+GE_PARAGRAPH]	;@0A1A7
	adc	dl, byte ptr es:[di+GE_PARAGRAPH_HI]	;@0A1AB
	mov	cx, 4	;@0A1AF
@@1:	shl	ax, 1	;@0A1B2
	rcl	dx, 1	;@0A1B4
	loop	@@1	;@0A1B6
	mov	word ptr [bp+NA_FILE_POS_HIGH], dx	;@0A1B8
	mov	word ptr [bp+NA_FILE_POS_LOW], ax	;@0A1BB
	cmp	dx, word ptr [bp+NA_IMAGE_END_HIGH]	;@0A1BE
	ja	@@7	;@0A1C1
	jb	@@2	;@0A1C3
	cmp	ax, word ptr [bp+NA_IMAGE_END_LOW]	;@0A1C5
	jae	@@7	;@0A1C8
@@2:	add	ax, word ptr [bp+NA_FRAME_SIZE]	;@0A1CA
	adc	dx, 0	;@0A1CD
	cmp	dx, word ptr [bp+NA_IMAGE_END_HIGH]	;@0A1D0
	ja	@@8	;@0A1D3
	jb	@@3	;@0A1D5
	cmp	ax, word ptr [bp+NA_IMAGE_END_LOW]	;@0A1D7
	ja	@@8	;@0A1DA
@@3:	mov	ax, word ptr [bp+NA_FRAME_SIZE]	;@0A1DC
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax	;@0A1DF
	mov	word ptr ds:[NE_SEG_FILE_LENGTH], ax	;@0A1E2
	jmp	short @@9	;@0A1E5
@@4:	jbe	@@5	;@0A1E7
	jmp	@@21	;@0A1E9
@@5:	or	ax, ax	;@0A1EC
	je	@@6	;@0A1EE
	jmp	@@21	;@0A1F0
@@6:	mov	word ptr ds:[NE_SEG_FILE_LENGTH], 0	;@0A1F3
	mov	ax, word ptr [bp+NA_FRAME_SIZE]	;@0A1F9
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax	;@0A1FC
	jmp	short @@9	;@0A1FF
@@7:	mov	ax, 0	;@0A201
	mov	word ptr ds:[NE_SEG_FILE_SECTOR], ax	;@0A204
	mov	word ptr ds:[NE_SEG_FILE_LENGTH], ax	;@0A207
	mov	ax, word ptr [bp+NA_FRAME_SIZE]	;@0A20A
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax	;@0A20D
	jmp	short @@11	;@0A210
@@8:	mov	dx, word ptr [bp+NA_IMAGE_END_HIGH]	;@0A212
	mov	ax, word ptr [bp+NA_IMAGE_END_LOW]	;@0A215
	sub	ax, word ptr [bp+NA_FILE_POS_LOW]	;@0A218
	sbb	dx, word ptr [bp+NA_FILE_POS_HIGH]	;@0A21B
	cmp	dx, 1	;@0A21E
	jae	@@4	;@0A221
	mov	word ptr ds:[NE_SEG_FILE_LENGTH], ax	;@0A223
	mov	ax, word ptr [bp+NA_FRAME_SIZE]	;@0A226
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax	;@0A229
@@9:	mov	dx, word ptr [bp+NA_FILE_POS_HIGH]	;@0A22C
	mov	ax, word ptr [bp+NA_FILE_POS_LOW]	;@0A22F
	mov	cx, word ptr ds:[NE_ALIGNMENT_SHIFT]	;@0A232
@@10:	shr	dx, 1	;@0A236
	rcr	ax, 1	;@0A238
	loop	@@10	;@0A23A
	or	dx, dx	;@0A23C
	jne	@@20	;@0A23E
	mov	word ptr ds:[NE_SEG_FILE_SECTOR], ax	;@0A240
@@11:	mov	dx, 0C00h	;@0A243
	cmp	byte ptr es:[di+GE_KIND], 4	;@0A246
	jne	@@12	;@0A24B
	or	dx, 11h	;@0A24D
@@12:	cmp	byte ptr es:[di+GE_KIND], 0	;@0A250
	jg	@@13	;@0A255
	or	dx, 1	;@0A257
@@13:	cmp	word ptr es:[di+GE_RELOC_COUNT], 0	;@0A25A
	je	@@14	;@0A25F
	or	dx, 100h	;@0A261
@@14:	test	byte ptr es:[di+GE_NE_FLAGS], 1	;@0A265
	je	@@15	;@0A26A
	or	dx, 10h	;@0A26C
@@15:	test	byte ptr es:[di+GE_NE_FLAGS], 2	;@0A26F
	je	@@16	;@0A274
	or	dx, 20h	;@0A276
@@16:	test	byte ptr es:[di+GE_NE_FLAGS], 4	;@0A279
	je	@@17	;@0A27E
	or	dx, 40h	;@0A280
@@17:	test	byte ptr es:[di+GE_NE_FLAGS], 8	;@0A283
	je	@@18	;@0A288
	or	dx, 80h	;@0A28A
@@18:	test	byte ptr es:[di+GE_NE_FLAGS], 10h	;@0A28E
	je	@@19	;@0A293
	or	dx, 1000h	;@0A295
@@19:	mov	word ptr ds:[NE_SEG_FLAGS], dx	;@0A299
	pop	di	;@0A29D
	pop	dx	;@0A29E
	pop	cx	;@0A29F
	pop	bx	;@0A2A0
	pop	ax	;@0A2A1
	mov	sp, bp	;@0A2A2
	pop	bp	;@0A2A4
	ret	;@0A2A5
@@20:	xor	ax, ax	;@0A2A6
	push	ax	;@0A2A8
	mov	ax, M_ALIGNMENT_TOO_SMALL	;@0A2A9
	push	ax	;@0A2AC
	call FATAL	;@0A2AD
@@21:	xor	ax, ax	;@0A2B0
	push	ax	;@0A2B2
	mov	ax, M_SEGMENT_TABLE_SIZE	;@0A2B3
	push	ax	;@0A2B6
	call FATAL	;@0A2B7
; WRITE_NE_SEGMENT_TABLE: (NE output) the NE segment table, 8 bytes a segment, at the
; header's segment-table offset (6BFh, from the header's place 7652h).
WRITE_NE_SEGMENT_TABLE:	mov	ax, word ptr ds:[NE_HEADER_OFFSET]	;@0A2BA
	add	ax, word ptr ds:[NE_SEGMENT_TABLE_OFFSET]	;@0A2BD
	xor	bx, bx	;@0A2C1
@@1:	cmp	bx, word ptr ds:[GROUP_TABLE_END]	;@0A2C3
	jae	@@3	;@0A2C7
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0A2C9
	push	ax	;@0A2CD
	mov	ax, word ptr es:[bx+GE_SIZE]	;@0A2CE
	or	ax, word ptr es:[bx+GE_SIZE_HI]	;@0A2D2
	pop	ax	;@0A2D6
	je	@@2	;@0A2D7
	call	BUILD_NE_SEGMENT_ENTRY	;@0A2D9
	mov	cx, 8	;@0A2DC
	mov	si, NE_SEG_FILE_SECTOR	;@0A2DF
	xor	dx, dx	;@0A2E2
	call	IMAGE_WRITE	;@0A2E4
@@2:	add	bx, 14h	;@0A2E7
	jmp	@@1	;@0A2EA
@@3:	ret	;@0A2EC
; WRITE_NE_MODULE_REFS: the NE module-reference table (7C4h bytes from the pool at 7C6h), at
; its offset (6C5h).
WRITE_NE_MODULE_REFS:	mov	cx, word ptr ds:[MODREF_TABLE_SIZE]	;@0A2ED
	jcxz	@@1	;@0A2F1
	push	ds	;@0A2F3
	push	si	;@0A2F4
	mov	ax, word ptr ds:[NE_HEADER_OFFSET]	;@0A2F5
	add	ax, word ptr ds:[NE_MODREF_TABLE_OFFSET]	;@0A2F8
	xor	dx, dx	;@0A2FC
	xor	si, si	;@0A2FE
	mov	bx, MODREF_TABLE_SIZE+2	;@0A300
	call	IMAGE_WRITE_FAR	;@0A303
	pop	si	;@0A306
	pop	ds	;@0A307
@@1:	ret	;@0A308
; WRITE_NE_IMPORTED_NAMES: the NE imported-names table (the names in the table at 7CEh), at
; its offset (6C7h), after its first byte.
WRITE_NE_IMPORTED_NAMES:	xor	bx, bx	;@0A309
	mov	cx, word ptr ds:[NE_HEADER_OFFSET]	;@0A30B
	add	cx, word ptr ds:[NE_IMPORT_NAMES_OFFSET]	;@0A30F
	inc	cx	;@0A313
@@1:	cmp	bx, word ptr ds:[IMPORT_NAMES_END]	;@0A314
	jae	@@2	;@0A318
	LOADTAB	es, <IMPORT_NAMES_SEG>	;@0A31A
	mov	si, word ptr es:[bx]	;@0A31E
	push	bx	;@0A321
	xchg	ax, cx	;@0A322
	xor	dx, dx	;@0A323
	mov	bx, si	;@0A325
	and	bx, 3	;@0A327
	shl	bx, 1	;@0A32A
	shl	bx, 1	;@0A32C
	shl	bx, 1	;@0A32E
	lea	bx, [bx+NAME_POOL_SEGMENTS]	;@0A330
	push	si	;@0A334
	and	si, 3	;@0A335
	shl	si, 1	;@0A338
	shl	si, 1	;@0A33A
	shl	si, 1	;@0A33C
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@0A33E
	pop	si	;@0A342
	add	si, 2	;@0A343
	mov	cl, byte ptr es:[si]	;@0A346
	and	cx, 3Fh	;@0A349
	mov	byte ptr es:[si], cl	;@0A34C
	inc	cx	;@0A34F
	call	IMAGE_WRITE_FAR	;@0A350
	add	cx, ax	;@0A353
	pop	bx	;@0A355
	add	bx, 6	;@0A356
	jmp	@@1	;@0A359
@@2:	ret	;@0A35B
; WRITE_NE_RELOC_COUNTS: for each frame with relocations, write its relocation count
; (GE_RELOC_COUNT, a word) into the image just after its bytes, at (HEADER_PARAGRAPHS +
; GE_PARAGRAPH) * 16 + GE_SIZE, where its NE relocation records start (formerly WRITE_NE_SEGMENT_DATA).
WRITE_NE_RELOC_COUNTS:	push	bx	;@0A35C
	push	cx	;@0A35D
	push	dx	;@0A35E
	push	si	;@0A35F
	push	di	;@0A360
	sub	si, si	;@0A361
@@1:	cmp	si, word ptr ds:[GROUP_TABLE_END]	;@0A363
	jae	@@3	;@0A367
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0A369
	mov	ax, word ptr es:[si+GE_PARAGRAPH]	;@0A36D
	mov	dl, byte ptr es:[si+GE_PARAGRAPH_HI]	;@0A371
	mov	dh, 0	;@0A375
	add	ax, word ptr ds:[HEADER_PARAGRAPHS]	;@0A377
	adc	dl, dh	;@0A37B
	shl	ax, 1	;@0A37D
	rcl	dx, 1	;@0A37F
	shl	ax, 1	;@0A381
	rcl	dx, 1	;@0A383
	shl	ax, 1	;@0A385
	rcl	dx, 1	;@0A387
	shl	ax, 1	;@0A389
	rcl	dx, 1	;@0A38B
	add	ax, word ptr es:[si+GE_SIZE]	;@0A38D
	adc	dx, word ptr es:[si+GE_SIZE_HI]	;@0A391
	push	si	;@0A395
	mov	cx, 2	;@0A396
	cmp	word ptr es:[si+GE_RELOC_COUNT], 0	;@0A399
	je	@@2	;@0A39E
	lea	si, [si+GE_RELOC_COUNT]	;@0A3A0
	mov	bx, GROUP_TABLE_SEG	;@0A3A3
	call	IMAGE_WRITE_FAR	;@0A3A6
@@2:	pop	si	;@0A3A9
	add	si, 14h	;@0A3AA
	jmp	@@1	;@0A3AD
@@3:	pop	di	;@0A3AF
	pop	si	;@0A3B0
	pop	dx	;@0A3B1
	pop	cx	;@0A3B2
	pop	bx	;@0A3B3
	ret	;@0A3B4
; WRITE_NE_TABLES: the tables of a new executable, in file order.
WRITE_NE_TABLES:	call	WRITE_NE_HEADER	;@0A3B5
	call	WRITE_NE_SEGMENT_TABLE	;@0A3B8
	call	WRITE_NE_RESIDENT_NAMES	;@0A3BB
	call	WRITE_NE_MODULE_REFS	;@0A3BE
	call	WRITE_NE_IMPORTED_NAMES	;@0A3C1
	call	WRITE_NE_ENTRY_TABLE	;@0A3C4
	call	WRITE_NE_NONRESIDENT_NAMES	;@0A3C7
	call	WRITE_NE_RELOC_COUNTS	;@0A3CA
	ret	;@0A3CD
; NE_COUNT_IMPORT_RELOCS: count one relocation (GE_RELOC_COUNT) in the frame of each fixup that
; refers to an imported symbol (the import-reference pools at 80Ah); a reference from a
; communal record (VIRDEF, IR_SEGMENT bit 0) is an error (M_VIRDEF_IMPORT). Then free the pools (formerly NE_VIRDEF_IMPORT).
NE_COUNT_IMPORT_RELOCS:	push	si	;@0A3CE
	push	di	;@0A3CF
	xor	si, si	;@0A3D0
	push	si	;@0A3D2
	mov	bx, IMPORT_REF_POOL_SEGS-4	;@0A3D3
	jmp	short @@4	;@0A3D6
@@1:	push	si	;@0A3D8
	xor	ax, ax	;@0A3D9
	push	ax	;@0A3DB
	mov	ax, M_VIRDEF_IMPORT	;@0A3DC
	push	ax	;@0A3DF
	call ERROR	;@0A3E0
	pop	si	;@0A3E3
	jmp	short @@3	;@0A3E4
@@2:	push	bx	;@0A3E6
	push	si	;@0A3E7
	and	si, 3	;@0A3E8
	shl	si, 1	;@0A3EB
	shl	si, 1	;@0A3ED
	shl	si, 1	;@0A3EF
	LOADSEG	es, <si+IMPORT_REF_POOL_SEGS>	;@0A3F1
	pop	si	;@0A3F5
	mov	di, word ptr es:[si+IR_SYMBOL]	;@0A3F6
	mov	bx, word ptr es:[si]	;@0A3FA
	push	di	;@0A3FD
	and	di, 3	;@0A3FE
	shl	di, 1	;@0A401
	shl	di, 1	;@0A403
	shl	di, 1	;@0A405
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@0A407
	pop	di	;@0A40B
	test	byte ptr es:[di+SY_FLAGS], 20h	;@0A40C
	je	@@3	;@0A411
	test	bx, 1	;@0A413
	jne	@@1	;@0A417
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0A419
	mov	bx, word ptr es:[bx]	;@0A41D
	cmp	bx, -1	;@0A420
	je	@@3	;@0A423
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0A425
	inc	word ptr es:[bx+GE_RELOC_COUNT]	;@0A429
@@3:	pop	bx	;@0A42D
	add	si, 4	;@0A42E
@@4:	cmp	si, word ptr [bx+PL_FREE]	;@0A431
	jb	@@2	;@0A434
	cmp	bx, IMPORT_REF_POOL_CURRENT+10	;@0A436
	ja	@@5	;@0A43A
	add	bx, 8	;@0A43C
	pop	si	;@0A43F
	inc	si	;@0A440
	push	si	;@0A441
	jmp	@@4	;@0A442
@@5:	pop	si	;@0A444
	mov	di, IMPORT_REF_POOL_SEGS-4	;@0A445
	call	CLEAR_LIST_POOLS	;@0A448
	call	FREE_LIST_POOLS	;@0A44B
	pop	di	;@0A44E
	pop	si	;@0A44F
	ret	;@0A450
; DEFAULT_STUB: the DOS program a Windows executable gets when the .DEF file names none
; ("This program must be run under Microsoft Windows").
DEFAULT_STUB	db	4Dh, 5Ah, 0, 0, 0, 0, 0, 0, 4, 0, 0Fh, 0, 0FFh, 0FFh, 0, 0, 0B8h	;@0A451
	db	0, 0, 0, 0, 0, 0, 0, 40h, 0, 0BAh, 10h, 0, 0Eh, 1Fh, 0B4h, 9, 0CDh
	db	21h, 0B8h, 1, 4Ch, 0CDh, 21h, 90h, 90h, 'This program must be run under Microsoft Windows.'
	db	0Dh, 0Ah, 24h, 0BAh, 10h, 0, 0Eh, 1Fh, 0B4h, 9, 0CDh, 21h, 0B8h
	db	1, 4Ch, 0CDh, 21h, 90h, 90h, 'This program must be run under OS/2.'
	db	0Dh, 0Ah, 24h
ifndef	IDE
	db	0Ah dup (0)
endif
WORD_10	dw	10
WORD_16	dw	16

; module definition keywords: token number and handler
DEF_SECTIONS	dw	25, DEF_NAME	;@0A4F4
	dw	20, DEF_LIBRARY
	dw	9, DEF_DESCRIPTION
	dw	14, DEF_EXETYPE
	dw	7, DEF_CODE
	dw	8, DEF_DATA
	dw	37, DEF_SEGMENTS
	dw	17, DEF_HEAPSIZE
	dw	40, DEF_STACKSIZE
	dw	15, DEF_EXPORTS
	dw	18, DEF_IMPORTS
	dw	41, DEF_STUB
	dw	32, DEF_PROTMODE
	dw	35, DEF_REALMODE
; HEX_VALUE: AL as a hex digit's value; carry set when it is not one.
HEX_VALUE:	cmp	al, 30h	;@0A52C
	jb	@@4	;@0A52E
	cmp	al, 39h	;@0A530
	ja	@@1	;@0A532
	sub	al, 30h	;@0A534
	jmp	short @@3	;@0A536
@@1:	cmp	al, 41h	;@0A538
	jb	@@4	;@0A53A
	cmp	al, 46h	;@0A53C
	ja	@@2	;@0A53E
	sub	al, 37h	;@0A540
	jmp	short @@3	;@0A542
@@2:	cmp	al, 61h	;@0A544
	jb	@@4	;@0A546
	cmp	al, 66h	;@0A548
	ja	@@4	;@0A54A
	sub	al, 57h	;@0A54C
@@3:	xor	ah, ah	;@0A54E
	clc	;@0A550
	jmp	short @@5	;@0A551
@@4:	stc	;@0A553
@@5:	ret	;@0A554
; DEF_POOL: a far-heap pool (POOL_INIT) of CX bytes for the list at BX, with its first CX bytes
; counted as used (PL_FREE = PL_LIMIT = CX), so that offset 0 is never an entry (inferred).
DEF_POOL:	push	ds	;@0A555
	lea	ax, [bx+PL_SEG]	;@0A556
	push	ax	;@0A559
	mov	word ptr [bx+PL_FREE], cx	;@0A55A
	mov	word ptr [bx], cx	;@0A55D
	push	cx	;@0A55F
	OUTCALL	POOL_INIT	;@0A560
	ret	;@0A565
; DEF_INIT: the pools for the .DEF file's names, exports, imports and segments.
DEF_INIT:	push	bx	;@0A566
	push	cx	;@0A567
	push	di	;@0A568
	push	es	;@0A569
	xor	ax, ax	;@0A56A
	mov	word ptr ds:[EXPORT_LIST_TAIL], ax	;@0A56C
	mov	bx, DEF_RECORD_POOL_SEG-4	;@0A56F
	mov	cx, 2	;@0A572
	call	DEF_POOL	;@0A575
	mov	bx, DEF_NAME_POOL_SEG-4	;@0A578
	mov	cx, 2	;@0A57B
	call	DEF_POOL	;@0A57E
	cld	;@0A581
	push	ds	;@0A582
	pop	es	;@0A583
	call	DEF_BUFFER_RESET	;@0A584
	call	CLEAR_DEF_HASH	;@0A587
	mov	ax, 0	;@0A58A
	pop	es	;@0A58D
	pop	di	;@0A58E
	pop	cx	;@0A58F
	pop	bx	;@0A590
	ret	;@0A591
; OUTPUT_FILE_NAME: the output file's name, as a .DEF name entry: the description when a .DEF
; file gives none.
OUTPUT_FILE_NAME:	push	bx	;@0A592
	push	si	;@0A593
	push	di	;@0A594
	push	ds	;@0A595
	mov	di, word ptr ds:[OUTPUT_NAME_LIST]	;@0A596
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0A59A
	mov	es, word ptr es:[bx]	;@0A59E
	add	di, 2	;@0A5A1
	xor	ax, ax	;@0A5A4
	mov	cx, 0FFFFh	;@0A5A6
	cld	;@0A5A9
	repne scasb	;@0A5AA
	neg	cx	;@0A5AC
	sub	cx, 2	;@0A5AE
	sub	di, 2	;@0A5B1
@@1:	cmp	byte ptr es:[di], 5Ch	;@0A5B4
	je	@@2	;@0A5B8
	cmp	byte ptr es:[di], 3Ah	;@0A5BA
	je	@@2	;@0A5BE
	dec	di	;@0A5C0
	loop	@@1	;@0A5C1
@@2:	inc	di	;@0A5C3
	mov	si, di	;@0A5C4
	push	es	;@0A5C6
	pop	ds	;@0A5C7
	mov	es, word ptr TABLES_SEGMENT	;@0A5C8
	mov	di, DEF_TOKEN_TEXT+1	;@0A5CD
@@3:	lodsb	;@0A5D0
	or	al, al	;@0A5D1
	je	@@4	;@0A5D3
	stosb	;@0A5D5
	jmp	@@3	;@0A5D6
@@4:	pop	ds	;@0A5D8
	mov	ax, di	;@0A5D9
	mov	bx, DEF_TOKEN_TEXT+1	;@0A5DB
	sub	ax, bx	;@0A5DE
	dec	bx	;@0A5E0
	mov	byte ptr [bx], al	;@0A5E1
	call	DEF_FIND_OR_ADD_NAME	;@0A5E3
	mov	word ptr ds:[FILE_MODULE_NAME], bx	;@0A5E6
	mov	ax, bx	;@0A5EA
	pop	di	;@0A5EC
	pop	si	;@0A5ED
	pop	bx	;@0A5EE
	ret	;@0A5EF
; DEFAULT_MODULE_NAME: the module name when the .DEF file gives none: the file name (76A8h, or
; OUTPUT_FILE_NAME) without its extension, in the buffer at 3E7Bh.
DEFAULT_MODULE_NAME:	push	bx	;@0A5F0
	push	cx	;@0A5F1
	push	si	;@0A5F2
	push	di	;@0A5F3
	mov	si, word ptr ds:[FILE_MODULE_NAME]	;@0A5F4
	or	si, si	;@0A5F8
	jne	@@1	;@0A5FA
	call	OUTPUT_FILE_NAME	;@0A5FC
	mov	si, ax	;@0A5FF
@@1:	push	ds	;@0A601
	push	ds	;@0A602
	pop	es	;@0A603
	mov	di, DEF_TOKEN_TEXT+1	;@0A604
	LOADTAB	ds, <DEF_NAME_POOL_SEG>	;@0A607
	xor	ax, ax	;@0A60B
	lodsb	;@0A60D
	mov	cx, ax	;@0A60E
	jcxz	@@3	;@0A610
@@2:	lodsb	;@0A612
	cmp	al, 2Eh	;@0A613
	je	@@3	;@0A615
	stosb	;@0A617
	loop	@@2	;@0A618
@@3:	pop	ds	;@0A61A
	mov	ax, di	;@0A61B
	mov	bx, DEF_TOKEN_TEXT+1	;@0A61D
	sub	ax, bx	;@0A620
	dec	bx	;@0A622
	mov	byte ptr [bx], al	;@0A623
	call	DEF_FIND_OR_ADD_NAME	;@0A625
	mov	ax, bx	;@0A628
	pop	di	;@0A62A
	pop	si	;@0A62B
	pop	cx	;@0A62C
	pop	bx	;@0A62D
	ret	;@0A62E
; DEF_FILL_DEFAULTS: after the .DEF file, fill in what it left out: the description (769Ch),
; the module name (768Ch), and the program's kind.
DEF_FILL_DEFAULTS:	cmp	word ptr ds:[DESCRIPTION_ENTRY], 0	;@0A62F
	jne	@@1	;@0A634
	call	OUTPUT_FILE_NAME	;@0A636
	mov	word ptr ds:[DESCRIPTION_ENTRY], ax	;@0A639
@@1:	cmp	word ptr ds:[DEF_NAME_ENTRY], 0	;@0A63C
	jne	@@2	;@0A641
	call	DEFAULT_MODULE_NAME	;@0A643
	mov	word ptr ds:[DEF_NAME_ENTRY], ax	;@0A646
@@2:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0A649
	je	@@4	;@0A64E
	mov	al, 2	;@0A650
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2	;@0A652
	je	@@3	;@0A657
	mov	al, 1	;@0A659
@@3:	mov	byte ptr ds:[DEF_APP_TYPE], al	;@0A65B
	jmp	short @@6	;@0A65E
@@4:	cmp	byte ptr ds:[DEF_APP_TYPE], 2	;@0A660
	je	@@5	;@0A665
	mov	byte ptr ds:[OUTPUT_PLATFORM], 3	;@0A667
	jmp	short @@6	;@0A66C
@@5:	mov	byte ptr ds:[OUTPUT_PLATFORM], 2	;@0A66E
@@6:	cmp	byte ptr ds:[DEF_MODULE_KIND], 0	;@0A673
	jne	@@8	;@0A678
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0A67A
	je	@@7	;@0A67F
	mov	byte ptr ds:[DEF_MODULE_KIND], 1	;@0A681
	jmp	short @@8	;@0A686
@@7:	and	word ptr ds:[NE_PROGRAM_FLAGS], -3	;@0A688
	or	word ptr ds:[NE_PROGRAM_FLAGS], 8000h	;@0A68D
	or	word ptr ds:[DATA_ATTRIBUTES], 2	;@0A693
@@8:	ret	;@0A698
; DEF_TOKEN: the next token of the .DEF file (DEF_LEXER). A word is looked up as a keyword
; (FIND_DEF_KEYWORD: AL = 6 + its index, BX = its entry + 2); a word that is not one, or a
; quoted string, is entered in the .DEF names (DEF_FIND_OR_ADD_NAME), BX = its name entry. Line ends
; (token 1) are returned.
DEF_TOKEN:	push	es	;@0A699
	push	di	;@0A69A
	push	ds	;@0A69B
	pop	es	;@0A69C
	call	DEF_LEXER	;@0A69D
	cmp	al, 3	;@0A6A0
	je	@@1	;@0A6A2
	cmp	al, 2	;@0A6A4
	jne	@@2	;@0A6A6
	call	FIND_DEF_KEYWORD	;@0A6A8
	jae	@@2	;@0A6AB
@@1:	push	ax	;@0A6AD
	call	DEF_FIND_OR_ADD_NAME	;@0A6AE
	pop	ax	;@0A6B1
@@2:	pop	di	;@0A6B2
	pop	es	;@0A6B3
	ret	;@0A6B4
; COPY_COUNTED_3EFA: copy the counted string at SI to the buffer at 3EFAh in upper case; SI
; then points to the copy (just past the count byte when the string is empty). For
; FIND_DEF_KEYWORD.
COPY_COUNTED_3EFA:	push	ax	;@0A6B5
	push	cx	;@0A6B6
	push	di	;@0A6B7
	push	es	;@0A6B8
	xor	ax, ax	;@0A6B9
	lodsb	;@0A6BB
	mov	cx, ax	;@0A6BC
	jcxz	@@3	;@0A6BE
	push	ds	;@0A6C0
	pop	es	;@0A6C1
	mov	di, DEF_TOKEN_TEXT+80h	;@0A6C2
	stosb	;@0A6C5
@@1:	lodsb	;@0A6C6
	cmp	al, 61h	;@0A6C7
	jb	@@2	;@0A6C9
	cmp	al, 7Ah	;@0A6CB
	ja	@@2	;@0A6CD
	sub	al, 20h	;@0A6CF
@@2:	stosb	;@0A6D1
	loop	@@1	;@0A6D2
	mov	si, DEF_TOKEN_TEXT+80h	;@0A6D4
@@3:	pop	es	;@0A6D7
	pop	di	;@0A6D8
	pop	cx	;@0A6D9
	pop	ax	;@0A6DA
	ret	;@0A6DB
; READ_DEF_FILE: read the .DEF file section by section; a syntax error comes back here
; (the stack saved in [DEF_ERROR_SP]).
READ_DEF_FILE:	push	bp	;@0A6DC
	mov	bp, sp	;@0A6DD
	sub	sp, 0Ah	;@0A6DF
	push	ds	;@0A6E2
	push	si	;@0A6E3
	push	di	;@0A6E4
	mov	word ptr [bp+RDF_EXPORT_COUNT], 0	;@0A6E5
	mov	word ptr [bp+RDF_ORDINAL_COUNT], 0	;@0A6EA
	mov	byte ptr [bp+RDF_EXETYPE], 0	;@0A6EF
	mov	word ptr ds:[DEF_ERROR_SP], sp	;@0A6F3
	mov	word ptr ds:[DEF_FILE_HANDLE], bx	;@0A6F7
	xor	ax, ax	;@0A6FB
	mov	word ptr ds:[DEF_SEGMENT_LIST_TAIL], ax	;@0A6FD
	mov	word ptr ds:[IMPORT_LIST_TAIL], ax	;@0A700
; DEF_NEXT_SECTION: read the next token and dispatch it.
DEF_NEXT_SECTION:	call	DEF_TOKEN	;@0A703
; DEF_DISPATCH: the token in AL starts a statement: end of file, an empty line, or a keyword
; looked up in DEF_SECTIONS.
DEF_DISPATCH:	push	ds	;@0A706
	pop	es	;@0A707
	cmp	al, 0	;@0A708
	je	DEF_END_OF_FILE	;@0A70A
	cmp	al, 1	;@0A70C
	je	DEF_NEXT_SECTION	;@0A70E
	cmp	al, 6	;@0A710
	jb	DEF_SYNTAX_ERROR	;@0A712
	push	es	;@0A714
	push	cs	;@0A715
	pop	es	;@0A716
	mov	di, offset DEF_SECTIONS	;@0A717
	mov	cx, 0Eh	;@0A71A
@@1:	scasw	;@0A71D
	je	@@2	;@0A71E
	inc	di	;@0A720
	inc	di	;@0A721
	loop	@@1	;@0A722
	pop	es	;@0A724
	jmp	short DEF_SYNTAX_ERROR	;@0A725
@@2:	pop	es	;@0A727
	jmp	word ptr cs:[di]	;@0A728
; DEF_SYNTAX_ERROR: leave the .DEF reader (DEF_ERROR_EXIT) with message 13 (M_DEF_SYNTAX,
; "Syntax error"), which READ_DEF_OR_DEFAULTS makes fatal.
DEF_SYNTAX_ERROR:	mov	ax, 0Dh	;@0A72B
; DEF_ERROR_EXIT, DEF_RETURN: leave the .DEF reader (stack from DEF_ERROR_SP) with the error in
; AX and the line number in CX (DEF_LINE_NUMBER), or with none.
DEF_ERROR_EXIT:	mov	cx, word ptr ds:[DEF_LINE_NUMBER]	;@0A72E
	mov	sp, word ptr ds:[DEF_ERROR_SP]	;@0A732
	jmp	short DEF_RETURN	;@0A736
; DEF_END_OF_FILE: end of the .DEF file: DEF_MODULE_KIND minus 1 (now 0 library or none, 1
; application), the export counts, the program flags (NE_PROGRAM_FLAGS) from DATA or by default
; from the module kind, and the application type (EXETYPE, 1 by default).
DEF_END_OF_FILE:	mov	bx, DEF_MODULE_KIND	;@0A738
	cmp	byte ptr [bx], 0	;@0A73B
	je	@@1	;@0A73E
	dec	byte ptr [bx]	;@0A740
@@1:	mov	ax, word ptr [bp+RDF_EXPORT_COUNT]	;@0A742
	mov	word ptr ds:[EXPORT_COUNT], ax	;@0A745
	sub	ax, word ptr [bp+RDF_ORDINAL_COUNT]	;@0A748
	mov	word ptr ds:[UNNUMBERED_EXPORT_COUNT], ax	;@0A74B
	xor	ax, ax	;@0A74E
	test	word ptr ds:[DATA_ATTRIBUTES_GIVEN], 10h	;@0A750
	jne	@@3	;@0A756
	mov	si, 2	;@0A758
	cmp	byte ptr ds:[DEF_MODULE_KIND], 1	;@0A75B
	je	@@2	;@0A760
	mov	si, 1	;@0A762
@@2:	or	ax, si	;@0A765
@@3:	test	word ptr ds:[DATA_ATTRIBUTES], 20h	;@0A767
	je	@@4	;@0A76D
	or	ax, 2	;@0A76F
	jmp	short @@5	;@0A772
@@4:	test	word ptr ds:[DATA_ATTRIBUTES], 10h	;@0A774
	je	@@5	;@0A77A
	or	ax, 1	;@0A77C
@@5:	mov	word ptr ds:[NE_PROGRAM_FLAGS], ax	;@0A77F
	mov	al, byte ptr [bp+RDF_EXETYPE]	;@0A782
	cmp	al, 0	;@0A785
	jne	@@6	;@0A787
	mov	al, 1	;@0A789
@@6:	mov	byte ptr ds:[DEF_APP_TYPE], al	;@0A78B
	xor	ax, ax	;@0A78E
; DEF_RETURN: leave the .DEF reader (AX the error, 0 for none).
DEF_RETURN:	pop	di	;@0A790
	pop	si	;@0A791
	pop	ds	;@0A792
	mov	sp, bp	;@0A793
	pop	bp	;@0A795
	ret	;@0A796
; DEF_READ: the next 800h bytes of the .DEF file into its buffer at 367Ah.
DEF_READ:	mov	dx, DEF_FILE_BUFFER	;@0A797
	mov	cx, 800h	;@0A79A
	mov	bx, word ptr ds:[DEF_FILE_HANDLE]	;@0A79D
	mov	ah, 3Fh	;@0A7A1
	call	DOS_CALL	;@0A7A3
ifdef	IDE
	push	ds	;+9957
	pop	es	;+9958
endif
	cmp	ax, 0FFFFh	;@0A7A6
	je	@@2	;@0A7A9
	mov	si, DEF_FILE_BUFFER	;@0A7AB
	or	ax, ax	;@0A7AE
	jne	@@1	;@0A7B0
	mov	ax, 1	;@0A7B2
	mov	byte ptr [si], 1Ah	;@0A7B5
@@1:	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A7B8
	add	ax, si	;@0A7BC
	mov	word ptr ds:[DEF_BUFFER_END], ax	;@0A7BE
	ret	;@0A7C1
@@2:	mov	ax, 0Eh	;@0A7C2
	jmp	DEF_ERROR_EXIT	;@0A7C5

; the lexer's handler for each character class (below)
DEF_CLASS_HANDLERS	dw	DEF_CLASS_BAD, DEF_CLASS_SPACE, DEF_CLASS_EOF, DEF_CLASS_NEWLINE, DEF_CLASS_NUMBER, DEF_CLASS_WORD, DEF_CLASS_PUNCT, DEF_CLASS_QUOTED, DEF_CLASS_COMMENT	;@0A7C8
; DEF_CHAR_CLASSES: the lexer's class of each character (a word index into DEF_CLASS_HANDLERS).
DEF_CHAR_CLASSES	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 6, 0, 0, 0, 0, 0, 0, 0	;@0A7DA
	db	0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 2, 0Ch, 0Eh, 0Ch, 0Ah, 0Ch, 0Ch
	db	0Eh, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch, 8, 8, 8, 8, 8, 8
	db	8, 8, 8, 8, 0Ch, 10h, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch, 0Ah, 0Ah, 0Ah, 0Ah
	db	0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah
	db	0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ch, 0Ch, 0Ch, 0Ch
	db	0Ah, 0Ch, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah
	db	0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah
	db	0Ah, 0Ah, 0Ch, 0Ch, 0Ch, 0Ch, 0Ch
; DEF_LEXER: one token of the .DEF file, by the class of its first character
; (DEF_CHAR_CLASSES, DEF_CLASS_HANDLERS).
DEF_LEXER:	mov	si, word ptr ds:[DEF_BUFFER_POS]	;@0A85A
; DEF_LEXER_NEXT: the next character, refilling the buffer when it is used up.
DEF_LEXER_NEXT:	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A85E
	jb	@@1	;@0A862
	call	DEF_READ	;@0A864
@@1:	lodsb	;@0A867
	xor	ah, ah	;@0A868
	mov	bx, ax	;@0A86A
	jns	@@2	;@0A86C
	jmp	DEF_SYNTAX_ERROR	;@0A86E
@@2:	mov	bl, byte ptr cs:DEF_CHAR_CLASSES[bx]	;@0A871
	xor	bh, bh	;@0A876
	jmp	word ptr cs:DEF_CLASS_HANDLERS[bx]	;@0A878
; DEF_CLASS_BAD .. DEF_CLASS_QUOTED: the lexer's handlers by character class (DEF_CLASS_HANDLERS):
; a bad character, end of file (token 0), a line end (token 1, counted in [DEF_LINE_NUMBER]), white
; space, punctuation (token 5), a comment to the end of the line, a number, a word, a
; quoted string.
DEF_CLASS_BAD:	jmp	DEF_SYNTAX_ERROR	;@0A87D
; DEF_CLASS_EOF: end of file: token 0.
DEF_CLASS_EOF:	mov	ax, 0	;@0A880
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A883
	ret	;@0A887
; DEF_CLASS_NEWLINE: end of line: token 1 (counts the line).
DEF_CLASS_NEWLINE:	inc	word ptr ds:[DEF_LINE_NUMBER]	;@0A888
	mov	ax, 1	;@0A88C
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A88F
	ret	;@0A893
; DEF_CLASS_SPACE: white space, skipped.
DEF_CLASS_SPACE:	jmp	DEF_LEXER_NEXT	;@0A894
; DEF_CLASS_PUNCT: a punctuation character: token 5 with the character in AH ('@' followed by a word character starts a word, otherwise it is the '@' token, the ordinal mark).
DEF_CLASS_PUNCT:	cmp	al, 40h	;@0A896
	je	@@2	;@0A898
@@1:	mov	ah, al	;@0A89A
	mov	al, 5	;@0A89C
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A89E
	ret	;@0A8A2
@@2:	push	ax	;@0A8A3
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A8A4
	jb	@@3	;@0A8A8
	call	DEF_READ	;@0A8AA
@@3:	lodsb	;@0A8AD
	xor	ah, ah	;@0A8AE
	mov	di, ax	;@0A8B0
	dec	si	;@0A8B2
	pop	ax	;@0A8B3
	cmp	byte ptr cs:DEF_CHAR_CLASSES[di], 0Ah	;@0A8B4
	jne	@@1	;@0A8BA
	jmp	DEF_CLASS_WORD	;@0A8BC
; DEF_CLASS_COMMENT: ';' to the end of the line, skipped.
DEF_CLASS_COMMENT:	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A8BF
	jb	@@1	;@0A8C3
	call	DEF_READ	;@0A8C5
@@1:	lodsb	;@0A8C8
	cmp	al, 0Ah	;@0A8C9
	je	DEF_CLASS_NEWLINE	;@0A8CB
	cmp	al, 1Ah	;@0A8CD
	je	DEF_CLASS_NEWLINE	;@0A8CF
	jmp	DEF_CLASS_COMMENT	;@0A8D1
; DEF_CLASS_NUMBER: a number (decimal, or hex after 0x): token 4, value in BX; over 16 bits is a
; syntax error. After a leading 0 the next digit is counted twice ("012" is 112), as the
; original does.
DEF_CLASS_NUMBER:	xor	bx, bx	;@0A8D3
	cmp	al, 30h	;@0A8D5
	jne	@@2	;@0A8D7
	push	bx	;@0A8D9
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A8DA
	jb	@@1	;@0A8DE
	call	DEF_READ	;@0A8E0
@@1:	lodsb	;@0A8E3
	pop	bx	;@0A8E4
	cmp	al, 78h	;@0A8E5
	je	@@7	;@0A8E7
	cmp	al, 58h	;@0A8E9
	je	@@7	;@0A8EB
	xor	ah, ah	;@0A8ED
	mov	di, ax	;@0A8EF
	cmp	byte ptr cs:DEF_CHAR_CLASSES[di], 8	;@0A8F1
	jne	@@5	;@0A8F7
	dec	si	;@0A8F9
@@2:	xor	bx, bx	;@0A8FA
@@3:	and	ax, 0Fh	;@0A8FC
	xchg	ax, bx	;@0A8FF
	mul	word ptr cs:WORD_10	;@0A900
	jb	@@6	;@0A905
	add	bx, ax	;@0A907
	jb	@@6	;@0A909
	push	bx	;@0A90B
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A90C
	jb	@@4	;@0A910
	call	DEF_READ	;@0A912
@@4:	lodsb	;@0A915
	pop	bx	;@0A916
	xor	ah, ah	;@0A917
	mov	di, ax	;@0A919
	cmp	byte ptr cs:DEF_CHAR_CLASSES[di], 8	;@0A91B
	je	@@3	;@0A921
@@5:	dec	si	;@0A923
	mov	al, 4	;@0A924
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A926
	ret	;@0A92A
@@6:	jmp	DEF_SYNTAX_ERROR	;@0A92B
@@7:	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A92E
	jb	@@8	;@0A932
	call	DEF_READ	;@0A934
@@8:	lodsb	;@0A937
	call	HEX_VALUE	;@0A938
	jb	GOTO_DEF_SYNTAX_ERROR	;@0A93B
	xor	bx, bx	;@0A93D
@@9:	xchg	ax, bx	;@0A93F
	mul	word ptr cs:WORD_16	;@0A940
	jb	GOTO_DEF_SYNTAX_ERROR	;@0A945
	add	bx, ax	;@0A947
	jb	GOTO_DEF_SYNTAX_ERROR	;@0A949
	push	bx	;@0A94B
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A94C
	jb	@@10	;@0A950
	call	DEF_READ	;@0A952
@@10:	lodsb	;@0A955
	pop	bx	;@0A956
	call	HEX_VALUE	;@0A957
	jae	@@9	;@0A95A
	dec	si	;@0A95C
	mov	al, 4	;@0A95D
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A95F
	ret	;@0A963
; GOTO_DEF_SYNTAX_ERROR: DEF_SYNTAX_ERROR, for a jump from further away.
GOTO_DEF_SYNTAX_ERROR:	jmp	DEF_SYNTAX_ERROR	;@0A964
; DEF_CLASS_WORD: a word, gathered at 3E7Bh: token 2.
DEF_CLASS_WORD:	mov	di, DEF_TOKEN_TEXT+1	;@0A967
@@1:	cmp	di, DEF_TOKEN_TEXT+80h	;@0A96A
	jae	GOTO_DEF_SYNTAX_ERROR	;@0A96E
	stosb	;@0A970
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A971
	jb	@@2	;@0A975
	call	DEF_READ	;@0A977
@@2:	lodsb	;@0A97A
	xor	ah, ah	;@0A97B
	mov	bx, ax	;@0A97D
	cmp	byte ptr cs:DEF_CHAR_CLASSES[bx], 0Ah	;@0A97F
	je	@@1	;@0A985
	cmp	byte ptr cs:DEF_CHAR_CLASSES[bx], 8	;@0A987
	je	@@1	;@0A98D
	cmp	al, 40h	;@0A98F
	je	@@1	;@0A991
	mov	bx, DEF_TOKEN_TEXT	;@0A993
	sub	di, bx	;@0A996
	dec	di	;@0A998
	mov	ax, di	;@0A999
	mov	byte ptr [bx], al	;@0A99B
	dec	si	;@0A99D
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A99E
	mov	al, 2	;@0A9A2
	ret	;@0A9A4
; DEF_CLASS_QUOTED: a quoted string, gathered at 3E7Bh: token 3.
DEF_CLASS_QUOTED:	mov	di, DEF_TOKEN_TEXT+1	;@0A9A5
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A9A8
	jb	@@1	;@0A9AC
	call	DEF_READ	;@0A9AE
@@1:	lodsb	;@0A9B1
	jmp	short @@4	;@0A9B2
@@2:	cmp	di, DEF_TOKEN_TEXT+80h	;@0A9B4
	jae	@@5	;@0A9B8
	stosb	;@0A9BA
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A9BB
	jb	@@3	;@0A9BF
	call	DEF_READ	;@0A9C1
@@3:	lodsb	;@0A9C4
@@4:	cmp	al, 27h	;@0A9C5
	je	@@6	;@0A9C7
	cmp	al, 22h	;@0A9C9
	je	@@6	;@0A9CB
	xor	ah, ah	;@0A9CD
	mov	bx, ax	;@0A9CF
	cmp	byte ptr cs:DEF_CHAR_CLASSES[bx], 4	;@0A9D1
	je	@@5	;@0A9D7
	cmp	byte ptr cs:DEF_CHAR_CLASSES[bx], 6	;@0A9D9
	jne	@@2	;@0A9DF
@@5:	jmp	DEF_SYNTAX_ERROR	;@0A9E1
@@6:	inc	si	;@0A9E4
	mov	bx, DEF_TOKEN_TEXT	;@0A9E5
	sub	di, bx	;@0A9E8
	dec	di	;@0A9EA
	mov	ax, di	;@0A9EB
	mov	byte ptr [bx], al	;@0A9ED
	dec	si	;@0A9EF
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A9F0
	mov	al, 3	;@0A9F4
	ret	;@0A9F6
DEF_KEYWORDS	label	byte
	dw	offset DEF_KEYWORD_NAMES	;@0A9F7
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+6
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0Bh
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+10h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+1Ch
	db	7, 0, 0, 1, 0, 1
	dw	offset DEF_KEYWORD_NAMES+28h
	db	8, 0, 1, 0, 3, 0
	dw	offset DEF_KEYWORD_NAMES+2Dh
	db	5, 0, 4, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+39h
	db	5, 0, 4, 0, 4, 0
	dw	offset DEF_KEYWORD_NAMES+45h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+4Dh
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+55h
	db	7, 0, 80h, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+5Bh
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+64h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+6Ch
	db	4, 0, 8, 0, 8, 0
	dw	offset DEF_KEYWORD_NAMES+71h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+79h
	db	7, 0, 1, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+84h
	db	7, 0, 80h, 0, 80h, 0
	dw	offset DEF_KEYWORD_NAMES+8Ch
	db	7, 0, 80h, 0, 80h, 0
	dw	offset DEF_KEYWORD_NAMES+95h
	db	2, 0, 30h, 0, 30h, 0
	dw	offset DEF_KEYWORD_NAMES+9Eh
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0A3h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0AAh
	db	7, 0, 0, 1, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0B9h
	db	2, 0, 30h, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0BEh
	db	7, 0, 2, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0C8h
	db	8, 0, 1, 0, 1, 0
	dw	offset DEF_KEYWORD_NAMES+0CCh
	db	7, 0, 1, 0, 1, 0
	dw	offset DEF_KEYWORD_NAMES+0D4h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0DDh
	db	6, 0, 40h, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0E6h
	db	6, 0, 40h, 0, 40h, 0
	dw	offset DEF_KEYWORD_NAMES+0F0h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+0F9h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+106h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+10Fh
	db	7, 0, 2, 0, 2, 0
	dw	offset DEF_KEYWORD_NAMES+116h
	db	2, 0, 30h, 0, 10h, 0
	dw	offset DEF_KEYWORD_NAMES+11Dh
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+127h
	db	0, 0, 0, 0, 0, 0
	dw	offset DEF_KEYWORD_NAMES+12Ch
	db	8, 0, 1, 0, 2, 0
DEF_KEYWORD_NAMES	label	byte	; the counted keyword names the table points at
	db	5, 'CLASS', 4, 'CODE', 4, 'DATA', 0Bh, 'DESCRIPTION'
	db	0Bh, 'DISCARDABLE', 4, 'DOS4', 0Bh, 'EXECUTEONLY', 0Bh, 'EXECUTEREAD'
	db	7, 'EXETYPE', 7, 'EXPORTS', 5, 'FIXED', 8, 'HEAPSIZE', 7, 'IMPORTS'
	db	4, 'IOPL', 7, 'LIBRARY', 0Ah, 'LOADONCALL', 7, 'MOVABLE', 8, 'MOVEABLE'
	db	8, 'MULTIPLE', 4, 'NAME', 6, 'NODATA', 0Eh, 'NONDISCARDABLE', 4
	db	'NONE', 9, 'NONSHARED', 3, 'OS2', 7, 'PRELOAD', 8, 'PROTMODE'
	db	8, 'READONLY', 9, 'READWRITE', 8, 'REALMODE', 0Ch, 'RESIDENTNAME'
	db	8, 'SEGMENTS', 6, 'SHARED', 6, 'SINGLE', 9, 'STACKSIZE', 4, 'STUB'
	db	7, 'WINDOWS'
; FIND_DEF_KEYWORD: look the counted word at BX up in the .DEF keyword table (25h entries of
; 8 bytes at 0A9F7h), ignoring case. Found: carry clear, AX = 6 + its index (the token),
; BX = the entry + 2 (KW_* fields). Not found: carry set, AX and BX unchanged.
FIND_DEF_KEYWORD:	push	ax	;@0AC53
	mov	dx, bx	;@0AC54
	mov	al, byte ptr [bx]	;@0AC56
	xor	ah, ah	;@0AC58
	push	cs	;@0AC5A
	pop	es	;@0AC5B
	mov	bx, offset DEF_KEYWORDS	;@0AC5C
	mov	cx, 25h	;@0AC5F
@@1:	mov	di, word ptr es:[bx]	;@0AC62
	cmp	al, byte ptr es:[di]	;@0AC65
	je	@@4	;@0AC68
@@2:	add	bx, 8	;@0AC6A
	loop	@@1	;@0AC6D
	mov	bx, dx	;@0AC6F
	pop	ax	;@0AC71
	push	ds	;@0AC72
	pop	es	;@0AC73
	stc	;@0AC74
	ret	;@0AC75
@@3:	mov	si, dx	;@0AC76
	call	COPY_COUNTED_3EFA	;@0AC78
	inc	si	;@0AC7B
	pop	di	;@0AC7C
	push	cx	;@0AC7D
	mov	cx, ax	;@0AC7E
	repe cmpsb	;@0AC80
	pop	cx	;@0AC82
	jne	@@2	;@0AC83
	jmp	short @@5	;@0AC85
@@4:	inc	di	;@0AC87
	push	di	;@0AC88
	push	cx	;@0AC89
	mov	si, dx	;@0AC8A
	inc	si	;@0AC8C
	mov	cx, ax	;@0AC8D
	repe cmpsb	;@0AC8F
	pop	cx	;@0AC91
	jne	@@3	;@0AC92
	add	sp, 2	;@0AC94
@@5:	add	sp, 2	;@0AC97
	lea	ax, [bx+2]	;@0AC9A
	sub	bx, offset DEF_KEYWORDS	;@0AC9D
	shr	bx, 1	;@0ACA1
	shr	bx, 1	;@0ACA3
	shr	bx, 1	;@0ACA5
	add	bx, 6	;@0ACA7
	xchg	ax, bx	;@0ACAA
	push	ds	;@0ACAB
	pop	es	;@0ACAC
	clc	;@0ACAD
	ret	;@0ACAE
; CLEAR_DEF_HASH: clear the .DEF reader's hash table (100h words at 347Ah).
CLEAR_DEF_HASH:	mov	di, DEF_HASH_TABLE	;@0ACAF
	mov	cx, 100h	;@0ACB2
	xor	ax, ax	;@0ACB5
	rep stosw	;@0ACB7
	ret	;@0ACB9
; DEF_BUFFER_RESET: empty the .DEF file's buffer (7686h, 7688h at BX) and start at line 1
; (76B3h).
DEF_BUFFER_RESET:	mov	word ptr ds:[DEF_BUFFER_POS], bx	;@0ACBA
	mov	word ptr ds:[DEF_BUFFER_END], bx	;@0ACBE
	mov	word ptr ds:[DEF_LINE_NUMBER], 1	;@0ACC2
	ret	;@0ACC8
; DEF_ADD_NAME: a copy of the name at BX (CX bytes) in the .DEF names' pool (7668h), with a
; zero link word in front; returns it in BX.
DEF_ADD_NAME:	mov	dx, cx	;@0ACC9
	add	dx, 3	;@0ACCB
	mov	di, dx	;@0ACCE
	push	di	;@0ACD0
	mov	di, DEF_NAME_POOL_SEG-4	;@0ACD1
	call	POOL_ALLOC	;@0ACD4
	jae	@@1	;@0ACD7
	call	TABLE_OVERFLOW	;@0ACD9
@@1:	xor	ax, ax	;@0ACDC
	stosw	;@0ACDE
	mov	si, bx	;@0ACDF
	mov	bx, di	;@0ACE1
	mov	al, cl	;@0ACE3
	stosb	;@0ACE5
	shr	cx, 1	;@0ACE6
	rep movsw	;@0ACE8
	rcl	cx, 1	;@0ACEA
	rep movsb	;@0ACEC
	push	ds	;@0ACEE
	pop	es	;@0ACEF
	ret	;@0ACF0
; DEF_FIND_OR_ADD_NAME: look up the counted name at BX in the .DEF name table (hash buckets,
; 100h words at 347Ah, chained by the link word in front of each name) and add it
; (DEF_ADD_NAME) when it is not there; returns BX = its name entry in DEF_NAME_POOL_SEG (formerly DEF_NAME_HASH).
DEF_FIND_OR_ADD_NAME:	mov	al, byte ptr [bx]	;@0ACF1
	xor	ah, ah	;@0ACF3
	inc	bx	;@0ACF5
	push	ax	;@0ACF6
	mov	cx, ax	;@0ACF7
	mov	si, bx	;@0ACF9
	xor	dx, dx	;@0ACFB
	jcxz	@@2	;@0ACFD
@@1:	lodsb	;@0ACFF
	xor	dl, al	;@0AD00
	add	dx, cx	;@0AD02
	rol	dx, 1	;@0AD04
	rol	dx, 1	;@0AD06
	rol	dx, 1	;@0AD08
	loop	@@1	;@0AD0A
@@2:	pop	cx	;@0AD0C
	and	dx, 1FEh	;@0AD0D
	mov	si, dx	;@0AD11
	add	si, DEF_HASH_TABLE	;@0AD13
	mov	dx, word ptr [si]	;@0AD17
	and	dx, dx	;@0AD19
	jne	@@3	;@0AD1B
	push	si	;@0AD1D
	call	DEF_ADD_NAME	;@0AD1E
	pop	si	;@0AD21
	mov	word ptr [si], bx	;@0AD22
	ret	;@0AD24
@@3:	xchg	bx, dx	;@0AD25
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0AD27
@@4:	cmp	cl, byte ptr es:[bx]	;@0AD2B
	je	@@6	;@0AD2E
	mov	ax, word ptr es:[bx-2]	;@0AD30
@@5:	and	ax, ax	;@0AD34
	je	@@7	;@0AD36
	mov	bx, ax	;@0AD38
	jmp	@@4	;@0AD3A
@@6:	lea	di, [bx+1]	;@0AD3C
	mov	si, dx	;@0AD3F
	mov	ax, cx	;@0AD41
	repe cmpsb	;@0AD43
	mov	cx, ax	;@0AD45
	mov	ax, word ptr es:[bx-2]	;@0AD47
	jne	@@5	;@0AD4B
	push	ds	;@0AD4D
	pop	es	;@0AD4E
	ret	;@0AD4F
@@7:	push	es	;@0AD50
	push	bx	;@0AD51
	mov	bx, dx	;@0AD52
	call	DEF_ADD_NAME	;@0AD54
	pop	si	;@0AD57
	pop	es	;@0AD58
	mov	word ptr es:[si-2], bx	;@0AD59
	push	ds	;@0AD5D
	pop	es	;@0AD5E
	ret	;@0AD5F
; DEF_LIBRARY: the LIBRARY statement (makes a DLL).
DEF_LIBRARY:	cmp	byte ptr ds:[DEF_MODULE_KIND], 0	;@0AD60
	jne	GOTO_DEF_SYNTAX_ERROR2	;@0AD65
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 2	;@0AD67
	je	DEF_MODULE_NAME	;@0AD6C
	mov	byte ptr ds:[DEF_MODULE_KIND], 1	;@0AD6E
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 0	;@0AD73
	jne	DEF_MODULE_NAME	;@0AD78
	mov	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0AD7A
	push	ax	;@0AD7F
	push	bx	;@0AD80
	mov	ax, 6C64h	;@0AD81
	mov	bl, 6Ch	;@0AD84
	call	SET_OUTPUT_EXTENSION	;@0AD86
	pop	bx	;@0AD89
	pop	ax	;@0AD8A
	jmp	short DEF_MODULE_NAME	;@0AD8B
; DEF_NAME, DEF_LIBRARY: the NAME and LIBRARY statements (the program's kind, 768Ah; LIBRARY
; also makes the output a .DLL when no output kind was given), then an optional module name,
; and the line must end. One that disagrees with the output kind already chosen (NAME for a
; DLL, LIBRARY for an EXE) gives only the module name; after one that set the kind, another
; is a syntax error. The handlers of DEF_SECTIONS are keyed by token: a keyword's number plus 6.
DEF_NAME:	cmp	byte ptr ds:[DEF_MODULE_KIND], 0	;@0AD8D
	jne	GOTO_DEF_SYNTAX_ERROR2	;@0AD92
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0AD94
	je	DEF_MODULE_NAME	;@0AD99
	mov	byte ptr ds:[DEF_MODULE_KIND], 2	;@0AD9B
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 0	;@0ADA0
	je	DEF_MODULE_NAME	;@0ADA5
	mov	byte ptr ds:[OUTPUT_FILE_KIND], 2	;@0ADA7
; DEF_MODULE_NAME: the module name after NAME or LIBRARY, if any.
DEF_MODULE_NAME:	call	DEF_TOKEN	;@0ADAC
	cmp	al, 2	;@0ADAF
	jne	DEF_END_STATEMENT_AL	;@0ADB1
	mov	word ptr ds:[DEF_NAME_ENTRY], bx	;@0ADB3
; DEF_END_STATEMENT: the token after a statement must end the line (or the file).
DEF_END_STATEMENT:	call	DEF_TOKEN	;@0ADB7
; DEF_END_STATEMENT_AL: as DEF_END_STATEMENT, with the token already in AL.
DEF_END_STATEMENT_AL:	cmp	al, 0	;@0ADBA
	je	@@1	;@0ADBC
	cmp	al, 1	;@0ADBE
	jne	GOTO_DEF_SYNTAX_ERROR2	;@0ADC0
	jmp	DEF_NEXT_SECTION	;@0ADC2
@@1:	jmp	DEF_DISPATCH	;@0ADC5
; GOTO_DEF_SYNTAX_ERROR2: DEF_SYNTAX_ERROR, for a short jump from nearby.
GOTO_DEF_SYNTAX_ERROR2:	jmp	DEF_SYNTAX_ERROR	;@0ADC8
; DEF_DESCRIPTION: the DESCRIPTION statement: a quoted string (769Ch).
DEF_DESCRIPTION:	call	DEF_TOKEN	;@0ADCB
	cmp	al, 3	;@0ADCE
	jne	GOTO_DEF_SYNTAX_ERROR2	;@0ADD0
	mov	word ptr ds:[DESCRIPTION_ENTRY], bx	;@0ADD2
	jmp	DEF_END_STATEMENT	;@0ADD6
; DEF_EXETYPE: the EXETYPE statement: a keyword with the flag 8 (OS2, WINDOWS, DOS4).
DEF_EXETYPE:	call	DEF_TOKEN	;@0ADD8
	cmp	al, 6	;@0ADDB
	jb	GOTO_DEF_SYNTAX_ERROR2	;@0ADDD
	test	byte ptr cs:[bx], 8	;@0ADDF
	je	GOTO_DEF_SYNTAX_ERROR2	;@0ADE3
	mov	ax, word ptr cs:[bx+KW_VALUE]	;@0ADE5
	mov	byte ptr [bp+RDF_EXETYPE], al	;@0ADE9
	jmp	DEF_END_STATEMENT	;@0ADEC
; DEF_STUB: the STUB statement: the stub's file name (769Ah).
DEF_STUB:	call	DEF_TOKEN	;@0ADEE
	cmp	al, 2	;@0ADF1
	je	@@1	;@0ADF3
	cmp	al, 3	;@0ADF5
	jne	GOTO_DEF_SYNTAX_ERROR2	;@0ADF7
@@1:	mov	word ptr ds:[STUB_FILE_NAME], bx	;@0ADF9
	jmp	DEF_END_STATEMENT	;@0ADFD
; DEF_PROTMODE, DEF_REALMODE: the PROTMODE and REALMODE statements (768Bh).
DEF_PROTMODE:	mov	byte ptr ds:[PROTMODE_FLAG], 1	;@0ADFF
	jmp	DEF_END_STATEMENT	;@0AE04
; DEF_REALMODE: the REALMODE statement.
DEF_REALMODE:	mov	byte ptr ds:[PROTMODE_FLAG], 0	;@0AE06
	jmp	DEF_END_STATEMENT	;@0AE0B
; DEF_ERROR_10: leave the .DEF reader with error 10h.
DEF_ERROR_10:	mov	ax, 10h	;@0AE0D
	jmp	DEF_ERROR_EXIT	;@0AE10
; DEF_CODE, DEF_DATA: the CODE and DATA statements: the default attributes of code (768Eh,
; 7690h) or data (7692h, 7694h) segments, from the keywords that follow.
DEF_CODE:	mov	cl, 1	;@0AE13
	mov	di, CODE_ATTRIBUTES	;@0AE15
	mov	si, DATA_ATTRIBUTES-2	;@0AE18
	jmp	short DEF_SEGMENT_ATTRIBUTES	;@0AE1B
; DEF_DATA: the DATA statement (attributes to 7692h, given mask 7694h).
DEF_DATA:	mov	cl, 2	;@0AE1D
	mov	di, DATA_ATTRIBUTES	;@0AE1F
	mov	si, DATA_ATTRIBUTES_GIVEN	;@0AE22
; DEF_SEGMENT_ATTRIBUTES: (CODE, DATA) read the attribute keywords into [DI], noting the groups given in [SI].
DEF_SEGMENT_ATTRIBUTES:	xor	dx, dx	;@0AE25
	mov	word ptr [bp+RDF_KEYWORD_COUNT], dx	;@0AE27
@@1:	push	di	;@0AE2A
	push	cx	;@0AE2B
	push	dx	;@0AE2C
	push	si	;@0AE2D
	call	DEF_TOKEN	;@0AE2E
	pop	si	;@0AE31
	pop	dx	;@0AE32
	pop	cx	;@0AE33
	pop	di	;@0AE34
	cmp	al, 0	;@0AE35
	je	@@2	;@0AE37
	cmp	al, 1	;@0AE39
	je	@@2	;@0AE3B
	cmp	al, 6	;@0AE3D
	jb	GOTO_DEF_SYNTAX_ERROR2	;@0AE3F
	test	byte ptr cs:[bx], cl	;@0AE41
	je	GOTO_DEF_SYNTAX_ERROR2	;@0AE44
	mov	ax, word ptr cs:[bx+KW_GROUP]	;@0AE46
	test	word ptr [si], ax	;@0AE4A
	jne	DEF_ERROR_10	;@0AE4C
	or	word ptr [si], ax	;@0AE4E
	not	ax	;@0AE50
	and	dx, ax	;@0AE52
	or	dx, word ptr cs:[bx+KW_VALUE]	;@0AE54
	inc	word ptr [bp+RDF_KEYWORD_COUNT]	;@0AE58
	jmp	@@1	;@0AE5B
@@2:	cmp	word ptr [bp+RDF_KEYWORD_COUNT], 0	;@0AE5D
	jne	@@3	;@0AE61
	jmp	GOTO_DEF_SYNTAX_ERROR2	;@0AE63
@@3:	mov	word ptr [di], dx	;@0AE66
	jmp	DEF_NEXT_SECTION	;@0AE68
; DEF_HEAPSIZE, DEF_STACKSIZE: the HEAPSIZE (7696h) and STACKSIZE (7698h) statements: a
; number.
DEF_HEAPSIZE:	mov	di, DEF_HEAP_SIZE	;@0AE6B
	jmp	short DEF_SIZE_VALUE	;@0AE6E
; DEF_STACKSIZE: the STACKSIZE statement.
DEF_STACKSIZE:	mov	di, DEF_STACK_SIZE	;@0AE70
; DEF_SIZE_VALUE: (HEAPSIZE, STACKSIZE) a number into [DI].
DEF_SIZE_VALUE:	push	di	;@0AE73
	call	DEF_TOKEN	;@0AE74
	pop	di	;@0AE77
	cmp	al, 4	;@0AE78
	jne	GOTO_DEF_SYNTAX_ERROR3	;@0AE7A
	mov	word ptr [di], bx	;@0AE7C
	jmp	DEF_END_STATEMENT	;@0AE7E
; GOTO_DEF_DISPATCH: DEF_DISPATCH, for a short jump from nearby.
GOTO_DEF_DISPATCH:	jmp	DEF_DISPATCH	;@0AE81
; DEF_SEGMENTS: the SEGMENTS statement: one line per segment, a name and its attributes, until
; a keyword starts the next statement.
DEF_SEGMENTS:	call	DEF_TOKEN	;@0AE84
	cmp	al, 0	;@0AE87
	je	GOTO_DEF_DISPATCH	;@0AE89
	cmp	al, 1	;@0AE8B
	je	DEF_SEGMENTS	;@0AE8D
	cmp	al, 6	;@0AE8F
	jae	GOTO_DEF_DISPATCH	;@0AE91
	cmp	al, 2	;@0AE93
	je	@@1	;@0AE95
	cmp	al, 3	;@0AE97
	jne	GOTO_DEF_SYNTAX_ERROR3	;@0AE99
@@1:	mov	di, 0Ch	;@0AE9B
	push	di	;@0AE9E
	mov	di, DEF_RECORD_POOL_SEG-4	;@0AE9F
	call	POOL_ALLOC	;@0AEA2
	jae	@@2	;@0AEA5
	call	TABLE_OVERFLOW	;@0AEA7
@@2:	push	di	;@0AEAA
	mov	cx, 6	;@0AEAB
	xor	ax, ax	;@0AEAE
	rep stosw	;@0AEB0
	pop	di	;@0AEB2
	mov	si, word ptr ds:[DEF_SEGMENT_LIST_TAIL]	;@0AEB3
	and	si, si	;@0AEB7
	jne	DEF_SEGMENT_LINK	;@0AEB9
	mov	word ptr ds:[DEF_SEGMENT_LIST], di	;@0AEBB
	jmp	short DEF_SEGMENT_FIRST	;@0AEBF
; GOTO_DEF_SYNTAX_ERROR3: DEF_SYNTAX_ERROR, for a short jump from nearby.
GOTO_DEF_SYNTAX_ERROR3:	jmp	DEF_SYNTAX_ERROR	;@0AEC1
; DEF_SEGMENT_LINK: link the new SEGMENTS entry DI in the list, and read its class and attributes.
DEF_SEGMENT_LINK:	mov	word ptr es:[si], di	;@0AEC4
; DEF_SEGMENT_FIRST: (every SEGMENTS entry: DEF_SEGMENT_LINK falls through here; the first jumps here)
; the entry DI becomes the tail; store its name, the optional CLASS 'name', an optional number, and the
; attribute keywords as DSEG_ATTR_MASK/DSEG_ATTR_VALUE (two keywords of one group are error 10h; a
; keyword not allowed in SEGMENTS is a syntax error).
DEF_SEGMENT_FIRST:	mov	word ptr ds:[DEF_SEGMENT_LIST_TAIL], di	;@0AEC7
	mov	word ptr es:[di+DSEG_NAME], bx	;@0AECB
	call	DEF_TOKEN	;@0AECF
	cmp	al, 6	;@0AED2
	jne	@@1	;@0AED4
	call	DEF_TOKEN	;@0AED6
	cmp	al, 3	;@0AED9
	jne	GOTO_DEF_SYNTAX_ERROR3	;@0AEDB
	mov	word ptr es:[di+DSEG_CLASS], bx	;@0AEDD
	call	DEF_TOKEN	;@0AEE1
@@1:	cmp	al, 4	;@0AEE4
	jne	@@2	;@0AEE6
	mov	word ptr es:[di+DSEG_NUMBER], bx	;@0AEE8
	call	DEF_TOKEN	;@0AEEC
@@2:	xor	cx, cx	;@0AEEF
	xor	dx, dx	;@0AEF1
@@3:	cmp	al, 0	;@0AEF3
	je	@@5	;@0AEF5
	cmp	al, 1	;@0AEF7
	je	@@5	;@0AEF9
	cmp	al, 6	;@0AEFB
	jb	GOTO_DEF_SYNTAX_ERROR3	;@0AEFD
	test	byte ptr cs:[bx], 4	;@0AEFF
	je	GOTO_DEF_SYNTAX_ERROR3	;@0AF03
	mov	ax, word ptr cs:[bx+KW_GROUP]	;@0AF05
	test	cx, ax	;@0AF09
	je	@@4	;@0AF0B
	jmp	DEF_ERROR_10	;@0AF0D
@@4:	or	cx, ax	;@0AF10
	not	ax	;@0AF12
	and	dx, ax	;@0AF14
	or	dx, word ptr cs:[bx+KW_VALUE]	;@0AF16
	push	cx	;@0AF1A
	push	dx	;@0AF1B
	call	DEF_TOKEN	;@0AF1C
	pop	dx	;@0AF1F
	pop	cx	;@0AF20
	jmp	@@3	;@0AF21
@@5:	mov	word ptr es:[di+DSEG_ATTR_MASK], cx	;@0AF23
	mov	word ptr es:[di+DSEG_ATTR_VALUE], dx	;@0AF27
	jmp	DEF_SEGMENTS	;@0AF2B
; GOTO_DEF_DISPATCH2: DEF_DISPATCH, for a short jump from nearby.
GOTO_DEF_DISPATCH2:	jmp	DEF_DISPATCH	;@0AF2E
; GOTO_DEF_SYNTAX_ERROR4: DEF_SYNTAX_ERROR, for a short jump from nearby.
GOTO_DEF_SYNTAX_ERROR4:	jmp	DEF_SYNTAX_ERROR	;@0AF31
; DEF_EXPORTS: the EXPORTS statement: one line per export, until a keyword starts the next
; statement.
DEF_EXPORTS:	call	DEF_TOKEN	;@0AF34
@@1:	cmp	al, 0	;@0AF37
	je	GOTO_DEF_DISPATCH2	;@0AF39
	cmp	al, 1	;@0AF3B
	je	DEF_EXPORTS	;@0AF3D
	cmp	al, 6	;@0AF3F
	jae	GOTO_DEF_DISPATCH2	;@0AF41
	cmp	al, 2	;@0AF43
	jne	GOTO_DEF_SYNTAX_ERROR4	;@0AF45
	mov	cx, 0Ah	;@0AF47
	xor	ax, ax	;@0AF4A
	push	ds	;@0AF4C
	pop	es	;@0AF4D
	push	di	;@0AF4E
	mov	di, NEW_EXPORT_NAME-2	;@0AF4F
	rep stosb	;@0AF52
	pop	di	;@0AF54
	mov	word ptr ds:[NEW_EXPORT_NAME], bx	;@0AF55
	call	DEF_TOKEN	;@0AF59
	cmp	al, 5	;@0AF5C
	jne	@@2	;@0AF5E
	cmp	ah, 3Dh	;@0AF60
	jne	@@3	;@0AF63
	call	DEF_TOKEN	;@0AF65
	cmp	al, 2	;@0AF68
	jne	GOTO_DEF_SYNTAX_ERROR4	;@0AF6A
	mov	word ptr ds:[NEW_EXPORT_INTERNAL], bx	;@0AF6C
	call	DEF_TOKEN	;@0AF70
@@2:	cmp	al, 5	;@0AF73
	jne	@@4	;@0AF75
@@3:	cmp	ah, 40h	;@0AF77
	jne	GOTO_DEF_SYNTAX_ERROR4	;@0AF7A
	call	DEF_TOKEN	;@0AF7C
	cmp	al, 4	;@0AF7F
	jne	GOTO_DEF_SYNTAX_ERROR4	;@0AF81
	inc	word ptr [bp+RDF_ORDINAL_COUNT]	;@0AF83
	mov	word ptr ds:[NEW_EXPORT_ORDINAL], bx	;@0AF86
	or	byte ptr ds:[NEW_EXPORT_FLAGS], 8	;@0AF8A
	call	DEF_TOKEN	;@0AF8F
@@4:	cmp	al, 24h	;@0AF92
	jne	@@5	;@0AF94
	or	byte ptr ds:[NEW_EXPORT_FLAGS], 1	;@0AF96
	call	DEF_TOKEN	;@0AF9B
@@5:	cmp	al, 1Ah	;@0AF9E
	jne	@@6	;@0AFA0
	or	byte ptr ds:[NEW_EXPORT_FLAGS], 2	;@0AFA2
	call	DEF_TOKEN	;@0AFA7
@@6:	cmp	al, 4	;@0AFAA
	jne	@@7	;@0AFAC
	cmp	bx, 100h	;@0AFAE
	ja	@@14	;@0AFB2
	mov	byte ptr ds:[NEW_EXPORT_PARAM_WORDS], bl	;@0AFB4
	or	byte ptr ds:[NEW_EXPORT_FLAGS], 4	;@0AFB8
	call	DEF_TOKEN	;@0AFBD
@@7:	push	ax	;@0AFC0
	cmp	word ptr ds:[NEW_EXPORT_INTERNAL], 0	;@0AFC1
	jne	@@8	;@0AFC6
	mov	ax, word ptr ds:[NEW_EXPORT_NAME]	;@0AFC8
	mov	word ptr ds:[NEW_EXPORT_INTERNAL], ax	;@0AFCB
@@8:	call	FIND_DUPLICATE_EXPORT	;@0AFCE
	or	ax, ax	;@0AFD1
	jne	@@13	;@0AFD3
	inc	word ptr [bp+RDF_EXPORT_COUNT]	;@0AFD5
	push	cx	;@0AFD8
	push	si	;@0AFD9
	mov	di, 0Ah	;@0AFDA
	push	di	;@0AFDD
	mov	di, DEF_RECORD_POOL_SEG-4	;@0AFDE
	call	POOL_ALLOC	;@0AFE1
	jae	@@9	;@0AFE4
	call	TABLE_OVERFLOW	;@0AFE6
@@9:	push	di	;@0AFE9
	mov	cx, 5	;@0AFEA
	mov	si, NEW_EXPORT_NAME-2	;@0AFED
	rep movsw	;@0AFF0
	pop	di	;@0AFF2
	mov	si, word ptr ds:[EXPORT_LIST_TAIL]	;@0AFF3
	and	si, si	;@0AFF7
	jne	@@10	;@0AFF9
	mov	word ptr ds:[EXPORT_LIST], di	;@0AFFB
	jmp	short @@11	;@0AFFF
@@10:	mov	word ptr es:[si], di	;@0B001
@@11:	mov	word ptr ds:[EXPORT_LIST_TAIL], di	;@0B004
	pop	si	;@0B008
	pop	cx	;@0B009
@@12:	pop	ax	;@0B00A
	jmp	@@1	;@0B00B
@@13:	call	DEF_WARNING	;@0B00E
	jmp	@@12	;@0B011
@@14:	jmp	DEF_SYNTAX_ERROR	;@0B013
; GOTO_DEF_DISPATCH3: DEF_DISPATCH, for a short jump from nearby.
GOTO_DEF_DISPATCH3:	jmp	DEF_DISPATCH	;@0B016
; DEF_IMPORTS: the IMPORTS statement: one line per import, until a keyword starts the next
; statement.
DEF_IMPORTS:	call	DEF_TOKEN	;@0B019
	cmp	al, 0	;@0B01C
	je	GOTO_DEF_DISPATCH3	;@0B01E
	cmp	al, 1	;@0B020
	je	DEF_IMPORTS	;@0B022
	cmp	al, 6	;@0B024
	jae	GOTO_DEF_DISPATCH3	;@0B026
	cmp	al, 2	;@0B028
	je	@@1	;@0B02A
	jmp	@@7	;@0B02C
@@1:	mov	cx, 0Ah	;@0B02F
	xor	ax, ax	;@0B032
	push	ds	;@0B034
	pop	es	;@0B035
	push	di	;@0B036
	mov	di, NEW_EXPORT_PARAM_WORDS+1	;@0B037
	rep stosb	;@0B03A
	pop	di	;@0B03C
	push	bx	;@0B03D
	call	DEF_TOKEN	;@0B03E
	pop	dx	;@0B041
	cmp	al, 5	;@0B042
	jne	@@2	;@0B044
	cmp	ah, 3Dh	;@0B046
	jne	@@2	;@0B049
	mov	word ptr ds:[IMPORT_INTERNAL_NAME], dx	;@0B04B
	call	DEF_TOKEN	;@0B04F
	cmp	al, 2	;@0B052
	jne	@@7	;@0B054
	push	bx	;@0B056
	call	DEF_TOKEN	;@0B057
	pop	dx	;@0B05A
@@2:	mov	word ptr ds:[DEF_IMPORT_MODULE], dx	;@0B05B
	cmp	al, 5	;@0B05F
	jne	@@7	;@0B061
	cmp	ah, 2Eh	;@0B063
	jne	@@7	;@0B066
	call	DEF_TOKEN	;@0B068
	cmp	al, 4	;@0B06B
	je	@@3	;@0B06D
	cmp	al, 2	;@0B06F
	jne	@@7	;@0B071
	mov	word ptr ds:[DEF_IMPORT_ENTRY], bx	;@0B073
	jmp	short @@4	;@0B077
@@3:	cmp	word ptr ds:[IMPORT_INTERNAL_NAME], 0	;@0B079
	je	@@11	;@0B07E
	mov	word ptr ds:[DEF_IMPORT_ORDINAL], bx	;@0B080
@@4:	cmp	word ptr ds:[IMPORT_INTERNAL_NAME], 0	;@0B084
	jne	@@5	;@0B089
	mov	ax, word ptr ds:[DEF_IMPORT_ENTRY]	;@0B08B
	mov	word ptr ds:[IMPORT_INTERNAL_NAME], ax	;@0B08E
@@5:	call	FIND_DUPLICATE_IMPORT	;@0B091
	or	ax, ax	;@0B094
	jne	@@12	;@0B096
	mov	di, 0Ah	;@0B098
	push	di	;@0B09B
	mov	di, DEF_RECORD_POOL_SEG-4	;@0B09C
	call	POOL_ALLOC	;@0B09F
	jae	@@6	;@0B0A2
	call	TABLE_OVERFLOW	;@0B0A4
@@6:	push	di	;@0B0A7
	mov	si, NEW_EXPORT_PARAM_WORDS+1	;@0B0A8
	mov	cx, 5	;@0B0AB
	rep movsw	;@0B0AE
	pop	di	;@0B0B0
	mov	si, word ptr ds:[IMPORT_LIST_TAIL]	;@0B0B1
	and	si, si	;@0B0B5
	jne	@@8	;@0B0B7
	mov	word ptr ds:[IMPORT_LIST], di	;@0B0B9
	jmp	short @@9	;@0B0BD
@@7:	jmp	DEF_SYNTAX_ERROR	;@0B0BF
@@8:	mov	word ptr es:[si], di	;@0B0C2
@@9:	mov	word ptr ds:[IMPORT_LIST_TAIL], di	;@0B0C5
@@10:	call	DEF_TOKEN	;@0B0C9
	jmp	DEF_IMPORTS	;@0B0CC
@@11:	mov	ax, 0Fh	;@0B0CF
	jmp	DEF_ERROR_EXIT	;@0B0D2
@@12:	call	DEF_WARNING	;@0B0D5
	jmp	@@10	;@0B0D8
; DEF_WARNING: warning AX about the .DEF file (its name at 13Eh).
DEF_WARNING:	push	bx	;@0B0DA
	push	si	;@0B0DB
	push	word ptr ds:[DEF_LINE_NUMBER]	;@0B0DC
	mov	si, word ptr ds:[DEF_FILE_LIST]	;@0B0E0
	add	si, 2	;@0B0E4
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0B0E7
	mov	ds, word ptr [bx]	;@0B0EB
	push	ds	;@0B0ED
	push	si	;@0B0EE
	mov	ds, word ptr TABLES_SEGMENT	;@0B0EF
	mov	bx, ax	;@0B0F4
	mov	ax, 6	;@0B0F6
	push	ax	;@0B0F9
	mov	ax, bx	;@0B0FA
	push	ax	;@0B0FC
	call	WARNING	;@0B0FD
	pop	si	;@0B100
	pop	bx	;@0B101
	ret	;@0B102
; BUILD_RESIDENT_NAMES: the NE resident-names table in the pool at 7DAh: the module name (768Ch) with
; ordinal 0 first, then each export that has RESIDENTNAME or no ordinal given (dropped exports, ordinal
; FFFFh, are left out), then a 0 byte; CX = its size.
BUILD_RESIDENT_NAMES:	push	es	;@0B103
	push	si	;@0B104
	push	di	;@0B105
	mov	di, RESIDENT_NAMES_SIZE-2	;@0B106
	call	NEW_POOL	;@0B109
	mov	si, word ptr ds:[DEF_NAME_ENTRY]	;@0B10C
	xor	cx, cx	;@0B110
	push	bx	;@0B112
	push	dx	;@0B113
	xor	dx, dx	;@0B114
	xor	bx, bx	;@0B116
	call	ADD_RESIDENT_NAME	;@0B118
	pop	dx	;@0B11B
	pop	bx	;@0B11C
	mov	bx, word ptr ds:[EXPORT_LIST]	;@0B11D
	jmp	short @@4	;@0B121
@@1:	mov	bx, word ptr es:[bx]	;@0B123
	jmp	short @@4	;@0B126
@@2:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B128
	mov	si, word ptr es:[bx+EX_NAME]	;@0B12C
	mov	cx, word ptr es:[bx+EX_ORDINAL]	;@0B130
	cmp	cx, -1	;@0B134
	je	@@1	;@0B137
	mov	al, byte ptr es:[bx+EX_FLAGS]	;@0B139
	test	al, 1	;@0B13D
	jne	@@3	;@0B13F
	test	al, 8	;@0B141
	jne	@@1	;@0B143
@@3:	mov	bx, word ptr es:[bx]	;@0B145
	push	bx	;@0B148
	push	dx	;@0B149
	xor	dx, dx	;@0B14A
	mov	bx, ax	;@0B14C
	call	ADD_RESIDENT_NAME	;@0B14E
	pop	dx	;@0B151
	pop	bx	;@0B152
@@4:	or	bx, bx	;@0B153
	jne	@@2	;@0B155
	mov	di, 1	;@0B157
	push	di	;@0B15A
	mov	di, RESIDENT_NAMES_SIZE-2	;@0B15B
	call	POOL_ALLOC	;@0B15E
	jae	@@5	;@0B161
	call	TABLE_OVERFLOW	;@0B163
@@5:	mov	byte ptr es:[di], 0	;@0B166
	mov	cx, word ptr ds:[RESIDENT_NAMES_SIZE]	;@0B16A
	pop	di	;@0B16E
	pop	si	;@0B16F
	pop	es	;@0B170
	ret	;@0B171
; BUILD_ENTRY_TABLE: the NE entry table in the pool at 7D2h: the exports sorted by ordinal (ORDINAL_BELOW),
; in bundles of entries of one segment ([bp+BET_BUNDLE_KIND] the current bundle's kind, [bp+BET_BUNDLE_HEAD]
; its head), gaps skipped by SKIP_ORDINALS_BUNDLE, a repeated ordinal warned by DUPLICATE_ORDINAL. In real
; mode (PROTMODE_FLAG not 1) it then adds a movable entry for each public of a linked module in a movable
; segment (not absolute, imported or exported, SY_FLAGS & A2h), and one at offset 0 for each movable frame.
; Ends with a 0 word; AX = ENTRY_TABLE_SIZE. Internal errors 5 (export not resolved) and 7 (symbol
; without segment).
BUILD_ENTRY_TABLE:	push	bp	;@0B172
	mov	bp, sp	;@0B173
	sub	sp, 14h	;@0B175
	push	di	;@0B178
	push	si	;@0B179
	push	es	;@0B17A
	push	bx	;@0B17B
	push	cx	;@0B17C
	push	dx	;@0B17D
	mov	byte ptr [bp+BET_BUNDLE_KIND], 0FFh	;@0B17E
	mov	di, ENTRY_TABLE_SIZE-2	;@0B182
	call	NEW_POOL	;@0B185
	cmp	word ptr ds:[EXPORT_LIST_SEG], -1	;@0B188
	jne	@@1	;@0B18D
	mov	di, EXPORT_LIST_END-2	;@0B18F
	call	NEW_POOL	;@0B192
	jmp	short @@2	;@0B195
@@1:	mov	word ptr ds:[EXPORT_LIST_END], 0	;@0B197
@@2:	mov	si, word ptr ds:[EXPORT_LIST]	;@0B19D
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B1A1
	jmp	short @@6	;@0B1A5
@@3:	cmp	word ptr es:[si+EX_ORDINAL], -1	;@0B1A7
	je	@@5	;@0B1AC
	mov	di, 2	;@0B1AE
	push	di	;@0B1B1
	mov	di, EXPORT_LIST_END-2	;@0B1B2
	call	POOL_ALLOC	;@0B1B5
	jae	@@4	;@0B1B8
	call	TABLE_OVERFLOW	;@0B1BA
@@4:	mov	word ptr es:[di], si	;@0B1BD
@@5:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B1C0
	mov	si, word ptr es:[si]	;@0B1C4
@@6:	or	si, si	;@0B1C7
	jne	@@3	;@0B1C9
	push	bp	;@0B1CB
	mov	bp, offset ORDINAL_BELOW	;@0B1CC
	mov	cx, word ptr ds:[EXPORT_LIST_END]	;@0B1CF
	LOADTAB	es, <EXPORT_LIST_SEG>	;@0B1D3
	call	SORT	;@0B1D7
	pop	bp	;@0B1DA
	xor	di, di	;@0B1DB
	mov	word ptr [bp+BET_EXPORT_INDEX], di	;@0B1DD
	mov	word ptr [bp+BET_NEXT_ORDINAL], 1	;@0B1E0
	jmp	@@19	;@0B1E5
@@7:	mov	ax, 7	;@0B1E8
	call	INTERNAL_ERROR	;@0B1EB
@@8:	push	word ptr es:[di+EX_ORDINAL]	;@0B1EE
	call	DUPLICATE_ORDINAL	;@0B1F2
	jmp	@@18	;@0B1F5
@@9:	mov	word ptr [bp+BET_ENTRY_FLAGS], 1	;@0B1F8
	LOADTAB	es, <EXPORT_LIST_SEG>	;@0B1FD
	mov	di, word ptr es:[di]	;@0B201
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B204
	cmp	word ptr es:[di+EX_ORDINAL], -1	;@0B208
	jne	@@10	;@0B20D
	jmp	@@20	;@0B20F
@@10:	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0B212
	jne	@@11	;@0B217
	test	byte ptr es:[di+EX_FLAGS], 2	;@0B219
	jne	@@11	;@0B21E
	or	word ptr [bp+BET_ENTRY_FLAGS], 2	;@0B220
@@11:	mov	bx, word ptr es:[di+EX_SYMBOL]	;@0B224
	mov	cx, word ptr es:[di+EX_ORDINAL]	;@0B228
	mov	dl, byte ptr es:[di+EX_FLAGS]	;@0B22C
	sub	cx, word ptr [bp+BET_NEXT_ORDINAL]	;@0B230
	jb	@@8	;@0B233
	je	@@12	;@0B235
	call	SKIP_ORDINALS_BUNDLE	;@0B237
@@12:	test	dl, 80h	;@0B23A
ifdef	IDE
	jne	@@35	;+A41A
	jmp	near ptr @@15	;+A41C
@@35:	cmp	bx, 0FFFFh	;+A41F
	jne	@@36	;+A422
	jmp	near ptr @@17	;+A424
else
	je	@@15	;@0B23D
	cmp	bx, -1	;@0B23F
	je	@@17	;@0B242
endif
@@36:	push	bx	;@0B244
	and	bx, 3	;@0B245
	shl	bx, 1	;@0B248
	shl	bx, 1	;@0B24A
	shl	bx, 1	;@0B24C
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@0B24E
	pop	bx	;@0B252
	mov	cx, word ptr es:[bx+SY_OFFSET]	;@0B253
	mov	word ptr [bp+BET_ENTRY_OFFSET], cx	;@0B257
	mov	bx, word ptr es:[bx]	;@0B25A
	cmp	bx, -1	;@0B25D
	JFAR	je, jne, @@7	;@0B260
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0B262
	cmp	byte ptr es:[bx+SD_ACBP], 0FFh	;@0B266
	je	@@18	;@0B26B
	mov	dx, word ptr es:[bx]	;@0B26D
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0B270
	mov	di, word ptr es:[bx]	;@0B274
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0B277
	mov	cx, word ptr es:[di+GE_NUMBER]	;@0B27B
	mov	word ptr [bp+BET_ENTRY_SEGMENT], cx	;@0B27F
	mov	byte ptr [bp+BET_ENTRY_MOVABLE], 0	;@0B282
	test	byte ptr es:[di+GE_NE_FLAGS], 1	;@0B286
	je	@@13	;@0B28B
	inc	byte ptr [bp+BET_ENTRY_MOVABLE]	;@0B28D
@@13:	call	SAME_BUNDLE	;@0B290
	jae	@@14	;@0B293
	call	NEW_BUNDLE	;@0B295
@@14:	mov	ax, word ptr [bp+BET_ENTRY_FLAGS]	;@0B298
	cmp	byte ptr [bp+BET_ENTRY_MOVABLE], 0	;@0B29B
	je	@@16	;@0B29F
	call	ADD_MOVABLE_ENTRY	;@0B2A1
	jmp	short @@17	;@0B2A4
@@15:	jmp	INTERNAL_ERROR_5	;@0B2A6
@@16:	call	ADD_FIXED_ENTRY	;@0B2A9
@@17:	inc	word ptr [bp+BET_NEXT_ORDINAL]	;@0B2AC
@@18:	mov	di, word ptr [bp+BET_EXPORT_INDEX]	;@0B2AF
	add	di, 2	;@0B2B2
	mov	word ptr [bp+BET_EXPORT_INDEX], di	;@0B2B5
@@19:	cmp	di, word ptr ds:[EXPORT_LIST_END]	;@0B2B8
	jae	@@20	;@0B2BC
	jmp	@@9	;@0B2BE
@@20:	mov	word ptr ds:[EXPORT_LIST_END], 0	;@0B2C1
	cmp	byte ptr ds:[PROTMODE_FLAG], 1	;@0B2C7
	jne	@@21	;@0B2CC
	jmp	@@33	;@0B2CE
@@21:	push	bx	;@0B2D1
	push	si	;@0B2D2
	xor	di, di	;@0B2D3
	push	di	;@0B2D5
	mov	bx, SYMBOL_POOL0_FREE-2	;@0B2D6
@@22:	push	di	;@0B2D9
	and	di, 3	;@0B2DA
	shl	di, 1	;@0B2DD
	shl	di, 1	;@0B2DF
	shl	di, 1	;@0B2E1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@0B2E3
	pop	di	;@0B2E7
	JMPN	@@26	;@0B2E8
@@23:	push	bx	;@0B2EA
	push	di	;@0B2EB
	and	di, 3	;@0B2EC
	shl	di, 1	;@0B2EF
	shl	di, 1	;@0B2F1
	shl	di, 1	;@0B2F3
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@0B2F5
	pop	di	;@0B2F9
	test	byte ptr es:[di+SY_FLAGS], 0A2h	;@0B2FA
	jne	@@25	;@0B2FF
	mov	ax, word ptr es:[di+SY_OFFSET]	;@0B301
	mov	word ptr [bp+BET_ENTRY_OFFSET], ax	;@0B305
	mov	ax, word ptr es:[di]	;@0B308
	mov	word ptr [bp+BET_SYMBOL_SEGMENT], ax	;@0B30B
	mov	bx, word ptr es:[di+SY_MODULE]	;@0B30E
	cmp	bx, -1	;@0B312
	je	@@25	;@0B315
	push	bx	;@0B317
	and	bx, 3	;@0B318
	shl	bx, 1	;@0B31B
	shl	bx, 1	;@0B31D
	shl	bx, 1	;@0B31F
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@0B321
	pop	bx	;@0B325
	cmp	word ptr es:[bx+MD_LINK_ORDER], 2	;@0B326
	jb	@@25	;@0B32B
	mov	bx, word ptr [bp+BET_SYMBOL_SEGMENT]	;@0B32D
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0B330
	mov	si, word ptr es:[bx]	;@0B334
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0B337
	mov	ax, word ptr es:[si+GE_NUMBER]	;@0B33B
	mov	word ptr [bp+BET_ENTRY_SEGMENT], ax	;@0B33F
	test	byte ptr es:[si+GE_NE_FLAGS], 1	;@0B342
	je	@@25	;@0B347
	mov	byte ptr [bp+BET_ENTRY_MOVABLE], 1	;@0B349
	call	SAME_BUNDLE	;@0B34D
	jae	@@24	;@0B350
	call	NEW_BUNDLE	;@0B352
@@24:	xor	ax, ax	;@0B355
	call	ADD_MOVABLE_ENTRY	;@0B357
@@25:	add	di, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@0B35A
	pop	bx	;@0B35E
@@26:	cmp	di, word ptr [bx+PL_FREE]	;@0B35F
	jae	@@27	;@0B362
ifdef	TLINKX
	jmp	@@23	;=0B074
else
	JMPN	@@23	;@0B364
endif
@@27:	cmp	bx, SYMBOL_POOL2_FREE-2	;@0B366
	ja	@@28	;@0B36A
	add	bx, 8	;@0B36C
	pop	di	;@0B36F
	inc	di	;@0B370
	push	di	;@0B371
	jmp	@@22	;@0B372
@@28:	pop	si	;@0B375
	pop	bx	;@0B376
	xor	di, di	;@0B377
	jmp	short @@32	;@0B379
@@29:	LOADTAB	es, <GROUP_TABLE_SEG>	;@0B37B
	test	byte ptr es:[di+GE_NE_FLAGS], 1	;@0B37F
	je	@@31	;@0B384
	mov	ax, word ptr es:[di+GE_NUMBER]	;@0B386
	mov	word ptr [bp+BET_ENTRY_SEGMENT], ax	;@0B38A
	mov	word ptr [bp+BET_ENTRY_OFFSET], 0	;@0B38D
	mov	byte ptr [bp+BET_ENTRY_MOVABLE], 1	;@0B392
	call	SAME_BUNDLE	;@0B396
	jae	@@30	;@0B399
	call	NEW_BUNDLE	;@0B39B
@@30:	xor	al, al	;@0B39E
	call	ADD_MOVABLE_ENTRY	;@0B3A0
@@31:	add	di, 14h	;@0B3A3
@@32:	cmp	di, word ptr ds:[GROUP_TABLE_END]	;@0B3A6
	jb	@@29	;@0B3AA
@@33:	mov	di, 2	;@0B3AC
	push	di	;@0B3AF
	mov	di, ENTRY_TABLE_SIZE-2	;@0B3B0
	call	POOL_ALLOC	;@0B3B3
	jae	@@34	;@0B3B6
	call	TABLE_OVERFLOW	;@0B3B8
@@34:	mov	word ptr es:[di], 0	;@0B3BB
	mov	ax, word ptr ds:[ENTRY_TABLE_SIZE]	;@0B3C0
	pop	dx	;@0B3C3
	pop	cx	;@0B3C4
	pop	bx	;@0B3C5
	pop	es	;@0B3C6
	pop	si	;@0B3C7
	pop	di	;@0B3C8
	mov	sp, bp	;@0B3C9
	pop	bp	;@0B3CB
	ret	;@0B3CC
; MOVABLE_FLAG: AL = 1 when SI has the movable bit (80h).
MOVABLE_FLAG:	xor	al, al	;@0B3CD
	and	si, 80h	;@0B3CF
	je	@@1	;@0B3D3
	inc	al	;@0B3D5
@@1:	ret	;@0B3D7
; SAME_BUNDLE: carry clear when the next entry ([bp+BET_ENTRY_MOVABLE], segment [bp+BET_ENTRY_SEGMENT]) fits the current
; bundle.
SAME_BUNDLE:	push	di	;@0B3D8
	mov	al, byte ptr [bp+BET_BUNDLE_KIND]	;@0B3D9
	cmp	al, 0FFh	;@0B3DC
	je	@@1	;@0B3DE
	mov	di, word ptr [bp+BET_BUNDLE_HEAD]	;@0B3E0
	LOADTAB	es, <ENTRY_TABLE_SEG>	;@0B3E3
	cmp	byte ptr es:[di], 0FFh	;@0B3E7
	je	@@1	;@0B3EB
	cmp	al, byte ptr [bp+BET_ENTRY_MOVABLE]	;@0B3ED
	jne	@@1	;@0B3F0
	or	al, al	;@0B3F2
	jne	@@2	;@0B3F4
	mov	ax, word ptr [bp+BET_ENTRY_SEGMENT]	;@0B3F6
	cmp	ax, word ptr [bp+BET_BUNDLE_SEGMENT]	;@0B3F9
	je	@@2	;@0B3FC
@@1:	stc	;@0B3FE
	jmp	short @@3	;@0B3FF
@@2:	clc	;@0B401
@@3:	pop	di	;@0B402
	ret	;@0B403
; NEW_BUNDLE: start an entry bundle (count 0, then the segment or FFh for movable).
NEW_BUNDLE:	push	di	;@0B404
	push	ax	;@0B405
	mov	al, byte ptr [bp+BET_BUNDLE_KIND]	;@0B406
	cmp	al, 0FFh	;@0B409
	jne	@@1	;@0B40B
@@1:	mov	di, 2	;@0B40D
	push	di	;@0B410
	mov	di, ENTRY_TABLE_SIZE-2	;@0B411
	call	POOL_ALLOC	;@0B414
	jae	@@2	;@0B417
	call	TABLE_OVERFLOW	;@0B419
@@2:	mov	byte ptr es:[di], 0	;@0B41C
	mov	word ptr [bp+BET_BUNDLE_HEAD], di	;@0B420
	mov	al, byte ptr [bp+BET_ENTRY_MOVABLE]	;@0B423
	mov	byte ptr [bp+BET_BUNDLE_KIND], al	;@0B426
	or	al, al	;@0B429
	mov	al, 0FFh	;@0B42B
	jne	@@3	;@0B42D
	xor	ax, ax	;@0B42F
	mov	al, byte ptr [bp+BET_ENTRY_SEGMENT]	;@0B431
	mov	word ptr [bp+BET_BUNDLE_SEGMENT], ax	;@0B434
@@3:	mov	byte ptr es:[di+ET_SEGMENT], al	;@0B437
	pop	ax	;@0B43B
	pop	di	;@0B43C
	ret	;@0B43D
; ADD_FIXED_ENTRY: a 3-byte entry of a fixed segment, in the current bundle.
ADD_FIXED_ENTRY:	push	di	;@0B43E
	LOADTAB	es, <ENTRY_TABLE_SEG>	;@0B43F
	mov	di, word ptr [bp+BET_BUNDLE_HEAD]	;@0B443
	inc	byte ptr es:[di]	;@0B446
	mov	di, 3	;@0B449
	push	di	;@0B44C
	mov	di, ENTRY_TABLE_SIZE-2	;@0B44D
	call	POOL_ALLOC	;@0B450
	jae	@@1	;@0B453
	call	TABLE_OVERFLOW	;@0B455
@@1:	mov	byte ptr es:[di], al	;@0B458
	mov	ax, word ptr [bp+BET_ENTRY_OFFSET]	;@0B45B
	mov	word ptr es:[di+ET_FIXED_OFFSET], ax	;@0B45E
	pop	di	;@0B462
	ret	;@0B463
; ADD_MOVABLE_ENTRY: a 6-byte entry of a movable segment, in the current bundle (counted in
; 6CDh).
ADD_MOVABLE_ENTRY:	push	di	;@0B464
	inc	word ptr ds:[NE_MOVABLE_ENTRY_COUNT]	;@0B465
	LOADTAB	es, <ENTRY_TABLE_SEG>	;@0B469
	mov	di, word ptr [bp+BET_BUNDLE_HEAD]	;@0B46D
	inc	byte ptr es:[di]	;@0B470
	mov	di, 6	;@0B473
	push	di	;@0B476
	mov	di, ENTRY_TABLE_SIZE-2	;@0B477
	call	POOL_ALLOC	;@0B47A
	jb	@@1	;@0B47D
	mov	byte ptr es:[di], al	;@0B47F
	mov	ax, word ptr cs:INT_3F_BYTES	;@0B482
	mov	word ptr es:[di+ET_INT_3F], ax	;@0B486
	mov	al, byte ptr [bp+BET_ENTRY_SEGMENT]	;@0B48A
	mov	byte ptr es:[di+ET_MOVABLE_SEGMENT], al	;@0B48D
	mov	ax, word ptr [bp+BET_ENTRY_OFFSET]	;@0B491
	mov	word ptr es:[di+ET_MOVABLE_OFFSET], ax	;@0B494
	pop	di	;@0B498
	ret	;@0B499
@@1:	call	TABLE_OVERFLOW	;@0B49A
; SKIP_ORDINALS_BUNDLE: a bundle that skips CX unused ordinals (count CL, segment byte 0), for a gap
; in the export ordinals; BET_NEXT_ORDINAL moves past the gap and BET_BUNDLE_KIND becomes FFh so the
; next entry starts a new bundle. A gap over 255 is not split (formerly FIRST_BUNDLE).
SKIP_ORDINALS_BUNDLE:	push	di	;@0B49D
	mov	byte ptr [bp+BET_BUNDLE_KIND], 0FFh	;@0B49E
	mov	di, 2	;@0B4A2
	push	di	;@0B4A5
	mov	di, ENTRY_TABLE_SIZE-2	;@0B4A6
	call	POOL_ALLOC	;@0B4A9
	jae	@@1	;@0B4AC
	call	TABLE_OVERFLOW	;@0B4AE
@@1:	mov	byte ptr es:[di], cl	;@0B4B1
	mov	byte ptr es:[di+ET_SEGMENT], 0	;@0B4B4
	mov	di, word ptr [bp+BET_NEXT_ORDINAL]	;@0B4B9
	add	di, cx	;@0B4BC
	mov	word ptr [bp+BET_NEXT_ORDINAL], di	;@0B4BE
	pop	di	;@0B4C1
	ret	;@0B4C2
; INTERNAL_ERROR_5: internal error 5.
INTERNAL_ERROR_5:	mov	ax, 5	;@0B4C3
	call	INTERNAL_ERROR	;@0B4C6
; INT_3F_BYTES: the two bytes of an INT 3Fh, which ADD_MOVABLE_ENTRY reads to begin a movable
; entry.
INT_3F_BYTES:	int	3Fh	;@0B4C9
; BUILD_NONRESIDENT_NAMES: the NE non-resident-names table in the pool at 7E2h: the
; description (769Ch) first, then the other exports.
BUILD_NONRESIDENT_NAMES:	push	bx	;@0B4CB
	push	si	;@0B4CC
	push	di	;@0B4CD
	push	es	;@0B4CE
	mov	di, NONRESIDENT_NAMES_SIZE-2	;@0B4CF
	call	NEW_POOL	;@0B4D2
	mov	si, word ptr ds:[DESCRIPTION_ENTRY]	;@0B4D5
	xor	cx, cx	;@0B4D9
	push	bx	;@0B4DB
	push	dx	;@0B4DC
	xor	dx, dx	;@0B4DD
	xor	bx, bx	;@0B4DF
	call	ADD_NONRESIDENT_NAME	;@0B4E1
	pop	dx	;@0B4E4
	pop	bx	;@0B4E5
	mov	bx, word ptr ds:[EXPORT_LIST]	;@0B4E6
	jmp	short @@3	;@0B4EA
@@1:	mov	bx, word ptr es:[bx]	;@0B4EC
	jmp	short @@3	;@0B4EF
@@2:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B4F1
	mov	si, word ptr es:[bx+EX_NAME]	;@0B4F5
	mov	cx, word ptr es:[bx+EX_ORDINAL]	;@0B4F9
	cmp	cx, -1	;@0B4FD
	je	@@1	;@0B500
	mov	al, byte ptr es:[bx+EX_FLAGS]	;@0B502
	test	al, 8	;@0B506
	je	@@1	;@0B508
	test	al, 1	;@0B50A
	jne	@@1	;@0B50C
	mov	bx, word ptr es:[bx]	;@0B50E
	push	bx	;@0B511
	push	dx	;@0B512
	xor	dx, dx	;@0B513
	mov	bx, ax	;@0B515
	call	ADD_NONRESIDENT_NAME	;@0B517
	pop	dx	;@0B51A
	pop	bx	;@0B51B
@@3:	or	bx, bx	;@0B51C
	jne	@@2	;@0B51E
	mov	di, 1	;@0B520
	push	di	;@0B523
	mov	di, NONRESIDENT_NAMES_SIZE-2	;@0B524
	call	POOL_ALLOC	;@0B527
	jae	@@4	;@0B52A
	call	TABLE_OVERFLOW	;@0B52C
@@4:	mov	byte ptr es:[di], 0	;@0B52F
	mov	cx, word ptr ds:[NONRESIDENT_NAMES_SIZE]	;@0B533
	pop	es	;@0B537
	pop	di	;@0B538
	pop	si	;@0B539
	pop	bx	;@0B53A
	ret	;@0B53B
; ADD_RESIDENT_NAME, ADD_NONRESIDENT_NAME: a name (SI), its ordinal (CX) after it, at the end
; of the resident (7DAh) or non-resident (7E2h) names table.
ADD_RESIDENT_NAME:	push	cx	;@0B53C
	push	si	;@0B53D
	push	di	;@0B53E
	push	cx	;@0B53F
	call	COPY_EXPORT_NAME	;@0B540
	push	cx	;@0B543
	add	cx, 2	;@0B544
	mov	di, cx	;@0B547
	push	di	;@0B549
	mov	di, RESIDENT_NAMES_SIZE-2	;@0B54A
	call	POOL_ALLOC	;@0B54D
	jae	@@1	;@0B550
	call	TABLE_OVERFLOW	;@0B552
@@1:	mov	si, MODULE_DEBUG_BLOCK_COUNT+4	;@0B555
	pop	cx	;@0B558
	rep movsb	;@0B559
	pop	cx	;@0B55B
	mov	word ptr es:[di], cx	;@0B55C
	pop	di	;@0B55F
	pop	si	;@0B560
	pop	cx	;@0B561
	ret	;@0B562
; ADD_NONRESIDENT_NAME: append the counted name at SI and the ordinal CX to the NE non-resident names table (pool 7E2h).
ADD_NONRESIDENT_NAME:	push	si	;@0B563
	push	di	;@0B564
	push	cx	;@0B565
	push	cx	;@0B566
	call	COPY_EXPORT_NAME	;@0B567
	push	cx	;@0B56A
	add	cx, 2	;@0B56B
	mov	di, cx	;@0B56E
	push	di	;@0B570
	mov	di, NONRESIDENT_NAMES_SIZE-2	;@0B571
	call	POOL_ALLOC	;@0B574
	jae	@@1	;@0B577
	call	TABLE_OVERFLOW	;@0B579
@@1:	mov	si, MODULE_DEBUG_BLOCK_COUNT+4	;@0B57C
	pop	cx	;@0B57F
	rep movsb	;@0B580
	pop	cx	;@0B582
	mov	word ptr es:[di], cx	;@0B583
	pop	cx	;@0B586
	pop	di	;@0B587
	pop	si	;@0B588
	ret	;@0B589
; COPY_EXPORT_NAME: copy the counted name SI to the buffer at 560h; SI is in the .DEF name pool, or is a
; global name-entry handle when BL has 80h (a resolved export, EX_NAME_ENTRY). Upper case when DX is not
; zero (every call of ADD_RESIDENT_NAME/ADD_NONRESIDENT_NAME passes 0). CX = its length with the count byte.
COPY_EXPORT_NAME:	test	bl, 80h	;@0B58A
	jne	@@5	;@0B58D
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0B58F
@@1:	xor	cx, cx	;@0B593
	mov	cl, byte ptr es:[si]	;@0B595
	inc	cl	;@0B598
	push	cx	;@0B59A
	mov	di, MODULE_DEBUG_BLOCK_COUNT+4	;@0B59B
	push	ds	;@0B59E
	push	ds	;@0B59F
	push	es	;@0B5A0
	pop	ds	;@0B5A1
	pop	es	;@0B5A2
	lodsb	;@0B5A3
	stosb	;@0B5A4
@@2:	dec	cx	;@0B5A5
	jcxz	@@4	;@0B5A6
	lodsb	;@0B5A8
	or	dx, dx	;@0B5A9
	je	@@3	;@0B5AB
	cmp	al, 61h	;@0B5AD
	jb	@@3	;@0B5AF
	cmp	al, 7Ah	;@0B5B1
	ja	@@3	;@0B5B3
	sub	al, 20h	;@0B5B5
@@3:	stosb	;@0B5B7
	jmp	@@2	;@0B5B8
@@4:	pop	ds	;@0B5BA
	pop	cx	;@0B5BB
	ret	;@0B5BC
@@5:	push	si	;@0B5BD
	and	si, 3	;@0B5BE
	shl	si, 1	;@0B5C1
	shl	si, 1	;@0B5C3
	shl	si, 1	;@0B5C5
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@0B5C7
	pop	si	;@0B5CB
	inc	si	;@0B5CC
	inc	si	;@0B5CD
	jmp	@@1	;@0B5CE
; WRITE_NE_RESIDENT_NAMES, WRITE_NE_NONRESIDENT_NAMES, WRITE_NE_ENTRY_TABLE: write each table
; at its offset (6C3h, 6C9h from the file's start, 6A1h).
WRITE_NE_RESIDENT_NAMES:	push	si	;@0B5D0
	push	bx	;@0B5D1
	push	cx	;@0B5D2
	push	dx	;@0B5D3
	xor	si, si	;@0B5D4
	mov	cx, word ptr ds:[RESIDENT_NAMES_SIZE]	;@0B5D6
	mov	ax, word ptr ds:[NE_HEADER_OFFSET]	;@0B5DA
	add	ax, word ptr ds:[NE_RESIDENT_NAMES_OFFSET]	;@0B5DD
	xor	dx, dx	;@0B5E1
	mov	bx, RESIDENT_NAMES_SIZE+2	;@0B5E3
	call	IMAGE_WRITE_FAR	;@0B5E6
	pop	dx	;@0B5E9
	pop	cx	;@0B5EA
	pop	bx	;@0B5EB
	pop	si	;@0B5EC
	ret	;@0B5ED
; WRITE_NE_NONRESIDENT_NAMES: write the non-resident names table at its place in the file.
WRITE_NE_NONRESIDENT_NAMES:	push	si	;@0B5EE
	push	bx	;@0B5EF
	push	cx	;@0B5F0
	push	dx	;@0B5F1
	xor	si, si	;@0B5F2
	mov	cx, word ptr ds:[NONRESIDENT_NAMES_SIZE]	;@0B5F4
	mov	ax, word ptr ds:[NE_NONRES_NAMES_OFFSET]	;@0B5F8
	xor	dx, dx	;@0B5FB
	mov	bx, NONRESIDENT_NAMES_SIZE+2	;@0B5FD
	call	IMAGE_WRITE_FAR	;@0B600
	pop	dx	;@0B603
	pop	cx	;@0B604
	pop	bx	;@0B605
	pop	si	;@0B606
	ret	;@0B607
; WRITE_NE_ENTRY_TABLE: write the entry table at its place in the NE header.
WRITE_NE_ENTRY_TABLE:	push	si	;@0B608
	push	bx	;@0B609
	push	cx	;@0B60A
	push	dx	;@0B60B
	xor	si, si	;@0B60C
	mov	cx, word ptr ds:[ENTRY_TABLE_SIZE]	;@0B60E
	mov	ax, word ptr ds:[NE_HEADER_OFFSET]	;@0B612
	add	ax, word ptr ds:[NE_ENTRY_TABLE_OFFSET]	;@0B615
	xor	dx, dx	;@0B619
	mov	bx, ENTRY_TABLE_SEG	;@0B61B
	call	IMAGE_WRITE_FAR	;@0B61E
	pop	dx	;@0B621
	pop	cx	;@0B622
	pop	bx	;@0B623
	pop	si	;@0B624
	ret	;@0B625
; GET_HEAP_STACK_SIZE: the .DEF file's HEAPSIZE (AX) and STACKSIZE (BX).
GET_HEAP_STACK_SIZE:	mov	ax, word ptr ds:[DEF_HEAP_SIZE]	;@0B626
	mov	bx, word ptr ds:[DEF_STACK_SIZE]	;@0B629
	ret	;@0B62D
; FIND_SEGMENT_BY_NAMES: find the segment entry whose name and class entries are BX and CX;
; carry when there is none.
FIND_SEGMENT_BY_NAMES:	xor	si, si	;@0B62E
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0B630
	jmp	short @@3	;@0B634
@@1:	cmp	bx, word ptr es:[si]	;@0B636
	jne	@@2	;@0B639
	cmp	cx, word ptr es:[si+SD_CLASS]	;@0B63B
	je	@@4	;@0B63F
@@2:	add	si, 0Ah	;@0B641
@@3:	cmp	si, word ptr ds:[SEGDEF_TABLE_END]	;@0B644
	jb	@@1	;@0B648
	stc	;@0B64A
	jmp	short @@5	;@0B64B
@@4:	clc	;@0B64D
@@5:	ret	;@0B64E
; SET_FLAG_IF: when the attribute AX is given (CX), set (DX has it) or clear the flag SI in BX.
SET_FLAG_IF:	test cx, ax	;@0B64F
	je	@@2	;@0B651
	test dx, ax	;@0B653
	jne	@@1	;@0B655
	not	si	;@0B657
	and	bx, si	;@0B659
	jmp	short @@2	;@0B65B
@@1:	or	bx, si	;@0B65D
@@2:	ret	;@0B65F
; ATTRIBUTES_TO_FLAGS: apply the SEGMENTS attributes given in CX (groups, DSEG_ATTR_MASK) with values DX
; (DSEG_ATTR_VALUE) to the NE flag byte AL, set or clear, and return it in AL: 80h MOVABLE/FIXED (1),
; 2 SHARED/NONSHARED (2), 1 PRELOAD/LOADONCALL (4), 100h DISCARDABLE/NONDISCARDABLE (10h and 1, applied
; last, so NONDISCARDABLE also clears movable). Groups 4 (EXECUTEONLY/EXECUTEREAD), 8 (IOPL) and 40h
; (READONLY/READWRITE) are not applied.
ATTRIBUTES_TO_FLAGS:	push	bx	;@0B660
	push	si	;@0B661
	xor	bx, bx	;@0B662
	mov	bl, al	;@0B664
	mov	ax, 80h	;@0B666
	mov	si, 1	;@0B669
	call	SET_FLAG_IF	;@0B66C
	mov	ax, 2	;@0B66F
	mov	si, 2	;@0B672
	call	SET_FLAG_IF	;@0B675
	mov	ax, 1	;@0B678
	mov	si, 4	;@0B67B
	call	SET_FLAG_IF	;@0B67E
	mov	ax, 100h	;@0B681
	mov	si, 10h	;@0B684
	call	SET_FLAG_IF	;@0B687
	mov	ax, 100h	;@0B68A
	mov	si, 1	;@0B68D
	call	SET_FLAG_IF	;@0B690
	mov	al, bl	;@0B693
	pop	si	;@0B695
	pop	bx	;@0B696
	ret	;@0B697
; APPLY_DEF_ATTRIBUTES: OR into every frame's NE flags (GE_NE_FLAGS) the attributes of the .DEF file's
; CODE (768Eh, code frames) or DATA (7692h, the others) statement; then, for each SEGMENTS entry, find
; its segment by name and class (CODE when none, FIND_SEGMENT_BY_NAMES) and set or clear its frame's
; flags through ATTRIBUTES_TO_FLAGS.
APPLY_DEF_ATTRIBUTES:	push	di	;@0B698
	push	si	;@0B699
	push	bx	;@0B69A
	push	cx	;@0B69B
	push	dx	;@0B69C
	mov	ax, word ptr ds:[CODE_ATTRIBUTES]	;@0B69D
	or	ax, word ptr ds:[DATA_ATTRIBUTES]	;@0B6A0
	je	@@10	;@0B6A4
	xor	di, di	;@0B6A6
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0B6A8
	jmp	short @@9	;@0B6AC
@@1:	mov	si, word ptr ds:[CODE_ATTRIBUTES]	;@0B6AE
	cmp	byte ptr es:[di+GE_KIND], 1	;@0B6B2
	je	@@2	;@0B6B7
	mov	si, word ptr ds:[DATA_ATTRIBUTES]	;@0B6B9
@@2:	test	si, 80h	;@0B6BD
	je	@@3	;@0B6C1
	or	byte ptr es:[di+GE_NE_FLAGS], 1	;@0B6C3
@@3:	test	si, 2	;@0B6C8
	je	@@4	;@0B6CC
	or	byte ptr es:[di+GE_NE_FLAGS], 2	;@0B6CE
@@4:	test	si, 20h	;@0B6D3
	jne	@@5	;@0B6D7
	test	si, 10h	;@0B6D9
	je	@@5	;@0B6DD
	or	byte ptr es:[di+GE_NE_FLAGS], 2	;@0B6DF
@@5:	test	si, 1	;@0B6E4
	je	@@6	;@0B6E8
	or	byte ptr es:[di+GE_NE_FLAGS], 4	;@0B6EA
@@6:	test	si, 4	;@0B6EF
	je	@@7	;@0B6F3
	or	byte ptr es:[di+GE_NE_FLAGS], 8	;@0B6F5
@@7:	test	si, 100h	;@0B6FA
	je	@@8	;@0B6FE
	or	byte ptr es:[di+GE_NE_FLAGS], 10h	;@0B700
	or	byte ptr es:[di+GE_NE_FLAGS], 1	;@0B705
@@8:	add	di, 14h	;@0B70A
@@9:	cmp	di, word ptr ds:[GROUP_TABLE_END]	;@0B70D
	jb	@@1	;@0B711
@@10:	mov	al, byte ptr ds:[HASH_LOOKUP_MODE]	;@0B713
	push	ax	;@0B716
	mov	byte ptr ds:[HASH_LOOKUP_MODE], 2	;@0B717
	mov	di, word ptr ds:[DEF_SEGMENT_LIST]	;@0B71C
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B720
	jmp	short @@14	;@0B724
@@11:	mov	si, word ptr es:[di+DSEG_NAME]	;@0B726
	push	word ptr es:[di+DSEG_ATTR_MASK]	;@0B72A
	push	word ptr es:[di+DSEG_ATTR_VALUE]	;@0B72E
	push	word ptr es:[di+DSEG_CLASS]	;@0B732
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0B736
	mov	ah, 80h	;@0B73A
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0B73C
	call	HASH_NAME	;@0B740
	pop	si	;@0B743
	push	bx	;@0B744
	mov	bx, word ptr ds:[CODE_NAME]	;@0B745
	cmp	si, 0	;@0B749
	je	@@12	;@0B74C
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0B74E
	mov	ah, 80h	;@0B752
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0B754
	call	HASH_NAME	;@0B758
@@12:	mov	cx, bx	;@0B75B
	pop	bx	;@0B75D
	call	FIND_SEGMENT_BY_NAMES	;@0B75E
	pop	dx	;@0B761
	pop	cx	;@0B762
	jb	@@13	;@0B763
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0B765
	mov	si, word ptr es:[si]	;@0B769
	cmp	si, -1	;@0B76C
	je	@@13	;@0B76F
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0B771
	mov	al, byte ptr es:[si+GE_NE_FLAGS]	;@0B775
	call	ATTRIBUTES_TO_FLAGS	;@0B779
	mov	byte ptr es:[si+GE_NE_FLAGS], al	;@0B77C
@@13:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B780
	mov	di, word ptr es:[di]	;@0B784
@@14:	or	di, di	;@0B787
	JFAR	jne, je, @@11	;@0B789
	pop	ax	;@0B78B
	mov	byte ptr ds:[HASH_LOOKUP_MODE], al	;@0B78C
	pop	dx	;@0B78F
	pop	cx	;@0B790
	pop	bx	;@0B791
	pop	si	;@0B792
	pop	di	;@0B793
	ret	;@0B794
; ASSIGN_ORDINALS: number the exports the .DEF file gave no ordinal (76A6h of the 76A4h
; exports have none): all in order when none has one, else in the free ordinals.
ASSIGN_ORDINALS:	push	bp	;@0B795
	mov	bp, sp	;@0B796
	lea	sp, [bp-2]	;@0B798
	push	ax	;@0B79B
	push	si	;@0B79C
	push	cx	;@0B79D
	cmp	word ptr ds:[UNNUMBERED_EXPORT_COUNT], 0	;@0B79E
	jne	@@2	;@0B7A3
@@1:	pop	cx	;@0B7A5
	pop	si	;@0B7A6
	pop	ax	;@0B7A7
	mov	sp, bp	;@0B7A8
	pop	bp	;@0B7AA
	ret	;@0B7AB
@@2:	mov	ax, word ptr ds:[EXPORT_COUNT]	;@0B7AC
	sub	ax, word ptr ds:[UNNUMBERED_EXPORT_COUNT]	;@0B7AF
	jne	@@6	;@0B7B3
	mov	si, word ptr ds:[EXPORT_LIST]	;@0B7B5
	mov	cx, 1	;@0B7B9
	jmp	short @@5	;@0B7BC
@@3:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B7BE
	cmp	word ptr es:[si+EX_ORDINAL], -1	;@0B7C2
	je	@@4	;@0B7C7
	mov	word ptr es:[si+EX_ORDINAL], cx	;@0B7C9
	inc	cx	;@0B7CD
@@4:	mov	si, word ptr es:[si]	;@0B7CE
@@5:	or	si, si	;@0B7D1
	jne	@@3	;@0B7D3
	jmp	@@1	;@0B7D5
@@6:	mov	di, EXPORT_LIST_END-2	;@0B7D7
	call	NEW_POOL	;@0B7DA
	mov	cx, 1	;@0B7DD
	mov	si, word ptr ds:[EXPORT_LIST]	;@0B7E0
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B7E4
	jmp	short @@9	;@0B7E8
@@7:	test	byte ptr es:[si+EX_FLAGS], 8	;@0B7EA
	je	@@8	;@0B7EF
	mov	ax, word ptr es:[si+EX_ORDINAL]	;@0B7F1
	cmp	ax, 0FFFFh	;@0B7F5
	je	@@8	;@0B7F8
	cmp	ax, cx	;@0B7FA
	jb	@@8	;@0B7FC
	mov	cx, ax	;@0B7FE
@@8:	mov	si, word ptr es:[si]	;@0B800
@@9:	or	si, si	;@0B803
	jne	@@7	;@0B805
	add	cx, word ptr ds:[UNNUMBERED_EXPORT_COUNT]	;@0B807
	add	cx, 8	;@0B80B
	shr	cx, 1	;@0B80E
	shr	cx, 1	;@0B810
	shr	cx, 1	;@0B812
	mov	di, cx	;@0B814
	push	di	;@0B816
	mov	di, EXPORT_LIST_END-2	;@0B817
	call	POOL_ALLOC	;@0B81A
	jae	@@10	;@0B81D
	call	TABLE_OVERFLOW	;@0B81F
@@10:	mov	word ptr [bp+AO_ORDINAL_BITMAP], di	;@0B822
	xor	al, al	;@0B825
	cld	;@0B827
	rep stosb	;@0B828
	mov	di, word ptr [bp+AO_ORDINAL_BITMAP]	;@0B82A
	mov	si, word ptr ds:[EXPORT_LIST]	;@0B82D
	jmp	short @@14	;@0B831
@@11:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B833
	test	byte ptr es:[si+EX_FLAGS], 8	;@0B837
	je	@@13	;@0B83C
	mov	ax, word ptr es:[si+EX_ORDINAL]	;@0B83E
	cmp	ax, 0FFFFh	;@0B842
	je	@@13	;@0B845
	dec	ax	;@0B847
	LOADTAB	es, <EXPORT_LIST_SEG>	;@0B848
	mov	di, word ptr [bp+AO_ORDINAL_BITMAP]	;@0B84C
	mov	cx, word ptr ds:[EXPORT_LIST_END]	;@0B84F
	call	TEST_ORDINAL_BIT	;@0B853
	jne	@@18	;@0B856
	call	SET_ORDINAL_BIT	;@0B858
@@12:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B85B
@@13:	mov	si, word ptr es:[si]	;@0B85F
@@14:	or	si, si	;@0B862
	jne	@@11	;@0B864
	mov	si, word ptr ds:[EXPORT_LIST]	;@0B866
	jmp	short @@17	;@0B86A
@@15:	test	byte ptr es:[si+EX_FLAGS], 8	;@0B86C
	jne	@@16	;@0B871
	cmp	word ptr es:[si+EX_ORDINAL], -1	;@0B873
	je	@@16	;@0B878
	LOADTAB	es, <EXPORT_LIST_SEG>	;@0B87A
	mov	di, word ptr [bp+AO_ORDINAL_BITMAP]	;@0B87E
	mov	cx, word ptr ds:[EXPORT_LIST_END]	;@0B881
	call	FIND_FREE_ORDINAL	;@0B885
	cmp	ax, 0FFFFh	;@0B888
	je	@@19	;@0B88B
	call	SET_ORDINAL_BIT	;@0B88D
	inc	ax	;@0B890
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B891
	mov	word ptr es:[si+EX_ORDINAL], ax	;@0B895
@@16:	mov	si, word ptr es:[si]	;@0B899
@@17:	or	si, si	;@0B89C
	jne	@@15	;@0B89E
	jmp	@@1	;@0B8A0
@@18:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B8A3
	push	word ptr es:[si+EX_ORDINAL]	;@0B8A7
	call	DUPLICATE_ORDINAL	;@0B8AB
	jmp	@@12	;@0B8AE
@@19:	mov	ax, 8	;@0B8B0
	call	INTERNAL_ERROR	;@0B8B3
; DUPLICATE_ORDINAL: two exports with one ordinal.
DUPLICATE_ORDINAL:	push	bp	;@0B8B6
	mov	bp, sp	;@0B8B7
	push	ax	;@0B8B9
	push	bx	;@0B8BA
	push	cx	;@0B8BB
	push	dx	;@0B8BC
	push	si	;@0B8BD
	push	di	;@0B8BE
	push	word ptr [bp+DO_ORDINAL]	;@0B8BF
	mov	ax, 2	;@0B8C2
	push	ax	;@0B8C5
	mov	ax, M_DUPLICATE_ORDINAL	;@0B8C6
	push	ax	;@0B8C9
	call WARNING	;@0B8CA
	pop	di	;@0B8CD
	pop	si	;@0B8CE
	pop	dx	;@0B8CF
	pop	cx	;@0B8D0
	pop	bx	;@0B8D1
	pop	ax	;@0B8D2
	mov	sp, bp	;@0B8D3
	pop	bp	;@0B8D5
	ret	2	;@0B8D6
; ORDINAL_BELOW: carry when export SI's ordinal is not above export DI's.
ORDINAL_BELOW:	push	bx	;@0B8D9
	push	ax	;@0B8DA
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0B8DB
	mov	bx, word ptr es:[si+EX_ORDINAL]	;@0B8DF
	cmp	bx, word ptr es:[di+EX_ORDINAL]	;@0B8E3
	jg	@@1	;@0B8E7
	stc	;@0B8E9
	jmp	short @@2	;@0B8EA
@@1:	clc	;@0B8EC
@@2:	lahf	;@0B8ED
	LOADTAB	es, <EXPORT_LIST_SEG>	;@0B8EE
	sahf	;@0B8F2
	pop	ax	;@0B8F3
	pop	bx	;@0B8F4
	ret	;@0B8F5
; BIT_ADDRESS, SET_ORDINAL_BIT, TEST_ORDINAL_BIT, FIND_FREE_ORDINAL: the bitmap of used ordinals at ES:DI,
; bit AX (high bit first) for ordinal AX+1. BIT_ADDRESS: DI += AX/8, CX = AX mod 8 (AX changed).
BIT_ADDRESS:	push	dx	;@0B8F6
	mov	cx, ax	;@0B8F7
	shr	ax, 1	;@0B8F9
	shr	ax, 1	;@0B8FB
	shr	ax, 1	;@0B8FD
	mov	dx, ax	;@0B8FF
	shl	ax, 1	;@0B901
	shl	ax, 1	;@0B903
	shl	ax, 1	;@0B905
	sub	cx, ax	;@0B907
	add	di, dx	;@0B909
	pop	dx	;@0B90B
	ret	;@0B90C
; SET_ORDINAL_BIT: set bit AX of the bitmap (ordinal AX+1 used).
SET_ORDINAL_BIT:	push	ax	;@0B90D
	push	cx	;@0B90E
	push	di	;@0B90F
	call	BIT_ADDRESS	;@0B910
	mov	al, 80h	;@0B913
	shr	al, cl	;@0B915
	or	byte ptr es:[di], al	;@0B917
	pop	di	;@0B91A
	pop	cx	;@0B91B
	pop	ax	;@0B91C
	ret	;@0B91D
; TEST_ORDINAL_BIT: zero flag clear when bit AX (ordinal AX+1) is set.
TEST_ORDINAL_BIT:	push	ax	;@0B91E
	push	cx	;@0B91F
	push	di	;@0B920
	call	BIT_ADDRESS	;@0B921
	mov	al, 80h	;@0B924
	shr	al, cl	;@0B926
	test	byte ptr es:[di], al	;@0B928
	pop	di	;@0B92B
	pop	cx	;@0B92C
	pop	ax	;@0B92D
	ret	;@0B92E
; FIND_FREE_ORDINAL: AX = the first clear bit in the bitmap at ES:DI (CX bytes), that is the first unused
; ordinal minus 1, or FFFFh when all are set.
FIND_FREE_ORDINAL:	push	es	;@0B92F
	push	di	;@0B930
	push	bx	;@0B931
	push	cx	;@0B932
	push	cx	;@0B933
	mov	al, 0FFh	;@0B934
	cld	;@0B936
	repe scasb	;@0B937
	je	@@2	;@0B939
	pop	bx	;@0B93B
	sub	bx, cx	;@0B93C
	dec	bx	;@0B93E
	shl	bx, 1	;@0B93F
	shl	bx, 1	;@0B941
	shl	bx, 1	;@0B943
	mov	al, byte ptr es:[di-1]	;@0B945
	xor	cx, cx	;@0B949
@@1:	shl	al, 1	;@0B94B
	jae	@@3	;@0B94D
	inc	cx	;@0B94F
	jmp	@@1	;@0B950
@@2:	add	sp, 2	;@0B952
	mov	ax, 0FFFFh	;@0B955
	jmp	short @@4	;@0B958
@@3:	add	bx, cx	;@0B95A
	mov	ax, bx	;@0B95C
@@4:	pop	cx	;@0B95E
	pop	bx	;@0B95F
	pop	di	;@0B960
	pop	es	;@0B961
	ret	;@0B962
; FIND_ENTRY: the entry-table ordinal of the address CX in the segment ES:BX, or FFFFh.
FIND_ENTRY:	push	bp	;@0B963
	mov	bp, sp	;@0B964
	lea	sp, [bp-0Ah]	;@0B966
	push	bx	;@0B969
	push	cx	;@0B96A
	push	dx	;@0B96B
	push	si	;@0B96C
	mov	ax, word ptr es:[bx+GE_NUMBER]	;@0B96D
	mov	word ptr [bp+FE_SEGMENT], ax	;@0B971
	mov	word ptr [bp+FE_OFFSET], cx	;@0B974
	xor	ax, ax	;@0B977
	mov	byte ptr [bp+FE_MOVABLE], al	;@0B979
	inc	ax	;@0B97C
	mov	word ptr [bp+FE_FIRST_ORDINAL], ax	;@0B97D
	test	byte ptr es:[bx+GE_NE_FLAGS], 1	;@0B980
	je	@@1	;@0B985
	dec	byte ptr [bp+FE_MOVABLE]	;@0B987
@@1:	LOADTAB	es, <ENTRY_TABLE_SEG>	;@0B98A
	xor	si, si	;@0B98E
	mov	word ptr [bp+FE_BUNDLE], si	;@0B990
	cmp	byte ptr es:[si], 0	;@0B993
	je	@@4	;@0B997
@@2:	call	@@6	;@0B999
	jb	@@3	;@0B99C
	call	@@11	;@0B99E
	jae	@@5	;@0B9A1
@@3:	call	@@19	;@0B9A3
	jb	@@4	;@0B9A6
	jmp	@@2	;@0B9A8
@@4:	mov	ax, 0FFFFh	;@0B9AA
@@5:	pop	si	;@0B9AD
	pop	dx	;@0B9AE
	pop	cx	;@0B9AF
	pop	bx	;@0B9B0
	mov	sp, bp	;@0B9B1
	pop	bp	;@0B9B3
	ret	;@0B9B4
@@6:	cmp	byte ptr [bp+FE_MOVABLE], 0	;@0B9B5
	jne	@@8	;@0B9B9
	mov	si, word ptr [bp+FE_BUNDLE]	;@0B9BB
	xor	ax, ax	;@0B9BE
	mov	al, byte ptr es:[si+ET_SEGMENT]	;@0B9C0
	cmp	al, 0FFh	;@0B9C4
	je	@@9	;@0B9C6
	cmp	ax, word ptr [bp+FE_SEGMENT]	;@0B9C8
	jne	@@9	;@0B9CB
@@7:	clc	;@0B9CD
	jmp	short @@10	;@0B9CE
@@8:	cmp	byte ptr es:[si+ET_SEGMENT], 0FFh	;@0B9D0
	je	@@7	;@0B9D5
@@9:	stc	;@0B9D7
@@10:	ret	;@0B9D8
@@11:	mov	si, word ptr [bp+FE_BUNDLE]	;@0B9D9
	xor	cx, cx	;@0B9DC
	mov	cl, byte ptr es:[si]	;@0B9DE
	mov	dx, word ptr [bp+FE_OFFSET]	;@0B9E1
	cmp	byte ptr es:[si+ET_SEGMENT], 0FFh	;@0B9E4
	je	@@13	;@0B9E9
	add	si, 2	;@0B9EB
@@12:	cmp	word ptr es:[si+ET_FIXED_OFFSET], dx	;@0B9EE
	je	@@17	;@0B9F2
	add	si, 3	;@0B9F4
	dec	cx	;@0B9F7
	jne	@@12	;@0B9F8
	jmp	short @@16	;@0B9FA
@@13:	add	si, 2	;@0B9FC
	mov	ax, word ptr [bp+FE_SEGMENT]	;@0B9FF
@@14:	cmp	byte ptr es:[si+ET_MOVABLE_SEGMENT], al	;@0BA02
	jne	@@15	;@0BA06
	cmp	word ptr es:[si+ET_MOVABLE_OFFSET], dx	;@0BA08
	je	@@17	;@0BA0C
@@15:	add	si, 6	;@0BA0E
	dec	cx	;@0BA11
	jne	@@14	;@0BA12
@@16:	mov	ax, 0FFFFh	;@0BA14
	stc	;@0BA17
	jmp	short @@18	;@0BA18
@@17:	mov	ax, word ptr [bp+FE_FIRST_ORDINAL]	;@0BA1A
	mov	si, word ptr [bp+FE_BUNDLE]	;@0BA1D
	xor	bx, bx	;@0BA20
	mov	bl, byte ptr es:[si]	;@0BA22
	add	ax, bx	;@0BA25
	sub	ax, cx	;@0BA27
	clc	;@0BA29
@@18:	ret	;@0BA2A
@@19:	mov	si, word ptr [bp+FE_BUNDLE]	;@0BA2B
	xor	cx, cx	;@0BA2E
	mov	cl, byte ptr es:[si]	;@0BA30
	add	word ptr [bp+FE_FIRST_ORDINAL], cx	;@0BA33
	mov	ax, 6	;@0BA36
	cmp	byte ptr es:[si+ET_SEGMENT], 0FFh	;@0BA39
	je	@@20	;@0BA3E
	xor	ax, ax	;@0BA40
	cmp	byte ptr es:[si+ET_SEGMENT], 0	;@0BA42
	je	@@20	;@0BA47
	mov	ax, 3	;@0BA49
@@20:	mul	cx	;@0BA4C
	add	si, 2	;@0BA4E
	add	si, ax	;@0BA51
	mov	word ptr [bp+FE_BUNDLE], si	;@0BA53
	cmp	byte ptr es:[si], 0	;@0BA56
	je	@@21	;@0BA5A
	clc	;@0BA5C
	jmp	short @@22	;@0BA5D
@@21:	stc	;@0BA5F
@@22:	ret	;@0BA60
; PROCESS_DEF_IMPORTS: (a phase of LINK) for each import the .DEF file named (IMPORT_LIST,
; 76A2h): hash its names (6DDh, 6DFh) and enter it, with its ordinal (6E1h),
; through NEW_IMPORT.
PROCESS_DEF_IMPORTS:	push	bp	;@0BA61
	mov	bp, sp	;@0BA62
	push	di	;@0BA64
	push	bx	;@0BA65
	push	dx	;@0BA66
	mov	di, word ptr ds:[IMPORT_LIST]	;@0BA67
	jmp	@@4	;@0BA6B
@@1:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BA6E
	mov	si, word ptr es:[di+IM_MODULE]	;@0BA72
	mov	dx, word ptr es:[di+IM_ORDINAL]	;@0BA76
	mov	word ptr ds:[IMPORT_ORDINAL], dx	;@0BA7A
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0BA7E
	xor	ah, ah	;@0BA82
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0BA84
	call	HASH_NAME	;@0BA88
	mov	word ptr ds:[IMPORT_MODULE_NAME], bx	;@0BA8B
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BA8F
	mov	si, word ptr es:[di+IM_ENTRY]	;@0BA93
	or	si, si	;@0BA97
	je	@@2	;@0BA99
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0BA9B
	xor	ah, ah	;@0BA9F
	push	di	;@0BAA1
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0BAA2
	call	HASH_NAME	;@0BAA6
	pop	di	;@0BAA9
	mov	word ptr ds:[IMPORT_ENTRY_NAME], bx	;@0BAAA
@@2:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BAAE
	mov	si, word ptr es:[di+IM_INTERNAL]	;@0BAB2
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0BAB6
	xor	ax, ax	;@0BABA
	cmp	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0	;@0BABC
	je	@@3	;@0BAC1
	inc	ax	;@0BAC3
@@3:	push	word ptr ds:[CASE_SENSITIVE]	;@0BAC4
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@0BAC8
	push	di	;@0BACB
	xor	ah, ah	;@0BACC
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0BACE
	call	HASH_NAME	;@0BAD2
	pop	di	;@0BAD5
	pop	ax	;@0BAD6
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@0BAD7
	mov	word ptr ds:[IMPORT_SYMBOL], bx	;@0BADA
	mov	word ptr ds:[IMPORT_FLAGS], 0	;@0BADE
	push	di	;@0BAE4
	call	NEW_IMPORT	;@0BAE5
	pop	di	;@0BAE8
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BAE9
	mov	di, word ptr es:[di]	;@0BAED
@@4:	or	di, di	;@0BAF0
	je	@@5	;@0BAF2
	jmp	@@1	;@0BAF4
@@5:	pop	dx	;@0BAF7
	pop	bx	;@0BAF8
	pop	di	;@0BAF9
	mov	sp, bp	;@0BAFA
	pop	bp	;@0BAFC
	ret	;@0BAFD
; NEW_IMPORT: add the 12-byte import record at 6DDh to the pool at 802h. The internal name IMPORT_SYMBOL
; gets a new imported symbol (SYF_IMPORTED, SY_IMPORT = the record) when it has none; an undefined external
; becomes imported (SYF_EXTERNAL cleared); a symbol already defined or imported is left as it is.
NEW_IMPORT:	push	bx	;@0BAFE
	mov	di, 0Ch	;@0BAFF
	push	di	;@0BB02
	mov	di, IMPORT_TABLE_END-2	;@0BB03
	call	POOL_ALLOC	;@0BB06
	jae	@@1	;@0BB09
	call	TABLE_OVERFLOW	;@0BB0B
@@1:	push	di	;@0BB0E
	mov	si, IMPORT_ENTRY_NAME	;@0BB0F
	mov	cx, 0Ch	;@0BB12
	shr	cx, 1	;@0BB15
	rep movsw	;@0BB17
	rcl	cx, 1	;@0BB19
	rep movsb	;@0BB1B
	mov	bx, word ptr ds:[IMPORT_SYMBOL]	;@0BB1D
	push	bx	;@0BB21
	and	bx, 3	;@0BB22
	shl	bx, 1	;@0BB25
	shl	bx, 1	;@0BB27
	shl	bx, 1	;@0BB29
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@0BB2B
	pop	bx	;@0BB2F
	cmp	word ptr es:[bx], -1	;@0BB30
	jne	@@2	;@0BB34
	call	ALLOC_SYMBOL	;@0BB36
	mov	word ptr es:[di], 0	;@0BB39
	pop	word ptr es:[di+SY_IMPORT]	;@0BB3E
	mov	word ptr es:[di+SY_NAME], bx	;@0BB42
	mov	byte ptr es:[di+SY_FLAGS], 20h	;@0BB46
	push	bx	;@0BB4B
	and	bx, 3	;@0BB4C
	shl	bx, 1	;@0BB4F
	shl	bx, 1	;@0BB51
	shl	bx, 1	;@0BB53
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@0BB55
	pop	bx	;@0BB59
	mov	word ptr es:[bx], di	;@0BB5A
	jmp	short @@3	;@0BB5D
@@2:	mov	di, word ptr es:[bx]	;@0BB5F
	push	di	;@0BB62
	and	di, 3	;@0BB63
	shl	di, 1	;@0BB66
	shl	di, 1	;@0BB68
	shl	di, 1	;@0BB6A
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@0BB6C
	pop	di	;@0BB70
	test	byte ptr es:[di+SY_FLAGS], 10h	;@0BB71
	je	@@4	;@0BB76
	pop	word ptr es:[di+SY_IMPORT]	;@0BB78
	or	byte ptr es:[di+SY_FLAGS], 20h	;@0BB7C
	and	byte ptr es:[di+SY_FLAGS], 0EFh	;@0BB81
@@3:	pop	bx	;@0BB86
	ret	;@0BB87
@@4:	add	sp, 2	;@0BB88
	jmp	@@3	;@0BB8B
; GET_PROGRAM_KIND: AL = the kind of program the .DEF file makes (76AAh).
GET_PROGRAM_KIND:	mov	al, byte ptr ds:[DEF_APP_TYPE]	;@0BB8D
	ret	;@0BB90
	db	3Bh, 0F7h, 0C3h	;@0BB91
; NEW_EXPORT: a cleared 10-byte export record in the pool at 7660h, added to the end of the
; export list (76A0h, its tail 76ADh).
NEW_EXPORT:	push	ax	;@0BB94
	push	cx	;@0BB95
	push	si	;@0BB96
	mov	di, 0Ah	;@0BB97
	push	di	;@0BB9A
	mov	di, DEF_RECORD_POOL_SEG-4	;@0BB9B
	call	POOL_ALLOC	;@0BB9E
	jae	@@1	;@0BBA1
	call	TABLE_OVERFLOW	;@0BBA3
@@1:	push	di	;@0BBA6
	mov	cx, 5	;@0BBA7
	xor	ax, ax	;@0BBAA
	rep stosw	;@0BBAC
	pop	di	;@0BBAE
	mov	si, word ptr ds:[EXPORT_LIST_TAIL]	;@0BBAF
	and	si, si	;@0BBB3
	jne	@@2	;@0BBB5
	mov	word ptr ds:[EXPORT_LIST], di	;@0BBB7
	jmp	short @@3	;@0BBBB
@@2:	mov	word ptr es:[si], di	;@0BBBD
@@3:	mov	word ptr ds:[EXPORT_LIST_TAIL], di	;@0BBC0
	pop	si	;@0BBC4
	pop	cx	;@0BBC5
	pop	ax	;@0BBC6
	ret	;@0BBC7
; FIND_DUPLICATE_EXPORT, FIND_DUPLICATE_IMPORT: look the new export's names (7672h, 7674h)
; or import's name (767Ch) up in their lists; AX = the error (3Eh, 3Fh, 40h) when found, else 0.
FIND_DUPLICATE_EXPORT:	push	bx	;@0BBC8
	push	si	;@0BBC9
	mov	si, word ptr ds:[EXPORT_LIST]	;@0BBCA
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BBCE
	jmp	short @@2	;@0BBD2
@@1:	mov	ax, 3Fh	;@0BBD4
	mov	bx, word ptr es:[si+EX_INTERNAL]	;@0BBD7
	cmp	bx, word ptr ds:[NEW_EXPORT_INTERNAL]	;@0BBDB
	je	@@3	;@0BBDF
	mov	ax, 3Eh	;@0BBE1
	mov	bx, word ptr es:[si+EX_NAME]	;@0BBE4
	cmp	bx, word ptr ds:[NEW_EXPORT_NAME]	;@0BBE8
	je	@@3	;@0BBEC
	mov	si, word ptr es:[si]	;@0BBEE
@@2:	or	si, si	;@0BBF1
	jne	@@1	;@0BBF3
	xor	ax, ax	;@0BBF5
@@3:	pop	si	;@0BBF7
	pop	bx	;@0BBF8
	ret	;@0BBF9
; FIND_DUPLICATE_IMPORT: AX = 40h when an import with the internal name [IMPORT_INTERNAL_NAME] is already listed, else 0.
FIND_DUPLICATE_IMPORT:	push	bx	;@0BBFA
	push	si	;@0BBFB
	mov	si, word ptr ds:[IMPORT_LIST]	;@0BBFC
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BC00
	jmp	short @@2	;@0BC04
@@1:	mov	ax, 40h	;@0BC06
	mov	bx, word ptr es:[si+IM_INTERNAL]	;@0BC09
	cmp	bx, word ptr ds:[IMPORT_INTERNAL_NAME]	;@0BC0D
	je	@@3	;@0BC11
	mov	si, word ptr es:[si]	;@0BC13
@@2:	or	si, si	;@0BC16
	jne	@@1	;@0BC18
	xor	ax, ax	;@0BC1A
@@3:	pop	si	;@0BC1C
	pop	bx	;@0BC1D
	ret	;@0BC1E
; READ_DEF_OR_DEFAULTS: (start-up) the .DEF file step. Clear the .DEF state (768Ah, 21h bytes) and set
; PROTMODE_FLAG. Windows output without a .DEF file takes defaults (CODE_ATTRIBUTES 181h; DATA_ATTRIBUTES
; 81h and NE_PROGRAM_FLAGS 2, or for a DLL 3 and 8001h; heap 1000h, stack 1400h) with the warning
; M_NO_DEF_FILE. DOS output returns at once without a .DEF file, and sets NE_PROGRAM_FLAGS 2 with one.
; Then DEF_INIT, read the .DEF file named by DEF_FILE_LIST, if any, with READ_DEF_FILE (an error is
; FATAL, with the file name and line), DEF_FILL_DEFAULTS, and fill the hash table at 347Ah with FFFFh (formerly DEF_DEFAULTS).
READ_DEF_OR_DEFAULTS:	push	ds	;@0BC1F
	pop	es	;@0BC20
	mov	di, DEF_MODULE_KIND	;@0BC21
	mov	cx, 21h	;@0BC24
	xor	ax, ax	;@0BC27
	rep stosb	;@0BC29
	mov	byte ptr ds:[PROTMODE_FLAG], 1	;@0BC2B
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0BC30
	jne	@@3	;@0BC35
	cmp	word ptr ds:[DEF_FILE_LIST], 0	;@0BC37
	jne	@@4	;@0BC3C
	mov	word ptr ds:[CODE_ATTRIBUTES], 181h	;@0BC3E
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0BC44
	je	@@1	;@0BC49
	mov	word ptr ds:[DATA_ATTRIBUTES], 81h	;@0BC4B
	mov	word ptr ds:[NE_PROGRAM_FLAGS], 2	;@0BC51
	jmp	short @@2	;@0BC57
@@1:	mov	word ptr ds:[DATA_ATTRIBUTES], 3	;@0BC59
	mov	word ptr ds:[NE_PROGRAM_FLAGS], 8001h	;@0BC5F
@@2:	mov	word ptr ds:[DEF_HEAP_SIZE], 1000h	;@0BC65
	mov	word ptr ds:[DEF_STACK_SIZE], 1400h	;@0BC6B
	xor	ax, ax	;@0BC71
	push	ax	;@0BC73
	mov	ax, M_NO_DEF_FILE	;@0BC74
	push	ax	;@0BC77
	call WARNING	;@0BC78
	jmp	short @@4	;@0BC7B
@@3:	cmp	word ptr ds:[DEF_FILE_LIST], 0	;@0BC7D
	je	@@6	;@0BC82
	mov	word ptr ds:[NE_PROGRAM_FLAGS], 2	;@0BC84
@@4:	call	DEF_INIT	;@0BC8A
	mov	dx, word ptr ds:[DEF_FILE_LIST]	;@0BC8D
	and	dx, dx	;@0BC91
	je	@@5	;@0BC93
	push	ds	;@0BC95
	add	dx, 2	;@0BC96
	mov	ax, 3D00h	;@0BC99
ifdef	IDE
	les	bx, ds:[DATA_SEGMENT_PTR]	;+AFA9
else
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0BC9C
	mov	ds, word ptr [bx]	;@0BCA0
endif
	call	OPEN_FILE	;@0BCA2
	pop	ds	;@0BCA5
	mov	bx, ax	;@0BCA6
	push	bx	;@0BCA8
	call	READ_DEF_FILE	;@0BCA9
	pop	dx	;@0BCAC
	push	ax	;@0BCAD
	push	bx	;@0BCAE
	mov	bx, dx	;@0BCAF
ifdef	IDE
	push	cx	;+AFBC
	push	bx	;+AFBD
	OUTCALL	IDE_CLOSE	;+AFBE
	pop	cx	;+AFD4
else
	call	CLOSE_FILE	;@0BCB1
endif
	pop	bx	;@0BCB4
	pop	ax	;@0BCB5
	and	ax, ax	;@0BCB6
	jne	@@7	;@0BCB8
@@5:	call	DEF_FILL_DEFAULTS	;@0BCBA
	push	ds	;@0BCBD
	pop	es	;@0BCBE
	mov	di, DEF_HASH_TABLE	;@0BCBF
	mov	cx, INPUT_BUFFER_SIZE	;@0BCC2
	shr	cx, 1	;@0BCC5
	mov	ax, 0FFFFh	;@0BCC7
	rep stosw	;@0BCCA
@@6:	ret	;@0BCCC
@@7:	push	cx	;@0BCCD
	mov	si, word ptr ds:[DEF_FILE_LIST]	;@0BCCE
	add	si, 2	;@0BCD2
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0BCD5
	mov	ds, word ptr [bx]	;@0BCD9
	push	ds	;@0BCDB
	push	si	;@0BCDC
	mov	ds, word ptr TABLES_SEGMENT	;@0BCDD
	mov	bx, 6	;@0BCE2
	push	bx	;@0BCE5
	push	ax	;@0BCE6
	call FATAL	;@0BCE7
; RESOLVE_EXPORTS: (a phase of LINK, NE output) find each export's symbol: unless EX_FLAGS already
; has 80h (EXPDEF), hash its entry name and look up its internal name (case per CASE_SENSITIVE_EXPORTS);
; store EX_SYMBOL and EX_NAME_ENTRY, set EX_FLAGS 80h, mark the symbol exported and referenced (81h), and
; make a not yet needed library module (MD_LINK_ORDER 1) linked (0). An internal name with no symbol
; gets the warning M_EXPORT_NOT_PUBLIC; it, and a second export of one symbol, are dropped (EX_ORDINAL
; FFFFh) (formerly EXPORT_NON_PUBLIC).
RESOLVE_EXPORTS:	mov	di, word ptr ds:[EXPORT_LIST]	;@0BCEA
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BCEE
	jmp	@@6	;@0BCF2
@@1:	mov	dl, byte ptr es:[di+EX_FLAGS]	;@0BCF5
	mov	bx, word ptr es:[di+EX_INTERNAL]	;@0BCF9
	mov	cx, word ptr es:[di+EX_NAME]	;@0BCFD
	test	dl, 80h	;@0BD01
	jne	@@3	;@0BD04
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0BD06
	mov	si, cx	;@0BD0A
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0BD0C
	xor	ax, ax	;@0BD10
	cmp	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0	;@0BD12
	je	@@2	;@0BD17
	inc	ax	;@0BD19
@@2:	push	word ptr ds:[CASE_SENSITIVE]	;@0BD1A
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@0BD1E
	push	bx	;@0BD21
	xor	ah, ah	;@0BD22
	call	HASH_NAME	;@0BD24
	pop	si	;@0BD27
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0BD28
	push	bx	;@0BD2C
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0BD2D
	xor	ah, ah	;@0BD31
	mov	byte ptr ds:[HASH_LOOKUP_MODE], 2	;@0BD33
	push	si	;@0BD38
	call	HASH_NAME	;@0BD39
	pop	si	;@0BD3C
	pop	cx	;@0BD3D
	pop	ax	;@0BD3E
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@0BD3F
	mov	byte ptr ds:[HASH_LOOKUP_MODE], 0FFh	;@0BD42
	jb	@@8	;@0BD47
	mov	bx, word ptr es:[bx]	;@0BD49
@@3:	cmp	bx, -1	;@0BD4C
	je	@@8	;@0BD4F
	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BD51
	mov	word ptr es:[di+EX_SYMBOL], bx	;@0BD55
	mov	word ptr es:[di+EX_NAME_ENTRY], cx	;@0BD59
	or	byte ptr es:[di+EX_FLAGS], 80h	;@0BD5D
	push	bx	;@0BD62
	and	bx, 3	;@0BD63
	shl	bx, 1	;@0BD66
	shl	bx, 1	;@0BD68
	shl	bx, 1	;@0BD6A
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@0BD6C
	pop	bx	;@0BD70
	test	byte ptr es:[bx+SY_FLAGS], 80h	;@0BD71
	jne	@@9	;@0BD76
	or	byte ptr es:[bx+SY_FLAGS], 81h	;@0BD78
	mov	bx, word ptr es:[bx+SY_MODULE]	;@0BD7D
	push	bx	;@0BD81
	and	bx, 3	;@0BD82
	shl	bx, 1	;@0BD85
	shl	bx, 1	;@0BD87
	shl	bx, 1	;@0BD89
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@0BD8B
	pop	bx	;@0BD8F
	cmp	word ptr es:[bx+MD_LINK_ORDER], 1	;@0BD90
	jne	@@4	;@0BD95
	dec	word ptr es:[bx+MD_LINK_ORDER]	;@0BD97
@@4:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BD9B
@@5:	mov	di, word ptr es:[di]	;@0BD9F
@@6:	or	di, di	;@0BDA2
	je	@@7	;@0BDA4
	jmp	@@1	;@0BDA6
@@7:	ret	;@0BDA9
@@8:	push	ax	;@0BDAA
	push	bx	;@0BDAB
	push	cx	;@0BDAC
	push	dx	;@0BDAD
	push	si	;@0BDAE
	push	di	;@0BDAF
	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@0BDB0
	push	ds	;@0BDB4
	mov	di, MESSAGE_NAME_1	;@0BDB5
	push	di	;@0BDB8
	push	es	;@0BDB9
	push	si	;@0BDBA
	call	PSTRING_TO_ASCIZ	;@0BDBB
	push	ds	;@0BDBE
	mov	si, MESSAGE_NAME_1	;@0BDBF
	push	si	;@0BDC2
	mov	ax, 4	;@0BDC3
	push	ax	;@0BDC6
	mov	ax, M_EXPORT_NOT_PUBLIC	;@0BDC7
	push	ax	;@0BDCA
	call WARNING	;@0BDCB
	pop	di	;@0BDCE
	pop	si	;@0BDCF
	pop	dx	;@0BDD0
	pop	cx	;@0BDD1
	pop	bx	;@0BDD2
	pop	ax	;@0BDD3
@@9:	LOADTAB	es, <DEF_RECORD_POOL_SEG>	;@0BDD4
	mov	word ptr es:[di+EX_ORDINAL], 0FFFFh	;@0BDD8
	jmp	@@5	;@0BDDE
; FORMAT: a small printf: format string and arguments into a buffer.
ifdef	IDE
	include	IDELINK.INC	; the linker's side towards the IDE
FORMAT:	pop	ax	;+B5F6
	pop	dx	;+B5F7
	push	bp	;+B5F8
	mov	bp, sp	;+B5F9
else
FORMAT:	pop	ax	;@0BDE0
	pop	dx	;@0BDE1
	push	bp	;@0BDE2
	mov	bp, sp	;@0BDE3
endif
	sub	sp, 6	;@0BDE5
	push	ds	;@0BDE8
	mov	word ptr [bp+FMT_RETURN_IP], ax	;@0BDE9
	mov	word ptr [bp+FMT_RETURN_CS], dx	;@0BDEC
	mov	word ptr [bp+FMT_ARG_OFFSET], 0Ah	;@0BDEF
	les	di, dword ptr [bp+FMT_DEST]	;@0BDF4
	lds	si, dword ptr [bp+FMT_FORMAT]	;@0BDF7
@@1:	lodsb	;@0BDFA
	cmp	al, 0	;@0BDFB
	je	@@8	;@0BDFD
	cmp	al, 25h	;@0BDFF
	je	@@2	;@0BE01
	stosb	;@0BE03
	jmp	@@1	;@0BE04
@@2:	lodsb	;@0BE06
	cmp	al, 73h	;@0BE07
	je	@@3	;@0BE09
	cmp	al, 64h	;@0BE0B
	je	@@6	;@0BE0D
	cmp	al, 78h	;@0BE0F
	je	@@7	;@0BE11
	jmp	@@1	;@0BE13
@@3:	push	ds	;@0BE15
	push	si	;@0BE16
	mov	si, word ptr [bp+FMT_ARG_OFFSET]	;@0BE17
	mov	ax, word ptr [bp+si+2]	;@0BE1A
	mov	ds, ax	;@0BE1D
	mov	si, word ptr [bp+si]	;@0BE1F
@@4:	lodsb	;@0BE21
	cmp	al, 0	;@0BE22
	je	@@5	;@0BE24
	stosb	;@0BE26
	jmp	@@4	;@0BE27
@@5:	pop	si	;@0BE29
	pop	ds	;@0BE2A
	add	word ptr [bp+FMT_ARG_OFFSET], 4	;@0BE2B
	jmp	@@1	;@0BE2F
@@6:	push	ds	;@0BE31
	push	si	;@0BE32
	mov	si, word ptr [bp+FMT_ARG_OFFSET]	;@0BE33
	mov	si, word ptr [bp+si]	;@0BE36
	push	ds	;@0BE38
	push	es	;@0BE39
	pop	ds	;@0BE3A
	call	PUT_DECIMAL	;@0BE3B
	pop	ds	;@0BE3E
	pop	si	;@0BE3F
	pop	ds	;@0BE40
	add	word ptr [bp+FMT_ARG_OFFSET], 2	;@0BE41
	jmp	@@1	;@0BE45
@@7:	push	ds	;@0BE47
	push	si	;@0BE48
	mov	si, word ptr [bp+FMT_ARG_OFFSET]	;@0BE49
	mov	ax, word ptr [bp+si]	;@0BE4C
	push	ds	;@0BE4E
	push	es	;@0BE4F
	pop	ds	;@0BE50
	call	HEX_WORD	;@0BE51
	pop	ds	;@0BE54
	pop	si	;@0BE55
	pop	ds	;@0BE56
	add	word ptr [bp+FMT_ARG_OFFSET], 2	;@0BE57
	jmp	@@1	;@0BE5B
@@8:	mov	al, 0	;@0BE5D
	stosb	;@0BE5F
	mov	bx, word ptr [bp+FMT_RETURN_IP]	;@0BE60
	mov	cx, word ptr [bp+FMT_RETURN_CS]	;@0BE63
	mov	ax, word ptr [bp+FMT_ARG_OFFSET]	;@0BE66
	add	ax, bp	;@0BE69
	pop	ds	;@0BE6B
	mov	sp, bp	;@0BE6C
	pop	bp	;@0BE6E
	mov	sp, ax	;@0BE6F
	push	cx	;@0BE71
	push	bx	;@0BE72
	retf	;@0BE73
; MESSAGE_TEXT: the far address (DX:AX) of message number [bp+MT_NUMBER] in TLDATA's table.
MESSAGE_TEXT:	push	bp	;@0BE74
	mov	bp, sp	;@0BE75
	push	es	;@0BE77
	push	bx	;@0BE78
ifndef	IDE
ifdef	TLINKX
	mov	dx, 0E7h	; TLDATA's selector	;=0BB89
else
	mov	dx, seg MESSAGE_TABLE	;@0BE79
endif
endif
ifdef	IDE
	mov	ax, seg MESSAGE_TABLE	;+B68F
else
	mov	ax, offset MESSAGE_TABLE	;@0BE7C
endif
ifdef	IDE
	push	ax	;+B692
	mov	ax, offset MESSAGE_TABLE	;+B693
	push	ax	;+B696
	OUTCALL	OVR_ENSURE_IMAGE_LOADED	;+B697
	mov	ds, TABLES_SEGMENT	;+B6AD
endif
	mov	es, dx	;@0BE7F
	mov	bx, word ptr [bp+MT_NUMBER]	;@0BE81
	shl	bx, 1	;@0BE84
	add	bx, ax	;@0BE86
	mov	ax, word ptr es:[bx]	;@0BE88
	pop	bx	;@0BE8B
	pop	es	;@0BE8C
	pop	bp	;@0BE8D
	ret	2	;@0BE8E
; FATAL, ERROR, WARNING: report message number [sp+2] as "Fatal:", "Error:" or "Warning:", formatted with
; the arguments after [sp+4] (their byte count), which the call removes; " in module ..." is added when
; MESSAGE_IN_MODULE is 1. An error sets the exit code to 1, and a fatal error ends the link (FAIL_EXIT).
FATAL:	mov	ax, 4	;@0BE91
	jmp	short REPORT	;@0BE94
; ERROR: report the message as an error.
ERROR:	mov	ax, 1	;@0BE96
	jmp	short REPORT	;@0BE99
; WARNING: report the message as a warning.
WARNING:	mov	ax, 0	;@0BE9B
	jmp	short REPORT	;@0BE9E
; REPORT: the common part of FATAL, ERROR and WARNING (AX: 4, 1 or 0).
REPORT:	pop	dx	;@0BEA0
	push	bp	;@0BEA1
	mov	bp, sp	;@0BEA2
	sub	sp, 0Ch	;@0BEA4
	push	ds	;@0BEA7
	push	bx	;@0BEA8
	push	si	;@0BEA9
	push	di	;@0BEAA
	mov	word ptr [bp+RPT_SEVERITY], ax	;@0BEAB
	mov	word ptr [bp+RPT_RETURN], dx	;@0BEAE
	call	CONSOLE_ON	;@0BEB1
ifdef	IDE
	mov	word ptr ds:[MESSAGE_KIND], 0	;+B6E7
endif
	cmp	word ptr [bp+RPT_SEVERITY], 1	;@0BEB4
	jne	@@1	;@0BEB8
	mov	byte ptr ds:[EXIT_CODE], 1	;@0BEBA
	call	PUT_INLINE	;@0BEBF
	db	7, 'Error: '	;@0BEC2
	jmp	short @@3	;@0BECA
@@1:	cmp	word ptr [bp+RPT_SEVERITY], 0	;@0BECC
	jne	@@2	;@0BED0
ifdef	IDE
	mov	word ptr ds:[MESSAGE_KIND], 1	;+B70B
endif
	call	PUT_INLINE	;@0BED2
	db	9, 'Warning: '	;@0BED5
	jmp	short @@3	;@0BEDF
@@2:	call	PUT_INLINE	;@0BEE1
	db	7, 'Fatal: '	;@0BEE4
@@3:	mov	word ptr ds:[OUTPUT_POINTER], di	;@0BEEC
	mov	ax, word ptr [bp+RPT_MESSAGE]	;@0BEF0
	push	ax	;@0BEF3
	call	MESSAGE_TEXT	;@0BEF4
	mov	word ptr [bp+RPT_TEXT_OFF], ax	;@0BEF7
	mov	word ptr [bp+RPT_TEXT_SEG], dx	;@0BEFA
	sub	sp, word ptr [bp+RPT_ARG_BYTES]	;@0BEFD
	lea	si, [bp+RPT_ARGS]	;@0BF00
	mov	di, sp	;@0BF03
	mov	ax, ss	;@0BF05
	mov	ds, ax	;@0BF07
	mov	es, ax	;@0BF09
	mov	cx, word ptr [bp+RPT_ARG_BYTES]	;@0BF0B
	rep movsb	;@0BF0E
	mov	ds, word ptr TABLES_SEGMENT	;@0BF10
	push	word ptr [bp+RPT_TEXT_SEG]	;@0BF15
	push	word ptr [bp+RPT_TEXT_OFF]	;@0BF18
	push	ds	;@0BF1B
	mov	ax, MESSAGE_LINE	;@0BF1C
	push	ax	;@0BF1F
	push	cs	;@0BF20
	call	FORMAT	;@0BF21
	push	ds	;@0BF24
	mov	ax, MESSAGE_LINE	;@0BF25
	push	ax	;@0BF28
	call	PUT_FAR_STRING	;@0BF29
	cmp	word ptr ds:[MESSAGE_IN_MODULE], 1	;@0BF2C
	jne	@@4	;@0BF31
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@0BF33
	call	PUT_INLINE	;@0BF37
	db	0Bh, ' in module '	;@0BF3A
	call	PUT_MODULE_NAME	;@0BF46
	mov	word ptr ds:[OUTPUT_POINTER], di	;@0BF49
@@4:	mov	di, word ptr ds:[OUTPUT_POINTER]	;@0BF4D
	call	END_MESSAGE	;@0BF51
ifdef	IDE
	sub	sp, word ptr [bp+4]	;+B793
	lea	si, [bp+6]	;+B796
	mov	di, sp	;+B799
	mov	ax, ss	;+B79B
	mov	ds, ax	;+B79D
	mov	es, ax	;+B79F
	mov	cx, word ptr [bp+4]	;+B7A1
	rep	movsb	;+B7A4
	mov	ds, TABLES_SEGMENT	;+B7A6
	mov	ax, word ptr [bp+2]	;+B7AB
	mov	cx, word ptr [bp+4]	;+B7AE
	call	SHOW_MESSAGE	;+B7B1
endif
	mov	word ptr ds:[MESSAGE_IN_MODULE], 0FFFFh	;@0BF54
	cmp	word ptr [bp+RPT_SEVERITY], 4	;@0BF5A
	jne	@@5	;@0BF5E
	call	FAIL_EXIT	;@0BF60
@@5:	pop	di	;@0BF63
	pop	si	;@0BF64
	pop	bx	;@0BF65
	pop	ds	;@0BF66
	mov	dx, word ptr [bp+RPT_RETURN]	;@0BF67
	mov	ax, word ptr [bp+RPT_ARG_BYTES]	;@0BF6A
	add	ax, 6	;@0BF6D
	add	ax, bp	;@0BF70
	mov	sp, bp	;@0BF72
	pop	bp	;@0BF74
	mov	sp, ax	;@0BF75
	push	dx	;@0BF77
	ret	;@0BF78
ifndef	IDE
	db	0, 0, 0, 0, 0, 0, 0, 0B8h, 2Fh, 0, 0CBh, 0, 0, 0, 0, 0, 0, 0, 0	;@0BF79
	db	0, 0, 0, 0
endif
ifdef	TLINKX
CORE_TEXT	ends
else
CODE0	ends
endif
ifndef	TLINKX
ifdef	IDE
	end
else
	end	start
endif
endif
