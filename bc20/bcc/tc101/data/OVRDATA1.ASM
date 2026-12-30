; The overlay manager's data, first part. TLINK adds the segment table to _EXEINFO_.
OVRGRP		group	_OVERLAY_,OVRSEG45,OVRSEG46,OVRSEG47,_OVRDATA_,_VDISK_,_EXEINFO_
		extrn	OVR_TRAP_HANDLER:far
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
		db	7Fh,48h,0FBh,47h,0A2h,48h,7Fh,48h,99h,48h,0B8h
		db	'EyE',0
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
