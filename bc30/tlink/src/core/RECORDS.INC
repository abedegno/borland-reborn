; RECORDS.INC: the records in the linker's tables, in its files and in the debug information.
; TLINK's records.  Most live in far-heap pools: a pool record in the tables (POOL_REC)
; gives the segment of its table, and an entry is reached as ES:[reg+field] with ES loaded from
; the table's *_SEG variable (four pools picked by the low two bits of the handle for
; modules, symbols and import references; eight, by three bits, for names).  A segment is one offset in two parallel tables
; (SEGDEF_ENTRY and SEGMENT_ENTRY).  The others are buffers in the tables (the module entry is
; built at MODULE_NAME, a debug record at DEBUG_RECORD, the Turbo Debugger header at DEBUG_HEADER_REC) or tables in the code.
; Field names come from the code that fills and reads them (the routines in brackets);
; "(inferred)" marks a guess.
; SYMBOL_ENTRY: one public, external or communal symbol. Four pools (SYMBOL_POOL_SEGS, picked by
; the low two bits of the handle), allocated cleared by MAKE_SYMBOL with SY_STUB_OFFSET and SY_NEXT_IN_SEGMENT set to FFFFh.
; [SYMBOL_ENTRY_SIZE] bytes: 10h, or 18h when debug information is wanted (the four debug words exist only then).
SYMBOL_ENTRY	struc
SY_SEGMENT	dw	?	; segment entry (10-byte SEGMENT/SEGDEF entry) of the definition; 0 for an absolute public (flag 2): the PUBDEF frame word is discarded (READ_PUBDEF_BASE, READ_EXTENDED_DICTIONARY), though DECODE_FIXUP uses this as the frame; FFFEh far / FFFFh near communal before allocation (DEF_PUBLIC, P1_COMDEF_NAMES, ALLOCATE_COMMUNAL)
SY_MODULE	dw	?	; module entry that defines it, FFFFh none (DEF_PUBLIC, ADDEXTERN, RESOLVE_COMMUNALS, SYMBOL_IS_USED)
SY_OFFSET	dd	?	; value: offset in the segment, made absolute by RELOCATE_PUBLICS (DEF_PUBLIC, DECODE_FIXUP, COMPARE_VALUES_3)
SY_STUB_OFFSET	dw	?	; offset of its 5-byte overlay stub entry, FFFFh none (ASSIGN_STUB_OFFSETS, OVERLAY_STUB_ENTRIES, TARGET_OFFSET)
SY_NEXT_IN_SEGMENT	dw	?	; next public of the same segment, the chain headed by SEGMENT_ENTRY+4, FFFFh ends (DEF_PUBLIC, RESOLVE_COMMUNALS, TARGET_OFFSET)
SY_NAME	dw	?	; name entry of the symbol (ADDEXTERN, DEF_PUBLIC, MAP_PUBLICS, COMPARE_PUBLIC_NAMES)
SY_FLAGS	db	?	; SYF_* bits below (DEF_PUBLIC, ADDEXTERN, P1_COMDEF_NAMES, NEW_IMPORT, RESOLVE_EXPORT_SYMBOLS)
SY_DEBUG_FLAGS	db	?	; debug flag byte ORed in from COMENT E1h/ECh; 5 for an absolute public (P1_COMENT_E1, P1_COMENT_EC, DEF_PUBLIC) (meaning of the values inferred)
SY_DEBUG_TYPE	dw	?	; debug type index, module base added; 0 means take the name's type; remapped through the type map (P1_COMENT_E1, ASSIGN_SYMBOL_NUMBER, SUM_DEBUG_COUNTS). Debug only.
SY_DEBUG_NUMBER	dw	?	; debug symbol number (ASSIGN_SYMBOL_NUMBER, SYMBOL_NUMBER_OF_NAME). Debug only.
SY_DEFINED_FILE	dw	?	; source file where it is defined, numbered in its module (COMENT E0h, E1h, EBh, ECh)
SY_DEFINED_LINE	dw	?	; and the line
SYMBOL_ENTRY	ends
SY_IMPORT	equ	SY_MODULE	; imported symbol (SYF_IMPORTED): its 12-byte import record (NEW_IMPORT, PROCESS_MODULE, SYMBOL_IS_USED)
SY_COMMUNAL_SIZE	equ	SY_OFFSET	; communal (SYF_COMMUNAL) before allocation: its size, the largest COMMUNAL_REC (RESOLVE_COMMUNALS, ALLOCATE_COMMUNAL)
SY_COMMUNAL_LIST	equ	SY_NEXT_IN_SEGMENT	; communal in pass 1: head of its COMMUNAL_REC list, one per defining module (P1_COMDEF_NAMES, RESOLVE_COMMUNALS, FIND_EXTERNAL_LINK_ENTRY)
SYF_REFERENCED	equ	1	; an external of a linked module refers to it (PROCESS_MODULE, LOOK_UP_SYMBOL)
SYF_ABSOLUTE	equ	2	; absolute public; DECODE_FIXUP takes SY_SEGMENT as its frame, but that is always 0 (the PUBDEF frame is discarded) (DEF_PUBLIC via PUBLIC_FLAGS, DECODE_FIXUP)
SYF_LOCAL	equ	4	; module-local (LEXTDEF/LPUBDEF/LCOMDEF) (LEXTDEF)
SYF_COMMUNAL	equ	8	; communal (COMDEF) (P1_COMDEF_NAMES, ALLOCATE_COMMUNAL clears it)
SYF_EXTERNAL	equ	10h	; external not (yet) defined (P1_EXTDEF_NAMES, NEW_IMPORT clears it)
SYF_IMPORTED	equ	20h	; imported from a DLL (NEW_IMPORT, NE_COUNT_IMPORT_RELOCS)
SYF_UNDEF_REPORTED	equ	40h	; Undefined symbol already reported (UNDEFINED_SYMBOL)
SYF_EXPORTED	equ	80h	; exported (RESOLVE_EXPORT_SYMBOLS, BUILD_ENTRY_TABLE)

; NAME_ENTRY: one hashed name. Eight pools (NAME_POOL_SEGMENTS, low three bits of the handle),
; made by LOOKUP_COUNTED_NAME (hash table at DEF_HASH_TABLE, bucket HASH_BUCKET); length (count+3) rounded up to 4, plus 4 with debug.
; The handle points at NM_SYMBOL; the words in front of it are given as negative equates below.
NAME_ENTRY	struc
NM_SYMBOL	dw	?	; symbol entry of the name, FFFFh none (LOOKUP_COUNTED_NAME, ADDEXTERN, DEF_PUBLIC, LOOK_UP_SYMBOL)
NM_LENGTH	db	?	; counted-name length in bits 0-5; bits 6-7 flags from AH of LOOKUP_COUNTED_NAME (40h for THEADR names) (LOOKUP_COUNTED_NAME, SEGDEF, ASSIGN_SYMBOL_NUMBER)
NM_TEXT	db	?	; first of NM_LENGTH characters, upper-cased unless /c; '@' (40h) marks a mangled C++ name (DEF_PUBLIC, PUT_SYMBOL_NAME, PREDEFINE_NAMES)
NAME_ENTRY	ends
NM_HASH_NEXT	equ	-2	; next name of the same hash bucket, FFFFh ends (LOOKUP_COUNTED_NAME)
NM_DEBUG_NAME	equ	-4	; debug name number, 0 until given (ASSIGN_SYMBOL_NUMBER, DEBUG_NAME_NUMBER). Debug only.
NM_DEBUG_TYPE	equ	-6	; debug type of an external from COMENT E0h (P1_COMENT_E0, ASSIGN_SYMBOL_NUMBER). Debug only.

