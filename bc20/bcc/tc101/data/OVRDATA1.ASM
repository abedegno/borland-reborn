; The overlay manager's data, first part. TLINK adds the segment table to _EXEINFO_.
OVRGRP		group	_OVERLAY_,OVRSEG45,OVRSEG46,OVRSEG47,_OVRDATA_,_VDISK_,_EXEINFO_
		extrn	OVR_TRAP_HANDLER:far
; the heap's events 1 to 7 (OVR_EVENT_HANDLERS in overlay/OVRMGR.ASM)
S2_TEXT		segment byte public 'CODE'
		extrn	OVR_EVENT_DISCARD:near,OVR_EVENT_LOAD:near,OVR_EVENT_MOVED:near
		extrn	OVR_EVENT_SET_ADDRESS:near,OVR_UNPATCH_TRAPS:near,OVR_PATCH_TRAPS:near
S2_TEXT		ends
_OVERLAY_	segment para public 'OVRINFO'
_OVERLAY_	ends
OVRSEG45	segment para public 'OVRINFO'
		db	0CDh,3Fh
		db	30 dup (0)
OVRSEG45	ends
OVRSEG46	segment para public 'OVRINFO'
		db	16 dup (0)
OVRSEG46	ends
OVRSEG47	segment para public 'OVRINFO'
		db	16 dup (0)
OVRSEG47	ends
_OVRDATA_	segment para public 'OVRINFO'
		db	'VDISK',0
		db	28 dup (0)
		dd	OVR_TRAP_HANDLER
		dw	offset S2_TEXT:OVR_EVENT_DISCARD
		dw	offset S2_TEXT:OVR_EVENT_LOAD
		dw	offset S2_TEXT:OVR_EVENT_MOVED
		dw	offset S2_TEXT:OVR_EVENT_DISCARD
		dw	offset S2_TEXT:OVR_EVENT_SET_ADDRESS
		dw	offset S2_TEXT:OVR_UNPATCH_TRAPS
		dw	offset S2_TEXT:OVR_PATCH_TRAPS
		db	0
		db	11 dup (0)
_OVRDATA_	ends
_VDISK_		segment para public 'OVRINFO'
		db	18 dup (0)
		db	'VDISK FAKE',0
		db	26 dup (0)
		db	1
		db	7 dup (0)
		db	2Eh,0FFh,2Eh,2Fh
		db	13 dup (0)
_VDISK_		ends
_EXEINFO_	segment byte public 'OVRINFO'
_EXEINFO_	ends
		end
