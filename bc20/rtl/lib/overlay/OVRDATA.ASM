; opts: /T /ML
; library: OVERLAY
; models: s
; OVRDATA.ASM: the overlay manager's own data. What is about the overlays themselves is in _STUB_: TLINK
; puts an overlay's header (its stub segment) in this class too, and the manager's list of headers
; starts here as if this were the first header.
	INCLUDE	RULES.ASI
	INCLUDE	_OVERLAY.INC

	EXTRN	__FAR_RETURN:FAR

OvrSegments@

_1STUB_	SEGMENT	BYTE PUBLIC 'STUBSEG'	; where TLINK puts the headers
_1STUB_	ENDS

_DATA	SEGMENT
	PUBLIC	__OvrSize
__OvrSize	dd	0		; bytes of overlays in the .EXE, after its FBOV header
_DATA	ENDS

_STUB_	SEGMENT
	PUBLIC	__OVRTRAP__, __OvrMemorySwap, __OvrFileBase, __OvrRetrySize, __OvrMinHeapSize
	PUBLIC	__OvrTrapCount, __OvrProbation, __OvrHeapPtr, __OvrCodeList, __OvrHeapOrg
	PUBLIC	__OvrHeapEnd, __OvrDosHandle, __OvrLoadCount, __OvrLoadList
__OVRTRAP__		dw	0	; the int 3Fh that starts an entry; TLINK fills it in
__OvrMemorySwap		dw	0	; near procedure that reads an overlay back from EMS
__OvrFileBase		dd	?	; where the overlays start in the .EXE
__OvrRetrySize		dw	?	; overlays with this many paragraphs free after them are safe
__OvrMinHeapSize	dw	?	; paragraphs the largest overlay needs, with its fixups
__OvrTrapCount		dw	0	; calls that came through int 3Fh
__OvrProbation		dw	0
__OvrHeapPtr		dw	?	; the first free paragraph of the buffer
__OvrCodeList		dw	0	; the first of all headers (OVH_NEXT)
__OvrHeapOrg		dw	?	; the buffer's first paragraph
__OvrHeapEnd		dw	?	; the paragraph after it
__OvrDosHandle		dw	0	; the open .EXE, or 0
__OvrLoadCount		dw	0	; overlays read
__OvrLoadList		dw	0	; the first header of those in the buffer (OVH_CHAIN)
_STUB_	ENDS

_OVRTEXT_	SEGMENT
	ASSUME	CS:_OVRTEXT_
noSwap	PROC	NEAR			; for a pointer to a near procedure that is not set
	ret
noSwap	ENDP
noExit	PROC	FAR			; and for a far one
	ret
noExit	ENDP
_OVRTEXT_	ENDS

_OVRDATA_	SEGMENT
	PUBLIC	__CALLEXTEMSSWAP, __CALLEXTEXIT, __CALLEMSEXIT, __OVRHOOK__, __OVRBACKLINK__
	PUBLIC	__OVRFILENAME
__CALLEXTEMSSWAP	dw	noSwap	; writes an overlay that is discarded to EMS or extended memory
__CALLEXTEXIT		dw	noExit	; gives back the extended memory
__CALLEMSEXIT		dw	noExit	; gives back the expanded memory
__OVRHOOK__		dd	__FAR_RETURN	; called when an overlay is called or loaded
__OVRBACKLINK__		dw	0Eh	; the offset of OVH_HANDLE
__OVRFILENAME		db	128 dup (0)	; the .EXE's path
_OVRDATA_	ENDS
	END
