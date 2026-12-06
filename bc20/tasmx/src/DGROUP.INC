; DGROUP.INC: the fields of TASMX's heap blocks, with TASM.EXE's names (../../tasm/src/DGROUP.INC).
; The variables and tables of DGROUP are labels of TASMX3.ASM (the data segment), public there; each
; code module declares the ones it uses as `extrn NAME:abs` (an absolute external keeps the encodings
; of `mov si, NAME`, `ds:[NAME]` and `NAME+k` that the numbers had, with a fixup, so DGROUP can
; change by any size). A new use of a DGROUP name in a code module needs the name added to its
; extrn lines (TASM says "Undefined symbol" until it is).

; Fields of TASMX's heap blocks, by kind of block: TASM's names and offsets
; (../../tasm/src/DGROUP.INC), which are TASMX's too. Each kind was checked against the TASMX
; routine that builds it, and every field TASM's code names at an instruction TASMX shares has
; the same offset in TASMX. A block is a far pointer here: HANDLE_ADDRESS makes its handle ES:BP
; (the code may move it to ES:DI or DS:SI), where TASM has the block's segment in ES. Code that
; addresses a block of a kind tools could not tell still writes the field offset as a number.
; These are equates, not STRUCs: the symbol kinds overlay one offset.
; A symbol entry (2 paragraphs; NEW_SYMBOL builds it in TASMX1): the header every symbol kind shares.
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
; An operand record (NEW_OPERAND in TASMX1: 28h bytes of 3 paragraphs from the operand pool, cleared, +10h set to 1).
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
; A source record (INIT_SOURCE_RECORD in TASMX2; 28h bytes).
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
; An object item or stream entry (TASMX2): the header both share.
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
; An error record (TASMX2).
ERR_NEXT	equ	0	; An error record (one paragraph, ERROR_REPORT_FAR; the list at ERROR_LIST_HEAD, in source order): the next one.
ERR_PREV	equ	2	; The previous one.
ERR_CODE	equ	4	; The error: its number in the low byte, 4000h and 8000h its kind (ERROR_REPORT_FAR: CX).
ERR_SOURCE	equ	6	; The source record of its line (LINE_SOURCE).
ERR_LINE	equ	8	; Its line (SOURCE_LINE_NUMBER).
ERR_ARG	equ	0Ah	; Its first operand, a symbol or number for the message (DI).
ERR_ARG2	equ	0Ch	; Its second operand (DX).
