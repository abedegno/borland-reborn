; DGROUP.INC: the fields of TASM's records. Every code module includes it; it includes FIELDS.INC,
; which has most kinds of record. Here are the value and operand records and the records of the
; assembler proper (M6.ASM, M6B.ASM).
;
; The variables and tables are not here: they are labels of M7.ASM, public there, and each code
; module declares the ones it uses as `extrn NAME:abs`. With `abs` the instructions are encoded as
; for a constant and the linker fills in the value, so the data can change by any size. A new use of
; a variable needs its name in that module's extrn lines (TASM says "Undefined symbol" until then).
;
; The records lie in heap blocks: ES or DS is the block's segment, unless a note says otherwise.
; They are equates, not STRUCs, because the kinds of one record use the same offsets for different
; things. Code that addresses a block whose kind is not known has the offset as a number.
	include	FIELDS.INC
; A value record: 8 bytes in a symbol (EQU_VALUE) or its data block (DATA_VALUE_REC), at ES:DI.
; VALUE_FORM: A value record (8 bytes at ES:DI in a symbol or its data; STORE_VALUE, LOAD_VALUE):
; nonzero for a short value; 0 when VALUE_LOW holds a whole kept operand.
VALUE_FORM	equ	0
VALUE_TOP	equ	1	; The byte above the 32-bit value (OPND_VALUE_TOP).
VALUE_LOW	equ	2	; The value, low word (OPND_VALUE), or the kept operand.
VALUE_HIGH	equ	4	; The value, high word (OPND_VALUE_HIGH).
VALUE_UNDEF	equ	6	; The undefined symbol of the value (OPND_SYMBOL).
; An operand record (NEW_OPERAND in M6: 28h bytes from the operand pool, cleared, +10h set to 1).
; OPND_SIZE: Size code (1 byte, 2 word, 3 doubleword, 4 quadword, 5 six bytes, 6 ten bytes); with
; 80h set the operand is typed: an address or pointer whose low bits give its size or distance (80h
; none, 88h near, 89h far; labels and variables, $ outside a structure, THIS, OPERAND_TO_TYPE,
; OPERAND_TO_POINTER), or 8Ah a structure type (TERM_STRUCTURE); NEED_SCALAR strips the bit
; ("Expecting scalar type").
OPND_SIZE	equ	0
; OPND_RELOC: The kind of address: low 3 bits (3 relative to a segment, 4 ...); 10h for a far label
; (size 89h, FAR), the label in OPND_STRUC (TERM_KIND_OF_AX; not a structure, despite the name).
OPND_RELOC	equ	1
OPND_TYPE	equ	2	; The type symbol: a structure for size 8Ah (OPERAND_DOT_MEMBER), a label's type (inferred).
OPND_FLAGS	equ	4	; Flags; 0C0h the register bits tested after RESOLVE_OPERAND.
; OPND_STATE: Bits 0-1: the address size, 1 for 16-bit (SMALL) and 2 for 32-bit (LARGE), moved to
; bits 2-3 for a memory operand (MAKE_MEMORY_OPERAND); bit 4: OFFSET pending (OFFSET_OPERAND;
; OPERAND_RESOLVE applies it); bit 5: a pending segment part in OPND_ASSUME_REG, OPND_ASSUME_FRAME
; and OPND_ASSUME_SEGMENT (INHERIT_OVERRIDE, OPERAND_TO_TYPE); bit 6: a PTR type in OPND_PTR_SIZE
; and OPND_PTR_TYPE; bit 7: written in square brackets (OPERAND_MARK_BRACKETED).
OPND_STATE	equ	5
OPND_SYMBOL	equ	6	; The undefined symbol the operand refers to, zero when none (CHECK_UNDEFINED_OPERAND).
; OPND_NUMBER_NAME: With OPNDF_NUMBER_IS_TEXT (TERM_DIGIT_NAME): the kind 0Bh symbol whose name is
; the number's text, read back by the NUMBER_VALUE routines (DATA_ITEM_DB, DD, DQ, DF, DT) or listed
; as text.
OPND_NUMBER_NAME	equ	8
OPND_VALUE	equ	0Ah	; The value, low word (NEW_OPERAND_AX_DX: AX).
OPND_VALUE_HIGH	equ	0Ch	; The value, high word (DX).
OPND_BASE	equ	0Eh	; The base register's symbol (a register number from FIRST_REGISTER_SYMBOL) (inferred).
OPND_SCALE	equ	10h	; The index register's multiplier, 1 when cleared (inferred).
OPND_INDEX	equ	12h	; The index register's symbol (inferred).
OPND_OVERRIDE	equ	14h	; The segment register symbol of a "segment:" override (TRIAL_FAIL_OR_COLON) (inferred).
; OPND_FIELD_16: The segment part of a seg:offset pointer as a number (OPERAND_TO_POINTER; a segment
; or group there goes to OPND_FRAME): the segment word of a far address (EMIT_FAR_16, EMIT_FAR_32),
; SEG's value (EVAL_SEG), listed as +n after the frame name (WRITE_FRAME_NAME); carried by
; additions, folded into the offset *16 by subtraction.
OPND_FIELD_16	equ	16h
OPND_FRAME	equ	18h	; The frame of an address: its group, or its segment (SEGMENT_FRAME; LABEL_LOCATION: DI).
OPND_SEGMENT	equ	1Ah	; The segment of an address (LABEL_LOCATION: SI).
OPND_PTR_TYPE	equ	1Ch	; The type symbol given by PTR or SHORT, 0 for a plain size (INHERIT_TYPE) (inferred).
; OPND_ASSUME_REG: With OPSTF_SEGMENT_PART: the segment register the address goes through (an
; override's) (INHERIT_OVERRIDE) (inferred).
OPND_ASSUME_REG	equ	1Eh
OPND_ASSUME_FRAME	equ	20h	; The frame that register is assumed to (a code label's LABEL_CS_FRAME) (inferred).
OPND_ASSUME_SEGMENT	equ	22h	; The segment it is assumed to (a code label's LABEL_CS_SEGMENT) (inferred).
OPND_VALUE_TOP	equ	24h	; A byte above the 32-bit value, which additions carry into (ADC) (inferred).
OPND_PTR_SIZE	equ	25h	; The size code given by PTR or SHORT, with 80h (OPERAND_PTR_MASM; INHERIT_TYPE) (inferred).
; OPND_STRUC: With OPND_RELOC bit 4: the far label (size 89h) the operand was made from
; (TERM_KIND_OF_AX); not a structure, despite the name.
OPND_STRUC	equ	26h
; The save blocks of nested structures, procedures, segments and DUPs, the multi-pass list, the
; operand pool and the real-number work record (M6).
; A structure save block (one paragraph, PUSH_STRUCTURE; chained at STRUCTURE_STACK, freed by
; FINISH_STRUCTURE).
SSAVE_NEXT	equ	0	; The block of the enclosing structure, 0 for none (PUSH_STRUCTURE: STRUCTURE_STACK).
SSAVE_LIST	equ	2	; The enclosing CURRENT_DATA_LIST (FINISH_STRUCTURE restores it).
SSAVE_LOC	equ	4	; The enclosing location counter, a doubleword.
SSAVE_MAX	equ	8	; The enclosing STRUC_MAX_MEMBER_SIZE, a doubleword.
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
RW_EXP	equ	8	; The exponent, biased by 3FFFh, with the sign in bit 15 (REAL_MULTIPLY, REAL_TO_DOUBLE).
RW_SIGN	equ	9	; The exponent's high byte: bit 7 the sign.
