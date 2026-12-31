; LASTERR.ASM: the number of the last error message. The IDE, which has the same source, compares it with the numbers it gets; a warning has a higher one.
	include	LINKER.INC


CODE_BEGIN
; LASTLINKERERROR: AX = the number of the last error message, M_USER_BREAK. The warnings are after it. (In TLINK nothing calls it.)
LASTLINKERERROR:	mov	ax, M_USER_BREAK
	retf
CODE_END
	end
