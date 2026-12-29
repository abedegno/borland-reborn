; /* target: seg385 */
; /* place: _DATA DS:2C7A */
; /* opts: /mu */
; The variables of the protected-mode heap in BCX.OVY (xloader/pm/src/heap). BCCX.OVY has the same, in the part BCCX of
; bcc/src/data/DGROUP.ASM, and TLINKX.OVY in HEAPDATA.ASM. They follow those of LOADPROG.ASM in both segments
DGROUP	group	_DATA,_BSS
_DATA	segment word public 'DATA'
	public	SWAP_FILE_PREPARED, HEAP_DEFAULT_OWNER_TAG, HEAP_STATUS, PM_SAVED_TOP_KEY
	public	HEAP_SAVED_TOP_KEY, PM_HEAP_SELECTOR_A, PM_HEAP_SELECTOR_B, TRACKED_NODES
	public	HEAP_SEGMENT_6DE, HEAP_SEGMENT_6E0, HEAP_SEGMENT_6E2, HEAP_SEGMENT_6E4, HEAP_SEGMENT_6E6
	public	HANDLE_RING_NEWEST, HANDLE_RING_TAG_CURSOR, HANDLE_RING_UNTAG_CURSOR
	public	HEAP_ACTIVE_SEGMENT, HEAP_BANK0_SEGMENT, HEAP_TRACKED_NODES, HEAP_DESCRIPTOR_SEGMENTS, OWNER_TAG_BITMAP
	public	PM_TEMP_SEL_A, PM_TEMP_SEL_B, PM_LDT_POINTER, PM_LDT_ALIAS_POINTER, DESCRIPTOR_SHADOW_ALIAS
	public	DESCRIPTOR_SELECTOR_NEXT, DESCRIPTOR_TABLE_ALIAS

	db	'$*$*$*',0,2,0,6,'YOM',0	; the signature of the heap's library
	db	12 dup (0)			; no code names these
SWAP_FILE_PREPARED	dw	0
HEAP_DEFAULT_OWNER_TAG	dw	0
HEAP_STATUS		dw	0
PM_SAVED_TOP_KEY	dd	0
HANDLE_RING_NEWEST	db	0
HANDLE_RING_TAG_CURSOR	db	2
HANDLE_RING_UNTAG_CURSOR	db	0BFh,0
HEAP_SAVED_TOP_KEY	label	word		; several modules of the heap have names of their own for the same variable
PM_HEAP_SELECTOR_A	label	word
HEAP_ACTIVE_SEGMENT	dw	0		; the selector that the heap's code loads into DS
PM_HEAP_SELECTOR_B	label	word
HEAP_BANK0_SEGMENT	dw	0
TRACKED_NODES		label	word
HEAP_TRACKED_NODES	dw	0
HEAP_DESCRIPTOR_SEGMENTS label	word
HEAP_SEGMENT_6DE	dw	0
HEAP_SEGMENT_6E0	dw	0
HEAP_SEGMENT_6E2	dw	0
HEAP_SEGMENT_6E4	dw	0
HEAP_SEGMENT_6E6	dw	0
			dw	3 dup (0)
OWNER_TAG_BITMAP	dw	1, 15 dup (0)
DESCRIPTOR_SELECTOR_NEXT label	word
PM_TEMP_SEL_A		dw	0		; two selectors for short use
PM_TEMP_SEL_B		dw	0
PM_LDT_POINTER		label	dword		; to the local descriptor table
			dw	0
DESCRIPTOR_TABLE_ALIAS	dw	0
PM_LDT_ALIAS_POINTER	dw	0
DESCRIPTOR_SHADOW_ALIAS	dw	0
_DATA	ends

_BSS	segment word public 'BSS'
	public	HEAP_SIZE_PARAS, HANDLE_RING_NODES, PM_SEL_FREE_LIST, PM_SEL_LIMIT, PM_SEL_FREE_COUNT, PM_SEL_FIRST
	public	HEAP_DESCRIPTOR_LIMIT, HEAP_HOOK_CALLSITE

			db	498 dup (?)	; no code names these; TLINKX.OVY has such a room here too
HEAP_SIZE_PARAS		dw	?
HANDLE_RING_NODES	dw	257 dup (?)
PM_SEL_FREE_LIST	dw	?		; the free selectors of the local descriptor table
PM_SEL_LIMIT		dw	?
HEAP_DESCRIPTOR_LIMIT	label	word
PM_SEL_FREE_COUNT	dw	?
PM_SEL_FIRST		dw	?
HEAP_HOOK_CALLSITE	dd	?		; the routine that is called when memory runs out
			db	44 dup (?)	; no code names these; BC.EXE has 48 bytes behind the heap's variables, in CIDREST.ASM
_BSS	ends
	end
