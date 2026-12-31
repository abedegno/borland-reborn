; ABORT5.ASM: ends the program with exit code 5. Nothing calls it, and no library of the toolchain has it.
_TEXT		segment byte public 'CODE'
		assume	cs:_TEXT
		public	ABORT_5
ABORT_5:	mov	ax, 4C05h
		int	21h
_TEXT		ends
		end
