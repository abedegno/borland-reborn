; /* target: seg384 */
; /* place: _DATA DS:6F01 */
; /* opts: /mu */
; the names of the #pragma directives, for the table in PREPROC.C's data; the same as in BCC (1FF8), behind one more string of PREPROC.C
DGROUP	group	_DATA
_DATA	segment byte public 'DATA'
	public	DATA_1FF8
	public	DATA_1FFD
	public	DATA_2004
	public	DATA_200D
	public	DATA_2014
	public	DATA_201C
	public	DATA_2021
	public	DATA_202A
	public	DATA_2033

DATA_1FF8	label	byte
	db	'warn',0
DATA_1FFD	label	byte
	db	'inline',0
DATA_2004	label	byte
	db	'saveregs',0
DATA_200D	label	byte
	db	'option',0
DATA_2014	label	byte
	db	'startup',0
DATA_201C	label	byte
	db	'exit',0
DATA_2021	label	byte
	db	'argsused',0
DATA_202A	label	byte
	db	'noretval',0
DATA_2033	label	byte
	db	'codeseg',0
_DATA	ends
	end
