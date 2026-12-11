	.286p
	locals
; TLINK's tables: the variables of the segment DS points at (selector 1D7h, see DATA_SEGMENT),
; by offset, with TLINK.EXE's names (../../../../tlink/src/core/TLINK.ASM). Most sit 2 bytes
; higher than in TLINK.EXE, and the buffers from 5540h on are moved. Code that reaches them
; through ES uses the same names.
TLBSS_SIZE	equ	0B8C0h	; size of the variables in TLINK's tables; TABLE_ALLOC hands out the rest
TABLES_SIZE	equ	0FCD8h	; size of TLINK's tables (selector 1D7h: its limit in tools/tlinkx_ovy.py's descriptors must match)
PSP_SEGMENT	equ	0h	; Segment of the PSP, whose command tail GET_CHAR reads.
CMDLINE_TAIL_OFFSET	equ	2h	; Offset of the command tail length byte in the PSP, set to 80h.
MEMORY_TOP_SEGMENT	equ	4h	; Segment just past the memory DOS gave TLINK, from PSP word 2.
HEAP_PARAGRAPHS	equ	6h	; Paragraphs free above the tables for the heap.
EXT_MEMORY_ENABLED	equ	8h	; Use extended memory for swapping, set by /yx (or /yx+), off by default (SET_DEFAULTS); cleared by /yx-.
EMS_ENABLED	equ	9h	; Use expanded memory for swapping, set by /ye and on by default.
TABLE_ALLOC_PTR	equ	0Eh	; Next free byte in TLINK's tables, advanced by TABLE_ALLOC.
TABLE_ALLOC_LIMIT	equ	10h	; Highest offset TABLE_ALLOC may use in the tables segment.
EXIT_CODE	equ	12h	; Exit code given to DOS at the end, set to 1 after errors.
MAP_FILE_WANTED	equ	13h	; Write a map file with its segment list; cleared by /x.
MAP_PUBLICS_WANTED	equ	14h	; List the publics in the map file, set by /m and /s.
MAP_DETAILED_SEGMENTS	equ	15h	; Write the detailed segment map, set by /s.
DEBUG_INFO_WANTED	equ	16h	; Debug information is to be written, from /v or a debug request in the file lists.
KEEP_DEBUG_RECORDS	equ	17h	; Process debug COMENT and LINNUM records this pass, copied from /v.
HONOR_DOSSEG	equ	18h	; Obey the DOSSEG comment class 9Eh; /D- clears it.
NEW_EXE_OUTPUT	equ	19h	; Output is a Windows new executable rather than a DOS image.
USE32_OFFSET_EXTRA	equ	1Ah	; 2 under /3 else 0, extra offset bytes.
USE32_DWORD_EXTRA	equ	1Ch	; 4 under /3 else 0, twice USE32_OFFSET_EXTRA.
HEAP_BANKS_STARTED	equ	1Eh	; Set to 1 once INIT_MEMORY started the heap, so SHUTDOWN frees EMS and extended memory.
RESPONSE_FILE_HANDLE	equ	20h	; Handle of the open TLINK.CFG or response file, FFFFh when reading the command line.
MAP_FILE_HANDLE	equ	22h	; Handle of the map file.
OUTPUT_FILE_HANDLE	equ	24h	; Handle of the output executable, FFFFh when none is open.
INPUT_FILE_HANDLE	equ	26h	; Handle of the object or library file being read, FFFFh when none.
END_OF_INPUT	equ	118h	; A semicolon ended the command, so GET_CHAR only returns commas.
LINE_CONTINUED	equ	119h	; A plus sign continues the field on the next line.
RESPONSE_CHAR_BUFFER	equ	11Ah	; One byte buffer for reading the response file a character at a time.
NAME_HAS_EXTENSION	equ	11Bh	; The current file name has a dot after its last backslash.
PUSHED_BACK_CHAR	equ	11Ch	; Character pushed back for GET_CHAR, FFh when empty.
IN_OVERLAY_PARENS	equ	11Dh	; An opening parenthesis followed /o, so names run to the closing one.
OUTPUT_IN_PROGRESS	equ	11Eh	; FFh while the output is being written, so CTRL_BREAK_HANDLER deletes it.
OUTPUT_EXT_DEFAULTED	equ	11Fh	; The output name got its default extension, so SET_OUTPUT_EXTENSION may change it.
MAP_LINE_NUMBERS	equ	121h	; Put source line numbers in the map file, set by /l.
CASE_SENSITIVE	equ	122h	; Lower case is significant in symbols, set by /c.
INIT_ALL_SEGMENTS	equ	123h	; Initialize all segments in the image, set by /i.
WARN_DUPLICATE_SYMBOLS	equ	124h	; Warn about duplicate symbols in libraries, set by /d.
NO_DEFAULT_LIBRARIES	equ	125h	; Ignore default library records, set by /n.
FULL_DEBUG_OPTION	equ	126h	; Full symbolic debug information asked for with /v.
USE32_PROCESSING	equ	127h	; 32 bit processing enabled by /3.
PACK_CODE_SEGMENTS	equ	128h	; Pack code segments, from /P; only kept for Windows output.
CASE_SENSITIVE_EXPORTS	equ	129h	; Exports and imports are case sensitive, set by /C.
OUTPUT_PLATFORM	equ	12Ah	; Target from /T: 1 DOS, 2 Windows, 3 and 4 the o and p kinds.
OUTPUT_FILE_KIND	equ	12Bh	; Output kind: 1 COM, 2 EXE, 3 DLL.
NO_STACK_WARNING_OFF	equ	12Ch	; When 1, WRITE_EXE_HEADER skips the no stack warning.
OPTION_Z2	equ	12Fh	; Set by the undocumented /Z2 option: debug information as DH_VERSION 209h (not 300h), an extension written 14h bytes shorter, and COMENT class EEh records skipped.
DATA_SEGMENT_PTR	equ	134h	; Far pointer to the word DATA_SEGMENT in the core, FFFFh until set.
OBJ_FILE_LIST	equ	138h	; List of object file names from the first command field.
OUTPUT_NAME_LIST	equ	13Ah	; List holding the output file name.
MAP_NAME_LIST	equ	13Ch	; List holding the map file name.
LIBRARY_LIST	equ	13Eh	; List of library file names.
DEF_FILE_LIST	equ	140h	; List holding the module definition file name, 0 when none.
LIB_SEARCH_PATHS	equ	142h	; Library search paths given with /L.
PACK_CODE_LIMIT	equ	144h	; Size limit for packed code segments, /P=size, default 2000h.
NE_SEGMENT_ALIGNMENT	equ	146h	; New executable segment alignment from /A, default 200h.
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
FIRST_OVERLAY_SEGMENT	equ	404h	; Frame entry (pool 79Ch) of the first overlay, set by ASSIGN_FRAMES; FFFFh with no overlays.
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
BUILTIN_NAMES_SLOT	equ	482h	; TLINKX only: selector 197h, stored by LINK beside DS and CS (by the descriptor table, the data at image 10F30h, BUILTIN_NAME_TEXT; meaning inferred).
IMAGE_LAST_PAGE	equ	484h	; Highest page made of the output image, as page*2 (the image end is this *4000h plus IMAGE_LAST_PAGE_BYTES); FFFFh before any page is made.
IMAGE_LAST_PAGE_BYTES	equ	486h	; Bytes used in the last 2000h byte page of the output image.
OVERLAYS_PRESENT	equ	488h	; Set to 1 when an overlay segment is found, so overlay classes and __OvrPrepare are checked.
MAX_MODULE_SCOPES	equ	48Ah	; Largest count of COMENT E5h scope records in any one module, sizes a debug pool.
MAX_MODULE_CORRELATIONS	equ	48Ch	; Largest count of line number correlations in any one module, sizes a debug pool.
MAX_MODULE_LOCALS	equ	48Eh	; Largest count of locals in any one module, kept by E5_END from 367h.
SYMBOL_ENTRY_SIZE	equ	490h	; Size in bytes of one symbol entry in the symbol pool.
DEBUG_TYPES_TOTAL	equ	492h	; Running total of debug type entries counted from COMENT E3h records in pass 1.
MODULE_NESTING	equ	494h	; Zero between modules; THEADR decrements it and MODEND increments it.
CURRENT_LIBRARY_ENTRY	equ	496h	; Pointer to the 14 byte list entry of the library being processed, 0 when none.
RELOCATION_ITEM	equ	498h	; Offset word of the 4 byte EXE relocation item written to the relocation table.
EXE_HEADER	equ	49Ch	; Start of the EXE header written to the output, its MZ signature word.
EXE_LAST_PAGE_BYTES	equ	49Eh	; EXE header field: bytes in the last 512 byte page.
EXE_PAGE_COUNT	equ	4A0h	; EXE header field: file size in 512 byte pages.
EXE_RELOC_COUNT	equ	4A2h	; EXE header field: number of relocation items.
EXE_HEADER_PARAS	equ	4A4h	; EXE header field: header size in paragraphs.
EXE_MIN_ALLOC	equ	4A6h	; EXE header field: minimum extra paragraphs needed.
EXE_MAX_ALLOC	equ	4A8h	; EXE header field: maximum extra paragraphs, set to FFFFh.
EXE_INITIAL_SS	equ	4AAh	; EXE header field: initial stack segment.
EXE_INITIAL_SP	equ	4ACh	; EXE header field: initial stack pointer.
EXE_HEADER_CHECKSUM	equ	4AEh	; EXE header field: checksum, left at zero.
EXE_INITIAL_IP	equ	4B0h	; EXE header field: initial IP, the start address offset from MODEND.
EXE_INITIAL_CS	equ	4B2h	; EXE header field: initial CS, FFFFh while no start address is known.
EXE_RELOC_TABLE_OFFSET	equ	4B4h	; EXE header field: file offset of the relocation table, 3Eh.
EXE_OVERLAY_NUMBER	equ	4B6h	; EXE header field: overlay number, zero.
EXE_TLINK_MARKER	equ	4B8h	; Word 1 that TLINK puts after the standard EXE header fields.
EXE_TLINK_SIGNATURE	equ	4BAh	; TLINK signature bytes FBh 30h 'jr' in the EXE header.
DEBUG_NAMES_POOL_SIZE	equ	4DEh	; Debug header field: total size of the names pool, a doubleword.
DEBUG_NAMES_COUNT	equ	4E2h	; Debug header field: number of names, also the last name number given.
DEBUG_TYPES_COUNT	equ	4E4h	; Debug header field: number of types.
DEBUG_MEMBERS_COUNT	equ	4E6h	; Debug header field: number of member entries written.
DEBUG_SYMBOLS_COUNT	equ	4E8h	; Debug header field: number of symbols.
DEBUG_GLOBALS_COUNT	equ	4EAh	; Debug header field: number of global symbols.
DEBUG_MODULES_COUNT	equ	4ECh	; Debug header field: number of linked modules (with or without debug information): counted by SUM_DEBUG_COUNTS, cleared there, counted again in pass 2 by P2_NEW_MODULE.
DEBUG_SCOPES_COUNT	equ	4F0h	; Debug header field: number of scopes.
DEBUG_LINES_COUNT	equ	4F2h	; Debug header field: number of line numbers.
DEBUG_SOURCE_FILES_COUNT	equ	4F4h	; Debug header field: number of source file entries, numbering the 6 byte entries.
DEBUG_SEGMENTS_COUNT	equ	4F6h	; Debug header field: number of 16 byte debug segment entries.
DEBUG_CORRELATIONS_COUNT	equ	4F8h	; Debug header field: number of line correlation entries.
DEBUG_EXTENSION_SIZE	equ	508h	; Debug header field: size of the header extension after the 30h byte header.
DEBUG_CLASSES_COUNT	equ	50Ah	; Debug header extension: number of C++ class entries.
DEBUG_PARENTS_COUNT	equ	50Ch	; Debug header extension: number of class parent list words.
DEBUG_OVERLOADS_COUNT	equ	510h	; Debug header extension: number of overload entries.
DEBUG_CLASSES_COPY	equ	514h	; Debug header extension: copy of the class count, nonzero when class data is present.
DEBUG_EE_TOTAL_SIZE	equ	516h	; Debug header extension: total of the COMENT EEh sizes of all modules.
DEBUG_INFO_SIZE	equ	518h	; Size of the debug information after the header, a doubleword.
MODULE_NAME	equ	52Ah	; Current module record: its name; the record starts here and is copied to the module entry.
MODULE_SEGMENT_BASE	equ	52Ch	; Current module: base of its 10 byte segment entries for segment indexes.
MODULE_EXTERN_BASE	equ	52Eh	; Current module: base of its 2 byte external index table.
MODULE_GROUP_BASE	equ	530h	; Current module: base of its 4 byte group index table.
MODULE_DEBUG_SCOPE_BASE	equ	532h	; Current module: first of its 17 byte debug scope entries in the table at 7AAh.
MODULE_LIBRARY_PAGE	equ	536h	; Current module: its page number in the library, 0 for an object file.
MODULE_RELOC_COUNT	equ	538h	; Current module: segment relocations counted in its non overlay segments.
MODULE_DEBUG_KIND	equ	53Ah	; Current module: debug information kind, 2 for line numbers, 4 for Borland debug records.
MODULE_IMPORT_ENTRY	equ	53Bh	; Import entry made by the last IMPDEF of a COMENT A0h record.
MODULE_SEGMENT_COUNT	equ	53Dh	; Current module: number of its segments, for checking segment indexes.
MODULE_NEW_OMF_FLAG	equ	53Fh	; Current module: bit 0 set by a COMENT A1h, copied to 411h in pass 2.
MODULE_TYPE_COUNT	equ	542h	; Current module: number of debug types, added to the types base.
MODULE_LINE_COUNT	equ	54Ch	; Current module: number of line numbers from its LINNUM records.
MODULE_SOURCE_FILES	equ	54Eh	; Current module: number of source file entries opened for its line numbers.
MODULE_DEBUG_SEGMENTS	equ	550h	; Current module: count of segment indexes newly marked in the bitmap at 18Ah.
MODULE_CORRELATIONS	equ	552h	; Current module: number of line correlations, counted at each segment change.
MODULE_CLASS_COUNT	equ	554h	; Current module: number of C++ classes from COMENT EDh.
MODULE_OVERLOAD_COUNT	equ	556h	; Current module: number of overload entries from COMENT EDh.
MODULE_COMPILER_FLAGS	equ	55Ah	; Current module: flag byte from COMENT EAh, bit 80h set by MODEND.
MODULE_EE_SIZE	equ	55Ch	; Current module: sizes summed from its COMENT EEh records.
MODULE_DEBUG_BLOCK_COUNT	equ	55Eh	; Count of the current module's entries in the debug table at segment 3B4h, sorted at module end and kept as a maximum in 3C6h.
OVERLAY_ENTRY_LOCATION	equ	662h	; Place of the current overlay entry, DI plus 3E8h, kept by OVERLAY_ENTRY_AT.
FBOV_DATA_SIZE	equ	668h	; Low word of the overlay data size in the FBOV header at 662h.
STUB_HEADER_INT3F	equ	672h	; First word of the 32 byte overlay stub header, the INT 3Fh opcode from 47Ch.
STUB_OVERLAY_FILE_POS	equ	676h	; Dword in the stub header: the overlay's offset in bytes from the first overlay (OVERLAY_STUB_FRAME); high word at 678h.
STUB_CODE_SIZE	equ	67Ah	; Size of the overlay's code in the stub header.
STUB_FIXUP_BYTES	equ	67Ch	; Bytes of relocations of the overlay, twice the relocation count, in the stub header.
STUB_ENTRY_COUNT	equ	67Eh	; Number of 5 byte stub entries following the stub header.
STUB_ENTRY_INT3F	equ	692h	; INT 3Fh opcode word of the 5 byte stub entry buffer.
STUB_ENTRY_OFFSET	equ	694h	; Offset of the public within the overlay in the stub entry buffer.
STUB_ENTRY_ZERO	equ	696h	; Last byte of the stub entry buffer, always zero.
SEGTABLE_ENT_FRAME	equ	697h	; Frame of the segment in the segment table entry buffer.
SEGTABLE_ENT_MAX_OFFSET	equ	699h	; End offset of the segment, its start nibble plus its size, in the segment table entry buffer.
SEGTABLE_ENT_FLAGS	equ	69Bh	; Flags of the segment table entry: 1 code or stub frame (kind 1, 2), 2 stub frame ending at 20h or later, 4 extra frame (kind FEh).
SEGTABLE_ENT_MIN_OFFSET	equ	69Dh	; Start offset of the segment in the segment table entry buffer.
NE_HEADER	equ	69Fh	; Start of the 40h byte new executable header, the NE signature.
NE_LINKER_VERSION	equ	6A1h	; Linker version byte of the NE header, set to 5.
NE_LINKER_REVISION	equ	6A2h	; Linker revision byte of the NE header, set to 0Ah.
NE_ENTRY_TABLE_OFFSET	equ	6A3h	; Offset of the entry table in the NE header.
NE_ENTRY_TABLE_LENGTH	equ	6A5h	; Length of the entry table in the NE header.
NE_FLAGS	equ	6ABh	; Program flags word of the NE header.
NE_AUTODATA_SEGMENT	equ	6ADh	; Number of the automatic data segment in the NE header.
NE_HEAP_SIZE	equ	6AFh	; Initial local heap size in the NE header.
NE_STACK_SIZE	equ	6B1h	; Stack size in the NE header.
START_IP	equ	6B3h	; Program start offset from MODEND, the NE header's initial IP.
START_CS	equ	6B5h	; Program start segment from MODEND, the NE header's initial CS.
INITIAL_SP	equ	6B7h	; Initial stack pointer, the NE header's SP word.
INITIAL_SS	equ	6B9h	; Initial stack segment, the NE header's SS word.
NE_SEGMENT_COUNT	equ	6BBh	; Number of output segments, counted as entries are numbered, the NE header's segment count.
NE_MODREF_COUNT	equ	6BDh	; Number of module references in the NE header.
NE_NONRES_NAMES_SIZE	equ	6BFh	; Size of the nonresident names table in the NE header.
NE_SEGMENT_TABLE_OFFSET	equ	6C1h	; Offset of the segment table in the NE header.
NE_RESOURCE_TABLE_OFFSET	equ	6C3h	; Offset of the resource table in the NE header.
NE_RESIDENT_NAMES_OFFSET	equ	6C5h	; Offset of the resident names table in the NE header.
NE_MODREF_TABLE_OFFSET	equ	6C7h	; Offset of the module reference table in the NE header.
NE_IMPORT_NAMES_OFFSET	equ	6C9h	; Offset of the imported names table in the NE header.
NE_NONRES_NAMES_OFFSET	equ	6CBh	; Low word of the nonresident names table's file offset in the NE header.
NE_MOVABLE_ENTRY_COUNT	equ	6CFh	; Number of movable entries in the NE header.
NE_ALIGNMENT_SHIFT	equ	6D1h	; Segment alignment shift from the A option, stored in the NE header.
NE_RESOURCE_SEG_COUNT	equ	6D3h	; Number of resource segments in the NE header, zero.
NE_TARGET_OS	equ	6D5h	; Target operating system byte of the NE header.
IMPORT_ENTRY_NAME	equ	6DFh	; Name of the entry in its module, first word of the 12 byte import record.
IMPORT_MODULE_NAME	equ	6E1h	; Name entry of the module an import comes from, or the export's name.
IMPORT_ORDINAL	equ	6E3h	; Ordinal of the import or export, zero when it is by name.
IMPORT_FLAGS	equ	6E5h	; Word of the import record always cleared before NEW_IMPORT.
IMPORT_SYMBOL	equ	6E7h	; Internal name entry of the import, whose symbol is marked imported.
NE_SEG_FILE_SECTOR	equ	6EBh	; File place in alignment units of the NE segment table entry being built.
NE_SEG_FILE_LENGTH	equ	6EDh	; Length in the file of the NE segment table entry being built.
NE_SEG_FLAGS	equ	6EFh	; Flags of the NE segment table entry being built.
NE_SEG_MIN_ALLOC	equ	6F1h	; Minimum allocation size of the NE segment table entry being built.
OVL_ENTRY_TYPE	equ	6F3h	; Type byte of the entry record passed to OVERLAY_ENTRY, from the fixup location or 5.
OVL_ENTRY_FLAGS	equ	6F4h	; Flags byte of the entry record passed to OVERLAY_ENTRY.
OVL_ENTRY_LOCATION	equ	6F5h	; Place of the fixup, DI plus 3E8h, in the entry record.
OVL_ENTRY_TARGET	equ	6F7h	; Target segment or overlay name index of the entry record.
OVL_ENTRY_OFFSET	equ	6F9h	; Target offset of the entry record.
NAME_POOL_TOP	equ	716h	; Next free offset in the first pool of the name list whose records start at 712h.
NAME_POOL_SEGMENTS	equ	718h	; Segments of the four name pools, eight bytes apart, picked by the low two bits of a name entry.
NAME_LIST_CURRENT_POOL	equ	71Ah	; Pool record the name list currently allocates from.
MODULE_POOLS	equ	734h	; Pool records of the module list, four of eight bytes each.
MODULE_POOL_TOP	equ	736h	; Next free offset in the first module pool, used as the current module handle.
MODULE_POOL_SEGMENTS	equ	738h	; Segments of the four module pools, eight bytes apart, picked by the low two bits of a module entry.
MODULE_LIST_CURRENT_POOL	equ	73Ah	; Pool record the module list currently allocates from.
MODULE_POOL1_FREE	equ	73Eh	; Free offset of the module table's second pool, starting at 1 so the low bits of a reference name the pool.
MODULE_POOL1_BASE	equ	742h	; Second module pool's link back to the module table's first pool record 732h.
MODULE_POOL2_FREE	equ	746h	; Free offset of the module table's third pool, starting at 2.
MODULE_POOL2_BASE	equ	74Ah	; Third module pool's link back to the first pool record 732h.
MODULE_POOL3_FREE	equ	74Eh	; Free offset of the module table's fourth pool, starting at 3.
MODULE_POOL3_BASE	equ	752h	; Fourth module pool's link back to the first pool record 732h.
SYMBOL_POOL0_FREE	equ	756h	; Free offset of the symbol table's first pool, starting at 0.
SYMBOL_POOL_SEGS	equ	758h	; Segments of the four symbol pools, 8 bytes apart, indexed by a symbol reference's low two bits times 8.
SYMBOL_POOL_CURRENT	equ	75Ah	; The symbol pool record that ALLOC_SYMBOL allocates from now, which moves on when a pool fills.
SYMBOL_POOL1_FREE	equ	75Eh	; Free offset of the symbol table's second pool, starting at 1.
SYMBOL_POOL1_BASE	equ	762h	; Second symbol pool's link back to the first pool record 752h.
SYMBOL_POOL2_FREE	equ	766h	; Free offset of the symbol table's third pool, starting at 2.
SYMBOL_POOL2_BASE	equ	76Ah	; Third symbol pool's link back to the first pool record 752h.
SYMBOL_POOL3_FREE	equ	76Eh	; Free offset of the symbol table's fourth pool, starting at 3.
SYMBOL_POOL3_BASE	equ	772h	; Fourth symbol pool's link back to the first pool record 752h.
SEGDEF_TABLE_END	equ	776h	; End of the used part of the 10-byte segment definition table holding name, class, length and attributes.
SEGDEF_TABLE_SEG	equ	778h	; Segment of the segment definition table with name, class, length (+6) and attributes (+9).
SEGMENT_TABLE_END	equ	77Eh	; End of the used part of the 10-byte segment pool that ALLOC_SEGMENT_ENTRY fills, parallel to the definitions.
SEGMENT_TABLE_SEG	equ	780h	; Segment of the segment pool holding frame, address and the mark byte (+9).
EXTERN_TABLE_LIMIT	equ	784h	; Allocated size of the externals table, checked before appending.
EXTERN_TABLE_END	equ	786h	; End of the used part of the externals table of symbol references, one word per external index.
EXTERN_TABLE_SEG	equ	788h	; Segment of the externals table indexed from the module's first external.
LNAMES_TABLE_END	equ	78Eh	; End of the current module's LNAMES table, cleared at each THEADR.
LNAMES_TABLE_SEG	equ	790h	; Segment of the module's LNAMES table of name entries indexed by name index.
MODULE_GROUPS_END	equ	796h	; End of the used part of the GRPDEF table of the modules' groups.
MODULE_GROUPS_SEG	equ	798h	; Segment of the GRPDEF table indexed from the module's first group.
GROUP_TABLE_END	equ	79Eh	; End of the used part of the 14h-byte group and frame entry pool.
GROUP_TABLE_SEG	equ	7A0h	; Segment of the 14h-byte group and frame entry pool from ALLOC_GROUP_ENTRY.
COMMUNAL_LIST_LIMIT	equ	7A4h	; Allocated size of the 12-byte communal definition records.
COMMUNAL_LIST_END	equ	7A6h	; End of the used part of the communal definition records, cleared after ALLOCATE_COMMUNALS.
COMMUNAL_LIST_SEG	equ	7A8h	; Segment of the 12-byte per module records linked from a symbol's +0Ah.
DEBUG_SCOPE_TABLE_END	equ	7AEh	; End of the used part of the 17-byte debug scope table.
DEBUG_SCOPE_TABLE_SEG	equ	7B0h	; Segment of the 17-byte debug scope table searched by FIND_DEBUG_SCOPE.
PAIR_TABLE_END	equ	7B6h	; End of the used part of the 4-byte name and value pair table.
PAIR_TABLE_SEG	equ	7B8h	; Segment of the 4-byte name and value pair table.
SORT_LIST_END	equ	7BEh	; End of the sort list (pool 7BCh) of 2-byte entries: segment entries during the layout, then the public symbol entries BUILD_PUBLIC_LIST puts there.
SORT_LIST_SEG	equ	7C0h	; Segment of the sort list (pool 7BCh): segment entries during the layout, then public symbol entries (BUILD_PUBLIC_LIST).
MODREF_TABLE_SIZE	equ	7C6h	; Size in bytes of the NE module reference table.
IMPORT_NAMES_END	equ	7CEh	; End of the used part of the 6-byte imported names table.
IMPORT_NAMES_SEG	equ	7D0h	; Segment of the 6-byte imported names table.
ENTRY_TABLE_SIZE	equ	7D6h	; Size in bytes of the NE entry table being built.
ENTRY_TABLE_SEG	equ	7D8h	; Segment of the NE entry table pool.
RESIDENT_NAMES_SIZE	equ	7DEh	; Size in bytes of the NE resident names table.
NONRESIDENT_NAMES_SIZE	equ	7E6h	; Size in bytes of the NE non resident names table.
PACK_SIZE_TABLE_END	equ	7EEh	; End of the 6-byte table of segment sizes kept when code packing /P is on.
PACK_SIZE_TABLE_SEG	equ	7F0h	; Segment of the 6-byte segment and size table used for code packing.
EXPORT_LIST_END	equ	7F6h	; End of the list of exports sorted by ordinal.
EXPORT_LIST_SEG	equ	7F8h	; Segment of the export list sorted by ordinal, FFFFh until its pool exists.
STUB_FILE_SIZE	equ	7FEh	; Size in bytes of the DOS stub program read from STUB.
STUB_BUFFER_SEG	equ	800h	; Segment of the buffer that holds the DOS stub program.
IMPORT_TABLE_END	equ	806h	; End of the used part of the 12-byte import record pool.
IMPORT_TABLE_SEG	equ	808h	; Segment of the 12-byte import record pool.
IMPORT_REF_POOL_SEGS	equ	810h	; Segments of the four pools of import references from fixups, 8 bytes apart.
IMPORT_REF_POOL_CURRENT	equ	812h	; The import reference pool record allocated from now.
NAME_WORD_TABLE_END	equ	82Eh	; End of the used part of the word table that ADD_UNIQUE_WORD and NOTE_NAME fill.
NAME_WORD_TABLE_SEG	equ	830h	; Segment of the word table of noted names.
IMAGE_PAGE_SEGS	equ	834h	; Heap handles of the 32 KB pages of the output image (any output kind), indexed by page*2: the page's segment when in memory, below 1000h when discarded (inferred), FFFFh never made.
OVERLAYS_ENABLED	equ	0A34h	; Bit 0 set by the /o option to turn on overlays.
COM_ENTRY_OFFSET	equ	0A35h	; Start offset from MODEND that COM file offsets are reduced by.
EDATA_SEGMENT	equ	0A37h	; Segment entry whose start gives _edata, the first of class BSS, or FFFFh.
END_SEGMENT	equ	0A39h	; Segment entry whose start gives _end, the first of class STACK, or FFFFh.
STACK_SEGMENT	equ	0A3Bh	; The first stack segment entry found, or FFFFh.
GROUP_OVER_64K_REPORTED	equ	0A3Dh	; Set to 1 once the group over 64K error has been given.
SEGMENT_OVER_64K_REPORTED	equ	0A3Fh	; Once flag tested before the segment over 64K error.
COMMON_OVER_64K_REPORTED	equ	0A41h	; Set to 1 once the common over 64K error has been given.
DOSSEG_PADDED_SEGMENT	equ	0A43h	; Segment entry whose name pair matches 438h and 44Ch, given 10h bytes in front under DOSSEG.
STACK_END_LOW	equ	0A45h	; Low word of the stack segment's end, used as the initial SP.
STACK_END_HIGH	equ	0A47h	; High word of the stack segment's end.
PASS1_RELOCATION_COUNT	equ	0A49h	; Copy of the relocation count 4A0h taken after PROCESS_MODULES.
LAST_SEGMENT_ENTRY	equ	0A4Bh	; The segment entry ALLOC_SEGMENT_ENTRY made last.
FAR_CALL_CARRY_BYTES	equ	0A4Eh	; Byte count carried into the next data record when a far call at the buffer start is rewritten.
DATA_BUFFER_OPCODE	equ	0A4Fh	; Byte just before the record data buffer, so [di+0C4Dh] is the opcode before a fixup at DI.
RECORD_DATA_BUFFER	equ	0A50h	; Buffer holding the data or fixup bytes of the current LEDATA, LIDATA or FIXUPP record.
HASH_NAME_SEGMENT	equ	5250h	; Segment of the counted name that HASH_NAME copies and hashes.
HASH_BUCKET	equ	5252h	; Bucket offset of the last hashed name in the hash table at 347Ah.
IMAGE_SOURCE_PTR	equ	5254h	; Far pointer to the word holding the segment of the bytes being copied into the output image.
INPUT_BUFFER_END	equ	5258h	; End of the valid bytes in the input record buffer.
FILE_CACHING_ENABLED	equ	525Ah	; Nonzero while input files are kept open in the file table; cleared when a handle must be freed.
CURRENT_IMAGE_PAGE	equ	525Ch	; Index * 2 of the output image page LOCATE_IMAGE_BYTE last resolved.
IMAGE_HIGH_PAGE	equ	525Eh	; Highest output image page written so far.
IMAGE_HIGH_OFFSET	equ	5260h	; Highest offset written in the highest output image page.
LIBRARY_PAGE_SIZE	equ	5262h	; Page size of the current library from its header record.
LIBRARY_DICT_POS	equ	5264h	; File position of the current library's dictionary, low word.
BUFFER_FILE_POS	equ	5268h	; File position of the start of the input buffer, low word.
FILE_READ_POS	equ	526Ch	; File position of the next read from the input file, low word.
FILE_LIST_TAIL	equ	5270h	; Last entry of the input file lists, where files named in comment records are appended.
FILE_COUNT	equ	5272h	; Number of object and library files in the file table.
FILE_TABLE	equ	5274h	; File table with one 0Eh byte entry per object or library file.
HASH_LOOKUP_MODE	equ	5276h	; HASH_NAME mode; 2 means look up only and never add a missing name.
OVERLAYS_IGNORED_WARNED	equ	5277h	; 1 once FILE_LIST_OPTION has warned "Overlays ignored in new executable images".
FILE_NO_DEBUG	equ	5278h	; Flag byte of the current file entry; nonzero skips its debug comments and line numbers.
HASH_NAME_BUFFER	equ	927Ah	; Counted name that HASH_NAME copies (upper-cased unless /c) and hashes, 64 bytes.
INPUT_FILE_NAME	equ	92BBh	; Path of the input file being opened, checked for a C0 startup module name.
OUTPUT_POINTER	equ	0B441h	; Next free byte in the map and console output buffer.
LAST_NAME_LENGTH	equ	0B443h	; Length of the last string or name written, for column alignment.
CONSOLE_COPY_FLAG	equ	0B445h	; When 1, output is also copied to the console.
NE_PROGRAM_FLAGS	equ	0B450h	; Flags word of the NE header such as single or multiple data and library.
NE_HEADER_OFFSET	equ	0B452h	; File offset of the new executable header after the stub, rounded to 16.
STUB_IMAGE_SIZE	equ	0B454h	; Size of the DOS stub program image before rounding.
DEF_RECORD_POOL_SEG	equ	0B464h	; Segment of the pool for the .DEF file's export, import and segment records.
DEF_NAME_POOL_SEG	equ	0B46Ch	; Segment of the pool for the .DEF file's names.
NEW_EXPORT_NAME	equ	0B472h	; Entry name of the export being parsed.
NEW_EXPORT_INTERNAL	equ	0B474h	; Internal name of the export being parsed, defaulting to its entry name.
NEW_EXPORT_ORDINAL	equ	0B476h	; Ordinal given after @ for the export being parsed.
NEW_EXPORT_FLAGS	equ	0B478h	; Option bits of the export being parsed: resident name, no data, parameter words, ordinal.
NEW_EXPORT_PARAM_WORDS	equ	0B479h	; Parameter word count of the export being parsed.
IMPORT_INTERNAL_NAME	equ	0B47Ch	; Internal name of the import being parsed, defaulting to its entry name.
DEF_IMPORT_MODULE	equ	0B47Eh	; Module name of the import being parsed.
DEF_IMPORT_ENTRY	equ	0B480h	; Entry name of the import being parsed.
DEF_IMPORT_ORDINAL	equ	0B482h	; Entry ordinal of the import being parsed.
DEF_FILE_HANDLE	equ	0B484h	; DOS handle of the open .DEF file.
DEF_BUFFER_POS	equ	0B486h	; Current read position in the .DEF file buffer.
DEF_BUFFER_END	equ	0B488h	; End of the valid bytes in the .DEF file buffer.
DEF_MODULE_KIND	equ	0B48Ah	; Which statement named the module while the .DEF file is read: 0 none, 1 LIBRARY, 2 NAME; DEF_END_OF_FILE then subtracts 1 (0 library or none, 1 application) and DEF_FILL_DEFAULTS makes 0 into 1 unless the output is a DLL.
PROTMODE_FLAG	equ	0B48Bh	; Set to 1 by PROTMODE and 0 by REALMODE.
DEF_NAME_ENTRY	equ	0B48Ch	; Name entry of the module name for the resident names table.
CODE_ATTRIBUTES	equ	0B48Eh	; Default code segment attributes from the CODE statement.
DATA_ATTRIBUTES	equ	0B492h	; Default data segment attributes from the DATA statement.
DATA_ATTRIBUTES_GIVEN	equ	0B494h	; Mask of the attribute groups the DATA statement set explicitly.
DEF_HEAP_SIZE	equ	0B496h	; Heap size from the HEAPSIZE statement.
DEF_STACK_SIZE	equ	0B498h	; Stack size from the STACKSIZE statement.
STUB_FILE_NAME	equ	0B49Ah	; File name of the DOS stub from the STUB statement.
DESCRIPTION_ENTRY	equ	0B49Ch	; Name entry of the DESCRIPTION string for the nonresident names table.
DEF_SEGMENT_LIST	equ	0B49Eh	; Head of the list of SEGMENTS statement entries.
EXPORT_LIST	equ	0B4A0h	; Head of the list of export records.
IMPORT_LIST	equ	0B4A2h	; Head of the list of import records.
EXPORT_COUNT	equ	0B4A4h	; Number of exports.
UNNUMBERED_EXPORT_COUNT	equ	0B4A6h	; Number of exports given no ordinal.
FILE_MODULE_NAME	equ	0B4A8h	; Name entry built from the output file name, cached for the default module name.
DEF_APP_TYPE	equ	0B4AAh	; Kind of program the .DEF file makes, returned by GET_PROGRAM_KIND.
DEF_SEGMENT_LIST_TAIL	equ	0B4ABh	; Last entry of the SEGMENTS list.
EXPORT_LIST_TAIL	equ	0B4ADh	; Last record of the export list.
IMPORT_LIST_TAIL	equ	0B4AFh	; Last record of the import list.
DEF_ERROR_SP	equ	0B4B1h	; Stack pointer saved by READ_DEF_FILE for leaving on a syntax error.
DEF_LINE_NUMBER	equ	0B4B3h	; Current line number in the .DEF file for error messages.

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

; The records and stack frames below are TLINK.EXE's (../../../../tlink/src/core/TLINK.ASM, kept
; the same in both files): the heap records and frames are the same in this core, but the
; addresses (@nnnnn) and table offsets their comments give are TLINK.EXE's.
;
; Fixed layouts outside TLINK's tables: the PSP, the find-first DTA, the MZ (DOS EXE) header of
; a stub program (WRITE_NE_STUB edits it in its buffer), and the first word of DGROUP.
PSP_MEMORY_TOP	equ	2	; PSP: the segment just past the memory DOS gave the program (STARTUP)
PSP_ENVIRONMENT	equ	2Ch	; PSP: the segment of the environment (STARTUP)
PSP_COMMAND_TAIL	equ	80h	; PSP: the command tail, a count byte then the text (GET_CHAR)
DTA_FILE_SIZE	equ	1Ah	; find-first DTA: the file's size, a doubleword (FILE_SIZE)
MZ_RELOC_COUNT	equ	6	; MZ header: number of relocation entries
MZ_MIN_ALLOC	equ	0Ah	; MZ header: paragraphs needed beyond the image (WRITE_NE_STUB clears it for a stub file named by STUB; the built-in stub keeps 0Fh)
MZ_RELOC_TABLE	equ	18h	; MZ header: offset of the relocation table (40h in a new executable's stub)
MZ_NEW_HEADER	equ	3Ch	; MZ header: file offset of the new executable header, a doubleword
DGROUP_ENV_SEGMENT	equ	DGROUP:ACTIVE_HEAP	; DGROUP:0, the first word of ACTIVE_HEAP (data/HEAPHEAD.ASM): STARTUP keeps the environment segment there, FIND_PROGRAM_PATH and READ_STUB's PATH= search read it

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

; The sort list (pool 7BCh, SORT_LIST_SEG) has 2-byte entries: segment entry offsets during the layout, public symbol entries after BUILD_PUBLIC_LIST; no struc needed.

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
; READ_FIELD frame: push bp / mov bp,sp / sub sp,8Ah; register inputs BX, SI, DI saved to locals; 5 calls (@00B3B-@00B9E). It reads one command-line field (TLINK.CFG first while CONFIG_FILE_STATE is FFh).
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

CGROUP	group	CORE_TEXT
; SEL_TEXT: selector 2Fh: _TEXT (F_LXMUL, OVRHP, STUB40), image 0BCA0h
SEL_TEXT	segment at 2Fh
	org	5
F_LXMUL@	label	far	; image 0BDA5
SEL_TEXT	ends
; SEL_SETJMP: selector 3Fh: SETJMP_TEXT (SETJMP, LONGJMP), image 0BCC0h
SEL_SETJMP	segment at 3Fh
	org	0
PM_0BDC0	label	far
	org	39h
PM_0BDF9	label	far
SEL_SETJMP	ends
; SEL_UNMANGLE: selector 4Fh: UNMANGLE_TEXT, image 0BD20h
SEL_UNMANGLE	segment at 4Fh
	org	967h
UNMANGLE	label	far	; image 0C787
SEL_UNMANGLE	ends
; SEL_RSCMP: selector 6Fh: RSCMP_TEXT, image 0CB20h
SEL_RSCMP	segment at 6Fh
	org	8
PM_0CC28	label	far
SEL_RSCMP	ends
; SEL_RSLEN: selector 7Fh: RSLEN_TEXT, image 0CB40h
SEL_RSLEN	segment at 7Fh
	org	9
STRING_LENGTH	label	far	; image 0CC49
SEL_RSLEN	ends
; SEL_CHARCASE: selector 8Fh: CHARCASE_TEXT, image 0CB60h
SEL_CHARCASE	segment at 8Fh
	org	4
PM_0CC64	label	far
SEL_CHARCASE	ends
; SEL_RMSET: selector 9Fh: RMSET_TEXT, image 0CBA0h
SEL_RMSET	segment at 9Fh
	org	0Ch
PM_0CCAC	label	far
SEL_RMSET	ends
; SEL_RSCPY: selector 0AFh: RSCPY_TEXT, image 0CBD0h
SEL_RSCPY	segment at 0AFh
	org	0Ah
STRING_COPY	label	far	; image 0CCDA
	org	35h
PM_0CD05	label	far
SEL_RSCPY	ends
; SEL_RMMOVE: selector 0BFh: RMMOVE_TEXT, image 0CC50h
SEL_RMMOVE	segment at 0BFh
	org	9
PM_0CD59	label	far
SEL_RMMOVE	ends
; SEL_RSCAT: selector 0CFh: RSCAT_TEXT, image 0CCA0h
SEL_RSCAT	segment at 0CFh
	org	0Eh
STRING_APPEND	label	far	; image 0CDAE
SEL_RSCAT	ends
; SEL_CODE2: selector 0DFh: CODE2, the heap, image 0CD30h
SEL_CODE2	segment at 0DFh
	org	135Eh
GATHER_ALL_FREE_SPACE	label	far	; image 0E18E
	org	1390h
PM_0E1C0	label	far
	org	1518h
POOL_INIT	label	far	; image 0E348
	org	15FCh
FREE_HANDLE_BLOCK	label	far	; image 0E42C
	org	166Bh
PM_0E49B	label	far
	org	1735h
SET_NODE_INFO	label	far	; image 0E565
	org	1928h
PM_0E758	label	far
	org	1C30h
HANDLE_IN_BANK_5	label	far	; image 0EA60
	org	1C62h
INIT_HEAP	label	far	; image 0EA92
	org	1CEDh
SHUTDOWN_HEAP_BANKS	label	far	; image 0EB1D
	org	27D6h
INIT_EMS_BANK	label	far	; image 0F606
	org	2933h
INIT_EXT_BANK	label	far	; image 0F763
	org	296Ah
PM_0F79A	label	far
	org	2A20h
PM_0F850	label	far
	org	2A88h
PM_0F8B8	label	far
	org	2DCAh
RESIZE_POOL_BLOCK	label	far	; image 0FBFA
	org	2DDFh
HEAP_MODE_SET_BIT13	label	far	; image 0FC0F
	org	2E17h
HEAP_MODE_SET_BITS56	label	far	; image 0FC47
	org	2E3Bh
DOS_ALLOC_FAR	label	far	; image 0FB6B (tlpm DOSMEM.C)
SEL_CODE2	ends

; CORE_TEXT: the core, image 00000h
CORE_TEXT	segment para public 'CODE'
	assume	cs:CGROUP
; CORE_START: the first byte of the core: '$*$*$*' and the bytes after it. Only its segment is
; used by nothing here: GET_OPTIONS stores the selector 1Fh in DATA_SEGMENT_PTR+2 (136h) instead,
; after STARTUP first sets it to FFFFh.
CORE_START	db	'$*$*$*', 0, 2Eh, 5, 3, 'TLINK', 0	;@00000
; DATA_SEGMENT: the paragraph of TLINK's tables (TLBSS), loaded into DS by STARTUP and the handlers.
DATA_SEGMENT	dw	1D7h	; the selector of TLINK's tables, loaded into DS	;@00010
; SET_DEFAULTS: the option flags' defaults: exit code 0, map file on, debug off, module
; cache on, overlays and 32-bit off, EMS on, extended memory off, DOSSEG order on; clears
; FILE_COUNT, EXTERN_LIST_TAIL, LAST_SEGMENT_ENTRY and CURRENT_MODULE_NUMBER.
SET_DEFAULTS:	mov	byte ptr ds:[EXIT_CODE], 0	;@00012
	mov	byte ptr ds:[MAP_FILE_WANTED], 1	;@00017
	mov	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@0001C
	mov	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;@00021
	mov	byte ptr ds:[OVERLAYS_ENABLED], 0	;@00026
	mov	byte ptr ds:[USE32_PROCESSING], 0	;@0002B
	mov	byte ptr ds:[EXT_MEMORY_ENABLED], 0	;@00030
	mov	byte ptr ds:[EMS_ENABLED], 1	;@00035
	xor	ax, ax	;@0003A
	mov	word ptr ds:[FILE_COUNT], ax	;@0003C
	mov	word ptr ds:[EXTERN_LIST_TAIL], ax	;@0003F
	mov	word ptr ds:[LAST_SEGMENT_ENTRY], ax	;@00042
	mov	word ptr ds:[CURRENT_MODULE_NUMBER], ax	;@00045
	mov	byte ptr ds:[HONOR_DOSSEG], 1	;@00048
	ret	;@0004D

; RUN: the banner, the options (GET_OPTIONS), the memory set-up, then the link itself
; (LINK).
RUN:	call	SET_DEFAULTS	;@0004E
	mov	word ptr ds:[OUTPUT_POINTER], 9340h	;@00051
	call	CONSOLE_ON	;@00057
	call	PUT_INLINE	;@0005A
	db	14h, 'Turbo Link  Version '	;@0005D
	call	PUT_INLINE	;@00072
	db	3, '4.0'	;@00075
	call	PUT_INLINE	;@00079
	db	') Copyright (c) 1991 Borland International'	;@0007C
	call	PUT_NEWLINE	;@000A6
	call	CONSOLE_OFF	;@000A9
	call	GET_OPTIONS	;@000AC
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@000AF
	jne	@@1	;@000B4
	cmp	byte ptr ds:[FULL_DEBUG_OPTION], 0	;@000B6
	je	@@1	;@000BB
	mov	byte ptr ds:[FULL_DEBUG_OPTION], 0	;@000BD
	xor	ax, ax	;@000C2
	push	ax	;@000C4
	mov	ax, M_COM_DEBUG_IGNORED	;@000C5
	push	ax	;@000C8
	call	WARNING	;@000C9
@@1:	mov	al, byte ptr ds:[FULL_DEBUG_OPTION]	;@000CC
	mov	byte ptr ds:[DEBUG_INFO_WANTED], al	;@000CF
	mov	byte ptr ds:[KEEP_DEBUG_RECORDS], al	;@000D2
	mov	al, byte ptr ds:[USE32_PROCESSING]	;@000D5
	cbw	;@000D8
	shl	ax, 1	;@000D9
	mov	word ptr ds:[USE32_OFFSET_EXTRA], ax	;@000DB
	shl	ax, 1	;@000DE
	mov	word ptr ds:[USE32_DWORD_EXTRA], ax	;@000E0
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 0	;@000E3
	jne	@@2	;@000E8
	mov	byte ptr ds:[OUTPUT_PLATFORM], 1	;@000EA
@@2:	xor	ax, ax	;@000EF
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 1	;@000F1
	je	@@3	;@000F6
	inc	ax	;@000F8
@@3:	mov	byte ptr ds:[NEW_EXE_OUTPUT], al	;@000F9
	call	ALLOC_FILE_TABLE	;@000FC
	call	INIT_MEMORY	;@000FF
	call	READ_DEF_OR_DEFAULTS	;@00102
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 0	;@00105
	jne	@@4	;@0010A
	mov	byte ptr ds:[OUTPUT_FILE_KIND], 2	;@0010C
@@4:	xor	ax, ax	;@00111
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2	;@00113
	jb	@@5	;@00118
	inc	ax	;@0011A
@@5:	mov	byte ptr ds:[NEW_EXE_OUTPUT], al	;@0011B
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0011E
	je	@@6	;@00123
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 0	;@00125
@@6:	call	LINK	;@0012A
	ret	;@0012D

; SHUTDOWN: give back the EMS and extended memory the heap took.
SHUTDOWN:	cmp	word ptr ds:[HEAP_BANKS_STARTED], 1	;@0012E
	jne	@@1	;@00133
	call	far ptr SHUTDOWN_HEAP_BANKS	;@00135
@@1:	ret	;@0013A
	db	'Not enough memory', 0Dh, 0Ah, 24h	;@0013B

; CTRL_BREAK_HANDLER (int 23h): only when the output file is being written
; (OUTPUT_IN_PROGRESS = FFh): close and delete it and give back EMS and extended memory
; (SHUTDOWN). In every case it returns with carry set, so DOS ends the program.
CTRL_BREAK_HANDLER:	push	ax	;@0014F
	push	bx	;@00150
	push	dx	;@00151
	push	ds	;@00152
	mov	ds, word ptr cs:DATA_SEGMENT	;@00153
	cmp	byte ptr ds:[OUTPUT_IN_PROGRESS], 0FFh	;@00158
	jne	@@1	;@0015D
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]	;@0015F
	call	CLOSE_FILE	;@00163
	mov	word ptr ds:[OUTPUT_FILE_HANDLE], 0FFFFh	;@00166
	call	DELETE_OUTPUT	;@0016C
	call	SHUTDOWN	;@0016F
@@1:	pop	ds	;@00172
	pop	dx	;@00173
	pop	bx	;@00174
	pop	ax	;@00175
	stc	;@00176
	retf	;@00177
; INIT_MEMORY: TLINKX's heap start: a block of all memory the extender gives (DOS_ALLOC_FAR with
; FFFFFFFFh; none is UNUSED_FATAL_19), then INIT_HEAP with OUT_OF_MEMORY as its hook
; (OUT_OF_MEMORY if that fails), then extended memory (INIT_EXT_BANK) when EXT_MEMORY_ENABLED
; (/yx) and EMS (INIT_EMS_BANK) when EMS_ENABLED (/ye, on by default); sets HEAP_BANKS_STARTED
; for SHUTDOWN.
INIT_MEMORY:	mov	ax, word ptr ds:[TABLE_ALLOC_PTR]	;@00178
	add	ax, 0Fh	;@0017B
	mov	cl, 4	;@0017E
	shr	ax, cl	;@00180
	sub	word ptr ds:[HEAP_PARAGRAPHS], ax	;@00182
	push	ss	;@00186
	pop	ds	;@00187
	mov	ax, 0FFFFh	;@00188
	push	ax	;@0018B
	mov	ax, 0FFFFh	;@0018C
	push	ax	;@0018F
	call	far ptr DOS_ALLOC_FAR	;@00190
	mov	ds, word ptr cs:DATA_SEGMENT	;@00195
	mov	ax, dx	;@0019A
	or	ax, ax	;@0019C
	je	UNUSED_FATAL_19	;@0019E
	push	ax	;@001A0
	mov	ax, word ptr ds:[MEMORY_TOP_SEGMENT]	;@001A1
	dec	ax	;@001A4
	push	ax	;@001A5
	mov	ax, 80h	;@001A6
	push	ax	;@001A9
	push	cs	;@001AA
	mov	ax, offset OUT_OF_MEMORY	;@001AB
	push	ax	;@001AE
	xor	ax, ax	;@001AF
	push	ax	;@001B1
	push	ax	;@001B2
	call	far ptr INIT_HEAP	;@001B3
	and	ax, ax	;@001B8
	je	@@1	;@001BA
	jmp	OUT_OF_MEMORY	;@001BC
@@1:	cmp	byte ptr ds:[EXT_MEMORY_ENABLED], 1	;@001BF
	jne	@@2	;@001C4
	push	ax	;@001C6
	push	ax	;@001C7
	push	ax	;@001C8
	push	ax	;@001C9
	call	far ptr INIT_EXT_BANK	;@001CA
@@2:	cmp	byte ptr ds:[EMS_ENABLED], 1	;@001CF
	jne	@@3	;@001D4
	push	ax	;@001D6
	push	ax	;@001D7
	push	ax	;@001D8
	call	far ptr INIT_EMS_BANK	;@001D9
@@3:	mov	word ptr ds:[HEAP_BANKS_STARTED], 1	;@001DE
	ret	;@001E4

; UNUSED_FATAL_19: fatal message 19h (Not enough memory).  Nothing calls it in TLINK.EXE; here
; INIT_MEMORY jumps to it when the extender gives no memory.
UNUSED_FATAL_19:	xor	ax, ax	;@001E5
	push	ax	;@001E7
	mov	ax, M_NOT_ENOUGH_MEMORY	;@001E8
	push	ax	;@001EB
	call	FATAL	;@001EC

; STARTUP: keep the environment segment (DGROUP:0) and the PSP, set DS to TLINK's
; tables, install CTRL_BREAK_HANDLER.
STARTUP:	mov	ax, 1A7h	;@001EF
	mov	ds, ax	;@001F2
	mov	ax, word ptr es:[PSP_ENVIRONMENT]	;@001F4
	mov	word ptr ds:[DGROUP_ENV_SEGMENT], ax	;@001F8
	mov	ax, 1D7h	;@001FB
	mov	ds, ax	;@001FE
	xor	ax, ax	;@00200
	mov	byte ptr ds:[OUTPUT_IN_PROGRESS], al	;@00202
	mov	word ptr ds:[HEAP_BANKS_STARTED], ax	;@00205
	dec	ax	;@00208
	mov	word ptr ds:[DATA_SEGMENT_PTR], ax	;@00209
	mov	word ptr ds:[DATA_SEGMENT_PTR+2], ax	;@0020C
	push	ds	;@0020F
	push	cs	;@00210
	pop	ds	;@00211
	mov	dx, offset CTRL_BREAK_HANDLER	;@00212
	mov	ax, 2523h	;@00215
	int	21h	;@00218
	pop	ds	;@0021A
	mov	word ptr ds:[PSP_SEGMENT], es	;@0021B
	mov	word ptr ds:[CMDLINE_TAIL_OFFSET], 80h	;@0021F
	mov	bx, word ptr es:[PSP_MEMORY_TOP]	;@00225
	ret	;@0022A
; CHECK_MEMORY: TLINKX's tables are a fixed segment: the allocator starts after the 0B8C0h bytes
; of variables and may use 4418h more.
CHECK_MEMORY:	mov	word ptr ds:[TABLE_ALLOC_PTR], TLBSS_SIZE	;@0022B
	mov	ax, word ptr ds:[TABLE_ALLOC_PTR]	;@00231
	add	ax, TABLES_SIZE-TLBSS_SIZE	;@00234
	mov	word ptr ds:[TABLE_ALLOC_LIMIT], ax	;@00237
	ret	;@0023A

; CLEAR_TABLES: fill the tables with FFFFh ("none") and a few with 0.
CLEAR_TABLES:	push	ds	;@0023B
	pop	es	;@0023C
	mov	ax, 0FFFFh	;@0023D
	mov	di, 1Eh	;@00240
	mov	cx, 148h	;@00243
	sub	cx, di	;@00246
	shr	cx, 1	;@00248
	rep stosw	;@0024A
	mov	di, 148h	;@0024C
	mov	cx, 0A4Eh	;@0024F
	sub	cx, di	;@00252
	shr	cx, 1	;@00254
	rep stosw	;@00256
	mov	di, 5250h	;@00258
	mov	cx, TLBSS_SIZE	;@0025B
	sub	cx, di	;@0025E
	shr	cx, 1	;@00260
	rep stosw	;@00262
	xor	ax, ax	;@00264
	mov	di, 290h	;@00266
	mov	cx, 3A8h	;@00269
	sub	cx, di	;@0026C
	shr	cx, 1	;@0026E
	rep stosw	;@00270
	ret	;@00272

; CLOSE_FILES: close the map file and the output file.
CLOSE_FILES:	mov	bx, word ptr ds:[MAP_FILE_HANDLE]	;@00273
	call	CLOSE_FILE	;@00277
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]	;@0027A
	call	CLOSE_FILE	;@0027E
	ret	;@00281
; start: the entry point (see the flow at the top of the file).
start:	cld	;@00282
	call	STARTUP	;@00283
	call	CHECK_MEMORY	;@00286
	call	CLEAR_TABLES	;@00289
	call	RUN	;@0028C
	call	CLOSE_FILES	;@0028F
	call	SHUTDOWN	;@00292
	mov	al, byte ptr ds:[EXIT_CODE]	;@00295
	mov	ah, 4Ch	;@00298
	int	21h	;@0029A

; STR_LIB: the default extension of a library.
STR_LIB	db	'.lib'	;@0029C

; OUT_OF_MEMORY: the heap's hook: report what TLINK holds (DATA_OVERFLOW) and stop with
; fatal message 3.
OUT_OF_MEMORY:	mov	ds, word ptr cs:DATA_SEGMENT	;@002A0
	call	DATA_OVERFLOW	;@002A5
	xor	ax, ax	;@002A8
	push	ax	;@002AA
	mov	ax, M_OUT_OF_MEMORY	;@002AB
	push	ax	;@002AE
	call	FATAL	;@002AF

; DOS_CALL: int 21h; on an error, fatal message 4 (DOS error) with the code.
DOS_CALL:	push	bx	;@002B2
	int	21h	;@002B3
	pop	bx	;@002B5
	cld	;@002B6
	jb	@@1	;@002B7
	ret	;@002B9
@@1:	push	ax	;@002BA
	mov	cx, 2	;@002BB
	push	cx	;@002BE
	mov	ax, M_DOS_ERROR	;@002BF
	push	ax	;@002C2
	call	FATAL	;@002C3

; CLOSE_FILE: close handle BX unless it is 0 or FFFFh.
CLOSE_FILE:	or	bx, bx	;@002C6
	je	@@1	;@002C8
	cmp	bx, -1	;@002CA
	je	@@1	;@002CD
	mov	ah, 3Eh	;@002CF
	call	DOS_CALL	;@002D1
@@1:	ret	;@002D4

; DOS_CALL_FULL: as DOS_CALL; a write (AH=40h) must write all CX bytes (else fatal 2,
; disk full).
DOS_CALL_FULL:	cmp	ah, 40h	;@002D5
	jne	DOS_CALL	;@002D8
	call	DOS_CALL	;@002DA
	cmp	ax, cx	;@002DD
	je	@@1	;@002DF
	xor	cx, cx	;@002E1
	push	cx	;@002E3
	mov	ax, M_WRITE_FAILED	;@002E4
	push	ax	;@002E7
	call	FATAL	;@002E8
@@1:	ret	;@002EB

; OPEN_FILE: int 21h open/create; when DOS is out of handles (error 4), close a cached
; input file (CLOSE_CACHED_FILE) and try again; other errors are fatal 1 (can't open).
OPEN_FILE:	push	ax	;@002EC
	push	cx	;@002ED
	push	dx	;@002EE
	int	21h	;@002EF
	pop	dx	;@002F1
	pop	cx	;@002F2
	pop	bx	;@002F3
	cld	;@002F4
	jb	@@1	;@002F5
	ret	;@002F7
@@1:	cmp	ax, 4	;@002F8
	jne	@@2	;@002FB
	push	bx	;@002FD
	push	cx	;@002FE
	push	ds	;@002FF
	mov	ds, word ptr cs:DATA_SEGMENT	;@00300
	call	CLOSE_CACHED_FILE	;@00305
	pop	ds	;@00308
	pop	cx	;@00309
	pop	ax	;@0030A
	jae	OPEN_FILE	;@0030B
@@2:	push	ds	;@0030D
	push	dx	;@0030E
	mov	ax, 4	;@0030F
	push	ax	;@00312
	mov	ax, M_CANT_OPEN_FILE	;@00313
	push	ax	;@00316
	call	FATAL	;@00317

; FILE_SIZE: the size of file DS:DX (find first) in DX:AX.
FILE_SIZE:	push	bx	;@0031A
	push	cx	;@0031B
	mov	ah, 4Eh	;@0031C
	xor	cx, cx	;@0031E
	int	21h	;@00320
	jb	@@2	;@00322
	mov	ah, 2Fh	;@00324
	int	21h	;@00326
	mov	ax, word ptr es:[bx+DTA_FILE_SIZE]	;@00328
	mov	dx, word ptr es:[bx+DTA_FILE_SIZE+2]	;@0032C
@@1:	pop	cx	;@00330
	pop	bx	;@00331
	ret	;@00332
@@2:	xor	ax, ax	;@00333
	cwd	;@00335
	jmp	@@1	;@00336
	db	8 dup (0)	;@00338

; GET_CHAR: the next character of the command line or of the open response file /
; TLINK.CFG (RESPONSE_FILE_HANDLE); AH = the character as read, AL = the same with A-Z in
; lower case. A character pushed back in [PUSHED_BACK_CHAR] comes first, unchanged in both
; AL and AH. Gives ',' once END_OF_INPUT is set, ';' at (and after) the end of the command
; tail, and ' ' at the end of a response file, which it closes (CONFIG_FILE_STATE 1 -> 0
; for TLINK.CFG).
GET_CHAR:	cmp	byte ptr ds:[PUSHED_BACK_CHAR], 0FFh	;@00340
	je	@@1	;@00345
	mov	al, 0FFh	;@00347
	xchg	byte ptr ds:[PUSHED_BACK_CHAR], al	;@00349
	mov	ah, al	;@0034D
	ret	;@0034F
@@1:	push	dx	;@00350
	push	cx	;@00351
	push	bx	;@00352
	mov	al, 2Ch	;@00353
	cmp	byte ptr ds:[END_OF_INPUT], 1	;@00355
	je	@@4	;@0035A
	mov	bx, word ptr ds:[RESPONSE_FILE_HANDLE]	;@0035C
	cmp	bx, -1	;@00360
	jne	@@2	;@00363
	mov	es, word ptr ds:[PSP_SEGMENT]	;@00365
	mov	bx, word ptr ds:[CMDLINE_TAIL_OFFSET]	;@00369
	mov	cl, byte ptr es:[bx]	;@0036D
	sub	ch, ch	;@00370
	mov	bx, word ptr ds:[CMDLINE_INDEX]	;@00372
	cmp	bx, cx	;@00376
	mov	al, 3Bh	;@00378
	ja	@@4	;@0037A
	mov	al, byte ptr es:[bx+PSP_COMMAND_TAIL]	;@0037C
	inc	word ptr ds:[CMDLINE_INDEX]	;@00381
	jmp	short @@4	;@00385
@@2:	mov	ah, 3Fh	;@00387
	mov	cx, 1	;@00389
	mov	dx, 11Ah	;@0038C
	int	21h	;@0038F
	cld	;@00391
	and	ax, ax	;@00392
	mov	al, byte ptr ds:[RESPONSE_CHAR_BUFFER]	;@00394
	jne	@@4	;@00397
	mov	word ptr ds:[RESPONSE_FILE_HANDLE], 0FFFFh	;@00399
	call	CLOSE_FILE	;@0039F
	cmp	byte ptr ds:[CONFIG_FILE_STATE], 1	;@003A2
	jne	@@3	;@003A7
	dec	byte ptr ds:[CONFIG_FILE_STATE]	;@003A9
@@3:	mov	al, 20h	;@003AD
@@4:	pop	bx	;@003AF
	pop	cx	;@003B0
	pop	dx	;@003B1
	mov	ah, al	;@003B2
	cmp	al, 41h	;@003B4
	jb	@@5	;@003B6
	cmp	al, 5Ah	;@003B8
	ja	@@5	;@003BA
	add	al, 20h	;@003BC
@@5:	ret	;@003BE

; GET_HEX_DIGIT: the next character as a digit value (0-9, then letters from 10).
GET_HEX_DIGIT:	call	GET_CHAR	;@003BF
	sub	al, 30h	;@003C2
	cmp	al, 9	;@003C4
	jbe	@@1	;@003C6
	sub	al, 27h	;@003C8
@@1:	ret	;@003CA
; TEN: the word 10, GET_NUMBER's multiplier.
TEN	db	0Ah, 0	;@003CB

; GET_NUMBER: a decimal number from the command line in BX; carry set when there is
; none or it overflows.
GET_NUMBER:	xor	bx, bx	;@003CD
	call	GET_CHAR	;@003CF
	cmp	al, 30h	;@003D2
	jb	@@5	;@003D4
	cmp	al, 39h	;@003D6
	ja	@@5	;@003D8
@@1:	and	ax, 0Fh	;@003DA
	xchg	ax, bx	;@003DD
	mul	word ptr cs:TEN	;@003DE
	jb	@@5	;@003E3
	add	bx, ax	;@003E5
	jb	@@3	;@003E7
	call	GET_CHAR	;@003E9
	cmp	al, 30h	;@003EC
	jb	@@2	;@003EE
	cmp	al, 39h	;@003F0
	jbe	@@1	;@003F2
@@2:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@003F4
	clc	;@003F8
	jmp	short @@7	;@003F9
@@3:	call	GET_CHAR	;@003FB
	cmp	al, 30h	;@003FE
	jb	@@6	;@00400
	cmp	al, 39h	;@00402
	ja	@@6	;@00404
@@4:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00406
@@5:	stc	;@0040A
	jmp	short @@7	;@0040B
@@6:	cmp	bx, 0	;@0040D
	jne	@@4	;@00410
@@7:	ret	;@00412

; NEXT_CMDLINE_CHAR: the command-line lexer. Returns the next character in AL with its
; class in AH: 1 separator (carry set), 2 file-name character (ZF set), 3 end of field (',',
; ';' which also sets END_OF_INPUT, or a line end outside TLINK.CFG not after '+'). Options
; met on the way ('/', the switch character, or '-' after a separator; /m /s /x /l /i /n /c
; /d /e /3 /t /b /v /Txx /D /C /Z2 /L /P /A /ye /yx /o /o#xx; letters case-sensitive) are
; acted on and skipped. In the object and library fields /o, /o-, /v+, /v- give a marker
; name: FFh then 1, 2, 3 or 4; after /o the text up to a separator, or a '(...)' list, stays
; in it. '.' sets and '\' clears NAME_HAS_EXTENSION. Fatal for a bad character or an unknown
; option; /h /H /? show the usage (SHOW_SYNTAX) (formerly PARSE_OPTION).
NEXT_CMDLINE_CHAR:	push	bx	;@00413
@@1:	mov	al, byte ptr ds:[AFTER_SEPARATOR]	;@00414
	mov	byte ptr ds:[PREV_AFTER_SEPARATOR], al	;@00417
	mov	byte ptr ds:[AFTER_SEPARATOR], 0FFh	;@0041A
	call	GET_CHAR	;@0041F
	cmp	word ptr ds:[OVERLAY_TOKEN_PENDING], 0	;@00422
	jne	@@10	;@00427
	cmp	word ptr ds:[DEBUG_TOKEN_PENDING], 0	;@00429
	jne	@@8	;@0042E
	cmp	al, byte ptr ds:[SWITCH_CHAR]	;@00430
	jne	@@2	;@00434
	mov	ah, 1	;@00436
	jmp	@@27	;@00438
@@2:	sub	bh, bh	;@0043B
	mov	bl, al	;@0043D
	mov	ah, byte ptr cs:OPTION_CHAR_CLASS[bx]	;@0043F
	cmp	ah, 0	;@00444
	jne	@@3	;@00447
	jmp	@@79	;@00449
@@3:	cmp	ah, 2	;@0044C
	jae	@@4	;@0044F
	jmp	@@21	;@00451
@@4:	jbe	@@5	;@00454
	jmp	@@17	;@00456
@@5:	mov	byte ptr ds:[LINE_CONTINUED], 0	;@00459
	cmp	al, 2Eh	;@0045E
	jne	@@6	;@00460
	jmp	@@19	;@00462
@@6:	cmp	al, 5Ch	;@00465
	jne	@@7	;@00467
	jmp	@@20	;@00469
@@7:	cmp	ah, 2	;@0046C
	pop	bx	;@0046F
	ret	;@00470
@@8:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00471
	mov	bx, word ptr ds:[DEBUG_TOKEN_PENDING]	;@00475
	cmp	bh, 0	;@00479
	jne	@@9	;@0047C
	mov	al, bl	;@0047E
	mov	ah, 2	;@00480
	mov	bh, 1	;@00482
	mov	word ptr ds:[DEBUG_TOKEN_PENDING], bx	;@00484
	jmp	@@7	;@00488
@@9:	mov	ah, 1	;@0048A
	mov	word ptr ds:[DEBUG_TOKEN_PENDING], 0	;@0048C
	jmp	@@7	;@00492
@@10:	mov	bx, word ptr ds:[OVERLAY_TOKEN_PENDING]	;@00494
	cmp	bh, 0	;@00498
	je	@@12	;@0049B
	mov	byte ptr ds:[IN_OVERLAY_PARENS], 0	;@0049D
	cmp	al, 28h	;@004A2
	jne	@@11	;@004A4
	mov	byte ptr ds:[IN_OVERLAY_PARENS], 1	;@004A6
@@11:	mov	byte ptr ds:[PUSHED_BACK_CHAR], al	;@004AB
	mov	ah, bh	;@004AE
	mov	bh, 0	;@004B0
	mov	word ptr ds:[OVERLAY_TOKEN_PENDING], bx	;@004B2
@@12:	mov	al, ah	;@004B6
	sub	bh, bh	;@004B8
	mov	bl, al	;@004BA
	mov	ah, byte ptr cs:OPTION_CHAR_CLASS[bx]	;@004BC
	cmp	byte ptr ds:[IN_OVERLAY_PARENS], 1	;@004C1
	jne	@@13	;@004C6
	mov	ah, 1	;@004C8
	cmp	al, 29h	;@004CA
	je	@@15	;@004CC
	jmp	short @@14	;@004CE
@@13:	cmp	ah, 1	;@004D0
	je	@@15	;@004D3
	cmp	ah, 3	;@004D5
	je	@@15	;@004D8
@@14:	mov	ah, 2	;@004DA
	jmp	@@7	;@004DC
@@15:	cmp	al, 2Bh	;@004DE
	jne	@@16	;@004E0
	mov	byte ptr ds:[PUSHED_BACK_CHAR], al	;@004E2
@@16:	mov	word ptr ds:[OVERLAY_TOKEN_PENDING], 0	;@004E5
	jmp	@@7	;@004EB
@@17:	cmp	al, 3Bh	;@004EE
	je	@@18	;@004F0
	jmp	@@7	;@004F2
@@18:	mov	byte ptr ds:[END_OF_INPUT], 1	;@004F5
	jmp	@@7	;@004FA
@@19:	mov	byte ptr ds:[NAME_HAS_EXTENSION], 1	;@004FD
	jmp	@@7	;@00502
@@20:	mov	byte ptr ds:[NAME_HAS_EXTENSION], 0	;@00505
	jmp	@@7	;@0050A
@@21:	cmp	al, 2Fh	;@0050D
	je	@@27	;@0050F
	cmp	al, 2Dh	;@00511
	jne	@@22	;@00513
	cmp	byte ptr ds:[PREV_AFTER_SEPARATOR], 1	;@00515
	je	@@27	;@0051A
	mov	ah, 2	;@0051C
	jmp	@@5	;@0051E
@@22:	mov	byte ptr ds:[AFTER_SEPARATOR], 1	;@00521
	cmp	al, 2Bh	;@00526
	je	@@26	;@00528
	cmp	al, 0Ah	;@0052A
	je	@@23	;@0052C
	jmp	@@7	;@0052E
@@23:	cmp	byte ptr ds:[CONFIG_FILE_STATE], 1	;@00531
	jne	@@24	;@00536
	jmp	@@7	;@00538
@@24:	cmp	byte ptr ds:[LINE_CONTINUED], 1	;@0053B
	jne	@@25	;@00540
	jmp	@@7	;@00542
@@25:	mov	al, 2Ch	;@00545
	mov	ah, 3	;@00547
	jmp	@@7	;@00549
@@26:	mov	byte ptr ds:[LINE_CONTINUED], 1	;@0054C
	jmp	@@7	;@00551
@@27:	call	GET_CHAR	;@00554
	push	ax	;@00557
	mov	byte ptr ds:[LINE_CONTINUED], 0	;@00558
	cmp	ah, 6Fh	;@0055D
	jne	@@28	;@00560
	jmp	@@90	;@00562
@@28:	cmp	ah, 76h	;@00565
	jne	@@29	;@00568
	jmp	@@80	;@0056A
@@29:	cmp	ah, 79h	;@0056D
	jne	@@30	;@00570
	jmp	@@76	;@00572
@@30:	cmp	ah, 54h	;@00575
	jne	@@31	;@00578
	jmp	@@64	;@0057A
@@31:	cmp	ah, 44h	;@0057D
	jne	@@32	;@00580
	jmp	@@73	;@00582
@@32:	cmp	ah, 43h	;@00585
	jne	@@33	;@00588
	jmp	@@85	;@0058A
@@33:	cmp	ah, 5Ah	;@0058D
	jne	@@34	;@00590
	jmp	@@88	;@00592
@@34:	cmp	ah, 4Ch	;@00595
	jne	@@35	;@00598
	jmp	@@96	;@0059A
@@35:	cmp	ah, 50h	;@0059D
	jne	@@36	;@005A0
	jmp	@@99	;@005A2
@@36:	cmp	ah, 41h	;@005A5
	jne	@@37	;@005A8
	jmp	@@103	;@005AA
@@37:	call	GET_CHAR	;@005AD
	xor	bh, bh	;@005B0
	mov	bl, al	;@005B2
	cmp	byte ptr cs:OPTION_CHAR_CLASS[bx], 2	;@005B4
	je	@@37	;@005BA
	mov	byte ptr ds:[PUSHED_BACK_CHAR], al	;@005BC
	pop	cx	;@005BF
	xor	ax, ax	;@005C0
	mov	bx, 1	;@005C2
	cmp	ch, 6Dh	;@005C5
	jne	@@38	;@005C8
	jmp	@@53	;@005CA
@@38:	cmp	ch, 76h	;@005CD
	je	@@48	;@005D0
	cmp	ch, 63h	;@005D2
	je	@@49	;@005D5
	cmp	ch, 69h	;@005D7
	je	@@50	;@005DA
	cmp	ch, 6Ch	;@005DC
	je	@@51	;@005DF
	cmp	ch, 78h	;@005E1
	je	@@52	;@005E4
	cmp	ch, 73h	;@005E6
	jne	@@39	;@005E9
	db	0E9h	;@005EB
	dw	@@54-$-2	; jmp near ptr @@54: a near jump TASM's one pass would make short + nop
@@39:	cmp	ch, 64h	;@005EE
	jne	@@40	;@005F1
	jmp	@@55	;@005F3
@@40:	cmp	ch, 33h	;@005F6
	jne	@@41	;@005F9
	jmp	@@56	;@005FB
@@41:	cmp	ch, 65h	;@005FE
	jne	@@42	;@00601
	jmp	@@57	;@00603
@@42:	cmp	ch, 6Eh	;@00606
	je	@@47	;@00609
	cmp	ch, 74h	;@0060B
	jne	@@43	;@0060E
	jmp	@@70	;@00610
@@43:	cmp	ch, 68h	;@00613
	jne	@@44	;@00616
	jmp	@@105	;@00618
@@44:	cmp	ch, 48h	;@0061B
	jne	@@45	;@0061E
	jmp	@@105	;@00620
@@45:	cmp	ch, 3Fh	;@00623
	jne	@@46	;@00626
	jmp	@@105	;@00628
@@46:	jmp	@@78	;@0062B
@@47:	mov	byte ptr ds:[NO_DEFAULT_LIBRARIES], bl	;@0062E
	jmp	@@1	;@00632
@@48:	mov	byte ptr ds:[FULL_DEBUG_OPTION], 1	;@00635
	jmp	@@1	;@0063A
@@49:	mov	byte ptr ds:[CASE_SENSITIVE], bl	;@0063D
	jmp	@@1	;@00641
@@50:	mov	byte ptr ds:[INIT_ALL_SEGMENTS], bl	;@00644
	jmp	@@1	;@00648
@@51:	mov	byte ptr ds:[MAP_LINE_NUMBERS], bl	;@0064B
	jmp	@@1	;@0064F
@@52:	mov	byte ptr ds:[MAP_FILE_WANTED], al	;@00652
	mov	byte ptr ds:[MAP_LINE_NUMBERS], al	;@00655
	mov	byte ptr ds:[MAP_PUBLICS_WANTED], al	;@00658
	mov	byte ptr ds:[MAP_DETAILED_SEGMENTS], al	;@0065B
	jmp	@@1	;@0065E
@@53:	mov	byte ptr ds:[MAP_FILE_WANTED], bl	;@00661
	mov	byte ptr ds:[MAP_PUBLICS_WANTED], bl	;@00665
	jmp	@@1	;@00669
@@54:	mov	byte ptr ds:[MAP_FILE_WANTED], bl	;@0066C
	mov	byte ptr ds:[MAP_PUBLICS_WANTED], bl	;@00670
	mov	byte ptr ds:[MAP_DETAILED_SEGMENTS], bl	;@00674
	jmp	@@1	;@00678
@@55:	mov	byte ptr ds:[WARN_DUPLICATE_SYMBOLS], bl	;@0067B
	jmp	@@1	;@0067F
@@56:	mov	byte ptr ds:[USE32_PROCESSING], bl	;@00682
	jmp	@@1	;@00686
@@57:	mov	byte ptr ds:[NO_EXT_DICTIONARY], bl	;@00689
	jmp	@@1	;@0068D
@@58:	call	GET_CHAR	;@00690
	cmp	al, 2Bh	;@00693
	je	@@59	;@00695
	cmp	al, 2Dh	;@00697
	je	@@60	;@00699
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@0069B
@@59:	mov	byte ptr ds:[EXT_MEMORY_ENABLED], 1	;@0069F
	jmp	@@1	;@006A4
@@60:	mov	byte ptr ds:[EXT_MEMORY_ENABLED], 0	;@006A7
	jmp	@@1	;@006AC
@@61:	call	GET_CHAR	;@006AF
	cmp	al, 2Bh	;@006B2
	je	@@62	;@006B4
	cmp	al, 2Dh	;@006B6
	je	@@63	;@006B8
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@006BA
@@62:	mov	byte ptr ds:[EMS_ENABLED], 1	;@006BE
	jmp	@@1	;@006C3
@@63:	mov	byte ptr ds:[EMS_ENABLED], 0	;@006C6
	jmp	@@1	;@006CB
@@64:	pop	cx	;@006CE
	mov	bx, 1	;@006CF
	call	GET_CHAR	;@006D2
	cmp	al, 64h	;@006D5
	je	@@65	;@006D7
	cmp	al, 77h	;@006D9
	je	@@66	;@006DB
	cmp	al, 6Fh	;@006DD
	je	@@67	;@006DF
	cmp	al, 70h	;@006E1
	je	@@68	;@006E3
	jmp	@@78	;@006E5
@@65:	mov	byte ptr ds:[OUTPUT_PLATFORM], 1	;@006E8
	jmp	short @@69	;@006ED
@@66:	mov	byte ptr ds:[OUTPUT_PLATFORM], 2	;@006EF
	jmp	short @@69	;@006F4
@@67:	mov	byte ptr ds:[OUTPUT_PLATFORM], 3	;@006F6
	jmp	short @@69	;@006FB
@@68:	mov	byte ptr ds:[OUTPUT_PLATFORM], 4	;@006FD
@@69:	call	GET_CHAR	;@00702
	cmp	al, 63h	;@00705
	je	@@70	;@00707
	cmp	al, 65h	;@00709
	je	@@71	;@0070B
	cmp	al, 64h	;@0070D
	je	@@72	;@0070F
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00711
	jmp	@@1	;@00715
@@70:	mov	byte ptr ds:[OUTPUT_PLATFORM], 1	;@00718
	mov	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@0071D
	mov	ax, 6F63h	;@00722
	mov	bl, 6Dh	;@00725
	call	SET_OUTPUT_EXTENSION	;@00727
	jmp	@@1	;@0072A
@@71:	mov	byte ptr ds:[OUTPUT_FILE_KIND], 2	;@0072D
	jmp	@@1	;@00732
@@72:	mov	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@00735
	mov	ax, 6C64h	;@0073A
	mov	bl, 6Ch	;@0073D
	call	SET_OUTPUT_EXTENSION	;@0073F
	jmp	@@1	;@00742
@@73:	pop	cx	;@00745
	mov	bx, 1	;@00746
	call	GET_CHAR	;@00749
	cmp	al, 2Bh	;@0074C
	je	@@74	;@0074E
	cmp	al, 2Dh	;@00750
	je	@@75	;@00752
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00754
@@74:	mov	byte ptr ds:[HONOR_DOSSEG], bl	;@00758
	jmp	@@1	;@0075C
@@75:	mov	byte ptr ds:[HONOR_DOSSEG], bh	;@0075F
	jmp	@@1	;@00763
@@76:	pop	cx	;@00766
	call	GET_CHAR	;@00767
	cmp	al, 78h	;@0076A
	jne	@@77	;@0076C
	jmp	@@58	;@0076E
@@77:	cmp	al, 65h	;@00771
	jne	@@78	;@00773
	jmp	@@61	;@00775
@@78:	xor	ax, ax	;@00778
	push	ax	;@0077A
	mov	ax, M_UNKNOWN_OPTION	;@0077B
	push	ax	;@0077E
	call	FATAL	;@0077F
@@79:	xor	ax, ax	;@00782
	push	ax	;@00784
	mov	ax, M_BAD_PARAM_CHAR	;@00785
	push	ax	;@00788
	call	FATAL	;@00789
@@80:	call	GET_CHAR	;@0078C
	cmp	al, 2Dh	;@0078F
	je	@@82	;@00791
	cmp	al, 2Bh	;@00793
	je	@@81	;@00795
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00797
	jmp	@@37	;@0079B
@@81:	mov	bx, 3	;@0079E
	jmp	short @@83	;@007A1
@@82:	mov	bx, 4	;@007A3
@@83:	cmp	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 1	;@007A6
	je	@@84	;@007AB
	pop	cx	;@007AD
	jmp	@@1	;@007AE
@@84:	mov	word ptr ds:[DEBUG_TOKEN_PENDING], bx	;@007B1
	pop	cx	;@007B5
	jmp	short @@94	;@007B6
@@85:	pop	cx	;@007B8
	call	GET_CHAR	;@007B9
	cmp	al, 2Dh	;@007BC
	je	@@87	;@007BE
	cmp	al, 2Bh	;@007C0
	je	@@86	;@007C2
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@007C4
@@86:	mov	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 1	;@007C8
	jmp	@@1	;@007CD
@@87:	mov	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0	;@007D0
	jmp	@@1	;@007D5
@@88:	pop	cx	;@007D8
	call	GET_CHAR	;@007D9
	cmp	al, 32h	;@007DC
	je	@@89	;@007DE
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@007E0
	jmp	@@1	;@007E4
@@89:	mov	byte ptr ds:[OPTION_Z2], 1	;@007E7
	jmp	@@1	;@007EC
@@90:	pop	cx	;@007EF
	call	GET_CHAR	;@007F0
	cmp	al, 23h	;@007F3
	je	@@95	;@007F5
	cmp	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 1	;@007F7
	jne	@@91	;@007FC
	cmp	al, 2Dh	;@007FE
	jne	@@92	;@00800
	mov	bh, 2	;@00802
	jmp	short @@93	;@00804
@@91:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00806
	jmp	@@1	;@0080A
@@92:	or	byte ptr ds:[OVERLAYS_ENABLED], 1	;@0080D
	mov	bh, 1	;@00812
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00814
@@93:	mov	bl, 1	;@00818
	mov	word ptr ds:[OVERLAY_TOKEN_PENDING], bx	;@0081A
@@94:	mov	al, 0FFh	;@0081E
	mov	ah, 2	;@00820
	dec	byte ptr ds:[FIELD_NAME_COUNT]	;@00822
	mov	byte ptr ds:[NAME_HAS_EXTENSION], 1	;@00826
	jmp	@@7	;@0082B
@@95:	call	GET_HEX_DIGIT	;@0082E
	mov	cl, 4	;@00831
	shl	ax, cl	;@00833
	mov	bl, al	;@00835
	call	GET_HEX_DIGIT	;@00837
	add	al, bl	;@0083A
	mov	ah, al	;@0083C
	mov	al, 0CDh	;@0083E
	mov	word ptr ds:[OVERLAY_INT_INSTRUCTION], ax	;@00840
	jmp	@@1	;@00843
@@96:	pop	cx	;@00846
	mov	cx, 80h	;@00847
	mov	ax, cx	;@0084A
	call	TABLE_ALLOC	;@0084C
	mov	word ptr ds:[LIB_SEARCH_PATHS], di	;@0084F
	dec	cx	;@00853
	push	ds	;@00854
	pop	es	;@00855
@@97:	call	GET_CHAR	;@00856
	push	ds	;@00859
	pop	es	;@0085A
	xor	bx, bx	;@0085B
	mov	bl, al	;@0085D
	cmp	byte ptr cs:OPTION_CHAR_CLASS[bx], 1	;@0085F
	je	@@98	;@00865
	stosb	;@00867
	loop	@@97	;@00868
@@98:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@0086A
	xor	ax, ax	;@0086E
	stosb	;@00870
	mov	word ptr ds:[TABLE_ALLOC_PTR], di	;@00871
	jmp	@@1	;@00875
@@99:	pop	cx	;@00878
	call	GET_CHAR	;@00879
	cmp	al, 2Dh	;@0087C
	je	@@100	;@0087E
	cmp	al, 3Dh	;@00880
	je	@@101	;@00882
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00884
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@00888
	jmp	@@1	;@0088D
@@100:	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 0	;@00890
	jmp	@@1	;@00895
@@101:	call	GET_NUMBER	;@00898
	jb	@@102	;@0089B
	mov	word ptr ds:[PACK_CODE_LIMIT], bx	;@0089D
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@008A1
	jmp	@@1	;@008A6
@@102:	xor	ax, ax	;@008A9
	push	ax	;@008AB
	mov	ax, M_BAD_PACK_SIZE	;@008AC
	push	ax	;@008AF
	call	ERROR	;@008B0
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 0	;@008B3
	jmp	@@1	;@008B8
@@103:	pop	cx	;@008BB
	call	GET_CHAR	;@008BC
	cmp	al, 3Dh	;@008BF
	jne	@@104	;@008C1
	call	GET_NUMBER	;@008C3
	jb	@@104	;@008C6
	mov	word ptr ds:[NE_SEGMENT_ALIGNMENT], bx	;@008C8
	jmp	@@1	;@008CC
@@104:	xor	ax, ax	;@008CF
	push	ax	;@008D1
	mov	ax, M_BAD_ALIGN_SIZE	;@008D2
	push	ax	;@008D5
	call	ERROR	;@008D6
	jmp	@@1	;@008D9
@@105:	jmp	SHOW_SYNTAX	;@008DC
OPTION_CHAR_CLASS	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0	;@008DF
	db	0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 2, 0, 2, 2, 2, 2, 2, 2, 2
	db	0, 1, 3, 1, 2, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 0, 0, 0
	db	0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 0, 2, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 2
	db	2, 0, 'tlink.cfg', 0

; READ_FIELD: one comma-separated command field into a list of name records (DI = the
; list head, 138h-140h; SI = CS address of the default extension; BX = a list whose first
; name, up to its '.', is used when the field is empty, or 0). While CONFIG_FILE_STATE is
; FFh (TLINK.CFG not found yet, so it looks again on each call) it first looks for TLINK.CFG
; (SEARCH_FILE, then the program's directory on DOS 3+) and opens it as the response input.
; Opens '@file' response files (not nested), adds the default extension to names without
; one, counts names in FIELD_NAME_COUNT. Returns BL = 1 when an extension was added. Called
; five times by GET_OPTIONS (formerly READ_CONFIG).
READ_FIELD:	push	bp	;@00969
	mov	bp, sp	;@0096A
	sub	sp, 8Ah	;@0096C
	mov	word ptr [bp+RC_DEFAULT_LIST], bx	;@00970
	mov	word ptr [bp+RC_DEFAULT_EXT], si	;@00973
	mov	byte ptr [bp+RC_EXT_ADDED], 0	;@00976
	mov	word ptr [bp+RC_LIST_TAIL], di	;@0097A
	mov	byte ptr ds:[FIELD_NAME_COUNT], 0	;@0097D
	cmp	byte ptr ds:[CONFIG_FILE_STATE], 0FFh	;@00982
	je	@@1	;@00987
	jmp	@@4	;@00989
@@1:	push	cs	;@0098C
	mov	ax, offset OPTION_CHAR_CLASS+80h	;@0098D
	push	ax	;@00990
	call	SEARCH_FILE	;@00991
	jb	@@2	;@00994
	push	ss	;@00996
	lea	ax, [bp+RC_CFG_PATH]	;@00997
	push	ax	;@0099B
	push	cs	;@0099C
	mov	ax, offset OPTION_CHAR_CLASS+80h	;@0099D
	push	ax	;@009A0
	call	far ptr STRING_COPY	;@009A1
	jmp	short @@3	;@009A6
@@2:	mov	ah, 30h	;@009A8
	int	21h	;@009AA
	cmp	al, 3	;@009AC
	jb	@@4	;@009AE
	call	FIND_PROGRAM_PATH	;@009B0
	jb	@@4	;@009B3
	push	ss	;@009B5
	lea	cx, [bp+RC_CFG_PATH]	;@009B6
	push	cx	;@009BA
	push	ss	;@009BB
	push	cx	;@009BC
	push	dx	;@009BD
	push	ax	;@009BE
	call	far ptr STRING_COPY	;@009BF
	call	far ptr STRING_LENGTH	;@009C4
	push	ss	;@009C9
	pop	es	;@009CA
	lea	di, [bp+RC_CFG_PATH]	;@009CB
	add	di, ax	;@009CF
	mov	cx, ax	;@009D1
	mov	al, 5Ch	;@009D3
	std	;@009D5
	repne scasb	;@009D6
	cld	;@009D8
	jne	@@4	;@009D9
	add	di, 2	;@009DB
	push	ds	;@009DE
	push	cs	;@009DF
	pop	ds	;@009E0
	mov	si, offset OPTION_CHAR_CLASS+80h	;@009E1
	mov	cx, 0Ah	;@009E4
	rep movsb	;@009E7
	xor	ax, ax	;@009E9
	stosb	;@009EB
	pop	ds	;@009EC
	push	ss	;@009ED
	lea	ax, [bp+RC_CFG_PATH]	;@009EE
	push	ax	;@009F2
	call	SEARCH_FILE	;@009F3
	jb	@@4	;@009F6
@@3:	mov	byte ptr ds:[CONFIG_FILE_STATE], 1	;@009F8
	push	ds	;@009FD
	push	ss	;@009FE
	pop	ds	;@009FF
	lea	dx, [bp+RC_CFG_PATH]	;@00A00
	mov	ax, 3D00h	;@00A04
	call	OPEN_FILE	;@00A07
	pop	ds	;@00A0A
	mov	word ptr ds:[RESPONSE_FILE_HANDLE], ax	;@00A0B
	mov	byte ptr ds:[END_OF_INPUT], 0	;@00A0E
	mov	byte ptr ds:[AFTER_SEPARATOR], 1	;@00A13
@@4:	mov	byte ptr ds:[NAME_HAS_EXTENSION], 0	;@00A18
@@5:	call	NEXT_CMDLINE_CHAR	;@00A1D
	jb	@@5	;@00A20
	lahf	;@00A22
	je	@@6	;@00A23
	cmp	word ptr [bp+RC_DEFAULT_LIST], 0	;@00A25
	jne	@@6	;@00A29
	jmp	@@16	;@00A2B
@@6:	push	ax	;@00A2E
	mov	ax, 64h	;@00A2F
	call	TABLE_ALLOC	;@00A32
	pop	ax	;@00A35
	push	ds	;@00A36
	pop	es	;@00A37
	mov	bx, di	;@00A38
	cmp	al, 40h	;@00A3A
	je	@@7	;@00A3C
	mov	bx, word ptr [bp+RC_LIST_TAIL]	;@00A3E
	mov	word ptr [bx], di	;@00A41
	mov	word ptr [bp+RC_LIST_TAIL], di	;@00A43
	push	ax	;@00A46
	xor	ax, ax	;@00A47
	stosw	;@00A49
	pop	ax	;@00A4A
	mov	bx, di	;@00A4B
@@7:	sahf	;@00A4D
	je	@@11	;@00A4E
	mov	si, word ptr [bp+RC_DEFAULT_LIST]	;@00A50
@@8:	cmp	byte ptr [si+2], 0FFh	;@00A53
	jne	@@9	;@00A57
	mov	si, word ptr [si]	;@00A59
	or	si, si	;@00A5B
	jne	@@8	;@00A5D
@@9:	inc	si	;@00A5F
	inc	si	;@00A60
@@10:	lodsb	;@00A61
	stosb	;@00A62
	cmp	al, 2Eh	;@00A63
	jne	@@10	;@00A65
	cmp	byte ptr [si], 2Eh	;@00A67
	je	@@10	;@00A6A
	cmp	byte ptr [si], 5Ch	;@00A6C
	je	@@10	;@00A6F
	mov	word ptr ds:[TABLE_ALLOC_PTR], di	;@00A71
	mov	word ptr [bp+RC_DEFAULT_LIST], 0	;@00A75
	jmp	short @@14	;@00A7A
@@11:	mov	word ptr [bp+RC_DEFAULT_LIST], 0	;@00A7C
@@12:	stosb	;@00A81
	push	es	;@00A82
	call	NEXT_CMDLINE_CHAR	;@00A83
	pop	es	;@00A86
	je	@@12	;@00A87
	xor	al, al	;@00A89
	stosb	;@00A8B
	cmp	byte ptr [bx], 40h	;@00A8C
	jne	@@13	;@00A8F
	cmp	word ptr ds:[RESPONSE_FILE_HANDLE], -1	;@00A91
	jne	@@13	;@00A96
	mov	word ptr ds:[TABLE_ALLOC_PTR], bx	;@00A98
	lea	dx, [bx+1]	;@00A9C
	mov	ax, 3D00h	;@00A9F
	call	OPEN_FILE	;@00AA2
	mov	word ptr ds:[RESPONSE_FILE_HANDLE], ax	;@00AA5
	mov	byte ptr ds:[END_OF_INPUT], 0	;@00AA8
	mov	al, 1	;@00AAD
	mov	byte ptr ds:[AFTER_SEPARATOR], al	;@00AAF
	jmp	@@4	;@00AB2
@@13:	cmp	byte ptr ds:[NAME_HAS_EXTENSION], 1	;@00AB5
	je	@@15	;@00ABA
@@14:	dec	di	;@00ABC
	mov	cx, 4	;@00ABD
	mov	si, word ptr [bp+RC_DEFAULT_EXT]	;@00AC0
	push	ds	;@00AC3
	push	cs	;@00AC4
	pop	ds	;@00AC5
	rep movsb	;@00AC6
	pop	ds	;@00AC8
	xor	al, al	;@00AC9
	stosb	;@00ACB
	mov	byte ptr [bp+RC_EXT_ADDED], 1	;@00ACC
@@15:	inc	byte ptr ds:[FIELD_NAME_COUNT]	;@00AD0
	mov	word ptr ds:[TABLE_ALLOC_PTR], di	;@00AD4
	cmp	ah, 2	;@00AD8
	jae	@@16	;@00ADB
	jmp	@@4	;@00ADD
@@16:	mov	bl, byte ptr [bp+RC_EXT_ADDED]	;@00AE0
	mov	sp, bp	;@00AE3
	pop	bp	;@00AE5
	ret	;@00AE6

; GET_OPTIONS: the option defaults (/P on with 2000h, /A 200h, the switch character), points
; DATA_SEGMENT_PTR at DATA_SEGMENT, then the five command fields with READ_FIELD: object
; files (.obj; no names -> SHOW_SYNTAX), output (.exe, .com or .dll; default name from the
; first object file), map (.map; default from the output name), libraries (.lib) and the .def
; file. TLINK.CFG and '@' response files are read as part of these fields.
GET_OPTIONS:	mov	di, 120h	;@00AE7
	mov	cx, 28h	;@00AEA
	xor	ax, ax	;@00AED
	push	ds	;@00AEF
	pop	es	;@00AF0
	rep stosb	;@00AF1
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@00AF3
	mov	word ptr ds:[PACK_CODE_LIMIT], 2000h	;@00AF8
	mov	word ptr ds:[NE_SEGMENT_ALIGNMENT], 200h	;@00AFE
	mov	word ptr ds:[DATA_SEGMENT_PTR], offset DATA_SEGMENT	;@00B04
	mov	word ptr ds:[DATA_SEGMENT_PTR+2], 1Fh	;@00B0A
	call	GET_SWITCH_CHAR	;@00B10
	mov	byte ptr ds:[SWITCH_CHAR], al	;@00B13
	xor	ax, ax	;@00B16
	mov	word ptr ds:[OVERLAY_TOKEN_PENDING], ax	;@00B18
	mov	word ptr ds:[DEBUG_TOKEN_PENDING], ax	;@00B1B
	mov	byte ptr ds:[END_OF_INPUT], al	;@00B1E
	dec	ax	;@00B21
	mov	byte ptr ds:[PREV_AFTER_SEPARATOR], al	;@00B22
	mov	byte ptr ds:[AFTER_SEPARATOR], al	;@00B25
	mov	word ptr ds:[CMDLINE_INDEX], 1	;@00B28
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 1	;@00B2E
	mov	si, offset EXTENSIONS	;@00B33
	mov	di, 138h	;@00B36
	xor	bx, bx	;@00B39
	call	READ_FIELD	;@00B3B
	cmp	byte ptr ds:[FIELD_NAME_COUNT], 0	;@00B3E
	je	SHOW_SYNTAX	;@00B43
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 0	;@00B45
	mov	si, offset EXTENSIONS+18h	;@00B4A
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@00B4D
	je	@@1	;@00B52
	mov	si, offset EXTENSIONS+8	;@00B54
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@00B57
	je	@@1	;@00B5C
	mov	si, offset EXTENSIONS+4	;@00B5E
@@1:	mov	di, 13Ah	;@00B61
	mov	bx, word ptr ds:[OBJ_FILE_LIST]	;@00B64
	call	READ_FIELD	;@00B68
	mov	byte ptr ds:[OUTPUT_EXT_DEFAULTED], bl	;@00B6B
	mov	byte ptr ds:[OUTPUT_NAME_KNOWN], 1	;@00B6F
	mov	si, offset EXTENSIONS+0Ch	;@00B74
	mov	di, 13Ch	;@00B77
	mov	bx, word ptr ds:[OUTPUT_NAME_LIST]	;@00B7A
	call	READ_FIELD	;@00B7E
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 1	;@00B81
	mov	si, offset EXTENSIONS+10h	;@00B86
	mov	di, 13Eh	;@00B89
	xor	bx, bx	;@00B8C
	call	READ_FIELD	;@00B8E
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 0	;@00B91
	mov	si, offset EXTENSIONS+14h	;@00B96
	mov	di, 140h	;@00B99
	xor	bx, bx	;@00B9C
	call	READ_FIELD	;@00B9E
	ret	;@00BA1

; SHOW_SYNTAX: print TLINK's usage text and end (FAIL_EXIT); for /h, /H, /? and when the
; command gives no object file.
SHOW_SYNTAX:	call	CONSOLE_ON	;@00BA2
	call	PUT_INLINE	;@00BA5
	db	';Syntax: TLINK objfiles, exefile, mapfile, libfile', 's, deffile'	;@00BA8
	call	PUT_NEWLINE	;@00BE4
	call	PUT_INLINE	;@00BE7
	db	'&@xxxx indicates use response file xxxx'	;@00BEA
	call	PUT_NEWLINE	;@00C11
	call	PUT_INLINE	;@00C14
	db	'#Options: /m = map file with publics'	;@00C17
	call	PUT_NEWLINE	;@00C3B
	call	PUT_INLINE	;@00C3E
	db	'          /x = no map file at all'	;@00C41
	call	PUT_NEWLINE	;@00C62
	call	PUT_INLINE	;@00C65
	db	'%         /i = initialize all segments'	;@00C68
	call	PUT_NEWLINE	;@00C8E
	call	PUT_INLINE	;@00C91
	db	')         /l = include source line numbers'	;@00C94
	call	PUT_NEWLINE	;@00CBE
	call	PUT_INLINE	;@00CC1
	db	'*         /L = specify library search paths'	;@00CC4
	call	PUT_NEWLINE	;@00CEF
	call	PUT_INLINE	;@00CF2
	db	'&         /s = detailed map of segments'	;@00CF5
	call	PUT_NEWLINE	;@00D1C
	call	PUT_INLINE	;@00D1F
	db	'"         /n = no default libraries'	;@00D22
	call	PUT_NEWLINE	;@00D45
	call	PUT_INLINE	;@00D48
	db	'4         /d = warn if duplicate symbols in librar', 'ies'	;@00D4B
	call	PUT_NEWLINE	;@00D80
	call	PUT_INLINE	;@00D83
	db	'/         /c = lower case significant in symbols'	;@00D86
	call	PUT_NEWLINE	;@00DB6
	call	PUT_INLINE	;@00DB9
	db	'&         /3 = enable 32-bit processing'	;@00DBC
	call	PUT_NEWLINE	;@00DE3
	call	PUT_INLINE	;@00DE6
	db	'5         /v = include full symbolic debug informa', 'tion'	;@00DE9
	call	PUT_NEWLINE	;@00E1F
	call	PUT_INLINE	;@00E22
	db	'(         /e = ignore Extended Dictionary'	;@00E25
	call	PUT_NEWLINE	;@00E4E
	call	PUT_INLINE	;@00E51
	db	'+         /t = create COM file (same as /Tc)'	;@00E54
	call	PUT_NEWLINE	;@00E80
	call	PUT_INLINE	;@00E83
	db	1Ch, '         /o = overlay switch'	;@00E86
	call	PUT_NEWLINE	;@00EA3
	call	PUT_INLINE	;@00EA6
	db	'(         /P[=NNNNN] = pack code segments'	;@00EA9
	call	PUT_NEWLINE	;@00ED2
	call	PUT_INLINE	;@00ED5
	db	'6         /A=NNNN = set NewExe segment alignment f', 'actor'	;@00ED8
	call	PUT_NEWLINE	;@00F0F
	call	PUT_INLINE	;@00F12
	db	27h, '         /ye = expanded memory swapping'	;@00F15
	call	PUT_NEWLINE	;@00F3D
	call	PUT_INLINE	;@00F40
	db	27h, '         /yx = extended memory swapping'	;@00F43
	call	PUT_NEWLINE	;@00F6B
	call	PUT_INLINE	;@00F6E
	db	'1         /C  = case sensitive exports and imports'	;@00F71
	call	PUT_NEWLINE	;@00FA3
	call	PUT_INLINE	;@00FA6
	db	'(         /Txx = specify output file type'	;@00FA9
	call	PUT_NEWLINE	;@00FD2
	call	PUT_INLINE	;@00FD5
	db	22h, 9, '       /Tdx = DOS image (default)'	;@00FD8
	call	PUT_NEWLINE	;@00FFB
	call	PUT_INLINE	;@00FFE
	db	1Ch, 9, '       /Twx = Windows image'	;@01001
	call	PUT_NEWLINE	;@0101E
	call	PUT_INLINE	;@01021
	db	'9                (third letter can be c=COM, e=EXE', ', d=DLL)'	;@01024
	call	PUT_NEWLINE	;@0105E
	mov	word ptr ds:[OUTPUT_POINTER], di	;@01061
	call	CONSOLE_OFF	;@01065
	call	FAIL_EXIT	;@01068
; EXTENSIONS: the extensions TLINK knows, 4 bytes each.
EXTENSIONS	db	'.obj.exe.dll.map.lib.def.com', 0, 0, 0, 0, 0, 0, 0, 0, 0	;@0106B
; P1_COMENT_E0: pass 1, Borland COMENT class E0h (debug information).
P1_COMENT_E0:	cmp	byte ptr ds:[MODULE_ORIGIN], 2	;@01090
	je	@@3	;@01095
	sub	bx, bx	;@01097
	add	bl, byte ptr [si]	;@01099
	jge	@@1	;@0109B
	inc	si	;@0109D
	sub	bl, 80h	;@0109E
	mov	bh, bl	;@010A1
	mov	bl, byte ptr [si]	;@010A3
@@1:	inc	si	;@010A5
	cmp	bx, 18h	;@010A6
	jb	@@2	;@010A9
	add	bx, word ptr ds:[MODULE_TYPE_BASE]	;@010AB
@@2:	mov	di, word ptr ds:[LAST_EXTERN_NAME]	;@010AF
	push	di	;@010B3
	and	di, 3	;@010B4
	shl	di, 1	;@010B7
	shl	di, 1	;@010B9
	shl	di, 1	;@010BB
	mov	es, word ptr [di+NAME_POOL_SEGMENTS]	;@010BD
	pop	di	;@010C1
	mov	word ptr es:[di-6], bx	;@010C2
@@3:	ret	;@010C6

; P1_COMENT_E1: pass 1, Borland COMENT class E1h (debug information).
P1_COMENT_E1:	sub	bx, bx	;@010C7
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
@@2:	mov	di, word ptr ds:[LAST_SYMBOL]	;@010DF
	push	di	;@010E3
	and	di, 3	;@010E4
	shl	di, 1	;@010E7
	shl	di, 1	;@010E9
	shl	di, 1	;@010EB
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@010ED
	pop	di	;@010F1
	mov	word ptr es:[di+SY_DEBUG_TYPE], bx	;@010F2
	lodsb	;@010F6
	or	byte ptr es:[di+SY_DEBUG_FLAGS], al	;@010F7
	ret	;@010FB

; BAD_COMENT_E2, BAD_COMENT_E4: the exits of P1_COMENT_E2 and P1_COMENT_E4 for a record
; that overruns its end; two NOPs that fall into BAD_COMENT.
BAD_COMENT_E2:	nop	;@010FC
; BAD_COMENT_E4: entry for a bad class E4h record (second NOP).
BAD_COMENT_E4:	nop	;@010FD

; BAD_COMENT: a malformed Borland COMENT record ("Bad object file").
BAD_COMENT:	call	BAD_OBJECT	;@010FE

; P1_COMENT_E2: pass 1, Borland COMENT class E2h (debug information).
P1_COMENT_E2:	cmp	si, word ptr ds:[RECORD_END]	;@01101
	jb	@@2	;@01105
	jne	BAD_COMENT_E2	;@01107
	ret	;@01109
@@1:	add	si, 4	;@0110A
	jmp	P1_COMENT_E2	;@0110D
@@2:	inc	word ptr [di+MD_MEMBER_COUNT]	;@0110F
	lodsb	;@01112
	cmp	al, 40h	;@01113
	je	@@1	;@01115
	cmp	al, 0C0h	;@01117
	je	@@1	;@01119
	lodsb	;@0111B
	cbw	;@0111C
	add	si, ax	;@0111D
	cmp	byte ptr [si], 80h	;@0111F
	sbb	si, -2	;@01122
	jmp	P1_COMENT_E2	;@01125
TYPE_COUNT_BYTES	label	byte
	db	1, 1, 1, 1, 2, 2, 2, 1, 2, 2, 2, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1	;@01127
	db	1, 1, 1, 1, 1, 1, 2, 2, 1, 1, 1, 2, 2, 2, 1, 1, 1, 1, 1, 1, 2
	db	1, 1, 0, 2, 1, 0, 2, 0, 0, 2, 1, 1

; P1_COMENT_E3: pass 1, Borland COMENT class E3h (a debug type definition): adds the
; number of type entries for its kind (0-2, byte table at 1127h) to MD_TYPE_COUNT and
; DEBUG_TYPES_TOTAL; on overflow of the total, error M_DEBUG_OVERFLOW and LINK_ERROR_FLAGS
; value 4 (overflow).
P1_COMENT_E3:	cmp	byte ptr [si], 80h	;@0115D
	sbb	si, -2	;@01160
	lodsb	;@01163
	cbw	;@01164
	add	si, ax	;@01165
	lodsw	;@01167
	lodsb	;@01168
	mov	bx, offset TYPE_COUNT_BYTES	;@01169
	xlat	byte ptr cs:[bx]	;@0116C
	cbw	;@0116E
	add	word ptr [di+MD_TYPE_COUNT], ax	;@0116F
	add	word ptr ds:[DEBUG_TYPES_TOTAL], ax	;@01172
	jb	@@2	;@01176
@@1:	ret	;@01178
@@2:	xor	ax, ax	;@01179
	push	ax	;@0117B
	mov	ax, M_DEBUG_OVERFLOW	;@0117C
	push	ax	;@0117F
	call	ERROR	;@01180
	or	byte ptr ds:[LINK_ERROR_FLAGS], 4	;@01183
	jmp	@@1	;@01188

; P1_COMENT_E4: pass 1, Borland COMENT class E4h (debug information).
P1_COMENT_E4:	cmp	si, word ptr ds:[RECORD_END]	;@0118A
	jb	@@2	;@0118E
	je	@@1	;@01190
	jmp	BAD_COMENT_E4	;@01192
@@1:	ret	;@01195
@@2:	inc	word ptr [di+MD_MEMBER_COUNT]	;@01196
	lodsb	;@01199
	lodsb	;@0119A
	cbw	;@0119B
	add	si, ax	;@0119C
	lodsw	;@0119E
	jmp	P1_COMENT_E4	;@0119F

; FIND_DEBUG_SCOPE: find, or add, the 17-byte entry for debug index BX (above 4000h) in the
; table at 7AAh/7AEh; returns it at ES:DI.
FIND_DEBUG_SCOPE:	push	ax	;@011A1
	push	bx	;@011A2
	sub	bx, 4001h	;@011A3
	shl	bx, 1	;@011A7
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@011A9
	mov	di, word ptr ds:[MODULE_DEBUG_SCOPE_BASE]	;@011AD
@@1:	cmp	di, word ptr ds:[DEBUG_SCOPE_TABLE_END]	;@011B1
	jae	@@2	;@011B5
	mov	es, word ptr ds:[DEBUG_SCOPE_TABLE_SEG]	;@011B7
	cmp	word ptr es:[di], bx	;@011BB
	je	@@4	;@011BE
	add	di, 11h	;@011C0
	jmp	@@1	;@011C3
@@2:	mov	di, 11h	;@011C5
	push	di	;@011C8
	mov	di, 7ACh	;@011C9
	call	POOL_ALLOC	;@011CC
	jae	@@3	;@011CF
	call	TABLE_OVERFLOW	;@011D1
@@3:	push	di	;@011D4
	mov	cx, 11h	;@011D5
	xor	ax, ax	;@011D8
	rep stosb	;@011DA
	pop	di	;@011DC
	mov	word ptr es:[di], bx	;@011DD
@@4:	pop	bx	;@011E0
	pop	ax	;@011E1
	ret	;@011E2

; P1_COMENT_E5: pass 1, Borland COMENT class E5h (debug information).
P1_COMENT_E5:	inc	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@011E3
	mov	ax, word ptr ds:[DEBUG_SCOPE_DEPTH]	;@011E7
	cmp	ax, word ptr ds:[MAX_MODULE_SCOPES]	;@011EA
	jbe	@@1	;@011EE
	mov	word ptr ds:[MAX_MODULE_SCOPES], ax	;@011F0
@@1:	sub	bx, bx	;@011F3
	add	bl, byte ptr [si]	;@011F5
	jge	@@2	;@011F7
	inc	si	;@011F9
	sub	bl, 80h	;@011FA
	mov	bh, bl	;@011FD
	mov	bl, byte ptr [si]	;@011FF
@@2:	inc	si	;@01201
	cmp	bx, 4000h	;@01202
	jg	E5_SCOPE_INDEX	;@01206
	inc	word ptr [di+MD_SCOPE_COUNT]	;@01208
	call	MARK_DEBUG_SEGMENT	;@0120B
	mov	word ptr ds:[CURRENT_DEBUG_SCOPE], 0FFFFh	;@0120E

; E5_END: keep the largest count of locals (367h) in 48Ch, and reset the count.
E5_END:	mov	ax, word ptr ds:[LOCAL_SYMBOL_COUNT]	;@01214
	cmp	ax, word ptr ds:[MAX_MODULE_LOCALS]	;@01217
	jbe	@@1	;@0121B
	mov	word ptr ds:[MAX_MODULE_LOCALS], ax	;@0121D
@@1:	mov	word ptr ds:[LOCAL_SYMBOL_COUNT], 0	;@01220
	ret	;@01226

; E5_SCOPE_INDEX: an E5h record whose index is above 4000h: count it in its scope entry.
E5_SCOPE_INDEX:	call	FIND_DEBUG_SCOPE	;@01227
	mov	word ptr ds:[CURRENT_DEBUG_SCOPE], bx	;@0122A
	inc	word ptr es:[di+DSC_SCOPE_COUNT]	;@0122E
	jmp	E5_END	;@01232

; COUNT_DEBUG_SYMBOLS: walk a debug record's symbol entries to its end, counting them; BX
; points at a table of extra lengths by entry kind (12BEh for E6h records).
COUNT_DEBUG_SYMBOLS:	cmp	si, word ptr ds:[RECORD_END]	;@01234
	jb	@@2	;@01238
	je	@@1	;@0123A
	jmp	BAD_COMENT	;@0123C
@@1:	ret	;@0123F
@@2:	lodsb	;@01240
	cbw	;@01241
	add	si, ax	;@01242
	cmp	byte ptr [si], 80h	;@01244
	sbb	si, -2	;@01247
	lodsb	;@0124A
	and	al, 7	;@0124B
	xlat	byte ptr cs:[bx]	;@0124D
	test	al, 80h	;@0124F
	je	@@3	;@01251
	inc	word ptr ds:[LOCAL_SYMBOL_COUNT]	;@01253
	cmp	byte ptr [si], 80h	;@01257
	sbb	si, -2	;@0125A
	cmp	al, 90h	;@0125D
	jb	@@3	;@0125F
	cmp	byte ptr [si], 80h	;@01261
	sbb	si, -2	;@01264
@@3:	push	bx	;@01267
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0	;@01268
	je	@@4	;@0126D
	mov	bx, word ptr ds:[CURRENT_DEBUG_SCOPE]	;@0126F
	cmp	bx, -1	;@01273
	je	@@4	;@01276
	push	di	;@01278
	call	FIND_DEBUG_SCOPE	;@01279
	inc	word ptr es:[di+DSC_SYMBOL_COUNT]	;@0127C
	pop	di	;@01280
	jmp	short @@5	;@01281
@@4:	inc	word ptr [di+MD_SYMBOL_COUNT]	;@01283
@@5:	pop	bx	;@01286
	and	ax, 7	;@01287
	add	si, ax	;@0128A
	jmp	COUNT_DEBUG_SYMBOLS	;@0128C
E6_EXTRA_LENGTHS	label	byte
	db	92h, 82h, 2, 2, 1, 4, 0, 0	;@0128E

; P1_COMENT_E6: pass 1, Borland COMENT class E6h (debug information).
P1_COMENT_E6:	mov	bx, offset E6_EXTRA_LENGTHS	;@01296
	call	COUNT_DEBUG_SYMBOLS	;@01299
	ret	;@0129C

; P1_COMENT_E7: pass 1, Borland COMENT class E7h (debug information).
P1_COMENT_E7:	dec	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@0129D
	jmp	E5_END	;@012A1

; P1_COMENT_E8: pass 1, Borland COMENT class E8h (debug information).
P1_COMENT_E8:	sub	bx, bx	;@012A4
	add	bl, byte ptr [si]	;@012A6
	jge	@@1	;@012A8
	inc	si	;@012AA
	sub	bl, 80h	;@012AB
	mov	bh, bl	;@012AE
	mov	bl, byte ptr [si]	;@012B0
@@1:	inc	si	;@012B2
	and	bx, bx	;@012B3
	jne	@@2	;@012B5
	inc	word ptr [di+MD_SOURCE_FILES]	;@012B7
@@2:	mov	word ptr ds:[CURRENT_SOURCE_FILE], 1	;@012BA
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh	;@012C0
	ret	;@012C6

; P1_COMENT_SKIP: pass 1, a Borland COMENT class TLINK has nothing to do with.
P1_COMENT_SKIP:	ret	;@012C7

; P1_COMENT_EA: pass 1, Borland COMENT class EAh (debug information).
P1_COMENT_EA:	lodsw	;@012C8
	mov	byte ptr [di+MD_COMPILER_FLAGS], al	;@012C9
	mov	byte ptr [di+MD_COMPILER_INFO], ah	;@012CC
	ret	;@012CF

; P1_COMENT_EB: pass 1, Borland COMENT class EBh (debug information).
P1_COMENT_EB:	cmp	byte ptr ds:[MODULE_ORIGIN], 2	;@012D0
	je	@@3	;@012D5
	mov	ah, 0	;@012D7
	call	HASH_NAME_DS	;@012D9
	mov	di, bx	;@012DC
	sub	bx, bx	;@012DE
	add	bl, byte ptr [si]	;@012E0
	jge	@@1	;@012E2
	inc	si	;@012E4
	sub	bl, 80h	;@012E5
	mov	bh, bl	;@012E8
	mov	bl, byte ptr [si]	;@012EA
@@1:	inc	si	;@012EC
	cmp	bx, 18h	;@012ED
	jb	@@2	;@012F0
	add	bx, word ptr ds:[MODULE_TYPE_BASE]	;@012F2
@@2:	mov	word ptr es:[di-6], bx	;@012F6
@@3:	ret	;@012FA

; P1_COMENT_EC: pass 1, Borland COMENT class ECh (debug information).
P1_COMENT_EC:	mov	ah, 0	;@012FB
	call	HASH_NAME_DS	;@012FD
	mov	di, word ptr es:[bx]	;@01300
	cmp	di, -1	;@01303
	je	@@3	;@01306
	push	di	;@01308
	and	di, 3	;@01309
	shl	di, 1	;@0130C
	shl	di, 1	;@0130E
	shl	di, 1	;@01310
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@01312
	pop	di	;@01316
	sub	bx, bx	;@01317
	add	bl, byte ptr [si]	;@01319
	jge	@@1	;@0131B
	inc	si	;@0131D
	sub	bl, 80h	;@0131E
	mov	bh, bl	;@01321
	mov	bl, byte ptr [si]	;@01323
@@1:	inc	si	;@01325
	cmp	bx, 18h	;@01326
	jb	@@2	;@01329
	add	bx, word ptr ds:[MODULE_TYPE_BASE]	;@0132B
@@2:	mov	word ptr es:[di+SY_DEBUG_TYPE], bx	;@0132F
	lodsb	;@01333
	or	byte ptr es:[di+SY_DEBUG_FLAGS], al	;@01334
@@3:	ret	;@01338

; P1_COMENT_ED: pass 1, Borland COMENT class EDh (debug information).
P1_COMENT_ED:	lodsb	;@01339
	and	al, al	;@0133A
	je	@@2	;@0133C
	lodsb	;@0133E
	cbw	;@0133F
	and	al, al	;@01340
	jns	@@1	;@01342
	sub	al, 80h	;@01344
	mov	ah, al	;@01346
	lodsb	;@01348
@@1:	add	word ptr [di+MD_OVERLOAD_COUNT], ax	;@01349
	ret	;@0134C
@@2:	mov	ax, word ptr ds:[DEBUG_SCOPE_DEPTH]	;@0134D
	or	word ptr ds:[HAS_SCOPE_CLASSES], ax	;@01350
	cmp	byte ptr [si], 80h	;@01354
	sbb	si, -2	;@01357
	add	si, 3	;@0135A
	lodsb	;@0135D
	cbw	;@0135E
	and	al, al	;@0135F
	jns	@@3	;@01361
	sub	al, 80h	;@01363
	mov	ah, al	;@01365
	lodsb	;@01367
@@3:	add	word ptr [di+MD_PARENT_COUNT], ax	;@01368
	inc	word ptr [di+MD_CLASS_COUNT]	;@0136B
	ret	;@0136E

; P1_COMENT_F8: pass 1, Borland COMENT class F8h (debug information).
P1_COMENT_F8:	mov	ah, 0	;@0136F
	call	HASH_NAME_DS	;@01371
	ret	;@01374

; P1_COMENT_EE: pass 1, Borland COMENT class EEh (debug information).
P1_COMENT_EE:	cmp	byte ptr ds:[OPTION_Z2], 1	;@01375
	je	@@2	;@0137A
	push	di	;@0137C
	sub	bx, bx	;@0137D
	add	bl, byte ptr [si]	;@0137F
	jge	@@1	;@01381
	inc	si	;@01383
	sub	bl, 80h	;@01384
	mov	bh, bl	;@01387
	mov	bl, byte ptr [si]	;@01389
@@1:	inc	si	;@0138B
	cmp	bx, 4000h	;@0138C
	jg	@@3	;@01390
	call	MARK_DEBUG_SEGMENT	;@01392
	mov	ax, word ptr ds:[RECORD_END]	;@01395
	sub	ax, si	;@01398
	shr	ax, 1	;@0139A
	pop	di	;@0139C
	add	word ptr [di+MD_EE_SIZE], ax	;@0139D
	inc	word ptr [di+MD_DEBUG_BLOCK_COUNT]	;@013A0
@@2:	mov	si, word ptr ds:[RECORD_END]	;@013A3
	ret	;@013A7
@@3:	add	sp, 2	;@013A8
	call	FIND_DEBUG_SCOPE	;@013AB
	mov	ax, word ptr ds:[RECORD_END]	;@013AE
	sub	ax, si	;@013B1
	shr	ax, 1	;@013B3
	add	word ptr es:[di+DSC_COVERAGE_SIZE], ax	;@013B5
	inc	word ptr es:[di+DSC_COVERAGE_COUNT]	;@013B9
	jmp	@@2	;@013BD
PASS1_COMENT_CLASSES	dw	P1_COMENT_E0, P1_COMENT_E1, P1_COMENT_E2, P1_COMENT_E3, P1_COMENT_E4, P1_COMENT_E5, P1_COMENT_E6, P1_COMENT_E7	;@013BF
	dw	P1_COMENT_E8, P1_COMENT_SKIP, P1_COMENT_EA, P1_COMENT_EB, P1_COMENT_EC, P1_COMENT_ED, P1_COMENT_EE, P1_COMENT_SKIP
	dw	P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP
	dw	P1_COMENT_F8

; MARK_BITMAP_SEGMENTS: at the end of a module, set SG_MARK in each of the module's segment
; entries whose bit is set in the bitmap at 18Ah (DEBUG_SEGMENT_BITMAP).
MARK_BITMAP_SEGMENTS:	mov	si, 18Ah	;@013F1
	mov	cx, word ptr ds:[MODULE_DEBUG_SEGMENTS]	;@013F4
	mov	di, word ptr ds:[MODULE_SEGMENT_BASE]	;@013F8
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@013FC
	mov	dx, word ptr ds:[SEGDEF_TABLE_END]	;@01400
	mov	ax, 1	;@01404
@@1:	test	word ptr [si], ax	;@01407
	je	@@2	;@01409
	mov	byte ptr es:[di+SG_MARK], 1	;@0140B
@@2:	shl	ax, 1	;@01410
	jb	@@4	;@01412
@@3:	add	di, 0Ah	;@01414
	cmp	di, dx	;@01417
	jb	@@1	;@01419
	ret	;@0141B
@@4:	rcl	ax, 1	;@0141C
	inc	si	;@0141E
	inc	si	;@0141F
	jmp	@@3	;@01420

; QUALIFY_LOCAL_NAME: make the counted name at SI module-local: two bytes longer, the
; module number ([186h]) in front.
QUALIFY_LOCAL_NAME:	mov	al, byte ptr [si]	;@01422
	add	al, 2	;@01424
	sub	si, 2	;@01426
	mov	byte ptr [si], al	;@01429
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@0142B
	mov	word ptr [si+1], ax	;@0142E
	ret	;@01431

; P1_THEADR: pass 1, THEADR (80h): a new module.
P1_THEADR:	cmp	byte ptr ds:[MODULE_NESTING], 0	;@01432
	je	@@1	;@01437
	mov	si, word ptr ds:[RECORD_END]	;@01439
	jmp	SKIP_RECORD	;@0143D
@@1:	dec	byte ptr ds:[MODULE_NESTING]	;@01440
	mov	word ptr ds:[LAST_NEEDED_SEGMENT], 0	;@01444
	mov	word ptr ds:[SEGDEF_COUNT], 0	;@0144A
	mov	word ptr ds:[LNAMES_TABLE_END], 0	;@01450
	mov	ah, 40h	;@01456
	cmp	byte ptr ds:[MODULE_ORIGIN], 1	;@01458
	jae	@@9	;@0145D
	mov	word ptr ds:[MODULE_LIBRARY_PAGE], 0	;@0145F
	cmp	word ptr [si], 4101h	;@01465
	jne	@@10	;@01469
	push	ax	;@0146B
	push	cx	;@0146C
	push	si	;@0146D
	push	di	;@0146E
	mov	word ptr ds:[MODULE_NAME_BUFFER], 4101h	;@0146F
	push	ds	;@01475
	pop	es	;@01476
	mov	bx, 92BBh	;@01477
	mov	si, bx	;@0147A
@@2:	cmp	byte ptr [bx], 3Ah	;@0147C
	je	@@3	;@0147F
	cmp	byte ptr [bx], 5Ch	;@01481
	je	@@3	;@01484
	cmp	byte ptr [bx], 2Fh	;@01486
	jne	@@4	;@01489
@@3:	lea	si, [bx+1]	;@0148B
@@4:	cmp	byte ptr [bx], 0	;@0148E
	je	@@5	;@01491
	inc	bx	;@01493
	jmp	@@2	;@01494
@@5:	mov	cx, bx	;@01496
	sub	cx, si	;@01498
	je	@@8	;@0149A
@@6:	dec	bx	;@0149C
	cmp	bx, si	;@0149D
	jb	@@7	;@0149F
	cmp	byte ptr [bx], 2Eh	;@014A1
	jne	@@6	;@014A4
	mov	cx, bx	;@014A6
	sub	cx, si	;@014A8
@@7:	mov	di, 2BCh	;@014AA
	cld	;@014AD
	mov	al, cl	;@014AE
	stosb	;@014B0
	rep movsb	;@014B1
@@8:	push	es	;@014B3
	pop	ds	;@014B4
	mov	si, 2BCh	;@014B5
	call	HASH_NAME_DS	;@014B8
	pop	di	;@014BB
	pop	si	;@014BC
	pop	cx	;@014BD
	pop	ax	;@014BE
	add	si, 2	;@014BF
	jmp	short @@11	;@014C2
@@9:	mov	ax, si	;@014C4
	sub	ax, 1253h	;@014C6
	sbb	dx, dx	;@014C9
	add	ax, word ptr ds:[BUFFER_FILE_POS]	;@014CB
	adc	dx, word ptr ds:[BUFFER_FILE_POS+2]	;@014CF
	div	word ptr ds:[LIBRARY_PAGE_SIZE]	;@014D3
	mov	word ptr ds:[MODULE_LIBRARY_PAGE], ax	;@014D7
	mov	ah, 40h	;@014DA
@@10:	call	HASH_NAME_DS	;@014DC
@@11:	push	ds	;@014DF
	pop	es	;@014E0
	mov	di, 52Ah	;@014E1
	mov	ax, bx	;@014E4
	stosw	;@014E6
	mov	ax, word ptr ds:[SEGDEF_TABLE_END]	;@014E7
	stosw	;@014EA
	mov	ax, word ptr ds:[EXTERN_TABLE_END]	;@014EB
	stosw	;@014EE
	mov	ax, word ptr ds:[MODULE_GROUPS_END]	;@014EF
	stosw	;@014F2
	mov	ax, word ptr ds:[DEBUG_SCOPE_TABLE_END]	;@014F3
	stosw	;@014F6
	xor	ax, ax	;@014F7
	cmp	byte ptr ds:[MODULE_ORIGIN], 2	;@014F9
	jne	@@12	;@014FE
	inc	ax	;@01500
@@12:	stosw	;@01501
	inc	di	;@01502
	inc	di	;@01503
	xor	ax, ax	;@01504
	mov	cx, 2Ah	;@01506
	rep stosb	;@01509
	mov	word ptr ds:[DEBUG_SCOPE_DEPTH], ax	;@0150B
	mov	di, 18Ah	;@0150E
	mov	cx, 40h	;@01511
	rep stosw	;@01514
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh	;@01516
	mov	word ptr ds:[CURRENT_SOURCE_FILE], 0FFFFh	;@0151C
	mov	word ptr ds:[LOCAL_SYMBOL_COUNT], 0	;@01522
	mov	word ptr ds:[HAS_SCOPE_CLASSES], 0	;@01528
	jmp	SKIP_RECORD	;@0152E

; P1_COMENT: pass 1, COMENT (88h): Microsoft and Borland comment classes.
P1_COMENT:	lodsw	;@01531
	cmp	byte ptr ds:[PASS_TWO_FLAG], 0	;@01532
	jne	@@1	;@01537
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@01539
	je	@@1	;@0153E
	cmp	ah, 0A0h	;@01540
	jne	@@1	;@01543
	call	COMENT_OMF_EXTENSION	;@01545
	jmp	@@13	;@01548
@@1:	mov	dx, offset STR_LIB	;@0154B
	or	ah, ah	;@0154E
	je	@@5	;@01550
	cmp	ah, 0A1h	;@01552
	je	@@6	;@01555
	cmp	ah, 9Fh	;@01557
	je	@@7	;@0155A
	xor	dx, dx	;@0155C
	cmp	ah, 0B4h	;@0155E
	je	@@7	;@01561
	cmp	byte ptr ds:[HONOR_DOSSEG], 1	;@01563
	jne	@@2	;@01568
	cmp	ah, 9Eh	;@0156A
	je	@@4	;@0156D
@@2:	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;@0156F
	je	@@3	;@01574
	mov	bl, ah	;@01576
	xor	bh, bh	;@01578
	sub	bx, 0E0h	;@0157A
	jl	@@3	;@0157E
	cmp	bx, 19h	;@01580
	jae	@@3	;@01583
	mov	di, 52Ah	;@01585
	shl	bx, 1	;@01588
	call	word ptr cs:PASS1_COMENT_CLASSES[bx]	;@0158A
	mov	byte ptr ds:[MODULE_DEBUG_KIND], 4	;@0158F
@@3:	jmp	@@13	;@01594
@@4:	mov	byte ptr ds:[DOSSEG_ORDER], 1	;@01597
	jmp	@@13	;@0159C
@@5:	jmp	@@13	;@0159F
@@6:	or	byte ptr ds:[MODULE_NEW_OMF_FLAG], 1	;@015A2
	jmp	@@13	;@015A7
@@7:	cmp	byte ptr ds:[NO_DEFAULT_LIBRARIES], 1	;@015AA
	je	@@3	;@015AF
	cmp	word ptr ds:[DEFAULT_LIB_SLOTS_LEFT], 0	;@015B1
	je	@@3	;@015B6
	mov	di, word ptr ds:[DEFAULT_LIB_NAMES_FREE]	;@015B8
	push	ds	;@015BC
	pop	es	;@015BD
	inc	di	;@015BE
	inc	di	;@015BF
	mov	cx, word ptr ds:[RECORD_END]	;@015C0
	sub	cx, si	;@015C4
	xor	bl, bl	;@015C6
@@8:	lodsb	;@015C8
	cmp	al, 41h	;@015C9
	jb	@@9	;@015CB
	cmp	al, 5Ah	;@015CD
	ja	@@9	;@015CF
	add	al, 20h	;@015D1
@@9:	cmp	di, word ptr ds:[DEFAULT_LIB_NAMES_END]	;@015D3
	jae	@@13	;@015D7
	stosb	;@015D9
	cmp	al, 5Ch	;@015DA
	je	@@10	;@015DC
	cmp	al, 3Ah	;@015DE
	je	@@10	;@015E0
	cmp	al, 2Fh	;@015E2
	je	@@10	;@015E4
	cmp	al, 2Eh	;@015E6
	jne	@@11	;@015E8
	mov	bl, 1	;@015EA
	jmp	short @@11	;@015EC
@@10:	xor	bl, bl	;@015EE
@@11:	loop	@@8	;@015F0
	and	dx, dx	;@015F2
	je	@@12	;@015F4
	and	bl, bl	;@015F6
	jne	@@12	;@015F8
	lea	ax, [di+4]	;@015FA
	cmp	ax, word ptr ds:[DEFAULT_LIB_NAMES_END]	;@015FD
	jae	@@13	;@01601
	mov	si, dx	;@01603
	push	ds	;@01605
	push	cs	;@01606
	pop	ds	;@01607
	movsw	;@01608
	movsw	;@01609
	pop	ds	;@0160A
@@12:	cmp	di, word ptr ds:[DEFAULT_LIB_NAMES_END]	;@0160B
	jae	@@13	;@0160F
	sub	al, al	;@01611
	stosb	;@01613
	mov	cx, di	;@01614
	mov	di, word ptr ds:[DEFAULT_LIB_NAMES_FREE]	;@01616
	inc	di	;@0161A
	inc	di	;@0161B
	sub	cx, di	;@0161C
	push	ds	;@0161E
	mov	si, 138h	;@0161F
	call	@@14	;@01622
	pop	ds	;@01625
	jb	@@13	;@01626
	push	ds	;@01628
	mov	si, 13Eh	;@01629
	call	@@14	;@0162C
	pop	ds	;@0162F
	jb	@@13	;@01630
	add	di, cx	;@01632
	xchg	word ptr ds:[DEFAULT_LIB_NAMES_FREE], di	;@01634
	push	si	;@01638
	mov	si, word ptr ds:[FILE_LIST_TAIL]	;@01639
	mov	word ptr [si], di	;@0163D
	mov	word ptr ds:[FILE_LIST_TAIL], di	;@0163F
	mov	word ptr [di], 0	;@01643
	pop	si	;@01647
	dec	word ptr ds:[DEFAULT_LIB_SLOTS_LEFT]	;@01648
@@13:	jmp	SKIP_RECORD	;@0164C
@@14:	mov	si, word ptr [si]	;@0164F
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@01651
	mov	ds, word ptr [bx]	;@01655
@@15:	cmp	si, 0	;@01657
	je	@@16	;@0165A
	push	word ptr [si]	;@0165C
	push	di	;@0165E
	push	cx	;@0165F
	inc	si	;@01660
	inc	si	;@01661
	repe cmpsb	;@01662
	pop	cx	;@01664
	pop	di	;@01665
	pop	si	;@01666
	jne	@@15	;@01667
	stc	;@01669
	ret	;@0166A
@@16:	clc	;@0166B
	ret	;@0166C

; P1_MODEND: pass 1, MODEND (8Ah): the end of a module, and its start address.
P1_MODEND:	inc	byte ptr ds:[MODULE_NESTING]	;@0166D
	mov	al, byte ptr [si]	;@01671
	cmp	al, 0C1h	;@01673
	jne	@@1	;@01675
	cmp	word ptr ds:[START_MODULE], -1	;@01677
	jne	@@1	;@0167C
	mov	di, word ptr ds:[CURRENT_MODULE_NUMBER]	;@0167E
	mov	word ptr ds:[START_MODULE], di	;@01682
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@01686
	jne	@@1	;@0168B
	inc	si	;@0168D
	call	DECODE_START	;@0168E
	mov	word ptr ds:[COM_ENTRY_OFFSET], cx	;@01691
@@1:	mov	ax, word ptr ds:[SEGDEF_COUNT]	;@01695
	cmp	byte ptr ds:[TRIM_MODULE_SEGMENTS], 1	;@01698
	jne	@@2	;@0169D
	cmp	ax, word ptr ds:[LAST_NEEDED_SEGMENT]	;@0169F
	jbe	@@2	;@016A3
	sub	ax, word ptr ds:[LAST_NEEDED_SEGMENT]	;@016A5
	nop	;@016A9
	mov	ah, 0Ah	;@016AA
	mul	ah	;@016AC
	nop	;@016AE
	sub	word ptr ds:[SEGDEF_TABLE_END], ax	;@016AF
	sub	word ptr ds:[SEGMENT_TABLE_END], ax	;@016B3
	mov	ax, word ptr ds:[LAST_NEEDED_SEGMENT]	;@016B7
@@2:	mov	word ptr ds:[MODULE_SEGMENT_COUNT], ax	;@016BA
	mov	bl, byte ptr ds:[MODULE_DEBUG_KIND]	;@016BD
	and	bx, 0FFh	;@016C1
	je	@@4	;@016C5
	cmp	word ptr ds:[HAS_SCOPE_CLASSES], 0	;@016C7
	je	@@3	;@016CC
	or	byte ptr ds:[MODULE_COMPILER_FLAGS], 80h	;@016CE
@@3:	mov	ax, word ptr ds:[MODULE_DEBUG_SEGMENTS]	;@016D3
	and	ax, ax	;@016D6
	je	@@4	;@016D8
	push	bx	;@016DA
	call	MARK_BITMAP_SEGMENTS	;@016DB
	pop	bx	;@016DE
@@4:	mov	ax, word ptr ds:[LOCAL_SYMBOL_COUNT]	;@016DF
	cmp	ax, word ptr ds:[MAX_MODULE_LOCALS]	;@016E2
	jbe	@@5	;@016E6
	mov	word ptr ds:[MAX_MODULE_LOCALS], ax	;@016E8
@@5:	mov	ax, word ptr ds:[MODULE_EE_SIZE]	;@016EB
	cmp	ax, word ptr ds:[MAX_COVERAGE_OFFSETS]	;@016EE
	jbe	@@6	;@016F2
	mov	word ptr ds:[MAX_COVERAGE_OFFSETS], ax	;@016F4
@@6:	mov	ax, word ptr ds:[MODULE_DEBUG_BLOCK_COUNT]	;@016F7
	cmp	ax, word ptr ds:[MAX_COVERAGE_RECORDS]	;@016FA
	jbe	@@7	;@016FE
	mov	word ptr ds:[MAX_COVERAGE_RECORDS], ax	;@01700
@@7:	mov	ax, word ptr ds:[MODULE_TYPE_COUNT]	;@01703
	add	word ptr ds:[MODULE_TYPE_BASE], ax	;@01706
	mov	cx, word ptr cs:BUILTIN_NAMES[bx]	;@0170A
	push	bx	;@0170F
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]	;@01710
	les	di, dword ptr [bx+PL_FREE]	;@01714
	add	di, cx	;@01717
	cmp	di, word ptr [bx]	;@01719
	jbe	@@8	;@0171B
	call	POOL_ALLOC_CHAIN	;@0171D
	pop	bx	;@01720
	jae	@@9	;@01721
	call	TABLE_OVERFLOW	;@01723
@@8:	xchg	word ptr [bx+PL_FREE], di	;@01726
	pop	bx	;@01729
@@9:	mov	word ptr ds:[LAST_MODULE_ENTRY], di	;@0172A
	mov	si, di	;@0172E
	and	si, 3	;@01730
	shl	si, 1	;@01733
	shl	si, 1	;@01735
	shl	si, 1	;@01737
	lea	si, [si+MODULE_POOLS]	;@01739
	mov	si, word ptr [si+PL_FREE]	;@0173D
	mov	word ptr ds:[CURRENT_MODULE_NUMBER], si	;@01740
	add	si, 38h	;@01744
	cmp	si, -80h	;@01747
	jbe	@@10	;@0174A
	and	si, 3	;@0174C
	inc	si	;@0174F
	mov	word ptr ds:[CURRENT_MODULE_NUMBER], si	;@01750
	mov	si, di	;@01754
	and	si, 3	;@01756
	shl	si, 1	;@01759
	shl	si, 1	;@0175B
	shl	si, 1	;@0175D
	lea	si, [si+MODULE_POOLS]	;@0175F
	mov	word ptr [si+PL_FREE], 0FF80h	;@01763
@@10:	mov	si, 52Ah	;@01768
	shr	cx, 1	;@0176B
	rep movsw	;@0176D
	rcl	cx, 1	;@0176F
	rep movsb	;@01771
	cmp	byte ptr ds:[MODULE_ORIGIN], 0	;@01773
	je	@@13	;@01778
	mov	si, word ptr ds:[RECORD_END]	;@0177A
	inc	si	;@0177E
	push	ds	;@0177F
	pop	es	;@01780
@@11:	mov	cx, word ptr ds:[INPUT_BUFFER_END]	;@01781
	sub	cx, si	;@01785
	cmp	cx, 2	;@01787
	jae	@@12	;@0178A
	call	REFILL_INPUT	;@0178C
	jmp	@@11	;@0178F
@@12:	sub	ax, ax	;@01791
	mov	di, si	;@01793
	shr	cx, 1	;@01795
	repe scasw	;@01797
	mov	si, di	;@01799
	je	@@11	;@0179B
	dec	si	;@0179D
	dec	si	;@0179E
	cmp	byte ptr [si], 1	;@0179F
	adc	si, ax	;@017A2
	jmp	NEXT_RECORD	;@017A4
@@13:	ret	;@017A7

; ALLOC_SYMBOL: a new symbol entry ([SYMBOL_ENTRY_SIZE] bytes) at ES:DI from the symbol pool
; ([SYMBOL_POOL_CURRENT], chained on when full; else GOTO_TABLE_OVERFLOW), cleared but for
; SY_STUB_OFFSET and SY_NEXT_IN_SEGMENT (FFFFh), and kept in LAST_SYMBOL.
ALLOC_SYMBOL:	push	ax	;@017A8
	push	cx	;@017A9
	mov	cx, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@017AA
	push	bx	;@017AE
	mov	bx, word ptr ds:[SYMBOL_POOL_CURRENT]	;@017AF
	les	di, dword ptr [bx+PL_FREE]	;@017B3
	add	di, cx	;@017B6
	cmp	di, word ptr [bx]	;@017B8
	ja	@@2	;@017BA
	xchg	word ptr [bx+PL_FREE], di	;@017BC
	pop	bx	;@017BF
@@1:	mov	word ptr ds:[LAST_SYMBOL], di	;@017C0
	push	di	;@017C4
	mov	al, 0	;@017C5
	cld	;@017C7
	rep stosb	;@017C8
	pop	di	;@017CA
	dec	word ptr es:[di+SY_STUB_OFFSET]	;@017CB
	dec	word ptr es:[di+SY_NEXT_IN_SEGMENT]	;@017CF
	pop	cx	;@017D3
	pop	ax	;@017D4
	ret	;@017D5
@@2:	call	POOL_ALLOC_CHAIN	;@017D6
	pop	bx	;@017D9
	jae	@@1	;@017DA
	jmp	GOTO_TABLE_OVERFLOW	;@017DC

; ADD_EXTERN: give the name at ES:BX a symbol if it has none (flags DL), and append the
; symbol to the module's list of externals (782h/784h).
ADD_EXTERN:	mov	ax, word ptr es:[bx]	;@017DF
	cmp	ax, 0FFFFh	;@017E2
	jne	@@1	;@017E5
	call	ALLOC_SYMBOL	;@017E7
	or	byte ptr es:[di+SY_FLAGS], dl	;@017EA
	mov	word ptr es:[di+SY_NAME], bx	;@017EE
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@017F2
	mov	word ptr es:[di+SY_MODULE], ax	;@017F5
	xchg	ax, di	;@017F9
	push	bx	;@017FA
	and	bx, 3	;@017FB
	shl	bx, 1	;@017FE
	shl	bx, 1	;@01800
	shl	bx, 1	;@01802
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@01804
	pop	bx	;@01808
	mov	word ptr es:[bx], ax	;@01809
@@1:	les	di, dword ptr ds:[EXTERN_TABLE_END]	;@0180C
	add	di, 2	;@01810
	cmp	di, word ptr ds:[EXTERN_TABLE_LIMIT]	;@01813
	jbe	@@2	;@01817
	mov	di, 2	;@01819
	push	di	;@0181C
	mov	di, 784h	;@0181D
	call	POOL_ALLOC	;@01820
	jae	@@3	;@01823
	call	TABLE_OVERFLOW	;@01825
@@2:	xchg	word ptr ds:[EXTERN_TABLE_END], di	;@01828
@@3:	mov	word ptr ds:[EXTERN_LIST_TAIL], di	;@0182C
	mov	word ptr es:[di], ax	;@01830
	ret	;@01833

; P1_EXTDEF_NAMES: the names of an EXTDEF or LEXTDEF record (DL: their flags).
P1_EXTDEF_NAMES:	mov	bx, word ptr ds:[LAST_EXTERN_NAME]	;@01834
	or	dl, 10h	;@01838
	jmp	short @@3	;@0183B
@@1:	test	dl, 4	;@0183D
	je	@@2	;@01840
	call	QUALIFY_LOCAL_NAME	;@01842
@@2:	mov	ah, 0	;@01845
	call	HASH_NAME_DS	;@01847
	call	ADD_EXTERN	;@0184A
	cmp	byte ptr [si], 80h	;@0184D
	sbb	si, -2	;@01850
@@3:	cmp	si, word ptr ds:[RECORD_END]	;@01853
	jb	@@1	;@01857
	mov	word ptr ds:[LAST_EXTERN_NAME], bx	;@01859
	jmp	SKIP_RECORD	;@0185D

; P1_EXTDEF: pass 1, EXTDEF (8Ch): external names.
P1_EXTDEF:	mov	dl, 0	;@01860
	jmp	P1_EXTDEF_NAMES	;@01862

; P1_LEXTDEF: pass 1, LEXTDEF (B4h): module-local external names.
P1_LEXTDEF:	mov	dl, 4	;@01864
	jmp	P1_EXTDEF_NAMES	;@01866

; READ_PUBDEF_BASE: skip a PUBDEF's group index and read its segment index. Returns in AX
; the segment's 10-byte entry (MODULE_SEGMENT_BASE + 10*(index-1), an 8-bit multiply) with DL 0,
; raising LAST_NEEDED_SEGMENT to the index; for index 0 (absolute base) DL 2 and AX 0 (the frame
; word is read and discarded); FFFFh for an index above 4000h.
READ_PUBDEF_BASE:	cmp	byte ptr [si], 80h	;@01868
	sbb	si, -2	;@0186B
	sub	bx, bx	;@0186E
	add	bl, byte ptr [si]	;@01870
	jge	@@1	;@01872
	inc	si	;@01874
	sub	bl, 80h	;@01875
	mov	bh, bl	;@01878
	mov	bl, byte ptr [si]	;@0187A
@@1:	inc	si	;@0187C
	or	bx, bx	;@0187D
	jne	@@2	;@0187F
	mov	dl, 2	;@01881
	lodsw	;@01883
	sub	ax, ax	;@01884
	jmp	short @@4	;@01886
@@2:	mov	dl, 0	;@01888
	cmp	bx, 4000h	;@0188A
	jg	@@5	;@0188E
	cmp	bx, word ptr ds:[LAST_NEEDED_SEGMENT]	;@01890
	jbe	@@3	;@01894
	mov	word ptr ds:[LAST_NEEDED_SEGMENT], bx	;@01896
@@3:	dec	bx	;@0189A
	xchg	ax, bx	;@0189B
	mov	ah, 0Ah	;@0189C
	mul	ah	;@0189E
	xchg	ax, bx	;@018A0
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@018A1
	xchg	ax, bx	;@018A5
@@4:	ret	;@018A6
@@5:	mov	ax, 0FFFFh	;@018A7
	jmp	@@4	;@018AA

; NAME_SYMBOL_WORD: for the name entry BX, the module that defines its symbol (SY_MODULE), in SI
; (DEFINE_PUBLIC, for the duplicate message).
NAME_SYMBOL_WORD:	push	bx	;@018AC
	and	bx, 3	;@018AD
	shl	bx, 1	;@018B0
	shl	bx, 1	;@018B2
	shl	bx, 1	;@018B4
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@018B6
	pop	bx	;@018BA
	mov	si, word ptr es:[bx]	;@018BB
	push	si	;@018BE
	and	si, 3	;@018BF
	shl	si, 1	;@018C2
	shl	si, 1	;@018C4
	shl	si, 1	;@018C6
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@018C8
	pop	si	;@018CC
	mov	si, word ptr es:[si+SY_MODULE]	;@018CD
	ret	;@018D1

; DEFINE_PUBLIC: define the public name at ES:BX from PUBDEF_BASE_SEGMENT, PUBLIC_OFFSET and
; PUBLIC_FLAGS, in a new symbol or over an external or a not yet allocated communal; a public of an
; overlay-class segment is chained on its SG_PUBLICS. A second definition is an error ("%s defined
; in module %s is duplicated"); in a library module (MODULE_ORIGIN 2) it is ignored, or a warning
; with /d.
DEFINE_PUBLIC:	cmp	word ptr es:[bx], -1	;@018D2
	je	@@1	;@018D6
	jmp	@@6	;@018D8
@@1:	call	ALLOC_SYMBOL	;@018DB
@@2:	mov	word ptr ds:[LAST_SYMBOL], di	;@018DE
	mov	ax, word ptr ds:[PUBDEF_BASE_SEGMENT]	;@018E2
	mov	word ptr es:[di], ax	;@018E5
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@018E8
	mov	word ptr es:[di+SY_MODULE], ax	;@018EB
	mov	ax, word ptr ds:[PUBLIC_OFFSET]	;@018EF
	mov	word ptr es:[di+SY_OFFSET], ax	;@018F2
	mov	ax, word ptr ds:[PUBLIC_OFFSET+2]	;@018F6
	mov	word ptr es:[di+SY_OFFSET+2], ax	;@018F9
	mov	word ptr es:[di+SY_NAME], bx	;@018FD
	mov	al, byte ptr ds:[PUBLIC_FLAGS]	;@01901
	mov	byte ptr es:[di+SY_FLAGS], al	;@01904
	test	al, 2	;@01908
	je	@@3	;@0190A
	mov	byte ptr es:[di+SY_DEBUG_FLAGS], 5	;@0190C
@@3:	mov	dx, 0FFFFh	;@01911
	push	bx	;@01914
	test	al, 2	;@01915
	jne	@@4	;@01917
	mov	bx, word ptr ds:[PUBDEF_BASE_SEGMENT]	;@01919
	mov	cx, word ptr ds:[OVERLAY_CLASS_NAME]	;@0191D
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@01921
	cmp	cx, word ptr es:[bx+SD_CLASS]	;@01925
	jne	@@4	;@01929
	mov	dx, di	;@0192B
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0192D
	xchg	word ptr es:[bx+SG_PUBLICS], dx	;@01931
	push	di	;@01935
	and	di, 3	;@01936
	shl	di, 1	;@01939
	shl	di, 1	;@0193B
	shl	di, 1	;@0193D
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@0193F
	pop	di	;@01943
	mov	word ptr es:[di+SY_NEXT_IN_SEGMENT], dx	;@01944
@@4:	pop	bx	;@01948
	push	bx	;@01949
	and	bx, 3	;@0194A
	shl	bx, 1	;@0194D
	shl	bx, 1	;@0194F
	shl	bx, 1	;@01951
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@01953
	pop	bx	;@01957
	mov	word ptr es:[bx], di	;@01958
@@5:	ret	;@0195B
@@6:	mov	di, word ptr es:[bx]	;@0195C
	push	di	;@0195F
	and	di, 3	;@01960
	shl	di, 1	;@01963
	shl	di, 1	;@01965
	shl	di, 1	;@01967
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@01969
	pop	di	;@0196D
	test	byte ptr es:[di+SY_FLAGS], 18h	;@0196E
	je	@@8	;@01973
	test	byte ptr es:[di+SY_FLAGS], 10h	;@01975
	je	@@7	;@0197A
	jmp	@@2	;@0197C
@@7:	cmp	word ptr es:[di], -2	;@0197F
	jb	@@8	;@01983
	jmp	@@2	;@01985
@@8:	cmp	byte ptr ds:[MODULE_ORIGIN], 1	;@01988
	jbe	@@9	;@0198D
	cmp	byte ptr ds:[WARN_DUPLICATE_SYMBOLS], 1	;@0198F
	jne	@@5	;@01994
@@9:	push	si	;@01996
	push	di	;@01997
	push	bx	;@01998
	push	di	;@01999
	push	ax	;@0199A
	push	dx	;@0199B
	push	bx	;@0199C
	call	NAME_SYMBOL_WORD	;@0199D
	mov	bx, si	;@019A0
	pop	si	;@019A2
	push	bx	;@019A3
	mov	di, 28h	;@019A4
	push	si	;@019A7
	and	si, 3	;@019A8
	shl	si, 1	;@019AB
	shl	si, 1	;@019AD
	shl	si, 1	;@019AF
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]	;@019B1
	pop	si	;@019B5
	cmp	byte ptr es:[si+NM_TEXT], 40h	;@019B6
	je	@@10	;@019BB
	call	COPY_NAME	;@019BD
	jmp	short @@11	;@019C0
@@10:	call	DEMANGLE_NAME	;@019C2
@@11:	pop	si	;@019C5
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@019C6
	and	si, -2	;@019CC
	cmp	si, word ptr ds:[CURRENT_MODULE_NUMBER]	;@019CF
	je	@@13	;@019D3
	push	si	;@019D5
	and	si, 3	;@019D6
	shl	si, 1	;@019D9
	shl	si, 1	;@019DB
	shl	si, 1	;@019DD
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@019DF
	pop	si	;@019E3
	mov	si, word ptr es:[si]	;@019E4
	mov	di, 78h	;@019E7
	call	COPY_NAME	;@019EA
	push	ds	;@019ED
	mov	ax, 78h	;@019EE
	push	ax	;@019F1
	push	ds	;@019F2
	mov	ax, 28h	;@019F3
	push	ax	;@019F6
	mov	cx, 8	;@019F7
	push	cx	;@019FA
	cmp	byte ptr ds:[MODULE_ORIGIN], 2	;@019FB
	je	@@12	;@01A00
	mov	ax, M_DUPLICATE_IN_MODULE	;@01A02
	push	ax	;@01A05
	call	ERROR	;@01A06
	jmp	short @@15	;@01A09
@@12:	mov	ax, M_W_DUPLICATE_IN_MODULE	;@01A0B
	push	ax	;@01A0E
	call	WARNING	;@01A0F
	jmp	short @@15	;@01A12
@@13:	push	ds	;@01A14
	mov	ax, 28h	;@01A15
	push	ax	;@01A18
	mov	cx, 4	;@01A19
	push	cx	;@01A1C
	cmp	byte ptr ds:[MODULE_ORIGIN], 2	;@01A1D
	je	@@14	;@01A22
	mov	ax, M_DUPLICATE	;@01A24
	push	ax	;@01A27
	call	ERROR	;@01A28
	jmp	short @@15	;@01A2B
@@14:	mov	ax, M_W_DUPLICATE	;@01A2D
	push	ax	;@01A30
	call	WARNING	;@01A31
@@15:	pop	dx	;@01A34
	pop	ax	;@01A35
	pop	di	;@01A36
	pop	bx	;@01A37
	pop	di	;@01A38
	pop	si	;@01A39
	jmp	@@5	;@01A3A

; P1_PUBDEF_NAMES: the names of a PUBDEF or LPUBDEF record (AL: flags, 4 local): the base
; (READ_PUBDEF_BASE), then DEFINE_PUBLIC for each name and offset, unless the base index was above
; 4000h. For a DLL a public WEP is defined as __WEP unless PUBDEF_ALIAS_COUNT is FFh.
P1_PUBDEF_NAMES:	mov	byte ptr ds:[PUBLIC_FLAGS], al	;@01A3D
	call	READ_PUBDEF_BASE	;@01A40
	or	byte ptr ds:[PUBLIC_FLAGS], dl	;@01A43
	mov	word ptr ds:[PUBDEF_BASE_SEGMENT], ax	;@01A47
	jmp	short @@6	;@01A4A
@@1:	test	byte ptr ds:[PUBLIC_FLAGS], 4	;@01A4C
	je	@@2	;@01A51
	call	QUALIFY_LOCAL_NAME	;@01A53
@@2:	mov	ah, 0	;@01A56
	call	HASH_NAME_DS	;@01A58
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@01A5B
	jne	@@4	;@01A60
	cmp	bx, word ptr ds:[WEP_NAME]	;@01A62
	jne	@@4	;@01A66
	cmp	byte ptr ds:[PUBDEF_ALIAS_COUNT], 0FFh	;@01A68
	je	@@3	;@01A6D
	mov	bx, word ptr ds:[UNDERSCORE_WEP_NAME]	;@01A6F
	jmp	short @@4	;@01A73
@@3:	inc	byte ptr ds:[PUBDEF_ALIAS_COUNT]	;@01A75
@@4:	push	bx	;@01A79
	lodsw	;@01A7A
	mov	word ptr ds:[PUBLIC_OFFSET], ax	;@01A7B
	xor	ax, ax	;@01A7E
	cmp	ax, word ptr ds:[RECORD_IS_32BIT]	;@01A80
	je	@@5	;@01A84
	lodsw	;@01A86
@@5:	mov	word ptr ds:[PUBLIC_OFFSET+2], ax	;@01A87
	cmp	byte ptr [si], 80h	;@01A8A
	sbb	si, -2	;@01A8D
	pop	bx	;@01A90
	cmp	word ptr ds:[PUBDEF_BASE_SEGMENT], -1	;@01A91
	je	@@6	;@01A96
	call	DEFINE_PUBLIC	;@01A98
@@6:	cmp	si, word ptr ds:[RECORD_END]	;@01A9B
	jb	@@1	;@01A9F
	jmp	SKIP_RECORD	;@01AA1

; P1_PUBDEF: pass 1, PUBDEF (90h): public names.
P1_PUBDEF:	sub	ax, ax	;@01AA4
	jmp	P1_PUBDEF_NAMES	;@01AA6

; P1_LPUBDEF: pass 1, LPUBDEF (B6h, and 92h): module-local public names.
P1_LPUBDEF:	mov	ax, 4	;@01AA8
	jmp	P1_PUBDEF_NAMES	;@01AAB

; MARK_DEBUG_SEGMENT: set the bit of segment index BX (from 1) in the bitmap at 18Ah, the
; module's segments that have debug information (counting new ones in [MODULE_DEBUG_SEGMENTS]).
MARK_DEBUG_SEGMENT:	push	si	;@01AAD
	dec	bx	;@01AAE
	cmp	bx, 400h	;@01AAF
	jae	@@2	;@01AB3
	mov	si, bx	;@01AB5
	and	si, 7	;@01AB7
	shr	bx, 1	;@01ABA
	shr	bx, 1	;@01ABC
	shr	bx, 1	;@01ABE
	mov	al, byte ptr cs:BIT_MASKS[si]	;@01AC0
	test	byte ptr [bx+DEBUG_SEGMENT_BITMAP], al	;@01AC5
	jne	@@1	;@01AC9
	inc	word ptr ds:[MODULE_DEBUG_SEGMENTS]	;@01ACB
	or	byte ptr [bx+DEBUG_SEGMENT_BITMAP], al	;@01ACF
@@1:	pop	si	;@01AD3
	ret	;@01AD4
@@2:	call	BAD_OBJECT	;@01AD5
BIT_MASKS	db	1, 2, 4, 8, 10h, 20h, 40h, 80h	;@01AD8

; P1_LINNUM: pass 1, LINNUM (94h).
P1_LINNUM:	cmp	byte ptr [si], 80h	;@01AE0
	sbb	si, -2	;@01AE3
	sub	bx, bx	;@01AE6
	add	bl, byte ptr [si]	;@01AE8
	jge	@@1	;@01AEA
	inc	si	;@01AEC
	sub	bl, 80h	;@01AED
	mov	bh, bl	;@01AF0
	mov	bl, byte ptr [si]	;@01AF2
@@1:	inc	si	;@01AF4
	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;@01AF5
	je	@@5	;@01AFA
	cmp	bx, 4000h	;@01AFC
	jg	@@6	;@01B00
	cmp	bx, word ptr ds:[LAST_LINNUM_SEGMENT]	;@01B02
	je	@@3	;@01B06
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], bx	;@01B08
	inc	word ptr ds:[MODULE_CORRELATIONS]	;@01B0C
	mov	ax, word ptr ds:[MODULE_CORRELATIONS]	;@01B10
	cmp	ax, word ptr ds:[MAX_MODULE_CORRELATIONS]	;@01B13
	jbe	@@2	;@01B17
	mov	word ptr ds:[MAX_MODULE_CORRELATIONS], ax	;@01B19
@@2:	call	MARK_DEBUG_SEGMENT	;@01B1C
@@3:	cmp	word ptr ds:[CURRENT_SOURCE_FILE], -1	;@01B1F
	jne	@@4	;@01B24
	inc	word ptr ds:[MODULE_SOURCE_FILES]	;@01B26
	mov	word ptr ds:[CURRENT_SOURCE_FILE], 0	;@01B2A
@@4:	mov	ax, word ptr ds:[RECORD_END]	;@01B30
	sub	ax, si	;@01B33
	shr	ax, 1	;@01B35
	shr	ax, 1	;@01B37
	add	word ptr ds:[MODULE_LINE_COUNT], ax	;@01B39
	cmp	byte ptr ds:[MODULE_DEBUG_KIND], 0	;@01B3D
	jne	@@5	;@01B42
	mov	byte ptr ds:[MODULE_DEBUG_KIND], 2	;@01B44
@@5:	jmp	SKIP_RECORD	;@01B49
@@6:	call	FIND_DEBUG_SCOPE	;@01B4C
	cmp	word ptr ds:[CURRENT_SOURCE_FILE], -1	;@01B4F
	jne	@@7	;@01B54
	inc	word ptr es:[di+DSC_SOURCE_COUNT]	;@01B56
	mov	word ptr ds:[CURRENT_SOURCE_FILE], 0	;@01B5A
@@7:	mov	ax, word ptr ds:[RECORD_END]	;@01B60
	sub	ax, si	;@01B63
	shr	ax, 1	;@01B65
	shr	ax, 1	;@01B67
	add	word ptr es:[di+DSC_LINE_COUNT], ax	;@01B69
	cmp	byte ptr es:[di+DSC_DEBUG_KIND], 0	;@01B6D
	jne	@@8	;@01B72
	mov	byte ptr es:[di+DSC_DEBUG_KIND], 2	;@01B74
@@8:	inc	word ptr es:[di+DSC_CORREL_COUNT]	;@01B79
	jmp	SKIP_RECORD	;@01B7D

; P1_LNAMES: pass 1, LNAMES (96h): segment, class and group names.
P1_LNAMES:	jmp	short @@3	;@01B80
@@1:	mov	ah, 80h	;@01B82
	call	HASH_NAME_DS	;@01B84
	mov	di, 2	;@01B87
	push	di	;@01B8A
	mov	di, 78Ch	;@01B8B
	call	POOL_ALLOC	;@01B8E
	jae	@@2	;@01B91
	call	TABLE_OVERFLOW	;@01B93
@@2:	mov	word ptr es:[di], bx	;@01B96
@@3:	cmp	si, word ptr ds:[RECORD_END]	;@01B99
	jb	@@1	;@01B9D
	jmp	SKIP_RECORD	;@01B9F

; STORE_NAME_PAIR: store the name entries BX and DX at ES:DI, giving each name the next
; number (3D8h) the first time it is stored; the entry of the pair at 438h/44Ch is kept
; in C41h.
STORE_NAME_PAIR:	mov	word ptr es:[di], bx	;@01BA2
	mov	word ptr es:[di+SD_CLASS], dx	;@01BA5
	cmp	word ptr ds:[DOSSEG_PADDED_SEGMENT], -1	;@01BA9
	jne	@@1	;@01BAE
	cmp	bx, word ptr ds:[TEXT_NAME]	;@01BB0
	jne	@@1	;@01BB4
	cmp	dx, word ptr ds:[CODE_NAME]	;@01BB6
	jne	@@1	;@01BBA
	mov	word ptr ds:[DOSSEG_PADDED_SEGMENT], di	;@01BBC
@@1:	mov	ax, word ptr ds:[NAME_NUMBER_COUNTER]	;@01BC0
	push	bx	;@01BC3
	and	bx, 3	;@01BC4
	shl	bx, 1	;@01BC7
	shl	bx, 1	;@01BC9
	shl	bx, 1	;@01BCB
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@01BCD
	pop	bx	;@01BD1
	cmp	word ptr es:[bx], -1	;@01BD2
	jne	@@2	;@01BD6
	inc	ax	;@01BD8
	mov	word ptr es:[bx], ax	;@01BD9
@@2:	xchg	bx, dx	;@01BDC
	push	bx	;@01BDE
	and	bx, 3	;@01BDF
	shl	bx, 1	;@01BE2
	shl	bx, 1	;@01BE4
	shl	bx, 1	;@01BE6
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@01BE8
	pop	bx	;@01BEC
	cmp	word ptr es:[bx], -1	;@01BED
	jne	@@3	;@01BF1
	inc	ax	;@01BF3
	mov	word ptr es:[bx], ax	;@01BF4
@@3:	mov	word ptr ds:[NAME_NUMBER_COUNTER], ax	;@01BF7
	ret	;@01BFA

; P1_SEGDEF: pass 1, SEGDEF (98h): a new segment entry with module, ACBP, the frame of an absolute
; segment, length and names (STORE_NAME_PAIR). Under the overlay option a noted class, or a class
; ending in CODE for an FFFEh entry, becomes OVERLAY_CLASS_NAME. A segment that is not empty BSS/STACK
; sets LAST_NEEDED_SEGMENT. Alignment 6 or 7 is fatal (M_BAD_SEGMENT_DEF).
P1_SEGDEF:	call	ALLOC_SEGMENT_ENTRY	;@01BFB
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@01BFE
	mov	word ptr es:[di+SD_MODULE], ax	;@01C01
	lodsb	;@01C05
	mov	byte ptr es:[di+SD_ACBP], al	;@01C06
	cmp	al, 0C0h	;@01C0A
	jb	@@1	;@01C0C
	jmp	@@13	;@01C0E
@@1:	test	al, 0E0h	;@01C11
	jne	@@2	;@01C13
	lodsw	;@01C15
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@01C16
	mov	word ptr es:[di], ax	;@01C1A
	inc	si	;@01C1D
@@2:	lodsw	;@01C1E
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@01C1F
	mov	word ptr es:[di+SD_LENGTH], ax	;@01C23
	xchg	ax, cx	;@01C27
	mov	ax, 2	;@01C28
	and	al, byte ptr es:[di+SD_ACBP]	;@01C2B
	shr	ax, 1	;@01C2F
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@01C31
	je	@@3	;@01C36
	lodsw	;@01C38
@@3:	or	cl, al	;@01C39
	mov	byte ptr es:[di+SD_LENGTH_HI], al	;@01C3B
	sub	bx, bx	;@01C3F
	add	bl, byte ptr [si]	;@01C41
	jge	@@4	;@01C43
	inc	si	;@01C45
	sub	bl, 80h	;@01C46
	mov	bh, bl	;@01C49
	mov	bl, byte ptr [si]	;@01C4B
@@4:	inc	si	;@01C4D
	dec	bx	;@01C4E
	shl	bx, 1	;@01C4F
	mov	dx, bx	;@01C51
	sub	bx, bx	;@01C53
	add	bl, byte ptr [si]	;@01C55
	jge	@@5	;@01C57
	inc	si	;@01C59
	sub	bl, 80h	;@01C5A
	mov	bh, bl	;@01C5D
	mov	bl, byte ptr [si]	;@01C5F
@@5:	inc	si	;@01C61
	dec	bx	;@01C62
	shl	bx, 1	;@01C63
	mov	es, word ptr ds:[LNAMES_TABLE_SEG]	;@01C65
	mov	bx, word ptr es:[bx]	;@01C69
	xchg	dx, bx	;@01C6C
	mov	bx, word ptr es:[bx]	;@01C6E
	mov	ax, word ptr ds:[SEGDEF_COUNT]	;@01C71
	inc	ax	;@01C74
	mov	word ptr ds:[SEGDEF_COUNT], ax	;@01C75
	or	cx, cx	;@01C78
	jne	@@6	;@01C7A
	cmp	dx, word ptr ds:[BSS_NAME]	;@01C7C
	je	@@7	;@01C80
	cmp	dx, word ptr ds:[STACK_NAME]	;@01C82
	je	@@7	;@01C86
@@6:	mov	word ptr ds:[LAST_NEEDED_SEGMENT], ax	;@01C88
@@7:	push	si	;@01C8B
	push	di	;@01C8C
	cmp	word ptr ds:[OVERLAY_OPTION_ON], 1	;@01C8D
	jne	@@12	;@01C92
	xor	di, di	;@01C94
@@8:	cmp	di, word ptr ds:[NAME_WORD_TABLE_END]	;@01C96
	jae	@@12	;@01C9A
	mov	es, word ptr ds:[NAME_WORD_TABLE_SEG]	;@01C9C
	cmp	word ptr es:[di], -2	;@01CA0
	je	@@10	;@01CA4
	cmp	dx, word ptr es:[di]	;@01CA6
	je	@@11	;@01CA9
@@9:	inc	di	;@01CAB
	inc	di	;@01CAC
	jmp	@@8	;@01CAD
@@10:	mov	si, dx	;@01CAF
	push	si	;@01CB1
	and	si, 3	;@01CB2
	shl	si, 1	;@01CB5
	shl	si, 1	;@01CB7
	shl	si, 1	;@01CB9
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]	;@01CBB
	pop	si	;@01CBF
	mov	al, byte ptr es:[si+NM_LENGTH]	;@01CC0
	and	ax, 3Fh	;@01CC4
	cmp	ax, 4	;@01CC7
	jb	@@9	;@01CCA
	add	si, ax	;@01CCC
	cmp	word ptr es:[si-1], 4F43h	;@01CCE
	jne	@@9	;@01CD4
	cmp	word ptr es:[si+1], 4544h	;@01CD6
	jne	@@9	;@01CDC
@@11:	mov	dx, word ptr ds:[OVERLAY_CLASS_NAME]	;@01CDE
@@12:	pop	di	;@01CE2
	pop	si	;@01CE3
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@01CE4
	call	STORE_NAME_PAIR	;@01CE8
	jmp	SKIP_RECORD	;@01CEB
@@13:	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@01CEE
	xor	ax, ax	;@01CF4
	push	ax	;@01CF6
	mov	ax, M_BAD_SEGMENT_DEF	;@01CF7
	push	ax	;@01CFA
	call	FATAL	;@01CFB

; GROUP_ADD_SEGMENT: a GRPDEF member; a bad one is fatal ("Illegal group definition").
GROUP_ADD_SEGMENT:	or	bx, bx	;@01CFE
	je	@@2	;@01D00
	dec	bx	;@01D02
	xchg	ax, bx	;@01D03
	mov	ah, 0Ah	;@01D04
	mul	ah	;@01D06
	xchg	ax, bx	;@01D08
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@01D09
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@01D0D
	cmp	word ptr es:[bx], -1	;@01D11
	jne	@@2	;@01D15
	mov	word ptr es:[bx], dx	;@01D17
	cmp	cx, -1	;@01D1A
	jne	@@1	;@01D1D
	mov	cx, bx	;@01D1F
@@1:	ret	;@01D21
@@2:	mov	si, dx	;@01D22
	mov	di, 28h	;@01D24
	call	COPY_NAME	;@01D27
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@01D2A
	push	ds	;@01D30
	mov	ax, 28h	;@01D31
	push	ax	;@01D34
	mov	cx, 4	;@01D35
	push	cx	;@01D38
	mov	ax, M_BAD_GROUP_DEF	;@01D39
	push	ax	;@01D3C
	call	FATAL	;@01D3D

; P1_GRPDEF: pass 1, GRPDEF (9Ah).
P1_GRPDEF:	mov	byte ptr ds:[GRPDEF_FIRST_SEGMENT], 1	;@01D40
	sub	bx, bx	;@01D45
	add	bl, byte ptr [si]	;@01D47
	jge	@@1	;@01D49
	inc	si	;@01D4B
	sub	bl, 80h	;@01D4C
	mov	bh, bl	;@01D4F
	mov	bl, byte ptr [si]	;@01D51
@@1:	inc	si	;@01D53
	dec	bx	;@01D54
	shl	bx, 1	;@01D55
	mov	es, word ptr ds:[LNAMES_TABLE_SEG]	;@01D57
	mov	dx, word ptr es:[bx]	;@01D5B
	mov	di, 4	;@01D5E
	push	di	;@01D61
	mov	di, 794h	;@01D62
	call	POOL_ALLOC	;@01D65
	jae	@@2	;@01D68
	call	TABLE_OVERFLOW	;@01D6A
@@2:	mov	word ptr es:[di], dx	;@01D6D
	mov	cx, 0FFFFh	;@01D70
	jmp	short @@6	;@01D73
@@3:	lodsb	;@01D75
	cmp	al, 0FFh	;@01D76
	jne	@@7	;@01D78
	sub	bx, bx	;@01D7A
	add	bl, byte ptr [si]	;@01D7C
	jge	@@4	;@01D7E
	inc	si	;@01D80
	sub	bl, 80h	;@01D81
	mov	bh, bl	;@01D84
	mov	bl, byte ptr [si]	;@01D86
@@4:	inc	si	;@01D88
	dec	byte ptr ds:[GRPDEF_FIRST_SEGMENT]	;@01D89
	jne	@@5	;@01D8D
	cmp	bx, word ptr ds:[LAST_NEEDED_SEGMENT]	;@01D8F
	jbe	@@5	;@01D93
	mov	word ptr ds:[LAST_NEEDED_SEGMENT], bx	;@01D95
@@5:	call	GROUP_ADD_SEGMENT	;@01D99
@@6:	cmp	si, word ptr ds:[RECORD_END]	;@01D9C
	jb	@@3	;@01DA0
	mov	es, word ptr ds:[MODULE_GROUPS_SEG]	;@01DA2
	mov	word ptr es:[di+GD_FIRST_SEGMENT], cx	;@01DA6
	jmp	SKIP_RECORD	;@01DAA
@@7:	xor	bx, bx	;@01DAD
	jmp	@@5	;@01DAF

; LIDATA_REPEAT_COUNT: for a fixup at offset DI of the held LIDATA data (RECORD_DATA_BUFFER,
; copied by P1_LIDATA), walk the nested iterated blocks to the one holding that offset and
; return AX = the product of the repeat counts around it, the number of copies the expansion
; makes (callers count AX-1 more relocations). It loops until it finds the block (no end check)
; and returns CF set. A product over 16 bits, or a 32-bit repeat count over 16 bits, is fatal
; (RELOC_TABLE_OVERFLOW). (P1_FIXUPP, P1_FIXUPP_NE; both pass only the low 6 bits of the offset.) (formerly P1_SCAN_FIXUPS).
LIDATA_REPEAT_COUNT:	push	cx	;@01DB1
	push	dx	;@01DB2
	push	si	;@01DB3
	push	di	;@01DB4
	mov	si, 0A50h	;@01DB5
	add	di, si	;@01DB8
@@1:	call	@@2	;@01DBA
	jae	@@1	;@01DBD
	pop	di	;@01DBF
	pop	si	;@01DC0
	pop	dx	;@01DC1
	pop	cx	;@01DC2
	ret	;@01DC3
@@2:	lodsw	;@01DC4
	push	ax	;@01DC5
	xor	ax, ax	;@01DC6
	cmp	word ptr ds:[DATA_RECORD_32BIT], 0	;@01DC8
	je	@@3	;@01DCD
	lodsw	;@01DCF
@@3:	push	ax	;@01DD0
	lodsw	;@01DD1
	mov	cx, ax	;@01DD2
	jcxz	@@5	;@01DD4
@@4:	push	cx	;@01DD6
	call	@@2	;@01DD7
	pop	cx	;@01DDA
	jb	@@6	;@01DDB
	loop	@@4	;@01DDD
	jmp	short @@7	;@01DDF
@@5:	lodsb	;@01DE1
	sub	ah, ah	;@01DE2
	add	si, ax	;@01DE4
	cmp	si, di	;@01DE6
	jb	@@7	;@01DE8
	mov	ax, 1	;@01DEA
@@6:	pop	dx	;@01DED
	and	dx, dx	;@01DEE
	jne	RELOC_TABLE_OVERFLOW	;@01DF0
	pop	dx	;@01DF2
	mul	dx	;@01DF3
	and	dx, dx	;@01DF5
	jne	RELOC_TABLE_OVERFLOW	;@01DF7
	stc	;@01DF9
	ret	;@01DFA
@@7:	pop	dx	;@01DFB
	pop	dx	;@01DFC
	clc	;@01DFD
	ret	;@01DFE

; RELOC_TABLE_OVERFLOW: fatal "Relocation table overflow": a FIXUPP record's relocation count
; passes 16 bits when its LIDATA repeats are added (P1_FIXUPP, P1_FIXUPP_NE), or the product of
; the repeat counts does, or a 32-bit repeat count has a nonzero high word (LIDATA_REPEAT_COUNT) (formerly COUNT_RELOCATION).
RELOC_TABLE_OVERFLOW:	xor	ax, ax	;@01DFF
	push	ax	;@01E01
	mov	ax, M_RELOC_TABLE_OVERFLOW	;@01E02
	push	ax	;@01E05
	call	FATAL	;@01E06

; P1_FIXUPP: pass 1, FIXUPP (9Ch): count the module's segment relocations (FIXUP subrecords whose
; location's low 3 bits are 2, 3 or 7, times the LIDATA repeats) into SG_FIXUP_COUNT of
; DATA_SEGMENT_ENTRY and MODULE_RELOC_COUNT (not for the overlay class or @OVYDATA), or CM_RELOC_COUNT
; of LAST_LEDATA_SEGMENT; threads are skipped. Passing 16 bits with the LIDATA repeats is fatal
; (RELOC_TABLE_OVERFLOW). NE output goes to P1_FIXUPP_NE.
P1_FIXUPP:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@01E09
	je	@@1	;@01E0E
	jmp	P1_FIXUPP_NE	;@01E10
@@1:	mov	ax, word ptr ds:[DATA_RECORD_32BIT]	;@01E13
	shl	ax, 1	;@01E16
	mov	word ptr ds:[DISP_EXTRA_BYTES], ax	;@01E18
	xor	cx, cx	;@01E1B
	jmp	short @@11	;@01E1D
@@2:	and	al, 7	;@01E1F
	jmp	short @@4	;@01E21
@@3:	lodsb	;@01E23
	test	al, 80h	;@01E24
	jne	@@6	;@01E26
	shr	al, 1	;@01E28
	shr	al, 1	;@01E2A
	test	al, 10h	;@01E2C
	jne	@@2	;@01E2E
	and	al, 3	;@01E30
@@4:	cmp	al, 3	;@01E32
	je	@@5	;@01E34
	ja	@@11	;@01E36
	cmp	byte ptr [si], 80h	;@01E38
	sbb	si, -2	;@01E3B
	jmp	short @@11	;@01E3E
@@5:	add	si, 2	;@01E40
	jmp	short @@11	;@01E43
@@6:	mov	ah, al	;@01E45
	lodsb	;@01E47
	mov	di, ax	;@01E48
	and	ah, 1Ch	;@01E4A
	cmp	ah, 18h	;@01E4D
	ja	@@7	;@01E50
	and	ah, 18h	;@01E52
	cmp	ah, 8	;@01E55
	jne	@@8	;@01E58
@@7:	inc	cx	;@01E5A
	cmp	byte ptr ds:[DATA_RECORD_KIND], 1	;@01E5B
	jne	@@8	;@01E60
	and	di, 3Fh	;@01E62
	call	LIDATA_REPEAT_COUNT	;@01E65
	dec	ax	;@01E68
	add	cx, ax	;@01E69
	jae	@@8	;@01E6B
	jmp	RELOC_TABLE_OVERFLOW	;@01E6D
@@8:	lodsb	;@01E6F
	test	al, 80h	;@01E70
	jne	@@9	;@01E72
	cmp	al, 30h	;@01E74
	jae	@@17	;@01E76
	cmp	byte ptr [si], 80h	;@01E78
	sbb	si, -2	;@01E7B
@@9:	not	al	;@01E7E
	test	al, 8	;@01E80
	je	@@10	;@01E82
	test	al, 3	;@01E84
	je	@@16	;@01E86
	cmp	byte ptr [si], 80h	;@01E88
	sbb	si, -2	;@01E8B
@@10:	test	al, 4	;@01E8E
	je	@@11	;@01E90
	add	si, 2	;@01E92
	add	si, word ptr ds:[DISP_EXTRA_BYTES]	;@01E95
@@11:	cmp	si, word ptr ds:[RECORD_END]	;@01E99
	jae	@@12	;@01E9D
	jmp	@@3	;@01E9F
@@12:	mov	bx, word ptr ds:[DATA_SEGMENT_ENTRY]	;@01EA1
	cmp	bx, -1	;@01EA5
	je	@@14	;@01EA8
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@01EAA
	add	word ptr es:[bx+SG_FIXUP_COUNT], cx	;@01EAE
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@01EB2
	mov	ax, word ptr es:[bx+SD_CLASS]	;@01EB6
	cmp	ax, word ptr ds:[OVERLAY_CLASS_NAME]	;@01EBA
	je	@@13	;@01EBE
	cmp	ax, word ptr ds:[OVYDATA_NAME]	;@01EC0
	je	@@13	;@01EC4
	add	word ptr ds:[MODULE_RELOC_COUNT], cx	;@01EC6
@@13:	jmp	SKIP_RECORD	;@01ECA
@@14:	mov	bx, word ptr ds:[LAST_LEDATA_SEGMENT]	;@01ECD
	cmp	bx, -1	;@01ED1
	je	@@15	;@01ED4
	mov	es, word ptr ds:[COMMUNAL_LIST_SEG]	;@01ED6
	add	word ptr es:[bx+CM_RELOC_COUNT], cx	;@01EDA
@@15:	jmp	SKIP_RECORD	;@01EDE
@@16:	add	si, 2	;@01EE1
	add	si, word ptr ds:[DISP_EXTRA_BYTES]	;@01EE4
	jmp	@@10	;@01EE8
@@17:	cmp	al, 40h	;@01EEA
	jae	@@9	;@01EEC
	add	si, 2	;@01EEE
	add	si, word ptr ds:[DISP_EXTRA_BYTES]	;@01EF1
	jmp	@@9	;@01EF5

; DECODE_START: skip the frame and target of the start address in a MODEND record and return its
; displacement (low word) in CX, unchanged when there is none (P1_MODEND, for COM_ENTRY_OFFSET).
DECODE_START:	push	ax	;@01EF7
	lodsb	;@01EF8
	mov	ah, al	;@01EF9
	and	al, 0F0h	;@01EFB
	js	@@2	;@01EFD
	cmp	al, 30h	;@01EFF
	jae	@@1	;@01F01
	cmp	byte ptr [si], 80h	;@01F03
	sbb	si, -2	;@01F06
	jmp	short @@2	;@01F09
@@1:	ja	@@2	;@01F0B
	add	si, 2	;@01F0D
@@2:	test	ah, 8	;@01F10
	jne	@@3	;@01F13
	test	ah, 4	;@01F15
	jne	@@7	;@01F18
	and	ah, 3	;@01F1A
	cmp	ah, 3	;@01F1D
	je	@@5	;@01F20
	cmp	byte ptr [si], 80h	;@01F22
	sbb	si, -2	;@01F25
	mov	cx, word ptr [si]	;@01F28
	add	si, 2	;@01F2A
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@01F2D
	je	@@8	;@01F32
	add	si, 2	;@01F34
	jmp	short @@8	;@01F37
@@3:	test	ah, 4	;@01F39
	jne	@@4	;@01F3C
	mov	cx, word ptr [si]	;@01F3E
	add	si, 2	;@01F40
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@01F43
	je	@@4	;@01F48
	add	si, 2	;@01F4A
@@4:	jmp	short @@8	;@01F4D
@@5:	add	si, 2	;@01F4F
	mov	cx, word ptr [si]	;@01F52
	add	si, 2	;@01F54
	jmp	short @@8	;@01F57
@@6:	add	si, 2	;@01F59
	jmp	short @@8	;@01F5C
@@7:	and	ah, 3	;@01F5E
	cmp	ah, 3	;@01F61
	je	@@6	;@01F64
	cmp	byte ptr [si], 80h	;@01F66
	sbb	si, -2	;@01F69
@@8:	pop	ax	;@01F6C
	ret	;@01F6D

; READ_FIXDAT: (pass 1, NE output, from P1_FIXUPP_NE) the fix data of the FIXUP subrecord at SI,
; locat word in DX: skip the frame, read the target (explicit, or from the threads at 232h/236h)
; and its displacement (a doubleword in a 32-bit record; not kept). Base, pointer and location-5
; fixups add 1 to CX. An offset fixup to an external adds 1 to CX if the external is one of the
; nine names at 460h; otherwise it is recorded in the import reference pool (IR_SEGMENT =
; DATA_SEGMENT_ENTRY or LAST_LEDATA_SEGMENT OR 1, IR_SYMBOL); TABLE_OVERFLOW when the pool is full.
READ_FIXDAT:	push	bp	;@01F6E
	mov	bp, sp	;@01F6F
	sub	sp, 4	;@01F71
	push	dx	;@01F74
	xor	ax, ax	;@01F75
	mov	word ptr [bp+RF_DISP_LOW], ax	;@01F77
	mov	word ptr [bp+RF_DISP_HIGH], ax	;@01F7A
	lodsb	;@01F7D
	mov	ah, al	;@01F7E
	and	al, 0F0h	;@01F80
	js	@@2	;@01F82
	cmp	al, 30h	;@01F84
	jae	@@1	;@01F86
	cmp	byte ptr [si], 80h	;@01F88
	sbb	si, -2	;@01F8B
	jmp	short @@2	;@01F8E
@@1:	ja	@@2	;@01F90
	add	si, 2	;@01F92
@@2:	test	ah, 8	;@01F95
	jne	@@4	;@01F98
	test	ah, 4	;@01F9A
	jne	@@8	;@01F9D
	and	ah, 3	;@01F9F
	cmp	ah, 3	;@01FA2
	je	@@6	;@01FA5
	sub	bx, bx	;@01FA7
	add	bl, byte ptr [si]	;@01FA9
	jge	@@3	;@01FAB
	inc	si	;@01FAD
	sub	bl, 80h	;@01FAE
	mov	bh, bl	;@01FB1
	mov	bl, byte ptr [si]	;@01FB3
@@3:	inc	si	;@01FB5
	mov	dx, word ptr [si]	;@01FB6
	mov	word ptr [bp+RF_DISP_LOW], dx	;@01FB8
	add	si, 2	;@01FBB
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@01FBE
	je	@@10	;@01FC3
	mov	dx, word ptr [si]	;@01FC5
	mov	word ptr [bp+RF_DISP_HIGH], dx	;@01FC7
	add	si, 2	;@01FCA
	jmp	short @@10	;@01FCD
@@4:	test	ah, 4	;@01FCF
	jne	@@5	;@01FD2
	mov	dx, word ptr [si]	;@01FD4
	mov	word ptr [bp+RF_DISP_LOW], dx	;@01FD6
	add	si, 2	;@01FD9
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@01FDC
	je	@@5	;@01FE1
	mov	dx, word ptr [si]	;@01FE3
	mov	word ptr [bp+RF_DISP_HIGH], dx	;@01FE5
	add	si, 2	;@01FE8
@@5:	mov	bl, ah	;@01FEB
	and	bx, 3	;@01FED
	mov	ah, byte ptr [bx+TARGET_THREAD_METHOD]	;@01FF0
	shl	bx, 1	;@01FF4
	mov	bx, word ptr [bx+TARGET_THREAD_INDEX]	;@01FF6
	jmp	short @@10	;@01FFA
@@6:	mov	bx, word ptr [si]	;@01FFC
	add	si, 4	;@01FFE
	jmp	short @@10	;@02001
@@7:	mov	bx, word ptr [si]	;@02003
	add	si, 2	;@02005
	jmp	short @@10	;@02008
@@8:	and	ah, 3	;@0200A
	cmp	ah, 3	;@0200D
	je	@@7	;@02010
	sub	bx, bx	;@02012
	add	bl, byte ptr [si]	;@02014
	jge	@@9	;@02016
	inc	si	;@02018
	sub	bl, 80h	;@02019
	mov	bh, bl	;@0201C
	mov	bl, byte ptr [si]	;@0201E
@@9:	inc	si	;@02020
@@10:	pop	dx	;@02021
	push	dx	;@02022
	and	dh, 1Ch	;@02023
	cmp	dh, 4	;@02026
	je	@@12	;@02029
	cmp	dh, 8	;@0202B
	jne	@@11	;@0202E
	db	0E9h	;@02030
	dw	@@19-$-2	; jmp near ptr @@19: a near jump TASM's one pass would make short + nop
@@11:	cmp	dh, 0Ch	;@02033
	je	@@19	;@02036
	cmp	dh, 14h	;@02038
	je	@@19	;@0203B
	jmp	short @@20	;@0203D
@@12:	cmp	ah, 2	;@0203F
	jne	@@20	;@02042
	dec	bx	;@02044
	shl	bx, 1	;@02045
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@02047
	mov	es, word ptr ds:[EXTERN_TABLE_SEG]	;@0204B
	mov	bx, word ptr es:[bx]	;@0204F
	push	bx	;@02052
	and	bx, 3	;@02053
	shl	bx, 1	;@02056
	shl	bx, 1	;@02058
	shl	bx, 1	;@0205A
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@0205C
	pop	bx	;@02060
	push	ax	;@02061
	push	bx	;@02062
	push	si	;@02063
	mov	ax, word ptr es:[bx+SY_NAME]	;@02064
	mov	si, 460h	;@02068
	mov	bx, 9	;@0206B
@@13:	cmp	ax, word ptr [si]	;@0206E
	je	@@18	;@02070
	add	si, 2	;@02072
	dec	bx	;@02075
	jne	@@13	;@02076
@@14:	pop	si	;@02078
	pop	bx	;@02079
	pop	ax	;@0207A
	mov	ax, word ptr ds:[DATA_SEGMENT_ENTRY]	;@0207B
	cmp	ax, 0FFFFh	;@0207E
	jne	@@15	;@02081
	mov	ax, word ptr ds:[LAST_LEDATA_SEGMENT]	;@02083
	or	ax, 1	;@02086
@@15:	push	bx	;@02089
	mov	bx, word ptr ds:[IMPORT_REF_POOL_CURRENT]	;@0208A
	les	di, dword ptr [bx+PL_FREE]	;@0208E
	add	di, 4	;@02091
	cmp	di, word ptr [bx]	;@02094
	jbe	@@16	;@02096
	call	POOL_ALLOC_CHAIN	;@02098
	pop	bx	;@0209B
	jae	@@17	;@0209C
	call	TABLE_OVERFLOW	;@0209E
@@16:	xchg	word ptr [bx+PL_FREE], di	;@020A1
	pop	bx	;@020A4
@@17:	mov	word ptr es:[di], ax	;@020A5
	mov	word ptr es:[di+IR_SYMBOL], bx	;@020A8
	jmp	short @@20	;@020AC
@@18:	inc	cx	;@020AE
	jmp	@@14	;@020AF
@@19:	inc	cx	;@020B1
@@20:	pop	dx	;@020B2
	mov	sp, bp	;@020B3
	pop	bp	;@020B5
	ret	;@020B6

; P1_FIXUPP_NE: pass 1, FIXUPP for new-EXE output (from P1_FIXUPP): THREAD subrecords go to
; the thread tables (TARGET_/FRAME_THREAD_METHOD/INDEX); each FIXUP subrecord goes to READ_FIXDAT,
; which counts its relocations in CX (times the LIDATA repeats, LIDATA_REPEAT_COUNT) and records
; offset fixups to externals in the import reference pool. The count is added to SG_FIXUP_COUNT of
; DATA_SEGMENT_ENTRY and to MODULE_RELOC_COUNT (not for the overlay class or @OVYDATA), or to
; CM_RELOC_COUNT of LAST_LEDATA_SEGMENT. The frame-thread method is decoded with shl, not shr
; (apparent bug, also in P2_FIXUPP): it is stored as 0 or 4 and an index is always read (formerly FIXUPP_THREADS).
P1_FIXUPP_NE:	mov	ax, word ptr ds:[DATA_RECORD_32BIT]	;@020B7
	shl	ax, 1	;@020BA
	mov	word ptr ds:[DISP_EXTRA_BYTES], ax	;@020BC
	xor	cx, cx	;@020BF
	jmp	@@8	;@020C1
@@1:	cbw	;@020C4
	mov	di, ax	;@020C5
	and	di, 3	;@020C7
	test	al, 40h	;@020CA
	jne	@@4	;@020CC
	shr	al, 1	;@020CE
	shr	al, 1	;@020D0
	and	al, 3	;@020D2
	mov	byte ptr [di+TARGET_THREAD_METHOD], al	;@020D4
	shl	di, 1	;@020D8
	cmp	al, 3	;@020DA
	je	@@3	;@020DC
	sub	bx, bx	;@020DE
	add	bl, byte ptr [si]	;@020E0
	jge	@@2	;@020E2
	inc	si	;@020E4
	sub	bl, 80h	;@020E5
	mov	bh, bl	;@020E8
	mov	bl, byte ptr [si]	;@020EA
@@2:	inc	si	;@020EC
	mov	word ptr [di+TARGET_THREAD_INDEX], bx	;@020ED
	jmp	short @@8	;@020F1
@@3:	mov	bx, word ptr [si]	;@020F3
	add	si, 2	;@020F5
	mov	word ptr [di+TARGET_THREAD_INDEX], bx	;@020F8
	jmp	short @@8	;@020FC
@@4:	shl	al, 1	;@020FE
	shl	al, 1	;@02100
	and	al, 7	;@02102
	mov	byte ptr [di+FRAME_THREAD_METHOD], al	;@02104
	shl	di, 1	;@02108
	cmp	al, 3	;@0210A
	je	@@6	;@0210C
	sub	bx, bx	;@0210E
	add	bl, byte ptr [si]	;@02110
	jge	@@5	;@02112
	inc	si	;@02114
	sub	bl, 80h	;@02115
	mov	bh, bl	;@02118
	mov	bl, byte ptr [si]	;@0211A
@@5:	inc	si	;@0211C
	mov	word ptr [di+FRAME_THREAD_INDEX], bx	;@0211D
	jmp	short @@8	;@02121
@@6:	mov	bx, word ptr [si]	;@02123
	add	si, 2	;@02125
	mov	word ptr [di+FRAME_THREAD_INDEX], bx	;@02128
	jmp	short @@8	;@0212C
@@7:	lodsb	;@0212E
	test	al, 80h	;@0212F
	je	@@1	;@02131
	mov	ah, al	;@02133
	lodsb	;@02135
	mov	dx, ax	;@02136
	call	READ_FIXDAT	;@02138
	cmp	byte ptr ds:[DATA_RECORD_KIND], 1	;@0213B
	jne	@@8	;@02140
	mov	di, dx	;@02142
	and	di, 3Fh	;@02144
	call	LIDATA_REPEAT_COUNT	;@02147
	dec	ax	;@0214A
	add	cx, ax	;@0214B
	jae	@@8	;@0214D
	jmp	RELOC_TABLE_OVERFLOW	;@0214F
@@8:	cmp	si, word ptr ds:[RECORD_END]	;@02152
	jae	@@9	;@02156
	jmp	@@7	;@02158
@@9:	mov	bx, word ptr ds:[DATA_SEGMENT_ENTRY]	;@0215A
	cmp	bx, -1	;@0215E
	je	@@11	;@02161
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@02163
	add	word ptr es:[bx+SG_FIXUP_COUNT], cx	;@02167
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0216B
	mov	ax, word ptr es:[bx+SD_CLASS]	;@0216F
	cmp	ax, word ptr ds:[OVERLAY_CLASS_NAME]	;@02173
	je	@@10	;@02177
	cmp	ax, word ptr ds:[OVYDATA_NAME]	;@02179
	je	@@10	;@0217D
	add	word ptr ds:[MODULE_RELOC_COUNT], cx	;@0217F
@@10:	jmp	SKIP_RECORD	;@02183
@@11:	mov	bx, word ptr ds:[LAST_LEDATA_SEGMENT]	;@02186
	cmp	bx, -1	;@0218A
	je	@@12	;@0218D
	mov	es, word ptr ds:[COMMUNAL_LIST_SEG]	;@0218F
	add	word ptr es:[bx+CM_RELOC_COUNT], cx	;@02193
@@12:	jmp	SKIP_RECORD	;@02197

; P1_LEDATA: pass 1, LEDATA (A0h).
P1_LEDATA:	sub	bx, bx	;@0219A
	add	bl, byte ptr [si]	;@0219C
	jge	@@1	;@0219E
	inc	si	;@021A0
	sub	bl, 80h	;@021A1
	mov	bh, bl	;@021A4
	mov	bl, byte ptr [si]	;@021A6
@@1:	inc	si	;@021A8
	cmp	bx, 4000h	;@021A9
	jg	@@2	;@021AD
	dec	bx	;@021AF
	xchg	ax, bx	;@021B0
	mov	ah, 0Ah	;@021B1
	mul	ah	;@021B3
	xchg	ax, bx	;@021B5
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@021B6
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], bx	;@021BA
	mov	byte ptr ds:[DATA_RECORD_KIND], 0	;@021BE
	jmp	SKIP_RECORD	;@021C3
@@2:	call	FIND_EXTERNAL_LINK	;@021C6
	jb	@@4	;@021C9
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], 0FFFFh	;@021CB
@@3:	mov	word ptr ds:[LAST_LEDATA_SEGMENT], bx	;@021D1
	mov	byte ptr ds:[DATA_RECORD_KIND], 0	;@021D5
	jmp	SKIP_RECORD	;@021DA
@@4:	cmp	bx, -1	;@021DD
	je	@@5	;@021E0
	mov	bx, 0FFFFh	;@021E2
	jmp	@@3	;@021E5
@@5:	call	BAD_OBJECT	;@021E7

; P1_LIDATA: pass 1, LIDATA (A2h).
P1_LIDATA:	mov	byte ptr ds:[DATA_RECORD_KIND], 1	;@021EA
	sub	bx, bx	;@021EF
	add	bl, byte ptr [si]	;@021F1
	jge	@@1	;@021F3
	inc	si	;@021F5
	sub	bl, 80h	;@021F6
	mov	bh, bl	;@021F9
	mov	bl, byte ptr [si]	;@021FB
@@1:	inc	si	;@021FD
	dec	bx	;@021FE
	xchg	ax, bx	;@021FF
	mov	ah, 0Ah	;@02200
	mul	ah	;@02202
	xchg	ax, bx	;@02204
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@02205
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], bx	;@02209
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0220D
	test	byte ptr es:[bx+SD_ACBP], 0E0h	;@02211
	je	@@4	;@02216
	mov	word ptr ds:[RECORD_DATA_SEGMENT], bx	;@02218
	lodsw	;@0221C
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@0221D
	je	@@2	;@02222
	lodsw	;@02224
@@2:	mov	cx, word ptr ds:[RECORD_END]	;@02225
	sub	cx, si	;@02229
	mov	word ptr ds:[DATA_RECORD_LENGTH], cx	;@0222B
	push	ds	;@0222F
	pop	es	;@02230
	mov	di, 0A50h	;@02231
	shr	cx, 1	;@02234
	rep movsw	;@02236
	rcl	cx, 1	;@02238
	rep movsb	;@0223A
@@3:	jmp	SKIP_RECORD	;@0223C
@@4:	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@0223F
	jmp	@@3	;@02244

; LIBRARY_HEADER: a library's header record (F0h, also A4h), both passes: keep the page size
; (record length + 3) and dictionary position in the FILE_ENTRY and LIBRARY_PAGE_SIZE/LIBRARY_DICT_POS,
; set INPUT_IS_LIBRARY and MODULE_ORIGIN (2 in LINK_PHASE 1 or 4, else 1), and unless NO_EXT_DICTIONARY
; (/e, or none usable) look for the extended dictionary (FIND_EXTENDED_DICTIONARY; returns without
; SKIP_RECORD when it succeeds, CF clear).
LIBRARY_HEADER:	mov	ax, word ptr ds:[RECORD_END]	;@02246
	sub	ax, si	;@02249
	add	ax, 4	;@0224B
	mov	di, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@0224E
	mov	word ptr [di+FL_PAGE_SIZE], ax	;@02252
	mov	word ptr ds:[LIBRARY_PAGE_SIZE], ax	;@02255
	lodsw	;@02258
	mov	word ptr ds:[LIBRARY_DICT_POS], ax	;@02259
	mov	word ptr [di+FL_DICT_POS], ax	;@0225C
	xchg	ax, dx	;@0225F
	lodsw	;@02260
	mov	word ptr ds:[LIBRARY_DICT_POS+2], ax	;@02261
	mov	word ptr [di+FL_DICT_POS+2], ax	;@02264
	xchg	ax, cx	;@02267
	mov	byte ptr ds:[INPUT_IS_LIBRARY], 1	;@02268
	mov	byte ptr ds:[MODULE_ORIGIN], 2	;@0226D
	cmp	byte ptr ds:[LINK_PHASE], 1	;@02272
	je	@@1	;@02277
	cmp	byte ptr ds:[LINK_PHASE], 4	;@02279
	je	@@1	;@0227E
	dec	byte ptr ds:[MODULE_ORIGIN]	;@02280
@@1:	cmp	byte ptr ds:[NO_EXT_DICTIONARY], 0	;@02284
	jne	@@2	;@02289
	call	FIND_EXTENDED_DICTIONARY	;@0228B
	jb	@@2	;@0228E
	ret	;@02290
@@2:	jmp	SKIP_RECORD	;@02291

; P1_COMDEF_NAMES: (P1_COMDEF, AX 0; P1_LCOMDEF, AX 4) the communal names of a COMDEF or
; LCOMDEF record: a symbol for each (flag 8) and a COMMUNAL_REC per defining module; a name
; already communal with a typed (segment) kind given now as far/near, or the reverse, gives
; "%s conflicts with module %s" (WARNING) and that definition is dropped without an
; externals-table slot, so the module's later external indexes (FIXUPP, LINNUM, VIRDEF data)
; are off by one (a TLINK bug).
P1_COMDEF_NAMES:	push	bp	;@02294
	mov	bp, sp	;@02295
	sub	sp, 0Ah	;@02297
	or	al, 8	;@0229A
	mov	byte ptr [bp+CC1_FLAGS], al	;@0229C
	jmp	short @@2	;@0229F
@@1:	mov	sp, bp	;@022A1
	pop	bp	;@022A3
	jmp	SKIP_RECORD	;@022A4
@@2:	cmp	si, word ptr ds:[RECORD_END]	;@022A7
	jae	@@1	;@022AB
	test	byte ptr [bp+CC1_FLAGS], 4	;@022AD
	je	@@3	;@022B1
	call	QUALIFY_LOCAL_NAME	;@022B3
@@3:	mov	ah, 0	;@022B6
	call	HASH_NAME_DS	;@022B8
	push	bx	;@022BB
	cmp	byte ptr [si], 80h	;@022BC
	sbb	si, -2	;@022BF
	lodsb	;@022C2
	mov	ah, 0	;@022C3
	cmp	al, 60h	;@022C5
	ja	@@4	;@022C7
	dec	ax	;@022C9
	nop	;@022CA
	mov	ah, 0Ah	;@022CB
	mul	ah	;@022CD
	nop	;@022CF
	add	ax, word ptr ds:[MODULE_SEGMENT_BASE]	;@022D0
	jmp	short @@5	;@022D4
@@4:	sub	ax, 63h	;@022D6
@@5:	mov	word ptr [bp+CC1_KIND], ax	;@022D9
	push	bx	;@022DC
	xor	ax, ax	;@022DD
	mov	dx, ax	;@022DF
	lodsb	;@022E1
	mov	bx, ax	;@022E2
	cmp	bl, 81h	;@022E4
	jb	@@8	;@022E7
	lodsw	;@022E9
	cmp	bl, 81h	;@022EA
	je	@@8	;@022ED
	xchg	ax, dx	;@022EF
	cmp	bl, 84h	;@022F0
	jne	@@6	;@022F3
	lodsb	;@022F5
	jmp	short @@7	;@022F6
@@6:	lodsw	;@022F8
@@7:	xchg	ax, dx	;@022F9
@@8:	pop	bx	;@022FA
	cmp	word ptr [bp+CC1_KIND], -2	;@022FB
	jne	@@12	;@022FF
	push	dx	;@02301
	push	ax	;@02302
	push	bx	;@02303
	xor	ax, ax	;@02304
	mov	dx, ax	;@02306
	lodsb	;@02308
	mov	bx, ax	;@02309
	cmp	bl, 81h	;@0230B
	jb	@@11	;@0230E
	lodsw	;@02310
	cmp	bl, 81h	;@02311
	je	@@11	;@02314
	xchg	ax, dx	;@02316
	cmp	bl, 84h	;@02317
	jne	@@9	;@0231A
	lodsb	;@0231C
	jmp	short @@10	;@0231D
@@9:	lodsw	;@0231F
@@10:	xchg	ax, dx	;@02320
@@11:	pop	bx	;@02321
	pop	bx	;@02322
	pop	cx	;@02323
	call	far ptr F_LXMUL@	;@02324
@@12:	mov	word ptr [bp+CC1_SIZE_LOW], ax	;@02329
	mov	word ptr [bp+CC1_SIZE_HIGH], dx	;@0232C
	pop	bx	;@0232F
	cmp	word ptr es:[bx], -1	;@02330
	je	@@13	;@02334
	jmp	@@21	;@02336
@@13:	call	ALLOC_SYMBOL	;@02339
	mov	word ptr es:[di+SY_NAME], bx	;@0233C
@@14:	mov	word ptr ds:[LAST_SYMBOL], di	;@02340
	mov	ax, word ptr [bp+CC1_KIND]	;@02344
	mov	word ptr es:[di], ax	;@02347
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@0234A
	mov	word ptr es:[di+SY_MODULE], ax	;@0234D
	mov	al, byte ptr [bp+CC1_FLAGS]	;@02351
	mov	byte ptr es:[di+SY_FLAGS], al	;@02354
@@15:	push	di	;@02358
	push	word ptr es:[di+SY_COMMUNAL_LIST]	;@02359
	les	di, dword ptr ds:[COMMUNAL_LIST_END]	;@0235D
	add	di, 0Ch	;@02361
	cmp	di, word ptr ds:[COMMUNAL_LIST_LIMIT]	;@02364
	jbe	@@16	;@02368
	mov	di, 0Ch	;@0236A
	push	di	;@0236D
	mov	di, 7A4h	;@0236E
	call	POOL_ALLOC	;@02371
	jae	@@17	;@02374
	call	TABLE_OVERFLOW	;@02376
@@16:	xchg	word ptr ds:[COMMUNAL_LIST_END], di	;@02379
@@17:	push	di	;@0237D
	xor	ax, ax	;@0237E
	mov	cx, 0Ch	;@02380
	cld	;@02383
	rep stosb	;@02384
	pop	di	;@02386
	pop	word ptr es:[di]	;@02387
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@0238A
	mov	word ptr es:[di+CM_MODULE], ax	;@0238D
	mov	ax, word ptr [bp+CC1_SIZE_LOW]	;@02391
	mov	word ptr es:[di+CM_SIZE], ax	;@02394
	mov	ax, word ptr [bp+CC1_SIZE_HIGH]	;@02398
	mov	word ptr es:[di+CM_SIZE+2], ax	;@0239B
	mov	ax, word ptr [bp+CC1_KIND]	;@0239F
	mov	word ptr es:[di+CM_SEGMENT], ax	;@023A2
	mov	ax, di	;@023A6
	pop	di	;@023A8
	push	di	;@023A9
	and	di, 3	;@023AA
	shl	di, 1	;@023AD
	shl	di, 1	;@023AF
	shl	di, 1	;@023B1
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@023B3
	pop	di	;@023B7
	xchg	word ptr es:[di+SY_COMMUNAL_LIST], ax	;@023B8
	cmp	ax, 0FFFFh	;@023BC
	jne	@@18	;@023BF
	push	bx	;@023C1
	and	bx, 3	;@023C2
	shl	bx, 1	;@023C5
	shl	bx, 1	;@023C7
	shl	bx, 1	;@023C9
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@023CB
	pop	bx	;@023CF
	mov	word ptr es:[bx], di	;@023D0
@@18:	mov	ax, di	;@023D3
	les	di, dword ptr ds:[EXTERN_TABLE_END]	;@023D5
	add	di, 2	;@023D9
	cmp	di, word ptr ds:[EXTERN_TABLE_LIMIT]	;@023DC
	jbe	@@19	;@023E0
	mov	di, 2	;@023E2
	push	di	;@023E5
	mov	di, 784h	;@023E6
	call	POOL_ALLOC	;@023E9
	jae	@@20	;@023EC
	call	TABLE_OVERFLOW	;@023EE
@@19:	xchg	word ptr ds:[EXTERN_TABLE_END], di	;@023F1
@@20:	mov	word ptr ds:[EXTERN_LIST_TAIL], di	;@023F5
	mov	word ptr es:[di], ax	;@023F9
	mov	word ptr ds:[LAST_EXTERN_NAME], bx	;@023FC
	jmp	@@2	;@02400
@@21:	mov	di, word ptr es:[bx]	;@02403
	push	di	;@02406
	and	di, 3	;@02407
	shl	di, 1	;@0240A
	shl	di, 1	;@0240C
	shl	di, 1	;@0240E
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@02410
	pop	di	;@02414
	test	byte ptr es:[di+SY_FLAGS], 18h	;@02415
	je	@@18	;@0241A
	test	byte ptr es:[di+SY_FLAGS], 8	;@0241C
	jne	@@22	;@02421
	jmp	@@14	;@02423
@@22:	cmp	word ptr [bp+CC1_KIND], -2	;@02426
	jb	@@23	;@0242A
	cmp	word ptr es:[di], -2	;@0242C
	jb	@@24	;@02430
	jmp	@@15	;@02432
@@23:	cmp	word ptr es:[di], -2	;@02435
	jae	@@24	;@02439
	jmp	@@15	;@0243B
@@24:	push	si	;@0243E
	push	di	;@0243F
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@02440
	mov	di, word ptr es:[di+SY_COMMUNAL_LIST]	;@02446
	mov	es, word ptr ds:[COMMUNAL_LIST_SEG]	;@0244A
	push	word ptr es:[di+CM_MODULE]	;@0244E
	mov	si, bx	;@02452
	mov	di, 28h	;@02454
	call	COPY_NAME	;@02457
	pop	si	;@0245A
	push	si	;@0245B
	and	si, 3	;@0245C
	shl	si, 1	;@0245F
	shl	si, 1	;@02461
	shl	si, 1	;@02463
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@02465
	pop	si	;@02469
	mov	si, word ptr es:[si]	;@0246A
	mov	di, 78h	;@0246D
	call	COPY_NAME	;@02470
	mov	ds, word ptr cs:DATA_SEGMENT	;@02473
	push	ds	;@02478
	mov	ax, 78h	;@02479
	push	ax	;@0247C
	push	ds	;@0247D
	mov	ax, 28h	;@0247E
	push	ax	;@02481
	mov	cx, 8	;@02482
	push	cx	;@02485
	mov	ax, M_CONFLICTS_WITH_MODULE	;@02486
	push	ax	;@02489
	call	WARNING	;@0248A
	pop	di	;@0248D
	pop	si	;@0248E
	jmp	@@2	;@0248F

; P1_COMDEF: pass 1, COMDEF (B0h): communal names.
P1_COMDEF:	sub	ax, ax	;@02492
	jmp	P1_COMDEF_NAMES	;@02494

; P1_LCOMDEF: pass 1, LCOMDEF (B8h).
P1_LCOMDEF:	mov	ax, 4	;@02497
	jmp	P1_COMDEF_NAMES	;@0249A
FIXUP_TARGET_FORMATS	label	byte
	db	0, 0, 0, '%s:%x', 0, '%s:%x%x', 0	;@0249D

; P2_NEW_MODULE: (P2_THEADR, debug information only) count the module (DEBUG_MODULES_COUNT) and
; start its debug record at 2A0h: its name number (the THEADR name, also kept in MODULE_NAME_ENTRY;
; for an object-file module the object file's name without path and its last 4 characters, the
; extension, upper-cased), source file and correlation counts and indexes, flags; then reset the
; per-module debug counters.
P2_NEW_MODULE:	push	bp	;@024AE
	mov	bp, sp	;@024AF
	sub	sp, 82h	;@024B1
	inc	word ptr ds:[DEBUG_MODULES_COUNT]	;@024B5
	push	ds	;@024B9
	pop	es	;@024BA
	mov	di, 2A0h	;@024BB
	mov	cx, 10h	;@024BE
	xor	ax, ax	;@024C1
	rep stosb	;@024C3
	mov	si, word ptr ds:[MODULE_NAME]	;@024C5
	push	si	;@024C9
	and	si, 3	;@024CA
	shl	si, 1	;@024CD
	shl	si, 1	;@024CF
	shl	si, 1	;@024D1
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]	;@024D3
	pop	si	;@024D7
	add	si, 2	;@024D8
	xor	ax, ax	;@024DB
	call	NAME_LOOKUP_COPY	;@024DD
	mov	word ptr ds:[MODULE_NAME_ENTRY], ax	;@024E0
	cmp	byte ptr ds:[MODULE_ORIGIN], 1	;@024E3
	jae	@@5	;@024E8
	push	ds	;@024EA
	pop	es	;@024EB
	mov	di, 92BBh	;@024EC
	mov	si, di	;@024EF
	xor	al, al	;@024F1
	mov	cx, 0FFFFh	;@024F3
	repne scasb	;@024F6
	sub	di, 5	;@024F8
	xor	cx, cx	;@024FB
@@1:	cmp	si, di	;@024FD
	je	@@2	;@024FF
	mov	al, byte ptr es:[di-1]	;@02501
	cmp	al, 5Ch	;@02505
	je	@@2	;@02507
	cmp	al, 3Ah	;@02509
	je	@@2	;@0250B
	cmp	al, 2Fh	;@0250D
	je	@@2	;@0250F
	dec	di	;@02511
	inc	cx	;@02512
	jmp	@@1	;@02513
@@2:	mov	si, di	;@02515
	mov	ax, es	;@02517
	mov	ds, ax	;@02519
	mov	ax, ss	;@0251B
	mov	es, ax	;@0251D
	lea	di, [bp+PNM_FILE_NAME]	;@0251F
	push	es	;@02523
	push	di	;@02524
	mov	al, cl	;@02525
	stosb	;@02527
@@3:	lodsb	;@02528
	cmp	al, 61h	;@02529
	jb	@@4	;@0252B
	cmp	al, 7Ah	;@0252D
	ja	@@4	;@0252F
	sub	al, 20h	;@02531
@@4:	stosb	;@02533
	dec	cl	;@02534
	jne	@@3	;@02536
	pop	si	;@02538
	pop	es	;@02539
	mov	ds, word ptr cs:DATA_SEGMENT	;@0253A
	xor	ax, ax	;@0253F
	call	NAME_LOOKUP_COPY	;@02541
@@5:	mov	di, 2A0h	;@02544
	mov	word ptr [di], ax	;@02547
	mov	si, 52Ah	;@02549
	xor	ax, ax	;@0254C
	mov	bx, ax	;@0254E
	mov	cx, ax	;@02550
	mov	dx, ax	;@02552
	mov	word ptr [bp+PNM_MODULE_FLAGS], ax	;@02554
	cmp	byte ptr [si+MD_DEBUG_KIND], 0	;@02557
	je	@@8	;@0255B
	mov	ax, word ptr [si+MD_SOURCE_FILES]	;@0255D
	and	ax, ax	;@02560
	je	@@6	;@02562
	mov	bx, word ptr ds:[DEBUG_SOURCE_FILES_COUNT]	;@02564
	inc	bx	;@02568
@@6:	mov	cx, word ptr [si+MD_CORRELATIONS]	;@02569
	jcxz	@@7	;@0256C
	mov	dx, word ptr ds:[DEBUG_CORRELATIONS_COUNT]	;@0256E
	inc	dx	;@02572
@@7:	push	ax	;@02573
	mov	ax, word ptr [si+MD_COMPILER_FLAGS]	;@02574
	mov	word ptr [bp+PNM_MODULE_FLAGS], ax	;@02577
	pop	ax	;@0257A
	and	word ptr [bp+PNM_MODULE_FLAGS], 0FF7Fh	;@0257B
@@8:	mov	word ptr [di+DM_SOURCE_COUNT], ax	;@02580
	mov	word ptr [di+DM_SOURCE_INDEX], bx	;@02583
	mov	word ptr [di+DM_CORREL_COUNT], cx	;@02586
	mov	word ptr [di+DM_CORREL_INDEX], dx	;@02589
	mov	ax, word ptr [bp+PNM_MODULE_FLAGS]	;@0258C
	mov	word ptr [di+DM_FLAGS], ax	;@0258F
	mov	ax, word ptr ds:[DEBUG_CLASSES_COUNT]	;@02592
	inc	ax	;@02595
	mov	word ptr ds:[DEBUG_MODEXT_RECORD+4], ax	;@02596
	mov	ax, word ptr ds:[DEBUG_OVERLOADS_COUNT]	;@02599
	inc	ax	;@0259C
	mov	word ptr ds:[DEBUG_MODEXT_RECORD], ax	;@0259D
	mov	ax, word ptr ds:[DEBUG_MEMBERS_COUNT]	;@025A0
	inc	ax	;@025A3
	mov	word ptr ds:[MEMBER_LIST_INDEX], ax	;@025A4
	mov	ax, word ptr ds:[DEBUG_SOURCE_FILES_COUNT]	;@025A7
	mov	word ptr ds:[MODULE_SOURCE_BASE], ax	;@025AA
	xor	ax, ax	;@025AD
	mov	word ptr ds:[CORRELATION_FILL], ax	;@025AF
	mov	word ptr ds:[CORRELATION_COUNT], ax	;@025B2
	mov	word ptr ds:[CORRELATION_INDEX_FILL], ax	;@025B5
	mov	word ptr ds:[LOCAL_SYMBOLS_FILL], ax	;@025B8
	mov	word ptr ds:[LOCAL_SYMBOL_COUNT], ax	;@025BB
	mov	word ptr ds:[LOCAL_LIST_FILL], ax	;@025BE
	mov	word ptr ds:[SCOPE_STACK_TOP], ax	;@025C1
	mov	word ptr ds:[DEBUG_SCOPE_DEPTH], ax	;@025C4
	mov	word ptr ds:[MODULE_FIRST_SYMBOL], ax	;@025C7
	dec	ax	;@025CA
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], ax	;@025CB
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], ax	;@025CE
	mov	word ptr ds:[CURRENT_SOURCE_FILE], ax	;@025D1
	mov	sp, bp	;@025D4
	pop	bp	;@025D6
	ret	;@025D7

; P2_THEADR: pass 2, THEADR (80h): take the next module entry (CURRENT_MODULE, kept in PASS2_MODULE;
; CURRENT_MODULE steps past it). A module not linked (MD_LINK_ORDER < 2) is skipped up to its MODEND
; (8Ah, MODEND_NEXT_MODULE); a linked one is copied to the record at 52Ah and, with debug information,
; P2_NEW_MODULE. Ignored inside a module (MODULE_NESTING nonzero).
P2_THEADR:	cmp	byte ptr ds:[MODULE_NESTING], 0	;@025D8
	je	@@1	;@025DD
	mov	si, word ptr ds:[RECORD_END]	;@025DF
	jmp	SKIP_RECORD	;@025E3
@@1:	dec	byte ptr ds:[MODULE_NESTING]	;@025E6
	mov	si, word ptr ds:[CURRENT_MODULE]	;@025EA
	mov	word ptr ds:[PASS2_MODULE], si	;@025EE
	push	si	;@025F2
	and	si, 3	;@025F3
	shl	si, 1	;@025F6
	shl	si, 1	;@025F8
	shl	si, 1	;@025FA
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@025FC
	pop	si	;@02600
	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;@02601
	mov	bh, 0	;@02605
	mov	cx, word ptr cs:BUILTIN_NAMES[bx]	;@02607
	mov	ax, 38h	;@0260C
	sub	ax, cx	;@0260F
	add	word ptr ds:[CURRENT_MODULE], cx	;@02611
	cmp	word ptr es:[si+MD_LINK_ORDER], 2	;@02615
	jb	@@3	;@0261A
	mov	di, 52Ah	;@0261C
	push	es	;@0261F
	push	ds	;@02620
	pop	es	;@02621
	pop	ds	;@02622
	shr	cx, 1	;@02623
	rep movsw	;@02625
	rcl	cx, 1	;@02627
	rep movsb	;@02629
	xchg	ax, cx	;@0262B
	rep stosb	;@0262C
	push	es	;@0262E
	push	ds	;@0262F
	pop	es	;@02630
	pop	ds	;@02631
	mov	al, byte ptr ds:[MODULE_NEW_OMF_FLAG]	;@02632
	mov	byte ptr ds:[MODULE_COMENT_FLAGS], al	;@02635
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@02638
	je	@@2	;@0263D
	push	word ptr ds:[CASE_SENSITIVE]	;@0263F
	mov	byte ptr ds:[CASE_SENSITIVE], 0	;@02643
	call	P2_NEW_MODULE	;@02648
	pop	ax	;@0264B
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@0264C
@@2:	jmp	SKIP_RECORD	;@0264F
@@3:	mov	si, word ptr ds:[RECORD_END]	;@02652
	inc	si	;@02656
@@4:	mov	cx, word ptr ds:[INPUT_BUFFER_END]	;@02657
	sub	cx, si	;@0265B
	cmp	cx, 3	;@0265D
	jae	@@5	;@02660
	call	REFILL_INPUT	;@02662
	jmp	@@4	;@02665
@@5:	mov	bl, byte ptr [si]	;@02667
	inc	si	;@02669
	lodsw	;@0266A
@@6:	mov	cx, word ptr ds:[INPUT_BUFFER_END]	;@0266B
	sub	cx, si	;@0266F
	cmp	cx, ax	;@02671
	jae	@@7	;@02673
	call	REFILL_INPUT	;@02675
	jmp	@@6	;@02678
@@7:	mov	di, si	;@0267A
	add	di, ax	;@0267C
	dec	di	;@0267E
	mov	word ptr ds:[RECORD_END], di	;@0267F
	cmp	bl, 8Ah	;@02683
	jne	@@3	;@02686
	jmp	MODEND_NEXT_MODULE	;@02688

; LOOKUP_NAME_SKIP: look up the counted name at DS:SI (NAME_LOOKUP_COPY, AL: upper-case flag)
; and step SI past it; returns its debug name number in AX (and BX), a new name being added to the
; debug name table with the next number.
LOOKUP_NAME_SKIP:	push	di	;@0268B
	push	ds	;@0268C
	pop	es	;@0268D
	push	si	;@0268E
	call	NAME_LOOKUP_COPY	;@0268F
	pop	si	;@02692
	mov	bx, ax	;@02693
	lodsb	;@02695
	cbw	;@02696
	add	si, ax	;@02697
	mov	ax, bx	;@02699
	pop	di	;@0269B
	ret	;@0269C

; LOOKUP_NAME: hash the name at SI (HASH_NAME_DS) and return in AX the debug symbol number
; (SY_DEBUG_NUMBER) of its symbol, 0 when the name has no symbol.
LOOKUP_NAME:	mov	ah, 0	;@0269D
	call	HASH_NAME_DS	;@0269F
	cmp	word ptr es:[bx], -1	;@026A2
	je	@@1	;@026A6
	push	bx	;@026A8
	and	bx, 3	;@026A9
	shl	bx, 1	;@026AC
	shl	bx, 1	;@026AE
	shl	bx, 1	;@026B0
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@026B2
	pop	bx	;@026B6
	mov	bx, word ptr es:[bx]	;@026B7
	push	bx	;@026BA
	and	bx, 3	;@026BB
	shl	bx, 1	;@026BE
	shl	bx, 1	;@026C0
	shl	bx, 1	;@026C2
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@026C4
	pop	bx	;@026C8
	mov	ax, word ptr es:[bx+SY_DEBUG_NUMBER]	;@026C9
	ret	;@026CD
@@1:	xor	ax, ax	;@026CE
	ret	;@026D0

; P2_COMENT_E2: pass 2, Borland COMENT class E2h (debug information).
P2_COMENT_E2:	xor	dx, dx	;@026D1
; P2_E2_NEXT: the loop over the member entries of an E2h (DX 0) or E4h (DX 1) record: each
; becomes a 5-byte entry at 290h (info, name number, type) written with WRITE_AT and counted in
; DEBUG_MEMBERS_COUNT. Info 40h/C0h (list start/end) carries two raw words. Otherwise the type is a
; type index (E2h; for info 60h the debug symbol number of the named symbol, LOOKUP_NAME) or a word
; (E4h); a type of 18h or more gets MODULE_TYPE_BASE added.
P2_E2_NEXT:	jmp	short @@6	;@026D3
@@1:	inc	word ptr ds:[DEBUG_MEMBERS_COUNT]	;@026D5
	mov	di, 290h	;@026D9
	lodsb	;@026DC
	mov	byte ptr [di], al	;@026DD
	cmp	al, 40h	;@026DF
	je	@@7	;@026E1
	cmp	al, 0C0h	;@026E3
	je	@@7	;@026E5
	push	si	;@026E7
	lodsb	;@026E8
	cbw	;@026E9
	and	ax, ax	;@026EA
	je	@@2	;@026EC
	dec	si	;@026EE
	push	dx	;@026EF
	xor	ax, ax	;@026F0
	call	LOOKUP_NAME_SKIP	;@026F2
	pop	dx	;@026F5
@@2:	pop	bx	;@026F6
	mov	word ptr [di+DEM_NAME], ax	;@026F7
	and	dx, dx	;@026FA
	jne	@@8	;@026FC
	cmp	byte ptr [di], 60h	;@026FE
	je	@@9	;@02701
	sub	bx, bx	;@02703
	add	bl, byte ptr [si]	;@02705
	jge	@@3	;@02707
	inc	si	;@02709
	sub	bl, 80h	;@0270A
	mov	bh, bl	;@0270D
	mov	bl, byte ptr [si]	;@0270F
@@3:	inc	si	;@02711
	cmp	bx, 18h	;@02712
	jb	@@4	;@02715
	add	bx, word ptr ds:[MODULE_TYPE_BASE]	;@02717
@@4:	mov	word ptr [di+DEM_TYPE], bx	;@0271B
@@5:	push	dx	;@0271E
	push	si	;@0271F
	mov	si, di	;@02720
	mov	cx, 5	;@02722
	mov	bp, 47Eh	;@02725
	mov	bx, 325h	;@02728
	call	WRITE_AT	;@0272B
	pop	si	;@0272E
	pop	dx	;@0272F
@@6:	cmp	si, word ptr ds:[RECORD_END]	;@02730
	jb	@@1	;@02734
	ret	;@02736
@@7:	lodsw	;@02737
	mov	word ptr [di+DEM_NAME], ax	;@02738
	lodsw	;@0273B
	mov	word ptr [di+DEM_TYPE], ax	;@0273C
	jmp	@@5	;@0273F
@@8:	lodsw	;@02741
	mov	bx, ax	;@02742
	jmp	@@4	;@02744
@@9:	push	si	;@02746
	push	di	;@02747
	push	dx	;@02748
	mov	si, bx	;@02749
	call	LOOKUP_NAME	;@0274B
	mov	bx, ax	;@0274E
	pop	dx	;@02750
	pop	di	;@02751
	pop	si	;@02752
	cmp	byte ptr [si], 80h	;@02753
	sbb	si, -2	;@02756
	jmp	@@4	;@02759

; P2_COMENT_E4: pass 2, Borland COMENT class E4h (debug information).
P2_COMENT_E4:	mov	dx, 1	;@0275B
	jmp	P2_E2_NEXT	;@0275E
P2_TYPE_HANDLERS	db	23h	;@02761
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
P2_COMENT_E3:	mov	di, 290h	;@0279F
	xor	ax, ax	;@027A2
	push	ds	;@027A4
	pop	es	;@027A5
	mov	cx, 4	;@027A6
	rep stosw	;@027A9
	sub	bx, bx	;@027AB
	add	bl, byte ptr [si]	;@027AD
	jge	@@1	;@027AF
	inc	si	;@027B1
	sub	bl, 80h	;@027B2
	mov	bh, bl	;@027B5
	mov	bl, byte ptr [si]	;@027B7
@@1:	inc	si	;@027B9
	push	bx	;@027BA
	lodsb	;@027BB
	cbw	;@027BC
	and	ax, ax	;@027BD
	je	@@2	;@027BF
	dec	si	;@027C1
	xor	ax, ax	;@027C2
	call	LOOKUP_NAME_SKIP	;@027C4
@@2:	mov	bx, 290h	;@027C7
	mov	word ptr [bx+DET_NAME], ax	;@027CA
	lodsw	;@027CD
	mov	word ptr [bx+DET_SIZE], ax	;@027CE
	lodsb	;@027D1
	mov	byte ptr [bx], al	;@027D2
	mov	di, offset P2_TYPE_HANDLERS	;@027D4
	push	cs	;@027D7
	pop	es	;@027D8
	mov	cx, 14h	;@027D9
@@3:	scasb	;@027DC
	je	@@4	;@027DD
	scasw	;@027DF
	loop	@@3	;@027E0
@@4:	push	word ptr es:[di]	;@027E2
	push	ds	;@027E5
	pop	es	;@027E6
	lea	di, [bx+DET_DATA]	;@027E7
	mov	cx, 8	;@027EA
	mov	dx, word ptr ds:[MODULE_TYPE_BASE]	;@027ED
	ret	;@027F1

; E3_TYPE_xx: the handlers of P2_TYPE_HANDLERS, one per kind of type in a COMENT E3h record.
; Each turns the record into the linker's 16-byte (CX = 10h) or 8-byte type entry at 290h;
; type indices below 18h are predefined, larger ones are moved by the module's base (DX).
; E3_TYPE_20_21: kinds 20h and 21h.
E3_TYPE_20_21:	movsw	;@027F2
	mov	cx, 10h	;@027F3
	jmp	short E3_TYPE_LIST	;@027F6

; E3_TYPE_1B: kind 1Bh, a word and one type index.
E3_TYPE_1B:	movsw	;@027F8
	mov	cx, 10h	;@027F9
	sub	bx, bx	;@027FC
	add	bl, byte ptr [si]	;@027FE
	jge	@@1	;@02800
	inc	si	;@02802
	sub	bl, 80h	;@02803
	mov	bh, bl	;@02806
	mov	bl, byte ptr [si]	;@02808
@@1:	inc	si	;@0280A
	mov	word ptr [di], bx	;@0280B
	cmp	bx, 18h	;@0280D
	jb	E3_WRITE_ENTRY	;@02810
	add	word ptr [di], dx	;@02812
	jmp	short E3_WRITE_ENTRY	;@02814

; E3_TYPE_1E_1F: kinds 1Eh and 1Fh.
E3_TYPE_1E_1F:	inc	di	;@02816

; E3_TYPE_LIST: store the current member list (39Dh) and start a new one.
E3_TYPE_LIST:	mov	ax, word ptr ds:[MEMBER_LIST_INDEX]	;@02817
	stosw	;@0281A
	jmp	short E3_NEW_LIST	;@0281B

; E3_TYPE_1A: kind 1Ah, one type index.
E3_TYPE_1A:	sub	bx, bx	;@0281D
	add	bl, byte ptr [si]	;@0281F
	jge	@@1	;@02821
	inc	si	;@02823
	sub	bl, 80h	;@02824
	mov	bh, bl	;@02827
	mov	bl, byte ptr [si]	;@02829
@@1:	inc	si	;@0282B
	mov	word ptr [di+DET_INDEX-DET_DATA], bx	;@0282C
	cmp	bx, 18h	;@0282F
	jb	E3_WRITE_ENTRY	;@02832
	add	word ptr [di+DET_INDEX-DET_DATA], dx	;@02834
	jmp	short E3_WRITE_ENTRY	;@02837

; E3_TYPE_23: kind 23h.
E3_TYPE_23:	sub	bx, bx	;@02839
	add	bl, byte ptr [si]	;@0283B
	jge	@@1	;@0283D
	inc	si	;@0283F
	sub	bl, 80h	;@02840
	mov	bh, bl	;@02843
	mov	bl, byte ptr [si]	;@02845
@@1:	inc	si	;@02847
	push	bx	;@02848
	lodsw	;@02849
	ror	ah, 1	;@0284A
	and	ah, 80h	;@0284C
	or	al, ah	;@0284F
	stosb	;@02851
	jmp	short E3_STORE_INDEX	;@02852

; E3_TYPE_INDEXED: kinds 15h-19h, 34h and 35h: a type index and one byte.
E3_TYPE_INDEXED:	sub	bx, bx	;@02854
	add	bl, byte ptr [si]	;@02856
	jge	@@1	;@02858
	inc	si	;@0285A
	sub	bl, 80h	;@0285B
	mov	bh, bl	;@0285E
	mov	bl, byte ptr [si]	;@02860
@@1:	inc	si	;@02862
	push	bx	;@02863
	movsb	;@02864

; E3_STORE_INDEX: store the type index on the stack, moved by the module's base if not
; predefined, and write the entry.
E3_STORE_INDEX:	pop	ax	;@02865
	stosw	;@02866
	cmp	ax, 18h	;@02867
	jb	E3_WRITE_ENTRY	;@0286A
	add	word ptr [di-2], dx	;@0286C
	jmp	short E3_WRITE_ENTRY	;@0286F

; E3_TYPE_24: kind 24h, one byte.
E3_TYPE_24:	movsb	;@02871
	jmp	short E3_WRITE_ENTRY	;@02872

; E3_TYPE_22: kind 22h.
E3_TYPE_22:	cmp	byte ptr [si], 80h	;@02874
	sbb	si, -2	;@02877
	mov	cx, 10h	;@0287A
	add	di, 3	;@0287D
	movsw	;@02880
	movsw	;@02881
	mov	ax, word ptr ds:[MEMBER_LIST_INDEX]	;@02882
	stosw	;@02885

; E3_NEW_LIST: the next member list starts after the last one written (4E4h).
E3_NEW_LIST:	mov	ax, word ptr ds:[DEBUG_MEMBERS_COUNT]	;@02886
	inc	ax	;@02889
	mov	word ptr ds:[MEMBER_LIST_INDEX], ax	;@0288A

; E3_WRITE_ENTRY: write the entry at 290h (CX bytes) as type number AX (popped) of the
; output's type table, and count its size in units of 8 bytes (4E2h).
E3_WRITE_ENTRY:	pop	ax	;@0288D
; E3_WRITE_AX: as E3_WRITE_ENTRY, with the type number already in AX.
E3_WRITE_AX:	sub	ax, 18h	;@0288E
	mov	di, cx	;@02891
	push	cx	;@02893
	mov	cl, 3	;@02894
	shl	ax, cl	;@02896
	shr	di, cl	;@02898
	add	word ptr ds:[DEBUG_TYPES_COUNT], di	;@0289A
	pop	cx	;@0289E
	push	si	;@0289F
	mov	si, 290h	;@028A0
	mov	dx, word ptr ds:[DEBUG_TYPES_POS_HIGH]	;@028A3
	add	ax, word ptr ds:[DEBUG_TYPES_POS]	;@028A7
	adc	dx, 0	;@028AB
	mov	bx, 47Eh	;@028AE
	call	IMAGE_WRITE_FAR	;@028B1
	pop	si	;@028B4
	ret	;@028B5

; E3_TYPE_30: kind 30h, a type index and a name.
E3_TYPE_30:	sub	bx, bx	;@028B6
	add	bl, byte ptr [si]	;@028B8
	jge	@@1	;@028BA
	inc	si	;@028BC
	sub	bl, 80h	;@028BD
	mov	bh, bl	;@028C0
	mov	bl, byte ptr [si]	;@028C2
@@1:	inc	si	;@028C4
	push	bx	;@028C5
	xor	al, al	;@028C6
	stosb	;@028C8
	push	di	;@028C9
	push	dx	;@028CA
	push	es	;@028CB
	xor	ax, ax	;@028CC
	call	LOOKUP_NAME_SKIP	;@028CE
	pop	es	;@028D1
	pop	dx	;@028D2
	pop	di	;@028D3
	mov	word ptr [di+DET_EXTRA_NAME-DET_INDEX], ax	;@028D4
	mov	cx, 10h	;@028D7
	jmp	E3_STORE_INDEX	;@028DA

; E3_TYPE_2E: kind 2Eh, the type of a C++ class (inferred): a class index moved by
; MODULE_CLASS_BASE (also kept in LAST_CLASS_INDEX); the entry's name is kept in LAST_CLASS_TYPE
; for the class record of P2_COMENT_ED and its type number in E3_TYPE_2E_VALUE; an 8-byte entry.
E3_TYPE_2E:	mov	ax, word ptr [bx+DET_NAME]	;@028DC
	mov	word ptr ds:[LAST_CLASS_TYPE], ax	;@028DF
	sub	bx, bx	;@028E2
	add	bl, byte ptr [si]	;@028E4
	jge	@@1	;@028E6
	inc	si	;@028E8
	sub	bl, 80h	;@028E9
	mov	bh, bl	;@028EC
	mov	bl, byte ptr [si]	;@028EE
@@1:	inc	si	;@028F0
	add	bx, word ptr ds:[MODULE_CLASS_BASE]	;@028F1
	mov	word ptr ds:[LAST_CLASS_INDEX], bx	;@028F5
	mov	word ptr [di+DET_INDEX-DET_DATA], bx	;@028F9
	pop	ax	;@028FC
	mov	word ptr ds:[E3_TYPE_2E_VALUE], ax	;@028FD
	jmp	E3_WRITE_AX	;@02900

; E3_TYPE_2D: kind 2Dh: a type index, one byte (stored before it) and a flags byte; when flag
; bit 0 is set, a type index (always moved by DX), an index stored doubled and, unless flag bit
; 3, a name (else 0); then a word with the flags' low nibble in bits 12-15. A 16-byte entry.
; Field meanings unknown.
E3_TYPE_2D:	lodsb	;@02902
	cbw	;@02903
	and	al, al	;@02904
	jns	@@1	;@02906
	sub	al, 80h	;@02908
	mov	ah, al	;@0290A
	lodsb	;@0290C
@@1:	movsb	;@0290D
	cmp	ax, 18h	;@0290E
	jb	@@2	;@02911
	add	ax, dx	;@02913
@@2:	stosw	;@02915
	lodsb	;@02916
	mov	cl, al	;@02917
	test	al, 1	;@02919
	je	@@7	;@0291B
	lodsb	;@0291D
	cbw	;@0291E
	and	al, al	;@0291F
	jns	@@3	;@02921
	sub	al, 80h	;@02923
	mov	ah, al	;@02925
	lodsb	;@02927
@@3:	add	ax, dx	;@02928
	stosw	;@0292A
	lodsb	;@0292B
	cbw	;@0292C
	and	al, al	;@0292D
	jns	@@4	;@0292F
	sub	al, 80h	;@02931
	mov	ah, al	;@02933
	lodsb	;@02935
@@4:	shl	ax, 1	;@02936
	stosw	;@02938
	xor	ax, ax	;@02939
	test	cl, 8	;@0293B
	jne	@@5	;@0293E
	push	di	;@02940
	push	cx	;@02941
	call	LOOKUP_NAME	;@02942
	pop	cx	;@02945
	pop	di	;@02946
	push	ds	;@02947
	pop	es	;@02948
@@5:	stosw	;@02949
@@6:	xor	ax, ax	;@0294A
	mov	ah, cl	;@0294C
	mov	cl, 4	;@0294E
	shl	ah, cl	;@02950
	stosw	;@02952
	mov	cx, 10h	;@02953
	jmp	E3_WRITE_ENTRY	;@02956
@@7:	add	di, 6	;@02959
	jmp	@@6	;@0295C

; E3_TYPE_33: kind 33h.
E3_TYPE_33:	inc	di	;@0295E
	lodsb	;@0295F
	cbw	;@02960
	and	al, al	;@02961
	jns	@@1	;@02963
	sub	al, 80h	;@02965
	mov	ah, al	;@02967
	lodsb	;@02969
@@1:	cmp	ax, 18h	;@0296A
	jb	@@2	;@0296D
	add	ax, dx	;@0296F
@@2:	stosw	;@02971
	lodsb	;@02972
	cbw	;@02973
	and	al, al	;@02974
	jns	@@3	;@02976
	sub	al, 80h	;@02978
	mov	ah, al	;@0297A
	lodsb	;@0297C
@@3:	add	ax, word ptr ds:[MODULE_CLASS_BASE]	;@0297D
	stosw	;@02981
	mov	cx, 10h	;@02982
	jmp	E3_WRITE_ENTRY	;@02985

; COMPARE_DEBUG_ENTRIES: the SORT callback for the debug-information entries.
COMPARE_DEBUG_ENTRIES:	push	ax	;@02988
	push	es	;@02989
	mov	es, word ptr ds:[LOCAL_SYMBOLS_PTR+2]	;@0298A
	mov	al, byte ptr es:[si+LS_CLASS]	;@0298E
	mov	ah, byte ptr es:[di+LS_CLASS]	;@02992
	and	ax, 303h	;@02996
	cmp	ah, al	;@02999
	jne	@@1	;@0299B
	mov	ax, word ptr es:[si+LS_SEGMENT]	;@0299D
	cmp	ax, word ptr es:[di+LS_SEGMENT]	;@029A1
	jne	@@1	;@029A5
	mov	ax, word ptr es:[si+LS_OFFSET]	;@029A7
	cmp	ax, word ptr es:[di+LS_OFFSET]	;@029AB
@@1:	pop	es	;@029AF
	pop	ax	;@029B0
	ret	;@029B1

; SORT_DEBUG_ENTRIES: flush the kept local symbols (LOCAL_SYMBOL_COUNT, class 0 and 1 from
; E6_KEEP_LOCAL): sort them by class, frame and offset (COMPARE_DEBUG_ENTRIES), write each
; 9-byte entry at DEBUG_SYMBOL_NEXT_POS and empty the buffers; then, inside a scope with
; HAS_SCOPE_CLASSES, fill the innermost scope's SC_CLASS_COUNT if still FFFFh. Called by
; P2_COMENT_E5, P2_COMENT_E7 and FINISH_MODULE_DEBUG.
SORT_DEBUG_ENTRIES:	push	bp	;@029B2
	mov	cx, word ptr ds:[LOCAL_SYMBOL_COUNT]	;@029B3
	jcxz	@@3	;@029B7
	cmp	cx, 1	;@029B9
	je	@@1	;@029BC
	shl	cx, 1	;@029BE
	mov	bp, offset COMPARE_DEBUG_ENTRIES	;@029C0
	mov	es, word ptr ds:[LOCAL_LIST_PTR+2]	;@029C3
	call	SORT	;@029C7
@@1:	mov	cx, word ptr ds:[LOCAL_SYMBOL_COUNT]	;@029CA
	xor	bx, bx	;@029CE
@@2:	mov	es, word ptr ds:[LOCAL_LIST_PTR+2]	;@029D0
	mov	si, word ptr es:[bx]	;@029D4
	push	bx	;@029D7
	push	cx	;@029D8
	mov	bp, 37Dh	;@029D9
	mov	cx, 9	;@029DC
	mov	bx, 309h	;@029DF
	call	WRITE_AT	;@029E2
	pop	cx	;@029E5
	pop	bx	;@029E6
	inc	bx	;@029E7
	inc	bx	;@029E8
	loop	@@2	;@029E9
	xor	ax, ax	;@029EB
	mov	word ptr ds:[LOCAL_SYMBOLS_FILL], ax	;@029ED
	mov	word ptr ds:[LOCAL_SYMBOL_COUNT], ax	;@029F0
	mov	word ptr ds:[LOCAL_LIST_FILL], ax	;@029F3
@@3:	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0	;@029F6
	je	@@4	;@029FB
	cmp	word ptr ds:[HAS_SCOPE_CLASSES], 0	;@029FD
	je	@@4	;@02A02
	mov	di, word ptr ds:[SCOPE_STACK_TOP]	;@02A04
	sub	di, 16h	;@02A08
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02A0B
	cmp	word ptr es:[di+SC_CLASS_COUNT], -1	;@02A0F
	jne	@@4	;@02A14
	mov	ax, word ptr ds:[DEBUG_CLASSES_COUNT]	;@02A16
	inc	ax	;@02A19
	sub	ax, word ptr es:[di+SC_FIRST_CLASS]	;@02A1A
	mov	word ptr es:[di+SC_CLASS_COUNT], ax	;@02A1E
@@4:	pop	bp	;@02A22
	ret	;@02A23

; FIND_DEBUG_SEGMENT: for segment entry BX, find its record in the debug segment table (16-byte
; entries at 371h, in chunks of FF0h bytes); keeps the record's offset in 395h and the
; segment's offset in its frame (SG_OFFSET) in 397h, and returns its number (from 1) in AX.
FIND_DEBUG_SEGMENT:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@02A24
	mov	cx, word ptr es:[bx+SG_OFFSET]	;@02A28
	mov	al, byte ptr es:[bx+SG_DEBUG_NUMBER]	;@02A2C
	and	ax, 0FFh	;@02A30
	je	@@2	;@02A33
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@02A35
	mov	bx, word ptr es:[bx+SD_MODULE]	;@02A39
	push	bx	;@02A3D
	and	bx, 3	;@02A3E
	shl	bx, 1	;@02A41
	shl	bx, 1	;@02A43
	shl	bx, 1	;@02A45
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@02A47
	pop	bx	;@02A4B
	mov	bx, word ptr es:[bx+MD_DEBUG_NUMBER]	;@02A4C
	dec	ax	;@02A50
	push	ax	;@02A51
	mov	ah, 10h	;@02A52
	mul	ah	;@02A54
	xchg	ax, si	;@02A56
	pop	ax	;@02A57
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@02A58
@@1:	cmp	bx, word ptr es:[si]	;@02A5C
	je	@@3	;@02A5F
	add	ax, 0FFh	;@02A61
	add	si, 0FF0h	;@02A64
	cmp	si, word ptr ds:[DEBUG_SEGMENTS_END]	;@02A68
	jb	@@1	;@02A6C
@@2:	call	BAD_OBJECT	;@02A6E
@@3:	mov	word ptr ds:[DEBUG_SEGMENT_BASE], cx	;@02A71
	inc	ax	;@02A75
	mov	word ptr ds:[DEBUG_SEGMENT_RECORD], si	;@02A76
	ret	;@02A7A

; P2_COMENT_E5: pass 2, Borland COMENT class E5h (debug information).
P2_COMENT_E5:	push	bp	;@02A7B
	mov	bp, sp	;@02A7C
	sub	sp, 8	;@02A7E
	push	si	;@02A81
	call	SORT_DEBUG_ENTRIES	;@02A82
	pop	si	;@02A85
	sub	bx, bx	;@02A86
	add	bl, byte ptr [si]	;@02A88
	jge	@@1	;@02A8A
	inc	si	;@02A8C
	sub	bl, 80h	;@02A8D
	mov	bh, bl	;@02A90
	mov	bl, byte ptr [si]	;@02A92
@@1:	inc	si	;@02A94
	cmp	bx, 4000h	;@02A95
	jle	@@2	;@02A99
	jmp	@@10	;@02A9B
@@2:	mov	byte ptr [bp+P2E5_FROM_SYMBOL], 0	;@02A9E
	xor	ax, ax	;@02AA2
@@3:	mov	word ptr [bp+P2E5_SEGMENT], bx	;@02AA4
	mov	word ptr [bp+P2E5_OFFSET], ax	;@02AA7
	mov	di, word ptr ds:[SCOPE_STACK_TOP]	;@02AAA
	add	word ptr ds:[SCOPE_STACK_TOP], 16h	;@02AAE
	mov	bx, di	;@02AB3
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02AB5
	mov	cx, 0Bh	;@02AB9
	xor	ax, ax	;@02ABC
	rep stosw	;@02ABE
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0	;@02AC0
	je	@@4	;@02AC5
	mov	ax, word ptr es:[bx-6]	;@02AC7
	mov	word ptr es:[bx+SC_PARENT], ax	;@02ACB
@@4:	mov	word ptr [bp+P2E5_SCOPE], bx	;@02ACF
	inc	word ptr ds:[DEBUG_SCOPES_COUNT]	;@02AD2
	mov	ax, word ptr ds:[DEBUG_SCOPES_COUNT]	;@02AD6
	mov	word ptr es:[bx+SC_NUMBER], ax	;@02AD9
	mov	ax, word ptr ds:[DEBUG_SCOPES_POS]	;@02ADD
	mov	word ptr es:[bx+SC_FILE_POS], ax	;@02AE0
	mov	ax, word ptr ds:[DEBUG_SCOPES_POS+2]	;@02AE4
	mov	word ptr es:[bx+SC_FILE_POS+2], ax	;@02AE7
	mov	ax, word ptr ds:[DEBUG_CLASSES_COUNT]	;@02AEB
	inc	ax	;@02AEE
	mov	word ptr es:[bx+SC_FIRST_CLASS], ax	;@02AEF
	mov	word ptr es:[bx+SC_CLASS_COUNT], 0FFFFh	;@02AF3
	add	word ptr ds:[DEBUG_SCOPES_POS], 0Ch	;@02AF9
	adc	word ptr ds:[DEBUG_SCOPES_POS+2], 0	;@02AFE
	mov	bx, word ptr [bp+P2E5_SEGMENT]	;@02B03
	push	si	;@02B06
	push	es	;@02B07
	cmp	byte ptr [bp+P2E5_FROM_SYMBOL], 0	;@02B08
	je	@@5	;@02B0C
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], 0FFFFh	;@02B0E
	jmp	short @@6	;@02B14
@@5:	cmp	bx, word ptr ds:[LINNUM_LAST_SEGMENT]	;@02B16
	je	@@7	;@02B1A
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], bx	;@02B1C
	dec	bx	;@02B20
	xchg	ax, bx	;@02B21
	mov	ah, 0Ah	;@02B22
	mul	ah	;@02B24
	xchg	ax, bx	;@02B26
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@02B27
@@6:	call	FIND_DEBUG_SEGMENT	;@02B2B
	mov	ax, word ptr [bp+P2E5_OFFSET]	;@02B2E
	and	ax, ax	;@02B31
	je	@@7	;@02B33
	mov	word ptr ds:[DEBUG_SEGMENT_BASE], ax	;@02B35
@@7:	mov	si, word ptr ds:[DEBUG_SEGMENT_RECORD]	;@02B38
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@02B3C
	cmp	word ptr es:[si+DSG_SCOPE_COUNT], 0	;@02B40
	jne	@@8	;@02B45
	mov	ax, word ptr ds:[DEBUG_SCOPES_COUNT]	;@02B47
	mov	word ptr es:[si+DSG_SCOPE_INDEX], ax	;@02B4A
@@8:	inc	word ptr es:[si+DSG_SCOPE_COUNT]	;@02B4E
	pop	es	;@02B52
	pop	si	;@02B53
	lodsw	;@02B54
	mov	bx, word ptr [bp+P2E5_SCOPE]	;@02B55
	mov	word ptr es:[bx+SC_OFFSET], ax	;@02B58
	inc	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@02B5C
	mov	word ptr ds:[E5_SCOPE_STATE], 0FFFFh	;@02B60
@@9:	mov	sp, bp	;@02B66
	pop	bp	;@02B68
	ret	;@02B69
@@10:	sub	bx, 4001h	;@02B6A
	shl	bx, 1	;@02B6E
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@02B70
	mov	es, word ptr ds:[EXTERN_TABLE_SEG]	;@02B74
	mov	bx, word ptr es:[bx]	;@02B78
	push	bx	;@02B7B
	and	bx, 3	;@02B7C
	shl	bx, 1	;@02B7F
	shl	bx, 1	;@02B81
	shl	bx, 1	;@02B83
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@02B85
	pop	bx	;@02B89
	mov	ax, word ptr es:[bx+SY_MODULE]	;@02B8A
	cmp	ax, word ptr ds:[PASS2_MODULE]	;@02B8E
	jne	@@11	;@02B92
	mov	ax, word ptr es:[bx+SY_OFFSET]	;@02B94
	mov	bx, word ptr es:[bx]	;@02B98
	mov	byte ptr [bp+P2E5_FROM_SYMBOL], 0FFh	;@02B9B
	jmp	@@3	;@02B9F
@@11:	inc	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@02BA2
	mov	word ptr ds:[E5_SCOPE_STATE], 1	;@02BA6
	mov	si, word ptr ds:[RECORD_END]	;@02BAC
	jmp	@@9	;@02BB0

; SEGMENT_INDEX_BASE: for segment index BX of the module: CX = the segment's offset in its
; frame (SG_OFFSET); for a relocatable segment AX = the frame value (FRAME_OF_SEGMENT of SG_FRAME)
; and BX = 0; for an absolute segment (align 0) AX = its frame number (SG_ABS_FRAME) and BX = 1.
; Only caller E6_SEGMENT_ADDRESS.
SEGMENT_INDEX_BASE:	dec	bx	;@02BB2
	xchg	ax, bx	;@02BB3
	mov	ah, 0Ah	;@02BB4
	mul	ah	;@02BB6
	xchg	ax, bx	;@02BB8
	mov	si, bx	;@02BB9
	add	si, word ptr ds:[MODULE_SEGMENT_BASE]	;@02BBB
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@02BBF
	mov	al, byte ptr es:[si+SD_ACBP]	;@02BC3
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@02BC7
	mov	cx, word ptr es:[si+SG_OFFSET]	;@02BCB
	mov	si, word ptr es:[si]	;@02BCF
	test	al, 0E0h	;@02BD2
	je	@@2	;@02BD4
	call	FRAME_OF_SEGMENT	;@02BD6
	xor	bx, bx	;@02BD9
@@1:	ret	;@02BDB
@@2:	mov	ax, si	;@02BDC
	mov	bx, 1	;@02BDE
	jmp	@@1	;@02BE1

; P2_COMENT_E6: pass 2, Borland COMENT class E6h (debug information).
P2_COMENT_E6:	cmp	word ptr ds:[E5_SCOPE_STATE], 1	;@02BE3
	jne	@@1	;@02BE8
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0	;@02BEA
	je	@@1	;@02BEF
	jmp	E6_SKIP	;@02BF1
@@1:	mov	ax, word ptr ds:[DEBUG_SYMBOLS_COUNT]	;@02BF4
	inc	ax	;@02BF7
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0	;@02BF8
	jne	@@3	;@02BFD
	cmp	word ptr ds:[MODULE_FIRST_SYMBOL], 0	;@02BFF
	jne	@@2	;@02C04
	mov	word ptr ds:[MODULE_FIRST_SYMBOL], ax	;@02C06
@@2:	jmp	short E6_LOOP	;@02C09
@@3:	mov	di, word ptr ds:[SCOPE_STACK_TOP]	;@02C0B
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02C0F
	cmp	word ptr es:[di-16h], 0	;@02C13
	jne	E6_LOOP	;@02C18
	mov	word ptr es:[di-16h], ax	;@02C1A
	jmp	short E6_LOOP	;@02C1E

; E6_NEXT_SYMBOL: one symbol of a COMENT E6h record: name, type index (moved by the module's
; base) and a class byte whose low three bits choose how its value is read (E6_CLASS_HANDLERS).
; Class 0 and 1 symbols go to the module's local list (E6_KEEP_LOCAL), others are written.
E6_NEXT_SYMBOL:	inc	word ptr ds:[DEBUG_SYMBOLS_COUNT]	;@02C20
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0	;@02C24
	je	@@1	;@02C29
	mov	di, word ptr ds:[SCOPE_STACK_TOP]	;@02C2B
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02C2F
	inc	word ptr es:[di-14h]	;@02C33
@@1:	xor	ax, ax	;@02C37
	call	LOOKUP_NAME_SKIP	;@02C39
	mov	di, 290h	;@02C3C
	mov	word ptr [di], ax	;@02C3F
	sub	bx, bx	;@02C41
	add	bl, byte ptr [si]	;@02C43
	jge	@@2	;@02C45
	inc	si	;@02C47
	sub	bl, 80h	;@02C48
	mov	bh, bl	;@02C4B
	mov	bl, byte ptr [si]	;@02C4D
@@2:	inc	si	;@02C4F
	cmp	bx, 18h	;@02C50
	jb	@@3	;@02C53
	add	bx, word ptr ds:[MODULE_TYPE_BASE]	;@02C55
@@3:	mov	word ptr [di+DE_TYPE], bx	;@02C59
	lodsb	;@02C5C
	mov	byte ptr [di+DE_CLASS], al	;@02C5D
	and	ax, 7	;@02C60
	mov	bx, ax	;@02C63
	shl	bx, 1	;@02C65
	call	word ptr cs:E6_CLASS_HANDLERS[bx]	;@02C67
	push	si	;@02C6C
	mov	si, 290h	;@02C6D
	mov	cx, 9	;@02C70
	mov	al, byte ptr [si+DE_CLASS]	;@02C73
	and	al, 7	;@02C76
	cmp	al, 1	;@02C78
	jbe	E6_KEEP_LOCAL	;@02C7A
	mov	bp, 47Eh	;@02C7C
	mov	bx, 309h	;@02C7F
	call	WRITE_AT	;@02C82
; E6_SYMBOL_DONE: one symbol written; restore the record pointer.
E6_SYMBOL_DONE:	pop	si	;@02C85
; E6_LOOP: the next symbol of the record, while any is left.
E6_LOOP:	cmp	si, word ptr ds:[RECORD_END]	;@02C86
	jb	E6_NEXT_SYMBOL	;@02C8A
; E6_DONE: the record is done.
E6_DONE:	ret	;@02C8C

; E6_KEEP_LOCAL: keep the 9-byte entry at 290h in the local symbol buffer (37Dh), with its
; offset in the list at 381h.
E6_KEEP_LOCAL:	mov	es, word ptr ds:[LOCAL_LIST_PTR+2]	;@02C8D
	mov	di, word ptr ds:[LOCAL_LIST_FILL]	;@02C91
	mov	ax, word ptr ds:[LOCAL_SYMBOLS_FILL]	;@02C95
	stosw	;@02C98
	mov	word ptr ds:[LOCAL_LIST_FILL], di	;@02C99
	mov	di, ax	;@02C9D
	mov	es, word ptr ds:[LOCAL_SYMBOLS_PTR+2]	;@02C9F
	shr	cx, 1	;@02CA3
	rep movsw	;@02CA5
	rcl	cx, 1	;@02CA7
	rep movsb	;@02CA9
	inc	word ptr ds:[LOCAL_SYMBOL_COUNT]	;@02CAB
	mov	word ptr ds:[LOCAL_SYMBOLS_FILL], di	;@02CAF
	jmp	E6_SYMBOL_DONE	;@02CB3
E6_CLASS_HANDLERS	dw	E6_GROUP_ADDRESS, E6_SEGMENT_ADDRESS, E6_WORD, E6_WORD, E6_BYTE, E6_DWORD, E6_NOTHING, E6_NOTHING	;@02CB5

; E6_DWORD: class 5, two words.
E6_DWORD:	lodsw	;@02CC5
	mov	word ptr [di+DE_OFFSET], ax	;@02CC6
	lodsw	;@02CC9
	mov	word ptr [di+DE_SEGMENT], ax	;@02CCA
	ret	;@02CCD

; E6_GROUP_ADDRESS: class 0, a group index, then a segment index and offset.
E6_GROUP_ADDRESS:	sub	bx, bx	;@02CCE
	add	bl, byte ptr [si]	;@02CD0
	jge	@@1	;@02CD2
	inc	si	;@02CD4
	sub	bl, 80h	;@02CD5
	mov	bh, bl	;@02CD8
	mov	bl, byte ptr [si]	;@02CDA
@@1:	inc	si	;@02CDC
	and	bx, bx	;@02CDD
	je	E6_SEGMENT_ADDRESS	;@02CDF
	dec	bx	;@02CE1
	shl	bx, 1	;@02CE2
	shl	bx, 1	;@02CE4
	add	bx, word ptr ds:[MODULE_GROUP_BASE]	;@02CE6
	mov	es, word ptr ds:[MODULE_GROUPS_SEG]	;@02CEA
	mov	bx, word ptr es:[bx]	;@02CEE
	push	bx	;@02CF1
	and	bx, 3	;@02CF2
	shl	bx, 1	;@02CF5
	shl	bx, 1	;@02CF7
	shl	bx, 1	;@02CF9
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@02CFB
	pop	bx	;@02CFF
	mov	ax, word ptr es:[bx]	;@02D00
	xor	cx, cx	;@02D03
	cmp	byte ptr [si], 0	;@02D05
	jne	E6_SEGMENT_ADDRESS	;@02D08
	cmp	byte ptr [si], 80h	;@02D0A
	sbb	si, -2	;@02D0D
	jmp	short E6_STORE_ADDRESS	;@02D10

; E6_SEGMENT_ADDRESS: class 1 (and class 0 with a segment index), a segment index and an
; offset: the frame value from SEGMENT_INDEX_BASE and the offset plus the segment's offset in
; its frame; for an absolute segment, bit 0 is set in DE_CLASS.
E6_SEGMENT_ADDRESS:	sub	bx, bx	;@02D12
	add	bl, byte ptr [si]	;@02D14
	jge	@@1	;@02D16
	inc	si	;@02D18
	sub	bl, 80h	;@02D19
	mov	bh, bl	;@02D1C
	mov	bl, byte ptr [si]	;@02D1E
@@1:	inc	si	;@02D20
	push	si	;@02D21
	call	SEGMENT_INDEX_BASE	;@02D22
	pop	si	;@02D25
	cmp	bx, 1	;@02D26
	jne	E6_STORE_ADDRESS	;@02D29
	mov	bl, byte ptr [di+DE_CLASS]	;@02D2B
	and	bl, 0F8h	;@02D2E
	or	bl, 1	;@02D31
	or	byte ptr [di+DE_CLASS], bl	;@02D34
; E6_STORE_ADDRESS: store segment AX and the offset after it (plus CX, the segment's base).
E6_STORE_ADDRESS:	mov	word ptr [di+DE_SEGMENT], ax	;@02D37
	lodsw	;@02D3A
	add	ax, cx	;@02D3B
	mov	word ptr [di+DE_OFFSET], ax	;@02D3D

; E6_NOTHING: classes 6 and 7, no value.
E6_NOTHING:	ret	;@02D40

; E6_WORD: classes 2 and 3, one word.
E6_WORD:	lodsw	;@02D41
; E6_STORE_WORD: store AX as the value, high word 0.
E6_STORE_WORD:	mov	word ptr [di+DE_SEGMENT], 0	;@02D42
	mov	word ptr [di+DE_OFFSET], ax	;@02D47
	ret	;@02D4A

; E6_BYTE: class 4, one signed byte.
E6_BYTE:	lodsb	;@02D4B
	cbw	;@02D4C
	jmp	E6_STORE_WORD	;@02D4D

; E6_SKIP: skip the rest of the record.
E6_SKIP:	mov	si, word ptr ds:[RECORD_END]	;@02D4F
	jmp	E6_DONE	;@02D53

; P2_COMENT_E7: pass 2, Borland COMENT class E7h (debug information).
P2_COMENT_E7:	push	si	;@02D56
	call	SORT_DEBUG_ENTRIES	;@02D57
	pop	si	;@02D5A
	cmp	word ptr ds:[E5_SCOPE_STATE], 1	;@02D5B
	je	@@4	;@02D60
	sub	word ptr ds:[SCOPE_STACK_TOP], 16h	;@02D62
	jl	@@3	;@02D67
	mov	bx, word ptr ds:[SCOPE_STACK_TOP]	;@02D69
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02D6D
	lodsw	;@02D71
	sub	ax, word ptr es:[bx+SC_OFFSET]	;@02D72
	mov	word ptr es:[bx+SC_LENGTH], ax	;@02D76
	mov	ax, word ptr ds:[DEBUG_SEGMENT_BASE]	;@02D7A
	add	word ptr es:[bx+SC_OFFSET], ax	;@02D7D
	push	si	;@02D81
	mov	ax, word ptr es:[bx+SC_FILE_POS]	;@02D82
	mov	dx, word ptr es:[bx+SC_FILE_POS+2]	;@02D86
	mov	si, bx	;@02D8A
	mov	cx, 0Ch	;@02D8C
	mov	bx, 36Dh	;@02D8F
	call	IMAGE_WRITE_FAR	;@02D92
	dec	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@02D95
	cmp	word ptr ds:[HAS_SCOPE_CLASSES], 0	;@02D99
	je	@@1	;@02D9E
	mov	si, word ptr ds:[SCOPE_STACK_TOP]	;@02DA0
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02DA4
	mov	cx, 4	;@02DA8
	mov	ax, word ptr es:[si+SC_NUMBER]	;@02DAB
	dec	ax	;@02DAF
	mul	cx	;@02DB0
	add	ax, word ptr ds:[DEBUG_SCOPE_CLASSES_POS]	;@02DB2
	adc	dx, word ptr ds:[DEBUG_SCOPE_CLASSES_POS+2]	;@02DB6
	add	si, 12h	;@02DBA
	mov	bx, 36Dh	;@02DBD
	call	IMAGE_WRITE_FAR	;@02DC0
@@1:	pop	si	;@02DC3
@@2:	ret	;@02DC4
@@3:	call	BAD_OBJECT	;@02DC5
@@4:	dec	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@02DC8
	mov	si, word ptr ds:[RECORD_END]	;@02DCC
	jmp	@@2	;@02DD0

; WRITE_SOURCE_ENTRY: write a 6-byte source file entry, numbered by 4F2h (also kept in 39Bh): AX and
; the two words at SI.
WRITE_SOURCE_ENTRY:	inc	word ptr ds:[DEBUG_SOURCE_FILES_COUNT]	;@02DD2
	mov	bx, word ptr ds:[DEBUG_SOURCE_FILES_COUNT]	;@02DD6
	mov	word ptr ds:[CURRENT_SOURCE_FILE], bx	;@02DDA
	mov	di, 290h	;@02DDE
	mov	bx, di	;@02DE1
	push	ds	;@02DE3
	pop	es	;@02DE4
	stosw	;@02DE5
	movsw	;@02DE6
	movsw	;@02DE7
	push	si	;@02DE8
	mov	si, bx	;@02DE9
	mov	cx, 6	;@02DEB
	mov	bp, 47Eh	;@02DEE
	mov	bx, 311h	;@02DF1
	call	WRITE_AT	;@02DF4
	pop	si	;@02DF7
	ret	;@02DF8

; P2_COMENT_E8: pass 2, Borland COMENT class E8h (debug information).
P2_COMENT_E8:	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh	;@02DF9
	sub	bx, bx	;@02DFF
	add	bl, byte ptr [si]	;@02E01
	jge	@@1	;@02E03
	inc	si	;@02E05
	sub	bl, 80h	;@02E06
	mov	bh, bl	;@02E09
	mov	bl, byte ptr [si]	;@02E0B
@@1:	inc	si	;@02E0D
	and	bx, bx	;@02E0E
	jne	@@2	;@02E10
	mov	ax, 1	;@02E12
	call	LOOKUP_NAME_SKIP	;@02E15
	call	WRITE_SOURCE_ENTRY	;@02E18
	jmp	short @@3	;@02E1B
@@2:	add	bx, word ptr ds:[MODULE_SOURCE_BASE]	;@02E1D
	mov	word ptr ds:[CURRENT_SOURCE_FILE], bx	;@02E21
	mov	si, word ptr ds:[RECORD_END]	;@02E25
@@3:	ret	;@02E29

; P2_COMENT_SKIP: pass 2, a Borland COMENT class TLINK has nothing to do with.
P2_COMENT_SKIP:	mov	si, word ptr ds:[RECORD_END]	;@02E2A
	ret	;@02E2E

; P2_COMENT_ED: pass 2, Borland COMENT class EDh (debug information).
P2_COMENT_ED:	lodsb	;@02E2F
	and	al, al	;@02E30
	je	@@4	;@02E32
	lodsb	;@02E34
	cbw	;@02E35
	and	al, al	;@02E36
	jns	@@1	;@02E38
	sub	al, 80h	;@02E3A
	mov	ah, al	;@02E3C
	lodsb	;@02E3E
@@1:	add	word ptr ds:[DEBUG_OVERLOADS_COUNT], ax	;@02E3F
	mov	cx, ax	;@02E43
@@2:	push	ds	;@02E45
	pop	es	;@02E46
	mov	di, 290h	;@02E47
	lodsb	;@02E4A
	cbw	;@02E4B
	and	al, al	;@02E4C
	jns	@@3	;@02E4E
	sub	al, 80h	;@02E50
	mov	ah, al	;@02E52
	lodsb	;@02E54
@@3:	add	ax, word ptr ds:[MODULE_SOURCE_BASE]	;@02E55
	stosw	;@02E59
	movsw	;@02E5A
	lodsb	;@02E5B
	mov	ah, 0	;@02E5C
	stosw	;@02E5E
	push	cx	;@02E5F
	xor	ax, ax	;@02E60
	call	LOOKUP_NAME_SKIP	;@02E62
	push	si	;@02E65
	mov	si, 290h	;@02E66
	mov	word ptr [si+DEO_NAME], ax	;@02E69
	mov	cx, 8	;@02E6C
	mov	bx, 33Dh	;@02E6F
	mov	bp, 47Eh	;@02E72
	call	WRITE_AT	;@02E75
	pop	si	;@02E78
	pop	cx	;@02E79
	loop	@@2	;@02E7A
	ret	;@02E7C
@@4:	sub	bx, bx	;@02E7D
	add	bl, byte ptr [si]	;@02E7F
	jge	@@5	;@02E81
	inc	si	;@02E83
	sub	bl, 80h	;@02E84
	mov	bh, bl	;@02E87
	mov	bl, byte ptr [si]	;@02E89
@@5:	inc	si	;@02E8B
	push	bx	;@02E8C
	mov	di, 290h	;@02E8D
	mov	ax, word ptr ds:[LAST_CLASS_TYPE]	;@02E90
	mov	word ptr [di+DEC_NAME], ax	;@02E93
	mov	ax, word ptr ds:[MEMBER_LIST_INDEX]	;@02E96
	mov	word ptr [di+DEC_MEMBER_LIST], ax	;@02E99
	mov	ax, word ptr ds:[DEBUG_MEMBERS_COUNT]	;@02E9C
	inc	ax	;@02E9F
	mov	word ptr ds:[MEMBER_LIST_INDEX], ax	;@02EA0
	lodsw	;@02EA3
	mov	word ptr [di+DEC_WORD_8], ax	;@02EA4
	lodsb	;@02EA7
	mov	byte ptr [di+DEC_FLAGS], al	;@02EA8
	mov	ax, word ptr ds:[DEBUG_PARENTS_COUNT]	;@02EAB
	inc	ax	;@02EAE
	mov	word ptr [di], ax	;@02EAF
	lodsb	;@02EB1
	cbw	;@02EB2
	and	al, al	;@02EB3
	jns	@@6	;@02EB5
	sub	al, 80h	;@02EB7
	mov	ah, al	;@02EB9
	lodsb	;@02EBB
@@6:	mov	word ptr [di+DEC_PARENT_COUNT], ax	;@02EBC
	add	word ptr ds:[DEBUG_PARENTS_COUNT], ax	;@02EBF
	mov	cx, ax	;@02EC3
	pop	ax	;@02EC5
	push	si	;@02EC6
	push	cx	;@02EC7
	add	ax, word ptr ds:[MODULE_CLASS_BASE]	;@02EC8
	dec	ax	;@02ECC
	mov	cx, 0Bh	;@02ECD
	mul	cx	;@02ED0
	add	ax, word ptr ds:[DEBUG_CLASSES_POS]	;@02ED2
	adc	dx, word ptr ds:[DEBUG_CLASSES_POS+2]	;@02ED6
	mov	si, 290h	;@02EDA
	mov	bx, 47Eh	;@02EDD
	call	IMAGE_WRITE_FAR	;@02EE0
	pop	cx	;@02EE3
	pop	si	;@02EE4
	jcxz	@@8	;@02EE5
	mov	bx, si	;@02EE7
	mov	dx, cx	;@02EE9
	mov	ax, word ptr ds:[MODULE_CLASS_BASE]	;@02EEB
@@7:	add	word ptr [bx], ax	;@02EEE
	inc	bx	;@02EF0
	inc	bx	;@02EF1
	loop	@@7	;@02EF2
	push	bx	;@02EF4
	mov	cx, dx	;@02EF5
	shl	cx, 1	;@02EF7
	mov	bx, 339h	;@02EF9
	mov	bp, 47Eh	;@02EFC
	call	WRITE_AT	;@02EFF
	pop	si	;@02F02
@@8:	inc	word ptr ds:[DEBUG_CLASSES_COUNT]	;@02F03
	ret	;@02F07

; P2_COMENT_F8: pass 2, Borland COMENT class F8h (debug information).
P2_COMENT_F8:	call	LOOKUP_NAME	;@02F08
	and	ax, ax	;@02F0B
	jne	@@1	;@02F0D
	mov	ax, 0FFFFh	;@02F0F
@@1:	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02F12
	mov	word ptr es:[SC_FUNCTION_SYMBOL], ax	;@02F16
	ret	;@02F1A

; P2_COMENT_EE: pass 2, Borland COMENT class EEh (debug information).
P2_COMENT_EE:	cmp	byte ptr ds:[OPTION_Z2], 1	;@02F1B
	je	@@5	;@02F20
	sub	bx, bx	;@02F22
	add	bl, byte ptr [si]	;@02F24
	jge	@@1	;@02F26
	inc	si	;@02F28
	sub	bl, 80h	;@02F29
	mov	bh, bl	;@02F2C
	mov	bl, byte ptr [si]	;@02F2E
@@1:	inc	si	;@02F30
	cmp	bx, 4000h	;@02F31
	jg	@@6	;@02F35
	dec	bx	;@02F37
	xchg	ax, bx	;@02F38
	mov	ah, 0Ah	;@02F39
	mul	ah	;@02F3B
	xchg	ax, bx	;@02F3D
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@02F3E
@@2:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@02F42
	mov	dx, word ptr es:[bx+SG_OFFSET]	;@02F46
	les	di, dword ptr ds:[COVERAGE_BUFFER_PTR]	;@02F4A
	mov	word ptr es:[di], bx	;@02F4E
	inc	di	;@02F51
	inc	di	;@02F52
	mov	cx, word ptr ds:[RECORD_END]	;@02F53
	sub	cx, si	;@02F57
	shr	cx, 1	;@02F59
	mov	word ptr es:[di], cx	;@02F5B
	inc	di	;@02F5E
	inc	di	;@02F5F
	jcxz	@@4	;@02F60
@@3:	lodsw	;@02F62
	add	ax, dx	;@02F63
	stosw	;@02F65
	mov	word ptr ds:[COVERAGE_BUFFER_PTR], di	;@02F66
	loop	@@3	;@02F6A
@@4:	ret	;@02F6C
@@5:	mov	si, word ptr ds:[RECORD_END]	;@02F6D
	jmp	@@4	;@02F71
@@6:	sub	bx, 4001h	;@02F73
	shl	bx, 1	;@02F77
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@02F79
	mov	es, word ptr ds:[EXTERN_TABLE_SEG]	;@02F7D
	mov	bx, word ptr es:[bx]	;@02F81
	push	bx	;@02F84
	and	bx, 3	;@02F85
	shl	bx, 1	;@02F88
	shl	bx, 1	;@02F8A
	shl	bx, 1	;@02F8C
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@02F8E
	pop	bx	;@02F92
	mov	ax, word ptr es:[bx+SY_MODULE]	;@02F93
	cmp	ax, word ptr ds:[PASS2_MODULE]	;@02F97
	jne	@@7	;@02F9B
	mov	bx, word ptr es:[bx]	;@02F9D
	jmp	@@2	;@02FA0
@@7:	mov	si, word ptr ds:[RECORD_END]	;@02FA2
	jmp	@@4	;@02FA6
PASS2_COMENT_CLASSES	dw	P2_COMENT_E2, P2_COMENT_E3, P2_COMENT_E4, P2_COMENT_E5, P2_COMENT_E6, P2_COMENT_E7, P2_COMENT_E8, P2_COMENT_SKIP	;@02FA8
	dw	P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_ED, P2_COMENT_EE, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP
	dw	P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_F8

; P2_COMENT: pass 2, COMENT (88h).
P2_COMENT:	lodsw	;@02FD6
	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;@02FD7
	je	@@1	;@02FDC
	cmp	byte ptr ds:[FILE_NO_DEBUG], 0	;@02FDE
	jne	@@1	;@02FE3
	mov	bl, ah	;@02FE5
	xor	bh, bh	;@02FE7
	sub	bx, 0E2h	;@02FE9
	jl	@@1	;@02FED
	cmp	bx, 17h	;@02FEF
	jae	@@1	;@02FF2
	shl	bx, 1	;@02FF4
	call	word ptr cs:PASS2_COMENT_CLASSES[bx]	;@02FF6
	cmp	si, word ptr ds:[RECORD_END]	;@02FFB
	je	@@1	;@02FFF
	call	BAD_OBJECT	;@03001
@@1:	jmp	SKIP_RECORD	;@03004

; EXPAND_LIDATA_BLOCK: expand one iterated data block of a LIDATA record (a repeat count, then
; nested blocks or the data), recursively.
EXPAND_LIDATA_BLOCK:	push	ax	;@03007
	lodsw	;@03008
	xchg	ax, bx	;@03009
	mov	di, word ptr ds:[DATA_RECORD_32BIT]	;@0300A
	and	di, di	;@0300E
	je	@@2	;@03010
	lodsw	;@03012
	xchg	ax, di	;@03013
	jmp	short @@2	;@03014
@@1:	pop	si	;@03016
@@2:	push	si	;@03017
	lodsw	;@03018
	or	ax, ax	;@03019
	je	@@5	;@0301B
	push	di	;@0301D
	push	bx	;@0301E
@@3:	call	EXPAND_LIDATA_BLOCK	;@0301F
	dec	ax	;@03022
	jne	@@3	;@03023
	pop	bx	;@03025
	pop	di	;@03026
	sub	bx, 1	;@03027
	sbb	di, 0	;@0302A
	jne	@@1	;@0302D
	or	bx, bx	;@0302F
	jne	@@1	;@03031
	jmp	short @@6	;@03033
@@4:	pop	si	;@03035
@@5:	push	si	;@03036
	push	di	;@03037
	push	bx	;@03038
	lodsb	;@03039
	mov	ah, 0	;@0303A
	xchg	ax, cx	;@0303C
	call	IMAGE_WRITE	;@0303D
	xchg	ax, cx	;@03040
	pop	bx	;@03041
	pop	di	;@03042
	sub	bx, 1	;@03043
	sbb	di, 0	;@03046
	jne	@@4	;@03049
	or	bx, bx	;@0304B
	jne	@@4	;@0304D
	pop	ax	;@0304F
@@6:	pop	ax	;@03050
	pop	ax	;@03051
	ret	;@03052

; P2_FLUSH_DATA: write the data record held from the last LEDATA (DATA_RECORD_KIND 0) or LIDATA
; (1, expanded by EXPAND_LIDATA_BLOCK), its fixups already applied, to the image at
; (DATA_SEGMENT_OVERLAY:(DATA_SEGMENT_FRAME + HEADER_PARAGRAPHS)) * 16 + DATA_RECORD_OFFSET (32
; bits), with one byte more in front when FAR_CALL_CARRY_BYTES is set (CHECK_FAR_CALL rewrote the
; opcode before the record); then no record is held (DATA_RECORD_KIND FFh). Keeps
; HELD_DATA_LAST_BYTE, HELD_DATA_END and HELD_DATA_SEGMENT for CHECK_FAR_CALL (FFFFh when no
; record was held). Called by P2_LEDATA, P2_LIDATA and P2_MODEND.
P2_FLUSH_DATA:	push	si	;@03053
	cmp	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@03054
	je	@@5	;@03059
	mov	cx, word ptr ds:[DATA_RECORD_LENGTH]	;@0305B
	mov	si, 0A50h	;@0305F
	mov	bx, cx	;@03062
	mov	al, byte ptr [bx+si-1]	;@03064
	mov	byte ptr ds:[HELD_DATA_LAST_BYTE], al	;@03067
	mov	bx, word ptr ds:[DATA_RECORD_OFFSET]	;@0306A
	mov	dx, cx	;@0306E
	add	dx, bx	;@03070
	mov	word ptr ds:[HELD_DATA_END], dx	;@03072
	mov	dx, word ptr ds:[RECORD_DATA_SEGMENT]	;@03076
	mov	word ptr ds:[HELD_DATA_SEGMENT], dx	;@0307A
	sub	ax, ax	;@0307E
	xchg	byte ptr ds:[FAR_CALL_CARRY_BYTES], al	;@03080
	add	cx, ax	;@03084
	sub	si, ax	;@03086
	sub	bx, ax	;@03088
	mov	ax, word ptr ds:[DATA_SEGMENT_FRAME]	;@0308A
	add	ax, word ptr ds:[HEADER_PARAGRAPHS]	;@0308D
	mov	dl, byte ptr ds:[DATA_SEGMENT_OVERLAY]	;@03091
	mov	dh, 0	;@03095
	adc	dl, dh	;@03097
	shl	ax, 1	;@03099
	rcl	dx, 1	;@0309B
	shl	ax, 1	;@0309D
	rcl	dx, 1	;@0309F
	shl	ax, 1	;@030A1
	rcl	dx, 1	;@030A3
	shl	ax, 1	;@030A5
	rcl	dx, 1	;@030A7
	add	ax, bx	;@030A9
	adc	dx, word ptr ds:[DATA_RECORD_OFFSET+2]	;@030AB
	cmp	byte ptr ds:[DATA_RECORD_KIND], 1	;@030AF
	je	@@2	;@030B4
	call	IMAGE_WRITE	;@030B6
@@1:	pop	si	;@030B9
	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@030BA
	ret	;@030BF
@@2:	xchg	ax, cx	;@030C0
	add	ax, 0A50h	;@030C1
	jmp	short @@4	;@030C4
@@3:	call	EXPAND_LIDATA_BLOCK	;@030C6
@@4:	cmp	si, ax	;@030C9
	jb	@@3	;@030CB
	jmp	@@1	;@030CD
@@5:	mov	word ptr ds:[HELD_DATA_SEGMENT], 0FFFFh	;@030CF
	jmp	@@1	;@030D5

; CHECK_FAR_CALL: a pointer fixup whose target segment BX is the first segment of the frame
; holding the fixup (RECORD_DATA_SEGMENT), that frame being code or overlay (GE_KIND 1 or 3):
; if the opcode before the fixup at DX (DATA_BUFFER_OPCODE, or HELD_DATA_LAST_BYTE when the
; fixup starts a record continuing the held one) is a far call 9Ah, it becomes NOP, PUSH CS,
; CALL near (90h 0Eh E8h); a far jump EAh becomes NOP, NOP, JMP near (90h 90h E9h). The fixup
; then becomes a near offset 2 bytes on (DX += F802h: offset +2, pointer -> offset location),
; CX = the displacement from the next instruction, FIXUP_DEFAULT_OFFSET = FFFFh, and
; FAR_CALL_CARRY_BYTES = 1 when the opcode was in the previous record; returns carry set.
; Otherwise carry clear and nothing changed. Callers FIX_POINTER, DECODE_FIXUP (NE output).
CHECK_FAR_CALL:	push	di	;@030D7
	push	si	;@030D8
	push	ax	;@030D9
	mov	di, word ptr ds:[RECORD_DATA_SEGMENT]	;@030DA
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@030DE
	mov	di, word ptr es:[di]	;@030E2
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@030E5
	cmp	byte ptr es:[di+GE_KIND], 1	;@030E9
	je	@@1	;@030EE
	cmp	byte ptr es:[di+GE_KIND], 3	;@030F0
	jne	@@7	;@030F5
@@1:	cmp	bx, word ptr es:[di+GE_FIRST_SEGMENT]	;@030F7
	jne	@@7	;@030FB
	mov	di, 3FFh	;@030FD
	and	di, dx	;@03100
	je	@@6	;@03102
	mov	al, byte ptr [di+DATA_BUFFER_OPCODE]	;@03104
@@2:	mov	si, word ptr [di+RECORD_DATA_BUFFER]	;@03108
	cmp	al, 9Ah	;@0310C
	je	@@3	;@0310E
	cmp	al, 0EAh	;@03110
	jne	@@7	;@03112
	mov	word ptr [di+DATA_BUFFER_OPCODE], 9090h	;@03114
	mov	byte ptr [di+RECORD_DATA_BUFFER+1], 0E9h	;@0311A
	jmp	short @@4	;@0311F
@@3:	mov	word ptr [di+DATA_BUFFER_OPCODE], 0E90h	;@03121
	mov	byte ptr [di+RECORD_DATA_BUFFER+1], 0E8h	;@03127
@@4:	or	di, di	;@0312C
	jne	@@5	;@0312E
	mov	byte ptr ds:[FAR_CALL_CARRY_BYTES], 1	;@03130
@@5:	add	dx, 0F802h	;@03135
	mov	word ptr [di+RECORD_DATA_BUFFER+2], si	;@03139
	sub	cx, di	;@0313D
	sub	cx, 4	;@0313F
	sub	cx, word ptr ds:[DATA_RECORD_OFFSET]	;@03142
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh	;@03146
	stc	;@0314C
	jmp	short @@8	;@0314D
@@6:	mov	si, word ptr ds:[HELD_DATA_SEGMENT]	;@0314F
	cmp	si, word ptr ds:[RECORD_DATA_SEGMENT]	;@03153
	jne	@@7	;@03157
	mov	si, word ptr ds:[HELD_DATA_END]	;@03159
	cmp	si, word ptr ds:[DATA_RECORD_OFFSET]	;@0315D
	jne	@@7	;@03161
	mov	al, byte ptr ds:[HELD_DATA_LAST_BYTE]	;@03163
	jmp	@@2	;@03166
@@7:	clc	;@03168
@@8:	pop	ax	;@03169
	pop	si	;@0316A
	pop	di	;@0316B
	ret	;@0316C

; TARGET_OFFSET: the target offset of the fixup at DX in the record buffer: CX plus the word
; already there (or the default in 21Ch), with the target's segment entry BX.
TARGET_OFFSET:	mov	di, 3FFh	;@0316D
	and	di, dx	;@03170
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03172
	mov	bx, word ptr es:[bx+SG_STUB_SEGMENT]	;@03176
	cmp	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0	;@0317A
	je	@@1	;@0317F
	cmp	word ptr [di+RECORD_DATA_BUFFER], 0	;@03181
	jne	@@1	;@03186
	mov	cx, word ptr ds:[FIXUP_DEFAULT_OFFSET]	;@03188
	ret	;@0318C
@@1:	add	cx, word ptr [di+RECORD_DATA_BUFFER]	;@0318D
	mov	si, word ptr es:[bx+SG_PUBLICS]	;@03191
	jmp	short @@3	;@03195
@@2:	mov	si, word ptr es:[si+SY_NEXT_IN_SEGMENT]	;@03197
@@3:	cmp	si, -1	;@0319B
	je	@@4	;@0319E
	push	si	;@031A0
	and	si, 3	;@031A1
	shl	si, 1	;@031A4
	shl	si, 1	;@031A6
	shl	si, 1	;@031A8
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@031AA
	pop	si	;@031AE
	cmp	cx, word ptr es:[si+SY_OFFSET]	;@031AF
	jne	@@2	;@031B3
	mov	word ptr [di+RECORD_DATA_BUFFER], 0	;@031B5
	mov	cx, word ptr es:[si+SY_STUB_OFFSET]	;@031BB
	ret	;@031BF
@@4:	sub	cx, word ptr [di+RECORD_DATA_BUFFER]	;@031C0
	ret	;@031C4

; the fixup handlers, by location type (bits 2-4 of the locat byte: lobyte, offset, base, pointer, hibyte, loader-resolved offset)
FIXUP_LOCATIONS	dw	FIX_LOBYTE, FIX_OFFSET, FIX_BASE, FIX_POINTER, FIX_LOBYTE, FIX_LOADER_OFFSET, FIX_LOBYTE, FIX_LOBYTE	;@031C5

; FIXUP_BY_LOCATION: (DECODE_IN_FRAME) segment BX is in the overlay class or @OVYDATA: go to
; the handler of the fixup's location type (FIXUP_LOCATIONS, bits 2-4 of DH), which may point
; the target at its overlay stub (stub segment in BX, stub offset in CX) or make a far call or
; jump near (CHECK_FAR_CALL). Saves DI, SI and AX; every handler returns through FIX_LOBYTE.
FIXUP_BY_LOCATION:	push	di	;@031D5
	push	si	;@031D6
	push	ax	;@031D7
	mov	ax, 1Ch	;@031D8
	and	al, dh	;@031DB
	shr	ax, 1	;@031DD
	xchg	ax, di	;@031DF
	jmp	word ptr cs:FIXUP_LOCATIONS[di]	;@031E0

; FIX_OFFSET: offset location: nothing for a target in @OVYDATA, for a fixup in a frame that
; is not code or overlay (GE_KIND 1 or 3), or for a target segment BX that is that frame's first
; segment; otherwise use the target's overlay stub (FIX_LOADER_OFFSET).
FIX_OFFSET:	mov	ax, word ptr ds:[OVYDATA_NAME]	;@031E5
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@031E8
	cmp	ax, word ptr es:[bx+SD_CLASS]	;@031EC
	je	FIX_LOBYTE	;@031F0
	mov	di, word ptr ds:[RECORD_DATA_SEGMENT]	;@031F2
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@031F6
	mov	di, word ptr es:[di]	;@031FA
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@031FD
	cmp	byte ptr es:[di+GE_KIND], 1	;@03201
	je	@@1	;@03206
	cmp	byte ptr es:[di+GE_KIND], 3	;@03208
	jne	FIX_LOBYTE	;@0320D
@@1:	cmp	bx, word ptr es:[di+GE_FIRST_SEGMENT]	;@0320F
	jne	FIX_LOADER_OFFSET	;@03213
	jmp	short FIX_LOBYTE	;@03215

; FIX_POINTER: far pointer location: a target in @OVYDATA gets its stub segment
; (FIX_LOBYTE_SEGMENT); a far call or jump into the same code frame is made near (CHECK_FAR_CALL,
; done when it was); otherwise the target becomes its overlay stub (FIX_LOADER_OFFSET).
FIX_POINTER:	mov	ax, word ptr ds:[OVYDATA_NAME]	;@03217
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0321A
	cmp	ax, word ptr es:[bx+SD_CLASS]	;@0321E
	je	FIX_LOBYTE_SEGMENT	;@03222
	call	CHECK_FAR_CALL	;@03224
	jb	FIX_LOBYTE	;@03227

; FIX_LOADER_OFFSET: loader-resolved offset location, also the tail of FIX_OFFSET and
; FIX_POINTER: point the target at its overlay stub (TARGET_OFFSET): BX = the stub segment, CX =
; the external's stub offset (FIXUP_DEFAULT_OFFSET) when the word at the fixup is 0, else the
; SY_STUB_OFFSET of the overlay segment's public at the target offset (the word cleared); when
; no public is at that offset (SI = FFFFh), warn (FIXUP_OVERLAY_STUB).
FIX_LOADER_OFFSET:	call	TARGET_OFFSET	;@03229
	cmp	si, -1	;@0322C
	je	FIXUP_OVERLAY_STUB	;@0322F

; FIX_LOBYTE: low byte, high byte and unknown locations: no overlay redirection; also the
; common exit of every FIXUP_LOCATIONS handler (restores AX, SI and DI).
FIX_LOBYTE:	pop	ax	;@03231
	pop	si	;@03232
	pop	di	;@03233
	ret	;@03234

; FIX_BASE: segment (base) location: the target segment becomes its overlay stub segment
; (FIX_LOBYTE_SEGMENT); for a target in @OVYDATA BASE_FIXUP_SEGMENT is also set to FFFFh.
FIX_BASE:	mov	ax, word ptr ds:[OVYDATA_NAME]	;@03235
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@03238
	cmp	ax, word ptr es:[bx+SD_CLASS]	;@0323C
	jne	FIX_LOBYTE_SEGMENT	;@03240
	mov	word ptr ds:[BASE_FIXUP_SEGMENT], 0FFFFh	;@03242

; FIX_LOBYTE_SEGMENT: replace the target segment BX with its overlay stub segment (SG_STUB_SEGMENT) and return through FIX_LOBYTE.
FIX_LOBYTE_SEGMENT:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03248
	mov	bx, word ptr es:[bx+SG_STUB_SEGMENT]	;@0324C
	jmp	FIX_LOBYTE	;@03250

; FIXUP_OVERLAY_STUB: (FIX_LOADER_OFFSET) no public of the overlay segment is at the target
; offset: warn "No stub for fixup at <segment>:<offset>" with the fixup's own segment
; (RECORD_DATA_SEGMENT) and offset, and return through FIX_LOBYTE with the offset unchanged (BX
; is already the stub segment).
FIXUP_OVERLAY_STUB:	push	si	;@03252
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]	;@03253
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@03257
	mov	si, word ptr es:[si]	;@0325B
	mov	di, 28h	;@0325E
	call	COPY_NAME	;@03261
	mov	ax, word ptr ds:[FIXUP_LOCAT_WORD]	;@03264
	and	ax, 3FFh	;@03267
	add	ax, word ptr ds:[DATA_RECORD_OFFSET]	;@0326A
	mov	di, 78h	;@0326E
	push	ax	;@03271
	mov	al, ah	;@03272
	call	HEX_BYTE	;@03274
	pop	ax	;@03277
	call	HEX_BYTE	;@03278
	mov	byte ptr [di], 0	;@0327B
	mov	ds, word ptr cs:DATA_SEGMENT	;@0327E
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@03283
	push	ds	;@03289
	mov	ax, 78h	;@0328A
	push	ax	;@0328D
	push	ds	;@0328E
	mov	ax, 28h	;@0328F
	push	ax	;@03292
	mov	cx, 8	;@03293
	push	cx	;@03296
	mov	ax, M_NO_STUB_FOR_FIXUP	;@03297
	push	ax	;@0329A
	call	WARNING	;@0329B
	pop	si	;@0329E
	jmp	FIX_LOBYTE	;@0329F

; FIND_FP_FIXUP_NAME: (DECODE_FIXUP, NE output) for an absolute external ES:BX, look its name
; up among the nine floating-point fixup names at 460h-470h (FIARQQ .. FJCRQQ, entered by
; PREDEFINE_NAMES); when found, the target value is 0 (CX, FIXUP_TARGET_HIGH), FIXUP_FLAGS gets
; 40h and the name is kept in OVERLAY_FIXUP_TARGET, from which NE_FLOAT_OSFIXUP (called by
; P2_FIXUPP) makes an NE OS fixup for the first six names. Keeps AX, BX, SI (formerly FIND_LOCATION_KIND).
FIND_FP_FIXUP_NAME:	push	ax	;@032A1
	push	bx	;@032A2
	push	si	;@032A3
	mov	ax, word ptr es:[bx+SY_NAME]	;@032A4
	mov	si, 460h	;@032A8
	mov	bx, 9	;@032AB
@@1:	cmp	ax, word ptr [si]	;@032AE
	je	@@3	;@032B0
	add	si, 2	;@032B2
	dec	bx	;@032B5
	jne	@@1	;@032B6
@@2:	pop	si	;@032B8
	pop	bx	;@032B9
	pop	ax	;@032BA
	ret	;@032BB
@@3:	xor	cx, cx	;@032BC
	mov	word ptr ds:[FIXUP_TARGET_HIGH], cx	;@032BE
	or	byte ptr ds:[FIXUP_FLAGS], 40h	;@032C2
	mov	word ptr ds:[OVERLAY_FIXUP_TARGET], ax	;@032C7
	jmp	@@2	;@032CA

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
DECODE_FIXUP:	mov	word ptr ds:[FIXUP_LOCAT_WORD], dx	;@032CC
	xor	ax, ax	;@032D0
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], ax	;@032D2
	mov	word ptr ds:[FIXUP_LOCATION], ax	;@032D5
	mov	word ptr ds:[FIXUP_LOCATION+2], ax	;@032D8
	mov	byte ptr ds:[FIXUP_FLAGS], al	;@032DB
	mov	word ptr ds:[FIXUP_TARGET_HIGH], ax	;@032DE
	dec	ax	;@032E1
	mov	word ptr ds:[FIXUP_TARGET_NAME], ax	;@032E2
	mov	word ptr ds:[FIXUP_TARGET_SYMBOL], ax	;@032E5
	lodsb	;@032E8
	mov	ah, al	;@032E9
	and	al, 0F0h	;@032EB
	js	@@2	;@032ED
	cmp	al, 30h	;@032EF
	jae	@@3	;@032F1
	sub	bx, bx	;@032F3
	add	bl, byte ptr [si]	;@032F5
	jge	@@1	;@032F7
	inc	si	;@032F9
	sub	bl, 80h	;@032FA
	mov	bh, bl	;@032FD
	mov	bl, byte ptr [si]	;@032FF
@@1:	inc	si	;@03301
	mov	bp, bx	;@03302
	jmp	short @@4	;@03304
@@2:	shr	al, 1	;@03306
	shr	al, 1	;@03308
	shr	al, 1	;@0330A
	mov	bx, ax	;@0330C
	and	bx, 6	;@0330E
	mov	bp, word ptr [bx+FRAME_THREAD_INDEX]	;@03311
	shr	bx, 1	;@03315
	mov	al, byte ptr [bx+FRAME_THREAD_METHOD]	;@03317
	jmp	short @@4	;@0331B
@@3:	ja	@@4	;@0331D
	xchg	ax, bp	;@0331F
	lodsw	;@03320
	xchg	ax, bp	;@03321
@@4:	test	ah, 8	;@03322
	jne	@@6	;@03325
	test	ah, 4	;@03327
	jne	@@10	;@0332A
	and	ah, 3	;@0332C
	cmp	ah, 3	;@0332F
	je	@@8	;@03332
	sub	bx, bx	;@03334
	add	bl, byte ptr [si]	;@03336
	jge	@@5	;@03338
	inc	si	;@0333A
	sub	bl, 80h	;@0333B
	mov	bh, bl	;@0333E
	mov	bl, byte ptr [si]	;@03340
@@5:	inc	si	;@03342
	xchg	ax, cx	;@03343
	lodsw	;@03344
	xchg	ax, cx	;@03345
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@03346
	je	@@12	;@0334B
	push	word ptr [si]	;@0334D
	inc	si	;@0334F
	inc	si	;@03350
	pop	word ptr ds:[FIXUP_TARGET_HIGH]	;@03351
	jmp	short @@12	;@03355
@@6:	sub	cx, cx	;@03357
	test	ah, 4	;@03359
	jne	@@7	;@0335C
	xchg	ax, cx	;@0335E
	lodsw	;@0335F
	xchg	ax, cx	;@03360
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@03361
	je	@@7	;@03366
	xchg	ax, bx	;@03368
	lodsw	;@03369
	xchg	ax, bx	;@0336A
	mov	word ptr ds:[FIXUP_TARGET_HIGH], bx	;@0336B
@@7:	mov	bl, ah	;@0336F
	and	bx, 3	;@03371
	mov	ah, byte ptr [bx+TARGET_THREAD_METHOD]	;@03374
	shl	bx, 1	;@03378
	mov	bx, word ptr [bx+TARGET_THREAD_INDEX]	;@0337A
	jmp	short @@12	;@0337E
@@8:	mov	bx, word ptr [si]	;@03380
	mov	cx, word ptr [si+2]	;@03382
	add	si, 4	;@03385
	jmp	short @@12	;@03388
@@9:	mov	bx, word ptr [si]	;@0338A
	add	si, 2	;@0338C
	jmp	short @@12	;@0338F
@@10:	sub	cx, cx	;@03391
	and	ah, 3	;@03393
	cmp	ah, 3	;@03396
	je	@@9	;@03399
	sub	bx, bx	;@0339B
	add	bl, byte ptr [si]	;@0339D
	jge	@@11	;@0339F
	inc	si	;@033A1
	sub	bl, 80h	;@033A2
	mov	bh, bl	;@033A5
	mov	bl, byte ptr [si]	;@033A7
@@11:	inc	si	;@033A9
@@12:	cmp	ah, 2	;@033AA
	je	@@13	;@033AD
	ja	@@14	;@033AF
	or	ah, ah	;@033B1
	je	@@16	;@033B3
	jmp	@@20	;@033B5
@@13:	jmp	@@27	;@033B8
@@14:	jmp	@@35	;@033BB
@@15:	jmp	FIXUP_OVERFLOW	;@033BE
@@16:	cmp	bx, 4000h	;@033C1
	jle	@@17	;@033C5
	jmp	@@26	;@033C7
@@17:	or	byte ptr ds:[FIXUP_FLAGS], 4	;@033CA
	cmp	bx, word ptr ds:[MODULE_SEGMENT_COUNT]	;@033CF
	ja	@@15	;@033D3
	dec	bx	;@033D5
	xchg	ax, bx	;@033D6
	mov	ah, 0Ah	;@033D7
	mul	ah	;@033D9
	xchg	ax, bx	;@033DB
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@033DC
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@033E0
	add	cx, word ptr es:[bx+SG_OFFSET]	;@033E4
	xchg	ax, di	;@033E8
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]	;@033E9
	mov	ah, 0	;@033ED
	adc	word ptr ds:[FIXUP_TARGET_HIGH], ax	;@033EF
	xchg	ax, di	;@033F3
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@033F4
	test	byte ptr es:[bx+SD_ACBP], 0E0h	;@033F8
	je	@@18	;@033FD
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@033FF
	mov	di, word ptr es:[bx+SG_LEADER]	;@03403
	or	byte ptr ds:[FIXUP_FLAGS], 10h	;@03407
	jmp	short @@21	;@0340C
@@18:	or	byte ptr ds:[FIXUP_FLAGS], 1	;@0340E
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh	;@03413
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03419
	mov	di, word ptr es:[bx]	;@0341D
	jmp	@@36	;@03420
@@19:	mov	bx, word ptr es:[bx]	;@03423
	push	bx	;@03426
	and	bx, 3	;@03427
	shl	bx, 1	;@0342A
	shl	bx, 1	;@0342C
	shl	bx, 1	;@0342E
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@03430
	pop	bx	;@03434
	mov	bx, word ptr es:[bx]	;@03435
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@03438
	mov	di, word ptr es:[bx+GE_FIRST_SEGMENT]	;@0343C
	jmp	short @@21	;@03440
@@20:	dec	bx	;@03442
	shl	bx, 1	;@03443
	shl	bx, 1	;@03445
	add	bx, word ptr ds:[MODULE_GROUP_BASE]	;@03447
	mov	es, word ptr ds:[MODULE_GROUPS_SEG]	;@0344B
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0344F
	je	@@19	;@03454
	mov	di, word ptr es:[bx]	;@03456
	mov	bx, word ptr es:[bx+GD_FIRST_SEGMENT]	;@03459
	push	di	;@0345D
	and	di, 3	;@0345E
	shl	di, 1	;@03461
	shl	di, 1	;@03463
	shl	di, 1	;@03465
	mov	es, word ptr [di+NAME_POOL_SEGMENTS]	;@03467
	pop	di	;@0346B
	mov	di, word ptr es:[di]	;@0346C
	mov	word ptr ds:[FRAME_GROUP_ENTRY], di	;@0346F
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03473
	mov	di, word ptr es:[bx]	;@03477
	cmp	di, word ptr ds:[FRAME_GROUP_ENTRY]	;@0347A
	jne	@@24	;@0347E
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@03480
	mov	di, word ptr es:[di+GE_FIRST_SEGMENT]	;@03484
@@21:	test	dh, 40h	;@03488
	je	@@22	;@0348B
	jmp	@@36	;@0348D
@@22:	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh	;@03490
	push	ax	;@03496
	mov	ax, 3FFh	;@03497
	and	ax, dx	;@0349A
	push	dx	;@0349C
	mov	dx, word ptr ds:[DATA_RECORD_OFFSET+2]	;@0349D
	add	ax, word ptr ds:[DATA_RECORD_OFFSET]	;@034A1
	adc	dx, 0	;@034A5
	add	ax, 2	;@034A8
	adc	dx, 0	;@034AB
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@034AE
	je	@@23	;@034B3
	add	ax, 2	;@034B5
	adc	dx, 0	;@034B8
@@23:	mov	word ptr ds:[FIXUP_LOCATION], ax	;@034BB
	mov	word ptr ds:[FIXUP_LOCATION+2], dx	;@034BE
	pop	dx	;@034C2
	pop	ax	;@034C3
	jmp	@@36	;@034C4
@@24:	mov	di, word ptr es:[bx+SG_LEADER]	;@034C7
	jmp	@@21	;@034CB
@@25:	jmp	UNDEFINED_SYMBOL	;@034CD
@@26:	sub	bx, 4000h	;@034D0
@@27:	dec	bx	;@034D4
	shl	bx, 1	;@034D5
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@034D7
	mov	es, word ptr ds:[EXTERN_TABLE_SEG]	;@034DB
	mov	bx, word ptr es:[bx]	;@034DF
	mov	word ptr ds:[FIXUP_TARGET_SYMBOL], bx	;@034E2
	push	bx	;@034E6
	and	bx, 3	;@034E7
	shl	bx, 1	;@034EA
	shl	bx, 1	;@034EC
	shl	bx, 1	;@034EE
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@034F0
	pop	bx	;@034F4
	push	word ptr es:[bx+SY_NAME]	;@034F5
	pop	word ptr ds:[FIXUP_TARGET_NAME]	;@034F9
	test	byte ptr es:[bx+SY_FLAGS], 10h	;@034FD
	jne	@@25	;@03502
	cmp	word ptr es:[bx], -1	;@03504
	je	@@25	;@03508
	add	cx, word ptr es:[bx+SY_OFFSET]	;@0350A
	mov	di, word ptr es:[bx+SY_OFFSET+2]	;@0350E
	adc	word ptr ds:[FIXUP_TARGET_HIGH], di	;@03512
	test	dh, 40h	;@03516
	je	@@28	;@03519
	mov	di, word ptr es:[bx+SY_STUB_OFFSET]	;@0351B
	cmp	di, -1	;@0351F
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], di	;@03522
	je	@@30	;@03526
	jmp	short @@31	;@03528
@@28:	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh	;@0352A
	push	ax	;@03530
	mov	ax, 3FFh	;@03531
	and	ax, dx	;@03534
	push	dx	;@03536
	mov	dx, word ptr ds:[DATA_RECORD_OFFSET+2]	;@03537
	add	ax, word ptr ds:[DATA_RECORD_OFFSET]	;@0353B
	adc	dx, 0	;@0353F
	add	ax, 2	;@03542
	adc	dx, 0	;@03545
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@03548
	je	@@29	;@0354D
	add	ax, 2	;@0354F
	adc	dx, 0	;@03552
@@29:	mov	word ptr ds:[FIXUP_LOCATION], ax	;@03555
	mov	word ptr ds:[FIXUP_LOCATION+2], dx	;@03558
	pop	dx	;@0355C
	pop	ax	;@0355D
@@30:	test	byte ptr es:[bx+SY_FLAGS], 20h	;@0355E
	jne	@@32	;@03563
	test	byte ptr es:[bx+SY_FLAGS], 2	;@03565
	jne	@@33	;@0356A
@@31:	mov	di, word ptr es:[bx]	;@0356C
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0356F
	mov	bx, word ptr es:[di]	;@03573
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@03576
	test	byte ptr es:[di+SD_ACBP], 0E0h	;@0357A
	je	@@35	;@0357F
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03581
	mov	di, word ptr es:[di+SG_LEADER]	;@03585
	jmp	short @@36	;@03589
@@32:	mov	cx, word ptr es:[bx+SY_MODULE]	;@0358B
	mov	bx, 0FFFDh	;@0358F
	jmp	DECODE_DONE	;@03592
@@33:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@03595
	je	@@34	;@0359A
	call	FIND_FP_FIXUP_NAME	;@0359C
@@34:	mov	bx, word ptr es:[bx]	;@0359F
@@35:	or	byte ptr ds:[FIXUP_FLAGS], 1	;@035A2
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh	;@035A7
	mov	di, bx	;@035AD
@@36:	mov	bx, bp	;@035AF
	cmp	al, 20h	;@035B1
	jbe	@@37	;@035B3
	jmp	@@50	;@035B5
@@37:	jne	@@38	;@035B8
	jmp	@@52	;@035BA
@@38:	or	al, al	;@035BD
	jne	@@44	;@035BF
	cmp	bx, 4000h	;@035C1
	jle	@@39	;@035C5
	jmp	@@51	;@035C7
@@39:	cmp	bx, word ptr ds:[MODULE_SEGMENT_COUNT]	;@035CA
	ja	@@42	;@035CE
	dec	bx	;@035D0
	xchg	ax, bx	;@035D1
	mov	ah, 0Ah	;@035D2
	mul	ah	;@035D4
	xchg	ax, bx	;@035D6
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@035D7
@@40:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@035DB
	test	byte ptr es:[bx+SD_ACBP], 0E0h	;@035DF
	je	@@43	;@035E4
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@035E6
	mov	bx, word ptr es:[bx+SG_LEADER]	;@035EA
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@035EE
	jne	@@41	;@035F3
	jmp	@@59	;@035F5
@@41:	or	byte ptr ds:[FIXUP_FLAGS], 4	;@035F8
	mov	ax, word ptr es:[bx+SG_OFFSET]	;@035FD
	and	al, 0F0h	;@03601
	sub	cx, ax	;@03603
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]	;@03605
	mov	ah, 0	;@03609
	sbb	word ptr ds:[FIXUP_TARGET_HIGH], ax	;@0360B
	or	byte ptr ds:[FIXUP_FLAGS], 10h	;@0360F
	jmp	@@59	;@03614
@@42:	jmp	FIXUP_OVERFLOW	;@03617
@@43:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0361A
	mov	bx, word ptr es:[bx]	;@0361E
	jmp	@@53	;@03621
@@44:	dec	bx	;@03624
	jge	@@45	;@03625
	jmp	@@49	;@03627
@@45:	shl	bx, 1	;@0362A
	shl	bx, 1	;@0362C
	add	bx, word ptr ds:[MODULE_GROUP_BASE]	;@0362E
	mov	es, word ptr ds:[MODULE_GROUPS_SEG]	;@03632
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@03636
	je	@@48	;@0363B
	push	di	;@0363D
	mov	di, word ptr es:[bx]	;@0363E
	mov	bx, word ptr es:[bx+GD_FIRST_SEGMENT]	;@03641
	push	di	;@03645
	and	di, 3	;@03646
	shl	di, 1	;@03649
	shl	di, 1	;@0364B
	shl	di, 1	;@0364D
	mov	es, word ptr [di+NAME_POOL_SEGMENTS]	;@0364F
	pop	di	;@03653
	mov	di, word ptr es:[di]	;@03654
	mov	word ptr ds:[FRAME_GROUP_ENTRY], di	;@03657
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0365B
	mov	di, word ptr es:[bx]	;@0365F
	cmp	di, word ptr ds:[FRAME_GROUP_ENTRY]	;@03662
	jne	@@46	;@03666
	mov	bx, di	;@03668
	pop	di	;@0366A
	jmp	@@58	;@0366B
@@46:	pop	di	;@0366E
	test	byte ptr ds:[FIXUP_FLAGS], 1	;@0366F
	je	@@47	;@03674
	jmp	DECODE_OVERFLOW	;@03676
@@47:	mov	bx, word ptr es:[bx]	;@03679
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0367C
	mov	bx, word ptr es:[bx+GE_FIRST_SEGMENT]	;@03680
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03684
	mov	di, word ptr es:[di+SG_LEADER]	;@03688
	or	byte ptr ds:[FIXUP_FLAGS], 4	;@0368C
	jmp	@@59	;@03691
@@48:	mov	bx, word ptr es:[bx]	;@03694
	push	bx	;@03697
	and	bx, 3	;@03698
	shl	bx, 1	;@0369B
	shl	bx, 1	;@0369D
	shl	bx, 1	;@0369F
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@036A1
	pop	bx	;@036A5
	mov	bx, word ptr es:[bx]	;@036A6
	or	byte ptr ds:[FIXUP_FLAGS], 10h	;@036A9
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@036AE
	jmp	@@58	;@036B2
@@49:	inc	bx	;@036B5
	jmp	@@45	;@036B6
@@50:	cmp	al, 40h	;@036B9
	je	@@56	;@036BB
	jb	@@53	;@036BD
	jmp	short @@55	;@036BF
@@51:	sub	bx, 4000h	;@036C1
@@52:	dec	bx	;@036C5
	shl	bx, 1	;@036C6
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@036C8
	mov	es, word ptr ds:[EXTERN_TABLE_SEG]	;@036CC
	mov	bx, word ptr es:[bx]	;@036D0
	mov	word ptr ds:[FIXUP_TARGET_SYMBOL], bx	;@036D3
	push	bx	;@036D7
	and	bx, 3	;@036D8
	shl	bx, 1	;@036DB
	shl	bx, 1	;@036DD
	shl	bx, 1	;@036DF
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@036E1
	pop	bx	;@036E5
	push	word ptr es:[bx+SY_NAME]	;@036E6
	pop	word ptr ds:[FIXUP_TARGET_NAME]	;@036EA
	test	byte ptr es:[bx+SY_FLAGS], 10h	;@036EE
	jne	@@54	;@036F3
	test	byte ptr es:[bx+SY_FLAGS], 2	;@036F5
	mov	bx, word ptr es:[bx]	;@036FA
	jne	@@53	;@036FD
	jmp	short @@57	;@036FF
@@53:	or	byte ptr ds:[FIXUP_FLAGS], 2	;@03701
	jmp	short @@59	;@03706
@@54:	jmp	UNDEFINED_SYMBOL	;@03708
@@55:	mov	bx, di	;@0370B
	mov	al, byte ptr ds:[FIXUP_FLAGS]	;@0370D
	test	al, 1	;@03710
	jne	@@53	;@03712
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@03714
	je	@@59	;@03719
	test	al, 4	;@0371B
	je	@@59	;@0371D
	jmp	@@40	;@0371F
@@56:	test	byte ptr ds:[FIXUP_FLAGS], 1	;@03722
	jne	@@55	;@03727
	mov	bx, word ptr ds:[RECORD_DATA_SEGMENT]	;@03729
@@57:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0372D
	test	byte ptr es:[bx+SD_ACBP], 0E0h	;@03731
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03736
	mov	bx, word ptr es:[bx]	;@0373A
	je	@@53	;@0373D
@@58:	mov	di, word ptr es:[di]	;@0373F
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@03742
	mov	bx, word ptr es:[bx+GE_FIRST_SEGMENT]	;@03746
	test	byte ptr ds:[FIXUP_FLAGS], 1	;@0374A
	jne	@@59	;@0374F
	mov	di, word ptr es:[di+GE_FIRST_SEGMENT]	;@03751
@@59:	mov	al, byte ptr ds:[FIXUP_FLAGS]	;@03755
	test	al, 3	;@03758
	je	@@60	;@0375A
	jmp	DECODE_NO_FRAME	;@0375C
@@60:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0375F
	cmp	bx, di	;@03763
	je	@@61	;@03765
	jmp	DECODE_OTHER_FRAME	;@03767
@@61:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0376A
	je	DECODE_IN_FRAME	;@0376F
	sub	cx, word ptr ds:[FIXUP_LOCATION]	;@03771
	push	dx	;@03775
	mov	dx, word ptr ds:[FIXUP_TARGET_HIGH]	;@03776
	sbb	dx, word ptr ds:[FIXUP_LOCATION+2]	;@0377A
	mov	word ptr ds:[FIXUP_TARGET_HIGH], dx	;@0377E
	pop	dx	;@03782
	mov	al, 1Ch	;@03783
	and	al, dh	;@03785
	cmp	al, 0Ch	;@03787
	je	@@62	;@03789
	jmp	DECODE_DONE	;@0378B
@@62:	call	CHECK_FAR_CALL	;@0378E
	jmp	DECODE_DONE	;@03791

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
DECODE_IN_FRAME:	sub	cx, word ptr ds:[FIXUP_LOCATION]	;@03794
	push	dx	;@03798
	mov	dx, word ptr ds:[FIXUP_TARGET_HIGH]	;@03799
	sbb	dx, word ptr ds:[FIXUP_LOCATION+2]	;@0379D
	mov	word ptr ds:[FIXUP_TARGET_HIGH], dx	;@037A1
	pop	dx	;@037A5
	push	dx	;@037A6
	mov	dx, word ptr ds:[FIXUP_LOCATION]	;@037A7
	or	dx, word ptr ds:[FIXUP_LOCATION+2]	;@037AB
	pop	dx	;@037AF
	je	@@1	;@037B0
	push	di	;@037B2
	push	bx	;@037B3
	mov	di, word ptr es:[bx]	;@037B4
	mov	bx, word ptr ds:[RECORD_DATA_SEGMENT]	;@037B7
	mov	bx, word ptr es:[bx]	;@037BB
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@037BE
	mov	bx, word ptr es:[bx+GE_PARAGRAPH]	;@037C2
	mov	di, word ptr es:[di+GE_PARAGRAPH]	;@037C6
	sub	bx, di	;@037CA
	cmp	bx, 1000h	;@037CC
	pop	bx	;@037D0
	pop	di	;@037D1
	jb	@@1	;@037D2
	jmp	DECODE_OVERFLOW	;@037D4
@@1:	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@037D7
	je	@@2	;@037DC
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh	;@037DE
@@2:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@037E4
	mov	di, word ptr es:[bx+SD_CLASS]	;@037E8
	cmp	di, word ptr ds:[OVYDATA_NAME]	;@037EC
	je	@@3	;@037F0
	cmp	word ptr ds:[FIXUP_DEFAULT_OFFSET], -1	;@037F2
	je	DECODE_DONE	;@037F7
	mov	di, word ptr es:[bx+SD_CLASS]	;@037F9
	cmp	di, word ptr ds:[OVERLAY_CLASS_NAME]	;@037FD
	je	@@3	;@03801
	cmp	di, word ptr ds:[OVYDATA_NAME]	;@03803
	jne	DECODE_DONE	;@03807
@@3:	test	al, 4	;@03809
	je	@@4	;@0380B
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0380D
	test	word ptr es:[bx+SG_OFFSET], 0FFF0h	;@03811
	je	@@4	;@03817
	call	ADD_FRAME_BASE	;@03819
@@4:	call	FIXUP_BY_LOCATION	;@0381C

; DECODE_DONE: DI = the fixup's offset in the record buffer, carry clear.
DECODE_DONE:	mov	di, 3FFh	;@0381F
	and	di, dx	;@03822
	clc	;@03824
	ret	;@03825

; ADD_FRAME_BASE: (DECODE_IN_FRAME, overlay segment BX) segment BX starts past the first
; paragraph of its frame: when the frame (SG_FRAME) is not a data frame (GE_KIND 1 or more),
; add the paragraph part of the segment's offset (SG_OFFSET & FFF0h, SG_OFFSET_HI into
; FIXUP_TARGET_HIGH) to CX, clear FIXUP_FLAGS bit 2 and continue with the frame's first segment
; in BX; in a data frame (GE_KIND 0) drop the return address and report a fixup overflow
; (DECODE_OVERFLOW).
ADD_FRAME_BASE:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03826
	mov	di, word ptr es:[bx]	;@0382A
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0382D
	cmp	byte ptr es:[di+GE_KIND], 1	;@03831
	jb	@@1	;@03836
	and	byte ptr ds:[FIXUP_FLAGS], 0FBh	;@03838
	mov	di, word ptr es:[di+GE_FIRST_SEGMENT]	;@0383D
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03841
	mov	ax, word ptr es:[bx+SG_OFFSET]	;@03845
	and	al, 0F0h	;@03849
	add	cx, ax	;@0384B
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]	;@0384D
	mov	ah, 0	;@03851
	adc	word ptr ds:[FIXUP_TARGET_HIGH], ax	;@03853
	mov	bx, di	;@03857
	ret	;@03859
@@1:	pop	di	;@0385A

; DECODE_OVERFLOW: the fixup does not fit (FIXUP_OVERFLOW).
DECODE_OVERFLOW:	jmp	FIXUP_OVERFLOW	;@0385B

; DECODE_NO_FRAME: the target or the frame is absolute (FIXUP_FLAGS bit 0 target, bit 1
; frame): an absolute frame with a relocatable target is a fixup overflow (DECODE_OVERFLOW);
; otherwise the value in CX stands (DECODE_DONE). Clears BP.
DECODE_NO_FRAME:	sub	bp, bp	;@0385E
	and	al, 3	;@03860
	cmp	al, 2	;@03862
	je	DECODE_OVERFLOW	;@03864
	jmp	DECODE_DONE	;@03866

; DECODE_SAME_FRAME: target and frame are one segment: subtract the location (nothing refers
; to this entry).
DECODE_SAME_FRAME:	cmp	bx, di	;@03868
	jne	DECODE_OTHER_FRAME	;@0386A
	sub	cx, word ptr ds:[FIXUP_LOCATION]	;@0386C
	push	dx	;@03870
	mov	dx, word ptr ds:[FIXUP_TARGET_HIGH]	;@03871
	sbb	dx, word ptr ds:[FIXUP_LOCATION+2]	;@03875
	mov	word ptr ds:[FIXUP_TARGET_HIGH], dx	;@03879
	pop	dx	;@0387D
	jmp	DECODE_DONE	;@0387E

; DECODE_OTHER_FRAME: the target segment DI is not the frame segment BX: a fixup overflow for NE
; output or when the target is an overlay segment (SG_STUB_SEGMENT not FFFFh); in the same frame
; allowed when the target starts at or above the frame segment; in another frame the paragraph
; distance is added to CX, allowed when the frame starts at or below the target within 64K
; (ES is left at GROUP_TABLE_SEG). Allowed fixups go on at DECODE_IN_FRAME.
DECODE_OTHER_FRAME:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@03880
	jne	DECODE_OVERFLOW	;@03885
	cmp	word ptr es:[di+SG_STUB_SEGMENT], -1	;@03887
	jne	DECODE_OVERFLOW	;@0388C
	mov	ax, word ptr es:[bx]	;@0388E
	cmp	ax, word ptr es:[di]	;@03891
	jne	@@2	;@03894
	mov	ax, word ptr es:[di+SG_OFFSET]	;@03896
	sub	ax, word ptr es:[bx+SG_OFFSET]	;@0389A
	mov	al, byte ptr es:[di+SG_OFFSET_HI]	;@0389E
	sbb	al, byte ptr es:[bx+SG_OFFSET_HI]	;@038A2
	jb	@@1	;@038A6
	jmp	DECODE_IN_FRAME	;@038A8
@@1:	add	cx, word ptr es:[bx+SG_OFFSET]	;@038AB
	sub	cx, word ptr es:[di+SG_OFFSET]	;@038AF
	adc	cl, byte ptr es:[bx+SG_OFFSET_HI]	;@038B3
	sbb	cl, byte ptr es:[di+SG_OFFSET_HI]	;@038B7
	jmp	DECODE_OVERFLOW	;@038BB
@@2:	push	bx	;@038BD
	push	di	;@038BE
	mov	di, word ptr es:[di]	;@038BF
	mov	bx, word ptr es:[bx]	;@038C2
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@038C5
	mov	ax, word ptr es:[di+GE_PARAGRAPH]	;@038C9
	sub	ax, word ptr es:[bx+GE_PARAGRAPH]	;@038CD
	pop	di	;@038D1
	pop	bx	;@038D2
	test	ah, 0F0h	;@038D3
	jne	DECODE_OVERFLOW	;@038D6
	shl	ax, 1	;@038D8
	shl	ax, 1	;@038DA
	shl	ax, 1	;@038DC
	shl	ax, 1	;@038DE
	add	cx, ax	;@038E0
	jb	@@3	;@038E2
	jmp	DECODE_IN_FRAME	;@038E4
@@3:	jmp	DECODE_OVERFLOW	;@038E7

; FIXUP_OVERFLOW: report a fixup whose value does not fit ("Fixup overflow at ...").
FIXUP_OVERFLOW:	push	dx	;@038EA
	push	si	;@038EB
	push	di	;@038EC
	push	cx	;@038ED
	xor	dx, dx	;@038EE
	mov	ax, word ptr ds:[FIXUP_LOCAT_WORD]	;@038F0
	and	ax, 3FFh	;@038F3
	add	ax, word ptr ds:[DATA_RECORD_OFFSET]	;@038F6
	adc	dx, word ptr ds:[DATA_RECORD_OFFSET+2]	;@038FA
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]	;@038FE
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03902
	sub	ax, word ptr es:[si+SG_OFFSET]	;@03906
	sbb	dl, byte ptr es:[si+SG_OFFSET_HI]	;@0390A
	push	ax	;@0390E
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@0390F
	je	@@1	;@03914
	push	dx	;@03916
@@1:	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]	;@03917
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0391B
	mov	si, word ptr es:[si]	;@0391F
	mov	di, 0C8h	;@03922
	call	COPY_NAME	;@03925
	mov	ax, 0C8h	;@03928
	push	ds	;@0392B
	push	ax	;@0392C
	mov	ax, offset FIXUP_TARGET_FORMATS+3	;@0392D
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@03930
	je	@@2	;@03935
	mov	ax, offset FIXUP_TARGET_FORMATS+9	;@03937
@@2:	push	cs	;@0393A
	push	ax	;@0393B
	mov	ax, 28h	;@0393C
	push	ds	;@0393F
	push	ax	;@03940
	push	cs	;@03941
	call	FORMAT	;@03942
	mov	si, word ptr ds:[FIXUP_TARGET_NAME]	;@03945
	inc	si	;@03949
	je	@@3	;@0394A
	dec	si	;@0394C
	mov	di, 78h	;@0394D
	call	COPY_NAME	;@03950
	add	sp, 4	;@03953
	jmp	short @@6	;@03956
@@3:	pop	ax	;@03958
	mov	dx, word ptr ds:[FIXUP_TARGET_HIGH]	;@03959
	add	ax, word ptr ds:[FIXUP_LOCATION]	;@0395D
	adc	dx, word ptr ds:[FIXUP_LOCATION+2]	;@03961
	pop	si	;@03965
	push	ax	;@03966
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@03967
	je	@@4	;@0396C
	push	dx	;@0396E
@@4:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0396F
	mov	si, word ptr es:[si]	;@03973
	mov	di, 0C8h	;@03976
	call	COPY_NAME	;@03979
	mov	ax, 0C8h	;@0397C
	push	ds	;@0397F
	push	ax	;@03980
	mov	ax, offset FIXUP_TARGET_FORMATS+3	;@03981
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@03984
	je	@@5	;@03989
	mov	ax, offset FIXUP_TARGET_FORMATS+9	;@0398B
@@5:	push	cs	;@0398E
	push	ax	;@0398F
	push	ds	;@03990
	mov	ax, 78h	;@03991
	push	ax	;@03994
	push	cs	;@03995
	call	FORMAT	;@03996
@@6:	mov	ax, 78h	;@03999
	push	ds	;@0399C
	push	ax	;@0399D
	mov	ax, 28h	;@0399E
	push	ds	;@039A1
	push	ax	;@039A2
	mov	ax, 8	;@039A3
	push	ax	;@039A6
	mov	ax, M_FIXUP_OVERFLOW	;@039A7
	push	ax	;@039AA
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@039AB
	call	ERROR	;@039B1
	pop	si	;@039B4
	pop	dx	;@039B5
	jmp	short RETURN_CARRY	;@039B6

; UNDEFINED_SYMBOL: (DECODE_FIXUP) the fixup's target or frame external ES:BX is not defined:
; report "Undefined symbol" (demangled for a name starting with @) the first time only
; (SYF_UNDEF_REPORTED), and return with carry set.
UNDEFINED_SYMBOL:	test	byte ptr es:[bx+SY_FLAGS], 40h	;@039B8
	jne	RETURN_CARRY	;@039BD
	or	byte ptr es:[bx+SY_FLAGS], 40h	;@039BF
	mov	bx, word ptr ds:[FIXUP_TARGET_NAME]	;@039C4
	push	bx	;@039C8
	push	si	;@039C9
	mov	si, bx	;@039CA
	mov	di, 28h	;@039CC
	push	ds	;@039CF
	push	di	;@039D0
	push	si	;@039D1
	and	si, 3	;@039D2
	shl	si, 1	;@039D5
	shl	si, 1	;@039D7
	shl	si, 1	;@039D9
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]	;@039DB
	pop	si	;@039DF
	cmp	byte ptr es:[si+NM_TEXT], 40h	;@039E0
	je	@@1	;@039E5
	call	COPY_NAME	;@039E7
	jmp	short @@2	;@039EA
@@1:	call	DEMANGLE_NAME	;@039EC
@@2:	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@039EF
	mov	cx, 4	;@039F5
	push	cx	;@039F8
	mov	ax, M_UNDEFINED_SYMBOL	;@039F9
	push	ax	;@039FC
	call	ERROR	;@039FD
	pop	si	;@03A00
	pop	bx	;@03A01

; RETURN_CARRY: return with carry set: the error exit of FIXUP_OVERFLOW and UNDEFINED_SYMBOL
; (P2_FIXUPP then skips the fixup; P2_MODEND does not test it).
RETURN_CARRY:	stc	;@03A02
	ret	;@03A03

; COMPARE_DEBUG_KEYS: the sort comparison for debug entries: the words at ES:SI and ES:DI
; (segment 375h), equal keys ordered by address.
COMPARE_DEBUG_KEYS:	push	ax	;@03A04
	push	es	;@03A05
	mov	es, word ptr ds:[CORRELATION_PTR+2]	;@03A06
	mov	ax, word ptr es:[si]	;@03A0A
	cmp	ax, word ptr es:[di]	;@03A0D
	jne	@@1	;@03A10
	cmp	si, di	;@03A12
@@1:	pop	es	;@03A14
	pop	ax	;@03A15
	ret	;@03A16

; FINISH_MODULE_DEBUG: (MODEND_DEBUG, when DEBUG_INFO_WANTED) finish the module's debug
; information: flush the kept local symbols (SORT_DEBUG_ENTRIES); fill the module record at
; 2A0h with its first symbol and symbol count (from MODULE_FIRST_SYMBOL) and its correlation
; count, and write it; with class data write the 8-byte record at 2B0h (overload and class
; counts) and move MODULE_CLASS_BASE on; move MODULE_TYPE_BASE and DEBUG_TYPES_POS past the
; module's types; sort the line correlations by debug segment (COMPARE_DEBUG_KEYS), set each
; segment's DSG_CORREL_INDEX and DSG_CORREL_COUNT and write them; sort the COMENT EEh coverage
; records by segment (COMPARE_KEYS) and write their offsets (COVERAGE_OFFSETS_POS), with each
; segment's first offset number in the coverage segment table (COVERAGE_SEGMENTS_POS).
FINISH_MODULE_DEBUG:	push	bp	;@03A17
	call	SORT_DEBUG_ENTRIES	;@03A18
	mov	bx, 2A0h	;@03A1B
	mov	di, 4DAh	;@03A1E
	mov	cx, word ptr ds:[MODULE_FIRST_SYMBOL]	;@03A21
	mov	ax, word ptr [di+DH_SYMBOLS_COUNT]	;@03A25
	inc	ax	;@03A28
	jcxz	@@1	;@03A29
	sub	ax, cx	;@03A2B
	xchg	ax, cx	;@03A2D
	jmp	short @@2	;@03A2E
@@1:	xor	cx, cx	;@03A30
@@2:	mov	word ptr [bx+DM_SYMBOL_INDEX], ax	;@03A32
	mov	word ptr [bx+DM_SYMBOL_COUNT], cx	;@03A35
	mov	ax, word ptr ds:[DEBUG_MOD_SYMBOL_COUNT]	;@03A38
	and	ax, ax	;@03A3B
	jne	@@3	;@03A3D
	mov	word ptr ds:[DEBUG_MOD_SYMBOL_INDEX], ax	;@03A3F
@@3:	mov	si, word ptr ds:[CORRELATION_COUNT]	;@03A42
	mov	word ptr ds:[DEBUG_MOD_CORR_COUNT], si	;@03A46
	mov	si, 2A0h	;@03A4A
	mov	cx, 10h	;@03A4D
	mov	bp, 47Eh	;@03A50
	mov	bx, 30Dh	;@03A53
	call	WRITE_AT	;@03A56
	cmp	word ptr ds:[DEBUG_CLASSES_COPY], 0	;@03A59
	je	@@4	;@03A5E
	mov	si, 2B0h	;@03A60
	mov	ax, word ptr ds:[MODULE_OVERLOAD_COUNT]	;@03A63
	mov	word ptr [si+DMX_OVERLOAD_COUNT], ax	;@03A66
	mov	ax, word ptr ds:[MODULE_CLASS_COUNT]	;@03A69
	mov	word ptr [si+DMX_CLASS_COUNT], ax	;@03A6C
	add	word ptr ds:[MODULE_CLASS_BASE], ax	;@03A6F
	mov	cx, 8	;@03A73
	mov	bp, 47Eh	;@03A76
	mov	bx, 345h	;@03A79
	call	WRITE_AT	;@03A7C
@@4:	mov	ax, word ptr ds:[DEBUG_TYPES_COUNT]	;@03A7F
	sub	ax, 17h	;@03A82
	mov	bx, word ptr ds:[MODULE_TYPE_BASE]	;@03A85
	mov	word ptr ds:[MODULE_TYPE_BASE], ax	;@03A89
	sub	ax, bx	;@03A8C
	xor	dx, dx	;@03A8E
	shl	ax, 1	;@03A90
	rcl	dx, 1	;@03A92
	shl	ax, 1	;@03A94
	rcl	dx, 1	;@03A96
	shl	ax, 1	;@03A98
	rcl	dx, 1	;@03A9A
	add	word ptr ds:[DEBUG_TYPES_POS], ax	;@03A9C
	adc	word ptr ds:[DEBUG_TYPES_POS_HIGH], dx	;@03AA0
	cmp	word ptr ds:[MODULE_DEBUG_SEGMENTS], 0	;@03AA4
	jne	@@5	;@03AA9
	jmp	@@12	;@03AAB
@@5:	cmp	word ptr ds:[CORRELATION_COUNT], 0	;@03AAE
	jne	@@6	;@03AB3
	jmp	@@12	;@03AB5
@@6:	mov	cx, word ptr ds:[CORRELATION_COUNT]	;@03AB8
	cmp	cx, 1	;@03ABC
	jbe	@@7	;@03ABF
	shl	cx, 1	;@03AC1
	mov	bp, offset COMPARE_DEBUG_KEYS	;@03AC3
	mov	es, word ptr ds:[CORRELATION_INDEX_PTR+2]	;@03AC6
	call	SORT	;@03ACA
@@7:	mov	ax, word ptr ds:[DEBUG_CORRELATIONS_COUNT]	;@03ACD
	inc	ax	;@03AD0
	mov	cx, word ptr ds:[CORRELATION_COUNT]	;@03AD1
	add	word ptr ds:[DEBUG_CORRELATIONS_COUNT], cx	;@03AD5
	xor	si, si	;@03AD9
@@8:	mov	es, word ptr ds:[CORRELATION_INDEX_PTR+2]	;@03ADB
	mov	di, word ptr es:[si]	;@03ADF
	mov	es, word ptr ds:[CORRELATION_PTR+2]	;@03AE2
	mov	bx, word ptr es:[di]	;@03AE6
	mov	bp, bx	;@03AE9
	dec	bx	;@03AEB
	shl	bx, 1	;@03AEC
	shl	bx, 1	;@03AEE
	shl	bx, 1	;@03AF0
	shl	bx, 1	;@03AF2
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@03AF4
	mov	word ptr es:[bx+DSG_CORREL_INDEX], ax	;@03AF8
	mov	es, word ptr ds:[CORRELATION_PTR+2]	;@03AFC
	push	ds	;@03B00
	mov	ds, word ptr ds:[CORRELATION_INDEX_PTR+2]	;@03B01
	mov	dx, 1	;@03B05
	dec	cx	;@03B08
	je	@@10	;@03B09
@@9:	inc	si	;@03B0B
	inc	si	;@03B0C
	mov	di, word ptr [si]	;@03B0D
	cmp	bp, word ptr es:[di]	;@03B0F
	jne	@@10	;@03B12
	inc	dx	;@03B14
	loop	@@9	;@03B15
@@10:	pop	ds	;@03B17
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@03B18
	mov	word ptr es:[bx+DSG_CORREL_COUNT], dx	;@03B1C
	add	ax, dx	;@03B20
	inc	cx	;@03B22
	loop	@@8	;@03B23
	mov	cx, word ptr ds:[CORRELATION_COUNT]	;@03B25
	xor	bx, bx	;@03B29
@@11:	push	bx	;@03B2B
	push	cx	;@03B2C
	mov	es, word ptr ds:[CORRELATION_INDEX_PTR+2]	;@03B2D
	mov	si, word ptr es:[bx]	;@03B31
	mov	cx, 8	;@03B34
	mov	bx, 331h	;@03B37
	mov	bp, 375h	;@03B3A
	call	WRITE_AT	;@03B3D
	pop	cx	;@03B40
	pop	bx	;@03B41
	add	bx, 2	;@03B42
	loop	@@11	;@03B45
@@12:	mov	cx, word ptr ds:[MODULE_DEBUG_BLOCK_COUNT]	;@03B47
	jcxz	@@13	;@03B4B
	jmp	short @@14	;@03B4D
@@13:	jmp	@@18	;@03B4F
@@14:	xor	si, si	;@03B52
	xor	di, di	;@03B54
	push	cx	;@03B56
@@15:	mov	es, word ptr ds:[COVERAGE_INDEX_PTR+2]	;@03B57
	mov	word ptr es:[di], si	;@03B5B
	mov	es, word ptr ds:[COVERAGE_BUFFER_PTR+2]	;@03B5E
	mov	dx, word ptr es:[si+CV_COUNT]	;@03B62
	shl	dx, 1	;@03B66
	add	si, 4	;@03B68
	add	si, dx	;@03B6B
	inc	di	;@03B6D
	inc	di	;@03B6E
	loop	@@15	;@03B6F
	pop	cx	;@03B71
	push	cx	;@03B72
	mov	bp, offset COMPARE_KEYS	;@03B73
	shl	cx, 1	;@03B76
	mov	es, word ptr ds:[COVERAGE_INDEX_PTR+2]	;@03B78
	call	SORT	;@03B7C
	pop	cx	;@03B7F
	xor	di, di	;@03B80
	mov	dx, 0FFFFh	;@03B82
@@16:	push	cx	;@03B85
	mov	es, word ptr ds:[COVERAGE_INDEX_PTR+2]	;@03B86
	mov	si, word ptr es:[di]	;@03B8A
	mov	es, word ptr ds:[COVERAGE_BUFFER_PTR+2]	;@03B8D
	mov	bx, word ptr es:[si]	;@03B91
	cmp	bx, dx	;@03B94
	je	@@17	;@03B96
	push	si	;@03B98
	mov	dx, bx	;@03B99
	push	dx	;@03B9B
	call	FIND_DEBUG_SEGMENT	;@03B9C
	xor	dx, dx	;@03B9F
	mov	ax, si	;@03BA1
	mov	bx, 10h	;@03BA3
	div	bx	;@03BA6
	shl	ax, 1	;@03BA8
	mov	bx, 47Eh	;@03BAA
	mov	si, 3C4h	;@03BAD
	mov	dx, word ptr ds:[COVERAGE_SEGMENTS_POS+2]	;@03BB0
	add	ax, word ptr ds:[COVERAGE_SEGMENTS_POS]	;@03BB4
	mov	cx, 2	;@03BB8
	push	di	;@03BBB
	call	IMAGE_WRITE_FAR	;@03BBC
	pop	di	;@03BBF
	pop	dx	;@03BC0
	pop	si	;@03BC1
@@17:	push	dx	;@03BC2
	inc	si	;@03BC3
	inc	si	;@03BC4
	mov	es, word ptr ds:[COVERAGE_BUFFER_PTR+2]	;@03BC5
	mov	cx, word ptr es:[si]	;@03BC9
	add	word ptr ds:[COVERAGE_OFFSET_INDEX], cx	;@03BCC
	shl	cx, 1	;@03BD0
	inc	si	;@03BD2
	inc	si	;@03BD3
	mov	bx, 3B4h	;@03BD4
	mov	dx, word ptr ds:[COVERAGE_OFFSETS_POS+2]	;@03BD7
	mov	ax, word ptr ds:[COVERAGE_OFFSETS_POS]	;@03BDB
	add	word ptr ds:[COVERAGE_OFFSETS_POS], cx	;@03BDE
	adc	word ptr ds:[COVERAGE_OFFSETS_POS+2], 0	;@03BE2
	push	di	;@03BE7
	call	IMAGE_WRITE_FAR	;@03BE8
	pop	di	;@03BEB
	pop	dx	;@03BEC
	pop	cx	;@03BED
	inc	di	;@03BEE
	inc	di	;@03BEF
	loop	@@16	;@03BF0
	mov	word ptr ds:[COVERAGE_BUFFER_PTR], 0	;@03BF2
@@18:	pop	bp	;@03BF8
	ret	;@03BF9

; P2_MODEND: pass 2, MODEND (8Ah): flush the held data; take the program start address from the
; first module whose MODEND gives one (type byte C1h while EXE_INITIAL_CS is FFFFh): error if it lies
; in an overlay, set EXE_INITIAL_IP/CS and START_IP/CS (NE: segment number; else frame paragraph);
; for COM output a nonzero segment, or an IP other than 100h with a .COM name, is fatal (COM_BAD_ENTRY).
; Then BAD_ENTRY_OFFSET, MODEND_DEBUG and MODEND_NEXT_MODULE follow.
P2_MODEND:	inc	byte ptr ds:[MODULE_NESTING]	;@03BFA
	call	P2_FLUSH_DATA	;@03BFE
	mov	al, byte ptr [si]	;@03C01
	cmp	al, 0C1h	;@03C03
	je	@@1	;@03C05
	jmp	MODEND_DEBUG	;@03C07
@@1:	cmp	word ptr ds:[EXE_INITIAL_CS], -1	;@03C0A
	je	@@2	;@03C0F
	jmp	MODEND_DEBUG	;@03C11
@@2:	inc	si	;@03C14
	mov	dx, 0CC00h	;@03C15
	call	DECODE_FIXUP	;@03C18
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@03C1B
	push	si	;@03C1F
	mov	si, bx	;@03C20
	call	SEGMENT_KIND	;@03C22
	pop	si	;@03C25
	cmp	al, 2	;@03C26
	jl	@@3	;@03C28
	xor	cx, cx	;@03C2A
	push	cx	;@03C2C
	mov	ax, M_ENTRY_IN_OVERLAY	;@03C2D
	push	ax	;@03C30
	call	ERROR	;@03C31
@@3:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03C34
	mov	ax, word ptr es:[bx+SG_OFFSET]	;@03C38
	mov	bx, word ptr es:[bx]	;@03C3C
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@03C3F
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@03C43
	je	@@4	;@03C48
	mov	bx, word ptr es:[bx+GE_NUMBER]	;@03C4A
	jmp	short @@5	;@03C4E
@@4:	mov	bx, word ptr es:[bx+GE_PARAGRAPH]	;@03C50
	test	byte ptr ds:[FIXUP_FLAGS], 4	;@03C54
	je	@@5	;@03C59
	push	cx	;@03C5B
	mov	cl, 4	;@03C5C
	shr	ax, cl	;@03C5E
	add	bx, ax	;@03C60
	pop	cx	;@03C62
@@5:	mov	word ptr ds:[EXE_INITIAL_IP], cx	;@03C63
	mov	word ptr ds:[EXE_INITIAL_CS], bx	;@03C67
	mov	word ptr ds:[START_IP], cx	;@03C6B
	mov	word ptr ds:[START_CS], bx	;@03C6F
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@03C73
	jne	BAD_ENTRY_OFFSET	;@03C78
	and	bx, bx	;@03C7A
	jne	COM_BAD_ENTRY	;@03C7C
	cmp	cx, 100h	;@03C7E
	je	BAD_ENTRY_OFFSET	;@03C82
	call	IS_COM_OUTPUT	;@03C84
	jne	BAD_ENTRY_OFFSET	;@03C87

; COM_BAD_ENTRY: a COM file's entry point must be 100h in the first segment.
COM_BAD_ENTRY:	xor	ax, ax	;@03C89
	push	ax	;@03C8B
	mov	ax, M_COM_BAD_ENTRY	;@03C8C
	push	ax	;@03C8F
	call	FATAL	;@03C90

; BAD_ENTRY_OFFSET: (P2_MODEND, after a start address is taken) error "Invalid entry point offset"
; when the start address's offset in its frame does not fit 16 bits (FIXUP_TARGET_HIGH nonzero);
; sets LINK_ERROR_FLAGS value 1 (bad start address) and goes on.
BAD_ENTRY_OFFSET:	cmp	word ptr ds:[FIXUP_TARGET_HIGH], 0	;@03C93
	je	MODEND_DEBUG	;@03C98
	xor	ax, ax	;@03C9A
	push	ax	;@03C9C
	mov	ax, M_BAD_ENTRY_OFFSET	;@03C9D
	push	ax	;@03CA0
	call	ERROR	;@03CA1
	or	byte ptr ds:[LINK_ERROR_FLAGS], 1	;@03CA4

; MODEND_DEBUG: (pass 2, MODEND) finish the module's debug information when it has any (14h).
MODEND_DEBUG:	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@03CA9
	je	MODEND_NEXT_MODULE	;@03CAE
	call	FINISH_MODULE_DEBUG	;@03CB0

; MODEND_NEXT_MODULE: (pass 2, end of a module: after MODEND, or from P2_THEADR's skip of an
; unlinked module) where reading goes next: returns for a module not from a library
; (MODULE_ORIGIN 0); for a library module skips the zero padding after the MODEND and reads on
; (NEXT_RECORD), or, with MODULE_ORIGIN 2 and the module not linked (MD_LINK_ORDER below 2),
; seeks to the next linked module (SEEK_NEXT_LINKED_MODULE) (formerly MODEND_START).
MODEND_NEXT_MODULE:	cmp	byte ptr ds:[MODULE_ORIGIN], 1	;@03CB3
	jb	@@4	;@03CB8
	je	@@1	;@03CBA
	mov	di, word ptr ds:[CURRENT_MODULE]	;@03CBC
	push	di	;@03CC0
	and	di, 3	;@03CC1
	shl	di, 1	;@03CC4
	shl	di, 1	;@03CC6
	shl	di, 1	;@03CC8
	mov	es, word ptr [di+MODULE_POOL_SEGMENTS]	;@03CCA
	pop	di	;@03CCE
	cmp	word ptr es:[di+MD_LINK_ORDER], 2	;@03CCF
	jae	@@1	;@03CD4
	mov	di, word ptr ds:[PASS2_MODULE]	;@03CD6
	jmp	SEEK_NEXT_LINKED_MODULE	;@03CDA
@@1:	mov	si, word ptr ds:[RECORD_END]	;@03CDD
	inc	si	;@03CE1
	push	ds	;@03CE2
	pop	es	;@03CE3
@@2:	mov	cx, word ptr ds:[INPUT_BUFFER_END]	;@03CE4
	sub	cx, si	;@03CE8
	cmp	cx, 2	;@03CEA
	jae	@@3	;@03CED
	call	REFILL_INPUT	;@03CEF
	jmp	@@2	;@03CF2
@@3:	sub	ax, ax	;@03CF4
	mov	di, si	;@03CF6
	shr	cx, 1	;@03CF8
	repe scasw	;@03CFA
	mov	si, di	;@03CFC
	je	@@2	;@03CFE
	dec	si	;@03D00
	dec	si	;@03D01
	cmp	byte ptr [si], 1	;@03D02
	adc	si, ax	;@03D05
	jmp	NEXT_RECORD	;@03D07
@@4:	ret	;@03D0A

; WRITE_LINE_NUMBERS: the line numbers of a LINNUM record (4 bytes each), written to the debug
; information; writes a source file entry first (named after the module) when
; CURRENT_SOURCE_FILE (39Bh) is FFFFh.
WRITE_LINE_NUMBERS:	push	si	;@03D0B
	cmp	word ptr ds:[CURRENT_SOURCE_FILE], -1	;@03D0C
	jne	@@1	;@03D11
	push	ax	;@03D13
	push	cx	;@03D14
	push	dx	;@03D15
	push	si	;@03D16
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh	;@03D17
	mov	ax, word ptr ds:[MODULE_NAME_ENTRY]	;@03D1D
	call	WRITE_SOURCE_ENTRY	;@03D20
	pop	si	;@03D23
	pop	dx	;@03D24
	pop	cx	;@03D25
	pop	ax	;@03D26
@@1:	push	bx	;@03D27
	mov	bx, word ptr ds:[RECORD_END]	;@03D28
	sub	bx, si	;@03D2C
	shr	bx, 1	;@03D2E
	shr	bx, 1	;@03D30
	or	dx, dx	;@03D32
	je	@@2	;@03D34
	add	sp, 2	;@03D36
	cmp	dx, word ptr ds:[LAST_LINNUM_SEGMENT]	;@03D39
	jne	@@3	;@03D3D
	mov	si, word ptr ds:[CORRELATION_FILL]	;@03D3F
	sub	si, 8	;@03D43
	mov	es, word ptr ds:[CORRELATION_PTR+2]	;@03D46
	jmp	short @@5	;@03D4A
@@2:	pop	dx	;@03D4C
	push	ax	;@03D4D
	push	bx	;@03D4E
	push	cx	;@03D4F
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], 0FFFFh	;@03D50
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh	;@03D56
	mov	bx, dx	;@03D5C
	jmp	short @@4	;@03D5E
@@3:	mov	word ptr ds:[LAST_LINNUM_SEGMENT], dx	;@03D60
	push	ax	;@03D64
	push	bx	;@03D65
	push	cx	;@03D66
	mov	bx, dx	;@03D67
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], bx	;@03D69
	dec	bx	;@03D6D
	xchg	ax, bx	;@03D6E
	mov	ah, 0Ah	;@03D6F
	mul	ah	;@03D71
	xchg	ax, bx	;@03D73
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@03D74
@@4:	call	FIND_DEBUG_SEGMENT	;@03D78
	mov	si, word ptr ds:[CORRELATION_FILL]	;@03D7B
	add	word ptr ds:[CORRELATION_FILL], 8	;@03D7F
	mov	es, word ptr ds:[CORRELATION_PTR+2]	;@03D84
	mov	word ptr es:[si], ax	;@03D88
	mov	ax, word ptr ds:[CURRENT_SOURCE_FILE]	;@03D8B
	mov	word ptr es:[si+CR_SOURCE], ax	;@03D8E
	mov	ax, word ptr ds:[DEBUG_LINES_COUNT]	;@03D92
	inc	ax	;@03D95
	mov	word ptr es:[si+CR_LINE_INDEX], ax	;@03D96
	mov	word ptr es:[si+CR_LINE_COUNT], 0	;@03D9A
	push	es	;@03DA0
	mov	es, word ptr ds:[CORRELATION_INDEX_PTR+2]	;@03DA1
	mov	di, word ptr ds:[CORRELATION_INDEX_FILL]	;@03DA5
	mov	ax, si	;@03DA9
	stosw	;@03DAB
	mov	word ptr ds:[CORRELATION_INDEX_FILL], di	;@03DAC
	pop	es	;@03DB0
	pop	cx	;@03DB1
	pop	bx	;@03DB2
	pop	ax	;@03DB3
	inc	word ptr ds:[CORRELATION_COUNT]	;@03DB4
@@5:	add	word ptr es:[si+CR_LINE_COUNT], bx	;@03DB8
	add	word ptr ds:[DEBUG_LINES_COUNT], bx	;@03DBC
	xchg	cx, bx	;@03DC0
	pop	si	;@03DC2
	mov	dx, si	;@03DC3
	inc	si	;@03DC5
	inc	si	;@03DC6
	push	cx	;@03DC7
@@6:	add	word ptr [si], bx	;@03DC8
	add	si, 4	;@03DCA
	loop	@@6	;@03DCD
	mov	si, dx	;@03DCF
	pop	cx	;@03DD1
	shl	cx, 1	;@03DD2
	shl	cx, 1	;@03DD4
	mov	bp, 47Eh	;@03DD6
	mov	bx, 315h	;@03DD9
	call	WRITE_AT	;@03DDC
	mov	si, word ptr ds:[RECORD_END]	;@03DDF
	ret	;@03DE3

; P2_LINNUM: pass 2, LINNUM (94h): the line numbers go to the debug information (WRITE_LINE_NUMBERS,
; when KEEP_DEBUG_RECORDS and the file's FILE_NO_DEBUG is 0) and to the map (/l, MAP_LINE_NUMBERS).
; A segment index above 4000h names a virtual segment external; its lines are used only when that
; symbol was defined from this module.
P2_LINNUM:	cmp	byte ptr ds:[FILE_NO_DEBUG], 0	;@03DE4
	jne	@@1	;@03DE9
	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;@03DEB
	jne	@@2	;@03DF0
@@1:	cmp	byte ptr ds:[MAP_LINE_NUMBERS], 1	;@03DF2
	je	@@2	;@03DF7
	jmp	SKIP_RECORD	;@03DF9
@@2:	cmp	byte ptr [si], 80h	;@03DFC
	sbb	si, -2	;@03DFF
	sub	bx, bx	;@03E02
	add	bl, byte ptr [si]	;@03E04
	jge	@@3	;@03E06
	inc	si	;@03E08
	sub	bl, 80h	;@03E09
	mov	bh, bl	;@03E0C
	mov	bl, byte ptr [si]	;@03E0E
@@3:	inc	si	;@03E10
	cmp	bx, 4000h	;@03E11
	jle	@@4	;@03E15
	jmp	@@17	;@03E17
@@4:	mov	dx, bx	;@03E1A
	dec	bx	;@03E1C
	xchg	ax, bx	;@03E1D
	mov	ah, 0Ah	;@03E1E
	mul	ah	;@03E20
	xchg	ax, bx	;@03E22
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@03E23
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03E27
	mov	cx, word ptr es:[bx+SG_OFFSET]	;@03E2B
	mov	di, word ptr es:[bx]	;@03E2F
@@5:	xor	bp, bp	;@03E32
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@03E34
	je	@@6	;@03E39
	xchg	ax, bp	;@03E3B
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]	;@03E3C
	mov	ah, 0	;@03E40
	xchg	ax, bp	;@03E42
@@6:	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@03E43
	mov	ax, word ptr es:[di+GE_PARAGRAPH]	;@03E47
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@03E4B
	je	@@7	;@03E50
	mov	ax, word ptr es:[di+GE_NUMBER]	;@03E52
@@7:	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;@03E56
	je	@@9	;@03E5B
	cmp	byte ptr ds:[FILE_NO_DEBUG], 0	;@03E5D
	jne	@@8	;@03E62
	push	ax	;@03E64
	push	bx	;@03E65
	push	si	;@03E66
	push	bp	;@03E67
	call	WRITE_LINE_NUMBERS	;@03E68
	pop	bp	;@03E6B
	pop	si	;@03E6C
	pop	bx	;@03E6D
	pop	ax	;@03E6E
	xor	cx, cx	;@03E6F
@@8:	cmp	byte ptr ds:[MAP_LINE_NUMBERS], 1	;@03E71
	je	@@9	;@03E76
	jmp	SKIP_RECORD	;@03E78
@@9:	mov	dx, ax	;@03E7B
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@03E7D
	cmp	bx, word ptr ds:[MAP_LINNUM_SEGMENT]	;@03E81
	mov	word ptr ds:[MAP_LINNUM_SEGMENT], bx	;@03E85
	je	@@10	;@03E89
	push	si	;@03E8B
	call	PUT_INLINE	;@03E8C
	db	11h, 'Line numbers for '	;@03E8F
	call	PUT_STRING_54BB	;@03EA1
	mov	al, 28h	;@03EA4
	call	PUT_CHAR	;@03EA6
	call	PUT_MODULE_NAME	;@03EA9
	call	PUT_INLINE	;@03EAC
	db	0Ah, ') segment '	;@03EAF
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@03EBA
	mov	si, word ptr es:[bx]	;@03EBE
	call	PUT_PLAIN_NAME	;@03EC1
	call	PUT_NEWLINE	;@03EC4
	call	PUT_NEWLINE	;@03EC7
	pop	si	;@03ECA
@@10:	xor	bx, bx	;@03ECB
	jmp	short @@14	;@03ECD
@@11:	cmp	bx, 4	;@03ECF
	jb	@@12	;@03ED2
	call	PUT_NEWLINE	;@03ED4
	xor	bx, bx	;@03ED7
@@12:	inc	bx	;@03ED9
	lodsw	;@03EDA
	push	cx	;@03EDB
	mov	cx, 5	;@03EDC
	call	PUT_DECIMAL_PADDED	;@03EDF
	pop	cx	;@03EE2
	mov	al, 20h	;@03EE3
	call	PUT_CHAR	;@03EE5
	mov	ax, dx	;@03EE8
	call	PUT_HEX_WORD	;@03EEA
	mov	al, 3Ah	;@03EED
	call	PUT_CHAR	;@03EEF
	lodsw	;@03EF2
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@03EF3
	jne	@@15	;@03EF8
	add	ax, cx	;@03EFA
@@13:	call	PUT_HEX_WORD	;@03EFC
@@14:	cmp	si, word ptr ds:[RECORD_END]	;@03EFF
	jb	@@11	;@03F03
	call	PUT_NEWLINE	;@03F05
	mov	word ptr ds:[OUTPUT_POINTER], di	;@03F08
	jmp	SKIP_RECORD	;@03F0C
@@15:	push	dx	;@03F0F
	xor	dx, dx	;@03F10
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@03F12
	je	@@16	;@03F17
	mov	dx, word ptr [si]	;@03F19
	inc	si	;@03F1B
	inc	si	;@03F1C
@@16:	add	ax, cx	;@03F1D
	adc	dx, bp	;@03F1F
	push	ax	;@03F21
	mov	ax, dx	;@03F22
	call	PUT_HEX_WORD	;@03F24
	pop	ax	;@03F27
	pop	dx	;@03F28
	jmp	@@13	;@03F29
@@17:	sub	bx, 4001h	;@03F2B
	shl	bx, 1	;@03F2F
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@03F31
	mov	es, word ptr ds:[EXTERN_TABLE_SEG]	;@03F35
	mov	bx, word ptr es:[bx]	;@03F39
	push	bx	;@03F3C
	and	bx, 3	;@03F3D
	shl	bx, 1	;@03F40
	shl	bx, 1	;@03F42
	shl	bx, 1	;@03F44
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@03F46
	pop	bx	;@03F4A
	mov	ax, word ptr es:[bx+SY_MODULE]	;@03F4B
	cmp	ax, word ptr ds:[PASS2_MODULE]	;@03F4F
	jne	@@18	;@03F53
	mov	cx, word ptr es:[bx+SY_OFFSET]	;@03F55
	mov	bx, word ptr es:[bx]	;@03F59
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03F5C
	mov	di, word ptr es:[bx]	;@03F60
	xor	dx, dx	;@03F63
	jmp	@@5	;@03F65
@@18:	jmp	SKIP_RECORD	;@03F68

; LIDATA_RELOCATIONS: (P2_FIXUPP, relocation in a held LIDATA) record the relocation of the fixup
; at DI (offset in the LIDATA data) once for every repeated copy: walks the iterated blocks in
; RECORD_DATA_BUFFER, BX counting the offset in the expanded data, and for each copy of the leaf
; block that holds DI calls [RELOCATION_HANDLER] with DI = the fixup's offset in the expanded data
; for that copy. The data itself was already patched by P2_FIXUPP. (Slip: for a 32-bit LIDATA the
; block count is reread from the repeat count's high word, @03F89-@03F95.) (formerly APPLY_FIXUPS).
LIDATA_RELOCATIONS:	push	si	;@03F6B
	mov	si, 0A50h	;@03F6C
	add	di, si	;@03F6F
	sub	bx, bx	;@03F71
	mov	ax, word ptr ds:[DATA_RECORD_LENGTH]	;@03F73
	add	ax, 0A50h	;@03F76
@@1:	push	ax	;@03F79
	call	@@2	;@03F7A
	pop	ax	;@03F7D
	cmp	si, ax	;@03F7E
	jb	@@1	;@03F80
	pop	si	;@03F82
	ret	;@03F83
@@2:	push	bp	;@03F84
	push	cx	;@03F85
	lodsw	;@03F86
	mov	cx, ax	;@03F87
	mov	bp, si	;@03F89
	cmp	word ptr ds:[DATA_RECORD_32BIT], 0	;@03F8B
	je	@@3	;@03F90
	lodsw	;@03F92
@@3:	mov	si, bp	;@03F93
	lodsw	;@03F95
	push	cx	;@03F96
	mov	cx, ax	;@03F97
	jcxz	@@5	;@03F99
@@4:	call	@@2	;@03F9B
	loop	@@4	;@03F9E
	jmp	short @@7	;@03FA0
@@5:	lodsb	;@03FA2
	sub	ah, ah	;@03FA3
	cmp	di, si	;@03FA5
	jb	@@6	;@03FA7
	mov	dx, si	;@03FA9
	add	dx, ax	;@03FAB
	cmp	di, dx	;@03FAD
	jae	@@6	;@03FAF
	push	di	;@03FB1
	sub	di, si	;@03FB2
	add	di, bx	;@03FB4
	call	word ptr ds:[RELOCATION_HANDLER]	;@03FB6
	pop	di	;@03FBA
@@6:	add	si, ax	;@03FBB
	add	bx, ax	;@03FBD
@@7:	pop	cx	;@03FBF
	loop	@@3	;@03FC0
	pop	cx	;@03FC2
	pop	bp	;@03FC3
	ret	;@03FC4

; OVERLAY_ENTRY_AT, OVERLAY_ENTRY: write a relocation entry (RELOC_ENTRY_SIZE bytes from
; [RELOC_ENTRY_BUFFER]: the 2-byte location at 660h for DOS overlays, the 8-byte NE record at
; 6F1h) into the current frame's relocation table after its data, at GE_SIZE + GE_RELOC_COUNT
; entries (+2 for the NE count word), counting it at +11h; OVERLAY_ENTRY_AT first keeps the
; place (DI plus 3E8h) in 660h.
OVERLAY_ENTRY_AT:	add	di, word ptr ds:[DATA_RECORD_OFFSET]	;@03FC5
	mov	word ptr ds:[OVERLAY_ENTRY_LOCATION], di	;@03FC9
	sub	di, word ptr ds:[DATA_RECORD_OFFSET]	;@03FCD
; OVERLAY_ENTRY: (see OVERLAY_ENTRY_AT above; also called by NE_FLOAT_OSFIXUP and NE_ADD_RELOCATION)
; write the entry already built in [RELOC_ENTRY_BUFFER] into the relocation table of
; RECORD_DATA_SEGMENT's frame and count it (GE_RELOC_COUNT); DI is kept, not used.
OVERLAY_ENTRY:	push	es	;@03FD1
	push	si	;@03FD2
	push	di	;@03FD3
	push	ax	;@03FD4
	push	bx	;@03FD5
	push	cx	;@03FD6
	push	dx	;@03FD7
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]	;@03FD8
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03FDC
	mov	si, word ptr es:[si]	;@03FE0
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@03FE3
	mov	ax, word ptr es:[si+GE_SIZE]	;@03FE7
	mov	dx, word ptr es:[si+GE_RELOC_COUNT]	;@03FEB
	inc	word ptr es:[si+GE_RELOC_COUNT]	;@03FEF
	call	ADD_SCALED	;@03FF3
	mov	bx, word ptr es:[si+GE_PARAGRAPH]	;@03FF6
	mov	cl, byte ptr es:[si+GE_PARAGRAPH_HI]	;@03FFA
	mov	ch, 0	;@03FFE
	add	bx, word ptr ds:[HEADER_PARAGRAPHS]	;@04000
	adc	cl, ch	;@04004
	shl	bx, 1	;@04006
	rcl	cx, 1	;@04008
	shl	bx, 1	;@0400A
	rcl	cx, 1	;@0400C
	shl	bx, 1	;@0400E
	rcl	cx, 1	;@04010
	shl	bx, 1	;@04012
	rcl	cx, 1	;@04014
	add	ax, bx	;@04016
	adc	dx, cx	;@04018
	mov	cx, word ptr ds:[RELOC_ENTRY_SIZE]	;@0401A
	mov	si, word ptr ds:[RELOC_ENTRY_BUFFER]	;@0401E
	call	IMAGE_WRITE	;@04022
	pop	dx	;@04025
	pop	cx	;@04026
	pop	bx	;@04027
	pop	ax	;@04028
	pop	di	;@04029
	pop	si	;@0402A
	pop	es	;@0402B
	ret	;@0402C

; ADD_RELOCATION: a segment fixup: an EXE relocation (impossible in a COM file).
ADD_RELOCATION:	test	byte ptr ds:[FIXUP_FLAGS], 1	;@0402D
	je	@@2	;@04032
	ret	;@04034
@@1:	xor	ax, ax	;@04035
	push	ax	;@04037
	mov	ax, M_COM_RELOCATIONS	;@04038
	push	ax	;@0403B
	call	FATAL	;@0403C
@@2:	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@0403F
	je	@@1	;@04044
	inc	word ptr ds:[EXE_RELOC_COUNT]	;@04046
	push	ax	;@0404A
	push	bx	;@0404B
	push	cx	;@0404C
	push	dx	;@0404D
	push	si	;@0404E
	push	di	;@0404F
	push	bp	;@04050
	cmp	word ptr ds:[DATA_RECORD_32BIT], 0	;@04051
	je	@@3	;@04056
	xor	bx, bx	;@04058
	add	di, word ptr ds:[DATA_RECORD_OFFSET]	;@0405A
	adc	bx, word ptr ds:[DATA_RECORD_OFFSET+2]	;@0405E
	je	@@4	;@04062
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@04064
	xor	ax, ax	;@0406A
	push	ax	;@0406C
	mov	ax, M_RELOC_OFFSET_OVERFLOW	;@0406D
	push	ax	;@04070
	call	FATAL	;@04071
@@3:	add	di, word ptr ds:[DATA_RECORD_OFFSET]	;@04074
@@4:	mov	word ptr ds:[RELOCATION_ITEM], di	;@04078
	mov	di, word ptr ds:[DATA_SEGMENT_FRAME]	;@0407C
	mov	word ptr ds:[RELOCATION_ITEM+2], di	;@04080
	mov	ax, word ptr ds:[RELOC_FILE_POS]	;@04084
	mov	dx, word ptr ds:[RELOC_FILE_POS+2]	;@04087
	mov	cx, 4	;@0408B
	add	word ptr ds:[RELOC_FILE_POS], cx	;@0408E
	adc	word ptr ds:[RELOC_FILE_POS+2], 0	;@04092
	mov	si, 498h	;@04097
	call	IMAGE_WRITE	;@0409A
	pop	bp	;@0409D
	pop	di	;@0409E
	pop	si	;@0409F
	pop	dx	;@040A0
	pop	cx	;@040A1
	pop	bx	;@040A2
	pop	ax	;@040A3
	ret	;@040A4

; P2_FIXUPP: pass 2, FIXUPP (9Ch): apply the fixups to the data just read.
P2_FIXUPP:	jmp	@@16	;@040A5
@@1:	jmp	SKIP_RECORD	;@040A8
@@2:	cbw	;@040AB
	mov	di, ax	;@040AC
	and	di, 3	;@040AE
	test	al, 40h	;@040B1
	jne	@@5	;@040B3
	shr	al, 1	;@040B5
	shr	al, 1	;@040B7
	and	al, 3	;@040B9
	mov	byte ptr [di+TARGET_THREAD_METHOD], al	;@040BB
	shl	di, 1	;@040BF
	cmp	al, 3	;@040C1
	je	@@4	;@040C3
	sub	bx, bx	;@040C5
	add	bl, byte ptr [si]	;@040C7
	jge	@@3	;@040C9
	inc	si	;@040CB
	sub	bl, 80h	;@040CC
	mov	bh, bl	;@040CF
	mov	bl, byte ptr [si]	;@040D1
@@3:	inc	si	;@040D3
	mov	word ptr [di+TARGET_THREAD_INDEX], bx	;@040D4
	jmp	@@16	;@040D8
@@4:	mov	bx, word ptr [si]	;@040DB
	add	si, 2	;@040DD
	mov	word ptr [di+TARGET_THREAD_INDEX], bx	;@040E0
	jmp	@@16	;@040E4
@@5:	shl	al, 1	;@040E7
	shl	al, 1	;@040E9
	and	al, 7	;@040EB
	mov	byte ptr [di+FRAME_THREAD_METHOD], al	;@040ED
	shl	di, 1	;@040F1
	cmp	al, 3	;@040F3
	je	@@7	;@040F5
	sub	bx, bx	;@040F7
	add	bl, byte ptr [si]	;@040F9
	jge	@@6	;@040FB
	inc	si	;@040FD
	sub	bl, 80h	;@040FE
	mov	bh, bl	;@04101
	mov	bl, byte ptr [si]	;@04103
@@6:	inc	si	;@04105
	mov	word ptr [di+FRAME_THREAD_INDEX], bx	;@04106
	jmp	short @@16	;@0410A
@@7:	mov	bx, word ptr [si]	;@0410C
	add	si, 2	;@0410E
	mov	word ptr [di+FRAME_THREAD_INDEX], bx	;@04111
	jmp	short @@16	;@04115
@@8:	cmp	bx, -3	;@04117
	je	@@10	;@0411A
	cmp	dh, 4	;@0411C
	je	@@14	;@0411F
	jb	@@13	;@04121
	cmp	dh, 10h	;@04123
	ja	@@9	;@04126
	je	@@12	;@04128
@@9:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0412A
	mov	bx, word ptr es:[bx]	;@0412E
@@10:	call	NE_ADD_RELOCATION	;@04131
	jmp	short @@16	;@04134
@@11:	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@04136
	mov	ax, word ptr ds:[FIXUP_TARGET_HIGH]	;@0413A
	adc	word ptr [di+RECORD_DATA_BUFFER+2], ax	;@0413D
	jmp	short @@16	;@04141
@@12:	mov	cl, ch	;@04143
@@13:	add	byte ptr [di+RECORD_DATA_BUFFER], cl	;@04145
	jmp	short @@16	;@04149
@@14:	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@0414B
	test	byte ptr ds:[FIXUP_FLAGS], 40h	;@0414F
	je	@@16	;@04154
	call	NE_FLOAT_OSFIXUP	;@04156
	jmp	short @@16	;@04159
@@15:	cmp	word ptr ds:[RECORD_IS_32BIT], 1	;@0415B
	je	@@11	;@04160
	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@04162
@@16:	cmp	si, word ptr ds:[RECORD_END]	;@04166
	jb	@@17	;@0416A
	jmp	@@1	;@0416C
@@17:	lodsb	;@0416F
	test	al, 80h	;@04170
	jne	@@18	;@04172
	jmp	@@2	;@04174
@@18:	cmp	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@04177
	jne	@@19	;@0417C
	jmp	@@1	;@0417E
@@19:	mov	dh, al	;@04181
	mov	dl, byte ptr [si]	;@04183
	inc	si	;@04185
	call	DECODE_FIXUP	;@04186
	jb	@@16	;@04189
	and	dh, 1Ch	;@0418B
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0418E
	jne	@@8	;@04193
	cmp	dh, 4	;@04195
	je	@@15	;@04198
	jb	@@13	;@0419A
	cmp	dh, 10h	;@0419C
	ja	@@22	;@0419F
	je	@@12	;@041A1
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@041A3
	cmp	dh, 8	;@041A7
	je	@@26	;@041AA
	cmp	word ptr ds:[RECORD_IS_32BIT], 1	;@041AC
	je	@@21	;@041B1
	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@041B3
	inc	di	;@041B7
	inc	di	;@041B8
@@20:	mov	word ptr ds:[BASE_FIXUP_SEGMENT], 0FFFFh	;@041B9
	or	byte ptr ds:[FIXUP_FLAGS], 8	;@041BF
	jmp	short @@27	;@041C4
@@21:	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@041C6
	push	ax	;@041CA
	mov	ax, word ptr ds:[FIXUP_TARGET_HIGH]	;@041CB
	add	word ptr [di+RECORD_DATA_BUFFER+2], ax	;@041CE
	pop	ax	;@041D2
	add	di, 4	;@041D3
	jmp	@@20	;@041D6
@@22:	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@041D8
	jne	@@24	;@041DD
	cmp	dh, 14h	;@041DF
	jne	@@23	;@041E2
	jmp	@@15	;@041E4
@@23:	jmp	@@16	;@041E7
@@24:	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@041EA
	push	ax	;@041EE
	mov	ax, word ptr ds:[FIXUP_TARGET_HIGH]	;@041EF
	add	word ptr [di+RECORD_DATA_BUFFER+2], ax	;@041F2
	pop	ax	;@041F6
	add	di, 4	;@041F7
	cmp	dh, 14h	;@041FA
	jne	@@25	;@041FD
	jmp	@@16	;@041FF
@@25:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@04202
	mov	word ptr ds:[BASE_FIXUP_SEGMENT], 0FFFFh	;@04206
	jmp	short @@27	;@0420C
@@26:	test	word ptr ds:[MODULE_COMENT_FLAGS], 1	;@0420E
	jne	@@27	;@04214
	mov	word ptr ds:[BASE_FIXUP_SEGMENT], bx	;@04216
@@27:	push	si	;@0421A
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]	;@0421B
	mov	dx, word ptr es:[si+SG_STUB_SEGMENT]	;@0421F
	test	byte ptr ds:[FIXUP_FLAGS], 1	;@04223
	jne	@@28	;@04228
	mov	cx, word ptr es:[bx+SG_OFFSET]	;@0422A
	mov	si, word ptr es:[bx]	;@0422E
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@04231
@@28:	cmp	dx, -1	;@04235
	je	@@32	;@04238
	mov	word ptr ds:[RELOCATION_HANDLER], offset OVERLAY_ENTRY_AT	;@0423A
	test	byte ptr ds:[FIXUP_FLAGS], 4	;@04240
	je	@@30	;@04245
@@29:	cmp	bx, word ptr es:[si+GE_FIRST_SEGMENT]	;@04247
	je	@@30	;@0424B
	add	si, 14h	;@0424D
	cmp	si, word ptr ds:[GROUP_TABLE_END]	;@04250
	jb	@@29	;@04254
	mov	ax, 1	;@04256
	call	INTERNAL_ERROR	;@04259
@@30:	mov	bx, word ptr es:[si+GE_NUMBER]	;@0425C
	dec	bx	;@04260
	shl	bx, 1	;@04261
	shl	bx, 1	;@04263
	shl	bx, 1	;@04265
	pop	si	;@04267
	cmp	dx, word ptr ds:[BASE_FIXUP_SEGMENT]	;@04268
	jne	@@31	;@0426C
	or	bl, 1	;@0426E
	jmp	short @@33	;@04271
@@31:	test	byte ptr ds:[FIXUP_FLAGS], 8	;@04273
	je	@@33	;@04278
	jmp	short @@33	;@0427A
@@32:	mov	word ptr ds:[RELOCATION_HANDLER], offset ADD_RELOCATION	;@0427C
	test	byte ptr ds:[FIXUP_FLAGS], 1	;@04282
	jne	@@35	;@04287
	cmp	byte ptr es:[si+GE_PARAGRAPH_HI], 0	;@04289
	jne	@@34	;@0428E
	mov	bx, word ptr es:[si+GE_PARAGRAPH]	;@04290
	pop	si	;@04294
	test	byte ptr ds:[FIXUP_FLAGS], 4	;@04295
	je	@@33	;@0429A
	xchg	ax, cx	;@0429C
	mov	cl, 4	;@0429D
	shr	ax, cl	;@0429F
	add	bx, ax	;@042A1
@@33:	add	word ptr [di+RECORD_DATA_BUFFER], bx	;@042A3
	cmp	byte ptr ds:[DATA_RECORD_KIND], 1	;@042A7
	je	@@36	;@042AC
	call	word ptr ds:[RELOCATION_HANDLER]	;@042AE
	jmp	@@16	;@042B2
@@34:	xor	ax, ax	;@042B5
	push	ax	;@042B7
	mov	ax, M_RELOC_OVER_1MEG	;@042B8
	push	ax	;@042BB
	call	FATAL	;@042BC
@@35:	pop	si	;@042BF
	jmp	@@33	;@042C0
@@36:	call	LIDATA_RELOCATIONS	;@042C2
	jmp	@@16	;@042C5

; START_DATA_RECORD: hold the LEDATA/LIDATA data for segment entry BX (in RECORD_DATA_SEGMENT): AX is
; the base offset (SG_OFFSET, or SY_OFFSET for a virtual segment); keeps the frame (DATA_SEGMENT_FRAME)
; and its high byte (DATA_SEGMENT_OVERLAY), reads the record's offset at SI (32 bit when RECORD_IS_32BIT)
; plus the base into DATA_RECORD_OFFSET, and copies the rest of the record to RECORD_DATA_BUFFER
; (DATA_RECORD_LENGTH bytes).
START_DATA_RECORD:	push	bp	;@042C8
	mov	bp, sp	;@042C9
	lea	sp, [bp-4]	;@042CB
	mov	word ptr [bp+SDR_BASE_LOW], ax	;@042CE
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]	;@042D1
	mov	ah, 0	;@042D5
	mov	word ptr [bp+SDR_BASE_HIGH], ax	;@042D7
	mov	word ptr ds:[RECORD_DATA_SEGMENT], bx	;@042DA
	mov	bx, word ptr es:[bx]	;@042DE
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@042E1
	mov	ax, word ptr es:[bx+GE_PARAGRAPH]	;@042E5
	mov	word ptr ds:[DATA_SEGMENT_FRAME], ax	;@042E9
	mov	dl, byte ptr es:[bx+GE_PARAGRAPH_HI]	;@042EC
	mov	byte ptr ds:[DATA_SEGMENT_OVERLAY], dl	;@042F0
	lodsw	;@042F4
	xor	dx, dx	;@042F5
	mov	cx, word ptr ds:[RECORD_IS_32BIT]	;@042F7
	mov	word ptr ds:[DATA_RECORD_32BIT], cx	;@042FB
	jcxz	@@1	;@042FF
	xchg	ax, dx	;@04301
	lodsw	;@04302
	xchg	ax, dx	;@04303
@@1:	add	ax, word ptr [bp+SDR_BASE_LOW]	;@04304
	adc	dx, word ptr [bp+SDR_BASE_HIGH]	;@04307
	mov	word ptr ds:[DATA_RECORD_OFFSET+2], dx	;@0430A
	mov	word ptr ds:[DATA_RECORD_OFFSET], ax	;@0430E
	mov	cx, word ptr ds:[RECORD_END]	;@04311
	sub	cx, si	;@04315
	mov	word ptr ds:[DATA_RECORD_LENGTH], cx	;@04317
	push	ds	;@0431B
	pop	es	;@0431C
	mov	di, 0A50h	;@0431D
	shr	cx, 1	;@04320
	rep movsw	;@04322
	rcl	cx, 1	;@04324
	rep movsb	;@04326
	mov	sp, bp	;@04328
	pop	bp	;@0432A
	ret	;@0432B

; P2_LEDATA: pass 2, LEDATA (A0h): data for the output.
P2_LEDATA:	call	P2_FLUSH_DATA	;@0432C
	mov	byte ptr ds:[DATA_RECORD_KIND], 0	;@0432F
	sub	bx, bx	;@04334
	add	bl, byte ptr [si]	;@04336
	jge	@@1	;@04338
	inc	si	;@0433A
	sub	bl, 80h	;@0433B
	mov	bh, bl	;@0433E
	mov	bl, byte ptr [si]	;@04340
@@1:	inc	si	;@04342
	cmp	bx, 4000h	;@04343
	jle	DATA_SEGMENT_INDEX	;@04347

; DATA_VIRDEF_SEGMENT: (P2_LEDATA, P2_LIDATA) segment index BX above 4000h: the data belongs to
; the external (index - 4000h) of the module's externals table, a virtual segment (VIRDEF); it is
; kept only when that symbol was defined from this module (SY_MODULE = PASS2_MODULE) and goes to
; the symbol's segment at its offset (START_DATA_RECORD); otherwise DATA_RECORD_KIND is set to FFh
; and the record dropped. Indexes up to 4000h go to DATA_SEGMENT_INDEX (formerly DATA_SCOPE_SEGMENT).
DATA_VIRDEF_SEGMENT:	sub	bx, 4001h	;@04349
	shl	bx, 1	;@0434D
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@0434F
	mov	es, word ptr ds:[EXTERN_TABLE_SEG]	;@04353
	mov	bx, word ptr es:[bx]	;@04357
	push	bx	;@0435A
	and	bx, 3	;@0435B
	shl	bx, 1	;@0435E
	shl	bx, 1	;@04360
	shl	bx, 1	;@04362
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@04364
	pop	bx	;@04368
	mov	ax, word ptr es:[bx+SY_MODULE]	;@04369
	cmp	ax, word ptr ds:[PASS2_MODULE]	;@0436D
	jne	@@2	;@04371
	mov	ax, word ptr es:[bx+SY_OFFSET]	;@04373
	mov	bx, word ptr es:[bx]	;@04377
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], bx	;@0437A
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0437E
	call	START_DATA_RECORD	;@04382
@@1:	jmp	SKIP_RECORD	;@04385
@@2:	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@04388
	jmp	@@1	;@0438D

; P2_LIDATA: pass 2, LIDATA (A2h): iterated data for the output.
P2_LIDATA:	call	P2_FLUSH_DATA	;@0438F
	mov	byte ptr ds:[DATA_RECORD_KIND], 1	;@04392
	sub	bx, bx	;@04397
	add	bl, byte ptr [si]	;@04399
	jge	@@1	;@0439B
	inc	si	;@0439D
	sub	bl, 80h	;@0439E
	mov	bh, bl	;@043A1
	mov	bl, byte ptr [si]	;@043A3
@@1:	inc	si	;@043A5
	cmp	bx, 4000h	;@043A6
	jle	DATA_SEGMENT_INDEX	;@043AA
	jmp	DATA_VIRDEF_SEGMENT	;@043AC
; DATA_SEGMENT_INDEX: (P2_LEDATA, P2_LIDATA) segment index BX: the data goes to its segment entry unless that is absolute, dropped or __GHOST__.
DATA_SEGMENT_INDEX:	dec	bx	;@043AE
	xchg	ax, bx	;@043AF
	mov	ah, 0Ah	;@043B0
	mul	ah	;@043B2
	xchg	ax, bx	;@043B4
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@043B5
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], bx	;@043B9
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@043BD
	test	byte ptr es:[bx+SD_ACBP], 0E0h	;@043C1
	je	@@2	;@043C6
	cmp	byte ptr es:[bx+SD_ACBP], 0FFh	;@043C8
	je	@@2	;@043CD
	mov	ax, word ptr es:[bx+SD_CLASS]	;@043CF
	cmp	ax, word ptr ds:[GHOST_NAME]	;@043D3
	je	@@2	;@043D7
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@043D9
	mov	ax, word ptr es:[bx+SG_OFFSET]	;@043DD
	call	START_DATA_RECORD	;@043E1
@@1:	jmp	SKIP_RECORD	;@043E4
@@2:	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@043E7
	jmp	@@1	;@043EC

; COMPARE_KEYS: the sort comparison for the table at segment 3B4h: carry when the word at SI is
; below the word at DI, equal keys ordered by address.
COMPARE_KEYS:	push	ax	;@043EE
	mov	es, word ptr ds:[COVERAGE_BUFFER_PTR+2]	;@043EF
	mov	ax, word ptr es:[si]	;@043F3
	cmp	ax, word ptr es:[di]	;@043F6
	je	@@3	;@043F9
	jb	@@2	;@043FB
	clc	;@043FD
@@1:	mov	es, word ptr ds:[COVERAGE_INDEX_PTR+2]	;@043FE
	pop	ax	;@04402
	ret	;@04403
@@2:	stc	;@04404
	jmp	@@1	;@04405
@@3:	cmp	si, di	;@04407
	jmp	@@1	;@04409
COVERAGE_KIND_TABLE	label	byte
	db	0C3h, 0, 0, 0, 0, 1, 5, 28h, 2, 6, 48h, 3, 7, 48h, 0, 0, 0, 0E0h	;@0440B
	db	5, 28h, 0E1h, 6, 48h, 0, 0, 0, 0, 0, 0
DEFAULT_SEGMENT_NAMES	dw	NAME_TEXT, NAME_DATA	;@04428
NAME_TEXT	db	'_TEXT'	;@0442C
NAME_DATA	db	'_DATA'	;@04431

; FIND_EXTENDED_DICTIONARY: (LIBRARY_HEADER, unless NO_EXT_DICTIONARY) find, read and take in the
; library's extended dictionary: it lies from the end of the dictionary (at CX:DX, block count at SI)
; to the end of the file; the dictionary and it are read together into buffer 282h, the 2BADh
; signature checked, READ_EXTENDED_DICTIONARY called and FL_FLAGS set to 1 (carry clear). Carry when
; there is none worth reading; after a failed seek or allocation it also seeks back to
; LIBRARY_SAVED_POS and sets NO_EXT_DICTIONARY, and after a failed read or a bad signature it first
; frees the buffer (RELEASE_BUFFER).
FIND_EXTENDED_DICTIONARY:	mov	word ptr ds:[DICTIONARY_POS], dx	;@04436
	mov	word ptr ds:[DICTIONARY_POS+2], cx	;@0443A
	lodsw	;@0443E
	cmp	ax, 80h	;@0443F
	jae	@@2	;@04442
	shl	ax, 1	;@04444
	xchg	al, ah	;@04446
	mov	word ptr ds:[DICTIONARY_SIZE], ax	;@04448
	mov	word ptr ds:[EXT_DICT_OFFSET], ax	;@0444B
	add	dx, ax	;@0444E
	adc	cx, 0	;@04450
	mov	ax, word ptr ds:[LIBRARY_FILE_SIZE]	;@04453
	mov	bx, word ptr ds:[LIBRARY_FILE_SIZE+2]	;@04456
	or	bx, bx	;@0445A
	jne	@@1	;@0445C
	cmp	ax, 4000h	;@0445E
	jb	@@2	;@04461
@@1:	sub	ax, dx	;@04463
	sbb	bx, cx	;@04465
	jne	@@2	;@04467
	and	ax, ax	;@04469
	je	@@2	;@0446B
	mov	word ptr ds:[EXT_DICT_SIZE], ax	;@0446D
	add	ax, word ptr ds:[DICTIONARY_SIZE]	;@04470
	mov	word ptr ds:[EXT_DICT_READ_SIZE], ax	;@04474
	jae	@@4	;@04477
@@2:	stc	;@04479
	ret	;@0447A
@@3:	mov	dx, word ptr ds:[LIBRARY_SAVED_POS]	;@0447B
	mov	cx, word ptr ds:[LIBRARY_SAVED_POS+2]	;@0447F
	mov	ax, 4200h	;@04483
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@04486
	call	DOS_CALL	;@0448A
	mov	byte ptr ds:[NO_EXT_DICTIONARY], 1	;@0448D
	jmp	@@2	;@04492
@@4:	mov	ax, word ptr ds:[INPUT_BUFFER_END]	;@04494
	sub	ax, 1250h	;@04497
	sub	dx, dx	;@0449A
	mov	word ptr ds:[LIBRARY_SAVED_POS], ax	;@0449C
	mov	word ptr ds:[LIBRARY_SAVED_POS+2], dx	;@0449F
	mov	ax, 4200h	;@044A3
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@044A6
	mov	dx, word ptr ds:[DICTIONARY_POS]	;@044AA
	mov	cx, word ptr ds:[DICTIONARY_POS+2]	;@044AE
	call	DOS_CALL	;@044B2
	jb	@@3	;@044B5
	push	ds	;@044B7
	mov	ax, 282h	;@044B8
	push	ax	;@044BB
	push	word ptr ds:[EXT_DICT_READ_SIZE]	;@044BC
	cmp	byte ptr ds:[EXT_DICT_ALLOCATED], 1	;@044C0
	je	@@5	;@044C5
	call	far ptr POOL_INIT	;@044C7
	jmp	short @@6	;@044CC
@@5:	call	far ptr RESIZE_POOL_BLOCK	;@044CE
@@6:	and	ax, ax	;@044D3
	jne	@@3	;@044D5
	mov	byte ptr ds:[EXT_DICT_ALLOCATED], 1	;@044D7
	push	ds	;@044DC
	mov	ah, 3Fh	;@044DD
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@044DF
	mov	cx, word ptr ds:[EXT_DICT_READ_SIZE]	;@044E3
	xor	dx, dx	;@044E7
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@044E9
	call	DOS_CALL	;@044ED
	pop	ds	;@044F0
	jb	@@7	;@044F1
	cmp	ax, word ptr ds:[EXT_DICT_READ_SIZE]	;@044F3
	jne	@@7	;@044F7
	les	bx, dword ptr ds:[EXT_DICT_OFFSET]	;@044F9
	cmp	word ptr es:[bx], 2BADh	;@044FD
	jne	@@7	;@04502
	call	READ_EXTENDED_DICTIONARY	;@04504
	jb	@@7	;@04507
	mov	di, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@04509
	mov	byte ptr [di+FL_FLAGS], 1	;@0450D
	ret	;@04511
@@7:	call	RELEASE_BUFFER	;@04512
	jmp	@@3	;@04515

; RELEASE_BUFFER: give back the buffer at 282h when this module allocated it (25Fh = 1).
RELEASE_BUFFER:	cmp	byte ptr ds:[EXT_DICT_ALLOCATED], 1	;@04518
	jne	@@1	;@0451D
	push	ds	;@0451F
	mov	ax, 282h	;@04520
	push	ax	;@04523
	xor	ax, ax	;@04524
	push	ax	;@04526
	call	far ptr RESIZE_POOL_BLOCK	;@04527
@@1:	ret	;@0452C

; READ_PACKED_NUMBER: read a number of one to three bytes at SI (a set top bit means more
; bytes follow).
READ_PACKED_NUMBER:	lodsb	;@0452D
	cbw	;@0452E
	and	al, al	;@0452F
	js	@@1	;@04531
	ret	;@04533
@@1:	push	bx	;@04534
	mov	bl, al	;@04535
	lodsb	;@04537
	mov	bh, al	;@04538
	shl	bl, 1	;@0453A
	shr	bx, 1	;@0453C
	and	al, al	;@0453E
	jns	@@2	;@04540
	lodsb	;@04542
	and	bh, 3Fh	;@04543
	ror	al, 1	;@04546
	ror	al, 1	;@04548
	or	bh, al	;@0454A
@@2:	mov	ax, bx	;@0454C
	pop	bx	;@0454E
	ret	;@0454F

; READ_EXTENDED_DICTIONARY: take in the extended dictionary just read (signed 2BADh): for each library
; module it lists, make the MODULE_ENTRY and declare the module's segments, groups, publics and
; externals (its pass 1 information), so that the library can be resolved without reading the
; modules. Always returns carry clear.
READ_EXTENDED_DICTIONARY:	push	ds	;@04550
	pop	es	;@04551
	mov	di, 52Ah	;@04552
	mov	cx, 38h	;@04555
	mov	al, 0	;@04558
	rep stosb	;@0455A
	lds	si, dword ptr ds:[EXT_DICT_OFFSET]	;@0455C
	push	word ptr [si+2]	;@04560
	add	si, 8	;@04563
	lodsw	;@04566
	mov	cx, ax	;@04567
	lodsw	;@04569
	mov	word ptr es:[XDICT_LNAME_TABLE], si	;@0456A
	mov	bx, si	;@0456F
	add	bx, ax	;@04571
	push	bx	;@04573
	jcxz	@@1	;@04574
	mov	ah, 80h	;@04576
	call	@@12	;@04578
@@1:	pop	si	;@0457B
	lodsw	;@0457C
	mov	cx, ax	;@0457D
	lodsw	;@0457F
	mov	word ptr es:[XDICT_EXTERN_TABLE], si	;@04580
	mov	bx, si	;@04585
	add	bx, ax	;@04587
	push	bx	;@04589
	jcxz	@@2	;@0458A
	mov	ah, 0	;@0458C
	call	@@12	;@0458E
@@2:	pop	si	;@04591
	pop	bp	;@04592
@@3:	push	bp	;@04593
	lodsw	;@04594
	mov	cl, 40h	;@04595
	call	@@14	;@04597
	mov	word ptr es:[XDICT_MODULE_NAME], ax	;@0459A
	mov	di, 52Ah	;@0459E
	mov	ax, bx	;@045A1
	stosw	;@045A3
	mov	ax, word ptr es:[SEGMENT_TABLE_END]	;@045A4
	stosw	;@045A8
	mov	ax, word ptr es:[EXTERN_TABLE_END]	;@045A9
	stosw	;@045AD
	mov	ax, word ptr es:[MODULE_GROUPS_END]	;@045AE
	stosw	;@045B2
	mov	ax, word ptr es:[DEBUG_SCOPE_TABLE_END]	;@045B3
	stosw	;@045B7
	mov	ax, 1	;@045B8
	stosw	;@045BB
	mov	ax, dx	;@045BC
	stosw	;@045BE
	lodsb	;@045BF
	cbw	;@045C0
	and	al, al	;@045C1
	jns	@@4	;@045C3
	sub	al, 80h	;@045C5
	mov	ah, al	;@045C7
	lodsb	;@045C9
@@4:	stosw	;@045CA
	xor	ax, ax	;@045CB
	stosb	;@045CD
	stosw	;@045CE
	dec	ax	;@045CF
	stosw	;@045D0
	inc	ax	;@045D1
	stosb	;@045D2
	stosw	;@045D3
	lodsw	;@045D4
	push	ax	;@045D5
	and	ax, 7	;@045D6
	je	@@5	;@045D9
	call	@@19	;@045DB
@@5:	pop	ax	;@045DE
	shr	al, 1	;@045DF
	shr	al, 1	;@045E1
	shr	al, 1	;@045E3
	push	ax	;@045E5
	and	ax, 3	;@045E6
	je	@@6	;@045E9
	call	@@26	;@045EB
@@6:	pop	ax	;@045EE
	mov	al, ah	;@045EF
	push	ax	;@045F1
	and	ax, 0Fh	;@045F2
	je	@@7	;@045F5
	call	@@40	;@045F7
@@7:	pop	ax	;@045FA
	shr	ax, 1	;@045FB
	shr	ax, 1	;@045FD
	shr	ax, 1	;@045FF
	shr	ax, 1	;@04601
	and	ax, 7	;@04603
	je	@@8	;@04606
	call	@@33	;@04608
@@8:	push	si	;@0460B
	push	es	;@0460C
	pop	ds	;@0460D
	push	bx	;@0460E
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]	;@0460F
	les	di, dword ptr [bx+PL_FREE]	;@04613
	add	di, 18h	;@04616
	cmp	di, word ptr [bx]	;@04619
	jbe	@@9	;@0461B
	call	POOL_ALLOC_CHAIN	;@0461D
	pop	bx	;@04620
	jae	@@10	;@04621
	call	TABLE_OVERFLOW	;@04623
@@9:	xchg	word ptr [bx+PL_FREE], di	;@04626
	pop	bx	;@04629
@@10:	mov	si, 52Ah	;@0462A
	mov	cx, 18h	;@0462D
	shr	cx, 1	;@04630
	rep movsw	;@04632
	rcl	cx, 1	;@04634
	rep movsb	;@04636
	push	ds	;@04638
	pop	es	;@04639
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@0463A
	pop	si	;@0463E
	pop	bp	;@0463F
	dec	bp	;@04640
	je	@@11	;@04641
	jmp	@@3	;@04643
@@11:	push	es	;@04646
	pop	ds	;@04647
	clc	;@04648
	ret	;@04649
@@12:	push	ds	;@0464A
	push	es	;@0464B
	pop	ds	;@0464C
	pop	es	;@0464D
	mov	di, si	;@0464E
	add	si, cx	;@04650
	add	si, cx	;@04652
@@13:	push	ax	;@04654
	push	cx	;@04655
	push	di	;@04656
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@04657
	call	HASH_NAME	;@0465B
	mov	es, word ptr ds:[EXT_DICT_BUFFER]	;@0465E
	pop	di	;@04662
	mov	ax, bx	;@04663
	stosw	;@04665
	pop	cx	;@04666
	pop	ax	;@04667
	loop	@@13	;@04668
	push	ds	;@0466A
	push	es	;@0466B
	pop	ds	;@0466C
	pop	es	;@0466D
	ret	;@0466E
@@14:	push	si	;@0466F
	push	ds	;@04670
	push	es	;@04671
	pop	ds	;@04672
	pop	es	;@04673
	mov	si, ax	;@04674
	push	si	;@04676
	mov	bl, byte ptr es:[si]	;@04677
	and	bx, 3Fh	;@0467A
	push	word ptr es:[bx+si+1]	;@0467D
	cmp	byte ptr es:[bx+si], 21h	;@04681
	jne	@@15	;@04685
	dec	byte ptr es:[si]	;@04687
@@15:	mov	ah, cl	;@0468A
	and	byte ptr es:[si], 3Fh	;@0468C
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@04690
	call	HASH_NAME	;@04694
	push	ds	;@04697
	pop	es	;@04698
	pop	dx	;@04699
	pop	ax	;@0469A
	pop	si	;@0469B
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@0469C
	ret	;@046A0
@@16:	lodsb	;@046A1
	cbw	;@046A2
	cmp	al, 0E0h	;@046A3
	jae	@@17	;@046A5
	dec	si	;@046A7
	lodsb	;@046A8
	cbw	;@046A9
	and	al, al	;@046AA
	jns	@@17	;@046AC
	sub	al, 80h	;@046AE
	mov	ah, al	;@046B0
	lodsb	;@046B2
@@17:	and	ax, ax	;@046B3
	js	@@18	;@046B5
	mov	bx, ax	;@046B7
	shl	bx, 1	;@046B9
	add	bx, word ptr es:[XDICT_LNAME_TABLE]	;@046BB
	mov	bx, word ptr [bx]	;@046C0
	ret	;@046C2
@@18:	push	si	;@046C3
	push	di	;@046C4
	mov	bl, al	;@046C5
	mov	si, word ptr es:[XDICT_MODULE_NAME]	;@046C7
	lodsb	;@046CC
	and	ax, 3Fh	;@046CD
	mov	cx, ax	;@046D0
	mov	di, 273h	;@046D2
	rep movsb	;@046D5
	and	bx, 7	;@046D7
	shl	bx, 1	;@046DA
	mov	si, word ptr cs:DEFAULT_SEGMENT_NAMES[bx]	;@046DC
	push	cs	;@046E1
	pop	ds	;@046E2
	mov	cx, 5	;@046E3
	rep movsb	;@046E6
	push	es	;@046E8
	pop	ds	;@046E9
	mov	si, 272h	;@046EA
	mov	ax, di	;@046ED
	sub	ax, si	;@046EF
	dec	ax	;@046F1
	mov	byte ptr [si], al	;@046F2
	mov	ah, 80h	;@046F4
	call	HASH_NAME_DS	;@046F6
	push	ds	;@046F9
	pop	es	;@046FA
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@046FB
	pop	di	;@046FF
	pop	si	;@04700
	ret	;@04701
@@19:	cmp	ax, 7	;@04702
	jb	@@20	;@04705
	lodsb	;@04707
	cbw	;@04708
	and	al, al	;@04709
	jns	@@20	;@0470B
	sub	al, 80h	;@0470D
	mov	ah, al	;@0470F
	lodsb	;@04711
@@20:	push	ax	;@04712
	mov	al, byte ptr [si]	;@04713
	and	al, 0E0h	;@04715
	cmp	al, 0C0h	;@04717
	jne	@@21	;@04719
	lodsb	;@0471B
	and	ax, 7	;@0471C
	mov	di, ax	;@0471F
	shl	ax, 1	;@04721
	add	di, ax	;@04723
	add	di, offset COVERAGE_KIND_TABLE+5	;@04725
	mov	al, byte ptr cs:[di+1]	;@04729
	cbw	;@0472D
	call	@@17	;@0472E
	push	bx	;@04731
	mov	al, byte ptr cs:[di]	;@04732
	cbw	;@04735
	call	@@17	;@04736
	push	bx	;@04739
	mov	al, byte ptr cs:[di+2]	;@0473A
	jmp	short @@22	;@0473E
@@21:	call	@@16	;@04740
	push	bx	;@04743
	call	@@16	;@04744
	push	bx	;@04747
	lodsb	;@04748
@@22:	push	ax	;@04749
	and	al, 0E0h	;@0474A
	jne	@@23	;@0474C
	lodsw	;@0474E
	push	ax	;@0474F
@@23:	call	READ_PACKED_NUMBER	;@04750
	push	ax	;@04753
	push	es	;@04754
	pop	ds	;@04755
	call	ALLOC_SEGMENT_ENTRY	;@04756
	mov	ax, word ptr ds:[MODULE_POOL_TOP]	;@04759
	mov	word ptr es:[di+SD_MODULE], ax	;@0475C
	pop	word ptr es:[di+SD_LENGTH]	;@04760
	pop	ax	;@04764
	mov	byte ptr es:[di+SD_ACBP], al	;@04765
	test	al, 0E0h	;@04769
	jne	@@24	;@0476B
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0476D
	pop	word ptr es:[di]	;@04771
@@24:	pop	bx	;@04774
	pop	dx	;@04775
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@04776
	call	STORE_NAME_PAIR	;@0477A
	push	ds	;@0477D
	pop	es	;@0477E
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@0477F
	pop	ax	;@04783
	dec	ax	;@04784
	je	@@25	;@04785
	jmp	@@20	;@04787
@@25:	ret	;@04789
@@26:	cmp	ax, 3	;@0478A
	jb	@@27	;@0478D
	lodsb	;@0478F
	cbw	;@04790
	and	al, al	;@04791
	jns	@@27	;@04793
	sub	al, 80h	;@04795
	mov	ah, al	;@04797
	lodsb	;@04799
@@27:	xchg	ax, cx	;@0479A
@@28:	push	cx	;@0479B
	lodsw	;@0479C
	mov	cx, ax	;@0479D
	and	ax, 0Fh	;@0479F
	mov	bx, cx	;@047A2
	mov	cl, 4	;@047A4
	shr	bx, cl	;@047A6
	shl	bx, 1	;@047A8
	add	bx, word ptr es:[XDICT_LNAME_TABLE]	;@047AA
	mov	dx, word ptr [bx]	;@047AF
	push	es	;@047B1
	pop	ds	;@047B2
	mov	di, 4	;@047B3
	push	di	;@047B6
	mov	di, 794h	;@047B7
	call	POOL_ALLOC	;@047BA
	jae	@@29	;@047BD
	call	TABLE_OVERFLOW	;@047BF
@@29:	mov	word ptr es:[di], dx	;@047C2
	mov	cx, 0FFFFh	;@047C5
	jmp	short @@32	;@047C8
@@30:	mov	es, word ptr ds:[EXT_DICT_BUFFER]	;@047CA
	sub	bx, bx	;@047CE
	add	bl, byte ptr es:[si]	;@047D0
	jge	@@31	;@047D3
	inc	si	;@047D5
	sub	bl, 80h	;@047D6
	mov	bh, bl	;@047D9
	mov	bl, byte ptr es:[si]	;@047DB
@@31:	inc	si	;@047DE
	call	GROUP_ADD_SEGMENT	;@047DF
@@32:	dec	ax	;@047E2
	jge	@@30	;@047E3
	mov	es, word ptr ds:[MODULE_GROUPS_SEG]	;@047E5
	mov	word ptr es:[di+GD_FIRST_SEGMENT], cx	;@047E9
	push	ds	;@047ED
	pop	es	;@047EE
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@047EF
	pop	cx	;@047F3
	loop	@@28	;@047F4
	ret	;@047F6
@@33:	cmp	ax, 7	;@047F7
	jb	@@34	;@047FA
	lodsb	;@047FC
	cbw	;@047FD
	and	al, al	;@047FE
	jns	@@34	;@04800
	sub	al, 80h	;@04802
	mov	ah, al	;@04804
	lodsb	;@04806
@@34:	mov	cx, ax	;@04807
@@35:	push	cx	;@04809
	sub	bx, bx	;@0480A
	add	bl, byte ptr [si]	;@0480C
	jge	@@36	;@0480E
	inc	si	;@04810
	sub	bl, 80h	;@04811
	mov	bh, bl	;@04814
	mov	bl, byte ptr [si]	;@04816
@@36:	inc	si	;@04818
	and	bx, bx	;@04819
	je	@@37	;@0481B
	dec	bx	;@0481D
	shl	bx, 1	;@0481E
	add	bx, word ptr es:[XDICT_EXTERN_TABLE]	;@04820
	mov	bx, word ptr [bx]	;@04825
	jmp	short @@39	;@04827
@@37:	lodsb	;@04829
	cbw	;@0482A
	and	al, al	;@0482B
	jns	@@38	;@0482D
	sub	al, 80h	;@0482F
	mov	ah, al	;@04831
	lodsb	;@04833
@@38:	mov	cl, 0	;@04834
	call	@@14	;@04836
@@39:	push	es	;@04839
	pop	ds	;@0483A
	push	bx	;@0483B
	and	bx, 3	;@0483C
	shl	bx, 1	;@0483F
	shl	bx, 1	;@04841
	shl	bx, 1	;@04843
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@04845
	pop	bx	;@04849
	mov	dl, 10h	;@0484A
	call	ADD_EXTERN	;@0484C
	push	ds	;@0484F
	pop	es	;@04850
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@04851
	pop	cx	;@04855
	loop	@@35	;@04856
	ret	;@04858
@@40:	cmp	ax, 0Fh	;@04859
	jb	@@41	;@0485C
	lodsb	;@0485E
	cbw	;@0485F
	and	al, al	;@04860
	jns	@@41	;@04862
	sub	al, 80h	;@04864
	mov	ah, al	;@04866
	lodsb	;@04868
@@41:	push	ax	;@04869
	lodsw	;@0486A
	mov	cl, 0	;@0486B
	call	@@14	;@0486D
	push	bx	;@04870
	cmp	byte ptr [si], 80h	;@04871
	sbb	si, -2	;@04874
	sub	bx, bx	;@04877
	add	bl, byte ptr [si]	;@04879
	jge	@@42	;@0487B
	inc	si	;@0487D
	sub	bl, 80h	;@0487E
	mov	bh, bl	;@04881
	mov	bl, byte ptr [si]	;@04883
@@42:	inc	si	;@04885
	mov	dl, 0	;@04886
	or	bx, bx	;@04888
	jne	@@43	;@0488A
	mov	dl, 2	;@0488C
	lodsw	;@0488E
@@43:	lodsw	;@0488F
	push	es	;@04890
	pop	ds	;@04891
	mov	byte ptr ds:[PUBLIC_FLAGS], dl	;@04892
	mov	word ptr ds:[PUBLIC_OFFSET], ax	;@04896
	mov	word ptr ds:[PUBLIC_OFFSET+2], 0	;@04899
	test	dl, 2	;@0489F
	jne	@@44	;@048A2
	dec	bx	;@048A4
	xchg	ax, bx	;@048A5
	mov	ah, 0Ah	;@048A6
	mul	ah	;@048A8
	xchg	ax, bx	;@048AA
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@048AB
@@44:	mov	word ptr ds:[PUBDEF_BASE_SEGMENT], bx	;@048AF
	pop	bx	;@048B3
	push	bx	;@048B4
	and	bx, 3	;@048B5
	shl	bx, 1	;@048B8
	shl	bx, 1	;@048BA
	shl	bx, 1	;@048BC
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@048BE
	pop	bx	;@048C2
	call	DEFINE_PUBLIC	;@048C3
	push	ds	;@048C6
	pop	es	;@048C7
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@048C8
	pop	ax	;@048CC
	dec	ax	;@048CD
	jne	@@41	;@048CE
	ret	;@048D0
DEBUG_TYPE_TABLE	label	byte
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@048D1
	db	0, 4, 0, 0, 1, 0, 0, 2, 0, 80h, 0FFh, 0FFh, 0FFh, 7Fh, 0, 0, 0
	db	5, 0, 0, 2, 0, 0, 4, 0, 0, 80h, 0FFh, 0FFh, 0FFh, 7Fh, 0, 0, 6
	db	0, 0, 4, 0, 0, 6, 0, 0, 0, 0, 80h, 0FFh, 0FFh, 0FFh, 7Fh, 8, 0
	db	0, 1, 0, 0, 8, 0, 0, 0, 0, 0, 0FFh, 0, 0, 0, 9, 0, 0, 2, 0, 0
	db	0Ah, 0, 0, 0, 0, 0, 0FFh, 0FFh, 0, 0, 0Ah, 0, 0, 4, 0, 0, 0Ch, 0
	db	0, 0, 0, 0, 0FFh, 0FFh, 0FFh, 0FFh, 0Dh, 0, 0, 4, 0, 0, 0, 0
	db	0Fh, 0, 0, 8, 0, 0, 0, 0, 10h, 0, 0, 0Ah, 0, 0, 0, 0, 0Eh, 0, 0
	db	6, 0, 0, 0, 0, 28h, 0, 0, 1, 0, 0, 0, 0, 0Ch, 0, 0, 1, 0, 0, 13h
	db	0, 0, 0, 0, 0, 0FFh, 0, 0, 0, 7, 0, 0, 8, 0, 0, 0, 0, 0Bh, 0, 0
	db	8, 0, 0, 0, 0, 2Bh, 0, 0, 0Ah, 0, 0, 0, 0, 5, 3, 9, 0, 0E8h, 4
	db	0Dh, 3, 10h, 0, 0ECh, 4, 11h, 3, 6, 0, 0F4h, 4, 15h, 3, 4, 0
	db	0F2h, 4, 19h, 3, 0Ch, 0, 0F0h, 4, 2Dh, 3, 10h, 0, 0F6h, 4, 31h
	db	3, 8, 0, 0F8h, 4, 1Dh, 3, 8, 0, 0EEh, 4, 21h, 3, 8, 0, 0E4h, 4
	db	25h, 3, 5, 0, 0E6h, 4, 35h, 3, 0Bh, 0, 0Ah, 5, 39h, 3, 2, 0, 0Ch
	db	5, 3Dh, 3, 8, 0, 10h, 5, 41h, 3, 4, 0, 12h, 5, 45h, 3, 8, 0, 14h
	db	5, 0BEh, 3, 2, 0, 0CAh, 3, 0BAh, 3, 2, 0, 16h, 5

; POOL_INIT_OR_DIE: POOL_INIT, or OUT_OF_MEMORY.
POOL_INIT_OR_DIE:	push	ds	;@049FE
	push	bx	;@049FF
	push	ax	;@04A00
	call	far ptr POOL_INIT	;@04A01
	and	ax, ax	;@04A06
	jne	@@1	;@04A08
	ret	;@04A0A
@@1:	jmp	OUT_OF_MEMORY	;@04A0B

; DEBUG_OVERFLOW: too much debug information ("try fewer modules with debug info").
DEBUG_OVERFLOW:	xor	ax, ax	;@04A0E
	push	ax	;@04A10
	mov	ax, M_DEBUG_OVERFLOW	;@04A11
	push	ax	;@04A14
	call	FATAL	;@04A15

; SUM_DEBUG_COUNTS: (between the passes, debug information wanted) give every linked module its
; MD_DEBUG_NUMBER (DEBUG_MODULES_COUNT), add the pass 1 counts of each linked module with debug
; information to the debug header totals (4DAh on), number the global debug symbols
; (WALK_DEBUG_SYMBOLS); when a module that is not linked has debug types, build the type remap
; table (linked modules' types renumbered in order, unlinked ones' to 0) and rewrite through it
; each symbol's SY_DEBUG_TYPE at or above TYPE_MAP_BASE; work out the file position of each debug
; table after the image (table at 4998h), DEBUG_NAMES_POS, DEBUG_INFO_SIZE and DEBUG_SYMBOL_NEXT_POS;
; then clear the header counts for pass 2 (types restart at 17h), allocate the pass 2 debug work
; buffers and write the 0B8h bytes at 48E0h (inferred: the 17h predefined types) at DEBUG_TYPES_POS.
SUM_DEBUG_COUNTS:	push	bp	;@04A18
	mov	bp, sp	;@04A19
	sub	sp, 0Ah	;@04A1B
	mov	si, 734h	;@04A1E
	mov	word ptr [bp+SDC_MODULE_POOL], si	;@04A21
	xor	si, si	;@04A24
	mov	word ptr ds:[HAS_SCOPE_CLASSES], si	;@04A26
	push	ds	;@04A2A
	pop	es	;@04A2B
@@1:	push	si	;@04A2C
	and	si, 3	;@04A2D
	shl	si, 1	;@04A30
	shl	si, 1	;@04A32
	shl	si, 1	;@04A34
	mov	ds, word ptr es:[si+MODULE_POOL_SEGMENTS]	;@04A36
	pop	si	;@04A3B
	mov	bl, byte ptr [si+MD_DEBUG_KIND]	;@04A3C
	mov	bh, 0	;@04A3F
	cmp	word ptr [si+MD_LINK_ORDER], 2	;@04A41
	jb	@@2	;@04A45
	inc	word ptr es:[DEBUG_MODULES_COUNT]	;@04A47
	mov	ax, word ptr es:[DEBUG_MODULES_COUNT]	;@04A4C
	mov	word ptr [si+MD_DEBUG_NUMBER], ax	;@04A50
	and	bx, bx	;@04A53
	je	@@2	;@04A55
	mov	word ptr [bp+SDC_MODULE], si	;@04A57
	lea	si, [si+MD_TYPE_COUNT]	;@04A5A
	mov	di, 4E4h	;@04A5D
	mov	cx, 3	;@04A60
	call	ADD_WORDS_CHECKED	;@04A63
	mov	si, word ptr [bp+SDC_MODULE]	;@04A66
	lea	si, [si+MD_LOCAL_COUNT]	;@04A69
	mov	di, 4EEh	;@04A6C
	mov	cx, 5	;@04A6F
	call	ADD_WORDS_CHECKED	;@04A72
	mov	si, word ptr [bp+SDC_MODULE]	;@04A75
	mov	di, 4DAh	;@04A78
	mov	ax, word ptr [si+MD_CORRELATIONS]	;@04A7B
	add	word ptr es:[di+DH_CORRELATIONS_COUNT], ax	;@04A7E
	mov	ax, word ptr [si+MD_CLASS_COUNT]	;@04A82
	add	word ptr es:[di+DH_CLASSES_COUNT], ax	;@04A85
	mov	ax, word ptr [si+MD_PARENT_COUNT]	;@04A89
	add	word ptr es:[di+DH_PARENTS_COUNT], ax	;@04A8C
	mov	ax, word ptr [si+MD_OVERLOAD_COUNT]	;@04A90
	add	word ptr es:[di+DH_OVERLOADS_COUNT], ax	;@04A93
	mov	ax, word ptr [si+MD_EE_SIZE]	;@04A97
	add	word ptr es:[di+DH_COVERAGE_SIZE], ax	;@04A9A
	mov	ax, word ptr [si+MD_DEBUG_BLOCK_COUNT]	;@04A9E
; Not a debug header field: RECORD_DATA_SEGMENT, which START_DATA_RECORD overwrites in pass 2
; before anything reads it, so the total of the modules' coverage records is lost (the other
; sums go to the header at 4D8h).  It looks like a slip in Borland's code.
	add	word ptr es:[RECORD_DATA_SEGMENT], ax	;@04AA1
	mov	al, byte ptr [si+MD_COMPILER_FLAGS]	;@04AA6
	or	byte ptr es:[HAS_SCOPE_CLASSES], al	;@04AA9
	and	byte ptr [si+MD_COMPILER_FLAGS], 7Fh	;@04AAE
@@2:	cmp	si, word ptr es:[LAST_MODULE_ENTRY]	;@04AB2
	je	@@5	;@04AB7
	add	si, word ptr cs:BUILTIN_NAMES[bx]	;@04AB9
	push	es	;@04ABE
	pop	ds	;@04ABF
	push	di	;@04AC0
	mov	di, word ptr [bp+SDC_MODULE_POOL]	;@04AC1
	cmp	si, word ptr [di+PL_FREE]	;@04AC4
	pop	di	;@04AC7
	jae	@@3	;@04AC8
	push	si	;@04ACA
	add	si, 38h	;@04ACB
	cmp	si, -80h	;@04ACE
	pop	si	;@04AD1
	jae	@@3	;@04AD2
	jmp	@@1	;@04AD4
@@3:	push	di	;@04AD7
	mov	di, word ptr [bp+SDC_MODULE_POOL]	;@04AD8
	cmp	di, 744h	;@04ADB
	jbe	@@4	;@04ADF
	pop	di	;@04AE1
	jmp	short @@5	;@04AE2
@@4:	add	di, 8	;@04AE4
	mov	word ptr [bp+SDC_MODULE_POOL], di	;@04AE7
	and	si, 3	;@04AEA
	inc	si	;@04AED
	pop	di	;@04AEE
	jmp	@@1	;@04AEF
@@5:	push	es	;@04AF2
	pop	ds	;@04AF3
	and	word ptr ds:[HAS_SCOPE_CLASSES], 80h	;@04AF4
	push	bp	;@04AFA
	mov	word ptr ds:[DEBUG_SYMBOL_NUMBER], 1	;@04AFB
	mov	bp, offset ASSIGN_SYMBOL_NUMBER	;@04B01
	call	WALK_DEBUG_SYMBOLS	;@04B04
	pop	bp	;@04B07
	mov	di, 4DAh	;@04B08
	mov	ax, word ptr [di+DH_GLOBALS_COUNT]	;@04B0B
	add	word ptr [di+DH_SYMBOLS_COUNT], ax	;@04B0E
	add	word ptr [di+DH_TYPES_COUNT], 17h	;@04B11
	mov	word ptr [di+DH_SCOPE_CLASSES_COUNT], 0	;@04B15
	mov	ax, word ptr [di+DH_CLASSES_COUNT]	;@04B1A
	mov	word ptr [di+DH_MODULE_CLASSES_COUNT], ax	;@04B1D
	or	ax, word ptr [di+DH_OVERLOADS_COUNT]	;@04B20
	je	@@6	;@04B23
	mov	word ptr ds:[MODULE_CLASS_BASE], 0	;@04B25
	mov	ax, word ptr [di+DH_MODULES_COUNT]	;@04B2B
	mov	word ptr [di+DH_MODULE_CLASSES_COUNT], ax	;@04B2E
	cmp	word ptr ds:[HAS_SCOPE_CLASSES], 0	;@04B31
	je	@@6	;@04B36
	mov	ax, word ptr [di+DH_SCOPES_COUNT]	;@04B38
	mov	word ptr [di+DH_SCOPE_CLASSES_COUNT], ax	;@04B3B
@@6:	mov	cx, 18h	;@04B3E
	mov	si, 734h	;@04B41
	mov	word ptr [bp+SDC_MODULE_POOL], si	;@04B44
	xor	si, si	;@04B47
	push	si	;@04B49
	and	si, 3	;@04B4A
	shl	si, 1	;@04B4D
	shl	si, 1	;@04B4F
	shl	si, 1	;@04B51
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@04B53
	pop	si	;@04B57
@@7:	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;@04B58
	and	bx, 0FFh	;@04B5C
	je	@@8	;@04B60
	cmp	word ptr es:[si+MD_TYPE_COUNT], 0	;@04B62
	je	@@8	;@04B67
	cmp	word ptr es:[si+MD_LINK_ORDER], 2	;@04B69
	jb	@@12	;@04B6E
	add	cx, word ptr es:[si+MD_TYPE_COUNT]	;@04B70
@@8:	cmp	si, word ptr ds:[LAST_MODULE_ENTRY]	;@04B74
	jne	@@9	;@04B78
	jmp	@@34	;@04B7A
@@9:	add	si, word ptr cs:BUILTIN_NAMES[bx]	;@04B7D
	push	di	;@04B82
	mov	di, word ptr [bp+SDC_MODULE_POOL]	;@04B83
	cmp	si, word ptr [di+PL_FREE]	;@04B86
	pop	di	;@04B89
	jae	@@10	;@04B8A
	push	si	;@04B8C
	add	si, 38h	;@04B8D
	cmp	si, -80h	;@04B90
	pop	si	;@04B93
	jb	@@7	;@04B94
@@10:	push	di	;@04B96
	mov	di, word ptr [bp+SDC_MODULE_POOL]	;@04B97
	cmp	di, 744h	;@04B9A
	jbe	@@11	;@04B9E
	pop	di	;@04BA0
	jmp	@@34	;@04BA1
@@11:	add	di, 8	;@04BA4
	mov	word ptr [bp+SDC_MODULE_POOL], di	;@04BA7
	and	si, 3	;@04BAA
	inc	si	;@04BAD
	pop	di	;@04BAE
	push	si	;@04BAF
	and	si, 3	;@04BB0
	shl	si, 1	;@04BB3
	shl	si, 1	;@04BB5
	shl	si, 1	;@04BB7
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@04BB9
	pop	si	;@04BBD
	jmp	@@7	;@04BBE
	jmp	DEBUG_OVERFLOW	;@04BC0
@@12:	mov	ax, word ptr ds:[DEBUG_TYPES_TOTAL]	;@04BC3
	add	ax, 17h	;@04BC6
	sub	ax, cx	;@04BC9
	inc	ax	;@04BCB
	mov	word ptr ds:[TYPE_MAP_BASE], cx	;@04BCC
	push	si	;@04BD0
	or	ax, ax	;@04BD1
	jns	@@13	;@04BD3
	push	ax	;@04BD5
	mov	ax, 0FFFFh	;@04BD6
	mov	bx, 3AAh	;@04BD9
	call	POOL_INIT_OR_DIE	;@04BDC
	pop	ax	;@04BDF
	sub	ax, 8000h	;@04BE0
	shl	ax, 1	;@04BE3
	mov	bx, 3ACh	;@04BE5
	call	POOL_INIT_OR_DIE	;@04BE8
	pop	si	;@04BEB
	jmp	short @@14	;@04BEC
@@13:	shl	ax, 1	;@04BEE
	mov	bx, 3AAh	;@04BF0
	call	POOL_INIT_OR_DIE	;@04BF3
	pop	si	;@04BF6
@@14:	mov	di, si	;@04BF7
	and	di, 3	;@04BF9
	shl	di, 1	;@04BFC
	shl	di, 1	;@04BFE
	shl	di, 1	;@04C00
	lea	di, [di+MODULE_POOLS]	;@04C02
	mov	word ptr [bp+SDC_MODULE_POOL], di	;@04C06
	xor	di, di	;@04C09
	mov	ax, word ptr ds:[TYPE_MAP_LOW]	;@04C0B
	mov	word ptr [bp+SDC_TYPE_MAP_SEG], ax	;@04C0E
	mov	ax, word ptr ds:[TYPE_MAP_BASE]	;@04C11
@@15:	push	si	;@04C14
	and	si, 3	;@04C15
	shl	si, 1	;@04C18
	shl	si, 1	;@04C1A
	shl	si, 1	;@04C1C
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@04C1E
	pop	si	;@04C22
	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;@04C23
	and	bx, 0FFh	;@04C27
	je	@@23	;@04C2B
	mov	cx, word ptr es:[si+MD_TYPE_COUNT]	;@04C2D
	jcxz	@@23	;@04C31
	mov	dx, word ptr [bp+SDC_TYPE_MAP_SEG]	;@04C33
	cmp	dx, word ptr ds:[TYPE_MAP_HIGH]	;@04C36
	je	@@16	;@04C3A
	push	di	;@04C3C
	push	cx	;@04C3D
	shl	cx, 1	;@04C3E
	add	di, cx	;@04C40
	pop	cx	;@04C42
	pop	di	;@04C43
	jb	@@19	;@04C44
@@16:	cmp	word ptr es:[si+MD_LINK_ORDER], 2	;@04C46
	mov	es, dx	;@04C4B
	jb	@@18	;@04C4D
@@17:	stosw	;@04C4F
	inc	ax	;@04C50
	loop	@@17	;@04C51
	jmp	short @@23	;@04C53
@@18:	push	ax	;@04C55
	xor	ax, ax	;@04C56
	rep stosw	;@04C58
	pop	ax	;@04C5A
	jmp	short @@23	;@04C5B
@@19:	push	cx	;@04C5D
	mov	cx, di	;@04C5E
	neg	cx	;@04C60
	shr	cx, 1	;@04C62
	push	cx	;@04C64
	cmp	word ptr es:[si+MD_LINK_ORDER], 2	;@04C65
	mov	es, dx	;@04C6A
	jb	@@22	;@04C6C
@@20:	stosw	;@04C6E
	inc	ax	;@04C6F
	loop	@@20	;@04C70
	pop	dx	;@04C72
	pop	cx	;@04C73
	sub	cx, dx	;@04C74
	mov	dx, word ptr ds:[TYPE_MAP_HIGH]	;@04C76
	mov	word ptr [bp+SDC_TYPE_MAP_SEG], dx	;@04C7A
	mov	es, dx	;@04C7D
	xor	di, di	;@04C7F
@@21:	stosw	;@04C81
	inc	ax	;@04C82
	loop	@@21	;@04C83
	jmp	short @@23	;@04C85
@@22:	push	ax	;@04C87
	xor	ax, ax	;@04C88
	rep stosw	;@04C8A
	pop	ax	;@04C8C
	pop	dx	;@04C8D
	pop	cx	;@04C8E
	sub	cx, dx	;@04C8F
	mov	dx, word ptr ds:[TYPE_MAP_HIGH]	;@04C91
	mov	word ptr [bp+SDC_TYPE_MAP_SEG], dx	;@04C95
	mov	es, dx	;@04C98
	xor	di, di	;@04C9A
	push	ax	;@04C9C
	xor	ax, ax	;@04C9D
	rep stosw	;@04C9F
	pop	ax	;@04CA1
@@23:	cmp	si, word ptr ds:[LAST_MODULE_ENTRY]	;@04CA2
	je	@@26	;@04CA6
	add	si, word ptr cs:BUILTIN_NAMES[bx]	;@04CA8
	push	di	;@04CAD
	mov	di, word ptr [bp+SDC_MODULE_POOL]	;@04CAE
	cmp	si, word ptr [di+PL_FREE]	;@04CB1
	pop	di	;@04CB4
	jae	@@24	;@04CB5
	push	si	;@04CB7
	add	si, 38h	;@04CB8
	cmp	si, -80h	;@04CBB
	pop	si	;@04CBE
	jae	@@24	;@04CBF
	jmp	@@15	;@04CC1
@@24:	push	di	;@04CC4
	mov	di, word ptr [bp+SDC_MODULE_POOL]	;@04CC5
	cmp	di, 744h	;@04CC8
	jbe	@@25	;@04CCC
	pop	di	;@04CCE
	jmp	short @@26	;@04CCF
@@25:	add	di, 8	;@04CD1
	mov	word ptr [bp+SDC_MODULE_POOL], di	;@04CD4
	and	si, 3	;@04CD7
	inc	si	;@04CDA
	pop	di	;@04CDB
	push	si	;@04CDC
	and	si, 3	;@04CDD
	shl	si, 1	;@04CE0
	shl	si, 1	;@04CE2
	shl	si, 1	;@04CE4
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@04CE6
	pop	si	;@04CEA
	jmp	@@15	;@04CEB
@@26:	sub	si, si	;@04CEE
	push	si	;@04CF0
	mov	bx, 754h	;@04CF1
	mov	dx, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@04CF4
@@27:	push	si	;@04CF8
	and	si, 3	;@04CF9
	shl	si, 1	;@04CFC
	shl	si, 1	;@04CFE
	shl	si, 1	;@04D00
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@04D02
	pop	si	;@04D06
	mov	ax, word ptr [bx+PL_FREE]	;@04D07
	push	ds	;@04D0A
	jmp	short @@32	;@04D0B
@@28:	pop	ds	;@04D0D
	push	ds	;@04D0E
	mov	di, word ptr es:[si+SY_DEBUG_TYPE]	;@04D0F
	sub	di, word ptr ds:[TYPE_MAP_BASE]	;@04D13
	jb	@@31	;@04D17
	js	@@29	;@04D19
	shl	di, 1	;@04D1B
	push	ax	;@04D1D
	mov	ax, word ptr ds:[TYPE_MAP_LOW]	;@04D1E
	mov	ds, ax	;@04D21
	pop	ax	;@04D23
	jmp	short @@30	;@04D24
@@29:	sub	di, 8000h	;@04D26
	shl	di, 1	;@04D2A
	pop	ds	;@04D2C
	push	ds	;@04D2D
	push	ax	;@04D2E
	mov	ax, word ptr ds:[TYPE_MAP_HIGH]	;@04D2F
	mov	ds, ax	;@04D32
	pop	ax	;@04D34
@@30:	mov	di, word ptr [di]	;@04D35
	mov	word ptr es:[si+SY_DEBUG_TYPE], di	;@04D37
@@31:	add	si, dx	;@04D3B
@@32:	cmp	si, ax	;@04D3D
	jb	@@28	;@04D3F
	pop	ds	;@04D41
	cmp	bx, 764h	;@04D42
	ja	@@33	;@04D46
	add	bx, 8	;@04D48
	pop	si	;@04D4B
	inc	si	;@04D4C
	push	si	;@04D4D
	jmp	@@27	;@04D4E
@@33:	pop	ax	;@04D50
	push	ds	;@04D51
	mov	ax, 3AAh	;@04D52
	push	ax	;@04D55
	call	far ptr FREE_HANDLE_BLOCK	;@04D56
	cmp	word ptr ds:[TYPE_MAP_HIGH], -1	;@04D5B
	je	@@34	;@04D60
	push	ds	;@04D62
	mov	ax, 3ACh	;@04D63
	push	ax	;@04D66
	call	far ptr FREE_HANDLE_BLOCK	;@04D67
@@34:	xor	di, di	;@04D6C
	mov	ax, 10h	;@04D6E
	mul	word ptr ds:[HEADER_PARAGRAPHS]	;@04D71
	xchg	ax, si	;@04D75
	mov	di, dx	;@04D76
	add	si, word ptr ds:[IMAGE_SIZE]	;@04D78
	adc	di, word ptr ds:[IMAGE_SIZE+2]	;@04D7C
	add	si, 0Fh	;@04D80
	adc	di, 0	;@04D83
	and	si, -10h	;@04D86
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@04D89
	je	@@35	;@04D8E
	add	si, 10h	;@04D90
	adc	di, 0	;@04D93
@@35:	add	si, 30h	;@04D96
	adc	di, 0	;@04D99
	xor	ax, ax	;@04D9C
	cmp	word ptr ds:[DEBUG_CLASSES_COPY], 0	;@04D9E
	jne	@@36	;@04DA3
	cmp	word ptr ds:[DEBUG_EE_TOTAL_SIZE], 0	;@04DA5
	je	@@38	;@04DAA
	mov	ax, word ptr ds:[DEBUG_SEGMENTS_COUNT]	;@04DAC
	mov	word ptr ds:[COVERAGE_SEGMENT_COUNT], ax	;@04DAF
@@36:	mov	ax, 20h	;@04DB2
	cmp	byte ptr ds:[OPTION_Z2], 1	;@04DB5
	jne	@@37	;@04DBA
	sub	ax, 14h	;@04DBC
@@37:	add	si, ax	;@04DBF
	adc	di, 0	;@04DC1
@@38:	mov	word ptr ds:[DEBUG_EXTENSION_SIZE], ax	;@04DC4
	mov	word ptr [bp+SDC_START_POS_LOW], si	;@04DC7
	mov	word ptr [bp+SDC_START_POS_HIGH], di	;@04DCA
	push	bp	;@04DCD
	mov	bp, offset DEBUG_TYPE_TABLE+0C7h	;@04DCE
	mov	cx, 11h	;@04DD1
@@39:	mov	bx, word ptr cs:[bp]	;@04DD4
	mov	word ptr [bx], si	;@04DD8
	mov	word ptr [bx+2], di	;@04DDA
	mov	ax, word ptr cs:[bp+2]	;@04DDD
	mov	bx, word ptr cs:[bp+4]	;@04DE1
	mul	word ptr [bx]	;@04DE5
	add	si, ax	;@04DE7
	adc	di, dx	;@04DE9
	add	bp, 6	;@04DEB
	loop	@@39	;@04DEE
	pop	bp	;@04DF0
	mov	word ptr ds:[DEBUG_NAMES_POS], si	;@04DF1
	mov	word ptr ds:[DEBUG_NAMES_POS+2], di	;@04DF5
	sub	si, word ptr [bp+SDC_START_POS_LOW]	;@04DF9
	sbb	di, word ptr [bp+SDC_START_POS_HIGH]	;@04DFC
	mov	word ptr ds:[DEBUG_INFO_SIZE], si	;@04DFF
	mov	word ptr ds:[DEBUG_INFO_SIZE+2], di	;@04E03
	mov	di, 4DAh	;@04E07
	mov	ax, 9	;@04E0A
	mul	word ptr [di+DH_GLOBALS_COUNT]	;@04E0D
	add	ax, word ptr ds:[DEBUG_SYMBOLS_POS]	;@04E10
	adc	dx, word ptr ds:[DEBUG_SYMBOLS_POS+2]	;@04E14
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS], ax	;@04E18
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS+2], dx	;@04E1B
	mov	ax, word ptr [di+DH_GLOBALS_COUNT]	;@04E1F
	mov	word ptr [di+DH_SYMBOLS_COUNT], ax	;@04E22
	xor	ax, ax	;@04E25
	mov	word ptr [di+DH_LINES_COUNT], ax	;@04E27
	mov	word ptr [di+DH_SCOPES_COUNT], ax	;@04E2A
	mov	word ptr [di+DH_LOCALS_COUNT], ax	;@04E2D
	mov	word ptr [di+DH_TYPES_COUNT], 17h	;@04E30
	mov	word ptr [di+DH_MEMBERS_COUNT], ax	;@04E35
	mov	word ptr [di+DH_SOURCES_COUNT], ax	;@04E38
	mov	word ptr [di+DH_MODULES_COUNT], ax	;@04E3B
	mov	word ptr [di+DH_SEGMENTS_COUNT], ax	;@04E3E
	mov	word ptr [di+DH_CORRELATIONS_COUNT], ax	;@04E41
	mov	word ptr [di+DH_PARENTS_COUNT], ax	;@04E44
	mov	word ptr [di+DH_OVERLOADS_COUNT], ax	;@04E47
	mov	word ptr [di+DH_CLASSES_COUNT], ax	;@04E4A
	mov	ax, 8000h	;@04E4D
	mov	bx, 2BAh	;@04E50
	call	POOL_INIT_OR_DIE	;@04E53
	mov	word ptr ds:[NAME_CHAIN_TABLE], 0	;@04E56
	mov	ax, 16h	;@04E5C
	mul	word ptr ds:[MAX_MODULE_SCOPES]	;@04E5F
	mov	bx, 36Dh	;@04E63
	call	POOL_INIT_OR_DIE	;@04E66
	mov	ax, 8	;@04E69
	mul	word ptr ds:[MAX_MODULE_CORRELATIONS]	;@04E6C
	mov	bx, 375h	;@04E70
	call	POOL_INIT_OR_DIE	;@04E73
	mov	ax, word ptr ds:[MAX_MODULE_CORRELATIONS]	;@04E76
	shl	ax, 1	;@04E79
	mov	bx, 379h	;@04E7B
	call	POOL_INIT_OR_DIE	;@04E7E
	mov	ax, 9	;@04E81
	mul	word ptr ds:[MAX_MODULE_LOCALS]	;@04E84
	mov	bx, 37Dh	;@04E88
	call	POOL_INIT_OR_DIE	;@04E8B
	mov	ax, word ptr ds:[MAX_MODULE_LOCALS]	;@04E8E
	shl	ax, 1	;@04E91
	mov	bx, 381h	;@04E93
	call	POOL_INIT_OR_DIE	;@04E96
	mov	ax, 7FDh	;@04E99
	mov	bx, 349h	;@04E9C
	call	POOL_INIT_OR_DIE	;@04E9F
	mov	ax, word ptr ds:[MAX_COVERAGE_OFFSETS]	;@04EA2
	shl	ax, 1	;@04EA5
	mov	bx, word ptr ds:[MAX_COVERAGE_RECORDS]	;@04EA7
	shl	bx, 1	;@04EAB
	shl	bx, 1	;@04EAD
	add	ax, bx	;@04EAF
	mov	bx, 3B4h	;@04EB1
	call	POOL_INIT_OR_DIE	;@04EB4
	mov	ax, word ptr ds:[MAX_COVERAGE_RECORDS]	;@04EB7
	shl	ax, 1	;@04EBA
	mov	bx, 3B8h	;@04EBC
	call	POOL_INIT_OR_DIE	;@04EBF
	xor	ax, ax	;@04EC2
	mov	word ptr ds:[SCOPE_STACK_PTR], ax	;@04EC4
	mov	word ptr ds:[CORRELATION_PTR], ax	;@04EC7
	mov	word ptr ds:[CORRELATION_INDEX_PTR], ax	;@04ECA
	mov	word ptr ds:[LOCAL_SYMBOLS_PTR], ax	;@04ECD
	mov	word ptr ds:[LOCAL_LIST_PTR], ax	;@04ED0
	mov	word ptr ds:[DEBUG_SEGMENTS_PTR], ax	;@04ED3
	mov	word ptr ds:[COVERAGE_BUFFER_PTR], ax	;@04ED6
	mov	word ptr ds:[COVERAGE_INDEX_PTR], ax	;@04ED9
	xor	ax, ax	;@04EDC
	mov	word ptr ds:[NEW_NAME_COUNT], ax	;@04EDE
	mov	word ptr ds:[NAME_BLOCK_FILL], ax	;@04EE1
	mov	word ptr ds:[NAME_BLOCK_LIMIT], 7FDh	;@04EE4
	mov	word ptr ds:[NAME_BLOCK_HANDLE], 349h	;@04EEA
	mov	word ptr ds:[NAME_ENTRY_BYTES], ax	;@04EF0
	mov	word ptr ds:[NAME_ENTRY_BYTES+2], ax	;@04EF3
	mov	word ptr ds:[DEBUG_NAME_OFFSET], ax	;@04EF6
	mov	word ptr ds:[MODULE_TYPE_BASE], ax	;@04EF9
	mov	byte ptr ds:[HASH_LOOKUP_MODE], 2	;@04EFC
	les	di, dword ptr ds:[NAME_CHAIN_TABLE]	;@04F01
	mov	cx, 4000h	;@04F05
	rep stosw	;@04F08
	mov	ax, word ptr ds:[DEBUG_TYPES_POS]	;@04F0A
	mov	dx, word ptr ds:[DEBUG_TYPES_POS_HIGH]	;@04F0D
	mov	si, offset DEBUG_TYPE_TABLE+0Fh	;@04F11
	mov	cx, 0B8h	;@04F14
	add	word ptr ds:[DEBUG_TYPES_POS], cx	;@04F17
	adc	word ptr ds:[DEBUG_TYPES_POS_HIGH], 0	;@04F1B
	mov	bx, 480h	;@04F20
	call	IMAGE_WRITE_FAR	;@04F23
	mov	sp, bp	;@04F26
	pop	bp	;@04F28
	ret	;@04F29

; WALK_DEBUG_SYMBOLS: call the routine in BP (ES:SI = the symbol) for each symbol in the
; sort list (SORT_LIST_SEG, up to SORT_LIST_END; the publics from BUILD_PUBLIC_LIST) that has a
; name (SY_NAME not FFFFh) and is linked (SYMBOL_IS_LINKED). SUM_DEBUG_COUNTS passes
; ASSIGN_SYMBOL_NUMBER, WRITE_DEBUG_TABLES passes WRITE_DEBUG_NAME (formerly NUMBER_DEBUG_SYMBOLS).
WALK_DEBUG_SYMBOLS:	xor	bx, bx	;@04F2A
	jmp	short @@3	;@04F2C
@@1:	mov	es, word ptr ds:[SORT_LIST_SEG]	;@04F2E
	mov	si, word ptr es:[bx]	;@04F32
	push	si	;@04F35
	and	si, 3	;@04F36
	shl	si, 1	;@04F39
	shl	si, 1	;@04F3B
	shl	si, 1	;@04F3D
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@04F3F
	pop	si	;@04F43
	cmp	word ptr es:[si+SY_NAME], -1	;@04F44
	je	@@2	;@04F49
	push	di	;@04F4B
	mov	di, si	;@04F4C
	call	SYMBOL_IS_LINKED	;@04F4E
	pop	di	;@04F51
	jae	@@2	;@04F52
	push	bx	;@04F54
	push	bp	;@04F55
	call	bp	;@04F56
	pop	bp	;@04F58
	pop	bx	;@04F59
@@2:	inc	bx	;@04F5A
	inc	bx	;@04F5B
@@3:	cmp	bx, word ptr ds:[SORT_LIST_END]	;@04F5C
	jb	@@1	;@04F60
	ret	;@04F62

; ASSIGN_SYMBOL_NUMBER: (WALK_DEBUG_SYMBOLS callback from SUM_DEBUG_COUNTS) give the
; symbol at ES:SI the next debug symbol number (DEBUG_SYMBOL_NUMBER), take its type from the
; name's NM_DEBUG_TYPE when SY_DEBUG_TYPE is 0, give its name the next debug name number
; (DEBUG_NAMES_COUNT, kept in NM_DEBUG_NAME), add the name's length+1 to DEBUG_NAMES_POOL_SIZE,
; and count it in DEBUG_GLOBALS_COUNT.
ASSIGN_SYMBOL_NUMBER:	mov	ax, word ptr ds:[DEBUG_SYMBOL_NUMBER]	;@04F63
	mov	word ptr es:[si+SY_DEBUG_NUMBER], ax	;@04F66
	inc	word ptr ds:[DEBUG_SYMBOL_NUMBER]	;@04F6A
	mov	bx, word ptr es:[si+SY_NAME]	;@04F6E
	cmp	word ptr es:[si+SY_DEBUG_TYPE], 0	;@04F72
	jne	@@1	;@04F77
	mov	bx, word ptr es:[si+SY_NAME]	;@04F79
	push	bx	;@04F7D
	and	bx, 3	;@04F7E
	shl	bx, 1	;@04F81
	shl	bx, 1	;@04F83
	shl	bx, 1	;@04F85
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@04F87
	pop	bx	;@04F8B
	mov	ax, word ptr es:[bx-6]	;@04F8C
	push	si	;@04F90
	and	si, 3	;@04F91
	shl	si, 1	;@04F94
	shl	si, 1	;@04F96
	shl	si, 1	;@04F98
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@04F9A
	pop	si	;@04F9E
	mov	word ptr es:[si+SY_DEBUG_TYPE], ax	;@04F9F
@@1:	push	bx	;@04FA3
	and	bx, 3	;@04FA4
	shl	bx, 1	;@04FA7
	shl	bx, 1	;@04FA9
	shl	bx, 1	;@04FAB
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@04FAD
	pop	bx	;@04FB1
	mov	al, byte ptr es:[bx+NM_LENGTH]	;@04FB2
	and	ax, 3Fh	;@04FB6
	inc	ax	;@04FB9
	add	word ptr ds:[DEBUG_NAMES_POOL_SIZE], ax	;@04FBA
	adc	word ptr ds:[DEBUG_NAMES_POOL_SIZE+2], 0	;@04FBE
	inc	word ptr ds:[DEBUG_NAMES_COUNT]	;@04FC3
	mov	ax, word ptr ds:[DEBUG_NAMES_COUNT]	;@04FC7
	mov	word ptr es:[bx-4], ax	;@04FCA
	inc	word ptr ds:[DEBUG_GLOBALS_COUNT]	;@04FCE
	ret	;@04FD2

; WRITE_DEBUG_NAME: (WALK_DEBUG_SYMBOLS callback from WRITE_DEBUG_TABLES) write the
; name of the symbol at ES:SI, zero-terminated and without its length byte, at DEBUG_NAMES_POS
; (advancing it), set DEBUG_NAME_OFFSET to the name's debug name number (NM_DEBUG_NAME), then
; WRITE_DEBUG_SYMBOL. Clears bits 6-7 of the name's NM_LENGTH in passing.
WRITE_DEBUG_NAME:	push	si	;@04FD3
	push	ds	;@04FD4
	mov	si, word ptr es:[si+SY_NAME]	;@04FD5
	push	ds	;@04FD9
	pop	es	;@04FDA
	push	si	;@04FDB
	and	si, 3	;@04FDC
	shl	si, 1	;@04FDF
	shl	si, 1	;@04FE1
	shl	si, 1	;@04FE3
	mov	ds, word ptr [si+NAME_POOL_SEGMENTS]	;@04FE5
	pop	si	;@04FE9
	mov	ax, word ptr [si-4]	;@04FEA
	mov	word ptr es:[DEBUG_NAME_OFFSET], ax	;@04FED
	inc	si	;@04FF1
	inc	si	;@04FF2
	mov	cx, 3Fh	;@04FF3
	and	cl, byte ptr [si]	;@04FF6
	mov	byte ptr [si], cl	;@04FF8
	inc	cx	;@04FFA
	mov	bx, cx	;@04FFB
	add	bx, si	;@04FFD
	mov	al, 0	;@04FFF
	xchg	byte ptr [bx], al	;@05001
	pop	ds	;@05003
	push	ax	;@05004
	push	bx	;@05005
	mov	ax, word ptr ds:[DEBUG_NAMES_POS]	;@05006
	mov	dx, word ptr ds:[DEBUG_NAMES_POS+2]	;@05009
	add	word ptr ds:[DEBUG_NAMES_POS], cx	;@0500D
	adc	word ptr ds:[DEBUG_NAMES_POS+2], 0	;@05011
	dec	si	;@05016
	dec	si	;@05017
	mov	bx, si	;@05018
	and	bx, 3	;@0501A
	shl	bx, 1	;@0501D
	shl	bx, 1	;@0501F
	shl	bx, 1	;@05021
	lea	bx, [bx+NAME_POOL_SEGMENTS]	;@05023
	push	si	;@05027
	add	si, 3	;@05028
	call	IMAGE_WRITE_FAR	;@0502B
	pop	si	;@0502E
	push	si	;@0502F
	and	si, 3	;@05030
	shl	si, 1	;@05033
	shl	si, 1	;@05035
	shl	si, 1	;@05037
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]	;@05039
	pop	si	;@0503D
	pop	bx	;@0503E
	pop	ax	;@0503F
	mov	byte ptr es:[bx], al	;@05040
	pop	si	;@05043
	push	si	;@05044
	and	si, 3	;@05045
	shl	si, 1	;@05048
	shl	si, 1	;@0504A
	shl	si, 1	;@0504C
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@0504E
	pop	si	;@05052
	call	WRITE_DEBUG_SYMBOL	;@05053
	ret	;@05056

; COMPARE_BY_GROUP: the sort comparison for segments: when their classes differ, the overlay
; class (44Eh) and @OVYDATA (450h) sort specially; otherwise by frame (SG_FRAME), then offset
; in it (SG_OFFSET), then entry address.
COMPARE_BY_GROUP:	push	ax	;@05057
	push	bx	;@05058
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@05059
	mov	ax, word ptr es:[si+SD_CLASS]	;@0505D
	mov	bx, word ptr es:[di+SD_CLASS]	;@05061
	cmp	ax, bx	;@05065
	je	@@3	;@05067
	cmp	ax, word ptr ds:[OVERLAY_CLASS_NAME]	;@05069
	je	@@2	;@0506D
	cmp	bx, word ptr ds:[OVERLAY_CLASS_NAME]	;@0506F
	je	@@1	;@05073
	cmp	ax, word ptr ds:[OVYDATA_NAME]	;@05075
	je	@@2	;@05079
	cmp	bx, word ptr ds:[OVYDATA_NAME]	;@0507B
	jne	@@3	;@0507F
@@1:	stc	;@05081
	jmp	short @@4	;@05082
@@2:	clc	;@05084
	jmp	short @@4	;@05085
@@3:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@05087
	mov	ax, word ptr es:[si]	;@0508B
	cmp	ax, word ptr es:[di]	;@0508E
	jne	@@4	;@05091
	mov	ax, word ptr es:[si+SG_OFFSET]	;@05093
	cmp	ax, word ptr es:[di+SG_OFFSET]	;@05097
	je	@@5	;@0509B
@@4:	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@0509D
	pop	bx	;@050A1
	pop	ax	;@050A2
	ret	;@050A3
@@5:	cmp	si, di	;@050A4
	jmp	@@4	;@050A6

; BUILD_DEBUG_SEGMENTS: (LINK, with debug information, after SUM_DEBUG_COUNTS) build the
; debug segment table: clear every segment's SG_MARK, gathering the marked (bit 0) segments that
; are not dropped (SD_ACBP not FFh) into RECORD_DATA_BUFFER; allocate DEBUG_SEGMENTS_COUNT 16-byte
; entries at handle 371h (DEBUG_SEGMENTS_PTR), sort them with COMPARE_BY_GROUP, give each segment
; its SG_DEBUG_NUMBER (1..255, wrapping to 1; same byte as SG_MARK), and fill each entry with the
; MD_DEBUG_NUMBER of its module, its frame (FRAME_OF_SEGMENT), SG_OFFSET and SD_LENGTH (scope and
; correlation fields 0); set DEBUG_SEGMENTS_END. With no marked segment DEBUG_SEGMENTS_END gets
; the caller's BX (never set here) (formerly RESET_SEGMENT_MARKS).
BUILD_DEBUG_SEGMENTS:	push	si	;@050A8
	push	di	;@050A9
	xor	si, si	;@050AA
	mov	di, 0A50h	;@050AC
	mov	dx, word ptr ds:[SEGDEF_TABLE_END]	;@050AF
	jmp	short @@3	;@050B3
@@1:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@050B5
	mov	al, 0	;@050B9
	xchg	byte ptr es:[si+SG_MARK], al	;@050BB
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@050BF
	cmp	byte ptr es:[si+SD_ACBP], 0FFh	;@050C3
	je	@@2	;@050C8
	test	al, 1	;@050CA
	je	@@2	;@050CC
	mov	word ptr [di], si	;@050CE
	inc	di	;@050D0
	inc	di	;@050D1
@@2:	add	si, 0Ah	;@050D2
@@3:	cmp	si, dx	;@050D5
	jb	@@1	;@050D7
	sub	di, 0A50h	;@050D9
	jne	@@4	;@050DD
	jmp	@@6	;@050DF
@@4:	mov	ax, di	;@050E2
	shr	ax, 1	;@050E4
	mov	word ptr ds:[DEBUG_SEGMENTS_COUNT], ax	;@050E6
	mov	dx, 10h	;@050E9
	mul	dx	;@050EC
	push	ax	;@050EE
	push	di	;@050EF
	mov	bx, 371h	;@050F0
	call	POOL_INIT_OR_DIE	;@050F3
	les	di, dword ptr ds:[DEBUG_SEGMENTS_PTR]	;@050F6
	mov	si, 0A50h	;@050FA
	mov	cx, word ptr ds:[DEBUG_SEGMENTS_COUNT]	;@050FD
	rep movsw	;@05101
	mov	bp, offset COMPARE_BY_GROUP	;@05103
	pop	cx	;@05106
	push	cx	;@05107
	call	SORT	;@05108
	pop	cx	;@0510B
	pop	di	;@0510C
	mov	si, cx	;@0510D
	sub	di, 2	;@0510F
	sub	si, 2	;@05112
	push	ds	;@05115
	push	es	;@05116
	pop	ds	;@05117
	std	;@05118
	shr	cx, 1	;@05119
	rep movsw	;@0511B
	pop	ds	;@0511D
	cld	;@0511E
	add	di, 2	;@0511F
	mov	dl, 0	;@05122
	sub	bx, bx	;@05124
@@5:	add	dl, 1	;@05126
	adc	dl, 0	;@05129
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@0512C
	mov	si, word ptr es:[di]	;@05130
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@05133
	mov	byte ptr es:[si+SG_DEBUG_NUMBER], dl	;@05137
	push	word ptr es:[si+SG_OFFSET]	;@0513B
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0513F
	push	word ptr es:[si+SD_LENGTH]	;@05143
	push	word ptr es:[si+SD_MODULE]	;@05147
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0514B
	mov	si, word ptr es:[si]	;@0514F
	call	FRAME_OF_SEGMENT	;@05152
	pop	si	;@05155
	push	si	;@05156
	and	si, 3	;@05157
	shl	si, 1	;@0515A
	shl	si, 1	;@0515C
	shl	si, 1	;@0515E
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@05160
	pop	si	;@05164
	mov	si, word ptr es:[si+MD_DEBUG_NUMBER]	;@05165
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@05169
	mov	word ptr es:[bx], si	;@0516D
	mov	word ptr es:[bx+DSG_FRAME], ax	;@05170
	pop	word ptr es:[bx+DSG_LENGTH]	;@05174
	pop	word ptr es:[bx+DSG_OFFSET]	;@05178
	sub	ax, ax	;@0517C
	mov	word ptr es:[bx+DSG_SCOPE_INDEX], ax	;@0517E
	mov	word ptr es:[bx+DSG_SCOPE_COUNT], ax	;@05182
	mov	word ptr es:[bx+DSG_CORREL_INDEX], ax	;@05186
	mov	word ptr es:[bx+DSG_CORREL_COUNT], ax	;@0518A
	add	bx, 10h	;@0518E
	add	di, 2	;@05191
	cmp	di, bx	;@05194
	ja	@@5	;@05196
@@6:	mov	word ptr ds:[DEBUG_SEGMENTS_END], bx	;@05198
	pop	di	;@0519C
	pop	si	;@0519D
	ret	;@0519E

; ADD_WORDS_CHECKED: add CX words at SI to the words at ES:DI; a carry is a debug information
; overflow.
ADD_WORDS_CHECKED:	lodsw	;@0519F
	add	ax, word ptr es:[di]	;@051A0
	jb	@@1	;@051A3
	stosw	;@051A5
	loop	ADD_WORDS_CHECKED	;@051A6
	ret	;@051A8
@@1:	jmp	DEBUG_OVERFLOW	;@051A9

; WRITE_AT: write CX bytes from [BP]:SI (BP points at the segment word, usually
; DS_SEGMENT_SLOT) at the image offset in the doubleword [BX], advancing it.
WRITE_AT:	mov	ax, word ptr [bx]	;@051AC
	mov	dx, word ptr [bx+2]	;@051AE
	add	word ptr [bx], cx	;@051B1
	adc	word ptr [bx+2], 0	;@051B3
	mov	bx, bp	;@051B7
	call	IMAGE_WRITE_FAR	;@051B9
	ret	;@051BC

; DEBUG_NAME_NUMBER: the debug name number of the counted name at ES:SI (AH: HASH_NAME
; flags), in AX: the hash-table name's NM_DEBUG_NAME when it has one, else the number of its
; node in the debug chain lists (NAME_CHAIN_TABLE, by HASH_BUCKET); a name in neither gets a
; new node in the current name block (grown by 800h, or a new block; OUT_OF_MEMORY if that
; fails) with the next DEBUG_NAMES_COUNT, its length+1 added to DEBUG_NAMES_POOL_SIZE, its node
; size to NAME_ENTRY_BYTES, and NEW_NAME_COUNT counted; WRITE_DEBUG_TABLES writes those names
; out at the end (formerly FIND_NAME_ENTRY).
DEBUG_NAME_NUMBER:	push	si	;@051BD
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@051BE
	call	HASH_NAME	;@051C2
	pop	dx	;@051C5
	jb	@@1	;@051C6
	mov	ax, word ptr es:[bx-4]	;@051C8
	and	ax, ax	;@051CC
	je	@@1	;@051CE
	ret	;@051D0
@@1:	mov	es, word ptr ds:[HASH_NAME_SEGMENT]	;@051D1
	mov	ax, word ptr ds:[HASH_BUCKET]	;@051D5
	shl	ax, 1	;@051D8
	mov	word ptr ds:[NAME_CHAIN_HANDLE], 2BAh	;@051DA
	lds	bx, dword ptr ds:[NAME_CHAIN_TABLE]	;@051E0
	add	bx, ax	;@051E4
@@2:	mov	si, word ptr [bx]	;@051E6
	and	si, si	;@051E8
	je	@@4	;@051EA
	push	ds	;@051EC
	push	bx	;@051ED
	mov	bp, word ptr [bx+2]	;@051EE
	mov	ds, word ptr cs:DATA_SEGMENT	;@051F1
	mov	word ptr ds:[NAME_CHAIN_HANDLE], si	;@051F6
	mov	ds, word ptr [si]	;@051FA
	lea	si, [bp+FNE_NODE_NAME]	;@051FC
	mov	di, dx	;@051FF
	lodsb	;@05201
	scasb	;@05202
	jne	@@3	;@05203
	and	ax, 3Fh	;@05205
	mov	cx, ax	;@05208
	repe cmpsb	;@0520A
	jne	@@3	;@0520C
	mov	ax, word ptr ds:[bp+FNE_NODE_NUMBER]	;@0520E
	add	sp, 4	;@05212
	mov	ds, word ptr cs:DATA_SEGMENT	;@05215
	ret	;@0521A
@@3:	add	sp, 4	;@0521B
	mov	bx, bp	;@0521E
	jmp	@@2	;@05220
@@4:	mov	si, dx	;@05222
	mov	al, byte ptr es:[si]	;@05224
	and	ax, 3Fh	;@05227
	inc	ax	;@0522A
	mov	cx, ax	;@0522B
	add	ax, 7	;@0522D
	push	es	;@05230
	mov	ds, word ptr cs:DATA_SEGMENT	;@05231
@@5:	mov	di, word ptr ds:[NAME_BLOCK_FILL]	;@05236
	add	di, ax	;@0523A
	jb	@@6	;@0523C
	add	di, 2	;@0523E
	jb	@@6	;@05241
	cmp	di, word ptr ds:[NAME_BLOCK_LIMIT]	;@05243
	ja	@@6	;@05247
	add	word ptr ds:[NAME_ENTRY_BYTES], ax	;@05249
	adc	word ptr ds:[NAME_ENTRY_BYTES+2], 0	;@0524D
	add	word ptr ds:[DEBUG_NAMES_POOL_SIZE], cx	;@05252
	adc	word ptr ds:[DEBUG_NAMES_POOL_SIZE+2], 0	;@05256
	dec	di	;@0525B
	dec	di	;@0525C
	xchg	word ptr ds:[NAME_BLOCK_FILL], di	;@0525D
	mov	si, word ptr ds:[NAME_BLOCK_HANDLE]	;@05261
	mov	ax, ds	;@05265
	push	bx	;@05267
	mov	bx, word ptr ds:[NAME_CHAIN_HANDLE]	;@05268
	mov	ds, word ptr [bx]	;@0526C
	pop	bx	;@0526E
	mov	word ptr [bx+2], di	;@0526F
	mov	word ptr [bx], si	;@05272
	mov	ds, ax	;@05274
	mov	es, word ptr [si]	;@05276
	mov	si, dx	;@05278
	xor	ax, ax	;@0527A
	stosw	;@0527C
	stosw	;@0527D
	inc	word ptr ds:[DEBUG_NAMES_COUNT]	;@0527E
	mov	ax, word ptr ds:[DEBUG_NAMES_COUNT]	;@05282
	stosw	;@05285
	mov	dx, ds	;@05286
	pop	ds	;@05288
	lodsb	;@05289
	and	al, 3Fh	;@0528A
	stosb	;@0528C
	dec	cx	;@0528D
	shr	cx, 1	;@0528E
	rep movsw	;@05290
	rcl	cx, 1	;@05292
	rep movsb	;@05294
	xor	al, al	;@05296
	stosb	;@05298
	mov	ds, dx	;@05299
	mov	ax, word ptr ds:[DEBUG_NAMES_COUNT]	;@0529B
	inc	word ptr ds:[NEW_NAME_COUNT]	;@0529E
	ret	;@052A2
@@6:	push	ax	;@052A3
	push	bx	;@052A4
	push	cx	;@052A5
	push	dx	;@052A6
	add	word ptr ds:[NAME_BLOCK_LIMIT], 800h	;@052A7
	jb	@@9	;@052AD
	push	ds	;@052AF
	push	word ptr ds:[NAME_BLOCK_HANDLE]	;@052B0
	push	word ptr ds:[NAME_BLOCK_LIMIT]	;@052B4
	call	far ptr RESIZE_POOL_BLOCK	;@052B8
@@7:	and	ax, ax	;@052BD
	jne	@@8	;@052BF
	pop	dx	;@052C1
	pop	cx	;@052C2
	pop	bx	;@052C3
	pop	ax	;@052C4
	jmp	@@5	;@052C5
@@8:	jmp	OUT_OF_MEMORY	;@052C8
@@9:	mov	di, word ptr ds:[NAME_BLOCK_HANDLE]	;@052CB
	mov	es, word ptr [di]	;@052CF
	mov	di, word ptr ds:[NAME_BLOCK_FILL]	;@052D1
	mov	ax, 0FFFFh	;@052D5
	stosw	;@052D8
	add	word ptr ds:[NAME_BLOCK_HANDLE], 2	;@052D9
	mov	ax, 7FDh	;@052DE
	mov	word ptr ds:[NAME_BLOCK_LIMIT], ax	;@052E1
	mov	word ptr ds:[NAME_BLOCK_FILL], 0	;@052E4
	push	ds	;@052EA
	push	word ptr ds:[NAME_BLOCK_HANDLE]	;@052EB
	push	ax	;@052EF
	call	far ptr POOL_INIT	;@052F0
	jmp	@@7	;@052F5

; NAME_LOOKUP_COPY: copy the counted name at ES:SI to the buffer at 2C5h, upper-cased when
; AL is not 0, and return in AX its debug name number (DEBUG_NAME_NUMBER, AH = name flags; a
; missing name is added). For a C++ name (`@...$...`, `$` not after `@`) the part before the
; `$` is first given a debug name number as well (result discarded).
NAME_LOOKUP_COPY:	push	bp	;@052F7
	push	ax	;@052F8
	push	ds	;@052F9
	push	es	;@052FA
	pop	ds	;@052FB
	pop	es	;@052FC
	mov	di, 2C5h	;@052FD
	cmp	al, 0	;@05300
	jne	@@1	;@05302
	lodsb	;@05304
	and	ax, 3Fh	;@05305
	stosb	;@05308
	mov	cx, ax	;@05309
	shr	cx, 1	;@0530B
	rep movsw	;@0530D
	rcl	cx, 1	;@0530F
	rep movsb	;@05311
	jmp	short @@4	;@05313
@@1:	lodsb	;@05315
	and	ax, 3Fh	;@05316
	stosb	;@05319
	mov	cx, ax	;@0531A
	jcxz	@@4	;@0531C
@@2:	lodsb	;@0531E
	cmp	al, 61h	;@0531F
	jb	@@3	;@05321
	cmp	al, 7Ah	;@05323
	ja	@@3	;@05325
	sub	al, 20h	;@05327
@@3:	stosb	;@05329
	loop	@@2	;@0532A
@@4:	push	es	;@0532C
	pop	ds	;@0532D
	mov	si, 2C5h	;@0532E
	cmp	byte ptr es:[si+1], 40h	;@05331
	jne	@@6	;@05336
	mov	al, byte ptr es:[si]	;@05338
	and	ax, 3Fh	;@0533B
	mov	cx, ax	;@0533E
	jcxz	@@6	;@05340
	xor	bx, bx	;@05342
@@5:	inc	bx	;@05344
	cmp	byte ptr es:[bx+si], 24h	;@05345
	loopne	@@5	;@05349
	jne	@@6	;@0534B
	cmp	byte ptr es:[bx+si-1], 40h	;@0534D
	je	@@6	;@05352
	push	si	;@05354
	push	es	;@05355
	mov	al, byte ptr es:[si]	;@05356
	push	ax	;@05359
	dec	bl	;@0535A
	mov	byte ptr es:[si], bl	;@0535C
	xor	ah, ah	;@0535F
	call	DEBUG_NAME_NUMBER	;@05361
	pop	ax	;@05364
	pop	es	;@05365
	pop	si	;@05366
	mov	byte ptr es:[si], al	;@05367
@@6:	pop	ax	;@0536A
	call	DEBUG_NAME_NUMBER	;@0536B
	pop	bp	;@0536E
	ret	;@0536F

; WRITE_DEBUG_SYMBOL: build the debug entry at 290h for the symbol at ES:SI (class, type,
; value) and write it.
WRITE_DEBUG_SYMBOL:	push	bx	;@05370
	push	cx	;@05371
	push	dx	;@05372
	push	si	;@05373
	push	es	;@05374
	mov	di, 290h	;@05375
	mov	al, byte ptr es:[si+SY_DEBUG_FLAGS]	;@05378
	mov	byte ptr [di+DE_CLASS], al	;@0537C
	mov	ax, word ptr es:[si+SY_DEBUG_TYPE]	;@0537F
	mov	word ptr [di+DE_TYPE], ax	;@05383
	push	word ptr es:[si+SY_NAME]	;@05386
	test	byte ptr es:[si+SY_FLAGS], 20h	;@0538A
	jne	DEBUG_SYMBOL_FLAG20	;@0538F
	call	PUBLIC_ADDRESS	;@05391
	cmp	dh, 1	;@05394
	jne	DEBUG_SYMBOL_VALUE	;@05397
	mov	dh, byte ptr [di+DE_CLASS]	;@05399
	and	dh, 0F8h	;@0539C
	or	dh, 1	;@0539F
	or	byte ptr [di+DE_CLASS], dh	;@053A2
; DEBUG_SYMBOL_VALUE: store AX (segment word) and CX (offset word) in the entry at 290h,
; and as its name the number in DEBUG_NAME_OFFSET, or when that is 0 the number NAME_LOOKUP_COPY
; gives for the name entry popped from the stack; write the 9 bytes at DEBUG_SYMBOL_NEXT_POS.
DEBUG_SYMBOL_VALUE:	mov	word ptr [di+DE_SEGMENT], ax	;@053A5
	mov	word ptr [di+DE_OFFSET], cx	;@053A8
	pop	si	;@053AB
	mov	ax, word ptr ds:[DEBUG_NAME_OFFSET]	;@053AC
	and	ax, ax	;@053AF
	jne	@@1	;@053B1
	push	si	;@053B3
	and	si, 3	;@053B4
	shl	si, 1	;@053B7
	shl	si, 1	;@053B9
	shl	si, 1	;@053BB
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]	;@053BD
	pop	si	;@053C1
	add	si, 2	;@053C2
	xor	ax, ax	;@053C5
	call	NAME_LOOKUP_COPY	;@053C7
@@1:	mov	si, 290h	;@053CA
	mov	word ptr [si], ax	;@053CD
	mov	cx, 9	;@053CF
	mov	bx, 309h	;@053D2
	mov	bp, 47Eh	;@053D5
	call	WRITE_AT	;@053D8
; DEBUG_SYMBOL_DONE: restore the registers and return.
DEBUG_SYMBOL_DONE:	pop	es	;@053DB
	pop	si	;@053DC
	pop	dx	;@053DD
	pop	cx	;@053DE
	pop	bx	;@053DF
	ret	;@053E0

; DEBUG_SYMBOL_FLAG20: an imported symbol (SYF_IMPORTED): its value is segment word 8000h
; (C000h ORed with IMP_ORDINAL for an import by ordinal) and offset word the debug name number
; of its import record's module name (IMP_MODULE_IMPNAME; NAME_LOOKUP_COPY, AH = C0h, not
; upper-cased).
DEBUG_SYMBOL_FLAG20:	push	di	;@053E1
	mov	si, word ptr es:[si+SY_MODULE]	;@053E2
	mov	es, word ptr ds:[IMPORT_TABLE_SEG]	;@053E6
	mov	ax, word ptr es:[si+IMP_ORDINAL]	;@053EA
	or	ax, ax	;@053EE
	je	@@1	;@053F0
	or	ax, 4000h	;@053F2
@@1:	mov	si, word ptr es:[si+IMP_MODULE_IMPNAME]	;@053F5
	or	ax, 8000h	;@053F9
	push	ax	;@053FC
	mov	es, word ptr ds:[IMPORT_NAMES_SEG]	;@053FD
	mov	si, word ptr es:[si]	;@05401
	push	si	;@05404
	and	si, 3	;@05405
	shl	si, 1	;@05408
	shl	si, 1	;@0540A
	shl	si, 1	;@0540C
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]	;@0540E
	pop	si	;@05412
	add	si, 2	;@05413
	mov	ax, 0C000h	;@05416
	call	NAME_LOOKUP_COPY	;@05419
	mov	cx, ax	;@0541C
	pop	ax	;@0541E
	pop	di	;@0541F
	jmp	DEBUG_SYMBOL_VALUE	;@05420
; DEBUG_SYMBOL_DROP: drop the pushed name word and leave through DEBUG_SYMBOL_DONE without
; writing an entry. Nothing jumps here (unreachable).
DEBUG_SYMBOL_DROP:	add	sp, 2	;@05422
	jmp	DEBUG_SYMBOL_DONE	;@05425

; WRITE_DEBUG_TABLES: (end of LINK, with debug information) write the debug segment table
; (DEBUG_SEGMENTS_COUNT 16-byte entries, at DEBUG_SEGMENTS_POS) and free it; then write each
; linked public's name and debug symbol entry (WALK_DEBUG_SYMBOLS with WRITE_DEBUG_NAME, from
; DEBUG_SYMBOLS_POS); then append the NEW_NAME_COUNT names DEBUG_NAME_NUMBER added to the chain
; blocks (handle list at 349h), zero-terminated, to the names (the loop assumes the count is
; not 0) (formerly WRITE_DEBUG_SEGMENTS).
WRITE_DEBUG_TABLES:	mov	ax, 10h	;@05427
	mul	word ptr ds:[DEBUG_SEGMENTS_COUNT]	;@0542A
	xchg	ax, cx	;@0542E
	jcxz	@@1	;@0542F
	mov	bx, 371h	;@05431
	mov	si, word ptr ds:[DEBUG_SEGMENTS_PTR]	;@05434
	mov	dx, word ptr ds:[DEBUG_SEGMENTS_POS+2]	;@05438
	mov	ax, word ptr ds:[DEBUG_SEGMENTS_POS]	;@0543C
	call	IMAGE_WRITE_FAR	;@0543F
	push	ds	;@05442
	mov	ax, 371h	;@05443
	push	ax	;@05446
	call	far ptr FREE_HANDLE_BLOCK	;@05447
@@1:	add	word ptr ds:[DEBUG_TYPES_COUNT], 0	;@0544C
	mov	ax, word ptr ds:[DEBUG_SYMBOLS_POS]	;@05451
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS], ax	;@05454
	mov	ax, word ptr ds:[DEBUG_SYMBOLS_POS+2]	;@05457
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS+2], ax	;@0545A
	mov	bp, offset WRITE_DEBUG_NAME	;@0545D
	call	WALK_DEBUG_SYMBOLS	;@05460
	mov	word ptr ds:[DEBUG_NAME_OFFSET], 0	;@05463
	mov	ax, word ptr ds:[DEBUG_NAMES_POS]	;@05469
	mov	dx, word ptr ds:[DEBUG_NAMES_POS+2]	;@0546C
	mov	bx, 349h	;@05470
	xor	si, si	;@05473
@@2:	push	ds	;@05475
	mov	ds, word ptr [bx]	;@05476
	cmp	word ptr [si], -1	;@05478
	je	@@3	;@0547B
	add	si, 6	;@0547D
	mov	cl, byte ptr [si]	;@05480
	and	cx, 3Fh	;@05482
	pop	ds	;@05485
	inc	si	;@05486
	inc	cx	;@05487
	push	si	;@05488
	call	IMAGE_WRITE_FAR	;@05489
	pop	si	;@0548C
	add	ax, cx	;@0548D
	adc	dx, 0	;@0548F
	add	si, cx	;@05492
	dec	word ptr ds:[NEW_NAME_COUNT]	;@05494
	jne	@@2	;@05498
	ret	;@0549A
@@3:	pop	ds	;@0549B
	add	bx, 2	;@0549C
	xor	si, si	;@0549F
	jmp	@@2	;@054A1
	db	0Dh dup (0)	;@054A3

; TABLE_OVERFLOW: DATA_OVERFLOW, then fatal message 8.
TABLE_OVERFLOW:	call	DATA_OVERFLOW	;@054B0
	xor	ax, ax	;@054B3
	push	ax	;@054B5
	mov	ax, M_TABLE_LIMIT	;@054B6
	push	ax	;@054B9
	call	FATAL	;@054BA

; POOL_ALLOC: [bp+PA_SIZE] (a stacked word) bytes from the pool whose POOL_REC is DI:
; ES:DI = PL_SEG:PL_FREE, PL_FREE advanced; the pool's block is grown (GROW_DATA_BUFFER) when
; the space passes PL_LIMIT. Carry set, nothing taken, when the pool would reach FF80h bytes.
POOL_ALLOC:	push	bp	;@054BD
	mov	bp, sp	;@054BE
	push	si	;@054C0
	mov	si, di	;@054C1
	mov	di, 0FF80h	;@054C3
	sub	di, word ptr [bp+PA_SIZE]	;@054C6
	cmp	di, word ptr [si+PL_FREE]	;@054C9
	jbe	@@2	;@054CC
@@1:	les	di, dword ptr [si+PL_FREE]	;@054CE
	add	di, word ptr [bp+PA_SIZE]	;@054D1
	cmp	di, word ptr [si]	;@054D4
	jbe	@@3	;@054D6
	call	GROW_DATA_BUFFER	;@054D8
	jmp	@@1	;@054DB
@@2:	stc	;@054DD
	jmp	short @@4	;@054DE
@@3:	xchg	word ptr [si+PL_FREE], di	;@054E0
	clc	;@054E3
@@4:	pop	si	;@054E4
	pop	bp	;@054E5
	ret	2	;@054E6

; POOL_ALLOC_CHAIN: the slow path of a 4-pool table's allocation: DI is the end the caller
; computed (PL_FREE+size, past PL_LIMIT) for the current record BX, so the size is
; DI-[BX+PL_FREE]. POOL_ALLOC from BX, or when it is full from the next record (8 bytes on, up
; to the fourth), which becomes the first record's PL_CURRENT. ES:DI the space; carry when the
; fourth pool is full too.
POOL_ALLOC_CHAIN:	push	si	;@054E9
	mov	si, bx	;@054EA
	mov	bx, word ptr [si+PL_FREE]	;@054EC
	sub	di, bx	;@054EF
	push	di	;@054F1
	jmp	short @@2	;@054F2
@@1:	mov	bx, word ptr [si+PL_CURRENT]	;@054F4
	push	bx	;@054F7
	add	bx, 18h	;@054F8
	cmp	bx, si	;@054FB
	pop	bx	;@054FD
	je	@@5	;@054FE
	add	si, 8	;@05500
	mov	word ptr [bx+PL_CURRENT], si	;@05503
@@2:	push	di	;@05506
	mov	di, si	;@05507
	call	POOL_ALLOC	;@05509
	jae	@@3	;@0550C
	pop	di	;@0550E
	push	di	;@0550F
	jmp	@@1	;@05510
@@3:	clc	;@05512
@@4:	pop	si	;@05513
	pop	si	;@05514
	ret	;@05515
@@5:	stc	;@05516
	jmp	@@4	;@05517

; PRINT_HEX_PAIR: print two hex words separated by ", " and end the line (nothing calls this
; entry).
PRINT_HEX_PAIR:	call	PUT_HEX_WORD	;@05519
	call	PUT_INLINE	;@0551C
	db	2, 2Ch, 20h	;@0551F
	pop	dx	;@05522
	pop	ax	;@05523
	push	dx	;@05524
	call	PUT_HEX_WORD	;@05525
	call	PUT_NEWLINE	;@05528
	ret	;@0552B

; DATA_OVERFLOW: put "Internal linker data" and then a line for each pool record 714h..82Ch
; (PL_LIMIT, PL_FREE, PL_SEG, PL_CURRENT in hex) in the output buffer.
DATA_OVERFLOW:	push	ax	;@0552C
	push	bx	;@0552D
	push	cx	;@0552E
	push	dx	;@0552F
	push	si	;@05530
	push	di	;@05531
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@05532
	call	PUT_NEWLINE	;@05536
	call	PUT_INLINE	;@05539
	db	14h, 'Internal linker data'	;@0553C
	call	PUT_NEWLINE	;@05551
	mov	bx, 714h	;@05554
@@1:	mov	ax, word ptr [bx]	;@05557
	call	PUT_HEX_WORD	;@05559
	call	PUT_INLINE	;@0555C
	db	1, 20h	;@0555F
	mov	ax, word ptr [bx+PL_FREE]	;@05561
	call	PUT_HEX_WORD	;@05564
	call	PUT_INLINE	;@05567
	db	1, 20h	;@0556A
	mov	ax, word ptr [bx+PL_SEG]	;@0556C
	call	PUT_HEX_WORD	;@0556F
	call	PUT_INLINE	;@05572
	db	1, 20h	;@05575
	mov	ax, word ptr [bx+PL_CURRENT]	;@05577
	call	PUT_HEX_WORD	;@0557A
	call	PUT_NEWLINE	;@0557D
	add	bx, 8	;@05580
	cmp	bx, 834h	;@05583
	jb	@@1	;@05587
	mov	word ptr ds:[OUTPUT_POINTER], di	;@05589
	pop	di	;@0558D
	pop	si	;@0558E
	pop	dx	;@0558F
	pop	cx	;@05590
	pop	bx	;@05591
	pop	ax	;@05592
	ret	;@05593

; GROW_DATA_BUFFER: (POOL_ALLOC) enlarge the pool whose POOL_REC is SI: PL_LIMIT becomes
; 2*limit+80h, or limit+4000h from 3F80h on, and the block at PL_SEG is resized
; (RESIZE_POOL_BLOCK). OUT_OF_MEMORY when the limit is already FF80h or the resize fails.
GROW_DATA_BUFFER:	push	ax	;@05594
	push	bx	;@05595
	push	cx	;@05596
	push	dx	;@05597
	push	di	;@05598
	push	si	;@05599
	push	bp	;@0559A
	mov	ax, word ptr [si]	;@0559B
	cmp	ax, 0FF80h	;@0559D
	jae	@@3	;@055A0
	cmp	ax, 3F80h	;@055A2
	jae	@@1	;@055A5
	add	ax, ax	;@055A7
	add	ax, 80h	;@055A9
	jmp	short @@2	;@055AC
@@1:	add	ax, 4000h	;@055AE
@@2:	mov	di, ax	;@055B1
	xchg	word ptr [si], di	;@055B3
	push	ds	;@055B5
	lea	si, [si+PL_SEG]	;@055B6
	push	si	;@055B9
	push	ax	;@055BA
	push	ds	;@055BB
	push	si	;@055BC
	call	far ptr HEAP_MODE_SET_BIT13	;@055BD
	call	far ptr RESIZE_POOL_BLOCK	;@055C2
	and	ax, ax	;@055C7
	jne	@@3	;@055C9
	pop	bp	;@055CB
	pop	si	;@055CC
	pop	di	;@055CD
	pop	dx	;@055CE
	pop	cx	;@055CF
	pop	bx	;@055D0
	pop	ax	;@055D1
	ret	;@055D2
@@3:	jmp	OUT_OF_MEMORY	;@055D3

; NEW_POOL: a new 80h-byte pool in the far heap (POOL_INIT) for the list at DI.
NEW_POOL:	push	cx	;@055D6
	push	di	;@055D7
	mov	word ptr [di+PL_FREE], 0	;@055D8
	mov	ax, 80h	;@055DD
	mov	word ptr [di], ax	;@055E0
	add	di, 4	;@055E2
	push	ds	;@055E5
	push	di	;@055E6
	push	ax	;@055E7
	call	far ptr POOL_INIT	;@055E8
	pop	di	;@055ED
	pop	cx	;@055EE
	ret	;@055EF

; INIT_POOLS: a far-heap pool (NEW_POOL) for each pool record 714h..7BCh; then for the
; 4-pool name (714h), module (734h) and symbol (754h) tables start the pools' PL_FREE so a
; handle's low two bits pick its pool (0..3; names 2..5), and point each PL_CURRENT at the
; table's first record. POOLS_OUT_OF_MEMORY when a pool cannot be made.
INIT_POOLS:	mov	di, 714h	;@055F0
@@1:	call	NEW_POOL	;@055F3
	and	ax, ax	;@055F6
	je	@@2	;@055F8
	jmp	POOLS_OUT_OF_MEMORY	;@055FA
@@2:	add	di, 8	;@055FD
	cmp	di, 7BCh	;@05600
	jbe	@@1	;@05604
	mov	word ptr ds:[SYMBOL_POOL0_FREE], 0	;@05606
	mov	word ptr ds:[SYMBOL_POOL1_FREE], 1	;@0560C
	mov	word ptr ds:[SYMBOL_POOL2_FREE], 2	;@05612
	mov	word ptr ds:[SYMBOL_POOL3_FREE], 3	;@05618
	mov	word ptr ds:[SYMBOL_POOL_CURRENT], 754h	;@0561E
	mov	word ptr ds:[SYMBOL_POOL1_BASE], 754h	;@05624
	mov	word ptr ds:[SYMBOL_POOL2_BASE], 754h	;@0562A
	mov	word ptr ds:[SYMBOL_POOL3_BASE], 754h	;@05630
	mov	word ptr ds:[NAME_POOL_TOP], 2	;@05636
	mov	word ptr ds:[NAME_POOL_TOP+8], 3	;@0563C
	mov	word ptr ds:[NAME_POOL_TOP+16], 4	;@05642
	mov	word ptr ds:[NAME_POOL_TOP+24], 5	;@05648
	mov	word ptr ds:[NAME_LIST_CURRENT_POOL], 714h	;@0564E
	mov	word ptr ds:[NAME_LIST_CURRENT_POOL+8], 714h	;@05654
	mov	word ptr ds:[NAME_LIST_CURRENT_POOL+16], 714h	;@0565A
	mov	word ptr ds:[NAME_LIST_CURRENT_POOL+24], 714h	;@05660
	mov	word ptr ds:[MODULE_POOL_TOP], 0	;@05666
	mov	word ptr ds:[MODULE_POOL1_FREE], 1	;@0566C
	mov	word ptr ds:[MODULE_POOL2_FREE], 2	;@05672
	mov	word ptr ds:[MODULE_POOL3_FREE], 3	;@05678
	mov	word ptr ds:[MODULE_LIST_CURRENT_POOL], 734h	;@0567E
	mov	word ptr ds:[MODULE_POOL1_BASE], 734h	;@05684
	mov	word ptr ds:[MODULE_POOL2_BASE], 734h	;@0568A
	mov	word ptr ds:[MODULE_POOL3_BASE], 734h	;@05690
	ret	;@05696

; POOLS_OUT_OF_MEMORY: a pool could not be made: OUT_OF_MEMORY.
POOLS_OUT_OF_MEMORY:	jmp	OUT_OF_MEMORY	;@05697

; INIT_LIST_POOLS: four pools for the list at DI (numbered 0..3).
INIT_LIST_POOLS:	push	cx	;@0569A
	push	di	;@0569B
	mov	cx, 4	;@0569C
@@1:	call	NEW_POOL	;@0569F
	and	ax, ax	;@056A2
	jne	POOLS_OUT_OF_MEMORY	;@056A4
	add	di, 8	;@056A6
	loop	@@1	;@056A9
	pop	di	;@056AB
	mov	word ptr [di+PL_FREE], 0	;@056AC
	mov	word ptr [di+8+PL_FREE], 1	;@056B1
	mov	word ptr [di+10h+PL_FREE], 2	;@056B6
	mov	word ptr [di+18h+PL_FREE], 3	;@056BB
	mov	word ptr [di+PL_CURRENT], di	;@056C0
	mov	word ptr [di+8+PL_CURRENT], di	;@056C3
	mov	word ptr [di+10h+PL_CURRENT], di	;@056C6
	mov	word ptr [di+18h+PL_CURRENT], di	;@056C9
	pop	cx	;@056CC
	ret	;@056CD

; CLEAR_LIST_POOLS: empty the four pools of the list at DI.
CLEAR_LIST_POOLS:	mov	word ptr [di+PL_FREE], 0	;@056CE
	mov	word ptr [di+8+PL_FREE], 0	;@056D3
	mov	word ptr [di+10h+PL_FREE], 0	;@056D8
	mov	word ptr [di+18h+PL_FREE], 0	;@056DD
	ret	;@056E2

; FREE_LIST_POOLS: give back the four pools of the list at DI.
FREE_LIST_POOLS:	push	cx	;@056E3
	push	di	;@056E4
	mov	cx, 4	;@056E5
@@1:	push	cx	;@056E8
	call	TRIM_TABLE	;@056E9
	pop	cx	;@056EC
	add	di, 8	;@056ED
	loop	@@1	;@056F0
	pop	di	;@056F2
	pop	cx	;@056F3
	ret	;@056F4

; TRIM_TABLE: give back the unused tail of the table whose 8-byte record is at DI.
TRIM_TABLE:	push	si	;@056F5
	push	di	;@056F6
	cmp	word ptr [di], 0	;@056F7
	je	@@3	;@056FA
	mov	ax, word ptr [di+PL_FREE]	;@056FC
	mov	word ptr [di], ax	;@056FF
	lea	di, [di+PL_SEG]	;@05701
	push	ds	;@05704
	push	di	;@05705
	and	ax, ax	;@05706
	je	@@1	;@05708
	push	ax	;@0570A
	call	far ptr RESIZE_POOL_BLOCK	;@0570B
	jmp	short @@2	;@05710
@@1:	call	far ptr FREE_HANDLE_BLOCK	;@05712
@@2:	and	ax, ax	;@05717
	jne	@@4	;@05719
@@3:	pop	di	;@0571B
	pop	si	;@0571C
	ret	;@0571D
@@4:	jmp	OUT_OF_MEMORY	;@0571E

; TRIM_ALL_TABLES: trim every table (records 712h..7BAh; four of them first keep 4 more bytes)
; and gather the free space.
TRIM_ALL_TABLES:	add	word ptr ds:[NAME_POOL_TOP], 4	;@05721
	add	word ptr ds:[NAME_POOL_TOP+8], 4	;@05726
	add	word ptr ds:[NAME_POOL_TOP+16], 4	;@0572B
	add	word ptr ds:[NAME_POOL_TOP+24], 4	;@05730
	mov	di, 714h	;@05735
@@1:	call	TRIM_TABLE	;@05738
	add	di, 8	;@0573B
	cmp	di, 7BCh	;@0573E
	jbe	@@1	;@05742
	call	far ptr GATHER_ALL_FREE_SPACE	;@05744
	ret	;@05749
	db	6 dup (0)	;@0574A
; BUILTIN_NAMES: the linker's built-in names: message pieces, segment and class names, and the
; symbols it defines itself (`__SEGTABLE__`, `__EXEDATE__`, `_edata`, the floating-point
; fixup names).
BUILTIN_NAMES	db	18h, 0, 38h, 0, 38h, 0, ' in module ', 0, ' and ', 0	;@05750

; READ_MODULE: read the records of the open file from the buffer at 1250h (NEXT_RECORD
; loop) until a handler returns, after which PROCESS_FILES closes the file: MODEND of an object
; file's module (MODULE_ORIGIN 0), STOP_RECORDS (F1h library end, A6h..AAh), LIBRARY_HEADER
; when an extended dictionary is found, or SEEK_NEXT_LINKED_MODULE when no linked module is
; left. Sets TRIM_MODULE_SEGMENTS (LINK_PHASE 1 with NO_EXT_DICTIONARY) and MODULE_ORIGIN (0;
; in pass 2 for a library module, MD_LIBRARY_PAGE not 0: 2 in phase 4, else 1). In phase 4 a
; library module that was not linked (MD_LINK_ORDER below 2) is not read: SEEK_NEXT_LINKED_MODULE
; goes on to the next linked one.
READ_MODULE:	mov	byte ptr ds:[TRIM_MODULE_SEGMENTS], 0	;@05768
	cmp	byte ptr ds:[LINK_PHASE], 1	;@0576D
	jne	@@1	;@05772
	cmp	byte ptr ds:[NO_EXT_DICTIONARY], 0	;@05774
	je	@@1	;@05779
	mov	byte ptr ds:[TRIM_MODULE_SEGMENTS], 1	;@0577B
@@1:	mov	byte ptr ds:[MODULE_ORIGIN], 0	;@05780
	mov	si, 1250h	;@05785
	cmp	byte ptr ds:[PASS_TWO_FLAG], 1	;@05788
	jne	NEXT_RECORD	;@0578D
	mov	di, word ptr ds:[CURRENT_MODULE]	;@0578F
	push	di	;@05793
	and	di, 3	;@05794
	shl	di, 1	;@05797
	shl	di, 1	;@05799
	shl	di, 1	;@0579B
	mov	es, word ptr [di+MODULE_POOL_SEGMENTS]	;@0579D
	pop	di	;@057A1
	cmp	word ptr es:[di+MD_LIBRARY_PAGE], 0	;@057A2
	je	NEXT_RECORD	;@057A7
	mov	byte ptr ds:[MODULE_ORIGIN], 2	;@057A9
	cmp	byte ptr ds:[LINK_PHASE], 4	;@057AE
	je	@@2	;@057B3
	dec	byte ptr ds:[MODULE_ORIGIN]	;@057B5
	jmp	short NEXT_RECORD	;@057B9
@@2:	cmp	word ptr es:[di+MD_LINK_ORDER], 2	;@057BB
	jae	NEXT_RECORD	;@057C0
	jmp	SEEK_NEXT_LINKED_MODULE	;@057C2

; REFILL_NEXT, REFILL_DISPATCH: refill the record buffer (REFILL_INPUT), then go on to the next
; record, or dispatch the current one.
REFILL_NEXT:	call	REFILL_INPUT	;@057C5
	jmp	short NEXT_RECORD	;@057C8
; REFILL_DISPATCH: refill the input buffer and dispatch the record at its start.
REFILL_DISPATCH:	call	REFILL_INPUT	;@057CA
	jmp	short DISPATCH_RECORD	;@057CD

; BAD_RECORD, SKIP_TYPDEF, SKIP_RECORD: entries of the record tables for record types TLINK
; does not handle.  All three skip the record: BAD_RECORD (an unknown type) and SKIP_TYPDEF are
; NOPs that fall into SKIP_RECORD, which counts it in SKIPPED_RECORD_COUNT, a count that is
; cleared once, before pass 1, but never read.  So an unknown record type is not reported.
BAD_RECORD:	nop	;@057CF
; SKIP_TYPDEF: entry for TYPDEF (8Eh): falls into SKIP_RECORD, as BAD_RECORD does.
SKIP_TYPDEF:	nop	;@057D0
; SKIP_RECORD: skip to the next record, counting it in SKIPPED_RECORD_COUNT (which nothing reads).
SKIP_RECORD:	inc	word ptr ds:[SKIPPED_RECORD_COUNT]	;@057D1
	mov	si, word ptr ds:[RECORD_END]	;@057D5
	inc	si	;@057D9

; NEXT_RECORD: the next record of the module: check its length, then go to its handler
; in the current pass's table.
NEXT_RECORD:	mov	cx, word ptr ds:[INPUT_BUFFER_END]	;@057DA
	sub	cx, si	;@057DE
	cmp	cx, 3	;@057E0
	jb	REFILL_NEXT	;@057E3
	mov	bl, byte ptr [si]	;@057E5
	inc	si	;@057E7
	sub	bh, bh	;@057E8
	lodsw	;@057EA
	cmp	ax, 4300h	;@057EB
	ja	BAD_RECORD_LENGTH	;@057EE

; DISPATCH_RECORD: the record at SI: refill the buffer if the record is not all in it, mark
; its end (3E0h), and jump to its handler in the current pass's table (3D0h).
DISPATCH_RECORD:	mov	cx, word ptr ds:[INPUT_BUFFER_END]	;@057F0
	sub	cx, si	;@057F4
	cmp	cx, ax	;@057F6
	jb	REFILL_DISPATCH	;@057F8
	mov	di, si	;@057FA
	add	di, ax	;@057FC
	dec	di	;@057FE
	mov	word ptr ds:[RECORD_END], di	;@057FF
	shr	bx, 1	;@05803
	jb	RECORD_32BIT	;@05805
	mov	word ptr ds:[RECORD_IS_32BIT], 0	;@05807
; DISPATCH_HANDLER: jump to the handler of record type BX (a word index) in the current pass's table.
DISPATCH_HANDLER:	shl	bx, 1	;@0580D
	add	bx, word ptr ds:[PASS_RECORD_TABLE]	;@0580F
	jmp	word ptr cs:[bx]	;@05813
; BAD_RECORD_LENGTH: a record whose length is above 2300h ("Bad object file").
BAD_RECORD_LENGTH:	call	BAD_OBJECT	;@05816

; RECORD_32BIT: an odd record type (the 32-bit form of a record; RECORD_IS_32BIT set): F1h
; (library end) goes to STOP_RECORDS, which ends the reading of the file; under USE32_PROCESSING
; the record goes to its handler, otherwise "32-bit record encountered" is fatal.
RECORD_32BIT:	mov	word ptr ds:[RECORD_IS_32BIT], 1	;@05819
	cmp	bx, 78h	;@0581F
	je	STOP_RECORDS	;@05822
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@05824
	jne	DISPATCH_HANDLER	;@05829
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@0582B
	xor	cx, cx	;@05831
	push	cx	;@05833
	mov	ax, M_RECORD_32BIT	;@05834
	push	ax	;@05837
	call	FATAL	;@05838

; STOP_RECORDS: handler for A6h, A8h, AAh (old Intel library records) and F1h (library end,
; from RECORD_32BIT): return from READ_MODULE, which ends the reading of the file (PROCESS_FILES
; then closes it) (formerly IGNORE_RECORD).
STOP_RECORDS:	ret	;@0583B

; the pass-1 handlers of the object records, by record type / 2 (80h THEADR at 40h ...)
PASS1_RECORDS	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD	;@0583C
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
PASS2_RECORDS	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD	;@0593C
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

; ALLOC_SEGMENT_ENTRY: a new segment: a cleared SEGMENT_ENTRY (pool 77Ch) with SG_FRAME
; (SG_GROUP_NAME: no group), SG_PUBLICS and SG_NEXT_COMBINED FFFFh, kept in LAST_SEGMENT_ENTRY,
; and the parallel cleared SEGDEF_ENTRY (pool 774h). Returns DI, ES = the SEGDEF pool.
; TABLE_OVERFLOW when a pool is full.
ALLOC_SEGMENT_ENTRY:	push	cx	;@05A3C
	mov	cx, 0Ah	;@05A3D
	mov	di, cx	;@05A40
	push	di	;@05A42
	mov	di, 77Ch	;@05A43
	call	POOL_ALLOC	;@05A46
	jae	@@1	;@05A49
	call	TABLE_OVERFLOW	;@05A4B
@@1:	mov	word ptr ds:[LAST_SEGMENT_ENTRY], di	;@05A4E
	push	di	;@05A52
	xor	ax, ax	;@05A53
	cld	;@05A55
	rep stosb	;@05A56
	pop	di	;@05A58
	dec	word ptr es:[di]	;@05A59
	dec	word ptr es:[di+SG_PUBLICS]	;@05A5C
	dec	word ptr es:[di+SG_NEXT_COMBINED]	;@05A60
	mov	cx, 0Ah	;@05A64
	mov	di, cx	;@05A67
	push	di	;@05A69
	mov	di, 774h	;@05A6A
	call	POOL_ALLOC	;@05A6D
	jae	@@2	;@05A70
	call	TABLE_OVERFLOW	;@05A72
@@2:	push	di	;@05A75
	xor	ax, ax	;@05A76
	cld	;@05A78
	rep stosb	;@05A79
	pop	di	;@05A7B
	pop	cx	;@05A7C
	ret	;@05A7D

; ADD_SCALED: AX plus DX times 2 (times 8 plus 2 for a new executable, [17h]); carry in DX.
ADD_SCALED:	shl	dx, 1	;@05A7E
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@05A80
	je	@@1	;@05A85
	shl	dx, 1	;@05A87
	shl	dx, 1	;@05A89
	add	dx, 2	;@05A8B
@@1:	add	ax, dx	;@05A8E
	mov	dx, 0	;@05A90
	adc	dx, dx	;@05A93
	ret	;@05A95
; DEFINE_EXEINFO_SYMBOLS: (a phase of LINK) look up __SEGTABLE__, __SEGTABEND__,
; __EXENAME__ and __EXEDATE__ (FIND_NAME; their symbol entries in SEGTABLE_NAME..EXEDATE_NAME,
; values 1/2/4/8 in OVERLAY_PUBLICS_FOUND). If any is found, make an 18h-byte module record named
; OVRINFO and a segment _EXEINFO_ of class OVRINFO (ACBP 68h) in it, kept in EXEINFO_SEGMENT, and
; define each found symbol in that segment and module (SYF_EXTERNAL cleared) (formerly FIND_SEGTABLE_NAMES).
DEFINE_EXEINFO_SYMBOLS:	mov	word ptr ds:[OVERLAY_PUBLICS_FOUND], 0	;@05A96
	mov	si, 77h	;@05A9C
	mov	ah, 0	;@05A9F
	mov	word ptr ds:[HASH_NAME_SEGMENT], 197h	;@05AA1
	call	FIND_NAME	;@05AA7
	mov	word ptr ds:[SEGTABLE_NAME], bx	;@05AAA
	jb	@@1	;@05AAE
	or	word ptr ds:[OVERLAY_PUBLICS_FOUND], 1	;@05AB0
@@1:	mov	si, 84h	;@05AB5
	mov	ah, 0	;@05AB8
	mov	word ptr ds:[HASH_NAME_SEGMENT], 197h	;@05ABA
	call	FIND_NAME	;@05AC0
	mov	word ptr ds:[SEGTABEND_NAME], bx	;@05AC3
	jb	@@2	;@05AC7
	or	word ptr ds:[OVERLAY_PUBLICS_FOUND], 2	;@05AC9
@@2:	mov	si, 9Eh	;@05ACE
	mov	ah, 0	;@05AD1
	mov	word ptr ds:[HASH_NAME_SEGMENT], 197h	;@05AD3
	call	FIND_NAME	;@05AD9
	mov	word ptr ds:[EXENAME_NAME], bx	;@05ADC
	jb	@@3	;@05AE0
	or	word ptr ds:[OVERLAY_PUBLICS_FOUND], 4	;@05AE2
@@3:	mov	si, 0AAh	;@05AE7
	mov	ah, 0	;@05AEA
	mov	word ptr ds:[HASH_NAME_SEGMENT], 197h	;@05AEC
	call	FIND_NAME	;@05AF2
	mov	word ptr ds:[EXEDATE_NAME], bx	;@05AF5
	jb	@@4	;@05AF9
	or	word ptr ds:[OVERLAY_PUBLICS_FOUND], 8	;@05AFB
@@4:	cmp	word ptr ds:[OVERLAY_PUBLICS_FOUND], 0	;@05B00
	jne	@@5	;@05B05
	jmp	@@11	;@05B07
@@5:	push	bx	;@05B0A
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]	;@05B0B
	les	di, dword ptr [bx+PL_FREE]	;@05B0F
	add	di, 18h	;@05B12
	cmp	di, word ptr [bx]	;@05B15
	jbe	@@6	;@05B17
	call	POOL_ALLOC_CHAIN	;@05B19
	pop	bx	;@05B1C
	jae	@@7	;@05B1D
	call	TABLE_OVERFLOW	;@05B1F
@@6:	xchg	word ptr [bx+PL_FREE], di	;@05B22
	pop	bx	;@05B25
@@7:	mov	dx, di	;@05B26
	mov	ax, word ptr ds:[OVRINFO_NAME]	;@05B28
	stosw	;@05B2B
	mov	ax, word ptr ds:[SEGDEF_TABLE_END]	;@05B2C
	stosw	;@05B2F
	mov	ax, word ptr ds:[EXTERN_TABLE_END]	;@05B30
	stosw	;@05B33
	mov	ax, word ptr ds:[MODULE_GROUPS_END]	;@05B34
	stosw	;@05B37
	mov	ax, word ptr ds:[DEBUG_SCOPE_TABLE_END]	;@05B38
	stosw	;@05B3B
	mov	ax, 1	;@05B3C
	stosw	;@05B3F
	mov	al, 0	;@05B40
	stosw	;@05B42
	stosw	;@05B43
	stosb	;@05B44
	mov	bx, word ptr ds:[EXEINFO_NAME]	;@05B45
	mov	ax, word ptr ds:[NAME_NUMBER_COUNTER]	;@05B49
	inc	ax	;@05B4C
	mov	word ptr ds:[NAME_NUMBER_COUNTER], ax	;@05B4D
	push	bx	;@05B50
	and	bx, 3	;@05B51
	shl	bx, 1	;@05B54
	shl	bx, 1	;@05B56
	shl	bx, 1	;@05B58
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@05B5A
	pop	bx	;@05B5E
	mov	word ptr es:[bx], ax	;@05B5F
	call	ALLOC_SEGMENT_ENTRY	;@05B62
	mov	word ptr es:[di], bx	;@05B65
	mov	ax, word ptr ds:[OVRINFO_NAME]	;@05B68
	mov	word ptr es:[di+SD_CLASS], ax	;@05B6B
	mov	byte ptr es:[di+SD_ACBP], 68h	;@05B6F
	mov	word ptr es:[di+SD_MODULE], dx	;@05B74
	mov	word ptr ds:[EXEINFO_SEGMENT], di	;@05B78
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 1	;@05B7C
	je	@@8	;@05B82
	mov	bx, word ptr ds:[SEGTABLE_NAME]	;@05B84
	call	@@12	;@05B88
@@8:	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 2	;@05B8B
	je	@@9	;@05B91
	mov	bx, word ptr ds:[SEGTABEND_NAME]	;@05B93
	call	@@12	;@05B97
@@9:	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 4	;@05B9A
	je	@@10	;@05BA0
	mov	bx, word ptr ds:[EXENAME_NAME]	;@05BA2
	call	@@12	;@05BA6
@@10:	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 8	;@05BA9
	je	@@11	;@05BAF
	mov	bx, word ptr ds:[EXEDATE_NAME]	;@05BB1
	call	@@12	;@05BB5
@@11:	ret	;@05BB8
@@12:	push	bx	;@05BB9
	and	bx, 3	;@05BBA
	shl	bx, 1	;@05BBD
	shl	bx, 1	;@05BBF
	shl	bx, 1	;@05BC1
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@05BC3
	pop	bx	;@05BC7
	mov	word ptr es:[bx], di	;@05BC8
	and	byte ptr es:[bx+SY_FLAGS], 0EFh	;@05BCB
	mov	word ptr es:[bx+SY_MODULE], dx	;@05BD0
	ret	;@05BD4

; FIND_SYMBOL_DEBUG_SCOPE: carry clear and ES:SI at the DEBUG_SCOPE_ENTRY (11h bytes, segment at
; 7AEh) of module [bp+FMS_MODULE] whose external slot holds symbol [bp+FMS_SYMBOL]; carry set when there is none.
FIND_SYMBOL_DEBUG_SCOPE:	push	bp	;@05BD5
	mov	bp, sp	;@05BD6
	push	bx	;@05BD8
	push	cx	;@05BD9
	push	di	;@05BDA
	mov	si, word ptr [bp+FMS_MODULE]	;@05BDB
	push	si	;@05BDE
	and	si, 3	;@05BDF
	shl	si, 1	;@05BE2
	shl	si, 1	;@05BE4
	shl	si, 1	;@05BE6
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@05BE8
	pop	si	;@05BEC
	mov	di, si	;@05BED
	and	di, 3	;@05BEF
	shl	di, 1	;@05BF2
	shl	di, 1	;@05BF4
	shl	di, 1	;@05BF6
	lea	di, [di+MODULE_POOLS]	;@05BF8
	xor	bx, bx	;@05BFC
	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;@05BFE
	mov	bx, word ptr cs:BUILTIN_NAMES[bx]	;@05C02
	add	bx, si	;@05C07
	mov	si, word ptr es:[si+MD_DEBUG_SCOPE_BASE]	;@05C09
	cmp	bx, word ptr [di+PL_FREE]	;@05C0D
	je	@@2	;@05C10
@@1:	mov	bx, word ptr es:[bx+MD_DEBUG_SCOPE_BASE]	;@05C12
	jmp	short @@4	;@05C16
@@2:	cmp	di, 764h	;@05C18
	ja	@@3	;@05C1C
	mov	bx, si	;@05C1E
	and	bx, 3	;@05C20
	inc	bx	;@05C23
	push	bx	;@05C24
	and	bx, 3	;@05C25
	shl	bx, 1	;@05C28
	shl	bx, 1	;@05C2A
	shl	bx, 1	;@05C2C
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@05C2E
	pop	bx	;@05C32
	jmp	@@1	;@05C33
@@3:	mov	bx, word ptr ds:[DEBUG_SCOPE_TABLE_END]	;@05C35
@@4:	cmp	si, bx	;@05C39
	jae	@@5	;@05C3B
	mov	es, word ptr ds:[DEBUG_SCOPE_TABLE_SEG]	;@05C3D
	mov	di, word ptr es:[si]	;@05C41
	mov	es, word ptr ds:[EXTERN_TABLE_SEG]	;@05C44
	mov	di, word ptr es:[di]	;@05C48
	cmp	di, word ptr [bp+FMS_SYMBOL]	;@05C4B
	je	@@6	;@05C4E
	add	si, 11h	;@05C50
	jmp	@@4	;@05C53
@@5:	stc	;@05C55
	jmp	short @@7	;@05C56
@@6:	mov	es, word ptr ds:[DEBUG_SCOPE_TABLE_SEG]	;@05C58
	clc	;@05C5C
@@7:	pop	di	;@05C5D
	pop	cx	;@05C5E
	pop	bx	;@05C5F
	mov	sp, bp	;@05C60
	pop	bp	;@05C62
	ret	4	;@05C63

; RESOLVE_COMMUNALS: resolve a communal symbol from its COMMUNAL_RECs of linked modules: far/near,
; the largest (a tie goes to the one later in the list); typed, the last in the list, the first
; module to define it (the list is pushed at its head); keep its size and module in the symbol and link the symbol into its segment's
; publics; fold the debug counts of an external's DEBUG_SCOPE_ENTRY into its module.  Warns
; "%s conflicts with module %s" when two linked modules' definitions disagree: a far/near kind
; that differs from the one chosen so far (it then returns without resolving the symbol), or
; typed communals of different sizes (it warns and goes on).
RESOLVE_COMMUNALS:	push	bp	;@05C66
	mov	bp, sp	;@05C67
	sub	sp, 90h	;@05C69
	push	si	;@05C6D
	push	di	;@05C6E
	xor	ax, ax	;@05C6F
	mov	word ptr [bp+CC_SIZE_LOW], ax	;@05C71
	mov	word ptr [bp+CC_SIZE_HIGH], ax	;@05C75
	mov	word ptr [bp+CC_BEST_WORD_A], ax	;@05C78
	dec	ax	;@05C7B
	mov	word ptr [bp+CC_MODULE], ax	;@05C7C
	mov	ax, word ptr es:[di]	;@05C7F
	mov	word ptr [bp+CC_KIND], ax	;@05C82
	mov	si, word ptr es:[di+SY_COMMUNAL_LIST]	;@05C85
@@1:	cmp	si, -1	;@05C89
	jae	@@6	;@05C8C
	mov	es, word ptr ds:[COMMUNAL_LIST_SEG]	;@05C8E
	mov	ax, word ptr es:[si+CM_RELOC_COUNT]	;@05C92
	mov	word ptr [bp+CC_ENTRY_WORD_A], ax	;@05C96
	mov	ax, word ptr es:[si+CM_SIZE]	;@05C99
	mov	bx, word ptr es:[si+CM_MODULE]	;@05C9D
	mov	cx, word ptr es:[si+CM_SIZE+2]	;@05CA1
	mov	dx, word ptr es:[si+CM_SEGMENT]	;@05CA5
	mov	si, word ptr es:[si]	;@05CA9
	push	bx	;@05CAC
	and	bx, 3	;@05CAD
	shl	bx, 1	;@05CB0
	shl	bx, 1	;@05CB2
	shl	bx, 1	;@05CB4
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@05CB6
	pop	bx	;@05CBA
	cmp	word ptr es:[bx+MD_LINK_ORDER], 2	;@05CBB
	jb	@@1	;@05CC0
	cmp	word ptr [bp+CC_KIND], -2	;@05CC2
	jb	@@4	;@05CC6
	cmp	dx, word ptr [bp+CC_KIND]	;@05CC8
	je	@@2	;@05CCB
	jmp	@@17	;@05CCD
@@2:	cmp	cx, word ptr [bp+CC_SIZE_HIGH]	;@05CD0
	jb	@@1	;@05CD3
	jne	@@3	;@05CD5
	cmp	ax, word ptr [bp+CC_SIZE_LOW]	;@05CD7
	jb	@@1	;@05CDB
@@3:	mov	word ptr [bp+CC_SIZE_LOW], ax	;@05CDD
	mov	word ptr [bp+CC_MODULE], bx	;@05CE1
	mov	word ptr [bp+CC_SIZE_HIGH], cx	;@05CE4
	mov	ax, word ptr [bp+CC_ENTRY_WORD_A]	;@05CE7
	mov	word ptr [bp+CC_BEST_WORD_A], ax	;@05CEA
	mov	word ptr [bp+CC_KIND], dx	;@05CED
	jmp	@@1	;@05CF0
@@4:	cmp	word ptr [bp+CC_MODULE], -1	;@05CF2
	je	@@3	;@05CF6
	cmp	ax, word ptr [bp+CC_SIZE_LOW]	;@05CF8
	jne	@@5	;@05CFC
	cmp	cx, word ptr [bp+CC_SIZE_HIGH]	;@05CFE
	jne	@@5	;@05D01
	jmp	@@3	;@05D03
@@5:	call	@@19	;@05D05
	jmp	@@3	;@05D08
@@6:	cmp	word ptr [bp+CC_MODULE], -1	;@05D0A
	jne	@@7	;@05D0E
	jmp	@@16	;@05D10
@@7:	push	di	;@05D13
	and	di, 3	;@05D14
	shl	di, 1	;@05D17
	shl	di, 1	;@05D19
	shl	di, 1	;@05D1B
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@05D1D
	pop	di	;@05D21
	mov	ax, word ptr [bp+CC_SIZE_LOW]	;@05D22
	mov	word ptr es:[di+SY_COMMUNAL_SIZE], ax	;@05D26
	mov	ax, word ptr [bp+CC_SIZE_HIGH]	;@05D2A
	mov	word ptr es:[di+SY_COMMUNAL_SIZE+2], ax	;@05D2D
	mov	bx, word ptr [bp+CC_MODULE]	;@05D31
	mov	word ptr es:[di+SY_MODULE], bx	;@05D34
	mov	si, word ptr [bp+CC_KIND]	;@05D38
	mov	word ptr es:[di], si	;@05D3B
	mov	word ptr es:[di+SY_NEXT_IN_SEGMENT], 0FFFFh	;@05D3E
	cmp	si, -2	;@05D44
	jb	@@8	;@05D47
	jmp	@@16	;@05D49
@@8:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@05D4C
	mov	cx, word ptr es:[si+SG_PUBLICS]	;@05D50
	cmp	cx, -1	;@05D54
	je	@@9	;@05D57
	mov	cx, di	;@05D59
	xchg	word ptr es:[si+SG_PUBLICS], cx	;@05D5B
	push	di	;@05D5F
	and	di, 3	;@05D60
	shl	di, 1	;@05D63
	shl	di, 1	;@05D65
	shl	di, 1	;@05D67
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@05D69
	pop	di	;@05D6D
	mov	word ptr es:[di+SY_NEXT_IN_SEGMENT], cx	;@05D6E
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@05D72
@@9:	mov	cx, word ptr [bp+CC_BEST_WORD_A]	;@05D76
	add	word ptr es:[si+SG_FIXUP_COUNT], cx	;@05D79
	add	word ptr ds:[EXE_RELOC_COUNT], cx	;@05D7D
	mov	bx, word ptr [bp+CC_MODULE]	;@05D81
	push	bx	;@05D84
	and	bx, 3	;@05D85
	shl	bx, 1	;@05D88
	shl	bx, 1	;@05D8A
	shl	bx, 1	;@05D8C
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@05D8E
	pop	bx	;@05D92
	add	word ptr es:[bx+MD_RELOC_COUNT], cx	;@05D93
	push	di	;@05D97
	push	bx	;@05D98
	call	FIND_SYMBOL_DEBUG_SCOPE	;@05D99
	jae	@@10	;@05D9C
	jmp	@@16	;@05D9E
@@10:	mov	di, bx	;@05DA1
	mov	al, byte ptr es:[si+DSC_DEBUG_KIND]	;@05DA3
	mov	bx, word ptr es:[si+DSC_SOURCE_COUNT]	;@05DA7
	mov	cx, word ptr es:[si+DSC_LINE_COUNT]	;@05DAB
	mov	dx, word ptr es:[si+DSC_SYMBOL_COUNT]	;@05DAF
	push	word ptr es:[si+DSC_COVERAGE_SIZE]	;@05DB3
	push	word ptr es:[si+DSC_COVERAGE_COUNT]	;@05DB7
	push	word ptr es:[si+DSC_CORREL_COUNT]	;@05DBB
	push	word ptr es:[si+DSC_SCOPE_COUNT]	;@05DBF
	push	di	;@05DC3
	and	di, 3	;@05DC4
	shl	di, 1	;@05DC7
	shl	di, 1	;@05DC9
	shl	di, 1	;@05DCB
	mov	es, word ptr [di+MODULE_POOL_SEGMENTS]	;@05DCD
	pop	di	;@05DD1
	cmp	byte ptr es:[di+MD_DEBUG_KIND], 0	;@05DD2
	jne	@@11	;@05DD7
	mov	byte ptr es:[di+MD_DEBUG_KIND], al	;@05DD9
@@11:	add	word ptr es:[di+MD_SOURCE_FILES], bx	;@05DDD
	pop	bx	;@05DE1
	add	word ptr es:[di+MD_SCOPE_COUNT], bx	;@05DE2
	pop	bx	;@05DE6
	add	word ptr es:[di+MD_CORRELATIONS], bx	;@05DE7
	add	word ptr es:[di+MD_LINE_COUNT], cx	;@05DEB
	mov	ax, word ptr es:[di+MD_CORRELATIONS]	;@05DEF
	cmp	ax, word ptr ds:[MAX_MODULE_CORRELATIONS]	;@05DF3
	jbe	@@12	;@05DF7
	mov	word ptr ds:[MAX_MODULE_CORRELATIONS], ax	;@05DF9
@@12:	cmp	dx, word ptr ds:[MAX_MODULE_LOCALS]	;@05DFC
	jbe	@@13	;@05E00
	mov	word ptr ds:[MAX_MODULE_LOCALS], dx	;@05E02
@@13:	add	word ptr es:[di+MD_SYMBOL_COUNT], dx	;@05E06
	pop	dx	;@05E0A
	add	word ptr es:[di+MD_DEBUG_BLOCK_COUNT], dx	;@05E0B
	mov	dx, word ptr es:[di+MD_DEBUG_BLOCK_COUNT]	;@05E0F
	cmp	dx, word ptr ds:[MAX_COVERAGE_RECORDS]	;@05E13
	jbe	@@14	;@05E17
	mov	word ptr ds:[MAX_COVERAGE_RECORDS], dx	;@05E19
@@14:	pop	dx	;@05E1D
	add	word ptr es:[di+MD_EE_SIZE], dx	;@05E1E
	mov	dx, word ptr es:[di+MD_EE_SIZE]	;@05E22
	cmp	dx, word ptr ds:[MAX_COVERAGE_OFFSETS]	;@05E26
	jbe	@@15	;@05E2A
	mov	word ptr ds:[MAX_COVERAGE_OFFSETS], dx	;@05E2C
@@15:	mov	es, word ptr ds:[DEBUG_SCOPE_TABLE_SEG]	;@05E30
	mov	si, word ptr es:[si]	;@05E34
	mov	es, word ptr ds:[EXTERN_TABLE_SEG]	;@05E37
	mov	si, word ptr es:[si]	;@05E3B
	push	si	;@05E3E
	and	si, 3	;@05E3F
	shl	si, 1	;@05E42
	shl	si, 1	;@05E44
	shl	si, 1	;@05E46
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@05E48
	pop	si	;@05E4C
	mov	si, word ptr es:[si]	;@05E4D
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@05E50
	or	byte ptr es:[si+SG_MARK], 1	;@05E54
@@16:	pop	di	;@05E59
	pop	si	;@05E5A
	mov	sp, bp	;@05E5B
	pop	bp	;@05E5D
	ret	;@05E5E
@@17:	cmp	word ptr [bp+CC_MODULE], -1	;@05E5F
	jne	@@18	;@05E63
	jmp	@@2	;@05E65
@@18:	call	@@19	;@05E68
	jmp	@@16	;@05E6B
@@19:	push	ax	;@05E6D
	push	bx	;@05E6E
	push	cx	;@05E6F
	push	dx	;@05E70
	push	si	;@05E71
	push	di	;@05E72
	push	di	;@05E73
	push	di	;@05E74
	and	di, 3	;@05E75
	shl	di, 1	;@05E78
	shl	di, 1	;@05E7A
	shl	di, 1	;@05E7C
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@05E7E
	pop	di	;@05E82
	mov	si, word ptr es:[di+SY_NAME]	;@05E83
	push	si	;@05E87
	and	si, 3	;@05E88
	shl	si, 1	;@05E8B
	shl	si, 1	;@05E8D
	shl	si, 1	;@05E8F
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]	;@05E91
	pop	si	;@05E95
	cmp	byte ptr es:[si+NM_TEXT], 40h	;@05E96
	mov	di, 28h	;@05E9B
	je	@@20	;@05E9E
	call	COPY_NAME	;@05EA0
	jmp	short @@21	;@05EA3
@@20:	push	bx	;@05EA5
	call	DEMANGLE_NAME	;@05EA6
	pop	bx	;@05EA9
@@21:	mov	si, word ptr [bp+CC_MODULE]	;@05EAA
	push	si	;@05EAD
	and	si, 3	;@05EAE
	shl	si, 1	;@05EB1
	shl	si, 1	;@05EB3
	shl	si, 1	;@05EB5
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@05EB7
	pop	si	;@05EBB
	mov	si, word ptr es:[si]	;@05EBC
	mov	di, 78h	;@05EBF
	call	COPY_NAME	;@05EC2
	push	bx	;@05EC5
	mov	ds, word ptr cs:DATA_SEGMENT	;@05EC6
	push	ds	;@05ECB
	mov	ax, 78h	;@05ECC
	push	ax	;@05ECF
	push	cs	;@05ED0
	mov	ax, offset BUILTIN_NAMES+6	;@05ED1
	push	ax	;@05ED4
	call	far ptr STRING_APPEND	;@05ED5
	pop	bx	;@05EDA
	push	bx	;@05EDB
	push	ss	;@05EDC
	lea	ax, [bp+CC_NAME_BUFFER]	;@05EDD
	push	ax	;@05EE1
	push	bx	;@05EE2
	and	bx, 3	;@05EE3
	shl	bx, 1	;@05EE6
	shl	bx, 1	;@05EE8
	shl	bx, 1	;@05EEA
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@05EEC
	pop	bx	;@05EF0
	mov	si, word ptr es:[bx]	;@05EF1
	push	si	;@05EF4
	and	si, 3	;@05EF5
	shl	si, 1	;@05EF8
	shl	si, 1	;@05EFA
	shl	si, 1	;@05EFC
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]	;@05EFE
	pop	si	;@05F02
	inc	si	;@05F03
	inc	si	;@05F04
	push	es	;@05F05
	push	si	;@05F06
	call	PSTRING_TO_ASCIZ	;@05F07
	push	ds	;@05F0A
	mov	ax, 78h	;@05F0B
	push	ax	;@05F0E
	push	ss	;@05F0F
	lea	ax, [bp+CC_NAME_BUFFER]	;@05F10
	push	ax	;@05F14
	call	far ptr STRING_APPEND	;@05F15
	push	ds	;@05F1A
	mov	ax, 78h	;@05F1B
	push	ax	;@05F1E
	push	ds	;@05F1F
	mov	ax, 28h	;@05F20
	push	ax	;@05F23
	mov	cx, 8	;@05F24
	push	cx	;@05F27
	mov	ax, M_CONFLICTS_WITH_MODULE	;@05F28
	push	ax	;@05F2B
	call	WARNING	;@05F2C
	pop	bx	;@05F2F
	pop	di	;@05F30
	pop	di	;@05F31
	pop	si	;@05F32
	pop	dx	;@05F33
	pop	cx	;@05F34
	pop	bx	;@05F35
	pop	ax	;@05F36
	ret	;@05F37

; ALLOCATE_COMMUNAL: give the communal symbol DI its place (after RESOLVE_COMMUNALS; nothing,
; SYF_COMMUNAL kept, when SY_MODULE is then FFFFh). Far (SY_SEGMENT FFFEh): new FAR_BSS
; segments _COMDEF_xx_ (letters from COMDEF_NAME_COUNTER, no group) of up to 64K each (ACBP 60h,
; then 20h), added to the sort list; the symbol at offset 0 of the first. Near (FFFFh): the end
; of the _COMDEF_ segment in DGROUP (class BSS, ACBP 48h, made once, NEAR_COMDEF_SEGMENT, added to
; the sort list); any other SY_SEGMENT: the end of that segment; the segment grows by the size,
; and the near one reaching 64K (not USE32_PROCESSING) gives "Common segment exceeds 64K" once.
; Clears SYF_COMMUNAL when placed (formerly COMMON_TOO_BIG).
ALLOCATE_COMMUNAL:	push	bp	;@05F38
	mov	bp, sp	;@05F39
	sub	sp, 0Ah	;@05F3B
	mov	word ptr [bp+CTB_FIRST_SEGMENT], 0FFFFh	;@05F3E
	push	ax	;@05F43
	push	bx	;@05F44
	push	cx	;@05F45
	push	dx	;@05F46
	push	si	;@05F47
	push	di	;@05F48
	call	RESOLVE_COMMUNALS	;@05F49
	mov	si, di	;@05F4C
	push	si	;@05F4E
	and	si, 3	;@05F4F
	shl	si, 1	;@05F52
	shl	si, 1	;@05F54
	shl	si, 1	;@05F56
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@05F58
	pop	si	;@05F5C
	mov	ax, word ptr es:[si+SY_MODULE]	;@05F5D
	mov	word ptr [bp+CTB_MODULE], ax	;@05F61
	cmp	ax, 0FFFFh	;@05F64
	jne	@@1	;@05F67
	jmp	@@12	;@05F69
@@1:	mov	ax, word ptr es:[si+SY_COMMUNAL_SIZE]	;@05F6C
	mov	word ptr [bp+CTB_SIZE_LOW], ax	;@05F70
	mov	ax, word ptr es:[si+SY_COMMUNAL_SIZE+2]	;@05F73
	mov	word ptr [bp+CTB_SIZE_HIGH], ax	;@05F77
	mov	di, word ptr es:[si]	;@05F7A
	mov	word ptr [bp+CTB_KIND], di	;@05F7D
	cmp	di, -2	;@05F80
	jae	@@2	;@05F83
	jmp	@@10	;@05F85
@@2:	jne	@@8	;@05F88
	mov	dx, word ptr [bp+CTB_SIZE_HIGH]	;@05F8A
	mov	ax, word ptr [bp+CTB_SIZE_LOW]	;@05F8D
	mov	cx, 60h	;@05F90
	jmp	short @@5	;@05F93
@@3:	cmp	dx, 1	;@05F95
	jb	@@7	;@05F98
	ja	@@4	;@05F9A
	cmp	ax, 0	;@05F9C
	je	@@7	;@05F9F
@@4:	push	dx	;@05FA1
	push	ax	;@05FA2
	mov	dx, 1	;@05FA3
	xor	ax, ax	;@05FA6
	call	@@14	;@05FA8
	mov	cx, 20h	;@05FAB
	pop	ax	;@05FAE
	pop	dx	;@05FAF
	sub	ax, 0	;@05FB0
	sbb	dx, 1	;@05FB3
	jmp	short @@5	;@05FB6
@@5:	cmp	dx, 0	;@05FB8
	ja	@@3	;@05FBB
	cmp	ax, 0	;@05FBD
	jne	@@3	;@05FC0
@@6:	xor	ax, ax	;@05FC2
	push	si	;@05FC4
	and	si, 3	;@05FC5
	shl	si, 1	;@05FC8
	shl	si, 1	;@05FCA
	shl	si, 1	;@05FCC
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@05FCE
	pop	si	;@05FD2
	mov	word ptr es:[si+SY_COMMUNAL_SIZE+2], ax	;@05FD3
	mov	word ptr es:[si+SY_COMMUNAL_SIZE], ax	;@05FD7
	mov	ax, word ptr [bp+CTB_FIRST_SEGMENT]	;@05FDB
	mov	word ptr es:[si], ax	;@05FDE
	and	byte ptr es:[si+SY_FLAGS], 0F7h	;@05FE1
	jmp	@@12	;@05FE6
@@7:	call	@@14	;@05FE9
	jmp	@@6	;@05FEC
@@8:	mov	di, word ptr ds:[NEAR_COMDEF_SEGMENT]	;@05FEE
	cmp	di, -1	;@05FF2
	jne	@@10	;@05FF5
	call	ALLOC_SEGMENT_ENTRY	;@05FF7
	mov	word ptr ds:[NEAR_COMDEF_SEGMENT], di	;@05FFA
	mov	ax, word ptr ds:[COMDEF_NAME]	;@05FFE
	mov	word ptr es:[di], ax	;@06001
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06004
	mov	ax, word ptr ds:[DGROUP_NAME]	;@06008
	mov	word ptr es:[di], ax	;@0600B
	mov	dx, word ptr ds:[BSS_NAME]	;@0600E
	mov	al, 48h	;@06012
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06014
	mov	byte ptr es:[di+SD_ACBP], al	;@06018
	mov	word ptr es:[di+SD_CLASS], dx	;@0601C
	mov	ax, word ptr [bp+CTB_MODULE]	;@06020
	mov	word ptr es:[di+SD_MODULE], ax	;@06023
	xchg	ax, di	;@06027
	push	ax	;@06028
	mov	di, 2	;@06029
	push	di	;@0602C
	mov	di, 7BCh	;@0602D
	call	POOL_ALLOC	;@06030
	jae	@@9	;@06033
	call	TABLE_OVERFLOW	;@06035
@@9:	pop	ax	;@06038
	mov	word ptr es:[di], ax	;@06039
	xchg	ax, di	;@0603C
@@10:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0603D
	mov	ax, word ptr es:[di+SD_LENGTH]	;@06041
	push	ax	;@06045
	add	ax, word ptr [bp+CTB_SIZE_LOW]	;@06046
	mov	word ptr es:[di+SD_LENGTH], ax	;@06049
	mov	al, byte ptr es:[di+SD_LENGTH_HI]	;@0604D
	mov	ah, 0	;@06051
	push	ax	;@06053
	adc	ax, word ptr [bp+CTB_SIZE_HIGH]	;@06054
	mov	byte ptr es:[di+SD_LENGTH_HI], al	;@06057
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@0605B
	jne	@@11	;@06060
	cmp	ax, 0	;@06062
	jne	@@13	;@06065
@@11:	push	si	;@06067
	and	si, 3	;@06068
	shl	si, 1	;@0606B
	shl	si, 1	;@0606D
	shl	si, 1	;@0606F
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@06071
	pop	si	;@06075
	pop	word ptr es:[si+SY_COMMUNAL_SIZE+2]	;@06076
	pop	word ptr es:[si+SY_COMMUNAL_SIZE]	;@0607A
	mov	word ptr es:[si], di	;@0607E
	and	byte ptr es:[si+SY_FLAGS], 0F7h	;@06081
@@12:	pop	di	;@06086
	pop	si	;@06087
	pop	dx	;@06088
	pop	cx	;@06089
	pop	bx	;@0608A
	pop	ax	;@0608B
	mov	sp, bp	;@0608C
	pop	bp	;@0608E
	ret	;@0608F
@@13:	cmp	word ptr [bp+CTB_KIND], -1	;@06090
	jne	@@11	;@06094
	cmp	word ptr ds:[COMMON_OVER_64K_REPORTED], -1	;@06096
	jne	@@11	;@0609B
	mov	word ptr ds:[COMMON_OVER_64K_REPORTED], 1	;@0609D
	push	ax	;@060A3
	push	bx	;@060A4
	push	cx	;@060A5
	push	dx	;@060A6
	push	si	;@060A7
	push	di	;@060A8
	xor	ax, ax	;@060A9
	push	ax	;@060AB
	mov	ax, M_COMMON_OVER_64K	;@060AC
	push	ax	;@060AF
	call	ERROR	;@060B0
	pop	di	;@060B3
	pop	si	;@060B4
	pop	dx	;@060B5
	pop	cx	;@060B6
	pop	bx	;@060B7
	pop	ax	;@060B8
	jmp	@@11	;@060B9
@@14:	push	cx	;@060BB
	push	dx	;@060BC
	push	ax	;@060BD
	push	cx	;@060BE
	mov	ax, word ptr ds:[COMDEF_NAME_COUNTER]	;@060BF
	inc	ax	;@060C2
	mov	word ptr ds:[COMDEF_NAME_COUNTER], ax	;@060C3
	mov	dl, 1Ah	;@060C6
	div	dl	;@060C8
	add	ax, 4141h	;@060CA
	push	si	;@060CD
	mov	si, 440h	;@060CE
	mov	byte ptr [si], 0Bh	;@060D1
	mov	word ptr [si+1], 435Fh	;@060D4
	mov	word ptr [si+3], 4D4Fh	;@060D9
	mov	word ptr [si+5], 4544h	;@060DE
	mov	word ptr [si+7], 5F46h	;@060E3
	mov	word ptr [si+9], ax	;@060E8
	mov	byte ptr [si+0Bh], 5Fh	;@060EB
	mov	ah, 80h	;@060EF
	mov	word ptr ds:[HASH_NAME_SEGMENT], ds	;@060F1
	call	HASH_NAME	;@060F5
	push	bx	;@060F8
	call	ALLOC_SEGMENT_ENTRY	;@060F9
	pop	bx	;@060FC
	mov	word ptr es:[di], bx	;@060FD
	mov	ax, word ptr ds:[NAME_NUMBER_COUNTER]	;@06100
	inc	ax	;@06103
	mov	word ptr ds:[NAME_NUMBER_COUNTER], ax	;@06104
	push	bx	;@06107
	and	bx, 3	;@06108
	shl	bx, 1	;@0610B
	shl	bx, 1	;@0610D
	shl	bx, 1	;@0610F
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@06111
	pop	bx	;@06115
	mov	word ptr es:[bx], ax	;@06116
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06119
	mov	word ptr es:[di], 0FFFFh	;@0611D
	pop	si	;@06122
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06123
	pop	cx	;@06127
	mov	byte ptr es:[di+SD_ACBP], cl	;@06128
	mov	dx, word ptr ds:[FAR_BSS_NAME]	;@0612C
	mov	word ptr es:[di+SD_CLASS], dx	;@06130
	mov	ax, word ptr [bp+CTB_MODULE]	;@06134
	mov	word ptr es:[di+SD_MODULE], ax	;@06137
	xchg	ax, di	;@0613B
	push	ax	;@0613C
	mov	di, 2	;@0613D
	push	di	;@06140
	mov	di, 7BCh	;@06141
	call	POOL_ALLOC	;@06144
	jae	@@15	;@06147
	call	TABLE_OVERFLOW	;@06149
@@15:	pop	ax	;@0614C
	mov	word ptr es:[di], ax	;@0614D
	xchg	ax, di	;@06150
	pop	ax	;@06151
	pop	dx	;@06152
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06153
	mov	word ptr es:[di+SD_LENGTH], ax	;@06157
	mov	byte ptr es:[di+SD_LENGTH_HI], dl	;@0615B
	cmp	word ptr [bp+CTB_FIRST_SEGMENT], -1	;@0615F
	jne	@@16	;@06163
	mov	word ptr [bp+CTB_FIRST_SEGMENT], di	;@06165
@@16:	pop	cx	;@06168
	ret	;@06169

; ALLOCATE_COMMUNALS: ALLOCATE_COMMUNAL for every communal symbol that is not local or
; external, in all four symbol pools (the link-order test is dead: SY_FLAGS is never just 1
; here); then empty and trim the communal record table (COMMUNAL_LIST_END, pool 7A4h) (formerly CHECK_COMMON_SIZES).
ALLOCATE_COMMUNALS:	push	ax	;@0616A
	push	bx	;@0616B
	push	cx	;@0616C
	push	dx	;@0616D
	push	si	;@0616E
	push	di	;@0616F
	xor	di, di	;@06170
	push	di	;@06172
	mov	bx, 754h	;@06173
@@1:	push	di	;@06176
	and	di, 3	;@06177
	shl	di, 1	;@0617A
	shl	di, 1	;@0617C
	shl	di, 1	;@0617E
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@06180
	pop	di	;@06184
	jmp	short @@5	;@06185
@@2:	test	byte ptr es:[di+SY_FLAGS], 14h	;@06187
	jne	@@4	;@0618C
	test	byte ptr es:[di+SY_FLAGS], 8	;@0618E
	je	@@4	;@06193
	push	bx	;@06195
	mov	bx, word ptr es:[di+SY_MODULE]	;@06196
	push	bx	;@0619A
	and	bx, 3	;@0619B
	shl	bx, 1	;@0619E
	shl	bx, 1	;@061A0
	shl	bx, 1	;@061A2
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@061A4
	pop	bx	;@061A8
	mov	ax, word ptr es:[bx+MD_LINK_ORDER]	;@061A9
	pop	bx	;@061AD
	push	di	;@061AE
	and	di, 3	;@061AF
	shl	di, 1	;@061B2
	shl	di, 1	;@061B4
	shl	di, 1	;@061B6
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@061B8
	pop	di	;@061BC
	cmp	ax, 2	;@061BD
	jae	@@3	;@061C0
	cmp	byte ptr es:[di+SY_FLAGS], 1	;@061C2
	je	@@4	;@061C7
@@3:	call	ALLOCATE_COMMUNAL	;@061C9
@@4:	add	di, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@061CC
@@5:	cmp	di, word ptr [bx+PL_FREE]	;@061D0
	jb	@@2	;@061D3
	cmp	bx, 764h	;@061D5
	ja	@@6	;@061D9
	add	bx, 8	;@061DB
	pop	di	;@061DE
	inc	di	;@061DF
	push	di	;@061E0
	jmp	@@1	;@061E1
@@6:	pop	ax	;@061E3
	mov	word ptr ds:[COMMUNAL_LIST_END], 0	;@061E4
	mov	di, 7A4h	;@061EA
	call	TRIM_TABLE	;@061ED
	pop	di	;@061F0
	pop	si	;@061F1
	pop	dx	;@061F2
	pop	cx	;@061F3
	pop	bx	;@061F4
	pop	ax	;@061F5
	ret	;@061F6

; PROCESS_MODULE: link module entry SI and, first, every module it needs, unless it is
; already done (MD_LINK_ORDER 2 or more). AX = running relocation total (adds MD_RELOC_COUNT),
; DX = running link order number. Marks it in progress (2), then for each of its extern slots
; sets SYF_REFERENCED in the symbol; a defined public's module (SY_MODULE) is processed in
; turn; in NE output an imported symbol gets IMP_REFERENCED = FFFFh. Then gives the module the
; next order number (DX+1 into MD_LINK_ORDER) and appends its segment entries to the sort list
; (pool 7BCh, SORT_LIST_SEG); DEBSYM/DEBTYP class segments are dropped instead (SD_ACBP FFh).
PROCESS_MODULE:	push	si	;@061F7
	and	si, 3	;@061F8
	shl	si, 1	;@061FB
	shl	si, 1	;@061FD
	shl	si, 1	;@061FF
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@06201
	pop	si	;@06205
	cmp	word ptr es:[si+MD_LINK_ORDER], 2	;@06206
	jb	@@1	;@0620B
	ret	;@0620D
@@1:	push	bp	;@0620E
	mov	bp, sp	;@0620F
	sub	sp, 2	;@06211
	push	bx	;@06214
	push	cx	;@06215
	push	di	;@06216
	mov	di, si	;@06217
	and	di, 3	;@06219
	shl	di, 1	;@0621C
	shl	di, 1	;@0621E
	shl	di, 1	;@06220
	lea	di, [di+MODULE_POOLS]	;@06222
	mov	word ptr es:[si+MD_LINK_ORDER], 2	;@06226
	push	si	;@0622C
	add	ax, word ptr es:[si+MD_RELOC_COUNT]	;@0622D
	cmp	si, word ptr ds:[CURRENT_MODULE_NUMBER]	;@06231
	jne	@@2	;@06235
	mov	cx, word ptr ds:[EXTERN_LIST_TAIL]	;@06237
	add	cx, 2	;@0623B
	mov	word ptr [bp+PM_NEXT_MODULE], 0FFFFh	;@0623E
	jmp	short @@3	;@06243
@@2:	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;@06245
	mov	bh, 0	;@06249
	mov	bx, word ptr cs:BUILTIN_NAMES[bx]	;@0624B
	push	si	;@06250
	add	si, bx	;@06251
	mov	word ptr [bp+PM_NEXT_MODULE], si	;@06253
	cmp	si, word ptr [di+PL_FREE]	;@06256
	pop	si	;@06259
	jae	@@6	;@0625A
	mov	cx, word ptr es:[bx+si+4]	;@0625C
@@3:	mov	bx, word ptr es:[si+MD_EXTERN_BASE]	;@06260
@@4:	cmp	bx, cx	;@06264
	jb	@@5	;@06266
	jmp	@@9	;@06268
@@5:	mov	es, word ptr ds:[EXTERN_TABLE_SEG]	;@0626B
	mov	si, word ptr es:[bx]	;@0626F
	push	si	;@06272
	and	si, 3	;@06273
	shl	si, 1	;@06276
	shl	si, 1	;@06278
	shl	si, 1	;@0627A
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@0627C
	pop	si	;@06280
	or	byte ptr es:[si+SY_FLAGS], 1	;@06281
	test	byte ptr es:[si+SY_FLAGS], 18h	;@06286
	jne	@@8	;@0628B
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0628D
	je	@@7	;@06292
	test	byte ptr es:[si+SY_FLAGS], 20h	;@06294
	je	@@7	;@06299
	mov	si, word ptr es:[si+SY_IMPORT]	;@0629B
	mov	es, word ptr ds:[IMPORT_TABLE_SEG]	;@0629F
	mov	word ptr es:[si+IMP_REFERENCED], 0FFFFh	;@062A3
	jmp	short @@8	;@062A9
@@6:	mov	bx, word ptr es:[si+MD_EXTERN_BASE]	;@062AB
	add	di, 8	;@062AF
	push	si	;@062B2
	and	si, 3	;@062B3
	inc	si	;@062B6
	push	si	;@062B7
	and	si, 3	;@062B8
	shl	si, 1	;@062BB
	shl	si, 1	;@062BD
	shl	si, 1	;@062BF
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@062C1
	pop	si	;@062C5
	mov	cx, word ptr es:[si+MD_EXTERN_BASE]	;@062C6
	mov	word ptr [bp+PM_NEXT_MODULE], si	;@062CA
	pop	si	;@062CD
	push	si	;@062CE
	and	si, 3	;@062CF
	shl	si, 1	;@062D2
	shl	si, 1	;@062D4
	shl	si, 1	;@062D6
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@062D8
	pop	si	;@062DC
	jmp	@@4	;@062DD
@@7:	mov	si, word ptr es:[si+SY_MODULE]	;@062DF
	call	PROCESS_MODULE	;@062E3
@@8:	add	bx, 2	;@062E6
	jmp	@@4	;@062E9
@@9:	pop	si	;@062EC
	push	si	;@062ED
	and	si, 3	;@062EE
	shl	si, 1	;@062F1
	shl	si, 1	;@062F3
	shl	si, 1	;@062F5
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@062F7
	pop	si	;@062FB
	inc	dx	;@062FC
	mov	word ptr es:[si+MD_LINK_ORDER], dx	;@062FD
	mov	bx, word ptr es:[si+MD_SEGMENT_BASE]	;@06301
	push	si	;@06305
	mov	si, word ptr [bp+PM_NEXT_MODULE]	;@06306
	cmp	si, -1	;@06309
	jne	@@10	;@0630C
	mov	cx, word ptr ds:[LAST_SEGMENT_ENTRY]	;@0630E
	add	cx, 0Ah	;@06312
	jmp	short @@11	;@06315
@@10:	push	si	;@06317
	and	si, 3	;@06318
	shl	si, 1	;@0631B
	shl	si, 1	;@0631D
	shl	si, 1	;@0631F
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@06321
	pop	si	;@06325
	mov	cx, word ptr es:[si+MD_SEGMENT_BASE]	;@06326
@@11:	pop	si	;@0632A
@@12:	cmp	bx, cx	;@0632B
	jae	@@16	;@0632D
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0632F
	push	ax	;@06333
	mov	ax, word ptr es:[bx+SD_CLASS]	;@06334
	cmp	ax, word ptr ds:[DEBSYM_NAME]	;@06338
	je	@@15	;@0633C
	cmp	ax, word ptr ds:[DEBTYP_NAME]	;@0633E
	je	@@15	;@06342
	pop	ax	;@06344
	mov	di, 2	;@06345
	push	di	;@06348
	mov	di, 7BCh	;@06349
	call	POOL_ALLOC	;@0634C
	jae	@@13	;@0634F
	call	TABLE_OVERFLOW	;@06351
@@13:	mov	word ptr es:[di], bx	;@06354
@@14:	add	bx, 0Ah	;@06357
	jmp	@@12	;@0635A
@@15:	pop	ax	;@0635C
	mov	byte ptr es:[bx+SD_ACBP], 0FFh	;@0635D
	jmp	@@14	;@06362
@@16:	pop	di	;@06364
	pop	cx	;@06365
	pop	bx	;@06366
	mov	sp, bp	;@06367
	pop	bp	;@06369
	ret	;@0636A

; PROCESS_MODULES: (a phase of LINK) PROCESS_MODULE the start module (START_MODULE; in NE
; output not when it is an unneeded library module, MD_LINK_ORDER 1), then every module entry
; still at MD_LINK_ORDER 0, up to LAST_MODULE_ENTRY. Stores the last order number in
; MODULE_ORDER_COUNTER and the relocation total in EXE_RELOC_COUNT, then calls ALLOCATE_COMMUNALS.
PROCESS_MODULES:	xor	ax, ax	;@0636B
	mov	dx, 2	;@0636D
	mov	si, word ptr ds:[START_MODULE]	;@06370
	cmp	si, -1	;@06374
	je	@@2	;@06377
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@06379
	jne	@@1	;@0637E
	push	si	;@06380
	and	si, 3	;@06381
	shl	si, 1	;@06384
	shl	si, 1	;@06386
	shl	si, 1	;@06388
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@0638A
	pop	si	;@0638E
	cmp	word ptr es:[si+MD_LINK_ORDER], 1	;@0638F
	je	@@2	;@06394
@@1:	call	PROCESS_MODULE	;@06396
@@2:	push	di	;@06399
	xor	si, si	;@0639A
	push	si	;@0639C
	mov	di, 734h	;@0639D
	push	si	;@063A0
	and	si, 3	;@063A1
	shl	si, 1	;@063A4
	shl	si, 1	;@063A6
	shl	si, 1	;@063A8
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@063AA
	pop	si	;@063AE
@@3:	cmp	word ptr es:[si+MD_LINK_ORDER], 0	;@063AF
	jne	@@4	;@063B4
	call	PROCESS_MODULE	;@063B6
@@4:	cmp	si, word ptr ds:[LAST_MODULE_ENTRY]	;@063B9
	je	@@7	;@063BD
	push	si	;@063BF
	and	si, 3	;@063C0
	shl	si, 1	;@063C3
	shl	si, 1	;@063C5
	shl	si, 1	;@063C7
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@063C9
	pop	si	;@063CD
	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;@063CE
	mov	bh, 0	;@063D2
	add	si, word ptr cs:BUILTIN_NAMES[bx]	;@063D4
	cmp	si, word ptr [di+PL_FREE]	;@063D9
	jae	@@5	;@063DC
	push	si	;@063DE
	add	si, 38h	;@063DF
	cmp	si, -80h	;@063E2
	pop	si	;@063E5
	jb	@@3	;@063E6
@@5:	cmp	di, 744h	;@063E8
	jbe	@@6	;@063EC
	jmp	short @@7	;@063EE
@@6:	add	di, 8	;@063F0
	and	si, 3	;@063F3
	inc	si	;@063F6
	push	si	;@063F7
	and	si, 3	;@063F8
	shl	si, 1	;@063FB
	shl	si, 1	;@063FD
	shl	si, 1	;@063FF
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@06401
	pop	si	;@06405
	jmp	@@3	;@06406
@@7:	add	sp, 2	;@06408
	pop	di	;@0640B
	mov	word ptr ds:[MODULE_ORDER_COUNTER], dx	;@0640C
	mov	word ptr ds:[EXE_RELOC_COUNT], ax	;@06410
	call	ALLOCATE_COMMUNALS	;@06413
	ret	;@06416
; CHECK_OVR_PREPARE: (a phase of LINK, with overlays) look up `__OvrPrepare`; when it is a
; defined public whose module is not linked yet (MD_LINK_ORDER below 2), link that module
; (PROCESS_MODULE), updating MODULE_ORDER_COUNTER and adding to EXE_RELOC_COUNT.
CHECK_OVR_PREPARE:	mov	si, 0B6h	;@06417
	mov	ah, 0	;@0641A
	mov	word ptr ds:[HASH_NAME_SEGMENT], 197h	;@0641C
	call	FIND_NAME	;@06422
	jb	@@1	;@06425
	push	bx	;@06427
	and	bx, 3	;@06428
	shl	bx, 1	;@0642B
	shl	bx, 1	;@0642D
	shl	bx, 1	;@0642F
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@06431
	pop	bx	;@06435
	test	byte ptr es:[bx+SY_FLAGS], 18h	;@06436
	jne	@@1	;@0643B
	mov	bx, word ptr es:[bx+SY_MODULE]	;@0643D
	push	bx	;@06441
	and	bx, 3	;@06442
	shl	bx, 1	;@06445
	shl	bx, 1	;@06447
	shl	bx, 1	;@06449
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@0644B
	pop	bx	;@0644F
	cmp	word ptr es:[bx+MD_LINK_ORDER], 2	;@06450
	jae	@@1	;@06455
	mov	dx, word ptr ds:[MODULE_ORDER_COUNTER]	;@06457
	mov	si, bx	;@0645B
	xor	ax, ax	;@0645D
	call	PROCESS_MODULE	;@0645F
	mov	word ptr ds:[MODULE_ORDER_COUNTER], dx	;@06462
	add	word ptr ds:[EXE_RELOC_COUNT], ax	;@06466
@@1:	ret	;@0646A

; COMPARE_SEGMENT_ORDER: the SORT comparison LINK uses on the segment list (SORT_LIST_SEG)
; after LINK_COMBINED_SEGMENTS: carry set when segment SI sorts before DI (SORT reads only
; carry); ES left at SORT_LIST_SEG. Absolute segments (SD_ACBP align bits 0) come first, then
; by class (SD_CLASS): class FFFFh first; with overlays the OVYDATA_NAME and then
; OVERLAY_CLASS_NAME classes last; with DOSSEG (DOSSEG_ORDER) classes ending in CODE first
; (ENDCODE last of them), STACK last, other DGROUP segments after non-DGROUP ones, BEGDATA
; first and BSS last (two classes of one such kind are not ordered); otherwise by the number
; STORE_NAME_PAIR gave the class name. In one class: by the segment name's number, then the
; DOSSEG _TEXT segment (DOSSEG_TEXT_SEGMENT) first, then entry order (formerly COMPARE_BY_FRAME).
COMPARE_SEGMENT_ORDER:	push	bx	;@0646B
	push	ax	;@0646C
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0646D
	test	byte ptr es:[si+SD_ACBP], 0E0h	;@06471
	je	@@1	;@06476
	test	byte ptr es:[di+SD_ACBP], 0E0h	;@06478
	je	@@2	;@0647D
	mov	bx, word ptr es:[di+SD_CLASS]	;@0647F
	mov	ax, word ptr es:[si+SD_CLASS]	;@06483
	cmp	ax, bx	;@06487
	je	@@3	;@06489
	cmp	ax, 0FFFFh	;@0648B
	je	@@1	;@0648E
	cmp	bx, -1	;@06490
	je	@@2	;@06493
	cmp	byte ptr ds:[OVERLAYS_PRESENT], 0	;@06495
	je	@@7	;@0649A
	cmp	ax, word ptr ds:[OVERLAY_CLASS_NAME]	;@0649C
	je	@@2	;@064A0
	cmp	bx, word ptr ds:[OVERLAY_CLASS_NAME]	;@064A2
	je	@@1	;@064A6
	cmp	ax, word ptr ds:[OVYDATA_NAME]	;@064A8
	je	@@2	;@064AC
	cmp	bx, word ptr ds:[OVYDATA_NAME]	;@064AE
	jne	@@7	;@064B2
@@1:	stc	;@064B4
	jmp	short @@6	;@064B5
@@2:	clc	;@064B7
	jmp	short @@6	;@064B8
@@3:	mov	ax, word ptr es:[si]	;@064BA
	cmp	ax, word ptr es:[di]	;@064BD
	je	@@4	;@064C0
	push	ax	;@064C2
	mov	bx, word ptr es:[di]	;@064C3
	push	bx	;@064C6
	and	bx, 3	;@064C7
	shl	bx, 1	;@064CA
	shl	bx, 1	;@064CC
	shl	bx, 1	;@064CE
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@064D0
	pop	bx	;@064D4
	mov	ax, word ptr es:[bx]	;@064D5
	pop	bx	;@064D8
	push	bx	;@064D9
	and	bx, 3	;@064DA
	shl	bx, 1	;@064DD
	shl	bx, 1	;@064DF
	shl	bx, 1	;@064E1
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@064E3
	pop	bx	;@064E7
	cmp	word ptr es:[bx], ax	;@064E8
	jmp	short @@6	;@064EB
@@4:	cmp	byte ptr ds:[DOSSEG_ORDER], 1	;@064ED
	jne	@@5	;@064F2
	mov	ax, word ptr ds:[DOSSEG_TEXT_SEGMENT]	;@064F4
	cmp	si, ax	;@064F7
	je	@@1	;@064F9
	cmp	di, ax	;@064FB
	je	@@2	;@064FD
@@5:	cmp	si, di	;@064FF
@@6:	lahf	;@06501
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@06502
	sahf	;@06506
	pop	ax	;@06507
	pop	bx	;@06508
	ret	;@06509
@@7:	cmp	byte ptr ds:[DOSSEG_ORDER], 1	;@0650A
	je	@@9	;@0650F
@@8:	push	word ptr es:[si+SD_CLASS]	;@06511
	mov	bx, word ptr es:[di+SD_CLASS]	;@06515
	push	bx	;@06519
	and	bx, 3	;@0651A
	shl	bx, 1	;@0651D
	shl	bx, 1	;@0651F
	shl	bx, 1	;@06521
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@06523
	pop	bx	;@06527
	mov	ax, word ptr es:[bx]	;@06528
	pop	bx	;@0652B
	push	bx	;@0652C
	and	bx, 3	;@0652D
	shl	bx, 1	;@06530
	shl	bx, 1	;@06532
	shl	bx, 1	;@06534
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@06536
	pop	bx	;@0653A
	cmp	word ptr es:[bx], ax	;@0653B
	jmp	@@6	;@0653E
@@9:	push	si	;@06540
	push	di	;@06541
	push	cx	;@06542
	push	si	;@06543
	push	di	;@06544
	mov	si, word ptr es:[si+SD_CLASS]	;@06545
	mov	di, word ptr es:[di+SD_CLASS]	;@06549
	push	si	;@0654D
	and	si, 3	;@0654E
	shl	si, 1	;@06551
	shl	si, 1	;@06553
	shl	si, 1	;@06555
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]	;@06557
	pop	si	;@0655B
	xor	cx, cx	;@0655C
	mov	al, byte ptr es:[si+NM_LENGTH]	;@0655E
	and	ax, 3Fh	;@06562
	cmp	ax, 4	;@06565
	jb	@@10	;@06568
	add	si, ax	;@0656A
	cmp	word ptr es:[si-1], 4F43h	;@0656C
	jne	@@10	;@06572
	cmp	word ptr es:[si+1], 4544h	;@06574
	jne	@@10	;@0657A
	inc	cl	;@0657C
@@10:	push	di	;@0657E
	and	di, 3	;@0657F
	shl	di, 1	;@06582
	shl	di, 1	;@06584
	shl	di, 1	;@06586
	mov	es, word ptr [di+NAME_POOL_SEGMENTS]	;@06588
	pop	di	;@0658C
	mov	al, byte ptr es:[di+NM_LENGTH]	;@0658D
	and	ax, 3Fh	;@06591
	cmp	ax, 4	;@06594
	jb	@@11	;@06597
	add	di, ax	;@06599
	cmp	word ptr es:[di-1], 4F43h	;@0659B
	jne	@@11	;@065A1
	cmp	word ptr es:[di+1], 4544h	;@065A3
	jne	@@11	;@065A9
	inc	ch	;@065AB
@@11:	pop	di	;@065AD
	pop	si	;@065AE
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@065AF
	cmp	ch, cl	;@065B3
	je	@@12	;@065B5
	jmp	@@27	;@065B7
@@12:	and	cx, cx	;@065BA
	jne	@@19	;@065BC
	mov	ax, word ptr ds:[STACK_NAME]	;@065BE
	cmp	ax, word ptr es:[si+SD_CLASS]	;@065C1
	jne	@@13	;@065C5
	inc	cl	;@065C7
@@13:	cmp	ax, word ptr es:[di+SD_CLASS]	;@065C9
	jne	@@14	;@065CD
	inc	ch	;@065CF
@@14:	cmp	cl, ch	;@065D1
	je	@@15	;@065D3
	jmp	@@27	;@065D5
@@15:	and	cx, cx	;@065D8
	je	@@16	;@065DA
	jmp	@@28	;@065DC
@@16:	xor	cx, cx	;@065DF
	mov	ax, word ptr ds:[DGROUP_NAME]	;@065E1
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@065E4
	cmp	ax, word ptr es:[si]	;@065E8
	jne	@@17	;@065EB
	inc	cl	;@065ED
@@17:	cmp	ax, word ptr es:[di]	;@065EF
	jne	@@18	;@065F2
	inc	ch	;@065F4
@@18:	cmp	cl, ch	;@065F6
	jne	@@27	;@065F8
	and	cx, cx	;@065FA
	jne	@@22	;@065FC
	pop	cx	;@065FE
	pop	di	;@065FF
	pop	si	;@06600
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06601
	jmp	@@8	;@06605
@@19:	xor	cx, cx	;@06608
	mov	ax, word ptr ds:[ENDCODE_NAME]	;@0660A
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0660D
	cmp	ax, word ptr es:[si+SD_CLASS]	;@06611
	jne	@@20	;@06615
	inc	cl	;@06617
@@20:	cmp	ax, word ptr es:[di+SD_CLASS]	;@06619
	jne	@@21	;@0661D
	inc	ch	;@0661F
@@21:	cmp	cl, ch	;@06621
	jne	@@27	;@06623
	jmp	short @@28	;@06625
@@22:	xor	cx, cx	;@06627
	mov	ax, word ptr ds:[BEGDATA_NAME]	;@06629
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0662C
	cmp	ax, word ptr es:[si+SD_CLASS]	;@06630
	jne	@@23	;@06634
	inc	cl	;@06636
@@23:	cmp	ax, word ptr es:[di+SD_CLASS]	;@06638
	jne	@@24	;@0663C
	inc	ch	;@0663E
@@24:	cmp	ch, cl	;@06640
	jne	@@27	;@06642
	and	cx, cx	;@06644
	jne	@@28	;@06646
	xor	cx, cx	;@06648
	mov	ax, word ptr ds:[BSS_NAME]	;@0664A
	cmp	ax, word ptr es:[si+SD_CLASS]	;@0664D
	jne	@@25	;@06651
	inc	cl	;@06653
@@25:	cmp	ax, word ptr es:[di+SD_CLASS]	;@06655
	jne	@@26	;@06659
	inc	ch	;@0665B
@@26:	cmp	cl, ch	;@0665D
	jne	@@27	;@0665F
	and	cx, cx	;@06661
	jne	@@28	;@06663
	pop	cx	;@06665
	pop	di	;@06666
	pop	si	;@06667
	jmp	@@8	;@06668
	db	3Ah, 0CDh	;@0666B
@@27:	pop	cx	;@0666D
	pop	di	;@0666E
	pop	si	;@0666F
	jmp	@@6	;@06670
@@28:	xor	al, al	;@06673
	jmp	@@27	;@06675

; ASSIGN_STUB_OFFSETS: BX = stub segment entry, DI = overlay segment entry (ES =
; SEGMENT_TABLE_SEG). Points the overlay segment at its stub (SG_STUB_SEGMENT), gives each of
; its publics a 5-byte stub entry (SY_STUB_OFFSET) from the stub's current length (SD_LENGTH,
; 20h for a new stub), moves them onto the stub's SG_PUBLICS chain, and stores the new length.
ASSIGN_STUB_OFFSETS:	push	ax	;@06677
	push	cx	;@06678
	push	si	;@06679
	mov	ax, word ptr es:[bx+SG_PUBLICS]	;@0667A
	mov	si, word ptr es:[di+SG_PUBLICS]	;@0667E
	mov	word ptr es:[di+SG_STUB_SEGMENT], bx	;@06682
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06686
	mov	cx, word ptr es:[bx+SD_LENGTH]	;@0668A
@@1:	cmp	si, -1	;@0668E
	je	@@2	;@06691
	push	si	;@06693
	and	si, 3	;@06694
	shl	si, 1	;@06697
	shl	si, 1	;@06699
	shl	si, 1	;@0669B
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@0669D
	pop	si	;@066A1
	push	word ptr es:[si+SY_NEXT_IN_SEGMENT]	;@066A2
	mov	word ptr es:[si+SY_STUB_OFFSET], cx	;@066A6
	mov	word ptr es:[si+SY_NEXT_IN_SEGMENT], ax	;@066AA
	mov	ax, si	;@066AE
	add	cx, 5	;@066B0
	pop	si	;@066B3
	jmp	@@1	;@066B4
@@2:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@066B6
	mov	word ptr es:[bx+SG_PUBLICS], ax	;@066BA
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@066BE
	mov	word ptr es:[bx+SD_LENGTH], cx	;@066C2
	pop	si	;@066C6
	pop	cx	;@066C7
	pop	ax	;@066C8
	ret	;@066C9

; MAKE_STUB_SEGMENTS: walk each combined-segment list (SG_NEXT_COMBINED, from
; LINK_COMBINED_SEGMENTS), giving every member the head's SG_GROUP_NAME and clearing the links to
; FFFFh. When the head is of overlay kind (SEGMENT_KIND 3 or 4) first make one stub segment
; entry for the list (ALLOC_SEGMENT_ENTRY: the head's name and module, class STUBSEG, ACBP 60h,
; length 20h), append it to the sort list (pool 7BCh), and give publics stub entries in it
; (ASSIGN_STUB_OFFSETS): the head's, and for kind 3 every member's too. Stub entries made here
; are not visited (MSS_TABLE_END).
MAKE_STUB_SEGMENTS:	push	bp	;@066CA
	mov	bp, sp	;@066CB
	lea	sp, [bp-6]	;@066CD
	push	si	;@066D0
	push	di	;@066D1
	xor	si, si	;@066D2
	mov	ax, word ptr ds:[SEGDEF_TABLE_END]	;@066D4
	mov	word ptr [bp+MSS_TABLE_END], ax	;@066D7
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@066DA
	jmp	short @@3	;@066DE
@@1:	jmp	@@7	;@066E0
@@2:	add	si, 0Ah	;@066E3
@@3:	cmp	si, word ptr [bp+MSS_TABLE_END]	;@066E6
	jae	@@1	;@066E9
	cmp	word ptr es:[si+SG_NEXT_COMBINED], -1	;@066EB
	je	@@2	;@066F0
	mov	dx, word ptr es:[si]	;@066F2
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@066F5
	call	SEGMENT_KIND	;@066F9
	mov	byte ptr [bp+MSS_KIND], al	;@066FC
	mov	di, si	;@066FF
	cmp	al, 3	;@06701
	jl	@@5	;@06703
	call	ALLOC_SEGMENT_ENTRY	;@06705
	mov	byte ptr es:[di+SD_ACBP], 60h	;@06708
	mov	cx, word ptr es:[si]	;@0670D
	mov	word ptr es:[di], cx	;@06710
	mov	cx, word ptr es:[si+SD_MODULE]	;@06713
	mov	word ptr es:[di+SD_MODULE], cx	;@06717
	mov	cx, word ptr ds:[STUBSEG_NAME]	;@0671B
	mov	word ptr es:[di+SD_CLASS], cx	;@0671F
	mov	word ptr es:[di+SD_LENGTH], 20h	;@06723
	mov	bx, di	;@06729
	mov	di, 2	;@0672B
	push	di	;@0672E
	mov	di, 7BCh	;@0672F
	call	POOL_ALLOC	;@06732
	jae	@@4	;@06735
	call	TABLE_OVERFLOW	;@06737
@@4:	mov	word ptr es:[di], bx	;@0673A
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0673D
	mov	di, si	;@06741
	jmp	short @@6	;@06743
@@5:	mov	ax, 0FFFFh	;@06745
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06748
	xchg	word ptr es:[di+SG_NEXT_COMBINED], ax	;@0674C
	cmp	ax, 0FFFEh	;@06750
	je	@@2	;@06753
	xchg	ax, di	;@06755
	mov	word ptr es:[di], dx	;@06756
	cmp	byte ptr [bp+MSS_KIND], 3	;@06759
	jne	@@5	;@0675D
@@6:	call	ASSIGN_STUB_OFFSETS	;@0675F
	jmp	@@5	;@06762
@@7:	pop	di	;@06764
	pop	si	;@06765
	mov	sp, bp	;@06766
	pop	bp	;@06768
	ret	;@06769

; FIND_EARLIER_SEGMENT: BX = the first entry from BX up to SI that is a live, combinable
; segment (ACBP not FFh, combine bits not 0, not big) in the same group as SI (SG_GROUP_NAME,
; not FFFFh) or of the same name (AX = SI's SD_NAME) and class; BX >= SI when there is none.
; In that case, if SI has no group, a later combinable segment of the same name and class
; that has a group gives SI its group name.
FIND_EARLIER_SEGMENT:	push	cx	;@0676A
	push	dx	;@0676B
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0676C
	mov	cx, word ptr es:[si]	;@06770
	jmp	short @@2	;@06773
@@1:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06775
	add	bx, 0Ah	;@06779
@@2:	cmp	bx, si	;@0677C
	jae	@@6	;@0677E
	cmp	cx, word ptr es:[bx]	;@06780
	jne	@@3	;@06783
	cmp	cx, -1	;@06785
	jne	@@4	;@06788
@@3:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0678A
	cmp	ax, word ptr es:[bx]	;@0678E
	jne	@@1	;@06791
	mov	dx, word ptr es:[si+SD_CLASS]	;@06793
	cmp	dx, word ptr es:[bx+SD_CLASS]	;@06797
	jne	@@1	;@0679B
@@4:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0679D
	mov	dh, byte ptr es:[bx+SD_ACBP]	;@067A1
	cmp	dh, 0FFh	;@067A5
	je	@@1	;@067A8
	test	dh, 1Ch	;@067AA
	je	@@1	;@067AD
	test	dh, 2	;@067AF
	jne	@@1	;@067B2
@@5:	pop	dx	;@067B4
	pop	cx	;@067B5
	ret	;@067B6
@@6:	cmp	cx, -1	;@067B7
	jne	@@5	;@067BA
@@7:	add	bx, 0Ah	;@067BC
	cmp	bx, word ptr ds:[SEGDEF_TABLE_END]	;@067BF
	jae	@@5	;@067C3
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@067C5
	cmp	cx, word ptr es:[bx]	;@067C9
	je	@@7	;@067CC
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@067CE
	cmp	ax, word ptr es:[bx]	;@067D2
	jne	@@7	;@067D5
	mov	dx, word ptr es:[si+SD_CLASS]	;@067D7
	cmp	dx, word ptr es:[bx+SD_CLASS]	;@067DB
	jne	@@7	;@067DF
	mov	dh, byte ptr es:[bx+SD_ACBP]	;@067E1
	cmp	dh, 0FFh	;@067E5
	je	@@7	;@067E8
	test	dh, 1Ch	;@067EA
	je	@@7	;@067ED
	test	dh, 2	;@067EF
	jne	@@7	;@067F2
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@067F4
	mov	cx, word ptr es:[bx]	;@067F8
	mov	word ptr es:[si], cx	;@067FB
	jmp	@@5	;@067FE

; LINK_COMBINED_SEGMENTS: (a phase of LINK) drop the segments of library modules not linked
; (MD_LINK_ORDER 1: SD_ACBP = FFh; dropped segments are skipped); start every other segment's
; SG_NEXT_COMBINED list (FFFEh ends it) and link each combinable segment (combine bits not 0,
; not big) after the earlier segment FIND_EARLIER_SEGMENT finds (same name and class, or same
; group); an earlier segment without a group takes this one's. When both have groups and
; they differ, warning M_SEGMENT_IN_TWO_GROUPS (still linked). Ends with MAKE_STUB_SEGMENTS (formerly SEGMENT_IN_TWO_GROUPS).
LINK_COMBINED_SEGMENTS:	push	bp	;@06800
	mov	bp, sp	;@06801
	push	si	;@06803
	push	di	;@06804
	xor	si, si	;@06805
	jmp	short @@3	;@06807
@@1:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06809
	mov	byte ptr es:[si+SD_ACBP], 0FFh	;@0680D
@@2:	add	si, 0Ah	;@06812
@@3:	cmp	si, word ptr ds:[SEGDEF_TABLE_END]	;@06815
	jae	@@5	;@06819
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0681B
	mov	dl, byte ptr es:[si+SD_ACBP]	;@0681F
	cmp	dl, 0FFh	;@06823
	je	@@2	;@06826
	mov	bx, word ptr es:[si+SD_MODULE]	;@06828
	push	bx	;@0682C
	and	bx, 3	;@0682D
	shl	bx, 1	;@06830
	shl	bx, 1	;@06832
	shl	bx, 1	;@06834
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@06836
	pop	bx	;@0683A
	mov	ax, word ptr es:[bx+MD_LINK_ORDER]	;@0683B
	cmp	ax, 1	;@0683F
	je	@@1	;@06842
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06844
	mov	word ptr es:[si+SG_NEXT_COMBINED], 0FFFEh	;@06848
	test	dl, 1Ch	;@0684E
	je	@@2	;@06851
	test	dl, 2	;@06853
	jne	@@2	;@06856
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06858
	mov	ax, word ptr es:[si]	;@0685C
	xor	bx, bx	;@0685F
	call	FIND_EARLIER_SEGMENT	;@06861
	cmp	bx, si	;@06864
	jae	@@2	;@06866
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06868
	mov	ax, word ptr es:[si]	;@0686C
	cmp	ax, 0FFFFh	;@0686F
	je	@@4	;@06872
	cmp	word ptr es:[bx], ax	;@06874
	je	@@4	;@06877
	cmp	word ptr es:[bx], -1	;@06879
	jne	@@6	;@0687D
	mov	word ptr es:[bx], ax	;@0687F
@@4:	mov	ax, si	;@06882
	xchg	word ptr es:[bx+SG_NEXT_COMBINED], ax	;@06884
	mov	word ptr es:[si+SG_NEXT_COMBINED], ax	;@06888
	jmp	@@2	;@0688C
@@5:	call	MAKE_STUB_SEGMENTS	;@0688E
	pop	di	;@06891
	pop	si	;@06892
	mov	sp, bp	;@06893
	pop	bp	;@06895
	ret	;@06896
@@6:	push	bx	;@06897
	push	si	;@06898
	push	di	;@06899
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0689A
	push	word ptr es:[si]	;@0689E
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@068A1
	push	word ptr es:[bx]	;@068A5
	mov	di, 78h	;@068A8
	mov	si, ax	;@068AB
	call	COPY_NAME	;@068AD
	push	ds	;@068B0
	mov	ax, 78h	;@068B1
	push	ax	;@068B4
	push	cs	;@068B5
	mov	ax, offset BUILTIN_NAMES+12h	;@068B6
	push	ax	;@068B9
	call	far ptr STRING_APPEND	;@068BA
	mov	di, 28h	;@068BF
	pop	si	;@068C2
	call	COPY_NAME	;@068C3
	push	ds	;@068C6
	mov	ax, 78h	;@068C7
	push	ax	;@068CA
	push	ds	;@068CB
	mov	ax, 28h	;@068CC
	push	ax	;@068CF
	call	far ptr STRING_APPEND	;@068D0
	pop	si	;@068D5
	mov	di, 28h	;@068D6
	call	COPY_NAME	;@068D9
	push	ds	;@068DC
	mov	ax, 78h	;@068DD
	push	ax	;@068E0
	push	ds	;@068E1
	mov	ax, 28h	;@068E2
	push	ax	;@068E5
	mov	cx, 8	;@068E6
	push	cx	;@068E9
	mov	ax, M_SEGMENT_IN_TWO_GROUPS	;@068EA
	push	ax	;@068ED
	call	WARNING	;@068EE
	pop	di	;@068F1
	pop	si	;@068F2
	pop	bx	;@068F3
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@068F4
	jmp	@@4	;@068F8

; CHECK_SEGMENT_SIZE: (a phase of LINK) walk the sorted segment list and form the combined
; segments: each segment's SG_LEADER is itself, or the first of a run of non-absolute, non-
; private segments with the same name; public parts are aligned and added to the run's end,
; a common part (combine 18h or 1Ch) leaves the largest SD_LENGTH in the leader. Records the
; first stack-kind segment (STACK_SEGMENT) and the run's end at the last one (STACK_END_LOW/
; HIGH); with /P keeps each leader's combined size in the pack size table (pool 7ECh). A run
; that grows past 64K (not with USE32_PROCESSING) is error M_SEGMENT_OVER_64K, LINK_ERROR_FLAGS 4.
CHECK_SEGMENT_SIZE:	push	bp	;@068FA
	mov	bp, sp	;@068FB
	sub	sp, 0Ch	;@068FD
	push	dx	;@06900
	push	si	;@06901
	push	di	;@06902
	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@06903
	jne	@@1	;@06908
	mov	di, 7ECh	;@0690A
	call	NEW_POOL	;@0690D
@@1:	xor	di, di	;@06910
	mov	cx, di	;@06912
	mov	bx, 0FFFFh	;@06914
@@2:	cmp	di, word ptr ds:[SORT_LIST_END]	;@06917
	jb	@@3	;@0691B
	jmp	@@20	;@0691D
@@3:	mov	word ptr [bp+CSS_SORT_INDEX], di	;@06920
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@06923
	mov	si, word ptr es:[di]	;@06927
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0692A
	call	SEGMENT_KIND	;@0692E
	mov	byte ptr [bp+CSS_KIND], al	;@06931
	cmp	al, 0FFh	;@06934
	jne	@@4	;@06936
	cmp	word ptr ds:[STACK_SEGMENT], -1	;@06938
	jne	@@4	;@0693D
	mov	word ptr ds:[STACK_SEGMENT], si	;@0693F
@@4:	mov	al, byte ptr es:[si+SD_ACBP]	;@06943
	cmp	al, 0FFh	;@06947
	jne	@@5	;@06949
	jmp	@@18	;@0694B
@@5:	test	al, 0E0h	;@0694E
	je	@@6	;@06950
	and	al, 1Ch	;@06952
	je	@@6	;@06954
	cmp	bx, word ptr es:[si]	;@06956
	je	@@9	;@06959
	mov	bx, word ptr es:[si]	;@0695B
	mov	cx, si	;@0695E
@@6:	mov	ax, word ptr es:[si+SD_LENGTH]	;@06960
	mov	word ptr [bp+CSS_END_LOW], ax	;@06964
	mov	al, byte ptr es:[si+SD_LENGTH_HI]	;@06967
	mov	ah, 0	;@0696B
	mov	word ptr [bp+CSS_END_HIGH], ax	;@0696D
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06970
	mov	word ptr es:[si+SG_LEADER], si	;@06974
	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@06978
	jne	@@8	;@0697D
	mov	di, 6	;@0697F
	push	di	;@06982
	mov	di, 7ECh	;@06983
	call	POOL_ALLOC	;@06986
	jae	@@7	;@06989
	call	TABLE_OVERFLOW	;@0698B
@@7:	mov	word ptr es:[di], si	;@0698E
	mov	ax, word ptr [bp+CSS_END_HIGH]	;@06991
	mov	word ptr es:[di+PK_SIZE_HI], ax	;@06994
	mov	ax, word ptr [bp+CSS_END_LOW]	;@06998
	mov	word ptr es:[di+PK_SIZE], ax	;@0699B
	mov	word ptr [bp+CSS_PACK_RECORD], di	;@0699F
@@8:	jmp	@@18	;@069A2
@@9:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@069A5
	mov	word ptr es:[si+SG_LEADER], cx	;@069A9
	cmp	al, 18h	;@069AD
	jb	@@11	;@069AF
	mov	di, cx	;@069B1
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@069B3
	mov	ax, word ptr es:[si+SD_LENGTH]	;@069B7
	cmp	ax, word ptr es:[di+SD_LENGTH]	;@069BB
	jbe	@@10	;@069BF
	xchg	word ptr es:[di+SD_LENGTH], ax	;@069C1
	xchg	word ptr es:[si+SD_LENGTH], ax	;@069C5
@@10:	jmp	short @@18	;@069C9
@@11:	mov	dx, word ptr [bp+CSS_END_HIGH]	;@069CB
	mov	ax, word ptr [bp+CSS_END_LOW]	;@069CE
	push	cx	;@069D1
	push	bx	;@069D2
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@069D3
	mov	cl, byte ptr es:[si+SD_ACBP]	;@069D7
	and	cl, 0E0h	;@069DB
	cmp	cl, 40h	;@069DE
	jb	@@16	;@069E1
	je	@@14	;@069E3
	cmp	cl, 80h	;@069E5
	je	@@12	;@069E8
	ja	@@13	;@069EA
	mov	bx, 0Fh	;@069EC
	jmp	short @@15	;@069EF
@@12:	mov	bx, 0FFh	;@069F1
	jmp	short @@15	;@069F4
@@13:	mov	bx, 3	;@069F6
	jmp	short @@15	;@069F9
@@14:	mov	bx, 1	;@069FB
@@15:	add	ax, bx	;@069FE
	adc	dx, 0	;@06A00
	and	bx, ax	;@06A03
	xor	ax, bx	;@06A05
@@16:	pop	bx	;@06A07
	add	ax, word ptr es:[si+SD_LENGTH]	;@06A08
	adc	dl, byte ptr es:[si+SD_LENGTH_HI]	;@06A0C
	mov	word ptr [bp+CSS_END_LOW], ax	;@06A10
	mov	word ptr [bp+CSS_END_HIGH], dx	;@06A13
	pop	cx	;@06A16
	or	dx, dx	;@06A17
	je	@@17	;@06A19
	or	ax, ax	;@06A1B
	je	@@17	;@06A1D
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@06A1F
	je	@@21	;@06A24
@@17:	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@06A26
	jne	@@18	;@06A2B
	mov	di, word ptr [bp+CSS_PACK_RECORD]	;@06A2D
	mov	es, word ptr ds:[PACK_SIZE_TABLE_SEG]	;@06A30
	mov	word ptr es:[di+PK_SIZE_HI], dx	;@06A34
	mov	word ptr es:[di+PK_SIZE], ax	;@06A38
@@18:	cmp	byte ptr [bp+CSS_KIND], 0FFh	;@06A3C
	jne	@@19	;@06A40
	mov	ax, word ptr [bp+CSS_END_LOW]	;@06A42
	mov	word ptr ds:[STACK_END_LOW], ax	;@06A45
	mov	ax, word ptr [bp+CSS_END_HIGH]	;@06A48
	mov	word ptr ds:[STACK_END_HIGH], ax	;@06A4B
@@19:	mov	di, word ptr [bp+CSS_SORT_INDEX]	;@06A4E
	add	di, 2	;@06A51
	jmp	@@2	;@06A54
@@20:	pop	di	;@06A57
	pop	si	;@06A58
	pop	dx	;@06A59
	mov	sp, bp	;@06A5A
	pop	bp	;@06A5C
	ret	;@06A5D
@@21:	cmp	word ptr ds:[SEGMENT_OVER_64K_REPORTED], -1	;@06A5E
	jne	@@18	;@06A63
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06A65
	push	ax	;@06A69
	push	bx	;@06A6A
	push	cx	;@06A6B
	push	dx	;@06A6C
	push	si	;@06A6D
	push	di	;@06A6E
	mov	si, word ptr es:[si]	;@06A6F
	mov	di, 28h	;@06A72
	call	COPY_NAME	;@06A75
	push	ds	;@06A78
	mov	bx, 28h	;@06A79
	push	bx	;@06A7C
	mov	cx, 4	;@06A7D
	push	cx	;@06A80
	mov	ax, M_SEGMENT_OVER_64K	;@06A81
	push	ax	;@06A84
	call	ERROR	;@06A85
	or	byte ptr ds:[LINK_ERROR_FLAGS], 4	;@06A88
	pop	di	;@06A8D
	pop	si	;@06A8E
	pop	dx	;@06A8F
	pop	cx	;@06A90
	pop	bx	;@06A91
	pop	ax	;@06A92
	jmp	@@18	;@06A93

; APPLY_DEF_STACKSIZE: give the program's stack segment the .DEF file's STACKSIZE: walking the
; segment table from its end, the last segment of stack kind gets it, and the stack segments
; just before it get length 0 (the walk stops at the next other segment; entry 0 is never examined).
APPLY_DEF_STACKSIZE:	push	ax	;@06A95
	push	bx	;@06A96
	push	cx	;@06A97
	push	si	;@06A98
	call	GET_HEAP_STACK_SIZE	;@06A99
	cmp	bx, 0	;@06A9C
	je	@@5	;@06A9F
	mov	si, word ptr ds:[SEGDEF_TABLE_END]	;@06AA1
	or	si, si	;@06AA5
	je	@@5	;@06AA7
	mov	cx, 0FFFFh	;@06AA9
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06AAC
	jmp	short @@4	;@06AB0
@@1:	call	SEGMENT_KIND	;@06AB2
	cmp	al, 0FFh	;@06AB5
	je	@@2	;@06AB7
	cmp	cx, -1	;@06AB9
	jne	@@5	;@06ABC
	jmp	short @@4	;@06ABE
@@2:	cmp	cx, -1	;@06AC0
	jne	@@3	;@06AC3
	mov	cx, si	;@06AC5
	mov	byte ptr es:[si+SD_LENGTH_HI], 0	;@06AC7
	mov	word ptr es:[si+SD_LENGTH], bx	;@06ACC
	jmp	short @@4	;@06AD0
@@3:	mov	byte ptr es:[si+SD_LENGTH_HI], 0	;@06AD2
	mov	word ptr es:[si+SD_LENGTH], 0	;@06AD7
@@4:	sub	si, 0Ah	;@06ADD
	jne	@@1	;@06AE0
@@5:	pop	si	;@06AE2
	pop	cx	;@06AE3
	pop	bx	;@06AE4
	pop	ax	;@06AE5
	ret	;@06AE6

; ADD_PAIR_IF_NEW: add the pair (group name at ES:DI, SI) to the pair table (PAIR_TABLE_SEG,
; pool 7B4h) unless the name is FFFFh or already there. ES:DI is a segment entry (its
; SG_GROUP_NAME), SI its offset in the sort list.
ADD_PAIR_IF_NEW:	push	cx	;@06AE7
	push	bx	;@06AE8
	mov	cx, word ptr es:[di]	;@06AE9
	cmp	cx, -1	;@06AEC
	je	@@4	;@06AEF
	xor	bx, bx	;@06AF1
@@1:	cmp	bx, word ptr ds:[PAIR_TABLE_END]	;@06AF3
	jae	@@2	;@06AF7
	mov	es, word ptr ds:[PAIR_TABLE_SEG]	;@06AF9
	cmp	word ptr es:[bx], cx	;@06AFD
	je	@@4	;@06B00
	add	bx, 4	;@06B02
	jmp	@@1	;@06B05
@@2:	mov	di, 4	;@06B07
	push	di	;@06B0A
	mov	di, 7B4h	;@06B0B
	call	POOL_ALLOC	;@06B0E
	jae	@@3	;@06B11
	call	TABLE_OVERFLOW	;@06B13
@@3:	mov	word ptr es:[bx], cx	;@06B16
	mov	word ptr es:[bx+PR_VALUE], si	;@06B19
@@4:	pop	bx	;@06B1D
	pop	cx	;@06B1E
	ret	;@06B1F

; FIND_PAIR_VALUE: the word stored with name [bp+FPV_NAME] in the table at 7B6h; a name that is not
; there is internal error 3.
FIND_PAIR_VALUE:	push	bp	;@06B20
	mov	bp, sp	;@06B21
	xor	di, di	;@06B23
@@1:	cmp	di, word ptr ds:[PAIR_TABLE_END]	;@06B25
	jae	@@2	;@06B29
	mov	es, word ptr ds:[PAIR_TABLE_SEG]	;@06B2B
	mov	ax, word ptr [bp+FPV_NAME]	;@06B2F
	cmp	word ptr es:[di], ax	;@06B32
	je	@@3	;@06B35
	add	di, 4	;@06B37
	jmp	@@1	;@06B3A
@@2:	mov	ax, 3	;@06B3C
	call	INTERNAL_ERROR	;@06B3F
@@3:	mov	ax, word ptr es:[di+PR_VALUE]	;@06B42
	mov	sp, bp	;@06B46
	pop	bp	;@06B48
	ret	2	;@06B49

; ADD_ALL_PAIRS: ADD_PAIR_IF_NEW for every entry of the segment list (7BEh), from the end.
ADD_ALL_PAIRS:	mov	si, word ptr ds:[SORT_LIST_END]	;@06B4C
	jmp	short @@2	;@06B50
@@1:	mov	es, word ptr ds:[SORT_LIST_SEG]	;@06B52
	mov	di, word ptr es:[si]	;@06B56
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06B59
	call	ADD_PAIR_IF_NEW	;@06B5D
@@2:	sub	si, 2	;@06B60
	jae	@@1	;@06B63
	ret	;@06B65

; ALLOC_GROUP_ENTRY: ES:DI = a new cleared 14h-byte frame entry (pool 79Ch, GROUP_TABLE_SEG)
; with GE_FIRST_SEGMENT = SI and GE_NUMBER = the next output segment number (NE_SEGMENT_COUNT
; is counted up).
ALLOC_GROUP_ENTRY:	push	ax	;@06B66
	push	cx	;@06B67
	mov	cx, 14h	;@06B68
	mov	di, cx	;@06B6B
	push	di	;@06B6D
	mov	di, 79Ch	;@06B6E
	call	POOL_ALLOC	;@06B71
	jae	@@1	;@06B74
	call	TABLE_OVERFLOW	;@06B76
@@1:	push	di	;@06B79
	mov	al, 0	;@06B7A
	cld	;@06B7C
	rep stosb	;@06B7D
	pop	di	;@06B7F
	mov	word ptr es:[di+GE_FIRST_SEGMENT], si	;@06B80
	mov	ax, word ptr ds:[NE_SEGMENT_COUNT]	;@06B84
	inc	ax	;@06B87
	mov	word ptr ds:[NE_SEGMENT_COUNT], ax	;@06B88
	mov	word ptr es:[di+GE_NUMBER], ax	;@06B8B
	pop	cx	;@06B8F
	pop	ax	;@06B90
	ret	;@06B91

; FITS_PACKED_FRAME: for /P: can code segment SI join a packed frame of size AX? Finds SI's
; record in the pack size table (PACK_SIZE_TABLE_SEG; missing is internal error 4). Carry
; set when it cannot: its size is 64K or more (PK_SIZE_HI), or AX + PK_SIZE overflows or is
; above PACK_CODE_LIMIT (when nonzero); otherwise carry clear, AX = the new frame size (formerly FIND_ENTRY_7EE).
FITS_PACKED_FRAME:	push	di	;@06B92
	xor	di, di	;@06B93
	mov	es, word ptr ds:[PACK_SIZE_TABLE_SEG]	;@06B95
	jmp	short @@2	;@06B99
@@1:	cmp	si, word ptr es:[di]	;@06B9B
	je	@@4	;@06B9E
	add	di, 6	;@06BA0
@@2:	cmp	di, word ptr ds:[PACK_SIZE_TABLE_END]	;@06BA3
	jb	@@1	;@06BA7
	mov	ax, 4	;@06BA9
	call	INTERNAL_ERROR	;@06BAC
@@3:	jmp	short @@5	;@06BAF
@@4:	cmp	word ptr es:[di+PK_SIZE_HI], 0	;@06BB1
	jne	@@3	;@06BB6
	cmp	word ptr ds:[PACK_CODE_LIMIT], 0	;@06BB8
	je	@@7	;@06BBD
	add	ax, word ptr es:[di+PK_SIZE]	;@06BBF
	jb	@@5	;@06BC3
	cmp	ax, word ptr ds:[PACK_CODE_LIMIT]	;@06BC5
	jbe	@@6	;@06BC9
@@5:	stc	;@06BCB
	jmp	short @@8	;@06BCC
@@6:	clc	;@06BCE
	jmp	short @@8	;@06BCF
@@7:	add	ax, word ptr es:[di+PK_SIZE]	;@06BD1
	jb	@@8	;@06BD5
@@8:	pop	di	;@06BD7
	ret	;@06BD8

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
ASSIGN_FRAMES:	push	bp	;@06BD9
	mov	bp, sp	;@06BDA
	sub	sp, 1Ah	;@06BDC
	push	si	;@06BDF
	push	di	;@06BE0
	call	ADD_ALL_PAIRS	;@06BE1
	mov	ax, 0FFFFh	;@06BE4
	mov	word ptr [bp+CG_PACK_SEGMENT], ax	;@06BE7
	mov	word ptr [bp+CG_GROUP_LAST], ax	;@06BEA
	mov	word ptr [bp+CG_CURRENT_GROUP], ax	;@06BED
	mov	word ptr [bp+CG_LAST_FRAME], ax	;@06BF0
	xor	si, si	;@06BF3
	jmp	short @@3	;@06BF5
@@1:	jmp	@@39	;@06BF7
@@2:	mov	si, word ptr [bp+CG_SORT_INDEX]	;@06BFA
	add	si, 2	;@06BFD
@@3:	cmp	si, word ptr ds:[SORT_LIST_END]	;@06C00
	jae	@@1	;@06C04
	mov	word ptr [bp+CG_SORT_INDEX], si	;@06C06
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@06C09
	mov	si, word ptr es:[si]	;@06C0D
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06C10
	cmp	byte ptr ds:[DOSSEG_ORDER], 1	;@06C14
	jne	@@5	;@06C19
	mov	cx, word ptr es:[si]	;@06C1B
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06C1E
	mov	dx, word ptr es:[si+SD_CLASS]	;@06C22
	cmp	word ptr ds:[EDATA_SEGMENT], -1	;@06C26
	jne	@@4	;@06C2B
	cmp	cx, word ptr ds:[DGROUP_NAME]	;@06C2D
	jne	@@4	;@06C31
	cmp	dx, word ptr ds:[BSS_NAME]	;@06C33
	jne	@@4	;@06C37
	mov	word ptr ds:[EDATA_SEGMENT], si	;@06C39
	jmp	short @@5	;@06C3D
@@4:	cmp	word ptr ds:[END_SEGMENT], -1	;@06C3F
	jne	@@5	;@06C44
	cmp	cx, word ptr ds:[DGROUP_NAME]	;@06C46
	jne	@@5	;@06C4A
	cmp	dx, word ptr ds:[STACK_NAME]	;@06C4C
	jne	@@5	;@06C50
	mov	word ptr ds:[END_SEGMENT], si	;@06C52
@@5:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06C56
	call	SEGMENT_KIND	;@06C5A
	mov	byte ptr [bp+CG_KIND], al	;@06C5D
	mov	dl, byte ptr es:[si+SD_ACBP]	;@06C60
	mov	byte ptr [bp+CG_ACBP], dl	;@06C64
	test	dl, 0E0h	;@06C67
	je	@@2	;@06C6A
	mov	ax, word ptr es:[si+SD_LENGTH]	;@06C6C
	mov	word ptr [bp+CG_LENGTH_LOW], ax	;@06C70
	mov	al, byte ptr es:[si+SD_LENGTH_HI]	;@06C73
	mov	ah, 0	;@06C77
	mov	word ptr [bp+CG_LENGTH_HIGH], ax	;@06C79
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06C7C
	xor	ax, ax	;@06C80
	xchg	word ptr es:[si+SG_FIXUP_COUNT], ax	;@06C82
	mov	word ptr [bp+CG_RELOC_COUNT], ax	;@06C86
	mov	bx, word ptr es:[si+SG_LEADER]	;@06C89
	mov	di, 0FFFFh	;@06C8D
	xchg	word ptr es:[si], di	;@06C90
	mov	word ptr [bp+CG_GROUP_NAME], di	;@06C93
	cmp	di, -1	;@06C96
	jne	@@6	;@06C99
	cmp	word ptr [bp+CG_GROUP_LAST], -1	;@06C9B
	jne	@@8	;@06C9F
	jmp	@@12	;@06CA1
@@6:	cmp	word ptr [bp+CG_GROUP_LAST], -1	;@06CA4
	jne	@@8	;@06CA8
	push	di	;@06CAA
	push	di	;@06CAB
	call	FIND_PAIR_VALUE	;@06CAC
	pop	di	;@06CAF
	mov	word ptr [bp+CG_GROUP_LAST], ax	;@06CB0
	mov	word ptr [bp+CG_CURRENT_GROUP], di	;@06CB3
	cmp	word ptr [bp+CG_SORT_INDEX], ax	;@06CB6
	je	@@7	;@06CB9
	jmp	@@16	;@06CBB
@@7:	mov	word ptr [bp+CG_GROUP_LAST], 0FFFFh	;@06CBE
	jmp	@@16	;@06CC3
@@8:	mov	ax, word ptr [bp+CG_SORT_INDEX]	;@06CC6
	cmp	ax, word ptr [bp+CG_GROUP_LAST]	;@06CC9
	je	@@11	;@06CCC
	mov	cx, word ptr [bp+CG_GROUP_NAME]	;@06CCE
	cmp	cx, -1	;@06CD1
	je	@@9	;@06CD4
	cmp	cx, word ptr [bp+CG_CURRENT_GROUP]	;@06CD6
	je	@@9	;@06CD9
	mov	al, byte ptr ds:[NEW_EXE_OUTPUT]	;@06CDB
	or	al, byte ptr ds:[OVERLAYS_PRESENT]	;@06CDE
	je	@@9	;@06CE2
	push	si	;@06CE4
	mov	si, word ptr [bp+CG_CURRENT_GROUP]	;@06CE5
	mov	di, 28h	;@06CE8
	call	COPY_NAME	;@06CEB
	mov	si, word ptr [bp+CG_GROUP_NAME]	;@06CEE
	mov	di, 78h	;@06CF1
	call	COPY_NAME	;@06CF4
	push	ds	;@06CF7
	mov	ax, 78h	;@06CF8
	push	ax	;@06CFB
	push	ds	;@06CFC
	mov	ax, 28h	;@06CFD
	push	ax	;@06D00
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@06D01
	mov	cx, 8	;@06D07
	push	cx	;@06D0A
	mov	ax, M_GROUPS_OVERLAP	;@06D0B
	push	ax	;@06D0E
	call	WARNING	;@06D0F
	pop	si	;@06D12
@@9:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06D13
	mov	ax, word ptr [bp+CG_CURRENT_GROUP]	;@06D17
	mov	word ptr es:[si], ax	;@06D1A
@@10:	mov	di, word ptr [bp+CG_CURRENT_GROUP]	;@06D1D
	push	di	;@06D20
	and	di, 3	;@06D21
	shl	di, 1	;@06D24
	shl	di, 1	;@06D26
	shl	di, 1	;@06D28
	mov	es, word ptr [di+NAME_POOL_SEGMENTS]	;@06D2A
	pop	di	;@06D2E
	mov	di, word ptr es:[di]	;@06D2F
	jmp	@@23	;@06D32
@@11:	mov	word ptr [bp+CG_GROUP_LAST], 0FFFFh	;@06D35
	jmp	@@10	;@06D3A
@@12:	test	dl, 1Ch	;@06D3C
	jne	@@13	;@06D3F
	jmp	@@18	;@06D41
@@13:	test	dl, 2	;@06D44
	je	@@14	;@06D47
	jmp	@@18	;@06D49
@@14:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06D4C
	mov	ax, word ptr es:[si]	;@06D50
	mov	bx, word ptr [bp+CG_SORT_INDEX]	;@06D53
	sub	bx, 2	;@06D56
	jl	@@16	;@06D59
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@06D5B
	mov	bx, word ptr es:[bx]	;@06D5F
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06D62
	cmp	ax, word ptr es:[bx]	;@06D66
	jne	@@16	;@06D69
	mov	ax, word ptr es:[bx+SD_CLASS]	;@06D6B
	cmp	ax, word ptr es:[si+SD_CLASS]	;@06D6F
	jne	@@16	;@06D73
	mov	dh, byte ptr es:[bx+SD_ACBP]	;@06D75
	test	dh, 1Ch	;@06D79
	je	@@16	;@06D7C
	test	dh, 2	;@06D7E
	jne	@@16	;@06D81
@@15:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06D83
	mov	di, word ptr es:[bx]	;@06D87
	jmp	@@23	;@06D8A
@@16:	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@06D8D
	jne	@@18	;@06D92
	cmp	byte ptr [bp+CG_KIND], 1	;@06D94
	jne	@@18	;@06D98
	cmp	word ptr [bp+CG_GROUP_NAME], -1	;@06D9A
	jne	@@18	;@06D9E
	cmp	word ptr [bp+CG_PACK_SEGMENT], -1	;@06DA0
	je	@@18	;@06DA4
	mov	ax, word ptr [bp+CG_PACK_SIZE]	;@06DA6
	call	FITS_PACKED_FRAME	;@06DA9
	jb	@@18	;@06DAC
	mov	bx, word ptr [bp+CG_PACK_SEGMENT]	;@06DAE
	jmp	@@15	;@06DB1
@@17:	mov	di, word ptr [bp+CG_LAST_FRAME]	;@06DB3
	cmp	di, -1	;@06DB6
	je	@@19	;@06DB9
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@06DBB
	cmp	word ptr es:[di+GE_SIZE], 0	;@06DBF
	jne	@@19	;@06DC4
	cmp	word ptr es:[di+GE_SIZE_HI], 0	;@06DC6
	jne	@@19	;@06DCB
	mov	word ptr es:[di+GE_FIRST_SEGMENT], si	;@06DCD
	jmp	short @@20	;@06DD1
@@18:	and	dl, 0E0h	;@06DD3
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@06DD6
	jne	@@17	;@06DDB
@@19:	call	ALLOC_GROUP_ENTRY	;@06DDD
	mov	word ptr [bp+CG_LAST_FRAME], di	;@06DE0
@@20:	mov	byte ptr es:[di], dl	;@06DE3
	mov	ax, word ptr [bp+CG_RELOC_COUNT]	;@06DE6
	mov	word ptr es:[di+GE_RELOC_COUNT], ax	;@06DE9
	mov	ax, word ptr [bp+CG_LENGTH_LOW]	;@06DED
	mov	cx, word ptr [bp+CG_LENGTH_HIGH]	;@06DF0
	mov	word ptr es:[di+GE_SIZE], ax	;@06DF3
	mov	word ptr es:[di+GE_SIZE_HI], cx	;@06DF7
	mov	al, byte ptr [bp+CG_KIND]	;@06DFB
	mov	byte ptr es:[di+GE_KIND], al	;@06DFE
	cmp	al, 3	;@06E02
	jl	@@21	;@06E04
	cmp	word ptr ds:[FIRST_OVERLAY_SEGMENT], -1	;@06E06
	jne	@@21	;@06E0B
	mov	word ptr ds:[FIRST_OVERLAY_SEGMENT], di	;@06E0D
@@21:	mov	bx, word ptr [bp+CG_GROUP_NAME]	;@06E11
	mov	word ptr es:[di+GE_GROUP_NAME], bx	;@06E14
	cmp	bx, -1	;@06E18
	je	@@22	;@06E1B
	push	bx	;@06E1D
	and	bx, 3	;@06E1E
	shl	bx, 1	;@06E21
	shl	bx, 1	;@06E23
	shl	bx, 1	;@06E25
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@06E27
	pop	bx	;@06E2B
	mov	word ptr es:[bx], di	;@06E2C
@@22:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06E2F
	mov	word ptr es:[si], di	;@06E33
	jmp	@@37	;@06E36
@@23:	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@06E39
	mov	ax, word ptr es:[di+GE_FIRST_SEGMENT]	;@06E3D
	mov	word ptr [bp+CG_FRAME_FIRST], ax	;@06E41
	mov	dh, dl	;@06E44
	and	dx, 1CE0h	;@06E46
	cmp	dl, byte ptr es:[di]	;@06E4A
	jbe	@@24	;@06E4D
	mov	byte ptr es:[di], dl	;@06E4F
@@24:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@06E52
	jne	@@25	;@06E57
	cmp	byte ptr [bp+CG_KIND], 1	;@06E59
	jne	@@25	;@06E5D
	mov	byte ptr es:[di+GE_KIND], 1	;@06E5F
@@25:	cmp	byte ptr [bp+CG_KIND], 0FFh	;@06E64
	jne	@@27	;@06E68
	cmp	word ptr ds:[STACK_SEGMENT], -1	;@06E6A
	jne	@@26	;@06E6F
	mov	word ptr ds:[STACK_SEGMENT], bx	;@06E71
@@26:	mov	byte ptr es:[di+GE_KIND], 0FFh	;@06E75
@@27:	mov	ax, word ptr [bp+CG_RELOC_COUNT]	;@06E7A
	add	word ptr es:[di+GE_RELOC_COUNT], ax	;@06E7D
	mov	ax, word ptr es:[di+GE_SIZE]	;@06E81
	mov	cx, word ptr es:[di+GE_SIZE_HI]	;@06E85
	cmp	bx, si	;@06E89
	je	@@28	;@06E8B
	cmp	dh, 14h	;@06E8D
	je	@@28	;@06E90
	cmp	dh, 8	;@06E92
	jne	@@29	;@06E95
@@28:	push	bx	;@06E97
	cmp	dl, 40h	;@06E98
	jb	@@34	;@06E9B
	je	@@32	;@06E9D
	cmp	dl, 80h	;@06E9F
	je	@@30	;@06EA2
	ja	@@31	;@06EA4
	mov	bx, 0Fh	;@06EA6
	jmp	short @@33	;@06EA9
@@29:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06EAB
	push	word ptr es:[bx+SG_OFFSET]	;@06EAF
	push	word ptr es:[bx+SG_OFFSET_HI]	;@06EB3
	cmp	dh, 18h	;@06EB7
	jb	@@35	;@06EBA
	jmp	short @@36	;@06EBC
@@30:	mov	bx, 0FFh	;@06EBE
	jmp	short @@33	;@06EC1
@@31:	mov	bx, 3	;@06EC3
	jmp	short @@33	;@06EC6
@@32:	mov	bx, 1	;@06EC8
@@33:	add	ax, bx	;@06ECB
	adc	cx, 0	;@06ECD
	and	bx, ax	;@06ED0
	xor	ax, bx	;@06ED2
@@34:	pop	bx	;@06ED4
	push	ax	;@06ED5
	push	cx	;@06ED6
@@35:	add	ax, word ptr [bp+CG_LENGTH_LOW]	;@06ED7
	adc	cx, word ptr [bp+CG_LENGTH_HIGH]	;@06EDA
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@06EDD
	jne	@@36	;@06EE2
	or	cx, cx	;@06EE4
	je	@@36	;@06EE6
	or	ax, ax	;@06EE8
	jne	@@40	;@06EEA
@@36:	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@06EEC
	mov	word ptr es:[di+GE_SIZE], ax	;@06EF0
	mov	word ptr es:[di+GE_SIZE_HI], cx	;@06EF4
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06EF8
	pop	cx	;@06EFC
	mov	byte ptr es:[si+SG_OFFSET_HI], cl	;@06EFD
	pop	word ptr es:[si+SG_OFFSET]	;@06F01
	mov	word ptr es:[si], di	;@06F05
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@06F08
	jne	@@37	;@06F0D
	cmp	si, word ptr [bp+CG_FRAME_FIRST]	;@06F0F
	je	@@37	;@06F12
	cmp	si, word ptr es:[si+SG_LEADER]	;@06F14
	jne	@@37	;@06F18
	cmp	byte ptr [bp+CG_KIND], 1	;@06F1A
	jge	@@37	;@06F1E
	mov	ax, word ptr es:[si+SG_OFFSET]	;@06F20
	call	ALLOC_GROUP_ENTRY	;@06F24
	mov	byte ptr es:[di], 20h	;@06F27
	mov	word ptr es:[di+GE_RELOC_COUNT], 0	;@06F2B
	mov	word ptr es:[di+GE_FRAME_OFFSET], ax	;@06F31
	mov	byte ptr es:[di+GE_KIND], 0FEh	;@06F35
@@37:	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@06F3A
	jne	@@38	;@06F3F
	mov	word ptr [bp+CG_PACK_SEGMENT], 0FFFFh	;@06F41
	cmp	byte ptr [bp+CG_KIND], 1	;@06F46
	jne	@@38	;@06F4A
	mov	word ptr [bp+CG_PACK_SEGMENT], si	;@06F4C
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@06F4F
	mov	ax, word ptr es:[di+GE_SIZE]	;@06F53
	mov	word ptr [bp+CG_PACK_SIZE], ax	;@06F57
@@38:	jmp	@@2	;@06F5A
@@39:	pop	di	;@06F5D
	pop	si	;@06F5E
	mov	sp, bp	;@06F5F
	pop	bp	;@06F61
	ret	;@06F62
@@40:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06F63
	cmp	word ptr [bp+CG_CURRENT_GROUP], -1	;@06F67
	jne	@@41	;@06F6B
	cmp	word ptr es:[si], -1	;@06F6D
	jne	@@41	;@06F71
	jmp	@@36	;@06F73
@@41:	cmp	word ptr ds:[GROUP_OVER_64K_REPORTED], -1	;@06F76
	je	@@42	;@06F7B
	jmp	@@36	;@06F7D
@@42:	mov	word ptr ds:[GROUP_OVER_64K_REPORTED], 1	;@06F80
	push	ax	;@06F86
	push	bx	;@06F87
	push	cx	;@06F88
	push	dx	;@06F89
	push	si	;@06F8A
	push	di	;@06F8B
	mov	si, word ptr [bp+CG_CURRENT_GROUP]	;@06F8C
	cmp	si, -1	;@06F8F
	jne	@@43	;@06F92
	mov	si, word ptr es:[si]	;@06F94
@@43:	mov	di, 28h	;@06F97
	call	COPY_NAME	;@06F9A
	push	ds	;@06F9D
	mov	bx, 28h	;@06F9E
	push	bx	;@06FA1
	mov	cx, 4	;@06FA2
	push	cx	;@06FA5
	mov	ax, M_GROUP_OVER_64K	;@06FA6
	push	ax	;@06FA9
	call	ERROR	;@06FAA
	or	byte ptr ds:[LINK_ERROR_FLAGS], 4	;@06FAD
	pop	di	;@06FB2
	pop	si	;@06FB3
	pop	dx	;@06FB4
	pop	cx	;@06FB5
	pop	bx	;@06FB6
	pop	ax	;@06FB7
	jmp	@@36	;@06FB8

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
LAYOUT_FRAMES:	push	bp	;@06FBB
	mov	bp, sp	;@06FBC
	sub	sp, 6	;@06FBE
	sub	cx, cx	;@06FC1
	mov	byte ptr [bp+CST_HAVE_STACK], cl	;@06FC3
	mov	word ptr ds:[INITIAL_SP], cx	;@06FC6
	mov	word ptr ds:[INITIAL_SS], cx	;@06FCA
	mov	word ptr ds:[EXE_INITIAL_SS], cx	;@06FCE
	mov	word ptr ds:[EXE_INITIAL_SP], cx	;@06FD2
	sub	cx, cx	;@06FD6
	sub	dx, dx	;@06FD8
	sub	si, si	;@06FDA
	mov	di, si	;@06FDC
	jmp	short @@5	;@06FDE
@@1:	mov	ax, 0Fh	;@06FE0
	add	cx, ax	;@06FE3
	adc	dl, dh	;@06FE5
	and	cl, 0F0h	;@06FE7
	and	ax, dx	;@06FEA
	or	ax, cx	;@06FEC
	ror	ax, 1	;@06FEE
	ror	ax, 1	;@06FF0
	ror	ax, 1	;@06FF2
	ror	ax, 1	;@06FF4
	mov	word ptr ds:[FBOV_HEADER_PARAGRAPH], ax	;@06FF6
	add	cx, 10h	;@06FF9
	adc	dl, dh	;@06FFC
	ret	;@06FFE
@@2:	cmp	word ptr ds:[WANT_SEGMENT_TABLE], 1	;@06FFF
	jne	@@3	;@07004
	cmp	word ptr ds:[FBOV_HEADER_PARAGRAPH], -1	;@07006
	jne	@@3	;@0700B
	call	@@1	;@0700D
@@3:	jmp	@@23	;@07010
@@4:	add	si, 14h	;@07013
@@5:	cmp	si, word ptr ds:[GROUP_TABLE_END]	;@07016
	jae	@@2	;@0701A
	cmp	si, word ptr ds:[FIRST_OVERLAY_SEGMENT]	;@0701C
	jne	@@6	;@07020
	call	@@1	;@07022
@@6:	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07025
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@07029
	jne	@@7	;@0702E
	mov	al, byte ptr es:[si+GE_KIND]	;@07030
	cmp	al, 0FEh	;@07034
	je	@@4	;@07036
	cmp	al, 0FDh	;@07038
	je	@@4	;@0703A
	cmp	al, 3	;@0703C
	jge	@@7	;@0703E
	jmp	short @@10	;@07040
@@7:	mov	bx, word ptr ds:[SEGMENT_ALIGN_MASK]	;@07042
	add	cx, bx	;@07046
	adc	dx, 0	;@07048
	and	bx, cx	;@0704B
	xor	cx, bx	;@0704D
	mov	ax, word ptr es:[si+GE_SIZE]	;@0704F
	mov	word ptr [bp+CST_FRAME_SIZE], ax	;@07053
	mov	bx, word ptr es:[si+GE_RELOC_COUNT]	;@07056
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0705A
	jne	@@8	;@0705F
	cmp	bx, 3	;@07061
	jae	@@8	;@07064
	mov	bx, 3	;@07066
@@8:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@07069
	je	@@9	;@0706E
	cmp	bx, 0	;@07070
	je	@@16	;@07073
@@9:	xchg	dx, bx	;@07075
	call	ADD_SCALED	;@07077
	xchg	bx, dx	;@0707A
	mov	word ptr es:[si+GE_RELOC_COUNT], 0	;@0707C
	jmp	short @@16	;@07082
@@10:	cmp	byte ptr es:[si], 40h	;@07084
	jb	@@15	;@07088
	je	@@13	;@0708A
	cmp	byte ptr es:[si], 80h	;@0708C
	je	@@11	;@07090
	ja	@@12	;@07092
	mov	bx, 0Fh	;@07094
	jmp	short @@14	;@07097
@@11:	mov	bx, 0FFh	;@07099
	jmp	short @@14	;@0709C
@@12:	mov	bx, 3	;@0709E
	jmp	short @@14	;@070A1
@@13:	mov	bx, 1	;@070A3
@@14:	add	cx, bx	;@070A6
	adc	dx, 0	;@070A8
	and	bx, cx	;@070AB
	xor	cx, bx	;@070AD
@@15:	mov	ax, word ptr es:[si+GE_SIZE]	;@070AF
	mov	word ptr [bp+CST_FRAME_SIZE], ax	;@070B3
	mov	bx, word ptr es:[si+GE_SIZE_HI]	;@070B6
@@16:	push	dx	;@070BA
	push	cx	;@070BB
	push	bx	;@070BC
	push	ax	;@070BD
	mov	ax, 0Fh	;@070BE
	and	ax, cx	;@070C1
	mov	word ptr es:[si+GE_FRAME_OFFSET], ax	;@070C3
	xor	ax, cx	;@070C7
	mov	cx, 4	;@070C9
@@17:	shr	dx, 1	;@070CC
	rcr	ax, 1	;@070CE
	loop	@@17	;@070D0
	mov	word ptr es:[si+GE_PARAGRAPH], ax	;@070D2
	mov	byte ptr es:[si+GE_PARAGRAPH_HI], dl	;@070D6
	cmp	byte ptr es:[si+GE_KIND], 0FFh	;@070DA
	jne	@@21	;@070DF
	mov	byte ptr ds:[STACK_SEGMENT_FOUND], 1	;@070E1
	mov	word ptr ds:[EXE_INITIAL_SS], ax	;@070E6
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@070E9
	je	@@18	;@070EE
	mov	bx, word ptr es:[si+GE_NUMBER]	;@070F0
	mov	word ptr ds:[INITIAL_SS], bx	;@070F4
	mov	ax, word ptr [bp+CST_FRAME_SIZE]	;@070F8
	mov	word ptr ds:[INITIAL_SP], ax	;@070FB
@@18:	pop	ax	;@070FE
	pop	bx	;@070FF
	pop	cx	;@07100
	pop	dx	;@07101
	push	ax	;@07102
	push	bx	;@07103
	push	cx	;@07104
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@07105
	je	@@19	;@0710A
	mov	bx, word ptr ds:[STACK_SEGMENT]	;@0710C
	cmp	bx, -1	;@07110
	je	@@19	;@07113
	mov	byte ptr [bp+CST_HAVE_STACK], 1	;@07115
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07119
	mov	ax, word ptr es:[bx+SG_OFFSET]	;@0711D
	mov	cl, 4	;@07121
	shr	ax, cl	;@07123
	add	word ptr ds:[EXE_INITIAL_SS], ax	;@07125
	mov	ax, word ptr ds:[STACK_END_LOW]	;@07129
@@19:	pop	cx	;@0712C
	pop	bx	;@0712D
	mov	word ptr ds:[EXE_INITIAL_SP], ax	;@0712E
	pop	ax	;@07131
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@07132
	je	@@25	;@07137
	cmp	byte ptr [bp+CST_HAVE_STACK], 1	;@07139
	je	@@20	;@0713D
	or	bx, bx	;@0713F
	je	@@22	;@07141
	jmp	short @@26	;@07143
@@20:	cmp	word ptr ds:[STACK_END_HIGH], 0	;@07145
	jne	@@26	;@0714A
	jmp	short @@22	;@0714C
@@21:	pop	ax	;@0714E
	pop	bx	;@0714F
	pop	cx	;@07150
	pop	dx	;@07151
@@22:	add	cx, ax	;@07152
	adc	dx, bx	;@07154
	jmp	@@4	;@07156
@@23:	mov	word ptr ds:[IMAGE_SIZE+2], dx	;@07159
	mov	word ptr ds:[IMAGE_SIZE], cx	;@0715D
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@07161
	je	@@27	;@07166
	mov	word ptr ds:[RELOC_FILE_POS], 3Eh	;@07168
	mov	word ptr ds:[RELOC_FILE_POS+2], 0	;@0716E
	mov	ax, word ptr ds:[EXE_RELOC_COUNT]	;@07174
	add	ax, 8Fh	;@07177
	and	al, 80h	;@0717A
	shr	ax, 1	;@0717C
	shr	ax, 1	;@0717E
@@24:	mov	word ptr ds:[EXE_HEADER_PARAS], ax	;@07180
	mov	word ptr ds:[HEADER_PARAGRAPHS], ax	;@07183
	mov	word ptr ds:[EXE_RELOC_TABLE_OFFSET], 3Eh	;@07186
	mov	word ptr ds:[EXE_HEADER_CHECKSUM], 0	;@0718C
	mov	word ptr ds:[EXE_RELOC_COUNT], 0	;@07192
	mov	sp, bp	;@07198
	pop	bp	;@0719A
	ret	;@0719B
@@25:	xor	ax, ax	;@0719C
	push	ax	;@0719E
	mov	ax, M_COM_STACK_SEGMENT	;@0719F
	push	ax	;@071A2
	call	FATAL	;@071A3
@@26:	push	ax	;@071A6
	push	bx	;@071A7
	push	cx	;@071A8
	push	dx	;@071A9
	push	si	;@071AA
	push	di	;@071AB
	xor	cx, cx	;@071AC
	push	cx	;@071AE
	mov	ax, M_BAD_STACK_OFFSET	;@071AF
	push	ax	;@071B2
	call	ERROR	;@071B3
	or	byte ptr ds:[LINK_ERROR_FLAGS], 2	;@071B6
	pop	di	;@071BB
	pop	si	;@071BC
	pop	dx	;@071BD
	pop	cx	;@071BE
	pop	bx	;@071BF
	pop	ax	;@071C0
	jmp	@@22	;@071C1
@@27:	push	cx	;@071C3
	call	IS_COM_OUTPUT	;@071C4
	pop	cx	;@071C7
	mov	ax, 0	;@071C8
	jne	@@28	;@071CB
	or	dx, dx	;@071CD
	jne	@@29	;@071CF
@@28:	jmp	@@24	;@071D1
@@29:	xor	ax, ax	;@071D3
	push	ax	;@071D5
	mov	ax, M_COM_OVER_64K	;@071D6
	push	ax	;@071D9
	call	FATAL	;@071DA

; ADD_FRAME_BASES: (a phase of LINK) for each live, non-absolute segment (SD_ACBP not FFh,
; align bits E0h not 0), add its frame's GE_FRAME_OFFSET (the base address AND 0Fh) to its
; SG_OFFSET (carry into SG_OFFSET_HI), so the offset counts from the frame's GE_PARAGRAPH.
ADD_FRAME_BASES:	push	ax	;@071DD
	push	bx	;@071DE
	push	dx	;@071DF
	push	si	;@071E0
	push	di	;@071E1
	sub	si, si	;@071E2
	jmp	short @@3	;@071E4
@@1:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@071E6
	cmp	byte ptr es:[si+SD_ACBP], 0FFh	;@071EA
	je	@@2	;@071EF
	test	byte ptr es:[si+SD_ACBP], 0E0h	;@071F1
	je	@@2	;@071F6
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@071F8
	mov	di, word ptr es:[si]	;@071FC
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@071FF
	mov	ax, word ptr es:[di+GE_FRAME_OFFSET]	;@07203
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07207
	add	word ptr es:[si+SG_OFFSET], ax	;@0720B
	adc	byte ptr es:[si+SG_OFFSET_HI], 0	;@0720F
@@2:	add	si, 0Ah	;@07214
@@3:	cmp	si, word ptr ds:[SEGDEF_TABLE_END]	;@07217
	jb	@@1	;@0721B
	pop	di	;@0721D
	pop	si	;@0721E
	pop	dx	;@0721F
	pop	bx	;@07220
	pop	ax	;@07221
	ret	;@07222

; RELOCATE_PUBLICS: (a phase of LINK) add each public's segment offset to its value, except
; communals and undefined externals (flags 18h) and absolute publics (flag 2, SYF_ABSOLUTE).
RELOCATE_PUBLICS:	push	ax	;@07223
	push	bx	;@07224
	push	dx	;@07225
	push	si	;@07226
	push	di	;@07227
	sub	si, si	;@07228
	push	si	;@0722A
	mov	bx, 754h	;@0722B
@@1:	push	si	;@0722E
	and	si, 3	;@0722F
	shl	si, 1	;@07232
	shl	si, 1	;@07234
	shl	si, 1	;@07236
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@07238
	pop	si	;@0723C
	jmp	short @@4	;@0723D
@@2:	mov	al, byte ptr es:[si+SY_FLAGS]	;@0723F
	test	al, 18h	;@07243
	jne	@@3	;@07245
	test	al, 2	;@07247
	jne	@@3	;@07249
	mov	di, word ptr es:[si]	;@0724B
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0724E
	mov	ax, word ptr es:[di+SG_OFFSET]	;@07252
	mov	dl, byte ptr es:[di+SG_OFFSET_HI]	;@07256
	mov	dh, 0	;@0725A
	push	si	;@0725C
	and	si, 3	;@0725D
	shl	si, 1	;@07260
	shl	si, 1	;@07262
	shl	si, 1	;@07264
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@07266
	pop	si	;@0726A
	add	word ptr es:[si+SY_OFFSET], ax	;@0726B
	adc	word ptr es:[si+SY_OFFSET+2], dx	;@0726F
@@3:	add	si, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@07273
@@4:	cmp	si, word ptr [bx+PL_FREE]	;@07277
	jb	@@2	;@0727A
	cmp	bx, 764h	;@0727C
	ja	@@5	;@07280
	add	bx, 8	;@07282
	pop	si	;@07285
	inc	si	;@07286
	push	si	;@07287
	jmp	@@1	;@07288
@@5:	pop	si	;@0728A
	pop	di	;@0728B
	pop	si	;@0728C
	pop	dx	;@0728D
	pop	bx	;@0728E
	pop	ax	;@0728F
	ret	;@07290

; SPLIT_FRAME_BASES: (a phase of LINK, old exe only) for each frame entry of kind FEh, split
; the segment offset held in GE_FRAME_OFFSET: the low four bits stay there, and the
; paragraph part plus the GE_PARAGRAPH of the last frame before it that is not FEh (the
; segment's real frame) becomes its GE_PARAGRAPH; GE_SIZE = FFFFh.
SPLIT_FRAME_BASES:	push	bp	;@07291
	mov	bp, sp	;@07292
	sub	si, si	;@07294
	jmp	short @@3	;@07296
@@1:	mov	dx, word ptr es:[si+GE_PARAGRAPH]	;@07298
@@2:	add	si, 14h	;@0729C
@@3:	cmp	si, word ptr ds:[GROUP_TABLE_END]	;@0729F
	jae	@@4	;@072A3
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@072A5
	cmp	byte ptr es:[si+GE_KIND], 0FEh	;@072A9
	jne	@@1	;@072AE
	mov	ax, word ptr es:[si+GE_FRAME_OFFSET]	;@072B0
	mov	cx, 0Fh	;@072B4
	and	cx, ax	;@072B7
	xor	ax, cx	;@072B9
	mov	word ptr es:[si+GE_FRAME_OFFSET], cx	;@072BB
	mov	cl, 4	;@072BF
	ror	ax, cl	;@072C1
	add	ax, dx	;@072C3
	mov	word ptr es:[si+GE_PARAGRAPH], ax	;@072C5
	mov	word ptr es:[si+GE_SIZE], 0FFFFh	;@072C9
	jmp	@@2	;@072CF
@@4:	mov	sp, bp	;@072D1
	pop	bp	;@072D3
	ret	;@072D4

; WRITE_DEBUG_HEADER: AX = header paragraphs. Finds the end of the image in the file (AX*16 +
; IMAGE_SIZE, rounded up to a paragraph; for a new exe without debug information the end of
; the paged image, IMAGE_LAST_PAGE/IMAGE_LAST_PAGE_BYTES) and sets the EXE size from it
; (SET_EXE_SIZE). Fills the debug header at 4DAh (52FBh, DH_VERSION 300h or 209h with /z2,
; CASE_SENSITIVE, DH_IMAGE_SIZE = that end plus the FBOV overlay data and its 10h header) and,
; when debug information is wanted, writes it (30h bytes + DEBUG_EXTENSION_SIZE) at file
; position DH_IMAGE_SIZE (an old exe without it gets an empty write there); a new exe with
; debug information also gets 'NB02' signature records before it and at the paged end.
; Returns DX = 0 (EXE_MIN_ALLOC for WRITE_EXE_HEADER). Callers: WRITE_EXE_HEADER, WRITE_NE_HEADER (formerly ENTRY_POINT_ADDRESS).
WRITE_DEBUG_HEADER:	push	bp	;@072D5
	mov	bp, sp	;@072D6
	sub	sp, 4	;@072D8
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@072DB
	je	@@1	;@072E0
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@072E2
	jne	@@1	;@072E7
	mov	ax, 4000h	;@072E9
	mul	word ptr ds:[IMAGE_LAST_PAGE]	;@072EC
	add	ax, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@072F0
	adc	dx, 0	;@072F4
	jmp	short @@2	;@072F7
@@1:	mov	dx, 10h	;@072F9
	mul	dx	;@072FC
	add	ax, word ptr ds:[IMAGE_SIZE]	;@072FE
	adc	dx, word ptr ds:[IMAGE_SIZE+2]	;@07302
	add	ax, 0Fh	;@07306
	adc	dx, 0	;@07309
	and	ax, 0FFF0h	;@0730C
@@2:	call	SET_EXE_SIZE	;@0730F
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@07312
	je	@@3	;@07317
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@07319
	je	@@3	;@0731E
	push	dx	;@07320
	push	ax	;@07321
	mov	di, 6FBh	;@07322
	push	di	;@07325
	push	ds	;@07326
	pop	es	;@07327
	mov	ax, 424Eh	;@07328
	stosw	;@0732B
	mov	ax, 3230h	;@0732C
	stosw	;@0732F
	mov	cx, 0Ch	;@07330
	shr	cx, 1	;@07333
	mov	ax, 0FFFFh	;@07335
	rep stosw	;@07338
	pop	si	;@0733A
	pop	ax	;@0733B
	pop	dx	;@0733C
	mov	cx, 10h	;@0733D
	call	IMAGE_WRITE	;@07340
@@3:	mov	word ptr [bp+EPA_END_LOW], ax	;@07343
	mov	word ptr [bp+EPA_END_HIGH], dx	;@07346
	mov	si, 4DAh	;@07349
	mov	word ptr [si], 52FBh	;@0734C
	mov	ax, 300h	;@07350
	cmp	byte ptr ds:[OPTION_Z2], 1	;@07353
	jne	@@4	;@07358
	mov	ax, 209h	;@0735A
@@4:	mov	word ptr [si+DH_VERSION], ax	;@0735D
	mov	al, byte ptr ds:[CASE_SENSITIVE]	;@07360
	mov	byte ptr [si+DH_CASE_SENSITIVE], al	;@07363
	mov	ax, word ptr [bp+EPA_END_LOW]	;@07366
	mov	dx, word ptr [bp+EPA_END_HIGH]	;@07369
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0736C
	je	@@5	;@07371
	cmp	word ptr ds:[FBOV_HEADER_PARAGRAPH], -1	;@07373
	je	@@5	;@07378
	add	ax, word ptr ds:[FBOV_DATA_SIZE]	;@0737A
	adc	dx, word ptr ds:[FBOV_DATA_SIZE+2]	;@0737E
	add	ax, 10h	;@07382
	adc	dx, 0	;@07385
@@5:	mov	word ptr [si+DH_IMAGE_SIZE], ax	;@07388
	mov	word ptr [si+DH_IMAGE_SIZE+2], dx	;@0738B
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@0738E
	jne	@@6	;@07393
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@07395
	jne	@@8	;@0739A
	xor	cx, cx	;@0739C
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@0739E
	je	@@7	;@073A3
@@6:	mov	cx, 30h	;@073A5
	add	cx, word ptr ds:[DEBUG_EXTENSION_SIZE]	;@073A8
@@7:	call	IMAGE_WRITE	;@073AC
@@8:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@073AF
	je	@@9	;@073B4
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@073B6
	je	@@9	;@073BB
	mov	di, 70Bh	;@073BD
	push	di	;@073C0
	push	ds	;@073C1
	pop	es	;@073C2
	mov	ax, 424Eh	;@073C3
	stosw	;@073C6
	mov	ax, 3230h	;@073C7
	stosw	;@073CA
	mov	ax, 4000h	;@073CB
	mul	word ptr ds:[IMAGE_LAST_PAGE]	;@073CE
	add	ax, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@073D2
	adc	dx, 0	;@073D6
	push	dx	;@073D9
	push	ax	;@073DA
	sub	ax, word ptr [bp+EPA_END_LOW]	;@073DB
	sbb	dx, word ptr [bp+EPA_END_HIGH]	;@073DE
	add	ax, 10h	;@073E1
	adc	dx, 0	;@073E4
	add	ax, 8	;@073E7
	adc	dx, 0	;@073EA
	stosw	;@073ED
	mov	ax, dx	;@073EE
	stosw	;@073F0
	pop	ax	;@073F1
	pop	dx	;@073F2
	pop	si	;@073F3
	mov	cx, 8	;@073F4
	call	IMAGE_WRITE	;@073F7
@@9:	xor	dx, dx	;@073FA
	mov	sp, bp	;@073FC
	pop	bp	;@073FE
	ret	;@073FF

; WARN_NO_STACK: an EXE without a stack segment.
WARN_NO_STACK:	xor	ax, ax	;@07400
	push	ax	;@07402
	mov	ax, M_NO_STACK	;@07403
	push	ax	;@07406
	call	WARNING	;@07407
	ret	;@0740A

; WRITE_EXE_HEADER: (old-exe output, from LINK) finish and write the EXE header: the last page
; from EXE_HEADER_PARAS when the image is not paged; with overlays IMAGE_SIZE from
; FBOV_HEADER_PARAGRAPH; with overlays or debug information the file end and debug header
; come from WRITE_DEBUG_HEADER (EXE_MIN_ALLOC 0), otherwise EXE_MIN_ALLOC = the paragraphs of
; IMAGE_SIZE past the written image. Sets EXE_MAX_ALLOC FFFFh, overlay number 0, the TLINK
; marker and signature, 'MZ', CS:IP 0:0 when no start was given (EXE_INITIAL_CS FFFFh), and
; writes the 3Eh-byte header at file offset 0. Then puts "Program entry point at CS:IP" in the
; output buffer and WARN_NO_STACK unless STACK_SEGMENT_FOUND or NO_STACK_WARNING_OFF (formerly MAP_ENTRY_POINT).
WRITE_EXE_HEADER:	mov	ax, word ptr ds:[IMAGE_LAST_PAGE]	;@0740B
	inc	ax	;@0740E
	jne	@@1	;@0740F
	mov	ax, 10h	;@07411
	mul	word ptr ds:[EXE_HEADER_PARAS]	;@07414
	push	ax	;@07418
	and	ax, 7FFFh	;@07419
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], ax	;@0741C
	pop	ax	;@0741F
	mov	cl, 0Fh	;@07420
	shr	ax, cl	;@07422
	shl	ax, 1	;@07424
	mov	word ptr ds:[IMAGE_LAST_PAGE], ax	;@07426
@@1:	mov	ax, word ptr ds:[FBOV_HEADER_PARAGRAPH]	;@07429
	cmp	ax, 0FFFFh	;@0742C
	je	@@2	;@0742F
	mov	dx, 10h	;@07431
	mul	dx	;@07434
	mov	word ptr ds:[IMAGE_SIZE], ax	;@07436
	mov	word ptr ds:[IMAGE_SIZE+2], dx	;@07439
	jmp	short @@3	;@0743D
@@2:	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@0743F
	je	@@4	;@07444
@@3:	mov	ax, word ptr ds:[EXE_HEADER_PARAS]	;@07446
	call	WRITE_DEBUG_HEADER	;@07449
	jmp	short @@5	;@0744C
@@4:	mov	ax, 4000h	;@0744E
	mul	word ptr ds:[IMAGE_LAST_PAGE]	;@07451
	add	ax, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@07455
	adc	dx, 0	;@07459
	call	SET_EXE_SIZE	;@0745C
	mov	bx, word ptr ds:[EXE_HEADER_PARAS]	;@0745F
	mov	cl, 4	;@07463
	shl	bx, cl	;@07465
	sub	ax, bx	;@07467
	sbb	dx, 0	;@07469
	mov	cx, word ptr ds:[IMAGE_SIZE+2]	;@0746C
	mov	bx, word ptr ds:[IMAGE_SIZE]	;@07470
	add	bx, 0Fh	;@07474
	adc	cx, 0	;@07477
	sub	bx, ax	;@0747A
	sbb	cx, dx	;@0747C
	shr	cx, 1	;@0747E
	rcr	bx, 1	;@07480
	shr	cx, 1	;@07482
	rcr	bx, 1	;@07484
	shr	cx, 1	;@07486
	rcr	bx, 1	;@07488
	shr	cx, 1	;@0748A
	rcr	bx, 1	;@0748C
	mov	dx, bx	;@0748E
@@5:	mov	word ptr ds:[EXE_MIN_ALLOC], dx	;@07490
	mov	word ptr ds:[EXE_MAX_ALLOC], 0FFFFh	;@07494
	mov	word ptr ds:[EXE_OVERLAY_NUMBER], 0	;@0749A
	mov	word ptr ds:[EXE_TLINK_MARKER], 1	;@074A0
	cmp	word ptr ds:[EXE_INITIAL_CS], -1	;@074A6
	jne	@@6	;@074AB
	mov	word ptr ds:[EXE_INITIAL_CS], 0	;@074AD
	mov	word ptr ds:[EXE_INITIAL_IP], 0	;@074B3
@@6:	mov	word ptr ds:[EXE_HEADER], 5A4Dh	;@074B9
	mov	word ptr ds:[EXE_TLINK_SIGNATURE], 30FBh	;@074BF
	mov	word ptr ds:[EXE_TLINK_SIGNATURE+2], 726Ah	;@074C5
	sub	ax, ax	;@074CB
	cwd	;@074CD
	mov	cx, 3Eh	;@074CE
	mov	si, 49Ch	;@074D1
	call	IMAGE_WRITE	;@074D4
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@074D7
	call	PUT_INLINE	;@074DB
	db	17h, 'Program entry point at '	;@074DE
	mov	ax, word ptr ds:[EXE_INITIAL_CS]	;@074F6
	call	PUT_HEX_WORD	;@074F9
	mov	al, 3Ah	;@074FC
	call	PUT_CHAR	;@074FE
	mov	ax, word ptr ds:[EXE_INITIAL_IP]	;@07501
	call	PUT_HEX_WORD	;@07504
	call	PUT_NEWLINE	;@07507
	mov	word ptr ds:[OUTPUT_POINTER], di	;@0750A
	cmp	byte ptr ds:[STACK_SEGMENT_FOUND], 1	;@0750E
	je	@@7	;@07513
	cmp	byte ptr ds:[NO_STACK_WARNING_OFF], 1	;@07515
	je	@@7	;@0751A
	call	WARN_NO_STACK	;@0751C
@@7:	ret	;@0751F

; PREPARE_OVERLAY_TABLES: before LAYOUT_FRAMES places the frames, size the _EXEINFO_ segment
; (EXEINFO_SEGMENT; nothing if it is absent or its SD_ACBP is FFh) for the overlay manager's publics
; (OVERLAY_PUBLICS_FOUND), counting on from its own SD_LENGTH. With __SEGTABLE__/__SEGTABEND__:
; WANT_SEGMENT_TABLE, 8 bytes and one EXE relocation (GE_RELOC_COUNT, MD_RELOC_COUNT, EXE_RELOC_COUNT)
; for each resident frame (NE_SEGMENT_COUNT, or GE_NUMBER-1 of FIRST_OVERLAY_SEGMENT); __SEGTABEND__
; gets the offset after them. Then 12 bytes for the file name (__EXENAME__, WANT_PROGRAM_NAME) and 4
; for the date (__EXEDATE__), always reserved. Sets SD_LENGTH and raises the frame's GE_SIZE to match.
PREPARE_OVERLAY_TABLES:	mov	word ptr ds:[WANT_SEGMENT_TABLE], 0	;@07520
	mov	word ptr ds:[WANT_PROGRAM_NAME], 0	;@07526
	mov	bx, word ptr ds:[EXEINFO_SEGMENT]	;@0752C
	cmp	bx, -1	;@07530
	jne	@@1	;@07533
	jmp	@@7	;@07535
@@1:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@07538
	cmp	byte ptr es:[bx+SD_ACBP], 0FFh	;@0753C
	jne	@@2	;@07541
	jmp	@@7	;@07543
@@2:	mov	si, word ptr es:[bx+SD_MODULE]	;@07546
	mov	dx, word ptr es:[bx+SD_LENGTH]	;@0754A
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0754E
	mov	bx, word ptr es:[bx]	;@07552
	push	dx	;@07555
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 3	;@07556
	je	@@4	;@0755C
	mov	word ptr ds:[WANT_SEGMENT_TABLE], 1	;@0755E
	mov	ax, word ptr ds:[NE_SEGMENT_COUNT]	;@07564
	push	bx	;@07567
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07568
	mov	bx, word ptr ds:[FIRST_OVERLAY_SEGMENT]	;@0756C
	cmp	bx, -1	;@07570
	je	@@3	;@07573
	mov	ax, word ptr es:[bx+GE_NUMBER]	;@07575
	dec	ax	;@07579
@@3:	pop	bx	;@0757A
	add	word ptr es:[bx+GE_RELOC_COUNT], ax	;@0757B
	push	si	;@0757F
	and	si, 3	;@07580
	shl	si, 1	;@07583
	shl	si, 1	;@07585
	shl	si, 1	;@07587
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@07589
	pop	si	;@0758D
	add	word ptr es:[si+MD_RELOC_COUNT], ax	;@0758E
	add	word ptr ds:[EXE_RELOC_COUNT], ax	;@07592
	shl	ax, 1	;@07596
	shl	ax, 1	;@07598
	shl	ax, 1	;@0759A
	add	dx, ax	;@0759C
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 2	;@0759E
	je	@@4	;@075A4
	mov	di, word ptr ds:[SEGTABEND_NAME]	;@075A6
	call	@@8	;@075AA
@@4:	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 4	;@075AD
	je	@@5	;@075B3
	mov	word ptr ds:[WANT_PROGRAM_NAME], 1	;@075B5
	mov	di, word ptr ds:[EXENAME_NAME]	;@075BB
	call	@@8	;@075BF
@@5:	add	dx, 0Ch	;@075C2
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 8	;@075C5
	je	@@6	;@075CB
	mov	di, word ptr ds:[EXEDATE_NAME]	;@075CD
	call	@@8	;@075D1
@@6:	add	dx, 4	;@075D4
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@075D7
	pop	ax	;@075DB
	sub	ax, dx	;@075DC
	sub	word ptr es:[bx+GE_SIZE], ax	;@075DE
	mov	bx, word ptr ds:[EXEINFO_SEGMENT]	;@075E2
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@075E6
	mov	word ptr es:[bx+SD_LENGTH], dx	;@075EA
@@7:	ret	;@075EE
@@8:	push	di	;@075EF
	and	di, 3	;@075F0
	shl	di, 1	;@075F3
	shl	di, 1	;@075F5
	shl	di, 1	;@075F7
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@075F9
	pop	di	;@075FD
	mov	word ptr es:[di+SY_OFFSET], dx	;@075FE
	ret	;@07602
; CHECK_OVERLAY_MANAGER: find __OVRTRAP__ and keep its address in OVRTRAP_FRAME:OVRTRAP_OFFSET
; (for WRITE_OVERLAY_WORD), CF clear. When it is missing or undefined (SYF_EXTERNAL): both FFFFh,
; CF set, and "Overlays generated and no overlay manager included" if there are overlays.
CHECK_OVERLAY_MANAGER:	mov	si, 92h	;@07603
	mov	ah, 0	;@07606
	mov	word ptr ds:[HASH_NAME_SEGMENT], 197h	;@07608
	call	FIND_NAME	;@0760E
	mov	ds, word ptr cs:DATA_SEGMENT	;@07611
	jb	@@1	;@07616
	push	bx	;@07618
	and	bx, 3	;@07619
	shl	bx, 1	;@0761C
	shl	bx, 1	;@0761E
	shl	bx, 1	;@07620
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@07622
	pop	bx	;@07626
	test	byte ptr es:[bx+SY_FLAGS], 10h	;@07627
	je	@@3	;@0762C
@@1:	mov	word ptr ds:[OVRTRAP_FRAME], 0FFFFh	;@0762E
	mov	word ptr ds:[OVRTRAP_OFFSET], 0FFFFh	;@07634
	cmp	word ptr ds:[FIRST_OVERLAY_SEGMENT], -1	;@0763A
	je	@@2	;@0763F
	xor	cx, cx	;@07641
	push	cx	;@07643
	mov	ax, M_NO_OVERLAY_MANAGER	;@07644
	push	ax	;@07647
	call	WARNING	;@07648
@@2:	stc	;@0764B
	ret	;@0764C
@@3:	mov	ax, word ptr es:[bx+SY_OFFSET]	;@0764D
	mov	word ptr ds:[OVRTRAP_OFFSET], ax	;@07651
	mov	bx, word ptr es:[bx]	;@07654
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07657
	mov	bx, word ptr es:[bx]	;@0765B
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0765E
	mov	ax, word ptr es:[bx+GE_PARAGRAPH]	;@07662
	mov	word ptr ds:[OVRTRAP_FRAME], ax	;@07666
	clc	;@07669
	ret	;@0766A

; SEGMENT_EXTENT: for the plain map line, the end address in DL:AX (DH 0) of the combined segment
; led by SI: SI's SG_OFFSET+SD_LENGTH, then each later sort list entry (BX = SI's place in the
; list) with SI as SG_LEADER: combine 2 sets the end to its own end, combine 3-5 add their
; length, others make DL:AX their length when it is larger. BX is left past the last such entry.
SEGMENT_EXTENT:	push	cx	;@0766B
	push	di	;@0766C
	mov	di, si	;@0766D
	sub	ax, ax	;@0766F
	cwd	;@07671
	jmp	short @@4	;@07672
@@1:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@07674
	mov	cl, byte ptr es:[di+SD_ACBP]	;@07678
	and	cl, 1Ch	;@0767C
	cmp	cl, 8	;@0767F
	je	@@4	;@07682
	jb	@@2	;@07684
	cmp	cl, 18h	;@07686
	jae	@@2	;@07689
	add	ax, word ptr es:[di+SD_LENGTH]	;@0768B
	adc	dl, byte ptr es:[di+SD_LENGTH_HI]	;@0768F
	jmp	short @@5	;@07693
@@2:	cmp	dl, byte ptr es:[di+SD_LENGTH_HI]	;@07695
	ja	@@5	;@07699
	jb	@@3	;@0769B
	cmp	ax, word ptr es:[di+SD_LENGTH]	;@0769D
	jae	@@5	;@076A1
@@3:	mov	dl, byte ptr es:[di+SD_LENGTH_HI]	;@076A3
	mov	ax, word ptr es:[di+SD_LENGTH]	;@076A7
	jmp	short @@5	;@076AB
@@4:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@076AD
	mov	ax, word ptr es:[di+SG_OFFSET]	;@076B1
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@076B5
	add	ax, word ptr es:[di+SD_LENGTH]	;@076B9
	mov	dl, byte ptr es:[di+SD_LENGTH_HI]	;@076BD
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@076C1
	adc	dl, byte ptr es:[di+SG_OFFSET_HI]	;@076C5
@@5:	add	bx, 2	;@076C9
	cmp	bx, word ptr ds:[SORT_LIST_END]	;@076CC
	jae	@@6	;@076D0
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@076D2
	mov	di, word ptr es:[bx]	;@076D6
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@076D9
	cmp	si, word ptr es:[di+SG_LEADER]	;@076DD
	je	@@1	;@076E1
@@6:	pop	di	;@076E3
	pop	cx	;@076E4
	ret	;@076E5

; MAP_SEGMENT_LINE: one line of the map's segment list for the segment SI (DI its place in the
; sort list): with the argument 0 the plain line (start, stop, length as linear addresses through
; SEGMENT_EXTENT, or frame:offset and length for a new exe, then name and class); with 1 the
; detailed /s line (frame:offset, length, C=, S=, G=, M=, ACBP=).
MAP_SEGMENT_LINE:	push	bp	;@076E6
	mov	bp, sp	;@076E7
	sub	sp, 1Ah	;@076E9
	push	ax	;@076EC
	push	bx	;@076ED
	push	cx	;@076EE
	push	di	;@076EF
	push	si	;@076F0
	mov	bx, di	;@076F1
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@076F3
	mov	al, byte ptr es:[si+SD_ACBP]	;@076F7
	mov	byte ptr [bp+MSL_ACBP], al	;@076FB
	mov	ax, word ptr es:[si]	;@076FE
	mov	word ptr [bp+MSL_NAME], ax	;@07701
	mov	ax, word ptr es:[si+SD_CLASS]	;@07704
	mov	word ptr [bp+MSL_CLASS], ax	;@07708
	mov	ax, word ptr es:[si+SD_MODULE]	;@0770B
	mov	word ptr [bp+MSL_MODULE], ax	;@0770F
	mov	ax, word ptr es:[si+SD_LENGTH]	;@07712
	mov	word ptr [bp+MSL_LENGTH_LOW], ax	;@07716
	mov	al, byte ptr es:[si+SD_LENGTH_HI]	;@07719
	mov	byte ptr [bp+MSL_LENGTH_HIGH], al	;@0771D
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07720
	mov	ax, word ptr es:[si+SG_OFFSET]	;@07724
	mov	word ptr [bp+MSL_OFFSET_LOW], ax	;@07728
	mov	al, byte ptr es:[si+SG_OFFSET_HI]	;@0772B
	mov	ah, 0	;@0772F
	mov	word ptr [bp+MSL_OFFSET_HIGH], ax	;@07731
	mov	di, word ptr es:[si]	;@07734
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@07737
	test	byte ptr es:[si+SD_ACBP], 0E0h	;@0773B
	jne	@@1	;@07740
	mov	word ptr [bp+MSL_GROUP_NAME], 0FFFFh	;@07742
	mov	word ptr [bp+MSL_FRAME], di	;@07747
	jmp	short @@3	;@0774A
@@1:	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0774C
	mov	ax, word ptr es:[di+GE_GROUP_NAME]	;@07750
	mov	word ptr [bp+MSL_GROUP_NAME], ax	;@07754
	mov	ax, word ptr es:[di+GE_PARAGRAPH]	;@07757
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0775B
	jne	@@2	;@07760
	mov	ax, word ptr es:[di+GE_NUMBER]	;@07762
@@2:	mov	word ptr [bp+MSL_FRAME], ax	;@07766
@@3:	mov	di, word ptr ds:[OUTPUT_POINTER]	;@07769
	mov	al, 20h	;@0776D
	call	PUT_CHAR	;@0776F
	cmp	word ptr [bp+MSL_DETAILED], 1	;@07772
	je	@@6	;@07776
	call	SEGMENT_EXTENT	;@07778
	mov	word ptr [bp+MSL_END_LOW], ax	;@0777B
	mov	word ptr [bp+MSL_END_HIGH], dx	;@0777E
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@07781
	je	@@7	;@07786
	mov	bx, word ptr [bp+MSL_FRAME]	;@07788
	mov	cl, 4	;@0778B
	mov	ax, word ptr [bp+MSL_OFFSET_LOW]	;@0778D
	mov	dx, word ptr [bp+MSL_OFFSET_HIGH]	;@07790
	call	PUT_LINEAR_ADDRESS	;@07793
	mov	ax, word ptr [bp+MSL_END_LOW]	;@07796
	mov	dx, word ptr [bp+MSL_END_HIGH]	;@07799
	cmp	dx, word ptr [bp+MSL_OFFSET_HIGH]	;@0779C
	ja	@@4	;@0779F
	cmp	ax, word ptr [bp+MSL_OFFSET_LOW]	;@077A1
	jbe	@@5	;@077A4
@@4:	sub	ax, 1	;@077A6
	sbb	dx, 0	;@077A9
@@5:	call	PUT_LINEAR_ADDRESS	;@077AC
	mov	ax, word ptr [bp+MSL_END_LOW]	;@077AF
	mov	dx, word ptr [bp+MSL_END_HIGH]	;@077B2
	sub	ax, word ptr [bp+MSL_OFFSET_LOW]	;@077B5
	sbb	dx, word ptr [bp+MSL_OFFSET_HIGH]	;@077B8
	sub	bx, bx	;@077BB
	call	PUT_LINEAR_ADDRESS	;@077BD
	jmp	short @@8	;@077C0
@@6:	jmp	short @@9	;@077C2
@@7:	mov	al, 20h	;@077C4
	call	PUT_CHAR	;@077C6
	mov	ax, word ptr [bp+MSL_FRAME]	;@077C9
	call	PUT_HEX_WORD	;@077CC
	call	PUT_INLINE	;@077CF
	db	1, 3Ah	;@077D2
	mov	ax, word ptr [bp+MSL_OFFSET_LOW]	;@077D4
	call	PUT_HEX_WORD	;@077D7
	call	PUT_INLINE	;@077DA
	db	4, '    '	;@077DD
	mov	ax, word ptr [bp+MSL_END_LOW]	;@077E2
	sub	ax, word ptr [bp+MSL_OFFSET_LOW]	;@077E5
	call	PUT_HEX_WORD	;@077E8
	call	PUT_INLINE	;@077EB
	db	3, 'H  '	;@077EE
@@8:	mov	si, word ptr [bp+MSL_NAME]	;@077F2
	mov	cx, 12h	;@077F5
	call	PUT_NAME_PADDED	;@077F8
	mov	si, word ptr [bp+MSL_CLASS]	;@077FB
	call	PUT_PLAIN_NAME	;@077FE
	jmp	@@15	;@07801
@@9:	mov	ax, word ptr [bp+MSL_FRAME]	;@07804
	call	PUT_HEX_WORD	;@07807
	mov	al, 3Ah	;@0780A
	call	PUT_CHAR	;@0780C
	mov	ax, word ptr [bp+MSL_OFFSET_LOW]	;@0780F
	call	PUT_HEX_WORD	;@07812
	mov	al, 20h	;@07815
	call	PUT_CHAR	;@07817
	xor	ax, ax	;@0781A
	mov	al, byte ptr [bp+MSL_LENGTH_HIGH]	;@0781C
	cmp	al, 0	;@0781F
	je	@@10	;@07821
	call	PUT_HEX_WORD	;@07823
@@10:	mov	ax, word ptr [bp+MSL_LENGTH_LOW]	;@07826
	call	PUT_HEX_WORD	;@07829
	call	PUT_INLINE	;@0782C
	db	3, ' C='	;@0782F
	mov	si, word ptr [bp+MSL_CLASS]	;@07833
	mov	cx, 6	;@07836
	call	PUT_NAME_PADDED	;@07839
	call	PUT_INLINE	;@0783C
	db	2, 53h, 3Dh	;@0783F
	mov	si, word ptr [bp+MSL_NAME]	;@07842
	mov	cx, 0Eh	;@07845
	call	PUT_NAME_PADDED	;@07848
	call	PUT_INLINE	;@0784B
	db	2, 47h, 3Dh	;@0784E
	test	byte ptr [bp+MSL_ACBP], 0E0h	;@07851
	je	@@11	;@07855
	mov	si, word ptr [bp+MSL_GROUP_NAME]	;@07857
	mov	cx, 7	;@0785A
	call	PUT_NAME_PADDED	;@0785D
	jmp	short @@12	;@07860
@@11:	call	PUT_INLINE	;@07862
	db	7, '<none> '	;@07865
@@12:	call	PUT_INLINE	;@0786D
	db	2, 4Dh, 3Dh	;@07870
	mov	si, word ptr [bp+MSL_MODULE]	;@07873
	cmp	si, -1	;@07876
	jne	@@13	;@07879
	call	PUT_INLINE	;@0787B
	db	0Ah, '<none>    '	;@0787E
	jmp	short @@14	;@07889
@@13:	push	si	;@0788B
	and	si, 3	;@0788C
	shl	si, 1	;@0788F
	shl	si, 1	;@07891
	shl	si, 1	;@07893
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@07895
	pop	si	;@07899
	mov	si, word ptr es:[si]	;@0789A
	mov	cx, 0Ah	;@0789D
	call	PUT_NAME_PADDED	;@078A0
@@14:	call	PUT_INLINE	;@078A3
	db	5, 'ACBP='	;@078A6
	mov	al, byte ptr [bp+MSL_ACBP]	;@078AC
	call	PUT_HEX_BYTE	;@078AF
@@15:	call	PUT_NEWLINE	;@078B2
	mov	word ptr ds:[OUTPUT_POINTER], di	;@078B5
	pop	si	;@078B9
	pop	di	;@078BA
	pop	cx	;@078BB
	pop	bx	;@078BC
	pop	ax	;@078BD
	mov	sp, bp	;@078BE
	pop	bp	;@078C0
	ret	2	;@078C1

; MAP_SEGMENTS: the segment list of the map ("Start Stop Length Name Class", and the
; detailed map with /s).
MAP_SEGMENTS:	push	bp	;@078C4
	mov	bp, sp	;@078C5
	sub	sp, 2	;@078C7
	mov	word ptr [bp+MSG_DETAILED], ax	;@078CA
	push	si	;@078CD
	push	di	;@078CE
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@078CF
	call	PUT_NEWLINE	;@078D3
	cmp	word ptr [bp+MSG_DETAILED], 0	;@078D6
	je	@@1	;@078DA
	call	PUT_INLINE	;@078DC
	db	18h, 'Detailed map of segments'	;@078DF
	jmp	short @@3	;@078F8
@@1:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@078FA
	je	@@2	;@078FF
	call	PUT_INLINE	;@07901
	db	'. Start         Length Name               Class'	;@07904
	jmp	short @@3	;@07933
@@2:	call	PUT_INLINE	;@07935
	db	'. Start  Stop   Length Name               Class'	;@07938
@@3:	call	PUT_NEWLINE	;@07967
	call	PUT_NEWLINE	;@0796A
	mov	word ptr ds:[OUTPUT_POINTER], di	;@0796D
	sub	di, di	;@07971
@@4:	cmp	di, word ptr ds:[SORT_LIST_END]	;@07973
	jae	@@7	;@07977
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@07979
	mov	si, word ptr es:[di]	;@0797D
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07980
	mov	ax, word ptr es:[si+SG_LEADER]	;@07984
	cmp	ax, 0FFFFh	;@07988
	je	@@6	;@0798B
	cmp	word ptr [bp+MSG_DETAILED], 1	;@0798D
	je	@@5	;@07991
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@07993
	test	byte ptr es:[si+SD_ACBP], 0E0h	;@07997
	je	@@6	;@0799C
	cmp	ax, si	;@0799E
	jne	@@6	;@079A0
@@5:	push	word ptr [bp+MSG_DETAILED]	;@079A2
	call	MAP_SEGMENT_LINE	;@079A5
@@6:	add	di, 2	;@079A8
	jmp	@@4	;@079AB
@@7:	pop	di	;@079AD
	pop	si	;@079AE
	mov	sp, bp	;@079AF
	pop	bp	;@079B1
	ret	;@079B2

; PUBLIC_SORT_KEYS: for the public symbols SI and DI: AX/BX = their offsets (SY_OFFSET), DL/DH =
; their flags; unless either is absolute (202h), SI/DI = the frame entries of their segments
; (through SG_STUB_SEGMENT for an overlay segment, which sets bit 0 of DL/DH), ES = GROUP_TABLE_SEG.
PUBLIC_SORT_KEYS:	push	si	;@079B3
	and	si, 3	;@079B4
	shl	si, 1	;@079B7
	shl	si, 1	;@079B9
	shl	si, 1	;@079BB
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@079BD
	pop	si	;@079C1
	mov	ax, word ptr es:[si+SY_OFFSET]	;@079C2
	mov	dl, byte ptr es:[si+SY_FLAGS]	;@079C6
	mov	si, word ptr es:[si]	;@079CA
	push	di	;@079CD
	and	di, 3	;@079CE
	shl	di, 1	;@079D1
	shl	di, 1	;@079D3
	shl	di, 1	;@079D5
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@079D7
	pop	di	;@079DB
	mov	bx, word ptr es:[di+SY_OFFSET]	;@079DC
	mov	dh, byte ptr es:[di+SY_FLAGS]	;@079E0
	mov	di, word ptr es:[di]	;@079E4
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@079E7
	and	dx, 202h	;@079EB
	jne	@@3	;@079EF
	cmp	word ptr es:[si+SG_STUB_SEGMENT], -1	;@079F1
	je	@@1	;@079F6
	or	dl, 1	;@079F8
	mov	si, word ptr es:[si+SG_STUB_SEGMENT]	;@079FB
@@1:	mov	si, word ptr es:[si]	;@079FF
	cmp	word ptr es:[di+SG_STUB_SEGMENT], -1	;@07A02
	je	@@2	;@07A07
	or	dh, 1	;@07A09
	mov	di, word ptr es:[di+SG_STUB_SEGMENT]	;@07A0C
@@2:	mov	di, word ptr es:[di]	;@07A10
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07A13
@@3:	ret	;@07A17

; COMPARE_PUBLIC_ADDRESSES: the SORT comparison of the public list (7BEh) for the debug
; information: absolute publics by flags (202h); others by linear address (frame paragraph * 16
; + offset), or paragraph then offset when either is in an overlay (101h).
COMPARE_PUBLIC_ADDRESSES:	push	ax	;@07A18
	push	bx	;@07A19
	push	cx	;@07A1A
	push	dx	;@07A1B
	push	di	;@07A1C
	push	si	;@07A1D
	call	PUBLIC_SORT_KEYS	;@07A1E
	test	dx, 202h	;@07A21
	jne	@@4	;@07A25
	mov	si, word ptr es:[si+GE_PARAGRAPH]	;@07A27
	mov	di, word ptr es:[di+GE_PARAGRAPH]	;@07A2B
	test	dx, 101h	;@07A2F
	je	@@1	;@07A33
	cmp	si, di	;@07A35
	jne	@@3	;@07A37
	jmp	short @@2	;@07A39
@@1:	cmp	si, di	;@07A3B
	je	@@2	;@07A3D
	mov	cl, 4	;@07A3F
	rol	si, cl	;@07A41
	rol	di, cl	;@07A43
	mov	cx, 0Fh	;@07A45
	and	cx, si	;@07A48
	xor	si, cx	;@07A4A
	add	ax, si	;@07A4C
	adc	cl, ch	;@07A4E
	mov	dx, 0Fh	;@07A50
	and	dx, di	;@07A53
	xor	di, dx	;@07A55
	add	bx, di	;@07A57
	adc	dl, dh	;@07A59
	cmp	cx, dx	;@07A5B
	jne	@@3	;@07A5D
@@2:	cmp	ax, bx	;@07A5F
	je	@@5	;@07A61
@@3:	lahf	;@07A63
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@07A64
	sahf	;@07A68
	pop	si	;@07A69
	pop	di	;@07A6A
	pop	dx	;@07A6B
	pop	cx	;@07A6C
	pop	bx	;@07A6D
	pop	ax	;@07A6E
	ret	;@07A6F
@@4:	and	dx, 202h	;@07A70
	cmp	dl, dh	;@07A74
	jne	@@3	;@07A76
	jmp	@@2	;@07A78
@@5:	pop	si	;@07A7A
	pop	di	;@07A7B
	push	di	;@07A7C
	push	si	;@07A7D
	cmp	si, di	;@07A7E
	jmp	@@3	;@07A80

; COMPARE_PUBLIC_VALUES: the SORT comparison of "Publics by Value" (MAP_PUBLICS): absolute
; publics by their flags (202h), others by frame number (GE_NUMBER), then offset, then entry address.
COMPARE_PUBLIC_VALUES:	push	ax	;@07A82
	push	bx	;@07A83
	push	cx	;@07A84
	push	dx	;@07A85
	push	di	;@07A86
	push	si	;@07A87
	call	PUBLIC_SORT_KEYS	;@07A88
	and	dx, 202h	;@07A8B
	jne	@@3	;@07A8F
	mov	cx, word ptr es:[si+GE_NUMBER]	;@07A91
	cmp	cx, word ptr es:[di+GE_NUMBER]	;@07A95
	jne	@@2	;@07A99
@@1:	cmp	ax, bx	;@07A9B
	je	@@4	;@07A9D
@@2:	lahf	;@07A9F
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@07AA0
	sahf	;@07AA4
	pop	si	;@07AA5
	pop	di	;@07AA6
	pop	dx	;@07AA7
	pop	cx	;@07AA8
	pop	bx	;@07AA9
	pop	ax	;@07AAA
	ret	;@07AAB
@@3:	cmp	dh, dl	;@07AAC
	jne	@@2	;@07AAE
	jmp	@@1	;@07AB0
@@4:	pop	si	;@07AB2
	pop	di	;@07AB3
	push	di	;@07AB4
	push	si	;@07AB5
	cmp	si, di	;@07AB6
	jmp	@@2	;@07AB8

; COMPARE_VALUES_3: the SORT comparison of "Publics by Value" under /3 (in place of
; COMPARE_PUBLIC_VALUES): the publics' segment frames (absolute ones as they are), then offsets.
COMPARE_VALUES_3:	push	ax	;@07ABA
	push	bx	;@07ABB
	push	cx	;@07ABC
	push	dx	;@07ABD
	push	di	;@07ABE
	push	si	;@07ABF
	push	si	;@07AC0
	and	si, 3	;@07AC1
	shl	si, 1	;@07AC4
	shl	si, 1	;@07AC6
	shl	si, 1	;@07AC8
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@07ACA
	pop	si	;@07ACE
	push	word ptr es:[si+SY_OFFSET+2]	;@07ACF
	push	word ptr es:[si+SY_OFFSET]	;@07AD3
	mov	dl, byte ptr es:[si+SY_FLAGS]	;@07AD7
	mov	si, word ptr es:[si]	;@07ADB
	push	di	;@07ADE
	and	di, 3	;@07ADF
	shl	di, 1	;@07AE2
	shl	di, 1	;@07AE4
	shl	di, 1	;@07AE6
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@07AE8
	pop	di	;@07AEC
	mov	ax, word ptr es:[di+SY_OFFSET]	;@07AED
	mov	bx, word ptr es:[di+SY_OFFSET+2]	;@07AF1
	mov	dh, byte ptr es:[di+SY_FLAGS]	;@07AF5
	mov	di, word ptr es:[di]	;@07AF9
	and	dx, 202h	;@07AFC
	cmp	dx, 202h	;@07B00
	je	@@5	;@07B04
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07B06
	or	dl, dl	;@07B0A
	jne	@@1	;@07B0C
	mov	si, word ptr es:[si]	;@07B0E
@@1:	or	dh, dh	;@07B11
	jne	@@2	;@07B13
	mov	di, word ptr es:[di]	;@07B15
@@2:	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07B18
	sub	cx, cx	;@07B1C
	or	dl, dl	;@07B1E
	jne	@@3	;@07B20
	mov	cx, word ptr es:[si+GE_NUMBER]	;@07B22
@@3:	or	dh, dh	;@07B26
	mov	dx, 0	;@07B28
	jne	@@4	;@07B2B
	mov	dx, word ptr es:[di+GE_NUMBER]	;@07B2D
@@4:	cmp	cx, dx	;@07B31
@@5:	pop	cx	;@07B33
	pop	dx	;@07B34
	jne	@@6	;@07B35
	cmp	bx, dx	;@07B37
	jne	@@6	;@07B39
	cmp	ax, cx	;@07B3B
	je	@@7	;@07B3D
@@6:	lahf	;@07B3F
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@07B40
	sahf	;@07B44
	pop	si	;@07B45
	pop	di	;@07B46
	pop	dx	;@07B47
	pop	cx	;@07B48
	pop	bx	;@07B49
	pop	ax	;@07B4A
	ret	;@07B4B
@@7:	pop	si	;@07B4C
	pop	di	;@07B4D
	push	di	;@07B4E
	push	si	;@07B4F
	cmp	si, di	;@07B50
	jmp	@@6	;@07B52

; COMPARE_PUBLIC_NAMES: the SORT comparison of the map's "Publics by Name": the two publics'
; names.
COMPARE_PUBLIC_NAMES:	push	ax	;@07B54
	push	bx	;@07B55
	push	cx	;@07B56
	push	di	;@07B57
	push	si	;@07B58
	push	ds	;@07B59
	push	di	;@07B5A
	and	di, 3	;@07B5B
	shl	di, 1	;@07B5E
	shl	di, 1	;@07B60
	shl	di, 1	;@07B62
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@07B64
	pop	di	;@07B68
	mov	di, word ptr es:[di+SY_NAME]	;@07B69
	push	si	;@07B6D
	and	si, 3	;@07B6E
	shl	si, 1	;@07B71
	shl	si, 1	;@07B73
	shl	si, 1	;@07B75
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@07B77
	pop	si	;@07B7B
	mov	si, word ptr es:[si+SY_NAME]	;@07B7C
	push	di	;@07B80
	and	di, 3	;@07B81
	shl	di, 1	;@07B84
	shl	di, 1	;@07B86
	shl	di, 1	;@07B88
	mov	es, word ptr [di+NAME_POOL_SEGMENTS]	;@07B8A
	pop	di	;@07B8E
	inc	di	;@07B8F
	inc	di	;@07B90
	push	si	;@07B91
	and	si, 3	;@07B92
	shl	si, 1	;@07B95
	shl	si, 1	;@07B97
	shl	si, 1	;@07B99
	mov	ds, word ptr [si+NAME_POOL_SEGMENTS]	;@07B9B
	pop	si	;@07B9F
	inc	si	;@07BA0
	inc	si	;@07BA1
	lodsb	;@07BA2
	cmp	al, byte ptr es:[di]	;@07BA3
	lahf	;@07BA6
	jbe	@@1	;@07BA7
	mov	al, byte ptr es:[di]	;@07BA9
@@1:	inc	di	;@07BAC
	mov	cl, al	;@07BAD
	xor	ch, ch	;@07BAF
@@2:	lodsb	;@07BB1
	mov	bl, byte ptr es:[di]	;@07BB2
	inc	di	;@07BB5
	or	al, 20h	;@07BB6
	or	bl, 20h	;@07BB8
	cmp	al, bl	;@07BBB
	jne	@@3	;@07BBD
	loop	@@2	;@07BBF
	sahf	;@07BC1
@@3:	pop	ds	;@07BC2
	lahf	;@07BC3
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@07BC4
	sahf	;@07BC8
	pop	si	;@07BC9
	pop	di	;@07BCA
	pop	cx	;@07BCB
	pop	bx	;@07BCC
	pop	ax	;@07BCD
	ret	;@07BCE

; BUILD_PUBLIC_LIST: refill the sort list (7BCh/7BEh) with the public symbols of linked modules
; (and, for NE output, referenced imports), for the sorts that follow.
BUILD_PUBLIC_LIST:	push	si	;@07BCF
	push	di	;@07BD0
	mov	word ptr ds:[SORT_LIST_END], 0	;@07BD1
	sub	si, si	;@07BD7
	push	si	;@07BD9
	mov	bx, 754h	;@07BDA
	jmp	short @@7	;@07BDD
@@1:	mov	bx, word ptr es:[si+SY_IMPORT]	;@07BDF
	mov	es, word ptr ds:[IMPORT_TABLE_SEG]	;@07BE3
	cmp	word ptr es:[bx+IMP_REFERENCED], 0	;@07BE7
	jne	@@4	;@07BEC
	jmp	short @@6	;@07BEE
@@2:	push	bx	;@07BF0
	push	si	;@07BF1
	and	si, 3	;@07BF2
	shl	si, 1	;@07BF5
	shl	si, 1	;@07BF7
	shl	si, 1	;@07BF9
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@07BFB
	pop	si	;@07BFF
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@07C00
	je	@@3	;@07C05
	test	byte ptr es:[si+SY_FLAGS], 20h	;@07C07
	jne	@@1	;@07C0C
@@3:	test	byte ptr es:[si+SY_FLAGS], 14h	;@07C0E
	jne	@@6	;@07C13
	mov	bx, word ptr es:[si+SY_IMPORT]	;@07C15
	cmp	bx, -1	;@07C19
	je	@@6	;@07C1C
	push	bx	;@07C1E
	and	bx, 3	;@07C1F
	shl	bx, 1	;@07C22
	shl	bx, 1	;@07C24
	shl	bx, 1	;@07C26
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@07C28
	pop	bx	;@07C2C
	cmp	word ptr es:[bx+MD_LINK_ORDER], 2	;@07C2D
	jb	@@6	;@07C32
@@4:	mov	di, 2	;@07C34
	push	di	;@07C37
	mov	di, 7BCh	;@07C38
	call	POOL_ALLOC	;@07C3B
	jae	@@5	;@07C3E
	call	TABLE_OVERFLOW	;@07C40
@@5:	mov	word ptr es:[di], si	;@07C43
@@6:	pop	bx	;@07C46
	add	si, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@07C47
@@7:	cmp	si, word ptr [bx+PL_FREE]	;@07C4B
	jb	@@2	;@07C4E
	cmp	bx, 764h	;@07C50
	ja	@@8	;@07C54
	add	bx, 8	;@07C56
	pop	si	;@07C59
	inc	si	;@07C5A
	push	si	;@07C5B
	jmp	@@7	;@07C5C
@@8:	pop	si	;@07C5E
	pop	di	;@07C5F
	pop	si	;@07C60
	ret	;@07C61

; PUBLIC_ADDRESS: the address of the public at ES:SI: AX its frame, CX the offset's low word, BX its
; high word, DL its SY_FLAGS, DH 0. The frame is the GE_PARAGRAPH (GE_NUMBER for a new exe) of its
; segment's frame, through SG_STUB_SEGMENT for an overlay public; for an absolute public
; (SYF_ABSOLUTE) its SY_SEGMENT frame; for a segment of alignment 0 its SG_ABS_FRAME, with DH = 1.
; All of AX, BX, CX, DX zero for an imported public (SYF_IMPORTED).
PUBLIC_ADDRESS:	xor	ax, ax	;@07C62
	cwd	;@07C64
	test	byte ptr es:[si+SY_FLAGS], 20h	;@07C65
	je	@@1	;@07C6A
	mov	cx, ax	;@07C6C
	mov	bx, ax	;@07C6E
	ret	;@07C70
@@1:	push	si	;@07C71
	mov	cx, word ptr es:[si+SY_OFFSET]	;@07C72
	mov	bx, word ptr es:[si+SY_OFFSET+2]	;@07C76
	mov	dl, byte ptr es:[si+SY_FLAGS]	;@07C7A
	mov	si, word ptr es:[si]	;@07C7E
	test	dl, 2	;@07C81
	jne	@@5	;@07C84
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07C86
	cmp	word ptr es:[si+SG_STUB_SEGMENT], -1	;@07C8A
	je	@@2	;@07C8F
	mov	si, word ptr es:[si+SG_STUB_SEGMENT]	;@07C91
@@2:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@07C95
	mov	al, byte ptr es:[si+SD_ACBP]	;@07C99
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07C9D
	mov	si, word ptr es:[si]	;@07CA1
	test	al, 0E0h	;@07CA4
	je	@@4	;@07CA6
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07CA8
	mov	ax, word ptr es:[si+GE_PARAGRAPH]	;@07CAC
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@07CB0
	je	@@3	;@07CB5
	mov	ax, word ptr es:[si+GE_NUMBER]	;@07CB7
@@3:	pop	si	;@07CBB
	ret	;@07CBC
@@4:	mov	dh, 1	;@07CBD
@@5:	mov	ax, si	;@07CBF
	jmp	@@3	;@07CC1

; MAP_PUBLICS: the publics of the map, by name and by value ("idle" for unused ones).
MAP_PUBLICS:	call	BUILD_PUBLIC_LIST	;@07CC3
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@07CC6
	call	PUT_INLINE	;@07CCA
	db	'!  Address         Publics by Name'	;@07CCD
	mov	bp, offset COMPARE_PUBLIC_NAMES	;@07CEF
	call	@@1	;@07CF2
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@07CF5
	call	PUT_INLINE	;@07CF9
	db	'"  Address         Publics by Value'	;@07CFC
	mov	bp, offset COMPARE_PUBLIC_VALUES	;@07D1F
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@07D22
	je	@@1	;@07D27
	mov	bp, offset COMPARE_VALUES_3	;@07D29
	call	@@1	;@07D2C
	ret	;@07D2F
@@1:	push	di	;@07D30
	mov	cx, word ptr ds:[SORT_LIST_END]	;@07D31
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@07D35
	call	SORT	;@07D39
	pop	di	;@07D3C
	call	PUT_NEWLINE	;@07D3D
	call	PUT_NEWLINE	;@07D40
	sub	bx, bx	;@07D43
	jmp	short @@7	;@07D45
@@2:	mov	al, 20h	;@07D47
	call	PUT_CHAR	;@07D49
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@07D4C
	mov	si, word ptr es:[bx]	;@07D50
	push	bx	;@07D53
	push	si	;@07D54
	and	si, 3	;@07D55
	shl	si, 1	;@07D58
	shl	si, 1	;@07D5A
	shl	si, 1	;@07D5C
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@07D5E
	pop	si	;@07D62
	push	word ptr es:[si+SY_NAME]	;@07D63
	call	PUBLIC_ADDRESS	;@07D67
	call	PUT_HEX_WORD	;@07D6A
	mov	al, 3Ah	;@07D6D
	call	PUT_CHAR	;@07D6F
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@07D72
	je	@@3	;@07D77
	xchg	ax, bx	;@07D79
	call	PUT_HEX_DIGIT	;@07D7A
@@3:	xchg	ax, cx	;@07D7D
	call	PUT_HEX_WORD	;@07D7E
	cmp	byte ptr ds:[MAP_DETAILED_SEGMENTS], 1	;@07D81
	jne	@@4	;@07D86
	test	dl, 1	;@07D88
	jne	@@4	;@07D8B
	call	PUT_INLINE	;@07D8D
	db	7, ' idle  '	;@07D90
	jmp	short @@6	;@07D98
@@4:	test	dl, 2	;@07D9A
	jne	@@5	;@07D9D
	call	PUT_INLINE	;@07D9F
	db	7, '       '	;@07DA2
	jmp	short @@6	;@07DAA
@@5:	call	PUT_INLINE	;@07DAC
	db	7, '  Abs  '	;@07DAF
@@6:	pop	si	;@07DB7
	call	PUT_SYMBOL_NAME	;@07DB8
	call	PUT_NEWLINE	;@07DBB
	pop	bx	;@07DBE
	add	bx, 2	;@07DBF
@@7:	cmp	bx, word ptr ds:[SORT_LIST_END]	;@07DC2
	jae	@@8	;@07DC6
	jmp	@@2	;@07DC8
@@8:	call	PUT_NEWLINE	;@07DCB
	mov	word ptr ds:[OUTPUT_POINTER], di	;@07DCE
	ret	;@07DD2

; PUT_SEGTABLE_ENTRY: put the 8-byte entry at 695h in the segment table, and its address in the
; relocation table.
PUT_SEGTABLE_ENTRY:	push	si	;@07DD3
	push	di	;@07DD4
	push	ax	;@07DD5
	push	bx	;@07DD6
	push	cx	;@07DD7
	push	dx	;@07DD8
	mov	cl, 3	;@07DD9
	dec	ax	;@07DDB
	shl	ax, cl	;@07DDC
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07DDE
	mov	bx, word ptr ds:[EXEINFO_SEGMENT]	;@07DE2
	mov	dx, word ptr es:[bx+SG_OFFSET]	;@07DE6
	mov	cl, 4	;@07DEA
	shr	dx, cl	;@07DEC
	mov	bx, word ptr es:[bx]	;@07DEE
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07DF1
	add	dx, word ptr es:[bx+GE_PARAGRAPH]	;@07DF5
	mov	word ptr ds:[RELOCATION_ITEM], ax	;@07DF9
	mov	word ptr ds:[RELOCATION_ITEM+2], dx	;@07DFC
	xchg	ax, cx	;@07E00
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@07E01
	mov	ax, 8	;@07E05
	mov	si, 697h	;@07E08
	call	IMAGE_PUT_BUFFER	;@07E0B
	inc	word ptr ds:[EXE_RELOC_COUNT]	;@07E0E
	mov	ax, word ptr ds:[RELOC_FILE_POS]	;@07E12
	mov	dx, word ptr ds:[RELOC_FILE_POS+2]	;@07E15
	mov	cx, 4	;@07E19
	add	word ptr ds:[RELOC_FILE_POS], cx	;@07E1C
	adc	word ptr ds:[RELOC_FILE_POS+2], 0	;@07E20
	mov	si, 498h	;@07E25
	call	IMAGE_WRITE	;@07E28
	pop	dx	;@07E2B
	pop	cx	;@07E2C
	pop	bx	;@07E2D
	pop	ax	;@07E2E
	pop	di	;@07E2F
	pop	si	;@07E30
	ret	;@07E31

; SEGTABLE_ENTRY: the overlay manager's segment table entry of the frame entry DI (ES =
; GROUP_TABLE_SEG): its paragraph, start offset (GE_FRAME_OFFSET), end offset (start nibble +
; GE_SIZE) and flags (1 kind 1 or 2, code or stub; 2 a stub frame ending at 20h or later; 4 kind
; FEh, an extra frame), written as entry GE_NUMBER by PUT_SEGTABLE_ENTRY.
SEGTABLE_ENTRY:	push	si	;@07E32
	push	di	;@07E33
	mov	ax, word ptr es:[di+GE_PARAGRAPH]	;@07E34
	mov	word ptr ds:[SEGTABLE_ENT_FRAME], ax	;@07E38
	mov	ax, word ptr es:[di+GE_FRAME_OFFSET]	;@07E3B
	mov	word ptr ds:[SEGTABLE_ENT_MIN_OFFSET], ax	;@07E3F
	mov	si, 0Fh	;@07E42
	and	si, ax	;@07E45
	add	si, word ptr es:[di+GE_SIZE]	;@07E47
	mov	word ptr ds:[SEGTABLE_ENT_MAX_OFFSET], si	;@07E4B
	sub	dx, dx	;@07E4F
	mov	cl, byte ptr es:[di+GE_KIND]	;@07E51
	cmp	cl, 0FEh	;@07E55
	jne	@@1	;@07E58
	or	dx, 4	;@07E5A
@@1:	cmp	cl, 0	;@07E5D
	jle	@@2	;@07E60
	or	dx, 1	;@07E62
	cmp	cl, 2	;@07E65
	jl	@@2	;@07E68
	cmp	si, 20h	;@07E6A
	jb	@@2	;@07E6D
	or	dx, 2	;@07E6F
@@2:	mov	word ptr ds:[SEGTABLE_ENT_FLAGS], dx	;@07E72
	mov	ax, word ptr es:[di+GE_NUMBER]	;@07E76
	call	PUT_SEGTABLE_ENTRY	;@07E7A
	pop	di	;@07E7D
	pop	si	;@07E7E
	ret	;@07E7F

; WRITE_PROGRAM_NAME: write 12 bytes of the output file's name from after its last backslash at
; __EXENAME__ in _EXEINFO_; with __EXEDATE__ also today's date from DOS (EXE_DATE_MONTH_DAY,
; EXE_DATE_YEAR, 4 bytes) at __EXEDATE__.
WRITE_PROGRAM_NAME:	mov	bx, word ptr ds:[EXENAME_NAME]	;@07E80
	push	bx	;@07E84
	and	bx, 3	;@07E85
	shl	bx, 1	;@07E88
	shl	bx, 1	;@07E8A
	shl	bx, 1	;@07E8C
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@07E8E
	pop	bx	;@07E92
	mov	cx, word ptr es:[bx+SY_OFFSET]	;@07E93
	mov	si, word ptr ds:[EXEINFO_SEGMENT]	;@07E97
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07E9B
	mov	si, word ptr es:[si]	;@07E9F
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07EA2
	mov	dx, word ptr es:[si+GE_PARAGRAPH]	;@07EA6
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@07EAA
	push	dx	;@07EAE
	push	ds	;@07EAF
	mov	si, word ptr ds:[OUTPUT_NAME_LIST]	;@07EB0
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@07EB4
	mov	di, ds	;@07EB8
	mov	ds, word ptr [bx]	;@07EBA
	push	bx	;@07EBC
	lea	si, [si+2]	;@07EBD
	cld	;@07EC0
@@1:	mov	bx, si	;@07EC1
@@2:	lodsb	;@07EC3
	cmp	al, 5Ch	;@07EC4
	je	@@1	;@07EC6
	or	al, al	;@07EC8
	jne	@@2	;@07ECA
	mov	si, bx	;@07ECC
	mov	ax, 0Ch	;@07ECE
	pop	bx	;@07ED1
	pop	ds	;@07ED2
	call	IMAGE_PUT	;@07ED3
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 8	;@07ED6
	je	@@4	;@07EDC
	mov	ah, 2Ah	;@07EDE
	int	21h	;@07EE0
	mov	word ptr ds:[EXE_DATE_MONTH_DAY], dx	;@07EE2
	mov	word ptr ds:[EXE_DATE_YEAR], cx	;@07EE6
	mov	bx, word ptr ds:[EXEDATE_NAME]	;@07EEA
	push	bx	;@07EEE
	and	bx, 3	;@07EEF
	shl	bx, 1	;@07EF2
	shl	bx, 1	;@07EF4
	shl	bx, 1	;@07EF6
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@07EF8
	pop	bx	;@07EFC
	mov	cx, word ptr es:[bx+SY_OFFSET]	;@07EFD
	pop	dx	;@07F01
	mov	ax, 4	;@07F02
	mov	si, 40Ch	;@07F05
	call	IMAGE_PUT_BUFFER	;@07F08
@@3:	ret	;@07F0B
@@4:	add	sp, 2	;@07F0C
	jmp	@@3	;@07F0F

; WRITE_OVERLAY_TABLES: fill in the overlay manager's segment table (an entry for each
; resident segment) and the program's file name, as PREPARE_OVERLAY_TABLES asked.
WRITE_OVERLAY_TABLES:	cmp	word ptr ds:[WANT_SEGMENT_TABLE], 1	;@07F11
	je	@@1	;@07F16
	cmp	word ptr ds:[WANT_PROGRAM_NAME], 1	;@07F18
	je	@@4	;@07F1D
	ret	;@07F1F
@@1:	mov	bx, word ptr ds:[EXEINFO_SEGMENT]	;@07F20
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07F24
	mov	ax, word ptr es:[bx+SG_OFFSET]	;@07F28
	mov	bx, word ptr es:[bx]	;@07F2C
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07F2F
	mov	dx, word ptr es:[bx+GE_PARAGRAPH]	;@07F33
	mov	cl, 4	;@07F37
	shr	ax, cl	;@07F39
	add	dx, ax	;@07F3B
	mov	word ptr ds:[SEGTABLE_PARAGRAPH], dx	;@07F3D
	sub	si, si	;@07F41
	jmp	short @@3	;@07F43
@@2:	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07F45
	cmp	byte ptr es:[si+GE_KIND], 3	;@07F49
	jge	@@4	;@07F4E
	mov	di, si	;@07F50
	call	SEGTABLE_ENTRY	;@07F52
	add	si, 14h	;@07F55
@@3:	cmp	si, word ptr ds:[GROUP_TABLE_END]	;@07F58
	jb	@@2	;@07F5C
@@4:	cmp	word ptr ds:[WANT_PROGRAM_NAME], 1	;@07F5E
	jne	@@5	;@07F63
	call	WRITE_PROGRAM_NAME	;@07F65
@@5:	ret	;@07F68

; WRITE_OVERLAY_WORD: the word at 47Ch at the address 476h:478h, when there is one.
WRITE_OVERLAY_WORD:	mov	dx, word ptr ds:[OVRTRAP_FRAME]	;@07F69
	cmp	dx, -1	;@07F6D
	je	@@1	;@07F70
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@07F72
	mov	cx, word ptr ds:[OVRTRAP_OFFSET]	;@07F76
	mov	ax, 2	;@07F7A
	mov	si, 47Ch	;@07F7D
	call	IMAGE_PUT_BUFFER	;@07F80
@@1:	ret	;@07F83

; OVERLAY_STUB_HEADER: write the 32-byte header (672h-691h) at the start of the stub segment of the
; overlay frame BX (DI its first segment): INT 3Fh, the overlay's offset from the first overlay
; (OVERLAY_STUB_FRAME), its size, its relocation bytes, and how many 5-byte stub entries follow.
OVERLAY_STUB_HEADER:	push	ax	;@07F84
	push	bx	;@07F85
	push	cx	;@07F86
	push	dx	;@07F87
	push	di	;@07F88
	push	si	;@07F89
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07F8A
	mov	si, word ptr es:[di+SG_STUB_SEGMENT]	;@07F8E
	mov	si, word ptr es:[si]	;@07F92
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07F95
	mov	ax, word ptr es:[bx+GE_PARAGRAPH]	;@07F99
	mov	cl, byte ptr es:[bx+GE_PARAGRAPH_HI]	;@07F9D
	mov	ch, 0	;@07FA1
	sub	ax, word ptr ds:[OVERLAY_STUB_FRAME]	;@07FA3
	sbb	cl, ch	;@07FA7
	mov	ch, 4	;@07FA9
@@1:	shl	ax, 1	;@07FAB
	rcl	cl, 1	;@07FAD
	dec	ch	;@07FAF
	jne	@@1	;@07FB1
	mov	word ptr ds:[STUB_OVERLAY_FILE_POS], ax	;@07FB3
	mov	word ptr ds:[STUB_OVERLAY_FILE_POS+2], cx	;@07FB6
	mov	ax, word ptr es:[bx+GE_SIZE]	;@07FBA
	mov	word ptr ds:[STUB_CODE_SIZE], ax	;@07FBE
	mov	ax, word ptr es:[bx+GE_RELOC_COUNT]	;@07FC1
	shl	ax, 1	;@07FC5
	mov	word ptr ds:[STUB_FIXUP_BYTES], ax	;@07FC7
	mov	ax, word ptr es:[si+GE_SIZE]	;@07FCA
	sub	ax, 20h	;@07FCE
	mov	cx, 5	;@07FD1
	sub	dx, dx	;@07FD4
	div	cx	;@07FD6
	mov	word ptr ds:[STUB_ENTRY_COUNT], ax	;@07FD8
	mov	dx, word ptr es:[si+GE_PARAGRAPH]	;@07FDB
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@07FDF
	sub	cx, cx	;@07FE3
	mov	ax, 20h	;@07FE5
	mov	si, 672h	;@07FE8
	call	IMAGE_PUT_BUFFER	;@07FEB
	pop	si	;@07FEE
	pop	di	;@07FEF
	pop	dx	;@07FF0
	pop	cx	;@07FF1
	pop	bx	;@07FF2
	pop	ax	;@07FF3
	ret	;@07FF4

; OVERLAY_STUB_ENTRIES: a 5-byte stub entry (an INT 3Fh and the offset) for each public of the
; overlay.
OVERLAY_STUB_ENTRIES:	push	ax	;@07FF5
	push	bx	;@07FF6
	push	cx	;@07FF7
	push	dx	;@07FF8
	push	di	;@07FF9
	push	si	;@07FFA
	mov	byte ptr ds:[STUB_ENTRY_ZERO], 0	;@07FFB
	mov	bx, word ptr ds:[OVERLAY_INT_INSTRUCTION]	;@08000
	mov	word ptr ds:[STUB_ENTRY_INT3F], bx	;@08004
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@08008
	mov	si, word ptr es:[di+SG_STUB_SEGMENT]	;@0800C
	mov	di, word ptr es:[si]	;@08010
	mov	si, word ptr es:[si+SG_PUBLICS]	;@08013
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@08017
	mov	dx, word ptr es:[di+GE_PARAGRAPH]	;@0801B
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@0801F
@@1:	cmp	si, -1	;@08023
	je	@@2	;@08026
	push	si	;@08028
	and	si, 3	;@08029
	shl	si, 1	;@0802C
	shl	si, 1	;@0802E
	shl	si, 1	;@08030
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@08032
	pop	si	;@08036
	push	word ptr es:[si+SY_NEXT_IN_SEGMENT]	;@08037
	mov	ax, word ptr es:[si+SY_OFFSET]	;@0803B
	mov	word ptr ds:[STUB_ENTRY_OFFSET], ax	;@0803F
	mov	cx, word ptr es:[si+SY_STUB_OFFSET]	;@08042
	mov	ax, 5	;@08046
	mov	si, 692h	;@08049
	call	IMAGE_PUT_BUFFER	;@0804C
	pop	si	;@0804F
	jmp	@@1	;@08050
@@2:	pop	si	;@08052
	pop	di	;@08053
	pop	dx	;@08054
	pop	cx	;@08055
	pop	bx	;@08056
	pop	ax	;@08057
	ret	;@08058

; OVERLAY_DATA_SIZE: DX:AX = the bytes from the first overlay (FIRST_OVERLAY_SEGMENT, 16 *
; GE_PARAGRAPH) to the end of the image (IMAGE_SIZE), rounded up to a paragraph; 0 with no overlays.
OVERLAY_DATA_SIZE:	push	bx	;@08059
	push	cx	;@0805A
	mov	bx, word ptr ds:[FIRST_OVERLAY_SEGMENT]	;@0805B
	cmp	bx, -1	;@0805F
	jne	@@1	;@08062
	sub	ax, ax	;@08064
	cwd	;@08066
	jmp	short @@2	;@08067
@@1:	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@08069
	mov	ax, 10h	;@0806D
	mul	word ptr es:[bx+GE_PARAGRAPH]	;@08070
	xchg	ax, bx	;@08074
	mov	cx, dx	;@08075
	mov	dx, word ptr ds:[IMAGE_SIZE+2]	;@08077
	mov	ax, word ptr ds:[IMAGE_SIZE]	;@0807B
	sub	ax, bx	;@0807E
	sbb	dx, cx	;@08080
	add	ax, 0Fh	;@08082
	adc	dx, 0	;@08085
	and	al, 0F0h	;@08088
@@2:	pop	cx	;@0808A
	pop	bx	;@0808B
	ret	;@0808C

; WRITE_FBOV_HEADER: build the 14-byte header at 664h ('FBOV', the overlay data's size
; (OVERLAY_DATA_SIZE), the segment table's file offset and its entry count, 0 and 0 with no table)
; and write it at FBOV_HEADER_PARAGRAPH.
WRITE_FBOV_HEADER:	push	si	;@0808D
	push	di	;@0808E
	mov	di, 664h	;@0808F
	mov	word ptr [di], 4246h	;@08092
	mov	word ptr [di+2], 564Fh	;@08096
	call	OVERLAY_DATA_SIZE	;@0809B
	mov	word ptr [di+4], ax	;@0809E
	mov	word ptr [di+6], dx	;@080A1
	mov	dx, word ptr ds:[SEGTABLE_PARAGRAPH]	;@080A4
	cmp	dx, -1	;@080A8
	jne	@@1	;@080AB
	sub	ax, ax	;@080AD
	cwd	;@080AF
	sub	cx, cx	;@080B0
	jmp	short @@3	;@080B2
@@1:	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@080B4
	mov	ax, 10h	;@080B8
	mul	dx	;@080BB
	mov	bx, word ptr ds:[FIRST_OVERLAY_SEGMENT]	;@080BD
	cmp	bx, -1	;@080C1
	je	@@2	;@080C4
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@080C6
	mov	cx, word ptr es:[bx+GE_NUMBER]	;@080CA
	dec	cx	;@080CE
	jmp	short @@3	;@080CF
@@2:	mov	cx, word ptr ds:[NE_SEGMENT_COUNT]	;@080D1
@@3:	mov	word ptr [di+8], ax	;@080D5
	mov	word ptr [di+0Ah], dx	;@080D8
	mov	word ptr [di+0Ch], cx	;@080DB
	mov	ax, 0Eh	;@080DE
	xor	cx, cx	;@080E1
	mov	dx, word ptr ds:[FBOV_HEADER_PARAGRAPH]	;@080E3
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@080E7
	mov	si, 664h	;@080EB
	call	IMAGE_PUT_BUFFER	;@080EE
	pop	di	;@080F1
	pop	si	;@080F2
	ret	;@080F3

; WRITE_OVERLAY_STUBS: for each overlay frame from FIRST_OVERLAY_SEGMENT on, its stub header and
; stub entries; then the FBOV header, which is also written with no overlays when the overlay
; manager's segment table is wanted (WANT_SEGMENT_TABLE).
WRITE_OVERLAY_STUBS:	push	si	;@080F4
	push	di	;@080F5
	mov	bx, word ptr ds:[FIRST_OVERLAY_SEGMENT]	;@080F6
	cmp	bx, -1	;@080FA
	jne	@@1	;@080FD
	cmp	word ptr ds:[WANT_SEGMENT_TABLE], 1	;@080FF
	je	@@3	;@08104
	jmp	short @@4	;@08106
@@1:	push	ds	;@08108
	pop	es	;@08109
	xor	ax, ax	;@0810A
	mov	cx, 20h	;@0810C
	mov	di, 672h	;@0810F
	rep stosb	;@08112
	mov	ax, word ptr ds:[OVERLAY_INT_INSTRUCTION]	;@08114
	mov	word ptr ds:[STUB_HEADER_INT3F], ax	;@08117
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0811A
	mov	ax, word ptr es:[bx+GE_PARAGRAPH]	;@0811E
	mov	word ptr ds:[OVERLAY_STUB_FRAME], ax	;@08122
@@2:	mov	di, word ptr es:[bx+GE_FIRST_SEGMENT]	;@08125
	call	OVERLAY_STUB_HEADER	;@08129
	call	OVERLAY_STUB_ENTRIES	;@0812C
	add	bx, 14h	;@0812F
	cmp	bx, word ptr ds:[GROUP_TABLE_END]	;@08132
	jae	@@3	;@08136
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@08138
	jmp	@@2	;@0813C
@@3:	call	WRITE_FBOV_HEADER	;@0813E
@@4:	pop	di	;@08141
	pop	si	;@08142
	ret	;@08143

; OPEN_MAP_FILE: create the map file (unless /x), its handle in [20h].
OPEN_MAP_FILE:	cmp	byte ptr ds:[MAP_FILE_WANTED], 1	;@08144
	jne	@@1	;@08149
	push	ds	;@0814B
	mov	dx, word ptr ds:[MAP_NAME_LIST]	;@0814C
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@08150
	mov	ds, word ptr [bx]	;@08154
	add	dx, 2	;@08156
	mov	ah, 3Ch	;@08159
	xor	cx, cx	;@0815B
	call	OPEN_FILE	;@0815D
	pop	ds	;@08160
	mov	word ptr ds:[MAP_FILE_HANDLE], ax	;@08161
@@1:	ret	;@08164
; PREDEFINE_NAMES: hash the linker's own names from the table at 197h:11Eh (1Ch PN entries), each
; name entry into its PN_VARIABLE: the segment, class and group names (CODE, DGROUP, BSS, STACK,
; _TEXT, ...; flag 80h), the floating-point fixup names FIARQQ...FJCRQQ, WEP and __WEP. Then
; rewrite the text of the '????' entry (OVERLAY_CLASS_NAME) as ':OVY' (inferred: so that no
; object's class name can match it).
PREDEFINE_NAMES:	mov	di, 11Eh	;@08165
	mov	cx, 1Ch	;@08168
	mov	ax, 197h	;@0816B
	mov	es, ax	;@0816E
@@1:	mov	si, word ptr es:[di]	;@08170
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@08173
	push	cx	;@08177
	push	di	;@08178
	mov	ah, byte ptr es:[di+PN_FLAGS]	;@08179
	call	HASH_NAME	;@0817D
	pop	di	;@08180
	pop	cx	;@08181
	mov	ax, 197h	;@08182
	mov	es, ax	;@08185
	mov	si, word ptr es:[di+PN_VARIABLE]	;@08187
	mov	word ptr [si], bx	;@0818B
	dec	cx	;@0818D
	je	@@2	;@0818E
	add	di, 5	;@08190
	jmp	@@1	;@08193
@@2:	mov	bx, word ptr ds:[OVERLAY_CLASS_NAME]	;@08195
	push	bx	;@08199
	and	bx, 3	;@0819A
	shl	bx, 1	;@0819D
	shl	bx, 1	;@0819F
	shl	bx, 1	;@081A1
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@081A3
	pop	bx	;@081A7
	mov	word ptr es:[bx+NM_TEXT], 4F3Ah	;@081A8
	mov	word ptr es:[bx+NM_TEXT+2], 5956h	;@081AE
	ret	;@081B4
; DEFINE_EDATA_END: under DOSSEG order with DGROUP defined, give `_edata` and `_end`, when they are
; referenced but undefined (SYF_EXTERNAL), offset 0 in EDATA_SEGMENT and END_SEGMENT, clearing
; SYF_EXTERNAL.
DEFINE_EDATA_END:	push	bp	;@081B5
	mov	bp, sp	;@081B6
	cmp	byte ptr ds:[DOSSEG_ORDER], 1	;@081B8
	jne	@@2	;@081BD
	cmp	word ptr ds:[DGROUP_ENTRY], -1	;@081BF
	je	@@2	;@081C4
	mov	si, 0C9h	;@081C6
	mov	ah, 0	;@081C9
	mov	bx, 197h	;@081CB
	mov	word ptr ds:[HASH_NAME_SEGMENT], bx	;@081CE
	call	FIND_NAME	;@081D2
	jb	@@1	;@081D5
	push	bx	;@081D7
	and	bx, 3	;@081D8
	shl	bx, 1	;@081DB
	shl	bx, 1	;@081DD
	shl	bx, 1	;@081DF
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@081E1
	pop	bx	;@081E5
	test	byte ptr es:[bx+SY_FLAGS], 10h	;@081E6
	je	@@1	;@081EB
	mov	si, word ptr ds:[EDATA_SEGMENT]	;@081ED
	cmp	si, -1	;@081F1
	je	@@1	;@081F4
	call	@@3	;@081F6
@@1:	mov	si, 0D0h	;@081F9
	mov	ah, 0	;@081FC
	mov	bx, 197h	;@081FE
	mov	word ptr ds:[HASH_NAME_SEGMENT], bx	;@08201
	call	FIND_NAME	;@08205
	jb	@@2	;@08208
	push	bx	;@0820A
	and	bx, 3	;@0820B
	shl	bx, 1	;@0820E
	shl	bx, 1	;@08210
	shl	bx, 1	;@08212
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@08214
	pop	bx	;@08218
	test	byte ptr es:[bx+SY_FLAGS], 10h	;@08219
	je	@@2	;@0821E
	mov	si, word ptr ds:[END_SEGMENT]	;@08220
	cmp	si, -1	;@08224
	je	@@2	;@08227
	call	@@3	;@08229
@@2:	mov	sp, bp	;@0822C
	pop	bp	;@0822E
	ret	;@0822F
@@3:	mov	word ptr es:[bx], si	;@08230
	mov	word ptr es:[bx+SY_OFFSET], 0	;@08233
	mov	word ptr es:[bx+SY_OFFSET+2], 0	;@08239
	mov	al, 0EFh	;@0823F
	and	byte ptr es:[bx+SY_FLAGS], al	;@08241
	ret	;@08245
; LINK: the link itself: pass 1 over the objects and libraries, the layout, pass 2,
; the map and the output file.
LINK:	mov	word ptr ds:[DS_SEGMENT_SLOT], ds	;@08246
	mov	word ptr ds:[LINKER_CODE_SEGMENT], cs	;@0824A
	mov	word ptr ds:[BUILTIN_NAMES_SLOT], 197h	;@0824E
	mov	al, byte ptr ds:[OVERLAYS_ENABLED]	;@08254
	or	al, byte ptr ds:[DEBUG_INFO_WANTED]	;@08257
	or	al, byte ptr ds:[NEW_EXE_OUTPUT]	;@0825B
	or	byte ptr ds:[NO_EXT_DICTIONARY], al	;@0825F
	mov	word ptr ds:[COM_ENTRY_OFFSET], 0	;@08263
	mov	byte ptr ds:[LINK_ERROR_FLAGS], 0	;@08269
	cmp	word ptr ds:[OVERLAY_INT_INSTRUCTION], -1	;@0826E
	jne	@@1	;@08273
	mov	word ptr ds:[OVERLAY_INT_INSTRUCTION], 3FCDh	;@08275
@@1:	push	ds	;@0827B
	pop	es	;@0827C
	xor	ax, ax	;@0827D
	mov	di, 49Ch	;@0827F
	mov	cx, 1Fh	;@08282
	rep stosw	;@08285
	mov	word ptr ds:[EXE_INITIAL_CS], 0FFFFh	;@08287
	mov	di, 69Fh	;@0828D
	mov	cx, 40h	;@08290
	shr	cx, 1	;@08293
	rep stosw	;@08295
	call	CHECK_DEBUG_REQUEST	;@08297
	mov	word ptr ds:[MODULE_TYPE_BASE], 0	;@0829A
	mov	ax, 10h	;@082A0
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], ah	;@082A3
	je	@@2	;@082A7
	push	ds	;@082A9
	pop	es	;@082AA
	mov	di, 4DAh	;@082AB
	mov	cx, 28h	;@082AE
	xor	ax, ax	;@082B1
	rep stosw	;@082B3
	mov	word ptr ds:[MAX_MODULE_SCOPES], ax	;@082B5
	mov	word ptr ds:[MAX_MODULE_CORRELATIONS], ax	;@082B8
	mov	word ptr ds:[MAX_MODULE_LOCALS], ax	;@082BB
	mov	word ptr ds:[DEBUG_TYPES_TOTAL], ax	;@082BE
	mov	di, 3B2h	;@082C1
	mov	cx, 1Ah	;@082C4
	rep stosb	;@082C7
	mov	word ptr ds:[COVERAGE_OFFSET_INDEX], 1	;@082C9
	mov	ax, 14h	;@082CF
@@2:	mov	word ptr ds:[SYMBOL_ENTRY_SIZE], ax	;@082D2
	sub	ax, ax	;@082D5
	mov	word ptr ds:[DATA_RECORD_OFFSET+2], ax	;@082D7
	mov	word ptr ds:[DATA_RECORD_32BIT], ax	;@082DA
	mov	word ptr ds:[RECORD_IS_32BIT], ax	;@082DD
	mov	word ptr ds:[FIXUP_TARGET_HIGH], ax	;@082E0
	call	INIT_POOLS	;@082E3
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@082E6
	jne	@@3	;@082EB
	mov	di, 804h	;@082ED
	call	NEW_POOL	;@082F0
	mov	di, 80Ch	;@082F3
	call	INIT_LIST_POOLS	;@082F6
@@3:	mov	byte ptr ds:[PASS_TWO_FLAG], 0	;@082F9
	mov	byte ptr ds:[MODULE_NESTING], 0	;@082FE
	mov	byte ptr ds:[OVERLAYS_PRESENT], 0	;@08303
	call	OPEN_MAP_FILE	;@08308
	call	SET_ALIGNMENT	;@0830B
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0830E
	je	@@4	;@08313
	mov	word ptr ds:[RELOC_ENTRY_SIZE], 8	;@08315
	mov	word ptr ds:[RELOC_ENTRY_BUFFER], 6F3h	;@0831B
	call	READ_STUB	;@08321
	jmp	short @@5	;@08324
@@4:	mov	word ptr ds:[RELOC_ENTRY_SIZE], 2	;@08326
	mov	word ptr ds:[RELOC_ENTRY_BUFFER], 662h	;@0832C
@@5:	mov	word ptr ds:[MODULE_COMENT_FLAGS], 0	;@08332
	call	PREDEFINE_NAMES	;@08338
	mov	word ptr ds:[SKIPPED_RECORD_COUNT], 0	;@0833B
	mov	word ptr ds:[PASS_RECORD_TABLE], offset PASS1_RECORDS	;@08341
	mov	byte ptr ds:[LINK_PHASE], 0	;@08347
	call	OVERLAY_OPTION_OFF	;@0834C
	mov	ax, word ptr ds:[FILE_TABLE]	;@0834F
	mov	word ptr ds:[CURRENT_LIBRARY_ENTRY], ax	;@08352
	mov	si, word ptr ds:[OBJ_FILE_LIST]	;@08355
	call	PROCESS_FILES	;@08359
	mov	byte ptr ds:[LINK_PHASE], 1	;@0835C
	mov	si, word ptr ds:[LIBRARY_LIST]	;@08361
	call	OVERLAY_OPTION_OFF	;@08365
	call	PROCESS_FILES	;@08368
	mov	word ptr ds:[CURRENT_LIBRARY_ENTRY], 0	;@0836B
	call	RELEASE_BUFFER	;@08371
	mov	byte ptr ds:[NO_EXT_DICTIONARY], 1	;@08374
	mov	byte ptr ds:[LINK_PHASE], 2	;@08379
	call	@@30	;@0837E
	call	DEFINE_EXEINFO_SYMBOLS	;@08381
	push	bx	;@08384
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]	;@08385
	les	di, dword ptr [bx+PL_FREE]	;@08389
	add	di, 18h	;@0838C
	cmp	di, word ptr [bx]	;@0838F
	jbe	@@6	;@08391
	call	POOL_ALLOC_CHAIN	;@08393
	pop	bx	;@08396
	jae	@@7	;@08397
	call	TABLE_OVERFLOW	;@08399
@@6:	xchg	word ptr [bx+PL_FREE], di	;@0839C
	pop	bx	;@0839F
@@7:	stosw	;@083A0
	mov	ax, word ptr ds:[SEGDEF_TABLE_END]	;@083A1
	stosw	;@083A4
	mov	ax, word ptr ds:[EXTERN_TABLE_END]	;@083A5
	stosw	;@083A8
	mov	ax, word ptr ds:[MODULE_GROUPS_END]	;@083A9
	stosw	;@083AC
	mov	ax, word ptr ds:[DEBUG_SCOPE_TABLE_END]	;@083AD
	stosw	;@083B0
	mov	ax, 3	;@083B1
	stosw	;@083B4
	mov	al, 0	;@083B5
	stosw	;@083B7
	stosw	;@083B8
	stosb	;@083B9
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@083BA
	je	@@8	;@083BF
	call	PROCESS_DEF_IMPORTS	;@083C1
	call	RESOLVE_EXPORTS	;@083C4
@@8:	call	PROCESS_MODULES	;@083C7
	mov	ax, word ptr ds:[EXE_RELOC_COUNT]	;@083CA
	mov	word ptr ds:[PASS1_RELOCATION_COUNT], ax	;@083CD
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@083D0
	jne	@@10	;@083D5
	call	BUILD_MODULE_REFS	;@083D7
	and	ax, ax	;@083DA
	je	@@9	;@083DC
	inc	ax	;@083DE
@@9:	mov	word ptr ds:[NE_MODULE_REF_COUNT], ax	;@083DF
@@10:	cmp	byte ptr ds:[OVERLAYS_PRESENT], 1	;@083E2
	jne	@@11	;@083E7
	call	CHECK_OVR_PREPARE	;@083E9
@@11:	call	LINK_COMBINED_SEGMENTS	;@083EC
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@083EF
	mov	cx, word ptr ds:[SORT_LIST_END]	;@083F3
	mov	bp, offset COMPARE_SEGMENT_ORDER	;@083F7
	call	SORT	;@083FA
	call	CHECK_SEGMENT_SIZE	;@083FD
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@08400
	jne	@@12	;@08405
	call	APPLY_DEF_STACKSIZE	;@08407
@@12:	mov	word ptr ds:[NE_SEGMENT_COUNT], 0	;@0840A
	call	ASSIGN_FRAMES	;@08410
	mov	bx, word ptr ds:[DGROUP_NAME]	;@08413
	push	bx	;@08417
	and	bx, 3	;@08418
	shl	bx, 1	;@0841B
	shl	bx, 1	;@0841D
	shl	bx, 1	;@0841F
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@08421
	pop	bx	;@08425
	mov	ax, word ptr es:[bx]	;@08426
	cmp	ax, 0FFFFh	;@08429
	je	@@13	;@0842C
	mov	word ptr ds:[DGROUP_ENTRY], ax	;@0842E
@@13:	call	PREPARE_OVERLAY_TABLES	;@08431
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@08434
	jne	@@14	;@08439
	call	NE_COUNT_IMPORT_RELOCS	;@0843B
@@14:	call	LAYOUT_FRAMES	;@0843E
	call	DEFINE_EDATA_END	;@08441
	call	ADD_FRAME_BASES	;@08444
	call	RELOCATE_PUBLICS	;@08447
	call	CHECK_OVERLAY_MANAGER	;@0844A
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0844D
	jne	@@15	;@08452
	call	SPLIT_FRAME_BASES	;@08454
@@15:	cmp	byte ptr ds:[MAP_FILE_WANTED], 1	;@08457
	jne	@@17	;@0845C
	xor	ax, ax	;@0845E
	call	MAP_SEGMENTS	;@08460
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@08463
	call	PUT_NEWLINE	;@08467
	mov	word ptr ds:[OUTPUT_POINTER], di	;@0846A
	cmp	byte ptr ds:[MAP_DETAILED_SEGMENTS], 1	;@0846E
	jne	@@16	;@08473
	mov	ax, 1	;@08475
	call	MAP_SEGMENTS	;@08478
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@0847B
	call	PUT_NEWLINE	;@0847F
	mov	word ptr ds:[OUTPUT_POINTER], di	;@08482
@@16:	cmp	byte ptr ds:[MAP_PUBLICS_WANTED], 1	;@08486
	jne	@@17	;@0848B
	call	MAP_PUBLICS	;@0848D
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@08490
	mov	word ptr ds:[OUTPUT_POINTER], di	;@08494
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@08498
	jne	@@18	;@0849D
@@17:	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@0849F
	je	@@19	;@084A4
	call	BUILD_PUBLIC_LIST	;@084A6
@@18:	mov	bp, offset COMPARE_PUBLIC_ADDRESSES	;@084A9
	mov	cx, word ptr ds:[SORT_LIST_END]	;@084AC
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@084B0
	call	SORT	;@084B4
	jmp	short @@20	;@084B7
@@19:	mov	word ptr ds:[SORT_LIST_END], 0	;@084B9
@@20:	mov	word ptr ds:[LNAMES_TABLE_END], 0	;@084BF
	cmp	byte ptr ds:[LINK_ERROR_FLAGS], 0	;@084C5
	je	@@21	;@084CA
	call	FAIL_EXIT	;@084CC
@@21:	mov	byte ptr ds:[FAR_CALL_CARRY_BYTES], 0	;@084CF
	call	@@29	;@084D4
	mov	byte ptr ds:[PASS_TWO_FLAG], 1	;@084D7
	call	TRIM_ALL_TABLES	;@084DC
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@084DF
	je	@@22	;@084E4
	call	APPLY_DEF_ATTRIBUTES	;@084E6
	call	ASSIGN_ORDINALS	;@084E9
	call	BUILD_NE_HEADER	;@084EC
@@22:	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@084EF
	je	@@23	;@084F4
	call	SUM_DEBUG_COUNTS	;@084F6
	call	BUILD_DEBUG_SEGMENTS	;@084F9
@@23:	mov	word ptr ds:[DATA_RECORD_OFFSET+2], 0	;@084FC
	xor	dx, dx	;@08502
	cmp	byte ptr ds:[INIT_ALL_SEGMENTS], 1	;@08504
	jne	@@24	;@08509
	mov	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@0850B
	mov	ax, 10h	;@0850F
	mul	dx	;@08512
	add	ax, word ptr ds:[IMAGE_SIZE]	;@08514
	adc	dx, word ptr ds:[IMAGE_SIZE+2]	;@08518
	mov	cx, 0	;@0851C
	call	IMAGE_WRITE	;@0851F
@@24:	mov	word ptr ds:[PASS_RECORD_TABLE], offset PASS2_RECORDS	;@08522
	mov	word ptr ds:[CURRENT_MODULE], 0	;@08528
	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@0852E
	mov	byte ptr ds:[MODULE_NESTING], 0	;@08533
	call	OVERLAY_OPTION_OFF	;@08538
	mov	al, byte ptr ds:[FULL_DEBUG_OPTION]	;@0853B
	mov	byte ptr ds:[KEEP_DEBUG_RECORDS], al	;@0853E
	mov	byte ptr ds:[LINK_PHASE], 3	;@08541
	mov	ax, word ptr ds:[FILE_TABLE]	;@08546
	mov	word ptr ds:[CURRENT_LIBRARY_ENTRY], ax	;@08549
	mov	si, word ptr ds:[OBJ_FILE_LIST]	;@0854C
	call	PROCESS_FILES	;@08550
	mov	byte ptr ds:[LINK_PHASE], 4	;@08553
	call	OVERLAY_OPTION_OFF	;@08558
	mov	si, word ptr ds:[LIBRARY_LIST]	;@0855B
	call	PROCESS_FILES	;@0855F
	call	WRITE_OVERLAY_TABLES	;@08562
	call	WRITE_OVERLAY_WORD	;@08565
	call	WRITE_OVERLAY_STUBS	;@08568
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@0856B
	je	@@25	;@08570
	call	WRITE_DEBUG_TABLES	;@08572
@@25:	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@08575
	jne	@@26	;@0857A
	cmp	word ptr ds:[EXE_INITIAL_IP], 100h	;@0857C
	je	@@28	;@08582
	call	IS_COM_OUTPUT	;@08584
	jne	@@28	;@08587
	jmp	COM_BAD_ENTRY	;@08589
@@26:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0858C
	je	@@27	;@08591
	call	WRITE_NE_TABLES	;@08593
	jmp	short @@28	;@08596
@@27:	call	WRITE_EXE_HEADER	;@08598
@@28:	mov	di, word ptr ds:[OUTPUT_POINTER]	;@0859B
	call	PUT_NEWLINE	;@0859F
	call	FLUSH_OUTPUT	;@085A2
	call	FLUSH_IMAGE_PAGES	;@085A5
	sub	ax, ax	;@085A8
	ret	;@085AA
@@29:	push	ds	;@085AB
	mov	dx, word ptr ds:[OUTPUT_NAME_LIST]	;@085AC
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@085B0
	mov	ds, word ptr [bx]	;@085B4
	add	dx, 2	;@085B6
	mov	ax, 3C00h	;@085B9
	xor	cx, cx	;@085BC
	call	OPEN_FILE	;@085BE
	pop	ds	;@085C1
	mov	word ptr ds:[OUTPUT_FILE_HANDLE], ax	;@085C2
	ret	;@085C5
@@30:	cmp	byte ptr ds:[DOSSEG_ORDER], 1	;@085C6
	jne	@@31	;@085CB
	mov	bx, word ptr ds:[DOSSEG_PADDED_SEGMENT]	;@085CD
	cmp	bx, -1	;@085D1
	je	@@31	;@085D4
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@085D6
	mov	al, byte ptr es:[bx+SD_ACBP]	;@085DA
	mov	cx, word ptr es:[bx]	;@085DE
	push	ax	;@085E1
	call	ALLOC_SEGMENT_ENTRY	;@085E2
	pop	ax	;@085E5
	mov	byte ptr es:[di+SD_ACBP], al	;@085E6
	mov	word ptr es:[di], cx	;@085EA
	mov	word ptr es:[di+SD_LENGTH], 10h	;@085ED
	mov	bx, word ptr ds:[TEXT_NAME]	;@085F3
	mov	word ptr es:[di], bx	;@085F7
	mov	bx, word ptr ds:[CODE_NAME]	;@085FA
	mov	word ptr es:[di+SD_CLASS], bx	;@085FE
	mov	word ptr ds:[DOSSEG_TEXT_SEGMENT], di	;@08602
@@31:	ret	;@08606
	db	9 dup (0)	;@08607

; FAIL_EXIT: the error exit: end the console output (a last line, FLUSH_OUTPUT), close the map and
; output files (CLOSE_OUTPUT), delete the output file if one is named, and end TLINK with errorlevel 2
; (TERMINATE). Used after the usage screen (so /? also exits with 2), fatal messages (severity 4),
; link errors (LINK_ERROR_FLAGS) and a bad option kind in FILE_LIST_OPTION (formerly FINISH).
FAIL_EXIT:	mov	di, word ptr ds:[OUTPUT_POINTER]	;@08610
	call	PUT_NEWLINE	;@08614
	call	FLUSH_OUTPUT	;@08617
	call	CLOSE_OUTPUT	;@0861A
	call	TERMINATE	;@0861D
	ret	;@08620

; REFILL_INPUT: move the CX bytes left at SI so that their whole kilobytes start at 1250h (the
; rest just before it), then read the file after them up to 4000h bytes past 1250h (in a library
; not past its dictionary, LIBRARY_DICT_POS). Returns SI = the moved bytes, INPUT_BUFFER_END set;
; nothing read is "Bad object file" (BAD_OBJECT), fatal.
REFILL_INPUT:	push	ax	;@08621
	push	bx	;@08622
	push	dx	;@08623
	push	di	;@08624
	push	es	;@08625
	mov	bx, cx	;@08626
	and	cx, 3FFh	;@08628
	xor	bx, cx	;@0862C
	mov	di, 1250h	;@0862E
	sub	di, cx	;@08631
	push	di	;@08633
	or	cx, bx	;@08634
	je	@@1	;@08636
	push	ds	;@08638
	pop	es	;@08639
	shr	cx, 1	;@0863A
	rep movsw	;@0863C
	rcl	cx, 1	;@0863E
	rep movsb	;@08640
@@1:	mov	ax, word ptr ds:[FILE_READ_POS]	;@08642
	mov	dx, word ptr ds:[FILE_READ_POS+2]	;@08645
	sub	ax, bx	;@08649
	sbb	dl, dh	;@0864B
	mov	word ptr ds:[BUFFER_FILE_POS], ax	;@0864D
	mov	word ptr ds:[BUFFER_FILE_POS+2], dx	;@08650
	mov	cx, 4000h	;@08654
	sub	cx, bx	;@08657
	cmp	byte ptr ds:[INPUT_IS_LIBRARY], 0	;@08659
	je	@@2	;@0865E
	mov	ax, word ptr ds:[LIBRARY_DICT_POS]	;@08660
	mov	dx, word ptr ds:[LIBRARY_DICT_POS+2]	;@08663
	sub	ax, word ptr ds:[FILE_READ_POS]	;@08667
	sbb	dx, word ptr ds:[FILE_READ_POS+2]	;@0866B
	jne	@@2	;@0866F
	cmp	ax, cx	;@08671
	ja	@@2	;@08673
	xchg	ax, cx	;@08675
@@2:	mov	ah, 3Fh	;@08676
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@08678
	mov	dx, di	;@0867C
	call	DOS_CALL	;@0867E
	or	ax, ax	;@08681
	je	@@3	;@08683
	add	word ptr ds:[FILE_READ_POS], ax	;@08685
	adc	word ptr ds:[FILE_READ_POS+2], 0	;@08689
	add	ax, di	;@0868E
	mov	word ptr ds:[INPUT_BUFFER_END], ax	;@08690
	pop	si	;@08693
	pop	es	;@08694
	pop	di	;@08695
	pop	dx	;@08696
	pop	bx	;@08697
	pop	ax	;@08698
	ret	;@08699
@@3:	call	BAD_OBJECT	;@0869A

; BAD_OBJECT: "Bad object file", fatal.
BAD_OBJECT:	push	ds	;@0869D
	mov	ax, 92BBh	;@0869E
	push	ax	;@086A1
	mov	ax, 4	;@086A2
	push	ax	;@086A5
	mov	ax, M_BAD_OBJECT_FILE	;@086A6
	push	ax	;@086A9
	call	FATAL	;@086AA

; SWAP_IMAGE_PAGE: read or write (AH = 3Fh/40h) the image page BX (index * 2 into IMAGE_PAGE_SEGS) at
; its own place in the output file (OUTPUT_FILE_HANDLE, offset BX * 4000h); the last page only
; IMAGE_LAST_PAGE_BYTES. The output file is built in these 32 KB pages (8 KB in TLINK.EXE), which
; the heap may discard.
SWAP_IMAGE_PAGE:	xchg	bx, si	;@086AD
	push	bx	;@086AF
	push	cx	;@086B0
	push	dx	;@086B1
	push	ds	;@086B2
	push	ax	;@086B3
	mov	dx, si	;@086B4
	mov	cl, 6	;@086B6
	shl	dx, cl	;@086B8
	xchg	dl, dh	;@086BA
	sub	cx, cx	;@086BC
	xchg	dl, cl	;@086BE
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]	;@086C0
	mov	ax, 4200h	;@086C4
	call	DOS_CALL	;@086C7
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]	;@086CA
	mov	cx, 8000h	;@086CE
	cmp	si, word ptr ds:[IMAGE_LAST_PAGE]	;@086D1
	jne	@@1	;@086D5
	mov	cx, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@086D7
@@1:	pop	ax	;@086DB
	xor	dx, dx	;@086DC
	mov	ds, word ptr [si+IMAGE_PAGE_SEGS]	;@086DE
	call	DOS_CALL_FULL	;@086E2
	pop	ds	;@086E5
	pop	dx	;@086E6
	pop	cx	;@086E7
	pop	bx	;@086E8
	xchg	bx, si	;@086E9
	ret	;@086EB

; FLUSH_IMAGE_PAGES: (the end of LINK) write every page of the output image up to IMAGE_LAST_PAGE
; to the output file and free them: a page never made is written as zeros (in page 0's buffer),
; a discarded page is already in the file, a page in memory is written; page 0 is locked first
; and freed last. "Out of memory" if a page cannot be locked. Nothing when IMAGE_LAST_PAGE is
; still FFFFh (formerly OPEN_IMAGE_PAGES).
FLUSH_IMAGE_PAGES:	cmp	word ptr ds:[IMAGE_LAST_PAGE], -1	;@086EC
	jne	@@1	;@086F1
	ret	;@086F3
@@1:	push	ds	;@086F4
	mov	ax, 834h	;@086F5
	push	ax	;@086F8
	call	far ptr HEAP_MODE_SET_BIT13	;@086F9
	and	ax, ax	;@086FE
	je	@@2	;@08700
	jmp	@@7	;@08702
@@2:	xor	bx, bx	;@08705
@@3:	cmp	word ptr [bx+IMAGE_PAGE_SEGS], -1	;@08707
	jne	@@4	;@0870C
	push	bx	;@0870E
	push	ds	;@0870F
	mov	ax, 834h	;@08710
	push	ax	;@08713
	call	far ptr HEAP_MODE_SET_BIT13	;@08714
	and	ax, ax	;@08719
	pop	bx	;@0871B
	jne	@@7	;@0871C
	mov	es, word ptr ds:[IMAGE_PAGE_SEGS]	;@0871E
	sub	di, di	;@08722
	sub	ax, ax	;@08724
	mov	cx, 4000h	;@08726
	cld	;@08729
	rep stosw	;@0872A
	mov	word ptr [bx+IMAGE_PAGE_SEGS], es	;@0872C
	mov	ah, 40h	;@08730
	call	SWAP_IMAGE_PAGE	;@08732
	jmp	short @@6	;@08735
@@4:	push	bx	;@08737
	push	ds	;@08738
	add	bx, 834h	;@08739
	push	bx	;@0873D
	call	far ptr HANDLE_IN_BANK_5	;@0873E
	pop	bx	;@08743
	and	ax, ax	;@08744
	jne	@@6	;@08746
	push	bx	;@08748
	push	ds	;@08749
	add	bx, 834h	;@0874A
	push	bx	;@0874E
	call	far ptr HEAP_MODE_SET_BIT13	;@0874F
	pop	bx	;@08754
	and	ax, ax	;@08755
	jne	@@7	;@08757
	mov	ah, 40h	;@08759
	call	SWAP_IMAGE_PAGE	;@0875B
	and	bx, bx	;@0875E
	jne	@@5	;@08760
	jmp	short @@6	;@08762
@@5:	push	bx	;@08764
	push	ds	;@08765
	add	bx, 834h	;@08766
	push	bx	;@0876A
	call	far ptr FREE_HANDLE_BLOCK	;@0876B
	pop	bx	;@08770
@@6:	add	bx, 2	;@08771
	cmp	bx, word ptr ds:[IMAGE_LAST_PAGE]	;@08774
	jbe	@@3	;@08778
	push	ds	;@0877A
	mov	ax, 834h	;@0877B
	push	ax	;@0877E
	call	far ptr FREE_HANDLE_BLOCK	;@0877F
	ret	;@08784
@@7:	jmp	OUT_OF_MEMORY	;@08785

; IMAGE_PAGE_CALLBACK, IMAGE_PAGE_CALLBACK_PTR: the heap's call back for an image page: request
; 1 writes it to its place in the output file before it is discarded, request 2 reads it back.
IMAGE_PAGE_CALLBACK:	push	bp	;@08788
	mov	bp, sp	;@08789
	push	ds	;@0878B
	push	si	;@0878C
	push	di	;@0878D
	mov	ds, word ptr cs:DATA_SEGMENT	;@0878E
	mov	ax, word ptr [bp+IPC_REQUEST]	;@08793
	dec	ax	;@08796
	je	@@1	;@08797
	dec	ax	;@08799
	jne	@@3	;@0879A
	mov	ah, 3Fh	;@0879C
	jmp	short @@2	;@0879E
@@1:	mov	ah, 40h	;@087A0
@@2:	mov	bx, word ptr [bp+IPC_HANDLE]	;@087A2
	sub	bx, 834h	;@087A5
	call	SWAP_IMAGE_PAGE	;@087A9
@@3:	xor	ax, ax	;@087AC
	pop	di	;@087AE
	pop	si	;@087AF
	pop	ds	;@087B0
	pop	bp	;@087B1
	retf	8	;@087B2
; IMAGE_PAGE_CALLBACK_PTR: far pointer to IMAGE_PAGE_CALLBACK, given to the heap by SET_PAGE_INFO.
IMAGE_PAGE_CALLBACK_PTR	dw	IMAGE_PAGE_CALLBACK, 1Fh	; offset, then the core's code selector	;@087B5

; SET_PAGE_INFO: register the image page BX with the heap (its call back and its mode bits).
SET_PAGE_INFO:	push	bx	;@087B9
	push	ds	;@087BA
	add	bx, 834h	;@087BB
	push	bx	;@087BF
	push	word ptr cs:IMAGE_PAGE_CALLBACK_PTR+2	;@087C0
	push	word ptr cs:IMAGE_PAGE_CALLBACK_PTR	;@087C5
	call	far ptr SET_NODE_INFO	;@087CA
	pop	bx	;@087CF
	push	bx	;@087D0
	push	ds	;@087D1
	add	bx, 834h	;@087D2
	push	bx	;@087D6
	call	far ptr HEAP_MODE_SET_BITS56	;@087D7
	pop	bx	;@087DC
	ret	;@087DD

; ADDRESS_TO_IMAGE_BYTE: a segment (DX) and offset (CX) made linear, then as LOCATE_IMAGE_BYTE
; (ES:DI = that byte of the output image), keeping AX, CX and DX (formerly ADDRESS_TO_COM_OFFSET).
ADDRESS_TO_IMAGE_BYTE:	push	ax	;@087DE
	push	cx	;@087DF
	push	dx	;@087E0
	xchg	ax, cx	;@087E1
	mov	cl, 4	;@087E2
	rol	dx, cl	;@087E4
	mov	cx, 0FFF0h	;@087E6
	and	cx, dx	;@087E9
	xor	dx, cx	;@087EB
	add	ax, cx	;@087ED
	adc	dl, dh	;@087EF
	jmp	short LOCATE_IMAGE_BYTE	;@087F1

; COM_DATA_BELOW_ENTRY: "Cannot generate COM file : data below initial CS:IP defined", fatal:
; image data below the start offset (COM_ENTRY_OFFSET).
COM_DATA_BELOW_ENTRY:	xor	ax, ax	;@087F3
	push	ax	;@087F5
	mov	ax, M_COM_DATA_BELOW_IP	;@087F6
	push	ax	;@087F9
	call	FATAL	;@087FA

; LOCATE_IMAGE_BYTE_KEEP: LOCATE_IMAGE_BYTE, keeping AX, CX and DX (it pops them before returning) (formerly COM_OFFSET_KEEP).
LOCATE_IMAGE_BYTE_KEEP:	push	ax	;@087FD
	push	cx	;@087FE
	push	dx	;@087FF

; LOCATE_IMAGE_BYTE: ES:DI = the byte of the output image at the linear address DX:AX less
; COM_ENTRY_OFFSET (nonzero only for a COM file; below it is COM_DATA_BELOW_ENTRY), through its
; 32 KB page: a discarded page is reloaded, a new one allocated and zeroed (IMAGE_LAST_PAGE raised),
; "Out of memory" if that fails. BX = the page's index * 2, also kept in CURRENT_IMAGE_PAGE. Pops
; DX, CX, AX: enter through LOCATE_IMAGE_BYTE_KEEP or ADDRESS_TO_IMAGE_BYTE (formerly COM_OFFSET).
LOCATE_IMAGE_BYTE:	sub	ax, word ptr ds:[COM_ENTRY_OFFSET]	;@08800
	sbb	dx, 0	;@08804
	jb	COM_DATA_BELOW_ENTRY	;@08807
	mov	bx, 8000h	;@08809
	and	bx, ax	;@0880C
	xor	ax, bx	;@0880E
	xchg	ax, di	;@08810
	or	bx, dx	;@08811
	mov	cl, 2	;@08813
	rol	bx, cl	;@08815
	mov	ax, word ptr [bx+IMAGE_PAGE_SEGS]	;@08817
	cmp	ah, 0FFh	;@0881B
	je	@@5	;@0881E
	cmp	ax, 1000h	;@08820
	jb	@@2	;@08823
	mov	es, ax	;@08825
@@1:	mov	word ptr ds:[CURRENT_IMAGE_PAGE], bx	;@08827
	pop	dx	;@0882B
	pop	cx	;@0882C
	pop	ax	;@0882D
	ret	;@0882E
@@2:	push	di	;@0882F
	push	bx	;@08830
	push	ds	;@08831
	add	bx, 834h	;@08832
	push	bx	;@08836
	call	far ptr HEAP_MODE_SET_BIT13	;@08837
	pop	bx	;@0883C
	pop	di	;@0883D
	and	ax, ax	;@0883E
	jne	@@4	;@08840
@@3:	call	SET_PAGE_INFO	;@08842
	mov	es, word ptr [bx+IMAGE_PAGE_SEGS]	;@08845
	jmp	@@1	;@08849
@@4:	jmp	OUT_OF_MEMORY	;@0884B
@@5:	cmp	bx, word ptr ds:[IMAGE_LAST_PAGE]	;@0884E
	jle	@@6	;@08852
	mov	word ptr ds:[IMAGE_LAST_PAGE], bx	;@08854
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], 0	;@08858
@@6:	push	di	;@0885E
	push	bx	;@0885F
	push	ds	;@08860
	add	bx, 834h	;@08861
	push	bx	;@08865
	mov	ax, 8000h	;@08866
	push	ax	;@08869
	call	far ptr POOL_INIT	;@0886A
	and	ax, ax	;@0886F
	jne	@@4	;@08871
	pop	bx	;@08873
	mov	es, word ptr [bx+IMAGE_PAGE_SEGS]	;@08874
	mov	cx, 4000h	;@08878
	xor	di, di	;@0887B
	mov	ax, di	;@0887D
	cld	;@0887F
	rep stosw	;@08880
	pop	di	;@08882
	jmp	@@3	;@08883

; IMAGE_PUT, IMAGE_PUT_BUFFER: copy AX bytes to the output image at the address DX:CX, from SI
; in the segment held in the word at DI:BX (IMAGE_PUT) or in DS (IMAGE_PUT_BUFFER, through
; DS_SEGMENT_SLOT at 47Eh), through the image's 32 KB pages.
IMAGE_PUT:	mov	word ptr ds:[IMAGE_SOURCE_PTR+2], di	;@08885
	mov	word ptr ds:[IMAGE_SOURCE_PTR], bx	;@08889
	jmp	short IMAGE_PUT_COMMON	;@0888D
; IMAGE_PUT_BUFFER: as IMAGE_PUT, from DS:SI.
IMAGE_PUT_BUFFER:	mov	word ptr ds:[IMAGE_SOURCE_PTR+2], ds	;@0888F
	mov	word ptr ds:[IMAGE_SOURCE_PTR], 47Eh	;@08893
; IMAGE_PUT_COMMON: copy the bytes into the paged output image, page by page.
IMAGE_PUT_COMMON:	push	ax	;@08899
	push	bx	;@0889A
	push	cx	;@0889B
@@1:	call	ADDRESS_TO_IMAGE_BYTE	;@0889C
	push	ds	;@0889F
	lds	bx, dword ptr ds:[IMAGE_SOURCE_PTR]	;@088A0
	mov	ds, word ptr [bx]	;@088A4
	mov	bx, cx	;@088A6
	mov	cx, 8000h	;@088A8
	sub	cx, di	;@088AB
	cmp	cx, ax	;@088AD
	jb	@@4	;@088AF
	mov	cx, ax	;@088B1
	shr	cx, 1	;@088B3
	rep movsw	;@088B5
	rcl	cx, 1	;@088B7
	rep movsb	;@088B9
	pop	ds	;@088BB
	mov	cx, word ptr ds:[CURRENT_IMAGE_PAGE]	;@088BC
	cmp	cx, word ptr ds:[IMAGE_LAST_PAGE]	;@088C0
	je	@@5	;@088C4
@@2:	cmp	cx, word ptr ds:[IMAGE_HIGH_PAGE]	;@088C6
	jge	@@6	;@088CA
@@3:	pop	cx	;@088CC
	pop	bx	;@088CD
	pop	ax	;@088CE
	ret	;@088CF
@@4:	add	bx, cx	;@088D0
	sub	ax, cx	;@088D2
	shr	cx, 1	;@088D4
	rep movsw	;@088D6
	rcl	cx, 1	;@088D8
	rep movsb	;@088DA
	pop	ds	;@088DC
	mov	cx, bx	;@088DD
	jmp	@@1	;@088DF
@@5:	cmp	di, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@088E1
	jb	@@2	;@088E5
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], di	;@088E7
	jmp	@@2	;@088EB
@@6:	jg	@@7	;@088ED
	cmp	di, word ptr ds:[IMAGE_HIGH_OFFSET]	;@088EF
	jb	@@3	;@088F3
	mov	word ptr ds:[IMAGE_HIGH_OFFSET], di	;@088F5
	jmp	@@3	;@088F9
@@7:	mov	word ptr ds:[IMAGE_HIGH_PAGE], cx	;@088FB
	mov	word ptr ds:[IMAGE_HIGH_OFFSET], di	;@088FF
	jmp	@@3	;@08903

; IMAGE_WRITE_FAR: CX bytes into the output image (8000h-byte pages) at the linear address DX:AX
; (DH 0; made a file offset by LOCATE_IMAGE_BYTE), from offset SI of the segment held in the word at
; DS:BX (a table segment variable). AX, BX, CX and DX are kept; SI is advanced.
IMAGE_WRITE_FAR:	push	ax	;@08905
	push	bx	;@08906
	push	cx	;@08907
	push	dx	;@08908
	mov	word ptr ds:[IMAGE_SOURCE_PTR+2], ds	;@08909
	mov	word ptr ds:[IMAGE_SOURCE_PTR], bx	;@0890D
@@1:	call	LOCATE_IMAGE_BYTE_KEEP	;@08911
	push	ds	;@08914
	lds	bx, dword ptr ds:[IMAGE_SOURCE_PTR]	;@08915
	mov	ds, word ptr [bx]	;@08919
	mov	bx, 8000h	;@0891B
	sub	bx, di	;@0891E
	cmp	cx, bx	;@08920
	ja	@@3	;@08922
	shr	cx, 1	;@08924
	rep movsw	;@08926
	rcl	cx, 1	;@08928
	rep movsb	;@0892A
	pop	ds	;@0892C
	mov	cx, word ptr ds:[CURRENT_IMAGE_PAGE]	;@0892D
	cmp	cx, word ptr ds:[IMAGE_LAST_PAGE]	;@08931
	je	@@4	;@08935
@@2:	pop	dx	;@08937
	pop	cx	;@08938
	pop	bx	;@08939
	pop	ax	;@0893A
	ret	;@0893B
@@3:	push	cx	;@0893C
	mov	cx, bx	;@0893D
	shr	cx, 1	;@0893F
	rep movsw	;@08941
	rcl	cx, 1	;@08943
	rep movsb	;@08945
	pop	cx	;@08947
	pop	ds	;@08948
	add	ax, bx	;@08949
	adc	dl, dh	;@0894B
	sub	cx, bx	;@0894D
	jmp	@@1	;@0894F
@@4:	cmp	di, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@08951
	jb	@@2	;@08955
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], di	;@08957
	jmp	@@2	;@0895B

; IMAGE_WRITE: CX bytes from DS:SI into the output image (8000h-byte pages).
IMAGE_WRITE:	push	bx	;@0895D
	push	cx	;@0895E
@@1:	call	LOCATE_IMAGE_BYTE_KEEP	;@0895F
	mov	bx, 8000h	;@08962
	sub	bx, di	;@08965
	cmp	cx, bx	;@08967
	ja	@@3	;@08969
	add	ax, cx	;@0896B
	adc	dl, dh	;@0896D
	shr	cx, 1	;@0896F
	rep movsw	;@08971
	rcl	cx, 1	;@08973
	rep movsb	;@08975
	mov	cx, word ptr ds:[CURRENT_IMAGE_PAGE]	;@08977
	cmp	cx, word ptr ds:[IMAGE_LAST_PAGE]	;@0897B
	je	@@4	;@0897F
@@2:	pop	cx	;@08981
	pop	bx	;@08982
	push	cs	;@08983
	pop	es	;@08984
	ret	;@08985
@@3:	push	cx	;@08986
	mov	cx, bx	;@08987
	add	ax, cx	;@08989
	adc	dl, dh	;@0898B
	shr	cx, 1	;@0898D
	rep movsw	;@0898F
	rcl	cx, 1	;@08991
	rep movsb	;@08993
	pop	cx	;@08995
	sub	cx, bx	;@08996
	jmp	@@1	;@08998
@@4:	cmp	di, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@0899A
	jb	@@2	;@0899E
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], di	;@089A0
	jmp	@@2	;@089A4

; HASH_NAME_547A: hash the name in the buffer at 547Ah; AX = its entry, or FFFFh when empty.
HASH_NAME_547A:	push	di	;@089A6
	push	si	;@089A7
	push	bx	;@089A8
	push	cx	;@089A9
	push	dx	;@089AA
	mov	word ptr es:[HASH_NAME_SEGMENT], es	;@089AB
	mov	si, 927Ah	;@089B0
	mov	ax, 0FFFFh	;@089B3
	cmp	byte ptr es:[si], 0	;@089B6
	je	@@1	;@089BA
	mov	ds, word ptr cs:DATA_SEGMENT	;@089BC
	mov	ah, 80h	;@089C1
	call	HASH_NAME	;@089C3
	mov	ax, bx	;@089C6
	mov	es, word ptr cs:DATA_SEGMENT	;@089C8
	lds	bx, dword ptr es:[DATA_SEGMENT_PTR]	;@089CD
	mov	ds, word ptr [bx]	;@089D2
@@1:	pop	dx	;@089D4
	pop	cx	;@089D5
	pop	bx	;@089D6
	pop	si	;@089D7
	pop	di	;@089D8
	ret	;@089D9

; COPY_NAME_547A: copy the zero-ended name at SI to the counted buffer at 547Ah (64 bytes at
; most).
COPY_NAME_547A:	push	di	;@089DA
	push	bx	;@089DB
	mov	di, 927Bh	;@089DC
	mov	cx, 40h	;@089DF
@@1:	lodsb	;@089E2
	or	al, al	;@089E3
	je	@@3	;@089E5
	jcxz	@@2	;@089E7
	dec	cx	;@089E9
	stosb	;@089EA
@@2:	jmp	@@1	;@089EB
@@3:	sub	cx, 40h	;@089ED
	neg	cx	;@089F0
	mov	byte ptr es:[HASH_NAME_BUFFER], cl	;@089F2
	pop	bx	;@089F7
	pop	di	;@089F8
	ret	;@089F9

; OVERLAY_OPTION_OFF: turn the overlay option off: OVERLAY_OPTION_ON = 0 and the table of noted
; overlay class names emptied (NAME_WORD_TABLE_END = 0). LINK calls it before each PROCESS_FILES;
; the /o- marker in a file list calls it too (FILE_LIST_OPTION kind 2) (formerly RESET_PASS).
OVERLAY_OPTION_OFF:	push	ds	;@089FA
	mov	ds, word ptr cs:DATA_SEGMENT	;@089FB
	mov	word ptr ds:[OVERLAY_OPTION_ON], 0	;@08A00
	mov	word ptr ds:[NAME_WORD_TABLE_END], 0	;@08A06
	pop	ds	;@08A0C
	ret	;@08A0D

; ADD_UNIQUE_WORD: append AX to the word table at 830h (POOL_ALLOC on its pool record 82Ch, which
; moves NAME_WORD_TABLE_END; TABLE_OVERFLOW when full) unless it is found there. The search runs
; for CX words, CX being whatever the caller left (the name length from NOTE_NAME), not up to
; NAME_WORD_TABLE_END, so it may miss a duplicate or read past the end.
ADD_UNIQUE_WORD:	push	ds	;@08A0E
	mov	ds, word ptr cs:DATA_SEGMENT	;@08A0F
	xor	di, di	;@08A14
	mov	es, word ptr ds:[NAME_WORD_TABLE_SEG]	;@08A16
	cmp	di, word ptr ds:[NAME_WORD_TABLE_END]	;@08A1A
	jae	@@2	;@08A1E
@@1:	scasw	;@08A20
	je	@@4	;@08A21
	loop	@@1	;@08A23
@@2:	mov	di, 2	;@08A25
	push	di	;@08A28
	mov	di, 82Ch	;@08A29
	call	POOL_ALLOC	;@08A2C
	jae	@@3	;@08A2F
	call	TABLE_OVERFLOW	;@08A31
@@3:	mov	word ptr es:[di], ax	;@08A34
@@4:	pop	ds	;@08A37
	ret	;@08A38

; NOTE_NAME: the zero-ended name at SI+2: copied, hashed and kept in the word table at 82Eh
; (FFFEh for an empty name).
NOTE_NAME:	push	si	;@08A39
	inc	si	;@08A3A
	inc	si	;@08A3B
	mov	ax, 0FFFEh	;@08A3C
	cmp	byte ptr [si], 0	;@08A3F
	je	@@1	;@08A42
	call	COPY_NAME_547A	;@08A44
	call	HASH_NAME_547A	;@08A47
@@1:	call	ADD_UNIQUE_WORD	;@08A4A
	pop	si	;@08A4D
	ret	;@08A4E

; FILE_LIST_OPTION: if the file list entry at SI is an option marker (FFh, a kind byte, then
; text), act on it and return carry set with SI = the next entry; else return carry clear.
; Kind 1 (/o): for NE output only warn once "Overlays ignored"; else set OVERLAY_OPTION_ON and
; OVERLAYS_PRESENT and note the class name that follows (NOTE_NAME). Kind 2 (/o-): OVERLAY_OPTION_OFF.
; Kind 3 (/v+): KEEP_DEBUG_RECORDS = 1 (not for COM output). Kind 4 (/v-): KEEP_DEBUG_RECORDS = 0.
; Any other kind: FAIL_EXIT. Only caller PROCESS_FILES (formerly NE_IGNORE_OVERLAYS).
FILE_LIST_OPTION:	push	bx	;@08A4F
	push	ds	;@08A50
	push	es	;@08A51
	mov	es, word ptr cs:DATA_SEGMENT	;@08A52
	lds	bx, dword ptr es:[DATA_SEGMENT_PTR]	;@08A57
	mov	ds, word ptr [bx]	;@08A5C
	cmp	byte ptr [si], 0FFh	;@08A5E
	je	@@1	;@08A61
	jmp	@@11	;@08A63
@@1:	mov	al, byte ptr [si+1]	;@08A66
	cmp	al, 1	;@08A69
	je	@@2	;@08A6B
	cmp	al, 2	;@08A6D
	je	@@6	;@08A6F
	cmp	al, 3	;@08A71
	je	@@7	;@08A73
	cmp	al, 4	;@08A75
	je	@@8	;@08A77
	call	FAIL_EXIT	;@08A79
@@2:	cmp	byte ptr es:[NEW_EXE_OUTPUT], 1	;@08A7C
	jne	@@4	;@08A82
	cmp	byte ptr es:[OVERLAYS_IGNORED_WARNED], 1	;@08A84
	je	@@3	;@08A8A
	mov	byte ptr es:[OVERLAYS_IGNORED_WARNED], 1	;@08A8C
	push	si	;@08A92
	xor	ax, ax	;@08A93
	push	ax	;@08A95
	mov	ax, M_OVERLAYS_IGNORED	;@08A96
	push	ax	;@08A99
	call	WARNING	;@08A9A
	mov	es, word ptr cs:DATA_SEGMENT	;@08A9D
	lds	bx, dword ptr es:[DATA_SEGMENT_PTR]	;@08AA2
	mov	ds, word ptr [bx]	;@08AA7
	pop	si	;@08AA9
@@3:	jmp	short @@10	;@08AAA
@@4:	xor	ah, ah	;@08AAC
	mov	word ptr es:[OVERLAY_OPTION_ON], ax	;@08AAE
	mov	byte ptr es:[OVERLAYS_PRESENT], 1	;@08AB2
	cmp	word ptr es:[NAME_WORD_TABLE_SEG], -1	;@08AB8
	jne	@@5	;@08ABE
	push	es	;@08AC0
	pop	ds	;@08AC1
	push	si	;@08AC2
	mov	di, 82Ch	;@08AC3
	call	NEW_POOL	;@08AC6
	pop	si	;@08AC9
	mov	es, word ptr cs:DATA_SEGMENT	;@08ACA
	lds	bx, dword ptr es:[DATA_SEGMENT_PTR]	;@08ACF
	mov	ds, word ptr [bx]	;@08AD4
@@5:	call	NOTE_NAME	;@08AD6
	jmp	short @@10	;@08AD9
@@6:	call	OVERLAY_OPTION_OFF	;@08ADB
	jmp	short @@10	;@08ADE
@@7:	mov	al, 0	;@08AE0
	cmp	byte ptr es:[OUTPUT_FILE_KIND], 1	;@08AE2
	je	@@10	;@08AE8
	mov	al, 1	;@08AEA
	jmp	short @@9	;@08AEC
@@8:	xor	ax, ax	;@08AEE
@@9:	mov	byte ptr es:[KEEP_DEBUG_RECORDS], al	;@08AF0
@@10:	dec	si	;@08AF4
	dec	si	;@08AF5
	mov	si, word ptr [si]	;@08AF6
	stc	;@08AF8
	jmp	short @@12	;@08AF9
@@11:	clc	;@08AFB
@@12:	pop	es	;@08AFC
	pop	ds	;@08AFD
	pop	bx	;@08AFE
	ret	;@08AFF

; FIND_DEBUG_ENTRY: walk the list at SI for an entry marked FFh, kind 3; finding one sets 14h
; (debug information wanted).
FIND_DEBUG_ENTRY:	push	bx	;@08B00
	push	es	;@08B01
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@08B02
	mov	es, word ptr es:[bx]	;@08B06
@@1:	and	si, si	;@08B09
	je	@@3	;@08B0B
	cmp	byte ptr es:[si+2], 0FFh	;@08B0D
	jne	@@2	;@08B12
	mov	al, byte ptr es:[si+3]	;@08B14
	cmp	al, 3	;@08B18
	jne	@@2	;@08B1A
	mov	byte ptr ds:[DEBUG_INFO_WANTED], 1	;@08B1C
@@2:	mov	si, word ptr es:[si]	;@08B21
	jmp	@@1	;@08B24
@@3:	pop	es	;@08B26
	pop	bx	;@08B27
	ret	;@08B28

; CHECK_DEBUG_REQUEST: FIND_DEBUG_ENTRY in the lists at 136h and 13Ch.
CHECK_DEBUG_REQUEST:	push	si	;@08B29
	mov	si, word ptr ds:[OBJ_FILE_LIST]	;@08B2A
	call	FIND_DEBUG_ENTRY	;@08B2E
	jb	@@1	;@08B31
	mov	si, word ptr ds:[LIBRARY_LIST]	;@08B33
	call	FIND_DEBUG_ENTRY	;@08B37
	jae	@@2	;@08B3A
@@1:	mov	byte ptr ds:[DEBUG_INFO_WANTED], 1	;@08B3C
@@2:	pop	si	;@08B41
	ret	;@08B42

; PROCESS_FILES: run the current pass ([3D0h]: PASS1_RECORDS or PASS2_RECORDS) over the
; files of the list at SI: each object module, and each needed module of a library.  LINK
; calls it for the object files, then for the libraries, in each pass.
PROCESS_FILES:	push	bp	;@08B43
	mov	bp, sp	;@08B44
	sub	sp, 80h	;@08B46
@@1:	and	si, si	;@08B4A
	jne	@@2	;@08B4C
	jmp	@@15	;@08B4E
@@2:	add	si, 2	;@08B51
	call	FILE_LIST_OPTION	;@08B54
	jb	@@1	;@08B57
	push	si	;@08B59
	push	ds	;@08B5A
	mov	bx, 92BBh	;@08B5B
	push	bx	;@08B5E
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@08B5F
	push	word ptr es:[bx]	;@08B63
	push	si	;@08B66
	call	far ptr STRING_COPY	;@08B67
	cmp	word ptr ds:[LIB_SEARCH_PATHS], 0	;@08B6C
	je	@@4	;@08B71
	cmp	byte ptr ds:[LINK_PHASE], 1	;@08B73
	je	@@3	;@08B78
	cmp	byte ptr ds:[LINK_PHASE], 4	;@08B7A
	je	@@3	;@08B7F
	mov	ax, word ptr ds:[INPUT_FILE_NAME]	;@08B81
	cmp	ax, 3043h	;@08B84
	je	@@3	;@08B87
	cmp	ax, 3063h	;@08B89
	jne	@@4	;@08B8C
@@3:	push	ds	;@08B8E
	pop	es	;@08B8F
	mov	di, 92BBh	;@08B90
	push	es	;@08B93
	push	di	;@08B94
	call	far ptr STRING_LENGTH	;@08B95
	mov	cx, ax	;@08B9A
	mov	al, 5Ch	;@08B9C
	repne scasb	;@08B9E
	je	@@4	;@08BA0
	push	ds	;@08BA2
	mov	ax, 92BBh	;@08BA3
	push	ax	;@08BA6
	call	SEARCH_FILE	;@08BA7
	jae	@@4	;@08BAA
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@08BAC
	push	word ptr es:[bx]	;@08BB0
	mov	ax, word ptr ds:[LIB_SEARCH_PATHS]	;@08BB3
	push	ax	;@08BB6
	mov	di, 92BBh	;@08BB7
	push	ds	;@08BBA
	push	di	;@08BBB
	lea	ax, [bp+PF_PATH_BUFFER]	;@08BBC
	push	ss	;@08BBF
	push	ax	;@08BC0
	mov	ax, 80h	;@08BC1
	push	ax	;@08BC4
	call	TRY_PATHS	;@08BC5
	jb	@@4	;@08BC8
	mov	di, 92BBh	;@08BCA
	push	ds	;@08BCD
	pop	es	;@08BCE
	push	ss	;@08BCF
	pop	ds	;@08BD0
	lea	si, [bp+PF_PATH_BUFFER]	;@08BD1
	mov	cx, 80h	;@08BD4
	rep movsb	;@08BD7
	mov	ds, word ptr cs:DATA_SEGMENT	;@08BD9
@@4:	xor	dx, dx	;@08BDE
	mov	word ptr ds:[BUFFER_FILE_POS], dx	;@08BE0
	mov	word ptr ds:[BUFFER_FILE_POS+2], dx	;@08BE4
	mov	word ptr ds:[FILE_READ_POS], dx	;@08BE8
	mov	word ptr ds:[FILE_READ_POS+2], dx	;@08BEC
	mov	byte ptr ds:[INPUT_IS_LIBRARY], dl	;@08BF0
	cmp	byte ptr ds:[PASS_TWO_FLAG], 1	;@08BF4
	je	@@9	;@08BF9
	push	ds	;@08BFB
	cmp	byte ptr ds:[LINK_PHASE], 1	;@08BFC
	jne	@@5	;@08C01
	mov	dx, 92BBh	;@08C03
	call	FILE_SIZE	;@08C06
	mov	word ptr ds:[LIBRARY_FILE_SIZE], ax	;@08C09
	mov	word ptr ds:[LIBRARY_FILE_SIZE+2], dx	;@08C0C
@@5:	mov	ax, 3D00h	;@08C10
	mov	dx, 92BBh	;@08C13
	call	OPEN_FILE	;@08C16
	pop	ds	;@08C19
	cmp	word ptr ds:[FILE_CACHING_ENABLED], 0	;@08C1A
	je	@@6	;@08C1F
	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@08C21
	mov	word ptr [si], ax	;@08C25
	mov	word ptr [si+FL_PAGE_SIZE], 0	;@08C27
@@6:	mov	word ptr ds:[INPUT_FILE_HANDLE], ax	;@08C2C
	xchg	ax, bx	;@08C2F
	mov	ah, 3Fh	;@08C30
	mov	dx, 1250h	;@08C32
	mov	cx, 4000h	;@08C35
	cmp	byte ptr ds:[NO_EXT_DICTIONARY], 0	;@08C38
	jne	@@7	;@08C3D
	cmp	byte ptr ds:[LINK_PHASE], 1	;@08C3F
	jne	@@7	;@08C44
	mov	cx, 200h	;@08C46
@@7:	call	DOS_CALL	;@08C49
	or	ax, ax	;@08C4C
	je	@@8	;@08C4E
	add	word ptr ds:[FILE_READ_POS], ax	;@08C50
	adc	word ptr ds:[FILE_READ_POS+2], 0	;@08C54
	add	dx, ax	;@08C59
	mov	word ptr ds:[INPUT_BUFFER_END], dx	;@08C5B
	jmp	short @@12	;@08C5F
@@8:	call	BAD_OBJECT	;@08C61
@@9:	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@08C64
	mov	al, byte ptr [si+FL_FLAGS]	;@08C68
	mov	byte ptr ds:[FILE_NO_DEBUG], al	;@08C6B
	mov	ax, word ptr [si+FL_PAGE_SIZE]	;@08C6E
	mov	word ptr ds:[LIBRARY_PAGE_SIZE], ax	;@08C71
	or	al, ah	;@08C74
	mov	byte ptr ds:[INPUT_IS_LIBRARY], al	;@08C76
	mov	ax, word ptr [si+FL_DICT_POS]	;@08C79
	mov	word ptr ds:[LIBRARY_DICT_POS], ax	;@08C7C
	mov	ax, word ptr [si+FL_DICT_POS+2]	;@08C7F
	mov	word ptr ds:[LIBRARY_DICT_POS+2], ax	;@08C82
	mov	ax, word ptr [si]	;@08C85
	and	ax, ax	;@08C87
	je	@@10	;@08C89
	mov	word ptr ds:[INPUT_FILE_HANDLE], ax	;@08C8B
	mov	bx, ax	;@08C8E
	xor	cx, cx	;@08C90
	mov	dx, cx	;@08C92
	mov	ax, 4200h	;@08C94
	call	DOS_CALL	;@08C97
	jmp	short @@11	;@08C9A
@@10:	push	ds	;@08C9C
	mov	dx, 92BBh	;@08C9D
	mov	ax, 3D00h	;@08CA0
	call	OPEN_FILE	;@08CA3
	pop	ds	;@08CA6
	mov	word ptr ds:[INPUT_FILE_HANDLE], ax	;@08CA7
@@11:	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@08CAA
	mov	ah, 3Fh	;@08CAE
	mov	dx, 1250h	;@08CB0
	mov	cx, 4000h	;@08CB3
	call	DOS_CALL	;@08CB6
	or	ax, ax	;@08CB9
	je	@@8	;@08CBB
	add	word ptr ds:[FILE_READ_POS], ax	;@08CBD
	adc	word ptr ds:[FILE_READ_POS+2], 0	;@08CC1
	add	dx, ax	;@08CC6
	mov	word ptr ds:[INPUT_BUFFER_END], dx	;@08CC8
@@12:	push	bp	;@08CCC
	call	READ_MODULE	;@08CCD
	pop	bp	;@08CD0
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@08CD1
	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@08CD5
	cmp	byte ptr ds:[PASS_TWO_FLAG], 1	;@08CD9
	je	@@13	;@08CDE
	cmp	word ptr ds:[FILE_CACHING_ENABLED], 0	;@08CE0
	je	@@13	;@08CE5
	jmp	short @@14	;@08CE7
@@13:	mov	word ptr [si], 0	;@08CE9
	call	CLOSE_FILE	;@08CED
@@14:	mov	word ptr ds:[INPUT_FILE_HANDLE], 0FFFFh	;@08CF0
	add	word ptr ds:[CURRENT_LIBRARY_ENTRY], 0Ah	;@08CF6
	les	si, dword ptr ds:[DATA_SEGMENT_PTR]	;@08CFB
	mov	es, word ptr es:[si]	;@08CFF
	pop	si	;@08D02
	mov	si, word ptr es:[si-2]	;@08D03
	jmp	@@1	;@08D07
@@15:	mov	sp, bp	;@08D0A
	pop	bp	;@08D0C
	ret	;@08D0D

; SEEK_NEXT_LINKED_MODULE: (pass 2, in a library; entered by jmp) find the next module entry of
; this library that is linked (MD_LINK_ORDER 2 or more) and go on reading at it (jmp NEXT_RECORD):
; from the record buffer if its page (MD_LIBRARY_PAGE) is there, else seek to it and refill.
; When there is none (the next entry's page is not higher, or the module pools end) it sets
; CURRENT_MODULE and returns, which ends this library.
SEEK_NEXT_LINKED_MODULE:	mov	dx, word ptr es:[di+MD_LIBRARY_PAGE]	;@08D0E
	push	si	;@08D12
	mov	si, 734h	;@08D13
	push	si	;@08D16
	mov	si, word ptr [si+PL_FREE]	;@08D17
	sub	si, 18h	;@08D1A
@@1:	mov	bl, byte ptr es:[di+MD_DEBUG_KIND]	;@08D1D
	mov	bh, 0	;@08D21
	add	di, word ptr cs:BUILTIN_NAMES[bx]	;@08D23
	cmp	di, si	;@08D28
	jae	@@4	;@08D2A
@@2:	cmp	dx, word ptr es:[di+MD_LIBRARY_PAGE]	;@08D2C
	jae	@@5	;@08D30
	cmp	word ptr es:[di+MD_LINK_ORDER], 2	;@08D32
	jb	@@1	;@08D37
	add	sp, 2	;@08D39
	pop	si	;@08D3C
	mov	word ptr ds:[CURRENT_MODULE], di	;@08D3D
	mov	ax, word ptr es:[di+MD_LIBRARY_PAGE]	;@08D41
	mul	word ptr ds:[LIBRARY_PAGE_SIZE]	;@08D45
	cmp	dx, word ptr ds:[FILE_READ_POS+2]	;@08D49
	ja	@@7	;@08D4D
	jb	@@3	;@08D4F
	cmp	ax, word ptr ds:[FILE_READ_POS]	;@08D51
	jae	@@7	;@08D55
@@3:	mov	si, 1250h	;@08D57
	sub	ax, word ptr ds:[BUFFER_FILE_POS]	;@08D5A
	add	si, ax	;@08D5E
	jmp	NEXT_RECORD	;@08D60
@@4:	pop	si	;@08D63
	cmp	si, 744h	;@08D64
	ja	@@6	;@08D68
	and	di, 3	;@08D6A
	add	si, 8	;@08D6D
	push	si	;@08D70
	push	di	;@08D71
	and	di, 3	;@08D72
	shl	di, 1	;@08D75
	shl	di, 1	;@08D77
	shl	di, 1	;@08D79
	mov	es, word ptr [di+MODULE_POOL_SEGMENTS]	;@08D7B
	pop	di	;@08D7F
	jmp	@@2	;@08D80
@@5:	add	sp, 2	;@08D82
@@6:	mov	word ptr ds:[CURRENT_MODULE], di	;@08D85
	pop	si	;@08D89
	ret	;@08D8A
@@7:	mov	cx, ax	;@08D8B
	and	ax, 0FC00h	;@08D8D
	xor	cx, ax	;@08D90
	push	cx	;@08D92
	mov	cx, dx	;@08D93
	xchg	ax, dx	;@08D95
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@08D96
	mov	ax, 4200h	;@08D9A
	call	DOS_CALL	;@08D9D
	mov	word ptr ds:[BUFFER_FILE_POS], ax	;@08DA0
	mov	word ptr ds:[BUFFER_FILE_POS+2], dx	;@08DA3
	mov	word ptr ds:[FILE_READ_POS], ax	;@08DA7
	mov	word ptr ds:[FILE_READ_POS+2], dx	;@08DAA
	mov	cx, 4000h	;@08DAE
	cmp	byte ptr ds:[INPUT_IS_LIBRARY], 0	;@08DB1
	je	@@8	;@08DB6
	sub	ax, word ptr ds:[LIBRARY_DICT_POS]	;@08DB8
	sbb	dx, word ptr ds:[LIBRARY_DICT_POS+2]	;@08DBC
	not	dx	;@08DC0
	neg	ax	;@08DC2
	sbb	dx, -1	;@08DC4
	jne	@@8	;@08DC7
	cmp	ax, cx	;@08DC9
	ja	@@8	;@08DCB
	xchg	ax, cx	;@08DCD
@@8:	mov	ah, 3Fh	;@08DCE
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@08DD0
	mov	dx, 1250h	;@08DD4
	call	DOS_CALL	;@08DD7
	add	word ptr ds:[FILE_READ_POS], ax	;@08DDA
	adc	word ptr ds:[FILE_READ_POS+2], 0	;@08DDE
	add	ax, 1250h	;@08DE3
	mov	word ptr ds:[INPUT_BUFFER_END], ax	;@08DE6
	pop	si	;@08DE9
	add	si, 1250h	;@08DEA
	jmp	NEXT_RECORD	;@08DEE

; PUT_MODULE_NAME: the current module's name ([528h]).
PUT_MODULE_NAME:	mov	si, word ptr ds:[MODULE_NAME]	;@08DF1
	call	PUT_PLAIN_NAME	;@08DF5
	ret	;@08DF8

; UNUSED_PUT_MODULE_NAME: PUT_PLAIN_NAME of the name (MD_NAME) of module entry SI (nothing calls
; this) (formerly UNUSED_PUT_NAME).
UNUSED_PUT_MODULE_NAME:	push	si	;@08DF9
	and	si, 3	;@08DFA
	shl	si, 1	;@08DFD
	shl	si, 1	;@08DFF
	shl	si, 1	;@08E01
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@08E03
	pop	si	;@08E07
	mov	si, word ptr es:[si]	;@08E08
	call	PUT_PLAIN_NAME	;@08E0B
	ret	;@08E0E

; END_MESSAGE: end a message line and stop copying to the console.
END_MESSAGE:	call	PUT_NEWLINE	;@08E0F
	call	CONSOLE_OFF	;@08E12
	ret	;@08E15

; HASH_NAME_DS: HASH_NAME of a name in DS.
HASH_NAME_DS:	mov	word ptr ds:[HASH_NAME_SEGMENT], ds	;@08E16

; HASH_NAME: copy the counted name at [HASH_NAME_SEGMENT]:SI to 927Ah (upper-cased unless
; [CASE_SENSITIVE]; AH's bits ORed into the length byte, and compared with it) and look it up
; in the hash table at 527Ah. A missing name gets a new name entry (NM_SYMBOL FFFFh) at the end
; of its bucket chain, unless HASH_LOOKUP_MODE is 2, when carry is returned. ES:BX = the name
; entry, carry clear; SI is left after the source name.
HASH_NAME:	push	bp	;@08E1A
	push	dx	;@08E1B
	push	di	;@08E1C
	mov	dl, byte ptr ds:[CASE_SENSITIVE]	;@08E1D
	push	ds	;@08E21
	pop	es	;@08E22
	mov	di, 927Ah	;@08E23
	mov	ds, word ptr ds:[HASH_NAME_SEGMENT]	;@08E26
	cld	;@08E2A
	lodsb	;@08E2B
	and	al, 3Fh	;@08E2C
	mov	bx, ax	;@08E2E
	or	ah, al	;@08E30
	mov	byte ptr es:[di], ah	;@08E32
	inc	di	;@08E35
	mov	ah, 0	;@08E36
	mov	cx, ax	;@08E38
	jcxz	@@5	;@08E3A
	push	cx	;@08E3C
	or	dl, dl	;@08E3D
	jne	@@3	;@08E3F
@@1:	lodsb	;@08E41
	cmp	al, 61h	;@08E42
	jb	@@2	;@08E44
	cmp	al, 7Ah	;@08E46
	ja	@@2	;@08E48
	sub	al, 20h	;@08E4A
@@2:	stosb	;@08E4C
	xor	bl, al	;@08E4D
	rol	bx, 1	;@08E4F
	loop	@@1	;@08E51
	jmp	short @@4	;@08E53
@@3:	lodsb	;@08E55
	stosb	;@08E56
	xor	bl, al	;@08E57
	rol	bx, 1	;@08E59
	dec	cx	;@08E5B
	je	@@4	;@08E5C
	lodsb	;@08E5E
	stosb	;@08E5F
	xor	bl, al	;@08E60
	rol	bx, 1	;@08E62
	loop	@@3	;@08E64
@@4:	pop	ax	;@08E66
@@5:	push	si	;@08E67
	inc	ax	;@08E68
	push	es	;@08E69
	pop	ds	;@08E6A
	xor	bl, bh	;@08E6B
	mov	si, 927Ah	;@08E6D
	and	bx, 3FFEh	;@08E70
	mov	word ptr ds:[HASH_BUCKET], bx	;@08E74
	add	bx, 527Ah	;@08E78
	mov	dx, ds	;@08E7C
	mov	di, word ptr [bx]	;@08E7E
	cmp	di, -1	;@08E80
	je	@@10	;@08E83
	mov	dx, si	;@08E85
@@6:	mov	bp, di	;@08E87
	mov	cx, ax	;@08E89
	push	di	;@08E8B
	and	di, 3	;@08E8C
	shl	di, 1	;@08E8F
	shl	di, 1	;@08E91
	shl	di, 1	;@08E93
	mov	es, word ptr [di+NAME_POOL_SEGMENTS]	;@08E95
	pop	di	;@08E99
	inc	di	;@08E9A
	inc	di	;@08E9B
	repe cmpsb	;@08E9C
	jne	@@9	;@08E9E
@@7:	mov	bx, bp	;@08EA0
	pop	si	;@08EA2
	pop	di	;@08EA3
	pop	dx	;@08EA4
	pop	bp	;@08EA5
	clc	;@08EA6
	ret	;@08EA7
@@8:	pop	si	;@08EA8
	pop	di	;@08EA9
	pop	dx	;@08EAA
	pop	bp	;@08EAB
	stc	;@08EAC
	ret	;@08EAD
@@9:	mov	si, dx	;@08EAE
	lea	bx, [bp+HN_CHAIN_LINK]	;@08EB0
	mov	di, word ptr es:[bx]	;@08EB3
	cmp	di, -1	;@08EB6
	jne	@@6	;@08EB9
	xor	dx, dx	;@08EBB
@@10:	cmp	byte ptr ds:[HASH_LOOKUP_MODE], 2	;@08EBD
	je	@@8	;@08EC2
	mov	cx, ax	;@08EC4
	add	ax, 7	;@08EC6
	and	al, 0FCh	;@08EC9
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@08ECB
	je	@@11	;@08ED0
	add	ax, 4	;@08ED2
@@11:	push	bx	;@08ED5
	mov	bx, word ptr ds:[NAME_LIST_CURRENT_POOL]	;@08ED6
	les	di, dword ptr [bx+PL_FREE]	;@08EDA
	add	di, ax	;@08EDD
	cmp	di, word ptr [bx]	;@08EDF
	ja	@@15	;@08EE1
	xchg	word ptr [bx+PL_FREE], di	;@08EE3
	pop	bx	;@08EE6
@@12:	xor	ax, ax	;@08EE7
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@08EE9
	je	@@13	;@08EEE
	stosw	;@08EF0
	stosw	;@08EF1
@@13:	dec	ax	;@08EF2
	stosw	;@08EF3
	push	di	;@08EF4
	stosw	;@08EF5
	shr	cx, 1	;@08EF6
	rep movsw	;@08EF8
	rcl	cx, 1	;@08EFA
	rep movsb	;@08EFC
	pop	di	;@08EFE
	push	ds	;@08EFF
	and	dx, dx	;@08F00
	jne	@@14	;@08F02
	inc	bx	;@08F04
	inc	bx	;@08F05
	push	bx	;@08F06
	and	bx, 3	;@08F07
	shl	bx, 1	;@08F0A
	shl	bx, 1	;@08F0C
	shl	bx, 1	;@08F0E
	mov	ds, word ptr [bx+NAME_POOL_SEGMENTS]	;@08F10
	pop	bx	;@08F14
	dec	bx	;@08F15
	dec	bx	;@08F16
@@14:	mov	word ptr [bx], di	;@08F17
	mov	bp, di	;@08F19
	pop	ds	;@08F1B
	jmp	@@7	;@08F1C
@@15:	call	POOL_ALLOC_CHAIN	;@08F1E
	pop	bx	;@08F21
	jae	@@12	;@08F22

; GOTO_TABLE_OVERFLOW: TABLE_OVERFLOW, for a jump from further away.
GOTO_TABLE_OVERFLOW:	call	TABLE_OVERFLOW	;@08F24

; FIND_NAME: BX = the symbol of a name (HASH_NAME, which adds the name if new). Carry set when the
; name has no symbol, or the symbol is not SYF_REFERENCED and its segment was dropped (SD_ACBP
; FFh). ES is the symbol pool only when the symbol is SYF_REFERENCED, else SEGDEF_TABLE_SEG.
FIND_NAME:	call	HASH_NAME	;@08F27
	cmp	word ptr es:[bx], -1	;@08F2A
	jne	@@2	;@08F2E
@@1:	stc	;@08F30
	ret	;@08F31
@@2:	mov	bx, word ptr es:[bx]	;@08F32
	push	bx	;@08F35
	and	bx, 3	;@08F36
	shl	bx, 1	;@08F39
	shl	bx, 1	;@08F3B
	shl	bx, 1	;@08F3D
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@08F3F
	pop	bx	;@08F43
	test	byte ptr es:[bx+SY_FLAGS], 1	;@08F44
	jne	@@3	;@08F49
	push	bx	;@08F4B
	mov	bx, word ptr es:[bx]	;@08F4C
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@08F4F
	cmp	byte ptr es:[bx+SD_ACBP], 0FFh	;@08F53
	pop	bx	;@08F58
	je	@@1	;@08F59
@@3:	clc	;@08F5B
	ret	;@08F5C

; SORT: heap sort of the word entries at ES:0, CX bytes long (2 bytes an entry); BP is the
; compare routine, called with SI and DI, carry when SI goes before DI (inferred). Used for the
; debug lists, segment and export lists and the map's publics.
SORT:	cmp	cx, 2	;@08F5D
	ja	@@1	;@08F60
	ret	;@08F62
@@1:	mov	dx, cx	;@08F63
	shr	dx, 1	;@08F65
	and	dx, -2	;@08F67
@@2:	mov	ax, dx	;@08F6A
	mov	bx, ax	;@08F6C
@@3:	shl	bx, 1	;@08F6E
	cmp	bx, cx	;@08F70
	ja	@@5	;@08F72
	mov	si, word ptr es:[bx-2]	;@08F74
	je	@@4	;@08F78
	mov	di, word ptr es:[bx]	;@08F7A
	call	bp	;@08F7D
	jae	@@4	;@08F7F
	add	bx, 2	;@08F81
	mov	si, di	;@08F84
@@4:	mov	di, si	;@08F86
	mov	si, ax	;@08F88
	mov	si, word ptr es:[si-2]	;@08F8A
	call	bp	;@08F8E
	jae	@@5	;@08F90
	mov	word ptr es:[bx-2], si	;@08F92
	mov	si, ax	;@08F96
	mov	word ptr es:[si-2], di	;@08F98
	mov	ax, bx	;@08F9C
	jmp	@@3	;@08F9E
@@5:	sub	dx, 2	;@08FA0
	jne	@@2	;@08FA3
	mov	dx, cx	;@08FA5
	sub	dx, 2	;@08FA7
@@6:	sub	bx, bx	;@08FAA
	mov	ax, word ptr es:[bx]	;@08FAC
	mov	di, dx	;@08FAF
	push	word ptr es:[di]	;@08FB1
	mov	word ptr es:[di], ax	;@08FB4
	sub	dx, 2	;@08FB7
@@7:	mov	ax, bx	;@08FBA
	inc	bx	;@08FBC
	shl	bx, 1	;@08FBD
	cmp	bx, dx	;@08FBF
	ja	@@9	;@08FC1
	mov	si, word ptr es:[bx]	;@08FC3
	je	@@8	;@08FC6
	mov	di, word ptr es:[bx+2]	;@08FC8
	call	bp	;@08FCC
	jae	@@8	;@08FCE
	mov	si, di	;@08FD0
	add	bx, 2	;@08FD2
@@8:	mov	di, ax	;@08FD5
	mov	word ptr es:[di], si	;@08FD7
	jmp	@@7	;@08FDA
@@9:	pop	di	;@08FDC
@@10:	or	ax, ax	;@08FDD
	je	@@11	;@08FDF
	mov	bx, ax	;@08FE1
	shr	bx, 1	;@08FE3
	dec	bx	;@08FE5
	and	bx, -2	;@08FE6
	mov	si, word ptr es:[bx]	;@08FE9
	call	bp	;@08FEC
	jae	@@11	;@08FEE
	xchg	ax, bx	;@08FF0
	mov	word ptr es:[bx], si	;@08FF1
	jmp	@@10	;@08FF4
@@11:	mov	bx, ax	;@08FF6
	mov	word ptr es:[bx], di	;@08FF8
	or	dx, dx	;@08FFB
	jne	@@6	;@08FFD
	ret	;@08FFF

; PUT_DECIMAL_PADDED: AX in decimal, right-aligned in CX+1 columns (CX spaces less one per extra
; digit, at least one space; CX must be at least the digit count; recursive, a digit per call).
PUT_DECIMAL_PADDED:	cmp	ax, 0Ah	;@09000
	jb	@@1	;@09003
	push	dx	;@09005
	push	bx	;@09006
	mov	bx, 0Ah	;@09007
	sub	dx, dx	;@0900A
	div	bx	;@0900C
	pop	bx	;@0900E
	dec	cx	;@0900F
	call	PUT_DECIMAL_PADDED	;@09010
	mov	ax, dx	;@09013
	pop	dx	;@09015
	jmp	short @@3	;@09016
@@1:	push	ax	;@09018
	mov	al, 20h	;@09019
@@2:	mov	al, 20h	;@0901B
	call	PUT_CHAR	;@0901D
	loop	@@2	;@09020
	pop	ax	;@09022
@@3:	add	al, 30h	;@09023
	call	PUT_CHAR	;@09025
	ret	;@09028

; PUT_LINEAR_ADDRESS: frame BX plus the 20-bit offset DL:AX as one five-digit hex address,
; then "H ".
PUT_LINEAR_ADDRESS:	mov	dh, 0Fh	;@09029
	and	dl, dh	;@0902B
	and	dh, al	;@0902D
	xor	al, dh	;@0902F
	or	al, dl	;@09031
	mov	cl, 4	;@09033
	ror	ax, cl	;@09035
	add	ax, bx	;@09037
	call	PUT_HEX_WORD	;@09039
	mov	al, dh	;@0903C
	call	PUT_HEX_DIGIT	;@0903E
	call	PUT_INLINE	;@09041
	db	2, 48h, 20h	;@09044
	ret	;@09047

; PUT_NAME_PADDED: a name (PUT_PLAIN_NAME), then spaces up to CX columns, and always one more.
PUT_NAME_PADDED:	push	cx	;@09048
	call	PUT_PLAIN_NAME	;@09049
	mov	al, 20h	;@0904C
	sub	cx, word ptr ds:[LAST_NAME_LENGTH]	;@0904E
	jbe	@@2	;@09052
@@1:	call	PUT_CHAR	;@09054
	loop	@@1	;@09057
@@2:	call	PUT_CHAR	;@09059
	pop	cx	;@0905C
	ret	;@0905D

; DELETE_OUTPUT: (Ctrl-Break, from CTRL_BREAK_HANDLER while the output is being written) delete
; the output file named in the list at 13Ah (OUTPUT_NAME_LIST), when its name is known
; (OUTPUT_NAME_KNOWN) and DATA_SEGMENT_PTR is set (not FFFFh).
DELETE_OUTPUT:	push	ds	;@0905E
	mov	ds, word ptr cs:DATA_SEGMENT	;@0905F
	cmp	byte ptr ds:[OUTPUT_NAME_KNOWN], 0	;@09064
	pop	ds	;@09069
	je	@@2	;@0906A
	push	ds	;@0906C
	mov	dx, word ptr ds:[DATA_SEGMENT_PTR]	;@0906D
	cmp	dx, -1	;@09071
	je	@@1	;@09074
	mov	dx, word ptr ds:[OUTPUT_NAME_LIST]	;@09076
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0907A
	mov	ds, word ptr [bx]	;@0907E
	add	dx, 2	;@09080
	mov	ah, 41h	;@09083
	int	21h	;@09085
@@1:	pop	ds	;@09087
@@2:	ret	;@09088

; IS_COM_OUTPUT: zero flag set when the output file's extension is .com.
IS_COM_OUTPUT:	mov	di, word ptr ds:[OUTPUT_NAME_LIST]	;@09089
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0908D
	mov	es, word ptr es:[bx]	;@09091
	add	di, 2	;@09094
	xor	al, al	;@09097
	mov	cx, 64h	;@09099
	repne scasb	;@0909C
	cmp	word ptr es:[di-4], 6F63h	;@0909E
	jne	@@1	;@090A4
	cmp	byte ptr es:[di-2], 6Dh	;@090A6
@@1:	ret	;@090AB

; FIND_EXTERNAL_LINK: for the external of index BX (from 4001h), the entry of [186h] in its
; symbol's list (+0Ah, at 7A6h); carry when there is none.
FIND_EXTERNAL_LINK:	push	ax	;@090AC
	sub	bx, 4001h	;@090AD
	shl	bx, 1	;@090B1
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@090B3
	mov	es, word ptr ds:[EXTERN_TABLE_SEG]	;@090B7
	mov	bx, word ptr es:[bx]	;@090BB
	push	bx	;@090BE
	and	bx, 3	;@090BF
	shl	bx, 1	;@090C2
	shl	bx, 1	;@090C4
	shl	bx, 1	;@090C6
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@090C8
	pop	bx	;@090CC
	push	bx	;@090CD
	mov	bx, word ptr es:[bx+SY_COMMUNAL_LIST]	;@090CE
	mov	es, word ptr ds:[COMMUNAL_LIST_SEG]	;@090D2
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@090D6
	jmp	short @@2	;@090D9
@@1:	cmp	ax, word ptr es:[bx+CM_MODULE]	;@090DB
	je	@@3	;@090DF
	mov	bx, word ptr es:[bx]	;@090E1
@@2:	cmp	bx, -1	;@090E4
	jne	@@1	;@090E7
	stc	;@090E9
	pop	bx	;@090EA
	jmp	short @@4	;@090EB
@@3:	clc	;@090ED
	add	sp, 2	;@090EE
@@4:	pop	ax	;@090F1
	ret	;@090F2

; FRAME_OF_SEGMENT: AX = the frame value of frame entry SI (GROUP_TABLE_SEG): its number
; (GE_NUMBER) for NE output; else its paragraph, or for an overlay frame (kind 3/4) the
; paragraph of the frame of its first segment's stub segment.
FRAME_OF_SEGMENT:	push	si	;@090F3
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@090F4
	mov	ax, word ptr es:[si+GE_NUMBER]	;@090F8
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@090FC
	jne	@@2	;@09101
	cmp	byte ptr es:[si+GE_KIND], 3	;@09103
	jl	@@1	;@09108
	mov	si, word ptr es:[si+GE_FIRST_SEGMENT]	;@0910A
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0910E
	mov	si, word ptr es:[si+SG_STUB_SEGMENT]	;@09112
	mov	si, word ptr es:[si]	;@09116
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@09119
@@1:	mov	ax, word ptr es:[si+GE_PARAGRAPH]	;@0911D
@@2:	pop	si	;@09121
	ret	;@09122

; SYMBOL_IS_LINKED: carry when the symbol DI is defined in a linked module, or (Windows) is an
; import that was used.
SYMBOL_IS_LINKED:	push	di	;@09123
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@09124
	je	@@1	;@09129
	test	byte ptr es:[di+SY_FLAGS], 20h	;@0912B
	jne	@@5	;@09130
@@1:	mov	di, word ptr es:[di+SY_MODULE]	;@09132
	cmp	di, -1	;@09136
	je	@@3	;@09139
	push	di	;@0913B
	and	di, 3	;@0913C
	shl	di, 1	;@0913F
	shl	di, 1	;@09141
	shl	di, 1	;@09143
	mov	es, word ptr [di+MODULE_POOL_SEGMENTS]	;@09145
	pop	di	;@09149
	cmp	word ptr es:[di+MD_LINK_ORDER], 2	;@0914A
	jb	@@3	;@0914F
@@2:	stc	;@09151
	jmp	short @@4	;@09152
@@3:	clc	;@09154
@@4:	pop	di	;@09155
	lahf	;@09156
	push	di	;@09157
	and	di, 3	;@09158
	shl	di, 1	;@0915B
	shl	di, 1	;@0915D
	shl	di, 1	;@0915F
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@09161
	pop	di	;@09165
	sahf	;@09166
	ret	;@09167
@@5:	mov	di, word ptr es:[di+SY_IMPORT]	;@09168
	mov	es, word ptr ds:[IMPORT_TABLE_SEG]	;@0916C
	cmp	word ptr es:[di+IMP_REFERENCED], 0	;@09170
	jne	@@2	;@09175
	jmp	@@3	;@09177

; CLOSE_CACHED_FILE: (OPEN_FILE, too many open files) stop keeping input files open
; (FILE_CACHING_ENABLED = 0) and close the first one in the file table that is open; carry when
; there is none.
CLOSE_CACHED_FILE:	mov	word ptr ds:[FILE_CACHING_ENABLED], 0	;@09179
	mov	cx, word ptr ds:[FILE_COUNT]	;@0917F
	jcxz	@@2	;@09183
	mov	si, word ptr ds:[FILE_TABLE]	;@09185
@@1:	mov	bx, word ptr [si]	;@09189
	and	bx, bx	;@0918B
	jne	@@3	;@0918D
	add	si, 0Ah	;@0918F
	loop	@@1	;@09192
@@2:	stc	;@09194
	ret	;@09195
@@3:	mov	word ptr [si], 0	;@09196
	push	dx	;@0919A
	call	CLOSE_FILE	;@0919B
	pop	dx	;@0919E
	clc	;@0919F
	ret	;@091A0

; ALLOC_FILE_TABLE: count the object and library files (lists at 138h and 13Eh; FILE_COUNT;
; FILE_LIST_TAIL = the last entry of the library list, 13Eh when empty) and allocate a zeroed
; table (FILE_TABLE) of 0Ah-byte entries for them plus 20h spare ones; then the 200h-byte buffer
; of default library names (20h slots).
ALLOC_FILE_TABLE:	xor	dx, dx	;@091A1
	xor	ax, ax	;@091A3
	mov	cx, 0Ah	;@091A5
	mov	si, 138h	;@091A8
	call	@@1	;@091AB
	mov	si, 13Eh	;@091AE
	call	@@1	;@091B1
	mov	word ptr ds:[FILE_LIST_TAIL], si	;@091B4
	mov	word ptr ds:[FILE_COUNT], dx	;@091B8
	add	ax, 140h	;@091BC
	push	ax	;@091BF
	call	TABLE_ALLOC	;@091C0
	pop	cx	;@091C3
	mov	word ptr ds:[FILE_TABLE], di	;@091C4
	xor	ax, ax	;@091C8
	shr	cx, 1	;@091CA
	rep stosw	;@091CC
	mov	ax, 200h	;@091CE
	call	TABLE_ALLOC	;@091D1
	mov	word ptr ds:[DEFAULT_LIB_NAMES_FREE], di	;@091D4
	add	di, 200h	;@091D8
	mov	word ptr ds:[DEFAULT_LIB_NAMES_END], di	;@091DC
	mov	word ptr ds:[DEFAULT_LIB_SLOTS_LEFT], 20h	;@091E0
	ret	;@091E6
@@1:	push	ds	;@091E7
	mov	es, word ptr cs:DATA_SEGMENT	;@091E8
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@091ED
	mov	ds, word ptr [bx]	;@091F1
@@2:	mov	bx, word ptr es:[si]	;@091F3
	push	ds	;@091F6
	pop	es	;@091F7
	and	bx, bx	;@091F8
	je	@@3	;@091FA
	add	ax, cx	;@091FC
	inc	dx	;@091FE
	mov	si, bx	;@091FF
	jmp	@@2	;@09201
@@3:	pop	ds	;@09203
	ret	;@09204

; TABLE_ALLOC: AX more bytes at the top of TLINK's tables ([0Ch]), up to their limit
; ([0Eh]).
TABLE_ALLOC:	mov	di, word ptr ds:[TABLE_ALLOC_PTR]	;@09205
	add	ax, di	;@09209
	mov	word ptr ds:[TABLE_ALLOC_PTR], ax	;@0920B
	cmp	ax, word ptr ds:[TABLE_ALLOC_LIMIT]	;@0920E
	jae	@@1	;@09212
	push	ds	;@09214
	pop	es	;@09215
	ret	;@09216
@@1:	jmp	OUT_OF_MEMORY	;@09217

; GET_SWITCH_CHAR: DOS's switch character (int 21h AX=3700h) in AL.
GET_SWITCH_CHAR:	push	dx	;@0921A
	mov	ax, 3700h	;@0921B
	int	21h	;@0921E
	mov	al, dl	;@09220
	pop	dx	;@09222
	ret	;@09223

; CLASS_KIND, SEGMENT_KIND: what a segment is, from its class (SI) and ACBP (AL); AX = FFh the
; stack (class STACK with stack combine), 2 STUBSEG, 4 @OVYDATA or 3 the overlay class (only
; when OVERLAYS_PRESENT), FDh __GHOST__, 1 a class ending in CODE, else 0 (also no class).
; SEGMENT_KIND takes them from the SEGDEF entry at ES:SI.
CLASS_KIND:	push	bx	;@09224
	push	ds	;@09225
	mov	ah, 0	;@09226
	cmp	si, word ptr ds:[STACK_NAME]	;@09228
	jne	@@1	;@0922C
	inc	ah	;@0922E
@@1:	and	al, 1Ch	;@09230
	cmp	al, 14h	;@09232
	jne	@@2	;@09234
	inc	ah	;@09236
@@2:	mov	al, 0FFh	;@09238
	dec	ah	;@0923A
	jg	@@5	;@0923C
	mov	al, 2	;@0923E
	cmp	si, word ptr ds:[STUBSEG_NAME]	;@09240
	je	@@5	;@09244
	mov	al, 0	;@09246
	cmp	si, -1	;@09248
	je	@@5	;@0924B
	cmp	byte ptr ds:[OVERLAYS_PRESENT], 0	;@0924D
	je	@@3	;@09252
	mov	al, 4	;@09254
	cmp	si, word ptr ds:[OVYDATA_NAME]	;@09256
	je	@@5	;@0925A
	mov	al, 3	;@0925C
	cmp	si, word ptr ds:[OVERLAY_CLASS_NAME]	;@0925E
	je	@@5	;@09262
@@3:	mov	al, 0FDh	;@09264
	cmp	si, word ptr ds:[GHOST_NAME]	;@09266
	je	@@5	;@0926A
	mov	al, 1	;@0926C
	push	si	;@0926E
	and	si, 3	;@0926F
	shl	si, 1	;@09272
	shl	si, 1	;@09274
	shl	si, 1	;@09276
	mov	ds, word ptr [si+NAME_POOL_SEGMENTS]	;@09278
	pop	si	;@0927C
	mov	bl, byte ptr [si+NM_LENGTH]	;@0927D
	and	bx, 3Fh	;@09280
	cmp	bl, 4	;@09283
	jb	@@4	;@09286
	cmp	word ptr [bx+si+1], 4544h	;@09288
	jne	@@4	;@0928D
	cmp	word ptr [bx+si-1], 4F43h	;@0928F
	je	@@5	;@09294
@@4:	mov	al, 0	;@09296
@@5:	cbw	;@09298
	pop	ds	;@09299
	pop	bx	;@0929A
	ret	;@0929B
; SEGMENT_KIND: AL = the attributes of segment entry SI, AX = the kind of its class (CLASS_KIND).
SEGMENT_KIND:	push	si	;@0929C
	mov	al, byte ptr es:[si+SD_ACBP]	;@0929D
	mov	si, word ptr es:[si+SD_CLASS]	;@092A1
	call	CLASS_KIND	;@092A5
	pop	si	;@092A8
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@092A9
	ret	;@092AD

; PSTRING_TO_ASCIZ: copy a counted string ([bp+P2A_SOURCE]) to [bp+P2A_DEST] as an ASCIZ string.
PSTRING_TO_ASCIZ:	push	bp	;@092AE
	mov	bp, sp	;@092AF
	push	ds	;@092B1
	push	es	;@092B2
	push	si	;@092B3
	push	di	;@092B4
	push	ax	;@092B5
	push	cx	;@092B6
	les	di, dword ptr [bp+P2A_DEST]	;@092B7
	lds	si, dword ptr [bp+P2A_SOURCE]	;@092BA
	lodsb	;@092BD
	mov	cl, al	;@092BE
	and	cx, 3Fh	;@092C0
	rep movsb	;@092C3
	xor	ax, ax	;@092C5
	stosb	;@092C7
	pop	cx	;@092C8
	pop	ax	;@092C9
	pop	di	;@092CA
	pop	si	;@092CB
	pop	es	;@092CC
	pop	ds	;@092CD
	mov	sp, bp	;@092CE
	pop	bp	;@092D0
	ret	8	;@092D1

; CLOSE_OUTPUT: close the map file and the output file.
CLOSE_OUTPUT:	push	bx	;@092D4
	mov	bx, word ptr ds:[MAP_FILE_HANDLE]	;@092D5
	call	CLOSE_FILE	;@092D9
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]	;@092DC
	call	CLOSE_FILE	;@092E0
	pop	bx	;@092E3
	ret	;@092E4

; TERMINATE: (from FAIL_EXIT, the error exit) delete the output file if an output name was given,
; give back EMS and extended memory (SHUTDOWN) and end TLINK with exit code 2.
TERMINATE:	push	ds	;@092E5
	mov	dx, word ptr ds:[OUTPUT_NAME_LIST]	;@092E6
	cmp	dx, 0	;@092EA
	je	@@1	;@092ED
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@092EF
	mov	ds, word ptr [bx]	;@092F3
	add	dx, 2	;@092F5
	push	ds	;@092F8
	push	dx	;@092F9
	call	@@2	;@092FA
@@1:	mov	ax, 2	;@092FD
	push	ax	;@09300
	call	@@3	;@09301
	pop	ds	;@09304
	ret	;@09305
@@2:	push	bp	;@09306
	mov	bp, sp	;@09307
	push	ds	;@09309
	push	dx	;@0930A
	lds	dx, dword ptr [bp+TRM_DELETE_NAME]	;@0930B
	mov	ah, 41h	;@0930E
	int	21h	;@09310
	pop	dx	;@09312
	pop	ds	;@09313
	pop	bp	;@09314
	ret	4	;@09315
@@3:	push	bp	;@09318
	mov	bp, sp	;@09319
	call	SHUTDOWN	;@0931B
	mov	ax, word ptr [bp+TRM_EXIT_CODE]	;@0931E
	mov	ah, 4Ch	;@09321
	int	21h	;@09323
	pop	bp	;@09325
	ret	2	;@09326

; INTERNAL_ERROR: "Internal linker error" with a number.
INTERNAL_ERROR:	push	ax	;@09329
	mov	ax, 2	;@0932A
	push	ax	;@0932D
	mov	ax, M_INTERNAL_ERROR	;@0932E
	push	ax	;@09331
	call	FATAL	;@09332

; SET_OUTPUT_EXTENSION: if the output name got the default extension (OUTPUT_EXT_DEFAULTED), put
; the letters AX, BL in place of its last three: com for /t and /T?c, dll for /T?d and the .DEF
; LIBRARY statement.
SET_OUTPUT_EXTENSION:	cmp	byte ptr ds:[OUTPUT_EXT_DEFAULTED], 1	;@09335
	jne	@@1	;@0933A
	push	di	;@0933C
	push	ax	;@0933D
	push	bx	;@0933E
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0933F
	mov	es, word ptr es:[bx]	;@09343
	mov	di, word ptr ds:[OUTPUT_NAME_LIST]	;@09346
	add	di, 2	;@0934A
	xor	al, al	;@0934D
	mov	cx, 64h	;@0934F
	repne scasb	;@09352
	pop	bx	;@09354
	pop	ax	;@09355
	mov	word ptr es:[di-4], ax	;@09356
	mov	byte ptr es:[di-2], bl	;@0935A
	pop	di	;@0935E
@@1:	ret	;@0935F

; FIND_ENV_STRING: find [bp+FES_NAME] (length [bp+FES_NAME_LENGTH]) among the strings at [bp+FES_ENVIRONMENT].
FIND_ENV_STRING:	push	bp	;@09360
	mov	bp, sp	;@09361
	push	ds	;@09363
	les	di, dword ptr [bp+FES_ENVIRONMENT]	;@09364
@@1:	cmp	byte ptr es:[di], 0	;@09367
	je	@@2	;@0936B
	lds	si, dword ptr [bp+FES_NAME]	;@0936D
	mov	cx, word ptr [bp+FES_NAME_LENGTH]	;@09370
	repe cmpsb	;@09373
	je	@@3	;@09375
	xor	ax, ax	;@09377
	mov	cx, 0FFFFh	;@09379
	repne scasb	;@0937C
	je	@@1	;@0937E
@@2:	xor	ax, ax	;@09380
	mov	dx, ax	;@09382
	jmp	short @@4	;@09384
@@3:	mov	dx, es	;@09386
	mov	ax, di	;@09388
@@4:	pop	ds	;@0938A
	mov	sp, bp	;@0938B
	pop	bp	;@0938D
	ret	0Ah	;@0938E

; FIND_PROGRAM_PATH: (DOS 3 and later) the path TLINK was run from, after the environment's
; strings, so that TLINK.CFG can be looked for in its directory.
FIND_PROGRAM_PATH:	push	es	;@09391
	push	cx	;@09392
	push	di	;@09393
	db	0BFh, 0A7h, 1	;@09394
	mov	es, di	;@09397
	mov	di, word ptr es:[DGROUP_ENV_SEGMENT]	;@09399
	mov	es, di	;@0939E
	xor	di, di	;@093A0
@@1:	xor	ax, ax	;@093A2
	mov	cx, 0FFFFh	;@093A4
	repne scasb	;@093A7
	je	@@2	;@093A9
	stc	;@093AB
	jmp	short @@3	;@093AC
@@2:	cmp	byte ptr es:[di], 0	;@093AE
	jne	@@1	;@093B2
	add	di, 3	;@093B4
	mov	dx, es	;@093B7
	mov	ax, di	;@093B9
	clc	;@093BB
@@3:	pop	di	;@093BC
	pop	cx	;@093BD
	pop	es	;@093BE
	ret	;@093BF

; TRY_PATHS: try each directory of a ';'-separated list in turn for a file.
TRY_PATHS:	push	bp	;@093C0
	mov	bp, sp	;@093C1
	sub	sp, 4	;@093C3
	push	ds	;@093C6
	push	si	;@093C7
	lds	si, dword ptr [bp+TP_PATH_LIST]	;@093C8
	mov	byte ptr [bp+TP_END_OF_LIST], 0	;@093CB
@@1:	mov	cx, word ptr [bp+TP_BUFFER_SIZE]	;@093CF
	dec	cx	;@093D2
	les	di, dword ptr [bp+TP_BUFFER]	;@093D3
	lodsb	;@093D6
	or	al, al	;@093D7
	jne	@@3	;@093D9
	jmp	short @@7	;@093DB
@@2:	lodsb	;@093DD
	or	al, al	;@093DE
	jne	@@3	;@093E0
	mov	byte ptr [bp+TP_END_OF_LIST], 1	;@093E2
	jmp	short @@4	;@093E6
@@3:	cmp	al, 3Bh	;@093E8
	je	@@4	;@093EA
	stosb	;@093EC
	loop	@@2	;@093ED
	jmp	short @@7	;@093EF
@@4:	mov	word ptr [bp+TP_PATH_LIST], si	;@093F1
	mov	al, 5Ch	;@093F4
	stosb	;@093F6
	lds	si, dword ptr [bp+TP_FILE_NAME]	;@093F7
@@5:	lodsb	;@093FA
	or	al, al	;@093FB
	je	@@6	;@093FD
	stosb	;@093FF
	loop	@@5	;@09400
	jmp	short @@7	;@09402
@@6:	xor	al, al	;@09404
	stosb	;@09406
	push	word ptr [bp+TP_BUFFER_SEG]	;@09407
	push	word ptr [bp+TP_BUFFER]	;@0940A
	call	SEARCH_FILE	;@0940D
	jae	@@8	;@09410
	lds	si, dword ptr [bp+TP_PATH_LIST]	;@09412
	jmp	@@1	;@09415
@@7:	stc	;@09417
@@8:	mov	dx, word ptr [bp+TP_BUFFER_SEG]	;@09418
	mov	ax, word ptr [bp+TP_BUFFER]	;@0941B
	pop	si	;@0941E
	pop	ds	;@0941F
	mov	sp, bp	;@09420
	pop	bp	;@09422
	ret	0Eh	;@09423

; SEARCH_FILE: find a file (int 21h find first, with a DTA of its own on the stack).
SEARCH_FILE:	push	bp	;@09426
	mov	bp, sp	;@09427
	sub	sp, 2Fh	;@09429
	push	ds	;@0942C
	mov	ah, 2Fh	;@0942D
	int	21h	;@0942F
	mov	word ptr [bp+SF_OLD_DTA_SEG], es	;@09431
	mov	word ptr [bp+SF_OLD_DTA_OFF], bx	;@09434
	mov	ah, 1Ah	;@09437
	push	ss	;@09439
	pop	ds	;@0943A
	lea	dx, [bp+SF_DTA]	;@0943B
	int	21h	;@0943E
	mov	ah, 4Eh	;@09440
	xor	cx, cx	;@09442
	lds	dx, dword ptr [bp+SF_FILE_NAME]	;@09444
	int	21h	;@09447
	pushf	;@09449
	mov	ds, word ptr [bp+SF_OLD_DTA_SEG]	;@0944A
	mov	dx, word ptr [bp+SF_OLD_DTA_OFF]	;@0944D
	mov	ah, 1Ah	;@09450
	int	21h	;@09452
	popf	;@09454
	pop	ds	;@09455
	mov	sp, bp	;@09456
	pop	bp	;@09458
	ret	4	;@09459

; SET_ALIGNMENT: the /A segment alignment factor.
SET_ALIGNMENT:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0945C
	jne	@@2	;@09461
	mov	word ptr ds:[NE_ALIGNMENT_SHIFT], 4	;@09463
	mov	word ptr ds:[SEGMENT_ALIGN_MASK], 0Fh	;@09469
	jmp	short @@5	;@0946F
@@1:	xor	ax, ax	;@09471
	push	ax	;@09473
	mov	ax, M_BAD_ALIGN_SIZE	;@09474
	push	ax	;@09477
	call	ERROR	;@09478
	jmp	short @@5	;@0947B
@@2:	mov	cx, word ptr ds:[NE_SEGMENT_ALIGNMENT]	;@0947D
	jcxz	@@1	;@09481
	xor	bx, bx	;@09483
@@3:	inc	bx	;@09485
	shr	cx, 1	;@09486
	jne	@@3	;@09488
	dec	bx	;@0948A
	mov	word ptr ds:[NE_ALIGNMENT_SHIFT], bx	;@0948B
	mov	cx, bx	;@0948F
	mov	ax, 1	;@09491
@@4:	shl	ax, 1	;@09494
	loop	@@4	;@09496
	dec	ax	;@09498
	mov	word ptr ds:[SEGMENT_ALIGN_MASK], ax	;@09499
@@5:	ret	;@0949C

; SET_EXE_SIZE: DX:AX bytes as 512-byte pages and the bytes in the last page.
SET_EXE_SIZE:	push	ax	;@0949D
	push	bx	;@0949E
	push	dx	;@0949F
	mov	bx, 200h	;@094A0
	div	bx	;@094A3
	mov	word ptr ds:[EXE_LAST_PAGE_BYTES], dx	;@094A5
	neg	dx	;@094A9
	adc	ax, 0	;@094AB
	mov	word ptr ds:[EXE_PAGE_COUNT], ax	;@094AE
	pop	dx	;@094B1
	pop	bx	;@094B2
	pop	ax	;@094B3
	ret	;@094B4
	db	0Bh dup (0)	;@094B5

; FLUSH_OUTPUT: write the output buffer (5540h up to DI) to the map file (handle at
; [20h], unless FFFFh) and, when [7645h] is 1, to the console too; at most 2000h
; bytes at a time; whatever went past 7540h is moved back to the start.  DI is left
; at the next free byte, also kept in [7641h].
FLUSH_OUTPUT:	push	ax	;@094C0
	push	bx	;@094C1
	push	cx	;@094C2
	push	dx	;@094C3
	push	si	;@094C4
	push	es	;@094C5
	mov	cx, di	;@094C6
	mov	dx, 9340h	;@094C8
	sub	cx, dx	;@094CB
	cmp	cx, 2000h	;@094CD
	jb	@@1	;@094D1
	mov	cx, 2000h	;@094D3
@@1:	mov	ah, 40h	;@094D6
	mov	bx, word ptr ds:[MAP_FILE_HANDLE]	;@094D8
	cmp	bx, -1	;@094DC
	je	@@2	;@094DF
	call	DOS_CALL	;@094E1
@@2:	cmp	byte ptr ds:[CONSOLE_COPY_FLAG], 1	;@094E4
	jne	@@3	;@094E9
	mov	ah, 40h	;@094EB
	mov	bx, 1	;@094ED
	call	DOS_CALL	;@094F0
@@3:	mov	si, 0B340h	;@094F3
	mov	cx, di	;@094F6
	mov	di, 9340h	;@094F8
	sub	cx, si	;@094FB
	jbe	@@4	;@094FD
	push	ds	;@094FF
	pop	es	;@09500
	cld	;@09501
	rep movsb	;@09502
@@4:	mov	word ptr ds:[OUTPUT_POINTER], di	;@09504
	pop	es	;@09508
	pop	si	;@09509
	pop	dx	;@0950A
	pop	cx	;@0950B
	pop	bx	;@0950C
	pop	ax	;@0950D
	ret	;@0950E

; PUT_CHAR: AL to the output buffer at DI, flushing when it fills.
PUT_CHAR:	mov	byte ptr [di], al	;@0950F
	inc	di	;@09511
	cmp	di, 0B340h	;@09512
	jae	@@1	;@09516
	ret	;@09518
@@1:	call	FLUSH_OUTPUT	;@09519
	ret	;@0951C
HEX_DIGITS	db	'0123456789ABCDEF'	;@0951D

; PUT_HEX_DIGIT: the low hex digit of AL to the output buffer.
PUT_HEX_DIGIT:	push	bx	;@0952D
	mov	bx, offset HEX_DIGITS	;@0952E
	and	al, 0Fh	;@09531
	xlat	byte ptr cs:[bx]	;@09533
	mov	byte ptr [di], al	;@09535
	inc	di	;@09537
	pop	bx	;@09538
	cmp	di, 0B340h	;@09539
	jae	@@1	;@0953D
	ret	;@0953F
@@1:	call	FLUSH_OUTPUT	;@09540
	ret	;@09543

; HEX_BYTE: AL as two hex digits at DI (no flush).
HEX_BYTE:	push	ax	;@09544
	push	bx	;@09545
	mov	bx, offset HEX_DIGITS	;@09546
	mov	ah, al	;@09549
	and	al, 0Fh	;@0954B
	xlat	byte ptr cs:[bx]	;@0954D
	xchg	al, ah	;@0954F
	shr	al, 1	;@09551
	shr	al, 1	;@09553
	shr	al, 1	;@09555
	shr	al, 1	;@09557
	xlat	byte ptr cs:[bx]	;@09559
	mov	word ptr [di], ax	;@0955B
	inc	di	;@0955D
	inc	di	;@0955E
	pop	bx	;@0955F
	pop	ax	;@09560
	ret	;@09561

; PUT_HEX_BYTE: AL as two hex digits to the output buffer.
PUT_HEX_BYTE:	call	HEX_BYTE	;@09562
	cmp	di, 0B340h	;@09565
	jae	@@1	;@09569
	ret	;@0956B
@@1:	call	FLUSH_OUTPUT	;@0956C
	ret	;@0956F

; PUT_HEX_WORD: AX as four hex digits to the output buffer.
PUT_HEX_WORD:	push	ax	;@09570
	mov	al, ah	;@09571
	call	PUT_HEX_BYTE	;@09573
	pop	ax	;@09576
	call	PUT_HEX_BYTE	;@09577
	ret	;@0957A

; HEX_WORD: AX as four hex digits at DI (no flush).
HEX_WORD:	push	ax	;@0957B
	mov	al, ah	;@0957C
	call	HEX_BYTE	;@0957E
	pop	ax	;@09581
	call	HEX_BYTE	;@09582
	ret	;@09585

; PUT_NEWLINE: CR LF to the output buffer.
PUT_NEWLINE:	mov	al, 0Dh	;@09586
	call	PUT_CHAR	;@09588
	mov	al, 0Ah	;@0958B
	jmp	PUT_CHAR	;@0958D

; PUT_PSTRING: the counted string at ES:SI to the output buffer at DI; its length
; is kept in [LAST_NAME_LENGTH] (for column alignment).
PUT_PSTRING:	push	ax	;@0958F
	push	cx	;@09590
	mov	cx, 0FFh	;@09591

; PUT_PSTRING_MASKED: as PUT_PSTRING with CX the mask for the length byte.
PUT_PSTRING_MASKED:	push	es	;@09594
	push	ds	;@09595
	pop	es	;@09596
	pop	ds	;@09597
	lodsb	;@09598
	and	cx, ax	;@09599
	push	cx	;@0959B
	je	@@1	;@0959C
	rep movsb	;@0959E
@@1:	push	es	;@095A0
	push	ds	;@095A1
	pop	es	;@095A2
	pop	ds	;@095A3
	pop	word ptr ds:[LAST_NAME_LENGTH]	;@095A4
	pop	cx	;@095A8
	pop	ax	;@095A9
	cmp	di, 0B340h	;@095AA
	jae	@@2	;@095AE
	ret	;@095B0
@@2:	call	FLUSH_OUTPUT	;@095B1
	ret	;@095B4

; PUT_NAME_STRING: a name record's counted string (length in the low 6 bits).
PUT_NAME_STRING:	push	ax	;@095B5
	push	cx	;@095B6
	mov	cx, 3Fh	;@095B7
	jmp	PUT_PSTRING_MASKED	;@095BA

; PUT_ASCIIZ: copy the zero-ended string at SI to the output buffer, flushing it when full
; (7540h).
PUT_ASCIIZ:	push	ds	;@095BC
	push	es	;@095BD
	mov	es, word ptr cs:DATA_SEGMENT	;@095BE
	cld	;@095C3
	jmp	short @@2	;@095C4
@@1:	stosb	;@095C6
@@2:	lodsb	;@095C7
	cmp	al, 0	;@095C8
	jne	@@1	;@095CA
	pop	es	;@095CC
	pop	ds	;@095CD
	cmp	di, 0B340h	;@095CE
	jae	@@3	;@095D2
	ret	;@095D4
@@3:	push	ds	;@095D5
	mov	ds, word ptr cs:DATA_SEGMENT	;@095D6
	call	FLUSH_OUTPUT	;@095DB
	pop	ds	;@095DE
	ret	;@095DF

; PUT_INLINE: print the counted string that follows the call, and return after it.
; Most messages are written this way: call PUT_INLINE / db length, 'text'.
PUT_INLINE:	pop	si	;@095E0
	push	cs	;@095E1
	pop	es	;@095E2
	call	PUT_PSTRING	;@095E3
	jmp	si	;@095E6

; DEMANGLE_NAME: copy the name at ES:SI+2 (a counted string) to 7601h as ASCIZ,
; lower-case it unless names are case sensitive ([120h]), and demangle it with
; UNMANGLE (DGROUP's C code) into the output buffer at DI.
DEMANGLE_NAME:	push	es	;@095E8
	pop	ds	;@095E9
	mov	es, word ptr cs:DATA_SEGMENT	;@095EA
	inc	si	;@095EF
	inc	si	;@095F0
	push	di	;@095F1
	mov	di, 0B401h	;@095F2
	cld	;@095F5
	lodsb	;@095F6
	and	ax, 3Fh	;@095F7
	stosb	;@095FA
	xchg	ax, cx	;@095FB
	rep movsb	;@095FC
	mov	al, 0	;@095FE
	stosb	;@09600
	push	es	;@09601
	pop	ds	;@09602
	mov	si, 0B401h	;@09603
	cmp	byte ptr ds:[CASE_SENSITIVE], 0	;@09606
	jne	@@3	;@0960B
	inc	si	;@0960D
@@1:	lodsb	;@0960E
	cmp	al, 5Ah	;@0960F
	ja	@@1	;@09611
	cmp	al, 41h	;@09613
	jae	@@2	;@09615
	or	al, al	;@09617
	jne	@@1	;@09619
	jmp	short @@3	;@0961B
@@2:	add	byte ptr [si-1], 20h	;@0961D
	jmp	@@1	;@09621
@@3:	pop	di	;@09623
	mov	si, 0B402h	;@09624
	push	ds	;@09627
	push	si	;@09628
	push	ds	;@09629
	push	di	;@0962A
	mov	ax, 0FFh	;@0962B
	push	ax	;@0962E
	xor	ax, ax	;@0962F
	push	ax	;@09631
	push	ax	;@09632
	push	ax	;@09633
	push	ax	;@09634
	inc	ax	;@09635
	push	ax	;@09636
	mov	ax, 1A7h	;@09637
	mov	ds, ax	;@0963A
	call	far ptr UNMANGLE	;@0963C
	mov	ds, word ptr cs:DATA_SEGMENT	;@09641
	push	ds	;@09646
	pop	es	;@09647
	ret	;@09648

; PUT_SYMBOL_NAME: a symbol's name (SI = its name handle, FFFFh for none), demangled
; when it is a C++ name (starts with '@').
PUT_SYMBOL_NAME:	push	cx	;@09649
	cmp	si, -1	;@0964A
	je	@@1	;@0964D
	push	si	;@0964F
	and	si, 3	;@09650
	shl	si, 1	;@09653
	shl	si, 1	;@09655
	shl	si, 1	;@09657
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]	;@09659
	pop	si	;@0965D
	cmp	byte ptr es:[si+NM_TEXT], 40h	;@0965E
	je	@@2	;@09663
	push	si	;@09665
	inc	si	;@09666
	inc	si	;@09667
	call	PUT_NAME_STRING	;@09668
	pop	si	;@0966B
	pop	cx	;@0966C
	ret	;@0966D
@@1:	call	PUT_INLINE	;@0966E
	db	6, '(none)'	;@09671
	pop	cx	;@09678
	ret	;@09679
@@2:	push	ax	;@0967A
	push	bx	;@0967B
	push	dx	;@0967C
	push	si	;@0967D
	push	di	;@0967E
	call	DEMANGLE_NAME	;@0967F
	pop	di	;@09682
	mov	bx, di	;@09683
	mov	cx, 0FFh	;@09685
	cld	;@09688
	mov	al, 0	;@09689
	repne scasb	;@0968B
	dec	di	;@0968D
	sub	bx, di	;@0968E
	neg	bx	;@09690
	mov	word ptr ds:[LAST_NAME_LENGTH], bx	;@09692
	pop	si	;@09696
	pop	dx	;@09697
	pop	bx	;@09698
	pop	ax	;@09699
	pop	cx	;@0969A
	cmp	di, 0B340h	;@0969B
	jae	@@3	;@0969F
	ret	;@096A1
@@3:	push	ds	;@096A2
	mov	ds, word ptr cs:DATA_SEGMENT	;@096A3
	call	FLUSH_OUTPUT	;@096A8
	pop	ds	;@096AB
	ret	;@096AC

; PUT_PLAIN_NAME: as PUT_SYMBOL_NAME, never demangled.
PUT_PLAIN_NAME:	push	cx	;@096AD
	cmp	si, -1	;@096AE
	je	@@1	;@096B1
	push	si	;@096B3
	and	si, 3	;@096B4
	shl	si, 1	;@096B7
	shl	si, 1	;@096B9
	shl	si, 1	;@096BB
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]	;@096BD
	pop	si	;@096C1
	push	si	;@096C2
	inc	si	;@096C3
	inc	si	;@096C4
	call	PUT_NAME_STRING	;@096C5
	pop	si	;@096C8
	pop	cx	;@096C9
	ret	;@096CA
@@1:	call	PUT_INLINE	;@096CB
	db	6, '(none)'	;@096CE
	pop	cx	;@096D5
	ret	;@096D6

; PUT_DECIMAL: SI as a decimal number (no leading zeros) at DI.
PUT_DECIMAL:	push	ax	;@096D7
	push	bx	;@096D8
	push	cx	;@096D9
	mov	bx, 0Ah	;@096DA
	mov	cx, 5	;@096DD
	mov	ax, 2710h	;@096E0
	cwd	;@096E3
@@1:	cmp	ax, si	;@096E4
	jbe	@@2	;@096E6
	div	bx	;@096E8
	loop	@@1	;@096EA
	mov	al, 30h	;@096EC
	mov	byte ptr [di], al	;@096EE
	inc	di	;@096F0
	jmp	short @@3	;@096F1
@@2:	xchg	ax, si	;@096F3
	div	si	;@096F4
	push	dx	;@096F6
	push	si	;@096F7
	add	al, 30h	;@096F8
	push	bx	;@096FA
	push	cx	;@096FB
	mov	byte ptr [di], al	;@096FC
	inc	di	;@096FE
	pop	cx	;@096FF
	pop	bx	;@09700
	pop	ax	;@09701
	cwd	;@09702
	div	bx	;@09703
	pop	si	;@09705
	loop	@@2	;@09706
@@3:	pop	cx	;@09708
	pop	bx	;@09709
	pop	ax	;@0970A
	ret	;@0970B

; PUT_DECIMAL_FLUSH: PUT_DECIMAL, flushing the output buffer when full (nothing calls this
; entry).
PUT_DECIMAL_FLUSH:	call	PUT_DECIMAL	;@0970C
	cmp	di, 0B340h	;@0970F
	jae	@@1	;@09713
	ret	;@09715
@@1:	call	FLUSH_OUTPUT	;@09716
	ret	;@09719

; PUT_STRING_54BB: PUT_ASCIIZ of the string at 54BBh.
PUT_STRING_54BB:	push	ds	;@0971A
	push	bx	;@0971B
	mov	si, 92BBh	;@0971C
	call	PUT_ASCIIZ	;@0971F
	pop	bx	;@09722
	pop	ds	;@09723
	ret	;@09724

; CONSOLE_ON: flush, then copy all further output to the console.
CONSOLE_ON:	mov	ds, word ptr cs:DATA_SEGMENT	;@09725
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@0972A
	call	FLUSH_OUTPUT	;@0972E
	mov	byte ptr ds:[CONSOLE_COPY_FLAG], 1	;@09731
	ret	;@09736

; CONSOLE_OFF: flush, then stop copying output to the console.
CONSOLE_OFF:	call	FLUSH_OUTPUT	;@09737
	mov	byte ptr ds:[CONSOLE_COPY_FLAG], 0FFh	;@0973A
	ret	;@0973F

; COPY_NAME: the name of name entry SI to DATA_SEGMENT:DI (ES is set here) as an ASCIZ string.
COPY_NAME:	push	ds	;@09740
	mov	es, word ptr cs:DATA_SEGMENT	;@09741
	push	si	;@09746
	and	si, 3	;@09747
	shl	si, 1	;@0974A
	shl	si, 1	;@0974C
	shl	si, 1	;@0974E
	mov	ds, word ptr [si+NAME_POOL_SEGMENTS]	;@09750
	pop	si	;@09754
	lodsw	;@09755
	lodsb	;@09756
	and	ax, 3Fh	;@09757
	mov	cx, ax	;@0975A
	rep movsb	;@0975C
	xor	al, al	;@0975E
	stosb	;@09760
	pop	ds	;@09761
	ret	;@09762

; PUT_FAR_STRING: an ASCIZ far string ([bp+PFS_STRING]) to the output buffer.
PUT_FAR_STRING:	push	bp	;@09763
	mov	bp, sp	;@09764
	push	ds	;@09766
	push	es	;@09767
	push	si	;@09768
	push	di	;@09769
	lds	si, dword ptr [bp+PFS_STRING]	;@0976A
	mov	es, word ptr cs:DATA_SEGMENT	;@0976D
; DS is still the string's segment here: OUTPUT_POINTER is read through it, which works only
; because the one caller (REPORT) passes a string in TLINK's tables.
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@09772
	cld	;@09776
	jmp	short @@2	;@09777
@@1:	stosb	;@09779
@@2:	lodsb	;@0977A
	cmp	al, 0	;@0977B
	jne	@@1	;@0977D
	mov	ds, word ptr cs:DATA_SEGMENT	;@0977F
	cmp	di, 0B340h	;@09784
	jb	@@3	;@09788
	call	FLUSH_OUTPUT	;@0978A
@@3:	mov	word ptr ds:[OUTPUT_POINTER], di	;@0978D
	pop	di	;@09791
	pop	si	;@09792
	pop	es	;@09793
	pop	ds	;@09794
	pop	bp	;@09795
	ret	4	;@09796
	db	7 dup (0)	;@09799

; COMENT_OMF_EXTENSION: a COMENT of class A0h, Microsoft's OMF extensions: an IMPDEF (1) or
; EXPDEF (2) of a Windows link.
COMENT_OMF_EXTENSION:	push	bp	;@097A0
	mov	bp, sp	;@097A1
	sub	sp, 8	;@097A3
	xor	ax, ax	;@097A6
	lodsb	;@097A8
	cmp	ax, 2	;@097A9
	je	@@7	;@097AC
	cmp	ax, 1	;@097AE
	je	@@1	;@097B1
	call	BAD_OBJECT	;@097B3
@@1:	xor	ax, ax	;@097B6
	lodsb	;@097B8
	push	ax	;@097B9
	xor	bx, bx	;@097BA
	cmp	byte ptr [si], 0	;@097BC
	je	@@3	;@097BF
	xor	ax, ax	;@097C1
	cmp	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0	;@097C3
	je	@@2	;@097C8
	inc	ax	;@097CA
@@2:	push	word ptr ds:[CASE_SENSITIVE]	;@097CB
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@097CF
	mov	ah, 0	;@097D2
	call	HASH_NAME_DS	;@097D4
	pop	ax	;@097D7
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@097D8
@@3:	mov	word ptr ds:[IMPORT_SYMBOL], bx	;@097DB
	mov	word ptr ds:[IMPORT_ENTRY_NAME], bx	;@097DF
	mov	ah, 0C0h	;@097E3
	call	HASH_NAME_DS	;@097E5
	mov	word ptr ds:[IMPORT_MODULE_NAME], bx	;@097E8
	pop	ax	;@097EC
	or	ax, ax	;@097ED
	je	@@4	;@097EF
	lodsw	;@097F1
	jmp	short @@6	;@097F2
@@4:	cmp	byte ptr [si], 0	;@097F4
	je	@@5	;@097F7
	mov	ah, 0	;@097F9
	call	HASH_NAME_DS	;@097FB
	mov	word ptr ds:[IMPORT_ENTRY_NAME], bx	;@097FE
@@5:	xor	ax, ax	;@09802
@@6:	mov	word ptr ds:[IMPORT_ORDINAL], ax	;@09804
	mov	word ptr ds:[IMPORT_FLAGS], 0	;@09807
	call	NEW_IMPORT	;@0980D
	mov	word ptr ds:[MODULE_IMPORT_ENTRY], di	;@09810
	jmp	@@11	;@09814
@@7:	xor	ax, ax	;@09817
	lodsb	;@09819
	mov	word ptr [bp+COE_EXP_FLAGS], ax	;@0981A
	mov	ah, 0	;@0981D
	call	HASH_NAME_DS	;@0981F
	mov	word ptr [bp+COE_EXPORT_NAME], bx	;@09822
	cmp	byte ptr [si], 0	;@09825
	je	@@9	;@09828
	xor	ax, ax	;@0982A
	cmp	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0	;@0982C
	je	@@8	;@09831
	inc	ax	;@09833
@@8:	push	word ptr ds:[CASE_SENSITIVE]	;@09834
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@09838
	mov	ah, 0	;@0983B
	call	HASH_NAME_DS	;@0983D
	pop	ax	;@09840
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@09841
@@9:	mov	word ptr [bp+COE_INTERNAL_NAME], bx	;@09844
	mov	bx, 0	;@09847
	mov	ax, word ptr [bp+COE_EXP_FLAGS]	;@0984A
	test	al, 80h	;@0984D
	je	@@10	;@0984F
	mov	bx, word ptr [si]	;@09851
@@10:	mov	word ptr [bp+COE_ORDINAL], bx	;@09853
	mov	bx, word ptr [bp+COE_INTERNAL_NAME]	;@09856
	push	bx	;@09859
	and	bx, 3	;@0985A
	shl	bx, 1	;@0985D
	shl	bx, 1	;@0985F
	shl	bx, 1	;@09861
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@09863
	pop	bx	;@09867
	mov	bx, word ptr es:[bx]	;@09868
	cmp	bx, -1	;@0986B
	je	@@11	;@0986E
	call	NEW_EXPORT	;@09870
	mov	word ptr es:[di+EX_INTERNAL], bx	;@09873
	mov	bx, word ptr [bp+COE_EXPORT_NAME]	;@09877
	mov	word ptr es:[di+EX_NAME], bx	;@0987A
	mov	bx, word ptr [bp+COE_ORDINAL]	;@0987E
	mov	word ptr es:[di+EX_ORDINAL], bx	;@09881
	mov	ax, word ptr [bp+COE_EXP_FLAGS]	;@09885
	or	al, 80h	;@09888
	mov	byte ptr es:[di+EX_FLAGS], al	;@0988A
	inc	word ptr ds:[EXPORT_COUNT]	;@0988E
	inc	word ptr ds:[UNNUMBERED_EXPORT_COUNT]	;@09892
@@11:	mov	sp, bp	;@09896
	pop	bp	;@09898
	ret	;@09899
OVERLAY_MANAGER_SLOTS	label	byte
	db	60h, 4, 62h, 4, 64h, 4, 66h, 4, 68h, 4, 6Ah, 4	;@0989A

; NE_FLOAT_OSFIXUP: (NE output) an offset fixup whose target name (OVERLAY_FIXUP_TARGET, set by
; FIND_FP_FIXUP_NAME) is one of the floating-point fixup names FIARQQ, FISRQQ, FICRQQ, FIERQQ,
; FIDRQQ, FIWRQQ (their name words at 460h-46Ah) gets an NE relocation record (OVERLAY_ENTRY) at
; DI + DATA_RECORD_OFFSET: type 5 (offset), flags 7 (OS fixup, additive), target the OS fixup
; number 1..6. FJARQQ, FJSRQQ, FJCRQQ (flagged too) are not in its table and get none (formerly OVERLAY_MANAGER_FIXUP).
NE_FLOAT_OSFIXUP:	push	bx	;@098A6
	push	cx	;@098A7
	push	si	;@098A8
	push	di	;@098A9
	mov	si, offset OVERLAY_MANAGER_SLOTS	;@098AA
	mov	cx, 6	;@098AD
@@1:	mov	bx, word ptr cs:[si]	;@098B0
	mov	bx, word ptr [bx]	;@098B3
	cmp	bx, word ptr ds:[OVERLAY_FIXUP_TARGET]	;@098B5
	je	@@2	;@098B9
	add	si, 2	;@098BB
	dec	cx	;@098BE
	jne	@@1	;@098BF
	jmp	short @@3	;@098C1
@@2:	not	cx	;@098C3
	and	cx, 7	;@098C5
	mov	byte ptr ds:[OVL_ENTRY_TYPE], 5	;@098C8
	mov	byte ptr ds:[OVL_ENTRY_FLAGS], 7	;@098CD
	add	di, word ptr ds:[DATA_RECORD_OFFSET]	;@098D2
	mov	word ptr ds:[OVL_ENTRY_LOCATION], di	;@098D6
	mov	word ptr ds:[OVL_ENTRY_TARGET], cx	;@098DA
	mov	word ptr ds:[OVL_ENTRY_OFFSET], 0	;@098DE
	call	OVERLAY_ENTRY	;@098E4
@@3:	pop	di	;@098E7
	pop	si	;@098E8
	pop	cx	;@098E9
	pop	bx	;@098EA
	ret	;@098EB

; NE_ADD_RELOCATION: (NE output) build the NE relocation record (6F3h) of the fixup at DI
; and write it (OVERLAY_ENTRY): an import by ordinal (flag 1) or name (2), or an internal
; reference by segment number, or, for a movable segment outside PROTMODE, through the entry
; table (FIND_ENTRY; warning "Invalid entry ... real mode" when there is none).
NE_ADD_RELOCATION:	push	si	;@098EC
	push	di	;@098ED
	push	es	;@098EE
	mov	al, dh	;@098EF
	shr	al, 1	;@098F1
	shr	al, 1	;@098F3
	cmp	al, 1	;@098F5
	jne	@@1	;@098F7
	mov	al, 5	;@098F9
@@1:	mov	byte ptr ds:[OVL_ENTRY_TYPE], al	;@098FB
	cmp	bx, -3	;@098FE
	jne	@@3	;@09901
	mov	byte ptr ds:[OVL_ENTRY_FLAGS], 1	;@09903
	mov	es, word ptr ds:[IMPORT_TABLE_SEG]	;@09908
	mov	si, cx	;@0990C
	mov	bx, word ptr es:[si+IMP_MODREF_INDEX]	;@0990E
	mov	cx, word ptr es:[si+IMP_ORDINAL]	;@09912
	and	cx, 7FFFh	;@09916
	or	cx, cx	;@0991A
	jne	@@2	;@0991C
	mov	byte ptr ds:[OVL_ENTRY_FLAGS], 2	;@0991E
	mov	cx, word ptr es:[si+IMP_NAME_OFFSET]	;@09923
@@2:	jmp	short @@9	;@09927
@@3:	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@09929
	cmp	byte ptr ds:[PROTMODE_FLAG], 1	;@0992D
	je	@@5	;@09932
	test	byte ptr es:[bx+GE_NE_FLAGS], 1	;@09934
	je	@@5	;@09939
	push	cx	;@0993B
	add	cx, word ptr ds:[FIXUP_LOCATION]	;@0993C
	test	byte ptr ds:[FIXUP_FLAGS], 20h	;@09940
	jne	@@4	;@09945
	add	cx, word ptr [di+RECORD_DATA_BUFFER]	;@09947
	cmp	dh, 8	;@0994B
	jne	@@4	;@0994E
	xor	cx, cx	;@09950
@@4:	call	FIND_ENTRY	;@09952
	cmp	ax, 0FFFFh	;@09955
	je	@@11	;@09958
	add	sp, 2	;@0995A
	mov	cx, ax	;@0995D
	mov	bx, 0FFFFh	;@0995F
	jmp	short @@6	;@09962
@@5:	mov	bx, word ptr es:[bx+GE_NUMBER]	;@09964
@@6:	xor	bh, bh	;@09968
	mov	byte ptr ds:[OVL_ENTRY_FLAGS], 0	;@0996A
	cmp	dh, 8	;@0996F
	jne	@@7	;@09972
	test	byte ptr ds:[FIXUP_FLAGS], 10h	;@09974
	jne	@@7	;@09979
	or	byte ptr ds:[OVL_ENTRY_FLAGS], 4	;@0997B
	jmp	short @@8	;@09980
@@7:	cmp	bl, 0FFh	;@09982
	je	@@8	;@09985
	add	cx, word ptr [di+RECORD_DATA_BUFFER]	;@09987
@@8:	test	byte ptr ds:[OVL_ENTRY_FLAGS], 4	;@0998B
	jne	@@10	;@09990
@@9:	mov	word ptr [di+RECORD_DATA_BUFFER], 0FFFFh	;@09992
@@10:	mov	word ptr ds:[OVL_ENTRY_TARGET], bx	;@09998
	mov	word ptr ds:[OVL_ENTRY_OFFSET], cx	;@0999C
	add	di, word ptr ds:[DATA_RECORD_OFFSET]	;@099A0
	mov	word ptr ds:[OVL_ENTRY_LOCATION], di	;@099A4
	call	OVERLAY_ENTRY	;@099A8
	pop	es	;@099AB
	pop	di	;@099AC
	pop	si	;@099AD
	ret	;@099AE
@@11:	push	ax	;@099AF
	push	bx	;@099B0
	push	dx	;@099B1
	push	si	;@099B2
	push	di	;@099B3
	push	cx	;@099B4
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@099B5
	mov	bx, word ptr es:[bx+GE_NUMBER]	;@099B9
	push	bx	;@099BD
	mov	cx, 4	;@099BE
	push	cx	;@099C1
	mov	ax, M_REAL_MODE_ENTRY	;@099C2
	push	ax	;@099C5
	call	WARNING	;@099C6
	pop	di	;@099C9
	pop	si	;@099CA
	pop	dx	;@099CB
	pop	bx	;@099CC
	pop	ax	;@099CD
	pop	cx	;@099CE
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@099CF
	jmp	@@5	;@099D3

; FIND_OR_ADD_NAME_COUNT: find the 6-byte entry for name AX in the table at 7CEh, or add one;
; a new one gets IN_NAME_OFFSET (+4) = CX + 1; returns BX = the entry and AX = the bytes a
; new name takes (length + 1), or 0 when it was already there.
FIND_OR_ADD_NAME_COUNT:	push	es	;@099D5
	push	si	;@099D6
	xor	si, si	;@099D7
	mov	es, word ptr ds:[IMPORT_NAMES_SEG]	;@099D9
@@1:	cmp	si, word ptr ds:[IMPORT_NAMES_END]	;@099DD
	jae	@@2	;@099E1
	cmp	ax, word ptr es:[si]	;@099E3
	je	@@4	;@099E6
	add	si, 6	;@099E8
	jmp	@@1	;@099EB
@@2:	mov	di, 6	;@099ED
	push	di	;@099F0
	mov	di, 7CCh	;@099F1
	call	POOL_ALLOC	;@099F4
	jae	@@3	;@099F7
	call	TABLE_OVERFLOW	;@099F9
@@3:	mov	word ptr es:[di], ax	;@099FC
	mov	word ptr es:[di+IN_NAME_OFFSET], cx	;@099FF
	inc	word ptr es:[di+IN_NAME_OFFSET]	;@09A03
	mov	bx, ax	;@09A07
	push	bx	;@09A09
	and	bx, 3	;@09A0A
	shl	bx, 1	;@09A0D
	shl	bx, 1	;@09A0F
	shl	bx, 1	;@09A11
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@09A13
	pop	bx	;@09A17
	add	bx, 2	;@09A18
	mov	al, byte ptr es:[bx]	;@09A1B
	and	ax, 3Fh	;@09A1E
	inc	ax	;@09A21
	mov	bx, di	;@09A22
	jmp	short @@5	;@09A24
@@4:	mov	bx, si	;@09A26
	xor	ax, ax	;@09A28
@@5:	pop	si	;@09A2A
	pop	es	;@09A2B
	ret	;@09A2C

; BUILD_MODULE_REFS: (NE output) for each referenced import (IMP_REFERENCED FFFFh), add its
; module's name once to the imported names (pool 7CCh, FIND_OR_ADD_NAME_COUNT) with a
; module-reference word (pool 7C4h) holding the name's offset in the imported-names table,
; and for a by-name import (IMP_ORDINAL 0) its entry name too; sets IMP_MODREF_INDEX,
; IMP_MODULE_IMPNAME and IMP_NAME_OFFSET. Returns AX = the bytes the names take (the
; imported-names table less its first byte); LINK keeps AX+1 in NE_MODULE_REF_COUNT.
BUILD_MODULE_REFS:	push	bx	;@09A2D
	push	cx	;@09A2E
	push	dx	;@09A2F
	push	si	;@09A30
	push	di	;@09A31
	push	es	;@09A32
	mov	di, 7C4h	;@09A33
	call	NEW_POOL	;@09A36
	mov	di, 7CCh	;@09A39
	call	NEW_POOL	;@09A3C
	xor	si, si	;@09A3F
	xor	cx, cx	;@09A41
	jmp	short @@3	;@09A43
@@1:	mov	es, word ptr ds:[IMPORT_TABLE_SEG]	;@09A45
	cmp	word ptr es:[si+IMP_REFERENCED], -1	;@09A49
	je	@@4	;@09A4E
@@2:	add	si, 0Ch	;@09A50
@@3:	cmp	si, word ptr ds:[IMPORT_TABLE_END]	;@09A53
	jb	@@1	;@09A57
	mov	ax, cx	;@09A59
	pop	es	;@09A5B
	pop	di	;@09A5C
	pop	si	;@09A5D
	pop	dx	;@09A5E
	pop	cx	;@09A5F
	pop	bx	;@09A60
	ret	;@09A61
@@4:	mov	ax, word ptr es:[si+IMP_MODULE]	;@09A62
	call	FIND_OR_ADD_NAME_COUNT	;@09A66
	or	ax, ax	;@09A69
	je	@@6	;@09A6B
	mov	dx, bx	;@09A6D
	mov	di, 2	;@09A6F
	push	di	;@09A72
	mov	di, 7C4h	;@09A73
	call	POOL_ALLOC	;@09A76
	jae	@@5	;@09A79
	call	TABLE_OVERFLOW	;@09A7B
@@5:	mov	bx, di	;@09A7E
	mov	word ptr es:[bx], cx	;@09A80
	inc	word ptr es:[bx]	;@09A83
	shr	bx, 1	;@09A86
	inc	bx	;@09A88
	xchg	dx, bx	;@09A89
	mov	es, word ptr ds:[IMPORT_NAMES_SEG]	;@09A8B
	mov	word ptr es:[bx+IN_MODREF], dx	;@09A8F
	mov	es, word ptr ds:[IMPORT_TABLE_SEG]	;@09A93
	mov	word ptr es:[si+IMP_MODREF_INDEX], dx	;@09A97
	mov	word ptr es:[si+IMP_MODULE_IMPNAME], bx	;@09A9B
	add	cx, ax	;@09A9F
	jmp	short @@7	;@09AA1
@@6:	mov	es, word ptr ds:[IMPORT_NAMES_SEG]	;@09AA3
	mov	ax, word ptr es:[bx+IN_MODREF]	;@09AA7
	mov	es, word ptr ds:[IMPORT_TABLE_SEG]	;@09AAB
	mov	word ptr es:[si+IMP_MODREF_INDEX], ax	;@09AAF
	mov	word ptr es:[si+IMP_MODULE_IMPNAME], bx	;@09AB3
@@7:	mov	ax, word ptr es:[si+IMP_ORDINAL]	;@09AB7
	or	ax, ax	;@09ABB
	jne	@@2	;@09ABD
	mov	ax, word ptr es:[si]	;@09ABF
	call	FIND_OR_ADD_NAME_COUNT	;@09AC2
	add	cx, ax	;@09AC5
	mov	es, word ptr ds:[IMPORT_NAMES_SEG]	;@09AC7
	mov	ax, word ptr es:[bx+IN_NAME_OFFSET]	;@09ACB
	mov	es, word ptr ds:[IMPORT_TABLE_SEG]	;@09ACF
	mov	word ptr es:[si+IMP_NAME_OFFSET], ax	;@09AD3
	jmp	@@2	;@09AD7
PATH_PREFIX	label	byte
	db	'PATH='	;@09ADA

; READ_STUB: the DOS stub program of a new executable into its buffer (pool 7FCh): the file
; named by STUB (searched for, then along PATH=, when it has no path), or else the built-in
; DEFAULT_STUB (Windows or OS/2 message by OUTPUT_PLATFORM). Sets STUB_IMAGE_SIZE,
; STUB_FILE_SIZE and NE_HEADER_OFFSET (the size rounded to 16). Fatal when the file cannot
; be opened or is over 64K.
READ_STUB:	push	bp	;@09ADF
	mov	bp, sp	;@09AE0
	sub	sp, 88h	;@09AE2
	mov	di, 7FCh	;@09AE6
	call	NEW_POOL	;@09AE9
	mov	bx, word ptr ds:[STUB_FILE_NAME]	;@09AEC
	cmp	bx, 0	;@09AF0
	jne	@@5	;@09AF3
	mov	cx, 40h	;@09AF5
	mov	ax, 44h	;@09AF8
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2	;@09AFB
	je	@@1	;@09B00
	mov	ax, 37h	;@09B02
@@1:	add	cx, ax	;@09B05
	add	cx, 0Fh	;@09B07
	and	cl, 0F0h	;@09B0A
	push	cx	;@09B0D
	mov	di, cx	;@09B0E
	push	di	;@09B10
	mov	di, 7FCh	;@09B11
	call	POOL_ALLOC	;@09B14
	jae	@@2	;@09B17
	call	TABLE_OVERFLOW	;@09B19
@@2:	xor	ax, ax	;@09B1C
	rep stosb	;@09B1E
	pop	cx	;@09B20
	push	cx	;@09B21
	push	cs	;@09B22
	pop	ds	;@09B23
	mov	si, offset DEFAULT_STUB	;@09B24
	mov	cx, 1Ah	;@09B27
	xor	di, di	;@09B2A
	rep movsb	;@09B2C
	mov	di, 3Eh	;@09B2E
	add	di, 0Fh	;@09B31
	and	di, -10h	;@09B34
	mov	ds, word ptr cs:DATA_SEGMENT	;@09B37
	mov	si, offset DEFAULT_STUB+1Ah	;@09B3C
	mov	cx, 44h	;@09B3F
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2	;@09B42
	je	@@3	;@09B47
	mov	si, offset DEFAULT_STUB+5Eh	;@09B49
	mov	cx, 37h	;@09B4C
@@3:	push	cs	;@09B4F
	pop	ds	;@09B50
	rep movsb	;@09B51
	mov	ds, word ptr cs:DATA_SEGMENT	;@09B53
	pop	ax	;@09B58
	jmp	@@11	;@09B59
@@4:	mov	ax, 28h	;@09B5C
	mov	dx, ds	;@09B5F
	jmp	short @@9	;@09B61
@@5:	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]	;@09B63
	mov	di, 28h	;@09B67
	push	di	;@09B6A
	xor	cx, cx	;@09B6B
	mov	cl, byte ptr es:[bx]	;@09B6D
	push	cx	;@09B70
	push	ds	;@09B71
	push	di	;@09B72
	push	es	;@09B73
	push	bx	;@09B74
	call	PSTRING_TO_ASCIZ	;@09B75
	pop	cx	;@09B78
	jcxz	@@7	;@09B79
	mov	bx, 28h	;@09B7B
@@6:	cmp	byte ptr [bx], 5Ch	;@09B7E
	je	@@4	;@09B81
	cmp	byte ptr [bx], 3Ah	;@09B83
	je	@@4	;@09B86
	inc	bx	;@09B88
	loop	@@6	;@09B89
	push	ds	;@09B8B
	mov	ax, 28h	;@09B8C
	push	ax	;@09B8F
	call	SEARCH_FILE	;@09B90
	jb	@@8	;@09B93
@@7:	mov	dx, ds	;@09B95
	mov	ax, 28h	;@09B97
	jmp	short @@9	;@09B9A
@@8:	mov	ax, 5	;@09B9C
	push	ax	;@09B9F
	push	cs	;@09BA0
	mov	ax, offset PATH_PREFIX	;@09BA1
	push	ax	;@09BA4
	mov	ax, 1A7h	;@09BA5
	mov	es, ax	;@09BA8
	mov	ax, word ptr es:[DGROUP_ENV_SEGMENT]	;@09BAA
	push	ax	;@09BAE
	xor	ax, ax	;@09BAF
	push	ax	;@09BB1
	call	FIND_ENV_STRING	;@09BB2
	push	dx	;@09BB5
	push	ax	;@09BB6
	mov	di, 28h	;@09BB7
	push	ds	;@09BBA
	push	di	;@09BBB
	push	ss	;@09BBC
	lea	ax, [bp+RS_PATH_BUFFER]	;@09BBD
	push	ax	;@09BC1
	mov	ax, 80h	;@09BC2
	push	ax	;@09BC5
	call	TRY_PATHS	;@09BC6
	jb	@@12	;@09BC9
@@9:	mov	word ptr [bp+RS_PATH_SEG], dx	;@09BCB
	mov	word ptr [bp+RS_PATH_OFF], ax	;@09BCE
	mov	ax, 3D00h	;@09BD1
	mov	ds, word ptr [bp+RS_PATH_SEG]	;@09BD4
	mov	dx, word ptr [bp+RS_PATH_OFF]	;@09BD7
	call	OPEN_FILE	;@09BDA
	mov	ds, word ptr cs:DATA_SEGMENT	;@09BDD
	mov	word ptr [bp+RS_HANDLE], ax	;@09BE2
	mov	bx, ax	;@09BE5
	xor	cx, cx	;@09BE7
	mov	dx, cx	;@09BE9
	mov	ax, 4202h	;@09BEB
	call	DOS_CALL	;@09BEE
	cmp	dx, 0	;@09BF1
	jne	@@13	;@09BF4
	mov	word ptr [bp+RS_SIZE], ax	;@09BF6
	mov	di, ax	;@09BF9
	push	di	;@09BFB
	mov	di, 7FCh	;@09BFC
	call	POOL_ALLOC	;@09BFF
	jae	@@10	;@09C02
	call	TABLE_OVERFLOW	;@09C04
@@10:	mov	bx, word ptr [bp+RS_HANDLE]	;@09C07
	xor	cx, cx	;@09C0A
	mov	dx, cx	;@09C0C
	mov	ax, 4200h	;@09C0E
	call	DOS_CALL	;@09C11
	mov	bx, word ptr [bp+RS_HANDLE]	;@09C14
	push	ds	;@09C17
	mov	ds, word ptr ds:[STUB_BUFFER_SEG]	;@09C18
	xor	dx, dx	;@09C1C
	mov	cx, word ptr [bp+RS_SIZE]	;@09C1E
	mov	ax, 3F00h	;@09C21
	call	DOS_CALL	;@09C24
	pop	ds	;@09C27
	call	@@14	;@09C28
	mov	ax, word ptr [bp+RS_SIZE]	;@09C2B
@@11:	mov	word ptr ds:[STUB_IMAGE_SIZE], ax	;@09C2E
	mov	word ptr ds:[STUB_FILE_SIZE], ax	;@09C31
	add	ax, 0Fh	;@09C34
	and	ax, 0FFF0h	;@09C37
	mov	word ptr ds:[NE_HEADER_OFFSET], ax	;@09C3A
	mov	sp, bp	;@09C3D
	pop	bp	;@09C3F
	ret	;@09C40
@@12:	mov	ax, 28h	;@09C41
	push	ds	;@09C44
	push	ax	;@09C45
	mov	ax, 4	;@09C46
	push	ax	;@09C49
	mov	ax, M_CANT_OPEN_FILE	;@09C4A
	push	ax	;@09C4D
	call	FATAL	;@09C4E
@@13:	call	@@14	;@09C51
	xor	ax, ax	;@09C54
	push	ax	;@09C56
	mov	ax, M_STUB_OVER_64K	;@09C57
	push	ax	;@09C5A
	call	FATAL	;@09C5B
@@14:	mov	bx, word ptr [bp+RS_HANDLE]	;@09C5E
	call	CLOSE_FILE	;@09C61
	ret	;@09C64

; WRITE_NE_STUB: (NE output) fix up the DOS stub's MZ header in its buffer (STUB_BUFFER_SEG): its
; relocation table at 40h (the entries, if any, moved there); NE_HEADER_OFFSET to 3Ch
; (MZ_NEW_HEADER, a doubleword); MZ_MIN_ALLOC 0 for a stub file named by STUB; then write the
; stub (STUB_IMAGE_SIZE bytes) at the start of the output image (formerly STUB_HEADER_ROOM).
WRITE_NE_STUB:	push	ds	;@09C65
	push	word ptr ds:[NE_HEADER_OFFSET]	;@09C66
	push	word ptr ds:[STUB_FILE_NAME]	;@09C6A
	mov	ds, word ptr ds:[STUB_BUFFER_SEG]	;@09C6E
	cmp	word ptr ds:[MZ_RELOC_COUNT], 0	;@09C72
	je	@@1	;@09C77
	cmp	word ptr ds:[MZ_RELOC_TABLE], 40h	;@09C79
	je	@@1	;@09C7E
	mov	cx, word ptr ds:[MZ_RELOC_COUNT]	;@09C80
	shl	cx, 1	;@09C84
	push	cx	;@09C86
	shl	cx, 1	;@09C87
	push	ds	;@09C89
	pop	es	;@09C8A
	mov	si, word ptr ds:[MZ_RELOC_TABLE]	;@09C8B
	add	si, cx	;@09C8F
	sub	si, 2	;@09C91
	mov	di, 40h	;@09C94
	add	di, cx	;@09C97
	sub	di, 2	;@09C99
	pop	cx	;@09C9C
	std	;@09C9D
	rep movsw	;@09C9E
	cld	;@09CA0
@@1:	pop	bx	;@09CA1
	pop	ax	;@09CA2
	mov	word ptr ds:[MZ_NEW_HEADER], ax	;@09CA3
	mov	word ptr ds:[MZ_NEW_HEADER+2], 0	;@09CA6
	mov	word ptr ds:[MZ_RELOC_TABLE], 40h	;@09CAC
	or	bx, bx	;@09CB2
	je	@@2	;@09CB4
	mov	word ptr ds:[MZ_MIN_ALLOC], 0	;@09CB6
@@2:	pop	ds	;@09CBC
	mov	cx, word ptr ds:[STUB_IMAGE_SIZE]	;@09CBD
	sub	ax, ax	;@09CC1
	cwd	;@09CC3
	xor	si, si	;@09CC4
	mov	bx, 800h	;@09CC6
	call	IMAGE_WRITE_FAR	;@09CC9
	ret	;@09CCC

; BUILD_NE_HEADER: (NE output) fill in the new executable header (NE_HEADER, 40h bytes) and lay
; out its tables: signature, linker version 5.10, flags, heap and stack sizes, the automatic
; data segment (warning when there is none, error when it, the heap and the stack pass 64K),
; initial SS, the "no stack" warning, the module-reference count, the nonresident names
; (BUILD_NONRESIDENT_NAMES), resident names (BUILD_RESIDENT_NAMES) and entry table
; (BUILD_ENTRY_TABLE), the offset of each table (no resources), the target OS and
; HEADER_PARAGRAPHS. Fatal over 254 segments; an empty last segment is not counted (formerly NE_CHECK_DATA).
BUILD_NE_HEADER:	mov	word ptr ds:[NE_HEADER], 454Eh	;@09CCD
	mov	byte ptr ds:[NE_LINKER_VERSION], 5	;@09CD3
	mov	byte ptr ds:[NE_LINKER_REVISION], 0Ah	;@09CD8
	mov	ax, word ptr ds:[NE_PROGRAM_FLAGS]	;@09CDD
	cmp	byte ptr ds:[PROTMODE_FLAG], 1	;@09CE0
	jne	@@1	;@09CE5
	or	ax, 8	;@09CE7
@@1:	mov	word ptr ds:[NE_FLAGS], ax	;@09CEA
	call	GET_HEAP_STACK_SIZE	;@09CED
	mov	word ptr ds:[NE_HEAP_SIZE], ax	;@09CF0
	cmp	byte ptr ds:[STACK_SEGMENT_FOUND], 1	;@09CF3
	je	@@2	;@09CF8
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@09CFA
	je	@@2	;@09CFF
	mov	word ptr ds:[NE_STACK_SIZE], bx	;@09D01
@@2:	xor	ax, ax	;@09D05
	test	word ptr ds:[NE_PROGRAM_FLAGS], 3	;@09D07
	je	@@6	;@09D0D
	mov	bx, word ptr ds:[DGROUP_ENTRY]	;@09D0F
	cmp	bx, -1	;@09D13
	jne	@@4	;@09D16
	xor	cx, cx	;@09D18
	push	cx	;@09D1A
	mov	ax, M_NO_AUTO_DATA	;@09D1B
	push	ax	;@09D1E
	call	WARNING	;@09D1F
	jmp	short @@7	;@09D22
@@3:	xor	cx, cx	;@09D24
	push	cx	;@09D26
	mov	ax, M_AUTO_DATA_OVER_64K	;@09D27
	push	ax	;@09D2A
	call	ERROR	;@09D2B
	jmp	short @@5	;@09D2E
@@4:	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@09D30
	mov	ax, word ptr es:[bx+GE_NUMBER]	;@09D34
	push	ax	;@09D38
	mov	ax, word ptr es:[bx+GE_SIZE]	;@09D39
	add	ax, word ptr ds:[NE_HEAP_SIZE]	;@09D3D
	jb	@@3	;@09D41
	add	ax, word ptr ds:[NE_STACK_SIZE]	;@09D43
	jae	@@5	;@09D47
	cmp	ax, 0	;@09D49
	jne	@@3	;@09D4C
@@5:	pop	ax	;@09D4E
@@6:	mov	word ptr ds:[NE_AUTODATA_SEGMENT], ax	;@09D4F
@@7:	cmp	word ptr ds:[INITIAL_SS], 0	;@09D52
	jne	@@8	;@09D57
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@09D59
	je	@@8	;@09D5E
	mov	ax, word ptr ds:[NE_AUTODATA_SEGMENT]	;@09D60
	mov	word ptr ds:[INITIAL_SS], ax	;@09D63
@@8:	cmp	byte ptr ds:[STACK_SEGMENT_FOUND], 1	;@09D66
	je	@@9	;@09D6B
	cmp	word ptr ds:[NE_STACK_SIZE], 0	;@09D6D
	jne	@@9	;@09D72
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@09D74
	je	@@9	;@09D79
	call	WARN_NO_STACK	;@09D7B
@@9:	mov	ax, word ptr ds:[MODREF_TABLE_SIZE]	;@09D7E
	shr	ax, 1	;@09D81
	mov	word ptr ds:[NE_MODREF_COUNT], ax	;@09D83
	call	BUILD_NONRESIDENT_NAMES	;@09D86
	mov	word ptr ds:[NE_NONRES_NAMES_SIZE], cx	;@09D89
	mov	ax, 40h	;@09D8D
	mov	word ptr ds:[NE_SEGMENT_TABLE_OFFSET], ax	;@09D90
	mov	cx, word ptr ds:[NE_SEGMENT_COUNT]	;@09D93
	cmp	cx, 0FEh	;@09D97
	jbe	@@10	;@09D9B
	jmp	@@13	;@09D9D
@@10:	mov	bx, word ptr ds:[GROUP_TABLE_END]	;@09DA0
	or	bx, bx	;@09DA4
	je	@@12	;@09DA6
	sub	bx, 14h	;@09DA8
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@09DAB
	mov	dx, word ptr ds:[FIRST_OVERLAY_SEGMENT]	;@09DAF
	cmp	dx, -1	;@09DB3
	je	@@11	;@09DB6
	mov	bx, dx	;@09DB8
	mov	cx, word ptr es:[bx+GE_NUMBER]	;@09DBA
@@11:	push	ax	;@09DBE
	mov	ax, word ptr es:[bx+GE_SIZE]	;@09DBF
	or	ax, word ptr es:[bx+GE_SIZE_HI]	;@09DC3
	pop	ax	;@09DC7
	jne	@@12	;@09DC8
	dec	cx	;@09DCA
	mov	word ptr ds:[NE_SEGMENT_COUNT], cx	;@09DCB
@@12:	shl	cx, 1	;@09DCF
	shl	cx, 1	;@09DD1
	shl	cx, 1	;@09DD3
	add	ax, cx	;@09DD5
	mov	word ptr ds:[NE_RESOURCE_TABLE_OFFSET], ax	;@09DD7
	mov	word ptr ds:[NE_RESIDENT_NAMES_OFFSET], ax	;@09DDA
	push	ax	;@09DDD
	call	BUILD_RESIDENT_NAMES	;@09DDE
	pop	ax	;@09DE1
	add	ax, cx	;@09DE2
	mov	word ptr ds:[NE_MODREF_TABLE_OFFSET], ax	;@09DE4
	add	ax, word ptr ds:[MODREF_TABLE_SIZE]	;@09DE7
	mov	word ptr ds:[NE_IMPORT_NAMES_OFFSET], ax	;@09DEB
	add	ax, word ptr ds:[NE_MODULE_REF_COUNT]	;@09DEE
	mov	word ptr ds:[NE_ENTRY_TABLE_OFFSET], ax	;@09DF2
	push	ax	;@09DF5
	call	BUILD_ENTRY_TABLE	;@09DF6
	mov	word ptr ds:[NE_ENTRY_TABLE_LENGTH], ax	;@09DF9
	pop	ax	;@09DFC
	add	ax, word ptr ds:[NE_ENTRY_TABLE_LENGTH]	;@09DFD
	push	ax	;@09E01
	push	cx	;@09E02
	add	ax, word ptr ds:[NE_HEADER_OFFSET]	;@09E03
	mov	word ptr ds:[NE_NONRES_NAMES_OFFSET], ax	;@09E07
	mov	word ptr ds:[NE_NONRES_NAMES_OFFSET+2], 0	;@09E0A
	mov	word ptr ds:[NE_RESOURCE_SEG_COUNT], 0	;@09E10
	call	GET_PROGRAM_KIND	;@09E16
	mov	byte ptr ds:[NE_TARGET_OS], al	;@09E19
	mov	ax, word ptr ds:[NE_NONRES_NAMES_OFFSET]	;@09E1C
	add	ax, word ptr ds:[NE_NONRES_NAMES_SIZE]	;@09E1F
	add	ax, 0Fh	;@09E23
	and	ax, 0FFF0h	;@09E26
	mov	bx, word ptr ds:[SEGMENT_ALIGN_MASK]	;@09E29
	add	ax, bx	;@09E2D
	and	bx, ax	;@09E2F
	xor	ax, bx	;@09E31
	mov	cl, 4	;@09E33
	shr	ax, cl	;@09E35
	mov	word ptr ds:[HEADER_PARAGRAPHS], ax	;@09E37
	pop	cx	;@09E3A
	pop	ax	;@09E3B
	ret	;@09E3C
@@13:	xor	ax, ax	;@09E3D
	push	ax	;@09E3F
	mov	ax, M_NE_SEGMENT_LIMIT	;@09E40
	push	ax	;@09E43
	call	FATAL	;@09E44

; WRITE_NE_HEADER: (NE output) warn "No program starting address defined" when there is none (not
; for a DLL), write the stub (WRITE_NE_STUB), set the file size (WRITE_DEBUG_HEADER) and put it
; in the stub's MZ header (EXE_LAST_PAGE_BYTES, EXE_PAGE_COUNT at file offset 2), then write the
; NE header (NE_HEADER, 40h bytes) at NE_HEADER_OFFSET (formerly WARN_NO_START).
WRITE_NE_HEADER:	mov	ax, word ptr ds:[START_IP]	;@09E47
	or	ax, word ptr ds:[START_CS]	;@09E4A
	jne	@@1	;@09E4E
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@09E50
	je	@@1	;@09E55
	xor	ax, ax	;@09E57
	push	ax	;@09E59
	mov	ax, M_NO_START_ADDRESS	;@09E5A
	push	ax	;@09E5D
	call	WARNING	;@09E5E
@@1:	call	WRITE_NE_STUB	;@09E61
	mov	ax, word ptr ds:[HEADER_PARAGRAPHS]	;@09E64
	call	WRITE_DEBUG_HEADER	;@09E67
	mov	ax, 2	;@09E6A
	cwd	;@09E6D
	mov	cx, 4	;@09E6E
	mov	si, 49Eh	;@09E71
	call	IMAGE_WRITE	;@09E74
	mov	cx, 40h	;@09E77
	mov	si, 69Fh	;@09E7A
	mov	ax, word ptr ds:[NE_HEADER_OFFSET]	;@09E7D
	xor	dx, dx	;@09E80
	call	IMAGE_WRITE	;@09E82
	ret	;@09E85

; BUILD_NE_SEGMENT_ENTRY: (NE output) build the NE segment-table entry (8 bytes at
; NE_SEG_FILE_SECTOR) of the frame at BX: its file place shifted by NE_ALIGNMENT_SHIFT, the
; length of its bytes in the image (place and length 0 when it starts past the image end), its
; size as the minimum allocation, and its flag word from GE_KIND, GE_RELOC_COUNT and GE_NE_FLAGS.
; Fatal "Segment alignment factor too small" when the place does not fit 16 bits, "Segment too
; large for segment table" when its bytes in the image pass 64K. Only caller
; WRITE_NE_SEGMENT_TABLE (formerly NE_ALIGNMENT).
BUILD_NE_SEGMENT_ENTRY:	push	bp	;@09E86
	mov	bp, sp	;@09E87
	sub	sp, 0Ah	;@09E89
	push	ax	;@09E8C
	push	bx	;@09E8D
	push	cx	;@09E8E
	push	dx	;@09E8F
	push	di	;@09E90
	mov	ax, 4000h	;@09E91
	mul	word ptr ds:[IMAGE_LAST_PAGE]	;@09E94
	add	ax, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@09E98
	adc	dx, 0	;@09E9C
	mov	word ptr [bp+NA_IMAGE_END_HIGH], dx	;@09E9F
	mov	word ptr [bp+NA_IMAGE_END_LOW], ax	;@09EA2
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@09EA5
	mov	ax, word ptr es:[bx+GE_SIZE]	;@09EA9
	mov	word ptr [bp+NA_FRAME_SIZE], ax	;@09EAD
	mov	di, bx	;@09EB0
	mov	ax, word ptr ds:[HEADER_PARAGRAPHS]	;@09EB2
	xor	dx, dx	;@09EB5
	add	ax, word ptr es:[di+GE_PARAGRAPH]	;@09EB7
	adc	dl, byte ptr es:[di+GE_PARAGRAPH_HI]	;@09EBB
	mov	cx, 4	;@09EBF
@@1:	shl	ax, 1	;@09EC2
	rcl	dx, 1	;@09EC4
	loop	@@1	;@09EC6
	mov	word ptr [bp+NA_FILE_POS_HIGH], dx	;@09EC8
	mov	word ptr [bp+NA_FILE_POS_LOW], ax	;@09ECB
	cmp	dx, word ptr [bp+NA_IMAGE_END_HIGH]	;@09ECE
	ja	@@7	;@09ED1
	jb	@@2	;@09ED3
	cmp	ax, word ptr [bp+NA_IMAGE_END_LOW]	;@09ED5
	jae	@@7	;@09ED8
@@2:	add	ax, word ptr [bp+NA_FRAME_SIZE]	;@09EDA
	adc	dx, 0	;@09EDD
	cmp	dx, word ptr [bp+NA_IMAGE_END_HIGH]	;@09EE0
	ja	@@8	;@09EE3
	jb	@@3	;@09EE5
	cmp	ax, word ptr [bp+NA_IMAGE_END_LOW]	;@09EE7
	ja	@@8	;@09EEA
@@3:	mov	ax, word ptr [bp+NA_FRAME_SIZE]	;@09EEC
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax	;@09EEF
	mov	word ptr ds:[NE_SEG_FILE_LENGTH], ax	;@09EF2
	jmp	short @@9	;@09EF5
@@4:	jbe	@@5	;@09EF7
	jmp	@@21	;@09EF9
@@5:	or	ax, ax	;@09EFC
	je	@@6	;@09EFE
	jmp	@@21	;@09F00
@@6:	mov	word ptr ds:[NE_SEG_FILE_LENGTH], 0	;@09F03
	mov	ax, word ptr [bp+NA_FRAME_SIZE]	;@09F09
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax	;@09F0C
	jmp	short @@9	;@09F0F
@@7:	mov	ax, 0	;@09F11
	mov	word ptr ds:[NE_SEG_FILE_SECTOR], ax	;@09F14
	mov	word ptr ds:[NE_SEG_FILE_LENGTH], ax	;@09F17
	mov	ax, word ptr [bp+NA_FRAME_SIZE]	;@09F1A
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax	;@09F1D
	jmp	short @@11	;@09F20
@@8:	mov	dx, word ptr [bp+NA_IMAGE_END_HIGH]	;@09F22
	mov	ax, word ptr [bp+NA_IMAGE_END_LOW]	;@09F25
	sub	ax, word ptr [bp+NA_FILE_POS_LOW]	;@09F28
	sbb	dx, word ptr [bp+NA_FILE_POS_HIGH]	;@09F2B
	cmp	dx, 1	;@09F2E
	jae	@@4	;@09F31
	mov	word ptr ds:[NE_SEG_FILE_LENGTH], ax	;@09F33
	mov	ax, word ptr [bp+NA_FRAME_SIZE]	;@09F36
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax	;@09F39
@@9:	mov	dx, word ptr [bp+NA_FILE_POS_HIGH]	;@09F3C
	mov	ax, word ptr [bp+NA_FILE_POS_LOW]	;@09F3F
	mov	cx, word ptr ds:[NE_ALIGNMENT_SHIFT]	;@09F42
@@10:	shr	dx, 1	;@09F46
	rcr	ax, 1	;@09F48
	loop	@@10	;@09F4A
	or	dx, dx	;@09F4C
	jne	@@20	;@09F4E
	mov	word ptr ds:[NE_SEG_FILE_SECTOR], ax	;@09F50
@@11:	mov	dx, 0C00h	;@09F53
	cmp	byte ptr es:[di+GE_KIND], 4	;@09F56
	jne	@@12	;@09F5B
	or	dx, 11h	;@09F5D
@@12:	cmp	byte ptr es:[di+GE_KIND], 0	;@09F60
	jg	@@13	;@09F65
	or	dx, 1	;@09F67
@@13:	cmp	word ptr es:[di+GE_RELOC_COUNT], 0	;@09F6A
	je	@@14	;@09F6F
	or	dx, 100h	;@09F71
@@14:	test	byte ptr es:[di+GE_NE_FLAGS], 1	;@09F75
	je	@@15	;@09F7A
	or	dx, 10h	;@09F7C
@@15:	test	byte ptr es:[di+GE_NE_FLAGS], 2	;@09F7F
	je	@@16	;@09F84
	or	dx, 20h	;@09F86
@@16:	test	byte ptr es:[di+GE_NE_FLAGS], 4	;@09F89
	je	@@17	;@09F8E
	or	dx, 40h	;@09F90
@@17:	test	byte ptr es:[di+GE_NE_FLAGS], 8	;@09F93
	je	@@18	;@09F98
	or	dx, 80h	;@09F9A
@@18:	test	byte ptr es:[di+GE_NE_FLAGS], 10h	;@09F9E
	je	@@19	;@09FA3
	or	dx, 1000h	;@09FA5
@@19:	mov	word ptr ds:[NE_SEG_FLAGS], dx	;@09FA9
	pop	di	;@09FAD
	pop	dx	;@09FAE
	pop	cx	;@09FAF
	pop	bx	;@09FB0
	pop	ax	;@09FB1
	mov	sp, bp	;@09FB2
	pop	bp	;@09FB4
	ret	;@09FB5
@@20:	xor	ax, ax	;@09FB6
	push	ax	;@09FB8
	mov	ax, M_ALIGNMENT_TOO_SMALL	;@09FB9
	push	ax	;@09FBC
	call	FATAL	;@09FBD
@@21:	xor	ax, ax	;@09FC0
	push	ax	;@09FC2
	mov	ax, M_SEGMENT_TABLE_SIZE	;@09FC3
	push	ax	;@09FC6
	call	FATAL	;@09FC7

; WRITE_NE_SEGMENT_TABLE: (NE output) the NE segment table, 8 bytes a segment, at the
; header's segment-table offset (6C1h, from the header's place 0B452h).
WRITE_NE_SEGMENT_TABLE:	mov	ax, word ptr ds:[NE_HEADER_OFFSET]	;@09FCA
	add	ax, word ptr ds:[NE_SEGMENT_TABLE_OFFSET]	;@09FCD
	xor	bx, bx	;@09FD1
@@1:	cmp	bx, word ptr ds:[GROUP_TABLE_END]	;@09FD3
	jae	@@3	;@09FD7
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@09FD9
	push	ax	;@09FDD
	mov	ax, word ptr es:[bx+GE_SIZE]	;@09FDE
	or	ax, word ptr es:[bx+GE_SIZE_HI]	;@09FE2
	pop	ax	;@09FE6
	je	@@2	;@09FE7
	call	BUILD_NE_SEGMENT_ENTRY	;@09FE9
	mov	cx, 8	;@09FEC
	mov	si, 6EBh	;@09FEF
	xor	dx, dx	;@09FF2
	call	IMAGE_WRITE	;@09FF4
@@2:	add	bx, 14h	;@09FF7
	jmp	@@1	;@09FFA
@@3:	ret	;@09FFC

; WRITE_NE_MODULE_REFS: the NE module-reference table (7C4h bytes from the pool at 7C6h), at
; its offset (6C5h).
WRITE_NE_MODULE_REFS:	mov	cx, word ptr ds:[MODREF_TABLE_SIZE]	;@09FFD
	jcxz	@@1	;@0A001
	push	ds	;@0A003
	push	si	;@0A004
	mov	ax, word ptr ds:[NE_HEADER_OFFSET]	;@0A005
	add	ax, word ptr ds:[NE_MODREF_TABLE_OFFSET]	;@0A008
	xor	dx, dx	;@0A00C
	xor	si, si	;@0A00E
	mov	bx, 7C8h	;@0A010
	call	IMAGE_WRITE_FAR	;@0A013
	pop	si	;@0A016
	pop	ds	;@0A017
@@1:	ret	;@0A018

; WRITE_NE_IMPORTED_NAMES: the NE imported-names table (the names in the table at 7CEh), at
; its offset (6C7h), after its first byte.
WRITE_NE_IMPORTED_NAMES:	xor	bx, bx	;@0A019
	mov	cx, word ptr ds:[NE_HEADER_OFFSET]	;@0A01B
	add	cx, word ptr ds:[NE_IMPORT_NAMES_OFFSET]	;@0A01F
	inc	cx	;@0A023
@@1:	cmp	bx, word ptr ds:[IMPORT_NAMES_END]	;@0A024
	jae	@@2	;@0A028
	mov	es, word ptr ds:[IMPORT_NAMES_SEG]	;@0A02A
	mov	si, word ptr es:[bx]	;@0A02E
	push	bx	;@0A031
	xchg	ax, cx	;@0A032
	xor	dx, dx	;@0A033
	mov	bx, si	;@0A035
	and	bx, 3	;@0A037
	shl	bx, 1	;@0A03A
	shl	bx, 1	;@0A03C
	shl	bx, 1	;@0A03E
	lea	bx, [bx+NAME_POOL_SEGMENTS]	;@0A040
	push	si	;@0A044
	and	si, 3	;@0A045
	shl	si, 1	;@0A048
	shl	si, 1	;@0A04A
	shl	si, 1	;@0A04C
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]	;@0A04E
	pop	si	;@0A052
	add	si, 2	;@0A053
	mov	cl, byte ptr es:[si]	;@0A056
	and	cx, 3Fh	;@0A059
	mov	byte ptr es:[si], cl	;@0A05C
	inc	cx	;@0A05F
	call	IMAGE_WRITE_FAR	;@0A060
	add	cx, ax	;@0A063
	pop	bx	;@0A065
	add	bx, 6	;@0A066
	jmp	@@1	;@0A069
@@2:	ret	;@0A06B

; WRITE_NE_RELOC_COUNTS: for each frame with relocations, write its relocation count
; (GE_RELOC_COUNT, a word) into the image just after its bytes, at (HEADER_PARAGRAPHS +
; GE_PARAGRAPH) * 16 + GE_SIZE, where its NE relocation records start (formerly WRITE_NE_SEGMENT_DATA).
WRITE_NE_RELOC_COUNTS:	push	bx	;@0A06C
	push	cx	;@0A06D
	push	dx	;@0A06E
	push	si	;@0A06F
	push	di	;@0A070
	sub	si, si	;@0A071
@@1:	cmp	si, word ptr ds:[GROUP_TABLE_END]	;@0A073
	jae	@@3	;@0A077
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0A079
	mov	ax, word ptr es:[si+GE_PARAGRAPH]	;@0A07D
	mov	dl, byte ptr es:[si+GE_PARAGRAPH_HI]	;@0A081
	mov	dh, 0	;@0A085
	add	ax, word ptr ds:[HEADER_PARAGRAPHS]	;@0A087
	adc	dl, dh	;@0A08B
	shl	ax, 1	;@0A08D
	rcl	dx, 1	;@0A08F
	shl	ax, 1	;@0A091
	rcl	dx, 1	;@0A093
	shl	ax, 1	;@0A095
	rcl	dx, 1	;@0A097
	shl	ax, 1	;@0A099
	rcl	dx, 1	;@0A09B
	add	ax, word ptr es:[si+GE_SIZE]	;@0A09D
	adc	dx, word ptr es:[si+GE_SIZE_HI]	;@0A0A1
	push	si	;@0A0A5
	mov	cx, 2	;@0A0A6
	cmp	word ptr es:[si+GE_RELOC_COUNT], 0	;@0A0A9
	je	@@2	;@0A0AE
	lea	si, [si+GE_RELOC_COUNT]	;@0A0B0
	mov	bx, 7A0h	;@0A0B3
	call	IMAGE_WRITE_FAR	;@0A0B6
@@2:	pop	si	;@0A0B9
	add	si, 14h	;@0A0BA
	jmp	@@1	;@0A0BD
@@3:	pop	di	;@0A0BF
	pop	si	;@0A0C0
	pop	dx	;@0A0C1
	pop	cx	;@0A0C2
	pop	bx	;@0A0C3
	ret	;@0A0C4

; WRITE_NE_TABLES: the tables of a new executable, in file order.
WRITE_NE_TABLES:	call	WRITE_NE_HEADER	;@0A0C5
	call	WRITE_NE_SEGMENT_TABLE	;@0A0C8
	call	WRITE_NE_RESIDENT_NAMES	;@0A0CB
	call	WRITE_NE_MODULE_REFS	;@0A0CE
	call	WRITE_NE_IMPORTED_NAMES	;@0A0D1
	call	WRITE_NE_ENTRY_TABLE	;@0A0D4
	call	WRITE_NE_NONRESIDENT_NAMES	;@0A0D7
	call	WRITE_NE_RELOC_COUNTS	;@0A0DA
	ret	;@0A0DD

; NE_COUNT_IMPORT_RELOCS: count one relocation (GE_RELOC_COUNT) in the frame of each fixup that
; refers to an imported symbol (the import-reference pools at 80Ch); a reference from a
; communal record (VIRDEF, IR_SEGMENT bit 0) is an error (M_VIRDEF_IMPORT). Then free the pools (formerly NE_VIRDEF_IMPORT).
NE_COUNT_IMPORT_RELOCS:	push	si	;@0A0DE
	push	di	;@0A0DF
	xor	si, si	;@0A0E0
	push	si	;@0A0E2
	mov	bx, 80Ch	;@0A0E3
	jmp	short @@4	;@0A0E6
@@1:	push	si	;@0A0E8
	xor	ax, ax	;@0A0E9
	push	ax	;@0A0EB
	mov	ax, M_VIRDEF_IMPORT	;@0A0EC
	push	ax	;@0A0EF
	call	ERROR	;@0A0F0
	pop	si	;@0A0F3
	jmp	short @@3	;@0A0F4
@@2:	push	bx	;@0A0F6
	push	si	;@0A0F7
	and	si, 3	;@0A0F8
	shl	si, 1	;@0A0FB
	shl	si, 1	;@0A0FD
	shl	si, 1	;@0A0FF
	mov	es, word ptr [si+IMPORT_REF_POOL_SEGS]	;@0A101
	pop	si	;@0A105
	mov	di, word ptr es:[si+IR_SYMBOL]	;@0A106
	mov	bx, word ptr es:[si]	;@0A10A
	push	di	;@0A10D
	and	di, 3	;@0A10E
	shl	di, 1	;@0A111
	shl	di, 1	;@0A113
	shl	di, 1	;@0A115
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@0A117
	pop	di	;@0A11B
	test	byte ptr es:[di+SY_FLAGS], 20h	;@0A11C
	je	@@3	;@0A121
	test	bx, 1	;@0A123
	jne	@@1	;@0A127
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0A129
	mov	bx, word ptr es:[bx]	;@0A12D
	cmp	bx, -1	;@0A130
	je	@@3	;@0A133
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0A135
	inc	word ptr es:[bx+GE_RELOC_COUNT]	;@0A139
@@3:	pop	bx	;@0A13D
	add	si, 4	;@0A13E
@@4:	cmp	si, word ptr [bx+PL_FREE]	;@0A141
	jb	@@2	;@0A144
	cmp	bx, 81Ch	;@0A146
	ja	@@5	;@0A14A
	add	bx, 8	;@0A14C
	pop	si	;@0A14F
	inc	si	;@0A150
	push	si	;@0A151
	jmp	@@4	;@0A152
@@5:	pop	si	;@0A154
	mov	di, 80Ch	;@0A155
	call	CLEAR_LIST_POOLS	;@0A158
	call	FREE_LIST_POOLS	;@0A15B
	pop	di	;@0A15E
	pop	si	;@0A15F
	ret	;@0A160
; DEFAULT_STUB: the DOS program a Windows executable gets when the .DEF file names none
; ("This program must be run under Microsoft Windows").
DEFAULT_STUB	label	byte
	db	4Dh, 5Ah, 0, 0, 0, 0, 0, 0, 4, 0, 0Fh, 0, 0FFh, 0FFh, 0, 0, 0B8h	;@0A161
	db	0, 0, 0, 0, 0, 0, 0, 40h, 0, 0BAh, 10h, 0, 0Eh, 1Fh, 0B4h, 9
	db	0CDh, 21h, 0B8h, 1, 4Ch, 0CDh, 21h, 90h, 90h
	db	'This program must be run under Microsoft Windows.', 0Dh, 0Ah
	db	24h, 0BAh, 10h, 0, 0Eh, 1Fh, 0B4h, 9, 0CDh, 21h, 0B8h, 1, 4Ch
	db	0CDh, 21h, 90h, 90h, 'This program must be run under OS/2.', 0Dh
	db	0Ah, 24h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0Ah, 0, 10h, 0
DEF_SECTIONS	dw	25, DEF_NAME	;@0A204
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
HEX_VALUE:	cmp	al, 30h	;@0A23C
	jb	@@4	;@0A23E
	cmp	al, 39h	;@0A240
	ja	@@1	;@0A242
	sub	al, 30h	;@0A244
	jmp	short @@3	;@0A246
@@1:	cmp	al, 41h	;@0A248
	jb	@@4	;@0A24A
	cmp	al, 46h	;@0A24C
	ja	@@2	;@0A24E
	sub	al, 37h	;@0A250
	jmp	short @@3	;@0A252
@@2:	cmp	al, 61h	;@0A254
	jb	@@4	;@0A256
	cmp	al, 66h	;@0A258
	ja	@@4	;@0A25A
	sub	al, 57h	;@0A25C
@@3:	xor	ah, ah	;@0A25E
	clc	;@0A260
	jmp	short @@5	;@0A261
@@4:	stc	;@0A263
@@5:	ret	;@0A264

; DEF_POOL: a far-heap pool (POOL_INIT) of CX bytes for the list at BX, with its first CX bytes
; counted as used (PL_FREE = PL_LIMIT = CX), so that offset 0 is never an entry (inferred).
DEF_POOL:	push	ds	;@0A265
	lea	ax, [bx+PL_SEG]	;@0A266
	push	ax	;@0A269
	mov	word ptr [bx+PL_FREE], cx	;@0A26A
	mov	word ptr [bx], cx	;@0A26D
	push	cx	;@0A26F
	call	far ptr POOL_INIT	;@0A270
	ret	;@0A275

; DEF_INIT: the pools for the .DEF file's names, exports, imports and segments.
DEF_INIT:	push	bx	;@0A276
	push	cx	;@0A277
	push	di	;@0A278
	push	es	;@0A279
	xor	ax, ax	;@0A27A
	mov	word ptr ds:[EXPORT_LIST_TAIL], ax	;@0A27C
	mov	bx, 0B460h	;@0A27F
	mov	cx, 2	;@0A282
	call	DEF_POOL	;@0A285
	mov	bx, 0B468h	;@0A288
	mov	cx, 2	;@0A28B
	call	DEF_POOL	;@0A28E
	cld	;@0A291
	push	ds	;@0A292
	pop	es	;@0A293
	call	DEF_BUFFER_RESET	;@0A294
	call	CLEAR_DEF_HASH	;@0A297
	mov	ax, 0	;@0A29A
	pop	es	;@0A29D
	pop	di	;@0A29E
	pop	cx	;@0A29F
	pop	bx	;@0A2A0
	ret	;@0A2A1

; OUTPUT_FILE_NAME: the output file's name, as a .DEF name entry: the description when a .DEF
; file gives none.
OUTPUT_FILE_NAME:	push	bx	;@0A2A2
	push	si	;@0A2A3
	push	di	;@0A2A4
	push	ds	;@0A2A5
	mov	di, word ptr ds:[OUTPUT_NAME_LIST]	;@0A2A6
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0A2AA
	mov	es, word ptr es:[bx]	;@0A2AE
	add	di, 2	;@0A2B1
	xor	ax, ax	;@0A2B4
	mov	cx, 0FFFFh	;@0A2B6
	cld	;@0A2B9
	repne scasb	;@0A2BA
	neg	cx	;@0A2BC
	sub	cx, 2	;@0A2BE
	sub	di, 2	;@0A2C1
@@1:	cmp	byte ptr es:[di], 5Ch	;@0A2C4
	je	@@2	;@0A2C8
	cmp	byte ptr es:[di], 3Ah	;@0A2CA
	je	@@2	;@0A2CE
	dec	di	;@0A2D0
	loop	@@1	;@0A2D1
@@2:	inc	di	;@0A2D3
	mov	si, di	;@0A2D4
	push	es	;@0A2D6
	pop	ds	;@0A2D7
	mov	es, word ptr cs:DATA_SEGMENT	;@0A2D8
	mov	di, 5C7Bh	;@0A2DD
@@3:	lodsb	;@0A2E0
	or	al, al	;@0A2E1
	je	@@4	;@0A2E3
	stosb	;@0A2E5
	jmp	@@3	;@0A2E6
@@4:	pop	ds	;@0A2E8
	mov	ax, di	;@0A2E9
	mov	bx, 5C7Bh	;@0A2EB
	sub	ax, bx	;@0A2EE
	dec	bx	;@0A2F0
	mov	byte ptr [bx], al	;@0A2F1
	call	DEF_FIND_OR_ADD_NAME	;@0A2F3
	mov	word ptr ds:[FILE_MODULE_NAME], bx	;@0A2F6
	mov	ax, bx	;@0A2FA
	pop	di	;@0A2FC
	pop	si	;@0A2FD
	pop	bx	;@0A2FE
	ret	;@0A2FF

; DEFAULT_MODULE_NAME: the module name when the .DEF file gives none: the file name (76A8h, or
; OUTPUT_FILE_NAME) without its extension, in the buffer at 3E7Bh.
DEFAULT_MODULE_NAME:	push	bx	;@0A300
	push	cx	;@0A301
	push	si	;@0A302
	push	di	;@0A303
	mov	si, word ptr ds:[FILE_MODULE_NAME]	;@0A304
	or	si, si	;@0A308
	jne	@@1	;@0A30A
	call	OUTPUT_FILE_NAME	;@0A30C
	mov	si, ax	;@0A30F
@@1:	push	ds	;@0A311
	push	ds	;@0A312
	pop	es	;@0A313
	mov	di, 5C7Bh	;@0A314
	mov	ds, word ptr ds:[DEF_NAME_POOL_SEG]	;@0A317
	xor	ax, ax	;@0A31B
	lodsb	;@0A31D
	mov	cx, ax	;@0A31E
	jcxz	@@3	;@0A320
@@2:	lodsb	;@0A322
	cmp	al, 2Eh	;@0A323
	je	@@3	;@0A325
	stosb	;@0A327
	loop	@@2	;@0A328
@@3:	pop	ds	;@0A32A
	mov	ax, di	;@0A32B
	mov	bx, 5C7Bh	;@0A32D
	sub	ax, bx	;@0A330
	dec	bx	;@0A332
	mov	byte ptr [bx], al	;@0A333
	call	DEF_FIND_OR_ADD_NAME	;@0A335
	mov	ax, bx	;@0A338
	pop	di	;@0A33A
	pop	si	;@0A33B
	pop	cx	;@0A33C
	pop	bx	;@0A33D
	ret	;@0A33E

; DEF_FILL_DEFAULTS: after the .DEF file, fill in what it left out: the description (769Ch),
; the module name (768Ch), and the program's kind.
DEF_FILL_DEFAULTS:	cmp	word ptr ds:[DESCRIPTION_ENTRY], 0	;@0A33F
	jne	@@1	;@0A344
	call	OUTPUT_FILE_NAME	;@0A346
	mov	word ptr ds:[DESCRIPTION_ENTRY], ax	;@0A349
@@1:	cmp	word ptr ds:[DEF_NAME_ENTRY], 0	;@0A34C
	jne	@@2	;@0A351
	call	DEFAULT_MODULE_NAME	;@0A353
	mov	word ptr ds:[DEF_NAME_ENTRY], ax	;@0A356
@@2:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0A359
	je	@@4	;@0A35E
	mov	al, 2	;@0A360
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2	;@0A362
	je	@@3	;@0A367
	mov	al, 1	;@0A369
@@3:	mov	byte ptr ds:[DEF_APP_TYPE], al	;@0A36B
	jmp	short @@6	;@0A36E
@@4:	cmp	byte ptr ds:[DEF_APP_TYPE], 2	;@0A370
	je	@@5	;@0A375
	mov	byte ptr ds:[OUTPUT_PLATFORM], 3	;@0A377
	jmp	short @@6	;@0A37C
@@5:	mov	byte ptr ds:[OUTPUT_PLATFORM], 2	;@0A37E
@@6:	cmp	byte ptr ds:[DEF_MODULE_KIND], 0	;@0A383
	jne	@@8	;@0A388
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0A38A
	je	@@7	;@0A38F
	mov	byte ptr ds:[DEF_MODULE_KIND], 1	;@0A391
	jmp	short @@8	;@0A396
@@7:	and	word ptr ds:[NE_PROGRAM_FLAGS], -3	;@0A398
	or	word ptr ds:[NE_PROGRAM_FLAGS], 8000h	;@0A39D
	or	word ptr ds:[DATA_ATTRIBUTES], 2	;@0A3A3
@@8:	ret	;@0A3A8

; DEF_TOKEN: the next token of the .DEF file (DEF_LEXER). A word is looked up as a keyword
; (FIND_DEF_KEYWORD: AL = 6 + its index, BX = its entry + 2); a word that is not one, or a
; quoted string, is entered in the .DEF names (DEF_FIND_OR_ADD_NAME), BX = its name entry. Line ends
; (token 1) are returned.
DEF_TOKEN:	push	es	;@0A3A9
	push	di	;@0A3AA
	push	ds	;@0A3AB
	pop	es	;@0A3AC
	call	DEF_LEXER	;@0A3AD
	cmp	al, 3	;@0A3B0
	je	@@1	;@0A3B2
	cmp	al, 2	;@0A3B4
	jne	@@2	;@0A3B6
	call	FIND_DEF_KEYWORD	;@0A3B8
	jae	@@2	;@0A3BB
@@1:	push	ax	;@0A3BD
	call	DEF_FIND_OR_ADD_NAME	;@0A3BE
	pop	ax	;@0A3C1
@@2:	pop	di	;@0A3C2
	pop	es	;@0A3C3
	ret	;@0A3C4

; COPY_COUNTED_3EFA: copy the counted string at SI to the buffer at 5CFAh in upper case; SI
; then points to the copy (just past the count byte when the string is empty). For
; FIND_DEF_KEYWORD.
COPY_COUNTED_3EFA:	push	ax	;@0A3C5
	push	cx	;@0A3C6
	push	di	;@0A3C7
	push	es	;@0A3C8
	xor	ax, ax	;@0A3C9
	lodsb	;@0A3CB
	mov	cx, ax	;@0A3CC
	jcxz	@@3	;@0A3CE
	push	ds	;@0A3D0
	pop	es	;@0A3D1
	mov	di, 5CFAh	;@0A3D2
	stosb	;@0A3D5
@@1:	lodsb	;@0A3D6
	cmp	al, 61h	;@0A3D7
	jb	@@2	;@0A3D9
	cmp	al, 7Ah	;@0A3DB
	ja	@@2	;@0A3DD
	sub	al, 20h	;@0A3DF
@@2:	stosb	;@0A3E1
	loop	@@1	;@0A3E2
	mov	si, 5CFAh	;@0A3E4
@@3:	pop	es	;@0A3E7
	pop	di	;@0A3E8
	pop	cx	;@0A3E9
	pop	ax	;@0A3EA
	ret	;@0A3EB

; READ_DEF_FILE: read the .DEF file section by section; a syntax error comes back here
; (the stack saved in [76B1h]).
READ_DEF_FILE:	push	bp	;@0A3EC
	mov	bp, sp	;@0A3ED
	sub	sp, 0Ah	;@0A3EF
	push	ds	;@0A3F2
	push	si	;@0A3F3
	push	di	;@0A3F4
	mov	word ptr [bp+RDF_EXPORT_COUNT], 0	;@0A3F5
	mov	word ptr [bp+RDF_ORDINAL_COUNT], 0	;@0A3FA
	mov	byte ptr [bp+RDF_EXETYPE], 0	;@0A3FF
	mov	word ptr ds:[DEF_ERROR_SP], sp	;@0A403
	mov	word ptr ds:[DEF_FILE_HANDLE], bx	;@0A407
	xor	ax, ax	;@0A40B
	mov	word ptr ds:[DEF_SEGMENT_LIST_TAIL], ax	;@0A40D
	mov	word ptr ds:[IMPORT_LIST_TAIL], ax	;@0A410
; DEF_NEXT_SECTION: read the next token and dispatch it.
DEF_NEXT_SECTION:	call	DEF_TOKEN	;@0A413

; DEF_DISPATCH: the token in AL starts a statement: end of file, an empty line, or a keyword
; looked up in DEF_SECTIONS.
DEF_DISPATCH:	push	ds	;@0A416
	pop	es	;@0A417
	cmp	al, 0	;@0A418
	je	DEF_END_OF_FILE	;@0A41A
	cmp	al, 1	;@0A41C
	je	DEF_NEXT_SECTION	;@0A41E
	cmp	al, 6	;@0A420
	jb	DEF_SYNTAX_ERROR	;@0A422
	push	es	;@0A424
	push	cs	;@0A425
	pop	es	;@0A426
	mov	di, offset DEF_SECTIONS	;@0A427
	mov	cx, 0Eh	;@0A42A
@@1:	scasw	;@0A42D
	je	@@2	;@0A42E
	inc	di	;@0A430
	inc	di	;@0A431
	loop	@@1	;@0A432
	pop	es	;@0A434
	jmp	short DEF_SYNTAX_ERROR	;@0A435
@@2:	pop	es	;@0A437
	jmp	word ptr cs:[di]	;@0A438

; DEF_SYNTAX_ERROR: leave the .DEF reader (DEF_ERROR_EXIT) with message 13 (M_DEF_SYNTAX,
; "Syntax error"), which READ_DEF_OR_DEFAULTS makes fatal.
DEF_SYNTAX_ERROR:	mov	ax, 0Dh	;@0A43B

; DEF_ERROR_EXIT, DEF_RETURN: leave the .DEF reader (stack from DEF_ERROR_SP) with the error in
; AX and the line number in CX (DEF_LINE_NUMBER), or with none.
DEF_ERROR_EXIT:	mov	cx, word ptr ds:[DEF_LINE_NUMBER]	;@0A43E
	mov	sp, word ptr ds:[DEF_ERROR_SP]	;@0A442
	jmp	short DEF_RETURN	;@0A446
; DEF_END_OF_FILE: end of the .DEF file: DEF_MODULE_KIND minus 1 (now 0 library or none, 1
; application), the export counts, the program flags (NE_PROGRAM_FLAGS) from DATA or by default
; from the module kind, and the application type (EXETYPE, 1 by default).
DEF_END_OF_FILE:	mov	bx, 0B48Ah	;@0A448
	cmp	byte ptr [bx], 0	;@0A44B
	je	@@1	;@0A44E
	dec	byte ptr [bx]	;@0A450
@@1:	mov	ax, word ptr [bp+RDF_EXPORT_COUNT]	;@0A452
	mov	word ptr ds:[EXPORT_COUNT], ax	;@0A455
	sub	ax, word ptr [bp+RDF_ORDINAL_COUNT]	;@0A458
	mov	word ptr ds:[UNNUMBERED_EXPORT_COUNT], ax	;@0A45B
	xor	ax, ax	;@0A45E
	test	word ptr ds:[DATA_ATTRIBUTES_GIVEN], 10h	;@0A460
	jne	@@3	;@0A466
	mov	si, 2	;@0A468
	cmp	byte ptr ds:[DEF_MODULE_KIND], 1	;@0A46B
	je	@@2	;@0A470
	mov	si, 1	;@0A472
@@2:	or	ax, si	;@0A475
@@3:	test	word ptr ds:[DATA_ATTRIBUTES], 20h	;@0A477
	je	@@4	;@0A47D
	or	ax, 2	;@0A47F
	jmp	short @@5	;@0A482
@@4:	test	word ptr ds:[DATA_ATTRIBUTES], 10h	;@0A484
	je	@@5	;@0A48A
	or	ax, 1	;@0A48C
@@5:	mov	word ptr ds:[NE_PROGRAM_FLAGS], ax	;@0A48F
	mov	al, byte ptr [bp+RDF_EXETYPE]	;@0A492
	cmp	al, 0	;@0A495
	jne	@@6	;@0A497
	mov	al, 1	;@0A499
@@6:	mov	byte ptr ds:[DEF_APP_TYPE], al	;@0A49B
	xor	ax, ax	;@0A49E
; DEF_RETURN: leave the .DEF reader (AX the error, 0 for none).
DEF_RETURN:	pop	di	;@0A4A0
	pop	si	;@0A4A1
	pop	ds	;@0A4A2
	mov	sp, bp	;@0A4A3
	pop	bp	;@0A4A5
	ret	;@0A4A6

; DEF_READ: the next 800h bytes of the .DEF file into its buffer at 367Ah.
DEF_READ:	mov	dx, 547Ah	;@0A4A7
	mov	cx, 800h	;@0A4AA
	mov	bx, word ptr ds:[DEF_FILE_HANDLE]	;@0A4AD
	mov	ah, 3Fh	;@0A4B1
	call	DOS_CALL	;@0A4B3
	cmp	ax, 0FFFFh	;@0A4B6
	je	@@2	;@0A4B9
	mov	si, 547Ah	;@0A4BB
	or	ax, ax	;@0A4BE
	jne	@@1	;@0A4C0
	mov	ax, 1	;@0A4C2
	mov	byte ptr [si], 1Ah	;@0A4C5
@@1:	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A4C8
	add	ax, si	;@0A4CC
	mov	word ptr ds:[DEF_BUFFER_END], ax	;@0A4CE
	ret	;@0A4D1
@@2:	mov	ax, 0Eh	;@0A4D2
	jmp	DEF_ERROR_EXIT	;@0A4D5
DEF_CLASS_HANDLERS	dw	DEF_CLASS_BAD, DEF_CLASS_SPACE, DEF_CLASS_EOF, DEF_CLASS_NEWLINE, DEF_CLASS_NUMBER, DEF_CLASS_WORD, DEF_CLASS_PUNCT, DEF_CLASS_QUOTED, DEF_CLASS_COMMENT	;@0A4D8
DEF_CHAR_CLASSES	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 6, 0, 0, 0, 0, 0, 0, 0	;@0A4EA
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
DEF_LEXER:	mov	si, word ptr ds:[DEF_BUFFER_POS]	;@0A56A
; DEF_LEXER_NEXT: the next character, refilling the buffer when it is used up.
DEF_LEXER_NEXT:	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A56E
	jb	@@1	;@0A572
	call	DEF_READ	;@0A574
@@1:	lodsb	;@0A577
	xor	ah, ah	;@0A578
	mov	bx, ax	;@0A57A
	jns	@@2	;@0A57C
	jmp	DEF_SYNTAX_ERROR	;@0A57E
@@2:	mov	bl, byte ptr cs:DEF_CHAR_CLASSES[bx]	;@0A581
	xor	bh, bh	;@0A586
	jmp	word ptr cs:DEF_CLASS_HANDLERS[bx]	;@0A588

; DEF_CLASS_BAD .. DEF_CLASS_QUOTED: the lexer's handlers by character class (DEF_CLASS_HANDLERS):
; a bad character, end of file (token 0), a line end (token 1, counted in [76B3h]), white
; space, punctuation (token 5), a comment to the end of the line, a number, a word, a
; quoted string.
DEF_CLASS_BAD:	jmp	DEF_SYNTAX_ERROR	;@0A58D
; DEF_CLASS_EOF: end of file: token 0.
DEF_CLASS_EOF:	mov	ax, 0	;@0A590
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A593
	ret	;@0A597
; DEF_CLASS_NEWLINE: end of line: token 1 (counts the line).
DEF_CLASS_NEWLINE:	inc	word ptr ds:[DEF_LINE_NUMBER]	;@0A598
	mov	ax, 1	;@0A59C
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A59F
	ret	;@0A5A3
; DEF_CLASS_SPACE: white space, skipped.
DEF_CLASS_SPACE:	jmp	DEF_LEXER_NEXT	;@0A5A4
; DEF_CLASS_PUNCT: a punctuation character: token 5 with the character in AH ('@' followed by a word character starts a word, otherwise it is the '@' token, the ordinal mark).
DEF_CLASS_PUNCT:	cmp	al, 40h	;@0A5A6
	je	@@2	;@0A5A8
@@1:	mov	ah, al	;@0A5AA
	mov	al, 5	;@0A5AC
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A5AE
	ret	;@0A5B2
@@2:	push	ax	;@0A5B3
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A5B4
	jb	@@3	;@0A5B8
	call	DEF_READ	;@0A5BA
@@3:	lodsb	;@0A5BD
	xor	ah, ah	;@0A5BE
	mov	di, ax	;@0A5C0
	dec	si	;@0A5C2
	pop	ax	;@0A5C3
	cmp	byte ptr cs:DEF_CHAR_CLASSES[di], 0Ah	;@0A5C4
	jne	@@1	;@0A5CA
	jmp	DEF_CLASS_WORD	;@0A5CC
; DEF_CLASS_COMMENT: ';' to the end of the line, skipped.
DEF_CLASS_COMMENT:	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A5CF
	jb	@@1	;@0A5D3
	call	DEF_READ	;@0A5D5
@@1:	lodsb	;@0A5D8
	cmp	al, 0Ah	;@0A5D9
	je	DEF_CLASS_NEWLINE	;@0A5DB
	cmp	al, 1Ah	;@0A5DD
	je	DEF_CLASS_NEWLINE	;@0A5DF
	jmp	DEF_CLASS_COMMENT	;@0A5E1
; DEF_CLASS_NUMBER: a number (decimal, or hex after 0x): token 4, value in BX; over 16 bits is a
; syntax error. After a leading 0 the next digit is counted twice ("012" is 112), as the
; original does.
DEF_CLASS_NUMBER:	xor	bx, bx	;@0A5E3
	cmp	al, 30h	;@0A5E5
	jne	@@2	;@0A5E7
	push	bx	;@0A5E9
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A5EA
	jb	@@1	;@0A5EE
	call	DEF_READ	;@0A5F0
@@1:	lodsb	;@0A5F3
	pop	bx	;@0A5F4
	cmp	al, 78h	;@0A5F5
	je	@@7	;@0A5F7
	cmp	al, 58h	;@0A5F9
	je	@@7	;@0A5FB
	xor	ah, ah	;@0A5FD
	mov	di, ax	;@0A5FF
	cmp	byte ptr cs:DEF_CHAR_CLASSES[di], 8	;@0A601
	jne	@@5	;@0A607
	dec	si	;@0A609
@@2:	xor	bx, bx	;@0A60A
@@3:	and	ax, 0Fh	;@0A60C
	xchg	ax, bx	;@0A60F
	mul	word ptr cs:DEFAULT_STUB+159	;@0A610
	jb	@@6	;@0A615
	add	bx, ax	;@0A617
	jb	@@6	;@0A619
	push	bx	;@0A61B
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A61C
	jb	@@4	;@0A620
	call	DEF_READ	;@0A622
@@4:	lodsb	;@0A625
	pop	bx	;@0A626
	xor	ah, ah	;@0A627
	mov	di, ax	;@0A629
	cmp	byte ptr cs:DEF_CHAR_CLASSES[di], 8	;@0A62B
	je	@@3	;@0A631
@@5:	dec	si	;@0A633
	mov	al, 4	;@0A634
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A636
	ret	;@0A63A
@@6:	jmp	DEF_SYNTAX_ERROR	;@0A63B
@@7:	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A63E
	jb	@@8	;@0A642
	call	DEF_READ	;@0A644
@@8:	lodsb	;@0A647
	call	HEX_VALUE	;@0A648
	jb	GOTO_DEF_SYNTAX_ERROR	;@0A64B
	xor	bx, bx	;@0A64D
@@9:	xchg	ax, bx	;@0A64F
	mul	word ptr cs:DEFAULT_STUB+161	;@0A650
	jb	GOTO_DEF_SYNTAX_ERROR	;@0A655
	add	bx, ax	;@0A657
	jb	GOTO_DEF_SYNTAX_ERROR	;@0A659
	push	bx	;@0A65B
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A65C
	jb	@@10	;@0A660
	call	DEF_READ	;@0A662
@@10:	lodsb	;@0A665
	pop	bx	;@0A666
	call	HEX_VALUE	;@0A667
	jae	@@9	;@0A66A
	dec	si	;@0A66C
	mov	al, 4	;@0A66D
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A66F
	ret	;@0A673

; GOTO_DEF_SYNTAX_ERROR: DEF_SYNTAX_ERROR, for a jump from further away.
GOTO_DEF_SYNTAX_ERROR:	jmp	DEF_SYNTAX_ERROR	;@0A674
; DEF_CLASS_WORD: a word, gathered at 3E7Bh: token 2.
DEF_CLASS_WORD:	mov	di, 5C7Bh	;@0A677
@@1:	cmp	di, 5CFAh	;@0A67A
	jae	GOTO_DEF_SYNTAX_ERROR	;@0A67E
	stosb	;@0A680
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A681
	jb	@@2	;@0A685
	call	DEF_READ	;@0A687
@@2:	lodsb	;@0A68A
	xor	ah, ah	;@0A68B
	mov	bx, ax	;@0A68D
	cmp	byte ptr cs:DEF_CHAR_CLASSES[bx], 0Ah	;@0A68F
	je	@@1	;@0A695
	cmp	byte ptr cs:DEF_CHAR_CLASSES[bx], 8	;@0A697
	je	@@1	;@0A69D
	cmp	al, 40h	;@0A69F
	je	@@1	;@0A6A1
	mov	bx, 5C7Ah	;@0A6A3
	sub	di, bx	;@0A6A6
	dec	di	;@0A6A8
	mov	ax, di	;@0A6A9
	mov	byte ptr [bx], al	;@0A6AB
	dec	si	;@0A6AD
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A6AE
	mov	al, 2	;@0A6B2
	ret	;@0A6B4
; DEF_CLASS_QUOTED: a quoted string, gathered at 3E7Bh: token 3.
DEF_CLASS_QUOTED:	mov	di, 5C7Bh	;@0A6B5
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A6B8
	jb	@@1	;@0A6BC
	call	DEF_READ	;@0A6BE
@@1:	lodsb	;@0A6C1
	jmp	short @@4	;@0A6C2
@@2:	cmp	di, 5CFAh	;@0A6C4
	jae	@@5	;@0A6C8
	stosb	;@0A6CA
	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A6CB
	jb	@@3	;@0A6CF
	call	DEF_READ	;@0A6D1
@@3:	lodsb	;@0A6D4
@@4:	cmp	al, 27h	;@0A6D5
	je	@@6	;@0A6D7
	cmp	al, 22h	;@0A6D9
	je	@@6	;@0A6DB
	xor	ah, ah	;@0A6DD
	mov	bx, ax	;@0A6DF
	cmp	byte ptr cs:DEF_CHAR_CLASSES[bx], 4	;@0A6E1
	je	@@5	;@0A6E7
	cmp	byte ptr cs:DEF_CHAR_CLASSES[bx], 6	;@0A6E9
	jne	@@2	;@0A6EF
@@5:	jmp	DEF_SYNTAX_ERROR	;@0A6F1
@@6:	inc	si	;@0A6F4
	mov	bx, 5C7Ah	;@0A6F5
	sub	di, bx	;@0A6F8
	dec	di	;@0A6FA
	mov	ax, di	;@0A6FB
	mov	byte ptr [bx], al	;@0A6FD
	dec	si	;@0A6FF
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A700
	mov	al, 3	;@0A704
	ret	;@0A706
DEF_KEYWORDS	label	byte
	dw	offset DEF_KEYWORD_NAMES	;@0A707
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
	db	5, 'CLASS', 4, 'CODE', 4, 'DATA', 0Bh, 'DESCRIPTION'	;@0A82F
	db	0Bh, 'DISCARDABLE', 4, 'DOS4', 0Bh, 'EXECUTEONLY', 0Bh, 'EXECUTEREAD'
	db	7, 'EXETYPE', 7, 'EXPORTS', 5, 'FIXED', 8, 'HEAPSIZE', 7, 'IMPORTS'
	db	4, 'IOPL', 7, 'LIBRARY', 0Ah, 'LOADONCALL', 7, 'MOVABLE', 8, 'MOVEABLE'
	db	8, 'MULTIPLE', 4, 'NAME', 6, 'NODATA', 0Eh, 'NONDISCARDABLE', 4
	db	'NONE', 9, 'NONSHARED', 3, 'OS2', 7, 'PRELOAD', 8, 'PROTMODE'
	db	8, 'READONLY', 9, 'READWRITE', 8, 'REALMODE', 0Ch, 'RESIDENTNAME'
	db	8, 'SEGMENTS', 6, 'SHARED', 6, 'SINGLE', 9, 'STACKSIZE', 4, 'STUB'
	db	7, 'WINDOWS'

; FIND_DEF_KEYWORD: look the counted word at BX up in the .DEF keyword table (25h entries of
; 8 bytes at 0A707h), ignoring case. Found: carry clear, AX = 6 + its index (the token),
; BX = the entry + 2 (KW_* fields). Not found: carry set, AX and BX unchanged.
FIND_DEF_KEYWORD:	push	ax	;@0A963
	mov	dx, bx	;@0A964
	mov	al, byte ptr [bx]	;@0A966
	xor	ah, ah	;@0A968
	push	cs	;@0A96A
	pop	es	;@0A96B
	mov	bx, offset DEF_KEYWORDS	;@0A96C
	mov	cx, 25h	;@0A96F
@@1:	mov	di, word ptr es:[bx]	;@0A972
	cmp	al, byte ptr es:[di]	;@0A975
	je	@@4	;@0A978
@@2:	add	bx, 8	;@0A97A
	loop	@@1	;@0A97D
	mov	bx, dx	;@0A97F
	pop	ax	;@0A981
	push	ds	;@0A982
	pop	es	;@0A983
	stc	;@0A984
	ret	;@0A985
@@3:	mov	si, dx	;@0A986
	call	COPY_COUNTED_3EFA	;@0A988
	inc	si	;@0A98B
	pop	di	;@0A98C
	push	cx	;@0A98D
	mov	cx, ax	;@0A98E
	repe cmpsb	;@0A990
	pop	cx	;@0A992
	jne	@@2	;@0A993
	jmp	short @@5	;@0A995
@@4:	inc	di	;@0A997
	push	di	;@0A998
	push	cx	;@0A999
	mov	si, dx	;@0A99A
	inc	si	;@0A99C
	mov	cx, ax	;@0A99D
	repe cmpsb	;@0A99F
	pop	cx	;@0A9A1
	jne	@@3	;@0A9A2
	add	sp, 2	;@0A9A4
@@5:	add	sp, 2	;@0A9A7
	lea	ax, [bx+2]	;@0A9AA
	sub	bx, offset DEF_KEYWORDS	;@0A9AD
	shr	bx, 1	;@0A9B1
	shr	bx, 1	;@0A9B3
	shr	bx, 1	;@0A9B5
	add	bx, 6	;@0A9B7
	xchg	ax, bx	;@0A9BA
	push	ds	;@0A9BB
	pop	es	;@0A9BC
	clc	;@0A9BD
	ret	;@0A9BE

; CLEAR_DEF_HASH: clear the .DEF reader's hash table (100h words at 347Ah).
CLEAR_DEF_HASH:	mov	di, 527Ah	;@0A9BF
	mov	cx, 100h	;@0A9C2
	xor	ax, ax	;@0A9C5
	rep stosw	;@0A9C7
	ret	;@0A9C9

; DEF_BUFFER_RESET: empty the .DEF file's buffer (7686h, 7688h at BX) and start at line 1
; (76B3h).
DEF_BUFFER_RESET:	mov	word ptr ds:[DEF_BUFFER_POS], bx	;@0A9CA
	mov	word ptr ds:[DEF_BUFFER_END], bx	;@0A9CE
	mov	word ptr ds:[DEF_LINE_NUMBER], 1	;@0A9D2
	ret	;@0A9D8

; DEF_ADD_NAME: a copy of the name at BX (CX bytes) in the .DEF names' pool (7668h), with a
; zero link word in front; returns it in BX.
DEF_ADD_NAME:	mov	dx, cx	;@0A9D9
	add	dx, 3	;@0A9DB
	mov	di, dx	;@0A9DE
	push	di	;@0A9E0
	mov	di, 0B468h	;@0A9E1
	call	POOL_ALLOC	;@0A9E4
	jae	@@1	;@0A9E7
	call	TABLE_OVERFLOW	;@0A9E9
@@1:	xor	ax, ax	;@0A9EC
	stosw	;@0A9EE
	mov	si, bx	;@0A9EF
	mov	bx, di	;@0A9F1
	mov	al, cl	;@0A9F3
	stosb	;@0A9F5
	shr	cx, 1	;@0A9F6
	rep movsw	;@0A9F8
	rcl	cx, 1	;@0A9FA
	rep movsb	;@0A9FC
	push	ds	;@0A9FE
	pop	es	;@0A9FF
	ret	;@0AA00

; DEF_FIND_OR_ADD_NAME: look up the counted name at BX in the .DEF name table (hash buckets,
; 100h words at 527Ah, chained by the link word in front of each name) and add it
; (DEF_ADD_NAME) when it is not there; returns BX = its name entry in DEF_NAME_POOL_SEG (formerly DEF_NAME_HASH).
DEF_FIND_OR_ADD_NAME:	mov	al, byte ptr [bx]	;@0AA01
	xor	ah, ah	;@0AA03
	inc	bx	;@0AA05
	push	ax	;@0AA06
	mov	cx, ax	;@0AA07
	mov	si, bx	;@0AA09
	xor	dx, dx	;@0AA0B
	jcxz	@@2	;@0AA0D
@@1:	lodsb	;@0AA0F
	xor	dl, al	;@0AA10
	add	dx, cx	;@0AA12
	rol	dx, 1	;@0AA14
	rol	dx, 1	;@0AA16
	rol	dx, 1	;@0AA18
	loop	@@1	;@0AA1A
@@2:	pop	cx	;@0AA1C
	and	dx, 1FEh	;@0AA1D
	mov	si, dx	;@0AA21
	add	si, 527Ah	;@0AA23
	mov	dx, word ptr [si]	;@0AA27
	and	dx, dx	;@0AA29
	jne	@@3	;@0AA2B
	push	si	;@0AA2D
	call	DEF_ADD_NAME	;@0AA2E
	pop	si	;@0AA31
	mov	word ptr [si], bx	;@0AA32
	ret	;@0AA34
@@3:	xchg	bx, dx	;@0AA35
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]	;@0AA37
@@4:	cmp	cl, byte ptr es:[bx]	;@0AA3B
	je	@@6	;@0AA3E
	mov	ax, word ptr es:[bx-2]	;@0AA40
@@5:	and	ax, ax	;@0AA44
	je	@@7	;@0AA46
	mov	bx, ax	;@0AA48
	jmp	@@4	;@0AA4A
@@6:	lea	di, [bx+1]	;@0AA4C
	mov	si, dx	;@0AA4F
	mov	ax, cx	;@0AA51
	repe cmpsb	;@0AA53
	mov	cx, ax	;@0AA55
	mov	ax, word ptr es:[bx-2]	;@0AA57
	jne	@@5	;@0AA5B
	push	ds	;@0AA5D
	pop	es	;@0AA5E
	ret	;@0AA5F
@@7:	push	es	;@0AA60
	push	bx	;@0AA61
	mov	bx, dx	;@0AA62
	call	DEF_ADD_NAME	;@0AA64
	pop	si	;@0AA67
	pop	es	;@0AA68
	mov	word ptr es:[si-2], bx	;@0AA69
	push	ds	;@0AA6D
	pop	es	;@0AA6E
	ret	;@0AA6F
; DEF_LIBRARY: the LIBRARY statement (makes a DLL).
DEF_LIBRARY:	cmp	byte ptr ds:[DEF_MODULE_KIND], 0	;@0AA70
	jne	GOTO_DEF_SYNTAX_ERROR2	;@0AA75
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 2	;@0AA77
	je	DEF_MODULE_NAME	;@0AA7C
	mov	byte ptr ds:[DEF_MODULE_KIND], 1	;@0AA7E
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 0	;@0AA83
	jne	DEF_MODULE_NAME	;@0AA88
	mov	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0AA8A
	push	ax	;@0AA8F
	push	bx	;@0AA90
	mov	ax, 6C64h	;@0AA91
	mov	bl, 6Ch	;@0AA94
	call	SET_OUTPUT_EXTENSION	;@0AA96
	pop	bx	;@0AA99
	pop	ax	;@0AA9A
	jmp	short DEF_MODULE_NAME	;@0AA9B

; DEF_NAME, DEF_LIBRARY: the NAME and LIBRARY statements (the program's kind, 0B48Ah; LIBRARY
; also makes the output a .DLL when no output kind was given), then an optional module name,
; and the line must end. One that disagrees with the output kind already chosen (NAME for a
; DLL, LIBRARY for an EXE) gives only the module name; after one that set the kind, another
; is a syntax error. The handlers of DEF_SECTIONS are keyed by token: a keyword's number plus 6.
DEF_NAME:	cmp	byte ptr ds:[DEF_MODULE_KIND], 0	;@0AA9D
	jne	GOTO_DEF_SYNTAX_ERROR2	;@0AAA2
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0AAA4
	je	DEF_MODULE_NAME	;@0AAA9
	mov	byte ptr ds:[DEF_MODULE_KIND], 2	;@0AAAB
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 0	;@0AAB0
	je	DEF_MODULE_NAME	;@0AAB5
	mov	byte ptr ds:[OUTPUT_FILE_KIND], 2	;@0AAB7
; DEF_MODULE_NAME: the module name after NAME or LIBRARY, if any.
DEF_MODULE_NAME:	call	DEF_TOKEN	;@0AABC
	cmp	al, 2	;@0AABF
	jne	DEF_END_STATEMENT_AL	;@0AAC1
	mov	word ptr ds:[DEF_NAME_ENTRY], bx	;@0AAC3

; DEF_END_STATEMENT: the token after a statement must end the line (or the file).
DEF_END_STATEMENT:	call	DEF_TOKEN	;@0AAC7
; DEF_END_STATEMENT_AL: as DEF_END_STATEMENT, with the token already in AL.
DEF_END_STATEMENT_AL:	cmp	al, 0	;@0AACA
	je	@@1	;@0AACC
	cmp	al, 1	;@0AACE
	jne	GOTO_DEF_SYNTAX_ERROR2	;@0AAD0
	jmp	DEF_NEXT_SECTION	;@0AAD2
@@1:	jmp	DEF_DISPATCH	;@0AAD5
; GOTO_DEF_SYNTAX_ERROR2: DEF_SYNTAX_ERROR, for a short jump from nearby.
GOTO_DEF_SYNTAX_ERROR2:	jmp	DEF_SYNTAX_ERROR	;@0AAD8

; DEF_DESCRIPTION: the DESCRIPTION statement: a quoted string (769Ch).
DEF_DESCRIPTION:	call	DEF_TOKEN	;@0AADB
	cmp	al, 3	;@0AADE
	jne	GOTO_DEF_SYNTAX_ERROR2	;@0AAE0
	mov	word ptr ds:[DESCRIPTION_ENTRY], bx	;@0AAE2
	jmp	DEF_END_STATEMENT	;@0AAE6

; DEF_EXETYPE: the EXETYPE statement: a keyword with the flag 8 (OS2, WINDOWS, DOS4).
DEF_EXETYPE:	call	DEF_TOKEN	;@0AAE8
	cmp	al, 6	;@0AAEB
	jb	GOTO_DEF_SYNTAX_ERROR2	;@0AAED
	test	byte ptr cs:[bx], 8	;@0AAEF
	je	GOTO_DEF_SYNTAX_ERROR2	;@0AAF3
	mov	ax, word ptr cs:[bx+KW_VALUE]	;@0AAF5
	mov	byte ptr [bp+RDF_EXETYPE], al	;@0AAF9
	jmp	DEF_END_STATEMENT	;@0AAFC

; DEF_STUB: the STUB statement: the stub's file name (769Ah).
DEF_STUB:	call	DEF_TOKEN	;@0AAFE
	cmp	al, 2	;@0AB01
	je	@@1	;@0AB03
	cmp	al, 3	;@0AB05
	jne	GOTO_DEF_SYNTAX_ERROR2	;@0AB07
@@1:	mov	word ptr ds:[STUB_FILE_NAME], bx	;@0AB09
	jmp	DEF_END_STATEMENT	;@0AB0D

; DEF_PROTMODE, DEF_REALMODE: the PROTMODE and REALMODE statements (768Bh).
DEF_PROTMODE:	mov	byte ptr ds:[PROTMODE_FLAG], 1	;@0AB0F
	jmp	DEF_END_STATEMENT	;@0AB14
; DEF_REALMODE: the REALMODE statement.
DEF_REALMODE:	mov	byte ptr ds:[PROTMODE_FLAG], 0	;@0AB16
	jmp	DEF_END_STATEMENT	;@0AB1B

; DEF_ERROR_10: leave the .DEF reader with error 10h.
DEF_ERROR_10:	mov	ax, 10h	;@0AB1D
	jmp	DEF_ERROR_EXIT	;@0AB20

; DEF_CODE, DEF_DATA: the CODE and DATA statements: the default attributes of code (768Eh,
; 7690h) or data (7692h, 7694h) segments, from the keywords that follow.
DEF_CODE:	mov	cl, 1	;@0AB23
	mov	di, 0B48Eh	;@0AB25
	mov	si, 0B490h	;@0AB28
	jmp	short DEF_SEGMENT_ATTRIBUTES	;@0AB2B
; DEF_DATA: the DATA statement (attributes to 7692h, given mask 7694h).
DEF_DATA:	mov	cl, 2	;@0AB2D
	mov	di, 0B492h	;@0AB2F
	mov	si, 0B494h	;@0AB32
; DEF_SEGMENT_ATTRIBUTES: (CODE, DATA) read the attribute keywords into [DI], noting the groups given in [SI].
DEF_SEGMENT_ATTRIBUTES:	xor	dx, dx	;@0AB35
	mov	word ptr [bp+RDF_KEYWORD_COUNT], dx	;@0AB37
@@1:	push	di	;@0AB3A
	push	cx	;@0AB3B
	push	dx	;@0AB3C
	push	si	;@0AB3D
	call	DEF_TOKEN	;@0AB3E
	pop	si	;@0AB41
	pop	dx	;@0AB42
	pop	cx	;@0AB43
	pop	di	;@0AB44
	cmp	al, 0	;@0AB45
	je	@@2	;@0AB47
	cmp	al, 1	;@0AB49
	je	@@2	;@0AB4B
	cmp	al, 6	;@0AB4D
	jb	GOTO_DEF_SYNTAX_ERROR2	;@0AB4F
	test	byte ptr cs:[bx], cl	;@0AB51
	je	GOTO_DEF_SYNTAX_ERROR2	;@0AB54
	mov	ax, word ptr cs:[bx+KW_GROUP]	;@0AB56
	test	word ptr [si], ax	;@0AB5A
	jne	DEF_ERROR_10	;@0AB5C
	or	word ptr [si], ax	;@0AB5E
	not	ax	;@0AB60
	and	dx, ax	;@0AB62
	or	dx, word ptr cs:[bx+KW_VALUE]	;@0AB64
	inc	word ptr [bp+RDF_KEYWORD_COUNT]	;@0AB68
	jmp	@@1	;@0AB6B
@@2:	cmp	word ptr [bp+RDF_KEYWORD_COUNT], 0	;@0AB6D
	jne	@@3	;@0AB71
	jmp	GOTO_DEF_SYNTAX_ERROR2	;@0AB73
@@3:	mov	word ptr [di], dx	;@0AB76
	jmp	DEF_NEXT_SECTION	;@0AB78

; DEF_HEAPSIZE, DEF_STACKSIZE: the HEAPSIZE (7696h) and STACKSIZE (7698h) statements: a
; number.
DEF_HEAPSIZE:	mov	di, 0B496h	;@0AB7B
	jmp	short DEF_SIZE_VALUE	;@0AB7E
; DEF_STACKSIZE: the STACKSIZE statement.
DEF_STACKSIZE:	mov	di, 0B498h	;@0AB80
; DEF_SIZE_VALUE: (HEAPSIZE, STACKSIZE) a number into [DI].
DEF_SIZE_VALUE:	push	di	;@0AB83
	call	DEF_TOKEN	;@0AB84
	pop	di	;@0AB87
	cmp	al, 4	;@0AB88
	jne	GOTO_DEF_SYNTAX_ERROR3	;@0AB8A
	mov	word ptr [di], bx	;@0AB8C
	jmp	DEF_END_STATEMENT	;@0AB8E
; GOTO_DEF_DISPATCH: DEF_DISPATCH, for a short jump from nearby.
GOTO_DEF_DISPATCH:	jmp	DEF_DISPATCH	;@0AB91

; DEF_SEGMENTS: the SEGMENTS statement: one line per segment, a name and its attributes, until
; a keyword starts the next statement.
DEF_SEGMENTS:	call	DEF_TOKEN	;@0AB94
	cmp	al, 0	;@0AB97
	je	GOTO_DEF_DISPATCH	;@0AB99
	cmp	al, 1	;@0AB9B
	je	DEF_SEGMENTS	;@0AB9D
	cmp	al, 6	;@0AB9F
	jae	GOTO_DEF_DISPATCH	;@0ABA1
	cmp	al, 2	;@0ABA3
	je	@@1	;@0ABA5
	cmp	al, 3	;@0ABA7
	jne	GOTO_DEF_SYNTAX_ERROR3	;@0ABA9
@@1:	mov	di, 0Ch	;@0ABAB
	push	di	;@0ABAE
	mov	di, 0B460h	;@0ABAF
	call	POOL_ALLOC	;@0ABB2
	jae	@@2	;@0ABB5
	call	TABLE_OVERFLOW	;@0ABB7
@@2:	push	di	;@0ABBA
	mov	cx, 6	;@0ABBB
	xor	ax, ax	;@0ABBE
	rep stosw	;@0ABC0
	pop	di	;@0ABC2
	mov	si, word ptr ds:[DEF_SEGMENT_LIST_TAIL]	;@0ABC3
	and	si, si	;@0ABC7
	jne	DEF_SEGMENT_LINK	;@0ABC9
	mov	word ptr ds:[DEF_SEGMENT_LIST], di	;@0ABCB
	jmp	short DEF_SEGMENT_FIRST	;@0ABCF
; GOTO_DEF_SYNTAX_ERROR3: DEF_SYNTAX_ERROR, for a short jump from nearby.
GOTO_DEF_SYNTAX_ERROR3:	jmp	DEF_SYNTAX_ERROR	;@0ABD1

; DEF_SEGMENT_LINK: link the new SEGMENTS entry DI in the list, and read its class and attributes.
DEF_SEGMENT_LINK:	mov	word ptr es:[si], di	;@0ABD4
; DEF_SEGMENT_FIRST: (every SEGMENTS entry: DEF_SEGMENT_LINK falls through here; the first jumps here)
; the entry DI becomes the tail; store its name, the optional CLASS 'name', an optional number, and the
; attribute keywords as DSEG_ATTR_MASK/DSEG_ATTR_VALUE (two keywords of one group are error 10h; a
; keyword not allowed in SEGMENTS is a syntax error).
DEF_SEGMENT_FIRST:	mov	word ptr ds:[DEF_SEGMENT_LIST_TAIL], di	;@0ABD7
	mov	word ptr es:[di+DSEG_NAME], bx	;@0ABDB
	call	DEF_TOKEN	;@0ABDF
	cmp	al, 6	;@0ABE2
	jne	@@1	;@0ABE4
	call	DEF_TOKEN	;@0ABE6
	cmp	al, 3	;@0ABE9
	jne	GOTO_DEF_SYNTAX_ERROR3	;@0ABEB
	mov	word ptr es:[di+DSEG_CLASS], bx	;@0ABED
	call	DEF_TOKEN	;@0ABF1
@@1:	cmp	al, 4	;@0ABF4
	jne	@@2	;@0ABF6
	mov	word ptr es:[di+DSEG_NUMBER], bx	;@0ABF8
	call	DEF_TOKEN	;@0ABFC
@@2:	xor	cx, cx	;@0ABFF
	xor	dx, dx	;@0AC01
@@3:	cmp	al, 0	;@0AC03
	je	@@5	;@0AC05
	cmp	al, 1	;@0AC07
	je	@@5	;@0AC09
	cmp	al, 6	;@0AC0B
	jb	GOTO_DEF_SYNTAX_ERROR3	;@0AC0D
	test	byte ptr cs:[bx], 4	;@0AC0F
	je	GOTO_DEF_SYNTAX_ERROR3	;@0AC13
	mov	ax, word ptr cs:[bx+KW_GROUP]	;@0AC15
	test	cx, ax	;@0AC19
	je	@@4	;@0AC1B
	jmp	DEF_ERROR_10	;@0AC1D
@@4:	or	cx, ax	;@0AC20
	not	ax	;@0AC22
	and	dx, ax	;@0AC24
	or	dx, word ptr cs:[bx+KW_VALUE]	;@0AC26
	push	cx	;@0AC2A
	push	dx	;@0AC2B
	call	DEF_TOKEN	;@0AC2C
	pop	dx	;@0AC2F
	pop	cx	;@0AC30
	jmp	@@3	;@0AC31
@@5:	mov	word ptr es:[di+DSEG_ATTR_MASK], cx	;@0AC33
	mov	word ptr es:[di+DSEG_ATTR_VALUE], dx	;@0AC37
	jmp	DEF_SEGMENTS	;@0AC3B
; GOTO_DEF_DISPATCH2: DEF_DISPATCH, for a short jump from nearby.
GOTO_DEF_DISPATCH2:	jmp	DEF_DISPATCH	;@0AC3E
; GOTO_DEF_SYNTAX_ERROR4: DEF_SYNTAX_ERROR, for a short jump from nearby.
GOTO_DEF_SYNTAX_ERROR4:	jmp	DEF_SYNTAX_ERROR	;@0AC41

; DEF_EXPORTS: the EXPORTS statement: one line per export, until a keyword starts the next
; statement.
DEF_EXPORTS:	call	DEF_TOKEN	;@0AC44
@@1:	cmp	al, 0	;@0AC47
	je	GOTO_DEF_DISPATCH2	;@0AC49
	cmp	al, 1	;@0AC4B
	je	DEF_EXPORTS	;@0AC4D
	cmp	al, 6	;@0AC4F
	jae	GOTO_DEF_DISPATCH2	;@0AC51
	cmp	al, 2	;@0AC53
	jne	GOTO_DEF_SYNTAX_ERROR4	;@0AC55
	mov	cx, 0Ah	;@0AC57
	xor	ax, ax	;@0AC5A
	push	ds	;@0AC5C
	pop	es	;@0AC5D
	push	di	;@0AC5E
	mov	di, 0B470h	;@0AC5F
	rep stosb	;@0AC62
	pop	di	;@0AC64
	mov	word ptr ds:[NEW_EXPORT_NAME], bx	;@0AC65
	call	DEF_TOKEN	;@0AC69
	cmp	al, 5	;@0AC6C
	jne	@@2	;@0AC6E
	cmp	ah, 3Dh	;@0AC70
	jne	@@3	;@0AC73
	call	DEF_TOKEN	;@0AC75
	cmp	al, 2	;@0AC78
	jne	GOTO_DEF_SYNTAX_ERROR4	;@0AC7A
	mov	word ptr ds:[NEW_EXPORT_INTERNAL], bx	;@0AC7C
	call	DEF_TOKEN	;@0AC80
@@2:	cmp	al, 5	;@0AC83
	jne	@@4	;@0AC85
@@3:	cmp	ah, 40h	;@0AC87
	jne	GOTO_DEF_SYNTAX_ERROR4	;@0AC8A
	call	DEF_TOKEN	;@0AC8C
	cmp	al, 4	;@0AC8F
	jne	GOTO_DEF_SYNTAX_ERROR4	;@0AC91
	inc	word ptr [bp+RDF_ORDINAL_COUNT]	;@0AC93
	mov	word ptr ds:[NEW_EXPORT_ORDINAL], bx	;@0AC96
	or	byte ptr ds:[NEW_EXPORT_FLAGS], 8	;@0AC9A
	call	DEF_TOKEN	;@0AC9F
@@4:	cmp	al, 24h	;@0ACA2
	jne	@@5	;@0ACA4
	or	byte ptr ds:[NEW_EXPORT_FLAGS], 1	;@0ACA6
	call	DEF_TOKEN	;@0ACAB
@@5:	cmp	al, 1Ah	;@0ACAE
	jne	@@6	;@0ACB0
	or	byte ptr ds:[NEW_EXPORT_FLAGS], 2	;@0ACB2
	call	DEF_TOKEN	;@0ACB7
@@6:	cmp	al, 4	;@0ACBA
	jne	@@7	;@0ACBC
	cmp	bx, 100h	;@0ACBE
	ja	@@14	;@0ACC2
	mov	byte ptr ds:[NEW_EXPORT_PARAM_WORDS], bl	;@0ACC4
	or	byte ptr ds:[NEW_EXPORT_FLAGS], 4	;@0ACC8
	call	DEF_TOKEN	;@0ACCD
@@7:	push	ax	;@0ACD0
	cmp	word ptr ds:[NEW_EXPORT_INTERNAL], 0	;@0ACD1
	jne	@@8	;@0ACD6
	mov	ax, word ptr ds:[NEW_EXPORT_NAME]	;@0ACD8
	mov	word ptr ds:[NEW_EXPORT_INTERNAL], ax	;@0ACDB
@@8:	call	FIND_DUPLICATE_EXPORT	;@0ACDE
	or	ax, ax	;@0ACE1
	jne	@@13	;@0ACE3
	inc	word ptr [bp+RDF_EXPORT_COUNT]	;@0ACE5
	push	cx	;@0ACE8
	push	si	;@0ACE9
	mov	di, 0Ah	;@0ACEA
	push	di	;@0ACED
	mov	di, 0B460h	;@0ACEE
	call	POOL_ALLOC	;@0ACF1
	jae	@@9	;@0ACF4
	call	TABLE_OVERFLOW	;@0ACF6
@@9:	push	di	;@0ACF9
	mov	cx, 5	;@0ACFA
	mov	si, 0B470h	;@0ACFD
	rep movsw	;@0AD00
	pop	di	;@0AD02
	mov	si, word ptr ds:[EXPORT_LIST_TAIL]	;@0AD03
	and	si, si	;@0AD07
	jne	@@10	;@0AD09
	mov	word ptr ds:[EXPORT_LIST], di	;@0AD0B
	jmp	short @@11	;@0AD0F
@@10:	mov	word ptr es:[si], di	;@0AD11
@@11:	mov	word ptr ds:[EXPORT_LIST_TAIL], di	;@0AD14
	pop	si	;@0AD18
	pop	cx	;@0AD19
@@12:	pop	ax	;@0AD1A
	jmp	@@1	;@0AD1B
@@13:	call	DEF_WARNING	;@0AD1E
	jmp	@@12	;@0AD21
@@14:	jmp	DEF_SYNTAX_ERROR	;@0AD23
; GOTO_DEF_DISPATCH3: DEF_DISPATCH, for a short jump from nearby.
GOTO_DEF_DISPATCH3:	jmp	DEF_DISPATCH	;@0AD26

; DEF_IMPORTS: the IMPORTS statement: one line per import, until a keyword starts the next
; statement.
DEF_IMPORTS:	call	DEF_TOKEN	;@0AD29
	cmp	al, 0	;@0AD2C
	je	GOTO_DEF_DISPATCH3	;@0AD2E
	cmp	al, 1	;@0AD30
	je	DEF_IMPORTS	;@0AD32
	cmp	al, 6	;@0AD34
	jae	GOTO_DEF_DISPATCH3	;@0AD36
	cmp	al, 2	;@0AD38
	je	@@1	;@0AD3A
	jmp	@@7	;@0AD3C
@@1:	mov	cx, 0Ah	;@0AD3F
	xor	ax, ax	;@0AD42
	push	ds	;@0AD44
	pop	es	;@0AD45
	push	di	;@0AD46
	mov	di, 0B47Ah	;@0AD47
	rep stosb	;@0AD4A
	pop	di	;@0AD4C
	push	bx	;@0AD4D
	call	DEF_TOKEN	;@0AD4E
	pop	dx	;@0AD51
	cmp	al, 5	;@0AD52
	jne	@@2	;@0AD54
	cmp	ah, 3Dh	;@0AD56
	jne	@@2	;@0AD59
	mov	word ptr ds:[IMPORT_INTERNAL_NAME], dx	;@0AD5B
	call	DEF_TOKEN	;@0AD5F
	cmp	al, 2	;@0AD62
	jne	@@7	;@0AD64
	push	bx	;@0AD66
	call	DEF_TOKEN	;@0AD67
	pop	dx	;@0AD6A
@@2:	mov	word ptr ds:[DEF_IMPORT_MODULE], dx	;@0AD6B
	cmp	al, 5	;@0AD6F
	jne	@@7	;@0AD71
	cmp	ah, 2Eh	;@0AD73
	jne	@@7	;@0AD76
	call	DEF_TOKEN	;@0AD78
	cmp	al, 4	;@0AD7B
	je	@@3	;@0AD7D
	cmp	al, 2	;@0AD7F
	jne	@@7	;@0AD81
	mov	word ptr ds:[DEF_IMPORT_ENTRY], bx	;@0AD83
	jmp	short @@4	;@0AD87
@@3:	cmp	word ptr ds:[IMPORT_INTERNAL_NAME], 0	;@0AD89
	je	@@11	;@0AD8E
	mov	word ptr ds:[DEF_IMPORT_ORDINAL], bx	;@0AD90
@@4:	cmp	word ptr ds:[IMPORT_INTERNAL_NAME], 0	;@0AD94
	jne	@@5	;@0AD99
	mov	ax, word ptr ds:[DEF_IMPORT_ENTRY]	;@0AD9B
	mov	word ptr ds:[IMPORT_INTERNAL_NAME], ax	;@0AD9E
@@5:	call	FIND_DUPLICATE_IMPORT	;@0ADA1
	or	ax, ax	;@0ADA4
	jne	@@12	;@0ADA6
	mov	di, 0Ah	;@0ADA8
	push	di	;@0ADAB
	mov	di, 0B460h	;@0ADAC
	call	POOL_ALLOC	;@0ADAF
	jae	@@6	;@0ADB2
	call	TABLE_OVERFLOW	;@0ADB4
@@6:	push	di	;@0ADB7
	mov	si, 0B47Ah	;@0ADB8
	mov	cx, 5	;@0ADBB
	rep movsw	;@0ADBE
	pop	di	;@0ADC0
	mov	si, word ptr ds:[IMPORT_LIST_TAIL]	;@0ADC1
	and	si, si	;@0ADC5
	jne	@@8	;@0ADC7
	mov	word ptr ds:[IMPORT_LIST], di	;@0ADC9
	jmp	short @@9	;@0ADCD
@@7:	jmp	DEF_SYNTAX_ERROR	;@0ADCF
@@8:	mov	word ptr es:[si], di	;@0ADD2
@@9:	mov	word ptr ds:[IMPORT_LIST_TAIL], di	;@0ADD5
@@10:	call	DEF_TOKEN	;@0ADD9
	jmp	DEF_IMPORTS	;@0ADDC
@@11:	mov	ax, 0Fh	;@0ADDF
	jmp	DEF_ERROR_EXIT	;@0ADE2
@@12:	call	DEF_WARNING	;@0ADE5
	jmp	@@10	;@0ADE8

; DEF_WARNING: warning AX about the .DEF file (its name at 13Eh).
DEF_WARNING:	push	bx	;@0ADEA
	push	si	;@0ADEB
	push	word ptr ds:[DEF_LINE_NUMBER]	;@0ADEC
	mov	si, word ptr ds:[DEF_FILE_LIST]	;@0ADF0
	add	si, 2	;@0ADF4
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0ADF7
	mov	ds, word ptr [bx]	;@0ADFB
	push	ds	;@0ADFD
	push	si	;@0ADFE
	mov	ds, word ptr cs:DATA_SEGMENT	;@0ADFF
	mov	bx, ax	;@0AE04
	mov	ax, 6	;@0AE06
	push	ax	;@0AE09
	mov	ax, bx	;@0AE0A
	push	ax	;@0AE0C
	call	WARNING	;@0AE0D
	pop	si	;@0AE10
	pop	bx	;@0AE11
	ret	;@0AE12

; BUILD_RESIDENT_NAMES: the NE resident-names table in the pool at 7DCh: the module name (0B48Ch) with
; ordinal 0 first, then each export that has RESIDENTNAME or no ordinal given (dropped exports, ordinal
; FFFFh, are left out), then a 0 byte; CX = its size.
BUILD_RESIDENT_NAMES:	push	es	;@0AE13
	push	si	;@0AE14
	push	di	;@0AE15
	mov	di, 7DCh	;@0AE16
	call	NEW_POOL	;@0AE19
	mov	si, word ptr ds:[DEF_NAME_ENTRY]	;@0AE1C
	xor	cx, cx	;@0AE20
	push	bx	;@0AE22
	push	dx	;@0AE23
	xor	dx, dx	;@0AE24
	xor	bx, bx	;@0AE26
	call	ADD_RESIDENT_NAME	;@0AE28
	pop	dx	;@0AE2B
	pop	bx	;@0AE2C
	mov	bx, word ptr ds:[EXPORT_LIST]	;@0AE2D
	jmp	short @@4	;@0AE31
@@1:	mov	bx, word ptr es:[bx]	;@0AE33
	jmp	short @@4	;@0AE36
@@2:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0AE38
	mov	si, word ptr es:[bx+EX_NAME]	;@0AE3C
	mov	cx, word ptr es:[bx+EX_ORDINAL]	;@0AE40
	cmp	cx, -1	;@0AE44
	je	@@1	;@0AE47
	mov	al, byte ptr es:[bx+EX_FLAGS]	;@0AE49
	test	al, 1	;@0AE4D
	jne	@@3	;@0AE4F
	test	al, 8	;@0AE51
	jne	@@1	;@0AE53
@@3:	mov	bx, word ptr es:[bx]	;@0AE55
	push	bx	;@0AE58
	push	dx	;@0AE59
	xor	dx, dx	;@0AE5A
	mov	bx, ax	;@0AE5C
	call	ADD_RESIDENT_NAME	;@0AE5E
	pop	dx	;@0AE61
	pop	bx	;@0AE62
@@4:	or	bx, bx	;@0AE63
	jne	@@2	;@0AE65
	mov	di, 1	;@0AE67
	push	di	;@0AE6A
	mov	di, 7DCh	;@0AE6B
	call	POOL_ALLOC	;@0AE6E
	jae	@@5	;@0AE71
	call	TABLE_OVERFLOW	;@0AE73
@@5:	mov	byte ptr es:[di], 0	;@0AE76
	mov	cx, word ptr ds:[RESIDENT_NAMES_SIZE]	;@0AE7A
	pop	di	;@0AE7E
	pop	si	;@0AE7F
	pop	es	;@0AE80
	ret	;@0AE81

; BUILD_ENTRY_TABLE: the NE entry table in the pool at 7D4h: the exports sorted by ordinal (ORDINAL_BELOW),
; in bundles of entries of one segment ([bp+BET_BUNDLE_KIND] the current bundle's kind, [bp+BET_BUNDLE_HEAD]
; its head), gaps skipped by SKIP_ORDINALS_BUNDLE, a repeated ordinal warned by DUPLICATE_ORDINAL. In real
; mode (PROTMODE_FLAG not 1) it then adds a movable entry for each public of a linked module in a movable
; segment (not absolute, imported or exported, SY_FLAGS & A2h), and one at offset 0 for each movable frame.
; Ends with a 0 word; AX = ENTRY_TABLE_SIZE. Internal errors 5 (export not resolved) and 7 (symbol
; without segment).
BUILD_ENTRY_TABLE:	push	bp	;@0AE82
	mov	bp, sp	;@0AE83
	sub	sp, 14h	;@0AE85
	push	di	;@0AE88
	push	si	;@0AE89
	push	es	;@0AE8A
	push	bx	;@0AE8B
	push	cx	;@0AE8C
	push	dx	;@0AE8D
	mov	byte ptr [bp+BET_BUNDLE_KIND], 0FFh	;@0AE8E
	mov	di, 7D4h	;@0AE92
	call	NEW_POOL	;@0AE95
	cmp	word ptr ds:[EXPORT_LIST_SEG], -1	;@0AE98
	jne	@@1	;@0AE9D
	mov	di, 7F4h	;@0AE9F
	call	NEW_POOL	;@0AEA2
	jmp	short @@2	;@0AEA5
@@1:	mov	word ptr ds:[EXPORT_LIST_END], 0	;@0AEA7
@@2:	mov	si, word ptr ds:[EXPORT_LIST]	;@0AEAD
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0AEB1
	jmp	short @@6	;@0AEB5
@@3:	cmp	word ptr es:[si+EX_ORDINAL], -1	;@0AEB7
	je	@@5	;@0AEBC
	mov	di, 2	;@0AEBE
	push	di	;@0AEC1
	mov	di, 7F4h	;@0AEC2
	call	POOL_ALLOC	;@0AEC5
	jae	@@4	;@0AEC8
	call	TABLE_OVERFLOW	;@0AECA
@@4:	mov	word ptr es:[di], si	;@0AECD
@@5:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0AED0
	mov	si, word ptr es:[si]	;@0AED4
@@6:	or	si, si	;@0AED7
	jne	@@3	;@0AED9
	push	bp	;@0AEDB
	mov	bp, offset ORDINAL_BELOW	;@0AEDC
	mov	cx, word ptr ds:[EXPORT_LIST_END]	;@0AEDF
	mov	es, word ptr ds:[EXPORT_LIST_SEG]	;@0AEE3
	call	SORT	;@0AEE7
	pop	bp	;@0AEEA
	xor	di, di	;@0AEEB
	mov	word ptr [bp+BET_EXPORT_INDEX], di	;@0AEED
	mov	word ptr [bp+BET_NEXT_ORDINAL], 1	;@0AEF0
	jmp	@@19	;@0AEF5
@@7:	mov	ax, 7	;@0AEF8
	call	INTERNAL_ERROR	;@0AEFB
@@8:	push	word ptr es:[di+EX_ORDINAL]	;@0AEFE
	call	DUPLICATE_ORDINAL	;@0AF02
	jmp	@@18	;@0AF05
@@9:	mov	word ptr [bp+BET_ENTRY_FLAGS], 1	;@0AF08
	mov	es, word ptr ds:[EXPORT_LIST_SEG]	;@0AF0D
	mov	di, word ptr es:[di]	;@0AF11
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0AF14
	cmp	word ptr es:[di+EX_ORDINAL], -1	;@0AF18
	jne	@@10	;@0AF1D
	jmp	@@20	;@0AF1F
@@10:	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0AF22
	jne	@@11	;@0AF27
	test	byte ptr es:[di+EX_FLAGS], 2	;@0AF29
	jne	@@11	;@0AF2E
	or	word ptr [bp+BET_ENTRY_FLAGS], 2	;@0AF30
@@11:	mov	bx, word ptr es:[di+EX_SYMBOL]	;@0AF34
	mov	cx, word ptr es:[di+EX_ORDINAL]	;@0AF38
	mov	dl, byte ptr es:[di+EX_FLAGS]	;@0AF3C
	sub	cx, word ptr [bp+BET_NEXT_ORDINAL]	;@0AF40
	jb	@@8	;@0AF43
	je	@@12	;@0AF45
	call	SKIP_ORDINALS_BUNDLE	;@0AF47
@@12:	test	dl, 80h	;@0AF4A
	je	@@15	;@0AF4D
	cmp	bx, -1	;@0AF4F
	je	@@17	;@0AF52
	push	bx	;@0AF54
	and	bx, 3	;@0AF55
	shl	bx, 1	;@0AF58
	shl	bx, 1	;@0AF5A
	shl	bx, 1	;@0AF5C
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@0AF5E
	pop	bx	;@0AF62
	mov	cx, word ptr es:[bx+SY_OFFSET]	;@0AF63
	mov	word ptr [bp+BET_ENTRY_OFFSET], cx	;@0AF67
	mov	bx, word ptr es:[bx]	;@0AF6A
	cmp	bx, -1	;@0AF6D
	je	@@7	;@0AF70
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0AF72
	cmp	byte ptr es:[bx+SD_ACBP], 0FFh	;@0AF76
	je	@@18	;@0AF7B
	mov	dx, word ptr es:[bx]	;@0AF7D
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0AF80
	mov	di, word ptr es:[bx]	;@0AF84
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0AF87
	mov	cx, word ptr es:[di+GE_NUMBER]	;@0AF8B
	mov	word ptr [bp+BET_ENTRY_SEGMENT], cx	;@0AF8F
	mov	byte ptr [bp+BET_ENTRY_MOVABLE], 0	;@0AF92
	test	byte ptr es:[di+GE_NE_FLAGS], 1	;@0AF96
	je	@@13	;@0AF9B
	inc	byte ptr [bp+BET_ENTRY_MOVABLE]	;@0AF9D
@@13:	call	SAME_BUNDLE	;@0AFA0
	jae	@@14	;@0AFA3
	call	NEW_BUNDLE	;@0AFA5
@@14:	mov	ax, word ptr [bp+BET_ENTRY_FLAGS]	;@0AFA8
	cmp	byte ptr [bp+BET_ENTRY_MOVABLE], 0	;@0AFAB
	je	@@16	;@0AFAF
	call	ADD_MOVABLE_ENTRY	;@0AFB1
	jmp	short @@17	;@0AFB4
@@15:	jmp	INTERNAL_ERROR_5	;@0AFB6
@@16:	call	ADD_FIXED_ENTRY	;@0AFB9
@@17:	inc	word ptr [bp+BET_NEXT_ORDINAL]	;@0AFBC
@@18:	mov	di, word ptr [bp+BET_EXPORT_INDEX]	;@0AFBF
	add	di, 2	;@0AFC2
	mov	word ptr [bp+BET_EXPORT_INDEX], di	;@0AFC5
@@19:	cmp	di, word ptr ds:[EXPORT_LIST_END]	;@0AFC8
	jae	@@20	;@0AFCC
	jmp	@@9	;@0AFCE
@@20:	mov	word ptr ds:[EXPORT_LIST_END], 0	;@0AFD1
	cmp	byte ptr ds:[PROTMODE_FLAG], 1	;@0AFD7
	jne	@@21	;@0AFDC
	jmp	@@33	;@0AFDE
@@21:	push	bx	;@0AFE1
	push	si	;@0AFE2
	xor	di, di	;@0AFE3
	push	di	;@0AFE5
	mov	bx, 754h	;@0AFE6
@@22:	push	di	;@0AFE9
	and	di, 3	;@0AFEA
	shl	di, 1	;@0AFED
	shl	di, 1	;@0AFEF
	shl	di, 1	;@0AFF1
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@0AFF3
	pop	di	;@0AFF7
	jmp	short @@26	;@0AFF8
@@23:	push	bx	;@0AFFA
	push	di	;@0AFFB
	and	di, 3	;@0AFFC
	shl	di, 1	;@0AFFF
	shl	di, 1	;@0B001
	shl	di, 1	;@0B003
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@0B005
	pop	di	;@0B009
	test	byte ptr es:[di+SY_FLAGS], 0A2h	;@0B00A
	jne	@@25	;@0B00F
	mov	ax, word ptr es:[di+SY_OFFSET]	;@0B011
	mov	word ptr [bp+BET_ENTRY_OFFSET], ax	;@0B015
	mov	ax, word ptr es:[di]	;@0B018
	mov	word ptr [bp+BET_SYMBOL_SEGMENT], ax	;@0B01B
	mov	bx, word ptr es:[di+SY_MODULE]	;@0B01E
	cmp	bx, -1	;@0B022
	je	@@25	;@0B025
	push	bx	;@0B027
	and	bx, 3	;@0B028
	shl	bx, 1	;@0B02B
	shl	bx, 1	;@0B02D
	shl	bx, 1	;@0B02F
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@0B031
	pop	bx	;@0B035
	cmp	word ptr es:[bx+MD_LINK_ORDER], 2	;@0B036
	jb	@@25	;@0B03B
	mov	bx, word ptr [bp+BET_SYMBOL_SEGMENT]	;@0B03D
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0B040
	mov	si, word ptr es:[bx]	;@0B044
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0B047
	mov	ax, word ptr es:[si+GE_NUMBER]	;@0B04B
	mov	word ptr [bp+BET_ENTRY_SEGMENT], ax	;@0B04F
	test	byte ptr es:[si+GE_NE_FLAGS], 1	;@0B052
	je	@@25	;@0B057
	mov	byte ptr [bp+BET_ENTRY_MOVABLE], 1	;@0B059
	call	SAME_BUNDLE	;@0B05D
	jae	@@24	;@0B060
	call	NEW_BUNDLE	;@0B062
@@24:	xor	ax, ax	;@0B065
	call	ADD_MOVABLE_ENTRY	;@0B067
@@25:	add	di, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@0B06A
	pop	bx	;@0B06E
@@26:	cmp	di, word ptr [bx+PL_FREE]	;@0B06F
	jae	@@27	;@0B072
	jmp	@@23	;@0B074
@@27:	cmp	bx, 764h	;@0B076
	ja	@@28	;@0B07A
	add	bx, 8	;@0B07C
	pop	di	;@0B07F
	inc	di	;@0B080
	push	di	;@0B081
	jmp	@@22	;@0B082
@@28:	pop	si	;@0B085
	pop	bx	;@0B086
	xor	di, di	;@0B087
	jmp	short @@32	;@0B089
@@29:	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0B08B
	test	byte ptr es:[di+GE_NE_FLAGS], 1	;@0B08F
	je	@@31	;@0B094
	mov	ax, word ptr es:[di+GE_NUMBER]	;@0B096
	mov	word ptr [bp+BET_ENTRY_SEGMENT], ax	;@0B09A
	mov	word ptr [bp+BET_ENTRY_OFFSET], 0	;@0B09D
	mov	byte ptr [bp+BET_ENTRY_MOVABLE], 1	;@0B0A2
	call	SAME_BUNDLE	;@0B0A6
	jae	@@30	;@0B0A9
	call	NEW_BUNDLE	;@0B0AB
@@30:	xor	al, al	;@0B0AE
	call	ADD_MOVABLE_ENTRY	;@0B0B0
@@31:	add	di, 14h	;@0B0B3
@@32:	cmp	di, word ptr ds:[GROUP_TABLE_END]	;@0B0B6
	jb	@@29	;@0B0BA
@@33:	mov	di, 2	;@0B0BC
	push	di	;@0B0BF
	mov	di, 7D4h	;@0B0C0
	call	POOL_ALLOC	;@0B0C3
	jae	@@34	;@0B0C6
	call	TABLE_OVERFLOW	;@0B0C8
@@34:	mov	word ptr es:[di], 0	;@0B0CB
	mov	ax, word ptr ds:[ENTRY_TABLE_SIZE]	;@0B0D0
	pop	dx	;@0B0D3
	pop	cx	;@0B0D4
	pop	bx	;@0B0D5
	pop	es	;@0B0D6
	pop	si	;@0B0D7
	pop	di	;@0B0D8
	mov	sp, bp	;@0B0D9
	pop	bp	;@0B0DB
	ret	;@0B0DC

; MOVABLE_FLAG: AL = 1 when SI has the movable bit (80h).
MOVABLE_FLAG:	xor	al, al	;@0B0DD
	and	si, 80h	;@0B0DF
	je	@@1	;@0B0E3
	inc	al	;@0B0E5
@@1:	ret	;@0B0E7

; SAME_BUNDLE: carry clear when the next entry ([bp+BET_ENTRY_MOVABLE], segment [bp+BET_ENTRY_SEGMENT]) fits the current
; bundle.
SAME_BUNDLE:	push	di	;@0B0E8
	mov	al, byte ptr [bp+BET_BUNDLE_KIND]	;@0B0E9
	cmp	al, 0FFh	;@0B0EC
	je	@@1	;@0B0EE
	mov	di, word ptr [bp+BET_BUNDLE_HEAD]	;@0B0F0
	mov	es, word ptr ds:[ENTRY_TABLE_SEG]	;@0B0F3
	cmp	byte ptr es:[di], 0FFh	;@0B0F7
	je	@@1	;@0B0FB
	cmp	al, byte ptr [bp+BET_ENTRY_MOVABLE]	;@0B0FD
	jne	@@1	;@0B100
	or	al, al	;@0B102
	jne	@@2	;@0B104
	mov	ax, word ptr [bp+BET_ENTRY_SEGMENT]	;@0B106
	cmp	ax, word ptr [bp+BET_BUNDLE_SEGMENT]	;@0B109
	je	@@2	;@0B10C
@@1:	stc	;@0B10E
	jmp	short @@3	;@0B10F
@@2:	clc	;@0B111
@@3:	pop	di	;@0B112
	ret	;@0B113

; NEW_BUNDLE: start an entry bundle (count 0, then the segment or FFh for movable).
NEW_BUNDLE:	push	di	;@0B114
	push	ax	;@0B115
	mov	al, byte ptr [bp+BET_BUNDLE_KIND]	;@0B116
	cmp	al, 0FFh	;@0B119
	jne	@@1	;@0B11B
@@1:	mov	di, 2	;@0B11D
	push	di	;@0B120
	mov	di, 7D4h	;@0B121
	call	POOL_ALLOC	;@0B124
	jae	@@2	;@0B127
	call	TABLE_OVERFLOW	;@0B129
@@2:	mov	byte ptr es:[di], 0	;@0B12C
	mov	word ptr [bp+BET_BUNDLE_HEAD], di	;@0B130
	mov	al, byte ptr [bp+BET_ENTRY_MOVABLE]	;@0B133
	mov	byte ptr [bp+BET_BUNDLE_KIND], al	;@0B136
	or	al, al	;@0B139
	mov	al, 0FFh	;@0B13B
	jne	@@3	;@0B13D
	xor	ax, ax	;@0B13F
	mov	al, byte ptr [bp+BET_ENTRY_SEGMENT]	;@0B141
	mov	word ptr [bp+BET_BUNDLE_SEGMENT], ax	;@0B144
@@3:	mov	byte ptr es:[di+ET_SEGMENT], al	;@0B147
	pop	ax	;@0B14B
	pop	di	;@0B14C
	ret	;@0B14D

; ADD_FIXED_ENTRY: a 3-byte entry of a fixed segment, in the current bundle.
ADD_FIXED_ENTRY:	push	di	;@0B14E
	mov	es, word ptr ds:[ENTRY_TABLE_SEG]	;@0B14F
	mov	di, word ptr [bp+BET_BUNDLE_HEAD]	;@0B153
	inc	byte ptr es:[di]	;@0B156
	mov	di, 3	;@0B159
	push	di	;@0B15C
	mov	di, 7D4h	;@0B15D
	call	POOL_ALLOC	;@0B160
	jae	@@1	;@0B163
	call	TABLE_OVERFLOW	;@0B165
@@1:	mov	byte ptr es:[di], al	;@0B168
	mov	ax, word ptr [bp+BET_ENTRY_OFFSET]	;@0B16B
	mov	word ptr es:[di+ET_FIXED_OFFSET], ax	;@0B16E
	pop	di	;@0B172
	ret	;@0B173

; ADD_MOVABLE_ENTRY: a 6-byte entry of a movable segment, in the current bundle (counted in
; 6CDh).
ADD_MOVABLE_ENTRY:	push	di	;@0B174
	inc	word ptr ds:[NE_MOVABLE_ENTRY_COUNT]	;@0B175
	mov	es, word ptr ds:[ENTRY_TABLE_SEG]	;@0B179
	mov	di, word ptr [bp+BET_BUNDLE_HEAD]	;@0B17D
	inc	byte ptr es:[di]	;@0B180
	mov	di, 6	;@0B183
	push	di	;@0B186
	mov	di, 7D4h	;@0B187
	call	POOL_ALLOC	;@0B18A
	jb	@@1	;@0B18D
	mov	byte ptr es:[di], al	;@0B18F
	mov	ax, word ptr cs:INT_3F_BYTES	;@0B192
	mov	word ptr es:[di+ET_INT_3F], ax	;@0B196
	mov	al, byte ptr [bp+BET_ENTRY_SEGMENT]	;@0B19A
	mov	byte ptr es:[di+ET_MOVABLE_SEGMENT], al	;@0B19D
	mov	ax, word ptr [bp+BET_ENTRY_OFFSET]	;@0B1A1
	mov	word ptr es:[di+ET_MOVABLE_OFFSET], ax	;@0B1A4
	pop	di	;@0B1A8
	ret	;@0B1A9
@@1:	call	TABLE_OVERFLOW	;@0B1AA

; SKIP_ORDINALS_BUNDLE: a bundle that skips CX unused ordinals (count CL, segment byte 0), for a gap
; in the export ordinals; BET_NEXT_ORDINAL moves past the gap and BET_BUNDLE_KIND becomes FFh so the
; next entry starts a new bundle. A gap over 255 is not split (formerly FIRST_BUNDLE).
SKIP_ORDINALS_BUNDLE:	push	di	;@0B1AD
	mov	byte ptr [bp+BET_BUNDLE_KIND], 0FFh	;@0B1AE
	mov	di, 2	;@0B1B2
	push	di	;@0B1B5
	mov	di, 7D4h	;@0B1B6
	call	POOL_ALLOC	;@0B1B9
	jae	@@1	;@0B1BC
	call	TABLE_OVERFLOW	;@0B1BE
@@1:	mov	byte ptr es:[di], cl	;@0B1C1
	mov	byte ptr es:[di+ET_SEGMENT], 0	;@0B1C4
	mov	di, word ptr [bp+BET_NEXT_ORDINAL]	;@0B1C9
	add	di, cx	;@0B1CC
	mov	word ptr [bp+BET_NEXT_ORDINAL], di	;@0B1CE
	pop	di	;@0B1D1
	ret	;@0B1D2

; INTERNAL_ERROR_5: internal error 5.
INTERNAL_ERROR_5:	mov	ax, 5	;@0B1D3
	call	INTERNAL_ERROR	;@0B1D6

; INT_3F_BYTES: the two bytes of an INT 3Fh, which ADD_MOVABLE_ENTRY reads to begin a movable
; entry.
INT_3F_BYTES:	int	3Fh	;@0B1D9

; BUILD_NONRESIDENT_NAMES: the NE non-resident-names table in the pool at 7E2h: the
; description (769Ch) first, then the other exports.
BUILD_NONRESIDENT_NAMES:	push	bx	;@0B1DB
	push	si	;@0B1DC
	push	di	;@0B1DD
	push	es	;@0B1DE
	mov	di, 7E4h	;@0B1DF
	call	NEW_POOL	;@0B1E2
	mov	si, word ptr ds:[DESCRIPTION_ENTRY]	;@0B1E5
	xor	cx, cx	;@0B1E9
	push	bx	;@0B1EB
	push	dx	;@0B1EC
	xor	dx, dx	;@0B1ED
	xor	bx, bx	;@0B1EF
	call	ADD_NONRESIDENT_NAME	;@0B1F1
	pop	dx	;@0B1F4
	pop	bx	;@0B1F5
	mov	bx, word ptr ds:[EXPORT_LIST]	;@0B1F6
	jmp	short @@3	;@0B1FA
@@1:	mov	bx, word ptr es:[bx]	;@0B1FC
	jmp	short @@3	;@0B1FF
@@2:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B201
	mov	si, word ptr es:[bx+EX_NAME]	;@0B205
	mov	cx, word ptr es:[bx+EX_ORDINAL]	;@0B209
	cmp	cx, -1	;@0B20D
	je	@@1	;@0B210
	mov	al, byte ptr es:[bx+EX_FLAGS]	;@0B212
	test	al, 8	;@0B216
	je	@@1	;@0B218
	test	al, 1	;@0B21A
	jne	@@1	;@0B21C
	mov	bx, word ptr es:[bx]	;@0B21E
	push	bx	;@0B221
	push	dx	;@0B222
	xor	dx, dx	;@0B223
	mov	bx, ax	;@0B225
	call	ADD_NONRESIDENT_NAME	;@0B227
	pop	dx	;@0B22A
	pop	bx	;@0B22B
@@3:	or	bx, bx	;@0B22C
	jne	@@2	;@0B22E
	mov	di, 1	;@0B230
	push	di	;@0B233
	mov	di, 7E4h	;@0B234
	call	POOL_ALLOC	;@0B237
	jae	@@4	;@0B23A
	call	TABLE_OVERFLOW	;@0B23C
@@4:	mov	byte ptr es:[di], 0	;@0B23F
	mov	cx, word ptr ds:[NONRESIDENT_NAMES_SIZE]	;@0B243
	pop	es	;@0B247
	pop	di	;@0B248
	pop	si	;@0B249
	pop	bx	;@0B24A
	ret	;@0B24B

; ADD_RESIDENT_NAME, ADD_NONRESIDENT_NAME: a name (SI), its ordinal (CX) after it, at the end
; of the resident (7DAh) or non-resident (7E2h) names table.
ADD_RESIDENT_NAME:	push	cx	;@0B24C
	push	si	;@0B24D
	push	di	;@0B24E
	push	cx	;@0B24F
	call	COPY_EXPORT_NAME	;@0B250
	push	cx	;@0B253
	add	cx, 2	;@0B254
	mov	di, cx	;@0B257
	push	di	;@0B259
	mov	di, 7DCh	;@0B25A
	call	POOL_ALLOC	;@0B25D
	jae	@@1	;@0B260
	call	TABLE_OVERFLOW	;@0B262
@@1:	mov	si, 562h	;@0B265
	pop	cx	;@0B268
	rep movsb	;@0B269
	pop	cx	;@0B26B
	mov	word ptr es:[di], cx	;@0B26C
	pop	di	;@0B26F
	pop	si	;@0B270
	pop	cx	;@0B271
	ret	;@0B272
; ADD_NONRESIDENT_NAME: append the counted name at SI and the ordinal CX to the NE non-resident names table (pool 7E2h).
ADD_NONRESIDENT_NAME:	push	si	;@0B273
	push	di	;@0B274
	push	cx	;@0B275
	push	cx	;@0B276
	call	COPY_EXPORT_NAME	;@0B277
	push	cx	;@0B27A
	add	cx, 2	;@0B27B
	mov	di, cx	;@0B27E
	push	di	;@0B280
	mov	di, 7E4h	;@0B281
	call	POOL_ALLOC	;@0B284
	jae	@@1	;@0B287
	call	TABLE_OVERFLOW	;@0B289
@@1:	mov	si, 562h	;@0B28C
	pop	cx	;@0B28F
	rep movsb	;@0B290
	pop	cx	;@0B292
	mov	word ptr es:[di], cx	;@0B293
	pop	cx	;@0B296
	pop	di	;@0B297
	pop	si	;@0B298
	ret	;@0B299

; COPY_EXPORT_NAME: copy the counted name SI to the buffer at 562h; SI is in the .DEF name pool, or is a
; global name-entry handle when BL has 80h (a resolved export, EX_NAME_ENTRY). Upper case when DX is not
; zero (every call of ADD_RESIDENT_NAME/ADD_NONRESIDENT_NAME passes 0). CX = its length with the count byte.
COPY_EXPORT_NAME:	test	bl, 80h	;@0B29A
	jne	@@5	;@0B29D
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]	;@0B29F
@@1:	xor	cx, cx	;@0B2A3
	mov	cl, byte ptr es:[si]	;@0B2A5
	inc	cl	;@0B2A8
	push	cx	;@0B2AA
	mov	di, 562h	;@0B2AB
	push	ds	;@0B2AE
	push	ds	;@0B2AF
	push	es	;@0B2B0
	pop	ds	;@0B2B1
	pop	es	;@0B2B2
	lodsb	;@0B2B3
	stosb	;@0B2B4
@@2:	dec	cx	;@0B2B5
	jcxz	@@4	;@0B2B6
	lodsb	;@0B2B8
	or	dx, dx	;@0B2B9
	je	@@3	;@0B2BB
	cmp	al, 61h	;@0B2BD
	jb	@@3	;@0B2BF
	cmp	al, 7Ah	;@0B2C1
	ja	@@3	;@0B2C3
	sub	al, 20h	;@0B2C5
@@3:	stosb	;@0B2C7
	jmp	@@2	;@0B2C8
@@4:	pop	ds	;@0B2CA
	pop	cx	;@0B2CB
	ret	;@0B2CC
@@5:	push	si	;@0B2CD
	and	si, 3	;@0B2CE
	shl	si, 1	;@0B2D1
	shl	si, 1	;@0B2D3
	shl	si, 1	;@0B2D5
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]	;@0B2D7
	pop	si	;@0B2DB
	inc	si	;@0B2DC
	inc	si	;@0B2DD
	jmp	@@1	;@0B2DE

; WRITE_NE_RESIDENT_NAMES, WRITE_NE_NONRESIDENT_NAMES, WRITE_NE_ENTRY_TABLE: write each table
; at its offset (6C3h, 6C9h from the file's start, 6A1h).
WRITE_NE_RESIDENT_NAMES:	push	si	;@0B2E0
	push	bx	;@0B2E1
	push	cx	;@0B2E2
	push	dx	;@0B2E3
	xor	si, si	;@0B2E4
	mov	cx, word ptr ds:[RESIDENT_NAMES_SIZE]	;@0B2E6
	mov	ax, word ptr ds:[NE_HEADER_OFFSET]	;@0B2EA
	add	ax, word ptr ds:[NE_RESIDENT_NAMES_OFFSET]	;@0B2ED
	xor	dx, dx	;@0B2F1
	mov	bx, 7E0h	;@0B2F3
	call	IMAGE_WRITE_FAR	;@0B2F6
	pop	dx	;@0B2F9
	pop	cx	;@0B2FA
	pop	bx	;@0B2FB
	pop	si	;@0B2FC
	ret	;@0B2FD
; WRITE_NE_NONRESIDENT_NAMES: write the non-resident names table at its place in the file.
WRITE_NE_NONRESIDENT_NAMES:	push	si	;@0B2FE
	push	bx	;@0B2FF
	push	cx	;@0B300
	push	dx	;@0B301
	xor	si, si	;@0B302
	mov	cx, word ptr ds:[NONRESIDENT_NAMES_SIZE]	;@0B304
	mov	ax, word ptr ds:[NE_NONRES_NAMES_OFFSET]	;@0B308
	xor	dx, dx	;@0B30B
	mov	bx, 7E8h	;@0B30D
	call	IMAGE_WRITE_FAR	;@0B310
	pop	dx	;@0B313
	pop	cx	;@0B314
	pop	bx	;@0B315
	pop	si	;@0B316
	ret	;@0B317
; WRITE_NE_ENTRY_TABLE: write the entry table at its place in the NE header.
WRITE_NE_ENTRY_TABLE:	push	si	;@0B318
	push	bx	;@0B319
	push	cx	;@0B31A
	push	dx	;@0B31B
	xor	si, si	;@0B31C
	mov	cx, word ptr ds:[ENTRY_TABLE_SIZE]	;@0B31E
	mov	ax, word ptr ds:[NE_HEADER_OFFSET]	;@0B322
	add	ax, word ptr ds:[NE_ENTRY_TABLE_OFFSET]	;@0B325
	xor	dx, dx	;@0B329
	mov	bx, 7D8h	;@0B32B
	call	IMAGE_WRITE_FAR	;@0B32E
	pop	dx	;@0B331
	pop	cx	;@0B332
	pop	bx	;@0B333
	pop	si	;@0B334
	ret	;@0B335

; GET_HEAP_STACK_SIZE: the .DEF file's HEAPSIZE (AX) and STACKSIZE (BX).
GET_HEAP_STACK_SIZE:	mov	ax, word ptr ds:[DEF_HEAP_SIZE]	;@0B336
	mov	bx, word ptr ds:[DEF_STACK_SIZE]	;@0B339
	ret	;@0B33D

; FIND_SEGMENT_BY_NAMES: find the segment entry whose name and class entries are BX and CX;
; carry when there is none.
FIND_SEGMENT_BY_NAMES:	xor	si, si	;@0B33E
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0B340
	jmp	short @@3	;@0B344
@@1:	cmp	bx, word ptr es:[si]	;@0B346
	jne	@@2	;@0B349
	cmp	cx, word ptr es:[si+SD_CLASS]	;@0B34B
	je	@@4	;@0B34F
@@2:	add	si, 0Ah	;@0B351
@@3:	cmp	si, word ptr ds:[SEGDEF_TABLE_END]	;@0B354
	jb	@@1	;@0B358
	stc	;@0B35A
	jmp	short @@5	;@0B35B
@@4:	clc	;@0B35D
@@5:	ret	;@0B35E

; SET_FLAG_IF: when the attribute AX is given (CX), set (DX has it) or clear the flag SI in BX.
SET_FLAG_IF:	test	cx, ax	;@0B35F
	je	@@2	;@0B361
	test	dx, ax	;@0B363
	jne	@@1	;@0B365
	not	si	;@0B367
	and	bx, si	;@0B369
	jmp	short @@2	;@0B36B
@@1:	or	bx, si	;@0B36D
@@2:	ret	;@0B36F

; ATTRIBUTES_TO_FLAGS: apply the SEGMENTS attributes given in CX (groups, DSEG_ATTR_MASK) with values DX
; (DSEG_ATTR_VALUE) to the NE flag byte AL, set or clear, and return it in AL: 80h MOVABLE/FIXED (1),
; 2 SHARED/NONSHARED (2), 1 PRELOAD/LOADONCALL (4), 100h DISCARDABLE/NONDISCARDABLE (10h and 1, applied
; last, so NONDISCARDABLE also clears movable). Groups 4 (EXECUTEONLY/EXECUTEREAD), 8 (IOPL) and 40h
; (READONLY/READWRITE) are not applied.
ATTRIBUTES_TO_FLAGS:	push	bx	;@0B370
	push	si	;@0B371
	xor	bx, bx	;@0B372
	mov	bl, al	;@0B374
	mov	ax, 80h	;@0B376
	mov	si, 1	;@0B379
	call	SET_FLAG_IF	;@0B37C
	mov	ax, 2	;@0B37F
	mov	si, 2	;@0B382
	call	SET_FLAG_IF	;@0B385
	mov	ax, 1	;@0B388
	mov	si, 4	;@0B38B
	call	SET_FLAG_IF	;@0B38E
	mov	ax, 100h	;@0B391
	mov	si, 10h	;@0B394
	call	SET_FLAG_IF	;@0B397
	mov	ax, 100h	;@0B39A
	mov	si, 1	;@0B39D
	call	SET_FLAG_IF	;@0B3A0
	mov	al, bl	;@0B3A3
	pop	si	;@0B3A5
	pop	bx	;@0B3A6
	ret	;@0B3A7

; APPLY_DEF_ATTRIBUTES: OR into every frame's NE flags (GE_NE_FLAGS) the attributes of the .DEF file's
; CODE (0B48Eh, code frames) or DATA (0B492h, the others) statement; then, for each SEGMENTS entry, find
; its segment by name and class (CODE when none, FIND_SEGMENT_BY_NAMES) and set or clear its frame's
; flags through ATTRIBUTES_TO_FLAGS.
APPLY_DEF_ATTRIBUTES:	push	di	;@0B3A8
	push	si	;@0B3A9
	push	bx	;@0B3AA
	push	cx	;@0B3AB
	push	dx	;@0B3AC
	mov	ax, word ptr ds:[CODE_ATTRIBUTES]	;@0B3AD
	or	ax, word ptr ds:[DATA_ATTRIBUTES]	;@0B3B0
	je	@@10	;@0B3B4
	xor	di, di	;@0B3B6
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0B3B8
	jmp	short @@9	;@0B3BC
@@1:	mov	si, word ptr ds:[CODE_ATTRIBUTES]	;@0B3BE
	cmp	byte ptr es:[di+GE_KIND], 1	;@0B3C2
	je	@@2	;@0B3C7
	mov	si, word ptr ds:[DATA_ATTRIBUTES]	;@0B3C9
@@2:	test	si, 80h	;@0B3CD
	je	@@3	;@0B3D1
	or	byte ptr es:[di+GE_NE_FLAGS], 1	;@0B3D3
@@3:	test	si, 2	;@0B3D8
	je	@@4	;@0B3DC
	or	byte ptr es:[di+GE_NE_FLAGS], 2	;@0B3DE
@@4:	test	si, 20h	;@0B3E3
	jne	@@5	;@0B3E7
	test	si, 10h	;@0B3E9
	je	@@5	;@0B3ED
	or	byte ptr es:[di+GE_NE_FLAGS], 2	;@0B3EF
@@5:	test	si, 1	;@0B3F4
	je	@@6	;@0B3F8
	or	byte ptr es:[di+GE_NE_FLAGS], 4	;@0B3FA
@@6:	test	si, 4	;@0B3FF
	je	@@7	;@0B403
	or	byte ptr es:[di+GE_NE_FLAGS], 8	;@0B405
@@7:	test	si, 100h	;@0B40A
	je	@@8	;@0B40E
	or	byte ptr es:[di+GE_NE_FLAGS], 10h	;@0B410
	or	byte ptr es:[di+GE_NE_FLAGS], 1	;@0B415
@@8:	add	di, 14h	;@0B41A
@@9:	cmp	di, word ptr ds:[GROUP_TABLE_END]	;@0B41D
	jb	@@1	;@0B421
@@10:	mov	al, byte ptr ds:[HASH_LOOKUP_MODE]	;@0B423
	push	ax	;@0B426
	mov	byte ptr ds:[HASH_LOOKUP_MODE], 2	;@0B427
	mov	di, word ptr ds:[DEF_SEGMENT_LIST]	;@0B42C
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B430
	jmp	short @@14	;@0B434
@@11:	mov	si, word ptr es:[di+DSEG_NAME]	;@0B436
	push	word ptr es:[di+DSEG_ATTR_MASK]	;@0B43A
	push	word ptr es:[di+DSEG_ATTR_VALUE]	;@0B43E
	push	word ptr es:[di+DSEG_CLASS]	;@0B442
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]	;@0B446
	mov	ah, 80h	;@0B44A
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0B44C
	call	HASH_NAME	;@0B450
	pop	si	;@0B453
	push	bx	;@0B454
	mov	bx, word ptr ds:[CODE_NAME]	;@0B455
	cmp	si, 0	;@0B459
	je	@@12	;@0B45C
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]	;@0B45E
	mov	ah, 80h	;@0B462
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0B464
	call	HASH_NAME	;@0B468
@@12:	mov	cx, bx	;@0B46B
	pop	bx	;@0B46D
	call	FIND_SEGMENT_BY_NAMES	;@0B46E
	pop	dx	;@0B471
	pop	cx	;@0B472
	jb	@@13	;@0B473
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0B475
	mov	si, word ptr es:[si]	;@0B479
	cmp	si, -1	;@0B47C
	je	@@13	;@0B47F
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0B481
	mov	al, byte ptr es:[si+GE_NE_FLAGS]	;@0B485
	call	ATTRIBUTES_TO_FLAGS	;@0B489
	mov	byte ptr es:[si+GE_NE_FLAGS], al	;@0B48C
@@13:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B490
	mov	di, word ptr es:[di]	;@0B494
@@14:	or	di, di	;@0B497
	jne	@@11	;@0B499
	pop	ax	;@0B49B
	mov	byte ptr ds:[HASH_LOOKUP_MODE], al	;@0B49C
	pop	dx	;@0B49F
	pop	cx	;@0B4A0
	pop	bx	;@0B4A1
	pop	si	;@0B4A2
	pop	di	;@0B4A3
	ret	;@0B4A4

; ASSIGN_ORDINALS: number the exports the .DEF file gave no ordinal (76A6h of the 76A4h
; exports have none): all in order when none has one, else in the free ordinals.
ASSIGN_ORDINALS:	push	bp	;@0B4A5
	mov	bp, sp	;@0B4A6
	lea	sp, [bp-2]	;@0B4A8
	push	ax	;@0B4AB
	push	si	;@0B4AC
	push	cx	;@0B4AD
	cmp	word ptr ds:[UNNUMBERED_EXPORT_COUNT], 0	;@0B4AE
	jne	@@2	;@0B4B3
@@1:	pop	cx	;@0B4B5
	pop	si	;@0B4B6
	pop	ax	;@0B4B7
	mov	sp, bp	;@0B4B8
	pop	bp	;@0B4BA
	ret	;@0B4BB
@@2:	mov	ax, word ptr ds:[EXPORT_COUNT]	;@0B4BC
	sub	ax, word ptr ds:[UNNUMBERED_EXPORT_COUNT]	;@0B4BF
	jne	@@6	;@0B4C3
	mov	si, word ptr ds:[EXPORT_LIST]	;@0B4C5
	mov	cx, 1	;@0B4C9
	jmp	short @@5	;@0B4CC
@@3:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B4CE
	cmp	word ptr es:[si+EX_ORDINAL], -1	;@0B4D2
	je	@@4	;@0B4D7
	mov	word ptr es:[si+EX_ORDINAL], cx	;@0B4D9
	inc	cx	;@0B4DD
@@4:	mov	si, word ptr es:[si]	;@0B4DE
@@5:	or	si, si	;@0B4E1
	jne	@@3	;@0B4E3
	jmp	@@1	;@0B4E5
@@6:	mov	di, 7F4h	;@0B4E7
	call	NEW_POOL	;@0B4EA
	mov	cx, 1	;@0B4ED
	mov	si, word ptr ds:[EXPORT_LIST]	;@0B4F0
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B4F4
	jmp	short @@9	;@0B4F8
@@7:	test	byte ptr es:[si+EX_FLAGS], 8	;@0B4FA
	je	@@8	;@0B4FF
	mov	ax, word ptr es:[si+EX_ORDINAL]	;@0B501
	cmp	ax, 0FFFFh	;@0B505
	je	@@8	;@0B508
	cmp	ax, cx	;@0B50A
	jb	@@8	;@0B50C
	mov	cx, ax	;@0B50E
@@8:	mov	si, word ptr es:[si]	;@0B510
@@9:	or	si, si	;@0B513
	jne	@@7	;@0B515
	add	cx, word ptr ds:[UNNUMBERED_EXPORT_COUNT]	;@0B517
	add	cx, 8	;@0B51B
	shr	cx, 1	;@0B51E
	shr	cx, 1	;@0B520
	shr	cx, 1	;@0B522
	mov	di, cx	;@0B524
	push	di	;@0B526
	mov	di, 7F4h	;@0B527
	call	POOL_ALLOC	;@0B52A
	jae	@@10	;@0B52D
	call	TABLE_OVERFLOW	;@0B52F
@@10:	mov	word ptr [bp+AO_ORDINAL_BITMAP], di	;@0B532
	xor	al, al	;@0B535
	cld	;@0B537
	rep stosb	;@0B538
	mov	di, word ptr [bp+AO_ORDINAL_BITMAP]	;@0B53A
	mov	si, word ptr ds:[EXPORT_LIST]	;@0B53D
	jmp	short @@14	;@0B541
@@11:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B543
	test	byte ptr es:[si+EX_FLAGS], 8	;@0B547
	je	@@13	;@0B54C
	mov	ax, word ptr es:[si+EX_ORDINAL]	;@0B54E
	cmp	ax, 0FFFFh	;@0B552
	je	@@13	;@0B555
	dec	ax	;@0B557
	mov	es, word ptr ds:[EXPORT_LIST_SEG]	;@0B558
	mov	di, word ptr [bp+AO_ORDINAL_BITMAP]	;@0B55C
	mov	cx, word ptr ds:[EXPORT_LIST_END]	;@0B55F
	call	TEST_ORDINAL_BIT	;@0B563
	jne	@@18	;@0B566
	call	SET_ORDINAL_BIT	;@0B568
@@12:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B56B
@@13:	mov	si, word ptr es:[si]	;@0B56F
@@14:	or	si, si	;@0B572
	jne	@@11	;@0B574
	mov	si, word ptr ds:[EXPORT_LIST]	;@0B576
	jmp	short @@17	;@0B57A
@@15:	test	byte ptr es:[si+EX_FLAGS], 8	;@0B57C
	jne	@@16	;@0B581
	cmp	word ptr es:[si+EX_ORDINAL], -1	;@0B583
	je	@@16	;@0B588
	mov	es, word ptr ds:[EXPORT_LIST_SEG]	;@0B58A
	mov	di, word ptr [bp+AO_ORDINAL_BITMAP]	;@0B58E
	mov	cx, word ptr ds:[EXPORT_LIST_END]	;@0B591
	call	FIND_FREE_ORDINAL	;@0B595
	cmp	ax, 0FFFFh	;@0B598
	je	@@19	;@0B59B
	call	SET_ORDINAL_BIT	;@0B59D
	inc	ax	;@0B5A0
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B5A1
	mov	word ptr es:[si+EX_ORDINAL], ax	;@0B5A5
@@16:	mov	si, word ptr es:[si]	;@0B5A9
@@17:	or	si, si	;@0B5AC
	jne	@@15	;@0B5AE
	jmp	@@1	;@0B5B0
@@18:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B5B3
	push	word ptr es:[si+EX_ORDINAL]	;@0B5B7
	call	DUPLICATE_ORDINAL	;@0B5BB
	jmp	@@12	;@0B5BE
@@19:	mov	ax, 8	;@0B5C0
	call	INTERNAL_ERROR	;@0B5C3

; DUPLICATE_ORDINAL: two exports with one ordinal.
DUPLICATE_ORDINAL:	push	bp	;@0B5C6
	mov	bp, sp	;@0B5C7
	push	ax	;@0B5C9
	push	bx	;@0B5CA
	push	cx	;@0B5CB
	push	dx	;@0B5CC
	push	si	;@0B5CD
	push	di	;@0B5CE
	push	word ptr [bp+DO_ORDINAL]	;@0B5CF
	mov	ax, 2	;@0B5D2
	push	ax	;@0B5D5
	mov	ax, M_DUPLICATE_ORDINAL	;@0B5D6
	push	ax	;@0B5D9
	call	WARNING	;@0B5DA
	pop	di	;@0B5DD
	pop	si	;@0B5DE
	pop	dx	;@0B5DF
	pop	cx	;@0B5E0
	pop	bx	;@0B5E1
	pop	ax	;@0B5E2
	mov	sp, bp	;@0B5E3
	pop	bp	;@0B5E5
	ret	2	;@0B5E6

; ORDINAL_BELOW: carry when export SI's ordinal is not above export DI's.
ORDINAL_BELOW:	push	bx	;@0B5E9
	push	ax	;@0B5EA
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B5EB
	mov	bx, word ptr es:[si+EX_ORDINAL]	;@0B5EF
	cmp	bx, word ptr es:[di+EX_ORDINAL]	;@0B5F3
	jg	@@1	;@0B5F7
	stc	;@0B5F9
	jmp	short @@2	;@0B5FA
@@1:	clc	;@0B5FC
@@2:	lahf	;@0B5FD
	mov	es, word ptr ds:[EXPORT_LIST_SEG]	;@0B5FE
	sahf	;@0B602
	pop	ax	;@0B603
	pop	bx	;@0B604
	ret	;@0B605

; BIT_ADDRESS, SET_ORDINAL_BIT, TEST_ORDINAL_BIT, FIND_FREE_ORDINAL: the bitmap of used ordinals at ES:DI,
; bit AX (high bit first) for ordinal AX+1. BIT_ADDRESS: DI += AX/8, CX = AX mod 8 (AX changed).
BIT_ADDRESS:	push	dx	;@0B606
	mov	cx, ax	;@0B607
	shr	ax, 1	;@0B609
	shr	ax, 1	;@0B60B
	shr	ax, 1	;@0B60D
	mov	dx, ax	;@0B60F
	shl	ax, 1	;@0B611
	shl	ax, 1	;@0B613
	shl	ax, 1	;@0B615
	sub	cx, ax	;@0B617
	add	di, dx	;@0B619
	pop	dx	;@0B61B
	ret	;@0B61C
; SET_ORDINAL_BIT: set bit AX of the bitmap (ordinal AX+1 used).
SET_ORDINAL_BIT:	push	ax	;@0B61D
	push	cx	;@0B61E
	push	di	;@0B61F
	call	BIT_ADDRESS	;@0B620
	mov	al, 80h	;@0B623
	shr	al, cl	;@0B625
	or	byte ptr es:[di], al	;@0B627
	pop	di	;@0B62A
	pop	cx	;@0B62B
	pop	ax	;@0B62C
	ret	;@0B62D
; TEST_ORDINAL_BIT: zero flag clear when bit AX (ordinal AX+1) is set.
TEST_ORDINAL_BIT:	push	ax	;@0B62E
	push	cx	;@0B62F
	push	di	;@0B630
	call	BIT_ADDRESS	;@0B631
	mov	al, 80h	;@0B634
	shr	al, cl	;@0B636
	test	byte ptr es:[di], al	;@0B638
	pop	di	;@0B63B
	pop	cx	;@0B63C
	pop	ax	;@0B63D
	ret	;@0B63E
; FIND_FREE_ORDINAL: AX = the first clear bit in the bitmap at ES:DI (CX bytes), that is the first unused
; ordinal minus 1, or FFFFh when all are set.
FIND_FREE_ORDINAL:	push	es	;@0B63F
	push	di	;@0B640
	push	bx	;@0B641
	push	cx	;@0B642
	push	cx	;@0B643
	mov	al, 0FFh	;@0B644
	cld	;@0B646
	repe scasb	;@0B647
	je	@@2	;@0B649
	pop	bx	;@0B64B
	sub	bx, cx	;@0B64C
	dec	bx	;@0B64E
	shl	bx, 1	;@0B64F
	shl	bx, 1	;@0B651
	shl	bx, 1	;@0B653
	mov	al, byte ptr es:[di-1]	;@0B655
	xor	cx, cx	;@0B659
@@1:	shl	al, 1	;@0B65B
	jae	@@3	;@0B65D
	inc	cx	;@0B65F
	jmp	@@1	;@0B660
@@2:	add	sp, 2	;@0B662
	mov	ax, 0FFFFh	;@0B665
	jmp	short @@4	;@0B668
@@3:	add	bx, cx	;@0B66A
	mov	ax, bx	;@0B66C
@@4:	pop	cx	;@0B66E
	pop	bx	;@0B66F
	pop	di	;@0B670
	pop	es	;@0B671
	ret	;@0B672

; FIND_ENTRY: the entry-table ordinal of the address CX in the segment ES:BX, or FFFFh.
FIND_ENTRY:	push	bp	;@0B673
	mov	bp, sp	;@0B674
	lea	sp, [bp-0Ah]	;@0B676
	push	bx	;@0B679
	push	cx	;@0B67A
	push	dx	;@0B67B
	push	si	;@0B67C
	mov	ax, word ptr es:[bx+GE_NUMBER]	;@0B67D
	mov	word ptr [bp+FE_SEGMENT], ax	;@0B681
	mov	word ptr [bp+FE_OFFSET], cx	;@0B684
	xor	ax, ax	;@0B687
	mov	byte ptr [bp+FE_MOVABLE], al	;@0B689
	inc	ax	;@0B68C
	mov	word ptr [bp+FE_FIRST_ORDINAL], ax	;@0B68D
	test	byte ptr es:[bx+GE_NE_FLAGS], 1	;@0B690
	je	@@1	;@0B695
	dec	byte ptr [bp+FE_MOVABLE]	;@0B697
@@1:	mov	es, word ptr ds:[ENTRY_TABLE_SEG]	;@0B69A
	xor	si, si	;@0B69E
	mov	word ptr [bp+FE_BUNDLE], si	;@0B6A0
	cmp	byte ptr es:[si], 0	;@0B6A3
	je	@@4	;@0B6A7
@@2:	call	@@6	;@0B6A9
	jb	@@3	;@0B6AC
	call	@@11	;@0B6AE
	jae	@@5	;@0B6B1
@@3:	call	@@19	;@0B6B3
	jb	@@4	;@0B6B6
	jmp	@@2	;@0B6B8
@@4:	mov	ax, 0FFFFh	;@0B6BA
@@5:	pop	si	;@0B6BD
	pop	dx	;@0B6BE
	pop	cx	;@0B6BF
	pop	bx	;@0B6C0
	mov	sp, bp	;@0B6C1
	pop	bp	;@0B6C3
	ret	;@0B6C4
@@6:	cmp	byte ptr [bp+FE_MOVABLE], 0	;@0B6C5
	jne	@@8	;@0B6C9
	mov	si, word ptr [bp+FE_BUNDLE]	;@0B6CB
	xor	ax, ax	;@0B6CE
	mov	al, byte ptr es:[si+ET_SEGMENT]	;@0B6D0
	cmp	al, 0FFh	;@0B6D4
	je	@@9	;@0B6D6
	cmp	ax, word ptr [bp+FE_SEGMENT]	;@0B6D8
	jne	@@9	;@0B6DB
@@7:	clc	;@0B6DD
	jmp	short @@10	;@0B6DE
@@8:	cmp	byte ptr es:[si+ET_SEGMENT], 0FFh	;@0B6E0
	je	@@7	;@0B6E5
@@9:	stc	;@0B6E7
@@10:	ret	;@0B6E8
@@11:	mov	si, word ptr [bp+FE_BUNDLE]	;@0B6E9
	xor	cx, cx	;@0B6EC
	mov	cl, byte ptr es:[si]	;@0B6EE
	mov	dx, word ptr [bp+FE_OFFSET]	;@0B6F1
	cmp	byte ptr es:[si+ET_SEGMENT], 0FFh	;@0B6F4
	je	@@13	;@0B6F9
	add	si, 2	;@0B6FB
@@12:	cmp	word ptr es:[si+ET_FIXED_OFFSET], dx	;@0B6FE
	je	@@17	;@0B702
	add	si, 3	;@0B704
	dec	cx	;@0B707
	jne	@@12	;@0B708
	jmp	short @@16	;@0B70A
@@13:	add	si, 2	;@0B70C
	mov	ax, word ptr [bp+FE_SEGMENT]	;@0B70F
@@14:	cmp	byte ptr es:[si+ET_MOVABLE_SEGMENT], al	;@0B712
	jne	@@15	;@0B716
	cmp	word ptr es:[si+ET_MOVABLE_OFFSET], dx	;@0B718
	je	@@17	;@0B71C
@@15:	add	si, 6	;@0B71E
	dec	cx	;@0B721
	jne	@@14	;@0B722
@@16:	mov	ax, 0FFFFh	;@0B724
	stc	;@0B727
	jmp	short @@18	;@0B728
@@17:	mov	ax, word ptr [bp+FE_FIRST_ORDINAL]	;@0B72A
	mov	si, word ptr [bp+FE_BUNDLE]	;@0B72D
	xor	bx, bx	;@0B730
	mov	bl, byte ptr es:[si]	;@0B732
	add	ax, bx	;@0B735
	sub	ax, cx	;@0B737
	clc	;@0B739
@@18:	ret	;@0B73A
@@19:	mov	si, word ptr [bp+FE_BUNDLE]	;@0B73B
	xor	cx, cx	;@0B73E
	mov	cl, byte ptr es:[si]	;@0B740
	add	word ptr [bp+FE_FIRST_ORDINAL], cx	;@0B743
	mov	ax, 6	;@0B746
	cmp	byte ptr es:[si+ET_SEGMENT], 0FFh	;@0B749
	je	@@20	;@0B74E
	xor	ax, ax	;@0B750
	cmp	byte ptr es:[si+ET_SEGMENT], 0	;@0B752
	je	@@20	;@0B757
	mov	ax, 3	;@0B759
@@20:	mul	cx	;@0B75C
	add	si, 2	;@0B75E
	add	si, ax	;@0B761
	mov	word ptr [bp+FE_BUNDLE], si	;@0B763
	cmp	byte ptr es:[si], 0	;@0B766
	je	@@21	;@0B76A
	clc	;@0B76C
	jmp	short @@22	;@0B76D
@@21:	stc	;@0B76F
@@22:	ret	;@0B770

; PROCESS_DEF_IMPORTS: (a phase of LINK) for each import the .DEF file named (IMPORT_LIST,
; 76A2h): hash its names (6DDh, 6DFh) and enter it, with its ordinal (6E1h),
; through NEW_IMPORT.
PROCESS_DEF_IMPORTS:	push	bp	;@0B771
	mov	bp, sp	;@0B772
	push	di	;@0B774
	push	bx	;@0B775
	push	dx	;@0B776
	mov	di, word ptr ds:[IMPORT_LIST]	;@0B777
	jmp	@@4	;@0B77B
@@1:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B77E
	mov	si, word ptr es:[di+IM_MODULE]	;@0B782
	mov	dx, word ptr es:[di+IM_ORDINAL]	;@0B786
	mov	word ptr ds:[IMPORT_ORDINAL], dx	;@0B78A
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]	;@0B78E
	xor	ah, ah	;@0B792
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0B794
	call	HASH_NAME	;@0B798
	mov	word ptr ds:[IMPORT_MODULE_NAME], bx	;@0B79B
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B79F
	mov	si, word ptr es:[di+IM_ENTRY]	;@0B7A3
	or	si, si	;@0B7A7
	je	@@2	;@0B7A9
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]	;@0B7AB
	xor	ah, ah	;@0B7AF
	push	di	;@0B7B1
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0B7B2
	call	HASH_NAME	;@0B7B6
	pop	di	;@0B7B9
	mov	word ptr ds:[IMPORT_ENTRY_NAME], bx	;@0B7BA
@@2:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B7BE
	mov	si, word ptr es:[di+IM_INTERNAL]	;@0B7C2
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]	;@0B7C6
	xor	ax, ax	;@0B7CA
	cmp	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0	;@0B7CC
	je	@@3	;@0B7D1
	inc	ax	;@0B7D3
@@3:	push	word ptr ds:[CASE_SENSITIVE]	;@0B7D4
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@0B7D8
	push	di	;@0B7DB
	xor	ah, ah	;@0B7DC
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0B7DE
	call	HASH_NAME	;@0B7E2
	pop	di	;@0B7E5
	pop	ax	;@0B7E6
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@0B7E7
	mov	word ptr ds:[IMPORT_SYMBOL], bx	;@0B7EA
	mov	word ptr ds:[IMPORT_FLAGS], 0	;@0B7EE
	push	di	;@0B7F4
	call	NEW_IMPORT	;@0B7F5
	pop	di	;@0B7F8
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B7F9
	mov	di, word ptr es:[di]	;@0B7FD
@@4:	or	di, di	;@0B800
	je	@@5	;@0B802
	jmp	@@1	;@0B804
@@5:	pop	dx	;@0B807
	pop	bx	;@0B808
	pop	di	;@0B809
	mov	sp, bp	;@0B80A
	pop	bp	;@0B80C
	ret	;@0B80D

; NEW_IMPORT: add the 12-byte import record at 6DFh to the pool at 804h. The internal name IMPORT_SYMBOL
; gets a new imported symbol (SYF_IMPORTED, SY_IMPORT = the record) when it has none; an undefined external
; becomes imported (SYF_EXTERNAL cleared); a symbol already defined or imported is left as it is.
NEW_IMPORT:	push	bx	;@0B80E
	mov	di, 0Ch	;@0B80F
	push	di	;@0B812
	mov	di, 804h	;@0B813
	call	POOL_ALLOC	;@0B816
	jae	@@1	;@0B819
	call	TABLE_OVERFLOW	;@0B81B
@@1:	push	di	;@0B81E
	mov	si, 6DFh	;@0B81F
	mov	cx, 0Ch	;@0B822
	shr	cx, 1	;@0B825
	rep movsw	;@0B827
	rcl	cx, 1	;@0B829
	rep movsb	;@0B82B
	mov	bx, word ptr ds:[IMPORT_SYMBOL]	;@0B82D
	push	bx	;@0B831
	and	bx, 3	;@0B832
	shl	bx, 1	;@0B835
	shl	bx, 1	;@0B837
	shl	bx, 1	;@0B839
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@0B83B
	pop	bx	;@0B83F
	cmp	word ptr es:[bx], -1	;@0B840
	jne	@@2	;@0B844
	call	ALLOC_SYMBOL	;@0B846
	mov	word ptr es:[di], 0	;@0B849
	pop	word ptr es:[di+SY_IMPORT]	;@0B84E
	mov	word ptr es:[di+SY_NAME], bx	;@0B852
	mov	byte ptr es:[di+SY_FLAGS], 20h	;@0B856
	push	bx	;@0B85B
	and	bx, 3	;@0B85C
	shl	bx, 1	;@0B85F
	shl	bx, 1	;@0B861
	shl	bx, 1	;@0B863
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@0B865
	pop	bx	;@0B869
	mov	word ptr es:[bx], di	;@0B86A
	jmp	short @@3	;@0B86D
@@2:	mov	di, word ptr es:[bx]	;@0B86F
	push	di	;@0B872
	and	di, 3	;@0B873
	shl	di, 1	;@0B876
	shl	di, 1	;@0B878
	shl	di, 1	;@0B87A
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@0B87C
	pop	di	;@0B880
	test	byte ptr es:[di+SY_FLAGS], 10h	;@0B881
	je	@@4	;@0B886
	pop	word ptr es:[di+SY_IMPORT]	;@0B888
	or	byte ptr es:[di+SY_FLAGS], 20h	;@0B88C
	and	byte ptr es:[di+SY_FLAGS], 0EFh	;@0B891
@@3:	pop	bx	;@0B896
	ret	;@0B897
@@4:	add	sp, 2	;@0B898
	jmp	@@3	;@0B89B

; GET_PROGRAM_KIND: AL = the kind of program the .DEF file makes (76AAh).
GET_PROGRAM_KIND:	mov	al, byte ptr ds:[DEF_APP_TYPE]	;@0B89D
	ret	;@0B8A0
	db	3Bh, 0F7h, 0C3h	;@0B8A1

; NEW_EXPORT: a cleared 10-byte export record in the pool at 7660h, added to the end of the
; export list (76A0h, its tail 76ADh).
NEW_EXPORT:	push	ax	;@0B8A4
	push	cx	;@0B8A5
	push	si	;@0B8A6
	mov	di, 0Ah	;@0B8A7
	push	di	;@0B8AA
	mov	di, 0B460h	;@0B8AB
	call	POOL_ALLOC	;@0B8AE
	jae	@@1	;@0B8B1
	call	TABLE_OVERFLOW	;@0B8B3
@@1:	push	di	;@0B8B6
	mov	cx, 5	;@0B8B7
	xor	ax, ax	;@0B8BA
	rep stosw	;@0B8BC
	pop	di	;@0B8BE
	mov	si, word ptr ds:[EXPORT_LIST_TAIL]	;@0B8BF
	and	si, si	;@0B8C3
	jne	@@2	;@0B8C5
	mov	word ptr ds:[EXPORT_LIST], di	;@0B8C7
	jmp	short @@3	;@0B8CB
@@2:	mov	word ptr es:[si], di	;@0B8CD
@@3:	mov	word ptr ds:[EXPORT_LIST_TAIL], di	;@0B8D0
	pop	si	;@0B8D4
	pop	cx	;@0B8D5
	pop	ax	;@0B8D6
	ret	;@0B8D7

; FIND_DUPLICATE_EXPORT, FIND_DUPLICATE_IMPORT: look the new export's names (7672h, 7674h)
; or import's name (767Ch) up in their lists; AX = the error (3Eh, 3Fh, 40h) when found, else 0.
FIND_DUPLICATE_EXPORT:	push	bx	;@0B8D8
	push	si	;@0B8D9
	mov	si, word ptr ds:[EXPORT_LIST]	;@0B8DA
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B8DE
	jmp	short @@2	;@0B8E2
@@1:	mov	ax, 3Fh	;@0B8E4
	mov	bx, word ptr es:[si+EX_INTERNAL]	;@0B8E7
	cmp	bx, word ptr ds:[NEW_EXPORT_INTERNAL]	;@0B8EB
	je	@@3	;@0B8EF
	mov	ax, 3Eh	;@0B8F1
	mov	bx, word ptr es:[si+EX_NAME]	;@0B8F4
	cmp	bx, word ptr ds:[NEW_EXPORT_NAME]	;@0B8F8
	je	@@3	;@0B8FC
	mov	si, word ptr es:[si]	;@0B8FE
@@2:	or	si, si	;@0B901
	jne	@@1	;@0B903
	xor	ax, ax	;@0B905
@@3:	pop	si	;@0B907
	pop	bx	;@0B908
	ret	;@0B909
; FIND_DUPLICATE_IMPORT: AX = 40h when an import with the internal name [IMPORT_INTERNAL_NAME] is already listed, else 0.
FIND_DUPLICATE_IMPORT:	push	bx	;@0B90A
	push	si	;@0B90B
	mov	si, word ptr ds:[IMPORT_LIST]	;@0B90C
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B910
	jmp	short @@2	;@0B914
@@1:	mov	ax, 40h	;@0B916
	mov	bx, word ptr es:[si+IM_INTERNAL]	;@0B919
	cmp	bx, word ptr ds:[IMPORT_INTERNAL_NAME]	;@0B91D
	je	@@3	;@0B921
	mov	si, word ptr es:[si]	;@0B923
@@2:	or	si, si	;@0B926
	jne	@@1	;@0B928
	xor	ax, ax	;@0B92A
@@3:	pop	si	;@0B92C
	pop	bx	;@0B92D
	ret	;@0B92E

; READ_DEF_OR_DEFAULTS: (start-up) the .DEF file step. Clear the .DEF state (0B48Ah, 21h bytes) and set
; PROTMODE_FLAG. Windows output without a .DEF file takes defaults (CODE_ATTRIBUTES 181h; DATA_ATTRIBUTES
; 81h and NE_PROGRAM_FLAGS 2, or for a DLL 3 and 8001h; heap 1000h, stack 1400h) with the warning
; M_NO_DEF_FILE. DOS output returns at once without a .DEF file, and sets NE_PROGRAM_FLAGS 2 with one.
; Then DEF_INIT, read the .DEF file named by DEF_FILE_LIST, if any, with READ_DEF_FILE (an error is
; FATAL, with the file name and line), DEF_FILL_DEFAULTS, and fill the hash table at 527Ah with FFFFh (formerly DEF_DEFAULTS).
READ_DEF_OR_DEFAULTS:	push	ds	;@0B92F
	pop	es	;@0B930
	mov	di, 0B48Ah	;@0B931
	mov	cx, 21h	;@0B934
	xor	ax, ax	;@0B937
	rep stosb	;@0B939
	mov	byte ptr ds:[PROTMODE_FLAG], 1	;@0B93B
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0B940
	jne	@@3	;@0B945
	cmp	word ptr ds:[DEF_FILE_LIST], 0	;@0B947
	jne	@@4	;@0B94C
	mov	word ptr ds:[CODE_ATTRIBUTES], 181h	;@0B94E
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0B954
	je	@@1	;@0B959
	mov	word ptr ds:[DATA_ATTRIBUTES], 81h	;@0B95B
	mov	word ptr ds:[NE_PROGRAM_FLAGS], 2	;@0B961
	jmp	short @@2	;@0B967
@@1:	mov	word ptr ds:[DATA_ATTRIBUTES], 3	;@0B969
	mov	word ptr ds:[NE_PROGRAM_FLAGS], 8001h	;@0B96F
@@2:	mov	word ptr ds:[DEF_HEAP_SIZE], 1000h	;@0B975
	mov	word ptr ds:[DEF_STACK_SIZE], 1400h	;@0B97B
	xor	ax, ax	;@0B981
	push	ax	;@0B983
	mov	ax, M_NO_DEF_FILE	;@0B984
	push	ax	;@0B987
	call	WARNING	;@0B988
	jmp	short @@4	;@0B98B
@@3:	cmp	word ptr ds:[DEF_FILE_LIST], 0	;@0B98D
	je	@@6	;@0B992
	mov	word ptr ds:[NE_PROGRAM_FLAGS], 2	;@0B994
@@4:	call	DEF_INIT	;@0B99A
	mov	dx, word ptr ds:[DEF_FILE_LIST]	;@0B99D
	and	dx, dx	;@0B9A1
	je	@@5	;@0B9A3
	push	ds	;@0B9A5
	add	dx, 2	;@0B9A6
	mov	ax, 3D00h	;@0B9A9
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0B9AC
	mov	ds, word ptr [bx]	;@0B9B0
	call	OPEN_FILE	;@0B9B2
	pop	ds	;@0B9B5
	mov	bx, ax	;@0B9B6
	push	bx	;@0B9B8
	call	READ_DEF_FILE	;@0B9B9
	pop	dx	;@0B9BC
	push	ax	;@0B9BD
	push	bx	;@0B9BE
	mov	bx, dx	;@0B9BF
	call	CLOSE_FILE	;@0B9C1
	pop	bx	;@0B9C4
	pop	ax	;@0B9C5
	and	ax, ax	;@0B9C6
	jne	@@7	;@0B9C8
@@5:	call	DEF_FILL_DEFAULTS	;@0B9CA
	push	ds	;@0B9CD
	pop	es	;@0B9CE
	mov	di, 527Ah	;@0B9CF
	mov	cx, 4000h	;@0B9D2
	shr	cx, 1	;@0B9D5
	mov	ax, 0FFFFh	;@0B9D7
	rep stosw	;@0B9DA
@@6:	ret	;@0B9DC
@@7:	push	cx	;@0B9DD
	mov	si, word ptr ds:[DEF_FILE_LIST]	;@0B9DE
	add	si, 2	;@0B9E2
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0B9E5
	mov	ds, word ptr [bx]	;@0B9E9
	push	ds	;@0B9EB
	push	si	;@0B9EC
	mov	ds, word ptr cs:DATA_SEGMENT	;@0B9ED
	mov	bx, 6	;@0B9F2
	push	bx	;@0B9F5
	push	ax	;@0B9F6
	call	FATAL	;@0B9F7

; RESOLVE_EXPORTS: (a phase of LINK, NE output) find each export's symbol: unless EX_FLAGS already
; has 80h (EXPDEF), hash its entry name and look up its internal name (case per CASE_SENSITIVE_EXPORTS);
; store EX_SYMBOL and EX_NAME_ENTRY, set EX_FLAGS 80h, mark the symbol exported and referenced (81h), and
; make a not yet needed library module (MD_LINK_ORDER 1) linked (0). An internal name with no symbol
; gets the warning M_EXPORT_NOT_PUBLIC; it, and a second export of one symbol, are dropped (EX_ORDINAL
; FFFFh) (formerly EXPORT_NON_PUBLIC).
RESOLVE_EXPORTS:	mov	di, word ptr ds:[EXPORT_LIST]	;@0B9FA
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B9FE
	jmp	@@6	;@0BA02
@@1:	mov	dl, byte ptr es:[di+EX_FLAGS]	;@0BA05
	mov	bx, word ptr es:[di+EX_INTERNAL]	;@0BA09
	mov	cx, word ptr es:[di+EX_NAME]	;@0BA0D
	test	dl, 80h	;@0BA11
	jne	@@3	;@0BA14
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]	;@0BA16
	mov	si, cx	;@0BA1A
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0BA1C
	xor	ax, ax	;@0BA20
	cmp	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0	;@0BA22
	je	@@2	;@0BA27
	inc	ax	;@0BA29
@@2:	push	word ptr ds:[CASE_SENSITIVE]	;@0BA2A
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@0BA2E
	push	bx	;@0BA31
	xor	ah, ah	;@0BA32
	call	HASH_NAME	;@0BA34
	pop	si	;@0BA37
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]	;@0BA38
	push	bx	;@0BA3C
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0BA3D
	xor	ah, ah	;@0BA41
	mov	byte ptr ds:[HASH_LOOKUP_MODE], 2	;@0BA43
	push	si	;@0BA48
	call	HASH_NAME	;@0BA49
	pop	si	;@0BA4C
	pop	cx	;@0BA4D
	pop	ax	;@0BA4E
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@0BA4F
	mov	byte ptr ds:[HASH_LOOKUP_MODE], 0FFh	;@0BA52
	jb	@@8	;@0BA57
	mov	bx, word ptr es:[bx]	;@0BA59
@@3:	cmp	bx, -1	;@0BA5C
	je	@@8	;@0BA5F
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0BA61
	mov	word ptr es:[di+EX_SYMBOL], bx	;@0BA65
	mov	word ptr es:[di+EX_NAME_ENTRY], cx	;@0BA69
	or	byte ptr es:[di+EX_FLAGS], 80h	;@0BA6D
	push	bx	;@0BA72
	and	bx, 3	;@0BA73
	shl	bx, 1	;@0BA76
	shl	bx, 1	;@0BA78
	shl	bx, 1	;@0BA7A
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@0BA7C
	pop	bx	;@0BA80
	test	byte ptr es:[bx+SY_FLAGS], 80h	;@0BA81
	jne	@@9	;@0BA86
	or	byte ptr es:[bx+SY_FLAGS], 81h	;@0BA88
	mov	bx, word ptr es:[bx+SY_MODULE]	;@0BA8D
	push	bx	;@0BA91
	and	bx, 3	;@0BA92
	shl	bx, 1	;@0BA95
	shl	bx, 1	;@0BA97
	shl	bx, 1	;@0BA99
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@0BA9B
	pop	bx	;@0BA9F
	cmp	word ptr es:[bx+MD_LINK_ORDER], 1	;@0BAA0
	jne	@@4	;@0BAA5
	dec	word ptr es:[bx+MD_LINK_ORDER]	;@0BAA7
@@4:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0BAAB
@@5:	mov	di, word ptr es:[di]	;@0BAAF
@@6:	or	di, di	;@0BAB2
	je	@@7	;@0BAB4
	jmp	@@1	;@0BAB6
@@7:	ret	;@0BAB9
@@8:	push	ax	;@0BABA
	push	bx	;@0BABB
	push	cx	;@0BABC
	push	dx	;@0BABD
	push	si	;@0BABE
	push	di	;@0BABF
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]	;@0BAC0
	push	ds	;@0BAC4
	mov	di, 28h	;@0BAC5
	push	di	;@0BAC8
	push	es	;@0BAC9
	push	si	;@0BACA
	call	PSTRING_TO_ASCIZ	;@0BACB
	push	ds	;@0BACE
	mov	si, 28h	;@0BACF
	push	si	;@0BAD2
	mov	ax, 4	;@0BAD3
	push	ax	;@0BAD6
	mov	ax, M_EXPORT_NOT_PUBLIC	;@0BAD7
	push	ax	;@0BADA
	call	WARNING	;@0BADB
	pop	di	;@0BADE
	pop	si	;@0BADF
	pop	dx	;@0BAE0
	pop	cx	;@0BAE1
	pop	bx	;@0BAE2
	pop	ax	;@0BAE3
@@9:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0BAE4
	mov	word ptr es:[di+EX_ORDINAL], 0FFFFh	;@0BAE8
	jmp	@@5	;@0BAEE

; FORMAT: a small printf: format string and arguments into a buffer.
FORMAT:	pop	ax	;@0BAF0
	pop	dx	;@0BAF1
	push	bp	;@0BAF2
	mov	bp, sp	;@0BAF3
	sub	sp, 6	;@0BAF5
	push	ds	;@0BAF8
	mov	word ptr [bp+FMT_RETURN_IP], ax	;@0BAF9
	mov	word ptr [bp+FMT_RETURN_CS], dx	;@0BAFC
	mov	word ptr [bp+FMT_ARG_OFFSET], 0Ah	;@0BAFF
	les	di, dword ptr [bp+FMT_DEST]	;@0BB04
	lds	si, dword ptr [bp+FMT_FORMAT]	;@0BB07
@@1:	lodsb	;@0BB0A
	cmp	al, 0	;@0BB0B
	je	@@8	;@0BB0D
	cmp	al, 25h	;@0BB0F
	je	@@2	;@0BB11
	stosb	;@0BB13
	jmp	@@1	;@0BB14
@@2:	lodsb	;@0BB16
	cmp	al, 73h	;@0BB17
	je	@@3	;@0BB19
	cmp	al, 64h	;@0BB1B
	je	@@6	;@0BB1D
	cmp	al, 78h	;@0BB1F
	je	@@7	;@0BB21
	jmp	@@1	;@0BB23
@@3:	push	ds	;@0BB25
	push	si	;@0BB26
	mov	si, word ptr [bp+FMT_ARG_OFFSET]	;@0BB27
	mov	ax, word ptr [bp+si+2]	;@0BB2A
	mov	ds, ax	;@0BB2D
	mov	si, word ptr [bp+si]	;@0BB2F
@@4:	lodsb	;@0BB31
	cmp	al, 0	;@0BB32
	je	@@5	;@0BB34
	stosb	;@0BB36
	jmp	@@4	;@0BB37
@@5:	pop	si	;@0BB39
	pop	ds	;@0BB3A
	add	word ptr [bp+FMT_ARG_OFFSET], 4	;@0BB3B
	jmp	@@1	;@0BB3F
@@6:	push	ds	;@0BB41
	push	si	;@0BB42
	mov	si, word ptr [bp+FMT_ARG_OFFSET]	;@0BB43
	mov	si, word ptr [bp+si]	;@0BB46
	push	ds	;@0BB48
	push	es	;@0BB49
	pop	ds	;@0BB4A
	call	PUT_DECIMAL	;@0BB4B
	pop	ds	;@0BB4E
	pop	si	;@0BB4F
	pop	ds	;@0BB50
	add	word ptr [bp+FMT_ARG_OFFSET], 2	;@0BB51
	jmp	@@1	;@0BB55
@@7:	push	ds	;@0BB57
	push	si	;@0BB58
	mov	si, word ptr [bp+FMT_ARG_OFFSET]	;@0BB59
	mov	ax, word ptr [bp+si]	;@0BB5C
	push	ds	;@0BB5E
	push	es	;@0BB5F
	pop	ds	;@0BB60
	call	HEX_WORD	;@0BB61
	pop	ds	;@0BB64
	pop	si	;@0BB65
	pop	ds	;@0BB66
	add	word ptr [bp+FMT_ARG_OFFSET], 2	;@0BB67
	jmp	@@1	;@0BB6B
@@8:	mov	al, 0	;@0BB6D
	stosb	;@0BB6F
	mov	bx, word ptr [bp+FMT_RETURN_IP]	;@0BB70
	mov	cx, word ptr [bp+FMT_RETURN_CS]	;@0BB73
	mov	ax, word ptr [bp+FMT_ARG_OFFSET]	;@0BB76
	add	ax, bp	;@0BB79
	pop	ds	;@0BB7B
	mov	sp, bp	;@0BB7C
	pop	bp	;@0BB7E
	mov	sp, ax	;@0BB7F
	push	cx	;@0BB81
	push	bx	;@0BB82
	retf	;@0BB83

; MESSAGE_TEXT: the far address (DX:AX) of message number [bp+MT_NUMBER] in TLDATA's table.
MESSAGE_TEXT:	push	bp	;@0BB84
	mov	bp, sp	;@0BB85
	push	es	;@0BB87
	push	bx	;@0BB88
	mov	dx, 0E7h	; TLDATA's selector	;@0BB89
	mov	ax, offset MESSAGE_TABLE	;@0BB8C
	mov	es, dx	;@0BB8F
	mov	bx, word ptr [bp+MT_NUMBER]	;@0BB91
	shl	bx, 1	;@0BB94
	add	bx, ax	;@0BB96
	mov	ax, word ptr es:[bx]	;@0BB98
	pop	bx	;@0BB9B
	pop	es	;@0BB9C
	pop	bp	;@0BB9D
	ret	2	;@0BB9E

; FATAL, ERROR, WARNING: report message number [sp+2] as "Fatal:", "Error:" or "Warning:", formatted with
; the arguments after [sp+4] (their byte count), which the call removes; " in module ..." is added when
; MESSAGE_IN_MODULE is 1. An error sets the exit code to 1, and a fatal error ends the link (FAIL_EXIT).
FATAL:	mov	ax, 4	;@0BBA1
	jmp	short REPORT	;@0BBA4
; ERROR: report the message as an error.
ERROR:	mov	ax, 1	;@0BBA6
	jmp	short REPORT	;@0BBA9
; WARNING: report the message as a warning.
WARNING:	mov	ax, 0	;@0BBAB
	jmp	short REPORT	;@0BBAE

; REPORT: the common part of FATAL, ERROR and WARNING (AX: 4, 1 or 0).
REPORT:	pop	dx	;@0BBB0
	push	bp	;@0BBB1
	mov	bp, sp	;@0BBB2
	sub	sp, 0Ch	;@0BBB4
	push	ds	;@0BBB7
	push	bx	;@0BBB8
	push	si	;@0BBB9
	push	di	;@0BBBA
	mov	word ptr [bp+RPT_SEVERITY], ax	;@0BBBB
	mov	word ptr [bp+RPT_RETURN], dx	;@0BBBE
	call	CONSOLE_ON	;@0BBC1
	cmp	word ptr [bp+RPT_SEVERITY], 1	;@0BBC4
	jne	@@1	;@0BBC8
	mov	byte ptr ds:[EXIT_CODE], 1	;@0BBCA
	call	PUT_INLINE	;@0BBCF
	db	7, 'Error: '	;@0BBD2
	jmp	short @@3	;@0BBDA
@@1:	cmp	word ptr [bp+RPT_SEVERITY], 0	;@0BBDC
	jne	@@2	;@0BBE0
	call	PUT_INLINE	;@0BBE2
	db	9, 'Warning: '	;@0BBE5
	jmp	short @@3	;@0BBEF
@@2:	call	PUT_INLINE	;@0BBF1
	db	7, 'Fatal: '	;@0BBF4
@@3:	mov	word ptr ds:[OUTPUT_POINTER], di	;@0BBFC
	mov	ax, word ptr [bp+RPT_MESSAGE]	;@0BC00
	push	ax	;@0BC03
	call	MESSAGE_TEXT	;@0BC04
	mov	word ptr [bp+RPT_TEXT_OFF], ax	;@0BC07
	mov	word ptr [bp+RPT_TEXT_SEG], dx	;@0BC0A
	sub	sp, word ptr [bp+RPT_ARG_BYTES]	;@0BC0D
	lea	si, [bp+RPT_ARGS]	;@0BC10
	mov	di, sp	;@0BC13
	mov	ax, ss	;@0BC15
	mov	ds, ax	;@0BC17
	mov	es, ax	;@0BC19
	mov	cx, word ptr [bp+RPT_ARG_BYTES]	;@0BC1B
	rep movsb	;@0BC1E
	mov	ds, word ptr cs:DATA_SEGMENT	;@0BC20
	push	word ptr [bp+RPT_TEXT_SEG]	;@0BC25
	push	word ptr [bp+RPT_TEXT_OFF]	;@0BC28
	push	ds	;@0BC2B
	mov	ax, 0B4C0h	;@0BC2C
	push	ax	;@0BC2F
	push	cs	;@0BC30
	call	FORMAT	;@0BC31
	push	ds	;@0BC34
	mov	ax, 0B4C0h	;@0BC35
	push	ax	;@0BC38
	call	PUT_FAR_STRING	;@0BC39
	cmp	word ptr ds:[MESSAGE_IN_MODULE], 1	;@0BC3C
	jne	@@4	;@0BC41
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@0BC43
	call	PUT_INLINE	;@0BC47
	db	0Bh, ' in module '	;@0BC4A
	call	PUT_MODULE_NAME	;@0BC56
	mov	word ptr ds:[OUTPUT_POINTER], di	;@0BC59
@@4:	mov	di, word ptr ds:[OUTPUT_POINTER]	;@0BC5D
	call	END_MESSAGE	;@0BC61
	mov	word ptr ds:[MESSAGE_IN_MODULE], 0FFFFh	;@0BC64
	cmp	word ptr [bp+RPT_SEVERITY], 4	;@0BC6A
	jne	@@5	;@0BC6E
	call	FAIL_EXIT	;@0BC70
@@5:	pop	di	;@0BC73
	pop	si	;@0BC74
	pop	bx	;@0BC75
	pop	ds	;@0BC76
	mov	dx, word ptr [bp+RPT_RETURN]	;@0BC77
	mov	ax, word ptr [bp+RPT_ARG_BYTES]	;@0BC7A
	add	ax, 6	;@0BC7D
	add	ax, bp	;@0BC80
	mov	sp, bp	;@0BC82
	pop	bp	;@0BC84
	mov	sp, ax	;@0BC85
	push	dx	;@0BC87
	ret	;@0BC88
	db	7 dup (0)	;@0BC89
	mov	ax, 2Fh	;@0BC90
	retf	;@0BC93
	db	0Ch dup (0)	;@0BC94
CORE_TEXT	ends

; The code after the core, in TLINKX.OVY's order: the C objects and the assembler that
; tools/tlinkx_link.py links after this module join these segments, each at its place.
; _TEXT starts with TLINKX's own two-instruction exit; F_LXMUL, OVRHP and STUB40 follow it.
_TEXT	segment byte public 'CODE'
	assume	cs:_TEXT
	mov	ax, 4C05h	;@0BCA0
	int	21h	;@0BCA3
_TEXT	ends
SETJMP_TEXT	segment byte public 'CODE'
SETJMP_TEXT	ends
UNMANGLE_TEXT	segment byte public 'CODE'
UNMANGLE_TEXT	ends
RSCMP_TEXT	segment byte public 'CODE'
RSCMP_TEXT	ends
RSLEN_TEXT	segment byte public 'CODE'
RSLEN_TEXT	ends
CHARCASE_TEXT	segment byte public 'CODE'
CHARCASE_TEXT	ends
RMSET_TEXT	segment byte public 'CODE'
RMSET_TEXT	ends
RSCPY_TEXT	segment byte public 'CODE'
RSCPY_TEXT	ends
RMMOVE_TEXT	segment byte public 'CODE'
RMMOVE_TEXT	ends
RSCAT_TEXT	segment byte public 'CODE'
RSCAT_TEXT	ends
; the heap (../../../tlpm/), with OVREXMEM.ASM among it
CODE2	segment byte public 'CODE'
CODE2	ends

; TLDATA: the messages, by number (the M_ equates), as in TLINK.EXE: FATAL, ERROR and WARNING
; print them through MESSAGE_TEXT (selector 0E7h), which looks the number up in MESSAGE_TABLE.
TLDATA	segment para public 'CODE'
	assume	cs:TLDATA
MSG_INTERNAL_UNDEFINED	db	'Internal undefined error', 0	;@0FBF0
MSG_CANT_OPEN_FILE	db	'Unable to open file ', 27h, '%s', 27h, 0
MSG_WRITE_FAILED	db	'Write failed, disk full?', 0
MSG_OUT_OF_MEMORY	db	'Out of memory', 0
MSG_DOS_ERROR	db	'DOS error, ax = %d', 0
MSG_BAD_OBJECT_FILE	db	'Bad object file %s', 0
MSG_BAD_SEGMENT_DEF	db	'Invalid segment definition', 0
MSG_BAD_GROUP_DEF	db	'Illegal group definition: %s', 0
MSG_TABLE_LIMIT	db	'Table limit exceeded', 0
MSG_GROUP_OVER_64K	db	'Group %s exceeds 64K', 0
MSG_SEGMENT_OVER_64K	db	'Segment %s exceeds 64K', 0
MSG_BAD_STACK_OFFSET	db	'Invalid initial stack offset', 0
MSG_BAD_PARAM_VERSION	db	'Bad version number in parameter block', 0
MSG_DEF_SYNTAX	db	'%s (%d) : Syntax error', 0
MSG_DEF_READ_ERROR	db	'%s (%d) : File read error', 0
MSG_DEF_NO_INTERNAL_NAME	db	'%s (%d) : Missing internal name', 0
MSG_DEF_BAD_ATTRIBUTE	db	'%s (%d) : Incompatible attribute', 0
MSG_ALIGNMENT_TOO_SMALL	db	'Segment alignment factor too small', 0
MSG_SEGMENT_TABLE_SIZE	db	'Segment too large for segment table', 0
MSG_COM_STACK_SEGMENT	db	'Cannot generate COM file : stack segment present', 0
MSG_COM_OVER_64K	db	'Cannot generate COM file : program exceeds 64K', 0
MSG_COM_BAD_ENTRY	db	'Cannot generate COM file : invalid initial entry point address', 0
MSG_COM_RELOCATIONS	db	'Cannot generate COM file : segment-relocatable items present', 0
MSG_COM_DATA_BELOW_IP	db	'Cannot generate COM file : data below initial CS:IP defined', 0
MSG_RELOC_OFFSET_OVERFLOW	db	'Relocation offset overflow', 0
MSG_NOT_ENOUGH_MEMORY	db	'Not enough memory', 0
MSG_UNKNOWN_OPTION	db	'Unknown option', 0
MSG_BAD_PARAM_CHAR	db	'Bad character in parameters', 0
MSG_RELOC_TABLE_OVERFLOW	db	'Relocation table overflow', 0
MSG_RECORD_32BIT	db	'32-bit record encountered', 0
MSG_INTERNAL_ERROR	db	'Internal linker error %d', 0
MSG_DEBUG_OVERFLOW	db	'Debugging information overflow; try fewer modules with debug info', 0
MSG_NE_SEGMENT_LIMIT	db	'Limit of 254 segments for new executable file exceeded', 0
MSG_STUB_OVER_64K	db	'Stub program exceeds 64K', 0
MSG_RELOC_OVER_1MEG	db	'Relocation item exceeds 1Meg DOS limit', 0
MSG_FIXUP_OVERFLOW	db	'Fixup overflow at %s, target = %s', 0
MSG_DUPLICATE	db	'%s is duplicated', 0
MSG_DUPLICATE_IN_MODULE	db	'%s defined in module %s is duplicated', 0
MSG_UNDEFINED_SYMBOL	db	'Undefined symbol %s', 0
MSG_ENTRY_IN_OVERLAY	db	'Program entry point may not reside in an overlay', 0
MSG_TOO_MANY_MESSAGES	db	'Too many error or warning messages', 0
MSG_BAD_ENTRY_OFFSET	db	'Invalid entry point offset', 0
MSG_COMMON_OVER_64K	db	'Common segment exceeds 64K', 0
MSG_BAD_PACK_SIZE	db	'Invalid size specified for segment packing', 0
MSG_AUTO_DATA_OVER_64K	db	'Automatic data segment exceeds 64K', 0
MSG_BAD_ALIGN_SIZE	db	'Invalid size specified for segment alignment', 0
MSG_VIRDEF_IMPORT	db	'Imported references from VIRDEFs not supported', 0
MSG_USER_BREAK	db	'User Break', 0
MSG_W_DUPLICATE	db	'%s is duplicated', 0
MSG_W_DUPLICATE_IN_MODULE	db	'%s defined in module %s is duplicated', 0
MSG_NO_STACK	db	'No stack', 0
MSG_CONFLICTS_WITH_MODULE	db	'%s conflicts with module %s', 0
MSG_NO_STUB_FOR_FIXUP	db	'No stub for fixup at %s:%s', 0
MSG_SEGMENT_IN_TWO_GROUPS	db	'Segment %s is in two groups: %s', 0
MSG_GROUPS_OVERLAP	db	'Group %s overlaps group %s', 0
MSG_NO_OVERLAY_MANAGER	db	'Overlays generated and no overlay manager included', 0
MSG_NO_AUTO_DATA	db	'No automatic data segment', 0
MSG_REAL_MODE_ENTRY	db	'Invalid entry at %x:%x; application may not work in real mode', 0
MSG_EXPORT_NOT_PUBLIC	db	'Attempt to export non-public symbol %s', 0
MSG_NO_START_ADDRESS	db	'No program starting address defined', 0
MSG_OVERLAYS_IGNORED	db	'Overlays ignored in new executable images', 0
MSG_DUPLICATE_ORDINAL	db	'Duplicate ordinal (%d) in exports', 0
MSG_DEF_DUP_EXPORT_EXTERNAL	db	'%s (%d) : Duplicate external name in exports', 0
MSG_DEF_DUP_EXPORT_INTERNAL	db	'%s (%d) : Duplicate internal name in exports', 0
MSG_DEF_DUP_IMPORT_INTERNAL	db	'%s (%d) : Duplicate internal name in imports', 0
MSG_COM_DEBUG_IGNORED	db	'Debug info switch ignored for COM files', 0
MSG_NO_DEF_FILE	db	'No module definition file specified: using defaults', 0
MESSAGE_TABLE	dw	offset MSG_INTERNAL_UNDEFINED
	dw	offset MSG_CANT_OPEN_FILE
	dw	offset MSG_WRITE_FAILED
	dw	offset MSG_OUT_OF_MEMORY
	dw	offset MSG_DOS_ERROR
	dw	offset MSG_BAD_OBJECT_FILE
	dw	offset MSG_BAD_SEGMENT_DEF
	dw	offset MSG_BAD_GROUP_DEF
	dw	offset MSG_TABLE_LIMIT
	dw	offset MSG_GROUP_OVER_64K
	dw	offset MSG_SEGMENT_OVER_64K
	dw	offset MSG_BAD_STACK_OFFSET
	dw	offset MSG_BAD_PARAM_VERSION
	dw	offset MSG_DEF_SYNTAX
	dw	offset MSG_DEF_READ_ERROR
	dw	offset MSG_DEF_NO_INTERNAL_NAME
	dw	offset MSG_DEF_BAD_ATTRIBUTE
	dw	offset MSG_ALIGNMENT_TOO_SMALL
	dw	offset MSG_SEGMENT_TABLE_SIZE
	dw	offset MSG_COM_STACK_SEGMENT
	dw	offset MSG_COM_OVER_64K
	dw	offset MSG_COM_BAD_ENTRY
	dw	offset MSG_COM_RELOCATIONS
	dw	offset MSG_COM_DATA_BELOW_IP
	dw	offset MSG_RELOC_OFFSET_OVERFLOW
	dw	offset MSG_NOT_ENOUGH_MEMORY
	dw	offset MSG_UNKNOWN_OPTION
	dw	offset MSG_BAD_PARAM_CHAR
	dw	offset MSG_RELOC_TABLE_OVERFLOW
	dw	offset MSG_RECORD_32BIT
	dw	offset MSG_INTERNAL_ERROR
	dw	offset MSG_DEBUG_OVERFLOW
	dw	offset MSG_NE_SEGMENT_LIMIT
	dw	offset MSG_STUB_OVER_64K
	dw	offset MSG_RELOC_OVER_1MEG
	dw	offset MSG_FIXUP_OVERFLOW
	dw	offset MSG_DUPLICATE
	dw	offset MSG_DUPLICATE_IN_MODULE
	dw	offset MSG_UNDEFINED_SYMBOL
	dw	offset MSG_ENTRY_IN_OVERLAY
	dw	offset MSG_TOO_MANY_MESSAGES
	dw	offset MSG_BAD_ENTRY_OFFSET
	dw	offset MSG_COMMON_OVER_64K
	dw	offset MSG_BAD_PACK_SIZE
	dw	offset MSG_AUTO_DATA_OVER_64K
	dw	offset MSG_BAD_ALIGN_SIZE
	dw	offset MSG_VIRDEF_IMPORT
	dw	offset MSG_USER_BREAK
	dw	offset MSG_W_DUPLICATE
	dw	offset MSG_W_DUPLICATE_IN_MODULE
	dw	offset MSG_NO_STACK
	dw	offset MSG_CONFLICTS_WITH_MODULE
	dw	offset MSG_NO_STUB_FOR_FIXUP
	dw	offset MSG_SEGMENT_IN_TWO_GROUPS
	dw	offset MSG_GROUPS_OVERLAP
	dw	offset MSG_NO_OVERLAY_MANAGER
	dw	offset MSG_NO_AUTO_DATA
	dw	offset MSG_REAL_MODE_ENTRY
	dw	offset MSG_EXPORT_NOT_PUBLIC
	dw	offset MSG_NO_START_ADDRESS
	dw	offset MSG_OVERLAYS_IGNORED
	dw	offset MSG_DUPLICATE_ORDINAL
	dw	offset MSG_DEF_DUP_EXPORT_EXTERNAL
	dw	offset MSG_DEF_DUP_EXPORT_INTERNAL
	dw	offset MSG_DEF_DUP_IMPORT_INTERNAL
	dw	offset MSG_COM_DEBUG_IGNORED
	dw	offset MSG_NO_DEF_FILE
	db	13 dup (0)
	db	100h dup (0)	;@10550
TLDATA	ends

; OVRGROUP_DATA: image 10650h: the overlay library's data: zeros, then (selector 137h, from 10D50h) its callback table and EMS state, the int 15h block-move descriptors, and (selector 177h, from 10DE0h) the fake VDISK header
OVRGROUP_DATA	segment para public 'CODE'
	assume	cs:OVRGROUP_DATA
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@10650
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 'VDISK', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0FFh, 0FFh
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 93h, 0, 0, 0, 0, 0, 0, 0, 93h, 0, 0
	db	0FFh, 0FFh, 0, 0, 0, 92h, 0, 0, 0FFh, 0FFh, 0, 0, 0, 92h, 0, 0
	db	0, 0, 0, 0, 0, 93h, 0, 0, 0, 0, 0, 0, 0, 93h, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 'VDISK FAKE', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0
	db	0, 0, 0, 0, 2Eh, 0FFh, 2Eh, 2Fh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 1Fh, 0, 0A0h, 0BCh, 1, 0, 0, 0, 2Fh, 0, 20h, 0, 1, 0
	db	0, 0, 3Fh, 0, 6Eh, 0, 1, 0, 0, 0, 4Fh, 0, 8, 0Eh, 1, 0, 0Eh, 0
OVRGROUP_DATA	ends

; SELECTOR_TABLE: image 10E50h: a table of the image's selectors, 8 bytes each: selector, size in bytes, then two words (inferred from the values: 0E7h has 960h, TLDATA's size, 0F7h has 800h)
SELECTOR_TABLE	segment para public 'CODE'
	assume	cs:SELECTOR_TABLE
	db	6Fh, 0, 8, 0, 1, 0, 8, 0, 6Fh, 0, 29h, 0, 1, 0, 8, 0, 7Fh, 0, 24h	;@10E50
	db	0, 1, 0, 9, 0, 8Fh, 0, 4Ch, 0, 1, 0, 4, 0, 9Fh, 0, 3Ah, 0, 1, 0
	db	0Ch, 0, 0AFh, 0, 89h, 0, 1, 0, 0Ah, 0, 0BFh, 0, 5Eh, 0, 1, 0, 9
	db	0, 0CFh, 0, 9Eh, 0, 1, 0, 0Eh, 0, 0DFh, 0, 0B8h, 2Eh, 1, 0, 0Eh
	db	0, 0E7h, 0, 60h, 9, 0, 0, 0, 0, 0F7h, 0, 0, 8, 0, 0, 0, 0, 37h
	db	1, 0, 0, 1, 0, 0, 0, 37h, 1, 0, 0, 0, 0, 0, 0, 37h, 1, 0, 0, 0
	db	0, 0, 0
SELECTOR_TABLE	ends

; SELECTOR_TABLE_2: image 10EC0h: the table continued (data selectors 137h..)
SELECTOR_TABLE_2	segment para public 'CODE'
	assume	cs:SELECTOR_TABLE_2
	db	37h, 1, 0D8h, 1, 0, 0, 0, 0, 57h, 1, 0FFh, 0FFh, 4, 0, 0, 0	;@10EC0
SELECTOR_TABLE_2	ends

; SELECTOR_TABLE_3: image 10ED0h: the table continued
SELECTOR_TABLE_3	segment para public 'CODE'
	assume	cs:SELECTOR_TABLE_3
	db	57h, 1, 0FFh, 0FFh, 4, 0, 0, 0, 67h, 1, 0FFh, 0FFh, 4, 0, 0, 0	;@10ED0
SELECTOR_TABLE_3	ends

; SELECTOR_TABLE_4: image 10EE0h: the table continued, ending with 1D7h, TLINK's tables (size 0FCD8h)
SELECTOR_TABLE_4	segment para public 'CODE'
	assume	cs:SELECTOR_TABLE_4
	db	77h, 1, 0FFh, 0FFh, 4, 0, 0, 0, 87h, 1, 0FFh, 0FFh, 4, 0, 0, 0	;@10EE0
	db	97h, 1, 0B0h, 1, 0, 0, 0, 0, 0A7h, 1, 22h, 6, 0, 0, 0, 0, 0B7h
	db	1, 3, 0, 4, 0, 4, 0, 0D7h, 1, 0, 0, 0, 0, 0, 0, 0D7h, 1, 0D8h
	db	0FCh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0
SELECTOR_TABLE_4	ends

; BUILTIN_NAME_TEXT: image 10F30h: BUILTIN_NAMES from DGROUP on (in TLINK.EXE they follow in the code)
BUILTIN_NAME_TEXT	segment para public 'CODE'
	assume	cs:BUILTIN_NAME_TEXT
FAR_BUILTIN_NAMES	label	byte	; selector 197h:0, TLINK.EXE's BUILTIN_NAMES+18h. The core reaches these names by number (mov si, 0B6h ...: TASM's one pass cannot take a forward reference to this segment)
	db	6, 'DGROUP', 7, 'BEGDATA', 7, 'ENDCODE', 3, 'BSS', 7, 'FAR_BSS'	;@10F30
	db	9, '__GHOST__', 6, 'DEBSYM', 6, 'DEBTYP', 8, '_COMDEF_', 5, 'STACK'
	db	4, 'CODE', 4, '????', 8, '@OVYDATA', 7, 'STUBSEG', 9, '_EXEINFO_'
	db	7, 'OVRINFO', 0Ch, '__SEGTABLE__', 0Dh, '__SEGTABEND__', 0Bh, '__OVRTRAP__'
	db	0Bh, '__EXENAME__', 0Bh, '__EXEDATE__', 0Ch, '__OvrPrepare', 5
	db	'_TEXT', 6, '_edata', 4, '_end', 6, 'FIARQQ', 6, 'FISRQQ', 6, 'FICRQQ'
	db	6, 'FIERQQ', 6, 'FIDRQQ', 6, 'FIWRQQ', 6
BUILTIN_NAME_TEXT	ends

; BUILTIN_NAME_TABLE: image 11030h: the last built-in names, then the table of predefined names (PREDEFINED_NAME_REC)
BUILTIN_NAME_TABLE	segment para public 'CODE'
	assume	cs:BUILTIN_NAME_TABLE
	db	'FJARQQ', 6, 'FJSRQQ', 6, 'FJCRQQ', 5, '__WEP', 3, 'WEP'	;@11030
PREDEFINED_NAMES	label	byte	; selector 197h:11Eh, PREDEFINE_NAMES (PREDEFINED_NAME_REC)
	dw	offset FAR_BUILTIN_NAMES+4Ah, CODE_NAME	; CODE
	db	80h
	dw	offset FAR_BUILTIN_NAMES+65h, EXEINFO_NAME	; _EXEINFO_
	db	80h
	dw	offset FAR_BUILTIN_NAMES+6Fh, OVRINFO_NAME	; OVRINFO
	db	80h
	dw	offset FAR_BUILTIN_NAMES+5Dh, STUBSEG_NAME	; STUBSEG
	db	80h
	dw	offset FAR_BUILTIN_NAMES+0, DGROUP_NAME	; DGROUP
	db	80h
	dw	offset FAR_BUILTIN_NAMES+7, BEGDATA_NAME	; BEGDATA
	db	80h
	dw	offset FAR_BUILTIN_NAMES+0Fh, ENDCODE_NAME	; ENDCODE
	db	80h
	dw	offset FAR_BUILTIN_NAMES+17h, BSS_NAME	; BSS
	db	80h
	dw	offset FAR_BUILTIN_NAMES+1Bh, FAR_BSS_NAME	; FAR_BSS
	db	80h
	dw	offset FAR_BUILTIN_NAMES+3Bh, COMDEF_NAME	; _COMDEF_
	db	80h
	dw	offset FAR_BUILTIN_NAMES+44h, STACK_NAME	; STACK
	db	80h
	dw	offset FAR_BUILTIN_NAMES+23h, GHOST_NAME	; __GHOST__
	db	80h
	dw	offset FAR_BUILTIN_NAMES+0C3h, TEXT_NAME	; _TEXT
	db	80h
	dw	offset FAR_BUILTIN_NAMES+2Dh, DEBSYM_NAME	; DEBSYM
	db	80h
	dw	offset FAR_BUILTIN_NAMES+34h, DEBTYP_NAME	; DEBTYP
	db	80h
	dw	offset FAR_BUILTIN_NAMES+4Fh, OVERLAY_CLASS_NAME	; ????
	db	80h
	dw	offset FAR_BUILTIN_NAMES+54h, OVYDATA_NAME	; @OVYDATA
	db	80h
	dw	offset FAR_BUILTIN_NAMES+0D5h, 460h	; FIARQQ
	db	0
	dw	offset FAR_BUILTIN_NAMES+0DCh, 462h	; FISRQQ
	db	0
	dw	offset FAR_BUILTIN_NAMES+0E3h, 464h	; FICRQQ
	db	0
	dw	offset FAR_BUILTIN_NAMES+0EAh, 466h	; FIERQQ
	db	0
	dw	offset FAR_BUILTIN_NAMES+0F1h, 468h	; FIDRQQ
	db	0
	dw	offset FAR_BUILTIN_NAMES+0F8h, 46Ah	; FIWRQQ
	db	0
	dw	offset FAR_BUILTIN_NAMES+0FFh, 46Ch	; FJARQQ
	db	0
	dw	offset FAR_BUILTIN_NAMES+106h, 46Eh	; FJSRQQ
	db	0
	dw	offset FAR_BUILTIN_NAMES+10Dh, 470h	; FJCRQQ
	db	0
	dw	offset FAR_BUILTIN_NAMES+11Ah, WEP_NAME	; WEP
	db	0
	dw	offset FAR_BUILTIN_NAMES+114h, UNDERSCORE_WEP_NAME	; __WEP
	db	0
	db	0, 0, 0, 0, 0, 0
BUILTIN_NAME_TABLE	ends

; DGROUP (selector 1A7h, image 110E0h..11702h), as in TLINK.EXE: ACTIVE_HEAP (../../../../tlink/
; src/data/HEAPHEAD.ASM), UNMANGLE.C's data, __ctype (../../../../tlink/src/data/CTYPE.ASM) and the
; heap's variables (HEAPDATA.ASM); then UNMANGLE.C's _BSS and the heap's.  tools/tlinkx_link.py links
; them here; their classes are CODE, so that they keep this place.
DGROUP	group	_DATA, _BSS
_DATA	segment para public 'CODE'
	extrn	ACTIVE_HEAP:word
_DATA	ends
_BSS	segment word public 'CODE'
_BSS	ends

; TABLES_IMAGE: image 11710h: TLINK's tables (selector 1D7h, see DATA_SEGMENT), their first 100h bytes
TABLES_IMAGE	segment para public 'CODE'
	assume	cs:TABLES_IMAGE
	db	100h dup (0)	;@11710
TABLES_IMAGE	ends

; TABLES_IMAGE_REST: image 11810h: the rest of TLINK's tables
TABLES_IMAGE_REST	segment para public 'CODE'
	assume	cs:TABLES_IMAGE_REST
	db	((TABLES_SIZE+0Fh) and 0FFF0h)-100h dup (0)	;@11810
TABLES_IMAGE_REST	ends

; FBOV_HEADER: image 213F0h: the overlay data header (FBOV), class OVRDATA
FBOV_HEADER	segment byte public 'OVRDATA'
	db	'FBOV', 0, 0, 0, 0, 30h, 12h, 1, 0, 1Dh, 0, 0, 0	;@213F0
FBOV_HEADER	ends
	end	start
