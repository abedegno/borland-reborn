; /* target: ovr324 */ /* place: TLDATA ovr324:0000 */ /* opts: /ml /m2 /dIDE */ (the messages, a module of BC.EXE too)
	include	LINKER.INC
ifndef	IDE
ifndef	TLINKX
	public	TABLES_START
endif
endif

ifdef	IDE
; The linker's variables (TLVARS.INC). TLINK's table of the segments ends with one of 42D0h bytes at paragraph 0 that has no place in the
; program. That it is this one is inferred: 42D0h is MESSAGE_LINE, the last variable, and 400h bytes. When the linker runs, its variables
; are in a block of 0A000h bytes that STARTLINKER takes from the heap.
LINKER_VARIABLES	segment para public '__GHOST__'
ifdef	IDE3
	db	3D30h dup (?)			; 3.01 has fewer
else
	db	42D0h dup (?)
endif
LINKER_VARIABLES	ends
endif

ifdef	TLINKX
TLDATA	segment para public 'CODE'
else
TLDATA	segment para public 'TLDATA'
endif
ifdef	IDE3
; Turbo C++ 1.01's IDE has the messages of 3.01 with a table; from number 20 on they are warnings.
MSG_INTERNAL_UNDEFINED	db	'Internal undefined error', 0
MSG_CANT_OPEN_FILE	db	'Unable to open file %s', 0
MSG_WRITE_FAILED	db	'Write failed, disk full?', 0
MSG_OUT_OF_MEMORY	db	'Out of memory', 0
MSG_DOS_ERROR	db	'DOS error, ax = %d', 0
MSG_BAD_OBJECT_FILE	db	'Bad object file %s', 0
MSG_BAD_SEGMENT_DEF	db	'Invalid segment definition', 0
MSG_BAD_GROUP_DEF	db	'Illegal group definition: %s', 0
MSG_TABLE_LIMIT	db	'Table limit exceeded', 0
MSG_GROUP_OVER_64K	db	'Group %s exceeds 64k', 0
MSG_SEGMENT_OVER_64K	db	'Segment %s exceeds 64k', 0
MSG_BAD_STACK_OFFSET	db	'Invalid initial stack offset', 0
MSG_BAD_PARAM_VERSION	db	'Bad version number in parameter block', 0
MSG_FIXUP_OVERFLOW	db	'Fixup overflow in segment %s', 0
MSG_DUPLICATE	db	'%s is duplicated', 0
MSG_DUPLICATE_IN_MODULE	db	'%s defined in module %s is duplicated', 0
MSG_UNDEFINED_SYMBOL	db	'Undefined symbol %s', 0
MSG_ENTRY_IN_OVERLAY	db	'Program entry point may not reside in an overlay', 0
MSG_TOO_MANY_MESSAGES	db	'Too many error or warning messages', 0
MSG_USER_BREAK	db	'User Break', 0
MSG_W_DUPLICATE	db	'%s is duplicated', 0
MSG_W_DUPLICATE_IN_MODULE	db	'%s defined in module %s is duplicated', 0
MSG_NO_STACK	db	'No stack', 0
MSG_CONFLICTS_WITH_MODULE	db	'%s conflicts with module %s', 0
MSG_UNCOMBINABLE_SEGMENT	db	'Uncombinable segment %s in module %s', 0
MSG_NO_STUB_FOR_FIXUP	db	'No stub for fixup at %s:%s', 0
MSG_SEGMENT_IN_TWO_GROUPS	db	'Segment %s is in two groups', 0
MSG_GROUPS_OVERLAP	db	'Group %s overlaps group %s', 0
MSG_NO_OVERLAY_MANAGER	db	'Overlays generated and no overlay manager included', 0
; Each message's offset in this segment, by number.
	public	LINKERMESSAGES, MESSAGE_TABLE
LINKERMESSAGES	label	word		; the name that the IDE uses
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
	dw	offset MSG_FIXUP_OVERFLOW
	dw	offset MSG_DUPLICATE
	dw	offset MSG_DUPLICATE_IN_MODULE
	dw	offset MSG_UNDEFINED_SYMBOL
	dw	offset MSG_ENTRY_IN_OVERLAY
	dw	offset MSG_TOO_MANY_MESSAGES
	dw	offset MSG_USER_BREAK
	dw	offset MSG_W_DUPLICATE
	dw	offset MSG_W_DUPLICATE_IN_MODULE
	dw	offset MSG_NO_STACK
	dw	offset MSG_CONFLICTS_WITH_MODULE
	dw	offset MSG_UNCOMBINABLE_SEGMENT
	dw	offset MSG_NO_STUB_FOR_FIXUP
	dw	offset MSG_SEGMENT_IN_TWO_GROUPS
	dw	offset MSG_GROUPS_OVERLAP
	dw	offset MSG_NO_OVERLAY_MANAGER
endif
ifndef	TC101	; 3.01's messages are behind the calls that print them
; The messages, by number (the M_ equates of MESSAGES.INC): FATAL, ERROR and WARNING print them
; through MESSAGE_TEXT, which looks the number up in MESSAGE_TABLE.
MSG_INTERNAL_UNDEFINED	db	'Internal undefined error', 0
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
; Each message's offset in this segment, by number.
ifdef	IDE
	public	LINKERMESSAGES	; the name that the IDE uses
LINKERMESSAGES	label	word
endif
	public	MESSAGE_TABLE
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
ifndef	IDE
	db	13 dup (0)	; up to a paragraph
endif
ifdef	TLINKX
	db	100h dup (0)	; the beginning of the stack	;=10550
endif
endif
TLDATA	ends

ifndef	IDE
ifndef	TLINKX
_STACK	segment para stack 'STACK'
ifndef	TC101	; there ORDER.ASM has it
	db	800h dup (0)	;@10AF0
endif
_STACK	ends

TLBSS	segment para public 'BSS'
TABLES_START	db	TLBSS_SIZE dup (?)	;@117E0
TLBSS	ends
endif
endif
	end
