; SELECTOR.INC: the segments that the core calls into, by selector (included by LINKER.INC of ../../../../tlink/src/core).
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
HANDLE_IS_DISCARDED	label	far	; image 0EA60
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
