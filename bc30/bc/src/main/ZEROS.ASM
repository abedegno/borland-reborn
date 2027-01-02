; /* in 3.0: 120 at 0000 */
; /* and in 3.0: 187 at 0000 */
; /* opts: /ml */
; only data
; ZEROS.ASM: two segments of zeros that nothing in the program refers to. Whose they were is not known; the second one lies between the
; linker's code and its table of built-in names, where TLINK.EXE has its stack
SPARE_DATA	segment	para public 'FAR_DATA'
	db	80h dup (0)
SPARE_DATA	ends

SPARE_LINKER_DATA segment para public 'FAR_DATA'
	db	4550h dup (0)
SPARE_LINKER_DATA ends
	end
