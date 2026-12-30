; The names of the overlay manager's segments. They are public outside the group so that
; a reference gets the paragraph of the segment.
		public	ZERO_OFFSET,__OVRTRAP__,__SEGTABLE__
		public	__SEGTABEND__,__EXENAME__,__EXEDATE__
		public	OVERLAY_STUBS,BCC_SEG_46,BCC_SEG_47
		public	OVR_DATA_SEG,BCC_SEG_50,SEG_0716
		public	SEG_0717,SEG_0718,SEG_072A
ZERO_OFFSET	=	0
_OVERLAY_	segment para public 'OVRINFO'
_OVERLAY_	ends
OVRSEG45	segment para public 'OVRINFO'
BCC_SEG_46	label	byte
__OVRTRAP__	label	byte
BCC_SEG_47	label	byte
OVRSEG45	ends
OVRSEG46	segment para public 'OVRINFO'
SEG_0716	label	byte
OVRSEG46	ends
OVRSEG47	segment para public 'OVRINFO'
SEG_0717	label	byte
OVRSEG47	ends
_OVRDATA_	segment para public 'OVRINFO'
SEG_0718	label	byte
OVR_DATA_SEG	label	byte
_OVRDATA_	ends
_VDISK_		segment para public 'OVRINFO'
SEG_072A	label	byte
BCC_SEG_50	label	byte
_VDISK_		ends
_EXEINFO_	segment byte public 'OVRINFO'
__SEGTABLE__	label	byte
__SEGTABEND__	label	byte
__EXENAME__	label	byte
__EXEDATE__	label	byte
_EXEINFO_	ends
CODE_52		segment para public 'STUBSEG'
OVERLAY_STUBS	label	byte
CODE_52		ends
		end