; MODULE_ENTRY: one object module. Four pools (MODULE_POOL_SEGMENTS). Built in DS at MODULE_NAME by
; THEADR (equates MODULE_NAME..MODULE_COVERAGE_COUNT are its fields) and copied by MODEND;
; length MODULE_ENTRY_SIZES[MD_DEBUG_KIND]: 18h without debug information, 38h with (kind 2 or 4).
MODULE_ENTRY	struc
MD_NAME	dw	?	; name entry of the THEADR name (THEADR, WRITE_NAME_OF_MODULE, DEF_PUBLIC)
MD_SEGMENT_BASE	dw	?	; first of its 10-byte segment entries; the next module's is the end (THEADR, PROCESS_MODULE)
MD_EXTERN_BASE	dw	?	; first of its slots in the externals table; the next module's is the end (THEADR, PROCESS_MODULE)
MD_GROUP_BASE	dw	?	; first of its entries in the GRPDEF table (THEADR)
MD_DEBUG_SCOPE_BASE	dw	?	; first of its 17-byte debug scope entries (THEADR, FIND_SYMBOL_DEBUG_SCOPE)
MD_LINK_ORDER	dw	?	; 0 to be linked, 1 library module not (yet) needed, 2 and up linked: link order number (THEADR, PROCESS_MODULE, PROCESS_MODULES, SYMBOL_IS_USED)
MD_LIBRARY_PAGE	dw	?	; page of the module in its library, 0 for an object file (THEADR, READ_MODULE, GO_TO_NEXT_LINKED_MODULE)
MD_RELOC_COUNT	dw	?	; segment relocations of its non-overlay segments (FIXUPP1, RESOLVE_COMMUNALS, PROCESS_MODULE, PREPARE_OVERLAY_TABLES)
MD_DEBUG_KIND	db	?	; debug kind: 0 none, 2 line numbers, 4 Borland debug records; selects the entry length (COMENT, MODEND, THEADR2)
MD_IMPORT_ENTRY	dw	?	; import entry of the last IMPDEF of a COMENT A0h (COMENT_A0 via MODULE_IMPORT_ENTRY)
MD_SEGMENT_COUNT	dw	?	; number of its segments, for checking segment indexes (MODEND)
MD_NEW_OMF_FLAG	db	?	; bit 0 set by COMENT A1h, copied to MODULE_COMENT_FLAGS in pass 2 (COMENT, THEADR2)
MD_DEBUG_NUMBER	dw	?	; number of the linked module in the debug information (SUM_DEBUG_COUNTS, FIND_DEBUG_SEGMENT, BUILD_DEBUG_SEGMENTS)
MD_TYPE_COUNT	dw	?	; debug types (P1_COMENT_E3, SUM_DEBUG_COUNTS -> DEBUG_TYPES_COUNT). Fields from here exist only with debug information.
MD_MEMBER_COUNT	dw	?	; debug member entries (P1_COMENT_E2/E4, SUM_DEBUG_COUNTS -> DEBUG_MEMBERS_COUNT)
MD_SYMBOL_COUNT	dw	?	; debug symbols (P1_COMENT_E6, RESOLVE_COMMUNALS, SUM_DEBUG_COUNTS -> DEBUG_SYMBOLS_COUNT)
MD_TYPE_START	dw	?	; always 0 (THEADR: SHARED_TYPE_START, which nothing advances)
MD_MEMBER_START	dw	?	; members of the earlier modules, where its part of the list references starts (/Vt)
MD_LIST_COUNT	dw	?	; its member lists (/Vt)
MD_TYPE_REF_START	dw	?	; its first type reference (/Vt)
MD_TYPE_REF_COUNT	dw	?	; its type references (/Vt)
MD_LOCAL_COUNT	dw	?	; summed into DH_LOCALS_COUNT by SUM_DEBUG_COUNTS; nothing else writes it (always 0) (inferred: locals count)
MD_SCOPE_COUNT	dw	?	; debug scopes (P1_COMENT_E5, RESOLVE_COMMUNALS, SUM_DEBUG_COUNTS -> DEBUG_SCOPES_COUNT)
MD_LINE_COUNT	dw	?	; line numbers from LINNUM (RESOLVE_COMMUNALS, SUM_DEBUG_COUNTS -> DEBUG_LINES_COUNT)
MD_SOURCE_FILES	dw	?	; source file entries (P1_COMENT_E8, RESOLVE_COMMUNALS, P2_NEW_MODULE, SUM_DEBUG_COUNTS -> DEBUG_SOURCE_FILES_COUNT)
MD_DEBUG_SEGMENTS	dw	?	; debug segment entries (MODULE_DEBUG_SEGMENTS, SUM_DEBUG_COUNTS -> DEBUG_SEGMENTS_COUNT)
MD_CORRELATIONS	dw	?	; line correlations (RESOLVE_COMMUNALS, P2_NEW_MODULE, SUM_DEBUG_COUNTS -> DEBUG_CORRELATIONS_COUNT)
MD_CLASS_COUNT	dw	?	; C++ classes from COMENT EDh (P1_COMENT_ED, SUM_DEBUG_COUNTS -> DEBUG_CLASSES_COUNT)
MD_OVERLOAD_COUNT	dw	?	; overload entries from COMENT EDh (P1_COMENT_ED, SUM_DEBUG_COUNTS -> DEBUG_OVERLOADS_COUNT)
MD_PARENT_COUNT	dw	?	; class parent list words from COMENT EDh (P1_COMENT_ED, SUM_DEBUG_COUNTS -> DEBUG_PARENTS_COUNT)
MD_DEFINITION_COUNT	dw	?	; symbols with a source file and line of definition (COMENT E0h, E1h, E6h, EBh, ECh)
MD_COMPILER_FLAGS	db	?	; first byte of COMENT EAh, bit 80h set by MODEND when scope classes exist (P1_COMENT_EA, SUM_DEBUG_COUNTS -> HAS_SCOPE_CLASSES)
MD_COMPILER_INFO	db	?	; second byte of COMENT EAh, written with MD_COMPILER_FLAGS as a word to the debug module record (P1_COMENT_EA, P2_NEW_MODULE) (meaning inferred)
MD_COVERAGE_SIZE	dw	?	; sizes summed from COMENT EEh (coverage offsets) (P1_COMENT_EE, RESOLVE_COMMUNALS, SUM_DEBUG_COUNTS -> DEBUG_COVERAGE_SIZE)
MD_COVERAGE_COUNT	dw	?	; COMENT EEh records (coverage blocks) (P1_COMENT_EE, RESOLVE_COMMUNALS, SUM_DEBUG_COUNTS -> RECORD_DATA_SEGMENT)
MD_DEBUG_FLAGS	db	?	; 1: skip its debug records; 2: records of the format before 3, without the places of definition (COMENT)
MD_SOURCE_FILE_BASE	dw	?	; source files of the modules before it (SUM_DEBUG_COUNTS)
MD_FA_WORD	dw	?	; the word of its COMENT FAh; meaning unknown (P1_COMENT_FA, FINISH_MODULE_DEBUG)
MD_RANGE_COUNT	dw	?	; ranges of its symbols of class 8 (COUNT_DEBUG_SYMBOLS)
MD_UNUSED_49	db	?
MD_UNUSED_36	dw	?	; cleared by THEADR, never read (meaning unknown)
MODULE_ENTRY	ends

; COMMUNAL_REC: one module's definition of a communal (COMDEF) symbol, linked from SY_COMMUNAL_LIST.
; Table COMMUNAL_LIST_SEG, 12 bytes, allocated cleared by P1_COMDEF_NAMES (P1 COMDEF).
COMMUNAL_REC	struc
CM_NEXT	dw	?	; previous head of the symbol's list, FFFFh ends (P1_COMDEF_NAMES, RESOLVE_COMMUNALS, FIND_EXTERNAL_LINK_ENTRY)
CM_MODULE	dw	?	; module that gave this definition (P1_COMDEF_NAMES, FIND_EXTERNAL_LINK_ENTRY)
CM_SEGMENT	dw	?	; segment entry for a typed COMDEF, FFFEh far (61h), FFFFh near (62h) (P1_COMDEF_NAMES, RESOLVE_COMMUNALS)
CM_SIZE	dd	?	; size in bytes (element count times size for far) (P1_COMDEF_NAMES, RESOLVE_COMMUNALS picks the largest)
CM_RELOC_COUNT	dw	?	; relocations counted in data records for it (LAST_LEDATA_COMMUNAL), added to the winner's segment and module (FIXUPP1, P1_FIXUPP_NE, RESOLVE_COMMUNALS)
COMMUNAL_REC	ends

