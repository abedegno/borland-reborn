; A one-byte overlay: its segment marks where a region of the program starts or ends.
DGROUP		group	_DATA
_DATA		segment byte public 'DATA'
_DATA		ends
		public	INIT_END_C_START_MARK,INIT_REGION_END_MARK
S122_TEXT	segment byte public 'FCODE'
INIT_END_C_START_MARK	label	far
INIT_REGION_END_MARK	label	far
		db	0
S122_TEXT	ends
		end
