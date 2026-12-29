; TLINKX.ASM: TLINKX.OVY from its core to its last segment. The core itself is TLINK's source (../../../../tlink/src/core/TLINK.ASM),
; which has the few places where TLINKX is not the same under ifdef TLINKX; the variables' places are in TLXVARS.INC beside it.
; Here are the segments the core calls into, by selector, and the tables and segments after the core. This module comes first in the
; link: it declares every segment in image order.
	.286p
	locals
TLINKX	equ	1
TABLES_SIZE	equ	0FCD8h	; size of TLINK's tables (selector 1D7h: its limit in tools/tlinkx_ovy.py's descriptors must match)
BUILTIN_NAMES_SLOT	equ	482h	; TLINKX only: selector 197h, stored by LINK beside DS and CS (by the descriptor table, the data at image 10F30h, BUILTIN_NAME_TEXT; meaning inferred).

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

	include	TLINK.ASM	; CORE_TEXT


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
