; opts: /ml
; EMPTY.ASM: nothing. In the original a file without code stood here, probably one of the compiler's whose text an #if takes
; out of CPP.EXE. It shows in OUTPUT.C: TLINK makes the far calls inside a file short only when that file's segment is the first
; one of those that it puts together, and OUTPUT.C's call is long.
EMPTY_TEXT	segment	byte public 'CODE'
EMPTY_TEXT	ends
		end
