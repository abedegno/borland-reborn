; The overlay manager's data, second part (from OVR_EMS_FRAME_SEG on).
OVRGRP		group	_OVERLAY_,OVRSEG45,OVRSEG46,OVRSEG47,_OVRDATA_,_VDISK_
_OVERLAY_	segment para public 'OVRINFO'
_OVERLAY_	ends
OVRSEG45	segment para public 'OVRINFO'
OVRSEG45	ends
OVRSEG46	segment para public 'OVRINFO'
OVRSEG46	ends
OVRSEG47	segment para public 'OVRINFO'
OVRSEG47	ends
_VDISK_		segment para public 'OVRINFO'
_VDISK_		ends
		public	OVR_EMS_PAGE_COUNT,OVR_EMS_HANDLE,OVR_EMS_FRAME_SEG
		public	OVR_EXT_MEMORY_START,OVR_EXT_MEMORY_END
		extrn	OVR_DEFAULT_HEAP_HOOK:far
		extrn	OVERLAY_STUBS:byte
_OVRDATA_	segment byte public 'OVRINFO'
OVR_EMS_FRAME_SEG	label	byte
		db	0,0
OVR_EMS_HANDLE	label	byte
		db	0FFh,0FFh,0,0
OVR_EMS_PAGE_COUNT	label	byte
		db	0,0,0,0
OVR_EXT_MEMORY_START	label	byte
		db	0,0,0,0
OVR_EXT_MEMORY_END	label	byte
		db	20 dup (0)
		db	93h
		db	7 dup (0)
		db	93h,0,0,0FFh,0FFh,0,0,0,92h,0,0,0FFh
		db	0FFh,0,0,0,92h
		db	7 dup (0)
		db	93h
		db	7 dup (0)
		db	93h
		db	5 dup (0)
		dd	OVR_DEFAULT_HEAP_HOOK
		db	0Ch,0
		dw	seg OVERLAY_STUBS
		db	136 dup (0)
_OVRDATA_	ends
		end
