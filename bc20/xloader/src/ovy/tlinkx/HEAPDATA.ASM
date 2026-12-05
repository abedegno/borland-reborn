; HEAPDATA.ASM: the heap library's variables in TLINKX.OVY's data segment (DGROUP, selector 1A7h):
; TLINK's (../../../../tlink/src/data/HEAPDATA.ASM) with the protected-mode heap's changes
; (../../../tlpm/): a 32-bit saved top, the selector variables of HEAPMAIN.C, and a larger
; uninitialised part.  Offsets in DGROUP are in the comments.  The classes are CODE, so that
; TLINK keeps DGROUP where TLINKX.ASM declares it, among the image's other segments.
;   HEAP_DEFAULT_OWNER_TAG  owner tag given to new nodes (HPTAGS.C)
;   HEAP_STATUS             status of the last heap call
;   HEAP_SAVED_TOP          bank 0's top before SHRINK_HEAP_TO, for GROW_HEAP_TO (32-bit here)
;   HEAP_DESCRIPTOR_SEGMENTS the selector of each bank's descriptor table (8 words)
;   OWNER_TAG_BITMAP        one bit per owner tag in use; tag 0 is reserved
;   PM_TEMP_SEL_A/B         the two scratch selectors HEAPMAIN.C maps far pointers through
;   PM_LDT_POINTER          far pointer to the LDT; its selector word is the descriptor table's
;   PM_LDT_ALIAS_POINTER    selector of the LDT's data alias
;   DESCRIPTOR_SHADOW_ALIAS selector of the descriptor shadow table (HPDISP.C)
;   HEAP_CPU_TYPE           1 8086, 2 286, 3 386 (INIT_HEAP)
;   PM_SEL_*                HEAPMAIN.C's free list of LDT selectors
;   HEAP_HOOK_CALLSITE      the far routine called when memory runs out
; SWAP_GROW_FILE_ALLOWED is used only for its segment (FP_SEG), as in TLINK.

DGROUP		group	_DATA,_BSS
_DATA		segment word public 'CODE'
		public	HEAP_DEFAULT_OWNER_TAG, HEAP_STATUS, HEAP_SAVED_TOP
		public	HEAP_DESCRIPTOR_SEGMENTS, OWNER_TAG_BITMAP
		public	PM_TEMP_SEL_A, PM_TEMP_SEL_B, PM_LDT_POINTER, PM_LDT_ALIAS_POINTER
		public	DESCRIPTOR_SHADOW_ALIAS, HEAP_CPU_TYPE, SWAP_GROW_FILE_ALLOWED
		db	'$*$*$*',0		; 374h
		dw	1
		db	6,'YOM',0
		db	0Ch dup (0)		; 382h: not named by the heap's C (TLINK.EXE has its
					; variables here; TLINKX's sit 0Ch higher)
HEAP_DEFAULT_OWNER_TAG	dw	0		; 38Eh
HEAP_STATUS		dw	0		; 390h
HEAP_SAVED_TOP		dd	0		; 392h
HEAP_DESCRIPTOR_SEGMENTS dw	8 dup (0)	; 396h
OWNER_TAG_BITMAP	dw	1, 15 dup (0)	; 3A6h
PM_TEMP_SEL_A		dw	0		; 3C6h
PM_TEMP_SEL_B		dw	0		; 3C8h
PM_LDT_POINTER		dd	0		; 3CAh
PM_LDT_ALIAS_POINTER	dw	0		; 3CEh
DESCRIPTOR_SHADOW_ALIAS	dw	0		; 3D0h
SWAP_GROW_FILE_ALLOWED	label	byte
HEAP_CPU_TYPE		db	0		; 3D2h
_DATA		ends

_BSS		segment word public 'CODE'
		public	PM_SEL_FREE_LIST, PM_SEL_LIMIT, PM_SEL_FREE_COUNT, PM_SEL_FIRST
		public	HEAP_HOOK_CALLSITE
		db	1FAh dup (?)		; 3ECh (after UNMANGLE.C's _BSS): not named by the
					; heap's C (TLINK.EXE has 6 bytes here)
PM_SEL_FREE_LIST	dw	?		; 5E6h
PM_SEL_LIMIT		dw	?		; 5E8h
PM_SEL_FREE_COUNT	dw	?		; 5EAh
PM_SEL_FIRST		dw	?		; 5ECh
HEAP_HOOK_CALLSITE	dd	?		; 5EEh
		db	30h dup (?)		; to 622h: DGROUP's size in TLINKX.OVY
_BSS		ends
		end
