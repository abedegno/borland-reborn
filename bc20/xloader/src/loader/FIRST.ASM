; FIRST.ASM: KEYS_TEXT (KEYS.ASM) declared, empty, before C0L is linked, so that TLINK puts it at
; the start of the image, before C0's code, as BCX.EXE has it.  (A device of ours, as SEGORDER.ASM is.)
	.286p
KEYS_TEXT	segment byte public 'CODE'
KEYS_TEXT	ends
	end
