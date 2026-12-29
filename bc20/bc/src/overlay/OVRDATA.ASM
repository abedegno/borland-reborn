; /* target: seg112 */
; /* place: _OVRDATA_ seg112:0090 */
; /* place: _STUB_ seg112:0120 */
; /* place: _1STUB_ seg118:0000 */
; /* bcx place: _OVRDATA_ seg112:0120 */
; /* bcx place: _STUB_ seg112:01B0 */
; /* opts: /mu */
; OVRDATA.ASM: the overlay manager's data that TLINK knows, in the form that BC.EXE and BCC.EXE have.  OVERLAY.LIB has a later or earlier
; form in its module OVRDATA (bc20/rtl/lib/overlay/OVRDATA.ASM): there three procedures stand before __OVRHOOK__ and the first header is empty.
; The manager reaches all this through DS = the paragraph of _OVRGROUP_ (OVRMGR.ASM has the offsets as numbers).

	extrn	__FAR_RETURN:far

; the first of the overlays' headers: TLINK puts the others behind it, each at the next paragraph after the one before
_1STUB_	segment	para public 'STUBSEG'
firstHeader	db	16 dup (0)
_1STUB_	ends

_OVRDATA_	segment	para public 'OVRINFO'
_OVRDATA_	ends
_EXEINFO_	segment	para public 'OVRINFO'	; TLINK's segment table and the name of the .EXE
_EXEINFO_	ends
_STUB_	segment	para public 'OVRINFO'
_STUB_	ends
_OVRGROUP_	group	_EXEINFO_, _OVRDATA_, _STUB_

_OVRDATA_	segment
	public	__OVRHOOK__, __OVRFILENAME, __OVRFIRST__
__OVRHOOK__	dd	__FAR_RETURN	; called when an overlay is called or loaded
	dw	0Ch
__OVRFIRST__	dw	seg _1STUB_	; the list of headers begins in the paragraph behind firstHeader
	dw	0			; (nothing uses it)
__OVRFILENAME	db	128 dup (0)	; the path of the .EXE
_OVRDATA_	ends

_STUB_	segment
	public	__OVRTRAP__
__OVRTRAP__	dw	0		; the int 3Fh that an entry begins with; TLINK fills it in
	db	28 dup (0)		; variables of the manager; OVRMGR.ASM has their names
_STUB_	ends
	end
