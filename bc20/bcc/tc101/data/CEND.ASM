; A one-byte overlay: its segment marks where a region of the program starts or ends.
DGROUP		group	_DATA
_DATA		segment byte public 'DATA'
_DATA		ends
		public	C_REGION_END_MARK
S160_TEXT	segment byte public 'FCODE'
C_REGION_END_MARK	label	far
		db	0
S160_TEXT	ends
		end
