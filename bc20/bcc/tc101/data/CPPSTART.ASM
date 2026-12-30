; A one-byte overlay: its segment marks where a region of the program starts or ends.
DGROUP		group	_DATA
_DATA		segment byte public 'DATA'
_DATA		ends
		public	CPP_REGION_START_MARK
S135_TEXT	segment byte public 'FCODE'
CPP_REGION_START_MARK	label	far
		db	0
S135_TEXT	ends
		end