; IMPORT_REF_ENTRY: one fixup to an external, kept for NE imports. Four pools
; (IMPORT_REF_POOL_SEGS, POOL_ALLOC_CHAIN from IMPORT_REF_POOL_CURRENT), 4 bytes, filled by READ_FIXDAT.
IMPORT_REF_ENTRY	struc
IR_SEGMENT	dw	?	; segment entry of the data holding the fixup, or the communal record of LAST_LEDATA_COMMUNAL with bit 0 set (READ_FIXDAT, NE_COUNT_IMPORT_RELOCS)
IR_SYMBOL	dw	?	; symbol entry of the target external (READ_FIXDAT, NE_COUNT_IMPORT_RELOCS)
IMPORT_REF_ENTRY	ends

; FILE_ENTRY: one object or library file. DS table at [FILE_TABLE], 0Eh bytes each, [FILE_COUNT] of them,
; cleared by MAKE_FILE_TABLE; [CURRENT_LIBRARY_ENTRY] steps through it (PROCESS_FILE_LIST).
FILE_ENTRY	struc
FL_HANDLE	dw	?	; DOS handle while kept open (FILE_CACHING_ENABLED), 0 when closed (PROCESS_FILE_LIST, CLOSE_CACHED_FILES)
FL_DICT_POS	dd	?	; file position of the library's dictionary (LIBRARY_HEADER, PROCESS_FILE_LIST -> LIBRARY_DICT_POS)
FL_PAGE_SIZE	dw	?	; library page size, 0 for an object file (LIBRARY_HEADER, PROCESS_FILE_LIST -> LIBRARY_PAGE_SIZE, INPUT_IS_LIBRARY)
FL_FLAGS	db	?	; 1 = library read through its extended dictionary (READ_EXTENDED_DICTIONARY); copied to FILE_NO_DEBUG when the file is opened (PROCESS_FILE_LIST), so pass 2 skips its debug records
FL_CACHED	db	?	; 1 while the file's bytes are cached in a heap block; HEAP_CALLBACK clears it when the heap discards the block (PROCESS_FILE_LIST, HEAP_CALLBACK)
FL_CACHE_SIZE	dw	?	; byte count of the cached copy (PROCESS_FILE_LIST)
FL_CACHE_HANDLE	dw	?	; heap handle word of the cached copy, holding its segment; its address goes to POOL_INIT/FREE_HANDLE_BLOCK (PROCESS_FILE_LIST, HEAP_CALLBACK)
FILE_ENTRY	ends

; POOL_REC: a far-heap pool record in DS (8 bytes; INIT_ALL_POOLS, ALLOC_FROM_POOL, POOL_ALLOC_CHAIN).
; Every table has one.
POOL_REC	struc
PL_LIMIT	dw	?	; end of the allocated part (ALLOC_FROM_POOL)
PL_FREE	dw	?	; next free offset = end of the used part; with PL_SEG a far pointer for les (ALLOC_FROM_POOL, MAKE_SYMBOL)
PL_SEG	dw	?	; segment of the pool (the *_SEG variables)
PL_CURRENT	dw	?	; first record: the record allocated from now; later records of a table: link back to the first (POOL_ALLOC_CHAIN)
POOL_REC	ends
POOL_STEP	equ	size POOL_REC	; from one pool record of a table to the next
WORD_TABLE_HALF	equ	7FC0h	; words that fit in one pool (0FF80h bytes); a word table goes on in its second pool

; TYPE_ENTRY: with /Vt, a type that the modules share. Four pools (TYPE_POOL_SEGS), chained by the hash of the key.
TYPE_ENTRY	struc
TY_NEXT	dw	?	; next type of the bucket (TYPE_HASH_TABLE), FFFFh ends
TY_NUMBER	dw	?	; its number in the debug information, FFFFh until NUMBER_MODULE_TYPES gives one
TY_KIND	db	?	; the kind of type, the byte after the size in COMENT E3h
TY_WRITTEN	db	?	; 1 once pass 2 wrote it (P2_E3_SHARED)
TY_KEY	db	?	; the counted key MAKE_TYPE_KEY built; types with equal keys are one type
TYPE_ENTRY	ends

; MEMBER_LIST: with /Vt, a list of members that the modules share. Four pools (MEMBER_LIST_POOL_SEGS), chained by hash.
MEMBER_LIST	struc
ML_NEXT	dw	?	; next list of the bucket (LIST_HASH_TABLE), FFFFh ends
ML_NUMBER	dw	?	; number of its first member in the debug information, FFFFh until NUMBER_MODULE_LISTS
ML_LENGTH	dw	?	; number of members
ML_WRITTEN	db	?	; 1 once pass 2 wrote it (P2_E2_NEXT)
ML_ENTRIES	db	?	; 5 bytes each: info, name entry, type entry (or value)
MEMBER_LIST	ends

; PREDEFINED_NAME_REC: the table PREDEFINED_NAMES in CS, 1Ch entries of 5 bytes, read by PREDEFINE_NAMES.
PREDEFINED_NAME_REC	struc
PN_NAME	dw	?	; CS offset of the counted name (PREDEFINE_NAMES)
PN_VARIABLE	dw	?	; DS word that receives the name entry, e.g. DGROUP_NAME (PREDEFINE_NAMES)
PN_FLAGS	db	?	; passed in AH to LOOKUP_COUNTED_NAME, ORed into NM_LENGTH bits 6-7 (PREDEFINE_NAMES)
PREDEFINED_NAME_REC	ends

; SEGDEF_ENTRY: one logical segment's definition (SEGDEF_TABLE_SEG), 0Ah bytes, parallel to
; SEGMENT_ENTRY (same offset in both tables). Allocated cleared by ALLOCATE_SEGMENT (second ALLOC_FROM_POOL);
; filled by SEGDEF / READ_EXTENDED_DICTIONARY, and for made-up segments by ALLOCATE_COMMUNAL, MAKE_STUB_SEGMENTS,
; DEFINE_EXEINFO_SYMBOLS and PERFORM_LINK.
SEGDEF_ENTRY	struc
SD_NAME	dw	?	; name entry of the segment name (NUMBER_NAME_AND_CLASS bx; FIND_SEGMENT_BY_NAMES, COMPARE_SEGMENT_ORDER)
SD_CLASS	dw	?	; name entry of the class name (NUMBER_NAME_AND_CLASS dx; SEGMENT_CLASS_KIND passes it to CLASS_KIND)
SD_MODULE	dw	?	; module entry that defined it (SEGDEF CURRENT_MODULE_NUMBER, READ_EXTENDED_DICTIONARY MODULE_POOL_TOP; LINK_COMBINED_SEGMENTS indexes MODULE_POOL_SEGMENTS with it); for _EXEINFO_ the 18h-byte module record DEFINE_EXEINFO_SYMBOLS makes
SD_LENGTH	dw	?	; segment length, low word (SEGDEF; summed in CHECK_SEGMENT_SIZE, SEGMENT_EXTENT)
SD_LENGTH_HI	db	?	; segment length bits 16-23: the B bit, or the high word of a 32-bit SEGDEF (SEGDEF)
SD_ACBP	db	?	; OMF ACBP byte: E0h align (0 = absolute), 1Ch combine, 2 big (SEGDEF); 0FFh = segment dropped (PROCESS_MODULE, LINK_COMBINED_SEGMENTS, BUILD_DEBUG_SEGMENTS skip it)
SEGDEF_ENTRY	ends

