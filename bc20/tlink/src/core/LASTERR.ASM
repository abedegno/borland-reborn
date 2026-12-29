; /* target: ovr323 */ /* place: CODE0 ovr323:B5F2 */ /* bcx place: CODE0 ovr323:B465 */ /* opts: /ml /m2 /dIDE */ (for BC.EXE: bc20/bc/tools/ideasm.py, for BCX.OVY: bc20/bcx/tools/ovycheck.py)
; LASTERR.ASM: the number of the last error message. The IDE compares it with the numbers it gets; a warning has a higher one.
	include	LINKER.INC

CODE_BEGIN
; LASTLINKERERROR: AX = the number of the last error message, M_USER_BREAK. The warnings are after it. (In TLINK nothing calls it.)
LASTLINKERERROR:	mov	ax, M_USER_BREAK	;@0BF80
	retf	;@0BF83
CODE_END
	end
