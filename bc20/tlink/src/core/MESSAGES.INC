; MESSAGES.INC: the numbers of the messages.
; Message numbers: FATAL, ERROR and WARNING take one of these (their texts are in TLDATA).
; Turbo C++ 1.01's IDE has a table of its own (overlay 369 of TC.EXE); from 20 on they are warnings.
ifdef	IDE3
M_INTERNAL_UNDEFINED	equ	0	; Internal undefined error
M_CANT_OPEN_FILE	equ	1	; Unable to open file %s
M_WRITE_FAILED	equ	2	; Write failed, disk full?
M_OUT_OF_MEMORY	equ	3	; Out of memory
M_DOS_ERROR	equ	4	; DOS error, ax = %d
M_BAD_OBJECT_FILE	equ	5	; Bad object file %s
M_BAD_SEGMENT_DEF	equ	6	; Invalid segment definition
M_BAD_GROUP_DEF	equ	7	; Illegal group definition: %s
M_TABLE_LIMIT	equ	8	; Table limit exceeded
M_GROUP_OVER_64K	equ	9	; Group %s exceeds 64k
M_SEGMENT_OVER_64K	equ	10	; Segment %s exceeds 64k
M_BAD_STACK_OFFSET	equ	11	; Invalid initial stack offset
M_BAD_PARAM_VERSION	equ	12	; Bad version number in parameter block
M_FIXUP_OVERFLOW	equ	13	; Fixup overflow in segment %s
M_DUPLICATE	equ	14	; %s is duplicated
M_DUPLICATE_IN_MODULE	equ	15	; %s defined in module %s is duplicated
M_UNDEFINED_SYMBOL	equ	16	; Undefined symbol %s
M_ENTRY_IN_OVERLAY	equ	17	; Program entry point may not reside in an overlay
M_TOO_MANY_MESSAGES	equ	18	; Too many error or warning messages
M_USER_BREAK	equ	19	; User Break
M_W_DUPLICATE	equ	20	; %s is duplicated
M_W_DUPLICATE_IN_MODULE	equ	21	; %s defined in module %s is duplicated
M_NO_STACK	equ	22	; No stack
M_CONFLICTS_WITH_MODULE	equ	23	; %s conflicts with module %s
M_UNCOMBINABLE_SEGMENT	equ	24	; Uncombinable segment %s in module %s
M_NO_STUB_FOR_FIXUP	equ	25	; No stub for fixup at %s:%s
M_SEGMENT_IN_TWO_GROUPS	equ	26	; Segment %s is in two groups
M_GROUPS_OVERLAP	equ	27	; Group %s overlaps group %s
M_NO_OVERLAY_MANAGER	equ	28	; Overlays generated and no overlay manager included
else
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
endif
