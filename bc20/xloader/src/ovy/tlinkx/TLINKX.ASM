	.286p
	locals
; TLINK's tables: the variables of the segment DS points at (selector 1D7h, see DATA_SEGMENT),
; by offset, with TLINK.EXE's names (../../../../tlink/src/core/TLINK.ASM). Most sit 2 bytes
; higher than in TLINK.EXE, and the buffers from 5540h on are moved. Code that points DS
; elsewhere still writes numbers.
PSP_SEGMENT	equ	0h	; Segment of the PSP, whose command tail GET_CHAR reads.
CMDLINE_TAIL_OFFSET	equ	2h	; Offset of the command tail length byte in the PSP, set to 80h.
MEMORY_TOP_SEGMENT	equ	4h	; Segment just past the memory DOS gave TLINK, from PSP word 2.
HEAP_PARAGRAPHS	equ	6h	; Paragraphs free above the tables for the heap; STUB_HEADER_ROOM uses offset 6 of the stub MZ header as its relocation count.
EXT_MEMORY_ENABLED	equ	8h	; Use extended memory for swapping, set by /yx and on by default.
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
USE32_OFFSET_EXTRA	equ	1Ah	; 2 under /3 else 0, extra offset bytes; offset 18h of the stub MZ header in STUB_HEADER_ROOM.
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
NO_STACK_WARNING_OFF	equ	12Ch	; When 1, MAP_ENTRY_POINT skips the no stack warning.
OPTION_Z2	equ	12Fh	; Set by the undocumented /Z2 option; enables COMENT class EEh handling.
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
OVERLAY_TOKEN_PENDING	equ	154h	; Pending overlay marker from /o that PARSE_OPTION still has to return.
DEBUG_TOKEN_PENDING	equ	156h	; Pending marker from /v+ or /v- that PARSE_OPTION still has to return.
PREV_AFTER_SEPARATOR	equ	158h	; Previous value of AFTER_SEPARATOR, used to tell a dash option.
AFTER_SEPARATOR	equ	159h	; Last character was a separator; FFh at the start of a token.
SWITCH_CHAR	equ	15Ah	; DOS switch character from GET_SWITCH_CHAR.
FIELD_ALLOWS_OVERLAYS	equ	15Bh	; The current field takes /o and /v markers, for object and library fields.
CONFIG_FILE_STATE	equ	15Ch	; TLINK.CFG state: FFh not tried, 1 being read, 0 done.
GRPDEF_FIRST_SEGMENT	equ	160h	; Set by P1_GRPDEF so only its first segment updates 164h.
INPUT_IS_LIBRARY	equ	161h	; The file being read is a library, set by LIBRARY_HEADER.
LAST_LEDATA_SEGMENT	equ	162h	; Segment record of the last LEDATA, whose fixup count FIXUPP adds to.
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
EXTERN_USED_BITMAP	equ	18Ah	; Bitmap of external indexes used, 80h bytes.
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
OVERLAY_FIXUP_TARGET	equ	24Ah	; Fixup target checked against the overlay manager's names.
LIBRARY_FILE_SIZE	equ	250h	; Size of the library file being read, low word.
NO_EXT_DICTIONARY	equ	254h	; Set by option /e or when no extended dictionary can be used.
LIBRARY_SAVED_POS	equ	255h	; File position to return to when the extended dictionary is not used, low word.
DICTIONARY_POS	equ	259h	; File position of the library's dictionary, low word.
DICTIONARY_SIZE	equ	25Dh	; Size in bytes of the library's dictionary blocks.
EXT_DICT_ALLOCATED	equ	25Fh	; 1 when the extended dictionary buffer at 282h is allocated.
EXT_DICT_READ_SIZE	equ	260h	; Bytes read for the dictionary and extended dictionary together.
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
NEW_NAME_COUNT	equ	363h	; Count of names added to the chained name lists by FIND_NAME_ENTRY.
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
DEBUG_NAME_OFFSET	equ	391h	; Offset in the names pool where the next debug name is written.
LINNUM_LAST_SEGMENT	equ	393h	; Segment index of the last LINNUM record, or FFFFh for none.
DEBUG_SEGMENT_RECORD	equ	395h	; Offset of the record found by FIND_DEBUG_SEGMENT in the debug segment table.
DEBUG_SEGMENT_LENGTH	equ	397h	; Length of the segment found by FIND_DEBUG_SEGMENT.
DEBUG_SEGMENTS_END	equ	399h	; Offset just past the last entry of the debug segment table.
CURRENT_SOURCE_FILE	equ	39Bh	; Number of the current source file entry (the 6-byte entry of WRITE_SCOPE_ENTRY), FFFFh for none.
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
MODULE_ORIGIN	equ	3D2h	; Kind of the module being read: 0 plain, 1 from an object file, 2 from a library.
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
NE_MODULE_REF_COUNT	equ	3F8h	; Count of NE module reference entries plus one, from BUILD_MODULE_REFS.
SEGMENT_ALIGN_MASK	equ	3FAh	; Segment alignment minus one, from the /A option or 0Fh.
DGROUP_ENTRY	equ	3FCh	; Entry DGROUP's name refers to, or FFFFh when DGROUP is not defined.
HEADER_PARAGRAPHS	equ	3FEh	; Size of the EXE header in paragraphs, added to frames to get file positions.
RELOC_ENTRY_SIZE	equ	400h	; Bytes written per relocation, 2 for DOS or 8 for NE.
RELOC_ENTRY_BUFFER	equ	402h	; Address of the buffer holding the relocation entry to write, 660h or 6F1h.
FIRST_OVERLAY_SEGMENT	equ	404h	; First overlay segment record in the 79Eh table, or FFFFh with no overlays.
OVERLAY_STUB_FRAME	equ	406h	; Frame of the overlay segment whose stub is being written.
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
SEGTABLE_NAME	equ	458h	; Name entry of __SEGTABLE__ if it is referenced.
SEGTABEND_NAME	equ	45Ah	; Name entry of __SEGTABEND__ if it is referenced.
EXENAME_NAME	equ	45Ch	; Name entry of __EXENAME__ if it is referenced.
EXEDATE_NAME	equ	45Eh	; Name entry of __EXEDATE__ if it is referenced.
WEP_NAME	equ	472h	; Name entry of WEP.
UNDERSCORE_WEP_NAME	equ	474h	; Name entry of __WEP.
OVRTRAP_FRAME	equ	476h	; Frame of __OVRTRAP__, or FFFFh when there is none.
OVRTRAP_OFFSET	equ	478h	; Offset of __OVRTRAP__, or FFFFh.
OVERLAY_PUBLICS_FOUND	equ	47Ah	; Bits for which of __SEGTABLE__, __SEGTABEND__, __EXENAME__, __EXEDATE__ exist.
OVERLAY_INT_INSTRUCTION	equ	47Ch	; INT instruction word for overlay stubs, CD 3Fh unless an option changes it.
DS_SEGMENT_SLOT	equ	47Eh	; Holds DS so IMAGE_PUT_BUFFER can treat a DS buffer as a one block list.
LINKER_CODE_SEGMENT	equ	480h	; TLINK's own code segment, saved by LINK next to DS at 47Eh.
IMAGE_LAST_PAGE	equ	484h	; Index of the last page of the paged output image, FFFFh when the image is not paged.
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
DEBUG_MODULES_COUNT	equ	4ECh	; Debug header field: number of modules with debug information.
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
MODULE_DEBUG_SEGMENTS	equ	550h	; Current module: count of indexes newly marked in the bitmap at 18Ah.
MODULE_CORRELATIONS	equ	552h	; Current module: number of line correlations, counted at each segment change.
MODULE_CLASS_COUNT	equ	554h	; Current module: number of C++ classes from COMENT EDh.
MODULE_OVERLOAD_COUNT	equ	556h	; Current module: number of overload entries from COMENT EDh.
MODULE_COMPILER_FLAGS	equ	55Ah	; Current module: flag byte from COMENT EAh, bit 80h set by MODEND.
MODULE_EE_SIZE	equ	55Ch	; Current module: sizes summed from its COMENT EEh records.
MODULE_DEBUG_BLOCK_COUNT	equ	55Eh	; Count of the current module's entries in the debug table at segment 3B4h, sorted at module end and kept as a maximum in 3C6h.
OVERLAY_ENTRY_LOCATION	equ	662h	; Place of the current overlay entry, DI plus 3E8h, kept by OVERLAY_ENTRY_AT.
FBOV_DATA_SIZE	equ	668h	; Low word of the overlay data size in the FBOV header at 662h.
STUB_HEADER_INT3F	equ	672h	; First word of the 32 byte overlay stub header, the INT 3Fh opcode from 47Ch.
STUB_OVERLAY_FILE_POS	equ	676h	; Low word of the overlay's place in the file in the stub header.
STUB_CODE_SIZE	equ	67Ah	; Size of the overlay's code in the stub header.
STUB_FIXUP_BYTES	equ	67Ch	; Bytes of relocations of the overlay, twice the relocation count, in the stub header.
STUB_ENTRY_COUNT	equ	67Eh	; Number of 5 byte stub entries following the stub header.
STUB_ENTRY_INT3F	equ	692h	; INT 3Fh opcode word of the 5 byte stub entry buffer.
STUB_ENTRY_OFFSET	equ	694h	; Offset of the public within the overlay in the stub entry buffer.
STUB_ENTRY_ZERO	equ	696h	; Last byte of the stub entry buffer, always zero.
SEGTABLE_ENT_FRAME	equ	697h	; Frame of the segment in the segment table entry buffer.
SEGTABLE_ENT_MAX_OFFSET	equ	699h	; End offset of the segment, its start nibble plus its size, in the segment table entry buffer.
SEGTABLE_ENT_FLAGS	equ	69Bh	; Flags of the segment table entry: 1 code, 2 room for stubs, 4 stack.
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
COMMUNAL_LIST_END	equ	7A6h	; End of the used part of the communal definition records, cleared after CHECK_COMMON_SIZES.
COMMUNAL_LIST_SEG	equ	7A8h	; Segment of the 12-byte per module records linked from a symbol's +0Ah.
DEBUG_SCOPE_TABLE_END	equ	7AEh	; End of the used part of the 17-byte debug scope table.
DEBUG_SCOPE_TABLE_SEG	equ	7B0h	; Segment of the 17-byte debug scope table searched by FIND_DEBUG_SCOPE.
PAIR_TABLE_END	equ	7B6h	; End of the used part of the 4-byte name and value pair table.
PAIR_TABLE_SEG	equ	7B8h	; Segment of the 4-byte name and value pair table.
SORT_LIST_END	equ	7BEh	; End of the segment list of word references that LINK sorts.
SORT_LIST_SEG	equ	7C0h	; Segment of the sorted segment list of word references.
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
IMAGE_PAGE_SEGS	equ	834h	; Segments of the 8 KB pages of a paged COM image, FFFFh when discarded.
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
CURRENT_IMAGE_PAGE	equ	525Ch	; Page table index of the output image page COM_OFFSET last resolved.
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
FILE_NO_DEBUG	equ	5278h	; Flag byte of the current file entry; nonzero skips its debug comments and line numbers.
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
DEF_MODULE_KIND	equ	0B48Ah	; Which statement named the module: 0 none, 1 LIBRARY, 2 NAME.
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

CGROUP	group	Y00000, Y0BDA0
S002F	segment at 2Fh
	org	5
PM_0BDA5	label	far
S002F	ends
S003F	segment at 3Fh
	org	0
PM_0BDC0	label	far
	org	39h
PM_0BDF9	label	far
S003F	ends
S004F	segment at 4Fh
	org	967h
PM_0C787	label	far
S004F	ends
S006F	segment at 6Fh
	org	8
PM_0CC28	label	far
S006F	ends
S007F	segment at 7Fh
	org	9
PM_0CC49	label	far
S007F	ends
S008F	segment at 8Fh
	org	4
PM_0CC64	label	far
S008F	ends
S009F	segment at 9Fh
	org	0Ch
PM_0CCAC	label	far
S009F	ends
S00AF	segment at 0AFh
	org	0Ah
PM_0CCDA	label	far
	org	35h
PM_0CD05	label	far
S00AF	ends
S00BF	segment at 0BFh
	org	9
PM_0CD59	label	far
S00BF	ends
S00CF	segment at 0CFh
	org	0Eh
PM_0CDAE	label	far
S00CF	ends
S00DF	segment at 0DFh
	org	135Eh
PM_0E18E	label	far
	org	1390h
PM_0E1C0	label	far
	org	1518h
PM_0E348	label	far
	org	15FCh
PM_0E42C	label	far
	org	166Bh
PM_0E49B	label	far
	org	1735h
PM_0E565	label	far
	org	1928h
PM_0E758	label	far
	org	1C30h
PM_0EA60	label	far
	org	1C62h
PM_0EA92	label	far
	org	1CEDh
PM_0EB1D	label	far
	org	27D6h
PM_0F606	label	far
	org	2933h
PM_0F763	label	far
	org	296Ah
PM_0F79A	label	far
	org	2A20h
PM_0F850	label	far
	org	2A88h
PM_0F8B8	label	far
	org	2DCAh
PM_0FBFA	label	far
	org	2DDFh
PM_0FC0F	label	far
	org	2E17h
PM_0FC47	label	far
	org	2E3Bh
PM_0FC6B	label	far
S00DF	ends

Y00000	segment para public 'CODE'
	assume	cs:CGROUP
CORE_START	db	'$*$*$*', 0, 2Eh, 5, 3, 'TLINK', 0	;@00000
DATA_SEGMENT	dw	1D7h	; the selector of TLINK's tables, loaded into DS	;@00010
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
	call	DEF_DEFAULTS	;@00102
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
	call	far ptr PM_0EB1D	;@00135
@@1:	ret	;@0013A
	db	'Not enough memory', 0Dh, 0Ah, 24h	;@0013B

; CTRL_BREAK_HANDLER (int 23h): close and delete the output file when it was being
; written, give back EMS and extended memory, then let DOS end the program.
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
	call	far ptr PM_0FC6B	;@00190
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
	mov	ax, 2A0h	;@001AB
	push	ax	;@001AE
	xor	ax, ax	;@001AF
	push	ax	;@001B1
	push	ax	;@001B2
	call	far ptr PM_0EA92	;@001B3
	and	ax, ax	;@001B8
	je	@@1	;@001BA
	jmp	OUT_OF_MEMORY	;@001BC
@@1:	cmp	byte ptr ds:[EXT_MEMORY_ENABLED], 1	;@001BF
	jne	@@2	;@001C4
	push	ax	;@001C6
	push	ax	;@001C7
	push	ax	;@001C8
	push	ax	;@001C9
	call	far ptr PM_0F763	;@001CA
@@2:	cmp	byte ptr ds:[EMS_ENABLED], 1	;@001CF
	jne	@@3	;@001D4
	push	ax	;@001D6
	push	ax	;@001D7
	push	ax	;@001D8
	call	far ptr PM_0F606	;@001D9
@@3:	mov	word ptr ds:[HEAP_BANKS_STARTED], 1	;@001DE
	ret	;@001E4

; UNUSED_FATAL_19: nothing calls this (fatal message 19h).
UNUSED_FATAL_19:	xor	ax, ax	;@001E5
	push	ax	;@001E7
	mov	ax, M_NOT_ENOUGH_MEMORY	;@001E8
	push	ax	;@001EB
	call	FATAL	;@001EC

; STARTUP: keep the environment segment (DGROUP:0) and the PSP, set DS to TLINK's
; tables, install CTRL_BREAK_HANDLER.
STARTUP:	mov	ax, 1A7h	;@001EF
	mov	ds, ax	;@001F2
	mov	ax, word ptr es:[2Ch]	;@001F4
	mov	word ptr ds:[0], ax	;@001F8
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
	mov	dx, 14Fh	;@00212
	mov	ax, 2523h	;@00215
	int	21h	;@00218
	pop	ds	;@0021A
	mov	word ptr ds:[PSP_SEGMENT], es	;@0021B
	mov	word ptr ds:[CMDLINE_TAIL_OFFSET], 80h	;@0021F
	mov	bx, word ptr es:[2]	;@00225
	ret	;@0022A
CHECK_MEMORY:	mov	word ptr ds:[TABLE_ALLOC_PTR], 0B8C0h	;@0022B
	mov	ax, word ptr ds:[TABLE_ALLOC_PTR]	;@00231
	add	ax, 4418h	;@00234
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
	mov	cx, 0B8C0h	;@0025B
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
	mov	ax, word ptr es:[bx+1Ah]	;@00328
	mov	dx, word ptr es:[bx+1Ch]	;@0032C
@@1:	pop	cx	;@00330
	pop	bx	;@00331
	ret	;@00332
@@2:	xor	ax, ax	;@00333
	cwd	;@00335
	jmp	@@1	;@00336
	db	8 dup (0)	;@00338

; GET_CHAR: the next character of the command line or response file (one character
; can be pushed back in [11Ah]).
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
	mov	al, byte ptr es:[bx+80h]	;@0037C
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

; PARSE_OPTION: one command-line option (/m, /s, /x, /P=size, /A=size, ...).
PARSE_OPTION:	push	bx	;@00413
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
	mov	ah, byte ptr cs:[bx+8DFh]	;@0043F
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
	mov	ah, byte ptr cs:[bx+8DFh]	;@004BC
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
	cmp	byte ptr cs:[bx+8DFh], 2	;@005B4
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
	db	0E9h, 7Eh, 0	; jmp near ptr @@54	;@005EB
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
	cmp	byte ptr cs:[bx+8DFh], 1	;@0085F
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
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0	;@008DF
	db	0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 2, 0, 2, 2, 2, 2, 2, 2, 2
	db	0, 1, 3, 1, 2, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 0, 0, 0
	db	0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 0, 2, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 2
	db	2, 0, 'tlink.cfg', 0

; READ_CONFIG: the options in TLINK.CFG (looked for with SEARCH_FILE), before the
; command line's.
READ_CONFIG:	push	bp	;@00969
	mov	bp, sp	;@0096A
	sub	sp, 8Ah	;@0096C
	mov	word ptr [bp-2], bx	;@00970
	mov	word ptr [bp-4], si	;@00973
	mov	byte ptr [bp-8], 0	;@00976
	mov	word ptr [bp-6], di	;@0097A
	mov	byte ptr ds:[FIELD_NAME_COUNT], 0	;@0097D
	cmp	byte ptr ds:[CONFIG_FILE_STATE], 0FFh	;@00982
	je	@@1	;@00987
	jmp	@@4	;@00989
@@1:	push	cs	;@0098C
	mov	ax, 95Fh	;@0098D
	push	ax	;@00990
	call	SEARCH_FILE	;@00991
	jb	@@2	;@00994
	push	ss	;@00996
	lea	ax, [bp-8Ah]	;@00997
	push	ax	;@0099B
	push	cs	;@0099C
	mov	ax, 95Fh	;@0099D
	push	ax	;@009A0
	call	far ptr PM_0CCDA	;@009A1
	jmp	short @@3	;@009A6
@@2:	mov	ah, 30h	;@009A8
	int	21h	;@009AA
	cmp	al, 3	;@009AC
	jb	@@4	;@009AE
	call	FIND_PROGRAM_PATH	;@009B0
	jb	@@4	;@009B3
	push	ss	;@009B5
	lea	cx, [bp-8Ah]	;@009B6
	push	cx	;@009BA
	push	ss	;@009BB
	push	cx	;@009BC
	push	dx	;@009BD
	push	ax	;@009BE
	call	far ptr PM_0CCDA	;@009BF
	call	far ptr PM_0CC49	;@009C4
	push	ss	;@009C9
	pop	es	;@009CA
	lea	di, [bp-8Ah]	;@009CB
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
	mov	si, 95Fh	;@009E1
	mov	cx, 0Ah	;@009E4
	rep movsb	;@009E7
	xor	ax, ax	;@009E9
	stosb	;@009EB
	pop	ds	;@009EC
	push	ss	;@009ED
	lea	ax, [bp-8Ah]	;@009EE
	push	ax	;@009F2
	call	SEARCH_FILE	;@009F3
	jb	@@4	;@009F6
@@3:	mov	byte ptr ds:[CONFIG_FILE_STATE], 1	;@009F8
	push	ds	;@009FD
	push	ss	;@009FE
	pop	ds	;@009FF
	lea	dx, [bp-8Ah]	;@00A00
	mov	ax, 3D00h	;@00A04
	call	OPEN_FILE	;@00A07
	pop	ds	;@00A0A
	mov	word ptr ds:[RESPONSE_FILE_HANDLE], ax	;@00A0B
	mov	byte ptr ds:[END_OF_INPUT], 0	;@00A0E
	mov	byte ptr ds:[AFTER_SEPARATOR], 1	;@00A13
@@4:	mov	byte ptr ds:[NAME_HAS_EXTENSION], 0	;@00A18
@@5:	call	PARSE_OPTION	;@00A1D
	jb	@@5	;@00A20
	lahf	;@00A22
	je	@@6	;@00A23
	cmp	word ptr [bp-2], 0	;@00A25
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
	mov	bx, word ptr [bp-6]	;@00A3E
	mov	word ptr [bx], di	;@00A41
	mov	word ptr [bp-6], di	;@00A43
	push	ax	;@00A46
	xor	ax, ax	;@00A47
	stosw	;@00A49
	pop	ax	;@00A4A
	mov	bx, di	;@00A4B
@@7:	sahf	;@00A4D
	je	@@11	;@00A4E
	mov	si, word ptr [bp-2]	;@00A50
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
	mov	word ptr [bp-2], 0	;@00A75
	jmp	short @@14	;@00A7A
@@11:	mov	word ptr [bp-2], 0	;@00A7C
@@12:	stosb	;@00A81
	push	es	;@00A82
	call	PARSE_OPTION	;@00A83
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
	mov	si, word ptr [bp-4]	;@00AC0
	push	ds	;@00AC3
	push	cs	;@00AC4
	pop	ds	;@00AC5
	rep movsb	;@00AC6
	pop	ds	;@00AC8
	xor	al, al	;@00AC9
	stosb	;@00ACB
	mov	byte ptr [bp-8], 1	;@00ACC
@@15:	inc	byte ptr ds:[FIELD_NAME_COUNT]	;@00AD0
	mov	word ptr ds:[TABLE_ALLOC_PTR], di	;@00AD4
	cmp	ah, 2	;@00AD8
	jae	@@16	;@00ADB
	jmp	@@4	;@00ADD
@@16:	mov	bl, byte ptr [bp-8]	;@00AE0
	mov	sp, bp	;@00AE3
	pop	bp	;@00AE5
	ret	;@00AE6

; GET_OPTIONS: the option defaults, then the command line (and response files).
GET_OPTIONS:	mov	di, 120h	;@00AE7
	mov	cx, 28h	;@00AEA
	xor	ax, ax	;@00AED
	push	ds	;@00AEF
	pop	es	;@00AF0
	rep stosb	;@00AF1
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@00AF3
	mov	word ptr ds:[PACK_CODE_LIMIT], 2000h	;@00AF8
	mov	word ptr ds:[NE_SEGMENT_ALIGNMENT], 200h	;@00AFE
	mov	word ptr ds:[DATA_SEGMENT_PTR], 10h	;@00B04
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
	mov	si, 106Bh	;@00B33
	mov	di, 138h	;@00B36
	xor	bx, bx	;@00B39
	call	READ_CONFIG	;@00B3B
	cmp	byte ptr ds:[FIELD_NAME_COUNT], 0	;@00B3E
	je	SHOW_SYNTAX	;@00B43
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 0	;@00B45
	mov	si, 1083h	;@00B4A
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@00B4D
	je	@@1	;@00B52
	mov	si, 1073h	;@00B54
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@00B57
	je	@@1	;@00B5C
	mov	si, 106Fh	;@00B5E
@@1:	mov	di, 13Ah	;@00B61
	mov	bx, word ptr ds:[OBJ_FILE_LIST]	;@00B64
	call	READ_CONFIG	;@00B68
	mov	byte ptr ds:[OUTPUT_EXT_DEFAULTED], bl	;@00B6B
	mov	byte ptr ds:[OUTPUT_NAME_KNOWN], 1	;@00B6F
	mov	si, 1077h	;@00B74
	mov	di, 13Ch	;@00B77
	mov	bx, word ptr ds:[OUTPUT_NAME_LIST]	;@00B7A
	call	READ_CONFIG	;@00B7E
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 1	;@00B81
	mov	si, 107Bh	;@00B86
	mov	di, 13Eh	;@00B89
	xor	bx, bx	;@00B8C
	call	READ_CONFIG	;@00B8E
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 0	;@00B91
	mov	si, 107Fh	;@00B96
	mov	di, 140h	;@00B99
	xor	bx, bx	;@00B9C
	call	READ_CONFIG	;@00B9E
	ret	;@00BA1

; SHOW_SYNTAX: TLINK's usage text, when it is run without arguments.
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
	call	FINISH	;@01068
	db	'.obj.exe.dll.map.lib.def.com', 0, 0, 0, 0, 0, 0, 0, 0, 0, 80h	;@0106B
	db	3Eh
	db	0D2h, 3, 2	;@01092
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
	mov	word ptr es:[di+10h], bx	;@010F2
	lodsb	;@010F6
	or	byte ptr es:[di+0Fh], al	;@010F7
	ret	;@010FB

; BAD_COMENT_E2, BAD_COMENT_E4: the exits of P1_COMENT_E2 and P1_COMENT_E4 for a record
; that overruns its end; two NOPs that fall into BAD_COMENT.
BAD_COMENT_E2:	nop	;@010FC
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
@@2:	inc	word ptr [di+1Ah]	;@0110F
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
	db	1, 1, 1, 1, 2, 2, 2, 1, 2, 2, 2, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1	;@01127
	db	1, 1, 1, 1, 1, 1, 2, 2, 1, 1, 1, 2, 2, 2, 1, 1, 1, 1, 1, 1, 2
	db	1, 1, 0, 2, 1, 0, 2, 0, 0, 2, 1, 1

; P1_COMENT_E3: pass 1, Borland COMENT class E3h (debug information).
P1_COMENT_E3:	cmp	byte ptr [si], 80h	;@0115D
	sbb	si, -2	;@01160
	lodsb	;@01163
	cbw	;@01164
	add	si, ax	;@01165
	lodsw	;@01167
	lodsb	;@01168
	mov	bx, 1127h	;@01169
	xlat	byte ptr cs:[bx]	;@0116C
	cbw	;@0116E
	add	word ptr [di+18h], ax	;@0116F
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
@@2:	inc	word ptr [di+1Ah]	;@01196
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
	inc	word ptr [di+20h]	;@01208
	call	MARK_EXTERN_USED	;@0120B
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
	inc	word ptr es:[di+8]	;@0122E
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
	inc	word ptr es:[di+6]	;@0127C
	pop	di	;@01280
	jmp	short @@5	;@01281
@@4:	inc	word ptr [di+1Ch]	;@01283
@@5:	pop	bx	;@01286
	and	ax, 7	;@01287
	add	si, ax	;@0128A
	jmp	COUNT_DEBUG_SYMBOLS	;@0128C
	db	92h, 82h, 2, 2, 1, 4, 0, 0	;@0128E

; P1_COMENT_E6: pass 1, Borland COMENT class E6h (debug information).
P1_COMENT_E6:	mov	bx, 128Eh	;@01296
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
	inc	word ptr [di+24h]	;@012B7
@@2:	mov	word ptr ds:[CURRENT_SOURCE_FILE], 1	;@012BA
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh	;@012C0
	ret	;@012C6

; P1_COMENT_SKIP: pass 1, a Borland COMENT class TLINK has nothing to do with.
P1_COMENT_SKIP:	ret	;@012C7

; P1_COMENT_EA: pass 1, Borland COMENT class EAh (debug information).
P1_COMENT_EA:	lodsw	;@012C8
	mov	byte ptr [di+30h], al	;@012C9
	mov	byte ptr [di+31h], ah	;@012CC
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
@@2:	mov	word ptr es:[di+10h], bx	;@0132F
	lodsb	;@01333
	or	byte ptr es:[di+0Fh], al	;@01334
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
@@1:	add	word ptr [di+2Ch], ax	;@01349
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
@@3:	add	word ptr [di+2Eh], ax	;@01368
	inc	word ptr [di+2Ah]	;@0136B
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
	call	MARK_EXTERN_USED	;@01392
	mov	ax, word ptr ds:[RECORD_END]	;@01395
	sub	ax, si	;@01398
	shr	ax, 1	;@0139A
	pop	di	;@0139C
	add	word ptr [di+32h], ax	;@0139D
	inc	word ptr [di+34h]	;@013A0
@@2:	mov	si, word ptr ds:[RECORD_END]	;@013A3
	ret	;@013A7
@@3:	add	sp, 2	;@013A8
	call	FIND_DEBUG_SCOPE	;@013AB
	mov	ax, word ptr ds:[RECORD_END]	;@013AE
	sub	ax, si	;@013B1
	shr	ax, 1	;@013B3
	add	word ptr es:[di+0Ch], ax	;@013B5
	inc	word ptr es:[di+0Eh]	;@013B9
	jmp	@@2	;@013BD
	db	90h, 10h, 0C7h, 10h, 1, 11h, 5Dh, 11h, 8Ah, 11h, 0E3h, 11h, 96h	;@013BF
	db	12h, 9Dh, 12h, 0A4h, 12h, 0C7h, 12h, 0C8h, 12h, 0D0h, 12h, 0FBh
	db	12h, 39h, 13h, 75h, 13h, 0C7h, 12h, 0C7h, 12h, 0C7h, 12h, 0C7h
	db	12h, 0C7h, 12h, 0C7h, 12h, 0C7h, 12h, 0C7h, 12h, 0C7h, 12h, 6Fh
	db	13h

; FLAG_USED_EXTERNS: at the end of a module, flag the externals whose bit is set as used.
FLAG_USED_EXTERNS:	mov	si, 18Ah	;@013F1
	mov	cx, word ptr ds:[MODULE_DEBUG_SEGMENTS]	;@013F4
	mov	di, word ptr ds:[MODULE_SEGMENT_BASE]	;@013F8
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@013FC
	mov	dx, word ptr ds:[SEGDEF_TABLE_END]	;@01400
	mov	ax, 1	;@01404
@@1:	test	word ptr [si], ax	;@01407
	je	@@2	;@01409
	mov	byte ptr es:[di+9], 1	;@0140B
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
@@1:	mov	dx, 29Ch	;@0154B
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
	call	word ptr cs:[bx+13BFh]	;@0158A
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
	call	FLAG_USED_EXTERNS	;@016DB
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
	mov	cx, word ptr cs:[bx+5750h]	;@0170A
	push	bx	;@0170F
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]	;@01710
	les	di, dword ptr [bx+2]	;@01714
	add	di, cx	;@01717
	cmp	di, word ptr [bx]	;@01719
	jbe	@@8	;@0171B
	call	POOL_ALLOC_CHAIN	;@0171D
	pop	bx	;@01720
	jae	@@9	;@01721
	call	TABLE_OVERFLOW	;@01723
@@8:	xchg	word ptr [bx+2], di	;@01726
	pop	bx	;@01729
@@9:	mov	word ptr ds:[LAST_MODULE_ENTRY], di	;@0172A
	mov	si, di	;@0172E
	and	si, 3	;@01730
	shl	si, 1	;@01733
	shl	si, 1	;@01735
	shl	si, 1	;@01737
	lea	si, [si+MODULE_POOLS]	;@01739
	mov	si, word ptr [si+2]	;@0173D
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
	mov	word ptr [si+2], 0FF80h	;@01763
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

; ALLOC_SYMBOL: room for a symbol entry ([48Eh] bytes) in the symbol pool ([758h]), cleared.
ALLOC_SYMBOL:	push	ax	;@017A8
	push	cx	;@017A9
	mov	cx, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@017AA
	push	bx	;@017AE
	mov	bx, word ptr ds:[SYMBOL_POOL_CURRENT]	;@017AF
	les	di, dword ptr [bx+2]	;@017B3
	add	di, cx	;@017B6
	cmp	di, word ptr [bx]	;@017B8
	ja	@@2	;@017BA
	xchg	word ptr [bx+2], di	;@017BC
	pop	bx	;@017BF
@@1:	mov	word ptr ds:[LAST_SYMBOL], di	;@017C0
	push	di	;@017C4
	mov	al, 0	;@017C5
	cld	;@017C7
	rep stosb	;@017C8
	pop	di	;@017CA
	dec	word ptr es:[di+8]	;@017CB
	dec	word ptr es:[di+0Ah]	;@017CF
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
	or	byte ptr es:[di+0Eh], dl	;@017EA
	mov	word ptr es:[di+0Ch], bx	;@017EE
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@017F2
	mov	word ptr es:[di+2], ax	;@017F5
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
; the segment's 10-byte entry, or the frame word for an absolute base (DL = 2), or FFFFh
; for an index above 4000h.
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

; NAME_SYMBOL_WORD: for the name entry BX, the word at +2 of its symbol, in SI.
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
	mov	si, word ptr es:[si+2]	;@018CD
	ret	;@018D1

; DEFINE_PUBLIC: enter a public name; a second definition is an error (or a warning,
; for a library module or with /d).
DEFINE_PUBLIC:	cmp	word ptr es:[bx], -1	;@018D2
	je	@@1	;@018D6
	jmp	@@6	;@018D8
@@1:	call	ALLOC_SYMBOL	;@018DB
@@2:	mov	word ptr ds:[LAST_SYMBOL], di	;@018DE
	mov	ax, word ptr ds:[PUBDEF_BASE_SEGMENT]	;@018E2
	mov	word ptr es:[di], ax	;@018E5
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@018E8
	mov	word ptr es:[di+2], ax	;@018EB
	mov	ax, word ptr ds:[PUBLIC_OFFSET]	;@018EF
	mov	word ptr es:[di+4], ax	;@018F2
	mov	ax, word ptr ds:[PUBLIC_OFFSET+2]	;@018F6
	mov	word ptr es:[di+6], ax	;@018F9
	mov	word ptr es:[di+0Ch], bx	;@018FD
	mov	al, byte ptr ds:[PUBLIC_FLAGS]	;@01901
	mov	byte ptr es:[di+0Eh], al	;@01904
	test	al, 2	;@01908
	je	@@3	;@0190A
	mov	byte ptr es:[di+0Fh], 5	;@0190C
@@3:	mov	dx, 0FFFFh	;@01911
	push	bx	;@01914
	test	al, 2	;@01915
	jne	@@4	;@01917
	mov	bx, word ptr ds:[PUBDEF_BASE_SEGMENT]	;@01919
	mov	cx, word ptr ds:[OVERLAY_CLASS_NAME]	;@0191D
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@01921
	cmp	cx, word ptr es:[bx+2]	;@01925
	jne	@@4	;@01929
	mov	dx, di	;@0192B
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0192D
	xchg	word ptr es:[bx+4], dx	;@01931
	push	di	;@01935
	and	di, 3	;@01936
	shl	di, 1	;@01939
	shl	di, 1	;@0193B
	shl	di, 1	;@0193D
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@0193F
	pop	di	;@01943
	mov	word ptr es:[di+0Ah], dx	;@01944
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
	test	byte ptr es:[di+0Eh], 18h	;@0196E
	je	@@8	;@01973
	test	byte ptr es:[di+0Eh], 10h	;@01975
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
	cmp	byte ptr es:[si+3], 40h	;@019B6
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

; P1_PUBDEF_NAMES: the names of a PUBDEF or LPUBDEF record.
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

; MARK_EXTERN_USED: set the bit of external index BX in the bitmap at 18Ah (counting new
; ones in [54Eh]).
MARK_EXTERN_USED:	push	si	;@01AAD
	dec	bx	;@01AAE
	cmp	bx, 400h	;@01AAF
	jae	@@2	;@01AB3
	mov	si, bx	;@01AB5
	and	si, 7	;@01AB7
	shr	bx, 1	;@01ABA
	shr	bx, 1	;@01ABC
	shr	bx, 1	;@01ABE
	mov	al, byte ptr cs:[si+1AD8h]	;@01AC0
	test	byte ptr [bx+EXTERN_USED_BITMAP], al	;@01AC5
	jne	@@1	;@01AC9
	inc	word ptr ds:[MODULE_DEBUG_SEGMENTS]	;@01ACB
	or	byte ptr [bx+EXTERN_USED_BITMAP], al	;@01ACF
@@1:	pop	si	;@01AD3
	ret	;@01AD4
@@2:	call	BAD_OBJECT	;@01AD5
	db	1, 2, 4, 8, 10h, 20h, 40h, 80h	;@01AD8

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
@@2:	call	MARK_EXTERN_USED	;@01B1C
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
	inc	word ptr es:[di+2]	;@01B56
	mov	word ptr ds:[CURRENT_SOURCE_FILE], 0	;@01B5A
@@7:	mov	ax, word ptr ds:[RECORD_END]	;@01B60
	sub	ax, si	;@01B63
	shr	ax, 1	;@01B65
	shr	ax, 1	;@01B67
	add	word ptr es:[di+4], ax	;@01B69
	cmp	byte ptr es:[di+10h], 0	;@01B6D
	jne	@@8	;@01B72
	mov	byte ptr es:[di+10h], 2	;@01B74
@@8:	inc	word ptr es:[di+0Ah]	;@01B79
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
	mov	word ptr es:[di+2], dx	;@01BA5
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

; P1_SEGDEF: pass 1, SEGDEF (98h).
P1_SEGDEF:	call	ALLOC_SEGMENT_ENTRY	;@01BFB
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@01BFE
	mov	word ptr es:[di+4], ax	;@01C01
	lodsb	;@01C05
	mov	byte ptr es:[di+9], al	;@01C06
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
	mov	word ptr es:[di+6], ax	;@01C23
	xchg	ax, cx	;@01C27
	mov	ax, 2	;@01C28
	and	al, byte ptr es:[di+9]	;@01C2B
	shr	ax, 1	;@01C2F
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@01C31
	je	@@3	;@01C36
	lodsw	;@01C38
@@3:	or	cl, al	;@01C39
	mov	byte ptr es:[di+8], al	;@01C3B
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
	mov	al, byte ptr es:[si+2]	;@01CC0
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
	mov	word ptr es:[di+2], cx	;@01DA6
	jmp	SKIP_RECORD	;@01DAA
@@7:	xor	bx, bx	;@01DAD
	jmp	@@5	;@01DAF

; P1_SCAN_FIXUPS: walk the fixups of the FIXUPP record in the buffer at 0C4Eh.
P1_SCAN_FIXUPS:	push	cx	;@01DB1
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
	jne	COUNT_RELOCATION	;@01DF0
	pop	dx	;@01DF2
	mul	dx	;@01DF3
	and	dx, dx	;@01DF5
	jne	COUNT_RELOCATION	;@01DF7
	stc	;@01DF9
	ret	;@01DFA
@@7:	pop	dx	;@01DFB
	pop	dx	;@01DFC
	clc	;@01DFD
	ret	;@01DFE

; COUNT_RELOCATION: one more relocation for the EXE header, or "Relocation table overflow".
COUNT_RELOCATION:	xor	ax, ax	;@01DFF
	push	ax	;@01E01
	mov	ax, M_RELOC_TABLE_OVERFLOW	;@01E02
	push	ax	;@01E05
	call	FATAL	;@01E06

; P1_FIXUPP: pass 1, FIXUPP (9Ch).
P1_FIXUPP:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@01E09
	je	@@1	;@01E0E
	jmp	FIXUPP_THREADS	;@01E10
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
	call	P1_SCAN_FIXUPS	;@01E65
	dec	ax	;@01E68
	add	cx, ax	;@01E69
	jae	@@8	;@01E6B
	jmp	COUNT_RELOCATION	;@01E6D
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
	add	word ptr es:[bx+6], cx	;@01EAE
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@01EB2
	mov	ax, word ptr es:[bx+2]	;@01EB6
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
	add	word ptr es:[bx+0Ah], cx	;@01EDA
@@15:	jmp	SKIP_RECORD	;@01EDE
@@16:	add	si, 2	;@01EE1
	add	si, word ptr ds:[DISP_EXTRA_BYTES]	;@01EE4
	jmp	@@10	;@01EE8
@@17:	cmp	al, 40h	;@01EEA
	jae	@@9	;@01EEC
	add	si, 2	;@01EEE
	add	si, word ptr ds:[DISP_EXTRA_BYTES]	;@01EF1
	jmp	@@9	;@01EF5

; DECODE_START: the start address in a MODEND record (its frame and target).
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

; READ_FIXDAT: decode the fix data of a FIXUPP subrecord at SI: the frame and target
; (explicit, or from the threads at 232h/236h) and the target displacement (a doubleword when
; 41Eh is set).
READ_FIXDAT:	push	bp	;@01F6E
	mov	bp, sp	;@01F6F
	sub	sp, 4	;@01F71
	push	dx	;@01F74
	xor	ax, ax	;@01F75
	mov	word ptr [bp-2], ax	;@01F77
	mov	word ptr [bp-4], ax	;@01F7A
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
	mov	word ptr [bp-2], dx	;@01FB8
	add	si, 2	;@01FBB
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@01FBE
	je	@@10	;@01FC3
	mov	dx, word ptr [si]	;@01FC5
	mov	word ptr [bp-4], dx	;@01FC7
	add	si, 2	;@01FCA
	jmp	short @@10	;@01FCD
@@4:	test	ah, 4	;@01FCF
	jne	@@5	;@01FD2
	mov	dx, word ptr [si]	;@01FD4
	mov	word ptr [bp-2], dx	;@01FD6
	add	si, 2	;@01FD9
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@01FDC
	je	@@5	;@01FE1
	mov	dx, word ptr [si]	;@01FE3
	mov	word ptr [bp-4], dx	;@01FE5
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
	db	0E9h, 7Eh, 0	;@02030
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
	mov	ax, word ptr es:[bx+0Ch]	;@02064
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
	les	di, dword ptr [bx+2]	;@0208E
	add	di, 4	;@02091
	cmp	di, word ptr [bx]	;@02094
	jbe	@@16	;@02096
	call	POOL_ALLOC_CHAIN	;@02098
	pop	bx	;@0209B
	jae	@@17	;@0209C
	call	TABLE_OVERFLOW	;@0209E
@@16:	xchg	word ptr [bx+2], di	;@020A1
	pop	bx	;@020A4
@@17:	mov	word ptr es:[di], ax	;@020A5
	mov	word ptr es:[di+2], bx	;@020A8
	jmp	short @@20	;@020AC
@@18:	inc	cx	;@020AE
	jmp	@@14	;@020AF
@@19:	inc	cx	;@020B1
@@20:	pop	dx	;@020B2
	mov	sp, bp	;@020B3
	pop	bp	;@020B5
	ret	;@020B6

; FIXUPP_THREADS: a FIXUPP record's thread subrecords (the frame and target threads).
FIXUPP_THREADS:	mov	ax, word ptr ds:[DATA_RECORD_32BIT]	;@020B7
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
	call	P1_SCAN_FIXUPS	;@02147
	dec	ax	;@0214A
	add	cx, ax	;@0214B
	jae	@@8	;@0214D
	jmp	COUNT_RELOCATION	;@0214F
@@8:	cmp	si, word ptr ds:[RECORD_END]	;@02152
	jae	@@9	;@02156
	jmp	@@7	;@02158
@@9:	mov	bx, word ptr ds:[DATA_SEGMENT_ENTRY]	;@0215A
	cmp	bx, -1	;@0215E
	je	@@11	;@02161
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@02163
	add	word ptr es:[bx+6], cx	;@02167
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0216B
	mov	ax, word ptr es:[bx+2]	;@0216F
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
	add	word ptr es:[bx+0Ah], cx	;@02193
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
	test	byte ptr es:[bx+9], 0E0h	;@02211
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

; LIBRARY_HEADER: a library's header record (F0h, also A4h), both passes.
LIBRARY_HEADER:	mov	ax, word ptr ds:[RECORD_END]	;@02246
	sub	ax, si	;@02249
	add	ax, 4	;@0224B
	mov	di, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@0224E
	mov	word ptr [di+6], ax	;@02252
	mov	word ptr ds:[LIBRARY_PAGE_SIZE], ax	;@02255
	lodsw	;@02258
	mov	word ptr ds:[LIBRARY_DICT_POS], ax	;@02259
	mov	word ptr [di+2], ax	;@0225C
	xchg	ax, dx	;@0225F
	lodsw	;@02260
	mov	word ptr ds:[LIBRARY_DICT_POS+2], ax	;@02261
	mov	word ptr [di+4], ax	;@02264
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

; CHECK_CONFLICT_1: warns that a module's name conflicts with another module's.
CHECK_CONFLICT_1:	push	bp	;@02294
	mov	bp, sp	;@02295
	sub	sp, 0Ah	;@02297
	or	al, 8	;@0229A
	mov	byte ptr [bp-2], al	;@0229C
	jmp	short @@2	;@0229F
@@1:	mov	sp, bp	;@022A1
	pop	bp	;@022A3
	jmp	SKIP_RECORD	;@022A4
@@2:	cmp	si, word ptr ds:[RECORD_END]	;@022A7
	jae	@@1	;@022AB
	test	byte ptr [bp-2], 4	;@022AD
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
@@5:	mov	word ptr [bp-6], ax	;@022D9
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
	cmp	word ptr [bp-6], -2	;@022FB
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
	call	far ptr PM_0BDA5	;@02324
@@12:	mov	word ptr [bp-8], ax	;@02329
	mov	word ptr [bp-0Ah], dx	;@0232C
	pop	bx	;@0232F
	cmp	word ptr es:[bx], -1	;@02330
	je	@@13	;@02334
	jmp	@@21	;@02336
@@13:	call	ALLOC_SYMBOL	;@02339
	mov	word ptr es:[di+0Ch], bx	;@0233C
@@14:	mov	word ptr ds:[LAST_SYMBOL], di	;@02340
	mov	ax, word ptr [bp-6]	;@02344
	mov	word ptr es:[di], ax	;@02347
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@0234A
	mov	word ptr es:[di+2], ax	;@0234D
	mov	al, byte ptr [bp-2]	;@02351
	mov	byte ptr es:[di+0Eh], al	;@02354
@@15:	push	di	;@02358
	push	word ptr es:[di+0Ah]	;@02359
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
	mov	word ptr es:[di+2], ax	;@0238D
	mov	ax, word ptr [bp-8]	;@02391
	mov	word ptr es:[di+6], ax	;@02394
	mov	ax, word ptr [bp-0Ah]	;@02398
	mov	word ptr es:[di+8], ax	;@0239B
	mov	ax, word ptr [bp-6]	;@0239F
	mov	word ptr es:[di+4], ax	;@023A2
	mov	ax, di	;@023A6
	pop	di	;@023A8
	push	di	;@023A9
	and	di, 3	;@023AA
	shl	di, 1	;@023AD
	shl	di, 1	;@023AF
	shl	di, 1	;@023B1
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@023B3
	pop	di	;@023B7
	xchg	word ptr es:[di+0Ah], ax	;@023B8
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
	test	byte ptr es:[di+0Eh], 18h	;@02415
	je	@@18	;@0241A
	test	byte ptr es:[di+0Eh], 8	;@0241C
	jne	@@22	;@02421
	jmp	@@14	;@02423
@@22:	cmp	word ptr [bp-6], -2	;@02426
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
	mov	di, word ptr es:[di+0Ah]	;@02446
	mov	es, word ptr ds:[COMMUNAL_LIST_SEG]	;@0244A
	push	word ptr es:[di+2]	;@0244E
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
	jmp	CHECK_CONFLICT_1	;@02494

; P1_LCOMDEF: pass 1, LCOMDEF (B8h).
P1_LCOMDEF:	mov	ax, 4	;@02497
	jmp	CHECK_CONFLICT_1	;@0249A
	db	0, 0, 0, '%s:%x', 0, '%s:%x%x', 0	;@0249D

; P2_NEW_MODULE: pass 2's set-up for the next module.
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
	lea	di, [bp-82h]	;@0251F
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
	mov	word ptr [bp-2], ax	;@02554
	cmp	byte ptr [si+10h], 0	;@02557
	je	@@8	;@0255B
	mov	ax, word ptr [si+24h]	;@0255D
	and	ax, ax	;@02560
	je	@@6	;@02562
	mov	bx, word ptr ds:[DEBUG_SOURCE_FILES_COUNT]	;@02564
	inc	bx	;@02568
@@6:	mov	cx, word ptr [si+28h]	;@02569
	jcxz	@@7	;@0256C
	mov	dx, word ptr ds:[DEBUG_CORRELATIONS_COUNT]	;@0256E
	inc	dx	;@02572
@@7:	push	ax	;@02573
	mov	ax, word ptr [si+30h]	;@02574
	mov	word ptr [bp-2], ax	;@02577
	pop	ax	;@0257A
	and	word ptr [bp-2], 0FF7Fh	;@0257B
@@8:	mov	word ptr [di+0Ah], ax	;@02580
	mov	word ptr [di+8], bx	;@02583
	mov	word ptr [di+0Eh], cx	;@02586
	mov	word ptr [di+0Ch], dx	;@02589
	mov	ax, word ptr [bp-2]	;@0258C
	mov	word ptr [di+2], ax	;@0258F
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

; P2_THEADR: pass 2, THEADR (80h).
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
	mov	bl, byte ptr es:[si+10h]	;@02601
	mov	bh, 0	;@02605
	mov	cx, word ptr cs:[bx+5750h]	;@02607
	mov	ax, 38h	;@0260C
	sub	ax, cx	;@0260F
	add	word ptr ds:[CURRENT_MODULE], cx	;@02611
	cmp	word ptr es:[si+0Ah], 2	;@02615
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
	jmp	MODEND_START	;@02688

; LOOKUP_NAME_SKIP: look up the name at SI (NAME_LOOKUP_COPY) and step SI past it;
; returns the entry in AX.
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

; LOOKUP_NAME: hash the name at SI and return its symbol entry (BX), if any.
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
	mov	ax, word ptr es:[bx+12h]	;@026C9
	ret	;@026CD
@@1:	xor	ax, ax	;@026CE
	ret	;@026D0

; P2_COMENT_E2: pass 2, Borland COMENT class E2h (debug information).
P2_COMENT_E2:	xor	dx, dx	;@026D1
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
	mov	word ptr [di+1], ax	;@026F7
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
@@4:	mov	word ptr [di+3], bx	;@0271B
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
	mov	word ptr [di+1], ax	;@02738
	lodsw	;@0273B
	mov	word ptr [di+3], ax	;@0273C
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
	db	'#9(', 1Eh, 16h, 28h, 1Fh, 16h, 28h, 15h, 54h, 28h, 16h, 54h, 28h	;@02761
	db	1Ah, 1Dh, '("t($q(.', 0DCh, '(4T(5T(-', 2, ')3^) ', 0F2h, 27h
	db	21h, 0F2h, 27h, 17h, 'T(0', 0B6h, 28h, 18h, 54h, 28h, 19h, 54h
	db	28h, 1Bh, 0F8h, 27h, 8Dh, 28h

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
	mov	word ptr [bx+1], ax	;@027CA
	lodsw	;@027CD
	mov	word ptr [bx+3], ax	;@027CE
	lodsb	;@027D1
	mov	byte ptr [bx], al	;@027D2
	mov	di, 2761h	;@027D4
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
	lea	di, [bx+5]	;@027E7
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
	mov	word ptr [di+1], bx	;@0282C
	cmp	bx, 18h	;@0282F
	jb	E3_WRITE_ENTRY	;@02832
	add	word ptr [di+1], dx	;@02834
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
	mov	word ptr [di+2], ax	;@028D4
	mov	cx, 10h	;@028D7
	jmp	E3_STORE_INDEX	;@028DA

; E3_TYPE_2E: kind 2Eh.
E3_TYPE_2E:	mov	ax, word ptr [bx+1]	;@028DC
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
	mov	word ptr [di+1], bx	;@028F9
	pop	ax	;@028FC
	mov	word ptr ds:[E3_TYPE_2E_VALUE], ax	;@028FD
	jmp	E3_WRITE_AX	;@02900

; E3_TYPE_2D: kind 2Dh, with an optional range and a name.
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
	mov	al, byte ptr es:[si+8]	;@0298E
	mov	ah, byte ptr es:[di+8]	;@02992
	and	ax, 303h	;@02996
	cmp	ah, al	;@02999
	jne	@@1	;@0299B
	mov	ax, word ptr es:[si+6]	;@0299D
	cmp	ax, word ptr es:[di+6]	;@029A1
	jne	@@1	;@029A5
	mov	ax, word ptr es:[si+4]	;@029A7
	cmp	ax, word ptr es:[di+4]	;@029AB
@@1:	pop	es	;@029AF
	pop	ax	;@029B0
	ret	;@029B1

; SORT_DEBUG_ENTRIES: sort the module's debug-information entries ([367h] of them).
SORT_DEBUG_ENTRIES:	push	bp	;@029B2
	mov	cx, word ptr ds:[LOCAL_SYMBOL_COUNT]	;@029B3
	jcxz	@@3	;@029B7
	cmp	cx, 1	;@029B9
	je	@@1	;@029BC
	shl	cx, 1	;@029BE
	mov	bp, 2988h	;@029C0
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
	cmp	word ptr es:[di+14h], -1	;@02A0F
	jne	@@4	;@02A14
	mov	ax, word ptr ds:[DEBUG_CLASSES_COUNT]	;@02A16
	inc	ax	;@02A19
	sub	ax, word ptr es:[di+12h]	;@02A1A
	mov	word ptr es:[di+14h], ax	;@02A1E
@@4:	pop	bp	;@02A22
	ret	;@02A23

; FIND_DEBUG_SEGMENT: for segment entry BX, find its record in the debug segment table (16-byte
; entries at 371h, in chunks of FF0h bytes); keeps the record's offset in 395h and the
; segment's length in 397h, and returns its number (from 1) in AX.
FIND_DEBUG_SEGMENT:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@02A24
	mov	cx, word ptr es:[bx+6]	;@02A28
	mov	al, byte ptr es:[bx+9]	;@02A2C
	and	ax, 0FFh	;@02A30
	je	@@2	;@02A33
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@02A35
	mov	bx, word ptr es:[bx+4]	;@02A39
	push	bx	;@02A3D
	and	bx, 3	;@02A3E
	shl	bx, 1	;@02A41
	shl	bx, 1	;@02A43
	shl	bx, 1	;@02A45
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@02A47
	pop	bx	;@02A4B
	mov	bx, word ptr es:[bx+16h]	;@02A4C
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
@@3:	mov	word ptr ds:[DEBUG_SEGMENT_LENGTH], cx	;@02A71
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
@@2:	mov	byte ptr [bp-8], 0	;@02A9E
	xor	ax, ax	;@02AA2
@@3:	mov	word ptr [bp-2], bx	;@02AA4
	mov	word ptr [bp-4], ax	;@02AA7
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
	mov	word ptr es:[bx+4], ax	;@02ACB
@@4:	mov	word ptr [bp-6], bx	;@02ACF
	inc	word ptr ds:[DEBUG_SCOPES_COUNT]	;@02AD2
	mov	ax, word ptr ds:[DEBUG_SCOPES_COUNT]	;@02AD6
	mov	word ptr es:[bx+10h], ax	;@02AD9
	mov	ax, word ptr ds:[DEBUG_SCOPES_POS]	;@02ADD
	mov	word ptr es:[bx+0Ch], ax	;@02AE0
	mov	ax, word ptr ds:[DEBUG_SCOPES_POS+2]	;@02AE4
	mov	word ptr es:[bx+0Eh], ax	;@02AE7
	mov	ax, word ptr ds:[DEBUG_CLASSES_COUNT]	;@02AEB
	inc	ax	;@02AEE
	mov	word ptr es:[bx+12h], ax	;@02AEF
	mov	word ptr es:[bx+14h], 0FFFFh	;@02AF3
	add	word ptr ds:[DEBUG_SCOPES_POS], 0Ch	;@02AF9
	adc	word ptr ds:[DEBUG_SCOPES_POS+2], 0	;@02AFE
	mov	bx, word ptr [bp-2]	;@02B03
	push	si	;@02B06
	push	es	;@02B07
	cmp	byte ptr [bp-8], 0	;@02B08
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
	mov	ax, word ptr [bp-4]	;@02B2E
	and	ax, ax	;@02B31
	je	@@7	;@02B33
	mov	word ptr ds:[DEBUG_SEGMENT_LENGTH], ax	;@02B35
@@7:	mov	si, word ptr ds:[DEBUG_SEGMENT_RECORD]	;@02B38
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@02B3C
	cmp	word ptr es:[si+0Ah], 0	;@02B40
	jne	@@8	;@02B45
	mov	ax, word ptr ds:[DEBUG_SCOPES_COUNT]	;@02B47
	mov	word ptr es:[si+8], ax	;@02B4A
@@8:	inc	word ptr es:[si+0Ah]	;@02B4E
	pop	es	;@02B52
	pop	si	;@02B53
	lodsw	;@02B54
	mov	bx, word ptr [bp-6]	;@02B55
	mov	word ptr es:[bx+8], ax	;@02B58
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
	mov	ax, word ptr es:[bx+2]	;@02B8A
	cmp	ax, word ptr ds:[PASS2_MODULE]	;@02B8E
	jne	@@11	;@02B92
	mov	ax, word ptr es:[bx+4]	;@02B94
	mov	bx, word ptr es:[bx]	;@02B98
	mov	byte ptr [bp-8], 0FFh	;@02B9B
	jmp	@@3	;@02B9F
@@11:	inc	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@02BA2
	mov	word ptr ds:[E5_SCOPE_STATE], 1	;@02BA6
	mov	si, word ptr ds:[RECORD_END]	;@02BAC
	jmp	@@9	;@02BB0

; SEGMENT_INDEX_BASE: for segment index BX of the module, its base: AX = the segment's
; frame and BX = 1 for a plain segment; for an absolute or common one, the result of FRAME_OF_SEGMENT
; with BX = 0.
SEGMENT_INDEX_BASE:	dec	bx	;@02BB2
	xchg	ax, bx	;@02BB3
	mov	ah, 0Ah	;@02BB4
	mul	ah	;@02BB6
	xchg	ax, bx	;@02BB8
	mov	si, bx	;@02BB9
	add	si, word ptr ds:[MODULE_SEGMENT_BASE]	;@02BBB
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@02BBF
	mov	al, byte ptr es:[si+9]	;@02BC3
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@02BC7
	mov	cx, word ptr es:[si+6]	;@02BCB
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
@@3:	mov	word ptr [di+2], bx	;@02C59
	lodsb	;@02C5C
	mov	byte ptr [di+8], al	;@02C5D
	and	ax, 7	;@02C60
	mov	bx, ax	;@02C63
	shl	bx, 1	;@02C65
	call	word ptr cs:[bx+2CB5h]	;@02C67
	push	si	;@02C6C
	mov	si, 290h	;@02C6D
	mov	cx, 9	;@02C70
	mov	al, byte ptr [si+8]	;@02C73
	and	al, 7	;@02C76
	cmp	al, 1	;@02C78
	jbe	E6_KEEP_LOCAL	;@02C7A
	mov	bp, 47Eh	;@02C7C
	mov	bx, 309h	;@02C7F
	call	WRITE_AT	;@02C82
E6_SYMBOL_DONE:	pop	si	;@02C85
E6_LOOP:	cmp	si, word ptr ds:[RECORD_END]	;@02C86
	jb	E6_NEXT_SYMBOL	;@02C8A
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
	db	0CEh, 2Ch, 12h, '-A-A-K-', 0C5h, ',@-@-'	;@02CB5

; E6_DWORD: class 5, two words.
E6_DWORD:	lodsw	;@02CC5
	mov	word ptr [di+4], ax	;@02CC6
	lodsw	;@02CC9
	mov	word ptr [di+6], ax	;@02CCA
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

; E6_SEGMENT_ADDRESS: class 1, a segment index and an offset (the segment's base added).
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
	mov	bl, byte ptr [di+8]	;@02D2B
	and	bl, 0F8h	;@02D2E
	or	bl, 1	;@02D31
	or	byte ptr [di+8], bl	;@02D34
E6_STORE_ADDRESS:	mov	word ptr [di+6], ax	;@02D37
	lodsw	;@02D3A
	add	ax, cx	;@02D3B
	mov	word ptr [di+4], ax	;@02D3D

; E6_NOTHING: classes 6 and 7, no value.
E6_NOTHING:	ret	;@02D40

; E6_WORD: classes 2 and 3, one word.
E6_WORD:	lodsw	;@02D41
E6_STORE_WORD:	mov	word ptr [di+6], 0	;@02D42
	mov	word ptr [di+4], ax	;@02D47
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
	sub	ax, word ptr es:[bx+8]	;@02D72
	mov	word ptr es:[bx+0Ah], ax	;@02D76
	mov	ax, word ptr ds:[DEBUG_SEGMENT_LENGTH]	;@02D7A
	add	word ptr es:[bx+8], ax	;@02D7D
	push	si	;@02D81
	mov	ax, word ptr es:[bx+0Ch]	;@02D82
	mov	dx, word ptr es:[bx+0Eh]	;@02D86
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
	mov	ax, word ptr es:[si+10h]	;@02DAB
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

; WRITE_SCOPE_ENTRY: write a 6-byte debug entry, numbered by 4F2h (also kept in 39Bh): AX and
; the two words at SI.
WRITE_SCOPE_ENTRY:	inc	word ptr ds:[DEBUG_SOURCE_FILES_COUNT]	;@02DD2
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
	call	WRITE_SCOPE_ENTRY	;@02E18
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
	mov	word ptr [si+6], ax	;@02E69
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
	mov	word ptr [di+6], ax	;@02E93
	mov	ax, word ptr ds:[MEMBER_LIST_INDEX]	;@02E96
	mov	word ptr [di+4], ax	;@02E99
	mov	ax, word ptr ds:[DEBUG_MEMBERS_COUNT]	;@02E9C
	inc	ax	;@02E9F
	mov	word ptr ds:[MEMBER_LIST_INDEX], ax	;@02EA0
	lodsw	;@02EA3
	mov	word ptr [di+8], ax	;@02EA4
	lodsb	;@02EA7
	mov	byte ptr [di+0Ah], al	;@02EA8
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
@@6:	mov	word ptr [di+2], ax	;@02EBC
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
	mov	word ptr es:[6], ax	;@02F16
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
	mov	dx, word ptr es:[bx+6]	;@02F46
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
	mov	ax, word ptr es:[bx+2]	;@02F93
	cmp	ax, word ptr ds:[PASS2_MODULE]	;@02F97
	jne	@@7	;@02F9B
	mov	bx, word ptr es:[bx]	;@02F9D
	jmp	@@2	;@02FA0
@@7:	mov	si, word ptr ds:[RECORD_END]	;@02FA2
	jmp	@@4	;@02FA6
	db	0D1h, 26h, 9Fh, 27h, 5Bh, 27h, 7Bh, 2Ah, 0E3h, '+V-', 0F9h, '-*.*.*.*./.'	;@02FA8
	db	1Bh, '/*.*.*.*.*.*.*.*.*.', 8, 2Fh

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
	call	word ptr cs:[bx+2FA8h]	;@02FF6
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

; P2_FLUSH_DATA: finish the data record held from the last LEDATA or LIDATA (its fixups
; applied) before the next record.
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

; CHECK_FAR_CALL: a fixup on the target of a far call or jump (9Ah, EAh) in the record buffer
; (C4Dh) that refers to segment BX: decides from the segment's kind (1 or 3) whether the
; instruction is rewritten; a rewritten call keeps a NOP pair (9090h).
CHECK_FAR_CALL:	push	di	;@030D7
	push	si	;@030D8
	push	ax	;@030D9
	mov	di, word ptr ds:[RECORD_DATA_SEGMENT]	;@030DA
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@030DE
	mov	di, word ptr es:[di]	;@030E2
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@030E5
	cmp	byte ptr es:[di+1], 1	;@030E9
	je	@@1	;@030EE
	cmp	byte ptr es:[di+1], 3	;@030F0
	jne	@@7	;@030F5
@@1:	cmp	bx, word ptr es:[di+4]	;@030F7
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
	mov	byte ptr [di+0A51h], 0E9h	;@0311A
	jmp	short @@4	;@0311F
@@3:	mov	word ptr [di+DATA_BUFFER_OPCODE], 0E90h	;@03121
	mov	byte ptr [di+0A51h], 0E8h	;@03127
@@4:	or	di, di	;@0312C
	jne	@@5	;@0312E
	mov	byte ptr ds:[FAR_CALL_CARRY_BYTES], 1	;@03130
@@5:	add	dx, 0F802h	;@03135
	mov	word ptr [di+0A52h], si	;@03139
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
	mov	bx, word ptr es:[bx+4]	;@03176
	cmp	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0	;@0317A
	je	@@1	;@0317F
	cmp	word ptr [di+RECORD_DATA_BUFFER], 0	;@03181
	jne	@@1	;@03186
	mov	cx, word ptr ds:[FIXUP_DEFAULT_OFFSET]	;@03188
	ret	;@0318C
@@1:	add	cx, word ptr [di+RECORD_DATA_BUFFER]	;@0318D
	mov	si, word ptr es:[bx+4]	;@03191
	jmp	short @@3	;@03195
@@2:	mov	si, word ptr es:[si+0Ah]	;@03197
@@3:	cmp	si, -1	;@0319B
	je	@@4	;@0319E
	push	si	;@031A0
	and	si, 3	;@031A1
	shl	si, 1	;@031A4
	shl	si, 1	;@031A6
	shl	si, 1	;@031A8
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@031AA
	pop	si	;@031AE
	cmp	cx, word ptr es:[si+4]	;@031AF
	jne	@@2	;@031B3
	mov	word ptr [di+RECORD_DATA_BUFFER], 0	;@031B5
	mov	cx, word ptr es:[si+8]	;@031BB
	ret	;@031BF
@@4:	sub	cx, word ptr [di+RECORD_DATA_BUFFER]	;@031C0
	ret	;@031C4

; the fixup handlers, by frame method
FIXUP_LOCATIONS	db	31h, 32h, 0E5h, '152', 17h, '212)21212'	;@031C5

; FIXUP_BY_LOCATION: go to the handler of the fixup's location type (FIXUP_LOCATIONS).
FIXUP_BY_LOCATION:	push	di	;@031D5
	push	si	;@031D6
	push	ax	;@031D7
	mov	ax, 1Ch	;@031D8
	and	al, dh	;@031DB
	shr	ax, 1	;@031DD
	xchg	ax, di	;@031DF
	jmp	word ptr cs:[di+31C5h]	;@031E0

; FIX_OFFSET: the fixup handler for an offset location.
FIX_OFFSET:	mov	ax, word ptr ds:[OVYDATA_NAME]	;@031E5
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@031E8
	cmp	ax, word ptr es:[bx+2]	;@031EC
	je	FIX_LOBYTE	;@031F0
	mov	di, word ptr ds:[RECORD_DATA_SEGMENT]	;@031F2
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@031F6
	mov	di, word ptr es:[di]	;@031FA
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@031FD
	cmp	byte ptr es:[di+1], 1	;@03201
	je	@@1	;@03206
	cmp	byte ptr es:[di+1], 3	;@03208
	jne	FIX_LOBYTE	;@0320D
@@1:	cmp	bx, word ptr es:[di+4]	;@0320F
	jne	FIX_LOADER_OFFSET	;@03213
	jmp	short FIX_LOBYTE	;@03215

; FIX_POINTER: the fixup handler for a far pointer location.
FIX_POINTER:	mov	ax, word ptr ds:[OVYDATA_NAME]	;@03217
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0321A
	cmp	ax, word ptr es:[bx+2]	;@0321E
	je	FIX_LOBYTE_SEGMENT	;@03222
	call	CHECK_FAR_CALL	;@03224
	jb	FIX_LOBYTE	;@03227

; FIX_LOADER_OFFSET: the fixup handler for a loader-resolved offset location.
FIX_LOADER_OFFSET:	call	TARGET_OFFSET	;@03229
	cmp	si, -1	;@0322C
	je	FIXUP_OVERLAY_STUB	;@0322F

; FIX_LOBYTE: the fixup handler for a low-byte (also high-byte and unknown) location.
FIX_LOBYTE:	pop	ax	;@03231
	pop	si	;@03232
	pop	di	;@03233
	ret	;@03234

; FIX_BASE: the fixup handler for a segment (base) location.
FIX_BASE:	mov	ax, word ptr ds:[OVYDATA_NAME]	;@03235
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@03238
	cmp	ax, word ptr es:[bx+2]	;@0323C
	jne	FIX_LOBYTE_SEGMENT	;@03240
	mov	word ptr ds:[BASE_FIXUP_SEGMENT], 0FFFFh	;@03242

; FIX_LOBYTE_SEGMENT: load the target's segment entry and go on as FIX_LOBYTE.
FIX_LOBYTE_SEGMENT:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03248
	mov	bx, word ptr es:[bx+4]	;@0324C
	jmp	FIX_LOBYTE	;@03250

; FIXUP_OVERLAY_STUB: a far fixup into an overlay needs its stub ("No stub for fixup").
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

; FIND_LOCATION_KIND: look up a fixup's kind in the 9-entry table at 460h.
FIND_LOCATION_KIND:	push	ax	;@032A1
	push	bx	;@032A2
	push	si	;@032A3
	mov	ax, word ptr es:[bx+0Ch]	;@032A4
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

; DECODE_FIXUP: one fixup subrecord: location, frame and target.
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
	add	cx, word ptr es:[bx+6]	;@033E4
	xchg	ax, di	;@033E8
	mov	al, byte ptr es:[bx+8]	;@033E9
	mov	ah, 0	;@033ED
	adc	word ptr ds:[FIXUP_TARGET_HIGH], ax	;@033EF
	xchg	ax, di	;@033F3
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@033F4
	test	byte ptr es:[bx+9], 0E0h	;@033F8
	je	@@18	;@033FD
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@033FF
	mov	di, word ptr es:[bx+2]	;@03403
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
	mov	di, word ptr es:[bx+4]	;@0343C
	jmp	short @@21	;@03440
@@20:	dec	bx	;@03442
	shl	bx, 1	;@03443
	shl	bx, 1	;@03445
	add	bx, word ptr ds:[MODULE_GROUP_BASE]	;@03447
	mov	es, word ptr ds:[MODULE_GROUPS_SEG]	;@0344B
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0344F
	je	@@19	;@03454
	mov	di, word ptr es:[bx]	;@03456
	mov	bx, word ptr es:[bx+2]	;@03459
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
	mov	di, word ptr es:[di+4]	;@03484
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
@@24:	mov	di, word ptr es:[bx+2]	;@034C7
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
	push	word ptr es:[bx+0Ch]	;@034F5
	pop	word ptr ds:[FIXUP_TARGET_NAME]	;@034F9
	test	byte ptr es:[bx+0Eh], 10h	;@034FD
	jne	@@25	;@03502
	cmp	word ptr es:[bx], -1	;@03504
	je	@@25	;@03508
	add	cx, word ptr es:[bx+4]	;@0350A
	mov	di, word ptr es:[bx+6]	;@0350E
	adc	word ptr ds:[FIXUP_TARGET_HIGH], di	;@03512
	test	dh, 40h	;@03516
	je	@@28	;@03519
	mov	di, word ptr es:[bx+8]	;@0351B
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
@@30:	test	byte ptr es:[bx+0Eh], 20h	;@0355E
	jne	@@32	;@03563
	test	byte ptr es:[bx+0Eh], 2	;@03565
	jne	@@33	;@0356A
@@31:	mov	di, word ptr es:[bx]	;@0356C
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0356F
	mov	bx, word ptr es:[di]	;@03573
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@03576
	test	byte ptr es:[di+9], 0E0h	;@0357A
	je	@@35	;@0357F
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03581
	mov	di, word ptr es:[di+2]	;@03585
	jmp	short @@36	;@03589
@@32:	mov	cx, word ptr es:[bx+2]	;@0358B
	mov	bx, 0FFFDh	;@0358F
	jmp	DECODE_DONE	;@03592
@@33:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@03595
	je	@@34	;@0359A
	call	FIND_LOCATION_KIND	;@0359C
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
	test	byte ptr es:[bx+9], 0E0h	;@035DF
	je	@@43	;@035E4
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@035E6
	mov	bx, word ptr es:[bx+2]	;@035EA
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@035EE
	jne	@@41	;@035F3
	jmp	@@59	;@035F5
@@41:	or	byte ptr ds:[FIXUP_FLAGS], 4	;@035F8
	mov	ax, word ptr es:[bx+6]	;@035FD
	and	al, 0F0h	;@03601
	sub	cx, ax	;@03603
	mov	al, byte ptr es:[bx+8]	;@03605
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
	mov	bx, word ptr es:[bx+2]	;@03641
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
	mov	bx, word ptr es:[bx+4]	;@03680
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03684
	mov	di, word ptr es:[di+2]	;@03688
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
	push	word ptr es:[bx+0Ch]	;@036E6
	pop	word ptr ds:[FIXUP_TARGET_NAME]	;@036EA
	test	byte ptr es:[bx+0Eh], 10h	;@036EE
	jne	@@54	;@036F3
	test	byte ptr es:[bx+0Eh], 2	;@036F5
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
	test	byte ptr es:[bx+9], 0E0h	;@03731
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03736
	mov	bx, word ptr es:[bx]	;@0373A
	je	@@53	;@0373D
@@58:	mov	di, word ptr es:[di]	;@0373F
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@03742
	mov	bx, word ptr es:[bx+4]	;@03746
	test	byte ptr ds:[FIXUP_FLAGS], 1	;@0374A
	jne	@@59	;@0374F
	mov	di, word ptr es:[di+4]	;@03751
@@59:	mov	al, byte ptr ds:[FIXUP_FLAGS]	;@03755
	test	al, 3	;@03758
	je	@@60	;@0375A
	jmp	DECODE_NO_FRAME	;@0375C
@@60:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0375F
	cmp	bx, di	;@03763
	je	@@61	;@03765
	jmp	DECODE_OTHER_FRAME	;@03767
@@61:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0376A
	je	DECODE_SELF_RELATIVE	;@0376F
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

; DECODE_SELF_RELATIVE: (part of DECODE_FIXUP) a self-relative fixup: subtract the location
; (21Eh/220h) from the target; a frame more than 64K away overflows.
DECODE_SELF_RELATIVE:	sub	cx, word ptr ds:[FIXUP_LOCATION]	;@03794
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
	mov	bx, word ptr es:[bx+8]	;@037C2
	mov	di, word ptr es:[di+8]	;@037C6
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
	mov	di, word ptr es:[bx+2]	;@037E8
	cmp	di, word ptr ds:[OVYDATA_NAME]	;@037EC
	je	@@3	;@037F0
	cmp	word ptr ds:[FIXUP_DEFAULT_OFFSET], -1	;@037F2
	je	DECODE_DONE	;@037F7
	mov	di, word ptr es:[bx+2]	;@037F9
	cmp	di, word ptr ds:[OVERLAY_CLASS_NAME]	;@037FD
	je	@@3	;@03801
	cmp	di, word ptr ds:[OVYDATA_NAME]	;@03803
	jne	DECODE_DONE	;@03807
@@3:	test	al, 4	;@03809
	je	@@4	;@0380B
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0380D
	test	word ptr es:[bx+6], 0FFF0h	;@03811
	je	@@4	;@03817
	call	ADD_FRAME_BASE	;@03819
@@4:	call	FIXUP_BY_LOCATION	;@0381C

; DECODE_DONE: DI = the fixup's offset in the record buffer, carry clear.
DECODE_DONE:	mov	di, 3FFh	;@0381F
	and	di, dx	;@03822
	clc	;@03824
	ret	;@03825

; ADD_FRAME_BASE: the target's segment lies in a group or overlay: add the segment's offset in
; its frame to CX (420h takes the carry) and continue with the frame's entry.
ADD_FRAME_BASE:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03826
	mov	di, word ptr es:[bx]	;@0382A
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0382D
	cmp	byte ptr es:[di+1], 1	;@03831
	jb	@@1	;@03836
	and	byte ptr ds:[FIXUP_FLAGS], 0FBh	;@03838
	mov	di, word ptr es:[di+4]	;@0383D
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03841
	mov	ax, word ptr es:[bx+6]	;@03845
	and	al, 0F0h	;@03849
	add	cx, ax	;@0384B
	mov	al, byte ptr es:[bx+8]	;@0384D
	mov	ah, 0	;@03851
	adc	word ptr ds:[FIXUP_TARGET_HIGH], ax	;@03853
	mov	bx, di	;@03857
	ret	;@03859
@@1:	pop	di	;@0385A

; DECODE_OVERFLOW: the fixup does not fit (FIXUP_OVERFLOW).
DECODE_OVERFLOW:	jmp	FIXUP_OVERFLOW	;@0385B

; DECODE_NO_FRAME: the frame is not a segment: an error for method 2, else nothing to do.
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

; DECODE_OTHER_FRAME: the target is in another segment than the frame: allowed only when the
; frame's segment holds the target within 64K.
DECODE_OTHER_FRAME:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@03880
	jne	DECODE_OVERFLOW	;@03885
	cmp	word ptr es:[di+4], -1	;@03887
	jne	DECODE_OVERFLOW	;@0388C
	mov	ax, word ptr es:[bx]	;@0388E
	cmp	ax, word ptr es:[di]	;@03891
	jne	@@2	;@03894
	mov	ax, word ptr es:[di+6]	;@03896
	sub	ax, word ptr es:[bx+6]	;@0389A
	mov	al, byte ptr es:[di+8]	;@0389E
	sbb	al, byte ptr es:[bx+8]	;@038A2
	jb	@@1	;@038A6
	jmp	DECODE_SELF_RELATIVE	;@038A8
@@1:	add	cx, word ptr es:[bx+6]	;@038AB
	sub	cx, word ptr es:[di+6]	;@038AF
	adc	cl, byte ptr es:[bx+8]	;@038B3
	sbb	cl, byte ptr es:[di+8]	;@038B7
	jmp	DECODE_OVERFLOW	;@038BB
@@2:	push	bx	;@038BD
	push	di	;@038BE
	mov	di, word ptr es:[di]	;@038BF
	mov	bx, word ptr es:[bx]	;@038C2
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@038C5
	mov	ax, word ptr es:[di+8]	;@038C9
	sub	ax, word ptr es:[bx+8]	;@038CD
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
	jmp	DECODE_SELF_RELATIVE	;@038E4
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
	sub	ax, word ptr es:[si+6]	;@03906
	sbb	dl, byte ptr es:[si+8]	;@0390A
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
	mov	ax, 24A0h	;@0392D
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@03930
	je	@@2	;@03935
	mov	ax, 24A6h	;@03937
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
	mov	ax, 24A0h	;@03981
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@03984
	je	@@5	;@03989
	mov	ax, 24A6h	;@0398B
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

; UNDEFINED_SYMBOL: report an external no module defines.
UNDEFINED_SYMBOL:	test	byte ptr es:[bx+0Eh], 40h	;@039B8
	jne	RETURN_CARRY	;@039BD
	or	byte ptr es:[bx+0Eh], 40h	;@039BF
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
	cmp	byte ptr es:[si+3], 40h	;@039E0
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

; RETURN_CARRY: return with carry set (after "Undefined symbol").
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

; FINISH_MODULE_DEBUG: at the end of a module with debug information: sort its entries and
; fill in the module's record at 2A0h (counts of its symbols, scopes and lines).
FINISH_MODULE_DEBUG:	push	bp	;@03A17
	call	SORT_DEBUG_ENTRIES	;@03A18
	mov	bx, 2A0h	;@03A1B
	mov	di, 4DAh	;@03A1E
	mov	cx, word ptr ds:[MODULE_FIRST_SYMBOL]	;@03A21
	mov	ax, word ptr [di+0Eh]	;@03A25
	inc	ax	;@03A28
	jcxz	@@1	;@03A29
	sub	ax, cx	;@03A2B
	xchg	ax, cx	;@03A2D
	jmp	short @@2	;@03A2E
@@1:	xor	cx, cx	;@03A30
@@2:	mov	word ptr [bx+4], ax	;@03A32
	mov	word ptr [bx+6], cx	;@03A35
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
	mov	word ptr [si+2], ax	;@03A66
	mov	ax, word ptr ds:[MODULE_CLASS_COUNT]	;@03A69
	mov	word ptr [si+6], ax	;@03A6C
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
	mov	bp, 3A04h	;@03AC3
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
	mov	word ptr es:[bx+0Ch], ax	;@03AF8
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
	mov	word ptr es:[bx+0Eh], dx	;@03B1C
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
	mov	dx, word ptr es:[si+2]	;@03B62
	shl	dx, 1	;@03B66
	add	si, 4	;@03B68
	add	si, dx	;@03B6B
	inc	di	;@03B6D
	inc	di	;@03B6E
	loop	@@15	;@03B6F
	pop	cx	;@03B71
	push	cx	;@03B72
	mov	bp, 43EEh	;@03B73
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

; P2_MODEND: pass 2, MODEND (8Ah).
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
	mov	ax, word ptr es:[bx+6]	;@03C38
	mov	bx, word ptr es:[bx]	;@03C3C
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@03C3F
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@03C43
	je	@@4	;@03C48
	mov	bx, word ptr es:[bx+6]	;@03C4A
	jmp	short @@5	;@03C4E
@@4:	mov	bx, word ptr es:[bx+8]	;@03C50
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

; BAD_ENTRY_OFFSET: the start address is outside its segment.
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
	je	MODEND_START	;@03CAE
	call	FINISH_MODULE_DEBUG	;@03CB0

; MODEND_START: (pass 2, MODEND) the module's start address, if it gives one.
MODEND_START:	cmp	byte ptr ds:[MODULE_ORIGIN], 1	;@03CB3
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
	cmp	word ptr es:[di+0Ah], 2	;@03CCF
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
; information; opens a scope entry first if the module has none (39Bh).
WRITE_LINE_NUMBERS:	push	si	;@03D0B
	cmp	word ptr ds:[CURRENT_SOURCE_FILE], -1	;@03D0C
	jne	@@1	;@03D11
	push	ax	;@03D13
	push	cx	;@03D14
	push	dx	;@03D15
	push	si	;@03D16
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh	;@03D17
	mov	ax, word ptr ds:[MODULE_NAME_ENTRY]	;@03D1D
	call	WRITE_SCOPE_ENTRY	;@03D20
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
	mov	word ptr es:[si+2], ax	;@03D8E
	mov	ax, word ptr ds:[DEBUG_LINES_COUNT]	;@03D92
	inc	ax	;@03D95
	mov	word ptr es:[si+4], ax	;@03D96
	mov	word ptr es:[si+6], 0	;@03D9A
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
@@5:	add	word ptr es:[si+6], bx	;@03DB8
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

; P2_LINNUM: pass 2, LINNUM (94h): line numbers for the map (/l).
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
	mov	cx, word ptr es:[bx+6]	;@03E2B
	mov	di, word ptr es:[bx]	;@03E2F
@@5:	xor	bp, bp	;@03E32
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@03E34
	je	@@6	;@03E39
	xchg	ax, bp	;@03E3B
	mov	al, byte ptr es:[bx+8]	;@03E3C
	mov	ah, 0	;@03E40
	xchg	ax, bp	;@03E42
@@6:	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@03E43
	mov	ax, word ptr es:[di+8]	;@03E47
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@03E4B
	je	@@7	;@03E50
	mov	ax, word ptr es:[di+6]	;@03E52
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
	mov	ax, word ptr es:[bx+2]	;@03F4B
	cmp	ax, word ptr ds:[PASS2_MODULE]	;@03F4F
	jne	@@18	;@03F53
	mov	cx, word ptr es:[bx+4]	;@03F55
	mov	bx, word ptr es:[bx]	;@03F59
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@03F5C
	mov	di, word ptr es:[bx]	;@03F60
	xor	dx, dx	;@03F63
	jmp	@@5	;@03F65
@@18:	jmp	SKIP_RECORD	;@03F68

; APPLY_FIXUPS: apply each fixup of the FIXUPP record in the buffer to the data held.
APPLY_FIXUPS:	push	si	;@03F6B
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

; OVERLAY_ENTRY_AT, OVERLAY_ENTRY: add an entry to the current overlay segment's table of
; entry points (counted at +11h of its record); OVERLAY_ENTRY_AT first keeps the place
; (DI plus 3E8h) in 660h.
OVERLAY_ENTRY_AT:	add	di, word ptr ds:[DATA_RECORD_OFFSET]	;@03FC5
	mov	word ptr ds:[OVERLAY_ENTRY_LOCATION], di	;@03FC9
	sub	di, word ptr ds:[DATA_RECORD_OFFSET]	;@03FCD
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
	mov	ax, word ptr es:[si+0Dh]	;@03FE7
	mov	dx, word ptr es:[si+11h]	;@03FEB
	inc	word ptr es:[si+11h]	;@03FEF
	call	ADD_SCALED	;@03FF3
	mov	bx, word ptr es:[si+8]	;@03FF6
	mov	cl, byte ptr es:[si+0Ah]	;@03FFA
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
@@10:	call	NE_BAD_ENTRY	;@04131
	jmp	short @@16	;@04134
@@11:	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@04136
	mov	ax, word ptr ds:[FIXUP_TARGET_HIGH]	;@0413A
	adc	word ptr [di+0A52h], ax	;@0413D
	jmp	short @@16	;@04141
@@12:	mov	cl, ch	;@04143
@@13:	add	byte ptr [di+RECORD_DATA_BUFFER], cl	;@04145
	jmp	short @@16	;@04149
@@14:	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@0414B
	test	byte ptr ds:[FIXUP_FLAGS], 40h	;@0414F
	je	@@16	;@04154
	call	OVERLAY_MANAGER_FIXUP	;@04156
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
	add	word ptr [di+0A52h], ax	;@041CE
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
	add	word ptr [di+0A52h], ax	;@041F2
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
	mov	dx, word ptr es:[si+4]	;@0421F
	test	byte ptr ds:[FIXUP_FLAGS], 1	;@04223
	jne	@@28	;@04228
	mov	cx, word ptr es:[bx+6]	;@0422A
	mov	si, word ptr es:[bx]	;@0422E
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@04231
@@28:	cmp	dx, -1	;@04235
	je	@@32	;@04238
	mov	word ptr ds:[RELOCATION_HANDLER], 3FC5h	;@0423A
	test	byte ptr ds:[FIXUP_FLAGS], 4	;@04240
	je	@@30	;@04245
@@29:	cmp	bx, word ptr es:[si+4]	;@04247
	je	@@30	;@0424B
	add	si, 14h	;@0424D
	cmp	si, word ptr ds:[GROUP_TABLE_END]	;@04250
	jb	@@29	;@04254
	mov	ax, 1	;@04256
	call	INTERNAL_ERROR	;@04259
@@30:	mov	bx, word ptr es:[si+6]	;@0425C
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
@@32:	mov	word ptr ds:[RELOCATION_HANDLER], 402Dh	;@0427C
	test	byte ptr ds:[FIXUP_FLAGS], 1	;@04282
	jne	@@35	;@04287
	cmp	byte ptr es:[si+0Ah], 0	;@04289
	jne	@@34	;@0428E
	mov	bx, word ptr es:[si+8]	;@04290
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
@@36:	call	APPLY_FIXUPS	;@042C2
	jmp	@@16	;@042C5

; START_DATA_RECORD: set up for a data record of segment entry BX (AX: its offset): the
; segment's frame (3EEh) and overlay number (3F0h); the segment entry is kept in 3E6h.
START_DATA_RECORD:	push	bp	;@042C8
	mov	bp, sp	;@042C9
	lea	sp, [bp-4]	;@042CB
	mov	word ptr [bp-2], ax	;@042CE
	mov	al, byte ptr es:[bx+8]	;@042D1
	mov	ah, 0	;@042D5
	mov	word ptr [bp-4], ax	;@042D7
	mov	word ptr ds:[RECORD_DATA_SEGMENT], bx	;@042DA
	mov	bx, word ptr es:[bx]	;@042DE
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@042E1
	mov	ax, word ptr es:[bx+8]	;@042E5
	mov	word ptr ds:[DATA_SEGMENT_FRAME], ax	;@042E9
	mov	dl, byte ptr es:[bx+0Ah]	;@042EC
	mov	byte ptr ds:[DATA_SEGMENT_OVERLAY], dl	;@042F0
	lodsw	;@042F4
	xor	dx, dx	;@042F5
	mov	cx, word ptr ds:[RECORD_IS_32BIT]	;@042F7
	mov	word ptr ds:[DATA_RECORD_32BIT], cx	;@042FB
	jcxz	@@1	;@042FF
	xchg	ax, dx	;@04301
	lodsw	;@04302
	xchg	ax, dx	;@04303
@@1:	add	ax, word ptr [bp-2]	;@04304
	adc	dx, word ptr [bp-4]	;@04307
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

; DATA_SCOPE_SEGMENT, DATA_SEGMENT_INDEX: the segment of a data record: an index above 4000h
; names a debug scope's segment, a smaller one the module's segment table (10-byte entries).
DATA_SCOPE_SEGMENT:	sub	bx, 4001h	;@04349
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
	mov	ax, word ptr es:[bx+2]	;@04369
	cmp	ax, word ptr ds:[PASS2_MODULE]	;@0436D
	jne	@@2	;@04371
	mov	ax, word ptr es:[bx+4]	;@04373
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
	jmp	DATA_SCOPE_SEGMENT	;@043AC
DATA_SEGMENT_INDEX:	dec	bx	;@043AE
	xchg	ax, bx	;@043AF
	mov	ah, 0Ah	;@043B0
	mul	ah	;@043B2
	xchg	ax, bx	;@043B4
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@043B5
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], bx	;@043B9
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@043BD
	test	byte ptr es:[bx+9], 0E0h	;@043C1
	je	@@2	;@043C6
	cmp	byte ptr es:[bx+9], 0FFh	;@043C8
	je	@@2	;@043CD
	mov	ax, word ptr es:[bx+2]	;@043CF
	cmp	ax, word ptr ds:[GHOST_NAME]	;@043D3
	je	@@2	;@043D7
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@043D9
	mov	ax, word ptr es:[bx+6]	;@043DD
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
	db	0C3h, 0, 0, 0, 0, 1, 5, 28h, 2, 6, 48h, 3, 7, 48h, 0, 0, 0, 0E0h	;@0440B
	db	5, 28h, 0E1h, 6, 48h, 0, 0, 0, 0, 0, 0, ',D1D_TEXT_DATA'

; FIND_EXTENDED_DICTIONARY: (from the library header, unless /e) where the library's extended
; dictionary lies: from the end of its dictionary (DX:CX, the blocks at SI) to the end of the
; file; carry when there is none worth reading.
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
	call	far ptr PM_0E348	;@044C7
	jmp	short @@6	;@044CC
@@5:	call	far ptr PM_0FBFA	;@044CE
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
	mov	byte ptr [di+8], 1	;@0450D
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
	call	far ptr PM_0FBFA	;@04527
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

; READ_EXTENDED_DICTIONARY: take in the extended dictionary just read (signed 2BADh): the
; modules' dependency lists, so that TLINK can pull in a module's needs without reading it.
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
	mov	word ptr es:[264h], si	;@0456A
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
	mov	word ptr es:[262h], si	;@04580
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
	mov	word ptr es:[266h], ax	;@0459A
	mov	di, 52Ah	;@0459E
	mov	ax, bx	;@045A1
	stosw	;@045A3
	mov	ax, word ptr es:[77Eh]	;@045A4
	stosw	;@045A8
	mov	ax, word ptr es:[786h]	;@045A9
	stosw	;@045AD
	mov	ax, word ptr es:[796h]	;@045AE
	stosw	;@045B2
	mov	ax, word ptr es:[7AEh]	;@045B3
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
	les	di, dword ptr [bx+2]	;@04613
	add	di, 18h	;@04616
	cmp	di, word ptr [bx]	;@04619
	jbe	@@9	;@0461B
	call	POOL_ALLOC_CHAIN	;@0461D
	pop	bx	;@04620
	jae	@@10	;@04621
	call	TABLE_OVERFLOW	;@04623
@@9:	xchg	word ptr [bx+2], di	;@04626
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
	add	bx, word ptr es:[264h]	;@046BB
	mov	bx, word ptr [bx]	;@046C0
	ret	;@046C2
@@18:	push	si	;@046C3
	push	di	;@046C4
	mov	bl, al	;@046C5
	mov	si, word ptr es:[266h]	;@046C7
	lodsb	;@046CC
	and	ax, 3Fh	;@046CD
	mov	cx, ax	;@046D0
	mov	di, 273h	;@046D2
	rep movsb	;@046D5
	and	bx, 7	;@046D7
	shl	bx, 1	;@046DA
	mov	si, word ptr cs:[bx+4428h]	;@046DC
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
	add	di, 4410h	;@04725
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
	mov	word ptr es:[di+4], ax	;@0475C
	pop	word ptr es:[di+6]	;@04760
	pop	ax	;@04764
	mov	byte ptr es:[di+9], al	;@04765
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
	add	bx, word ptr es:[264h]	;@047AA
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
	mov	word ptr es:[di+2], cx	;@047E9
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
	add	bx, word ptr es:[262h]	;@04820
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
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@048D1
	db	0, 0, 4, 0, 0, 1, 0, 0, 2, 0, 80h, 0FFh, 0FFh, 0FFh, 7Fh, 0, 0
	db	0, 5, 0, 0, 2, 0, 0, 4, 0, 0, 80h, 0FFh, 0FFh, 0FFh, 7Fh, 0, 0
	db	6, 0, 0, 4, 0, 0, 6, 0, 0, 0, 0, 80h, 0FFh, 0FFh, 0FFh, 7Fh, 8
	db	0, 0, 1, 0, 0, 8, 0, 0, 0, 0, 0, 0FFh, 0, 0, 0, 9, 0, 0, 2, 0
	db	0, 0Ah, 0, 0, 0, 0, 0, 0FFh, 0FFh, 0, 0, 0Ah, 0, 0, 4, 0, 0, 0Ch
	db	0, 0, 0, 0, 0, 0FFh, 0FFh, 0FFh, 0FFh, 0Dh, 0, 0, 4, 0, 0, 0, 0
	db	0Fh, 0, 0, 8, 0, 0, 0, 0, 10h, 0, 0, 0Ah, 0, 0, 0, 0, 0Eh, 0, 0
	db	6, 0, 0, 0, 0, 28h, 0, 0, 1, 0, 0, 0, 0, 0Ch, 0, 0, 1, 0, 0, 13h
	db	0, 0, 0, 0, 0, 0FFh, 0, 0, 0, 7, 0, 0, 8, 0, 0, 0, 0, 0Bh, 0, 0
	db	8, 0, 0, 0, 0, 2Bh, 0, 0, 0Ah, 0, 0, 0, 0, 5, 3, 9, 0, 0E8h, 4
	db	0Dh, 3, 10h, 0, 0ECh, 4, 11h, 3, 6, 0, 0F4h, 4, 15h, 3, 4, 0, 0F2h
	db	4, 19h, 3, 0Ch, 0, 0F0h, 4, 2Dh, 3, 10h, 0, 0F6h, 4, 31h, 3, 8
	db	0, 0F8h, 4, 1Dh, 3, 8, 0, 0EEh, 4, 21h, 3, 8, 0, 0E4h, 4, 25h
	db	3, 5, 0, 0E6h, 4, 35h, 3, 0Bh, 0, 0Ah, 5, 39h, 3, 2, 0, 0Ch, 5
	db	3Dh, 3, 8, 0, 10h, 5, 41h, 3, 4, 0, 12h, 5, 45h, 3, 8, 0, 14h
	db	5, 0BEh, 3, 2, 0, 0CAh, 3, 0BAh, 3, 2, 0, 16h, 5

; POOL_INIT_OR_DIE: POOL_INIT, or OUT_OF_MEMORY.
POOL_INIT_OR_DIE:	push	ds	;@049FE
	push	bx	;@049FF
	push	ax	;@04A00
	call	far ptr PM_0E348	;@04A01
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

; SUM_DEBUG_COUNTS: number the modules with debug information, and add each one's counts to
; the debug header's totals (4D8h on).
SUM_DEBUG_COUNTS:	push	bp	;@04A18
	mov	bp, sp	;@04A19
	sub	sp, 0Ah	;@04A1B
	mov	si, 734h	;@04A1E
	mov	word ptr [bp-8], si	;@04A21
	xor	si, si	;@04A24
	mov	word ptr ds:[HAS_SCOPE_CLASSES], si	;@04A26
	push	ds	;@04A2A
	pop	es	;@04A2B
@@1:	push	si	;@04A2C
	and	si, 3	;@04A2D
	shl	si, 1	;@04A30
	shl	si, 1	;@04A32
	shl	si, 1	;@04A34
	mov	ds, word ptr es:[si+738h]	;@04A36
	pop	si	;@04A3B
	mov	bl, byte ptr [si+10h]	;@04A3C
	mov	bh, 0	;@04A3F
	cmp	word ptr [si+0Ah], 2	;@04A41
	jb	@@2	;@04A45
	inc	word ptr es:[4ECh]	;@04A47
	mov	ax, word ptr es:[4ECh]	;@04A4C
	mov	word ptr [si+16h], ax	;@04A50
	and	bx, bx	;@04A53
	je	@@2	;@04A55
	mov	word ptr [bp-6], si	;@04A57
	lea	si, [si+18h]	;@04A5A
	mov	di, 4E4h	;@04A5D
	mov	cx, 3	;@04A60
	call	ADD_WORDS_CHECKED	;@04A63
	mov	si, word ptr [bp-6]	;@04A66
	lea	si, [si+1Eh]	;@04A69
	mov	di, 4EEh	;@04A6C
	mov	cx, 5	;@04A6F
	call	ADD_WORDS_CHECKED	;@04A72
	mov	si, word ptr [bp-6]	;@04A75
	mov	di, 4DAh	;@04A78
	mov	ax, word ptr [si+28h]	;@04A7B
	add	word ptr es:[di+1Eh], ax	;@04A7E
	mov	ax, word ptr [si+2Ah]	;@04A82
	add	word ptr es:[di+30h], ax	;@04A85
	mov	ax, word ptr [si+2Eh]	;@04A89
	add	word ptr es:[di+32h], ax	;@04A8C
	mov	ax, word ptr [si+2Ch]	;@04A90
	add	word ptr es:[di+36h], ax	;@04A93
	mov	ax, word ptr [si+32h]	;@04A97
	add	word ptr es:[di+3Ch], ax	;@04A9A
	mov	ax, word ptr [si+34h]	;@04A9E
	add	word ptr es:[3E6h], ax	;@04AA1
	mov	al, byte ptr [si+30h]	;@04AA6
	or	byte ptr es:[3A8h], al	;@04AA9
	and	byte ptr [si+30h], 7Fh	;@04AAE
@@2:	cmp	si, word ptr es:[184h]	;@04AB2
	je	@@5	;@04AB7
	add	si, word ptr cs:[bx+5750h]	;@04AB9
	push	es	;@04ABE
	pop	ds	;@04ABF
	push	di	;@04AC0
	mov	di, word ptr [bp-8]	;@04AC1
	cmp	si, word ptr [di+2]	;@04AC4
	pop	di	;@04AC7
	jae	@@3	;@04AC8
	push	si	;@04ACA
	add	si, 38h	;@04ACB
	cmp	si, -80h	;@04ACE
	pop	si	;@04AD1
	jae	@@3	;@04AD2
	jmp	@@1	;@04AD4
@@3:	push	di	;@04AD7
	mov	di, word ptr [bp-8]	;@04AD8
	cmp	di, 744h	;@04ADB
	jbe	@@4	;@04ADF
	pop	di	;@04AE1
	jmp	short @@5	;@04AE2
@@4:	add	di, 8	;@04AE4
	mov	word ptr [bp-8], di	;@04AE7
	and	si, 3	;@04AEA
	inc	si	;@04AED
	pop	di	;@04AEE
	jmp	@@1	;@04AEF
@@5:	push	es	;@04AF2
	pop	ds	;@04AF3
	and	word ptr ds:[HAS_SCOPE_CLASSES], 80h	;@04AF4
	push	bp	;@04AFA
	mov	word ptr ds:[DEBUG_SYMBOL_NUMBER], 1	;@04AFB
	mov	bp, 4F63h	;@04B01
	call	NUMBER_DEBUG_SYMBOLS	;@04B04
	pop	bp	;@04B07
	mov	di, 4DAh	;@04B08
	mov	ax, word ptr [di+10h]	;@04B0B
	add	word ptr [di+0Eh], ax	;@04B0E
	add	word ptr [di+0Ah], 17h	;@04B11
	mov	word ptr [di+38h], 0	;@04B15
	mov	ax, word ptr [di+30h]	;@04B1A
	mov	word ptr [di+3Ah], ax	;@04B1D
	or	ax, word ptr [di+36h]	;@04B20
	je	@@6	;@04B23
	mov	word ptr ds:[MODULE_CLASS_BASE], 0	;@04B25
	mov	ax, word ptr [di+12h]	;@04B2B
	mov	word ptr [di+3Ah], ax	;@04B2E
	cmp	word ptr ds:[HAS_SCOPE_CLASSES], 0	;@04B31
	je	@@6	;@04B36
	mov	ax, word ptr [di+16h]	;@04B38
	mov	word ptr [di+38h], ax	;@04B3B
@@6:	mov	cx, 18h	;@04B3E
	mov	si, 734h	;@04B41
	mov	word ptr [bp-8], si	;@04B44
	xor	si, si	;@04B47
	push	si	;@04B49
	and	si, 3	;@04B4A
	shl	si, 1	;@04B4D
	shl	si, 1	;@04B4F
	shl	si, 1	;@04B51
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@04B53
	pop	si	;@04B57
@@7:	mov	bl, byte ptr es:[si+10h]	;@04B58
	and	bx, 0FFh	;@04B5C
	je	@@8	;@04B60
	cmp	word ptr es:[si+18h], 0	;@04B62
	je	@@8	;@04B67
	cmp	word ptr es:[si+0Ah], 2	;@04B69
	jb	@@12	;@04B6E
	add	cx, word ptr es:[si+18h]	;@04B70
@@8:	cmp	si, word ptr ds:[LAST_MODULE_ENTRY]	;@04B74
	jne	@@9	;@04B78
	jmp	@@34	;@04B7A
@@9:	add	si, word ptr cs:[bx+5750h]	;@04B7D
	push	di	;@04B82
	mov	di, word ptr [bp-8]	;@04B83
	cmp	si, word ptr [di+2]	;@04B86
	pop	di	;@04B89
	jae	@@10	;@04B8A
	push	si	;@04B8C
	add	si, 38h	;@04B8D
	cmp	si, -80h	;@04B90
	pop	si	;@04B93
	jb	@@7	;@04B94
@@10:	push	di	;@04B96
	mov	di, word ptr [bp-8]	;@04B97
	cmp	di, 744h	;@04B9A
	jbe	@@11	;@04B9E
	pop	di	;@04BA0
	jmp	@@34	;@04BA1
@@11:	add	di, 8	;@04BA4
	mov	word ptr [bp-8], di	;@04BA7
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
	mov	word ptr [bp-8], di	;@04C06
	xor	di, di	;@04C09
	mov	ax, word ptr ds:[TYPE_MAP_LOW]	;@04C0B
	mov	word ptr [bp-0Ah], ax	;@04C0E
	mov	ax, word ptr ds:[TYPE_MAP_BASE]	;@04C11
@@15:	push	si	;@04C14
	and	si, 3	;@04C15
	shl	si, 1	;@04C18
	shl	si, 1	;@04C1A
	shl	si, 1	;@04C1C
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@04C1E
	pop	si	;@04C22
	mov	bl, byte ptr es:[si+10h]	;@04C23
	and	bx, 0FFh	;@04C27
	je	@@23	;@04C2B
	mov	cx, word ptr es:[si+18h]	;@04C2D
	jcxz	@@23	;@04C31
	mov	dx, word ptr [bp-0Ah]	;@04C33
	cmp	dx, word ptr ds:[TYPE_MAP_HIGH]	;@04C36
	je	@@16	;@04C3A
	push	di	;@04C3C
	push	cx	;@04C3D
	shl	cx, 1	;@04C3E
	add	di, cx	;@04C40
	pop	cx	;@04C42
	pop	di	;@04C43
	jb	@@19	;@04C44
@@16:	cmp	word ptr es:[si+0Ah], 2	;@04C46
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
	cmp	word ptr es:[si+0Ah], 2	;@04C65
	mov	es, dx	;@04C6A
	jb	@@22	;@04C6C
@@20:	stosw	;@04C6E
	inc	ax	;@04C6F
	loop	@@20	;@04C70
	pop	dx	;@04C72
	pop	cx	;@04C73
	sub	cx, dx	;@04C74
	mov	dx, word ptr ds:[TYPE_MAP_HIGH]	;@04C76
	mov	word ptr [bp-0Ah], dx	;@04C7A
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
	mov	word ptr [bp-0Ah], dx	;@04C95
	mov	es, dx	;@04C98
	xor	di, di	;@04C9A
	push	ax	;@04C9C
	xor	ax, ax	;@04C9D
	rep stosw	;@04C9F
	pop	ax	;@04CA1
@@23:	cmp	si, word ptr ds:[LAST_MODULE_ENTRY]	;@04CA2
	je	@@26	;@04CA6
	add	si, word ptr cs:[bx+5750h]	;@04CA8
	push	di	;@04CAD
	mov	di, word ptr [bp-8]	;@04CAE
	cmp	si, word ptr [di+2]	;@04CB1
	pop	di	;@04CB4
	jae	@@24	;@04CB5
	push	si	;@04CB7
	add	si, 38h	;@04CB8
	cmp	si, -80h	;@04CBB
	pop	si	;@04CBE
	jae	@@24	;@04CBF
	jmp	@@15	;@04CC1
@@24:	push	di	;@04CC4
	mov	di, word ptr [bp-8]	;@04CC5
	cmp	di, 744h	;@04CC8
	jbe	@@25	;@04CCC
	pop	di	;@04CCE
	jmp	short @@26	;@04CCF
@@25:	add	di, 8	;@04CD1
	mov	word ptr [bp-8], di	;@04CD4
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
	mov	ax, word ptr [bx+2]	;@04D07
	push	ds	;@04D0A
	jmp	short @@32	;@04D0B
@@28:	pop	ds	;@04D0D
	push	ds	;@04D0E
	mov	di, word ptr es:[si+10h]	;@04D0F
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
	mov	word ptr es:[si+10h], di	;@04D37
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
	call	far ptr PM_0E42C	;@04D56
	cmp	word ptr ds:[TYPE_MAP_HIGH], -1	;@04D5B
	je	@@34	;@04D60
	push	ds	;@04D62
	mov	ax, 3ACh	;@04D63
	push	ax	;@04D66
	call	far ptr PM_0E42C	;@04D67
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
	mov	word ptr [bp-4], si	;@04DC7
	mov	word ptr [bp-2], di	;@04DCA
	push	bp	;@04DCD
	mov	bp, 4998h	;@04DCE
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
	sub	si, word ptr [bp-4]	;@04DF9
	sbb	di, word ptr [bp-2]	;@04DFC
	mov	word ptr ds:[DEBUG_INFO_SIZE], si	;@04DFF
	mov	word ptr ds:[DEBUG_INFO_SIZE+2], di	;@04E03
	mov	di, 4DAh	;@04E07
	mov	ax, 9	;@04E0A
	mul	word ptr [di+10h]	;@04E0D
	add	ax, word ptr ds:[DEBUG_SYMBOLS_POS]	;@04E10
	adc	dx, word ptr ds:[DEBUG_SYMBOLS_POS+2]	;@04E14
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS], ax	;@04E18
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS+2], dx	;@04E1B
	mov	ax, word ptr [di+10h]	;@04E1F
	mov	word ptr [di+0Eh], ax	;@04E22
	xor	ax, ax	;@04E25
	mov	word ptr [di+18h], ax	;@04E27
	mov	word ptr [di+16h], ax	;@04E2A
	mov	word ptr [di+14h], ax	;@04E2D
	mov	word ptr [di+0Ah], 17h	;@04E30
	mov	word ptr [di+0Ch], ax	;@04E35
	mov	word ptr [di+1Ah], ax	;@04E38
	mov	word ptr [di+12h], ax	;@04E3B
	mov	word ptr [di+1Ch], ax	;@04E3E
	mov	word ptr [di+1Eh], ax	;@04E41
	mov	word ptr [di+32h], ax	;@04E44
	mov	word ptr [di+36h], ax	;@04E47
	mov	word ptr [di+30h], ax	;@04E4A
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
	mov	si, 48E0h	;@04F11
	mov	cx, 0B8h	;@04F14
	add	word ptr ds:[DEBUG_TYPES_POS], cx	;@04F17
	adc	word ptr ds:[DEBUG_TYPES_POS_HIGH], 0	;@04F1B
	mov	bx, 480h	;@04F20
	call	IMAGE_WRITE_FAR	;@04F23
	mov	sp, bp	;@04F26
	pop	bp	;@04F28
	ret	;@04F29

; NUMBER_DEBUG_SYMBOLS: walk the list of symbols at 7BEh and give each one that has a name
; entry (+0Ch) the next debug symbol number.
NUMBER_DEBUG_SYMBOLS:	xor	bx, bx	;@04F2A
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
	cmp	word ptr es:[si+0Ch], -1	;@04F44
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

; ASSIGN_SYMBOL_NUMBER: give the symbol at ES:SI the next debug symbol number (3B0h).
ASSIGN_SYMBOL_NUMBER:	mov	ax, word ptr ds:[DEBUG_SYMBOL_NUMBER]	;@04F63
	mov	word ptr es:[si+12h], ax	;@04F66
	inc	word ptr ds:[DEBUG_SYMBOL_NUMBER]	;@04F6A
	mov	bx, word ptr es:[si+0Ch]	;@04F6E
	cmp	word ptr es:[si+10h], 0	;@04F72
	jne	@@1	;@04F77
	mov	bx, word ptr es:[si+0Ch]	;@04F79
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
	mov	word ptr es:[si+10h], ax	;@04F9F
@@1:	push	bx	;@04FA3
	and	bx, 3	;@04FA4
	shl	bx, 1	;@04FA7
	shl	bx, 1	;@04FA9
	shl	bx, 1	;@04FAB
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@04FAD
	pop	bx	;@04FB1
	mov	al, byte ptr es:[bx+2]	;@04FB2
	and	ax, 3Fh	;@04FB6
	inc	ax	;@04FB9
	add	word ptr ds:[DEBUG_NAMES_POOL_SIZE], ax	;@04FBA
	adc	word ptr ds:[DEBUG_NAMES_POOL_SIZE+2], 0	;@04FBE
	inc	word ptr ds:[DEBUG_NAMES_COUNT]	;@04FC3
	mov	ax, word ptr ds:[DEBUG_NAMES_COUNT]	;@04FC7
	mov	word ptr es:[bx-4], ax	;@04FCA
	inc	word ptr ds:[DEBUG_GLOBALS_COUNT]	;@04FCE
	ret	;@04FD2

; WRITE_DEBUG_NAME: (a symbol walk's call back) the name of the symbol SI to the debug
; information's names (at 329h; its offset to 391h), then WRITE_DEBUG_SYMBOL.
WRITE_DEBUG_NAME:	push	si	;@04FD3
	push	ds	;@04FD4
	mov	si, word ptr es:[si+0Ch]	;@04FD5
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
	mov	word ptr es:[391h], ax	;@04FED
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

; COMPARE_BY_GROUP: the sort comparison for segments: by group, with the groups at 44Eh and
; 450h placed specially.
COMPARE_BY_GROUP:	push	ax	;@05057
	push	bx	;@05058
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@05059
	mov	ax, word ptr es:[si+2]	;@0505D
	mov	bx, word ptr es:[di+2]	;@05061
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
	mov	ax, word ptr es:[si+6]	;@05093
	cmp	ax, word ptr es:[di+6]	;@05097
	je	@@5	;@0509B
@@4:	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@0509D
	pop	bx	;@050A1
	pop	ax	;@050A2
	ret	;@050A3
@@5:	cmp	si, di	;@050A4
	jmp	@@4	;@050A6

; RESET_SEGMENT_MARKS: clear the mark byte (+9) of every segment entry, acting on the marks
; that were set.
RESET_SEGMENT_MARKS:	push	si	;@050A8
	push	di	;@050A9
	xor	si, si	;@050AA
	mov	di, 0A50h	;@050AC
	mov	dx, word ptr ds:[SEGDEF_TABLE_END]	;@050AF
	jmp	short @@3	;@050B3
@@1:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@050B5
	mov	al, 0	;@050B9
	xchg	byte ptr es:[si+9], al	;@050BB
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@050BF
	cmp	byte ptr es:[si+9], 0FFh	;@050C3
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
	mov	bp, 5057h	;@05103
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
	mov	byte ptr es:[si+9], dl	;@05137
	push	word ptr es:[si+6]	;@0513B
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0513F
	push	word ptr es:[si+6]	;@05143
	push	word ptr es:[si+4]	;@05147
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
	mov	si, word ptr es:[si+16h]	;@05165
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@05169
	mov	word ptr es:[bx], si	;@0516D
	mov	word ptr es:[bx+2], ax	;@05170
	pop	word ptr es:[bx+6]	;@05174
	pop	word ptr es:[bx+4]	;@05178
	sub	ax, ax	;@0517C
	mov	word ptr es:[bx+8], ax	;@0517E
	mov	word ptr es:[bx+0Ah], ax	;@05182
	mov	word ptr es:[bx+0Ch], ax	;@05186
	mov	word ptr es:[bx+0Eh], ax	;@0518A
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

; WRITE_AT: write CX bytes from BP at the image offset in [BX] (advancing it).
WRITE_AT:	mov	ax, word ptr [bx]	;@051AC
	mov	dx, word ptr [bx+2]	;@051AE
	add	word ptr [bx], cx	;@051B1
	adc	word ptr [bx+2], 0	;@051B3
	mov	bx, bp	;@051B7
	call	IMAGE_WRITE_FAR	;@051B9
	ret	;@051BC

; FIND_NAME_ENTRY: look the name at ES:SI up in the hash table, and if it is not there in
; the chained lists at 2B8h; returns its entry in AX (0 when not found).
FIND_NAME_ENTRY:	push	si	;@051BD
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
	lea	si, [bp+6]	;@051FC
	mov	di, dx	;@051FF
	lodsb	;@05201
	scasb	;@05202
	jne	@@3	;@05203
	and	ax, 3Fh	;@05205
	mov	cx, ax	;@05208
	repe cmpsb	;@0520A
	jne	@@3	;@0520C
	mov	ax, word ptr ds:[bp+4]	;@0520E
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
	call	far ptr PM_0FBFA	;@052B8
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
	call	far ptr PM_0E348	;@052F0
	jmp	@@7	;@052F5

; NAME_LOOKUP_COPY: copy the length-prefixed name at ES:SI to the buffer at 2C5h, upper-cased
; when AL is not 0, and look it up (FIND_NAME_ENTRY). A C++ name (`@...$...`) is first
; looked up by the part before the `$`.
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
	call	FIND_NAME_ENTRY	;@05361
	pop	ax	;@05364
	pop	es	;@05365
	pop	si	;@05366
	mov	byte ptr es:[si], al	;@05367
@@6:	pop	ax	;@0536A
	call	FIND_NAME_ENTRY	;@0536B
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
	mov	al, byte ptr es:[si+0Fh]	;@05378
	mov	byte ptr [di+8], al	;@0537C
	mov	ax, word ptr es:[si+10h]	;@0537F
	mov	word ptr [di+2], ax	;@05383
	push	word ptr es:[si+0Ch]	;@05386
	test	byte ptr es:[si+0Eh], 20h	;@0538A
	jne	DEBUG_SYMBOL_FLAG20	;@0538F
	call	PUBLIC_ADDRESS	;@05391
	cmp	dh, 1	;@05394
	jne	DEBUG_SYMBOL_VALUE	;@05397
	mov	dh, byte ptr [di+8]	;@05399
	and	dh, 0F8h	;@0539C
	or	dh, 1	;@0539F
	or	byte ptr [di+8], dh	;@053A2
DEBUG_SYMBOL_VALUE:	mov	word ptr [di+6], ax	;@053A5
	mov	word ptr [di+4], cx	;@053A8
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
DEBUG_SYMBOL_DONE:	pop	es	;@053DB
	pop	si	;@053DC
	pop	dx	;@053DD
	pop	cx	;@053DE
	pop	bx	;@053DF
	ret	;@053E0

; DEBUG_SYMBOL_FLAG20: a symbol whose flags have bit 20h set takes its value through the tables
; at 806h and 7CEh.
DEBUG_SYMBOL_FLAG20:	push	di	;@053E1
	mov	si, word ptr es:[si+2]	;@053E2
	mov	es, word ptr ds:[IMPORT_TABLE_SEG]	;@053E6
	mov	ax, word ptr es:[si+4]	;@053EA
	or	ax, ax	;@053EE
	je	@@1	;@053F0
	or	ax, 4000h	;@053F2
@@1:	mov	si, word ptr es:[si+0Ah]	;@053F5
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
DEBUG_SYMBOL_DROP:	add	sp, 2	;@05422
	jmp	DEBUG_SYMBOL_DONE	;@05425

; WRITE_DEBUG_SEGMENTS: write the debug segment table (16-byte entries, 4F4h of them) and free
; its memory.
WRITE_DEBUG_SEGMENTS:	mov	ax, 10h	;@05427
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
	call	far ptr PM_0E42C	;@05447
@@1:	add	word ptr ds:[DEBUG_TYPES_COUNT], 0	;@0544C
	mov	ax, word ptr ds:[DEBUG_SYMBOLS_POS]	;@05451
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS], ax	;@05454
	mov	ax, word ptr ds:[DEBUG_SYMBOLS_POS+2]	;@05457
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS+2], ax	;@0545A
	mov	bp, 4FD3h	;@0545D
	call	NUMBER_DEBUG_SYMBOLS	;@05460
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

; POOL_ALLOC: [bp+4] bytes in the far-heap pool whose list head is at DI: in the current
; 80h-byte page when it has room, else in a new page; ES:DI the space, carry set when none.
POOL_ALLOC:	push	bp	;@054BD
	mov	bp, sp	;@054BE
	push	si	;@054C0
	mov	si, di	;@054C1
	mov	di, 0FF80h	;@054C3
	sub	di, word ptr [bp+4]	;@054C6
	cmp	di, word ptr [si+2]	;@054C9
	jbe	@@2	;@054CC
@@1:	les	di, dword ptr [si+2]	;@054CE
	add	di, word ptr [bp+4]	;@054D1
	cmp	di, word ptr [si]	;@054D4
	jbe	@@3	;@054D6
	call	GROW_DATA_BUFFER	;@054D8
	jmp	@@1	;@054DB
@@2:	stc	;@054DD
	jmp	short @@4	;@054DE
@@3:	xchg	word ptr [si+2], di	;@054E0
	clc	;@054E3
@@4:	pop	si	;@054E4
	pop	bp	;@054E5
	ret	2	;@054E6

; POOL_ALLOC_CHAIN: allocate DI bytes for the table whose pool record is BX: from its pool, or from
; the next of its pool records (8 bytes apart, up to 18h further) when one is full; carry when
; all are full.
POOL_ALLOC_CHAIN:	push	si	;@054E9
	mov	si, bx	;@054EA
	mov	bx, word ptr [si+2]	;@054EC
	sub	di, bx	;@054EF
	push	di	;@054F1
	jmp	short @@2	;@054F2
@@1:	mov	bx, word ptr [si+6]	;@054F4
	push	bx	;@054F7
	add	bx, 18h	;@054F8
	cmp	bx, si	;@054FB
	pop	bx	;@054FD
	je	@@5	;@054FE
	add	si, 8	;@05500
	mov	word ptr [bx+6], si	;@05503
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

; DATA_OVERFLOW: start the "Internal linker data ..." report of what overflowed.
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
	mov	ax, word ptr [bx+2]	;@05561
	call	PUT_HEX_WORD	;@05564
	call	PUT_INLINE	;@05567
	db	1, 20h	;@0556A
	mov	ax, word ptr [bx+4]	;@0556C
	call	PUT_HEX_WORD	;@0556F
	call	PUT_INLINE	;@05572
	db	1, 20h	;@05575
	mov	ax, word ptr [bx+6]	;@05577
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

; GROW_DATA_BUFFER: make the buffer at SI larger (twice its size, or 1000h more past 0F80h
; bytes), through the heap.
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
	lea	si, [si+4]	;@055B6
	push	si	;@055B9
	push	ax	;@055BA
	push	ds	;@055BB
	push	si	;@055BC
	call	far ptr PM_0FC0F	;@055BD
	call	far ptr PM_0FBFA	;@055C2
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
	mov	word ptr [di+2], 0	;@055D8
	mov	ax, 80h	;@055DD
	mov	word ptr [di], ax	;@055E0
	add	di, 4	;@055E2
	push	ds	;@055E5
	push	di	;@055E6
	push	ax	;@055E7
	call	far ptr PM_0E348	;@055E8
	pop	di	;@055ED
	pop	cx	;@055EE
	ret	;@055EF

; INIT_POOLS: a far-heap pool for each of TLINK's lists (712h..7BAh).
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
	mov	word ptr [di+2], 0	;@056AC
	mov	word ptr [di+0Ah], 1	;@056B1
	mov	word ptr [di+12h], 2	;@056B6
	mov	word ptr [di+1Ah], 3	;@056BB
	mov	word ptr [di+6], di	;@056C0
	mov	word ptr [di+0Eh], di	;@056C3
	mov	word ptr [di+16h], di	;@056C6
	mov	word ptr [di+1Eh], di	;@056C9
	pop	cx	;@056CC
	ret	;@056CD

; CLEAR_LIST_POOLS: empty the four pools of the list at DI.
CLEAR_LIST_POOLS:	mov	word ptr [di+2], 0	;@056CE
	mov	word ptr [di+0Ah], 0	;@056D3
	mov	word ptr [di+12h], 0	;@056D8
	mov	word ptr [di+1Ah], 0	;@056DD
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
	mov	ax, word ptr [di+2]	;@056FC
	mov	word ptr [di], ax	;@056FF
	lea	di, [di+4]	;@05701
	push	ds	;@05704
	push	di	;@05705
	and	ax, ax	;@05706
	je	@@1	;@05708
	push	ax	;@0570A
	call	far ptr PM_0FBFA	;@0570B
	jmp	short @@2	;@05710
@@1:	call	far ptr PM_0E42C	;@05712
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
	call	far ptr PM_0E18E	;@05744
	ret	;@05749
	db	6 dup (0)	;@0574A
BUILTIN_NAMES	db	18h, 0, 38h, 0, 38h, 0, ' in module ', 0, ' and ', 0	;@05750

; READ_MODULE: the per-module flags, then the record loop (NEXT_RECORD) of one object
; module, read into the buffer at 144Eh.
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
	cmp	word ptr es:[di+0Ch], 0	;@057A2
	je	NEXT_RECORD	;@057A7
	mov	byte ptr ds:[MODULE_ORIGIN], 2	;@057A9
	cmp	byte ptr ds:[LINK_PHASE], 4	;@057AE
	je	@@2	;@057B3
	dec	byte ptr ds:[MODULE_ORIGIN]	;@057B5
	jmp	short NEXT_RECORD	;@057B9
@@2:	cmp	word ptr es:[di+0Ah], 2	;@057BB
	jae	NEXT_RECORD	;@057C0
	jmp	SEEK_NEXT_LINKED_MODULE	;@057C2

; REFILL_NEXT, REFILL_DISPATCH: refill the record buffer (REFILL_INPUT), then go on to the next
; record, or dispatch the current one.
REFILL_NEXT:	call	REFILL_INPUT	;@057C5
	jmp	short NEXT_RECORD	;@057C8
REFILL_DISPATCH:	call	REFILL_INPUT	;@057CA
	jmp	short DISPATCH_RECORD	;@057CD

; BAD_RECORD, SKIP_TYPDEF, SKIP_RECORD: entries of the record tables for record types
; TLINK does not handle: an unknown type is an error, TYPDEF and the obsolete Intel types are
; skipped.  (The two NOPs are separate entry points.)
BAD_RECORD:	nop	;@057CF
SKIP_TYPDEF:	nop	;@057D0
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
	ja	BAD_RECORD_TYPE	;@057EE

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
	jb	RECORD_TOO_LONG	;@05805
	mov	word ptr ds:[RECORD_IS_32BIT], 0	;@05807
DISPATCH_HANDLER:	shl	bx, 1	;@0580D
	add	bx, word ptr ds:[PASS_RECORD_TABLE]	;@0580F
	jmp	word ptr cs:[bx]	;@05813
BAD_RECORD_TYPE:	call	BAD_OBJECT	;@05816

; RECORD_TOO_LONG: a record longer than TLINK takes (and 32-bit records) are fatal.
RECORD_TOO_LONG:	mov	word ptr ds:[RECORD_IS_32BIT], 1	;@05819
	cmp	bx, 78h	;@0581F
	je	IGNORE_RECORD	;@05822
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@05824
	jne	DISPATCH_HANDLER	;@05829
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@0582B
	xor	cx, cx	;@05831
	push	cx	;@05833
	mov	ax, M_RECORD_32BIT	;@05834
	push	ax	;@05837
	call	FATAL	;@05838

; IGNORE_RECORD: a record type ignored without a word (A6h..AAh).
IGNORE_RECORD:	ret	;@0583B

; the pass-1 handlers of the object records, by record type / 2 (80h THEADR at 40h ...)
PASS1_RECORDS:	iret	;@0583C
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh	;@0583D
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0D1h, 57h, 0D1h, 57h, 0D1h, 57h, 0D1h, 57h, 0D1h, 57h, 0D1h
	db	57h, 0D1h, 57h, 0D1h, 57h, 0D1h, 57h, 32h, 14h, 0D1h, 57h, 0D1h
	db	57h, 0D1h, 57h, 31h, 15h, 6Dh, 16h, 60h, 18h, 0D0h, 57h, 0A4h
	db	1Ah, 0A8h, 1Ah, 0E0h, 1Ah, 80h, 1Bh, 0FBh, 1Bh, 40h, 1Dh, 9, 1Eh
	db	0D1h, 57h, 9Ah, 21h, 0EAh, '!F";X;X;X', 0CFh, 57h, 0CFh, 57h, 92h
	db	24h, 0CFh, 57h, 64h, 18h, 0A8h, 1Ah, 97h, 24h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 'WF"', 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h

; the pass-2 handlers of the object records
PASS2_RECORDS:	iret	;@0593C
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh	;@0593D
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0D1h, 57h, 0D1h, 57h, 0D1h, 57h, 0D1h, 57h, 0D1h, 57h, 0D1h
	db	57h, 0D1h, 57h, 0D1h, 57h, 0D1h, 57h, 0D8h, 25h, 0D1h, 57h, 0D1h
	db	57h, 0D1h, 57h, 0D6h, 2Fh, 0FAh, 3Bh, 0D1h, 57h, 0D1h, 57h, 0D1h
	db	57h, 0D1h, 57h, 0E4h, 3Dh, 0D1h, 57h, 0D1h, 57h, 0D1h, 57h, 0A5h
	db	40h, 0D1h, 'W,C', 8Fh, 'CF";X;X;X', 0CFh, 57h, 0CFh, 57h, 0D1h
	db	57h, 0D1h, 57h, 0D1h, 57h, 0D1h, 57h, 0D1h, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 'WF"', 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh, 57h, 0CFh
	db	57h, 0CFh, 57h, 0CFh, 57h

; ALLOC_SEGMENT_ENTRY: a cleared 0Ah-byte entry in the segment pool ([77Ah]).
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
	dec	word ptr es:[di+4]	;@05A5C
	dec	word ptr es:[di+2]	;@05A60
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
FIND_SEGTABLE_NAMES:	mov	word ptr ds:[OVERLAY_PUBLICS_FOUND], 0	;@05A96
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
	les	di, dword ptr [bx+2]	;@05B0F
	add	di, 18h	;@05B12
	cmp	di, word ptr [bx]	;@05B15
	jbe	@@6	;@05B17
	call	POOL_ALLOC_CHAIN	;@05B19
	pop	bx	;@05B1C
	jae	@@7	;@05B1D
	call	TABLE_OVERFLOW	;@05B1F
@@6:	xchg	word ptr [bx+2], di	;@05B22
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
	mov	word ptr es:[di+2], ax	;@05B6B
	mov	byte ptr es:[di+9], 68h	;@05B6F
	mov	word ptr es:[di+4], dx	;@05B74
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
	and	byte ptr es:[bx+0Eh], 0EFh	;@05BCB
	mov	word ptr es:[bx+2], dx	;@05BD0
	ret	;@05BD4

; FIND_MODULE_SEGMENT: carry clear and SI at the segment entry (11h bytes, at 7AEh) whose name
; is [bp+6], among those after the symbol [bp+4]; carry set when there is none.
FIND_MODULE_SEGMENT:	push	bp	;@05BD5
	mov	bp, sp	;@05BD6
	push	bx	;@05BD8
	push	cx	;@05BD9
	push	di	;@05BDA
	mov	si, word ptr [bp+4]	;@05BDB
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
	mov	bl, byte ptr es:[si+10h]	;@05BFE
	mov	bx, word ptr cs:[bx+5750h]	;@05C02
	add	bx, si	;@05C07
	mov	si, word ptr es:[si+8]	;@05C09
	cmp	bx, word ptr [di+2]	;@05C0D
	je	@@2	;@05C10
@@1:	mov	bx, word ptr es:[bx+8]	;@05C12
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
	cmp	di, word ptr [bp+6]	;@05C4B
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

; CHECK_CONFLICT: warns that a module's name conflicts with another module's.
CHECK_CONFLICT:	push	bp	;@05C66
	mov	bp, sp	;@05C67
	sub	sp, 90h	;@05C69
	push	si	;@05C6D
	push	di	;@05C6E
	xor	ax, ax	;@05C6F
	mov	word ptr [bp-90h], ax	;@05C71
	mov	word ptr [bp-0Eh], ax	;@05C75
	mov	word ptr [bp-0Ah], ax	;@05C78
	dec	ax	;@05C7B
	mov	word ptr [bp-6], ax	;@05C7C
	mov	ax, word ptr es:[di]	;@05C7F
	mov	word ptr [bp-8], ax	;@05C82
	mov	si, word ptr es:[di+0Ah]	;@05C85
@@1:	cmp	si, -1	;@05C89
	jae	@@6	;@05C8C
	mov	es, word ptr ds:[COMMUNAL_LIST_SEG]	;@05C8E
	mov	ax, word ptr es:[si+0Ah]	;@05C92
	mov	word ptr [bp-0Ch], ax	;@05C96
	mov	ax, word ptr es:[si+6]	;@05C99
	mov	bx, word ptr es:[si+2]	;@05C9D
	mov	cx, word ptr es:[si+8]	;@05CA1
	mov	dx, word ptr es:[si+4]	;@05CA5
	mov	si, word ptr es:[si]	;@05CA9
	push	bx	;@05CAC
	and	bx, 3	;@05CAD
	shl	bx, 1	;@05CB0
	shl	bx, 1	;@05CB2
	shl	bx, 1	;@05CB4
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@05CB6
	pop	bx	;@05CBA
	cmp	word ptr es:[bx+0Ah], 2	;@05CBB
	jb	@@1	;@05CC0
	cmp	word ptr [bp-8], -2	;@05CC2
	jb	@@4	;@05CC6
	cmp	dx, word ptr [bp-8]	;@05CC8
	je	@@2	;@05CCB
	jmp	@@17	;@05CCD
@@2:	cmp	cx, word ptr [bp-0Eh]	;@05CD0
	jb	@@1	;@05CD3
	jne	@@3	;@05CD5
	cmp	ax, word ptr [bp-90h]	;@05CD7
	jb	@@1	;@05CDB
@@3:	mov	word ptr [bp-90h], ax	;@05CDD
	mov	word ptr [bp-6], bx	;@05CE1
	mov	word ptr [bp-0Eh], cx	;@05CE4
	mov	ax, word ptr [bp-0Ch]	;@05CE7
	mov	word ptr [bp-0Ah], ax	;@05CEA
	mov	word ptr [bp-8], dx	;@05CED
	jmp	@@1	;@05CF0
@@4:	cmp	word ptr [bp-6], -1	;@05CF2
	je	@@3	;@05CF6
	cmp	ax, word ptr [bp-90h]	;@05CF8
	jne	@@5	;@05CFC
	cmp	cx, word ptr [bp-0Eh]	;@05CFE
	jne	@@5	;@05D01
	jmp	@@3	;@05D03
@@5:	call	@@19	;@05D05
	jmp	@@3	;@05D08
@@6:	cmp	word ptr [bp-6], -1	;@05D0A
	jne	@@7	;@05D0E
	jmp	@@16	;@05D10
@@7:	push	di	;@05D13
	and	di, 3	;@05D14
	shl	di, 1	;@05D17
	shl	di, 1	;@05D19
	shl	di, 1	;@05D1B
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@05D1D
	pop	di	;@05D21
	mov	ax, word ptr [bp-90h]	;@05D22
	mov	word ptr es:[di+4], ax	;@05D26
	mov	ax, word ptr [bp-0Eh]	;@05D2A
	mov	word ptr es:[di+6], ax	;@05D2D
	mov	bx, word ptr [bp-6]	;@05D31
	mov	word ptr es:[di+2], bx	;@05D34
	mov	si, word ptr [bp-8]	;@05D38
	mov	word ptr es:[di], si	;@05D3B
	mov	word ptr es:[di+0Ah], 0FFFFh	;@05D3E
	cmp	si, -2	;@05D44
	jb	@@8	;@05D47
	jmp	@@16	;@05D49
@@8:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@05D4C
	mov	cx, word ptr es:[si+4]	;@05D50
	cmp	cx, -1	;@05D54
	je	@@9	;@05D57
	mov	cx, di	;@05D59
	xchg	word ptr es:[si+4], cx	;@05D5B
	push	di	;@05D5F
	and	di, 3	;@05D60
	shl	di, 1	;@05D63
	shl	di, 1	;@05D65
	shl	di, 1	;@05D67
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@05D69
	pop	di	;@05D6D
	mov	word ptr es:[di+0Ah], cx	;@05D6E
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@05D72
@@9:	mov	cx, word ptr [bp-0Ah]	;@05D76
	add	word ptr es:[si+6], cx	;@05D79
	add	word ptr ds:[EXE_RELOC_COUNT], cx	;@05D7D
	mov	bx, word ptr [bp-6]	;@05D81
	push	bx	;@05D84
	and	bx, 3	;@05D85
	shl	bx, 1	;@05D88
	shl	bx, 1	;@05D8A
	shl	bx, 1	;@05D8C
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@05D8E
	pop	bx	;@05D92
	add	word ptr es:[bx+0Eh], cx	;@05D93
	push	di	;@05D97
	push	bx	;@05D98
	call	FIND_MODULE_SEGMENT	;@05D99
	jae	@@10	;@05D9C
	jmp	@@16	;@05D9E
@@10:	mov	di, bx	;@05DA1
	mov	al, byte ptr es:[si+10h]	;@05DA3
	mov	bx, word ptr es:[si+2]	;@05DA7
	mov	cx, word ptr es:[si+4]	;@05DAB
	mov	dx, word ptr es:[si+6]	;@05DAF
	push	word ptr es:[si+0Ch]	;@05DB3
	push	word ptr es:[si+0Eh]	;@05DB7
	push	word ptr es:[si+0Ah]	;@05DBB
	push	word ptr es:[si+8]	;@05DBF
	push	di	;@05DC3
	and	di, 3	;@05DC4
	shl	di, 1	;@05DC7
	shl	di, 1	;@05DC9
	shl	di, 1	;@05DCB
	mov	es, word ptr [di+MODULE_POOL_SEGMENTS]	;@05DCD
	pop	di	;@05DD1
	cmp	byte ptr es:[di+10h], 0	;@05DD2
	jne	@@11	;@05DD7
	mov	byte ptr es:[di+10h], al	;@05DD9
@@11:	add	word ptr es:[di+24h], bx	;@05DDD
	pop	bx	;@05DE1
	add	word ptr es:[di+20h], bx	;@05DE2
	pop	bx	;@05DE6
	add	word ptr es:[di+28h], bx	;@05DE7
	add	word ptr es:[di+22h], cx	;@05DEB
	mov	ax, word ptr es:[di+28h]	;@05DEF
	cmp	ax, word ptr ds:[MAX_MODULE_CORRELATIONS]	;@05DF3
	jbe	@@12	;@05DF7
	mov	word ptr ds:[MAX_MODULE_CORRELATIONS], ax	;@05DF9
@@12:	cmp	dx, word ptr ds:[MAX_MODULE_LOCALS]	;@05DFC
	jbe	@@13	;@05E00
	mov	word ptr ds:[MAX_MODULE_LOCALS], dx	;@05E02
@@13:	add	word ptr es:[di+1Ch], dx	;@05E06
	pop	dx	;@05E0A
	add	word ptr es:[di+34h], dx	;@05E0B
	mov	dx, word ptr es:[di+34h]	;@05E0F
	cmp	dx, word ptr ds:[MAX_COVERAGE_RECORDS]	;@05E13
	jbe	@@14	;@05E17
	mov	word ptr ds:[MAX_COVERAGE_RECORDS], dx	;@05E19
@@14:	pop	dx	;@05E1D
	add	word ptr es:[di+32h], dx	;@05E1E
	mov	dx, word ptr es:[di+32h]	;@05E22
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
	or	byte ptr es:[si+9], 1	;@05E54
@@16:	pop	di	;@05E59
	pop	si	;@05E5A
	mov	sp, bp	;@05E5B
	pop	bp	;@05E5D
	ret	;@05E5E
@@17:	cmp	word ptr [bp-6], -1	;@05E5F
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
	mov	si, word ptr es:[di+0Ch]	;@05E83
	push	si	;@05E87
	and	si, 3	;@05E88
	shl	si, 1	;@05E8B
	shl	si, 1	;@05E8D
	shl	si, 1	;@05E8F
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]	;@05E91
	pop	si	;@05E95
	cmp	byte ptr es:[si+3], 40h	;@05E96
	mov	di, 28h	;@05E9B
	je	@@20	;@05E9E
	call	COPY_NAME	;@05EA0
	jmp	short @@21	;@05EA3
@@20:	push	bx	;@05EA5
	call	DEMANGLE_NAME	;@05EA6
	pop	bx	;@05EA9
@@21:	mov	si, word ptr [bp-6]	;@05EAA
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
	mov	ax, 5756h	;@05ED1
	push	ax	;@05ED4
	call	far ptr PM_0CDAE	;@05ED5
	pop	bx	;@05EDA
	push	bx	;@05EDB
	push	ss	;@05EDC
	lea	ax, [bp-8Eh]	;@05EDD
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
	lea	ax, [bp-8Eh]	;@05F10
	push	ax	;@05F14
	call	far ptr PM_0CDAE	;@05F15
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

; COMMON_TOO_BIG: a common (communal) segment over 64K.
COMMON_TOO_BIG:	push	bp	;@05F38
	mov	bp, sp	;@05F39
	sub	sp, 0Ah	;@05F3B
	mov	word ptr [bp-0Ah], 0FFFFh	;@05F3E
	push	ax	;@05F43
	push	bx	;@05F44
	push	cx	;@05F45
	push	dx	;@05F46
	push	si	;@05F47
	push	di	;@05F48
	call	CHECK_CONFLICT	;@05F49
	mov	si, di	;@05F4C
	push	si	;@05F4E
	and	si, 3	;@05F4F
	shl	si, 1	;@05F52
	shl	si, 1	;@05F54
	shl	si, 1	;@05F56
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@05F58
	pop	si	;@05F5C
	mov	ax, word ptr es:[si+2]	;@05F5D
	mov	word ptr [bp-2], ax	;@05F61
	cmp	ax, 0FFFFh	;@05F64
	jne	@@1	;@05F67
	jmp	@@12	;@05F69
@@1:	mov	ax, word ptr es:[si+4]	;@05F6C
	mov	word ptr [bp-4], ax	;@05F70
	mov	ax, word ptr es:[si+6]	;@05F73
	mov	word ptr [bp-6], ax	;@05F77
	mov	di, word ptr es:[si]	;@05F7A
	mov	word ptr [bp-8], di	;@05F7D
	cmp	di, -2	;@05F80
	jae	@@2	;@05F83
	jmp	@@10	;@05F85
@@2:	jne	@@8	;@05F88
	mov	dx, word ptr [bp-6]	;@05F8A
	mov	ax, word ptr [bp-4]	;@05F8D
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
	mov	word ptr es:[si+6], ax	;@05FD3
	mov	word ptr es:[si+4], ax	;@05FD7
	mov	ax, word ptr [bp-0Ah]	;@05FDB
	mov	word ptr es:[si], ax	;@05FDE
	and	byte ptr es:[si+0Eh], 0F7h	;@05FE1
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
	mov	byte ptr es:[di+9], al	;@06018
	mov	word ptr es:[di+2], dx	;@0601C
	mov	ax, word ptr [bp-2]	;@06020
	mov	word ptr es:[di+4], ax	;@06023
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
	mov	ax, word ptr es:[di+6]	;@06041
	push	ax	;@06045
	add	ax, word ptr [bp-4]	;@06046
	mov	word ptr es:[di+6], ax	;@06049
	mov	al, byte ptr es:[di+8]	;@0604D
	mov	ah, 0	;@06051
	push	ax	;@06053
	adc	ax, word ptr [bp-6]	;@06054
	mov	byte ptr es:[di+8], al	;@06057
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
	pop	word ptr es:[si+6]	;@06076
	pop	word ptr es:[si+4]	;@0607A
	mov	word ptr es:[si], di	;@0607E
	and	byte ptr es:[si+0Eh], 0F7h	;@06081
@@12:	pop	di	;@06086
	pop	si	;@06087
	pop	dx	;@06088
	pop	cx	;@06089
	pop	bx	;@0608A
	pop	ax	;@0608B
	mov	sp, bp	;@0608C
	pop	bp	;@0608E
	ret	;@0608F
@@13:	cmp	word ptr [bp-8], -1	;@06090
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
	mov	byte ptr es:[di+9], cl	;@06128
	mov	dx, word ptr ds:[FAR_BSS_NAME]	;@0612C
	mov	word ptr es:[di+2], dx	;@06130
	mov	ax, word ptr [bp-2]	;@06134
	mov	word ptr es:[di+4], ax	;@06137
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
	mov	word ptr es:[di+6], ax	;@06157
	mov	byte ptr es:[di+8], dl	;@0615B
	cmp	word ptr [bp-0Ah], -1	;@0615F
	jne	@@16	;@06163
	mov	word ptr [bp-0Ah], di	;@06165
@@16:	pop	cx	;@06168
	ret	;@06169

; CHECK_COMMON_SIZES: each communal symbol of a linked module gets COMMON_TOO_BIG's check.
CHECK_COMMON_SIZES:	push	ax	;@0616A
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
@@2:	test	byte ptr es:[di+0Eh], 14h	;@06187
	jne	@@4	;@0618C
	test	byte ptr es:[di+0Eh], 8	;@0618E
	je	@@4	;@06193
	push	bx	;@06195
	mov	bx, word ptr es:[di+2]	;@06196
	push	bx	;@0619A
	and	bx, 3	;@0619B
	shl	bx, 1	;@0619E
	shl	bx, 1	;@061A0
	shl	bx, 1	;@061A2
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@061A4
	pop	bx	;@061A8
	mov	ax, word ptr es:[bx+0Ah]	;@061A9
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
	cmp	byte ptr es:[di+0Eh], 1	;@061C2
	je	@@4	;@061C7
@@3:	call	COMMON_TOO_BIG	;@061C9
@@4:	add	di, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@061CC
@@5:	cmp	di, word ptr [bx+2]	;@061D0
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

; PROCESS_MODULE: the module entry SI (table at 736h), unless already done (+0Ah is 2 or more).
PROCESS_MODULE:	push	si	;@061F7
	and	si, 3	;@061F8
	shl	si, 1	;@061FB
	shl	si, 1	;@061FD
	shl	si, 1	;@061FF
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@06201
	pop	si	;@06205
	cmp	word ptr es:[si+0Ah], 2	;@06206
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
	mov	word ptr es:[si+0Ah], 2	;@06226
	push	si	;@0622C
	add	ax, word ptr es:[si+0Eh]	;@0622D
	cmp	si, word ptr ds:[CURRENT_MODULE_NUMBER]	;@06231
	jne	@@2	;@06235
	mov	cx, word ptr ds:[EXTERN_LIST_TAIL]	;@06237
	add	cx, 2	;@0623B
	mov	word ptr [bp-2], 0FFFFh	;@0623E
	jmp	short @@3	;@06243
@@2:	mov	bl, byte ptr es:[si+10h]	;@06245
	mov	bh, 0	;@06249
	mov	bx, word ptr cs:[bx+5750h]	;@0624B
	push	si	;@06250
	add	si, bx	;@06251
	mov	word ptr [bp-2], si	;@06253
	cmp	si, word ptr [di+2]	;@06256
	pop	si	;@06259
	jae	@@6	;@0625A
	mov	cx, word ptr es:[bx+si+4]	;@0625C
@@3:	mov	bx, word ptr es:[si+4]	;@06260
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
	or	byte ptr es:[si+0Eh], 1	;@06281
	test	byte ptr es:[si+0Eh], 18h	;@06286
	jne	@@8	;@0628B
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0628D
	je	@@7	;@06292
	test	byte ptr es:[si+0Eh], 20h	;@06294
	je	@@7	;@06299
	mov	si, word ptr es:[si+2]	;@0629B
	mov	es, word ptr ds:[IMPORT_TABLE_SEG]	;@0629F
	mov	word ptr es:[si+6], 0FFFFh	;@062A3
	jmp	short @@8	;@062A9
@@6:	mov	bx, word ptr es:[si+4]	;@062AB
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
	mov	cx, word ptr es:[si+4]	;@062C6
	mov	word ptr [bp-2], si	;@062CA
	pop	si	;@062CD
	push	si	;@062CE
	and	si, 3	;@062CF
	shl	si, 1	;@062D2
	shl	si, 1	;@062D4
	shl	si, 1	;@062D6
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@062D8
	pop	si	;@062DC
	jmp	@@4	;@062DD
@@7:	mov	si, word ptr es:[si+2]	;@062DF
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
	mov	word ptr es:[si+0Ah], dx	;@062FD
	mov	bx, word ptr es:[si+2]	;@06301
	push	si	;@06305
	mov	si, word ptr [bp-2]	;@06306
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
	mov	cx, word ptr es:[si+2]	;@06326
@@11:	pop	si	;@0632A
@@12:	cmp	bx, cx	;@0632B
	jae	@@16	;@0632D
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0632F
	push	ax	;@06333
	mov	ax, word ptr es:[bx+2]	;@06334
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
	mov	byte ptr es:[bx+9], 0FFh	;@0635D
	jmp	@@14	;@06362
@@16:	pop	di	;@06364
	pop	cx	;@06365
	pop	bx	;@06366
	mov	sp, bp	;@06367
	pop	bp	;@06369
	ret	;@0636A

; PROCESS_MODULES: (a phase of LINK) process the start module (3F6h), then every module entry
; not yet done (+0Ah = 0), up to 184h.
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
	cmp	word ptr es:[si+0Ah], 1	;@0638F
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
@@3:	cmp	word ptr es:[si+0Ah], 0	;@063AF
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
	mov	bl, byte ptr es:[si+10h]	;@063CE
	mov	bh, 0	;@063D2
	add	si, word ptr cs:[bx+5750h]	;@063D4
	cmp	si, word ptr [di+2]	;@063D9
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
	call	CHECK_COMMON_SIZES	;@06413
	ret	;@06416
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
	test	byte ptr es:[bx+0Eh], 18h	;@06436
	jne	@@1	;@0643B
	mov	bx, word ptr es:[bx+2]	;@0643D
	push	bx	;@06441
	and	bx, 3	;@06442
	shl	bx, 1	;@06445
	shl	bx, 1	;@06447
	shl	bx, 1	;@06449
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@0644B
	pop	bx	;@0644F
	cmp	word ptr es:[bx+0Ah], 2	;@06450
	jae	@@1	;@06455
	mov	dx, word ptr ds:[MODULE_ORDER_COUNTER]	;@06457
	mov	si, bx	;@0645B
	xor	ax, ax	;@0645D
	call	PROCESS_MODULE	;@0645F
	mov	word ptr ds:[MODULE_ORDER_COUNTER], dx	;@06462
	add	word ptr ds:[EXE_RELOC_COUNT], ax	;@06466
@@1:	ret	;@0646A

; COMPARE_BY_FRAME: the SORT comparison LINK uses on the segment list (7BEh) after the group
; checks: segments in groups or overlays (flags E0h) by their frame (+2).
COMPARE_BY_FRAME:	push	bx	;@0646B
	push	ax	;@0646C
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0646D
	test	byte ptr es:[si+9], 0E0h	;@06471
	je	@@1	;@06476
	test	byte ptr es:[di+9], 0E0h	;@06478
	je	@@2	;@0647D
	mov	bx, word ptr es:[di+2]	;@0647F
	mov	ax, word ptr es:[si+2]	;@06483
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
@@8:	push	word ptr es:[si+2]	;@06511
	mov	bx, word ptr es:[di+2]	;@06515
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
	mov	si, word ptr es:[si+2]	;@06545
	mov	di, word ptr es:[di+2]	;@06549
	push	si	;@0654D
	and	si, 3	;@0654E
	shl	si, 1	;@06551
	shl	si, 1	;@06553
	shl	si, 1	;@06555
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]	;@06557
	pop	si	;@0655B
	xor	cx, cx	;@0655C
	mov	al, byte ptr es:[si+2]	;@0655E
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
	mov	al, byte ptr es:[di+2]	;@0658D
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
	cmp	ax, word ptr es:[si+2]	;@065C1
	jne	@@13	;@065C5
	inc	cl	;@065C7
@@13:	cmp	ax, word ptr es:[di+2]	;@065C9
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
	cmp	ax, word ptr es:[si+2]	;@06611
	jne	@@20	;@06615
	inc	cl	;@06617
@@20:	cmp	ax, word ptr es:[di+2]	;@06619
	jne	@@21	;@0661D
	inc	ch	;@0661F
@@21:	cmp	cl, ch	;@06621
	jne	@@27	;@06623
	jmp	short @@28	;@06625
@@22:	xor	cx, cx	;@06627
	mov	ax, word ptr ds:[BEGDATA_NAME]	;@06629
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0662C
	cmp	ax, word ptr es:[si+2]	;@06630
	jne	@@23	;@06634
	inc	cl	;@06636
@@23:	cmp	ax, word ptr es:[di+2]	;@06638
	jne	@@24	;@0663C
	inc	ch	;@0663E
@@24:	cmp	ch, cl	;@06640
	jne	@@27	;@06642
	and	cx, cx	;@06644
	jne	@@28	;@06646
	xor	cx, cx	;@06648
	mov	ax, word ptr ds:[BSS_NAME]	;@0664A
	cmp	ax, word ptr es:[si+2]	;@0664D
	jne	@@25	;@06651
	inc	cl	;@06653
@@25:	cmp	ax, word ptr es:[di+2]	;@06655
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

; ASSIGN_STUB_OFFSETS: give the publics of an overlay segment their 5-byte entries in its stub
; segment (from offset +6), and the stub segment its size.
ASSIGN_STUB_OFFSETS:	push	ax	;@06677
	push	cx	;@06678
	push	si	;@06679
	mov	ax, word ptr es:[bx+4]	;@0667A
	mov	si, word ptr es:[di+4]	;@0667E
	mov	word ptr es:[di+4], bx	;@06682
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06686
	mov	cx, word ptr es:[bx+6]	;@0668A
@@1:	cmp	si, -1	;@0668E
	je	@@2	;@06691
	push	si	;@06693
	and	si, 3	;@06694
	shl	si, 1	;@06697
	shl	si, 1	;@06699
	shl	si, 1	;@0669B
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@0669D
	pop	si	;@066A1
	push	word ptr es:[si+0Ah]	;@066A2
	mov	word ptr es:[si+8], cx	;@066A6
	mov	word ptr es:[si+0Ah], ax	;@066AA
	mov	ax, si	;@066AE
	add	cx, 5	;@066B0
	pop	si	;@066B3
	jmp	@@1	;@066B4
@@2:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@066B6
	mov	word ptr es:[bx+4], ax	;@066BA
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@066BE
	mov	word ptr es:[bx+6], cx	;@066C2
	pop	si	;@066C6
	pop	cx	;@066C7
	pop	ax	;@066C8
	ret	;@066C9

; MAKE_STUB_SEGMENTS: a stub segment (attributes 60h) for each overlay segment, in the
; overlaid segments' place.
MAKE_STUB_SEGMENTS:	push	bp	;@066CA
	mov	bp, sp	;@066CB
	lea	sp, [bp-6]	;@066CD
	push	si	;@066D0
	push	di	;@066D1
	xor	si, si	;@066D2
	mov	ax, word ptr ds:[SEGDEF_TABLE_END]	;@066D4
	mov	word ptr [bp-2], ax	;@066D7
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@066DA
	jmp	short @@3	;@066DE
@@1:	jmp	@@7	;@066E0
@@2:	add	si, 0Ah	;@066E3
@@3:	cmp	si, word ptr [bp-2]	;@066E6
	jae	@@1	;@066E9
	cmp	word ptr es:[si+2], -1	;@066EB
	je	@@2	;@066F0
	mov	dx, word ptr es:[si]	;@066F2
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@066F5
	call	SEGMENT_KIND	;@066F9
	mov	byte ptr [bp-4], al	;@066FC
	mov	di, si	;@066FF
	cmp	al, 3	;@06701
	jl	@@5	;@06703
	call	ALLOC_SEGMENT_ENTRY	;@06705
	mov	byte ptr es:[di+9], 60h	;@06708
	mov	cx, word ptr es:[si]	;@0670D
	mov	word ptr es:[di], cx	;@06710
	mov	cx, word ptr es:[si+4]	;@06713
	mov	word ptr es:[di+4], cx	;@06717
	mov	cx, word ptr ds:[STUBSEG_NAME]	;@0671B
	mov	word ptr es:[di+2], cx	;@0671F
	mov	word ptr es:[di+6], 20h	;@06723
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
	xchg	word ptr es:[di+2], ax	;@0674C
	cmp	ax, 0FFFEh	;@06750
	je	@@2	;@06753
	xchg	ax, di	;@06755
	mov	word ptr es:[di], dx	;@06756
	cmp	byte ptr [bp-4], 3	;@06759
	jne	@@5	;@0675D
@@6:	call	ASSIGN_STUB_OFFSETS	;@0675F
	jmp	@@5	;@06762
@@7:	pop	di	;@06764
	pop	si	;@06765
	mov	sp, bp	;@06766
	pop	bp	;@06768
	ret	;@06769

; FIND_EARLIER_SEGMENT: BX = an earlier segment entry of the same name and class as SI (or of the
; same group) that is an overlay segment.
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
	mov	dx, word ptr es:[si+2]	;@06793
	cmp	dx, word ptr es:[bx+2]	;@06797
	jne	@@1	;@0679B
@@4:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0679D
	mov	dh, byte ptr es:[bx+9]	;@067A1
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
	mov	dx, word ptr es:[si+2]	;@067D7
	cmp	dx, word ptr es:[bx+2]	;@067DB
	jne	@@7	;@067DF
	mov	dh, byte ptr es:[bx+9]	;@067E1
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

; SEGMENT_IN_TWO_GROUPS: a segment that two groups claim (a warning).
SEGMENT_IN_TWO_GROUPS:	push	bp	;@06800
	mov	bp, sp	;@06801
	push	si	;@06803
	push	di	;@06804
	xor	si, si	;@06805
	jmp	short @@3	;@06807
@@1:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06809
	mov	byte ptr es:[si+9], 0FFh	;@0680D
@@2:	add	si, 0Ah	;@06812
@@3:	cmp	si, word ptr ds:[SEGDEF_TABLE_END]	;@06815
	jae	@@5	;@06819
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0681B
	mov	dl, byte ptr es:[si+9]	;@0681F
	cmp	dl, 0FFh	;@06823
	je	@@2	;@06826
	mov	bx, word ptr es:[si+4]	;@06828
	push	bx	;@0682C
	and	bx, 3	;@0682D
	shl	bx, 1	;@06830
	shl	bx, 1	;@06832
	shl	bx, 1	;@06834
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@06836
	pop	bx	;@0683A
	mov	ax, word ptr es:[bx+0Ah]	;@0683B
	cmp	ax, 1	;@0683F
	je	@@1	;@06842
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06844
	mov	word ptr es:[si+2], 0FFFEh	;@06848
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
	xchg	word ptr es:[bx+2], ax	;@06884
	mov	word ptr es:[si+2], ax	;@06888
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
	mov	ax, 5762h	;@068B6
	push	ax	;@068B9
	call	far ptr PM_0CDAE	;@068BA
	mov	di, 28h	;@068BF
	pop	si	;@068C2
	call	COPY_NAME	;@068C3
	push	ds	;@068C6
	mov	ax, 78h	;@068C7
	push	ax	;@068CA
	push	ds	;@068CB
	mov	ax, 28h	;@068CC
	push	ax	;@068CF
	call	far ptr PM_0CDAE	;@068D0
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

; CHECK_SEGMENT_SIZE: a segment over 64K is an error.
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
@@3:	mov	word ptr [bp-6], di	;@06920
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@06923
	mov	si, word ptr es:[di]	;@06927
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0692A
	call	SEGMENT_KIND	;@0692E
	mov	byte ptr [bp-0Ah], al	;@06931
	cmp	al, 0FFh	;@06934
	jne	@@4	;@06936
	cmp	word ptr ds:[STACK_SEGMENT], -1	;@06938
	jne	@@4	;@0693D
	mov	word ptr ds:[STACK_SEGMENT], si	;@0693F
@@4:	mov	al, byte ptr es:[si+9]	;@06943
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
@@6:	mov	ax, word ptr es:[si+6]	;@06960
	mov	word ptr [bp-2], ax	;@06964
	mov	al, byte ptr es:[si+8]	;@06967
	mov	ah, 0	;@0696B
	mov	word ptr [bp-4], ax	;@0696D
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06970
	mov	word ptr es:[si+2], si	;@06974
	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@06978
	jne	@@8	;@0697D
	mov	di, 6	;@0697F
	push	di	;@06982
	mov	di, 7ECh	;@06983
	call	POOL_ALLOC	;@06986
	jae	@@7	;@06989
	call	TABLE_OVERFLOW	;@0698B
@@7:	mov	word ptr es:[di], si	;@0698E
	mov	ax, word ptr [bp-4]	;@06991
	mov	word ptr es:[di+4], ax	;@06994
	mov	ax, word ptr [bp-2]	;@06998
	mov	word ptr es:[di+2], ax	;@0699B
	mov	word ptr [bp-8], di	;@0699F
@@8:	jmp	@@18	;@069A2
@@9:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@069A5
	mov	word ptr es:[si+2], cx	;@069A9
	cmp	al, 18h	;@069AD
	jb	@@11	;@069AF
	mov	di, cx	;@069B1
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@069B3
	mov	ax, word ptr es:[si+6]	;@069B7
	cmp	ax, word ptr es:[di+6]	;@069BB
	jbe	@@10	;@069BF
	xchg	word ptr es:[di+6], ax	;@069C1
	xchg	word ptr es:[si+6], ax	;@069C5
@@10:	jmp	short @@18	;@069C9
@@11:	mov	dx, word ptr [bp-4]	;@069CB
	mov	ax, word ptr [bp-2]	;@069CE
	push	cx	;@069D1
	push	bx	;@069D2
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@069D3
	mov	cl, byte ptr es:[si+9]	;@069D7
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
	add	ax, word ptr es:[si+6]	;@06A08
	adc	dl, byte ptr es:[si+8]	;@06A0C
	mov	word ptr [bp-2], ax	;@06A10
	mov	word ptr [bp-4], dx	;@06A13
	pop	cx	;@06A16
	or	dx, dx	;@06A17
	je	@@17	;@06A19
	or	ax, ax	;@06A1B
	je	@@17	;@06A1D
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@06A1F
	je	@@21	;@06A24
@@17:	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@06A26
	jne	@@18	;@06A2B
	mov	di, word ptr [bp-8]	;@06A2D
	mov	es, word ptr ds:[PACK_SIZE_TABLE_SEG]	;@06A30
	mov	word ptr es:[di+4], dx	;@06A34
	mov	word ptr es:[di+2], ax	;@06A38
@@18:	cmp	byte ptr [bp-0Ah], 0FFh	;@06A3C
	jne	@@19	;@06A40
	mov	ax, word ptr [bp-2]	;@06A42
	mov	word ptr ds:[STACK_END_LOW], ax	;@06A45
	mov	ax, word ptr [bp-4]	;@06A48
	mov	word ptr ds:[STACK_END_HIGH], ax	;@06A4B
@@19:	mov	di, word ptr [bp-6]	;@06A4E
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

; APPLY_DEF_STACKSIZE: give the program's stack segment the .DEF file's STACKSIZE (the first
; segment of stack kind gets it, any other none).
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
	mov	byte ptr es:[si+8], 0	;@06AC7
	mov	word ptr es:[si+6], bx	;@06ACC
	jmp	short @@4	;@06AD0
@@3:	mov	byte ptr es:[si+8], 0	;@06AD2
	mov	word ptr es:[si+6], 0	;@06AD7
@@4:	sub	si, 0Ah	;@06ADD
	jne	@@1	;@06AE0
@@5:	pop	si	;@06AE2
	pop	cx	;@06AE3
	pop	bx	;@06AE4
	pop	ax	;@06AE5
	ret	;@06AE6

; ADD_PAIR_IF_NEW: add the name at ES:DI to the 4-byte table at 7B6h (count 7B4h) unless it is
; there.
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
	mov	word ptr es:[bx+2], si	;@06B19
@@4:	pop	bx	;@06B1D
	pop	cx	;@06B1E
	ret	;@06B1F

; FIND_PAIR_VALUE: the word stored with name [bp+4] in the table at 7B6h; a name that is not
; there is internal error 3.
FIND_PAIR_VALUE:	push	bp	;@06B20
	mov	bp, sp	;@06B21
	xor	di, di	;@06B23
@@1:	cmp	di, word ptr ds:[PAIR_TABLE_END]	;@06B25
	jae	@@2	;@06B29
	mov	es, word ptr ds:[PAIR_TABLE_SEG]	;@06B2B
	mov	ax, word ptr [bp+4]	;@06B2F
	cmp	word ptr es:[di], ax	;@06B32
	je	@@3	;@06B35
	add	di, 4	;@06B37
	jmp	@@1	;@06B3A
@@2:	mov	ax, 3	;@06B3C
	call	INTERNAL_ERROR	;@06B3F
@@3:	mov	ax, word ptr es:[di+2]	;@06B42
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

; ALLOC_GROUP_ENTRY: a cleared 14h-byte entry in the group pool ([79Ah]).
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
	mov	word ptr es:[di+4], si	;@06B80
	mov	ax, word ptr ds:[NE_SEGMENT_COUNT]	;@06B84
	inc	ax	;@06B87
	mov	word ptr ds:[NE_SEGMENT_COUNT], ax	;@06B88
	mov	word ptr es:[di+6], ax	;@06B8B
	pop	cx	;@06B8F
	pop	ax	;@06B90
	ret	;@06B91

; FIND_ENTRY_7EE: the 6-byte entry for SI in the table at 7EEh; missing is internal error 4.
FIND_ENTRY_7EE:	push	di	;@06B92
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
@@4:	cmp	word ptr es:[di+4], 0	;@06BB1
	jne	@@3	;@06BB6
	cmp	word ptr ds:[PACK_CODE_LIMIT], 0	;@06BB8
	je	@@7	;@06BBD
	add	ax, word ptr es:[di+2]	;@06BBF
	jb	@@5	;@06BC3
	cmp	ax, word ptr ds:[PACK_CODE_LIMIT]	;@06BC5
	jbe	@@6	;@06BC9
@@5:	stc	;@06BCB
	jmp	short @@8	;@06BCC
@@6:	clc	;@06BCE
	jmp	short @@8	;@06BCF
@@7:	add	ax, word ptr es:[di+2]	;@06BD1
	jb	@@8	;@06BD5
@@8:	pop	di	;@06BD7
	ret	;@06BD8

; CHECK_GROUPS: groups must not overlap or exceed 64K.
CHECK_GROUPS:	push	bp	;@06BD9
	mov	bp, sp	;@06BDA
	sub	sp, 1Ah	;@06BDC
	push	si	;@06BDF
	push	di	;@06BE0
	call	ADD_ALL_PAIRS	;@06BE1
	mov	ax, 0FFFFh	;@06BE4
	mov	word ptr [bp-8], ax	;@06BE7
	mov	word ptr [bp-12h], ax	;@06BEA
	mov	word ptr [bp-14h], ax	;@06BED
	mov	word ptr [bp-1Ah], ax	;@06BF0
	xor	si, si	;@06BF3
	jmp	short @@3	;@06BF5
@@1:	jmp	@@39	;@06BF7
@@2:	mov	si, word ptr [bp-6]	;@06BFA
	add	si, 2	;@06BFD
@@3:	cmp	si, word ptr ds:[SORT_LIST_END]	;@06C00
	jae	@@1	;@06C04
	mov	word ptr [bp-6], si	;@06C06
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@06C09
	mov	si, word ptr es:[si]	;@06C0D
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06C10
	cmp	byte ptr ds:[DOSSEG_ORDER], 1	;@06C14
	jne	@@5	;@06C19
	mov	cx, word ptr es:[si]	;@06C1B
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06C1E
	mov	dx, word ptr es:[si+2]	;@06C22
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
	mov	byte ptr [bp-16h], al	;@06C5D
	mov	dl, byte ptr es:[si+9]	;@06C60
	mov	byte ptr [bp-18h], dl	;@06C64
	test	dl, 0E0h	;@06C67
	je	@@2	;@06C6A
	mov	ax, word ptr es:[si+6]	;@06C6C
	mov	word ptr [bp-0Eh], ax	;@06C70
	mov	al, byte ptr es:[si+8]	;@06C73
	mov	ah, 0	;@06C77
	mov	word ptr [bp-0Ch], ax	;@06C79
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06C7C
	xor	ax, ax	;@06C80
	xchg	word ptr es:[si+6], ax	;@06C82
	mov	word ptr [bp-4], ax	;@06C86
	mov	bx, word ptr es:[si+2]	;@06C89
	mov	di, 0FFFFh	;@06C8D
	xchg	word ptr es:[si], di	;@06C90
	mov	word ptr [bp-2], di	;@06C93
	cmp	di, -1	;@06C96
	jne	@@6	;@06C99
	cmp	word ptr [bp-12h], -1	;@06C9B
	jne	@@8	;@06C9F
	jmp	@@12	;@06CA1
@@6:	cmp	word ptr [bp-12h], -1	;@06CA4
	jne	@@8	;@06CA8
	push	di	;@06CAA
	push	di	;@06CAB
	call	FIND_PAIR_VALUE	;@06CAC
	pop	di	;@06CAF
	mov	word ptr [bp-12h], ax	;@06CB0
	mov	word ptr [bp-14h], di	;@06CB3
	cmp	word ptr [bp-6], ax	;@06CB6
	je	@@7	;@06CB9
	jmp	@@16	;@06CBB
@@7:	mov	word ptr [bp-12h], 0FFFFh	;@06CBE
	jmp	@@16	;@06CC3
@@8:	mov	ax, word ptr [bp-6]	;@06CC6
	cmp	ax, word ptr [bp-12h]	;@06CC9
	je	@@11	;@06CCC
	mov	cx, word ptr [bp-2]	;@06CCE
	cmp	cx, -1	;@06CD1
	je	@@9	;@06CD4
	cmp	cx, word ptr [bp-14h]	;@06CD6
	je	@@9	;@06CD9
	mov	al, byte ptr ds:[NEW_EXE_OUTPUT]	;@06CDB
	or	al, byte ptr ds:[OVERLAYS_PRESENT]	;@06CDE
	je	@@9	;@06CE2
	push	si	;@06CE4
	mov	si, word ptr [bp-14h]	;@06CE5
	mov	di, 28h	;@06CE8
	call	COPY_NAME	;@06CEB
	mov	si, word ptr [bp-2]	;@06CEE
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
	mov	ax, word ptr [bp-14h]	;@06D17
	mov	word ptr es:[si], ax	;@06D1A
@@10:	mov	di, word ptr [bp-14h]	;@06D1D
	push	di	;@06D20
	and	di, 3	;@06D21
	shl	di, 1	;@06D24
	shl	di, 1	;@06D26
	shl	di, 1	;@06D28
	mov	es, word ptr [di+NAME_POOL_SEGMENTS]	;@06D2A
	pop	di	;@06D2E
	mov	di, word ptr es:[di]	;@06D2F
	jmp	@@23	;@06D32
@@11:	mov	word ptr [bp-12h], 0FFFFh	;@06D35
	jmp	@@10	;@06D3A
@@12:	test	dl, 1Ch	;@06D3C
	jne	@@13	;@06D3F
	jmp	@@18	;@06D41
@@13:	test	dl, 2	;@06D44
	je	@@14	;@06D47
	jmp	@@18	;@06D49
@@14:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06D4C
	mov	ax, word ptr es:[si]	;@06D50
	mov	bx, word ptr [bp-6]	;@06D53
	sub	bx, 2	;@06D56
	jl	@@16	;@06D59
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@06D5B
	mov	bx, word ptr es:[bx]	;@06D5F
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06D62
	cmp	ax, word ptr es:[bx]	;@06D66
	jne	@@16	;@06D69
	mov	ax, word ptr es:[bx+2]	;@06D6B
	cmp	ax, word ptr es:[si+2]	;@06D6F
	jne	@@16	;@06D73
	mov	dh, byte ptr es:[bx+9]	;@06D75
	test	dh, 1Ch	;@06D79
	je	@@16	;@06D7C
	test	dh, 2	;@06D7E
	jne	@@16	;@06D81
@@15:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06D83
	mov	di, word ptr es:[bx]	;@06D87
	jmp	@@23	;@06D8A
@@16:	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@06D8D
	jne	@@18	;@06D92
	cmp	byte ptr [bp-16h], 1	;@06D94
	jne	@@18	;@06D98
	cmp	word ptr [bp-2], -1	;@06D9A
	jne	@@18	;@06D9E
	cmp	word ptr [bp-8], -1	;@06DA0
	je	@@18	;@06DA4
	mov	ax, word ptr [bp-0Ah]	;@06DA6
	call	FIND_ENTRY_7EE	;@06DA9
	jb	@@18	;@06DAC
	mov	bx, word ptr [bp-8]	;@06DAE
	jmp	@@15	;@06DB1
@@17:	mov	di, word ptr [bp-1Ah]	;@06DB3
	cmp	di, -1	;@06DB6
	je	@@19	;@06DB9
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@06DBB
	cmp	word ptr es:[di+0Dh], 0	;@06DBF
	jne	@@19	;@06DC4
	cmp	word ptr es:[di+0Fh], 0	;@06DC6
	jne	@@19	;@06DCB
	mov	word ptr es:[di+4], si	;@06DCD
	jmp	short @@20	;@06DD1
@@18:	and	dl, 0E0h	;@06DD3
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@06DD6
	jne	@@17	;@06DDB
@@19:	call	ALLOC_GROUP_ENTRY	;@06DDD
	mov	word ptr [bp-1Ah], di	;@06DE0
@@20:	mov	byte ptr es:[di], dl	;@06DE3
	mov	ax, word ptr [bp-4]	;@06DE6
	mov	word ptr es:[di+11h], ax	;@06DE9
	mov	ax, word ptr [bp-0Eh]	;@06DED
	mov	cx, word ptr [bp-0Ch]	;@06DF0
	mov	word ptr es:[di+0Dh], ax	;@06DF3
	mov	word ptr es:[di+0Fh], cx	;@06DF7
	mov	al, byte ptr [bp-16h]	;@06DFB
	mov	byte ptr es:[di+1], al	;@06DFE
	cmp	al, 3	;@06E02
	jl	@@21	;@06E04
	cmp	word ptr ds:[FIRST_OVERLAY_SEGMENT], -1	;@06E06
	jne	@@21	;@06E0B
	mov	word ptr ds:[FIRST_OVERLAY_SEGMENT], di	;@06E0D
@@21:	mov	bx, word ptr [bp-2]	;@06E11
	mov	word ptr es:[di+2], bx	;@06E14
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
	mov	ax, word ptr es:[di+4]	;@06E3D
	mov	word ptr [bp-10h], ax	;@06E41
	mov	dh, dl	;@06E44
	and	dx, 1CE0h	;@06E46
	cmp	dl, byte ptr es:[di]	;@06E4A
	jbe	@@24	;@06E4D
	mov	byte ptr es:[di], dl	;@06E4F
@@24:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@06E52
	jne	@@25	;@06E57
	cmp	byte ptr [bp-16h], 1	;@06E59
	jne	@@25	;@06E5D
	mov	byte ptr es:[di+1], 1	;@06E5F
@@25:	cmp	byte ptr [bp-16h], 0FFh	;@06E64
	jne	@@27	;@06E68
	cmp	word ptr ds:[STACK_SEGMENT], -1	;@06E6A
	jne	@@26	;@06E6F
	mov	word ptr ds:[STACK_SEGMENT], bx	;@06E71
@@26:	mov	byte ptr es:[di+1], 0FFh	;@06E75
@@27:	mov	ax, word ptr [bp-4]	;@06E7A
	add	word ptr es:[di+11h], ax	;@06E7D
	mov	ax, word ptr es:[di+0Dh]	;@06E81
	mov	cx, word ptr es:[di+0Fh]	;@06E85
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
	push	word ptr es:[bx+6]	;@06EAF
	push	word ptr es:[bx+8]	;@06EB3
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
@@35:	add	ax, word ptr [bp-0Eh]	;@06ED7
	adc	cx, word ptr [bp-0Ch]	;@06EDA
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@06EDD
	jne	@@36	;@06EE2
	or	cx, cx	;@06EE4
	je	@@36	;@06EE6
	or	ax, ax	;@06EE8
	jne	@@40	;@06EEA
@@36:	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@06EEC
	mov	word ptr es:[di+0Dh], ax	;@06EF0
	mov	word ptr es:[di+0Fh], cx	;@06EF4
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06EF8
	pop	cx	;@06EFC
	mov	byte ptr es:[si+8], cl	;@06EFD
	pop	word ptr es:[si+6]	;@06F01
	mov	word ptr es:[si], di	;@06F05
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@06F08
	jne	@@37	;@06F0D
	cmp	si, word ptr [bp-10h]	;@06F0F
	je	@@37	;@06F12
	cmp	si, word ptr es:[si+2]	;@06F14
	jne	@@37	;@06F18
	cmp	byte ptr [bp-16h], 1	;@06F1A
	jge	@@37	;@06F1E
	mov	ax, word ptr es:[si+6]	;@06F20
	call	ALLOC_GROUP_ENTRY	;@06F24
	mov	byte ptr es:[di], 20h	;@06F27
	mov	word ptr es:[di+11h], 0	;@06F2B
	mov	word ptr es:[di+0Bh], ax	;@06F31
	mov	byte ptr es:[di+1], 0FEh	;@06F35
@@37:	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@06F3A
	jne	@@38	;@06F3F
	mov	word ptr [bp-8], 0FFFFh	;@06F41
	cmp	byte ptr [bp-16h], 1	;@06F46
	jne	@@38	;@06F4A
	mov	word ptr [bp-8], si	;@06F4C
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@06F4F
	mov	ax, word ptr es:[di+0Dh]	;@06F53
	mov	word ptr [bp-0Ah], ax	;@06F57
@@38:	jmp	@@2	;@06F5A
@@39:	pop	di	;@06F5D
	pop	si	;@06F5E
	mov	sp, bp	;@06F5F
	pop	bp	;@06F61
	ret	;@06F62
@@40:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@06F63
	cmp	word ptr [bp-14h], -1	;@06F67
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
	mov	si, word ptr [bp-14h]	;@06F8C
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

; CHECK_STACK: the stack segment and the initial SP (and none in a COM file).
CHECK_STACK:	push	bp	;@06FBB
	mov	bp, sp	;@06FBC
	sub	sp, 6	;@06FBE
	sub	cx, cx	;@06FC1
	mov	byte ptr [bp-4], cl	;@06FC3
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
	mov	al, byte ptr es:[si+1]	;@07030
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
	mov	ax, word ptr es:[si+0Dh]	;@0704F
	mov	word ptr [bp-2], ax	;@07053
	mov	bx, word ptr es:[si+11h]	;@07056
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
	mov	word ptr es:[si+11h], 0	;@0707C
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
@@15:	mov	ax, word ptr es:[si+0Dh]	;@070AF
	mov	word ptr [bp-2], ax	;@070B3
	mov	bx, word ptr es:[si+0Fh]	;@070B6
@@16:	push	dx	;@070BA
	push	cx	;@070BB
	push	bx	;@070BC
	push	ax	;@070BD
	mov	ax, 0Fh	;@070BE
	and	ax, cx	;@070C1
	mov	word ptr es:[si+0Bh], ax	;@070C3
	xor	ax, cx	;@070C7
	mov	cx, 4	;@070C9
@@17:	shr	dx, 1	;@070CC
	rcr	ax, 1	;@070CE
	loop	@@17	;@070D0
	mov	word ptr es:[si+8], ax	;@070D2
	mov	byte ptr es:[si+0Ah], dl	;@070D6
	cmp	byte ptr es:[si+1], 0FFh	;@070DA
	jne	@@21	;@070DF
	mov	byte ptr ds:[STACK_SEGMENT_FOUND], 1	;@070E1
	mov	word ptr ds:[EXE_INITIAL_SS], ax	;@070E6
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@070E9
	je	@@18	;@070EE
	mov	bx, word ptr es:[si+6]	;@070F0
	mov	word ptr ds:[INITIAL_SS], bx	;@070F4
	mov	ax, word ptr [bp-2]	;@070F8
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
	mov	byte ptr [bp-4], 1	;@07115
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07119
	mov	ax, word ptr es:[bx+6]	;@0711D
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
	cmp	byte ptr [bp-4], 1	;@07139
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

; ADD_FRAME_BASES: (a phase of LINK) for each segment in a group or overlay (flags E0h), add
; its frame's base (+0Bh of the frame record) to the segment's offset (+6, carry into +8).
ADD_FRAME_BASES:	push	ax	;@071DD
	push	bx	;@071DE
	push	dx	;@071DF
	push	si	;@071E0
	push	di	;@071E1
	sub	si, si	;@071E2
	jmp	short @@3	;@071E4
@@1:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@071E6
	cmp	byte ptr es:[si+9], 0FFh	;@071EA
	je	@@2	;@071EF
	test	byte ptr es:[si+9], 0E0h	;@071F1
	je	@@2	;@071F6
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@071F8
	mov	di, word ptr es:[si]	;@071FC
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@071FF
	mov	ax, word ptr es:[di+0Bh]	;@07203
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07207
	add	word ptr es:[si+6], ax	;@0720B
	adc	byte ptr es:[si+8], 0	;@0720F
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
; absolute publics (flags 18h) and those flagged 2.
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
@@2:	mov	al, byte ptr es:[si+0Eh]	;@0723F
	test	al, 18h	;@07243
	jne	@@3	;@07245
	test	al, 2	;@07247
	jne	@@3	;@07249
	mov	di, word ptr es:[si]	;@0724B
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0724E
	mov	ax, word ptr es:[di+6]	;@07252
	mov	dl, byte ptr es:[di+8]	;@07256
	mov	dh, 0	;@0725A
	push	si	;@0725C
	and	si, 3	;@0725D
	shl	si, 1	;@07260
	shl	si, 1	;@07262
	shl	si, 1	;@07264
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@07266
	pop	si	;@0726A
	add	word ptr es:[si+4], ax	;@0726B
	adc	word ptr es:[si+6], dx	;@0726F
@@3:	add	si, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@07273
@@4:	cmp	si, word ptr [bx+2]	;@07277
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

; SPLIT_FRAME_BASES: (a phase of LINK) for each frame record of kind FEh, move the paragraph part
; of its base (+0Bh) into its frame (+8), keeping the low four bits as the offset.
SPLIT_FRAME_BASES:	push	bp	;@07291
	mov	bp, sp	;@07292
	sub	si, si	;@07294
	jmp	short @@3	;@07296
@@1:	mov	dx, word ptr es:[si+8]	;@07298
@@2:	add	si, 14h	;@0729C
@@3:	cmp	si, word ptr ds:[GROUP_TABLE_END]	;@0729F
	jae	@@4	;@072A3
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@072A5
	cmp	byte ptr es:[si+1], 0FEh	;@072A9
	jne	@@1	;@072AE
	mov	ax, word ptr es:[si+0Bh]	;@072B0
	mov	cx, 0Fh	;@072B4
	and	cx, ax	;@072B7
	xor	ax, cx	;@072B9
	mov	word ptr es:[si+0Bh], cx	;@072BB
	mov	cl, 4	;@072BF
	ror	ax, cl	;@072C1
	add	ax, dx	;@072C3
	mov	word ptr es:[si+8], ax	;@072C5
	mov	word ptr es:[si+0Dh], 0FFFFh	;@072C9
	jmp	@@2	;@072CF
@@4:	mov	sp, bp	;@072D1
	pop	bp	;@072D3
	ret	;@072D4

; ENTRY_POINT_ADDRESS: the program's start address as a linear address in DX:AX.
ENTRY_POINT_ADDRESS:	push	bp	;@072D5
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
@@3:	mov	word ptr [bp-4], ax	;@07343
	mov	word ptr [bp-2], dx	;@07346
	mov	si, 4DAh	;@07349
	mov	word ptr [si], 52FBh	;@0734C
	mov	ax, 300h	;@07350
	cmp	byte ptr ds:[OPTION_Z2], 1	;@07353
	jne	@@4	;@07358
	mov	ax, 209h	;@0735A
@@4:	mov	word ptr [si+2], ax	;@0735D
	mov	al, byte ptr ds:[CASE_SENSITIVE]	;@07360
	mov	byte ptr [si+28h], al	;@07363
	mov	ax, word ptr [bp-4]	;@07366
	mov	dx, word ptr [bp-2]	;@07369
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0736C
	je	@@5	;@07371
	cmp	word ptr ds:[FBOV_HEADER_PARAGRAPH], -1	;@07373
	je	@@5	;@07378
	add	ax, word ptr ds:[FBOV_DATA_SIZE]	;@0737A
	adc	dx, word ptr ds:[FBOV_DATA_SIZE+2]	;@0737E
	add	ax, 10h	;@07382
	adc	dx, 0	;@07385
@@5:	mov	word ptr [si+20h], ax	;@07388
	mov	word ptr [si+22h], dx	;@0738B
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
	sub	ax, word ptr [bp-4]	;@073DB
	sbb	dx, word ptr [bp-2]	;@073DE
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

; MAP_ENTRY_POINT: "Program entry point at" in the map.
MAP_ENTRY_POINT:	mov	ax, word ptr ds:[IMAGE_LAST_PAGE]	;@0740B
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
	call	ENTRY_POINT_ADDRESS	;@07449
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

; PREPARE_OVERLAY_TABLES: before the layout is fixed, make room for what the overlay manager's
; publics ask for (47Ah): its segment table (414h) and the program's file name (416h).
PREPARE_OVERLAY_TABLES:	mov	word ptr ds:[WANT_SEGMENT_TABLE], 0	;@07520
	mov	word ptr ds:[WANT_PROGRAM_NAME], 0	;@07526
	mov	bx, word ptr ds:[EXEINFO_SEGMENT]	;@0752C
	cmp	bx, -1	;@07530
	jne	@@1	;@07533
	jmp	@@7	;@07535
@@1:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@07538
	cmp	byte ptr es:[bx+9], 0FFh	;@0753C
	jne	@@2	;@07541
	jmp	@@7	;@07543
@@2:	mov	si, word ptr es:[bx+4]	;@07546
	mov	dx, word ptr es:[bx+6]	;@0754A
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
	mov	ax, word ptr es:[bx+6]	;@07575
	dec	ax	;@07579
@@3:	pop	bx	;@0757A
	add	word ptr es:[bx+11h], ax	;@0757B
	push	si	;@0757F
	and	si, 3	;@07580
	shl	si, 1	;@07583
	shl	si, 1	;@07585
	shl	si, 1	;@07587
	mov	es, word ptr [si+MODULE_POOL_SEGMENTS]	;@07589
	pop	si	;@0758D
	add	word ptr es:[si+0Eh], ax	;@0758E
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
	sub	word ptr es:[bx+0Dh], ax	;@075DE
	mov	bx, word ptr ds:[EXEINFO_SEGMENT]	;@075E2
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@075E6
	mov	word ptr es:[bx+6], dx	;@075EA
@@7:	ret	;@075EE
@@8:	push	di	;@075EF
	and	di, 3	;@075F0
	shl	di, 1	;@075F3
	shl	di, 1	;@075F5
	shl	di, 1	;@075F7
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@075F9
	pop	di	;@075FD
	mov	word ptr es:[di+4], dx	;@075FE
	ret	;@07602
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
	test	byte ptr es:[bx+0Eh], 10h	;@07627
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
@@3:	mov	ax, word ptr es:[bx+4]	;@0764D
	mov	word ptr ds:[OVRTRAP_OFFSET], ax	;@07651
	mov	bx, word ptr es:[bx]	;@07654
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07657
	mov	bx, word ptr es:[bx]	;@0765B
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0765E
	mov	ax, word ptr es:[bx+8]	;@07662
	mov	word ptr ds:[OVRTRAP_FRAME], ax	;@07666
	clc	;@07669
	ret	;@0766A

; SEGMENT_EXTENT: the size of the segment SI for the map, DL:AX: its public and stack parts
; added, its common parts as large as the largest.
SEGMENT_EXTENT:	push	cx	;@0766B
	push	di	;@0766C
	mov	di, si	;@0766D
	sub	ax, ax	;@0766F
	cwd	;@07671
	jmp	short @@4	;@07672
@@1:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@07674
	mov	cl, byte ptr es:[di+9]	;@07678
	and	cl, 1Ch	;@0767C
	cmp	cl, 8	;@0767F
	je	@@4	;@07682
	jb	@@2	;@07684
	cmp	cl, 18h	;@07686
	jae	@@2	;@07689
	add	ax, word ptr es:[di+6]	;@0768B
	adc	dl, byte ptr es:[di+8]	;@0768F
	jmp	short @@5	;@07693
@@2:	cmp	dl, byte ptr es:[di+8]	;@07695
	ja	@@5	;@07699
	jb	@@3	;@0769B
	cmp	ax, word ptr es:[di+6]	;@0769D
	jae	@@5	;@076A1
@@3:	mov	dl, byte ptr es:[di+8]	;@076A3
	mov	ax, word ptr es:[di+6]	;@076A7
	jmp	short @@5	;@076AB
@@4:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@076AD
	mov	ax, word ptr es:[di+6]	;@076B1
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@076B5
	add	ax, word ptr es:[di+6]	;@076B9
	mov	dl, byte ptr es:[di+8]	;@076BD
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@076C1
	adc	dl, byte ptr es:[di+8]	;@076C5
@@5:	add	bx, 2	;@076C9
	cmp	bx, word ptr ds:[SORT_LIST_END]	;@076CC
	jae	@@6	;@076D0
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@076D2
	mov	di, word ptr es:[bx]	;@076D6
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@076D9
	cmp	si, word ptr es:[di+2]	;@076DD
	je	@@1	;@076E1
@@6:	pop	di	;@076E3
	pop	cx	;@076E4
	ret	;@076E5

; MAP_SEGMENT_LINE: one line of the detailed segment map.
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
	mov	al, byte ptr es:[si+9]	;@076F7
	mov	byte ptr [bp-18h], al	;@076FB
	mov	ax, word ptr es:[si]	;@076FE
	mov	word ptr [bp-2], ax	;@07701
	mov	ax, word ptr es:[si+2]	;@07704
	mov	word ptr [bp-4], ax	;@07708
	mov	ax, word ptr es:[si+4]	;@0770B
	mov	word ptr [bp-6], ax	;@0770F
	mov	ax, word ptr es:[si+6]	;@07712
	mov	word ptr [bp-16h], ax	;@07716
	mov	al, byte ptr es:[si+8]	;@07719
	mov	byte ptr [bp-1Ah], al	;@0771D
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07720
	mov	ax, word ptr es:[si+6]	;@07724
	mov	word ptr [bp-0Ah], ax	;@07728
	mov	al, byte ptr es:[si+8]	;@0772B
	mov	ah, 0	;@0772F
	mov	word ptr [bp-0Ch], ax	;@07731
	mov	di, word ptr es:[si]	;@07734
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@07737
	test	byte ptr es:[si+9], 0E0h	;@0773B
	jne	@@1	;@07740
	mov	word ptr [bp-14h], 0FFFFh	;@07742
	mov	word ptr [bp-8], di	;@07747
	jmp	short @@3	;@0774A
@@1:	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0774C
	mov	ax, word ptr es:[di+2]	;@07750
	mov	word ptr [bp-14h], ax	;@07754
	mov	ax, word ptr es:[di+8]	;@07757
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0775B
	jne	@@2	;@07760
	mov	ax, word ptr es:[di+6]	;@07762
@@2:	mov	word ptr [bp-8], ax	;@07766
@@3:	mov	di, word ptr ds:[OUTPUT_POINTER]	;@07769
	mov	al, 20h	;@0776D
	call	PUT_CHAR	;@0776F
	cmp	word ptr [bp+4], 1	;@07772
	je	@@6	;@07776
	call	SEGMENT_EXTENT	;@07778
	mov	word ptr [bp-0Eh], ax	;@0777B
	mov	word ptr [bp-10h], dx	;@0777E
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@07781
	je	@@7	;@07786
	mov	bx, word ptr [bp-8]	;@07788
	mov	cl, 4	;@0778B
	mov	ax, word ptr [bp-0Ah]	;@0778D
	mov	dx, word ptr [bp-0Ch]	;@07790
	call	PUT_LINEAR_ADDRESS	;@07793
	mov	ax, word ptr [bp-0Eh]	;@07796
	mov	dx, word ptr [bp-10h]	;@07799
	cmp	dx, word ptr [bp-0Ch]	;@0779C
	ja	@@4	;@0779F
	cmp	ax, word ptr [bp-0Ah]	;@077A1
	jbe	@@5	;@077A4
@@4:	sub	ax, 1	;@077A6
	sbb	dx, 0	;@077A9
@@5:	call	PUT_LINEAR_ADDRESS	;@077AC
	mov	ax, word ptr [bp-0Eh]	;@077AF
	mov	dx, word ptr [bp-10h]	;@077B2
	sub	ax, word ptr [bp-0Ah]	;@077B5
	sbb	dx, word ptr [bp-0Ch]	;@077B8
	sub	bx, bx	;@077BB
	call	PUT_LINEAR_ADDRESS	;@077BD
	jmp	short @@8	;@077C0
@@6:	jmp	short @@9	;@077C2
@@7:	mov	al, 20h	;@077C4
	call	PUT_CHAR	;@077C6
	mov	ax, word ptr [bp-8]	;@077C9
	call	PUT_HEX_WORD	;@077CC
	call	PUT_INLINE	;@077CF
	db	1, 3Ah	;@077D2
	mov	ax, word ptr [bp-0Ah]	;@077D4
	call	PUT_HEX_WORD	;@077D7
	call	PUT_INLINE	;@077DA
	db	4, '    '	;@077DD
	mov	ax, word ptr [bp-0Eh]	;@077E2
	sub	ax, word ptr [bp-0Ah]	;@077E5
	call	PUT_HEX_WORD	;@077E8
	call	PUT_INLINE	;@077EB
	db	3, 'H  '	;@077EE
@@8:	mov	si, word ptr [bp-2]	;@077F2
	mov	cx, 12h	;@077F5
	call	PUT_NAME_PADDED	;@077F8
	mov	si, word ptr [bp-4]	;@077FB
	call	PUT_PLAIN_NAME	;@077FE
	jmp	@@15	;@07801
@@9:	mov	ax, word ptr [bp-8]	;@07804
	call	PUT_HEX_WORD	;@07807
	mov	al, 3Ah	;@0780A
	call	PUT_CHAR	;@0780C
	mov	ax, word ptr [bp-0Ah]	;@0780F
	call	PUT_HEX_WORD	;@07812
	mov	al, 20h	;@07815
	call	PUT_CHAR	;@07817
	xor	ax, ax	;@0781A
	mov	al, byte ptr [bp-1Ah]	;@0781C
	cmp	al, 0	;@0781F
	je	@@10	;@07821
	call	PUT_HEX_WORD	;@07823
@@10:	mov	ax, word ptr [bp-16h]	;@07826
	call	PUT_HEX_WORD	;@07829
	call	PUT_INLINE	;@0782C
	db	3, ' C='	;@0782F
	mov	si, word ptr [bp-4]	;@07833
	mov	cx, 6	;@07836
	call	PUT_NAME_PADDED	;@07839
	call	PUT_INLINE	;@0783C
	db	2, 53h, 3Dh	;@0783F
	mov	si, word ptr [bp-2]	;@07842
	mov	cx, 0Eh	;@07845
	call	PUT_NAME_PADDED	;@07848
	call	PUT_INLINE	;@0784B
	db	2, 47h, 3Dh	;@0784E
	test	byte ptr [bp-18h], 0E0h	;@07851
	je	@@11	;@07855
	mov	si, word ptr [bp-14h]	;@07857
	mov	cx, 7	;@0785A
	call	PUT_NAME_PADDED	;@0785D
	jmp	short @@12	;@07860
@@11:	call	PUT_INLINE	;@07862
	db	7, '<none> '	;@07865
@@12:	call	PUT_INLINE	;@0786D
	db	2, 4Dh, 3Dh	;@07870
	mov	si, word ptr [bp-6]	;@07873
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
	mov	al, byte ptr [bp-18h]	;@078AC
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
	mov	word ptr [bp-2], ax	;@078CA
	push	si	;@078CD
	push	di	;@078CE
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@078CF
	call	PUT_NEWLINE	;@078D3
	cmp	word ptr [bp-2], 0	;@078D6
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
	mov	ax, word ptr es:[si+2]	;@07984
	cmp	ax, 0FFFFh	;@07988
	je	@@6	;@0798B
	cmp	word ptr [bp-2], 1	;@0798D
	je	@@5	;@07991
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@07993
	test	byte ptr es:[si+9], 0E0h	;@07997
	je	@@6	;@0799C
	cmp	ax, si	;@0799E
	jne	@@6	;@079A0
@@5:	push	word ptr [bp-2]	;@079A2
	call	MAP_SEGMENT_LINE	;@079A5
@@6:	add	di, 2	;@079A8
	jmp	@@4	;@079AB
@@7:	pop	di	;@079AD
	pop	si	;@079AE
	mov	sp, bp	;@079AF
	pop	bp	;@079B1
	ret	;@079B2

; SEGMENT_SORT_KEYS: for the two list entries SI and DI, load their segment records' keys
; (+4, flags +0Eh) for COMPARE_SEGMENTS.
SEGMENT_SORT_KEYS:	push	si	;@079B3
	and	si, 3	;@079B4
	shl	si, 1	;@079B7
	shl	si, 1	;@079B9
	shl	si, 1	;@079BB
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@079BD
	pop	si	;@079C1
	mov	ax, word ptr es:[si+4]	;@079C2
	mov	dl, byte ptr es:[si+0Eh]	;@079C6
	mov	si, word ptr es:[si]	;@079CA
	push	di	;@079CD
	and	di, 3	;@079CE
	shl	di, 1	;@079D1
	shl	di, 1	;@079D3
	shl	di, 1	;@079D5
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@079D7
	pop	di	;@079DB
	mov	bx, word ptr es:[di+4]	;@079DC
	mov	dh, byte ptr es:[di+0Eh]	;@079E0
	mov	di, word ptr es:[di]	;@079E4
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@079E7
	and	dx, 202h	;@079EB
	jne	@@3	;@079EF
	cmp	word ptr es:[si+4], -1	;@079F1
	je	@@1	;@079F6
	or	dl, 1	;@079F8
	mov	si, word ptr es:[si+4]	;@079FB
@@1:	mov	si, word ptr es:[si]	;@079FF
	cmp	word ptr es:[di+4], -1	;@07A02
	je	@@2	;@07A07
	or	dh, 1	;@07A09
	mov	di, word ptr es:[di+4]	;@07A0C
@@2:	mov	di, word ptr es:[di]	;@07A10
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07A13
@@3:	ret	;@07A17

; COMPARE_SEGMENTS: the SORT comparison for the final order of the segment list (7BEh): by the
; segments' flags (202h, 101h) and records (+8).
COMPARE_SEGMENTS:	push	ax	;@07A18
	push	bx	;@07A19
	push	cx	;@07A1A
	push	dx	;@07A1B
	push	di	;@07A1C
	push	si	;@07A1D
	call	SEGMENT_SORT_KEYS	;@07A1E
	test	dx, 202h	;@07A21
	jne	@@4	;@07A25
	mov	si, word ptr es:[si+8]	;@07A27
	mov	di, word ptr es:[di+8]	;@07A2B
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

; COMPARE_SEGMENT_SIZES: a SORT comparison for the segment list: by the segments' flags (202h)
; and then their +6 words (sizes).
COMPARE_SEGMENT_SIZES:	push	ax	;@07A82
	push	bx	;@07A83
	push	cx	;@07A84
	push	dx	;@07A85
	push	di	;@07A86
	push	si	;@07A87
	call	SEGMENT_SORT_KEYS	;@07A88
	and	dx, 202h	;@07A8B
	jne	@@3	;@07A8F
	mov	cx, word ptr es:[si+6]	;@07A91
	cmp	cx, word ptr es:[di+6]	;@07A95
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
; COMPARE_SEGMENT_SIZES): the publics' segment frames (absolute ones as they are), then offsets.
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
	push	word ptr es:[si+6]	;@07ACF
	push	word ptr es:[si+4]	;@07AD3
	mov	dl, byte ptr es:[si+0Eh]	;@07AD7
	mov	si, word ptr es:[si]	;@07ADB
	push	di	;@07ADE
	and	di, 3	;@07ADF
	shl	di, 1	;@07AE2
	shl	di, 1	;@07AE4
	shl	di, 1	;@07AE6
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@07AE8
	pop	di	;@07AEC
	mov	ax, word ptr es:[di+4]	;@07AED
	mov	bx, word ptr es:[di+6]	;@07AF1
	mov	dh, byte ptr es:[di+0Eh]	;@07AF5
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
	mov	cx, word ptr es:[si+6]	;@07B22
@@3:	or	dh, dh	;@07B26
	mov	dx, 0	;@07B28
	jne	@@4	;@07B2B
	mov	dx, word ptr es:[di+6]	;@07B2D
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
	mov	di, word ptr es:[di+0Ch]	;@07B69
	push	si	;@07B6D
	and	si, 3	;@07B6E
	shl	si, 1	;@07B71
	shl	si, 1	;@07B73
	shl	si, 1	;@07B75
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@07B77
	pop	si	;@07B7B
	mov	si, word ptr es:[si+0Ch]	;@07B7C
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

; BUILD_SEGMENT_LIST: clear the segment list (7BCh = 0) and fill it again from the public
; tables (752h...), for the sorts that follow.
BUILD_SEGMENT_LIST:	push	si	;@07BCF
	push	di	;@07BD0
	mov	word ptr ds:[SORT_LIST_END], 0	;@07BD1
	sub	si, si	;@07BD7
	push	si	;@07BD9
	mov	bx, 754h	;@07BDA
	jmp	short @@7	;@07BDD
@@1:	mov	bx, word ptr es:[si+2]	;@07BDF
	mov	es, word ptr ds:[IMPORT_TABLE_SEG]	;@07BE3
	cmp	word ptr es:[bx+6], 0	;@07BE7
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
	test	byte ptr es:[si+0Eh], 20h	;@07C07
	jne	@@1	;@07C0C
@@3:	test	byte ptr es:[si+0Eh], 14h	;@07C0E
	jne	@@6	;@07C13
	mov	bx, word ptr es:[si+2]	;@07C15
	cmp	bx, -1	;@07C19
	je	@@6	;@07C1C
	push	bx	;@07C1E
	and	bx, 3	;@07C1F
	shl	bx, 1	;@07C22
	shl	bx, 1	;@07C24
	shl	bx, 1	;@07C26
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@07C28
	pop	bx	;@07C2C
	cmp	word ptr es:[bx+0Ah], 2	;@07C2D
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
@@7:	cmp	si, word ptr [bx+2]	;@07C4B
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

; PUBLIC_ADDRESS: the address of the public at ES:SI in BX (offset) and CX (frame), zero for a
; public flagged 20h.
PUBLIC_ADDRESS:	xor	ax, ax	;@07C62
	cwd	;@07C64
	test	byte ptr es:[si+0Eh], 20h	;@07C65
	je	@@1	;@07C6A
	mov	cx, ax	;@07C6C
	mov	bx, ax	;@07C6E
	ret	;@07C70
@@1:	push	si	;@07C71
	mov	cx, word ptr es:[si+4]	;@07C72
	mov	bx, word ptr es:[si+6]	;@07C76
	mov	dl, byte ptr es:[si+0Eh]	;@07C7A
	mov	si, word ptr es:[si]	;@07C7E
	test	dl, 2	;@07C81
	jne	@@5	;@07C84
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07C86
	cmp	word ptr es:[si+4], -1	;@07C8A
	je	@@2	;@07C8F
	mov	si, word ptr es:[si+4]	;@07C91
@@2:	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@07C95
	mov	al, byte ptr es:[si+9]	;@07C99
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07C9D
	mov	si, word ptr es:[si]	;@07CA1
	test	al, 0E0h	;@07CA4
	je	@@4	;@07CA6
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07CA8
	mov	ax, word ptr es:[si+8]	;@07CAC
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@07CB0
	je	@@3	;@07CB5
	mov	ax, word ptr es:[si+6]	;@07CB7
@@3:	pop	si	;@07CBB
	ret	;@07CBC
@@4:	mov	dh, 1	;@07CBD
@@5:	mov	ax, si	;@07CBF
	jmp	@@3	;@07CC1

; MAP_PUBLICS: the publics of the map, by name and by value ("idle" for unused ones).
MAP_PUBLICS:	call	BUILD_SEGMENT_LIST	;@07CC3
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@07CC6
	call	PUT_INLINE	;@07CCA
	db	'!  Address         Publics by Name'	;@07CCD
	mov	bp, 7B54h	;@07CEF
	call	@@1	;@07CF2
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@07CF5
	call	PUT_INLINE	;@07CF9
	db	'"  Address         Publics by Value'	;@07CFC
	mov	bp, 7A82h	;@07D1F
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@07D22
	je	@@1	;@07D27
	mov	bp, 7ABAh	;@07D29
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
	push	word ptr es:[si+0Ch]	;@07D63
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
	mov	dx, word ptr es:[bx+6]	;@07DE6
	mov	cl, 4	;@07DEA
	shr	dx, cl	;@07DEC
	mov	bx, word ptr es:[bx]	;@07DEE
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07DF1
	add	dx, word ptr es:[bx+8]	;@07DF5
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

; SEGTABLE_ENTRY: the segment table entry of the segment DI: its frame, offset, flags (1 code,
; 2 a code segment big enough for stubs, 4 the stack) and size.
SEGTABLE_ENTRY:	push	si	;@07E32
	push	di	;@07E33
	mov	ax, word ptr es:[di+8]	;@07E34
	mov	word ptr ds:[SEGTABLE_ENT_FRAME], ax	;@07E38
	mov	ax, word ptr es:[di+0Bh]	;@07E3B
	mov	word ptr ds:[SEGTABLE_ENT_MIN_OFFSET], ax	;@07E3F
	mov	si, 0Fh	;@07E42
	and	si, ax	;@07E45
	add	si, word ptr es:[di+0Dh]	;@07E47
	mov	word ptr ds:[SEGTABLE_ENT_MAX_OFFSET], si	;@07E4B
	sub	dx, dx	;@07E4F
	mov	cl, byte ptr es:[di+1]	;@07E51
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
	mov	ax, word ptr es:[di+6]	;@07E76
	call	PUT_SEGTABLE_ENTRY	;@07E7A
	pop	di	;@07E7D
	pop	si	;@07E7E
	ret	;@07E7F

; WRITE_PROGRAM_NAME: the output file's name, without its path, for the overlay manager to open.
WRITE_PROGRAM_NAME:	mov	bx, word ptr ds:[EXENAME_NAME]	;@07E80
	push	bx	;@07E84
	and	bx, 3	;@07E85
	shl	bx, 1	;@07E88
	shl	bx, 1	;@07E8A
	shl	bx, 1	;@07E8C
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@07E8E
	pop	bx	;@07E92
	mov	cx, word ptr es:[bx+4]	;@07E93
	mov	si, word ptr ds:[EXEINFO_SEGMENT]	;@07E97
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07E9B
	mov	si, word ptr es:[si]	;@07E9F
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07EA2
	mov	dx, word ptr es:[si+8]	;@07EA6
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
	mov	cx, word ptr es:[bx+4]	;@07EFD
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
	mov	ax, word ptr es:[bx+6]	;@07F28
	mov	bx, word ptr es:[bx]	;@07F2C
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07F2F
	mov	dx, word ptr es:[bx+8]	;@07F33
	mov	cl, 4	;@07F37
	shr	ax, cl	;@07F39
	add	dx, ax	;@07F3B
	mov	word ptr ds:[SEGTABLE_PARAGRAPH], dx	;@07F3D
	sub	si, si	;@07F41
	jmp	short @@3	;@07F43
@@2:	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07F45
	cmp	byte ptr es:[si+1], 3	;@07F49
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

; OVERLAY_STUB_HEADER: the 32-byte header of an overlay's stub segment (674h on): the overlay's
; place in the file, its size, its relocations, and how many 5-byte stub entries follow.
OVERLAY_STUB_HEADER:	push	ax	;@07F84
	push	bx	;@07F85
	push	cx	;@07F86
	push	dx	;@07F87
	push	di	;@07F88
	push	si	;@07F89
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07F8A
	mov	si, word ptr es:[di+4]	;@07F8E
	mov	si, word ptr es:[si]	;@07F92
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07F95
	mov	ax, word ptr es:[bx+8]	;@07F99
	mov	cl, byte ptr es:[bx+0Ah]	;@07F9D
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
	mov	ax, word ptr es:[bx+0Dh]	;@07FBA
	mov	word ptr ds:[STUB_CODE_SIZE], ax	;@07FBE
	mov	ax, word ptr es:[bx+11h]	;@07FC1
	shl	ax, 1	;@07FC5
	mov	word ptr ds:[STUB_FIXUP_BYTES], ax	;@07FC7
	mov	ax, word ptr es:[si+0Dh]	;@07FCA
	sub	ax, 20h	;@07FCE
	mov	cx, 5	;@07FD1
	sub	dx, dx	;@07FD4
	div	cx	;@07FD6
	mov	word ptr ds:[STUB_ENTRY_COUNT], ax	;@07FD8
	mov	dx, word ptr es:[si+8]	;@07FDB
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
	mov	si, word ptr es:[di+4]	;@0800C
	mov	di, word ptr es:[si]	;@08010
	mov	si, word ptr es:[si+4]	;@08013
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@08017
	mov	dx, word ptr es:[di+8]	;@0801B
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
	push	word ptr es:[si+0Ah]	;@08037
	mov	ax, word ptr es:[si+4]	;@0803B
	mov	word ptr ds:[STUB_ENTRY_OFFSET], ax	;@0803F
	mov	cx, word ptr es:[si+8]	;@08042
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

; OVERLAY_DATA_SIZE: the size of the overlay data in DX:AX, 16 times the paragraphs of the last
; overlay segment record (404h), or 0 with no overlays.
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
	mul	word ptr es:[bx+8]	;@08070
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

; WRITE_FBOV_HEADER: build the overlay block's header at 662h: 'FBOV', the overlay data's size,
; and the place of the segment table.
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
	mov	cx, word ptr es:[bx+6]	;@080CA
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

; WRITE_OVERLAY_STUBS: the stub segments of all the overlays, then the FBOV header.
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
	mov	ax, word ptr es:[bx+8]	;@0811E
	mov	word ptr ds:[OVERLAY_STUB_FRAME], ax	;@08122
@@2:	mov	di, word ptr es:[bx+4]	;@08125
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
PREDEFINE_NAMES:	mov	di, 11Eh	;@08165
	mov	cx, 1Ch	;@08168
	mov	ax, 197h	;@0816B
	mov	es, ax	;@0816E
@@1:	mov	si, word ptr es:[di]	;@08170
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@08173
	push	cx	;@08177
	push	di	;@08178
	mov	ah, byte ptr es:[di+4]	;@08179
	call	HASH_NAME	;@0817D
	pop	di	;@08180
	pop	cx	;@08181
	mov	ax, 197h	;@08182
	mov	es, ax	;@08185
	mov	si, word ptr es:[di+2]	;@08187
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
	mov	word ptr es:[bx+3], 4F3Ah	;@081A8
	mov	word ptr es:[bx+5], 5956h	;@081AE
	ret	;@081B4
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
	test	byte ptr es:[bx+0Eh], 10h	;@081E6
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
	test	byte ptr es:[bx+0Eh], 10h	;@08219
	je	@@2	;@0821E
	mov	si, word ptr ds:[END_SEGMENT]	;@08220
	cmp	si, -1	;@08224
	je	@@2	;@08227
	call	@@3	;@08229
@@2:	mov	sp, bp	;@0822C
	pop	bp	;@0822E
	ret	;@0822F
@@3:	mov	word ptr es:[bx], si	;@08230
	mov	word ptr es:[bx+4], 0	;@08233
	mov	word ptr es:[bx+6], 0	;@08239
	mov	al, 0EFh	;@0823F
	and	byte ptr es:[bx+0Eh], al	;@08241
	ret	;@08245
LINK:	mov	word ptr ds:[DS_SEGMENT_SLOT], ds	;@08246
	mov	word ptr ds:[LINKER_CODE_SEGMENT], cs	;@0824A
	mov	word ptr ds:[482h], 197h	;@0824E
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
	mov	word ptr ds:[PASS_RECORD_TABLE], 583Ch	;@08341
	mov	byte ptr ds:[LINK_PHASE], 0	;@08347
	call	RESET_PASS	;@0834C
	mov	ax, word ptr ds:[FILE_TABLE]	;@0834F
	mov	word ptr ds:[CURRENT_LIBRARY_ENTRY], ax	;@08352
	mov	si, word ptr ds:[OBJ_FILE_LIST]	;@08355
	call	PROCESS_FILES	;@08359
	mov	byte ptr ds:[LINK_PHASE], 1	;@0835C
	mov	si, word ptr ds:[LIBRARY_LIST]	;@08361
	call	RESET_PASS	;@08365
	call	PROCESS_FILES	;@08368
	mov	word ptr ds:[CURRENT_LIBRARY_ENTRY], 0	;@0836B
	call	RELEASE_BUFFER	;@08371
	mov	byte ptr ds:[NO_EXT_DICTIONARY], 1	;@08374
	mov	byte ptr ds:[LINK_PHASE], 2	;@08379
	call	@@30	;@0837E
	call	FIND_SEGTABLE_NAMES	;@08381
	push	bx	;@08384
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]	;@08385
	les	di, dword ptr [bx+2]	;@08389
	add	di, 18h	;@0838C
	cmp	di, word ptr [bx]	;@0838F
	jbe	@@6	;@08391
	call	POOL_ALLOC_CHAIN	;@08393
	pop	bx	;@08396
	jae	@@7	;@08397
	call	TABLE_OVERFLOW	;@08399
@@6:	xchg	word ptr [bx+2], di	;@0839C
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
	call	PROCESS_DEF_EXPORTS	;@083C1
	call	EXPORT_NON_PUBLIC	;@083C4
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
@@11:	call	SEGMENT_IN_TWO_GROUPS	;@083EC
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@083EF
	mov	cx, word ptr ds:[SORT_LIST_END]	;@083F3
	mov	bp, 646Bh	;@083F7
	call	SORT	;@083FA
	call	CHECK_SEGMENT_SIZE	;@083FD
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@08400
	jne	@@12	;@08405
	call	APPLY_DEF_STACKSIZE	;@08407
@@12:	mov	word ptr ds:[NE_SEGMENT_COUNT], 0	;@0840A
	call	CHECK_GROUPS	;@08410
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
	call	NE_VIRDEF_IMPORT	;@0843B
@@14:	call	CHECK_STACK	;@0843E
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
	call	BUILD_SEGMENT_LIST	;@084A6
@@18:	mov	bp, 7A18h	;@084A9
	mov	cx, word ptr ds:[SORT_LIST_END]	;@084AC
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@084B0
	call	SORT	;@084B4
	jmp	short @@20	;@084B7
@@19:	mov	word ptr ds:[SORT_LIST_END], 0	;@084B9
@@20:	mov	word ptr ds:[LNAMES_TABLE_END], 0	;@084BF
	cmp	byte ptr ds:[LINK_ERROR_FLAGS], 0	;@084C5
	je	@@21	;@084CA
	call	FINISH	;@084CC
@@21:	mov	byte ptr ds:[FAR_CALL_CARRY_BYTES], 0	;@084CF
	call	@@29	;@084D4
	mov	byte ptr ds:[PASS_TWO_FLAG], 1	;@084D7
	call	TRIM_ALL_TABLES	;@084DC
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@084DF
	je	@@22	;@084E4
	call	APPLY_DEF_ATTRIBUTES	;@084E6
	call	ASSIGN_ORDINALS	;@084E9
	call	NE_CHECK_DATA	;@084EC
@@22:	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@084EF
	je	@@23	;@084F4
	call	SUM_DEBUG_COUNTS	;@084F6
	call	RESET_SEGMENT_MARKS	;@084F9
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
@@24:	mov	word ptr ds:[PASS_RECORD_TABLE], 593Ch	;@08522
	mov	word ptr ds:[CURRENT_MODULE], 0	;@08528
	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@0852E
	mov	byte ptr ds:[MODULE_NESTING], 0	;@08533
	call	RESET_PASS	;@08538
	mov	al, byte ptr ds:[FULL_DEBUG_OPTION]	;@0853B
	mov	byte ptr ds:[KEEP_DEBUG_RECORDS], al	;@0853E
	mov	byte ptr ds:[LINK_PHASE], 3	;@08541
	mov	ax, word ptr ds:[FILE_TABLE]	;@08546
	mov	word ptr ds:[CURRENT_LIBRARY_ENTRY], ax	;@08549
	mov	si, word ptr ds:[OBJ_FILE_LIST]	;@0854C
	call	PROCESS_FILES	;@08550
	mov	byte ptr ds:[LINK_PHASE], 4	;@08553
	call	RESET_PASS	;@08558
	mov	si, word ptr ds:[LIBRARY_LIST]	;@0855B
	call	PROCESS_FILES	;@0855F
	call	WRITE_OVERLAY_TABLES	;@08562
	call	WRITE_OVERLAY_WORD	;@08565
	call	WRITE_OVERLAY_STUBS	;@08568
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@0856B
	je	@@25	;@08570
	call	WRITE_DEBUG_SEGMENTS	;@08572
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
@@27:	call	MAP_ENTRY_POINT	;@08598
@@28:	mov	di, word ptr ds:[OUTPUT_POINTER]	;@0859B
	call	PUT_NEWLINE	;@0859F
	call	FLUSH_OUTPUT	;@085A2
	call	OPEN_IMAGE_PAGES	;@085A5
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
	mov	al, byte ptr es:[bx+9]	;@085DA
	mov	cx, word ptr es:[bx]	;@085DE
	push	ax	;@085E1
	call	ALLOC_SEGMENT_ENTRY	;@085E2
	pop	ax	;@085E5
	mov	byte ptr es:[di+9], al	;@085E6
	mov	word ptr es:[di], cx	;@085EA
	mov	word ptr es:[di+6], 10h	;@085ED
	mov	bx, word ptr ds:[TEXT_NAME]	;@085F3
	mov	word ptr es:[di], bx	;@085F7
	mov	bx, word ptr ds:[CODE_NAME]	;@085FA
	mov	word ptr es:[di+2], bx	;@085FE
	mov	word ptr ds:[DOSSEG_TEXT_SEGMENT], di	;@08602
@@31:	ret	;@08606
	db	9 dup (0)	;@08607

; FINISH: end the output (a last line, FLUSH_OUTPUT), close the files and end TLINK.
FINISH:	mov	di, word ptr ds:[OUTPUT_POINTER]	;@08610
	call	PUT_NEWLINE	;@08614
	call	FLUSH_OUTPUT	;@08617
	call	CLOSE_OUTPUT	;@0861A
	call	TERMINATE	;@0861D
	ret	;@08620

; REFILL_INPUT: move the CX bytes left in the record buffer to its front and read more of the
; file after them.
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

; SWAP_IMAGE_PAGE: read or write (AH) the 8 KB page BX of the image in the swap file ([22h]):
; a COM file's image is kept in pages (their segments at 832h) that the heap may discard.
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

; OPEN_IMAGE_PAGES: when the image is paged (482h), allocate and clear its pages, writing each
; to the swap file.
OPEN_IMAGE_PAGES:	cmp	word ptr ds:[IMAGE_LAST_PAGE], -1	;@086EC
	jne	@@1	;@086F1
	ret	;@086F3
@@1:	push	ds	;@086F4
	mov	ax, 834h	;@086F5
	push	ax	;@086F8
	call	far ptr PM_0FC0F	;@086F9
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
	call	far ptr PM_0FC0F	;@08714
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
	call	far ptr PM_0EA60	;@0873E
	pop	bx	;@08743
	and	ax, ax	;@08744
	jne	@@6	;@08746
	push	bx	;@08748
	push	ds	;@08749
	add	bx, 834h	;@0874A
	push	bx	;@0874E
	call	far ptr PM_0FC0F	;@0874F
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
	call	far ptr PM_0E42C	;@0876B
	pop	bx	;@08770
@@6:	add	bx, 2	;@08771
	cmp	bx, word ptr ds:[IMAGE_LAST_PAGE]	;@08774
	jbe	@@3	;@08778
	push	ds	;@0877A
	mov	ax, 834h	;@0877B
	push	ax	;@0877E
	call	far ptr PM_0E42C	;@0877F
	ret	;@08784
@@7:	jmp	OUT_OF_MEMORY	;@08785

; IMAGE_PAGE_CALLBACK, IMAGE_PAGE_CALLBACK_PTR: the heap's call back for an image page: request
; 1 writes it to the swap file before it is discarded, request 2 reads it back.
IMAGE_PAGE_CALLBACK:	push	bp	;@08788
	mov	bp, sp	;@08789
	push	ds	;@0878B
	push	si	;@0878C
	push	di	;@0878D
	mov	ds, word ptr cs:DATA_SEGMENT	;@0878E
	mov	ax, word ptr [bp+0Ch]	;@08793
	dec	ax	;@08796
	je	@@1	;@08797
	dec	ax	;@08799
	jne	@@3	;@0879A
	mov	ah, 3Fh	;@0879C
	jmp	short @@2	;@0879E
@@1:	mov	ah, 40h	;@087A0
@@2:	mov	bx, word ptr [bp+8]	;@087A2
	sub	bx, 834h	;@087A5
	call	SWAP_IMAGE_PAGE	;@087A9
@@3:	xor	ax, ax	;@087AC
	pop	di	;@087AE
	pop	si	;@087AF
	pop	ds	;@087B0
	pop	bp	;@087B1
	retf	8	;@087B2
IMAGE_PAGE_CALLBACK_PTR	db	88h, 87h, 1Fh, 0	;@087B5

; SET_PAGE_INFO: register the image page BX with the heap (its call back and its mode bits).
SET_PAGE_INFO:	push	bx	;@087B9
	push	ds	;@087BA
	add	bx, 834h	;@087BB
	push	bx	;@087BF
	push	word ptr cs:IMAGE_PAGE_CALLBACK_PTR+2	;@087C0
	push	word ptr cs:IMAGE_PAGE_CALLBACK_PTR	;@087C5
	call	far ptr PM_0E565	;@087CA
	pop	bx	;@087CF
	push	bx	;@087D0
	push	ds	;@087D1
	add	bx, 834h	;@087D2
	push	bx	;@087D6
	call	far ptr PM_0FC47	;@087D7
	pop	bx	;@087DC
	ret	;@087DD

; ADDRESS_TO_COM_OFFSET: a segment (DX) and offset (CX) made linear, then as COM_OFFSET.
ADDRESS_TO_COM_OFFSET:	push	ax	;@087DE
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
	jmp	short COM_OFFSET	;@087F1

; COM_DATA_BELOW_ENTRY: a COM file may have no data below 100h.
COM_DATA_BELOW_ENTRY:	xor	ax, ax	;@087F3
	push	ax	;@087F5
	mov	ax, M_COM_DATA_BELOW_IP	;@087F6
	push	ax	;@087F9
	call	FATAL	;@087FA

; COM_OFFSET_KEEP: COM_OFFSET, keeping AX, CX and DX (it pops them before returning).
COM_OFFSET_KEEP:	push	ax	;@087FD
	push	cx	;@087FE
	push	dx	;@087FF

; COM_OFFSET: the linear address DX:AX as an offset in a COM file: less the entry offset (C33h);
; below it is "Cannot generate COM file: data below initial CS:IP".
COM_OFFSET:	sub	ax, word ptr ds:[COM_ENTRY_OFFSET]	;@08800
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
	call	far ptr PM_0FC0F	;@08837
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
	call	far ptr PM_0E348	;@0886A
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

; IMAGE_PUT, IMAGE_PUT_BUFFER: copy AX bytes to the output image at the address DX:CX, from
; DI:BX (IMAGE_PUT) or from the buffer at 47Eh (IMAGE_PUT_BUFFER), through the image's 8 KB
; pages.
IMAGE_PUT:	mov	word ptr ds:[IMAGE_SOURCE_PTR+2], di	;@08885
	mov	word ptr ds:[IMAGE_SOURCE_PTR], bx	;@08889
	jmp	short IMAGE_PUT_COMMON	;@0888D
IMAGE_PUT_BUFFER:	mov	word ptr ds:[IMAGE_SOURCE_PTR+2], ds	;@0888F
	mov	word ptr ds:[IMAGE_SOURCE_PTR], 47Eh	;@08893
IMAGE_PUT_COMMON:	push	ax	;@08899
	push	bx	;@0889A
	push	cx	;@0889B
@@1:	call	ADDRESS_TO_COM_OFFSET	;@0889C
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

; IMAGE_WRITE_FAR: CX bytes from a far buffer into the output image (2000h-byte pages).
IMAGE_WRITE_FAR:	push	ax	;@08905
	push	bx	;@08906
	push	cx	;@08907
	push	dx	;@08908
	mov	word ptr ds:[IMAGE_SOURCE_PTR+2], ds	;@08909
	mov	word ptr ds:[IMAGE_SOURCE_PTR], bx	;@0890D
@@1:	call	COM_OFFSET_KEEP	;@08911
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

; IMAGE_WRITE: CX bytes from DS:SI into the output image (2000h-byte pages).
IMAGE_WRITE:	push	bx	;@0895D
	push	cx	;@0895E
@@1:	call	COM_OFFSET_KEEP	;@0895F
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
	mov	word ptr es:[5250h], es	;@089AB
	mov	si, 927Ah	;@089B0
	mov	ax, 0FFFFh	;@089B3
	cmp	byte ptr es:[si], 0	;@089B6
	je	@@1	;@089BA
	mov	ds, word ptr cs:DATA_SEGMENT	;@089BC
	mov	ah, 80h	;@089C1
	call	HASH_NAME	;@089C3
	mov	ax, bx	;@089C6
	mov	es, word ptr cs:DATA_SEGMENT	;@089C8
	lds	bx, dword ptr es:[134h]	;@089CD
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
	mov	byte ptr es:[927Ah], cl	;@089F2
	pop	bx	;@089F7
	pop	di	;@089F8
	ret	;@089F9

; RESET_PASS: clear the per-pass counters before PROCESS_FILES.
RESET_PASS:	push	ds	;@089FA
	mov	ds, word ptr cs:DATA_SEGMENT	;@089FB
	mov	word ptr ds:[OVERLAY_OPTION_ON], 0	;@08A00
	mov	word ptr ds:[NAME_WORD_TABLE_END], 0	;@08A06
	pop	ds	;@08A0C
	ret	;@08A0D

; ADD_UNIQUE_WORD: add AX to the word table at 82Eh unless it is there.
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

; NE_IGNORE_OVERLAYS: overlays mean nothing in a Windows or OS/2 executable.
NE_IGNORE_OVERLAYS:	push	bx	;@08A4F
	push	ds	;@08A50
	push	es	;@08A51
	mov	es, word ptr cs:DATA_SEGMENT	;@08A52
	lds	bx, dword ptr es:[134h]	;@08A57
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
	call	FINISH	;@08A79
@@2:	cmp	byte ptr es:[19h], 1	;@08A7C
	jne	@@4	;@08A82
	cmp	byte ptr es:[5277h], 1	;@08A84
	je	@@3	;@08A8A
	mov	byte ptr es:[5277h], 1	;@08A8C
	push	si	;@08A92
	xor	ax, ax	;@08A93
	push	ax	;@08A95
	mov	ax, M_OVERLAYS_IGNORED	;@08A96
	push	ax	;@08A99
	call	WARNING	;@08A9A
	mov	es, word ptr cs:DATA_SEGMENT	;@08A9D
	lds	bx, dword ptr es:[134h]	;@08AA2
	mov	ds, word ptr [bx]	;@08AA7
	pop	si	;@08AA9
@@3:	jmp	short @@10	;@08AAA
@@4:	xor	ah, ah	;@08AAC
	mov	word ptr es:[41Ah], ax	;@08AAE
	mov	byte ptr es:[488h], 1	;@08AB2
	cmp	word ptr es:[830h], -1	;@08AB8
	jne	@@5	;@08ABE
	push	es	;@08AC0
	pop	ds	;@08AC1
	push	si	;@08AC2
	mov	di, 82Ch	;@08AC3
	call	NEW_POOL	;@08AC6
	pop	si	;@08AC9
	mov	es, word ptr cs:DATA_SEGMENT	;@08ACA
	lds	bx, dword ptr es:[134h]	;@08ACF
	mov	ds, word ptr [bx]	;@08AD4
@@5:	call	NOTE_NAME	;@08AD6
	jmp	short @@10	;@08AD9
@@6:	call	RESET_PASS	;@08ADB
	jmp	short @@10	;@08ADE
@@7:	mov	al, 0	;@08AE0
	cmp	byte ptr es:[12Bh], 1	;@08AE2
	je	@@10	;@08AE8
	mov	al, 1	;@08AEA
	jmp	short @@9	;@08AEC
@@8:	xor	ax, ax	;@08AEE
@@9:	mov	byte ptr es:[17h], al	;@08AF0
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
	call	NE_IGNORE_OVERLAYS	;@08B54
	jb	@@1	;@08B57
	push	si	;@08B59
	push	ds	;@08B5A
	mov	bx, 92BBh	;@08B5B
	push	bx	;@08B5E
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@08B5F
	push	word ptr es:[bx]	;@08B63
	push	si	;@08B66
	call	far ptr PM_0CCDA	;@08B67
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
	call	far ptr PM_0CC49	;@08B95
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
	lea	ax, [bp-80h]	;@08BBC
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
	lea	si, [bp-80h]	;@08BD1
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
	mov	word ptr [si+6], 0	;@08C27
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
	mov	al, byte ptr [si+8]	;@08C68
	mov	byte ptr ds:[FILE_NO_DEBUG], al	;@08C6B
	mov	ax, word ptr [si+6]	;@08C6E
	mov	word ptr ds:[LIBRARY_PAGE_SIZE], ax	;@08C71
	or	al, ah	;@08C74
	mov	byte ptr ds:[INPUT_IS_LIBRARY], al	;@08C76
	mov	ax, word ptr [si+2]	;@08C79
	mov	word ptr ds:[LIBRARY_DICT_POS], ax	;@08C7C
	mov	ax, word ptr [si+4]	;@08C7F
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

; SEEK_NEXT_LINKED_MODULE: (pass 2, in a library) skip to the next module that was linked (its
; use count, +0Ah, 2 or more): from the record buffer if its page (+0Ch) is there, else seek
; to it and refill.
SEEK_NEXT_LINKED_MODULE:	mov	dx, word ptr es:[di+0Ch]	;@08D0E
	push	si	;@08D12
	mov	si, 734h	;@08D13
	push	si	;@08D16
	mov	si, word ptr [si+2]	;@08D17
	sub	si, 18h	;@08D1A
@@1:	mov	bl, byte ptr es:[di+10h]	;@08D1D
	mov	bh, 0	;@08D21
	add	di, word ptr cs:[bx+5750h]	;@08D23
	cmp	di, si	;@08D28
	jae	@@4	;@08D2A
@@2:	cmp	dx, word ptr es:[di+0Ch]	;@08D2C
	jae	@@5	;@08D30
	cmp	word ptr es:[di+0Ah], 2	;@08D32
	jb	@@1	;@08D37
	add	sp, 2	;@08D39
	pop	si	;@08D3C
	mov	word ptr ds:[CURRENT_MODULE], di	;@08D3D
	mov	ax, word ptr es:[di+0Ch]	;@08D41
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

; UNUSED_PUT_NAME: PUT_PLAIN_NAME of the name record SI (nothing calls this).
UNUSED_PUT_NAME:	push	si	;@08DF9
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

; HASH_NAME: copy the counted name at [3450h]:SI to 547Ah (upper-cased unless case
; matters, [120h]) and hash it.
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
	lea	bx, [bp-2]	;@08EB0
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
	les	di, dword ptr [bx+2]	;@08EDA
	add	di, ax	;@08EDD
	cmp	di, word ptr [bx]	;@08EDF
	ja	@@15	;@08EE1
	xchg	word ptr [bx+2], di	;@08EE3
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

; FIND_NAME: look a name up in the hash table; carry set when it is not there.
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
	test	byte ptr es:[bx+0Eh], 1	;@08F44
	jne	@@3	;@08F49
	push	bx	;@08F4B
	mov	bx, word ptr es:[bx]	;@08F4C
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@08F4F
	cmp	byte ptr es:[bx+9], 0FFh	;@08F53
	pop	bx	;@08F58
	je	@@1	;@08F59
@@3:	clc	;@08F5B
	ret	;@08F5C

; SORT: sort CX entries (a heap sort), for the map's lists.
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

; PUT_DECIMAL_PADDED: AX in decimal, padded to CX columns (recursive, a digit per call).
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

; PUT_LINEAR_ADDRESS: the frame BX and offset AX as one five-digit hex address, then "H ".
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

; PUT_NAME_PADDED: a name, then spaces up to CX columns.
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

; DELETE_OUTPUT: after errors, delete the output file TLINK began (its name at 138h), if it
; made one.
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
	mov	bx, word ptr es:[bx+0Ah]	;@090CE
	mov	es, word ptr ds:[COMMUNAL_LIST_SEG]	;@090D2
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@090D6
	jmp	short @@2	;@090D9
@@1:	cmp	ax, word ptr es:[bx+2]	;@090DB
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

; FRAME_OF_SEGMENT: AX = the frame of the segment record at ES:SI: its own, or (for a
; segment in a group or overlay, unless 17h is set) its frame record's.
FRAME_OF_SEGMENT:	push	si	;@090F3
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@090F4
	mov	ax, word ptr es:[si+6]	;@090F8
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@090FC
	jne	@@2	;@09101
	cmp	byte ptr es:[si+1], 3	;@09103
	jl	@@1	;@09108
	mov	si, word ptr es:[si+4]	;@0910A
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0910E
	mov	si, word ptr es:[si+4]	;@09112
	mov	si, word ptr es:[si]	;@09116
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@09119
@@1:	mov	ax, word ptr es:[si+8]	;@0911D
@@2:	pop	si	;@09121
	ret	;@09122

; SYMBOL_IS_LINKED: carry when the symbol DI is defined in a linked module, or (Windows) is an
; import that was used.
SYMBOL_IS_LINKED:	push	di	;@09123
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@09124
	je	@@1	;@09129
	test	byte ptr es:[di+0Eh], 20h	;@0912B
	jne	@@5	;@09130
@@1:	mov	di, word ptr es:[di+2]	;@09132
	cmp	di, -1	;@09136
	je	@@3	;@09139
	push	di	;@0913B
	and	di, 3	;@0913C
	shl	di, 1	;@0913F
	shl	di, 1	;@09141
	shl	di, 1	;@09143
	mov	es, word ptr [di+MODULE_POOL_SEGMENTS]	;@09145
	pop	di	;@09149
	cmp	word ptr es:[di+0Ah], 2	;@0914A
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
@@5:	mov	di, word ptr es:[di+2]	;@09168
	mov	es, word ptr ds:[IMPORT_TABLE_SEG]	;@0916C
	cmp	word ptr es:[di+6], 0	;@09170
	jne	@@2	;@09175
	jmp	@@3	;@09177

; CLOSE_CACHED_FILE: close one of the input files TLINK keeps open, to free a handle.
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

; ALLOC_FILE_TABLE: count the object and library files and give each a 0Eh-byte entry
; in TLINK's tables.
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

; CLASS_KIND, SEGMENT_KIND: what a segment is, from its class (SI) and combine type (AL):
; FFh the stack, 2 the class at 452h, 3 or 4 an overlay class (44Eh, 450h, when overlaying),
; 0 none, else 1. SEGMENT_KIND takes them from the segment record at ES:SI.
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
	mov	bl, byte ptr [si+2]	;@0927D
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
SEGMENT_KIND:	push	si	;@0929C
	mov	al, byte ptr es:[si+9]	;@0929D
	mov	si, word ptr es:[si+2]	;@092A1
	call	CLASS_KIND	;@092A5
	pop	si	;@092A8
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@092A9
	ret	;@092AD

; PSTRING_TO_ASCIZ: copy a counted string ([bp+4]) to [bp+8] as an ASCIZ string.
PSTRING_TO_ASCIZ:	push	bp	;@092AE
	mov	bp, sp	;@092AF
	push	ds	;@092B1
	push	es	;@092B2
	push	si	;@092B3
	push	di	;@092B4
	push	ax	;@092B5
	push	cx	;@092B6
	les	di, dword ptr [bp+8]	;@092B7
	lds	si, dword ptr [bp+4]	;@092BA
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

; TERMINATE: delete the output file if it is unfinished, then end TLINK.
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
	lds	dx, dword ptr [bp+4]	;@0930B
	mov	ah, 41h	;@0930E
	int	21h	;@09310
	pop	dx	;@09312
	pop	ds	;@09313
	pop	bp	;@09314
	ret	4	;@09315
@@3:	push	bp	;@09318
	mov	bp, sp	;@09319
	call	SHUTDOWN	;@0931B
	mov	ax, word ptr [bp+4]	;@0931E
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

; SET_OUTPUT_EXTENSION: give the output name the extension of its kind (.com with /t).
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

; FIND_ENV_STRING: find [bp+8] (length [bp+0Ch]) among the strings at [bp+4].
FIND_ENV_STRING:	push	bp	;@09360
	mov	bp, sp	;@09361
	push	ds	;@09363
	les	di, dword ptr [bp+4]	;@09364
@@1:	cmp	byte ptr es:[di], 0	;@09367
	je	@@2	;@0936B
	lds	si, dword ptr [bp+8]	;@0936D
	mov	cx, word ptr [bp+0Ch]	;@09370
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
	mov	di, word ptr es:[0]	;@09399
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
	lds	si, dword ptr [bp+0Eh]	;@093C8
	mov	byte ptr [bp-2], 0	;@093CB
@@1:	mov	cx, word ptr [bp+4]	;@093CF
	dec	cx	;@093D2
	les	di, dword ptr [bp+6]	;@093D3
	lodsb	;@093D6
	or	al, al	;@093D7
	jne	@@3	;@093D9
	jmp	short @@7	;@093DB
@@2:	lodsb	;@093DD
	or	al, al	;@093DE
	jne	@@3	;@093E0
	mov	byte ptr [bp-2], 1	;@093E2
	jmp	short @@4	;@093E6
@@3:	cmp	al, 3Bh	;@093E8
	je	@@4	;@093EA
	stosb	;@093EC
	loop	@@2	;@093ED
	jmp	short @@7	;@093EF
@@4:	mov	word ptr [bp+0Eh], si	;@093F1
	mov	al, 5Ch	;@093F4
	stosb	;@093F6
	lds	si, dword ptr [bp+0Ah]	;@093F7
@@5:	lodsb	;@093FA
	or	al, al	;@093FB
	je	@@6	;@093FD
	stosb	;@093FF
	loop	@@5	;@09400
	jmp	short @@7	;@09402
@@6:	xor	al, al	;@09404
	stosb	;@09406
	push	word ptr [bp+8]	;@09407
	push	word ptr [bp+6]	;@0940A
	call	SEARCH_FILE	;@0940D
	jae	@@8	;@09410
	lds	si, dword ptr [bp+0Eh]	;@09412
	jmp	@@1	;@09415
@@7:	stc	;@09417
@@8:	mov	dx, word ptr [bp+8]	;@09418
	mov	ax, word ptr [bp+6]	;@0941B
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
	mov	word ptr [bp-2], es	;@09431
	mov	word ptr [bp-4], bx	;@09434
	mov	ah, 1Ah	;@09437
	push	ss	;@09439
	pop	ds	;@0943A
	lea	dx, [bp-2Fh]	;@0943B
	int	21h	;@0943E
	mov	ah, 4Eh	;@09440
	xor	cx, cx	;@09442
	lds	dx, dword ptr [bp+4]	;@09444
	int	21h	;@09447
	pushf	;@09449
	mov	ds, word ptr [bp-2]	;@0944A
	mov	dx, word ptr [bp-4]	;@0944D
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
	db	'0123456789ABCDEF'	;@0951D

; PUT_HEX_DIGIT: the low hex digit of AL to the output buffer.
PUT_HEX_DIGIT:	push	bx	;@0952D
	mov	bx, 951Dh	;@0952E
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
	mov	bx, 951Dh	;@09546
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

; PUT_PSTRING: the counted string at DS:SI to the output buffer; its length
; is kept in [7643h] (for column alignment).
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
	call	far ptr PM_0C787	;@0963C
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
	cmp	byte ptr es:[si+3], 40h	;@0965E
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

; COPY_NAME: the name of handle SI to ES:DI as an ASCIZ string.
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

; PUT_FAR_STRING: an ASCIZ far string ([bp+4]) to the output buffer.
PUT_FAR_STRING:	push	bp	;@09763
	mov	bp, sp	;@09764
	push	ds	;@09766
	push	es	;@09767
	push	si	;@09768
	push	di	;@09769
	lds	si, dword ptr [bp+4]	;@0976A
	mov	es, word ptr cs:DATA_SEGMENT	;@0976D
	mov	di, word ptr ds:[0B441h]	;@09772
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
	mov	word ptr [bp-2], ax	;@0981A
	mov	ah, 0	;@0981D
	call	HASH_NAME_DS	;@0981F
	mov	word ptr [bp-4], bx	;@09822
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
@@9:	mov	word ptr [bp-6], bx	;@09844
	mov	bx, 0	;@09847
	mov	ax, word ptr [bp-2]	;@0984A
	test	al, 80h	;@0984D
	je	@@10	;@0984F
	mov	bx, word ptr [si]	;@09851
@@10:	mov	word ptr [bp-8], bx	;@09853
	mov	bx, word ptr [bp-6]	;@09856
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
	mov	word ptr es:[di+4], bx	;@09873
	mov	bx, word ptr [bp-4]	;@09877
	mov	word ptr es:[di+2], bx	;@0987A
	mov	bx, word ptr [bp-8]	;@0987E
	mov	word ptr es:[di+6], bx	;@09881
	mov	ax, word ptr [bp-2]	;@09885
	or	al, 80h	;@09888
	mov	byte ptr es:[di+8], al	;@0988A
	inc	word ptr ds:[EXPORT_COUNT]	;@0988E
	inc	word ptr ds:[UNNUMBERED_EXPORT_COUNT]	;@09892
@@11:	mov	sp, bp	;@09896
	pop	bp	;@09898
	ret	;@09899
	db	60h, 4, 62h, 4, 64h, 4, 66h, 4, 68h, 4, 6Ah, 4	;@0989A

; OVERLAY_MANAGER_FIXUP: a fixup whose target (24Ah) is one of the overlay manager's six names
; (their entries at 460h-46Ah) is recorded as an overlay entry.
OVERLAY_MANAGER_FIXUP:	push	bx	;@098A6
	push	cx	;@098A7
	push	si	;@098A8
	push	di	;@098A9
	mov	si, 989Ah	;@098AA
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

; NE_BAD_ENTRY: an entry the application may not be able to call.
NE_BAD_ENTRY:	push	si	;@098EC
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
	mov	bx, word ptr es:[si+2]	;@0990E
	mov	cx, word ptr es:[si+4]	;@09912
	and	cx, 7FFFh	;@09916
	or	cx, cx	;@0991A
	jne	@@2	;@0991C
	mov	byte ptr ds:[OVL_ENTRY_FLAGS], 2	;@0991E
	mov	cx, word ptr es:[si+6]	;@09923
@@2:	jmp	short @@9	;@09927
@@3:	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@09929
	cmp	byte ptr ds:[PROTMODE_FLAG], 1	;@0992D
	je	@@5	;@09932
	test	byte ptr es:[bx+13h], 1	;@09934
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
@@5:	mov	bx, word ptr es:[bx+6]	;@09964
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
	mov	bx, word ptr es:[bx+6]	;@099B9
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
; its count (+4) goes up by CX + 1 when added.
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
	mov	word ptr es:[di+4], cx	;@099FF
	inc	word ptr es:[di+4]	;@09A03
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

; BUILD_MODULE_REFS: (Windows output) the module-reference table (7C2h) and imported names
; (7CAh): each imported module's name once; AX = how many.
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
	cmp	word ptr es:[si+6], -1	;@09A49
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
@@4:	mov	ax, word ptr es:[si+2]	;@09A62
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
	mov	word ptr es:[bx+2], dx	;@09A8F
	mov	es, word ptr ds:[IMPORT_TABLE_SEG]	;@09A93
	mov	word ptr es:[si+2], dx	;@09A97
	mov	word ptr es:[si+0Ah], bx	;@09A9B
	add	cx, ax	;@09A9F
	jmp	short @@7	;@09AA1
@@6:	mov	es, word ptr ds:[IMPORT_NAMES_SEG]	;@09AA3
	mov	ax, word ptr es:[bx+2]	;@09AA7
	mov	es, word ptr ds:[IMPORT_TABLE_SEG]	;@09AAB
	mov	word ptr es:[si+2], ax	;@09AAF
	mov	word ptr es:[si+0Ah], bx	;@09AB3
@@7:	mov	ax, word ptr es:[si+4]	;@09AB7
	or	ax, ax	;@09ABB
	jne	@@2	;@09ABD
	mov	ax, word ptr es:[si]	;@09ABF
	call	FIND_OR_ADD_NAME_COUNT	;@09AC2
	add	cx, ax	;@09AC5
	mov	es, word ptr ds:[IMPORT_NAMES_SEG]	;@09AC7
	mov	ax, word ptr es:[bx+4]	;@09ACB
	mov	es, word ptr ds:[IMPORT_TABLE_SEG]	;@09ACF
	mov	word ptr es:[si+6], ax	;@09AD3
	jmp	@@2	;@09AD7
	db	'PATH='	;@09ADA

; READ_STUB: the DOS stub program of a new executable (STUB in the .DEF file).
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
	mov	si, 0A161h	;@09B24
	mov	cx, 1Ah	;@09B27
	xor	di, di	;@09B2A
	rep movsb	;@09B2C
	mov	di, 3Eh	;@09B2E
	add	di, 0Fh	;@09B31
	and	di, -10h	;@09B34
	mov	ds, word ptr cs:DATA_SEGMENT	;@09B37
	mov	si, 0A17Bh	;@09B3C
	mov	cx, 44h	;@09B3F
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2	;@09B42
	je	@@3	;@09B47
	mov	si, 0A1BFh	;@09B49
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
	mov	ax, 9ADAh	;@09BA1
	push	ax	;@09BA4
	mov	ax, 1A7h	;@09BA5
	mov	es, ax	;@09BA8
	mov	ax, word ptr es:[0]	;@09BAA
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
	lea	ax, [bp-88h]	;@09BBD
	push	ax	;@09BC1
	mov	ax, 80h	;@09BC2
	push	ax	;@09BC5
	call	TRY_PATHS	;@09BC6
	jb	@@12	;@09BC9
@@9:	mov	word ptr [bp-6], dx	;@09BCB
	mov	word ptr [bp-8], ax	;@09BCE
	mov	ax, 3D00h	;@09BD1
	mov	ds, word ptr [bp-6]	;@09BD4
	mov	dx, word ptr [bp-8]	;@09BD7
	call	OPEN_FILE	;@09BDA
	mov	ds, word ptr cs:DATA_SEGMENT	;@09BDD
	mov	word ptr [bp-2], ax	;@09BE2
	mov	bx, ax	;@09BE5
	xor	cx, cx	;@09BE7
	mov	dx, cx	;@09BE9
	mov	ax, 4202h	;@09BEB
	call	DOS_CALL	;@09BEE
	cmp	dx, 0	;@09BF1
	jne	@@13	;@09BF4
	mov	word ptr [bp-4], ax	;@09BF6
	mov	di, ax	;@09BF9
	push	di	;@09BFB
	mov	di, 7FCh	;@09BFC
	call	POOL_ALLOC	;@09BFF
	jae	@@10	;@09C02
	call	TABLE_OVERFLOW	;@09C04
@@10:	mov	bx, word ptr [bp-2]	;@09C07
	xor	cx, cx	;@09C0A
	mov	dx, cx	;@09C0C
	mov	ax, 4200h	;@09C0E
	call	DOS_CALL	;@09C11
	mov	bx, word ptr [bp-2]	;@09C14
	push	ds	;@09C17
	mov	ds, word ptr ds:[STUB_BUFFER_SEG]	;@09C18
	xor	dx, dx	;@09C1C
	mov	cx, word ptr [bp-4]	;@09C1E
	mov	ax, 3F00h	;@09C21
	call	DOS_CALL	;@09C24
	pop	ds	;@09C27
	call	@@14	;@09C28
	mov	ax, word ptr [bp-4]	;@09C2B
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
@@14:	mov	bx, word ptr [bp-2]	;@09C5E
	call	CLOSE_FILE	;@09C61
	ret	;@09C64

; STUB_HEADER_ROOM: (Windows output) make the stub's MZ header room for the new header's
; offset: its relocations move to 40h, and AX goes to 3Ch.
STUB_HEADER_ROOM:	push	ds	;@09C65
	push	word ptr ds:[NE_HEADER_OFFSET]	;@09C66
	push	word ptr ds:[STUB_FILE_NAME]	;@09C6A
	mov	ds, word ptr ds:[STUB_BUFFER_SEG]	;@09C6E
	cmp	word ptr ds:[6], 0	;@09C72
	je	@@1	;@09C77
	cmp	word ptr ds:[18h], 40h	;@09C79
	je	@@1	;@09C7E
	mov	cx, word ptr ds:[6]	;@09C80
	shl	cx, 1	;@09C84
	push	cx	;@09C86
	shl	cx, 1	;@09C87
	push	ds	;@09C89
	pop	es	;@09C8A
	mov	si, word ptr ds:[18h]	;@09C8B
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
	mov	word ptr ds:[3Ch], ax	;@09CA3
	mov	word ptr ds:[3Eh], 0	;@09CA6
	mov	word ptr ds:[18h], 40h	;@09CAC
	or	bx, bx	;@09CB2
	je	@@2	;@09CB4
	mov	word ptr ds:[0Ah], 0	;@09CB6
@@2:	pop	ds	;@09CBC
	mov	cx, word ptr ds:[STUB_IMAGE_SIZE]	;@09CBD
	sub	ax, ax	;@09CC1
	cwd	;@09CC3
	xor	si, si	;@09CC4
	mov	bx, 800h	;@09CC6
	call	IMAGE_WRITE_FAR	;@09CC9
	ret	;@09CCC

; NE_CHECK_DATA: the automatic data segment (DGROUP) and the 254-segment limit.
NE_CHECK_DATA:	mov	word ptr ds:[NE_HEADER], 454Eh	;@09CCD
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
	mov	ax, word ptr es:[bx+6]	;@09D34
	push	ax	;@09D38
	mov	ax, word ptr es:[bx+0Dh]	;@09D39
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
	mov	cx, word ptr es:[bx+6]	;@09DBA
@@11:	push	ax	;@09DBE
	mov	ax, word ptr es:[bx+0Dh]	;@09DBF
	or	ax, word ptr es:[bx+0Fh]	;@09DC3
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

; WARN_NO_START: "No program starting address defined".
WARN_NO_START:	mov	ax, word ptr ds:[START_IP]	;@09E47
	or	ax, word ptr ds:[START_CS]	;@09E4A
	jne	@@1	;@09E4E
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@09E50
	je	@@1	;@09E55
	xor	ax, ax	;@09E57
	push	ax	;@09E59
	mov	ax, M_NO_START_ADDRESS	;@09E5A
	push	ax	;@09E5D
	call	WARNING	;@09E5E
@@1:	call	STUB_HEADER_ROOM	;@09E61
	mov	ax, word ptr ds:[HEADER_PARAGRAPHS]	;@09E64
	call	ENTRY_POINT_ADDRESS	;@09E67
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

; NE_ALIGNMENT: the segment alignment shift of a new executable.
NE_ALIGNMENT:	push	bp	;@09E86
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
	mov	word ptr [bp-8], dx	;@09E9F
	mov	word ptr [bp-6], ax	;@09EA2
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@09EA5
	mov	ax, word ptr es:[bx+0Dh]	;@09EA9
	mov	word ptr [bp-0Ah], ax	;@09EAD
	mov	di, bx	;@09EB0
	mov	ax, word ptr ds:[HEADER_PARAGRAPHS]	;@09EB2
	xor	dx, dx	;@09EB5
	add	ax, word ptr es:[di+8]	;@09EB7
	adc	dl, byte ptr es:[di+0Ah]	;@09EBB
	mov	cx, 4	;@09EBF
@@1:	shl	ax, 1	;@09EC2
	rcl	dx, 1	;@09EC4
	loop	@@1	;@09EC6
	mov	word ptr [bp-4], dx	;@09EC8
	mov	word ptr [bp-2], ax	;@09ECB
	cmp	dx, word ptr [bp-8]	;@09ECE
	ja	@@7	;@09ED1
	jb	@@2	;@09ED3
	cmp	ax, word ptr [bp-6]	;@09ED5
	jae	@@7	;@09ED8
@@2:	add	ax, word ptr [bp-0Ah]	;@09EDA
	adc	dx, 0	;@09EDD
	cmp	dx, word ptr [bp-8]	;@09EE0
	ja	@@8	;@09EE3
	jb	@@3	;@09EE5
	cmp	ax, word ptr [bp-6]	;@09EE7
	ja	@@8	;@09EEA
@@3:	mov	ax, word ptr [bp-0Ah]	;@09EEC
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax	;@09EEF
	mov	word ptr ds:[NE_SEG_FILE_LENGTH], ax	;@09EF2
	jmp	short @@9	;@09EF5
@@4:	jbe	@@5	;@09EF7
	jmp	@@21	;@09EF9
@@5:	or	ax, ax	;@09EFC
	je	@@6	;@09EFE
	jmp	@@21	;@09F00
@@6:	mov	word ptr ds:[NE_SEG_FILE_LENGTH], 0	;@09F03
	mov	ax, word ptr [bp-0Ah]	;@09F09
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax	;@09F0C
	jmp	short @@9	;@09F0F
@@7:	mov	ax, 0	;@09F11
	mov	word ptr ds:[NE_SEG_FILE_SECTOR], ax	;@09F14
	mov	word ptr ds:[NE_SEG_FILE_LENGTH], ax	;@09F17
	mov	ax, word ptr [bp-0Ah]	;@09F1A
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax	;@09F1D
	jmp	short @@11	;@09F20
@@8:	mov	dx, word ptr [bp-8]	;@09F22
	mov	ax, word ptr [bp-6]	;@09F25
	sub	ax, word ptr [bp-2]	;@09F28
	sbb	dx, word ptr [bp-4]	;@09F2B
	cmp	dx, 1	;@09F2E
	jae	@@4	;@09F31
	mov	word ptr ds:[NE_SEG_FILE_LENGTH], ax	;@09F33
	mov	ax, word ptr [bp-0Ah]	;@09F36
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax	;@09F39
@@9:	mov	dx, word ptr [bp-4]	;@09F3C
	mov	ax, word ptr [bp-2]	;@09F3F
	mov	cx, word ptr ds:[NE_ALIGNMENT_SHIFT]	;@09F42
@@10:	shr	dx, 1	;@09F46
	rcr	ax, 1	;@09F48
	loop	@@10	;@09F4A
	or	dx, dx	;@09F4C
	jne	@@20	;@09F4E
	mov	word ptr ds:[NE_SEG_FILE_SECTOR], ax	;@09F50
@@11:	mov	dx, 0C00h	;@09F53
	cmp	byte ptr es:[di+1], 4	;@09F56
	jne	@@12	;@09F5B
	or	dx, 11h	;@09F5D
@@12:	cmp	byte ptr es:[di+1], 0	;@09F60
	jg	@@13	;@09F65
	or	dx, 1	;@09F67
@@13:	cmp	word ptr es:[di+11h], 0	;@09F6A
	je	@@14	;@09F6F
	or	dx, 100h	;@09F71
@@14:	test	byte ptr es:[di+13h], 1	;@09F75
	je	@@15	;@09F7A
	or	dx, 10h	;@09F7C
@@15:	test	byte ptr es:[di+13h], 2	;@09F7F
	je	@@16	;@09F84
	or	dx, 20h	;@09F86
@@16:	test	byte ptr es:[di+13h], 4	;@09F89
	je	@@17	;@09F8E
	or	dx, 40h	;@09F90
@@17:	test	byte ptr es:[di+13h], 8	;@09F93
	je	@@18	;@09F98
	or	dx, 80h	;@09F9A
@@18:	test	byte ptr es:[di+13h], 10h	;@09F9E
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

; WRITE_NE_SEGMENT_TABLE: (Windows output) the NE segment table, 8 bytes a segment, at the
; header's segment-table offset (6BFh, from the header's place 7652h).
WRITE_NE_SEGMENT_TABLE:	mov	ax, word ptr ds:[NE_HEADER_OFFSET]	;@09FCA
	add	ax, word ptr ds:[NE_SEGMENT_TABLE_OFFSET]	;@09FCD
	xor	bx, bx	;@09FD1
@@1:	cmp	bx, word ptr ds:[GROUP_TABLE_END]	;@09FD3
	jae	@@3	;@09FD7
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@09FD9
	push	ax	;@09FDD
	mov	ax, word ptr es:[bx+0Dh]	;@09FDE
	or	ax, word ptr es:[bx+0Fh]	;@09FE2
	pop	ax	;@09FE6
	je	@@2	;@09FE7
	call	NE_ALIGNMENT	;@09FE9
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

; WRITE_NE_SEGMENT_DATA: each segment's bytes, from its place in the image (its frame plus
; 3FEh, in paragraphs) to its place in the file.
WRITE_NE_SEGMENT_DATA:	push	bx	;@0A06C
	push	cx	;@0A06D
	push	dx	;@0A06E
	push	si	;@0A06F
	push	di	;@0A070
	sub	si, si	;@0A071
@@1:	cmp	si, word ptr ds:[GROUP_TABLE_END]	;@0A073
	jae	@@3	;@0A077
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0A079
	mov	ax, word ptr es:[si+8]	;@0A07D
	mov	dl, byte ptr es:[si+0Ah]	;@0A081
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
	add	ax, word ptr es:[si+0Dh]	;@0A09D
	adc	dx, word ptr es:[si+0Fh]	;@0A0A1
	push	si	;@0A0A5
	mov	cx, 2	;@0A0A6
	cmp	word ptr es:[si+11h], 0	;@0A0A9
	je	@@2	;@0A0AE
	lea	si, [si+11h]	;@0A0B0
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
WRITE_NE_TABLES:	call	WARN_NO_START	;@0A0C5
	call	WRITE_NE_SEGMENT_TABLE	;@0A0C8
	call	WRITE_NE_RESIDENT_NAMES	;@0A0CB
	call	WRITE_NE_MODULE_REFS	;@0A0CE
	call	WRITE_NE_IMPORTED_NAMES	;@0A0D1
	call	WRITE_NE_ENTRY_TABLE	;@0A0D4
	call	WRITE_NE_NONRESIDENT_NAMES	;@0A0D7
	call	WRITE_NE_SEGMENT_DATA	;@0A0DA
	ret	;@0A0DD

; NE_VIRDEF_IMPORT: imports referred to from virtual segments are not supported.
NE_VIRDEF_IMPORT:	push	si	;@0A0DE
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
	mov	di, word ptr es:[si+2]	;@0A106
	mov	bx, word ptr es:[si]	;@0A10A
	push	di	;@0A10D
	and	di, 3	;@0A10E
	shl	di, 1	;@0A111
	shl	di, 1	;@0A113
	shl	di, 1	;@0A115
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@0A117
	pop	di	;@0A11B
	test	byte ptr es:[di+0Eh], 20h	;@0A11C
	je	@@3	;@0A121
	test	bx, 1	;@0A123
	jne	@@1	;@0A127
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0A129
	mov	bx, word ptr es:[bx]	;@0A12D
	cmp	bx, -1	;@0A130
	je	@@3	;@0A133
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0A135
	inc	word ptr es:[bx+11h]	;@0A139
@@3:	pop	bx	;@0A13D
	add	si, 4	;@0A13E
@@4:	cmp	si, word ptr [bx+2]	;@0A141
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
DEFAULT_STUB	db	4Dh, 5Ah, 0, 0, 0, 0, 0, 0, 4, 0, 0Fh, 0, 0FFh, 0FFh, 0, 0, 0B8h	;@0A161
	db	0, 0, 0, 0, 0, 0, 0, 40h, 0, 0BAh, 10h, 0, 0Eh, 1Fh, 0B4h, 9, 0CDh
	db	21h, 0B8h, 1, 4Ch, 0CDh, 21h, 90h, 90h, 'This program must be run under Microsoft Windows.'
	db	0Dh, 0Ah, 24h, 0BAh, 10h, 0, 0Eh, 1Fh, 0B4h, 9, 0CDh, 21h, 0B8h
	db	1, 4Ch, 0CDh, 21h, 90h, 90h, 'This program must be run under OS/2.'
	db	0Dh, 0Ah, 24h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0Ah, 0, 10h, 0, 19h
	db	0, 9Dh, 0AAh, 14h, 0, 70h, 0AAh, 9, 0, 0DBh, 0AAh, 0Eh, 0, 0E8h
	db	0AAh, 7, 0, 23h, 0ABh, 8, 0, 2Dh, 0ABh, 25h, 0, 94h, 0ABh, 11h
	db	0, 7Bh, 0ABh, 28h, 0, 80h, 0ABh, 0Fh, 0, 44h, 0ACh, 12h, 0, 29h
	db	0ADh, 29h, 0, 0FEh, 0AAh, 20h, 0, 0Fh, 0ABh, 23h, 0, 16h, 0ABh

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

; DEF_POOL: a far-heap pool of CX-byte entries for the list at BX.
DEF_POOL:	push	ds	;@0A265
	lea	ax, [bx+4]	;@0A266
	push	ax	;@0A269
	mov	word ptr [bx+2], cx	;@0A26A
	mov	word ptr [bx], cx	;@0A26D
	push	cx	;@0A26F
	call	far ptr PM_0E348	;@0A270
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
	call	DEF_NAME_HASH	;@0A2F3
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
	call	DEF_NAME_HASH	;@0A335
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

; DEF_TOKEN: the next token of the .DEF file (DEF_LEXER), skipping line ends.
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
	call	DEF_NAME_HASH	;@0A3BE
	pop	ax	;@0A3C1
@@2:	pop	di	;@0A3C2
	pop	es	;@0A3C3
	ret	;@0A3C4

; COPY_COUNTED_3EFA: copy the counted string at SI to the buffer at 3EFAh.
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
	mov	word ptr [bp-2], 0	;@0A3F5
	mov	word ptr [bp-4], 0	;@0A3FA
	mov	byte ptr [bp-8], 0	;@0A3FF
	mov	word ptr ds:[DEF_ERROR_SP], sp	;@0A403
	mov	word ptr ds:[DEF_FILE_HANDLE], bx	;@0A407
	xor	ax, ax	;@0A40B
	mov	word ptr ds:[DEF_SEGMENT_LIST_TAIL], ax	;@0A40D
	mov	word ptr ds:[IMPORT_LIST_TAIL], ax	;@0A410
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
	mov	di, 0A204h	;@0A427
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

; DEF_SYNTAX_ERROR: message 13 ("Syntax error") for the .DEF file, then back to the
; section loop with its saved stack.
DEF_SYNTAX_ERROR:	mov	ax, 0Dh	;@0A43B

; DEF_ERROR_EXIT, DEF_RETURN: leave the .DEF reader with the error in AX (from the section
; loop's saved stack), or with none.
DEF_ERROR_EXIT:	mov	cx, word ptr ds:[DEF_LINE_NUMBER]	;@0A43E
	mov	sp, word ptr ds:[DEF_ERROR_SP]	;@0A442
	jmp	short DEF_RETURN	;@0A446
DEF_END_OF_FILE:	mov	bx, 0B48Ah	;@0A448
	cmp	byte ptr [bx], 0	;@0A44B
	je	@@1	;@0A44E
	dec	byte ptr [bx]	;@0A450
@@1:	mov	ax, word ptr [bp-2]	;@0A452
	mov	word ptr ds:[EXPORT_COUNT], ax	;@0A455
	sub	ax, word ptr [bp-4]	;@0A458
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
	mov	al, byte ptr [bp-8]	;@0A492
	cmp	al, 0	;@0A495
	jne	@@6	;@0A497
	mov	al, 1	;@0A499
@@6:	mov	byte ptr ds:[DEF_APP_TYPE], al	;@0A49B
	xor	ax, ax	;@0A49E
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
	db	8Dh, 0A5h, 0A4h, 0A5h, 90h, 0A5h, 98h, 0A5h, 0E3h, 0A5h, 77h, 0A6h	;@0A4D8
	db	0A6h, 0A5h, 0B5h, 0A6h, 0CFh, 0A5h, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	2, 2, 2, 2, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0
	db	0, 0, 2, 0Ch, 0Eh, 0Ch, 0Ah, 0Ch, 0Ch, 0Eh, 0Ch, 0Ch, 0Ch, 0Ch
	db	0Ch, 0Ch, 0Ch, 0Ch, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 0Ch, 10h, 0Ch
	db	0Ch, 0Ch, 0Ch, 0Ch, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah
	db	0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah
	db	0Ah, 0Ah, 0Ah, 0Ah, 0Ch, 0Ch, 0Ch, 0Ch, 0Ah, 0Ch, 0Ah, 0Ah, 0Ah
	db	0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah
	db	0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ah, 0Ch, 0Ch, 0Ch
	db	0Ch, 0Ch

; DEF_LEXER: one token of the .DEF file, by the class of its first character
; (DEF_CHAR_CLASSES, DEF_CLASS_HANDLERS).
DEF_LEXER:	mov	si, word ptr ds:[DEF_BUFFER_POS]	;@0A56A
DEF_LEXER_NEXT:	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A56E
	jb	@@1	;@0A572
	call	DEF_READ	;@0A574
@@1:	lodsb	;@0A577
	xor	ah, ah	;@0A578
	mov	bx, ax	;@0A57A
	jns	@@2	;@0A57C
	jmp	DEF_SYNTAX_ERROR	;@0A57E
@@2:	mov	bl, byte ptr cs:[bx-5B16h]	;@0A581
	xor	bh, bh	;@0A586
	jmp	word ptr cs:[bx-5B28h]	;@0A588

; DEF_CLASS_BAD .. DEF_CLASS_QUOTED: the lexer's handlers by character class (DEF_CLASS_HANDLERS):
; a bad character, end of file (token 0), a line end (token 1, counted in [76B3h]), white
; space, punctuation (token 5), a comment to the end of the line, a number, a word, a
; quoted string.
DEF_CLASS_BAD:	jmp	DEF_SYNTAX_ERROR	;@0A58D
DEF_CLASS_EOF:	mov	ax, 0	;@0A590
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A593
	ret	;@0A597
DEF_CLASS_NEWLINE:	inc	word ptr ds:[DEF_LINE_NUMBER]	;@0A598
	mov	ax, 1	;@0A59C
	mov	word ptr ds:[DEF_BUFFER_POS], si	;@0A59F
	ret	;@0A5A3
DEF_CLASS_SPACE:	jmp	DEF_LEXER_NEXT	;@0A5A4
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
	cmp	byte ptr cs:[di-5B16h], 0Ah	;@0A5C4
	jne	@@1	;@0A5CA
	jmp	DEF_CLASS_WORD	;@0A5CC
DEF_CLASS_COMMENT:	cmp	si, word ptr ds:[DEF_BUFFER_END]	;@0A5CF
	jb	@@1	;@0A5D3
	call	DEF_READ	;@0A5D5
@@1:	lodsb	;@0A5D8
	cmp	al, 0Ah	;@0A5D9
	je	DEF_CLASS_NEWLINE	;@0A5DB
	cmp	al, 1Ah	;@0A5DD
	je	DEF_CLASS_NEWLINE	;@0A5DF
	jmp	DEF_CLASS_COMMENT	;@0A5E1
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
	cmp	byte ptr cs:[di-5B16h], 8	;@0A601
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
	cmp	byte ptr cs:[di-5B16h], 8	;@0A62B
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
	cmp	byte ptr cs:[bx-5B16h], 0Ah	;@0A68F
	je	@@1	;@0A695
	cmp	byte ptr cs:[bx-5B16h], 8	;@0A697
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
	cmp	byte ptr cs:[bx-5B16h], 4	;@0A6E1
	je	@@5	;@0A6E7
	cmp	byte ptr cs:[bx-5B16h], 6	;@0A6E9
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
	db	2Fh, 0A8h, 0, 0, 0, 0, 0, 0, 35h, 0A8h, 0, 0, 0, 0, 0, 0, 3Ah	;@0A707
	db	0A8h, 0, 0, 0, 0, 0, 0, 3Fh, 0A8h, 0, 0, 0, 0, 0, 0, 4Bh, 0A8h
	db	7, 0, 0, 1, 0, 1, 57h, 0A8h, 8, 0, 1, 0, 3, 0, 5Ch, 0A8h, 5, 0
	db	4, 0, 0, 0, 68h, 0A8h, 5, 0, 4, 0, 4, 0, 74h, 0A8h, 0, 0, 0, 0
	db	0, 0, 7Ch, 0A8h, 0, 0, 0, 0, 0, 0, 84h, 0A8h, 7, 0, 80h, 0, 0
	db	0, 8Ah, 0A8h, 0, 0, 0, 0, 0, 0, 93h, 0A8h, 0, 0, 0, 0, 0, 0, 9Bh
	db	0A8h, 4, 0, 8, 0, 8, 0, 0A0h, 0A8h, 0, 0, 0, 0, 0, 0, 0A8h, 0A8h
	db	7, 0, 1, 0, 0, 0, 0B3h, 0A8h, 7, 0, 80h, 0, 80h, 0, 0BBh, 0A8h
	db	7, 0, 80h, 0, 80h, 0, 0C4h, 0A8h, 2, 0, 30h, 0, 30h, 0, 0CDh, 0A8h
	db	0, 0, 0, 0, 0, 0, 0D2h, 0A8h, 0, 0, 0, 0, 0, 0, 0D9h, 0A8h, 7
	db	0, 0, 1, 0, 0, 0E8h, 0A8h, 2, 0, 30h, 0, 0, 0, 0EDh, 0A8h, 7, 0
	db	2, 0, 0, 0, 0F7h, 0A8h, 8, 0, 1, 0, 1, 0, 0FBh, 0A8h, 7, 0, 1
	db	0, 1, 0, 3, 0A9h, 0, 0, 0, 0, 0, 0, 0Ch, 0A9h, 6, 0, 40h, 0, 0
	db	0, 15h, 0A9h, 6, 0, 40h, 0, 40h, 0, 1Fh, 0A9h, 0, 0, 0, 0, 0, 0
	db	28h, 0A9h, 0, 0, 0, 0, 0, 0, 35h, 0A9h, 0, 0, 0, 0, 0, 0, 3Eh
	db	0A9h, 7, 0, 2, 0, 2, 0, 45h, 0A9h, 2, 0, 30h, 0, 10h, 0, 4Ch, 0A9h
	db	0, 0, 0, 0, 0, 0, 56h, 0A9h, 0, 0, 0, 0, 0, 0, 5Bh, 0A9h, 8, 0
	db	1, 0, 2, 0, 5, 'CLASS', 4, 'CODE', 4, 'DATA', 0Bh, 'DESCRIPTION'
	db	0Bh, 'DISCARDABLE', 4, 'DOS4', 0Bh, 'EXECUTEONLY', 0Bh, 'EXECUTEREAD'
	db	7, 'EXETYPE', 7, 'EXPORTS', 5, 'FIXED', 8, 'HEAPSIZE', 7, 'IMPORTS'
	db	4, 'IOPL', 7, 'LIBRARY', 0Ah, 'LOADONCALL', 7, 'MOVABLE', 8, 'MOVEABLE'
	db	8, 'MULTIPLE', 4, 'NAME', 6, 'NODATA', 0Eh, 'NONDISCARDABLE', 4
	db	'NONE', 9, 'NONSHARED', 3, 'OS2', 7, 'PRELOAD', 8, 'PROTMODE'
	db	8, 'READONLY', 9, 'READWRITE', 8, 'REALMODE', 0Ch, 'RESIDENTNAME'
	db	8, 'SEGMENTS', 6, 'SHARED', 6, 'SINGLE', 9, 'STACKSIZE', 4, 'STUB'
	db	7, 'WINDOWS'

; FIND_DEF_KEYWORD: look the counted word at BX up in the .DEF keyword table (25h entries of
; 8 bytes at 0A9F7h).
FIND_DEF_KEYWORD:	push	ax	;@0A963
	mov	dx, bx	;@0A964
	mov	al, byte ptr [bx]	;@0A966
	xor	ah, ah	;@0A968
	push	cs	;@0A96A
	pop	es	;@0A96B
	mov	bx, 0A707h	;@0A96C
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
	sub	bx, 0A707h	;@0A9AD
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

; DEF_NAME_HASH: the hash of the counted name at BX, for the .DEF reader's hash table.
DEF_NAME_HASH:	mov	al, byte ptr [bx]	;@0AA01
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

; DEF_NAME, DEF_LIBRARY: the NAME and LIBRARY statements (the program's kind, 768Ah; LIBRARY
; also makes the output a .DLL), then the module name and its options. The handlers of
; DEF_SECTIONS are keyed by token: a keyword's number plus 6.
DEF_NAME:	cmp	byte ptr ds:[DEF_MODULE_KIND], 0	;@0AA9D
	jne	GOTO_DEF_SYNTAX_ERROR2	;@0AAA2
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0AAA4
	je	DEF_MODULE_NAME	;@0AAA9
	mov	byte ptr ds:[DEF_MODULE_KIND], 2	;@0AAAB
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 0	;@0AAB0
	je	DEF_MODULE_NAME	;@0AAB5
	mov	byte ptr ds:[OUTPUT_FILE_KIND], 2	;@0AAB7
DEF_MODULE_NAME:	call	DEF_TOKEN	;@0AABC
	cmp	al, 2	;@0AABF
	jne	DEF_END_STATEMENT_AL	;@0AAC1
	mov	word ptr ds:[DEF_NAME_ENTRY], bx	;@0AAC3

; DEF_END_STATEMENT: the token after a statement must end the line (or the file).
DEF_END_STATEMENT:	call	DEF_TOKEN	;@0AAC7
DEF_END_STATEMENT_AL:	cmp	al, 0	;@0AACA
	je	@@1	;@0AACC
	cmp	al, 1	;@0AACE
	jne	GOTO_DEF_SYNTAX_ERROR2	;@0AAD0
	jmp	DEF_NEXT_SECTION	;@0AAD2
@@1:	jmp	DEF_DISPATCH	;@0AAD5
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
	mov	ax, word ptr cs:[bx+4]	;@0AAF5
	mov	byte ptr [bp-8], al	;@0AAF9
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
DEF_DATA:	mov	cl, 2	;@0AB2D
	mov	di, 0B492h	;@0AB2F
	mov	si, 0B494h	;@0AB32
DEF_SEGMENT_ATTRIBUTES:	xor	dx, dx	;@0AB35
	mov	word ptr [bp-6], dx	;@0AB37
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
	mov	ax, word ptr cs:[bx+2]	;@0AB56
	test	word ptr [si], ax	;@0AB5A
	jne	DEF_ERROR_10	;@0AB5C
	or	word ptr [si], ax	;@0AB5E
	not	ax	;@0AB60
	and	dx, ax	;@0AB62
	or	dx, word ptr cs:[bx+4]	;@0AB64
	inc	word ptr [bp-6]	;@0AB68
	jmp	@@1	;@0AB6B
@@2:	cmp	word ptr [bp-6], 0	;@0AB6D
	jne	@@3	;@0AB71
	jmp	GOTO_DEF_SYNTAX_ERROR2	;@0AB73
@@3:	mov	word ptr [di], dx	;@0AB76
	jmp	DEF_NEXT_SECTION	;@0AB78

; DEF_HEAPSIZE, DEF_STACKSIZE: the HEAPSIZE (7696h) and STACKSIZE (7698h) statements: a
; number.
DEF_HEAPSIZE:	mov	di, 0B496h	;@0AB7B
	jmp	short DEF_SIZE_VALUE	;@0AB7E
DEF_STACKSIZE:	mov	di, 0B498h	;@0AB80
DEF_SIZE_VALUE:	push	di	;@0AB83
	call	DEF_TOKEN	;@0AB84
	pop	di	;@0AB87
	cmp	al, 4	;@0AB88
	jne	GOTO_DEF_SYNTAX_ERROR3	;@0AB8A
	mov	word ptr [di], bx	;@0AB8C
	jmp	DEF_END_STATEMENT	;@0AB8E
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
GOTO_DEF_SYNTAX_ERROR3:	jmp	DEF_SYNTAX_ERROR	;@0ABD1

; DEF_SEGMENT_LINK: link the new SEGMENTS entry DI in the list, and read its class and attributes.
DEF_SEGMENT_LINK:	mov	word ptr es:[si], di	;@0ABD4
DEF_SEGMENT_FIRST:	mov	word ptr ds:[DEF_SEGMENT_LIST_TAIL], di	;@0ABD7
	mov	word ptr es:[di+2], bx	;@0ABDB
	call	DEF_TOKEN	;@0ABDF
	cmp	al, 6	;@0ABE2
	jne	@@1	;@0ABE4
	call	DEF_TOKEN	;@0ABE6
	cmp	al, 3	;@0ABE9
	jne	GOTO_DEF_SYNTAX_ERROR3	;@0ABEB
	mov	word ptr es:[di+4], bx	;@0ABED
	call	DEF_TOKEN	;@0ABF1
@@1:	cmp	al, 4	;@0ABF4
	jne	@@2	;@0ABF6
	mov	word ptr es:[di+6], bx	;@0ABF8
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
	mov	ax, word ptr cs:[bx+2]	;@0AC15
	test	cx, ax	;@0AC19
	je	@@4	;@0AC1B
	jmp	DEF_ERROR_10	;@0AC1D
@@4:	or	cx, ax	;@0AC20
	not	ax	;@0AC22
	and	dx, ax	;@0AC24
	or	dx, word ptr cs:[bx+4]	;@0AC26
	push	cx	;@0AC2A
	push	dx	;@0AC2B
	call	DEF_TOKEN	;@0AC2C
	pop	dx	;@0AC2F
	pop	cx	;@0AC30
	jmp	@@3	;@0AC31
@@5:	mov	word ptr es:[di+8], cx	;@0AC33
	mov	word ptr es:[di+0Ah], dx	;@0AC37
	jmp	DEF_SEGMENTS	;@0AC3B
GOTO_DEF_DISPATCH2:	jmp	DEF_DISPATCH	;@0AC3E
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
	inc	word ptr [bp-4]	;@0AC93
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
	inc	word ptr [bp-2]	;@0ACE5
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

; BUILD_RESIDENT_NAMES: the NE resident-names table in the pool at 7DAh: the module name
; (768Ch) first, then the exports that keep their names resident; CX = its size.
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
	mov	si, word ptr es:[bx+2]	;@0AE3C
	mov	cx, word ptr es:[bx+6]	;@0AE40
	cmp	cx, -1	;@0AE44
	je	@@1	;@0AE47
	mov	al, byte ptr es:[bx+8]	;@0AE49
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

; BUILD_ENTRY_TABLE: the NE entry table in the pool at 7D2h: the exports by ordinal, in
; bundles of entries of one segment ([bp-14h] the current bundle's kind, [bp-2] its head).
BUILD_ENTRY_TABLE:	push	bp	;@0AE82
	mov	bp, sp	;@0AE83
	sub	sp, 14h	;@0AE85
	push	di	;@0AE88
	push	si	;@0AE89
	push	es	;@0AE8A
	push	bx	;@0AE8B
	push	cx	;@0AE8C
	push	dx	;@0AE8D
	mov	byte ptr [bp-14h], 0FFh	;@0AE8E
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
@@3:	cmp	word ptr es:[si+6], -1	;@0AEB7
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
	mov	bp, 0B5E9h	;@0AEDC
	mov	cx, word ptr ds:[EXPORT_LIST_END]	;@0AEDF
	mov	es, word ptr ds:[EXPORT_LIST_SEG]	;@0AEE3
	call	SORT	;@0AEE7
	pop	bp	;@0AEEA
	xor	di, di	;@0AEEB
	mov	word ptr [bp-4], di	;@0AEED
	mov	word ptr [bp-10h], 1	;@0AEF0
	jmp	@@19	;@0AEF5
@@7:	mov	ax, 7	;@0AEF8
	call	INTERNAL_ERROR	;@0AEFB
@@8:	push	word ptr es:[di+6]	;@0AEFE
	call	DUPLICATE_ORDINAL	;@0AF02
	jmp	@@18	;@0AF05
@@9:	mov	word ptr [bp-0Eh], 1	;@0AF08
	mov	es, word ptr ds:[EXPORT_LIST_SEG]	;@0AF0D
	mov	di, word ptr es:[di]	;@0AF11
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0AF14
	cmp	word ptr es:[di+6], -1	;@0AF18
	jne	@@10	;@0AF1D
	jmp	@@20	;@0AF1F
@@10:	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0AF22
	jne	@@11	;@0AF27
	test	byte ptr es:[di+8], 2	;@0AF29
	jne	@@11	;@0AF2E
	or	word ptr [bp-0Eh], 2	;@0AF30
@@11:	mov	bx, word ptr es:[di+4]	;@0AF34
	mov	cx, word ptr es:[di+6]	;@0AF38
	mov	dl, byte ptr es:[di+8]	;@0AF3C
	sub	cx, word ptr [bp-10h]	;@0AF40
	jb	@@8	;@0AF43
	je	@@12	;@0AF45
	call	FIRST_BUNDLE	;@0AF47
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
	mov	cx, word ptr es:[bx+4]	;@0AF63
	mov	word ptr [bp-8], cx	;@0AF67
	mov	bx, word ptr es:[bx]	;@0AF6A
	cmp	bx, -1	;@0AF6D
	je	@@7	;@0AF70
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0AF72
	cmp	byte ptr es:[bx+9], 0FFh	;@0AF76
	je	@@18	;@0AF7B
	mov	dx, word ptr es:[bx]	;@0AF7D
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0AF80
	mov	di, word ptr es:[bx]	;@0AF84
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0AF87
	mov	cx, word ptr es:[di+6]	;@0AF8B
	mov	word ptr [bp-0Ah], cx	;@0AF8F
	mov	byte ptr [bp-12h], 0	;@0AF92
	test	byte ptr es:[di+13h], 1	;@0AF96
	je	@@13	;@0AF9B
	inc	byte ptr [bp-12h]	;@0AF9D
@@13:	call	SAME_BUNDLE	;@0AFA0
	jae	@@14	;@0AFA3
	call	NEW_BUNDLE	;@0AFA5
@@14:	mov	ax, word ptr [bp-0Eh]	;@0AFA8
	cmp	byte ptr [bp-12h], 0	;@0AFAB
	je	@@16	;@0AFAF
	call	ADD_MOVABLE_ENTRY	;@0AFB1
	jmp	short @@17	;@0AFB4
@@15:	jmp	INTERNAL_ERROR_5	;@0AFB6
@@16:	call	ADD_FIXED_ENTRY	;@0AFB9
@@17:	inc	word ptr [bp-10h]	;@0AFBC
@@18:	mov	di, word ptr [bp-4]	;@0AFBF
	add	di, 2	;@0AFC2
	mov	word ptr [bp-4], di	;@0AFC5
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
	test	byte ptr es:[di+0Eh], 0A2h	;@0B00A
	jne	@@25	;@0B00F
	mov	ax, word ptr es:[di+4]	;@0B011
	mov	word ptr [bp-8], ax	;@0B015
	mov	ax, word ptr es:[di]	;@0B018
	mov	word ptr [bp-0Ch], ax	;@0B01B
	mov	bx, word ptr es:[di+2]	;@0B01E
	cmp	bx, -1	;@0B022
	je	@@25	;@0B025
	push	bx	;@0B027
	and	bx, 3	;@0B028
	shl	bx, 1	;@0B02B
	shl	bx, 1	;@0B02D
	shl	bx, 1	;@0B02F
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@0B031
	pop	bx	;@0B035
	cmp	word ptr es:[bx+0Ah], 2	;@0B036
	jb	@@25	;@0B03B
	mov	bx, word ptr [bp-0Ch]	;@0B03D
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0B040
	mov	si, word ptr es:[bx]	;@0B044
	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@0B047
	mov	ax, word ptr es:[si+6]	;@0B04B
	mov	word ptr [bp-0Ah], ax	;@0B04F
	test	byte ptr es:[si+13h], 1	;@0B052
	je	@@25	;@0B057
	mov	byte ptr [bp-12h], 1	;@0B059
	call	SAME_BUNDLE	;@0B05D
	jae	@@24	;@0B060
	call	NEW_BUNDLE	;@0B062
@@24:	xor	ax, ax	;@0B065
	call	ADD_MOVABLE_ENTRY	;@0B067
@@25:	add	di, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@0B06A
	pop	bx	;@0B06E
@@26:	cmp	di, word ptr [bx+2]	;@0B06F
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
	test	byte ptr es:[di+13h], 1	;@0B08F
	je	@@31	;@0B094
	mov	ax, word ptr es:[di+6]	;@0B096
	mov	word ptr [bp-0Ah], ax	;@0B09A
	mov	word ptr [bp-8], 0	;@0B09D
	mov	byte ptr [bp-12h], 1	;@0B0A2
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

; SAME_BUNDLE: carry clear when the next entry ([bp-12h], segment [bp-0Ah]) fits the current
; bundle.
SAME_BUNDLE:	push	di	;@0B0E8
	mov	al, byte ptr [bp-14h]	;@0B0E9
	cmp	al, 0FFh	;@0B0EC
	je	@@1	;@0B0EE
	mov	di, word ptr [bp-2]	;@0B0F0
	mov	es, word ptr ds:[ENTRY_TABLE_SEG]	;@0B0F3
	cmp	byte ptr es:[di], 0FFh	;@0B0F7
	je	@@1	;@0B0FB
	cmp	al, byte ptr [bp-12h]	;@0B0FD
	jne	@@1	;@0B100
	or	al, al	;@0B102
	jne	@@2	;@0B104
	mov	ax, word ptr [bp-0Ah]	;@0B106
	cmp	ax, word ptr [bp-6]	;@0B109
	je	@@2	;@0B10C
@@1:	stc	;@0B10E
	jmp	short @@3	;@0B10F
@@2:	clc	;@0B111
@@3:	pop	di	;@0B112
	ret	;@0B113

; NEW_BUNDLE: start an entry bundle (count 0, then the segment or FFh for movable).
NEW_BUNDLE:	push	di	;@0B114
	push	ax	;@0B115
	mov	al, byte ptr [bp-14h]	;@0B116
	cmp	al, 0FFh	;@0B119
	jne	@@1	;@0B11B
@@1:	mov	di, 2	;@0B11D
	push	di	;@0B120
	mov	di, 7D4h	;@0B121
	call	POOL_ALLOC	;@0B124
	jae	@@2	;@0B127
	call	TABLE_OVERFLOW	;@0B129
@@2:	mov	byte ptr es:[di], 0	;@0B12C
	mov	word ptr [bp-2], di	;@0B130
	mov	al, byte ptr [bp-12h]	;@0B133
	mov	byte ptr [bp-14h], al	;@0B136
	or	al, al	;@0B139
	mov	al, 0FFh	;@0B13B
	jne	@@3	;@0B13D
	xor	ax, ax	;@0B13F
	mov	al, byte ptr [bp-0Ah]	;@0B141
	mov	word ptr [bp-6], ax	;@0B144
@@3:	mov	byte ptr es:[di+1], al	;@0B147
	pop	ax	;@0B14B
	pop	di	;@0B14C
	ret	;@0B14D

; ADD_FIXED_ENTRY: a 3-byte entry of a fixed segment, in the current bundle.
ADD_FIXED_ENTRY:	push	di	;@0B14E
	mov	es, word ptr ds:[ENTRY_TABLE_SEG]	;@0B14F
	mov	di, word ptr [bp-2]	;@0B153
	inc	byte ptr es:[di]	;@0B156
	mov	di, 3	;@0B159
	push	di	;@0B15C
	mov	di, 7D4h	;@0B15D
	call	POOL_ALLOC	;@0B160
	jae	@@1	;@0B163
	call	TABLE_OVERFLOW	;@0B165
@@1:	mov	byte ptr es:[di], al	;@0B168
	mov	ax, word ptr [bp-8]	;@0B16B
	mov	word ptr es:[di+1], ax	;@0B16E
	pop	di	;@0B172
	ret	;@0B173

; ADD_MOVABLE_ENTRY: a 6-byte entry of a movable segment, in the current bundle (counted in
; 6CDh).
ADD_MOVABLE_ENTRY:	push	di	;@0B174
	inc	word ptr ds:[NE_MOVABLE_ENTRY_COUNT]	;@0B175
	mov	es, word ptr ds:[ENTRY_TABLE_SEG]	;@0B179
	mov	di, word ptr [bp-2]	;@0B17D
	inc	byte ptr es:[di]	;@0B180
	mov	di, 6	;@0B183
	push	di	;@0B186
	mov	di, 7D4h	;@0B187
	call	POOL_ALLOC	;@0B18A
	jb	@@1	;@0B18D
	mov	byte ptr es:[di], al	;@0B18F
	mov	ax, word ptr cs:INT_3F_BYTES	;@0B192
	mov	word ptr es:[di+1], ax	;@0B196
	mov	al, byte ptr [bp-0Ah]	;@0B19A
	mov	byte ptr es:[di+3], al	;@0B19D
	mov	ax, word ptr [bp-8]	;@0B1A1
	mov	word ptr es:[di+4], ax	;@0B1A4
	pop	di	;@0B1A8
	ret	;@0B1A9
@@1:	call	TABLE_OVERFLOW	;@0B1AA

; FIRST_BUNDLE: an empty bundle that skips unused ordinals.
FIRST_BUNDLE:	push	di	;@0B1AD
	mov	byte ptr [bp-14h], 0FFh	;@0B1AE
	mov	di, 2	;@0B1B2
	push	di	;@0B1B5
	mov	di, 7D4h	;@0B1B6
	call	POOL_ALLOC	;@0B1B9
	jae	@@1	;@0B1BC
	call	TABLE_OVERFLOW	;@0B1BE
@@1:	mov	byte ptr es:[di], cl	;@0B1C1
	mov	byte ptr es:[di+1], 0	;@0B1C4
	mov	di, word ptr [bp-10h]	;@0B1C9
	add	di, cx	;@0B1CC
	mov	word ptr [bp-10h], di	;@0B1CE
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
	mov	si, word ptr es:[bx+2]	;@0B205
	mov	cx, word ptr es:[bx+6]	;@0B209
	cmp	cx, -1	;@0B20D
	je	@@1	;@0B210
	mov	al, byte ptr es:[bx+8]	;@0B212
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

; COPY_EXPORT_NAME: copy the counted name at SI to the buffer at 560h (upper case when DX is
; not zero); CX = its length with the count byte.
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
	cmp	cx, word ptr es:[si+2]	;@0B34B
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

; ATTRIBUTES_TO_FLAGS: the segment attributes in AL as NE segment flags.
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

; APPLY_DEF_ATTRIBUTES: give every segment the default attributes of the .DEF file's CODE
; (768Eh) or DATA (7692h) statement, as NE segment flags (the byte at +13h).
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
	cmp	byte ptr es:[di+1], 1	;@0B3C2
	je	@@2	;@0B3C7
	mov	si, word ptr ds:[DATA_ATTRIBUTES]	;@0B3C9
@@2:	test	si, 80h	;@0B3CD
	je	@@3	;@0B3D1
	or	byte ptr es:[di+13h], 1	;@0B3D3
@@3:	test	si, 2	;@0B3D8
	je	@@4	;@0B3DC
	or	byte ptr es:[di+13h], 2	;@0B3DE
@@4:	test	si, 20h	;@0B3E3
	jne	@@5	;@0B3E7
	test	si, 10h	;@0B3E9
	je	@@5	;@0B3ED
	or	byte ptr es:[di+13h], 2	;@0B3EF
@@5:	test	si, 1	;@0B3F4
	je	@@6	;@0B3F8
	or	byte ptr es:[di+13h], 4	;@0B3FA
@@6:	test	si, 4	;@0B3FF
	je	@@7	;@0B403
	or	byte ptr es:[di+13h], 8	;@0B405
@@7:	test	si, 100h	;@0B40A
	je	@@8	;@0B40E
	or	byte ptr es:[di+13h], 10h	;@0B410
	or	byte ptr es:[di+13h], 1	;@0B415
@@8:	add	di, 14h	;@0B41A
@@9:	cmp	di, word ptr ds:[GROUP_TABLE_END]	;@0B41D
	jb	@@1	;@0B421
@@10:	mov	al, byte ptr ds:[HASH_LOOKUP_MODE]	;@0B423
	push	ax	;@0B426
	mov	byte ptr ds:[HASH_LOOKUP_MODE], 2	;@0B427
	mov	di, word ptr ds:[DEF_SEGMENT_LIST]	;@0B42C
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B430
	jmp	short @@14	;@0B434
@@11:	mov	si, word ptr es:[di+2]	;@0B436
	push	word ptr es:[di+8]	;@0B43A
	push	word ptr es:[di+0Ah]	;@0B43E
	push	word ptr es:[di+4]	;@0B442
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
	mov	al, byte ptr es:[si+13h]	;@0B485
	call	ATTRIBUTES_TO_FLAGS	;@0B489
	mov	byte ptr es:[si+13h], al	;@0B48C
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
	cmp	word ptr es:[si+6], -1	;@0B4D2
	je	@@4	;@0B4D7
	mov	word ptr es:[si+6], cx	;@0B4D9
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
@@7:	test	byte ptr es:[si+8], 8	;@0B4FA
	je	@@8	;@0B4FF
	mov	ax, word ptr es:[si+6]	;@0B501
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
@@10:	mov	word ptr [bp-2], di	;@0B532
	xor	al, al	;@0B535
	cld	;@0B537
	rep stosb	;@0B538
	mov	di, word ptr [bp-2]	;@0B53A
	mov	si, word ptr ds:[EXPORT_LIST]	;@0B53D
	jmp	short @@14	;@0B541
@@11:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B543
	test	byte ptr es:[si+8], 8	;@0B547
	je	@@13	;@0B54C
	mov	ax, word ptr es:[si+6]	;@0B54E
	cmp	ax, 0FFFFh	;@0B552
	je	@@13	;@0B555
	dec	ax	;@0B557
	mov	es, word ptr ds:[EXPORT_LIST_SEG]	;@0B558
	mov	di, word ptr [bp-2]	;@0B55C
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
@@15:	test	byte ptr es:[si+8], 8	;@0B57C
	jne	@@16	;@0B581
	cmp	word ptr es:[si+6], -1	;@0B583
	je	@@16	;@0B588
	mov	es, word ptr ds:[EXPORT_LIST_SEG]	;@0B58A
	mov	di, word ptr [bp-2]	;@0B58E
	mov	cx, word ptr ds:[EXPORT_LIST_END]	;@0B591
	call	FIND_FREE_ORDINAL	;@0B595
	cmp	ax, 0FFFFh	;@0B598
	je	@@19	;@0B59B
	call	SET_ORDINAL_BIT	;@0B59D
	inc	ax	;@0B5A0
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B5A1
	mov	word ptr es:[si+6], ax	;@0B5A5
@@16:	mov	si, word ptr es:[si]	;@0B5A9
@@17:	or	si, si	;@0B5AC
	jne	@@15	;@0B5AE
	jmp	@@1	;@0B5B0
@@18:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B5B3
	push	word ptr es:[si+6]	;@0B5B7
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
	push	word ptr [bp+4]	;@0B5CF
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
	mov	bx, word ptr es:[si+6]	;@0B5EF
	cmp	bx, word ptr es:[di+6]	;@0B5F3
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

; BIT_ADDRESS, SET_ORDINAL_BIT, TEST_ORDINAL_BIT, FIND_FREE_ORDINAL: the bitmap of used ordinals
; (at ES:DI, a bit per ordinal AX).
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
	mov	ax, word ptr es:[bx+6]	;@0B67D
	mov	word ptr [bp-2], ax	;@0B681
	mov	word ptr [bp-4], cx	;@0B684
	xor	ax, ax	;@0B687
	mov	byte ptr [bp-0Ah], al	;@0B689
	inc	ax	;@0B68C
	mov	word ptr [bp-8], ax	;@0B68D
	test	byte ptr es:[bx+13h], 1	;@0B690
	je	@@1	;@0B695
	dec	byte ptr [bp-0Ah]	;@0B697
@@1:	mov	es, word ptr ds:[ENTRY_TABLE_SEG]	;@0B69A
	xor	si, si	;@0B69E
	mov	word ptr [bp-6], si	;@0B6A0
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
@@6:	cmp	byte ptr [bp-0Ah], 0	;@0B6C5
	jne	@@8	;@0B6C9
	mov	si, word ptr [bp-6]	;@0B6CB
	xor	ax, ax	;@0B6CE
	mov	al, byte ptr es:[si+1]	;@0B6D0
	cmp	al, 0FFh	;@0B6D4
	je	@@9	;@0B6D6
	cmp	ax, word ptr [bp-2]	;@0B6D8
	jne	@@9	;@0B6DB
@@7:	clc	;@0B6DD
	jmp	short @@10	;@0B6DE
@@8:	cmp	byte ptr es:[si+1], 0FFh	;@0B6E0
	je	@@7	;@0B6E5
@@9:	stc	;@0B6E7
@@10:	ret	;@0B6E8
@@11:	mov	si, word ptr [bp-6]	;@0B6E9
	xor	cx, cx	;@0B6EC
	mov	cl, byte ptr es:[si]	;@0B6EE
	mov	dx, word ptr [bp-4]	;@0B6F1
	cmp	byte ptr es:[si+1], 0FFh	;@0B6F4
	je	@@13	;@0B6F9
	add	si, 2	;@0B6FB
@@12:	cmp	word ptr es:[si+1], dx	;@0B6FE
	je	@@17	;@0B702
	add	si, 3	;@0B704
	dec	cx	;@0B707
	jne	@@12	;@0B708
	jmp	short @@16	;@0B70A
@@13:	add	si, 2	;@0B70C
	mov	ax, word ptr [bp-2]	;@0B70F
@@14:	cmp	byte ptr es:[si+3], al	;@0B712
	jne	@@15	;@0B716
	cmp	word ptr es:[si+4], dx	;@0B718
	je	@@17	;@0B71C
@@15:	add	si, 6	;@0B71E
	dec	cx	;@0B721
	jne	@@14	;@0B722
@@16:	mov	ax, 0FFFFh	;@0B724
	stc	;@0B727
	jmp	short @@18	;@0B728
@@17:	mov	ax, word ptr [bp-8]	;@0B72A
	mov	si, word ptr [bp-6]	;@0B72D
	xor	bx, bx	;@0B730
	mov	bl, byte ptr es:[si]	;@0B732
	add	ax, bx	;@0B735
	sub	ax, cx	;@0B737
	clc	;@0B739
@@18:	ret	;@0B73A
@@19:	mov	si, word ptr [bp-6]	;@0B73B
	xor	cx, cx	;@0B73E
	mov	cl, byte ptr es:[si]	;@0B740
	add	word ptr [bp-8], cx	;@0B743
	mov	ax, 6	;@0B746
	cmp	byte ptr es:[si+1], 0FFh	;@0B749
	je	@@20	;@0B74E
	xor	ax, ax	;@0B750
	cmp	byte ptr es:[si+1], 0	;@0B752
	je	@@20	;@0B757
	mov	ax, 3	;@0B759
@@20:	mul	cx	;@0B75C
	add	si, 2	;@0B75E
	add	si, ax	;@0B761
	mov	word ptr [bp-6], si	;@0B763
	cmp	byte ptr es:[si], 0	;@0B766
	je	@@21	;@0B76A
	clc	;@0B76C
	jmp	short @@22	;@0B76D
@@21:	stc	;@0B76F
@@22:	ret	;@0B770

; PROCESS_DEF_EXPORTS: (a phase of LINK) for each export the .DEF file named (list at 76A2h):
; hash its name and its internal name (6DFh, 6DDh) and enter it, with its ordinal (6E1h).
PROCESS_DEF_EXPORTS:	push	bp	;@0B771
	mov	bp, sp	;@0B772
	push	di	;@0B774
	push	bx	;@0B775
	push	dx	;@0B776
	mov	di, word ptr ds:[IMPORT_LIST]	;@0B777
	jmp	@@4	;@0B77B
@@1:	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B77E
	mov	si, word ptr es:[di+4]	;@0B782
	mov	dx, word ptr es:[di+8]	;@0B786
	mov	word ptr ds:[IMPORT_ORDINAL], dx	;@0B78A
	mov	es, word ptr ds:[DEF_NAME_POOL_SEG]	;@0B78E
	xor	ah, ah	;@0B792
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0B794
	call	HASH_NAME	;@0B798
	mov	word ptr ds:[IMPORT_MODULE_NAME], bx	;@0B79B
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B79F
	mov	si, word ptr es:[di+6]	;@0B7A3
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
	mov	si, word ptr es:[di+2]	;@0B7C2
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

; NEW_IMPORT: the 12-byte import record at 6DDh, added to the pool at 802h, and its symbol
; marked as imported (20h).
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
	pop	word ptr es:[di+2]	;@0B84E
	mov	word ptr es:[di+0Ch], bx	;@0B852
	mov	byte ptr es:[di+0Eh], 20h	;@0B856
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
	test	byte ptr es:[di+0Eh], 10h	;@0B881
	je	@@4	;@0B886
	pop	word ptr es:[di+2]	;@0B888
	or	byte ptr es:[di+0Eh], 20h	;@0B88C
	and	byte ptr es:[di+0Eh], 0EFh	;@0B891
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
	mov	bx, word ptr es:[si+4]	;@0B8E7
	cmp	bx, word ptr ds:[NEW_EXPORT_INTERNAL]	;@0B8EB
	je	@@3	;@0B8EF
	mov	ax, 3Eh	;@0B8F1
	mov	bx, word ptr es:[si+2]	;@0B8F4
	cmp	bx, word ptr ds:[NEW_EXPORT_NAME]	;@0B8F8
	je	@@3	;@0B8FC
	mov	si, word ptr es:[si]	;@0B8FE
@@2:	or	si, si	;@0B901
	jne	@@1	;@0B903
	xor	ax, ax	;@0B905
@@3:	pop	si	;@0B907
	pop	bx	;@0B908
	ret	;@0B909
FIND_DUPLICATE_IMPORT:	push	bx	;@0B90A
	push	si	;@0B90B
	mov	si, word ptr ds:[IMPORT_LIST]	;@0B90C
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B910
	jmp	short @@2	;@0B914
@@1:	mov	ax, 40h	;@0B916
	mov	bx, word ptr es:[si+2]	;@0B919
	cmp	bx, word ptr ds:[IMPORT_INTERNAL_NAME]	;@0B91D
	je	@@3	;@0B921
	mov	si, word ptr es:[si]	;@0B923
@@2:	or	si, si	;@0B926
	jne	@@1	;@0B928
	xor	ax, ax	;@0B92A
@@3:	pop	si	;@0B92C
	pop	bx	;@0B92D
	ret	;@0B92E

; DEF_DEFAULTS: a Windows link without a .DEF file uses the defaults (a warning).
DEF_DEFAULTS:	push	ds	;@0B92F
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

; EXPORT_NON_PUBLIC: an export of a name that is not public.
EXPORT_NON_PUBLIC:	mov	di, word ptr ds:[EXPORT_LIST]	;@0B9FA
	mov	es, word ptr ds:[DEF_RECORD_POOL_SEG]	;@0B9FE
	jmp	@@6	;@0BA02
@@1:	mov	dl, byte ptr es:[di+8]	;@0BA05
	mov	bx, word ptr es:[di+4]	;@0BA09
	mov	cx, word ptr es:[di+2]	;@0BA0D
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
	mov	word ptr es:[di+4], bx	;@0BA65
	mov	word ptr es:[di+2], cx	;@0BA69
	or	byte ptr es:[di+8], 80h	;@0BA6D
	push	bx	;@0BA72
	and	bx, 3	;@0BA73
	shl	bx, 1	;@0BA76
	shl	bx, 1	;@0BA78
	shl	bx, 1	;@0BA7A
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@0BA7C
	pop	bx	;@0BA80
	test	byte ptr es:[bx+0Eh], 80h	;@0BA81
	jne	@@9	;@0BA86
	or	byte ptr es:[bx+0Eh], 81h	;@0BA88
	mov	bx, word ptr es:[bx+2]	;@0BA8D
	push	bx	;@0BA91
	and	bx, 3	;@0BA92
	shl	bx, 1	;@0BA95
	shl	bx, 1	;@0BA97
	shl	bx, 1	;@0BA99
	mov	es, word ptr [bx+MODULE_POOL_SEGMENTS]	;@0BA9B
	pop	bx	;@0BA9F
	cmp	word ptr es:[bx+0Ah], 1	;@0BAA0
	jne	@@4	;@0BAA5
	dec	word ptr es:[bx+0Ah]	;@0BAA7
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
	mov	word ptr es:[di+6], 0FFFFh	;@0BAE8
	jmp	@@5	;@0BAEE

; FORMAT: a small printf: format string and arguments into a buffer.
FORMAT:	pop	ax	;@0BAF0
	pop	dx	;@0BAF1
	push	bp	;@0BAF2
	mov	bp, sp	;@0BAF3
	sub	sp, 6	;@0BAF5
	push	ds	;@0BAF8
	mov	word ptr [bp-6], ax	;@0BAF9
	mov	word ptr [bp-4], dx	;@0BAFC
	mov	word ptr [bp-2], 0Ah	;@0BAFF
	les	di, dword ptr [bp+2]	;@0BB04
	lds	si, dword ptr [bp+6]	;@0BB07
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
	mov	si, word ptr [bp-2]	;@0BB27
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
	add	word ptr [bp-2], 4	;@0BB3B
	jmp	@@1	;@0BB3F
@@6:	push	ds	;@0BB41
	push	si	;@0BB42
	mov	si, word ptr [bp-2]	;@0BB43
	mov	si, word ptr [bp+si]	;@0BB46
	push	ds	;@0BB48
	push	es	;@0BB49
	pop	ds	;@0BB4A
	call	PUT_DECIMAL	;@0BB4B
	pop	ds	;@0BB4E
	pop	si	;@0BB4F
	pop	ds	;@0BB50
	add	word ptr [bp-2], 2	;@0BB51
	jmp	@@1	;@0BB55
@@7:	push	ds	;@0BB57
	push	si	;@0BB58
	mov	si, word ptr [bp-2]	;@0BB59
	mov	ax, word ptr [bp+si]	;@0BB5C
	push	ds	;@0BB5E
	push	es	;@0BB5F
	pop	ds	;@0BB60
	call	HEX_WORD	;@0BB61
	pop	ds	;@0BB64
	pop	si	;@0BB65
	pop	ds	;@0BB66
	add	word ptr [bp-2], 2	;@0BB67
	jmp	@@1	;@0BB6B
@@8:	mov	al, 0	;@0BB6D
	stosb	;@0BB6F
	mov	bx, word ptr [bp-6]	;@0BB70
	mov	cx, word ptr [bp-4]	;@0BB73
	mov	ax, word ptr [bp-2]	;@0BB76
	add	ax, bp	;@0BB79
	pop	ds	;@0BB7B
	mov	sp, bp	;@0BB7C
	pop	bp	;@0BB7E
	mov	sp, ax	;@0BB7F
	push	cx	;@0BB81
	push	bx	;@0BB82
	retf	;@0BB83

; MESSAGE_TEXT: the far address (DX:AX) of message number [bp+4] in TLDATA's table.
MESSAGE_TEXT:	push	bp	;@0BB84
	mov	bp, sp	;@0BB85
	push	es	;@0BB87
	push	bx	;@0BB88
	mov	dx, 0E7h	; TLDATA's selector	;@0BB89
	mov	ax, offset MESSAGE_TABLE	;@0BB8C
	mov	es, dx	;@0BB8F
	mov	bx, word ptr [bp+4]	;@0BB91
	shl	bx, 1	;@0BB94
	add	bx, ax	;@0BB96
	mov	ax, word ptr es:[bx]	;@0BB98
	pop	bx	;@0BB9B
	pop	es	;@0BB9C
	pop	bp	;@0BB9D
	ret	2	;@0BB9E

; FATAL, ERROR, WARNING: report message number [sp+2] (with its arguments after it) as
; "Fatal:", "Error:" or "Warning:"; an error sets the exit code to 1, and a fatal error
; ends the link.
FATAL:	mov	ax, 4	;@0BBA1
	jmp	short REPORT	;@0BBA4
ERROR:	mov	ax, 1	;@0BBA6
	jmp	short REPORT	;@0BBA9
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
	mov	word ptr [bp-6], ax	;@0BBBB
	mov	word ptr [bp-8], dx	;@0BBBE
	call	CONSOLE_ON	;@0BBC1
	cmp	word ptr [bp-6], 1	;@0BBC4
	jne	@@1	;@0BBC8
	mov	byte ptr ds:[EXIT_CODE], 1	;@0BBCA
	call	PUT_INLINE	;@0BBCF
	db	7, 'Error: '	;@0BBD2
	jmp	short @@3	;@0BBDA
@@1:	cmp	word ptr [bp-6], 0	;@0BBDC
	jne	@@2	;@0BBE0
	call	PUT_INLINE	;@0BBE2
	db	9, 'Warning: '	;@0BBE5
	jmp	short @@3	;@0BBEF
@@2:	call	PUT_INLINE	;@0BBF1
	db	7, 'Fatal: '	;@0BBF4
@@3:	mov	word ptr ds:[OUTPUT_POINTER], di	;@0BBFC
	mov	ax, word ptr [bp+2]	;@0BC00
	push	ax	;@0BC03
	call	MESSAGE_TEXT	;@0BC04
	mov	word ptr [bp-0Ch], ax	;@0BC07
	mov	word ptr [bp-0Ah], dx	;@0BC0A
	sub	sp, word ptr [bp+4]	;@0BC0D
	lea	si, [bp+6]	;@0BC10
	mov	di, sp	;@0BC13
	mov	ax, ss	;@0BC15
	mov	ds, ax	;@0BC17
	mov	es, ax	;@0BC19
	mov	cx, word ptr [bp+4]	;@0BC1B
	rep movsb	;@0BC1E
	mov	ds, word ptr cs:DATA_SEGMENT	;@0BC20
	push	word ptr [bp-0Ah]	;@0BC25
	push	word ptr [bp-0Ch]	;@0BC28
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
	cmp	word ptr [bp-6], 4	;@0BC6A
	jne	@@5	;@0BC6E
	call	FINISH	;@0BC70
@@5:	pop	di	;@0BC73
	pop	si	;@0BC74
	pop	bx	;@0BC75
	pop	ds	;@0BC76
	mov	dx, word ptr [bp-8]	;@0BC77
	mov	ax, word ptr [bp+4]	;@0BC7A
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
	mov	ax, 4C05h	;@0BCA0
	int	21h	;@0BCA3
	push	si	;@0BCA5
	xchg	ax, si	;@0BCA6
	xchg	ax, dx	;@0BCA7
	test	ax, ax	;@0BCA8
	je	@@6	;@0BCAA
	mul	bx	;@0BCAC
@@6:	jcxz	@@7	;@0BCAE
	xchg	ax, cx	;@0BCB0
	mul	si	;@0BCB1
	add	ax, cx	;@0BCB3
@@7:	xchg	ax, si	;@0BCB5
	mul	bx	;@0BCB6
	add	dx, si	;@0BCB8
	pop	si	;@0BCBA
	retf	;@0BCBB
	retf	;@0BCBC
	int	40h	;@0BCBD
	retf	;@0BCBF
SETJMP:	push	bp	;@0BCC0
	mov	bp, sp	;@0BCC1
	push	si	;@0BCC3
	push	di	;@0BCC4
	mov	dx, es	;@0BCC5
	mov	cx, di	;@0BCC7
	les	di, dword ptr [bp+6]	;@0BCC9
	cld	;@0BCCC
	lea	ax, [bp+6]	;@0BCCD
	stosw	;@0BCD0
	mov	ax, ss	;@0BCD1
	stosw	;@0BCD3
	pushf	;@0BCD4
	pop	ax	;@0BCD5
	stosw	;@0BCD6
	mov	ax, word ptr [bp+4]	;@0BCD7
	stosw	;@0BCDA
	mov	ax, word ptr [bp+2]	;@0BCDB
	stosw	;@0BCDE
	mov	ax, word ptr [bp]	;@0BCDF
	stosw	;@0BCE2
	mov	ax, cx	;@0BCE3
	stosw	;@0BCE5
	mov	ax, dx	;@0BCE6
	stosw	;@0BCE8
	mov	ax, si	;@0BCE9
	stosw	;@0BCEB
	mov	ax, ds	;@0BCEC
	stosw	;@0BCEE
	mov	es, dx	;@0BCEF
	xor	ax, ax	;@0BCF1
	pop	di	;@0BCF3
	pop	si	;@0BCF4
	pop	bp	;@0BCF5
	retf	4	;@0BCF6
LONGJMP:	push	bp	;@0BCF9
	mov	bp, sp	;@0BCFA
	push	si	;@0BCFC
	push	di	;@0BCFD
	mov	bx, word ptr [bp+6]	;@0BCFE
	cmp	bx, 1	;@0BD01
	adc	bx, 0	;@0BD04
	lds	si, dword ptr [bp+8]	;@0BD07
	cld	;@0BD0A
	lodsw	;@0BD0B
	mov	ss, word ptr [si]	;@0BD0C
	mov	sp, ax	;@0BD0E
	lodsw	;@0BD10
	lodsw	;@0BD11
	push	ax	;@0BD12
	lodsw	;@0BD13
	push	ax	;@0BD14
	lodsw	;@0BD15
	push	ax	;@0BD16
	lodsw	;@0BD17
	mov	bp, ax	;@0BD18
	lodsw	;@0BD1A
	mov	di, ax	;@0BD1B
	lodsw	;@0BD1D
	mov	es, ax	;@0BD1E
	lodsw	;@0BD20
	mov	ds, word ptr [si]	;@0BD21
	mov	si, ax	;@0BD23
	mov	ax, bx	;@0BD25
	iret	;@0BD27
	pop	di	;@0BD28
	pop	si	;@0BD29
	pop	bp	;@0BD2A
	retf	6	;@0BD2B
operator_name:	push	bp	;@0BD2E
	mov	bp, sp	;@0BD2F
	sub	sp, 4	;@0BD31
	mov	word ptr [bp-2], ds	;@0BD34
	mov	word ptr [bp-4], 4	;@0BD37
	jmp	short @@2	;@0BD3C
@@1:	add	word ptr [bp-4], 4	;@0BD3E
@@2:	les	bx, dword ptr [bp-4]	;@0BD42
	cmp	word ptr es:[bx], 0	;@0BD45
	je	@@3	;@0BD49
	push	ds	;@0BD4B
	les	bx, dword ptr [bp-4]	;@0BD4C
	push	word ptr es:[bx]	;@0BD4F
	push	word ptr [bp+6]	;@0BD52
	push	word ptr [bp+4]	;@0BD55
	call	far ptr PM_0CC28	;@0BD58
	or	ax, ax	;@0BD5D
	jne	@@1	;@0BD5F
@@3:	les	bx, dword ptr [bp-4]	;@0BD61
	cmp	word ptr es:[bx], 0	;@0BD64
	jne	@@4	;@0BD68
	push	ds	;@0BD6A
	mov	ax, 3D8h	;@0BD6B
	push	ax	;@0BD6E
	mov	ax, 1	;@0BD6F
	push	ax	;@0BD72
	call	far ptr PM_0BDF9	;@0BD73
@@4:	les	bx, dword ptr [bp-4]	;@0BD78
	mov	ax, word ptr es:[bx+2]	;@0BD7B
	jmp	short @@5	;@0BD7F
@@5:	mov	sp, bp	;@0BD81
	pop	bp	;@0BD83
	ret	4	;@0BD84
read_length:	push	bp	;@0BD87
	mov	bp, sp	;@0BD88
	sub	sp, 4	;@0BD8A
	push	si	;@0BD8D
	les	bx, dword ptr [bp+8]	;@0BD8E
	mov	ax, word ptr es:[bx+2]	;@0BD91
	mov	dx, word ptr es:[bx]	;@0BD95
	mov	word ptr [bp-2], ax	;@0BD98
	mov	word ptr [bp-4], dx	;@0BD9B
	xor	si, si	;@0BD9E
Y00000	ends

Y0BDA0	segment para public 'CODE'
	assume	cs:CGROUP
read_length_1:	mov	ax, si	;@0BDA0
	mov	dx, 0Ah	;@0BDA2
	imul	dx	;@0BDA5
	les	bx, dword ptr [bp-4]	;@0BDA7
	push	ax	;@0BDAA
	mov	al, byte ptr es:[bx]	;@0BDAB
	cbw	;@0BDAE
	pop	dx	;@0BDAF
	add	dx, ax	;@0BDB0
	add	dx, -30h	;@0BDB2
	mov	si, dx	;@0BDB5
	inc	word ptr [bp-4]	;@0BDB7
	les	bx, dword ptr [bp-4]	;@0BDBA
	mov	al, byte ptr es:[bx]	;@0BDBD
	cbw	;@0BDC0
	mov	bx, ax	;@0BDC1
	test	byte ptr [bx+273h], 2	;@0BDC3
	jne	read_length_1	;@0BDC8
	push	word ptr [bp-2]	;@0BDCA
	push	word ptr [bp-4]	;@0BDCD
	call	far ptr PM_0CC49	;@0BDD0
	cmp	ax, si	;@0BDD5
	jae	@@1	;@0BDD7
	push	ds	;@0BDD9
	mov	ax, 3D8h	;@0BDDA
	push	ax	;@0BDDD
	mov	ax, 1	;@0BDDE
	push	ax	;@0BDE1
	call	far ptr PM_0BDF9	;@0BDE2
@@1:	dec	word ptr [bp-4]	;@0BDE7
	push	word ptr [bp-2]	;@0BDEA
	push	word ptr [bp-4]	;@0BDED
	mov	ax, word ptr [bp-4]	;@0BDF0
	inc	ax	;@0BDF3
	push	word ptr [bp-2]	;@0BDF4
	push	ax	;@0BDF7
	push	si	;@0BDF8
	call	far ptr PM_0CD59	;@0BDF9
	les	bx, dword ptr [bp-4]	;@0BDFE
	mov	byte ptr es:[bx+si], 0	;@0BE01
	les	bx, dword ptr [bp+8]	;@0BE05
	mov	ax, word ptr [bp-2]	;@0BE08
	mov	dx, word ptr [bp-4]	;@0BE0B
	mov	word ptr es:[bx+2], ax	;@0BE0E
	mov	word ptr es:[bx], dx	;@0BE12
	les	bx, dword ptr [bp+4]	;@0BE15
	mov	word ptr es:[bx], si	;@0BE18
	pop	si	;@0BE1B
	mov	sp, bp	;@0BE1C
	pop	bp	;@0BE1E
	ret	8	;@0BE1F
decode_type:	push	bp	;@0BE22
	mov	bp, sp	;@0BE23
	sub	sp, 74h	;@0BE25
	push	si	;@0BE28
	push	di	;@0BE29
	les	bx, dword ptr [bp+10h]	;@0BE2A
	mov	ax, word ptr es:[bx+2]	;@0BE2D
	mov	dx, word ptr es:[bx]	;@0BE31
	mov	word ptr [bp-6], ax	;@0BE34
	mov	word ptr [bp-8], dx	;@0BE37
	les	bx, dword ptr [bp+0Ch]	;@0BE3A
	mov	ax, word ptr es:[bx+2]	;@0BE3D
	mov	dx, word ptr es:[bx]	;@0BE41
	mov	word ptr [bp-0Ah], ax	;@0BE44
	mov	word ptr [bp-0Ch], dx	;@0BE47
	mov	word ptr [bp-10h], 0	;@0BE4A
	mov	word ptr [bp-12h], 0	;@0BE4F
@@1:	les	bx, dword ptr [bp-8]	;@0BE54
	mov	al, byte ptr es:[bx]	;@0BE57
	cbw	;@0BE5A
	sub	ax, 75h	;@0BE5B
	mov	bx, ax	;@0BE5E
	cmp	bx, 5	;@0BE60
	ja	@@5	;@0BE63
	shl	bx, 1	;@0BE65
	jmp	word ptr cs:[bx+725h]	;@0BE67
	les	bx, dword ptr [bp-8]	;@0BE6C
	cmp	byte ptr es:[bx+1], 70h	;@0BE6F
	jne	@@2	;@0BE74
	mov	word ptr [bp-10h], ds	;@0BE76
	mov	word ptr [bp-12h], 1C5h	;@0BE79
	jmp	short @@4	;@0BE7E
@@2:	les	bx, dword ptr [bp-8]	;@0BE80
	cmp	byte ptr es:[bx+1], 72h	;@0BE83
	jne	@@3	;@0BE88
	mov	word ptr [bp-10h], ds	;@0BE8A
	mov	word ptr [bp-12h], 1CCh	;@0BE8D
	jmp	short @@4	;@0BE92
@@3:	mov	word ptr [bp-2], ds	;@0BE94
	mov	word ptr [bp-4], 1D3h	;@0BE97
@@4:	jmp	short @@6	;@0BE9C
	mov	word ptr [bp-2], ds	;@0BE9E
	mov	word ptr [bp-4], 1DDh	;@0BEA1
	jmp	short @@6	;@0BEA6
	mov	word ptr [bp-2], ds	;@0BEA8
	mov	word ptr [bp-4], 1DEh	;@0BEAB
	jmp	short @@6	;@0BEB0
	mov	word ptr [bp-2], ds	;@0BEB2
	mov	word ptr [bp-4], 1E5h	;@0BEB5
	jmp	short @@6	;@0BEBA
@@5:	jmp	short @@10	;@0BEBC
@@6:	inc	word ptr [bp-8]	;@0BEBE
	mov	ax, word ptr [bp-12h]	;@0BEC1
	or	ax, word ptr [bp-10h]	;@0BEC4
	jne	@@9	;@0BEC7
	push	word ptr [bp-2]	;@0BEC9
	push	word ptr [bp-4]	;@0BECC
	call	far ptr PM_0CC49	;@0BECF
	mov	word ptr [bp-0Eh], ax	;@0BED4
	les	bx, dword ptr [bp+8]	;@0BED7
	mov	ax, word ptr es:[bx]	;@0BEDA
	cmp	ax, word ptr [bp-0Eh]	;@0BEDD
	jb	@@7	;@0BEE0
	push	word ptr [bp-0Ah]	;@0BEE2
	push	word ptr [bp-0Ch]	;@0BEE5
	push	word ptr [bp-2]	;@0BEE8
	push	word ptr [bp-4]	;@0BEEB
	call	far ptr PM_0CCDA	;@0BEEE
	mov	ax, word ptr [bp-0Eh]	;@0BEF3
	add	word ptr [bp-0Ch], ax	;@0BEF6
	les	bx, dword ptr [bp+8]	;@0BEF9
	mov	ax, word ptr [bp-0Eh]	;@0BEFC
	sub	word ptr es:[bx], ax	;@0BEFF
	jmp	short @@8	;@0BF02
@@7:	les	bx, dword ptr [bp+8]	;@0BF04
	mov	word ptr es:[bx], 0	;@0BF07
@@8:	les	bx, dword ptr [bp-0Ch]	;@0BF0C
	mov	byte ptr es:[bx], 0	;@0BF0F
@@9:	jmp	@@1	;@0BF13
@@10:	les	bx, dword ptr [bp-8]	;@0BF16
	mov	al, byte ptr es:[bx]	;@0BF19
	cbw	;@0BF1C
	sub	ax, 63h	;@0BF1D
	mov	bx, ax	;@0BF20
	cmp	bx, 13h	;@0BF22
	ja	@@11	;@0BF25
	shl	bx, 1	;@0BF27
	jmp	word ptr cs:[bx+6FDh]	;@0BF29
	mov	word ptr [bp-2], ds	;@0BF2E
	mov	word ptr [bp-4], 1EFh	;@0BF31
	jmp	short @@12	;@0BF36
	mov	word ptr [bp-2], ds	;@0BF38
	mov	word ptr [bp-4], 1F4h	;@0BF3B
	jmp	short @@12	;@0BF40
	mov	word ptr [bp-2], ds	;@0BF42
	mov	word ptr [bp-4], 1F9h	;@0BF45
	jmp	short @@12	;@0BF4A
	mov	word ptr [bp-2], ds	;@0BF4C
	mov	word ptr [bp-4], 1FFh	;@0BF4F
	jmp	short @@12	;@0BF54
	mov	word ptr [bp-2], ds	;@0BF56
	mov	word ptr [bp-4], 203h	;@0BF59
	jmp	short @@12	;@0BF5E
	mov	word ptr [bp-2], ds	;@0BF60
	mov	word ptr [bp-4], 208h	;@0BF63
	jmp	short @@12	;@0BF68
	db	8Ch, 5Eh, 0FEh, 0C7h, 46h, 0FCh, 0Eh, 2, 0EBh, 16h, 8Ch, 5Eh, 0FEh	;@0BF6A
	db	0C7h, 46h, 0FCh, 15h, 2, 0EBh, 0Ch, 8Ch, 5Eh, 0FEh, 0C7h, 46h
	db	0FCh, 21h, 2, 0EBh, 2
@@11:	jmp	short @@15	;@0BF88
@@12:	push	word ptr [bp-2]	;@0BF8A
	push	word ptr [bp-4]	;@0BF8D
	call	far ptr PM_0CC49	;@0BF90
	mov	word ptr [bp-0Eh], ax	;@0BF95
	les	bx, dword ptr [bp+8]	;@0BF98
	mov	ax, word ptr es:[bx]	;@0BF9B
	cmp	ax, word ptr [bp-0Eh]	;@0BF9E
	jb	@@13	;@0BFA1
	push	word ptr [bp-0Ah]	;@0BFA3
	push	word ptr [bp-0Ch]	;@0BFA6
	push	word ptr [bp-2]	;@0BFA9
	push	word ptr [bp-4]	;@0BFAC
	call	far ptr PM_0CCDA	;@0BFAF
	mov	ax, word ptr [bp-0Eh]	;@0BFB4
	add	word ptr [bp-0Ch], ax	;@0BFB7
	les	bx, dword ptr [bp+8]	;@0BFBA
	mov	ax, word ptr [bp-0Eh]	;@0BFBD
	sub	word ptr es:[bx], ax	;@0BFC0
	jmp	short @@14	;@0BFC3
@@13:	les	bx, dword ptr [bp+8]	;@0BFC5
	mov	word ptr es:[bx], 0	;@0BFC8
@@14:	inc	word ptr [bp-8]	;@0BFCD
	jmp	@@57	;@0BFD0
@@15:	les	bx, dword ptr [bp-8]	;@0BFD3
	mov	al, byte ptr es:[bx]	;@0BFD6
	cbw	;@0BFD9
	mov	bx, ax	;@0BFDA
	test	byte ptr [bx+273h], 2	;@0BFDC
	je	@@18	;@0BFE1
	push	ss	;@0BFE3
	lea	ax, [bp-8]	;@0BFE4
	push	ax	;@0BFE7
	push	ss	;@0BFE8
	lea	ax, [bp-0Eh]	;@0BFE9
	push	ax	;@0BFEC
	call	read_length	;@0BFED
	les	bx, dword ptr [bp+8]	;@0BFF0
	mov	ax, word ptr es:[bx]	;@0BFF3
	cmp	ax, word ptr [bp-0Eh]	;@0BFF6
	jb	@@16	;@0BFF9
	push	word ptr [bp-0Ah]	;@0BFFB
	push	word ptr [bp-0Ch]	;@0BFFE
	push	word ptr [bp-6]	;@0C001
	push	word ptr [bp-8]	;@0C004
	call	far ptr PM_0CCDA	;@0C007
	mov	ax, word ptr [bp-0Eh]	;@0C00C
	add	word ptr [bp-0Ch], ax	;@0C00F
	les	bx, dword ptr [bp+8]	;@0C012
	mov	ax, word ptr [bp-0Eh]	;@0C015
	sub	word ptr es:[bx], ax	;@0C018
	jmp	short @@17	;@0C01B
@@16:	les	bx, dword ptr [bp+8]	;@0C01D
	mov	word ptr es:[bx], 0	;@0C020
@@17:	mov	ax, word ptr [bp-0Eh]	;@0C025
	inc	ax	;@0C028
	add	word ptr [bp-8], ax	;@0C029
	jmp	@@57	;@0C02C
@@18:	les	bx, dword ptr [bp-8]	;@0C02F
	cmp	byte ptr es:[bx], 70h	;@0C032
	je	@@19	;@0C036
	les	bx, dword ptr [bp-8]	;@0C038
	cmp	byte ptr es:[bx], 72h	;@0C03B
	je	@@19	;@0C03F
	les	bx, dword ptr [bp-8]	;@0C041
	cmp	byte ptr es:[bx], 6Dh	;@0C044
	je	@@19	;@0C048
	les	bx, dword ptr [bp-8]	;@0C04A
	cmp	byte ptr es:[bx], 6Eh	;@0C04D
	je	@@19	;@0C051
	jmp	@@39	;@0C053
@@19:	mov	word ptr [bp-14h], 0	;@0C056
	mov	ax, word ptr [bp-12h]	;@0C05B
	or	ax, word ptr [bp-10h]	;@0C05E
	jne	@@25	;@0C061
	les	bx, dword ptr [bp-8]	;@0C063
	cmp	byte ptr es:[bx], 72h	;@0C066
	je	@@20	;@0C06A
	les	bx, dword ptr [bp-8]	;@0C06C
	cmp	byte ptr es:[bx], 6Dh	;@0C06F
	jne	@@21	;@0C073
@@20:	mov	ax, 1	;@0C075
	jmp	short @@22	;@0C078
@@21:	xor	ax, ax	;@0C07A
@@22:	mov	word ptr [bp-14h], ax	;@0C07C
	les	bx, dword ptr [bp-8]	;@0C07F
	cmp	byte ptr es:[bx], 70h	;@0C082
	je	@@23	;@0C086
	les	bx, dword ptr [bp-8]	;@0C088
	cmp	byte ptr es:[bx], 72h	;@0C08B
	jne	@@24	;@0C08F
@@23:	mov	word ptr [bp-10h], ds	;@0C091
	mov	word ptr [bp-12h], 225h	;@0C094
	jmp	short @@25	;@0C099
@@24:	mov	word ptr [bp-10h], ds	;@0C09B
	mov	word ptr [bp-12h], 22Bh	;@0C09E
@@25:	inc	word ptr [bp-8]	;@0C0A3
	mov	ax, word ptr [bp-6]	;@0C0A6
	mov	dx, word ptr [bp-8]	;@0C0A9
	mov	word ptr [bp-18h], ax	;@0C0AC
	mov	word ptr [bp-1Ah], dx	;@0C0AF
	mov	al, 0	;@0C0B2
	mov	byte ptr [bp-16h], al	;@0C0B4
	mov	byte ptr [bp-15h], al	;@0C0B7
@@26:	les	bx, dword ptr [bp-1Ah]	;@0C0BA
	cmp	byte ptr es:[bx], 78h	;@0C0BD
	jne	@@27	;@0C0C1
	mov	byte ptr [bp-15h], 1	;@0C0C3
	jmp	short @@29	;@0C0C7
@@27:	les	bx, dword ptr [bp-1Ah]	;@0C0C9
	cmp	byte ptr es:[bx], 77h	;@0C0CC
	jne	@@28	;@0C0D0
	mov	byte ptr [bp-16h], 1	;@0C0D2
	jmp	short @@29	;@0C0D6
@@28:	jmp	short @@30	;@0C0D8
@@29:	inc	word ptr [bp-1Ah]	;@0C0DA
	jmp	@@26	;@0C0DD
@@30:	xor	di, di	;@0C0DF
	les	bx, dword ptr [bp-1Ah]	;@0C0E1
	cmp	byte ptr es:[bx], 71h	;@0C0E4
	jne	@@31	;@0C0E8
	inc	di	;@0C0EA
	inc	word ptr [bp-12h]	;@0C0EB
	mov	ax, word ptr [bp-18h]	;@0C0EE
	mov	dx, word ptr [bp-1Ah]	;@0C0F1
	mov	word ptr [bp-6], ax	;@0C0F4
	mov	word ptr [bp-8], dx	;@0C0F7
@@31:	push	ss	;@0C0FA
	lea	ax, [bp-8]	;@0C0FB
	push	ax	;@0C0FE
	push	ss	;@0C0FF
	lea	ax, [bp-0Ch]	;@0C100
	push	ax	;@0C103
	push	word ptr [bp+0Ah]	;@0C104
	push	word ptr [bp+8]	;@0C107
	push	word ptr [bp-10h]	;@0C10A
	push	word ptr [bp-12h]	;@0C10D
	call	decode_type	;@0C110
	or	di, di	;@0C113
	je	@@34	;@0C115
	cmp	byte ptr [bp-15h], 0	;@0C117
	je	@@32	;@0C11B
	les	bx, dword ptr [bp+8]	;@0C11D
	cmp	word ptr es:[bx], 6	;@0C120
	jbe	@@32	;@0C124
	push	word ptr [bp-0Ah]	;@0C126
	push	word ptr [bp-0Ch]	;@0C129
	push	ds	;@0C12C
	mov	ax, 230h	;@0C12D
	push	ax	;@0C130
	call	far ptr PM_0CCDA	;@0C131
	add	word ptr [bp-0Ch], 6	;@0C136
	les	bx, dword ptr [bp+8]	;@0C13A
	sub	word ptr es:[bx], 6	;@0C13D
@@32:	cmp	byte ptr [bp-16h], 0	;@0C141
	je	@@33	;@0C145
	les	bx, dword ptr [bp+8]	;@0C147
	cmp	word ptr es:[bx], 9	;@0C14A
	jbe	@@33	;@0C14E
	push	word ptr [bp-0Ah]	;@0C150
	push	word ptr [bp-0Ch]	;@0C153
	push	ds	;@0C156
	mov	ax, 237h	;@0C157
	push	ax	;@0C15A
	call	far ptr PM_0CCDA	;@0C15B
	add	word ptr [bp-0Ch], 9	;@0C160
	les	bx, dword ptr [bp+8]	;@0C164
	sub	word ptr es:[bx], 9	;@0C167
@@33:	jmp	short @@38	;@0C16B
@@34:	les	bx, dword ptr [bp-0Ch]	;@0C16D
	mov	al, byte ptr es:[bx-1]	;@0C170
	cbw	;@0C174
	mov	bx, ax	;@0C175
	mov	al, byte ptr [bx+273h]	;@0C177
	cbw	;@0C17B
	test	ax, 0Eh	;@0C17C
	jne	@@35	;@0C17F
	inc	word ptr [bp-12h]	;@0C181
@@35:	push	word ptr [bp-10h]	;@0C184
	push	word ptr [bp-12h]	;@0C187
	call	far ptr PM_0CC49	;@0C18A
	mov	si, ax	;@0C18F
	les	bx, dword ptr [bp+8]	;@0C191
	cmp	word ptr es:[bx], si	;@0C194
	jbe	@@38	;@0C197
	push	word ptr [bp-0Ah]	;@0C199
	push	word ptr [bp-0Ch]	;@0C19C
	push	word ptr [bp-10h]	;@0C19F
	push	word ptr [bp-12h]	;@0C1A2
	call	far ptr PM_0CCDA	;@0C1A5
	add	word ptr [bp-0Ch], si	;@0C1AA
	cmp	word ptr [bp-14h], 0	;@0C1AD
	je	@@36	;@0C1B1
	mov	al, 26h	;@0C1B3
	jmp	short @@37	;@0C1B5
@@36:	mov	al, 2Ah	;@0C1B7
@@37:	les	bx, dword ptr [bp-0Ch]	;@0C1B9
	mov	byte ptr es:[bx], al	;@0C1BC
	inc	word ptr [bp-0Ch]	;@0C1BF
	mov	ax, si	;@0C1C2
	inc	ax	;@0C1C4
	les	bx, dword ptr [bp+8]	;@0C1C5
	sub	word ptr es:[bx], ax	;@0C1C8
@@38:	jmp	@@57	;@0C1CB
@@39:	les	bx, dword ptr [bp-8]	;@0C1CE
	cmp	byte ptr es:[bx], 61h	;@0C1D1
	je	@@40	;@0C1D5
	jmp	@@50	;@0C1D7
@@40:	xor	si, si	;@0C1DA
@@41:	mov	byte ptr [bp+si-74h], 5Bh	;@0C1DC
	inc	si	;@0C1E0
	inc	word ptr [bp-8]	;@0C1E1
	les	bx, dword ptr [bp-8]	;@0C1E4
	cmp	byte ptr es:[bx], 30h	;@0C1E7
	jne	@@42	;@0C1EB
	inc	word ptr [bp-8]	;@0C1ED
@@42:	jmp	short @@44	;@0C1F0
@@43:	les	bx, dword ptr [bp-8]	;@0C1F2
	mov	al, byte ptr es:[bx]	;@0C1F5
	mov	byte ptr [bp+si-74h], al	;@0C1F8
	inc	word ptr [bp-8]	;@0C1FB
	inc	si	;@0C1FE
@@44:	les	bx, dword ptr [bp-8]	;@0C1FF
	cmp	byte ptr es:[bx], 0	;@0C202
	je	@@45	;@0C206
	les	bx, dword ptr [bp-8]	;@0C208
	cmp	byte ptr es:[bx], 24h	;@0C20B
	jne	@@43	;@0C20F
@@45:	les	bx, dword ptr [bp-8]	;@0C211
	cmp	byte ptr es:[bx], 0	;@0C214
	je	@@46	;@0C218
	inc	word ptr [bp-8]	;@0C21A
@@46:	mov	byte ptr [bp+si-74h], 5Dh	;@0C21D
	inc	si	;@0C221
	les	bx, dword ptr [bp-8]	;@0C222
	cmp	byte ptr es:[bx], 61h	;@0C225
	je	@@41	;@0C229
	mov	byte ptr [bp+si-74h], 0	;@0C22B
	push	ss	;@0C22F
	lea	ax, [bp-8]	;@0C230
	push	ax	;@0C233
	push	ss	;@0C234
	lea	ax, [bp-0Ch]	;@0C235
	push	ax	;@0C238
	push	word ptr [bp+0Ah]	;@0C239
	push	word ptr [bp+8]	;@0C23C
	xor	ax, ax	;@0C23F
	xor	dx, dx	;@0C241
	push	ax	;@0C243
	push	dx	;@0C244
	call	decode_type	;@0C245
	les	bx, dword ptr [bp+8]	;@0C248
	mov	ax, si	;@0C24B
	inc	ax	;@0C24D
	inc	ax	;@0C24E
	cmp	word ptr es:[bx], ax	;@0C24F
	jb	@@47	;@0C252
	push	word ptr [bp-0Ah]	;@0C254
	push	word ptr [bp-0Ch]	;@0C257
	push	ss	;@0C25A
	lea	ax, [bp-74h]	;@0C25B
	push	ax	;@0C25E
	call	far ptr PM_0CCDA	;@0C25F
	add	word ptr [bp-0Ch], si	;@0C264
	les	bx, dword ptr [bp+8]	;@0C267
	sub	word ptr es:[bx], si	;@0C26A
	jmp	short @@49	;@0C26D
@@47:	les	bx, dword ptr [bp+8]	;@0C26F
	cmp	word ptr es:[bx], 2	;@0C272
	jb	@@48	;@0C276
	les	bx, dword ptr [bp-0Ch]	;@0C278
	mov	byte ptr es:[bx], 5Bh	;@0C27B
	inc	word ptr [bp-0Ch]	;@0C27F
	les	bx, dword ptr [bp-0Ch]	;@0C282
	mov	byte ptr es:[bx], 5Dh	;@0C285
	inc	word ptr [bp-0Ch]	;@0C289
	les	bx, dword ptr [bp-0Ch]	;@0C28C
	mov	byte ptr es:[bx], 0	;@0C28F
	les	bx, dword ptr [bp+8]	;@0C293
	sub	word ptr es:[bx], 2	;@0C296
	jmp	short @@49	;@0C29A
@@48:	les	bx, dword ptr [bp+8]	;@0C29C
	mov	word ptr es:[bx], 0	;@0C29F
@@49:	jmp	@@57	;@0C2A4
@@50:	les	bx, dword ptr [bp-8]	;@0C2A7
	cmp	byte ptr es:[bx], 71h	;@0C2AA
	je	@@51	;@0C2AE
	jmp	@@56	;@0C2B0
@@51:	mov	ax, word ptr [bp-0Ah]	;@0C2B3
	mov	dx, word ptr [bp-0Ch]	;@0C2B6
	mov	word ptr [bp-14h], ax	;@0C2B9
	mov	word ptr [bp-16h], dx	;@0C2BC
	inc	word ptr [bp-8]	;@0C2BF
	les	bx, dword ptr [bp+8]	;@0C2C2
	cmp	word ptr es:[bx], 3	;@0C2C5
	jb	@@53	;@0C2C9
	les	bx, dword ptr [bp-0Ch]	;@0C2CB
	mov	byte ptr es:[bx], 28h	;@0C2CE
	inc	word ptr [bp-0Ch]	;@0C2D2
	mov	ax, word ptr [bp+4]	;@0C2D5
	or	ax, word ptr [bp+6]	;@0C2D8
	je	@@52	;@0C2DB
	push	word ptr [bp+6]	;@0C2DD
	push	word ptr [bp+4]	;@0C2E0
	call	far ptr PM_0CC49	;@0C2E3
	mov	si, ax	;@0C2E8
	les	bx, dword ptr [bp+8]	;@0C2EA
	mov	ax, si	;@0C2ED
	inc	ax	;@0C2EF
	inc	ax	;@0C2F0
	cmp	word ptr es:[bx], ax	;@0C2F1
	jb	@@52	;@0C2F4
	push	word ptr [bp-0Ah]	;@0C2F6
	push	word ptr [bp-0Ch]	;@0C2F9
	push	word ptr [bp+6]	;@0C2FC
	push	word ptr [bp+4]	;@0C2FF
	call	far ptr PM_0CCDA	;@0C302
	add	word ptr [bp-0Ch], si	;@0C307
	les	bx, dword ptr [bp+8]	;@0C30A
	sub	word ptr es:[bx], si	;@0C30D
@@52:	les	bx, dword ptr [bp-0Ch]	;@0C310
	mov	byte ptr es:[bx], 2Ah	;@0C313
	inc	word ptr [bp-0Ch]	;@0C317
	les	bx, dword ptr [bp-0Ch]	;@0C31A
	mov	byte ptr es:[bx], 29h	;@0C31D
	inc	word ptr [bp-0Ch]	;@0C321
	les	bx, dword ptr [bp+8]	;@0C324
	sub	word ptr es:[bx], 3	;@0C327
	les	bx, dword ptr [bp-0Ch]	;@0C32B
	mov	byte ptr es:[bx], 0	;@0C32E
	jmp	short @@54	;@0C332
@@53:	les	bx, dword ptr [bp+8]	;@0C334
	mov	word ptr es:[bx], 0	;@0C337
@@54:	push	ss	;@0C33C
	lea	ax, [bp-8]	;@0C33D
	push	ax	;@0C340
	push	ss	;@0C341
	lea	ax, [bp-0Ch]	;@0C342
	push	ax	;@0C345
	push	word ptr [bp+0Ah]	;@0C346
	push	word ptr [bp+8]	;@0C349
	call	decode_arguments	;@0C34C
	les	bx, dword ptr [bp-8]	;@0C34F
	cmp	byte ptr es:[bx], 24h	;@0C352
	jne	@@55	;@0C356
	inc	word ptr [bp-8]	;@0C358
	mov	ax, word ptr [bp-0Ah]	;@0C35B
	mov	dx, word ptr [bp-0Ch]	;@0C35E
	mov	word ptr [bp-18h], ax	;@0C361
	mov	word ptr [bp-1Ah], dx	;@0C364
	push	ss	;@0C367
	lea	ax, [bp-8]	;@0C368
	push	ax	;@0C36B
	push	ss	;@0C36C
	lea	ax, [bp-0Ch]	;@0C36D
	push	ax	;@0C370
	push	word ptr [bp+0Ah]	;@0C371
	push	word ptr [bp+8]	;@0C374
	xor	ax, ax	;@0C377
	xor	dx, dx	;@0C379
	push	ax	;@0C37B
	push	dx	;@0C37C
	call	decode_type	;@0C37D
	push	word ptr [bp-18h]	;@0C380
	push	word ptr [bp-1Ah]	;@0C383
	call	far ptr PM_0CC49	;@0C386
	mov	si, ax	;@0C38B
	cmp	si, 40h	;@0C38D
	jae	@@55	;@0C390
	push	ss	;@0C392
	lea	ax, [bp-5Ah]	;@0C393
	push	ax	;@0C396
	push	word ptr [bp-18h]	;@0C397
	push	word ptr [bp-1Ah]	;@0C39A
	call	far ptr PM_0CCDA	;@0C39D
	mov	ax, word ptr [bp-16h]	;@0C3A2
	add	ax, si	;@0C3A5
	push	word ptr [bp-14h]	;@0C3A7
	push	ax	;@0C3AA
	push	word ptr [bp-14h]	;@0C3AB
	push	word ptr [bp-16h]	;@0C3AE
	mov	ax, word ptr [bp-1Ah]	;@0C3B1
	xor	dx, dx	;@0C3B4
	sub	ax, word ptr [bp-16h]	;@0C3B6
	sbb	dx, 0	;@0C3B9
	push	ax	;@0C3BC
	call	far ptr PM_0CD59	;@0C3BD
	push	word ptr [bp-14h]	;@0C3C2
	push	word ptr [bp-16h]	;@0C3C5
	push	ss	;@0C3C8
	lea	ax, [bp-5Ah]	;@0C3C9
	push	ax	;@0C3CC
	push	si	;@0C3CD
	call	far ptr PM_0CD59	;@0C3CE
@@55:	jmp	short @@57	;@0C3D3
@@56:	les	bx, dword ptr [bp-8]	;@0C3D5
	cmp	byte ptr es:[bx], 0	;@0C3D8
	je	@@57	;@0C3DC
	push	ds	;@0C3DE
	mov	ax, 3D8h	;@0C3DF
	push	ax	;@0C3E2
	mov	ax, 1	;@0C3E3
	push	ax	;@0C3E6
	call	far ptr PM_0BDF9	;@0C3E7
@@57:	les	bx, dword ptr [bp-0Ch]	;@0C3EC
	mov	byte ptr es:[bx], 0	;@0C3EF
	les	bx, dword ptr [bp+10h]	;@0C3F3
	mov	ax, word ptr [bp-6]	;@0C3F6
	mov	dx, word ptr [bp-8]	;@0C3F9
	mov	word ptr es:[bx+2], ax	;@0C3FC
	mov	word ptr es:[bx], dx	;@0C400
	les	bx, dword ptr [bp+0Ch]	;@0C403
	mov	ax, word ptr [bp-0Ah]	;@0C406
	mov	dx, word ptr [bp-0Ch]	;@0C409
	mov	word ptr es:[bx+2], ax	;@0C40C
	mov	word ptr es:[bx], dx	;@0C410
	jmp	short @@58	;@0C413
@@58:	pop	di	;@0C415
	pop	si	;@0C416
	mov	sp, bp	;@0C417
	pop	bp	;@0C419
	ret	10h	;@0C41A
	db	18h, 2, 4Ah, 2, 5Eh, 2, 40h, 2, 54h, 2, 68h, 2, 2Ch, 2, 68h, 2	;@0C41D
	db	68h, 2, 36h, 2, 68h, 2, 68h, 2, 68h, 2, 68h, 2, 68h, 2, 68h, 2
	db	22h, 2, 68h, 2, 68h, 2, 0Eh, 2, 4Ch, 1, 9Ch, 1, 92h, 1, 88h, 1
	db	9Ch, 1, 7Eh, 1
decode_arguments:	push	bp	;@0C451
	mov	bp, sp	;@0C452
	sub	sp, 5Eh	;@0C454
	push	si	;@0C457
	push	di	;@0C458
	les	bx, dword ptr [bp+0Ch]	;@0C459
	mov	ax, word ptr es:[bx+2]	;@0C45C
	mov	dx, word ptr es:[bx]	;@0C460
	mov	word ptr [bp-2], ax	;@0C463
	mov	word ptr [bp-4], dx	;@0C466
	les	bx, dword ptr [bp+8]	;@0C469
	mov	ax, word ptr es:[bx+2]	;@0C46C
	mov	dx, word ptr es:[bx]	;@0C470
	mov	word ptr [bp-6], ax	;@0C473
	mov	word ptr [bp-8], dx	;@0C476
	les	bx, dword ptr [bp+4]	;@0C479
	mov	ax, word ptr es:[bx]	;@0C47C
	mov	word ptr [bp-0Ah], ax	;@0C47F
	xor	si, si	;@0C482
	mov	ax, word ptr ds:[3D4h]	;@0C484
	mov	word ptr [bp-0Eh], ax	;@0C487
	mov	ax, word ptr ds:[3D6h]	;@0C48A
	mov	word ptr [bp-10h], ax	;@0C48D
	cmp	word ptr [bp-0Ah], 0	;@0C490
	jbe	@@1	;@0C494
	les	bx, dword ptr [bp-8]	;@0C496
	mov	byte ptr es:[bx], 28h	;@0C499
	inc	word ptr [bp-8]	;@0C49D
	dec	word ptr [bp-0Ah]	;@0C4A0
	les	bx, dword ptr [bp-8]	;@0C4A3
	mov	byte ptr es:[bx], 0	;@0C4A6
@@1:	les	bx, dword ptr [bp-4]	;@0C4AA
	cmp	byte ptr es:[bx], 76h	;@0C4AD
	jne	@@2	;@0C4B1
	inc	word ptr [bp-4]	;@0C4B3
	jmp	@@16	;@0C4B6
@@2:	inc	si	;@0C4B9
	mov	bx, si	;@0C4BA
	shl	bx, 1	;@0C4BC
	lea	ax, [bp-5Eh]	;@0C4BE
	add	bx, ax	;@0C4C1
	mov	word ptr ss:[bx], 0	;@0C4C3
	les	bx, dword ptr [bp-4]	;@0C4C8
	cmp	byte ptr es:[bx], 74h	;@0C4CB
	je	@@3	;@0C4CF
	jmp	@@12	;@0C4D1
@@3:	inc	word ptr [bp-4]	;@0C4D4
	les	bx, dword ptr [bp-4]	;@0C4D7
	mov	al, byte ptr es:[bx]	;@0C4DA
	cbw	;@0C4DD
	mov	bx, ax	;@0C4DE
	test	byte ptr [bx+273h], 2	;@0C4E0
	je	@@4	;@0C4E5
	les	bx, dword ptr [bp-4]	;@0C4E7
	mov	al, byte ptr es:[bx]	;@0C4EA
	cbw	;@0C4ED
	add	ax, 0FFD0h	;@0C4EE
	mov	di, ax	;@0C4F1
	jmp	short @@6	;@0C4F3
@@4:	les	bx, dword ptr [bp-4]	;@0C4F5
	mov	al, byte ptr es:[bx]	;@0C4F8
	cbw	;@0C4FB
	mov	bx, ax	;@0C4FC
	test	byte ptr [bx+273h], 8	;@0C4FE
	je	@@5	;@0C503
	les	bx, dword ptr [bp-4]	;@0C505
	mov	al, byte ptr es:[bx]	;@0C508
	cbw	;@0C50B
	add	ax, 0FFA9h	;@0C50C
	mov	di, ax	;@0C50F
	jmp	short @@6	;@0C511
@@5:	push	ds	;@0C513
	mov	ax, 3D8h	;@0C514
	push	ax	;@0C517
	mov	ax, 1	;@0C518
	push	ax	;@0C51B
	call	far ptr PM_0BDF9	;@0C51C
@@6:	les	bx, dword ptr [bp-4]	;@0C521
	cmp	byte ptr es:[bx], 0	;@0C524
	je	@@7	;@0C528
	inc	word ptr [bp-4]	;@0C52A
@@7:	mov	bx, di	;@0C52D
	shl	bx, 1	;@0C52F
	lea	ax, [bp-5Eh]	;@0C531
	add	bx, ax	;@0C534
	cmp	word ptr ss:[bx], 0	;@0C536
	je	@@10	;@0C53A
	push	ss	;@0C53C
	mov	bx, di	;@0C53D
	shl	bx, 1	;@0C53F
	lea	ax, [bp-5Eh]	;@0C541
	add	bx, ax	;@0C544
	push	word ptr ss:[bx]	;@0C546
	call	far ptr PM_0CC49	;@0C549
	mov	word ptr [bp-0Ch], ax	;@0C54E
	mov	ax, word ptr [bp-0Ah]	;@0C551
	cmp	ax, word ptr [bp-0Ch]	;@0C554
	jb	@@8	;@0C557
	push	word ptr [bp-6]	;@0C559
	push	word ptr [bp-8]	;@0C55C
	push	ss	;@0C55F
	mov	bx, di	;@0C560
	shl	bx, 1	;@0C562
	lea	ax, [bp-5Eh]	;@0C564
	add	bx, ax	;@0C567
	push	word ptr ss:[bx]	;@0C569
	call	far ptr PM_0CCDA	;@0C56C
	mov	ax, word ptr [bp-0Ch]	;@0C571
	add	word ptr [bp-8], ax	;@0C574
	mov	ax, word ptr [bp-0Ch]	;@0C577
	sub	word ptr [bp-0Ah], ax	;@0C57A
	jmp	short @@9	;@0C57D
@@8:	mov	word ptr [bp-0Ah], 0	;@0C57F
@@9:	jmp	short @@11	;@0C584
@@10:	push	ds	;@0C586
	mov	ax, 3D8h	;@0C587
	push	ax	;@0C58A
	mov	ax, 1	;@0C58B
	push	ax	;@0C58E
	call	far ptr PM_0BDF9	;@0C58F
@@11:	jmp	short @@13	;@0C594
@@12:	mov	ax, word ptr [bp-6]	;@0C596
	mov	dx, word ptr [bp-8]	;@0C599
	mov	word ptr [bp-12h], ax	;@0C59C
	mov	word ptr [bp-14h], dx	;@0C59F
	push	ss	;@0C5A2
	lea	ax, [bp-4]	;@0C5A3
	push	ax	;@0C5A6
	push	ss	;@0C5A7
	lea	ax, [bp-8]	;@0C5A8
	push	ax	;@0C5AB
	push	ss	;@0C5AC
	lea	ax, [bp-0Ah]	;@0C5AD
	push	ax	;@0C5B0
	xor	ax, ax	;@0C5B1
	xor	dx, dx	;@0C5B3
	push	ax	;@0C5B5
	push	dx	;@0C5B6
	call	decode_type	;@0C5B7
	push	word ptr [bp-12h]	;@0C5BA
	push	word ptr [bp-14h]	;@0C5BD
	call	far ptr PM_0CC49	;@0C5C0
	inc	ax	;@0C5C5
	mov	word ptr [bp-16h], ax	;@0C5C6
	mov	ax, word ptr ds:[3D4h]	;@0C5C9
	cmp	ax, word ptr [bp-16h]	;@0C5CC
	jb	@@13	;@0C5CF
	mov	bx, si	;@0C5D1
	shl	bx, 1	;@0C5D3
	lea	ax, [bp-5Eh]	;@0C5D5
	add	bx, ax	;@0C5D8
	mov	ax, word ptr ds:[3D6h]	;@0C5DA
	mov	word ptr ss:[bx], ax	;@0C5DD
	push	ss	;@0C5E0
	push	word ptr ds:[3D6h]	;@0C5E1
	push	word ptr [bp-12h]	;@0C5E5
	push	word ptr [bp-14h]	;@0C5E8
	call	far ptr PM_0CCDA	;@0C5EB
	mov	ax, word ptr [bp-16h]	;@0C5F0
	add	word ptr ds:[3D6h], ax	;@0C5F3
	mov	ax, word ptr [bp-16h]	;@0C5F7
	sub	word ptr ds:[3D4h], ax	;@0C5FA
@@13:	les	bx, dword ptr [bp-4]	;@0C5FE
	mov	al, byte ptr es:[bx]	;@0C601
	cbw	;@0C604
	mov	bx, ax	;@0C605
	mov	al, byte ptr [bx+273h]	;@0C607
	cbw	;@0C60B
	test	ax, 0Eh	;@0C60C
	jne	@@14	;@0C60F
	jmp	short @@16	;@0C611
@@14:	cmp	word ptr [bp-0Ah], 0	;@0C613
	jbe	@@15	;@0C617
	les	bx, dword ptr [bp-8]	;@0C619
	mov	byte ptr es:[bx], 2Ch	;@0C61C
	inc	word ptr [bp-8]	;@0C620
	les	bx, dword ptr [bp-8]	;@0C623
	mov	byte ptr es:[bx], 0	;@0C626
	dec	word ptr [bp-0Ah]	;@0C62A
@@15:	jmp	@@2	;@0C62D
@@16:	cmp	word ptr [bp-0Ah], 0	;@0C630
	jbe	@@17	;@0C634
	les	bx, dword ptr [bp-8]	;@0C636
	mov	byte ptr es:[bx], 29h	;@0C639
	inc	word ptr [bp-8]	;@0C63D
	dec	word ptr [bp-0Ah]	;@0C640
@@17:	les	bx, dword ptr [bp-8]	;@0C643
	mov	byte ptr es:[bx], 0	;@0C646
	mov	ax, word ptr [bp-0Eh]	;@0C64A
	mov	word ptr ds:[3D4h], ax	;@0C64D
	mov	ax, word ptr [bp-10h]	;@0C650
	mov	word ptr ds:[3D6h], ax	;@0C653
	les	bx, dword ptr [bp+0Ch]	;@0C656
	mov	ax, word ptr [bp-2]	;@0C659
	mov	dx, word ptr [bp-4]	;@0C65C
	mov	word ptr es:[bx+2], ax	;@0C65F
	mov	word ptr es:[bx], dx	;@0C663
	les	bx, dword ptr [bp+8]	;@0C666
	mov	ax, word ptr [bp-6]	;@0C669
	mov	dx, word ptr [bp-8]	;@0C66C
	mov	word ptr es:[bx+2], ax	;@0C66F
	mov	word ptr es:[bx], dx	;@0C673
	les	bx, dword ptr [bp+4]	;@0C676
	mov	ax, word ptr [bp-0Ah]	;@0C679
	mov	word ptr es:[bx], ax	;@0C67C
	pop	di	;@0C67F
	pop	si	;@0C680
	mov	sp, bp	;@0C681
	pop	bp	;@0C683
	ret	0Ch	;@0C684
UNMANGLE:	push	bp	;@0C687
	mov	bp, sp	;@0C688
	sub	sp, 0D6h	;@0C68A
	push	si	;@0C68E
	push	di	;@0C68F
	mov	di, word ptr [bp+10h]	;@0C690
	mov	ax, word ptr [bp+16h]	;@0C693
	or	ax, word ptr [bp+18h]	;@0C696
	jne	@@1	;@0C699
	xor	ax, ax	;@0C69B
	jmp	@@56	;@0C69D
@@1:	les	bx, dword ptr [bp+16h]	;@0C6A0
	cmp	byte ptr es:[bx], 40h	;@0C6A3
	je	@@2	;@0C6A7
	push	word ptr [bp+14h]	;@0C6A9
	push	word ptr [bp+12h]	;@0C6AC
	push	word ptr [bp+18h]	;@0C6AF
	push	word ptr [bp+16h]	;@0C6B2
	call	far ptr PM_0CCDA	;@0C6B5
	xor	ax, ax	;@0C6BA
	jmp	@@56	;@0C6BC
@@2:	push	ss	;@0C6BF
	lea	ax, [bp-0D6h]	;@0C6C0
	push	ax	;@0C6C4
	push	word ptr [bp+18h]	;@0C6C5
	push	word ptr [bp+16h]	;@0C6C8
	mov	ax, 3Eh	;@0C6CB
	push	ax	;@0C6CE
	call	far ptr PM_0CD05	;@0C6CF
	mov	byte ptr [bp-98h], 0	;@0C6D4
	lea	ax, [bp-0D5h]	;@0C6D9
	mov	word ptr [bp-2], ss	;@0C6DD
	mov	word ptr [bp-4], ax	;@0C6E0
	jmp	short @@5	;@0C6E3
@@3:	les	bx, dword ptr [bp-4]	;@0C6E5
	cmp	byte ptr es:[bx], 61h	;@0C6E8
	jl	@@4	;@0C6EC
	les	bx, dword ptr [bp-4]	;@0C6EE
	cmp	byte ptr es:[bx], 7Ah	;@0C6F1
	jg	@@4	;@0C6F5
	jmp	short @@8	;@0C6F7
@@4:	inc	word ptr [bp-4]	;@0C6F9
@@5:	les	bx, dword ptr [bp-4]	;@0C6FC
	cmp	byte ptr es:[bx], 0	;@0C6FF
	jne	@@3	;@0C703
	lea	ax, [bp-0D5h]	;@0C705
	mov	word ptr [bp-2], ss	;@0C709
	mov	word ptr [bp-4], ax	;@0C70C
	jmp	short @@7	;@0C70F
@@6:	les	bx, dword ptr [bp-4]	;@0C711
	mov	al, byte ptr es:[bx]	;@0C714
	cbw	;@0C717
	push	ax	;@0C718
	call	far ptr PM_0CC64	;@0C719
	les	bx, dword ptr [bp-4]	;@0C71E
	mov	byte ptr es:[bx], al	;@0C721
	inc	word ptr [bp-4]	;@0C724
@@7:	les	bx, dword ptr [bp-4]	;@0C727
	cmp	byte ptr es:[bx], 0	;@0C72A
	jne	@@6	;@0C72E
@@8:	lea	ax, [bp-0D5h]	;@0C730
	mov	word ptr [bp-2], ss	;@0C734
	mov	word ptr [bp-4], ax	;@0C737
	les	bx, dword ptr [bp-4]	;@0C73A
	cmp	byte ptr es:[bx], 24h	;@0C73D
	jne	@@10	;@0C741
	les	bx, dword ptr [bp-4]	;@0C743
	cmp	byte ptr es:[bx+1], 62h	;@0C746
	je	@@9	;@0C74B
	les	bx, dword ptr [bp-4]	;@0C74D
	cmp	byte ptr es:[bx+1], 6Fh	;@0C750
	jne	@@10	;@0C755
@@9:	add	word ptr [bp-4], 3	;@0C757
@@10:	jmp	short @@12	;@0C75B
@@11:	inc	word ptr [bp-4]	;@0C75D
@@12:	les	bx, dword ptr [bp-4]	;@0C760
	cmp	byte ptr es:[bx], 0	;@0C763
	je	@@13	;@0C767
	les	bx, dword ptr [bp-4]	;@0C769
	cmp	byte ptr es:[bx], 40h	;@0C76C
	je	@@13	;@0C770
	les	bx, dword ptr [bp-4]	;@0C772
	cmp	byte ptr es:[bx], 24h	;@0C775
	jne	@@11	;@0C779
@@13:	les	bx, dword ptr [bp-4]	;@0C77B
	cmp	byte ptr es:[bx], 0	;@0C77E
	jne	@@16	;@0C782
	mov	ax, word ptr [bp+12h]	;@0C784
	or	ax, word ptr [bp+14h]	;@0C787
	je	@@14	;@0C78A
	push	word ptr [bp+14h]	;@0C78C
	push	word ptr [bp+12h]	;@0C78F
	push	word ptr [bp+18h]	;@0C792
	push	word ptr [bp+16h]	;@0C795
	call	far ptr PM_0CCDA	;@0C798
@@14:	mov	ax, word ptr [bp+8]	;@0C79D
	or	ax, word ptr [bp+0Ah]	;@0C7A0
	je	@@15	;@0C7A3
	push	word ptr [bp+0Ah]	;@0C7A5
	push	word ptr [bp+8]	;@0C7A8
	push	word ptr [bp+18h]	;@0C7AB
	push	word ptr [bp+16h]	;@0C7AE
	call	far ptr PM_0CCDA	;@0C7B1
@@15:	xor	ax, ax	;@0C7B6
	jmp	@@56	;@0C7B8
@@16:	les	bx, dword ptr [bp-4]	;@0C7BB
	cmp	byte ptr es:[bx], 40h	;@0C7BE
	je	@@17	;@0C7C2
	jmp	@@26	;@0C7C4
@@17:	les	bx, dword ptr [bp-4]	;@0C7C7
	mov	byte ptr es:[bx], 0	;@0C7CA
	inc	word ptr [bp-4]	;@0C7CE
	lea	ax, [bp-0D5h]	;@0C7D1
	mov	word ptr [bp-0Eh], ss	;@0C7D5
	mov	word ptr [bp-10h], ax	;@0C7D8
	jmp	short @@19	;@0C7DB
@@18:	inc	word ptr [bp-4]	;@0C7DD
@@19:	les	bx, dword ptr [bp-4]	;@0C7E0
	mov	al, byte ptr es:[bx]	;@0C7E3
	cbw	;@0C7E6
	mov	bx, ax	;@0C7E7
	mov	al, byte ptr [bx+273h]	;@0C7E9
	cbw	;@0C7ED
	test	ax, 2	;@0C7EE
	jne	@@18	;@0C7F1
	mov	ax, word ptr [bp-2]	;@0C7F3
	mov	dx, word ptr [bp-4]	;@0C7F6
	mov	word ptr [bp-0Ah], ax	;@0C7F9
	mov	word ptr [bp-0Ch], dx	;@0C7FC
	les	bx, dword ptr [bp-4]	;@0C7FF
	cmp	byte ptr es:[bx], 24h	;@0C802
	jne	@@21	;@0C806
	les	bx, dword ptr [bp-4]	;@0C808
	cmp	byte ptr es:[bx+1], 62h	;@0C80B
	je	@@20	;@0C810
	les	bx, dword ptr [bp-4]	;@0C812
	cmp	byte ptr es:[bx+1], 6Fh	;@0C815
	jne	@@21	;@0C81A
@@20:	add	word ptr [bp-4], 3	;@0C81C
@@21:	jmp	short @@23	;@0C820
@@22:	inc	word ptr [bp-4]	;@0C822
@@23:	les	bx, dword ptr [bp-4]	;@0C825
	cmp	byte ptr es:[bx], 0	;@0C828
	je	@@24	;@0C82C
	les	bx, dword ptr [bp-4]	;@0C82E
	cmp	byte ptr es:[bx], 24h	;@0C831
	jne	@@22	;@0C835
@@24:	les	bx, dword ptr [bp-4]	;@0C837
	cmp	byte ptr es:[bx], 0	;@0C83A
	jne	@@25	;@0C83E
	mov	si, 6	;@0C840
	jmp	short @@34	;@0C843
@@25:	jmp	short @@27	;@0C845
@@26:	mov	word ptr [bp-0Eh], 0	;@0C847
	mov	word ptr [bp-10h], 0	;@0C84C
	lea	ax, [bp-0D5h]	;@0C851
	mov	word ptr [bp-0Ah], ss	;@0C855
	mov	word ptr [bp-0Ch], ax	;@0C858
@@27:	les	bx, dword ptr [bp-4]	;@0C85B
	mov	byte ptr es:[bx], 0	;@0C85E
	inc	word ptr [bp-4]	;@0C862
	les	bx, dword ptr [bp-0Ch]	;@0C865
	cmp	byte ptr es:[bx], 24h	;@0C868
	jne	@@33	;@0C86C
	add	word ptr [bp-0Ch], 2	;@0C86E
	les	bx, dword ptr [bp-0Ch]	;@0C872
	cmp	byte ptr es:[bx-1], 62h	;@0C875
	jne	@@31	;@0C87A
	push	word ptr [bp-0Ah]	;@0C87C
	push	word ptr [bp-0Ch]	;@0C87F
	push	ds	;@0C882
	mov	ax, 241h	;@0C883
	push	ax	;@0C886
	call	far ptr PM_0CC28	;@0C887
	or	ax, ax	;@0C88C
	jne	@@28	;@0C88E
	mov	si, 2	;@0C890
	jmp	short @@30	;@0C893
@@28:	push	word ptr [bp-0Ah]	;@0C895
	push	word ptr [bp-0Ch]	;@0C898
	push	ds	;@0C89B
	mov	ax, 245h	;@0C89C
	push	ax	;@0C89F
	call	far ptr PM_0CC28	;@0C8A0
	or	ax, ax	;@0C8A5
	jne	@@29	;@0C8A7
	mov	si, 3	;@0C8A9
	jmp	short @@30	;@0C8AC
@@29:	mov	si, 4	;@0C8AE
@@30:	jmp	short @@32	;@0C8B1
@@31:	mov	si, 5	;@0C8B3
@@32:	jmp	short @@34	;@0C8B6
@@33:	mov	si, 1	;@0C8B8
@@34:	mov	ax, word ptr [bp+0Ch]	;@0C8BB
	or	ax, word ptr [bp+0Eh]	;@0C8BE
	je	@@35	;@0C8C1
	push	word ptr [bp+0Eh]	;@0C8C3
	push	word ptr [bp+0Ch]	;@0C8C6
	push	word ptr [bp-0Eh]	;@0C8C9
	push	word ptr [bp-10h]	;@0C8CC
	call	far ptr PM_0CCDA	;@0C8CF
@@35:	mov	ax, word ptr [bp+8]	;@0C8D4
	or	ax, word ptr [bp+0Ah]	;@0C8D7
	je	@@37	;@0C8DA
	mov	ax, word ptr [bp+12h]	;@0C8DC
	or	ax, word ptr [bp+14h]	;@0C8DF
	jne	@@36	;@0C8E2
	mov	ax, word ptr [bp+0Ah]	;@0C8E4
	mov	dx, word ptr [bp+8]	;@0C8E7
	mov	word ptr [bp-6], ax	;@0C8EA
	mov	word ptr [bp-8], dx	;@0C8ED
	mov	word ptr [bp+6], 0	;@0C8F0
	jmp	@@41	;@0C8F5
@@36:	push	word ptr [bp+0Ah]	;@0C8F8
	push	word ptr [bp+8]	;@0C8FB
	push	word ptr [bp-0Ah]	;@0C8FE
	push	word ptr [bp-0Ch]	;@0C901
	call	far ptr PM_0CCDA	;@0C904
@@37:	mov	ax, word ptr [bp+12h]	;@0C909
	or	ax, word ptr [bp+14h]	;@0C90C
	jne	@@38	;@0C90F
	mov	ax, si	;@0C911
	jmp	@@56	;@0C913
@@38:	mov	ax, word ptr [bp+14h]	;@0C916
	mov	dx, word ptr [bp+12h]	;@0C919
	mov	word ptr [bp-6], ax	;@0C91C
	mov	word ptr [bp-8], dx	;@0C91F
	mov	ax, di	;@0C922
	dec	ax	;@0C924
	mov	word ptr [bp-14h], ax	;@0C925
	push	ds	;@0C928
	mov	ax, 3D8h	;@0C929
	push	ax	;@0C92C
	call	far ptr PM_0BDC0	;@0C92D
	or	ax, ax	;@0C932
	je	@@40	;@0C934
@@39:	mov	ax, di	;@0C936
	sub	ax, 4	;@0C938
	les	bx, dword ptr [bp+12h]	;@0C93B
	add	bx, ax	;@0C93E
	mov	byte ptr es:[bx], 0	;@0C940
	push	word ptr [bp-6]	;@0C944
	push	word ptr [bp-8]	;@0C947
	push	ds	;@0C94A
	mov	ax, 249h	;@0C94B
	push	ax	;@0C94E
	call	far ptr PM_0CDAE	;@0C94F
	mov	ax, si	;@0C954
	jmp	@@56	;@0C956
@@40:	lea	ax, [bp-96h]	;@0C959
	mov	word ptr ds:[3D6h], ax	;@0C95D
	mov	word ptr ds:[3D4h], 80h	;@0C960
	mov	ax, word ptr [bp-10h]	;@0C966
	or	ax, word ptr [bp-0Eh]	;@0C969
	je	@@41	;@0C96C
	push	word ptr [bp-0Eh]	;@0C96E
	push	word ptr [bp-10h]	;@0C971
	call	far ptr PM_0CC49	;@0C974
	mov	word ptr [bp-12h], ax	;@0C979
	push	word ptr [bp-6]	;@0C97C
	push	word ptr [bp-8]	;@0C97F
	push	word ptr [bp-0Eh]	;@0C982
	push	word ptr [bp-10h]	;@0C985
	call	far ptr PM_0CCDA	;@0C988
	mov	ax, word ptr [bp-12h]	;@0C98D
	add	word ptr [bp-8], ax	;@0C990
	les	bx, dword ptr [bp-8]	;@0C993
	mov	byte ptr es:[bx], 3Ah	;@0C996
	inc	word ptr [bp-8]	;@0C99A
	les	bx, dword ptr [bp-8]	;@0C99D
	mov	byte ptr es:[bx], 3Ah	;@0C9A0
	inc	word ptr [bp-8]	;@0C9A4
	mov	ax, word ptr [bp-12h]	;@0C9A7
	inc	ax	;@0C9AA
	inc	ax	;@0C9AB
	sub	word ptr [bp-14h], ax	;@0C9AC
@@41:	mov	bx, si	;@0C9AF
	dec	bx	;@0C9B1
	cmp	bx, 5	;@0C9B2
	jbe	@@42	;@0C9B5
	jmp	@@43	;@0C9B7
@@42:	shl	bx, 1	;@0C9BA
	jmp	word ptr cs:[bx+0DFCh]	;@0C9BC
	les	bx, dword ptr [bp-8]	;@0C9C1
	mov	byte ptr es:[bx], 7Eh	;@0C9C4
	inc	word ptr [bp-8]	;@0C9C8
	push	word ptr [bp-6]	;@0C9CB
	push	word ptr [bp-8]	;@0C9CE
	push	word ptr [bp-0Eh]	;@0C9D1
	push	word ptr [bp-10h]	;@0C9D4
	call	far ptr PM_0CCDA	;@0C9D7
	jmp	short @@43	;@0C9DC
	push	word ptr [bp-6]	;@0C9DE
	push	word ptr [bp-8]	;@0C9E1
	push	ds	;@0C9E4
	mov	ax, 24Dh	;@0C9E5
	push	ax	;@0C9E8
	call	far ptr PM_0CCDA	;@0C9E9
	add	word ptr [bp-8], 9	;@0C9EE
	push	word ptr [bp-6]	;@0C9F2
	push	word ptr [bp-8]	;@0C9F5
	push	ds	;@0C9F8
	push	word ptr [bp-0Ah]	;@0C9F9
	push	word ptr [bp-0Ch]	;@0C9FC
	call	operator_name	;@0C9FF
	push	ax	;@0CA02
	call	far ptr PM_0CCDA	;@0CA03
	jmp	short @@43	;@0CA08
	push	word ptr [bp-6]	;@0CA0A
	push	word ptr [bp-8]	;@0CA0D
	push	ds	;@0CA10
	mov	ax, 257h	;@0CA11
	push	ax	;@0CA14
	call	far ptr PM_0CCDA	;@0CA15
	add	word ptr [bp-8], 9	;@0CA1A
	sub	word ptr [bp-14h], 9	;@0CA1E
	push	ss	;@0CA22
	lea	ax, [bp-0Ch]	;@0CA23
	push	ax	;@0CA26
	push	ss	;@0CA27
	lea	ax, [bp-8]	;@0CA28
	push	ax	;@0CA2B
	push	ss	;@0CA2C
	lea	ax, [bp-14h]	;@0CA2D
	push	ax	;@0CA30
	xor	ax, ax	;@0CA31
	xor	dx, dx	;@0CA33
	push	ax	;@0CA35
	push	dx	;@0CA36
	call	decode_type	;@0CA37
	mov	si, 5	;@0CA3A
	jmp	short @@43	;@0CA3D
	push	word ptr [bp-6]	;@0CA3F
	push	word ptr [bp-8]	;@0CA42
	push	word ptr [bp-0Ah]	;@0CA45
	push	word ptr [bp-0Ch]	;@0CA48
	call	far ptr PM_0CCDA	;@0CA4B
	jmp	short @@43	;@0CA50
@@43:	cmp	word ptr [bp+6], 0	;@0CA52
	jne	@@44	;@0CA56
	mov	ax, si	;@0CA58
	jmp	@@56	;@0CA5A
@@44:	push	word ptr [bp-6]	;@0CA5D
	push	word ptr [bp-8]	;@0CA60
	call	far ptr PM_0CC49	;@0CA63
	add	word ptr [bp-8], ax	;@0CA68
	mov	ax, word ptr [bp+12h]	;@0CA6B
	add	ax, di	;@0CA6E
	xor	dx, dx	;@0CA70
	sub	ax, word ptr [bp-8]	;@0CA72
	sbb	dx, 0	;@0CA75
	dec	ax	;@0CA78
	mov	word ptr [bp-14h], ax	;@0CA79
	cmp	word ptr [bp-14h], 0	;@0CA7C
	jae	@@45	;@0CA80
	mov	word ptr [bp-14h], 0	;@0CA82
@@45:	mov	al, 0	;@0CA87
	mov	byte ptr [bp-16h], al	;@0CA89
	mov	byte ptr [bp-15h], al	;@0CA8C
@@46:	les	bx, dword ptr [bp-4]	;@0CA8F
	cmp	byte ptr es:[bx], 78h	;@0CA92
	jne	@@47	;@0CA96
	mov	byte ptr [bp-15h], 1	;@0CA98
	jmp	short @@49	;@0CA9C
@@47:	les	bx, dword ptr [bp-4]	;@0CA9E
	cmp	byte ptr es:[bx], 77h	;@0CAA1
	jne	@@48	;@0CAA5
	mov	byte ptr [bp-16h], 1	;@0CAA7
	jmp	short @@49	;@0CAAB
@@48:	jmp	short @@50	;@0CAAD
@@49:	inc	word ptr [bp-4]	;@0CAAF
	jmp	@@46	;@0CAB2
@@50:	les	bx, dword ptr [bp-4]	;@0CAB4
	cmp	byte ptr es:[bx], 71h	;@0CAB7
	jne	@@51	;@0CABB
	inc	word ptr [bp-4]	;@0CABD
	push	ss	;@0CAC0
	lea	ax, [bp-4]	;@0CAC1
	push	ax	;@0CAC4
	push	ss	;@0CAC5
	lea	ax, [bp-8]	;@0CAC6
	push	ax	;@0CAC9
	push	ss	;@0CACA
	lea	ax, [bp-14h]	;@0CACB
	push	ax	;@0CACE
	call	decode_arguments	;@0CACF
@@51:	cmp	byte ptr [bp-15h], 0	;@0CAD2
	je	@@53	;@0CAD6
	cmp	word ptr [bp-14h], 6	;@0CAD8
	jae	@@52	;@0CADC
	jmp	@@39	;@0CADE
@@52:	push	word ptr [bp-6]	;@0CAE1
	push	word ptr [bp-8]	;@0CAE4
	push	ds	;@0CAE7
	mov	ax, 261h	;@0CAE8
	push	ax	;@0CAEB
	call	far ptr PM_0CDAE	;@0CAEC
@@53:	cmp	byte ptr [bp-16h], 0	;@0CAF1
	je	@@55	;@0CAF5
	cmp	word ptr [bp-14h], 9	;@0CAF7
	jae	@@54	;@0CAFB
	jmp	@@39	;@0CAFD
@@54:	push	word ptr [bp-6]	;@0CB00
	push	word ptr [bp-8]	;@0CB03
	push	ds	;@0CB06
	mov	ax, 268h	;@0CB07
	push	ax	;@0CB0A
	call	far ptr PM_0CDAE	;@0CB0B
@@55:	mov	ax, si	;@0CB10
	jmp	short @@56	;@0CB12
@@56:	pop	di	;@0CB14
	pop	si	;@0CB15
	mov	sp, bp	;@0CB16
	pop	bp	;@0CB18
	retf	14h	;@0CB19
	db	1Fh, 0Dh, 0ABh, 0Ch, 0A1h, 0Ch, 0BEh, 0Ch, 0EAh, 0Ch, 1Fh, 0Dh	;@0CB1C
COMPARE_NAME:	push	bp	;@0CB28
	mov	bp, sp	;@0CB29
	push	si	;@0CB2B
	push	di	;@0CB2C
	cld	;@0CB2D
	push	ds	;@0CB2E
	les	di, dword ptr [bp+6]	;@0CB2F
	lds	si, dword ptr [bp+0Ah]	;@0CB32
@@1:	lodsb	;@0CB35
	scasb	;@0CB36
	jne	@@2	;@0CB37
	or	al, al	;@0CB39
	jne	@@1	;@0CB3B
@@2:	sub	al, byte ptr es:[di-1]	;@0CB3D
	cbw	;@0CB41
	pop	ds	;@0CB42
	pop	di	;@0CB43
	pop	si	;@0CB44
	pop	bp	;@0CB45
	retf	8	;@0CB46
STRING_LENGTH:	push	bp	;@0CB49
	mov	bp, sp	;@0CB4A
	push	si	;@0CB4C
	push	di	;@0CB4D
	les	di, dword ptr [bp+6]	;@0CB4E
	mov	al, 0	;@0CB51
	mov	cx, 0FFFFh	;@0CB53
	cld	;@0CB56
	repne scasb	;@0CB57
	mov	ax, cx	;@0CB59
	not	ax	;@0CB5B
	dec	ax	;@0CB5D
	pop	di	;@0CB5E
	pop	si	;@0CB5F
	pop	bp	;@0CB60
	retf	4	;@0CB61
	push	bp	;@0CB64
	mov	bp, sp	;@0CB65
	mov	al, byte ptr [bp+6]	;@0CB67
	mov	ah, 0	;@0CB6A
	mov	bx, ax	;@0CB6C
	test	byte ptr [bx+273h], 4	;@0CB6E
	je	@@1	;@0CB73
	mov	al, byte ptr [bp+6]	;@0CB75
	mov	ah, 0	;@0CB78
	add	ax, 20h	;@0CB7A
	jmp	short @@2	;@0CB7D
@@1:	mov	al, byte ptr [bp+6]	;@0CB7F
	mov	ah, 0	;@0CB82
@@2:	pop	bp	;@0CB84
	retf	2	;@0CB85
	push	bp	;@0CB88
	mov	bp, sp	;@0CB89
	mov	al, byte ptr [bp+6]	;@0CB8B
	mov	ah, 0	;@0CB8E
	mov	bx, ax	;@0CB90
	test	byte ptr [bx+273h], 8	;@0CB92
	je	@@3	;@0CB97
	mov	al, byte ptr [bp+6]	;@0CB99
	mov	ah, 0	;@0CB9C
	add	ax, 0FFE0h	;@0CB9E
	jmp	short @@4	;@0CBA1
@@3:	mov	al, byte ptr [bp+6]	;@0CBA3
	mov	ah, 0	;@0CBA6
@@4:	pop	bp	;@0CBA8
	retf	2	;@0CBA9
RTL_MEMSET:	push	bp	;@0CBAC
	mov	bp, sp	;@0CBAD
	push	si	;@0CBAF
	push	di	;@0CBB0
	les	di, dword ptr [bp+0Ah]	;@0CBB1
	mov	cx, word ptr [bp+6]	;@0CBB4
	mov	al, byte ptr [bp+8]	;@0CBB7
	mov	ah, al	;@0CBBA
	cld	;@0CBBC
	test	di, 1	;@0CBBD
	je	@@1	;@0CBC1
	jcxz	@@2	;@0CBC3
	stosb	;@0CBC5
	dec	cx	;@0CBC6
@@1:	shr	cx, 1	;@0CBC7
	rep stosw	;@0CBC9
	jae	@@2	;@0CBCB
	stosb	;@0CBCD
@@2:	mov	dx, word ptr [bp+0Ch]	;@0CBCE
	mov	ax, word ptr [bp+0Ah]	;@0CBD1
	pop	di	;@0CBD4
	pop	si	;@0CBD5
	pop	bp	;@0CBD6
	retf	8	;@0CBD7
STRING_COPY:	push	bp	;@0CBDA
	mov	bp, sp	;@0CBDB
	push	word ptr [bp+0Ch]	;@0CBDD
	push	word ptr [bp+0Ah]	;@0CBE0
	push	word ptr [bp+8]	;@0CBE3
	push	word ptr [bp+6]	;@0CBE6
	push	word ptr [bp+8]	;@0CBE9
	push	word ptr [bp+6]	;@0CBEC
	call	far ptr PM_0CC49	;@0CBEF
	inc	ax	;@0CBF4
	push	ax	;@0CBF5
	call	far ptr PM_0CD59	;@0CBF6
	mov	dx, word ptr [bp+0Ch]	;@0CBFB
	mov	ax, word ptr [bp+0Ah]	;@0CBFE
	pop	bp	;@0CC01
	retf	8	;@0CC02
RTL_STRNCPY:	push	bp	;@0CC05
	mov	bp, sp	;@0CC06
	push	si	;@0CC08
	push	di	;@0CC09
	mov	di, word ptr [bp+6]	;@0CC0A
	push	word ptr [bp+0Ah]	;@0CC0D
	push	word ptr [bp+8]	;@0CC10
	call	far ptr PM_0CC49	;@0CC13
	mov	si, ax	;@0CC18
	cmp	si, di	;@0CC1A
	jbe	@@1	;@0CC1C
	mov	si, di	;@0CC1E
@@1:	push	word ptr [bp+0Eh]	;@0CC20
	push	word ptr [bp+0Ch]	;@0CC23
	push	word ptr [bp+0Ah]	;@0CC26
	push	word ptr [bp+8]	;@0CC29
	push	si	;@0CC2C
	call	far ptr PM_0CD59	;@0CC2D
	cmp	si, di	;@0CC32
	jae	@@2	;@0CC34
	mov	dx, word ptr [bp+0Eh]	;@0CC36
	mov	ax, word ptr [bp+0Ch]	;@0CC39
	add	ax, si	;@0CC3C
	push	dx	;@0CC3E
	push	ax	;@0CC3F
	xor	ax, ax	;@0CC40
	push	ax	;@0CC42
	mov	ax, di	;@0CC43
	sub	ax, si	;@0CC45
	push	ax	;@0CC47
	call	far ptr PM_0CCAC	;@0CC48
@@2:	mov	dx, word ptr [bp+0Eh]	;@0CC4D
	mov	ax, word ptr [bp+0Ch]	;@0CC50
	pop	di	;@0CC53
	pop	si	;@0CC54
	pop	bp	;@0CC55
	retf	0Ah	;@0CC56
RTL_MEMMOVE:	push	bp	;@0CC59
	mov	bp, sp	;@0CC5A
	push	si	;@0CC5C
	push	di	;@0CC5D
	push	ds	;@0CC5E
	mov	dx, word ptr [bp+0Ah]	;@0CC5F
	mov	ax, word ptr [bp+8]	;@0CC62
	cmp	dx, word ptr [bp+0Eh]	;@0CC65
	ja	@@2	;@0CC68
	jb	@@1	;@0CC6A
	cmp	ax, word ptr [bp+0Ch]	;@0CC6C
	jae	@@2	;@0CC6F
@@1:	std	;@0CC71
	mov	ax, 1	;@0CC72
	jmp	short @@3	;@0CC75
@@2:	cld	;@0CC77
	xor	ax, ax	;@0CC78
@@3:	lds	si, dword ptr [bp+8]	;@0CC7A
	les	di, dword ptr [bp+0Ch]	;@0CC7D
	mov	cx, word ptr [bp+6]	;@0CC80
	or	ax, ax	;@0CC83
	je	@@4	;@0CC85
	add	si, cx	;@0CC87
	dec	si	;@0CC89
	add	di, cx	;@0CC8A
	dec	di	;@0CC8C
@@4:	test	di, 1	;@0CC8D
	je	@@5	;@0CC91
	jcxz	@@6	;@0CC93
	movsb	;@0CC95
	dec	cx	;@0CC96
@@5:	sub	si, ax	;@0CC97
	sub	di, ax	;@0CC99
	shr	cx, 1	;@0CC9B
	rep movsw	;@0CC9D
	jae	@@6	;@0CC9F
	add	si, ax	;@0CCA1
	add	di, ax	;@0CCA3
	movsb	;@0CCA5
@@6:	cld	;@0CCA6
	pop	ds	;@0CCA7
	pop	di	;@0CCA8
	pop	si	;@0CCA9
	pop	bp	;@0CCAA
	retf	0Ah	;@0CCAB
STRING_APPEND:	push	bp	;@0CCAE
	mov	bp, sp	;@0CCAF
	push	word ptr [bp+0Ch]	;@0CCB1
	push	word ptr [bp+0Ah]	;@0CCB4
	call	far ptr PM_0CC49	;@0CCB7
	mov	cx, word ptr [bp+0Ch]	;@0CCBC
	mov	bx, word ptr [bp+0Ah]	;@0CCBF
	add	bx, ax	;@0CCC2
	push	cx	;@0CCC4
	push	bx	;@0CCC5
	push	word ptr [bp+8]	;@0CCC6
	push	word ptr [bp+6]	;@0CCC9
	push	word ptr [bp+8]	;@0CCCC
	push	word ptr [bp+6]	;@0CCCF
	call	far ptr PM_0CC49	;@0CCD2
	inc	ax	;@0CCD7
	push	ax	;@0CCD8
	call	far ptr PM_0CD59	;@0CCD9
	mov	dx, word ptr [bp+0Ch]	;@0CCDE
	mov	ax, word ptr [bp+0Ah]	;@0CCE1
	pop	bp	;@0CCE4
	retf	8	;@0CCE5
STRING_APPEND_N:	push	bp	;@0CCE8
	mov	bp, sp	;@0CCE9
	push	si	;@0CCEB
	push	di	;@0CCEC
	push	word ptr [bp+0Eh]	;@0CCED
	push	word ptr [bp+0Ch]	;@0CCF0
	call	far ptr PM_0CC49	;@0CCF3
	mov	di, ax	;@0CCF8
	push	word ptr [bp+0Ah]	;@0CCFA
	push	word ptr [bp+8]	;@0CCFD
	call	far ptr PM_0CC49	;@0CD00
	mov	si, ax	;@0CD05
	cmp	si, word ptr [bp+6]	;@0CD07
	jbe	@@1	;@0CD0A
	mov	si, word ptr [bp+6]	;@0CD0C
@@1:	mov	dx, word ptr [bp+0Eh]	;@0CD0F
	mov	ax, word ptr [bp+0Ch]	;@0CD12
	add	ax, di	;@0CD15
	push	dx	;@0CD17
	push	ax	;@0CD18
	push	word ptr [bp+0Ah]	;@0CD19
	push	word ptr [bp+8]	;@0CD1C
	push	si	;@0CD1F
	call	far ptr PM_0CD59	;@0CD20
	mov	ax, di	;@0CD25
	add	ax, si	;@0CD27
	les	bx, dword ptr [bp+0Ch]	;@0CD29
	add	bx, ax	;@0CD2C
	mov	byte ptr es:[bx], 0	;@0CD2E
	mov	dx, word ptr [bp+0Eh]	;@0CD32
	mov	ax, word ptr [bp+0Ch]	;@0CD35
	pop	di	;@0CD38
	pop	si	;@0CD39
	pop	bp	;@0CD3A
	retf	0Ah	;@0CD3B
RH_SELF_CALL_AFTER_SWAP_BANK:	push	bp	;@0CD3E
	mov	bp, sp	;@0CD3F
	call	RH_SELF_CALL_AFTER_SWAP_BANK	;@0CD41
	pop	bp	;@0CD44
	ret	;@0CD45
RH_GROW_DESCRIPTORS:	push	bp	;@0CD46
	mov	bp, sp	;@0CD47
	sub	sp, 8	;@0CD49
	push	di	;@0CD4C
	mov	word ptr [bp-8], 0	;@0CD4D
	mov	bx, word ptr ds:[38h]	;@0CD52
	mov	ax, word ptr [bx+0Ch]	;@0CD56
	mov	word ptr [bp-2], ax	;@0CD59
	mov	ax, word ptr [bp+4]	;@0CD5C
	mov	dx, 18h	;@0CD5F
	mul	dx	;@0CD62
	add	ax, word ptr [bp-2]	;@0CD64
	jae	@@1	;@0CD67
	jmp	@@9	;@0CD69
@@1:	mov	word ptr [bp-4], ax	;@0CD6C
	push	word ptr ds:[38h]	;@0CD6F
	push	word ptr [bp-4]	;@0CD73
	call	RESIZE_NODE	;@0CD76
	mov	word ptr [bp-6], ax	;@0CD79
	or	ax, ax	;@0CD7C
	jne	@@2	;@0CD7E
	jmp	@@9	;@0CD80
@@2:	mov	word ptr ds:[38h], ax	;@0CD83
	mov	ax, word ptr ds:[3Ah]	;@0CD86
	mov	word ptr [bp-6], ax	;@0CD89
	cmp	word ptr [bp-6], 0	;@0CD8C
	je	@@5	;@0CD90
	jmp	short @@4	;@0CD92
@@3:	mov	bx, word ptr [bp-6]	;@0CD94
	mov	ax, word ptr [bx+14h]	;@0CD97
	mov	word ptr [bp-6], ax	;@0CD9A
@@4:	mov	bx, word ptr [bp-6]	;@0CD9D
	cmp	word ptr [bx+14h], 0	;@0CDA0
	jne	@@3	;@0CDA4
	mov	ax, word ptr [bp-2]	;@0CDA6
	mov	word ptr [bx+14h], ax	;@0CDA9
	jmp	short @@6	;@0CDAC
@@5:	mov	ax, word ptr [bp-2]	;@0CDAE
	mov	word ptr ds:[3Ah], ax	;@0CDB1
@@6:	mov	ax, word ptr [bp-2]	;@0CDB4
	mov	word ptr [bp-6], ax	;@0CDB7
	push	ds	;@0CDBA
	pop	es	;@0CDBB
	push	di	;@0CDBC
	mov	cx, word ptr [bp-4]	;@0CDBD
	sub	cx, word ptr [bp-6]	;@0CDC0
	mov	di, word ptr [bp-2]	;@0CDC3
	xor	ax, ax	;@0CDC6
	cld	;@0CDC8
	rep stosb	;@0CDC9
	pop	di	;@0CDCB
	jmp	short @@8	;@0CDCC
@@7:	mov	ax, word ptr [bp-6]	;@0CDCE
	add	ax, 18h	;@0CDD1
	mov	bx, word ptr [bp-6]	;@0CDD4
	mov	word ptr [bx+14h], ax	;@0CDD7
	add	word ptr [bp-6], 18h	;@0CDDA
@@8:	mov	ax, word ptr [bp-6]	;@0CDDE
	cmp	ax, word ptr [bp-4]	;@0CDE1
	jb	@@7	;@0CDE4
	sub	word ptr [bp-6], 18h	;@0CDE6
	mov	bx, word ptr [bp-6]	;@0CDEA
	mov	word ptr [bx+14h], 0	;@0CDED
	mov	ax, word ptr [bp+4]	;@0CDF2
	add	word ptr ds:[3Ch], ax	;@0CDF5
	jmp	short @@10	;@0CDF9
@@9:	mov	word ptr [bp-8], 1001h	;@0CDFB
@@10:	mov	ax, word ptr [bp-8]	;@0CE00
	pop	di	;@0CE03
	leave	;@0CE04
	ret	2	;@0CE05
RH_PREPARE_DESCRIPTORS:	push	bp	;@0CE08
	mov	bp, sp	;@0CE09
	sub	sp, 4	;@0CE0B
	mov	byte ptr [bp-1], 0	;@0CE0E
	push	ds	;@0CE12
	mov	ds, word ptr cs:[295Fh]	;@0CE13
	cmp	word ptr ds:[5EAh], 0Ah	;@0CE18
	jae	@@8	;@0CE1D
	mov	ax, 1005h	;@0CE1F
	jmp	@@9	;@0CE22
@@1:	mov	ds, word ptr cs:[295Fh]	;@0CE25
	mov	ds, word ptr ds:[396h]	;@0CE2A
	mov	ax, word ptr ds:[3Eh]	;@0CE2E
	add	ax, 8	;@0CE31
	cmp	ax, word ptr ds:[3Ch]	;@0CE34
	jbe	@@7	;@0CE38
	cmp	byte ptr [bp-1], 0	;@0CE3A
	jne	@@2	;@0CE3E
	push	14h	;@0CE40
	call	RH_GROW_DESCRIPTORS	;@0CE42
	jmp	short @@6	;@0CE45
@@2:	cmp	byte ptr [bp-1], 1	;@0CE47
	jne	@@6	;@0CE4B
	mov	word ptr [bp-4], 0	;@0CE4D
	jmp	short @@5	;@0CE52
@@3:	mov	ds, word ptr cs:[295Fh]	;@0CE54
	mov	bx, word ptr [bp-4]	;@0CE59
	shl	bx, 1	;@0CE5C
	mov	cx, word ptr [bx+396h]	;@0CE5E
	jcxz	@@4	;@0CE62
	mov	ds, cx	;@0CE64
	cmp	word ptr [bp-4], 4	;@0CE66
	je	@@4	;@0CE6A
	push	0FFFFh	;@0CE6C
	push	0FFFFh	;@0CE6E
	call	word ptr ds:[2Ah]	;@0CE70
@@4:	inc	word ptr [bp-4]	;@0CE74
@@5:	cmp	word ptr [bp-4], 5	;@0CE77
	jl	@@3	;@0CE7B
@@6:	inc	byte ptr [bp-1]	;@0CE7D
	jmp	short @@8	;@0CE80
@@7:	pop	ds	;@0CE82
	xor	ax, ax	;@0CE83
	jmp	short @@9	;@0CE85
@@8:	cmp	byte ptr [bp-1], 5	;@0CE87
	jb	@@1	;@0CE8B
	pop	ds	;@0CE8D
	mov	ax, 1001h	;@0CE8E
@@9:	leave	;@0CE91
	ret	;@0CE92
RNEWNODE:	push	bp	;@0CE93
	mov	bp, sp	;@0CE94
	dec	sp	;@0CE96
	dec	sp	;@0CE97
	push	ds	;@0CE98
	mov	ds, word ptr cs:[295Fh]	;@0CE99
	mov	ds, word ptr ds:[396h]	;@0CE9E
	mov	ax, word ptr ds:[3Ah]	;@0CEA2
	mov	word ptr [bp-2], ax	;@0CEA5
	mov	bx, word ptr [bp-2]	;@0CEA8
	mov	ax, word ptr [bx+14h]	;@0CEAB
	mov	word ptr ds:[3Ah], ax	;@0CEAE
	mov	word ptr [bx+14h], 0	;@0CEB1
	dec	word ptr ds:[3Ch]	;@0CEB6
	pop	ds	;@0CEBA
	mov	ax, word ptr [bp-2]	;@0CEBB
	sub	ax, word ptr ds:[24h]	;@0CEBE
	leave	;@0CEC2
	ret	;@0CEC3
RRETNDES:	push	bp	;@0CEC4
	mov	bp, sp	;@0CEC5
	mov	bx, word ptr [bp+4]	;@0CEC7
	mov	ax, word ptr [bx+8]	;@0CECA
	mov	bx, word ptr [bx+0Ah]	;@0CECD
	mov	word ptr [bx+8], ax	;@0CED0
	mov	bx, word ptr [bp+4]	;@0CED3
	mov	ax, word ptr [bx+0Ah]	;@0CED6
	mov	bx, word ptr [bx+8]	;@0CED9
	mov	word ptr [bx+0Ah], ax	;@0CEDC
	push	ds	;@0CEDF
	mov	ax, word ptr ds:[24h]	;@0CEE0
	add	word ptr [bp+4], ax	;@0CEE3
	mov	ds, word ptr cs:[295Fh]	;@0CEE6
	mov	ds, word ptr ds:[396h]	;@0CEEB
	mov	bx, word ptr [bp+4]	;@0CEEF
	xor	ax, ax	;@0CEF2
	mov	word ptr [bx+12h], ax	;@0CEF4
	mov	word ptr [bx+8], ax	;@0CEF7
	mov	ax, word ptr ds:[3Ah]	;@0CEFA
	mov	word ptr [bx+14h], ax	;@0CEFD
	mov	ax, word ptr [bp+4]	;@0CF00
	mov	word ptr ds:[3Ah], ax	;@0CF03
	inc	word ptr ds:[3Ch]	;@0CF06
	pop	ds	;@0CF0A
	pop	bp	;@0CF0B
	ret	2	;@0CF0C
RH_NEWPAGE:	push	bp	;@0CF0F
	mov	bp, sp	;@0CF10
	sub	sp, 6	;@0CF12
	push	di	;@0CF15
	push	word ptr ds:[36h]	;@0CF16
	call	HEAP_ALLOC_NODE	;@0CF1A
	mov	word ptr [bp-2], ax	;@0CF1D
	cmp	word ptr [bp-2], 0	;@0CF20
	jne	@@1	;@0CF24
	jmp	@@3	;@0CF26
@@1:	push	word ptr [bp-2]	;@0CF29
	call	ALLOC_DESCRIPTOR	;@0CF2C
	mov	word ptr [bp-4], ax	;@0CF2F
	mov	bx, word ptr [bp-2]	;@0CF32
	or	word ptr [bx+0Eh], 8000h	;@0CF35
	mov	byte ptr [bx+10h], 0	;@0CF3A
	mov	word ptr [bp-6], 0	;@0CF3E
	les	bx, dword ptr [bp-6]	;@0CF43
	mov	ax, word ptr [bp-4]	;@0CF46
	mov	word ptr es:[bx+2], ax	;@0CF49
	mov	ax, word ptr [bp-4]	;@0CF4D
	mov	dx, word ptr [bp-6]	;@0CF50
	inc	dx	;@0CF53
	inc	dx	;@0CF54
	mov	bx, word ptr [bp-2]	;@0CF55
	mov	word ptr [bx+14h], ax	;@0CF58
	mov	word ptr [bx+12h], dx	;@0CF5B
	push	word ptr [bp-2]	;@0CF5E
	push	0	;@0CF61
	call	NODE_SELECTOR	;@0CF63
	les	bx, dword ptr [bp-6]	;@0CF66
	mov	word ptr es:[bx+4], 0	;@0CF69
	mov	ax, word ptr ds:[34h]	;@0CF6F
	mov	word ptr es:[bx], ax	;@0CF72
	mov	ax, word ptr [bp-4]	;@0CF75
	mov	word ptr ds:[34h], ax	;@0CF78
	mov	word ptr es:[bx+6], 0Ah	;@0CF7B
	push	di	;@0CF81
	les	di, dword ptr [bp-6]	;@0CF82
	mov	dx, word ptr ds:[36h]	;@0CF85
	add	di, 8	;@0CF89
	cld	;@0CF8C
@@2:	xor	ax, ax	;@0CF8D
	stosw	;@0CF8F
	lea	ax, [di+4]	;@0CF90
	stosw	;@0CF93
	cmp	di, dx	;@0CF94
	jb	@@2	;@0CF96
	mov	word ptr es:[di-2], 0	;@0CF98
	pop	di	;@0CF9E
	mov	ax, es	;@0CF9F
	jmp	short @@4	;@0CFA1
@@3:	xor	ax, ax	;@0CFA3
@@4:	pop	di	;@0CFA5
	leave	;@0CFA6
	ret	;@0CFA7
HEAP_ALLOC_ITEM:	push	bp	;@0CFA8
	mov	bp, sp	;@0CFA9
	sub	sp, 8	;@0CFAB
	push	si	;@0CFAE
	mov	word ptr [bp-4], 0	;@0CFAF
	mov	ax, word ptr ds:[34h]	;@0CFB4
	jmp	short @@2	;@0CFB7
@@1:	les	bx, dword ptr [bp-4]	;@0CFB9
	cmp	word ptr es:[bx+6], 0	;@0CFBC
	jne	@@3	;@0CFC1
	les	bx, dword ptr [bp-4]	;@0CFC3
	mov	ax, word ptr es:[bx]	;@0CFC6
@@2:	mov	word ptr [bp-2], ax	;@0CFC9
	cmp	word ptr [bp-2], 0	;@0CFCC
	jne	@@1	;@0CFD0
	call	RH_NEWPAGE	;@0CFD2
	mov	word ptr [bp-2], ax	;@0CFD5
	or	ax, ax	;@0CFD8
	jne	@@3	;@0CFDA
	xor	dx, dx	;@0CFDC
	xor	ax, ax	;@0CFDE
	jmp	short @@4	;@0CFE0
@@3:	les	bx, dword ptr [bp-4]	;@0CFE2
	inc	word ptr es:[bx+4]	;@0CFE5
	mov	ax, word ptr [bp-2]	;@0CFE9
	mov	word ptr [bp-6], ax	;@0CFEC
	mov	ax, word ptr es:[bx+6]	;@0CFEF
	mov	word ptr [bp-8], ax	;@0CFF3
	push	es	;@0CFF6
	les	si, dword ptr [bp-8]	;@0CFF7
	mov	ax, word ptr es:[si]	;@0CFFA
	pop	es	;@0CFFD
	mov	word ptr es:[bx+6], ax	;@0CFFE
	les	bx, dword ptr [bp-8]	;@0D002
	mov	word ptr es:[bx], 0	;@0D005
	mov	dx, word ptr [bp-6]	;@0D00A
	mov	ax, word ptr [bp-8]	;@0D00D
@@4:	pop	si	;@0D010
	leave	;@0D011
	ret	;@0D012
HEAP_FREE_ITEM:	push	bp	;@0D013
	mov	bp, sp	;@0D014
	sub	sp, 0Ah	;@0D016
	push	ds	;@0D019
	mov	ds, word ptr cs:[295Fh]	;@0D01A
	mov	ds, word ptr ds:[396h]	;@0D01F
	mov	ax, word ptr [bp+6]	;@0D023
	mov	word ptr [bp-2], ax	;@0D026
	mov	word ptr [bp-4], 0	;@0D029
	les	bx, dword ptr [bp-4]	;@0D02E
	mov	ax, word ptr es:[bx+4]	;@0D031
	dec	ax	;@0D035
	mov	word ptr es:[bx+4], ax	;@0D036
	or	ax, ax	;@0D03A
	jne	@@5	;@0D03C
	mov	ax, word ptr [bp-2]	;@0D03E
	cmp	ax, word ptr ds:[34h]	;@0D041
	jne	@@1	;@0D045
	mov	ax, word ptr es:[bx]	;@0D047
	mov	word ptr ds:[34h], ax	;@0D04A
	jmp	short @@4	;@0D04D
@@1:	mov	ax, word ptr ds:[34h]	;@0D04F
	mov	word ptr [bp-8], ax	;@0D052
	mov	word ptr [bp-0Ah], 0	;@0D055
	jmp	short @@3	;@0D05A
@@2:	les	bx, dword ptr [bp-0Ah]	;@0D05C
	mov	ax, word ptr es:[bx]	;@0D05F
	mov	word ptr [bp-8], ax	;@0D062
@@3:	les	bx, dword ptr [bp-0Ah]	;@0D065
	mov	ax, word ptr es:[bx]	;@0D068
	cmp	ax, word ptr [bp-2]	;@0D06B
	jne	@@2	;@0D06E
	les	bx, dword ptr [bp-4]	;@0D070
	mov	ax, word ptr es:[bx]	;@0D073
	les	bx, dword ptr [bp-0Ah]	;@0D076
	mov	word ptr es:[bx], ax	;@0D079
@@4:	push	ds	;@0D07C
	mov	ds, word ptr ds:[0Ch]	;@0D07D
	push	word ptr [bp-2]	;@0D081
	push	ss	;@0D084
	lea	ax, [bp-6]	;@0D085
	push	ax	;@0D088
	call	HANDLE_DESCRIPTOR_INFO	;@0D089
	pop	ds	;@0D08C
	mov	bx, word ptr [bp-6]	;@0D08D
	les	bx, dword ptr [bx+12h]	;@0D090
	push	word ptr es:[bx]	;@0D093
	call	FREE_DESCRIPTOR	;@0D096
	push	word ptr [bp-6]	;@0D099
	call	RH0826	;@0D09C
	jmp	short @@6	;@0D09F
@@5:	les	bx, dword ptr [bp-4]	;@0D0A1
	mov	ax, word ptr es:[bx+6]	;@0D0A4
	les	bx, dword ptr [bp+4]	;@0D0A8
	mov	word ptr es:[bx], ax	;@0D0AB
	les	bx, dword ptr [bp-4]	;@0D0AE
	mov	ax, word ptr [bp+4]	;@0D0B1
	mov	word ptr es:[bx+6], ax	;@0D0B4
@@6:	pop	ds	;@0D0B8
	leave	;@0D0B9
	ret	4	;@0D0BA
RHSWAP:	push	bp	;@0D0BD
	mov	bp, sp	;@0D0BE
	dec	sp	;@0D0C0
	dec	sp	;@0D0C1
	mov	bx, word ptr [bp+4]	;@0D0C2
	mov	ax, word ptr [bx+0Ah]	;@0D0C5
	mov	word ptr [bp-2], ax	;@0D0C8
	mov	bx, word ptr [bp-2]	;@0D0CB
	mov	bx, word ptr [bx+0Ah]	;@0D0CE
	mov	ax, word ptr [bp+4]	;@0D0D1
	mov	word ptr [bx+8], ax	;@0D0D4
	mov	bx, word ptr [bp+4]	;@0D0D7
	mov	bx, word ptr [bx+8]	;@0D0DA
	mov	ax, word ptr [bp-2]	;@0D0DD
	mov	word ptr [bx+0Ah], ax	;@0D0E0
	mov	bx, word ptr [bp+4]	;@0D0E3
	mov	ax, word ptr [bx+8]	;@0D0E6
	mov	bx, word ptr [bp-2]	;@0D0E9
	mov	word ptr [bx+8], ax	;@0D0EC
	mov	ax, word ptr [bx+0Ah]	;@0D0EF
	mov	bx, word ptr [bp+4]	;@0D0F2
	mov	word ptr [bx+0Ah], ax	;@0D0F5
	mov	bx, word ptr [bp-2]	;@0D0F8
	mov	ax, word ptr [bp+4]	;@0D0FB
	mov	word ptr [bx+0Ah], ax	;@0D0FE
	mov	bx, word ptr [bp+4]	;@0D101
	mov	ax, word ptr [bp-2]	;@0D104
	mov	word ptr [bx+8], ax	;@0D107
	mov	ax, word ptr [bx+2]	;@0D10A
	mov	dx, word ptr [bx]	;@0D10D
	mov	bx, word ptr [bp-2]	;@0D10F
	mov	word ptr [bx+2], ax	;@0D112
	mov	word ptr [bx], dx	;@0D115
	mov	ax, word ptr [bx+6]	;@0D117
	mov	dx, word ptr [bx+4]	;@0D11A
	mov	bx, word ptr [bp+4]	;@0D11D
	add	word ptr [bx], dx	;@0D120
	adc	word ptr [bx+2], ax	;@0D122
	leave	;@0D125
	ret	2	;@0D126
RH_COPY_DESCRIPTOR:	push	bp	;@0D129
	mov	bp, sp	;@0D12A
	push	si	;@0D12C
	push	di	;@0D12D
	push	ds	;@0D12E
	mov	ds, word ptr cs:[295Fh]	;@0D12F
	mov	bx, word ptr [bp+8]	;@0D134
	shl	bx, 1	;@0D137
	mov	ds, word ptr [bx+396h]	;@0D139
	cmp	word ptr [bp+4], 0	;@0D13D
	jne	@@1	;@0D141
	call	RNEWNODE	;@0D143
	mov	word ptr [bp+4], ax	;@0D146
@@1:	mov	ax, ds	;@0D149
	mov	es, ax	;@0D14B
	mov	ds, word ptr cs:[295Fh]	;@0D14D
	mov	bx, word ptr [bp+0Ah]	;@0D152
	shl	bx, 1	;@0D155
	mov	ds, word ptr [bx+396h]	;@0D157
	mov	si, word ptr [bp+6]	;@0D15B
	mov	di, word ptr [bp+4]	;@0D15E
	add	si, 0Eh	;@0D161
	add	di, 0Eh	;@0D164
	mov	cx, 5	;@0D167
	cld	;@0D16A
	rep movsw	;@0D16B
	pop	ds	;@0D16D
	mov	ax, word ptr [bp+4]	;@0D16E
	pop	di	;@0D171
	pop	si	;@0D172
	pop	bp	;@0D173
	ret	8	;@0D174
ADD_FREE_NODE:	push	bp	;@0D177
	mov	bp, sp	;@0D178
	dec	sp	;@0D17A
	dec	sp	;@0D17B
	mov	ax, word ptr ds:[14h]	;@0D17C
	mov	word ptr [bp-2], ax	;@0D17F
	mov	bx, word ptr [bp-2]	;@0D182
	mov	ax, word ptr [bx+14h]	;@0D185
	mov	bx, word ptr [bp+4]	;@0D188
	mov	word ptr [bx+14h], ax	;@0D18B
	mov	ax, word ptr [bp-2]	;@0D18E
	mov	word ptr [bx+12h], ax	;@0D191
	mov	bx, word ptr [bp-2]	;@0D194
	mov	ax, word ptr [bp+4]	;@0D197
	mov	word ptr [bx+14h], ax	;@0D19A
	mov	bx, word ptr [bp+4]	;@0D19D
	mov	bx, word ptr [bx+14h]	;@0D1A0
	mov	word ptr [bx+12h], ax	;@0D1A3
	mov	bx, word ptr [bp+4]	;@0D1A6
	mov	word ptr [bx+0Eh], 4	;@0D1A9
	inc	word ptr ds:[1Ah]	;@0D1AE
	mov	ax, word ptr [bx+6]	;@0D1B2
	mov	dx, word ptr [bx+4]	;@0D1B5
	add	word ptr ds:[1Ch], dx	;@0D1B8
	adc	word ptr ds:[1Eh], ax	;@0D1BC
	leave	;@0D1C0
	ret	2	;@0D1C1
RHUNLINK:	push	bp	;@0D1C4
	mov	bp, sp	;@0D1C5
	mov	bx, word ptr [bp+4]	;@0D1C7
	mov	ax, word ptr [bx+12h]	;@0D1CA
	mov	bx, word ptr [bx+14h]	;@0D1CD
	mov	word ptr [bx+12h], ax	;@0D1D0
	mov	bx, word ptr [bp+4]	;@0D1D3
	mov	ax, word ptr [bx+14h]	;@0D1D6
	mov	bx, word ptr [bx+12h]	;@0D1D9
	mov	word ptr [bx+14h], ax	;@0D1DC
	dec	word ptr ds:[1Ah]	;@0D1DF
	mov	bx, word ptr [bp+4]	;@0D1E3
	mov	ax, word ptr [bx+6]	;@0D1E6
	mov	dx, word ptr [bx+4]	;@0D1E9
	sub	word ptr ds:[1Ch], dx	;@0D1EC
	sbb	word ptr ds:[1Eh], ax	;@0D1F0
	pop	bp	;@0D1F4
	ret	2	;@0D1F5
RHLINK:	push	bp	;@0D1F8
	mov	bp, sp	;@0D1F9
	mov	bx, word ptr [bp+6]	;@0D1FB
	mov	ax, word ptr [bx+0Ah]	;@0D1FE
	mov	bx, word ptr [bp+4]	;@0D201
	mov	word ptr [bx+0Ah], ax	;@0D204
	mov	ax, word ptr [bp+6]	;@0D207
	mov	word ptr [bx+8], ax	;@0D20A
	mov	bx, word ptr [bx+0Ah]	;@0D20D
	mov	ax, word ptr [bp+4]	;@0D210
	mov	word ptr [bx+8], ax	;@0D213
	mov	bx, word ptr [bp+6]	;@0D216
	mov	word ptr [bx+0Ah], ax	;@0D219
	pop	bp	;@0D21C
	ret	4	;@0D21D
RHSETCUR:	push	bp	;@0D220
	mov	bp, sp	;@0D221
	mov	bx, word ptr [bp+4]	;@0D223
	mov	ax, word ptr [bx+0Ah]	;@0D226
	mov	word ptr ds:[0Eh], ax	;@0D229
	mov	bx, word ptr ds:[0Eh]	;@0D22C
	mov	ax, word ptr [bx+2]	;@0D230
	mov	dx, word ptr [bx]	;@0D233
	mov	bx, word ptr ds:[16h]	;@0D235
	cmp	ax, word ptr [bx+2]	;@0D239
	jb	@@2	;@0D23C
	jne	@@1	;@0D23E
	cmp	dx, word ptr [bx]	;@0D240
	jb	@@2	;@0D242
@@1:	mov	bx, word ptr ds:[0Eh]	;@0D244
	mov	ax, word ptr [bx+2]	;@0D248
	mov	dx, word ptr [bx]	;@0D24B
	mov	bx, word ptr ds:[18h]	;@0D24D
	cmp	ax, word ptr [bx+2]	;@0D251
	jb	@@3	;@0D254
	jne	@@2	;@0D256
	cmp	dx, word ptr [bx]	;@0D258
	jb	@@3	;@0D25A
@@2:	mov	ax, word ptr ds:[16h]	;@0D25C
	mov	word ptr ds:[0Eh], ax	;@0D25F
@@3:	pop	bp	;@0D262
	ret	2	;@0D263
RHSLICE:	push	bp	;@0D266
	mov	bp, sp	;@0D267
	sub	sp, 6	;@0D269
	mov	bx, word ptr [bp+0Ah]	;@0D26C
	mov	ax, word ptr [bx+6]	;@0D26F
	mov	dx, word ptr [bx+4]	;@0D272
	sub	dx, word ptr [bp+6]	;@0D275
	sbb	ax, word ptr [bp+8]	;@0D278
	mov	word ptr [bp-2], ax	;@0D27B
	mov	word ptr [bp-4], dx	;@0D27E
	mov	ax, word ptr [bp+0Ah]	;@0D281
	mov	word ptr [bp-6], ax	;@0D284
	mov	al, byte ptr [bp+4]	;@0D287
	mov	ah, 0	;@0D28A
	or	ax, ax	;@0D28C
	jne	@@1	;@0D28E
	push	word ptr [bp+0Ah]	;@0D290
	call	RHUNLINK	;@0D293
@@1:	cmp	word ptr [bp-2], 0	;@0D296
	jb	@@3	;@0D29A
	ja	@@2	;@0D29C
	cmp	word ptr [bp-4], 0	;@0D29E
	jbe	@@3	;@0D2A2
@@2:	call	RNEWNODE	;@0D2A4
	mov	word ptr [bp-6], ax	;@0D2A7
	mov	bx, word ptr [bp-6]	;@0D2AA
	mov	ax, word ptr [bp-2]	;@0D2AD
	mov	dx, word ptr [bp-4]	;@0D2B0
	mov	word ptr [bx+6], ax	;@0D2B3
	mov	word ptr [bx+4], dx	;@0D2B6
	mov	bx, word ptr [bp+0Ah]	;@0D2B9
	mov	ax, word ptr [bp+8]	;@0D2BC
	mov	dx, word ptr [bp+6]	;@0D2BF
	mov	word ptr [bx+6], ax	;@0D2C2
	mov	word ptr [bx+4], dx	;@0D2C5
	mov	ax, word ptr [bx+2]	;@0D2C8
	mov	dx, word ptr [bx]	;@0D2CB
	add	dx, word ptr [bp+6]	;@0D2CD
	adc	ax, word ptr [bp+8]	;@0D2D0
	mov	bx, word ptr [bp-6]	;@0D2D3
	mov	word ptr [bx+2], ax	;@0D2D6
	mov	word ptr [bx], dx	;@0D2D9
	push	word ptr [bp+0Ah]	;@0D2DB
	push	word ptr [bp-6]	;@0D2DE
	call	RHLINK	;@0D2E1
	mov	bx, word ptr [bp-6]	;@0D2E4
	mov	word ptr [bx+0Eh], 4	;@0D2E7
	mov	al, byte ptr [bp+4]	;@0D2EC
	mov	ah, 0	;@0D2EF
	or	ax, ax	;@0D2F1
	jne	@@4	;@0D2F3
	push	word ptr [bp-6]	;@0D2F5
	call	ADD_FREE_NODE	;@0D2F8
	mov	ax, word ptr [bp-6]	;@0D2FB
	mov	word ptr ds:[20h], ax	;@0D2FE
	jmp	short @@4	;@0D301
@@3:	mov	al, byte ptr [bp+4]	;@0D303
	mov	ah, 0	;@0D306
	or	ax, ax	;@0D308
	jne	@@4	;@0D30A
	mov	bx, word ptr ds:[14h]	;@0D30C
	mov	ax, word ptr [bx+14h]	;@0D310
	mov	word ptr ds:[20h], ax	;@0D313
@@4:	mov	bx, word ptr [bp+0Ah]	;@0D316
	mov	word ptr [bx+0Eh], 0	;@0D319
	mov	es, word ptr ds:[0Ch]	;@0D31E
	mov	al, byte ptr es:[38Eh]	;@0D322
	mov	bx, word ptr [bp+0Ah]	;@0D326
	mov	byte ptr [bx+10h], al	;@0D329
	mov	al, byte ptr ds:[8]	;@0D32C
	mov	byte ptr [bx+17h], al	;@0D32F
	mov	byte ptr [bx+16h], 0	;@0D332
	mov	ax, word ptr [bp-6]	;@0D336
	leave	;@0D339
	ret	8	;@0D33A
RH_COALESCE_FREE:	push	bp	;@0D33D
	mov	bp, sp	;@0D33E
	dec	sp	;@0D340
	dec	sp	;@0D341
	mov	bx, word ptr [bp+4]	;@0D342
	mov	bx, word ptr [bx+8]	;@0D345
	test	word ptr [bx+0Eh], 4	;@0D348
	je	@@1	;@0D34D
	mov	bx, word ptr [bp+4]	;@0D34F
	mov	ax, word ptr [bx+8]	;@0D352
	mov	word ptr [bp+4], ax	;@0D355
	jmp	short @@5	;@0D358
@@1:	jmp	short @@5	;@0D35A
@@2:	push	word ptr [bp-2]	;@0D35C
	call	RHUNLINK	;@0D35F
	mov	bx, word ptr [bp-2]	;@0D362
	mov	ax, word ptr [bx+0Ah]	;@0D365
	mov	bx, word ptr [bp+4]	;@0D368
	mov	word ptr [bx+0Ah], ax	;@0D36B
	mov	bx, word ptr [bp-2]	;@0D36E
	mov	bx, word ptr [bx+0Ah]	;@0D371
	mov	ax, word ptr [bp+4]	;@0D374
	mov	word ptr [bx+8], ax	;@0D377
	mov	bx, word ptr [bp-2]	;@0D37A
	mov	ax, word ptr [bx+6]	;@0D37D
	mov	dx, word ptr [bx+4]	;@0D380
	mov	bx, word ptr [bp+4]	;@0D383
	add	word ptr [bx+4], dx	;@0D386
	adc	word ptr [bx+6], ax	;@0D389
	mov	bx, word ptr [bp-2]	;@0D38C
	mov	ax, word ptr [bx+6]	;@0D38F
	mov	dx, word ptr [bx+4]	;@0D392
	add	word ptr ds:[1Ch], dx	;@0D395
	adc	word ptr ds:[1Eh], ax	;@0D399
	mov	ax, word ptr [bp-2]	;@0D39D
	cmp	ax, word ptr ds:[0Eh]	;@0D3A0
	jne	@@3	;@0D3A4
	mov	ax, word ptr [bp+4]	;@0D3A6
	mov	word ptr ds:[0Eh], ax	;@0D3A9
@@3:	mov	ax, word ptr [bp-2]	;@0D3AC
	cmp	ax, word ptr ds:[20h]	;@0D3AF
	jne	@@4	;@0D3B3
	mov	ax, word ptr [bp+4]	;@0D3B5
	mov	word ptr ds:[20h], ax	;@0D3B8
@@4:	push	word ptr [bp-2]	;@0D3BB
	call	RRETNDES	;@0D3BE
@@5:	mov	bx, word ptr [bp+4]	;@0D3C1
	mov	ax, word ptr [bx+0Ah]	;@0D3C4
	mov	word ptr [bp-2], ax	;@0D3C7
	mov	bx, word ptr [bp-2]	;@0D3CA
	test	word ptr [bx+0Eh], 4	;@0D3CD
	jne	@@2	;@0D3D2
	leave	;@0D3D4
	ret	2	;@0D3D5
RH0826:	push	bp	;@0D3D8
	mov	bp, sp	;@0D3D9
	push	word ptr [bp+4]	;@0D3DB
	call	ADD_FREE_NODE	;@0D3DE
	push	word ptr [bp+4]	;@0D3E1
	call	RH_COALESCE_FREE	;@0D3E4
	xor	ax, ax	;@0D3E7
	pop	bp	;@0D3E9
	ret	2	;@0D3EA
RH_TRY_FLAG20:	push	bp	;@0D3ED
	mov	bp, sp	;@0D3EE
	sub	sp, 6	;@0D3F0
	mov	bx, word ptr [bp+4]	;@0D3F3
	mov	ax, word ptr [bx+0Eh]	;@0D3F6
	and	ax, 3	;@0D3F9
	inc	ax	;@0D3FC
	inc	ax	;@0D3FD
	mov	word ptr [bp-4], ax	;@0D3FE
	mov	word ptr [bp-2], 3	;@0D401
	jmp	short @@4	;@0D406
@@1:	mov	bx, word ptr [bp+4]	;@0D408
	push	word ptr [bx+0Ch]	;@0D40B
	push	0	;@0D40E
	push	word ptr [bp-2]	;@0D410
	call	_RH_HEAP_DISPATCH	;@0D413
	add	sp, 6	;@0D416
	mov	word ptr [bp-6], ax	;@0D419
	or	ax, ax	;@0D41C
	je	@@3	;@0D41E
	mov	bx, word ptr [bp+4]	;@0D420
	cmp	byte ptr [bx+16h], 0	;@0D423
	je	@@2	;@0D427
	push	word ptr [bp+4]	;@0D429
	push	4	;@0D42C
	push	word ptr [bx+14h]	;@0D42E
	push	word ptr [bx+12h]	;@0D431
	mov	ax, word ptr [bx+0Eh]	;@0D434
	and	ax, 400h	;@0D437
	push	ax	;@0D43A
	call	CALL_BANK_HANDLER	;@0D43B
	mov	ds, word ptr cs:[295Fh]	;@0D43E
	mov	ds, word ptr ds:[396h]	;@0D443
@@2:	mov	bx, word ptr [bp+4]	;@0D447
	push	word ptr [bx+2]	;@0D44A
	push	word ptr [bx]	;@0D44D
	push	word ptr [bp-6]	;@0D44F
	push	2	;@0D452
	push	word ptr [bp-2]	;@0D454
	call	_RH_HEAP_DISPATCH	;@0D457
	add	sp, 0Ah	;@0D45A
	jmp	short @@5	;@0D45D
@@3:	dec	word ptr [bp-2]	;@0D45F
@@4:	mov	ax, word ptr [bp-2]	;@0D462
	cmp	ax, word ptr [bp-4]	;@0D465
	jge	@@1	;@0D468
@@5:	mov	ax, word ptr [bp-2]	;@0D46A
	cmp	ax, word ptr [bp-4]	;@0D46D
	jl	@@6	;@0D470
	push	0	;@0D472
	push	word ptr [bp-2]	;@0D474
	push	word ptr [bp+4]	;@0D477
	push	word ptr [bp-6]	;@0D47A
	call	RH_COPY_DESCRIPTOR	;@0D47D
	push	word ptr [bp+4]	;@0D480
	call	ADD_FREE_NODE	;@0D483
	push	word ptr [bp+4]	;@0D486
	call	RH_COALESCE_FREE	;@0D489
	mov	ds, word ptr cs:[295Fh]	;@0D48C
	mov	bx, word ptr [bp-2]	;@0D491
	shl	bx, 1	;@0D494
	mov	ds, word ptr [bx+396h]	;@0D496
	mov	bx, word ptr [bp-6]	;@0D49A
	mov	al, byte ptr ds:[8]	;@0D49D
	mov	byte ptr [bx+17h], al	;@0D4A0
	or	word ptr [bx+0Eh], 80h	;@0D4A3
	push	word ptr [bp-6]	;@0D4A8
	push	2	;@0D4AB
	call	NODE_SELECTOR	;@0D4AD
	mov	ds, word ptr cs:[295Fh]	;@0D4B0
	mov	ds, word ptr ds:[396h]	;@0D4B5
	xor	ax, ax	;@0D4B9
	jmp	short @@7	;@0D4BB
@@6:	mov	ax, 1000h	;@0D4BD
@@7:	leave	;@0D4C0
	ret	2	;@0D4C1
RH_TRY_FLAG40:	push	bp	;@0D4C4
	mov	bp, sp	;@0D4C5
	sub	sp, 4	;@0D4C7
	mov	word ptr [bp-4], 0	;@0D4CA
	mov	bx, word ptr [bp+4]	;@0D4CF
	cmp	byte ptr [bx+16h], 0	;@0D4D2
	je	@@1	;@0D4D6
	push	word ptr [bp+4]	;@0D4D8
	push	1	;@0D4DB
	push	word ptr [bx+14h]	;@0D4DD
	push	word ptr [bx+12h]	;@0D4E0
	push	0	;@0D4E3
	call	CALL_BANK_HANDLER	;@0D4E5
	mov	word ptr [bp-4], ax	;@0D4E8
@@1:	mov	ds, word ptr cs:[295Fh]	;@0D4EB
	mov	ds, word ptr ds:[396h]	;@0D4F0
	cmp	word ptr [bp-4], 0	;@0D4F4
	jne	@@3	;@0D4F8
	mov	bx, word ptr [bp+4]	;@0D4FA
	push	word ptr [bx+0Ch]	;@0D4FD
	push	0	;@0D500
	push	4	;@0D502
	call	_RH_HEAP_DISPATCH	;@0D504
	add	sp, 6	;@0D507
	mov	word ptr [bp-2], ax	;@0D50A
	or	ax, ax	;@0D50D
	je	@@2	;@0D50F
	push	0	;@0D511
	push	4	;@0D513
	push	word ptr [bp+4]	;@0D515
	push	word ptr [bp-2]	;@0D518
	call	RH_COPY_DESCRIPTOR	;@0D51B
	mov	ds, word ptr cs:[295Fh]	;@0D51E
	mov	ds, word ptr ds:[39Eh]	;@0D523
	mov	bx, word ptr [bp-2]	;@0D527
	or	word ptr [bx+0Eh], 100h	;@0D52A
	mov	al, byte ptr ds:[8]	;@0D52F
	mov	byte ptr [bx+17h], al	;@0D532
	push	word ptr [bp-2]	;@0D535
	push	2	;@0D538
	call	NODE_SELECTOR	;@0D53A
	mov	ds, word ptr cs:[295Fh]	;@0D53D
	mov	ds, word ptr ds:[396h]	;@0D542
	push	word ptr [bp+4]	;@0D546
	call	ADD_FREE_NODE	;@0D549
	push	word ptr [bp+4]	;@0D54C
	call	RH_COALESCE_FREE	;@0D54F
	jmp	short @@6	;@0D552
@@2:	mov	ax, 1000h	;@0D554
	jmp	short @@7	;@0D557
@@3:	mov	bx, word ptr [bp+4]	;@0D559
	les	bx, dword ptr [bx+12h]	;@0D55C
	push	word ptr es:[bx]	;@0D55F
	call	FREE_DESCRIPTOR	;@0D562
	mov	bx, word ptr [bp+4]	;@0D565
	test	word ptr [bx+0Eh], 4000h	;@0D568
	je	@@4	;@0D56D
	push	word ptr [bx+14h]	;@0D56F
	push	word ptr [bx+12h]	;@0D572
	call	HEAP_FREE_ITEM	;@0D575
	jmp	short @@5	;@0D578
@@4:	mov	bx, word ptr [bp+4]	;@0D57A
	les	bx, dword ptr [bx+12h]	;@0D57D
	mov	word ptr es:[bx], 0	;@0D580
@@5:	push	word ptr [bp+4]	;@0D585
	call	RH0826	;@0D588
@@6:	xor	ax, ax	;@0D58B
@@7:	leave	;@0D58D
	ret	2	;@0D58E
RH0DCB:	push	bp	;@0D591
	mov	bp, sp	;@0D592
	mov	bx, word ptr [bp+4]	;@0D594
	test	word ptr [bx+0Eh], 20h	;@0D597
	je	@@1	;@0D59C
	push	word ptr [bp+4]	;@0D59E
	call	RH_TRY_FLAG20	;@0D5A1
	or	ax, ax	;@0D5A4
	jne	@@1	;@0D5A6
	xor	ax, ax	;@0D5A8
	jmp	short @@3	;@0D5AA
@@1:	mov	bx, word ptr [bp+4]	;@0D5AC
	test	word ptr [bx+0Eh], 40h	;@0D5AF
	je	@@2	;@0D5B4
	push	word ptr [bp+4]	;@0D5B6
	call	RH_TRY_FLAG40	;@0D5B9
	or	ax, ax	;@0D5BC
	jne	@@2	;@0D5BE
	xor	ax, ax	;@0D5C0
	jmp	short @@3	;@0D5C2
@@2:	mov	ax, 1002h	;@0D5C4
@@3:	pop	bp	;@0D5C7
	ret	2	;@0D5C8
RECLAIM_FOR_SPACE:	push	bp	;@0D5CB
	mov	bp, sp	;@0D5CC
	sub	sp, 4	;@0D5CE
	mov	byte ptr [bp-3], 1	;@0D5D1
	mov	ax, word ptr [bp+8]	;@0D5D5
	mov	word ptr [bp-2], ax	;@0D5D8
@@1:	mov	bx, word ptr [bp-2]	;@0D5DB
	test	word ptr [bx+0Eh], 801Ch	;@0D5DE
	jne	@@6	;@0D5E3
	push	word ptr [bp-2]	;@0D5E5
	call	RH0DCB	;@0D5E8
	or	ax, ax	;@0D5EB
	jne	@@3	;@0D5ED
	mov	ax, word ptr ds:[1Eh]	;@0D5EF
	mov	dx, word ptr ds:[1Ch]	;@0D5F2
	cmp	ax, word ptr [bp+0Ch]	;@0D5F6
	jb	@@3	;@0D5F9
	jne	@@2	;@0D5FB
	cmp	dx, word ptr [bp+0Ah]	;@0D5FD
	jb	@@3	;@0D600
@@2:	xor	ax, ax	;@0D602
	jmp	short @@8	;@0D604
@@3:	mov	bx, word ptr [bp-2]	;@0D606
	cmp	word ptr [bx+8], 0	;@0D609
	jne	@@6	;@0D60D
	jmp	short @@5	;@0D60F
@@4:	mov	bx, word ptr [bp-2]	;@0D611
	mov	ax, word ptr [bx+0Ah]	;@0D614
	mov	word ptr [bp-2], ax	;@0D617
@@5:	mov	bx, word ptr [bp-2]	;@0D61A
	cmp	word ptr [bx+8], 0	;@0D61D
	je	@@4	;@0D621
	mov	ax, word ptr [bx+8]	;@0D623
	mov	word ptr [bp-2], ax	;@0D626
@@6:	mov	bx, word ptr [bp-2]	;@0D629
	mov	ax, word ptr [bx+0Ah]	;@0D62C
	mov	word ptr [bp-2], ax	;@0D62F
	cmp	ax, word ptr [bp+4]	;@0D632
	jne	@@1	;@0D635
	cmp	byte ptr [bp-3], 0	;@0D637
	je	@@7	;@0D63B
	mov	ax, word ptr [bp+6]	;@0D63D
	mov	word ptr [bp-2], ax	;@0D640
	mov	byte ptr [bp-3], 0	;@0D643
	jmp	@@1	;@0D647
@@7:	mov	ax, 1000h	;@0D649
@@8:	leave	;@0D64C
	ret	0Ah	;@0D64D
GATHER_FREE_AT_HIGH_END:	push	bp	;@0D650
	mov	bp, sp	;@0D651
	sub	sp, 0Ch	;@0D653
	mov	ax, word ptr [bp+4]	;@0D656
	mov	word ptr [bp-2], ax	;@0D659
	mov	word ptr [bp-4], 0	;@0D65C
	mov	word ptr [bp-6], 0	;@0D661
	jmp	short @@2	;@0D666
@@1:	mov	bx, word ptr [bp-2]	;@0D668
	mov	ax, word ptr [bx+8]	;@0D66B
	mov	word ptr [bp-2], ax	;@0D66E
	mov	bx, word ptr [bp-2]	;@0D671
	test	word ptr [bx+0Eh], 4	;@0D674
	je	@@2	;@0D679
	mov	ax, word ptr [bx+6]	;@0D67B
	mov	dx, word ptr [bx+4]	;@0D67E
	add	word ptr [bp-6], dx	;@0D681
	adc	word ptr [bp-4], ax	;@0D684
@@2:	mov	ax, word ptr [bp-2]	;@0D687
	cmp	ax, word ptr [bp+6]	;@0D68A
	je	@@3	;@0D68D
	mov	ax, word ptr [bp-4]	;@0D68F
	mov	dx, word ptr [bp-6]	;@0D692
	cmp	ax, word ptr [bp+0Ah]	;@0D695
	jb	@@1	;@0D698
	jne	@@3	;@0D69A
	cmp	dx, word ptr [bp+8]	;@0D69C
	jb	@@1	;@0D69F
@@3:	mov	ax, word ptr [bp-6]	;@0D6A1
	or	ax, word ptr [bp-4]	;@0D6A4
	jne	@@4	;@0D6A7
	jmp	@@11	;@0D6A9
@@4:	mov	bx, word ptr [bp-2]	;@0D6AC
	mov	ax, word ptr [bx+2]	;@0D6AF
	mov	dx, word ptr [bx]	;@0D6B2
	mov	word ptr [bp-8], ax	;@0D6B4
	mov	word ptr [bp-0Ah], dx	;@0D6B7
	mov	ax, word ptr [bp-2]	;@0D6BA
	mov	word ptr [bp-0Ch], ax	;@0D6BD
	mov	bx, word ptr ds:[16h]	;@0D6C0
	mov	ax, word ptr [bx+8]	;@0D6C4
	mov	word ptr ds:[16h], ax	;@0D6C7
	jmp	short @@10	;@0D6CA
@@5:	mov	bx, word ptr [bp-2]	;@0D6CC
	test	word ptr [bx+0Eh], 4	;@0D6CF
	je	@@6	;@0D6D4
	mov	ax, word ptr [bx+0Ah]	;@0D6D6
	mov	word ptr [bp-0Ch], ax	;@0D6D9
	push	word ptr [bp-2]	;@0D6DC
	call	RHUNLINK	;@0D6DF
	push	word ptr [bp-2]	;@0D6E2
	call	RRETNDES	;@0D6E5
	mov	ax, word ptr [bp-0Ch]	;@0D6E8
	jmp	short @@9	;@0D6EB
@@6:	mov	bx, word ptr [bp-2]	;@0D6ED
	mov	ax, word ptr [bx+2]	;@0D6F0
	mov	dx, word ptr [bx]	;@0D6F3
	cmp	ax, word ptr [bp-8]	;@0D6F5
	jne	@@7	;@0D6F8
	cmp	dx, word ptr [bp-0Ah]	;@0D6FA
	je	@@8	;@0D6FD
@@7:	push	word ptr [bp-2]	;@0D6FF
	push	word ptr [bp-8]	;@0D702
	push	word ptr [bp-0Ah]	;@0D705
	call	word ptr ds:[30h]	;@0D708
@@8:	mov	bx, word ptr [bp-2]	;@0D70C
	mov	ax, word ptr [bx+6]	;@0D70F
	mov	dx, word ptr [bx+4]	;@0D712
	add	word ptr [bp-0Ah], dx	;@0D715
	adc	word ptr [bp-8], ax	;@0D718
	mov	ax, word ptr [bx+0Ah]	;@0D71B
@@9:	mov	word ptr [bp-2], ax	;@0D71E
@@10:	mov	ax, word ptr [bp-2]	;@0D721
	cmp	ax, word ptr [bp+4]	;@0D724
	jne	@@5	;@0D727
	mov	bx, word ptr [bp-2]	;@0D729
	push	word ptr [bx+8]	;@0D72C
	call	RNEWNODE	;@0D72F
	push	ax	;@0D732
	call	RHLINK	;@0D733
	mov	bx, word ptr [bp-2]	;@0D736
	mov	ax, word ptr [bx+8]	;@0D739
	mov	word ptr [bp-2], ax	;@0D73C
	mov	bx, word ptr [bp-2]	;@0D73F
	mov	ax, word ptr [bp-4]	;@0D742
	mov	dx, word ptr [bp-6]	;@0D745
	mov	word ptr [bx+6], ax	;@0D748
	mov	word ptr [bx+4], dx	;@0D74B
	mov	ax, word ptr [bp-8]	;@0D74E
	mov	dx, word ptr [bp-0Ah]	;@0D751
	mov	word ptr [bx+2], ax	;@0D754
	mov	word ptr [bx], dx	;@0D757
	push	word ptr [bp-2]	;@0D759
	call	ADD_FREE_NODE	;@0D75C
	mov	ax, word ptr [bp-2]	;@0D75F
	mov	word ptr ds:[0Eh], ax	;@0D762
	mov	ax, word ptr [bp-2]	;@0D765
	mov	word ptr ds:[20h], ax	;@0D768
	mov	bx, word ptr ds:[16h]	;@0D76B
	mov	ax, word ptr [bx+0Ah]	;@0D76F
	mov	word ptr ds:[16h], ax	;@0D772
@@11:	mov	ax, word ptr [bp-4]	;@0D775
	mov	dx, word ptr [bp-6]	;@0D778
	cmp	ax, word ptr [bp+0Ah]	;@0D77B
	ja	@@13	;@0D77E
	jb	@@12	;@0D780
	cmp	dx, word ptr [bp+8]	;@0D782
	jae	@@13	;@0D785
@@12:	xor	ax, ax	;@0D787
	jmp	short @@14	;@0D789
@@13:	mov	ax, word ptr [bp-2]	;@0D78B
@@14:	leave	;@0D78E
	ret	8	;@0D78F
GATHER_FREE_AT_LOW_END:	push	bp	;@0D792
	mov	bp, sp	;@0D793
	sub	sp, 0Ch	;@0D795
	mov	ax, word ptr [bp+6]	;@0D798
	mov	word ptr [bp-2], ax	;@0D79B
	mov	word ptr [bp-4], 0	;@0D79E
	mov	word ptr [bp-6], 0	;@0D7A3
	jmp	short @@3	;@0D7A8
@@1:	mov	bx, word ptr [bp-2]	;@0D7AA
	test	word ptr [bx+0Eh], 4	;@0D7AD
	je	@@2	;@0D7B2
	mov	ax, word ptr [bx+6]	;@0D7B4
	mov	dx, word ptr [bx+4]	;@0D7B7
	add	word ptr [bp-6], dx	;@0D7BA
	adc	word ptr [bp-4], ax	;@0D7BD
@@2:	mov	bx, word ptr [bp-2]	;@0D7C0
	mov	ax, word ptr [bx+0Ah]	;@0D7C3
	mov	word ptr [bp-2], ax	;@0D7C6
@@3:	mov	ax, word ptr [bp-2]	;@0D7C9
	cmp	ax, word ptr [bp+4]	;@0D7CC
	je	@@4	;@0D7CF
	mov	ax, word ptr [bp-4]	;@0D7D1
	mov	dx, word ptr [bp-6]	;@0D7D4
	cmp	ax, word ptr [bp+0Ah]	;@0D7D7
	jb	@@1	;@0D7DA
	jne	@@4	;@0D7DC
	cmp	dx, word ptr [bp+8]	;@0D7DE
	jb	@@1	;@0D7E1
@@4:	mov	ax, word ptr [bp-6]	;@0D7E3
	or	ax, word ptr [bp-4]	;@0D7E6
	jne	@@5	;@0D7E9
	jmp	@@11	;@0D7EB
@@5:	mov	bx, word ptr [bp-2]	;@0D7EE
	mov	ax, word ptr [bx+2]	;@0D7F1
	mov	dx, word ptr [bx]	;@0D7F4
	mov	word ptr [bp-8], ax	;@0D7F6
	mov	word ptr [bp-0Ah], dx	;@0D7F9
	mov	ax, word ptr [bp-2]	;@0D7FC
	mov	word ptr [bp-0Ch], ax	;@0D7FF
	mov	bx, word ptr ds:[16h]	;@0D802
	mov	ax, word ptr [bx+8]	;@0D806
	mov	word ptr ds:[16h], ax	;@0D809
	jmp	short @@10	;@0D80C
@@6:	mov	bx, word ptr [bp-2]	;@0D80E
	mov	ax, word ptr [bx+8]	;@0D811
	mov	word ptr [bp-0Ch], ax	;@0D814
	mov	bx, word ptr [bp-0Ch]	;@0D817
	test	word ptr [bx+0Eh], 4	;@0D81A
	je	@@7	;@0D81F
	push	word ptr [bp-0Ch]	;@0D821
	call	RHUNLINK	;@0D824
	push	word ptr [bp-0Ch]	;@0D827
	call	RRETNDES	;@0D82A
	jmp	short @@10	;@0D82D
@@7:	mov	bx, word ptr [bp-0Ch]	;@0D82F
	mov	ax, word ptr [bx+6]	;@0D832
	mov	dx, word ptr [bx+4]	;@0D835
	sub	word ptr [bp-0Ah], dx	;@0D838
	sbb	word ptr [bp-8], ax	;@0D83B
	mov	ax, word ptr [bx+2]	;@0D83E
	mov	dx, word ptr [bx]	;@0D841
	cmp	ax, word ptr [bp-8]	;@0D843
	jne	@@8	;@0D846
	cmp	dx, word ptr [bp-0Ah]	;@0D848
	je	@@9	;@0D84B
@@8:	push	word ptr [bp-0Ch]	;@0D84D
	push	word ptr [bp-8]	;@0D850
	push	word ptr [bp-0Ah]	;@0D853
	call	word ptr ds:[32h]	;@0D856
@@9:	mov	ax, word ptr [bp-0Ch]	;@0D85A
	mov	word ptr [bp-2], ax	;@0D85D
@@10:	mov	ax, word ptr [bp-0Ch]	;@0D860
	cmp	ax, word ptr [bp+6]	;@0D863
	jne	@@6	;@0D866
	mov	bx, word ptr [bp-2]	;@0D868
	push	word ptr [bx+8]	;@0D86B
	call	RNEWNODE	;@0D86E
	push	ax	;@0D871
	call	RHLINK	;@0D872
	mov	bx, word ptr [bp-2]	;@0D875
	mov	ax, word ptr [bx+8]	;@0D878
	mov	word ptr [bp-2], ax	;@0D87B
	mov	bx, word ptr [bp-2]	;@0D87E
	mov	ax, word ptr [bp-4]	;@0D881
	mov	dx, word ptr [bp-6]	;@0D884
	mov	word ptr [bx+6], ax	;@0D887
	mov	word ptr [bx+4], dx	;@0D88A
	mov	ax, word ptr [bp-8]	;@0D88D
	mov	dx, word ptr [bp-0Ah]	;@0D890
	sub	dx, word ptr [bp-6]	;@0D893
	sbb	ax, word ptr [bp-4]	;@0D896
	mov	word ptr [bx+2], ax	;@0D899
	mov	word ptr [bx], dx	;@0D89C
	push	word ptr [bp-2]	;@0D89E
	call	ADD_FREE_NODE	;@0D8A1
	mov	ax, word ptr [bp-2]	;@0D8A4
	mov	word ptr ds:[0Eh], ax	;@0D8A7
	mov	ax, word ptr [bp-2]	;@0D8AA
	mov	word ptr ds:[20h], ax	;@0D8AD
	mov	bx, word ptr ds:[16h]	;@0D8B0
	mov	ax, word ptr [bx+0Ah]	;@0D8B4
	mov	word ptr ds:[16h], ax	;@0D8B7
@@11:	mov	ax, word ptr [bp-4]	;@0D8BA
	mov	dx, word ptr [bp-6]	;@0D8BD
	cmp	ax, word ptr [bp+0Ah]	;@0D8C0
	ja	@@13	;@0D8C3
	jb	@@12	;@0D8C5
	cmp	dx, word ptr [bp+8]	;@0D8C7
	jae	@@13	;@0D8CA
@@12:	xor	ax, ax	;@0D8CC
	jmp	short @@14	;@0D8CE
@@13:	mov	ax, word ptr [bp-2]	;@0D8D0
@@14:	leave	;@0D8D3
	ret	8	;@0D8D4
HEAP_ALLOC_NODE:	push	bp	;@0D8D7
	mov	bp, sp	;@0D8D8
	sub	sp, 6	;@0D8DA
	mov	word ptr [bp-2], 0	;@0D8DD
	push	word ptr [bp+4]	;@0D8E2
	call	RH_ROUND_REQUEST	;@0D8E5
	mov	word ptr [bp-4], dx	;@0D8E8
	mov	word ptr [bp-6], ax	;@0D8EB
	test	byte ptr ds:[9], 4	;@0D8EE
	je	@@2	;@0D8F3
	mov	ax, word ptr ds:[1Eh]	;@0D8F5
	mov	dx, word ptr ds:[1Ch]	;@0D8F8
	cmp	ax, word ptr [bp-4]	;@0D8FC
	ja	@@4	;@0D8FF
	jb	@@1	;@0D901
	cmp	dx, word ptr [bp-6]	;@0D903
	jae	@@4	;@0D906
@@1:	push	word ptr [bp-4]	;@0D908
	push	word ptr [bp-6]	;@0D90B
	push	word ptr ds:[0Eh]	;@0D90E
	push	word ptr ds:[16h]	;@0D912
	push	word ptr ds:[18h]	;@0D916
	call	RECLAIM_FOR_SPACE	;@0D91A
	or	ax, ax	;@0D91D
	je	@@4	;@0D91F
	xor	ax, ax	;@0D921
	jmp	@@15	;@0D923
@@2:	mov	ax, word ptr ds:[1Eh]	;@0D926
	mov	dx, word ptr ds:[1Ch]	;@0D929
	cmp	ax, word ptr [bp-4]	;@0D92D
	ja	@@4	;@0D930
	jb	@@3	;@0D932
	cmp	dx, word ptr [bp-6]	;@0D934
	jae	@@4	;@0D937
@@3:	xor	ax, ax	;@0D939
	jmp	@@15	;@0D93B
@@4:	mov	ax, word ptr ds:[20h]	;@0D93E
	mov	word ptr [bp-2], ax	;@0D941
	mov	bx, word ptr [bp-2]	;@0D944
	mov	ax, word ptr [bx+6]	;@0D947
	mov	dx, word ptr [bx+4]	;@0D94A
	cmp	ax, word ptr [bp-4]	;@0D94D
	jb	@@6	;@0D950
	jne	@@5	;@0D952
	cmp	dx, word ptr [bp-6]	;@0D954
	jb	@@6	;@0D957
@@5:	push	word ptr [bp-2]	;@0D959
	push	word ptr [bp-4]	;@0D95C
	push	word ptr [bp-6]	;@0D95F
	push	0	;@0D962
	call	RHSLICE	;@0D964
	jmp	@@14	;@0D967
@@6:	mov	bx, word ptr ds:[14h]	;@0D96A
	jmp	short @@12	;@0D96E
@@7:	mov	bx, word ptr [bp-2]	;@0D970
	mov	ax, word ptr [bx+6]	;@0D973
	mov	dx, word ptr [bx+4]	;@0D976
	cmp	ax, word ptr [bp-4]	;@0D979
	jb	@@9	;@0D97C
	jne	@@8	;@0D97E
	cmp	dx, word ptr [bp-6]	;@0D980
	jb	@@9	;@0D983
@@8:	push	word ptr [bp-2]	;@0D985
	push	word ptr [bp-4]	;@0D988
	push	word ptr [bp-6]	;@0D98B
	push	0	;@0D98E
	call	RHSLICE	;@0D990
	jmp	short @@14	;@0D993
@@9:	mov	bx, word ptr [bp-2]	;@0D995
	mov	ax, word ptr [bx+6]	;@0D998
	mov	dx, word ptr [bx+4]	;@0D99B
	mov	bx, word ptr ds:[20h]	;@0D99E
	cmp	ax, word ptr [bx+6]	;@0D9A2
	jb	@@11	;@0D9A5
	ja	@@10	;@0D9A7
	cmp	dx, word ptr [bx+4]	;@0D9A9
	jbe	@@11	;@0D9AC
@@10:	mov	ax, word ptr [bp-2]	;@0D9AE
	mov	word ptr ds:[20h], ax	;@0D9B1
@@11:	mov	bx, word ptr [bp-2]	;@0D9B4
@@12:	mov	ax, word ptr [bx+14h]	;@0D9B7
	mov	word ptr [bp-2], ax	;@0D9BA
	mov	ax, word ptr [bp-2]	;@0D9BD
	cmp	ax, word ptr ds:[14h]	;@0D9C0
	jne	@@7	;@0D9C4
	push	word ptr [bp-4]	;@0D9C6
	push	word ptr [bp-6]	;@0D9C9
	call	word ptr ds:[2Ah]	;@0D9CC
	mov	word ptr [bp-2], ax	;@0D9D0
	or	ax, ax	;@0D9D3
	je	@@13	;@0D9D5
	push	word ptr [bp-2]	;@0D9D7
	push	word ptr [bp-4]	;@0D9DA
	push	word ptr [bp-6]	;@0D9DD
	push	0	;@0D9E0
	call	RHSLICE	;@0D9E2
	jmp	short @@14	;@0D9E5
@@13:	xor	ax, ax	;@0D9E7
	jmp	short @@15	;@0D9E9
@@14:	mov	bx, word ptr [bp-2]	;@0D9EB
	mov	ax, word ptr [bp+4]	;@0D9EE
	mov	word ptr [bx+0Ch], ax	;@0D9F1
	push	word ptr [bp-2]	;@0D9F4
	call	RHSETCUR	;@0D9F7
	mov	ax, word ptr [bp-2]	;@0D9FA
@@15:	leave	;@0D9FD
	ret	2	;@0D9FE
SHRINK_NODE:	push	bp	;@0DA01
	mov	bp, sp	;@0DA02
	sub	sp, 0Ah	;@0DA04
	push	word ptr [bp+4]	;@0DA07
	call	RH_ROUND_REQUEST	;@0DA0A
	mov	word ptr [bp-2], dx	;@0DA0D
	mov	word ptr [bp-4], ax	;@0DA10
	mov	bx, word ptr [bp+6]	;@0DA13
	mov	ax, word ptr [bx+6]	;@0DA16
	mov	dx, word ptr [bx+4]	;@0DA19
	sub	dx, word ptr [bp-4]	;@0DA1C
	sbb	ax, word ptr [bp-2]	;@0DA1F
	mov	word ptr [bp-6], ax	;@0DA22
	mov	word ptr [bp-8], dx	;@0DA25
	call	RNEWNODE	;@0DA28
	mov	word ptr [bp-0Ah], ax	;@0DA2B
	mov	bx, word ptr [bp-0Ah]	;@0DA2E
	mov	ax, word ptr [bp-6]	;@0DA31
	mov	dx, word ptr [bp-8]	;@0DA34
	mov	word ptr [bx+6], ax	;@0DA37
	mov	word ptr [bx+4], dx	;@0DA3A
	mov	bx, word ptr [bp+6]	;@0DA3D
	mov	ax, word ptr [bp-2]	;@0DA40
	mov	dx, word ptr [bp-4]	;@0DA43
	mov	word ptr [bx+6], ax	;@0DA46
	mov	word ptr [bx+4], dx	;@0DA49
	mov	ax, word ptr [bx+2]	;@0DA4C
	mov	dx, word ptr [bx]	;@0DA4F
	add	dx, word ptr [bp-4]	;@0DA51
	adc	ax, word ptr [bp-2]	;@0DA54
	mov	bx, word ptr [bp-0Ah]	;@0DA57
	mov	word ptr [bx+2], ax	;@0DA5A
	mov	word ptr [bx], dx	;@0DA5D
	push	word ptr [bp+6]	;@0DA5F
	push	word ptr [bp-0Ah]	;@0DA62
	call	RHLINK	;@0DA65
	mov	bx, word ptr [bp-0Ah]	;@0DA68
	mov	word ptr [bx+0Eh], 4	;@0DA6B
	mov	ax, word ptr [bx+0Ah]	;@0DA70
	cmp	ax, word ptr ds:[16h]	;@0DA73
	jne	@@1	;@0DA77
	mov	ax, word ptr [bp-0Ah]	;@0DA79
	mov	word ptr ds:[16h], ax	;@0DA7C
@@1:	push	word ptr [bp-0Ah]	;@0DA7F
	call	ADD_FREE_NODE	;@0DA82
	push	word ptr [bp-0Ah]	;@0DA85
	call	RH_COALESCE_FREE	;@0DA88
	mov	bx, word ptr [bp+6]	;@0DA8B
	mov	ax, word ptr [bp+4]	;@0DA8E
	mov	word ptr [bx+0Ch], ax	;@0DA91
	push	word ptr [bp+6]	;@0DA94
	call	SET_NODE_DESCRIPTOR	;@0DA97
	leave	;@0DA9A
	ret	4	;@0DA9B
SWAP_WITH_FREE_NODE:	push	bp	;@0DA9E
	mov	bp, sp	;@0DA9F
	mov	al, byte ptr [bp+4]	;@0DAA1
	mov	byte ptr [bp+4], al	;@0DAA4
	push	word ptr [bp+8]	;@0DAA7
	mov	bx, word ptr [bp+6]	;@0DAAA
	push	word ptr [bx+2]	;@0DAAD
	push	word ptr [bx]	;@0DAB0
	call	word ptr ds:[30h]	;@0DAB2
	push	word ptr [bp+6]	;@0DAB6
	call	RHSWAP	;@0DAB9
	push	word ptr [bp+6]	;@0DABC
	call	RH_COALESCE_FREE	;@0DABF
	mov	ax, word ptr ds:[16h]	;@0DAC2
	cmp	ax, word ptr [bp+6]	;@0DAC5
	jne	@@1	;@0DAC8
	mov	ax, word ptr [bp+8]	;@0DACA
	mov	word ptr ds:[16h], ax	;@0DACD
@@1:	pop	bp	;@0DAD0
	ret	6	;@0DAD1
RESIZE_NODE:	push	bp	;@0DAD4
	mov	bp, sp	;@0DAD5
	sub	sp, 14h	;@0DAD7
	push	word ptr [bp+4]	;@0DADA
	call	RH_ROUND_REQUEST	;@0DADD
	mov	word ptr [bp-2], dx	;@0DAE0
	mov	word ptr [bp-4], ax	;@0DAE3
	mov	bx, word ptr [bp+6]	;@0DAE6
	mov	ax, word ptr [bp-2]	;@0DAE9
	mov	dx, word ptr [bp-4]	;@0DAEC
	sub	dx, word ptr [bx+4]	;@0DAEF
	sbb	ax, word ptr [bx+6]	;@0DAF2
	mov	word ptr [bp-6], ax	;@0DAF5
	mov	word ptr [bp-8], dx	;@0DAF8
	mov	byte ptr [bp-0Bh], 0	;@0DAFB
	mov	ax, word ptr ds:[1Eh]	;@0DAFF
	mov	dx, word ptr ds:[1Ch]	;@0DB02
	cmp	ax, word ptr [bp-6]	;@0DB06
	ja	@@3	;@0DB09
	jb	@@1	;@0DB0B
	cmp	dx, word ptr [bp-8]	;@0DB0D
	jae	@@3	;@0DB10
@@1:	mov	bx, word ptr [bp+6]	;@0DB12
	mov	ax, word ptr [bx+0Ah]	;@0DB15
	mov	word ptr [bp-0Ah], ax	;@0DB18
	cmp	ax, word ptr ds:[18h]	;@0DB1B
	je	@@2	;@0DB1F
	push	word ptr [bp-6]	;@0DB21
	push	word ptr [bp-8]	;@0DB24
	push	word ptr [bp-0Ah]	;@0DB27
	push	word ptr [bp-0Ah]	;@0DB2A
	push	word ptr ds:[18h]	;@0DB2D
	call	RECLAIM_FOR_SPACE	;@0DB31
	or	ax, ax	;@0DB34
	je	@@3	;@0DB36
@@2:	push	word ptr [bp-6]	;@0DB38
	push	word ptr [bp-8]	;@0DB3B
	push	word ptr ds:[0Eh]	;@0DB3E
	push	word ptr ds:[16h]	;@0DB42
	push	word ptr ds:[18h]	;@0DB46
	call	RECLAIM_FOR_SPACE	;@0DB4A
	or	ax, ax	;@0DB4D
	je	@@3	;@0DB4F
	xor	ax, ax	;@0DB51
	jmp	@@30	;@0DB53
@@3:	mov	bx, word ptr [bp+6]	;@0DB56
	mov	ax, word ptr [bx+0Ah]	;@0DB59
	mov	word ptr [bp-0Ah], ax	;@0DB5C
	mov	bx, word ptr [bp-0Ah]	;@0DB5F
	test	word ptr [bx+0Eh], 4	;@0DB62
	je	@@5	;@0DB67
	mov	ax, word ptr [bx+6]	;@0DB69
	mov	dx, word ptr [bx+4]	;@0DB6C
	cmp	ax, word ptr [bp-6]	;@0DB6F
	jb	@@5	;@0DB72
	je	@@4	;@0DB74
	jmp	@@21	;@0DB76
@@4:	cmp	dx, word ptr [bp-8]	;@0DB79
	jb	@@5	;@0DB7C
	jmp	@@21	;@0DB7E
@@5:	mov	bx, word ptr [bp+6]	;@0DB81
	mov	ax, word ptr [bx+8]	;@0DB84
	mov	word ptr [bp-0Ah], ax	;@0DB87
	mov	bx, word ptr [bp-0Ah]	;@0DB8A
	test	word ptr [bx+0Eh], 4	;@0DB8D
	je	@@7	;@0DB92
	mov	ax, word ptr [bx+6]	;@0DB94
	mov	dx, word ptr [bx+4]	;@0DB97
	cmp	ax, word ptr [bp-6]	;@0DB9A
	jb	@@7	;@0DB9D
	jne	@@6	;@0DB9F
	cmp	dx, word ptr [bp-8]	;@0DBA1
	jb	@@7	;@0DBA4
@@6:	push	word ptr [bp+6]	;@0DBA6
	push	word ptr [bp-0Ah]	;@0DBA9
	mov	al, byte ptr [bp-0Bh]	;@0DBAC
	push	ax	;@0DBAF
	call	SWAP_WITH_FREE_NODE	;@0DBB0
	jmp	@@21	;@0DBB3
@@7:	mov	ax, word ptr ds:[1Eh]	;@0DBB6
	mov	dx, word ptr ds:[1Ch]	;@0DBB9
	cmp	ax, word ptr [bp-2]	;@0DBBD
	jae	@@8	;@0DBC0
	jmp	@@17	;@0DBC2
@@8:	jne	@@9	;@0DBC5
	cmp	dx, word ptr [bp-4]	;@0DBC7
	jae	@@9	;@0DBCA
	jmp	@@17	;@0DBCC
@@9:	mov	ax, word ptr ds:[20h]	;@0DBCF
	mov	word ptr [bp-0Ah], ax	;@0DBD2
	mov	bx, word ptr [bp-0Ah]	;@0DBD5
	mov	ax, word ptr [bx+6]	;@0DBD8
	mov	dx, word ptr [bx+4]	;@0DBDB
	cmp	ax, word ptr [bp-2]	;@0DBDE
	jb	@@10	;@0DBE1
	jne	@@16	;@0DBE3
	cmp	dx, word ptr [bp-4]	;@0DBE5
	jae	@@16	;@0DBE8
@@10:	mov	bx, word ptr ds:[14h]	;@0DBEA
	jmp	short @@15	;@0DBEE
@@11:	mov	bx, word ptr [bp-0Ah]	;@0DBF0
	mov	ax, word ptr [bx+6]	;@0DBF3
	mov	dx, word ptr [bx+4]	;@0DBF6
	cmp	ax, word ptr [bp-2]	;@0DBF9
	jb	@@12	;@0DBFC
	jne	@@16	;@0DBFE
	cmp	dx, word ptr [bp-4]	;@0DC00
	jae	@@16	;@0DC03
@@12:	mov	bx, word ptr [bp-0Ah]	;@0DC05
	mov	ax, word ptr [bx+6]	;@0DC08
	mov	dx, word ptr [bx+4]	;@0DC0B
	mov	bx, word ptr ds:[20h]	;@0DC0E
	cmp	ax, word ptr [bx+6]	;@0DC12
	jb	@@14	;@0DC15
	ja	@@13	;@0DC17
	cmp	dx, word ptr [bx+4]	;@0DC19
	jbe	@@14	;@0DC1C
@@13:	mov	ax, word ptr [bp-0Ah]	;@0DC1E
	mov	word ptr ds:[20h], ax	;@0DC21
@@14:	mov	bx, word ptr [bp-0Ah]	;@0DC24
@@15:	mov	ax, word ptr [bx+14h]	;@0DC27
	mov	word ptr [bp-0Ah], ax	;@0DC2A
	mov	ax, word ptr [bp-0Ah]	;@0DC2D
	cmp	ax, word ptr ds:[14h]	;@0DC30
	jne	@@11	;@0DC34
	jmp	@@17	;@0DC36
@@16:	push	word ptr [bp-0Ah]	;@0DC39
	push	word ptr [bp-2]	;@0DC3C
	push	word ptr [bp-4]	;@0DC3F
	push	0	;@0DC42
	call	RHSLICE	;@0DC44
	mov	bx, word ptr ds:[16h]	;@0DC47
	mov	ax, word ptr [bx+8]	;@0DC4B
	mov	word ptr ds:[16h], ax	;@0DC4E
	mov	bx, word ptr [bp+6]	;@0DC51
	mov	ax, word ptr [bx+2]	;@0DC54
	mov	dx, word ptr [bx]	;@0DC57
	mov	word ptr [bp-0Eh], ax	;@0DC59
	mov	word ptr [bp-10h], dx	;@0DC5C
	mov	ax, word ptr [bx+0Ah]	;@0DC5F
	mov	dx, word ptr [bx+8]	;@0DC62
	mov	word ptr [bp-12h], ax	;@0DC65
	mov	word ptr [bp-14h], dx	;@0DC68
	push	word ptr [bp+6]	;@0DC6B
	mov	bx, word ptr [bp-0Ah]	;@0DC6E
	push	word ptr [bx+2]	;@0DC71
	push	word ptr [bx]	;@0DC74
	call	word ptr ds:[30h]	;@0DC76
	mov	bx, word ptr [bp-0Ah]	;@0DC7A
	mov	ax, word ptr [bp-0Eh]	;@0DC7D
	mov	dx, word ptr [bp-10h]	;@0DC80
	mov	word ptr [bx+2], ax	;@0DC83
	mov	word ptr [bx], dx	;@0DC86
	mov	bx, word ptr [bp+6]	;@0DC88
	mov	ax, word ptr [bx+6]	;@0DC8B
	mov	dx, word ptr [bx+4]	;@0DC8E
	mov	bx, word ptr [bp-0Ah]	;@0DC91
	mov	word ptr [bx+6], ax	;@0DC94
	mov	word ptr [bx+4], dx	;@0DC97
	mov	bx, word ptr [bp+6]	;@0DC9A
	mov	ax, word ptr [bp-2]	;@0DC9D
	mov	dx, word ptr [bp-4]	;@0DCA0
	mov	word ptr [bx+6], ax	;@0DCA3
	mov	word ptr [bx+4], dx	;@0DCA6
	mov	bx, word ptr [bp-0Ah]	;@0DCA9
	mov	bx, word ptr [bx+0Ah]	;@0DCAC
	mov	ax, word ptr [bp+6]	;@0DCAF
	mov	word ptr [bx+8], ax	;@0DCB2
	mov	bx, word ptr [bp+6]	;@0DCB5
	mov	bx, word ptr [bx+0Ah]	;@0DCB8
	mov	ax, word ptr [bp-0Ah]	;@0DCBB
	mov	word ptr [bx+8], ax	;@0DCBE
	mov	bx, word ptr [bp-0Ah]	;@0DCC1
	mov	bx, word ptr [bx+8]	;@0DCC4
	mov	ax, word ptr [bp+6]	;@0DCC7
	mov	word ptr [bx+0Ah], ax	;@0DCCA
	mov	bx, word ptr [bp+6]	;@0DCCD
	mov	bx, word ptr [bx+8]	;@0DCD0
	mov	ax, word ptr [bp-0Ah]	;@0DCD3
	mov	word ptr [bx+0Ah], ax	;@0DCD6
	mov	bx, word ptr [bp-0Ah]	;@0DCD9
	mov	ax, word ptr [bx+0Ah]	;@0DCDC
	mov	dx, word ptr [bx+8]	;@0DCDF
	mov	bx, word ptr [bp+6]	;@0DCE2
	mov	word ptr [bx+0Ah], ax	;@0DCE5
	mov	word ptr [bx+8], dx	;@0DCE8
	mov	bx, word ptr [bp-0Ah]	;@0DCEB
	mov	ax, word ptr [bp-12h]	;@0DCEE
	mov	dx, word ptr [bp-14h]	;@0DCF1
	mov	word ptr [bx+0Ah], ax	;@0DCF4
	mov	word ptr [bx+8], dx	;@0DCF7
	push	word ptr [bp-0Ah]	;@0DCFA
	call	ADD_FREE_NODE	;@0DCFD
	push	word ptr [bp-0Ah]	;@0DD00
	call	RH_COALESCE_FREE	;@0DD03
	jmp	@@29	;@0DD06
@@17:	mov	bx, word ptr [bp+6]	;@0DD09
	mov	ax, word ptr [bx+0Ah]	;@0DD0C
	mov	word ptr [bp-0Ah], ax	;@0DD0F
	cmp	ax, word ptr ds:[18h]	;@0DD12
	je	@@18	;@0DD16
	push	word ptr [bp-6]	;@0DD18
	push	word ptr [bp-8]	;@0DD1B
	push	word ptr [bp-0Ah]	;@0DD1E
	push	word ptr ds:[18h]	;@0DD21
	call	GATHER_FREE_AT_LOW_END	;@0DD25
	mov	word ptr [bp-0Ah], ax	;@0DD28
	or	ax, ax	;@0DD2B
	jne	@@21	;@0DD2D
@@18:	mov	ax, word ptr [bp+6]	;@0DD2F
	cmp	ax, word ptr ds:[16h]	;@0DD32
	je	@@19	;@0DD36
	push	word ptr [bp-6]	;@0DD38
	push	word ptr [bp-8]	;@0DD3B
	push	word ptr ds:[16h]	;@0DD3E
	push	word ptr [bp+6]	;@0DD42
	call	GATHER_FREE_AT_HIGH_END	;@0DD45
	mov	word ptr [bp-0Ah], ax	;@0DD48
	or	ax, ax	;@0DD4B
	je	@@20	;@0DD4D
	push	word ptr [bp+6]	;@0DD4F
	push	word ptr [bp-0Ah]	;@0DD52
	mov	al, byte ptr [bp-0Bh]	;@0DD55
	push	ax	;@0DD58
	call	SWAP_WITH_FREE_NODE	;@0DD59
	jmp	short @@21	;@0DD5C
@@19:	xor	ax, ax	;@0DD5E
	jmp	@@30	;@0DD60
@@20:	mov	bx, word ptr [bp+6]	;@0DD63
	mov	ax, word ptr [bx+8]	;@0DD66
	mov	word ptr [bp-0Ah], ax	;@0DD69
	push	word ptr [bp+6]	;@0DD6C
	push	word ptr [bp-0Ah]	;@0DD6F
	mov	al, byte ptr [bp-0Bh]	;@0DD72
	push	ax	;@0DD75
	call	SWAP_WITH_FREE_NODE	;@0DD76
	push	word ptr [bp-0Ah]	;@0DD79
	call	RH_COALESCE_FREE	;@0DD7C
@@21:	mov	bx, word ptr ds:[16h]	;@0DD7F
	mov	ax, word ptr [bx+8]	;@0DD83
	mov	word ptr ds:[16h], ax	;@0DD86
	mov	bx, word ptr [bp-0Ah]	;@0DD89
	mov	ax, word ptr [bx+6]	;@0DD8C
	mov	dx, word ptr [bx+4]	;@0DD8F
	cmp	ax, word ptr [bp-6]	;@0DD92
	jne	@@25	;@0DD95
	cmp	dx, word ptr [bp-8]	;@0DD97
	jne	@@25	;@0DD9A
	mov	ax, word ptr [bx+2]	;@0DD9C
	mov	dx, word ptr [bx]	;@0DD9F
	mov	bx, word ptr ds:[16h]	;@0DDA1
	cmp	ax, word ptr [bx+2]	;@0DDA5
	jb	@@24	;@0DDA8
	jne	@@22	;@0DDAA
	cmp	dx, word ptr [bx]	;@0DDAC
	jb	@@24	;@0DDAE
@@22:	mov	bx, word ptr [bp-0Ah]	;@0DDB0
	mov	ax, word ptr [bx+2]	;@0DDB3
	mov	dx, word ptr [bx]	;@0DDB6
	mov	bx, word ptr ds:[18h]	;@0DDB8
	cmp	ax, word ptr [bx+2]	;@0DDBC
	ja	@@24	;@0DDBF
	jb	@@23	;@0DDC1
	cmp	dx, word ptr [bx]	;@0DDC3
	jae	@@24	;@0DDC5
@@23:	push	word ptr [bp-0Ah]	;@0DDC7
	call	RHUNLINK	;@0DDCA
	mov	bx, word ptr ds:[14h]	;@0DDCD
	mov	ax, word ptr [bx+14h]	;@0DDD1
	mov	word ptr ds:[20h], ax	;@0DDD4
@@24:	push	word ptr [bp-0Ah]	;@0DDD7
	call	RRETNDES	;@0DDDA
	jmp	short @@28	;@0DDDD
@@25:	mov	bx, word ptr [bp-0Ah]	;@0DDDF
	mov	ax, word ptr [bp-6]	;@0DDE2
	mov	dx, word ptr [bp-8]	;@0DDE5
	sub	word ptr [bx+4], dx	;@0DDE8
	sbb	word ptr [bx+6], ax	;@0DDEB
	add	word ptr [bx], dx	;@0DDEE
	adc	word ptr [bx+2], ax	;@0DDF0
	mov	ax, word ptr [bx+2]	;@0DDF3
	mov	dx, word ptr [bx]	;@0DDF6
	mov	bx, word ptr ds:[16h]	;@0DDF8
	cmp	ax, word ptr [bx+2]	;@0DDFC
	jb	@@28	;@0DDFF
	jne	@@26	;@0DE01
	cmp	dx, word ptr [bx]	;@0DE03
	jb	@@28	;@0DE05
@@26:	mov	bx, word ptr [bp-0Ah]	;@0DE07
	mov	ax, word ptr [bx+2]	;@0DE0A
	mov	dx, word ptr [bx]	;@0DE0D
	mov	bx, word ptr ds:[18h]	;@0DE0F
	cmp	ax, word ptr [bx+2]	;@0DE13
	ja	@@28	;@0DE16
	jb	@@27	;@0DE18
	cmp	dx, word ptr [bx]	;@0DE1A
	jae	@@28	;@0DE1C
@@27:	mov	ax, word ptr [bp-6]	;@0DE1E
	mov	dx, word ptr [bp-8]	;@0DE21
	sub	word ptr ds:[1Ch], dx	;@0DE24
	sbb	word ptr ds:[1Eh], ax	;@0DE28
@@28:	mov	bx, word ptr [bp+6]	;@0DE2C
	mov	ax, word ptr [bp-2]	;@0DE2F
	mov	dx, word ptr [bp-4]	;@0DE32
	mov	word ptr [bx+6], ax	;@0DE35
	mov	word ptr [bx+4], dx	;@0DE38
@@29:	mov	bx, word ptr ds:[16h]	;@0DE3B
	mov	ax, word ptr [bx+0Ah]	;@0DE3F
	mov	word ptr ds:[16h], ax	;@0DE42
	mov	bx, word ptr [bp+6]	;@0DE45
	mov	ax, word ptr [bp+4]	;@0DE48
	mov	word ptr [bx+0Ch], ax	;@0DE4B
	push	word ptr [bp+6]	;@0DE4E
	call	RHSETCUR	;@0DE51
	push	word ptr [bp+6]	;@0DE54
	call	SET_NODE_DESCRIPTOR	;@0DE57
	mov	ax, word ptr [bp+6]	;@0DE5A
@@30:	leave	;@0DE5D
	ret	4	;@0DE5E
EXTEND_HEAP:	push	bp	;@0DE61
	mov	bp, sp	;@0DE62
	dec	sp	;@0DE64
	dec	sp	;@0DE65
	call	RNEWNODE	;@0DE66
	mov	word ptr [bp-2], ax	;@0DE69
	mov	bx, word ptr ds:[12h]	;@0DE6C
	mov	ax, word ptr [bx+2]	;@0DE70
	mov	dx, word ptr [bx]	;@0DE73
	mov	bx, word ptr [bp-2]	;@0DE75
	mov	word ptr [bx+2], ax	;@0DE78
	mov	word ptr [bx], dx	;@0DE7B
	mov	ax, word ptr [bp+6]	;@0DE7D
	mov	dx, word ptr [bp+4]	;@0DE80
	mov	word ptr [bx+6], ax	;@0DE83
	mov	word ptr [bx+4], dx	;@0DE86
	mov	bx, word ptr ds:[12h]	;@0DE89
	push	word ptr [bx+8]	;@0DE8D
	push	word ptr [bp-2]	;@0DE90
	call	RHLINK	;@0DE93
	mov	ax, word ptr [bp+6]	;@0DE96
	mov	dx, word ptr [bp+4]	;@0DE99
	add	word ptr ds:[4], dx	;@0DE9C
	adc	word ptr ds:[6], ax	;@0DEA0
	mov	bx, word ptr ds:[12h]	;@0DEA4
	add	word ptr [bx], dx	;@0DEA8
	adc	word ptr [bx+2], ax	;@0DEAA
	mov	ax, word ptr ds:[18h]	;@0DEAD
	cmp	ax, word ptr ds:[12h]	;@0DEB0
	jne	@@2	;@0DEB4
	push	word ptr [bp-2]	;@0DEB6
	call	ADD_FREE_NODE	;@0DEB9
	push	word ptr [bp-2]	;@0DEBC
	call	RH_COALESCE_FREE	;@0DEBF
	mov	bx, word ptr ds:[12h]	;@0DEC2
	mov	ax, word ptr [bx+8]	;@0DEC6
	mov	word ptr [bp-2], ax	;@0DEC9
	mov	bx, word ptr [bp-2]	;@0DECC
	mov	ax, word ptr [bx+6]	;@0DECF
	mov	dx, word ptr [bx+4]	;@0DED2
	mov	bx, word ptr ds:[20h]	;@0DED5
	cmp	ax, word ptr [bx+6]	;@0DED9
	jb	@@2	;@0DEDC
	ja	@@1	;@0DEDE
	cmp	dx, word ptr [bx+4]	;@0DEE0
	jbe	@@2	;@0DEE3
@@1:	mov	ax, word ptr [bp-2]	;@0DEE5
	mov	word ptr ds:[20h], ax	;@0DEE8
@@2:	mov	ax, word ptr [bp-2]	;@0DEEB
	leave	;@0DEEE
	ret	4	;@0DEEF
INIT_BANK:	push	bp	;@0DEF2
	mov	bp, sp	;@0DEF3
	dec	sp	;@0DEF5
	dec	sp	;@0DEF6
	cmp	word ptr [bp+6], 0	;@0DEF7
	je	@@1	;@0DEFB
	mov	ax, word ptr [bp+6]	;@0DEFD
	shl	ax, 3	;@0DF00
	mov	dx, word ptr ds:[396h]	;@0DF03
	add	dx, ax	;@0DF07
	mov	bx, word ptr [bp+6]	;@0DF09
	shl	bx, 1	;@0DF0C
	mov	word ptr [bx+396h], dx	;@0DF0E
	mov	bx, word ptr [bp+6]	;@0DF12
	shl	bx, 1	;@0DF15
	mov	ds, word ptr [bx+396h]	;@0DF17
@@1:	mov	ax, 5	;@0DF1B
	sub	ax, word ptr [bp+6]	;@0DF1E
	shl	ax, 6	;@0DF21
	mov	word ptr ds:[22h], ax	;@0DF24
	mov	ax, word ptr [bp+6]	;@0DF27
	shl	ax, 6	;@0DF2A
	mov	word ptr ds:[24h], ax	;@0DF2D
	mov	ax, word ptr [bp+0Eh]	;@0DF30
	mov	dx, word ptr [bp+0Ch]	;@0DF33
	mov	word ptr ds:[2], ax	;@0DF36
	mov	word ptr ds:[0], dx	;@0DF39
	mov	ax, word ptr [bp+0Ah]	;@0DF3D
	mov	dx, word ptr [bp+8]	;@0DF40
	mov	word ptr ds:[6], ax	;@0DF43
	mov	word ptr ds:[4], dx	;@0DF46
	mov	al, byte ptr [bp+6]	;@0DF4A
	mov	byte ptr ds:[8], al	;@0DF4D
	mov	ax, word ptr [bp+4]	;@0DF50
	mov	word ptr ds:[0Ah], ax	;@0DF53
	mov	word ptr ds:[26h], 0BA7h	;@0DF56
	mov	word ptr ds:[28h], 6A8h	;@0DF5C
	mov	word ptr ds:[0Ch], 1A7h	;@0DF62
	call	RNEWNODE	;@0DF68
	mov	word ptr [bp-2], ax	;@0DF6B
	mov	word ptr ds:[14h], ax	;@0DF6E
	mov	bx, word ptr [bp-2]	;@0DF71
	mov	ax, word ptr ds:[2]	;@0DF74
	mov	dx, word ptr ds:[0]	;@0DF77
	mov	word ptr [bx+2], ax	;@0DF7B
	mov	word ptr [bx], dx	;@0DF7E
	mov	word ptr [bx+0Eh], 8004h	;@0DF80
	mov	ax, word ptr [bp-2]	;@0DF85
	mov	word ptr [bx+8], ax	;@0DF88
	mov	word ptr [bx+0Ah], ax	;@0DF8B
	mov	ax, word ptr [bp-2]	;@0DF8E
	mov	word ptr [bx+12h], ax	;@0DF91
	mov	word ptr [bx+14h], ax	;@0DF94
	mov	word ptr [bx+6], 0	;@0DF97
	mov	word ptr [bx+4], 0	;@0DF9C
	call	RNEWNODE	;@0DFA1
	mov	word ptr [bp-2], ax	;@0DFA4
	mov	word ptr ds:[10h], ax	;@0DFA7
	mov	bx, word ptr [bp-2]	;@0DFAA
	mov	ax, word ptr ds:[2]	;@0DFAD
	mov	dx, word ptr ds:[0]	;@0DFB0
	mov	word ptr [bx+2], ax	;@0DFB4
	mov	word ptr [bx], dx	;@0DFB7
	mov	word ptr [bx+0Eh], 8000h	;@0DFB9
	mov	ax, word ptr [bp-2]	;@0DFBE
	mov	word ptr [bx+8], ax	;@0DFC1
	mov	word ptr [bx+0Ah], ax	;@0DFC4
	mov	word ptr [bx+6], 0	;@0DFC7
	mov	word ptr [bx+4], 0	;@0DFCC
	call	RNEWNODE	;@0DFD1
	mov	word ptr [bp-2], ax	;@0DFD4
	mov	word ptr ds:[0Eh], ax	;@0DFD7
	mov	word ptr ds:[16h], ax	;@0DFDA
	mov	bx, word ptr [bp-2]	;@0DFDD
	mov	ax, word ptr ds:[2]	;@0DFE0
	mov	dx, word ptr ds:[0]	;@0DFE3
	mov	word ptr [bx+2], ax	;@0DFE7
	mov	word ptr [bx], dx	;@0DFEA
	mov	ax, word ptr ds:[6]	;@0DFEC
	mov	dx, word ptr ds:[4]	;@0DFEF
	mov	word ptr [bx+6], ax	;@0DFF3
	mov	word ptr [bx+4], dx	;@0DFF6
	push	word ptr ds:[10h]	;@0DFF9
	push	word ptr [bp-2]	;@0DFFD
	call	RHLINK	;@0E000
	push	word ptr [bp-2]	;@0E003
	call	ADD_FREE_NODE	;@0E006
	mov	ax, word ptr [bp-2]	;@0E009
	mov	word ptr ds:[20h], ax	;@0E00C
	push	word ptr [bp-2]	;@0E00F
	call	RNEWNODE	;@0E012
	push	ax	;@0E015
	call	RHLINK	;@0E016
	mov	bx, word ptr [bp-2]	;@0E019
	mov	ax, word ptr [bx+0Ah]	;@0E01C
	mov	word ptr [bp-2], ax	;@0E01F
	mov	word ptr ds:[12h], ax	;@0E022
	mov	word ptr ds:[18h], ax	;@0E025
	mov	ax, word ptr ds:[2]	;@0E028
	mov	dx, word ptr ds:[0]	;@0E02B
	add	dx, word ptr ds:[4]	;@0E02F
	adc	ax, word ptr ds:[6]	;@0E033
	mov	bx, word ptr [bp-2]	;@0E037
	mov	word ptr [bx+2], ax	;@0E03A
	mov	word ptr [bx], dx	;@0E03D
	mov	word ptr [bx+6], 0	;@0E03F
	mov	word ptr [bx+4], 0	;@0E044
	mov	word ptr [bx+0Eh], 8000h	;@0E049
	leave	;@0E04E
	ret	0Ch	;@0E04F
NEW_BANK5_NODE:	push	bp	;@0E052
	mov	bp, sp	;@0E053
	dec	sp	;@0E055
	dec	sp	;@0E056
	call	RNEWNODE	;@0E057
	mov	word ptr [bp-2], ax	;@0E05A
	push	word ptr ds:[10h]	;@0E05D
	push	word ptr [bp-2]	;@0E061
	call	RHLINK	;@0E064
	mov	bx, word ptr [bp-2]	;@0E067
	mov	ax, word ptr [bp+4]	;@0E06A
	mov	word ptr [bx+0Ch], ax	;@0E06D
	mov	byte ptr [bx+17h], 4	;@0E070
	mov	byte ptr [bx+10h], 0	;@0E074
	mov	ax, word ptr [bp-2]	;@0E078
	leave	;@0E07B
	ret	2	;@0E07C
BCC_RESIDENT_RELEASE_CALLBACK:	push	bp	;@0E07F
	mov	bp, sp	;@0E080
	push	word ptr [bp+4]	;@0E082
	call	RRETNDES	;@0E085
	xor	ax, ax	;@0E088
	pop	bp	;@0E08A
	ret	2	;@0E08B
	push	bp	;@0E08E
	mov	bp, sp	;@0E08F
	push	ds	;@0E091
	mov	ax, 1A7h	;@0E092
	mov	ds, ax	;@0E095
	mov	ds, word ptr ds:[396h]	;@0E097
	push	0FFFFh	;@0E09B
	push	0FFFFh	;@0E09D
	push	word ptr ds:[16h]	;@0E09F
	push	word ptr ds:[18h]	;@0E0A3
	call	GATHER_FREE_AT_HIGH_END	;@0E0A7
	pop	ds	;@0E0AA
	pop	bp	;@0E0AB
	retf	;@0E0AC
	push	bp	;@0E0AD
	mov	bp, sp	;@0E0AE
	push	ds	;@0E0B0
	mov	ax, 1A7h	;@0E0B1
	mov	ds, ax	;@0E0B4
	push	0FFFFh	;@0E0B6
	call	far ptr PM_0E1C0	;@0E0B8
	pop	ds	;@0E0BD
	pop	bp	;@0E0BE
	retf	;@0E0BF
	push	bp	;@0E0C0
	mov	bp, sp	;@0E0C1
	sub	sp, 6	;@0E0C3
	push	ds	;@0E0C6
	mov	ax, 1A7h	;@0E0C7
	mov	ds, ax	;@0E0CA
	mov	ax, word ptr [bp+6]	;@0E0CC
	mov	dx, 10h	;@0E0CF
	mul	dx	;@0E0D2
	mov	word ptr [bp-6], ax	;@0E0D4
	mov	word ptr [bp-4], dx	;@0E0D7
	mov	ds, word ptr ds:[396h]	;@0E0DA
	mov	es, word ptr ds:[0Ch]	;@0E0DE
	mov	bx, word ptr ds:[12h]	;@0E0E2
	mov	ax, word ptr [bx]	;@0E0E6
	mov	word ptr es:[392h], ax	;@0E0E8
	mov	ax, word ptr [bx+2]	;@0E0EC
	mov	word ptr es:[394h], ax	;@0E0EF
	mov	ax, word ptr ds:[18h]	;@0E0F3
	cmp	ax, word ptr ds:[12h]	;@0E0F6
	je	@@1	;@0E0FA
	jmp	@@6	;@0E0FC
@@1:	mov	ax, word ptr ds:[1Eh]	;@0E0FF
	mov	dx, word ptr ds:[1Ch]	;@0E102
	cmp	ax, word ptr [bp-4]	;@0E106
	ja	@@3	;@0E109
	jb	@@2	;@0E10B
	cmp	dx, word ptr [bp-6]	;@0E10D
	jae	@@3	;@0E110
@@2:	push	word ptr [bp-4]	;@0E112
	push	word ptr [bp-6]	;@0E115
	push	word ptr ds:[0Eh]	;@0E118
	push	word ptr ds:[16h]	;@0E11C
	push	word ptr ds:[18h]	;@0E120
	call	RECLAIM_FOR_SPACE	;@0E124
	or	ax, ax	;@0E127
	je	@@3	;@0E129
	mov	ax, word ptr ds:[1Eh]	;@0E12B
	mov	dx, word ptr ds:[1Ch]	;@0E12E
	mov	word ptr [bp-4], ax	;@0E132
	mov	word ptr [bp-6], dx	;@0E135
@@3:	push	word ptr [bp-4]	;@0E138
	push	word ptr [bp-6]	;@0E13B
	push	word ptr ds:[16h]	;@0E13E
	push	word ptr ds:[18h]	;@0E142
	call	GATHER_FREE_AT_HIGH_END	;@0E146
	mov	bx, word ptr ds:[12h]	;@0E149
	mov	ax, word ptr [bx+8]	;@0E14D
	mov	word ptr [bp-2], ax	;@0E150
	mov	bx, word ptr [bp-2]	;@0E153
	test	word ptr [bx+0Eh], 4	;@0E156
	je	@@6	;@0E15B
	mov	ax, word ptr [bx+6]	;@0E15D
	mov	dx, word ptr [bx+4]	;@0E160
	cmp	ax, word ptr [bp-4]	;@0E163
	ja	@@5	;@0E166
	jne	@@4	;@0E168
	cmp	dx, word ptr [bp-6]	;@0E16A
	ja	@@5	;@0E16D
@@4:	mov	bx, word ptr [bp-2]	;@0E16F
	mov	ax, word ptr [bx+6]	;@0E172
	mov	dx, word ptr [bx+4]	;@0E175
	sub	dx, 10h	;@0E178
	sbb	ax, 0	;@0E17B
	mov	word ptr [bp-4], ax	;@0E17E
	mov	word ptr [bp-6], dx	;@0E181
@@5:	mov	ax, word ptr [bp-4]	;@0E184
	mov	dx, word ptr [bp-6]	;@0E187
	sub	word ptr ds:[1Ch], dx	;@0E18A
	sbb	word ptr ds:[1Eh], ax	;@0E18E
	mov	bx, word ptr [bp-2]	;@0E192
	sub	word ptr [bx+4], dx	;@0E195
	sbb	word ptr [bx+6], ax	;@0E198
	mov	ax, word ptr [bx+2]	;@0E19B
	mov	dx, word ptr [bx]	;@0E19E
	add	dx, word ptr [bx+4]	;@0E1A0
	adc	ax, word ptr [bx+6]	;@0E1A3
	mov	bx, word ptr ds:[12h]	;@0E1A6
	mov	word ptr [bx+2], ax	;@0E1AA
	mov	word ptr [bx], dx	;@0E1AD
	mov	ax, word ptr [bx+2]	;@0E1AF
	mov	dx, word ptr [bx]	;@0E1B2
	sub	dx, word ptr ds:[0]	;@0E1B4
	sbb	ax, word ptr ds:[2]	;@0E1B8
	mov	word ptr ds:[6], ax	;@0E1BC
	mov	word ptr ds:[4], dx	;@0E1BF
@@6:	mov	ax, word ptr ds:[0]	;@0E1C3
	mov	dx, word ptr ds:[2]	;@0E1C6
	add	ax, word ptr ds:[4]	;@0E1CA
	adc	dx, word ptr ds:[6]	;@0E1CE
	add	ax, 0Fh	;@0E1D2
	adc	dx, 0	;@0E1D5
	shr	dx, 1	;@0E1D8
	rcr	ax, 1	;@0E1DA
	shr	dx, 1	;@0E1DC
	rcr	ax, 1	;@0E1DE
	shr	dx, 1	;@0E1E0
	rcr	ax, 1	;@0E1E2
	shr	dx, 1	;@0E1E4
	rcr	ax, 1	;@0E1E6
	pop	ds	;@0E1E8
	leave	;@0E1E9
	retf	2	;@0E1EA
SHRINK_HEAP_TO:	push	bp	;@0E1ED
	mov	bp, sp	;@0E1EE
	sub	sp, 4	;@0E1F0
	push	ds	;@0E1F3
	mov	ax, 1A7h	;@0E1F4
	mov	ds, ax	;@0E1F7
	mov	ax, word ptr [bp+6]	;@0E1F9
	mov	word ptr [bp-2], 0	;@0E1FC
	mov	word ptr [bp-4], ax	;@0E201
	or	ax, word ptr [bp-2]	;@0E204
	jne	@@1	;@0E207
	mov	ax, word ptr ds:[394h]	;@0E209
	mov	dx, word ptr ds:[392h]	;@0E20C
	mov	word ptr [bp-2], ax	;@0E210
	mov	word ptr [bp-4], dx	;@0E213
@@1:	mov	ds, word ptr ds:[396h]	;@0E216
	mov	bx, word ptr ds:[12h]	;@0E21A
	mov	ax, word ptr [bx+2]	;@0E21E
	mov	dx, word ptr [bx]	;@0E221
	cmp	ax, word ptr [bp-2]	;@0E223
	ja	@@3	;@0E226
	jb	@@2	;@0E228
	cmp	dx, word ptr [bp-4]	;@0E22A
	jae	@@3	;@0E22D
@@2:	mov	bx, word ptr ds:[12h]	;@0E22F
	mov	ax, word ptr [bp-2]	;@0E233
	mov	dx, word ptr [bp-4]	;@0E236
	sub	dx, word ptr [bx]	;@0E239
	sbb	ax, word ptr [bx+2]	;@0E23B
	push	ax	;@0E23E
	push	dx	;@0E23F
	call	EXTEND_HEAP	;@0E240
@@3:	pop	ds	;@0E243
	leave	;@0E244
	retf	2	;@0E245
POOL_INIT:	push	bp	;@0E248
	mov	bp, sp	;@0E249
	dec	sp	;@0E24B
	dec	sp	;@0E24C
	push	ds	;@0E24D
	mov	ax, 1A7h	;@0E24E
	mov	ds, ax	;@0E251
	call	RH_PREPARE_DESCRIPTORS	;@0E253
	or	ax, ax	;@0E256
	jne	@@1	;@0E258
	mov	word ptr ds:[390h], 0	;@0E25A
	mov	ds, word ptr ds:[396h]	;@0E260
	push	word ptr [bp+6]	;@0E264
	call	HEAP_ALLOC_NODE	;@0E267
	mov	word ptr [bp-2], ax	;@0E26A
	or	ax, ax	;@0E26D
	je	@@1	;@0E26F
	mov	bx, word ptr [bp-2]	;@0E271
	mov	ax, word ptr [bp+0Ah]	;@0E274
	mov	dx, word ptr [bp+8]	;@0E277
	mov	word ptr [bx+14h], ax	;@0E27A
	mov	word ptr [bx+12h], dx	;@0E27D
	push	word ptr [bp-2]	;@0E280
	push	1	;@0E283
	call	NODE_SELECTOR	;@0E285
	xor	ax, ax	;@0E288
	jmp	short @@2	;@0E28A
@@1:	mov	ax, 1A7h	;@0E28C
	mov	ds, ax	;@0E28F
	mov	word ptr ds:[390h], 1000h	;@0E291
	call	dword ptr ds:[5EEh]	;@0E297
	mov	ax, 1000h	;@0E29B
@@2:	pop	ds	;@0E29E
	leave	;@0E29F
	retf	6	;@0E2A0
HEAP_ALLOC_HANDLE:	push	bp	;@0E2A3
	mov	bp, sp	;@0E2A4
	sub	sp, 6	;@0E2A6
	push	ds	;@0E2A9
	mov	ax, 1A7h	;@0E2AA
	mov	ds, ax	;@0E2AD
	call	RH_PREPARE_DESCRIPTORS	;@0E2AF
	or	ax, ax	;@0E2B2
	jne	@@2	;@0E2B4
	mov	word ptr ds:[390h], 0	;@0E2B6
	mov	ds, word ptr ds:[396h]	;@0E2BC
	call	HEAP_ALLOC_ITEM	;@0E2C0
	mov	word ptr [bp-4], dx	;@0E2C3
	mov	word ptr [bp-6], ax	;@0E2C6
	or	ax, word ptr [bp-4]	;@0E2C9
	je	@@2	;@0E2CC
	push	word ptr [bp+6]	;@0E2CE
	call	HEAP_ALLOC_NODE	;@0E2D1
	mov	word ptr [bp-2], ax	;@0E2D4
	or	ax, ax	;@0E2D7
	je	@@1	;@0E2D9
	mov	bx, word ptr [bp-2]	;@0E2DB
	mov	ax, word ptr [bp-4]	;@0E2DE
	mov	dx, word ptr [bp-6]	;@0E2E1
	mov	word ptr [bx+14h], ax	;@0E2E4
	mov	word ptr [bx+12h], dx	;@0E2E7
	push	word ptr [bp-2]	;@0E2EA
	push	1	;@0E2ED
	call	NODE_SELECTOR	;@0E2EF
	mov	bx, word ptr [bp-2]	;@0E2F2
	or	word ptr [bx+0Eh], 4000h	;@0E2F5
	mov	dx, word ptr [bp-4]	;@0E2FA
	mov	ax, word ptr [bp-6]	;@0E2FD
	jmp	short @@3	;@0E300
@@1:	mov	ds, word ptr cs:[295Fh]	;@0E302
	mov	ds, word ptr ds:[396h]	;@0E307
	push	word ptr [bp-4]	;@0E30B
	push	word ptr [bp-6]	;@0E30E
	call	HEAP_FREE_ITEM	;@0E311
@@2:	mov	ax, 1A7h	;@0E314
	mov	ds, ax	;@0E317
	mov	word ptr ds:[390h], 1000h	;@0E319
	call	dword ptr ds:[5EEh]	;@0E31F
	xor	dx, dx	;@0E323
	xor	ax, ax	;@0E325
@@3:	pop	ds	;@0E327
	leave	;@0E328
	retf	2	;@0E329
	push	bp	;@0E32C
	mov	bp, sp	;@0E32D
	sub	sp, 4	;@0E32F
	push	ds	;@0E332
	mov	ax, 1A7h	;@0E333
	mov	ds, ax	;@0E336
	les	bx, dword ptr [bp+6]	;@0E338
	push	word ptr es:[bx]	;@0E33B
	push	ss	;@0E33E
	lea	ax, [bp-2]	;@0E33F
	push	ax	;@0E342
	call	HANDLE_DESCRIPTOR_INFO	;@0E343
	mov	word ptr [bp-4], ax	;@0E346
	cmp	word ptr [bp-4], 5	;@0E349
	jge	@@6	;@0E34D
	mov	bx, word ptr [bp-4]	;@0E34F
	shl	bx, 1	;@0E352
	mov	ds, word ptr [bx+396h]	;@0E354
	les	bx, dword ptr [bp+6]	;@0E358
	push	word ptr es:[bx]	;@0E35B
	call	FREE_DESCRIPTOR	;@0E35E
	mov	bx, word ptr [bp-2]	;@0E361
	test	word ptr [bx+0Eh], 4000h	;@0E364
	je	@@4	;@0E369
	push	word ptr [bp+8]	;@0E36B
	push	word ptr [bp+6]	;@0E36E
	call	HEAP_FREE_ITEM	;@0E371
	jmp	short @@5	;@0E374
@@4:	les	bx, dword ptr [bp+6]	;@0E376
	mov	word ptr es:[bx], 0	;@0E379
@@5:	push	word ptr [bp-2]	;@0E37E
	call	word ptr ds:[28h]	;@0E381
	xor	ax, ax	;@0E385
	jmp	short @@7	;@0E387
@@6:	mov	word ptr ds:[390h], 1002h	;@0E389
	call	dword ptr ds:[5EEh]	;@0E38F
	mov	ax, 1002h	;@0E393
@@7:	pop	ds	;@0E396
	leave	;@0E397
	retf	4	;@0E398
FREE_TAG_NODES:	push	bp	;@0E39B
	mov	bp, sp	;@0E39C
	sub	sp, 6	;@0E39E
	push	ds	;@0E3A1
	mov	ax, 1A7h	;@0E3A2
	mov	ds, ax	;@0E3A5
	cmp	byte ptr [bp+6], 0	;@0E3A7
	jne	@@1	;@0E3AB
	mov	al, byte ptr ds:[38Eh]	;@0E3AD
	jmp	short @@2	;@0E3B0
@@1:	mov	al, byte ptr [bp+6]	;@0E3B2
@@2:	mov	byte ptr [bp-1], al	;@0E3B5
	mov	word ptr [bp-4], 0	;@0E3B8
	jmp	@@14	;@0E3BD
@@3:	mov	bx, word ptr [bp-4]	;@0E3C0
	shl	bx, 1	;@0E3C3
	mov	cx, word ptr [bx+396h]	;@0E3C5
	jcxz	@@4	;@0E3C9
	jmp	short @@5	;@0E3CB
@@4:	jmp	@@13	;@0E3CD
@@5:	mov	ds, cx	;@0E3D0
	mov	bx, word ptr ds:[10h]	;@0E3D2
	jmp	short @@12	;@0E3D6
@@6:	mov	bx, word ptr [bp-6]	;@0E3D8
	test	word ptr [bx+0Eh], 4	;@0E3DB
	jne	@@11	;@0E3E0
	mov	al, byte ptr [bx+10h]	;@0E3E2
	cmp	al, byte ptr [bp-1]	;@0E3E5
	jne	@@11	;@0E3E8
	les	bx, dword ptr [bx+12h]	;@0E3EA
	push	word ptr es:[bx]	;@0E3ED
	call	FREE_DESCRIPTOR	;@0E3F0
	mov	bx, word ptr [bp-6]	;@0E3F3
	test	word ptr [bx+0Eh], 4000h	;@0E3F6
	je	@@7	;@0E3FB
	push	word ptr [bx+14h]	;@0E3FD
	push	word ptr [bx+12h]	;@0E400
	call	HEAP_FREE_ITEM	;@0E403
	jmp	short @@8	;@0E406
@@7:	mov	bx, word ptr [bp-6]	;@0E408
	les	bx, dword ptr [bx+12h]	;@0E40B
	mov	word ptr es:[bx], 0	;@0E40E
@@8:	push	word ptr [bp-6]	;@0E413
	call	word ptr ds:[28h]	;@0E416
	mov	bx, word ptr [bp-6]	;@0E41A
	cmp	word ptr [bx+8], 0	;@0E41D
	jne	@@11	;@0E421
	jmp	short @@10	;@0E423
@@9:	mov	bx, word ptr [bp-6]	;@0E425
	mov	ax, word ptr [bx+0Ah]	;@0E428
	mov	word ptr [bp-6], ax	;@0E42B
@@10:	mov	bx, word ptr [bp-6]	;@0E42E
	cmp	word ptr [bx+8], 0	;@0E431
	je	@@9	;@0E435
	mov	ax, word ptr [bx+8]	;@0E437
	mov	word ptr [bp-6], ax	;@0E43A
@@11:	mov	bx, word ptr [bp-6]	;@0E43D
@@12:	mov	ax, word ptr [bx+0Ah]	;@0E440
	mov	word ptr [bp-6], ax	;@0E443
	mov	ax, word ptr [bp-6]	;@0E446
	cmp	ax, word ptr ds:[12h]	;@0E449
	jne	@@6	;@0E44D
	mov	ax, 1A7h	;@0E44F
	mov	ds, ax	;@0E452
@@13:	inc	word ptr [bp-4]	;@0E454
@@14:	cmp	word ptr [bp-4], 5	;@0E457
	jge	@@15	;@0E45B
	jmp	@@3	;@0E45D
@@15:	pop	ds	;@0E460
	leave	;@0E461
	retf	2	;@0E462
	push	bp	;@0E465
	mov	bp, sp	;@0E466
	sub	sp, 4	;@0E468
	push	ds	;@0E46B
	mov	ax, 1A7h	;@0E46C
	mov	ds, ax	;@0E46F
	les	bx, dword ptr [bp+0Ah]	;@0E471
	push	word ptr es:[bx]	;@0E474
	push	ss	;@0E477
	lea	ax, [bp-2]	;@0E478
	push	ax	;@0E47B
	call	HANDLE_DESCRIPTOR_INFO	;@0E47C
	mov	word ptr [bp-4], ax	;@0E47F
	cmp	word ptr [bp-4], 5	;@0E482
	jge	@@16	;@0E486
	mov	word ptr ds:[390h], 0	;@0E488
	mov	bx, word ptr [bp-4]	;@0E48E
	shl	bx, 1	;@0E491
	mov	ds, word ptr [bx+396h]	;@0E493
	push	word ptr [bp+8]	;@0E497
	push	word ptr [bp+6]	;@0E49A
	call	FIND_LINEAR_ENTRY	;@0E49D
	mov	bx, word ptr [bp-2]	;@0E4A0
	mov	byte ptr [bx+16h], al	;@0E4A3
	or	al, al	;@0E4A6
	je	@@16	;@0E4A8
	xor	ax, ax	;@0E4AA
	jmp	short @@17	;@0E4AC
@@16:	mov	word ptr ds:[390h], 1002h	;@0E4AE
	mov	ax, 1002h	;@0E4B4
@@17:	pop	ds	;@0E4B7
	leave	;@0E4B8
	retf	8	;@0E4B9
	push	bp	;@0E4BC
	mov	bp, sp	;@0E4BD
	sub	sp, 4	;@0E4BF
	push	ds	;@0E4C2
	mov	ax, 1A7h	;@0E4C3
	mov	ds, ax	;@0E4C6
	les	bx, dword ptr [bp+6]	;@0E4C8
	push	word ptr es:[bx]	;@0E4CB
	push	ss	;@0E4CE
	lea	ax, [bp-2]	;@0E4CF
	push	ax	;@0E4D2
	call	HANDLE_DESCRIPTOR_INFO	;@0E4D3
	mov	word ptr [bp-4], ax	;@0E4D6
	cmp	word ptr [bp-4], 0	;@0E4D9
	jne	@@18	;@0E4DD
	call	RH_PREPARE_DESCRIPTORS	;@0E4DF
	or	ax, ax	;@0E4E2
	jne	@@18	;@0E4E4
	mov	word ptr ds:[390h], 0	;@0E4E6
	push	ds	;@0E4EC
	mov	bx, word ptr [bp-4]	;@0E4ED
	shl	bx, 1	;@0E4F0
	mov	ds, word ptr [bx+396h]	;@0E4F2
	push	word ptr [bp-2]	;@0E4F6
	call	RH_TRY_FLAG40	;@0E4F9
	pop	ds	;@0E4FC
	xor	ax, ax	;@0E4FD
	jmp	short @@19	;@0E4FF
@@18:	mov	word ptr ds:[390h], 1000h	;@0E501
	mov	ax, 1000h	;@0E507
@@19:	pop	ds	;@0E50A
	leave	;@0E50B
	retf	4	;@0E50C
RH_HANDLE_TRY_FLAG20:	push	bp	;@0E50F
	mov	bp, sp	;@0E510
	sub	sp, 6	;@0E512
	push	ds	;@0E515
	mov	ax, 1A7h	;@0E516
	mov	ds, ax	;@0E519
	les	bx, dword ptr [bp+6]	;@0E51B
	push	word ptr es:[bx]	;@0E51E
	push	ss	;@0E521
	lea	ax, [bp-2]	;@0E522
	push	ax	;@0E525
	call	HANDLE_DESCRIPTOR_INFO	;@0E526
	mov	word ptr [bp-4], ax	;@0E529
	mov	word ptr [bp-6], 1000h	;@0E52C
	cmp	word ptr [bp-4], 0	;@0E531
	jne	@@3	;@0E535
	call	RH_PREPARE_DESCRIPTORS	;@0E537
	or	ax, ax	;@0E53A
	jne	@@3	;@0E53C
	push	ds	;@0E53E
	mov	bx, word ptr [bp-4]	;@0E53F
	shl	bx, 1	;@0E542
	mov	ds, word ptr [bx+396h]	;@0E544
	mov	bx, word ptr [bp-2]	;@0E548
	cmp	word ptr [bx+0Ch], 0	;@0E54B
	je	@@1	;@0E54F
	push	word ptr [bp-2]	;@0E551
	call	RH_TRY_FLAG20	;@0E554
	mov	word ptr [bp-6], ax	;@0E557
	jmp	short @@2	;@0E55A
@@1:	mov	word ptr [bp-6], 0	;@0E55C
@@2:	pop	ds	;@0E561
@@3:	mov	ax, word ptr [bp-6]	;@0E562
	mov	word ptr ds:[390h], ax	;@0E565
	mov	ax, word ptr [bp-6]	;@0E568
	pop	ds	;@0E56B
	leave	;@0E56C
	retf	4	;@0E56D
	push	bp	;@0E570
	mov	bp, sp	;@0E571
	sub	sp, 4	;@0E573
	push	ds	;@0E576
	mov	ax, 1A7h	;@0E577
	mov	ds, ax	;@0E57A
	les	bx, dword ptr [bp+6]	;@0E57C
	push	word ptr es:[bx]	;@0E57F
	push	ss	;@0E582
	lea	ax, [bp-2]	;@0E583
	push	ax	;@0E586
	call	HANDLE_DESCRIPTOR_INFO	;@0E587
	mov	word ptr [bp-4], ax	;@0E58A
	mov	bx, word ptr [bp-4]	;@0E58D
	shl	bx, 1	;@0E590
	mov	ds, word ptr [bx+396h]	;@0E592
	mov	bx, word ptr [bp-2]	;@0E596
	mov	ax, word ptr [bx+0Eh]	;@0E599
	pop	ds	;@0E59C
	leave	;@0E59D
	retf	4	;@0E59E
ALLOC_BANK0_NODE:	push	bp	;@0E5A1
	mov	bp, sp	;@0E5A2
	sub	sp, 6	;@0E5A4
	mov	ax, 1A7h	;@0E5A7
	mov	ds, ax	;@0E5AA
	mov	ds, word ptr ds:[396h]	;@0E5AC
	push	word ptr [bp+8]	;@0E5B0
	call	HEAP_ALLOC_NODE	;@0E5B3
	mov	word ptr [bp-2], ax	;@0E5B6
	cmp	word ptr [bp-2], 0	;@0E5B9
	jne	@@1	;@0E5BD
	jmp	@@4	;@0E5BF
@@1:	mov	bx, word ptr [bp-2]	;@0E5C2
	mov	ax, word ptr [bp+0Ch]	;@0E5C5
	mov	dx, word ptr [bp+0Ah]	;@0E5C8
	mov	word ptr [bx+14h], ax	;@0E5CB
	mov	word ptr [bx+12h], dx	;@0E5CE
	mov	ax, word ptr [bp+0Eh]	;@0E5D1
	and	ax, 600h	;@0E5D4
	or	word ptr [bx+0Eh], ax	;@0E5D7
	cmp	word ptr [bp+4], 0	;@0E5DA
	je	@@3	;@0E5DE
	mov	ax, word ptr [bx+2]	;@0E5E0
	mov	dx, word ptr [bx]	;@0E5E3
	mov	word ptr [bp-4], ax	;@0E5E5
	mov	word ptr [bp-6], dx	;@0E5E8
	push	ds	;@0E5EB
	mov	ds, word ptr cs:[295Fh]	;@0E5EC
	mov	bx, word ptr [bp+6]	;@0E5F1
	shl	bx, 1	;@0E5F4
	mov	ds, word ptr [bx+396h]	;@0E5F6
	mov	bx, word ptr [bp+4]	;@0E5FA
	mov	ax, word ptr [bx+0Ch]	;@0E5FD
	cmp	ax, word ptr [bp+8]	;@0E600
	jbe	@@2	;@0E603
	mov	ax, word ptr [bp+8]	;@0E605
	mov	word ptr [bx+0Ch], ax	;@0E608
@@2:	push	word ptr [bp+6]	;@0E60B
	push	0	;@0E60E
	push	word ptr [bp+4]	;@0E610
	push	word ptr [bp-2]	;@0E613
	call	RH_COPY_DESCRIPTOR	;@0E616
	push	word ptr [bp+4]	;@0E619
	push	word ptr [bp-4]	;@0E61C
	push	word ptr [bp-6]	;@0E61F
	call	word ptr ds:[2Eh]	;@0E622
	push	word ptr [bp+4]	;@0E626
	call	word ptr ds:[28h]	;@0E629
	pop	ds	;@0E62D
	mov	bx, word ptr [bp-2]	;@0E62E
	and	word ptr [bx+0Eh], 0DFFFh	;@0E631
	mov	byte ptr [bx+17h], 0	;@0E636
	and	word ptr [bx+0Eh], 0FE7Fh	;@0E63A
	push	word ptr [bp-2]	;@0E63F
	push	4	;@0E642
	call	NODE_SELECTOR	;@0E644
	jmp	short @@4	;@0E647
@@3:	push	word ptr [bp-2]	;@0E649
	push	1	;@0E64C
	call	NODE_SELECTOR	;@0E64E
@@4:	mov	ax, word ptr [bp-2]	;@0E651
	leave	;@0E654
	ret	0Ch	;@0E655
CHANGE_HEAP_NODE_MODE:	push	bp	;@0E658
	mov	bp, sp	;@0E659
	sub	sp, 0Ch	;@0E65B
	push	ds	;@0E65E
	mov	ax, 1A7h	;@0E65F
	mov	ds, ax	;@0E662
	mov	word ptr [bp-8], 0	;@0E664
	mov	word ptr ds:[390h], 0	;@0E669
	call	RH_PREPARE_DESCRIPTORS	;@0E66F
	mov	word ptr [bp-8], ax	;@0E672
	or	ax, ax	;@0E675
	je	@@2	;@0E677
	test	word ptr [bp+0Eh], 7818h	;@0E679
	je	@@2	;@0E67E
	cmp	word ptr [bp-8], 1005h	;@0E680
	je	@@1	;@0E685
	jmp	@@22	;@0E687
@@1:	test	word ptr [bp+0Eh], 4800h	;@0E68A
	je	@@2	;@0E68F
	jmp	@@22	;@0E691
@@2:	mov	word ptr [bp-8], 0	;@0E694
	and	word ptr [bp+0Eh], -19h	;@0E699
	test	word ptr [bp+0Eh], 4800h	;@0E69D
	je	@@3	;@0E6A2
	mov	word ptr [bp-6], 0	;@0E6A4
	mov	ds, word ptr ds:[396h]	;@0E6A9
	mov	word ptr [bp-2], 0	;@0E6AD
	mov	ax, word ptr [bp+0Ch]	;@0E6B2
	and	word ptr [bp+0Eh], ax	;@0E6B5
	jmp	short @@5	;@0E6B8
@@3:	les	bx, dword ptr [bp+8]	;@0E6BA
	push	word ptr es:[bx]	;@0E6BD
	push	ss	;@0E6C0
	lea	ax, [bp-2]	;@0E6C1
	push	ax	;@0E6C4
	call	HANDLE_DESCRIPTOR_INFO	;@0E6C5
	mov	word ptr [bp-6], ax	;@0E6C8
	cmp	word ptr [bp-6], 5	;@0E6CB
	jl	@@4	;@0E6CF
	mov	word ptr [bp-8], 1002h	;@0E6D1
	jmp	@@22	;@0E6D6
@@4:	mov	bx, word ptr [bp-6]	;@0E6D9
	shl	bx, 1	;@0E6DC
	mov	ds, word ptr [bx+396h]	;@0E6DE
	mov	bx, word ptr [bp-2]	;@0E6E2
	mov	ax, word ptr [bx+0Eh]	;@0E6E5
	mov	dx, word ptr [bp+0Ch]	;@0E6E8
	not	dx	;@0E6EB
	and	ax, dx	;@0E6ED
	and	ax, 87FFh	;@0E6EF
	mov	dx, word ptr [bp+0Eh]	;@0E6F2
	and	dx, word ptr [bp+0Ch]	;@0E6F5
	or	dx, ax	;@0E6F8
	mov	word ptr [bp+0Eh], dx	;@0E6FA
@@5:	test	word ptr [bp+0Eh], 4	;@0E6FD
	je	@@8	;@0E702
	les	bx, dword ptr [bp+8]	;@0E704
	push	word ptr es:[bx]	;@0E707
	call	FREE_DESCRIPTOR	;@0E70A
	mov	bx, word ptr [bp-2]	;@0E70D
	test	word ptr [bx+0Eh], 4000h	;@0E710
	je	@@6	;@0E715
	push	word ptr [bp+0Ah]	;@0E717
	push	word ptr [bp+8]	;@0E71A
	call	HEAP_FREE_ITEM	;@0E71D
	jmp	short @@7	;@0E720
@@6:	les	bx, dword ptr [bp+8]	;@0E722
	mov	word ptr es:[bx], 0	;@0E725
@@7:	push	word ptr [bp-2]	;@0E72A
	call	word ptr ds:[28h]	;@0E72D
	jmp	@@22	;@0E731
@@8:	test	word ptr [bp+0Eh], 4800h	;@0E734
	je	@@9	;@0E739
	push	word ptr [bp+0Eh]	;@0E73B
	push	word ptr [bp+0Ah]	;@0E73E
	push	word ptr [bp+8]	;@0E741
	push	word ptr [bp+6]	;@0E744
	push	0	;@0E747
	push	0	;@0E749
	call	ALLOC_BANK0_NODE	;@0E74B
	mov	word ptr [bp-2], ax	;@0E74E
	or	ax, ax	;@0E751
	jne	@@9	;@0E753
	mov	word ptr [bp-8], 1000h	;@0E755
	jmp	@@22	;@0E75A
@@9:	mov	al, byte ptr ds:[9]	;@0E75D
	mov	ah, 0	;@0E760
	test	ax, 4	;@0E762
	jne	@@15	;@0E765
	test	word ptr [bp+0Eh], 1000h	;@0E767
	je	@@10	;@0E76C
	mov	ax, word ptr [bp+6]	;@0E76E
	mov	word ptr [bp-0Ah], ax	;@0E771
	and	word ptr [bp+0Eh], 0EFFFh	;@0E774
	jmp	short @@11	;@0E779
@@10:	mov	bx, word ptr [bp-2]	;@0E77B
	mov	ax, word ptr [bx+0Ch]	;@0E77E
	mov	word ptr [bp-0Ah], ax	;@0E781
@@11:	push	word ptr [bp+0Eh]	;@0E784
	push	word ptr [bp+0Ah]	;@0E787
	push	word ptr [bp+8]	;@0E78A
	push	word ptr [bp-0Ah]	;@0E78D
	push	word ptr [bp-6]	;@0E790
	push	word ptr [bp-2]	;@0E793
	call	ALLOC_BANK0_NODE	;@0E796
	mov	word ptr [bp-2], ax	;@0E799
	or	ax, ax	;@0E79C
	jne	@@12	;@0E79E
	mov	word ptr [bp-8], 1000h	;@0E7A0
	jmp	@@22	;@0E7A5
@@12:	mov	bx, word ptr [bp-2]	;@0E7A8
	cmp	byte ptr [bx+16h], 0	;@0E7AB
	je	@@15	;@0E7AF
	cmp	word ptr [bp-6], 4	;@0E7B1
	jne	@@13	;@0E7B5
	push	word ptr [bp-2]	;@0E7B7
	push	2	;@0E7BA
	jmp	short @@14	;@0E7BC
@@13:	push	word ptr [bp-2]	;@0E7BE
	push	5	;@0E7C1
@@14:	push	word ptr [bp+0Ah]	;@0E7C3
	push	word ptr [bp+8]	;@0E7C6
	les	bx, dword ptr [bp+8]	;@0E7C9
	push	word ptr es:[bx]	;@0E7CC
	call	CALL_BANK_HANDLER	;@0E7CF
	mov	ds, word ptr cs:[295Fh]	;@0E7D2
	mov	ds, word ptr ds:[396h]	;@0E7D7
@@15:	test	word ptr [bp+0Eh], 1000h	;@0E7DB
	je	@@21	;@0E7E0
	push	word ptr [bp+6]	;@0E7E2
	call	RH_ROUND_REQUEST	;@0E7E5
	mov	bx, word ptr [bp-2]	;@0E7E8
	sub	ax, word ptr [bx+4]	;@0E7EB
	sbb	dx, word ptr [bx+6]	;@0E7EE
	mov	word ptr [bp-0Ah], dx	;@0E7F1
	mov	word ptr [bp-0Ch], ax	;@0E7F4
	cmp	word ptr [bp-0Ah], 0	;@0E7F7
	jg	@@17	;@0E7FB
	jl	@@16	;@0E7FD
	cmp	word ptr [bp-0Ch], 0	;@0E7FF
	jae	@@17	;@0E803
@@16:	push	word ptr [bp-2]	;@0E805
	push	word ptr [bp+6]	;@0E808
	call	SHRINK_NODE	;@0E80B
	jmp	short @@21	;@0E80E
@@17:	cmp	word ptr [bp-0Ah], 0	;@0E810
	jl	@@20	;@0E814
	jg	@@18	;@0E816
	cmp	word ptr [bp-0Ch], 0	;@0E818
	jbe	@@20	;@0E81C
@@18:	mov	bx, word ptr [bp-2]	;@0E81E
	or	word ptr [bx+0Eh], 8000h	;@0E821
	push	word ptr [bp-2]	;@0E826
	push	word ptr [bp+6]	;@0E829
	call	RESIZE_NODE	;@0E82C
	mov	word ptr [bp-4], ax	;@0E82F
	or	ax, ax	;@0E832
	je	@@19	;@0E834
	mov	ax, word ptr [bp-4]	;@0E836
	mov	word ptr [bp-2], ax	;@0E839
@@19:	mov	bx, word ptr [bp-2]	;@0E83C
	and	word ptr [bx+0Eh], 7FFFh	;@0E83F
	cmp	word ptr [bp-4], 0	;@0E844
	jne	@@21	;@0E848
	mov	word ptr [bp-8], 1000h	;@0E84A
	jmp	short @@22	;@0E84F
@@20:	mov	bx, word ptr [bp-2]	;@0E851
	mov	ax, word ptr [bp+6]	;@0E854
	mov	word ptr [bx+0Ch], ax	;@0E857
	push	word ptr [bp-2]	;@0E85A
	call	SET_NODE_DESCRIPTOR	;@0E85D
@@21:	mov	bx, word ptr [bp-2]	;@0E860
	mov	ax, word ptr [bx+0Eh]	;@0E863
	xor	word ptr [bp+0Eh], ax	;@0E866
	mov	ax, word ptr [bp+0Eh]	;@0E869
	and	ax, 27Bh	;@0E86C
	xor	word ptr [bx+0Eh], ax	;@0E86F
@@22:	mov	ax, 1A7h	;@0E872
	mov	ds, ax	;@0E875
	mov	ax, word ptr [bp-8]	;@0E877
	mov	word ptr ds:[390h], ax	;@0E87A
	cmp	word ptr [bp-8], 0	;@0E87D
	je	@@23	;@0E881
	call	dword ptr ds:[5EEh]	;@0E883
@@23:	mov	ax, word ptr [bp-8]	;@0E887
	pop	ds	;@0E88A
	leave	;@0E88B
	retf	0Ah	;@0E88C
@@24:	push	bp	;@0E88F
	mov	bp, sp	;@0E890
	call	@@24	;@0E892
	pop	bp	;@0E895
	ret	;@0E896
SET_DEFAULT_OWNER_TAG:	push	bp	;@0E897
	mov	bp, sp	;@0E898
	push	ds	;@0E89A
	mov	ax, 1A7h	;@0E89B
	mov	ds, ax	;@0E89E
	mov	al, byte ptr [bp+6]	;@0E8A0
	mov	byte ptr ds:[38Eh], al	;@0E8A3
	pop	ds	;@0E8A6
	pop	bp	;@0E8A7
	retf	2	;@0E8A8
GET_DEFAULT_OWNER_TAG:	push	bp	;@0E8AB
	mov	bp, sp	;@0E8AC
	push	ds	;@0E8AE
	mov	ax, 1A7h	;@0E8AF
	mov	ds, ax	;@0E8B2
	mov	al, byte ptr ds:[38Eh]	;@0E8B4
	pop	ds	;@0E8B7
	pop	bp	;@0E8B8
	retf	;@0E8B9
ALLOCATE_OWNER_TAG:	push	bp	;@0E8BA
	mov	bp, sp	;@0E8BB
	push	si	;@0E8BD
	push	ds	;@0E8BE
	mov	ax, 1A7h	;@0E8BF
	mov	ds, ax	;@0E8C2
	cld	;@0E8C4
	nosmart
	lea	dx, ds:[3C6h]	;@0E8C5
	smart
	nosmart
	lea	si, ds:[3A6h]	;@0E8C9
	smart
@@1:	lodsw	;@0E8CD
	cmp	ax, 0FFFFh	;@0E8CE
	je	@@3	;@0E8D1
	mov	cx, 10h	;@0E8D3
@@2:	ror	ax, 1	;@0E8D6
	jae	@@4	;@0E8D8
	loop	@@2	;@0E8DA
@@3:	cmp	si, dx	;@0E8DC
	jb	@@1	;@0E8DE
	mov	al, 0	;@0E8E0
	jmp	short @@5	;@0E8E2
@@4:	or	ax, 8000h	;@0E8E4
	mov	bx, cx	;@0E8E7
	dec	cx	;@0E8E9
	ror	ax, cl	;@0E8EA
	mov	word ptr [si-2], ax	;@0E8EC
	sub	si, 3A8h	;@0E8EF
	mov	cl, 3	;@0E8F3
	shl	si, cl	;@0E8F5
	mov	ax, si	;@0E8F7
	add	ax, 10h	;@0E8F9
	sub	ax, bx	;@0E8FC
@@5:	pop	ds	;@0E8FE
	pop	si	;@0E8FF
	pop	bp	;@0E900
	retf	;@0E901
FREE_OWNER_TAG:	push	bp	;@0E902
	mov	bp, sp	;@0E903
	push	ds	;@0E905
	mov	ax, 1A7h	;@0E906
	mov	ds, ax	;@0E909
	mov	al, byte ptr [bp+6]	;@0E90B
	push	ax	;@0E90E
	call	far ptr PM_0E49B	;@0E90F
	mov	bl, byte ptr [bp+6]	;@0E914
	xor	bh, bh	;@0E917
	mov	cx, bx	;@0E919
	and	cl, 7	;@0E91B
	mov	al, 0FEh	;@0E91E
	rol	al, cl	;@0E920
	mov	cl, 3	;@0E922
	shr	bx, cl	;@0E924
	and	byte ptr [bx+3A6h], al	;@0E926
	pop	ds	;@0E92A
	pop	bp	;@0E92B
	retf	2	;@0E92C
	push	bp	;@0E92F
	mov	bp, sp	;@0E930
	sub	sp, 4	;@0E932
	push	ds	;@0E935
	mov	ax, 1A7h	;@0E936
	mov	ds, ax	;@0E939
	les	bx, dword ptr [bp+6]	;@0E93B
	push	word ptr es:[bx]	;@0E93E
	push	ss	;@0E941
	lea	ax, [bp-2]	;@0E942
	push	ax	;@0E945
	call	HANDLE_DESCRIPTOR_INFO	;@0E946
	mov	word ptr [bp-4], ax	;@0E949
	mov	bx, word ptr [bp-4]	;@0E94C
	shl	bx, 1	;@0E94F
	mov	ds, word ptr [bx+396h]	;@0E951
	mov	bx, word ptr [bp-2]	;@0E955
	mov	ax, word ptr [bx+0Ch]	;@0E958
	pop	ds	;@0E95B
	leave	;@0E95C
	retf	4	;@0E95D
HANDLE_IN_BANK_5:	push	bp	;@0E960
	mov	bp, sp	;@0E961
	dec	sp	;@0E963
	dec	sp	;@0E964
	push	ds	;@0E965
	mov	ax, 1A7h	;@0E966
	mov	ds, ax	;@0E969
	les	bx, dword ptr [bp+6]	;@0E96B
	push	word ptr es:[bx]	;@0E96E
	push	ss	;@0E971
	lea	ax, [bp-2]	;@0E972
	push	ax	;@0E975
	call	HANDLE_DESCRIPTOR_INFO	;@0E976
	cmp	ax, 4	;@0E979
	jne	@@1	;@0E97C
	mov	ax, 1	;@0E97E
	jmp	short @@2	;@0E981
@@1:	xor	ax, ax	;@0E983
@@2:	pop	ds	;@0E985
	leave	;@0E986
	retf	4	;@0E987
@@3:	push	bp	;@0E98A
	mov	bp, sp	;@0E98B
	call	@@3	;@0E98D
	pop	bp	;@0E990
	ret	;@0E991
INIT_HEAP:	push	bp	;@0E992
	mov	bp, sp	;@0E993
	push	ds	;@0E995
	mov	ax, 1A7h	;@0E996
	mov	ds, ax	;@0E999
	mov	byte ptr ds:[38Eh], 0	;@0E99B
	mov	ax, word ptr [bp+0Ch]	;@0E9A0
	mov	dx, word ptr [bp+0Ah]	;@0E9A3
	mov	word ptr ds:[5F0h], ax	;@0E9A6
	mov	word ptr ds:[5EEh], dx	;@0E9A9
	mov	byte ptr ds:[3D2h], 1	;@0E9AD
	nop	;@0E9B2
	push	sp	;@0E9B3
	pop	ax	;@0E9B4
	cmp	ax, sp	;@0E9B5
	jne	@@1	;@0E9B7
	inc	byte ptr ds:[3D2h]	;@0E9B9
	push	ds	;@0E9BD
	mov	ax, 3506h	;@0E9BE
	int	21h	;@0E9C1
	push	es	;@0E9C3
	push	bx	;@0E9C4
	push	cs	;@0E9C5
	pop	ds	;@0E9C6
	mov	dx, 1CAFh	;@0E9C7
	mov	ax, 2506h	;@0E9CA
	int	21h	;@0E9CD
	pushf	;@0E9CF
	.386p
	mov	eax, ebx	;@0E9D0
	.286p
	mov	ds, word ptr cs:[295Fh]	;@0E9D3
	inc	byte ptr ds:[3D2h]	;@0E9D8
	sub	sp, 6	;@0E9DC
	add	sp, 6	;@0E9DF
	popf	;@0E9E2
	pop	dx	;@0E9E3
	pop	ds	;@0E9E4
	mov	ax, 2506h	;@0E9E5
	int	21h	;@0E9E8
	pop	ds	;@0E9EA
@@1:	mov	word ptr ds:[390h], 1002h	;@0E9EB
	push	word ptr [bp+12h]	;@0E9F1
	push	word ptr [bp+10h]	;@0E9F4
	push	0A9Dh	;@0E9F7
	push	word ptr [bp+0Eh]	;@0E9FA
	call	ALLOC_DESCRIPTOR_TABLE	;@0E9FD
	or	ax, ax	;@0EA00
	je	@@2	;@0EA02
	mov	ax, 1002h	;@0EA04
	jmp	short @@3	;@0EA07
@@2:	call	INIT_NULL_BANK	;@0EA09
	mov	word ptr [bp+8], 0	;@0EA0C
	mov	word ptr [bp+6], 0	;@0EA11
	xor	ax, ax	;@0EA16
@@3:	pop	ds	;@0EA18
	pop	bp	;@0EA19
	retf	0Eh	;@0EA1A
SHUTDOWN_HEAP_BANKS:	push	bp	;@0EA1D
	mov	bp, sp	;@0EA1E
	push	ds	;@0EA20
	mov	ax, 1A7h	;@0EA21
	mov	ds, ax	;@0EA24
	cmp	word ptr ds:[39Ch], 0	;@0EA26
	je	@@1	;@0EA2B
	call	RELEASE_EMS_BANK	;@0EA2D
@@1:	pop	ds	;@0EA30
	pop	bp	;@0EA31
	retf	;@0EA32
BCC_READ_STATUS:	push	bp	;@0EA33
	mov	bp, sp	;@0EA34
	push	ds	;@0EA36
	mov	ax, 1A7h	;@0EA37
	mov	ds, ax	;@0EA3A
	mov	ax, word ptr ds:[390h]	;@0EA3C
	pop	ds	;@0EA3F
	pop	bp	;@0EA40
	retf	;@0EA41
	push	bp	;@0EA42
	mov	bp, sp	;@0EA43
	push	ds	;@0EA45
	mov	ax, 1A7h	;@0EA46
	mov	ds, ax	;@0EA49
	mov	ds, word ptr ds:[396h]	;@0EA4B
	mov	dx, word ptr ds:[1Eh]	;@0EA4F
	mov	ax, word ptr ds:[1Ch]	;@0EA53
	pop	ds	;@0EA56
	pop	bp	;@0EA57
	retf	;@0EA58
_RH_HEAP_DISPATCH:	push	bp	;@0EA59
	mov	bp, sp	;@0EA5A
	sub	sp, 4	;@0EA5C
	mov	word ptr [bp-2], 0	;@0EA5F
	mov	word ptr [bp-4], 0FFh	;@0EA64
	mov	ax, ds	;@0EA69
	cmp	ax, 1A7h	;@0EA6B
	je	@@1	;@0EA6E
	mov	al, byte ptr ds:[8]	;@0EA70
	mov	ah, 0	;@0EA73
	mov	word ptr [bp-4], ax	;@0EA75
	mov	ax, 1A7h	;@0EA78
	mov	ds, ax	;@0EA7B
@@1:	mov	bx, word ptr [bp+4]	;@0EA7D
	shl	bx, 1	;@0EA80
	cmp	word ptr [bx+396h], 0	;@0EA82
	je	@@3	;@0EA87
	mov	bx, word ptr [bp+4]	;@0EA89
	shl	bx, 1	;@0EA8C
	mov	ds, word ptr [bx+396h]	;@0EA8E
	mov	bx, word ptr [bp+6]	;@0EA92
	cmp	bx, 3	;@0EA95
	ja	@@2	;@0EA98
	shl	bx, 1	;@0EA9A
	jmp	word ptr cs:[bx+1DC7h]	;@0EA9C
	push	word ptr [bp+8]	;@0EAA1
	call	word ptr ds:[26h]	;@0EAA4
	mov	word ptr [bp-2], ax	;@0EAA8
	jmp	short @@3	;@0EAAB
	push	word ptr [bp+8]	;@0EAAD
	call	word ptr ds:[28h]	;@0EAB0
	mov	word ptr [bp-2], ax	;@0EAB4
	jmp	short @@3	;@0EAB7
	push	word ptr [bp+8]	;@0EAB9
	push	word ptr [bp+0Ch]	;@0EABC
	push	word ptr [bp+0Ah]	;@0EABF
	call	word ptr ds:[2Ch]	;@0EAC2
	jmp	short @@2	;@0EAC6
	push	word ptr [bp+8]	;@0EAC8
	push	word ptr [bp+0Ch]	;@0EACB
	push	word ptr [bp+0Ah]	;@0EACE
	call	word ptr ds:[2Eh]	;@0EAD1
	jmp	short @@2	;@0EAD5
@@2:	mov	word ptr [bp-2], 0	;@0EAD7
@@3:	mov	ax, 1A7h	;@0EADC
	mov	ds, ax	;@0EADF
	cmp	word ptr [bp-4], 0FFh	;@0EAE1
	je	@@4	;@0EAE6
	mov	bx, word ptr [bp-4]	;@0EAE8
	shl	bx, 1	;@0EAEB
	mov	ds, word ptr [bx+396h]	;@0EAED
@@4:	mov	ax, word ptr [bp-2]	;@0EAF1
	leave	;@0EAF4
	ret	;@0EAF5
	db	0, 71h, 1Dh, 7Dh, 1Dh, 89h, 1Dh, 98h, 1Dh	;@0EAF6
NODE_SELECTOR:	push	bp	;@0EAFF
	mov	bp, sp	;@0EB00
	sub	sp, 4	;@0EB02
	push	si	;@0EB05
	test	byte ptr [bp+4], 1	;@0EB06
	je	@@1	;@0EB0A
	push	word ptr [bp+6]	;@0EB0C
	call	ALLOC_DESCRIPTOR	;@0EB0F
	mov	word ptr [bp-2], ax	;@0EB12
	jmp	short @@2	;@0EB15
@@1:	mov	bx, word ptr [bp+6]	;@0EB17
	les	bx, dword ptr [bx+12h]	;@0EB1A
	mov	ax, word ptr es:[bx]	;@0EB1D
	mov	word ptr [bp-2], ax	;@0EB20
	mov	word ptr [bp-4], ax	;@0EB23
	cmp	word ptr [bp-2], 1000h	;@0EB26
	jae	@@3	;@0EB2B
	mov	ax, word ptr [bp-2]	;@0EB2D
	shl	ax, 3	;@0EB30
	add	ax, 1007h	;@0EB33
@@2:	mov	word ptr [bp-4], ax	;@0EB36
@@3:	test	byte ptr [bp+4], 2	;@0EB39
	je	@@5	;@0EB3D
	mov	es, word ptr ds:[0Ch]	;@0EB3F
	mov	es, word ptr es:[3CCh]	;@0EB43
	mov	bx, word ptr [bp-4]	;@0EB48
	and	bx, -8	;@0EB4B
	and	byte ptr es:[bx+5], 7Fh	;@0EB4E
	mov	bx, word ptr [bp+6]	;@0EB53
	test	word ptr [bx+0Eh], 400h	;@0EB56
	je	@@4	;@0EB5B
	jmp	@@8	;@0EB5D
@@4:	mov	ax, word ptr [bp-4]	;@0EB60
	sub	ax, 1007h	;@0EB63
	shr	ax, 3	;@0EB66
	mov	word ptr [bp-2], ax	;@0EB69
	jmp	@@8	;@0EB6C
@@5:	test	byte ptr [bp+4], 4	;@0EB6F
	jne	@@6	;@0EB73
	jmp	@@8	;@0EB75
@@6:	mov	ax, word ptr [bp-4]	;@0EB78
	mov	word ptr [bp-2], ax	;@0EB7B
	mov	es, word ptr ds:[0Ch]	;@0EB7E
	mov	es, word ptr es:[3CCh]	;@0EB82
	mov	bx, word ptr [bp-4]	;@0EB87
	and	bx, -8	;@0EB8A
	or	byte ptr es:[bx+5], 80h	;@0EB8D
	push	si	;@0EB92
	mov	si, word ptr [bp+6]	;@0EB93
	mov	ax, word ptr [si]	;@0EB96
	mov	dx, word ptr [si+2]	;@0EB98
	mov	word ptr es:[bx+2], ax	;@0EB9B
	mov	byte ptr es:[bx+4], dl	;@0EB9F
	mov	cx, word ptr [si+0Ch]	;@0EBA3
	mov	al, 0F7h	;@0EBA6
	jcxz	@@7	;@0EBA8
	add	cx, 1	;@0EBAA
	cmc	;@0EBAD
	sbb	cx, 1	;@0EBAE
	mov	al, 0FFh	;@0EBB1
@@7:	and	byte ptr es:[bx+5], al	;@0EBB3
	mov	word ptr es:[bx], cx	;@0EBB7
	pop	si	;@0EBBA
@@8:	mov	bx, word ptr [bp+6]	;@0EBBB
	les	bx, dword ptr [bx+12h]	;@0EBBE
	mov	ax, word ptr [bp-2]	;@0EBC1
	mov	word ptr es:[bx], ax	;@0EBC4
	mov	es, word ptr ds:[0Ch]	;@0EBC7
	mov	es, word ptr es:[3D0h]	;@0EBCB
	mov	bx, word ptr [bp-4]	;@0EBD0
	and	bx, -8	;@0EBD3
	mov	al, byte ptr ds:[8]	;@0EBD6
	xor	ah, ah	;@0EBD9
	or	ax, 8000h	;@0EBDB
	mov	word ptr es:[bx], ax	;@0EBDE
	mov	ax, word ptr [bp+6]	;@0EBE1
	mov	word ptr es:[bx+6], ax	;@0EBE4
	pop	si	;@0EBE8
	leave	;@0EBE9
	ret	4	;@0EBEA
HANDLE_DESCRIPTOR_INFO:	push	bp	;@0EBED
	mov	bp, sp	;@0EBEE
	cmp	word ptr [bp+8], 1000h	;@0EBF0
	jae	@@1	;@0EBF5
	mov	ax, word ptr [bp+8]	;@0EBF7
	shl	ax, 3	;@0EBFA
	add	ax, 1007h	;@0EBFD
	mov	word ptr [bp+8], ax	;@0EC00
@@1:	mov	es, word ptr ds:[3D0h]	;@0EC03
	mov	bx, word ptr [bp+8]	;@0EC07
	and	bx, -8	;@0EC0A
	mov	cx, word ptr es:[bx+6]	;@0EC0D
	mov	ax, word ptr es:[bx]	;@0EC11
	and	ax, 7	;@0EC14
	les	bx, dword ptr [bp+4]	;@0EC17
	mov	word ptr es:[bx], cx	;@0EC1A
	pop	bp	;@0EC1D
	ret	6	;@0EC1E
RESOLVE_HANDLE_FAR:	push	bp	;@0EC21
	mov	bp, sp	;@0EC22
	push	ds	;@0EC24
	mov	ax, 1A7h	;@0EC25
	mov	ds, ax	;@0EC28
	push	word ptr [bp+0Ah]	;@0EC2A
	push	word ptr [bp+8]	;@0EC2D
	push	word ptr [bp+6]	;@0EC30
	call	HANDLE_DESCRIPTOR_INFO	;@0EC33
	pop	ds	;@0EC36
	pop	bp	;@0EC37
	retf	6	;@0EC38
HANDLE_ITEM_POINTER:	push	bp	;@0EC3B
	mov	bp, sp	;@0EC3C
	sub	sp, 4	;@0EC3E
	push	ds	;@0EC41
	mov	ax, 1A7h	;@0EC42
	mov	ds, ax	;@0EC45
	push	word ptr [bp+6]	;@0EC47
	push	ss	;@0EC4A
	lea	ax, [bp-2]	;@0EC4B
	push	ax	;@0EC4E
	call	HANDLE_DESCRIPTOR_INFO	;@0EC4F
	mov	word ptr [bp-4], ax	;@0EC52
	mov	bx, word ptr [bp-4]	;@0EC55
	shl	bx, 1	;@0EC58
	mov	ds, word ptr [bx+396h]	;@0EC5A
	mov	bx, word ptr [bp-2]	;@0EC5E
	mov	dx, word ptr [bx+14h]	;@0EC61
	mov	ax, word ptr [bx+12h]	;@0EC64
	pop	ds	;@0EC67
	leave	;@0EC68
	retf	2	;@0EC69
	push	bp	;@0EC6C
	mov	bp, sp	;@0EC6D
	dec	sp	;@0EC6F
	dec	sp	;@0EC70
	mov	bx, word ptr ds:[14h]	;@0EC71
	mov	ax, word ptr [bx+14h]	;@0EC75
	mov	word ptr [bp-2], ax	;@0EC78
	cmp	ax, word ptr ds:[14h]	;@0EC7B
	jne	@@1	;@0EC7F
	xor	ax, ax	;@0EC81
	jmp	short @@5	;@0EC83
@@1:	mov	bx, word ptr [bp-2]	;@0EC85
	mov	ax, word ptr [bx+14h]	;@0EC88
	cmp	ax, word ptr ds:[14h]	;@0EC8B
	jne	@@4	;@0EC8F
	mov	ax, word ptr [bx+6]	;@0EC91
	mov	dx, word ptr [bx+4]	;@0EC94
	cmp	ax, word ptr [bp+6]	;@0EC97
	jb	@@3	;@0EC9A
	jne	@@2	;@0EC9C
	cmp	dx, word ptr [bp+4]	;@0EC9E
	jb	@@3	;@0ECA1
@@2:	mov	ax, word ptr [bp-2]	;@0ECA3
	jmp	short @@5	;@0ECA6
@@3:	xor	ax, ax	;@0ECA8
	jmp	short @@5	;@0ECAA
@@4:	push	word ptr [bp+6]	;@0ECAC
	push	word ptr [bp+4]	;@0ECAF
	push	word ptr ds:[16h]	;@0ECB2
	push	word ptr ds:[18h]	;@0ECB6
	call	GATHER_FREE_AT_HIGH_END	;@0ECBA
@@5:	leave	;@0ECBD
	ret	4	;@0ECBE
RH_ROUND_REQUEST:	push	bp	;@0ECC1
	mov	bp, sp	;@0ECC2
	mov	ax, word ptr [bp+4]	;@0ECC4
	xor	dx, dx	;@0ECC7
	add	ax, 0FFFFh	;@0ECC9
	cmc	;@0ECCC
	adc	ax, 1	;@0ECCD
	mov	bx, word ptr ds:[0Ah]	;@0ECD0
	add	ax, bx	;@0ECD4
	adc	dx, 0	;@0ECD6
	not	bx	;@0ECD9
	and	ax, bx	;@0ECDB
	pop	bp	;@0ECDD
	ret	2	;@0ECDE
	push	bp	;@0ECE1
	mov	bp, sp	;@0ECE2
	mov	cx, word ptr ds:[398h]	;@0ECE4
	jcxz	@@1	;@0ECE8
	mov	es, cx	;@0ECEA
	xor	byte ptr es:[9], 8	;@0ECEC
@@1:	pop	bp	;@0ECF2
	ret	;@0ECF3
@@2:	push	bp	;@0ECF4
	mov	bp, sp	;@0ECF5
	call	@@2	;@0ECF7
	pop	bp	;@0ECFA
	ret	;@0ECFB
	push	bp	;@0ECFC
	mov	bp, sp	;@0ECFD
	pop	bp	;@0ECFF
	ret	;@0ED00
SET_NODE_DESCRIPTOR:	push	bp	;@0ED01
	mov	bp, sp	;@0ED02
	mov	bx, word ptr [bp+4]	;@0ED04
	mov	cx, word ptr [bx+0Ch]	;@0ED07
	les	bx, dword ptr [bx+12h]	;@0ED0A
	mov	bx, word ptr es:[bx]	;@0ED0D
	mov	dl, 0F7h	;@0ED10
	jcxz	@@1	;@0ED12
	mov	dl, 0FFh	;@0ED14
	add	cx, 1	;@0ED16
	cmc	;@0ED19
	sbb	cx, 1	;@0ED1A
@@1:	cmp	bx, 1000h	;@0ED1D
	jae	@@2	;@0ED21
	shl	bx, 3	;@0ED23
	add	bx, 1007h	;@0ED26
@@2:	and	bx, -8	;@0ED2A
	push	ds	;@0ED2D
	mov	ds, word ptr ds:[0Ch]	;@0ED2E
	mov	es, word ptr ds:[3CCh]	;@0ED32
	and	byte ptr es:[bx+5], dl	;@0ED36
	mov	word ptr es:[bx], cx	;@0ED3A
	pop	ds	;@0ED3D
	pop	bp	;@0ED3E
	ret	2	;@0ED3F
	push	bp	;@0ED42
	mov	bp, sp	;@0ED43
	mov	es, word ptr cs:[295Fh]	;@0ED45
	mov	es, word ptr es:[3CCh]	;@0ED4A
	and	bx, -8	;@0ED4F
	xor	byte ptr es:[bx+5], 8	;@0ED52
	pop	bp	;@0ED57
	ret	;@0ED58
SET_SELECTOR_BASE:	push	bp	;@0ED59
	mov	bp, sp	;@0ED5A
	push	ds	;@0ED5C
	mov	cx, 1A7h	;@0ED5D
	mov	ds, cx	;@0ED60
	mov	es, word ptr ds:[3CCh]	;@0ED62
	mov	cx, bx	;@0ED66
	and	bx, -8	;@0ED68
	mov	word ptr es:[bx+2], ax	;@0ED6B
	mov	byte ptr es:[bx+4], dl	;@0ED6F
	mov	bx, cx	;@0ED73
	pop	ds	;@0ED75
	pop	bp	;@0ED76
	ret	;@0ED77
	push	bp	;@0ED78
	mov	bp, sp	;@0ED79
	push	ds	;@0ED7B
	mov	cx, 1A7h	;@0ED7C
	mov	ds, cx	;@0ED7F
	mov	es, word ptr ds:[3CCh]	;@0ED81
	mov	cx, bx	;@0ED85
	and	bx, -8	;@0ED87
	xor	dx, dx	;@0ED8A
	mov	ax, word ptr es:[bx+2]	;@0ED8C
	mov	dl, byte ptr es:[bx+4]	;@0ED90
	mov	bx, cx	;@0ED94
	pop	ds	;@0ED96
	pop	bp	;@0ED97
	ret	;@0ED98
MAP_SCRATCH_SELECTOR:	push	bp	;@0ED99
	mov	bp, sp	;@0ED9A
	mov	bx, 1A7h	;@0ED9C
	mov	es, bx	;@0ED9F
	mov	bx, word ptr es:[3C6h]	;@0EDA1
	push	bx	;@0EDA6
	mov	es, word ptr es:[3CCh]	;@0EDA7
	and	bx, -8	;@0EDAC
	mov	word ptr es:[bx+2], ax	;@0EDAF
	mov	byte ptr es:[bx+4], dl	;@0EDB3
	pop	ax	;@0EDB7
	pop	bp	;@0EDB8
	ret	;@0EDB9
MAP_SCRATCH_SELECTOR_2:	push	bp	;@0EDBA
	mov	bp, sp	;@0EDBB
	mov	bx, 1A7h	;@0EDBD
	mov	es, bx	;@0EDC0
	mov	bx, word ptr es:[3C8h]	;@0EDC2
	push	bx	;@0EDC7
	mov	es, word ptr es:[3CCh]	;@0EDC8
	and	bx, -8	;@0EDCD
	mov	word ptr es:[bx+2], ax	;@0EDD0
	mov	byte ptr es:[bx+4], dl	;@0EDD4
	pop	ax	;@0EDD8
	pop	bp	;@0EDD9
	ret	;@0EDDA
ALLOC_DESCRIPTOR:	push	bp	;@0EDDB
	mov	bp, sp	;@0EDDC
	push	si	;@0EDDE
	push	ds	;@0EDDF
	mov	ds, word ptr ds:[0Ch]	;@0EDE0
	mov	bx, word ptr ds:[5E6h]	;@0EDE4
	or	bx, bx	;@0EDE8
	jne	@@1	;@0EDEA
	int	3	;@0EDEC
	int	0	;@0EDED
@@1:	dec	word ptr ds:[5EAh]	;@0EDEF
	mov	es, word ptr ds:[3CCh]	;@0EDF3
	mov	ax, word ptr es:[bx+2]	;@0EDF7
	mov	word ptr ds:[5E6h], ax	;@0EDFB
	pop	ds	;@0EDFE
	push	si	;@0EDFF
	mov	si, word ptr [bp+4]	;@0EE00
	mov	ax, word ptr [si]	;@0EE03
	mov	dx, word ptr [si+2]	;@0EE05
	mov	word ptr es:[bx+6], 0	;@0EE08
	mov	word ptr es:[bx+2], ax	;@0EE0E
	mov	byte ptr es:[bx+4], dl	;@0EE12
	mov	cx, word ptr [si+0Ch]	;@0EE16
	mov	al, 0F7h	;@0EE19
	jcxz	@@2	;@0EE1B
	add	cx, 1	;@0EE1D
	cmc	;@0EE20
	sbb	cx, 1	;@0EE21
	mov	al, 0FFh	;@0EE24
@@2:	mov	byte ptr es:[bx+5], al	;@0EE26
	mov	word ptr es:[bx], cx	;@0EE2A
	mov	al, 0F2h	;@0EE2D
	test	word ptr [si+0Eh], 200h	;@0EE2F
	je	@@3	;@0EE34
	mov	al, 0FAh	;@0EE36
@@3:	and	byte ptr es:[bx+5], al	;@0EE38
	pop	si	;@0EE3C
	mov	ax, bx	;@0EE3D
	or	ax, 7	;@0EE3F
	pop	si	;@0EE42
	pop	bp	;@0EE43
	ret	2	;@0EE44
FREE_DESCRIPTOR:	push	bp	;@0EE47
	mov	bp, sp	;@0EE48
	mov	bx, word ptr [bp+4]	;@0EE4A
	cmp	bx, 1000h	;@0EE4D
	jae	@@1	;@0EE51
	shl	bx, 3	;@0EE53
	add	bx, 1007h	;@0EE56
@@1:	push	ds	;@0EE5A
	mov	ds, word ptr ds:[0Ch]	;@0EE5B
	inc	word ptr ds:[5EAh]	;@0EE5F
	mov	es, word ptr ds:[3CCh]	;@0EE63
	and	bx, -8	;@0EE67
	mov	ax, word ptr ds:[5E6h]	;@0EE6A
	mov	word ptr es:[bx+2], ax	;@0EE6D
	mov	word ptr ds:[5E6h], bx	;@0EE71
	pop	ds	;@0EE75
	pop	bp	;@0EE76
	ret	2	;@0EE77
	push	bp	;@0EE7A
	mov	bp, sp	;@0EE7B
	push	si	;@0EE7D
	push	di	;@0EE7E
	push	ds	;@0EE7F
	mov	di, word ptr [bp+8]	;@0EE80
	mov	cx, word ptr [di+0Ch]	;@0EE83
	les	si, dword ptr [di+12h]	;@0EE86
	push	word ptr es:[si]	;@0EE89
	test	word ptr [di+0Eh], 800h	;@0EE8C
	je	@@2	;@0EE91
	mov	ax, word ptr [di]	;@0EE93
	mov	dx, word ptr [di+2]	;@0EE95
	call	MAP_SCRATCH_SELECTOR_2	;@0EE98
	mov	ds, ax	;@0EE9B
	jmp	short @@3	;@0EE9D
@@2:	mov	ds, word ptr es:[si]	;@0EE9F
@@3:	jcxz	@@5	;@0EEA2
	mov	ax, word ptr [bp+4]	;@0EEA4
	mov	dx, word ptr [bp+6]	;@0EEA7
	call	MAP_SCRATCH_SELECTOR	;@0EEAA
	mov	es, ax	;@0EEAD
	xor	si, si	;@0EEAF
	xor	di, di	;@0EEB1
	cld	;@0EEB3
	add	cx, 1	;@0EEB4
	dec	cx	;@0EEB7
	adc	cx, 0	;@0EEB8
	rcr	cx, 1	;@0EEBB
	jmp	short @@4	;@0EEBD
	pushf	;@0EEBF
	shr	cx, 1	;@0EEC0
	.386p
	rep movsd	;@0EEC2
	.286p
	rcl	cx, 1	;@0EEC5
	popf	;@0EEC7
@@4:	rep movsw	;@0EEC8
	jae	@@5	;@0EECA
	movsb	;@0EECC
@@5:	pop	bx	;@0EECD
	cmp	bx, 1000h	;@0EECE
	jae	@@6	;@0EED2
	shl	bx, 3	;@0EED4
	add	bx, 1007h	;@0EED7
@@6:	mov	ax, word ptr [bp+4]	;@0EEDB
	mov	dx, word ptr [bp+6]	;@0EEDE
	call	SET_SELECTOR_BASE	;@0EEE1
	pop	ds	;@0EEE4
	mov	di, word ptr [bp+8]	;@0EEE5
	mov	word ptr [di], ax	;@0EEE8
	mov	word ptr [di+2], dx	;@0EEEA
	cmp	byte ptr ds:[8], 1	;@0EEED
	je	@@8	;@0EEF2
	mov	bx, word ptr [bp+8]	;@0EEF4
	cmp	bx, word ptr ds:[38h]	;@0EEF7
	jne	@@8	;@0EEFB
	mov	cx, 4	;@0EEFD
	mov	bx, ds	;@0EF00
@@7:	add	bx, 8	;@0EF02
	add	ax, 40h	;@0EF05
	adc	dl, 0	;@0EF08
	push	cx	;@0EF0B
	call	SET_SELECTOR_BASE	;@0EF0C
	pop	cx	;@0EF0F
	loop	@@7	;@0EF10
@@8:	pop	di	;@0EF12
	pop	si	;@0EF13
	pop	bp	;@0EF14
	ret	6	;@0EF15
	push	bp	;@0EF18
	mov	bp, sp	;@0EF19
	push	si	;@0EF1B
	push	di	;@0EF1C
	push	ds	;@0EF1D
	mov	di, word ptr [bp+8]	;@0EF1E
	mov	cx, word ptr [di+0Ch]	;@0EF21
	les	si, dword ptr [di+12h]	;@0EF24
	push	word ptr es:[si]	;@0EF27
	test	word ptr [di+0Eh], 800h	;@0EF2A
	je	@@9	;@0EF2F
	mov	ax, word ptr [di]	;@0EF31
	mov	dx, word ptr [di+2]	;@0EF33
	call	MAP_SCRATCH_SELECTOR_2	;@0EF36
	mov	ds, ax	;@0EF39
	jmp	short @@10	;@0EF3B
@@9:	mov	ds, word ptr es:[si]	;@0EF3D
@@10:	jcxz	@@15	;@0EF40
	mov	ax, word ptr [bp+4]	;@0EF42
	mov	dx, word ptr [bp+6]	;@0EF45
	call	MAP_SCRATCH_SELECTOR	;@0EF48
	mov	es, ax	;@0EF4B
	add	cx, 1	;@0EF4D
	dec	cx	;@0EF50
	adc	cx, 0	;@0EF51
	mov	si, cx	;@0EF54
	dec	si	;@0EF56
	mov	di, si	;@0EF57
	std	;@0EF59
	rcr	cx, 1	;@0EF5A
	jae	@@11	;@0EF5C
	movsb	;@0EF5E
@@11:	dec	si	;@0EF5F
	jmp	short @@13	;@0EF60
	shr	cx, 1	;@0EF62
	jae	@@12	;@0EF64
	mov	di, si	;@0EF66
	movsw	;@0EF68
@@12:	dec	si	;@0EF69
	dec	si	;@0EF6A
	mov	di, si	;@0EF6B
	.386p
	rep movsd	;@0EF6D
	.286p
	jmp	short @@14	;@0EF70
@@13:	mov	di, si	;@0EF72
	rep movsw	;@0EF74
@@14:	cld	;@0EF76
@@15:	pop	bx	;@0EF77
	cmp	bx, 1000h	;@0EF78
	jae	@@16	;@0EF7C
	shl	bx, 3	;@0EF7E
	add	bx, 1007h	;@0EF81
@@16:	mov	ax, word ptr [bp+4]	;@0EF85
	mov	dx, word ptr [bp+6]	;@0EF88
	call	SET_SELECTOR_BASE	;@0EF8B
	pop	ds	;@0EF8E
	mov	di, word ptr [bp+8]	;@0EF8F
	mov	word ptr [di], ax	;@0EF92
	mov	word ptr [di+2], dx	;@0EF94
	cmp	byte ptr ds:[8], 1	;@0EF97
	je	@@18	;@0EF9C
	mov	bx, word ptr [bp+8]	;@0EF9E
	cmp	bx, word ptr ds:[38h]	;@0EFA1
	jne	@@18	;@0EFA5
	mov	cx, 4	;@0EFA7
	mov	bx, ds	;@0EFAA
@@17:	add	bx, 8	;@0EFAC
	add	ax, 40h	;@0EFAF
	adc	dl, 0	;@0EFB2
	push	cx	;@0EFB5
	call	SET_SELECTOR_BASE	;@0EFB6
	pop	cx	;@0EFB9
	loop	@@17	;@0EFBA
@@18:	pop	di	;@0EFBC
	pop	si	;@0EFBD
	pop	bp	;@0EFBE
	ret	6	;@0EFBF
	push	bp	;@0EFC2
	mov	bp, sp	;@0EFC3
	push	si	;@0EFC5
	push	di	;@0EFC6
	push	ds	;@0EFC7
	mov	di, word ptr [bp+8]	;@0EFC8
	mov	cx, word ptr [di+0Ch]	;@0EFCB
	jcxz	@@22	;@0EFCE
	les	si, dword ptr [di+12h]	;@0EFD0
	test	word ptr [di+0Eh], 800h	;@0EFD3
	je	@@19	;@0EFD8
	mov	ax, word ptr [di]	;@0EFDA
	mov	dx, word ptr [di+2]	;@0EFDC
	call	MAP_SCRATCH_SELECTOR_2	;@0EFDF
	mov	ds, ax	;@0EFE2
	jmp	short @@20	;@0EFE4
@@19:	mov	ds, word ptr es:[si]	;@0EFE6
@@20:	mov	ax, word ptr [bp+4]	;@0EFE9
	mov	dx, word ptr [bp+6]	;@0EFEC
	call	MAP_SCRATCH_SELECTOR	;@0EFEF
	mov	es, ax	;@0EFF2
	xor	si, si	;@0EFF4
	xor	di, di	;@0EFF6
	cld	;@0EFF8
	add	cx, 1	;@0EFF9
	dec	cx	;@0EFFC
	adc	cx, 0	;@0EFFD
	rcr	cx, 1	;@0F000
	jmp	short @@21	;@0F002
	pushf	;@0F004
	shr	cx, 1	;@0F005
	.386p
	rep movsd	;@0F007
	.286p
	rcl	cx, 1	;@0F00A
	popf	;@0F00C
@@21:	rep movsw	;@0F00D
	jae	@@22	;@0F00F
	movsb	;@0F011
@@22:	pop	ds	;@0F012
	pop	di	;@0F013
	pop	si	;@0F014
	pop	bp	;@0F015
	ret	6	;@0F016
	push	bp	;@0F019
	mov	bp, sp	;@0F01A
	push	si	;@0F01C
	push	di	;@0F01D
	push	ds	;@0F01E
	mov	di, word ptr [bp+8]	;@0F01F
	mov	cx, word ptr [di+0Ch]	;@0F022
	jcxz	@@24	;@0F025
	mov	ax, word ptr [di]	;@0F027
	mov	dx, word ptr [di+2]	;@0F029
	call	MAP_SCRATCH_SELECTOR	;@0F02C
	push	ax	;@0F02F
	mov	ax, word ptr [bp+4]	;@0F030
	mov	dx, word ptr [bp+6]	;@0F033
	call	MAP_SCRATCH_SELECTOR_2	;@0F036
	mov	ds, ax	;@0F039
	pop	es	;@0F03B
	xor	si, si	;@0F03C
	xor	di, di	;@0F03E
	cld	;@0F040
	add	cx, 1	;@0F041
	dec	cx	;@0F044
	adc	cx, 0	;@0F045
	rcr	cx, 1	;@0F048
	jmp	short @@23	;@0F04A
	db	9Ch, 0D1h, 0E9h, 0F3h, 66h, 0A5h, 0D1h, 0D1h, 9Dh	;@0F04C
@@23:	rep movsw	;@0F055
	jae	@@24	;@0F057
	movsb	;@0F059
@@24:	pop	ds	;@0F05A
	pop	di	;@0F05B
	pop	si	;@0F05C
	pop	bp	;@0F05D
	ret	6	;@0F05E
ALLOC_DESCRIPTOR_TABLE:	push	bp	;@0F061
	mov	bp, sp	;@0F062
	sub	sp, 4	;@0F064
	push	si	;@0F067
	push	di	;@0F068
	mov	ax, word ptr [bp+6]	;@0F069
	mov	dx, 18h	;@0F06C
	imul	dx	;@0F06F
	add	ax, 140h	;@0F071
	mov	word ptr [bp-4], ax	;@0F074
	mov	bx, word ptr [bp+0Ah]	;@0F077
	mov	ah, 0EDh	;@0F07A
	int	21h	;@0F07C
	or	cx, cx	;@0F07E
	jne	@@1	;@0F080
	mov	ax, 1000h	;@0F082
	jmp	@@12	;@0F085
@@1:	mov	bx, cs	;@0F088
	mov	ah, 0EDh	;@0F08A
	int	21h	;@0F08C
	push	ds	;@0F08E
	mov	ax, cs	;@0F08F
	mov	ds, ax	;@0F091
	xor	si, si	;@0F093
	mov	bx, si	;@0F095
	mov	ax, 0E801h	;@0F097
	int	21h	;@0F09A
	pop	ds	;@0F09C
	jae	@@2	;@0F09D
	mov	ax, 1002h	;@0F09F
	jmp	@@12	;@0F0A2
@@2:	mov	bx, ax	;@0F0A5
	mov	ax, 0E902h	;@0F0A7
	int	21h	;@0F0AA
	mov	es, bx	;@0F0AC
	mov	word ptr es:[2CB3h], bx	;@0F0AE
	cmp	byte ptr ds:[3D2h], 3	;@0F0B3
	jne	@@3	;@0F0B8
	mov	ax, 9090h	;@0F0BA
	mov	es, word ptr cs:[2CB3h]	;@0F0BD
	mov	word ptr es:[218Dh], ax	;@0F0C2
	mov	word ptr es:[2230h], ax	;@0F0C6
	mov	word ptr es:[22D2h], ax	;@0F0CA
	mov	word ptr es:[231Ah], ax	;@0F0CE
@@3:	push	ds	;@0F0D2
	push	ds	;@0F0D3
	push	ds	;@0F0D4
	mov	ax, 0E503h	;@0F0D5
	int	21h	;@0F0D8
	pop	ds	;@0F0DA
	mov	word ptr ds:[3CCh], ax	;@0F0DB
	mov	word ptr ds:[3D0h], bx	;@0F0DE
	shl	cx, 3	;@0F0E2
	add	cx, 80h	;@0F0E5
	cmp	cx, 1000h	;@0F0E9
	jae	@@4	;@0F0ED
	mov	cx, 1000h	;@0F0EF
@@4:	mov	word ptr ds:[5ECh], cx	;@0F0F2
	mov	di, cx	;@0F0F6
	or	di, 7	;@0F0F8
	mov	word ptr ds:[3C6h], di	;@0F0FB
	add	di, 8	;@0F0FF
	mov	word ptr ds:[3C8h], di	;@0F102
	add	cx, 60h	;@0F106
	mov	word ptr ds:[5E6h], cx	;@0F109
	shl	dx, 3	;@0F10D
	mov	word ptr ds:[5E8h], dx	;@0F110
	mov	ds, ax	;@0F114
	mov	di, cx	;@0F116
@@5:	lea	ax, [di+8]	;@0F118
	mov	word ptr [di+2], ax	;@0F11B
	mov	di, ax	;@0F11E
	cmp	di, dx	;@0F120
	jb	@@5	;@0F122
	mov	word ptr [di-6], 0	;@0F124
	mov	ds, bx	;@0F129
	mov	di, cx	;@0F12B
	sub	di, 60h	;@0F12D
@@6:	mov	word ptr [di], 8000h	;@0F130
	add	di, 8	;@0F134
	cmp	di, dx	;@0F137
	jb	@@6	;@0F139
	pop	ds	;@0F13B
	sub	dx, cx	;@0F13C
	shr	dx, 3	;@0F13E
	mov	word ptr ds:[5EAh], dx	;@0F141
	mov	ax, word ptr ds:[3C6h]	;@0F145
	and	ax, 0FFF8h	;@0F148
	mov	word ptr ds:[3CAh], ax	;@0F14B
	les	bx, dword ptr ds:[3CAh]	;@0F14E
	mov	word ptr es:[bx], 0FFFFh	;@0F152
	mov	byte ptr es:[bx+5], 0F2h	;@0F157
	mov	word ptr es:[bx+6], 0	;@0F15C
	mov	ax, word ptr ds:[3C8h]	;@0F162
	and	ax, 0FFF8h	;@0F165
	mov	word ptr ds:[3CAh], ax	;@0F168
	les	bx, dword ptr ds:[3CAh]	;@0F16B
	mov	word ptr es:[bx], 0FFFFh	;@0F16F
	mov	byte ptr es:[bx+5], 0F2h	;@0F174
	mov	word ptr es:[bx+6], 0	;@0F179
	mov	word ptr ds:[3CAh], 0	;@0F17F
	mov	bx, word ptr [bp+0Ah]	;@0F185
	mov	ah, 0EDh	;@0F188
	int	21h	;@0F18A
	push	si	;@0F18C
	push	bx	;@0F18D
	push	cx	;@0F18E
	push	dx	;@0F18F
	push	0	;@0F190
	push	3	;@0F192
	mov	dx, si	;@0F194
	mov	ax, bx	;@0F196
	mov	bx, word ptr ds:[3C6h]	;@0F198
	add	bx, 30h	;@0F19C
	mov	cx, 5	;@0F19F
	mov	word ptr ds:[396h], bx	;@0F1A2
	mov	es, word ptr ds:[3CCh]	;@0F1A6
	and	bx, -8	;@0F1AA
@@7:	mov	word ptr es:[bx+6], 0	;@0F1AD
	mov	word ptr es:[bx+2], ax	;@0F1B3
	mov	byte ptr es:[bx+4], dl	;@0F1B7
	mov	word ptr es:[bx], 0FFFFh	;@0F1BB
	mov	byte ptr es:[bx+5], 0F2h	;@0F1C0
	add	bx, 8	;@0F1C5
	add	ax, 40h	;@0F1C8
	adc	dl, 0	;@0F1CB
	loop	@@7	;@0F1CE
	mov	es, word ptr ds:[396h]	;@0F1D0
	xor	di, di	;@0F1D4
	mov	ax, di	;@0F1D6
	mov	cx, word ptr [bp-4]	;@0F1D8
	shr	cx, 1	;@0F1DB
	cld	;@0F1DD
	rep stosw	;@0F1DE
	mov	ds, word ptr ds:[396h]	;@0F1E0
	mov	ax, 140h	;@0F1E4
	mov	word ptr [bp-2], ax	;@0F1E7
	mov	word ptr ds:[3Ah], ax	;@0F1EA
	jmp	short @@9	;@0F1ED
@@8:	mov	ax, word ptr [bp-2]	;@0F1EF
	add	ax, 18h	;@0F1F2
	mov	bx, word ptr [bp-2]	;@0F1F5
	mov	word ptr [bx+14h], ax	;@0F1F8
	add	word ptr [bp-2], 18h	;@0F1FB
@@9:	mov	ax, word ptr [bp-2]	;@0F1FF
	cmp	ax, word ptr [bp-4]	;@0F202
	jb	@@8	;@0F205
	sub	word ptr [bp-2], 18h	;@0F207
	mov	bx, word ptr [bp-2]	;@0F20B
	mov	word ptr [bx+14h], 0	;@0F20E
	mov	ax, word ptr [bp+6]	;@0F213
	mov	word ptr ds:[3Ch], ax	;@0F216
	call	INIT_BANK	;@0F219
	mov	al, byte ptr ds:[9]	;@0F21C
	or	al, 6	;@0F21F
	mov	byte ptr ds:[9], al	;@0F221
	push	word ptr [bp-4]	;@0F224
	call	HEAP_ALLOC_NODE	;@0F227
	mov	word ptr [bp-2], ax	;@0F22A
	mov	word ptr ds:[38h], ax	;@0F22D
	mov	bx, word ptr [bp-2]	;@0F230
	mov	word ptr [bx+12h], 396h	;@0F233
	mov	word ptr [bx+14h], 1A7h	;@0F238
	mov	bx, word ptr [bp-2]	;@0F23D
	or	word ptr [bx+0Eh], 8000h	;@0F240
	push	word ptr [bp-2]	;@0F245
	push	0	;@0F248
	call	NODE_SELECTOR	;@0F24A
	mov	word ptr ds:[2Ch], 22E9h	;@0F24D
	mov	word ptr ds:[2Eh], 2292h	;@0F253
	mov	word ptr ds:[30h], 214Ah	;@0F259
	mov	word ptr ds:[32h], 21E8h	;@0F25F
	mov	word ptr ds:[2Ah], 1F3Ch	;@0F265
	cmp	word ptr [bp+4], 20h	;@0F26B
	jae	@@10	;@0F26F
	mov	ax, 20h	;@0F271
	jmp	short @@11	;@0F274
@@10:	mov	ax, word ptr [bp+4]	;@0F276
	and	ax, 0FFFCh	;@0F279
@@11:	mov	word ptr ds:[36h], ax	;@0F27C
	call	RH_NEWPAGE	;@0F27F
	mov	word ptr ds:[34h], ax	;@0F282
	pop	ds	;@0F285
	xor	ax, ax	;@0F286
@@12:	pop	di	;@0F288
	pop	si	;@0F289
	leave	;@0F28A
	ret	8	;@0F28B
	push	bp	;@0F28E
	mov	bp, sp	;@0F28F
	push	ds	;@0F291
	mov	ax, 1A7h	;@0F292
	mov	ds, ax	;@0F295
	pop	ds	;@0F297
	pop	bp	;@0F298
	retf	6	;@0F299
RH_SELF_CALL_BEFORE_SWAP:	push	bp	;@0F29C
	mov	bp, sp	;@0F29D
	call	RH_SELF_CALL_BEFORE_SWAP	;@0F29F
	pop	bp	;@0F2A2
	ret	;@0F2A3
BANK5_NOOP_NODE_HOOK:	push	bp	;@0F2A4
	mov	bp, sp	;@0F2A5
	pop	bp	;@0F2A7
	ret	6	;@0F2A8
	push	bp	;@0F2AB
	mov	bp, sp	;@0F2AC
	pop	bp	;@0F2AE
	ret	4	;@0F2AF
INIT_NULL_BANK:	push	bp	;@0F2B2
	mov	bp, sp	;@0F2B3
	push	ds	;@0F2B5
	push	0	;@0F2B6
	push	0	;@0F2B8
	push	0	;@0F2BA
	push	0	;@0F2BC
	push	4	;@0F2BE
	push	0	;@0F2C0
	call	INIT_BANK	;@0F2C2
	mov	word ptr ds:[26h], 1322h	;@0F2C5
	mov	word ptr ds:[28h], 134Fh	;@0F2CB
	mov	word ptr ds:[2Ch], 2574h	;@0F2D1
	mov	word ptr ds:[2Eh], 2574h	;@0F2D7
	mov	word ptr ds:[30h], 2574h	;@0F2DD
	mov	word ptr ds:[2Ah], 257Bh	;@0F2E3
	pop	ds	;@0F2E9
	xor	ax, ax	;@0F2EA
	pop	bp	;@0F2EC
	ret	;@0F2ED
CALL_SELF_FOREVER_RG2BEND:	push	bp	;@0F2EE
	mov	bp, sp	;@0F2EF
	call	CALL_SELF_FOREVER_RG2BEND	;@0F2F1
	pop	bp	;@0F2F4
	ret	;@0F2F5
EMS_READ_NODE:	push	bp	;@0F2F6
	mov	bp, sp	;@0F2F7
	dec	sp	;@0F2F9
	dec	sp	;@0F2FA
	push	si	;@0F2FB
	push	di	;@0F2FC
	mov	byte ptr [bp-1], 0	;@0F2FD
	push	ax	;@0F301
EMS_TRANSFER:	pop	ax	;@0F302
	mov	ax, word ptr [bp+4]	;@0F303
	mov	dx, word ptr [bp+6]	;@0F306
	call	MAP_SCRATCH_SELECTOR	;@0F309
	mov	word ptr [bp+4], ax	;@0F30C
	mov	di, word ptr [bp+8]	;@0F30F
	mov	dx, word ptr ds:[36h]	;@0F312
	mov	ah, 47h	;@0F316
	call	EMS_CALL	;@0F318
	shl	ah, 1	;@0F31B
	jb	@@6	;@0F31D
	mov	ax, word ptr [di]	;@0F31F
	mov	dx, word ptr [di+2]	;@0F321
	mov	bx, 4000h	;@0F324
	div	bx	;@0F327
	mov	bx, ax	;@0F329
	mov	si, dx	;@0F32B
	shr	si, 1	;@0F32D
	mov	dx, word ptr [di+0Ch]	;@0F32F
	add	dx, 1	;@0F332
	rcr	dx, 1	;@0F335
	xor	di, di	;@0F337
@@1:	mov	cx, 2000h	;@0F339
	sub	cx, si	;@0F33C
	cmp	cx, dx	;@0F33E
	jb	@@2	;@0F340
	mov	cx, dx	;@0F342
@@2:	sub	dx, cx	;@0F344
	push	dx	;@0F346
	mov	dx, word ptr ds:[36h]	;@0F347
	mov	ax, 4400h	;@0F34B
	call	EMS_CALL	;@0F34E
	pop	dx	;@0F351
	shl	ah, 1	;@0F352
	jb	@@5	;@0F354
	shl	si, 1	;@0F356
	push	ds	;@0F358
	push	bx	;@0F359
	mov	ax, word ptr [bp+4]	;@0F35A
	mov	bx, word ptr ds:[38h]	;@0F35D
	cmp	byte ptr [bp-1], 0	;@0F361
	je	@@3	;@0F365
	xchg	ax, bx	;@0F367
	xchg	si, di	;@0F368
@@3:	mov	es, ax	;@0F36A
	mov	ds, bx	;@0F36C
	pop	bx	;@0F36E
	cld	;@0F36F
	rep movsw	;@0F370
	pop	ds	;@0F372
	inc	bx	;@0F373
	cmp	byte ptr [bp-1], 0	;@0F374
	je	@@4	;@0F378
	xchg	si, di	;@0F37A
@@4:	xor	si, si	;@0F37C
	or	dx, dx	;@0F37E
	jne	@@1	;@0F380
	clc	;@0F382
@@5:	pushf	;@0F383
	mov	dx, word ptr ds:[36h]	;@0F384
	mov	ah, 48h	;@0F388
	call	EMS_CALL	;@0F38A
	popf	;@0F38D
	jae	@@6	;@0F38E
@@6:	pop	di	;@0F390
	pop	si	;@0F391
	leave	;@0F392
	ret	6	;@0F393
EMS_WRITE_NODE:	push	bp	;@0F396
	mov	bp, sp	;@0F397
	dec	sp	;@0F399
	dec	sp	;@0F39A
	push	si	;@0F39B
	push	di	;@0F39C
	mov	byte ptr [bp-1], 1	;@0F39D
	mov	si, 2	;@0F3A1
	mov	di, 2	;@0F3A4
	call	EMS_TRANSFER	;@0F3A7
	pop	di	;@0F3AA
	pop	si	;@0F3AB
	leave	;@0F3AC
	ret	6	;@0F3AD
EMS_MOVE_NODE:	push	bp	;@0F3B0
	mov	bp, sp	;@0F3B1
	dec	sp	;@0F3B3
	dec	sp	;@0F3B4
	push	si	;@0F3B5
	push	di	;@0F3B6
	mov	bx, word ptr [bp+8]	;@0F3B7
	mov	ax, word ptr [bx+0Ch]	;@0F3BA
	mov	word ptr [bp-2], ax	;@0F3BD
	mov	ax, word ptr [bp+4]	;@0F3C0
	mov	dx, word ptr [bp+6]	;@0F3C3
	mov	bx, 4000h	;@0F3C6
	div	bx	;@0F3C9
	push	ax	;@0F3CB
	shr	dx, 1	;@0F3CC
	push	dx	;@0F3CE
@@1:	mov	si, word ptr [bp+8]	;@0F3CF
	mov	ax, word ptr [si]	;@0F3D2
	mov	dx, word ptr [si+2]	;@0F3D4
	mov	bx, 4000h	;@0F3D7
	div	bx	;@0F3DA
	mov	bx, ax	;@0F3DC
	push	dx	;@0F3DE
	mov	di, dx	;@0F3DF
	shr	di, 1	;@0F3E1
	mov	dx, word ptr [bp-2]	;@0F3E3
	add	dx, 1	;@0F3E6
	rcr	dx, 1	;@0F3E9
	mov	ax, 4401h	;@0F3EB
	xor	si, si	;@0F3EE
@@2:	push	ax	;@0F3F0
	push	dx	;@0F3F1
	mov	dx, word ptr ds:[36h]	;@0F3F2
	call	EMS_CALL	;@0F3F6
	pop	dx	;@0F3F9
	shl	ah, 1	;@0F3FA
	jb	@@8	;@0F3FC
	mov	cx, 2000h	;@0F3FE
	sub	cx, di	;@0F401
	cmp	cx, dx	;@0F403
	jb	@@3	;@0F405
	mov	cx, dx	;@0F407
@@3:	add	si, cx	;@0F409
	inc	bx	;@0F40B
	xor	di, di	;@0F40C
	sub	dx, cx	;@0F40E
	pop	ax	;@0F410
	je	@@4	;@0F411
	inc	al	;@0F413
	cmp	al, 4	;@0F415
	jb	@@2	;@0F417
@@4:	shl	dx, 1	;@0F419
	mov	word ptr [bp-2], dx	;@0F41B
	mov	dx, si	;@0F41E
	shl	si, 1	;@0F420
	mov	ax, si	;@0F422
	mov	si, word ptr [bp+8]	;@0F424
	add	word ptr [si], ax	;@0F427
	adc	word ptr [si+2], 0	;@0F429
	pop	si	;@0F42D
	pop	di	;@0F42E
	pop	bx	;@0F42F
@@5:	mov	cx, 2000h	;@0F430
	sub	cx, di	;@0F433
	cmp	cx, dx	;@0F435
	jb	@@6	;@0F437
	mov	cx, dx	;@0F439
@@6:	sub	dx, cx	;@0F43B
	push	dx	;@0F43D
	mov	dx, word ptr ds:[36h]	;@0F43E
	mov	ax, 4400h	;@0F442
	call	EMS_CALL	;@0F445
	pop	dx	;@0F448
	shl	ah, 1	;@0F449
	jb	@@8	;@0F44B
	shl	di, 1	;@0F44D
	push	ds	;@0F44F
	mov	ax, word ptr ds:[38h]	;@0F450
	mov	es, ax	;@0F453
	add	ax, word ptr ds:[3Ah]	;@0F455
	mov	ds, ax	;@0F459
	cld	;@0F45B
	rep movsw	;@0F45C
	pop	ds	;@0F45E
	cmp	di, 4000h	;@0F45F
	jne	@@7	;@0F463
	inc	bx	;@0F465
	xor	di, di	;@0F466
@@7:	or	dx, dx	;@0F468
	jne	@@5	;@0F46A
	cmp	word ptr [bp-2], 0	;@0F46C
	je	@@9	;@0F470
	push	bx	;@0F472
	shr	di, 1	;@0F473
	push	di	;@0F475
	jmp	@@1	;@0F476
@@8:	add	sp, 8	;@0F479
@@9:	mov	bx, word ptr [bp+8]	;@0F47C
	mov	ax, word ptr [bp+6]	;@0F47F
	mov	dx, word ptr [bp+4]	;@0F482
	mov	word ptr [bx+2], ax	;@0F485
	mov	word ptr [bx], dx	;@0F488
	pop	di	;@0F48A
	pop	si	;@0F48B
	leave	;@0F48C
	ret	6	;@0F48D
	push	bp	;@0F490
	mov	bp, sp	;@0F491
	dec	sp	;@0F493
	dec	sp	;@0F494
	mov	bx, word ptr ds:[14h]	;@0F495
	mov	ax, word ptr [bx+14h]	;@0F499
	mov	word ptr [bp-2], ax	;@0F49C
	cmp	ax, word ptr ds:[14h]	;@0F49F
	jne	@@10	;@0F4A3
	xor	ax, ax	;@0F4A5
	jmp	short @@15	;@0F4A7
@@10:	mov	bx, word ptr [bp-2]	;@0F4A9
	mov	ax, word ptr [bx+14h]	;@0F4AC
	cmp	ax, word ptr ds:[14h]	;@0F4AF
	jne	@@13	;@0F4B3
	mov	ax, word ptr [bx+6]	;@0F4B5
	mov	dx, word ptr [bx+4]	;@0F4B8
	cmp	ax, word ptr [bp+6]	;@0F4BB
	jb	@@12	;@0F4BE
	jne	@@11	;@0F4C0
	cmp	dx, word ptr [bp+4]	;@0F4C2
	jb	@@12	;@0F4C5
@@11:	jmp	short @@14	;@0F4C7
@@12:	xor	ax, ax	;@0F4C9
	jmp	short @@15	;@0F4CB
@@13:	mov	es, word ptr ds:[0Ch]	;@0F4CD
	mov	dx, word ptr ds:[36h]	;@0F4D1
	mov	ah, 47h	;@0F4D5
	call	EMS_CALL	;@0F4D7
	shl	ah, 1	;@0F4DA
	jb	@@14	;@0F4DC
	push	word ptr [bp+6]	;@0F4DE
	push	word ptr [bp+4]	;@0F4E1
	push	word ptr ds:[16h]	;@0F4E4
	push	word ptr ds:[18h]	;@0F4E8
	call	GATHER_FREE_AT_HIGH_END	;@0F4EC
	mov	word ptr [bp-2], ax	;@0F4EF
	mov	dx, word ptr ds:[36h]	;@0F4F2
	mov	ah, 48h	;@0F4F6
	call	EMS_CALL	;@0F4F8
	shl	ah, 1	;@0F4FB
	jae	@@14	;@0F4FD
@@14:	mov	ax, word ptr [bp-2]	;@0F4FF
@@15:	leave	;@0F502
	ret	4	;@0F503
	push	bp	;@0F506
	mov	bp, sp	;@0F507
	sub	sp, 8	;@0F509
	push	ds	;@0F50C
	mov	ax, 1A7h	;@0F50D
	mov	ds, ax	;@0F510
	cmp	word ptr [bp+0Ah], 0	;@0F512
	jne	@@21	;@0F516
	call	far ptr PM_0F79A	;@0F518
	or	ax, ax	;@0F51D
	jne	@@16	;@0F51F
	xor	dx, dx	;@0F521
	xor	ax, ax	;@0F523
	jmp	@@24	;@0F525
@@16:	mov	ax, 137h	;@0F528
	mov	es, ax	;@0F52B
	mov	ax, word ptr es:[26h]	;@0F52D
	cmp	ax, word ptr [bp+8]	;@0F531
	ja	@@17	;@0F534
	xor	dx, dx	;@0F536
	xor	ax, ax	;@0F538
	jmp	@@24	;@0F53A
@@17:	cmp	word ptr [bp+6], 0	;@0F53D
	je	@@18	;@0F541
	mov	ax, 137h	;@0F543
	mov	es, ax	;@0F546
	mov	ax, word ptr es:[26h]	;@0F548
	sub	ax, word ptr [bp+8]	;@0F54C
	cmp	ax, word ptr [bp+6]	;@0F54F
	jae	@@19	;@0F552
@@18:	mov	ax, 137h	;@0F554
	mov	es, ax	;@0F557
	mov	ax, word ptr es:[26h]	;@0F559
	sub	ax, word ptr [bp+8]	;@0F55D
	mov	word ptr [bp+6], ax	;@0F560
@@19:	cmp	word ptr [bp+6], 4	;@0F563
	jae	@@20	;@0F567
	xor	dx, dx	;@0F569
	xor	ax, ax	;@0F56B
	jmp	@@24	;@0F56D
@@20:	push	word ptr [bp+0Ah]	;@0F570
	push	word ptr [bp+8]	;@0F573
	push	word ptr [bp+6]	;@0F576
	call	far ptr PM_0F850	;@0F579
	or	ax, ax	;@0F57E
	je	@@22	;@0F580
	xor	dx, dx	;@0F582
	xor	ax, ax	;@0F584
	jmp	@@24	;@0F586
@@21:	cmp	word ptr [bp+6], 4	;@0F589
	jae	@@22	;@0F58D
	xor	dx, dx	;@0F58F
	xor	ax, ax	;@0F591
	jmp	@@24	;@0F593
@@22:	mov	ax, 4000h	;@0F596
	mul	word ptr [bp+8]	;@0F599
	mov	word ptr [bp-4], ax	;@0F59C
	mov	word ptr [bp-2], dx	;@0F59F
	mov	ax, 4000h	;@0F5A2
	mul	word ptr [bp+6]	;@0F5A5
	mov	word ptr [bp-8], ax	;@0F5A8
	mov	word ptr [bp-6], dx	;@0F5AB
	push	word ptr [bp-2]	;@0F5AE
	push	word ptr [bp-4]	;@0F5B1
	push	dx	;@0F5B4
	push	ax	;@0F5B5
	mov	ax, 3	;@0F5B6
	push	ax	;@0F5B9
	mov	ax, 1	;@0F5BA
	push	ax	;@0F5BD
	call	INIT_BANK	;@0F5BE
	mov	ax, 137h	;@0F5C1
	mov	es, ax	;@0F5C4
	mov	ax, word ptr es:[22h]	;@0F5C6
	mov	word ptr ds:[36h], ax	;@0F5CA
	mov	ax, 137h	;@0F5CD
	mov	es, ax	;@0F5D0
	mov	ax, word ptr es:[20h]	;@0F5D2
	mov	word ptr ds:[38h], ax	;@0F5D6
	mov	word ptr ds:[34h], 0FFFFh	;@0F5D9
	mov	word ptr ds:[3Ah], 400h	;@0F5DF
	mov	word ptr ds:[2Ch], 2666h	;@0F5E5
	mov	word ptr ds:[2Eh], 25C6h	;@0F5EB
	mov	word ptr ds:[30h], 2680h	;@0F5F1
	mov	word ptr ds:[2Ah], 2760h	;@0F5F7
	push	ds	;@0F5FD
	pop	es	;@0F5FE
	mov	ds, word ptr ds:[0Ch]	;@0F5FF
	mov	bx, word ptr ds:[3C6h]	;@0F603
	add	bx, 10h	;@0F607
	mov	ax, word ptr es:[38h]	;@0F60A
	mov	word ptr es:[38h], bx	;@0F60E
	mov	word ptr es:[3Ah], 8	;@0F613
	and	bx, -8	;@0F61A
	mov	dx, 10h	;@0F61D
	mul	dx	;@0F620
	mov	es, word ptr ds:[3CCh]	;@0F622
	mov	cx, 4	;@0F626
@@23:	mov	word ptr es:[bx+2], ax	;@0F629
	mov	byte ptr es:[bx+4], dl	;@0F62D
	mov	word ptr es:[bx], 0FFFFh	;@0F631
	mov	byte ptr es:[bx+5], 0F2h	;@0F636
	add	bx, 8	;@0F63B
	add	ax, 4000h	;@0F63E
	adc	dl, 0	;@0F641
	loop	@@23	;@0F644
	mov	dx, word ptr [bp-6]	;@0F646
	mov	ax, word ptr [bp-8]	;@0F649
@@24:	pop	ds	;@0F64C
	leave	;@0F64D
	retf	6	;@0F64E
RELEASE_EMS_BANK:	push	bp	;@0F651
	mov	bp, sp	;@0F652
	call	far ptr PM_0F8B8	;@0F654
	pop	bp	;@0F659
	ret	;@0F65A
@@1:	push	bp	;@0F65B
	mov	bp, sp	;@0F65C
	call	@@1	;@0F65E
	pop	bp	;@0F661
	ret	;@0F662
	push	bp	;@0F663
	mov	bp, sp	;@0F664
	push	ds	;@0F666
	mov	ax, 1A7h	;@0F667
	mov	ds, ax	;@0F66A
	mov	ax, word ptr [bp+0Ch]	;@0F66C
	mov	dx, word ptr [bp+0Ah]	;@0F66F
	mov	word ptr [bp+0Ch], ax	;@0F672
	mov	word ptr [bp+0Ah], dx	;@0F675
	mov	ax, word ptr [bp+8]	;@0F678
	mov	dx, word ptr [bp+6]	;@0F67B
	mov	word ptr [bp+8], ax	;@0F67E
	mov	word ptr [bp+6], dx	;@0F681
	xor	dx, dx	;@0F684
	xor	ax, ax	;@0F686
	pop	ds	;@0F688
	pop	bp	;@0F689
	retf	8	;@0F68A
	db	37h, 1	;@0F68D
HEAP_PROGRAM_DS:	cmpsw	;@0F68F
	add	word ptr [di+4Dh], ax	;@0F690
	dec	bp	;@0F693
	pop	ax	;@0F694
	pop	ax	;@0F695
	pop	ax	;@0F696
	pop	ax	;@0F697
	xor	byte ptr [bx+si], al	;@0F698
	push	bp	;@0F69A
	mov	bp, sp	;@0F69B
	sub	sp, 102h	;@0F69D
	push	ds	;@0F6A1
	mov	ds, word ptr cs:[295Dh]	;@0F6A2
	push	si	;@0F6A7
	push	di	;@0F6A8
	test	byte ptr ds:[28h], 1	;@0F6A9
	je	@@2	;@0F6AE
	test	byte ptr ds:[28h], 2	;@0F6B0
	jne	@@1	;@0F6B5
	jmp	@@6	;@0F6B7
@@1:	mov	ax, word ptr ds:[26h]	;@0F6BA
	jmp	@@8	;@0F6BD
@@2:	push	ds	;@0F6C0
	push	cs	;@0F6C1
	pop	ds	;@0F6C2
	mov	dx, 2961h	;@0F6C3
	mov	ax, 3D00h	;@0F6C6
	int	21h	;@0F6C9
	pop	ds	;@0F6CB
	mov	bx, ax	;@0F6CC
	jb	@@4	;@0F6CE
	mov	ax, 4400h	;@0F6D0
	int	21h	;@0F6D3
	jb	@@3	;@0F6D5
	test	dx, 80h	;@0F6D7
	je	@@3	;@0F6DB
	mov	ax, 4407h	;@0F6DD
	int	21h	;@0F6E0
	jb	@@3	;@0F6E2
	push	ax	;@0F6E4
	mov	ah, 3Eh	;@0F6E5
	int	21h	;@0F6E7
	pop	ax	;@0F6E9
	cmp	al, 0FFh	;@0F6EA
	je	@@5	;@0F6EC
@@3:	mov	ah, 3Eh	;@0F6EE
	int	21h	;@0F6F0
@@4:	jmp	@@7	;@0F6F2
@@5:	mov	ax, 3567h	;@0F6F5
	int	21h	;@0F6F8
	mov	ax, es	;@0F6FA
	or	ax, bx	;@0F6FC
	je	@@4	;@0F6FE
	mov	ah, 40h	;@0F700
	call	EMS_CALL	;@0F702
	or	ah, ah	;@0F705
	jne	@@4	;@0F707
	mov	byte ptr ds:[28h], 1	;@0F709
	mov	ah, 46h	;@0F70E
	call	EMS_CALL	;@0F710
	or	ah, ah	;@0F713
	jne	@@4	;@0F715
	cmp	al, 32h	;@0F717
	jb	@@4	;@0F719
	mov	byte ptr ds:[29h], al	;@0F71B
	mov	ah, 41h	;@0F71E
	call	EMS_CALL	;@0F720
	or	ah, ah	;@0F723
	jne	@@4	;@0F725
	mov	word ptr ds:[20h], bx	;@0F727
@@6:	mov	ah, 42h	;@0F72B
	call	EMS_CALL	;@0F72D
	or	ah, ah	;@0F730
	jne	@@7	;@0F732
	mov	word ptr ds:[26h], bx	;@0F734
	mov	word ptr ds:[22h], 0FFFFh	;@0F738
	mov	ax, bx	;@0F73E
	jmp	short @@8	;@0F740
@@7:	xor	ax, ax	;@0F742
	mov	byte ptr ds:[28h], 0	;@0F744
@@8:	pop	di	;@0F749
	pop	si	;@0F74A
	pop	ds	;@0F74B
	mov	sp, bp	;@0F74C
	pop	bp	;@0F74E
	retf	;@0F74F
	push	bp	;@0F750
	mov	bp, sp	;@0F751
	push	ds	;@0F753
	mov	ds, word ptr cs:[295Dh]	;@0F754
	test	byte ptr ds:[28h], 1	;@0F759
	jne	@@9	;@0F75E
	jmp	@@12	;@0F760
@@9:	test	byte ptr ds:[28h], 2	;@0F763
	je	@@10	;@0F768
	xor	ax, ax	;@0F76A
	jmp	@@13	;@0F76C
@@10:	or	byte ptr ds:[28h], 2	;@0F76F
	mov	ax, word ptr [bp+8]	;@0F774
	mov	word ptr ds:[24h], ax	;@0F777
	mov	bx, word ptr [bp+6]	;@0F77A
	mov	word ptr ds:[26h], bx	;@0F77D
	mov	dx, word ptr [bp+0Ah]	;@0F781
	or	dx, dx	;@0F784
	jne	@@11	;@0F786
	mov	ah, 43h	;@0F788
	call	EMS_CALL	;@0F78A
	or	ah, ah	;@0F78D
	jne	@@12	;@0F78F
	or	byte ptr ds:[28h], 4	;@0F791
@@11:	mov	word ptr ds:[22h], dx	;@0F796
	mov	ah, 47h	;@0F79A
	call	EMS_CALL	;@0F79C
	or	ah, ah	;@0F79F
	jne	@@12	;@0F7A1
	mov	dx, word ptr ds:[22h]	;@0F7A3
	mov	ah, 48h	;@0F7A7
	call	EMS_CALL	;@0F7A9
	mov	al, ah	;@0F7AC
	jmp	short @@13	;@0F7AE
@@12:	mov	ax, 0FFFFh	;@0F7B0
@@13:	pop	ds	;@0F7B3
	pop	bp	;@0F7B4
	retf	6	;@0F7B5
	push	bp	;@0F7B8
	mov	bp, sp	;@0F7B9
	push	ds	;@0F7BB
	mov	ds, word ptr cs:[295Dh]	;@0F7BC
	test	byte ptr ds:[28h], 4	;@0F7C1
	je	@@14	;@0F7C6
	mov	dx, word ptr ds:[22h]	;@0F7C8
	cmp	dx, -1	;@0F7CC
	je	@@14	;@0F7CF
	mov	ah, 45h	;@0F7D1
	call	EMS_CALL	;@0F7D3
	mov	word ptr ds:[22h], 0FFFFh	;@0F7D6
	mov	byte ptr ds:[28h], 0	;@0F7DC
@@14:	pop	ds	;@0F7E1
	pop	bp	;@0F7E2
	retf	;@0F7E3
EMS_CALL:	push	es	;@0F7E4
	push	ds	;@0F7E5
	push	di	;@0F7E6
	push	si	;@0F7E7
	pushf	;@0F7E8
	push	dx	;@0F7E9
	push	cx	;@0F7EA
	push	bx	;@0F7EB
	push	ax	;@0F7EC
	mov	dx, sp	;@0F7ED
	push	ss	;@0F7EF
	pop	ds	;@0F7F0
	mov	bx, 8	;@0F7F1
	mov	ax, 0E367h	;@0F7F4
	int	21h	;@0F7F7
	pop	ax	;@0F7F9
	pop	bx	;@0F7FA
	pop	cx	;@0F7FB
	pop	dx	;@0F7FC
	popf	;@0F7FD
	pop	si	;@0F7FE
	pop	di	;@0F7FF
	pop	ds	;@0F800
	pop	es	;@0F801
	ret	;@0F802
	xor	ax, ax	;@0F803
	mov	dx, dx	;@0F805
	retf	;@0F807
	push	bp	;@0F808
	mov	bp, sp	;@0F809
	push	ds	;@0F80B
	mov	ds, word ptr cs:[295Dh]	;@0F80C
	push	si	;@0F811
	push	di	;@0F812
	test	byte ptr ds:[32h], 1	;@0F813
	jne	@@1	;@0F818
	jmp	@@6	;@0F81A
@@1:	test	byte ptr ds:[32h], 2	;@0F81D
	je	@@2	;@0F822
	xor	ax, ax	;@0F824
	jmp	@@7	;@0F826
@@2:	or	byte ptr ds:[32h], 2	;@0F829
	mov	ax, word ptr [bp+0Ah]	;@0F82E
	mov	dx, word ptr [bp+0Ch]	;@0F831
	mov	si, word ptr [bp+6]	;@0F834
	mov	di, word ptr [bp+8]	;@0F837
	mov	bx, word ptr ds:[33h]	;@0F83A
	or	bx, word ptr ds:[35h]	;@0F83E
	je	@@4	;@0F842
	mov	ax, si	;@0F844
	mov	dx, di	;@0F846
	add	ax, 3FFh	;@0F848
	adc	dx, 0	;@0F84B
	mov	bx, 400h	;@0F84E
	div	bx	;@0F851
	xchg	ax, dx	;@0F853
	mov	ah, 9	;@0F854
	call	dword ptr ds:[33h]	;@0F856
	or	ax, ax	;@0F85A
	je	@@3	;@0F85C
	mov	word ptr ds:[37h], dx	;@0F85E
	mov	ah, 0Ch	;@0F862
	call	dword ptr ds:[33h]	;@0F864
	or	ax, ax	;@0F868
	je	@@3	;@0F86A
	mov	word ptr ds:[2Ah], bx	;@0F86C
	mov	word ptr ds:[2Ch], dx	;@0F870
	mov	word ptr ds:[39h], bx	;@0F874
	mov	word ptr ds:[3Bh], dx	;@0F878
	mov	ax, bx	;@0F87C
	add	ax, si	;@0F87E
	adc	dx, di	;@0F880
	jmp	short @@5	;@0F882
@@3:	jmp	@@6	;@0F884
@@4:	mov	word ptr ds:[2Ah], ax	;@0F887
	mov	word ptr ds:[2Ch], dx	;@0F88A
	xor	bx, bx	;@0F88E
	mov	es, bx	;@0F890
	push	ds	;@0F892
	mov	bx, 177h	;@0F893
	mov	ds, bx	;@0F896
	mov	bx, word ptr es:[64h]	;@0F898
	mov	word ptr ds:[2Fh], bx	;@0F89D
	mov	bx, word ptr es:[66h]	;@0F8A1
	mov	word ptr ds:[31h], bx	;@0F8A6
	mov	word ptr es:[64h], 3Fh	;@0F8AA
	mov	word ptr es:[66h], 177h	;@0F8B1
	mov	word ptr ds:[3Ah], ax	;@0F8B8
	mov	byte ptr ds:[3Ch], dl	;@0F8BB
	add	ax, si	;@0F8BF
	adc	dx, di	;@0F8C1
	mov	word ptr ds:[2Ch], ax	;@0F8C3
	mov	byte ptr ds:[2Eh], dl	;@0F8C6
	pop	ds	;@0F8CA
@@5:	mov	word ptr ds:[2Eh], ax	;@0F8CB
	mov	word ptr ds:[30h], dx	;@0F8CE
	xor	ax, ax	;@0F8D2
	jmp	short @@7	;@0F8D4
@@6:	mov	ax, 0FFFFh	;@0F8D6
@@7:	pop	di	;@0F8D9
	pop	si	;@0F8DA
	pop	ds	;@0F8DB
	pop	bp	;@0F8DC
	retf	8	;@0F8DD
	push	bp	;@0F8E0
	mov	bp, sp	;@0F8E1
	push	ds	;@0F8E3
	mov	ds, word ptr cs:[295Dh]	;@0F8E4
	cmp	byte ptr ds:[32h], 0	;@0F8E9
	je	@@9	;@0F8EE
	cmp	word ptr ds:[37h], 0	;@0F8F0
	je	@@8	;@0F8F5
	mov	ah, 0Dh	;@0F8F7
	mov	dx, word ptr ds:[37h]	;@0F8F9
	call	dword ptr ds:[33h]	;@0F8FD
	mov	ah, 0Ah	;@0F901
	mov	dx, word ptr ds:[37h]	;@0F903
	call	dword ptr ds:[33h]	;@0F907
	jmp	short @@9	;@0F90B
@@8:	xor	ax, ax	;@0F90D
	mov	es, ax	;@0F90F
	mov	ax, word ptr es:[66h]	;@0F911
	cmp	ax, 177h	;@0F915
	jne	@@9	;@0F918
	push	ds	;@0F91A
	mov	ds, ax	;@0F91B
	mov	ax, word ptr ds:[2Fh]	;@0F91D
	mov	word ptr es:[64h], ax	;@0F920
	mov	ax, word ptr ds:[31h]	;@0F924
	mov	word ptr es:[66h], ax	;@0F927
	pop	ds	;@0F92B
	mov	byte ptr ds:[32h], 0	;@0F92C
@@9:	pop	ds	;@0F931
	pop	bp	;@0F932
	retf	;@0F933
MOVE_EXTENDED_MEMORY:	push	ds	;@0F934
	push	es	;@0F935
	add	si, 1	;@0F936
	adc	di, 0	;@0F939
	and	si, -2	;@0F93C
	cld	;@0F93F
	mov	ds, word ptr cs:[295Dh]	;@0F940
	cmp	word ptr ds:[37h], 0	;@0F945
	je	@@5	;@0F94A
	mov	word ptr ds:[3Dh], si	;@0F94C
	mov	word ptr ds:[3Fh], di	;@0F950
	cmp	dl, 10h	;@0F954
	jb	@@1	;@0F957
	mov	si, word ptr ds:[37h]	;@0F959
	mov	word ptr ds:[41h], si	;@0F95D
	sub	ax, word ptr ds:[39h]	;@0F961
	sbb	dx, word ptr ds:[3Bh]	;@0F965
	jmp	@@2	;@0F969
@@1:	mov	word ptr ds:[41h], 0	;@0F96C
	ror	dx, 4	;@0F972
@@2:	mov	word ptr ds:[43h], ax	;@0F975
	mov	word ptr ds:[45h], dx	;@0F978
	cmp	cl, 10h	;@0F97C
	jb	@@3	;@0F97F
	mov	si, word ptr ds:[37h]	;@0F981
	mov	word ptr ds:[47h], si	;@0F985
	sub	bx, word ptr ds:[39h]	;@0F989
	sbb	cx, word ptr ds:[3Bh]	;@0F98D
	jmp	@@4	;@0F991
@@3:	mov	word ptr ds:[47h], 0	;@0F994
	ror	cx, 4	;@0F99A
@@4:	mov	word ptr ds:[49h], bx	;@0F99D
	mov	word ptr ds:[4Bh], cx	;@0F9A1
	mov	ah, 0Bh	;@0F9A5
	nosmart
	lea	si, ds:[3Dh]	;@0F9A7
	smart
	call	dword ptr ds:[33h]	;@0F9AB
	or	ax, ax	;@0F9AF
	jne	@@7	;@0F9B1
	stc	;@0F9B3
	jmp	short @@6	;@0F9B4
@@5:	shr	di, 1	;@0F9B6
	rcr	si, 1	;@0F9B8
	mov	word ptr ds:[4Fh], ax	;@0F9BA
	mov	byte ptr ds:[51h], dl	;@0F9BD
	mov	word ptr ds:[57h], bx	;@0F9C1
	mov	byte ptr ds:[59h], cl	;@0F9C5
	mov	cx, si	;@0F9C9
	nosmart
	lea	si, ds:[3Dh]	;@0F9CB
	smart
	push	ds	;@0F9CF
	pop	es	;@0F9D0
	mov	ah, 87h	;@0F9D1
	int	15h	;@0F9D3
	jae	@@7	;@0F9D5
@@6:	sbb	ax, ax	;@0F9D7
	stc	;@0F9D9
	jmp	short @@8	;@0F9DA
@@7:	xor	ax, ax	;@0F9DC
@@8:	pop	es	;@0F9DE
	pop	ds	;@0F9DF
	ret	;@0F9E0
	db	0, 0, 0, 0	;@0F9E1
CALL_BANK_HANDLER:	pop	ax	;@0F9E5
	mov	bx, sp	;@0F9E6
	xchg	word ptr ss:[bx+8], ax	;@0F9E8
	mov	bx, ax	;@0F9EC
	mov	bl, byte ptr [bx+16h]	;@0F9EE
	xor	bh, bh	;@0F9F1
	shl	bx, 1	;@0F9F3
	shl	bx, 1	;@0F9F5
	mov	es, word ptr cs:[2CB1h]	;@0F9F7
	call	dword ptr es:[bx]	;@0F9FC
	ret	;@0F9FF
FIND_LINEAR_ENTRY:	push	bp	;@0FA00
	mov	bp, sp	;@0FA01
	push	ds	;@0FA03
	mov	ds, word ptr cs:[295Dh]	;@0FA04
	mov	cx, word ptr cs:[2CB1h]	;@0FA09
	jcxz	@@7	;@0FA0E
	mov	es, cx	;@0FA10
	mov	ax, word ptr [bp+4]	;@0FA12
	mov	dx, word ptr [bp+6]	;@0FA15
	mov	cx, word ptr ds:[12h]	;@0FA18
	shr	cx, 1	;@0FA1C
	shr	cx, 1	;@0FA1E
	xor	bx, bx	;@0FA20
@@1:	cmp	word ptr es:[bx+2], dx	;@0FA22
	jne	@@2	;@0FA26
	cmp	word ptr es:[bx], ax	;@0FA28
	je	@@5	;@0FA2B
@@2:	add	bx, 4	;@0FA2D
	loop	@@1	;@0FA30
	mov	bx, word ptr ds:[12h]	;@0FA32
	cmp	bx, word ptr ds:[10h]	;@0FA36
	jb	@@4	;@0FA3A
	cmp	bx, 100h	;@0FA3C
	jb	@@3	;@0FA40
	xor	bx, bx	;@0FA42
	jmp	@@6	;@0FA44
@@3:	mov	ax, 1000h	;@0FA47
	push	ax	;@0FA4A
	push	ax	;@0FA4B
	push	word ptr cs:[2CB3h]	;@0FA4C
	mov	ax, 2CB1h	;@0FA51
	push	ax	;@0FA54
	add	bx, 10h	;@0FA55
	push	bx	;@0FA58
	call	far ptr PM_0E758	;@0FA59
	xor	bx, bx	;@0FA5E
	or	ax, ax	;@0FA60
	jne	@@6	;@0FA62
@@4:	mov	es, word ptr cs:[2CB1h]	;@0FA64
	mov	bx, word ptr ds:[12h]	;@0FA69
	mov	ax, word ptr [bp+4]	;@0FA6D
	mov	word ptr es:[bx], ax	;@0FA70
	mov	ax, word ptr [bp+6]	;@0FA73
	mov	word ptr es:[bx+2], ax	;@0FA76
	add	word ptr ds:[12h], 4	;@0FA7A
@@5:	shr	bx, 1	;@0FA7F
	shr	bx, 1	;@0FA81
@@6:	mov	ax, bx	;@0FA83
	pop	ds	;@0FA85
	pop	bp	;@0FA86
	ret	4	;@0FA87
@@7:	mov	es, word ptr cs:[295Fh]	;@0FA8A
	mov	al, byte ptr es:[38Eh]	;@0FA8F
	push	ax	;@0FA93
	mov	byte ptr es:[38Eh], 0	;@0FA94
	push	word ptr cs:[2CB3h]	;@0FA9A
	mov	ax, 2CB1h	;@0FA9F
	push	ax	;@0FAA2
	mov	ax, 10h	;@0FAA3
	push	ax	;@0FAA6
	call	far ptr PM_0E348	;@0FAA7
	mov	es, word ptr cs:[295Fh]	;@0FAAC
	pop	bx	;@0FAB1
	mov	byte ptr es:[38Eh], bl	;@0FAB2
	xor	bx, bx	;@0FAB7
	or	ax, ax	;@0FAB9
	jne	@@6	;@0FABB
	mov	word ptr ds:[10h], 10h	;@0FABD
	mov	word ptr ds:[12h], 4	;@0FAC3
	jmp	@@4	;@0FAC9
FIND_LINEAR_ENTRY_1:	mov	bx, sp	;@0FACB
	xchg	word ptr ss:[bx+8], dx	;@0FACD
	xchg	word ptr ss:[bx+6], ax	;@0FAD1
	pop	bx	;@0FAD5
	pop	es	;@0FAD6
	pop	cx	;@0FAD7
	push	dx	;@0FAD8
	push	ax	;@0FAD9
	push	cx	;@0FADA
	push	es	;@0FADB
	push	bx	;@0FADC
	jmp	far ptr PM_0E758	;@0FADD
FIND_LINEAR_ENTRY_2:	mov	bx, sp	;@0FAE2
	xchg	word ptr ss:[bx+6], dx	;@0FAE4
	xchg	word ptr ss:[bx+4], ax	;@0FAE8
	pop	bx	;@0FAEC
	pop	es	;@0FAED
	push	dx	;@0FAEE
	push	ax	;@0FAEF
	xor	cx, cx	;@0FAF0
	push	cx	;@0FAF2
	push	es	;@0FAF3
	push	bx	;@0FAF4
	jmp	far ptr PM_0E758	;@0FAF5
RESIZE_POOL_BLOCK:	mov	dx, 1000h	;@0FAFA
	mov	ax, dx	;@0FAFD
	jmp	FIND_LINEAR_ENTRY_1	;@0FAFF
	mov	dx, 20h	;@0FB01
	mov	ax, dx	;@0FB04
	jmp	FIND_LINEAR_ENTRY_2	;@0FB06
	xor	dx, dx	;@0FB08
	mov	ax, 20h	;@0FB0A
	jmp	FIND_LINEAR_ENTRY_2	;@0FB0D
HEAP_MODE_SET_BIT13:	mov	dx, 2000h	;@0FB0F
	mov	ax, dx	;@0FB12
	jmp	FIND_LINEAR_ENTRY_2	;@0FB14
FIX_HEAP_NODE_LOW:	mov	dx, 8	;@0FB16
	mov	ax, dx	;@0FB19
	jmp	FIND_LINEAR_ENTRY_2	;@0FB1B
	mov	dx, 10h	;@0FB1D
	mov	ax, dx	;@0FB20
	jmp	FIND_LINEAR_ENTRY_2	;@0FB22
	xor	dx, dx	;@0FB24
	mov	ax, 18h	;@0FB26
	jmp	FIND_LINEAR_ENTRY_2	;@0FB29
	mov	dx, 808h	;@0FB2B
	mov	ax, dx	;@0FB2E
	jmp	FIND_LINEAR_ENTRY_1	;@0FB30
	mov	dx, 810h	;@0FB32
	mov	ax, dx	;@0FB35
	jmp	FIND_LINEAR_ENTRY_1	;@0FB37
	mov	dx, 2008h	;@0FB39
	mov	ax, dx	;@0FB3C
	jmp	FIND_LINEAR_ENTRY_2	;@0FB3E
	mov	dx, 40h	;@0FB40
	mov	ax, dx	;@0FB43
	jmp	FIND_LINEAR_ENTRY_2	;@0FB45
HEAP_MODE_SET_BITS56:	mov	dx, 60h	;@0FB47
	mov	ax, dx	;@0FB4A
	jmp	FIND_LINEAR_ENTRY_2	;@0FB4C
	xor	dx, dx	;@0FB4E
	mov	ax, 40h	;@0FB50
	jmp	FIND_LINEAR_ENTRY_2	;@0FB53
	retf	;@0FB55
	jmp	far ptr PM_0E42C	;@0FB56
RH_SELF_CALL_AFTER_OVR_CODE:	push	bp	;@0FB5B
	mov	bp, sp	;@0FB5C
	call	RH_SELF_CALL_AFTER_OVR_CODE	;@0FB5E
	pop	bp	;@0FB61
	ret	;@0FB62
RH_SELF_CALL_BEFORE_DOS_IO:	push	bp	;@0FB63
	mov	bp, sp	;@0FB64
	call	RH_SELF_CALL_BEFORE_DOS_IO	;@0FB66
	pop	bp	;@0FB69
	ret	;@0FB6A
DOS_ALLOC_FAR:	push	bp	;@0FB6B
	mov	bp, sp	;@0FB6C
	sub	sp, 4	;@0FB6E
	push	ds	;@0FB71
	mov	ax, 1A7h	;@0FB72
	mov	ds, ax	;@0FB75
	cmp	word ptr [bp+8], -1	;@0FB77
	jne	@@1	;@0FB7B
	cmp	word ptr [bp+6], -1	;@0FB7D
	jne	@@1	;@0FB81
	mov	cx, 0FFFFh	;@0FB83
	mov	dx, cx	;@0FB86
	mov	ax, 0E800h	;@0FB88
	int	21h	;@0FB8B
	mov	ax, 0E800h	;@0FB8D
	int	21h	;@0FB90
	mov	word ptr [bp-4], 0	;@0FB92
	mov	word ptr [bp-2], ax	;@0FB97
	jmp	short @@2	;@0FB9A
@@1:	mov	cx, word ptr [bp+8]	;@0FB9C
	mov	dx, word ptr [bp+6]	;@0FB9F
	mov	ax, 0E800h	;@0FBA2
	int	21h	;@0FBA5
	mov	word ptr [bp-4], 0	;@0FBA7
	mov	word ptr [bp-2], ax	;@0FBAC
	cmp	word ptr [bp-4], 0	;@0FBAF
	jae	@@2	;@0FBB3
	xor	dx, dx	;@0FBB5
	xor	ax, ax	;@0FBB7
	jmp	short @@3	;@0FBB9
@@2:	mov	dx, word ptr [bp-2]	;@0FBBB
	mov	ax, word ptr [bp-4]	;@0FBBE
@@3:	pop	ds	;@0FBC1
	leave	;@0FBC2
	retf	4	;@0FBC3
DOS_FREE_FAR:	push	bp	;@0FBC6
	mov	bp, sp	;@0FBC7
	push	ds	;@0FBC9
	mov	ax, 1A7h	;@0FBCA
	mov	ds, ax	;@0FBCD
	mov	es, word ptr [bp+8]	;@0FBCF
	mov	ax, 4900h	;@0FBD2
	int	21h	;@0FBD5
	cmp	ax, 0Ah	;@0FBD7
	jae	@@1	;@0FBDA
	mov	ax, word ptr ds:[390h]	;@0FBDC
	jmp	short @@2	;@0FBDF
@@1:	xor	ax, ax	;@0FBE1
@@2:	pop	ds	;@0FBE3
	pop	bp	;@0FBE4
	retf	4	;@0FBE5
	db	8 dup (0)	;@0FBE8
Y0BDA0	ends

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

Y10650	segment para public 'CODE'
	assume	cs:Y10650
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
Y10650	ends

Y10E50	segment para public 'CODE'
	assume	cs:Y10E50
	db	6Fh, 0, 8, 0, 1, 0, 8, 0, 6Fh, 0, 29h, 0, 1, 0, 8, 0, 7Fh, 0, 24h	;@10E50
	db	0, 1, 0, 9, 0, 8Fh, 0, 4Ch, 0, 1, 0, 4, 0, 9Fh, 0, 3Ah, 0, 1, 0
	db	0Ch, 0, 0AFh, 0, 89h, 0, 1, 0, 0Ah, 0, 0BFh, 0, 5Eh, 0, 1, 0, 9
	db	0, 0CFh, 0, 9Eh, 0, 1, 0, 0Eh, 0, 0DFh, 0, 0B8h, 2Eh, 1, 0, 0Eh
	db	0, 0E7h, 0, 60h, 9, 0, 0, 0, 0, 0F7h, 0, 0, 8, 0, 0, 0, 0, 37h
	db	1, 0, 0, 1, 0, 0, 0, 37h, 1, 0, 0, 0, 0, 0, 0, 37h, 1, 0, 0, 0
	db	0, 0, 0
Y10E50	ends

Y10EC0	segment para public 'CODE'
	assume	cs:Y10EC0
	db	37h, 1, 0D8h, 1, 0, 0, 0, 0, 57h, 1, 0FFh, 0FFh, 4, 0, 0, 0	;@10EC0
Y10EC0	ends

Y10ED0	segment para public 'CODE'
	assume	cs:Y10ED0
	db	57h, 1, 0FFh, 0FFh, 4, 0, 0, 0, 67h, 1, 0FFh, 0FFh, 4, 0, 0, 0	;@10ED0
Y10ED0	ends

Y10EE0	segment para public 'CODE'
	assume	cs:Y10EE0
	db	77h, 1, 0FFh, 0FFh, 4, 0, 0, 0, 87h, 1, 0FFh, 0FFh, 4, 0, 0, 0	;@10EE0
	db	97h, 1, 0B0h, 1, 0, 0, 0, 0, 0A7h, 1, 22h, 6, 0, 0, 0, 0, 0B7h
	db	1, 3, 0, 4, 0, 4, 0, 0D7h, 1, 0, 0, 0, 0, 0, 0, 0D7h, 1, 0D8h
	db	0FCh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0
Y10EE0	ends

Y10F30	segment para public 'CODE'
	assume	cs:Y10F30
	db	6, 'DGROUP', 7, 'BEGDATA', 7, 'ENDCODE', 3, 'BSS', 7, 'FAR_BSS'	;@10F30
	db	9, '__GHOST__', 6, 'DEBSYM', 6, 'DEBTYP', 8, '_COMDEF_', 5, 'STACK'
	db	4, 'CODE', 4, '????', 8, '@OVYDATA', 7, 'STUBSEG', 9, '_EXEINFO_'
	db	7, 'OVRINFO', 0Ch, '__SEGTABLE__', 0Dh, '__SEGTABEND__', 0Bh, '__OVRTRAP__'
	db	0Bh, '__EXENAME__', 0Bh, '__EXEDATE__', 0Ch, '__OvrPrepare', 5
	db	'_TEXT', 6, '_edata', 4, '_end', 6, 'FIARQQ', 6, 'FISRQQ', 6, 'FICRQQ'
	db	6, 'FIERQQ', 6, 'FIDRQQ', 6, 'FIWRQQ', 6
Y10F30	ends

Y11030	segment para public 'CODE'
	assume	cs:Y11030
	db	'FJARQQ', 6, 'FJSRQQ', 6, 'FJCRQQ', 5, '__WEP', 3, 'WEPJ', 0, 4Ch	;@11030
	db	4, 80h, 65h, 0, 54h, 4, 80h, 6Fh, 0, 56h, 4, 80h, 5Dh, 0, 52h
	db	4, 80h, 0, 0, 24h, 4, 80h, 7, 0, 2Eh, 4, 80h, 0Fh, 0, 30h, 4, 80h
	db	17h, 0, 26h, 4, 80h, 1Bh, 0, 28h, 4, 80h, 3Bh, 0, 2Ah, 4, 80h
	db	44h, 0, 2Ch, 4, 80h, 23h, 0, 36h, 4, 80h, 0C3h, 0, 38h, 4, 80h
	db	2Dh, 0, 32h, 4, 80h, 34h, 0, 34h, 4, 80h, 4Fh, 0, 4Eh, 4, 80h
	db	54h, 0, 50h, 4, 80h, 0D5h, 0, 60h, 4, 0, 0DCh, 0, 62h, 4, 0, 0E3h
	db	0, 64h, 4, 0, 0EAh, 0, 66h, 4, 0, 0F1h, 0, 68h, 4, 0, 0F8h, 0
	db	6Ah, 4, 0, 0FFh, 0, 6Ch, 4, 0, 6, 1, 6Eh, 4, 0, 0Dh, 1, 70h, 4
	db	0, 1Ah, 1, 72h, 4, 0, 14h, 1, 74h, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0A8h, 0, 0ACh, 0, 0AEh, 0, 0B2h, 0, 0B4h, 0, 0B8h, 0, 0BAh
	db	0, 0BEh, 0, 0C0h, 0, 0C5h, 0, 0C8h, 0, 0CCh, 0, 0CFh, 0, 0D4h
	db	0, 0D7h, 0, 0DBh, 0, 0DDh, 0, 0E1h, 0, 0E4h, 0, 0E9h, 0, 0F0h
	db	0, 0F4h, 0, 0F6h, 0, 0FAh, 0, 0FDh, 0, 1, 1, 4, 1, 8, 1, 0Ah, 1
	db	0Eh, 1, 11h, 1, 15h, 1, 17h, 1, 1Bh, 1, 1Eh, 1, 22h, 1, 25h, 1
	db	29h, 1, 2Bh, 1, 2Fh, 1, 31h, 1, 35h, 1, 37h, 1, 3Bh, 1, 3Eh, 1
	db	42h, 1, 46h, 1, 4Ah, 1, 4Ch, 1, 4Fh, 1, 51h, 1, 56h, 1, 59h, 1
	db	5Eh, 1, 61h, 1, 66h, 1, 6Ah, 1, 6Fh, 1, 72h, 1, 77h, 1, 7Ah, 1
	db	7Fh, 1, 82h, 1, 86h, 1, 89h, 1, 8Eh, 1, 91h, 1, 96h, 1, 9Ah, 1
	db	9Eh, 1, 0A1h, 1, 0A6h, 1, 0A9h, 1, 0ADh, 1, 0AFh, 1, 0B4h, 1, 0B7h
	db	1, 0BBh, 1, 0BDh, 1, 0C2h, 1, 0, 0, 0, 0, 'add', 0, 2Bh, 0, 'adr'
	db	0, 26h, 0, 'and', 0, 26h, 0, 'asg', 0, 3Dh, 0, 'land', 0, 26h
	db	26h, 0, 'lor', 0, 7Ch, 7Ch, 0, 'call', 0, 28h, 29h, 0, 'cmp', 0
	db	7Eh, 0, 'dec', 0, 2Dh, 2Dh, 0, 'dele', 0, 'delete', 0, 'div', 0
	db	2Fh, 0, 'eql', 0, 3Dh, 3Dh, 0, 'geq'
Y11030	ends

Y111E0	segment para public 'CODE'
	assume	cs:Y111E0
	db	0, 3Eh, 3Dh, 0, 'gtr', 0, 3Eh, 0, 'inc', 0, 2Bh, 2Bh, 0, 'ind'	;@111E0
	db	0, 2Ah, 0, 'leq', 0, 3Ch, 3Dh, 0, 'lsh', 0, 3Ch, 3Ch, 0, 'lss'
	db	0, 3Ch, 0, 'mod', 0, 25h, 0, 'mul', 0, 2Ah, 0, 'neq', 0, 21h, 3Dh
	db	0, 'new', 0, 'new', 0, 'not', 0, 21h, 0, 6Fh, 72h, 0, 7Ch, 0, 'rand'
	db	0, 26h, 3Dh, 0, 'rdiv', 0, 2Fh, 3Dh, 0, 'rlsh', 0, '<<=', 0, 'rmin'
	db	0, 2Dh, 3Dh, 0, 'rmod', 0, 25h, 3Dh, 0, 'rmul', 0, 2Ah, 3Dh, 0
	db	'ror', 0, 7Ch, 3Dh, 0, 'rplu', 0, 2Bh, 3Dh, 0, 'rrsh', 0, '>>='
	db	0, 'rsh', 0, 3Eh, 3Eh, 0, 'rxor', 0, 5Eh, 3Dh, 0, 'sub', 0, 2Dh
	db	0, 'subs', 0, 5Bh, 5Dh, 0, 'xor', 0, 5Eh, 0, 'arow', 0, 2Dh, 3Eh
	db	0, ' huge ', 0, ' _seg ', 0, 'unsigned ', 0, 0, 'const ', 0, 'volatile '
	db	0, 'void', 0, 'char', 0, 'short', 0, 'int', 0, 'long', 0, 'float'
	db	0, 'double', 0, 'long double', 0, '...', 0, ' near', 0, ' far'
	db	0, ' const', 0, ' volatile', 0, 'ctr', 0, 'dtr', 0, '...', 0, 'operator '
	db	0, 'operator ', 0, ' const', 0, ' volatile', 0, 0, '         !!                     '
	db	1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 0, 14h, 14h, 14h, 14h, 14h, 14h
	db	4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 0
	db	0, 0, 0, 0, 0, 18h, 18h, 18h, 18h, 18h, 18h, 8, 8, 8, 8, 8, 8
	db	8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 0, 0, 0, 0, 20h, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, '$*$*$*', 0, 1, 0, 6, 'YOM', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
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
	db	0, 0, 0, 0, 0, 0, 0, 0, 0
Y111E0	ends

Y115B0	segment para public 'CODE'
	assume	cs:Y115B0
	db	260h dup (0)	;@115B0
Y115B0	ends

Y11810	segment para public 'CODE'
	assume	cs:Y11810
	db	0FBE0h dup (0)	;@11810
Y11810	ends

Y213F0	segment byte public 'OVRDATA'
	db	'FBOV', 0, 0, 0, 0, 30h, 12h, 1, 0, 1Dh, 0, 0, 0	;@213F0
Y213F0	ends
	end	start
