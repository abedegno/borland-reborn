; TLINKX.ASM: TLINKX.OVY's segments in the order of the image, and its tables after the code. The core is TLINK's source (../../../../tlink/src/core,
; assembled with /dTLINKX); its few differences are there under ifdef TLINKX, and the places of the variables in TLXVARS.INC. The modules
; of the core follow this file in LINK.LST and go in CORE_TEXT. This module comes first in the link.
	.286p
	locals
	include	TLXVARS.INC

CORE_TEXT	segment para public 'CODE'
CORE_TEXT	ends

; The code after the core, in TLINKX.OVY's order: the C objects and the assembler that
; tools/tlinkx_link.py links after this module join these segments, each at its place.
; _TEXT starts at a paragraph, with TLINKX's own two-instruction exit; F_LXMUL, OVRHP and STUB40 follow it.
_TEXT	segment para public 'CODE'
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

; TLDATA: the messages (core/TLDATA.ASM)
TLDATA	segment para public 'CODE'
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
	end
