; RECORDS.INC: the fields of TASM's records, by kind of record.
;
; The variables and tables are not here: they are labels of DATA.ASM, public there, and each code
; module declares the ones it uses as `extrn NAME:abs`. With `abs` the instructions are encoded as
; for a constant and the linker fills in the value, so the data can change by any size. A new use of
; a variable needs its name in that module's extrn lines (TASM says "Undefined symbol" until then).
;
; The records lie in heap blocks: ES or DS is the block's segment, unless a note says otherwise.
; They are equates, not STRUCs, because the kinds of one record use the same offsets for different
; things. Code that addresses a block whose kind is not known has the offset as a number.
;
; A symbol entry (2 paragraphs; NEW_SYMBOL builds it): the header every symbol kind shares.
SYM_NAME	equ	0	; Far pointer to the name: offset (NEW_SYMBOL: DX after the copy).
SYM_NAME_SEG	equ	2	; The name's segment.
SYM_NAME_HANDLE	equ	4	; The handle of the small block holding the name (ALLOC_HANDLE).
SYM_NAME_LENGTH	equ	6	; The name's length, a byte.
; SYM_KIND: Kind in the low 6 bits (below), 40h reserved word or redefinable (=), 80h public. Kinds:
; 0 undefined, 1 text macro, 2 macro, 3 structure, 4 structure member, 5 segment, 6 group, 7
; register, 8 = equate, 9 external, 0Ah record field, 0Bh a name beginning with a digit, 0Ch numeric
; EQU, 0Dh record, 0Eh alias, 0Fh a label kept per source place, 10h a segment named only in a GROUP
; so far, 20h..3Fh labels and variables (the low 4 bits their type code).
SYM_KIND	equ	7
; SYM_DEBUG_TYPE: The symbol's debug type index, in the low 13 bits (SET_SYMBOL_DEBUG_TYPE). Bit 15
; (+1 bit 7): one more character of the name is stored (SYMBOL_NAME_TEXT); bit 13 referenced by a
; fixup, bit 14 PUBLICDLL.
SYM_DEBUG_TYPE	equ	8
; SYM_SCOPE: The procedure whose local scope (@@ names) the symbol belongs to, 0 for a global name
; (NEW_SYMBOL: DX, compared by HASH_LOOKUP).
SYM_SCOPE	equ	0Ah
; SYM_TOKEN: The token the lexer gives for the name (TOKEN_SYMBOL_DONE reads it): the symbol itself,
; set when it is made (NEW_SYMBOL, LEX_LOOKUP); when case matters (OPTF_CASE_ALL), the symbol of the
; name's upper-case spelling if there is one.
SYM_TOKEN	equ	0Ch
; The rest of a symbol entry by its kind (SYM_KIND); the offsets of one kind overlay another's.
; SYM_DATA_BLOCK: The symbol data block (one paragraph, DATA_*) of a text macro, macro, structure,
; register, = equate, record or alias; SYMBOL_DATA follows its chain in later passes.
SYM_DATA_BLOCK	equ	0Eh
UNDEF_SEGMENT	equ	0Eh	; Kind 0, undefined: the segment a GLOBAL declared it in (MAKE_GLOBAL).
; UNDEF_FLAGS: How the undefined name was used (NOTE_UNDEFINED_REF: 1, 6, 0Ah); 40h declared GLOBAL,
; 80h a GLOBAL whose type was asked for (GLOBAL_TYPE).
UNDEF_FLAGS	equ	10h
UNDEF_KIND	equ	11h	; The kind a GLOBAL gave it (MAKE_GLOBAL; 20h from NEW_SYMBOL).
UNDEF_TYPE	equ	1Ch	; The type a GLOBAL gave it (MAKE_GLOBAL).
; LABEL_SEGMENT: Kinds 20h..3Fh, labels and variables (low 4 bits the type code, 10h an external or
; communal one): the segment it is in (SET_SYMBOL_LOCATION: CX; an external: itself).
LABEL_SEGMENT	equ	0Eh
LABEL_OFFSET	equ	10h	; Its offset, low word (an external: its EXTDEF item, SYMBOL_OBJ_ITEM).
LABEL_OFFSET_HIGH	equ	12h	; Its offset, high word.
; LABEL_SIZE: A data label (types below 7, 0Ah): its size, low word (SET_SYMBOL_SIZE_LENGTH: AX,
; SYMBOL_SIZE); a code label (types 7 to 9): LABEL_CS_SEGMENT.
LABEL_SIZE	equ	14h
LABEL_SIZE_HIGH	equ	16h	; Its size, high word; a code label: LABEL_CS_FRAME.
; LABEL_LENGTH: Its element count, low word (LENGTH: SYMBOL_LENGTH; SET_SYMBOL_SIZE_LENGTH: CX; a
; COMM: its count), 1 by default.
LABEL_LENGTH	equ	18h
LABEL_LENGTH_HIGH	equ	1Ah	; Its element count, high word.
LABEL_TYPE	equ	1Ch	; Its type: the structure or type symbol of a variable (CHECK_LABEL_NAME, DEFINE_HERE: AX).
; LABEL_CS_SEGMENT: A code label (types 7 to 9): the segment CS was assumed to at its definition
; (CS_ASSUMED_SEGMENT: AX; LABEL_LOCATION: CX).
LABEL_CS_SEGMENT	equ	14h
LABEL_CS_FRAME	equ	16h	; A code label: the frame of that assumption (CS_ASSUMED_SEGMENT: BX; LABEL_LOCATION: BP).
; SEG_ITEM: Kind 5, segment (and 10h, a segment so far only named in a GROUP): its SEGDEF object
; item (NEW_OBJ_SEGMENT, SYMBOL_OBJ_ITEM).
SEG_ITEM	equ	0Eh
SEG_GROUP	equ	10h	; The group it belongs to, 0 for none (ADD_TO_GROUP, SEGMENT_FRAME).
SEG_LOCATION	equ	12h	; Its location counter, low word, kept while another segment is open (SEGMENT_SAVE_LOCATION).
SEG_LOCATION_HIGH	equ	14h	; Its location counter, high word.
; SEG_FRAME: The frame of a SEGMENT AT, or the segment it lies in when SEGF_VIRTUAL is set
; (OUTERMOST_SEGMENT) (inferred).
SEG_FRAME	equ	16h
; SEG_ATTR: Attributes as in SEGDEF: alignment (E0h: 0 absolute, 20h byte, 40h word, 60h para, 80h
; page, A0h dword), combine (1Ch), bit 1 placed by SEG_FRAME, bit 0 USE32.
SEG_ATTR	equ	18h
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
FIELD_WIDTH	equ	0Eh	; Kind 0Ah, record field: its width in bits (DEFINE_FIELD_SYMBOL: DH).
; FIELD_START: The bits of the record above it: its shift is the record width less this and
; FIELD_WIDTH (RECORD_FIELD_SHIFT; DEFINE_FIELD_SYMBOL: DL).
FIELD_START	equ	0Fh
FIELD_RECORD	equ	10h	; Its record's data block (REC_*; DEFINE_FIELD_SYMBOL: AX), not the record symbol.
; EQU_VALUE: Kind 0Ch, numeric EQU: its value, kept as a VALUE_* record in the symbol itself
; (STORE_EQUATE_VALUE, LOAD_EQUATE_VALUE: DI = 0Eh).
EQU_VALUE	equ	0Eh
; STRUC_NEAR32_PTR_TYPE: A structure's object data list (its STRUCD_ITEM: a kind OBJK_DATA_LIST item
; from NEW_DATA_ENTRY with AX 0, which STRUC_DATA_ITEM returns; not the KIND_STRUCTURE symbol): the
; debug type index of a near 32-bit pointer to it (NEW_OBJ_NEAR32_PTR_TYPE), made once.
STRUC_NEAR32_PTR_TYPE	equ	0Ah
STRUC_SIZE	equ	10h	; Its size in bytes, low word (STRUCTURE_SIZE).
STRUC_SIZE_HIGH	equ	12h	; Its size, high word.
STRUC_TYPE	equ	14h	; Its debug type index (NEW_OBJ_STRUC_TYPE).
STRUC_NEAR_PTR_TYPE	equ	1Ah	; The debug type index of a near pointer to it (NEW_OBJ_NEAR_PTR_TYPE), made once.
STRUC_FAR_PTR_TYPE	equ	1Ch	; The debug type index of a far pointer to it (NEW_OBJ_FAR_PTR_TYPE).
STRUC_FAR32_PTR_TYPE	equ	1Ah	; The debug type index of a far 48-bit pointer to it (NEW_OBJ_FAR32_PTR_TYPE).
; MLABEL_FIRST: Kind 0Fh, a label kept per source place (a ":" label in some language modes;
; DEFINE_PLACE_LABEL, LABEL_DEFINED_HERE): its first instance block (INST_*) (inferred).
MLABEL_FIRST	equ	0Eh
MLABEL_CURRENT	equ	10h	; The instance block of the current place (inferred).
; An instance block of a KIND_PLACE_LABEL symbol.
; INST_SOURCE: An instance of a KIND_PLACE_LABEL symbol (2 paragraphs, SYMBOL_POOL_ALLOC): the
; source record of the line that defined it (SCOPE_START_SOURCE) (inferred).
INST_SOURCE	equ	0
INST_LINE	equ	2	; That line (SCOPE_START_LINE).
INST_NEXT	equ	4	; The next instance, later in the source.
INST_SEGMENT	equ	0Eh	; Its segment (CURRENT_SEGMENT), as LABEL_SEGMENT.
INST_OFFSET	equ	10h	; Its offset, low word, as LABEL_OFFSET.
INST_OFFSET_HIGH	equ	12h	; Its offset, high word.
INST_CS_SEGMENT	equ	14h	; The CS assumption at its definition (CS_ASSUMED_SEGMENT: AX), as LABEL_CS_SEGMENT.
INST_CS_FRAME	equ	16h	; That assumption's frame (BX).
; A symbol data block (SYM_DATA_BLOCK): the header, then the part of the symbol's kind.
; DATA_SOURCE: A symbol data block (one paragraph, ALLOC_SYMBOL_DATA; also a REPT or IRP block): the
; source record of the line whose definition it holds (VALUE_BLOCK_INIT: LINE_SOURCE).
DATA_SOURCE	equ	0
DATA_LINE	equ	2	; That line (SOURCE_LINE_NUMBER).
; DATA_NEXT: The block of the next definition in the source, for a symbol defined again (an =
; equate, ASSUME) (VALUE_BLOCK_LINK).
DATA_NEXT	equ	4
DATA_FLAGS	equ	6	; Bit 0: defined (IS_MACRO_WITH_BODY).
; DATA_VALUE_REC: A register (its ASSUME) or = equate: the value, a VALUE_* record
; (DEFINE_SEGREG_ASSUME, DEFINE_EQUALS_VALUE: DI = 8).
DATA_VALUE_REC	equ	8
; TEXT_TOKENS: A text macro's data: the handle of its text as tokens (STORE_TEXT_MACRO;
; DEFINE_TEXT_SYMBOL: one symbol token).
TEXT_TOKENS	equ	8
TEXT_TOKENS_SIZE	equ	0Ah	; The size of those tokens in bytes, 0 when not tokenized (NAME_SYMBOL).
TEXT_HANDLE	equ	0Ch	; The handle of its text (TEXT_MACRO_VALUE: AX).
TEXT_LENGTH	equ	0Eh	; The text's length (TEXT_MACRO_VALUE: CX).
MAC_BODY	equ	8	; A macro's (or REPT or IRP block's) data: its first body block (MBODY_*; MACRO_STORE_LINE).
MAC_PARAMS	equ	0Ah	; Its list of dummy arguments and LOCAL names (MPARAM_*; ADD_MACRO_NAME).
; STRUCD_ITEM: A structure's data: the object data entry of its default value (made by
; NEW_DATA_ENTRY; read by STRUC_DATA_ITEM).
STRUCD_ITEM	equ	8
STRUCD_MEMBERS	equ	0Ah	; Its list of members (SMNODE_*; ADD_STRUC_MEMBER).
REC_WIDTH	equ	8	; A record's data: its width in bits (SET_RECORD_WIDTH, SYMBOL_WIDTH).
REC_FIELDS	equ	0Ah	; Its list of fields (RFNODE_*; ADD_RECORD_FIELD).
REC_TYPE	equ	0Ch	; Its type code by the width: 21h byte, 22h word, 23h doubleword (SET_RECORD_WIDTH).
REC_DEBUG_TYPE	equ	0Eh	; Its debug type index (SET_RECORD_WIDTH: NEW_TYPE_INDEXES).
ALIAS_SYMBOL	equ	8	; An alias's (EQU of a symbol's name) data: the symbol it stands for (DEFINE_EQU, ALIAS_TARGET).
; Lists hung off symbol data blocks (one paragraph each, ALLOC_SYMBOL_DATA).
MPARAM_NEXT	equ	0	; A macro's dummy argument or LOCAL name (one paragraph, ADD_MACRO_NAME): the next one.
MPARAM_SYMBOL	equ	2	; Its name symbol.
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
SMNODE_KIND	equ	0Ch	; Its type code with 20h.
; A source record (INIT_SOURCE_RECORD; 28h bytes).
; SRC_NAME: A source record (INIT_SOURCE_RECORD; a file, a macro expansion or queued text): its name
; (DI) (inferred: a handle).
SRC_NAME	equ	0
; SRC_NAME_LENGTH: The length of its name with the 0 that ends it, a byte (INIT_SOURCE_RECORD: DL;
; SOURCE_CONTEXT_NAME: CX).
SRC_NAME_LENGTH	equ	2
SRC_KIND	equ	3	; Its kind (BL); bit 7: text in memory (a macro expansion or queued lines), clear for a file.
SRC_PARENT_LINE	equ	4	; The line of the including source when it began (its SRC_LINE).
; SRC_PARENT_PLACE: The place in the including source to go back to: the buffer offset and file
; position, or the text block (PARENT_SOURCE_PLACE).
SRC_PARENT_PLACE	equ	6
SRC_NEXT	equ	6	; The next source record in the list of all of them (SOURCE_LIST_HEAD).
; SRC_PARENT: The source it is included in or expanded from, 0 for the main file
; (READ_SOURCE_SEGMENT when made).
SRC_PARENT	equ	8
SRC_LINE	equ	0Ah	; The number of the line read last (SOURCE_SEEK_LINE: AX).
SRC_BLOCKS	equ	0Ch	; Its chain of text blocks, 0 when none is buffered (FREE_SOURCE_BLOCKS).
SRC_BUFFER_POS	equ	0Eh	; The read offset in its buffer (READ_LINE).
SRC_BUFFER	equ	10h	; The segment of its buffer, or of its text in memory (READ_LINE).
SRC_FILE_INDEX	equ	22h	; The file number (SET_SOURCE_INDEX).
SRC_START_LINE	equ	12h	; The parent's line where it began, plus 1 (INIT_SOURCE_RECORD).
SRC_FILE_POS	equ	14h	; The file position of the buffer, a doubleword (SOURCE_NEXT_BLOCK).
SRC_BUFFERED_NEXT	equ	18h	; The link in the list of sources holding a buffer (UNLINK_SOURCE_BLOCK).
SRC_BUFFERED_PREV	equ	1Ah	; The other link of that list.
; SRC_OPEN_NEXT: The link in the list of sources whose file is open, most recent first
; (OPEN_SOURCE_FILE, UNLINK_OPEN_FILE).
SRC_OPEN_NEXT	equ	1Ch
SRC_OPEN_PREV	equ	1Eh	; The other link of that list.
SRC_HANDLE	equ	20h	; The DOS file handle (OPEN_SOURCE_FILE: BX).
; An object item or stream entry: the header both share.
; OBJ_PREV: An object item (NEW_OBJ_ITEM: 2 paragraphs from OBJ_ALLOC, in the list at OBJ_ITEM_HEAD)
; or an entry of a segment's data stream: the previous one in its list.
OBJ_PREV	equ	0
OBJ_NEXT	equ	2	; The next one.
; OBJ_KIND: Its kind: an item's, or a stream entry's (OBJK_*, CONST.INC).
OBJ_KIND	equ	4
; An object item (NEW_OBJ_ITEM), then the part of its kind (OBJ_KIND).
OBJ_NAME_LENGTH	equ	5	; An item: the length of its name (NEW_OBJ_ITEM: CL).
OBJ_NAME	equ	6	; The handle of its name (NEW_OBJ_ITEM: AX).
; OBJ_INDEX: The index its record got in the object file (SEGDEF, GRPDEF, EXTDEF: OBJ_WRITE_SEGMENT,
; OBJ_WRITE_GROUP).
OBJ_INDEX	equ	8
OSEG_GROUP_NEXT	equ	0Ah	; A segment item (kind OBJK_SEGMENT, NEW_OBJ_SEGMENT): the next segment item of its group (GROUP_ADD_SEGMENT).
OSEG_FIRST	equ	0Ch	; The first entry of its data stream (SEGMENT_NEW_ENTRY).
OSEG_LAST	equ	0Eh	; The last entry of its data stream.
OSEG_SIZE	equ	10h	; Its size, low word (for SEGDEF: OBJ_WRITE_SEGMENT).
OSEG_SIZE_HIGH	equ	12h	; Its size, high word.
; OSEG_FRAME: Its frame: an AT paragraph, or the item of the segment it lies in (NEW_OBJ_SEGMENT:
; BX; OBJ_WRITE_VIRTUAL_SEGMENT).
OSEG_FRAME	equ	14h
OSEG_CLASS	equ	16h	; The handle of its class name (NEW_OBJ_SEGMENT: SI).
OSEG_CLASS_LENGTH	equ	18h	; The length of its class name (CH).
OSEG_ATTR	equ	19h	; Its attributes, as SEG_ATTR (NEW_OBJ_SEGMENT: DL).
OSEG_SEARCH	equ	1Ah	; The entry FIXUP_IN_PLACE's search goes on from (FIXUP_LINK_NEXT).
OSEG_PENDING	equ	1Ch	; Entries not yet in the stream (RESERVE_ENTRY; SEGMENT_FLUSH_PENDING).
OSEG_FIXUPS	equ	1Eh	; The fixup block not yet in the stream (NEW_FIXUP_ENTRY; SEGMENT_FLUSH_FIXUPS).
; OGRP_SEGMENTS: A group item (kind OBJK_GROUP): its first segment item, the rest linked through
; OSEG_GROUP_NEXT (GROUP_ADD_SEGMENT, OBJ_WRITE_GROUP).
OGRP_SEGMENTS	equ	0Ah
OEXT_TYPE	equ	0Ah	; An external item (kind OBJK_EXTERN): its debug type index (NEW_OBJ_EXTERN: BP).
OCOMM_TYPE	equ	0Ah	; A communal item (kind OBJK_COMM): its debug type index (NEW_OBJ_COMM: BP).
OCOMM_COUNT	equ	0Ch	; Its element count, low word (BX).
OCOMM_COUNT_HIGH	equ	0Eh	; Its size in bytes, high word (DX).
OCOMM_SIZE	equ	10h	; Its element size, low word (SI).
OCOMM_SIZE_HIGH	equ	12h	; Its element size, high word (DI).
OCOMM_FAR	equ	14h	; Nonzero for a FAR communal (CH; OBJ_WRITE_COMM).
; OPUB_SEGMENT: A public item (kinds OBJK_PUBLIC, OBJK_PUBLICDLL, OBJK_PUBLIC_REF;
; NEW_OBJ_PUBLIC_FIELDS): its segment item (BX), 0 for an absolute address.
OPUB_SEGMENT	equ	0Ah
OPUB_OFFSET	equ	0Ch	; Its offset, low word (SI).
OPUB_OFFSET_HIGH	equ	0Eh	; Its offset, high word (DI).
OPUB_GROUP	equ	10h	; Its group item (DX), the segment item itself when it has no group.
OPUB_TYPE	equ	12h	; Its debug type index (BP: SYM_DEBUG_TYPE).
ODEP_TIME	equ	0Ah	; A dependency item (kind OBJK_DEPENDENCY): the file's time (NEW_OBJ_DEPENDENCY: BX).
ODEP_DATE	equ	0Ch	; The file's date (DX).
; An entry of a segment's data stream (OBJ_ALLOC; linked from OSEG_FIRST).
SENT_PARAS	equ	5	; A stream entry (OBJ_ALLOC): its size in paragraphs (OBJ_SHRINK).
SENT_USED	equ	6	; The bytes of it in use (OBJ_SHRINK).
; An error record.
; ERR_NEXT: An error record (one paragraph, ERROR_REPORT_FAR; the list at ERROR_LIST_HEAD, in source
; order): the next one.
ERR_NEXT	equ	0
ERR_PREV	equ	2	; The previous one.
ERR_CODE	equ	4	; The error: its number in the low byte, 4000h and 8000h its kind (ERROR_REPORT_FAR: CX).
ERR_SOURCE	equ	6	; The source record of its line (LINE_SOURCE).
ERR_LINE	equ	8	; Its line (SOURCE_LINE_NUMBER).
ERR_ARG	equ	0Ah	; Its first operand, a symbol or number for the message (DI).
ERR_ARG2	equ	0Ch	; Its second operand (DX).
; The heap, the command line, the listing and the cross-reference file.
; A free block of TASM's heap (any number of paragraphs; HEAP_INIT makes the first, FREE_BLOCK links
; them in address order from FREE_LIST).
; FBLK_NEXT: The next free block's segment, 0 at the end (FREE_BLOCK, DOS_ALLOC_SEGMENT, ALLOC_BLOCK:
; ES/DS = the block).
FBLK_NEXT	equ	0
FBLK_PARAS	equ	2	; Its size in paragraphs (HEAP_INIT: CX; FREE_BLOCK: DX).
; A handle table (up to 1000h paragraphs from DOS_ALLOC_SEGMENT, made by ALLOC_HANDLE_SPACE; chained from
; FIRST_HANDLE_TABLE to LAST_HANDLE_TABLE): this 8-byte header, then the small blocks, a doubleword
; per handle.
; HTAB_BASE: The handle number of its first doubleword: the previous table's HTAB_BASE plus its
; HTAB_USED (ALLOC_HANDLE_SPACE; ADDRESS_HANDLE adds it).
HTAB_BASE	equ	0
HTAB_NEXT	equ	2	; The next table's segment, 0 for the last (ALLOC_HANDLE_SPACE; HANDLE_ADDRESS follows it).
; HTAB_USED: The doublewords in use, the header's 2 included: the next new handle less HTAB_BASE
; (ALLOC_HANDLE).
HTAB_USED	equ	4
HTAB_PARAS	equ	6	; Its size in paragraphs (ALLOC_HANDLE_SPACE: DX; TRIM_HANDLE_TABLE cuts it).
; A free small block in a handle table (on HANDLE_FREE_LIST, in handle order; FREE_HANDLE writes it,
; at ES:DI from its handle).
HFREE_NEXT	equ	0	; The handle of the next free small block, 0 at the end (FREE_HANDLE, ALLOC_HANDLE).
HFREE_SIZE	equ	2	; Its size in units of 8 bytes (FREE_HANDLE: DX; ALLOC_HANDLE takes from its end).
; The program segment prefix (ES at the entry, start; COMMAND_TAIL_SEGMENT).
PSP_MEM_TOP	equ	2	; The segment past the program's memory (start: FREE_MEMORY_PARAS).
PSP_ENV	equ	2Ch	; The environment's segment (start, DOS 3 and later).
PSP_TAIL_LENGTH	equ	80h	; The command tail's length, a byte; the tail follows at 81h (start).
; An option set of the command line (in the block at FIRST_OPTION_SET, from FREE_MEMORY_SEGMENT):
; this 16-byte header (START_FILE_SET writes the defaults), the option texts, then the file entries
; (four zero-ended names each) ended by a byte FFh (END_OPTION_SET). The header's first word is 1.
; OPTSET_FLAGS: The OPTION_FLAGS for its files, 40h by default (SET_OPTION_FLAGS,
; MERGE_OPTION_FLAGS; ASSEMBLE_FILE_SETS).
OPTSET_FLAGS	equ	2
OPTSET_PASSES	equ	4	; The passes, 1 by default (/m#: OPT_M; ASSEMBLE_FILE_SETS: PASSES_LEFT, MAX_PASSES).
; OPTSET_SIGLEN: The significant length of names, 0FFh by default (/mv#: OPT_M; ASSEMBLE_FILE_SETS:
; SIGNIFICANT_LENGTH).
OPTSET_SIGLEN	equ	6
OPTSET_HEAP	equ	8	; /ks# times 40h, 0 by default (OPT_K); passed in DX to FAR_HEAP_INIT, which does not use it.
; OPTSET_HASH: The hash table capacity, 1FFFh by default (/kh#: OPT_K; ASSEMBLE_FILE_SETS passes it
; in BX to FAR_ASSEMBLE_INIT).
OPTSET_HASH	equ	0Ah
; OPTSET_TEXT_END: The end of the texts ADD_OPTION_TEXT added (kind byte and zero-ended text each);
; /i paths from TASM.CFG follow them (ADD_OPTION_STRING).
OPTSET_TEXT_END	equ	0Ch
; OPTSET_FILES: The start of its file entries, the end of all its option texts (ADD_OPTION_TEXT,
; ADD_OPTION_STRING; ASSEMBLE_FILE_SETS).
OPTSET_FILES	equ	0Eh
OPTSET_TEXT	equ	10h	; Its option texts begin here, after the header (START_FILE_SET, ASSEMBLE_FILE_SETS).
; An entry of the @file reader's stack (6 bytes at RESPONSE_STACK_TOP, 16 levels; OPEN_RESPONSE_FILE
; pushes, END_RESPONSE_FILE pops): the word at +0 is the interrupted reader's handle
; (RESPONSE_HANDLE, 0 for the command line).
RSTK_POS	equ	2	; Its file position to go back to, low word; for the command line, ARG_POINTER's offset.
RSTK_POS_HIGH	equ	4	; The position's high word; for the command line, ARG_POINTER's segment.
; An option table in CS (FIND_OPTION: CS:SI): a header (the word at +0 the handler of a letter not
; in it) and 3-byte entries.
OPTTAB_COUNT	equ	2	; The number of entries, a byte (FIND_OPTION: CL).
OPTENT_HANDLER	equ	1	; An entry: the handler's offset, after the option letter byte (FIND_OPTION).
; A listing text buffer block (a field's buffer size plus 6, in paragraphs; NEW_TEXT_BUFFER, chained
; from a field descriptor's LFLD_*): this header, then the text.
; TBUF_NEXT: The next block of the field's chain, 0 at the end (NEW_TEXT_BUFFER,
; TEXT_BUFFER_NEXT_BLOCK, BUFFER_NEXT_BLOCK).
TBUF_NEXT	equ	0
; TBUF_LENGTH: The length of its text not yet listed (BUFFER_SET_LENGTH, BUFFER_ADVANCE; PUT_FIELD
; takes from it).
TBUF_LENGTH	equ	2
; TBUF_START: The offset of that text in the block, 6 when empty (BUFFER_CLEAR; BUFFER_POINTER
; writes there; PUT_FIELD moves it on).
TBUF_START	equ	4
; A listing field descriptor (10 bytes in DGROUP, e.g. DEPTH_FIELD, LIST_TEXT_FIELD, XREF_FIELD;
; BX), set from a layout entry (SET_BUFFER_WIDTHS); the word at +0 is its first text buffer block
; (TBUF_*).
LFLD_CURRENT	equ	2	; The text buffer block being written or listed (BUFFER_POINTER, PUT_FIELD, BUFFER_NEXT_BLOCK).
LFLD_GAP	equ	4	; The blanks after the field (SET_BUFFER_WIDTHS: LAY_GAP; PUT_FIELD_PADDED).
LFLD_WIDTH	equ	6	; The field's width in columns (SET_BUFFER_WIDTHS: LAY_WIDTH; SET_FIELD_WIDTH; LIST_TABLE_FIELDS).
LFLD_SIZE	equ	8	; The size in bytes of a text buffer block's text (SET_BUFFER_WIDTHS: LAY_SIZE; NEW_TEXT_BUFFER).
; A listing layout entry (6 bytes in DATA.ASM's LAYOUT_PAGE_HEADINGS, LAYOUT_SOURCE_LINE, ...;
; SET_BUFFER_WIDTHS: SI): the word at +0 is the field descriptor's address, 0FFFFh at the end.
LAY_SIZE	equ	2	; The field's buffer size, to LFLD_SIZE.
LAY_WIDTH	equ	4	; Its width, a byte, to LFLD_WIDTH.
LAY_GAP	equ	5	; Its gap, a byte, to LFLD_GAP.
; A symbol-table column layout entry (6 bytes in DATA.ASM's LAYOUT_SYMTAB_XREF and
; LAYOUT_SYMTAB_PLAIN;
; LIST_TABLE_FIELDS: SI): the word at +0 is the field descriptor's address.
; SCOL_SHARE: The column's width is the page width times 100 over this; 0FFFFh marks the last
; column, which gets what the others leave.
SCOL_SHARE	equ	2
SCOL_MAX	equ	4	; The most columns it gets, a byte; in the last entry, the columns of the gaps.
SCOL_MIN	equ	5	; The fewest columns it gets, a byte.
; A symbol-table section entry (6 bytes in DATA.ASM's SYMTAB_SECTIONS; LIST_SYMBOLS: BX =
; SYMTAB_SECTION_PTR): the byte at +0 is the symbol kind.
SSEC_HEADING	equ	2	; The routine writing the section's heading.
SSEC_LINE	equ	4	; The routine writing a symbol's line.
; A cross-reference entry (one paragraph from the pool at XREF_POOL_NEXT; NEW_XREF_ENTRY, ES = it).
; The first entry of a symbol is its node in the name-ordered tree at XREF_TREE_ROOT; the others are
; chained from it.
; XENT_AFTER: A node: the subtree of names after its own (XREF_ADD, XREF_NOTE_NAME; LIST_SYMBOLS
; takes the nodes out in order).
XENT_AFTER	equ	0
; XENT_SORTED: Once taken out of the tree: the next entry of the sorted list at SORTED_SYMBOLS
; (LIST_SYMBOLS, XREF_WRITE_ENTRIES).
XENT_SORTED	equ	0
XENT_BEFORE	equ	2	; A node: the subtree of names before its own (XREF_ADD).
XENT_NEXT	equ	4	; The next entry of the same symbol, 0 at the end (XREF_ADD appends; SYMTAB_XREF_FIELD).
; XENT_FLAGS: 1 a definition, 2 %NOCREF (later uses not kept), 4 a name-only entry (XREF_NOTE_NAME);
; a node takes flag 2 from a later entry of its symbol (XREF_ADD).
XENT_FLAGS	equ	6
XENT_SYMBOL	equ	8	; The symbol (NEW_XREF_ENTRY: BX).
XENT_SOURCE	equ	0Ah	; The source record of the line (LINE_SOURCE).
XENT_LINE	equ	0Ch	; The source line (SOURCE_LINE_NUMBER).
XENT_LIST_LINE	equ	0Eh	; The listing line (LIST_LINE_NUMBER; SYMTAB_XREF_FIELD lists it plus 1).
; A record of the cross-reference file, built in the listing output buffer (XREF_BEGIN_RECORD;
; ES:[XREF_RECORD_START]): its type byte, then this.
XREC_LENGTH	equ	1	; The length of the record's data, a word (XREF_END_RECORD).
; Include paths, source text blocks and DOS country information.
; An include path entry (one paragraph, ADD_INCLUDE_PATH; the list at INCLUDE_PATH_HEAD,
; INCLUDE_PATH_TAIL).
INCP_PREV	equ	0	; The previous entry (ADD_INCLUDE_PATH: the old INCLUDE_PATH_TAIL).
INCP_NEXT	equ	2	; The next entry, 0 for the last (ADD_INCLUDE_PATH; FIND_INCLUDE walks it).
INCP_NAME	equ	4	; The handle of the directory's text (ADD_INCLUDE_PATH: ALLOC_HANDLE; FIND_INCLUDE: HANDLE_ADDRESS).
INCP_LENGTH	equ	6	; The length of that text with its 0 (ADD_INCLUDE_PATH: CX).
; A source text block (TEXT_QUEUE_BLOCK: ALLOC_BLOCK, a 6-byte header, then text): a file buffer
; (SOURCE_REOPEN) or queued lines (QUEUE_TEXT_LINE), chained from SRC_BLOCKS.
; TBLK_NEXT: The next block of the chain, 0 for the last (TEXT_QUEUE_CLOSE; NEXT_TEXT_BLOCK,
; FREE_SOURCE_BLOCKS).
TBLK_NEXT	equ	0
TBLK_SIZE	equ	2	; The block's size in bytes (TEXT_QUEUE_BLOCK; TEXT_QUEUE_TRIM shrinks it).
; TBLK_END: The offset the text fills it to, 6 when empty (TEXT_QUEUE_BLOCK, QUEUE_TEXT_LINE,
; SOURCE_REOPEN; READ_LINE: DS).
TBLK_END	equ	4
; DOS country information (int 21h function 38h, into COUNTRY_INFO by start).
CTRY_DATE_SEP	equ	0Bh	; The date separator, replaced by "/" from DOS 2.11 up (also read as COUNTRY_INFO+11).
CTRY_TIME_SEP	equ	0Dh	; The time separator, replaced by ":" from DOS 2.11 up (also read as COUNTRY_INFO+13).
; The object module's data lists, stream entries, debug entries, type, local symbol and MODEND items
; (OBJECT.ASM, OMF.ASM). A data list: a segment item (kind OBJK_SEGMENT), a structure data entry
; (kind OBJK_DATA_LIST) or a DUP entry (kind OBJK_DUP); they share these offsets
; (OSEG_FIRST..OSEG_FIXUPS), and code given any of them (CURRENT_DATA_LIST) uses these names.
; DLIST_FIRST: The first entry of its stream (SEGMENT_NEW_ENTRY, FREE_OBJ_CHILDREN; FOR_EACH_MEMBER,
; WRITE_DUP_BLOCK walk it).
DLIST_FIRST	equ	0Ch
DLIST_LAST	equ	0Eh	; The last entry of its stream (SEGMENT_NEW_ENTRY, SEGMENT_FLUSH_LIST).
DLIST_SIZE	equ	10h	; Its size, low word (SEGMENT_MOVE_TO raises it; a DUP entry's block size, DUP_BLOCK_FIXUPS).
DLIST_SIZE_HIGH	equ	12h	; Its size, high word.
DLIST_SEARCH	equ	1Ah	; The entry the end-of-pass replay's search goes on from (FIXUP_LINK_NEXT, SEGMENT_FLUSH_FIXUPS).
DLIST_PENDING	equ	1Ch	; The entry not yet in the stream (RESERVE_ENTRY, STORE_DATA_BYTES, SEGMENT_FLUSH_PENDING).
DLIST_FIXUPS	equ	1Eh	; The fixup block (kind OBJK_FIXUPS) not yet in the stream (NEW_FIXUP_ENTRY, SEGMENT_FLUSH_FIXUPS).
; A DUP entry (kind OBJK_DUP, OBJK_DUP paragraphs; NEW_DUP_ENTRY): a data list (DLIST_*) of the
; block's items, repeated.
DUP_LOC	equ	6	; Its location, low word (NEW_DUP_ENTRY: BX; OBJ_WRITE_SEGMENT_DATA).
DUP_LOC_HIGH	equ	8	; Its location, high word (DX).
DUP_COUNT	equ	14h	; The repeat count, low word (NEW_DUP_ENTRY: SI; WRITE_DUP_BLOCK).
DUP_COUNT_HIGH	equ	16h	; The repeat count, high word (DI).
; A structure data entry (kind OBJK_DATA_LIST, OBJK_DUP paragraphs; NEW_DATA_ENTRY): the STRUC_
; fields, and where it begins.
STRUC_LOC	equ	6	; Its location in the enclosing data list, low word (NEW_DATA_ENTRY: BX; FOR_EACH_MEMBER kind OBJK_DATA_LIST).
STRUC_LOC_HIGH	equ	8	; Its location, high word (NEW_DATA_ENTRY: DX).
; A data entry (kind OBJK_BYTES, STORE_DATA_BYTES) or room entry (kind OBJK_ROOM, RESERVE_ENTRY) of
; a stream: OBJ_ALLOC, SENT_PARAS paragraphs.
DENT_LOC	equ	8	; Its location, low word (STORE_DATA_BYTES, RESERVE_ENTRY: BX).
DENT_LOC_HIGH	equ	0Ah	; Its location, high word (DX).
; DENT_COUNT: Its byte count (CX; TRIM_PENDING_DATA; WRITE_LIDATA_ZEROS for a room entry); a data
; entry's bytes follow at 0Eh.
DENT_COUNT	equ	0Ch
DENT_BYTES	equ	0Eh	; The bytes themselves, for a data entry.
; An ORG entry (kind OBJK_ORG, OBJK_DUP paragraphs; SEGMENT_ORG_ENTRY) of a stream.
ORG_LOC	equ	6	; The new location, low word (SEGMENT_ORG_ENTRY: BX).
ORG_LOC_HIGH	equ	8	; The new location, high word (DX).
; A fixup block (kind OBJK_FIXUPS; NEW_FIXUP_ENTRY, OBJ_ALLOC 0Dh or 2 paragraphs): 9-byte fixups
; (FIX_*) from FIXB_FIRST to SENT_USED.
; FIXB_SEARCH: The offset of the fixup the end-of-pass replay compares next (FIXUP_FIND_BLOCK,
; FIXUP_NOT_FOUND); 0Ah when made.
FIXB_SEARCH	equ	8
FIXB_FIRST	equ	0Ah	; The first fixup (NEW_FIXUP_ENTRY; FOR_EACH_MEMBER kind OBJK_FIXUPS reads the one of a fixup entry).
; A fixup in a fixup block (9 bytes; NOTE_DATA_FIXUP: CL, BX:DX, SI, DI).
FIX_KIND	equ	0	; Its kind (CL), WRITE_FIXUP's DL (OBJ_WRITE_FIXUP).
FIX_LOC	equ	1	; Its location, low word (BX).
FIX_LOC_HIGH	equ	3	; Its location, high word (DX).
FIX_FRAME	equ	5	; The object item of its frame (SI; OBJ_WRITE_FIXUP: its index to SI, its method to CL).
FIX_TARGET	equ	7	; The object item of its target (DI; OBJ_WRITE_FIXUP: its index to DI, its method to CH).
; A full entry of the line stream (object items of kind OBJK_LINES, STREAM_NOTE_LINE), at ES:SI past
; its 0 byte; the file item (kind OBJK_DEPENDENCY) is at +0.
LNE_SEGMENT	equ	2	; The segment item (STREAM_NOTE_LINE: CX; OBJ_WRITE_LINE_DELTAS).
LNE_GROUP	equ	4	; The group item (BP).
LNE_OFFSET	equ	6	; The offset, low word (BX).
LNE_OFFSET_HIGH	equ	8	; The offset, high word (DX).
LNE_LINE	equ	0Ah	; The line (DI).
; Entries of the debug entry stream (object items of kind OBJK_DEBUG_STREAM, DEBUG_ENTRY_ROOM), at
; ES:SI on the entry's kind byte; WRITE_DEBUG_STREAMS calls their handlers.
DQC_TEXT	equ	1	; Kind 0, a ?DEBUG C record: the handle of its hex text (DEBUG_ENTRY_COMMENT: AX; STREAM_COMMENT).
DQC_LENGTH	equ	3	; Its length, a byte (CL).
DLINE_GROUP	equ	1	; Kind 2, a ?DEBUG line: the group item (STREAM_NOTE_QDEBUG_LINE: BP; STREAM_LINE).
DLINE_SEGMENT	equ	3	; The segment item (LINE_SEGMENT).
DLINE_LINE	equ	5	; The line (LINE_NUMBER).
DLINE_OFFSET	equ	7	; The offset, low word (BX).
DLINE_OFFSET_HIGH	equ	9	; The offset, high word (DX).
DSTEP_LINE	equ	1	; Kind 3, a line step: the line increment, a byte (STREAM_NOTE_QDEBUG_LINE; STREAM_LINE_STEP).
DSTEP_OFFSET	equ	2	; The offset increment, a byte.
; DSCOPE_LIST: Kind 4, a scope begins: the data list (DEBUG_ENTRY_BEGIN_SCOPE: AX;
; STREAM_BEGIN_SCOPE writes its OBJ_INDEX).
DSCOPE_LIST	equ	1
DSCOPE_OFFSET	equ	3	; The offset, low word (BX).
DSCOPE_OFFSET_HIGH	equ	5	; The offset, high word (DX).
DSEND_OFFSET	equ	1	; Kind 5, a scope ends: the offset, low word (DEBUG_ENTRY_END_SCOPE: BX; STREAM_END_SCOPE).
DSEND_OFFSET_HIGH	equ	3	; The offset, high word (DX).
; DLOC_NAME: Kind 6, a symbol with an address: the handle of its name (DEBUG_ENTRY_STATIC_SYMBOL:
; AX; STREAM_STATIC_SYMBOL to WRITE_STATIC_SYMBOL).
DLOC_NAME	equ	1
DLOC_NAME_LENGTH	equ	3	; Its name's length, a word (CX).
DLOC_TYPE	equ	5	; Its type (BP).
DLOC_GROUP	equ	7	; Its group item, the segment item itself when none (DX).
DLOC_SEGMENT	equ	9	; Its segment item (BX).
DLOC_OFFSET	equ	0Bh	; Its offset, low word (SI).
DLOC_OFFSET_HIGH	equ	0Dh	; Its offset, high word (DI).
; DSYM_NAME: Kinds 7 (a local symbol) and 8 (a structure's name): the handle of its name
; (DEBUG_ENTRY_STACK_SYMBOL, _3: AX; STREAM_STACK_SYMBOL, _3).
DSYM_NAME	equ	1
DSYM_NAME_LENGTH	equ	3	; Its name's length, a byte (CL).
DSYM_TYPE	equ	4	; Its type (BP).
DSYM_OFFSET	equ	6	; Kind 7: its offset, low word, WRITE_STACK_SYMBOL's BX (SI).
DSYM_OFFSET_HIGH	equ	8	; Kind 7: its offset, high word (DI).
; Object items for Turbo Debugger's types and local symbols (NEW_OBJ_ITEM, then the part of the
; kind); +8 (OBJ_INDEX) holds their type index from BP.
; OMEM_OFFSET: A structure member (kind OBJK_STRUC_MEMBER, NEW_OBJ_STRUC_MEMBER): its offset, low
; word (SI;
; NOTE_STRUC_MEMBER_DEBUG: AX).
OMEM_OFFSET	equ	0Ch
OMEM_OFFSET_HIGH	equ	0Eh	; Its offset, high word (DI).
OFLD_WIDTH	equ	0Ch	; A record field (kind OBJK_RECORD_FIELD, NEW_OBJ_RECORD_FIELD): its width in bits, a byte (BL: RFNODE_WIDTH).
; OSTR_SIZE: A structure or record type (kind OBJK_STRUC_TYPE) or union type (1Ah)
; (NEW_OBJ_STRUC_TYPE): its size, low word (SI), WRITE_STRUCTURE_TYPE's BX.
OSTR_SIZE	equ	0Ch
OSTR_SIZE_HIGH	equ	0Eh	; Its size, high word (DI).
OTYPE_SIZE	equ	6	; An array type (kind OBJK_ARRAY_TYPE, NEW_OBJ_ARRAY_TYPE): its size in bytes, low word (AX), over OBJ_NAME.
OTYPE_SIZE_HIGH	equ	8	; Its size in bytes, high word (DX).
; OTYPE_INDEX: A pointer type (kinds 1Bh-1Eh) or array type: its own type index (SET_TYPE_INDEX:
; NEXT_TYPE_INDEX).
OTYPE_INDEX	equ	1Ah
OTYPE_BASE	equ	1Ch	; The type it points to, or the element type (BX).
; OLOC_SEGMENT: A local symbol with an address (kind OBJK_STATIC_SYMBOL, NEW_OBJ_STATIC_SYMBOL): its
; segment item (BX; OBJ_WRITE_STATIC_SYMBOL).
OLOC_SEGMENT	equ	0Ah
OLOC_OFFSET	equ	0Ch	; Kinds 14h and 15h: its offset, low word (SI).
OLOC_OFFSET_HIGH	equ	0Eh	; Its offset, high word (DI).
OLOC_GROUP	equ	10h	; Kind 14h: its group item, the segment item itself when none (DX).
; The MODEND item (kind OBJK_MODEND, NEW_OBJ_MODEND), over the name fields.
OMOD_TYPE	equ	5	; The MODEND type: 0, or 0C1h with a start address (CL; OBJ_WRITE_MODEND).
OMOD_OFFSET	equ	6	; The start address, offset low word (BX).
OMOD_OFFSET_HIGH	equ	8	; Its high word (DX).
OMOD_FRAME	equ	0Ah	; The object item of its frame (SI).
OMOD_TARGET	equ	0Ch	; The object item of its target (DI).
; An OMF record in the object buffer (OMF_BEGIN_RECORD; ES:OBJ_BUFFER_USED): type byte, length word,
; contents, checksum.
OMFR_LENGTH	equ	1	; The record length, contents and checksum (OMF_END_RECORD).
; A value record: 8 bytes in a symbol (EQU_VALUE) or its data block (DATA_VALUE_REC), at ES:DI.
; VALUE_FORM: A value record (8 bytes at ES:DI in a symbol or its data; STORE_VALUE, LOAD_VALUE):
; nonzero for a short value; 0 when VALUE_LOW holds a whole kept operand.
VALUE_FORM	equ	0
VALUE_TOP	equ	1	; The byte above the 32-bit value (OPND_VALUE_TOP).
VALUE_LOW	equ	2	; The value, low word (OPND_VALUE), or the kept operand.
VALUE_HIGH	equ	4	; The value, high word (OPND_VALUE_HIGH).
VALUE_UNDEF	equ	6	; The undefined symbol of the value (OPND_SYMBOL).
; An operand record (NEW_OPERAND: 28h bytes from the operand pool, cleared, +10h set to 1).
; OPND_SIZE: Size code (1 byte, 2 word, 3 doubleword, 4 quadword, 5 six bytes, 6 ten bytes); with
; 80h set the operand is typed: an address or pointer whose low bits give its size or distance (80h
; none, 88h near, 89h far; labels and variables, $ outside a structure, THIS, OPERAND_TO_TYPE,
; OPERAND_TO_POINTER), or 8Ah a structure type (TERM_STRUCTURE); NEED_SCALAR strips the bit
; ("Expecting scalar type").
OPND_SIZE	equ	0
; OPND_RELOC: The kind of address: low 3 bits (3 relative to a segment, 4 ...); 10h for a far label
; (size 89h, FAR), the label in OPND_FAR_LABEL (TERM_KIND_OF_AX).
OPND_RELOC	equ	1
OPND_TYPE	equ	2	; The type symbol: a structure for size 8Ah (OPERAND_DOT_MEMBER), a label's type.
OPND_FLAGS	equ	4	; Flags; 0C0h the register bits tested after RESOLVE_OPERAND.
; OPND_STATE: Bits 0-1: the address size, 1 for 16-bit (SMALL) and 2 for 32-bit (LARGE), moved to
; bits 2-3 for a memory operand (MAKE_MEMORY_OPERAND); bit 4: OFFSET pending (OFFSET_OPERAND;
; OPERAND_RESOLVE applies it); bit 5: a pending segment part in OPND_ASSUME_REG, OPND_ASSUME_FRAME
; and OPND_ASSUME_SEGMENT (INHERIT_OVERRIDE, OPERAND_TO_TYPE); bit 6: a PTR type in OPND_PTR_SIZE
; and OPND_PTR_TYPE; bit 7: written in square brackets (OPERAND_MARK_BRACKETED).
OPND_STATE	equ	5
OPND_SYMBOL	equ	6	; The undefined symbol the operand refers to, zero when none (CHECK_UNDEFINED_OPERAND).
; OPND_NUMBER_NAME: With OPNDF_NUMBER_IS_TEXT (TERM_DIGIT_NAME): the KIND_DIGIT_NAME symbol whose
; name is the number's text, read back by the NUMBER_VALUE routines (DATA_ITEM_DB, DD, DQ, DF, DT)
; or listed as text.
OPND_NUMBER_NAME	equ	8
OPND_VALUE	equ	0Ah	; The value, low word (NEW_OPERAND_AX_DX: AX).
OPND_VALUE_HIGH	equ	0Ch	; The value, high word (DX).
OPND_BASE	equ	0Eh	; The base register's symbol (a register number from FIRST_REGISTER_SYMBOL).
OPND_SCALE	equ	10h	; The index register's multiplier, 1 when cleared.
OPND_INDEX	equ	12h	; The index register's symbol.
OPND_OVERRIDE	equ	14h	; The segment register symbol of a "segment:" override (EXPR_SEGMENT_OVERRIDE).
; OPND_SEGMENT_VALUE: The segment part of a seg:offset pointer as a number (OPERAND_TO_POINTER; a
; segment or group there goes to OPND_FRAME): the segment word of a far address (EMIT_FAR_16,
; EMIT_FAR_32), SEG's value (EVAL_SEG), listed as +n after the frame name (WRITE_FRAME_NAME);
; carried by additions, folded into the offset *16 by subtraction.
OPND_SEGMENT_VALUE	equ	16h
OPND_FRAME	equ	18h	; The frame of an address: its group, or its segment (SEGMENT_FRAME; LABEL_LOCATION: DI).
OPND_SEGMENT	equ	1Ah	; The segment of an address (LABEL_LOCATION: SI).
OPND_PTR_TYPE	equ	1Ch	; The type symbol given by PTR or SHORT, 0 for a plain size (INHERIT_TYPE).
; OPND_ASSUME_REG: With OPSTF_SEGMENT_PART: the segment register the address goes through (an
; override's) (INHERIT_OVERRIDE).
OPND_ASSUME_REG	equ	1Eh
OPND_ASSUME_FRAME	equ	20h	; The frame that register is assumed to (a code label's LABEL_CS_FRAME).
OPND_ASSUME_SEGMENT	equ	22h	; The segment it is assumed to (a code label's LABEL_CS_SEGMENT).
OPND_VALUE_TOP	equ	24h	; A byte above the 32-bit value, which additions carry into (ADC).
OPND_PTR_SIZE	equ	25h	; The size code given by PTR or SHORT, with 80h (OPERAND_PTR_MASM; INHERIT_TYPE).
; OPND_FAR_LABEL: With OPND_RELOC bit 4: the far label (size 89h) the operand was made from
; (TERM_KIND_OF_AX), which the encoder marks as referenced (MARK_REFERENCED).
OPND_FAR_LABEL	equ	26h
; The save blocks of nested structures, procedures, segments and DUPs, the multi-pass list, the
; operand pool and the real-number work record.
; A structure save block (one paragraph, PUSH_STRUCTURE; chained at STRUCTURE_STACK, freed by
; FINISH_STRUCTURE).
SSAVE_NEXT	equ	0	; The block of the enclosing structure, 0 for none (PUSH_STRUCTURE: STRUCTURE_STACK).
SSAVE_LIST	equ	2	; The enclosing CURRENT_DATA_LIST (FINISH_STRUCTURE restores it).
SSAVE_LOC	equ	4	; The enclosing location counter, a doubleword.
SSAVE_SIZE	equ	8	; The enclosing STRUC_SIZE_SO_FAR, a doubleword.
SSAVE_UNION	equ	0Ch	; The enclosing STRUC_IS_UNION, a byte.
; A procedure save block (two paragraphs, OPEN_PROCEDURE; chained at PROC_STACK, freed by
; CLOSE_PROCEDURE).
PSAVE_NEXT	equ	0	; The block of the procedure further out, 0 for none (OPEN_PROCEDURE: PROC_STACK).
PSAVE_PROC	equ	2	; The enclosing CURRENT_PROC.
PSAVE_SCOPE	equ	4	; Its LOCAL_SCOPE_PROC.
PSAVE_LOCALS	equ	6	; Its PROC_LOCAL_SIZE, a doubleword.
PSAVE_ARGS	equ	0Ah	; Its PROC_ARG_SIZE, a doubleword.
PSAVE_LANG	equ	0Eh	; Its PROC_LANGUAGE_FLAGS, a byte.
PSAVE_USES	equ	0Fh	; Its USES_COUNT, a byte; that many words of USES_REGISTERS follow from +10h (rep movsw).
PSAVE_REGISTERS	equ	10h	; Those USES registers, a word each.
; A segment save block (one paragraph, SWITCH_SEGMENT; chained at SEGMENT_STACK, freed by
; CLOSE_SEGMENT).
GSAVE_NEXT	equ	0	; The block of the segment further out, 0 for none (SWITCH_SEGMENT: SEGMENT_STACK).
GSAVE_SEG	equ	2	; The enclosing CURRENT_SEGMENT.
; A DUP save block (one paragraph, NOTE_DUP_START; chained at DUP_STACK, freed by NOTE_DUP_END; not
; the DUP stream entry).
DSAVE_NEXT	equ	0	; The block of the DUP further out, 0 for none (NOTE_DUP_START: DUP_STACK).
DSAVE_LIST	equ	2	; The outer CURRENT_DATA_LIST.
DSAVE_LOC	equ	4	; The outer location counter, a doubleword (DOLLAR_LOCATION reads the outermost one).
; DSAVE_COUNT: The DUP count, a doubleword (NOTE_DUP_START: AX, CX; NOTE_DUP_END multiplies the
; block size by it).
DSAVE_COUNT	equ	8
; A multi-pass (/m) list entry (PASS_ENTRY_ALLOC: 1 paragraph, PASS_ENTRY_LOCATION, or 2,
; PASS_ENTRY_STATE; cut from 100h-paragraph blocks; chained from PASS_LIST_HEAD).
PE_NEXT	equ	0	; The next entry (PASS_ENTRY_ALLOC: the link at PASS_TAIL_LINK).
PE_TEXT	equ	2	; The handle of the line's saved text (SAVE_LINE_TEXT: AX).
PE_TEXT_LEN	equ	4	; Its length in the low 13 bits (SAVE_LINE_TEXT: CX); the high byte is PE_FLAGS.
; PE_FLAGS: 80h a location entry (PASS_ENTRY_LOCATION), else a state entry; 40h LINEF_KEEP_TEXT, 20h
; its bit 3 when made (PASS_ENTRY_ALLOC).
PE_FLAGS	equ	5
PEF_LOCATION	equ	10h	; It is a location entry.
PEF_KEEP_TEXT	equ	80h	; The line's LINEF_KEEP_TEXT.
PEF_HAS_CODE	equ	40h	; The line's LINEF_HAS_CODE.
PEF_LENGTH	equ	1FFFh	; The length in the word at PE_TEXT_LEN.
; PE_LINE: The line number (SOURCE_LINE_NUMBER); in a state entry the start of the 0Dh-word copy of
; the state from SOURCE_LINE_NUMBER on.
PE_LINE	equ	6
; PE_LOC: A location, a doubleword: a location entry's line start (LINE_START_LOCATION); a state
; entry's copy of LOCATION_COUNTER.
PE_LOC	equ	8
PE_LENGTH	equ	0Ch	; A location entry: the line's code length (PASS_ENTRY_LOCATION: DX).
PE_SCOPE	equ	0Eh	; A location entry: LOCAL_SCOPE_PROC.
PE_START	equ	0Ch	; A state entry: its copy of LINE_START_LOCATION, a doubleword.
PE_SOURCE	equ	12h	; A state entry: its copy of LINE_SOURCE (PASS_SAME_STATE compares 7 words from here).
; An operand pool block (61h paragraphs, OPERAND_POOL_REFILL, OPERAND_POOL_BLOCK; chained at
; OPERAND_BLOCK_LIST; operands from its second paragraph).
OPOOL_NEXT	equ	0	; The older block (OPERAND_BLOCK_LIST when made).
OPOOL_PARAS	equ	2	; Its size in paragraphs (ALLOC_BLOCK: CX; RESET_OPERANDS frees it with this).
; An extended real being worked on (10 bytes: NUMBER_BUFFER, or a FLOAT_POWERS entry; PARSE_REAL,
; REAL_MULTIPLY): an 8-byte mantissa, then the exponent.
RW_TOP	equ	7	; The mantissa's top byte, bit 7 its integer bit (REAL_NORMALIZE, REAL_ROUND).
RW_EXP_BITS	equ	7FFFh	; The exponent without the sign.
RW_EXP	equ	8	; The exponent, biased by 3FFFh, with the sign in bit 15 (REAL_MULTIPLY, REAL_TO_DOUBLE).
RW_SIGN	equ	9	; The exponent's high byte: bit 7 the sign.
; what 3.0 added
MAC_BODY_LAST	equ	0Ch	; A macro's data: the body block that lines are added to (ADD_MACRO_LINE).
MPARAM_DEFAULT	equ	4	; A dummy argument: the handle of its default text (ADD_MACRO_NAME).
MPARAM_DEFAULT_LENGTH	equ	6	; The length of that text, 0 for none.
MPARAM_FLAGS	equ	8	; How it gets its value (MPARF_*).
STRUCD_DEBUG_TYPE	equ	0Eh	; A structure's data: its debug type index (SET_DATA_DEBUG_TYPE).
SMNODE_DATA_LIST	equ	8	; A structure member: its own data list, 0 for none (SET_MEMBER_DATA_LIST).
SMNODE_TYPE_SYMBOL	equ	0Ah	; Its type symbol (ADD_STRUC_MEMBER_AT: DX).
SMNODE_ACTIVE	equ	0Dh	; FFh in the present definition, 0 after STRUC_TYPE_ITEM begins another.
TABD_MEMBERS	equ	8	; A TABLE's data (KIND_TABLE): its list of members (TNODE_*; ADD_TABLE_MEMBER).
TABD_SIZE	equ	0Ah	; Its size in bytes, a doubleword (TABLE_SIZE).
TABD_DEBUG_TYPE	equ	0Eh	; Its debug type index (SET_DATA_DEBUG_TYPE).
ENUMD_WIDTH	equ	8	; An ENUM's data (KIND_ENUM): its width in bits (SET_ENUM_WIDTH).
ENUMD_TYPE	equ	0Ch	; Its type code by the width.
ENUMD_DEBUG_TYPE	equ	0Eh	; Its debug type index.
TYPED_SYMBOL	equ	0Ah	; A TYPEDEF's data (KIND_TYPEDEF): the type's symbol, 0 for none (DEFINE_TYPEDEF: AX).
TYPED_KIND	equ	0Ch	; Its type code.
TYPED_DEBUG_TYPE	equ	0Eh	; Its debug type index.
TNODE_NEXT	equ	0	; An entry of a table's member list (two paragraphs, ADD_TABLE_MEMBER): the next entry.
TNODE_MEMBER	equ	2	; The member symbol.
TNODE_SIZE	equ	4	; Its size in bytes, a doubleword.
TNODE_OFFSET	equ	8	; Its offset in the table, a doubleword.
TNODE_TYPE_SYMBOL	equ	0Ch	; Its type symbol.
TNODE_KIND	equ	0Eh	; Its type code with 20h.
TNODE_STATIC	equ	0Fh	; Not 0 for a static member, which takes no room in the table.
TNODE_DEBUG_TYPE	equ	10h	; Its debug type index.
TNODE_LINE	equ	12h	; The line that gave its value, and
TNODE_SOURCE	equ	14h	; the source of that line.
TNODE_VALUE	equ	16h	; Its value, a VALUE_* record.
; A state entry of the pass list (PASS_ENTRY_STATE; 3 paragraphs, or more with a dispatcher's own state):
; PE_STATE_WORDS words copied at PE_END from LINE_END_LOCATION, laid out like the state from
; PASS_EXPECTED_LOCATION to STRUC_IS_UNION.
PE_END	equ	6	; The location after the line, a doubleword.
PE_STATE_LINE	equ	0Ah	; The line number (PE_LINE is a location entry's).
PE_PARAS	equ	2Eh	; With PEF_OWN_STATE: the entry's size in paragraphs.
PE_RESTORER	equ	30h	; With PEF_OWN_STATE: the routine that takes the own state back (ES:DI).
PE_OWN_STATE	equ	32h	; With PEF_OWN_STATE: the state the statement dispatcher keeps for itself.
PE_STATE_WORDS	equ	14h	; The words of a state entry's copy.
PEF_OWN_STATE	equ	20h	; PE_FLAGS: the state entry holds a dispatcher's own state.
PEF_TEXT_LENGTH	equ	0FFFh	; The text's length in the word at PE_TEXT_LEN.
; An entry of REGISTER_PARTS' lists: a register inside another.
RPART_REGISTER	equ	0	; Its slot (0 ends the list).
RPART_BITS	equ	2	; The bits of the whole register that it does not hold, a doubleword.
RPART_BITS_HIGH	equ	4
RPART_SHIFT	equ	6	; How many bytes up it begins.
RPART_ENTRY	equ	7	; The size of an entry.

; A text source's record (2 paragraphs, START_QUEUED_TEXT), over the file position and open file
; fields of a file's.
SRC_COND_DEPTH	equ	14h	; COND_DEPTH when it began, a byte; GOTO and EXITM restore it.
SRC_COND_TRUE_LEVEL	equ	15h	; COND_TRUE_LEVEL when it began, a byte.
SRC_PARAMS	equ	16h	; Its parameters, a list of PARM_ blocks (SUBSTITUTE_PARAMS), 0 for none.
; SRC_REPEAT: What repeats it, by kind (SRCF_REPEAT_KIND): the count left, a doubleword; the first
; RITEM_ block left; the handle of the WHILE expression's text.
SRC_REPEAT	equ	18h
SRC_REPEAT_HIGH	equ	1Ah	; The count's high word, or the length of the WHILE expression's text.
; An item of an IRP or IRPC (1 paragraph, QUEUE_REPEAT_ITEM).
RITEM_NEXT	equ	0	; The next item, 0 for the last.
RITEM_TEXT	equ	2	; The handle of its text (none when the length is 0).
RITEM_LENGTH	equ	4	; The length of its text.
; A parameter of a text source (1 paragraph, ADD_TEXT_PARAM).
PARM_NEXT	equ	0	; The next parameter, 0 for the last.
PARM_NAME	equ	2	; The far address of its name (FAR_SYMBOL_NAME_SOURCE).
PARM_NAME_LENGTH	equ	6	; The length of its name.
PARM_TEXT	equ	8	; The handle of the text that replaces it.
PARM_TEXT_LENGTH	equ	0Ah	; The length of that text, 0 for none (and no handle).
PARM_FLAGS	equ	0Ch	; A byte (DL); PARMF_LOCAL: a LOCAL name.
PARMF_LOCAL	equ	8	; Its text is a new ??nnnn name for each repetition (NEW_LOCAL_NAMES).
; A block of the named values of a "{name = value, ...}" (1 paragraph, ADD_NAMED_VALUE), three to
; a block: pairs of words from NVAL_FIRST on, the member and its value.
NVAL_NEXT	equ	0	; The next block, 0 for the last.
NVAL_USED	equ	2	; The offset of the first free pair.
NVAL_FIRST	equ	4	; The first pair.
NVAL_PAIR	equ	4	; The size of a pair.