; SEGMENT_ENTRY: where a logical segment goes (SEGMENT_TABLE_SEG), 0Ah bytes, parallel to
; SEGDEF_ENTRY. Allocated cleared by ALLOCATE_SEGMENT, which sets +0, +2 and +4 to FFFFh.
SEGMENT_ENTRY	struc
SG_FRAME	dw	?	; FRAME_ENTRY the segment is placed in, set by ASSIGN_FRAMES (ADD_FRAME_BASE, GET_FRAME, PUBLIC_ADDRESS)
SG_LEADER	dw	?	; first segment of the combined (public/common) segment it belongs to, itself if it leads (CHECK_SEGMENT_SIZE; DECODE_FIXUP, SEGMENT_EXTENT, MAP_SEGMENTS)
SG_PUBLICS	dw	?	; overlay segment: head of its public symbol list, linked through SY_NEXT_IN_SEGMENT (DEF_PUBLIC, RESOLVE_COMMUNALS); FFFFh otherwise
SG_OFFSET	dw	?	; offset of the segment in its frame, low word (ASSIGN_FRAMES); after ADD_FRAME_BASES relative to the frame paragraph (RELOCATE_PUBLICS)
SG_OFFSET_HI	db	?	; offset bits 16-23 (ASSIGN_FRAMES, FIXUP_OVERFLOW, SEGMENT_EXTENT); ASSIGN_FRAMES once reads +6/+8 as two words
SG_MARK	db	?	; 1 = segment marked as used (MARK_BITMAP_SEGMENTS, RESOLVE_COMMUNALS); BUILD_DEBUG_SEGMENTS collects the marked ones
SEGMENT_ENTRY	ends
SG_GROUP_NAME	equ	SG_FRAME	; pass 1: name entry of the group (ADD_GROUP_SEGMENT, propagated by MAKE_STUB_SEGMENTS, looked up with GET_VALUE_OF_NAME in ASSIGN_FRAMES); FFFFh = no group
SG_ABS_FRAME	equ	SG_FRAME	; absolute segment (align 0): its frame number from the SEGDEF (SEGDEF, READ_EXTENDED_DICTIONARY; DECODE_FIXUP, MAP_SEGMENT_LINE)
SG_NEXT_COMBINED	equ	SG_LEADER	; before CHECK_SEGMENT_SIZE: next segment of the same name and class or the same group, list ends in FFFEh (LINK_COMBINED_SEGMENTS builds it, MAKE_STUB_SEGMENTS walks and clears it to FFFFh)
SG_STUB_SEGMENT	equ	SG_PUBLICS	; overlay segment after MAKE_STUB_SEGMENTS: its stub segment entry, whose own SG_PUBLICS heads the stub entries (ASSIGN_STUB_OFFSETS; TARGET_OFFSET, FIX_LOBYTE_SEGMENT, OVERLAY_STUB_HEADER)
SG_FIXUP_COUNT	equ	SG_OFFSET	; pass 1: number of relocations (segment fixups) counted in the segment (FIXUPP1, P1_FIXUPP_NE, RESOLVE_COMMUNALS); ASSIGN_FRAMES moves it to GE_RELOC_COUNT
SG_DEBUG_NUMBER	equ	SG_MARK	; after BUILD_DEBUG_SEGMENTS: the segment's place in the debug segment table modulo 255, from 1 (255 wraps to 1; FIND_DEBUG_SEGMENT searches the FF0h-byte chunks), 0 = none

; FRAME_ENTRY: one physical output segment: a group or a stand-alone combined segment, an overlay, or an
; NE segment (GROUP_TABLE_SEG), 14h bytes. Allocated cleared by ALLOC_GROUP_ENTRY, which also sets
; +4 and numbers +6; filled by ASSIGN_FRAMES, placed in memory by LAYOUT_FRAMES.
FRAME_ENTRY	struc
GE_ALIGN	db	?	; strictest alignment of its segments, ACBP AND E0h (ASSIGN_FRAMES; LAYOUT_FRAMES rounds up by it); 20h for kind FEh
GE_KIND	db	?	; SEGMENT_CLASS_KIND of the frame: 0 data, 1 code, 2 stub, 3 overlay, 4 overlay data, FDh ghost, FFh stack, FEh = extra frame of a segment that is not the first of its frame (ASSIGN_FRAMES)
GE_GROUP_NAME	dw	?	; name entry of the group, FFFFh for a frame without a group (ASSIGN_FRAMES; MAP_SEGMENT_LINE prints it)
GE_FIRST_SEGMENT	dw	?	; segment entry of the frame's first segment (ALLOC_GROUP_ENTRY si; DECODE_FIXUP, CHECK_FAR_CALL, WRITE_OVERLAY_STUBS)
GE_NUMBER	dw	?	; 1-based output segment number, the NE segment number (ALLOC_GROUP_ENTRY from NE_SEGMENT_COUNT; MODEND2, BUILD_ENTRY_TABLE)
GE_PARAGRAPH	dw	?	; paragraph of the frame base, low word (LAYOUT_FRAMES; START_DATA_RECORD, PUBLIC_ADDRESS)
GE_PARAGRAPH_HI	db	?	; paragraph bits 16-23, nonzero past 1 MB (LAYOUT_FRAMES; FIXUPP2 "relocation over 1 MB")
GE_FRAME_OFFSET	dw	?	; base address AND 0Fh, added to its segments by ADD_FRAME_BASES (LAYOUT_FRAMES); kind FEh: first the segment offset, split by SPLIT_FRAME_BASES (ASSIGN_FRAMES)
GE_SIZE	dw	?	; frame size, low word (ASSIGN_FRAMES); FFFFh for kind FEh (SPLIT_FRAME_BASES)
GE_SIZE_HI	dw	?	; frame size, high word (ASSIGN_FRAMES; WRITE_NE_SEGMENT_TABLE tests GE_SIZE OR GE_SIZE_HI)
GE_RELOC_COUNT	dw	?	; relocations in the frame, summed from SG_FIXUP_COUNT (ASSIGN_FRAMES; WRITE_RELOCATION, NE_COUNT_IMPORT_RELOCS count more; WRITE_NE_RELOC_COUNTS writes it)
GE_NE_FLAGS	db	?	; NE segment attributes: 1 movable, 2 shared, 4 preload, 8 read-only, 10h discardable (SET_ATTRIBUTES; BUILD_NE_SEGMENT_ENTRY turns them into flag word bits)
FRAME_ENTRY	ends

