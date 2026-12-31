; /* target: seg002 */
; /* td bc30: seg002 */
; /* tprof: seg002 */
; /* tprof bc30: seg002 */
; /* opts: /ml */
; OVRDATA.ASM: the overlay manager's own data. What is about the overlays themselves is in _STUB_, which is
; laid out like an overlay's header: the manager's lists of headers start here as if this were the first
; header.
	LOCALS

	INCLUDE	OVRDEFS.INC

	EXTRN	__FAR_RETURN:FAR

_DATA	SEGMENT
	PUBLIC	__OvrSize
__OvrSize	dd	0		; bytes of overlays in the .EXE, after its FBOV header
_DATA	ENDS

_OVRDATA_	SEGMENT
	PUBLIC	__OVRHOOK__, __OVRBACKLINK__, __OVRFILENAME
__OVRHOOK__	dd	__FAR_RETURN	; called when an overlay is called or loaded
; for a debugger: the offset of BLOCK_HEADER, and the segment of the first header
__OVRBACKLINK__	dw	BLOCK_HEADER, seg _1STUB_
		dw	4077h		; not used by the manager; its meaning is not known
__OVRFILENAME	db	128 dup (0)	; the .EXE's path
_OVRDATA_	ENDS

_STUB_	SEGMENT
	PUBLIC	__OVRTRAP__, __OvrMemorySwap, __OvrFileBase, __OvrRetrySize, __OvrMinHeapSize
	PUBLIC	__OvrTrapCount, __OvrResult, __OvrHeapPtr, __OvrCodeList, __OvrHeapOrg
	PUBLIC	__OvrHeapEnd, __OvrDosHandle, __OvrLoadCount, __OvrLoadList
__OVRTRAP__		dw	0	; the int 0FEh that starts an entry; TLINK fills it in
__OvrMemorySwap		dw	0	; 1 when overlays are swapped to EMS or extended memory; only set
__OvrFileBase		dd	0	; where the overlays start in the .EXE
__OvrRetrySize		dw	0	; overlays with this many paragraphs free after them are safe
__OvrMinHeapSize	dw	0	; paragraphs the largest overlay needs, with its fixups
__OvrTrapCount		dw	0	; calls that came through the interrupt
__OvrResult		dw	0	; what __OVRINIT returned
__OvrHeapPtr		dw	0	; the first free paragraph of the buffer
__OvrCodeList		dw	0	; the first of all headers (OVH_NEXT)
__OvrHeapOrg		dw	0	; the buffer's first paragraph
__OvrHeapEnd		dw	0	; the paragraph after it
__OvrDosHandle		dw	0	; the open .EXE, or 0
__OvrLoadCount		dw	0	; overlays read
__OvrLoadList		dw	0	; the first header of those in the buffer (OVH_CHAIN)
; the manager starts its two chains here, as if _STUB_ were a header
	.ERRNZ	__OvrCodeList - __OVRTRAP__ - OVH_NEXT
	.ERRNZ	__OvrLoadList - __OVRTRAP__ - OVH_CHAIN
_STUB_	ENDS
	END
