; MESSAGES.INC: the numbers of the messages.
; FATAL, ERROR and WARNING take one of these; MESSAGES.ASM has the texts.
M_NO_DPMIMEM	equ	0	; unable to open 'dpmimem.dll'
M_NE_HEADER_OVERFLOW	equ	1	; New Executable header overflowed 64K
M_GENERAL_ERROR	equ	2	; General error
M_TERMINATED	equ	3	; Terminated by user
M_LINKER_STACK_OVERFLOW	equ	4	; Linker stack overflow
M_INTERNAL_UNDEFINED	equ	5	; Internal undefined error
M_CANT_OPEN_FILE	equ	6	; Unable to open file '%s'
M_WRITE_FAILED	equ	7	; Write failed, disk full?
M_OUT_OF_MEMORY	equ	8	; Out of memory
M_DOS_ERROR	equ	9	; DOS error, ax = %d
M_BAD_OBJECT_FILE	equ	10	; Bad object file record
M_BAD_SEGMENT_DEF	equ	11	; Invalid segment definition
M_BAD_GROUP_DEF	equ	12	; Illegal group definition: %s
M_TABLE_LIMIT	equ	13	; Table limit exceeded
M_GROUP_OVER_64K	equ	14	; Group %s exceeds 64K
M_SEGMENT_OVER_64K	equ	15	; Segment %s exceeds 64K
M_BAD_STACK_OFFSET	equ	16	; Invalid initial stack offset
M_BAD_PARAM_VERSION	equ	17	; Bad version number in parameter block
M_DEF_SYNTAX	equ	18	; %s (%d) : Syntax error
M_DEF_READ_ERROR	equ	19	; %s (%d) : File read error
M_DEF_NO_INTERNAL_NAME	equ	20	; %s (%d) : Missing internal name
M_DEF_BAD_ATTRIBUTE	equ	21	; %s (%d) : Incompatible attribute
M_ALIGNMENT_TOO_SMALL	equ	22	; Segment alignment factor too small
M_SEGMENT_TABLE_SIZE	equ	23	; Segment too large for segment table
M_COM_STACK_SEGMENT	equ	24	; Cannot generate COM file : stack segment present
M_COM_OVER_64K	equ	25	; Cannot generate COM file : program exceeds 64K
M_COM_BAD_ENTRY	equ	26	; Cannot generate COM file : invalid initial entry point address
M_COM_RELOCATIONS	equ	27	; Cannot generate COM file : segment-relocatable items present
M_COM_DATA_BELOW_IP	equ	28	; Cannot generate COM file : data below initial CS:IP defined
M_RELOC_OFFSET_OVERFLOW	equ	29	; Relocation offset overflow
M_NOT_ENOUGH_MEMORY	equ	30	; Not enough memory
M_UNKNOWN_OPTION	equ	31	; Unknown option
M_BAD_PARAM_CHAR	equ	32	; Bad character in parameters
M_RELOC_TABLE_OVERFLOW	equ	33	; Relocation table overflow
M_RECORD_32BIT	equ	34	; 32-bit record encountered
M_INTERNAL_ERROR	equ	35	; Internal linker error %d
M_DEBUG_OVERFLOW	equ	36	; Debugging information overflow.  Try fewer modules with debug info and/or use the /Vt switch.
M_DEBUG_OVERFLOW_2	equ	37	; Debugging information overflow.  Try fewer modules with debug info.
M_NE_SEGMENT_LIMIT	equ	38	; Limit of 254 segments for new executable file exceeded
M_STUB_OVER_64K	equ	39	; Stub program exceeds 64K
M_RELOC_OVER_1MEG	equ	40	; Relocation item exceeds 1Meg DOS limit
M_FIXUP_OVERFLOW	equ	41	; Fixup overflow at %s, target = %s
M_DUPLICATE	equ	42	; %s is duplicated
M_DUPLICATE_IN_MODULE	equ	43	; %s defined in module %s is duplicated
M_UNDEFINED_SYMBOL	equ	44	; Undefined symbol %s
M_ENTRY_IN_OVERLAY	equ	45	; Program entry point may not reside in an overlay
M_TOO_MANY_MESSAGES	equ	46	; Too many error or warning messages
M_BAD_ENTRY_OFFSET	equ	47	; Invalid entry point offset
M_COMMON_OVER_64K	equ	48	; Common segment exceeds 64K
M_BAD_PACK_SIZE	equ	49	; Invalid size specified for segment packing
M_AUTO_DATA_OVER_64K	equ	50	; Automatic data segment exceeds 64K
M_BAD_ALIGN_SIZE	equ	51	; Invalid size specified for segment alignment
M_VIRDEF_IMPORT	equ	52	; Imported reference from a VIRDEF to %m.
M_USER_BREAK	equ	53	; User Break
M_DEBUG_IGNORED	equ	54	; Debug information in module %s will be ignored.
M_W_DUPLICATE	equ	55	; %s is duplicated
M_W_DUPLICATE_IN_MODULE	equ	56	; %s defined in module %s is duplicated
M_NO_STACK	equ	57	; No stack
M_STACK_TOO_SMALL	equ	58	; Stack size is less than 1400h.  It has been reset to 1400h.
M_CONFLICTS_WITH_MODULE	equ	59	; %s conflicts with module %s
M_NO_STUB_FOR_FIXUP	equ	60	; No stub for fixup at %s:%s
M_SEGMENT_IN_TWO_GROUPS	equ	61	; Segment %s is in two groups: %s
M_GROUPS_OVERLAP	equ	62	; Group %s overlaps group %s
M_NO_OVERLAY_MANAGER	equ	63	; Overlays generated and no overlay manager included
M_NO_AUTO_DATA	equ	64	; No automatic data segment
M_REAL_MODE_ENTRY	equ	65	; Invalid entry at %x:%x. Application may not work in real mode
M_EXPORT_NOT_PUBLIC	equ	66	; Attempt to export non-public symbol %s
M_NO_START_ADDRESS	equ	67	; No program starting address defined
M_OVERLAYS_IGNORED	equ	68	; Overlays ignored in new executable images
M_DUPLICATE_ORDINAL	equ	69	; Duplicate ordinal (%d) in exports
M_DEF_DUP_EXPORT_EXTERNAL	equ	70	; %s (%d) : Duplicate external name in exports
M_DEF_DUP_EXPORT_INTERNAL	equ	71	; %s (%d) : Duplicate internal name in exports
M_DEF_DUP_IMPORT_INTERNAL	equ	72	; %s (%d) : Duplicate internal name in imports
M_COM_DEBUG_IGNORED	equ	73	; Debug info switch ignored for COM files
M_NO_DEF_FILE	equ	74	; No module definition file specified: using defaults