; GRPDEF_ENTRY: one GRPDEF of a module (MODULE_GROUPS_SEG), 4 bytes, indexed from MODULE_GROUP_BASE
; by group index. Allocated by GRPDEF and READ_EXTENDED_DICTIONARY.
GRPDEF_ENTRY	struc
GD_NAME	dw	?	; name entry of the group name from LNAMES (GRPDEF; DECODE_FIXUP reads the name's FRAME_ENTRY through it)
GD_FIRST_SEGMENT	dw	?	; segment entry of the first member that ADD_GROUP_SEGMENT put in the group, FFFFh if none (GRPDEF; DECODE_FIXUP)
GRPDEF_ENTRY	ends

; GROUP_END_ENTRY: a group name and where the group ends in the sorted segment list (GROUP_END_TABLE_SEG),
; 4 bytes. Added by NOTE_GROUP_END from NOTE_GROUP_ENDS; read by GET_VALUE_OF_NAME for ASSIGN_FRAMES.
GROUP_END_ENTRY	struc
GX_GROUP_NAME	dw	?	; group name entry, a segment's SG_GROUP_NAME (NOTE_GROUP_END, GET_VALUE_OF_NAME)
GX_LAST_SEGMENT	dw	?	; offset in the sort list (SORT_LIST_SEG) of the group's last segment, as NOTE_GROUP_ENDS walks from the end (ASSIGN_FRAMES compares it with CG_SORT_INDEX to end the group)
GROUP_END_ENTRY	ends

; PACK_SIZE_ENTRY: a code segment and its size for /P code packing (PACK_SIZE_TABLE_SEG), 6 bytes.
; Allocated by CHECK_SEGMENT_SIZE; searched by FITS_PACKED_FRAME.
PACK_SIZE_ENTRY	struc
PK_SEGMENT	dw	?	; segment entry of a combined segment's leader, any kind (CHECK_SEGMENT_SIZE makes one per leader; FITS_PACKED_FRAME compares si, only for code segments)
PK_SIZE	dw	?	; size of the combined segment, low word (CHECK_SEGMENT_SIZE; FITS_PACKED_FRAME adds it)
PK_SIZE_HI	dw	?	; size, high word; nonzero means it cannot be packed (CHECK_SEGMENT_SIZE; FITS_PACKED_FRAME)
PACK_SIZE_ENTRY	ends

; The sort list (SORT_LIST_SEG) has 2-byte entries: segment entry offsets during the layout, public symbol entries after BUILD_PUBLIC_LIST; no struc needed.

; ---------------------------------------------------------------------------------------------
; The Turbo Debugger (TDINFO) symbol table records.
; Layouts follow the code that fills and reads them; names follow the TDINFO 3.0 format
; (header, symbols, modules, source files, line numbers, scopes, segments, correlations, types,
; members, classes, overloads, coverage) where TLINK's use agrees with it.
; ---------------------------------------------------------------------------------------------

; SCOPE_STACK_ENTRY: one open scope (COMENT E5h .. E7h) in pass 2; a stack in the far buffer at
; SCOPE_STACK_PTR (16h * MAX_MODULE_SCOPES bytes, SUM_DEBUG_COUNTS), top in SCOPE_STACK_TOP.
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
SC_CLASS_COUNT	dw	?	; count of classes in the scope, FFFFh until WRITE_LOCAL_SYMBOLS fills it
SCOPE_STACK_ENTRY	ends

; DEBUG_SEGMENT_ENTRY: one TDINFO segment record (16 bytes) in the far table at DEBUG_SEGMENTS_PTR
; (end in DEBUG_SEGMENTS_END), built by BUILD_DEBUG_SEGMENTS, found by FIND_DEBUG_SEGMENT, written as is.
DEBUG_SEGMENT_ENTRY	struc
DSG_MODULE	dw	?	; debug module number (MD_DEBUG_NUMBER) of the segment's module; FIND_DEBUG_SEGMENT compares it (BUILD_DEBUG_SEGMENTS)
DSG_FRAME	dw	?	; frame paragraph of the segment from GET_FRAME (BUILD_DEBUG_SEGMENTS)
DSG_OFFSET	dw	?	; start offset of the segment in its frame, SEGMENT_TABLE +6 (BUILD_DEBUG_SEGMENTS)
DSG_LENGTH	dw	?	; length of the segment, SEGDEF_TABLE +6 (BUILD_DEBUG_SEGMENTS)
DSG_SCOPE_INDEX	dw	?	; number of the segment's first scope, set when DSG_SCOPE_COUNT is 0 (P2_COMENT_E5)
DSG_SCOPE_COUNT	dw	?	; count of scopes in the segment (P2_COMENT_E5)
DSG_CORREL_INDEX	dw	?	; number of the segment's first line correlation (FINISH_MODULE_DEBUG)
DSG_CORREL_COUNT	dw	?	; count of the segment's line correlations (FINISH_MODULE_DEBUG)
DEBUG_SEGMENT_ENTRY	ends

; DEBUG_SCOPE_ENTRY: pass 1 debug counts of debug information attached to an external (COMENT
; E5h/EEh/LINNUM with an index above 4000h), 17 bytes, segment DEBUG_SCOPE_TABLE_SEG;
; FIND_DEBUG_SCOPE finds or adds it. RESOLVE_COMMUNALS later adds the counts into the MODULE_ENTRY of
; the module that defines the external, field by field (+2 to +24h, +4 to +22h, +6 to +1Ch, ...).
DEBUG_SCOPE_ENTRY	struc
DSC_EXTERN_SLOT	dw	?	; key: address of the external's slot in the externals table, MODULE_EXTERN_BASE + 2*(index-4001h) (FIND_DEBUG_SCOPE)
DSC_SOURCE_COUNT	dw	?	; source files opened for its line numbers (LINNUM), cf. MD_SOURCE_FILES
DSC_LINE_COUNT	dw	?	; line numbers in its LINNUM records (LINNUM), cf. MD_LINE_COUNT
DSC_SYMBOL_COUNT	dw	?	; symbols counted in its scopes (COUNT_DEBUG_SYMBOLS), cf. MD_SYMBOL_COUNT
DSC_RANGE_COUNT	dw	?	; ranges of its symbols of class 8 (COUNT_DEBUG_SYMBOLS), cf. MD_RANGE_COUNT
DSC_RANGE_SYMBOLS	dw	?	; its symbols of class 8 (COUNT_DEBUG_SYMBOLS)
DSC_SCOPE_COUNT	dw	?	; E5h scope records naming it (E5_SCOPE_INDEX), cf. MD_SCOPE_COUNT
DSC_CORREL_COUNT	dw	?	; LINNUM records for it, one correlation each (LINNUM), cf. MD_CORRELATIONS
DSC_COVERAGE_SIZE	dw	?	; words of COMENT EEh coverage offsets (P1_COMENT_EE), cf. MD_COVERAGE_SIZE
DSC_COVERAGE_COUNT	dw	?	; count of COMENT EEh records (P1_COMENT_EE), cf. MD_COVERAGE_COUNT
DSC_DEBUG_KIND	db	?	; debug kind, set to 2 (line numbers) by LINNUM when 0, cf. MD_DEBUG_KIND
DEBUG_SCOPE_ENTRY	ends

; LOCAL_SYMBOL_ENTRY: a kept local symbol (class 0 or 1 in a COMENT E6h record), a copy of the
; 9-byte DEBUG_SYMBOL_REC at DEBUG_RECORD, in the far buffer at LOCAL_SYMBOLS_PTR (E6_KEEP_LOCAL); sorted
; by COMPARE_LOCAL_SYMBOLS and written by WRITE_LOCAL_SYMBOLS.
LOCAL_SYMBOL_ENTRY	struc
LS_NAME	dw	?	; name number (E6_NEXT_SYMBOL via DE_NAME)
LS_TYPE	dw	?	; type index, rebased (E6_NEXT_SYMBOL via DE_TYPE)
LS_OFFSET	dw	?	; offset, third sort key (COMPARE_LOCAL_SYMBOLS)
LS_SEGMENT	dw	?	; segment frame, second sort key (COMPARE_LOCAL_SYMBOLS)
LS_CLASS	db	?	; class byte, low two bits the first sort key (COMPARE_LOCAL_SYMBOLS)
LOCAL_SYMBOL_ENTRY	ends

; CORRELATION_ENTRY: a TDINFO line correlation (8 bytes) in the far buffer at CORRELATION_PTR
; (8 * MAX_MODULE_CORRELATIONS bytes), made per segment change by WRITE_LINE_NUMBERS;
; sorted through CORRELATION_INDEX_PTR (COMPARE_CORRELATIONS) and written by FINISH_MODULE_DEBUG.
CORRELATION_ENTRY	struc
CR_SEGMENT	dw	?	; debug segment number from FIND_DEBUG_SEGMENT, the sort key (WRITE_LINE_NUMBERS, COMPARE_CORRELATIONS)
CR_SOURCE	dw	?	; source file number, CURRENT_SOURCE_FILE (WRITE_LINE_NUMBERS)
CR_LINE_INDEX	dw	?	; number of its first line number, DEBUG_LINES_COUNT+1 (WRITE_LINE_NUMBERS)
CR_LINE_COUNT	dw	?	; count of its line numbers, added per LINNUM record (WRITE_LINE_NUMBERS)
CORRELATION_ENTRY	ends

; COVERAGE_REC: head of one COMENT EEh coverage record copied into the far buffer at
; COVERAGE_BUFFER_PTR by P2_COMENT_EE; CV_COUNT offset words follow. Sorted (COMPARE_COVERAGE_RECORDS) and
; written by FINISH_MODULE_DEBUG.
COVERAGE_REC	struc
CV_SEGMENT	dw	?	; segment entry (MODULE_SEGMENT_BASE + 10*(index-1)), the sort key (P2_COMENT_EE, COMPARE_COVERAGE_RECORDS)
CV_COUNT	dw	?	; count of the offset words that follow, each moved by the segment's start offset (P2_COMENT_EE)
COVERAGE_REC	ends

; ---- The scratch entry at DEBUG_RECORD: the debug record being built, one of several kinds -------

; DEBUG_SYMBOL_REC: TDINFO symbol (9 bytes) at DEBUG_RECORD, built by E6_NEXT_SYMBOL (COMENT E6h) and
; WRITE_DEBUG_SYMBOL (globals), written at DEBUG_SYMBOL_NEXT_POS or kept by E6_KEEP_LOCAL.
DEBUG_SYMBOL_REC	struc
DE_NAME	dw	?	; name number (E6_NEXT_SYMBOL, WRITE_DEBUG_SYMBOL)
DE_TYPE	dw	?	; type index, moved by MODULE_TYPE_BASE from 18h up (E6_NEXT_SYMBOL); symbol +10h (WRITE_DEBUG_SYMBOL)
DE_OFFSET	dw	?	; offset or low word of the value (E6_STORE_ADDRESS, E6_STORE_WORD, E6_DWORD, DEBUG_SYMBOL_VALUE)
DE_SEGMENT	dw	?	; frame or high word of the value, 0 for a word (E6_STORE_ADDRESS, E6_STORE_WORD, E6_DWORD)
DE_CLASS	db	?	; class byte: low 3 bits the value kind (E6_CLASS_HANDLERS), 1 or'ed in for an absolute segment address (E6_SEGMENT_ADDRESS, WRITE_DEBUG_SYMBOL)
DEBUG_SYMBOL_REC	ends

; DEBUG_DEFINITION_REC: where a symbol is defined, from the end of its E6h entry or from COMENT E0h; at DEBUG_DEFINITIONS_POS.
DEBUG_DEFINITION_REC	struc
DED_SYMBOL	dw	?	; number of the symbol
DED_FILE	dw	?	; source file; 0 none
DED_LINE	dw	?	; line
DEBUG_DEFINITION_REC	ends

; DEBUG_MEMBER_REC: TDINFO member entry (5 bytes) at DEBUG_RECORD, P2_E2_NEXT for COMENT E2h/E4h.
DEBUG_MEMBER_REC	struc
DEM_INFO	db	?	; info byte from the record, 40h/C0h for a list start/end (P2_E2_NEXT)
DEM_NAME	dw	?	; name number of the member, or the first word of a 40h/C0h entry (P2_E2_NEXT)
DEM_TYPE	dw	?	; type index (E2h) or word value (E4h) of the member (P2_E2_NEXT)
DEBUG_MEMBER_REC	ends

; DEBUG_TYPE_REC: TDINFO type entry at DEBUG_RECORD, 8 or 16 bytes (CX), built by P2_COMENT_E3 and the
; E3_TYPE_xx handlers (which run with DI at DET_DATA), written by E3_WRITE_ENTRY.
DEBUG_TYPE_REC	struc
DET_ID	db	?	; kind of type from the record (P2_COMENT_E3)
DET_NAME	dw	?	; name number (P2_COMENT_E3); E3_TYPE_2E keeps it in LAST_CLASS_NAME
DET_SIZE	dw	?	; size word from the record (P2_COMENT_E3; meaning from TDINFO, inferred)
DET_DATA	db	?	; first kind-specific byte: a copied byte (E3_TYPE_INDEXED, E3_TYPE_24), 0 (E3_TYPE_30)
DET_INDEX	dw	?	; type index (E3_TYPE_1A, E3_STORE_INDEX) or class index (E3_TYPE_2E)
DET_EXTRA_NAME	dw	?	; name number of kind 30h (E3_TYPE_30); other kinds' third word (inferred)
DET_UNUSED_A	db	6 dup (?)	; rest of a 16-byte entry, kind specific (E3_TYPE_2D, E3_TYPE_22; meaning unknown)
DEBUG_TYPE_REC	ends

; DEBUG_CLASS_REC: TDINFO C++ class entry (11 bytes) at DEBUG_RECORD, P2_COMENT_ED (class record),
; written at DEBUG_CLASSES_POS + 11 * class number.
DEBUG_CLASS_REC	struc
DEC_PARENT_INDEX	dw	?	; number of its first parent list word, DEBUG_PARENTS_COUNT+1 (P2_COMENT_ED)
DEC_PARENT_COUNT	dw	?	; count of parents from the record, added to DEBUG_PARENTS_COUNT (P2_COMENT_ED)
DEC_MEMBER_LIST	dw	?	; first member list index, MEMBER_LIST_INDEX (P2_COMENT_ED)
DEC_NAME	dw	?	; name of the class, LAST_CLASS_NAME from the kind 2Eh type (P2_COMENT_ED)
DEC_WORD_8	dw	?	; word copied from the record (P2_COMENT_ED; meaning unknown)
DEC_FLAGS	db	?	; byte copied from the record (P2_COMENT_ED; flags, inferred)
DEBUG_CLASS_REC	ends

; DEBUG_OVERLOAD_REC: TDINFO overload entry (8 bytes) at DEBUG_RECORD, P2_COMENT_ED (overload list),
; written at the position in front of DEBUG_SCOPE_CLASSES_POS (DEBUG_SCOPE_CLASSES_POS-4).
DEBUG_OVERLOAD_REC	struc
DEO_INDEX	dw	?	; source file number: index from the record plus MODULE_SOURCE_BASE (P2_COMENT_ED)
DEO_WORD_2	dw	?	; word copied from the record (P2_COMENT_ED; meaning unknown)
DEO_BYTE_4	dw	?	; byte from the record widened to a word (P2_COMENT_ED; meaning unknown)
DEO_NAME	dw	?	; name number (P2_COMENT_ED, LOOKUP_NAME_SKIP)
DEBUG_OVERLOAD_REC	ends

; DEBUG_SOURCE_REC: TDINFO source file entry (6 bytes) at DEBUG_RECORD, WRITE_SOURCE_ENTRY.
DEBUG_SOURCE_REC	struc
DSF_NAME	dw	?	; name number of the file (WRITE_SOURCE_ENTRY's AX)
DSF_TIME	dd	?	; two words from the record, the file's date and time (inferred)
DEBUG_SOURCE_REC	ends

; ---- DS records of the debug header and the current module ----------------------------------

; DEBUG_MODULE_REC: TDINFO module record (16 bytes) of the current module at DEBUG_MODULE_REC, set up by
; P2_NEW_MODULE, completed and written by FINISH_MODULE_DEBUG. (As variables:
; DEBUG_MOD_SYMBOL_INDEX, DEBUG_MOD_SYMBOL_COUNT, DEBUG_MOD_CORR_COUNT.)
DEBUG_MODULE_REC	struc
DM_NAME	dw	?	; name number of the module (P2_NEW_MODULE)
DM_FLAGS	dw	?	; MD_COMPILER_FLAGS (COMENT EAh bytes, language and model in TDINFO), bit 7 cleared (P2_NEW_MODULE)
DM_SYMBOL_INDEX	dw	?	; number of its first symbol (FINISH_MODULE_DEBUG)
DM_SYMBOL_COUNT	dw	?	; count of its symbols (FINISH_MODULE_DEBUG)
DM_SOURCE_INDEX	dw	?	; number of its first source file, DEBUG_SOURCE_FILES_COUNT+1, or 0 (P2_NEW_MODULE)
DM_SOURCE_COUNT	dw	?	; count of source files, MD_SOURCE_FILES (P2_NEW_MODULE)
DM_CORREL_INDEX	dw	?	; number of its first correlation, DEBUG_CORRELATIONS_COUNT+1, or 0 (P2_NEW_MODULE)
DM_CORREL_COUNT	dw	?	; count of correlations: MD_CORRELATIONS, then CORRELATION_COUNT (P2_NEW_MODULE, FINISH_MODULE_DEBUG)
DEBUG_MODULE_REC	ends

; DEBUG_MODEXT_REC: the module's 8-byte class extension record (DEBUG_MODEXT_RECORD),
; written by FINISH_MODULE_DEBUG when the header has class data.
DEBUG_MODEXT_REC	struc
DMX_OVERLOAD_INDEX	dw	?	; first overload number, DEBUG_OVERLOADS_COUNT+1 (P2_NEW_MODULE)
DMX_OVERLOAD_COUNT	dw	?	; count of overloads, MODULE_OVERLOAD_COUNT (FINISH_MODULE_DEBUG)
DMX_CLASS_INDEX	dw	?	; first class number, DEBUG_CLASSES_COUNT+1 (P2_NEW_MODULE)
DMX_CLASS_COUNT	dw	?	; count of classes, MODULE_CLASS_COUNT (FINISH_MODULE_DEBUG)
DEBUG_MODEXT_REC	ends

; DEBUG_HEADER_REC: the TDINFO header at DEBUG_HEADER_REC, 30h bytes plus a 20h-byte extension, cleared
; (28h words) at link start, filled by SUM_DEBUG_COUNTS and the header writer.
; Each field already has a DS equate where noted; SUM_DEBUG_COUNTS reaches them as [di+N].
; Pass 2 reuses the counts as running numbers (SUM_DEBUG_COUNTS clears them, types restart at 17h).
DEBUG_HEADER_REC	struc
DH_MAGIC	dw	?	; 52FBh
DH_VERSION	dw	?	; 300h, or 209h with /z2 (header writer)
DH_NAMES_SIZE	dd	?	; size of the names pool (DEBUG_NAMES_POOL_SIZE)
DH_NAMES_COUNT	dw	?	; number of names (DEBUG_NAMES_COUNT)
DH_TYPES_COUNT	dw	?	; number of types (DEBUG_TYPES_COUNT); +17h predefined (SUM_DEBUG_COUNTS)
DH_MEMBERS_COUNT	dw	?	; number of members (DEBUG_MEMBERS_COUNT)
DH_SYMBOLS_COUNT	dw	?	; number of symbols (DEBUG_SYMBOLS_COUNT); globals added (SUM_DEBUG_COUNTS)
DH_GLOBALS_COUNT	dw	?	; number of globals (DEBUG_GLOBALS_COUNT)
DH_MODULES_COUNT	dw	?	; number of modules (DEBUG_MODULES_COUNT)
DH_LOCALS_COUNT	dw	?	; number of locals, sum of MD_LOCAL_COUNT (the name is from TDINFO)
DH_SCOPES_COUNT	dw	?	; number of scopes (DEBUG_SCOPES_COUNT)
DH_LINES_COUNT	dw	?	; number of line numbers (DEBUG_LINES_COUNT)
DH_SOURCES_COUNT	dw	?	; number of source files (DEBUG_SOURCE_FILES_COUNT)
DH_SEGMENTS_COUNT	dw	?	; number of segments (DEBUG_SEGMENTS_COUNT)
DH_CORRELATIONS_COUNT	dw	?	; number of correlations (DEBUG_CORRELATIONS_COUNT)
DH_IMAGE_SIZE	dd	?	; size of the program image in the file, with the FBOV overlay data
DH_UNUSED_24	db	4 dup (?)	; (meaning unknown; TDINFO debugger hook, inferred) left zero
DH_CASE_SENSITIVE	db	?	; CASE_SENSITIVE
DH_UNUSED_29	db	5 dup (?)	; (meaning unknown) left zero
DH_EXTENSION_SIZE	dw	?	; size of the extension after 30h, 0 / 20h / 0Ch (DEBUG_EXTENSION_SIZE)
DH_CLASSES_COUNT	dw	?	; number of C++ classes (DEBUG_CLASSES_COUNT)
DH_PARENTS_COUNT	dw	?	; number of class parent words (DEBUG_PARENTS_COUNT)
DH_UNUSED_34	dw	?	; (meaning unknown) left zero
DH_OVERLOADS_COUNT	dw	?	; number of overloads (DEBUG_OVERLOADS_COUNT)
DH_SCOPE_CLASSES_COUNT	dw	?	; number of 4-byte scope class entries: DH_SCOPES_COUNT when HAS_SCOPE_CLASSES, else 0 (SUM_DEBUG_COUNTS)
DH_MODULE_CLASSES_COUNT	dw	?	; number of 8-byte DEBUG_MODEXT_RECs: DH_MODULES_COUNT when classes or overloads exist (DEBUG_MODEXT_COUNT, SUM_DEBUG_COUNTS)
DH_COVERAGE_SIZE	dw	?	; total COMENT EEh size of all modules (DEBUG_COVERAGE_SIZE)
DH_INFO_SIZE	dd	?	; size of the debug information after the header (DEBUG_INFO_SIZE)
DH_DEFINITIONS_COUNT	dw	?	; number of 6-byte places of definition (DEBUG_DEFINITIONS_COUNT)
DH_RANGES_COUNT	dw	?	; number of 9-byte ranges (DEBUG_RANGES_COUNT)
DH_HAS_FA_WORDS	dw	?	; bit 0: a module has a COMENT FAh word that is not 0 (FINISH_MODULE_DEBUG)
DH_UNUSED_48	db	8 dup (?)	; (meaning unknown) left zero
DEBUG_HEADER_REC	ends

; ---------------------------------------------------------------------------------------------
; .DEF file records, NE import/export tables, NE entry table, .DEF keyword table,
; code-packing size table.
; ---------------------------------------------------------------------------------------------

; DEF_EXPORT_REC: one export, from an EXPORTS line of the .DEF file (DEF_EXPORTS copies the
; parse buffer NEW_EXPORT_RECORD into it) or from an EXPDEF comment (NEW_EXPORT).
; table DEF_RECORD_POOL_SEG, 10 bytes, linked from EXPORT_LIST / EXPORT_LIST_TAIL.
DEF_EXPORT_REC	struc
EX_NEXT	dw	?	; next export record, 0 ends the list (DEF_EXPORTS @@10, NEW_EXPORT, CREATE_RESIDENT_TABLE)
EX_NAME	dw	?	; entry (exported) name: .DEF name-pool entry; global name entry once EX_FLAGS has 80h (RESOLVE_EXPORT_SYMBOLS)
EX_INTERNAL	dw	?	; internal name: .DEF name-pool entry; symbol entry once EX_FLAGS has 80h (RESOLVE_EXPORT_SYMBOLS, BUILD_ENTRY_TABLE)
EX_ORDINAL	dw	?	; ordinal after @, 0 = none yet, FFFFh = export dropped (RESOLVE_EXPORT_SYMBOLS @@9; ASSIGN_ENTRY_ORDINALS, ORDINAL_BELOW)
EX_FLAGS	db	?	; 1 RESIDENTNAME, 2 NODATA, 4 parameter words given, 8 ordinal given, 80h resolved to a symbol (DEF_EXPORTS, RESOLVE_EXPORT_SYMBOLS)
EX_PARAM_WORDS	db	?	; parameter word count from the EXPORTS line (DEF_EXPORTS via NEW_EXPORT_PARAM_WORDS; never read in the core)
DEF_EXPORT_REC	ends
EX_NAME_ENTRY	equ	EX_NAME	; after RESOLVE_EXPORT_SYMBOLS (flag 80h): global name entry of the exported name
EX_SYMBOL	equ	EX_INTERNAL	; after RESOLVE_EXPORT_SYMBOLS (flag 80h): symbol entry of the internal name

; DEF_IMPORT_REC: one import from an IMPORTS line of the .DEF file (DEF_IMPORTS copies the
; parse buffer NEW_IMPORT_RECORD into it). Table DEF_RECORD_POOL_SEG, 10 bytes, linked from
; IMPORT_LIST / IMPORT_LIST_TAIL; turned into IMPORT_RECs by PROCESS_DEF_IMPORTS.
DEF_IMPORT_REC	struc
IM_NEXT	dw	?	; next import record, 0 ends the list (DEF_IMPORTS @@8, PROCESS_DEF_IMPORTS)
IM_INTERNAL	dw	?	; internal name (.DEF name pool), defaults to the entry name (DEF_IMPORTS, FIND_DUPLICATE_IMPORT)
IM_MODULE	dw	?	; module name (.DEF name pool) (DEF_IMPORTS via DEF_IMPORT_MODULE; PROCESS_DEF_IMPORTS)
IM_ENTRY	dw	?	; entry name (.DEF name pool), 0 when imported by ordinal (DEF_IMPORTS, PROCESS_DEF_IMPORTS)
IM_ORDINAL	dw	?	; entry ordinal, 0 when imported by name (DEF_IMPORTS via DEF_IMPORT_ORDINAL; PROCESS_DEF_IMPORTS)
DEF_IMPORT_REC	ends

; DEF_SEGMENT_REC: one line of the SEGMENTS statement. Table DEF_RECORD_POOL_SEG,
; 12 bytes cleared by DEF_SEGMENTS, linked from DEF_SEGMENT_LIST / DEF_SEGMENT_LIST_TAIL;
; applied to the segments by SET_ATTRIBUTES.
DEF_SEGMENT_REC	struc
DSEG_NEXT	dw	?	; next SEGMENTS record, 0 ends the list (DEF_SEGMENT_LINK, SET_ATTRIBUTES)
DSEG_NAME	dw	?	; segment name (.DEF name pool) (DEF_SEGMENT_FIRST, SET_ATTRIBUTES)
DSEG_CLASS	dw	?	; class name after CLASS (.DEF name pool), 0 = CODE class assumed (DEF_SEGMENT_FIRST, SET_ATTRIBUTES)
DSEG_NUMBER	dw	?	; a number given after the class; stored but never read (DEF_SEGMENT_FIRST) (meaning unknown; inferred min. allocation)
DSEG_ATTR_MASK	dw	?	; OR of the keywords' KW_GROUP bits: which attribute groups the line set (DEF_SEGMENT_FIRST @@5, SET_ATTRIBUTES)
DSEG_ATTR_VALUE	dw	?	; attribute bits from the keywords' KW_VALUE, for ATTRIBUTES_TO_FLAGS (DEF_SEGMENT_FIRST @@5, SET_ATTRIBUTES)
DSEG_ENTRY	dw	?	; the program's segment entry of that name, FFFFh none (MATCH_DEF_SEGMENTS)
DEF_SEGMENT_REC	ends

; IMPORT_REC: one imported symbol (from an IMPDEF comment or a .DEF IMPORTS line), the copy of
; the DS buffer IMPORT_ENTRY_NAME..IMPORT_SYMBOL+2 made by NEW_IMPORT.
; table IMPORT_TABLE_SEG, 12 bytes; an imported symbol's SY_IMPORT holds its offset (NEW_IMPORT).
IMPORT_REC	struc
IMP_ENTRY_NAME	dw	?	; name entry of the entry in its module (used only when IMP_ORDINAL = 0) (NEW_IMPORT, COLLECT_MODULE_TABLE @@7)
IMP_MODULE	dw	?	; pass 1: name entry of the module (NEW_IMPORT; COLLECT_MODULE_TABLE @@4)
IMP_ORDINAL	dw	?	; ordinal of the entry, 0 when imported by name (bit 15 masked off by NE_ADD_RELOCATION; DEBUG_SYMBOL_IMPORTED)
IMP_REFERENCED	dw	?	; pass 1: 0 from NEW_IMPORT, FFFFh once a fixup/extern uses it (PROCESS_MODULE; COLLECT_MODULE_TABLE, SYMBOL_IS_USED)
IMP_SYMBOL_NAME	dw	?	; name entry of the internal name, whose symbol is marked imported (NEW_IMPORT via IMPORT_SYMBOL)
IMP_MODULE_IMPNAME	dw	?	; IMPORT_NAME_ENTRY of the module name (COLLECT_MODULE_TABLE; DEBUG_SYMBOL_IMPORTED reads its name)
IMPORT_REC	ends
IMP_MODREF_INDEX	equ	IMP_MODULE	; after COLLECT_MODULE_TABLE: 1-based index of the module in the NE module reference table (NE_ADD_RELOCATION)
IMP_NAME_OFFSET	equ	IMP_REFERENCED	; after COLLECT_MODULE_TABLE: offset of the entry name in the NE imported names table, for by-name imports (NE_ADD_RELOCATION)

; IMPORT_NAME_ENTRY: one name in the NE imported names table being laid out (a module name or
; an entry name, each once). Table (IMPORT_NAMES_SEG, end IMPORT_NAMES_END), 6 bytes,
; added by FIND_OR_ADD_NAME_COUNT for COLLECT_MODULE_TABLE.
IMPORT_NAME_ENTRY	struc
IN_NAME	dw	?	; global name entry of the name (FIND_OR_ADD_NAME_COUNT compares it; DEBUG_SYMBOL_IMPORTED)
IN_MODREF	dw	?	; for a module name: its 1-based module reference index; not set for entry names (COLLECT_MODULE_TABLE)
IN_NAME_OFFSET	dw	?	; offset of the name in the NE imported names table (running size + 1, past the leading 0 byte) (FIND_OR_ADD_NAME_COUNT)
IMPORT_NAME_ENTRY	ends

; ENTRY_BUNDLE_REC, FIXED_ENTRY_REC, MOVABLE_ENTRY_REC: the NE entry table exactly as written to
; the file (Microsoft NE format): bundles of a 2-byte header then entries of 3 bytes (fixed
; segment) or 6 bytes (movable). Table ENTRY_TABLE_SEG, built by BUILD_ENTRY_TABLE through
; NEW_BUNDLE, SKIP_ORDINALS_BUNDLE, ADD_FIXED_ENTRY, ADD_MOVABLE_ENTRY; searched by LOOK_UP_ENTRY_NUMBER.
ENTRY_BUNDLE_REC	struc
ET_COUNT	db	?	; number of entries in the bundle, 0 ends the table (NEW_BUNDLE, ADD_*_ENTRY inc, LOOK_UP_ENTRY_NUMBER)
ET_SEGMENT	db	?	; 0 = unused ordinals (SKIP_ORDINALS_BUNDLE), FFh = movable entries, else the fixed segment number (NEW_BUNDLE, LOOK_UP_ENTRY_NUMBER)
ENTRY_BUNDLE_REC	ends

FIXED_ENTRY_REC	struc
ET_FIXED_FLAGS	db	?	; 1 exported, 2 uses the shared data segment (ADD_FIXED_ENTRY from BET_ENTRY_FLAGS of BUILD_ENTRY_TABLE)
ET_FIXED_OFFSET	dw	?	; offset of the entry point in its segment (ADD_FIXED_ENTRY, LOOK_UP_ENTRY_NUMBER)
FIXED_ENTRY_REC	ends

MOVABLE_ENTRY_REC	struc
ET_MOVABLE_FLAGS	db	?	; 1 exported, 2 uses the shared data segment (ADD_MOVABLE_ENTRY)
ET_INT_3F	dw	?	; the bytes CDh 3Fh of INT 3Fh (ADD_MOVABLE_ENTRY copies INT_3F_BYTES)
ET_MOVABLE_SEGMENT	db	?	; NE segment number of the entry point (ADD_MOVABLE_ENTRY, LOOK_UP_ENTRY_NUMBER)
ET_MOVABLE_OFFSET	dw	?	; offset of the entry point in its segment (ADD_MOVABLE_ENTRY, LOOK_UP_ENTRY_NUMBER)
MOVABLE_ENTRY_REC	ends

; DEF_KEYWORD_REC: the attribute part of a .DEF keyword table entry. The table DEF_KEYWORDS in CS
; has 25h entries of 8 bytes: a word pointing to the counted keyword, then these 6 bytes;
; FIND_DEF_KEYWORD (via DEF_TOKEN) returns BX pointing here (entry + 2) and AL = 6 + index.
DEF_KEYWORD_REC	struc
KW_ALLOWED	dw	?	; where the keyword may appear: 1 CODE, 2 DATA, 4 SEGMENTS, 8 EXETYPE (tested as a byte: DEF_SEGMENT_ATTRIBUTES, DEF_EXETYPE)
KW_GROUP	dw	?	; attribute group bits the keyword sets; a group given twice is an incompatible attribute (DEF_SEGMENT_ATTRIBUTES, DEF_SEGMENT_FIRST)
KW_VALUE	dw	?	; attribute bits within the group, or for EXETYPE the NE target OS: 1 OS2, 2 WINDOWS, 3 DOS4 (DEF_EXETYPE)
DEF_KEYWORD_REC	ends

