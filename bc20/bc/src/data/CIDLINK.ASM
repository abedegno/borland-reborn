; /* target: seg384 */
; /* place: _DATA DS:85C2 */
; /* opts: /mu */
; what the linker (tlink/src/core/IDEHOST.ASM) keeps in the IDE's DGROUP: its own data is in the segment of its overlay
DGROUP	group	_DATA
_DATA	segment word public 'DATA'
	public	LINKER_TABLES_SEGMENT
	public	LINKER_OWNER_TAG
	public	TABLES_OWNER_TAG
	public	IDE_OWNER_TAG
	public	IDE_BP
	public	OUTPUT_STARTED

LINKER_TABLES_SEGMENT	label	byte
	dw	0
LINKER_OWNER_TAG	label	byte
	dw	0
TABLES_OWNER_TAG	label	byte
	dw	0
IDE_OWNER_TAG	label	byte
	dw	0
IDE_BP	label	byte
	dw	0
OUTPUT_STARTED	label	byte
	dw	0
_DATA	ends
	end
