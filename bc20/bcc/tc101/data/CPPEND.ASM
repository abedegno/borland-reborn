; A one-byte overlay: its segment marks where a region of the program starts or ends.
DGROUP		group	_DATA
_DATA		segment byte public 'DATA'
_DATA		ends
		public	CPP_REGION_END_MARK
S161_TEXT	segment byte public 'FCODE'
CPP_REGION_END_MARK	label	far
		db	0
S161_TEXT	ends
		end
